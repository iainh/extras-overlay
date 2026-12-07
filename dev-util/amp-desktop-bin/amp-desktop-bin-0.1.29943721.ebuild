# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MY_PN="${PN%-bin}"

inherit optfeature pax-utils unpacker xdg

DESCRIPTION="Amp, the frontier coding agent, as a desktop app"
HOMEPAGE="https://ampcode.com/docs/apps/linux"
SRC_URI="
	amd64? ( https://static.ampcode.com/linux/${PV}/${MY_PN}-${PV}-amd64.deb )
	arm64? ( https://static.ampcode.com/linux/${PV}/${MY_PN}-${PV}-arm64.deb )
"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
# resources/amp-passkey-helper
LICENSE+=" LGPL-2.1+"
# From www-client/chromium for the bundled Electron runtime
LICENSE+=" Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD BSD-2 Base64 Boost-1.0 CC-BY-3.0 CC-BY-4.0 Clear-BSD FFT2D FTL"
LICENSE+=" IJG ISC LGPL-2 LGPL-2.1 MIT MPL-1.1 MPL-2.0 Ms-PL PSF-2 SGI-B-2.0 SSLeay SunSoft Unicode-3.0"
LICENSE+=" Unicode-DFS-2015 Unlicense UoI-NCSA ZLIB libtiff openssl"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror strip splitdebug"

# What the binaries link, plus libnotify and libsecret, which Electron
# loads at runtime, and xdg-open for sign-in and links.
RDEPEND="
	app-accessibility/at-spi2-core:2
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	virtual/udev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libnotify
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="opt/amp/*"

src_install() {
	insinto /opt
	doins -r opt/amp
	fperms +x /opt/amp/${MY_PN} /opt/amp/chrome-sandbox /opt/amp/chrome_crashpad_handler \
		/opt/amp/resources/amp-passkey-helper
	fperms u+s /opt/amp/chrome-sandbox
	pax-mark m opt/amp/${MY_PN} opt/amp/chrome-sandbox opt/amp/chrome_crashpad_handler

	# The deb's postinst makes this link.
	dosym ../../opt/amp/${MY_PN} /usr/bin/${MY_PN}

	insinto /usr/share
	doins -r usr/share/applications usr/share/icons
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "passkeys on your phone" net-wireless/bluez
}
