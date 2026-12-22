local names = require("scripts.WelcomeMOTDBox.constants")

data:extend{
  {
    type = "sprite",
    name = names.icon,
    filename = "__welcomemotdbox__/graphics/icons/pr0gramm.png",
    size = 64,
    flags = {"icon"}
  },
  {
    type = "sprite",
    name = names.logo,
    filename = "__welcomemotdbox__/graphics/logo.png",
    size = 128,
    flags = {"icon"},
    priority = "no-atlas"
  }
}

-- Older saves can contain an open window with this sprite.
if not data.raw.sprite.logobig then
  local legacy = table.deepcopy(data.raw.sprite[names.logo])
  legacy.name = "logobig"
  data:extend{legacy}
end
