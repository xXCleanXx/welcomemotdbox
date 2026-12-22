-- Keep circuit references in existing saves without replacing another mod's signal.
if not data.raw["virtual-signal"]["logo"] then
  data:extend{{
    type = "virtual-signal",
    name = "logo",
    icon = "__welcomemotdbox__/graphics/icons/pr0gramm.png",
    icon_size = 64,
    subgroup = "virtual-signal",
    order = "i[welcomemotdbox]",
    hidden = true
  }}
end
