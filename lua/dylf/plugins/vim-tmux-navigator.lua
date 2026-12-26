return {
	"christoomey/vim-tmux-navigator",
	lazy = false,
	init = function()
		if vim.env.HERDR_PANE_ID then
			vim.g.tmux_navigator_no_mappings = 1
		end
	end,
	config = function()
		if not vim.env.HERDR_PANE_ID then
			return
		end
		-- Resolve the managed checkout from Herdr's registry rather than hardcoding its hash.
		local config_home = vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")
		local ok, registry = pcall(function()
			return vim.json.decode(table.concat(vim.fn.readfile(config_home .. "/herdr/plugins.json"), "\n"))
		end)
		if ok then
			for _, plugin in ipairs(registry) do
				if plugin.plugin_id == "vim-herdr-navigation" and plugin.enabled then
					dofile(plugin.plugin_root .. "/editor/nvim.lua")
					return
				end
			end
		end
		vim.notify("Herdr Vim navigation plugin is not installed/enabled", vim.log.levels.WARN)
	end,
}
