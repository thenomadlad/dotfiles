local wezterm = require('wezterm')
local act = wezterm.action
local config = wezterm.config_builder()

-- Each tab is a client of the tmux session `main`: tmux owns the panes, and they outlive WezTerm.
-- zsh -i, because .zshrc puts Homebrew on the PATH that the GUI app starts with; no tmux, a plain shell.
config.default_prog = { 'zsh', '-lic', 'command -v tmux >/dev/null && exec tmux -u new-session -A -s main; exec zsh -l' }

-- These keys send no escape sequence of their own, so send private ones.
-- tmux.conf (user-keys) and .zshrc act on them, here and in tmux over ssh.
config.keys = {
  { key = 'Enter', mods = 'CMD',            action = act.SendString '\x1b[13;9~' },
  { key = 'Enter', mods = 'CMD|SHIFT',      action = act.SendString '\x1b[13;10~' },
  { key = '%',     mods = 'CTRL|ALT',       action = act.SendString '\x1b[37;7~' },
  { key = '%',     mods = 'CTRL|SHIFT|ALT', action = act.SendString '\x1b[37;7~' },
  { key = '5',     mods = 'CTRL|SHIFT|ALT', action = act.SendString '\x1b[37;7~' },
  { key = '"',     mods = 'CTRL|ALT',       action = act.SendString '\x1b[34;7~' },
  { key = '"',     mods = 'CTRL|SHIFT|ALT', action = act.SendString '\x1b[34;7~' },
  { key = "'",     mods = 'CTRL|SHIFT|ALT', action = act.SendString '\x1b[34;7~' },
}

require('ui')(config)

return config
