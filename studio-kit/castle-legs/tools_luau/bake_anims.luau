-- bake_anims.luau (12-13 v3): bakes Roblox's default R15 animations (KeyframeSequenceProvider, Edit only) into
-- ReplicatedStorage.CLAnims.<name> ModuleScripts: {len, loop, j = {Joint = {{t, x,y,z, qx,qy,qz,qw, style}, ...}}}
-- style 0 linear, 1 constant, 2 eased (cubic). Joint names = the Motor6D/AnimationConstraint names. Re-run if CLAnims is missing.
local KSP = game:GetService("KeyframeSequenceProvider")
local IDS = {walk = 507777826, run = 507767714, idle = 507766666, idle2 = 507766951, cheer = 507770677, point = 507770453, laugh = 507770818, wave = 507770239}
local JOINT = {LowerTorso = "Root", UpperTorso = "Waist", Head = "Neck", LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow", LeftHand = "LeftWrist",
  RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow", RightHand = "RightWrist", LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee", LeftFoot = "LeftAnkle",
  RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee", RightFoot = "RightAnkle"}
local function r(x) x = math.floor(x * 1000 + 0.5) / 1000; if x == 0 then return "0" end; return tostring(x) end
local RS = game:GetService("ReplicatedStorage")
local F = RS:FindFirstChild("CLAnims") or Instance.new("Folder"); F.Name = "CLAnims"; F.Parent = RS
local report = {}
for name, id in pairs(IDS) do
  local ok, ks = pcall(function() return KSP:GetKeyframeSequenceAsync("rbxassetid://" .. id) end)
  if not ok then report[#report + 1] = name .. " FAIL " .. tostring(ks):sub(1, 80) else
    local frames = ks:GetKeyframes(); table.sort(frames, function(a, b) return a.Time < b.Time end)
    local J, len = {}, 0
    for _, kf in ipairs(frames) do
      len = math.max(len, kf.Time)
      for _, p in ipairs(kf:GetDescendants()) do
        if p:IsA("Pose") and JOINT[p.Name] and p.Weight > 0 then
          local jn = JOINT[p.Name]; J[jn] = J[jn] or {}
          local c = p.CFrame; local ax, ang = c:ToAxisAngle(); local s = math.sin(ang / 2)
          local st = (p.EasingStyle == Enum.PoseEasingStyle.Constant) and 1 or ((p.EasingStyle == Enum.PoseEasingStyle.Linear) and 0 or 2)
          table.insert(J[jn], "{" .. table.concat({r(kf.Time), r(c.X), r(c.Y), r(c.Z), r(ax.X * s), r(ax.Y * s), r(ax.Z * s), r(math.cos(ang / 2)), st}, ",") .. "}")
        end
      end
    end
    local parts = {}
    for jn, list in pairs(J) do parts[#parts + 1] = jn .. " = {" .. table.concat(list, ",") .. "}" end
    local src = "-- baked by tools_luau/bake_anims.luau (12-13 v3) from rbxassetid://" .. id .. "\nreturn {len = " .. r(len) .. ", loop = " .. tostring(ks.Loop) .. ", j = {" .. table.concat(parts, ",\n") .. "}}"
    local ms = F:FindFirstChild(name) or Instance.new("ModuleScript"); ms.Name = name; ms.Source = src; ms.Parent = F
    report[#report + 1] = name .. " len " .. r(len) .. " kf " .. #frames .. " src " .. #src
  end
end
return table.concat(report, "\n")
