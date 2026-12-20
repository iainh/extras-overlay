# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# wstk is a Git dependency in build.zig.zon; its tag tarball has the same
# package hash.
declare -A -r ZBS_DEPENDENCIES=(
	[wstk-0.2.11.tar.gz]='https://github.com/iainh/wstk/archive/refs/tags/v0.2.11.tar.gz'
)

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
inherit optfeature zig

# Upstream has no release tags yet; this is a snapshot of master.
COMMIT="80259f4eafce472d08e19d32ef2d362cb9d9d31d"

DESCRIPTION="Wayland compositor based on Window Maker"
HOMEPAGE="https://github.com/iainh/waystep"
SRC_URI="
	https://github.com/iainh/waystep/archive/${COMMIT}.tar.gz -> ${P}.tar.gz
	${ZBS_DEPENDENCIES_SRC_URI}
"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="GPL-2+"
# Ported X libraries, protocol files, and WTFPL icons from Window Maker
LICENSE+=" MIT WTFPL-1"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

DEPEND="
	gui-libs/wlroots:0.20[libinput,X]
	dev-libs/glib:2
	dev-libs/libinput:=
	dev-libs/wayland
	gnome-base/librsvg:2
	media-libs/fontconfig
	media-libs/freetype
	media-libs/libjpeg-turbo:=
	media-libs/libpng:=
	media-libs/libpulse
	media-libs/libwebp:=
	media-libs/tiff:=
	sys-apps/dbus
	x11-libs/cairo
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
	optfeature "locking the screen (the default LockCommand)" gui-apps/waystep-lock
	optfeature "locking the screen with swaylock instead of waystep-lock" gui-apps/swaylock
	optfeature "the volume keys" "media-video/pipewire[sound-server]" media-sound/pulseaudio-daemon
	optfeature "the bell's Sound mode" media-libs/libcanberra-gtk3
	optfeature "screenshots and screen sharing through portals" gui-libs/xdg-desktop-portal-wlr
	optfeature "file choosers and settings through portals" sys-apps/xdg-desktop-portal-gtk
}
