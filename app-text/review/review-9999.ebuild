# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

EGIT_REPO_URI="https://github.com/iainh/review.git"
RUST_MIN_VER="1.95.0"
inherit cargo desktop git-r3 optfeature xdg

DESCRIPTION="Lightweight, hardware-accelerated PDF viewer"
HOMEPAGE="https://github.com/iainh/review"

LICENSE="AGPL-3"
# MuPDF, built from mupdf-sys, and the libraries it bundles
LICENSE+=" AGPL-3+ BSD-2 FTL IJG MIT ZLIB"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 BSD ISC MPL-2.0 OFL-1.1 Unicode-3.0 UbuntuFontLicense-1.0
"
SLOT="0"
# Many tests need a Wayland session.
RESTRICT="test"

DEPEND="media-libs/fontconfig"
# winit and wgpu load these at runtime.
RDEPEND="
	${DEPEND}
	dev-libs/wayland
	media-libs/libglvnd
	media-libs/vulkan-loader
	x11-libs/libxkbcommon
"
# bindgen generates MuPDF's bindings with libclang.
BDEPEND="
	llvm-core/clang
	virtual/pkgconfig
"

src_unpack() {
	git-r3_src_unpack
	pushd "${S}" > /dev/null || die
	cargo_live_src_unpack
	popd > /dev/null || die
}

src_install() {
	cargo_src_install

	newicon -s 1024 assets/review.png review.png
	newicon -s 256 assets/review-256.png review.png
	domenu platform/linux/review.desktop

	# Make Review the default PDF viewer in WayStep sessions. WayStep sets
	# XDG_CURRENT_DESKTOP=waystep, so xdg-open, GIO and waystep-default read
	# this. The image viewer's list in /usr/share/applications is read after
	# it, and a default in the user's own mimeapps.list still wins.
	insinto /etc/xdg
	newins - waystep-mimeapps.list <<-EOF
		[Default Applications]
		application/pdf=review.desktop
	EOF

	dodoc README.md
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "Open through the desktop portal's file chooser" sys-apps/xdg-desktop-portal-gtk
	optfeature "Open without a desktop portal" gnome-extra/zenity
	optfeature "printing" x11-libs/gtk+:3
	optfeature "OCR of scanned pages" app-text/tesseract
}
