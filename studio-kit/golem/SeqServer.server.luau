-- ServerScriptService.SeqServer (Claude, 12-07): stages shots on request during a sequence take.
-- Active only when workspace attribute "Seq" is set (e.g. "1,2,3").
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
if not workspace:GetAttribute("Seq") then return end
local G = require(game.ServerStorage:WaitForChild(workspace:GetAttribute("StageModule") or "GolemStage"))
local rf = Instance.new("RemoteFunction"); rf.Name = "StageShot"; rf.Parent = RS
local fp = workspace:GetAttribute("FocusPos") or Vector3.new(7960, 10, 0)
local focus = Instance.new("Part"); focus.Name = "FilmFocus"; focus.Anchored = true; focus.CanCollide = false; focus.CanQuery = false
focus.Transparency = 1; focus.Size = Vector3.one; focus.Position = fp; focus.Parent = workspace
local function setf(p) p.ReplicationFocus = focus end
Players.PlayerAdded:Connect(setf); for _, p in Players:GetPlayers() do setf(p) end
rf.OnServerInvoke = function(_, n)
  G = require(game.ServerStorage:WaitForChild(workspace:GetAttribute("StageModule") or "GolemStage"):Clone())
  G.clear()
  local f = G.SHOTS[n]
  if f then local ok, e = pcall(f); if not ok then warn("STAGE ERR " .. n .. ": " .. tostring(e)) end end
  for _, m in ipairs(workspace.Stage:GetChildren()) do
    if m:IsA("Model") then pcall(function() m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end) end
  end
  return #workspace.Stage:GetChildren()
end
