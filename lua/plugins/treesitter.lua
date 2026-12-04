return { -- Highlight, edit, and navigate code
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false, -- main branch does not support lazy-loading
  build = ':TSUpdate',
  config = function()
    local ts = require 'nvim-treesitter'
    ts.install {
      'bash',
      'c',
      'diff',
      'html',
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'query',
      'vim',
      'vimdoc',
      'javascript',
      'typescript',
      'json',
      'css',
      'jsdoc',
    }

    local function attach(buf)
      if not pcall(vim.treesitter.start, buf) then
        return
      end
      vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
          return
        end
        -- Auto-install parsers that are available but not installed yet
        if vim.list_contains(ts.get_available(), lang) and not vim.list_contains(ts.get_installed(), lang) then
          ts.install(lang):await(function()
            attach(args.buf)
          end)
          return
        end
        attach(args.buf)
      end,
    })
  end,
}
