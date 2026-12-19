# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep-tray.git"
inherit git-r3 systemd zig

DESCRIPTION="System tray for the WayStep compositor, on tiles in its Dock"
HOMEPAGE="https://github.com/iainh/waystep-tray"

LICENSE="GPL-2+"
# WayStep's toolkit includes its port of libXpm's XPM parser
LICENSE+=" MIT"
SLOT="0"

# The build fetches WayStep's tree for its dock protocol, and WayStep's
# build script looks for wlroots even though the tray does not link it.
DEPEND="
	dev-libs/glib:2
	dev-libs/wayland
	gnome-base/librsvg:2
	gui-libs/wlroots:0.20
	media-libs/fontconfig
	media-libs/freetype
	media-libs/libjpeg-turbo:=
	media-libs/libpng:=
	media-libs/libwebp:=
	media-libs/tiff:=
	x11-libs/cairo
	x11-libs/libxkbcommon
"
# WayStep provides the Dock the tray lives in (waystep-dock-v1), the
# theme and fonts, and waystep-session.target, which starts the tray's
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

src_install() {
	# The binary and the user unit in /usr/share/systemd/user.
	zig_src_install

	# Every user's WayStep session starts the tray.
	insinto /usr/lib/systemd/user-preset
	newins - 80-waystep-tray.preset <<-EOF
		enable waystep-tray.service
	EOF
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		systemctl --root="${ROOT:-/}" --global preset waystep-tray.service \
			>/dev/null 2>&1 ||
			ewarn "Enable the tray for every user: systemctl --global enable waystep-tray.service"
		elog "The tray starts with the next WayStep session, or now with"
		elog "  systemctl --user start waystep-tray.service"
		elog "Programs that only use the old X tray (XEmbed) need KDE's"
		elog "xembedsniproxy running to show their icons."
	fi
}
