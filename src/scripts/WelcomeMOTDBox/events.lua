local names = require("scripts.WelcomeMOTDBox.constants")
local window = require("scripts.WelcomeMOTDBox.ui.window")
local ensure_button = require("scripts.WelcomeMOTDBox.ui.overheadgui")

local events = {}

function events.initialize()
  for _, player in pairs(game.players) do
    ensure_button(player)
    window.refresh(player)
  end
end

---@param event EventData.on_player_created
function events.created(event)
  local player = game.get_player(event.player_index)
  if player then ensure_button(player) end
end

---@param event EventData.on_player_joined_game
function events.joined(event)
  local player = game.get_player(event.player_index)
  if not player then return end

  ensure_button(player)
  if settings.global["welcomemotdbox-force-user-motd"].value or player.mod_settings["welcomemotdbox-show-motd"].value then
    window.open(player)
  else
    window.close(player)
  end
end

---@param event EventData.CustomInputEvent
function events.shortcut(event)
  local player = game.get_player(event.player_index)
  if player then window.toggle(player) end
end

---@param event EventData.on_gui_click
function events.clicked(event)
  local element = event.element
  if not element.valid or (element.name ~= names.button and element.name ~= names.close) then return end
  if element.get_mod() ~= script.mod_name then return end

  local player = game.get_player(event.player_index)
  if not player then return end
  if element.name == names.button then
    window.toggle(player)
  else
    window.close(player)
  end
end

---@param event EventData.on_gui_closed
function events.closed(event)
  local element = event.element
  if element and element.valid and element.name == names.root and element.get_mod() == script.mod_name then
    element.destroy()
  end
end

---@param event EventData.on_runtime_mod_setting_changed
function events.setting_changed(event)
  if event.setting_type ~= "runtime-global" or not event.setting:match("^welcomemotdbox%-") then return end
  if event.setting == "welcomemotdbox-force-user-motd" then return end
  for _, player in pairs(game.players) do
    window.refresh(player)
  end
end

---@param event EventData.on_player_display_resolution_changed|EventData.on_player_display_scale_changed
function events.display_changed(event)
  local player = game.get_player(event.player_index)
  if player then window.refresh(player, true) end
end

return events
