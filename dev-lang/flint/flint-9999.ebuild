# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
ZIG_SLOT="0.17"
ZIG_NEEDS_LLVM=1
EGIT_REPO_URI="ssh://git@github.com/iainh/flint.git"
inherit git-r3 python-any-r1 toolchain-funcs zig

DESCRIPTION="Flint compiler, language server and Tree-sitter grammar"
HOMEPAGE="https://github.com/iainh/flint"

LICENSE="all-rights-reserved"
SLOT="0"
IUSE="test"
RESTRICT="mirror bindist !test? ( test )"

RDEPEND="
	dev-vcs/git
	>=llvm-core/clang-15
	sys-libs/glibc
"
BDEPEND+="
	>=dev-util/tree-sitter-cli-0.25.10
	test? ( ${PYTHON_DEPS} >=llvm-core/clang-15 )
"

src_unpack() {
	git-r3_src_unpack
	zig_live_src_unpack
}

src_configure() {
	# Explicit CRT filenames make Zig 0.17 embed startup symbols in each
	# runtime object. The final cc link supplies them again.
	sed -i -E 's/^(crt(begin|end)_obj=).*/\1/' "${T}/zig_libc.txt" || die

	# flint lsp resolves standard library sources relative to bin/ even on lib64.
	local my_zbs_args=( --prefix-lib-dir lib )
	zig_src_configure
}

src_compile() {
	zig_src_compile
	cd tree-sitter-flint || die
	tree-sitter generate src/grammar.json || die
	$(tc-getCC) ${CPPFLAGS} ${CFLAGS} -fPIC -shared -Isrc ${LDFLAGS} \
		-Wl,-soname,libtree-sitter-flint.so src/parser.c src/scanner.c \
		-o libtree-sitter-flint.so || die
}

src_test() {
	python_setup
	local flint="${BUILD_DIR}${EPREFIX}/usr/bin/flint"
	python3 tests/lsp.py "${flint}" || die
	pushd examples/receipt >/dev/null || die
	local result
	result=$("${flint}" run <<< 200) || die
	[[ ${result} == 'tax=26 total=226' ]] || die "Unexpected receipt: ${result}"
	popd >/dev/null || die

	cd tree-sitter-flint || die
	local -x CC=$(tc-getBUILD_CC)
	tree-sitter test || die
	python3 -B test/fixtures.py || die
}

src_install() {
	zig_src_install
	dodoc WRITING_FLINT.md
	cd tree-sitter-flint || die
	local parser=/usr/$(get_libdir)/libtree-sitter-flint.so
	dolib.so libtree-sitter-flint.so
	insinto /usr/share/tree-sitter/queries/flint
	doins queries/*.scm

	dosym -r "${parser}" /usr/share/nvim/site/parser/flint.so
	dosym -r /usr/share/tree-sitter/queries/flint /usr/share/nvim/site/queries/flint
	insinto /usr/share/nvim/site/ftdetect
	newins "${FILESDIR}/ftdetect.lua" flint.lua
	insinto /usr/share/nvim/site/lsp
	newins "${FILESDIR}/lsp.lua" flint.lua

	dosym -r "${parser}" /usr/$(get_libdir)/helix/flint.so
	dosym -r "${parser}" /usr/share/nucleotide/runtime/grammars/flint.so
	local editor
	for editor in helix nucleotide; do
		dosym -r /usr/share/tree-sitter/queries/flint /usr/share/${editor}/runtime/queries/flint
	done
}

pkg_postinst() {
	elog "Neovim 0.11+: add vim.lsp.enable('flint') to init.lua."
	elog "Helix and Nucleotide: copy the configuration from ${HOMEPAGE}#helix"
	elog "to ~/.config/helix/languages.toml."
}
