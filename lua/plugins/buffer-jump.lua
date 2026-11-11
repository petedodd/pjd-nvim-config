-- <M-1> .. <M-9>: jump to the Nth buffer tab, counting from the left of the tabline.
-- vim.t.bufs is the same list ]b / [b step through, so it follows any <Leader>bs sort.
-- <M-...> is Option+key: Ghostty sends left Option as Alt (macos-option-as-alt = left).

local mappings = { n = {} }
for i = 1, 9 do
  mappings.n["<M-" .. i .. ">"] = {
    function()
      local buf = (vim.t.bufs or {})[i]
      if buf and vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_win_set_buf(0, buf) end
    end,
    desc = "Go to buffer tab " .. i,
  }
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = { mappings = mappings },
}
