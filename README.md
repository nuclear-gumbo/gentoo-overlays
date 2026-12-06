# nuclear-gumbo overlay

A Gentoo overlay for packages not in the main tree.

| Package | What it is |
|---|---|
| `sys-fs/fstui` | [fstui](https://github.com/nuclear-gumbo/fstui), a terminal UI for ZFS |

## Adding it

With `app-eselect/eselect-repository`:

```sh
eselect repository add nuclear-gumbo git https://github.com/nuclear-gumbo/gentoo-overlays.git
emaint sync -r nuclear-gumbo
```

Packages are keyworded for testing (`~amd64`); accept them per package:

```sh
echo "sys-fs/fstui ~amd64" >> /etc/portage/package.accept_keywords/fstui
emerge --ask sys-fs/fstui
```

## fstui's USE flags

- `remote` (on by default): other hosts over SSH, and Proxmox VE clusters.
- `write` (on by default): changes to storage. Without it fstui only reads.
