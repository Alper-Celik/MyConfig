-- Most-established dedicated in-editor PDF reader (63 stars, tests): renders
-- pages through Snacks.image, with page navigation, text/dark modes, bookmarks,
-- and autosaved position.
--
-- Two integration guardrails on top of the plugin:
--   * pdfreader adds a new image placement per page without removing the old
--     one, which stacks pages/leaves artifacts. Clean the buffer before each
--     render (and clear the readonly flag that nvim sets on the PDF buffer).
--   * its terminal check only accepts kitty/ghostty/TMUX. Zellij >= 0.45
--     implements the kitty graphics protocol, so accept it too.
return {
  "r-pletnev/pdfreader.nvim",
  dependencies = { "folke/snacks.nvim" },
  lazy = false,
  config = function()
    local image = require("pdfreader.image")
    local display = image.display
    image.display = function(self, buffer, scale)
      vim.bo[buffer].readonly = false
      require("snacks.image").placement.clean(buffer)
      return display(self, buffer, scale)
    end

    local validation = require("pdfreader.validation")
    local supported = validation.is_supported_terminal
    validation.is_supported_terminal = function()
      return supported() or vim.env.ZELLIJ ~= nil
    end

    require("pdfreader").setup()
  end,
}
