local hl = hl

local main_ws = 1
local max_ws = 2
local mail_ws = 3
local secondary_ws = 4

-- helpers
local function focus_app(class)
   local current = hl.get_active_window()
   local cycle_within = current and current.class == class
   local candidates = hl.get_windows({ class = class })
   if #candidates == 0 then
      return
   end
   local target = nil
   if cycle_within then
      -- deterministic cycle
      for i, win in ipairs(candidates) do
         if win == current then
            target = candidates[(i % #candidates) + 1]
         end
      end
   else
      -- back to most recently focused
      table.sort(candidates, function(a, b) return a.focus_history_id < b.focus_history_id end)
      target = candidates[1]
   end
   hl.dispatch(hl.dsp.focus({ window = target }))
end

local function focus_app_fun(class)
   return function() focus_app(class) end
end

local function ungroup_pseudogroups()
   local ungroup_wins = {}
   for _, ws in ipairs(hl.get_workspaces()) do
      for _, group in ipairs(ws:get_groups()) do
         if group.size == 1 then
            table.insert(ungroup_wins, group.members[1])
         end
      end
   end
   for _, win in ipairs(ungroup_wins) do
      hl.dispatch(hl.dsp.group.toggle({ window = win }))
   end
end

local function toggle_max()
   local dst = max_ws
   if (tonumber(hl.get_active_window().workspace.name) == max_ws) then
      dst = main_ws
   end
   hl.dispatch(hl.dsp.window.move({ out_of_group = true }))
   hl.dispatch(hl.dsp.window.move({ workspace = dst }))
   ungroup_pseudogroups()
end

local opposite = {
   left = "right",
   right = "left",
   up = "down",
   down = "up",
}

local function stack(direction)
   if hl.get_active_window().group then
      print("efoobar")
      hl.dispatch(hl.dsp.window.move({ out_of_group = direction }))
      ungroup_pseudogroups()
      return
   end
   hl.dispatch(hl.dsp.focus({ direction = direction }))
   if not hl.get_active_window().group then
      hl.dispatch(hl.dsp.group.toggle())
   end
   hl.dispatch(hl.dsp.focus({ direction = opposite[direction] }))
   hl.dispatch(hl.dsp.window.move({ direction = direction, group_aware = true }))
   ungroup_pseudogroups()
end

hl.on("window.open", function(_)
   hl.dispatch(hl.dsp.window.move({ out_of_group = true }))
end)

hl.on("window.destroy", function(_)
   ungroup_pseudogroups()
end)

-- Monitors
-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
   output   = "DP-1",
   mode     = "preferred",
   position = "auto",
   scale    = 1.33,
})
hl.monitor({
   output   = "HDMI-A-1",
   mode     = "preferred",
   position = "auto",
   scale    = 1.33,
})
hl.monitor({
   output   = "",
   mode     = "preferred",
   position = "auto",
   scale    = "auto",
})

-- Set programs that you use
local terminal = "alacritty"
-- local menu = "rofi -show combi -modes combi -combi-modes \"window,drun\" -matching fuzzy -show-icons"
local menu = "noctalia msg panel-toggle launcher"
local lock = "noctalia msg session lock"

-- Autostart
-- See https://wiki.hypr.land/configuring/core/autostart/
hl.on("hyprland.start", function()
   hl.exec_cmd("noctalia")
end)

-- Env variables
-- See https://wiki.hypr.land/configuring/core/environment-variables/
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Look and feel
-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
   general = {
      gaps_in          = 4,
      gaps_out         = 8,
      border_size      = 2,
      col              = {
         active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
         inactive_border = "rgba(595959aa)",
      },
      -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
      resize_on_border = true,
      -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
      allow_tearing    = false,
      layout           = "dwindle",
   },

   decoration = {
      rounding         = 10,
      rounding_power   = 2,
      -- Change transparency of focused and unfocused windows
      active_opacity   = 1.0,
      inactive_opacity = 1.0,
      shadow           = {
         enabled      = true,
         range        = 4,
         render_power = 3,
         color        = 0xee1a1a1a,
      },
      blur             = {
         enabled  = true,
         size     = 3,
         passes   = 1,
         vibrancy = 0.1696,
      },
   },

   group = {
      groupbar = {
         enabled = false,
      },
      col      = {
         border_active   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
         border_inactive = "rgba(595959aa)",
      },
   },

   dwindle = {
      preserve_split = true,
      force_split = 2,
   },

   animations = {
      enabled = false,
   },

   debug = {
      disable_logs = false
   }
})

-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/
hl.workspace_rule({ workspace = max_ws, layout = "monocle" })

-- Input
-- TODO for alpha, we need nodeadkeys as variant here
hl.config({
   input = {
      kb_layout    = "de",
      kb_variant   = "neo",
      kb_model     = "",
      kb_options   = "",
      kb_rules     = "",
      follow_mouse = 0,
      sensitivity  = 0, -- -1.0 - 1.0, 0 means no modification.
      touchpad     = {
         natural_scroll = false,
      },
   },
})

hl.gesture({
   fingers = 3,
   direction = "horizontal",
   action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/configuring/core/devices/ for more
hl.device({
   name        = "epic-mouse-v1",
   sensitivity = -0.5,
})

-- Keybindings
local mainMod = "SUPER" -- Sets "Windows" key as main modifier

hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + CTRL + ALT + Q",
   hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + L", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + H", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + PERIOD", hl.dsp.exec_cmd(lock))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Move windows with mainMod + shift + arrow keys
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left", group_aware = true }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right", group_aware = true }))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up", group_aware = true }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down", group_aware = true }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
   local key = i % 10 -- 10 maps to key 0
   hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
   hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Some custom workspace management
hl.bind(mainMod .. " + M", toggle_max)
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + S", function() stack("left") end)
hl.bind(mainMod .. " + O", function() stack("right") end)
hl.bind(mainMod .. " + SHIFT + K", function() stack("up") end)
hl.bind(mainMod .. " + SHIFT + J", function() stack("down") end)

-- Basic "ALT-TAB" between the two most recent windows
hl.bind(mainMod .. " + TAB", function()
   local last = hl.get_last_window()
   if last then
      hl.dispatch(hl.dsp.focus({ window = last }))
   end
end)

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
   { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
   { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- App switching
hl.bind(mainMod .. " + T", focus_app_fun("Alacritty"))
hl.bind(mainMod .. " + N", focus_app_fun("org.qutebrowser.qutebrowser"))
hl.bind(mainMod .. " + R", focus_app_fun("org.pwmt.zathura"))

-- Windows and workspaces
-- See https://wiki.hypr.land/configuring/core/rules/

hl.window_rule({
   -- Fix some dragging issues with XWayland
   name     = "fix-xwayland-drags",
   match    = {
      class      = "^$",
      title      = "^$",
      xwayland   = true,
      float      = true,
      fullscreen = false,
      pin        = false,
   },
   no_focus = true,
})
