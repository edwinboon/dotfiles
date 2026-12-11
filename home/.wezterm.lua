-- Pull in the wezterm API
local wezterm = require("wezterm")

-- This will hold the configuration
local config = wezterm.config_builder()

-- Keymaps
config.keys = {
  {key="Enter", mods="SHIFT", action=wezterm.action{SendString="\x1b\r"}},
}

-- Set nerd font (falls back to Meslo until the FiraCode cask is installed)
config.font = wezterm.font_with_fallback({ "FiraCode Nerd Font", "MesloLGS Nerd Font Mono" })
config.font_size = 19

-- Breathing room around the text, like the Starship screenshots
config.window_padding = { left = 24, right = 24, top = 16, bottom = 16 }

-- Config the tab bar
config.enable_tab_bar = false

-- Set color scheme: Hyper Snazzy (the theme used in the Starship screenshots)
config.colors = {
	foreground = "#EFF0EB",
	background = "#15161C",
	cursor_bg = "#97979B",
	cursor_border = "#97979B",
	cursor_fg = "#15161C",
	selection_bg = "#343746",
	selection_fg = "#EFF0EB",
	ansi = { "#343746", "#FF5C57", "#5AF78E", "#F3F99D", "#57C7FF", "#FF6AC1", "#9AEDFE", "#F1F1F0" },
	brights = { "#686868", "#FF5C57", "#5AF78E", "#F3F99D", "#57C7FF", "#FF6AC1", "#9AEDFE", "#EFF0EB" },
}

-- config.window_background_opacity = 0.75
-- config.macos_window_background_blur = 10

-- Return the configuration
return config
