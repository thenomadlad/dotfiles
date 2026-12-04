local wezterm = require('wezterm')
local act = wezterm.action
local config = wezterm.config_builder()

config.font_size = 13
config.color_scheme = 'Tokyo Night'
config.tab_bar_at_bottom = true
-- ponytail: macOS 26+ draws the native title bar see-through and the nightly does not cover it
-- (wezterm#8153); paint it in the background color. Drop the flag once a nightly fixes it.
-- TITLE|RESIZE is the default, and other OSes ignore the macOS flag.
config.window_decorations = 'MACOS_USE_BACKGROUND_COLOR_AS_TITLEBAR_COLOR|TITLE|RESIZE'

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

require('links')

return config
