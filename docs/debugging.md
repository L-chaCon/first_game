# Debugging

Casey uses the Visual Studio debugger on Windows.
- **Linux:** the **RAD Debugger** (see "Linux: RAD Debugger" below). Graphical, from the
  same people who make debuggers for games; closest thing to Casey's Visual Studio workflow.
- **macOS:** RAD Debugger doesn't run there. We use **lldb** (comes with the Command Line
Tools) in a terminal split next to Neovim. Optional later: nvim-dap + codelldb to set
breakpoints from inside Neovim.

## Linux: RAD Debugger
(The Linux layer is removed for now, see `decisions.md`. Kept for when it returns.)
- Linux support is **early** (v0.9.29-alpha, Sep 2026): x64 only, expect some rough edges.
  If it misbehaves, `gdb build/handmade` is the fallback.
- Install on Arch/Omarchy from the AUR: `yay -S raddebugger` (packaged by one of the RAD
  developers). It's itself an X11 program, so it runs through XWayland like our game.
- `./debug.sh` opens it with `build/handmade` as the target. Then: click in the source to set
  a breakpoint, F5 to run, F10 step over, F11 step into, Shift+F5 stop. Hover or use the Watch
  panel to see variables.
- Docs: https://github.com/EpicGames/raddebugger

The rest of this page is lldb (macOS).

## Why it works
`build.sh` compiles with `-g` (keep debug info: source lines, variable names) and `-O0` (no
optimization, so the machine code follows the source line by line).

## Start
```sh
./build.sh
./debug.sh      # lldb on build/Handmade.app, with macOS log noise hidden
```
Run without the debugger: `./run.sh`.

Why scripts: macOS wants GUI programs inside an `.app` bundle, and logs noise to the
terminal for dev builds. The scripts use the real path inside the bundle and set
`OS_ACTIVITY_MODE=disable` to hide that noise (our `printf` output still shows).

## Cheat sheet
| Command | Short | What it does |
|---|---|---|
| `breakpoint set -f macos_handmade.mm -l 121` | `b macos_handmade.mm:121` | stop at a line |
| `breakpoint set -n main` | `b main` | stop at a function |
| `breakpoint list` / `breakpoint delete 1` | `br l` / `br del 1` | manage breakpoints |
| `run` | `r` | start the program |
| `continue` | `c` | keep running until the next breakpoint |
| `next` | `n` | run one line, step *over* function calls |
| `step` | `s` | run one line, step *into* function calls |
| `finish` | | run until the current function returns |
| `frame variable` | `v` | show all local variables |
| `frame variable MouseX` | `v MouseX` | show one variable |
| `print MouseX * 2` | `p MouseX * 2` | evaluate an expression |
| `bt` | | backtrace: which functions called us |
| `gui` | | full-screen text UI: source + variables (Esc to leave) |
| `kill` / `quit` | `q` | stop the program / leave lldb |

Press Enter on an empty line to repeat the last command (handy with `n`).

## Assert
`Assert(x)` in our code calls `__builtin_debugtrap()` when `x` is false. Under lldb, the
program stops right on that line so you can inspect variables. Without lldb, it crashes.

## Gotcha: breakpoints in the event loop
A breakpoint inside the event loop freezes the window (the app can't process events while
stopped). That's expected. `c` to continue.

## Gotcha: uninitialized variables
If you stop on the line that *assigns* a variable, that line hasn't run yet. The variable still
holds whatever bytes were on the stack (it has an address, but it doesn't point to a real
object). Printing a field of it may crash the expression with `EXC_BAD_ACCESS`. lldb undoes
the crash, so nothing breaks. Fix: `n` once, then print again.

## Exercise (Phase 0)
1. `./debug.sh`
2. Find the line number of the first `switch ([Event type])` (in Neovim: `/switch`), then
   `b macos_handmade.mm:<that line>` and `r`. Line numbers change when the file is edited or
   reformatted, so always check. The breakpoint must be *after* `Event` is assigned, or
   `Event` holds garbage (see "Gotcha: uninitialized variables").
3. `v Event`, `p Event.type` (shows the enum name), `n` a few times, `c`
4. Move the mouse over the window, then `c` again: watch which branch runs
5. `br del 1`, `c`, then quit the app with Escape
