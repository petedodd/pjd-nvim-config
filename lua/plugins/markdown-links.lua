-- Open the link under the cursor in Markdown with <Leader>oo, the same key orgmode uses for
-- org_open_at_point. Logic lives in lua/md_links.lua.

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    autocmds = {
      markdown_links = {
        {
          event = "FileType",
          pattern = { "markdown", "quarto", "rmd" },
          desc = "Open link at point in Markdown",
          callback = function(args)
            vim.keymap.set("n", "<Leader>oo", function() require("md_links").open() end, {
              buffer = args.buf,
              desc = "Open link at point",
            })
          end,
        },
      },
    },
  },
}
