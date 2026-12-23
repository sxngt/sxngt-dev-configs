# sxngt-dev-configs

macOS 포맷 후 개발 환경을 빠르게 복원하기 위한 설정 파일 모음.

## 구조

```
.
├── Brewfile              # Homebrew 패키지 및 Cask 목록
├── ideavimrc             # JetBrains IdeaVim 설정
├── .tmux.conf            # tmux 설정 (Ghostty + nvim 최적화, 한글 IME 자동 전환 훅 포함)
├── lazyvim/              # LazyVim (Neovim) 설정
│   ├── init.lua
│   ├── lazy-lock.json
│   ├── lazyvim.json      # 활성화된 LazyVim extras 목록
│   ├── stylua.toml
│   ├── .neoconf.json
│   └── lua/
│       ├── config/
│       │   ├── autocmds.lua
│       │   ├── keymaps.lua    # H/L = 줄 앞/뒤, jj = ESC 등
│       │   ├── lazy.lua
│       │   └── options.lua    # basedpyright 활성화, timeoutlen 200 등
│       └── plugins/
│           ├── bufferline.lua    # Tab/S-Tab 버퍼 이동, <leader>bj Pick
│           ├── colorscheme.lua
│           ├── dashboard.lua
│           ├── disable-animate.lua
│           ├── eslint.lua        # ESLint LSP 강화 + 저장 시 fix
│           ├── example.lua
│           ├── im-select.lua     # macism 기반 IME 자동 전환
│           ├── lualine-python.lua
│           ├── python.lua        # basedpyright + ruff + venv 자동 감지
│           └── typescript.lua    # vtsls 최적화, setContext 에러 차단
└── claude-code/          # Claude Code 설정 (SuperClaude 프레임워크)
    ├── CLAUDE.md
    ├── COMMANDS.md
    ├── FLAGS.md
    ├── PRINCIPLES.md
    ├── RULES.md
    ├── MCP.md
    ├── PERSONAS.md
    ├── ORCHESTRATOR.md
    ├── MODES.md
    ├── settings.json
    ├── .superclaude-metadata.json
    └── commands/
        └── yeirin-commit.md
```

## 복원 방법

### 1. 이 저장소 클론

```bash
git clone https://github.com/sxngt/sxngt-dev-configs.git
cd sxngt-dev-configs
```

### 2. Homebrew 패키지 설치

```bash
brew bundle --file=Brewfile
```

설치되는 핵심 도구:
- `neovim`, `tmux` — 본체
- `fd`, `ripgrep` — nvim 파일/문자열 검색 백엔드 (snacks picker 등)
- `node`, `uv` — LSP 서버 백엔드 (vtsls, eslint-lsp, basedpyright 등 Mason이 설치)
- `macism` — macOS IME 전환 (한글/영어). im-select.nvim 및 tmux pane-focus 훅에서 사용
- `ghostty` — 터미널

### 3. tmux 설정

```bash
cp .tmux.conf ~/.tmux.conf
```

Catppuccin 테마 플러그인이 필요하면:

```bash
mkdir -p ~/.config/tmux/plugins
git clone https://github.com/catppuccin/tmux.git ~/.config/tmux/plugins/catppuccin
```

### 4. LazyVim 설정

```bash
# 기존 nvim 설정이 있다면 백업
# mv ~/.config/nvim ~/.config/nvim.bak

mkdir -p ~/.config/nvim
cp -r lazyvim/. ~/.config/nvim/
```

첫 실행 시 LazyVim이 플러그인을 자동 설치. 이후:

```vim
:Lazy sync          " 플러그인 잠금 파일 기준으로 동기화
:Mason              " LSP/Formatter 도구 일괄 설치 (자동으로도 됨)
```

### 5. macOS 시스템 설정 (한글 IME 자동 전환)

`시스템 설정 → 키보드 → 텍스트 입력 → 입력 소스 → 편집` 에서:
- ✅ **자동으로 문서의 입력 소스로 전환** (Automatically switch to a document's input source) 켜기

켠 뒤 Ghostty/Terminal에서 한 번 ABC로 전환해주면, macOS가 앱별 IME를 학습해 자동 전환함.
tmux pane 단위 전환은 `.tmux.conf` 의 `pane-focus-in` 훅이 nvim pane으로 들어올 때 `macism` 으로 강제 ABC 전환.

### 6. IdeaVim 설정

```bash
cp ideavimrc ~/.ideavimrc
```

### 7. Claude Code 설정

```bash
mkdir -p ~/.claude/commands
cp claude-code/CLAUDE.md ~/.claude/
cp claude-code/COMMANDS.md ~/.claude/
cp claude-code/FLAGS.md ~/.claude/
cp claude-code/PRINCIPLES.md ~/.claude/
cp claude-code/RULES.md ~/.claude/
cp claude-code/MCP.md ~/.claude/
cp claude-code/PERSONAS.md ~/.claude/
cp claude-code/ORCHESTRATOR.md ~/.claude/
cp claude-code/MODES.md ~/.claude/
cp claude-code/settings.json ~/.claude/
cp claude-code/.superclaude-metadata.json ~/.claude/
cp claude-code/commands/yeirin-commit.md ~/.claude/commands/
```

플러그인은 설정 복원 후 Claude Code에서 재설치:

- `frontend-design@claude-code-plugins`
- `everything-claude-code@everything-claude-code`

---

## Windows (WSL + Windows Terminal) 복원

맥 설정을 WSL Ubuntu 에 맞춰 포팅한 매핑:

| macOS | Windows / WSL |
| --- | --- |
| Ghostty | Windows Terminal (Gruvbox Material Dark 스킴, D2Coding Nerd Font Mono, `Ubuntu · herdr` 기본 프로필) |
| tmux | **herdr** (`herdr/config.toml`, prefix `C-a`, `\|`/`-` 분할, hjkl, `r` 리로드). tmux 설정도 겸용으로 유지 |
| `pbcopy` | `win32yank.exe -i --crlf` (tmux 복사, nvim clipboard, `pbcopy` alias) |
| `macism` | `zenhan.exe 0` — 한국어 IME를 영문 모드로 (nvim autocmd + tmux pane-focus 훅) |
| Homebrew (neovim/node/uv/pyenv) | `~/.local/opt` tarball + uv/pyenv 설치 스크립트 |
| fd / ripgrep / fzf | apt (`fd-find` → `fd` alias) |
| IdeaVim | `%USERPROFILE%\.ideavimrc` |
| Rectangle | Windows 기본 스냅 / PowerToys FancyZones |

```bash
./windows/install-wsl.sh            # apt(sudo) + 로컬 설치 + 설정 복사
herdr integration install claude    # herdr 에이전트 상태 훅
```

herdr WSL 메모:
- `ui.host_cursor = "native"` — WSL 기본(drawn)은 한글 IME 조합창 위치가 어긋나서 native로.
- Windows Terminal은 kitty graphics 미지원 → `terminal.kitty_graphics = false`.
- 텍스트 붙여넣기는 `Ctrl+Shift+V`, 마우스 드래그 선택 = 복사.

### 한글이 겹쳐 보일 때 (2026-12-14 해결 기록)

증상: herdr 안의 Claude Code에서 한글이 1칸 간격으로 눌려 겹치고, 그 뒤에 빈칸이 남음.
굵은 글씨 구간과 입력 중인 줄에서 주로 발생하고, 같은 화면의 다른 한글은 정상.
(herdr는 한글을 2칸으로 계산하는데 Windows Terminal이 1칸 간격으로 그린 상태)

해결: Windows Terminal이 **1.18**(구버전)이었고, **1.25**로 올리고 재시작하자 사라짐.

```powershell
winget upgrade --id Microsoft.WindowsTerminal   # 이후 터미널 완전 종료 후 재실행
```

같은 재시작 때 아래 두 가지도 함께 적용돼서, 셋 중 어느 것이 결정적이었는지는 분리 확인하지 못함.
재발하면 하나씩 되돌려 가며 확인할 것.

- Windows Terminal `settings.json` 전역 옵션 `"compatibility.textMeasurement": "wcswidth"`
  (1.22+ 전용. 글자 폭 계산을 리눅스 프로그램과 맞춤. 1.18에서는 무시됨)
- herdr `experimental.reveal_hidden_cursor_for_cjk_ime = false` (macOS 입력기용 옵션이라 WSL에서는 끔)

원인이 아니었던 것: 로케일(UTF-8 정상), glibc `wcwidth`(한글 2칸 정상), 폰트(D2Coding Nerd Font Mono Regular/Bold 설치됨).

그래도 재발하면:
- 창 크기를 살짝 바꿔 전체를 다시 그리게 했을 때 사라지면 herdr의 부분 다시 그리기 문제 (herdrdev/herdr#2469 참고).
- Windows Terminal의 `Ubuntu · tmux` 프로필(`wsl.exe -d Ubuntu --cd ~ -- bash -lic "tmux new -A -s main"`)로 herdr 없이 비교.

기타: Claude Code에 클립보드 이미지 붙여넣기는 `Alt+V` (`Ctrl+V`는 Windows Terminal이 텍스트 붙여넣기로 가로챔). herdr 안에서도 동작 확인.

---

## Ubuntu (네이티브, GNOME 터미널) 복원

WSL 포팅을 네이티브 Ubuntu 24.04(GNOME, X11)에 맞춘 매핑:

| macOS / WSL | Ubuntu |
| --- | --- |
| Ghostty / Windows Terminal | GNOME 터미널 기본 프로필 (Gruvbox Material Dark, D2Coding Nerd Font, 시작 명령 = herdr) |
| `pbcopy` / `win32yank.exe` | `xclip -selection clipboard` (tmux 복사, nvim clipboard, `pbcopy` alias) |
| `macism` / `zenhan.exe` | 없음 — ibus-hangul 은 명령줄로 영문 모드 전환이 안 돼서 IME 자동 전환은 미지원 |
| Homebrew | `~/.local/opt` tarball(neovim, node) + `~/.local/bin`(uv, lazygit, herdr) + pyenv |
| fd / ripgrep / fzf / tmux | apt (`fd-find` → `~/.local/bin/fd` 링크) |

```bash
./linux/install-ubuntu.sh            # apt(sudo) + 로컬 설치 + 설정 복사 + 터미널 테마 + herdr Claude 훅
./linux/install-ubuntu.sh --no-apt   # sudo 없이 되는 부분만
```

메모:
- **폰트 설치 후에는 터미널 창을 전부 닫았다가 다시 열 것.** 이미 떠 있던 `gnome-terminal-server` 는 새 폰트를 못 찾아 가변폭 대체 글꼴로 그려서, 영문·한글 모두 2칸씩 벌어져 보인다 (2026-12-23).
- Nerd Font 는 `Mono` 변형이 아닌 기본 변형을 쓴다. `Mono` 는 한글 글리프까지 1칸 폭이라 한글 사이가 벌어진다.
- 새 터미널은 `bash -ic 'herdr; exec bash'` 로 시작한다. herdr 를 끝내면 일반 bash 로 떨어진다.
- `gh` 는 apt 버전이 오래돼서 [릴리스 tarball](https://github.com/cli/cli/releases)을 `~/.local/bin` 에 직접 넣었다.
