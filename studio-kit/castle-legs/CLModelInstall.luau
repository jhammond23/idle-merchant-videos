-- ServerStorage.CLModelInstall (Claude, 12-14): installs the model builder's kit (studio-kit/castle-legs/model/) at a sha into ReplicatedStorage
-- and rebuilds workspace.CL.Castle at its home: require(SS.CLModelInstall)(sha)
local HS = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
return function(sha)
  local out = {}
  for _, n in ipairs({"ChalkLegs", "WalkingCastle", "ChalkLion"}) do
    local ok, s = pcall(HS.GetAsync, HS, "https://raw.githubusercontent.com/jhammond23/idle-merchant-videos/" .. sha .. "/studio-kit/castle-legs/model/" .. n .. ".luau", true)
    if ok then local old = RS:FindFirstChild(n); if old then old:Destroy() end; local m = Instance.new("ModuleScript"); m.Name = n; m.Source = s; m.Parent = RS; out[#out + 1] = n .. " " .. #s
    else out[#out + 1] = n .. " -- " .. tostring(s):sub(1, 40) end
  end
  local WC = require(RS.WalkingCastle)
  pcall(WC.ChalkLegs.ensureVariants)
  local root = workspace:FindFirstChild("CL")
  local old = root:FindFirstChild("Castle"); if old then old:Destroy() end
  local m = WC.build(1); m.Name = "Castle"
  m:PivotTo(CFrame.new(34000, 22, -260) * CFrame.Angles(0, math.pi, 0)); m.Parent = root
  pcall(WC.pose, m, {draw = 0, stand = 0, walk = 0, sit = 0, t = 0, eyes = 0, awake = 0})
  workspace:SetAttribute("CLModelSha", sha)
  return table.concat(out, ", ") .. " | " .. tostring(WC.VERSION)
end
