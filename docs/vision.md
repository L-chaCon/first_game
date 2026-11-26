# Vision

## Goal
Make a first game and the engine under it, from scratch, to learn how games actually work.
This first game is a learning vehicle; a "real" game comes after.

## Ground rules
- **Learn by doing.** Start small, get something on screen, then grow it.
- **AI is welcome.** AI may write code. The owner asks for concepts along the way.
- **Handmade approach.** Follow the path of Casey Muratori's Handmade Hero: no engine, no
  game libraries, write the platform layer and the game ourselves.
- **Platform code is delegated.** Everything OS-specific is written by AI and sits behind a
  thin translation layer. That layer must be solid, because it has to carry the game to
  several platforms.
- **The game is original.** We follow HMH's *engine* path, not its game.

## Target platforms
1. **macOS** (Apple Silicon) — where all early development happens.
2. **Linux** — tested on an Omarchy machine (Arch + Hyprland, i.e. Wayland).
3. **Nintendo Switch** — long-term goal. Official Switch development requires Nintendo's
   developer program and an SDK under NDA, so that layer can't be written until then. Our job
   now is to keep the game layer 100% portable so a Switch layer is "just another platform
   file".

## The game (high level)
- Mostly **text and pixel art**, **point-and-click** style.
- Things move on screen, but play is **turn-based** / decision-tree driven, with clickable
  (actionable) objects.
- Low performance demands. Software rendering (CPU draws every pixel) is plenty. If it lags,
  the code is wrong, not the hardware.
- Details of the design come later (Phase 3).

## Machine
- macOS, Apple Silicon (arm64)
- Apple clang (Command Line Tools), lldb, no Xcode IDE
- Editor: Neovim, terminal-based workflow
