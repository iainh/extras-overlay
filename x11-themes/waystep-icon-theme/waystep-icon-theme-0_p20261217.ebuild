# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit xdg

# Upstream has no release tags yet; this is a snapshot of main.
COMMIT="c6d5b6e1fde4a8e3706a67d10a3f4e403bd97889"

DESCRIPTION="WayStep's icon theme: Faba with tan folders, filled in from Moka and Tango"
HOMEPAGE="https://github.com/iainh/waystep-icon-theme"
SRC_URI="https://github.com/iainh/waystep-icon-theme/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

# Faba's and Moka's icons and the extras; Tango's trash
LICENSE="CC-BY-SA-4.0 CC0-1.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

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
