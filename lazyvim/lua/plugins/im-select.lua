-- ~/.config/nvim/lua/plugins/im-select.lua
-- nvim 내부에선 항상 영어(ABC)를 기본값으로. 한글은 수동 전환 시에만 유지.
--
-- 동작:
--   · VimEnter / FocusGained / InsertLeave / CmdlineLeave / BufEnter → 영어로 강제 전환
--   · InsertEnter → 이전 IME로 '복원하지 않음' → i 눌러서 insert 들어가도 영어 유지
--   · 한글 입력이 필요하면 한영키로 수동 전환 → insert 끝나면 다시 영어
--
-- 플랫폼별 백엔드:
--   · macOS : macism (im-select.nvim 플러그인)
--   · WSL   : zenhan.exe 0  (Windows 한국어 IME를 '영문 모드'로. 키보드 레이아웃 추가 불필요)
--             im-select.exe 는 레이아웃(1033/1042) 전환 방식이라 한국어 IME 단독 환경에선 부적합.

if vim.fn.has("wsl") == 1 then
  if vim.fn.executable("zenhan.exe") == 1 then
    vim.api.nvim_create_autocmd({ "VimEnter", "FocusGained", "InsertLeave", "CmdlineLeave", "BufEnter" }, {
      group = vim.api.nvim_create_augroup("wsl_ime_english", { clear = true }),
      callback = function()
        vim.fn.jobstart({ "zenhan.exe", "0" }, { detach = true })
      end,
    })
  end
  return {}
end

return {
  {
    "keaising/im-select.nvim",
    cond = vim.fn.has("mac") == 1,
    opts = {
      default_im_select = "com.apple.keylayout.ABC",
      default_command = "macism", -- im-select보다 10배 빠름 (Carbon 대신 NSTextInputContext 사용)
      set_default_events = { "VimEnter", "FocusGained", "InsertLeave", "CmdlineLeave", "BufEnter" },
      set_previous_events = {}, -- 이전 IME 복원 끔 → 항상 영어로 시작
      keep_quiet_on_no_binary = false,
    },
  },
}
