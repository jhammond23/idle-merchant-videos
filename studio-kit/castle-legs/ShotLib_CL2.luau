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
  if o.talk then H.talk(k, "King", o.face or "angry") else H.castFace(k, o.face or "angry", {x = o.x or 1}) end
  return k
end
L.kingAtWindow = kingAtWindow

-- ===== 1101 FRAME 0: low beside the kid, chalk raised; the castle mid-step over the town, a leg lifting, the king tiny in his window =====
mk(1101, "cl_f0", function(lt, dur, S, tt)
  H.park(S, {"Hero", "King"})
  local root = CF(SQ + V3(knob(1, 0), 0, knob(2, -50))) * ANG(0, pi, 0)
  local d0 = knob(3, 15)
  local m = H.castlePose(root, {draw = 1, stand = 1, sit = 0, walk = d0 + lt * knob(4, 9), t = tt, eyes = 1, wag = 0.7, dust = 1, mood = "happy"})
  kingAtWindow(S, m, {face = "angry", pose = P.shoutFist})
  local L3 = RS:FindFirstChild("ShotLib_CL3") and require(RS.ShotLib_CL3:Clone())
  if L3 then L3.townRest() end
  H.crowd("Main", tt, "gasp", {lookAt = SQ + V3(0, 150, -10)})
  local h = act(S, "Hero")
  local hp = SQ + V3(knob(5, 2), 0, knob(6, 150))
  local camP = hp + V3(knob(7, 1.0), knob(8, 1.35), knob(9, 7.2))
  if h then
    local toCam = V3(camP.X - hp.X, 0, camP.Z - hp.Z).Unit
    local faceDir = (CFrame.fromAxisAngle(V3(0, 1, 0), rad(knob(10, 35))) * toCam)
    H.place(h, hp, hp + faceDir * 10)
    pose(h, add(P.chalkUp, {neck = {0.08, rad(knob(11, -12)), 0}}))
    H.heroFace(h, "grin", {look = Vector2.new(-0.5, 0.05)})
  end
  local aim = hp + V3(knob(13, 3), knob(14, 52), knob(15, -120))
  local push = 1 - 0.06 * (lt / dur)
  local cam = aim + (camP - aim) * (1 + (push - 1) * 0.3)
  local fl = H.ensure("F0Flecks", function(fo) local a = X.flecks(fo, "Flecks", CF(), V3(14, 1, 14), 40); return a end)
  fl.CFrame = CF(cam + V3(0, 9, -6))
  return look(cam, aim), knob(16, 80) * push
end, {focus = 7, far = 0.04, focusR = 600})

-- ===== 1104: "I drew legs on the king's castle." -- crane down the castle's front to the kid at the wall's foot =====
mk(1104, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = 0, stand = 0, sit = 0, walk = 0, t = tt, eyes = 0, wag = 0.2, dust = 0, bridge = 0, tip = 0, wobble = 0, awake = 0})
  local f1 = wcAtt(m, "Foot1") or (K.O.plat + V3(55, 0, 41))
  local h = act(S, "Hero")
  local hp = f1 + V3(-3.5, 0, 4.5)
  if h then H.place(h, hp, f1 + V3(0, 0, 0)); pose(h, add(P.chalkUp, {neck = {0.6, 0, 0}, rs = {-1.4, 0, 0}})); H.heroFace(h, "grin", {look = Vector2.new(0, 0.6)}) end
  local u = sm(0, 1, lt / dur)
  local cam = hp + V3(lerp(-60, -12, u), lerp(120, 6, u), lerp(260, 22, u))
  local aim = lerp(K.O.plat + V3(10, 45, 0), hp + V3(0, 2.5, 0), u)
  return look(cam, aim), 60
end, {focus = 40})

-- ===== 1105: "All it took was four white" -- ground level along the wall base: he draws two short lines =====
mk(1105, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = lerp(0.02, 0.22, lt / dur), stand = 0, walk = 0, sit = 0, t = tt, eyes = 0, awake = 0, wag = 0.1, dust = 0, bridge = 0, tip = 0, wobble = 0})
  local f1 = wcAtt(m, "Foot1") or (K.O.plat + V3(55, 0, 41))
  local h = act(S, "Hero")
  local hp = f1 + V3(-2.2, 0, 2.6)
  if h then H.place(h, hp, f1 + V3(0.5, 0, 0)); pose(h, add(P.drawLow, {rs = {0.2 * sin(lt * 9), 0, 0}})); H.heroFace(h, "focus", {look = Vector2.new(0.3, -0.5)}) end
  local cam = f1 + V3(-12 + 1.5 * lt, 1.0, 9)
  return look(cam, f1 + V3(0, 4.5, 0)), 72
end, {focus = 9})

-- ===== 1106: "lines at the bottom of the wall." -- straight down from the battlement: tiny kid, four glowing ticks that wriggle =====
mk(1106, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local m = H.castlePose(HOME, {draw = lerp(0.25, 0.5, lt / dur), stand = 0, walk = 0, sit = 0, t = tt, eyes = 0, awake = 0, wag = 0.1, dust = 0.3, bridge = 0, tip = 0, wobble = 0})
  local f1 = wcAtt(m, "Foot1") or (K.O.plat + V3(55, 0, 41))
  local h = act(S, "Hero")
  local hp = f1 + V3(-4.5, 0, 6)
  if h then H.place(h, hp, f1); pose(h, add(P.chalkUp, {neck = {0.9, 0, 0}})); H.heroFace(h, "grin", {look = Vector2.new(0, 0.8)}) end
  local cam = f1 + V3(-14, lerp(80, 68, lt / dur), 18)
  return look(cam, f1 + V3(-12, 0, 4)), 46
end, {focus = 70})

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
  local cam = K.O.plat + V3(knob(1, 330), knob(2, 24), knob(3, 60))
  return look(cam, K.O.plat + V3(knob(4, 0), knob(5, 62), knob(6, -15))), knob(7, 56)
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
