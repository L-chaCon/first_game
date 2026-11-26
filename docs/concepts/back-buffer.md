# The back buffer

**What:** a block of memory that *is* the image. The game writes colors into it; once per
frame the platform layer hands it to the OS to show in the window. "Back" because the game
draws into it out of sight, then the whole finished frame is shown at once (no half-drawn
frames on screen).

**HMH:** Day 003 (allocate it), Day 004 (animate it), Day 005 (fixed size, stretched to the window).
https://guide.handmadehero.org/code/day004/

## Memory layout
```
Buffer->Memory
  |
  v
  row 0:  [px][px][px] ... [px]   <- Width pixels, Pitch bytes total
  row 1:  [px][px][px] ... [px]
  ...
  row Height-1
```
- One pixel = 4 bytes = one `uint32`.
- As a `uint32` the pixel reads `0xXXRRGGBB`: blue is the lowest byte, then green, then red,
  then an unused byte. (In memory, byte by byte, that's B, G, R, X, because the CPU is
  little-endian: the lowest byte of a number is stored first.)
- **Pitch** = bytes from the start of one row to the start of the next. Here it's
  `Width * 4`, but it doesn't have to be (some systems pad rows), so always move rows by Pitch.

## Pointers, briefly
- `void *` means "an address, type unknown". You can't do arithmetic on it.
- `uint8 *`: adding 1 moves 1 byte. Good for stepping rows by Pitch *bytes*.
- `uint32 *`: adding 1 moves 4 bytes (one pixel). Good for stepping across a row.
- `*Pixel++ = Color;` writes Color at the address, then moves to the next pixel.

## Building a color
```c
uint8 Red = 255, Green = 128, Blue = 0;
uint32 Color = (Red << 16) | (Green << 8) | Blue;   // 0x00FF8000, orange
```
`<<` shifts bits left (each 8 = one byte), `|` combines them.

## How macOS shows it (platform side, already written)
`MacDisplayBufferInWindow` in `code/macos_handmade.mm`: copy the pixels into a `CGImage`
and set it as the window layer's contents. The layer scales it to the window with
nearest-neighbour filtering (sharp pixels) and keeps the aspect ratio. Casey's equivalent is
`StretchDIBits`.
