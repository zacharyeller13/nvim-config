---@alias DevOpsState table<string,boolean>

---@class DevOpsContext
---@field repo_root string absolute path to git repo
---@field target string diff target/destination branch
---@field source string diff source branch

---@class DevOpsStore
---@field name string
---@field load fun(ctx: DevOpsContext): DevOpsState?
---@field save fun(ctx: DevOpsContext, state: DevOpsState)
