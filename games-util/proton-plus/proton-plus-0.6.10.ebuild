EAPI=8

inherit meson xdg gnome2-utils

DESCRIPTION="A modern compatibility tools manager for Linux"
HOMEPAGE="https://github.com/Vysp3r/ProtonPlus"
SRC_URI="https://github.com/Vysp3r/ProtonPlus/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/ProtonPlus-${PV}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-lang/vala
	gui-libs/gtk
	gui-libs/libadwaita
	dev-libs/json-glib
	net-libs/libsoup
	app-arch/libarchive
	dev-util/desktop-file-utils
	dev-libs/libgee
	dev-libs/libyaml
	dev-db/sqlite:3
	media-libs/libsdl3
	x11-libs/cairo
	app-alternatives/ninja
	dev-build/meson
"

DEPEND="${RDEPEND}"

src_configure() {
	valac=$(equery f dev-lang/vala | grep bin/valac | head -n 1)
	VALAC=${valac} meson_src_configure
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
