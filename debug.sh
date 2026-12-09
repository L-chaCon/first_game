#!/bin/bash
# Start lldb on the game. macOS only for now.
cd "$(dirname "$0")"
# Same log-noise filter as run.sh. Real path inside the .app (not a symlink) so macOS
# sees the app identity.
exec lldb -o 'settings set target.env-vars OS_ACTIVITY_MODE=disable' \
  build/Handmade.app/Contents/MacOS/handmade "$@"
