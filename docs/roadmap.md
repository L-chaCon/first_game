# Roadmap

Each step lists the matching Handmade Hero episode(s). Episode pages:
`https://guide.handmadehero.org/code/dayNNN/` (NNN = 3 digits, e.g. day001).
Casey works on Windows; see `win32-translation.md` for what replaces his API calls.
Steps marked *(ours)* aren't in early HMH; we add them because of our game.

Status: ⬜ not started · 🟨 in progress · ✅ done

## Phase 0 — Setup
| | Step | HMH | Notes |
|---|---|---|---|
| ✅ | `build.sh`, unity build | 001 | clang |
| ✅ | Step through it in lldb | 001 | lldb works |

## Phase 1 — First pixels (events, render, debug info)
| | Step | HMH | Notes |
|---|---|---|---|
| ✅ | Open a window, own event loop, close cleanly, print mouse/keys | 002 | Cocoa |
| ✅ | Back buffer, animated gradient (owner wrote `RenderWeirdGradient`) | 003–005 | CGImage → CALayer |
| ⬜ | Keyboard + mouse events into a `game_input` struct | 006, 013 | pointer is primary for us |
| 🟨 | Frame timing: measure ms/frame + FPS (010 ✅, owner), fixed frame rate (018 ⬜) | 010, 018 | `clock_gettime_nsec_np(CLOCK_UPTIME_RAW)` |
| ⬜ | Platform/game split (`handmade_platform.h`) | 011–014 | do this early, it's the core |
| ⬜ | Switch Pro Controller: stick moves a game-drawn cursor, A = click (same pointer as the mouse) | 006, 013 | GameController framework, dead zone, Nintendo A/B layout |
| ⬜ | Draw rectangles | 026+ (DrawRectangle) | |
| ⬜ | Draw a bitmap (sprite) from memory | ~038 | the real primitive of a 2D pixel-art game |
| ⬜ | Tiny bitmap font, debug overlay (FPS, ms/frame, mouse pos) | *(ours; HMH does fonts much later, ~160s)* | embedded font in code |

## Phase 2 — Finish the platform layer
| | Step | HMH | Notes |
|---|---|---|---|
| ⬜ | Sound output (sine wave). Episodes 007–009 postponed until here | 007–009, 012 | CoreAudio |
| ⬜ | Debug file I/O | 015 | POSIX |
| ⬜ | Compiler switches | 016 | clang flags |
| ⬜ | Gamepad + unified input | 006, 017 | GameController |
| ⬜ | Audio sync | 019–020 | |
| ⬜ | Hot reload game code | 021–022 | dlopen a `.dylib` |
| ⬜ | Looped live code editing (record/replay input) | 023 | |
| ⬜ | Cleanup | 024–025 | |
| ⬜ | Pixel-art scaling: low internal resolution, nearest-neighbour upscale | *(ours)* | |

## Phase 3 — The game (owner leads)
Point-and-click, text + pixel art, turn-based. Engine pieces we'll need (each gets HMH refs
when we get there): bitmap loading (HMH ~038), text rendering, clickable objects / hit
testing, scenes, dialogue / decision trees, simple animation, save/load.

## Later — more platforms
- **Linux** (`code/linux_handmade.cpp`): 🟨 skeleton written (window, events, back buffer,
  arrow keys, frame timing + cycles), **not yet run on the Omarchy machine**. Then it tracks
  the Mac layer step by step. Display is 1:1 (no scaling) for now.
- **Nintendo Switch** — needs Nintendo developer program access.
