# mark-and-jump.nvim

A plugin for Neovim that helps you quickly navigating between your open buffers

## Features

- Mark the current buffer so you can jump to it with your desired keyboard shortcut, hence the name "Mark and Jump".
- Automatic optional keymap setup with simple config
- Not using global marks
- Automatically removes the mark from the buffer when the buffer is deleted (not reopening closed buffers)

## Install

Use your favorite package manager to install it, examples:

### lazy.nvim
```lua
{
    'mvezer/mark-and-jump.nvim',
    opts = {},
}
```

### vim.pack (neovim 0.12)
```lua

vim.pack.add({ "https://github.com/mvezer/mark-and-jump.nvim" })

require("mark-and-jump").setup()
```

## Configuration

(TBA)

