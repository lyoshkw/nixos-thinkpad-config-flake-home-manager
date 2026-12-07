local M = {}

M.colors = {
  bg        = "{{colors.surface.default.hex}}",
  bg1       = "{{colors.surface_container.default.hex}}",
  bg2       = "{{colors.surface_container_high.default.hex}}",

  fg        = "{{colors.on_surface.default.hex}}",

  rose0     = "{{colors.primary.default.hex}}",
  rose1     = "{{colors.secondary.default.hex}}",
  rose2     = "{{colors.tertiary.default.hex}}",
  rose3     = "{{colors.primary_container.default.hex}}",
  rose4     = "{{colors.secondary_container.default.hex}}",
  rose5     = "{{colors.tertiary_container.default.hex}}",
  rose6     = "{{colors.outline.default.hex}}",

  selection = "{{colors.primary_container.default.hex}}",
  url       = "{{colors.secondary.default.hex}}",
  cursor    = "{{colors.primary.default.hex}}",
}

return M
