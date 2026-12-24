return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- the main branch does not support lazy-loading
		build = ":TSUpdate",
		dependencies = {
			{ "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
			"nvim-treesitter/nvim-treesitter-context",
			"RRethy/nvim-treesitter-endwise",
			"windwp/nvim-ts-autotag",
		},
		config = function()
			-- Parsers that are not in nvim-treesitter's own list. No `queries` key on purpose:
			-- upstream's indents.scm uses Zed capture names, ours lives in ~/.config/nvim/queries/blood.
			vim.api.nvim_create_autocmd("User", {
				pattern = "TSUpdate",
				callback = function()
					require("nvim-treesitter.parsers").blood = {
						install_info = {
							url = "https://github.com/anomalyco/tree-sitter-blood",
							branch = "main",
						},
					}
				end,
			})

			require("nvim-treesitter").install({
				"astro",
				"bash",
				"blood",
				"c",
				"cpp",
				"css",
				"diff",
				"dockerfile",
				"elixir",
				"gdscript",
				"gitcommit",
				"gitignore",
				"gleam",
				"go",
				"graphql",
				"html",
				"http",
				"javascript",
				"json",
				"just",
				"kdl",
				"lua",
				"make",
				"markdown",
				"markdown_inline",
				"ocaml",
				"php",
				"prisma",
				"python",
				"query",
				"rust",
				"scss",
				"svelte",
				"toml",
				"tsx",
				"twig",
				"typescript",
				"vim",
				"vimdoc",
				"xml",
				"yaml",
			})

			-- Neovim 0.12 + current Treesitter markdown fenced-code injections can
			-- crash hover buffers while resolving the info string language. Keep the
			-- non-fence markdown injections and let hover/code fences render plainly.
			vim.treesitter.query.set("markdown", "injections", [[
((html_block) @injection.content
  (#set! injection.language "html")
  (#set! injection.combined)
  (#set! injection.include-children))

((minus_metadata) @injection.content
  (#set! injection.language "yaml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

((plus_metadata) @injection.content
  (#set! injection.language "toml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

([
  (inline)
  (pipe_table_cell)
] @injection.content
  (#set! injection.language "markdown_inline"))
			]])

			require("nvim-treesitter-textobjects").setup({
				select = { lookahead = true },
				move = { set_jumps = true },
			})

			require("nvim-ts-autotag").setup()

			require("treesitter-context").setup({
				max_lines = 3,
				patterns = {
					typescript = {
						"const",
					},
				},
			})
			vim.api.nvim_set_hl(0, "TreesitterContext", { link = "CursorLine" })

			-- Everything below used to be implicit `nvim-treesitter.configs` modules (master branch).
			-- It is now wired per buffer, only where a parser exists.
			local select = require("nvim-treesitter-textobjects.select")
			local move = require("nvim-treesitter-textobjects.move")
			local swap = require("nvim-treesitter-textobjects.swap")

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("dylf_treesitter", { clear = true }),
				callback = function(args)
					local buf = args.buf
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang or not pcall(vim.treesitter.start, buf, lang) then
						return
					end

					if vim.treesitter.query.get(lang, "indents") then
						vim.bo[buf].indentexpr = lang == "blood" and "v:lua.require'dylf.blood'.indentexpr()"
							or "v:lua.require'nvim-treesitter'.indentexpr()"
					end

					-- Not for help, quickfix, prompts, etc.
					if vim.bo[buf].buftype ~= "" then
						return
					end

					local function map(mode, lhs, rhs, desc)
						vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "TS: " .. desc })
					end

					-- Incremental selection (built into Neovim: `an` parent node, `in` child node)
					vim.keymap.set("n", "<CR>", "van", { buffer = buf, remap = true, desc = "TS: init selection" })
					vim.keymap.set("x", "<CR>", "an", { buffer = buf, remap = true, desc = "TS: grow selection" })
					vim.keymap.set("x", "<TAB>", "an", { buffer = buf, remap = true, desc = "TS: grow selection" })
					vim.keymap.set("x", "<S-TAB>", "in", { buffer = buf, remap = true, desc = "TS: shrink selection" })

					-- Text objects
					local function sel(lhs, query, desc)
						map({ "x", "o" }, lhs, function()
							select.select_textobject(query, "textobjects")
						end, desc)
					end
					sel("aa", "@parameter.outer", "around parameter")
					sel("ia", "@parameter.inner", "inner parameter")
					sel("af", "@function.outer", "around function")
					sel("if", "@function.inner", "inner function")
					sel("ac", "@class.outer", "around class")
					sel("ic", "@class.inner", "inner class")

					local function go(lhs, fn, query, desc)
						map({ "n", "x", "o" }, lhs, function()
							move[fn](query, "textobjects")
						end, desc)
					end
					go("]m", "goto_next_start", "@function.outer", "next function start")
					go("]]", "goto_next_start", "@class.outer", "next class start")
					go("]M", "goto_next_end", "@function.outer", "next function end")
					go("][", "goto_next_end", "@class.outer", "next class end")
					go("[m", "goto_previous_start", "@function.outer", "previous function start")
					go("[[", "goto_previous_start", "@class.outer", "previous class start")
					go("[M", "goto_previous_end", "@function.outer", "previous function end")
					go("[]", "goto_previous_end", "@class.outer", "previous class end")

					map("n", "<C-n>", function()
						swap.swap_next("@parameter.inner")
					end, "swap with next parameter")
					map("n", "<C-p>", function()
						swap.swap_previous("@parameter.inner")
					end, "swap with previous parameter")
				end,
			})
		end,
	},
}
