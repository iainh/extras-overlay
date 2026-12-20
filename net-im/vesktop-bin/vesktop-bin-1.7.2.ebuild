# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MY_PN="${PN%-bin}"

inherit optfeature pax-utils unpacker xdg

DESCRIPTION="Custom Discord desktop app with Vencord preinstalled"
HOMEPAGE="https://vesktop.dev https://github.com/Vencord/Vesktop"
SRC_URI="
	amd64? ( https://github.com/Vencord/Vesktop/releases/download/v${PV}/${MY_PN}_${PV}_amd64.deb )
	arm64? ( https://github.com/Vencord/Vesktop/releases/download/v${PV}/${MY_PN}_${PV}_arm64.deb )
"
S="${WORKDIR}"

LICENSE="GPL-3+"
# From www-client/chromium for the bundled Electron runtime
LICENSE+=" Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD BSD-2 Base64 Boost-1.0 CC-BY-3.0 CC-BY-4.0 Clear-BSD FFT2D FTL"
LICENSE+=" IJG ISC LGPL-2 LGPL-2.1 MIT MPL-1.1 MPL-2.0 Ms-PL PSF-2 SGI-B-2.0 SSLeay SunSoft Unicode-3.0"
LICENSE+=" Unicode-DFS-2015 Unlicense UoI-NCSA ZLIB libtiff openssl"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror strip splitdebug"

# What the binaries and the bundled native modules link, plus libnotify
# and libsecret, which Electron loads at runtime, and xdg-open for links.
# libXt and libXtst are for global keybinds on X11.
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
	x11-libs/libXt
	x11-libs/libXtst
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="opt/Vesktop/*"

src_prepare() {
	default

	# Without package-type, electron-updater stays off instead of offering
	# to install a newer .deb with dpkg.
	rm opt/Vesktop/resources/package-type opt/Vesktop/resources/apparmor-profile || die
}

src_install() {
	insinto /opt
	doins -r opt/Vesktop
	fperms +x /opt/Vesktop/${MY_PN} /opt/Vesktop/chrome-sandbox /opt/Vesktop/chrome_crashpad_handler
	fperms u+s /opt/Vesktop/chrome-sandbox
	pax-mark m opt/Vesktop/${MY_PN} opt/Vesktop/chrome-sandbox opt/Vesktop/chrome_crashpad_handler

	# The deb's postinst makes this link.
	dosym ../../opt/Vesktop/${MY_PN} /usr/bin/${MY_PN}

	insinto /usr/share
	doins -r usr/share/applications usr/share/icons
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "screen sharing on Wayland" sys-apps/xdg-desktop-portal
	optfeature "sharing audio with your screen" "media-video/pipewire media-libs/libpulse"
}
