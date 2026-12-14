---@class DevOps
---@field store DevOpsStore
---@field state DevOpsState
---@field ctx DevOpsContext?
local M = {
    state = {},
}

---@param target string
---@return string[]
local function diff_files(target)
    local files = vim.system({ "git", "diff", "--name-only", target }):wait()
    if files.code ~= 0 then
        vim.notify(("error getting git diff: %s"):format(files.stderr), vim.log.levels.ERROR)
    end
    return vim.split(files.stdout, "\n", { trimempty = true })
end

---@param target string
---@return DevOpsContext?
local function resolve_ctx(target)
    local root = vim.fs.root(vim.fn.getcwd(), ".git")
    if not root then
        vim.notify("no repo_root found, is this a git repo?", vim.log.levels.ERROR)
        return nil
    end
    local branch = vim.system({ "git", "branch", "--show-current" }, { text = true }):wait()
    if branch.code ~= 0 then
        vim.notify(("couldn't get current branch: %s"):format(branch.stderr), vim.log.levels.ERROR)
        return nil
    end
    return { repo_root = root, target = target, source = vim.trim(branch.stdout) }
end

---Load persisted state for current ctx, if any
function M.load()
    if M.ctx then
        M.state = M.store.load(M.ctx) or {}
    end
end

---Save persisted state for current ctx
function M.save()
    if M.ctx then
        M.store.save(M.ctx, M.state)
    end
end

---@param path string
---@param reviewed boolean
function M.set_reviewed(path, reviewed)
    M.state[path] = reviewed
end

---@param path string
---@return boolean
function M.is_reviewed(path)
    return M.state[path] or false
end

---@param tbl table<string,boolean>
---@return Iterator<string,boolean>
local function sorted(tbl)
    local keys = vim.tbl_keys(tbl)
    table.sort(keys)
    local i = 0
    local iter = function()
        i = i + 1
        if keys[i] == nil then
            return nil
        else
            return keys[i], tbl[keys[i]]
        end
    end
    return iter
end

function M.to_qflist()
    local win = vim.api.nvim_tabpage_get_win(0)
    ---@type vim.quickfix.entry[]
    local qf = {}
    for key, val in sorted(M.state) do
        local mark = val and "[✓]" or "[ ]"
        table.insert(qf, { filename = key, text = mark })
    end
    vim.fn.setqflist(qf, "u")
    vim.cmd.copen()
    vim.api.nvim_tabpage_set_win(0, win)
end

---@param target string
---@return integer # count of reviewed files
---@return integer # count of all files in diff
---@return string[] # filenames in diff
function M.status(target)
    local files = diff_files(target)
    local reviewed = 0
    for _, f in ipairs(files) do
        if M.state[f] then
            reviewed = reviewed + 1
        end
    end
    return reviewed, #files, files
end

---@return string[] #git branches
local function branches_for_completion()
    local out = vim.system({ "git", "branch", "-l", "--format=%(refname:short)" }):wait()
    return vim.split(out.stdout, "\n", { trimempty = true })
end

---@param opts? { store: DevOpsStore }
function M.setup(opts)
    opts = opts or {}
    M.store = opts.store or require("custom.devops.store.json")

    vim.api.nvim_create_user_command("DevOpsFiles", function(args)
        local ctx = resolve_ctx(args.args)
        if not ctx then
            M.state = {}
            M.ctx = nil
            return
        end
        M.ctx = ctx

        M.load()
        local files = diff_files(ctx.target)
        for _, f in ipairs(files) do
            M.state[f] = M.state[f] or false
        end

        M.to_qflist()
    end, { nargs = 1, complete = branches_for_completion })

    vim.api.nvim_create_user_command("DevOpsToggle", function()
        local path = vim.fn.expand("%:.")
        if M.state[path] == nil then
            return
        end
        M.set_reviewed(path, not M.is_reviewed(path))
        M.save()
        M.to_qflist()
    end, {})

    vim.keymap.set("n", "<leader>,", vim.cmd.DevOpsToggle, { desc = "DevOpsToggle current file" })
end

return M
