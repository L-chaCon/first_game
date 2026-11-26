#!/bin/bash
# Run the game from the terminal (printf output shows here).
# OS_ACTIVITY_MODE=disable hides macOS system log noise (e.g. com.apple.linkd errors that
# unsigned dev builds trigger). Our own printf output is unaffected.
cd "$(dirname "$0")"
OS_ACTIVITY_MODE=disable exec build/Handmade.app/Contents/MacOS/handmade "$@"
