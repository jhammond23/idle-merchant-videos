-- ReplicatedStorage.ShotLib_AU1 (Claude, 12-12): "MY AURA BROKE THE STONE" shots 901-927 (frame 0, the ladder, the turn, nothing, the laugh,
-- the stillness, the crack, the boom, the pebbles).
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
local T = K.T
local mk = function(n, light, fn, o) return H.mk(L, n, light, fn, o) end
local act, pose, mix, face, add = H.act, H.pose, H.mix, H.face, H.add
local function roll(cf, deg) return cf * ANG(0, 0, rad(deg)) end

-- the hero strolling on his path at story time t (hands in pockets); returns the model, his feet position and his facing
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
    H.heroLive(h, t, {dist = moving and dist or nil, v = moving and VN or nil, add = addN and {neck = addN} or nil, lid = pre.lid, look = pre.look, smirk = pre.smirk})
  else
    local spec = add(P.pockets, moving and H.stroll(t * 0.72, o.amp or 0.9) or {})
    if o.neck then spec = add(spec, {neck = o.neck}) end
    if o.tilt then spec = add(spec, {neck = {0, 0, o.tilt}}) end
    pose(h, spec); face(h, o.face or "unbothered")
  end
  return h, p, d
end
L.heroWalk = heroWalk

-- 12-13 v3 REALISM + SLOW-MO ROCK MOMENT 1: the same opening (hero walking at the lens, drain wave behind, silver eyes, starfall), now in
-- REAL slow motion inside the fixed 1.616 s: the action runs at 32 % (action time la), the camera push stays at full speed, so steps land late,
-- hair and the hay lag, stars and pebbles hang. Real R15 stroll legs (phase = distance), approved pockets arms, breathing, live face.
local F0T = 64.8
local SLOW901 = 0.32
mk(901, "au_f0", function(lt, dur, S, t)
  S._slowK = SLOW901
  local la = lt * SLOW901                       -- action time inside the shot
  local ts = F0T + la
  H.park(S, {"Hero"})
  local R = lerp(H.knob(21, 30), H.knob(22, 47), clamp(lt / 1.62, 0, 1.1))
  H.world(S, ts, {pillar = {bright = 0}, skyEdge = H.knob(9, 40), drainR = R, splitGlow = 1.3})
  local wf = S._wave
  if wf then
    for k, g in ipairs(wf) do
      local a = (k - 0.5) / #wf * 2 * pi
      local rr = R - 0.6
      local tw = 0.5 + 0.5 * sin(la * 9 + k * 1.7)
      X.bbSet(g, O + V3(cos(a) * rr, H.knob(24, 1), sin(a) * rr), H.knob(25, 2.8) * (0.8 + 0.4 * tw), 1 - H.knob(23, 0.8) * (0.7 + 0.3 * tw))
    end
  end
  H.dragonPose({root = CF(O + V3(0, -300, 0)), clock = 1})
  H.crowdLife(ts, "gasp", {lookAt = O + V3(2.2, 4, 21)})
  if H.LK then H.LK.wind(ts, 0.15); H.LK.birds(X.sub("Props"), ts, false) end
  local h = act(S, "Hero")
  local d = V3(H.knob(10, 0.12), 0, 1).Unit
  local right = d:Cross(V3(0, 1, 0))
  local p0 = O + V3(H.knob(12, 2.2), 0, H.knob(13, 19.6))
  local VN = 3.1                                -- a natural kid's stroll (studs per second of action time)
  local dist = VN * la
  local p = p0 + d * dist
  local x = clamp(lt / dur, 0, 1)
  local u = 1 - (1 - x) ^ 1.6
  local pEnd = p0 + d * VN * dur * SLOW901
  local cam0 = p0 + d * H.knob(1, 5.6) - right * H.knob(2, 3.2) + V3(0, H.knob(3, 1.5), 0)
  local cam1 = pEnd + d * H.knob(14, 3.5) - right * H.knob(15, 1.7) + V3(0, H.knob(16, 3.6), 0)
  local cam = cam0:Lerp(cam1, u)
  local head = p + V3(0, 4.2, 0)
  if h then
    H.place(h, p, p + d)
    CA.handsIn(h, true)
    H.heroAura(S, h, ts, {storyT = ts, eyes = 1, trailLen = H.knob(18, 3.8), drift = V3(0, H.knob(19, 1.6), 0), curl = 0.7, wscale = 1.2,
      flow = V3(-d.X * 0.8, 0.55, -d.Z * 0.8), centreAt = function() return p end, poolAt = p, cam = cam, pool = 0, gold = false, rim = H.knob(20, 0.7),
      gs = H.knob(26, 1.1), gop = H.knob(27, 1.05), topa = 1.2, starMult = 2.4, starR = 10})
    H.heroLive(h, la, {dist = dist, v = VN, add = {neck = {-0.05, rad(H.knob(11, 12)), 0.04}}, silver = true, lid = 0.4, smirk = 0.12, look = Vector2.new(-0.35, 0.15), wind = 0.9, seed = 9.4})
    head = (h:FindFirstChild("Head") and h.Head.Position) or head
  end
  local ls = S._lens
  if ls then
    local dir = (cam1 - cam0).Unit
    local ax1 = dir:Cross(V3(0, 1, 0)).Unit; local ax2 = ax1:Cross(dir).Unit
    for _, st in ipairs(ls) do
      local pos = cam0:Lerp(cam1, st.s) + ax1 * st.x + ax2 * st.y + V3(0, -1.1 * la, 0)
      local tw = 0.5 + 0.5 * sin(la * st.tw + st.ph)
      X.bbSet(st.b, pos, st.sz * (0.8 + 0.4 * tw), 0.12 + 0.35 * (1 - tw), st.rot + 70 * la)
    end
  end
  local sl = S._seam
  if sl then
    for k, g in ipairs(sl.glows) do
      local q = (k - 0.5) / #sl.glows
      X.bbSet(g, O + V3(0.05 + 0.06 * sin(la * 3 + k), 3.0 + q * 13.6, 2.0), 1.4 + 3.0 * q, 1 - (0.6 + 0.25 * sin(la * 2.6 + k * 0.7)) * (0.7 + 0.3 * q))
    end
    for k, g in ipairs(sl.motes) do
      local ph = (la * 0.5 + k / #sl.motes) % 1
      local side = (k % 2 == 0) and 1 or -1
      X.bbSet(g, O + V3(side * ph * 2.6, 3.5 + (k * 1.37 % 1) * 12.5 + ph * 1.5, 2.1 + ph * 1.4), 0.5 + 0.3 * (1 - ph), 1 - 0.85 * sin(pi * ph), la * 40 + k * 20)
    end
  end
  local aim0 = head + V3(0, H.knob(4, -0.9), 0) + right * H.knob(5, 0.5) - d * H.knob(6, 1.5)
  local aim1 = head + V3(0, H.knob(17, -0.35), 0) - right * 0.5 - d * 0.3
  local V = lerp(H.knob(7, 74), H.knob(8, 60), u)
  return look(cam, aim0:Lerp(aim1, u)), V, 0.0022
end, {far = 0.1, focus = function(lt) return lerp(6.5, 3.6, 1 - (1 - clamp(lt / 1.62, 0, 1)) ^ 1.6) end, focusR = 30, pad = 0, camClear = 3,
  over = {sat = 0.02, bloom = 0.3, bthr = 1.6}, init = function(S)
  local hold = X.invis(X.sub("Props"), "SeamHold", CF(0, -500, 0), V3(0.1, 0.1, 0.1))
  local sl = {glows = {}, motes = {}}
  for k = 1, 14 do sl.glows[k] = X.bb(hold, "glow", 2, C(214, 226, 255), {br = 2.2, name = "SeamGlow"}) end
  for k = 1, 12 do sl.motes[k] = X.bb(hold, "star4", 0.6, C(232, 238, 255), {br = 2.6, name = "SeamMote"}) end
  S._seam = sl
  local wf = {}
  for k = 1, 200 do wf[k] = X.bb(hold, "glow", 2.4, (k % 3 == 0) and C(214, 224, 255) or C(132, 150, 255), {br = 2.4, name = "WaveGlow"}) end
  S._wave = wf
  local rng = Random.new(77); local ls = {}
  for k = 1, 18 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(0.9, 2.1)
    ls[k] = {s = rng:NextNumber(0.12, 1.3), x = cos(a) * r, y = sin(a) * r + 0.4, sz = rng:NextNumber(0.2, 0.42), tw = rng:NextNumber(3, 7), ph = rng:NextNumber(0, 6.28), rot = rng:NextNumber(0, 90),
      b = X.bb(hold, "star4", 0.3, X.SILVER:Lerp(C(160, 180, 255), rng:NextNumber(0, 0.6)), {br = 2.8, name = "LensStar"})}
  end
  S._lens = ls
end})

-- ===================== 902 shows every kid's aura: the small girl, rose light up the vein, a bloom of petals =====================
mk(902, "au_noon", function(lt, dur, S, t)
  H.park(S, {"SmallGirl", "BakerSon", "SmithDaughter"})
  H.world(S, t)
  H.crowd(t, "idle")
  local g = act(S, "SmallGirl")
  local u = sm(0.15, 0.95, lt)
  if g then
    local p = O + V3(0.15, 2.7, 3.1)
    H.place(g, p, O + V3(0.15, 0, 0))
    pose(g, mix(P.touch, P.cheer, sm(1.1, 1.5, lt), lt, 2)); face(g, lt > 1.1 and "laugh" or "smile")
  end
  local bk = act(S, "BakerSon"); if bk then H.place(bk, O + V3(-3.6, 1.8, 7.6), O); pose(bk, mix(P.stand, P.clap, 0.5 + 0.5 * sin(lt * 10), lt, 1)); face(bk, "smile") end
  local sd = act(S, "SmithDaughter"); if sd then H.place(sd, O + V3(3.8, 0.9, 9.2), O); pose(sd, P.clap); face(sd, "smile") end
  X.vein(C(255, 120, 170), u, 1)
  -- the rose bloom (built at init)
  local bl = S._bloom
  if bl then bl.CFrame = CF(O + V3(0.15, 4.6, 3.3)); local e = bl:FindFirstChildOfClass("ParticleEmitter"); if e then e.Rate = (lt > 1.15) and 60 or 0 end end
  -- worm's-eye at the stone's foot: tilt up with the light as it climbs, quick tilt back down to her on the bloom
  local up = sm(0.1, 1.0, lt) * (1 - sm(1.1, 1.4, lt))
  local cam = O + V3(H.knob(1, 3.9), H.knob(2, 3.2), H.knob(3, 4.9))
  local aim = (O + V3(-0.4, 5.6, 1.8)):Lerp(O + V3(-0.6, 13.5, 0.6), up)
  return look(cam, aim), lerp(H.knob(7, 82), 80, up), 0.002
end, {far = 0.25, focus = 3.5, focusR = 14, init = function(S)
  local f = X.sub("Props")
  local p = X.invis(f, "Bloom", CF(0, -500, 0), V3(1.5, 1.5, 1.5))
  X.emitter(p, "Petals", {tex = X.spr("star"), rate = 0, col = CS and nil or ColorSequence.new(C(255, 150, 190), C(255, 220, 235)), le = 1, li = 0, size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)}),
    l0 = 1.2, l1 = 1.8, v0 = 3, v1 = 6, spread = 180, acc = V3(0, 1.5, 0), drag = 1.5, a0 = 0.05, a1 = 0.4, shape = Enum.ParticleEmitterShape.Sphere, rs0 = -120, rs1 = 120})
  S._bloom = p
end})

-- 12-13 v3: the festive square as a lived-in place: the crowd alive (own idle clocks, breathing, heads turning, some pointing at the stone),
-- banners and laundry in the breeze, chimney smoke, birds wheeling, clutter and carts at the edges, haze layering the castle and hills.
mk(904, "au_noon", function(lt, dur, S, t)
  H.park(S, {"BakerSon", "King", "SmallGirl", "SmithDaughter", "Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4", "Reader", "Prince"})
  H.world(S, t)
  H.crowdLife(t, "idle", {lookAt = O + V3(0, 6, 4)})
  if H.LK then H.LK.wind(t, 1.1); H.LK.birds(X.sub("Props"), t, true) end
  H.guards(S, t)
  local u = LFX and LFX.ease(-0.1, dur, lt, 0, 0.02) or sm(-0.1, dur, lt)
  local bk = act(S, "BakerSon")
  if bk then
    -- he trots up the steps: a real run cycle (phase from distance), easing into a stand with a little settle at the top
    local a0, a1 = O + V3(-1.5, 0, 16.5), O + V3(-0.6, 2.7, 4.2)
    local s = LFX and LFX.ease(0.2, 1.4, lt, 0.04, 0.05) or sm(0.2, 1.4, lt)
    local p = a0:Lerp(a1, s)
    H.place(bk, p, O)
    if LFX then
      local dist = (a1 - a0).Magnitude * s
      local runW = LFX.env(lt, 0.15, 1.45, 0.2, 0.25)
      local cfs = LFX.blend(LFX.sample("idle", t), LFX.sample("run", dist / 6.7 * LFX.len("run")), runW)
      LFX.apply(bk, LFX.mul(cfs, LFX.breath(t, 7.7, 0.7)))
    else pose(bk, mix(P.run, P.stand, sm(1.0, 1.5, lt), lt, 1)) end
    face(bk, "smile")
  end
  local kg = act(S, "King"); if kg then H.place(kg, K.O.balcony + V3(0, -1.0, 0.6), K.O.balcony + V3(0, -1, 20)); if LFX then LFX.apply(kg, LFX.alive(P.calm, t, 5.1, 0.8)) else pose(kg, P.calm) end; face(kg, "smile") end
  local sg = act(S, "SmallGirl"); if sg then H.place(sg, O + V3(-0.6, 0, 19.2), O); if LFX then LFX.apply(sg, LFX.mul(LFX.sample("idle2", t + 0.7), LFX.breath(t, 8.3, 0.8))) else pose(sg, P.stand) end; face(sg, "smile") end
  local sd = act(S, "SmithDaughter"); if sd then H.place(sd, O + V3(0.8, 0, 21.4), O); if LFX then LFX.apply(sd, LFX.mul(LFX.sample("idle", t + 1.9), LFX.breath(t, 9.1, 0.8))) else pose(sd, P.stand) end; face(sd, "smile") end
  local rd = act(S, "Reader"); if rd then H.place(rd, K.O.lectern + V3(1.6, 0, 0.4), O + V3(0, 0, 3)); if LFX then LFX.apply(rd, LFX.alive(P.readBook, t, 6.6, 0.6)) else pose(rd, P.readBook) end; face(rd, "smile") end
  local pr = act(S, "Prince"); if pr then H.place(pr, O + V3(3.2, 0, 23), O); if LFX then LFX.apply(pr, LFX.alive(P.strut, t, 3.9, 0.9)) else pose(pr, P.strut) end; face(pr, "smile") end
  H.perch(S, t)
  local cam = (O + V3(H.knob(1, -10), H.knob(2, 40), H.knob(3, 64))):Lerp(O + V3(-5, 11, 46), u)
  local aim = (O + V3(0, 4, -18)):Lerp(O + V3(0, 8, -22), u)
  return look(cam, aim), lerp(H.knob(7, 74), 72, u), 0.0015
end, {far = 0.12, focus = 60, focusR = 120})

-- ===================== 907 sparks that bounced off a guard's shield (chase the arc over the stone, whip onto the shield, the grin) =====================
mk(907, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4", "SmithDaughter"})
  H.world(S, t)
  H.crowd(t, "idle")
  H.guards(S, t)
  local sh2 = act(S, "Shield2"); if sh2 then sh2:PivotTo(CF(O + V3(0, -300, 0))) end
  -- Guard 1 steps up onto the dais for the gag (north side of the stone), turned toward the camera side; shield up toward the sparks
  local gp = O + V3(-1.8, 2.7, -6.5)
  local g = act(S, "Guard1")
  local lift = sm(0.1, 0.45, lt)
  local grin = sm(0.9, 1.4, lt)
  if g then
    H.place(g, gp, gp + V3(1, 0, 0.55))
    pose(g, mix(P.spearHold, add(P.shieldUp, {ls = {1.1, 0, -0.2}, le = {0.6, 0, 0}, neck = {0.18 - 0.3 * grin, rad(25) * grin, 0}, rs = {0.1, 0, 0.25}, re = {0.3, 0, 0}}), lift, lt, 1))
    H.fc(g, {LeftLipCornerPuller = 0.4 + 0.6 * grin, RightLipCornerPuller = 0.4 + 0.6 * grin, LeftCheekRaiser = 0.5 + 0.5 * grin, RightCheekRaiser = 0.5 + 0.5 * grin, JawDrop = 0.25 * grin})
    local lh = g:FindFirstChild("LeftHand"); local sh = act(S, "Shield1")
    if lh and sh then sh:PivotTo(CFrame.lookAt(lh.Position + V3(0.3, 0.9, 0.7), lh.Position + V3(1.5, 6, 10))) end
    local sp = act(S, "Spear1"); if sp then sp:PivotTo(CF(gp + V3(-1.2, 0, -0.8)) * ANG(rad(-8), 0, rad(-10))) end
  end
  local sd = act(S, "SmithDaughter"); if sd then H.place(sd, O + V3(0.2, 2.7, 3.1), O + V3(0.2, 0, 0)); pose(sd, P.slapHand); face(sd, "smile") end
  X.vein(C(255, 140, 40), 1, 1)
  -- the fountain: a ballistic arc from the stone top that LANDS on the shield face (flight 1.25 s, gravity 24), a shower bouncing off it
  local arc, shower = S._arc, S._shower
  local sh = act(S, "Shield1")
  if arc and sh then
    local src = O + V3(0, 16.2, 0.2)
    local dst = sh:GetPivot().Position + V3(0, 0.25, 0)
    local T_ = 1.25
    local vel = V3((dst.X - src.X) / T_, (dst.Y - src.Y + 12 * T_ * T_) / T_, (dst.Z - src.Z) / T_)
    arc.p.CFrame = CFrame.lookAt(src, src + vel.Unit)
    arc.e.Speed = NumberRange.new(vel.Magnitude * 0.97, vel.Magnitude * 1.03); arc.e.Lifetime = NumberRange.new(T_ - 0.03, T_ + 0.04)
    arc.e.Rate = 140
    shower.p.CFrame = CFrame.lookAt(dst, dst + V3(1, 4, 6))
    shower.e.Rate = (lt > 0.15) and 220 or 0
  end
  -- the fountain arc and the shield in one frame from the first frame, then a push in to the grin over the rim
  local u = sm(0.35, 1.7, lt)
  local head = g and g:FindFirstChild("Head") and g.Head.Position or (gp + V3(0, 5.6, 0))
  local cam0 = O + V3(H.knob(1, 10), H.knob(2, 6), H.knob(3, -1))
  local aim0 = O + V3(H.knob(4, -1), H.knob(5, 11), H.knob(6, -4))
  local cam1 = head + V3(2.6, 0.2, 1.6)
  local aim1 = head + V3(0, -0.45, 0.2)
  return look(cam0:Lerp(cam1, u), aim0:Lerp(aim1, u)), lerp(H.knob(7, 72), 50, u), 0.0012
end, {far = 0.2, focus = function(lt) return lerp(12, 3.2, sm(0.35, 1.7, lt)) end, focusR = 6, camClear = 5, init = function(S)
  local f = X.sub("Props")
  local p1, e1 = X.sparks(f, "Arc"); e1.SpreadAngle = Vector2.new(3, 3); e1.Acceleration = V3(0, -24, 0); e1.Drag = 0
  local p2, e2 = X.sparks(f, "Shower"); e2.SpreadAngle = Vector2.new(70, 70); e2.Speed = NumberRange.new(8, 15)
  S._arc = {p = p1, e = e1}; S._shower = {p = p2, e = e2}
end})

-- ===================== 909 taller than the castle gate (extreme wide, low, locked; the dragon on its tower turns its head away, bored) =====================
mk(909, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Prince", "King"})
  local pr = act(S, "Prince")
  if pr then H.place(pr, O + V3(1.4, 2.7, 3.7), O + V3(1.4, 0, 0)); pose(pr, add(P.oneFinger, {neck = {0.35, 0, 0}})); face(pr, "smile") end
  local kg = act(S, "King"); if kg then H.place(kg, K.O.balcony + V3(0, -1.0, 0.6), K.O.balcony + V3(0, -1, 20)); pose(kg, P.armsWide); face(kg, "laugh") end
  H.world(S, t)
  H.crowd(t, "cheer")
  H.perch(S, t, {away = sm(0.4, 1.2, lt)})
  local cam = O + V3(H.knob(1, 17), H.knob(2, 2.6), H.knob(3, 41))
  return look(cam, O + V3(H.knob(4, -3), H.knob(5, 30), H.knob(6, -30))), H.knob(7, 82), 0.001
end, {far = 0.0, focus = 70, focusR = 200, over = {dof = false}})

-- 12-13 v3: the king, alive. He rises off his chair with an anticipation dip and a settle, arms opening; he breathes; on the line he leans
-- into it (the waist and head drive forward on stressed syllables), brows up, eyes on the crowd below (with darts), blinks, real lip sync
-- on FaceControls; proud -> shouting. The heralds and the crowd below look up at him (staggered).
mk(910, "au_noon", function(lt, dur, S, t)
  H.park(S, {"King", "Prince"})
  H.world(S, t)
  local B = K.O.balcony
  H.crowdLife(t, "idle", {lookAt = B + V3(0, 3, 0)})
  if H.LK then H.LK.wind(t, 1); H.LK.birds(X.sub("Props"), t, true) end
  local kg = act(S, "King")
  if kg then
    local up = LFX and LFX.ease(T.kingLine - 1.0, T.kingLine - 0.35, t, 0.1, 0.06) or sm(0, 0.45, lt)
    H.place(kg, B + V3(0, -1.0, 1.9), B + V3(0, -1, 20))
    local j = LFX and select(1, LFX.lip("King", t)) or 0
    local drive = (LFX and LFX.env(t, T.kingLine - 0.05, 17.9, 0.12, 0.3) or 0)
    local base = mix(P.calm, P.armsWide, 0.45 + 0.55 * up, nil)
    local cfs = LFX.mul(LFX.spec(base), LFX.breath(t, 5.1, 0.8))
    cfs = LFX.mul(cfs, LFX.spec({waist = {-0.1 * drive - 0.12 * j, 0, 0}, neck = {0.12 * drive + 0.1 * j - 0.04, 0.05 * sin(t * 2.2), 0}, rs = {0.15 * j, 0, 0}, ls = {0.15 * j, 0, 0}}))
    LFX.apply(kg, cfs)
    LFX.castFace(kg, {t = t, ta = t, expr = "proud", expr2 = "shout", x = sm(T.kingLine - 0.3, T.kingLine + 0.1, t), talk = "King", lookAt = O + V3(0, 3, 16), seed = 5.5, dart = 0.3, gain = 1.05, mk = 1.6, jawMax = 0.48})   -- v4b: bigger lip shapes (were gain 0.85, mk 1)
  end
  local pr = act(S, "Prince"); if pr then H.place(pr, O + V3(1.4, 2.7, 3.7), O + V3(1.4, 0, 0)); pose(pr, P.strut) end
  H.perch(S, t)
  local u = LFX and LFX.ease(0.0, 1.15, lt, 0.0, 0.03) or sm(0.0, 1.1, lt)
  local head = kg and kg:FindFirstChild("Head") and kg.Head.Position or (B + V3(0, 4.4, 1.9))
  local cam = (B + V3(H.knob(1, 1.6), H.knob(2, -3.5), H.knob(3, 15))):Lerp(head + V3(0.4, 0.2, 6.2), u)
  local aim = (head + V3(0, -0.6, 0)):Lerp(head + V3(0, -0.5, 0), u)
  return look(cam, aim), lerp(H.knob(7, 58), 48, u), 0.0022
end, {far = 0.3, focus = function(lt) return lerp(14, 6.3, sm(0, 1.1, lt)) end, focusR = 4})

-- 12-13 v3: the stable boy alive at the door. Leaning, breathing, a lazy chew (the hay bobs), a slow blink, the eyes dart to the crowd and
-- back BEFORE the head moves; the horse breathes, flicks an ear, nudges his shoulder (he rocks with it, half a smile, does not look).
-- The crowd behind turns round looking for the last kid (staggered). Banners move in the breeze, birds over the roofs, dust in the sunbeam.
mk(913, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  local st = workspace.AU:FindFirstChild("Stable")
  local door = st and st:GetAttribute("Door") or K.O.stable
  local fdir = st and st:GetAttribute("Facing") or V3(0.79, 0, -0.62)
  local right = -fdir:Cross(V3(0, 1, 0)).Unit
  H.crowdLife(t, "idle", {lookAt = door + V3(0, 4, 0)})
  if H.LK then H.LK.wind(t, 1); H.LK.birds(X.sub("Props"), t, true) end
  local h = act(S, "Hero")
  local hp = door + right * 3.7 + fdir * 0.55
  -- the horse's nudge: 0.9-1.5 s into the shot its nose pushes his shoulder; he rocks with it 0.1 s later and settles
  local nudge = LFX and LFX.env(lt, 0.9, 1.6, 0.22, 0.4) or 0
  local rock = LFX and LFX.env(lt, 1.0, 1.9, 0.18, 0.5) or 0
  if h then
    H.place(h, hp, hp + fdir - right * 0.5)
    CA.handsIn(h, false); CA.handsIn(h, true, "Right")
    -- the eyes go first (1.7 s: a glance toward the crowd), the head follows a little 0.15 s later, both come back
    local glance = LFX and LFX.env(lt, 1.7, 2.6, 0.06, 0.2) or 0
    local headG = LFX and LFX.env(lt, 1.85, 2.65, 0.25, 0.3) or 0
    H.heroLive(h, t, {base = P.lean, add = {neck = {-0.08 + 0.02 * rock, -0.1 + 0.18 * headG, 0.05 - 0.03 * rock}, waist = {0, 0.04 * rock, -0.05 * rock}},
      lid = 0.5, look = Vector2.new(0.9 * glance, -0.1), smirk = 0.18 * rock + 0.08, seed = 4.7, dart = 0.6, breath = 1.1})
    local hay = h:FindFirstChild("Hay")
    if hay and hay.PrimaryPart == nil then end
  end
  -- the horse: breathing, an ear flick (head toss), the nudge forward toward his shoulder
  local hm = S._horse
  H.horse(S, door + fdir * 0.2 + right * 0.55 * nudge, fdir, lt)
  hm = S._horse
  if hm then
    local br = sin(lt * 2.0)
    local toss = (LFX and LFX.env(lt, 0.25, 0.7, 0.08, 0.2) or 0)
    hm:PivotTo(hm:GetPivot() * CF(0, 0.03 * br, 0) * ANG(rad(-3) * toss + rad(-2) * nudge, rad(10) * nudge, rad(3) * toss))
    -- ear flicks: the left ear at 0.3 s, both back on the nudge, the right at 2.1 s
    H.horseEars(S, (LFX and (LFX.env(lt, 0.3, 0.62, 0.08, 0.14) + 0.6 * nudge)) or 0, (LFX and (LFX.env(lt, 2.1, 2.42, 0.08, 0.14) + 0.6 * nudge)) or 0)
  end
  local u = sm(0.25, dur, lt)
  local eye = (h and h:FindFirstChild("Head") and h.Head.Position) or (hp + V3(0, 4.3, 0))
  local cam = (eye + fdir * 14 - right * 4 + V3(0, 1, 0)):Lerp(eye + fdir * H.knob(1, 5.2) - right * H.knob(2, 1.8) + V3(0, H.knob(3, -0.3), 0), u)
  return look(cam, eye + V3(0, -0.5, 0) - right * 1.0), lerp(66, H.knob(7, 50), u), 0.0018
end, {far = 0.35, focus = 4.6, focusR = 3, init = function(S)
  -- hay dust drifting in the sunbeam by the door (lit, not glowing)
  local st = workspace.AU:FindFirstChild("Stable")
  local door = st and st:GetAttribute("Door") or K.O.stable
  local p = X.invis(X.sub("Props"), "HayDust", CF(door + V3(0, 4, 0)), V3(6, 5, 4))
  local e = Instance.new("ParticleEmitter"); e.Name = "Motes"; e.Texture = "rbxasset://textures/particles/forcefield_glow_main.dds"; e.Rate = 18; e.Shape = Enum.ParticleEmitterShape.Box
  e.Lifetime = NumberRange.new(4, 7); e.Speed = NumberRange.new(0.05, 0.25); e.SpreadAngle = Vector2.new(180, 180); e.Size = NumberSequence.new(0.06, 0.04)
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(0.7, 0.45), NumberSequenceKeypoint.new(1, 1)})
  e.Color = ColorSequence.new(C(255, 236, 190)); e.LightEmission = 0.3; e.LightInfluence = 0.8; e.Acceleration = V3(0.05, -0.02, 0); e.Parent = p
  e:SetAttribute("OwnTS", nil)
  for i = 1, 3 do e:Emit(25) end
  -- warm light bounced off the sunlit cobbles into the shaded doorway (a real fill: the shade is daylight, not night)
  local fdir = st and st:GetAttribute("Facing") or V3(0.79, 0, -0.62)
  local fl = X.invis(X.sub("Props"), "Bounce", CF(door + fdir * 4 + V3(0, 1.2, 0)), V3(0.2, 0.2, 0.2))
  local l = Instance.new("PointLight"); l.Color = C(255, 228, 196); l.Brightness = 1.1; l.Range = 13; l.Shadows = false; l.Parent = fl
end})

-- ===================== 918 and the prince laughed loudest =====================
-- v4b (Astra item 9): the LOUDEST laugh in the square, readable at phone size: closer and low, chest-up, his face big. Shoulders bounce on
-- every "ha" (4.6 a second, the whole upper body hops), eyes squeezed shut (drawn crescents), mouth wide open (big laugh shapes), the head
-- thrown back on "laughed loudest", one hand slapping his chest, the other pointing at the boy.
mk(918, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Prince"})
  local pr = act(S, "Prince")
  local at = O + V3(-0.2, 0, 3.4)
  local toH = (at - H.PRINCE); toH = V3(toH.X, 0, toH.Z).Unit
  local sideV = V3(toH.Z, 0, -toH.X)
  local head = H.PRINCE + V3(0, 4.2, 0)
  if pr then
    local ha = abs(sin(lt * pi * 4.6))
    local back = LFX and LFX.env(t, 31.5, 32.3, 0.18, 0.35) or 0
    H.place(pr, H.PRINCE + V3(0, 0.07 * ha, 0), at)
    pose(pr, add(P.laughBend, {waist = {0.2 + 0.18 * back - 0.12 * ha, 0, 0.05 * sin(lt * 3.1)}, neck = {-0.12 - 0.22 * back + 0.08 * ha, 0.08 * sin(lt * 2.3), 0},
      rs = {1.25 + 0.15 * ha, 0, 0.1}, re = {0.25, 0, 0}, ls = {0.55 + 0.25 * ha, 0, -0.35}, le = {1.75, 0, 0}}))
    if LFX then LFX.castFace(pr, {t = t, ta = t, expr = "bigLaugh", blink = false, dart = 0, j = 0.7 + 0.3 * ha}) end
    local hd = pr:FindFirstChild("Head"); if hd then head = hd.Position end
  end
  H.world(S, t, {pillar = {jitter = lt}, pillarMul = 0.3})
  H.crowd(t, "laugh", {at = at})
  local u = sm(0, dur, lt)
  local cam = H.PRINCE + toH * lerp(H.knob(1, 5.4), 4.9, u) + sideV * H.knob(2, -0.4) + V3(0, H.knob(3, 3.4), 0)
  return roll(look(cam, H.PRINCE + V3(0, H.knob(5, 3.65), 0)), H.knob(8, 8)), H.knob(7, 60), 0.0016
end, {far = 0.3, focus = 5.1, focusR = 2.5})

-- ===================== Gate 3: the rest of the ladder (903 905 906 908 911 912) =====================
local GK = {"Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4"}
local function kp(more) local o = {}; for _, v in ipairs(GK) do o[#o + 1] = v end; for _, v in ipairs(more or {}) do o[#o + 1] = v end; return o end
-- 903 Mine broke it: the AFTER picture (a flash-forward, like frame 0, but its own frame): low on the two split halves, silver light
-- pouring from the seam, the grey crowd frozen around; the hero big in colour in front (about half the frame), walking away, hands in pockets
mk(903, "au_f0", function(lt, dur, S, t)
  local ts = 63.6 + lt
  H.park(S, kp({"Hero"}))
  H.world(S, ts, {pillar = {bright = 0}, skyEdge = 50, splitGlow = 1})
  H.dragonPose({root = CF(O + V3(0, -300, 0)), clock = 1})
  H.crowd(ts, "gasp", {at = O}); H.guards(S, ts, {dropped = true})
  local h = act(S, "Hero")
  local d = V3(H.knob(10, 0.85), 0, H.knob(11, 0.5)).Unit
  local p = O + V3(H.knob(12, 8.0), 0, H.knob(13, 16.5)) + d * lt * 0.9
  local cam = O + V3(H.knob(1, 12), H.knob(2, 1.0), H.knob(3, 7) + 24) + V3(0, 0, -0.4 * lt)
  H.hideNear((cam + p) / 2, 6.5)
  if h then
    H.place(h, p, p + d)
    pose(h, add(add(P.pockets, H.stroll(0.3 + lt * 0.72, 1.0)), {neck = {-0.04, rad(18), 0.05}}))
    CA.handsIn(h, true); face(h, "unbothered")
    H.heroAura(S, h, ts, {storyT = ts, centreAt = function() return p end, poolAt = p, cam = cam, rim = 0, gs = 1.5, gop = 1.6, topa = 1.5,
      flow = V3(-d.X, 0.5, -d.Z), trailLen = 3.6, starMult = 1.6, starR = 10, pool = 4.5})
  end
  -- the light pouring out of the seam: a column of soft silver glows along the front of the seam, motes drifting out of it
  local sl = S._seam
  if sl then
    for k, g in ipairs(sl.glows) do
      local u = (k - 0.5) / #sl.glows
      local y = 3.0 + u * 13.6
      local wob = 0.06 * math.sin(lt * 3 + k)
      X.bbSet(g, O + V3(0.05 + wob, y, 2.0), 1.2 + 2.6 * u, 1 - (0.55 + 0.25 * math.sin(lt * 2.2 + k * 0.7)) * (0.7 + 0.3 * u))
    end
    for k, g in ipairs(sl.motes) do
      local ph = (lt * 0.35 + k / #sl.motes) % 1
      local y = 3.5 + (k * 1.37 % 1) * 12.5
      local side = (k % 2 == 0) and 1 or -1
      X.bbSet(g, O + V3(side * ph * 2.4, y + ph * 1.5, 2.1 + ph * 1.2), 0.45 + 0.3 * (1 - ph), 1 - 0.85 * math.sin(math.pi * ph), lt * 40 + k * 20)
    end
  end
  return look(cam, O + V3(H.knob(4, 2.5), H.knob(5, 8.5), H.knob(6, 3))), H.knob(7, 56), 0.0006
end, {far = 0.1, focus = 15, focusR = 40, camClear = 3, init = function(S)
  local hold = X.invis(X.sub("Props"), "SeamHold", CF(0, -500, 0), V3(0.1, 0.1, 0.1))
  local sl = {glows = {}, motes = {}}
  for k = 1, 14 do sl.glows[k] = X.bb(hold, "glow", 2, C(214, 226, 255), {br = 2.2, name = "SeamGlow"}) end
  for k = 1, 12 do sl.motes[k] = X.bb(hold, "star4", 0.6, C(232, 238, 255), {br = 2.6, name = "SeamMote"}) end
  S._seam = sl
end})

-- 905 the baker's son glowed green, like a pea (medium low frontal push; snap zoom OUT on "like" 7.273)
mk(905, "au_noon", function(lt, dur, S, t)
  H.park(S, {"BakerSon"})
  H.world(S, t)
  H.crowd(t, t > T.green + 0.2 and "cheer" or "idle")
  local bk = act(S, "BakerSon")
  local p = O + V3(-0.9, 2.7, 3.15)
  local press = sm(0.05, 0.35, lt)
  local lit = sm(T.green - 0.25, T.green + 0.15, t)
  if bk then
    H.place(bk, p, O + V3(-0.9, 0, 0))
    pose(bk, add(mix(P.stand, P.touch, press, lt, 1), {neck = {0, rad(28) * lit, 0}}))
    H.fc(bk, {LeftEyeClosed = 1 - lit, RightEyeClosed = lit > 0.5 and 0 or 1, LeftLipCornerPuller = lit, RightLipCornerPuller = lit, LeftCheekRaiser = lit, RightCheekRaiser = lit, JawDrop = 0.25 * lit})
  end
  X.vein(C(150, 230, 90), sm(T.green - 0.45, T.green, t), 1)
  local gb = S._green
  if gb then gb.CFrame = CF(p + V3(0, 2.4, 0.2)); local s0 = 4.2 * sm(T.green, T.green + 0.25, t); gb.Size = V3(s0, s0, s0); gb.Transparency = (s0 > 0.1) and 0.72 or 1 end
  local z = sm(7.273 - K.LS[5], 7.273 - K.LS[5] + 0.2, lt)
  local push = sm(0, 1.4, lt)
  local cam0 = p + V3(-2.4 + 0.5 * push, 3.1, 5.6 - 1.2 * push)
  local cam1 = O + V3(-11, 5, 24)
  local aim0 = p + V3(0, 3.6, 0); local aim1 = O + V3(-1, 8, 0)
  return look(cam0:Lerp(cam1, z), aim0:Lerp(aim1, z)), lerp(48, 70, z), 0.0015
end, {far = 0.2, focus = function(lt) return lt < 1.45 and 5.5 or 24 end, focusR = 8, init = function(S)
  local g = X.glowBall(X.sub("Props"), "Green", C(150, 230, 90), 0.1); g.Transparency = 1; S._green = g
end})

-- 906 the blacksmith's daughter slaps the handprint (low beside the stone, Dutch 8, quick push); the sparks start
mk(906, "au_noon", function(lt, dur, S, t)
  H.park(S, {"SmithDaughter"})
  H.world(S, t)
  H.crowd(t, "idle")
  local sd = act(S, "SmithDaughter")
  local p = O + V3(0.2, 2.7, 3.1)
  local slap = sm(0.2, 0.4, lt)
  if sd then H.place(sd, p, O + V3(0.2, 0, 0)); pose(sd, mix(P.stand, P.slapHand, slap, lt, 1)); face(sd, "smile") end
  X.vein(C(255, 140, 40), sm(0.35, 0.8, lt), 1)
  local sp = S._sp; if sp then sp.p.CFrame = CFrame.lookAt(O + V3(0, 16.0, 0.4), O + V3(-1.2, 22, -8)); sp.e.Rate = (t > T.sparks - 0.25) and 120 or 0 end
  local push = sm(0.1, 0.8, lt)
  local cam = p + V3(H.knob(1, 3.1) - 0.3 * push, H.knob(2, 1.2), H.knob(3, -0.4) + 0.5 * push)
  return roll(look(cam, p + V3(-0.4, 3.9, 0.2)), 8), H.knob(7, 58), 0.002
end, {far = 0.25, focus = 4, focusR = 6, init = function(S)
  local p1, e1 = X.sparks(X.sub("Props"), "Arc"); e1.Speed = NumberRange.new(16, 22); e1.SpreadAngle = Vector2.new(6, 6); e1.Acceleration = V3(0, -24, 0); e1.Lifetime = NumberRange.new(1.0, 1.3)
  S._sp = {p = p1, e = e1}
end})

-- 908 the prince's gold aura blazed up (low, tracking back in front of his strut; on "blazed" drop to his feet and tilt up the pillar)
mk(908, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Prince"})
  local pr = act(S, "Prince")
  local w = sm(0, 1.05, lt)
  local pp = (O + V3(2.6, 0, 11.5)):Lerp(O + V3(1.4, 2.7, 3.7), w)
  if pr then
    H.place(pr, pp, O + V3(1.4, 0, 0))
    local fing = sm(1.05, 1.35, lt)
    pose(pr, mix(add(P.strut, H.stroll(lt * 1.4, 0.8)), P.oneFinger, fing, lt, 2)); face(pr, "smile")
  end
  H.world(S, t, {pillarMul = 0.6})
  H.crowd(t, t > T.blazed and "cheer" or "idle")
  local up = sm(T.blazed - 0.05, T.blazed + 0.6, t)
  local back = (O + V3(1.4, 0, 3.7) - pp); back = V3(back.X, 0, back.Z); back = back.Magnitude > 0.1 and -back.Unit or V3(0, 0, 1)
  local cam0 = pp + V3(0, 0, 1) * lerp(5.5, 9, w) + V3(1.2, 2.6, 0)
  local cam1 = O + V3(H.knob(1, 8), H.knob(2, 1.2), H.knob(3, 27))
  local aim0 = pp + V3(0, 3.4, 0)
  local aim1 = O + V3(1.4, H.knob(5, 26), 3.7)
  return look(cam0:Lerp(cam1, up), aim0:Lerp(aim1, up)), lerp(56, H.knob(7, 84), up), 0.002 + 0.004 * up * (1 - up)
end, {far = 0.15, focus = 8, focusR = 20, over = {bloom = 0.2, bthr = 2.0}})

-- 12-13 v3: the square erupts, like real people: every townsperson starts late by 0.1-0.4 s (a few much later), some cheer, some wave,
-- some point at the prince; heads turn to the pillar (eyes first); breathing under it all. The banners snap in the breeze, birds lift.
mk(911, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Prince", "King"})
  local pr = act(S, "Prince"); if pr then H.place(pr, O + V3(1.4, 2.7, 3.7), O + V3(1.4, 0, 20)); pose(pr, P.armsWide); face(pr, "laugh") end
  local kg = act(S, "King"); if kg then H.place(kg, K.O.balcony + V3(0, -1.0, 0.6), K.O.balcony + V3(0, -1, 20)); pose(kg, P.armsWide); face(kg, "laugh") end
  H.world(S, t, {pillarMul = 0.85})
  H.crowdLife(t, "cheer", {at = O + V3(1.4, 0, 3.7), start = 17.86, lookAt = O + V3(1.4, 9, 3.7), fc = "laugh"})
  if H.LK then H.LK.wind(t, 1.3); H.LK.birds(X.sub("Props"), t, true) end
  local u = LFX and LFX.ease(0, dur, lt, 0, 0.02) or sm(0, dur, lt)
  local cam = (O + V3(H.knob(1, -26), H.knob(2, 18), H.knob(3, 44))):Lerp(O + V3(-14, 13, 30), u)
  return look(cam, O + V3(1.4, lerp(10, 16, u), 3.7)), H.knob(7, 76), 0.0016
end, {far = 0.05, focus = 30, focusR = 60, over = {bloom = 0.35}})

-- 912 the prince bowed to the crowd, twice (side-on wide, locked; on "twice" a snap zoom in to his peeking face)
mk(912, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Prince"})
  local pr = act(S, "Prince")
  local twice = T.twice - K.LS[12]
  local b1 = sm(0.2, 0.55, lt) * (1 - sm(0.95, 1.3, lt))
  local b2 = sm(twice - 0.1, twice + 0.25, lt)
  if pr then
    H.place(pr, H.PRINCE, H.PRINCE + V3(-1, 0, 6))
    pose(pr, mix(mix(P.stand, P.bow, b1, lt, 2), P.bowPeek, b2, lt, 2)); face(pr, b2 > 0.5 and "smile" or "laugh")
  end
  H.world(S, t, {pillarMul = 0.4})
  H.crowd(t, "cheer", {at = H.PRINCE})
  local f = V3(-1, 0, 6).Unit; local side = V3(f.Z, 0, -f.X)
  local snap = sm(twice, twice + 0.18, lt)
  local head = (pr and pr:FindFirstChild("Head") and pr.Head.Position) or (H.PRINCE + V3(0, 3.0, 0) + f * 0.9)
  local cam = H.PRINCE + side * H.knob(1, -15) + V3(0, H.knob(2, 2.4), 0)
  local aim = (H.PRINCE + V3(0, 3.8, 0)):Lerp(head, snap)
  return look(cam, aim), lerp(H.knob(7, 56), 16, snap), 0.001
end, {far = 0.2, focus = 15, focusR = 6, over = {bloom = 0.2, bthr = 2.0}})

-- ===================== 914-922: the walk up, nothing, the laugh, the shrug, the hush =====================
-- 914 I walked up slowly, chewing a piece of straw (profile track at knee height through the crowd)
mk(914, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local pr = act(S, "Prince"); if pr then H.place(pr, H.PRINCE, (H.heroAt(t))); pose(pr, P.strut); face(pr, "smile") end
  H.world(S, t, {pillarMul = 0.8})
  H.crowd(t, "idle", {at = H.heroAt(t)})
  local h, p, d = heroWalk(S, t, {walk = true})
  local side = V3(-d.Z, 0, d.X)
  local cam = p + side * H.knob(1, -6.5) + d * H.knob(3, 1.0) + V3(0, H.knob(2, 1.5), 0)
  return look(cam, p + V3(0, H.knob(5, 2.8), 0) + d * 0.6), H.knob(7, 58), 0.0015
end, {far = 0.3, focus = 6.5, focusR = 6, camClear = 7})

-- 915 I put one hand on the Aura Stone (over his shoulder from behind, tilting up the towering stone)
mk(915, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local pr = act(S, "Prince"); if pr then H.place(pr, H.PRINCE, O + V3(-0.2, 0, 3.4)); pose(pr, P.arms); face(pr, "smile") end
  H.world(S, t, {pillarMul = 0.7})
  H.crowd(t, "idle", {at = O + V3(0, 0, 3)})
  local h, p, d = heroWalk(S, t)
  local hand = sm(T.touch - 0.3, T.touch, t)
  if h then pose(h, mix(add(P.pockets, (t < 27.4) and H.stroll(t * 0.72, 0.9) or {}), P.heroTouch, hand, t, 0)); CA.handsIn(h, hand < 0.5); CA.handsIn(h, true, "Left") end
  local u = sm(0.2, dur, lt)
  local hp = H.heroAt(t)
  local cam = hp + V3(H.knob(1, 1.4), H.knob(2, 5.0), H.knob(3, 4.4) - 0.8 * u)
  local aim = (O + V3(-0.2, 6.3, 1.8)):Lerp(O + V3(0, 14, 0.5), u)
  return look(cam, aim), lerp(64, H.knob(7, 78), u), 0.001
end, {far = 0.15, focus = 5, focusR = 12})

-- 916 and nothing happened (dead side-on, medium wide, locked; a dove lands on top of the stone)
mk(916, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "idle", {at = O + V3(0, 0, 3)})
  local h, p, d = heroWalk(S, t)
  if h then pose(h, P.heroTouch); CA.handsIn(h, false); CA.handsIn(h, true, "Left"); face(h, "unbothered") end
  local q = S._dove
  if q then
    local land = sm(0.15, 0.75, lt)
    local top = O + V3(0.1, 17.3, 0.6)
    X.birdPose(q, CFrame.lookAt(top + V3(-4, 3, 2) * (1 - land), top + V3(-4, 3, 2) * (1 - land) + V3(1, -0.3 * (1 - land), 0)), land < 0.95 and (0.7 * sin(lt * 26)) or 0, land > 0.95 and 1 or 0)
  end
  local cam = O + V3(H.knob(1, 17), H.knob(2, 8.6), H.knob(3, 2.8))
  return look(cam, O + V3(0, H.knob(5, 9.2), 2.2)), H.knob(7, 64), 0.0002
end, {far = 0.05, focus = 17, focusR = 20, init = function(S) S._dove = X.bird(X.sub("Props"), 0.9) end})

-- 917 the whole square laughed. v4b (Astra item 9): no pan across the paving. Two witnesses in the front row, side by side, laughing at him
-- (the camera stands where he stands, a little lower than his eyes): the baker's son doubled over holding his belly, the blacksmith's
-- daughter pointing straight at the lens; shoulders bouncing out of step, eyes squeezed, mouths wide; the laughing crowd soft behind.
mk(917, "au_noon", function(lt, dur, S, t)
  H.park(S, {"BakerSon", "SmithDaughter"})
  local at = O + V3(-0.2, 2.7, 3.45)
  local pB, pS = O + V3(H.knob(10, -1.0), 0, 17.0), O + V3(H.knob(11, 0.85), 0, 17.5)
  H.hideNearAny({pB, pS}, 1.9)
  local mid = (pB + pS) / 2
  local toD = V3(at.X - mid.X, 0, at.Z - mid.Z).Unit
  local bk = act(S, "BakerSon")
  if bk then
    local ha = abs(sin(lt * pi * 4.2 + 0.6))
    H.place(bk, pB + V3(0, 0.05 * ha, 0), at)
    pose(bk, add(P.stand, {waist = {0.12 - 0.12 * ha, 0, 0.05}, neck = {-0.22 + 0.1 * ha, -0.12, 0}, rs = {0.55, 0, 0.35}, re = {1.5, 0, 0}, ls = {0.55, 0, -0.35}, le = {1.5, 0, 0}}))
    if LFX then LFX.castFace(bk, {t = t, ta = t, expr = "bigLaugh", blink = false, dart = 0, j = 0.65 + 0.35 * ha}) end
  end
  local sd = act(S, "SmithDaughter")
  if sd then
    local ha = abs(sin(lt * pi * 5.0 + 1.9))
    H.place(sd, pS + V3(0, 0.05 * ha, 0), at)
    pose(sd, add(P.point, {waist = {0.1 - 0.1 * ha, 0.1, 0}, neck = {-0.25 + 0.1 * ha, 0.1, 0}, rs = {1.85, 0, 0.05}, ls = {0.5 + 0.15 * ha, 0, -0.25}, le = {1.6, 0, 0}}))
    if LFX then LFX.castFace(sd, {t = t, ta = t, expr = "bigLaugh", blink = false, dart = 0, j = 0.6 + 0.4 * ha}) end
  end
  H.world(S, t, {pillar = {jitter = lt}, pillarMul = 0.3})
  H.crowd(t, "laugh", {at = O + V3(-0.2, 0, 3.4)})
  local u = sm(0, dur, lt)
  local cam = mid + toD * lerp(H.knob(1, 6.2), 5.7, u) + V3(0, H.knob(2, 5.0), 0)
  return look(cam, mid + V3(0, H.knob(5, 3.4), 0)), H.knob(7, 52), 0.0015
end, {far = 0.35, focus = 6.1, focusR = 2.4, camClear = 2})

-- 919 I shrugged, put my hands in my pockets (close-up, eye level, slow push; half a second of being overlooked)
mk(919, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t, {pillarMul = 0.6})
  H.crowd(t, "laugh", {at = O + V3(-0.2, 0, 3.4)})
  local h = act(S, "Hero")
  local p = O + V3(-0.2, 2.7, 3.45)
  if h then
    H.place(h, p, p + V3(0, 0, 1))
    local sh = sm(0.1, 0.45, lt) * (1 - sm(0.6, 0.95, lt))
    local pk = sm(0.8, 1.3, lt)
    -- 12-13 reshoot: the shrug lifts the arms a little out (it used to swing the hands into the hips), and the hands reach the
    -- pockets in two steps: to just outside them in front of the hips, then in (hidden as they reach the cloth)
    local pk1, pk2 = clamp(pk / 0.6, 0, 1), clamp((pk - 0.6) / 0.4, 0, 1)
    local base = (pk2 > 0) and mix(P.pocketsOut, P.pockets, pk2, lt, 0) or mix(P.stand, P.pocketsOut, pk1, lt, 0)
    local shr = {}; for k2, v2 in pairs(P.shrugAdd) do shr[k2] = {v2[1] * sh, v2[2] * sh, v2[3] * sh} end
    pose(h, add(add(base, {neck = {-0.06, 0, 0}}), shr))
    CA.handsIn(h, pk > (CA.POCKETHIDE or 0.45))      -- hidden just before they reach the cloth (audit 12-13: contact from pk 0.48)
    face(h, (lt > 0.75 and lt < 1.3) and "down" or "unbothered")
  end
  local head = h and h:FindFirstChild("Head") and h.Head.Position or (p + V3(0, 4.4, 0))
  local push = sm(0, dur, lt)
  local cam = head + V3(H.knob(1, 0.8), H.knob(2, 0.05), lerp(H.knob(3, 4.4), 3.6, push))
  return look(cam, head + V3(0, H.knob(5, -0.55), 0)), H.knob(7, 50), 0.0008
end, {far = 0.5, focus = 4, focusR = 1.5})

-- 920 and walked away (high from the top of the stone, past the dove, locked)
mk(920, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Hero", "Prince"})
  local pr = act(S, "Prince"); if pr then H.place(pr, H.PRINCE, (H.heroAt(t))); pose(pr, P.laughBend); face(pr, "laugh") end
  H.world(S, t, {pillarMul = 0.5})
  H.crowd(t, "laugh", {at = H.heroAt(t)})
  local h, p, d = heroWalk(S, t)
  local q = S._dove; if q then X.birdPose(q, CFrame.lookAt(O + V3(0.35, 17.3, 1.4), O + V3(0.35, 17.3, 3.4)), 0, 1) end
  local cam = O + V3(H.knob(1, -0.6), H.knob(2, 18.6), H.knob(3, -0.6))
  return look(cam, O + V3(H.knob(4, 1.6), 0, H.knob(6, 17))), H.knob(7, 68), 0.0002
end, {far = 0.05, focus = 18, focusR = 20, init = function(S) S._dove = X.bird(X.sub("Props"), 0.9) end})

-- 921 then every sound in the square (the prince mid-laugh, no sound; he touches his throat; medium slow push)
mk(921, "au_hush", function(lt, dur, S, t)
  H.park(S, {"Prince"})
  local pr = act(S, "Prince")
  local f = V3(-1, 0, 6).Unit
  local th = sm(0.6, 1.0, lt)
  if pr then
    H.place(pr, H.PRINCE, H.PRINCE + f * 6)
    pose(pr, mix(add(P.laughBend, {waist = {-0.2 * (1 - th) + 0.05 * sin(lt * 12) * (1 - th), 0, 0}}), P.touchThroat, th, lt, 2))
    H.fc(pr, {JawDrop = 0.6, LeftLipCornerPuller = 0.8 * (1 - th), RightLipCornerPuller = 0.8 * (1 - th), LeftInnerBrowRaiser = th, RightInnerBrowRaiser = th, LeftBrowLowerer = 0.4 * th, LeftEyeClosed = 0.6 * (1 - th), RightEyeClosed = 0.6 * (1 - th)})
  end
  H.world(S, t, {pillarMul = 0.3})
  H.crowd(t, "hush", {at = H.PRINCE})
  local head = H.PRINCE + V3(0, 3.2, 0)
  local side = V3(f.Z, 0, -f.X)
  local push = sm(0, dur, lt)
  local cam = head + f * lerp(H.knob(1, 9.5), 7.5, push) + side * H.knob(2, 1.4) + V3(0, H.knob(3, 0.6), 0)
  return look(cam, head + V3(0, H.knob(5, 0.2), 0)), H.knob(7, 30), 0.0006
end, {far = 0.4, focus = 8.5, focusR = 2.5})

-- 922 stopped, even the birds (twelve doves on the rope, still, all facing him; one feather falls; low, Dutch 10, slow push)
mk(922, "au_hush", function(lt, dur, S, t)
  H.park(S, {})
  H.world(S, t)
  H.crowd(t, "hush")
  local rope = workspace.AU:FindFirstChild("DoveRope", true)
  local A_ = rope and rope:GetAttribute("A") or (O + V3(-11, 37.6, -81.6)); local B_ = rope and rope:GetAttribute("B") or (O + V3(11, 37.6, -81.6))
  local sag = rope and rope:GetAttribute("Sag") or 1.2
  local toward = H.heroAt(t)
  for i, q in ipairs(S._doves or {}) do
    local u = (i - 0.5) / 12
    local p = A_:Lerp(B_, u) - V3(0, sag * 4 * u * (1 - u), 0) + V3(0, 0.55, 0)
    X.birdPose(q, CFrame.lookAt(p, V3(toward.X, p.Y, toward.Z)), 0, 1)
  end
  local fe = S._feather
  if fe then local fu = sm(0.2, dur, lt); local p0 = A_:Lerp(B_, 0.58) + V3(0, 0.2, 0); fe.CFrame = CF(p0 + V3(0.6 * sin(lt * 3), -7 * fu, 0.4 * cos(lt * 2.4))) * ANG(0, lt * 2, 0.6 * sin(lt * 3.2)) end
  local push = sm(0, dur, lt)
  local mid = A_:Lerp(B_, 0.5)
  local cam = mid + V3(H.knob(1, 2), H.knob(2, -4.5), lerp(H.knob(3, 10), 8.5, push))
  return roll(look(cam, mid + V3(0, H.knob(5, 0.3), 0)), 10), H.knob(7, 64), 0.0004
end, {far = 0.0, focus = 20, focusR = 30, over = {dof = false}, init = function(S)
  local f = X.sub("Props")
  S._doves = {}; for i = 1, 12 do S._doves[i] = X.bird(f, 0.95) end
  local fe = Instance.new("Part"); fe.Name = "Feather"; fe.Anchored = true; fe.CanCollide = false; fe.CastShadow = false; fe.Size = V3(0.08, 0.02, 0.5); fe.Color = C(250, 250, 252); fe.Material = Enum.Material.SmoothPlastic; fe.Parent = f
  S._feather = fe
end})

-- ===================== 923 STILLNESS (no words): locked; he strolls past in the foreground, the frozen prince and pillar behind (as filmed at Gate 2) =====================
local GUARDKIT = {"Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4"}
local function keep(list, more) local o = {}; for _, v in ipairs(list) do o[#o + 1] = v end; for _, v in ipairs(more or {}) do o[#o + 1] = v end; return o end
mk(923, "au_hush", function(lt, dur, S, t)
  H.park(S, keep(GUARDKIT, {"Hero", "Prince"}))
  local pr = act(S, "Prince"); if pr then H.place(pr, H.PRINCE, H.PRINCE + V3(-1, 0, 6)); pose(pr, P.stunned or P.stand); H.fc(pr, {JawDrop = 0.3, LeftBrowRaiser = 0.6, RightBrowRaiser = 0.6}) end
  H.world(S, t)
  H.crowd(t, "hush")
  H.guards(S, t, {face = "shock"})
  local h, p, d = heroWalk(S, t)
  local mid = H.heroAt(39.6)
  local side = V3(-d.Z, 0, d.X)
  local cam = mid + side * H.knob(1, 2.5) + V3(0, H.knob(2, 3.4), 0) + d * H.knob(3, 10)
  return look(cam, mid + V3(0, H.knob(5, 3.2), 0) - side * 2 - d * H.knob(6, -1)), H.knob(7, 58), 0.0004
end, {far = 0.02, focus = 26, focusR = 80, over = {dof = false}})

-- ===================== 924 behind me, the Aura Stone (his face fills the right half; focus slides to the stone's silver hairline) =====================
mk(924, "au_hush", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "hush")
  local h, p, d = heroWalk(S, t)
  local hd = h and h:FindFirstChild("Head")
  local head = hd and hd.Position or (p + V3(0, 4.4, 0))
  local f = -d
  local r = f:Cross(V3(0, 1, 0)).Unit
  local back = sm(0, dur, lt)
  local cam = head + d * lerp(H.knob(1, 3.0), 3.3, back) + r * H.knob(2, -1.2) + V3(0, H.knob(3, 0.05), 0)
  local aim = head - d * 6 - r * H.knob(4, -2.5) + V3(0, H.knob(5, 0.8), 0)
  return look(cam, aim), H.knob(7, 56), 0.0006
end, {far = 0.45, focusR = 2.5, focus = function(lt, dur) return lerp(3.0, 23, sm(0.25, 0.95, lt)) end})

-- ===================== 926 boom rolled across the cobbles (a ring of force; ground camera racing out with it) =====================
mk(926, "au_hush", function(lt, dur, S, t)
  H.park(S, keep(GUARDKIT, {"Hero"}))
  H.world(S, t)
  H.guards(S, t, {face = "shock"})
  local tb = t - T.boom
  local r = (tb > 0) and (7.5 + tb * 26) or 0
  local bm = H.boom(); X.boomSet(bm, O, r, (tb > 0) and (1 - sm(1.3, 1.8, tb)) or 0)
  local recoil = clamp((r - 22) / 12, 0, 1)
  H.crowd(t, (recoil > 0) and "back" or "hush", {u = recoil, from = O, back = 1.6 * recoil})
  H.hats(O, r, 9)
  local h, p, d = heroWalk(S, t)
  local hd = H.heroAt(t)
  local dir = V3(hd.X - O.X, 0, hd.Z - O.Z).Unit
  local side = V3(-dir.Z, 0, dir.X)
  local rc = clamp(math.max(r, 8) - H.knob(1, 7), 16.5, 40)   -- never inside the dais (outer step radius 15); the ring runs ahead into frame
  local cam = O + dir * rc + side * H.knob(2, 1.6) + V3(0, H.knob(3, 1.5), 0)
  local aim = O + dir * (rc + 10) + side * 0.4 + V3(0, H.knob(5, 0.9), 0)
  return look(cam, aim), H.knob(7, 74), 0.004 * (1 - sm(0, 0.6, tb))
end, {far = 0.1, focus = 8, focusR = 20, camClear = 3})

-- ===================== 928 all the colour drained out of the square (the grey wave from the stone; ends on the prince's grey sleeves) =====================
mk(928, "au_hush", function(lt, dur, S, t)
  _G.AUPEBR = 7.5                                -- Gate B: no pebble hanging across his face at the end (slow-mo moved them)
  H.park(S, keep(GUARDKIT, {"Hero", "Prince"}))
  local pr = act(S, "Prince")
  local look2 = sm(T.drain + 0.6, T.drain1 + 0.3, t)
  if pr then H.place(pr, H.PRINCE, H.PRINCE + V3(-1, 0, 6)); pose(pr, mix(P.stunned or P.stand, P.lookDown, look2, lt, 2)); H.fc(pr, {JawDrop = 0.45 * look2, LeftBrowRaiser = 0.8, RightBrowRaiser = 0.8, LeftUpperLidRaiser = 0.6, RightUpperLidRaiser = 0.6}) end
  H.world(S, t, {pillarMul = 0.45})
  -- the light follows the wave: hush daylight to the drained grey preset (bloom capped: the colour bleeds out, never a white flash)
  local w = sm(T.drain, T.drain1, t)
  S._cover = {ex = lerp(0.1, -0.16, w), br = lerp(3.3, 3.0, w), sat = lerp(0.26, -0.12, w), con = lerp(0.12, 0.2, w), envS = lerp(1, 0.15, w), rays = 0, bloom = 0.18, bthr = 2.2}
  if pr then H.key(pr, w) end
  H.crowd(t, "gasp")
  H.guards(S, t, {face = "shock"})
  local h, p, d = heroWalk(S, t)
  if h then H.heroAura(S, h, t, {eyes = 0}) end
  local u = sm(H.knob(8, 1.0), dur - 0.05, lt)
  local ph = H.PRINCE + V3(0, 4.3, 0)
  local cam0 = O + V3(H.knob(1, 22), H.knob(2, 12), H.knob(3, 30))
  local cam1 = ph + V3(-2.2, 1.4, 8.0)
  local aim0 = O + V3(0, 3.5, 0)
  local aim1 = ph + V3(0, -0.9, 0)
  return look(cam0:Lerp(cam1, u), aim0:Lerp(aim1, u)), lerp(H.knob(7, 70), 40, u), 0.0008
end, {far = 0.05, focus = function(lt, dur) return lerp(36, 8.3, sm(1.0, dur, lt)) end, focusR = 30})

-- 12-13 v3 SLOW-MO ROCK MOMENT 2 lands here, on "cracked" (41.676, a hard downbeat): the picture drops to 30 % speed inside the fixed shot.
-- Physical break: a crack of light RUNS up and down the stone's face from the handprint (a moving light with shadows), then the halves part;
-- thick slate fragments burst from the seam, arc on gravity, bounce on the dais steps and settle; a lit dust plume billows; grit rains.
-- The two kids react late (a person needs 0.2 s): eyes widen first, then the flinch, in slow motion; silver light rakes their faces.
local CRACKK = 0.3
mk(925, "au_hush", function(lt, dur, S, t)
  S._slowK = CRACKK
  local ta = (LFX and LFX.slow(t, T.crack, CRACKK)) or t
  local tau = ta - T.crack
  H.park(S, {"BakerSon", "SmithDaughter"})
  H.world(S, ta, {splitGlow = 0.12})
  -- the split follows the crack's run (halves start parting once it has reached the top)
  -- Gate B: no neon. The old white hairline seam goes off (the dark fissure of LK.crack replaces it), the inner sheets barely glow
  -- (no white bloom at the top of the split); the light comes from INSIDE: a shadow-casting cool light in the seam that lights dust and faces
  X.split(sm(0.09, 0.55, tau), 0.12)
  X.seam(0)
  do
    local st = X.stone(); local cl = st and st:FindFirstChild("CrackLight"); local l = cl and cl:FindFirstChildOfClass("PointLight")
    if l then l.Brightness = 2.6 * sm(0.0, 0.35, tau); l.Range = 17; l.Shadows = true; l.Color = C(212, 222, 255) end
  end
  if H.LK then
    H.LK.crack(X.sub("Props"), clamp(tau / 0.1, 0, 1.15), 1)
    H.LK.debris(X.sub("Props"), tau - 0.08)
    H.LK.dust(X.sub("Props"), tau > 0.1)
    H.LK.wind(ta, 0)
  end
  H.crowdLife(ta, "idle", {lookAt = O + V3(0, 8, 0)})
  local bk = act(S, "BakerSon"); local sd = act(S, "SmithDaughter")
  local jump = LFX and LFX.ease(0.2, 0.62, tau, 0.08, 0.05) or 0
  local eyesW = sm(0.14, 0.24, tau)
  if bk then
    H.place(bk, O + V3(-3.6 - 0.8 * jump, 2.7, 4.8 + 0.6 * jump), O + V3(0, 0, 2))
    LFX.apply(bk, LFX.mul(LFX.spec(mix(P.stand, P.gasp, jump, nil)), LFX.breath(ta, 7.7, 0.6)))
    LFX.castFace(bk, {t = ta, ta = ta, expr = "neutral", expr2 = "gasp", x = math.max(eyesW * 0.5, jump), lookAt = O + V3(0, 9, 0), seed = 2.2, dart = 0.1})
  end
  if sd then
    H.place(sd, O + V3(3.4 + 0.8 * jump, 2.7, 3.6 + 0.6 * jump), O + V3(0, 0, 1))
    LFX.apply(sd, LFX.mul(LFX.spec(mix(P.stand, P.handsMouth, jump, nil)), LFX.breath(ta, 9.1, 0.6)))
    LFX.castFace(sd, {t = ta, ta = ta, expr = "neutral", expr2 = "stunned", x = math.max(eyesW * 0.5, jump), lookAt = O + V3(0, 9, 0), seed = 6.4, dart = 0.1})
  end
  local snap = LFX and LFX.ease(0.0, 0.22, lt, 0, 0.08) or sm(0.0, 0.18, lt)
  local cam = (O + V3(4, 3.3, 14)):Lerp(O + V3(H.knob(1, 2.4), H.knob(2, 3.3), H.knob(3, 10.6)), snap)
  return look(cam, O + V3(0, H.knob(5, 8.4), 0.8)), H.knob(7, 82), 0.0024
end, {far = 0.2, focus = 11, focusR = 10, over = {bloom = 0.16, bthr = 2.5}, init = function(S)
  if H.LK then H.LK.debrisHide(); H.LK.crackHide() end
end})

-- ===================== 927 every pebble floated up (close on Guard 1's crossed eyes, crane up and back through the pebble field) =====================
mk(927, "au_hush", function(lt, dur, S, t)
  H.park(S, {"Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4"})
  H.world(S, t, {pebbles = true})
  H.crowd(t, "gasp")
  H.guards(S, t, {face = "shock"})
  local pb = H.pebbles()
  X.pebblesSet(pb, clamp((t - 45.3) / 1.2, 0, 1), t)
  local u = sm(0.35, dur, lt)
  local gp = O + V3(H.GX[1], 0, H.GZ)
  local cam = (gp + V3(0.4, 5.9, 2.6)):Lerp(O + V3(H.knob(1, -9), H.knob(2, 12), H.knob(3, -33)), u)
  local aim = (gp + V3(0, 5.6, 0)):Lerp(O + V3(H.knob(4, 5), H.knob(5, 2), H.knob(6, 24)), u)
  return look(cam, aim), lerp(54, H.knob(7, 74), u), 0.001
end, {far = 0.06, focus = 30, focusR = 80, camClear = 9})

return L
