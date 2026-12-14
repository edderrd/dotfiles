return {
  "christoomey/vim-tmux-navigator",
  enabled = vim.env.TMUX ~= nil and vim.env.TMUX ~= "",
  keys = {
    { "<c-k>", ":wincmd k<cr>" },
    { "<c-j>", ":wincmd j<cr>" },
    { "<c-h>", ":wincmd h<cr>" },
    { "<c-l>", ":wincmd l<cr>" },
  },
}
