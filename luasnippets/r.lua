-- roxygen2 snippets for LuaSnip (loaded automatically by AstroNvim's lua loader from luasnippets/).
-- For a block generated from the function's arguments use ,xr (:RRoxygen) instead.
--   * Tag snippets are offered only on a #' line, right after "#' ". Type the tag name with or
--     without the "@" (`#' par` or `#' @par`) and pick it from the completion menu.
--   * `rox`, `roxdata` and `roxpkg` (at the start of a code line) insert whole documented
--     objects: a function, a dataset, and the package-level doc page.
--   * `link` / `item` work anywhere on a #' line.

-- text before the trigger
local function before(line_to_cursor, trig) return line_to_cursor:sub(1, #line_to_cursor - #trig) end

-- right after "#' " (an "@" typed before the trigger is allowed)
local function tag_pos(line_to_cursor, trig) return before(line_to_cursor, trig):match "^%s*#'%s*@?$" ~= nil end
local function tag_show(line_to_cursor) return line_to_cursor:match "^%s*#'%s*@?[%w_]*$" ~= nil end
-- anywhere on a #' line
local function rox_line(line_to_cursor) return line_to_cursor:match "^%s*#'" ~= nil end
-- start of a code line
local function bol(line_to_cursor, trig) return before(line_to_cursor, trig):match "^%s*$" ~= nil end
local function bol_show(line_to_cursor) return line_to_cursor:match "^%s*[%w_]*$" ~= nil end

-- remove an "@" typed before the trigger, since the snippet inserts its own
local function absorb_at(_, line_to_cursor, matched)
  local from = #line_to_cursor - #matched
  if line_to_cursor:sub(from, from) ~= "@" then return {} end
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  return { clear_region = { from = { row, from - 1 }, to = { row, #line_to_cursor } } }
end

local function tag(trig, body, nodes, dscr)
  return s(
    { trig = trig, dscr = dscr or ("@" .. trig), resolveExpandParams = absorb_at },
    fmta(body, nodes or {}),
    { condition = tag_pos, show_condition = tag_show }
  )
end

local snippets = {
  -- tags
  tag("param", "@param <> <>", { i(1, "name"), i(2, "Description.") }),
  tag("returns", "@returns <>", { i(1, "Description.") }),
  tag("return", "@return <>", { i(1, "Description.") }),
  tag("export", "@export"),
  tag("noRd", "@noRd", nil, "@noRd (document, but write no .Rd file)"),
  tag("keywords", "@keywords <>", { i(1, "internal") }),
  tag("examples", "@examples\n#' <>", { i(1) }),
  tag("examplesIf", "@examplesIf <>\n#' <>", { i(1, "interactive()"), i(2) }),
  tag("inheritParams", "@inheritParams <>", { i(1, "function") }),
  tag("inheritDotParams", "@inheritDotParams <>", { i(1, "function") }),
  tag("importFrom", "@importFrom <> <>", { i(1, "pkg"), i(2, "fun") }),
  tag("import", "@import <>", { i(1, "pkg") }),
  tag("family", "@family <>", { i(1, "family name") }),
  tag("seealso", "@seealso <>", { i(1, "[fun()]") }),
  tag("rdname", "@rdname <>", { i(1, "topic") }),
  tag("describeIn", "@describeIn <> <>", { i(1, "topic"), i(2, "Description.") }),
  tag("title", "@title <>", { i(1) }),
  tag("description", "@description\n#' <>", { i(1) }),
  tag("details", "@details\n#' <>", { i(1) }),
  tag("section", "@section <>:\n#' <>", { i(1, "Title"), i(2) }),
  tag("references", "@references <>", { i(1) }),
  tag("aliases", "@aliases <>", { i(1) }),
  tag("name", "@name <>", { i(1) }),
  tag("format", "@format <>", { i(1) }),
  tag("source", "@source <>", { i(1, "<https://...>") }),
  tag("md", "@md"),

  -- inline markup
  s({ trig = "link", dscr = "roxygen link [fun()]" }, fmta("[<>()]", { i(1, "fun") }), { condition = rox_line, show_condition = rox_line }),
  s(
    { trig = "item", dscr = "\\item{name}{description}" },
    fmta("\\item{<>}{<>}", { i(1, "name"), i(2, "Description.") }),
    { condition = rox_line, show_condition = rox_line }
  ),

  -- whole documented objects
  s(
    { trig = "rox", dscr = "Documented function (roxygen block + definition)" },
    fmta(
      [[
      #' <>
      #'
      #' <>
      #'
      #' @param <> <>
      #' @returns <>
      #' @export
      #' @examples
      #' <>
      <> <<- function(<>) {
        <>
      }
      ]],
      { i(1, "Title"), i(2, "Description."), i(3, "x"), i(4, "Description."), i(5, "Description."), i(6), i(7, "name"), rep(3), i(0) }
    ),
    { condition = bol, show_condition = bol_show }
  ),
  s(
    { trig = "roxdata", dscr = "Documented dataset" },
    fmta(
      [[
      #' <>
      #'
      #' <>
      #'
      #' @format A data frame with <> rows and <> variables:
      #' \describe{
      #'   \item{<>}{<>}
      #' }
      #' @source <>
      "<>"
      ]],
      { i(1, "Title"), i(2, "Description."), i(3, "n"), i(4, "p"), i(5, "var"), i(6, "Description."), i(7, "<https://...>"), i(8, "dataset") }
    ),
    { condition = bol, show_condition = bol_show }
  ),
  s(
    { trig = "roxpkg", dscr = "Package documentation page (R/<pkg>-package.R)" },
    fmta(
      [[
      #' @keywords internal
      "_PACKAGE"

      ## usethis namespace: start
      ## usethis namespace: end
      NULL
      ]],
      {}
    ),
    { condition = bol, show_condition = bol_show }
  ),
}

return snippets
