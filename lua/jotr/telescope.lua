-- Telescope integration for nvim-jotr
-- Optional: provides better fuzzy finding with Telescope

local M = {}

local has_telescope, telescope = pcall(require, "telescope")
if not has_telescope then
  return M
end

local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local previewers = require("telescope.previewers")

local jotr = require("jotr")

-- Search notes with Telescope
function M.search_notes(opts)
  opts = opts or {}
  
  -- Get all notes
  local output = jotr.exec("note list --path-only")
  if not output then
    vim.notify("Failed to get notes list", vim.log.levels.ERROR)
    return
  end
  
  local notes = vim.split(output, "\n")
  local results = {}
  
  for _, note in ipairs(notes) do
    if note ~= "" then
      table.insert(results, {
        path = note,
        display = vim.fn.fnamemodify(note, ":t:r"),
      })
    end
  end
  
  pickers.new(opts, {
    prompt_title = "jotr Notes",
    finder = finders.new_table({
      results = results,
      entry_maker = function(entry)
        return {
          value = entry,
          display = entry.display,
          ordinal = entry.display,
          path = entry.path,
        }
      end,
    }),
    sorter = conf.generic_sorter(opts),
    previewer = previewers.new_buffer_previewer({
      title = "Note Preview",
      define_preview = function(self, entry)
        conf.buffer_previewer_maker(entry.path, self.state.bufnr, {
          bufname = self.state.bufname,
        })
      end,
    }),
    attach_mappings = function(prompt_bufnr, map)
      actions.select_default:replace(function()
        actions.close(prompt_bufnr)
        local selection = action_state.get_selected_entry()
        if selection then
          vim.cmd("edit " .. vim.fn.fnameescape(selection.path))
        end
      end)
      return true
    end,
  }):find()
end

-- Search note content with live grep
function M.grep_notes(opts)
  opts = opts or {}
  
  -- Get notes directory from config
  local output = jotr.exec("configure --show-path")
  if not output then
    vim.notify("Failed to get notes directory", vim.log.levels.ERROR)
    return
  end
  
  local notes_dir = vim.trim(output)
  
  -- Use Telescope's live_grep
  require("telescope.builtin").live_grep({
    prompt_title = "Search jotr Notes",
    cwd = notes_dir,
    additional_args = function()
      return { "--hidden" }
    end,
  })
end

-- Search tags with Telescope
function M.search_tags(opts)
  opts = opts or {}
  
  -- Get all tags
  local output = jotr.exec("tags list")
  if not output then
    vim.notify("Failed to get tags list", vim.log.levels.ERROR)
    return
  end
  
  local tags = vim.split(output, "\n")
  local results = {}
  
  for _, tag in ipairs(tags) do
    if tag ~= "" and not tag:match("^%s*$") then
      table.insert(results, tag)
    end
  end
  
  pickers.new(opts, {
    prompt_title = "jotr Tags",
    finder = finders.new_table({
      results = results,
    }),
    sorter = conf.generic_sorter(opts),
    attach_mappings = function(prompt_bufnr, map)
      actions.select_default:replace(function()
        actions.close(prompt_bufnr)
        local selection = action_state.get_selected_entry()
        if selection then
          -- Find notes with this tag
          local tag_output = jotr.exec(string.format('tags find "%s"', selection[1]))
          if tag_output then
            if jotr.config.use_float then
              jotr.show_float(tag_output)
            else
              vim.cmd("new")
              vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(tag_output, "\n"))
            end
          end
        end
      end)
      return true
    end,
  }):find()
end

-- Register Telescope extension
function M.setup()
  if has_telescope then
    telescope.register_extension({
      exports = {
        notes = M.search_notes,
        grep = M.grep_notes,
        tags = M.search_tags,
      },
    })
  end
end

return M

