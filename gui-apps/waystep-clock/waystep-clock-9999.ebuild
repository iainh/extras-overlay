# Copyright 2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep-clock.git"
inherit git-r3 zig

DESCRIPTION="LED clock for the WayStep compositor, on a tile in its Dock"
HOMEPAGE="https://github.com/iainh/waystep-clock"

LICENSE="GPL-2+"
# WayStep's toolkit includes its port of libXpm's XPM parser
LICENSE+=" MIT"
SLOT="0"

# wstk's text and Wayland libraries, and the decoders for the IconBack
# texture the tile is drawn with. librsvg's link flags also link GLib and
# cairo into the binary.
DEPEND="
	dev-libs/fribidi
	dev-libs/glib:2
	dev-libs/wayland
	gnome-base/librsvg:2
	media-libs/fontconfig
	media-libs/freetype
	media-libs/harfbuzz:=
	media-libs/libjpeg-turbo:=
	media-libs/libpng:=
	media-libs/libwebp:=
	media-libs/tiff:=
	x11-libs/cairo
	x11-libs/libxkbcommon
"
# WayStep provides the Dock the clock lives in (waystep-dock-v1), the
# theme and fonts, and waystep-session.target, which starts the clock's
# user unit.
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
		# Relative to the /usr prefix, so it reads WayStep's defaults in /etc/waystep.
		-Dsysconfdir=../etc
	)

	zig_src_configure
}

src_install() {
	# The binary and the user unit in /usr/share/systemd/user.
	zig_src_install

	# Every user's WayStep session starts the clock.
	insinto /usr/lib/systemd/user-preset
	newins - 80-waystep-clock.preset <<-EOF
		enable waystep-clock.service
	EOF
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		systemctl --root="${ROOT:-/}" --global preset waystep-clock.service \
			>/dev/null 2>&1 ||
			ewarn "Enable the clock for every user: systemctl --global enable waystep-clock.service"
		elog "The clock starts with the next WayStep session, or now with"
		elog "  systemctl --user start waystep-clock.service"
	fi
}
