local aug = vim.api.nvim_create_augroup
local au = vim.api.nvim_create_autocmd

aug("YankHighlight", { clear = true })
au("TextYankPost", {
  group = "YankHighlight",
  callback = function() vim.highlight.on_yank({ higroup = "IncSearch", timeout = 120 }) end,
})
