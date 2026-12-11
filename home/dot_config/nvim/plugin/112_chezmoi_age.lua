-- AI Disclaimer: Claude Opus 5.5 Medium generated this.

-- Transparently edit chezmoi's age-encrypted source files in place.
local src = vim.fs.normalize(vim.env.CHEZMOI_SRC or "~/.local/share/chezmoi")
local grp = vim.api.nvim_create_augroup("chezmoi_age", {})
local attrs = {
	encrypted = true,
	private = true,
	readonly = true,
	empty = true,
	executable = true,
	exact = true,
	create = true,
	modify = true,
}

-- .../private_dot_ssh/encrypted_config.age -> ~/.ssh/config (for filetype detection)
local function target_name(path)
	local parts = {}
	for c in path:sub(#src + 2):gsub("^home/", ""):gmatch("[^/]+") do
		c = c:gsub("%.age$", ""):gsub("%.tmpl$", "")
		while true do
			local p, rest = c:match("^(%l+)_(.+)$")
			if not (p and attrs[p]) then
				break
			end
			c = rest
		end
		parts[#parts + 1] = (c:gsub("^dot_", "."))
	end
	return vim.fs.normalize("~/" .. table.concat(parts, "/"))
end

vim.api.nvim_create_autocmd("BufReadCmd", {
	group = grp,
	pattern = src .. "/*.age",
	callback = function(a)
		vim.opt_local.swapfile, vim.opt_local.undofile = false, false -- no plaintext on disk
		local out = vim.fn.systemlist({ "chezmoi", "decrypt", a.match })
		if vim.v.shell_error ~= 0 then
			return vim.notify(table.concat(out, "\n"), vim.log.levels.ERROR)
		end
		vim.api.nvim_buf_set_lines(a.buf, 0, -1, false, out)
		vim.bo[a.buf].modified = false
		vim.bo[a.buf].filetype = vim.filetype.match({ filename = target_name(a.match), buf = a.buf }) or ""
	end,
})

vim.api.nvim_create_autocmd("BufWriteCmd", {
	group = grp,
	pattern = src .. "/*.age",
	callback = function(a)
		local text = table.concat(vim.api.nvim_buf_get_lines(a.buf, 0, -1, false), "\n") .. "\n"
		local out = vim.fn.system({ "chezmoi", "encrypt", "--output", a.match }, text)
		if vim.v.shell_error ~= 0 then
			return vim.notify(out, vim.log.levels.ERROR)
		end
		vim.bo[a.buf].modified = false
	end,
})
