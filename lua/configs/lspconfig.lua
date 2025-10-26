local configs = require("nvchad.configs.lspconfig")
local on_attach = configs.on_attach
local capabilities = configs.capabilities

-- Define server configurations
local servers = {
    ts_ls = {
        filetypes = { "typescript", "javascript", "typescriptreact", "javascriptreact", "jsx", "tsx" },
        root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
    },
    html = {},
    cssls = {},
    gopls = {},
}

-- Setup each LSP server using vim.lsp.config
for name, cfg in pairs(servers) do
    local config = vim.tbl_extend("force", {
        name = name,
        cmd = vim.lsp.config[name] and vim.lsp.config[name].cmd or { name },
        on_attach = on_attach,
        capabilities = capabilities,
    }, cfg)
    
    vim.lsp.config[name] = config
    vim.lsp.enable(name)
end

-- Diagnostic configuration
vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
})
