// Linux platform layer, using X11 (the Xlib library).
// On Wayland desktops like Omarchy/Hyprland it runs through XWayland, the X11 compatibility
// layer, which is on by default. Same job as code/macos_handmade.mm: open a window, own the
// loop, poll events, call the game, show the back buffer, time the frame.
// HMH Days 002-010. See docs/win32-translation.md for what replaces each Win32 call.

// OS headers FIRST. Our `#define internal static` (in handmade.h) must not leak into them.
#include <X11/Xlib.h>
#include <X11/XKBlib.h>
#include <X11/Xutil.h>
#include <X11/keysym.h>
#include <stdio.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>
#if defined(__x86_64__)
#include <x86intrin.h> // __rdtsc
#endif

// Unity build: the game layer is compiled as part of this same file.
#include "handmade.cpp"

struct linux_window
{
    Display *XDisplay; // connection to the X server (XWayland)
    Window XWindow;
    GC XGC;        // "graphics context": drawing settings X11 wants for every draw call
    XImage *Image; // describes GlobalBackbuffer's memory to X11, so XPutImage can send it
    Atom WMDeleteWindow;
    int32 Width; // current window size, updated on resize
    int32 Height;
};

global_variable bool GlobalRunning;
global_variable game_offscreen_buffer GlobalBackbuffer;

// TEMPORARY (same as the Mac layer): owner's Day 006 experiment, arrows move the gradient.
// Replaced by game_input in HMH Day 013.
global_variable uint32 XOffset;
global_variable uint32 YOffset;

// --- Back buffer (HMH Days 003-005) ----------------------------------------------

// Same as MacAllocateBackbuffer: ask the OS for memory directly (mmap = VirtualAlloc).
internal void
LinuxAllocateBackbuffer(game_offscreen_buffer *Buffer, int32 Width, int32 Height)
{
    Buffer->Width = Width;
    Buffer->Height = Height;
    Buffer->BytesPerPixel = 4;
    Buffer->Pitch = Width * Buffer->BytesPerPixel;

    size_t MemorySize = (size_t)Buffer->Pitch * Buffer->Height;
    Buffer->Memory = mmap(0, MemorySize, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    Assert(Buffer->Memory != MAP_FAILED);
}

// Wrap the back buffer's memory in an XImage. No copy: X11 reads our pixels directly.
// A 24-bit "TrueColor" X11 pixel is a uint32 0x00RRGGBB, exactly game_offscreen_buffer's layout.
internal void
LinuxCreateImage(linux_window *LinuxWindow, game_offscreen_buffer *Buffer)
{
    int Screen = DefaultScreen(LinuxWindow->XDisplay);
    Visual *XVisual = DefaultVisual(LinuxWindow->XDisplay, Screen);
    Assert(DefaultDepth(LinuxWindow->XDisplay, Screen) == 24);
    Assert(XVisual->red_mask == 0xFF0000 && XVisual->green_mask == 0x00FF00 && XVisual->blue_mask == 0x0000FF);

    LinuxWindow->Image = XCreateImage(LinuxWindow->XDisplay, XVisual, 24, ZPixmap, 0, (char *)Buffer->Memory,
                                      Buffer->Width, Buffer->Height, 32, Buffer->Pitch);
    Assert(LinuxWindow->Image);
}

// Casey's Win32DisplayBufferInWindow / StretchDIBits.
// XPutImage can't scale, so for now the buffer is shown 1:1, centered, with black around it.
// If the window is smaller than the buffer (e.g. tiled by Hyprland), the edges are cut off.
// Scaling (integer, nearest-neighbour) comes with the pixel-art resolution step.
internal void
LinuxDisplayBufferInWindow(game_offscreen_buffer *Buffer, linux_window *LinuxWindow)
{
    int32 OffsetX = (LinuxWindow->Width - Buffer->Width) / 2;
    int32 OffsetY = (LinuxWindow->Height - Buffer->Height) / 2;

    // Paint the bars around the image black (only the bars, so the image never flickers).
    if(OffsetX > 0)
    {
        XFillRectangle(LinuxWindow->XDisplay, LinuxWindow->XWindow, LinuxWindow->XGC, 0, 0, OffsetX, LinuxWindow->Height);
        XFillRectangle(LinuxWindow->XDisplay, LinuxWindow->XWindow, LinuxWindow->XGC, OffsetX + Buffer->Width, 0,
                       LinuxWindow->Width - (OffsetX + Buffer->Width), LinuxWindow->Height);
    }
    if(OffsetY > 0)
    {
        XFillRectangle(LinuxWindow->XDisplay, LinuxWindow->XWindow, LinuxWindow->XGC, 0, 0, LinuxWindow->Width, OffsetY);
        XFillRectangle(LinuxWindow->XDisplay, LinuxWindow->XWindow, LinuxWindow->XGC, 0, OffsetY + Buffer->Height,
                       LinuxWindow->Width, LinuxWindow->Height - (OffsetY + Buffer->Height));
    }

    XPutImage(LinuxWindow->XDisplay, LinuxWindow->XWindow, LinuxWindow->XGC, LinuxWindow->Image,
              0, 0, OffsetX, OffsetY, Buffer->Width, Buffer->Height);

    // X11 batches requests; send them to the server now.
    XFlush(LinuxWindow->XDisplay);
}

// --- Events ----------------------------------------------------------------------
// Prints the same lines as the Mac layer, so both platforms can be compared side by side.

internal void
LinuxProcessEvent(XEvent *Event, linux_window *LinuxWindow)
{
    // X11 key codes are physical keys (layout-independent), 8..255.
    local_persist bool KeyIsDown[256];

    switch(Event->type)
    {
        // Close button / window manager asked us to close.
        case ClientMessage:
        {
            if((Atom)Event->xclient.data.l[0] == LinuxWindow->WMDeleteWindow)
            {
                GlobalRunning = false;
            }
        }
        break;

        // Window moved or resized.
        case ConfigureNotify:
        {
            LinuxWindow->Width = Event->xconfigure.width;
            LinuxWindow->Height = Event->xconfigure.height;
        }
        break;

        // X11's origin is already top-left, in window pixels: no Y flip (unlike Cocoa).
        case MotionNotify:
        {
            const char *Name = (Event->xmotion.state & Button1Mask) ? "drag" : "move";
            printf("mouse %-10s x=%7.1f y=%7.1f\n", Name, (real32)Event->xmotion.x, (real32)Event->xmotion.y);
        }
        break;

        case ButtonPress:
        case ButtonRelease:
        {
            bool32 IsDown = (Event->type == ButtonPress);
            const char *Name = 0;
            switch(Event->xbutton.button)
            {
                case Button1: Name = IsDown ? "left down" : "left up"; break;
                case Button3: Name = IsDown ? "right down" : "right up"; break;
                default:      break; // middle button, scroll wheel (buttons 4/5)
            }
            if(Name)
            {
                printf("mouse %-10s x=%7.1f y=%7.1f\n", Name, (real32)Event->xbutton.x, (real32)Event->xbutton.y);
            }
        }
        break;

        case KeyPress:
        case KeyRelease:
        {
            bool32 IsDown = (Event->type == KeyPress);
            uint32 KeyCode = Event->xkey.keycode;
            // Held keys send KeyPress again and again (auto-repeat). It's a repeat if the
            // key was already down.
            bool32 IsRepeat = IsDown && KeyIsDown[KeyCode];
            KeyIsDown[KeyCode] = IsDown;
            printf("key  %-4s code=%3u%s\n", IsDown ? "down" : "up", KeyCode, IsRepeat ? " (repeat)" : "");

            // KeySym = what the key means (XK_Escape, XK_Left...), independent of the numeric code.
            KeySym Sym = XLookupKeysym(&Event->xkey, 0);
            if(Sym == XK_Escape)
            {
                GlobalRunning = false;
            }

            // Owner's Day 006 arrow-key experiment, ported from the Mac layer (on press only).
            if(IsDown)
            {
                uint8 ScaleMove = 6;
                if(Sym == XK_Up)
                {
                    YOffset += ScaleMove;
                }
                if(Sym == XK_Down)
                {
                    YOffset -= ScaleMove;
                }
                if(Sym == XK_Left)
                {
                    XOffset -= ScaleMove;
                }
                if(Sym == XK_Right)
                {
                    XOffset += ScaleMove;
                }
            }
        }
        break;

        default: break;
    }
}

// --- Timing (HMH Day 010) ----------------------------------------------------------

// Linux's QueryPerformanceCounter: a monotonic clock in nanoseconds (RAW = not adjusted by NTP).
internal uint64
LinuxGetNanoseconds(void)
{
    struct timespec Time;
    clock_gettime(CLOCK_MONOTONIC_RAW, &Time);
    return (uint64)Time.tv_sec * 1000000000ull + (uint64)Time.tv_nsec;
}

int
main(int ArgCount, char **Args)
{
    linux_window LinuxWindow = {};
    LinuxWindow.Width = 1280;
    LinuxWindow.Height = 720;

    LinuxWindow.XDisplay = XOpenDisplay(0); // 0 = use the DISPLAY environment variable
    if(!LinuxWindow.XDisplay)
    {
        fprintf(stderr, "Can't connect to the X server. Is XWayland running? (DISPLAY=%s)\n",
                getenv("DISPLAY") ? getenv("DISPLAY") : "unset");
        return 1;
    }

    int Screen = DefaultScreen(LinuxWindow.XDisplay);
    LinuxWindow.XWindow = XCreateSimpleWindow(LinuxWindow.XDisplay, RootWindow(LinuxWindow.XDisplay, Screen),
                                              0, 0, LinuxWindow.Width, LinuxWindow.Height, 0,
                                              BlackPixel(LinuxWindow.XDisplay, Screen),  // border
                                              BlackPixel(LinuxWindow.XDisplay, Screen)); // background
    XStoreName(LinuxWindow.XDisplay, LinuxWindow.XWindow, "Handmade");

    // Which events we want to receive (X11 sends nothing you don't ask for).
    XSelectInput(LinuxWindow.XDisplay, LinuxWindow.XWindow,
                 KeyPressMask | KeyReleaseMask | ButtonPressMask | ButtonReleaseMask |
                     PointerMotionMask | StructureNotifyMask);

    // Ask the window manager to send us a message when the close button is pressed,
    // instead of killing the connection.
    LinuxWindow.WMDeleteWindow = XInternAtom(LinuxWindow.XDisplay, "WM_DELETE_WINDOW", False);
    XSetWMProtocols(LinuxWindow.XDisplay, LinuxWindow.XWindow, &LinuxWindow.WMDeleteWindow, 1);

    // By default, a held key sends fake release+press pairs. This makes it send only presses.
    XkbSetDetectableAutoRepeat(LinuxWindow.XDisplay, True, 0);

    LinuxWindow.XGC = XCreateGC(LinuxWindow.XDisplay, LinuxWindow.XWindow, 0, 0);
    XSetForeground(LinuxWindow.XDisplay, LinuxWindow.XGC, BlackPixel(LinuxWindow.XDisplay, Screen));

    XMapWindow(LinuxWindow.XDisplay, LinuxWindow.XWindow); // show it

    // Fixed-size back buffer, allocated once (Day 005).
    LinuxAllocateBackbuffer(&GlobalBackbuffer, 1280, 720);
    LinuxCreateImage(&LinuxWindow, &GlobalBackbuffer);

    // --- Game loop -------------------------------------------------------------------
    GlobalRunning = true;
    uint64 LastCounter = LinuxGetNanoseconds();
#if defined(__x86_64__)
    uint64 LastCycleCount = __rdtsc();
#endif
    while(GlobalRunning)
    {
        // Drain all pending events without waiting (polling, like PeekMessage).
        while(XPending(LinuxWindow.XDisplay))
        {
            XEvent Event;
            XNextEvent(LinuxWindow.XDisplay, &Event);
            LinuxProcessEvent(&Event, &LinuxWindow);
        }

        RenderWeirdGradient(&GlobalBackbuffer, XOffset, YOffset);
        LinuxDisplayBufferInWindow(&GlobalBackbuffer, &LinuxWindow);

        fflush(stdout);

        // TEMPORARY, same as the Mac layer: not a real frame cap. Replaced in HMH Day 018.
        usleep(8000);

        // Frame timing (HMH Day 010), same math as the owner's Mac version.
        uint64 EndCounter = LinuxGetNanoseconds();
        real64 MSPerFrame = (real64)(EndCounter - LastCounter) / 1000000.0;
        real64 FPS = 1000.0 / MSPerFrame;
#if defined(__x86_64__)
        // Casey's cycle counter. Modern CPUs tick the TSC at a fixed rate, not the real
        // (changing) clock speed, so treat it as "roughly how much CPU time", not exact cycles.
        uint64 EndCycleCount = __rdtsc();
        real64 MCPF = (real64)(EndCycleCount - LastCycleCount) / 1000000.0;
        printf("%.2fms/f, %.2ff/s, %.2fmc/f\n", MSPerFrame, FPS, MCPF);
        LastCycleCount = EndCycleCount;
#else
        printf("%.2fms/f, %.2ff/s\n", MSPerFrame, FPS);
#endif
        LastCounter = EndCounter;
    }

    printf("bye\n");
    // No cleanup: the OS frees the window, the connection and the memory when we exit (HMH).
    return 0;
}
