local on_attach = require("nvchad.configs.lspconfig").on_attach
local capabilities = require("nvchad.configs.lspconfig").capabilities

local lspconfig = require "nvchad.configs.lspconfig"

lspconfig.servers = { "html", "cssls", "pyright", "ruff", "vtsls", "clangd" }

local servers = { "ruff", "ty", "vtsls", "qmlls6", "clangd" }

vim.lsp.config("qmlls6", {})

vim.lsp.config("ruff", {

    init_options = {
        settings = {
            organizeImports = true,
            fixAll = true,
        },
    },
})

vim.lsp.enable(servers)
