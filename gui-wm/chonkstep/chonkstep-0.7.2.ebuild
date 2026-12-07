# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	adler2@2.0.1
	ahash@0.8.12
	aho-corasick@1.1.5
	aliasable@0.1.3
	android-activity@0.6.1
	android-properties@0.2.2
	appendlist@1.4.0
	approx@0.4.0
	arrayref@0.3.9
	arrayvec@0.7.8
	as-raw-xcb-connection@1.0.1
	async-broadcast@0.7.2
	async-channel@2.5.0
	async-executor@1.14.0
	async-io@2.6.0
	async-lock@3.4.2
	async-process@2.5.0
	async-recursion@1.1.1
	async-signal@0.2.14
	async-task@4.7.1
	async-trait@0.1.92
	atomic-waker@1.1.2
	atomic_float@1.1.0
	autocfg@1.5.1
	bitflags@1.3.2
	bitflags@2.13.1
	block-buffer@0.10.4
	block-buffer@0.12.1
	block2@0.5.1
	blocking@1.7.0
	bumpalo@3.20.3
	bytemuck@1.25.2
	bytemuck_derive@1.12.0
	byteorder-lite@0.1.0
	bytes@1.12.1
	calloop-wayland-source@0.3.0
	calloop@0.13.0
	calloop@0.14.4
	cc@1.4.4
	cfg-if@1.0.4
	cfg_aliases@0.2.2
	cgmath@0.18.0
	chacha20@0.10.2
	color_quant@1.1.0
	combine@4.6.8
	concurrent-queue@2.5.0
	const-oid@0.10.2
	core-foundation-sys@0.8.7
	core-foundation@0.9.4
	core-graphics-types@0.1.3
	core-graphics@0.23.2
	core_maths@0.1.1
	cosmic-text@0.19.0
	cpufeatures@0.2.17
	cpufeatures@0.3.1
	crc32fast@1.5.0
	crossbeam-utils@0.8.22
	crypto-common@0.1.7
	crypto-common@0.2.2
	cursor-icon@1.2.0
	data-encoding@2.11.1
	digest@0.10.7
	digest@0.11.3
	dispatch@0.2.0
	dlib@0.5.3
	downcast-rs@1.2.1
	dpi@0.1.2
	drm-ffi@0.9.1
	drm-fourcc@2.2.0
	drm-sys@0.8.1
	drm@0.14.1
	encoding_rs@0.8.35
	endi@1.1.1
	enumflags2@0.7.12
	enumflags2_derive@0.7.12
	equivalent@1.0.2
	errno@0.3.14
	event-listener-strategy@0.5.4
	event-listener@5.4.2
	fastrand@2.5.0
	fdeflate@0.3.7
	find-msvc-tools@0.1.11
	flate2@1.1.9
	font-types@0.11.3
	font-types@0.12.4
	fontconfig-parser@0.5.8
	fontdb@0.23.0
	foreign-types-macros@0.2.4
	foreign-types-shared@0.3.1
	foreign-types@0.5.0
	futures-core@0.3.34
	futures-io@0.3.34
	futures-lite@2.6.1
	futures-task@0.3.34
	futures-util@0.3.34
	gbm-sys@0.4.0
	gbm@0.18.0
	generic-array@0.14.7
	gethostname@1.1.0
	getrandom@0.3.4
	getrandom@0.4.3
	gif@0.14.2
	gl_generator@0.14.0
	harfrust@0.5.2
	hashbrown@0.17.1
	hermit-abi@0.3.9
	hermit-abi@0.5.2
	hex@0.4.3
	http@1.5.0
	httparse@1.10.1
	hybrid-array@0.4.14
	image-webp@0.2.4
	image@0.25.10
	indexmap@2.14.0
	input-sys@1.19.0
	input@0.9.1
	io-lifetimes@1.0.11
	itoa@1.0.18
	jni-macros@0.22.4
	jni-sys-macros@0.4.1
	jni-sys@0.3.1
	jni-sys@0.4.1
	jni@0.22.4
	jobserver@0.1.35
	js-sys@0.3.104
	khronos_api@3.1.0
	lazy_static@1.5.0
	libc@0.2.189
	libloading@0.8.9
	libm@0.2.16
	libredox@0.1.21
	libseat-sys@0.2.0
	libseat@0.2.4
	libudev-sys@0.1.4
	linebender_resource_handle@0.1.1
	linux-raw-sys@0.12.1
	linux-raw-sys@0.4.15
	linux-raw-sys@0.9.4
	log@0.4.33
	matchers@0.2.0
	memchr@2.8.3
	memmap2@0.9.11
	memoffset@0.9.1
	miniz_oxide@0.8.9
	moxcms@0.8.1
	ndk-context@0.1.1
	ndk-sys@0.6.0+11769913
	ndk@0.9.0
	nu-ansi-term@0.50.3
	num-traits@0.2.19
	num_enum@0.7.6
	num_enum_derive@0.7.6
	objc-sys@0.3.5
	objc2-app-kit@0.2.2
	objc2-cloud-kit@0.2.2
	objc2-contacts@0.2.2
	objc2-core-data@0.2.2
	objc2-core-image@0.2.2
	objc2-core-location@0.2.2
	objc2-encode@4.1.0
	objc2-foundation@0.2.2
	objc2-link-presentation@0.2.2
	objc2-metal@0.2.2
	objc2-quartz-core@0.2.2
	objc2-symbols@0.2.2
	objc2-ui-kit@0.2.2
	objc2-uniform-type-identifiers@0.2.2
	objc2-user-notifications@0.2.2
	objc2@0.5.2
	object@0.37.3
	once_cell@1.21.4
	orbclient@0.3.55
	ordered-stream@0.2.0
	parking@2.2.1
	percent-encoding@2.3.2
	pin-project-internal@1.1.13
	pin-project-lite@0.2.17
	pin-project@1.1.13
	piper@0.2.5
	pkg-config@0.3.34
	plain@0.2.3
	png@0.17.16
	png@0.18.1
	polling@3.11.0
	ppv-lite86@0.2.21
	proc-macro-crate@3.5.0
	proc-macro2@1.0.107
	profiling-procmacros@1.0.18
	profiling@1.0.18
	pxfm@0.1.30
	quick-error@2.0.1
	quick-xml@0.41.0
	quote@1.0.47
	r-efi@5.3.0
	r-efi@6.0.0
	rand@0.10.2
	rand@0.9.5
	rand_chacha@0.9.0
	rand_core@0.10.1
	rand_core@0.9.5
	rangemap@1.8.0
	raw-window-handle@0.6.2
	read-fonts@0.37.0
	read-fonts@0.41.0
	redox_syscall@0.4.1
	redox_syscall@0.9.3
	regex-automata@0.4.18
	regex-syntax@0.8.11
	regex@1.13.1
	roxmltree@0.20.0
	rustc-hash@2.1.3
	rustc_version@0.4.1
	rustix@0.38.44
	rustix@1.1.4
	rustversion@1.0.23
	same-file@1.0.6
	scoped-tls@1.0.1
	scopeguard@1.2.0
	self_cell@1.3.0
	semver@1.0.28
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_json@1.0.151
	serde_repr@0.1.21
	serde_spanned@1.1.1
	sha1@0.11.0
	sha2@0.10.9
	sharded-slab@0.1.7
	shlex@2.0.1
	signal-hook-registry@1.4.8
	signal-hook@0.4.4
	simd-adler32@0.3.10
	simd_cesu8@1.2.0
	simdutf8@0.1.5
	skrifa@0.40.0
	skrifa@0.44.0
	slab@0.4.12
	slotmap@1.1.1
	smallvec@1.15.2
	smithay-client-toolkit@0.19.2
	smol_str@0.2.2
	smol_str@0.3.6
	strict-num@0.1.1
	swash@0.2.10
	syn@2.0.119
	syn@3.0.3
	sys-locale@0.3.2
	tempfile@3.27.0
	thiserror-impl@1.0.69
	thiserror-impl@2.0.20
	thiserror@1.0.69
	thiserror@2.0.20
	thread_local@1.1.10
	tiny-skia-path@0.11.4
	tiny-skia@0.11.4
	tinyvec@1.12.0
	tinyvec_macros@0.1.1
	toml@0.9.12+spec-1.1.0
	toml_datetime@0.7.5+spec-1.1.0
	toml_datetime@1.1.1+spec-1.1.0
	toml_edit@0.25.13+spec-1.1.0
	toml_parser@1.1.3+spec-1.1.0
	toml_writer@1.1.2+spec-1.1.0
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing-log@0.2.0
	tracing-subscriber@0.3.23
	tracing@0.1.44
	ttf-parser@0.25.1
	tungstenite@0.30.0
	typenum@1.20.1
	udev@0.9.3
	uds_windows@1.2.1
	unicode-bidi@0.3.18
	unicode-ident@1.0.24
	unicode-linebreak@0.1.5
	unicode-script@0.5.8
	unicode-segmentation@1.13.3
	uuid@1.26.0
	valuable@0.1.1
	version_check@0.9.5
	walkdir@2.5.0
	wasip2@1.0.4+wasi-0.2.12
	wasm-bindgen-futures@0.4.77
	wasm-bindgen-macro-support@0.2.127
	wasm-bindgen-macro@0.2.127
	wasm-bindgen-shared@0.2.127
	wasm-bindgen@0.2.127
	wayland-backend@0.3.17
	wayland-client@0.31.15
	wayland-csd-frame@0.3.0
	wayland-cursor@0.31.14
	wayland-egl@0.32.11
	wayland-protocols-misc@0.3.12
	wayland-protocols-plasma@0.3.12
	wayland-protocols-wlr@0.3.12
	wayland-protocols@0.32.13
	wayland-scanner@0.31.11
	wayland-server@0.31.14
	wayland-sys@0.31.11
	web-sys@0.3.104
	web-time@1.1.0
	weezl@0.1.12
	winapi-util@0.1.11
	windows-link@0.2.1
	windows-sys@0.48.0
	windows-sys@0.52.0
	windows-sys@0.59.0
	windows-sys@0.61.2
	windows-targets@0.48.5
	windows-targets@0.52.6
	windows_aarch64_gnullvm@0.48.5
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.48.5
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.48.5
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.48.5
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.48.5
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.48.5
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.48.5
	windows_x86_64_msvc@0.52.6
	winit@0.30.13
	winnow@0.7.15
	winnow@1.0.4
	wit-bindgen@0.57.1
	x11-dl@2.21.0
	x11rb-protocol@0.13.2
	x11rb@0.13.2
	xcursor@0.3.11
	xkbcommon-dl@0.4.2
	xkbcommon@0.8.0
	xkeysym@0.2.1
	xml-rs@0.8.29
	yazi@0.2.1
	zbus@5.19.0
	zbus_macros@5.19.0
	zbus_names@4.3.4
	zcheapstr@1.1.0
	zeno@0.3.3
	zerocopy-derive@0.8.56
	zerocopy@0.8.56
	zmij@1.0.23
	zune-core@0.5.3
	zune-jpeg@0.5.15
	zvariant@5.15.0
	zvariant_derive@5.15.0
	zvariant_utils@4.2.0
"

inherit cargo optfeature

MY_P="${PN}-preview-v${PV}"

DESCRIPTION="Floating Wayland compositor and window manager, a Hyprland drop-in for Omarchy"
HOMEPAGE="https://github.com/chriskearney/chonkstep"
SRC_URI="
	https://github.com/chriskearney/chonkstep/archive/refs/tags/preview-v${PV}.tar.gz -> ${MY_P}.tar.gz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/${MY_P}"

LICENSE="GPL-3"
# Bundled theme fonts
LICENSE+=" OFL-1.1"
# Dependent crate licenses
LICENSE+=" Apache-2.0 BSD-2 BSD ISC MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
# The suite boots nested compositors and needs a live session.
RESTRICT="test"

# What the binaries link.
DEPEND="
	dev-libs/libinput:=
	media-libs/mesa[opengl]
	sys-auth/seatd:=
	virtual/libudev:=
	x11-libs/libxkbcommon
"
# Loaded at runtime (EGL, Wayland client libraries for nested mode), and
# what the session scripts and screenshot tools exec.
RDEPEND="
	${DEPEND}
	app-misc/wayland-utils
	app-shells/bash
	dev-libs/wayland
	gui-apps/wl-clipboard
	gui-terms/foot
	media-fonts/dejavu
	media-libs/libglvnd
	media-video/ffmpeg
	sys-apps/dbus
	sys-apps/hwdata
	x11-base/xwayland
	x11-libs/libnotify
	x11-misc/xdg-user-dirs
	x11-misc/xdg-utils
"
BDEPEND="virtual/pkgconfig"

src_compile() {
	# The tag archive has no .git to describe.
	export CHONKSTEP_GIT_DESCRIBE="v${PV}"
	cargo_src_compile --workspace \
		--bin chonkstep \
		--bin chonkstep-wayland \
		--bin chonk-about \
		--bin omarchy-export-themes
}

src_install() {
	local bin
	for bin in chonkstep chonkstep-wayland chonk-about omarchy-export-themes; do
		dobin "$(cargo_target_dir)/${bin}"
	done
	dobin scripts/chonkrec scripts/chonkstep-bugreport \
		scripts/omarchy-install-desktop-chonkstep scripts/omarchy-remove-desktop-chonkstep

	# The session entries and scripts expect this path.
	exeinto /usr/lib/chonkstep
	doexe scripts/{xsession.sh,wayland-session.sh,chonkstep-session,reload.sh,restart.sh,verify-install.sh}

	insinto /usr/share/xsessions
	newins - chonkstep.desktop <<-EOF
		[Desktop Entry]
		Name=chonkstep
		Comment=ChonkStep window manager on X11
		Exec=/usr/lib/chonkstep/xsession.sh
		TryExec=/usr/lib/chonkstep/xsession.sh
		Type=Application
	EOF
	insinto /usr/share/wayland-sessions
	newins - chonkstep.desktop <<-EOF
		[Desktop Entry]
		Name=chonkstep (Wayland)
		Comment=ChonkStep as a native Wayland compositor
		Exec=/usr/lib/chonkstep/chonkstep-session
		TryExec=/usr/lib/chonkstep/chonkstep-session
		DesktopNames=chonkstep
		Type=Application
	EOF
	newins - chonkstep-uwsm.desktop <<-EOF
		[Desktop Entry]
		Name=chonkstep (uwsm)
		Comment=ChonkStep managed by the Universal Wayland Session Manager
		Exec=uwsm start -g -1 -e -D chonkstep chonkstep.desktop
		TryExec=uwsm
		DesktopNames=chonkstep
		Type=Application
	EOF

	insinto /usr/share/xdg-desktop-portal/portals
	doins packaging/portal/chonkstep.portal
	insinto /usr/share/xdg-desktop-portal
	doins packaging/portal/chonkstep-portals.conf

	insinto /usr/share/sddm/themes/chonkstep
	doins packaging/sddm/chonkstep/{Main.qml,metadata.desktop,theme.conf}
	# Templates the omarchy-install-desktop-chonkstep script copies.
	insinto /usr/share/chonkstep/sddm
	doins packaging/sddm/zz-chonkstep-{theme,autologin}.conf
	insinto /usr/share/chonkstep/systemd
	newins packaging/systemd/sddm.service.d/90-chonkstep-resilience.conf \
		90-chonkstep-sddm-resilience.conf

	# Omarchy loads plugins from ~/.config/omarchy/plugins, so these are
	# shipped for users to link from there.
	local plugin
	for plugin in omarchy/plugins/*/; do
		insinto "/usr/share/chonkstep/${plugin%/}"
		doins $(find "${plugin}" -maxdepth 1 -type f || die)
	done

	dodoc README.md CHANGELOG.md docs/config.example.toml \
		docs/{quickstart,keybindings,capture,gestures,instrument-platform,dockapp-protocol}.md \
		docs/{xwayland-compatibility,screen-sharing,idle-inhibition,night-light}.md \
		docs/{hyprland-ipc,hyprland-config,omarchy-integration,appearance,modern-themes}.md \
		docs/{system7-themes,decoration-styles,control-socket,memory,logging}.md
	newdoc omarchy/README.md omarchy-plugins.md
}

pkg_postinst() {
	optfeature "screen sharing and portal screenshots" \
		"sys-apps/xdg-desktop-portal gui-libs/xdg-desktop-portal-wlr media-video/pipewire"
	optfeature "the NeXTSTEP dock" gui-apps/chonk-dock
	optfeature "screen recording with chonkrec" gui-apps/wf-recorder
	optfeature "the X11 session" x11-base/xorg-server
	optfeature "a session locker" gui-apps/swaylock
	optfeature "reviewing saved screenshots" media-gfx/imv
	optfeature "the agent session service and capture helpers" dev-lang/python
	optfeature "managed Wayland sessions" gui-apps/uwsm
	optfeature "watching the control socket" net-misc/socat
	optfeature "the NeXT Lavender theme typeface" media-fonts/urw-fonts
	optfeature "the terminal typeface the themes configure" media-fonts/jetbrains-mono
	optfeature "fallback glyph coverage" media-fonts/noto
}
