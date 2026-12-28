local M = {
    "sudo-tee/opencode.nvim",
    dependencies = {
        -- Optional: choose a picker you already use, or keep vim.ui.select.
        ---@module 'snacks'
        { "folke/snacks.nvim", lazy = false, priority = 1000, opts = { input = {}, picker = {} } },
        "nvim-telescope/telescope.nvim",
        -- Optional: use your configured completion engine, or built-in completion.
        "saghen/blink.cmp",
        "MeanderingProgrammer/render-markdown.nvim",
    },
    ---@type OpencodeConfig
    ---@diagnostic disable-next-line: missing-fields
    opts = {
        preferred_picker = "telescope",
        default_mode = "plan",
        keymap = {
            editor = {
                ["<C-.>"] = {
                    "toggle",
                    desc = "Toggle Opencode window",
                },
            },
        },
    },
}

return M
