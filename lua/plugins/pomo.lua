-- Pomodoro timer, with a live countdown in the statusline
-- https://github.com/epwalsh/pomo.nvim
-- Commands: :TimerStart 25m Work, :TimerSession pomodoro, :TimerPause, :TimerResume, :TimerStop, ...
-- Timers live inside this nvim: quitting it ends them.

-- pomo's own "Default" notifier keeps a popup on screen for the whole timer. This one just redraws
-- the statusline each second, and announces the end in nvim and (if notify-send exists) on the desktop.
local function notifier(timer)
  local label = timer.name or "Timer"
  local function redraw() vim.cmd.redrawstatus { bang = true } end
  return {
    start = function()
      vim.notify(label .. " started", vim.log.levels.INFO, { title = "Pomodoro" })
      redraw()
    end,
    tick = redraw,
    done = function()
      vim.notify(label .. " finished", vim.log.levels.WARN, { title = "Pomodoro" })
      if vim.fn.executable "notify-send" == 1 then
        vim.system { "notify-send", "-u", "critical", "-i", "appointment-soon", "Pomodoro", label .. " finished" }
      end
      vim.schedule(redraw) -- after pomo has removed the finished timer
    end,
    stop = function() vim.schedule(redraw) end,
  }
end

-- The running timer that ends first. Never loads the plugin itself.
local function current()
  local pomo = package.loaded["pomo"]
  return pomo and pomo.get_first_to_finish()
end

local function countdown()
  local timer = current()
  if not timer then return "" end
  local left = math.ceil(timer:time_remaining() or timer.time_limit)
  local name = (timer.name or "Timer"):gsub("%%", "%%%%")
  return string.format(" %s %d:%02d%s ", name, math.floor(left / 60), left % 60, timer.paused and " (paused)" or "")
end

local function toggle_pause()
  local timer = current()
  if not timer then return vim.notify("No timer running", vim.log.levels.WARN, { title = "Pomodoro" }) end
  if timer.paused then
    timer:resume()
  else
    timer:pause()
  end
  vim.cmd.redrawstatus { bang = true }
end

---@type LazySpec
return {
  {
    "epwalsh/pomo.nvim",
    version = "*",
    cmd = {
      "TimerStart",
      "TimerRepeat",
      "TimerSession",
      "TimerStop",
      "TimerPause",
      "TimerResume",
      "TimerHide",
      "TimerShow",
    },
    opts = {
      notifiers = { { init = notifier } },
      sessions = {
        pomodoro = {
          { name = "Work", duration = "25m" },
          { name = "Short Break", duration = "5m" },
          { name = "Work", duration = "25m" },
          { name = "Short Break", duration = "5m" },
          { name = "Work", duration = "25m" },
          { name = "Short Break", duration = "5m" },
          { name = "Work", duration = "25m" },
          { name = "Long Break", duration = "15m" },
        },
      },
    },
    dependencies = {
      "AstroNvim/astrocore",
      ---@type AstroCoreOpts
      opts = {
        mappings = {
          n = {
            ["<Leader>P"] = { desc = "Pomodoro" },
            ["<Leader>Ps"] = { "<Cmd>TimerSession pomodoro<CR>", desc = "Start full session" },
            ["<Leader>Pw"] = { "<Cmd>TimerStart 25m Work<CR>", desc = "Work 25 min" },
            ["<Leader>Pb"] = { "<Cmd>TimerStart 5m Break<CR>", desc = "Break 5 min" },
            ["<Leader>Pp"] = { toggle_pause, desc = "Pause / resume" },
            ["<Leader>Px"] = { "<Cmd>TimerStop<CR>", desc = "Stop timer" },
          },
        },
      },
    },
  },
  {
    "rebelot/heirline.nvim",
    opts = function(_, opts)
      -- default statusline ends with ..., nav, mode: put the countdown just before nav
      table.insert(opts.statusline, #opts.statusline - 1, {
        condition = function() return current() ~= nil end,
        provider = countdown,
        hl = { fg = "fg", bg = "bg", bold = true },
      })
    end,
  },
}
