#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
viewer="$PWD/.local/bin/terminal-scrollback"
if [ ! -x "$viewer" ]; then
    printf '%s\n' 'Missing executable scrollback viewer' >&2
    exit 1
fi
clipboard=$(mktemp)
trap 'rm -f -- "$clipboard"' EXIT
export SCROLLBACK_TEST_CLIP=$clipboard
export SCROLLBACK_ZSH_COMMAND='fg=#915651'
printf '%s\n' '  retained output' ' ~ ❯ echo "$HOME"' '  current output ❯ not a prompt' ' ~/dotfiles main ❮ git status' '❯ echo fallback' | "$viewer" --headless \
    --cmd 'let g:clipboard = {"copy":{"+":["tee",$SCROLLBACK_TEST_CLIP],"*":["tee",$SCROLLBACK_TEST_CLIP]}, "paste":{"+":["cat",$SCROLLBACK_TEST_CLIP],"*":["cat",$SCROLLBACK_TEST_CLIP]}}' \
    '+lua local function syn(n, token) local col=assert(vim.fn.getline(n):find(token,1,true)); return vim.fn.synIDattr(vim.fn.synID(n,col,1),"name") end; local ok = (not vim.env.EXPECT_BEAN or (vim.g.colors_name and vim.wo.relativenumber)) and not vim.o.modeline and vim.fn.getline(1) == "  retained output" and vim.bo.buftype == "nofile" and vim.bo.bufhidden == "wipe" and not vim.bo.swapfile and not vim.bo.undofile and not vim.bo.modifiable and not vim.wo.wrap and syn(2,"echo") == "zshCommands" and syn(3,"not") == "" and syn(4,"git") == "ScrollbackCommandName" and syn(5,"echo") == "zshCommands" and vim.api.nvim_get_hl(0,{name="zshCommands"}).fg == 0x915651; if not ok then vim.cmd.cquit() end' \
    '+lua local function copied() return vim.fn.readfile(vim.env.SCROLLBACK_TEST_CLIP)[1] end; vim.cmd.normal({ args={"ggyy"}, bang=true }); if copied() ~= "  retained output" then vim.cmd.cquit() end; vim.cmd.normal({ args={[[3G"ayy]]}, bang=true }); if copied() ~= "  current output ❯ not a prompt" or vim.fn.getreg("a") ~= "  current output ❯ not a prompt\n" then vim.cmd.cquit() end' \
    '+quit'
printf '%s\n' 'PASS: scratch buffer, syntax, and clipboard forwarding for plain and named yanks'
