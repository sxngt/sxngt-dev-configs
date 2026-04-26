-- ~/.config/nvim/lua/plugins/eslint.lua
-- LazyVim의 linting.eslint extra 위에 얹는 범용 안정화 레이어.
-- 핵심 목표:
--   1) flat config (eslint.config.{js,mjs,cjs,ts,mts,cts}) + 레거시 (.eslintrc.*) 모두 확실히 인식
--   2) monorepo / 하위 패키지에서도 가장 가까운 config로 린트
--   3) 포매팅은 prettier, 린트/autofix만 eslint — 둘이 치고받지 않게 분리
--   4) 저장 시 eslint --fix 자동 적용 (버퍼 단위 토글 가능: `:let b:disable_eslint_fix=1`)
--   5) 자주 쓰는 의존성은 Mason으로 자동 설치
--
-- 키맵 (eslint가 버퍼에 attach된 경우에만 활성):
--   <leader>cE : ESLint Fix All (현재 버퍼)
--   <leader>cR : ESLint LSP 재시작

-- LazyVim 기본값: eslint LSP를 포매터로 등록 → prettier와 포매터 우선순위가 꼬임.
-- 포매팅은 prettier가 담당하고, eslint는 린트/autofix만 맡도록 분리.
vim.g.lazyvim_eslint_auto_format = false

return {
  -- ESLint LSP 설정 강화
  {
    "neovim/nvim-lspconfig",
    opts = {
      ---@type table<string, vim.lsp.Config>
      servers = {
        eslint = {
          filetypes = {
            "javascript",
            "javascriptreact",
            "javascript.jsx",
            "typescript",
            "typescriptreact",
            "typescript.tsx",
            "vue",
            "svelte",
            "astro",
          },
          settings = {
            -- monorepo 하위 폴더의 config도 잘 찾도록
            workingDirectories = { mode = "auto" },
            -- ESLint 9 flat config은 파일명(eslint.config.{js,mjs,cjs,ts})으로 자동 감지됨.
            -- experimental.useFlatConfig는 eslint-lsp v3+에서 deprecated → 제거.
            run = "onType",
            -- 포맷은 prettier에 위임
            format = false,
            -- 저장 시 code action은 직접 핸들 (아래 on_attach)
            codeActionOnSave = { enable = false, mode = "all" },
            problems = { shortenToSingleLine = false },
          },
        },
      },
      setup = {
        eslint = function()
          -- LazyVim.lsp.on_attach 은 deprecated → Snacks.util.lsp.on 사용
          Snacks.util.lsp.on({ name = "eslint" }, function(bufnr, _client)
            -- 저장 시 eslint --fix (버퍼 로컬 토글: :let b:disable_eslint_fix=1)
            vim.api.nvim_create_autocmd("BufWritePre", {
              buffer = bufnr,
              group = vim.api.nvim_create_augroup("eslint_fix_on_save_" .. bufnr, { clear = true }),
              callback = function()
                if vim.b[bufnr].disable_eslint_fix == 1 then
                  return
                end
                pcall(vim.cmd, "LspEslintFixAll")
              end,
              desc = "eslint: fix all on save",
            })

            -- 버퍼 로컬 키맵
            local map = function(lhs, rhs, desc)
              vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
            end
            map("<leader>cE", "<cmd>LspEslintFixAll<cr>", "ESLint: Fix All")
            map("<leader>cR", function()
              vim.cmd("LspRestart eslint")
              vim.notify("ESLint LSP 재시작", vim.log.levels.INFO)
            end, "ESLint: Restart LSP")
          end)
        end,
      },
    },
  },

  -- Mason: eslint LSP + prettier daemon 자동 설치
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "eslint-lsp", -- vscode-eslint-language-server
        "prettierd", -- 빠른 prettier daemon
      })
    end,
  },

  -- conform.nvim: JS/TS 계열은 prettier(d)로 포매팅
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      local prettier_fts = {
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
        "vue",
        "svelte",
        "astro",
        "css",
        "scss",
        "less",
        "html",
        "json",
        "jsonc",
        "yaml",
        "markdown",
        "markdown.mdx",
        "graphql",
      }
      for _, ft in ipairs(prettier_fts) do
        opts.formatters_by_ft[ft] = opts.formatters_by_ft[ft]
          or { "prettierd", "prettier", stop_after_first = true }
      end
    end,
  },
}
