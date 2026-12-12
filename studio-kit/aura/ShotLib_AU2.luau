-- ReplicatedStorage.ShotLib_AU2 (Claude, 12-12): "MY AURA BROKE THE STONE" shots 928-947 (the drain, the eyes, the slow head tilt,
-- the black sky, the starfall and the pool, the spears, the flicker and the bow, the aura-reader, the stick-it).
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
local function roll(cf, deg) return cf * ANG(0, 0, rad(deg)) end
local function heroWalk(S, t, o)
  o = o or {}
  local h = act(S, "Hero"); if not h then return nil end
  local p, v = H.heroAt(t)
  local d = o.dir or H.heroDir(t)
  H.place(h, p, p + d)
  local amp = (v > 0.2 or o.walk) and (o.amp or 0.9) or 0
  local spec = add(P.pockets, amp > 0 and H.stroll(t * 0.72, amp) or {})
  if o.neck then spec = add(spec, {neck = o.neck}) end
  pose(h, spec)
  CA.handsIn(h, true)
  face(h, o.face or "unbothered")
  return h, p, d
end

-- ===================== 929 only I kept my colour (high wide, descending toward him; the one dot of colour) =====================
mk(929, "au_drain", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince", "Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  H.guards(S, t, {face = "shock"})
  local pr = act(S, "Prince"); if pr then H.place(pr, H.PRINCE, H.PRINCE + V3(-2, 0, 6)); pose(pr, P.lookDown); H.fc(pr, {JawDrop = 0.4, LeftBrowRaiser = 0.8, RightBrowRaiser = 0.8}) end
  local h, p, d = heroWalk(S, t, {face = "down", neck = {-0.3, 0, 0}})
  if h then H.heroAura(S, h, t) end
  local u = sm(-0.15, dur, lt)
  local cam = p + V3(H.knob(1, -6), lerp(H.knob(2, 19), 14, u), H.knob(3, -9))
  return look(cam, p + V3(0, 1.5, 2)), lerp(H.knob(7, 60), 54, u), 0.001
end, {far = 0.05, focus = 30, focusR = 60})

-- ===================== 930 my eyes lit up silver (extreme close-up, frontal, slow push; lids low, he lifts his eyes on "lit") =====================
mk(930, "au_drain", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local lift = sm(T.eyes - 0.15, T.eyes + 0.05, t)
  local h, p, d = heroWalk(S, t, {face = (lift > 0.5) and "unbothered" or "down", neck = {-0.22 * (1 - lift), 0, 0}, amp = 0.5})
  if h then H.heroAura(S, h, t, {trailLen = 2.6, drift = V3(0, 0.7, 0), curl = 0.5, gs = H.knob(11, 1.3), gop = H.knob(12, 1.6), light = H.knob(13, 0.4), flow = V3(0, 0.9, 0) - d * 0.4}) end
  local fh = h and h:FindFirstChild("FaceHead")
  local c = fh and fh.Position or (p + V3(0, 4.3, 0))
  local push = sm(0, dur, lt)
  local cam = c + d * lerp(H.knob(1, 3.2), 2.6, push) + V3(0, H.knob(2, 0.1), 0)
  return look(cam, c + V3(0, H.knob(5, 0.25), 0)), H.knob(7, 50), 0.001
end, {far = 0.5, focus = 3, focusR = 1.5})

-- ===================== 931 I tilted my head (SLOW MOTION; tight left profile, the camera arcs 20 degrees against the tilt) =====================
mk(931, "au_drain", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local ts = T.slow0 + lt * 0.6                  -- fake slow motion: his own clock runs at 0.6
  local tilt = sm(0.0, dur, lt)
  local h, p, d = heroWalk(S, ts, {neck = {-0.02, 0, -0.13 * tilt}, amp = 0.55})
  if h then H.heroAura(S, h, t, {trailLen = H.knob(11, 4.4), drift = V3(0, 0.6, 0) - d * 0.6, curl = 1.0, wscale = 1.3, gs = 1.3, gop = 1.6, light = 0.3, topa = 1.5, flow = V3(0, 0.25, 0) - d}) end
  local head = h and h:FindFirstChild("Head") and h.Head.Position or (p + V3(0, 4.3, 0))
  local left = V3(d.Z, 0, -d.X)                  -- his left side (facing d)
  local a = rad(H.knob(4, 6) + 20 * tilt)
  local side = left * cos(a) + d * sin(a)
  local cam = head + side * H.knob(1, 4.2) + V3(0, H.knob(2, -0.2), 0)
  return look(cam, head + V3(0, H.knob(5, -0.35), 0) - d * H.knob(6, 0.35)), H.knob(7, 64), 0.001
end, {far = 0.5, focus = 2.6, focusR = 1.6})

-- ===================== 933 the noon sky went black (worm's-eye from behind his legs, tilting up to the zenith; the dragon looks up) =====================
mk(933, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local h, p, d = heroWalk(S, t)
  if h then H.heroAura(S, h, t) end
  H.perch(S, t, {up = sm(0.4, 1.2, lt)})
  local back = -d
  local cam = p + back * H.knob(1, 1.6) + V3(H.knob(2, 0.5), H.knob(3, 0.45), 0)
  local tiltUp = sm(-0.1, dur, lt)
  local aim = (p + back * 30 + V3(-10, 22, 0)):Lerp(cam + V3(-3, 60, -14), tiltUp)
  aim = aim:Lerp(O + V3(-16, 60, -86), 0.5)
  return look(cam, aim), H.knob(7, 96), 0.001
end, {far = 0.0, focus = 60, focusR = 200, over = {dof = false}})

-- ===================== 935 the stars pooled at my feet like a patch of night (ground profile -> crane up and over -> straight down) =====================
mk(935, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local h, p, d = heroWalk(S, t)
  if h then H.heroAura(S, h, t) end
  -- ground level in a low 3/4 (the pool fills the lower half like a lake), then a crane up and round to a high 3/4 (about 40 degrees
  -- down) with him standing in the middle of the patch of night: never straight down (a top-down disc reads as a hole)
  local u = sm(0.1, dur - 0.1, lt)
  local left = V3(d.Z, 0, -d.X)
  local a0, a1 = rad(H.knob(1, 35)), rad(H.knob(2, 70))
  local ang = lerp(a0, a1, u)
  local dir = (d * math.cos(ang) + left * math.sin(ang)).Unit
  local dist = lerp(H.knob(3, 7.5), H.knob(4, 9.5), u)
  local hgt = lerp(0.8, H.knob(5, 4.6), u)
  local cam = p + dir * dist + V3(0, hgt, 0)
  return look(cam, p + V3(0, lerp(2.4, 1.2, u), 0)), lerp(68, H.knob(7, 62), u), 0.001
end, {far = 0.0, focus = 16, focusR = 40, over = {dof = false}})

-- ===================== 938 then his aura leaned toward (high three-quarter from behind the prince, along the bending pillar to the hero) =====================
mk(938, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local hp0 = H.heroAt(t)
  local toH = (hp0 - H.PRINCE); toH = V3(toH.X, 0, toH.Z).Unit
  local pr = act(S, "Prince")
  local tow = sm(T.bend0 + 0.3, T.bow, t) * 2.0
  if pr then
    H.place(pr, H.PRINCE + toH * tow, H.PRINCE + toH * 10)
    pose(pr, mix(P.lookup, P.grab, sm(T.bend0, T.bend0 + 0.6, t), lt, 3)); H.fc(pr, {JawDrop = 0.55, LeftBrowRaiser = 1, RightBrowRaiser = 1, LeftUpperLidRaiser = 1, RightUpperLidRaiser = 1})
  end
  H.world(S, t)
  H.crowd(t, "gasp", {at = hp0})
  local h, p, d = heroWalk(S, t)
  if h then H.heroAura(S, h, t) end
  local side = V3(toH.Z, 0, -toH.X)
  local cam = H.PRINCE - toH * H.knob(1, 9) + side * H.knob(2, 7) + V3(0, H.knob(3, 15), 0)
  return look(cam, (H.PRINCE + hp0) / 2 + V3(0, H.knob(5, 6), 0)), H.knob(7, 72), 0.001
end, {far = 0.05, focus = 20, focusR = 60, over = {dof = false}})

-- ===================== 939 me, and bowed (ground level, wide lens, locked; the crown comes down TO the camera at the pool's edge) =====================
mk(939, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local pr = act(S, "Prince")
  if pr then
    local toH = (H.heroAt(t) - H.PRINCE); toH = V3(toH.X, 0, toH.Z).Unit
    H.place(pr, H.PRINCE + toH * 1.6, H.PRINCE + toH * 10)
    pose(pr, P.grab); H.fc(pr, {JawDrop = 0.6, LeftBrowRaiser = 1, RightBrowRaiser = 1, LeftUpperLidRaiser = 1, RightUpperLidRaiser = 1})
  end
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local h, p, d = heroWalk(S, t)
  if h then H.heroAura(S, h, t) end
  local B = H.BOWAT or (p + V3(0, 0, -6.6))
  local fromP = (H.PRINCE - B); fromP = V3(fromP.X, 0, fromP.Z).Unit
  local side = V3(fromP.Z, 0, -fromP.X)
  local cam = B + fromP * H.knob(1, 2.6) + side * H.knob(2, 1.6) + V3(0, H.knob(3, 0.8), 0)
  return look(cam, B - fromP * 3 + V3(0, H.knob(5, 2.2), 0) - side * 0.6), H.knob(7, 92), 0.001
end, {far = 0.1, focus = 8, focusR = 30})

-- ===================== 943 nobody has seen this aura (low over the fallen book: the blank page inks itself with night; tilt up and rack to him) =====================
mk(943, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero", "Reader", "BlankBook", "Quill"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local h, p, d = heroWalk(S, t)
  if h then H.heroAura(S, h, t) end
  local L = K.O.lectern
  local rd = act(S, "Reader")
  local bookP = L + V3(0.6, 0.33, 3.0)                    -- it slid off the lectern's front onto the cobbles
  if rd then H.place(rd, L + V3(1.7, 0, 0.9), bookP + V3(0, 0, 2)); pose(rd, P.handsMouth); H.fc(rd, {JawDrop = 0.3, LeftUpperLidRaiser = 1, RightUpperLidRaiser = 1, LeftBrowRaiser = 1, RightBrowRaiser = 1}) end
  H.hideNear(L, 8)
  local bk = act(S, "BlankBook")
  if bk then
    bk:PivotTo(CF(bookP) * ANG(0, rad(-12), 0) * ANG(0, 0, rad(-3)))
    local ink = sm(0.0, 1.1, lt)
    for _, pg in ipairs(bk:GetDescendants()) do
      if pg:IsA("Frame") and pg.Name == "Ink" then pg.Size = UDim2.fromScale(0.95 * ink, 0.95 * ink) end
      if pg:IsA("Frame") and pg.Name == "Star" then pg.BackgroundTransparency = 1 - ink end
    end
  end
  local u = sm(1.2, dur, lt)
  local cam = (bookP + V3(H.knob(1, -0.6), H.knob(2, 2.2), H.knob(3, 3.2))):Lerp(bookP + V3(-1.5, 1.8, 3.6), u)
  local aim = (bookP + V3(0.4, 1.6, -1.4)):Lerp(p + V3(0, 3, 0), u)
  return look(cam, aim), H.knob(7, 64), 0.001
end, {far = 0.3, focus = function(lt, dur) return lerp(3.0, 30, sm(1.2, dur, lt)) end, focusR = 3, camClear = 9})

return L
