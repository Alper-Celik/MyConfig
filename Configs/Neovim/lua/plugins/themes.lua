return {
  -- DMS (dux shell) matugen colorscheme. DMS generates colors/dms.lua and
  -- lualine/themes/dms.lua when matugenTemplateNeovim is enabled; both
  -- hot-reload on wallpaper/theme change via the fs watcher in colors/dms.lua.
  -- base46 provides the builtin base theme (carbonfox per DMS settings) that
  -- gets harmonized with the matugen source color.
  { "duxlabs-dev/base46", lazy = true, opts = {} },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "dms",
    },
  },
}
