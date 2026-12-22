-- Runs in the scenario's own Lua state against the unmodified release ZIP.
local mod_gui = require("__core__/lualib/mod-gui")

script.on_event(defines.events.on_tick, function(event)
  if event.tick ~= 2 then return end
  local player = assert(game.get_player(1))
  local space_age = script.active_mods["space-age"] ~= nil
  assert(space_age == (script.test_arg == "space-age"))
  assert((script.active_mods.quality ~= nil) == space_age)
  local root = assert(player.gui.screen.welcomemotdbox, "MOTD missing on join")
  assert(root.get_mod() == "welcomemotdbox" and player.opened == root)
  assert(root.style.minimal_width == 964 and root.style.minimal_height == 480)
  local button = assert(mod_gui.get_button_flow(player).welcomemotdbox_overhead)
  assert(button.sprite == "welcomemotdbox-icon")
  local content = root["main-flow"]["content-container"]
  assert(content["content-subheader"]["content-path"].caption == "Heading 1")
  local labels = content["content-pane"].children
  assert(labels[1].caption[1] == "motd.title" and labels[1].caption[2] == player.name)
  assert(labels[2].caption == "Place your MOTD here..." and not labels[2].style.single_line)

  local page = player.gui.screen.add{type = "frame"}
  local data = {player_index = player.index, element = page, page_name = "welcomemotdbox"}
  assert(next(remote.call("welcomemotdbox", "informatron_menu", data)) == nil)
  remote.call("welcomemotdbox", "informatron_page_content", data)
  remote.call("welcomemotdbox", "informatron_page_content", data)
  assert(#page.children == 1 and page["motd-text"].caption[1] == "welcomemotdbox.page_datapad_text_1")

  -- Exercise the real on_gui_closed event across two script owners.
  player.opened = page
  assert(not root.valid and player.opened == page)
  player.opened = nil
  assert(page.valid)
  log("MOTD scenario passed")
  script.finish_test(true)
end)
