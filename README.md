# ghostty scrollback in neovim

I wanted to use `/` and `y` on stuff that had already scrolled past in my terminal.

![Two lines of terminal output selected in Neovim](preview.png)

Try it from the repo with Neovim installed:

```sh
git ls-files | .local/bin/terminal-scrollback
```

`/` to find a line, `V` to select it, `y` to copy, `:q` to get back.

[Set up the Ghostty shortcuts](SETUP.md) on Hyprland. `Ctrl+Shift+Y` opens it at the Zsh prompt. `Ctrl+Shift+U` opens a separate window while something's running.
