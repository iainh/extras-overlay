# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit font

DESCRIPTION="Monospace typeface from Vercel's Geist family"
HOMEPAGE="https://vercel.com/font https://github.com/vercel/geist-font"
SRC_URI="https://github.com/vercel/geist-font/releases/download/v${PV}/geist-font-v${PV}.zip -> geist-font-${PV}.zip"
S="${WORKDIR}/geist-font/GeistMono/ttf"

LICENSE="OFL-1.1"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

BDEPEND="app-arch/unzip"

FONT_SUFFIX="ttf"
