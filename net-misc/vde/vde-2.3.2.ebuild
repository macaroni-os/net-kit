# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
PYTHON_COMPAT=( python3+ )
inherit autotools python-any-r1 user systemd

DESCRIPTION="Virtual distributed ethernet emulator for emulators like qemu, bochs, and uml"
HOMEPAGE="http://vde.sourceforge.net/"
SRC_URI="https://download.sourceforge.net/vde/vde2/vde2-2.3.2.tar.bz2 -> vde2-2.3.2.tar.bz2"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="*"
PATCHES=(
	"${FILESDIR}/vde-2.3.2-gcc16-py3-openssl3.patch"
)
IUSE="pcap python selinux ssl static-libs systemd"
BDEPEND="virtual/pkgconfig
"
RDEPEND="pcap? ( net-libs/libpcap )
	python? ( ${PYTHON_DEPS} )
	ssl? ( dev-libs/openssl:= )
	selinux? ( sec-policy/selinux-vde )
	
"
DEPEND="${RDEPEND}
"
S="${WORKDIR}/vde2-2.3.2"
pkg_setup() {
	enewgroup qemu
	python-any-r1_pkg_setup
}
src_prepare() {
	default
	eautoreconf
}
src_configure() {
	export CFLAGS="${CFLAGS} -std=gnu11"
	local myeconfargs=(
		$(use_enable pcap)
		$(use_enable python)
		$(use_enable ssl cryptcab)
		$(use_enable static-libs static)
	)
	econf "${myeconfargs[@]}"
}
src_compile() {
	emake -j1
}
src_install() {
	default
	prune_libtool_files
	if use systemd ; then
		systemd_dounit "${FILESDIR}/vde.service"
	else
		newinitd "${FILESDIR}/vde.init" vde
	fi
	newconfd "${FILESDIR}/vde.conf" vde
}
pkg_postinst() {
	einfo "To start vde automatically add it to the default runlevel:"
	einfo "# rc-update add vde default"
	einfo "You need to setup tap0 in /etc/conf.d/net"
	einfo "To use it as an user be sure to set a group in /etc/conf.d/vde"
	einfo "Users of the group can then run: $ vdeq qemu -sock /var/run/vde.ctl ..other opts"
}


# vim: filetype=ebuild
