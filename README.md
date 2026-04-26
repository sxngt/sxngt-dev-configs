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
