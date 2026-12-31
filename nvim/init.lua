vim.diagnostic.config({ virtual_text = true, update_in_insert = true, underline = false })
vim.opt.signcolumn = "no"
vim.opt.relativenumber = true

if vim.fn.executable("rg") == 1 then
	vim.opt.grepprg = "rg --vimgrep --smart-case"
	vim.opt.grepformat = "%f:%l:%c:%m"
end

-- theme
vim.pack.add({ "https://github.com/scozu/karasu" })
require("karasu").setup({ mode = "snow" })

-- inline completion
vim.pack.add({
	{ src = "https://github.com/saghen/blink.cmp", version = "v1.10.2" },
	{ src = "https://github.com/rafamadriz/friendly-snippets" },
})
require("blink.cmp").setup({
	keymap = { preset = "super-tab" },
	appearance = {
		use_nvim_cmp_as_default = true,
		nerd_font_variant = "mono",
	},
	signature = { enabled = true },
})

-- auto pairs
vim.pack.add({
	"https://github.com/saghen/blink.lib",
	{ src = "https://github.com/saghen/blink.pairs", version = vim.version.range("*") },
})
require("blink.pairs").download():pwait(60000)
require("blink.pairs").setup()

-- highlighting
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})
vim.pack.add({ { src = "https://github.com/nvim-treesitter/nvim-treesitter" } })
require("nvim-treesitter").install({ "python" })

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "python" },
	callback = function()
		vim.treesitter.start()
	end,
})

-- lsp
vim.pack.add({
	{ src = "https://github.com/mason-org/mason.nvim" },
	{ src = "https://github.com/mason-org/mason-lspconfig.nvim" },
	{ src = "https://github.com/neovim/nvim-lspconfig" },
})
require("mason").setup()
require("mason-lspconfig").setup({ ensure_installed = { "lua_ls", "ty", "ruff" } })

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf })
	end,
})

local capabilities = require("blink.cmp").get_lsp_capabilities()
vim.lsp.config("lua_ls", { settings = { Lua = { diagnostics = { globals = { "vim" } } } } })
vim.lsp.enable("lua_ls", { capabilities = capabilities })
vim.lsp.enable("ty", { capabilities = capabilities })
vim.lsp.config("ruff", { init_options = { settings = { lint = { enable = false } } } })
vim.lsp.enable("ruff")

-- formatting
vim.pack.add({ { src = "https://github.com/stevearc/conform.nvim" } })
require("conform").setup({
	format_on_save = { lsp_format = "fallback" },
	formatters_by_ft = {
		lua = { "stylua" },
		python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
	},
})

-- file explorer
vim.pack.add({ "https://github.com/stevearc/oil.nvim" })
require("oil").setup()
vim.keymap.set("n", "-", "<CMD>Oil<CR>")
