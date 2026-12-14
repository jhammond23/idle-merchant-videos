-- ReplicatedStorage.ShotLib_CL2 (Claude, 12-14): "I DREW LEGS ON THE CASTLE" castle shots, part 1: frame 0, the drawing, the rise,
-- the king, the stick-it, the sister's chalk, the sit.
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
local function wcAtt(m, n) local a = m and m:FindFirstChild(n, true); return a and a.WorldPosition end
L.wcAtt = wcAtt

-- the king leaning out of his window (window attachment); o.pose spec, o.face expression, o.talk
local function kingAtWindow(S, m, o)
  o = o or {}
  local k = act(S, "King"); if not (k and m) then return end
  local wa = m:FindFirstChild("KingWindow", true)
  if not wa then return end
  if not m:GetAttribute("B3Win") then          -- b3: a stone arch with a thin gold keystone, a low sill, no toy-brick railings
    m:SetAttribute("B3Win", true)
    local stone = Color3.fromRGB(206, 192, 168)
    local gi = 0
    for _, d in ipairs(m:GetDescendants()) do
      if d:IsA("BasePart") then
        if d.Name == "BalconyRail" or d.Name == "BalconyPost" then d.Transparency = 1
        elseif d.Name == "KingWinGold" then gi += 1; if gi ~= 4 then d.Color = stone; d.Material = Enum.Material.Slate end
        elseif d.Name == "Balcony" then d.Color = stone; d.Material = Enum.Material.Slate end
      end
    end
  end
  local wcf = wa.WorldCFrame
  local out = m:GetPivot().LookVector
  local p = wcf.Position - out * (o.back or 0.4) + UP * 0.05          -- feet on the balcony (the attachment is its top)
  H.place(k, p, p + out * 10)
  local tt = _G.CLT or 0
  local pd = o.still and 0 or 1                -- b3: he pounds the sill and bobs (the crown bounces with the head)
  local hit = math.abs(sin(tt * 7.5))
  pose(k, add(o.pose or P.leanOut, {waist = {0.08 * hit * pd, 0, 0}, neck = {0.1 * hit * pd, 0.12 * sin(tt * 3.1) * pd, 0}, le = {0.5 * hit * pd, 0, 0}, ls = {0.25 * hit * pd, 0, 0}}))
  if o.talk then H.talk(k, "King", o.face or "angry", {expr2 = "rage", gain = 1.15}) else H.castFace(k, o.face or "angry", {x = o.x or 1}) end
  return k
end
L.kingAtWindow = kingAtWindow

-- ===== 1101 FRAME 0 (b3 v3): low beside the grinning kid; the castle's front-left leg plants in the street ~30 studs behind him
-- (dust ring, flakes, camera thump at lt ~0.6), the body high above, the king shaking his fist in the window =====
mk(1101, "cl_f0", function(lt, dur, S, tt)
  H.park(S, {"Hero", "King"})
  local wc = H.wc()
  local hp = SQ + V3(knob(5, 2), 0, knob(6, 150))
  local camP = hp + V3(knob(7, 0.7), knob(8, 1.5), knob(9, 9.5))
  local fwd = V3(knob(1, 0.05), 0, -1).Unit
  local rgt = fwd:Cross(UP)
  local footT = camP + fwd * knob(2, 52) + rgt * knob(3, 20)
  footT = V3(footT.X, SQ.Y, footT.Z)
  if not S._f0 and wc then
    local r0 = CF(footT) * ANG(0, rad(knob(4, 180)), 0)
    local m0 = H.castlePose(r0, {draw = 1, stand = 1, sit = 0, walk = 0, t = tt})
    local ok, ff = pcall(wc.footfalls, m0, 0, 140)
    local pick
    if ok and ff then for _, f in ipairs(ff) do if f.leg == 1 and f.d > 20 then pick = f; break end end end
    local off = pick and ((footT - pick.cf.Position) * V3(1, 0, 1)) or V3()
    S._f0 = {root = r0 + off, dT = pick and pick.d or 30}
  end
  local f0 = S._f0 or {root = CF(footT), dT = 30}
  local tP, spd = knob(10, 0.6), knob(11, 12)
  local fn = function(t) return math.max(0, f0.dT + spd * (t - tP)) end
  local m = H.castlePose(f0.root, {draw = 1, stand = 1, sit = 0, walk = fn(tt), t = tt, eyes = 1, wag = 0.8, dust = 1, mood = "happy"})
  if wc and m then pcall(wc.fx, m, fn, tt, {t0 = -1.5}) end
  kingAtWindow(S, m, {face = "angry", pose = add(P.shoutFist, {rs = {0.35 * sin(tt * 13), 0, 0.3 * sin(tt * 13 + 0.7)}, re = {0.5 * sin(tt * 13 + 1.4), 0, 0}})})
  local L3 = RS:FindFirstChild("ShotLib_CL3") and require(RS.ShotLib_CL3:Clone())
  if L3 then L3.townRest() end
  H.crowd("Main", tt, "gasp", {lookAt = footT + V3(0, 60, 0)})
  local h = act(S, "Hero")
  if h then
    local toCam = V3(camP.X - hp.X, 0, camP.Z - hp.Z).Unit
    local faceDir = (CFrame.fromAxisAngle(UP, rad(knob(14, 40))) * toCam)
    H.place(h, hp, hp + faceDir * 10)
    pose(h, add(P.chalkUp, {neck = {0.12, rad(knob(15, -10)), 0}}))
    H.heroFace(h, "joy", {look = Vector2.new(-0.45, 0.1)})
  end
  local pitch = rad(knob(12, 33))
  local cam = camP + fwd * (lt * 1.1)
  local aim = cam + (fwd * math.cos(pitch) + UP * math.sin(pitch)) * 100 + rgt * knob(16, 10)
  local th = lt - tP
  if th > 0 then local a = 0.32 * math.exp(-th * 7); cam = cam + V3(sin(tt * 53) * a, sin(tt * 71) * a, 0) end
  local fl = H.ensure("F0Flecks", function(fo) local a = X.flecks(fo, "Flecks", CF(), V3(14, 1, 14), 40); return a end)
  fl.CFrame = CF(cam + V3(0, 9, -6))
  return look(cam, aim), knob(13, 90)
end, {focus = 7, far = 0.04, focusR = 600})

-- b3: where leg i's chalk line is drawn on its corner tower (world point on the tower face, outward normal, tangent)
local function lineSpot(m, i)
  local sx = (i == 2 or i == 4) and 1 or -1
  local sz = (i <= 2) and -1 or 1
  local c = V3(sx * 44, 0, sz * 32); local n = V3(sx, 0, sz).Unit
  local pv = m and m:GetPivot() or HOME
  local p = pv * (c + n * 13.0)
  local nw = pv:VectorToWorldSpace(n)
  return p, nw, nw:Cross(UP)
end
L.lineSpot = lineSpot
-- the kid crouched at line i drawing (stroke on), head turned toward the camera side; returns the camera framing it close
local function atLine(S, m, i, lt, o)
  o = o or {}
  local p, nw, tw = lineSpot(m, i)
  local sg = ((o.side or 6) >= 0) and 1 or -1
  local cam = p + nw * (o.out or 1.0) - tw * math.abs(o.side or 6) * sg + UP * (o.up or 2.6)
  local h = act(S, "Hero")
  local hp = p + nw * 2.4 + tw * 0.9 * sg
  if h then
    H.place(h, hp, p + tw * 0.3 * sg)
    pose(h, add(o.pose or P.point, {rs = {0.25 * sin(lt * 11) - 0.35, 0, 0}, neck = {o.lift or 0.15, rad(-25 * sg), 0}}))
    H.heroFace(h, o.face or "focus", {look = Vector2.new(0.4 * sg, 0)})
  end
  return look(cam, p + nw * 2.0 + UP * (o.aimY or 2.8) + tw * 0.4 * sg), hp
end

-- ===== b4 THE FOUR LINES (1104-1106): four fat white chalk strokes on the cream plinth at the foot of the front wall (between the
-- gate and the front-left tower, sunny south face). The kid crouches on the tower side facing along the wall; his chalk tip is kept
-- on the growing stroke end by feedback (body slides along the wall, arm pitch). Stroke 1 is nearest the camera, stroke 4 nearest him.
local FL = {dx = 0.8, w = 0.34, n = 8}
local function flGeo()
  local pl = K.O.plat
  local face = pl.Z + 33.8 + 0.06
  return function(i) return pl.X + 22.45 + (i - 1) * FL.dx end, pl.Y + 2.72, pl.Y + 0.28, face, pl.Y
end
L.flGeo = flGeo
-- st[i] = {u = drawn 0..1 (top down), wr = wriggle 0..1, sw = swell 0..1}; returns the world point of the active stroke end
local function fourLines(S, st, tt)
  local xs, yT, yB, zf = flGeo()
  local F = S._flF
  if not (F and F.Parent) then
    F = K.folder("B4Lines", X.sub("Shot")); S._flF = F; S._flP = {}
    local wh = Color3.fromRGB(255, 255, 255)
    for i = 1, 4 do
      S._flP[i] = {}
      for j = 1, FL.n do
        local c = K.part(F, "L" .. i .. "_" .. j, V3(FL.w, 0.4, 0.06), CF(), wh, Enum.Material.SmoothPlastic); c.CastShadow = false
        local d = K.part(F, "J" .. i .. "_" .. j, V3(0.06, FL.w, FL.w), CF(), wh, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder); d.CastShadow = false
        S._flP[i][j] = {c, d}
      end
      local d0 = K.part(F, "J" .. i .. "_0", V3(0.06, FL.w, FL.w), CF(), wh, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder); d0.CastShadow = false
      S._flP[i][0] = {nil, d0}
    end
  end
  local Lh = yT - yB
  for i = 1, 4 do
    local s = st[i] or {}
    local u = clamp(s.u or 0, 0, 1); local wr = s.wr or 0; local sw = s.sw or 0
    local x0 = xs(i)
    local yEnd = yT - u * Lh
    local function at(y)
      local k = (yT - y) / Lh
      local wx = wr * 0.42 * sin(k * 7.5 - tt * 11 + i) * (0.35 + 0.65 * k)
      local wz = sw * 0.3 * sin(math.pi * clamp(k, 0, 1))
      return V3(x0 + wx, y, zf + 0.04 + wz)
    end
    local w = FL.w * (1 + 0.6 * sw)
    local d0 = S._flP[i][0][2]
    if u <= 0.001 then d0.Transparency = 1 else d0.Transparency = 0; d0.Size = V3(0.06 + 0.12 * sw, w * 1.08, w * 1.08); d0.CFrame = CF(at(yT)) * ANG(0, -pi / 2, 0) end
    for j = 1, FL.n do
      local c, d = S._flP[i][j][1], S._flP[i][j][2]
      local ya = yT - (j - 1) * Lh / FL.n
      local yb = yT - j * Lh / FL.n
      if u <= 0.001 or ya <= yEnd + 0.01 then c.Transparency = 1; d.Transparency = 1
      else
        yb = math.max(yb, yEnd)
        local pa, pb = at(ya), at(yb)
        local mid = (pa + pb) / 2; local len = (pa - pb).Magnitude
        local cf = CFrame.lookAt(mid, mid + V3(0, 0, 1), (pa - pb).Unit)
        c.Size = V3(w, len, 0.06 + 0.12 * sw); c.CFrame = cf; c.Transparency = 0
        d.Size = V3(0.06 + 0.12 * sw, w, w); d.CFrame = CF(pb) * ANG(0, -pi / 2, 0); d.Transparency = 0
      end
    end
  end
  return xs, yT, yB, zf
end
L.fourLines = fourLines
-- the crouching kid drawing; target = world point for the chalk tip (nil = no drawing: o.pose); returns the head position
local function flKid(S, target, lt, o)
  o = o or {}
  local h = act(S, "Hero"); if not h then return end
  local xs, yT, yB, zf, gy = flGeo()
  local base = o.base or V3(xs(o.bi or o.i or 1) + 1.45, gy - 0.9, zf + 1.05)
  S._off = S._off or V3(); S._rx = S._rx or 0
  local c = h:FindFirstChild("HeldChalk", true); local rh = h:FindFirstChild("RightHandSkin", true) or h:FindFirstChild("RightHand", true)
  if target and c and rh then
    local e1, e2 = c.CFrame * V3(c.Size.X / 2, 0, 0), c.CFrame * V3(-c.Size.X / 2, 0, 0)
    local tip = ((e1 - rh.Position).Magnitude > (e2 - rh.Position).Magnitude) and e1 or e2
    local e = target - tip
    local off = S._off + V3(e.X, 0, e.Z) * 0.65
    if off.Magnitude > 2.6 then off = off.Unit * 2.6 end
    S._off = off
    S._rx = clamp(S._rx + e.Y * 0.5, -1.15, 1.5)   -- additive on drawLow rs 1.25
  end
  local pos = base + S._off
  local faceTo = pos + (o.dir or V3(-1, 0, -0.32)) * 10
  H.place(h, pos, faceTo)
  local arm = target and {rs = {S._rx, 0, o.rz or 0.25}, re = {0.25, 0, 0}} or {}
  pose(h, add(add(o.pose or P.drawLow, arm), {neck = {o.lift or -0.1, o.yaw or 0, 0}}))
  H.heroFace(h, o.face or "focus", {look = o.look or Vector2.new(0, -0.2)})
  local hd = h:FindFirstChild("Head"); return hd and hd.Position
end
L.flKid = flKid
local function flCast(S, tt) return H.castlePose(HOME, {draw = 0, stand = 0, walk = 0, sit = 0, t = tt, eyes = 0, awake = 0, wag = 0.1, dust = 0, bridge = 0, tip = 0, wobble = 0}) end

-- ===== 1104: "I drew legs on the king's castle." -- b4: already craning down the castle's sunny front to the kid's chalk at the foot
-- of the wall; stroke one (fat, white) is drawn top-down under his hand as the camera lands beside it =====
mk(1104, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  flCast(S, tt)
  local u1 = clamp((lt - 0.6) / 1.2, 0, 1)
  local xs, yT, yB, zf = fourLines(S, {{u = u1}}, tt)
  local tgt = V3(xs(1), yT - u1 * (yT - yB) + ((u1 <= 0) and 0.1 or 0), zf + 0.14)
  flKid(S, tgt, lt, {i = 1, bi = 0.6 + 0.4 * u1, face = "grin", yaw = 0.25})
  local sc = V3(xs(1) - 0.9, yB + 1.05, zf)
  local camE = sc + V3(-3.9, 0.9, 5.9)
  local u = sm(-0.35, 1.15, lt)
  local cam = camE + V3(-6, 38, 70) * (1 - u) ^ 1.3
  local aim = lerp(K.O.plat + V3(14, 30, 30), sc + V3(0.9, -0.2, 0), u)
  return look(cam, aim), lerp(62, 50, u)
end, {focus = function(lt, dur) return lerp(70, 6, sm(-0.35, 1.15, lt)) end})

-- ===== 1105: "All it took was four white" -- b4: beside the strokes, the kid's chalk snaps down strokes two, three and four =====
mk(1105, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  flCast(S, tt)
  local u2, u3, u4 = clamp((lt + 0.12) / 0.34, 0, 1), clamp((lt - 0.32) / 0.34, 0, 1), clamp((lt - 0.76) / 0.34, 0, 1)
  local xs, yT, yB, zf = fourLines(S, {{u = 1}, {u = u2}, {u = u3}, {u = u4}}, tt)
  local i, u = 2, u2
  if u2 >= 1 then i, u = 3, u3 end
  if u3 >= 1 then i, u = 4, u4 end
  local tgt = V3(xs(i), yT - u * (yT - yB) + ((u <= 0) and 0.1 or 0), zf + 0.14)
  local done = u4 >= 1
  flKid(S, (not done) and tgt or nil, lt, {i = i, bi = done and 4 or (i - 1 + u), face = done and "grin" or "focus", yaw = done and 0.45 or 0.2, lift = done and 0.1 or -0.1,
    pose = done and add(P.drawLow, {rs = {1.0, 0, 0.3}, re = {-0.1, 0, 0}}) or nil})
  local sc = V3(xs(2.5), yB + 1.05, zf)
  local cam = sc + V3(-4.4 - 0.5 * lt, 1.0, 6.6)
  return look(cam, sc + V3(1.0, -0.35, 0)), 54
end, {focus = 6})

-- ===== 1106: "lines at the bottom of the wall." -- b4: four white strokes side by side, the kid grinning at us; the fourth stroke
-- starts to wriggle and swell off the wall (push in) =====
mk(1106, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  flCast(S, tt)
  local wr, sw = sm(0.55, 1.35, lt), sm(0.8, 1.7, lt)
  local xs, yT, yB, zf = fourLines(S, {{u = 1}, {u = 1}, {u = 1}, {u = 1, wr = wr, sw = sw}}, tt)
  local look4 = sm(0.75, 1.05, lt)
  flKid(S, nil, lt, {i = 4, face = (look4 > 0.5) and "joy" or "grin", yaw = lerp(0.5, -0.1, look4), lift = lerp(0.15, -0.05, look4),
    pose = add(P.drawLow, {rs = {1.1 + 0.15 * sin(tt * 9), 0, 0.3}, re = {-0.1, 0, 0}})})
  local sc = V3(xs(2.5), yB + 1.1, zf)
  local pu = sm(0.3, 1.7, lt)
  local cam = sc + V3(lerp(-3.4, -2.6, pu), lerp(1.2, 0.9, pu), lerp(7.6, 5.8, pu))
  return look(cam, lerp(sc + V3(1.1, -0.4, 0), V3(xs(4) + 0.4, yB + 0.8, zf), pu)), 56
end, {focus = 6})

-- ===== 1108: "and the whole castle stood up," -- extreme low from behind the kid on the moat bank: the castle rises past the frame =====
H.SLOWMO[1108] = {k = 0.75, at = 11.4}
mk(1108, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local st = sm(T.rise - 0.05, T.rise + 1.9, tt)
  local m = H.castlePose(HOME, {draw = 1, stand = st, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.3, dust = 1, bridge = 0, tip = 0, wobble = 0})
  local h = act(S, "Hero")
  local hp = K.O.plat + V3(-18, 0, 96)
  if h then H.place(h, hp, K.O.plat + V3(0, 0, 0)); pose(h, add(P.gasp, {neck = {0.9, 0, 0}})); H.heroFace(h, "shock", {look = Vector2.new(0, 0.9)}) end
  local u = lt / dur
  local cam = hp + V3(lerp(-3, -5, u), lerp(1.2, 2.2, u), lerp(5, 9, u))
  local aim = hp + V3(14, lerp(28, 60, u), -60)
  return look(cam, aim), lerp(78, 88, u), 0.004 * (1 - u)
end, {focus = 8, far = 0.05, focusR = 500})

-- ===== 1109: "as tall as a hill." -- side extreme wide: the standing castle beside the round hill =====
mk(1109, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.4, dust = 1, bridge = 0, tip = 0, wobble = 0})
  local h = act(S, "Hero")
  local hp = K.O.plat + V3(-30, 0, 70)
  if h then H.place(h, hp, K.O.plat); pose(h, add(P.gasp, {neck = {0.9, 0, 0}})); H.heroFace(h, "shock") end
  local cam = K.O.plat + V3(380, lerp(40, 70, lt / dur), 330)
  return look(cam, K.O.plat + V3(-200, 95, -40)), 40
end, {focus = 500, far = 0})

-- ===== 1110: "The king leaned out of his window" -- outside at window height, the town tiny below =====
mk(1110, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.3, dust = 1, bridge = 0, tip = 0, wobble = 0})
  local lean = sm(0, 0.5, lt)
  local k = kingAtWindow(S, m, {face = "shock", pose = mix({waist = {0, 0, 0}}, P.leanOut, lean), back = lerp(1.6, 0.4, lean)})
  local wa = wcAtt(m, "KingWindow") or (K.O.plat + V3(0, 160, 35))
  local out = m and m:GetPivot().LookVector or V3(0, 0, 1)
  local right = out:Cross(UP)
  local cam = wa + out * 11 - right * 6 + UP * 2.5
  return look(cam + out * (-1.5 * lt / dur), wa + UP * 2.5 + out * 1.0), 58
end, {focus = 11})

-- ===== 1111: "and shouted, 'Put my castle down!'" -- low from below the window looking up: he shouts and his crown slips =====
mk(1111, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.2, dust = 1, bridge = 0, tip = 0, wobble = 0, lookY = 0.4})
  kingAtWindow(S, m, {face = "angry", pose = P.shoutFist, talk = true})
  local wa = wcAtt(m, "KingWindow") or (K.O.plat + V3(0, 160, 35))
  local out = m and m:GetPivot().LookVector or V3(0, 0, 1)
  local right = out:Cross(UP)
  local cam = wa + out * 17 + right * 5 - UP * 3
  return look(cam, wa + out * 0.8 + UP * 4.6), lerp(34, 30, lt / dur)
end, {focus = 10})

-- ===== 1116: "So I called up to him," -- b4: wide from the square behind the kid (small, hands cupped, calling up); the standing castle
-- towers over him and the king is a tiny figure at his window far above: the scale between them. Slow push. =====
mk(1116, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero", "King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.3, dust = 1, bridge = 0, tip = 0, wobble = 0, lookY = -0.6})
  kingAtWindow(S, m, {face = "angry", pose = add(P.shoutFist, {rs = {0.35 * sin(tt * 12), 0, 0}})})
  local wa = wcAtt(m, "KingWindow") or (K.O.plat + V3(0, 160, 35))
  local h = act(S, "Hero")
  local hp = SQ + V3(knob(1, -4), 0, knob(2, 4))
  local toC = ((wa - hp) * V3(1, 0, 1)).Unit
  local rt = toC:Cross(UP)
  if h then H.place(h, hp, hp + toC * 10); pose(h, add(P.cupHands, {neck = {0.75, 0, 0}, waist = {0.12 * sin(tt * 9), 0, 0}})); H.heroFace(h, "grinTalk", {talk = "Hero"}) end
  H.crowd("Square", tt, "gasp", {lookAt = wa})
  local cam = hp - toC * knob(3, 17) + rt * knob(4, 7) + UP * knob(5, 1.6) + toC * (1.6 * lt)
  local dK = ((hp + UP * 2.2) - cam).Unit
  local dW = ((wa + UP * 2.5) - cam).Unit
  local ang = math.deg(math.acos(clamp(dK:Dot(dW), -1, 1)))
  local aim = cam + (dK * 0.5 + dW * 0.5).Unit * 50
  return look(cam, aim), clamp(ang / 0.74, 40, 80)
end, {focus = 18, far = 0.02, focusR = 400})

-- ===== 1117: THE STICK-IT "Four lines, Your Majesty." -- low medium-close: four fingers raised, grin, a chalk foot beside him =====
mk(1117, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.3, dust = 1, bridge = 0, tip = 0, wobble = 0})
  local f1 = wcAtt(m, "Foot1") or (K.O.plat + V3(55, 0, 41))
  local h = act(S, "Hero")
  local hp = f1 + V3(-7, 0, 9)
  local camD = V3(-1.6, 0, 7.6)
  if h then
    H.place(h, hp, hp + camD + V3(0, 0, 0))
    pose(h, add(P.fourUp, {neck = {0.12, 0, 0}}))
    H.heroFace(h, "grinTalk", {talk = "Hero"})
  end
  local push = 0.05 * lt / dur
  local cam = hp + camD * (1 - push) + V3(0, 2.2, 0)
  return look(cam, hp + V3(0.3, 4.0, 0) + V3(0, 0, -1)), 54
end, {focus = 5.5})

-- ===== 1118: "Smaller than a cat." -- the king's face goes beet red, the crown slides over one eye =====
mk(1118, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.2, dust = 1, bridge = 0, tip = 0, wobble = 0})
  local k = kingAtWindow(S, m, {face = "shock", pose = P.leanOut})
  if k then
    local hd = k:FindFirstChild("Head"); if hd then hd.Color = C(236, 140, 118):Lerp(C(214, 60, 56), sm(0.1, 0.9, lt / dur)) end
  end
  local wa = wcAtt(m, "KingWindow") or (K.O.plat + V3(0, 160, 35))
  local out = m and m:GetPivot().LookVector or V3(0, 0, 1)
  local cam = wa + out * 7.5 + UP * 4.2
  return look(cam - out * 0.6 * lt / dur, wa + out * 0.9 + UP * 4.4), 40
end, {focus = 7})

-- ===== 1119: "My little sister dropped her chalk." -- she stands at the front of the crowd, mouth open; her chalk falls =====
mk(1119, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Sister", "Kid1", "Kid4"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.3, dust = 1, bridge = 0, tip = 0, wobble = 0})
  local sp = K.O.plat + V3(-22, 0, 104)
  local s = act(S, "Sister")
  if s then
    H.place(s, sp, sp + V3(10, 0, -2))
    pose(s, add(P.gasp, {neck = {0.3, 0, 0}, rs = {0.25, 0, 0.2}, re = {0.2, 0, 0}}))
    H.castFace(s, "surprised", {x = 1})
    local ch = s:FindFirstChild("HeldChalk")
    if ch then
      local u = sm(0.35, 1.0, lt / dur)
      local hand = s:FindFirstChild("RightHand")
      if hand and u > 0 then
        for _, w in ipairs(ch:GetChildren()) do if w:IsA("WeldConstraint") then w:Destroy() end end
        ch.Anchored = true
        local p0 = hand.Position + V3(0, -0.6, 0)
        local y = lerp(p0.Y, sp.Y + 0.15, u * u)
        ch.CFrame = CF(V3(p0.X + 0.3 * u, y, p0.Z + 0.2 * u)) * ANG(0, 0.4, rad(90) * (1 - u) + rad(12) * u)
      end
    end
  end
  for i, nm in ipairs({"Kid1", "Kid4"}) do local k = act(S, nm); if k then local p = sp + V3(i == 1 and -4.5 or 5.5, 0, -2.5 - i); H.place(k, p, p + V3(0, 0, -10)); pose(k, add(P.gasp, {neck = {0.8, 0, 0}})); H.castFace(k, "surprised", {x = 1}) end end
  local cam = sp + V3(4.6, 2.3, 1.6)                       -- b3: centred on her, ground in frame so the chalk drop reads
  return look(cam + V3(-0.35 * lt, 0, -0.15 * lt), sp + V3(0.2, 2.5, -0.3)), 64
end, {focus = 8, far = 0.05})

-- ===== 1128-1130: the whistle and the sit (hero on the moat bank beside the castle's front-right foot) =====
local SITHP = K.O.plat + V3(-30, 0, 118)
mk(1128, "cl_noon", function(lt, dur, S, tt)
  H.crowdHide("Moat", true)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.2, dust = 1, bridge = 0, tip = 0, wobble = 0})
  local h = act(S, "Hero")
  if h then H.place(h, SITHP, SITHP + V3(3, 0, 10)); pose(h, P.whistle); H.heroFace(h, "whistle") end
  local cam = SITHP + V3(4.5 - 0.5 * (lt + 0.2), 1.2 + 0.2 * lt, 6.5 - 0.8 * (lt + 0.2))
  return look(cam, SITHP + V3(-2, 7, -12)), 64
end, {focus = 7, far = 0.05})
mk(1129, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local sit = sm(T.sat - 0.55, T.sat + 0.9, tt)
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = sit, t = tt, eyes = 1, wag = 0.5, dust = 1, bridge = 0, tip = 0, wobble = 0})
  local h = act(S, "Hero")
  if h then H.place(h, SITHP, SITHP + V3(-30, 0, -40)); pose(h, add(P.handsBack, {neck = {0.5, 0, 0}})); H.heroFace(h, "grin", {look = Vector2.new(0, 0.7)}) end
  local cam = K.O.plat + V3(knob(1, -150), knob(2, 6), knob(3, 260)) * (1 - 0.05 * lt / dur)
  return look(cam, K.O.plat + V3(knob(4, 0), knob(5, 68), knob(6, 0))), knob(7, 54)
end, {focus = 300, far = 0})
mk(1130, "cl_noon", function(lt, dur, S, tt)
  H.crowdHide("Moat", true)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 1, t = tt, eyes = 1, wag = 1, dust = 1, bridge = sm(0, 0.5, lt), tip = 0, wobble = 0, brow = 1, blink = 0})
  local h = act(S, "Hero")
  if h then H.place(h, SITHP, SITHP + V3(-25, 0, -40)); pose(h, add(P.cheer, {neck = {0.5, 0, 0}})); H.heroFace(h, "joy", {look = Vector2.new(0, 0.8)}) end
  local cam = SITHP + V3(4 - 0.6 * (lt + 0.2), 2.5 - 0.3 * lt, 7 - 0.9 * (lt + 0.2))
  local eL, eR = wcAtt(m, "EyeL"), wcAtt(m, "EyeR")
  local face = (eL and eR) and ((eL + eR) / 2 + V3(0, -14, 0)) or (SITHP + V3(-14, 60, -70))
  return look(cam, face), 74
end, {focus = 8, far = 0.05})
return L
