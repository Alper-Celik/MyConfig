vim.g.mapleader = " "
--turkish keyboard layout support
vim.keymap.set("n", "İ", "I", { remap = true })


-- ai generated start
-- Port of MyConfig Neovim keymaps; leader chords run VSCode commands via
-- vscode-neovim's require("vscode") bridge.
local map = vim.keymap.set
local vscode = require("vscode")
local act = function(command)
  return function()
    vscode.action(command)
  end
end

-- agent (acp-client extension)
map("n", "<leader>aa", act("acp.openChat"), { desc = "Open Agent Chat" })
map("n", "<leader>an", act("acp.newConversation"), { desc = "New Agent Conversation" })
map("n", "<leader>ar", act("acp.connectAgent"), { desc = "Connect / Pick Agent" })
map("n", "<leader>ax", act("acp.cancelTurn"), { desc = "Cancel Agent Turn" })

-- tabs & editors
map("n", "<leader><tab>]", act("workbench.action.nextEditor"), { desc = "Next Editor" })
map("n", "<leader><tab>[", act("workbench.action.previousEditor"), { desc = "Previous Editor" })
map("n", "<leader><tab>>", act("workbench.action.nextEditor"), { desc = "Next Editor" })
map("n", "<leader><tab><Right>", act("workbench.action.nextEditor"), { desc = "Next Editor" })
map("n", "<leader><tab><Left>", act("workbench.action.previousEditor"), { desc = "Previous Editor" })
map("n", "<leader><tab><tab>", act("workbench.action.files.newUntitledFile"), { desc = "New File" })
map("n", "<S-h>", act("workbench.action.previousEditor"), { desc = "Previous Editor" })
map("n", "<S-l>", act("workbench.action.nextEditor"), { desc = "Next Editor" })

-- buffers
map("n", "<leader>bd", act("workbench.action.closeActiveEditor"), { desc = "Close Editor" })
map("n", "<leader>bb", act("workbench.action.openPreviousRecentlyUsedEditor"), { desc = "Other Editor" })
map("n", "<leader>,", act("workbench.action.showAllEditorsByMostRecentlyUsed"), { desc = "Editors" })

-- find / pickers
map("n", "<leader>ff", act("workbench.action.quickOpen"), { desc = "Find Files" })
map("n", "<leader><space>", act("workbench.action.quickOpen"), { desc = "Find Files" })
map("n", "<leader>fr", act("workbench.action.openRecent"), { desc = "Recent" })
map("n", "<leader>/", act("workbench.action.findInFiles"), { desc = "Grep" })
map("n", "<leader>ss", act("workbench.action.gotoSymbol"), { desc = "Buffer Symbols" })
map("n", "<leader>sS", act("workbench.action.showAllSymbols"), { desc = "Workspace Symbols" })
map("n", "<leader>sk", act("workbench.action.openGlobalKeybindings"), { desc = "Keybindings" })

-- code / lsp
map("n", "gd", act("editor.action.revealDefinition"), { desc = "Definition" })
map("n", "gr", act("editor.action.goToReferences"), { desc = "References" })
map("n", "gI", act("editor.action.goToImplementation"), { desc = "Implementation" })
map("n", "gy", act("editor.action.goToTypeDefinition"), { desc = "Type Definition" })
map("n", "<leader>cr", act("editor.action.rename"), { desc = "Rename" })
map("n", "<leader>ca", act("editor.action.quickFix"), { desc = "Code Action" })
map({ "n", "x" }, "<leader>cf", act("editor.action.formatDocument"), { desc = "Format" })
map("n", "<leader>cd", act("editor.action.showHover"), { desc = "Hover" })
map("n", "<leader>K", act("editor.action.showHover"), { desc = "Hover" })

-- diagnostics
map("n", "[d", act("editor.action.marker.prev"), { desc = "Previous Diagnostic" })
map("n", "]d", act("editor.action.marker.next"), { desc = "Next Diagnostic" })
map("n", "[e", act("editor.action.marker.prev"), { desc = "Previous Error" })
map("n", "]e", act("editor.action.marker.next"), { desc = "Next Error" })
map("n", "<leader>xx", act("workbench.action.problems.focus"), { desc = "Problems" })

-- git
map("n", "<leader>gg", act("workbench.view.scm"), { desc = "Source Control" })
map("n", "<leader>gs", act("workbench.view.scm"), { desc = "Source Control" })
map("n", "[h", act("workbench.action.editor.previousChange"), { desc = "Previous Change" })
map("n", "]h", act("workbench.action.editor.nextChange"), { desc = "Next Change" })
map({ "n", "x" }, "<leader>ghs", act("git.stageSelectedRanges"), { desc = "Stage Hunk/Range" })
map({ "n", "x" }, "<leader>ghr", act("git.revertSelectedRanges"), { desc = "Revert Hunk/Range" })
map("n", "<leader>ghR", act("git.clean"), { desc = "Revert File" })

-- ui toggles
map("n", "<leader>uw", act("editor.action.toggleWordWrap"), { desc = "Word Wrap" })
map("n", "<leader>uz", act("workbench.action.toggleZenMode"), { desc = "Zen Mode" })

-- windows / save / quit
map("n", "<C-s>", act("workbench.action.files.save"), { desc = "Save" })
map("n", "<leader>wd", act("workbench.action.closeActiveEditor"), { desc = "Close Editor" })
map("n", "<leader>-", act("workbench.action.splitEditorDown"), { desc = "Split Down" })
map("n", "<leader>|", act("workbench.action.splitEditorRight"), { desc = "Split Right" })
map("n", "<leader>qq", act("workbench.action.closeWindow"), { desc = "Quit" })
-- ai generated end
vim.opt.clipboard = "unnamedplus"
