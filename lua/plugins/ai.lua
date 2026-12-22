local sonnet = "claude-sonnet-5.6"

return {
  {
    "olimorris/codecompanion.nvim",
    version = "*",
    cmd = {
      "CodeCompanion",
      "CodeCompanionChat",
      "CodeCompanionCmd",
      "CodeCompanionActions",
    },
    opts = function()
      return {
        adapters = {
          acp = {
            copilot_acp = function()
              return require("codecompanion.adapters").extend("copilot_acp", {
                commands = {
                  -- Fusion can't be set as a `model` over ACP, only through CLI flags
                  default = {
                    "copilot",
                    "--acp",
                    "--stdio",
                    "--model",
                    "fusion",
                    "--fusion-tier",
                    "standard",
                  },
                },
              })
            end,
          },
        },
        interactions = {
          chat = {
            adapter = {
              name = "copilot_acp",
            },
            keymaps = {
              clear = {
                modes = {
                  n = "gX",
                },
                index = 6,
                callback = "keymaps.clear",
                description = "Clear Chat",
              },
            },
          },
          inline = {
            adapter = {
              name = "copilot",
              model = sonnet,
            },
          },
          background = {
            adapter = {
              name = "copilot",
              model = sonnet,
            },
            chat = {
              opts = {
                enabled = true,
              },
            },
          },
        },
        extensions = {
          history = {
            enabled = true,
            opts = {
              title_generation_opts = {
                adapter = "copilot",
                model = sonnet,
              },
              summary = {
                generation_opts = {
                  adapter = "copilot",
                  model = sonnet,
                },
              },
            },
          },
          ui = {
            enabled = true,
          },
        },
      }
    end,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "ravitemer/codecompanion-history.nvim",
      "mrjones2014/codecompanion-ui.nvim",
    },
    keys = {
      {
        "<C-S-.>",
        "<cmd>CodeCompanionChat Toggle<cr>",
        mode = { "n", "v" },
        noremap = true,
        silent = true,
        desc = "CodeCompanion Toggle",
      },
      { "<leader>ac", "", desc = "Code Companion" },
      {
        "<leader>aca",
        "<cmd>CodeCompanionActions<cr>",
        mode = { "n", "v" },
        noremap = true,
        silent = true,
        desc = "CodeCompanion Actions",
      },
      {
        "<leader>acA",
        "<cmd>CodeCompanionChat Add<cr>",
        mode = { "v" },
        noremap = true,
        silent = true,
        desc = "CodeCompanion Add",
      },
    },
  },
  {
    "yetone/avante.nvim",
    optional = true,
    opts = {},
  },
  {
    {
      "folke/sidekick.nvim",
      dependencies = {
        { dir = "~/Dev/personal/sidekick-rex.nvim", name = "sidekick-rex.nvim" },
      },
      optional = true,
      config = function(_, opts)
        require("sidekick-rex").setup()
        require("sidekick").setup(opts)
      end,
      opts = {
        cli = {
          mux = {
            enabled = vim.env.REX_SESSION ~= nil or vim.env.TMUX ~= nil,
            backend = vim.env.REX_SESSION and "rex" or "tmux",
            create = "split",
          },
          tools = {
            opencode = {
              keys = { prompt = { "<a-p>", "prompt" } },
            },
          },
        },
      },
      keys = {
        {
          "<c-.>",
          function()
            require("sidekick.cli").toggle()
          end,
          desc = "Sidekick Toggle",
          mode = { "n", "t", "i", "x" },
        },
        {
          "<leader>aa",
          function()
            require("sidekick.cli").toggle()
          end,
          desc = "Sidekick Toggle CLI",
        },
      },
    },
    {
      "nvim-lualine/lualine.nvim",
      optional = true,
      opts = function(_, opts)
        opts.options.disabled_filetypes.winbar =
          vim.list_extend(opts.options.disabled_filetypes.winbar or {}, { "sidekick_terminal" })
      end,
    },
  },
  {
    "zbirenbaum/copilot.lua",
    optional = true,
    opts = {},
  },
  {
    "piersolenski/wtf.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "folke/snacks.nvim",
    },
    opts = {
      provider = "copilot",
      providers = {
        copilot = {
          model_id = sonnet,
        },
      },
      picker = "snacks",
    },
    keys = {
      { "<leader>aD", "", desc = "Diagnostics With AI" },
      {
        "<leader>aDd",
        mode = { "n", "x" },
        function()
          require("wtf").diagnose()
        end,
        desc = "Debug diagnostic with AI",
      },
      {
        "<leader>aDf",
        mode = { "n", "x" },
        function()
          require("wtf").fix()
        end,
        desc = "Fix diagnostic with AI",
      },
      {
        mode = { "n" },
        "<leader>aDs",
        function()
          require("wtf").search()
        end,
        desc = "Search diagnostic with Google",
      },
      {
        mode = { "n" },
        "<leader>aDp",
        function()
          require("wtf").pick_provider()
        end,
        desc = "Pick provider",
      },
      {
        mode = { "n" },
        "<leader>aDh",
        function()
          require("wtf").history()
        end,
        desc = "Populate the quickfix list with previous chat history",
      },
      {
        mode = { "n" },
        "<leader>aDg",
        function()
          require("wtf").grep_history()
        end,
        desc = "Grep previous chat history with picker",
      },
      {
        "<leader>aDy",
        mode = { "n", "x" },
        function()
          require("wtf").yank()
        end,
        desc = "Yank diagnostic to clipboard",
      },
    },
  },
}
