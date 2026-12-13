-- ServerStorage.AUInstall (Claude, 12-12): installs the AU kit from claude-posting-media at a commit sha.
local HS = game:GetService("HttpService")
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local MAP = {AUCommon = RS, AUWorld = RS, AUCast = RS, AUFX = RS, AUEmber = RS, AUShot = RS, AUStills = RS, AUStage = SS, ShotLib_AU1 = RS, ShotLib_AU2 = RS, ShotLib_AU3 = RS, AU_LipSync = RS, AUFaces = RS, AULife = RS, AULook = RS}
return function(sha, only)
  local out = {}
  for name, parent in pairs(MAP) do
    if not only or table.find(only, name) then
      local ok, s = pcall(HS.GetAsync, HS, "https://raw.githubusercontent.com/jhammond23/idle-merchant-videos/" .. sha .. "/studio-kit/aura/" .. name .. ".luau", true)
      if ok then
        -- a fresh instance every install, so a plain require() never returns a stale cached module
        local old = parent:FindFirstChild(name); if old then old:Destroy() end
        local m = Instance.new("ModuleScript"); m.Name = name; m.Source = s; m.Parent = parent
        out[#out + 1] = name .. " " .. #s
      else out[#out + 1] = name .. " -- " .. tostring(s):sub(1, 60) end
    end
  end
  workspace:SetAttribute("AUSha", sha)
  return table.concat(out, "\n")
end
