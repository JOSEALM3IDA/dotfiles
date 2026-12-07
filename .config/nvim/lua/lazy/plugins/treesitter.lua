return {
    {
        'nvim-treesitter/nvim-treesitter',
        lazy = false,
        build = ':TSUpdate',
        config = function()
            require('nvim-treesitter').setup({
                -- install_dir = vim.fn.stdpath('data') .. '/site', -- optional
            })

            require('nvim-treesitter').install({
                'vimdoc', 'java', 'javascript', 'typescript',
                'c', 'rust', 'lua', 'vim', 'query',
                'markdown', 'markdown_inline', 'wit'
            })

            -- Highlighting (now handled by Neovim itself)
            vim.api.nvim_create_autocmd('FileType', {
                callback = function()
                    pcall(vim.treesitter.start)
                end,
            })

            -- Indentation (experimental)
            vim.api.nvim_create_autocmd('FileType', {
                callback = function()
                    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end,
            })

            vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile' }, {
                pattern = '*.wit',
                callback = function(ev) vim.bo[ev.buf].filetype = 'wit' end,
            })
        end,
    }
}
