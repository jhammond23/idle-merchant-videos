-- ReplicatedStorage.ShotLib_C2 (Claude, 12-08): shots 17-32 of "DAY 1: THE LAST CASTLE".
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("CastleHelp"):Clone())
local M = H.M
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, eout = H.sm, H.lerp, H.eout
local function look(a, b) return CFrame.lookAt(a, b) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local CX, CZ, WY, GY = H.CX, H.CZ, H.WY, H.GY
-- ===================== THE RULES (cont.) =====================
-- 17  27.57-29.17  "Pebble already ate two."  Pebble on the bread crate, munching, crumbs flying; Max facepalms behind
L[17] = {t0 = 27.57, t1 = 29.17, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local c = H.CRATE
  local top = V3(c.X - 3.0, GY, c.Z + 1.6)
  local cam = (top + V3(-2.6, 2.6, 5.4)):Lerp(top + V3(-2.2, 2.4, 4.7), S.ease(k))
  local fwd = (V3(cam.X, 0, cam.Z) - V3(top.X, 0, top.Z)).Unit
  H.loaves(3)
  H.pebbleAt(S, top, H.yaw(top, cam) + rad(12), {munch = 1, look = 0.2 * sin(t * 3)})
  local bl = S.act("BiteLoaf")
  if bl then local s = lerp(1, 0.75, sm(27.6, 29.1, t)); bl.Size = V3(1.3, 0.65, 0.75) * s; bl.CFrame = CF(top + fwd * 1.15 + V3(0, 0.3 * s, 0)) * ANG(0, H.yaw(top, cam) + rad(70), 0) end
  for i = 1, 8 do
    local cr = S.act("Crumb" .. i)
    if cr then
      local u = ((t * 1.6 + i * 0.13) % 1)
      local dir = V3(cos(i * 2.1), 0, sin(i * 2.1))
      cr.CFrame = CF(top + fwd * 0.9 + V3(0, 1.0, 0) + dir * (0.2 + 0.6 * u) + V3(0, 0.9 * u - 2.2 * u * u, 0)) * ANG(u * 6, i, 0)
    end
  end
  local h = S.act("Max")
  if h then
    local mp = top - fwd * 5.5 + fwd:Cross(V3(0, 1, 0)) * 1.8
    H.place(h, mp, H.yaw(mp, top)); M.idle(h, t, 0.3)
    local fp = sm(28.1, 28.4, t)
    M.over(h, {rs = {rad(lerp(10, 104, fp)), 0, rad(26 * fp)}, re = {rad(lerp(8, 128, fp)), 0, 0}, neck = {rad(-14 * fp), 0, 0}})
    S.hface(h, "overlooked")
  end
  return look(cam, top + V3(0, 1.3, 0)), 46
end, focus = function() return 6.4 end, focusR = 2.5, far = 0.5}
-- ===================== THE PROBLEM =====================
-- 18  29.17-30.91  "Look at this wall. It's wood."  Max knocks on the log wall; hollow thunk, a splinter drops
L[18] = {t0 = 29.17, t1 = 30.91, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  -- up on the walkway, over Max's shoulder: he knocks on a wall log, the dark valley beyond, then turns to us
  local mp = H.polar(84, 39.6, WY)
  local wall = H.polar(84, 42, WY)
  local cam = H.polar(75.5, 33.8, WY + 4.6):Lerp(H.polar(76.2, 34.2, WY + 4.4), S.ease(k))
  local h = S.act("Max")
  if h then
    H.place(h, mp, H.yaw(mp, wall) - rad(14)); M.idle(h, t, 0.3)
    local kn = 0
    for _, tk in ipairs({29.55, 29.85, 30.15}) do kn = math.max(kn, sm(tk - 0.12, tk, t) * (1 - sm(tk, tk + 0.14, t))) end
    H.arm(h, lerp(60, 92, kn) + 10, lerp(70, 20, kn), {waist = {0, rad(-20), 0}})
    if t < 30.3 then H.talk(S, h, t) else S.hface(h, "overlooked") end
    if t > 30.3 then M.lookAt(h, cam, 0.8) end
  end
  for i, tk in ipairs({29.55, 29.85, 30.15}) do if t > tk and once(S, "kn" .. i) then H.burst(S, "Dust", H.polar(84, 41.0, WY + 3.6), 14) end end
  return look(cam, H.polar(84.6, 40.6, WY + 3.2)), 60, 0.003 * sm(29.55, 29.6, t) * (1 - sm(30.2, 30.6, t))
end, focus = function() return 8.5 end, focusR = 4, far = 0.3}
-- 19  30.91-32.56  "Even little Pebble could knock it over."  Pebble bumps a wall log with his shell; it tips out over the wall, whump
L[19] = {t0 = 30.91, t1 = 32.56, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  -- Pebble, up on the walkway, boops a real stockade log; it tips OUT over the edge and leaves a gap
  if S._wl == nil then local l, bp = H.wallLog(97.4); S._wl = l or false; S._lp = bp end
  local lp = S._lp or H.polar(97.4, 41.7, 7)
  local aL = math.deg(math.atan2(lp.X - CX, lp.Z - CZ))
  local out = (V3(lp.X, 0, lp.Z) - V3(CX, 0, CZ)).Unit
  -- near-frontal on the wall so the gap reads; Pebble faces us and bumps the log with his shell
  local cam = H.polar(aL - 6.0, 34.2, WY + 3.6):Lerp(H.polar(aL - 5.3, 34.8, WY + 3.4), S.ease(k))
  local pp = H.polar(aL - 1.0, 39.9, WY)
  local boop = sm(31.35, 31.5, t) * (1 - sm(31.5, 31.75, t))
  local yaw = H.yaw(pp, cam)
  H.pebbleAt(S, pp + out * 0.45 * boop + V3(0, 0.12 * boop, 0), yaw, {look = 0.35 * sm(31.6, 32.0, t) * (1 - sm(32.25, 32.4, t))})
  local f = sm(31.55, 32.2, t); local th = rad(88) * f * f
  if S._wl then
    local foot = V3(lp.X, GY, lp.Z) + out * 0.8
    local R = CF(foot) * CFrame.fromAxisAngle(V3(0, 1, 0):Cross(out), th) * CF(-foot)
    for _, p in ipairs(S._wl) do p.CFrame = R * p:GetAttribute("RestCF") end
    if t > 32.2 and once(S, "whump") then H.burst(S, "Dust", foot + out * 9 + V3(0, 1, 0), 70) end
  end
  return look(cam, H.polar(aL - 0.6, 40.8, WY + 2.7)), 70, 0.012 * sm(32.2, 32.23, t) * (1 - sm(32.25, 32.5, t))
end, focus = function() return 9 end, focusR = 5, far = 0.3}
-- 20  32.56-35.26  "And tonight, five hundred skeleton warriors are coming."  telephoto over the wall to the ridge, storm
L[20] = {t0 = 32.56, t1 = 35.26, light = "storm",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  -- pull back and rise from over the south wall: the fort shrinks while the horde fills the far ridge
  -- long lens from behind the fort: our wall in the bottom of frame, the horde stacked on the ridge right above it
  local cam = V3(CX - 6, 46, CZ + 212):Lerp(V3(CX - 5, 42, CZ + 186), S.ease(k))
  for _, m in ipairs(S.stage:GetChildren()) do
    if m.Name:find("^Sk") then
      local ph = m:GetAttribute("Ph") or 0
      local base = m:GetAttribute("B0"); if not base then base = m:GetPivot(); m:SetAttribute("B0", base) end
      local p0 = base.Position
      M.walk(m, t, 32.4, 35.4, p0, p0 + V3(0, 0, 3.6), {y = p0.Y, a0 = 0, a1 = 0, seed = ph, phase = ph})
    elseif m.Name:find("^F%d") then
      local base = m:GetAttribute("B0"); if not base then base = m:GetPivot(); m:SetAttribute("B0", base) end
      local i = tonumber(m.Name:sub(2)) or 0
      m:PivotTo(base * CF(0, 0.15 * math.abs(sin(t * 5 + i)), -(t - 32.56) * 1.1))
    end
  end
  return look(cam, V3(CX - 6, 16, -120)), 32
end, focus = function() return 300 end, focusR = 260, far = 0.02}
-- 21  35.26-38.96  "Three hundred shares, and we build a giant stone wall before dark."  a golden ghost wall rises around the fort
L[21] = {t0 = 35.26, t1 = 38.96, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local a = lerp(168, 140, S.ease(k))
  local cam = H.polar(a, 96, 50)
  local f = S.act("Ghost")
  if f then
    for _, p in ipairs(f:GetChildren()) do
      local rest = p:GetAttribute("Rest")
      if rest then
        local ang = math.atan2(rest.X - CX, rest.Z - CZ)
        local d = ((math.deg(ang) - 150) % 360) / 360
        local r = eout(sm(35.5 + d * 1.6, 36.6 + d * 1.6, t))
        p.CFrame = rest + V3(0, 26 * r, 0)
        p.Transparency = lerp(1, p.Name:sub(1, 1) == "G" and 0.5 or 0.45, sm(35.5 + d * 1.6, 35.8 + d * 1.6, t))
      end
    end
  end
  H.crowd(S, t, "cheer", 36.4, nil, H.polar(150, 47, 0))
  if t > 35.6 and once(S, "sp") then H.burst(S, "Spark", H.polar(150, 47, 10), 60) end
  return look(cam, V3(CX, 9, CZ) + (cam - V3(CX, 0, CZ)).Unit * -6), 50
end, focus = function() return 100 end, focusR = 50, far = 0.05}
-- 22  38.96-40.63  "If we don't..."  the army's view: over the front line's shoulders toward our tiny fort, dutch angle
L[22] = {t0 = 38.96, t1 = 40.63, light = "storm",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  -- the army's point of view: over the front line's shoulders, the vanguard marching ahead, our tiny fort far away
  local cam = V3(CX + 1.5, 14, -137):Lerp(V3(CX + 1.2, 13.5, -134), S.ease(k))
  for i = 1, 9 do
    local m = S.act("Sk" .. i)
    if m then
      local base = m:GetAttribute("B0"); if not base then base = m:GetPivot(); m:SetAttribute("B0", base) end
      local p0 = base.Position
      M.walk(m, t, 38.8, 40.8, p0, p0 + V3(0, 0, 3.4), {y = p0.Y, a0 = 0, a1 = 0, seed = i, phase = i * 0.29})
      M.over(m, {rs = {rad(20), 0, 0}, re = {rad(35), 0, 0}})
    end
  end
  if once(S, "fog") then H.warmFog(S) end
  return look(cam, V3(CX, 5, 0)) * ANG(0, 0, rad(10)), 66
end, focus = function() return 60 end, focusR = 80, far = 0.05}
-- 23  40.63-42.66  "Pebble's going to need a bigger shell."  Pebble pulls into his shell and trembles; Max glances down
L[23] = {t0 = 40.63, t1 = 42.66, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local mp = H.polar(12, 39.4, WY)
  local pp = H.polar(15.2, 39.6, WY)
  local toC = (V3(CX, 0, CZ) - V3(pp.X, 0, pp.Z)).Unit
  local cam = (pp + toC * 6.0 + V3(0, 2.2, 0)):Lerp(pp + toC * 5.3 + V3(0, 2.0, 0), S.ease(k))
  local hide = eout(sm(41.55, 41.9, t))
  H.pebbleAt(S, pp, H.yaw(pp, cam) + rad(68), {hide = hide, shake = sm(41.9, 42.0, t), look = -0.9 * (1 - hide)})
  local h = S.act("Max")
  if h then H.place(h, mp, H.yaw(mp, cam) + rad(30)); M.idle(h, t, 0.3); M.lookAt(h, pp, 0.8 * sm(41.6, 41.9, t)); S.hface(h, "overlooked") end
  return look(cam, pp + V3(0, 1.5, 0)), 48
end, focus = function() return 6.2 end, focusR = 2.5, far = 0.5}
-- ===================== THE MYSTERY =====================
-- 24  42.66-44.37  "See that old tower? It's locked."  low push up at the leaning tower, storm light, purple windows
L[24] = {t0 = 42.66, t1 = 44.37, light = "storm",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local tw = V3(CX - 23, GY, CZ - 22)
  local cam = V3(CX - 1, GY + 1.8, CZ - 3):Lerp(V3(CX - 3.0, GY + 2.0, CZ - 4.8), S.ease(k))
  H.crowd(S, t, nil, nil, tw + V3(0, 20, 0), tw)
  H.towerDoor(0)
  return look(cam, tw + V3(0, 17, 0)), 60
end, focus = function() return 30 end, focusR = 14, far = 0.15}
-- 25  44.37-45.02  "For now."  Max close-up: one knowing look into the lens
L[25] = {t0 = 44.37, t1 = 45.02, light = "storm",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local mp = V3(CX - 17, GY, CZ - 6)
  local cam = mp + V3(1.5, 4.9, 4.0)
  local h = S.act("Max")
  if h then
    H.place(h, mp, H.yaw(mp, cam)); M.idle(h, t, 0.3); M.lookAt(h, cam, 1)
    M.over(h, {neck = {rad(-4), rad(-8), rad(10 * sm(44.45, 44.6, t))}})
    H.talk(S, h, t, "derp0")
  end
  return look(cam, mp + V3(0, 4.55, 0)), 30
end, focus = function() return 4.4 end, focusR = 2, far = 0.6}
-- 26  45.02-47.32  "And something inside keeps knocking."  the chained tower door jolts three times, dust drops
L[26] = {t0 = 45.02, t1 = 47.32, light = "storm",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local door = H.TOWER_DOOR
  local cam = (door + V3(2.2, 1.6, 12.0)):Lerp(door + V3(1.6, 1.3, 9.8), S.ease(k))
  local push = 0
  for i, tk in ipairs({45.75, 46.2, 46.65}) do
    push = math.max(push, sm(tk - 0.05, tk, t) * (1 - sm(tk + 0.05, tk + 0.3, t)))
    if t > tk and once(S, "k" .. i) then H.burst(S, i % 2 == 1 and "Dust" or "Dust2", door + V3(0, 3.2, 0.6), 30) end
  end
  H.towerDoor(push * 1.8)
  return look(cam, door + V3(0, 1.0, 0)), 58, 0.012 * push
end, focus = function() return 6.5 end, focusR = 3, far = 0.35}
-- ===================== THE ASK =====================
-- 27  47.32-50.19  "The more you share, the more of the castle opens up tomorrow."  very high orbit: fort, ruins, the horde on the ridge
L[27] = {t0 = 47.32, t1 = 50.19, light = "sunset",
init = function(S) H.prepAll(S); H.clearAir() end,
update = function(t, k, S)
  -- high orbit: the fort a small ring on the plain, ruins smoking, the horde camped on the far ridge
  local a = lerp(8, 34, S.ease(k))
  local cam = H.polar(a, 232, lerp(286, 300, S.ease(k)))
  H.idleAll(S, t); H.gate(0)
  return look(cam, V3(CX, 0, CZ - 80)), 70
end, focus = function() return 300 end, focusR = 250, far = 0.02}
-- 28  50.19-51.56  "So, what do we build first?"  Max on the walkway, hands on hips, low angle
L[28] = {t0 = 50.19, t1 = 51.56, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local mp = H.polar(-38, 39.4, WY)
  local cam = H.polar(-30, 30, GY + 3.4):Lerp(H.polar(-33, 31, GY + 3.8), S.ease(k))
  local h = S.act("Max")
  if h then
    H.place(h, mp, H.yaw(mp, cam)); M.idle(h, t, 0.3)
    M.over(h, {rs = {rad(-12), 0, rad(-38)}, re = {rad(95), 0, 0}, ls = {rad(-12), 0, rad(38)}, le = {rad(95), 0, 0}})
    H.talk(S, h, t); M.lookAt(h, cam, 0.8)
  end
  return look(cam, mp + V3(0, 4.2, 0)), 50
end, focus = function() return 12 end, focusR = 5, far = 0.25}
-- 29  51.56-52.16  "A moat?"  high angle: water floods the ring around the wall
L[29] = {t0 = 51.56, t1 = 52.16, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = H.polar(120, 82, 44)
  local f = S.act("Moat")
  if f then
    for _, p in ipairs(f:GetChildren()) do
      local rest = p:GetAttribute("Rest")
      if rest then
        local ang = math.deg(math.atan2(rest.X - CX, rest.Z - CZ))
        local d = ((ang - 120) % 360) / 360; d = math.min(d, 1 - d) * 2
        local u = sm(51.58 + d * 0.35, 51.75 + d * 0.35, t)
        p.Transparency = lerp(1, 0.04, u); p.CFrame = rest + V3(0, -0.6 + 0.6 * u, 0)
      end
    end
  end
  H.idleAll(S, t)
  return look(cam, H.polar(120, 45, GY)), 50
end, focus = function() return 60 end, focusR = 30, far = 0.1}
-- 30  52.16-52.91  "A catapult?"  the catapult arm whips up and flings a stone
L[30] = {t0 = 52.16, t1 = 52.91, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local m = S.act("Catapult")
  local face = m and m:GetAttribute("Face") or CF()
  local cam = (face * CF(3.8, 2.0, 3.0)):Lerp(face * CF(3.4, 1.9, 2.4), S.ease(k)).Position
  local fire = eout(sm(52.3, 52.48, t))
  if m then
    local arm = m.Arm; local rest = arm:GetAttribute("Rest")
    arm:PivotTo(rest * ANG(rad(-110) * fire, 0, 0))
    local ammo = m:FindFirstChild("Ammo")
    if ammo then
      if t < 52.46 then ammo.CFrame = arm.Bucket.CFrame * CF(0, 0.6, 0)
      else local u = t - 52.46; ammo.CFrame = face * CF(0, 7 + 9 * u - 9 * u * u, -2 - 26 * u) end
    end
  end
  for i = 1, 2 do local v = S.act("V" .. i); if v then M.gesture(v, t, "cheer", 52.5, {loop = true, seed = i}) end end
  return look(cam, (face * CF(0, 3.8, -1.2)).Position), 60
end, focus = function() return 6 end, focusR = 3, far = 0.3}
-- 31  52.91-54.05  "A cabbage launcher?"  Pebble rides the launcher; a skeleton peeking over the wall gets its helmet bonked clean off
L[31] = {t0 = 52.91, t1 = 54.05, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  -- Pebble rides the launcher on the walkway; a skeleton peeks over the wall top; the cabbage bonks its helmet off
  local m = S.act("Launcher")
  local face = m and m:GetAttribute("Face") or CF()
  local fire = eout(sm(52.98, 53.12, t))
  local target = S.act("Sk1")
  local hit = 53.5
  local P0 = target and target:GetAttribute("P0")
  if target and P0 then
    local up, drop = sm(52.9, 53.12, t), sm(53.68, 53.95, t)
    H.place(target, P0 + V3(0, -1.8 * (1 - up) - 4.5 * drop * drop, 0), H.yaw(V3(P0.X, 0, P0.Z), V3(CX, 0, CZ)))
    M.idle(target, t, 2); if t > hit then M.over(target, {neck = {rad(-25), 0, rad(15)}}) end
  end
  local thead = target and target:FindFirstChild("Head") and target.Head.Position or H.polar(146, 43.4, 17.3)
  if m then
    local arm = m.Arm; local rest = arm:GetAttribute("Rest")
    arm:PivotTo(rest * ANG(rad(-110) * fire, 0, 0))
    local ammo = m:FindFirstChild("Ammo")
    if ammo then
      local from = arm.Bucket.Position
      if t < 53.1 then ammo.CFrame = arm.Bucket.CFrame * CF(0, 0.6, 0); S._from = nil
      elseif t < hit then S._from = S._from or from; local u = (t - 53.1) / (hit - 53.1); ammo.CFrame = CF(S._from:Lerp(thead + V3(0, 0.8, 0), u) + V3(0, 3 * u * (1 - u), 0)) * ANG(u * 9, u * 5, 0)
      else local u = t - hit; ammo.CFrame = CF(thead + V3(1.5 * u, 0.8 + 3 * u - 9 * u * u, 2 * u)) end
    end
    local pp = (face * CF(1.0, 0.6, 1.2)).Position
    H.pebbleAt(S, pp, H.yaw(pp, thead), {look = 0, tilt = 0.2 * fire})
  end
  local helm = S.act("BonkHelm")
  if helm and target then
    if t < hit then helm.CFrame = target.Head.CFrame * CF(0, 0.55, 0)
    else local u = t - hit; helm.CFrame = target.Head.CFrame * CF(0, 0.55 + 7 * u - 9 * u * u, 2.5 * u) * ANG(-u * 12, 0, u * 4) end
  end
  if t > hit and once(S, "bonk") then H.burst(S, "Spark", thead + V3(0, 0.8, 0), 30) end
  local cam = H.polar(136, 27, 13.5):Lerp(H.polar(136.4, 27.8, 13.4), S.ease(k))
  return look(cam, H.polar(143, 41, 12.6)), 66
end, focus = function() return 15 end, focusR = 8, far = 0.25}
-- 32  54.05-56.87  "Most liked comment comes true, and your name goes on it."  Max taps the YOUR NAME HERE plank, points at you
L[32] = {t0 = 54.05, t1 = 56.87, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  -- high angle: the YOUR NAME HERE sign sits on the wall top right above Max; he points up at it, then up at you
  local mp = H.polar(31.5, 39.0, WY)
  local plank = H.polar(31.5, 40.75, 16.6)
  local cam = H.polar(31.5, 29.0, 18.6):Lerp(H.polar(31.5, 30.2, 18.2), S.ease(k))
  local h = S.act("Max")
  if h then
    H.place(h, mp, H.yaw(mp, cam)); M.idle(h, t, 0.3)
    local up = sm(54.4, 54.65, t) * (1 - sm(55.45, 55.7, t))
    local pt = sm(55.65, 55.9, t)
    local jab = 6 * sin((t - 54.7) * 26) * sm(54.7, 54.75, t) * (1 - sm(55.15, 55.25, t))
    M.over(h, {rs = {rad(lerp(10, 168 + jab, up) + 112 * pt * (1 - up)), 0, rad(-12 * up)}, re = {rad(lerp(8, 6, up) + 4 * pt), 0, 0}})
    H.talk(S, h, t)
    M.lookAt(h, pt > 0.3 and cam or plank, 0.85)
  end
  if t > 54.75 and once(S, "sp") then H.burst(S, "Spark", plank, 36) end
  return look(cam, H.polar(31.5, 40.0, 13.8)), 66
end, focus = function() return 11 end, focusR = 5, far = 0.3}
return L
