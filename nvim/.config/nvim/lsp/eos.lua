return {
    before_init = function(params)
        local folders = params.workspaceFolders
        if type(folders) ~= "table" then
            folders = {}
        end

        if #folders == 0 and type(params.rootUri) == "string" then
            table.insert(folders, {
                uri = params.rootUri,
                name = "workspace",
            })
        end

        table.insert(folders, {
            uri = vim.uri_from_fname(
                vim.fn.expand("~/hmsdk/active/packages/hivemind-sdk/eos")
            ),
            name = "HMSDK EOS",
        })
        params.workspaceFolders = folders
    end,

    -- Assuming there is an `eos-ls`` repo cloned and built at $HOME
    -- See: https://gitlab.shield.ai/jayden.filippi/eos-ls
    cmd = { vim.fn.expand("~/eos-ls/result/bin/eos-ls") },
    filetypes = { "eos" },
    root_markers = { "pyproject.toml", ".git" },
    single_file_support = true,
    settings = {},
}
