-- Markdown export via Pandoc (like Org's export dispatcher): ,el LaTeX, ,eh HTML, ,ep PDF, ,ed Word,
-- ,eo open the last export. Output goes next to the source file with the same base name.
-- Pandoc runs in the background from the file's directory, so relative image paths and YAML front
-- matter (title, author, geometry, ...) work as usual. PDF uses xelatex so Unicode text just works.

local formats = {
  latex = { ext = "tex", args = {} },
  html = { ext = "html", args = { "--mathjax" } },
  pdf = { ext = "pdf", args = { "--pdf-engine=xelatex" } },
  docx = { ext = "docx", args = {} },
}

local function export(name)
  if vim.fn.executable "pandoc" == 0 then
    vim.notify("pandoc not found on PATH", vim.log.levels.ERROR)
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  local input = vim.api.nvim_buf_get_name(buf)
  if input == "" then
    vim.notify("Save the buffer to a file before exporting", vim.log.levels.WARN)
    return
  end
  if vim.bo[buf].modified then vim.cmd "silent write" end

  local fmt = formats[name]
  local output = vim.fn.fnamemodify(input, ":r") .. "." .. fmt.ext
  local cmd = { "pandoc", input, "--standalone", "--output", output }
  vim.list_extend(cmd, fmt.args)

  vim.notify("pandoc: exporting " .. vim.fn.fnamemodify(output, ":t") .. " ...")
  vim.system(
    cmd,
    { cwd = vim.fn.fnamemodify(input, ":h"), text = true },
    vim.schedule_wrap(function(res)
      if res.code == 0 then
        if vim.api.nvim_buf_is_valid(buf) then vim.b[buf].md_export_last = output end
        vim.notify("pandoc: wrote " .. vim.fn.fnamemodify(output, ":~:."))
      else
        vim.notify("pandoc failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
      end
    end)
  )
end

local function open_last()
  local last = vim.b.md_export_last
  if not last or vim.fn.filereadable(last) == 0 then
    vim.notify("No export yet for this buffer", vim.log.levels.WARN)
    return
  end
  vim.ui.open(last)
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    autocmds = {
      markdown_export = {
        {
          event = "FileType",
          pattern = "markdown",
          desc = "Pandoc export keymaps for Markdown",
          callback = function(args)
            local function map(lhs, fn, desc)
              vim.keymap.set("n", lhs, fn, { buffer = args.buf, desc = desc })
            end
            map("<LocalLeader>el", function() export "latex" end, "Export to LaTeX (pandoc)")
            map("<LocalLeader>eh", function() export "html" end, "Export to HTML (pandoc)")
            map("<LocalLeader>ep", function() export "pdf" end, "Export to PDF (pandoc + xelatex)")
            map("<LocalLeader>ed", function() export "docx" end, "Export to Word (pandoc)")
            map("<LocalLeader>eo", open_last, "Open last export")
          end,
        },
      },
    },
  },
}
