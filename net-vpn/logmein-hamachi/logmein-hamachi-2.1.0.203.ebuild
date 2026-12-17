# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
QA_PREBUILT="/opt/logmein-hamachi/bin/hamachid"
inherit systemd

DESCRIPTION="LogMeIn Hamachi VPN tunneling engine"
HOMEPAGE="https://vpn.net/"
SRC_URI="
x86? ( https://vpn.net/installers/logmein-hamachi-2.1.0.203-x86.tgz -> logmein-hamachi-2.1.0.203-x86.tgz )
amd64? ( https://vpn.net/installers/logmein-hamachi-2.1.0.203-x64.tgz -> logmein-hamachi-2.1.0.203-x64.tgz )
arm? ( https://vpn.net/installers/logmein-hamachi-2.1.0.203-armhf.tgz -> logmein-hamachi-2.1.0.203-armhf.tgz )"
LICENSE="LogMeIn"
SLOT="0"
KEYWORDS="*"
DOCS=(
	CHANGES
	README
	LICENSE
)
IUSE="amd64 arm systemd x86"
REQUIRED_USE="|| ( amd64 arm x86 )"
RESTRICT="strip"
post_src_unpack() {
	mv logmein-hamachi-2.1.0.203-* "${S}" || die
}

src_install() {
	into /opt/logmein-hamachi
	dobin hamachid dnsup dnsdown

	# The engine is the client too: it dispatches on argv[0], which
	# is the symlink upstream's own installer creates.
	dosym ../../opt/logmein-hamachi/bin/hamachid /usr/bin/hamachi

	keepdir /var/lib/logmein-hamachi

	newconfd "${FILESDIR}/logmein-hamachi.confd" logmein-hamachi

	if use systemd ; then
		systemd_dounit "${FILESDIR}/logmein-hamachi.service"
	else
		newinitd "${FILESDIR}/logmein-hamachi.initd" logmein-hamachi
	fi

	einstalldocs
}

pkg_postinst() {
	einfo "Start the engine with 'rc-service logmein-hamachi start', then drive it with"
	einfo "'hamachi login' and 'hamachi join <network>'."
	einfo "The TUN/TAP driver (CONFIG_TUN) is required in the running kernel."
	einfo "To use the client as a non-root user, add a newline terminated line"
	einfo "'Ipc.User      <login name>' to"
	einfo "/var/lib/logmein-hamachi/h2-engine-override.cfg and restart the engine."
}


# vim: filetype=ebuild
