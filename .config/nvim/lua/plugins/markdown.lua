return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      render_modes = {}, -- в обычных буферах не рисовать ни в каком режиме
    },
    keys = {
      { "<leader>cP", "<cmd>RenderMarkdown preview<cr>", ft = "markdown", desc = "Markdown preview (split)" },
    },
  },
}
