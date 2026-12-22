# AeroSpace: windows jump after a resolution change

## Summary

Mirroring the MacBook to a 1080p TV made tiled windows jump up and down for as long as mirroring lasted. After the switch, AeroSpace knows the new display's name but still tiles for the old display's size. macOS pushes the windows back on screen, AeroSpace moves them again, and the two keep fighting.

SketchyBar is not the cause: its bar resized correctly every time.

**Workaround in this repo:** `sketchybar/config/items/aerospace_display.lua` waits 2 seconds after the screen layout changes, then runs `helpers/restart_aerospace.sh`. That restarts AeroSpace and moves windows back to their workspaces. Custom tile sizes reset, and nested splits may be flattened.

**Remove it when** AeroSpace or macOS fixes this. To check: disable the `require("items.aerospace_display")` line in `items/init.lua`, rebuild, mirror to a display with another resolution, and see whether windows stay still.

**Status (2026-12-22):** tested with a virtual 1920x1080 display, not yet on the real TV. The bug report below has not been posted.

## Draft bug report

Post in <https://github.com/nikitabobko/AeroSpace/discussions/categories/potential-bugs> (bugs go in Discussions, not Issues).

**Title:** Windows jump continuously after mirroring to a display with a different resolution (stale screen size)

### Description

When the built-in display is mirrored to a display with a different resolution, AeroSpace keeps tiling for the previous screen size. The resulting frames don't fit the new screen, so windows keep jumping between two positions until mirroring stops.

`aerospace list-monitors` does show the new monitor name, and the per-monitor gap for the new monitor is applied. Only the size is out of date.

### Environment

- AeroSpace 0.22.2-Beta (`fe2dc612`), also seen on 0.22.1-Beta (`381b3e2b`)
- macOS 27.3, Apple M3 MacBook Pro with notch
- Menu bar set to auto-hide
- Built-in display: 1800x1169, `visibleFrame` height 1131 (38pt notch inset)
- Mirror target: 1920x1080, no notch

Relevant config:

```toml
[gaps]
outer.top = [{ monitor."^built-in retina display$" = 1 }, 40]
outer.left = 1
outer.right = 1
outer.bottom = 1
inner.horizontal = 1
inner.vertical = 1
```

### Steps to reproduce

1. Start AeroSpace on the built-in display with two windows tiled side by side.
2. Mirror the built-in display to a 1920x1080 display, with the 1920x1080 display as the primary.
3. Watch the tiled windows.

I first saw the flicker with a real TV. The measurements below come from a virtual 1920x1080 display (`CGVirtualDisplay`), mirrored with `CGConfigureDisplayMirrorOfDisplay` and `kCGConfigureForSession`.

### Expected

Windows are tiled for 1920x1080 and stay still.

### Actual

Frames of the right-hand window, sampled about every 50 ms with `CGWindowListCopyWindowInfo`:

| State | x, y | Size |
|---|---|---|
| Before mirroring | 900, 39 | 899x1128 |
| Mirrored, alternating | 900, 0 and 900, 78 | 899x1080 |
| Mirrored, after restarting AeroSpace | 960, 40 | 958x1038 |

- The width still matches an 1800pt screen.
- y = 78 matches the old 38pt notch inset plus the new monitor's 40pt gap.
- After mirroring stops, the reverse can happen: AeroSpace tiles for 1920x1080 on the 1800x1169 screen, so windows run off the screen.

### What does and doesn't clear it

- `aerospace reload-config`: no effect.
- Restarting AeroSpace: fixes it until the next resolution change.
- Turning mirroring off and on again: fixed it in the one test I ran.

### Possible cause

`MonitorInfo.swift` reads `NSScreen.screens` on every access, so AeroSpace itself doesn't seem to cache the size. A new process started while mirrored reports the correct `NSScreen` frame (1920x1080). This suggests that `NSScreen` returns a stale `frame` and `visibleFrame` in processes that were already running, which would be a macOS bug. I haven't confirmed that inside AeroSpace.

If so, comparing `NSScreen.frame` with `CGDisplayBounds` for the same display might detect it.
