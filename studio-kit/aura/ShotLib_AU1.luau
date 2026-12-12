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
  H.place(h, p, p + d)
  local ph = t * 0.72
  local amp = (v > 0.2 or o.walk) and 1 or 0
  local spec = add(P.pockets, amp > 0 and H.stroll(ph, 0.9) or {})
  if o.tilt then spec = add(spec, {neck = {0, 0, o.tilt}}) end
  pose(h, spec)
  CA.handsIn(h, true)
  face(h, o.face or "unbothered")
  return h, p, d
end
L.heroWalk = heroWalk

-- ===================== 901 FRAME 0 =====================
-- the drained daylight square, the hero in full colour striding away from the split stone, hands in pockets, hay, silver eyes with trails,
-- stars falling and pooling at his feet, the gold star by his left boot, pebbles hanging, the grey crowd frozen behind, four spears flat;
-- black sky in the top third. Low, 35 degrees off his front-left, 11 studs. Crash push 10 % in 0.3 s, then a slow push.
local F0T = 64.8
local F0 = O + V3(3.4, 0, 27.0)
mk(901, "au_f0", function(lt, dur, S, t)
  local ts = F0T + lt
  H.park(S, {"Hero", "Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4"})
  H.world(S, ts, {pillar = {bright = 0}, skyEdge = H.knob(9, 51)})
  H.dragonPose({root = CF(O + V3(0, -300, 0)), clock = 1})
  H.crowd(ts, "gasp")
  H.hideNear(F0, 8)
  H.guards(S, ts, {dropped = true})
  local h = act(S, "Hero")
  local cam = F0 + V3(H.knob(1, 1.6), H.knob(2, 1.5), H.knob(3, 7.6))
  if h then
    -- mid-stride, walking away from the split stone toward camera-left; body half-turned, the head turned back over his right shoulder
    -- toward the lens (face in 3/4), hands in pockets, hay, silver eyes with trails
    local d = V3(H.knob(10, -0.86), 0, H.knob(11, 0.52)).Unit
    local p = F0 + d * lt * 0.9
    H.place(h, p, p + d)
    local turn = rad(H.knob(12, 62))
    pose(h, add(add(P.pockets, H.stroll(0.22 + lt * 0.45, 1.0)), {neck = {-0.06, turn * 0.65, 0.08}, waist = {0, turn * 0.35, 0}}))
    CA.handsIn(h, true); face(h, "unbothered")
    -- the ribbons stream back along his path (screen right) and up into the night, never hidden behind his head
    H.heroAura(S, h, ts, {storyT = ts, trailLen = H.knob(18, 4.6), drift = V3(H.knob(13, 0.4), H.knob(14, 2.2), H.knob(15, -0.4)), curl = 0.8, wscale = 1.25,
      flow = V3(-d.X, 0.45, -d.Z), centreAt = function() return F0 end, poolAt = p, cam = cam, pool = H.knob(16, 5), gs = H.knob(17, 1.7), gop = H.knob(19, 1.8), topa = H.knob(20, 1.7), rim = 0})
  end
  local z = sm(0, 0.3, lt)
  local V = lerp(H.knob(7, 80), H.knob(8, 72), z) - 1.5 * sm(0.3, dur, lt)
  return look(cam + V3(0, 0, -lt * 0.3), F0 + V3(H.knob(4, -1.6), H.knob(5, 6.8), H.knob(6, -9))), V, 0.0015
end, {far = 0.12, focus = 8, focusR = 40, pad = 0, init = function(S) end})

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

-- ===================== 904 that morning: the whole festive square (crane down from the banner line over the crowd to the dais) =====================
mk(904, "au_noon", function(lt, dur, S, t)
  H.park(S, {"BakerSon", "King", "SmallGirl", "SmithDaughter", "Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4", "Reader", "Prince"})
  H.world(S, t)
  H.crowd(t, "idle")
  H.guards(S, t)
  local u = sm(-0.1, dur, lt)
  local bk = act(S, "BakerSon")
  if bk then local p = (O + V3(-1.5, 0, 16.5)):Lerp(O + V3(-0.6, 2.7, 4.2), sm(0.2, 1.4, lt)); H.place(bk, p, O); pose(bk, mix(P.run, P.stand, sm(1.0, 1.5, lt), lt, 1)); face(bk, "smile") end
  local kg = act(S, "King"); if kg then H.place(kg, G and nil or (K.O.balcony + V3(0, -1.0, 0.6)), K.O.balcony + V3(0, -1, 20)); pose(kg, P.calm); face(kg, "smile") end
  local sg = act(S, "SmallGirl"); if sg then H.place(sg, O + V3(-0.6, 0, 19.2), O); pose(sg, P.stand); face(sg, "smile") end
  local sd = act(S, "SmithDaughter"); if sd then H.place(sd, O + V3(0.8, 0, 21.4), O); pose(sd, P.stand); face(sd, "smile") end
  local rd = act(S, "Reader"); if rd then H.place(rd, K.O.lectern + V3(1.6, 0, 0.4), O + V3(0, 0, 3)); pose(rd, P.readBook); face(rd, "smile") end
  local pr = act(S, "Prince"); if pr then H.place(pr, O + V3(3.2, 0, 23), O); pose(pr, P.strut); face(pr, "smile") end
  H.perch(S, t)
  local cam = (O + V3(H.knob(1, -10), H.knob(2, 40), H.knob(3, 64))):Lerp(O + V3(-5, 11, 46), u)
  local aim = (O + V3(0, 4, -18)):Lerp(O + V3(0, 8, -22), u)
  return look(cam, aim), lerp(H.knob(7, 74), 72, u), 0.001
end, {far = 0.05, focus = 60, focusR = 120})

-- ===================== 907 sparks that bounced off a guard's shield (chase the arc over the stone, whip onto the shield, the grin) =====================
mk(907, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Guard1", "Guard2", "Guard3", "Guard4", "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4", "SmithDaughter"})
  H.world(S, t)
  H.crowd(t, "idle")
  H.guards(S, t)
  local sh2 = act(S, "Shield2"); if sh2 then sh2:PivotTo(CF(O + V3(0, -300, 0))) end
  local g = act(S, "Guard1")
  local lift = sm(0.25, 0.6, lt)
  if g then
    pose(g, mix(P.spearHold, add(P.shieldUp, {ls = {1.1, 0, -0.2}, le = {0.6, 0, 0}, neck = {0.12 - 0.25 * sm(1.2, 1.6, lt), 0, 0}, rs = {0.1, 0, 0.25}, re = {0.3, 0, 0}}), lift, lt, 1))
    H.fc(g, {LeftLipCornerPuller = 0.5 + 0.5 * sm(1.1, 1.5, lt), RightLipCornerPuller = 0.5 + 0.5 * sm(1.1, 1.5, lt), LeftCheekRaiser = 0.7, RightCheekRaiser = 0.7, JawDrop = 0.2})
    local lh = g:FindFirstChild("LeftHand"); local sh = act(S, "Shield1")
    if lh and sh then sh:PivotTo(CFrame.lookAt(lh.Position + V3(0, 0.9, 0.8), lh.Position + V3(0, 6, 10))) end
    local sp = act(S, "Spear1"); local gp0 = O + V3(H.GX[1], 0, H.GZ)
    if sp then sp:PivotTo(CF(gp0 + V3(1.4, 0, -0.6)) * ANG(rad(-8), 0, rad(-10))) end
  end
  local sd = act(S, "SmithDaughter"); if sd then H.place(sd, O + V3(0.2, 2.7, 3.1), O + V3(0.2, 0, 0)); pose(sd, P.slapHand); face(sd, "smile") end
  X.vein(C(255, 140, 40), 1, 1)
  -- the arc of sparks: a stream from the stone top over to the shield, a shower off the shield face
  local arc, shower = S._arc, S._shower
  local sh = act(S, "Shield1")
  if arc and sh then
    arc.p.CFrame = CFrame.lookAt(O + V3(0, 16.0, 0.4), O + V3(-1.2, 22, -8))
    arc.e.Rate = 120
    shower.p.CFrame = CFrame.lookAt(sh:GetPivot().Position + V3(0, 0.3, 0.3), sh:GetPivot().Position + V3(0, 6, 8))
    shower.e.Rate = lift > 0.5 and 220 or 0
  end
  -- whip pan onto the shield and settle close on the grin over the rim
  local gp = O + V3(H.GX[1], 0, H.GZ)
  local cam = (O + V3(-6, 12, -4)):Lerp(gp + V3(H.knob(1, -5.0), H.knob(2, 4.4), H.knob(3, 6.2)), sm(0.2, 0.9, lt))
  local aim = (O + V3(-1, 18, -6)):Lerp(gp + V3(0.3, H.knob(5, 5.6), -0.4), sm(0.15, 0.85, lt))
  return look(cam, aim), lerp(70, H.knob(7, 62), sm(0.2, 1.2, lt)), 0.002
end, {far = 0.2, focus = 6, focusR = 10, init = function(S)
  local f = X.sub("Props")
  local p1, e1 = X.sparks(f, "Arc"); e1.Speed = NumberRange.new(16, 22); e1.SpreadAngle = Vector2.new(6, 6); e1.Acceleration = V3(0, -24, 0); e1.Lifetime = NumberRange.new(1.0, 1.3)
  local p2, e2 = X.sparks(f, "Shower"); e2.SpreadAngle = Vector2.new(70, 70); e2.Speed = NumberRange.new(10, 18)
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

-- ===================== 910 the king shouted (crane up from under the balcony to a frontal medium close-up) =====================
mk(910, "au_noon", function(lt, dur, S, t)
  H.park(S, {"King", "Prince"})
  H.world(S, t)
  H.crowd(t, "cheer")
  local kg = act(S, "King")
  local B = K.O.balcony
  if kg then
    local up = sm(0.0, 0.5, lt)
    H.place(kg, B + V3(0, -1.0, 0.6 + 1.6 * up), B + V3(0, -1, 20))
    pose(kg, mix(P.calm, P.armsWide, up, lt, 2))
    H.fc(kg, {JawDrop = (t > T.kingLine) and (0.35 + 0.4 * (0.5 + 0.5 * sin(lt * 17))) or 0.2, LeftBrowRaiser = 0.9, RightBrowRaiser = 0.9, LeftLipCornerPuller = 0.6, RightLipCornerPuller = 0.6, LeftUpperLidRaiser = 0.5, RightUpperLidRaiser = 0.5})
  end
  local pr = act(S, "Prince"); if pr then H.place(pr, O + V3(1.4, 2.7, 3.7), O + V3(1.4, 0, 0)); pose(pr, P.strut) end
  H.perch(S, t)
  local u = sm(0.0, 0.85, lt)
  local cam = (B + V3(1.5, -16, 14)):Lerp(B + V3(H.knob(1, 0.5), H.knob(2, 2.7), H.knob(3, 9.2)), u)
  local aim = (B + V3(0, -2, 0)):Lerp(B + V3(0, 2.6, 2.2), u)
  return look(cam, aim), lerp(80, H.knob(7, 48), u), 0.002
end, {far = 0.3, focus = 8, focusR = 6})

-- ===================== 913 then it was my turn: whip to the stable; push in on him leaning in the door, hay in his mouth, the horse =====================
mk(913, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Hero"})
  H.world(S, t)
  H.crowd(t, "idle", {at = K.O.stable})
  local st = workspace.AU:FindFirstChild("Stable")
  local door = st and st:GetAttribute("Door") or K.O.stable
  local fdir = st and st:GetAttribute("Facing") or V3(0.79, 0, -0.62)
  local right = -fdir:Cross(V3(0, 1, 0)).Unit      -- the side away from the swung-open upper door leaf
  local h = act(S, "Hero")
  local hp = door + right * 3.7 + fdir * 0.55
  if h then
    H.place(h, hp, hp + fdir - right * 0.5)
    pose(h, add(P.lean, {neck = {-0.08, -0.12 + 0.06 * sin(lt * 1.3), 0.05}}))
    CA.handsIn(h, false)
    face(h, "unbothered")
  end
  H.horse(S, door + fdir * 0.2, fdir, lt)
  local u = sm(0.25, dur, lt)
  local eye = (h and h:FindFirstChild("Head") and h.Head.Position) or (hp + V3(0, 4.3, 0))
  local cam = (eye + fdir * 14 - right * 4 + V3(0, 1, 0)):Lerp(eye + fdir * H.knob(1, 5.2) - right * H.knob(2, 1.8) + V3(0, H.knob(3, -0.3), 0), u)
  return look(cam, eye + V3(0, -0.5, 0) - right * 1.0), lerp(66, H.knob(7, 50), u), 0.0015
end, {far = 0.35, focus = 4.6, focusR = 3})

-- ===================== 918 and the prince laughed loudest (low, Dutch 12) =====================
mk(918, "au_noon", function(lt, dur, S, t)
  H.park(S, {"Prince"})
  local pr = act(S, "Prince")
  if pr then
    H.place(pr, H.PRINCE, O + V3(-0.2, 0, 3.4))
    pose(pr, mix(P.laughBend, P.laughBend, 0, nil)); pose(pr, add(P.laughBend, {waist = {-0.45 + 0.08 * sin(lt * 14), 0, 0}, neck = {0.5, 0, 0}, rs = {0.2, 0, 0}, re = {1.9, 0, 0}, ls = {0.9, 0, -0.2}, le = {0.2, 0, 0}}))
    H.fc(pr, {JawDrop = 0.75 + 0.15 * sin(lt * 14), LeftEyeClosed = 0.85, RightEyeClosed = 0.85, LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftCheekRaiser = 1, RightCheekRaiser = 1})
  end
  H.world(S, t, {pillar = {jitter = lt}})
  H.crowd(t, "laugh", {at = O + V3(-0.2, 0, 3.4)})
  local toH = (O + V3(-0.2, 0, 3.4) - H.PRINCE); toH = V3(toH.X, 0, toH.Z).Unit
  local sideV = V3(toH.Z, 0, -toH.X)
  local cam = H.PRINCE + toH * H.knob(1, 4.2) + sideV * H.knob(2, 1.2) + V3(0, H.knob(3, 1.3), 0)
  return roll(look(cam, H.PRINCE + V3(0, H.knob(5, 4.0), 0) + toH * 0.4), H.knob(8, 12)), H.knob(7, 64), 0.002
end, {far = 0.25, focus = 5, focusR = 6})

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
  local recoil = clamp((r - 30) / 12, 0, 1)
  H.crowd(t, (recoil > 0) and "back" or "hush", {u = recoil, from = O, back = 1.2 * recoil})
  local h, p, d = heroWalk(S, t)
  local hd = H.heroAt(t)
  local dir = V3(hd.X - O.X, 0, hd.Z - O.Z).Unit
  local side = V3(-dir.Z, 0, dir.X)
  local rc = clamp(math.max(r, 8) - H.knob(1, 5), 16.5, 40)   -- never inside the dais (outer step radius 15)
  local cam = O + dir * rc + side * H.knob(2, 1.6) + V3(0, H.knob(3, 1.5), 0)
  local aim = O + dir * (rc + 10) + side * 0.4 + V3(0, H.knob(5, 0.9), 0)
  return look(cam, aim), H.knob(7, 74), 0.004 * (1 - sm(0, 0.6, tb))
end, {far = 0.1, focus = 8, focusR = 20, camClear = 3})

-- ===================== 928 all the colour drained out of the square (the grey wave from the stone; ends on the prince's grey sleeves) =====================
mk(928, "au_hush", function(lt, dur, S, t)
  H.park(S, keep(GUARDKIT, {"Hero", "Prince"}))
  local pr = act(S, "Prince")
  local look2 = sm(T.drain + 0.6, T.drain1 + 0.3, t)
  if pr then H.place(pr, H.PRINCE, H.PRINCE + V3(-1, 0, 6)); pose(pr, mix(P.stunned or P.stand, P.lookDown, look2, lt, 2)); H.fc(pr, {JawDrop = 0.45 * look2, LeftBrowRaiser = 0.8, RightBrowRaiser = 0.8, LeftUpperLidRaiser = 0.6, RightUpperLidRaiser = 0.6}) end
  H.world(S, t)
  -- the light follows the wave: hush daylight to the drained grey preset
  local w = sm(T.drain, T.drain1, t)
  S._cover = {ex = lerp(0.16, -0.12, w), br = lerp(3.5, 3.0, w), sat = lerp(0.26, -0.12, w), con = lerp(0.12, 0.2, w), envS = lerp(1, 0.15, w), rays = lerp(0.04, 0, w)}
  H.crowd(t, "gasp")
  H.guards(S, t, {face = "shock"})
  local h, p, d = heroWalk(S, t)
  if h then H.heroAura(S, h, t, {eyes = 0}) end
  local u = sm(H.knob(8, 1.0), dur - 0.05, lt)
  local ph = H.PRINCE + V3(0, 4.3, 0)
  local cam0 = O + V3(H.knob(1, 22), H.knob(2, 12), H.knob(3, 30))
  local cam1 = ph + V3(-1.2, 0.9, 4.2)
  local aim0 = O + V3(0, 3.5, 0)
  local aim1 = ph + V3(0, -0.9, 0)
  return look(cam0:Lerp(cam1, u), aim0:Lerp(aim1, u)), lerp(H.knob(7, 70), 52, u), 0.0008
end, {far = 0.05, focus = function(lt, dur) return lerp(36, 4.5, sm(1.0, dur, lt)) end, focusR = 30})

-- ===================== 925 cracked in two (low, side-on; snap push on "cracked", then dead still) =====================
mk(925, "au_hush", function(lt, dur, S, t)
  H.park(S, {"BakerSon", "SmithDaughter"})
  H.world(S, t)
  H.crowd(t, "hush")
  local bk = act(S, "BakerSon"); local sd = act(S, "SmithDaughter")
  local jump = sm(0.05, 0.35, lt)
  if bk then H.place(bk, O + V3(-3.6 - 0.8 * jump, 2.7, 4.8 + 0.6 * jump), O + V3(0, 0, 2)); pose(bk, mix(P.stand, P.gasp, jump, nil)); H.fc(bk, {JawDrop = 0.8 * jump, LeftUpperLidRaiser = jump, RightUpperLidRaiser = jump, LeftBrowRaiser = jump, RightBrowRaiser = jump}) end
  if sd then H.place(sd, O + V3(3.4 + 0.8 * jump, 2.7, 3.6 + 0.6 * jump), O + V3(0, 0, 1)); pose(sd, mix(P.stand, P.handsMouth, jump, nil)); H.fc(sd, {JawDrop = 0.7 * jump, LeftUpperLidRaiser = jump, RightUpperLidRaiser = jump, LeftBrowRaiser = jump, RightBrowRaiser = jump}) end
  local snap = sm(0.0, 0.18, lt)
  local cam = (O + V3(4, 3.3, 14)):Lerp(O + V3(H.knob(1, 2.4), H.knob(2, 3.3), H.knob(3, 10.6)), snap)
  return look(cam, O + V3(0, H.knob(5, 8.4), 0.8)), H.knob(7, 82), 0.002
end, {far = 0.2, focus = 11, focusR = 10, init = function(S)
  local f = X.sub("Props")
  local p = X.invis(f, "Dust", CF(O + V3(0, 3.0, 0)), V3(7, 0.5, 4))
  X.emitter(p, "D", {tex = X.spr("smoke"), rate = 30, col = C(214, 206, 192), le = 0, li = 1, size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 2.4)}), l0 = 1.2, l1 = 2, v0 = 2, v1 = 4,
    spread = 70, a0 = 0.5, a1 = 0.8, shape = Enum.ParticleEmitterShape.Box, acc = V3(0, -0.5, 0), drag = 1})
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
