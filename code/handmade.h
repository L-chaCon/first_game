#if !defined(HANDMADE_H)

// Game layer header. Shared by every platform. No OS headers allowed here
// (stdint.h is fine: it comes with the compiler, not the OS).

#include <stdint.h>

// The three meanings of "static", given readable names (HMH Day 002).
#define internal static        // function visible only in this file
#define local_persist static   // local variable that keeps its value between calls
#define global_variable static // global visible only in this file

typedef int8_t int8;
typedef int16_t int16;
typedef int32_t int32;
typedef int64_t int64;
typedef uint8_t uint8;
typedef uint16_t uint16;
typedef uint32_t uint32;
typedef uint64_t uint64;
typedef int32 bool32;
typedef float real32;
typedef double real64;

#if HANDMADE_SLOW
// Stops in the debugger on the failing line (SIGTRAP). Without a debugger, the program crashes.
#define Assert(Expression)     \
    if(!(Expression))          \
    {                          \
        __builtin_debugtrap(); \
    }
#else
#define Assert(Expression)
#endif

// The image the game draws into. The platform layer owns the memory and shows it on screen.
// HMH Day 003 creates the bitmap; Day 005 bundles its loose globals into one struct like
// this (win32_offscreen_buffer) so it can be passed around as a unit.
// https://guide.handmadehero.org/code/day005/
//
// Memory layout: Height rows, one after another. Each row is Pitch bytes long.
// Each pixel is 4 bytes, a uint32 that reads as 0xXXRRGGBB
// (in memory, byte by byte: Blue, Green, Red, unused).
struct game_offscreen_buffer
{
    void *Memory;
    int32 Width;  // pixels per row
    int32 Height; // number of rows
    int32 Pitch;  // bytes from the start of one row to the start of the next
};

internal void GameUpdateAndRender(game_offscreen_buffer *Buffer);

#define HANDMADE_H
#endif
