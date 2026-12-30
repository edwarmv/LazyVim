return {
  { -- Markdown
    {
      "MeanderingProgrammer/render-markdown.nvim",
      ft = { "kulala_ui" },
      opts = {
        code = {
          border = "thick",
        },
        html = {
          comment = {
            conceal = false,
          },
        },
      },
    },
    {
      "delphinus/md-render.nvim",
      dependencies = {
        { "nvim-mini/mini.icons" },
        { "delphinus/budoux.lua" },
      },
      keys = {
        { "<Leader>cP", "<Plug>(md-render-toggle)", desc = "Markdown render (toggle)" },
      },
    },
    {
      "yousefhadder/markdown-plus.nvim",
      ft = "markdown",
      opts = {},
    },
  },
  {
    "charlesnicholson/plantuml.nvim",
    dependencies = { "aklt/plantuml-syntax" },
    opts = {
      auto_start = true,
      auto_update = true,
      http_port = 8764,
      plantuml_server_url = "http://www.plantuml.com/plantuml",
      auto_launch_browser = "never",
    },
  },
  {
    "Owen-Dechow/videre.nvim",
    cmd = "Videre",
    dependencies = {
      "Owen-Dechow/graph_view_yaml_parser",
      "Owen-Dechow/graph_view_toml_parser",
      "a-usr/xml2lua.nvim",
    },
    opts = {
      box_style = vim.o.winborder,
    },
    keys = {
      { "<leader>cg", "<cmd>Videre<cr>", ft = { "json", "yaml", "toml", "xml" }, desc = "View As Graph" },
    },
  },
}
