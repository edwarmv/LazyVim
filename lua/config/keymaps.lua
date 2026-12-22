-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set("i", "<C-b>", "<left>")
vim.keymap.set("i", "<C-f>", "<right>")
vim.keymap.set("c", "<C-a>", "<c-b>")
vim.keymap.set("i", "<C-i>", "<c-f>")
vim.keymap.set("c", "<C-b>", "<left>")
vim.keymap.set("c", "<C-f>", "<right>")

-- Scroll 5 characters horizontally using Alt + h / l
vim.keymap.set({ "n", "v" }, "<C-S-y>", "5zh", { desc = "Scroll left" })
vim.keymap.set({ "n", "v" }, "<C-S-e>", "5zl", { desc = "Scroll right" })
-- Scroll half a screen width using Ctrl + Shift + H / L
vim.keymap.set({ "n", "v" }, "<C-S-u>", "zH", { desc = "Scroll half screen left" })
vim.keymap.set({ "n", "v" }, "<C-S-d>", "zL", { desc = "Scroll half screen right" })

-- Neovim's default <C-l> (LazyVim remaps it to window navigation)
vim.keymap.set(
  "n",
  "<C-S-l>",
  "<Cmd>nohlsearch<Bar>diffupdate<Bar>call nvim_buf_clear_namespace(0, nvim_create_namespace('nvim.multicursor'), 0, -1)<Bar>normal! <C-L><CR>",
  { desc = "Clear hlsearch, update diff and redraw" }
)

-- "," repeats the last non-editing action (with its count):
--   - motions: w, }, fx, %, *, ]d, ... (also mappings that move the cursor)
--   - jumps and scrolls, when they move the cursor: G, H, <C-d>, ...
--   - tab switches: gt, gT
--   - horizontal scrolls: zl, zL, zh, zH
--   - window commands: <C-w>< <C-w>- <C-w>+ <C-w>w ... (any <C-w>, incl. <C-w>c!)
-- Never repeats edits, or "," itself.
local last ---@type vim.event.cmdatom.data?
vim.api.nvim_create_autocmd("CmdAtom", {
  callback = function(ev)
    -- Skip edits, and the "," mapping itself.
    local d = ev.data
    local motion = d.moved or ev.match == "motion"
    -- Plus tab switches, horizontal scrolls and window commands (resize, etc.),
    -- which don't necessarily move the cursor.
    local cmd = ev.match == "normal" and d.cmd
    local repeatable = cmd and (vim.list_contains({ "gt", "gT", "zl", "zL", "zh", "zH" }, cmd) or cmd:find("^<C%-W>"))
    if (motion or repeatable) and not (d.changed or d.lhs == ",") then
      last = ev.data
    end
  end,
})
vim.keymap.set("n", "<C-,>", function()
  -- CmdAtom is deferred; schedule the replay, in case "," follows a motion.
  vim.schedule(function()
    if last then
      vim.api.nvim_feedkeys(last.keys or last.lhs, last.keys and "n" or "m", false)
    end
  end)
end)

-- toggle options
Snacks.toggle.option("scrollbind", { name = "Scrollbind" }):map("<leader><leader>us")
Snacks.toggle.zoom():map("<S-esc>", { mode = { "n", "i", "x", "t" } })

-- save file
vim.keymap.del({ "i", "x", "n", "s" }, "<C-s>")
vim.keymap.set({ "i", "x", "n", "s" }, "<M-S-s>", "<cmd>wa<cr><esc>", { desc = "Save All Files" })
vim.keymap.set({ "i", "x", "n", "s" }, "<M-s>", "<cmd>w<cr><esc>", { desc = "Save File" })

-- delete default snipet keymaps
vim.keymap.del({ "i", "s" }, "<Tab>")
vim.keymap.del({ "i", "s" }, "<S-Tab>")

vim.keymap.set("n", "<leader>y", function()
  vim.fn.setreg("+", vim.fn.expand("%:p"))
  require("copy_path").copy_path()
end, { desc = "Yank path to clipboard" })

vim.keymap.set("n", "<leader><tab>m", function()
  vim.ui.input({ prompt = "Enter The Tab Index: " }, function(tab_index)
    if tab_index ~= nil then
      vim.cmd("tabmove" .. tab_index)
    end
  end)
end, { desc = "Move Tab" })

vim.keymap.set("n", "<leader><tab>O", function()
  vim.cmd("tabonly")
  local visible = {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    visible[vim.api.nvim_win_get_buf(win)] = true
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted and not visible[buf] then
      Snacks.bufdelete({ buf = buf })
    end
  end
end, { desc = "Close Other Tabs And Buffers" })

vim.keymap.set("n", "<leader><tab><tab>", ":exe 'tabn '.g:lasttab<cr>", { silent = true, desc = "Last Used Tab" })

vim.keymap.set("n", "<leader><tab>n", "<cmd>tabnew<cr>", { desc = "New Tab" })

vim.keymap.set("n", "<leader><tab>D", function()
  local tabnr = vim.api.nvim_get_current_tabpage()
  local wins = vim.api.nvim_tabpage_list_wins(tabnr)
  local bufs = {}
  local bufs_set = {}
  for _, win in ipairs(wins) do
    local buf = vim.api.nvim_win_get_buf(win)
    if not bufs_set[buf] then
      table.insert(bufs, buf)
      bufs_set[buf] = true
    end
  end
  vim.cmd("tabclose")
  for _, buf in ipairs(bufs) do
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_delete(buf, {})
    end
  end
end, { desc = "Close Tab And Its Buffers" })
