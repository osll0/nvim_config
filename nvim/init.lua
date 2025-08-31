-- minimal init.lua (no LazyVim)

-- 1) 기본 옵션/키맵/오토커맨드
require("config.options")
require("config.keymaps")
require("config.autocmds")

-- 2) lazy.nvim 부트스트랩
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- 3) 내가 관리하는 플러그인만 로드
require("lazy").setup({ import = "plugins" }, {
  ui = { border = "rounded" },
  checker = { enabled = false }, -- 원하면 true
})
