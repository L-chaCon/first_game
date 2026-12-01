// macOS platform layer.
// Objective-C++ because Cocoa (windows, events) is an Objective-C API.
// HMH Days 002-005. Day pages: https://guide.handmadehero.org/code/dayNNN/
// See docs/win32-translation.md for what replaces each Win32 call.

// OS headers FIRST. Our `#define internal static` would break them: macOS headers
// use `internal` as a parameter name.
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
#include <time.h>

// Unity build: the game layer is compiled as part of this same file.
// Later (HMH Day 021) it becomes a separate .dylib we can hot reload.
#include "handmade.cpp"

global_variable bool GlobalRunning;
global_variable uint32 XOffset;
global_variable uint32 YOffset;

global_variable game_offscreen_buffer GlobalBackbuffer; // Day 005: one struct instead of loose globals

// --- Cocoa delegates ---------------------------------------------------------
// Cocoa reports some things (window closed, app asked to quit) by calling methods
// on a "delegate" object. That's the macOS version of Win32's WindowProc callback.

@interface HandmadeAppDelegate : NSObject <NSApplicationDelegate, NSWindowDelegate>
@end

@implementation HandmadeAppDelegate
// Red close button.
- (void)windowWillClose:(NSNotification *)Notification
{
    GlobalRunning = false;
}
// Cmd+Q or Quit menu. We don't let Cocoa kill the process; we stop our own loop instead.
- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)Sender
{
    GlobalRunning = false;
    return NSTerminateCancel;
}
@end

// A minimal menu bar so Cmd+Q works.
internal void
MacCreateMainMenu(void)
{
    NSMenu *MenuBar = [[NSMenu alloc] init];
    NSMenuItem *AppMenuItem = [[NSMenuItem alloc] init];
    [MenuBar addItem:AppMenuItem];

    NSMenu *AppMenu = [[NSMenu alloc] init];
    [AppMenu addItemWithTitle:@"Quit" action:@selector(terminate:) keyEquivalent:@"q"];
    [AppMenuItem setSubmenu:AppMenu];

    [NSApp setMainMenu:MenuBar];
}

// --- Back buffer (HMH Days 003-005) ----------------------------------------------

// Casey's Win32ResizeDIBSection (Day 003, made fixed-size in Day 005).
// Ask the OS for memory directly (mmap = macOS's VirtualAlloc). Comes back zeroed (black).
// Called once at startup with a fixed size, not on every window resize: the window
// stretches the image instead (Day 005). Pitch = bytes per row (Day 004).
internal void
MacAllocateBackbuffer(game_offscreen_buffer *Buffer, int32 Width, int32 Height)
{
    Buffer->Width = Width;
    Buffer->Height = Height;
    Buffer->BytesPerPixel = 4;
    Buffer->Pitch = Width * Buffer->BytesPerPixel;

    size_t MemorySize = (size_t)Buffer->Pitch * Buffer->Height;
    Buffer->Memory = mmap(0, MemorySize, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0);
    Assert(Buffer->Memory != MAP_FAILED);
}

// The view's layer shows an image. "Layer-hosting": we own the layer, AppKit won't draw over it.
// Replaces Casey's CS_HREDRAW|CS_VREDRAW + WM_PAINT repaint on resize (Day 005): the layer
// keeps showing the last frame, rescaled, while the window is resized.
internal void
MacSetupWindowLayer(NSWindow *Window)
{
    NSView *View = [Window contentView];
    CALayer *Layer = [CALayer layer];
    Layer.contentsGravity = kCAGravityResizeAspect; // keep aspect ratio, black bars if needed
    Layer.magnificationFilter = kCAFilterNearest;   // sharp pixels when scaled up (pixel art)
    Layer.backgroundColor = CGColorGetConstantColor(kCGColorBlack);
    [View setLayer:Layer];
    [View setWantsLayer:YES];
}

// Casey's Win32DisplayBufferInWindow (Day 005), i.e. StretchDIBits.
// No window-size query needed (his win32_window_dimension / GetClientRect): the layer scales
// the image to the window itself. Unlike Casey's version it keeps the aspect ratio.
internal void
MacDisplayBufferInWindow(game_offscreen_buffer *Buffer, NSWindow *Window)
{
    local_persist CGColorSpaceRef ColorSpace = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);

    // Copy the pixels, so we can start drawing the next frame while the OS is still
    // showing this one. ~3.7 MB per frame at 1280x720: fine for now.
    size_t MemorySize = (size_t)Buffer->Pitch * Buffer->Height;
    CFDataRef Data = CFDataCreate(0, (const UInt8 *)Buffer->Memory, MemorySize);
    CGDataProviderRef Provider = CGDataProviderCreateWithCFData(Data);

    // 32 bits per pixel, read as a little-endian uint32 0xXXRRGGBB, top byte ignored.
    // That's exactly the layout game_offscreen_buffer promises the game.
    CGBitmapInfo BitmapInfo = (CGBitmapInfo)kCGBitmapByteOrder32Little | (CGBitmapInfo)kCGImageAlphaNoneSkipFirst;
    CGImageRef Image = CGImageCreate(Buffer->Width, Buffer->Height, 8, 32, Buffer->Pitch,
                                     ColorSpace, BitmapInfo, Provider, 0, false,
                                     kCGRenderingIntentDefault);

    // Swap the image in. Disable the default cross-fade animation Core Animation would add.
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    [[Window contentView] layer].contents = (__bridge id)Image;
    [CATransaction commit];

    CGImageRelease(Image);
    CGDataProviderRelease(Provider);
    CFRelease(Data);
}

// --- Events ----------------------------------------------------------------------

internal void
MacProcessEvent(NSEvent *Event, NSWindow *Window)
{
    bool32 ForwardToCocoa = true;

    switch([Event type])
    {
        case NSEventTypeMouseMoved:
        case NSEventTypeLeftMouseDragged:
        case NSEventTypeLeftMouseDown:
        case NSEventTypeLeftMouseUp:
        case NSEventTypeRightMouseDown:
        case NSEventTypeRightMouseUp:
        {
            // Cocoa's origin is bottom-left. Games usually want top-left, so flip Y.
            // Units are window "points", not back-buffer pixels yet (that mapping comes with input, Day 006).
            NSPoint P = [Event locationInWindow];
            real32 ContentHeight = (real32)[[Window contentView] bounds].size.height;
            real32 MouseX = (real32)P.x;
            real32 MouseY = ContentHeight - (real32)P.y;

            const char *Name = "move";
            switch([Event type])
            {
                case NSEventTypeLeftMouseDown:    Name = "left down"; break;
                case NSEventTypeLeftMouseUp:      Name = "left up"; break;
                case NSEventTypeRightMouseDown:   Name = "right down"; break;
                case NSEventTypeRightMouseUp:     Name = "right up"; break;
                case NSEventTypeLeftMouseDragged: Name = "drag"; break;
                default:                          break;
            }
            printf("mouse %-10s x=%7.1f y=%7.1f\n", Name, MouseX, MouseY);
        }
        break;

        case NSEventTypeKeyDown:
        case NSEventTypeKeyUp:
        {
            bool32 IsDown = ([Event type] == NSEventTypeKeyDown);
            uint16 KeyCode = [Event keyCode]; // physical key, layout-independent
            bool32 IsRepeat = IsDown && [Event isARepeat];
            printf("key  %-4s code=%3u%s\n", IsDown ? "down" : "up", KeyCode,
                   IsRepeat ? " (repeat)" : "");

            if(KeyCode == 53) // Escape
            {
                GlobalRunning = false;
            }
            uint8 scaleMove = 6;
            if(KeyCode == 126) // up arrow
            {
                YOffset += scaleMove;
            }
            if(KeyCode == 125) // down arrow
            {
                YOffset -= scaleMove;
            }
            if(KeyCode == 123) // left arrow
            {
                XOffset -= scaleMove;
            }
            if(KeyCode == 124) // right arrow
            {
                XOffset += scaleMove;
            }

            // Only pass Cmd+key to Cocoa (so Cmd+Q hits the menu).
            // Plain keys would go nowhere and make the system "beep".
            if(!([Event modifierFlags] & NSEventModifierFlagCommand))
            {
                ForwardToCocoa = false;
            }
        }
        break;

        default: break;
    }

    if(ForwardToCocoa)
    {
        [NSApp sendEvent:Event];
    }
}

int
main(int ArgCount, const char **Args)
{
    @autoreleasepool
    {
        // NSApp is the one global application object. Regular policy = Dock icon + menu bar.
        [NSApplication sharedApplication];
        [NSWindow setAllowsAutomaticWindowTabbing:NO]; // no window tabs (also silences a [WindowTab] log)
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];

        HandmadeAppDelegate *Delegate = [[HandmadeAppDelegate alloc] init];
        [NSApp setDelegate:Delegate];
        MacCreateMainMenu();
        [NSApp finishLaunching];

        int32 WindowWidth = 1280;
        int32 WindowHeight = 720;
        NSRect ContentRect = NSMakeRect(0, 0, WindowWidth, WindowHeight);
        NSWindow *Window = [[NSWindow alloc]
            initWithContentRect:ContentRect
                      styleMask:(NSWindowStyleMaskTitled |
                                 NSWindowStyleMaskClosable |
                                 NSWindowStyleMaskMiniaturizable |
                                 NSWindowStyleMaskResizable)
                        backing:NSBackingStoreBuffered
                          defer:NO];
        Assert(Window);

        [Window setTitle:@"Handmade"];
        [Window setDelegate:Delegate];
        [Window setReleasedWhenClosed:NO]; // we own its lifetime, not Cocoa
        [Window setAcceptsMouseMovedEvents:YES];
        [Window center];
        MacSetupWindowLayer(Window);
        [Window makeKeyAndOrderFront:nil];
        [NSApp activateIgnoringOtherApps:YES];

        // Fixed-size back buffer, allocated once (Day 005). Same size as the window for now;
        // for pixel art it'll be much smaller and scaled up.
        MacAllocateBackbuffer(&GlobalBackbuffer, WindowWidth, WindowHeight);

        XOffset = 0;
        YOffset = 0;

        // --- Game loop (HMH Day 004) ----------------------------------------------------
        // Every frame: drain all pending events WITHOUT waiting (polling, like PeekMessage),
        // then draw, then show the frame.
        GlobalRunning = true;

        uint64 LastCounter = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
        while(GlobalRunning)
        {
            @autoreleasepool
            {
                NSEvent *Event;
                while((Event = [NSApp nextEventMatchingMask:NSEventMaskAny
                                                  untilDate:[NSDate distantPast] // don't wait
                                                     inMode:NSDefaultRunLoopMode
                                                    dequeue:YES]))
                {
                    MacProcessEvent(Event, Window);
                }

                RenderWeirdGradient(&GlobalBackbuffer, XOffset, YOffset);
                MacDisplayBufferInWindow(&GlobalBackbuffer, Window);

                fflush(stdout);

                // TEMPORARY: keeps the CPU from spinning at 100%. Not a real frame cap: the sleep
                // is added on top of the frame's work, and usleep oversleeps. Replaced by real
                // frame timing in HMH Day 018.
                usleep(8000);

                // This is the recommended time API by apple. Returs in nanoS
                uint64 EndCounter = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
                uint64 ElapsedNS = EndCounter - LastCounter;
                real64 MSPerFrame = (real64)ElapsedNS / 1000000.0; // nanoseconds → milliseconds
                real64 FPS = 1000.0 / MSPerFrame;                  // how many frames fit in 1000 ms
                printf("%.2fms/f, %.2ff/s\n", MSPerFrame, FPS);
                LastCounter = EndCounter;
            }
        }

        printf("bye\n");
    }
    return 0;
}
