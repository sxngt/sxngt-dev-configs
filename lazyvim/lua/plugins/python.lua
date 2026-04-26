-- ~/.config/nvim/lua/plugins/python.lua
-- LazyVim의 extras.lang.python (basedpyright + ruff + venv-selector) 위에 얹는 최적화 레이어.
-- 핵심:
--   1) cwd부터 상위로 올라가며 .venv/venv 자동 감지 → uv workspace 루트에서도 동작
--   2) basedpyright 진단/추론 설정 (strict 대신 standard, 실사용에 맞춤)
--   3) ruff는 linting + format + organize imports 전담 (hover는 basedpyright가 담당)
return {
  -- basedpyright: pyright 드롭인 대체. 더 빠르고 추론 강하고 오픈소스 유지
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        basedpyright = {
          before_init = function(_, config)
            -- cwd부터 상위로 올라가며 .venv / venv 탐색 (uv workspace 루트 대응)
            local dir = config.root_dir or vim.fn.getcwd()
            while dir and dir ~= "/" do
              for _, name in ipairs({ ".venv", "venv" }) do
                local py = dir .. "/" .. name .. "/bin/python"
                if vim.fn.executable(py) == 1 then
                  config.settings = config.settings or {}
                  config.settings.python = config.settings.python or {}
                  config.settings.python.pythonPath = py
                  return
                end
              end
              dir = vim.fn.fnamemodify(dir, ":h")
            end
          end,
          settings = {
            basedpyright = {
              -- "strict"는 기존 코드베이스에 경고 폭탄 → standard가 현실적
              analysis = {
                typeCheckingMode = "standard",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "openFilesOnly",
                autoImportCompletions = true,
                -- basedpyright 고유 규칙 중 잡음 큰 것 완화
                diagnosticSeverityOverrides = {
                  reportUnusedCallResult = "none",
                  reportAny = "none",
                  reportExplicitAny = "none",
                  reportImplicitStringConcatenation = "none",
                },
              },
            },
            python = {
              analysis = {
                typeCheckingMode = "standard",
              },
            },
          },
        },
      },
    },
  },

  -- Mason: basedpyright + ruff + debugpy 자동 설치
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "basedpyright",
        "ruff",
        "debugpy",
      })
    end,
  },
}
