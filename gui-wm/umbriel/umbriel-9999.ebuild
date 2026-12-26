# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..14} )

inherit meson optfeature python-any-r1 shell-completion toolchain-funcs

DESCRIPTION="Wayland compositor with scrolling, dwindle, master and stacking layouts"
HOMEPAGE="
	https://docs.noctalia.dev/umbriel/
	https://github.com/noctalia-dev/umbriel
"

if [[ ${PV} == *9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/noctalia-dev/umbriel.git"
else
	SRC_URI="https://github.com/noctalia-dev/umbriel/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

LICENSE="MIT"
SLOT="0"
IUSE="+jemalloc lcms test"
RESTRICT="!test? ( test )"

COMMON_DEPEND="
	>=dev-libs/libei-1.3
	>=dev-libs/libinput-1.29:=
	>=dev-libs/wayland-1.24
	>=gui-libs/wlroots-0.20.1:0.20[X,drm,libinput,session]
	media-libs/libglvnd
	>=media-libs/libdisplay-info-0.3:=
	media-libs/mesa
	virtual/libudev:=
	x11-libs/cairo
	>=x11-libs/libdrm-2.4.129
	>=x11-libs/libxkbcommon-1.10.0
	x11-libs/libxcb:=
	x11-libs/pango
	>=x11-libs/pixman-0.43.0
	x11-libs/xcb-util-wm
	jemalloc? ( dev-libs/jemalloc:= )
	lcms? ( media-libs/lcms:2 )
"
DEPEND="
	${COMMON_DEPEND}
	dev-cpp/nlohmann_json
	dev-cpp/tomlplusplus
"
RDEPEND="
	${COMMON_DEPEND}
	sys-apps/dbus
	x11-base/xwayland
"
BDEPEND="
	>=dev-libs/wayland-protocols-1.47
	dev-util/wayland-scanner
	virtual/pkgconfig
	test? ( ${PYTHON_DEPS} )
"

pkg_setup() {
	use test && python-any-r1_pkg_setup
}

src_prepare() {
	default

	# expects no config file, but finds the one in /usr/share/umbriel when
	# umbriel is already installed
	sed -i 's/^UMBRIEL_TEST(overrideAppliesWithoutConfigFile) {$/[[maybe_unused]] static void overrideAppliesWithoutConfigFile() {/' \
		tests/unit/config_load.cpp || die
}

src_configure() {
	local emesonargs=(
		# upstream sets b_ndebug=if-release, which keeps asserts in plain builds
		-Db_ndebug=true
		-Dharness=disabled
		-Dtracy=disabled
		$(meson_feature jemalloc)
		$(meson_feature lcms lcms2)
		$(meson_feature test tests)
	)
	meson_src_configure
}

src_test() {
	# expects harness-only IPC commands, disabled above
	local EMESON_SKIP_TESTS=( completion )
	meson_src_test
}

src_install() {
	meson_src_install

	if ! tc-is-cross-compiler; then
		local shell
		for shell in bash zsh fish; do
			"${BUILD_DIR}"/umbriel completions ${shell} > "${T}"/umbriel.${shell} \
				|| die "generating ${shell} completion failed"
		done
		newbashcomp "${T}"/umbriel.bash umbriel
		newzshcomp "${T}"/umbriel.zsh _umbriel
		newfishcomp "${T}"/umbriel.fish umbriel.fish
	fi
}

pkg_postinst() {
	optfeature "screencast, screenshot and input capture" sys-apps/xdg-desktop-portal-umbriel
}
