#!/usr/bin/env bash
# WSL(Ubuntu) 환경 복원 스크립트 — 맥 Brewfile 대응 (sudo 필요 부분은 apt만)
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p ~/.local/bin ~/.local/opt ~/.config

# 1) apt: 빌드 도구 + 검색 도구 (treesitter/Mason 에 gcc, make, unzip 필요)
sudo apt update
sudo apt install -y build-essential unzip zstd ripgrep fd-find fzf lazygit python3-venv \
  libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libffi-dev liblzma-dev tk-dev  # pyenv 빌드 의존성

# 2) 사용자 로컬 설치 (brew 대응)
NVIM_VER=$(curl -fsSL https://api.github.com/repos/neovim/neovim/releases/latest | python3 -c 'import json,sys;print(json.load(sys.stdin)["tag_name"])')
curl -fsSL "https://github.com/neovim/neovim/releases/download/$NVIM_VER/nvim-linux-x86_64.tar.gz" | { rm -rf ~/.local/opt/nvim; mkdir -p ~/.local/opt/nvim; tar xz -C ~/.local/opt/nvim --strip-components=1; }
ln -sf ~/.local/opt/nvim/bin/nvim ~/.local/bin/nvim
NODE_VER=$(curl -fsSL https://nodejs.org/dist/index.json | python3 -c 'import json,sys;print([x["version"] for x in json.load(sys.stdin) if x["lts"]][0])')
curl -fsSL "https://nodejs.org/dist/$NODE_VER/node-$NODE_VER-linux-x64.tar.xz" | { rm -rf ~/.local/opt/node; mkdir -p ~/.local/opt/node; tar xJ -C ~/.local/opt/node --strip-components=1; }
command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh -s -- --no-modify-path
command -v herdr >/dev/null || curl -fsSL https://herdr.dev/install.sh | sh
[ -d ~/.pyenv ] || { git clone --depth 1 https://github.com/pyenv/pyenv.git ~/.pyenv; git clone --depth 1 https://github.com/pyenv/pyenv-virtualenv.git ~/.pyenv/plugins/pyenv-virtualenv; }

# 3) Windows 연동 바이너리: 클립보드(pbcopy 대응), 한국어 IME 영문 전환(macism 대응)
T=$(mktemp -d)
curl -fsSL -o "$T/wy.zip" https://github.com/equalsraf/win32yank/releases/download/v0.1.1/win32yank-x64.zip
curl -fsSL -o "$T/zh.zip" https://github.com/iuchim/zenhan/releases/download/v0.0.1/zenhan.zip
python3 -m zipfile -e "$T/wy.zip" "$T/wy"; python3 -m zipfile -e "$T/zh.zip" "$T/zh"
install -m755 "$T/wy/win32yank.exe" ~/.local/bin/win32yank.exe
install -m755 "$(find "$T/zh" -path '*64*' -name zenhan.exe | head -1)" ~/.local/bin/zenhan.exe

# 4) 설정 파일
cp "$REPO/.tmux.conf" ~/.tmux.conf
[ -d ~/.config/tmux/plugins/catppuccin ] || git clone https://github.com/catppuccin/tmux.git ~/.config/tmux/plugins/catppuccin
mkdir -p ~/.config/nvim ~/.config/herdr && cp -r "$REPO/lazyvim/." ~/.config/nvim/ && cp "$REPO/herdr/config.toml" ~/.config/herdr/
WINHOME=$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")
cp "$REPO/ideavimrc" "$WINHOME/.ideavimrc"
echo "done. bashrc 블록은 README의 WSL 섹션 참고"
