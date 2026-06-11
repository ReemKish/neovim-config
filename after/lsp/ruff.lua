return {
  init_options = {
    settings = {
      showSyntaxErrors = false, -- Avoid conflict with Pyright.
      lineLength = 88,
      lint = {
        preview = true,
        extendSelect = { "ARG", "RUF", "I", "PT" },
        ignore = {
          -- Avoid conflict with Pyright.
          "F407",
          -- Annoying
          "E741",
        },
      },
    },
  },
  on_attach = function(client, bufnr) -- Disable hover in favor of Pyright
    client.server_capabilities.hoverProvider = false
  end,
}
