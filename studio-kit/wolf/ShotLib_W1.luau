-- ReplicatedStorage.ShotLib_W1 (Claude, 12-08): shots 1-16 of "THE TITAN WOLF KNELT TO ME." (Dragon Cliff, the howl, the kneel)
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("WolfHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, eout, hash = H.sm, H.lerp, H.eout, H.hash
local X0 = H.X0
local function look(a, b) return CFrame.lookAt(a, b) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function idleAll(S, t) for i, m in ipairs(humans(S)) do M.idle(m, t, i * 0.77) end end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local function kid(S, i) return S.act(H.KIDS[i][1]) end
-- every kid with a hat keeps it on (or blows it off at tBlow)
local function hats(S, t, tBlow)
  for i, k in ipairs(H.KIDS) do H.hat(S, S.act(k[1]), "Hat_" .. k[1], t, tBlow or 1e9, i) end
  H.hat(S, S.act("Prince"), "Hat_Prince", t, tBlow and (tBlow + 0.08) or 1e9, 9)
end
-- a kid howling: head back, chest out, arms a little out
local function howl(m, a)
  if not m then return end
  M.over(m, {neck = {rad(42) * a, 0, 0}, waist = {rad(10) * a, 0, 0}, ls = {rad(25) * a, 0, rad(-20) * a}, rs = {rad(25) * a, 0, rad(20) * a}})
end
local function kidsHowl(S, t, ts)
  for i, k in ipairs(H.KIDS) do
    local m = S.act(k[1]); if m then
      local a = sm(ts + i * 0.05, ts + 0.3 + i * 0.05, t)
      howl(m, a); S.face(m, a > 0.5 and "open" or "smile")
    end
  end
end
-- small wolves: sit (rest) pose, alive
local function pupSit(S, w, t, ph)
  if not w then return end
  M.quadIdle(S, w, t + (ph or 0), {neck = 10})
  S.cj(w, "HindL", CFrame.Angles(rad(55), 0, 0)); S.cj(w, "HindR", CFrame.Angles(rad(55), 0, 0))
  S.cj(w, "HindLKnee", CFrame.Angles(rad(-100), 0, 0)); S.cj(w, "HindRKnee", CFrame.Angles(rad(-100), 0, 0))
  S.cj(w, "Body", CF(0, -0.12, 0) * CFrame.Angles(rad(22), 0, 0))
  S.cj(w, "Tail", CFrame.Angles(rad(10), rad(30) * sin(t * 9 + (ph or 0)), 0))
end
local function pupsAll(S, t)
  for _, k in ipairs({1, 2, 3, 5, 6}) do
    local p = S.act("Pup" .. k); if p then pupSit(S, p, t, k) end
    local kd = kid(S, k)
    if p and S.act("PTag" .. k) then H.tag(S, "PTag" .. k, p:GetPivot().Position + V3(0, 2.6, 0), 0.75, 0) end
  end
end
-- titan helpers
local function titan(S) return S.act("Titan") end
local function titanWalk(S, w, t, z0, z1, ta, tb, x)
  if not w then return end
  local u = clamp((t - ta) / (tb - ta), 0, 1)
  local z = lerp(z0, z1, u)
  w:PivotTo(CF(x or X0, 0, z))
  local speed = math.abs(z1 - z0) / (tb - ta)
  M.quad(S, w, math.abs(z - z0), speed, {gallop = false, stride = 70, A = 26, size = 18})
  return z
end
-- trees near the titan lean away from its body; trees under it are pressed flat
local function treesAround(w, extra, camPos)
  if not w then return end
  local piv = w:GetPivot()
  local c = piv.Position
  local fwd = piv.LookVector
  H.bendForest(function(tr)
    if camPos then
      local dc = (Vector3.new(tr.pos.X, 0, tr.pos.Z) - Vector3.new(camPos.X, 0, camPos.Z))
      if dc.Magnitude < 20 then return rad(180), fwd end
      -- keep the line of sight to the legs clear
      if dc.Magnitude < 60 and math.abs((tr.pos - camPos):Dot(piv.RightVector)) < 40 and (tr.pos - camPos):Dot(piv.RightVector) > 0 and math.abs(tr.pos.Z - camPos.Z) < 22 then return rad(180), fwd end
    end
    local d = tr.pos - c
    local along = d:Dot(fwd)
    local side = d:Dot(piv.RightVector)
    if math.abs(along) > 112 or math.abs(side) > 46 then return extra and extra(tr) end
    local inside = math.abs(side) < 30 and along < 100 and along > -105
    local away = (piv.RightVector * (side > 0 and 1 or -1))
    local a = inside and rad(72) or rad(26) * (1 - clamp((math.abs(side) - 30) / 16, 0, 1))
    return a, away
  end, Vector3.new(X0, 1200, 900))
end

-- ===================== 1  0.00-1.70  "In this town," frame 0: the row of kids howling at a gold sky =====================
L[1] = {t0 = 0.00, t1 = 1.70, light = "golden", need = {"Hero", "Hat_Hero"}, settle = 3,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); hats(S, t); kidsHowl(S, t, -1)
  for _, c in ipairs(H.CROWD) do local m = S.act(c[1]); if m then M.lookAt(m, V3(X0, 60, 300), 0.7) end end
  local pr = S.act("Prince"); if pr then howl(pr, 0.8); S.face(pr, "open") end
  local e = eout(k * 2.2)
  local cam = V3(26001.0, 47.0, 31.0):Lerp(V3(26000.8, 47.3, 27.0), e)
  return look(cam, V3(26000.4, 50.4, 17.5)), lerp(62, 50, e), 0.003
end, focus = function() return 7 end, focusR = 4, far = 0.15}

-- ===================== 2  1.70-3.85  "every ten-year-old howls off Dragon Cliff." bird's-eye from over the valley =====================
L[2] = {t0 = 1.70, t1 = 3.85, light = "golden", need = {"Hero"},
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); hats(S, t); kidsHowl(S, t, 1.5)
  local e = eout(k * 1.6)
  local yaw = rad(lerp(-24, 0, e))
  local d = lerp(170, 150, k)
  local cam = V3(X0 + sin(yaw) * d, lerp(118, 108, k), 18 + cos(yaw) * d)
  return look(cam, V3(X0, 30, 18)), 50, 0.002
end, focus = function() return 120 end, focusR = 60, far = 0.1}

-- ===================== 3  3.85-6.30  "Whatever howls back is yours. Forever." wolves at the tree line howl up; deep eyes =====================
L[3] = {t0 = 3.85, t1 = 6.30, light = "golden", need = {"Edge1", "DeepEyes"}, settle = 3,
init = function(S) H.light(S, "wolf_gold"); H.restForest() end,
update = function(t, k, S)
  -- a corridor through the pines toward the deep eyes
  H.bendForest(function(tr)
    local dx = tr.pos.X - X0
    if math.abs(dx) < 36 and tr.pos.Z > 112 and tr.pos.Z < 360 then return rad(40) * (1 - math.abs(dx) / 40), V3(dx > 0 and 1 or -1, 0, 0) end
    return 0, V3(0, 0, -1)
  end, Vector3.new(X0, 400, 60))
  for i = 1, 5 do
    local w = S.act("Edge" .. i)
    if w then
      local ts = 4.0 + i * 0.13
      local a = sm(ts, ts + 0.35, t) * (1 - sm(5.9, 6.3, t) * 0.3)
      M.quadIdle(S, w, t + i, {neck = 0})
      S.cj(w, "Neck", CFrame.Angles(rad(55) * a, 0, 0)); S.cj(w, "Head", CFrame.Angles(rad(20) * a, 0, 0)); S.cj(w, "Jaw", CFrame.Angles(rad(28) * a * (0.7 + 0.3 * sin(t * 9 + i)), 0, 0))
      S.cj(w, "Body", CFrame.Angles(rad(-8) * a, 0, 0))
    end
  end
  -- the deep eyes blink once at ~5.5
  local eyes = S.act("DeepEyes")
  if eyes then
    local bl = sm(5.35, 5.45, t) * (1 - sm(5.5, 5.62, t))
    local on = sm(4.3, 4.9, t)
    for _, e in ipairs(eyes:GetChildren()) do
      e.Size = V3(3.2, 2.0 * math.max(0.06, 1 - bl), 0.6); e.Transparency = 1 - on
      local l = e:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 3 * on end
    end
  end
  local e = S.ease(k)
  return look(V3(X0 + 0.5, lerp(7.0, 7.6, e), lerp(106, 113, e)), V3(X0, lerp(15, 19, e), 330)), lerp(46, 38, e), 0.002
end, focus = function() return 40 end, focusR = 30, far = 0.25}

-- ===================== 4  6.30-8.40  "Most kids get a puppy." a puppy bounds along the lip into Pip's arms =====================
local PUP0, PUP1 = V3(26030, 45, 21.6), V3(26005.0, 45, 21.0)
local function pupRun(S, t)
  local p = S.act("RunPup"); if not p then return V3() end
  local u = clamp((t - 6.35) / (7.55 - 6.35), 0, 1)
  local oy = p:GetAttribute("Base").Y - 45
  local pos = PUP0:Lerp(PUP1, u) + V3(0, oy, 0)
  local hop = math.abs(sin(u * 9.4)) * 0.9 * (1 - u * 0.4)
  local pip = S.act("TownKidPip")
  if t < 7.55 then
    p:PivotTo(CF(pos + V3(0, hop, 0)) * CFrame.Angles(0, rad(90), 0))
    M.quad(S, p, (pos - PUP0).Magnitude, 20, {gallop = true, stride = 2.6, size = 0.34})
  else
    -- leap into Pip's arms and wriggle
    local v = clamp((t - 7.55) / 0.3, 0, 1)
    local chest = pip and (pip.HumanoidRootPart.CFrame * CF(0, 0.05, -1.3)).Position or PUP1
    local arc = PUP1:Lerp(chest, v) + V3(0, sin(v * math.pi) * 1.6, 0)
    p:PivotTo(CF(arc) * CFrame.Angles(rad(-25) * v, rad(180 - 10 * v), 0))
    M.quadIdle(S, p, t * 2, {neck = 20}); S.cj(p, "Tail", CFrame.Angles(0, rad(40) * sin(t * 20), 0))
  end
  return p:GetPivot().Position
end
L[4] = {t0 = 6.30, t1 = 8.40, light = "golden", need = {"RunPup", "TownKidPip"},
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); hats(S, t)
  local pip = S.act("TownKidPip")
  local pp = pupRun(S, t)
  if pip then
    M.lookAt(pip, pp + V3(0, 1, 0), 1)
    local c = sm(7.2, 7.6, t)
    M.over(pip, {ls = {rad(70) * c, 0, rad(10) * c}, rs = {rad(70) * c, 0, rad(-10) * c}, le = {rad(60) * c, 0, 0}, re = {rad(60) * c, 0, 0}})
    S.face(pip, t > 7.5 and "laugh" or "open")
  end
  for _, n in ipairs({"TownKidNell", "Hero", "Mira"}) do local m = S.act(n); if m then M.lookAt(m, pp, 0.8); S.face(m, "smile") end end
  H.tag(S, "RunTag", pp + V3(0, 3.4, 0), sm(7.75, 7.95, t), 1 - sm(7.95, 8.2, t))
  local cam = V3(math.max(pp.X, 26004.6) - 1.4, 46.7, 27.8)
  if t > 7.55 then cam = cam:Lerp(V3(26004.4, 46.8, 25.6), sm(7.55, 8.2, t)) end
  local tgt = (t > 7.55) and (pp + V3(0, 0.5, 0)) or (pp + V3(-1.6, 0.6, -0.6))
  if S._c4 then cam = S._c4:Lerp(cam, 0.25); tgt = S._t4:Lerp(tgt, 0.25) end
  S._c4, S._t4 = cam, tgt
  return look(cam, tgt), 58, 0.004
end, focus = function() return 5 end, focusR = 3, far = 0.4}

-- ===================== 5  8.40-11.00  "Every pet gets a number... one in two." high side dolly along the row =====================
L[5] = {t0 = 8.40, t1 = 11.00, light = "golden", need = {"Pup1", "PTag1"},
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); hats(S, t); pupsAll(S, t)
  for i, kk in ipairs(H.KIDS) do
    local m = S.act(kk[1])
    if m and kk[1] ~= "Hero" then
      local p = S.act("Pup" .. i)
      if p then M.lookAt(m, p:GetPivot().Position, 1, -0.4) end
      local c = 0.7 + 0.3 * sin(t * 3 + i)
      M.over(m, {waist = {rad(-8), 0, 0}, ls = {rad(30) * c, 0, 0}, rs = {rad(30) * c, 0, 0}})
      S.face(m, (i % 2 == 0) and "laugh" or "smile")
    end
  end
  local hero = S.act("Hero"); if hero then M.lookAt(hero, V3(X0, 40, 200), 0.6); S.face(hero, "neutral") end
  local e = S.ease(k)
  local x = lerp(25985, 26010, e)
  return look(V3(x - 3.5, 51.2, 30.5), V3(x + 1.5, 47.6, 18.5)), 54, 0.002
end, focus = function() return 13 end, focusR = 8, far = 0.25}

-- ===================== 6  11.00-12.90  "The duke's son got a dire wolf." worm's-eye: the dire wolf lands =====================
local DJ0 = V3(26034, 30, 38)
local function direJump(S, t)
  local d = S.act("Dire"); if not d then return V3() end
  local u = clamp((t - 11.05) / (11.85 - 11.05), 0, 1)
  local land = d:GetAttribute("Base").Position
  local p = DJ0:Lerp(land, eout(u)) + V3(0, sin(u * math.pi) * 9, 0)
  local yaw = rad(180 - 15)
  local lk = sm(11.85, 12.0, t) * (1 - sm(12.0, 12.4, t))
  d:PivotTo(CF(p) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(rad(-28) * (1 - u) + rad(10) * lk, 0, 0))
  if t < 11.85 then
    S.cj(d, "FrontL", CFrame.Angles(rad(-50), 0, 0)); S.cj(d, "FrontR", CFrame.Angles(rad(-50), 0, 0))
    S.cj(d, "HindL", CFrame.Angles(rad(45), 0, 0)); S.cj(d, "HindR", CFrame.Angles(rad(45), 0, 0))
  else M.quadIdle(S, d, t, {neck = 8}) end
  if t >= 11.85 and once(S, "land6") then S.emit("Land", 30) end
  return p
end
L[6] = {t0 = 11.00, t1 = 12.90, light = "golden", need = {"Dire", "Prince", "Land"},
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); hats(S, t); pupsAll(S, t)
  local p = direJump(S, t)
  local pr = S.act("Prince"); if pr then M.lookAt(pr, p + V3(0, 2, 0), 1); S.face(pr, t > 11.9 and "laugh" or "open")
    local c = sm(11.9, 12.2, t); M.over(pr, {ls = {rad(150) * c, 0, rad(-15)}, rs = {rad(150) * c, 0, rad(15)}}) end
  local zoom = sm(11.86, 12.0, t)
  local cam = V3(26011.0, 46.1, 25.5)
  return look(cam, V3(26019.5, 48.6, 15.5):Lerp(p + V3(0, 1.5, 0), 0.35 * (1 - zoom))), lerp(62, 50, zoom), 0.003 + 0.02 * zoom * (1 - sm(12.0, 12.3, t))
end, focus = function() return 9 end, focusR = 6, far = 0.3}

-- ===================== 7  12.90-14.70  "One in ten thousand." the duke's son, smug; blue tag over the dire wolf =====================
L[7] = {t0 = 12.90, t1 = 14.70, light = "golden", need = {"Dire", "DTag", "Prince"},
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); hats(S, t); pupsAll(S, t)
  local d = S.act("Dire"); if d then M.quadIdle(S, d, t, {neck = 14, turn = -10}) end
  local pr = S.act("Prince")
  if pr then
    M.over(pr, {ls = {rad(-10), 0, rad(-28)}, rs = {rad(-10), 0, rad(28)}, le = {rad(40), 0, 0}, re = {rad(40), 0, 0}, neck = {rad(16), rad(-12), 0}, waist = {rad(8), 0, 0}})
    S.face(pr, "smug")
  end
  local dp = d and d:GetPivot().Position or H.DIRE
  H.tag(S, "DTag", dp + V3(0, 8.6, 0), sm(13.0, 13.2, t), 1 - sm(13.2, 13.5, t))
  local e = S.ease(k)
  return look(V3(26016.2, 47.0, 27.5):Lerp(V3(26016.6, 47.3, 25.8), e), V3(26020.4, 52.0, 15.5)), 60, 0.002
end, focus = function() return 8 end, focusR = 5, far = 0.3}

-- ===================== 8  14.70-16.35  "I howled," close from below, the want =====================
L[8] = {t0 = 14.70, t1 = 16.35, light = "golden", need = {"Hero"},
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); hats(S, t)
  local hero = S.act("Hero")
  local a = sm(14.85, 15.15, t)
  if hero then howl(hero, a); M.over(hero, {ls = {rad(-6), 0, rad(-10)}, rs = {rad(-6), 0, rad(10)}}); S.face(hero, a > 0.4 and "open" or "neutral") end
  local e = S.ease(k)
  return look(V3(26003.4, 49.6, 23.2):Lerp(V3(26003.0, 49.7, 22.6), e), V3(26000.5, 50.5, 19.0)), 46, 0.002
end, focus = function() return 4 end, focusR = 2, far = 0.5}

-- ===================== 9  16.35-18.00  "...blew our hats off." frontal wide on the crowd, the hats fly =====================
L[9] = {t0 = 16.35, t1 = 18.00, light = "golden", need = {"Hero", "Gust", "Hat_Hero"},
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t)
  local hit = 17.05
  hats(S, t, hit)
  local f = sm(hit - 0.05, hit + 0.15, t)
  if t >= hit and once(S, "gust") then S.rate("Gust", 120) end
  for i, m in ipairs(humans(S)) do
    M.over(m, {waist = {rad(-10) * f, 0, 0}, neck = {rad(-14) * f, 0, 0}, ls = {rad(60) * f, 0, rad(-30) * f}, rs = {rad(60) * f, 0, rad(30) * f}})
    S.face(m, f > 0.3 and "shock" or "neutral")
  end
  pupsAll(S, t)
  local d = S.act("Dire"); if d then M.quadIdle(S, d, t, {neck = -10}) end
  local shake = 0.004 + 0.05 * f * (1 - sm(hit + 0.15, hit + 0.8, t))
  return look(V3(26001, 52.2, 33.5), V3(26001.5, 48.6, 13)), 50, shake
end, focus = function() return 22 end, focusR = 10, far = 0.25}

-- ===================== 10  18.00-20.85  "Then the whole Dark Forest bent over like grass." the wave =====================
L[10] = {t0 = 18.00, t1 = 20.85, light = "golden", need = {"Hero"},
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t)
  local zf = lerp(980, 30, sm(18.05, 20.55, t))
  H.bendForest(function(tr)
    local behind = tr.pos.Z - zf
    if behind < -10 then return 0, V3(0, 0, -1) end
    local x = clamp((behind + 10) / 60, 0, 1)
    local a = rad(55) * x * (1 - 0.45 * clamp((behind - 80) / 300, 0, 1))
    a = a + rad(4) * sin(t * 6 + tr.pos.X * 0.05)
    return a, V3(0, 0, 1)
  end, Vector3.new(X0, 1000, 1000))
  for i, m in ipairs(humans(S)) do M.over(m, {waist = {rad(-6), 0, 0}, ls = {rad(40), 0, 0}, rs = {rad(40), 0, 0}}); S.face(m, "shock") end
  local e = S.ease(k)
  return look(V3(X0 - 6, lerp(74, 68, e), lerp(-14, -4, e)), V3(X0, lerp(10, -6, e), lerp(520, 360, e))), 54, 0.003
end, focus = function() return 300 end, focusR = 200, far = 0.05}

-- ===================== 11  20.85-23.40  "Something taller than the castle was walking through it." paw slams past =====================
L[11] = {t0 = 20.85, t1 = 23.40, light = "golden", need = {"Titan"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); H.restForest() end,
update = function(t, k, S)
  local w = titan(S)
  local z = titanWalk(S, w, t, 380, 296, 20.85, 23.4, X0 + 10)
  local cam = V3(X0 - 46, 5.5, 292)
  treesAround(w, nil, cam)
  H.titanPose(S, w, {neck = 6, tail = 10})
  local foot = w and w:FindFirstChild("FrontLFoot", true)
  local fp = foot and foot.Position or V3(X0, 0, 330)
  local slam = 0
  for _, ts in ipairs({21.55, 22.75}) do slam = math.max(slam, sm(ts - 0.03, ts + 0.02, t) * (1 - sm(ts + 0.05, ts + 0.5, t))) end
  if t > 21.55 and once(S, "step11") then S.emit("Step", 40) end
  return look(cam, V3(X0, 40, 318):Lerp(fp + V3(0, 10, 0), 0.4)), 70, 0.003 + 0.06 * slam
end, focus = function() return 30 end, focusR = 25, far = 0.2}

-- ===================== 12  23.40-24.80  "A Titan Wolf." pull-back reveal from the eye to the head over the trees =====================
L[12] = {t0 = 23.40, t1 = 24.80, light = "golden", need = {"Titan"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); H.restForest() end,
update = function(t, k, S)
  local w = titan(S)
  if w then w:PivotTo(CF(X0, 0, 250 - 8 * k)); M.quadIdle(S, w, t, {neck = lerp(-6, 8, eout(k))}) end
  treesAround(w)
  local eye = H.eyePos(w, 0)
  local e = eout(k)
  local cam = (eye + V3(-6, 1, -14)):Lerp(eye + V3(-70, 18, -120), e)
  return look(cam, eye:Lerp(H.headPos(w) + V3(0, 4, 0), e)), lerp(40, 58, e), 0.003
end, focus = function() return 60 end, focusR = 60, far = 0.15}

-- ===================== 13  24.80-26.25  "One in ten million." OTS from the crowd, the rainbow plaque =====================
L[13] = {t0 = 24.80, t1 = 26.25, light = "golden", need = {"Titan", "TTag", "Hero"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = titan(S)
  if w then w:PivotTo(CF(X0, 0, 176 - 8 * k)); M.quadIdle(S, w, t, {neck = 8}) end
  treesAround(w)
  local hp = H.headPos(w)
  for i, m in ipairs(humans(S)) do M.lookAt(m, hp, 1); local g = sm(24.95 + (i % 4) * 0.05, 25.2, t); M.over(m, {waist = {rad(8) * g, 0, 0}, ls = {rad(30) * g, 0, rad(-25) * g}, rs = {rad(30) * g, 0, rad(25) * g}}); S.face(m, g > 0.3 and "shock" or "open") end
  H.tag(S, "TTag", hp + V3(0, 44, 0), sm(24.95, 25.2, t), 1 - sm(25.2, 25.6, t))
  local z = sm(24.95, 25.15, t)
  return look(V3(26003.2, 53.6, 5.5), hp + V3(0, 16, 0)), lerp(64, 50, z), 0.003 + 0.02 * z * (1 - sm(25.15, 25.5, t))
end, focus = function() return 220 end, focusR = 120, far = 0.1}

-- ===================== 14  26.25-29.00  "It walked right up to the cliff, in front of the whole town," high behind the wolf =====================
L[14] = {t0 = 26.25, t1 = 29.00, light = "golden", need = {"Titan", "Hero"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = titan(S)
  local z = titanWalk(S, w, t, 214, H.KNEEL.Z + 4, 26.25, 28.9, X0)
  treesAround(w)
  local back = sm(26.8, 27.6, t)
  for i, m in ipairs(humans(S)) do
    local b = m:GetAttribute("B0"); if not b then b = m:GetPivot(); m:SetAttribute("B0", b) end
    m:PivotTo(b * CF(0, 0, 2.2 * back))
    M.lookAt(m, H.headPos(w), 1); S.face(m, "shock")
  end
  local e = S.ease(k)
  local cam = V3(X0 + 120, 150, (z or 200) + 70):Lerp(V3(X0 + 110, 140, 190), e * 0.5)
  return look(cam, V3(X0 - 6, 46, 30)), 52, 0.003
end, focus = function() return 200 end, focusR = 150, far = 0.05}

-- ===================== 15  29.00-30.30  "and laid its head down." side view at the lip as the chin lands =====================
local function kneelPose(u) return {pitch = -12 * u, neck = -30 * u, head = 8 * u, fl = 0.55 * u, crouch = 10 * u, tail = 5} end
L[15] = {t0 = 29.00, t1 = 30.30, light = "golden", need = {"Titan", "Hero", "Chin"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = titan(S)
  local u = eout(clamp((t - 29.05) / 0.62, 0, 1))
  if w then w:PivotTo(CF(H.KNEEL)); H.titanPose(S, w, kneelPose(u)) end
  treesAround(w)
  if u > 0.97 and once(S, "chin") then S.emit("Chin", 40) end
  local hf1, hf2 = S.act("Hat_Fall1"), S.act("Hat_Fall2")
  if hf1 then hf1:PivotTo(CF(26003, lerp(62, 46.2, sm(29.0, 30.1, t)), 21) * CFrame.Angles(t * 3, t * 2, 0)) end
  if hf2 then hf2:PivotTo(CF(25995, lerp(70, 46.2, sm(29.0, 30.3, t)), 17) * CFrame.Angles(t * 2, 0, t * 3)) end
  for i, m in ipairs(humans(S)) do M.lookAt(m, H.headPos(w), 1); S.face(m, "shock") end
  local thud = sm(29.65, 29.7, t) * (1 - sm(29.75, 30.1, t))
  return look(V3(X0 + 46, 46.6, 30), V3(X0 + 2, 52, 25)), 56, 0.002 + 0.05 * thud
end, focus = function() return 44 end, focusR = 20, far = 0.2}

-- ===================== 16  30.30-31.70  "It knelt. To me." OTS behind me into the giant face; it blinks =====================
L[16] = {t0 = 30.30, t1 = 31.70, light = "golden", need = {"Titan", "Hero"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = titan(S)
  if w then w:PivotTo(CF(H.KNEEL)); H.titanPose(S, w, kneelPose(1)); H.blink(w, sm(30.85, 30.92, t) * (1 - sm(30.96, 31.06, t))) end
  treesAround(w)
  local hero = S.act("Hero")
  if hero then M.lookAt(hero, H.eyePos(w, 1), 1); S.face(hero, t > 31.0 and "smile" or "open") end
  for _, m in ipairs(humans(S)) do if m ~= hero then M.lookAt(m, H.headPos(w), 1); S.face(m, "shock") end end
  local e = S.ease(k)
  local hp = hero and hero.Head.Position or V3(26000.5, 50, 19)
  local eye = H.eyePos(w, 1)
  local cam = hp + V3(3.4, 1.1, -6.4):Lerp(V3(3.0, 1.0, -5.4), e)
  return look(cam, eye:Lerp(hp, 0.12)), 50, 0.002
end, focus = function() return 30 end, focusR = 20, far = 0.15}

return L
