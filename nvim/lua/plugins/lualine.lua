local mocha = require("catppuccin.palettes").get_palette("mocha")
local icons = require("lazyvim.config").icons

local bubbles_theme = {
  normal = {
    a = { fg = mocha.base, bg = mocha.peach },
    b = { fg = mocha.text, bg = mocha.surface0 },
    c = { fg = mocha.text, bg = "NONE" },

    z = { fg = mocha.base, bg = mocha.green },
  },

  insert = { a = { fg = mocha.base, bg = mocha.blue } },
  visual = { a = { fg = mocha.base, bg = mocha.mauve } },
  replace = { a = { fg = mocha.base, bg = mocha.red } },

  inactive = {
    a = { fg = mocha.subtext1, bg = mocha.surface0 },
    z = { fg = mocha.subtext1, bg = mocha.surface0 },
  },
}

-- Repo-wide changed-file count (staged, unstaged, untracked and modified submodules).
-- Computed async and cached per cwd so the statusline never blocks.
local repo_diff = { cache = {}, pending = {} }

function repo_diff.refresh()
  local cwd = vim.fn.getcwd()
  if repo_diff.pending[cwd] then
    return
  end
  repo_diff.pending[cwd] = true
  vim.system(
    { "git", "-C", cwd, "status", "--porcelain" },
    { text = true },
    vim.schedule_wrap(function(res)
      repo_diff.pending[cwd] = nil
      local files = 0
      if res.code == 0 then
        for _ in (res.stdout or ""):gmatch("[^\n]+") do
          files = files + 1
        end
      end
      local prev = repo_diff.cache[cwd]
      repo_diff.cache[cwd] = files
      if prev ~= files then
        pcall(require("lualine").refresh)
      end
    end)
  )
end

function repo_diff.get()
  local cached = repo_diff.cache[vim.fn.getcwd()]
  if not cached then
    repo_diff.refresh()
  end
  return cached or 0
end

vim.api.nvim_create_autocmd(
  { "BufWritePost", "FocusGained", "DirChanged", "TermClose", "ShellCmdPost", "VimEnter" },
  {
    group = vim.api.nvim_create_augroup("lualine_repo_diff", { clear = true }),
    callback = repo_diff.refresh,
  }
)

return {
  "nvim-lualine/lualine.nvim",
  config = function()
    require("lualine").setup({
      options = {
        theme = bubbles_theme,
        always_divide_middle = true,
        globalstatus = false,
        component_separators = "",
        section_separators = { left = "", right = "" },
        disabled_filetypes = {
          statusline = { "dashboard", "alpha", "starter", "NvimTree", "Outline", "ministarter", "snacks_dashboard" },
        },
      },
      sections = {
        lualine_a = { { "mode", separator = { left = "" }, right_padding = 2 } },
        lualine_b = {
          { "filetype", icon_only = true, separator = "", padding = { left = 2, right = 0 } },
          { LazyVim.lualine.pretty_path({ modified_sign = " 󰆓" }) },

          {
            function()
              return ""
            end,
            cond = function()
              return vim.bo.modified
            end,
            color = { fg = mocha.peach },
            padding = { left = 0, right = 1 },
          },
        },

        lualine_c = {
          {
            "%w",
            cond = function()
              return vim.wo.previewwindow
            end,
          },
          {
            "%r",
            cond = function()
              return vim.bo.readonly
            end,
          },
          {
            "%q",
            cond = function()
              return vim.bo.buftype == "quickfix"
            end,
          },
          {
            "diagnostics",
            symbols = {
              error = icons.diagnostics.Error,
              warn = icons.diagnostics.Warn,
              info = icons.diagnostics.Info,
              hint = icons.diagnostics.Hint,
            },
          },
        },
        lualine_x = {
          {
            require("lazy.status").updates,
            cond = require("lazy.status").has_updates,
            color = function()
              return { fg = Snacks.util.color("Special") }
            end,
          },
          Snacks.profiler.status(),
          -- stylua: ignore
          {
            function() return "  " .. require("dap").status() end,
            cond = function () return package.loaded["dap"] and require("dap").status() ~= "" end,
            color = function() return { fg = Snacks.util.color("Debug") } end,
          },
          -- stylua: ignore
          {
            function() return require("noice").api.status.mode.get() end,
            cond = function() return package.loaded["noice"] and require("noice").api.status.mode.has() end,
            color = function() return { fg = Snacks.util.color("Constant") } end,
          },
          -- stylua: ignore
          {
            function() return require("noice").api.status.command.get() end,
            cond = function() return package.loaded["noice"] and require("noice").api.status.command.has() end,
            color = function() return { fg = Snacks.util.color("Statement") } end,
          },
        },
        lualine_y = {
          {
            "diff",
            symbols = {
              added = icons.git.added,
              modified = icons.git.modified,
              removed = icons.git.removed,
            },
            source = function()
              local gitsigns = vim.b.gitsigns_status_dict
              if gitsigns then
                return {
                  added = gitsigns.added,
                  modified = gitsigns.changed,
                  removed = gitsigns.removed,
                }
              end
            end,
          },
          {
            function()
              return "│"
            end,
            cond = function()
              local s = vim.b.gitsigns_status_dict
              return s ~= nil and ((s.added or 0) + (s.changed or 0) + (s.removed or 0)) > 0
            end,
            color = { fg = mocha.surface2 },
            padding = { left = 0, right = 0 },
          },
          {
            function()
              return "± " .. repo_diff.get()
            end,
            cond = function()
              return repo_diff.get() > 0
            end,
            color = { fg = mocha.peach },
            padding = { left = 1, right = 0 },
          },
          {
            function()
              return "│"
            end,
            cond = function()
              return repo_diff.get() > 0
            end,
            color = { fg = mocha.surface2 },
            padding = { left = 1, right = 0 },
          },
          {
            "branch",
            draw_empty = true,
            padding = { left = 1, right = 1 },
            icon = { "󰘬", align = "left" },
          },
        },
        lualine_z = {
          { "%3l:%-2v│%3p%%│ %L", separator = { right = "" }, padding = { left = 1, right = 1 } },
        },
      },
      inactive_sections = {
        lualine_a = {
          { "filetype", icon_only = true, separator = { left = "" }, padding = { left = 2, right = 0 } },
          { LazyVim.lualine.pretty_path({ modified_sign = " 󰆓" }) },
        },
        lualine_b = {},
        lualine_c = {},
        lualine_x = {
          { "branch", draw_empty = true, padding = { left = 1, right = 1 } },
          { "diagnostics" },
        },
        lualine_y = {},
        lualine_z = {},
      },
      tabline = {},
      extensions = { "neo-tree", "lazy", "fzf" },
    })
  end,
}
