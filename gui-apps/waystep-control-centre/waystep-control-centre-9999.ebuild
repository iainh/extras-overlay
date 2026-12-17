# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep-control-centre.git"
inherit git-r3 optfeature xdg zig

DESCRIPTION="Settings application for the WayStep compositor"
HOMEPAGE="https://github.com/iainh/waystep-control-centre"

# The build compiles WayStep's toolkit from its source tree (../waystep).
WAYSTEP_REPO_URI="https://github.com/iainh/waystep.git"

LICENSE="GPL-2+"
# WayStep's toolkit includes its port of libXpm's XPM parser
LICENSE+=" MIT"
SLOT="0"

DEPEND="
	dev-libs/glib:2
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
	virtual/libcrypt:=
	x11-libs/cairo
	x11-libs/libxkbcommon
"
RDEPEND="
	${DEPEND}
	gui-wm/waystep
	sys-auth/polkit
"
BDEPEND+="
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
"

src_unpack() {
	git-r3_src_unpack
	git-r3_fetch "${WAYSTEP_REPO_URI}"
	git-r3_checkout "${WAYSTEP_REPO_URI}" "${WORKDIR}/waystep"

	# Zig 0.17.1 rejects the relative .path dependency on waystep when the
	# package directory is given as an absolute path. The ZBS phases run in
	# BUILD_DIR, so give it relative to that.
	ZIG_LOCAL_PKG_DIR=$(realpath -m --relative-to="${BUILD_DIR}" "${ZIG_LOCAL_PKG_DIR}") || die
	zig_live_src_unpack
}

src_configure() {
	local my_zbs_args=(
		# Relative to the /usr prefix, so it reads WayStep's defaults in /etc/waystep.
		-Dsysconfdir=../etc
	)

	zig_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "the Bluetooth page" net-wireless/bluez
	optfeature "the Sound page" "media-video/pipewire[sound-server]" media-sound/pulseaudio-daemon
	optfeature "choosing the power mode on the Power page" sys-power/power-profiles-daemon
	optfeature "choosing swaylock on the Screen Lock page instead of waystep-lock" gui-apps/swaylock
}
