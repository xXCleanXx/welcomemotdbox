local names = require("scripts.WelcomeMOTDBox.constants")
local window = {}

---@param root LuaGuiElement
local function add_titlebar(root)
  local bar = root.add{
    type = "flow",
    name = "titlebar",
    direction = "horizontal",
    style = "welcomemotdbox_titlebar_flow"
  }
  bar.drag_target = root
  bar.add{
    type = "sprite",
    sprite = names.icon,
    ignored_by_interaction = true,
    style = "welcomemotdbox_titlebar_icon"
  }
  bar.add{
    type = "label",
    caption = {"motd.titlebar"},
    ignored_by_interaction = true,
    style = "frame_title"
  }
  bar.add{
    type = "empty-widget",
    ignored_by_interaction = true,
    style = "welcomemotdbox_drag_handle"
  }
  bar.add{
    type = "sprite-button",
    name = names.close,
    sprite = "utility/close",
    hovered_sprite = "utility/close_black",
    clicked_sprite = "utility/close_black",
    style = "close_button"
  }
end

---@param parent LuaGuiElement
local function add_headings(parent)
  local first = settings.global["welcomemotdbox-motd-heading-1"].value
  local second = settings.global["welcomemotdbox-motd-heading-2"].value
  if first == "" and second == "" then return end

  local header = parent.add{
    type = "frame",
    name = "content-subheader",
    direction = "vertical",
    style = "welcomemotdbox_content_subheader_frame"
  }
  header.add{type = "label", name = "content-path", caption = first}
  header.add{type = "label", name = "content-title", style = "welcomemotdbox_content_title", caption = second}
end

---@param pane LuaGuiElement
---@param player LuaPlayer
local function add_content(pane, player)
  if settings.global["welcomemotdbox-show-big-logo"].value then
    local logo = pane.add{type = "flow"}
    logo.style.horizontally_stretchable = true
    logo.style.horizontal_align = "center"
    logo.add{type = "sprite", sprite = names.logo}
  end
  if settings.global["welcomemotdbox-show-greeting-string"].value then
    pane.add{type = "label", style = "frame_title", caption = {"motd.title", player.name}}
  end
  local message = settings.global["welcomemotdbox-motd-content"].value --[[@as string]]
  message = message:gsub("\\n", "\n"):gsub("\\t", "   ")
  pane.add{type = "label", caption = message}.style.single_line = false
end

---@param root LuaGuiElement
---@param player LuaPlayer
local function render(root, player)
  -- Settings specify the inner width. The frame adds 12 pixels on each side.
  local screen = player.display_resolution
  local scale = player.display_scale
  local requested_width = settings.global["welcomemotdbox-window-width"].value --[[@as integer]]
  local requested_height = settings.global["welcomemotdbox-window-height"].value --[[@as integer]]
  local width = math.min(requested_width, math.max(240, math.floor(screen.width / scale) - 24))
  local height = math.min(requested_height, math.max(240, math.floor(screen.height / scale)))
  root.style.width = width + 24
  root.style.height = height
  add_titlebar(root)

  local flow = root.add{type = "flow", name = "main-flow", direction = "horizontal", style = "welcomemotdbox_main_flow"}
  local content = flow.add{
    type = "frame",
    name = "content-container",
    direction = "vertical",
    style = "welcomemotdbox_content_frame"
  }
  content.style.width = width
  add_headings(content)
  local pane = content.add{type = "scroll-pane", name = "content-pane", style = "welcomemotdbox_content_scroll_pane"}
  pane.style.width = width
  add_content(pane, player)
end

---@param player LuaPlayer
---@return LuaGuiElement?
local function get_root(player)
  local root = player.gui.screen[names.root]
  if root and root.get_mod() == script.mod_name then return root end
end

---@param player LuaPlayer
---@param recenter? boolean
function window.refresh(player, recenter)
  local root = get_root(player)
  if not root then return end
  -- Refresh in place so setting changes never take focus from another GUI.
  root.clear()
  render(root, player)
  if recenter then root.force_auto_center() end
end

---@param player LuaPlayer
function window.open(player)
  local root = player.gui.screen[names.root]
  if root then
    if root.get_mod() ~= script.mod_name then return end
    window.refresh(player)
  else
    root = player.gui.screen.add{
      type = "frame",
      direction = "vertical",
      name = names.root,
      style = "welcomemotdbox_root_frame"
    }
    render(root, player)
    root.force_auto_center()
  end
  -- Changing opened can synchronously close another mod's GUI.
  if player.opened ~= root then player.opened = root end
end

---@param player LuaPlayer
function window.close(player)
  local root = get_root(player)
  if root then root.destroy() end
end

---@param player LuaPlayer
function window.toggle(player)
  local root = get_root(player)
  if root then
    root.destroy()
  else
    window.open(player)
  end
end

return window
