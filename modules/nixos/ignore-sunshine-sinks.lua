-- Never pick the virtual sinks that Sunshine creates as the default output.
--
-- Sunshine adds sink-sunshine-stereo, -surround51 and -surround71 for game
-- streaming. WirePlumber would otherwise fall back to them when the headset or
-- USB device drops out, because it prefers outputs from its default-node
-- history. This hook removes those sinks from the candidate list before any
-- default-node hook sees it, so they are never selected automatically.
-- Picking one by hand (Plasma applet, wpctl) still works.

local log = Log.open_topic ("s-ignore-sunshine-sinks")

local function is_sunshine_sink (props)
  local name = props ["node.name"]
  return name ~= nil and name:find ("^sink%-sunshine%-") ~= nil
end

SimpleEventHook {
  name = "ignore-sunshine-sinks/filter-candidates",
  -- run before the hooks that choose a default node from the candidate list
  before = {
    "default-nodes/find-stored-default-node",
    "default-nodes/find-selected-default-node",
    "default-nodes/find-best-default-node",
  },
  interests = {
    EventInterest {
      Constraint { "event.type", "=", "select-default-node" },
    },
  },
  execute = function (event)
    local available = event:get_data ("available-nodes")
    available = available and available:parse ()
    if not available then
      return
    end

    local kept = {}
    for _, props in ipairs (available) do
      if is_sunshine_sink (props) then
        log:debug ("not selecting " .. tostring (props ["node.name"]) .. " as default")
      else
        table.insert (kept, Json.Object (props))
      end
    end
    event:set_data ("available-nodes", Json.Array (kept))
  end
}:register ()
