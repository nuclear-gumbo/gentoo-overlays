# nuclear-gumbo overlay

A Gentoo overlay for packages not in the main tree.

| Package | What it is |
|---|---|
| `sys-fs/fstui` | [fstui](https://github.com/nuclear-gumbo/fstui), a terminal UI for ZFS |
| `gui-wm/umbriel` | [Umbriel](https://docs.noctalia.dev/umbriel/), a wlroots Wayland compositor from Noctalia |
| `sys-apps/xdg-desktop-portal-umbriel` | [Umbriel's portal backend](https://github.com/noctalia-dev/xdg-desktop-portal-umbriel): screencast, screenshots, input capture and global shortcuts |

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

## Umbriel's USE flags

- `jemalloc` (on by default): uses jemalloc to keep the compositor's memory compact.
- `lcms`: ICC colour profile support.
- `screencast`: pulls in `sys-apps/xdg-desktop-portal-umbriel`, from this overlay, for screencast, screenshots and input capture. Accept its `~amd64` keyword too.
- `systemd`: reads the systemd-localed keymap for keyboards with no XKB configuration.

Umbriel installs a session entry that display managers such as SDDM list next to Plasma. Its configuration lives in `~/.config/umbriel/`, separate from other desktops; start from the packaged default with `mkdir -p ~/.config/umbriel && cp /usr/share/umbriel/config.toml ~/.config/umbriel/`.
