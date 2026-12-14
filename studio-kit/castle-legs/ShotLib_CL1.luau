-- ReplicatedStorage.ShotLib_CL1 (Claude, 12-14): "I DREW LEGS ON THE CASTLE" town shots without the castle rig:
-- 1102 chalk bird, 1103 chalk cat, 1112 the law board, 1113 the chalk dog and the cat, 1114-1115 the horse washed off, 1120 the prince's gold lines.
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
local act, pose, mix, add = H.act, H.pose, H.mix, H.add
local mk = function(n, light, fn, o) return H.mk(L, n, light, fn, o) end
local UP = V3(0, 1, 0)

-- a wall's face frame at ground level (local -Z = out of the wall, X = along it)
local function wallFace(name)
  local sq = K.root():FindFirstChild("Square"); local w = sq and sq:FindFirstChild(name); if not w then return CF(SQ) end
  return w.CFrame * CF(0, -w.Size.Y / 2, -w.Size.Z / 2 - 0.03)
end
L.wallFace = wallFace

-- ===== 1102: "a kid draws with chalk" -- a kid finishes a chalk bird on the wall; it peels off and flies across the lens =====
mk(1102, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Kid5"})
  local F = wallFace("BirdWall")
  local R, N = F.RightVector, F.LookVector
  local birdAt = F * CF(-0.5, 4.6, 0)
  local D = H.drawing("bird", "bird", birdAt, 1.25, {w = 0.26, seed = 4})
  local rev = lerp(0.82, 1, sm(0, 0.3, lt))
  local peel = sm(0.28, 0.55, lt)
  local fly = sm(0.5, 1.5, lt)
  local move = CF(-6.5 * fly, 2.0 * fly + 0.6 * sin(fly * 6), -5.5 * fly) * ANG(0, -0.4 * fly, 0.25 * sin(fly * 3))
  X.setDrawing(D, {t = tt, reveal = rev, peel = peel, lift = 0.4, flap = sm(0.3, 0.5, lt), move = move})
  local kid = act(S, "Kid5")
  if kid then
    local kp = F.Position + R * 3.4 + N * 1.6
    H.place(kid, kp, kp - N * 5 - R * 2.5)
    local reach = {neck = {0.25, 0.3, 0}, rs = {1.85, 0, -0.35}, re = {0.3, 0, 0}, ls = {0.15, 0, -0.15}, le = {0.4, 0, 0}}
    local after = {neck = {0.4, -0.35, 0}, rs = {2.4, 0, 0.6}, re = {0.3, 0, 0}, ls = {1.4, 0, -0.7}, le = {0.5, 0, 0}, waist = {0.1, -0.3, 0}}
    pose(kid, mix(reach, after, sm(0.35, 0.8, lt)))
    H.castFace(kid, "laugh", {x = sm(0.4, 0.8, lt)})
  end
  local c0 = F.Position + R * -7.5 + N * 7.0 + UP * 3.4
  local cam = c0 + R * 2.4 * (lt / dur)
  local aim = (birdAt * CF(-2.2 * fly, 0.2 + 1.2 * fly, -2.2 * fly)).Position + R * 1.6
  return look(cam, aim), 64
end, {focus = 9})

-- ===== 1103: "comes alive." -- a chalk cat on the paving stretches, then trots between two laughing kids =====
mk(1103, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Kid1", "Kid4"})
  local c = SQ + V3(-14, 0.36, 22)
  local base = CF(c) * ANG(rad(90), 0, 0)
  local D = H.drawing("cat", "cat", base, 1.1, {w = 0.26, seed = 7})
  local st = sm(0.0, 0.45, lt) * (1 - sm(0.55, 0.75, lt))
  local go = sm(0.6, 1.25, lt)
  X.setDrawing(D, {t = tt, stretch = st, trot = sm(0.6, 0.7, lt), move = CF(5.5 * go, 0, 0)})
  local k1, k4 = act(S, "Kid1"), act(S, "Kid4")
  if k1 then local p = c + V3(4.5, 0, -3.2); H.place(k1, p, c + V3(5, 0, 0)); pose(k1, add(P.drawLow, {neck = {-0.25, 0, 0}, rs = {-0.6, 0, 0.3}})); H.castFace(k1, "laugh", {x = 1}) end
  if k4 then local p = c + V3(5.5, 0, 3.4); H.place(k4, p, c + V3(4, 0, 0)); pose(k4, add(P.drawLow, {neck = {-0.2, 0.2, 0}, rs = {0.4, 0, 0.8}, re = {1.4, 0, 0}})); H.castFace(k4, "laugh", {x = 1}) end
  local cam = c + V3(-1.5 + 1.2 * lt, 14 - 2.2 * lt / dur, 5.0)
  return look(cam, c + V3(3.5, 0, 0.2)), 58
end, {focus = 13})

-- ===== 1112: "The king's own law says no kid may" -- crane down the law board to kids drawing tiny mice under it =====
mk(1112, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Kid1", "Kid3", "Kid5"})
  local LB = CF(SQ + V3(-22, 0, -10))
  local face = LB * CF(0, 9.5, 0.33) * ANG(0, pi, 0)
  local D = H.drawing("lawcat", "cat", face * CF(0.2, -0.6, 0), 1.35, {w = 0.3, col = C(70, 46, 34), mat = Enum.Material.SmoothPlastic, seed = 2})
  X.setDrawing(D, {t = 0})
  -- the kids below: small and careful
  local spots = {{V3(-3.5, 0, 6.5), V3(-3.5, 0, 9.5)}, {V3(0.5, 0, 7.6), V3(0.8, 0, 10.5)}, {V3(4.6, 0, 6.2), V3(4.0, 0, 9.4)}}
  for i, nm in ipairs({"Kid1", "Kid3", "Kid5"}) do
    local k = act(S, nm)
    if k then local p = LB.Position + spots[i][1]; H.place(k, p, LB.Position + spots[i][2]); pose(k, P.drawLow); H.castFace(k, "smile") end
  end
  for i = 1, 3 do
    local m = H.drawing("mouse" .. i, "mouse", CF(LB.Position + V3(-4 + i * 3.6, 0.36, 9.2 + (i % 2) * 0.8)) * ANG(rad(90), 0, 0) * ANG(0, 0, rad(i * 40)), 0.55, {w = 0.16, seed = i})
    X.setDrawing(m, {t = tt + i, move = CF(sm(0.3, 1, lt / dur) * (1.5 + i * 0.4), 0, 0)})
  end
  local fl = H.drawing("lawflower", "flower", CF(LB.Position + V3(6.5, 0.36, 8)) * ANG(rad(90), 0, 0), 0.8, {w = 0.16, seed = 9}); X.setDrawing(fl, {t = tt})
  local u = sm(0, 1, lt / dur)
  local cam = LB.Position + V3(1.5, lerp(11.5, 5.5, u), lerp(14, 19, u))
  local aim = LB.Position + V3(0.5, lerp(9.5, 1.5, u), lerp(0.5, 8, u))
  return look(cam, aim), 58
end, {focus = 14})

-- ===== 1113: "draw anything bigger than a cat." -- a chalk dog (bigger than the real cat beside it) wags; the cat hisses =====
mk(1113, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Kid3", "Guard1", "Cat"})
  local F = wallFace("DoodleWall")
  local R, N = F.RightVector, F.LookVector
  local dogAt = F * CF(2, 2.5, 0)
  local D = H.drawing("dog", "dog", dogAt, 1.05, {w = 0.26, seed = 5})
  X.setDrawing(D, {t = tt, wag = 1})
  local catM = act(S, "Cat")
  if catM then
    local cp = F.Position + R * -2.6 + N * 0.9
    catM:PivotTo(CFrame.lookAt(cp, cp + R * 3) * CF(0, 0, 0) * ANG(0, 0, 0))
    local cf0, sz = catM:GetBoundingBox(); catM:PivotTo(catM:GetPivot() + V3(0, F.Position.Y - (cf0.Y - sz.Y / 2), 0))
  end
  local kid = act(S, "Kid3")
  if kid then local p = F.Position + R * 0.5 + N * 4.2; H.place(kid, p, F.Position + R * 0.5); pose(kid, add(P.drawLow, {neck = {0.6 * sm(0.4, 0.9, lt / dur), -0.4, 0}})); H.castFace(kid, "scared", {x = sm(0.3, 0.8, lt / dur)}) end
  local g = act(S, "Guard1")
  if g then local p = F.Position + R * 6 + N * 8.5; H.place(g, p, F.Position + R * 0.5 + N * 2); pose(g, P.carry); H.castFace(g, "angry") end
  local cam = F.Position + R * -7.5 + N * 5.2 + UP * 1.5
  return look(cam + R * 0.6 * lt, F.Position + R * 1.0 + UP * 2.2 + N * 1.0), 60
end, {focus = 7, init = function(S) end})

-- ===== the horse wall (1114, 1115) =====
local function horse(S, tt, rear, wash)
  local F = wallFace("HorseWall")
  local D = H.drawing("horse", "horse", F * CF(0, 6.2, 0), 1.55, {w = 0.34, seed = 11})
  X.setDrawing(D, {t = tt, rear = rear, wash = wash})
  return F
end
-- two guards throw buckets: water slugs from their buckets to the horse (u 0..1)
local function throwWater(S, F, g, i, u0, lt)
  local w = H.ensure("Water" .. i, function(f) return X.water(f, "Slug") end)
  local sp = H.ensure("Splash" .. i, function(f) return X.splashEmitter(f, "Splash") end)
  if not g then return end
  local b = g:FindFirstChild("Bucket", true); local from = b and b:GetPivot().Position + V3(0, 1.4, 0) or g:GetPivot().Position + V3(0, 3, 0)
  local to = F.Position + F.RightVector * (i == 1 and -1.5 or 1.5) + V3(0, 5.5 + i, 0) + F.LookVector * 0.3
  local u = clamp((lt - u0) / 0.42, 0, 1.1)
  X.setWater(w, from, to, u, 1.5, 2.5)
  local key = "_hit" .. i
  if u >= 1 and not S[key] then S[key] = true; sp.Position = to; X.emit(sp, 60) end
end
mk(1114, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Guard1", "Guard2", "Kid7", "Kid6"})
  local F = horse(S, tt, 0.6 + 0.4 * sin(tt * 2.5), sm(0.75, 1.7, lt) * 0.3)
  local R, N = F.RightVector, F.LookVector
  for i, nm in ipairs({"Guard1", "Guard2"}) do
    local g = act(S, nm)
    if g then
      local p = F.Position + R * (i == 1 and -4.5 or 4.0) + N * 7.5
      H.place(g, p, F.Position + R * (i == 1 and -1 or 1) + V3(0, 0, 0))
      local u0 = (i == 1) and 0.25 or 0.5
      pose(g, mix(P.throwBack, P.throwFwd, sm(u0 - 0.15, u0 + 0.12, lt)))
      H.castFace(g, "angry")
      throwWater(S, F, g, i, u0, lt)
    end
  end
  for i, nm in ipairs({"Kid7", "Kid6"}) do
    local k = act(S, nm)
    if k then local p = F.Position + R * (i == 1 and -11.5 or -9.5) + N * (7 + i * 1.5); H.place(k, p, F.Position); pose(k, P.gasp); H.castFace(k, "scared", {x = 1}) end
  end
  local cam = F.Position + R * -6 + N * 24 + UP * 5
  return look(cam + R * 1.5 * (lt / dur), F.Position + N * 3 + R * -1 + UP * 5), 60
end, {focus = 15, init = function(S) H.clearDrawings() end})
H.SLOWMO[1114] = {k = 0.8}
mk(1115, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Guard1", "Guard2", "Kid6"})
  local wash = 0.25 + 0.75 * sm(0, dur * 0.9, lt)
  local F = horse(S, tt, 0.3 * (1 - wash), wash)
  local R, N = F.RightVector, F.LookVector
  local pd = H.ensure("Puddle", function(f) return X.puddle(f, "Puddle", CF(F.Position + N * 2.2 + V3(0, 0.05, 0)), 6) end)
  X.setPuddle(pd, sm(0.1, 1, wash))
  for i, nm in ipairs({"Guard1", "Guard2"}) do
    local g = act(S, nm)
    if g then local p = F.Position + R * (i == 1 and -5 or 5) + N * 6.5; H.place(g, p, F.Position + N * 20); pose(g, P.smug); H.castFace(g, "proud") end
  end
  local k = act(S, "Kid6")
  if k then local p = F.Position + R * -1.0 + N * 9; H.place(k, p, F.Position); pose(k, {neck = {-0.3, 0, 0}, rs = {0.1, 0, 0.1}, ls = {0.1, 0, -0.1}}); H.castFace(k, "sad", {x = 1}) end
  local cam = F.Position + N * 5.5 + R * 2.5 + UP * 0.8
  return look(cam, F.Position + UP * lerp(6.5, 3.5, lt / dur)), 66
end, {focus = 6})

-- ===== 1120: "Only the prince is allowed to draw big," -- gold strokes across the paving, seen from high overhead =====
mk(1120, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Prince"})
  local c = SQ + V3(10, 0.37, -20)
  local base = CF(c) * ANG(rad(90), 0, 0) * ANG(0, 0, rad(15))
  local D = H.drawing("lionOutline", "lionOutline", base, 1.45, {w = 0.55, col = X.GOLD, seed = 3, mat = Enum.Material.Sand})
  local rev = lerp(0.35, 1, sm(0, dur, lt))
  X.setDrawing(D, {t = tt, reveal = rev})
  -- the prince walks along the leading tip (approximate: across the outline) with his arm down drawing
  local pr = act(S, "Prince")
  if pr then
    local a = lerp(0.2, 2.8, lt / dur)
    local tip = (base * CF(cos(a * 1.6) * 8.5 * 1.45, sin(a * 1.6) * 3.8 * 1.45, 0)).Position
    H.place(pr, tip + V3(1.2, 0, 1.2), tip + V3(4, 0, -2))
    pose(pr, add(P.drawLow, {neck = {0.2, 0, 0}}))
    H.castFace(pr, "proud")
  end
  local cam = c + V3(4 + 3 * (lt / dur), 46, 14)
  return look(cam, c + V3(0, 0, 0)), 62
end, {focus = 40})
return L
