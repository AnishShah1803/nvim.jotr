-- nvim-jotr: Neovim plugin for jotr CLI
-- This is a thin wrapper that calls the jotr CLI tool

local M = {}

-- Default configuration
M.config = {
  -- Path to jotr binary (defaults to 'jotr' in PATH)
  jotr_bin = "jotr",
  
  -- Default keymaps (set to false to disable)
  keymaps = {
    daily = "<leader>jd",
    capture = "<leader>jc",
    search = "<leader>js",
    dashboard = "<leader>jj",
    note_create = "<leader>jn",
    note_open = "<leader>jo",
    quick = "<leader>jq",
    summary = "<leader>jt",
  },
  
  -- Open notes in Neovim (true) or external editor (false)
  open_in_nvim = true,
  
  -- Show output in floating window (true) or split (false)
  use_float = true,
  
  -- Float window options
  float_opts = {
    relative = "editor",
    width = 0.8,
    height = 0.8,
    row = 0.1,
    col = 0.1,
    style = "minimal",
    border = "rounded",
  },
}

-- Check if jotr is installed
function M.check_jotr()
  local handle = io.popen(M.config.jotr_bin .. " version 2>&1")
  if not handle then
    return false
  end
  local result = handle:read("*a")
  handle:close()
  return result:match("jotr") ~= nil
end

-- Execute jotr command and return output
function M.exec(args, opts)
  opts = opts or {}
  local cmd = M.config.jotr_bin .. " " .. args
  
  if opts.silent then
    vim.fn.system(cmd)
    return
  end
  
  local output = vim.fn.system(cmd)
  local exit_code = vim.v.shell_error
  
  if exit_code ~= 0 then
    vim.notify("jotr error: " .. output, vim.log.levels.ERROR)
    return nil
  end
  
  return output
end

-- Show output in floating window
function M.show_float(content, opts)
  opts = opts or {}
  local buf = vim.api.nvim_create_buf(false, true)
  
  -- Set content
  local lines = vim.split(content, "\n")
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  
  -- Calculate dimensions
  local width = math.floor(vim.o.columns * M.config.float_opts.width)
  local height = math.floor(vim.o.lines * M.config.float_opts.height)
  local row = math.floor(vim.o.lines * M.config.float_opts.row)
  local col = math.floor(vim.o.columns * M.config.float_opts.col)
  
  -- Create window
  local win_opts = {
    relative = M.config.float_opts.relative,
    width = width,
    height = height,
    row = row,
    col = col,
    style = M.config.float_opts.style,
    border = M.config.float_opts.border,
  }
  
  local win = vim.api.nvim_open_win(buf, true, win_opts)
  
  -- Set buffer options
  vim.api.nvim_buf_set_option(buf, "modifiable", false)
  vim.api.nvim_buf_set_option(buf, "bufhidden", "wipe")
  
  -- Close on q or Esc
  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":close<CR>", { noremap = true, silent = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":close<CR>", { noremap = true, silent = true })
  
  return buf, win
end

-- Setup function
function M.setup(opts)
  -- Merge user config with defaults
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
  
  -- Check if jotr is installed
  if not M.check_jotr() then
    vim.notify(
      "jotr CLI not found. Please install it first: https://github.com/yourusername/jotr",
      vim.log.levels.WARN
    )
    return
  end
  
  -- Load commands module
  require("jotr.commands").setup(M.config)
  
  -- Set up keymaps if enabled
  if M.config.keymaps then
    local commands = require("jotr.commands")
    for cmd, key in pairs(M.config.keymaps) do
      if key then
        vim.keymap.set("n", key, function()
          commands[cmd]()
        end, { desc = "jotr: " .. cmd })
      end
    end
  end
  
  vim.notify("jotr.nvim loaded", vim.log.levels.INFO)
end

return M

