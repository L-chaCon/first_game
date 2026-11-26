// macOS platform layer.
// Objective-C++ because Cocoa (windows, events) is an Objective-C API.
// Matches HMH Day 002 (Opening a Win32 Window): https://guide.handmadehero.org/code/day002/
// See docs/win32-to-macos.md for what replaces each Win32 call.

#import <Cocoa/Cocoa.h>
#include <stdint.h>
#include <stdio.h>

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

global_variable bool GlobalRunning;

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

int
main(int ArgCount, const char **Args)
{
    @autoreleasepool
    {
        // NSApp is the one global application object. Regular policy = Dock icon + menu bar.
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];

        HandmadeAppDelegate *Delegate = [[HandmadeAppDelegate alloc] init];
        [NSApp setDelegate:Delegate];
        MacCreateMainMenu();
        [NSApp finishLaunching];

        int32 WindowWidth = 960;
        int32 WindowHeight = 540;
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
        [Window makeKeyAndOrderFront:nil];
        [NSApp activateIgnoringOtherApps:YES];

        // --- Our own loop (HMH owns the loop; we don't call [NSApp run]) ----------
        // For now we *wait* for each event (like GetMessage in Day 002).
        // Once we draw every frame we'll switch to *polling* (like PeekMessage, Day 004).
        GlobalRunning = true;
        while(GlobalRunning)
        {
            @autoreleasepool
            {
                NSEvent *Event = [NSApp nextEventMatchingMask:NSEventMaskAny
                                                    untilDate:[NSDate distantFuture]
                                                       inMode:NSDefaultRunLoopMode
                                                      dequeue:YES];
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
                        // Units are "points", not pixels (on Retina, 1 point = 2 pixels).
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
                fflush(stdout);
            }
        }

        printf("bye\n");
    }
    return 0;
}
