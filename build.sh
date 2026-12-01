#!/bin/bash
# Build script. Like Casey's build.bat (HMH Day 001): call the compiler directly, no IDE.
# Unity build: one platform file is the whole program; it #includes the game.
# Picks the platform layer from the OS: macOS -> code/macos_handmade.mm, Linux -> code/linux_handmade.cpp
set -e
cd "$(dirname "$0")"
mkdir -p build

# -g                 debug info, so the debugger can show source lines and variables
# -O0                no optimization (easier to debug; variables aren't optimized away)
# -fno-exceptions    C-style C++: no exceptions, no RTTI
# HANDMADE_INTERNAL  1 = developer build (debug-only features allowed)
# HANDMADE_SLOW      1 = slow checks allowed (Assert)
CommonFlags="-g -O0 -std=c++17 -Wall -Wextra -Wno-unused-parameter -Wno-unused-function \
  -Wno-unused-variable -fno-exceptions -fno-rtti \
  -DHANDMADE_INTERNAL=1 -DHANDMADE_SLOW=1"

case "$(uname -s)" in
Darwin)
    # macOS wants GUI programs inside an .app bundle (a folder with a fixed layout + Info.plist).
    # Without it the system has no app identity and logs noise to the terminal.
    App=build/Handmade.app
    mkdir -p "$App/Contents/MacOS"

    cat > "$App/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>      <string>com.chacon.handmade</string>
    <key>CFBundleName</key>            <string>Handmade</string>
    <key>CFBundleExecutable</key>      <string>handmade</string>
    <key>CFBundlePackageType</key>     <string>APPL</string>
    <key>CFBundleVersion</key>         <string>0.1</string>
    <key>NSPrincipalClass</key>        <string>NSApplication</string>
    <key>NSHighResolutionCapable</key> <true/>
</dict>
</plist>
EOF

    # -fobjc-arc: Objective-C automatic reference counting (the .mm file only)
    clang++ $CommonFlags -fobjc-arc code/macos_handmade.mm -o "$App/Contents/MacOS/handmade" \
      -framework Cocoa -framework QuartzCore
    echo "Built $App  (run: ./run.sh   debug: ./debug.sh)"
    ;;
Linux)
    # -lX11: the X11 client library (window, events, drawing). Comes with the libx11 package.
    clang++ $CommonFlags code/linux_handmade.cpp -o build/handmade -lX11
    echo "Built build/handmade  (run: ./run.sh   debug: ./debug.sh)"
    ;;
*)
    echo "No platform layer for $(uname -s) yet" >&2
    exit 1
    ;;
esac
