return {
    "L3MON4D3/LuaSnip",
    config = function()
        local ls = require("luasnip")
        local types = require("luasnip.util.types")
        ls.setup({
            history = true,
            enable_autosnippets = false,
            ext_opts = {
                [types.choiceNode] = {
                    active = {
                        virt_text = { { "<-", "Normal" } },
                    }
                }
            },
        })

        -- Only apply import expansion in an import statement
        local function inside_cue_import(line_to_cursor)
            local row = vim.api.nvim_win_get_cursor(0)[1]
            local lines = vim.api.nvim_buf_get_lines(0, 0, row - 1, false)
            lines[#lines + 1] = line_to_cursor

            local before_cursor = "\n" .. table.concat(lines, "\n")
            return before_cursor:match("\n%s*import%s*%([^)]*$") ~= nil
        end

      local function cue_import_snippet(trigger, path)
          return ls.snippet({
              trig = trigger,
              condition = inside_cue_import,
              show_condition = inside_cue_import,
          }, {
              ls.text_node(path),
          })
      end

      -- Add your expansions here
      ls.add_snippets("cue", {
          cue_import_snippet("edgeos", 'edgeos "shield.ai/common-cue/edgeos"'),
          cue_import_snippet("bonsai", 'bonsai "shield.ai/bonsai/schema"'),
          cue_import_snippet("saem_nodes", 'saem_nodes "shield.ai/task-libraries/schema/saem/nodes"'),
          cue_import_snippet("saem_mixins", 'saem_mixins "shield.ai/task-libraries/mixins/saem"'),
          cue_import_snippet("hm_entity", 'hm_entity "shield.ai/hivemind-sdk/schemas/entity"'),
          cue_import_snippet("sb_data", 'sb_data "shield.ai/sim-blocks/entity_system/data"'),
          cue_import_snippet("sb_transformers", 'sb_transformers "shield.ai/sim-blocks/entity_system/transformers"'),
      })
    end,
}
