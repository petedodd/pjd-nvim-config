-- odin / odin2 models look like R but are a restricted DSL, and some standard R advice breaks them:
-- styler adds { } to multi-line if/else, and odin has no `{`, seq_len() or seq_along().
-- For buffers containing odin code this module (wired up in lua/plugins/r.lua):
--   * flags formatting requests, so scripts/r_ls.R runs styler for layout only (no code rewriting)
--   * hides the lints whose advice odin rejects
-- Detection is by content, so it also covers models inside odin::odin({ ... }) in ordinary scripts;
-- the whole file is then treated as odin.
local M = {}

-- Linters whose suggested fix is not valid odin
M.hidden_linters = { brace_linter = true, seq_linter = true }

local function is_odin_line(line)
  -- equations: deriv(S) <- ..., initial(S[1:n]) = ..., update(S) <- ...
  local fn, rest = line:match "^%s*(%a+)(%b().*)$"
  if fn == "deriv" or fn == "initial" or fn == "update" then
    rest = rest:gsub("^%b()%s*", "")
    if rest:match "^<%-" or rest:match "^=[^=]" or rest == "=" then return true end
  end
  -- inputs: beta <- user(0.1) (odin), beta <- parameter(0.1) (odin2)
  return line:match "^%s*[%w_.]+%b[]%s*<?[-=]%s*user%(" ~= nil
    or line:match "^%s*[%w_.]+%s*<?[-=]%s*user%(" ~= nil
    or line:match "^%s*[%w_.]+%s*<?[-=]%s*parameter%(" ~= nil
end

function M.is_odin(path, lines)
  if path:match "/inst/odin/[^/]+%.[rR]$" then return true end
  return vim.iter(lines):any(is_odin_line)
end

function M.is_odin_buf(bufnr)
  return M.is_odin(vim.api.nvim_buf_get_name(bufnr), vim.api.nvim_buf_get_lines(bufnr, 0, -1, false))
end

function M.is_odin_file(path)
  local ok, lines = pcall(vim.fn.readfile, path)
  return M.is_odin(path, ok and lines or {})
end

-- LSP handler for the R language server
function M.publish_diagnostics(err, result, ctx)
  local bufnr = result and vim.uri_to_bufnr(result.uri)
  if bufnr and vim.api.nvim_buf_is_loaded(bufnr) and M.is_odin_buf(bufnr) then
    result.diagnostics = vim.tbl_filter(function(d) return not M.hidden_linters[d.code] end, result.diagnostics)
  end
  return vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx)
end

-- Every way of formatting (save, leaving insert, ,Ls, <Leader>lf) goes through client:request
function M.flag_format_requests(client)
  if client._r_odin then return end
  client._r_odin = true
  local request = client.request
  client.request = function(self, method, params, handler, bufnr)
    if method == "textDocument/formatting" or method == "textDocument/rangeFormatting" then
      if M.is_odin_buf(vim._resolve_bufnr(bufnr)) then
        params = vim.tbl_deep_extend("force", params, { options = { odin = true } })
      end
    end
    return request(self, method, params, handler, bufnr)
  end
end

return M
