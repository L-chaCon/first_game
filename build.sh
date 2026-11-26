#!/bin/bash
# Build script. Like Casey's build.bat (HMH Day 001): call the compiler directly, no IDE.
# Unity build: one .mm file is the whole program for now.
set -e
cd "$(dirname "$0")"
mkdir -p build

# -g                 debug info, so lldb can show source lines and variables
# -O0                no optimization (easier to debug; variables aren't optimized away)
# -fno-exceptions    C-style C++: no exceptions, no RTTI
# -fobjc-arc         Objective-C automatic reference counting (only matters in the .mm file)
# HANDMADE_INTERNAL  1 = developer build (debug-only features allowed)
# HANDMADE_SLOW      1 = slow checks allowed (Assert)
CommonFlags="-g -O0 -std=c++17 -Wall -Wextra -Wno-unused-parameter -Wno-unused-function \
  -Wno-unused-variable -fno-exceptions -fno-rtti -fobjc-arc \
  -DHANDMADE_INTERNAL=1 -DHANDMADE_SLOW=1"

clang++ $CommonFlags code/macos_handmade.mm -o build/handmade -framework Cocoa -framework QuartzCore

echo "Built build/handmade"
