# Debugging

Casey uses the Visual Studio debugger on Windows. We use **lldb** (already installed with the
Command Line Tools). Terminal-first, fits a Neovim workflow.

## Plan
1. **Start with plain lldb in a terminal split** next to Neovim. Learn ~10 commands:
   run, breakpoint, step, next, finish, print, frame variable, backtrace, continue, quit.
2. **Optional later: nvim-dap + codelldb** to set breakpoints from Neovim and see variables
   in a side panel. Only if plain lldb feels too slow.

No need to switch to VS Code.

Full setup and a cheat sheet will be written in Phase 0.
