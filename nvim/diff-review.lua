local packages = vim.fn.expand("~/.local/share/nvim/site/pack/packer/start/")
vim.opt.runtimepath:append(packages .. "base16-vim")
vim.opt.runtimepath:append(packages .. "nvim-treesitter")
vim.opt.termguicolors = true
dofile(vim.fn.expand("~/.config/nvim/lua/fable/mycolors.lua"))
for _, group in ipairs({ "Normal", "NormalNC", "LineNr", "SignColumn", "EndOfBuffer" }) do
  local highlight = vim.api.nvim_get_hl(0, { name = group, link = false })
  highlight.bg = nil
  vim.api.nvim_set_hl(0, group, highlight)
end
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) then
    vim.bo[buf].tabstop = 2
    vim.bo[buf].softtabstop = 2
    vim.bo[buf].shiftwidth = 2
    if vim.bo[buf].filetype == "go" then
      local ok = pcall(vim.treesitter.start, buf, "go")
      if ok then
        vim.bo[buf].syntax = ""
      end
    end
  end
end
for _, win in ipairs(vim.api.nvim_list_wins()) do
  vim.wo[win].number = true
  vim.wo[win].relativenumber = true
  vim.wo[win].wrap = false
  vim.wo[win].scrolloff = 3
end
vim.cmd("redraw!")

local function start_go_navigation(buf)
  if vim.bo[buf].filetype ~= "go" or vim.fn.executable("gopls") == 0 then
    return
  end
  if vim.fn.getfsize(vim.api.nvim_buf_get_name(buf)) == 0 then
    return
  end
  local root = vim.fs.root(vim.api.nvim_buf_get_name(buf), { "go.work", "go.mod" })
  if not root then
    return
  end
  vim.lsp.start({
    name = "gopls",
    cmd = { "gopls" },
    root_dir = root,
    on_attach = function(_, bufnr)
      local opts = { buffer = bufnr, remap = false }
      vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
      vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
      vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
      vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    end,
  }, { bufnr = buf })
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("DiffReviewGoNavigation", { clear = true }),
  pattern = "go",
  callback = function(event)
    start_go_navigation(event.buf)
  end,
})

for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) then
    start_go_navigation(buf)
  end
end

local function label_review_sides()
  vim.opt.splitright = true
  vim.api.nvim_set_hl(0, "DiffReviewOld", { fg = "#ffffff", bg = "#873c3c", bold = true })
  vim.api.nvim_set_hl(0, "DiffReviewNew", { fg = "#ffffff", bg = "#276347", bold = true })
  local current = vim.api.nvim_get_current_tabpage()
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local windows = vim.api.nvim_tabpage_list_wins(tab)
    if #windows == 2 then
      local old_window
      for _, win in ipairs(windows) do
        local name = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win))
        if name:find("/before/", 1, true) then
          old_window = win
        end
      end
      old_window = old_window or windows[1]
      vim.api.nvim_set_current_tabpage(tab)
      vim.api.nvim_win_call(old_window, function() vim.cmd("wincmd H") end)
      for _, win in ipairs(windows) do
        local old = win == old_window
        local label = old and (vim.g.diff_review_before_label or "OLD / before")
          or (vim.g.diff_review_after_label or "NEW / after")
        vim.wo[win].winbar = (old and "%#DiffReviewOld#  " or "%#DiffReviewNew#  ") .. label .. "  %* %t"
      end
    end
  end
  vim.api.nvim_set_current_tabpage(current)
end
label_review_sides()
