# Copyright 2026 Graham Cashin
# Distributed under the terms of the GNU General Public License v3

EAPI=8

inherit go-module

DESCRIPTION="Terminal UI for ZFS pools, datasets, snapshots and volumes"
HOMEPAGE="https://github.com/nuclear-gumbo/fstui"
# The release archive carries vendor/: no dependency tarball is needed.
SRC_URI="https://github.com/nuclear-gumbo/fstui/releases/download/v${PV}/${P}.tar.xz"

LICENSE="GPL-3+"
# Dependent licenses (vendor/)
LICENSE+=" Apache-2.0 BSD MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+remote +write"

RDEPEND="
	>=sys-fs/zfs-2.3.0
	remote? ( virtual/openssh )
"
BDEPEND=">=dev-lang/go-1.27:="

# The build tags the USE flags leave modules out with (docs/install.md).
fstui_tags() {
	local tags=()
	use remote || tags+=( fstui_noremote )
	use write || tags+=( fstui_nowrite )
	echo "${tags[*]}"
}

src_compile() {
	ego build -trimpath -tags "$(fstui_tags)" -ldflags "-X main.version=${PV}" -o bin/${PN} ./cmd/${PN}
}

src_test() {
	ego test -tags "$(fstui_tags)" ./...
}

src_install() {
	dobin bin/${PN}
	if [[ -f docs/${PN}.1 ]]; then
		doman docs/${PN}.1
	fi
	dodoc README.md CHANGELOG.md
	docinto docs
	dodoc docs/*.md
}
