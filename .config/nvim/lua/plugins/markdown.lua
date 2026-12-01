return {
  -- по умолчанию выключен, включить на время можно через <leader>um
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = { enabled = false },
  },
  -- если не нужен совсем, вместо блока выше:
  -- { "MeanderingProgrammer/render-markdown.nvim", enabled = false },

  -- предпросмотр в браузере с синхронной прокруткой (уже входит в markdown-extra)
  {
    "iamcco/markdown-preview.nvim",
    keys = {
      { "<leader>cp", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Markdown Preview" },
    },
  },
}
