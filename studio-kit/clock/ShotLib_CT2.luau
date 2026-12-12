-- ReplicatedStorage.ShotLib_CT2 (Claude, 12-12): "I FROZE THE WHOLE TOWN" shots 822-835: the TICK, the freeze ring, the frozen town, the bucket, the gold.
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
local TICK = H.TICK

-- the dragon at its fire pose, alive until the ring reaches it (then frozen)
local function dragonLive(t)
  local root, clock = H.dragonPose()
  local E = H.dragon(); if not E then return end
  local tfD = H.tf(root.Position)
  if t >= tfD then H.dragonFrozen(0) else H.WS.dKey = nil; E:freezeAt({root = root, clock = clock + (t - tfD), air = 1, wings = 1, awake = 0, squint = 0, glow = 1.1, action = "roar", actionT = 0.8}) end
  local rb = H.ribbon(); if rb then H.hide(rb.model, false); X.ribbonState(rb, (t >= tfD) and 1 or 0, t) end
  return E, tfD
end
L.dragonLive = dragonLive

-- ===================== 822 Then the giant clock went TICK (crash zoom on the face; the minute hand jumps; a ring of light bursts out) =====================
mk(822, "ct_noon", function(lt, dur, S, t)
  H.freezeAll(false)
  H.hands(t >= TICK and 6 or 0)
  H.crowd(t, "busy")
  H.fountain(0, t)
  H.flockAt(t, nil)
  dragonLive(t)
  local cc = H.clockCentre()
  local r = H.ring("Burst")
  local r2 = H.ring("Burst2")
  local u = clamp((t - TICK) / 0.8, 0, 1)
  if t >= TICK then
    -- the burst: a white-blue ring leaves the rim of the face and rushes outward (seen face-on), a second one just behind it
    local cf = CF(cc + V3(0, 0, 0.6)) * ANG(rad(90), 0, 0)
    X.ringSet(r, cf, lerp(13.5, 95, u ^ 0.9), 1 - 0.5 * u, lerp(0.6, 1.8, u), 0.12 * (1 - sm(TICK, TICK + 0.25, t)))
    local u2 = clamp((t - TICK - 0.14) / 0.8, 0, 1)
    X.ringSet(r2, cf, lerp(13.5, 70, u2 ^ 0.9), (u2 > 0) and (0.7 - 0.5 * u2) or 0, 0.45)
    S.flashLevel = 0.18 * (1 - sm(TICK, TICK + 0.18, t))
  else X.ringSet(r, CF(0, -500, 0), 1, 0); X.ringSet(r2, CF(0, -500, 0), 1, 0); S.flashLevel = nil end
  -- low in the square looking up the tower; on the TICK a crash dolly flies up the line of sight to the face (no long lens),
  -- then the lens widens as the ring blasts out past the frame
  local z = sm(TICK - 0.12, TICK + 0.02, t)
  local cam0 = O + V3(4.5, 6.5, -22)
  local cam = cam0:Lerp(cc, H.knob(1, 0.42) * z)
  local V = lerp(lerp(40, 36, sm(-0.15, TICK - K.LS[22] - 0.15, lt)), H.knob(2, 34), z)
  return look(cam, cc), V + H.knob(3, 10) * sm(TICK + 0.05, TICK + 0.7, t), 0.002 + 0.03 * (z - sm(TICK + 0.02, TICK + 0.4, t))
end, {far = 0.05, focus = 60, focusR = 200, over = {dof = false}})

-- ===================== 823 And the whole town stopped (bird's-eye: the ring sweeps out under the camera; everything it touches freezes) =====================
mk(823, "ct_noon", function(lt, dur, S, t)
  H.hands(6)
  H.freezeAll(t >= H.tf(O))
  H.crowd(t, "frozen")
  H.fountain(t >= H.tf(O) and 1 or 0, t)
  H.flockAt(t, H.tf(O + H.FLOCK.centre))
  dragonLive(t)
  local pr = act(S, "Prince"); if pr then H.princeFrozen(S, pr) end
  local kg = act(S, "King"); if kg then H.kingFrozen(S, kg) end
  local tw = K.O.tower
  local r = H.ring("Ground"); local r2 = H.ring("Ground2")
  local rad0 = 16 + math.max(0, t - H.FREEZE0) * H.RINGV
  X.ringSet(r, CF(V3(tw.X, 1.2, tw.Z)), rad0, 1, math.max(1.8, rad0 * 0.016), 0.09)
  X.ringSet(r2, CF(V3(tw.X, 0.8, tw.Z)), math.max(4, rad0 - 14), 0.5, math.max(1.0, rad0 * 0.01))
  -- inside the ring the ground takes a thin cold frost tint (no glow: a matte sheet just above the cobbles)
  r.sheet.Material = Enum.Material.SmoothPlastic; r.sheet.Color = C(190, 222, 255)
  r.sheet.CFrame = CF(V3(tw.X, 0.34, tw.Z)) * ANG(0, 0, rad(90))
  -- the grade cools as the ring passes under the camera
  local g = sm(H.tf(O) - 0.05, H.tf(O) + 0.25, t)
  S._cover = {sat = lerp(0.3, 0.2, g), amb = C(150, 140, 130):Lerp(C(146, 152, 168), g), out = C(186, 180, 174):Lerp(C(180, 186, 200), g), tint = C(255, 249, 240):Lerp(C(246, 250, 255), g)}
  local u = sm(-0.15, dur + 0.15, lt)
  return CFrame.lookAt(O + V3(8, lerp(185, 172, u), 34), O + V3(0, 0, -14), V3(0, 0, -1)), 76, 0.0015
end, {far = 0.02, focus = 170, focusR = 200, over = {dof = false}})

-- ===================== 824 Birds hung in the air (the camera glides through the frozen flock; only the camera moves) =====================
mk(824, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local u = sm(-0.15, dur + 0.15, lt)
  local c = O + H.FLOCK.centre
  local cam = (c + V3(-14, 13, 26)):Lerp(c + V3(6, 19, -2), u)
  return look(cam, cam + V3(0.45, -0.05, -1)), 64, 0.0008
end, {init = function(S) H.motes(O + H.FLOCK.centre + V3(0, 16, 0), V3(40, 20, 40)) end, far = 0.25, focus = 8, focusR = 6})

-- ===================== 825 The fountain froze like glass (an orbit that ends on a stop; drops hang) =====================
mk(825, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  H.hideNear(O, 15)
  local u = 1 - (1 - sm(-0.15, dur + 0.15, lt)) ^ 2.4    -- fast, then easing to a full stop
  local a = rad(lerp(205, 262, u))
  local cam = O + V3(cos(a) * 20, lerp(7, 9.5, u), sin(a) * 20)
  return look(cam, O + V3(0, 11.5, 0)), 56, 0.0008
end, {init = function(S) H.motes(O + V3(0, 10, 0), V3(40, 20, 40)) end, far = 0.2, focus = 20, focusR = 8})

-- ===================== 826 The king's dragon stopped in the sky (from its shut eye, pull out to the whole dragon, low angle) =====================
mk(826, "ct_freeze", function(lt, dur, S, t)
  local E = H.frozenSquare(t)
  if not E then return look(O + V3(0, 10, 60), O + V3(0, 40, -40)), 60 end
  local eye, ep = H.eye(E, 1)
  local out = ep and (ep.CFrame.Position - H.rider(E).Position) or V3(0, 0, 1)
  out = V3(out.X, 0, out.Z).Unit
  local u = sm(-0.15, dur + 0.15, lt) ^ 0.75
  local far = O + V3(H.knob(1, 52), H.knob(2, 6), H.knob(3, 46))
  local near = eye + out * 7 + V3(0, -1.0, 0)
  local cam = near:Lerp(far, u)
  local aim = eye:Lerp(H.rider(E).Position + V3(0, -6, 0), u)
  return look(cam, aim), lerp(34, 74, u), 0.001
end, {far = 0.05, focus = 60, focusR = 200, over = {dof = false}})

-- ===================== 827 SHARE MOMENT: the fire hung over the square like an orange ribbon (extreme wide, slow crane up; the kid tiny below) =====================
mk(827, "ct_freeze", function(lt, dur, S, t)
  local E, rb = H.frozenSquare(t)
  local kd = act(S, "Kid")
  local foot = O + H.FOOT
  if kd then
    local p = O + V3(-15, 0, 11)                 -- in the open cobbles beside the frozen fountain, looking up at the ribbon
    H.place(kd, p, foot + V3(0, 0, -8))
    pose(kd, mix(P.lookup, P.lookup, 0, lt + 5, 2)); face(kd, "shocked")
    H.kidProps(S, kd, {broom = "left"})
  end
  local pr = act(S, "Prince"); if pr then H.princeFrozen(S, pr) end
  local u = sm(-0.15, dur + 0.15, lt)
  -- from above the west roofs, side-on to the ribbon so its whole S-curve reads; a slow crane up over the ridge
  local cam = O + V3(H.knob(1, -135), lerp(H.knob(2, 30), H.knob(3, 52), u), H.knob(4, -2))
  local aim = rb and X.ribbonPoint(rb, 0.45) or O + V3(-40, 30, -50)
  return look(cam, aim + V3(0, lerp(-6, 4, u), 0)), H.knob(5, 66), 0.0008
end, {init = function(S) H.motes(O + V3(30, 14, -10), V3(80, 30, 80)) end, far = 0.03, focus = 120, focusR = 200, over = {dof = false}})

-- ===================== 828 I was the only one who could move (tracking beside him at kid height through the frozen crowd; a hanging apple) =====================
local WALK0, WALK1 = O + V3(-46, 0, 8), O + V3(-26, 0, 24)
mk(828, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local kd = act(S, "Kid")
  local u = sm(-0.4, dur + 0.4, lt)
  local p = WALK0:Lerp(WALK1, u)
  local dir = (WALK1 - WALK0).Unit
  local side = dir:Cross(V3(0, 1, 0))
  -- he steps round the hanging apple
  local ap = S._cApple
  local dodge = 0
  if ap then dodge = 1.2 * math.exp(-((u - 0.5) / 0.15) ^ 2) end
  p = p + side * dodge
  if kd then
    H.place(kd, p, p + dir * 10)
    local w = sin(lt * 7.5)
    pose(kd, {rh = {0.5 * w, 0, 0.05}, lh = {-0.5 * w, 0, -0.05}, rk = {-0.3 - 0.3 * math.max(0, -w), 0, 0}, lk = {-0.3 - 0.3 * math.max(0, w), 0, 0}, ls = {0.4 * w, 0, -0.08}, rs = {-0.4 * w, 0, 0.08}, neck = {0.1, 0.35 * sin(lt * 1.4), 0}})
    face(kd, "shocked")
    H.kidProps(S, kd, {broom = "left"})
  end
  local cam = p - side * 6.5 + V3(0, 3.2, 0) + dir * 0.6
  return look(cam, p + V3(0, 3.0, 0) + dir * 2.2), 58, 0.0025
end, {init = function(S)
  local f = H.props()
  S._cApple = K.ball(f, "HangingApple", 0.7, WALK0:Lerp(WALK1, 0.52) + V3(0, 2.6, 0), C(214, 40, 40), Enum.Material.SmoothPlastic)
  local stem = K.part(f, "AppleStem", V3(0.08, 0.3, 0.08), CF(S._cApple.Position + V3(0, 0.42, 0)), C(90, 60, 30), Enum.Material.Wood)
  local leaf = K.ell(f, "AppleLeaf", V3(0.3, 0.05, 0.18), CF(S._cApple.Position + V3(0.15, 0.48, 0)), C(80, 150, 60), Enum.Material.SmoothPlastic)
  H.motes(WALK0:Lerp(WALK1, 0.5) + V3(0, 5, 0), V3(40, 12, 40))
end, far = 0.3, focus = 6.5, focusR = 4})

-- ===================== 829 The prince was frozen by the door (an orbit round him that ends on a stop) =====================
local PF = H.PFROZEN
mk(829, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local pr = act(S, "Prince"); if pr then H.princeFrozen(S, pr) end
  H.hideNear(PF, 7)
  local u = 1 - (1 - sm(-0.15, dur + 0.15, lt)) ^ 2.2
  local a = rad(lerp(10, -78, u))       -- from his east side round to his front (between him and the door)
  local c = PF + V3(-0.4, 4.4, 0)
  local cam = c + V3(cos(a) * 8.5, lerp(1.2, 0.6, u), sin(a) * 8.5)
  return look(cam, c + V3(0, 0.6, 0)), 54, 0.0008
end, {init = function(S) H.motes(PF + V3(0, 5, 0), V3(30, 12, 30)) end, far = 0.25, focus = 8.5, focusR = 4})

-- ===================== 830 with my bucket raised high (low angle up at the bucket, the frozen sheet of water and his smug face) =====================
mk(830, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local pr = act(S, "Prince"); if pr then H.princeFrozen(S, pr) end
  local u = sm(-0.15, dur + 0.15, lt)
  local hp = (pr and pr:FindFirstChild("Head")) and pr.Head.Position or PF + V3(0, 4.4, 0)
  return look(hp + V3(lerp(1.8, 1.4, u), -3.4, -4.6), hp + V3(0, 1.6, -0.6)), 60, 0.0008
end, {far = 0.2, focus = 5, focusR = 4})

-- ===================== 831 I tipped the bucket over the prince's head instead (side wide, one still tableau) =====================
local TURN0, TURN1 = 62.55, 63.75
mk(831, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local pr = act(S, "Prince")
  local kd = act(S, "Kid")
  local u = sm(TURN0, TURN1, t)
  if pr then
    -- between the two frozen states the kid carries the bucket round (the sheet stays stuck to its mouth)
    H.princeFrozen(S, pr, false)
    local b = act(S, "PrinceBucket")
    if b and u > 0 then
      local A = b:GetPivot()
      H.princeFrozen(S, pr, true)
      local B = b:GetPivot()
      if u < 1 then
        local cf = A:Lerp(B, u) + V3(0, 1.4 * sin(pi * u), 0)
        b:PivotTo(cf)
        local hd = pr:FindFirstChild("Head")
        local top = hd.Position + V3(0, hd.Size.Y * 0.5 + 0.38, 0)
        local m0 = (cf * CF(0, 1.1, 0)).Position
        H.sheetAlong(S, m0, cf.UpVector, (m0 + V3(0, -3.6, -3.4)):Lerp(top + V3(0, 0.36, 0.1), u))
      end
    end
  end
  if kd then
    local p = PF + V3(3.4, 0, -1.0)
    H.place(kd, p, PF + V3(0, 0, -1.4))
    pose(kd, mix(P.stand, P.tipBucket, sm(TURN0 - 0.4, TURN0, t) * (1 - 0.4 * sm(TURN1, TURN1 + 0.4, t)), lt, 2))
    face(kd, u >= 1 and "grin1" or "determined")
    H.kidProps(S, kd, {broom = "hide"})
  end
  -- from the tower-door side, low: both faces (his smug frozen smile under the turned bucket, the kid's grin), the frozen square behind
  return look(PF + V3(H.knob(1, -5.2), H.knob(2, 5.0), H.knob(3, -8.6)), PF + V3(H.knob(4, 1.6), H.knob(5, 5.3), -1.0)), H.knob(6, 62), 0.0008
end, {far = 0.15, focus = 13, focusR = 6})

-- ===================== 832 The water stopped one inch above his hair (close-up on his smug frozen face) =====================
mk(832, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local pr = act(S, "Prince"); if pr then H.princeFrozen(S, pr, true) end
  local hp = (pr and pr:FindFirstChild("Head")) and pr.Head.Position or PF + V3(0, 4.4, 0)
  local u = sm(-0.15, dur + 0.15, lt)
  return look(hp + V3(-0.6, -0.5, lerp(-5.2, -4.4, u)), hp + V3(0, 0.75, 0)), 40, 0.0006
end, {far = 0.5, focus = 4.6, focusR = 2})

-- ===================== 833 The king was frozen over his soup (high angle: he looks small now) =====================
mk(833, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  -- the giant bowl sits to his right (as in the close-ups 842-843), so his face over the spoon reads
  local bw = act(S, "TableBowl"); if bw then bw:PivotTo(CF(SOUP + V3(0.4, 4.95, -2.4))) end
  local kg = act(S, "King"); if kg then H.kingFrozen(S, kg) end
  local hp = (kg and kg:FindFirstChild("Head")) and kg.Head.Position or SOUP + V3(4.6, 6, 0)
  local u = sm(-0.15, dur + 0.15, lt)
  -- high angle from his front-left: he looks small now, frozen mid-slurp, the soup drops hanging
  return look(hp + V3(-6.0, lerp(5.0, 4.4, u), 2.2), hp + V3(-1.0, -0.9, 0.3)), 44, 0.0008
end, {init = function(S) H.motes(SOUP + V3(0, 6, 0), V3(30, 12, 30)) end, far = 0.2, focus = 12, focusR = 6})

-- ===================== 834 with one hand on the bag of gold (medium, slight push: his face and the bag in one frame) =====================
mk(834, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local bw = act(S, "TableBowl"); if bw then bw:PivotTo(CF(SOUP + V3(0.4, 4.95, -2.4))) end
  local kg = act(S, "King"); if kg then H.kingFrozen(S, kg) end
  local hp = (kg and kg:FindFirstChild("Head")) and kg.Head.Position or SOUP + V3(4.6, 6, 0)
  local bag = act(S, "TableBag")
  local bp = bag and bag:GetPivot().Position or SOUP + V3(1.3, 5, -2.8)
  local mid = hp:Lerp(bp, 0.5)
  local u = sm(-0.15, dur + 0.15, lt)
  -- medium from his left side, low: his frozen face over the spoon and his hand on the bag of gold in one frame
  return look(hp + V3(-2.4, -1.3, lerp(7.0, 6.3, u)), mid + V3(0, 0.4, 0)), 46, 0.0008
end, {far = 0.2, focus = 7, focusR = 4})

-- ===================== 835 I started the clock, so I took my gold (low-angle hero shot: he lifts it, weighs it, grins) =====================
local KIDTABLE = SOUP + V3(0.6, 0, -6.4)
mk(835, "ct_freeze", function(lt, dur, S, t)
  H.frozenSquare(t)
  local kg = act(S, "King"); if kg then H.kingFrozen(S, kg, {bag = false}) end
  local kd = act(S, "Kid")
  local hp = KIDTABLE + V3(0, 4.4, 0)
  if kd then
    H.place(kd, KIDTABLE, KIDTABLE + V3(-6, 0, -5))
    local lift = sm(-0.15, 0.6, lt)
    local weigh = sin(lt * 9) * 0.12 * sm(0.6, 0.9, lt)
    local spec = mix(P.stand, P.weighBag, lift, lt, 2)
    spec.re = {(spec.re and spec.re[1] or 0) + weigh, 0, 0}
    pose(kd, spec); face(kd, lift > 0.6 and "grin2" or "grin1")
    H.kidProps(S, kd, {broom = "left"})
    local bag = act(S, "CarryBag"); if bag then H.hold(kd, "RightHand", bag, CF(0, -1.25, 0)) end
    hp = kd:FindFirstChild("Head") and kd.Head.Position or hp
  end
  local u = sm(-0.15, dur + 0.15, lt)
  return look(KIDTABLE + V3(-3.6, 0.9, lerp(-4.6, -4.0, u)), hp + V3(0.6, -0.2, 0.2)), 64, 0.001
end, {far = 0.2, focus = 5, focusR = 4})

return L
