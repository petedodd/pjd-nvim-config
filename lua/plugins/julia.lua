-- Julia language server (on top of astrocommunity.pack.julia)
-- Uses LanguageServer.jl from the ~/.julia/environments/nvim-lspconfig environment, installed with:
--   julia --project=~/.julia/environments/nvim-lspconfig -e 'using Pkg; Pkg.add("LanguageServer")'
-- Update it the same way with Pkg.update(). Listing julials in `servers` tells the pack it is set up
-- manually, so it doesn't also install Mason's julia-lsp.

-- nvim-lspconfig's julials cmd, minus its 4th `depot_path` argument to LanguageServerInstance:
-- LanguageServer.jl v6 removed that parameter, so passing it lands in `err_handler` and crashes.
-- v6 also dropped the `runlinter` field (linting is always on).
local script = [[
  ls_install_path = joinpath(get(DEPOT_PATH, 1, joinpath(homedir(), ".julia")), "environments", "nvim-lspconfig")
  pushfirst!(LOAD_PATH, ls_install_path)
  using LanguageServer
  popfirst!(LOAD_PATH)
  project_path = let
      dirname(something(
          Base.load_path_expand((p = get(ENV, "JULIA_PROJECT", nothing); p === nothing ? nothing : isempty(p) ? nothing : p)),
          Base.current_project(),
          get(Base.load_path(), 1, nothing),
          Base.load_path_expand("@v#.#"),
      ))
  end
  @info "Running language server" VERSION pwd() project_path
  run(LanguageServer.LanguageServerInstance(stdin, stdout, project_path))
]]

---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    servers = { "julials" },
    config = {
      julials = { cmd = { "julia", "--startup-file=no", "--history-file=no", "-e", script } },
    },
  },
}
