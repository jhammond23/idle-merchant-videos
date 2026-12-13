-- ReplicatedStorage.ShotLib_CT1 (Claude, 12-12): "I FROZE THE WHOLE TOWN" shots 801-821 (+851 = s810b). Before the freeze, except frame 0.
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
local GR = K.O.inside + V3(0, 0, 90)          -- gear room origin
local KEYSPOT = GR + V3(5.7, 5.36, 0)
local SOUP = K.O.soup
local SEAT = SOUP + V3(4.6, -0.45, 0)          -- the king seated in his high chair (feet pos for CA.place), facing west
local function ease(x) x = clamp(x, 0, 1); return x * x * (3 - 2 * x) end

local liveSquare, frozenSquare, kidProps = H.liveSquare, H.frozenSquare, H.kidProps
-- ===================== 801 FRAME 0 =====================
-- the frozen square at noon: the kid large in front holding the golden key up; behind him the dragon frozen mid-flight, its fire an
-- amber glass ribbon down to the square, pigeons hanging, the fountain frozen like glass, the clock tower behind. Crash zoom in 10 %.
-- OPENING FIX (12-12 night, flop review): the old frame 0 read as a still picture for 1.4 s. Now the CAMERA travels: it starts low and wider
-- and flies in fast under the arch of frozen fire, past pigeons hanging in the air, to the kid holding the golden key up (ending big, low,
-- the key toward the dragon). Only the kid moves (key pumped up, head lifts, breathing, so his hair and apron move); the key glints.
-- The red dragon frozen mid-flight stays in the top of the frame the whole time.
mk(801, "ct_f0", function(lt, dur, S, t)
  frozenSquare(t)
  local kd = act(S, "Kid")
  local KP = O + V3(H.knob(9, 12), 0, H.knob(10, 47.5))
  H.hide(workspace.CT:FindFirstChild("Bunting"), true)
  local x = clamp(lt / dur, 0, 1)
  local u = 1 - (1 - x) ^ H.knob(20, 1.7)                       -- fast from frame 1, still travelling at the cut
  local cam0 = KP + V3(H.knob(1, 4.0), H.knob(2, 1.3), H.knob(3, 11.0))
  local cam1 = KP + V3(H.knob(11, 1.6), H.knob(12, 2.2), H.knob(13, 4.4))
  local cam = cam0:Lerp(cam1, u) + V3(0, H.knob(19, 0.6) * sin(pi * u), 0)
  local head = KP + V3(0, 4.3, 0)
  if kd then
    H.place(kd, KP, KP + V3(H.knob(14, 1.2), 0, 10))
    local pump = sm(0.0, 0.7, lt)
    local spec = mix(P.keyUp, P.keyUp, 0, lt * 1.6 + 3, 2)
    spec.rs = {2.95 + 0.25 * pump, 0, 0.18 - 0.1 * pump}; spec.re = {0.15 - 0.1 * pump, 0, 0}
    spec.neck = {(spec.neck and spec.neck[1] or 0.18) + 0.12 * pump + 0.03 * sin(lt * 5), 0.1 * sin(lt * 2.2), 0.04 * sin(lt * 3)}
    spec.waist = {0.05 * sin(lt * 3.4), 0.12 * sin(lt * 1.8 + 0.5), 0.03 * sin(lt * 2.7)}
    spec.ls = {0.25 + 0.15 * sin(lt * 3), 0, -0.35 - 0.1 * pump}
    pose(kd, spec); face(kd, "grin1")
    kidProps(S, kd, {key = "up", broom = "hide"})
    head = (kd:FindFirstChild("Head") and kd.Head.Position) or head
  end
  -- the key glints: a 4-point star of light on the key's crown, turned to the lens, twinkling
  local key = act(S, "Key1"); local gl = S._cGlint
  if key and gl then
    local cb = key:FindFirstChild("CrownBand", true)
    local kp = cb and cb.Position or (head + V3(0, 3, 0))
    local tw = 0.5 + 0.5 * sin(lt * 9)
    local sz = H.knob(21, 2.2) * (0.6 + 0.6 * tw)
    local fr = CFrame.lookAt(kp, cam) * CF(0, 0, -0.35)
    gl[1].Size = V3(0.07, sz, 0.02); gl[1].CFrame = fr * ANG(0, 0, rad(20 + 40 * lt))
    gl[2].Size = V3(0.07, sz * 0.75, 0.02); gl[2].CFrame = fr * ANG(0, 0, rad(110 + 40 * lt))
    gl[3].Size = V3(0.3, 0.3, 0.3) * (0.7 + 0.5 * tw); gl[3].CFrame = fr
  end
  -- pigeons hanging in the air round and behind the kid (frozen mid-flap); the lens flies in among them
  local pg = S._cPig
  if pg then
    for _, b in ipairs(pg) do
      local p = KP + b.off
      X.birdPose(b.q, CFrame.lookAt(p, p + b.dir) * ANG(rad(8), 0, rad(b.roll)), b.flap, 0)
      local fade = clamp((H.knob(22, 6) - (p - cam).Magnitude) / 2, 0, 1)
      if b._h ~= fade then b._h = fade; for _, pt in pairs(b.q.p) do pt.LocalTransparencyModifier = fade end end
    end
  end
  H.birdClear(cam, 1.2)
  local pr = act(S, "Prince"); if pr then H.princeFrozen(S, pr) end
  local kg = act(S, "King"); if kg then H.kingFrozen(S, kg) end
  H.hideNear(KP, 8)
  -- aim: low, tilted up so the dragon stays in the top of the frame while the kid grows in the lower half
  local aim0 = KP + V3(H.knob(4, -6), H.knob(5, 14), H.knob(6, -22))
  local aim1 = head + V3(H.knob(15, -3.2), H.knob(16, 6.5), H.knob(17, -10))
  local V = lerp(H.knob(7, 74), H.knob(8, 66), u)
  return look(cam, aim0:Lerp(aim1, u)), V, 0.0016
end, {init = function(S)
    H.motes(O + V3(0, 14, 10), V3(70, 30, 70))
    local f = X.sub("Props")
    local gl = {}
    for i = 1, 3 do
      local p = Instance.new("Part"); p.Name = "KeyGlint"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
      p.Material = Enum.Material.Neon; p.Color = (i == 3) and C(255, 236, 170) or C(255, 248, 220); p.Size = V3(0.1, 0.1, 0.1); p.CFrame = CF(0, -500, 0)
      if i == 3 then p.Shape = Enum.PartType.Ball; p.Transparency = 0.25 end
      p.Parent = f; gl[i] = p
    end
    S._cGlint = gl
    local rng = Random.new(808); local pg = {}
    for i = 1, 5 do
      local q = X.bird(f, rng:NextNumber(0.85, 1.0))
      local side = (i % 2 == 0) and 1 or -1
      local an = (side > 0) and rad(rng:NextNumber(-48, -14)) or rad(rng:NextNumber(-166, -132)); local rr = rng:NextNumber(3.2, 5.6)
      pg[i] = {q = q, off = V3(cos(an) * rr, rng:NextNumber(2.4, 5.4), sin(an) * rr * 0.8 + 0.6),
        dir = V3(rng:NextNumber(-1, 1), rng:NextNumber(0.1, 0.5), rng:NextNumber(-1, 1)).Unit, flap = rng:NextNumber(-0.5, 0.9), roll = rng:NextNumber(-20, 20)}
    end
    S._cPig = pg
  end, far = 0.12, focus = function(lt) return lerp(15, 5, 1 - (1 - clamp(lt / 1.41, 0, 1)) ^ 1.7) end, focusR = 200, settle = 3,
  -- frame 0 (the thumbnail) has its own placement of the frozen dragon: diving at the camera from the upper left, close;
  -- its ribbon pouring from the jaws down behind the kid to the cobbles on the right (an arch over the lens read as a blur band: rejected)
  dragon = {pos = V3(-25, 42, -60), yaw = 83.4, pitch = -14, roll = -24, clock = 2.37}, foot = {V3(24, 0, 30), 0.1, 0.34}})

-- ===================== 802 the giant clock face, stuck at XII =====================
-- S802 RETAKE (12-13): the 12-12 take settled on the nest and read as a still for ~2 s. Now ONE continuous fast camera move, never settling:
-- a whip up the stuck minute hand from the hub (a glint races up the gold ahead of the lens), across past the cobweb on XI (it sways),
-- round the front of the nest (the pigeon wakes as the lens arrives and flaps off at it; feathers and a puff of dust fall from the nest),
-- up past the tip of the hand, then a whip tilt down past the tip: the live square and the tiny kid far below for the last ~0.4 s.
local function herm(keys, t)       -- {{t, v}, ...}: cubic Hermite with Catmull-Rom tangents (time-scaled), linear past the ends; v = number or Vector3
  local n = #keys
  if t <= keys[1][1] then local a, b = keys[1], keys[2]; return a[2] + (b[2] - a[2]) * ((t - a[1]) / (b[1] - a[1])) end
  if t >= keys[n][1] then local a, b = keys[n - 1], keys[n]; return b[2] + (b[2] - a[2]) * ((t - b[1]) / (b[1] - a[1])) end
  local i = 1
  while keys[i + 1][1] < t do i += 1 end
  local function tg(j) local a, b = keys[math.max(1, j - 1)], keys[math.min(n, j + 1)]; return (b[2] - a[2]) / (b[1] - a[1]) end
  local t0, t1 = keys[i][1], keys[i + 1][1]; local h = t1 - t0; local u = (t - t0) / h; local u2, u3 = u * u, u * u * u
  return keys[i][2] * (2 * u3 - 3 * u2 + 1) + tg(i) * (h * (u3 - 2 * u2 + u)) + keys[i + 1][2] * (3 * u2 - 2 * u3) + tg(i + 1) * (h * (u3 - u2))
end
local KID802 = O + V3(0.8, 0, -27.2)          -- the kid far below, by the XII stone of the paved clock dial in the square, looking up at the clock
-- camera keys, relative to the hub (the dial faces +Z): {lt, cam, aim (Vector3 rel hub) or {yaw, pitch} (deg), V, roll}
local K802 = {
  {-0.20, V3(1.95, -2.7, 2.45), V3(0.0, 2.2, 0.1), 64, 10},
  {0.00, V3(1.85, -1.5, 2.35), V3(-0.05, 3.6, 0.1), 63, 8},
  {0.40, V3(1.3, 3.0, 3.2), V3(-2.0, 7.4, 0.2), 61, 3},
  {0.80, V3(-2.0, 6.4, 3.9), V3(-3.3, 9.3, 0.4), 60, -6},
  {1.10, V3(-4.4, 9.2, 5.4), V3(0.4, 10.1, 2.0), 58, -9},
  {1.45, V3(-1.6, 10.2, 7.4), V3(0.3, 10.0, 1.8), 57, -2},
  {1.85, V3(2.4, 11.4, 5.6), V3(0.0, 11.3, 0.2), 57, 6},
  {2.12, V3(3.2, 12.0, 3.2), V3(-0.3, 11.3, 0.1), 58, 4},
  {2.30, V3(3.4, 12.6, 3.6), {-50, -55}, 58, 1},
  {2.42, V3(3.5, 12.95, 3.95), {kid = -12}, 56, -1},
  {2.58, V3(3.6, 13.3, 4.4), {kid = -6}, 47, -3},
  {2.75, V3(3.7, 13.55, 4.8), {kid = -3}, 43, -4},
}
local K802c
local function cam802(cc, lt)
  if not K802c or K802c.cc ~= cc then
    local kidRel = KID802 + V3(H.knob(1, 0), 0, H.knob(2, 0)) - cc
    local P, Y, Pi, Vv, R = {}, {}, {}, {}, {}
    local lastYaw
    for i, k in ipairs(K802) do
      local yaw, pitch
      if typeof(k[3]) == "Vector3" or k[3].kid then
        local a = (typeof(k[3]) == "Vector3") and k[3] or (kidRel + V3(0, 0, k[3].kid))
        local d = a - k[2]
        yaw = math.deg(math.atan2(d.X, d.Z)); pitch = math.deg(math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z)))
      else yaw, pitch = k[3][1], k[3][2] end
      if lastYaw then while yaw - lastYaw > 180 do yaw -= 360 end; while yaw - lastYaw < -180 do yaw += 360 end end
      lastYaw = yaw
      P[i] = {k[1], k[2]}; Y[i] = {k[1], yaw}; Pi[i] = {k[1], pitch}; Vv[i] = {k[1], k[4]}; R[i] = {k[1], k[5]}
    end
    K802c = {cc = cc, P = P, Y = Y, Pi = Pi, V = Vv, R = R}
  end
  local c = K802c
  local pos = cc + herm(c.P, lt)
  local yaw, pitch = rad(herm(c.Y, lt)), rad(herm(c.Pi, lt))
  local dir = V3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
  return CFrame.lookAt(pos, pos + dir) * ANG(0, 0, rad(herm(c.R, lt))), herm(c.V, lt)
end
local function seen(q, on)                                     -- show / hide every part of a little rig (only when it changes)
  if q._on == on then return end
  q._on = on
  for _, pt in pairs(q.p or q) do if typeof(pt) == "Instance" then pt.LocalTransparencyModifier = on and 0 or 1 end end
end
mk(802, "ct_noon", function(lt, dur, S, t)
  liveSquare(t, {droot = CFrame.lookAt(K.O.tower + V3(-160 + 120 * lt, 190, -90), K.O.tower + V3(100, 190, -40)) * ANG(0, 0, rad(-10))})
  local cc = H.clockCentre()                      -- the hub, just in front of the dial (the dial faces +Z, south)
  K802c = nil
  local camCF, V = cam802(cc, lt)
  local cam = camCF.Position
  -- the kid far below in the square, looking up at the clock (tiny: the scale)
  local kd = act(S, "Kid")
  if kd then
    local KP = KID802
    H.place(kd, KP, KP + V3(0.6, 0, -10))
    local spec = mix(P.lookup, P.lookup, 0, lt * 1.3, 4)
    spec.neck = {0.6, 0.05 * sin(lt * 2), 0}
    pose(kd, spec); face(kd, "determined")
    kidProps(S, kd, {broom = "left"})
    H.hideNear(KP, 7)
  end
  -- the glint: a bright streak racing up the gold minute hand from the hub to the tip, then a star twinkling on the tip
  local gl = S._cGl
  if gl then
    local u = clamp((lt + 0.12) / 1.12, 0, 1)
    local gy = lerp(0.9, 11.3, 1 - (1 - u) ^ 1.4)
    local on = (u > 0 and u < 1) and 1 or 0
    local gp = cc + V3(0, gy, 0.215)
    gl[1].Size = V3(0.42, 1.9, 0.03); gl[1].CFrame = CF(gp); gl[1].Transparency = on > 0 and 0.08 or 1
    local tw = 0.5 + 0.5 * sin(lt * 23)
    local tip = sm(1.75, 1.95, lt) * (1 - sm(2.25, 2.45, lt))
    local sp = (tip > 0.01) and (cc + V3(0, 11.45, 0.3)) or gp
    local amp = (tip > 0.01) and tip * (0.75 + 0.5 * tw) or on * (0.8 + 0.4 * tw)
    local fr = CFrame.lookAt(sp, cam) * CF(0, 0, -0.1)
    local sz = ((tip > 0.01) and H.knob(8, 1.3) or H.knob(3, 2.0)) * amp + 0.001
    gl[2].Size = V3(0.08, sz, 0.02); gl[2].CFrame = fr * ANG(0, 0, rad(25 + 90 * lt))
    gl[3].Size = V3(0.08, sz * 0.7, 0.02); gl[3].CFrame = fr * ANG(0, 0, rad(115 + 90 * lt))
    gl[4].Size = V3(0.34, 0.34, 0.34) * (amp + 0.001); gl[4].CFrame = fr
    for i = 2, 4 do gl[i].Transparency = (amp > 0.02) and ((i == 4) and 0.2 or 0.05) or 1 end
  end
  -- the cobweb over XI sways in the breeze (harder as the lens sweeps past)
  local web = S._cWeb
  if web then
    local gust = 0.7 + 1.0 * sm(0.45, 0.85, lt) * (1 - sm(1.3, 1.9, lt))
    local function disp(v)
      local w = (1 - 0.8 * clamp(v.Magnitude / 3.2, 0, 1)) * gust
      return V3(0.32 * sin(9.1 * lt + v.Y * 0.7), 0.2 * sin(7.3 * lt + v.X * 0.8 + 1.1), 0.45 * sin(10.4 * lt + 0.6 * v.Magnitude)) * w
    end
    for _, s in ipairs(web.segs) do
      local a = web.c + s.a + disp(s.a); local b = web.c + s.b + disp(s.b)
      s.p.Size = V3(0.03, 0.03, (b - a).Magnitude); s.p.CFrame = CFrame.lookAt((a + b) / 2, b)
    end
  end
  -- the pigeon asleep on the nest's rim: wakes as the lens arrives, flaps off straight at the lens
  local pg = S._cPig
  if pg then
    local s = pg.s
    local P0 = cc + V3(0.95, 10.2, 2.35)
    local T0 = H.knob(4, 1.22)
    if lt < T0 then
      seen(pg, true)
      local wake = sm(T0 - 0.2, T0 - 0.05, lt)
      local cf = CFrame.lookAt(P0, P0 + V3(-0.5, 0, 1)) * CF(0, -0.05 * wake, 0) * ANG(rad(-8 * wake), 0, 0)
      X.birdPose(pg, cf, rad(35) * wake, wake > 0.5 and 0 or 1)
      -- asleep: head sunk on its chest, beak tucked down; waking: the head pops up and turns to the lens
      local hp = cf * V3(0, lerp(0.36, 0.62, wake) * s, lerp(-0.8, -0.98, wake) * s)
      local l0 = (cf * ANG(rad(-45), 0, 0)).LookVector
      local ld = l0 * (1 - wake) + (cam - hp).Unit * wake; ld = (ld.Magnitude > 0.05) and ld.Unit or l0
      pg.p.Head.CFrame = CFrame.lookAt(hp, hp + ld)
      local bp = hp + ld * (0.3 * s) - V3(0, 0.04 * s, 0)
      pg.p.Beak.CFrame = CFrame.lookAt(bp, bp + ld)
    else
      local T1 = T0 + H.knob(5, 0.3)
      local ccf = cam802(cc, T1)
      local tgt = ccf * CF(H.knob(6, 0.3), H.knob(7, -0.12), -0.45).Position
      local C1 = P0 + V3(0.1, 0.5, 1.2)
      local u = (lt - T0) / (T1 - T0)
      local p, vel
      if u <= 1 then
        local v = 1 - u
        p = P0 * v * v + C1 * 2 * v * u + tgt * u * u
        vel = (C1 - P0) * 2 * v + (tgt - C1) * 2 * u
      else
        vel = (tgt - C1) * 2; p = tgt + vel * ((lt - T1) / (T1 - T0)) * 0.5
      end
      local flap = sin((lt - T0) * 44) * 1.05 + 0.2
      local cf = CFrame.lookAt(p, p + vel.Unit) * ANG(rad(12), 0, 0)
      X.birdPose(pg, cf, flap, 0)
      local ahead = (p - cam):Dot(camCF.LookVector)
      seen(pg, ahead > 0.25 and lt < T1 + 0.4)
    end
  end
  -- a puff of dust and a few feathers fall from the nest as the pigeon bursts off
  local rel = H.knob(4, 1.22) + 0.03
  local du = S._cDu
  if du then
    for _, d in ipairs(du) do
      local tt = lt - rel - d.dl
      if tt < 0 or tt > 1.1 then d.p.Transparency = 1; d.p.CFrame = CF(0, -500, 0)
      else
        local e = 1 - math.exp(-tt * 3.2)
        d.p.Size = V3(1, 1, 1) * lerp(0.15, d.r, e)
        d.p.CFrame = CF(cc + d.o + d.d * (1.8 * e) + V3(0, -0.7 * tt * tt, 0))
        d.p.Transparency = lerp(0.62, 1, clamp(tt / 0.9, 0, 1) ^ 0.6)
      end
    end
  end
  local fe = S._cFe
  if fe then
    for _, f in ipairs(fe) do
      local tt = lt - rel - f.dl
      if tt < 0 then f.p.CFrame = CF(0, -500, 0)
      else
        local y = 0.9 * tt - 2.4 * (tt - (1 - math.exp(-2.2 * tt)) / 2.2)
        local p = cc + f.o + V3(0.5 * sin(4.2 * tt + f.ph) + f.vx * tt, y, f.vz * tt + 0.25 * sin(3.6 * tt + f.ph * 2))
        f.p.CFrame = CF(p) * ANG(f.ph + tt * 2.1, sin(tt * 5 + f.ph) * 0.9, 0.6 * sin(tt * 4.4 + f.ph))
      end
    end
  end
  return camCF, V, 0.0012
end, {far = 0.0, focus = 8, focusR = 50, over = {dof = false}, init = function(S)
  local f = X.sub("Props")
  local cc = H.clockCentre()
  S._cPig = X.bird(f, 1.05)
  local function bare(name, size, col, mat, shape)
    local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
    p.Material = mat or Enum.Material.SmoothPlastic; p.Color = col; p.Size = size; p.CFrame = CF(0, -500, 0)
    if shape then p.Shape = shape end
    p.Parent = f; return p
  end
  -- the glint (a streak on the hand + a 4-point star)
  S._cGl = {bare("HandGlint", V3(0.4, 1.8, 0.03), C(255, 246, 214), Enum.Material.Neon), bare("HandStar", V3(0.08, 1, 0.02), C(255, 250, 226), Enum.Material.Neon),
    bare("HandStar", V3(0.08, 1, 0.02), C(255, 250, 226), Enum.Material.Neon), bare("HandCore", V3(0.3, 0.3, 0.3), C(255, 236, 170), Enum.Material.Neon, Enum.PartType.Ball)}
  -- a cobweb strung across XI toward XII (thin pale strands just off the dial); every strand is re-laid each frame so it can sway
  local wc = cc + V3(-2.7, 9.7, 0.42)
  local web = {c = wc, segs = {}}
  local function strand(a, b)
    local p = bare("Cobweb", V3(0.03, 0.03, 1), C(240, 242, 248)); p.Transparency = 0.3
    web.segs[#web.segs + 1] = {p = p, a = a, b = b}
  end
  local spokes = {}
  for k = 0, 8 do
    local an = rad(95 + k * 21); local L = 2.7 + 0.5 * sin(k * 2.3)
    spokes[k] = V3(cos(an), sin(an), 0); strand(V3(0, 0, 0), spokes[k] * L)
  end
  for _, r in ipairs({0.7, 1.3, 1.9, 2.45}) do
    for k = 0, 7 do strand(spokes[k] * r * (1 + 0.06 * sin(k + r)), spokes[k + 1] * r * (1 + 0.06 * sin(k + 1 + r)) + V3(0, -0.06 * r, 0)) end
  end
  S._cWeb = web
  -- the dust puff (soft balls) and the feathers, parked until the pigeon bursts off
  local rng = Random.new(802)
  local du = {}
  for i = 1, 24 do
    local d = V3(rng:NextNumber(-1, 1), rng:NextNumber(-0.2, 0.9), rng:NextNumber(0.1, 1)).Unit
    local p = bare("NestDust", V3(0.3, 0.3, 0.3), C(rng:NextInteger(214, 232), rng:NextInteger(200, 214), rng:NextInteger(172, 188)), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
    du[i] = {p = p, d = d, o = V3(rng:NextNumber(-1.4, 1.6), 9.8 + rng:NextNumber(-0.2, 0.4), 1.6 + rng:NextNumber(0, 1.2)), r = rng:NextNumber(0.35, 0.8), dl = rng:NextNumber(0, 0.1)}
  end
  S._cDu = du
  local fe = {}
  for i = 1, 6 do
    local p = Instance.new("Part"); p.Name = "Feather"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic; p.Color = (i % 3 == 0) and C(150, 150, 168) or C(238, 238, 244); p.Size = V3(0.03, 0.2, 0.62) * rng:NextNumber(0.85, 1.15)
    local sm_ = Instance.new("SpecialMesh"); sm_.MeshType = Enum.MeshType.Sphere; sm_.Parent = p
    p.CFrame = CF(0, -500, 0); p.Parent = f
    fe[i] = {p = p, o = V3(rng:NextNumber(-0.6, 1.6), 9.9 + rng:NextNumber(-0.3, 0.5), 2.0 + rng:NextNumber(0, 0.8)), ph = rng:NextNumber(0, 6.28),
      vx = rng:NextNumber(-0.6, 0.8), vz = rng:NextNumber(0.4, 1.0), dl = rng:NextNumber(0, 0.15)}
  end
  S._cFe = fe
end})

-- ===================== 803 I started it: the kid at the top of the tower beside the pendulum as it swings once =====================
local pendulum = H.pendulum
-- OPENING FIX (12-12 night): the old take opened on a close-up of a brick wall (the camera started behind the north wall). Now the kid and
-- the giant pendulum are in frame from the first frame: looking south across the gear room, the brass bob swings through the foreground,
-- the kid beyond it by the great wheel looking up, the glowing clock dial behind; a fast push past the swing to the kid.
mk(803, "ct_tower", function(lt, dur, S, t)
  H.freezeAll(false)
  local sw = cos(pi * sm(-0.15, H.knob(21, 0.85), lt)) * rad(H.knob(18, 18))   -- crosses in front of him by ~0.35 s, then rests out of frame
  pendulum(sw)
  local kd = act(S, "Kid")
  local KP = GR + V3(H.knob(9, 3.8), 0, H.knob(10, -2.6))
  local head = KP + V3(0, 4.3, 0)
  if kd then
    H.place(kd, KP, KP + V3(H.knob(11, 0), 0, -10))
    pose(kd, mix(P.lookup, P.gasp, 0.25 + 0.35 * sm(0.1, 0.8, lt), lt * 1.5, 3)); face(kd, "determined")
    kidProps(S, kd, {broom = "left"})
    head = (kd:FindFirstChild("Head") and kd.Head.Position) or head
  end
  local x = clamp(lt / dur, 0, 1)
  local u = 1 - (1 - x) ^ H.knob(19, 1.8)
  local cam0 = GR + V3(H.knob(1, 5.5), H.knob(2, 3.6), H.knob(3, -17))
  local cam1 = GR + V3(H.knob(4, 4.8), H.knob(5, 4.4), H.knob(6, -9.6))
  local aim0 = head + V3(H.knob(12, 0.8), H.knob(13, 0.6), 0)
  local aim1 = head + V3(H.knob(14, -0.2), H.knob(15, -0.4), 0)
  return look(cam0:Lerp(cam1, u), aim0:Lerp(aim1, u)), lerp(H.knob(7, 66), H.knob(8, 50), u), 0.002
end, {far = 0.2, focus = function(lt) return lerp(14, 5.5, 1 - (1 - clamp(lt / 1.15, 0, 1)) ^ 1.8) end, focusR = 8})

-- ===================== 804 the whole town stopped (flash-forward): bird's-eye whip pan onto the busy square, everything snaps still =====================
local SNAP = 5.88
mk(804, "ct_noon", function(lt, dur, S, t)
  local frozen = t >= SNAP
  H.freezeAll(frozen)
  H.hands(0)
  H.crowd(math.min(t, SNAP), "busy", {sub = "early"})
  H.fountain(frozen and 1 or 0, t)
  H.flockAt(math.min(t, SNAP), nil, 5.25)
  local rb = H.WS.ribbon; if rb then H.hide(rb.model, true) end
  H.dragonFly(CFrame.lookAt(O + V3(-220 + 90 * math.min(t - 5.14, SNAP - 5.14), 120, 140), O + V3(200, 120, 160)), math.min(t, SNAP) * 1.0, 1)
  -- the juggler's balls and a falling apple (props built at init)
  local pr = S._cProps
  if pr then
    local jg
    for _, m in ipairs(H.crowdList()) do if m:GetAttribute("Role") == "juggler" then jg = m; break end end
    if jg and jg:FindFirstChild("Head") then X.ballsPose(pr.balls, jg.Head.Position + V3(0, 0.6, -1.2), math.min(t, SNAP)) end
    local fall = clamp(math.min(t, SNAP) - 5.45, 0, 1)
    pr.apple.CFrame = CF(pr.apple0 - V3(0, 16 * fall * fall, 0) * 0.5)
  end
  if frozen then S._cover = nil; K.light("ct_freeze") end
  local a = rad(-50) * (1 - sm(-0.15, 0.4, lt))
  local up = V3(sin(a), 0, -cos(a))
  local h = lerp(170, 150, sm(-0.15, dur, lt))
  return CFrame.lookAt(O + V3(0, h, 8), O + V3(0, 0, 6), up), 62, 0.001 + 0.02 * (1 - sm(-0.1, 0.35, lt))
end, {init = function(S)
  local f = H.props()
  local apple0 = O + V3(64, 4.4, -18)
  S._cProps = {balls = X.balls(f, 4), apple = K.ball(f, "Apple", 0.7, apple0, C(214, 40, 40), Enum.Material.SmoothPlastic), apple0 = apple0}
end, far = 0.03, focus = 150, focusR = 200, over = {dof = false}})

-- ===================== 805 the king pays a bag of gold (low angle past the bag, the king grinning) =====================
mk(805, "ct_noon", function(lt, dur, S, t)
  liveSquare(t, {dragon = false})
  local kg = act(S, "King")
  if kg then
    H.place(kg, SOUP + V3(3.6, 0.85, 0), SOUP + V3(-10, 0, 1))   -- on the dais (12-12 gate 3 fix: he was sunk 0.85 into it)
    local u = sm(-0.15, 0.45, lt)
    pose(kg, mix(P.calm, P.bagUp, u, lt, 1))
    H.fc(kg, {LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftCheekRaiser = 0.7, RightCheekRaiser = 0.7, JawDrop = 0.25 + 0.1 * sin(lt * 9), LeftBrowRaiser = 0.5, RightBrowRaiser = 0.5})
    local bag = act(S, "HeldBag"); if bag then H.hold(kg, "RightHand", bag, CF(0, -1.35, 0) * ANG(rad(sin(lt * 7) * 6), 0, 0)) end
    local sp = act(S, "Spoon"); if sp then sp:PivotTo(CF(SOUP + V3(0.4, 4.1, 2.4)) * ANG(0, 0, rad(90))) end
    local bw = act(S, "TableBowl"); if bw then bw:PivotTo(CF(SOUP + V3(0.3, 4.95, 3.2))) end   -- the giant bowl to his left, clear of his face
  end
  local hp = kg and kg:FindFirstChild("Head") and kg.Head.Position or SOUP + V3(3.6, 6.5, 0)
  local u = sm(-0.15, dur + 0.15, lt)
  -- just above the tabletop (the old camera at 2.4 sat under the table edge and lost him), looking up past the bag
  local cam = SOUP + V3(lerp(-5.4, -4.8, u), 4.5, lerp(-3.4, -2.9, u))
  return look(cam, hp + V3(0.3, 0.5, -0.2)), 58, 0.002
end, {far = 0.25, focus = 8, focusR = 6})

-- ===================== 806 to whoever starts the clock: tracking down the long queue to the tower door =====================
mk(806, "ct_noon", function(lt, dur, S, t)
  local u = sm(-0.15, dur + 0.15, lt)
  liveSquare(t, {droot = CFrame.lookAt(K.O.tower + V3(-120 + 90 * lt, 120, -110), K.O.tower + V3(160, 128, -60)) * ANG(rad(4), 0, rad(-14))})
  local pr = act(S, "Prince")
  if pr then
    H.place(pr, O + V3(5.5, 0, -63.5), O + V3(-10, 0, -60))
    pose(pr, mix(P.arms, P.arms, 0, lt, 5)); face(pr, "smug")
    local b = act(S, "PrinceBucket"); if b then H.hold(pr, "RightHand", b, CF(0, -1.4, 0)) end
  end
  -- tracking alongside the queue at a medium distance, the whole line of townsfolk leading the eye to the oak door
  local cam = (O + V3(H.knob(1, -48), H.knob(2, 6.5), H.knob(3, -33))):Lerp(O + V3(H.knob(4, -17), H.knob(5, 7.5), H.knob(6, -42)), u)
  return look(cam, (O + V3(-26, 4.5, -56)):Lerp(O + V3(-1, 8, -71), u)), H.knob(7, 58), 0.003
end, {far = 0.1, focus = 30, focusR = 60})

-- ===================== 807 the three portraits (slow slide along: 100 years, 50 years, 1 year — the same young face) =====================
local HALL = K.O.hall
mk(807, "ct_hall", function(lt, dur, S, t)
  H.freezeAll(false)
  local u = sm(-0.15, dur + 0.15, lt)
  -- a slow crane down the stacked portraits: 100 years ago at the top, 50, then last year: the same young face in all three
  local e = u * u * (3 - 2 * u)
  local y = lerp(H.knob(1, 27.4), H.knob(2, 17.0), e)
  return look(HALL + V3(lerp(1.6, 0.8, e), y, lerp(H.knob(3, 2), H.knob(5, 16.5), e)), HALL + V3(0.2, y - 0.3, -16)), H.knob(4, 56), 0.0015
end, {far = 0.15, focus = 26, focusR = 16})

-- ===================== 808 the royal soup: the king's happy slurp, then a quick tilt to two townsfolk nodding =====================
local seat = H.seat
mk(808, "ct_noon", function(lt, dur, S, t)
  liveSquare(t, {dragon = false})
  local kg = act(S, "King")
  local hp = SOUP + V3(4.6, 6, 0)
  if kg then
    -- both hands raise the giant silver bowl to his chin; he slurps off the near rim, eyes shut in bliss, face fully in view
    local sl = 0.5 + 0.5 * sin(lt * 5)
    seat(kg, {neck = {-0.12 - 0.05 * sl, 0, 0}, waist = {-0.06, 0, 0}, rs = {H.knob(8, 1.05), 0, H.knob(9, 0.4)}, re = {H.knob(10, 1.0), 0, 0}, ls = {H.knob(8, 1.05), 0, -H.knob(9, 0.4)}, le = {H.knob(10, 1.0), 0, 0}}, lt, 1)
    H.fc(kg, {Funneler = 0.7 + 0.2 * sl, LeftEyeClosed = 0.9, RightEyeClosed = 0.9, LeftCheekRaiser = 0.8, RightCheekRaiser = 0.8, LeftLipCornerPuller = 0.4, RightLipCornerPuller = 0.4, BrowLowerer = 0})
    local hd = kg:FindFirstChild("Head")
    if hd then hp = hd.Position end
    local bw = act(S, "TableBowl")
    if bw then bw:PivotTo(CF(hp + V3(H.knob(5, -2.0), H.knob(6, -1.75), 0)) * ANG(0, 0, -rad(H.knob(7, 18) + 3 * sl)) * ANG(0, rad(90), 0)) end
    local fx = bw and bw:FindFirstChild("SteamFX", true)
    if fx and not fx:GetAttribute("Big") then
      fx:SetAttribute("Big", true); fx.Rate = 12; fx.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.6), NumberSequenceKeypoint.new(1, 1)})
      fx.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 2.4)}); fx:Emit(6)
    end
    local sp = act(S, "Spoon"); if sp then sp:PivotTo(CF(SOUP + V3(0.6, 4.0, -3.4)) * ANG(0, rad(10), rad(90))) end
    local bag = act(S, "TableBag"); if bag then bag:PivotTo(CF(SOUP + V3(1.4, 4.0, -3.6)) * ANG(0, rad(30), 0)); H.hide(bag, true) end
  end
  -- two townsfolk behind his high chair nod knowingly (the secret everyone "knows")
  local k = 0
  for _, m in ipairs(H.crowdList()) do
    if m:GetAttribute("Role") == "watch" and (m:GetAttribute("Idx") or 0) % 2 == 0 and k < 2 then
      k += 1
      local p = (k == 1) and SOUP + V3(H.knob(11, 10.5), 0, H.knob(12, -6.5)) or SOUP + V3(H.knob(13, 8.2), 0, H.knob(15, -9.8))
      H.place(m, p, SOUP + V3(-6, 0, 1))
      local nod = sin(lt * 7 + k) * 0.25
      pose(m, {neck = {0.05 + nod, 0, 0}, rs = {0.6, 0, 1.0}, re = {1.7, 0, 0}, ls = {0.6, 0, -1.0}, le = {1.7, 0, 0}}); face(m, "wise")
    end
  end
  -- medium 3/4 from his front-left at eye level: the happy slurp over the rim, steam rising, the nodders soft behind him;
  -- at the end the focus racks back to the nodders
  local u = sm(-0.15, dur + 0.15, lt)
  local cam = hp + V3(lerp(H.knob(1, -11), H.knob(2, -10.2), u), H.knob(3, 0.9), H.knob(4, 7.6))
  return look(cam, hp + V3(-0.9, H.knob(16, 0.1), -0.8)), H.knob(14, 42), 0.0012
end, {far = 0.35, focus = function(lt, dur) return lerp(10.5, 18, sm(1.6, 2.1, lt)) end, focusR = 3,
  over = {ex = -0.06, tint = C(255, 240, 220), sat = 0.34}})

-- ===================== 809 the blacksmith hit the clock so hard (low angle from the cobbles; sparks) =====================
local SMITHAT = O + V3(10.5, 0, -64.6)
local HIT = 15.952
mk(809, "ct_noon", function(lt, dur, S, t)
  liveSquare(t, {dragon = false})
  local sm_ = act(S, "Blacksmith")
  if sm_ then
    H.place(sm_, SMITHAT, SMITHAT + V3(0, 0, -10))
    local wind = sm(-0.15, HIT - K.LS[9] - 0.25, lt)
    local strike = sm(HIT - K.LS[9] - 0.2, HIT - K.LS[9], lt)
    local spec = mix(mix(P.stand, P.windup, wind), P.swing, strike, lt, 4)
    pose(sm_, spec); face(sm_, strike > 0.5 and "shout" or "angry")
    local hm = act(S, "Hammer"); if hm then H.hold(sm_, "RightHand", hm, CF(0, -0.3, 0) * ANG(rad(-90), 0, 0) * CF(0, -0.6, 0)) end
  end
  if S._cSpark and t >= HIT and not S._cSparked then S._cSparked = true; S._cSpark:Emit(90) end
  local u = sm(-0.15, dur + 0.15, lt)
  return look(O + V3(17.5, 0.7, lerp(-52, -54, u)), O + V3(9.5, 7.5, -70)), 62, 0.002 + 0.03 * (sm(HIT - K.LS[9], HIT - K.LS[9] + 0.05, lt) - sm(HIT - K.LS[9] + 0.05, HIT - K.LS[9] + 0.4, lt))
end, {init = function(S)
  local f = H.props()
  local hp = K.part(f, "SparkAt", V3(0.5, 0.5, 0.5), CF(O + V3(10.5, 6.8, -69.6)), C(255, 255, 255)); hp.Transparency = 1
  S._cSpark = K.emitter(hp, "Sparks", {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = ColorSequence.new(C(255, 240, 160), C(255, 140, 40)), le = 1, li = 0,
    s0 = 0.5, s1 = 0.1, a0 = 0, a1 = 0.3, l0 = 0.3, l1 = 0.7, v0 = 14, v1 = 30, spread = 70, acc = V3(0, -40, 0), dir = Enum.NormalId.Back})
  S._cSparked = false
end, far = 0.1, focus = 10, focusR = 12})

-- ===================== 810 his hammer bounced back (whip pan with the flying hammer, ending wide on the forge) =====================
local FLY0, FLY1 = 16.70, 18.42
local function anvilTop()
  local fg = workspace.CT:FindFirstChild("Forge"); return fg and fg:GetAttribute("AnvilTop") or K.O.forge + V3(0, 5, 0)
end
local function hammerAt(t)
  local a = O + V3(10.5, 7.2, -68.6); local b = anvilTop() + V3(0, 0.5, 0)
  local u = clamp((t - FLY0) / (FLY1 - FLY0), 0, 1)
  local p = a:Lerp(b, u) + V3(0, 48 * 4 * u * (1 - u), 0)
  local spin = u * 7 * pi
  local land = (u >= 1) and 1 or 0
  return CF(p) * ANG(spin * (1 - land), 0, 0) * (land == 1 and ANG(0, rad(30), rad(90)) or CF()), u
end
mk(810, "ct_noon", function(lt, dur, S, t)
  liveSquare(t, {dragon = false})
  local sm_ = act(S, "Blacksmith")
  if sm_ then H.place(sm_, SMITHAT, SMITHAT + V3(0, 0, -10)); pose(sm_, mix(P.swing, P.stunned, sm(0, 0.5, lt), lt, 4)); face(sm_, "shock") end
  local hm = act(S, "Hammer")
  local cf, u = hammerAt(t)
  if hm then hm:PivotTo(cf * CF(0, -2.2, 0)) end
  if S._cDust and t >= FLY1 and not S._cDusted then S._cDusted = true; S._cDust:Emit(40) end
  -- a chase camera flies beside and above the spinning hammer (the square, the dial and the crowd far below),
  -- then whips down to a wide on the forge as it lands on the anvil
  local hp = cf.Position
  local A, B = O + V3(10.5, 7.2, -68.6), anvilTop()
  local d = ((B - A) * V3(1, 0, 1)).Unit
  local side = V3(d.Z, 0, -d.X)
  local chase = hp - side * H.knob(1, 12.5) - d * H.knob(2, 3) + V3(0, H.knob(3, 1.6), 0)
  local fwd = ((O - K.O.forge) * V3(1, 0, 1)).Unit
  local endCam = B + fwd * H.knob(4, 15) + V3(fwd.Z, 0, -fwd.X) * H.knob(5, -3) + V3(0, H.knob(6, 5.5), 0)
  local w = sm(FLY1 - 0.5, FLY1 - 0.02, t)
  local cam = chase:Lerp(endCam, w)
  local target = (hp + d * 1.2 + V3(0, -1.2, 0)):Lerp(B + V3(0, 1.2, 0), w)
  local V = lerp(H.knob(7, 50), H.knob(8, 48), w)
  return look(cam, target), V, 0.002 + 0.02 * (sm(FLY1, FLY1 + 0.05, t) - sm(FLY1 + 0.05, FLY1 + 0.35, t))
end, {init = function(S)
  local hm = act(S, "Hammer")
  local hd = hm and (hm:FindFirstChild("HammerHead") or hm:FindFirstChildWhichIsA("BasePart"))
  if hd and not hd:FindFirstChild("Whoosh") then
    local a0 = Instance.new("Attachment"); a0.Position = V3(0, 0.6, 0); a0.Parent = hd
    local a1 = Instance.new("Attachment"); a1.Position = V3(0, -0.6, 0); a1.Parent = hd
    local tr = Instance.new("Trail"); tr.Name = "Whoosh"; tr.Attachment0 = a0; tr.Attachment1 = a1; tr.Lifetime = 0.22; tr.FaceCamera = true
    tr.Color = ColorSequence.new(C(255, 255, 255)); tr.Transparency = NumberSequence.new(0.35, 1); tr.LightEmission = 0.3; tr.Parent = hd
  end
  local f = H.props()
  local d = K.part(f, "AnvilDust", V3(1, 1, 1), CF(anvilTop()), C(255, 255, 255)); d.Transparency = 1
  S._cDust = K.emitter(d, "Clang", {rate = 0, col = C(255, 226, 170), tex = "rbxasset://textures/particles/sparkles_main.dds", le = 1, li = 0, s0 = 0.5, s1 = 0.1, a0 = 0, a1 = 0.4, l0 = 0.3, l1 = 0.6, v0 = 10, v1 = 22, spread = 80, acc = V3(0, -30, 0)})
  S._cDusted = false
end, t0 = K.LS[10], t1 = 18.626, far = 0.05, focus = 60, focusR = 120})
-- 851 (s810b) ...to his forge: the blacksmith's face drops (empty hands, the hammer far away)
mk(851, "ct_noon", function(lt, dur, S, t)
  liveSquare(t, {dragon = false})
  local sm_ = act(S, "Blacksmith")
  local hp = SMITHAT + V3(0, 7.4, 0)
  if sm_ then
    H.place(sm_, SMITHAT, SMITHAT + V3(-4, 0, 10))
    pose(sm_, mix(P.stunned, {neck = {-0.15, 0.3, 0}, rs = {0.9, 0, 0.5}, re = {1.6, 0, 0}, ls = {0.9, 0, -0.5}, le = {1.6, 0, 0}}, sm(0, 0.35, lt), lt, 4))
    H.fc(sm_, {JawDrop = 0.9, LeftUpperLidRaiser = 0.9, RightUpperLidRaiser = 0.9, LeftBrowRaiser = 1, RightBrowRaiser = 1, LowerLipDepressor = 0.6})
    hp = sm_:FindFirstChild("Head") and sm_.Head.Position or hp
    local hm = act(S, "Hammer"); if hm then hm:PivotTo(CF(0, -500, 0)) end
  end
  return look(hp + V3(-1.6, -0.3, 4.2), hp + V3(0, -0.2, 0)), lerp(34, 30, sm(0, dur, lt)), 0.0015
end, {t0 = 18.626, t1 = K.LS[11], far = 0.4, focus = 4.5, focusR = 4})

-- ===================== 811 the young prince shouted (Dutch tilt, low: the bully's first look; he stomps toward the tower) =====================
local PRINCEAT = O + V3(2, 0, -57)
mk(811, "ct_noon", function(lt, dur, S, t)
  liveSquare(t, {dragon = false})
  local pr = act(S, "Prince")
  local hp = PRINCEAT + V3(0, 4.4, 0)
  if pr then
    local u = sm(-0.15, dur + 0.15, lt)
    local p = PRINCEAT + V3(0, 0, lerp(6, 1.5, u))
    H.place(pr, p, p + V3(0, 0, -10))
    local st = sin(lt * 7)
    pose(pr, {waist = {0.08, 0, 0}, neck = {0.15, 0, 0}, rh = {0.6 * math.max(0, st), 0, 0.05}, rk = {-0.7 * math.max(0, st), 0, 0}, lh = {0.6 * math.max(0, -st), 0, -0.05}, lk = {-0.7 * math.max(0, -st), 0, 0},
      ls = {0.3, 0, -0.7}, le = {1.9, 0, 0}, rs = {0.3, 0, 0.7}, re = {1.9, 0, 0}})
    H.fc(pr, {BrowLowerer = 1, LeftLipCornerPuller = 0.2, JawDrop = 0.1, LowerLipDepressor = 0.5})
    hp = pr:FindFirstChild("Head") and pr.Head.Position or hp
  end
  return look(hp + V3(2.6, -3.6, -5.6), hp + V3(0, 0.3, 0)) * ANG(0, 0, rad(14)), 66, 0.002
end, {far = 0.25, focus = 6, focusR = 8})

-- ===================== 812 "Clock, I order you to tick!" (worm's-eye past the prince up to the giant clock face; lip sync) =====================
mk(812, "ct_noon", function(lt, dur, S, t)
  liveSquare(t, {dragon = false})
  local pr = act(S, "Prince")
  local hp = PRINCEAT + V3(0, 4.4, 0)
  if pr then
    -- he half-turns to the camera, head tipped back, one arm stabbing up at the clock above him
    H.place(pr, PRINCEAT, PRINCEAT + V3(H.knob(5, 6), 0, H.knob(6, 2)))
    pose(pr, mix(P.pointup, P.shout, 0.35 + 0.15 * sin(lt * 6), lt, 5))
    H.talk(pr, t, "Prince", {BrowLowerer = 0.9})
    hp = pr:FindFirstChild("Head") and pr.Head.Position or hp
  end
  -- worm's-eye from in front of him: the boss's shouting face low in frame, the giant silent clock high above
  local u = sm(-0.15, dur + 0.15, lt)
  local cam = PRINCEAT + V3(lerp(H.knob(1, 4.6), 4.0, u), H.knob(2, 1.5), lerp(H.knob(3, 8.2), 7.6, u))
  local dP, dC = (hp + V3(0, 0.3, 0) - cam).Unit, (H.clockCentre() - cam).Unit
  local wP = H.knob(4, 0.5)
  return look(cam, cam + (dP * wP + dC * (1 - wP)).Unit * 10), H.knob(7, 78), 0.002
end, {far = 0.05, focus = 8, focusR = 200})

-- ===================== 813 the clock did not tick (Gate 3 redo: low from the square behind the prince; his raised fists big in front,
-- the huge silent clock face filling the top half, its hands stuck; one feather drifts across the face. The clock towers over him.) =====================
mk(813, "ct_noon", function(lt, dur, S, t)
  liveSquare(t, {dragon = false})
  local cc = H.clockCentre()
  local P0 = O + V3(10, 0, -19)
  local toC = (V3(cc.X, 0, cc.Z) - V3(P0.X, 0, P0.Z)).Unit
  local side = toC:Cross(V3(0, 1, 0))
  local pr = act(S, "Prince")
  local hp = P0 + V3(0, 4.4, 0)
  if pr then
    -- mid-shout at the clock: both fists up and shaking, head thrown back
    H.place(pr, P0, P0 + toC * 10)
    local sh = sin(lt * 10)
    local spec = mix(P.throwUp, P.cheer, 0.45 + 0.35 * sh, lt, 5)
    spec.neck = {0.6, 0, 0}; spec.waist = {0.12, 0, 0}
    spec.le = {0.15 + 0.12 * sh, 0, 0}; spec.re = {0.15 - 0.12 * sh, 0, 0}
    pose(pr, spec)
    H.fc(pr, {JawDrop = 0.8 + 0.15 * sin(lt * 13), MouthStretch = 0.5, BrowLowerer = 1, UpperLipRaiser = 0.4})
    hp = pr:FindFirstChild("Head") and pr.Head.Position or hp
  end
  local u = sm(-0.15, dur + 0.15, lt)
  -- low behind him, off his right shoulder; a slow creep forward under him so the clock grows over his fists
  local cam = P0 - toC * lerp(4.8, 4.3, u) + side * 1.0 + V3(0, 0.5, 0)
  local fists = hp + V3(0, 1.2, 0)
  -- aim between his fists (low in frame) and the clock (high in frame), blended by direction
  local w7 = 0.48
  local aim = cam + ((fists - cam).Unit * (1 - w7) + (cc - cam).Unit * w7).Unit * 10
  H.hideNear(cam, 3)
  -- one feather drifting across the clock face (in mid-air on the line to the clock, so it reads big against the face)
  local fe = S._cFeather
  if fe then
    local dC = (cc - cam).Unit
    local sd = dC:Cross(V3(0, 1, 0)).Unit; local up = sd:Cross(dC).Unit
    local w = lt + 0.15
    local p = cam + dC * 16 + sd * (2.6 - w * 2.4 + sin(w * 2.6) * 0.35) + up * (0.6 - w * 0.7)
    -- the vane faces the camera (thin axis along the view), its length across the frame, tilted and fluttering
    fe:PivotTo(CFrame.fromMatrix(p, (-dC):Cross(sd), -dC, sd) * ANG(0, rad(28) + sin(w * 2.2) * 0.45, 0) * ANG(sin(w * 3.1) * 0.35, 0, 0))
  end
  return look(cam, aim), 42, 0.0015
end, {init = function(S)
  local f = H.props()
  -- a real feather: a quill and a soft two-tone vane, tip curled a little
  local m = K.model("Feather", f)
  K.ell(m, "Vane", V3(0.36, 0.04, 1.5), CF(0.04, 0, -0.05), C(214, 218, 228), Enum.Material.SmoothPlastic)
  K.ell(m, "VaneTip", V3(0.3, 0.045, 0.55), CF(0.05, 0.01, -0.66) * ANG(rad(-12), 0, 0), C(96, 102, 122), Enum.Material.SmoothPlastic)
  K.ell(m, "Quill", V3(0.06, 0.06, 1.9), CF(-0.08, 0.02, 0.1), C(250, 248, 240), Enum.Material.SmoothPlastic)
  m.WorldPivot = CF()
  for _, q in ipairs(m:GetChildren()) do q.CastShadow = false end
  S._cFeather = m
end, far = 0.05, focus = 40, focusR = 200})

-- ===================== 814 I sweep the tower stairs (top-down into the spiral stairwell; dust in the sunbeams) =====================
local IN = K.O.inside
mk(814, "ct_tower", function(lt, dur, S, t)
  H.freezeAll(false)
  local kd = act(S, "Kid")
  local i = 19
  local a = i * (2 * pi / 26)
  local y = 84 - 2 - i * 0.9 + 0.45
  local dir = V3(cos(a), 0, sin(a))
  if kd then
    local p = IN + dir * 9.2 + V3(0, y, 0)
    local tang = V3(-sin(a), 0, cos(a))
    H.place(kd, p, p - tang * 5)
    local sw = sin(lt * 7)
    pose(kd, mix(P.sweep, P.sweep, 0, lt, 2)); face(kd, "overlooked")
    local br = act(S, "Broom")
    if br then br:PivotTo(CF(p + V3(0, 2.6, 0) - tang * 1.0 + dir * (0.3 + 0.5 * sw)) * ANG(0, -a, 0) * ANG(rad(-35), 0, rad(sw * 18))) end
  end
  if S._cPuff and lt > 0 and not S._cPuffed then S._cPuffed = true; S._cPuff:Emit(30) end
  local spin = lerp(0, 0.35, sm(-0.15, dur + 0.15, lt))
  local up = V3(cos(spin + 0.6), 0, sin(spin + 0.6))
  return CFrame.lookAt(IN + V3(0.2, 87, 0.1), IN + V3(0, 0, 0), up), 64, 0.001
end, {init = function(S)
  local f = H.props()
  local a = 19 * (2 * pi / 26)
  local d = K.part(f, "SweepDust", V3(2, 0.5, 2), CF(IN + V3(cos(a), 0, sin(a)) * 9.2 + V3(0, 84 - 2 - 19 * 0.9 + 0.6, 0)), C(255, 255, 255)); d.Transparency = 1
  S._cPuff = K.emitter(d, "Puff", {rate = 0, col = C(230, 210, 180), s0 = 0.6, s1 = 2.2, a0 = 0.5, a1 = 0.8, l0 = 1.4, l1 = 2.2, v0 = 1, v1 = 3, spread = 90, acc = V3(0, 0.6, 0)})
  S._cPuffed = false
end, far = 0.1, focus = 22, focusR = 40})

-- ===================== 815 the prince dumps my mop bucket on my head (side wide, locked; the queue laughs) =====================
local KDOOR = O + V3(-1.3, 0, -65.4)
local PDOOR = O + V3(1.9, 0, -65.0)
local DUMP = 27.70
mk(815, "ct_noon", function(lt, dur, S, t)
  local lau = sm(28.2, 28.6, t)
  H.WS.laughAt = KDOOR
  liveSquare(t, {dragon = false, sub = (lau > 0.5) and "laughAtKid" or nil})
  local kd = act(S, "Kid")
  if kd then
    H.place(kd, KDOOR, KDOOR + V3(0.6, 0, 10))
    local hit = sm(DUMP + 0.35, DUMP + 0.6, t)
    pose(kd, mix(P.stand, P.drip, hit, lt, 2)); face(kd, hit > 0.5 and "hurt" or "overlooked")
    kidProps(S, kd, {broom = "left"})
  end
  local pr = act(S, "Prince")
  local tip = sm(DUMP - 0.3, DUMP + 0.25, t)
  if pr then
    H.place(pr, PDOOR, PDOOR + V3(-10, 0, 1))
    pose(pr, mix(mix(P.arms, P.dump, sm(-0.15, 0.5, lt)), P.dump, tip, lt, 5))
    H.fc(pr, {LeftLipCornerPuller = 1, RightLipCornerPuller = 0.4, LeftEyeClosed = 0.3, RightEyeClosed = 0.3, JawDrop = 0.35 * lau})
    local b = act(S, "PrinceBucket")
    if b and kd and kd:FindFirstChild("Head") then
      local over = kd.Head.Position + V3(0.5, 2.4, 0)
      b:PivotTo(CF(over) * ANG(0, 0, rad(lerp(0, 150, tip))))
    end
  end
  -- the water: a falling sheet from the bucket onto the kid's head, then a splash
  local wt = S._cWater
  if wt and kd and kd:FindFirstChild("Head") then
    local hp = kd.Head.Position
    local u = clamp((t - DUMP) / 0.45, 0, 1)
    for i, d in ipairs(wt) do
      local fall = clamp(u * 1.4 - i * 0.04, 0, 1)
      d.CFrame = CF(hp + V3(0.2 + (i % 3) * 0.2 - 0.2, 2.2 - fall * 3.4 + (i % 4) * 0.25, (i % 5) * 0.22 - 0.44))
      d.Transparency = (u > 0 and fall < 1) and 0.3 or 1
    end
    if u >= 0.85 and not S._cSplashed then S._cSplashed = true; S._cSplash:Emit(70) end
  end
  return look(O + V3(13.5, 4.4, -57.2), O + V3(-1.5, 4.2, -65.5)), 52, 0.0015
end, {init = function(S)
  local f = H.props()
  S._cWater = {}
  for i = 1, 22 do local d = K.ell(f, "Splash", V3(0.9, 1.4, 0.9), CF(0, -500, 0), C(170, 214, 245), Enum.Material.Glass); d.Transparency = 1; S._cWater[i] = d end
  local sp = K.part(f, "SplashAt", V3(1, 0.4, 1), CF(KDOOR + V3(0, 5.2, 0)), C(255, 255, 255)); sp.Transparency = 1
  S._cSplash = K.emitter(sp, "Splash", {rate = 0, col = C(210, 236, 255), s0 = 0.3, s1 = 0.1, a0 = 0.1, a1 = 0.4, l0 = 0.5, l1 = 0.9, v0 = 8, v1 = 14, spread = 80, acc = V3(0, -40, 0), tex = "rbxasset://textures/particles/sparkles_main.dds", le = 0.4})
  S._cSplashed = false
end, far = 0.05, focus = 16, focusR = 30})

-- ===================== 816 I wanted one day when nobody laughed at me (close-up, slow push; hair dripping; the crowd soft behind) =====================
mk(816, "ct_noon", function(lt, dur, S, t)
  H.WS.laughAt = KDOOR
  liveSquare(t, {dragon = false, sub = "laughAtKid"})
  local kd = act(S, "Kid")
  local hp = KDOOR + V3(0, 4.3, 0)
  if kd then
    H.place(kd, KDOOR, KDOOR + V3(0.6, 0, 10))
    pose(kd, mix(P.drip, P.drip, 0, lt, 2)); face(kd, "hurt")
    kidProps(S, kd, {broom = "left"})
    hp = kd:FindFirstChild("Head") and kd.Head.Position or hp
  end
  if S._cDrip then S._cDrip.Parent.CFrame = CF(hp + V3(0, 0.4, 0)) end
  local u = sm(-0.15, dur + 0.15, lt)
  return look(hp + V3(0.7, 0.15, lerp(3.6, 2.9, u)), hp + V3(0, 0.05, 0)), lerp(34, 30, u), 0.0012
end, {init = function(S)
  local f = H.props()
  local d = K.part(f, "DripAt", V3(1.1, 0.3, 1.1), CF(0, -500, 0), C(255, 255, 255)); d.Transparency = 1
  S._cDrip = K.emitter(d, "Drips", {rate = 14, col = C(200, 230, 255), s0 = 0.09, s1 = 0.07, a0 = 0.1, a1 = 0.3, l0 = 0.6, l1 = 0.9, v0 = 0, v1 = 0.5, spread = 10, acc = V3(0, -22, 0), dir = Enum.NormalId.Bottom,
    shape = Enum.ParticleEmitterShape.Box, tex = "rbxasset://textures/particles/sparkles_main.dds", le = 0.5})
end, far = 0.6, focus = 3.2, focusR = 1.6})

-- ===================== 817 One morning, I swept up to the gears (pull-back reveal from the kid to the whole gear room) =====================
mk(817, "ct_tower", function(lt, dur, S, t)
  H.freezeAll(false)
  pendulum(rad(24))
  local kd = act(S, "Kid")
  local rise = sm(-0.15, 0.7, lt)
  local p = GR + V3(14, lerp(-2.4, 0, rise), -11.4)
  local hp = p + V3(0, 4.4, 0)
  if kd then
    H.place(kd, p, GR + V3(2, 0, -8))
    pose(kd, mix(P.climbStep, P.lookup, sm(0.4, 1.0, lt), lt, 2)); face(kd, sm(0.6, 1.2, lt) > 0.5 and "shocked" or "overlooked")
    kidProps(S, kd, {broom = "left"})
    hp = kd:FindFirstChild("Head") and kd.Head.Position or hp
  end
  local u = sm(-0.15, dur + 0.15, lt) ^ 0.8
  -- (gate 3 fix) the start sat inside the frame post at GR+(11,_,-8) and the aim ran through it: start in front of his face, clear of
  -- the post, crane up over him, and only then turn to the gear train
  local cam = (hp + V3(-3.4, 0.6, 1.0)):Lerp(GR + V3(19, 17, -19), u)
  local aim = hp:Lerp(GR + V3(-1, 10, -6), sm(0.4, 1, u))
  return look(cam, aim), lerp(44, 78, u), 0.002
end, {far = 0.1, focus = 12, focusR = 30})

-- ===================== 818 A golden key with the king's crown (over the kid's shoulder to the key; it glints) =====================
local KIDGEAR = GR + V3(4.4, 0, -3.6)
local JAM = rad(24)
local MESHDIR = V3(-0.547, -0.837, 0)               -- from the key's bow toward the mesh point (perpendicular to the line of centres)                            -- the pendulum hangs stuck mid-swing while the key jams the train
local function keyInGear(S, pull)
  H.pendulum(JAM)
  local key = act(S, "Key1")
  if key then
    -- jammed in the mesh between the great wheel and the pinion, lying flat on the teeth: the shaft points into the mesh,
    -- the crowned bow sticks out up-right above the pinion, its face toward the kid (-Z)
    key:PivotTo(CF(KEYSPOT - MESHDIR * 1.4 + V3(0, 0, -1.4 - 2.2 * (pull or 0))) * ANG(0, 0, rad(-33.2)))
  end
  return key
end
L.keyInGear = keyInGear
mk(818, "ct_tower", function(lt, dur, S, t)
  H.freezeAll(false)
  local kd = act(S, "Kid")
  local hp = KIDGEAR + V3(0, 4.4, 0)
  if kd then
    H.place(kd, KIDGEAR, KEYSPOT)
    pose(kd, mix(P.stand, P.leanKey, sm(-0.15, 0.8, lt) * 0.6, lt, 2)); face(kd, "shocked")
    kidProps(S, kd, {broom = "hide"})
    keyInGear(S, 0)
    hp = kd:FindFirstChild("Head") and kd.Head.Position or hp
  end
  if S._cGlint and t > 35.3 and not S._cGlinted then S._cGlinted = true; S._cGlint:Emit(16) end
  local u = sm(-0.15, dur + 0.15, lt)
  -- over his right shoulder: the back of his copper hair big on one side, the glinting key sharp in the wheel's teeth
  local dir = ((KEYSPOT - hp) * V3(1, 0, 1)).Unit
  local right = dir:Cross(V3(0, 1, 0))
  local cam = hp - dir * lerp(H.knob(1, 5.0), H.knob(2, 4.2), u) + right * H.knob(3, 2.0) + V3(0, H.knob(4, 0.9), 0)
  return look(cam, KEYSPOT - MESHDIR * 1.6 + V3(0, 0.3, -1.4)), lerp(H.knob(5, 54), H.knob(6, 46), u), 0.0012
end, {init = function(S)
  local f = H.props()
  local g = K.part(f, "GlintAt", V3(0.3, 0.3, 0.3), CF(KEYSPOT - MESHDIR * 2.3 + V3(0, 0, -1.7)), C(255, 255, 255)); g.Transparency = 1
  S._cGlint = K.emitter(g, "Glint", {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(255, 240, 180), le = 1, li = 0, s0 = 1.6, s1 = 0, a0 = 0, a1 = 0.2, l0 = 0.4, l1 = 0.6, v0 = 0, v1 = 0.5, spread = 180})
  S._cGlinted = false
end, far = 0.3, focus = 4.5, focusR = 3})

-- ===================== 819 was jammed in the rusty gears (extreme wide: the whole gear train held by one key; the kid small) =====================
mk(819, "ct_tower", function(lt, dur, S, t)
  H.freezeAll(false)
  local kd = act(S, "Kid")
  if kd then H.place(kd, KIDGEAR, KEYSPOT); pose(kd, mix(P.lookup, P.lookup, 0, lt, 2)); face(kd, "shocked"); kidProps(S, kd, {broom = "hide"}) end
  keyInGear(S, 0)
  local u = sm(-0.15, dur + 0.15, lt)
  return look(GR + V3(lerp(-17, -15, u), 21, -19.5), GR + V3(1, 9, 2)), 82, 0.001
end, {far = 0.05, focus = 30, focusR = 60})

-- ===================== 820 I pulled the key out and kept it (low angle: a foot on the gear, the yank, the pop, the pocket) =====================
local POP = 39.30
mk(820, "ct_tower", function(lt, dur, S, t)
  H.freezeAll(false)
  local pull = sm(POP - 0.05, POP + 0.12, t)
  local kd = act(S, "Kid")
  local hp = KIDGEAR + V3(0, 4.4, 0)
  if kd then
    H.place(kd, KIDGEAR + V3(0.3, 0, -0.4), KEYSPOT)
    local strain = sin(lt * 30) * 0.03 * (1 - pull)
    local pocket = sm(39.75, 40.2, t)
    local spec = mix(mix(P.yank, P.yank, 0), {neck = {-0.3, 0, 0}, rs = {0.4, 0, 0.1}, re = {1.2, 0, 0}, ls = {0.2, 0, -0.1}}, pocket, lt, 2)
    spec.waist = {(spec.waist and spec.waist[1] or 0) + strain + 0.25 * pull * (1 - pocket), 0, 0}
    pose(kd, spec); face(kd, pocket > 0.5 and "grin1" or (pull > 0.5 and "shocked" or "determined"))
    kidProps(S, kd, {broom = "hide"})
    hp = kd:FindFirstChild("Head") and kd.Head.Position or hp
    local key = act(S, "Key1")
    if key then
      if pull < 1 then keyInGear(S, pull * 0.6)
      elseif pocket < 0.95 then H.hold(kd, "RightHand", key, CF(0, -0.9, 0) * ANG(pi, 0, 0))
      else key:PivotTo(CF(0, -500, 0)) end
    end
  end
  if S._cPop and t >= POP and not S._cPopped then S._cPopped = true; S._cPop:Emit(36) end
  local u = sm(-0.15, dur + 0.15, lt)
  return look(GR + V3(lerp(1.0, 1.4, u), 1.0, lerp(-9.4, -8.6, u)), hp + V3(0.3, 0.6, 1.2)), 62, 0.0015 + 0.02 * (sm(POP, POP + 0.04, t) - sm(POP + 0.04, POP + 0.3, t))
end, {init = function(S)
  local f = H.props()
  local g = K.part(f, "PopAt", V3(0.3, 0.3, 0.3), CF(KEYSPOT + V3(0, 0, -1.4)), C(255, 255, 255)); g.Transparency = 1
  S._cPop = K.emitter(g, "Pop", {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = ColorSequence.new(C(255, 230, 150), C(190, 110, 60)), le = 0.8, li = 0.2, s0 = 0.5, s1 = 0.1, a0 = 0, a1 = 0.4, l0 = 0.4, l1 = 0.8, v0 = 6, v1 = 12, spread = 60, acc = V3(0, -20, 0), dir = Enum.NormalId.Front})
  S._cPopped = false
end, far = 0.2, focus = 6, focusR = 6})

-- ===================== 821 For one second, nothing made a sound (Gate 3 redo: the kid's face. He stands in the gear room holding the golden
-- key, still and wide-eyed, looking up at the gears; warm sunbeam rim light, dust motes hanging, the great wheel soft behind him.
-- A slow push-in from a medium shot to a close-up on his eyes.) =====================
local KID821 = GR + V3(-2, 0, -2.6)
mk(821, "ct_tower2", function(lt, dur, S, t)
  H.freezeAll(true)
  H.pendulum(JAM)
  local kd = act(S, "Kid")
  local KP = GR + V3(-2, 0, -2.6)
  local hp = KP + V3(0, 4.4, 0)
  if kd then
    -- facing the room, his back to the great wheel; head tipped back, looking up at the wheels over him
    H.place(kd, KP, KP + V3(3, 0, -10))
    pose(kd, {neck = {0.75, 0, 0}, waist = {0.06, 0, 0}, rs = {0.4, 0.45, 0}, re = {0.9, 0, 0}, ls = {0.15, 0, -0.12}, le = {0.2, 0, 0}})
    face(kd, "shocked")
    kidProps(S, kd, {broom = "hide"})
    local key = act(S, "Key1"); if key then H.hold(kd, "RightHand", key, CF(0, -0.15, -0.25) * ANG(rad(-45), 0, rad(0))) end
    hp = kd:FindFirstChild("Head") and kd.Head.Position or hp
  end
  -- the rim light rides just behind his head
  if S._cRim then S._cRim.CFrame = CF(hp + V3(1.0, 1.6, 2.4)) end
  local u = sm(-0.15, dur + 0.15, lt)
  local fwd = V3(0, 0, -1)
  local cam = hp + fwd * lerp(5.0, 1.75, u) + V3(1.1 * (1 - u), lerp(-0.35, 0.25, u), 0)
  local aim = (hp + V3(0, -1.0, 0)):Lerp(hp + V3(0, 0.3, 0), u)
  return look(cam, aim), lerp(48, 38, u), 0.0006
end, {init = function(S)
  -- fine dust motes hanging in the backlit air around his head (soft specks, not sparkles), a warm rim light behind his head,
  -- a slanting sunbeam behind him
  local f = H.props()
  local box = K.part(f, "MoteBox", V3(6, 3.6, 2.2), CF(KID821 + V3(0, 4.9, 1.0)), C(255, 255, 255)); box.Transparency = 1
  local me = K.emitter(box, "Motes821", {rate = 0, tex = "rbxasset://textures/particles/smoke_main.dds", col = C(255, 226, 176), s0 = 0.035, s1 = 0.035,
    a0 = 0.1, a1 = 0.3, l0 = 30, l1 = 40, v0 = 0, v1 = 0.05, le = 1, li = 0.1, shape = Enum.ParticleEmitterShape.Box})
  me:Emit(140); me.TimeScale = 0      -- they hang still
  local r = K.part(f, "RimLight", V3(0.2, 0.2, 0.2), CF(KID821 + V3(1.2, 5.8, 1.8)), C(255, 255, 255)); r.Transparency = 1
  K.plight(r, C(255, 196, 120), 3, 4, false)
  S._cRim = r
  local b = K.cyl(f, "SunBeam821", GR + V3(9, 15, 1.2), GR + V3(-6, 0, -1.2), 1.3, C(255, 226, 170), Enum.Material.Neon); b.Transparency = 0.9; b.CastShadow = false
end, far = 0.35, focus = function(lt, dur) return lerp(5.0, 1.75, sm(-0.15, dur + 0.15, lt)) end, focusR = 1.4})

return L
