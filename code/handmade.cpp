// Game layer. This file is yours.
// It must never include OS headers. It knows handmade.h (the contract with the platform)
// and compiler-provided headers like stdint.h, nothing else.

#include "handmade.h"
#include <stdint.h>

typedef uint8_t uint8;
typedef uint16_t uint16;
typedef uint32_t uint32;
typedef uint64_t uint64;

typedef int8_t int8;
typedef int16_t int16;
typedef int32_t int32;
typedef int64_t int64;

// Casey's "weird gradient" (HMH Day 004, https://guide.handmadehero.org/code/day004/).
// Fills every pixel with a color from its position: Blue from X, Green from Y, no Red.
// The platform calls it every frame with growing offsets, so the pattern scrolls.
// Storing into a uint8 keeps only the low 8 bits, so the colors repeat every 256 pixels
// and the offsets can grow forever (unsigned overflow wraps, which is well-defined).
// Buffer is passed by value: the small struct is copied, but its Memory pointer still
// points at the same pixels, so the writes land in the real buffer (HMH Day 005 discusses
// value vs pointer). See docs/concepts/back-buffer.md.
internal void
RenderWeirdGradient(game_offscreen_buffer Buffer, uint32 BlueOffset, uint32 GreenOffset)
{
    uint8 *Row = (uint8 *)Buffer.Memory;
    for(int Y = 0; Y < Buffer.Height; ++Y)
    {
        uint32 *Pixel = (uint32 *)Row;
        for(int X = 0; X < Buffer.Width; ++X)
        {
            /*
                         byte:     0  1  2  3
              Pixel in memory: 0x BB GG RR xx
                   in regiter: 0x xx RR GG BB 
            */
            uint8 Blue = (uint8)(X + BlueOffset);
            uint8 Green = (uint8)(Y + GreenOffset);
            *Pixel++ = ((Green << 8) | Blue);
        }
        Row += Buffer.Pitch;
    }
}
