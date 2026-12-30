-- LaTeX editing setup: VimTeX for compiling/viewing/navigation, texlab for LSP features

---@type LazySpec
return {
  {
    "lervag/vimtex",
    ft = { "tex", "plaintex", "bib" },
    init = function()
      -- use latexmk (bundled with MiKTeX) to build in the background
      vim.g.vimtex_compiler_method = "latexmk"
      vim.g.vimtex_compiler_latexmk = {
        continuous = 1,
      }

      -- view compiled PDFs with SumatraPDF, with forward search (nvim -> pdf)
      vim.g.vimtex_view_method = "general"
      vim.g.vimtex_view_general_viewer = "SumatraPDF"
      vim.g.vimtex_view_general_options = "-reuse-instance -forward-search @tex @line @pdf"

      -- quickfix noise reduction
      vim.g.vimtex_quickfix_mode = 0
      vim.g.vimtex_syntax_conceal_disable = 0

      -- don't let vimtex's own folding override treesitter/ufo if configured elsewhere
      vim.g.vimtex_fold_enabled = false
    end,
    config = function()
      -- listen on a fixed named pipe so SumatraPDF's inverse search (via nvr)
      -- can always find this nvim instance
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "tex", "plaintex" },
        group = vim.api.nvim_create_augroup("vimtex_server", { clear = true }),
        callback = function() pcall(vim.fn.serverstart, "\\\\.\\pipe\\nvim-vimtex") end,
      })
    end,
  },

  -- register texlab as an LSP server for autolsp/mason to install and attach
  {
    "AstroNvim/astrolsp",
    opts = {
      config = {
        texlab = {
          settings = {
            texlab = {
              build = {
                executable = "latexmk",
                args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
                onSave = false, -- VimTeX already builds on save; two latexmk runs corrupt each other's aux files
              },
              forwardSearch = {
                executable = "C:/Users/Tymbe/AppData/Local/SumatraPDF/SumatraPDF.exe",
                args = {
                  "-reuse-instance",
                  "-forward-search",
                  "%f",
                  "%l",
                  "%p",
                },
              },
            },
          },
        },
      },
    },
  },

  -- ensure texlab is installed via mason
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      table.insert(opts.ensure_installed, "texlab")
    end,
  },

  -- treat the `$...$` inline math delimiter sensibly while typing
  {
    "windwp/nvim-autopairs",
    config = function(plugin, opts)
      require "astronvim.plugins.configs.nvim-autopairs"(plugin, opts)
      local npairs = require "nvim-autopairs"
      local Rule = require "nvim-autopairs.rule"
      local cond = require "nvim-autopairs.conds"
      npairs.add_rules {
        Rule("$", "$", { "tex", "plaintex" })
          :with_pair(cond.not_after_regex "%%")
          :with_move(cond.none())
          :with_del(cond.not_after_regex "xx")
          :with_cr(cond.none()),
      }
    end,
  },
}
