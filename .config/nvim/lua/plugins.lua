-- Run post-update hooks for plugins when installed or updated
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name = ev.data.spec and ev.data.spec.name
		local kind = ev.data.kind
		if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			pcall(vim.cmd, "TSUpdate")
		end
	end,
})

vim.pack.add({
	-- Dependencies first
	{ src = "https://github.com/nvim-lua/plenary.nvim" },
	{ src = "https://github.com/L3MON4D3/LuaSnip" },
	{ src = "https://github.com/hrsh7th/cmp-nvim-lsp" },
	{ src = "https://github.com/hrsh7th/cmp-buffer" },
	{ src = "https://github.com/hrsh7th/cmp-nvim-lsp-signature-help" },
	{ src = "https://github.com/saadparwaiz1/cmp_luasnip" },

	-- UI & editing plugins
	{ src = "https://github.com/folke/tokyonight.nvim" },
	{ src = "https://github.com/nvim-lualine/lualine.nvim" },
	{ src = "https://github.com/tomtom/tcomment_vim" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },
	{ src = "https://github.com/windwp/nvim-autopairs" },
	{
		src = "https://github.com/kylechui/nvim-surround",
		version = vim.version.range("*"),
	},
	{ src = "https://github.com/gpanders/editorconfig.nvim" },
	{ src = "https://github.com/mg979/vim-visual-multi" },
	{ src = "https://github.com/tpope/vim-fugitive" },
	{ src = "https://github.com/norcalli/nvim-colorizer.lua" },
	{ src = "https://github.com/nvim-telescope/telescope.nvim" },
	{ src = "https://github.com/neovim/nvim-lspconfig" },
	{ src = "https://github.com/hrsh7th/nvim-cmp" },
})

-- Theme: Tokyo Night ('night' variant)
require("tokyonight").setup({
	style = "night",
	transparent = true,
})
vim.cmd([[colorscheme tokyonight]])

-- Status line
require("lualine").setup({
	theme = "tokyonight",
	icons_enabled = false,
	sections = {
		lualine_x = {
			"encoding",
			{
				"fileformat",
				symbols = {
					unix = "lf",
					dos = "crlf",
					mac = "cr",
				},
			},
			"filetype",
		},
	},
})

-- Treesitter: Highlighting and more
-- Note: If nvim-treesitter.configs is no longer present in your installed version,
-- run `:checkhealth nvim-treesitter` and use `require("nvim-treesitter").install(...)`.
local ok_ts, ts_configs = pcall(require, "nvim-treesitter.configs")
if ok_ts then
	ts_configs.setup({
		ensure_installed = { "c", "lua", "python", "rust" },
		highlight = {
			enable = true,
		},
	})
end

-- Autopairs
require("nvim-autopairs").setup({})

-- Surround
require("nvim-surround").setup({})

-- Telescope
local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, {})
vim.keymap.set("n", "<leader>fg", builtin.live_grep, {})
vim.keymap.set("n", "<leader>fb", builtin.buffers, {})
vim.keymap.set("n", "<leader>fh", builtin.help_tags, {})

-- nvim-cmp: Completion
local cmp = require("cmp")
local luasnip = require("luasnip")

local function has_words_before()
	unpack = unpack or table.unpack
	local line, col = unpack(vim.api.nvim_win_get_cursor(0))
	return col ~= 0
		and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
end

cmp.setup({
	snippet = {
		expand = function(args)
			luasnip.lsp_expand(args.body)
		end,
	},
	mapping = cmp.mapping.preset.insert({
		["<C-b>"] = cmp.mapping.scroll_docs(-4),
		["<C-f>"] = cmp.mapping.scroll_docs(4),
		["<C-Space>"] = cmp.mapping.complete(),
		["<C-e>"] = cmp.mapping.abort(),
		["<CR>"] = cmp.mapping.confirm({ select = true }),
		["<C-n>"] = cmp.mapping(function(fallback)
			if cmp.visible() then
				cmp.select_next_item()
			elseif luasnip.expand_or_jumpable() then
				luasnip.expand_or_jump()
			elseif has_words_before() then
				cmp.complete()
			else
				fallback()
			end
		end, { "i", "s" }),
		["<C-p>"] = cmp.mapping(function(fallback)
			if cmp.visible() then
				cmp.select_prev_item()
			elseif luasnip.jumpable(-1) then
				luasnip.jump(-1)
			else
				fallback()
			end
		end, { "i", "s" }),
	}),
	sources = {
		{ name = "nvim_lsp_signature_help" },
		{ name = "nvim_lsp" },
		{ name = "luasnip" },
		{ name = "buffer" },
	},
})

-- LSP support (Neovim 0.11+ / 0.12+ native API + nvim-lspconfig server configs)
local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config("clangd", { capabilities = capabilities })
vim.lsp.config("rust_analyzer", { capabilities = capabilities })
vim.lsp.enable({ "clangd", "rust_analyzer" })
