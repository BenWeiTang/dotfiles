-- Editor Appearance Setup
vim.cmd('set expandtab')
vim.cmd('set tabstop=2')
vim.cmd('set softtabstop=2')
vim.cmd('set shiftwidth=2')
vim.opt.cinoptions:append("(s") -- 2-space indent for C/C++; change to 2s if requiring 4-space instent
vim.cmd('set number')
vim.cmd('set relativenumber')
vim.cmd('set ignorecase')
vim.cmd('set scroll=10')
vim.cmd('set scrolloff=7')

-- Leader (Needs to be set before loading plugins)
vim.g.mapleader = ','

-- Window border style applies to completion windows and lsp hover.
vim.o.winborder = "rounded"

-- Wrap error messages in virtual lines if they are too long to avoid being cropped off screen.
vim.diagnostic.config({
    virtual_lines = {
        current_line = true,
        format = function (diagnostic)
            local win_id = vim.api.nvim_get_current_win()
            local width = vim.api.nvim_win_get_width(win_id)

            -- gutter_width is the width accounting for line number and sign
            -- that appear on the left side of the window
            local win_info = vim.fn.getwininfo(win_id)[1]
            local gutter_width = win_info.textoff

            local indentation = vim.fn.indent(diagnostic.lnum + 1)

            -- 40 is just a magic number
            local max_width = width - gutter_width - indentation - 40
            local message = diagnostic.message

            if #message > max_width then
                -- This regex-based approach attempts to wrap at the nearest space
                local s = ""
                for line in message:gmatch("([^\r\n]+)") do
                    while #line > max_width do
                        local p = line:sub(1, max_width):match(".*%s()") or max_width
                        s = s .. line:sub(1, p - 1) .. "\n"
                        line = line:sub(p)
                    end
                    s = s .. line .. "\n"
                end
                return s:sub(1, -2) -- Remove trailing newline
            end

            return message
        end
    };
})
