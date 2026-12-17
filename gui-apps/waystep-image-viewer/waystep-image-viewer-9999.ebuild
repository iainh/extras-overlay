# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.17"
# The build compiles C sources and translates C headers.
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="https://github.com/iainh/waystep-image-viewer.git"
inherit git-r3 optfeature xdg zig

DESCRIPTION="Image viewer for the WayStep compositor"
HOMEPAGE="https://github.com/iainh/waystep-image-viewer"

LICENSE="GPL-2+"
# WayStep's toolkit includes its port of libXpm's XPM parser
LICENSE+=" MIT"
SLOT="0"

# gdk-pixbuf reads GIFs and saves edited JPEG and TIFF pictures.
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
	sys-apps/dbus
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2[gif,jpeg,tiff]
	x11-libs/libxkbcommon
"
# WayStep provides the theme, fonts and waystep-setbg.
RDEPEND="
	${DEPEND}
	gui-wm/waystep
"
BDEPEND+="
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
"

# The picture types WayStep opens in the viewer: those in its desktop file
# that it reads without optional gdk-pixbuf loaders.
DEFAULT_MIME_TYPES=(
	image/png image/jpeg image/gif image/webp image/tiff image/bmp
	image/x-icon image/svg+xml image/svg+xml-compressed image/x-xpixmap
	image/x-portable-pixmap image/x-portable-graymap image/x-portable-bitmap
	image/x-portable-anymap image/x-tga
)

src_unpack() {
	git-r3_src_unpack
	zig_live_src_unpack
}

src_install() {
	zig_src_install

	# WayStep sets XDG_CURRENT_DESKTOP=waystep, so xdg-open, GIO and
	# waystep-default read this before mimeapps.list. A default in the
	# user's own mimeapps.list still wins.
	local mime
	{
		echo "[Default Applications]"
		for mime in "${DEFAULT_MIME_TYPES[@]}"; do
			grep -q "[=;]${mime};" "${ED}"/usr/share/applications/waystep-image-viewer.desktop \
				|| die "${mime} is not in the desktop file's MimeType"
			echo "${mime}=waystep-image-viewer.desktop"
		done
	} > "${T}"/waystep-mimeapps.list || die
	insinto /usr/share/applications
	doins "${T}"/waystep-mimeapps.list
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "Open and Open With through the desktop portal" sys-apps/xdg-desktop-portal-gtk
	optfeature "JPEG XL pictures" "media-libs/libjxl[gdk-pixbuf]"
	optfeature "AVIF pictures" "media-libs/libavif[gdk-pixbuf]"
	optfeature "HEIF pictures" "media-libs/libheif[gdk-pixbuf]"
}
