-- nvim-treesitter `main` branch: no more `configs` module / `ensure_installed`
-- opts. Parsers are installed explicitly and features are enabled per buffer.
local parsers = {
  "bash", "c", "cpp", "go", "json", "lua", "markdown", "markdown_inline",
  "python", "regex", "rst", "rust",
  "toml", "yaml",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false, -- lazy-loading is not supported on the main branch
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")
    ts.install(parsers)

    local function enable(buf, lang)
      if vim.api.nvim_buf_is_valid(buf) and pcall(vim.treesitter.start, buf, lang) then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("Treesitter_Plugin", {}),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
          return
        end
        if vim.list_contains(ts.get_installed(), lang) then
          enable(args.buf, lang)
        elseif vim.list_contains(ts.get_available(), lang) then
          -- Equivalent of the old `auto_install = true`
          ts.install(lang):await(vim.schedule_wrap(function()
            enable(args.buf, lang)
          end))
        end
      end,
    })
  end,
}
