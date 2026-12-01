local wezterm = require('wezterm')
local act = wezterm.action
local config = wezterm.config_builder()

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
