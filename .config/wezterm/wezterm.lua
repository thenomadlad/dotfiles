local wezterm = require('wezterm')
local act = wezterm.action
local config = wezterm.config_builder()

config.font_size = 13
config.color_scheme = 'Tokyo Night'
config.tab_bar_at_bottom = false
-- WezTerm draws the title bar itself, so we pick its colors.
config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
local bg = wezterm.color.get_builtin_schemes()['Tokyo Night'].background
-- The fancy bar has no padding setting; its height follows the frame font size (default 12).
config.window_frame = { active_titlebar_bg = bg, inactive_titlebar_bg = bg, font_size = 13 }
-- Tab colors from the Tokyo Night palette: blue active tab, muted inactive tabs.
config.colors = {
  tab_bar = {
    background = bg,
    inactive_tab_edge = '#16161e',
    active_tab = { bg_color = '#7aa2f7', fg_color = bg },
    inactive_tab = { bg_color = bg, fg_color = '#565f89' },
    inactive_tab_hover = { bg_color = '#292e42', fg_color = '#c0caf5' },
    new_tab = { bg_color = bg, fg_color = '#565f89' },
    new_tab_hover = { bg_color = '#292e42', fg_color = '#c0caf5' },
  },
}
-- Show the pane title at the right of the tab bar, in the Tokyo Night foreground color.
wezterm.on('update-status', function(window)
  window:set_right_status(wezterm.format({
    { Foreground = { Color = '#c0caf5' } },
    { Text = window:active_tab():active_pane():get_title() .. '  ' },
  }))
end)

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
