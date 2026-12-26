# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

EGIT_REPO_URI="https://github.com/iainh/wifid.git"
RUST_MIN_VER="1.89.0"
inherit cargo git-r3 systemd

DESCRIPTION="Small, fast network manager for systemd systems: Ethernet, Wi-Fi and DHCP"
HOMEPAGE="https://github.com/iainh/wifid"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0 Unlicense
"
SLOT="0"

# DNS goes to systemd-resolved, passphrases are sealed with systemd-creds,
# and suspend is followed through logind.
RDEPEND="sys-apps/systemd"

src_unpack() {
	git-r3_src_unpack
	pushd "${S}" > /dev/null || die
	cargo_live_src_unpack
	popd > /dev/null || die
}

src_prepare() {
	default
	# The units point at the design document; Portage installs it per version.
	sed -i "s|/usr/share/doc/wifid/|/usr/share/doc/${PF}/|" systemd/*.service || die
}

src_install() {
	dobin "$(cargo_target_dir)"/{wifid,wifictl}
	systemd_dounit systemd/wifid.service systemd/wifid.socket systemd/wifid-wait-online.service

	# Lets wifid answer NetworkManager's online-state queries on D-Bus.
	insinto /usr/share/dbus-1/system.d
	doins dbus/wifid.conf

	dodoc docs/design.md
	docompress -x /usr/share/doc/${PF}/design.md
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "wifid replaces NetworkManager, iwd, wpa_supplicant and systemd-networkd,"
		elog "and starting it stops them. To switch:"
		elog "  systemctl disable NetworkManager iwd NetworkManager-wait-online"
		elog "  systemctl enable --now wifid.service wifid-wait-online.service"
		elog "Programs that read /etc/resolv.conf need it to point to systemd-resolved:"
		elog "  ln -sf ../run/systemd/resolve/stub-resolv.conf /etc/resolv.conf"
		elog "Members of the wheel group may change connections with wifictl;"
		elog "set admin_group in /etc/wifid/wifid.toml to use another group."
	fi
}
