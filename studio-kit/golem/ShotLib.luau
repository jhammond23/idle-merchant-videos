-- ReplicatedStorage.ShotLib (Claude, 12-07): merges every ShotLib_* part (fresh copies, so parts can be hot-swapped)
local L = {}
for _, m in ipairs(script.Parent:GetChildren()) do
  if m:IsA("ModuleScript") and m.Name:match("^ShotLib_") then
    local ok, part = pcall(require, m:Clone())
    if ok and type(part) == "table" then for k, v in pairs(part) do L[k] = v end else warn("SHOTLIB PART ERR " .. m.Name .. " " .. tostring(part)) end
  end
end
return L
