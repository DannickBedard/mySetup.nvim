-- Quick navigation into a Viridem worktree (like loom, but for C:\viridem-worktrees).
-- Lists every folder of the worktrees root, newest first.
-- Each one also opens the worktree root (oil) in that window.
--   <CR>   : :tcd into it in the current tab
--   <C-t>  : open it in a new tab (:tcd)
--   <C-v>  : open it in a vsplit (:lcd for that window)
--   <C-s>  : open it in a split (:lcd for that window)

local M = {}

M.root = "C:/viridem-worktrees"

local function list_worktrees()
  local items = {}
  local handle = vim.loop.fs_scandir(M.root)
  if not handle then
    return items
  end
  while true do
    local name, type = vim.loop.fs_scandir_next(handle)
    if not name then break end
    if type == "directory" then
      local path = M.root .. "/" .. name
      local stat = vim.loop.fs_stat(path)
      table.insert(items, { name = name, path = path, mtime = stat and stat.mtime.sec or 0 })
    end
  end
  table.sort(items, function(a, b) return a.mtime > b.mtime end)
  return items
end

local function go(path, how)
  if how == "tab" then
    vim.cmd("tabnew")
    vim.cmd("tcd " .. vim.fn.fnameescape(path))
  elseif how == "vsplit" then
    vim.cmd("vsplit")
    vim.cmd("lcd " .. vim.fn.fnameescape(path))
  elseif how == "split" then
    vim.cmd("split")
    vim.cmd("lcd " .. vim.fn.fnameescape(path))
  else
    vim.cmd("tcd " .. vim.fn.fnameescape(path))
  end
  -- Show the worktree root in the current window so the jump is visible
  vim.cmd("edit " .. vim.fn.fnameescape(path))
  vim.notify("Worktree: " .. path)
end

function M.pick()
  local items = list_worktrees()
  if #items == 0 then
    vim.notify("No worktree found in " .. M.root, vim.log.levels.WARN)
    return
  end

  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  pickers.new({}, {
    prompt_title = "Viridem worktrees",
    finder = finders.new_table({
      results = items,
      entry_maker = function(item)
        return { value = item, display = item.name, ordinal = item.name, path = item.path }
      end,
    }),
    sorter = conf.generic_sorter({}),
    previewer = false,
    attach_mappings = function(prompt_bufnr, map)
      local function open(how)
        return function()
          local entry = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if entry then go(entry.value.path, how) end
        end
      end
      actions.select_default:replace(open("current"))
      map({ "i", "n" }, "<C-t>", open("tab"))
      map({ "i", "n" }, "<C-v>", open("vsplit"))
      map({ "i", "n" }, "<C-s>", open("split"))
      return true
    end,
  }):find()
end

return M
