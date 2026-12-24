return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main", -- master is archived; main is the actively maintained rewrite
  build = ":TSUpdate",
  lazy = false,
  config = function()
    -- kept intentionally small: this is a markdown vault, not a polyglot codebase
    require("nvim-treesitter").install({ "markdown", "markdown_inline", "yaml" })
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "markdown", "yaml" },
      callback = function()
        vim.treesitter.start()
      end,
    })
  end,
}
