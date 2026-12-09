# AGENTS.md — instructions for AI assistants on this repo

## What this project is
A first game **and** its engine, written from scratch to learn, following the approach of
Casey Muratori's *Handmade Hero* (HMH). The owner has no gamedev experience and is learning
by doing. Speed of learning matters more than polish.

Read `docs/README.md` first. It lists all docs.

## Who does what
- **AI owns the platform layers** (macOS now; Linux and Switch later): window, input,
  audio, timing, memory, file I/O, hot reload. Write them fully, keep them readable, comment
  the OS-specific parts.
- **The owner treats the platform layer as a black box.** Don't walk them through Cocoa /
  OS internals unless asked. Explain things at the level of the contract
  (`handmade.h`: what the game receives each frame and what it must produce).
- **The game layer is the learning area.** AI can write code there too, but explain the
  concepts as you go and prefer small steps the owner can follow.
- **Don't build game-layer things before they're needed.** The owner wants to add things
  (types, helpers, structs) explicitly, at the moment the code needs them. Only add to the
  game side what the current step requires.
- **Never edit the owner's own comments.** Update AI-written comments freely.
- The game layer **never** includes OS headers. It talks to the platform only through
  `code/handmade_platform.h`. See the portability rules in `docs/architecture.md`.

## How to work
- Explain concepts when introducing them (the owner asks often; answer plainly).
- When a step matches an HMH episode, cite it (e.g. "HMH Day 021 — Loading Game Code
  Dynamically", https://guide.handmadehero.org/code/day021/). HMH Days 1–25 are Win32; point
  to the reasoning and use `docs/win32-translation.md` for the macOS / Linux equivalent.
- Keep `docs/` updated: decisions in `docs/decisions.md`, progress in `docs/roadmap.md`,
  concept notes in `docs/concepts/`.
- Follow `docs/style.md` (C-style C++, unity build, no external libraries, no STL).
- Build with `./build.sh` (output: `build/Handmade.app`). Run with
  `./run.sh`, debug with `./debug.sh` (lldb). No CMake, no
  Xcode project.
- macOS is the only platform layer for now. The Linux layer was removed on 2026-12-09 to cut
  complexity; it comes back after the platform/game split is done (see `docs/decisions.md`).
- Owner uses Neovim + terminal. Debugger is lldb.

## Git
- Commit as we go, in small commits with clear messages.
- **Author must be montt.octavio@gmail.com** (personal). Never the work email that also
  exists on this machine. The repo-local git config sets this; check with
  `git config user.email` before committing.
- Ask before pushing.
