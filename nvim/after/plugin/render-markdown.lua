local ok, render_markdown = pcall(require, "render-markdown")
if not ok then
  return
end

render_markdown.setup({
  enabled = false,
})

vim.keymap.set("n", "<leader>mr", "<cmd>RenderMarkdown toggle<CR>", { noremap = true, silent = true })
