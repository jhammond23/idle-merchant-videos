-- ReplicatedStorage.ShotLib_D1 (Claude, 12-09): the first 6 s of "THE LAST CASTLE DAY 2", two looks.
-- Keys 101-105 = look A (gold dusk). 111-115 = look B (night, torches, cyan eyes).  Times are story seconds from the voice.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("CastleHelp"):Clone())
local M = H.M
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, eout = H.sm, H.lerp, H.eout
local function look(a, b) return CFrame.lookAt(a, b) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local CX, CZ, GY = H.CX, H.CZ, H.GY
local EYES = V3(20000, 53, -70)

local function glowWall(S, sweep, col, width)   -- stones light up in a wave (sweep = course 0..11 or angle index)
  local wall = S.stage:FindFirstChild("StoneWall"); if not wall then return end
  for _, p in ipairs(wall:GetChildren()) do
    if p:IsA("BasePart") then
      local c = p:GetAttribute("C") or 0
      local d = sweep - c
      local on = d > 0 and d < (width or 3)
      p.Material = on and Enum.Material.Neon or Enum.Material.Slate
      p.Color = on and col or (p:GetAttribute("Base") or p.Color)
      if not p:GetAttribute("Base") and not on then p:SetAttribute("Base", p.Color) end
    end
  end
end
local function mk(base, night, t0, t1, fn, fov0, fov1)
  local light = night and "storm" or "sunset"
  L[base + (night and 10 or 0)] = {t0 = t0, t1 = t1, light = light, init = function(S) end, update = function(t, k, S) return fn(t, k, S, night) end, focus = function() return 60 end, focusR = 60, far = 0.2}
end
local GOLD, CYAN = Color3.fromRGB(255, 205, 90), Color3.fromRGB(110, 255, 235)
-- 1  0.00-1.40  FRAME 0: the Bone Giant towering over the wall, eyes lit; crash zoom in
mk(101, false, 0.00, 1.40, function(t, k, S, night)   -- hold: low behind the wall top, giant fills the frame, slow push
  local z = sm(0, 1.4, t)
  local cam = V3(20042, 7.0, 52):Lerp(V3(20038, 8.0, 47), z)
  return look(cam, V3(20008, 54, -5)), lerp(48, 42, z), 0.003
end)
mk(101, true, 0.00, 1.40, function(t, k, S, night)   -- B: skeleton towering over the wall (skull upper-middle, ribcage + shoulders visible), lightning on the cut-in
  S.flashLevel = (t > 0.01 and t < 0.07) and 0.3 or ((t > 0.52 and t < 0.60) and 0.15 or nil)
  local z = sm(0, 1.4, t)
  local cam = V3(19950, 11, 64):Lerp(V3(19954, 12, 58), z)
  return look(cam, V3(19992, 41, -5)), lerp(58, 52, z), 0.003
end)
-- 2  1.40-2.80  a villager runs in through the gate, +1 pops
local function gateShot(t, k, S, night)
  local out, inside = V3(CX, GY, 52), V3(CX, GY, 31)
  H.gate(1)
  local v = S.act("V1")
  if v then M.walk(v, t, 1.45, 2.65, out, inside, {y = GY + (v:GetAttribute("Hip") or 3)}); if t > 2.45 then S.face(v, "smile") end end
  local cam = V3(CX + 4, 4.4, 14):Lerp(V3(CX + 3, 4.8, 16), S.ease(k))
  local vp = v and v:GetPivot().Position or inside
  local plus = S.act("Plus1")
  if plus then
    local u = sm(2.30, 2.50, t)
    if u > 0 then plus.CFrame = CF(vp + V3(0, 3.6 + 0.6 * sm(2.3, 3.0, t), 0), cam) * ANG(0, rad(180), 0); plus.Size = V3(4.4, 2.8, 0.05) * (0.4 + 0.6 * eout(u)) else plus.CFrame = CF(0, -300, 0) end
  end
  if t > 2.30 and once(S, "pop") then H.burst(S, "Spark", vp + V3(0, 4.0, 0), 30) end
  return look(cam, V3(CX, 5.0, 40):Lerp(vp + V3(0, 2.6, 0), 0.55)), 52
end
mk(102, false, 1.40, 2.80, gateShot); mk(102, true, 1.40, 2.80, gateShot)
-- 3  2.80-3.99  the courtyard full of survivors inside the gates
local function crowdShot(t, k, S, night)
  local cam = V3(CX - 4, 11, 40):Lerp(V3(CX - 2, 12.5, 37), S.ease(k))
  for i = 1, 60 do local m = S.act("V" .. i); if not m then break end
    local p = m:GetPivot().Position; H.place(m, V3(p.X, GY, p.Z), H.yaw(V3(p.X, 0, p.Z), cam))
    if t > 2.9 then M.gesture(m, t, "cheer", 2.9 + (i % 7) * 0.06, {loop = true, seed = i}) else M.idle(m, t, i) end end
  return look(cam, V3(CX + 1, 3.5, 16)), 62
end
mk(103, false, 2.80, 3.99, crowdShot); mk(103, true, 2.80, 3.99, crowdShot)
-- 4  4.27-5.30  "Every share": a stone slams into the wall (+1 STONE)
local SLOT_C, SLOT_K = 9, 5
local function stoneShot(t, k, S, night)
  local wall = S.stage:FindFirstChild("StoneWall")
  local target = wall and wall:FindFirstChild("S" .. (SLOT_C * 76 + SLOT_K + 1))
  local cf = target and target.CFrame or CF(CX, 8, 44)
  local fly = S.act("FlyStone")
  local hit = 4.62
  if target then target.Transparency = (t >= hit) and 0 or 1 end
  if fly then
    local u = clamp((t - 4.27) / (hit - 4.27), 0, 1)
    if t < hit then fly.CFrame = (cf * CF(0, 13 * (1 - u) ^ 2, -20 * (1 - u))) * ANG(u * 3, 0, u * 2); fly.Size = V3(3.1, 1.15, 3.0); fly.Material = Enum.Material.Neon; fly.Color = GOLD
    else fly.CFrame = CF(0, -300, 0) end
  end
  if t >= hit and once(S, "slam") then H.burst(S, "Dust", cf.Position + V3(0, 0, 1), 40); H.burst(S, "Spark", cf.Position, 25) end
  local plus = S.act("Plus1")
  if plus then local u = sm(hit, hit + 0.2, t); local cam0 = cf.Position + cf.LookVector * 8
    if u > 0 then plus.CFrame = CF(cf.Position + cf.LookVector * 2 + V3(0, 3.0 + 0.8 * sm(hit, hit + 0.7, t), 0), cam0 + V3(0, 2, 0)) * ANG(0, rad(180), 0); plus.Size = V3(6.5, 2.2, 0.05) * (0.4 + 0.6 * eout(u)) else plus.CFrame = CF(0, -300, 0) end end
  if t >= hit then glowWall(S, (t - hit) * 14 + SLOT_C - 1, night and CYAN or GOLD, 2) end
  local cam = (cf * CF(-11, -1.0, -30)).Position:Lerp((cf * CF(-9, -0.5, -26)).Position, S.ease(k)) + V3(0.15 * sin(t * 40) * sm(hit, hit + 0.05, t) * (1 - sm(hit + 0.05, hit + 0.3, t)), 0, 0)
  return look(cam, cf.Position + V3(0, 3.0, 0)), 66, (t >= hit and t < hit + 0.25) and 0.03 or 0
end
mk(104, false, 4.27, 5.30, stoneShot); mk(104, true, 4.27, 5.30, stoneShot)
-- 5  5.30-6.27  "is a stone in our wall": the whole wall lights up in a wave, tilt up
local function wallShot(t, k, S, night)
  local sweep = lerp(-1, 14, sm(5.30, 6.0, t))
  glowWall(S, sweep, night and CYAN or GOLD, 3.5)
  local cam = V3(CX + 24, 9.0, 80):Lerp(V3(CX + 18, 10.0, 74), S.ease(k))
  local tgt = V3(CX + 4, lerp(7, 32, sm(5.30, 6.2, t)), 30)
  return look(cam, tgt), 64
end
mk(105, false, 5.30, 6.27, wallShot); mk(105, true, 5.30, 6.27, wallShot)
return L
