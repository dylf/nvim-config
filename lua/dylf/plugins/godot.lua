return {
	"Mathijs-Bakker/godotdev.nvim",
	dependencies = {
		"mfussenegger/nvim-dap",
		"rcarriga/nvim-dap-ui",
		"nvim-treesitter/nvim-treesitter",
	},
	opts = {
		editor_host = "127.0.0.1",
		editor_port = tonumber(os.getenv("GDScript_Port")) or 6005,
		debug_port = 6006,
		godot_path = os.getenv("GODOT_PATH") or "godot",
		autostart_editor_server = false,
		formatter = false,
		treesitter = {
			auto_setup = false,
		},
	},
	config = function(_, opts)
		local lsp = require("dylf.lsp")
		local editor_server = require("godotdev.start_editor_server")

		require("godotdev").setup(opts)

		local gdscript = vim.lsp.config.gdscript
		if not gdscript then
			return
		end

		local godotdev_on_attach = gdscript.on_attach
		gdscript.on_attach = function(client, bufnr)
			if godotdev_on_attach then
				godotdev_on_attach(client, bufnr)
			end
			lsp.on_attach(client, bufnr)
		end

		gdscript.capabilities = vim.tbl_deep_extend("force", gdscript.capabilities or {}, lsp.capabilities)

		local group = vim.api.nvim_create_augroup("dylf_godot_project_server", { clear = true })
		vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
			group = group,
			callback = function(args)
				if vim.v.servername ~= "" then
					return
				end

				local name = vim.api.nvim_buf_get_name(args.buf)
				if name == "" then
					return
				end

				local dir = vim.fs.dirname(name)
				if not dir then
					return
				end

				local root = vim.fs.find({ "project.godot" }, { upward = true, path = dir })[1]
				if not root then
					return
				end

				editor_server.start_editor_server(opts.editor_server and opts.editor_server.address or nil)
			end,
			desc = "Start Neovim server automatically inside Godot projects",
		})
	end,
}
