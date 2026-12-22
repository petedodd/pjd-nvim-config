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
      -- AstroUI sets LG_CONFIG_FILE to "<lazygit config dir>/config.yml,<theme file>" for the
      -- colours. Newer lazygit exits at once if a listed file is missing ("stat
      -- .../config.yml: no such file"), which it is until you make one: keep only those that exist.
      if vim.env.LG_CONFIG_FILE then
        local files = vim.tbl_filter(
          function(f) return f ~= "" and vim.uv.fs_stat(f) ~= nil end,
          vim.split(vim.env.LG_CONFIG_FILE, ",", { plain = true })
        )
        vim.env.LG_CONFIG_FILE = #files > 0 and table.concat(files, ",") or nil
      end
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
      -- Close the float on a clean quit only: if lazygit fails, leave its error on screen
      -- (with toggleterm's default close_on_exit the float flashes and the error is lost).
      astro.toggle_term_cmd {
        cmd = cmd,
        direction = "float",
        close_on_exit = false,
        on_exit = function(term, _, code)
          vim.schedule(function()
            if code == 0 then
              term:shutdown()
            else
              vim.notify(
                ("lazygit exited with code %d: its output is left in the window (q to close)."):format(code),
                vim.log.levels.ERROR,
                { title = "lazygit" }
              )
              if vim.api.nvim_buf_is_valid(term.bufnr) then
                vim.keymap.set("n", "q", function() term:shutdown() end, { buffer = term.bufnr, nowait = true })
              end
            end
          end)
        end,
      }
    end
    local maps = opts.mappings
    maps.n["<Leader>gg"] = { lazygit, desc = "lazygit (repo of this file)" }
    maps.n["<Leader>tl"] = { lazygit, desc = "lazygit (repo of this file)" }
  end,
}
