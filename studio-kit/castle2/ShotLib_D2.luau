-- ReplicatedStorage.ShotLib_D2 (Claude, 12-09): shots 6-32 of "THE LAST CASTLE DAY 2". Keys = 200 + plan shot number. All night storm.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("CastleHelp"):Clone())
local M = H.M
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp, sqrt, floor = math.rad, math.sin, math.cos, math.clamp, math.sqrt, math.floor
local sm, lerp, eout = H.sm, H.lerp, H.eout
local function look(a, b) return CFrame.lookAt(a, b) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local CX, CZ, GY, WY = H.CX, H.CZ, H.GY, 9.0
local GOLD, CYAN = Color3.fromRGB(255, 205, 90), Color3.fromRGB(110, 255, 235)
local function polar(a, r) return V3(CX + sin(rad(a)) * r, 0, CZ + cos(rad(a)) * r) end
local PRE = {}
local function mk(n, t0, t1, fn) L[n] = {t0 = t0, t1 = t1, light = "storm", init = function(S) pcall(function() workspace.Terrain.Decoration = false end); if PRE[n] then pcall(PRE[n], S) end end, settle = 1.0, update = function(t, k, S) if workspace.Terrain.Decoration then workspace.Terrain.Decoration = false end return fn(t, k, S) end, focus = function() return 60 end, focusR = 60, far = 0.2} end
local function face(m, target) if not m then return end local p = m:GetPivot().Position; local hip = m:GetAttribute("Hip") or 3; H.place(m, V3(p.X, p.Y - hip, p.Z), H.yaw(p, target)) end
local function hide(p) if p then p.CFrame = CF(0, -300, 0) end end
local function cache(S, key, fn) local c = S["_c" .. key]; if not c then c = fn(); S["_c" .. key] = c end; return c end
local function popTag(S, name, pos, cam, t, t0, size, rise)
  local p = S.act(name); if not p then return end
  local u = sm(t0, t0 + 0.2, t)
  if u <= 0 then hide(p) return end
  p.CFrame = CF(pos + V3(0, (rise or 0.8) * sm(t0, t0 + 0.8, t), 0), cam) * ANG(0, rad(180), 0); p.Size = size * (0.4 + 0.6 * eout(u))
end
local function giant() return workspace:FindFirstChild("BoneGiant") end
local GX = CX - 12
local function giantY(dy, z, x) local g = giant(); if g then g:PivotTo(CF(x or GX, GY + dy, z or 100)) end end
local function stones(S) return cache(S, "stones", function() local a = {}; local w = S.stage:FindFirstChild("StoneWall"); if w then for _, p in ipairs(w:GetChildren()) do local i = p:GetAttribute("Idx"); if i then a[i] = p end end end; return a end) end
local function mobStep(S, t, mode, t0)
  local mob = S.stage:FindFirstChild("Mob"); if not mob then return end
  local kids = cache(S, "mob", function() return mob:GetChildren() end)
  local dt = t - (t0 or 0)
  for i, m in ipairs(kids) do
    local x, z0, ph = m:GetAttribute("X"), m:GetAttribute("Z0"), m:GetAttribute("Ph")
    local dx = x - CX; local zs = sqrt(math.max(44.6 ^ 2 - dx * dx, 0)) + ((i * 7) % 6) * 0.9
    local z, y, lean = z0, 0, 0
    if mode == "run" then
      z = math.max(zs, z0 - 30 * (0.8 + 0.2 * ((i % 5) / 4)) * math.max(dt, 0)); local run = z > zs + 0.1
      y = run and math.abs(sin(t * 15 + ph)) * 0.5 or math.abs(sin(t * 9 + ph)) * 0.15; lean = run and -0.18 or 0.05 * sin(t * 12 + ph)
    else
      z = zs + (z0 - 50) * 0.35; y = math.abs(sin(t * 5 + ph)) * 0.12
    end
    local sc = m:GetAttribute("Sc") or 1
    local p = m:GetPivot(); local yaw = H.yaw(V3(x, 0, z), V3(CX, 0, 0)) - math.pi
    m:PivotTo(CF(x, GY + 2.6 * sc + y, z) * ANG(0, yaw + math.pi, 0) * ANG(lean, 0, 0))
  end
end
local function dust(S, name, pos, n) H.burst(S, name, pos, n) end

-- 6  6.44-8.32  a loaf drops into the crate, +1 BREAD
mk(206, 6.44, 8.32, function(t, k, S)
    local v = S.act("V1"); local crate = V3(CX + 14, GY + 1.0, 22)
  if v then face(v, crate); M.idle(v, t, 1); if t > 7.45 then S.face(v, "smile") end end
  local vp = v and v:GetPivot().Position or V3(CX + 17.8, 5, 22.2)
  local dir = (crate - vp) * V3(1, 0, 1); dir = dir.Magnitude > 0 and dir.Unit or V3(1, 0, 0)
  local hand = vp + dir * 1.5 + V3(0, 1.1, 0)
  local loaf = S.act("FlyLoaf")
  if loaf then
    local u = sm(6.9, 7.45, t)
    local pos = hand:Lerp(crate, u) + V3(0, 3.0 * sin(u * math.pi), 0)
    if t < 7.45 then loaf.CFrame = CF(pos, pos + dir) * ANG(u * 4, 0, 0) else loaf.CFrame = CF(crate + V3(0, 0.2, 0), crate + dir) end
  end
  if t > 7.45 and once(S, "thud") then H.burst(S, "Dust", crate, 5); H.burst(S, "Spark", crate + V3(0, 1, 0), 22) end
  local cam = V3(CX + 14.5, 9.0, 31.5):Lerp(V3(CX + 15.0, 8.4, 30.0), S.ease(k))
  popTag(S, "Plus1", crate + V3(0, 3.0, 0), cam, t, 7.5, V3(4.8, 1.6, 0.05))
  return look(cam, V3(CX + 15.8, 2.9, 22.0)), 50
end)
-- 7  8.39-10.40  shares race to 836: stones fly into the wall
mk(207, 8.39, 10.40, function(t, k, S)
  local st = stones(S); local n = floor(40 + 796 * sm(8.40, 10.15, t))
  for i = 1, 836 do local p = st[i]; if p then
    if i > n then p.Transparency = 1 else p.Transparency = 0; local hot = i > n - 55 and t < 10.2
      p.Material = hot and Enum.Material.Neon or Enum.Material.Slate; p.Color = hot and CYAN or (p:GetAttribute("Base") or p.Color); if not p:GetAttribute("Base") and not hot then p:SetAttribute("Base", p.Color) end end end end
  local cam = V3(CX - 36, 12, 78):Lerp(V3(CX - 28, 13, 73), S.ease(k))
  return look(cam, V3(CX - 8, 19, 44)), 64
end)
-- 8  10.40-12.58  finished wall, torches
mk(208, 10.40, 12.58, function(t, k, S)
  local cam = V3(CX - 40, 7, 80):Lerp(V3(CX - 30, 8.5, 84), S.ease(k))
  return look(cam, V3(CX - 14, 9, 44)), 60
end)
-- 9  12.65-14.70  bread counter to 353, loaves stacked, dolly
mk(209, 12.65, 14.70, function(t, k, S)
  local pile = S.stage:FindFirstChild("Pile"); local kids = cache(S, "pile", function() return pile and pile:GetChildren() or {} end)
  local n = floor(353 * sm(12.7, 14.3, t)); for i, p in ipairs(kids) do p.Transparency = (tonumber(p.Name:sub(2)) or i) > n and 1 or 0 end
  local cam = V3(CX - 10, 6.0, 19):Lerp(V3(CX - 4, 6.4, 20), S.ease(k))
  return look(cam, V3(CX + 14, 3.8, 22)), 56
end)
-- 10  14.70-16.74  wide huge pile, villagers carrying loaves
mk(210, 14.70, 16.74, function(t, k, S)
  for i = 1, 6 do
    local v = S.act("V" .. i); local loaf = S.act("CL" .. i)
    if v then
      local p0, p1 = V3(CX - 8 + i * 1.2, GY, 32 - i * 1.4), V3(CX + 10 + i * 0.8, GY, 23 + i * 0.3)
      M.walk(v, t, 14.7 + i * 0.06, 16.5, p0, p1, {y = GY + (v:GetAttribute("Hip") or 3)})
      local vp = v:GetPivot().Position; local f = (p1 - p0).Unit
      if loaf then loaf.CFrame = CF(vp + f * 1.1 + V3(0, 0.9, 0), vp + f * 3) end
    end
  end
  local cam = V3(CX - 7, 10, 35):Lerp(V3(CX - 3, 10.5, 33), S.ease(k))
  return look(cam, V3(CX + 14, 3.5, 22)), 64
end)
-- 11  16.77-18.81  Pebble (Astra's snail, saddle and cannon hidden) munching a loaf, four crusts
local PC11 = require(RS:WaitForChild("PebbleCannon"))
local function munchRig(S)
  local pp = V3(CX + 5, GY, 22)
  return cache(S, "pc", function()
    for _, c in ipairs(S.stage:GetChildren()) do if c.Name == "PebbleCannon" then c:Destroy() end end
    for _, c in ipairs(workspace:GetChildren()) do if c.Name == "PebbleCannon" then c:Destroy() end end
    local r = PC11.new(S.stage, CFrame.lookAt(pp, pp + V3(0, 0, 1)))
    r.aim(14, 0)
    for _, g in ipairs({"Saddle carriage", "Swivel", "Recoil barrel"}) do local m = r.Model:FindFirstChild(g); if m then for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CFrame = p.CFrame + V3(0, -300, 0) end end end end
    for _, p in ipairs(r.Model:GetDescendants()) do if p:IsA("BasePart") and p.Material ~= Enum.Material.Neon then p.Color = p.Color:Lerp(Color3.new(0, 0, 0), 0.42) end end
    return r
  end), pp
end
PRE[211] = function(S) munchRig(S) end
mk(211, 16.77, 18.81, function(t, k, S)
  local r, pp = munchRig(S)
  local bob = 0.12 * math.abs(sin(t * 9))
  r.Model:PivotTo(CFrame.lookAt(pp + V3(0, bob, 0), pp + V3(0, bob, 1)) * ANG(0.05 * sin(t * 5), 0.06 * sin(t * 3), 0))
  local loaf = S.act("Munch")
  if loaf then local s = 1 - 0.8 * sm(16.9, 18.3, t); loaf.Size = V3(1.9, 1.0, 1.0) * s; loaf.CFrame = CF(pp + V3(0.1 * sin(t * 12), 1.5, 3.9), pp + V3(0, 1.5, 7)) end
  for i = 1, 4 do local c = S.act("Crust" .. i); if c then local u = sm(17.4 + i * 0.2, 17.6 + i * 0.2, t)
    if u > 0 then c.CFrame = CF(pp + V3(-1.4 + i * 0.7, 0.25, 4.2 + (i % 2) * 0.6), pp + V3(0, 0.2, 8)) * ANG(0, i, 0) else hide(c) end end end
  local cam = V3(CX + 9.5, 3.6, 33):Lerp(V3(CX + 8.8, 3.4, 32), S.ease(k))
  return look(cam, pp + V3(0, 2.0, 1.5)), 48
end)
-- 12  19.38-21.80  the crowd pours through the gate
mk(212, 19.38, 21.80, function(t, k, S)
  H.gate(1)
  for i = 1, 36 do local v = S.act("V" .. i); if v then
    local ta = 18.4 + (i % 12) * 0.13; local x0 = CX + ((i * 37) % 17 - 8) * 0.9
    local p0, p1 = V3(x0, GY, 50 + (i % 6) * 3.2 + floor(i / 12) * 4), V3(x0 + ((i % 7) - 3) * 1.6, GY, 24 + (i % 9) * 1.4)
    M.walk(v, t, ta, ta + 3.8, p0, p1, {y = GY + (v:GetAttribute("Hip") or 3)})
  end end
  local cam = V3(CX + 3, 4.4, 11):Lerp(V3(CX + 1, 4.6, 13), S.ease(k))
  return look(cam, V3(CX, 5, 46)), 64
end)
-- 13  21.80-24.19  packed courtyard, wide
mk(213, 21.80, 24.19, function(t, k, S)
  local cam = V3(CX + 35, 13, 6):Lerp(V3(CX + 33, 14.5, 10), S.ease(k))
  H.crowd(S, t, "cheer", 22.0, nil, cam)
  return look(cam, V3(CX, 2.5, 14)), 64
end)
-- 14  24.34-26.74  midnight: 500 skeletons slam the wall
mk(214, 24.34, 26.74, function(t, k, S)
  mobStep(S, t, "run", 24.34)
  local cam = V3(CX + 26, 12, 116):Lerp(V3(CX + 22, 11, 106), S.ease(k))
  local hit = t > 25.7
  if hit and once(S, "slam") then for a = -34, 34, 17 do local p = polar(a, 44.5); H.burst(S, "Dust", V3(p.X, 4, p.Z), 25) end; H.burst(S, "Spark", V3(CX, 6, 45), 40) end
  local sh = (t > 25.7 and t < 26.1) and 0.07 or 0.012
  return look(cam, V3(CX - 2, 5, 46)), 58, sh
end)
-- 15  26.95-28.44  close on a stone: a skeleton bonks off and tumbles
mk(215, 26.95, 28.44, function(t, k, S)
  local a = -20; local out = V3(sin(rad(a)), 0, cos(rad(a))); local tan = V3(cos(rad(a)), 0, -sin(rad(a)))
  local base = polar(a, 0); local function at(r, y) return V3(CX + out.X * r, y, CZ + out.Z * r) end
  local sk = S.act("Sk1"); local hip = sk and (sk:GetAttribute("Hip") or 3) or 3
  local hitT = 27.40
  if sk then
    if t < hitT then
      M.walk(sk, t, 26.55, hitT, at(64, GY), at(45.2, GY), {y = GY + hip}); face(sk, at(0, GY))
    else
      local u = clamp((t - hitT) / 0.9, 0, 1); local r = 45.2 + 6 * eout(u); local y = GY + hip + 3.5 * 4 * u * (1 - u)
      sk:PivotTo(CF(CX + out.X * r, y, CZ + out.Z * r) * ANG(0, H.yaw(V3(0, 0, 0), -out), 0) * ANG(-u * 4.5, 0, u * 1.2))
    end
  end
  if t >= hitT and once(S, "bonk") then H.burst(S, "Spark", at(44.3, 4.8), 40); H.burst(S, "Dust", at(44.0, 4.0), 18) end
  local cam = at(53, 6.0) + tan * 12
  return look(cam, at(47.5, 5.0)), 56, (t >= hitT and t < hitT + 0.2) and 0.04 or 0.004
end)
-- 16  29.04-30.80  archers raise bows, volley (on the wall top, y 15)
local WT = 15.0
mk(216, 29.04, 30.80, function(t, k, S)
  for i = 1, 6 do
    local v = S.act("V" .. i); local bow = S.act("Bow" .. i); local arrow = S.act("Arrow" .. i)
    local a = 24 + i * 4.4; local pos = polar(a, 42.3); local outDir = V3(sin(rad(a)), 0, cos(rad(a)))
    if v then
      face(v, pos + outDir * 20); M.idle(v, t, i)
      local aim = sm(29.3 + i * 0.04, 29.9, t); H.arm(v, 100 * aim, 5)
      if bow then local hand = v:FindFirstChild("RightHand"); local hp = hand and hand.Position or (pos + V3(0, WT + 3, 0))
        bow.PrimaryPart.CFrame = CF(hp + outDir * 0.3, hp + outDir * 4); local b = bow:FindFirstChild("B"); local s2 = bow:FindFirstChild("S")
        if b then b.CFrame = bow.PrimaryPart.CFrame * CF(0, 1.4, 0.15) * ANG(0.5, 0, 0) end; if s2 then s2.CFrame = bow.PrimaryPart.CFrame * CF(0, 0, 0.3) end end
      local tf = 30.1 + i * 0.03; local u = (t - tf) / 0.85
      if arrow then if u > 0 and u < 1 then local st0 = V3(pos.X, WT + 3.4, pos.Z); local sp = st0 + outDir * (u * 70) + V3(0, 16 * sin(u * math.pi), 0)
          local nx = st0 + outDir * ((u + 0.02) * 70) + V3(0, 16 * sin((u + 0.02) * math.pi), 0); arrow.Size = V3(0.18, 0.18, 4.0); arrow.CFrame = CFrame.lookAt(sp, nx) else hide(arrow) end end
    end
  end
  local cam = polar(18, 56):Lerp(polar(22, 53), S.ease(k)) + V3(0, 17.5, 0)
  return look(cam, polar(34, 42.3) + V3(0, WT + 2.2, 0)), 58
end)
-- helper: Pebble (Astra's snail + cannon rig, PebbleCannon module) stands on the wall top
local PC = require(RS:WaitForChild("PebbleCannon"))
local PEB_A = -26
local PSC = 1.0
local function outV(a) return V3(sin(rad(a)), 0, cos(rad(a))) end
local function tanV(a) return V3(cos(rad(a)), 0, -sin(rad(a))) end
local function rigOnWall(S)
  local pos = polar(PEB_A, 42.3); local out = outV(PEB_A)
  return cache(S, "pc", function()
    for _, c in ipairs(S.stage:GetChildren()) do if c.Name == "PebbleCannon" then c:Destroy() end end
    for _, c in ipairs(workspace:GetChildren()) do if c.Name == "PebbleCannon" then c:Destroy() end end
    local r = PC.new(S.stage, CFrame.lookAt(V3(pos.X, WT, pos.Z), V3(pos.X, WT, pos.Z) + out))
    r.Model:ScaleTo(PSC); r.aim(14, 0)
    for _, p in ipairs(r.Model:GetDescendants()) do if p:IsA("BasePart") and p.Material ~= Enum.Material.Neon then p.Color = p.Color:Lerp(Color3.new(0, 0, 0), 0.42) end end
    return r
  end), V3(pos.X, WT, pos.Z), pos
end
local function saddleParts(S, r) return cache(S, "sp", function() local a = {}
  for _, n in ipairs({"Saddle carriage", "Swivel", "Recoil barrel"}) do local g = r.Model:FindFirstChild(n); if g then for _, p in ipairs(g:GetDescendants()) do if p:IsA("BasePart") then a[#a + 1] = {p, p.CFrame} end end end end
  return a end) end
for _, n in ipairs({217, 218, 219}) do PRE[n] = function(S) local r = rigOnWall(S); if n == 217 then saddleParts(S, r) end end end
-- 17  30.80-32.59  cannon clicks onto Pebble's shell
mk(217, 30.80, 32.59, function(t, k, S)
  local r, foot, pos0 = rigOnWall(S); local out, tan = outV(PEB_A), tanV(PEB_A)
  local u = sm(31.0, 31.45, t); local y = lerp(4.5, 0.0, u * u) * PSC
  for _, it in ipairs(saddleParts(S, r)) do it[1].CFrame = it[2] + V3(0, y, 0) end
  if t > 31.45 and once(S, "click") then H.burst(S, "Spark", foot + V3(0, 3.4 * PSC, 0), 30) end
  local cam = (foot + out * 6.5 + tan * 8.5 + V3(0, 4.6, 0)):Lerp(foot + out * 5.5 + tan * 7.5 + V3(0, 4.3, 0), S.ease(k))
  return look(cam, foot + V3(0, 2.9 * PSC, 0)), 46
end)
-- 18  32.74-34.50  KING HURLEY plates on wall and on Pebble's saddle
mk(218, 32.74, 34.50, function(t, k, S)
  local r, foot, pos0 = rigOnWall(S); local out, tan = outV(PEB_A), tanV(PEB_A)
  local kpos = polar(PEB_A - 6, 42.3); local mid = (foot + V3(kpos.X, WT, kpos.Z)) / 2
  local cam = (mid + out * 13.5 + tan * 10 + V3(0, 5.8, 0)):Lerp(mid + out * 12.5 + tan * 9 + V3(0, 5.5, 0), S.ease(k))
  local kg = S.act("King"); if kg then H.place(kg, V3(kpos.X, WT, kpos.Z), H.yaw(kpos, kpos + out * 10)); M.idle(kg, t, 3) end
  local kp = S.act("KingPlate")
  if kp and kg then local u = sm(33.3, 33.6, t); if u > 0 then kp.CFrame = CF(V3(kpos.X, WT + 8.0, kpos.Z), cam) * ANG(0, rad(180), 0); kp.Size = V3(8, 1.8, 0.25) * (0.5 + 0.5 * eout(u)) else hide(kp) end end
  return look(cam, foot:Lerp(V3(kpos.X, WT, kpos.Z), 0.55) + V3(0, 5.0, 0)), 58
end)
-- 19  34.89-36.40  cannon fires, misses
mk(219, 34.89, 36.40, function(t, k, S)
  mobStep(S, t, "stand", 34)
  local out, tan = outV(PEB_A), tanV(PEB_A)
  local r, foot, pos0 = rigOnWall(S)
  local fire = 35.25
  local b = S.act("Ball"); hide(b)
  if t >= fire then
    local shot = cache(S, "shot", function() return r.fire(foot + out * 95 + V3(0, 14, 0)) end)
    shot:seek(clamp(t - fire, 0, shot.duration))
  end
  local muzzle = foot + out * 2.7 * PSC + V3(0, 4.8 * PSC, 0)
  if t > fire and once(S, "fire") then H.burst(S, "Dust", muzzle, 24) end
  local cam = foot - tan * 12.5 + out * 3 + V3(0, 4.6, 0)
  popTag(S, "Miss", muzzle + out * 14 + V3(0, 6, 0), cam, t, 35.95, V3(6, 2.2, 0.05), 1.2)
  return look(cam, foot + out * 1.4 + V3(0, 4.6, 0)), 54
end)
-- 20  36.40-38.30  ball ricochets off three skulls
mk(220, 36.40, 38.30, function(t, k, S)
  mobStep(S, t, "stand", 36)
  local kids = cache(S, "mob", function() return S.stage.Mob:GetChildren() end)
  local P = {V3(CX - 9, 0, 58), V3(CX + 0.5, 0, 55), V3(CX + 9, 0, 59)}; local T = {36.95, 37.45, 37.95}
  local sk = {}
  for i = 1, 3 do local m = kids[i]; sk[i] = m
    local fall = clamp((t - T[i]) / 0.7, 0, 1); local x, z = P[i].X, P[i].Z
    m:PivotTo(CF(x, GY + 2.6 + 3.5 * 4 * fall * (1 - fall) * 0.3, z + 2.5 * fall) * ANG(fall * 1.45, 0, 0)) end
  local pts = {V3(CX - 17, 14, 68), V3(P[1].X, 6.7, P[1].Z), V3(P[2].X, 6.7, P[2].Z), V3(P[3].X, 6.7, P[3].Z), V3(CX + 24, 15, 70)}
  local ts = {36.50, T[1], T[2], T[3], 38.30}
  local b = S.act("Ball")
  for i = 1, 4 do if t >= ts[i] and t < ts[i + 1] then local u = (t - ts[i]) / (ts[i + 1] - ts[i]); local ar = (i == 1) and 0 or 3.5
    if b then b.CFrame = CF(pts[i]:Lerp(pts[i + 1], u) + V3(0, ar * 4 * u * (1 - u), 0)) end end end
  for i = 1, 3 do if t >= T[i] and once(S, "h" .. i) then H.burst(S, "Spark", pts[i + 1], 30); H.flash(S, "Flash", t, T[i], pts[i + 1], 3, 0.2) end end
  local cam = V3(CX - 2, 5.2, 76):Lerp(V3(CX + 1, 5.6, 74), S.ease(k))
  return look(cam, V3(CX, 6.4, 57)), 52
end)
-- 21  38.74-40.19  the graveyard ground splits
local GV = V3(GX, GY, 92)
mk(221, 38.74, 40.19, function(t, k, S)
  local cr = S.stage:FindFirstChild("Cracks"); local kids = cache(S, "cr", function() return cr and cr:GetChildren() or {} end)
  local grow = sm(38.8, 39.7, t); local rock = 0
  for _, p in ipairs(kids) do
    if p.Name:sub(1, 2) == "Cr" then local a, len = p:GetAttribute("A"), p:GetAttribute("Len"); local d = V3(sin(a), 0, cos(a)); local L2 = len * grow
      p.Size = V3(0.2 + grow * 0.25, 0.15, math.max(L2, 0.1)); p.CFrame = CFrame.lookAt(GV + V3(0, 0.15, 0) + d * (L2 / 2), GV + V3(0, 0.15, 0) + d * L2)
    elseif p.Name:sub(1, 4) == "Rock" then local u = clamp((t - 38.9 - p:GetAttribute("T0") * 0.7) / 0.7, 0, 1)
      if u > 0 and u < 1 then p.CFrame = CF(GV + V3(p:GetAttribute("X"), 26 * (1 - u * u) + 0.5, p:GetAttribute("Z"))) * ANG(u * 5, u * 3, 0) elseif u >= 1 then p.CFrame = CF(GV + V3(p:GetAttribute("X"), 0.5, p:GetAttribute("Z"))) else hide(p) end end
  end
  if t > 38.85 and once(S, "d") then H.burst(S, "Dust", GV, 80); H.burst(S, "Dust2", GV + V3(6, 0, 4), 50); H.burst(S, "Dust2", GV + V3(-8, 0, -3), 50) end
  H.bell(0.25 * sin(t * 18) * sm(38.9, 39.2, t))
  giantY(-60 + 8 * sm(39.5, 40.19, t), 100)
  local cam = V3(GX + 6, 4.5, 64):Lerp(V3(GX + 4, 4.8, 68), S.ease(k))
  return look(cam, V3(GX, 5, 94)), 60, (t > 38.85 and t < 39.5) and 0.022 or 0.008
end)
-- 22  40.82-42.50  bell swings, giant rises (skull)
mk(222, 40.82, 42.50, function(t, k, S)
  local cr = S.stage:FindFirstChild("Cracks"); local kids = cache(S, "cr2", function() return cr and cr:GetChildren() or {} end)
  for _, p in ipairs(kids) do if p.Name:sub(1, 2) == "Cr" then local a, len = p:GetAttribute("A"), p:GetAttribute("Len"); local d = V3(sin(a), 0, cos(a)); p.Size = V3(0.45, 0.15, len); p.CFrame = CFrame.lookAt(GV + V3(0, 0.15, 0) + d * (len / 2), GV + d * len)
    elseif p.Name:sub(1, 4) == "Rock" then p.CFrame = CF(GV + V3(p:GetAttribute("X"), 0.5, p:GetAttribute("Z"))) end end
  H.bell(0.55 * sin(t * 9) * math.exp(-(t - 40.82) * 0.5))
  giantY(-52 + 24 * sm(40.9, 42.5, t), 100)
  if t > 41.1 and once(S, "d2") then H.burst(S, "Dust", GV, 60) end
  local cam = V3(GX + 8, 4.5, 66):Lerp(V3(GX + 5, 6.0, 70), S.ease(k))
  return look(cam, V3(GX, 15, 92)), 52, 0.025
end)
-- 23  43.12-44.80  giant rises full height, stomp
mk(223, 43.12, 44.80, function(t, k, S)
  giantY(-28 + 28 * sm(43.12, 44.45, t), 100)
  if t > 44.45 and once(S, "stomp") then H.burst(S, "Dust", V3(CX, GY, 90), 90); H.burst(S, "Dust2", V3(CX + 10, GY, 90), 60); H.burst(S, "Dust2", V3(CX - 10, GY, 90), 60) end
  local cam = V3(GX + 40, 12, 46):Lerp(V3(GX + 36, 14, 44), S.ease(k))
  return look(cam, V3(GX, lerp(24, 31, sm(43.12, 44.6, t)), 100)), 62, (t > 44.45 and t < 44.8) and 0.09 or 0.02
end)
-- 24/25/26  Max tiny on the wall top; the giant's knee is at wall-top height
local MAXA = 27
local function maxCam(kk)
  local mp = polar(MAXA, 42.3); local out = V3(sin(rad(MAXA)), 0, cos(rad(MAXA))); local tan = V3(cos(rad(MAXA)), 0, -sin(rad(MAXA)))
  return V3(CX + 36, 17.2, 6):Lerp(V3(CX + 28, 18, 18), kk or 0), V3(mp.X, 15, mp.Z)
end
local function maxAct(S, t)
  local mx = S.act("Max"); local cam, mp = maxCam(); if mx then H.place(mx, V3(mp.X, 15, mp.Z), H.yaw(mp, V3(CX, 15, 100))); M.idle(mx, t, 2) end
end
mk(224, 44.80, 46.33, function(t, k, S)
  giantY(0, 100); maxAct(S, t)
  local cam = maxCam(0.1 * S.ease(k))
  return look(cam, V3(GX, 24, 100)), 50, 0.005
end)
mk(225, 46.76, 48.80, function(t, k, S)
  giantY(0, 100); maxAct(S, t)
  local cam = maxCam(lerp(0.1, 1, sm(46.76, 48.6, t)))
  return look(cam, V3(GX, lerp(24, 31.7, sm(46.76, 48.6, t)), 100 - lerp(0, 17, sm(46.76, 48.6, t)))), lerp(50, 58, sm(46.76, 48.6, t)), 0.004
end)
-- 26  48.80-50.60  hold at chin level; wireframe outline of the wall's missing height
mk(226, 48.80, 50.60, function(t, k, S)
  giantY(0, 100); maxAct(S, t)
  local g = S.stage:FindFirstChild("Ghost"); local kids = cache(S, "gh", function() return g and g:GetChildren() or {} end)
  local u = sm(49.3, 50.2, t); for _, p in ipairs(kids) do p.Transparency = 1 - 0.8 * u * (p.Name:sub(1, 1) == "R" and 1 or 0.6) end
  local cam = maxCam(1)
  return look(cam, V3(GX, 31.7, 83)), 58, 0.002
end)
-- 27  50.91-53.69  bread 353/1000, lit windows, Max with bread
mk(227, 50.91, 53.69, function(t, k, S)
  local mx = S.act("Max"); local cam = V3(CX - 9, 6.0, 26):Lerp(V3(CX - 4, 6.2, 25), S.ease(k))
  if mx then face(mx, cam); M.idle(mx, t, 4) ; H.arm(mx, 70, 40) end
  local loaf = S.act("MaxLoaf")
  if loaf and mx then local hand = mx:FindFirstChild("RightHand"); local hp = hand and hand.Position or (mx:GetPivot().Position + V3(0, 1, 0)); loaf.CFrame = CF(hp + V3(0, 0.6, 0)) * ANG(0, 0.5, 0.2) end
  return look(cam, V3(CX + 11, 4.2, 22)), 58
end)
-- 28  53.82-55.70  gate opens for one more survivor
mk(228, 53.82, 55.70, function(t, k, S)
  H.gate(sm(54.0, 54.9, t))
  local v = S.act("V1"); if v then M.walk(v, t, 54.4, 55.6, V3(CX + 1, GY, 56), V3(CX + 0.5, GY, 36), {y = GY + (v:GetAttribute("Hip") or 3)}) end
  local lan = S.act("Lantern"); if lan and v then lan.CFrame = CF(v:GetPivot().Position + V3(0.9, 0.7, -0.6)) end
  local cam = V3(CX - 3, 4.6, 21):Lerp(V3(CX - 1, 4.8, 24), S.ease(k))
  return look(cam, V3(CX, 5.5, 44)), 54
end)
-- 29  55.70-57.57  the giant steps, villagers run in
mk(229, 55.70, 57.57, function(t, k, S)
  H.gate(1)
  local step = sm(56.0, 56.5, t); giantY(0.0, 100 - 10 * step); local sh = (t > 56.4 and t < 56.8) and 0.08 or 0.015
  if t > 56.45 and once(S, "st") then H.burst(S, "Dust", V3(CX, GY, 90), 70) end
  for i = 1, 22 do local v = S.act("V" .. i); if v then
    local ta = 54.6 + (i % 11) * 0.12; local x0 = CX + ((i * 29) % 15 - 7) * 0.8
    M.walk(v, t, ta, ta + 3.2, V3(x0, GY, 54 + (i % 5) * 3 + floor(i / 11) * 4), V3(x0, GY, 22 + (i % 7)), {y = GY + (v:GetAttribute("Hip") or 3)}) end end
  local cam = V3(CX, 3.8, 20):Lerp(V3(CX, 4.4, 24), S.ease(k))
  return look(cam, V3(CX, 14, 80)), 62, sh
end)
-- 30  57.90-60.71  the blank plaque, Max points
mk(230, 57.90, 60.71, function(t, k, S)
  local mx = S.act("Max"); local pl = V3(CX + 21.3, 16.6, 34.7)
  if mx then face(mx, pl); M.idle(mx, t, 5); H.arm(mx, 150 * sm(58.6, 59.0, t), 5) end
  local cam = V3(CX + 11, 11.5, 21):Lerp(V3(CX + 13, 12.0, 23), S.ease(k))
  return look(cam, V3(CX + 20.0, 14.0, 33.5)), 52
end)
-- 31  60.77-62.63  the old tower door swings open, warm light
local DOOR = V3(CX - 22.9, 3.5, -16.3)
local function doorOpen(S, a)
  local d = workspace.Bank.Worlds.LastCastle.Set.OldTower.TowerDoor; local rest = d:GetAttribute("Rest"); if not rest then return end
  local hinge = rest.Position - rest.RightVector * 2.0
  d:PivotTo(CF(hinge) * ANG(0, a, 0) * CF(-hinge) * rest)
end
mk(231, 60.77, 62.63, function(t, k, S)
  doorOpen(S, -1.9 * sm(60.9, 62.2, t))
  local g = S.act("DoorGlow"); if g then g.Transparency = 0.1 end
  local cam = V3(CX - 21, 3.9, -1):Lerp(V3(CX - 22, 3.9, -3), S.ease(k))
  return look(cam, DOOR + V3(0, 0.3, 0)), 52
end)
-- 32  63.19-64.10  empty doorway, hold
mk(232, 63.19, 64.10, function(t, k, S)
  doorOpen(S, -1.9)
  local cam = V3(CX - 22.6, 3.8, -2):Lerp(V3(CX - 22.8, 3.8, -3.4), S.ease(k))
  return look(cam, DOOR + V3(0, 0.3, 0)), 42
end)
return L
