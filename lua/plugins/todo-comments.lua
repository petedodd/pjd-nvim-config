-- Highlight keywords in comments, mirroring the Emacs hl-todo setup:
-- bold coloured keyword (plus trailing colon), no colon required, rest of the comment untouched.
-- todo-comments.nvim itself comes from AstroNvim (]T / [T jump, <Leader>fT find).

---@type LazySpec
return {
  "folke/todo-comments.nvim",
  specs = {
    {
      "AstroNvim/astrocore",
      opts = function(_, opts)
        -- <Leader>fT (AstroNvim) searches the whole project; these narrow the same picker
        local function todos(picker_opts)
          return function()
            require("lazy").load { plugins = { "todo-comments.nvim" } }
            require("snacks").picker.todo_comments(picker_opts())
          end
        end
        opts.mappings.n["<Leader>fx"] = {
          todos(function() return { dirs = { vim.api.nvim_buf_get_name(0) } } end),
          desc = "Find TODOs in this file",
        }
        opts.mappings.n["<Leader>fX"] = {
          todos(function() return { buffers = true } end),
          desc = "Find TODOs in open buffers",
        }
      end,
    },
  },
  opts = {
    merge_keywords = false, -- use exactly this list, not the plugin's defaults
    keywords = {
      TODO = { icon = " ", color = "warning" },
      FIXME = { icon = " ", color = "error" },
      BUG = { icon = " ", color = "error" },
      HACK = { icon = " ", color = "constant" },
      REVIEW = { icon = " ", color = "keyword" },
      CHECK = { icon = " ", color = "keyword" },
      NOTE = { icon = " ", color = "success" },
      OK = { icon = " ", color = "success" },
      DONE = { icon = " ", color = "success" },
      DEPRECATED = { icon = " ", color = "doc" },
    },
    colors = {
      error = { "DiagnosticError", "ErrorMsg", "#DC2626" },
      warning = { "DiagnosticWarn", "WarningMsg", "#FBBF24" },
      constant = { "Constant", "#D97706" },
      keyword = { "Keyword", "Statement", "#7C3AED" },
      success = { "DiagnosticOk", "#10B981" },
      doc = { "@string.documentation", "Comment", "#6B7280" },
    },
    gui_style = { fg = "BOLD", bg = "NONE" },
    highlight = {
      keyword = "fg", -- coloured bold text, not a background block
      after = "", -- leave the rest of the comment alone
      -- no colon needed; first keyword on each line. ":" ends the word explicitly because some
      -- filetypes (lisp) count it as a keyword char, so "TODO:" would fail a plain \>
      pattern = [[.{-}<(KEYWORDS)%(>|:)]],
    },
    search = { pattern = [[\b(KEYWORDS)\b]] },
  },
  config = function(_, opts)
    require("todo-comments").setup(opts)
    -- comments_only stays on for code, but prose filetypes have no comments, so treat every
    -- position there as one (covers highlighting and ]T / [T jumps)
    local prose = { markdown = true, text = true, quarto = true, rmd = true }
    local hl = require "todo-comments.highlight"
    local is_comment = hl.is_comment
    hl.is_comment = function(buf, row, col)
      if prose[vim.bo[buf].filetype] then return true end
      return is_comment(buf, row, col)
    end

    -- the plugin colours only the first keyword on a line; colour any later ones too
    -- (e.g. "TODO = x; NOTE = y; FIXME = z" in prose)
    local Config = require "todo-comments.config"
    local highlight = hl.highlight
    hl.highlight = function(buf, first, last, ...)
      highlight(buf, first, last, ...)
      if not vim.api.nvim_buf_is_valid(buf) then return end
      local re = [[\v\C<(]] .. table.concat(vim.tbl_keys(Config.keywords), "|") .. [[)%(>|:)]]
      for l, line in ipairs(vim.api.nvim_buf_get_lines(buf, first, last + 1, false)) do
        local lnum = first + l - 1
        local _, _, e = unpack(vim.fn.matchstrpos(line, re)) -- skip the first hit (plugin's own)
        while e >= 0 do
          local m = vim.fn.matchlist(line, re, e)
          if #m < 2 or m[2] == "" then break end
          local s = vim.fn.match(line, re, e)
          e = s + #m[2]
          local kw = Config.keywords[m[2]]
          if kw and (not Config.options.highlight.comments_only or hl.is_comment(buf, lnum, s)) then
            pcall(vim.api.nvim_buf_set_extmark, buf, Config.ns, lnum, s, {
              end_col = e,
              hl_group = "TodoFg" .. kw,
              priority = 500,
            })
          end
        end
      end
    end
  end,
}
