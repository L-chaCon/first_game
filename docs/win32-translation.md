# Win32 → macOS / Linux translation

Handmade Hero's first ~25 episodes are mostly Win32 code, which doesn't map line-by-line to
other systems. How we use those episodes:

- **Watch for the *why*** — the design reasoning (why a back buffer, why poll input, why own
  the loop, why one memory block). That part is platform-independent and is the valuable bit.
- **Skip or skim the Win32 API details.** The platform layers are written by AI; this table
  says what replaces each piece.
- **From Day 026 on**, the episodes are almost entirely platform-independent game code and
  translate directly.

A community macOS port of HMH exists for comparison: https://github.com/itfrombit/osx_handmade
(older, but useful to see how someone else mapped it).

Linux layer (removed for now, see `decisions.md`; the Linux column is kept for when it returns): X11 through Xlib. On Wayland desktops (Omarchy /
Hyprland) it runs through XWayland. See `decisions.md` for why X11 and not native Wayland.

| Concept | Win32 (Casey) | macOS (us) | Linux (us) | HMH |
|---|---|---|---|---|
| Build | `build.bat` + `cl.exe` | `build.sh` + `clang` | `build.sh` + `clang` | 001 |
| Entry point | `WinMain` | `main` | `main` | 001 |
| App + window | `RegisterClass`, `CreateWindowEx` | `NSApplication`, `NSWindow` | `XOpenDisplay`, `XCreateSimpleWindow` | 002 |
| Event loop | `PeekMessage` / `DispatchMessage` | `[NSApp nextEventMatchingMask:...]` / `sendEvent` | `XPending` / `XNextEvent` | 002 |
| Window events | `WindowProc` callback | `NSWindowDelegate` methods | events in the same queue (`ClientMessage`, `ConfigureNotify`) | 002 |
| Close button | `WM_CLOSE` | `windowWillClose:` | `WM_DELETE_WINDOW` protocol | 002 |
| Drawing context | `HDC` (`GetDC`) | none needed | `GC` (`XCreateGC`) | 003–004 |
| Back buffer to screen | `StretchDIBits` | `CGImage` set as `CALayer` contents | `XPutImage` (no scaling yet) | 003–005 |
| Keyboard | `WM_KEYDOWN` messages | `NSEventTypeKeyDown` events | `KeyPress` / `KeyRelease`, `XLookupKeysym` | 006 |
| Gamepad | XInput | GameController framework (`GCController`) | evdev (`/dev/input`): TBD | 006 |
| Mouse | `GetCursorPos` (debug only) | mouse `NSEvent`s (primary input for us) | `MotionNotify`, `ButtonPress` | 023 |
| Sound | DirectSound ring buffer | CoreAudio `AudioUnit` | ALSA (or PulseAudio/PipeWire): TBD | 007–009 |
| High-res timer | `QueryPerformanceCounter` | `clock_gettime_nsec_np(CLOCK_UPTIME_RAW)` | `clock_gettime(CLOCK_MONOTONIC_RAW)` | 010 |
| CPU cycle counter | `__rdtsc` | none usable on Apple Silicon | `__rdtsc` (x86_64) | 010 |
| Big memory block | `VirtualAlloc` | `mmap` | `mmap` | 014 |
| File I/O | `CreateFile` / `ReadFile` | POSIX `open` / `read` / `write` | same as macOS | 015 |
| Sleep / frame rate | `Sleep`, `timeBeginPeriod` | `mach_wait_until` or vsync | `clock_nanosleep` or vsync | 018 |
| Load game code | `LoadLibrary` / `GetProcAddress` (.dll) | `dlopen` / `dlsym` (.dylib) | `dlopen` / `dlsym` (.so) | 021 |
| File changed? | `GetFileTime` | `stat` → `st_mtimespec` | `stat` → `st_mtim` | 022 |
| Debugger | Visual Studio | lldb (see `debugging.md`) | RAD Debugger (see `debugging.md`) | 001 |
