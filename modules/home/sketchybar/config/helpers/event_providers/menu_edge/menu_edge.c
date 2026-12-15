#include <CoreGraphics/CoreGraphics.h>
#include <unistd.h>
#include "../sketchybar.h"

// Keep the native menu in front while the pointer moves along the row.
static bool native_menu(bool active, CGFloat y) {
  return y >= 0 && y < (active ? 40 : 2);
}

int main(void) {
  // Like the CPU and network providers, outlive the Lua command timeout.
  alarm(0);
  bool active = false;
  pid_t parent = getppid();
  while (getppid() == parent) {
    usleep(80000);
    CGEventRef event = CGEventCreate(NULL);
    if (!event) continue;
    CGPoint point = CGEventGetLocation(event);
    CFRelease(event);
    CGDirectDisplayID display;
    uint32_t count = 0;
    if (CGGetDisplaysWithPoint(point, 1, &display, &count) || !count) continue;
    CGFloat y = point.y - CGDisplayBounds(display).origin.y;
    bool next = native_menu(active, y);
    if (next != active) {
      // Changing window levels rebuilds the bar and can leave it above macOS.
      sketchybar(next ? "--bar hidden=on" : "--bar hidden=off");
      active = next;
    }
  }
  if (active) sketchybar("--bar hidden=off");
  return 0;
}
