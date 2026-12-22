# Ghostty scrollback: setup and shortcuts

Search retained terminal output and yank a passage without selecting it with the mouse. Try the viewer first:

```sh
printf 'first line\nsecond line\n' | .local/bin/terminal-scrollback
```

Use `/` to search, `V` to select lines, `y` to copy and `:q` to leave. Plain and named yanks also go to the system clipboard. Opening the viewer doesn't copy anything. The buffer is nonmodifiable, with no modelines, swap, undo file or ShaDa. It's still Neovim, not a sandbox.

## Ghostty shortcuts

Built for Linux with Ghostty GTK (1.4), Lua-based Hyprland, Zsh, Python 3, Bash, GNU coreutils, xdg-utils, Neovim and wl-clipboard. Assumes system tools under `/usr/bin`. Stock Neovim works; Bean styling is optional.

Run once from this checkout with the default config paths. These links need the checkout to stay put. Stop if a destination already exists.

```sh
(set -e
mkdir -p ~/.local/bin ~/.config/ghostty ~/.local/share/ghostty-scrollback
ln -sT "$PWD/.local/bin/terminal-scrollback" ~/.local/bin/terminal-scrollback
ln -sT "$PWD/scrollback.zsh" ~/.config/ghostty/scrollback.zsh
for f in "$PWD"/.config/ghostty/scrollback*.conf; do
    ln -sT "$f" ~/.config/ghostty/"${f##*/}"
done
ln -sT "$PWD/.local/bin/terminal-scrollback" ~/.local/share/ghostty-scrollback/terminal-scrollback
ln -sT terminal-scrollback ~/.local/share/ghostty-scrollback/xdg-open
)
```

Add `config-file = scrollback.conf` to `~/.config/ghostty/config.ghostty` and `source ~/.config/ghostty/scrollback.zsh` to the end of `~/.zshrc`. Start a fresh instance with the opener on its PATH:

```sh
PATH="$HOME/.local/share/ghostty-scrollback:$PATH" ghostty --gtk-single-instance=false
```

- **Ctrl+Shift+Y** at a direct Zsh prompt opens the viewer in place. Press it again or use `:q` to return. Not for tmux or Herdr panes.
- **Ctrl+Shift+U** opens a separate viewer, including from an interactive program. Repeat there to close. Ctrl+Alt+Shift+F12 is reserved for the internal capture request.

The `xdg-open` wrapper passes unrelated requests to `/usr/bin/xdg-open`. The scoped PATH also affects child processes. Don't replace system files. If another opener handles the capture, stop and check your PATH and Ghostty version before using private output.

Ghostty writes a temporary text file. Normal handoff removes it, but a crash, rejected capture or failed opener can leave data behind. Wait for capture before changing tabs. A snapshot can't recover output already discarded by the terminal. A clipboard manager may record what you yank.

Tests: `bash tests/smoke_terminal_scrollback.sh` and `bash tests/check_dump.sh`. These exercise the viewer and capture checks, not physical keys.
