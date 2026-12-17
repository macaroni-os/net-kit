# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit desktop eutils xdg-utils

DESCRIPTION="GoofCord privacy-focused Discord client (built from source)"
HOMEPAGE="https://github.com/Milkshiift/GoofCord"
SRC_URI="https://api.github.com/repos/Milkshiift/GoofCord/tarball/v2.3.2 -> goofcord-2.3.2-657dfd6.tar.gz"
LICENSE="OSL-3.0"
SLOT="0"
KEYWORDS="*"
RESTRICT="network-sandbox strip"
BDEPEND="net-libs/nodejs
	|| ( dev-lang/bun dev-lang/bun-bin )
	
"
RDEPEND="!net-im/goofcord-bin
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXrender
	x11-libs/libXrandr
	x11-libs/libXfixes
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libxkbcommon
	x11-libs/libxcb
	media-libs/alsa-lib
	sys-apps/dbus
	sys-libs/zlib
	dev-libs/nss
	dev-libs/nspr
	media-libs/libglvnd
	
"

post_src_unpack() {
	mv Milkshiift-GoofCord-* ${S}
}
src_unpack() {
	default
}

src_prepare() {
	default
}

src_compile() {
	cd "${S}" || die "source directory missing"
	bun install --frozen-lockfile || die "bun install failed"
	bun run packageLinux || die "electron-builder failed"
}

src_install() {
	local appimage_arch=x86_64
	[[ ${ARCH} == arm64 ]] && appimage_arch=arm64
	local appimage="${S}/dist/GoofCord-2.3.2-linux-${appimage_arch}.AppImage"
	[[ -f "${appimage}" ]] || die "GoofCord ${appimage_arch} AppImage not produced"

	cd "${T}" || die
	"${appimage}" --appimage-extract >/dev/null || die "AppImage extraction failed"

	insinto /opt/goofcord
	doins -r "${T}/squashfs-root/." || die
	fperms 0755 /opt/goofcord/goofcord
	fperms 0755 /opt/goofcord/resources/goofbind
	fperms 0755 /opt/goofcord/resources/patchcord
	fperms 4755 /opt/goofcord/chrome-sandbox || die
	dosym /opt/goofcord/goofcord usr/bin/goofcord

	insinto /usr/share/applications
	doins "${FILESDIR}/goofcord.desktop"
	newicon -s 256 "${FILESDIR}/goofcord.png" goofcord.png
}

pkg_postinst() {
	xdg_icon_cache_update
	xdg_desktop_database_update
}

pkg_postrm() {
	xdg_icon_cache_update
	xdg_desktop_database_update
}


# vim: filetype=ebuild
