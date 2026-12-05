-- ai generated
-- Buffer-visit history for <C-c>/<C-d> navigation inside neo-tree —
-- jumplist-like (C-o/C-i), but over visited file buffers.
-- Persisted as JSON in stdpath("state") so it survives restarts.
-- Files under lua/config/ are auto-loaded by lazy.nvim, so this module
-- runs its autocmd/keymap setup at require time.

local buf_history = { entries = {}, pos = 0 }
local HISTORY_MAX = 100
local state_file = vim.fn.stdpath("state") .. "/buffer-visit-history.json"
local function is_real_file(buf)
  return vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "neo-tree"
end

local function save_history()
  -- keep the last HISTORY_MAX entries; pos becomes the index in the trimmed
  -- list so the pointer survives the trim
  local h = buf_history
  local from = math.max(1, #h.entries - HISTORY_MAX + 1)
  local entries, pos = {}, 0
  for i = from, #h.entries do
    entries[#entries + 1] = h.entries[i]
    if i == h.pos then
      pos = #entries
    end
  end
  local ok, json = pcall(vim.json.encode, { entries = entries, pos = pos })
  if ok and json then
    local f = io.open(state_file, "w")
    if f then
      f:write(json)
      f:close()
    end
  end
end

local function load_history()
  local f = io.open(state_file, "r")
  if not f then
    return
  end
  local data = f:read("*a")
  f:close()
  local ok, decoded = pcall(vim.json.decode, data)
  if not ok or type(decoded) ~= "table" or type(decoded.entries) ~= "table" then
    return
  end
  -- drop entries whose file no longer exists
  local entries = {}
  for _, path in ipairs(decoded.entries) do
    if type(path) == "string" and path ~= "" and vim.fn.filereadable(path) == 1 then
      entries[#entries + 1] = path
    end
  end
  buf_history.entries = entries
  buf_history.pos = math.max(0, math.min(decoded.pos or #entries, #entries))
end

-- jumplist semantics: entering a buffer that is an earlier history entry
-- truncates the forward branch, consecutive repeats are skipped
vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("buffer-visit-history", { clear = true }),
  callback = function(args)
    if not is_real_file(args.buf) then
      return
    end
    local path = vim.api.nvim_buf_get_name(args.buf)
    if path == "" then
      return
    end
    local h = buf_history
    if h.entries[h.pos] == path then
      return
    end
    local existing
    for i = 1, h.pos - 1 do
      if h.entries[i] == path then
        existing = i
        break
      end
    end
    h.pos = existing or (h.pos + 1)
    h.entries[h.pos] = path
    for j = h.pos + 1, #h.entries do
      h.entries[j] = nil
    end
    save_history()
  end,
})
vim.api.nvim_create_autocmd("VimLeavePre", {
  group = vim.api.nvim_create_augroup("buffer-visit-history-save", { clear = true }),
  callback = save_history,
})
load_history()

-- <C-c>/<C-d> in a neo-tree window walk the buffer-visit history
-- back/forward, focusing each file's node in the same tree window.
-- The paths come from the history above: neo-tree's own reveal resolution
-- returns nil because the focused buffer here is the tree itself. <C-d> at
-- the newest entry reveals the current file (the tree opens without reveal,
-- so the cursor may sit anywhere until then).
vim.api.nvim_create_autocmd("FileType", {
  pattern = "neo-tree",
  callback = function(args)
    local function reveal_path(path)
      if not path or path == "" then
        return
      end
      require("neo-tree.command").execute({
        source = "filesystem",
        position = vim.b[args.buf].neo_tree_position,
        reveal = true,
        reveal_file = path,
      })
    end
    vim.keymap.set("n", "<C-c>", function()
      local h = buf_history
      if h.pos > 1 then
        h.pos = h.pos - 1
        save_history()
        reveal_path(h.entries[h.pos])
      end
    end, { buffer = args.buf, desc = "Explorer: previous visited buffer" })
    vim.keymap.set("n", "<C-d>", function()
      local h = buf_history
      local target = math.min(h.pos + 1, #h.entries)
      if target >= 1 then
        h.pos = target
        save_history()
        reveal_path(h.entries[target])
      end
    end, { buffer = args.buf, desc = "Explorer: next visited buffer" })
  end,
})
