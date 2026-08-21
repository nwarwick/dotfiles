-- Personal input overrides loaded after Omarchy's defaults.

hl.config({
  input = {
    touchpad = {
      natural_scroll = true,
      tap_to_click = false,
      drag_3fg = 1,
    },
  },
})

-- Put Super/Hyper on physical Left Alt for the built-in keyboard while
-- preserving Omarchy's Caps Lock compose-key default.
hl.device({
  name = "at-translated-set-2-keyboard",
  kb_options = "compose:caps,altwin:swap_lalt_lwin",
})
