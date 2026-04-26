return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    local function python_env()
      if vim.bo.filetype ~= "python" then
        return ""
      end
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
        if client.name:find("pyright") or client.name:find("basedpyright") then
          local s = client.settings or client.config.settings or {}
          local path = s.python and s.python.pythonPath
          if path then
            local venv = path:match("(.+)/.venv/") or path:match("(.+)/venv/")
            if venv then
              return " " .. vim.fn.fnamemodify(venv, ":t") .. "/.venv"
            end
            return " " .. vim.fn.fnamemodify(path, ":~:.")
          end
        end
      end
      local venv = os.getenv("VIRTUAL_ENV")
      if venv then
        return " " .. vim.fn.fnamemodify(venv, ":t")
      end
      return " system"
    end

    table.insert(opts.sections.lualine_x, 1, {
      python_env,
      color = { fg = "#fab387" },
    })
  end,
}
