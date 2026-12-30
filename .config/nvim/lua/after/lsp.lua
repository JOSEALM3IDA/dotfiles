-- Reserve a space in the gutter
-- This will avoid an annoying layout shift in the screen
vim.opt.signcolumn = 'yes'

-- Add cmp_nvim_lsp capabilities settings to lspconfig
-- This should be executed before you configure any language server
local lspconfig_defaults = require('lspconfig').util.default_config
lspconfig_defaults.capabilities = vim.tbl_deep_extend(
  'force',
  lspconfig_defaults.capabilities,
  require('cmp_nvim_lsp').default_capabilities()
)

-- This is where you enable features that only work
-- if there is a language server active in the file
local function set_hover_border_highlight()
  vim.api.nvim_set_hl(0, 'LspHoverBorder', { fg = '#ffffff' })
end

set_hover_border_highlight()
vim.api.nvim_create_autocmd('ColorScheme', { callback = set_hover_border_highlight })

local hover_border = vim.tbl_map(function(character)
  return { character, 'LspHoverBorder' }
end, { '┌', '─', '┐', '│', '┘', '─', '└', '│' })

vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP actions',
  callback = function(event)
    local opts = { buffer = event.buf }

    vim.keymap.set('n', 'K', function()
      vim.lsp.buf.hover({ border = hover_border })
    end, opts)
    vim.keymap.set('n', 'gd', '<cmd>Telescope lsp_definitions<cr>', opts)
    vim.keymap.set('n', 'gD', '<cmd>Telescope lsp_declaration<cr>', opts)
    vim.keymap.set('n', 'gi', '<cmd>Telescope lsp_implementation<cr>', opts)
    vim.keymap.set('n', 'go', '<cmd>Telescope lsp_type_definitions<cr>', opts)
    vim.keymap.set('n', 'gr', '<cmd>Telescope lsp_references<cr>', opts)
    vim.keymap.set('n', 'gs', '<cmd>lua vim.lsp.buf.signature_help()<cr>', opts)
    vim.keymap.set('n', '<F2>', '<cmd>lua vim.lsp.buf.rename()<cr>', opts)
    vim.keymap.set({ 'n', 'x' }, '<leader>=', '<cmd>lua vim.lsp.buf.format({async = true})<cr>', opts)
    vim.keymap.set('n', '<F4>', '<cmd>lua vim.lsp.buf.code_action()<cr>', opts)
    vim.keymap.set('n', '<leader>i', '<cmd>lua vim.diagnostic.open_float()<cr>', opts)
    vim.keymap.set('n', '<leader>h', function()
      local bufnr = vim.api.nvim_get_current_buf()
      vim.lsp.inlay_hint.enable(
        not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }),
        { bufnr = bufnr }
      )
    end)
  end,
})

vim.diagnostic.config({
  virtual_text = true,
  signs = false,
  underline = true,
})

-- Autocompletion through nvim-cmp
local cmp = require('cmp')

cmp.setup({
  sources = {
    { name = 'nvim_lsp' },
  },
  snippet = {
    expand = function(args)
      -- You need Neovim v0.10 to use vim.snippet
      vim.snippet.expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ['<C-k>'] = cmp.mapping.select_prev_item(cmp.select),
    ['<C-j>'] = cmp.mapping.select_next_item(cmp.select),
    ['<C-y>'] = cmp.mapping.confirm({ select = true }),
    ['<C-Space>'] = cmp.mapping.complete(),
  }),
})
