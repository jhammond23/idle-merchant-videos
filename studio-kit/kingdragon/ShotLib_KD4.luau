-- ReplicatedStorage.ShotLib_KD4 (Claude, 12-10): Ember shots, part 2 (harbor family 417, 421-433, 437-438). Client-built sets via KDX.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("KDCommon"):Clone())
local X = require(RS:WaitForChild("KDX"):Clone())
local S0 = require(RS:WaitForChild("ShotCore")); K.regLights(S0); K.patchLips()
local M = require(RS:WaitForChild("Motion"))
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp, pi = math.rad, math.sin, math.cos, math.clamp, math.pi
local sm, lerp, eout = K.sm, K.lerp, K.eout
local mk = function(n, light, fn, o) return K.mk(L, n, light, fn, o) end
local OH = X.O.hb
local LT = "kd_harbor_sunrise"
local TOWN = {"Farmer", "Grandma", "Bard", "Baker", "Blacksmith", "Merchant", "TownKidFinn", "TownKidPip", "TownKidNell", "TownKidBea", "OldSage", "Herald"}
local function hy(m) return 6 + (m:GetAttribute("Hip") or 3) end
local function W(a, b, h) local D = X.dock; return D.DF + D.d * a + D.r * b + V3(0, h or 0, 0) end
local function place(m, pos, face, dy) if m then m:PivotTo(CF(pos.X, hy(m) + (dy or 0), pos.Z) * ANG(0, M.yawOf(V3(face.X - pos.X, 0, face.Z - pos.Z)), 0)) end end
local function show(m, names, on) for _, n in ipairs(names) do for _, d in ipairs(m:GetDescendants()) do if d.Name == n and d:IsA("BasePart") then d.Transparency = on and 0 or 1 end end end end
local function act(S, n) return X.act(S, n) end

-- soldier layout (50): two hauling lines on the flanks, a guard line, and rear ranks. a = along the dragon's facing, b = to its right.
local function layout()
  local t = {}
  for i = 0, 13 do t[#t + 1] = {a = -22 + i * 3.8, b = -(26 + (i % 2) * 5), role = "haul", side = -1} end
  for i = 0, 13 do t[#t + 1] = {a = -22 + i * 3.8, b = (26 + (i % 2) * 5), role = "haul", side = 1} end
  for i = 0, 9 do t[#t + 1] = {a = 14 + (i % 2) * 3.5, b = -44 + i * 9.8, role = "guard", side = (i < 5) and -1 or 1} end
  for i = 0, 11 do t[#t + 1] = {a = -34 - math.floor(i / 6) * 6, b = -20 + (i % 6) * 8, role = "rear", side = (i % 6 < 3) and -1 or 1} end
  return t
end
local LAY = layout()
local function clampPlat(p) return V3(clamp(p.X, OH.X - 96, OH.X + 5), p.Y, clamp(p.Z, OH.Z - 166, OH.Z - 93)) end
local function hbInit(o) return function(S, dur)
  X.clear(); o = o or {}
  local H = X.harbor({noEmber = o.noEmber, noShip = o.noShip, noBoat = o.noBoat})
  local DF = H.floor; local d = V3(H.fuel.X - DF.X, 0, H.fuel.Z - DF.Z).Unit
  X.dock = {DF = DF, d = d, r = V3(-d.Z, 0, d.X), o = H}
  X.h.E = H.E; X.h.boat = H.boat; X.h.ship = H.ship
  if H.ship then X.h.shipBase = H.ship.Model:GetPivot() end
  X.h.hero = act(S, "Hero"); X.h.cap = act(S, "Captain")
  X.sol = {}
  if o.soldiers then
    for i, l in ipairs(LAY) do
      local s = X.soldier(X.folder(), i, 1.0); s.l = l; s.pos = clampPlat(W(l.a, l.b, 6)); s.pos = V3(s.pos.X, 6, s.pos.Z); X.sol[i] = s
    end
  end
  if o.town then
    for i, n in ipairs(TOWN) do local m = act(S, n); if m then local a = 40 + (i % 3) * 4.5; local b = ((i % 2 == 0) and 1 or -1) * (20 + (i * 5.3) % 30); place(m, clampPlat(W(a, b, 6)), W(0, 0, 6)); X.h["town" .. i] = m end end
  end
  if o.hero ~= false and X.h.hero then place(X.h.hero, W(26, 0, 6), W(0, 0, 6)) end
  if X.h.cap then place(X.h.cap, W(16, -14, 6), W(0, 0, 6)) end
  if o.init then o.init(S, dur, H) end
end end
local function soldiers(lt, f) for i, s in ipairs(X.sol or {}) do f(s, i, lt) end end
local function setSol(s, pos, face, a) s:set(CF(pos.X, pos.Y + 3.1, pos.Z) * ANG(0, M.yawOf(V3(face.X - pos.X, 0, face.Z - pos.Z)), 0), a) end
local function townDo(lt, f) for i = 1, #TOWN do local m = X.h["town" .. i]; if m then f(m, i, lt) end end end
local function stand(S, lt) -- idle every actor
  if X.h.hero then M.idle(X.h.hero, lt) end
end
-- chain anchors: the front-line haul soldiers
local function anchors(n)
  local t = {}
  local k = 0
  for _, l in ipairs(LAY) do if l.role == "haul" and (math.floor((l.a + 22) / 3.8) % 3 == 1) then k = k + 1; local p = clampPlat(W(l.a, l.b, 6)); t[#t + 1] = V3(p.X, 6, p.Z); if k >= n then break end end end
  return t
end
-- a soldier's flight: radial + forward blast, tumbling, splash in the water, then bobbing
local function flight(s, i, tt, tag)
  local rng = Random.new(i * 7 + 3)
  local D = X.dock
  local away = (s.pos - D.DF) * V3(1, 0, 1); away = away.Magnitude > 1 and away.Unit or D.d
  local v = D.d * rng:NextNumber(38, 52) + away * rng:NextNumber(6, 16) + V3(0, rng:NextNumber(26, 40), 0)
  local g = -62
  local p = s.pos + v * tt + V3(0, 0.5 * g * tt * tt, 0)
  local tl = (-v.Y - math.sqrt(v.Y * v.Y + 2 * g * (0 - s.pos.Y))) / g   -- time to reach water level y=0.2
  tl = math.abs(tl)
  if tt < tl and tt >= 0 then
    local sp = rng:NextNumber(2, 5)
    s:set(CF(p) * ANG(tt * sp * (i % 2 == 0 and 1 or -1), tt * 1.3, tt * sp * 0.6), {l = sin(tt * 14) * 0.9, r = 2 + sin(tt * 12)})
    s.splashed = false
  elseif tt >= tl then
    local land = s.pos + v * tl
    if not s.splashed then s.splashed = true; X.splash(V3(land.X, 0.3, land.Z), 26) end
    local b = tt - tl
    local bob = 0.5 + 0.25 * sin(b * 4 + i)
    local drift = V3(sin(i) * b * 0.6, 0, cos(i) * b * 0.6)
    s:set(CF(land.X + drift.X, bob + 0.6, land.Z + drift.Z) * ANG(rad(-14), i, rad(8 * sin(b * 3))), {l = sin(b * 9 + i) * 0.5, r = 2.6 + sin(b * 8 + i)})
  else s:set(CF(s.pos + V3(0, 3.1, 0)), {}) end
end
local function eyePos(E) return E.LeftGaze.WorldPosition, E.LeftGaze.WorldCFrame end

-- ===== 417  the ship with a cage as big as a church sails into the harbor (extreme low angle from the dock, slow tilt up) =====
mk(417, LT, function(lt, dur, S)
  local h = X.h
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  if h.ship then h.ship.Model:PivotTo(h.shipBase * CF(0, 0, 70 * (1 - eout(u)))) end
  local pos = OH + V3(-72 + 4 * u, 7.6, -74)
  local tgt = OH + V3(0, lerp(14, 58, sm(0, 1, u)), -8)
  return K.cam(pos, tgt), 66, 0.002
end, {init = hbInit({noEmber = true, noBoat = true, hero = false}), far = 0.05, focus = 80, focusR = 80})

-- ===== 421  It let them drag it out to the ship. (aerial crane down: fifty soldiers haul, the town watches) =====
mk(421, LT, function(lt, dur, S)
  local E = X.h.E
  X.cues(E, {}, lt, 0.5 + math.max(lt, 0) * 0.3)
  soldiers(lt, function(s, i, t) local D = X.dock; local sw = sin(t * 3 + i) * 0.15; setSol(s, s.pos, W(0, 0, 6), {l = sw, r = 1.4 + sw, plumeTilt = -0.2}) end)
  townDo(lt, function(m, i, t) M.idle(m, t, i); end)
  if X.h.hero then M.idle(X.h.hero, lt) end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(W(-40, -40 + 20 * u, lerp(125, 52, eout(u))), W(14, 4, 28)), 62, 0.002
end, {init = hbInit({soldiers = true, town = true}), far = 0.05, focus = 90, focusR = 90, settle = 0.8})

-- common dock pre-roll for the quiet beats: dragon calm, soldiers hauling, crowd idle
local function crowd(lt, mode)
  soldiers(lt, function(s, i, t) local sw = sin(t * 3 + i) * 0.1; setSol(s, s.pos, W(0, 0, 6), {l = sw, r = (mode == "haul") and (1.4 + sw) or sw * 2, plumeTilt = (mode == "haul") and -0.2 or 0.12}) end)
  townDo(lt, function(m, i, t) M.idle(m, t, i) end)
  if X.h.cap then M.idle(X.h.cap, lt, 2) end
  if X.h.hero then M.idle(X.h.hero, lt) end
end
local function heroHead() local h = X.h.hero; return h and h:FindFirstChild("Head") end

-- ===== 422  It squinted like the sun was too bright to be real. (low from under the chin toward the sun, slow orbit) =====
mk(422, LT, function(lt, dur, S)
  local E = X.h.E
  X.cues(E, {{0.15, function(E) E:squint(0.72) end}}, lt, 0.5)
  crowd(lt, "haul")
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local a = lerp(-28, 12, u)
  local ang = rad(a)
  local pos = W(46 * cos(ang) + 4, 46 * sin(ang), 2)
  local ep, ecf = E.LeftGaze.WorldPosition, E.LeftGaze.WorldCFrame
  return K.cam(ep + ecf.LookVector * lerp(24, 17, u) + ecf.RightVector * (9 * sin(ang) * 2.2 + 5) + V3(0, -5, 0), ep), lerp(40, 32, u), 0.002
end, {init = hbInit({soldiers = true, town = true}), far = 0.05, focus = 40, focusR = 60})

-- ===== 423  Then it looked at me. (over the dragon's shoulder, the head turns, the kid small in the middle) =====
mk(423, LT, function(lt, dur, S)
  local E = X.h.E
  local hh = heroHead()
  X.cues(E, {{-0.5, function(E) E:lowerHead(hh) end}}, lt, 0)
  crowd(lt, "haul")
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(W(-6 + 4 * u, 30, 44), W(26, -2, 4)), lerp(50, 40, u), 0.002
end, {init = hbInit({soldiers = true, town = true}), far = 0.1, focus = 40, focusR = 50})

-- ===== 424  Not at the soldiers. Not at the captain. At me. (three eye-line cuts, ending on an extreme close-up of the eye) =====
mk(424, LT, function(lt, dur, S)
  local E = X.h.E
  local hh = heroHead()
  X.cues(E, {{-0.5, function(E) E:lookAt(W(0, -30, 6)) end}, {0.95, function(E) E:lookAt(X.h.cap and X.h.cap:FindFirstChild("Head") or W(16, -14, 9)) end}, {1.9, function(E) E:lowerHead(hh); E:lookAt(hh) end}}, lt, 0)
  crowd(lt, "haul")
  local p, cf = eyePos(E)
  -- the kid, tiny in the glassy eye (a reflection on the globe, radius ~2.2, toward the kid)
  if hh then
    if not X.h.kr then
      X.h.kr = {X.part("KRBody", V3(0.34, 0.5, 0.08), CF(), Color3.fromRGB(150, 44, 44), Enum.Material.Neon, Enum.PartType.Block, 0.05),
        X.part("KRHead", V3(0.26, 0.26, 0.26), CF(), Color3.fromRGB(246, 196, 150), Enum.Material.Neon, Enum.PartType.Ball, 0.05),
        X.part("KRHair", V3(0.3, 0.14, 0.3), CF(), Color3.fromRGB(150, 70, 30), Enum.Material.Neon, Enum.PartType.Block, 0.05)}
    end
    local gp0 = E.LeftGaze.WorldPosition
    local dir = (hh.Position - gp0).Unit
    local base = gp0 + dir * 2.32
    local cf0 = CFrame.lookAt(base, base + dir)
    X.h.kr[1].Size = V3(0.62, 0.9, 0.12); X.h.kr[2].Size = V3(0.46, 0.46, 0.46); X.h.kr[3].Size = V3(0.5, 0.24, 0.5)
    X.h.kr[1].CFrame = cf0 * CF(0, -0.42, 0); X.h.kr[2].CFrame = cf0 * CF(0, 0.26, 0); X.h.kr[3].CFrame = cf0 * CF(0, 0.5, 0)
    local vis = 1
    for _, q in ipairs(X.h.kr) do q.Transparency = vis end
  end
  local seg = (lt < 0.95) and 0 or (lt < 1.9 and 1 or 2)
  local side = ({-9, 7, 1.5})[seg + 1]
  local dist = ({26, 22, 9.5})[seg + 1]
  local ov = workspace:GetAttribute("K424")
  if ov and seg == 2 then local t = string.split(ov, ","); dist, side = tonumber(t[1]), tonumber(t[2]) end
  local cpos = p + cf.LookVector * dist + cf.RightVector * side + V3(0, ({3, 2, 0.8})[seg + 1], 0)
  if seg == 2 and hh then
    -- last cut: from the kid's side, straight at the eye so the kid shows in the reflection
    local gp1 = E.LeftGaze.WorldPosition
    local dk = (hh.Position - gp1).Unit
    local d2, s2 = 9.5, 3
    if ov then local t = string.split(ov, ","); d2, s2 = tonumber(t[1]) or d2, tonumber(t[2]) or s2 end
    local gr = E.RightGaze.WorldPosition
    local out = V3(gp1.X - gr.X, 0, gp1.Z - gr.Z).Unit
    local kp = hh.Position
    local aim = gp1:Lerp(kp, 0.36 + 0.1 * math.clamp((lt - 1.9) / 1.2, 0, 1))
    return K.cam(gp1 + out * d2 + V3(0, s2, 0), aim), 44 - 6 * math.clamp((lt - 1.9) / 1.2, 0, 1), 0.002
  end
  return K.cam(cpos, p), ({38, 34, 24})[seg + 1], 0.002
end, {init = hbInit({soldiers = true, town = true}), far = 0.05, focus = 20, focusR = 20})

-- ===== 425  Those chains never held it. (slow motion macro: a claw flexes, a giant chain link bends) =====
local LINK = {}
local function linkBuild()
  local F = X.folder(); LINK.parts = {}
  for i = 1, 40 do
    local p = Instance.new("Part"); p.Name = "BendLink"; p.Anchored = true; p.CanCollide = false; p.CastShadow = false
    p.Material = Enum.Material.CorrodedMetal; p.Color = Color3.fromRGB(86, 82, 84); p.Size = V3(0.8, 0.8, 0.8); p.Parent = F
    LINK.parts[i] = p
  end
  LINK.hot = {}
  for i = 1, 40 do
    local p = Instance.new("Part"); p.Name = "BendGlow"; p.Anchored = true; p.CanCollide = false; p.CastShadow = false
    p.Material = Enum.Material.Neon; p.Color = Color3.fromRGB(255, 120, 30); p.Transparency = 1; p.Size = V3(0.3, 0.3, 0.3); p.Parent = F
    LINK.hot[i] = p
  end
end
local function linkSet(cf, t)
  -- stadium link: half-length a (stretches), radius b (thins), a kink in the middle as it bends
  local st = sm(0.1, 1.6, t); local a = 2.4 + 1.6 * st; local b = 1.5 - 0.45 * st; local bend = 0.9 * sm(0.5, 2.0, t)
  local pts = {}
  local N = 40
  for i = 0, N - 1 do
    local th = i / N * 2 * pi
    local x, y
    local c, sn = cos(th), sin(th)
    if c >= 0 then x = a + b * c; y = b * sn else x = -a + b * c; y = b * sn end
    -- a bend: the whole link folds around its middle
    local z = bend * (math.abs(x) / (a + b)) ^ 2 * 3
    pts[i + 1] = cf:PointToWorldSpace(V3(x, y, z) * 0.6)
  end
  for i = 1, N do
    local p0, p1 = pts[i], pts[i % N + 1]
    local m = (p0 + p1) / 2; local len = (p1 - p0).Magnitude
    local pt = LINK.parts[i]; pt.Size = V3(0.45 - 0.12 * st, 0.45 - 0.12 * st, len + 0.1); pt.CFrame = CFrame.lookAt(m, p1)
    local g = LINK.hot[i]
    local hotk = (i == 1 or i == 2 or i == 3 or i == 21 or i == 22 or i == 20) and 1 or 0
    g.Transparency = 1 - hotk * clamp(st * 1.4, 0, 1) * 0.95
    g.Size = V3(0.22, 0.22, len * 0.9); g.CFrame = CFrame.lookAt(m, p1)
  end
end
mk(425, LT, function(lt, dur, S)
  local E = X.h.E
  X.cues(E, {{-0.5, function(E) E:chainsAdd(8, anchors(8)) end}}, lt, 0.3 + math.max(lt, 0) * 0.4)
  crowd(lt, "haul")
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local cam = W(13 - 3 * u, -11, 2.4)
  local ctr = W(5.5, -6.2, 2.2)
  local look = CFrame.lookAt(ctr, cam) * ANG(0, 0, rad(105))
  return K.cam(W(3.5 + 1.5 * u, -7.5, 1.6), W(11.8, -17.6, 1.3)), lerp(38, 30, u), 0.0015
end, {init = hbInit({soldiers = true, town = true}), far = 0.2, focus = 9, focusR = 4})

-- ===== 426  It stayed for me. (the kid's face, a slow push) =====
mk(426, LT, function(lt, dur, S)
  local E = X.h.E
  X.cues(E, {}, lt, 0.5); crowd(lt, "haul")
  local h = X.h.hero
  if h then K.face(h, lt < 0.6 and "shock" or "determined") end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local head = W(26, 0, 5.3)
  return K.cam(head - X.dock.d * lerp(9, 6.5, u) + V3(0, 0.2, 0), head + V3(0, -0.5, 0)), 30, 0.0015
end, {init = hbInit({soldiers = true, town = true}), far = 0.3, focus = 6, focusR = 3})

-- ===== 427  So I said the one word I'd never said (the kid steps out of the crowd, the soldiers turn; low, slow push) =====
mk(427, LT, function(lt, dur, S)
  local E = X.h.E
  X.cues(E, {}, lt, 0.5); crowd(lt, "haul")
  local h = X.h.hero
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  if h then
    local wp = M.walk(h, lt, 0.3, dur - 0.5, V3(W(34, 16, 0).X, 0, W(34, 16, 0).Z), V3(W(26, 0, 0).X, 0, W(26, 0, 0).Z), {y = hy(h)}); K.face(h, "determined")
  end
  soldiers(lt, function(s, i, t) local hp = h and h:GetPivot().Position or W(26, 0, 6); local turn = sm(0.4, 1.2, t) setSol(s, s.pos, W(0, 0, 6):Lerp(V3(hp.X, 6, hp.Z), turn), {l = sin(t * 3 + i) * 0.1, r = lerp(1.4, 0.1, turn)}) end)
  local hp = h and h:GetPivot().Position or W(30, 8, 5)
  return K.cam(W(lerp(21, 19, u), -5, 2.4), hp + V3(0, 1.4, 0)), lerp(46, 36, u), 0.002
end, {init = hbInit({soldiers = true, town = true}), far = 0.1, focus = 14, focusR = 20})

-- ===== 428  "Go." (extreme close-up on the kid's eyes; silence) =====
mk(428, LT, function(lt, dur, S)
  local E = X.h.E
  X.cues(E, {}, lt, 0.5); crowd(lt, "haul")
  local h = X.h.hero
  if h then K.face(h, "determined"); M.talk(h, K.LS[28] + lt, "Hero") end
  local head = W(26, 0, 4.7)
  local hd = h and h:FindFirstChild("Head"); if hd then head = hd.Position + V3(0, 0.1, 0) end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(head - X.dock.d * (5.2 - 0.6 * u), head), 21, 0.001
end, {init = hbInit({soldiers = true, town = true}), far = 0.4, focus = 3.4, focusR = 1.2})

-- ===== 429  SHARE MOMENT: every chain snaps at once, the wings open. Extreme low wide shot from the dock boards. =====
mk(429, LT, function(lt, dur, S)
  local E = X.h.E
  X.cues(E, {{-0.5, function(E) E:chainsAdd(8, anchors(8)) end}, {0.0, function(E) E:wingsOpen(); E:chainsSnap() end}}, lt, 0.03)
  townDo(lt, function(m, i, t) M.idle(m, t, i); K.face(m, t > 0.2 and "shock" or "neutral"); K.over(m, {rs = {rad(150), 0, 0}, ls = {rad(150), 0, 0}}) end)
  if X.h.hero then M.idle(X.h.hero, lt); K.face(X.h.hero, "determined") end
  soldiers(lt, function(s, i, t)
    if t < 0.25 then local sw = sin(t * 3 + i) * 0.1; setSol(s, s.pos, W(0, 0, 6), {l = sw, r = 1.4})
    else flight(s, i, t - 0.25 + 0.05) end
  end)
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local sh = math.exp(-((lt - 0.25) / 0.4) ^ 2)
  return K.cam(W(74 - 8 * u, -6 + 6 * u, 12 + 4 * u), W(0, 3, 46 + 8 * u)), 84, 0.003 + 0.03 * sh
end, {init = hbInit({soldiers = true, town = true}), far = 0.02, focus = 60, focusR = 200, settle = 1.0})

-- ===== 430  Fifty soldiers flew into the harbor like dropped toys. (high wide: splash fountains; helmets bob, the burnt feather floats by) =====
mk(430, LT, function(lt, dur, S)
  local E = X.h.E
  X.cues(E, {{-0.5, function(E) E:wingsOpen() end}}, lt, 0.5)
  townDo(lt, function(m, i, t) M.idle(m, t, i); K.face(m, "shock"); K.over(m, {rs = {rad(150), 0, 0}, ls = {rad(150), 0, 0}}) end)
  if X.h.hero then M.idle(X.h.hero, lt) end
  local tt = lt + 0.5 + 0.5
  soldiers(lt, function(s, i, t) flight(s, i, tt) end)
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(W(10 - 8 * u, -70 + 14 * u, 78), W(50, 6, 4)), 64, 0.002
end, {init = hbInit({soldiers = true, town = true}), far = 0.05, focus = 100, focusR = 150, settle = 1.0})


local function lowTarget(E, hh)
  if not hh then return hh end
  local d = hh.Position - E.RiderMount.WorldPosition
  d = V3(d.X, 0, d.Z); d = d.Magnitude > 0.1 and d.Unit or V3(0, 0, 1)
  local far = tonumber(workspace:GetAttribute("KFAR")) or 12
  return hh.Position + d * far + V3(0, -1, 0)
end
-- ===== 431  Then, for the first time ever, it spoke. (it lowers its head to the kid, breathing embers; a profile two-shot) =====
mk(431, LT, function(lt, dur, S)
  local E = X.h.E
  local hh = heroHead()
  X.cues(E, {{-0.5, function(E) E:wingsOpen() end}, {0.2, function(E) E:lowerHead(lowTarget(E, hh)) end}}, lt, 1.0)
  townDo(lt, function(m, i, t) M.idle(m, t, i); K.face(m, "shock") end)
  if X.h.hero then M.idle(X.h.hero, lt); K.face(X.h.hero, "determined") end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(W(40 - 6 * u, -50 + 6 * u, 9), W(20, 0, 14 + 4 * u) + V3(0.65, 0, 0.76) * 13), lerp(62, 54, u), 0.002
end, {init = hbInit({town = true}), far = 0.1, focus = 22, focusR = 20})

-- ===== 432  "Which way?" (its mouth moves on the line; close-up on the eye and mouth, warm ember caption later) =====
mk(432, LT, function(lt, dur, S)
  local E = X.h.E
  local hh = heroHead()
  X.cues(E, {{-3.0, function(E) E:wingsOpen() end}, {-2.8, function(E) E:lowerHead(lowTarget(E, hh)) end}, {0.05, function(E) E:speak(0.75) end}}, lt, 2.0)
  if X.h.hero then M.idle(X.h.hero, lt) end
  local p, cf = eyePos(E)
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local mz = E.Muzzle.WorldPosition
  local mid = p:Lerp(mz, 0.45)
  -- face to face: in front of the lowered head along its gaze, just behind the kid, who is small in the foreground
  local fd = (mz - p); fd = fd.Magnitude > 0.1 and fd.Unit or cf.LookVector
  if not workspace:GetAttribute("K432M") then
    -- head lies lowered beside the kid; profile from the jaw side: nostril, eye, open mouth
    return K.cam(V3(47994, 8, -131) + V3(0, 0.6 * u, -1.5 * u), V3(47983, 9.5, -111)), lerp(42, 38, u), 0.002
  end
  do
    local m2 = workspace:GetAttribute("K432M") or "0"
    local t2 = string.split(m2, ",")
    if t2[1] ~= "0" then
      local fdist, sd2, up2 = tonumber(t2[1]), tonumber(t2[2]), tonumber(t2[3])
      return K.cam(p + cf.LookVector * fdist + cf.RightVector * sd2 + V3(0, up2, 0), p), lerp(36, 32, u), 0.002
    end
  end
  local ov = workspace:GetAttribute("K432"); local bk, sd, uu = 12, 4.5, 1.0
  if ov then local t = string.split(ov, ","); bk, sd, uu = tonumber(t[1]), tonumber(t[2]), tonumber(t[3]) end
  local gz = E.LeftGaze.WorldPosition
  if hh then
    local dk = (hh.Position - gz); dk = dk.Unit
    local rr = V3(0, 1, 0):Cross(dk).Unit
    local tgt = gz:Lerp(mz, 0.5) + V3(0, -0.6, 0)
    return K.cam(hh.Position + dk * bk + rr * sd + V3(0, uu, 0), tgt), lerp(38, 33, u), 0.002
  end
  return K.cam(mid + fd * 20 + V3(0, 4, 0), mid), 40, 0.002
end, {init = hbInit({town = true}), far = 0.1, focus = 25, focusR = 12})

-- ===== 433  I climbed on and pointed. "Up." (the kid climbs the snout to the neck and points straight up; tilt up to the sky) =====
mk(433, LT, function(lt, dur, S)
  local E = X.h.E
  local hh = heroHead()
  X.cues(E, {{-0.5, function(E) E:wingsOpen() end}, {-0.4, function(E) E:lowerHead(lowTarget(E, hh)) end}}, lt, 2.2)
  local h = X.h.hero
  if h then
    local mount = E.RiderMount.WorldCFrame
    local u = sm(0.3, 1.5, lt)
    local p0 = W(24, 0, 6 + 3.1)
    local p1 = mount.Position + V3(0, 0.6, 0)
    local mid = p0:Lerp(p1, u) + V3(0, 7 * sin(u * pi), 0)
    h:PivotTo(CF(mid) * ANG(0, M.yawOf(-X.dock.d), 0))
    M.idle(h, lt)
    K.face(h, "determined")
    local up = sm(1.5, 1.9, lt)
    K.over(h, {rs = {rad(lerp(10, 175, up)), 0, 0}, lh = {1.3 * u, 0, 0}, rh = {1.3 * u, 0, 0}, lk = {-1.2 * u, 0, 0}, rk = {-1.2 * u, 0, 0}})
  end
  local u2 = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local mount = E.RiderMount.WorldPosition
  local cr = tonumber(workspace:GetAttribute("K433")) or 95
  local cd = tonumber(workspace:GetAttribute("K433D")) or 0
  local cy = tonumber(workspace:GetAttribute("K433Y")) or -6
  local pos = mount + X.dock.d * lerp(cd, cd - 4, u2) + X.dock.r * lerp(cr, cr - 4, u2) + V3(0, lerp(cy, cy + 3, u2), 0)
  local aimP = mount + V3(0, lerp(1, 15, sm(0.35, 1, u2)), 0)
  local hd = h and h:FindFirstChild("Head")
  if hd then aimP = hd.Position + V3(0, 2, 0) end
  return K.cam(pos + V3(0, 6, 0), aimP), lerp(46, 42, u2), 0.002
end, {init = hbInit({town = true}), far = 0.05, focus = 14, focusR = 40})

-- ===== 437  My dragon sneezed one last time, right on the king's firewood. (top-down from the dragon's head to the boat far below) =====
mk(437, LT, function(lt, dur, S)
  local E, boat = X.h.E, X.h.boat
  X.cues(E, {{0.5, function(E) E:sneeze(X.dock.o.fuel) end}}, lt, 0.3)
  local tImp = 0.5 + 1.82
  if boat then if lt >= tImp then if not X.h.ign then X.h.ign = true; boat:ignite() end; boat:seek(lt - tImp) else boat:seek(0) end end
  local h = X.h.hero
  if h then h:PivotTo(CF(E.RiderMount.WorldPosition + V3(0, 0.6, 0)) * ANG(0, M.yawOf(X.dock.d), 0)); M.idle(h, lt); K.face(h, "determined"); K.over(h, {lh = {1.3, 0, 0}, rh = {1.3, 0, 0}, lk = {-1.2, 0, 0}, rk = {-1.2, 0, 0}}) end
  local p, cf = eyePos(E)
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local sh = math.exp(-((lt - 2.3) / 0.25) ^ 2)
  return K.cam(p - cf.LookVector * 10 + V3(0, 34 - 6 * u, 0), X.dock.o.fuel), 60, 0.002 + 0.02 * sh
end, {init = hbInit({noShip = false, town = false, init = function(S, dur, H)
  local E = X.h.E; if E then E.Model:PivotTo(E.Model:GetPivot() * CF(0, 86, 0) * ANG(rad(12), 0, 0)) end
  local fu = X.dock.o.fuel; local D = require(RS:WaitForChild("KDDress"))
  D.sailboats(X.folder(), V3(fu.X, 0, fu.Z), 9, 50, 150, function(p) return (p - V3(fu.X, 0, fu.Z)).Magnitude < 36 or (p.X < OH.X + 14 and p.Z < OH.Z - 80 and p.Z > OH.Z - 176) end)
end}), far = 0.05, focus = 60, focusR = 60, settle = 1.0})

-- ===== 438  It went up like the biggest campfire in the world. (the boat erupts; the town cheers and roasts fish) =====
mk(438, LT, function(lt, dur, S)
  local boat = X.h.boat
  if boat then if not X.h.ign then X.h.ign = true; boat:ignite() end; boat:seek(lt + 0.55) end
  townDo(lt, function(m, i, t) M.gesture(m, t, "cheer", 0.1 * (i % 4), {loop = true, seed = i}); K.face(m, "laugh") end)
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(OH + V3(-18 + 6 * u, 8.2, -116), OH + V3(34, 16 + 6 * u, -74)), 62, 0.002
end, {init = hbInit({noEmber = true, noShip = false, hero = false, town = true, init = function(S, dur, H)
  townDo(0, function(m, i) local a = 3 + (i % 3) * 3; place(m, V3(OH.X - 28 + (i * 5.3) % 32, 6, OH.Z - 104 + (i % 3) * 3.2), OH + V3(40, 6, -74)) end)
end}), far = 0.1, focus = 60, focusR = 60})
return L
