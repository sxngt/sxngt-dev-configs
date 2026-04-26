-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- ───────────── Insert 모드 Ctrl 이동 ─────────────
-- 커서 이동 (hjkl → 방향키)
map("i", "<C-h>", "<Left>", { desc = "Move left" })
map("i", "<C-j>", "<Down>", { desc = "Move down" })
map("i", "<C-k>", "<Up>", { desc = "Move up" })
map("i", "<C-l>", "<Right>", { desc = "Move right" })

-- 단어 이동 (w, b)
map("i", "<C-w>", "<C-o>w", { desc = "Next word" })
map("i", "<C-b>", "<C-o>b", { desc = "Prev word" })

-- 단어 끝 이동 (e) — 자연스러운 짝
map("i", "<C-e>", "<C-o>e", { desc = "End of word" })

-- 줄 시작/끝 이동
map("i", "<C-a>", "<C-o>^", { desc = "Start of line" })
map("i", "<C-f>", "<C-o>$", { desc = "End of line" })

-- ───────────── Normal 모드 편의 키 ─────────────
-- H/L로 줄 앞/뒤 이동 (기본 H=화면 최상단, L=화면 최하단은 덮어씀)
map({ "n", "v", "o" }, "H", "^", { desc = "Start of line" })
map({ "n", "v", "o" }, "L", "$", { desc = "End of line" })

-- 창 최대화 토글 (LazyVim의 <leader>wm과 중복이지만 단축키로 유지)
-- 주의: <leader>c, <leader>w 단독 매핑은 제거됨 — LazyVim의 Code/Window 그룹을 가리고 timeoutlen 지연 원인이었음.
-- 대체 키:
--   분할:        <leader>|  (세로) / <leader>-  (가로)   [LazyVim 기본]
--   창 닫기:     <leader>wd                              [LazyVim 기본]
--   창 이동:     <C-w>w / <C-w>W                          [Vim 기본]
map("n", "<leader>m", "<cmd>only<cr>", { desc = "Maximize window" })

-- jj로 ESC
map("i", "jj", "<Esc>", { desc = "Exit insert mode" })
