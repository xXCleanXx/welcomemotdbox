local style = data.raw["gui-style"].default

style.welcomemotdbox_root_frame = {
  type = "frame_style"
}

style.welcomemotdbox_titlebar_flow = {
  type = "horizontal_flow_style",
  horizontal_spacing = 8
}

style.welcomemotdbox_titlebar_icon = {
  type = "image_style",
  size = 20,
  stretch_image_to_widget_size = true
}

style.welcomemotdbox_drag_handle = {
  type = "empty_widget_style",
  parent = "draggable_space",
  horizontally_stretchable = "on",
  height = 24,
  left_margin = 4,
  right_margin = 4
}

style.welcomemotdbox_main_flow = {
  type = "horizontal_flow_style",
  horizontal_spacing = 8
}

style.welcomemotdbox_content_frame = {
  type = "frame_style",
  parent = "inside_shallow_frame",
  horizontally_stretchable = "on",
  vertically_stretchable = "on"
}

style.welcomemotdbox_content_subheader_frame = {
  type = "frame_style",
  parent = "subheader_frame",
  height = 56,
  horizontally_stretchable = "on",
  vertical_flow_style = {
    type = "vertical_flow_style",
    left_padding = 20,
    right_padding = 20,
    top_padding = 5,
    vertical_align = "center"
  }
}

style.welcomemotdbox_content_title = {
  type = "label_style",
  parent = "frame_title",
  font = "heading-2"
}

style.welcomemotdbox_content_scroll_pane = {
  type = "scroll_pane_style",
  parent = "naked_scroll_pane",
  padding = 20,
  extra_padding_when_activated = 0,
  vertically_stretchable = "on"
}
