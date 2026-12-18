# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CHROMIUM_LANGS="af am ar bg bn ca cs da de el en-GB es es-419 et fa fi fil fr gu he
	hi hr hu id it ja kn ko lt lv ml mr ms nb nl pl pt-BR pt-PT ro ru sk sl sr
	sv sw ta te th tr uk ur vi zh-CN zh-TW"

MY_PN="${PN%-bin}"
MY_P="${MY_PN}-${PV}"

inherit chromium-2 desktop xdg

DESCRIPTION="1Password, the password manager, as a desktop app"
HOMEPAGE="https://1password.com"
SRC_URI="
	amd64? ( https://downloads.1password.com/linux/tar/stable/x86_64/${MY_P}.x64.tar.gz )
	arm64? ( https://downloads.1password.com/linux/tar/stable/aarch64/${MY_P}.arm64.tar.gz )
"

LICENSE="all-rights-reserved"
# From www-client/chromium for the bundled Electron runtime
LICENSE+=" Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD BSD-2 Base64 Boost-1.0 CC-BY-3.0 CC-BY-4.0 Clear-BSD FFT2D FTL"
LICENSE+=" IJG ISC LGPL-2 LGPL-2.1 MIT MPL-1.1 MPL-2.0 Ms-PL PSF-2 SGI-B-2.0 SSLeay SunSoft Unicode-3.0"
LICENSE+=" Unicode-DFS-2015 Unlicense UoI-NCSA ZLIB libtiff openssl"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
RESTRICT="bindist mirror strip splitdebug"

# What the binaries link, plus polkit for system unlock and xdg-open
# for links.
RDEPEND="
	acct-group/onepassword
	acct-group/onepassword-mcp
	app-accessibility/at-spi2-core:2
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa
	net-print/cups
	sys-apps/dbus
	sys-auth/polkit
	virtual/udev
	virtual/zlib
	x11-libs/cairo
	x11-libs/gtk+:3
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

QA_PREBUILT="opt/1Password/*"

src_unpack() {
	default
	case ${ARCH} in
		amd64) S="${WORKDIR}/${MY_P}.x64" ;;
		arm64) S="${WORKDIR}/${MY_P}.arm64" ;;
	esac
}

src_prepare() {
	default

	# polkit lets only the users named in policykit.owner ask about
	# another process, which 1Password does to authorize the CLI and SSH
	# agent. polkit compares users only, so a unix-group owner never
	# matches. Like the vendor's after-install.sh, name the first ten
	# human users; reinstall to pick up users added later.
	local owners
	owners=$(getent passwd | awk -F: '$3 >= 1000 && $3 <= 9999 { printf "unix-user:%s ", $1 }' \
		| cut -d' ' -f1-10) || die
	sed -e "s/\${POLICY_OWNERS}/${owners}/" com.1password.1Password.policy.tpl \
		> "${T}"/com.1password.1Password.policy || die

	# after-install.sh does what src_install does, and adds apt or dnf
	# repositories we don't want.
	rm after-install.sh after-remove.sh install.sh install_biometrics_policy.sh \
		com.1password.1Password.policy.tpl || die
}

src_install() {
	pushd locales >/dev/null || die
	chromium_remove_language_paks
	popd >/dev/null || die

	insinto /usr/share/polkit-1/actions
	doins "${T}"/com.1password.1Password.policy

	domenu resources/com.onepassword.OnePassword.desktop
	local size
	for size in 32 64 256 512; do
		doicon -s ${size} resources/icons/hicolor/${size}x${size}/apps/1password.png
	done

	insinto /etc/1password
	doins resources/custom_allowed_browsers
	dodoc resources/custom_allowed_browsers

	rm -r resources/icons resources/com.onepassword.OnePassword.desktop \
		resources/custom_allowed_browsers resources/apparmor-profile || die

	dodir /opt
	mv "${S}" "${ED}"/opt/1Password || die

	dosym -r /opt/1Password/1password /usr/bin/1password
	dosym -r /opt/1Password/1password-mcp /usr/bin/1password-mcp
	dosym -r /opt/1Password/op-ssh-sign /usr/bin/op-ssh-sign
	# after-install.sh keeps the MCP server's old name for existing clients.
	dosym 1password-mcp /opt/1Password/onepassword-mcp

	# https://github.com/electron/electron/issues/17972
	fperms 4755 /opt/1Password/chrome-sandbox

	# setgid hardens these helpers against environment tampering and lets
	# 1Password check the group of the processes that connect to them.
	fowners :onepassword /opt/1Password/1Password-BrowserSupport
	fperms 2755 /opt/1Password/1Password-BrowserSupport
	fowners :onepassword-mcp /opt/1Password/1password-mcp /opt/1Password/pam-mcp
	fperms 2755 /opt/1Password/1password-mcp /opt/1Password/pam-mcp
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "For browser integration, the SSH agent, CLI unlock and the MCP server,"
	elog "add your user to the onepassword and onepassword-mcp groups:"
	elog "    usermod -aG onepassword,onepassword-mcp <user>"
	elog "System unlock and CLI authorization need a polkit agent in your session."
}
