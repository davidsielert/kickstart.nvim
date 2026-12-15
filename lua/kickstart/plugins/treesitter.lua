return {
  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    branch = 'main', -- Use main branch for v1.0+ API
    build = ':TSUpdate',
    lazy = false, -- treesitter does not support lazy-loading
    config = function()
      -- [[ Configure Treesitter ]] See `:help nvim-treesitter`

      -- Install parsers for common languages
      local parsers = { 'bash', 'c', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'vim', 'vimdoc', 'query' }
      require('nvim-treesitter').install(parsers)

      local function should_skip(buf)
        local ft = vim.bo[buf].filetype
        local bt = vim.bo[buf].buftype

        if bt == 'nofile' or bt == 'prompt' then
          return true
        end

        return ft == 'TelescopeResults' or ft == 'TelescopePrompt'
      end

      local function start_treesitter(buf, lang)
        local ok = pcall(vim.treesitter.start, buf, lang)
        if ok then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
        return ok
      end

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter-filetype', { clear = true }),
        callback = function(ev)
          local buf = ev.buf

          if should_skip(buf) then
            return
          end

          local ft = vim.bo[buf].filetype
          local lang = vim.treesitter.language.get_lang(ft) or ft

          -- If Neovim doesn't even know this language name, don't try
          -- (prevents "skipping unsupported language" spam)
          if not pcall(vim.treesitter.language.inspect, lang) then
            return
          end

          if start_treesitter(buf, lang) then
            return
          end

          local ok_install, install = pcall(require('nvim-treesitter').install, { lang })
          if not ok_install then
            return
          end

          if install:wait(300000) then
            start_treesitter(buf, lang)
          end
        end,
      })
      -- There are additional nvim-treesitter modules that you can use to interact
      -- with nvim-treesitter. You should go explore a few and see what interests you:
      --
      --    - Incremental selection: Included, see `:help nvim-treesitter-incremental-selection-mod`
      --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
      --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
