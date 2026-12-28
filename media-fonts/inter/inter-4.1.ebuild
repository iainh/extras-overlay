# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit font

DESCRIPTION="Inter and Inter Display sans-serif typefaces"
HOMEPAGE="https://rsms.me/inter/ https://github.com/rsms/inter"
SRC_URI="https://github.com/rsms/inter/releases/download/v${PV}/Inter-${PV}.zip"
S="${WORKDIR}/extras/ttf"

LICENSE="OFL-1.1"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

BDEPEND="app-arch/unzip"

FONT_SUFFIX="ttf"
DOCS=( "${WORKDIR}/LICENSE.txt" )
