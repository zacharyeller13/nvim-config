return {
    {
        "catgoose/nvim-colorizer.lua",
        event = "BufReadPre",
        opts = {
            filetypes = { "*" },
            options = {
                parsers = {
                    hex = { rrggbbaa = true },
                },
            },
        },
    },
}
