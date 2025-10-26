require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set
local dap = require("dap")
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")
map("i", "<C-h>", "<C-w>")

map("n", "<F5>", function() dap.continue() end, { desc = "DAP Continue" })
map("n", "<F10>", function() dap.step_over() end, { desc = "DAP Step Over" })
map("n", "<F11>", function() dap.step_into() end, { desc = "DAP Step Into" })
map("n", "<F12>", function() dap.step_out() end, { desc = "DAP Step Out" })
map("n", "<Leader>1", function() dap.toggle_breakpoint() end, { desc = "DAP Toggle Breakpoint" })
map("n", "<Leader>2", function() dap.repl.open() end, { desc = "DAP REPL" })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
--
vim.api.nvim_create_autocmd("FileType", {
  pattern = "NvimTree",
  callback = function(event)
    vim.keymap.set("n", "l", function()
      vim.schedule(function()
        local api = require("nvim-tree.api")
        local node = api.tree.get_node_under_cursor()
        if node and node.type == "directory" and node.open then
          api.node.open.edit() -- Esto cierra el directorio si está abierto
        else
          api.node.navigate.parent()
        end
      end)
    end, { buffer = event.buf, desc = "Close directory or go to parent" })
  end,
})

