# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep-browser.git"
inherit git-r3 xdg zig

DESCRIPTION="Web browser for the WayStep compositor, built on WPE WebKit"
HOMEPAGE="https://github.com/iainh/waystep-browser"

LICENSE="GPL-2+"
# WayStep's toolkit includes its port of libXpm's XPM parser
LICENSE+=" MIT"
SLOT="0"

# The browser links wpe-webkit-2.0 with its libsoup, libdrm and
# gstreamer-1.0 (to check for the audio sink WebKit's media needs); the
# rest are the toolkit's.
DEPEND="
	>=net-libs/wpewebkit-2.54:2=
	dev-libs/glib:2
	dev-libs/wayland
	gnome-base/librsvg:2
	media-libs/fontconfig
	media-libs/freetype
	media-libs/gstreamer:1.0
	media-libs/libjpeg-turbo:=
	media-libs/libpng:=
	media-libs/libwebp:=
	media-libs/tiff:=
	net-libs/libsoup:3.0
	x11-libs/cairo
	x11-libs/libdrm
	x11-libs/libxkbcommon
"
# WayStep provides the theme, fonts and icons. Without gst-plugins-good's
# autoaudiosink the browser turns audio and video off.
RDEPEND="
	${DEPEND}
	gui-wm/waystep
	media-libs/gst-plugins-good:1.0
"
BDEPEND+="
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
"

src_unpack() {
	git-r3_src_unpack
	zig_live_src_unpack
}
