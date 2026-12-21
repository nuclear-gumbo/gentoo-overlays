# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson optfeature

DESCRIPTION="xdg-desktop-portal backend for the Umbriel Wayland compositor"
HOMEPAGE="https://github.com/noctalia-dev/xdg-desktop-portal-umbriel"
SRC_URI="https://github.com/noctalia-dev/xdg-desktop-portal-umbriel/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

COMMON_DEPEND="
	>=dev-cpp/sdbus-c++-2.0:=
	dev-libs/glib:2
	dev-libs/wayland
	media-libs/fontconfig
	media-libs/freetype:2
	media-libs/harfbuzz:=
	media-libs/libglvnd
	media-libs/mesa
	media-video/pipewire:=
	x11-libs/cairo
	x11-libs/libdrm
	x11-libs/libxkbcommon
	>=x11-libs/pango-1.50
"
DEPEND="
	${COMMON_DEPEND}
	dev-cpp/nlohmann_json
	dev-cpp/tomlplusplus
	dev-libs/stb
	test? (
		>=dev-libs/libei-1.3
	)
"
RDEPEND="
	${COMMON_DEPEND}
	sys-apps/xdg-desktop-portal
"
BDEPEND="
	>=dev-libs/wayland-protocols-1.39
	dev-util/wayland-scanner
	virtual/pkgconfig
	test? ( sys-apps/dbus )
"

src_configure() {
	local emesonargs=(
		# Upstream ties assertions to release builds; Gentoo builds as plain.
		-Db_ndebug=true
		-Dpicker=true
		$(meson_use test tests)
	)
	meson_src_configure
}

src_install() {
	meson_src_install
	dodoc README.md
}

pkg_postinst() {
	elog "The backend serves only Umbriel sessions: xdg-desktop-portal reads"
	elog "umbriel-portals.conf when XDG_CURRENT_DESKTOP is Umbriel, so Plasma"
	elog "keeps its own portal."
	optfeature "portals Umbriel does not provide (settings, notifications)" sys-apps/xdg-desktop-portal-gtk
}
