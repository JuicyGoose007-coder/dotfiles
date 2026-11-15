# tmux cheatsheet

**Prefix = `Ctrl-a`.** Press it, let go, then press the key.
The session name in the bar turns amber while the prefix is armed.
`Ctrl-a ?` lists every bind live.

## No prefix needed

| Keys | Action |
| --- | --- |
| `Ctrl-h` / `Ctrl-j` / `Ctrl-k` / `Ctrl-l` | Move to pane left / down / up / right (passes through to nvim and fzf) |
| `Alt-Shift-j` | Next window |
| `Alt-Shift-k` | Previous window |
| Mouse | Click panes, drag borders, scroll |

## Windows

| Keys | Action |
| --- | --- |
| `Ctrl-a c` | New window (same folder) |
| `Ctrl-a C` | New window, asks for a name |
| `Ctrl-a Ctrl-a` | Jump to last window |
| `Ctrl-a 1`…`9` | Go to window number |
| `Ctrl-a n` / `p` | Next / previous window |
| `Ctrl-a ,` | Rename window |
| `Ctrl-a w` | Pick window/session from a tree |
| `Ctrl-a X` | Kill window (asks first) |
| `Ctrl-a &` | Kill window (stock) |

## Panes

| Keys | Action |
| --- | --- |
| `Ctrl-a b` | Split top/bottom (same folder) |
| `Ctrl-a v` | Split side by side (same folder) |
| `Ctrl-a h` / `j` / `k` / `l` | Move to pane left / down / up / right |
| `Ctrl-a z` | Zoom pane in/out |
| `Ctrl-a x` | Kill pane (asks first) |
| `Ctrl-a {` / `}` | Swap pane with previous / next |
| `Ctrl-a o` | Cycle to next pane |
| `Ctrl-a q` | Show pane numbers |
| `Ctrl-a !` | Break pane out into its own window |
| `Ctrl-a Ctrl-arrow` | Resize pane |

## Layouts

| Keys | Action |
| --- | --- |
| `Ctrl-a m` | Main pane on top, 66% height |
| `Ctrl-a M` | Main pane on left, 50% width |
| `Ctrl-a e` | Cycle to next layout |

## Popups and menus

| Keys | Action |
| --- | --- |
| `Ctrl-a Space` | Quick Actions menu (split, swap, kill) |
| `Ctrl-a t` | Popup shell |
| `Ctrl-a g` | Popup git log (last 30) |
| `Ctrl-a /` | This cheatsheet (`q` closes) |
| `Ctrl-a A` | Workmux agent dashboard (`q` closes) |

## Sessions

| Keys | Action |
| --- | --- |
| `Ctrl-a d` | Detach |
| `Ctrl-a s` | Pick a session |
| `Ctrl-a $` | Rename session |
| `Ctrl-a (` / `)` | Previous / next session |
| `Ctrl-a Ctrl-s` | Save sessions now (resurrect) |
| `Ctrl-a Ctrl-r` | Restore saved sessions (resurrect) |

Continuum also auto-saves every 15 minutes and restores on start.

## Copy mode (vi keys)

| Keys | Action |
| --- | --- |
| `Ctrl-a [` | Enter copy mode |
| `v` | Start selection |
| `Ctrl-v` | Toggle block (rectangle) selection |
| `y` | Copy to clipboard and exit |
| `/` / `?` | Search down / up |
| `q` | Exit copy mode |
| `Ctrl-a ]` | Paste |

## Misc

| Keys | Action |
| --- | --- |
| `Ctrl-a r` | Reload config |
| `Ctrl-a :` | Command prompt |
| `Ctrl-a a` | Send a literal `Ctrl-a` to the program inside |
| `Ctrl-a ?` | List all binds |
