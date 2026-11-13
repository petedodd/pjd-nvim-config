-- Emacs Org mode: outlines, TODOs, agenda, capture, checkboxes, timestamps, clocking, export
-- https://github.com/nvim-orgmode/orgmode
-- Ships and compiles its own tree-sitter org parser on first load (needs a working C compiler).
--
-- Auto bullets (like bullets.vim, but using orgmode's own list logic): in insert mode, <CR> at the
-- end of a list item starts the next item (-, +, indented *, 1. / 1), checkboxes become [ ]).
-- <CR> on an empty item removes the bullet and ends the list. Anywhere else <CR> behaves as before
-- (tables still get orgmode's row handling). <M-CR> is Emacs M-RET: new heading/item from anywhere.
-- Logic lives in lua/org_bullets.lua.
--
-- Emacs M-arrows (insert or normal): <M-Up>/<M-Down> move the heading (with subtree) or list item
-- (with sub-items) past its sibling, or the plain line otherwise (lua/org_move.lua).
-- <M-Left>/<M-Right> promote/demote the heading or list item (orgmode's << / >>).
-- <S-Left>/<S-Right> on a heading cycle its TODO keyword (orgmode's ciT / cit).

---@type LazySpec
return {
  "nvim-orgmode/orgmode",
  event = "VeryLazy",
  ft = { "org" },
  opts = {
    org_agenda_files = "~/org/**/*",
    org_default_notes_file = "~/org/refile.org",
    -- our own <CR> (lua/org_bullets.lua) replaces orgmode's insert-mode org_return mapping
    mappings = { org = { org_return = false } },
  },
  config = function(_, opts)
    require("orgmode").setup(opts)
    local function map_buf(buf)
      vim.keymap.set("i", "<CR>", [[<Cmd>lua require("org_bullets").cr()<CR>]], {
        buffer = buf,
        desc = "Org return (continue list)",
      })
      vim.keymap.set({ "i", "n" }, "<M-CR>", [[<Cmd>lua require("orgmode").action("org_mappings.meta_return")<CR>]], {
        buffer = buf,
        desc = "Org new heading/item (M-RET)",
      })
      local arrows = {
        ["<M-Up>"] = { [[<Cmd>lua require("org_move").up()<CR>]], "Org move heading/item up" },
        ["<M-Down>"] = { [[<Cmd>lua require("org_move").down()<CR>]], "Org move heading/item down" },
        ["<M-Left>"] = { [[<Cmd>lua require("orgmode").action("org_mappings.do_promote")<CR>]], "Org promote" },
        ["<M-Right>"] = { [[<Cmd>lua require("orgmode").action("org_mappings.do_demote")<CR>]], "Org demote" },
      }
      for lhs, m in pairs(arrows) do
        vim.keymap.set({ "i", "n" }, lhs, m[1], { buffer = buf, desc = m[2] })
      end
      -- Emacs S-Left/S-Right on a heading: cycle TODO state back/forward. Elsewhere the key keeps
      -- its usual meaning (word back/forward).
      local function todo_cycle(lhs, action)
        return function()
          if vim.api.nvim_get_current_line():match "^%*+%s" then
            require("orgmode").action(action)
          else
            vim.api.nvim_feedkeys(vim.keycode(lhs), "n", false)
          end
        end
      end
      vim.keymap.set({ "i", "n" }, "<S-Right>", todo_cycle("<S-Right>", "org_mappings.todo_next_state"), {
        buffer = buf,
        desc = "Org next TODO state",
      })
      vim.keymap.set({ "i", "n" }, "<S-Left>", todo_cycle("<S-Left>", "org_mappings.todo_prev_state"), {
        buffer = buf,
        desc = "Org previous TODO state",
      })
    end
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "org",
      callback = function(args) map_buf(args.buf) end,
    })
    -- org buffers opened before the plugin loaded missed the autocmd
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[buf].filetype == "org" then map_buf(buf) end
    end
  end,
  dependencies = {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      mappings = {
        n = {
          ["<Leader>o"] = { desc = "Org" },
        },
      },
    },
  },
}
