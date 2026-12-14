# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep.git"
inherit git-r3 optfeature zig

DESCRIPTION="Wayland compositor based on Window Maker"
HOMEPAGE="https://github.com/iainh/waystep"

LICENSE="GPL-2+"
# Ported X libraries, protocol files, and WTFPL icons from Window Maker
LICENSE+=" MIT WTFPL-1"
SLOT="0"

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
# The global defaults lock the screen with waystep-lock, which needs WayStep.
PDEPEND="gui-apps/waystep-lock"

src_unpack() {
	git-r3_src_unpack
	zig_src_unpack
}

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

	# Lock with WayStep's own locker rather than the built-in swaylock. Set
	# in the installed file, as a unit test checks the stock one.
	sed -i '/^}$/i\\tLockCommand = "waystep-lock -f";' "${ED}"/etc/waystep/WindowMaker || die
	grep -q 'LockCommand = "waystep-lock -f";' "${ED}"/etc/waystep/WindowMaker || die
}

pkg_postinst() {
	optfeature "running on a console without logind" sys-auth/seatd
	optfeature "a Wayland terminal" gui-terms/foot
	optfeature "changing settings in one window" gui-apps/waystep-control-centre
	optfeature "locking the screen with swaylock instead of waystep-lock" gui-apps/swaylock
	optfeature "the volume keys" "media-video/pipewire[sound-server]" media-sound/pulseaudio-daemon
	optfeature "the bell's Sound mode" media-libs/libcanberra-gtk3
	optfeature "screenshots and screen sharing through portals" gui-libs/xdg-desktop-portal-wlr
	optfeature "file choosers and settings through portals" sys-apps/xdg-desktop-portal-gtk
}
