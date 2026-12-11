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
    for i, n in ipairs(TOWN) do local m = act(S, n); if m then local a = 40 + (i % 3) * 4.5; local b = -44 + i * 7.6; place(m, clampPlat(W(a, b, 6)), W(0, 0, 6)); X.h["town" .. i] = m end end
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
local function eyePos(E) return E.EyeLine.WorldPosition, E.EyeLine.WorldCFrame end

-- ===== 417  the ship with a cage as big as a church sails into the harbor (extreme low angle from the dock, slow tilt up) =====
mk(417, LT, function(lt, dur, S)
  local h = X.h
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  if h.ship then h.ship.Model:PivotTo(h.shipBase * CF(0, 0, 70 * (1 - eout(u)))) end
  local pos = OH + V3(-62, 4.0, -38)
  local tgt = OH + V3(0, lerp(12, 62, sm(0, 1, u)), 22)
  return K.cam(pos, tgt), 62, 0.002
end, {init = hbInit({noEmber = true, noBoat = true, hero = false}), far = 0.05, focus = 80, focusR = 80})

-- ===== 421  It let them drag it out to the ship. (aerial crane down: fifty soldiers haul, the town watches) =====
mk(421, LT, function(lt, dur, S)
  local E = X.h.E
  X.cues(E, {}, lt, 0.5 + math.max(lt, 0) * 0.3)
  soldiers(lt, function(s, i, t) local D = X.dock; local sw = sin(t * 3 + i) * 0.15; setSol(s, s.pos, W(0, 0, 6), {l = sw, r = 1.4 + sw, plumeTilt = -0.2}) end)
  townDo(lt, function(m, i, t) M.idle(m, t, i); end)
  if X.h.hero then M.idle(X.h.hero, lt) end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(W(-40, lerp(125, 52, eout(u)), -40 + 20 * u), W(14, 28, 4)), 62, 0.002
end, {init = hbInit({soldiers = true, town = true}), far = 0.05, focus = 90, focusR = 90, settle = 0.8})
return L
