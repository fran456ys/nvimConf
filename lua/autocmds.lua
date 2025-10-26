require "nvchad.autocmds"

vim.api.nvim_create_autocmd("FileType", {
  pattern = "javascript",
  callback = function()
    vim.keymap.set("n", "<leader>p", function()
      vim.cmd("w")              -- guarda el archivo
      vim.cmd("split | terminal node %")
      vim.cmd("startinsert")
    end, { buffer = true, silent = true })
  end,
})

-- autocmds para las sugerencias ...
local ok, cmp = pcall(require, "cmp")
if not ok then return end

cmp.setup {
  mapping = cmp.mapping.preset.insert({
    ["<Down>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
    ["<Up>"]   = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
    ["<CR>"]   = cmp.mapping.confirm({ select = true }),
    ["<Tab>"]  = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.confirm({ select = true })
      else
        fallback()
      end
    end, { "i", "s" }),
  }),
}

--PARA DBUI
vim.api.nvim_create_autocmd("FileType", {
  pattern = "dbout",
  callback = function()
    vim.wo.wrap = false
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.signcolumn = "no"
    vim.bo.textwidth = 0
    vim.wo.colorcolumn = ""
    -- 👇 abre automáticamente todos los folds
    vim.cmd("normal! zR")
  end,
})
