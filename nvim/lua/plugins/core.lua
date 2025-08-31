-- 내 손으로 관리하는 최소 셋업 + C/C++ + Telescope + nvim-cmp + ToggleTerm
return {

	-- 1) 테마
	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		opts = { style = "night" },
		config = function(_, opts)
			require("tokyonight").setup(opts)
			vim.cmd.colorscheme("tokyonight")
		end,
	},

	-- 2) 상태줄
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			options = {
				theme = "auto",
				globalstatus = true,
				section_separators = "",
				component_separators = "",
			},
		},
		config = function(_, opts)
			require("lualine").setup(opts)
		end,
	},

	-- 3) Treesitter
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		opts = {
			ensure_installed = {
				"lua",
				"vim",
				"bash",
				"markdown",
				"json",
				"c",
				"cpp",
				"cmake",
				"make",
			},
			highlight = { enable = true },
			indent = {
				enable = true,
				disable = { "c", "cpp" },
			},
			auto_install = true,
			sync_install = false,
		},
		config = function(_, opts)
			require("nvim-treesitter.configs").setup(opts)
		end,
	},

	-- 4) LSP: mason + mason-lspconfig + lspconfig (lua_ls, clangd)
	{
		"williamboman/mason.nvim",
		opts = { ui = { border = "rounded" } },
		config = function(_, opts)
			require("mason").setup(opts)
		end,
	},

	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim", "neovim/nvim-lspconfig" },
		opts = { ensure_installed = { "lua_ls", "clangd" } },
		config = function(_, opts)
			require("mason-lspconfig").setup(opts)
		end,
	},

	{
		"neovim/nvim-lspconfig",
		config = function()
			local lsp = require("lspconfig")
			local uv = vim.uv or vim.loop

			-- 공통 진단 표기
			vim.diagnostic.config({
				virtual_text = false,
				signs = true,
				underline = true,
				update_in_insert = false,
				severity_sort = true,
				float = { border = "rounded" },
			})

			-- nvim-cmp capabilities (있으면 쓰고, 없으면 기본)
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			local ok_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
			if ok_cmp then
				capabilities = cmp_lsp.default_capabilities(capabilities)
			end

			-- Lua
			lsp.lua_ls.setup({
				capabilities = capabilities,
				settings = {
					Lua = {
						diagnostics = { globals = { "vim" } },
						workspace = { checkThirdParty = false },
					},
				},
			})

			-- C/C++ (clangd)
			local function root_dir_for(bufnr)
				local fname = vim.api.nvim_buf_get_name(bufnr or 0)
				local hit = vim.fs.find(
					{ "compile_commands.json", ".clangd", ".clang-tidy", ".git" },
					{ upward = true, path = fname }
				)[1]
				return hit and vim.fs.dirname(hit) or uv.cwd()
			end

			lsp.clangd.setup({
				capabilities = capabilities,
				cmd = {
					"clangd",
					"--background-index",
					"--clang-tidy",
					"--suggest-missing-includes",
				},
				on_new_config = function(config, root_dir)
					local function add(dir)
						if uv.fs_stat(dir .. "/compile_commands.json") then
							table.insert(config.cmd, "--compile-commands-dir=" .. dir)
							return true
						end
					end
					for _, dir in ipairs({
						root_dir,
						root_dir .. "/build",
						root_dir .. "/build-debug",
						root_dir .. "/build-release",
					}) do
						if add(dir) then
							break
						end
					end
				end,
				root_dir = function(fname)
					return root_dir_for(vim.fn.bufnr(fname))
				end,
			})
		end,
	},

	-- 5) Formatter: Conform (C/C++은 LSP fallback로 포맷)
	{
		"stevearc/conform.nvim",
		opts = {
			format_on_save = function(bufnr)
				local ft = vim.bo[bufnr].filetype
				if ft == "c" or ft == "cpp" then
					return
				end
				return { timeout_ms = 500, lsp_fallback = true }
			end,
			formatters_by_ft = {
				lua = { "stylua" },
				json = { "jq" },
				-- c/cpp는 비워두면 LSP(clangd) 포맷으로 폴백
				c = {},
				cpp = {},
			},
		},
		config = function(_, opts)
			require("conform").setup(opts)
		end,
	},

	-- 6) Linter: 도구 없으면 조용히 스킵(ENOENT 방지)
	{
		"mfussenegger/nvim-lint",
		config = function()
			local lint = require("lint")
			local function has(cmd)
				return vim.fn.executable(cmd) == 1
			end

			local function pick_linters(_)
				if has("clang-tidy") then
					return { "clangtidy" }
				end
				if has("cppcheck") then
					return { "cppcheck" }
				end
				return {}
			end

			lint.linters_by_ft = lint.linters_by_ft or {}
			vim.api.nvim_create_user_command("LintNow", function()
				lint.try_lint()
			end, {})
			vim.keymap.set("n", "<leader>ll", function()
				lint.try_lint()
			end, { desc = "Run Lint (nvim-lint)" })

			local grp = vim.api.nvim_create_augroup("CCppLint", { clear = true })
			vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter" }, {
				group = grp,
				pattern = { "*.c", "*.h", "*.cpp", "*.hpp", "*.cc", "*.hh" },
				callback = function(args)
					local ft = vim.bo[args.buf].filetype
					if ft ~= "c" and ft ~= "cpp" then
						return
					end
					local chosen = pick_linters(args.buf)
					if #chosen == 0 then
						return
					end
					lint.linters_by_ft[ft] = chosen
					lint.try_lint()
				end,
			})
		end,
	},

	-- 7) (선택) 디버깅: nvim-dap + codelldb
	{
		"jay-babu/mason-nvim-dap.nvim",
		dependencies = { "mfussenegger/nvim-dap" },
		opts = { ensure_installed = { "codelldb" }, handlers = {} },
		config = function(_, opts)
			require("mason-nvim-dap").setup(opts)
		end,
	},
	{
		"mfussenegger/nvim-dap",
		config = function()
			local dap = require("dap")
			local mason = vim.fn.stdpath("data") .. "/mason"
			local adapter = mason .. "/bin/codelldb"
			if (vim.uv or vim.loop).fs_stat(adapter) then
				dap.adapters.codelldb = {
					type = "server",
					port = "${port}",
					executable = { command = adapter, args = { "--port", "${port}" } },
				}
				dap.configurations.c = {
					{
						name = "Launch (codelldb)",
						type = "codelldb",
						request = "launch",
						program = function()
							return vim.fn.input("Executable path: ", vim.fn.getcwd() .. "/build/", "file")
						end,
						cwd = "${workspaceFolder}",
						stopOnEntry = false,
					},
				}
				dap.configurations.cpp = dap.configurations.c
			end
			local map, o = vim.keymap.set, { noremap = true, silent = true }
			map("n", "<F5>", function()
				dap.continue()
			end, o)
			map("n", "<F10>", function()
				dap.step_over()
			end, o)
			map("n", "<F11>", function()
				dap.step_into()
			end, o)
			map("n", "<F12>", function()
				dap.step_out()
			end, o)
			map("n", "<leader>db", function()
				dap.toggle_breakpoint()
			end, o)
		end,
	},

	-- 8) nvim-tree
	{
		"nvim-tree/nvim-tree.lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("nvim-tree").setup({
				view = { width = 30 },
				renderer = { group_empty = true },
				filters = { dotfiles = false },
			})
			-- 단축키
			vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file explorer" })
		end,
	},

	-- 9) nvim-cmp (자동완성)
	{
		"hrsh7th/nvim-cmp",
		dependencies = {
			"L3MON4D3/LuaSnip",
			"saadparwaiz1/cmp_luasnip",
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"rafamadriz/friendly-snippets",
		},
		config = function()
			local cmp = require("cmp")
			local luasnip = require("luasnip")
			require("luasnip.loaders.from_vscode").lazy_load()

			cmp.setup({
				snippet = {
					expand = function(args)
						luasnip.lsp_expand(args.body)
					end,
				},
				mapping = cmp.mapping.preset.insert({
					["<C-b>"] = cmp.mapping.scroll_docs(-4),
					["<C-f>"] = cmp.mapping.scroll_docs(4),
					["<C-Space>"] = cmp.mapping.complete(),
					["<C-e>"] = cmp.mapping.abort(),
					["<CR>"] = cmp.mapping.confirm({ select = true }),
					["<C-j>"] = cmp.mapping.select_next_item(),
					["<C-k>"] = cmp.mapping.select_prev_item(),
					["<Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.confirm({ select = true })
							-- cmp.select_next_item()
						elseif luasnip.expand_or_jumpable() then
							luasnip.expand_or_jump()
						elseif package.loaded["tabout"] then
							-- tabout.nvim이 로드되어 있으면 블록 밖으로 탈출
							vim.api.nvim_feedkeys(
								vim.api.nvim_replace_termcodes("<Plug>(Tabout)", true, true, true),
								"i",
								true
							)
						else
							fallback()
						end
					end, { "i", "s" }),

					["<S-Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_prev_item()
						elseif luasnip.jumpable(-1) then
							luasnip.jump(-1)
						elseif package.loaded["tabout"] then
							vim.api.nvim_feedkeys(
								vim.api.nvim_replace_termcodes("<Plug>(TaboutBack)", true, true, true),
								"i",
								true
							)
						else
							fallback()
						end
					end, { "i", "s" }),
				}),
				sources = cmp.config.sources({
					{ name = "nvim_lsp" },
					{ name = "path" },
					{ name = "buffer" },
					{ name = "luasnip" },
				}),
				window = {
					completion = cmp.config.window.bordered(),
					documentation = cmp.config.window.bordered(),
				},
			})
		end,
	},

	-- 10) ToggleTerm (토글 터미널 + 커맨드 헬퍼)
	{
		"akinsho/toggleterm.nvim",
		version = "*",
		config = function()
			require("toggleterm").setup({
				size = 14,
				open_mapping = [[<C-\>]],
				shade_terminals = true,
				direction = "float",
				float_opts = { border = "rounded" },
			})

			local Terminal = require("toggleterm.terminal").Terminal
			local runner = Terminal:new({ hidden = true, direction = "float" })
			local last_cmd = nil
			local function TermRun(cmd)
				if not cmd or cmd == "" then
					return
				end
				last_cmd = cmd
				runner:open()
				runner:send(cmd .. "\r")
			end

			vim.api.nvim_create_user_command("TermRun", function()
				vim.ui.input({ prompt = "Shell command: " }, function(input)
					TermRun(input)
				end)
			end, {})

			vim.api.nvim_create_user_command("TermHere", function()
				local file = vim.fn.expand("%:p")
				local dir = vim.fn.fnamemodify(file, ":h")
				TermRun("cd " .. vim.fn.shellescape(dir))
			end, {})

			vim.keymap.set("n", "<leader>to", "<cmd>ToggleTerm direction=float<cr>", { desc = "Terminal (float)" })
			vim.keymap.set(
				"n",
				"<leader>ts",
				"<cmd>ToggleTerm size=12 direction=horizontal<cr>",
				{ desc = "Terminal (split)" }
			)
			vim.keymap.set(
				"n",
				"<leader>tv",
				"<cmd>ToggleTerm size=60 direction=vertical<cr>",
				{ desc = "Terminal (vsplit)" }
			)
			vim.keymap.set("n", "<leader>tr", function()
				if last_cmd then
					TermRun(last_cmd)
				else
					vim.cmd("TermRun")
				end
			end, { desc = "Run last terminal command" })
		end,
	},

	-- 버퍼 탭라인 (bufferline)
	{
		"akinsho/bufferline.nvim",
		version = "*",
		dependencies = "nvim-tree/nvim-web-devicons",
		config = function()
			require("bufferline").setup({
				options = {
					diagnostics = "nvim_lsp", -- 에러/경고 표시
					separator_style = "slant", -- "slant", "thick", "thin" 가능
					show_buffer_close_icons = false,
					show_close_icon = false,
					always_show_bufferline = true,
				},
			})

			-- 버퍼 이동/관리 키맵
			vim.keymap.set("n", "<S-l>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next buffer" })
			vim.keymap.set("n", "<S-h>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Prev buffer" })
			vim.keymap.set("n", "<leader>bp", "<cmd>BufferLinePick<cr>", { desc = "Pick buffer" })
			vim.keymap.set("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Close buffer" })
		end,
	},

	-- 11) fzf-lua (Telescope 대체: 빠른 퍼지 검색)
	{
		"ibhagwan/fzf-lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local fzf = require("fzf-lua")
			fzf.setup({
				-- 창/미리보기 옵션: bat, delta 등이 있으면 자동 활용, 없으면 기본값으로 동작
				winopts = { preview = { default = "builtin" } },
				fzf_opts = { ["--layout"] = "reverse-list" }, -- 프롬프트를 위로
				-- 원하면 여기서 keymap, 색상 등 더 커스터마이즈 가능
			})

			-- 🔑 키맵 (Telescope와 동일 키로 매핑)
			local map, o = vim.keymap.set, { noremap = true, silent = true }
			map("n", "<leader>ff", fzf.files, vim.tbl_extend("force", o, { desc = "Find files (fzf-lua)" }))
			map("n", "<leader>fg", fzf.live_grep, vim.tbl_extend("force", o, { desc = "Live grep (rg)" }))
			map("n", "<leader>fb", fzf.buffers, vim.tbl_extend("force", o, { desc = "Buffers" }))
			map("n", "<leader>fh", fzf.help_tags, vim.tbl_extend("force", o, { desc = "Help" }))
			map("n", "<leader>fo", fzf.oldfiles, vim.tbl_extend("force", o, { desc = "Recent files" }))
			map("n", "<leader>fs", fzf.grep_cword, vim.tbl_extend("force", o, { desc = "Grep word under cursor" }))
		end,
	},
	-- (선택) Git 변경 표식
	-- { "lewis6991/gitsigns.nvim", opts = {}, config = function(_, opts) require("gitsigns").setup(opts) end },
	--
	-- 12) Comment toggle
	{
		"numToStr/Comment.nvim",
		config = function()
			local api = require("Comment.api")

			require("Comment").setup()

			-- Normal 모드: 현재 줄 토글
			vim.keymap.set("n", "<C-_>", api.toggle.linewise.current, { desc = "Toggle comment (line)" })

			-- Visual 모드: 선택한 영역 토글
			local esc = vim.api.nvim_replace_termcodes("<ESC>", true, false, true)
			vim.keymap.set("x", "<C-_>", function()
				vim.api.nvim_feedkeys(esc, "nx", false)
				api.toggle.linewise(vim.fn.visualmode())
			end, { desc = "Toggle comment (visual)" })
		end,
	},

	-- 42header (42 과제용 파일 헤더 자동 생성)
	{
		"42Paris/42header",
		keys = {
			{ "<F1>", "<cmd>Stdheader<CR>", desc = "Insert 42 header" },
		},
		cmd = { "Stdheader" },
		config = function()
			-- 42 계정 정보
			vim.g.user42 = "seokson" -- ✅ 본인 intra 아이디
			vim.g.mail42 = "seokson@student.42gyeongsan.kr" -- ✅ 본인 intra 메일

			-- 저장 시 Updated 필드 자동 갱신
			vim.api.nvim_create_autocmd("BufWritePre", {
				pattern = { "*.c", "*.h", "*.cpp", "*.hpp" },
				command = "Stdheader",
			})
		end,
	},

	-- 괄호 pair 자동 추가
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		dependencies = { "hrsh7th/nvim-cmp" },
		config = function()
			local npairs = require("nvim-autopairs")
			npairs.setup({})

			-- nvim-cmp 연동
			local cmp_autopairs = require("nvim-autopairs.completion.cmp")
			local cmp = require("cmp")
			cmp.event:on("conform_done", cmp_autopairs.on_confirm_done())
		end,
	},

	-- tabout
	{
		"abecodes/tabout.nvim",
		dependencies = { "nvim-treesitter/nvim-treesitter" }, -- treesitter 필요
		config = function()
			require("tabout").setup({
				tabkey = "<Tab>", -- Tab으로 빠져나가기
				backwards_tabkey = "<S-Tab>", -- Shift+Tab으로 뒤로
				act_as_tab = true, -- 일반 탭처럼도 동작
				act_as_shift_tab = false,
				enable_backwards = true,
				completion = false, -- nvim-cmp와 별도 연동 원하면 true
				ignore_beginning = true,
				exclude = {},
			})
		end,
	},
}
