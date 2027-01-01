# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Meta package for the WayStep compositor and its programs"
HOMEPAGE="https://github.com/iainh/waystep"

LICENSE="metapackage"
SLOT="0"

RDEPEND="
	gui-apps/waystep-activity-monitor
	gui-apps/waystep-browser
	gui-apps/waystep-clock
	gui-apps/waystep-control-centre
	gui-apps/waystep-display-manager
	gui-apps/waystep-file-manager
	gui-apps/waystep-image-viewer
	gui-apps/waystep-lock
	gui-apps/waystep-mixer
	gui-apps/waystep-polkit-agent
	gui-apps/waystep-tray
	gui-wm/waystep
	x11-themes/waystep-icon-theme
"
