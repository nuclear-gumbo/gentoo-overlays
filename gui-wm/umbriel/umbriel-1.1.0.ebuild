# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..15} )

inherit meson python-any-r1 shell-completion toolchain-funcs

DESCRIPTION="Wayland compositor with scrolling, dwindle, master and stacking layouts"
HOMEPAGE="
	https://docs.noctalia.dev/umbriel/
	https://github.com/noctalia-dev/umbriel
"
SRC_URI="https://github.com/noctalia-dev/umbriel/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

# umbrielfx/ is an in-tree fork of SceneFX (MIT)
LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+jemalloc lcms screencast systemd test"
RESTRICT="!test? ( test )"

# umbrielfx builds against wlroots' private struct layouts: rebuild on any wlroots change.
COMMON_DEPEND="
	>=dev-libs/libei-1.3
	>=dev-libs/libinput-1.29:=
	>=dev-libs/wayland-1.24
	>=gui-libs/wlroots-0.20.1:0.20=[X,drm,libinput,session]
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
# libsystemd is dlopen()ed at runtime for the localed keymap.
RDEPEND="
	${COMMON_DEPEND}
	sys-apps/dbus
	x11-base/xwayland
	screencast? ( sys-apps/xdg-desktop-portal-umbriel )
	systemd? ( >=sys-apps/systemd-254 )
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

src_configure() {
	local emesonargs=(
		# Upstream ties assertions to release builds; Gentoo builds as plain.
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
	# completion-test expects the harness-only IPC commands, which
	# -Dharness=disabled leaves out: run every test but that one.
	local -a tests
	mapfile -t tests < <(
		meson test -C "${BUILD_DIR}" --list 2>/dev/null \
			| sed -e 's/^.* - //' -e 's/^umbriel://' \
			| grep -vx completion
	)
	[[ ${#tests[@]} -gt 0 ]] || die "no tests listed"
	meson_src_test "${tests[@]}"
}

src_install() {
	meson_src_install

	# Meson does not install completions; upstream generates them from the binary.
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

	dodoc PACKAGING.md README.md
}

pkg_postinst() {
	elog "Umbriel installs a Wayland session entry (umbriel.desktop) that display"
	elog "managers such as SDDM list next to Plasma. Its config lives in"
	elog "~/.config/umbriel/ and does not touch KDE settings. To start from the"
	elog "packaged defaults:"
	elog "  mkdir -p ~/.config/umbriel"
	elog "  cp ${EROOT}/usr/share/umbriel/config.toml ~/.config/umbriel/"
	elog
	elog "Umbriel sets XDG_CURRENT_DESKTOP=Umbriel, so xdg-desktop-portal picks"
	elog "per-desktop backends; the KDE portal keeps serving Plasma sessions."
}
