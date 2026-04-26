-- ~/.config/nvim/lua/plugins/bufferline.lua
-- 버퍼 이동 키맵 강화:
--   <Tab>        — 다음 버퍼 (bufferline 순서 기준)
--   <S-Tab>      — 이전 버퍼
--   <leader>bj   — Pick 모드 (탭에 알파벳 힌트 → 글자 누르면 점프)
--   <leader>bJ   — Pick Close (글자 누르면 해당 버퍼 닫기)
--   <leader>`    — 직전 버퍼로 토글 (LazyVim 기본인 `` <leader>` `` 보조 alias)
--
-- 참고 (LazyVim 기본):
--   [b / ]b            — 이전/다음 버퍼
--   <leader>bb         — alternate (마지막으로 본 버퍼)
--   <leader>bd / bo    — 삭제 / 다른 버퍼 다 삭제
return {
  "akinsho/bufferline.nvim",
  keys = {
    { "<Tab>", "<cmd>BufferLineCycleNext<cr>", desc = "Next Buffer" },
    { "<S-Tab>", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev Buffer" },
    { "<leader>bj", "<cmd>BufferLinePick<cr>", desc = "Jump to Buffer (pick)" },
    { "<leader>bJ", "<cmd>BufferLinePickClose<cr>", desc = "Pick Buffer to Close" },
  },
}
