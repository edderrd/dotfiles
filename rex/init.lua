-- Migrated terminal keybindings.

-- tmux (~/.tmux.conf)
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>h", "pane.split", { direction = "down" })
rex.bind("ctrl+p", "client.tab.previous")
rex.bind("ctrl+n", "client.tab.next")
rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("alt+left", "pane.resize", { amount = 5, direction = "left" })
rex.bind("alt+right", "pane.resize", { amount = 5, direction = "right" })
rex.bind("alt+up", "pane.resize", { amount = 5, direction = "up" })
rex.bind("alt+down", "pane.resize", { amount = 5, direction = "down" })
rex.bind("alt+1", "client.tab.goto", { index = 1 })
rex.bind("alt+2", "client.tab.goto", { index = 2 })
rex.bind("alt+3", "client.tab.goto", { index = 3 })
rex.bind("alt+4", "client.tab.goto", { index = 4 })
rex.bind("alt+5", "client.tab.goto", { index = 5 })
rex.bind("alt+6", "client.tab.goto", { index = 6 })
rex.bind("alt+7", "client.tab.goto", { index = 7 })
rex.bind("alt+8", "client.tab.goto", { index = 8 })
rex.bind("alt+9", "client.tab.goto", { index = 9 })

-- Ghostty (~/.config/ghostty/config)
rex.bind("shift+cmd+f", "client.window.fullscreen.toggle")

-- kitty (~/.config/kitty/kitty.conf)
rex.bind("ctrl+shift+z", "pane.zoom")

-- WezTerm (~/.config/wezterm/wezterm.lua)
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+a>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+a>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+a>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+a>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+a>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+a>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+a>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+a>9", "client.tab.goto", { index = 9 })

-- iTerm2 (~/Library/Preferences/com.googlecode.iterm2.plist)
rex.bind("ctrl+7", "pane.send_key", { key = "ctrl+shift+-" })
rex.bind("ctrl+2", "pane.send_key", { key = "ctrl+shift+2" })
rex.bind("ctrl+8", "pane.send_key", { key = "backspace" })
rex.bind("ctrl+3", "pane.send_key", { key = "esc" })
rex.bind("ctrl+4", "pane.send_key", { key = "ctrl+\\" })
rex.bind("ctrl+-", "pane.send_key", { key = "ctrl+shift+-" })
rex.bind("ctrl+5", "pane.send_key", { key = "ctrl+]" })
rex.bind("ctrl+6", "pane.send_key", { key = "ctrl+shift+6" })

-- tmux, continued (~/.tmux.conf and its sourced plugin configs)
-- Every tmux binding is already above: the existing init.lua lines won all
-- tmux/init.lua conflicts, so this source adds no new bindings.

-- Ghostty, continued (~/.config/ghostty/config)
-- shift+cmd+f is already above: the existing init.lua line won the conflict.

-- kitty, continued (~/.config/kitty/kitty.conf)
rex.action({
	name = "kitty_hints",
	title = "Kitty Hints",
	run = function(ctx, args)
		rex.exec({ "kitten", "hints" })
	end,
})
rex.bind("ctrl+shift+e", "kitty_hints")

rex.action({
	name = "kitty_hyperlink_hints",
	title = "Kitty Hyperlink Hints",
	run = function(ctx, args)
		rex.exec({ "kitten", "hints", "--type", "hyperlink" })
	end,
})
rex.bind("ctrl+shift+p>y", "kitty_hyperlink_hints")

-- nvim navigator
local data = os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")
local plugin = data .. "/nvim/lazy/rex-navigator.nvim"
local ok, err = pcall(function()
	dofile(plugin .. "/rex/navigator.lua").setup()
end)
if not ok then
	rex.log("warn", "rex-navigator not loaded: " .. tostring(err))
end

-- WezTerm, continued (~/.config/wezterm/wezterm.lua)
-- Every translatable WezTerm key is already above: existing init.lua won all
-- WezTerm/init.lua conflicts, and tmux or kitty won the source-to-source ones.

-- Alacritty (~/.config/alacritty/alacritty.yml)
-- No active key bindings: every [[keyboard.bindings]] entry is commented out.
