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
  local wcf = wa.WorldCFrame
  local out = m:GetPivot().LookVector
  local p = wcf.Position - out * (o.back or 0.4) + UP * 0.05          -- feet on the balcony (the attachment is its top)
  H.place(k, p, p + out * 10)
  pose(k, o.pose or P.leanOut)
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
  local camP = hp + V3(knob(7, 1.6), knob(8, 1.5), knob(9, 5.6))
  local fwd = V3(knob(1, 0.05), 0, -1).Unit
  local rgt = fwd:Cross(UP)
  local footT = camP + fwd * knob(2, 52) + rgt * knob(3, 14)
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
  local pitch = rad(knob(12, 38))
  local cam = camP + fwd * (lt * 1.1)
  local aim = cam + (fwd * math.cos(pitch) + UP * math.sin(pitch)) * 100 + rgt * knob(16, 6)
  local th = lt - tP
  if th > 0 then local a = 0.32 * math.exp(-th * 7); cam = cam + V3(sin(tt * 53) * a, sin(tt * 71) * a, 0) end
  local fl = H.ensure("F0Flecks", function(fo) local a = X.flecks(fo, "Flecks", CF(), V3(14, 1, 14), 40); return a end)
  fl.CFrame = CF(cam + V3(0, 9, -6))
  return look(cam, aim), knob(13, 90)
end, {focus = 7, far = 0.04, focusR = 600})

-- ===== 1104: "I drew legs on the king's castle." -- crane down the castle's front to the kid at the wall's foot =====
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
  local sg = ((o.side or 3) >= 0) and 1 or -1
  local cam = p + nw * (o.out or 7) - tw * math.abs(o.side or 3) * sg + UP * (o.up or 2.4)
  local h = act(S, "Hero")
  local hp = p + nw * 1.5 + tw * 1.6 * sg
  if h then
    local fd = (nw * 0.65 - tw * 0.45 * sg).Unit
    H.place(h, hp - UP * (o.drop or 0.9), hp + fd * 10)
    pose(h, add(o.pose or P.drawLow, {rs = {0.35 * sin(lt * 11), 0, 0}, neck = {o.lift or 0.4, 0, 0}}))
    H.heroFace(h, o.face or "focus", {look = Vector2.new(0, 0.1)})
  end
  return look(cam, p + nw * 1.4 + UP * (o.aimY or 2.0) + tw * 0.8 * sg), hp
end

-- ===== 1104: "I drew legs on the king's castle." -- crane down the castle's front to the kid at the wall's foot =====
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
  local sg = ((o.side or 7) >= 0) and 1 or -1
  local cam = p + nw * (o.out or 5.5) - tw * math.abs(o.side or 7) * sg + UP * (o.up or 2.4)
  local h = act(S, "Hero")
  local hp = p + nw * 1.6 + tw * 1.5 * sg
  if h then
    local toCam = ((cam - hp) * V3(1, 0, 1)).Unit; local toLine = ((p - hp) * V3(1, 0, 1)).Unit
    local fd = (toCam * (o.mixC or 0.55) + toLine * (1 - (o.mixC or 0.55))).Unit
    H.place(h, hp, hp + fd * 10)
    pose(h, add(o.pose or P.drawLow, {rs = {0.35 * sin(lt * 11), 0, 0}, neck = {o.lift or 0.5, 0, 0}}))
    H.heroFace(h, o.face or "focus", {look = Vector2.new(0, 0.1)})
  end
  return look(cam, p + nw * 1.3 + UP * (o.aimY or 2.0) + tw * 0.5 * sg), hp
end

-- ===== 1104: "I drew legs on the king's castle." -- crane down the castle's front to the kid at the wall's foot =====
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
  local sg = ((o.side or 7) >= 0) and 1 or -1
  local h = act(S, "Hero")
  local hp = p + nw * 1.6 + tw * 1.5 * sg
  if h then
    H.place(h, hp, p + nw * 1.9 - tw * 4 * sg)
    pose(h, add(o.pose or P.drawLow, {rs = {0.35 * sin(lt * 11), 0, 0}, neck = {o.lift or 0.5, rad((o.turn or 20) * sg), 0}}))
    H.heroFace(h, o.face or "focus", {look = Vector2.new(-0.5 * sg, 0.1)})
  end
  local cam = p + nw * (o.out or 5.5) - tw * math.abs(o.side or 7) * sg + UP * (o.up or 2.4)
  return look(cam, p + nw * 1.3 + UP * (o.aimY or 2.0) + tw * 0.5 * sg), hp
end

-- ===== 1104: "I drew legs on the king's castle." -- crane down the castle's front to the kid at the wall's foot =====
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
  local sg = ((o.side or 2.5) >= 0) and 1 or -1
  local h = act(S, "Hero")
  local hp = p + nw * 2.0 + tw * 1.4 * sg
  if h then
    H.place(h, hp, p + nw * 0.6 - tw * 0.5 * sg)
    pose(h, add(o.pose or P.drawLow, {rs = {0.35 * sin(lt * 11), 0, 0}, neck = {o.lift or 0.5, rad((o.turn or 35) * -sg), 0}}))
    H.heroFace(h, o.face or "focus", {look = Vector2.new(-0.6 * sg, 0.1)})
  end
  local cam = p + nw * (o.out or 9) - tw * math.abs(o.side or 2.5) * sg + UP * (o.up or 2.4)
  return look(cam, p + nw * 1.8 + UP * (o.aimY or 2.2) + tw * 0.6 * sg), hp
end

-- ===== 1104: "I drew legs on the king's castle." -- crane down the castle's front to the kid at the wall's foot =====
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
  local h = act(S, "Hero")
  local hp = p + nw * 1.7 + tw * 1.3
  if h then
    H.place(h, hp, p - tw * 0.6)
    pose(h, add(o.pose or P.drawLow, {rs = {0.35 * sin(lt * 11), 0, 0}, neck = {o.lift or 0.5, rad(o.turn or 35), 0}}))
    H.heroFace(h, o.face or "focus", {look = Vector2.new(-0.6, 0.1)})
  end
  local cam = p + nw * (o.out or 7) - tw * (o.side or 5) + UP * (o.up or 2.2)
  return look(cam, p + nw * 1.2 + UP * (o.aimY or 2.0) + tw * 0.9), hp
end

-- ===== 1104: "I drew legs on the king's castle." -- crane down the castle's front to the kid drawing at the tower's foot =====
mk(1104, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 0.06 * sm(0.6, 1, lt / dur), stand = 0, sit = 0, walk = 0, t = tt, eyes = 0, wag = 0.2, dust = 0, bridge = 0, tip = 0, wobble = 0, awake = 0})
  local p, nw, tw = lineSpot(m, 1)
  local endCF, hp = atLine(S, m, 1, lt, {face = "grin", out = 9, side = 4, up = 2.8, aimY = 2.4})
  local u = sm(0, 1, lt / dur)
  local cam = endCF.Position + V3(lerp(-60, 0, u), lerp(120, 0, u), lerp(260, 0, u))
  local aim = lerp(K.O.plat + V3(10, 45, 0), p + UP * 2.4 + tw * 0.9, u)
  return look(cam, aim), lerp(60, 56, u)
end, {focus = function(lt, dur) return lerp(200, 8, sm(0, 1, lt / dur)) end})

-- ===== 1105: "All it took was four white" -- close beside the chalk: line one grows under his hand, his face in frame =====
mk(1105, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = lerp(0.04, 0.25, sm(0, 0.85, lt / dur)), stand = 0, walk = 0, sit = 0, t = tt, eyes = 0, awake = 0, wag = 0.1, dust = 0, bridge = 0, tip = 0, wobble = 0})
  local cf = atLine(S, m, 1, lt, {face = "focus", out = 7.5 - 1.5 * lt / dur, side = 3, up = 2.2})
  return cf, 50
end, {focus = 7})

-- ===== 1106: "lines at the bottom of the wall." -- three snap cuts: lines two, three, four; the fourth swells and wriggles =====
mk(1106, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local seg = (lt < 0.42) and 1 or ((lt < 0.84) and 2 or 3)
  local d = (seg == 1) and lerp(0.27, 0.5, lt / 0.42) or ((seg == 2) and lerp(0.52, 0.75, (lt - 0.42) / 0.42) or lerp(0.77, 1, sm(0.84, 1.15, lt)))
  local wr = (seg == 3) and sm(1.0, 1.4, lt) or 0
  local m = H.castlePose(HOME, {draw = d, stand = wr * (0.02 + 0.014 * sin(tt * 15)), walk = 0, sit = 0, t = tt, eyes = 0, awake = 0, wag = 0.1, dust = 0.3 * wr, bridge = 0, tip = 0, wobble = 0})
  local li = ({2, 3, 4})[seg]
  local cf
  if seg < 3 then
    cf = atLine(S, m, li, lt, {face = "focus", out = 7, side = (seg == 1) and 3 or -3, up = 2.2})
  else
    local u = sm(1.05, 1.5, lt)
    local p, nw, tw = lineSpot(m, li)
    local h = act(S, "Hero")
    local hp = p + nw * lerp(1.7, 4.5, u) + tw * 1.3
    if h then H.place(h, hp - UP * 0.9 * (1 - u), lerp(p, hp + nw * 10, u)); pose(h, mix(add(P.drawLow, {rs = {0.35 * sin(lt * 11), 0, 0}}), P.chalkUp, u)); H.heroFace(h, (u > 0.5) and "joy" or "focus", {look = Vector2.new(0, 0.2)}) end
    local cam = p + nw * 9.5 - tw * 2.5 + UP * 2.2
    cf = look(cam, p + nw * 2.5 + UP * 3.2)
  end
  return cf, (seg == 3) and 66 or 60
end, {focus = 5})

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

-- ===== 1116: "So I called up to him," -- worm's-eye between the legs up to the king's window =====
mk(1116, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero", "King"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.3, dust = 1, bridge = 0, tip = 0, wobble = 0, lookY = -0.8})
  kingAtWindow(S, m, {face = "angry", pose = P.point})
  local f1, f2 = wcAtt(m, "Foot1"), wcAtt(m, "Foot2")
  local mid = (f1 and f2) and (f1 + f2) / 2 or (K.O.plat + V3(0, 0, 41))
  local h = act(S, "Hero")
  local hp = mid + V3(4, 0, 16)
  if h then H.place(h, hp, hp + V3(0, 0, -10)); pose(h, P.cupHands); H.heroFace(h, "grin", {look = Vector2.new(0, 1)}) end
  local cam = hp + V3(-1.2, 0.8, 3.2)
  local wa = wcAtt(m, "KingWindow") or (K.O.plat + V3(0, 160, 35))
  return look(cam, lerp(hp + V3(0, 6, -4), wa, 0.85 + 0.15 * lt / dur)), 82
end, {focus = 6, far = 0.05})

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
    pose(s, add(P.gasp, {neck = {0.75, 0, 0}, rs = {0.25, 0, 0.2}, re = {0.2, 0, 0}}))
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
  local cam = sp + V3(6.0, 1.4, 3.0)
  return look(cam + V3(-0.4 * lt, 0, -0.3 * lt), sp + V3(0, 4.2, -2.5)), 66
end, {focus = 8, far = 0.05})

-- ===== 1128-1130: the whistle and the sit (hero on the moat bank beside the castle's front-right foot) =====
local SITHP = K.O.plat + V3(-30, 0, 118)
mk(1128, "cl_noon", function(lt, dur, S, tt)
  H.crowdHide("Moat", true)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = 0.2, dust = 1, bridge = 0, tip = 0, wobble = 0})
  local h = act(S, "Hero")
  if h then H.place(h, SITHP, SITHP + V3(3, 0, 10)); pose(h, P.whistle); H.heroFace(h, "whistle") end
  local cam = SITHP + V3(4.5, 1.2, 6.5)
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
  local cam = SITHP + V3(4, 2.5, 7)
  local eL, eR = wcAtt(m, "EyeL"), wcAtt(m, "EyeR")
  local face = (eL and eR) and ((eL + eR) / 2 + V3(0, -14, 0)) or (SITHP + V3(-14, 60, -70))
  return look(cam, face), 74
end, {focus = 8, far = 0.05})
return L
