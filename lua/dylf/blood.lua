local M = {}

-- Blood puts an item's attribute (`@derive(Eq)`) inside the item node, so tree-sitter thinks the
-- empty line after it is already inside the struct body and indents it. Keep the attribute's indent.
function M.indentexpr()
	local lnum = vim.v.lnum
	if vim.fn.getline(lnum):match("^%s*$") then
		local prev = vim.fn.prevnonblank(lnum - 1)
		if prev > 0 then
			local line = vim.fn.getline(prev)
			local _, opens = line:gsub("%(", "")
			local _, closes = line:gsub("%)", "")
			if line:match("^%s*@") and opens == closes then
				return vim.fn.indent(prev)
			end
		end
	end
	return require("nvim-treesitter.indent").get_indent(lnum)
end

return M
