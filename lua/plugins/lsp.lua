return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-cmdline",
        "hrsh7th/nvim-cmp",
        "L3MON4D3/LuaSnip",
        "saadparwaiz1/cmp_luasnip",
        "j-hui/fidget.nvim",
    },

    config = function()
        local cmp = require('cmp')
        local cmp_lsp = require("cmp_nvim_lsp")
        local capabilities = vim.tbl_deep_extend(
            "force",
            {},
            vim.lsp.protocol.make_client_capabilities(),
            cmp_lsp.default_capabilities()
        )

        require("fidget").setup({})
        require("mason").setup()
        require("mason-lspconfig").setup({
            ensure_installed = {
                "lua_ls",
                "ts_ls",
                "gopls",
            },
            handlers = {
                -- default handler for other LSPs
                function(server_name)
                    require("lspconfig")[server_name].setup {
                        capabilities = capabilities
                    }
                end,

                -- Lua LSP override
                ["lua_ls"] = function()
                    local lspconfig = require("lspconfig")
                    lspconfig.lua_ls.setup {
                        capabilities = capabilities,
                        settings = {
                            Lua = {
                                diagnostics = {
                                    globals = { "vim", "it", "describe", "before_each", "after_each" },
                                }
                            }
                        }
                    }
                end,

                -- TypeScript LSP override
                ["ts_ls"] = function()
                    local lspconfig = require("lspconfig")
                    lspconfig.tsserver.setup({
                        capabilities = capabilities,
			cmd = { "typescript-language-server", "--stdio" },
                        filetypes = { 
				"typescript", 
				"typescriptreact", 
				"typescript.tsx", 
				"javascript", 
				"javascriptreact",
				"javascript.jsx"
			},
                    })
                end,
            }
        })

        local cmp_select = { behavior = cmp.SelectBehavior.Select }

        cmp.setup({
		snippet = {
        	expand = function(args)
            	require('luasnip').lsp_expand(args.body)
        end,
    },
    	mapping = cmp.mapping.preset.insert({
        	['<C-p>'] = cmp.mapping.select_prev_item(cmp_select),
	        ['<C-n>'] = cmp.mapping.select_next_item(cmp_select),
        	['<C-y>'] = cmp.mapping.confirm({ select = true }),
	        ["<C-Space>"] = cmp.mapping.complete(),

        -- TAB FIX
	        ['<Tab>'] = function(fallback)
        	    local luasnip = require('luasnip')
	            if cmp.visible() then
        	        cmp.select_next_item()
	            elseif luasnip.expand_or_jumpable() then
	                luasnip.expand_or_jump()
        	    else
	                fallback()
        	    end
	        end,
        	['<S-Tab>'] = function(fallback)
	            local luasnip = require('luasnip')
        	    if cmp.visible() then
                	cmp.select_prev_item()
	            elseif luasnip.jumpable(-1) then
	                luasnip.jump(-1)
	            else
	                fallback()
	            end
	        end,
	    }),
	    sources = cmp.config.sources({
	        { name = 'nvim_lsp' },
	        { name = 'luasnip' },
	    }, {
	        { name = 'buffer' },
	    })
	})
        vim.diagnostic.config({
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = "always",
                header = "",
                prefix = "",
            },
        })
    end
}
