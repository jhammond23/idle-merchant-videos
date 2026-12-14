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
  H.castlePose(HOME, {draw = 1, stand = 0.011 * shake, walk = 0, sit = 0, t = tt, eyes = 0, awake = 0, dust = 0.3, wag = 0.6})
  townRest()
  H.crowd("Square", tt, (tt < T.beat0) and "gasp" or "hush", {lookAt = K.O.plat + V3(0, 40, 0), jit = 0.18 * shake, fc = "shock"})
  -- b3: the market props in the foreground hop and rattle; apples bounce off a crate; dust sifts down
  local base = SQ + V3(-5, 0, 41)
  if not S._p then
    local F = X.sub("Shot"); local list = {}
    local spots = {{"Barrel", V3(-3.2, 0, 0), 1}, {"Barrel", V3(-1.0, 0, 1.8), 0.85}, {"Crate", V3(2.0, 0, 0.4), 1}, {"Crate", V3(2.1, 2.2, 0.5), 0.75}, {"Barrel", V3(5.5, 0, -2.5), 1.1}}
    for i, sp in ipairs(spots) do
      local isB = sp[1] == "Barrel"
      local size = isB and V3(2.6, 2.0, 2.0) * sp[3] or V3(2.2, 2.2, 2.2) * sp[3]
      local pt = K.part(F, sp[1], size, CF(), isB and C(140, 94, 54) or C(176, 132, 84), Enum.Material.Wood, isB and Enum.PartType.Cylinder or nil)
      list[#list + 1] = {pt, base + sp[2] + V3(0, (isB and 1.3 or 1.1) * sp[3], 0), isB}
    end
    for i = 1, 9 do
      local ap = K.part(F, "Apple", V3(0.5, 0.5, 0.5), CF(), (i % 3 == 0) and C(120, 180, 60) or C(200, 40, 40), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
      list[#list + 1] = {ap, base + V3(2.0 + ((i % 3) - 1) * 0.55, 2.45, 0.4 + (math.floor((i - 1) / 3) - 1) * 0.55), "apple"}
    end
    local fl = X.flecks(F, "ShakeDust", CF(), V3(30, 1, 12), 60)
    S._p = {list = list, fl = fl}
  end
  for i, it in ipairs(S._p.list) do
    local ph = tt * 21 + i * 1.7
    local hop = (it[3] == "apple") and (shake * math.abs(sin(tt * 15 + i * 2.3)) * 1.3) or (shake * math.abs(sin(ph)) * 0.45)
    local tl = shake * 0.14 * sin(tt * 29 + i)
    local cf = CF(it[2] + V3(0, hop, 0)) * ANG(tl, i, tl * 0.7)
    if it[3] == true then cf = cf * ANG(0, 0, rad(90)) end
    it[1].CFrame = cf
  end
  S._p.fl.CFrame = CF(base + V3(4, 22, -10))
  for i, nm in ipairs({"Guard1", "Guard2"}) do
    local g = act(S, nm); if g then local p = SQ + V3(-6 + i * 5, 0, 20); H.place(g, p + V3(sin(tt * 40 + i) * 0.25 * shake, 0, 0), K.O.plat); pose(g, add(P.gasp, {waist = {0.15 * sin(tt * 23 + i) * shake, 0, 0.2 * sin(tt * 19 + i) * shake}})); H.castFace(g, "shock", {x = 1}) end
  end
  local k = act(S, "Kid3"); if k then local p = SQ + V3(1, 0, 27); H.place(k, p + V3(sin(tt * 33) * 0.2 * shake, 0, 0), K.O.plat); pose(k, add(P.gasp, {neck = {0.6, 0, 0}})); H.castFace(k, "shock", {x = 1}) end
  local cam = SQ + V3(1.5, 2.0, 52 - 2.2 * lt / dur) + V3(sin(tt * 37) * 0.5, sin(tt * 51) * 0.4, 0) * shake
  return look(cam, SQ + V3(-4, 18, -40)), 70, 0.02 * shake
end, {focus = 12})

-- ===== 1131: "It only listens to the kid who drew its legs." -- he rubs the chalk foot, its toes curl; high above, the king fumes =====
mk(1131, "cl_noon", function(lt, dur, S, tt)
  -- b3 v2: the castle bows its face right down to the kid (play-bow), eyes on him, while the king shouts at the window, ignored
  H.park(S, {"Hero", "King"})
  local hp = K.O.plat + V3(-6, 0, 132)
  local bow = 0.3 + 0.6 * sm(-0.1, 0.8 * dur, lt)
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, tip = bow, t = tt, eyes = 1, wag = 1, dust = 1, bridge = 0.25 + 0.2 * bow, mood = "puppy", look = hp + V3(0, 4, 0)})
  local KL = require(RS:WaitForChild("ShotLib_CL2"):Clone())
  KL.kingAtWindow(S, m, {face = "angry", pose = add(P.shoutFist, {rs = {0.3 * sin(tt * 12), 0, 0}}), talk = false})
  local h = act(S, "Hero")
  if h then H.place(h, hp, hp + V3(1, 0, -10)); pose(h, add(P.handsBack, {neck = {0.45, 0, 0}})); H.heroFace(h, "grin", {look = Vector2.new(0, 0.6)}) end
  local eL, eR = att(m, "EyeL"), att(m, "EyeR")
  local face = (eL and eR) and (eL + eR) / 2 or (K.O.plat + V3(0, 60, 60))
  local cam = hp + V3(2.6 - 0.8 * lt, 2.4, 14 - 2.5 * lt)       -- b4: more behind the kid so he stays in frame under the bowing face (was cut at the edge)
  return look(cam, lerp(hp + V3(0, 4, 0), face, 0.56)), 66
end, {focus = 14, far = 0.03})

-- ===== 1132: "I climbed onto the tallest tower," -- orbit round the tower top, the town tiny below =====
mk(1132, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.6, dust = 1, mood = "happy"})
  local top = attCF(m, "TowerTop") or CF(K.O.plat + V3(0, 230, 0))
  local h = act(S, "Hero")
  local hp = top.Position
  -- b4: high over the tower top from the castle's back: the kid scrambles up to the middle and throws his arms up at us; past him and
  -- the merlons the whole town lies tiny far below (looking south and down, the sun behind the lens)
  local u = sm(-0.15, 0.9, lt)
  local n = top.UpVector; for _, v in ipairs({top.RightVector, top.LookVector}) do if math.abs(v.Y) > math.abs(n.Y) then n = v end end; if n.Y < 0 then n = -n end
  local pw = hp + V3(0, 0, lerp(6.4, 4.4, u))
  local p0 = V3(pw.X, hp.Y - ((pw - hp) * V3(1, 0, 1)):Dot(n) / math.max(n.Y, 0.3), pw.Z)   -- feet on the tilted floor plane (the castle leans ~30 deg here)
  if h then H.place(h, p0, p0 + V3(8, 0, -7)); pose(h, H.mix(add(P.cling, {rs = {0.4 * sin(tt * 14), 0, 0}, ls = {-0.4 * sin(tt * 14), 0, 0}}), add(P.cheer, {rs = {0.2 * sin(tt * 7), 0, 0}}), u)); H.heroFace(h, (u > 0.6) and "joy" or "grin", {look = Vector2.new(0, 0.5)}) end
  local cam = hp + V3(lerp(8.5, 9.3, lt / dur), lerp(10.2, 11.2, lt / dur), lerp(-2.6, -3.2, lt / dur))     -- off the flagpole's line
  return look(cam, hp + V3(-3, -2, 12)), 62
end, {focus = 12, far = 0.03, focusR = 30})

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
  local cam = c + V3(290, 150, 150 + 16 * lt)      -- b4: wide, level with the body's bottom (was below it: dark underside): the whole castle strides over the roofs
  return look(cam, c + V3(0, 95, 20)), 50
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
  local cam = O + V3(14, 300, d - 200 + 4 * lt)                -- b3: above the trail behind it (was over the castle's own roof)
  return look(cam, O + V3(0, 0, d - 110)), 48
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
  local cam = wa + out * 14 + right * 4 + UP * 2.5 + out * (-6 * lt / dur)      -- b3: at his eye level (the rail hid him from below)
  return look(cam, wa + UP * 4.6) * ANG(0, 0, rad(12)), 38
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
      local dist = 7 * (lt + 0.2)                                            -- b3: they charge AT the lens (they ran past it before)
      local p = base + V3(-4.6 + ((i - 1) % 3) * 4.6 + ((i > 3) and 2.3 or 0), 0, 26 - dist + ((i > 3) and 5 or 0))
      H.place(g, p, p + V3(0, 0, -10))
      H.runAt(g, dist + i * 1.3, "run", {rs = {0.1, 0, 0.25}})
      H.castFace(g, "angry", {x = 1})
    end
  end
  local cam = base + V3(0.5, 2.2, 4 - lt * 2.5)
  return look(cam, base + V3(0, 3.2, 22)), 62
end, {focus = 25})

-- ===== the wet leg (1138-1139, 1145-1146): leg 3 (back-left) is hit =====
local WETLEG = 1          -- b3: Foot1 lands on open paving at the bucket spot (Foot3 was behind Square7)
local function WV(x) local t = {0, 0, 0, 0}; t[WETLEG] = x; return t end
-- 12-14 v2: cameras round the wet leg sit UNDER the castle (toward its root: open paving), never inside a house or a wall
local function openCam(f, dist, h, side) local cm = H.castle(); local cc = cm and cm:GetPivot().Position or K.O.sq; local d = ((cc - f) * V3(1, 0, 1)).Unit; local r = d:Cross(V3(0, 1, 0)); return f + d * dist + r * side + V3(0, h, 0), d, r end
-- b3: the most open direction round a point (12 rays, once per shot), preferring `pref`; returns dir, free distance
local function clearDir(S, key, f, h, reach, pref)
  if S[key] then return S[key][1], S[key][2] end
  local prm = RaycastParams.new(); prm.FilterType = Enum.RaycastFilterType.Exclude
  prm.FilterDescendantsInstances = {H.castle(), workspace:FindFirstChild("Stage"), X.folder(), workspace.Terrain}
  local best, bf, bs
  for k = 0, 23 do
    local a = rad(k * 15); local dir = V3(sin(a), 0, cos(a)); local free = reach
    for _, hh in ipairs({1.5, h, 9, 14}) do local o = f + UP * hh; local r = workspace:Raycast(o, dir * reach, prm); if r then free = math.min(free, (r.Position - o).Magnitude) end end
    local sc = free + dir:Dot(pref) * reach * 0.25
    if not bs or sc > bs then best, bf, bs = dir, free, sc end
  end
  S[key] = {best, bf}; return best, bf
end
-- 1138: "The first bucket hit," -- SLOW MOTION: a water slug smacks into the leg, spray explodes
H.SLOWMO[1138] = {k = 0.4, at = 60.0}
mk(1138, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Guard1", "Guard2"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = WV(0.15 * sm(T.hit, T.hit + 0.6, tt)), mood = "surprised"})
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
  -- b3 v2: at the plateau like the redraw (sun side): the leg drips like wet paint, the castle wobbles, guards smug
  H.park(S, {"Guard1", "Guard2", "Guard3"})
  local wet = 0.2 + 0.8 * sm(T.drip - 0.8, T.drip + 1.0, tt)
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, wet = WV(wet), mood = "worried", wobble = 0.35 * wet})
  local f = att(m, "Foot" .. WETLEG) or (K.O.plat + V3(48, 0, 36))
  if not S._pd then S._pd = X.puddle(X.sub("Shot"), "Puddle", CF(f + V3(0, 0.1, 0)), 9) end
  X.setPuddle(S._pd, wet)
  for i = 1, 3 do local g = act(S, "Guard" .. i); if g then local p = f + V3(12 + i * 3, 0, 9 + i * 3); H.place(g, p, f); pose(g, P.smug); H.castFace(g, "proud") end end
  local u = sm(0, 1, lt / dur)
  local cam = f + V3(17, lerp(3, 12, u), 25)
  return look(cam, f + V3(-3, lerp(6, 42, u), 0)), 66
end, {focus = 30})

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
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = WV(1), wobble = 1, mood = "worried"})
  local hp = towerHero(S, m, P.cling, "scared") or (O + V3(0, 230, 0))
  local cam = hp + V3(9, 4, 9)
  return look(cam, hp + V3(0, 2, 0)) * ANG(0, 0, rad(18 * sin(tt * 3))), 66
end, {focus = 12, far = 0.05})
mk(1141, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = WV(1), wobble = 0.6, mood = "worried"})
  local hp = towerHero(S, m, P.cling, "scared", {look = Vector2.new(0, -0.8)}) or (O + V3(0, 230, 0))
  local u = sm(0, 1, lt / dur)
  local d = lerp(10, 6, u)
  local V = H.dollyV(4.2, d, 0.5)              -- b4: the kid half the frame (was a third) and the camera drops past his face: the stomach drop
  local face = hp + V3(0, 4.3, 0)
  return look(face + V3(-0.6, lerp(2.6, -0.4, u), d), face + V3(0, -0.6, 0)), clamp(V, 30, 95)
end, {focus = 7, far = 0.3})
mk(1142, "cl_noon", function(lt, dur, S, tt)
  -- b4: "My chalk was all used up." -- high front 3/4 over the parapet: on the swaying tower the kid holds up his empty chalky hand
  -- (the last crumb crumbles to dust), worried; the wobbling castle and the drop below him
  H.park(S, {"Hero"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = WV(1), wobble = 0.75, mood = "worried"})
  local spec = {neck = {-0.3, 0.15, 0}, waist = {0.06 * sin(tt * 5), 0, 0.05 * sin(tt * 3)}, rs = {2.05, 0, 0.15}, re = {1.15, 0, 0}, ls = {0.5, 0, -0.55}, le = {0.4, 0, 0}, rk = {-0.3, 0, 0}, lk = {-0.2, 0, 0}}
  local hp = towerHero(S, m, spec, "scared", {look = Vector2.new(0.3, 0.5)}) or (O + V3(0, 230, 0))
  local h = act(S, "Hero")
  local rh = h and (h:FindFirstChild("RightHandSkin", true) or h:FindFirstChild("RightHand", true))
  local hand = rh and rh.Position or (hp + V3(0, 4, 0))
  local cr = S._crumb
  if not (cr and cr.Parent) then cr = K.part(X.sub("Shot"), "Crumb", V3(0.22, 0.16, 0.18), CF(), C(252, 252, 246), Enum.Material.Salt); S._crumb = cr end
  local gone = sm(0.75, 1.0, lt)
  cr.Size = V3(0.22, 0.16, 0.18) * (1 - 0.8 * gone); cr.Transparency = (gone > 0.95) and 1 or 0
  cr.CFrame = CF(hand + V3(0, 0.22, 0) + V3(0, -1.2, 0) * gone * gone)
  local pf = H.ensure("Pocket", function(fo) local a = X.puffEmitter(fo, "Puff", nil, 0.5); return a end)
  pf.Position = hand + V3(0, 0.2, 0)
  if not S._puff and lt > 0.8 then S._puff = true; X.emit(pf, 30) end
  local lv = h and h:GetPivot().LookVector or V3(0, 0, 1)
  lv = V3(lv.X, 0, lv.Z).Unit
  local sd = lv:Cross(UP)
  local u = sm(-0.2, 1.8, lt)
  local cam = hp + UP * lerp(7.2, 6.4, u) + lv * lerp(7.8, 6.6, u) + sd * lerp(-3.2, -2.2, u)
  return look(cam, hp + V3(0, 2.9, 0)) * ANG(0, 0, rad(5 * sin(tt * 3.2))), 62
end, {focus = 9, far = 0.05})

-- ===== 1143-1146: the sister =====
local SIS = O + V3(-6, 0, 38)
mk(1143, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Sister"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = WV(1), wobble = 0.2, mood = "worried"})
  local s = act(S, "Sister")
  local u = sm(T.pick - 0.3, T.pick + 0.9, tt)
  if s then H.place(s, SIS, SIS + V3(8, 0, 5)); pose(s, mix(P.pickUp, add(P.swordUp, {rs = {-1.0, 0, 0}}), u)); H.castFace(s, (u > 0.6) and "sure" or "unsure", {x = 1}) end
  local ch = H.ensure("SisChalk", function(fo) return CA.chalk(fo, CF(), 1.0, false, 0.21) end)
  local hand = s and (s:FindFirstChild("RightHandSkin") or s:FindFirstChild("RightHand"))
  if hand then
    if u < 0.35 then ch.CFrame = CF(SIS + V3(1.2, 0.12, -1.2)) * ANG(0, 0.5, 0) else ch.CFrame = hand.CFrame * CF(0, -0.45, -0.05) * ANG(0, 0, rad(90)) end
  end
  local cam = SIS + V3(3 - 0.5 * (lt + 0.2), 0.8 + 0.15 * lt, 5.5 - 0.6 * (lt + 0.2))
  return look(cam, SIS + V3(0, lerp(1.2, 3.4, u), 0)), 58
end, {focus = 6, far = 0.1})
-- 1144: "She said, 'My turn.'" -- alone in frame, chalk up like a sword, braids in the wind; lip sync
mk(1144, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Sister"})
  local m = H.castlePose(WALK0, {draw = 1, stand = 1, walk = walkD(T.guards - 3), sit = 0, t = tt, eyes = 1, dust = 1, wet = WV(1), wobble = 0.2, mood = "worried"})
  local s = act(S, "Sister")
  if s then H.place(s, SIS, SIS + V3(-3, 0, 10)); pose(s, P.swordUp); H.talk(s, "Sister", "sure", {expr2 = "sure", gain = 1.2}) end
  local push = 0.12 * (lt + 0.2) / dur
  local cam = SIS + V3(-1.6, 1.0, 6.2) * (1 - push)
  return look(cam, SIS + V3(0, 3.0, 0)), 52
end, {focus = 6, far = 0.25})
-- 1145: "She drew the wet leg back on," -- she sweeps a huge chalk line up the dripping leg
mk(1145, "cl_noon", function(lt, dur, S, tt)
  -- b3 v5: on the open plateau, sun side: she sweeps the fat white line up the dripping leg, the castle steadies above
  H.park(S, {"Sister", "Guard1", "Guard2"})
  local rd = sm(71.85, 73.4, tt)
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, wet = WV(1), redraw = WV(rd), wobble = 0.25 * (1 - rd), mood = "surprised"})
  local f = att(m, "Foot" .. WETLEG) or (K.O.plat + V3(48, 0, 36))
  local s = act(S, "Sister")
  local sp = f + V3(7.6, 0, 8.6)                -- b4: out in front of the toes, so the twice-as-thick foot does not swallow her
  if s then H.place(s, sp, f + V3(1.5, 0, 3)); pose(s, mix(P.drawLow, P.sweepUp, sm(0, 0.45, lt / dur))); H.castFace(s, "sure", {x = 1}) end
  for i = 1, 2 do local g = act(S, "Guard" .. i); if g then local p = f + V3(10 + i * 3, 0, 12 + i * 2); H.place(g, p, f); pose(g, P.gasp); H.castFace(g, "surprised", {x = 1}) end end
  local cam = f + V3(17 - 0.8 * lt, 2.6, 12 - 0.6 * lt)
  return look(cam, f + V3(4, 3.5 + 4.5 * rd, 5)), 70
end, {focus = 10, far = 0.04})
mk(1146, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, wet = WV(1), redraw = WV(1), mood = "happy", wag = 1})
  towerHero(S, m, P.cheer, "joy")
  local f = att(m, "Foot" .. WETLEG) or (K.O.plat + V3(48, 0, 36))
  local cam = f + V3(14, 3, 30 - 3 * lt)                                  -- b3 v5: sun side, low: the fat new leg up to the steady castle
  return look(cam, f + V3(-6, 48, 0)), 76
end, {focus = 40, far = 0})

-- 12-14 v2: the castle's place during the ripple (1147-1155): standing on main street by the square, the redrawn leg thick
local function castleTown(tt)
  return H.castlePose(CF(O + V3(0, 0, -30)) * ANG(0, pi, 0), {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, redraw = WV(1), wet = WV(1), mood = "happy", wag = 1, look = false, bridge = 0, tip = 0, wobble = 0})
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
  if s then H.place(s, front.Position, (hc * CF(-5, 0, 6)).Position); pose(s, add(P.drawLow, {rs = {0.3 * sin(tt * 10), 0, 0}})); H.castFace(s, "sure", {x = 1}) end
  local cam = (hc * CF(10 - 2 * (lt + 0.2), 26 - 3 * (lt + 0.2), 26)).Position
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
riseShot(1151, "BellTower", T.bell, function(hc, lt, dur) return (hc * CF(16 - 2 * lt, 2, 62 - 4 * lt)).Position, (hc * CF(0, 32, 0)).Position end, 62)   -- b3: sun out of frame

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
  return look(c + V3(9.5, 3.2, 24), c + V3(-0.5, 3, 4)), 62   -- b4: off the house fronts
end, {focus = 20})
-- b3: 1153 = three ground-level snap cuts: a kid at a house corner, twins at another, a toddler whose doghouse stands up
local function cornerOf(b, toward)
  -- b3 v2: the front face of the building (its D attribute, as the old overhead used): c = front-left corner at ground, out = front normal
  local hc = home(b); local D = b:GetAttribute("D") or 12; local Wd = b:GetAttribute("W") or 12
  local c = (hc * CF(-Wd / 2 + 1.5, 0, D / 2)).Position
  local fn = hc:VectorToWorldSpace(V3(0, 0, 1))
  return c, fn, fn, hc
end
mk(1153, "cl_noon", function(lt, dur, S, tt)
  castleTown(tt)
  H.park(S, {"Kid1", "Kid2", "Kid3", "Kid4"})
  local bs = allBuildings()
  local ref = O + V3(6, 0, 78)
  if not S._b then
    local list = {}
    for _, bb in ipairs(bs) do local nm = bb.Name; if not (nm == "OurHouse" or nm == "Bakery" or nm == "Windmill" or nm == "BellTower") then list[#list + 1] = bb end end
    table.sort(list, function(x, y) return (home(x).Position - ref).Magnitude < (home(y).Position - ref).Magnitude end)
    S._b = list
  end
  for i, bb in ipairs(bs) do
    local nm = bb.Name
    if nm == "OurHouse" or nm == "Bakery" or nm == "Windmill" or nm == "BellTower" then house(bb, {draw = 1, stand = 1, walk = 0, t = tt})
    else house(bb, {draw = sm(84.1 + (i % 5) * 0.2, 86.2, tt), stand = 0, walk = 0, t = tt}) end
  end
  local seg = (lt < 0.72) and 1 or ((lt < 1.44) and 2 or 3)
  local function kidAt(k, c, fn, out, side, u)
    if not k then return end
    local p = c + fn * 1.5 - fn:Cross(UP) * side
    H.place(k, p - UP * 0.9, p - fn * 5); pose(k, add(P.drawLow, {rs = {0.4 * sin(tt * 12 + side), 0, 0}, neck = {0, rad(40 * side), 0}})); H.castFace(k, "grin", {x = 1})
  end
  if seg < 3 then
    local bb = S._b[seg] or bs[1]
    local c, out, fn = cornerOf(bb, ref)
    local along = -fn:Cross(UP)
    if seg == 1 then kidAt(act(S, "Kid1"), c, fn, out, -1.4)
    else kidAt(act(S, "Kid2"), c, fn, out, -1.2); kidAt(act(S, "Kid3"), c, fn, out, -3.0) end
    local cam = c + fn * 5.2 + along * 3.2 + UP * (seg == 1 and 1.3 or 2.4)
    return look(cam, c + fn * 1.0 - along * 1.6 + UP * 1.8), 64
  end
  -- seg 3: the toddler and the doghouse in the next garden
  local bb = S._b[3] or bs[2]
  local c, out, fn = cornerOf(bb, ref)
  local dp = c + fn * 6 - fn:Cross(UP) * 3
  if not S._dog then
    local F = X.sub("Shot"); local m = Instance.new("Model"); m.Name = "Doghouse"
    local wood, roof = C(196, 120, 70), C(180, 52, 44)
    local bx = K.part(m, "Box", V3(3.4, 2.6, 3.8), CF(dp + V3(0, 1.3, 0)), wood, Enum.Material.WoodPlanks)
    K.part(m, "Door", V3(1.3, 1.7, 0.1), CF(dp + V3(0, 0.95, -1.92)), C(60, 36, 24), Enum.Material.SmoothPlastic)
    for _, sx in ipairs({-1, 1}) do local r = K.part(m, "Roof", V3(2.3, 0.25, 4.3), CF(dp + V3(sx * 0.85, 3.25, 0)) * ANG(0, 0, rad(-38 * sx)), roof, Enum.Material.Wood) end
    local nm = K.part(m, "Name", V3(1.4, 0.4, 0.08), CF(dp + V3(0, 2.25, -1.93)), C(250, 240, 200), Enum.Material.SmoothPlastic)
    m.PrimaryPart = bx; m:PivotTo(CF(dp + V3(0, 1.3, 0)) * ANG(0, math.atan2(-out.X, -out.Z) + pi, 0)); m.Parent = F
    local rig
    local cl = legs(); if cl then local ok, r = pcall(cl.attach, m, {legLength = 3.4, strands = 2, flicks = 1, dust = 4, glow = false}); if ok then rig = r end end
    S._dog = {m = m, rig = rig}
  end
  local u = sm(1.44, 1.85, lt); local st = sm(1.85, 2.25, lt)
  if S._dog.rig then pcall(function() S._dog.rig:pose({draw = u, stand = st, t = tt}) end) end
  local k = act(S, "Kid4")
  if k then local p = dp + fn * 2.2 + fn:Cross(UP) * 2.4; H.place(k, p, dp); pose(k, (st > 0.3) and P.cheer or add(P.drawLow, {rs = {0.4 * sin(tt * 12), 0, 0}})); H.castFace(k, (st > 0.3) and "laugh" or "grin", {x = 1}) end
  local cam = dp + fn * 7 + fn:Cross(UP) * 2.5 + UP * 1.8
  return look(cam, dp + UP * (1.6 + 1.6 * st)), 66
end, {focus = 8, far = 0.05})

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
  local m = H.castlePose(CF(O + V3(knob(1, 0), 0, knob(2, -30))) * ANG(0, pi, 0), {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, redraw = WV(1), wet = WV(1), mood = "happy", wag = 1})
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
  local gz = 140 - ((tt - 89) * 22 + 7.5)            -- b4: low, ahead of the running guards, the walking house looming behind them (was a top-down street)
  local cam = O + V3(3.5, 2.6, gz - 15)
  return look(cam, O + V3(0, 7, gz + 12)), 62
end, {focus = 16, far = 0.03, focusR = 30})

-- ===== 1156-1157: the drawbridge tongue and the slide into the hay (the castle back home on its plateau) =====
local HAY = K.O.plat + V3(4, 0, 50)
mk(1156, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, redraw = WV(1), wet = WV(1), bridge = sm(T.bridge - 0.6, T.bridge + 1.2, tt), tip = sm(T.bridge, T.bridge + 1.5, tt), mood = "proud"})
  local KL = require(RS:WaitForChild("ShotLib_CL2"):Clone())
  KL.kingAtWindow(S, m, {face = "scared", pose = P.leanOut})
  local bf = att(m, "BridgeFoot") or (K.O.plat + V3(0, 20, 40))
  local bt = att(m, "BridgeTop") or (bf + V3(0, 30, -10))
  local cam = bf + V3(16 - 2 * lt, 9, 62 - 6 * lt)                         -- b3: closer: the tongue flops open under the king's window
  return look(cam, bt:Lerp(bf, 0.3) + V3(0, 12, 0)), 60
end, {focus = 120, far = 0})
mk(1157, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, dust = 1, redraw = WV(1), wet = WV(1), bridge = 1, tip = 1, mood = "proud"})
  local bt, bf = att(m, "BridgeTop"), att(m, "BridgeFoot")
  local hay = H.ensure("Hay", function(fo) return CA.haystack(fo, CF(HAY), 1.4) end)
  local k = act(S, "King")
  local u = sm(T.slid - 0.62, T.hay, tt)
  if k and bt and bf then
    local p = bt:Lerp(bf, u)
    if tt > T.hay then p = HAY + V3(0, 3.2, 0) end
    H.place(k, p, p + (bf - bt).Unit * 10, (tt > T.hay) and CF() or ANG(rad(-25), 0, 0))
    pose(k, (tt > T.hay) and P.haySit or add(P.slide, {rs = {0.5 * sin(tt * 17), 0, 0.3}, ls = {0.5 * sin(tt * 17 + 2), 0, -0.3}})); H.castFace(k, "surprised", {x = 1})
  end
  local pf = H.ensure("HayPuff", function(fo) return X.puffEmitter(fo, "Puff", C(236, 206, 120), 1.6) end)
  pf.Position = HAY + V3(0, 3, 0)
  if tt > T.hay and not S._hp then S._hp = true; X.emit(pf, 60) end
  -- b3: the camera rides beside him down the tongue, then holds on the hay poof
  local kp = (bt and bf) and bt:Lerp(bf, u) or K.O.plat
  if tt > T.hay then kp = HAY + V3(0, 3, 0) end
  local sd = (bt and bf) and (bf - bt).Unit:Cross(UP) or V3(1, 0, 0)
  local cam = kp + sd * (17 + 5 * (1 - u)) + V3(0, 2 + 6 * (1 - u), 0) + ((bt and bf) and (bf - bt).Unit * 6 or V3())   -- b4: ahead of the castle front (its turf filled the first second)
  if tt > T.hay then cam = HAY + sd * 15 + V3(0, 5, 10) end
  do local W = H.W; local ok, gy = pcall(function() return W and W.groundY(cam.X, cam.Z) end); if ok and gy and cam.Y < gy + 4.5 then cam = V3(cam.X, gy + 4.5, cam.Z) end end   -- b4: never in the grass
  S._cam = S._cam and S._cam:Lerp(cam, 0.35) or cam
  return look(S._cam, kp + V3(0, 1.5, 0)), 58
end, {focus = 90, far = 0})

-- ===== 1158-1160: the town walks away over the southern ridge =====
-- the line: castle first, then every building, walking east along the crest (y about 70)
local function crest(x) local W = H.W; local z = O.Z + 662 + abs(x) * 0.08; local y = W and W.groundY(O.X + x, z) or 70; return V3(O.X + x, y, z) end
local function townLine(tt, tStart, speed)
  for _, g in ipairs({"Square", "Moat", "Main", "Ours"}) do H.crowdHide(g, true) end     -- the townsfolk left with their houses
  local d = math.max(0, (tt - tStart) * speed)
  local bs = allBuildings()
  for i, b in ipairs(bs) do
    local x0 = -52 - i * 19
    local p = crest(x0)
    house(b, {draw = 1, stand = 1, walk = d, t = tt + i}, {at = CF(p) * ANG(0, -pi / 2, 0)})
  end
  local p = crest(-20)
  local m = H.castlePose(CF(p) * ANG(0, -pi / 2, 0), {draw = 1, stand = 1, walk = d, sit = 0, t = tt, eyes = 1, dust = 1, redraw = WV(1), wet = WV(1), mood = "happy", wag = 1, bridge = 0, tip = 0})
  return m, d
end
L.townLine = townLine
mk(1158, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m, d = townLine(tt, 90, 12)
  local top = attCF(m, "TowerTop"); local h = act(S, "Hero"); if h and top then H.place(h, top.Position, top.Position + V3(10, 0, 0)); pose(h, P.armsOut); H.heroFace(h, "joy") end
  local cp = crest(-20 + d)                                                 -- b3: ahead of the castle, looking back along the whole line
  local cam = cp + V3(150 - 8 * lt, 95, -200)
  return look(cam, crest(-100 + d) + V3(0, 75, 0)), 58
end, {focus = 300, far = 0})
local function hayKing(S, tt, cam)
  local hay = H.ensure("Hay", function(fo) return CA.haystack(fo, CF(HAY), 1.4) end)
  local k = act(S, "King")
  if k then local p = HAY + V3(0, 3.2, 0); H.place(k, p, cam and V3(cam.X, p.Y, cam.Z) or p + V3(0, 0, 10)); pose(k, P.haySit); H.castFace(k, "sad", {x = 1}) end
end
mk(1159, "cl_noon", function(lt, dur, S, tt)
  -- b4: "The king still has his law." -- low front 3/4 on the king alone in the hay in the wide empty yard: nightcap, his rolled-up law
  -- scroll clutched to his chest, the other fist shaking at the sky; slow pull-back (leads into 1160's wide)
  H.park(S, {"King"})
  townLine(tt, 90, 12)
  local u = sm(-0.15, 2.3, lt)
  local dir = V3(-0.62, 0, -0.78).Unit
  local cam = HAY + dir * lerp(10, 17, u) + UP * lerp(8.2, 11, u)
  local hay = H.ensure("Hay", function(fo) return CA.haystack(fo, CF(HAY), 1.4) end)
  local k = act(S, "King")
  if k then
    local p = HAY + V3(0, 3.2, 0)
    H.place(k, p, p + V3(-0.2, 0, -1) * 10)
    local sh = sin(tt * 14)
    pose(k, add(P.haySit, {rs = {2.15 + 0.25 * sh, 0, 0.35}, re = {0.2 + 0.35 * sh, 0, 0}, ls = {0.55, 0, -0.65}, le = {0.45, 0, 0}, neck = {0.45, 0.1, 0}}))
    H.castFace(k, "angry", {x = 1})
    local lh = k:FindFirstChild("LeftHand", true)
    local sc = S._scroll
    if not (sc and sc.Parent) then
      local F = K.folder("Scroll", X.sub("Shot"))
      local r = K.part(F, "Roll", V3(1.9, 0.5, 0.5), CF(), C(242, 230, 196), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
      local b1 = K.part(F, "Band", V3(0.22, 0.54, 0.54), CF(), C(200, 40, 40), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
      local s1 = K.part(F, "Seal", V3(0.12, 0.3, 0.3), CF(), C(176, 28, 28), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
      sc = {F, r, b1, s1}; S._scroll = sc
    end
    if lh then
      local cf = lh.CFrame * CF(0, -0.15, 0) * ANG(0, rad(70), 0)
      sc[2].CFrame = cf; sc[3].CFrame = cf; sc[4].CFrame = cf * CF(0, 0, -0.3) * ANG(0, rad(90), 0)
    end
  end
  return look(cam, HAY + V3(0, lerp(6.3, 5.6, u), 0)), 50
end, {focus = function(lt, dur) return lerp(11, 18, lt / dur) end, far = 0.1, focusR = 5})
mk(1160, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King", "Hero"})
  local m = townLine(tt, 90, 12)
  local top = attCF(m, "TowerTop"); local h = act(S, "Hero"); if h and top then H.place(h, top.Position, top.Position + V3(0, 0, -10)); pose(h, {rs = {2.6, 0, 0.6}, re = {0.3, 0, 0}, neck = {0.1, 0, 0}}); H.heroFace(h, "joy") end
  local cam = K.O.plat + V3(knob(1, -2), knob(2, 12), knob(3, -40)) + V3(0, 0, 0.5 * lt)
  hayKing(S, tt, cam)
  return look(cam, crest(-160) + V3(knob(4, 150), knob(5, 30), 0)), knob(6, 26)
end, {focus = 600, far = 0, focusR = 3000, over = {atmD = 0.16, haze = 0.45}})
return L
