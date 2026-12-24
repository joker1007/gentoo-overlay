# Copyright 2025 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson xdg

DESCRIPTION="GPU-Accelerated Live Wallpapers for Wayland & X11"
HOMEPAGE="https://github.com/1ay1/neowall"
SRC_URI="https://github.com/1ay1/${PN}/releases/download/v${PV}/neowall-${PV}-source.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-libs/wayland
	media-libs/fontconfig
	media-libs/libglvnd
	media-libs/libjpeg-turbo:=
	media-libs/libpng:=
	x11-libs/libX11
	x11-libs/libXrandr
	x11-libs/libxkbcommon
"
DEPEND="${RDEPEND}
	>=dev-libs/wayland-protocols-1.31
"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_install() {
	default
	dodoc LICENSE
	meson_install
	rm -r "${ED}/usr/share/doc/${PN}" || die
}
