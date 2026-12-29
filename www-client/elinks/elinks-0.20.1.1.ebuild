# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
PYTHON_COMPAT=( python3+ )
inherit autotools python-any-r1

DESCRIPTION="Advanced and well-established text-mode web browser"
HOMEPAGE="https://github.com/rkd77/elinks"
SRC_URI="https://github.com/rkd77/elinks/releases/download/v0.20.1.1/elinks-0.20.1.1.tar.xz -> elinks-0.20.1.1.tar.xz"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="*"
IUSE="bittorrent brotli bzip2 debug finger ftp gopher gnutls gpm guile idn ipv6 javascript lua +mouse nls nntp perl ruby samba ssl +unicode X xml zlib"
BDEPEND="${AUTOTOOLS_DEPEND}
	virtual/pkgconfig
	sys-devel/gettext
	
"
RDEPEND="brotli? ( app-arch/brotli )
	bzip2? ( app-arch/bzip2 )
	gpm? ( sys-libs/ncurses sys-libs/gpm )
	guile? ( dev-scheme/guile )
	idn? ( net-dns/libidn2 )
	javascript? ( <dev-lang/spidermonkey-141.0 )
	lua? ( dev-lang/lua )
	perl? ( dev-lang/perl )
	ruby? ( dev-lang/ruby dev-ruby/rubygems )
	samba? ( net-fs/samba )
	ssl? (
	  !gnutls? ( dev-libs/openssl )
	  gnutls? ( dev-libs/libgcrypt net-libs/gnutls )
	)
	X? ( x11-libs/libX11 x11-libs/libXt )
	xml? ( dev-libs/expat )
	zlib? ( sys-libs/zlib )
	
"
DEPEND="${RDEPEND}
	${PYTHON_DEPS}
	
"
src_prepare() {
	default
	sed -i -e 's/-Werror//' configure.ac || die
	eautoreconf
}

src_configure() {
	local myconf=(
		--sysconfdir=/etc/elinks
		--enable-leds
		--enable-88-colors
		--enable-256-colors
		--enable-true-color
		--enable-html-highlight
		$(use_with gpm)
		$(use_with brotli)
		$(use_with bzip2 bzlib)
		$(use_with guile)
		$(use_with idn idn2)
		$(use_with javascript spidermonkey)
		$(use_with lua luapkg lua)
		$(use_with perl)
		$(use_with ruby)
		$(use_with X x)
		$(use_with zlib)
		$(use_enable bittorrent)
		$(use_enable finger)
		$(use_enable ftp)
		$(use_enable gopher)
		$(use_enable ipv6)
		$(use_enable mouse)
		$(use_enable nls)
		$(use_enable nntp)
		$(use_enable samba smb)
		$(use_enable xml xbel)
		$(use_enable unicode utf-8)
		--without-tre
		--without-zstd
	)

	if use debug ; then
		myconf+=( --enable-debug )
	else
		myconf+=( --enable-fastmem )
	fi

	if use ssl ; then
		if use gnutls ; then
			myconf+=( --with-gnutls )
		else
			myconf+=( --with-openssl=/usr )
		fi
	else
		myconf+=( --without-openssl --without-gnutls )
	fi

	econf "${myconf[@]}"
}

src_compile() {
	emake V=1
}

src_install() {
	emake V=1 DESTDIR="${D}" install

	insinto /etc/elinks
	newins contrib/keybind-full.conf keybind-full.sample
	newins contrib/keybind.conf keybind.conf.sample

	dodoc AUTHORS BUGS ChangeLog INSTALL NEWS README.md SITES THANKS TODO doc/*.*
	docinto contrib ; dodoc contrib/{README,colws.diff,elinks[-.]vim*}
	docinto contrib/lua ; dodoc contrib/lua/{*.lua,elinks-remote}
	docinto contrib/conv ; dodoc contrib/conv/*.*
	docinto contrib/guile ; dodoc contrib/guile/*.scm

	# elinks uses an internal copy of gettext which ships files that may
	# collide with the system's gettext (https://bugs.gentoo.org/635090)
	rm -f "${ED}/usr/share/locale/locale.alias" "${ED}/usr/$(get_libdir)/charset.alias" || die
}

pkg_postinst() {
	elog "You may want to convert your html.cfg and links.cfg of"
	elog "Links or older ELinks versions to the new ELinks elinks.conf"
	elog "using /usr/share/doc/elinks-0.20.1.1/contrib/conv/conf-links2elinks.pl"
	elog
	elog "Please have a look at /etc/elinks/keybind-full.sample and"
	elog "/etc/elinks/keybind.conf.sample for some bindings examples."
	elog
	elog "You will have to set your TERM variable to 'xterm-256color'"
	elog "to be able to use 256 colors in elinks."
}


# vim: filetype=ebuild
