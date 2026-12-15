local map = vim.keymap.set

map("n", "<leader>A", "<cmd>HurlRunner<CR>", { buf = 0, desc = "Run All requests" })
map("n", "<leader>a", "<cmd>HurlRunnerAt<CR>", { buf = 0, desc = "Run Api request" })
map("n", "<leader>te", "<cmd>HurlRunnerToEntry<CR>", { buf = 0, desc = "Run Api request to entry" })
map("n", "<leader>tE", "<cmd>HurlRunnerToEnd<CR>", { buf = 0, desc = "Run Api request from current entry to end" })
map("n", "<leader>tm", "<cmd>HurlToggleMode<CR>", { buf = 0, desc = "Hurl Toggle Mode" })
map("n", "<leader>tv", "<cmd>HurlVerbose<CR>", { buf = 0, desc = "Run Api in verbose mode" })
map("n", "<leader>tV", "<cmd>HurlVeryVerbose<CR>", { buf = 0, desc = "Run Api in very verbose mode" })
-- Run Hurl request in visual mode
map("v", "<leader>h", ":HurlRunner<CR>", { buf = 0, desc = "Hurl Runner" })
