return {
  "folke/snacks.nvim",
  opts = {
    -- Images render via the kitty graphics protocol. Snacks still hardcodes
    -- zellij as unsupported, but zellij >= 0.45 implements the protocol
    -- itself, so force past that stale check. PDFs are excluded: pdfreader.nvim
    -- owns *.pdf buffers and uses Snacks.image directly for page rendering.
    image = {
      enabled = true,
      force = true,
      formats = {
        "png",
        "jpg",
        "jpeg",
        "gif",
        "bmp",
        "webp",
        "tiff",
        "heic",
        "avif",
        "mp4",
        "mov",
        "avi",
        "mkv",
        "webm",
        "icns",
      },
    },
    picker = {
      win = {
        input = {
          keys = {
            -- Alt+h was window navigation (zellij/nvim splits) when this was
            -- set; the picker's toggle_hidden stays on Alt+ş.
            ["<a-h>"] = false,
            ["<a-ş>"] = { "toggle_hidden", mode = { "i", "n" } },
          },
        },
        list = {
          keys = {
            ["<a-h>"] = false,
            ["<a-ş>"] = "toggle_hidden",
          },
        },
      },
      sources = {
        files = { hidden = true },
        grep = { hidden = true },
        explorer = { hidden = true, ignored = true },
      },
    },
  },
}
