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
-- V4 (Astra item 2): the landing has weight. The last bit of the descent is on screen (about 15 studs in the first 7 frames, wings high,
-- legs reaching), touchdown on 84.976, the legs take the load (body drops, knees bend, peak 0.12 s after), a dust ring rolls out and
-- passes the boy, the nearest townsfolk back away first (staggered by distance), a short camera shake on touchdown. Story clock t (x0.5).
mk(948, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  local TD = T.land
  local function stag(d) return sm(TD - 0.04 + (d - 12) * 0.011, TD + 0.42 + (d - 12) * 0.011, t) end
  H.crowd(t, "back", {from = LAND, at = LAND, uFn = stag, backFn = function(d) return 7 * stag(d) end})
  local h = heroStill(S, t)
  if h then H.heroAura(S, h, t, {poolAt = STOP}) end
  local fall = clamp((TD - t) / H.knob(8, 0.14), 0, 1)
  local hgt = H.knob(9, 18) * fall ^ 1.25
  local x = math.max(0, t - TD)
  local load = (t > TD) and H.knob(10, 2.2) * (x / 0.12) * math.exp(1 - x / 0.12) or 0
  local p = LAND + V3(0, hgt, -hgt * 0.3)
  local E = H.dragonPose({root = CFrame.lookAt(p, p + V3(0, 0, 1)), clock = 1, wings = 1 - 0.12 * sm(TD, TD + 0.6, t),
    air = 0.55 * (1 - sm(TD - 0.1, TD, t)), awake = 1, load = load})
  H.dragonPaint("grey")
  -- the dust ring from its feet (the boom rig, ring image kept faint): passes him (18.6 studs) about 0.3 s story after touchdown
  local dh = H.boom()
  if t > TD then
    local a = 1 - sm(TD + 0.3, TD + 0.62, t)
    X.boomSet(dh, LAND + V3(0, 0, 2), 5 + 30 * sm(TD, TD + 0.45, t), a)
    dh.il.ImageTransparency = 1 - 0.22 * a
    -- denser, brighter dust than the boom (it must read at night, rolling past him)
    for _, q in ipairs(dh.puffs or {}) do
      q.e.Rate = 34 * a; q.e.LightEmission = 0.35
      q.e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(0.5, 3.8), NumberSequenceKeypoint.new(1, 5.2)})
      q.e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.6, 0.62), NumberSequenceKeypoint.new(1, 1)})
    end
  else X.boomSet(dh, LAND, 0, 0) end
  local shake = 0.001 + H.knob(11, 0.006) * ((t > TD) and math.exp(-x / 0.12) or 0)
  local cam = STOP + V3(H.knob(1, -12), H.knob(2, 1.6), H.knob(3, 17))
  return look(cam, STOP + V3(H.knob(4, 1), H.knob(5, 12), H.knob(6, -12))), H.knob(7, 82), shake
end, {far = 0.0, focus = 30, focusR = 80, over = {dof = false}})

-- ===================== 955 its eyes opened, silver (head-on, symmetrical; the colour floods back from the eyes) =====================
mk(955, "au_night", function(lt, dur, S, t)
  H.park(S, {})
  H.world(S, t)
  H.crowd(t, "back", {u = 1, from = LAND, back = 9})
  local sf = H.starfall(); X.starfallSet(sf, STOP, 0, {})
  local open = sm(T.opened - 0.1, T.opened + 0.35, t)
  local E = dragonAt(S, t, {wings = 0.6, lower = 1, awake = open})
  local wave = sm(T.opened, T.opened + 1.2, t)
  local em = H.dragonEyes() or (STOP + V3(0, 2.7, -9))
  if open > 0.3 then H.dragonPaint("wave", wave, em) else H.dragonPaint("grey") end
  H.dragonSilver(sm(T.opened - 0.05, T.opened + 0.2, t), {t = t, gs = H.knob(8, 2.0), gop = H.knob(9, 2.0), topa = 1.4, len = 2.6, flow = V3(0, 0.7, -1)})
  local push = sm(0, dur, lt) + 0.02 * sm(T.opened - 0.05, T.opened + 0.1, t)
  local cam = em + V3(H.knob(1, 0), H.knob(2, 1.4), lerp(H.knob(3, 15), 13.2, push))
  return look(cam, em + V3(0, H.knob(5, 0.4), 0)), H.knob(7, 56), 0.001
end, {far = 0.25, focus = 7, focusR = 5})

-- ===================== 949 and its wings covered the falling stars (worm's-eye beside him, up into the wing roof) =====================
mk(949, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = LAND})
  local h = heroStill(S, t, {neck = {0.06, 0, 0}})
  local u = sm(0, dur, lt)
  local cam = STOP + V3(H.knob(1, 2.6), H.knob(2, 1.0), H.knob(3, 7.5) + 1.2 * u)
  if h then H.heroAura(S, h, t, {poolAt = STOP, starMult = 2.4, starR = 12, cam = cam, gs = 1.3, gop = 1.6, flow = V3(0, 0.8, -0.6)}) end
  local E = dragonAt(S, t, {wings = lerp(0.55, 1, sm(0, dur - 0.2, lt)), gaze = STOP + V3(0, 3, 0)})
  H.dragonPaint("grey")
  return look(cam, STOP + V3(H.knob(4, -0.6), H.knob(5, 13), H.knob(6, -14))), H.knob(7, 92), 0.0004
end, {far = 0.0, focus = 20, focusR = 60, over = {dof = false}})

-- ===================== 950 the whole town backed away (over the king's shoulder on the balcony, pulling back) =====================
mk(950, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  local u = sm(0, dur, lt)
  H.crowd(t, "back", {u = 0.3 + 0.7 * u, from = LAND, back = 2 + 10 * u})
  local cam = STOP + V3(H.knob(1, 9), H.knob(2, 1.6), H.knob(3, 13)) + V3(0, 0, 1.0 * u)
  local h = heroStill(S, t)
  if h then H.heroAura(S, h, t, {poolAt = STOP, cam = cam}) end
  local E = dragonAt(S, t, {wings = 1, gaze = STOP + V3(0, 3, 0)})
  H.dragonPaint("grey")
  return look(cam, STOP + V3(H.knob(4, -3), H.knob(5, 6.5), H.knob(6, -10))), H.knob(7, 84), 0.0005
end, {far = 0.05, focus = 15, focusR = 40, camClear = 5, over = {dof = false}})

-- ===================== 951 I still didn't turn around =====================
-- V4 (Astra item 2): the dragon bows ONCE. Its head stays HIGH here (v3 had the snout beside him, then upright again at 91.47):
-- low frontal medium, the dragon standing tall behind him, head up and looking down at him; a wing's shadow crosses his face
-- (an out-of-frame wing-shaped card between the sun and his head, swept across while the wings lift). He blinks; he never turns.
local function wingShadow(h, u)
  -- (under Props: every shot's init clears it, so the key light never leaks into another shot)
  local P_ = X.sub("Props"); local f = P_:FindFirstChild("WingShadow")
  if not f then f = Instance.new("Folder"); f.Name = "WingShadow"; f.Parent = P_ end
  local w, key = f:FindFirstChild("Card"), f:FindFirstChild("Key")
  if not w then
    w = Instance.new("Model"); w.Name = "Card"
    local function pc(nm, sz, cf)
      local q = Instance.new("Part"); q.Name = nm; q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false
      q.Size = sz; q.Color = C(18, 18, 22); q.Material = Enum.Material.SmoothPlastic; q.CastShadow = true; q.CFrame = cf; q.Parent = w; return q
    end
    local base = pc("Membrane", V3(2.4, 5, 0.2), CF(0, 0, 0))
    for k = 1, 3 do pc("Finger" .. k, V3(0.3, 3.4, 0.2), CF(1.4, -0.3 + 1.6 * (k - 2), 0) * ANG(0, 0, rad(-30 + 15 * (k - 2)))) end
    w.PrimaryPart = base; w.Parent = f
    key = Instance.new("Part"); key.Name = "Key"; key.Anchored = true; key.CanCollide = false; key.CanQuery = false; key.CanTouch = false
    key.Transparency = 1; key.CastShadow = false; key.Size = V3(0.2, 0.2, 0.2)
    local sl = Instance.new("SpotLight"); sl.Brightness = H.knob(15, 4); sl.Range = 45; sl.Angle = 24; sl.Shadows = true; sl.Color = C(205, 214, 255); sl.Face = Enum.NormalId.Front; sl.Parent = key
    key.Parent = f
  end
  if not h then return end
  local head = h:FindFirstChild("Head"); local hp = head and head.Position or (STOP + V3(0, 4.3, 0))
  local sd = game:GetService("Lighting"):GetSunDirection()
  -- a cool moon key from the sun's side, 30 studs out (out of the narrow portrait frame, off to his left); the wing card 18 studs out,
  -- swept along X: its shadow (x2.5) crosses his face
  key.CFrame = CFrame.lookAt(hp + sd * 30, hp)
  if u <= 0 or u >= 1 then w:PivotTo(CF(0, -500, 0)); return end
  local c = hp + sd * 18 + V3(lerp(-3.5, 3.5, u), 0, 0)
  w:PivotTo(CFrame.lookAt(c, c - sd))
end
mk(951, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "back", {u = 1, from = LAND, back = 12})
  local blink = sm(0.55, 0.7, lt) * (1 - sm(0.85, 1.0, lt))
  local h = heroStill(S, t, {face = (blink > 0.5) and "blink" or "unbothered"})
  local cam = STOP + V3(H.knob(1, 0.5), H.knob(2, 2.6), H.knob(3, 8.2))
  if h then H.heroAura(S, h, t, {poolAt = STOP, cam = cam, gs = 1.3, gop = 1.5, flow = V3(0.4, 0.7, -1), eyes = 1 - blink}) end
  local E = dragonAt(S, t, {wings = lerp(0.6, 1, sm(0.15, 1.2, lt)), gaze = STOP + V3(0, 3, 0)})
  H.dragonPaint("grey")
  wingShadow(h, sm(H.knob(13, 0.25), H.knob(14, 1.05), lt))
  return look(cam, STOP + V3(H.knob(4, 0.6), H.knob(5, 7.5), H.knob(6, -4))), H.knob(7, 64), 0.0002
end, {far = 0.25, focus = 8, focusR = 6})

-- ===================== 952 That dragon had never bowed, not even to the king (it rears; extreme low; the king waves at 93.15) =====================
mk(952, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero", "King"})
  H.world(S, t)
  H.crowd(t, "back", {u = 1, from = LAND, back = 12})
  local h = heroStill(S, t)
  if h then H.heroAura(S, h, t, {poolAt = STOP}) end
  local E = dragonAt(S, t, {wings = 0.55, gaze = LAND + V3(0, 40, 40)})
  H.dragonPaint("grey")
  local B = K.O.balcony
  local wave = sm(T.kingWave - 0.15, T.kingWave + 0.1, t)
  local kg = act(S, "King"); if kg then H.place(kg, B + V3(0, -1.0, 0.6), B + V3(0, -1, 20)); pose(kg, mix(P.gripRail, P.armsWide, wave, t, 1)); face(kg, "shout") end
  -- a steady tilt from the chest up the neck to the proud head (no whip): fixed points, not the moving eyes
  local u = sm(0, dur - 0.4, lt)
  local cam = STOP + V3(H.knob(1, 3.0), H.knob(2, 0.5), H.knob(3, 5))
  local aim = (LAND + V3(0, 8, 6)):Lerp(LAND + V3(H.knob(4, 0), H.knob(5, 26), H.knob(6, 12)), u)
  return look(cam, aim), H.knob(7, 80), 0.0004
end, {far = 0.0, focus = 30, focusR = 80, over = {dof = false}})

-- ===================== 953 The dragon lowered its head to the cobbles (crane down WITH the head, beside its eye) =====================
mk(953, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "back", {u = 1, from = LAND, back = 12})
  local h = heroStill(S, t)
  if h then H.heroAura(S, h, t, {poolAt = STOP}) end
  local low = sm(0, dur - 0.15, lt)
  local E = dragonAt(S, t, {wings = 0.6, lower = low})
  H.dragonPaint("grey")
  local mid, a, b = H.dragonEyes()
  local em = mid or (STOP + V3(0, 3, -9))
  local side = V3(H.knob(1, -9.5), H.knob(2, 0.8), H.knob(3, 0.5))
  return look(em + side, em + V3(H.knob(4, 1.5), H.knob(5, -0.8), H.knob(6, 0.8))), H.knob(7, 62), 0.0005
end, {far = 0.1, focus = 8, focusR = 12})

-- ===================== 954 and closed its golden eyes (three-quarter on the head, locked; the boy small past the snout; silence) =====================
mk(954, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "back", {u = 1, from = LAND, back = 12})
  local h = heroStill(S, t)
  if h then H.heroAura(S, h, t, {poolAt = STOP}) end
  local shut = sm(K.LS[54] + 0.25, T.closed, t)
  local E = dragonAt(S, t, {wings = 0.6, lower = 1, awake = 1 - shut})
  H.dragonPaint("grey")
  local em = H.dragonEyes() or (STOP + V3(0, 3, -9))
  local cam = em + V3(H.knob(1, -6), H.knob(2, 2.0), H.knob(3, -6))
  local aim = em:Lerp(STOP + V3(0, 3, 0), H.knob(8, 0.45)) + V3(H.knob(4, 0), H.knob(5, -0.3), H.knob(6, 0))
  return look(cam, aim), H.knob(7, 56), 0.0002
end, {far = 0.15, focus = 10, focusR = 8})

-- ===================== 956 the same silver as mine =====================
-- V4 (Astra item 4): a FRESH close two-shot in which both are clearly silver-eyed: the boy frontal (his silver eyes to the lens) and
-- the dragon's lowered head right beside him, turned to the lens so its silver eye reads; red kept down, the silver up. He smiles.
mk(956, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "back", {u = 1, from = LAND, back = 12})
  local smile = sm(0.6, 1.1, lt)
  local h = heroStill(S, t, {face = (smile > 0.5) and "smirk" or "unbothered"})
  local headAt = STOP + V3(H.knob(8, 4.4), H.knob(9, 3.7), H.knob(10, -2.6))
  local E = H.dragonPose({root = CFrame.lookAt(LAND, LAND + V3(0, 0, 1)), clock = 1, wings = 0.6, awake = 1, lower = 1, lowerAt = L.lowerFor(headAt), headYaw = rad(H.knob(11, -42))})
  H.dragonPaint("silver")
  local u = sm(0, dur, lt)
  local cam = STOP + V3(H.knob(1, 2.0), H.knob(2, 4.4), H.knob(3, 10.5) - 0.6 * u)
  if h then H.heroAura(S, h, t, {poolAt = STOP, cam = cam, gs = 1.4, gop = 1.6, flow = V3(0, 0.8, -1)}) end
  H.dragonSilver(1, {t = t, gs = 1.8, gop = 1.8, topa = 1.3, len = 2.4, flow = V3(0, 0.8, -1), cam = cam})
  return look(cam, STOP + V3(H.knob(4, 2.2), H.knob(5, 4.0), H.knob(6, -1.0))), H.knob(7, 58), 0.0002
end, {far = 0.5, focusR = 3.5, focus = function(lt, dur) return 10.8 end})

-- ===================== 957 the king's dragon was not the king's anymore (low, dead centre, symmetrical; wings open; silver rain; the collar falls) =====================
-- the gold crest collar (a prop of its own once it unclasps): a gold band, rivets, and the royal sun crest
local function collarProp(S)
  local c = S._collar; if c and c.Parent then return c end
  local m = K.model("CrestCollar", X.sub("Props"))
  local R = 2.4
  K.ring(m, "Band", CF(), R, 0.9, C(226, 176, 64), Enum.Material.Metal, 36)
  K.ring(m, "BandEdge", CF(0, 0.42, 0), R + 0.05, 0.22, C(255, 214, 110), Enum.Material.Metal, 36)
  for k = 0, 11 do local a = k / 12 * 2 * pi; K.ball(m, "Rivet", 0.28, (CF(cos(a) * (R + 0.42), 0.1, sin(a) * (R + 0.42))).Position, C(255, 226, 140), Enum.Material.Foil) end
  -- the crest: a sun disc with rays, standing up off the band
  local cr = CF(0, 0.3, -R - 0.3)
  local d = K.part(m, "Crest", V3(0.24, 1.4, 1.4), cr * CF(0, 0.7, 0) * ANG(0, rad(90), 0), C(255, 206, 80), Enum.Material.Metal, Enum.PartType.Cylinder)
  for k = 0, 7 do local a = k / 8 * 2 * pi; K.part(m, "CrestRay", V3(0.2, 0.45, 0.12), cr * CF(cos(a) * 0.95, 0.7 + sin(a) * 0.95, 0) * ANG(0, 0, a - pi / 2), C(255, 214, 100), Enum.Material.Metal) end
  K.ball(m, "CrestGem", 0.36, (cr * CF(0, 0.7, -0.14)).Position, C(150, 30, 50), Enum.Material.Glass)
  m.WorldPivot = CF()
  S._collar = m
  return m
end
-- F (Gate 1 review): a low angle, the hero BIG in the foreground and the dragon's lowered head right beside him at his height,
-- both silver-eyed faces to camera; the wings open behind; a silver star rain; the gold collar falls into the foreground.
-- headAt = where the head should sit (world); AUEmber puts the head 16.5 local units (x0.42) short of lowerAt, toward its neck base,
-- at lowerAt.Y - 0.64 local: so lowerAt = headAt + outward * 6.93 + (0, 0.27, 0).
local function lowerFor(headAt)
  local base = LAND + V3(0, 11, 5)
  local d = V3(headAt.X - base.X, 0, headAt.Z - base.Z).Unit
  return headAt + d * (16.5 * 0.42) + V3(0, 0.64 * 0.42, 0)
end
L.lowerFor = lowerFor
mk(957, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "back", {u = 1, from = LAND, back = 12})
  local h = heroStill(S, t, {face = "smirk", neck = {-0.06, rad(-8), 0.04}})
  local cam0 = STOP + V3(H.knob(4, 2.6), H.knob(5, 1.75), H.knob(6, 5.4))
  local flow = V3(H.knob(15, 0.35), 0.8, -0.5)
  if h then H.heroAura(S, h, t, {poolAt = STOP, pool = H.knob(16, 3.6), starMult = H.knob(17, 6), starR = 12, cam = cam0, rim = 0, gs = 1.4, gop = 1.6, topa = 1.4,
    flow = flow, trailLen = 3.0}) end
  local headAt = STOP + V3(H.knob(1, 4.0), H.knob(2, 3.4), H.knob(3, -9.5))
  local mv = 1
  local la = lowerFor(headAt)
  local E = H.dragonPose({root = CFrame.lookAt(LAND, LAND + V3(0, 0, 1)), clock = 1, wings = lerp(0.6, 1, sm(0, 2.0, lt)), awake = 1, lower = 1, lowerAt = la, headYaw = rad(H.knob(13, -46)), headRoll = rad(H.knob(14, 0))})
  H.dragonPaint("silver")
  H.dragonSilver(1, {t = t, len = 2.0, gs = H.knob(18, 2.2), gop = 1.8, topa = 1.4, flow = flow, cam = cam0})
  -- the collar unclasps (103.9), slides off the lowered neck, lands in the foreground (104.31), crest up
  local col = E and E.Model:FindFirstChild("Riveted furnace collar")
  local cp = collarProp(S)
  if t >= T.collar0 then
    if col then H.hide(col, true) end
    local u = clamp((t - T.collar0) / (T.collar1 - T.collar0), 0, 1)
    local top = STOP + V3(4.5, 6, -5)
    local land = STOP + V3(H.knob(11, 3.4), 0.4, H.knob(12, -1.6))
    local p = top:Lerp(land, u * u)
    local tilt = ANG(rad(70) * (1 - u), rad(20) * (1 - u), 0)
    cp:PivotTo(CF(p) * ANG(0, rad(H.knob(19, 148)), 0) * tilt * ANG(rad(-6), 0, rad(4)))
  else
    if col then H.hide(col, false) end
    cp:PivotTo(CF(0, -500, 0))
  end
  -- a slow pull back and down, stopping at 105.25 (lt 2.36), then the hold
  local u = sm(0, 2.36, lt)
  local cam = cam0 + V3(0, -0.15 * u, 1.4 * u)
  return look(cam, STOP + V3(H.knob(7, 0.6), H.knob(8, 3.8), H.knob(9, -5))), lerp(H.knob(10, 70), H.knob(10, 70) + 6, u), 0.001
end, {far = 0.0, focus = 8, focusR = 40, over = {dof = false}})

return L
