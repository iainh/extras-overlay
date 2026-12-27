# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

declare -A -r ZBS_DEPENDENCIES=(
	[wstk-0.13.0.tar.gz]='https://github.com/iainh/wstk/archive/refs/tags/v0.13.0.tar.gz'
)

ZIG_SLOT="0.17"
ZIG_NEEDS_LLVM=1
inherit optfeature zig

DESCRIPTION="Desktop portal backend for WayStep using WSTK"
HOMEPAGE="https://github.com/iainh/xdg-desktop-portal-wstk"
SRC_URI="
	${HOMEPAGE}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz
	${ZBS_DEPENDENCIES_SRC_URI}
"

# Upstream's LICENSING.md explicitly covers 0.1. WSTK includes a libXpm port.
LICENSE="GPL-2+ MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="test"
RESTRICT="!test? ( test )"

DEPEND="
	dev-libs/fribidi
	dev-libs/glib:2
	dev-libs/wayland
	gnome-base/librsvg:2
	media-libs/fontconfig
	media-libs/freetype
	media-libs/harfbuzz
	media-libs/libjpeg-turbo:=
	media-libs/libpng:=
	x11-libs/libxkbcommon
"
RDEPEND="
	${DEPEND}
	sys-apps/coreutils
	>=sys-apps/xdg-desktop-portal-1.18
"
BDEPEND+="
	>=dev-libs/wayland-protocols-1.36
	dev-util/gdbus-codegen
	dev-util/wayland-scanner
	>=sys-apps/xdg-desktop-portal-1.18
	test? (
		dev-libs/glib:2
		dev-python/pygobject:3
		sys-apps/dbus
	)
"

src_install() {
	zig_src_install
	# Override WayStep's GTK selection in /usr/share for WayStep sessions only.
	insinto /etc/xdg/xdg-desktop-portal
	doins "${FILESDIR}/waystep-portals.conf"
}

pkg_postinst() {
	elog "Sign out and back in to select WSTK in WayStep."
	elog "User overrides in ~/.config/xdg-desktop-portal/ take precedence."
	optfeature "printing to CUPS queues" net-print/cups
	optfeature "PDF and PostScript print previews" "app-text/ghostscript-gpl sys-apps/bubblewrap"
}
