-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.shell = "/bin/zsh"
vim.opt.scrolloff = 5
vim.opt.cursorline = true
vim.opt.incsearch = true
vim.opt.timeoutlen = 200
vim.opt.clipboard = "unnamedplus"
vim.opt.paste = false

-- Python: basedpyright가 pyright보다 추론/진단이 강함 + 여전히 무료
-- LazyVim extras.lang.python에서 이 변수 값을 읽어 해당 LSP를 활성화
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.lazyvim_python_ruff = "ruff"
