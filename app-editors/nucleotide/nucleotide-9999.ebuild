# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

EGIT_REPO_URI="https://github.com/iainh/nucleotide.git"
RUST_MIN_VER="1.100.0"
ZIG_SLOT="0.17"
ZIG_NEEDS_LLVM=1
inherit cargo desktop git-r3 xdg zig-utils

DESCRIPTION="Native GUI for the Helix editor, built on GPUI"
HOMEPAGE="https://github.com/iainh/nucleotide"

LICENSE="MPL-2.0"
# Vendored GPUI from Zed
LICENSE+=" Apache-2.0"
# libghostty-vt and what it links: uucode, simdutf, highway, wuffs
LICENSE+=" MIT Unicode-3.0 || ( Apache-2.0 MIT ) || ( Apache-2.0 BSD )"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD Boost-1.0
	CC0-1.0 CDLA-Permissive-2.0 ISC MIT MPL-2.0 UoI-NCSA
	Unicode-3.0 ZLIB BZIP2
"
SLOT="0"
# The suite builds the whole workspace and much of it needs a display.
RESTRICT="test"

DEPEND="
	x11-libs/libxcb:=
	x11-libs/libxkbcommon[X]
"
# GPUI loads these at runtime.
RDEPEND="
	${DEPEND}
	dev-libs/wayland
	media-libs/libglvnd
	media-libs/vulkan-loader
"

pkg_setup() {
	rust_pkg_setup
	zig-utils_setup
}

src_unpack() {
	git-r3_src_unpack
	pushd "${S}" > /dev/null || die
	cargo_live_src_unpack
	popd > /dev/null || die
	# zbus-lockstep takes a sibling xml/ directory for atspi-common's D-Bus
	# definitions, so the vendored xml crate must not be named that.
	if [[ -d ${ECARGO_VENDOR}/xml ]]; then
		mv "${ECARGO_VENDOR}"/xml{,-crate} || die
	fi

	# The Helix runtime of the revision Cargo.toml pins.
	local helix_commit=$(sed -n 's/^helix-loader = .*rev = "\([0-9a-f]*\)".*/\1/p' "${S}"/Cargo.toml)
	[[ -n ${helix_commit} ]] || die "No Helix revision found"
	cp -r "${ECARGO_HOME}"/git/checkouts/helix-*/"${helix_commit:0:7}"/runtime "${WORKDIR}/" || die

	# libghostty-vt-sys builds Ghostty from a pinned commit with Zig. Fetch
	# it and the Zig packages libghostty-vt needs now, as the build has no
	# network access.
	local ghostty_commit=$(sed -n 's/^const GHOSTTY_COMMIT: &str = "\([0-9a-f]*\)";/\1/p' \
		"${ECARGO_VENDOR}"/libghostty-vt-sys*/build.rs)
	[[ -n ${ghostty_commit} ]] || die "No Ghostty commit found"
	git-r3_fetch https://github.com/ghostty-org/ghostty.git "${ghostty_commit}" ghostty
	git-r3_checkout https://github.com/ghostty-org/ghostty.git "${WORKDIR}/ghostty" ghostty

	mkdir -p "${T}/bin" || die
	ln -s "${ZIG_EXE}" "${T}/bin/zig" || die
	PATH="${T}/bin:${PATH}" ZIG_GLOBAL_CACHE_DIR="${WORKDIR}/ghostty-deps" \
		"${WORKDIR}"/ghostty/nix/build-support/fetch-zig-cache.sh \
		"${WORKDIR}"/ghostty/deps/libghostty-vt.txt || die
}

src_configure() {
	cargo_src_configure --frozen

	# Build libghostty-vt offline from the sources fetched above.
	export ZIG="${ZIG_EXE}"
	export GHOSTTY_SOURCE_DIR="${WORKDIR}/ghostty"
	export GHOSTTY_ZIG_SYSTEM_DIR="${WORKDIR}/ghostty-deps/p"

	export HELIX_DEFAULT_RUNTIME="${EPREFIX}/usr/share/${PN}/runtime"
	# Grammars are fetched and built at runtime with nucl --grammar.
	export HELIX_DISABLE_AUTO_GRAMMAR_BUILD=1
	# The eclass overrides the [build] rustflags in .cargo/config.toml.
	RUSTFLAGS+=" --cfg tokio_unstable"
}

src_compile() {
	# nucleotide-remote serves remote and WSL workspaces; nucl finds it
	# next to itself.
	cargo_src_compile -p nucleotide -p nucleotide-remote \
		--bin nucl --bin nucleotide-remote
}

src_install() {
	dobin "$(cargo_target_dir)"/{nucl,nucleotide-remote}

	insinto /usr/share/${PN}
	doins -r "${WORKDIR}/runtime"
	# Nucleotide's own themes, including its default nucleotide-teal.
	insinto /usr/share/${PN}/runtime/themes
	doins crates/nucleotide/assets/themes/*.toml

	# hicolor has no 1024x1024 directory, so icon lookups never find the
	# full-size nucleotide.png. Install the iconset's sizes instead.
	local size
	for size in 16 32 128 256 512; do
		newicon -s ${size} crates/nucleotide/assets/nucleotide.iconset/icon_${size}x${size}.png nucleotide.png
	done
	newmenu - nucleotide.desktop <<-EOF
		[Desktop Entry]
		Type=Application
		Name=Nucleotide
		Comment=Edit text with the Helix editor
		Exec=nucl %F
		Icon=nucleotide
		Terminal=false
		Categories=Development;TextEditor;
		MimeType=text/plain;application/x-zerosize;application/json;inode/directory;
		StartupWMClass=nucleotide
	EOF

	dodoc README.md docs/linux_install.md docs/examples/nucleotide.example.toml
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "Syntax highlighting needs tree-sitter grammars. Fetch and build them"
	elog "into ~/.config/helix/runtime with:"
	elog "  nucl --grammar fetch && nucl --grammar build"
}
