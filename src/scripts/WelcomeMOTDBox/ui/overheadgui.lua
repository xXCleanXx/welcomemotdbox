local mod_gui = require("__core__/lualib/mod-gui")
local names = require("scripts.WelcomeMOTDBox.constants")

---@param player LuaPlayer
local function ensure_button(player)
  local flow = mod_gui.get_button_flow(player)
  local button = flow[names.button]
  if not button then
    flow.add{type = "sprite-button", name = names.button, sprite = names.icon}
  elseif button.get_mod() == script.mod_name then
    -- Buttons from 2.0 saves used the virtual signal as their icon.
    button.sprite = names.icon
  end
end

return ensure_button
