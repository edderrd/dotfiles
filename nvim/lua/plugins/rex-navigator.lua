return {
  "baggiponte/rex-navigator.nvim",
  main = "rex-navigator",
  lazy = false,
  opts = {},
  config = function(_, opts)
    local navigator = require("rex-navigator")
    navigator.setup(opts)
    -- LazyVim maps <C-h/j/k/l> to <C-w>h/j/k/l on VeryLazy, which would
    -- overwrite our mappings. setup() is idempotent, so re-apply it afterwards.
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      once = true,
      callback = function()
        vim.schedule(function()
          navigator.setup(opts)
        end)
      end,
    })
  end,
}
