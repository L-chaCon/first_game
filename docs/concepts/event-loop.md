# The event loop

**What:** the OS doesn't call your game whenever it wants. It puts things that happened
(mouse moved, key pressed, window closed) into a queue. Your program pulls them out in a loop.

**Two ways to pull:**
- *Wait* (block) until an event arrives: `GetMessage` on Windows, `nextEventMatchingMask:`
  with `untilDate:[NSDate distantFuture]` on macOS. Fine for a normal app, which only redraws
  when something changes.
- *Poll*: take whatever is in the queue right now, then go draw a frame anyway:
  `PeekMessage` on Windows, `untilDate:nil` on macOS. Games do this because they draw every
  frame (HMH Day 004).

**Owning the loop:** Cocoa normally wants you to call `[NSApp run]` and it calls *you*. HMH
does the opposite: our `main` owns the loop, and the OS is just a source of events. That
keeps the frame structure the same on every platform.

**Code:** `code/macos_handmade.mm`, the `while(GlobalRunning)` loop.
**HMH:** Day 002 (https://guide.handmadehero.org/code/day002/), Day 004 (switch to polling).
