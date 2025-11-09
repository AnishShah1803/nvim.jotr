-- Command wrappers for jotr CLI

local M = {}
local jotr = require("jotr")

-- Helper to open file in Neovim
local function open_file(filepath)
  if jotr.config.open_in_nvim then
    vim.cmd("edit " .. vim.fn.fnameescape(filepath))
  else
    -- Use external editor
    vim.fn.system(string.format("%s %s &", vim.env.EDITOR or "nvim", filepath))
  end
end

-- Daily note
function M.daily()
  local output = jotr.exec("daily --path")
  if output then
    local filepath = vim.trim(output)
    open_file(filepath)
  end
end

-- Daily note with prompt
function M.daily_prompt()
  jotr.exec("daily --prompt", { silent = true })
  M.daily()
end

-- Yesterday's note
function M.yesterday()
  local output = jotr.exec("daily --yesterday --path")
  if output then
    local filepath = vim.trim(output)
    open_file(filepath)
  end
end

-- Capture
function M.capture()
  vim.ui.input({ prompt = "Capture: " }, function(input)
    if input and input ~= "" then
      jotr.exec(string.format('capture "%s"', input:gsub('"', '\\"')), { silent = true })
      vim.notify("Captured: " .. input, vim.log.levels.INFO)
    end
  end)
end

-- Search
function M.search()
  vim.ui.input({ prompt = "Search: " }, function(input)
    if input and input ~= "" then
      local output = jotr.exec(string.format('search "%s"', input:gsub('"', '\\"')))
      if output and output ~= "" then
        if jotr.config.use_float then
          jotr.show_float(output)
        else
          vim.cmd("new")
          vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(output, "\n"))
        end
      else
        vim.notify("No results found", vim.log.levels.INFO)
      end
    end
  end)
end

-- Dashboard (TUI)
function M.dashboard()
  -- Open in terminal
  vim.cmd("terminal jotr dashboard")
  vim.cmd("startinsert")
end

-- Note create
function M.note_create()
  vim.ui.input({ prompt = "Note name: " }, function(name)
    if name and name ~= "" then
      local output = jotr.exec(string.format('note create --name "%s" --path', name:gsub('"', '\\"')))
      if output then
        local filepath = vim.trim(output)
        open_file(filepath)
      end
    end
  end)
end

-- Note open (fuzzy find)
function M.note_open()
  -- Use fzf if available, otherwise list
  local has_fzf = vim.fn.executable("fzf") == 1
  
  if has_fzf then
    -- Get list of notes
    local output = jotr.exec("note list --path-only")
    if output then
      local notes = vim.split(output, "\n")
      
      -- Use vim.ui.select for fuzzy finding
      vim.ui.select(notes, {
        prompt = "Select note:",
        format_item = function(item)
          return vim.fn.fnamemodify(item, ":t:r")
        end,
      }, function(choice)
        if choice then
          open_file(choice)
        end
      end)
    end
  else
    -- Fallback: just open note command
    vim.fn.system("jotr note open")
  end
end

-- Quick actions menu
function M.quick()
  vim.cmd("terminal jotr quick")
  vim.cmd("startinsert")
end

-- Summary
function M.summary()
  local output = jotr.exec("summary")
  if output then
    if jotr.config.use_float then
      jotr.show_float(output)
    else
      vim.cmd("new")
      vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(output, "\n"))
    end
  end
end

-- Stats
function M.stats()
  local output = jotr.exec("stats")
  if output then
    if jotr.config.use_float then
      jotr.show_float(output)
    else
      vim.cmd("new")
      vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(output, "\n"))
    end
  end
end

-- Sync tasks
function M.sync()
  jotr.exec("sync", { silent = true })
  vim.notify("Tasks synced", vim.log.levels.INFO)
end

-- Archive
function M.archive()
  jotr.exec("archive", { silent = true })
  vim.notify("Tasks archived", vim.log.levels.INFO)
end

-- Streak
function M.streak()
  local output = jotr.exec("streak")
  if output then
    vim.notify(output, vim.log.levels.INFO)
  end
end

-- Setup (called from init.lua)
function M.setup(config)
  -- Store config reference
  M.config = config
end

return M

