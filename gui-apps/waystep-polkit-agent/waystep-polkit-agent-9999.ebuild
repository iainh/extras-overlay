# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep-polkit-agent.git"
inherit git-r3 optfeature systemd zig

DESCRIPTION="Polkit authentication agent for the WayStep compositor"
HOMEPAGE="https://github.com/iainh/waystep-polkit-agent"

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
	sys-auth/polkit
	x11-libs/cairo
	x11-libs/libxkbcommon
"
# WayStep provides the theme and fonts, and waystep-session.target, which
# starts the agent's user unit.
RDEPEND="
	${DEPEND}
	gui-wm/waystep
"
BDEPEND+="
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
"

src_unpack() {
	git-r3_src_unpack
	zig_live_src_unpack
}

src_install() {
	# The binary, the user unit in /usr/share/systemd/user and the
	# system-bus policy for Use Password. The policy only lets the agent
	# own its name; pam_fprintd decides whether it gets a token.
	zig_src_install

	# Every user's WayStep session starts the agent.
	insinto /usr/lib/systemd/user-preset
	newins - 80-waystep-polkit-agent.preset <<-EOF
		enable waystep-polkit-agent.service
	EOF
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		systemctl --root="${ROOT:-/}" --global preset waystep-polkit-agent.service \
			>/dev/null 2>&1 ||
			ewarn "Enable the agent for every user: systemctl --global enable waystep-polkit-agent.service"
		elog "The agent starts with the next WayStep session, or now with"
		elog "  systemctl --user start waystep-polkit-agent.service"
		elog "Remove an earlier copy in /usr/local (bin/waystep-polkit-agent and"
		elog "share/systemd/user/waystep-polkit-agent.service), which runs instead."
	fi

	optfeature "fingerprints and Touch ID in authentication prompts" sys-auth/fprintd
}
