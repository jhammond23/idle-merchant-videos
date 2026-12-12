-- ServerStorage.GSInstall (Claude, 12-11): installs the GS kit from claude-posting-media at a commit sha.
local HS = game:GetService("HttpService")
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local MAP = {GSCommon = RS, GSWorld = RS, GSGiant = RS, GSCast = RS, GSStills = RS, GSStage = SS, ShotLib_GS = RS, GS_LipSync = RS, HillGiant = RS}
return function(sha, only)
  local out = {}
  for name, parent in pairs(MAP) do
    if not only or table.find(only, name) then
      local ok, s = pcall(HS.GetAsync, HS, "https://raw.githubusercontent.com/jhammond23/idle-merchant-videos/" .. sha .. "/studio-kit/splinter/" .. name .. ".luau", true)
      if ok then
        local m = parent:FindFirstChild(name) or Instance.new("ModuleScript"); m.Name = name; m.Source = s; m.Parent = parent
        out[#out + 1] = name .. " " .. #s
      else out[#out + 1] = name .. " -- " .. tostring(s):sub(1, 60) end
    end
  end
  return table.concat(out, "\n")
end
