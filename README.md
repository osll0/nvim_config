# My Neovim Config

> 최소한의 플러그인만 직접 관리하는 C/C++ 중심 Neovim 환경  

---

## 📦 포함된 플러그인
- **테마**: [tokyonight.nvim](https://github.com/folke/tokyonight.nvim)  
- **상태줄**: [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)  
- **문법 파싱/하이라이트**: [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)  
- **LSP 관리**: [mason.nvim](https://github.com/williamboman/mason.nvim), [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)  
- **포맷터**: [conform.nvim](https://github.com/stevearc/conform.nvim)  
- **린터**: [nvim-lint](https://github.com/mfussenegger/nvim-lint)  
- **디버깅**: [nvim-dap](https://github.com/mfussenegger/nvim-dap) + codelldb  
- **파일 탐색기**: [nvim-tree](https://github.com/nvim-tree/nvim-tree.lua)  
- **자동완성**: [nvim-cmp](https://github.com/hrsh7th/nvim-cmp) + luasnip  
- **터미널**: [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim)  
- **탭라인**: [bufferline.nvim](https://github.com/akinsho/bufferline.nvim)  
- **검색**: [fzf-lua](https://github.com/ibhagwan/fzf-lua)  
- **주석 토글**: [Comment.nvim](https://github.com/numToStr/Comment.nvim)  
- **42 Header**: [42header](https://github.com/42Paris/42header)  
- **괄호 자동완성**: [nvim-autopairs](https://github.com/windwp/nvim-autopairs)  
- **Tabout**: [tabout.nvim](https://github.com/abecodes/tabout.nvim)  

---

## 🚀 설치 방법
```bash
git clone https://github.com/<YOUR_NAME>/<YOUR_REPO>.git ~/.config/nvim
cd ~/.config/nvim
# 첫 실행 시 lazy.nvim이 자동 설치됨
nvim
```

## ⌨️ 키맵 전체 요약
### 📂 파일 관리
| 키            | 동작                             |
| ------------ | ------------------------------ |
| `<leader>e`  | 파일 탐색기 (nvim-tree)             |
| `<leader>ff` | 파일 검색 (fzf-lua)                |
| `<leader>fg` | 문자열 검색 (live grep, ripgrep 필요) |
| `<leader>fb` | 열려있는 버퍼 검색                     |
| `<leader>fh` | 도움말 검색                         |
| `<leader>fo` | 최근 열었던 파일 목록                   |
| `<leader>fs` | 현재 커서 단어 검색                    |

### 📑 버퍼 & 탭
| 키            | 동작                     |
| ------------ | ---------------------- |
| `<S-l>`      | 다음 버퍼                  |
| `<S-h>`      | 이전 버퍼                  |
| `<leader>bp` | 버퍼 선택 (BufferLinePick) |
| `<leader>bd` | 버퍼 닫기                  |

### ⚙️ LSP
| 키            | 동작                  |
| ------------ | ------------------- |
| `gd`         | 정의로 이동              |
| `gr`         | 참조 검색               |
| `K`          | 문서(hover) 보기        |
| `<leader>rn` | 변수/함수 이름 변경         |
| `<leader>ca` | 코드 액션               |
| `[d`         | 이전 진단(에러/경고)        |
| `]d`         | 다음 진단(에러/경고)        |
| `<leader>e`  | 진단 floating 창 열기    |
| `<leader>q`  | Quickfix 리스트에 진단 추가 |

### 🖥️ 터미널
| 키            | 동작              |
| ------------ | --------------- |
| `<C-\>`      | 터미널 열기/닫기       |
| `<leader>to` | float 터미널 열기    |
| `<leader>ts` | split 터미널 열기    |
| `<leader>tv` | vertical 터미널 열기 |
| `<leader>tr` | 마지막 실행 명령 다시 실행 |
| `:TermRun`   | 명령어 입력 후 실행     |
| `:TermHere`  | 현재 파일 위치로 이동    |

### 💬 주석 & 코드
| 키                | 동작          |
| ---------------- | ----------- |
| `<C-/>`          | 현재 줄 주석 토글  |
| `<C-/>` (비주얼 모드) | 선택 영역 주석 토글 |

### 🧑‍💻 42 헤더
| 키      | 동작                  |
| ------ | ------------------- |
| `<F1>` | 42 헤더 삽입            |
| 저장     | `Updated:` 필드 자동 갱신 |

### 🔧 일반
| 키            | 동작                  |
| ------------ | ------------------- |
| `<leader>w`  | 파일 저장               |
| `<leader>q`  | Neovim 종료           |
| `<leader>ll` | Lint 실행 (nvim-lint) |

## 📋 요구사항

- ripgrep (rg) : fzf-lua 검색용

- fzf : fzf-lua 실행용

- gcc/clang : C 컴파일러 (clangd 필요)

- WSL → win32yank.exe 설치하면 클립보드 동작
