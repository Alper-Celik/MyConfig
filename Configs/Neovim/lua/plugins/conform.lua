-- ai generated
-- oxfmt is the formatter everywhere (package.json scripts + .oxfmtrc.json in
-- basic-ledger). conform's builtin oxfmt config lists only the oxc filetypes,
-- so route the rest here. NOTE: oxfmt does not handle scss (drops rules).
return {
  "stevearc/conform.nvim",
  optional = true,
  opts = {
    formatters_by_ft = {
      markdown = { "oxfmt" },
      mdx = { "oxfmt" },
      ["markdown.mdx"] = { "oxfmt" },
      css = { "oxfmt" },
      yaml = { "oxfmt" },
      html = { "oxfmt" },
      bzl = { "buildifier" },
    },
    formatters = {
      oxfmt = { prefer_local = "node_modules/.bin" },
    },
  },
}
