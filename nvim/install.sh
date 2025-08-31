#!/usr/bin/env bash
set -euo pipefail

# === 설정 (원하면 수정) ==========================
NVIM_DIR="${HOME}/.config/nvim"            # 심볼릭 링크 대상
LOCAL_BIN="${HOME}/.local/bin"             # 사용자 바이너리 PATH
MASON_PACKAGES=("clangd" "codelldb" "lua-language-server" "stylua" "shfmt")  # 기본 설치
# ================================================

echo "==> [1/7] 디렉토리 준비"
mkdir -p "${LOCAL_BIN}"
mkdir -p "$(dirname "${NVIM_DIR}")"

echo "==> [2/7] 기존 nvim 설정 백업/연결"
if [ -e "${NVIM_DIR}" ] && [ ! -L "${NVIM_DIR}" ]; then
  BK="${HOME}/.config/nvim.bak.$(date +%Y%m%d-%H%M%S)"
  mv "${NVIM_DIR}" "${BK}"
  echo "기존 nvim을 ${BK} 로 백업했습니다."
fi
ln -snf "$(pwd)" "${NVIM_DIR}"
echo "심볼릭 링크: ${NVIM_DIR} -> $(pwd)"

echo "==> [3/7] PATH에 ${LOCAL_BIN} 추가 (없으면 추가)"
add_path_line='export PATH="$HOME/.local/bin:$PATH"'
for shellrc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  if [ -f "$shellrc" ] && ! grep -Fxq "$add_path_line" "$shellrc"; then
    echo "$add_path_line" >> "$shellrc"
    echo " - $shellrc에 PATH 추가"
  fi
done
export PATH="$HOME/.local/bin:$PATH"

echo "==> [4/7] ripgrep / fzf 사용자 설치 (없을 때만, 무-sudo)"
# ripgrep (rg)
if ! command -v rg >/dev/null 2>&1; then
  echo " - ripgrep 설치 중..."
  RG_VER="13.0.0"
  ARCH="$(uname -m)"
  # musl 빌드 사용 (glibc 의존성 줄이기)
  curl -L -o /tmp/rg.tar.gz \
    "https://github.com/BurntSushi/ripgrep/releases/download/${RG_VER}/ripgrep-${RG_VER}-${ARCH}-unknown-linux-musl.tar.gz"
  tar -xzf /tmp/rg.tar.gz -C /tmp
  cp /tmp/ripgrep-*/rg "${LOCAL_BIN}/rg"
  chmod +x "${LOCAL_BIN}/rg"
  echo "   -> ${LOCAL_BIN}/rg"
else
  echo " - ripgrep 이미 있음"
fi

# fzf (선택이지만 있으면 UX↑)
if ! command -v fzf >/dev/null 2>&1; then
  echo " - fzf 설치 중..."
  if [ ! -d "${HOME}/.fzf" ]; then
    git clone --depth 1 https://github.com/junegunn/fzf.git "${HOME}/.fzf"
  fi
  "${HOME}/.fzf/install" --key-bindings --completion --no-bash --no-fish --no-zsh
  ln -snf "${HOME}/.fzf/bin/fzf" "${LOCAL_BIN}/fzf"
  echo "   -> ${LOCAL_BIN}/fzf"
else
  echo " - fzf 이미 있음"
fi

echo "==> [5/7] WSL 클립보드 설정 안내 (해당 시)"
if grep -qi microsoft /proc/version 2>/dev/null; then
  if ! command -v win32yank.exe >/dev/null 2>&1; then
    cat <<'WSLNOTE'
  ※ WSL에서 시스템 클립보드를 쓰려면 win32yank.exe가 필요합니다.
     - Windows에 win32yank.exe 설치 후 PATH 노출, 또는 WSL의 ~/.local/bin 에 복사
     - 설치 후 Neovim에서 "+y / "+p 사용 가능
WSLNOTE
  fi
fi

echo "==> [6/7] 첫 실행: lazy.nvim & 플러그인 자동 설치"
# lazy.nvim 부트스트랩 → 플러그인 동기화
nvim --headless "+Lazy! sync" "+qa" || true

echo "==> [7/7] Mason 패키지 자동 설치"
if [ ${#MASON_PACKAGES[@]} -gt 0 ]; then
  nvim --headless "+MasonInstall ${MASON_PACKAGES[*]}" "+qa" || true
fi

cat <<'DONE'

설치 완료! 🎉

이제 다음만 기억하세요:
  - nvim                : 바로 실행
  - :Mason              : LSP/툴 상태 확인/설치
  - :checkhealth        : 종합 점검
  - (WSL이면 win32yank.exe 준비 권장)

터미널 재접속하면 PATH가 갱신됩니다. (혹은 'source ~/.bashrc' / 'source ~/.zshrc')
DONE
