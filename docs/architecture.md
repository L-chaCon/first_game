# Architecture

## The big idea: platform layer vs game layer
Handmade Hero splits the program into two parts (HMH Day 011 — *The Basics of Platform API
Design*, https://guide.handmadehero.org/code/day011/):

```
+------------------------------+        +--------------------------------+
|  Platform layer (per OS)     |        |  Game layer (same on every OS) |
|  code/macos_handmade.mm      | -----> |  code/handmade.cpp             |
|  code/linux_handmade.cpp     |  calls |                                |
|  someday: switch_...         | <----- |  asks for services (file I/O)  |
|  owns: window, input, audio, |        |  owns: game state, simulation, |
|  timing, memory, files       |        |  rendering pixels, mixing sound|
+------------------------------+        +--------------------------------+
                \                                 /
                 \--- code/handmade_platform.h ---/
                      (the only shared contract)
```

- The **platform layer** is the "translation layer". It turns OS things (Cocoa events,
  CoreAudio callbacks, Mach timers) into plain data structs, calls the game once per frame,
  then shows the pixels and plays the samples the game produced.
- The **game layer** knows nothing about the OS. It gets:
  - `game_memory` — one big block of memory allocated once at startup
  - `game_input` — input state for this frame
  - `game_offscreen_buffer` — pixels to draw into
  - `game_sound_output_buffer` — audio samples to fill
- Per frame: `GameUpdateAndRender(memory, input, buffer)` and `GameGetSoundSamples(...)`.

## Rules that keep the game portable (important for Linux and Switch)
- Game code includes only `handmade_platform.h` (+ its own headers). No OS headers, no libc
  calls that touch the OS (no `malloc`, `fopen`, `printf` to stdout).
- The game never allocates. It carves everything out of `game_memory`.
- The game never blocks or owns the loop. The platform calls it.
- Fixed-size types everywhere (`int32`, `uint8`...). All targets are little-endian 64-bit.
- Assets load through platform-provided functions, never by path tricks.

## Input for a point-and-click game
HMH treats the mouse as a debug extra. For us the **pointer is primary**:
- `game_input` carries a pointer position (in back-buffer pixels) and button states, plus
  keyboard/controller buttons mapped to abstract actions.
- On Switch there's no mouse: the platform layer will produce the same pointer from the
  touchscreen or a stick-driven cursor. The game doesn't care where it came from.

## Rendering
- Software rendering: the game writes 32-bit pixels into a back buffer; the platform layer
  shows it on screen. Pixel art suits this: render at a low fixed resolution and let the
  platform scale it up with nearest-neighbour (sharp pixels).

## macOS specifics
- Cocoa (windows, events) is an Objective-C API, so the macOS layer is an Objective-C++
  file (`.mm`). The game layer stays plain C-style C++ (`.cpp`).
- We drive our own loop (poll events each frame) instead of handing control to
  `[NSApp run]`, to match HMH's structure.
- See `win32-translation.md` for the mapping of each Win32 thing Casey uses.

## Planned files (will change as we go)
```
build.sh                    build script (clang)
code/handmade_platform.h    contract between platform and game
code/handmade.h / .cpp      game layer
code/macos_handmade.mm      macOS platform layer (Cocoa)
code/linux_handmade.cpp     Linux platform layer (X11, runs on Wayland via XWayland)
build/                      output (git-ignored)
data/                       assets
```
