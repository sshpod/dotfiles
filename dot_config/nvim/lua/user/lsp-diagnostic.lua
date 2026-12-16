-- LSP Diagnostics Options Setup
local severity = vim.diagnostic.severity

vim.diagnostic.config({
    virtual_text = false,
    signs = {
        text = {
            [severity.ERROR] = "",
            [severity.WARN] = "",
            [severity.HINT] = "",
            [severity.INFO] = ""
        }
    },
    update_in_insert = false,
    underline = true,
    severity_sort = false,
    float = {
        border = "rounded",
        source = "always",
        header = "",
        prefix = ""
    }
})

-- Set completeopt to have a better completion experience
-- :help completeopt
-- menuone: popup even when there's only one match
-- noinsert: Do not insert text until a selection is made
-- noselect: Do not select, force to select one from the menu
-- shortness: avoid showing extra messages when using completion
-- updatetime: set updatetime for CursorHold
vim.opt.completeopt = {
    "menuone",
    "noselect",
    "noinsert"
}
vim.opt.shortmess = vim.opt.shortmess + {
    c = true
}
vim.api.nvim_set_option("updatetime", 300)

-- Keep the sign column visible and show diagnostics on cursor hold.
vim.cmd([[
    set signcolumn=yes
    autocmd CursorHold * lua vim.diagnostic.open_float(nil, { focusable = false })
]])
