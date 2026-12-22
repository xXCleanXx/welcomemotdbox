local informatron = {}

---@return table
function informatron.informatron_menu()
  return {}
end

---@param data {page_name: string, player_index: uint, element: LuaGuiElement}
function informatron.informatron_page_content(data)
  if not data or data.page_name ~= "welcomemotdbox" then return end
  local parent = data.element
  if not parent or not parent.valid or parent["motd-text"] then return end

  parent.add{
    type = "label",
    name = "motd-text",
    caption = {"welcomemotdbox.page_datapad_text_1"}
  }.style.single_line = false
end

return informatron
