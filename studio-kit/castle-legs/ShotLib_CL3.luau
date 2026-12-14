-- ReplicatedStorage.ShotLib_CL3 (Claude, 12-14): "I DREW LEGS ON THE CASTLE" shots 1107, 1131-1160: the shake, the foot rub, the ride and
-- the walk, the buckets and the wet leg, "My turn.", the redraw, the town standing up, the slide into the hay, the town walking away.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("CLShot"):Clone())
local K, CA, X = H.K, H.CA, H.X
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, clamp, pi, abs = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs
local sm, lerp, look = H.sm, H.lerp, H.look
local O = H.O
local SQ = K.O.sq
local P = H.P
local T = K.T
local act, pose, mix, add, knob = H.act, H.pose, H.mix, H.add, H.knob
local mk = function(n, light, fn, o) return H.mk(L, n, light, fn, o) end
local UP = V3(0, 1, 0)
local HOME = H.HOME
local function att(m, n) local a = m and m:FindFirstChild(n, true); return a and a.WorldPosition end
local function attCF(m, n) local a = m and m:FindFirstChild(n, true); return a and a.WorldCFrame end
local WCm = H.wc
local function wcfx(m, walkFn, t, o) local wc = WCm(); if wc and m then pcall(wc.fx, m, walkFn, t, o) end end

-- ===== the town's buildings on ChalkLegs =====
local CLg
local function legs() if CLg then return CLg end; local m = RS:FindFirstChild("ChalkLegs"); if m then local ok, r = pcall(require, m); if ok then CLg = r end end; return CLg end
local function town() return K.root():FindFirstChild("Town") end
local function bld(name) local t = town(); return t and t:FindFirstChild(name) end
-- home of a building = the CFrame of its leg rig's Root (the ground under it) when at home; stored in Edit as attribute HomeRoot.
-- (The M2 ChalkLegs.attach puts the Root standH below the building, so every building was lifted once in Edit to sit its Root on the ground.)
local function home(b) local h = b:GetAttribute("HomeRoot"); return h or b:GetPivot() end
local function rootOf(b) local h = b:FindFirstChild("ChalkLegs"); return h and h:FindFirstChild("Root") end
-- move a building so its rig Root sits at `at` (keeps the body's pose relative to the Root)
local function moveRoot(b, at)
  local r = rootOf(b); if not r then return end
  if (r.CFrame.Position - at.Position).Magnitude > 0.01 or not r.CFrame:FuzzyEq(at, 1e-3) then b:PivotTo(at * r.CFrame:Inverse() * b:GetPivot()) end
end
-- pose a building's legs; o.at = CFrame for its Root (default home)
local function house(name, p, o)
  local b = typeof(name) == "Instance" and name or bld(name); if not b then return end
  local cl = legs(); if not cl then return end
  moveRoot(b, (o and o.at) or home(b))
  local rig = cl.get(b); if rig then pcall(function() rig:pose(p) end) end
  return b, rig
end
L.house = house
-- every building at rest (no legs) at home, except `keep`
local function townRest(keep)
  local t = town(); if not t then return end
  for _, b in ipairs(t:GetChildren()) do if b:IsA("Model") and not (keep and keep[b.Name]) then house(b, {draw = 0, stand = 0, walk = 0, t = 0}) end end
end
L.townRest = townRest
local function allBuildings()
  local out = {}; local t = town(); if not t then return out end
  for _, b in ipairs(t:GetChildren()) do if b:IsA("Model") then out[#out + 1] = b end end
  table.sort(out, function(a, b) return a.Name < b.Name end)
  return out
end

-- the castle on the walk down main street: walking south from in front of the plateau (root moves with the gait; walk = distance)
local WALK0 = CF(O + V3(0, 0, -75)) * ANG(0, pi, 0)          -- faces south (+Z)
local function walkD(t) return math.max(0, (t - T.walk) * 14) end
L.WALK0 = WALK0

-- ===== 1107: "The ground shook," -- the square jumps, then everything stops dead =====
mk(1107, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Guard1", "Guard2", "Kid3"})
  local shake = (tt < T.beat0) and (1 - sm(T.beat0 - 0.15, T.beat0, tt)) or 0
  H.castlePose(HOME, {draw = 0.55 + 0.1 * shake, stand = 0, walk = 0, sit = 0, t = tt, eyes = 0, dust = 0.3})
  townRest()
  H.crowd("Square", tt, (tt < T.beat0) and "gasp" or "hush", {lookAt = K.O.plat + V3(0, 40, 0)})
  for i, nm in ipairs({"Guard1", "Guard2"}) do
    local g = act(S, nm); if g then local p = SQ + V3(-8 + i * 6, 0, 14); H.place(g, p + V3(sin(tt * 40 + i) * 0.15 * shake, 0, 0), K.O.plat); pose(g, P.gasp); H.castFace(g, "surprised", {x = 1}) end
  end
  local k = act(S, "Kid3"); if k then local p = SQ + V3(2, 0, 22); H.place(k, p, K.O.plat); pose(k, add(P.gasp, {neck = {0.6, 0, 0}})); H.castFace(k, "scared", {x = 1}) end
  local cam = SQ + V3(10, 2.0, 48) + V3(sin(tt * 37) * 0.4, sin(tt * 51) * 0.3, 0) * shake
  return look(cam, SQ + V3(-2, 16, -40)), 66, 0.02 * shake
end, {focus = 30})

-- ===== 1131: "It only listens to the kid who drew its legs." -- he rubs the chalk foot, its toes curl; high above, the king fumes =====
mk(1131, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero", "King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 1, t = tt, eyes = 1, wag = 0.8, dust = 1, bridge = 0.5, mood = "puppy"})
  local KL = require(RS:WaitForChild("ShotLib_CL2"):Clone())
  KL.kingAtWindow(S, m, {face = "angry", pose = P.pullCrown})
  local f = att(m, "Foot2") or (K.O.plat + V3(-48, 0, 40))
  local h = act(S, "Hero")
  local hp = f + V3(3.5, 0, 4)
  if h then H.place(h, hp, f); pose(h, add(P.pat, {rs = {0.25 * sin(tt * 6), 0, 0}})); H.heroFace(h, "joy") end
  local cam = hp + V3(5, 1.3, 9)
  local wa = att(m, "KingWindow") or (K.O.plat + V3(0, 140, 35))
  return look(cam, lerp(hp + V3(-2, 3, -2), wa, sm(0.2, 1, lt / dur) * 0.75)), 72
end, {focus = 10, far = 0.05})

-- ===== 1132: "I climbed onto the tallest tower," -- orbit round the tower top, the town tiny below =====
mk(1132, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.6, dust = 1, mood = "happy"})
  local top = attCF(m, "TowerTop") or CF(K.O.plat + V3(0, 230, 0))
  local h = act(S, "Hero")
  local hp = top.Position
  if h then H.place(h, hp, hp + V3(0, 0, 10)); pose(h, P.armsOut); H.heroFace(h, "joy", {look = Vector2.new(0, -0.2)}) end
  local a = lerp(150, 200, lt / dur)
  local cam = H.orbit(hp, 13, 3, a)
  return look(cam, hp + V3(0, 3.5, 0)), 64
end, {focus = 13, far = 0.05})

-- ===== 1133: "and we went for a walk." -- the castle strides down main street over the roofs, townsfolk agape =====
mk(1133, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local d = walkD(tt)
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, sit = 0, walk = d, t = tt, eyes = 1, wag = 0.8, dust = 1, mood = "happy"})
  wcfx(m, walkD, tt, {prints = false, t0 = T.walk})
  townRest()
  H.crowd("Main", tt, "gasp", {lookAt = O + V3(0, 120, 0)})
  local h = act(S, "Hero")
  local top = attCF(m, "TowerTop"); if h and top then H.place(h, top.Position, top.Position + V3(0, 0, 10)); pose(h, P.cheer); H.heroFace(h, "joy") end
  local c = O + V3(0, 0, -75 + d)
  local cam = c + V3(150, 60, 40 + 10 * lt)
  return look(cam, c + V3(0, 90, 10)), 52
end, {focus = 150, far = 0})

-- ===== 1134: "Every step left a footprint" -- the chalk foot slams down into a field =====
mk(1134, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {})
  local d = 230 + (tt - T.step) * 14
  local root = CF(O + V3(0, 0, 0)) * ANG(0, pi, 0)
  local m = H.castlePose(root, {draw = 1, stand = 1, sit = 0, walk = d, t = tt, eyes = 1, wag = 0.6, dust = 1})
  local fn = function(t) return 230 + (t - T.step) * 14 end
  wcfx(m, fn, tt, {t0 = T.step - 1})
  local ff = H.wc() and H.wc().footfalls(m, d - 20, d + 20) or {}
  local fp = (ff[1] and ff[1].cf.Position) or (O + V3(48, 0, 230))
  local cam = fp + V3(14, 2.2, 18)
  return look(cam, fp + V3(0, 6, 0)), 70, 0.006
end, {focus = 20, far = 0.05})

-- ===== 1135: "as big as a pond." -- straight down from high above: footprints filling with water across the fields =====
mk(1135, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {})
  local root = CF(O + V3(0, 0, 0)) * ANG(0, pi, 0)
  local fn = function(t) return 200 + (t - T.walk) * 14 end
  local d = fn(tt)
  local m = H.castlePose(root, {draw = 1, stand = 1, sit = 0, walk = d, t = tt, eyes = 1, wag = 0.6, dust = 1})
  wcfx(m, fn, tt, {t0 = T.walk, fillDur = 1.2, fillDelay = 0.1})
  local c = O + V3(0, 0, d - 40)
  local cam = c + V3(8, 300, 30 + 4 * lt)
  return look(cam, c + V3(0, 0, 25)), 46
end, {focus = 300, far = 0})

-- ===== 1136: "Then the king shouted, 'Guards!'" -- Dutch tilt from below the balcony =====
mk(1136, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, wag = 0.3, dust = 1, mood = "worried"})
  local KL = require(RS:WaitForChild("ShotLib_CL2"):Clone())
  KL.kingAtWindow(S, m, {face = "angry", pose = P.point, talk = true})
  local wa = att(m, "KingWindow") or (O + V3(0, 180, 0))
  local out = m and m:GetPivot().LookVector or V3(0, 0, 1)
  local right = out:Cross(UP)
  local cam = wa + out * 16 + right * 4 - UP * 6
  return look(cam, wa + UP * 4) * ANG(0, 0, rad(12)), 34
end, {focus = 16})

-- ===== 1137: "Wash those legs off!" -- six guards charge with buckets at the lens =====
mk(1137, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Guard1", "Guard2", "Guard3", "Guard4", "Guard5", "Guard6"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1})
  townRest()
  local base = O + V3(0, 0, 150)
  for i = 1, 6 do
    local g = act(S, "Guard" .. i)
    if g then
      local dist = 3.2 * (tt - T.guards + 2) * 6
      local p = base + V3(-7.5 + ((i - 1) % 3) * 7.5, 0, -(dist % 1000) + ((i > 3) and 6 or 0) - 10)
      H.place(g, p, p + V3(0, 0, -10))
      H.runAt(g, dist + i * 1.3, "run", {rs = {0.1, 0, 0.25}})
      H.castFace(g, "angry", {x = 1})
    end
  end
  local cam = base + V3(0, 2.5, -40 - lt * 8)
  return look(cam, base + V3(0, 3, 0) + V3(0, 0, -lt * 8)), 60
end, {focus = 25})

-- ===== the wet leg (1138-1139, 1145-1146): leg 3 (back-left) is hit =====
local WETLEG = 3
-- 12-14 v2: cameras round the wet leg sit UNDER the castle (toward its root: open paving), never inside a house or a wall
local function openCam(f, dist, h, side) local cm = H.castle(); local cc = cm and cm:GetPivot().Position or K.O.sq; local d = ((cc - f) * V3(1, 0, 1)).Unit; local r = d:Cross(V3(0, 1, 0)); return f + d * dist + r * side + V3(0, h, 0), d, r end
-- 1138: "The first bucket hit," -- SLOW MOTION: a water slug smacks into the leg, spray explodes
H.SLOWMO[1138] = {k = 0.4, at = 60.0}
mk(1138, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Guard1", "Guard2"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = {0, 0, 0.15 * sm(T.hit, T.hit + 0.6, tt), 0}, mood = "surprised"})
  local f = att(m, "Foot" .. WETLEG) or (O + V3(48, 0, 30))
  local g = act(S, "Guard1")
  local gp = f + V3(-14, 0, 6)
  if g then H.place(g, gp, f); pose(g, mix(P.throwBack, P.throwFwd, sm(59.5, 59.9, tt))); H.castFace(g, "angry", {x = 1}) end
  local w = H.ensure("Water1", function(fo) return X.water(fo, "Slug") end)
  local sp = H.ensure("Splash1", function(fo) return X.splashEmitter(fo, "Splash") end)
  local hitP = f + V3(-1.5, 9, 0)
  local from = gp + V3(1, 4, -1)
  local u = clamp((tt - 59.75) / 0.5, 0, 1.1)
  X.setWater(w, from, hitP, u, 2.0, 3)
  if u >= 1 and not S._hit then S._hit = true; sp.Position = hitP; X.emit(sp, 120) end
  local cam = openCam(f, 22, 4, -6)
  return look(cam, f + V3(-4, 8, 0)), 58
end, {focus = 22})
-- 1139: "and one leg began to drip like wet paint." -- crane up the dripping leg to the leaning castle
mk(1139, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Guard1", "Guard2", "Guard3"})
  local wet = 0.2 + 0.8 * sm(T.drip - 0.8, T.drip + 1.0, tt)
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = {0, 0, wet, 0}, mood = "worried", wobble = 0.3 * wet})
  local f = att(m, "Foot" .. WETLEG) or (O + V3(48, 0, 30))
  local pd = H.ensure("Puddle", function(fo) return X.puddle(fo, "Puddle", CF(f + V3(0, 0.1, 0)), 9) end)
  X.setPuddle(pd, wet)
  for i = 1, 3 do local g = act(S, "Guard" .. i); if g then local p = f + V3(-10 - i * 3, 0, 8 - i * 4); H.place(g, p, f); pose(g, P.smug); H.castFace(g, "proud") end end
  local u = sm(0, 1, lt / dur)
  local cam = openCam(f, 36, lerp(3, 60, u), -14)
  return look(cam, f + V3(0, lerp(4, 110, u), 0)), 56
end, {focus = 35})

-- ===== 1140-1142: on the tallest tower =====
local function towerHero(S, m, spec, face, o)
  local h = act(S, "Hero"); local top = attCF(m, "TowerTop"); if not (h and top) then return nil, top end
  local hp = top.Position
  H.place(h, hp, hp + (o and o.facing or V3(0, 0, 10)))
  pose(h, spec); H.heroFace(h, face, o)
  return hp, top
end
mk(1140, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero", "King"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = {0, 0, 1, 0}, wobble = 1, mood = "worried"})
  local hp = towerHero(S, m, P.cling, "scared") or (O + V3(0, 230, 0))
  local cam = hp + V3(9, 4, 9)
  return look(cam, hp + V3(0, 2, 0)) * ANG(0, 0, rad(18 * sin(tt * 3))), 66
end, {focus = 12, far = 0.05})
mk(1141, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = {0, 0, 1, 0}, wobble = 0.6, mood = "worried"})
  local hp = towerHero(S, m, P.cling, "scared", {look = Vector2.new(0, -0.8)}) or (O + V3(0, 230, 0))
  local u = sm(0, 1, lt / dur)
  local d = lerp(10, 5, u)
  local V = H.dollyV(4.2, d, 0.32)
  local face = hp + V3(0, 4.3, 0)
  return look(face + V3(-0.6, 1.8, d), face + V3(0, -0.5, 0)), clamp(V, 30, 95)
end, {focus = 7, far = 0.3})
mk(1142, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = {0, 0, 1, 0}, wobble = 0.3, mood = "worried"})
  local hp = towerHero(S, m, P.pocketsOutCL, "scared", {look = Vector2.new(0, -0.6)}) or (O + V3(0, 230, 0))
  local pf = H.ensure("Pocket", function(fo) local a = X.puffEmitter(fo, "Puff", nil, 0.5); return a end)
  pf.Position = hp + V3(0.8, 2.6, -0.6)
  if not S._puff and lt > 0.5 then S._puff = true; X.emit(pf, 25) end
  local cam = hp + V3(2, 18 - 2 * lt, 6)
  return look(cam, hp + V3(0, 2, 0)), 56
end, {focus = 18, far = 0.05})

-- ===== 1143-1146: the sister =====
local SIS = O + V3(-6, 0, 38)
mk(1143, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Sister"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = {0, 0, 1, 0}, wobble = 0.2, mood = "worried"})
  local s = act(S, "Sister")
  local u = sm(T.pick - 0.3, T.pick + 0.9, tt)
  if s then H.place(s, SIS, SIS + V3(6, 0, -8)); pose(s, mix(P.pickUp, add(P.swordUp, {rs = {-1.0, 0, 0}}), u)); H.castFace(s, (u > 0.6) and "angry" or "neutral", {x = 1}) end
  local ch = H.ensure("SisChalk", function(fo) return CA.chalk(fo, CF(), 1.0, false, 0.21) end)
  local hand = s and (s:FindFirstChild("RightHandSkin") or s:FindFirstChild("RightHand"))
  if hand then
    if u < 0.35 then ch.CFrame = CF(SIS + V3(1.2, 0.12, -1.2)) * ANG(0, 0.5, 0) else ch.CFrame = hand.CFrame * CF(0, -0.45, -0.05) * ANG(0, 0, rad(90)) end
  end
  local cam = SIS + V3(3, 0.8, 5.5)
  return look(cam, SIS + V3(0, lerp(1.2, 3.4, u), 0)), 58
end, {focus = 6, far = 0.1})
-- 1144: "She said, 'My turn.'" -- alone in frame, chalk up like a sword, braids in the wind; lip sync
mk(1144, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Sister"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = {0, 0, 1, 0}, wobble = 0.2, mood = "worried"})
  local s = act(S, "Sister")
  if s then H.place(s, SIS, SIS + V3(-3, 0, 10)); pose(s, P.swordUp); H.talk(s, "Sister", "angry", {expr2 = "shout", gain = 1.2}) end
  local push = 0.06 * lt / dur
  local cam = SIS + V3(-1.6, 1.0, 6.2) * (1 - push)
  return look(cam, SIS + V3(0, 3.0, 0)), 52
end, {focus = 6, far = 0.25})
-- 1145: "She drew the wet leg back on," -- she sweeps a huge chalk line up the dripping leg
mk(1145, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Sister", "Guard1", "Guard2"})
  local rd = sm(T.redraw - 0.1, T.redraw + 1.8, tt)
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = {0, 0, 1, 0}, redraw = {0, 0, rd, 0}, wobble = 0.2 * (1 - rd), mood = "surprised"})
  local f = att(m, "Foot" .. WETLEG) or (O + V3(48, 0, 30))
  local s = act(S, "Sister")
  local _, dC, rC = openCam(f, 0, 0, 0)
  local sp = f + dC * 3.2 + rC * -2.0
  if s then H.place(s, sp, f); pose(s, mix(P.drawLow, P.sweepUp, sm(0, 0.5, lt / dur))); H.castFace(s, "angry", {x = 1}) end
  for i = 1, 2 do local g = act(S, "Guard" .. i); if g then local p = f + dC * (10 + i * 2) + rC * (-12 - i * 4); H.place(g, p, f); pose(g, P.gasp); H.castFace(g, "surprised", {x = 1}) end end
  local cam = openCam(f, 19, 4, -7 + 2 * lt)
  return look(cam, f + V3(0, 10 + 20 * rd, 0)), 64
end, {focus = 20})
mk(1146, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = {0, 0, 1, 0}, redraw = {0, 0, 1, 0}, mood = "happy", wag = 1})
  local hp = towerHero(S, m, P.cheer, "joy")
  local f = att(m, "Foot" .. WETLEG) or (O + V3(48, 0, 30))
  local cam = openCam(f, 8, 1.5, -4)
  return look(cam, f + V3(0, 60, -4)), 80
end, {focus = 40, far = 0})

-- 12-14 v2: the castle's place during the ripple (1147-1155): standing on main street by the square, the redrawn leg thick
local function castleTown(tt)
  return H.castlePose(CF(O + V3(0, 0, -30)) * ANG(0, pi, 0), {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, redraw = {0, 0, 1, 0}, wet = {0, 0, 1, 0}, mood = "happy", wag = 1, look = false, bridge = 0, tip = 0, wobble = 0})
end
L.castleTown = castleTown
-- ===== 1147-1151: the ripple =====
mk(1147, "cl_noon", function(lt, dur, S, tt)
  castleTown(tt)
  H.park(S, {"Sister"})
  townRest()
  local b = house("OurHouse", {draw = sm(0, dur, lt) * 0.9, stand = 0, walk = 0, t = tt})
  local hc = home(bld("OurHouse"))
  local s = act(S, "Sister")
  local front = hc * CF(-5, 0, 9)
  if s then H.place(s, front.Position, (hc * CF(-5, 0, 6)).Position); pose(s, add(P.drawLow, {rs = {0.3 * sin(tt * 10), 0, 0}})); H.castFace(s, "angry") end
  local cam = (hc * CF(10, 26, 26)).Position
  return look(cam, (hc * CF(-3, 0, 8)).Position), 52
end, {focus = 30})
mk(1148, "cl_noon", function(lt, dur, S, tt)
  castleTown(tt)
  H.park(S, {"Sister"})
  townRest({OurHouse = true})
  local st = sm(T.house - 0.4, T.house + 0.9, tt)
  house("OurHouse", {draw = 1, stand = st, walk = 0, t = tt})
  local hc = home(bld("OurHouse"))
  local s = act(S, "Sister")
  if s then local p = (hc * CF(-4, 0, 16)).Position; H.place(s, p, (hc * CF(0, 0, 0)).Position); pose(s, P.cheer); H.castFace(s, "laugh", {x = 1}) end
  local cam = (hc * CF(8, 1.5, 30)).Position
  return look(cam, (hc * CF(0, 14, 0)).Position), 70
end, {focus = 28})
local function riseShot(n, name, cue, camFn, V)
  mk(n, "cl_noon", function(lt, dur, S, tt)
    H.park(S, {})
    local keep = {OurHouse = true}; keep[name] = true
    townRest(keep)
    house("OurHouse", {draw = 1, stand = 1, walk = 0, t = tt})
    house(name, {draw = 1, stand = sm(cue - 0.4, cue + 0.8, tt), walk = 0, t = tt})
    local hc = home(bld(name))
    local c, a = camFn(hc, lt, dur)
    return look(c, a), V
  end, {focus = 40, far = 0})
end
riseShot(1149, "Bakery", T.bakery, function(hc, lt, dur) return (hc * CF(-26 + 6 * lt, 4, 34)).Position, (hc * CF(0, 14, 0)).Position end, 62)
riseShot(1150, "Windmill", T.windmill, function(hc, lt, dur) return (hc * CF(10, 2, 120)).Position, (hc * CF(0, 30, 0)).Position end, 46)
riseShot(1151, "BellTower", T.bell, function(hc, lt, dur) return (hc * CF(2, 1, 16)).Position, (hc * CF(0, 70, -2)).Position end, 84)

-- ===== 1152-1153: every kid has chalk =====
mk(1152, "cl_noon", function(lt, dur, S, tt)
  castleTown(tt)
  H.park(S, {"Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Kid7", "Kid8"})
  townRest({OurHouse = true, Bakery = true, Windmill = true, BellTower = true})
  for _, nm in ipairs({"OurHouse", "Bakery", "Windmill", "BellTower"}) do house(nm, {draw = 1, stand = 1, walk = 0, t = tt}) end
  local base = O + V3(0, 0, 60)
  for i = 1, 8 do
    local k = act(S, "Kid" .. i)
    if k then
      local dist = (tt - 81) * 16 + i * 2.1
      local p = base + V3(-7 + ((i - 1) % 4) * 4.6, 0, dist - ((i > 4) and 5 or 0))
      H.place(k, p, p + V3(0, 0, 10))
      H.runAt(k, dist, "run", {rs = {2.3, 0, 0.3}, re = {0.3, 0, 0}})
      H.castFace(k, "laugh", {x = 1})
    end
  end
  local c = base + V3(0, 0, (tt - 81) * 16)
  return look(c + V3(14, 2.5, 22), c + V3(0, 3, 4)), 62
end, {focus = 20})
mk(1153, "cl_noon", function(lt, dur, S, tt)
  castleTown(tt)
  H.park(S, {"Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Kid7", "Kid8"})
  local bs = allBuildings()
  for i, b in ipairs(bs) do
    local nm = b.Name
    if nm == "OurHouse" or nm == "Bakery" or nm == "Windmill" or nm == "BellTower" then house(b, {draw = 1, stand = 1, walk = 0, t = tt})
    else house(b, {draw = sm(84.2 + (i % 5) * 0.15, 85.9, tt), stand = 0, walk = 0, t = tt}) end
  end
  for i = 1, 8 do
    local b = bs[(i * 3) % #bs + 1]; local k = act(S, "Kid" .. i)
    if b and k then local hc = home(b); local p = (hc * CF(-2, 0, (b:GetAttribute("D") or 12) / 2 + 2.5)).Position; H.place(k, p, (hc * CF(-2, 0, 0)).Position); pose(k, P.drawLow) end
  end
  local cam = O + V3(34, 105, 175)
  return look(cam, O + V3(6, 0, 78)), 56
end, {focus = 260, far = 0})

-- ===== 1154: THE WHOLE TOWN STOOD UP (longest hold) -- every roof lifts on white legs behind the castle =====
H.SLOWMO[1154] = {k = 0.7, at = 86.6}
mk(1154, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Sister", "Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Kid7", "Guard1", "Guard2", "Hero"})
  local bs = allBuildings()
  for i, b in ipairs(bs) do
    local nm = b.Name
    local special = (nm == "OurHouse" or nm == "Bakery" or nm == "Windmill" or nm == "BellTower")
    local cue = 86.4 + ((i * 7) % 11) * 0.09
    house(b, {draw = 1, stand = special and 1 or sm(cue, cue + 0.9, tt), walk = 0, t = tt + i})
  end
  local m = H.castlePose(CF(O + V3(knob(1, 0), 0, knob(2, -30))) * ANG(0, pi, 0), {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, redraw = {0, 0, 1, 0}, wet = {0, 0, 1, 0}, mood = "happy", wag = 1})
  local top = attCF(m, "TowerTop"); local h = act(S, "Hero"); if h and top then H.place(h, top.Position, top.Position + V3(0, 0, 10)); pose(h, P.cheer); H.heroFace(h, "joy") end
  H.crowd("Main", tt, "cheer", {lookAt = O + V3(0, 30, 120)})
  local base = O + V3(10, 0, 232)
  -- 12-14 v2: eight kids with their chalk held high in a ragged row, townsfolk cheering among them
  local kids = {"Kid4", "Sister", "Kid1", "Kid6", "Kid2", "Kid3", "Kid7", "Kid5"}
  for i, nm in ipairs(kids) do
    local k = act(S, nm)
    if k then
      local p = base + V3(-13.5 + i * 3.1, 0, 2 + ((i * 5) % 3) * 1.6)
      H.place(k, p, p + V3((i - 4.5) * -0.6, 0, -10))
      local bob = 0.12 * sin(tt * 7 + i * 1.7)
      pose(k, (i % 3 == 0) and add(P.cheer, {rs = {bob, 0, 0}}) or add(P.chalkUp, {rs = {bob, 0, 0.1 * (i % 2)}, ls = {1.2 + bob, 0, -0.5}, neck = {0.35, 0, 0}}))
      H.castFace(k, "laugh", {x = 1})
    end
  end
  local OF = K.root():FindFirstChild("Crowd_Ours")
  if OF then
    for i, mm in ipairs(OF:GetChildren()) do
      if mm:IsA("Model") then
        local p = base + V3(-22 + ((i * 7) % 11) * 4.6, 0, -5 - (i % 4) * 4.5)
        CA.place(mm, p, O + V3(0, 30, 40))
        if H.LF and H.running() then H.LF.person(mm, i, tt, "cheer", {lookAt = O + V3(0, 60, 40), start = 86.5}); H.castFace(mm, "laugh") else CA.pose(mm, P.cheer) end
      end
    end
  end
  for i = 1, 2 do
    local g = act(S, "Guard" .. i)
    if g then
      local p = base + V3(i == 1 and -14 or 12, 0, 0)
      H.place(g, p, p + V3(0, 0, -10))
      local drop = sm(T.dropped, T.dropped + 0.3, tt)
      pose(g, mix(P.carry, P.gasp, drop)); H.castFace(g, "surprised", {x = drop})
      local bk = g:FindFirstChild("Bucket"); if bk and drop > 0.3 then for _, pp in ipairs(bk:GetDescendants()) do if pp:IsA("WeldConstraint") then pp:Destroy() end end; for _, pp in ipairs(bk:GetDescendants()) do if pp:IsA("BasePart") then pp.Anchored = true end end; bk:PivotTo(CF(p + V3(1, 0.1 + 1.5 * (1 - drop), -1)) * ANG(0, 0, rad(80 * drop))) end
    end
  end
  local u = sm(0, 1, lt / dur)
  local cam = base + V3(lerp(-4, -2, u), lerp(knob(3, 3), knob(4, 8), u), knob(5, 22))
  return look(cam, O + V3(0, lerp(knob(6, 30), knob(7, 46), u), knob(8, 40))), knob(9, 66)
end, {focus = 200, far = 0, focusR = 600})

-- ===== 1155: "and ran." -- guards run flat out; a walking house steps over them =====
mk(1155, "cl_noon", function(lt, dur, S, tt)
  castleTown(tt)
  H.park(S, {"Guard1", "Guard2", "Guard3", "Guard4"})
  local b = bld("House12") or allBuildings()[1]
  local hc = home(b)
  for _, x in ipairs(allBuildings()) do if x ~= b then house(x, {draw = 1, stand = 1, walk = 0, t = tt}) end end
  local at = CF(O + V3(0, 0, 120)) * ANG(0, 0, 0)
  house(b, {draw = 1, stand = 1, walk = (tt - 89) * 10, t = tt}, {at = at})
  for i = 1, 4 do
    local g = act(S, "Guard" .. i)
    if g then local dist = (tt - 89) * 22 + i * 3; local p = O + V3(-6 + i * 3, 0, 140 - dist); H.place(g, p, p + V3(0, 0, -10)); H.runAt(g, dist, "run", {rs = {1.6, 0, 0.6}, ls = {1.6, 0, -0.6}}); H.castFace(g, "scared", {x = 1}) end
  end
  local cam = O + V3(16, 60, 150)
  return look(cam, O + V3(0, 0, 118)), 58
end, {focus = 60, far = 0})

-- ===== 1156-1157: the drawbridge tongue and the slide into the hay (the castle back home on its plateau) =====
local HAY = K.O.plat + V3(4, 0, 50)
mk(1156, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, redraw = {0, 0, 1, 0}, wet = {0, 0, 1, 0}, bridge = sm(T.bridge - 0.6, T.bridge + 1.2, tt), tip = sm(T.bridge, T.bridge + 1.5, tt), mood = "proud"})
  local KL = require(RS:WaitForChild("ShotLib_CL2"):Clone())
  KL.kingAtWindow(S, m, {face = "scared", pose = P.leanOut})
  local bf = att(m, "BridgeFoot") or (K.O.plat + V3(0, 20, 40))
  local cam = K.O.plat + V3(10, 6, 150)
  return look(cam, bf + V3(0, 10, 0)), 62
end, {focus = 120, far = 0})
mk(1157, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, redraw = {0, 0, 1, 0}, wet = {0, 0, 1, 0}, bridge = 1, tip = 1, mood = "proud"})
  local bt, bf = att(m, "BridgeTop"), att(m, "BridgeFoot")
  local hay = H.ensure("Hay", function(fo) return CA.haystack(fo, CF(HAY), 1.4) end)
  local k = act(S, "King")
  local u = sm(T.slid - 0.3, T.hay, tt)
  if k and bt and bf then
    local p = bt:Lerp(bf, u)
    if tt > T.hay then p = HAY + V3(0, 3.2, 0) end
    H.place(k, p, p + (bf - bt).Unit * 10, (tt > T.hay) and CF() or ANG(rad(-25), 0, 0))
    pose(k, (tt > T.hay) and P.haySit or P.slide); H.castFace(k, "surprised", {x = 1})
  end
  local pf = H.ensure("HayPuff", function(fo) return X.puffEmitter(fo, "Puff", C(236, 206, 120), 1.6) end)
  pf.Position = HAY + V3(0, 3, 0)
  if tt > T.hay and not S._hp then S._hp = true; X.emit(pf, 60) end
  local cam = K.O.plat + V3(70, 12, 90)
  return look(cam, (bt and bf) and (bt + bf) / 2 or K.O.plat), 56
end, {focus = 90, far = 0})

-- ===== 1158-1160: the town walks away over the southern ridge =====
-- the line: castle first, then every building, walking east along the crest (y about 70)
local function crest(x) local W = H.W; local z = O.Z + 662 + abs(x) * 0.08; local y = W and W.groundY(O.X + x, z) or 70; return V3(O.X + x, y, z) end
local function townLine(tt, tStart, speed)
  for _, g in ipairs({"Square", "Moat", "Main", "Ours"}) do H.crowdHide(g, true) end     -- the townsfolk left with their houses
  local d = math.max(0, (tt - tStart) * speed)
  local bs = allBuildings()
  for i, b in ipairs(bs) do
    local x0 = -60 - i * 34
    local p = crest(x0)
    house(b, {draw = 1, stand = 1, walk = d, t = tt + i}, {at = CF(p) * ANG(0, -pi / 2, 0)})
  end
  local p = crest(-20)
  local m = H.castlePose(CF(p) * ANG(0, -pi / 2, 0), {draw = 1, stand = 1, walk = d, sit = 0, t = tt, eyes = 1, dust = 1, redraw = {0, 0, 1, 0}, wet = {0, 0, 1, 0}, mood = "happy", wag = 1, bridge = 0, tip = 0})
  return m, d
end
L.townLine = townLine
mk(1158, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m, d = townLine(tt, 90, 12)
  local top = attCF(m, "TowerTop"); local h = act(S, "Hero"); if h and top then H.place(h, top.Position, top.Position + V3(10, 0, 0)); pose(h, P.armsOut); H.heroFace(h, "joy") end
  local c = crest(-150 + d)
  local cam = c + V3(-60 - 8 * lt, 120, -260)
  return look(cam, c + V3(40, 30, 0)), 50
end, {focus = 300, far = 0})
local function hayKing(S, tt, cam)
  local hay = H.ensure("Hay", function(fo) return CA.haystack(fo, CF(HAY), 1.4) end)
  local k = act(S, "King")
  if k then local p = HAY + V3(0, 3.2, 0); H.place(k, p, cam and V3(cam.X, p.Y, cam.Z) or p + V3(0, 0, 10)); pose(k, P.haySit); H.castFace(k, "sad", {x = 1}) end
end
mk(1159, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King"})
  townLine(tt, 90, 12)
  local cam = HAY + V3(10, 30 - 2 * lt, 22)
  hayKing(S, tt, cam)
  return look(cam, HAY + V3(-4, 1, -12)), 52
end, {focus = 40, far = 0})
mk(1160, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King", "Hero"})
  local m = townLine(tt, 90, 12)
  local top = attCF(m, "TowerTop"); local h = act(S, "Hero"); if h and top then H.place(h, top.Position, top.Position + V3(0, 0, -10)); pose(h, {rs = {2.6, 0, 0.6}, re = {0.3, 0, 0}, neck = {0.1, 0, 0}}); H.heroFace(h, "joy") end
  local cam = K.O.plat + V3(knob(1, -2), knob(2, 12), knob(3, -40)) + V3(0, 0, 0.5 * lt)
  hayKing(S, tt, cam)
  return look(cam, crest(-160) + V3(knob(4, 150), knob(5, 30), 0)), knob(6, 26)
end, {focus = 600, far = 0, focusR = 3000, over = {atmD = 0.16, haze = 0.45}})
return L
