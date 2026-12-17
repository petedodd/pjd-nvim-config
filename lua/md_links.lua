-- Open the link under the cursor in Markdown, like orgmode's open_at_point (<Leader>oo).
-- Used by lua/plugins/markdown-links.lua.
--
-- Recognised under the cursor (first match wins, searched on the current line only):
--   [text](target "title")   inline link or image
--   [text][ref] / [ref][]    reference link, resolved via a "[ref]: target" line in the buffer
--   [[page]] / [[page|text]] wiki link (".md" added when the name has no extension)
--   <https://...>            autolink
--   https://... / www....    bare URL
-- Targets:
--   URLs (scheme:...)        system opener (browser, mail client, ...)
--   #heading                 jump to the heading in this buffer (GitHub-style slug or plain text)
--   path[#heading]           relative to this file's directory; text files open in nvim (created
--                            if missing, as org does), other files (pdf, images, ...) in the
--                            system opener
local M = {}

-- File types handed to the system opener rather than edited
local external = {
  pdf = true, png = true, jpg = true, jpeg = true, gif = true, svg = true, webp = true,
  bmp = true, tif = true, tiff = true, mp3 = true, mp4 = true, mov = true, wav = true,
  docx = true, doc = true, xlsx = true, xls = true, pptx = true, ppt = true, odt = true,
  html = true, htm = true, zip = true,
}

-- All occurrences of `pat` in `line` as { s, e, capture }, 1-based inclusive columns
local function each(line, pat)
  local out, init = {}, 1
  while true do
    local s, e, cap = line:find(pat, init)
    if not s then break end
    out[#out + 1] = { s, e, cap }
    init = e + 1
  end
  return out
end

-- Strip <...> wrapping and an optional "title" from an inline-link destination
local function clean_dest(dest)
  dest = vim.trim(dest)
  local angled = dest:match "^<(.-)>"
  if angled then return angled end
  return (dest:match "^(%S+)" or dest)
end

local function resolve_ref(ref)
  ref = vim.trim(ref):lower()
  for _, l in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    local label, dest = l:match "^%s*%[(.-)%]:%s*(.+)$"
    if label and vim.trim(label):lower() == ref then return clean_dest(dest) end
  end
end

-- Link target under the cursor, or nil
local function target_at_cursor()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1
  local function hit(m) return col >= m[1] and col <= m[2] end

  for _, m in ipairs(each(line, "%[%[(.-)%]%]")) do
    if hit(m) then
      local page = vim.trim(m[3]:match "^([^|]*)")
      if not page:match "%.%w+$" and not page:match "%.%w+#" then
        page = page:gsub("^([^#]*)", "%1.md", 1)
      end
      return page
    end
  end
  for _, m in ipairs(each(line, "!?%b[]%b()")) do
    if hit(m) then return clean_dest(line:sub(m[1], m[2]):match "%((.*)%)$") end
  end
  for _, m in ipairs(each(line, "%b[]%b[]")) do
    if hit(m) then
      local text, ref = line:sub(m[1], m[2]):match "^%[(.-)%]%[(.-)%]$"
      local dest = resolve_ref(ref ~= "" and ref or text)
      if dest then return dest end
    end
  end
  for _, m in ipairs(each(line, "<(%a[%w+.-]*:[^>%s]+)>")) do
    if hit(m) then return m[3] end
  end
  for _, pat in ipairs { "%a[%w+.-]*://[^%s<>%)%]\"']+", "www%.[^%s<>%)%]\"']+" } do
    for _, m in ipairs(each(line, "(" .. pat .. ")")) do
      if hit(m) then
        local url = m[3]:gsub("[.,;:!?]+$", "")
        return url:match "^www%." and ("https://" .. url) or url
      end
    end
  end
  for _, m in ipairs(each(line, "%[(.-)%]")) do -- shortcut reference link [ref]
    if hit(m) then
      local dest = resolve_ref(m[3])
      if dest then return dest end
    end
  end
end

-- GitHub-style heading anchor
local function slug(s)
  s = s:lower():gsub("[^%w%s_-]", ""):gsub("%s", "-")
  return s
end

local function jump_heading(anchor)
  anchor = vim.uri_decode(anchor):lower()
  for i, l in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
    local text = l:match "^#+%s+(.-)%s*#*%s*$"
    if text and (slug(text) == anchor or text:lower() == anchor) then
      vim.cmd "normal! m'"
      vim.api.nvim_win_set_cursor(0, { i, 0 })
      return
    end
  end
  vim.notify("No heading for #" .. anchor, vim.log.levels.WARN)
end

function M.open()
  local target = target_at_cursor()
  if not target or target == "" then
    vim.notify("No link under cursor", vim.log.levels.WARN)
    return
  end

  -- URL with a scheme (but not a Windows drive letter or file:)
  if target:match "^%a[%w+.-]+:" and not target:match "^file:" then
    vim.ui.open(target)
    return
  end

  if target:sub(1, 1) == "#" then
    jump_heading(target:sub(2))
    return
  end

  local path, anchor = target:gsub("^file://", ""):gsub("^file:", ""):match "^([^#]*)#?(.*)$"
  path = vim.uri_decode(path)
  if not path:match "^[/~]" then
    path = vim.fs.joinpath(vim.fn.expand "%:p:h", path)
  end
  path = vim.fs.normalize(path)

  local ext = (path:match "%.(%w+)$" or ""):lower()
  if external[ext] then
    vim.ui.open(path)
    return
  end

  vim.cmd.edit(vim.fn.fnameescape(path))
  if anchor ~= "" then jump_heading(anchor) end
end

return M
