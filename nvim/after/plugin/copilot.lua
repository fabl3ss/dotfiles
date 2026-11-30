-- GitHub Copilot configuration
local copilot_node_dir = vim.fn.expand("~/.nvm/versions/node/v24.11.1/bin")
vim.g.copilot_node_command = copilot_node_dir .. "/node"
vim.g.copilot_npx_command = {
  "env",
  "PATH=" .. copilot_node_dir .. ":" .. vim.env.PATH,
  copilot_node_dir .. "/npx",
}

vim.g.copilot_no_tab_map = true
vim.g.copilot_assume_mapped = true
vim.g.copilot_tab_fallback = ""

-- Accept Copilot suggestion with <C-J>
vim.keymap.set('i', '<C-y>', 'copilot#Accept("<CR>")', {
  expr = true,
  silent = true,
  script = true,
  replace_keycodes = false,
})

-- Next suggestion with <C-K>
vim.keymap.set('i', '<C-K>', '<Plug>(copilot-next)')

-- Previous suggestion with <C-H>
vim.keymap.set('i', '<C-H>', '<Plug>(copilot-previous)')

-- Dismiss suggestion with <C-]>
vim.keymap.set('i', '<C-]>', '<Plug>(copilot-dismiss)')

-- Toggle Copilot with <leader>cp
vim.keymap.set('n', '<leader>cp', ':Copilot toggle<CR>', { silent = true })

-- Enable Copilot for specific filetypes
vim.g.copilot_filetypes = {
  ["*"] = false,
  ["lua"] = true,
  ["go"] = true,
  ["sh"] = true,
  ["bash"] = true,
  ["zsh"] = true,
}
