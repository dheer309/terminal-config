-- Options
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.autoindent = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.smarttab = true
vim.opt.softtabstop = 4
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.termguicolors = true
vim.opt.wrap = false
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = false
vim.opt.expandtab = false
vim.g.mapleader = " "

local treesitter_languages = { "cpp", "go", "lua", "python", "javascript", "typescript" }

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

  -- Scala language server
  {
    "scalameta/nvim-metals",
    ft = { "scala", "sbt" },
    dependencies = { "nvim-lua/plenary.nvim", "hrsh7th/cmp-nvim-lsp" },
    opts = function()
      local config = require("metals").bare_config()
      config.capabilities = require("cmp_nvim_lsp").default_capabilities()
      return config
    end,
    config = function(self, metals_config)
      vim.opt_global.shortmess:remove("F")
      local group = vim.api.nvim_create_augroup("nvim-metals", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        pattern = self.ft,
        group = group,
        callback = function()
          require("metals").initialize_or_attach(metals_config)
        end,
      })
    end,
  },

  -- Colorscheme
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "mocha",
      })
      vim.cmd("colorscheme catppuccin")
    end,
  },

  -- File explorer
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        filters = {
          dotfiles = false,
          custom = { ".DS_Store", "__pycache__", ".git" },
		  git_ignored = false,
        },
        view = {
          width = 30,
        },
        actions = {
          open_file = {
            quit_on_open = false,
          },
        },
        sync_root_with_cwd = true,
        update_focused_file = {
          enable = true,
        },
		on_attach = function(bufnr)
		  local api = require("nvim-tree.api")
		  api.config.mappings.default_on_attach(bufnr)
		  vim.keymap.set("n", "T", function()
			api.node.open.tab()
			vim.cmd("tabprev")
		  end, { buffer = bufnr })
		end,
      })
    end,
  },

  -- Status bar
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({
        options = {
          theme = "catppuccin",
        },
      })
    end,
  },

  -- Surround (ysw)
  {
    "kylechui/nvim-surround",
    config = function()
      require("nvim-surround").setup()
    end,
  },

  -- Commenting (gcc & gc)
  {
    "numToStr/Comment.nvim",
    lazy = false,
	config = function()
      require("Comment").setup()
    end,
  },

  -- CSS color preview
  "ap/vim-css-color",

  -- Auto pairs
  {
    "windwp/nvim-autopairs",
    config = function()
      require("nvim-autopairs").setup()
    end,
  },

  -- LSP
{
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
    },
    config = function()
      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = { "ts_ls", "pyright", "gopls", "lua_ls", "clangd"},
      })

      vim.lsp.config("*", {
			capabilities = require("cmp_nvim_lsp").default_capabilities(),
	  })
	  vim.lsp.config("pyright", {
	  root_markers = {
		"manage.py",
		"pyrightconfig.json",
		"pyproject.toml",
		"setup.py",
		"setup.cfg",
		"requirements.txt",
		"Pipfile",
		".git",
	  },

	  before_init = function(_, config)
		local root = config.root_dir
		if not root then
		  return
		end

		local python = root .. "/.venv/bin/python"
		if vim.fn.executable(python) == 1 then
		  config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
			python = { pythonPath = python },
		  })
		end
	  end,
	})
	vim.lsp.enable({ "ts_ls", "pyright", "gopls", "lua_ls", "clangd"})
    end,
  },

  -- Autocompletion
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        snippet = {
          expand = function(args)
            require("luasnip").lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<C-Space>"] = cmp.mapping.complete(),
        }),
        sources = {
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        },
      })
    end,
  },

  -- Fuzzy finder
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local actions = require("telescope.actions")
      require("telescope").setup({
        defaults = {
          mappings = {
            i = {
              ["<Esc>"] = actions.close,
            },
          },
        },
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup()
      require("nvim-treesitter").install(treesitter_languages):wait()
    end,
  },

  -- Session persistence
	{
	  "folke/persistence.nvim",
	  config = function()
		require("persistence").setup()
	  end,
	},
})

-- Keymaps

-- File explorer
vim.keymap.set("n", "<leader>n", ":NvimTreeOpen<CR>")
vim.keymap.set("n", "<leader>t", ":NvimTreeToggle<CR>")
vim.keymap.set("n", "<leader>f", ":NvimTreeFocus<CR>")

-- Telescope
vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>")
vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<CR>")
vim.keymap.set("n", "<leader>bb", "<cmd>Telescope buffers<CR>")

-- Terminal
vim.keymap.set("n", "<leader>tv", ":vsp | term<CR>")
vim.keymap.set("n", "<leader>th", ":botright 15sp | term<CR>")
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>")

-- Delete without yanking
vim.keymap.set({"n", "v"}, "<leader>d", '"_d')

-- Scroll
vim.keymap.set("n", "<leader>j", "<C-d>")
vim.keymap.set("n", "<leader>k", "<C-u>")
vim.keymap.set("n", "<Down>", "<C-d>")
vim.keymap.set("n", "<Up>", "<C-u>")

-- LSP
vim.keymap.set("n", "gd", vim.lsp.buf.definition)
vim.keymap.set("n", "gr", vim.lsp.buf.references)
vim.keymap.set("n", "K", vim.lsp.buf.hover)
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename)
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float)
vim.keymap.set("n", "]d", vim.diagnostic.goto_next)
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev)

-- Persist sessions
vim.keymap.set("n", "<leader>qs", function() require("persistence").save() end)
vim.keymap.set("n", "<leader>ql", function() require("persistence").load() end)

-- Autoformat Go on save
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.go",
  callback = function()
    vim.lsp.buf.format()
  end,
})

-- Run current c++ file
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'cpp',
  callback = function()
    vim.keymap.set('n', '<leader>x', function()
      vim.cmd('write')
      vim.cmd('botright 12split | terminal clang++ -std=c++11 -Wall -g % -o %:r && ./%:r')
    end, { buffer = true })
  end,
})

-- Treesitter highlighting
vim.api.nvim_create_autocmd("FileType", {
  pattern = treesitter_languages,
  callback = function() vim.treesitter.start() end,
})

-- Open nvim-tree automatically
vim.api.nvim_create_autocmd("TabEnter", {
  callback = function()
    local view = require("nvim-tree.view")
    if not view.is_visible() then
      vim.cmd("NvimTreeOpen")
      vim.cmd("wincmd p")
    end
  end,
})

-- Auto restore sessions
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    vim.defer_fn(function()
      require("persistence").load()
    end, 100)
  end,
})
