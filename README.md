# extras-overlay

A Gentoo ebuild repository for packages that are not in the main Gentoo tree.

| Package | What it is |
| --- | --- |
| `app-admin/1password-bin` | The [1Password](https://1password.com) desktop app, repackaged from 1Password's amd64 and arm64 tarballs. Proprietary: accept `all-rights-reserved` for it in `/etc/portage/package.license`. For browser integration, the SSH agent, CLI unlock and the MCP server, add your user to the `onepassword` and `onepassword-mcp` groups. Users added after install need a reinstall before they can authorize the CLI or SSH agent. |
| `app-editors/nucleotide` | [Nucleotide](https://github.com/iainh/nucleotide), a native GUI for the Helix editor built on GPUI. Syntax highlighting needs grammars: run `nucl --grammar fetch` and `nucl --grammar build` once. The unkeyworded `9999` ebuild tracks `main`. |
| `app-text/review` | [Review](https://github.com/iainh/review), a lightweight PDF viewer built on MuPDF and wgpu. It is the default for PDFs in WayStep sessions, through `/etc/xdg/waystep-mimeapps.list`; a default in `~/.config/mimeapps.list` still wins. The unkeyworded `9999` ebuild tracks `main`. |
| `dev-lang/flint` | The [Flint](https://github.com/iainh/flint) compiler, standard library, language server (`flint lsp`) and Tree-sitter grammar for Neovim, Helix and Nucleotide. The unkeyworded `9999` ebuild needs SSH access to the repository and `all-rights-reserved` in `/etc/portage/package.license`. In Neovim 0.11 or later, add `vim.lsp.enable('flint')` to `init.lua`. For Helix and Nucleotide, add [Flint’s Helix configuration](https://github.com/iainh/flint#helix) to `~/.config/helix/languages.toml`. |
| `dev-util/amp-desktop-bin` | The [Amp](https://ampcode.com/docs/apps/linux) desktop app, repackaged from Amp's `.deb`. Proprietary: accept `all-rights-reserved` for it in `/etc/portage/package.license`. |
| `gui-apps/chonk-dock` | Chonk Dock, ChonkStep's NeXTSTEP-style dock with instruments, launchers and dockapps. Runs on X11 or any Wayland compositor with layer-shell. |
| `gui-apps/waystep-activity-monitor` | [WayStep Activity Monitor](https://github.com/iainh/waystep-activity-monitor), Windows 2000's Task Manager for WayStep, with tabs for applications, processes, performance, networking and disks. The unkeyworded `9999` ebuild tracks `main` and fetches the toolkit, wstk, at the version upstream pins. |
| `gui-apps/waystep-browser` | [WayStep Browser](https://github.com/iainh/waystep-browser), a web browser for WayStep built on WPE WebKit (`net-libs/wpewebkit`) and drawn with WayStep's toolkit, with tabs, bookmarks, history, downloads and Firefox add-ons. To make it your default browser, run `xdg-mime default waystep-browser.desktop x-scheme-handler/https x-scheme-handler/http text/html`. The unkeyworded `9999` ebuild tracks `main` and fetches the toolkit, wstk, at the version upstream pins. |
| `gui-apps/waystep-clock` | [waystep-clock](https://github.com/iainh/waystep-clock), WayStep's clock: the time in amber LED digits on a tile in the Dock, with seconds and a battery bar below it. Right-click it for its settings. Enabled for every user's WayStep session on first install. The unkeyworded `9999` ebuild tracks `main` and fetches the toolkit, wstk, at the version upstream pins. |
| `gui-apps/waystep-control-centre` | [WayStep Control Centre](https://github.com/iainh/waystep-control-centre), WayStep's settings app for displays, background, appearance, fonts and default apps. The unkeyworded `9999` ebuild tracks `main` and fetches the toolkit, wstk, at the version upstream pins. |
| `gui-apps/waystep-display-manager` | [waystep-dm](https://github.com/iainh/waystep-display-manager), WayStep's display manager: a login screen drawn with WayStep's toolkit that fades into your desktop. Needs systemd and logind, and runs the login screen in `waystep --locked`, so it needs WayStep's `9999`. Enable it with `systemctl enable waystep-dm` in place of your current display manager; settings are in `/etc/waystep-dm.conf`. Builds against WayStep's source, so the unkeyworded `9999` ebuild checks out `main` of both repositories. |
| `gui-apps/waystep-file-manager` | [WayStep File Manager](https://github.com/iainh/waystep-file-manager), a spatial file manager for WayStep in the style of BeOS's Tracker, with one window per folder. Builds against WayStep's source, so the unkeyworded `9999` ebuild checks out `main` of both repositories. |
| `gui-apps/waystep-image-viewer` | [WayStep Image Viewer](https://github.com/iainh/waystep-image-viewer), GNOME's Image Viewer (Loupe) for WayStep, drawn with WayStep's toolkit. It is the default for pictures in WayStep sessions, through `/usr/share/applications/waystep-mimeapps.list`; a default in `~/.config/mimeapps.list`, such as one set on the Control Centre's Default Apps page, still wins. The unkeyworded `9999` ebuild tracks `main` and fetches the toolkit, wstk, at the version upstream pins. |
| `gui-apps/waystep-lock` | [waystep-lock](https://github.com/iainh/waystep-lock), WayStep's screen locker, drawn with WayStep's toolkit over a blurred copy of the workspace background. Works with any compositor that supports `ext-session-lock-v1`. With `sys-auth/fprintd` and an enrolled finger, a fingerprint or Touch ID also unlocks it. It is WayStep's default `LockCommand`, and WayStep's `9999` ebuild pulls it in. The unkeyworded `9999` ebuild tracks `main` and fetches the toolkit, wstk, at the version upstream pins. |
| `gui-apps/waystep-mixer` | [WayStep Sound Mixer](https://github.com/iainh/waystep-mixer), WayStep's sound mixer: the volume and level of each program playing or recording sound and of each output and input, the output a program plays through, and the sound cards' profiles, through PipeWire's PulseAudio service or PulseAudio. The Control Centre's Sound page opens it. The unkeyworded `9999` ebuild tracks `master` and fetches the toolkit, wstk, at the version upstream pins. |
| `gui-apps/waystep-polkit-agent` | [waystep-polkit-agent](https://github.com/iainh/waystep-polkit-agent), WayStep's polkit authentication agent: asks for your password, or a finger through `pam_fprintd`, when a program needs polkit authorisation, such as mounting a disk or enrolling a fingerprint. Enabled for every user's WayStep session on first install. The unkeyworded `9999` ebuild tracks `main` and fetches the toolkit, wstk, at the version upstream pins. |
| `gui-apps/waystep-tray` | [waystep-tray](https://github.com/iainh/waystep-tray), WayStep's system tray: shows the icons programs put in the tray, with their menus, on tiles in the Dock, growing by a tile for each four icons. Old X tray icons need KDE's `xembedsniproxy`. Enabled for every user's WayStep session on first install. The unkeyworded `9999` ebuild tracks `main` and fetches the toolkit, wstk, at the version upstream pins. |
| `gui-wm/chonkstep` | [ChonkStep](https://github.com/chriskearney/chonkstep), a floating Wayland compositor and window manager built as a Hyprland drop-in for Omarchy. Built from source; alpha software. |
| `gui-wm/waystep` | [WayStep](https://github.com/iainh/waystep), a Wayland compositor based on Window Maker that reads an existing `~/GNUstep` setup. Built from a snapshot of `main` with Zig 0.17 and wlroots 0.20; the unkeyworded `9999` ebuild tracks `main`. |
| `gui-wm/waystep-meta` | Installs WayStep with all of its programs: the clock, the Control Centre, File Manager, Image Viewer, Browser, Activity Monitor, Sound Mixer, screen locker, polkit agent, system tray and display manager, and its icon theme. Unkeyworded `9999` only, since the programs are `9999` only. |
| `media-fonts/geist` | Geist, the sans-serif face from [Vercel's Geist family](https://github.com/vercel/geist-font). Installs the static TTFs. |
| `media-fonts/geist-mono` | Geist Mono, the monospace face from [Vercel's Geist family](https://github.com/vercel/geist-font). Installs the static TTFs. |
| `media-fonts/inter` | [Inter and Inter Display](https://rsms.me/inter/). Installs the static TTFs. |
| `net-im/vesktop-bin` | [Vesktop](https://github.com/Vencord/Vesktop), a Discord desktop app with Vencord preinstalled, repackaged from Vesktop's `.deb`. In-app updates are off; update through Portage. For screen sharing on Wayland, install `sys-apps/xdg-desktop-portal` and a portal backend for your compositor; for audio with it, PipeWire. |
| `net-libs/wpewebkit` | [WPE WebKit](https://wpewebkit.org), the WebKit port for embedding, built with only its WPEPlatform API (`wpe-webkit-2.0`) and the Wayland and headless platforms. WayStep's browser builds on it. The first build takes a few hours and about 18 GB of disk. |
| `net-misc/wifid` | [wifid](https://github.com/iainh/wifid), a small network manager for systemd systems that replaces NetworkManager and iwd for Ethernet, DHCP and WPA2/WPA3-Personal Wi-Fi, with `wifictl` to drive it. It hands DNS to systemd-resolved, seals saved passphrases with systemd-creds, and answers NetworkManager's online-state queries so desktop apps see the network. Starting `wifid.service` stops NetworkManager and iwd; the post-install message says how to switch. The unkeyworded `9999` ebuild tracks `master`. |
| `sys-apps/xdg-desktop-portal-wstk` | [WayStep's desktop portal backend](https://github.com/iainh/xdg-desktop-portal-wstk) uses WSTK instead of GTK for dialogs and settings. Sign out and back in to use it. WayStep keeps using wlr for screen capture and GNOME Keyring for secrets. |
| `x11-terms/zigonaut` | [Zigonaut](https://github.com/iainh/zigonaut), a GTK 4 terminal built with Zig on Ghostty's VT library. Built from a snapshot of `main`, since the 0.13.0 tag needs Zig 0.17.0; the unkeyworded `9999` ebuild tracks `main`. |
| `x11-themes/waystep-icon-theme` | [WayStep's icon theme](https://github.com/iainh/waystep-icon-theme): Sam Hewitt's Faba icons with tan folders, filled in from his Moka theme and Tango's trash. Choose "WayStep" as the icon theme. Built from a snapshot of `main`; the unkeyworded `9999` ebuild tracks `main`. |

To add the overlay to a Gentoo system, put this in `/etc/portage/repos.conf/extras.conf`, then run `emaint sync -r extras`:

```ini
[extras]
location = /var/db/repos/extras
sync-type = git
sync-uri = <git URL of this repository>
auto-sync = yes
```

To use a local checkout without syncing, set `location` to the checkout and leave out the `sync-*` lines.

Packages are keyworded `~amd64 ~arm64`. On a stable system, accept them in `/etc/portage/package.accept_keywords`.

## Adding a package

1. Create `category/package/package-version.ebuild` and a `metadata.xml`.
2. Add the category to `profiles/categories` if it is new.
3. Run `ebuild category/package/package-version.ebuild manifest` to write the `Manifest`.
