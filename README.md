# dotfiles

Arch Linux with two Wayland compositors, [niri](https://github.com/YaLTeR/niri)
and [umbriel](https://github.com/noctalia-dev/umbriel), themed Rosé Pine. Most
apps get their colors from Noctalia's templates; those generated files are not
tracked and appear once Noctalia runs. A few are set by hand: tmux, fastfetch,
fzf (in `.zshrc`), Vesktop and limine. The starship prompt uses the terminal's
colors; `starship/lualine.toml` is a Rosé Pine alternative, picked by
`STARSHIP_CONFIG` in `.zshrc`. Managed with
[GNU Stow](https://www.gnu.org/software/stow/).

![Neovim dashboard in kitty, muted-blue](screenshots/muted-blue-desktop.png)

![Neovim and fastfetch, muted-blue](screenshots/muted-blue-nvim-fastfetch.png)

<details>
<summary>Gruvbox</summary>

![Neovim dashboard in kitty](screenshots/desktop.png)

| Neovim + fastfetch                                                   | Bare desktop                                    |
| -------------------------------------------------------------------- | ----------------------------------------------- |
| ![Neovim and fastfetch side by side](screenshots/nvim-fastfetch.png) | ![Wallpaper and bar](screenshots/wallpaper.png) |

</details>

## Fresh install

Start from a working base Arch install with a network connection and your user
account with `sudo`. Then, top to bottom:

```sh
# Arch's `base` does not ship git, and a new machine has no SSH key yet,
# so this first clone has to be HTTPS.
sudo pacman -Sy git
git clone https://github.com/JuicyGoose007-coder/dotfiles.git ~/dotfiles

# packages, stow, symlinks, login shell
~/dotfiles/bootstrap.sh

# /etc, services and the boot image. Needs root, prompts before overwriting.
~/dotfiles/system/restore.sh

# MAIN PC ONLY -- skip on any other machine. Games drive in fstab, login
# screen on DP-2. Re-run after any later restore.sh.
~/dotfiles/system/main-pc.sh

reboot

# Login screen look. The greeter keeps its own copy of the wallpaper and
# colors in /var/lib/noctalia-greeter. Log in first so Noctalia is running;
# asks for your password.
noctalia msg greeter-sync

# Zen Browser settings. Start Zen once and quit it first, so it creates
# its profile folder.
~/dotfiles/zen/zen.sh restore
```

Reboot rather than just logging out: `restore.sh` rebuilds the boot image and
enables `greetd`. It also matters for `xwayland-satellite`: niri starts that
bridge once per session, so a version change only takes effect after the
session restarts.

Once you have added an SSH key to GitHub, switch the remotes over so you can
push:

```sh
git -C ~/dotfiles remote set-url origin git@github.com:JuicyGoose007-coder/dotfiles.git
```

## Layout

`config`, `shell`, `homescripts` and `homepictures` are **stow packages**.
Inside each, the path is rebuilt as `$HOME` sees it:

```
config/.config/niri/                ->  ~/.config/niri
shell/.zshrc                        ->  ~/.zshrc
homescripts/scripts/                ->  ~/scripts
homepictures/Pictures/wallpapers/   ->  ~/Pictures/wallpapers
```

| Package        | What it holds                                                   |
| -------------- | --------------------------------------------------------------- |
| `config`       | everything under `~/.config`                                    |
| `shell`        | `.zshrc`                                                        |
| `homescripts`  | `~/scripts` — standalone shell scripts, plus `bash-template.sh` |
| `homepictures` | `~/Pictures/wallpapers` — wallpapers                            |

New scripts start from `homescripts/scripts/bash-template.sh`, so they share
its `JuicyGoose007` header and `End of Script` closing.

`scripts/`, `system/`, `zen/` and `screenshots/` are **not** stow packages — they are repo tooling, run
from the repo and never symlinked. `system/` holds the parts that live outside
`$HOME` and need root. Apply it with `system/restore.sh`, which copies into
`/etc`, enables the services in `services-enabled.txt`, applies the `IgnorePkg`
pins, and rebuilds the boot image. It picks the right rebuild command for the
machine: `limine-mkinitcpio` where `limine-mkinitcpio-hook` is installed,
otherwise `mkinitcpio -P`.

To link them by hand:

```sh
stow --dir=$HOME/dotfiles --target=$HOME config shell homescripts homepictures
```

Add `--simulate --verbose=2` to preview without touching anything. Add
`--restow` to refresh after adding files, or `--delete` to unlink.

## What's in here

- **niri** — Wayland compositor config, split into `sections/`
- **umbriel** — Noctalia's Wayland compositor, the second session. Config split
  into `sections/`; it loads Noctalia's generated `noctalia.toml` as an optional
  file. Check edits with `umbriel config validate`.
- **noctalia** — shell/greeter theming. `noctalia.toml` is hand-written and
  stowed. Settings changed in Noctalia's GUI live in
  `~/.local/state/noctalia/settings.toml` instead; `noctalia/noctalia.sh`
  copies that in or out (Noctalia's saves would replace a symlink). Run
  `noctalia/noctalia.sh save` after changing settings. `bootstrap.sh` restores it.
  `[theme.templates]` lists the apps Noctalia themes; their generated files
  (the `noctalia*` ones, plus `lazygit/config.yml`) are in `.gitignore`. kitty,
  GTK and niri load a `catppuccin-mocha` file first, so they still have colors
  before Noctalia has written its own.
- **limine** — bootloader theme: layout in `theme.conf`, colors in a palette
  file (`rose-pine.conf`, `catppuccin-mocha.conf`, `gruvbox.conf` or `muted-blue.conf`). `install.sh [palette]` merges
  both into the live `limine.conf`; with no argument it uses `rose-pine`.
  `restore.sh` runs it. It only rewrites the settings block at
  the top; the kernel and Snapper-snapshot entries below are generated by
  `limine-entry-tool` and are left alone. Safe to re-run.
  With `limine-mkinitcpio-hook` installed, kernel builds go through
  `limine-mkinitcpio-install`, which calls `mkinitcpio --generate` directly and
  ignores presets. `vmlinuz` and `initramfs` land in `/boot/<machine-id>/linux/`
  and `limine-entry-tool` registers them in `limine.conf`. To rebuild, use
  `sudo limine-mkinitcpio`, not `mkinitcpio -P`.
- **scripts/packages** (repo tooling, not stowed) — `pkglist.txt` (98
  packages, repo and AUR together), `hardware.txt` for the drivers and boot
  tooling that depend on the machine,
  with `install.sh` (bootstraps `paru` from source, installs the list in one
  pass, rolls pinned packages back, then installs `deja`), `pins.txt` for
  packages held at a known-good version, and `update-lists.sh` to regenerate
  the list
- **paru** — `paru.conf` for the AUR helper
- **tmux** — `tmux.conf` loads `themes/rose-pine.conf` (`rose-pine-moon.conf`
  is the alternative), then the styles in `themes/custom.conf`. To swap, change
  the palette's `source-file` line near the bottom of `tmux.conf`. Noctalia's
  tmux template stays off, so these colors do not follow Noctalia's theme.
- **starship, kitty, ghostty, tmux, superfile, yazi, lazygit, fastfetch,
  fuzzel, vesktop** — prompt, terminals, multiplexer, file managers, git UI,
  system info, launcher, Discord
- **gtk-3.0 / gtk-4.0 / qt5ct / qt6ct** — toolkit theming
- **mimeapps.list, user-dirs.dirs, xdg-terminals.list** — default apps and
  XDG paths. Firefox is the default browser.
- **zen** (repo tooling, not stowed) — kept as a backup browser. Zen Browser
  settings: `user.js`, CSS, mods and their settings, keyboard shortcuts,
  containers. Zen names its profile folder at random, so `zen/zen.sh` finds it
  and copies files in or out. Run `zen/zen.sh save` after changing settings in Zen. On a new machine,
  start Zen once, quit it, then run `zen/zen.sh restore`. Bookmarks,
  passwords, history and extensions come back through Zen Sync instead.

## System config (`system/`)

Captured because a package list alone cannot rebuild these:

- `etc/greetd/config.toml` + `etc/pam.d/greetd` — the login screen, pointed at
  `noctalia-greeter-session`. Stock greetd would not launch it.
- `var/lib/noctalia-greeter/greeter.toml` — hides the Noctalia logo on the
  login screen. `greeter-sync` never writes this file, so it is tracked here.
- `main-pc.sh` — **main PC only.** Settings tied to this PC's hardware: adds
  the Games drive to fstab (`homescripts/scripts/fstab.sh`) and limits the
  login screen to `DP-2`. `restore.sh` stays generic and never runs it.
- `etc/systemd/zram-generator.conf` — zstd-compressed zram swap.
- `etc/sysctl.d/99-swappiness.conf` — `vm.swappiness = 180`, so the kernel
  prefers zram over dropping file cache.
- `etc/vconsole.conf`, `etc/locale.conf`. Not `etc/hostname` — each machine
  keeps the name it got at install.
- `services-enabled.txt` — `greetd`, `NetworkManager`, `fstrim.timer` and the
  pipewire user units. Installing a package does not enable it.
- `/etc/pacman.conf` is **not** copied in — it is otherwise stock. `restore.sh`
  edits only the `IgnorePkg` line, adding every name from
  `scripts/packages/pins.txt`. Safe to re-run. `scripts/packages/install.sh`
  also uncomments `[multilib]` if it is off.
- `/etc/mkinitcpio.conf` and `/etc/mkinitcpio.d/linux.preset` are **not**
  copied in. The Arch installer writes them to fit the machine's disk setup
  (an encrypted disk adds a hook, a different bootloader wants different
  images), and overwriting them can leave it unbootable. On a Limine machine,
  rebuild with `sudo limine-mkinitcpio`; otherwise `sudo mkinitcpio -P`.

## Not in here

Neovim config — that lives in its own repo,
[minimalish-nvim](https://github.com/JuicyGoose007-coder/minimalish-nvim), and
is symlinked in from `~/Projects/nvim`. The default `nvim` opens the
minimalish config; `lv` opens the LazyVim config in `~/.config/lazyvim`
(`NVIM_APPNAME=lazyvim`).
