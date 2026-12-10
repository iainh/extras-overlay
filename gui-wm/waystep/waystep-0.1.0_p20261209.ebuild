# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
inherit optfeature zig

# Upstream has no release tags yet; this is a snapshot of main.
COMMIT="5773da2665da7966e570779ac82b6a0dc27209f8"

DESCRIPTION="Wayland compositor based on Window Maker"
HOMEPAGE="https://github.com/iainh/waystep"
SRC_URI="https://github.com/iainh/waystep/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="GPL-2+"
# Ported X libraries, protocol files, and WTFPL icons from Window Maker
LICENSE+=" MIT WTFPL-1"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

DEPEND="
	gui-libs/wlroots:0.20[X]
	dev-libs/wayland
	media-libs/fontconfig
	media-libs/freetype
	media-libs/libjpeg-turbo:=
	media-libs/libpng:=
	x11-libs/libdrm
	x11-libs/libxcb:=
	x11-libs/libxkbcommon
	x11-libs/pixman
	x11-libs/xcb-util-wm
"
RDEPEND="${DEPEND}"
BDEPEND+=" dev-util/wayland-scanner"

src_configure() {
	local my_zbs_args=(
		# Relative to the /usr prefix, so the global defaults go to /etc/waystep.
		-Dsysconfdir=../etc
	)

	zig_src_configure
}

src_install() {
	zig_src_install
	dodoc docs/{architecture,session}.md
}

pkg_postinst() {
	optfeature "running on a console without logind" sys-auth/seatd
	optfeature "a Wayland terminal" gui-terms/foot
	optfeature "changing settings in one window" gui-apps/waystep-control-centre
}
