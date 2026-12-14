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
local LFX = H.LF          -- 12-13 v3 realism layer (AULife)
local STOP = K.O.stop
local T = K.T
local mk = function(n, light, fn, o) return H.mk(L, n, light, fn, o) end
local act, pose, mix, face, add = H.act, H.pose, H.mix, H.face, H.add
local function roll(cf, deg) return cf * ANG(0, 0, rad(deg)) end
local function heroWalk(S, t, o)
  o = o or {}
  local h = act(S, "Hero"); if not h then return nil end
  local p, v = H.heroAt(t)
  local d = o.dir or H.heroDir(t)
  -- 12-13 v3 Gate B: he walks at a natural stroll inside the shot (2.6 studs/s), anchored on the story path at the shot's middle
  local moving = (v > 0.2 or o.walk) and true or false
  local VN = o.vn or 2.6
  local dist = 0
  if moving and S._tmid then dist = (t - S._tmid) * VN; p = H.heroAt(S._tmid) + d * dist end
  H.place(h, p, p + d)
  CA.handsIn(h, true)
  if LFX then
    local pre = ({down = {lid = 0.62, look = Vector2.new(0, 0.9)}, smirk = {smirk = 0.6, lid = 0.4}})[o.face or ""] or {}
    local addN = o.neck or (o.tilt and {0, 0, o.tilt}) or nil
    local lo = {dist = moving and dist or nil, v = moving and VN or nil, add = addN and {neck = addN} or nil, lid = pre.lid, look = pre.look, smirk = pre.smirk}
    if o.live then for k2, v2 in pairs(o.live) do lo[k2] = v2 end end      -- v4b: jaw / press / mouth size / hay on top
    H.heroLive(h, t, lo)
  else
    local spec = add(P.pockets, moving and H.stroll(t * 0.72, o.amp or 0.9) or {})
    if o.neck then spec = add(spec, {neck = o.neck}) end
    if o.tilt then spec = add(spec, {neck = {0, 0, o.tilt}}) end
    pose(h, spec); face(h, o.face or "unbothered")
  end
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
  if h then H.heroAura(S, h, t, {trailLen = H.knob(11, 4.4), drift = V3(0, 0.6, 0) - d * 0.6, curl = 1.0, wscale = 1.3, gs = 1.3, gop = 1.6, light = 0.3, topa = 1.5, flow = V3(0, 0.75, 0) - d * 0.7}) end
  local head = h and h:FindFirstChild("Head") and h.Head.Position or (p + V3(0, 4.3, 0))
  local left = V3(d.Z, 0, -d.X)                  -- his left side (facing d)
  local a = rad(H.knob(4, 52) - 14 * tilt)            -- 52 degrees off his left toward his front, arcing against the tilt
  local side = left * cos(a) + d * sin(a)
  local cam = head + side * H.knob(1, 3.6) + V3(0, H.knob(2, -0.85), 0)
  return look(cam, head + V3(0, H.knob(5, 0.25), 0) - d * H.knob(6, 0.4)), H.knob(7, 62), 0.001
end, {far = 0.5, focus = 2.6, focusR = 1.6})

-- 12-13 v3: the noon sky goes black as a SKY EVENT, not a filter: the black opens at the zenith and pours outward; the sunlight drains and
-- slides lower (the shadows swing round and stretch long across the cobbles); the ambient cools; stars come out one by one; a pale rim of
-- light stays on the horizon above the roofs. The crowd looks up (staggered, eyes first). He keeps walking (real stroll legs).
mk(933, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  _G.AUPEBR = 18                                 -- no pebble right at the wide lens (it read as a second moon)
  local u = sm(T.sky - 0.05, T.sky + 1.35, t)
  if H.LK then K.light("au_night", H.LK.skyLight(u, {clock = 12.6, br = 3.0, ex = -0.06})) end
  H.world(S, t)
  H.crowdLife(t, "gasp", {lookAt = O + V3(0, 60, 0), start = T.sky + 0.1})
  local h = act(S, "Hero")
  local p0, _ = H.heroAt(56.381); local d = H.heroDir(56.381)
  local VN = 2.4
  local p = p0 + d * VN * lt
  if h then
    H.place(h, p, p + d)
    CA.handsIn(h, true)
    H.heroAura(S, h, t)
    H.heroLive(h, t, {dist = VN * lt, v = VN, lid = 0.42, seed = 2.9})
  end
  H.perch(S, t, {up = sm(0.4, 1.2, lt)})
  local back = -d
  local cam = p + back * H.knob(1, 1.6) + V3(H.knob(2, 0.5), H.knob(3, 0.45), 0)
  local tiltUp = LFX and LFX.ease(-0.1, dur, lt, 0, 0.02) or sm(-0.1, dur, lt)
  local aim = (p + back * 30 + V3(-10, 22, 0)):Lerp(cam + V3(-3, 60, -14), tiltUp)
  aim = aim:Lerp(O + V3(-16, 60, -86), 0.5)
  return look(cam, aim), H.knob(7, 96), 0.0012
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
-- ===================== 932 silver light trailed from my eyes like smoke (still slow: rear 3/4, low, pulling back; the ribbons stream to the lens) =====================
mk(932, "au_drain", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local ts = T.slow0 + (K.LS[32] - T.slow0) * 0.6 + lt * 0.6
  local h, p, d = heroWalk(S, ts, {amp = 0.55, neck = {-0.02, 0, -0.13}})
  local right = V3(-d.Z, 0, d.X)
  local head = h and h:FindFirstChild("Head") and h.Head.Position or (p + V3(0, 4.4, 0))
  local u = sm(0, dur, lt)
  local a = rad(H.knob(4, 48))
  local side = right * cos(a) + d * sin(a)
  local cam = head + side * lerp(H.knob(1, 3.4), H.knob(2, 5.2), u) + V3(0, H.knob(3, -0.9), 0)
  if h then H.heroAura(S, h, t, {trailLen = H.knob(11, 4.8), life = 0.9, drift = V3(0, 0.9, 0), curl = 1.0, wscale = 1.3, gs = 1.3, gop = 1.6, topa = 1.6, light = 0.3,
    flow = V3(0, 0.8, 0) - d * 0.6, cam = cam}) end
  return look(cam, head + V3(0, H.knob(5, 0.45), 0) - d * 0.5), H.knob(7, 62), 0.0006
end, {far = 0.3, focus = 3.6, focusR = 3})

-- ===================== 937 the prince's gold aura flickered (frontal medium, slightly high, slow push; two dips) =====================
mk(937, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local hp0 = H.heroAt(t)
  local toH = (hp0 - H.PRINCE); toH = V3(toH.X, 0, toH.Z).Unit
  local pr = act(S, "Prince")
  local up = sm(0.15, 0.7, lt)
  if pr then
    H.place(pr, H.PRINCE, H.PRINCE + toH * 10)
    pose(pr, add(mix(P.stand, P.lookup, up, lt, 3), {neck = {-0.25 * up, 0, 0}}))
    H.fc(pr, {JawDrop = 0.25, LeftInnerBrowRaiser = 0.9, RightInnerBrowRaiser = 0.9, LeftUpperLidRaiser = 0.6, RightUpperLidRaiser = 0.6})
    H.key(pr, 1)
  end
  H.world(S, t, {pillarMul = H.knob(9, 0.25)})
  S._cover = {ex = -0.25, bloom = 0.25, bthr = 2.0}
  H.crowd(t, "gasp", {at = hp0})
  local h = heroWalk(S, t)
  if h then H.heroAura(S, h, t) end
  local push = sm(0, dur, lt)
  local side = V3(toH.Z, 0, -toH.X)
  local cam = H.PRINCE + toH * lerp(H.knob(1, 12), H.knob(2, 10.5), push) + side * H.knob(4, 1.5) + V3(0, H.knob(3, 4.8), 0)
  return look(cam, H.PRINCE + V3(0, H.knob(5, 5.2), 0)), H.knob(7, 44), 0.0006
end, {far = 0.2, focus = 7, focusR = 30})

-- 12-13 v3: THE STICK-IT, alive and real. He says it quietly: true lip sync on his live face (open/close per syllable, round on o/u, lips
-- pressed on m/b/p), the head nods a hair on the stressed words; half-lidded; between the lines a slow blink and a glance toward the prince
-- (eyes only); on "to." the corner of his mouth lifts and holds. Breathing under it, hair and hay move with the jaw. The silver eye glow is
-- real light on his cheeks, the hay and the neckerchief.
mk(946, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowdLife(t, "gasp", {at = STOP, lookAt = STOP + V3(0, 4, 0)})
  local h = act(S, "Hero")
  local cam
  if h then
    H.place(h, STOP, STOP + V3(0, 0, 1))
    CA.handsIn(h, true)
    local head = h:FindFirstChild("Head") and h.Head.Position or (STOP + V3(0, 4.4, 0))
    cam = head + V3(H.knob(1, 1.2), H.knob(2, -0.3), H.knob(3, 2.4))      -- v4b: closer (was 1.7, -0.35, 3.2)
    H.heroAura(S, h, t, {poolAt = STOP, gs = 0.8, gop = 0.9, light = 0.32, topa = 1.0, flow = V3(-0.5, 0.6, -1), trailLen = 3.0, cam = cam})
    local j = LFX and select(1, LFX.lip("Hero", t)) or 0
    -- beats: the slow blink between the lines (82.18-82.42), a glance (eyes only) toward the prince 82.25-82.5, the smirk from "to."
    local slowBlink = LFX and LFX.env(t, 82.16, 82.46, 0.12, 0.14) or 0
    local glance = LFX and LFX.env(t, 82.3, 82.62, 0.05, 0.08) or 0
    local smirk = sm(T.stickTo + 0.12, T.stickTo + 0.5, t)
    local nod = LFX and (LFX.env(t, 81.18, 81.5, 0.1, 0.2) * 0.6 + LFX.env(t, 82.46, 82.75, 0.08, 0.2) + LFX.env(t, 83.12, 83.4, 0.06, 0.25) * 0.8) or 0
    H.heroLive(h, t, {base = P.pockets, add = {neck = {-0.05 - 0.035 * nod + 0.02 * j, rad(H.knob(10, 6)) + rad(1.5) * sin(t * 0.9), 0.01 * sin(t * 0.7)}},
      talk = "Hero", silver = true, lid = 0.43 + 0.57 * slowBlink, blink = slowBlink < 0.01, look = Vector2.new(0.75 * glance, -0.05), smirk = 0.62 * smirk,
      cock = 3 + 3 * smirk, lift = smirk, seed = 1.9, dart = 0.25, breath = 0.8, mk = H.knob(11, 1.85), gain = 1.15, hayJaw = 0.8})   -- v4b: lip shapes x1.5, the stalk rides the jaw
    return look(cam, head + V3(H.knob(4, 0.05), H.knob(5, -0.7), 0)), H.knob(7, 60), 0.0007
  end
  return look(STOP + V3(0, 4, 4), STOP + V3(0, 4, 0)), 50, 0
end, {far = 0.45, focus = 3, focusR = 1.6})

-- ===================== 947 Then the king's (the prince: mouth open, nothing to say; a huge shadow slides over him; he looks up) =====================
mk(947, "au_night", function(lt, dur, S, t)
  H.park(S, {"Prince"})
  H.world(S, t, {pillarMul = 0.5})
  H.crowd(t, "gasp", {at = STOP})
  local toH = (STOP - H.PRINCE); toH = V3(toH.X, 0, toH.Z).Unit
  local pr = act(S, "Prince")
  local sh = sm(T.shadow - 0.1, T.shadow + 0.3, t)
  local up = sm(T.shadow + 0.05, T.shadow + 0.4, t)
  S._cover = {ex = K.PRE.au_night.ex - 1.2 * sh * (1 - 0.3 * sm(T.shadow + 0.3, T.shadow + 0.6, t))}
  local head = H.PRINCE + V3(0, 4.1, 0)
  if pr then
    H.place(pr, H.PRINCE + toH * 1.6, H.PRINCE + toH * 10)
    pose(pr, add(mix(P.stand, P.lookup, up, lt, 3), {neck = {-0.25 * up, 0, 0}}))
    H.fc(pr, {JawDrop = 0.65, LeftBrowRaiser = 0.9, RightBrowRaiser = 0.9, LeftUpperLidRaiser = 0.8 + 0.2 * up, RightUpperLidRaiser = 0.8 + 0.2 * up})
    local hd = pr:FindFirstChild("Head"); if hd then head = hd.Position end
    H.key(pr, 1 - 0.5 * sh)
  end
  local side = V3(toH.Z, 0, -toH.X)
  local cam = head + toH * H.knob(1, 3.0) + side * H.knob(2, 0.6) + V3(0, H.knob(3, -0.35), 0)
  X.pebblesSet(H.pebbles(), 1, t, STOP, cam)
  return look(cam, head + V3(0, H.knob(5, 0.25), 0)), H.knob(7, 50), 0.0006 + 0.004 * sm(T.shadow, T.shadow + 0.2, t) * (1 - sm(T.shadow + 0.3, T.shadow + 0.7, t))
end, {far = 0.4, focus = 2.8, focusR = 2})

-- V4 (Astra item 8): WHO the gold aura bows to. Two-shots with both boys in frame, clear of the grey crowd (crowd on the sightlines hidden).
-- 938: the prince near at the left edge (his beam rising from behind him), the boy far at the right edge; the beam leans over to him.
-- 939: reversed, low: the boy near at one edge, the prince far at the other; the crown slows as it dips below his eyes and stops at his
-- boots on "bowed" (68.601), then he walks on. (The bend's ease-out and the bow point are in AUShot H.pillarAt / H.world.)
local function clearLine(segs, r)
  local pts = {}
  for _, sg in ipairs(segs) do for k = 0, 10 do pts[#pts + 1] = sg[1]:Lerp(sg[2], k / 10) end end
  H.hideNearAny(pts, r)
end
mk(938, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local hb = H.heroAt(T.bow)
  local dir = V3(hb.X - H.PRINCE.X, 0, hb.Z - H.PRINCE.Z).Unit
  local side = V3(dir.Z, 0, -dir.X)
  local pr = act(S, "Prince")
  local tow = sm(T.bend0 + 0.3, T.bow, t) * 2.0
  if pr then
    H.place(pr, H.PRINCE + dir * tow, H.PRINCE + dir * 10)
    pose(pr, mix(P.lookup, P.grab, sm(T.bend0, T.bend0 + 0.6, t), lt, 3)); H.fc(pr, {JawDrop = 0.55, LeftBrowRaiser = 1, RightBrowRaiser = 1, LeftUpperLidRaiser = 1, RightUpperLidRaiser = 1})
    H.key(pr, 1)
  end
  H.world(S, t, {pillarMul = H.knob(9, 0.75)})
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local h = heroWalk(S, t)
  if h then H.heroAura(S, h, t) end
  local u = sm(0, dur, lt)
  local cam = H.PRINCE + side * H.knob(1, 11) - dir * H.knob(2, 4) + V3(0, H.knob(3, 4.6), 0) + dir * 0.6 * u
  -- aim on the bisector of the two boys (prince near at one edge, the boy far at the other), tilted up for the arc
  local uP = (H.PRINCE + V3(0, 3, 0) - cam).Unit; local uB = (H.heroAt(t) + V3(0, 2.5, 0) - cam).Unit
  local aim = cam + (uP + uB).Unit * 10 + V3(0, H.knob(5, 2.2), 0)
  -- v4b (brief item 4): also clear the middle of the foreground wedge between the two boys (a grey townsperson stood there in v4), so the
  -- eye runs from the prince's beam straight to the boy
  local hb2 = H.heroAt(t)
  local function past(q, f) return cam + (q - cam) * f end
  clearLine({{cam, hb2}, {cam, H.PRINCE}, {cam, past(H.PRINCE:Lerp(hb2, 0.25), 1.6)}, {cam, past(H.PRINCE:Lerp(hb2, 0.5), 1.6)}, {cam, past(H.PRINCE:Lerp(hb2, 0.75), 1.6)}}, 3.5)
  return look(cam, aim), H.knob(7, 92), 0.0006
end, {far = 0.05, focus = 24, focusR = 60, camClear = 7, over = {dof = false, bloom = 0.25, bthr = 1.9}})
mk(939, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local hb = H.heroAt(T.bow)
  local dir = V3(hb.X - H.PRINCE.X, 0, hb.Z - H.PRINCE.Z).Unit
  local side = V3(dir.Z, 0, -dir.X)
  local pr = act(S, "Prince")
  if pr then
    H.place(pr, H.PRINCE + dir * 2.0, H.PRINCE + dir * 10)
    pose(pr, P.grab); H.fc(pr, {JawDrop = 0.6, LeftBrowRaiser = 1, RightBrowRaiser = 1, LeftUpperLidRaiser = 1, RightUpperLidRaiser = 1})
    H.key(pr, 3.5, C(255, 214, 150))
    -- v4b (brief item 4): the prince readable far away: a warm gold light on his whole body from the camera side (his own fading aura)
    local lp = S._prLight
    if lp then local hp = pr:FindFirstChild("HumanoidRootPart"); local c0 = hp and hp.Position or (H.PRINCE + V3(0, 2.5, 0)); lp.CFrame = CF(c0 + dir * 3.2 + V3(0, 1.2, 0)) end
  end
  H.world(S, t, {pillarMul = H.knob(9, 0.8)})
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local h = heroWalk(S, t)
  if h then H.heroAura(S, h, t) end
  local cam = hb + dir * H.knob(1, 4.6) - side * H.knob(2, 7) + V3(0, H.knob(3, 1.8), 0)      -- v4b: v4's angle (the crown's landing stays), a hair further back
  -- the boy near at one edge, the prince far at the other (not behind him): aim on the bisector, tilted up for the falling crown
  local uP = (H.PRINCE + V3(0, 3, 0) - cam).Unit; local uB = (hb + V3(0, 2.5, 0) - cam).Unit
  local aim = cam + (uP * 0.55 + uB * 0.45).Unit * 10 + V3(0, H.knob(5, 2.6), 0)
  -- v4b: nobody beside or behind the prince, nobody in the wedge between the two boys: he reads alone at the root of his beam, lit gold
  local function past(q, f) return cam + (q - cam) * f end
  clearLine({{cam, H.PRINCE}, {cam, hb}, {H.PRINCE + side * 5, H.PRINCE - side * 5}, {H.PRINCE, H.PRINCE - dir * 6},
    {cam, past(H.PRINCE:Lerp(hb, 0.3), 1.25)}, {cam, past(H.PRINCE:Lerp(hb, 0.55), 1.25)}, {cam, past(H.PRINCE:Lerp(hb, 0.8), 1.25)}}, 3.5)
  return look(cam, aim), H.knob(7, 88), 0.0004
end, {far = 0.0, focus = 8, focusR = 60, camClear = 4, over = {dof = false, bloom = 0.25, bthr = 1.9}, init = function(S)
  local p = X.invis(X.sub("Props"), "PrinceGold", CF(0, -500, 0), V3(0.2, 0.2, 0.2))
  local l = Instance.new("PointLight"); l.Color = C(255, 206, 120); l.Brightness = H.knob(12, 3.4); l.Range = 10; l.Shadows = false; l.Parent = p
  S._prLight = p
end})

local LECT = K.O.lectern
local function lectCF() return CFrame.lookAt(LECT, V3(O.X, 0, O.Z + 3)) end
-- 943 nobody has seen this aura." -- V4 (Astra item 7): the book STAYS ON THE GROUND (v3 had it back in her hands). The ground insert:
-- the same book where it fell in 941/942 (same spot, scale and angle), low over it; the night ink with its star pattern spreads over the
-- right-hand page; her skirt and shoes at the frame edge (a body in frame); then a slow tilt up past her to the boy far off.
mk(943, "au_night", function(lt, dur, S, t)
  H.park(S, {"Reader", "Book", "BlankBook"})
  H.world(S, t)
  H.hideNear(LECT, 6)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local cf0 = lectCF()
  local BP = LECT + V3(0.6, 0.33, 3.0)
  local rd = act(S, "Reader")
  local hp = H.heroAt(t)
  local rp = (cf0 * CF(0, 0, 2.3)).Position
  local toH = V3(hp.X - rp.X, 0, hp.Z - rp.Z).Unit
  if rd then
    H.place(rd, rp, rp + toH * 10)
    pose(rd, add(P.stand, {neck = {0.3, 0, 0}}))
    H.key(rd, 0.5, C(226, 230, 255))
  end
  local bk = act(S, "Book")
  if bk then
    if not bk:GetAttribute("Small") then bk:ScaleTo(bk:GetScale() * 0.5); bk:SetAttribute("Small", true) end
    bk:PivotTo(CF(BP) * ANG(0, rad(-12), 0) * ANG(0, 0, rad(-3)))
    -- the night ink (the blank book's ink + star pattern) laid over the right-hand page's swatches, spreading
    local pr = bk:FindFirstChild("PageR"); local g = pr and pr:FindFirstChild("Page"); local root = g and g:FindFirstChildOfClass("Frame")
    if root and not root:FindFirstChild("Ink") then
      local bb = act(S, "BlankBook"); local src
      if bb then for _, d in ipairs(bb:GetDescendants()) do if d:IsA("Frame") and d.Name == "Ink" then src = d; break end end end
      if src then local ink = src:Clone(); ink.ZIndex = 20; for _, d in ipairs(ink:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 21 end end; ink.Parent = root end
      if g then g.ZIndexBehavior = Enum.ZIndexBehavior.Global end
    end
    local ink = sm(H.knob(10, 0.1), H.knob(11, 1.5), lt)
    if root then for _, pg in ipairs(root:GetDescendants()) do
      if pg:IsA("Frame") and pg.Name == "Ink" then pg.Size = UDim2.fromScale(0.95 * ink, 0.95 * ink) end
      if pg:IsA("Frame") and pg.Name == "Star" then pg.BackgroundTransparency = 1 - sm(0.2, 0.9, ink) end
    end end
  end
  local bb = act(S, "BlankBook"); if bb then bb:PivotTo(CF(0, -400, 0)) end
  -- the camera: low over the book from the lectern side, her shoes at the edge; from 1.35 s a slow tilt up toward the boy far off
  local side = V3(toH.Z, 0, -toH.X)
  local cam = BP - toH * lerp(H.knob(1, 2.3), 1.9, sm(0, dur, lt)) + side * H.knob(2, 0.5) + V3(0, lerp(H.knob(3, 1.9), 1.6, sm(0, dur, lt)), 0)
  local up = sm(H.knob(12, 1.35), dur, lt)
  local aim = (BP + toH * 0.4):Lerp(hp + V3(0, 3.2, 0), up * H.knob(13, 0))   -- V4 filmed: no tilt (it ended on grey backs); a slow push on the page
  local sf = H.starfall(); X.starfallSet(sf, BP, 4 + lt, {mult = 1.3, radius = 7, t = t})
  return look(cam, aim), H.knob(7, 52), 0.0004
end, {far = 0.45, focus = function(lt, dur) return lerp(2.6, 2.3, sm(0, dur, lt)) end, focusR = 1.6, camClear = 4})

local STOP0 = K.O.stop
-- ===================== Gate 3: 934 936 940 941 942 944 945 =====================
-- 934 stars began to fall slowly around me: the share moment. The hero in colour, centred, low three-quarter front, hands in pockets,
-- the hay, silver eyes and trails; stars glinting as they fall all around him against the indigo sky; the grey crowd soft behind
mk(934, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local h, p, d = heroWalk(S, t, {amp = 0.6})
  local left = V3(d.Z, 0, -d.X)
  local a = rad(H.knob(4, 38))
  local dir = (d * math.cos(a) + left * math.sin(a)).Unit
  local push = sm(0, dur, lt)
  local head = h and h:FindFirstChild("Head") and h.Head.Position or (p + V3(0, 4.4, 0))
  local cam = p + dir * lerp(H.knob(1, 9.2), H.knob(2, 8.2), push) + V3(0, H.knob(3, 1.3), 0)
  if h then
    H.heroAura(S, h, t, {cam = cam, centreAt = function() return p end, starTau = 3.2 + lt, starMult = 2.4, starR = H.knob(8, 9),
      gs = 1.45, gop = 1.8, topa = 1.5, light = 0.3, trailLen = 3.4, flow = V3(0, 0.75, 0) - d * 0.7, rim = 0.6})
  end
  return look(cam, p + V3(0, H.knob(5, 4.6), 0)), H.knob(7, 64), 0.0005
end, {far = 0.45, focus = function(lt) return lerp(9.6, 8.6, lt / 2.4) end, focusR = 3, camClear = 4})

-- 936 the guards dropped their spears (low along the row from the cobbles, Dutch 10; one, two, three, four)
mk(936, "au_night", function(lt, dur, S, t)
  H.park(S, {"Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4"})
  H.world(S, t)
  H.crowd(t, "gasp")
  local t0 = K.LS[36]
  H.guards(S, t, {dropT = {t0 + 0.15, t0 + 0.5, t0 + 0.85, t0 + 1.2}, face = "shock"})
  for i = 1, 4 do local g = act(S, "Guard" .. i); if g then H.key(g, 0.8) end end
  local cam = O + V3(H.knob(1, 13), H.knob(2, 0.9), H.knob(3, -13.2))
  return roll(look(cam, O + V3(H.knob(4, -4), H.knob(5, 2.2), H.knob(6, -17.6))), 10), H.knob(7, 60), 0.0008
end, {far = 0.1, focus = 9, focusR = 12})

-- 940 I never looked back (frontal close-up, eye level, tracking back)
mk(940, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local pr = act(S, "Prince"); if pr then H.place(pr, H.PRINCE + (H.heroAt(t) - H.PRINCE).Unit * 1.6, (H.heroAt(t))); pose(pr, P.grab) end
  H.world(S, t, {pillarMul = 0.7})
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local h, p, d = heroWalk(S, t)
  local head = h and h:FindFirstChild("Head") and h.Head.Position or (p + V3(0, 4.4, 0))
  local cam = head + d * H.knob(1, 3.6) + V3(H.knob(2, 0.3), H.knob(3, -0.15), 0)
  if h then H.heroAura(S, h, t, {cam = cam, gs = 1.3, gop = 1.6, flow = V3(0, 0.7, 0) - d * 0.8}) end
  return look(cam, head + V3(0, H.knob(5, -0.5), 0)), H.knob(7, 50), 0.0005
end, {far = 0.45, focus = 3.6, focusR = 2})

-- 941 the town's old aura-reader dropped her book (over the book, push in to her face; tilt down with the book as it falls)
local LECT = K.O.lectern
local function lectCF() return CFrame.lookAt(LECT, V3(O.X, 0, O.Z + 3)) end
local BOOKP = LECT + V3(0.6, 0.33, 3.0)
mk(941, "au_night", function(lt, dur, S, t)
  H.park(S, {"Reader", "Book"})
  H.world(S, t)
  H.hideNear(LECT, 6)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local cf0 = lectCF()
  local rd = act(S, "Reader")
  local drop = sm(T.bookDrop - 0.05, T.bookDrop + 0.4, t)
  if rd then
    H.place(rd, (cf0 * CF(0, 0, 2.3)).Position, (cf0 * CF(0, 0, -6)).Position)
    pose(rd, mix(add(P.stand, {neck = {-0.12, 0, 0}, rs = {0.9, 0, 0.1}, re = {0.6, 0, 0}}), P.handsMouthR, sm(T.bookDrop - 0.2, T.bookDrop + 0.2, t), lt, 1))
    H.fc(rd, {JawDrop = 0.35 * drop, LeftUpperLidRaiser = 0.4 + 0.6 * drop, RightUpperLidRaiser = 0.4 + 0.6 * drop, LeftBrowRaiser = 0.5 + 0.5 * drop, RightBrowRaiser = 0.5 + 0.5 * drop})
    H.key(rd, 0.7, C(226, 230, 255))
  end
  local bk = act(S, "Book")
  if bk and not bk:GetAttribute("Small") then bk:ScaleTo(bk:GetScale() * 0.5); bk:SetAttribute("Small", true) end
  local deskCF = cf0 * CF(0, 4.5, -0.3) * ANG(rad(24), 0, 0)
  local floorCF = CF(BOOKP) * ANG(0, rad(-12), 0) * ANG(0, 0, rad(-3))
  if bk then
    local slide = cf0 * CF(0, 4.3, -1.6) * ANG(rad(60), 0, 0)
    local q = (drop < 0.35) and deskCF:Lerp(slide, drop / 0.35) or slide:Lerp(floorCF, ((drop - 0.35) / 0.65) ^ 2)
    bk:PivotTo(q)
  end
  local push = sm(0, T.bookDrop - K.LS[41], lt)
  local head = rd and rd:FindFirstChild("Head") and rd.Head.Position or (cf0 * CF(0, 4.4, 1.7)).Position
  local rp0 = (cf0 * CF(0, 0, 2.3)).Position
  local cam = V3(rp0.X, head.Y, rp0.Z) + V3(H.knob(1, -2.4), H.knob(2, 0.3), lerp(H.knob(3, 3.4), 2.9, push))
  local aim = head:Lerp(BOOKP + V3(0, 0.6, 0), sm(T.bookDrop + 0.05, T.bookDrop + 0.5, t))
  return look(cam, aim), H.knob(7, 50), 0.0006
end, {far = 0.3, focus = 5.5, focusR = 3, camClear = 6})

-- 942 she whispered, "In a thousand years, (close-up, eye level, a very slow push, shallow focus; lip sync from 73.453)
mk(942, "au_night", function(lt, dur, S, t)
  H.park(S, {"Reader", "Book"})
  H.world(S, t)
  H.hideNear(LECT, 6)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local cf0 = lectCF()
  local rd = act(S, "Reader")
  local hp = H.heroAt(t)
  local rp = (cf0 * CF(0, 0, 2.3)).Position
  local toH = V3(hp.X - rp.X, 0, hp.Z - rp.Z).Unit
  local hands = 1 - sm(0.5, 0.8, lt)
  if rd then
    H.place(rd, rp, rp + toH * 10)
    pose(rd, mix(P.stand, P.handsMouthR, hands, lt, 1))
    H.talk(rd, t, "Reader", {LeftUpperLidRaiser = 0.8, RightUpperLidRaiser = 0.8, LeftInnerBrowRaiser = 0.9, RightInnerBrowRaiser = 0.9})
    H.key(rd, 0.8, C(226, 230, 255))
  end
  local bk = act(S, "Book"); if bk then if not bk:GetAttribute("Small") then bk:ScaleTo(bk:GetScale() * 0.5); bk:SetAttribute("Small", true) end; bk:PivotTo(CF(BOOKP) * ANG(0, rad(-12), 0) * ANG(0, 0, rad(-3))) end
  local head = rd and rd:FindFirstChild("Head") and rd.Head.Position or (rp + V3(0, 4.5, 0))
  local side = V3(toH.Z, 0, -toH.X)
  local push = sm(0, dur, lt)
  local cam = head + toH * lerp(H.knob(1, 3.4), 2.9, push) + side * H.knob(2, 0.5) + V3(0, H.knob(3, 0.0), 0)
  return look(cam, head + V3(0, H.knob(5, -0.15), 0)), H.knob(7, 46), 0.0004
end, {far = 0.55, focus = 3.2, focusR = 1.2, camClear = 5})

-- v4b (Astra item 9): the chew with his mouth in view. Closed-lip chewing, 1.7 bites a second, the stalk riding the jaw; the last bite closes
-- exactly at 80.30 and from there the jaw and the stalk are dead still through the silence (80.33-81.05).
local CHEWEND = 80.30
local function chewAt(t)
  if t >= CHEWEND then return 0 end
  return 0.34 * math.max(0, math.sin(2 * math.pi * 1.7 * (t - CHEWEND))) ^ 0.7
end
-- 944 I kept chewing my straw: a locked three-quarter front close-up from his right-front (the hay side); he strolls and the camera travels
-- with him, so the frame never moves on him. A falling star bounces off the wheat ear.
mk(944, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "gasp", {at = H.heroAt(t)})
  local cj = chewAt(t)
  local h, p, d = heroWalk(S, t, {live = {j = cj, press = (cj < 0.05) and 1 or 0, mk = H.knob(11, 1.85), hayJaw = 1, lid = 0.48}})
  local right = V3(-d.Z, 0, d.X)
  local hd = h and h:FindFirstChild("Head")
  local head = (hd and hd.Position or (p + V3(0, 4.3, 0))) + d * 0.45
  local cam = head + d * H.knob(1, 3.1) + right * H.knob(2, 1.75) + V3(0, H.knob(3, -0.15), 0)
  if h then H.heroAura(S, h, t, {cam = cam, flow = V3(0, 0.5, 0) - d}) end
  local tip = h and h:FindFirstChild("Hay") and h.Hay:FindFirstChild("Tip")
  local st = S._star
  if st and tip then
    local tp = tip.Position
    local q = sm(0.1, 0.6, lt)
    local pos = (lt < 0.6) and (tp + V3(0, 5, 0)):Lerp(tp + V3(0, 0.15, 0), q) or (tp + V3(0, 0.15, 0) + (right * 0.8 + V3(0, 1.6, 0)) * (lt - 0.6) - V3(0, 4.9, 0) * (lt - 0.6) ^ 2)
    X.bbSet(st, pos, 0.7, 0.05, lt * 40)
  end
  return look(cam, head + V3(0, H.knob(5, -0.55), 0)), H.knob(7, 44), 0.0002
end, {far = 0.5, focus = 3.5, focusR = 1.2, init = function(S)
  local f = X.sub("Props"); local hold = X.invis(f, "StarHold", CF(0, -500, 0), V3(0.1, 0.1, 0.1))
  S._star = X.bb(hold, "star4", 0.7, C(230, 236, 255), {br = 2.6, name = "BounceStar"})
end})

-- 945 I said one thing to the prince: a still camera in front of him, a little to his right; he strolls in from a medium shot and stops at
-- 80.3 in a chest-up medium close (the walk slows into the stop), the prince soft over his shoulder far behind. Chewing until the stop, then
-- the jaw and the stalk are dead still; his head turns a few degrees toward his shoulder (the eyes never reach the prince).
mk(945, "au_night", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local pr = act(S, "Prince"); if pr then H.place(pr, H.PRINCE + (STOP0 - H.PRINCE).Unit * 1.6, STOP0); pose(pr, P.grab); H.key(pr, 0.8) end
  H.world(S, t, {pillarMul = 0.7})
  H.crowd(t, "gasp", {at = STOP0})
  local d = V3(0, 0, 1)
  local right = V3(-d.Z, 0, d.X)
  local tau = math.max(0, CHEWEND - t)
  local x = (tau <= 0.4) and (2 * tau * tau) or (0.32 + 1.6 * (tau - 0.4))
  local v = (tau <= 0.4) and (1.6 * tau / 0.4) or 1.6
  local p = STOP0 - d * x
  local turn = sm(CHEWEND - 0.1, CHEWEND + 0.35, t)
  local h = act(S, "Hero")
  local cj = chewAt(t)
  if h then
    H.place(h, p, p + d); CA.handsIn(h, true)
    H.heroLive(h, t, {dist = (v > 0.01) and -x or nil, v = (v > 0.01) and v or nil, add = {neck = {-0.03, rad(-14) * turn, 0}}, j = cj, press = (cj < 0.05) and 1 or 0,
      mk = H.knob(11, 1.85), hayJaw = 1, lid = 0.48, blink = (t < CHEWEND) and nil or false, dart = (t < CHEWEND) and nil or 0})
  end
  local focusP = STOP0 + V3(0, H.knob(6, 3.75), 0)
  local cam = focusP + d * H.knob(1, 3.7) + right * H.knob(2, 0.75) + V3(0, H.knob(3, 0.1), 0)
  if h then H.heroAura(S, h, t, {cam = cam}) end
  return look(cam, focusP + V3(0, H.knob(5, -0.15), 0)), H.knob(7, 48), 0.0002
end, {far = 0.3, focus = 4.2, focusR = 2.4})

return L
