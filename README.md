# nvim-jotr

Neovim plugin for [jotr](../jotr) - a powerful command-line note-taking and task management system.

This is a **thin wrapper** that provides seamless Neovim integration for the jotr CLI tool.

## Features

- 🎯 **Seamless Integration** - Use jotr from within Neovim
- ⌨️ **Keybindings** - Quick access to all jotr commands
- 🪟 **Floating Windows** - Beautiful UI for search results and summaries
- 📝 **Auto-open Notes** - Notes open directly in Neovim buffers
- 🔧 **Configurable** - Customize keybindings and behavior
- 🚀 **Lightweight** - Just calls the CLI, no duplication

## Requirements

- Neovim 0.8+
- [jotr CLI](../jotr) installed and in PATH

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "yourusername/nvim-jotr",
  dependencies = {
    -- Optional: for better UI
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    require("jotr").setup({
      -- Optional: customize keybindings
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
    })
  end,
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "yourusername/nvim-jotr",
  config = function()
    require("jotr").setup()
  end
}
```

### Using [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'yourusername/nvim-jotr'

lua << EOF
require("jotr").setup()
EOF
```

## Configuration

Default configuration:

```lua
require("jotr").setup({
  -- Path to jotr binary (defaults to 'jotr' in PATH)
  jotr_bin = "jotr",
  
  -- Keybindings (set to false to disable)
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
})
```

## Usage

### Commands

| Command | Description | Keymap |
|---------|-------------|--------|
| `:JotrDaily` | Open today's daily note | `<leader>jd` |
| `:JotrCapture` | Quick capture | `<leader>jc` |
| `:JotrSearch` | Search notes | `<leader>js` |
| `:JotrDashboard` | Open TUI dashboard | `<leader>jj` |
| `:JotrNoteCreate` | Create new note | `<leader>jn` |
| `:JotrNoteOpen` | Open note (fuzzy find) | `<leader>jo` |
| `:JotrQuick` | Quick actions menu | `<leader>jq` |
| `:JotrSummary` | Show task summary | `<leader>jt` |
| `:JotrStats` | Show statistics | |
| `:JotrSync` | Sync tasks | |
| `:JotrArchive` | Archive completed tasks | |
| `:JotrStreak` | Show daily note streak | |

### Aliases

Short commands for quick access:

- `:Jotr` - Open dashboard
- `:JD` - Daily note
- `:JC` - Capture
- `:JS` - Search
- `:JN` - New note
- `:JO` - Open note

### Examples

```lua
-- Open today's daily note
:JotrDaily
-- or
<leader>jd

-- Quick capture
:JotrCapture
-- Type your note and press Enter

-- Search notes
:JotrSearch
-- Type search term and press Enter
-- Results appear in floating window

-- Create new note
:JotrNoteCreate
-- Type note name and press Enter
-- Note opens in buffer

-- Open dashboard
:Jotr
-- or
<leader>jj
```

## How It Works

This plugin is a **thin wrapper** around the jotr CLI:

1. You press a keybinding (e.g., `<leader>jd`)
2. Plugin calls `jotr daily --path`
3. Opens the returned file path in Neovim

**Benefits:**
- ✅ One codebase to maintain (the Go CLI)
- ✅ CLI and plugin stay in sync
- ✅ Can use jotr from terminal OR editor
- ✅ Lightweight plugin (just Lua wrappers)

## Troubleshooting

### "jotr CLI not found"

Make sure jotr is installed and in your PATH:

```bash
which jotr
jotr version
```

If not installed, see [jotr installation guide](../jotr/INSTALL.md).

### Custom jotr path

If jotr is not in PATH, specify the full path:

```lua
require("jotr").setup({
  jotr_bin = "/usr/local/bin/jotr",
})
```

## Telescope Integration (Optional)

If you have [Telescope](https://github.com/nvim-telescope/telescope.nvim) installed, you get enhanced fuzzy finding:

```lua
-- In your Neovim config
require("jotr.telescope").setup()

-- Use Telescope pickers
:Telescope jotr notes      -- Fuzzy find notes with preview
:Telescope jotr grep       -- Live grep in notes
:Telescope jotr tags       -- Search tags

-- Or with keybindings
vim.keymap.set("n", "<leader>jf", ":Telescope jotr notes<CR>")
vim.keymap.set("n", "<leader>jg", ":Telescope jotr grep<CR>")
vim.keymap.set("n", "<leader>jt", ":Telescope jotr tags<CR>")
```

## Related

- [jotr CLI](../jotr) - The main CLI tool
- [jotr Wiki](../jotr.wiki) - Full documentation

## License

MIT License - see [LICENSE](LICENSE)

