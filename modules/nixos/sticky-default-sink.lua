-- Keep the default audio output where it is when another device connects.
--
-- WirePlumber remembers every output that was ever chosen as default and jumps
-- back to the most recently chosen one as soon as it reappears (e.g. a
-- Bluetooth headset that reconnects). This script makes the output that is
-- actually in use the "configured" default, so a device that connects later
-- never takes over. Picking an output by hand (Plasma applet, wpctl) still works.

local log = Log.open_topic ("s-sticky-default-sink")

-- Time after startup during which the remembered default may still be restored
-- (devices appear one by one while the session starts).
local GRACE_MS = 10000

local KEY_CURRENT = "default.audio.sink"                -- output in use right now
local KEY_CONFIGURED = "default.configured.audio.sink"  -- output the user chose

local armed = false  -- true once the startup grace period is over

-- Own view on the "default" metadata object, so the timer can use it too.
local metadata_om = ObjectManager {
  Interest {
    type = "metadata",
    Constraint { "metadata.name", "=", "default" },
  }
}
metadata_om:activate ()

-- Read the node name out of a metadata value like {"name": "alsa_output..."}.
local function node_name (value)
  if not value then
    return nil
  end
  local parsed = Json.Raw (value):parse ()
  return parsed and parsed.name
end

-- Make the output in use the configured default, if it is not already.
local function pin_current_sink ()
  local metadata = metadata_om:lookup ()
  if not metadata then
    return
  end

  local current = node_name (metadata:find (0, KEY_CURRENT))
  local configured = node_name (metadata:find (0, KEY_CONFIGURED))

  -- no output at all, or already pinned: nothing to do
  if not current or current == configured then
    return
  end

  -- Sunshine's streaming sinks are never pinned (see ignore-sunshine-sinks.lua)
  if current:find ("^sink%-sunshine%-") then
    return
  end

  log:info ("pinning default sink to " .. current)
  metadata:set (0, KEY_CONFIGURED, "Spa:String:JSON",
      Json.Object { ["name"] = current }:to_string ())
end

-- Re-pin whenever the output in use changes (e.g. the default device vanished).
SimpleEventHook {
  name = "sticky-default-sink/pin-on-change",
  interests = {
    EventInterest {
      Constraint { "event.type", "=", "metadata-changed" },
      Constraint { "metadata.name", "=", "default" },
      Constraint { "event.subject.key", "=", KEY_CURRENT },
    },
  },
  execute = function (event)
    if armed then
      pin_current_sink ()
    end
  end
}:register ()

-- After the grace period: pin whatever the session settled on and stay armed.
Core.timeout_add (GRACE_MS, function ()
  armed = true
  pin_current_sink ()
  return false  -- run once
end)
