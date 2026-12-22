-- This button has the same name as our close button but belongs to the scenario.
script.on_event(defines.events.on_player_created, function(event)
  local player = game.get_player(event.player_index)
  player.gui.screen.add{type = "button", name = "welcomemotdbox_close", caption = "Foreign button"}
end)
