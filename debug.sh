#!/bin/bash
# Start lldb on the game. Same log-noise filter as run.sh.
# Use the real path inside the .app (not a symlink) so macOS sees the app identity.
cd "$(dirname "$0")"
exec lldb -o 'settings set target.env-vars OS_ACTIVITY_MODE=disable' \
  build/Handmade.app/Contents/MacOS/handmade "$@"
