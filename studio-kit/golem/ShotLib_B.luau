-- ReplicatedStorage.ShotLib_B (Claude, 12-07): shots 13-34 of "THE STONE GOLEM KNELT TO [ME.]"
-- The golem comes from H.golemAt (one timeline for every angle); people use Roblox animations via Motion.
-- House-cast rigs: shoulder +X = arm forward, elbow +X = flex, neck +X = look up, waist -X = lean forward, hip +X = leg forward.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("GolemHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp, max, min = math.rad, math.sin, math.cos, math.clamp, math.max, math.min
local function look(a, b) return CFrame.lookAt(a, b) end
local headOf, gHead, sm = H.headOf, H.gHead, H.sm
local F, RIGHT, UP = H.F, H.RIGHT, V3(0, 1, 0)
local function acts(S, names) local t = {} for _, n in ipairs(names) do local m = S.act(n); if m then t[#t + 1] = m end end return t end
local function golem(S, t, opts) local g = S.act("Golem"); if g then return H.golemAt(S, g, t, opts), g end; return 0, nil end
local function once(S, key, f) S._once = S._once or {}; if not S._once[key] then S._once[key] = true; f() end end
local function riders(S, t, opts)  -- seated riders on the bear: sit animation + per-shot arm/torso overrides
  opts = opts or {}
  local dk, pr = S.act("DK"), S.act("Prince")
  if dk and dk:GetAttribute("Seated") then M.set(dk, {sit = {0.3, 1}}); M.over(dk, opts.dk or {waist = {rad(-6), 0, 0}}) end
  if pr and pr:GetAttribute("Seated") then M.set(pr, {sit = {0.3, 1}}); M.over(pr, opts.pr or {waist = {rad(-4), 0, 0}}) end
  return dk, pr
end
local function bearIdle(S, t, opts) local b = S.act("Bear"); if b then M.quadIdle(S, b, t, opts) end; return b end

-- 13 21.29-23.47 "the Prince said. 'You smell like a horse.'" Prince holds his nose and sneers; the Dark Knight laughs
L[13] = {t0 = 21.29, t1 = 23.47, light = "golden", need = {"Prince", "DK", "Hero"},
init = function(S) M.preload(acts(S, {"Prince", "DK", "Hero"}), {"idle", "laugh"}) end,
update = function(t, k, S)
  S._t = t; H.sleepGolem(S)
  local p, d, h = S.act("Prince"), S.act("DK"), S.act("Hero")
  M.idle(h, t, 0.2)
  M.idle(p, t, 0.9)
  local pinch = sm(21.95, 22.25, t)
  M.over(p, {ls = {rad(66) * pinch, 0, rad(58) * pinch}, le = {rad(128) * pinch, 0, 0}, rs = {rad(38) * pinch, 0, rad(-8)}, re = {rad(20) * pinch, 0, 0}})
  M.lookAt(p, headOf(h), 0.8)
  S.face(p, "smug"); M.talk(p, t, "Prince")
  M.gesture(d, t, "laugh", 21.9, {rate = 1.0, seed = 2.2})
  local pp = headOf(p)
  local fp = (headOf(h) - pp); fp = V3(fp.X, 0, fp.Z).Unit
  local side = V3(-fp.Z, 0, fp.X)
  local from = pp + fp * 6.2 + side * 1.6 + V3(0, -0.6, 0)
  return look(from:Lerp(from - fp * 0.6, S.ease(k)), pp + V3(0, -0.6, 0) - fp * 1.6 - side * 0.9), 50, 0.0016
end, focus = function() return 6.4 end, focusR = 3.5, far = 0.4}

-- 14 23.47-25.10 "The whole Arena laughed." the south stands rock with laughter
L[14] = {t0 = 23.47, t1 = 25.10, light = "golden", need = {"Golem"},
init = function(S) M.crowd(S, 0, nil) end,
update = function(t, k, S)
  S._t = t; H.sleepGolem(S)
  if k > 1.01 then M.crowd(S, t, nil) else M.crowd(S, t, "laugh", sm(0, 0.12, k)) end
  return look(V3(8049, 3.6, -14):Lerp(V3(8051, 3.8, -15.5), S.ease(k)), V3(8076, 8.5, -30)), 50, 0.0022
end, focus = function() return 29 end, focusR = 12, far = 0.15}

-- 15 25.10-26.21 "My eyes burned." close on the kid, eyes wet
L[15] = {t0 = 25.10, t1 = 26.21, light = "golden", need = {"Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; H.sleepGolem(S)
  local h = S.act("Hero"); S.hface(h, "hurt"); M.idle(h, t, 0.2); M.over(h, {neck = {rad(-7), 0, 0}})
  local hp = headOf(h)
  return look((hp + V3(0.15, -0.12, -2.4)):Lerp(hp + V3(0.1, -0.08, -1.95), S.ease(k)), hp + V3(0, -0.05, 0)), 38, 0.0012
end, focus = function(t, S) return 2.2 end, focusR = 0.6, far = 0.6}

-- 16 26.21-27.95 "My feet didn't move." boots planted on the chalk line, sand drifting past
L[16] = {t0 = 26.21, t1 = 27.95, light = "golden", need = {"Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; H.sleepGolem(S)
  local h = S.act("Hero"); M.idle(h, t, 0.2)
  return look(V3(7959.2, 0.9, 5.8):Lerp(V3(7959.6, 0.85, 6.3), S.ease(k)), V3(7962, 0.9, 9.9)), 44, 0.0015
end, focus = function() return 4.8 end, focusR = 1.6, far = 0.5}

-- 17 27.95-29.35 "Then, above the gate," tilt up the gate to the sleeping stone face
L[17] = {t0 = 27.95, t1 = 29.35, light = "golden", need = {"Golem"},
update = function(t, k, S)
  S._t = t; local _, g = golem(S, t)
  local aim = V3(7916, 9, 0):Lerp(gHead(g) + V3(0, -1, 0), S.ease(S.sm(0.05, 0.95, k)))
  return look(V3(7945, 3.5, 7), aim), 48, 0.0015
end, focus = function() return 34 end, focusR = 14, far = 0.15}

-- 18 29.35-30.97 "the golem opened his eyes." extreme close: the stone lids part, gold light inside
L[18] = {t0 = 29.35, t1 = 30.97, light = "golden", need = {"Golem"},
update = function(t, k, S)
  S._t = t; local _, g = golem(S, t)
  once(S, "brow", function() end)
  if t > 29.95 then once(S, "browdust", function() S.emit("BrowDust", 18) end) end
  local hp = gHead(g)
  local x = S.ease(k)
  return look((hp + V3(15, -1.6, 2.6)):Lerp(hp + V3(12.5, -1.3, 2.1), x), hp + V3(0.4, 0.4, 0)), 50, 0.0012 + 0.004 * sm(0.36, 0.42, k) * (1 - sm(0.42, 0.6, k))
end, focus = function() return 13.5 end, focusR = 4, far = 0.4}

-- 19 30.97-32.28 "They glowed gold," the glow runs down the cracks of his whole body
L[19] = {t0 = 30.97, t1 = 32.28, light = "golden", need = {"Golem", "ChestGlow"},
update = function(t, k, S)
  S._t = t; local _, g = golem(S, t)
  local cg = S.act("ChestGlow"); if cg then cg:FindFirstChildOfClass("PointLight").Brightness = 2.2 * sm(30.97, 31.75, t) end
  S.flashLevel = 0.12 * sm(0.0, 0.25, k) * (1 - sm(0.3, 0.7, k))
  return look(V3(7945, 3, -9):Lerp(V3(7943, 3.4, -8), S.ease(k)), V3(7916, 24, 0)), 50, 0.002
end, focus = function() return 32 end, focusR = 14, far = 0.15}

-- 20 32.28-33.39 "like two lanterns." the kid looks up into the gold light, stunned
L[20] = {t0 = 32.28, t1 = 33.39, light = "golden", need = {"Hero", "LanternLight"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  local h = S.act("Hero"); S.hface(h, "shocked"); M.idle(h, t, 0.2); M.over(h, {neck = {rad(18), 0, 0}})
  local ll = S.act("LanternLight"); if ll then ll:FindFirstChildOfClass("PointLight").Brightness = 1.1 + 0.15 * sin(t * 9) end
  local hp = headOf(h)
  return look((hp + V3(-2.7, -0.45, 0.55)):Lerp(hp + V3(-2.3, -0.4, 0.45), S.ease(k)), hp + V3(0, 0.05, 0)), 40, 0.0012
end, focus = function() return 2.6 end, focusR = 0.9, far = 0.5}

-- 21 33.39-35.66 "He hadn't moved in three hundred years." he lifts his head; dust and moss pour off him
L[21] = {t0 = 33.39, t1 = 35.66, light = "golden", need = {"Golem", "NeckDust"},
update = function(t, k, S)
  S._t = t; golem(S, t)
  if t > 33.55 then once(S, "d1", function() S.emit("NeckDust", 30); S.emit("MossFall", 40) end) end
  if t > 34.1 then once(S, "d2", function() S.emit("ShoulderDustL", 22); S.emit("ShoulderDustR", 22) end) end
  return look(V3(7949, 6.5, 13):Lerp(V3(7946, 6.8, 11.5), S.ease(k)), V3(7916, 25, 0)), 52, 0.0022
end, focus = function() return 40 end, focusR = 16, far = 0.12}

-- 22 35.66-38.66 "The Dark Knight and the Prince rode a war bear up to the golem." tracking the charge to the gate
L[22] = {t0 = 35.66, t1 = 38.66, light = "golden", need = {"Bear", "DK", "Prince", "Golem"},
init = function(S) M.preload(acts(S, {"DK", "Prince", "Hero"}), {"sit", "idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t)
  M.idle(S.act("Hero"), t, 0.2)
  local b = S.act("Bear")
  local p0 = H.B1 + V3(30, 0, -9)
  local dist, v, pos = M.drive(b, t, 35.3, 38.45, p0, H.B1, {a0 = 0, a1 = 0.3, y = 0})
  local yawPath = M.yawOf((H.B1 - p0).Unit); local yawEnd = H.YAW + math.pi
  local yy = yawPath + (yawEnd - yawPath) * sm(37.6, 38.6, t)
  b:PivotTo(CF(pos.X, 0, pos.Z) * CFrame.Angles(0, yy, 0))
  M.quad(S, b, dist, v, {stride = 10, size = 1, neck = -6})
  riders(S, t, {dk = {waist = {rad(-14 + 5 * sin(dist * 0.63)), 0, 0}, neck = {rad(6), 0, 0}}, pr = {waist = {rad(-10 + 4 * sin(dist * 0.63 + 0.5)), 0, 0}}})
  S.face(S.act("Prince"), "smug")
  local c = pos + RIGHT * 13 + F * 4 + V3(0, 4.2, 0)
  return look(c, pos + V3(0, 4, 0) - F * 3), 52, 0.0025
end, focus = function() return 13.5 end, focusR = 6, far = 0.2}

-- 23 38.66-40.40 "'I am the last one standing,'" the Dark Knight thumps his chest and raises a fist
L[23] = {t0 = 38.66, t1 = 40.40, light = "golden", need = {"Bear", "DK", "Prince"},
init = function(S) M.preload(acts(S, {"DK", "Prince"}), {"sit"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); bearIdle(S, t, {neck = 4, jaw = 6})
  local thump = sm(38.7, 38.95, t) * (1 - sm(39.1, 39.35, t))
  local fist = sm(39.25, 39.65, t)
  riders(S, t, {dk = {waist = {rad(6 * fist), 0, 0}, ls = {rad(70 * thump), 0, rad(40 * thump)}, le = {rad(110 * thump), 0, 0},
    rs = {rad(165 * fist), 0, rad(-10 * fist)}, re = {rad(12 * fist), 0, 0}}})
  local dk = S.act("DK"); M.talkHelm(dk, t, "DK", rad(12) * fist)
  S.face(S.act("Prince"), "smug")
  local dh = headOf(dk)
  local c = dh - F * 9.5 + RIGHT * 4.2 + V3(0, -1.0, 0)
  return look(c:Lerp(c + F * 0.9, S.ease(k)), dh + V3(0, 0.2, 0)), 46, 0.0018
end, focus = function() return 10.4 end, focusR = 3, far = 0.3}

-- 24 40.40-42.87 "the Dark Knight shouted. 'Kneel!'" over his shoulder, up at the waking giant
L[24] = {t0 = 40.40, t1 = 42.87, light = "golden", need = {"Bear", "DK", "Golem"},
init = function(S) M.preload(acts(S, {"DK", "Prince"}), {"sit"}) end,
update = function(t, k, S)
  S._t = t; local _, g = golem(S, t); bearIdle(S, t, {neck = 6})
  local pt = sm(41.35, 41.6, t)
  riders(S, t, {dk = {waist = {rad(4), 0, 0}, rs = {rad(150 * pt), 0, rad(-6)}, re = {rad(6 * pt), 0, 0}}})
  local dk = S.act("DK"); M.talkHelm(dk, t, "DK", rad(16))
  S.face(S.act("Prince"), "smug")
  local dh = headOf(dk); local gh = gHead(g)
  local c = dh + F * 2.7 + RIGHT * 1.7 + V3(0, -0.4, 0)
  local push = S.ease(sm(0.45, 1, k))
  return look(c:Lerp(c - F * 1.2, push), gh:Lerp(gh + V3(0, -2, 0), 0.5)), 56 - 10 * push, 0.0018 + 0.003 * sm(0.45, 0.52, k) * (1 - sm(0.52, 0.7, k))
end, focus = function(t, S) return 26 end, focusR = 10, far = 0.2}

-- 25 42.87-44.25 "The golem stepped down," wide: he leans off the gate and drops toward the sand
L[25] = {t0 = 42.87, t1 = 44.25, light = "golden", need = {"Golem", "Bear"},
init = function(S) M.preload(acts(S, {"DK", "Prince", "Hero"}), {"sit", "idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); bearIdle(S, t, {neck = 12, jaw = 10})
  M.idle(S.act("Hero"), t, 0.2)
  local back = sm(43.3, 43.9, t)
  riders(S, t, {dk = {waist = {rad(22) * back, 0, 0}, neck = {rad(20) * back, 0, 0}}, pr = {waist = {rad(26) * back, 0, 0}, neck = {rad(18) * back, 0, 0}}})
  S.face(S.act("Prince"), t > 43.4 and "shock" or "smug")
  M.crowd(S, t, k > 1.01 and nil or "gasp", sm(0.3, 0.6, k))
  return look(V3(7969, 8, 30):Lerp(V3(7967, 7.6, 28.5), S.ease(k)), V3(7921, 13, 0)), 56, 0.002
end, focus = function() return 50 end, focusR = 22, far = 0.1}

-- 26 44.25-45.91 "and the Arena shook like a drum." he lands; the sand jumps, the camera shakes, the crowd jolts
L[26] = {t0 = 44.25, t1 = 45.91, light = "golden", need = {"Golem", "Bear", "LandDust"},
init = function(S) M.preload(acts(S, {"DK", "Prince"}), {"sit"}) end,
update = function(t, k, S)
  S._t = t; local imp = golem(S, t)
  if t > 44.45 then once(S, "land", function() S.emit("LandDust", 60); S.emit("LandDust2", 30) end) end
  local jolt = sm(44.45, 44.5, t) * (1 - sm(44.6, 45.2, t))
  local b = S.act("Bear"); if b then M.quadIdle(S, b, t, {neck = 14 + 10 * jolt, jaw = 14}); b:PivotTo(CF(H.B1.X, 0.35 * jolt * math.abs(sin(t * 40)), H.B1.Z) * CFrame.Angles(0, H.YAW + math.pi, 0)) end
  riders(S, t, {dk = {waist = {rad(22 + 8 * jolt), 0, 0}, neck = {rad(18), 0, 0}}, pr = {waist = {rad(28 + 10 * jolt), 0, 0}, neck = {rad(16), 0, 0}}})
  S.face(S.act("Prince"), "shock")
  if k > 1.01 then M.crowd(S, t, nil) else M.crowd(S, t, "jolt", jolt + 0.4 * sm(0.1, 0.3, k)) end
  return look(V3(7942, 1.4, 17.5), V3(7926, 9, 0) + V3(0, 3 * sm(0.3, 1, k), 0)), 60, 0.0018 + 0.03 * imp
end, focus = function() return 20 end, focusR = 10, far = 0.15}

-- 27 45.91-47.50 "The Dark Knight cheered." he pumps both fists; the giant stands right behind them
L[27] = {t0 = 45.91, t1 = 47.50, light = "golden", need = {"Golem", "Bear", "DK"},
init = function(S) M.preload(acts(S, {"DK", "Prince"}), {"sit"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); bearIdle(S, t, {neck = 8})
  local up = sm(45.95, 46.25, t); local pump = sin(t * 13) * up
  riders(S, t, {dk = {waist = {rad(10) * up, 0, 0}, ls = {rad(160 + 10 * pump), 0, rad(-14)}, rs = {rad(160 - 10 * pump), 0, rad(14)}, le = {rad(30 + 20 * pump), 0, 0}, re = {rad(30 - 20 * pump), 0, 0}, neck = {rad(14), 0, 0}},
    pr = {waist = {rad(6) * up, 0, 0}, rs = {rad(150 + 12 * pump) * up, 0, rad(10)}, re = {rad(30) * up, 0, 0}}})
  local pr = S.act("Prince"); S.face(pr, "laugh")
  M.crowd(S, t, k > 1.01 and nil or "gasp", 0.6)
  local c = H.B1 + RIGHT * 14 + F * 3 + V3(0, 6, 0)
  return look(c:Lerp(c + RIGHT * -1.5, S.ease(k)), H.B1 - F * 4 + V3(0, 7, 0)), 64, 0.0018
end, focus = function() return 15 end, focusR = 8, far = 0.15}

-- 28 47.50-49.18 "The golem stepped right over him." SHARE: low behind the riders as the giant strides over them
L[28] = {t0 = 47.50, t1 = 49.18, light = "golden", need = {"Golem", "Bear", "DK", "Prince"},
init = function(S) M.preload(acts(S, {"DK", "Prince", "Hero"}), {"sit", "idle"}) end,
update = function(t, k, S)
  S._t = t; local imp = golem(S, t)
  local s = H.walkS(t)
  local near = clamp(1 - math.abs(s - 14) / 7, 0, 1)
  local b = S.act("Bear"); if b then M.quadIdle(S, b, t, {neck = 16 * near, jaw = 18 * near}) end
  local duck = sm(48.0, 48.45, t) * (1 - sm(48.95, 49.3, t))
  riders(S, t, {dk = {waist = {rad(40) * duck + rad(8), 0, 0}, neck = {rad(40) * duck, 0, 0}, ls = {rad(60) * duck, 0, rad(30) * duck}, rs = {rad(60) * duck, 0, rad(-30) * duck}},
    pr = {waist = {rad(46) * duck + rad(6), 0, 0}, neck = {rad(36) * duck, 0, 0}}})
  S.face(S.act("Prince"), "shock")
  M.idle(S.act("Hero"), t, 0.2)
  if s > 12 then once(S, "stepdust", function() S.emit("StepDust", 40) end) end
  local c = H.B1 + F * 13 + RIGHT * 4.5 + V3(0, 1.1, 0)
  return look(c, H.B1 - F * 2 + V3(0, 9, 0)), 72, 0.002 + 0.02 * imp
end, focus = function() return 14 end, focusR = 8, far = 0.15}

-- 29 49.18-50.93 "The golem crossed the sand to the one kid" over the kid's shoulder as the giant comes on
L[29] = {t0 = 49.18, t1 = 50.93, light = "golden", need = {"Golem", "Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; local imp, g = golem(S, t)
  local h = S.act("Hero"); M.idle(h, t, 0.2); M.lookAt(h, gHead(g), 0.7)
  local c = H.HP + F * 2.6 + RIGHT * 1.0 + V3(0, 4.3, 0)
  return look(c, gHead(g) + V3(0, -7, 0)), 60, 0.0018 + 0.012 * imp
end, focus = function(t, S) return 12 end, focusR = 8, far = 0.15}

-- 30 50.93-52.55 "still standing in line." the giant's view: one small kid on the chalk line, looking up
L[30] = {t0 = 50.93, t1 = 52.55, light = "golden", need = {"Golem", "Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; local imp, g = golem(S, t)
  local h = S.act("Hero"); S.hface(h, "shocked"); M.idle(h, t, 0.2); M.over(h, {neck = {rad(32), 0, 0}})
  local gh = gHead(g)
  local c = gh - F * 6 + RIGHT * 10.5 + V3(0, 5, 0)
  return look(c, headOf(h)), 40, 0.0015 + 0.008 * imp
end, focus = function(t, S) return (headOf(S.act("Hero")) - (gHead(S.act("Golem")) - F * 6 + RIGHT * 10.5 + V3(0, 5, 0))).Magnitude end, focusR = 3, far = 0.3}

-- 31 52.55-54.82 "And the golem knelt to me." SHARE: side-on, the giant sinks to one knee before the kid
L[31] = {t0 = 52.55, t1 = 54.82, light = "golden", need = {"Golem", "Hero", "KneelDust"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; local imp, g = golem(S, t)
  if t > H.T.kneel1 - 0.38 then once(S, "kneel", function() S.emit("KneelDust", 50) end) end
  local h = S.act("Hero"); S.hface(h, "shocked"); M.idle(h, t, 0.2); M.lookAt(h, gHead(g), 0.8)
  M.crowd(S, t, k > 1.01 and nil or "gasp", sm(0.4, 0.7, k))
  local mid = (H.KR + H.HP) / 2
  local c = mid - RIGHT * 33 + F * 3 + V3(0, 5, 0)
  return look(c:Lerp(c + RIGHT * 3.5, S.ease(k)), mid + V3(0, 10, 0)), 50, 0.0015 + 0.02 * imp
end, focus = function() return 33 end, focusR = 14, far = 0.1}

-- 32 54.82-57.13 "The Dark Knight thought the legend meant the champion." stunned on his bear, fist sinking
L[32] = {t0 = 54.82, t1 = 57.13, light = "golden", need = {"Bear", "DK", "Prince", "Golem"},
init = function(S) M.preload(acts(S, {"DK", "Prince"}), {"sit"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); bearIdle(S, t, {neck = -4})
  local drop = sm(55.0, 56.6, t)
  riders(S, t, {dk = {waist = {rad(-4), 0, 0}, rs = {rad(150 - 120 * drop), 0, rad(-8)}, re = {rad(10 + 30 * drop), 0, 0}, neck = {rad(-4 - 10 * drop), 0, 0}},
    pr = {waist = {rad(2), 0, 0}}})
  local pr = S.act("Prince"); S.face(pr, "shock"); M.lookAt(pr, H.HP + V3(0, 4, 0), 0.6)
  local dh = headOf(S.act("DK"))
  local c = dh - F * 5.6 + RIGHT * -1.4 + V3(0, -0.8, 0)
  return look(c:Lerp(c + F * 0.9, S.ease(k)), dh + V3(0, -0.4, 0)), 44, 0.0015
end, focus = function() return 5.4 end, focusR = 2.4, far = 0.35}

-- 33 57.13-58.97 "It meant the kid who wouldn't go home." over the kid's shoulder, up into the bowed stone face
L[33] = {t0 = 57.13, t1 = 58.97, light = "golden", need = {"Golem", "Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; local _, g = golem(S, t)
  local h = S.act("Hero"); S.hface(h, "determined"); M.idle(h, t, 0.2); M.lookAt(h, gHead(g), 0.9)
  local gh = gHead(g)
  local c = H.HP + F * 3.6 + RIGHT * 1.3 + V3(0, 3.0, 0)
  return look(c:Lerp(c - F * 0.7 + V3(0, 0.2, 0), S.ease(k)), gh + V3(0, -3.5, 0)), 62, 0.0015
end, focus = function(t, S) return 10 end, focusR = 5, far = 0.2}

-- 34 58.97-61.81 "'Knock that stable boy down!' the Prince screamed." standing on the bear's back, pointing
L[34] = {t0 = 58.97, t1 = 61.81, light = "golden", need = {"Bear", "DK", "Prince"},
init = function(S) M.preload(acts(S, {"DK", "Prince"}), {"sit", "idle"}) end,
update = function(t, k, S)
  S._t = t; golem(S, t); bearIdle(S, t, {neck = 6, jaw = 20 * sm(60.0, 60.3, t)})
  riders(S, t, {dk = {waist = {rad(-2), 0, 0}, neck = {rad(-10), rad(20), 0}}})
  local p = S.act("Prince")
  M.idle(p, t * 1.6, 0.9)
  local pt = sm(59.0, 59.3, t)
  local shake = sin(t * 26) * pt
  M.over(p, {rs = {rad(92 + 4 * shake) * pt, 0, rad(-6)}, re = {rad(4), 0, 0}, ls = {rad(20), 0, rad(-25) * pt}, le = {rad(60) * pt, 0, 0}, waist = {rad(-10) * pt, 0, 0}})
  S.face(p, "angry"); M.talk(p, t, "Prince", 1.15)
  local ph = headOf(p)
  local c = ph + RIGHT * 7 - F * 3.4 + V3(0, -2.4, 0)
  return look(c:Lerp(c + F * 0.7, S.ease(k)), ph + V3(0, -0.3, 0)), 46, 0.0018 + 0.0015 * pt
end, focus = function() return 8 end, focusR = 3.5, far = 0.3}
return L
