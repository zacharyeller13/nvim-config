---@class JsonStore : DevOpsStore
---@field version integer
local M = {
    name = "json",
    version = 1,
}

---@class JsonStoreData
---@field name "json"
---@field version integer
---@field merge_base string
---@field files DevOpsState

local MODE_644 = tonumber("644", 8)
local state_dir = vim.fs.joinpath(vim.fn.stdpath("state"), "devops")

---@param str string
---@return string
local function escape(str)
    local new_str, _ = str:gsub("[^%w._-]", "_")
    return new_str
end

---@param target string
---@return string
local function git_merge_base(target)
    local result = vim.system({ "git", "merge-base", "HEAD", target }, { text = true }):wait()
    if result.code ~= 0 then
        vim.notify("error getting merge-base, setting to empty string", vim.log.levels.WARN)
        return ""
    end
    return vim.trim(result.stdout)
end

---@param ctx DevOpsContext
---@return DevOpsState?
function M.load(ctx)
    local save_file = vim.fs.joinpath(
        state_dir,
        vim.fn.sha256(ctx.repo_root),
        ("%s__%s.%s"):format(escape(ctx.source), escape(ctx.target), "json")
    )
    if not vim.uv.fs_stat(save_file) then
        return
    end

    local fd, err = vim.uv.fs_open(save_file, "r", MODE_644)
    if err then
        vim.notify(err, vim.log.levels.ERROR)
        return
    end
    if not fd then
        vim.notify("no fd returned while reading state", vim.log.levels.ERROR)
        return
    end

    local stat, err = vim.uv.fs_fstat(fd)
    if err then
        vim.notify(err, vim.log.levels.ERROR)
        vim.uv.fs_close(fd)
        return
    end
    if not stat then
        vim.notify("no stat returned while reading state", vim.log.levels.ERROR)
        vim.uv.fs_close(fd)
        return
    end

    local data, err = vim.uv.fs_read(fd, stat.size, 0)
    vim.uv.fs_close(fd)
    if err then
        vim.notify(err, vim.log.levels.ERROR)
        return
    end
    if not data then
        vim.notify("no data returned while reading state", vim.log.levels.ERROR)
        return
    end

    ---@type boolean, JsonStoreData
    local ok, result = pcall(vim.json.decode, data)
    if not ok then
        vim.notify(("unable to decode state, possibly corrupted file: %s"):format(result), vim.log.levels.ERROR)
        return
    end

    return result.files
end

---@param ctx DevOpsContext
---@param state DevOpsState
function M.save(ctx, state)
    local save_file = vim.fs.joinpath(
        state_dir,
        vim.fn.sha256(ctx.repo_root),
        ("%s__%s.%s"):format(escape(ctx.source), escape(ctx.target), "json")
    )
    local merge_base = git_merge_base(ctx.target)

    if vim.fn.mkdir(vim.fs.dirname(save_file), "p") ~= 1 then
        vim.notify("error creating save_file state directory", vim.log.levels.ERROR)
        return
    end
    local fd, err = vim.uv.fs_open(save_file, "w", MODE_644)
    if err then
        vim.notify(err, vim.log.levels.ERROR)
        return
    end
    if not fd then
        vim.notify("no fd returned while writing state", vim.log.levels.ERROR)
        return
    end
    ---@type JsonStoreData
    local save_state = { version = M.version, merge_base = merge_base, files = state, name = M.name }
    vim.uv.fs_write(fd, vim.json.encode(save_state))
    vim.uv.fs_close(fd)
end

return M
