# SHMN Sessions

Simple session management wrapper for neovim, uses native `mksession`

## Setup

```lua
vim.pack.add({"https://github.com/shamone03/shmn-sessions.nvim"})
require("shmn-sessions").setup()
```

This provides 2 commands

1. `ShmnSaveSession`
2. `ShmnRestoreSession`
