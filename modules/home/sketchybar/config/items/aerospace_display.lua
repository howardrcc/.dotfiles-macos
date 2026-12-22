-- After a resolution change (e.g. mirroring to a TV) AeroSpace 0.22.x keeps
-- tiling for the previous screen size. macOS pushes the windows back on screen,
-- AeroSpace moves them again, and they jump around for as long as it lasts.
-- Reloading its config does not help; a restart does.
local item = sbar.add("item", "aerospace_display", { drawing = false, updates = true })

local settle_delay = 2 -- macOS switches modes several times while connecting
local known = nil
local generation = 0
local restarting = false

-- display_change also fires when focus moves between displays, so compare the
-- actual frames.
local function with_layout(callback)
  sbar.exec("sketchybar --query displays", function(displays)
    if type(displays) ~= "table" then return end
    local frames = {}
    for _, display in ipairs(displays) do
      local f = display.frame
      frames[#frames + 1] = string.format("%s:%d,%d,%dx%d", display.UUID, f.x, f.y, f.w, f.h)
    end
    -- No active display, e.g. lid closed.
    if #frames == 0 then return end
    table.sort(frames)
    callback(table.concat(frames, " "))
  end)
end

local function check()
  generation = generation + 1
  local scheduled = generation
  sbar.delay(settle_delay, function()
    if scheduled ~= generation then return end
    if restarting then return check() end
    with_layout(function(layout)
      if known and layout ~= known then
        io.write(os.date("%Y-%m-%d %H:%M:%S"), " [aerospace_display] restart: ", layout, "\n")
        io.flush()
        restarting = true
        sbar.exec([["$CONFIG_DIR/helpers/restart_aerospace.sh"]], function()
          restarting = false
        end)
      end
      known = layout
    end)
  end)
end

with_layout(function(layout) known = known or layout end)
item:subscribe("display_change", check)
