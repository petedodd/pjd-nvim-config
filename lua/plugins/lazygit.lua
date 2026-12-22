-- <Leader>gg / <Leader>tl: lazygit for the git repository of the current file.
-- AstroNvim's own mapping runs lazygit in Neovim's working directory, so with a file from a repo
-- open but Neovim started elsewhere (or in a folder that is not a repo) lazygit asks to create a
-- repo and exits at once: the float flashes up and vanishes. Here the repo is found from the
-- current file (else the working directory), and outside any repo a message says so instead.
-- lazygit itself needs `lazygit` on PATH (scripts/install-prereqs.sh).

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@param opts AstroCoreOpts
  opts = function(_, opts)
    if vim.fn.executable "git" == 0 or vim.fn.executable "lazygit" == 0 then return end
    local function lazygit()
      local astro = require "astrocore"
      local cmd
      local worktree = astro.file_worktree() -- AstroNvim's bare-repo "git_worktrees" setting
      if worktree then
        cmd = ("lazygit --work-tree=%s --git-dir=%s"):format(worktree.toplevel, worktree.gitdir)
      else
        local name = vim.api.nvim_buf_get_name(0)
        local start = (name ~= "" and vim.bo.buftype == "") and vim.fs.dirname(name) or vim.fn.getcwd()
        local root = vim.fs.root(start, ".git") or vim.fs.root(vim.fn.getcwd(), ".git")
        if not root then
          return vim.notify(
            "Not in a git repository: lazygit needs one.\nOpen a file inside a repository, or `git init` here first.",
            vim.log.levels.WARN,
            { title = "lazygit" }
          )
        end
        cmd = "lazygit -p " .. vim.fn.shellescape(root)
      end
      astro.toggle_term_cmd { cmd = cmd, direction = "float" }
    end
    local maps = opts.mappings
    maps.n["<Leader>gg"] = { lazygit, desc = "lazygit (repo of this file)" }
    maps.n["<Leader>tl"] = { lazygit, desc = "lazygit (repo of this file)" }
  end,
}
