return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = "markdown",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  opts = {
    heading = {
      -- keep the raw `##` markers and the highlighted background, drop the icons
      icons = {},
      sign = false,
    },
    html = {
      -- always show `<!-- comments -->` instead of hiding them away from the cursor line
      comment = { conceal = false },
    },
  },
}
