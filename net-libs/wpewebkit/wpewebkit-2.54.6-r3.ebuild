# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_REQ_USE="xml(+)"
PYTHON_COMPAT=( python3_{12..14} )
USE_RUBY="ruby32 ruby33 ruby34 ruby40"

inherit check-reqs flag-o-matic optfeature python-any-r1 ruby-single toolchain-funcs cmake

DESCRIPTION="WebKit port for embedding, with the WPEPlatform API"
HOMEPAGE="https://wpewebkit.org"
SRC_URI="https://wpewebkit.org/releases/${P}.tar.xz"

LICENSE="LGPL-2+ BSD"
# The 2.0 API (wpe-webkit-2.0, wpe-platform-2.0); the subslot follows
# libWPEWebKit-2.0's soname.
SLOT="2/1"
KEYWORDS="~amd64 ~arm64"

IUSE="avif drm examples gamepad +gstreamer +introspection jpegxl +keyring +lcms pdf +seccomp spell systemd +webrtc"
REQUIRED_USE="webrtc? ( gstreamer )"

# Tests do not run when built from tarballs
# https://bugs.webkit.org/show_bug.cgi?id=215986
RESTRICT="test"

# Dependencies are in Source/cmake/OptionsWPE.cmake.
#
# * Only the WPEPlatform API is built: the legacy libwpe API is deprecated
#   upstream since 2.54, and leaving it out drops libwpe.
#
# * The Wayland and headless platforms are always built; the DRM platform
#   (for running without a compositor) is the drm USE flag.
#
# * media-libs/mesa is for libgbm, which the GPU process and dmabuf
#   rendering need.
#
# * at-spi2-core provides atk and atk-bridge, for USE_ATK.
#
# * Speech synthesis is off: it needs Flite or LibSpiel.
#
# gst-plugins-good has autoaudiosink and the MP4 and Matroska/WebM
# demuxers; without autoaudiosink the web process aborts when a page plays
# audio. gst-plugins-pulse gives autoaudiosink a sink to pick: pulsesink
# outranks the others and works with PulseAudio and PipeWire's pulse server.
#
# WebRTC goes through GStreamer's webrtcbin (USE_GSTREAMER_WEBRTC), not
# libwebrtc. The build needs gstreamer-webrtc-1.0 from gst-plugins-bad and
# OpenSSL 3 (for SFrame); at run time it needs webrtcbin and its ICE,
# DTLS, SRTP and SCTP elements, and VP8/VP9 from gst-plugins-vpx. H.264
# calls also want an encoder (gst-plugins-x264 or gst-plugins-openh264).
RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-db/sqlite:3
	dev-libs/glib:2
	dev-libs/hyphen
	dev-libs/icu:=
	dev-libs/libgcrypt:0=
	dev-libs/libtasn1:=
	dev-libs/libxml2:2=
	dev-libs/libxslt
	dev-libs/wayland
	media-libs/fontconfig:1.0
	media-libs/freetype:2
	media-libs/harfbuzz:=[icu(+)]
	media-libs/libepoxy[egl(+)]
	media-libs/libjpeg-turbo:0=
	media-libs/libpng:0=
	media-libs/libwebp:=
	media-libs/mesa[opengl]
	media-libs/woff2
	net-libs/libsoup:3.0[introspection?]
	virtual/zlib:=
	x11-libs/libdrm
	x11-libs/libxkbcommon
	avif? ( media-libs/libavif:= )
	drm? (
		dev-libs/libinput:=
		virtual/libudev:=
	)
	gamepad? ( dev-libs/libmanette )
	gstreamer? (
		media-libs/gstreamer:1.0
		media-libs/gst-plugins-base:1.0[egl,opengl]
		media-plugins/gst-plugins-opus:1.0
		media-libs/gst-plugins-bad:1.0
		media-libs/gst-plugins-good:1.0
		media-plugins/gst-plugins-pulse:1.0
	)
	introspection? ( >=dev-libs/gobject-introspection-1.82.0-r2:= )
	jpegxl? ( media-libs/libjxl:= )
	keyring? ( app-crypt/libsecret )
	lcms? ( media-libs/lcms:2 )
	seccomp? (
		sys-apps/bubblewrap
		sys-libs/libseccomp
		sys-apps/xdg-dbus-proxy
	)
	spell? ( app-text/enchant:2 )
	systemd? ( sys-apps/systemd:= )
	webrtc? (
		>=dev-libs/openssl-3:0=
		media-plugins/gst-plugins-dtls:1.0
		media-plugins/gst-plugins-libnice:1.0
		media-plugins/gst-plugins-sctp:1.0
		media-plugins/gst-plugins-srtp:1.0
		media-plugins/gst-plugins-vpx:1.0
		media-plugins/gst-plugins-webrtc:1.0
	)
"
DEPEND="
	${RDEPEND}
	dev-libs/wayland-protocols
"
# Need real bison, not yacc
BDEPEND="
	${PYTHON_DEPS}
	${RUBY_DEPS}
	dev-lang/perl
	dev-util/glib-utils
	dev-util/gperf
	dev-util/unifdef
	dev-util/wayland-scanner
	sys-devel/bison
	sys-devel/gettext
	virtual/pkgconfig
"

CHECKREQS_DISK_BUILD="18G"

PATCHES=(
	# WPE shares the Soup credential store with GTK but lacks its CMake option.
	"${FILESDIR}/${P}-libsecret.patch"
	"${FILESDIR}/${P}-macos-dilation.patch"
)

pkg_pretend() {
	if [[ ${MERGE_TYPE} != "binary" ]] ; then
		if is-flagq "-g*" && ! is-flagq "-g*0" ; then
			einfo "Checking for sufficient disk space to build ${PN} with debugging CFLAGS"
			check-reqs_pkg_pretend
		fi
	fi
}

pkg_setup() {
	if [[ ${MERGE_TYPE} != "binary" ]] && is-flagq "-g*" && ! is-flagq "-g*0" ; then
		check-reqs_pkg_setup
	fi

	python-any-r1_pkg_setup
}

src_configure() {
	# Respect CC, otherwise fails on prefix #395875
	tc-export CC

	# ODR violations, bug 915230.
	# https://bugs.webkit.org/show_bug.cgi?id=233007
	filter-lto

	# Bug 965483
	if is-flagq '-g?(gdb)?([2-9])'; then
		replace-flags '-g?(gdb)?([2-9])' -g1
		ewarn "-g2+/-ggdb* *FLAGS replaced with -g1"
	fi

	# Try to use less memory, bug #469942
	append-ldflags $(test-flags-CCLD "-Wl,--no-keep-memory")

	# Use the newest Ruby with rubygems; see bug 513888.
	local rubyimpl
	local ruby_interpreter=""
	local RUBY
	for rubyimpl in ${USE_RUBY}; do
		if has_version -b "virtual/rubygems[ruby_targets_${rubyimpl}(-)]"; then
			RUBY="$(type -P ${rubyimpl})"
			ruby_interpreter="-DRUBY_EXECUTABLE=${RUBY}"
		fi
	done
	[[ -z ${ruby_interpreter} ]] && die "No suitable ruby interpreter found"
	# JavaScriptCore/Scripts/postprocess-asm runs another Ruby script
	# directly, so it doesn't respect RUBY_EXECUTABLE, bug #771744.
	sed -i -e "s:#!/usr/bin/env ruby:#!${RUBY}:" $(grep -rl "/usr/bin/env ruby" Source/JavaScriptCore || die) || die

	local mycmakeargs=(
		-DPython_EXECUTABLE="${PYTHON}"
		${ruby_interpreter}
		# If bubblewrap[suid] then portage makes it go-r and cmake find_program fails with that
		-DBWRAP_EXECUTABLE:FILEPATH="${EPREFIX}"/usr/bin/bwrap
		-DDBUS_PROXY_EXECUTABLE:FILEPATH="${EPREFIX}"/usr/bin/xdg-dbus-proxy
		-DPORT=WPE
		# Source/cmake/WebKitFeatures.cmake
		-DENABLE_API_TESTS=OFF
		-DENABLE_BUBBLEWRAP_SANDBOX=$(usex seccomp)
		-DENABLE_GAMEPAD=$(usex gamepad)
		-DENABLE_MINIBROWSER=$(usex examples)
		-DENABLE_PDFJS=$(usex pdf)
		-DENABLE_SPEECH_SYNTHESIS=OFF
		-DENABLE_SPELLCHECK=$(usex spell)
		-DENABLE_VIDEO=$(usex gstreamer)
		-DENABLE_WEB_AUDIO=$(usex gstreamer)
		-DENABLE_WEB_CODECS=$(usex gstreamer)
		-DENABLE_MEDIA_RECORDER=$(usex gstreamer)
		-DENABLE_MEDIA_STREAM=$(usex gstreamer)
		-DENABLE_WEBDRIVER=OFF # build failure in WebKitGTK 2.54.0
		-DENABLE_WEB_RTC=$(usex webrtc)
		-DUSE_AVIF=$(usex avif)
		-DUSE_JPEGXL=$(usex jpegxl)
		-DUSE_LCMS=$(usex lcms)
		-DUSE_WOFF2=ON
		# Source/cmake/GStreamerDependencies.cmake
		-DENABLE_MEDIA_TELEMETRY=OFF
		-DUSE_GSTREAMER=$(usex gstreamer)
		-DUSE_GSTREAMER_WEBRTC=$(usex webrtc)
		# Source/cmake/OptionsWPE.cmake
		-DENABLE_DOCUMENTATION=OFF
		-DENABLE_INTROSPECTION=$(usex introspection)
		-DENABLE_JOURNALD_LOG=$(usex systemd)
		-DENABLE_WPE_LEGACY_API=OFF
		-DENABLE_WPE_PLATFORM=ON
		-DENABLE_WPE_PLATFORM_DRM=$(usex drm)
		-DENABLE_WPE_PLATFORM_HEADLESS=ON
		-DENABLE_WPE_PLATFORM_WAYLAND=ON
		-DENABLE_WPE_QT_API=OFF
		-DUSE_ATK=ON
		-DUSE_FLITE=OFF
		-DUSE_GBM=ON
		-DUSE_LIBBACKTRACE=OFF
		-DUSE_LIBDRM=ON
		-DUSE_LIBHYPHEN=ON
		# Keeps HTTP authentication logins in the Secret Service
		-DUSE_LIBSECRET=$(usex keyring)
		-DUSE_SYSPROF_CAPTURE=OFF
	)

	# https://bugs.gentoo.org/761238
	append-cppflags -DNDEBUG

	WK_USE_CCACHE=NO cmake_src_configure
}

pkg_postinst() {
	optfeature "geolocation service (used at runtime if available)" "app-misc/geoclue"
	optfeature "Common Multimedia codecs" "media-plugins/gst-plugins-meta"
	optfeature "VAAPI encoding support" "media-libs/gst-plugins-bad[vaapi]"
	optfeature "MPEG-DASH support" "media-plugins/gst-plugins-dash"
	optfeature "HTTP live streaming (HLS) support" "media-plugins/gst-plugins-hls"
	use webrtc && optfeature "H.264 in WebRTC calls" "media-plugins/gst-plugins-x264" "media-plugins/gst-plugins-openh264"
}
