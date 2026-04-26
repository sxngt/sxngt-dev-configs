-- ~/.config/nvim/lua/plugins/im-select.lua
-- nvim 내부에선 항상 영어(ABC)를 기본값으로. 한글은 수동 전환 시에만 유지.
--
-- 동작:
--   · VimEnter / FocusGained / InsertLeave / CmdlineLeave → ABC로 강제 전환
--   · InsertEnter → 이전 IME로 '복원하지 않음' (set_previous_events 비움)
--     → 즉 i 눌러서 insert 모드 들어가도 영어 그대로 유지
--   · 한글 입력이 필요하면 OS IME 단축키(보통 한영키)로 수동 전환 → insert 끝나면 다시 ABC
return {
  {
    "keaising/im-select.nvim",
    opts = {
      default_im_select = "com.apple.keylayout.ABC",
      default_command = "macism", -- im-select보다 10배 빠름 (Carbon 대신 NSTextInputContext 사용)
      set_default_events = { "VimEnter", "FocusGained", "InsertLeave", "CmdlineLeave", "BufEnter" },
      set_previous_events = {}, -- 이전 IME 복원 끔 → 항상 영어로 시작
      keep_quiet_on_no_binary = false,
    },
  },
}
