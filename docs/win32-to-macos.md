# Win32 → macOS translation

Handmade Hero's first ~25 episodes are mostly Win32 code, which doesn't map line-by-line to
Cocoa. How we use those episodes:

- **Watch for the *why*** — the design reasoning (why a back buffer, why poll input, why own
  the loop, why one memory block). That part is platform-independent and is the valuable bit.
- **Skip or skim the Win32 API details.** The macOS layer is written by AI; this table says
  what replaces each piece.
- **From Day 026 on**, the episodes are almost entirely platform-independent game code and
  translate directly.

A community macOS port of HMH exists for comparison: https://github.com/itfrombit/osx_handmade
(older, but useful to see how someone else mapped it).

| Concept | Win32 (Casey) | macOS (us) | HMH |
|---|---|---|---|
| Build | `build.bat` + `cl.exe` | `build.sh` + `clang` | 001 |
| Entry point | `WinMain` | `main` | 001 |
| App + window | `RegisterClass`, `CreateWindowEx` | `NSApplication`, `NSWindow` | 002 |
| Event loop | `PeekMessage` / `DispatchMessage` | `[NSApp nextEventMatchingMask:...]` / `sendEvent` | 002 |
| Window events | `WindowProc` callback | `NSWindowDelegate` methods | 002 |
| Back buffer to screen | `StretchDIBits` | `CGImage` set as `CALayer` contents (later maybe Metal texture) | 003–005 |
| Keyboard | `WM_KEYDOWN` messages | `NSEventTypeKeyDown` events | 006 |
| Gamepad | XInput | GameController framework (`GCController`) | 006 |
| Mouse | `GetCursorPos` (debug only) | `NSEvent mouseLocation`, mouse events (primary input for us) | 023 |
| Sound | DirectSound ring buffer | CoreAudio `AudioUnit` render callback (or `AudioQueue`) | 007–009 |
| High-res timer | `QueryPerformanceCounter` | `mach_absolute_time` | 010 |
| CPU cycle counter | `__rdtsc` | `mach_absolute_time` / `clock_gettime_nsec_np` (no rdtsc on ARM) | 010 |
| Big memory block | `VirtualAlloc` | `mmap` (or `vm_allocate`) | 014 |
| File I/O | `CreateFile` / `ReadFile` | POSIX `open` / `read` / `write` | 015 |
| Sleep / frame rate | `Sleep`, `timeBeginPeriod` | `mach_wait_until`, or vsync via `CVDisplayLink` / `CADisplayLink` | 018 |
| Load game code | `LoadLibrary` / `GetProcAddress` (.dll) | `dlopen` / `dlsym` (.dylib) | 021 |
| File changed? | `GetFileTime` | `stat` → `st_mtimespec` | 022 |
| Debugger | Visual Studio | lldb (see `debugging.md`) | 001 |
