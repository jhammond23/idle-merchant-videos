local m = game.ServerStorage:FindFirstChild("CLInstall") or Instance.new("ModuleScript"); m.Name = "CLInstall"; m.Source = [==[-- ServerStorage.CLInstall (Claude, 12-14): installs the CL kit from claude-posting-media at a commit sha: require(SS.CLInstall)(sha, {names})
local HS = game:GetService("HttpService")
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local MAP = {CLCommon = RS, CLWorld = RS, CLCast = RS, CLFaces = RS, CLLife = RS, CL_LipSync = RS, CLFX = RS, CLShot = RS, CLStills = RS,
  ShotLib_CL1 = RS, ShotLib_CL2 = RS, ShotLib_CL3 = RS, CLStage = SS}
return function(sha, only)
  local out = {}
  for name, parent in pairs(MAP) do
    if not only or table.find(only, name) then
      local ok, s = pcall(HS.GetAsync, HS, "https://raw.githubusercontent.com/jhammond23/idle-merchant-videos/" .. sha .. "/studio-kit/castle-legs/" .. name .. ".luau", true)
      if ok then
        local old = parent:FindFirstChild(name); if old then old:Destroy() end
        local m = Instance.new("ModuleScript"); m.Name = name; m.Source = s; m.Parent = parent
        out[#out + 1] = name .. " " .. #s
      else out[#out + 1] = name .. " -- " .. tostring(s):sub(1, 60) end
    end
  end
  workspace:SetAttribute("CLSha", sha)
  return table.concat(out, "\n")
end
]==]; m.Parent = game.ServerStorage
return require(m:Clone())("bfe3e0779b832d47098b8fe5fc80973561f683b6", {"CLCommon", "CLWorld", "CLCast", "CLFaces", "CLLife"})
