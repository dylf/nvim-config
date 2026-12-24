vim.opt_local.iskeyword:remove("_")

local function subword_w()
	for _ = 1, vim.v.count1 do
		vim.cmd.normal({ args = { "w" }, bang = true })
		while vim.fn.getline("."):sub(vim.fn.col("."), vim.fn.col(".")) == "_" do
			vim.cmd.normal({ args = { "w" }, bang = true })
		end
	end
end

vim.keymap.set("n", "w", subword_w, { buffer = true, desc = "Next subword" })
