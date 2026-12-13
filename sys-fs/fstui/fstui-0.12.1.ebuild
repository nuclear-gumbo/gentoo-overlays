# Copyright 2026 Graham Cashin
# Distributed under the terms of the GNU General Public License v3

EAPI=8

inherit go-module

DESCRIPTION="Terminal UI for ZFS pools and Btrfs filesystems"
HOMEPAGE="https://github.com/nuclear-gumbo/fstui"
# The release archive carries vendor/: no dependency tarball is needed.
SRC_URI="https://github.com/nuclear-gumbo/fstui/releases/download/v${PV}/${P}.tar.xz"

LICENSE="GPL-3+"
# Dependent licenses (vendor/)
LICENSE+=" Apache-2.0 BSD MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+btrfs +remote +write +zfs"
REQUIRED_USE="|| ( btrfs zfs )"

# Restoring files from ZFS snapshots copies with cp --update=none-fail
# (coreutils 9.5) and runs it as the folder's owner with setpriv.
RDEPEND="
	zfs? (
		>=sys-fs/zfs-2.3.0
		write? (
			>=sys-apps/coreutils-9.5
			sys-apps/util-linux
		)
	)
	btrfs? ( >=sys-fs/btrfs-progs-6.1 )
	remote? ( virtual/openssh )
"
BDEPEND=">=dev-lang/go-1.27:="

# The build tags the USE flags leave modules out with (docs/install.md).
fstui_tags() {
	local tags=()
	use btrfs || tags+=( fstui_nobtrfs )
	use remote || tags+=( fstui_noremote )
	use write || tags+=( fstui_nowrite )
	use zfs || tags+=( fstui_nozfs )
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
