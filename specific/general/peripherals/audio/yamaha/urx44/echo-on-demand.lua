-- Keep the microphone and speaker monitor disconnected until an application
-- connects to the matching echo-cancel source. Passive links alone also wake
-- these streams when the normal hardware output starts playing.
local lutils = require ("linking-utils")

SimpleEventHook {
  name = "urx44/echo-cancel-demand",
  after = "linking/get-filter-from-target",
  before = "linking/prepare-link",
  interests = {
    EventInterest { Constraint { "event.type", "=", "select-target" } },
  },
  execute = function (event)
    local source, _, _, props = lutils:unwrap_select_target_event (event)
    local name = props ["node.name"] or ""
    local channel, role = name:match ("^urx44_ec_([abc])_(%a+)$")
    if role ~= "capture" and role ~= "reference" then return end

    local nodes = source:call ("get-object-manager", "node")
    local links = source:call ("get-object-manager", "link")
    local output = nodes:lookup {
      Constraint { "node.name", "=", "urx44_ec_" .. channel .. "_source", type = "pw-global" },
    }
    if output and links:lookup {
      Constraint { "link.output.node", "=", output ["bound-id"], type = "pw-global" },
    } then return end

    -- The stock prepare-link hook removes any existing backend link when its
    -- target is cleared. node.linger keeps the streams available for next use.
    event:set_data ("target", nil)
  end,
}:register ()

local consumer_links = {}

SimpleEventHook {
  name = "urx44/echo-cancel-rescan",
  interests = {
    EventInterest { Constraint { "event.type", "c", "link-added", "link-removed" } },
  },
  execute = function (event)
    local source = event:get_source ()
    local link = event:get_subject ()
    local changed = consumer_links [link.id]
    consumer_links [link.id] = nil
    if event:get_properties () ["event.type"] == "link-added" then
      local nodes = source:call ("get-object-manager", "node")
      local output = nodes:lookup {
        Constraint { "bound-id", "=", tonumber (link.properties ["link.output.node"]), type = "gobject" },
      }
      local name = output and output.properties ["node.name"] or ""
      changed = name:match ("^urx44_ec_[abc]_source$") ~= nil
      if changed then consumer_links [link.id] = true end
    end
    if changed then source:call ("schedule-rescan", "linking") end
  end,
}:register ()
