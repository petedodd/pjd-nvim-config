-- Extra filetype detection (passed to vim.filetype.add by AstroCore)

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    filetypes = {
      -- Emacs Lisp has no parser of its own here; filetype "lisp" uses the commonlisp treesitter parser
      -- gnuplot scripts; Neovim's default maps .gp to PARI/GP (not used here)
      extension = { gp = "gnuplot" },
      filename = {
        [".spacemacs"] = "lisp",
        [".emacs"] = "lisp",
        ["Cask"] = "lisp",
      },
      pattern = {
        -- Emacs mode line on line 1, e.g. ";; -*- mode: emacs-lisp -*-". Lowest priority, so only
        -- files nothing else recognised are checked.
        [".*"] = {
          function(_, bufnr)
            local line = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ""
            if line:match "%-%*%-.*mode:%s*emacs%-lisp" or line:match "%-%*%-%s*[Ee]macs%-[Ll]isp%s*%-%*%-" then
              return "lisp"
            end
          end,
          { priority = -math.huge },
        },
      },
    },
  },
}
