# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep-lock.git"
inherit git-r3 optfeature zig

DESCRIPTION="Screen locker for the WayStep compositor"
HOMEPAGE="https://github.com/iainh/waystep-lock"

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
	media-libs/libwebp:=
	media-libs/tiff:=
	sys-libs/pam
	x11-libs/cairo
	x11-libs/libxkbcommon
"
# WayStep provides the theme, fonts and workspace backgrounds.
RDEPEND="
	${DEPEND}
	gui-wm/waystep
"
BDEPEND+="
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
"

src_unpack() {
	git-r3_src_unpack
	zig_live_src_unpack
}

src_configure() {
	local my_zbs_args=(
		# Relative to the /usr prefix, so it reads WayStep's defaults in
		# /etc/waystep and installs its PAM services in /etc/pam.d.
		-Dsysconfdir=../etc
	)

	zig_src_configure
}

pkg_postinst() {
	# The waystep-lock-fingerprint PAM service skips pam_fprintd when it
	# is missing, and the lock then takes only the password.
	optfeature "unlocking with a fingerprint or Touch ID" sys-auth/fprintd
}
