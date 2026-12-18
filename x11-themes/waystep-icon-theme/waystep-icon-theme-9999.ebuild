# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

EGIT_REPO_URI="https://github.com/iainh/waystep-icon-theme.git"
inherit git-r3 xdg

DESCRIPTION="WayStep's icon theme: Faba with tan folders, filled in from Moka and Tango"
HOMEPAGE="https://github.com/iainh/waystep-icon-theme"

# Faba's and Moka's icons and the extras; Tango's trash
LICENSE="CC-BY-SA-4.0 CC0-1.0"
SLOT="0"

# The theme falls back to these.
RDEPEND="
	x11-themes/adwaita-icon-theme
	x11-themes/hicolor-icon-theme
"

src_install() {
	emake PREFIX="${EPREFIX}/usr" DESTDIR="${D}" install
	# The build writes a cache when gtk-update-icon-cache is installed;
	# xdg_pkg_postinst makes the system's own.
	rm -f "${ED}"/usr/share/icons/WayStep/icon-theme.cache || die

	dodoc README.md
}
