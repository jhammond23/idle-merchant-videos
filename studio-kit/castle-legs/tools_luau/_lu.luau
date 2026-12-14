local WHO = "Hero"
local ROWS = {{pose = "chalkUp", angles = {0, 45, 90, 135}}, {pose = "chalkUp", angles = {180, 225, 270, 315}}}
-- lineup.luau (12-14): costume proof rows in Edit. Paste as the body of execute_luau with WHO / ROWS set at the top.
-- ROWS = {{pose = "chalkUp", angles = {0, 45, 90, 135}}, {pose = "chalkUp", angles = {180, 225, 270, 315}}}; WHO = "Hero" | "Sister" | "King" | "Prince"
local RS, SS = game.ReplicatedStorage, game.ServerStorage
local CA = require(RS.CLCast:Clone()); CA.ensureCloth()
local K = require(RS.CLCommon:Clone())
local F = workspace:FindFirstChild("Lineup") or Instance.new("Folder"); F.Name = "Lineup"; F.Parent = workspace; F:ClearAllChildren()
local B = {Hero = function(p, f) return CA.clHero(F, p, f) end, Sister = function(p, f) return CA.sister(F, p, f) end, King = function(p, f) return CA.clKing(F, p, f) end, Prince = function(p, f) return CA.clPrince(F, p, f) end}
local base = K.O.sq + Vector3.new(0, 0, 30)
local H = (WHO == "King") and 7.2 or ((WHO == "Sister") and 4.2 or 5.2)
local sp = H * 1.15
for r, row in ipairs(ROWS) do
  for i, a in ipairs(row.angles) do
    local p = base + Vector3.new((i - 2.5) * sp, (2 - r) * (H + 1.6), 0)
    local rr = math.rad(a)
    local m = B[WHO](p, p + Vector3.new(math.sin(rr), 0, math.cos(rr)) * 10)
    CA.pose(m, CA.POSES[row.pose] or {})
  end
end
K.light("cl_noon")
local L = game:GetService("Lighting"); local dof = L:FindFirstChildOfClass("DepthOfFieldEffect"); if dof then dof.Enabled = false end
local cam = workspace.CurrentCamera; cam.CameraType = Enum.CameraType.Scriptable
local c = base + Vector3.new(0, (2 - #ROWS) * (H + 1.6) / 2 + H / 2, 0)
local d = (#ROWS == 1) and H * 2.2 or H * 2.9
cam.FieldOfView = 50
cam.CFrame = CFrame.lookAt(c + Vector3.new(0, 0, d), c)
return "lineup " .. WHO .. " " .. #F:GetChildren()
