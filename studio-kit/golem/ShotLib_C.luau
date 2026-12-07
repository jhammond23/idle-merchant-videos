-- ReplicatedStorage.ShotLib_C (Claude, 12-07): shots 35-58 of "THE STONE GOLEM KNELT TO [ME.]"
-- Kid stands at H.HP facing F (toward the bear), the golem kneels behind him at H.KR. House-cast joint signs:
-- shoulder/hip +X = forward, elbow +X = flex, knee -X = flex, neck +X = look up, waist -X = lean forward.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("GolemHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp, max, min, pi = math.rad, math.sin, math.cos, math.clamp, math.max, math.min, math.pi
local function look(a, b) return CFrame.lookAt(a, b) end
local headOf, gHead, sm = H.headOf, H.gHead, H.sm
local F, RIGHT, HP, UP = H.F, H.RIGHT, H.HP, V3(0, 1, 0)
local BEARYAW = H.YAW + pi
local function acts(S, names) local t = {} for _, n in ipairs(names) do local m = S.act(n); if m then t[#t + 1] = m end end return t end
local function golem(S, t) local g = S.act("Golem"); if g then return H.golemAt(S, g, t), g end; return 0, nil end
local function once(S, key, f) S._once = S._once or {}; if not S._once[key] then S._once[key] = true; f() end end
local function riders(S, t, opts)
  opts = opts or {}
  local dk, pr = S.act("DK"), S.act("Prince")
  if dk and dk:GetAttribute("Seated") then M.set(dk, {sit = {0.3, 1}}); M.over(dk, opts.dk or {waist = {rad(-6), 0, 0}}) end
  if pr and pr:GetAttribute("Seated") then M.set(pr, {sit = {0.3, 1}}); M.over(pr, opts.pr or {waist = {rad(-4), 0, 0}}) end
  return dk, pr
end
local function kneelSpec(drop, bow) -- one knee down (left), right foot forward
  return {root = CF(0, -drop, 0), lh = {0, 0, 0}, lk = {rad(-95), 0, 0}, rh = {rad(88), 0, 0}, rk = {rad(-92), 0, 0},
    waist = {rad(-(bow or 10)), 0, 0}, neck = {rad(-(bow or 10) * 1.6), 0, 0}}
end
local function aura(S, x)
  S.rate("Aura", 40 * x)
  local kg = S.act("KidGlow"); if kg then kg:FindFirstChildOfClass("PointLight").Brightness = 1.6 * x end
end
-- the kid: stands at HP facing F; idle + face + optional arm overrides
local function kid(S, t, face, over)
  local h = S.act("Hero"); if not h then return end
  if face then S.hface(h, face) end
  M.idle(h, t, 0.2)
  if over then M.over(h, over) end
  return h
end
-- the war bear's charge: idle at HP+F*26, charges (76.25-79.15), bounces off the kid's hand (79.15-79.95), sits dazed
local function bearState(t)
  local P0, PC, PB = HP + F * 26, HP + F * 5.9, HP + F * 15
  if t < 76.25 then return P0, 0, 0, 0, 0, "idle" end
  if t < 79.15 then local D = 79.15 - 76.25; local u = (t - 76.25) / D; local s = 20.1 * u ^ 1.6; return P0 - F * s, 0, 0, s, 20.1 * 1.6 * u ^ 0.6 / D, "run" end
  if t < 79.95 then local u = (t - 79.15) / 0.8; local e = 1 - (1 - u) ^ 2.2; return PC:Lerp(PB, e), rad(38) * sin(pi * u), 1.8 * sin(pi * u), 0, 0, "bounce" end
  local pushed = sm(82.78, 83.1, t) * 1.2
  return PB + F * pushed, rad(6) * sm(82.78, 82.9, t) * (1 - sm(82.9, 83.3, t)), 0, 0, 0, "dazed"
end
local function placeBear(S, t)
  local b = S.act("Bear"); if not b then return end
  local pos, pitch, hop, dist, v, mode = bearState(t)
  b:PivotTo(CF(pos.X, hop, pos.Z) * CFrame.Angles(0, BEARYAW, 0) * CFrame.Angles(pitch, 0, 0))
  if mode == "run" then M.quad(S, b, dist, v, {stride = 9, neck = -8, jaw = 22 * sm(77.0, 77.3, t)})
  elseif mode == "dazed" then M.quadIdle(S, b, t, {neck = -10 + 6 * sin(t * 3), turn = 14 * sin(t * 2.2), jaw = 8})
  else M.quadIdle(S, b, t, {neck = mode == "bounce" and 20 or 4, jaw = mode == "bounce" and 25 or 12 + 8 * sin(t * 6)}) end
  return b, pos, mode, v
end

-- 35 61.81-63.54 "I'd stood there five years." the kid, set and still, the kneeling giant behind him
L[35] = {t0 = 61.81, t1 = 63.54, light = "golden", need = {"Hero", "Golem"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); local h = kid(S, t, "determined"); aura(S, 0)
  local hp = headOf(h)
  local c = hp + F * 3.6 - RIGHT * 0.7 + V3(0, -0.7, 0)
  return look(c:Lerp(c - F * 0.6, S.ease(k)), hp + V3(0, 0.6, 0)), 50, 0.0013
end, focus = function() return 3.5 end, focusR = 1.4, far = 0.25}

-- 36 63.54-64.73 "I wasn't moving now." boots planted, dust swirling around them
L[36] = {t0 = 63.54, t1 = 64.73, light = "sunrise_gold", need = {"Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); kid(S, t, "determined")
  local c = HP + F * 2.6 + RIGHT * 1.6 + V3(0, 0.8, 0)
  return look(c:Lerp(c - F * 0.3, S.ease(k)), HP + V3(0, 0.9, 0)), 46, 0.0013
end, focus = function() return 3 end, focusR = 1.2, far = 0.5}

-- 37 64.73-67.48 "The golem tapped my shoulder with one stone finger." side-on: the giant reaches down and taps twice
L[37] = {t0 = 64.73, t1 = 67.48, light = "golden", need = {"Hero", "Golem"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; local _, g = golem(S, t)
  local h = kid(S, t, t > 66.05 and "shocked" or "determined")
  local tapJolt = 0.06 * sin(pi * clamp((t - 66.1) / 0.18, 0, 1)) + 0.06 * sin(pi * clamp((t - 66.42) / 0.18, 0, 1))
  M.over(h, {neck = {rad(4 + 30 * sm(66.2, 66.7, t)), rad(-38 * sm(66.2, 66.7, t)), 0}, waist = {rad(-5) * tapJolt * 10, 0, 0}})
  local mid = (H.KR + HP) / 2
  local c = mid + RIGHT * 24 + F * 2 + V3(0, 7, 0)
  return look(c:Lerp(c - RIGHT * 2.5, S.ease(k)), mid + F * 1.5 + V3(0, 8, 0)), 52, 0.0015
end, focus = function() return 24 end, focusR = 10, far = 0.12}

-- 38 67.48-68.52 "He had picked me." close on the kid, the stone fist resting on his shoulder
L[38] = {t0 = 67.48, t1 = 68.52, light = "sunrise_gold", need = {"Hero", "Golem"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); local h = kid(S, t, "shocked", {neck = {rad(6), rad(-18), 0}}); aura(S, 0.15 * k)
  local hp = headOf(h)
  local c = hp + F * 3.0 + RIGHT * 1.0 + V3(0, -0.2, 0)
  return look(c:Lerp(c - F * 0.4, S.ease(k)), hp + RIGHT * 0.35 + V3(0, 0.1, 0)), 46, 0.0012
end, focus = function() return 3.1 end, focusR = 1.2, far = 0.4}

-- 39 68.52-70.17 "Gold light poured into me," gold streams out of the fist and swirls around the kid
L[39] = {t0 = 68.52, t1 = 70.17, light = "golden", need = {"Hero", "Golem", "Aura"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local h = kid(S, t, "determined", {neck = {rad(12), 0, 0}, ls = {rad(14) * sm(0.2, 0.6, k), 0, rad(-20) * sm(0.2, 0.6, k)}, rs = {rad(14) * sm(0.2, 0.6, k), 0, rad(20) * sm(0.2, 0.6, k)}})
  S.rate("GoldPour", 80 * sm(0, 0.15, k)); aura(S, sm(0.05, 0.7, k))
  local hp = headOf(h)
  local c = hp + F * 5.2 + RIGHT * 3.0 + V3(0, -0.9, 0)
  return look(c:Lerp(c - F * 0.8, S.ease(k)), hp + V3(0, -0.6, 0)), 50, 0.0015
end, focus = function() return 6 end, focusR = 2.5, far = 0.3}

-- 40 70.17-71.82 "and my eyes glowed gold," extreme close: the eyes catch fire
L[40] = {t0 = 70.17, t1 = 71.82, light = "sunrise_gold", need = {"Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local h = kid(S, t, t >= 70.81 and "powered" or "determined"); aura(S, 0.35)
  S.flashLevel = 0.35 * sm(70.79, 70.83, t) * (1 - sm(70.85, 71.15, t))
  local hp = headOf(h)
  return look((hp + F * 3.0 + V3(0, -0.1, 0)):Lerp(hp + F * 2.5, S.ease(k)), hp + V3(0, 0.05, 0)), 42, 0.0012 + 0.004 * sm(70.8, 70.83, t) * (1 - sm(70.9, 71.2, t))
end, focus = function() return 2.7 end, focusR = 0.8, far = 0.6}

-- 41 71.82-72.82 "just like his." the giant's gold eyes, same light
L[41] = {t0 = 71.82, t1 = 72.82, light = "golden", need = {"Golem"},
update = function(t, k, S)
  S._t = t; local _, g = golem(S, t)
  local gh = gHead(g)
  local c = gh + F * 10 + V3(0, -8.5, 0) - RIGHT * 0.8
  return look(c:Lerp(c - F * 1.0 + V3(0, 0.6, 0), S.ease(k)), gh + V3(0, -0.6, 0)), 44, 0.0012
end, focus = function() return 12 end, focusR = 4, far = 0.4}

-- 42 72.82-74.81 "Now nothing could move me." low hero angle: gold aura, the giant rising behind him
L[42] = {t0 = 72.82, t1 = 74.81, light = "golden", need = {"Hero", "Golem"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local h = kid(S, t, "powered", {neck = {rad(4), 0, 0}}); aura(S, 1)
  local c = HP + F * 6.2 + RIGHT * 1.6 + V3(0, 1.0, 0)
  return look(c:Lerp(c - F * 1.2 + V3(0, -0.2, 0), S.ease(k)), HP + V3(0, 5.5, 0)), 56, 0.0015
end, focus = function() return 6.5 end, focusR = 3, far = 0.2}

-- 43 74.81-76.19 "The Prince grabbed the reins," he lunges past the Dark Knight and yanks them
L[43] = {t0 = 74.81, t1 = 76.19, light = "golden", need = {"Bear", "DK", "Prince"},
init = function(S) M.preload(acts(S, {"DK", "Prince"}), {"sit"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); placeBear(S, t)
  local g = sm(75.2, 75.5, t); local yank = sm(75.6, 75.75, t) * (1 - sm(75.8, 76.0, t))
  riders(S, t, {dk = {waist = {rad(-4), 0, 0}, neck = {rad(-4), rad(70) * g, 0}},
    pr = {waist = {rad(-30) * g + rad(20) * yank, 0, 0}, ls = {rad(80) * g - rad(25) * yank, 0, rad(18)}, rs = {rad(80) * g - rad(25) * yank, 0, rad(-18)}, le = {rad(30 + 50 * yank), 0, 0}, re = {rad(30 + 50 * yank), 0, 0}}})
  S.face(S.act("Prince"), "angry")
  local dh = headOf(S.act("DK"))
  local c = dh - RIGHT * 8.5 - F * 1.5 + V3(0, -0.6, 0)
  return look(c:Lerp(c + RIGHT * 0.9, S.ease(k)), dh + F * 1.0 + V3(0, -0.5, 0)), 50, 0.0018
end, focus = function() return 8 end, focusR = 3.5, far = 0.3}

-- 44 76.19-77.72 "and the war bear charged." low by the kid as the bear thunders in
L[44] = {t0 = 76.19, t1 = 77.72, light = "golden", need = {"Bear", "Hero"},
init = function(S) M.preload(acts(S, {"DK", "Prince", "Hero"}), {"sit", "idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); kid(S, t, "powered"); aura(S, 1)
  local b, pos, mode, v = placeBear(S, t)
  riders(S, t, {dk = {waist = {rad(-18), 0, 0}}, pr = {waist = {rad(-20), 0, 0}, ls = {rad(70), 0, rad(16)}, rs = {rad(70), 0, rad(-16)}}})
  local bd = S.act("BearDust"); if bd then bd.CFrame = CF(pos + V3(0, 0.4, 0)); S.rate("BearDust", mode == "run" and 30 or 0) end
  local c = HP + F * 1.3 + RIGHT * 2.4 + V3(0, 1.1, 0)
  return look(c, pos + V3(0, 3.6, 0)), 56, 0.002 + 0.004 * clamp((v or 0) / 10, 0, 1)
end, focus = function(t, S) local p = bearState(t); return (p - (HP + F * 1.3 + RIGHT * 2.4)).Magnitude end, focusR = 6, far = 0.2}

-- 45 77.72-78.94 "I held up one hand." side-on: one small palm against the charging bear
L[45] = {t0 = 77.72, t1 = 78.94, light = "golden", need = {"Bear", "Hero"},
init = function(S) M.preload(acts(S, {"DK", "Prince", "Hero"}), {"sit", "idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local up = sm(77.8, 78.1, t)
  kid(S, t, "powered", {rs = {rad(96) * up, 0, rad(-6) * up}, re = {rad(6) * up, 0, 0}}); aura(S, 1)
  local b, pos = placeBear(S, t)
  riders(S, t, {dk = {waist = {rad(-18), 0, 0}}, pr = {waist = {rad(-20), 0, 0}}})
  local c = HP + F * 3.0 + RIGHT * 11 + V3(0, 2.9, 0)
  return look(c, HP + F * 2.6 + V3(0, 2.8, 0)), 62, 0.0018
end, focus = function() return 9.5 end, focusR = 4, far = 0.2}

-- 46 78.94-81.72 "The war bear bounced off it like a snowball off a mountain." contact, gold ring, the bear flips back
L[46] = {t0 = 78.94, t1 = 81.72, light = "golden", need = {"Bear", "Hero", "ShockHand"},
init = function(S) M.preload(acts(S, {"DK", "Prince", "Hero"}), {"sit", "idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  kid(S, t, "powered", {rs = {rad(96), 0, rad(-6)}, re = {rad(6), 0, 0}}); aura(S, 1)
  local b, pos, mode = placeBear(S, t)
  local hit = sm(79.15, 79.2, t) * (1 - sm(79.4, 80.2, t))
  riders(S, t, {dk = {waist = {rad(-10 + 45 * hit), 0, 0}, neck = {rad(30) * hit, 0, 0}, ls = {rad(120) * hit, 0, 0}, rs = {rad(120) * hit, 0, 0}},
    pr = {waist = {rad(-10 + 50 * hit), 0, 0}, neck = {rad(30) * hit, 0, 0}, ls = {rad(140) * hit, 0, 0}, rs = {rad(140) * hit, 0, 0}}})
  S.face(S.act("Prince"), t > 79.15 and "shock" or "angry")
  local r = clamp((t - 79.15) / 0.5, 0, 1)
  local sh = S.act("ShockHand"); if sh then sh.Size = V3(0.12, 1 + 15 * r, 1 + 15 * r); sh.Transparency = (t < 79.15) and 1 or (0.15 + 0.85 * r) end
  if t > 79.15 then once(S, "hit", function() S.emit("HitDust", 30) end) end
  if t > 79.95 then once(S, "land", function() S.emit("BounceDust", 45) end) end
  local c = HP + F * 6.0 + RIGHT * 26 + V3(0, 4.2, 0)
  local shake = 0.0018 + 0.03 * sm(79.15, 79.18, t) * (1 - sm(79.2, 79.7, t)) + 0.012 * sm(79.95, 79.98, t) * (1 - sm(80, 80.4, t))
  return look(c:Lerp(c - RIGHT * 2, S.ease(k)), HP + F * 6.0 + V3(0, 4, 0)), 62, shake
end, focus = function() return 26 end, focusR = 9, far = 0.12}

-- 47 81.72-83.00 "I gave one little push," over the kid's shoulder; a gold shockwave rolls out to the bear
L[47] = {t0 = 81.72, t1 = 83.00, light = "golden", need = {"Bear", "Hero", "ShockPush"},
init = function(S) M.preload(acts(S, {"DK", "Prince", "Hero"}), {"sit", "idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local back = sm(81.95, 82.25, t); local thrust = sm(82.33, 82.46, t)
  kid(S, t, "powered", {rs = {rad(96 - 10 * back + 10 * thrust), 0, rad(-6)}, re = {rad(6 + 70 * back - 76 * thrust), 0, 0}, waist = {rad(-6) * thrust, 0, 0}}); aura(S, 1)
  local b, pos = placeBear(S, t)
  local hit = sm(82.78, 82.85, t)
  riders(S, t, {dk = {waist = {rad(10 + 40 * hit), 0, 0}, neck = {rad(20), 0, 0}}, pr = {waist = {rad(10 + 45 * hit), 0, 0}, neck = {rad(20), 0, 0}}})
  S.face(S.act("Prince"), "shock")
  local u = clamp((t - 82.46) / 0.34, 0, 1)
  local sp = S.act("ShockPush")
  if sp then
    local p0 = HP + F * 1.4 + V3(0, 3.6, 0)
    sp.CFrame = CFrame.lookAt(p0 + F * 13 * u, p0 + F * 14) * CFrame.Angles(0, rad(90), 0)
    sp.Size = V3(0.12, 2 + 7 * u, 2 + 7 * u); sp.Transparency = t < 82.46 and 1 or (0.1 + 0.6 * u)
  end
  local c = HP - F * 2.7 + RIGHT * 1.2 + V3(0, 3.9, 0)
  return look(c, HP + F * 15 + V3(0, 4.2, 0)), 52, 0.0016 + 0.012 * sm(82.46, 82.5, t) * (1 - sm(82.5, 82.9, t))
end, focus = function() return 15 end, focusR = 8, far = 0.15}

-- 48 83.00-85.58 "and both riders flew into the horse trough." two arcs across the sky and a double splash
local function flight(S, t, m, startCF, endPos, t0, t1, spin)
  if not m then return end
  local u = clamp((t - t0) / (t1 - t0), 0, 1)
  local p0 = startCF.Position
  local p = p0:Lerp(endPos, u) + V3(0, 9 * sin(pi * u) * (u < 1 and 1 or 0), 0)
  local rot = CFrame.Angles(spin * u * 2 * pi, 0, spin * 0.5 * u * pi)
  if t < t0 then m:PivotTo(startCF) else m:PivotTo(CF(p) * (startCF - p0) * (u < 1 and rot or CFrame.Angles(0, 0, 0))) end
  local fl = (t >= t0 and u < 1) and 1 or 0
  M.idle(m, t, 1.1)
  M.over(m, {ls = {rad(150) * fl, 0, rad(-40) * fl}, rs = {rad(150) * fl, 0, rad(40) * fl}, lh = {rad(40) * fl * sin(t * 20), 0, 0}, rh = {rad(-40) * fl * sin(t * 20), 0, 0}, le = {rad(30) * fl, 0, 0}, re = {rad(30) * fl, 0, 0}})
  return u
end
L[48] = {t0 = 83.00, t1 = 85.58, light = "golden", need = {"Bear", "DK", "Prince", "TroughWater"},
init = function(S)
  M.preload(acts(S, {"DK", "Prince", "Hero"}), {"idle"})
  local b = S.act("Bear"); local sd = b and b:FindFirstChild("Saddle", true)
  if sd then S._dk0 = sd.CFrame * CF(0, 2.7, -0.3); S._pr0 = sd.CFrame * CF(0, 2.5, 1.75) end
end,
update = function(t, k, S)
  S._t = t; golem(S, t); kid(S, t, "powered", {rs = {rad(70) * (1 - sm(83.3, 83.8, t)), 0, 0}})
  placeBear(S, t)
  local dk, pr = S.act("DK"), S.act("Prince")
  if S._dk0 then
    local u1 = flight(S, t, dk, S._dk0, H.TROUGH + V3(0, 1.3, 0) - F * 1.6, 83.12, 84.55, 1)
    local u2 = flight(S, t, pr, S._pr0, H.TROUGH + V3(0, 1.0, 0) + F * 1.6, 83.2, 84.7, -1.2)
    if t > 84.55 then once(S, "s1", function() S.emit("Splash", 60) end) end
    if t > 84.7 then once(S, "s2", function() S.emit("Splash", 50) end) end
  end
  S.face(pr, "shock")
  local mid = HP + F * 15 + RIGHT * 3.25
  local c = mid + F * 17 + V3(0, 5.5, 0)
  return look(c:Lerp(c - F * 1.5, S.ease(k)), mid + V3(0, 5, 0)), 62, 0.0018 + 0.008 * sm(84.55, 84.58, t) * (1 - sm(84.6, 85, t))
end, focus = function() return 17 end, focusR = 8, far = 0.15}

-- 49 85.58-87.48 "The Dark Knight climbed out and knelt." dripping, he hauls himself over the rim and drops to one knee
L[49] = {t0 = 85.58, t1 = 87.48, light = "golden", need = {"DK", "TroughWater"},
init = function(S) M.preload(acts(S, {"DK"}), {"idle"}); local d = S.act("DK"); S._dkY = d and d:GetPivot().Y end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local d = S.act("DK"); if not d then return look(V3(), V3(1, 0, 0)), 50 end
  local y0 = S._dkY or 3
  local out = H.TROUGH - RIGHT * 2.9
  local u = sm(85.65, 86.55, t)
  local p = H.TROUGH:Lerp(out, u)
  local y = y0 - 0.9 * (1 - u) + 1.4 * sin(pi * u) - 0.4 * u
  local face = (HP - out); local yaw = math.atan2(-face.X, -face.Z)
  d:PivotTo(CF(p.X, y, p.Z) * CFrame.Angles(0, yaw, 0))
  M.idle(d, t, 2.2)
  local kn = sm(86.65, 87.15, t)
  local spec = kneelSpec(1.6 * kn, 14 * kn)
  for key, v in pairs(spec) do if type(v) == "table" then spec[key] = {v[1] * kn, v[2] * kn, v[3] * kn} end end
  spec.ls = {rad(60) * (1 - kn) * u, 0, 0}; spec.rs = {rad(60) * (1 - kn) * u, 0, 0}
  M.over(d, spec)
  local c = out + F * 10 - RIGHT * 3 + V3(0, 3.4, 0)
  return look(c, (H.TROUGH + out) / 2 + V3(0, 2.2, 0)), 52, 0.0015
end, focus = function() return 10.5 end, focusR = 3, far = 0.3}

-- 50 87.48-89.17 "Then the whole Arena knelt." rising crane over the kneeling giant: knights, Dark Knight and the stands all bow
L[50] = {t0 = 87.48, t1 = 89.17, light = "golden", need = {"Golem", "Hero"},
init = function(S) M.preload(acts(S, {"Hero", "DK", "KnightCaptain", "KnightSilver", "KnightAzure", "KnightCrimson"}), {"idle"}); M.crowd(S, 0, nil) end,
update = function(t, k, S)
  S._t = t; golem(S, t); kid(S, t, "powered"); aura(S, 0.8)
  local kn = 1
  for i, n in ipairs({"KnightCaptain", "KnightSilver", "KnightAzure", "KnightCrimson"}) do
    local m = S.act(n); if m then local a = sm(87.5 + i * 0.12, 88.1 + i * 0.12, t); M.idle(m, t, i); local sp = kneelSpec(1.6 * a, 16 * a); for key, v in pairs(sp) do if type(v) == "table" then sp[key] = {v[1] * a, v[2] * a, v[3] * a} end end; M.over(m, sp) end
  end
  local d = S.act("DK"); if d then M.idle(d, t, 2); M.over(d, kneelSpec(1.6, 16)) end
  if k > 1.01 then M.crowd(S, t, nil) else M.crowd(S, t, "bow", sm(0.05, 0.55, k)) end
  local c0 = H.KR - F * 24 + RIGHT * 12 + V3(0, 27, 0)
  local c = c0:Lerp(c0 - F * 3 + V3(0, 7, 0), S.ease(k))
  return look(c, HP + F * 12 + V3(0, 1, 0)), 62, 0.0015
end, focus = function() return 30 end, focusR = 20, far = 0.08}

-- 51 89.17-90.87 "The Prince stood there, dripping." soaked to the waist, straw in his hair
L[51] = {t0 = 89.17, t1 = 90.87, light = "golden", need = {"Prince", "TroughWater"},
init = function(S) M.preload(acts(S, {"Prince"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local p = S.act("Prince"); M.idle(p, t * 0.7, 0.9); M.over(p, {neck = {rad(-14), 0, 0}, ls = {rad(8), 0, rad(-8)}, rs = {rad(8), 0, rad(8)}})
  S.face(p, "deadpan")
  local ph = headOf(p)
  local c = ph - F * 5.2 + RIGHT * 0.8 + V3(0, -0.3, 0)
  return look(c:Lerp(c + (ph - c).Unit * 0.8, S.ease(k)), ph + V3(0, -0.7, 0)), 48, 0.0012
end, focus = function() return 5 end, focusR = 2, far = 0.35}

-- 52 90.87-92.63 "I said, 'Now who smells like...'" the kid grins and says it
L[52] = {t0 = 90.87, t1 = 92.63, light = "sunrise_gold", need = {"Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); aura(S, 0.5)
  local h = S.act("Hero")
  local j, r, w, on = M.lipAt("Hero", t)
  local face = "grin0"
  if on then if r > 0.35 then face = "grinO" elseif j > 0.5 then face = "grin2" elseif j > 0.14 then face = "grin1" end end
  S.hface(h, face)
  M.idle(h, t, 0.2); M.over(h, {neck = {rad(3), rad(10) * sm(91.4, 91.8, t), 0}})
  local hp = headOf(h)
  local c = hp + F * 3.0 - RIGHT * 0.5 + V3(0, -0.25, 0)
  return look(c:Lerp(c - F * 0.5, S.ease(k)), hp + V3(0, -0.1, 0)), 44, 0.0012
end, focus = function() return 3 end, focusR = 1, far = 0.4}

-- 53 92.63-93.71 "...a horse?" a warhorse leans in and sniffs the soaked Prince
L[53] = {t0 = 92.63, t1 = 93.71, light = "golden", need = {"Prince", "Horse"},
init = function(S) M.preload(acts(S, {"Prince"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local hz = S.act("Horse"); if hz then M.quadIdle(S, hz, t, {neck = -32 + 6 * sin(t * 18) * sm(92.8, 93.0, t), turn = 0}) end
  local p = S.act("Prince"); M.idle(p, t, 0.9)
  local lean = sm(92.9, 93.2, t)
  M.over(p, {waist = {rad(14) * lean, 0, 0}, neck = {rad(-6), rad(-35) * lean, 0}, ls = {rad(30) * lean, 0, 0}})
  S.face(p, lean > 0.4 and "angry" or "deadpan")
  local ph = headOf(p)
  local c = ph - F * 7.5 - RIGHT * 3.2 + V3(0, 0.6, 0)
  return look(c, ph + RIGHT * 1.6 + V3(0, 0.1, 0)), 52, 0.0013
end, focus = function() return 6.5 end, focusR = 2.5, far = 0.3}

-- 54 93.71-95.25 "Then the King knighted me." the kid kneels; the King's sword touches one shoulder, then the other
L[54] = {t0 = 93.71, t1 = 95.25, light = "golden", need = {"Hero", "King"},
init = function(S) M.preload(acts(S, {"Hero", "King"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local h = S.act("Hero"); S.hface(h, "determined"); M.idle(h, t, 0.2); M.over(h, kneelSpec(1.1, 12))
  local kg = S.act("King"); M.idle(kg, t, 1.7); S.face(kg, "wise")
  local raise = sm(93.75, 94.15, t); local touch1 = sm(94.25, 94.45, t); local cross = sm(94.6, 94.95, t)
  M.over(kg, {rs = {rad(130 * raise - 62 * touch1), 0, rad(-6 - 22 * cross)}, re = {rad(10), 0, 0}, neck = {rad(-16), 0, 0}})
  local c = HP + F * 1.6 + RIGHT * 9 + V3(0, 2.9, 0)
  return look(c:Lerp(c - RIGHT * 1, S.ease(k)), HP + F * 1.6 + V3(0, 3.2, 0)), 54, 0.0013
end, focus = function() return 9 end, focusR = 4, far = 0.2}

-- 55 95.25-97.20 "Next year, I do the picking." he strolls down a new line of hopeful kids
L[55] = {t0 = 95.25, t1 = 97.20, light = "golden", need = {"Hero", "Mira"},
init = function(S) M.preload(acts(S, {"Hero", "TownKidFinn", "TownKidPip", "TownKidNell", "TownKidBea", "Brick", "Mira"}), {"idle", "walk"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local h = S.act("Hero"); S.hface(h, "winning")
  local pos = M.walk(h, t, 95.0, 97.6, V3(7966, 0, 5.6), V3(7990, 0, 5.6), {a0 = 0.15, a1 = 0.2})
  M.lookAt(h, V3(pos.X + 2, 4, 3), 0.5)
  for i, n in ipairs({"TownKidFinn", "TownKidPip", "TownKidNell", "TownKidBea", "Brick", "Mira"}) do
    local m = S.act(n); if m then M.idle(m, t, i * 0.7); M.lookAt(m, headOf(h), 0.85); S.face(m, "smile") end
  end
  local c = V3(pos.X + 2.5, 3.4, 14)
  return look(c, V3(pos.X + 1.5, 3.2, 4.8)), 54, 0.0018
end, focus = function() return 8.4 end, focusR = 4, far = 0.2}

-- 56 97.20-100.80 "Should I pick the Prince? A, yes, he cleans stables." straw in his hair, sweeping up after the horses
L[56] = {t0 = 97.20, t1 = 100.80, light = "golden", need = {"Prince", "Horse"},
init = function(S) M.preload(acts(S, {"Prince"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t
  local p = S.act("Prince"); M.idle(p, t, 0.9)
  local sw = sin(t * 5.2)
  M.over(p, {rs = {rad(38), 0, rad(-14 + 26 * sw)}, re = {rad(24), 0, 0}, ls = {rad(52), 0, rad(30 + 10 * sw)}, le = {rad(70), 0, 0},
    waist = {rad(-16), rad(14 * sw), 0}, neck = {rad(-14), 0, 0}})
  S.face(p, "deadpan")
  for i, n in ipairs({"Horse", "Horse2"}) do local hz = S.act(n); if hz then M.quadIdle(S, hz, t + i * 2, {neck = -8, turn = 10 * i - 15}) end end
  local c = V3(7996.2, 3.3, 9.0)
  return look(c:Lerp(V3(7995.4, 3.2, 9.4), S.ease(k)), V3(7990, 2.4, 12.6)), 54, 0.0013
end, focus = function() return 7 end, focusR = 3, far = 0.25}

-- 57 100.80-103.10 "B, no, he waits five years." the Prince alone on the line at night; the torches die
L[57] = {t0 = 100.80, t1 = 103.10, light = "night_blue", need = {"Prince", "TorchA", "TorchB"},
init = function(S) M.preload(acts(S, {"Prince"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; H.sleepGolem(S)
  local g = S.act("Golem"); if g then S.golemGlow(g, 0) end
  local p = S.act("Prince"); M.idle(p, t * 0.6, 0.9); M.over(p, {neck = {rad(-10), 0, 0}}); S.face(p, "deadpan")
  for i, n in ipairs({"TorchA", "TorchB"}) do
    local on = k < ({0.45, 0.75})[i]
    local tp = S.act(n); if tp then local pe = tp:FindFirstChildOfClass("ParticleEmitter"); if pe then pe.Enabled = on end; local l = tp:FindFirstChild("TorchLight"); if l then l.Enabled = on; l.Brightness = 0.45 * (1 + 0.18 * math.noise(t * 6, i)); l.Range = 9 end end
  end
  local ph = headOf(p)
  return look((ph + V3(0.8, -1.8, -6.5)):Lerp(ph + V3(0.6, -1.6, -5.6), S.ease(k)), ph + V3(0, -0.8, 0)), 52, 0.0012
end, focus = function() return 6.2 end, focusR = 3, far = 0.3}

-- 58 103.10-105.73 "Either way, I'm picking from the back of the line first." he taps the last kid in line; she lights up
L[58] = {t0 = 103.10, t1 = 105.73, light = "golden", need = {"Hero", "Mira"},
init = function(S) M.preload(acts(S, {"Hero", "TownKidFinn", "TownKidPip", "TownKidNell", "TownKidBea", "Brick", "Mira"}), {"idle", "cheer"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local h, mira = S.act("Hero"), S.act("Mira")
  S.hface(h, "winning"); M.idle(h, t, 0.2)
  local tk = (t - 103.45) / 1.15
  if tk > 0 then M.over(h, H.tapSpec(clamp(tk, 0, 1), false, 62)) end
  M.lookAt(h, headOf(mira) - V3(0, 0.5, 0), 0.7)
  if t > 104.3 then M.gesture(mira, t, "cheer", 104.3, {seed = 1}); S.face(mira, "smile") else M.idle(mira, t, 1); M.lookAt(mira, headOf(h), 0.9) end
  for i, n in ipairs({"TownKidFinn", "TownKidPip", "TownKidNell", "TownKidBea", "Brick"}) do
    local m = S.act(n); if m then M.idle(m, t, i * 0.7); M.lookAt(m, headOf(mira), 0.7); S.face(m, t > 104.3 and "open" or "smile") end
  end
  local c = V3(8001.2, 3.5, 6.0)
  return look(c:Lerp(V3(8000.4, 3.4, 5.7), S.ease(k)), V3(7994.6, 3.3, 3.9)), 54, 0.0013
end, focus = function() return 6.4 end, focusR = 2.8, far = 0.2}
return L
