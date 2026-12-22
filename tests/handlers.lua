-- Appended only to the temporary test copy. Simulate inputs that headless mode
-- cannot generate, using Factorio's actual players, settings and GUI elements.
local mod_gui = require("__core__/lualib/mod-gui")
local join = assert(script.get_event_handler(defines.events.on_player_joined_game))
local click = assert(script.get_event_handler(defines.events.on_gui_click))
local shortcut = assert(script.get_event_handler("welcomemotdbox"))

script.on_event(defines.events.on_tick, function(event)
  if event.tick ~= 3 then return end
  local player = assert(game.get_player(1))
  local input = {player_index = player.index}
  local screen = player.gui.screen
  local root = assert(screen.welcomemotdbox)
  local flow = mod_gui.get_button_flow(player)
  flow.welcomemotdbox_overhead.sprite = "virtual-signal/logo"
  root.titlebar.welcomemotdbox_close.destroy()
  events.initialize()
  assert(root.titlebar.welcomemotdbox_close and flow.welcomemotdbox_overhead.sprite == "welcomemotdbox-icon")
  flow.welcomemotdbox_overhead.destroy()
  join(input)
  assert(screen.welcomemotdbox == root and flow.welcomemotdbox_overhead)
  click{player_index = player.index, element = screen.welcomemotdbox_close}
  assert(root.valid, "A foreign button closed the MOTD")
  local close = root.titlebar.welcomemotdbox_close
  click{player_index = player.index, element = close}
  assert(not root.valid)
  click{player_index = player.index, element = close}
  click{player_index = player.index, element = flow.welcomemotdbox_overhead}
  assert(screen.welcomemotdbox)
  shortcut(input)
  assert(not screen.welcomemotdbox)

  player.mod_settings["welcomemotdbox-show-motd"] = {value = false}
  settings.global["welcomemotdbox-force-user-motd"] = {value = false}
  join(input)
  assert(not screen.welcomemotdbox)
  settings.global["welcomemotdbox-force-user-motd"] = {value = true}
  join(input)
  root = assert(screen.welcomemotdbox)
  settings.global["welcomemotdbox-motd-heading-1"] = {value = ""}
  settings.global["welcomemotdbox-motd-heading-2"] = {value = ""}
  settings.global["welcomemotdbox-show-big-logo"] = {value = true}
  settings.global["welcomemotdbox-show-greeting-string"] = {value = false}
  settings.global["welcomemotdbox-window-width"] = {value = 240}
  settings.global["welcomemotdbox-window-height"] = {value = 240}
  settings.global["welcomemotdbox-motd-content"] = {value = "Hello\\n\\t[item=iron-plate]"}
  assert(root.valid and root.style.minimal_width == 264 and root.style.minimal_height == 240)
  local container = root["main-flow"]["content-container"]
  assert(not container["content-subheader"])
  local children = container["content-pane"].children
  assert(#children == 2 and children[1].children[1].sprite == "welcomemotdbox-logo")
  assert(children[2].caption == "Hello\n   [item=iron-plate]")
  settings.global["welcomemotdbox-window-width"] = {value = 99999}
  settings.global["welcomemotdbox-window-height"] = {value = 99999}
  assert(root.style.minimal_width <= player.display_resolution.width / player.display_scale)
  assert(root.style.minimal_height <= player.display_resolution.height / player.display_scale)
  settings.global["welcomemotdbox-force-user-motd"] = {value = false}
  join(input)
  assert(not root.valid)
  player.mod_settings["welcomemotdbox-show-motd"] = {value = true}
  join(input)
  assert(screen.welcomemotdbox)
  log("MOTD handlers passed")
  script.finish_test(true)
end)
