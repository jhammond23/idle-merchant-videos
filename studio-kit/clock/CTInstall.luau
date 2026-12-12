-- ServerStorage.CTInstall (Claude, 12-12): installs the CT kit from claude-posting-media at a commit sha.
local HS = game:GetService("HttpService")
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local MAP = {CTCommon = RS, CTWorld = RS, CTCast = RS, CTFX = RS, CTEmber = RS, CTShot = RS, CTStills = RS, CTStage = SS, ShotLib_CT1 = RS, ShotLib_CT2 = RS, ShotLib_CT3 = RS, CT_LipSync = RS}
return function(sha, only)
  local out = {}
  for name, parent in pairs(MAP) do
    if not only or table.find(only, name) then
      local ok, s = pcall(HS.GetAsync, HS, "https://raw.githubusercontent.com/jhammond23/idle-merchant-videos/" .. sha .. "/studio-kit/clock/" .. name .. ".luau", true)
      if ok then
        local m = parent:FindFirstChild(name) or Instance.new("ModuleScript"); m.Name = name; m.Source = s; m.Parent = parent
        out[#out + 1] = name .. " " .. #s
      else out[#out + 1] = name .. " -- " .. tostring(s):sub(1, 60) end
    end
  end
  workspace:SetAttribute("CTSha", sha)
  return table.concat(out, "\n")
end
