vim.g.mapleader = " "

vim.keymap.set("", " ", "<Nop>", { silent = true })
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

vim.keymap.set("x", "<leader>p", [["_dP]])

vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])

vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

vim.keymap.set("n", "<leader>gd", "<cmd>DiffviewOpen origin/main...HEAD<CR>")
vim.keymap.set("n", "<leader>gc", "<cmd>DiffviewClose<CR>")
vim.keymap.set("n", "<leader>f", vim.lsp.buf.format)

vim.keymap.set("n", "<leader><leader>", function()
  vim.cmd("so")
end)

--vim.keymap.set("n", "<leader>gs)s", ":let a=system('uuidgen | tr ''[:upper:]'' ''[:lower:]''') | let b=substitute(a,'[\r\n]*$','','g') | exec 'normal i'.b<CR>")
