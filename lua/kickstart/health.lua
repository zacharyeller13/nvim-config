--[[
--
-- This file is not required for your own configuration,
-- but helps people determine if their system is setup correctly.
--
--]]

local check_version = function()
    local verstr = ("%s.%s.%s"):format(vim.version().major, vim.version().minor, vim.version().patch)

    if vim.version.cmp(vim.version(), { 0, 13, 0 }) >= 0 then
        vim.health.ok(("Neovim version is: '%s'"):format(verstr))
    else
        vim.health.error(("Neovim out of date: '%s'. Upgrade to latest stable or nightly"):format(verstr))
    end
end

local check_external_reqs = function()
    -- Basic utils: `git`, `make`, `unzip`
    for _, exe in ipairs({ "git", "make", "unzip", "rg" }) do
        local is_executable = vim.fn.executable(exe) == 1
        if is_executable then
            vim.health.ok(("Found executable: '%s'"):format(exe))
        else
            vim.health.warn(("Could not find executable: '%s'"):format(exe))
        end
    end

    return true
end

return {
    check = function()
        vim.health.start("kickstart.nvim")

        vim.health.info([[NOTE: Not every warning is a 'must-fix' in `:checkhealth`

  Fix only warnings for plugins and languages you intend to use.
    Mason will give warnings for languages that are not installed.
    You do not need to install, unless you want to use those languages!]])

        vim.health.info("System Information: " .. vim.inspect(vim.uv.os_uname()))

        check_version()
        check_external_reqs()
    end,
}
