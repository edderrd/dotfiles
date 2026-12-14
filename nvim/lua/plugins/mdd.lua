-- Preview markdown with the `mdd` viewer (brew: mddog).
-- mdd draws the page with the Kitty graphics protocol, which Neovim's :terminal
-- can't pass through. So it runs in a Rex floating layer on top of Neovim
-- instead, sized to the pane it was launched from; the layer closes when mdd
-- exits (q).
local fallback_bounds = { 0.05, 0.05, 0.9, 0.9 } -- x, y, w, h as fractions of the Rex window

local function find_rect(node, block)
  if type(node) ~= "table" then
    return nil
  end
  if node.block_id == block and node.rect then
    return node.rect
  end
  local split = node.split
  if type(split) ~= "table" then
    return nil
  end
  return find_rect(split.before, block) or find_rect(split.after, block)
end

-- The rectangle (and window) of the Rex pane Neovim runs in, so the float
-- covers exactly that pane. Falls back to a centered float.
local function pane_geometry(rex_bin, block)
  local res = vim.system({ rex_bin, "api", "call", "-s", block, "session.view" }, { text = true }):wait(3000)
  if res.code ~= 0 then
    return fallback_bounds, nil
  end
  local ok, view = pcall(vim.json.decode, res.stdout)
  if not ok or type(view) ~= "table" then
    return fallback_bounds, nil
  end
  for _, window in ipairs(view.windows or {}) do
    for _, layer in ipairs(window.layers or {}) do
      local rect = find_rect(layer.layout, block)
      if rect then
        return rect, window.window_id
      end
    end
  end
  return fallback_bounds, nil
end

local function mdd(file)
  local block = vim.env.REX_BLOCK
  if not block or block == "" then
    return vim.notify("mdd needs the Rex terminal (REX_BLOCK is not set)", vim.log.levels.ERROR)
  end
  local mdd_bin = vim.fn.exepath("mdd")
  if mdd_bin == "" then
    return vim.notify("`mdd` not found in PATH", vim.log.levels.ERROR)
  end
  local rex_bin = vim.env.REX_BIN_DIR and (vim.env.REX_BIN_DIR .. "/rex") or "rex"

  local command = { mdd_bin }
  if file and file ~= "" then
    table.insert(command, file)
  end
  local bounds, window_id = pane_geometry(rex_bin, block)
  local args = vim.json.encode({
    bounds = bounds,
    window_id = window_id,
    focus = true,
    layout = {
      block = {
        flavor = "com.superlogical.terminal.shell",
        label = "mdd",
        options = { command = command, shell = "none", cwd = vim.fn.getcwd() },
      },
    },
  })
  -- A block ID works wherever a session does, so no REX_SESSION is needed.
  vim.system({ rex_bin, "api", "call", "-s", block, "session.new_layer", args }, { text = true }, function(res)
    if res.code ~= 0 then
      vim.schedule(function()
        vim.notify("mdd: " .. (res.stderr or "session.new_layer failed"), vim.log.levels.ERROR)
      end)
    end
  end)
end

return {
  "folke/snacks.nvim",
  keys = {
    {
      "<leader>md",
      function()
        vim.cmd("silent! update") -- preview what is on disk
        mdd(vim.api.nvim_buf_get_name(0))
      end,
      desc = "Markdown preview (mdd)",
    },
    {
      "<leader>mD",
      function()
        mdd() -- mdd's own picker: list markdown files in the repo
      end,
      desc = "Markdown files (mdd)",
    },
  },
  init = function()
    vim.api.nvim_create_user_command("Mdd", function(args)
      mdd(args.args ~= "" and vim.fn.expand(args.args) or vim.api.nvim_buf_get_name(0))
    end, { nargs = "?", complete = "file", desc = "Preview markdown with mdd" })
  end,
}
