# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep-display-manager.git"
inherit git-r3 systemd tmpfiles zig

DESCRIPTION="Display manager for Wayland sessions in the style of WayStep"
HOMEPAGE="https://github.com/iainh/waystep-display-manager"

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
	sys-libs/pam
	x11-libs/cairo
	x11-libs/libxkbcommon
"
# The login screen runs in "waystep --locked", which only the live WayStep
# has. Logins go through pam_systemd and logind.
RDEPEND="
	${DEPEND}
	acct-user/waystep-greeter
	>=gui-wm/waystep-9999
	sys-apps/systemd[pam]
"
BDEPEND+="
	>=dev-libs/wayland-protocols-1.36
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
		# Relative to the /usr prefix, so the settings and PAM services go
		# to /etc and it reads WayStep's defaults in /etc/waystep.
		-Dsysconfdir=../etc
		# The build installs no libraries, only the systemd unit and
		# tmpfiles entry, which belong in /usr/lib rather than lib64.
		--prefix-lib-dir lib/
	)

	zig_src_configure
}

src_install() {
	zig_src_install
	dodoc README.md

	# acct-user/waystep-greeter creates the user and its home.
	rm -r "${ED}"/usr/lib/sysusers.d || die
	[[ -f ${ED}$(systemd_get_systemunitdir)/waystep-dm.service ]] || die
}

pkg_postinst() {
	tmpfiles_process waystep-dm.conf

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "To log in with waystep-dm, replace your current display manager:"
		elog "  systemctl disable <current display manager>"
		elog "  systemctl enable waystep-dm"
		elog "Settings are in /etc/waystep-dm.conf. If it does not start,"
		elog "\"journalctl -u waystep-dm\" says why."
	fi
}
