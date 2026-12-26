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
	media-libs/fontconfig:1.0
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
	test? ( >=dev-libs/libei-1.3 )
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
		# upstream sets b_ndebug=if-release, which keeps asserts in plain builds
		-Db_ndebug=true
		-Dpicker=true
		$(meson_use test tests)
	)
	meson_src_configure
}

src_test() {
	# keep the installed shortcut editor from raising the portal version
	# that daemon-shutdown expects
	local -x UMBRIEL_SHORTCUTS_EDITOR=
	meson_src_test
}

pkg_postinst() {
	optfeature "the file chooser portal" gui-apps/luciole
	optfeature "settings, notification and fallback file chooser portals" sys-apps/xdg-desktop-portal-gtk
}
