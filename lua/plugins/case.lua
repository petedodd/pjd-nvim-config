-- Sentence case and smart Title Case as operators, in the style of gu / gU / g~:
--   gs{motion}  sentence case   (gss = current line, gs in visual = selection)
--   gS{motion}  Title Case      (gSS = current line, gS in visual = selection)
-- Both are dot-repeatable and take counts (3gss).
--
-- Sentence case: lowercase everything, then capitalise the first letter of the region, of each
-- paragraph (after a blank line), and after . ! ? followed by whitespace. A lone "i" becomes "I".
-- Common abbreviations (e.g. i.e. vs. cf. et al.) do not end a sentence. Proper nouns and
-- acronyms (HIV) still need fixing by hand.
--
-- Title Case (APA-style): capitalise each word, but keep articles, conjunctions and prepositions of
-- three letters or fewer lowercase unless first or last on the line, or after : . ! ?
-- Hyphenated parts are capitalised separately (Cost-Effectiveness). Words that already have a capital
-- after their first letter (HIV, iPhone, McDonald) are left alone; text in ALL CAPS is lowercased first.

local small = {}
for w in ("a an and as at but by for in nor of off on or per so the to up via vs yet"):gmatch "%S+" do
  small[w] = true
end

-- a "." after these does not end a sentence
local abbrev = { ["e.g"] = true, ["i.e"] = true, vs = true, cf = true, al = true, approx = true, fig = true }

local UTF8_CHAR = "[%z\1-\127\194-\244][\128-\191]*"

local function chars(s)
  local t = {}
  for c in s:gmatch(UTF8_CHAR) do
    t[#t + 1] = c
  end
  return t
end

local function is_letter(c)
  if #c == 1 then return c:match "%a" ~= nil end
  return vim.fn.toupper(c) ~= vim.fn.tolower(c)
end

local function is_upper(c) return is_letter(c) and vim.fn.tolower(c) ~= c end

local function sentence_case(text)
  local cs = chars(vim.fn.tolower(text))
  local cap, ended, newlines, word = true, false, 0, ""
  for i, c in ipairs(cs) do
    if is_letter(c) or c:match "%d" then
      if cap then
        cs[i] = vim.fn.toupper(c)
      elseif c == "i" and not is_letter(cs[i - 1] or " ") and not (cs[i + 1] or " "):match "[%a.]" then
        cs[i] = "I"
      end
      cap, ended, newlines, word = false, false, 0, word .. c
    elseif c == "." and cs[i + 1] and is_letter(cs[i + 1]) then
      word = word .. c -- inside "e.g"
    elseif c:match "[.!?]" then
      ended = not (c == "." and abbrev[word])
      word = ""
    elseif c:match "%s" then
      word = ""
      if c == "\n" then
        newlines = newlines + 1
        if newlines >= 2 then cap = true end
      end
      if ended then cap = true end
    elseif not c:match "[\"')%]}”’]" then
      -- something other than closing quotes/brackets after . (e.g. "3.5", "e.g") is not a sentence end
      ended, word = false, ""
    end
  end
  return table.concat(cs)
end

local function title_line(line)
  local cs = chars(line)
  -- split into words: letters/digits, plus apostrophes inside a word ("patient's", "don't")
  local words, i = {}, 1
  while i <= #cs do
    local c = cs[i]
    if is_letter(c) or c:match "%d" then
      local j = i
      while j + 1 <= #cs do
        local n = cs[j + 1]
        if is_letter(n) or n:match "%d" then
          j = j + 1
        elseif (n == "'" or n == "’") and cs[j + 2] and is_letter(cs[j + 2]) then
          j = j + 2
        else
          break
        end
      end
      words[#words + 1] = { s = i, e = j }
      i = j + 1
    else
      i = i + 1
    end
  end
  for k, w in ipairs(words) do
    local word = table.concat(cs, "", w.s, w.e)
    local lower = vim.fn.tolower(word)
    -- does a subtitle/sentence break (: . ! ?) sit between the previous word and this one?
    local after_break = false
    if k > 1 then
      for p = words[k - 1].e + 1, w.s - 1 do
        if cs[p]:match "[:.!?]" then after_break = true end
      end
    end
    local first, last = k == 1, k == #words
    if small[lower] and not first and not last and not after_break then
      for p = w.s, w.e do
        cs[p] = vim.fn.tolower(cs[p])
      end
    else
      local inner_caps = false
      for p = w.s + 1, w.e do
        if is_upper(cs[p]) then inner_caps = true end
      end
      if not inner_caps then cs[w.s] = vim.fn.toupper(cs[w.s]) end
    end
  end
  return table.concat(cs)
end

local function title_case(text)
  -- ALL CAPS input: lowercase first, otherwise every word looks like an acronym
  if not text:match "%l" and not text:find "[\194-\244]" then text = text:lower() end
  local out = {}
  for _, line in ipairs(vim.split(text, "\n", { plain = true })) do
    out[#out + 1] = title_line(line)
  end
  return table.concat(out, "\n")
end

-- Apply fn to the text covered by the last operator motion ('[ and '] marks).
local function apply(fn, mtype)
  local s = vim.api.nvim_buf_get_mark(0, "[")
  local e = vim.api.nvim_buf_get_mark(0, "]")
  local sr, er = s[1] - 1, e[1] - 1
  local function line(r) return vim.api.nvim_buf_get_lines(0, r, r + 1, true)[1] end
  local function char_end(r, col)
    local l = line(r)
    if col >= #l then return #l end
    local c = l:sub(col + 1):match(UTF8_CHAR) or ""
    return col + #c
  end

  local spans = {}
  if mtype == "line" then
    spans[1] = { sr, 0, er, #line(er) }
  elseif mtype == "block" then
    local c1, c2 = math.min(s[2], e[2]), math.max(s[2], e[2])
    for r = sr, er do
      local l = line(r)
      if c1 < #l then spans[#spans + 1] = { r, c1, r, char_end(r, c2) } end
    end
  else
    spans[1] = { sr, s[2], er, char_end(er, e[2]) }
  end

  for _, sp in ipairs(spans) do
    local old = vim.api.nvim_buf_get_text(0, sp[1], sp[2], sp[3], sp[4], {})
    local new = vim.split(fn(table.concat(old, "\n")), "\n", { plain = true })
    if not vim.deep_equal(old, new) then vim.api.nvim_buf_set_text(0, sp[1], sp[2], sp[3], sp[4], new) end
  end
  vim.api.nvim_win_set_cursor(0, { s[1], mtype == "line" and 0 or s[2] })
end

_G.__textcase_sentence = function(mtype) apply(sentence_case, mtype) end
_G.__textcase_title = function(mtype) apply(title_case, mtype) end

local function op(name, suffix)
  return function()
    vim.go.operatorfunc = "v:lua." .. name
    return "g@" .. (suffix or "")
  end
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    mappings = {
      n = {
        gs = { op "__textcase_sentence", expr = true, desc = "Sentence case (operator)" },
        gss = { op("__textcase_sentence", "_"), expr = true, desc = "Sentence case line" },
        gS = { op "__textcase_title", expr = true, desc = "Title Case (operator)" },
        gSS = { op("__textcase_title", "_"), expr = true, desc = "Title Case line" },
      },
      x = {
        gs = { op "__textcase_sentence", expr = true, desc = "Sentence case selection" },
        gS = { op "__textcase_title", expr = true, desc = "Title Case selection" },
      },
    },
  },
}
