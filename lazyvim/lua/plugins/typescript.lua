-- ~/.config/nvim/lua/plugins/typescript.lua
-- LazyVim의 extras.lang.typescript (vtsls + ts-autotag) 위에 얹는 최적화 레이어
return {
  -- vtsls: inlay hints 강화 + 파일 이동 시 import 자동 갱신 + JSX/TSX 자동완성 개선
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        vtsls = {
          settings = {
            typescript = {
              updateImportsOnFileMove = { enabled = "always" },
              suggest = { completeFunctionCalls = true },
              preferences = {
                importModuleSpecifier = "shortest",
                preferTypeOnlyAutoImports = true,
              },
              inlayHints = {
                enumMemberValues = { enabled = true },
                functionLikeReturnTypes = { enabled = true },
                parameterNames = { enabled = "literals" },
                parameterTypes = { enabled = true },
                propertyDeclarationTypes = { enabled = true },
                variableTypes = { enabled = false },
              },
              -- 큰 monorepo/Next.js 프로젝트에서 tsserver OOM 방지
              tsserver = {
                maxTsServerMemory = 8192,
              },
            },
            javascript = {
              updateImportsOnFileMove = { enabled = "always" },
              suggest = { completeFunctionCalls = true },
              inlayHints = {
                enumMemberValues = { enabled = true },
                functionLikeReturnTypes = { enabled = true },
                parameterNames = { enabled = "literals" },
                parameterTypes = { enabled = true },
                propertyDeclarationTypes = { enabled = true },
                variableTypes = { enabled = false },
              },
            },
            vtsls = {
              enableMoveToFileCodeAction = true,
              autoUseWorkspaceTsdk = true,
              experimental = {
                completion = { enableServerSideFuzzyMatch = true },
              },
            },
          },
        },
      },
      setup = {
        vtsls = function()
          -- vtsls는 VSCode 전용 커맨드(setContext 등)를 발행함.
          -- nvim LSP 클라이언트엔 핸들러가 없어 "Command setContext not found" 에러가 쏟아지고,
          -- 심하면 handler 예외로 TSServer가 SIGTERM되는 경우도 있음 → no-op으로 삼켜줌.
          Snacks.util.lsp.on({ name = "vtsls" }, function(_, client)
            local noop = function() end
            client.commands["setContext"] = noop
            client.commands["_typescript.setContext"] = noop
            client.commands["_typescript.configurePlugin"] = noop
          end)
        end,
      },
    },
  },

  -- TypeScript 에러를 읽기 쉽게 번역 (TS2322 같은 코드를 사람 말로)
  {
    "dmmulroy/ts-error-translator.nvim",
    ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
    opts = {},
  },

  -- package.json에 최신/현재 버전 표시 + 업데이트 액션
  {
    "vuki656/package-info.nvim",
    dependencies = "MunifTanjim/nui.nvim",
    event = { "BufRead package.json" },
    opts = {
      package_manager = "pnpm", -- 프로젝트에 맞춰 자동 감지하지만 기본값
      hide_up_to_date = true,
    },
    keys = {
      { "<leader>ns", "<cmd>lua require('package-info').show()<cr>", desc = "Show Package Versions" },
      { "<leader>nc", "<cmd>lua require('package-info').change_version()<cr>", desc = "Change Package Version" },
      { "<leader>nu", "<cmd>lua require('package-info').update()<cr>", desc = "Update Package" },
      { "<leader>nd", "<cmd>lua require('package-info').delete()<cr>", desc = "Delete Package" },
    },
  },

  -- 문자열에 ${...} 입력 시 자동으로 backtick 템플릿 리터럴로 변환
  {
    "axelvc/template-string.nvim",
    ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
    opts = {
      filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
      remove_template_string = true,
    },
  },

  -- Treesitter: jsdoc 파서 추가 (TS/JSDoc 주석 하이라이트용)
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "jsdoc" })
    end,
  },

  -- Mason: TS 관련 디버거 (prettier/eslint는 별도 extras가 담당)
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "js-debug-adapter",
      })
    end,
  },
}
