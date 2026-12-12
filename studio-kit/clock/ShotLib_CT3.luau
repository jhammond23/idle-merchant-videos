-- ReplicatedStorage.ShotLib_CT3 (Claude, 12-12): "I FROZE THE WHOLE TOWN" shots 836-849 (+852 = s845b): "Don't get up", the climb,
-- the dragon's back, the stillness, the blink, the king's line, the second key, and the eye opening (hard cut on "eyes.").
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("CTShot"):Clone())
local K, CA, X, W = H.K, H.CA, H.X, H.W
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, clamp, pi, abs = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs
local sm, lerp, look = H.sm, H.lerp, H.look
local O = H.O
local P = H.P
local mk = function(n, light, fn, o) return H.mk(L, n, light, fn, o) end
local act, pose, mix, face = H.act, H.pose, H.mix, H.face
local SOUP = K.O.soup
local KINGSTAND = SOUP + V3(3.2, 0.85, -4.4)       -- he stands and steps out to the north end of the table, on the dais

local function kingHead(kg) return (kg and kg:FindFirstChild("Head")) and kg.Head.Position or SOUP + V3(4.6, 6, 0) end
-- the kid on the dragon's back (feet on the saddle), facing along the neck or toward a target
local function kidOnDragon(S, E, lt, o)
  o = o or {}
  local kd = act(S, "Kid"); if not (kd and E) then return kd end
  local m = H.rider(E)
  local p = m.Position + V3(0, 0.25, 0)
  local f = o.faceTo or (p + m.LookVector * 10)
  H.place(kd, p, f)
  pose(kd, o.spec or mix(P.bagShoulder, P.bagShoulder, 0, lt, 2))
  if o.face then face(kd, o.face) end
  H.kidProps(S, kd, {broom = "left", bag = "shoulder"})
  return kd
end
L.kidOnDragon = kidOnDragon

-- ===================== 836 I told the frozen king, "Don't get up." (over the kid's shoulder to the frozen king; lip sync) =====================
local KIDKING = SOUP + V3(-3.4, 0, 1.2)
mk(836, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  -- the bowl sits to his right; the kid leans across the table to the king's frozen face (from the front)
  local bw = act(S, "TableBowl"); if bw then bw:PivotTo(CF(SOUP + V3(0.4, 4.95, -2.4))) end
  local kg = act(S, "King"); if kg then H.kingFrozen(S, kg, {bag = false}) end
  local kp = kingHead(kg)
  local kd = act(S, "Kid")
  local hp = KIDKING + V3(0, 4.4, 0)
  if kd then
    H.place(kd, KIDKING, V3(kp.X, 0, kp.Z))
    pose(kd, mix(P.bagShoulder, P.leanIn, sm(-0.15, 0.9, lt) * 0.7, lt, 2))
    H.talk(kd, t, "Kid", "grin0")
    H.kidProps(S, kd, {broom = "hide", bag = "shoulder"})
    hp = kd:FindFirstChild("Head") and kd.Head.Position or hp
  end
  local dir = (V3(kp.X, 0, kp.Z) - V3(hp.X, 0, hp.Z)).Unit
  local side = dir:Cross(V3(0, 1, 0))
  local u = sm(-0.15, dur + 0.15, lt)
  local cam = hp - dir * lerp(2.9, 2.5, u) - side * 1.1 + V3(0, 0.35, 0)
  return look(cam, kp + V3(0, -0.2, 0)), 44, 0.0008
end, {far = 0.3, focus = 4.5, focusR = 3})

-- ===================== 837 I climbed the cold, frozen fire (low at the base of the ribbon, looking up its length) =====================
mk(837, "ct_freeze", function(lt, dur, S, t)
  local E, rb = H.frozenSquare(t)
  local kd = act(S, "Kid")
  if not rb then return look(O + V3(0, 3, 20), O + V3(0, 30, -30)), 60 end
  local u = lerp(0.985, 0.93, sm(0.2, dur + 0.15, lt))
  local p, d = X.ribbonWalk(rb, u)
  local up = -V3(d.X, 0, d.Z).Unit                 -- up the ribbon (toward the dragon)
  local side = V3(-up.Z, 0, up.X)
  local foot = O + H.footPos()
  if kd then
    -- from the cobbles past the end of the ribbon he steps up onto the glassy amber and starts to climb
    local step = sm(-0.1, 0.6, lt)
    local pp = (foot - up * 2.4):Lerp(p, step)
    H.place(kd, pp, pp + up * 10)
    local w = sin(lt * 7)
    pose(kd, mix(P.climbStep, {rh = {0.8 + 0.3 * w, 0, 0.05}, lh = {0.3 - 0.3 * w, 0, -0.05}, rk = {-0.8, 0, 0}, lk = {-0.4, 0, 0}, waist = {-0.18, 0, 0}, neck = {0.3, 0, 0}, ls = {0.4, 0, -0.2}, rs = {-0.2, 0, 0.2}}, step, lt, 2))
    face(kd, "determined")
    H.kidProps(S, kd, {broom = "left", bag = "hip"})
  end
  -- low on the cobbles behind and beside him, looking up the whole length of the frozen fire to the dragon's jaws
  local cam = foot - up * H.knob(1, 11) + side * H.knob(2, 2.0) + V3(0, H.knob(3, 1.4), 0)
  H.birdClear(cam, 9)
  local hp = (kd and kd:FindFirstChild("Head")) and kd.Head.Position or foot + V3(0, 4, 0)
  return look(cam, hp:Lerp(X.ribbonPoint(rb, H.knob(4, 0.45)), H.knob(5, 0.3))), H.knob(6, 74), 0.0008
end, {init = function(S) H.motes(O + H.FOOT + V3(0, 10, 0), V3(40, 24, 40)) end, far = 0.05, focus = 10, focusR = 60})

-- ===================== 838 like stairs, onto the dragon's back (tracking alongside, rising with him; the town falls away) =====================
mk(838, "ct_freeze", function(lt, dur, S, t)
  local E, rb = H.frozenSquare(t)
  local kd = act(S, "Kid")
  if not (rb and E) then return look(O + V3(0, 30, 40), O + V3(0, 40, -30)), 60 end
  local u = sm(-0.15, dur - 0.6, lt)
  local ru = lerp(H.knob(9, 0.34), 0.06, u)
  local p, d = X.ribbonWalk(rb, ru)
  p = p + V3(0, math.abs(d.Y) * H.knob(10, 3.2), 0)          -- where the ice is steep, stand on its top, not in it
  local hop = sm(dur - 0.75, dur - 0.2, lt)
  local m = H.rider(E).Position + V3(0, 0.25, 0)
  local pp = p:Lerp(m, hop) + V3(0, 1.4 * sin(pi * hop), 0)
  local up = -V3(d.X, 0, d.Z).Unit
  if kd then
    H.place(kd, pp, pp + (hop > 0.5 and (H.rider(E).LookVector) or up) * 10)
    local w = sin(lt * 8)
    pose(kd, mix({rh = {0.7 + 0.4 * w, 0, 0.05}, lh = {0.3 - 0.4 * w, 0, -0.05}, rk = {-0.6 - 0.3 * w, 0, 0}, lk = {-0.6 + 0.3 * w, 0, 0}, waist = {-0.2, 0, 0}, neck = {0.25, 0, 0}, ls = {0.5 * w, 0, -0.2}, rs = {-0.3, 0, 0.3}}, P.bagShoulder, hop, lt, 2))
    face(kd, hop > 0.6 and "grin1" or "determined")
    H.kidProps(S, kd, {broom = "left", bag = "back"})
  end
  local side = V3(-up.Z, 0, up.X)
  -- tracking alongside on his right, a little ahead and above so his determined face reads, rising with him; the town falls away below
  -- a chase from above and behind him, flying up the frozen fire with him: his back, the amber stairs ahead,
  -- the dragon's back coming closer, the square dropping away below
  H.keels(hop > 0.2)
  local cam = pp - up * lerp(H.knob(1, 15), H.knob(2, 12), u) + side * H.knob(3, 5) + V3(0, lerp(H.knob(4, 9), H.knob(5, 7), u), 0)
  return look(cam, pp + V3(0, H.knob(6, 2.0), 0) + up * H.knob(7, 10)), H.knob(8, 60), 0.0015
end, {far = 0.1, focus = 12, focusR = 8})

-- ===================== 839 For once, nobody was laughing at me (orbit round the kid on the dragon's back, against the sky; ends on a stop) =====================
mk(839, "ct_freeze", function(lt, dur, S, t)
  local E = H.frozenSquare(t)
  -- standing tall on the dragon's back: chest out, the heavy gold bag hanging from his right hand at his hip, the broom planted at his left
  local WIN = {neck = {0.14, 0, 0}, waist = {-0.06, 0, 0}, rs = {0.12, 0, 0.32}, re = {0.2, 0, 0}, ls = {0.05, 0, -0.1}, rh = {0.05, 0, 0.1}, lh = {-0.05, 0, -0.1}}
  local kd = act(S, "Kid")
  if kd and E then
    local m = H.rider(E)
    local p = m.Position + V3(0, 0.25, 0)
    H.place(kd, p, p + m.LookVector * 10)
    pose(kd, mix(WIN, WIN, 0, lt, 2)); face(kd, "winning")
    H.kidProps(S, kd, {broom = "left", bag = "hip"})
  end
  -- the dorsal spikes would stab up through the foreground of this orbit: hide them for this shot only
  local os_ = E and E.Model:FindFirstChild("Neck keels", true)
  if os_ then os_.LocalTransparencyModifier = 1; os_.CastShadow = false; S._cSpikes = os_ end
  local hp = (kd and kd:FindFirstChild("Head")) and kd.Head.Position or (E and H.rider(E).Position or O) + V3(0, 4.6, 0)
  local fwd = E and H.rider(E).LookVector or V3(1, 0, 0)
  fwd = V3(fwd.X, 0, fwd.Z).Unit
  local base = math.atan2(fwd.Z, fwd.X)
  -- a high orbit that ends on a stop: the kid, the dragon's spined back and wings, and the tiny frozen town ninety studs below
  local u = 1 - (1 - sm(-0.15, dur + 0.15, lt)) ^ 2.2
  local a = base + rad(lerp(H.knob(5, -100), H.knob(6, -25), u))
  local R = H.knob(1, 15)
  local cam = hp + V3(cos(a) * R, lerp(H.knob(2, 6.0), H.knob(3, 4.0), u), sin(a) * R)
  return look(cam, hp + V3(0, H.knob(7, -3.2), 0)), H.knob(4, 62), 0.0008
end, {far = 0.02, focus = 15, focusR = 5, over = {dof = false}})

-- ===================== 840 Nothing moved (the whole frozen town from high above; extreme wide, locked, held) =====================
mk(840, "ct_freeze", function(lt, dur, S, t)
  local E = H.frozenSquare(t)
  kidOnDragon(S, E, lt, {face = "winning"})
  local kg = act(S, "King"); if kg then H.kingFrozen(S, kg, {bag = false}) end
  return look(O + V3(H.knob(1, 150), H.knob(2, 230), H.knob(3, 190)), O + V3(H.knob(4, -14), 10, H.knob(5, -26))), H.knob(6, 64), 0.0004
end, {far = 0.02, focus = 200, focusR = 300, over = {dof = false}})

-- ===================== 841 Then, down in the square (the kid's view from the dragon down to the tiny king; slow push) =====================
mk(841, "ct_freeze", function(lt, dur, S, t)
  local E = H.frozenSquare(t)
  kidOnDragon(S, E, lt, {face = "winning"})
  local kg = act(S, "King"); if kg then H.kingFrozen(S, kg, {bag = false}) end
  local kp = kingHead(kg)
  local eye = E and (H.rider(E).Position + V3(0, 4.7, 0)) or O + V3(0, 60, -30)
  H.keels(true)
  -- his look leans out over the side of the neck (clear of the dragon's head) toward the king far below
  if E then
    local fw = H.rider(E).LookVector; local rt = V3(-fw.Z, 0, fw.X).Unit
    local toK = V3(kp.X - eye.X, 0, kp.Z - eye.Z)
    eye = eye + rt * (toK:Dot(rt) >= 0 and 1 or -1) * H.knob(3, 11) + V3(0, H.knob(4, 1), 0)
  end
  -- his POV: a slow push down the line of his look toward the tiny king at his soup table
  local u = sm(-0.15, dur + 0.15, lt)
  local d = (kp - eye).Unit
  H.birdClear(eye + d * 20, 20)
  return look(eye + d * lerp(1.2, H.knob(1, 7), u), kp + V3(0, -1.5, 0)), lerp(44, H.knob(2, 30), u), 0.0008
end, {far = 0.05, focus = 60, focusR = 60})

-- ===================== 842 the king blinked (crash-in close-up on his face) =====================
local BLINK = 87.50
mk(842, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local kg = act(S, "King")
  if kg then
    H.kingFrozen(S, kg, {bag = false, face = true, drops = false})
    -- the giant bowl sits to his right for the close-ups (its rim would hide his face)
    local bw = act(S, "TableBowl"); if bw then bw:PivotTo(CF(SOUP + V3(0.4, 4.95, -2.4))) end
    -- the blink: open (frozen) -> CLOSE (0.08 s) -> HOLD shut (0.22 s) -> OPEN wide (0.1 s), then his eyes stay alive
    local shut = sm(BLINK - 0.08, BLINK, t) * (1 - sm(BLINK + 0.22, BLINK + 0.32, t))
    local wide = sm(BLINK + 0.22, BLINK + 0.36, t)
    H.fc(kg, {Funneler = 0.9 * (1 - 0.6 * wide), JawDrop = 0.15, LeftEyeClosed = 0.12 + 0.88 * shut - 0.12 * wide, RightEyeClosed = 0.12 + 0.88 * shut - 0.12 * wide,
      LeftCheekRaiser = 0.35 * (1 - wide), RightCheekRaiser = 0.35 * (1 - wide)})
    -- the open: his eyes come ALIVE (big glossy eyes with a glint pop on over the frozen dashes)
    local pop = sm(BLINK + 0.24, BLINK + 0.34, t)
    H.kingEyes(S, kg, pop * (1 + 0.15 * (1 - sm(BLINK + 0.34, BLINK + 0.5, t))))
  end
  local kp = kingHead(kg)
  local z = sm(-0.1, 0.12, lt)
  -- crash-in to a big close-up of his eyes from the front (crown out of the top of frame)
  local cam = kp + V3(H.knob(1, -4.4), H.knob(2, 0.15), H.knob(3, 0.5))
  -- a small push on the open so the eyes "land"
  local push = sm(BLINK + 0.22 - K.LS[42], BLINK + 0.5 - K.LS[42], lt) * 0.12
  return look(kp + (cam - kp) * (lerp(1.8, 1.0, z) - push), kp + V3(0, H.knob(4, 0.17), 0)), lerp(H.knob(5, 36), H.knob(6, 28), z), 0.0008 + 0.008 * (z - sm(0.12, 0.4, lt))
end, {far = 0.4, focus = 3.4, focusR = 1.5})

-- ===================== 843 He looked at his empty hand and smiled (medium, dutch: something is wrong; hold the smile) =====================
mk(843, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local kg = act(S, "King")
  if kg then
    local look1 = sm(-0.1, 0.6, lt)
    local spec = mix(P.slurp, {neck = {-0.45, 0.2, 0}, waist = {-0.2, 0, 0}, rs = {0.9, 0, 0.1}, re = {1.2, 0, 0}, ls = {0.95, 0, -0.18}, le = {0.75, 0, 0}}, look1)
    spec = mix(spec, {neck = {0.05, 0.1, 0}, waist = {-0.1, 0, 0}, rs = {0.6, 0, 0.1}, re = {0.9, 0, 0}, ls = {0.95, 0, -0.18}, le = {0.75, 0, 0}}, sm(0.9, 1.5, lt))
    H.kingFrozen(S, kg, {bag = false, face = true, drops = false, spec = spec})
    -- the bowl has been pushed to his right; the empty spot is on his left
    local bw = act(S, "TableBowl"); if bw then bw:PivotTo(CF(SOUP + V3(0.4, 4.95, -2.4))) end
    local smile = sm(0.85, 1.6, lt)
    H.fc(kg, {LeftLipCornerPuller = 0.9 * smile, RightLipCornerPuller = 0.55 * smile, LeftCheekRaiser = 0.5 * smile, RightCheekRaiser = 0.3 * smile, LeftEyeClosed = 0.25 * smile, RightEyeClosed = 0.2 * smile, LeftBrowLowerer = 0.3 * smile})
    H.kingEyes(S, kg, 1 - 0.45 * smile)
  end
  local kp = kingHead(kg)
  local u = sm(-0.15, dur + 0.15, lt)
  -- medium, dutch tilt, from his front-left: his face (blank, then the slow sly smile) high in frame,
  -- the empty spot on the cloth where the gold bag sat low in frame (its pressed ring and two dropped coins)
  return look(kp + V3(lerp(H.knob(1, -12.5), H.knob(2, -11.6), u), H.knob(3, 0.2), H.knob(4, 1.6)), kp + V3(H.knob(5, -1.2), H.knob(6, -1.25), H.knob(7, 1.0))) * ANG(0, 0, rad(-11)), H.knob(8, 40), 0.0008
end, {init = function(S)
  -- the empty spot: a faint pressed ring in the cloth and two coins the bag left behind
  local f = H.props()
  local ring = K.disc(f, "BagMark", SOUP + V3(2.0, 3.93, 2.05), 1.5, 0.02, C(214, 202, 178), Enum.Material.Fabric)
  for i, q in ipairs({V3(1.55, 3.955, 1.55), V3(2.35, 3.955, 2.6)}) do
    local c = K.disc(f, "Coin", SOUP + q, 0.34, 0.06, C(236, 186, 70), Enum.Material.Metal); c.CFrame = c.CFrame * ANG(rad(i * 7), 0, 0)
  end
end, far = 0.3, focus = 11.5, focusR = 4})

-- ===================== 844 The king said, (low angle: he stands up, the only other thing moving in the town) =====================
mk(844, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local kg = act(S, "King")
  if kg then
    local up = sm(-0.1, 0.55, lt)
    local spec = mix(mix(P.sitHand, P.sitHand, 0), P.calm, up, lt, 1)
    for k, v in pairs(H.SITPOSE) do spec[k] = {v[1] * (1 - up), v[2], v[3]} end
    H.place(kg, H.SEAT:Lerp(KINGSTAND, up) + V3(0, 0, 0), SOUP + V3(-10, 0, 0))
    pose(kg, spec)
    H.fc(kg, {LeftLipCornerPuller = 0.9, RightLipCornerPuller = 0.55, LeftCheekRaiser = 0.5, RightCheekRaiser = 0.3, LeftEyeClosed = 0.2, RightEyeClosed = 0.15})
    H.kingEyes(S, kg, 0.6)
    local sp = act(S, "Spoon"); if sp then sp:PivotTo(CF(SOUP + V3(0.4, 4.1, 2.4)) * ANG(0, 0, rad(90))) end
  end
  local kp = kingHead(kg)
  -- low across the tabletop, face-on: he rises into frame against the sky and looks straight at us, the only other thing moving
  return look(SOUP + V3(H.knob(1, -2.0), H.knob(2, 4.3), H.knob(3, -2.6)), kp + V3(0, H.knob(4, -0.9), 0)), H.knob(5, 60), 0.0008
end, {far = 0.2, focus = 6, focusR = 4})

-- ===================== 845 "It was never the soup." (over the kid's shoulder from the dragon's back down to the king: long lens) =====================
local function kingLooksUp(S, kg, t, lt)
  local E = H.WS.E
  local tgt = E and H.rider(E).Position or O + V3(-30, 60, -40)
  H.place(kg, KINGSTAND, V3(tgt.X, 0, tgt.Z))
  local hp = kingHead(kg)
  local pitch = math.atan2(tgt.Y - hp.Y, (V3(tgt.X, 0, tgt.Z) - V3(hp.X, 0, hp.Z)).Magnitude)
  pose(kg, mix(P.calm, {neck = {pitch * 0.55, 0, 0}, waist = {pitch * 0.15, 0, 0}, rs = {0.15, 0, 0.15}, ls = {0.15, 0, -0.15}}, 1, lt, 1))
  H.talk(kg, t, "King", {LeftLipCornerPuller = 0.7, RightLipCornerPuller = 0.45, LeftCheekRaiser = 0.4, RightCheekRaiser = 0.25, LeftEyeClosed = 0.15, RightEyeClosed = 0.12})
  H.kingEyes(S, kg, 0.65)
  local sp = act(S, "Spoon"); if sp then sp:PivotTo(CF(SOUP + V3(0.4, 4.1, 2.4)) * ANG(0, 0, rad(90))) end
end
L.kingLooksUp = kingLooksUp
mk(845, "ct_freeze", function(lt, dur, S, t)
  local E = H.frozenSquare(t)
  local kg = act(S, "King")
  if kg then kingLooksUp(S, kg, t, lt) end
  local kp = kingHead(kg)
  local kd = kidOnDragon(S, E, lt, {face = "shocked", faceTo = V3(kp.X, 0, kp.Z), spec = mix(P.lookDown, P.lookDown, 0, lt, 2)})
  H.keels(true)
  local hp = (kd and kd:FindFirstChild("Head")) and kd.Head.Position or O + V3(0, 60, -30)
  local dir = (kp - hp).Unit
  local side = dir:Cross(V3(0, 1, 0)).Unit
  -- over the kid's shoulder, then the camera dives the whole height down the line of his look, through the cold air,
  -- and lands a few studs above the king, who is looking straight up at us, calm and amused (no long lens: V 30+)
  local cam0 = hp - dir * H.knob(9, 3.0) + side * H.knob(7, -7) + V3(0, H.knob(8, 1.5), 0)
  local cam1 = kp - dir * H.knob(1, 11) + side * H.knob(2, 1.5)
  local w = sm(H.knob(3, 0.1), H.knob(4, 0.95), lt)
  local cam = cam0:Lerp(cam1, w)
  return look(cam, kp + V3(0, lerp(-0.8, -0.3, w), 0)), lerp(H.knob(5, 32), H.knob(6, 34), w), 0.0004 + 0.004 * (w - w * w)
end, {t0 = K.LS[45], t1 = 92.868, far = 0.15, focus = function(lt, dur) return lerp(70, 11, sm(0.1, 0.95, lt)) end, focusR = 6})
-- 852 (s845b) "It was the key." (closer: the king looking up, calm and amused, in daylight)
mk(852, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local kg = act(S, "King")
  if kg then kingLooksUp(S, kg, t, lt) end
  local kp = kingHead(kg)
  local E = H.WS.E
  local tgt = E and H.rider(E).Position or O + V3(-30, 60, -40)
  local dir = (V3(tgt.X, 0, tgt.Z) - V3(kp.X, 0, kp.Z)).Unit
  local side = dir:Cross(V3(0, 1, 0))
  local u = sm(-0.15, dur + 0.15, lt)
  return look(kp + dir * lerp(4.4, 3.9, u) + side * 1.4 + V3(0, 1.2, 0), kp + V3(0, 0.1, 0)), 36, 0.0006
end, {t0 = 92.868, t1 = K.LS[46], far = 0.35, focus = 4.4, focusR = 2.5})

-- ===================== 846 He pulled a second golden key from his collar (medium, slight push; it glints) =====================
local DRAW0, DRAW1 = 94.7, 95.75
local function kingKey(S, kg, draw, turn, over)
  local kc = kg:FindFirstChild("ChainKey"); if not kc then return end
  CA.kingKey(kg, draw > 0.02 and 1 or 0)
  local rh = kg:FindFirstChild("RightHand"); local ut = kg:FindFirstChild("UpperTorso")
  if not (rh and ut) then return end
  local collar = ut.CFrame * CF(0, ut.Size.Y * 0.42, -ut.Size.Z * 0.4)
  local inHand = rh.CFrame * CF(0, -0.7, -0.3) * ANG(pi, 0, 0) * ANG(0, pi / 2 + (turn or 0) * pi / 2, 0)   -- face-on to him first
  local keyCF = over or collar:Lerp(inHand, draw)
  local key = kc:FindFirstChild("Key2"); if key then key:PivotTo(keyCF * CF(0, -0.9, 0)) end
  -- the chain hangs from his neck to the key's bow
  local a, b = collar.Position + V3(0, -0.3, 0), (keyCF * CF(0, 0.9, 0)).Position   -- from under the collar, hanging low below his chin
  local i = 0
  for _, c in ipairs(kc:GetChildren()) do
    if c.Name == "Chain" then
      i += 1
      local u0 = (i - 1) / 10; local u1 = i / 10
      local p0 = a:Lerp(b, u0) - V3(0, 1.1 * sin(pi * u0), 0); local p1 = a:Lerp(b, u1) - V3(0, 1.1 * sin(pi * u1), 0)
      c.Size = V3(0.07, 0.07, (p1 - p0).Magnitude + 0.03); c.CFrame = CFrame.lookAt((p0 + p1) / 2, p1 + V3(0, 0, 1e-4)); c.Color = C(222, 168, 52)
    end
  end
  return keyCF
end
L.kingKey = kingKey
mk(846, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local kg = act(S, "King")
  local draw = sm(DRAW0, DRAW1, t)
  if kg then
    H.place(kg, KINGSTAND, SOUP + V3(-10, 0, 0.5))
    pose(kg, mix(mix(P.calm, P.keyDraw, sm(DRAW0 - 0.3, DRAW0 + 0.2, t)), P.keyTurn, draw, lt, 1))
    H.fc(kg, {LeftLipCornerPuller = 0.85, RightLipCornerPuller = 0.55, LeftCheekRaiser = 0.45, RightCheekRaiser = 0.3, LeftEyeClosed = 0.2, RightEyeClosed = 0.15, LeftBrowLowerer = 0.25})
    H.kingEyes(S, kg, 0.6)
    S._k2 = kingKey(S, kg, draw, 0)
    local sp = act(S, "Spoon"); if sp then sp:PivotTo(CF(SOUP + V3(0.4, 4.1, 2.4)) * ANG(0, 0, rad(90))) end
  end
  if S._cGlint and t > DRAW1 and not S._cGlinted then S._cGlinted = true; S._cGlint:Emit(7) end
  if S._cGlint and kg and kg:FindFirstChild("RightHand") then S._cGlint.Parent.CFrame = kg.RightHand.CFrame * CF(0, -1.4, -0.3) end
  local kp = kingHead(kg)
  local u = sm(-0.15, dur + 0.15, lt)
  -- medium from his front-right, slightly low: his calm smile and the golden key rising from his collar into his hand, glinting
  local kk = (S._k2 and draw > 0.05) and S._k2.Position or kp + V3(0, -1.4, 0)
  local aim = kp:Lerp(kk, H.knob(7, 0.5))
  return look(kp + V3(lerp(H.knob(1, -9.5), H.knob(2, -8.5), u), H.knob(3, -0.6), H.knob(4, 3.0)), aim + V3(0, H.knob(5, -0.3), 0)), H.knob(6, 56), 0.0008
end, {init = function(S)
  local f = H.props()
  local g = K.part(f, "GlintAt", V3(0.3, 0.3, 0.3), CF(0, -500, 0), C(255, 255, 255)); g.Transparency = 1
  S._cGlint = K.emitter(g, "Glint", {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(255, 240, 180), le = 0.8, li = 0, s0 = 0.9, s1 = 0, a0 = 0, a1 = 0.2, l0 = 0.4, l1 = 0.6, v0 = 0, v1 = 0.5, spread = 180})
  S._cGlinted = false
end, far = 0.3, focus = 7, focusR = 3})

-- ===================== 847 He turned it once (low angle past the key; a thin ring of light runs from the key up to the dragon) =====================
local TURN = 97.0
mk(847, "ct_freeze", function(lt, dur, S, t)
  local E = H.frozenSquare(t)
  local kg = act(S, "King")
  local eye = E and H.eye(E, 1) or O + V3(0, 50, -40)
  local keyCF
  if kg then
    -- he faces the dragon high in the north-west, the second key raised up beside his face; on TURN he twists it once
    H.place(kg, KINGSTAND, V3(eye.X, 0, eye.Z))
    pose(kg, mix(P.keyRaise, P.keyRaise, 0, lt, 1))
    H.fc(kg, {LeftLipCornerPuller = 0.85, RightLipCornerPuller = 0.55, LeftCheekRaiser = 0.45, RightCheekRaiser = 0.3, LeftEyeClosed = 0.2, RightEyeClosed = 0.15, LeftBrowLowerer = 0.25})
    H.kingEyes(S, kg, 0.55)
    -- the key held upright beside his face, its crowned bow toward the camera; one quarter turn on TURN
    local rh = kg:FindFirstChild("RightHand")
    local grip = rh and rh.Position or kingHead(kg)
    local cp = S._camPos or (grip + V3(1, 0, 1))
    local toC = V3(cp.X - grip.X, 0, cp.Z - grip.Z).Unit
    local up = CFrame.lookAt(grip, grip + toC) * ANG(0, math.pi, 0)
    keyCF = kingKey(S, kg, 1, 0, (up - up.Position + grip + V3(0, 1.75, 0)) * ANG(0, sm(TURN, TURN + 0.18, t) * math.pi / 2, 0))
  end
  local kpos = keyCF and keyCF.Position or SOUP + V3(2, 7, 0)
  local kh = kingHead(kg)
  local dir = (eye - kpos).Unit
  -- the ring of light leaves the key and shoots up past the camera to the dragon (a fat ring, then a thinner echo)
  local r = H.ring("KeyRing")
  local u = clamp((t - TURN - 0.1) / 0.85, 0, 1)
  local p = kpos:Lerp(eye, u ^ 1.6)
  if t > TURN + 0.1 then X.ringSet(r, CFrame.lookAt(p, p + dir) * ANG(rad(90), 0, 0), lerp(0.7, 4.0, u), 1 - 0.3 * u, 0.25) else X.ringSet(r, CF(0, -500, 0), 1, 0) end
  local r2 = H.ring("KeyRing2")
  local u2 = clamp((t - TURN - 0.28) / 0.85, 0, 1)
  local p2 = kpos:Lerp(eye, u2 ^ 1.6)
  if t > TURN + 0.28 then X.ringSet(r2, CFrame.lookAt(p2, p2 + dir) * ANG(rad(90), 0, 0), lerp(0.5, 3.0, u2), 0.7 - 0.3 * u2, 0.16) else X.ringSet(r2, CF(0, -500, 0), 1, 0) end
  if t > TURN and t < TURN + 0.25 then S.flashLevel = 0.12 * (1 - (t - TURN) / 0.25) else S.flashLevel = nil end
  -- ONE move: low in front of him (between him and the dragon, off the line), looking up at his sly face and the raised key;
  -- as the ring fires, the camera tilts up after it to the dragon high above
  local dh = V3(dir.X, 0, dir.Z).Unit; local side = dh:Cross(V3(0, 1, 0))
  local cam = V3(kh.X, KINGSTAND.Y, kh.Z) + dh * H.knob(1, 6.5) + side * H.knob(2, 3.6) + V3(0, H.knob(3, 1.6), 0)
  S._camPos = cam
  local stt = workspace.CT.SoupTable
  H.hide(stt:FindFirstChild("HighChair"), true)
  for _, pp in ipairs(stt:GetChildren()) do if pp.Name:find("Parasol") then pp.LocalTransparencyModifier = 1 end end
  H.hideNear(cam, 12); H.birdClear(cam, 10)
  local a0 = kh:Lerp(kpos + V3(0, 0.6, 0), H.knob(4, 0.45))
  local w = sm(TURN + 0.15 - K.LS[47], TURN + 1.0 - K.LS[47], lt)
  local aim = a0:Lerp(eye, w)
  return look(cam, aim), lerp(H.knob(5, 48), H.knob(6, 62), w), 0.001 + 0.004 * (w - w * w)
end, {far = 0.05, focus = 4.5, focusR = 200})

-- ===================== 848 Under my feet, the frozen (the kid's shocked face as he looks down; a fast tilt down past his shoes to the scales) =====================
mk(848, "ct_freeze", function(lt, dur, S, t)
  local E = H.frozenSquare(t)
  local kd = kidOnDragon(S, E, lt, {face = "shocked", spec = mix(P.lookDown, P.gasp, 0.35, lt, 2)})
  H.keels(true)
  local hp = (kd and kd:FindFirstChild("Head")) and kd.Head.Position or O + V3(0, 60, -30)
  local fwd = E and H.rider(E).LookVector or V3(1, 0, 0)
  fwd = V3(fwd.X, 0, fwd.Z).Unit
  -- his shocked face (front 3/4), then a fast tilt and drop past his boots, forward along the dragon's neck scales to the
  -- base of its horned head: the thing he is standing on is alive
  local tilt = sm(H.knob(1, 0.72), H.knob(2, 1.12), lt)
  local side = V3(-fwd.Z, 0, fwd.X)
  local m = E and H.rider(E).Position or hp - V3(0, 4.6, 0)
  local cam0 = hp + fwd * 3.0 + side * 0.8 + V3(0, 0.1, 0)
  -- the base of the head: between the two (shut) eyes, a little back along the neck
  local headC = m + fwd * 14
  if E then local e1 = H.eye(E, 1); local e2 = H.eye(E, -1); headC = (e1 + e2) / 2 end
  local cam1 = m + side * H.knob(3, 3.2) + (headC - m).Unit * H.knob(4, 1.0) + V3(0, H.knob(5, 2.2), 0)
  local cam = cam0:Lerp(cam1, tilt)
  local aim = (hp + V3(0, -0.1, 0)):Lerp(m:Lerp(headC, H.knob(6, 0.72)) + V3(0, H.knob(7, 0), 0), tilt)
  if S._cRumble then S._cRumble.Rate = 0 end
  return look(cam, aim), lerp(42, H.knob(8, 60), tilt), 0.001 + 0.005 * sm(0.3, dur, lt) + 0.02 * (tilt - sm(1.05, 1.4, lt))
end, {far = 0.25, focus = function(lt) return lerp(3, 14, sm(0.72, 1.12, lt)) end, focusR = 6})

-- ===================== 849 dragon opened its eyes (CLIFF: the huge gold eye snaps open, the kid tiny in its reflection; hard cut on "eyes.") =====================
local OPEN = 100.42
mk(849, "ct_freeze", function(lt, dur, S, t)
  local aw = sm(OPEN, OPEN + 0.12, t)
  local E = H.frozenSquare(t, {awake = aw})
  local eye, ep = E and H.eye(E, 1) or O, nil
  if E then eye, ep = H.eye(E, 1) end
  local out = V3(0, 0, 1)
  -- outward from the side of the head: from the other eye through this one, swung a little forward (a 3/4 view of the eye)
  -- straight down the eye's own gaze: from the globe centre through the pupil
  if ep and E then
    local pm = E.Model:FindFirstChild("Pupil 1")
    if pm then out = (pm:GetBoundingBox().Position - ep.Position).Unit end
    out = (out + V3(0, H.knob(1, 0.25), 0)).Unit
  end
  -- the kid's reflection on the cornea (a tiny dark copy, standing on the dragon's back behind the camera)
  local ref = S._cRef
  if ref then ref:PivotTo(CFrame.lookAt(eye + out * H.knob(6, 2.25) + V3(0, H.knob(7, -0.35), 0), eye + out * 10)); H.hide(ref, aw < 0.6) end
  local z = sm(OPEN, OPEN + 0.08, t)
  local cam = eye + out * H.knob(2, 9.6) + V3(0, H.knob(3, 0), 0)
  return look(cam, eye + out * 1.2), lerp(H.knob(4, 34), H.knob(4, 34) * 0.95, z), 0.0006 + 0.01 * (z - sm(OPEN + 0.08, OPEN + 0.4, t))
end, {init = function(S)
  local f = H.props()
  local kd = true
  if kd then
    for _, o in ipairs(f:GetChildren()) do if o.Name == "KidReflection" then o:Destroy() end end
    -- a tiny mirror image of the kid (built from simple parts: copper hair, sky-blue tunic, apron, broom), facing out of the eye
    local m = K.model("KidReflection", f)
    local sc = H.knob(5, 0.55)
    local function bx(n, sz, p, col) local q = K.part(m, n, sz * sc, CF(p * sc), col, Enum.Material.SmoothPlastic); q.CanQuery = false; q.CastShadow = false; q.Transparency = 0.15; return q end
    local function bl(n, d, p, col) local q = K.ball(m, n, d * sc, p * sc, col, Enum.Material.SmoothPlastic); q.CanQuery = false; q.CastShadow = false; q.Transparency = 0.15; return q end
    bl("Head", 0.3, V3(0, 0.78, 0), C(250, 214, 184)); bl("Hair", 0.33, V3(0, 0.84, 0.04), C(214, 110, 52))
    bx("Tunic", V3(0.34, 0.32, 0.18), V3(0, 0.47, 0), C(140, 200, 250)); bx("Apron", V3(0.26, 0.3, 0.02), V3(0, 0.44, -0.1), C(250, 242, 222))
    bx("ArmL", V3(0.09, 0.3, 0.09), V3(-0.22, 0.47, 0), C(140, 200, 250)); bx("ArmR", V3(0.09, 0.3, 0.09), V3(0.22, 0.5, 0), C(140, 200, 250))
    bx("LegL", V3(0.12, 0.3, 0.12), V3(-0.08, 0.15, 0), C(90, 80, 84)); bx("LegR", V3(0.12, 0.3, 0.12), V3(0.08, 0.15, 0), C(90, 80, 84))
    bx("Broom", V3(0.035, 0.95, 0.035), V3(0.3, 0.55, -0.04), C(220, 180, 120)); bl("Straw", 0.16, V3(0.3, 0.08, -0.04), C(250, 226, 150))
    bl("Bag", 0.2, V3(-0.2, 0.72, 0.06), C(255, 214, 90))
    m.WorldPivot = CF()
    S._cRef = m
  end
end, pad = 0.1, far = 0.5, focus = 7.3, focusR = 1.8})

return L
