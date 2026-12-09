# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# The libghostty-vt source and the packages its build needs, from
# deps/libghostty-vt.txt in that tarball.
declare -A -r ZBS_DEPENDENCIES=(
	[zigonaut-libghostty-vt-1.0.1.tar.gz]='https://release.files.ghostty.org/libghostty-vt/1.0.1/libghostty-vt-1.0.1.tar.gz'
	[aro-d0c8c4d9c55daa7ef6e40cf0f630a5b5e900989b.tar.gz]='https://deps.files.ghostty.org/aro-d0c8c4d9c55daa7ef6e40cf0f630a5b5e900989b.tar.gz'
	[highway-66486a10623fa0d72fe91260f96c892e41aceb06.tar.gz]='https://deps.files.ghostty.org/highway-66486a10623fa0d72fe91260f96c892e41aceb06.tar.gz'
	[translate_c-02ff0c523fb92a38939b04d0145c4a9602a74d56.tar.gz]='https://deps.files.ghostty.org/translate_c-02ff0c523fb92a38939b04d0145c4a9602a74d56.tar.gz'
	[uucode-1fb73433bba5d93366c57f23ff2e9d7939746500.tar.gz]='https://deps.files.ghostty.org/uucode-1fb73433bba5d93366c57f23ff2e9d7939746500.tar.gz'
	[wuffs-7411f488fe2e2c205c3d3b3d28638b7356522930.tar.gz]='https://deps.files.ghostty.org/wuffs-7411f488fe2e2c205c3d3b3d28638b7356522930.tar.gz'
)

ZIG_SLOT="0.17"
# The build compiles C sources.
ZIG_NEEDS_LLVM=1
inherit xdg zig

# The v0.13.0 tag requires exactly Zig 0.17.0; main moved to 0.17.1.
COMMIT="cf134dd399cbb3c1bdc04ff8acc90f5cebd730d4"

DESCRIPTION="Native GTK 4 terminal built with Zig on Ghostty's VT library"
HOMEPAGE="https://github.com/iainh/zigonaut"
SRC_URI="
	https://github.com/iainh/zigonaut/archive/${COMMIT}.tar.gz -> ${P}.tar.gz
	${ZBS_DEPENDENCIES_SRC_URI}
"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="MIT"
# Linked into the binary from libghostty-vt: uucode, simdutf, highway, wuffs
LICENSE+=" Unicode-3.0 || ( Apache-2.0 MIT ) || ( Apache-2.0 BSD )"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

DEPEND="
	>=dev-libs/glib-2.84:2
	>=gui-libs/gtk-4.18:4
	>=gui-libs/libadwaita-1.7:1
	>=media-libs/libpng-1.6.48:=
	x11-libs/cairo
	x11-libs/pango
"
RDEPEND="${DEPEND}"

src_prepare() {
	zig_src_prepare

	# Zig 0.17.1 rejects Ghostty's relative .path dependencies when the
	# package directory is given as an absolute path. The ZBS phases run in
	# BUILD_DIR, so give it relative to that.
	ZIG_LOCAL_PKG_DIR=$(realpath -m --relative-to="${BUILD_DIR}" "${ZIG_LOCAL_PKG_DIR}") || die
	ZBS_ARGS_BASE[-1]=${ZIG_LOCAL_PKG_DIR}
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
