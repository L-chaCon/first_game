// Game layer. This file is yours.
// It must never include OS headers. It knows handmade.h (the contract with the platform)
// and compiler-provided headers like stdint.h, nothing else.

#include "handmade.h"

// Casey's "weird gradient" (HMH Day 004, https://guide.handmadehero.org/code/day004/).
// Fills every pixel with a color from its position: Blue from X, Green from Y, no Red.
// GameUpdateAndRender calls it every frame; growing offsets would scroll the pattern.
// Storing into a uint8 keeps only the low 8 bits, so the colors repeat every 256 pixels
// and the offsets can grow forever (unsigned overflow wraps, which is well-defined).
// Buffer is passed by pointer (HMH Day 005 discusses value vs pointer; from Day 011 on
// the game always gets a pointer). See docs/concepts/back-buffer.md.
internal void
RenderWeirdGradient(game_offscreen_buffer *Buffer, uint32 BlueOffset, uint32 GreenOffset)
{
    uint8 *Row = (uint8 *)Buffer->Memory;
    for(int Y = 0; Y < Buffer->Height; ++Y)
    {
        uint32 *Pixel = (uint32 *)Row;
        for(int X = 0; X < Buffer->Width; ++X)
        {
            /*
                         byte:     0  1  2  3
              Pixel in memory: 0x BB GG RR xx
                  in register: 0x xx RR GG BB
            */
            uint8 Blue = (uint8)(X + BlueOffset);
            uint8 Green = (uint8)(Y + GreenOffset);
            *Pixel++ = ((Green << 8) | Blue);
        }
        Row += Buffer->Pitch;
    }
}

internal void
GameUpdateAndRender(game_offscreen_buffer *Buffer)
{
    local_persist uint32 BlueOffset = 0;
    local_persist uint32 GreenOffset = 0;
    RenderWeirdGradient(Buffer, BlueOffset, GreenOffset);
}
