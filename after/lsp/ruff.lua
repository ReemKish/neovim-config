return {
  init_options = {
    settings = {
      showSyntaxErrors = false, -- Avoid conflict with Pyrefly.
      lineLength = 88,
      lint = {
        preview = true,
        extendSelect = { "ARG", "RUF", "I", "PT" },
        ignore = {
          -- Avoid conflict with Pyrefly.
          "F407",
          -- Annoying
          "E741",
        },
      },
    },
  },
  on_attach = function(client, bufnr) -- Disable hover in favor of Pyrefly
    client.server_capabilities.hoverProvider = false
  end,
}
