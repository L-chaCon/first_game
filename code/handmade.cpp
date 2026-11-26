// Game layer. This file is yours.
// It must never include OS headers; it only knows what's in handmade.h.

#include "handmade.h"

// ============================================================================
// YOUR TURN — HMH Day 004, "Animating the Back Buffer"
// https://guide.handmadehero.org/code/day004/
//
// Fill every pixel of Buffer with a color that depends on its position, shifted by
// BlueOffset and GreenOffset. The platform layer calls this every frame with growing
// offsets, so the pattern scrolls.
//
// Casey's "weird gradient": for the pixel at (X, Y),
//     Blue  = low 8 bits of (X + BlueOffset)
//     Green = low 8 bits of (Y + GreenOffset)
//     Red   = 0
// A uint8 keeps only the low 8 bits by itself: uint8 Blue = (uint8)(X + BlueOffset);
//
// Hints (try without them first, read docs/concepts/back-buffer.md if stuck):
// - Buffer->Memory is a void *. You can't do arithmetic on void *, cast it first.
// - Walk the rows with a uint8 *Row pointer, moving it by Buffer->Pitch bytes per row.
// - Inside a row, use a uint32 *Pixel pointer and move it by one pixel at a time.
// - Build the pixel value with shifts and |:  (Green << 8) | Blue
// ============================================================================
internal void
RenderWeirdGradient(game_offscreen_buffer *Buffer, int32 BlueOffset, int32 GreenOffset)
{
    // TODO(you): write the loops here.
}
