# Decisions & open questions

## Decisions
- 2026-11-26 — Follow Handmade Hero's engine path; game design is our own.
- 2026-11-26 — C-style C++, unity build, `build.sh` with clang, no external libraries.
- 2026-11-26 — AI writes the platform layers; game layer is the learning focus.
- 2026-11-26 — macOS platform layer is Objective-C++ (`.mm`) because Cocoa requires it.
- 2026-11-26 — Platforms: macOS first, then Linux (Omarchy), Switch long-term. No Windows machine.
- 2026-11-26 — Software rendering. The game is pixel art + text, point-and-click, turn-based.
- 2026-11-26 — Mouse/pointer is primary input (abstracted so Switch can use touch/stick).
- 2026-11-26 — Use HMH Days 1–25 for the reasoning, not the Win32 code; see `win32-to-macos.md`.
- 2026-11-26 — Debugger: lldb in the terminal (Neovim user); nvim-dap optional later.
- 2026-11-26 — Commits as we go, author montt.octavio@gmail.com (set in repo-local git config).
- 2026-11-26 — No triangle-first. 2D software renderer builds up: pixels → rectangles → bitmaps → text. A triangle rasterizer is an optional side exercise only.
- 2026-11-26 — Watch HMH episodes alongside each step, not all upfront.
- 2026-11-26 — Formatting: Casey style via `.clang-format` (repo) and `~/.clang-format` (dotfiles, stowed) as the default for all C/C++.
- 2026-11-26 — Platform `.mm` includes OS headers before `handmade.cpp` (`#define internal` breaks macOS headers).
- 2026-11-26 — Temporary `usleep(16000)` frame cap until real frame timing (HMH Day 018).
- 2026-11-26 — Owner treats the platform layer as a black box (unlike Casey). Owner's world = `handmade.h` (contract) + `handmade.cpp` (game). Days 011–014 shrink the loop to one `GameUpdateAndRender` call per frame; game state (e.g. XOffset/YOffset) moves into game memory then.
- 2026-11-27 — Game layer grows on demand: nothing added before it's needed. Owner keeps explicit typedefs in `handmade.cpp` (duplicates of `handmade.h` are legal C++; left on purpose).
- 2026-11-27 — Gradient offsets are `uint32` (unsigned wrap is well-defined).
- 2026-11-27 — Order: Day 006 done (platform side), skip sound episodes 007–009 for now, go to Day 010 then 011–013. Controller (Switch Pro: stick + A) added right after `game_input` exists.
- 2026-12-01 — Day 010: frame timer uses `clock_gettime_nsec_np(CLOCK_UPTIME_RAW)` (nanoseconds, no timebase conversion). No cycle counter (no usable rdtsc on Apple Silicon). Measured at 1280x720, -O0, no sleep: ~1.3 ms drawing + ~2.8 ms platform display ≈ 4 ms/frame. `usleep` adds on top and oversleeps (16 ms asked → ~19 ms, ~30 ms/frame total); fixed in Day 018.

## Open questions
- Linux: X11 (via XWayland) or native Wayland? Decide when we get there.
- Internal resolution for the pixel art (e.g. 320×180, 640×360)? Decide in Phase 2.
