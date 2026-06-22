-- Language overrides for JS/TS, Go, Python, Rust
-- Place at: ~/.config/nvim/lua/plugins/lang-overrides.lua
-- Requires LazyVim language extras:
--   typescript, json, go, python, rust

return {
  -- LSP server configuration
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- JS/TS
        ts_ls = {
          settings = {
            typescript = {
              inlayHints = {
                includeInlayParameterNameHints = "all",
                includeInlayVariableTypeHints = true,
                includeInlayFunctionParameterTypeHints = true,
              },
            },
            javascript = {
              inlayHints = {
                includeInlayParameterNameHints = "all",
                includeInlayVariableTypeHints = true,
                includeInlayFunctionParameterTypeHints = true,
              },
            },
          },
        },

        -- Go
        gopls = {
          settings = {
            gopls = {
              gofumpt = true,
              usePlaceholders = true,
              completeUnimported = true,
              staticcheck = true,
              analyses = {
                unusedparams = true,
                shadow = true,
              },
            },
          },
        },

        -- Python
        pyright = {
          settings = {
            pyright = {
              disableOrganizeImports = true, -- use ruff
            },
            python = {
              analysis = {
                ignore = { "*" }, -- use ruff for lint/diag, pyright for types only
                typeCheckingMode = "standard",
              },
            },
          },
        },

        -- Rust
        rust_analyzer = {
          settings = {
            ["rust-analyzer"] = {
              cargo = { allFeatures = true },
              checkOnSave = { command = "clippy" },
              procMacro = { enable = true },
            },
          },
        },
      },
    },
  },

  -- Formatting via conform.nvim
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        -- JS/TS ecosystem
        javascript = { "biome", "prettier", stop_after_first = true },
        typescript = { "biome", "prettier", stop_after_first = true },
        javascriptreact = { "biome", "prettier", stop_after_first = true },
        typescriptreact = { "biome", "prettier", stop_after_first = true },
        json = { "biome", "prettier", stop_after_first = true },
        jsonc = { "biome", "prettier", stop_after_first = true },
        css = { "prettier" },
        scss = { "prettier" },
        html = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },

        -- Go
        go = { "gofumpt", "goimports" },

        -- Python
        python = { "ruff_format", "ruff_organize_imports" },

        -- Rust
        rust = { "rustfmt" },

        -- Shell
        sh = { "shfmt" },
      },
      formatters = {
        biome = {
          -- Use biome check --write for formatting
          command = "biome",
          args = { "format", "--write", "$FILENAME" },
          stdin = false,
        },
        goimports = {
          command = "goimports",
          args = { "$FILENAME" },
          stdin = false,
        },
      },
    },
  },

  -- Linting via nvim-lint
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        python = { "ruff" },
        go = { "golangcilint" },
        -- JS/TS linting handled by ts_ls/eslint if enabled
      },
    },
  },

  -- Treesitter: ensure parsers are installed
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "bash",
        "go",
        "javascript",
        "json",
        "jsonc",
        "lua",
        "markdown",
        "markdown_inline",
        "python",
        "rust",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "yaml",
      },
    },
  },

  -- Optional: better rust experience with rustaceanvim
  -- LazyVim rust extra already includes this; this just ensures settings stick
  {
    "mrcjkb/rustaceanvim",
    opts = {
      server = {
        default_settings = {
          ["rust-analyzer"] = {
            cargo = { allFeatures = true },
            checkOnSave = { command = "clippy" },
          },
        },
      },
    },
  },
}
