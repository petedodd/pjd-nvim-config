-- LaTeX snippets for LuaSnip (loaded automatically by AstroNvim's lua loader from luasnippets/).
-- Style follows https://www.dmsussman.org/resources/vimandlatex/ (Gilles Castel-style math snippets).
--   * Regular snippets: type the trigger, pick it from the completion menu (or <C-k>... via blink).
--   * Autosnippets ("A"): expand as soon as the trigger is typed; math ones only fire inside a
--     math zone as detected by VimTeX, so prose is never touched.
--   * Snippets using `sel` wrap a visual selection: select text, press <C-s>, type the trigger.

-- true when the cursor is inside $...$, \[...\], equation, align, ...
local function math() return vim.fn["vimtex#syntax#in_mathzone"]() == 1 end
local function text() return not math() end
-- math zone, and the trigger isn't part of a command being typed by hand (so "\sqrt" or "\hat"
-- don't get mangled by the "sq"/"hat" snippets)
local function m(line_to_cursor, matched_trigger)
  return math() and line_to_cursor:sub(-#matched_trigger - 1, -#matched_trigger - 1) ~= "\\"
end
-- true at the start of a line (only whitespace before the trigger)
local function bol(line_to_cursor, matched_trigger) return line_to_cursor:sub(1, -(#matched_trigger + 1)):match "^%s*$" end

-- visual selection captured with <C-s>, or an empty insert node
local function sel(_, parent)
  if #parent.snippet.env.LS_SELECT_RAW > 0 then return sn(nil, t(parent.snippet.env.LS_SELECT_RAW)) end
  return sn(nil, i(1))
end

local function env(trig, name, dscr)
  return s(
    { trig = trig, dscr = dscr },
    fmta(
      [[
      \begin{<>}
        <>
      \end{<>}
      ]],
      { t(name), i(0), t(name) }
    ),
    { condition = bol }
  )
end

-- math-mode autosnippet: plain text replacement
local function msym(trig, out, dscr)
  -- word-like triggers ("cap", "sim") must start a word, so "\mathrm{span}" doesn't fire "pa"
  local word = trig:match "^%a" ~= nil
  return s({ trig = trig, snippetType = "autosnippet", wordTrig = word, dscr = dscr or out }, t(out), { condition = m })
end

-- math-mode autosnippet: \cmd{<cursor>}
local function mcmd(trig, cmd)
  return s({ trig = trig, snippetType = "autosnippet", dscr = "\\" .. cmd .. "{}" }, fmta("\\" .. cmd .. "{<>}", { d(1, sel) }), { condition = m })
end

local snippets = {
  -- ── text formatting (work on visual selections too) ──────────────────────────
  s({ trig = "bf", dscr = "\\textbf" }, fmta("\\textbf{<>}", { d(1, sel) })),
  s({ trig = "it", dscr = "\\textit" }, fmta("\\textit{<>}", { d(1, sel) })),
  s({ trig = "em", dscr = "\\emph" }, fmta("\\emph{<>}", { d(1, sel) })),
  s({ trig = "tt", dscr = "\\texttt" }, fmta("\\texttt{<>}", { d(1, sel) })),
  s({ trig = "href", dscr = "\\href{url}{text}" }, fmta("\\href{<>}{<>}", { i(1, "url"), i(2, "text") })),

  -- ── sectioning ─────────────────────────────────────────────────────────────
  s({ trig = "sec", dscr = "\\section + label" }, fmta("\\section{<>}\n\\label{sec:<>}\n\n<>", { i(1), i(2), i(0) }), { condition = bol }),
  s({ trig = "ssec", dscr = "\\subsection + label" }, fmta("\\subsection{<>}\n\\label{sec:<>}\n\n<>", { i(1), i(2), i(0) }), { condition = bol }),

  -- ── environments ───────────────────────────────────────────────────────────
  s(
    { trig = "beg", dscr = "\\begin{env} ... \\end{env}" },
    fmta(
      [[
      \begin{<>}
        <>
      \end{<>}
      ]],
      { i(1), i(0), rep(1) }
    ),
    { condition = bol }
  ),
  env("eq", "equation", "equation environment"),
  env("eq*", "equation*", "unnumbered equation"),
  env("ali", "align", "align environment"),
  env("ali*", "align*", "unnumbered align"),
  env("item", "itemize", "itemize list"),
  env("enum", "enumerate", "enumerate list"),
  s(
    { trig = "fig", dscr = "figure environment" },
    fmta(
      [[
      \begin{figure}
        \centering
        \includegraphics[width=0.9\linewidth]{<>}
        \caption{<>}
        \label{fig:<>}
      \end{figure}
      ]],
      { i(1, "filename"), i(2, "caption"), i(3, "label") }
    ),
    { condition = bol }
  ),
  s(
    { trig = "tab", dscr = "table environment" },
    fmta(
      [[
      \begin{table}
        \centering
        \caption{<>}
        \label{tab:<>}
        \begin{tabular}{<>}
          <>
        \end{tabular}
      \end{table}
      ]],
      { i(1, "caption"), i(2, "label"), i(3, "lcr"), i(0) }
    ),
    { condition = bol }
  ),

  -- ── entering math (auto, text mode only) ───────────────────────────────────
  s({ trig = "mk", snippetType = "autosnippet", dscr = "inline math $...$" }, fmta("$<>$", { d(1, sel) }), { condition = text }),
  s({ trig = "dm", snippetType = "autosnippet", dscr = "display math \\[...\\]" }, fmta("\\[\n  <>\n\\]", { i(1) }), { condition = text }),

  -- ── math structures (auto, math mode only) ─────────────────────────────────
  s({ trig = "ff", snippetType = "autosnippet", dscr = "\\frac{}{}" }, fmta("\\frac{<>}{<>}", { i(1), i(2) }), { condition = m }),
  s({ trig = "td", snippetType = "autosnippet", wordTrig = false, dscr = "superscript ^{}" }, fmta("^{<>}", { i(1) }), { condition = m }),
  s({ trig = "__", snippetType = "autosnippet", wordTrig = false, dscr = "subscript _{}" }, fmta("_{<>}", { i(1) }), { condition = m }),
  s({ trig = "sr", snippetType = "autosnippet", wordTrig = false, dscr = "squared" }, t "^2", { condition = m }),
  s({ trig = "cb", snippetType = "autosnippet", wordTrig = false, dscr = "cubed" }, t "^3", { condition = m }),
  s({ trig = "invs", snippetType = "autosnippet", wordTrig = false, dscr = "inverse" }, t "^{-1}", { condition = m }),
  -- x1 -> x_1, x_12 -> x_{12}
  s(
    { trig = "(%a)(%d)", regTrig = true, snippetType = "autosnippet", dscr = "auto subscript" },
    f(function(_, snip) return snip.captures[1] .. "_" .. snip.captures[2] end),
    { condition = m }
  ),
  s(
    { trig = "(%a)_(%d%d)", regTrig = true, snippetType = "autosnippet", dscr = "auto subscript (2 digits)" },
    f(function(_, snip) return snip.captures[1] .. "_{" .. snip.captures[2] .. "}" end),
    { condition = m }
  ),
  s({ trig = "sq", snippetType = "autosnippet", dscr = "\\sqrt{}" }, fmta("\\sqrt{<>}", { i(1) }), { condition = m }),
  s({ trig = "lr(", snippetType = "autosnippet", dscr = "\\left( \\right)" }, fmta("\\left( <> \\right)", { d(1, sel) }), { condition = m }),
  s({ trig = "lr[", snippetType = "autosnippet", dscr = "\\left[ \\right]" }, fmta("\\left[ <> \\right]", { d(1, sel) }), { condition = m }),
  s({ trig = "lr{", snippetType = "autosnippet", dscr = "\\left\\{ \\right\\}" }, fmta("\\left\\{ <> \\right\\}", { d(1, sel) }), { condition = m }),
  s({ trig = "lr|", snippetType = "autosnippet", dscr = "\\left| \\right|" }, fmta("\\left| <> \\right|", { d(1, sel) }), { condition = m }),
  s({ trig = "sum", snippetType = "autosnippet", dscr = "\\sum_{}^{}" }, fmta("\\sum_{<>}^{<>}", { i(1, "i=1"), i(2, "n") }), { condition = m }),
  s({ trig = "prod", snippetType = "autosnippet", dscr = "\\prod_{}^{}" }, fmta("\\prod_{<>}^{<>}", { i(1, "i=1"), i(2, "n") }), { condition = m }),
  s({ trig = "lim", snippetType = "autosnippet", dscr = "\\lim_{}" }, fmta("\\lim_{<> \\to <>}", { i(1, "n"), i(2, "\\infty") }), { condition = m }),
  s({ trig = "dint", snippetType = "autosnippet", dscr = "definite integral" }, fmta("\\int_{<>}^{<>} <> \\, d<>", { i(1, "-\\infty"), i(2, "\\infty"), i(3), i(4, "x") }), { condition = m }),
  s({ trig = "pmat", snippetType = "autosnippet", dscr = "pmatrix" }, fmta("\\begin{pmatrix} <> \\end{pmatrix}", { i(1) }), { condition = m }),
  s({ trig = "bmat", snippetType = "autosnippet", dscr = "bmatrix" }, fmta("\\begin{bmatrix} <> \\end{bmatrix}", { i(1) }), { condition = m }),

  mcmd("hat", "hat"),
  mcmd("bar", "overline"),
  mcmd("vec", "vec"),
  mcmd("tld", "tilde"),
  mcmd("bb", "mathbb"),
  mcmd("cal", "mathcal"),
  mcmd("rm", "mathrm"),
  mcmd("txt", "text"),

  -- ── math symbols (auto, math mode only) ────────────────────────────────────
  msym("RR", "\\mathbb{R}"),
  msym("NN", "\\mathbb{N}"),
  msym("ZZ", "\\mathbb{Z}"),
  msym("QQ", "\\mathbb{Q}"),
  msym("CC", "\\mathbb{C}"),
  msym("EE", "\\mathbb{E}"),
  msym("PP", "\\mathbb{P}"),
  msym("ooo", "\\infty"),
  msym("...", "\\ldots"),
  msym("c..", "\\cdots"),
  msym("**", "\\cdot "),
  msym("xx", "\\times "),
  msym("=>", "\\implies "),
  msym("=<", "\\impliedby "),
  msym("iff", "\\iff "),
  msym("!=", "\\neq "),
  msym("<=", "\\leq "),
  msym(">=", "\\geq "),
  msym("~~", "\\approx "),
  msym("->", "\\to "),
  msym("!>", "\\mapsto "),
  msym("inn", "\\in "),
  msym("notin", "\\notin "),
  msym("sub=", "\\subseteq "),
  msym("cup", "\\cup "),
  msym("cap", "\\cap "),
  msym("EX", "\\exists "),
  msym("AA", "\\forall "),
  msym("nabl", "\\nabla "),
  msym("pa", "\\partial "),
  msym("pm", "\\pm "),
  msym("sim", "\\sim "),
}

-- Greek letters (auto, math mode only): ;a -> \alpha, ;G -> \Gamma (capitals only where LaTeX has them)
local greek = {
  a = "alpha", b = "beta", g = "gamma", G = "Gamma", d = "delta", D = "Delta", e = "epsilon",
  ve = "varepsilon", z = "zeta", h = "eta", q = "theta", Q = "Theta", i = "iota", k = "kappa",
  l = "lambda", L = "Lambda", m = "mu", n = "nu", x = "xi", X = "Xi", p = "pi", P = "Pi",
  r = "rho", s = "sigma", S = "Sigma", t = "tau", u = "upsilon", f = "phi", vf = "varphi",
  F = "Phi", c = "chi", y = "psi", Y = "Psi", w = "omega", W = "Omega",
}
for key, name in pairs(greek) do
  table.insert(snippets, s({ trig = ";" .. key, snippetType = "autosnippet", wordTrig = false, dscr = "\\" .. name }, t("\\" .. name), { condition = math }))
end

return snippets
