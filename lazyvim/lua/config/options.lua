-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
-- 셸: zsh가 있으면 zsh, 없으면 기본($SHELL) 유지 (WSL 기본은 bash)
if vim.fn.executable("zsh") == 1 then
  vim.opt.shell = vim.fn.exepath("zsh")
end
vim.opt.scrolloff = 5
vim.opt.cursorline = true
vim.opt.incsearch = true
vim.opt.timeoutlen = 200
vim.opt.clipboard = "unnamedplus"
-- WSL: win32yank.exe 가 PATH에 있으면 Windows 클립보드와 직접 연동 (CRLF/한글 안전)
if vim.fn.has("wsl") == 1 and vim.fn.executable("win32yank.exe") == 1 then
  vim.g.clipboard = {
    name = "win32yank-wsl",
    copy = { ["+"] = "win32yank.exe -i --crlf", ["*"] = "win32yank.exe -i --crlf" },
    paste = { ["+"] = "win32yank.exe -o --lf", ["*"] = "win32yank.exe -o --lf" },
    cache_enabled = 0,
  }
end
vim.opt.paste = false

-- Python: basedpyright가 pyright보다 추론/진단이 강함 + 여전히 무료
-- LazyVim extras.lang.python에서 이 변수 값을 읽어 해당 LSP를 활성화
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.lazyvim_python_ruff = "ruff"
