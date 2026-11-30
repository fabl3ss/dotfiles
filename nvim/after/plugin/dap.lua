-- Debugging
local ok, dap = pcall(require, "dap")
if not ok then return end

vim.keymap.set("n", "<leader>dc", ":lua require'dap'.continue()<CR>")
vim.keymap.set("n", "<F8>", ":lua require'dap'.step_over()<CR>")
vim.keymap.set("n", "<F7>", ":lua require'dap'.step_into()<CR>")
vim.keymap.set("n", "<F9>", ":lua require'dap'.step_out()<CR>")
vim.keymap.set("n", "<leader>b", ":lua require'dap'.toggle_breakpoint()<CR>")
vim.keymap.set("n", "<leader>B", ":lua require'dap'.set_breakpoint(vim.fn.input('Breakpoint condition: '))<CR>")
vim.keymap.set("n", "<leader>L", ":lua require'dap'.set_breakpoint(nil, nil, vim.fn.input('Log point message: '))<CR>")
vim.keymap.set("n", "<leader>dr", ":lua require'dap'.repl.open()<CR>")
vim.keymap.set("n", "<leader>dt", ":lua require'dap-go'.debug_test()<CR>")
vim.keymap.set("n", "<leader>ds", ":lua require('dap').disconnect(); require('dap').repl.close()<CR>")
vim.keymap.set("n", "<leader>dw", function ()
  require('dap').run({
    type = "go",
    name = "TestAllSuites",
    request = "launch",
    mode = "test",
    program = "./tests",
    args = { "-test.run", "TestAllSuites", "-godog.tags", "@wip"},
  })
end)

require("nvim-dap-virtual-text").setup()
require('dap-go').setup()
require("dapui").setup()

local dap, dapui = require("dap"), require("dapui")
dap.listeners.after.event_initialized["dapui_config"] = function()
  dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close()
end


dap.adapters.node2 = {
  type = 'executable',
  command = 'node',
  args = { vim.fn.expand('~/vscode-js-debug/vscode-js-debug/vscode-js-debug/out/src/vsDebugServer.js') },
}

dap.configurations.javascript = {
  {
    name = 'Launch Next.js',
    type = 'node2',
    request = 'launch',
    program = '${workspaceFolder}/node_modules/next/dist/bin/next',
    args = { 'dev' },
    cwd = '${workspaceFolder}',
    sourceMaps = true,
    protocol = 'inspector',
    console = 'integratedTerminal',
  },
}

dap.configurations.typescript = dap.configurations.javascript
dap.configurations.typescriptreact = dap.configurations.javascript
