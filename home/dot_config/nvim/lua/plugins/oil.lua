-- file manager as a buffer: create/delete/rename/move notes by editing lines.
-- bound to "-" to match the oil-code binding already used in VS Code.
return {
  "stevearc/oil.nvim",
  keys = {
    { "-", "<cmd>Oil<cr>", desc = "Open parent directory" },
  },
  opts = {
    default_file_explorer = true,
    view_options = { show_hidden = true },
  },
}
