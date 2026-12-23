#!/usr/bin/env bash
# 네이티브 Ubuntu(GNOME, X11) 환경 복원 스크립트 — 맥 Brewfile / windows/install-wsl.sh 대응
#   ./linux/install-ubuntu.sh           # 전부 (apt는 sudo 비밀번호 필요)
#   ./linux/install-ubuntu.sh --no-apt  # sudo 없이 되는 것만 (로컬 설치 + 설정 복사 + 터미널 테마)
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
APT=1; [ "${1:-}" = "--no-apt" ] && APT=0
mkdir -p ~/.local/bin ~/.local/opt ~/.local/share/fonts ~/.config
export PATH="$HOME/.local/bin:$PATH"

# 1) apt: 빌드 도구(treesitter/Mason 에 gcc, make 필요) + tmux + 검색 도구 + 클립보드(pbcopy 대응) + pyenv 빌드 의존성
APT_PKGS="build-essential unzip zstd tmux xclip ripgrep fd-find fzf python3-venv \
  libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libffi-dev liblzma-dev tk-dev"
if [ "$APT" = 1 ]; then
  sudo apt update
  # shellcheck disable=SC2086
  sudo apt install -y $APT_PKGS
fi
# Ubuntu 의 fd 는 fdfind 라는 이름으로 설치됨
command -v fdfind >/dev/null && ln -sf "$(command -v fdfind)" ~/.local/bin/fd

# 2) 사용자 로컬 설치 (brew 대응)
latest() { curl -fsSL "https://api.github.com/repos/$1/releases/latest" | python3 -c 'import json,sys;print(json.load(sys.stdin)["tag_name"])'; }
NVIM_VER=$(latest neovim/neovim)
curl -fsSL "https://github.com/neovim/neovim/releases/download/$NVIM_VER/nvim-linux-x86_64.tar.gz" | { rm -rf ~/.local/opt/nvim; mkdir -p ~/.local/opt/nvim; tar xz -C ~/.local/opt/nvim --strip-components=1; }
ln -sf ~/.local/opt/nvim/bin/nvim ~/.local/bin/nvim
NODE_VER=$(curl -fsSL https://nodejs.org/dist/index.json | python3 -c 'import json,sys;print([x["version"] for x in json.load(sys.stdin) if x["lts"]][0])')
curl -fsSL "https://nodejs.org/dist/$NODE_VER/node-$NODE_VER-linux-x64.tar.xz" | { rm -rf ~/.local/opt/node; mkdir -p ~/.local/opt/node; tar xJ -C ~/.local/opt/node --strip-components=1; }
LG_VER=$(latest jesseduffield/lazygit)   # Ubuntu 24.04 apt 에는 lazygit 없음
curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/$LG_VER/lazygit_${LG_VER#v}_linux_x86_64.tar.gz" | tar xz -C ~/.local/bin lazygit
command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
command -v herdr >/dev/null || curl -fsSL https://herdr.dev/install.sh | sh
[ -d ~/.pyenv ] || { git clone --depth 1 https://github.com/pyenv/pyenv.git ~/.pyenv; git clone --depth 1 https://github.com/pyenv/pyenv-virtualenv.git ~/.pyenv/plugins/pyenv-virtualenv; }

# 3) 폰트: D2Coding Nerd Font (맥/Windows Terminal 과 동일)
if ! fc-list | grep -qi 'D2Coding.*Nerd'; then
  mkdir -p ~/.local/share/fonts/D2CodingNerd
  curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/D2Coding.tar.xz | tar xJ -C ~/.local/share/fonts/D2CodingNerd
  fc-cache -f
fi

# 4) 설정 파일
cp "$REPO/.tmux.conf" ~/.tmux.conf
[ -d ~/.config/tmux/plugins/catppuccin ] || git clone https://github.com/catppuccin/tmux.git ~/.config/tmux/plugins/catppuccin
mkdir -p ~/.config/nvim ~/.config/herdr && cp -r "$REPO/lazyvim/." ~/.config/nvim/ && cp "$REPO/herdr/config.toml" ~/.config/herdr/
cp "$REPO/ideavimrc" ~/.ideavimrc

# 5) bashrc 블록 (한 번만 추가)
if ! grep -q 'sxngt-dev-configs' ~/.bashrc; then
  cat >> ~/.bashrc <<'EOF'

# >>> sxngt-dev-configs >>>
export PATH="$HOME/.local/bin:$HOME/.local/opt/node/bin:$PATH"
export EDITOR=nvim
if [ -d "$HOME/.pyenv" ]; then
  export PYENV_ROOT="$HOME/.pyenv"
  export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init - bash)"
  eval "$(pyenv virtualenv-init -)"
fi
command -v xclip >/dev/null && alias pbcopy='xclip -selection clipboard' && alias pbpaste='xclip -selection clipboard -o'
alias vi=nvim vim=nvim lg=lazygit
# <<< sxngt-dev-configs <<<
EOF
fi

# 6) GNOME 터미널: Ghostty/Windows Terminal 과 같은 Gruvbox Material Dark + D2Coding Nerd Font
if command -v gsettings >/dev/null && gsettings list-schemas | grep -q '^org.gnome.Terminal.ProfilesList$'; then
  PID=$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")
  P="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$PID/"
  gsettings set "$P" use-system-font false
  # 'Mono' 변형은 한글까지 1칸 폭으로 줄여 놓아서 글자 사이가 벌어져 보임 → Mono/Propo 가 아닌 기본 변형 사용
  FONT=$(fc-list : family | grep -i 'D2.*Nerd Font$' | head -1)   # 릴리스마다 패밀리명이 달라서 조회
  [ -n "$FONT" ] && gsettings set "$P" font "$FONT 12"
  # WSL 의 'Ubuntu · herdr' 기본 프로필 대응: 새 터미널은 herdr 로 시작 (herdr 종료/실패 시 bash 로 떨어짐)
  gsettings set "$P" custom-command "bash -ic 'herdr; exec bash'"
  gsettings set "$P" use-custom-command true
  gsettings set "$P" use-theme-colors false
  gsettings set "$P" background-color '#282828'
  gsettings set "$P" foreground-color '#d4be98'
  gsettings set "$P" bold-is-bright false
  gsettings set "$P" palette "['#3c3836','#ea6962','#a9b665','#d8a657','#7daea3','#d3869b','#89b482','#d4be98','#7c6f64','#ea6962','#a9b665','#d8a657','#7daea3','#d3869b','#89b482','#ddc7a1']"
fi

[ -d ~/.claude ] && herdr integration install claude   # herdr 에이전트 상태 훅

echo "done. 터미널 창을 전부 닫았다가 다시 열 것 (새 폰트는 재시작한 터미널에서만 보임)"
[ "$APT" = 1 ] || echo "apt 패키지는 건너뜀 → sudo apt update && sudo apt install -y $(echo $APT_PKGS)"
