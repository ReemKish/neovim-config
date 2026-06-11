return {
  capabilities = {
    textDocument = {
      publishDiagnostics = {
        tagSupport = {
          valueSet = { 2 }, -- Discard some diagnostics to avoid conflict with Ruff.
        },
      },
      completions = {
        completionItem = {
          snippetSupport = true,
        },
      },
    },
  },
  settings = {
    pyright = {
      disableOrganizeImports = true, -- Use Ruff's import organizer
    },
    python = {
      analysis = {
        diagnosticSeverityOverrides = {
          reportUndefinedVariable = "none", -- Avoid conflict with Ruff.
        },
        -- ignore = { '*' }, -- Ignore all files for analysis to exclusively use Ruff for linting.
      },
    },
  },
}
