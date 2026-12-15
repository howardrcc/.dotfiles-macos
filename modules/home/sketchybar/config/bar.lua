local colors = require("colors")

-- Equivalent to the --bar domain
sbar.bar({
  topmost = "on",
  hidden = false,
  -- Reserve the topmost point for the macOS reveal gesture.
  y_offset = 1,
  height = 39,
  color = colors.bar.bg,
  blur_radius = 20,
  sticky = true,
  font_smoothing = true,
  padding_right = 2,
  padding_left = 2,
})

-- Yield the shared row to macOS when the pointer touches the top edge.
sbar.exec([[killall sbar_menu_edge 2>/dev/null
exec "$CONFIG_DIR/helpers/event_providers/menu_edge/bin/sbar_menu_edge"]])
