local map = vim.keymap.set

-- fzf-lua
map("n", "<leader><space>", "<cmd>FzfLua files<cr>", { desc = "Find files" })
map("n", "<leader>/", "<cmd>FzfLua live_grep<cr>", { desc = "Grep in notes" })
map("n", "<leader>fb", "<cmd>FzfLua buffers<cr>", { desc = "Buffers" })
map("n", "<leader>fr", "<cmd>FzfLua oldfiles<cr>", { desc = "Recent files" })

-- same Alt shortcuts as VS Code: Alt+e explorer (oil), Alt+g git (lazygit)
map("n", "<M-e>", function()
  if vim.bo.filetype == "oil" then
    require("oil").close()
  else
    require("oil").open()
  end
end, { desc = "Toggle oil" })
map("n", "<M-g>", "<leader>gg", { remap = true, desc = "Lazygit (fullscreen)" })

map("n", "<leader>fc", "<cmd>FzfLua colorschemes<cr>", { desc = "Colorschemes" })

-- notes (Foam-like, uses the vault templates)
map("n", "<leader>nd", function() require("config.notes").daily() end, { desc = "Daily note" })
map("n", "<leader>nw", function() require("config.notes").weekly() end, { desc = "Weekly note" })
map("n", "<leader>nm", function() require("config.notes").monthly() end, { desc = "Monthly note" })
map("n", "<leader>nn", function() require("config.notes").new() end, { desc = "New note from template" })
map("n", "<leader>nl", function() require("config.notes").open_or_create_link() end, { desc = "Open/create [[link]]" })
map("n", "<leader>tm", "<cmd>RenderMarkdown buf_toggle<cr>", { desc = "Toggle markdown render" })

-- lazygit, fullscreen floating window
map("n", "<leader>gg", function()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = vim.o.columns,
    height = vim.o.lines - 2, -- leave the cmdline visible
    row = 0,
    col = 0,
    style = "minimal",
    border = "none",
  })
  vim.fn.jobstart({ "lazygit" }, {
    term = true,
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
    end,
  })
  vim.cmd.startinsert()
end, { desc = "Lazygit (fullscreen)" })
