return {
  format_on_save = true,  -- formatear automáticamente al guardar
  formatters_by_ft = {
    lua = { "stylua" },
    javascript = { "prettier" },
    python = { "black" },
  },
  formatters = {
    stylua = {
      prepend_args = { "--indent-width", "4" },
    },
    prettier = {
      prepend_args = { "--tab-width", "4" },
    },
    black = {
      prepend_args = { "--line-length", "88" }, -- black no usa tab width, pero podés setear ancho de línea
    },
  },
}

