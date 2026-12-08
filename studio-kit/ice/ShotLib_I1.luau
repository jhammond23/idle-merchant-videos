-- ReplicatedStorage.ShotLib_I1 (Claude, 12-08): shots 1-18 of "THE ICE DRAGON KNELT TO ME." (mountain, rise, the queen)
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("IceHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local K = H.K
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp = H.sm, H.lerp
local function look(a, b) return CFrame.lookAt(a, b) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function idleAll(S, t) for i, m in ipairs(humans(S)) do M.idle(m, t, m:GetAttribute("Ph") or i * 0.77) end end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
-- ===================== MOUNTAIN =====================
local MTK = {{"TownKidBea", 16012}, {"TownKidFinn", 16020}, {"Prince", 16028}, {"Hero", 16036}, {"TownKidPip", 16044}, {"Mira", 16052}}
local TA = {-0.16, -0.07, 0.02, 99, 0.2, 0.29}
local BURST = {5.29, 6.55, 11.1, 99, 6.95, 7.35}
local function push(m, t, ta)
  if not m then return end
  local a = sm(ta - 0.35, ta - 0.05, t) * (1 - sm(ta + 0.25, ta + 0.7, t))
  local f = sm(ta - 0.05, ta + 0.2, t) * (1 - sm(ta + 0.3, ta + 0.8, t))
  M.over(m, {ls = {rad(70 + 20 * f) * a, 0, rad(-8)}, rs = {rad(70 + 20 * f) * a, 0, rad(8)}, waist = {rad(-22) * a - rad(8) * f, 0, 0}, neck = {rad(-10) * a, 0, 0}})
end
local function mtBall(S, i, t)
  local x = MTK[i][2]; local name = "Ball" .. i
  if i == 4 then
    if S.act("HeroBall") then H.ball(S, name, V3(x, -300, -104), 2) else H.ball(S, name, V3(x, H.terrain(x, -104) + 2, -104), 2) end
    return
  end
  if t >= BURST[i] then H.ball(S, name, V3(x, -300, -62), 2); return end
  local pos = H.slopeBall(S, name, t, TA[i], TA[i] + 2.6, x, -104, -62, 2.0, {hop = true})
  if t > BURST[i] - 0.4 then local m = S.act(name); if m then m:PivotTo(m:GetPivot() * CF(0.15 * sin(t * 95), 0, 0.1 * sin(t * 70))) end end
  return pos
end
local function mtBunny(S, i, t)
  local b = S.act("Bunny" .. i); if not b then return end
  local x = MTK[i][2]; local tb = BURST[i]
  if t < tb then b:PivotTo(CF(x, -300, -62)); return end
  local gy = H.terrain(x, -62)
  local u = clamp((t - tb) / 0.3, 0, 1)
  local hop = math.abs(sin((t - tb) * 7.5)) * 0.7 * (1 - sm(tb + 1.0, tb + 2.0, t))
  local sq = 1 + 0.15 * sin((t - tb) * 15) * (1 - u)
  b:PivotTo(CF(x, gy - 2.6 * (1 - u) + hop * u, -62) * CFrame.Angles(0, rad(180 + 18 * sin(t * 1.7 + i)), 0))
  if once(S, "pop" .. i) then
    local pe = S.act("Pop" .. i); if pe then pe.CFrame = CF(x, gy + 2, -62); S.emit("Pop" .. i, 45) end
    local sp = S.act("Spk" .. i); if sp then sp.CFrame = CF(x, gy + 2, -62); S.emit("Spk" .. i, 30) end
  end
end
local function mtBottomCast(S, t)
  for i, k in ipairs(MTK) do
    local m = S.act(k[1])
    if m and m:GetAttribute("Bottom") == nil then m:SetAttribute("Bottom", true) end
  end
end
local function wolfAt(S, t, base, leapT)
  local w = S.act("FrostWolf"); if not w then return end
  local _, sz = w:GetBoundingBox()
  if t < leapT then w:PivotTo(base * CF(0, -sz.Y - 4, 0)); return end
  local u = clamp((t - leapT) / 0.6, 0, 1)
  local pos = base * CF(4.0 * u, 4.2 * sin(math.pi * u), -2.0 * u)
  w:PivotTo(pos * CFrame.Angles(rad(25) * cos(math.pi * u), 0, 0))
  local howl = sm(leapT + 0.75, leapT + 1.0, t) * (1 - sm(leapT + 1.9, leapT + 2.3, t))
  S.cj(w, "Neck", CFrame.Angles(rad(35) * howl, 0, 0))
  S.cj(w, "Head", CFrame.Angles(rad(20) * howl, 0, 0))
  S.cj(w, "Jaw", CFrame.Angles(rad(-25) * howl, 0, 0))
  S.cj(w, "Tail", CFrame.Angles(rad(20), rad(25) * sin(t * 9), 0))
  return pos
end
local function mtLook(S)
  local au = workspace.Bank.Worlds.FrozenPeak.Life:FindFirstChild("Aurora borealis")
  if au then for _, d in ipairs(au:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then d.LocalTransparencyModifier = 1 elseif d:IsA("Beam") or d:IsA("ParticleEmitter") then d.Enabled = false end end end
  game.Lighting.ExposureCompensation = -0.7
  for _, d in ipairs(workspace.Bank.Worlds.FrozenPeak.Dressing:GetDescendants()) do
    if d:IsA("BasePart") then local p = d.Position; if p.X > 15998 and p.X < 16068 and p.Z > -80 and p.Z < -36 then d.LocalTransparencyModifier = 1 end end
  end
end
local function mtCommon(S, t)
  S._M = M
  idleAll(S, t)
  for i = 1, 6 do mtBall(S, i, t); mtBunny(S, i, t) end
end
-- 1  0.00-1.84  FRAME 0: a row of kids on the mountainside push their snowballs at once
L[1] = {t0 = 0.00, t1 = 1.84, light = "day", need = {"Ball6", "Mira", "Hero"}, settle = 3,
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  mtCommon(S, t)
  for i, kd in ipairs(MTK) do
    local m = S.act(kd[1])
    if i ~= 4 then push(m, t, TA[i]); if m then S.face(m, t > TA[i] + 0.3 and "laugh" or "determined") end
      local p = S.act("Kick" .. i); if p and once(S, "kick" .. i) then p.CFrame = CF(kd[2], H.terrain(kd[2], -104) + 0.5, -104); S.emit("Kick" .. i, 25) end
    end
  end
  local h = S.act("Hero"); if h then M.over(h, {neck = {rad(-14), rad(-20), 0}}); S.hface(h, "grin1") end
  local e = S.ease(k)
  return look(V3(16027, 22.5, -86):Lerp(V3(16028, 25, -89), e), V3(16034, 35, -107)), 58, 0.0025
end, focus = function() return 20 end, focusR = 12, far = 0.15}
-- 2  1.84-3.99  "and one roll down the mountain." side tracking: snowballs bound down the slope
L[2] = {t0 = 1.84, t1 = 3.99, light = "day", need = {"Ball6"},
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  mtCommon(S, t)
  for i, kd in ipairs(MTK) do local m = S.act(kd[1]); if m and i ~= 4 then S.face(m, "laugh"); M.over(m, {ls = {rad(140), 0, rad(-15)}, rs = {rad(140), 0, rad(15)}}) end end
  local b = S.act("Ball2"); local bp = b and b:GetPivot().Position or V3(16020, 12, -80)
  local cam = V3(15994, bp.Y + 5, bp.Z - 6)
  return look(cam, bp + V3(14, -1, 4)), 56, 0.004
end, focus = function() return 24 end, focusR = 14, far = 0.15}
-- 3  3.99-6.09  "Whatever stands up at the bottom is yours." Bea's ball stops, shudders, bursts; ears pop up
L[3] = {t0 = 3.99, t1 = 6.09, light = "day", need = {"Bunny1", "TownKidBea"},
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  mtCommon(S, t)
  local bea = S.act("TownKidBea")
  if bea then M.lookAt(bea, V3(16012, 10, -62), 1); S.face(bea, t > 5.4 and "laugh" or "open")
    if t > 5.45 then local ch = sm(5.45, 5.7, t); M.over(bea, {ls = {rad(150) * ch, 0, rad(-14)}, rs = {rad(150) * ch, 0, rad(14)}}) end end
  local e = S.ease(k)
  return look(V3(16015.5, 11.6, -51):Lerp(V3(16014.6, 11.4, -53), e), V3(16012, 11.2, -63)), 50, 0.002
end, focus = function() return 12 end, focusR = 6, far = 0.3}
-- 4  6.09-8.40  "Most snowballs become a snow bunny," pop pop pop down the line
L[4] = {t0 = 6.09, t1 = 8.40, light = "day", need = {"Bunny6"},
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  mtCommon(S, t)
  for _, i in ipairs({2, 5, 6}) do local m = S.act(MTK[i][1]); if m then S.face(m, t > BURST[i] + 0.2 and "laugh" or "open") end end
  local e = S.ease(k)
  return look(V3(16052, 14, -43):Lerp(V3(16049, 13.5, -45), e), V3(16030, 10.5, -63)), 54, 0.002
end, focus = function() return 34 end, focusR = 20, far = 0.15}
-- 5  8.40-10.51  "with a number over its ears. One in two." Finn's bunny gets its grey tag
L[5] = {t0 = 8.40, t1 = 10.51, light = "day", need = {"Bunny2", "TagB2"},
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  mtCommon(S, t)
  for _, i in ipairs({1, 2, 5, 6}) do
    local x = MTK[i][2]; local gy = H.terrain(x, -62)
    local ta = 9.89 + (i == 2 and 0 or 0.12 * i)
    H.tag(S, "TagB" .. i, V3(x, gy + 6.0 + 0.15 * sin(t * 2 + i), -62), sm(ta, ta + 0.12, t), 1 - sm(ta + 0.12, ta + 0.32, t))
  end
  local b = S.act("Bunny2"); if b then
    local tw = sin(t * 13) * sm(8.6, 8.8, t) * (1 - sm(9.2, 9.4, t))
    b:PivotTo(b:GetPivot() * CFrame.Angles(0, 0, rad(4) * tw))
  end
  local f = S.act("TownKidFinn"); if f then M.lookAt(f, V3(16020, 13, -62), 1); S.face(f, t > 10.05 and "deadpan" or "open") end
  local e = S.ease(k)
  return look(V3(16021.6, 12.6, -54.5):Lerp(V3(16021.2, 12.6, -55.8), e), V3(16020, 13.8, -62)), 48, 0.0015
end, focus = function() return 11 end, focusR = 5, far = 0.35}
-- 6  10.51-12.74  "The mayor's son got a frost wolf." the ball bursts, a frost wolf leaps out and howls
L[6] = {t0 = 10.51, t1 = 12.74, light = "day", need = {"FrostWolf", "Prince"}, settle = 3,
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  mtCommon(S, t)
  local gy = H.terrain(16028, -62)
  local base = CF(16028, gy, -62) * CFrame.Angles(0, rad(180), 0)
  wolfAt(S, t, base, 11.1)
  if t > 11.1 and once(S, "wb") then local p = S.act("WolfBurst"); if p then p.CFrame = CF(16028, gy + 2, -62); S.emit("WolfBurst", 70) end; local s = S.act("WolfSpk"); if s then s.CFrame = CF(16028, gy + 3, -62); S.emit("WolfSpk", 50) end end
  local p = S.act("Prince")
  if p then local ch = sm(11.5, 11.75, t); M.over(p, {ls = {rad(155) * ch, 0, rad(-12)}, rs = {rad(155) * ch, 0, rad(12)}}); S.face(p, ch > 0.4 and "laugh" or "shock") end
  for _, i in ipairs({1, 2, 5, 6}) do local m = S.act(MTK[i][1]); if m then M.lookAt(m, V3(16028, 12, -60), 1); S.face(m, t > 11.3 and "shock" or "open") end end
  local e = S.ease(k)
  return look(V3(16030.5, 12, -45):Lerp(V3(16030, 11.6, -46.5), e), V3(16027, 12.8, -61)), 58, 0.003 + 0.01 * sm(11.1, 11.2, t) * (1 - sm(11.3, 11.6, t))
end, focus = function() return 14 end, focusR = 8, far = 0.25}
-- 7  12.74-13.99  "One in a thousand." blue tag over the wolf, the prince smirks and points
L[7] = {t0 = 12.74, t1 = 13.99, light = "day", need = {"FrostWolf", "TagW"},
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  mtCommon(S, t)
  local gy = H.terrain(16028, -62)
  local base = CF(16028, gy, -62) * CFrame.Angles(0, rad(180), 0)
  local wp = wolfAt(S, t, base, 11.1)
  for _, i in ipairs({1, 2, 5, 6}) do local x = MTK[i][2]; H.tag(S, "TagB" .. i, V3(x, H.terrain(x, -62) + 6, -62), 1, 0) end
  H.tag(S, "TagW", (wp and wp.Position or V3(16026.5, gy, -56)) + V3(0, 8.6 + 0.2 * sin(t * 2), 0), sm(12.78, 12.9, t), 1 - sm(12.9, 13.15, t))
  local p = S.act("Prince")
  if p then M.gesture(p, t, "point", 12.95, {holdAt = 0.45}); S.face(p, "smug"); M.lookAt(p, V3(16040, 13, -48), 0.8) end
  for _, i in ipairs({1, 2, 5, 6}) do local m = S.act(MTK[i][1]); if m then M.lookAt(m, V3(16027, 14, -56), 1); S.face(m, "shock") end end
  local e = S.ease(k)
  return look(V3(16040, 12.5, -45):Lerp(V3(16039, 12.6, -46.5), e), V3(16029, 13, -61)), 54, 0.002
end, focus = function() return 16 end, focusR = 8, far = 0.25}
-- hero ball: pushed at 14.25, never stops, grows into a giant
local function heroBallZ(t)
  if t < 14.25 then return -104, 0 end
  if t < 16.0 then local u = (t - 14.25) / 1.75; return -104 + u * u * 64, 2 * 64 * u / 1.75 end
  local d = t - 16.0
  return -40 + 73 * d + 10 * d * d, 73 + 20 * d
end
local function heroBall(S, t)
  local z = heroBallZ(t)
  local r = 2 + math.max(0, t - 15.5) * 9.5
  local x = 16036 - 26 * clamp((z + 60) / 110, 0, 1)
  local y = H.terrain(x, z) + r - 0.4 * math.min(r, 6)
  local dist = z + 104
  H.ball(S, "HeroBall", V3(x, y, z), r, V3(1, 0, 0), dist / math.max(2, r * 0.8))
  return V3(x, y, z), r
end
-- 8  13.99-15.55  "I rolled mine, and it did not" OTS: the hero pushes his ball down at everyone
L[8] = {t0 = 13.99, t1 = 15.55, light = "day", need = {"HeroBall", "Hero"},
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  mtCommon(S, t)
  local h = S.act("Hero")
  push(h, t, 14.25)
  if h then S.hface(h, t > 14.5 and "grin2" or "grin1") end
  local bp = heroBall(S, t)
  if once(S, "hk") then local p = S.act("HeroKick"); if p then p.CFrame = CF(16036, H.terrain(16036, -104) + 0.5, -104) end end
  if t > 14.3 and once(S, "hk2") then S.emit("HeroKick", 30) end
  local gy = H.terrain(16036, -109)
  local e = S.ease(k)
  return look(V3(16033.2, gy + 6.2, -115.5):Lerp(V3(16033.6, gy + 6.6, -114.5), e), V3(16036, gy - 4 , -86)), 56, 0.002
end, focus = function() return 9 end, focusR = 7, far = 0.12}
-- 9  15.55-16.11  "stop." it whooshes past the bunnies, kids leap aside
L[9] = {t0 = 15.55, t1 = 16.11, light = "day", need = {"HeroBall", "Bunny2"},
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  mtCommon(S, t)
  local bp, r = heroBall(S, t)
  local wk = S.act("Wake"); if wk then wk.CFrame = CF(bp.X, bp.Y - r + 0.5, bp.Z); if once(S, "wk") then S.rate("Wake", 120) end end
  for _, i in ipairs({1, 2, 3, 5, 6}) do
    local m = S.act(MTK[i][1])
    if m then local j = sm(15.7, 15.85, t); M.over(m, {waist = {rad(20) * j, 0, 0}, ls = {rad(120) * j, 0, rad(-30) * j}, rs = {rad(120) * j, 0, rad(30) * j}}); S.face(m, "shock") end
  end
  return look(V3(16045, 11.5, -49):Lerp(V3(16044, 11.2, -48), S.ease(k)), V3(16034, 11.5, -60)), 60, 0.004 + 0.012 * sm(15.78, 15.85, t)
end, focus = function() return 12 end, focusR = 8, far = 0.2}
-- 10  16.11-17.66  "It took the snow off the mountain." the ball crosses the tarn, swelling, snow pouring into it
L[10] = {t0 = 16.11, t1 = 17.66, light = "day", need = {"HeroBall", "Stream1"},
init = function(S) prepAll(S); mtLook(S) end,
update = function(t, k, S)
  local bp, r = heroBall(S, t)
  local wk = S.act("Wake"); if wk then wk.CFrame = CF(bp.X, bp.Y - r + 1, bp.Z); if once(S, "wk") then S.rate("Wake", 140) end end
  if once(S, "st") then for i = 1, 6 do S.rate("Stream" .. i, 70) end end
  local e = S.ease(k)
  return look(V3(16040, 62, -118):Lerp(V3(16036, 56, -104), e), bp:Lerp(V3(16010, 4, 20), 0.3)), 60, 0.003
end, focus = function() return 90 end, focusR = 60, far = 0.05}
-- ===================== TOWN: the snowball arrives, the dragon stands up =====================
local TK = {"TownKidBea", "TownKidFinn", "TownKidPip", "TownKidNell", "Mira"}
local function townCommon(S, t)
  S._M = M
  idleAll(S, t)
end
-- big ball rolling into the market: from the south street around the fountain to the north street
local BP = {V3(5025, 0, 46), V3(5025, 0, 30), V3(5022, 0, 8), V3(5012, 0, -24), V3(5000, 0, -40)}
local function bigBall(S, t)
  local u = clamp((t - 17.6) / 1.75, 0, 1)
  local e = 1 - (1 - u) ^ 1.6
  local f = e * (#BP - 1); local i = math.min(#BP - 1, math.floor(f) + 1); local fr = f - (i - 1)
  local p = BP[i]:Lerp(BP[i + 1], fr)
  local r = 4 + 6 * sm(17.6, 19.0, t)
  local pos = V3(p.X, r, p.Z)
  H.ball(S, "BigBall", pos, r, V3(1, 0, 0), (46 - p.Z) / r)
  return pos, r
end
local roofList
local function roofs()
  if roofList then return roofList end
  roofList = {}
  local km = workspace.Bank.Worlds.KingdomMarket.Set
  for _, d in ipairs(km:GetDescendants()) do
    if d:IsA("BasePart") then
      local n = d.Name:lower()
      local anc = d.Parent and d.Parent.Name:lower() or ""
      if n:find("roof") or n:find("shingle") or n:find("ridge") or anc:find("roof") then
        if d:GetAttribute("OC") == nil then d:SetAttribute("OC", d.Color); d:SetAttribute("OM", d.Material.Name) end
        roofList[#roofList + 1] = d
      end
    end
  end
  return roofList
end
local function roofSnow(t, ballPos)
  for _, d in ipairs(roofs()) do
    local p = d.Position
    local clearT = 17.75 + clamp((p - V3(5020, 0, 60)).Magnitude / 120, 0, 1) * 1.4
    local snowy = t < clearT
    local key = snowy and 1 or 0
    if d:GetAttribute("Sn") ~= key then
      d:SetAttribute("Sn", key)
      if snowy then d.Color = Color3.fromRGB(246, 249, 253); d.Material = Enum.Material.Snow
      else d.Color = d:GetAttribute("OC"); d.Material = Enum.Material[d:GetAttribute("OM")] end
    end
  end
end
local HOUSES = {V3(4978, 30, -38), V3(5021, 32, -43), V3(4956, 32, -16), V3(4952, 30, 8), V3(4957, 34, 33), V3(5043, 33, -19), V3(5046, 30, 8), V3(5043, 34, 33)}
-- 11  17.66-19.41  "Then off every roof in town." the ball rolls in; snow streams off every roof into it
L[11] = {t0 = 17.66, t1 = 19.41, light = "day", need = {"BigBall", "RoofSnow8"}, settle = 3,
init = function(S) prepAll(S); roofSnow(0) end,
update = function(t, k, S)
  townCommon(S, t)
  local bp, r = bigBall(S, t)
  roofSnow(t, bp)
  for i, hp in ipairs(HOUSES) do
    local e = S.act("RoofSnow" .. i)
    if e then
      local clearT = 17.75 + clamp((hp - V3(5020, 0, 60)).Magnitude / 120, 0, 1) * 1.4
      e.CFrame = CFrame.lookAt(hp, bp) * CFrame.Angles(rad(-90), 0, 0)
      local on = (t > clearT - 0.35 and t < clearT + 0.25) and 120 or 0
      local em = e:FindFirstChildOfClass("ParticleEmitter"); if em and em.Rate ~= on then em.Rate = on end
    end
  end
  local wk = S.act("Wake"); if wk then wk.CFrame = CF(bp.X, 0.5, bp.Z); if once(S, "wk") then S.rate("Wake", 120) end end
  for _, n in ipairs(TK) do local m = S.act(n); if m then M.lookAt(m, bp, 1); S.face(m, "shock") end end
  local h = S.act("Hero"); if h then M.lookAt(h, bp, 1); S.hface(h, "grin2") end
  if t > 19.3 then roofSnow(99) end
  local e = S.ease(k)
  return look(V3(5040, 52, 62):Lerp(V3(5036, 46, 52), e), V3(5014, 4, 22):Lerp(V3(5004, 6, -20), e)), 62, 0.003
end, focus = function() return 60 end, focusR = 40, far = 0.05}
-- 12  19.41-20.87  "All that snow stood up," the ball shudders and erupts upward into a column
L[12] = {t0 = 19.41, t1 = 20.87, light = "day", need = {"IceDragon", "BigBall"}, settle = 3,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  townCommon(S, t)
  local head = H.town(S, t)
  local shake = sm(19.45, 19.6, t) * (1 - sm(19.95, 20.0, t))
  local rr = 10 * (1 - sm(19.95, 20.5, t))
  H.ball(S, "BigBall", V3(5000 + 0.4 * sin(t * 80) * shake, rr, -40), math.max(0.1, rr), V3(1, 0, 0), 3.2, rr > 0.3)
  if t > 19.92 and once(S, "col") then S.rate("Column", 160); S.emit("ColSpk", 60) end
  if t > 20.6 and once(S, "col2") then S.rate("Column", 40) end
  for _, n in ipairs(TK) do local m = S.act(n); if m then M.lookAt(m, V3(5000, 30 * sm(19.9, 20.8, t) + 8, -40), 1); S.face(m, "shock") end end
  local h = S.act("Hero"); if h then M.lookAt(h, V3(5000, 30 * sm(19.9, 20.8, t) + 8, -40), 1); S.hface(h, "grin2") end
  local tgt = V3(5000, lerp(11, 34, sm(19.85, 20.87, t)), -40)
  return look(V3(5005, 3.6, -2):Lerp(V3(5004.5, 3.2, -3), S.ease(k)), tgt), 62, 0.003 + 0.006 * shake
end, focus = function() return 34 end, focusR = 20, far = 0.1}
-- 13  20.87-22.48  "taller than the queen's castle." wide from the south street: it rises over the towers
L[13] = {t0 = 20.87, t1 = 22.48, light = "day", need = {"IceDragon"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  townCommon(S, t)
  local head = H.town(S, t)
  if once(S, "col") then S.rate("Column", 60) end
  for _, n in ipairs(TK) do local m = S.act(n); if m and head then M.lookAt(m, head.Position, 1); S.face(m, "shock") end end
  local e = S.ease(k)
  return look(V3(5010, 3, 52):Lerp(V3(5009, 3.5, 46), e), V3(5001, 42, -46)), 64, 0.003
end, focus = function() return 80 end, focusR = 60, far = 0.03}
-- 14  22.48-23.69  "An ice dragon." close: the eyes light, it roars a frosty breath
L[14] = {t0 = 22.48, t1 = 23.69, light = "day", need = {"IceDragon"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  townCommon(S, t)
  local head = H.town(S, t)
  local m = S.act("IceDragon")
  if m and not S._eyes then S._eyes = {} for _, d in ipairs(m:GetDescendants()) do if d.Name == "Eye" then table.insert(S._eyes, d) end end end
  local lit = sm(22.55, 22.68, t)
  for _, d in ipairs(S._eyes or {}) do d.Color = Color3.fromRGB(40, 60, 90):Lerp(Color3.fromRGB(70, 210, 255), lit) end
  local br = S.act("Breath")
  if br and head then br.CFrame = K.mouth(head); if t > 22.68 and once(S, "br") then S.rate("Breath", 90); S.rate("BreathSpk", 60) end; if t > 23.4 and once(S, "br2") then S.rate("Breath", 0); S.rate("BreathSpk", 0) end end
  if not head then return look(V3(5020, 80, 0), V3(5000, 80, -40)), 50 end
  local cam = (head * CF(15, -9, -40)).Position
  return look(cam:Lerp((head * CF(13, -8, -36)).Position, S.ease(k)), (head * CF(0, 0, -11)).Position), 56, 0.003 + 0.01 * sm(22.62, 22.75, t) * (1 - sm(23.2, 23.6, t))
end, focus = function(t, S) return 38 end, focusR = 20, far = 0.1}
-- 15  23.69-25.61  "One in a billion." the crowd looks up; a rainbow tag slams beside the head
L[15] = {t0 = 23.69, t1 = 25.61, light = "day", need = {"IceDragon", "TagD"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  townCommon(S, t)
  local head = H.town(S, t)
  if head then H.tag(S, "TagD", head.Position + V3(0, 26 + 0.5 * sin(t * 2), 6), sm(23.72, 23.86, t), 1 - sm(23.86, 24.2, t)) end
  for i, n in ipairs(TK) do local m = S.act(n); if m then M.lookAt(m, V3(5000, 60, -40), 1); S.face(m, "shock") end end
  for _, m in ipairs(S.stage:GetChildren()) do if m.Name:sub(1, 5) == "Crowd" then M.lookAt(m, V3(5000, 60, -40), 1); S.face(m, "shock") end end
  local h = S.act("Hero"); if h then M.lookAt(h, V3(5000, 60, -40), 1); S.hface(h, "grin2") end
  local e = S.ease(k)
  return look(V3(5010, 3.2, 10):Lerp(V3(5009, 3.4, 7), e), V3(5001, 52, -40)), 66, 0.0025
end, focus = function() return 60 end, focusR = 50, far = 0.03}
-- ===================== THE QUEEN (CastleGate terrace, day) =====================
local function queenSit(S, t)
  local q = S.act("Queen"); if not q then return end
  local hip = q:GetAttribute("Hip") or 3
  q:PivotTo(CF(7000, 56.2 + 2.6, -42.4) * CFrame.Angles(0, rad(180), 0))
  M.idle(q, t, 0.4)
  S.sit(q)
  return q
end
local function moonPos(S) local m = S.act("Moon"); return m and m:GetPivot().Position or V3(6695, 414, -489) end
local function moonInit(S) local m = S.act("Moon"); if m then m:PivotTo(CF(6695, 414, -489)) end end
-- 16  25.61-27.69  "The queen rolled hers fifty years ago." on her terrace by the fire, she looks up
L[16] = {t0 = 25.61, t1 = 27.69, light = "golden", need = {"Queen", "Moon", "QFire"}, settle = 3,
init = function(S) prepAll(S); moonInit(S) end,
update = function(t, k, S)
  local q = queenSit(S, t)
  if q then M.lookAt(q, moonPos(S), 1, 0.2); S.face(q, "wise") end
  local d = S.act("IceDragon"); if d then d:PivotTo(CF(0, -500, 0)) end
  local e = S.ease(k)
  return look(V3(7008, 60.5, -30):Lerp(V3(7006.5, 60.6, -32.5), e), V3(7000, 60.8, -42)), 50, 0.0015
end, focus = function() return 12 end, focusR = 6, far = 0.3}
-- 17  27.69-28.90  "Nobody saw it land." the pale moon over the towers
L[17] = {t0 = 27.69, t1 = 28.90, light = "golden", need = {"Moon"},
init = function(S) prepAll(S); moonInit(S) end,
update = function(t, k, S)
  queenSit(S, t)
  local mp = moonPos(S)
  local from = V3(7000, 62, -30)
  return look(from, mp + V3(60, -80, 0)), lerp(38, 32, S.ease(k)), 0.0015
end, focus = function() return 500 end, focusR = 400, far = 0}
-- 18  28.90-31.32  "By law, nothing stands taller than her." low angle: the queen on her throne, stern
L[18] = {t0 = 28.90, t1 = 31.32, light = "golden", need = {"Queen", "QFire"},
init = function(S) prepAll(S); moonInit(S) end,
update = function(t, k, S)
  local q = queenSit(S, t)
  if q then S.face(q, "angry"); M.lookAt(q, V3(7000, 64, -10), 0.6) end
  local e = S.ease(k)
  return look(V3(7002, 57.4, -33):Lerp(V3(7001.4, 57.6, -35), e), V3(7000, 62.4, -42)), 54, 0.0015
end, focus = function() return 9 end, focusR = 5, far = 0.25}
return L
