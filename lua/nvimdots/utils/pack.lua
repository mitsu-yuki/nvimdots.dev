local M = {}

---@param repo string "owner/name"
---@param opts? { version?: string|vim.VersionRange, name?: string }
---@return string|vim.pack.Spec
function M.gh(repo, opts)
  local src = "https://github.com/" .. repo
  if not opts then
    return src
  end
  return vim.tbl_extend("force", { src = src }, opts )
end

return M
