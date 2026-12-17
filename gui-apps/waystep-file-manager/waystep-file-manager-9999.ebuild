# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep-file-manager.git"
inherit git-r3 optfeature xdg zig

DESCRIPTION="Spatial file manager for the WayStep compositor"
HOMEPAGE="https://github.com/iainh/waystep-file-manager"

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
	media-libs/libwebp:=
	media-libs/tiff:=
	sys-apps/dbus
	sys-apps/file
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/libxkbcommon
"
# WayStep provides the theme and fonts; shared-mime-info the file types.
RDEPEND="
	${DEPEND}
	gui-wm/waystep
	sys-fs/udisks:2
	x11-misc/shared-mime-info
"
BDEPEND+="
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
"

src_unpack() {
	git-r3_src_unpack
	git-r3_fetch "${WAYSTEP_REPO_URI}"
	git-r3_checkout "${WAYSTEP_REPO_URI}" "${WORKDIR}/waystep"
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

	optfeature "icons for most file types" x11-themes/adwaita-icon-theme kde-frameworks/breeze-icons
	optfeature "unmounting volumes from the Disks window" sys-fs/udisks
}
