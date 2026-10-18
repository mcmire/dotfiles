return {
  'nvim-tree/nvim-tree.lua',
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },
  -- nvim-tree lazily loads itself (?)
  lazy = false,
  keys = {
    {
      '<Leader>tt',
      function()
        require('nvim-tree.api').tree.toggle {
          -- path = "<args>",
          find_file = true,
          focus = true,
        }
      end,
      desc = 'Neo[T]ree: [T]oggle',
      silent = true,
    },
    {
      '<Leader>tf',
      function()
        require('nvim-tree.api').tree.find_file {
          open = true,
          focus = true,
        }
      end,
      desc = 'Neo[T]ree: [F]ocus current file',
      silent = true,
    },
  },
  ---@module "nvim-tree"
  ---@type nvim_tree.config
  opts = {
    on_attach = function(bufnr)
      local api = require 'nvim-tree.api'

      local function opts(desc)
        return { desc = 'nvim-tree: ' .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
      end

      api.map.on_attach.default(bufnr)
      vim.keymap.set('n', 's', api.node.open.vertical, opts 'Open: Vertical Split')
      vim.keymap.set('n', 'i', api.node.open.horizontal, opts 'Open: Horizontal Split')
      vim.keymap.set('n', 'I', api.filter.toggle, opts 'Open: Toggle Filtered Files')
    end,
    renderer = {
      icons = {
        git_placement = 'signcolumn',
        show = {
          folder_arrow = false,
        },
      },
      indent_markers = {
        enable = true,
      },
    },
    view = {
      width = 40,
    },
  },
  init = function()
    -- Don't load netrw
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1
  end,
}
