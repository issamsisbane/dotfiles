-- Foam-like note helpers: reads the vault's own templates in .foam/templates
-- (frontmatter `foam_template.filepath`, $FOAM_TITLE, $FOAM_DATE_*, ${1:$TM_FILENAME_BASE})
local M = {}

local root = vim.fn.expand("~/notes")
local templates = root .. "/.foam/templates"

local function subst(s, title)
  -- ordered: the `${1:...}` placeholder must go before the variable it wraps
  local repl = {
    { "${1:$TM_FILENAME_BASE}", title },
    { "$TM_FILENAME_BASE", title },
    { "$FOAM_TITLE", title },
    { "$FOAM_DATE_YEAR", os.date("%Y") },
    { "$FOAM_DATE_MONTH", os.date("%m") },
    { "$FOAM_DATE_DATE", os.date("%d") },
  }
  for _, r in ipairs(repl) do
    s = s:gsub(vim.pesc(r[1]), function()
      return r[2]
    end)
  end
  return s
end

-- returns the template body (without the foam_template block) and its target path, relative to the vault
function M.render(name, title)
  local lines = vim.fn.readfile(templates .. "/" .. name .. ".md")
  local out, filepath, body_start = {}, nil, 1

  if lines[1] == "---" then
    local fm_end
    for i = 2, #lines do
      if lines[i] == "---" then
        fm_end = i
        break
      end
    end
    if fm_end then
      local fm, in_foam = {}, false
      for i = 2, fm_end - 1 do
        local l = lines[i]
        if l:match("^foam_template:") then
          in_foam = true
        elseif in_foam and l:match("^%s") then
          filepath = l:match('^%s+filepath:%s*"(.-)"%s*$') or filepath
        else
          in_foam = false
          table.insert(fm, l)
        end
      end
      if #fm > 0 then
        table.insert(out, "---")
        vim.list_extend(out, fm)
        table.insert(out, "---")
      end
      body_start = fm_end + 1
    end
  end

  for i = body_start, #lines do
    table.insert(out, lines[i])
  end
  for i, l in ipairs(out) do
    out[i] = subst(l, title)
  end

  if filepath then
    filepath = subst(filepath:gsub("\\ ", " "):gsub("^/", ""), title)
  end
  return out, filepath
end

local function open(template, title, fallback)
  local lines, rel = M.render(template, title)
  local path = root .. "/" .. (rel or fallback)
  if not vim.uv.fs_stat(path) then
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    vim.fn.writefile(lines, path)
  end
  vim.cmd.edit(vim.fn.fnameescape(path))
end

function M.daily()
  local d = os.date("%Y-%m-%d")
  open("daily-note", d, "4 - JOURNAL/Daily/" .. d .. ".md")
end

function M.weekly()
  local w = os.date("%G-W%V")
  open("weekly-note", w, "4 - JOURNAL/Weekly/" .. w .. ".md")
end

function M.monthly()
  local m = os.date("%Y-%m")
  open("monthly-note", m, "4 - JOURNAL/Monthly/" .. m .. ".md")
end

-- pick one of the vault templates, ask for a title, create the note where the template says
function M.new()
  local names = {}
  for f in vim.fs.dir(templates) do
    if f:match("%.md$") then
      table.insert(names, (f:gsub("%.md$", "")))
    end
  end
  table.sort(names)
  require("fzf-lua").register_ui_select()
  vim.ui.select(names, { prompt = "Template> " }, function(template)
    if not template then
      return
    end
    vim.ui.input({ prompt = "Titre: " }, function(title)
      if title and title ~= "" then
        open(template, title, "0 - INBOX/" .. title .. ".md")
      end
    end)
  end)
end

-- [[link]] under the cursor: open the note if it exists, otherwise create it in the INBOX
function M.open_or_create_link()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1
  local init = 1
  while true do
    local s, e, inner = line:find("%[%[(.-)%]%]", init)
    if not s then
      return vim.notify("Pas de [[lien]] sous le curseur", vim.log.levels.WARN)
    end
    if col >= s and col <= e then
      local target = inner:gsub("|.*$", "")
      target = target:gsub("#.*$", "")
      local found = vim.fs.find(target .. ".md", { path = root, type = "file", limit = 1 })[1]
      if found then
        return vim.cmd.edit(vim.fn.fnameescape(found))
      end
      return open("new-note", target, "0 - INBOX/" .. target .. ".md")
    end
    init = e + 1
  end
end

return M
