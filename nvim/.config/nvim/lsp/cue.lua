local function has_language(text)
    return ("\n" .. text):find("\n%s*language%s*:") ~= nil
end

local function for_server(text)
    if has_language(text) then
        return text
    end
    return text .. '\nlanguage: version: "v0.8.0"\n'
end

local function read_file(path)
    local ok, lines = pcall(vim.fn.readfile, path)
    if ok then
        return table.concat(lines, "\n") .. "\n"
    end
end

local function fix_completion_ranges(result, line, position, encoding)
    if not result then
        return
    end

    local cursor = vim.str_byteindex(line, encoding, position.character, false)
    local prefix = vim.fn.matchstr(line:sub(1, cursor),
        [=[#\?[_[:alpha:]][_[:alnum:]]*$]=])
    if prefix == '' then
        return
    end

    local start_col = vim.str_utfindex(line, encoding, cursor - #prefix, false)
    for _, item in ipairs(result.items or result) do
        local edit = item.textEdit
        -- Only repair full identifier edits; suffix edits and snippets may
        -- intentionally leave the typed prefix intact.
        if edit and edit.newText == item.label
            and item.insertTextFormat ~= vim.lsp.protocol.InsertTextFormat.Snippet
            and vim.startswith(edit.newText, prefix) then
            for _, range in pairs({ edit.range, edit.insert, edit.replace }) do
                -- An insertion inside the identifier would leave characters
                -- behind: b + bonsai -> bbonsai, #S + #SAEM -> #S#SAEM.
                if range.start.line == position.line
                    and range['end'].line == position.line
                    and range['end'].character == position.character
                    and range.start.character > start_col
                    and range.start.character <= position.character then
                    range.start.character = start_col
                end
            end
        end
    end
end

local function wrap_completion_requests(client)
    local request = client.request
    client.request = function(self, method, params, handler, bufnr)
        if method == 'textDocument/completion' then
            local buf = vim.uri_to_bufnr(params.textDocument.uri)
            local line = vim.api.nvim_buf_get_lines(buf,
                params.position.line, params.position.line + 1, false)[1]
            if line then
                -- Capture the request's text and position before further typing.
                local position = vim.deepcopy(params.position)
                local callback = handler or self.handlers[method] or vim.lsp.handlers[method]
                handler = function(err, result, ctx, config)
                    if not err then
                        fix_completion_ranges(result, line, position, self.offset_encoding)
                    end
                    return callback(err, result, ctx, config)
                end
            end
        end
        return request(self, method, params, handler, bufnr)
    end
end

return {
    cmd = { vim.fn.stdpath("data") .. "/mason/bin/cue", "lsp" },
    filetypes = { "cue" },
    root_markers = { "cue.mod", ".git" },

    on_init = function(client)
        wrap_completion_requests(client)

        local root = client.config.root_dir
        if not root then
            return
        end

        local path = vim.fs.joinpath(root, "cue.mod", "module.cue")
        local text = read_file(path)
        if not text or has_language(text) then
            return
        end

        local uri = vim.uri_from_fname(path)
        local version = 0
        local notify = client.notify

        local function update(content)
            version = version + 1
            return notify(client, "textDocument/didChange", {
                textDocument = { uri = uri, version = version },
                contentChanges = { { text = for_server(content) } },
            })
        end

        -- Preserve the server-only metadata when the real module
        -- buffer is opened, edited, saved, or closed.
        client.notify = function(self, method, params, bufnr)
            if params and params.textDocument
                and params.textDocument.uri == uri then
                if method == "textDocument/didOpen" then
                    return update(params.textDocument.text)

                elseif method == "textDocument/didChange" then
                    local buf = bufnr or vim.fn.bufnr(path)
                    if buf >= 0 and vim.api.nvim_buf_is_loaded(buf) then
                        local lines =
                            vim.api.nvim_buf_get_lines(buf, 0, -1, false)
                        return update(table.concat(lines, "\n") .. "\n")
                    end

                elseif method == "textDocument/didClose" then
                    return update(read_file(path) or text)

                elseif method == "textDocument/didSave" and params.text then
                    params = vim.deepcopy(params)
                    params.text = for_server(params.text)
                end

            elseif method == "workspace/didChangeWatchedFiles" and params then
                for _, change in ipairs(params.changes or {}) do
                    if change.uri == uri then
                        local buf = vim.fn.bufnr(path)
                        local dirty = buf >= 0
                            and vim.api.nvim_buf_is_loaded(buf)
                            and vim.bo[buf].modified

                        if not dirty then
                            local content = read_file(path)
                            if content then
                                update(content)
                            end
                        end
                    end
                end
            end

            return notify(self, method, params, bufnr)
        end

        -- Open a virtual copy inside the server, without creating
        -- a Neovim buffer or writing a file.
        notify(client, "textDocument/didOpen", {
            textDocument = {
                uri = uri,
                languageId = "cue",
                version = version,
                text = for_server(text),
            },
        })
    end,
}
