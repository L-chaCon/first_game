#!/bin/bash
# Start a debugger on the game.
# macOS: lldb (terminal). Linux: RAD Debugger if installed (graphical), otherwise gdb/lldb.
cd "$(dirname "$0")"
case "$(uname -s)" in
Darwin)
    # Same log-noise filter as run.sh. Real path inside the .app (not a symlink) so macOS
    # sees the app identity.
    exec lldb -o 'settings set target.env-vars OS_ACTIVITY_MODE=disable' \
      build/Handmade.app/Contents/MacOS/handmade "$@"
    ;;
*)
    if command -v raddbg >/dev/null; then
        # Opens the RAD Debugger with build/handmade as its target. Press F5 to run.
        exec raddbg build/handmade "$@"
    elif command -v gdb >/dev/null; then
        exec gdb build/handmade "$@"
    else
        exec lldb build/handmade "$@"
    fi
    ;;
esac
