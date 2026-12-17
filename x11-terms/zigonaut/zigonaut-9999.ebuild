# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/zigonaut.git"
inherit git-r3 xdg zig

DESCRIPTION="Native GTK 4 terminal built with Zig on Ghostty's VT library"
HOMEPAGE="https://github.com/iainh/zigonaut"

LICENSE="MIT"
# Linked into the binary from libghostty-vt: uucode, simdutf, highway, wuffs
LICENSE+=" Unicode-3.0 || ( Apache-2.0 MIT ) || ( Apache-2.0 BSD )"
SLOT="0"
IUSE="waystep"

DEPEND="
	>=dev-libs/glib-2.84:2
	>=gui-libs/gtk-4.18:4
	>=gui-libs/libadwaita-1.7:1
	>=media-libs/libpng-1.6.48:=
	x11-libs/cairo
	x11-libs/pango
	waystep? (
		dev-libs/wayland
		gnome-base/librsvg:2
		media-libs/fontconfig
		media-libs/freetype:2
		media-libs/libjpeg-turbo:=
		media-libs/libwebp:=
		media-libs/tiff:=
		x11-libs/libxkbcommon
	)
"
RDEPEND="${DEPEND}"
BDEPEND="
	virtual/pkgconfig
	waystep? (
		dev-libs/wayland-protocols
		dev-util/wayland-scanner
	)
"

src_unpack() {
	git-r3_src_unpack

	# Zig 0.17.1 rejects Ghostty's relative .path dependencies when the
	# package directory is given as an absolute path. The ZBS phases run in
	# BUILD_DIR, so give it relative to that.
	ZIG_LOCAL_PKG_DIR=$(realpath -m --relative-to="${BUILD_DIR}" "${ZIG_LOCAL_PKG_DIR}") || die
	zig_live_src_unpack
}

src_configure() {
	local my_zbs_args=(
		-Dwaystep=$(usex waystep true false)
	)

	zig_src_configure
}

src_test() {
	# The theme tests read themes/ relative to the working directory.
	ln -s "${S}/themes" "${BUILD_DIR}/themes" || die
	zig_src_test
}

src_install() {
	zig_src_install
	dodoc README.md CHANGELOG.md
}
