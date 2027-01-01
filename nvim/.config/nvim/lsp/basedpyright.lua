return {
    cmd = { "basedpyright-langserver", "--stdio" },
    filetypes = { "python" },
    -- Fabricator workspaces provide a workspace-wide pyrightconfig.json with
    -- execution environments for their many nested Python projects. Prefer
    -- that root over a nearer pyproject.toml.
    root_markers = {
        "workspace.toml",
        { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "Pipfile", "pyrightconfig.json" },
        ".git",
    },
    settings = {
        basedpyright = {
            analysis = {
                autoSearchPaths = true,
                diagnosticMode = "openFilesOnly",
                useLibraryCodeForTypes = true,
                typeCheckingMode = "basic", -- This will suppress reportMissingTypeStubs warning
            }
        }
    }
}
