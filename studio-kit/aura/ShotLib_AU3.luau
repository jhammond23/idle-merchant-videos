-- ReplicatedStorage.ShotLib_AU3 (Claude, 12-12): "MY AURA BROKE THE STONE" shots 948-957 (the king's dragon lands behind him, the wing roof,
-- the town backs away, the head comes down, the eyes close and open silver, the final power frame).
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("AUShot"):Clone())
local K, CA, X, W = H.K, H.CA, H.X, H.W
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, clamp, pi, abs = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs
local sm, lerp, look = H.sm, H.lerp, H.look
local O = H.O
local P = H.P
local T = K.T
local mk = function(n, light, fn, o) return H.mk(L, n, light, fn, o) end
local act, pose, mix, face, add = H.act, H.pose, H.mix, H.face, H.add
local STOP = K.O.stop
local LAND = K.O.land
local function heroStill(S, t, o)
  o = o or {}
  local h = act(S, "Hero"); if not h then return nil end
  H.place(h, STOP, STOP + V3(0, 0, 1))
  pose(h, add(P.pockets, o.neck and {neck = o.neck} or {}))
  CA.handsIn(h, true)
  face(h, o.face or "unbothered")
  return h
end
-- the dragon behind him: o = {u (landing 0..1), wings (0..1), lower (0..1), awake, rise}
local function dragonAt(S, t, o)
  o = o or {}
  local fwd = V3(0, 0, 1)
  local p = LAND + V3(0, (1 - (o.u or 1)) * 30, -(1 - (o.u or 1)) * 12)
  local root = CFrame.lookAt(p, p + fwd)
  local E = H.dragonPose({root = root, clock = o.clock or 1, air = o.air or 0, wings = o.wings or 0, awake = o.awake or 1, lower = o.lower or 0, lowerAt = (o.lower and o.lower > 0) and (STOP + V3(0, 0, -4.5)) or nil, gaze = o.gaze or (STOP + V3(0, 3, 0))})
  return E
end

-- ===================== 948 dragon landed right behind me (extreme wide off his front-right, low; touchdown 84.976) =====================
mk(948, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = LAND})
  local h = heroStill(S, t)
  if h then H.heroAura(S, h, t, {poolAt = STOP}) end
  local u = sm(-0.15, T.land - (K.LS[48] - 0.15) + 0.0, lt)
  local E = dragonAt(S, t, {u = 0.7 + 0.3 * u, wings = 1, air = 0.4 * (1 - u)})
  H.dragonPaint("grey")
  local cam = STOP + V3(H.knob(1, -12), H.knob(2, 1.6), H.knob(3, 17))
  return look(cam, STOP + V3(H.knob(4, 1), H.knob(5, 12), H.knob(6, -12))), H.knob(7, 82), 0.001
end, {far = 0.0, focus = 30, focusR = 80, over = {dof = false}})

-- ===================== 955 its eyes opened, silver (head-on, symmetrical; the colour floods back from the eyes) =====================
mk(955, "au_night", function(lt, dur, S, t)
  H.park(S, {})
  H.world(S, t)
  H.crowd(t, "back", {u = 1, from = LAND, back = 9})
  local sf = H.starfall(); X.starfallSet(sf, STOP, 1, {})
  local open = sm(T.opened - 0.1, T.opened + 0.35, t)
  local E = dragonAt(S, t, {wings = 0.6, lower = 1, awake = open})
  local wave = sm(T.opened, T.opened + 1.2, t)
  local em = H.dragonEyes() or (STOP + V3(0, 2.7, -9))
  if open > 0.3 then H.dragonPaint("wave", wave, em) else H.dragonPaint("grey") end
  H.dragonSilver(sm(T.opened - 0.05, T.opened + 0.2, t))
  local push = sm(0, dur, lt) + 0.02 * sm(T.opened - 0.05, T.opened + 0.1, t)
  local cam = em + V3(H.knob(1, 0), H.knob(2, 0.7), lerp(H.knob(3, 8.0), 6.8, push))
  return look(cam, em + V3(0, H.knob(5, 0.1), 0)), H.knob(7, 56), 0.001
end, {far = 0.25, focus = 7, focusR = 5})

-- ===================== 957 the king's dragon was not the king's anymore (low, dead centre, symmetrical; wings open; silver rain; the collar falls) =====================
mk(957, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "back", {u = 1, from = LAND, back = 12})
  local h = heroStill(S, t, {face = "smirk"})
  if h then H.heroAura(S, h, t, {poolAt = STOP, starMult = 3, starR = 14}) end
  local rise = sm(0, 1.0, lt)
  local E = dragonAt(S, t, {wings = 1, lower = 0, awake = 1, gaze = STOP + V3(0, 2, 6)})
  H.dragonPaint("silver")
  H.dragonSilver(1)
  local u = sm(0, dur - 1.0, lt)
  local cam = STOP + V3(0, lerp(1.3, 0.9, u), lerp(H.knob(3, 8), 12, u))
  return look(cam, STOP + V3(0, H.knob(5, 12), H.knob(6, -14))), lerp(H.knob(7, 76), 82, u), 0.001
end, {far = 0.0, focus = 20, focusR = 60, over = {dof = false}})

return L
