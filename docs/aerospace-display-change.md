# AeroSpace: windows jump after a resolution change

## Summary

Mirroring the MacBook to a 1080p TV made tiled windows jump up and down for as long as mirroring lasted. After the switch, AeroSpace knows the new display's name but still tiles for the old display's size. macOS pushes the windows back on screen, AeroSpace moves them again, and the two keep fighting.

SketchyBar is not the cause: its bar resized correctly every time.

**Workaround in this repo:** `sketchybar/config/items/aerospace_display.lua` waits 2 seconds after the screen layout changes, then runs `helpers/restart_aerospace.sh`. That restarts AeroSpace and moves windows back to their workspaces. Custom tile sizes reset, and nested splits may be flattened.

**Remove it when** an AeroSpace release fixes this. To check: disable the `require("items.aerospace_display")` line in `items/init.lua`, rebuild, mirror to a display with another resolution, and see whether windows stay still.

**Status (2026-12-22):** tested with a virtual 1920x1080 display, not yet on the real TV. The comment below has not been posted.

## Root cause

This is an AeroSpace bug, already reported upstream. AeroSpace 0.22 keeps a copy of each monitor's info (`Monitor._info`) and tiles from that copy. `gcMonitors()` only refreshes it when the **number** of monitors changes, or when a monitor's top-left corner isn't found.

Mirroring swaps one display at (0,0) for another at (0,0). The count is still 1 and the corner is the same, so the old size stays. `list-monitors` and the per-monitor gap lookup read the live screens, which is why those showed the new display.

- [#2469](https://github.com/nikitabobko/AeroSpace/discussions/2469): same bug when swapping the only monitor (closest match)
- [#2404](https://github.com/nikitabobko/AeroSpace/discussions/2404), [#2452](https://github.com/nikitabobko/AeroSpace/discussions/2452): same stale copy, other triggers. #2452 reports it as a regression since 0.22; 0.21.3-Beta was fine
- Proposed fixes: [#2470](https://github.com/nikitabobko/AeroSpace/pull/2470), [#2405](https://github.com/nikitabobko/AeroSpace/pull/2405)

## Draft comment for #2469

A new report would be a duplicate, so this is written as a comment.

> Another trigger for the same bug, still present in 0.22.2-Beta (`fe2dc612`): mirroring the built-in display to a display with a different resolution.
>
> Setup: macOS 27.3, M3 MacBook Pro with notch, menu bar set to auto-hide. Built-in display 1800x1169, mirrored to a 1920x1080 display that is the primary. `outer.top` is 1 for the built-in display and 40 for others.
>
> Here the windows don't just keep the wrong size, they jump continuously. The old frame is too tall for the new screen, so macOS moves the window up and AeroSpace moves it back down, until mirroring stops.
>
> Right-hand window of two tiles, sampled about every 50 ms with `CGWindowListCopyWindowInfo`:
>
> | State | x, y | Size |
> |---|---|---|
> | Before mirroring | 900, 39 | 899x1128 |
> | Mirrored, alternating | 900, 0 and 900, 78 | 899x1080 |
> | Mirrored, after restarting AeroSpace | 960, 40 | 958x1038 |
>
> y = 78 is the old 38pt notch inset plus the new monitor's 40pt gap, so the gap is resolved for the new monitor while the rect is still the old one.
>
> `reload-config` doesn't help. Restarting AeroSpace does, until the next change.
>
> I first saw this with a real TV. These measurements are from a virtual display (`CGVirtualDisplay`) mirrored with `CGConfigureDisplayMirrorOfDisplay`.
