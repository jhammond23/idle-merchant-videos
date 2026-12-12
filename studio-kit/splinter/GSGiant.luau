-- ReplicatedStorage.GSGiant (Claude, 12-11): PLACEHOLDER hill giant (right size, mossy hill look) until Astra's HillGiant lands.
-- Same idea as HillGiant: G.build(o) -> Model built in one pose. o = {
--   at = CFrame (pelvis on the ground; local -Z = where he faces when seated), sit = 0 lying (a long green hill) .. 1 upright,
--   s = scale, headPitch, headYaw (deg), eyes = 0 shut .. 1 open, sigh = 0..1, kneel = 0..1,
--   rHand = {cf = CFrame (wrist frame: -Z = fingers, -Y = palm), pose = "thumbUp"|"flat"|"cup"|"pinch"|"open"|"fist", thumb = true}
--   lHand = same, trees = 0 on the body .. 1 slid off, splinter = true (sword in the right thumb tip), swords = true (six in the left fingertips) }
-- The right thumb tip is the "stone" (attachment ThumbTip). Parts are anchored; rebuild per pose.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("GSCommon"):Clone())
local G = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local part, ball, cyl, ell = K.part, K.ball, K.cyl, K.ell
local CYLT = Enum.PartType.Cylinder

G.STONE = C(104, 112, 98); G.STONE2 = C(122, 126, 112); G.MOSS = C(70, 116, 50); G.MOSS2 = C(96, 140, 58); G.EARTH = C(110, 84, 58)
G.THUMB = C(150, 144, 132)   -- the "stone": rounder and a little warmer than the cobbles
local FLOW = {C(250, 220, 70), C(250, 250, 240), C(240, 170, 200), C(250, 200, 80)}

-- plain medieval longsword (the splinter): steel blade, dark iron cross-guard, leather grip, round pommel. cf = hilt end up, blade down -Y
function G.sword(par, cf, s, o)
  o = o or {}
  s = s or 1
  local m = K.model(o.name or "Splinter", par)
  local steel, iron = o.steel or C(200, 204, 210), o.guard or C(70, 70, 76)
  local bl = part(m, "Blade", V3(0.7, 11, 0.16) * s, cf * CF(0, -5.5 * s, 0), steel, M.Metal); bl.Reflectance = 0.25
  part(m, "Fuller", V3(0.16, 9.5, 0.18) * s, cf * CF(0, -5 * s, 0), steel:Lerp(C(90, 96, 110), 0.4), M.Metal)
  part(m, "Guard", V3(3.4, 0.36, 0.5) * s, cf * CF(0, 0.18 * s, 0), iron, M.Metal)
  local g = part(m, "Grip", V3(0.42, 2.4, 0.42) * s, cf * CF(0, 1.6 * s, 0), o.grip or C(88, 54, 30), M.Leather)
  for i = 0, 3 do part(m, "Wrap", V3(0.48, 0.14, 0.48) * s, cf * CF(0, (0.7 + i * 0.55) * s, 0) * ANG(0, 0, 0.2), (o.grip or C(88, 54, 30)):Lerp(C(0, 0, 0), 0.25), M.Leather) end
  ball(m, "Pommel", 0.8 * s, (cf * CF(0, 3.0 * s, 0)).Position, o.pommel or iron, M.Metal)
  if o.flag then
    local f = part(m, "Flag", V3(0.08, 1.4, 2.4) * s, cf * CF(0, 2.2 * s, -1.4 * s) * ANG(0.15, 0, 0), o.flag, M.Fabric); f.CastShadow = false
    part(m, "FlagTie", V3(0.6, 0.25, 0.6) * s, cf * CF(0, 2.2 * s, 0), o.flag:Lerp(C(0, 0, 0), 0.3), M.Fabric)
  end
  return m
end

-- a little tree that grows on the giant (and can slide off)
local function gtree(par, pos, s, seed, tilt)
  local rng = Random.new(seed)
  local m = K.model("ShoulderTree", par)
  local up = (tilt or CF()).UpVector
  local base = CF(pos) * (tilt or CF())
  part(m, "Trunk", V3(1.6, 10, 1.6) * s, base * CF(0, 5 * s, 0), C(96, 68, 46), M.Wood)
  for i = 1, 5 do ball(m, "Crown", rng:NextNumber(6, 8.5) * s, (base * CF(rng:NextNumber(-2.8, 2.8) * s, rng:NextNumber(9, 13) * s, rng:NextNumber(-2.8, 2.8) * s)).Position, C(62, 124, 56):Lerp(C(118, 160, 70), rng:NextNumber(0, 0.6)), M.LeafyGrass) end
  return m
end

-- moss + meadow cover on a big ellipsoid: grass cap, flowers, ferns
local function meadow(par, cf, size, seed, n)
  local rng = Random.new(seed)
  for i = 1, n or 10 do
    local u, v = rng:NextNumber(-0.42, 0.42), rng:NextNumber(-0.42, 0.42)
    local p = cf * CF(u * size.X, size.Y * 0.47 * math.sqrt(math.max(0.05, 1 - (u * 2) ^ 2 - (v * 2) ^ 2)), v * size.Z)
    local sc = rng:NextNumber(0.08, 0.16) * math.min(size.X, size.Z)
    ell(par, "Turf", V3(sc * 1.4, sc * 0.35, sc), CF(p.Position) * cf.Rotation * ANG(0, rng:NextNumber(0, 6), 0), G.MOSS2:Lerp(C(140, 170, 70), rng:NextNumber(0, 0.5)), M.Grass)
    if i % 2 == 0 then for k = 1, 3 do ball(par, "Flower", rng:NextNumber(0.9, 1.5), (p * CF(rng:NextNumber(-sc / 2, sc / 2), sc * 0.18, rng:NextNumber(-sc / 2, sc / 2))).Position, FLOW[rng:NextInteger(1, #FLOW)], M.SmoothPlastic) end end
  end
end

-- hand in a wrist frame (origin at the wrist, fingers along -Z, palm toward -Y, thumb toward thumbSide*X)
local CURL = {flat = {0, 0, 0, 0.1}, thumbUp = {1.45, 1.4, 1.2, 0}, cup = {0.55, 0.5, 0.4, 0.4}, pinch = {0.3, 0.5, 0.6, 0.9}, open = {-0.08, 0, 0, -0.2}, fist = {1.5, 1.5, 1.3, 0.9}}
function G.hand(par, wcf, s, side, pose, o)
  o = o or {}
  local thumbSide = (side == "R") and -1 or 1
  local m = K.model(side .. "Hand", par)
  local cv = CURL[pose] or CURL.flat
  local palm = ell(m, "Palm", V3(34, 15, 40) * s, wcf * CF(0, 0, -18 * s), G.STONE, M.Rock)
  ell(m, "PalmPad", V3(30, 8, 30) * s, wcf * CF(0, -5 * s, -20 * s), G.STONE2, M.Rock)
  ell(m, "BackMoss", V3(26, 6, 30) * s, wcf * CF(0, 6.5 * s, -16 * s), G.MOSS, M.Grass)
  ball(m, "Wrist", 24 * s, (wcf * CF(0, 0, 2 * s)).Position, G.STONE, M.Rock)
  local tips = {}
  local fx = {-12.5, -4.2, 4.2, 12.5}
  local fl = {{12, 10, 8}, {13.5, 11, 8.5}, {13, 10.5, 8}, {10.5, 8.5, 7}}
  for f = 1, 4 do
    local x = fx[f] * -thumbSide
    local cf = wcf * CF(x * s, 0, -36 * s) * ANG(0, rad(-x * (pose == "open" and 0.9 or 0.25)), 0)
    local r = (f == 4 and 4.0 or 4.8) * s
    for j = 1, 3 do
      cf = cf * ANG(-cv[1] * (j == 1 and 0.9 or 1.05) / 1.0 * (j == 1 and 0.75 or 0.6), 0, 0)
      local len = fl[f][j] * s
      local a, b = cf.Position, (cf * CF(0, 0, -len)).Position
      cyl(m, "Finger", a, b, r, G.STONE:Lerp(G.STONE2, j * 0.2), M.Rock)
      ball(m, "Knuckle", r * 2.15, a, G.STONE2, M.Rock)
      if j == 1 and f % 2 == 0 then ell(m, "KnuckleMoss", V3(r * 1.8, r * 0.7, r * 1.6), cf * CF(0, r * 0.9, -len * 0.3), G.MOSS, M.Grass) end
      cf = cf * CF(0, 0, -len)
      r = r * 0.92
    end
    ell(m, "Nail", V3(r * 1.7, r * 0.5, r * 1.6), cf * CF(0, r * 0.75, r * 0.9), C(110, 116, 112), M.Rock)
    ball(m, "Tip", r * 2, cf.Position, G.STONE2, M.Rock)
    tips[f] = cf
  end
  -- thumb: from the palm base on the thumb side; pose thumbUp = thumb points out of the fist along +Y
  local tcf
  if pose == "thumbUp" then
    tcf = wcf * CF(thumbSide * 7 * s, 7 * s, -30 * s)   -- out of the top of the fist, along the forearm axis
  else
    tcf = wcf * CF(thumbSide * 16 * s, -2 * s, -12 * s) * ANG(0, rad(-thumbSide * (pose == "open" and 55 or 38)), 0) * ANG(-cv[4] * 0.6, 0, 0)
  end
  local r = 6.2 * s
  for j = 1, 2 do
    local len = (j == 1 and 15 or 11) * s
    local a, b = tcf.Position, (tcf * CF(0, 0, -len)).Position
    cyl(m, "Thumb", a, b, r, G.STONE, M.Rock); ball(m, "ThumbJoint", r * 2.1, a, G.STONE2, M.Rock)
    tcf = tcf * CF(0, 0, -len) * ANG(-cv[4] * 0.5, 0, 0)
    r = r * 0.95
  end
  -- the thumb tip: the "stone" (a rounded warm-grey boulder, a slate nail on the back, faint whorl ridges on the pad)
  local tip = tcf * CF(0, 0, -3 * s)
  local st = ell(m, "ThumbStone", V3(14, 13, 15) * s, tip, G.THUMB, M.Rock)
  local rr = Random.new(4)
  for k = 1, 7 do ell(m, "StoneFacet", V3(rr:NextNumber(5, 8), rr:NextNumber(4, 6), rr:NextNumber(5, 8)) * s, tip * CF(rr:NextNumber(-5, 5) * s, rr:NextNumber(-5, 5) * s, rr:NextNumber(-4, 3) * s) * ANG(rr:NextNumber(0, 3), rr:NextNumber(0, 3), 0), G.THUMB:Lerp(C(128, 124, 116), rr:NextNumber(0, 0.6)), M.Rock) end
  for k = 1, 5 do ell(m, "Lichen", V3(rr:NextNumber(2.5, 4), 0.5, rr:NextNumber(2, 3.5)) * s, tip * CF(rr:NextNumber(-5, 5) * s, rr:NextNumber(-6.4, 6.4) * s, rr:NextNumber(-3, 1) * s) * ANG(rad(90), rr:NextNumber(0, 3), 0), (k % 2 == 0) and C(150, 160, 90) or C(190, 176, 110), M.Grass) end
  ell(m, "ThumbNail", V3(9, 2, 9) * s, tip * CF(0, 5.6 * s, -1.5 * s), C(112, 118, 116), M.Rock)
  for k = 1, 3 do local rr = (2 + k * 1.6) * s; local ring = part(m, "Whorl", V3(0.25, rr * 2, rr * 2), tip * CF(0, -6.2 * s, 0.5 * s) * ANG(0, 0, rad(90)), G.THUMB:Lerp(C(110, 104, 96), 0.35), M.Rock, CYLT); ring.Transparency = 0.2 end
  local att = Instance.new("Attachment"); att.Name = "ThumbTip"; att.Parent = st; att.WorldCFrame = tip * CF(0, 0, -6 * s)
  m:SetAttribute("Tip", (tip * CF(0, 0, -6 * s)).Position)
  m:SetAttribute("TipCF", tip)
  m:SetAttribute("PalmCF", wcf * CF(0, -8 * s, -20 * s))
  for f = 1, 4 do m:SetAttribute("F" .. f, tips[f]) end
  return m, tips, tip
end

-- two-bone arm from shoulder S to wrist target Wt (stretches if out of reach)
local function arm(par, S, Wt, L1, L2, r, bendHint)
  local d = Wt - S; local dist = d.Magnitude
  local k = 1
  if dist > (L1 + L2) * 0.995 then k = dist / ((L1 + L2) * 0.995) end
  local l1, l2 = L1 * k, L2 * k
  local a = math.clamp((l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist), -1, 1)
  local ang = math.acos(a)
  local axis = d:Cross(bendHint); if axis.Magnitude < 1e-3 then axis = d:Cross(V3(0, 1, 0)) end; axis = axis.Unit
  local dir = (CFrame.fromAxisAngle(axis, ang) * d.Unit)
  local E = S + dir * l1
  cyl(par, "UpperArm", S, E, r, G.STONE, M.Rock); ball(par, "Shoulder", r * 2.4, S, G.MOSS, M.Grass)
  ell(par, "ArmMoss", V3(r * 1.6, r * 0.8, l1 * 0.7), CFrame.lookAt((S + E) / 2, E) * CF(0, r * 0.75, 0), G.MOSS, M.Grass)
  ball(par, "Elbow", r * 2.05, E, G.STONE2, M.Rock)
  cyl(par, "Forearm", E, Wt, r * 0.86, G.STONE, M.Rock)
  ell(par, "ForearmMoss", V3(r * 1.3, r * 0.6, (Wt - E).Magnitude * 0.6), CFrame.lookAt((E + Wt) / 2, Wt) * CF(0, r * 0.7, 0), G.MOSS2, M.Grass)
  return E
end

function G.build(o)
  o = o or {}
  local s = o.s or 0.9
  local m = Instance.new("Model"); m.Name = "HillGiant"
  local at = o.at or CF()
  local sit = math.clamp(o.sit or 0, 0, 1); local kn = math.clamp(o.kneel or 0, 0, 1)
  -- pelvis frame
  local hipY = (25 + 70 * kn) * s
  local P = at * CF(0, hipY, 0)
  local th = rad(sit * 90 + kn * 45)          -- torso angle from lying back (0) through upright (90) to bowed forward (135)
  local u = V3(0, sin(th), cos(th))           -- local torso axis
  local nrm = V3(0, cos(th), -sin(th))        -- local chest normal
  local tcf = P * CFrame.fromMatrix(V3(), V3(1, 0, 0), u, -nrm)
  local Body = K.model("Body", m)
  -- belly, chest, shoulders: mossy stone hill
  ell(Body, "Belly", V3(150, 100, 118) * s, tcf * CF(0, 36 * s, 0), G.MOSS, M.Grass)
  ell(Body, "BellyStone", V3(156, 92, 108) * s, tcf * CF(0, 34 * s, 6 * s), G.STONE, M.Rock)
  ell(Body, "Chest", V3(168, 136, 110) * s, tcf * CF(0, 112 * s, 0), G.MOSS, M.Grass)
  ell(Body, "ChestStone", V3(172, 126, 100) * s, tcf * CF(0, 110 * s, 8 * s), G.STONE, M.Rock)
  ell(Body, "Back", V3(150, 150, 70) * s, tcf * CF(0, 104 * s, 30 * s), G.STONE2, M.Rock)
  for _, sx in ipairs({-1, 1}) do ell(Body, "ShoulderMass", V3(70, 64, 74) * s, tcf * CF(sx * 76 * s, 158 * s, 4 * s), G.MOSS, M.Grass) end
  meadow(Body, tcf * CF(0, 112 * s, -2 * s) * ANG(-pi / 2, 0, 0), V3(150, 100, 120) * s, 3, 16)
  meadow(Body, tcf * CF(0, 40 * s, -4 * s) * ANG(-pi / 2, 0, 0), V3(130, 90, 100) * s, 4, 10)
  -- rocky outcrops on the flanks
  local rng = Random.new(7)
  for i = 1, 10 do ell(Body, "Outcrop", V3(rng:NextNumber(18, 34), rng:NextNumber(12, 22), rng:NextNumber(18, 30)) * s, tcf * CF(rng:NextNumber(-80, 80) * s, rng:NextNumber(20, 160) * s, rng:NextNumber(-10, 40) * s) * ANG(rng:NextNumber(0, 3), rng:NextNumber(0, 3), 0), G.STONE2:Lerp(C(110, 110, 100), rng:NextNumber(0, 0.5)), M.Rock) end
  -- the hill blanket: smooth grass mounds that make the sleeping body read as a long green hill (ride up and thin out as he sits)
  local blanket = math.clamp(1 - sit * 1.6 - kn * 2, 0, 1)
  if blanket > 0 then
    local Bk = K.model("Blanket", Body)
    local mounds = {{0, 30, 210, 96, 150}, {0, 110, 220, 110, 160}, {0, 180, 190, 84, 130}}
    for i, md in ipairs(mounds) do ell(Bk, "Mound", V3(md[3], md[4] * blanket + 10, md[5]) * s, tcf * CF(md[1] * s, md[2] * s, -12 * s) * ANG(-pi / 2, 0, 0), G.MOSS2:Lerp(C(110, 156, 70), i * 0.12), M.Grass) end
    for _, sx in ipairs({-1, 1}) do
      ell(Bk, "LegMound", V3(110, 60 * blanket + 8, 250) * s, at * CF(sx * 48 * s, 6 * s, -120 * s), G.MOSS2:Lerp(C(120, 160, 70), 0.3), M.Grass)
      ell(Bk, "FootMound", V3(90, 50 * blanket + 6, 110) * s, at * CF(sx * 46 * s, 4 * s, -225 * s), G.MOSS2, M.Grass)
      ell(Bk, "ArmMound", V3(70, 44 * blanket + 6, 230) * s, tcf * CF(sx * 104 * s, 100 * s, 0) * ANG(-pi / 2, 0, 0), G.MOSS2:Lerp(C(110, 156, 70), 0.2), M.Grass)
    end
    local rr = Random.new(12)
    for i = 1, 16 do ell(Bk, "Rock", V3(rr:NextNumber(10, 22), rr:NextNumber(6, 12), rr:NextNumber(10, 20)) * s, at * CF(rr:NextNumber(-90, 90) * s, rr:NextNumber(10, 60) * s * blanket, rr:NextNumber(-260, 200) * s) * ANG(0, rr:NextNumber(0, 6), 0), G.STONE2, M.Rock) end
  end
  -- legs: seated / lying = extended forward along the ground (crossed when upright); kneel = right foot planted, left knee down
  local Legs = K.model("Legs", m)
  for _, sx in ipairs({-1, 1}) do
    local hip = (P * CF(sx * 40 * s, 0, 0)).Position
    local knee, ankle
    if kn > 0.5 then
      if sx > 0 then knee = (at * CF(sx * 46 * s, 70 * s, -95 * s)).Position; ankle = (at * CF(sx * 46 * s, 12 * s, -100 * s)).Position
      else knee = (at * CF(sx * 44 * s, 12 * s, 20 * s)).Position; ankle = (at * CF(sx * 40 * s, 10 * s, 120 * s)).Position end
    else
      local cross = sit
      knee = (at * CF(sx * (46 + 40 * cross) * s, (30 + 20 * cross) * s, (-118 + 50 * cross) * s)).Position
      ankle = (at * CF(-sx * 30 * cross * s + sx * 46 * (1 - cross) * s, 16 * s, (-226 + 140 * cross) * s)).Position
    end
    cyl(Legs, "Thigh", hip, knee, 30 * s, G.STONE, M.Rock); ell(Legs, "ThighMoss", V3(52, 30, (knee - hip).Magnitude * 0.9) * s / s, CFrame.lookAt((hip + knee) / 2, knee) * CF(0, 18 * s, 0), G.MOSS, M.Grass)
    ball(Legs, "Knee", 58 * s, knee, G.MOSS2, M.Grass)
    cyl(Legs, "Shin", knee, ankle, 24 * s, G.STONE, M.Rock); ell(Legs, "ShinMoss", V3(40, 22, (ankle - knee).Magnitude * 0.85) * s / s, CFrame.lookAt((knee + ankle) / 2, ankle) * CF(0, 14 * s, 0), G.MOSS2, M.Grass)
    ell(Legs, "Foot", V3(40, 30, 62) * s, CF(ankle) * at.Rotation * CF(0, 0, -16 * s), G.STONE, M.Rock)
    meadow(Legs, CFrame.lookAt((hip + knee) / 2, knee) * ANG(0, 0, 0), V3(50, 40, 100) * s, 11 + sx, 5)
  end
  -- head
  local hcf = tcf * CF(0, 196 * s, -10 * s) * ANG(rad(o.headPitch or 0) + (sit < 0.4 and rad(-60) * (1 - sit / 0.4) or 0), rad(o.headYaw or 0), 0)
  if sit < 0.4 and kn == 0 then hcf = tcf * CF(0, 196 * s, -10 * s) * ANG(rad(o.headPitch or 0), rad(o.headYaw or 0), 0) end
  local Hd = K.model("Head", m)
  cyl(Hd, "Neck", (tcf * CF(0, 165 * s, 0)).Position, hcf.Position, 30 * s, G.STONE, M.Rock)
  ell(Hd, "Skull", V3(66, 76, 70) * s, hcf * CF(0, 32 * s, 0), G.STONE, M.Rock)
  ell(Hd, "MossCap", V3(68, 40, 70) * s, hcf * CF(0, 58 * s, 4 * s), G.MOSS, M.Grass)
  meadow(Hd, hcf * CF(0, 56 * s, 4 * s), V3(60, 30, 60) * s, 21, 6)
  for _, sx in ipairs({-1, 1}) do
    ell(Hd, "Brow", V3(26, 9, 14) * s, hcf * CF(sx * 14 * s, 46 * s, -30 * s) * ANG(rad(-10), 0, rad(sx * -12 + (o.brow or 0) * sx * 8)), G.MOSS, M.Grass)
    ell(Hd, "Cheek", V3(22, 18, 16) * s, hcf * CF(sx * 20 * s, 26 * s, -27 * s), G.STONE2, M.Rock)
    ell(Hd, "Ear", V3(8, 18, 12) * s, hcf * CF(sx * 34 * s, 34 * s, 0), G.STONE2, M.Rock)
    local eo = math.clamp(o.eyes or 1, 0, 1)
    local ec = hcf * CF(sx * 14 * s, 37 * s, -31 * s)
    ell(Hd, "EyeWhite", V3(13, 9 * math.max(0.12, eo), 6) * s, ec, C(236, 226, 196), M.SmoothPlastic)
    if eo > 0.15 then
      local ir = part(Hd, "Iris", V3(1, 7.4 * math.min(1, eo + 0.2), 7.4) * s, ec * CF(0, 0, -2.3 * s) * ANG(0, rad(90), 0), C(236, 150, 40), M.Neon, CYLT)
      part(Hd, "Pupil", V3(1.1, 3.6, 3.6) * s, ec * CF(0, 0, -2.6 * s) * ANG(0, rad(90), 0), C(30, 20, 12), M.SmoothPlastic, CYLT)
      ball(Hd, "Glint", 1.4 * s, (ec * CF(sx * 1.4 * s, 1.6 * s, -3.0 * s)).Position, C(255, 255, 255), M.Neon)
    end
    ell(Hd, "Lid", V3(14, 6, 7) * s, ec * CF(0, (4.5 - 4 * (1 - eo)) * s, -0.6 * s), G.STONE2, M.Rock)
  end
  ell(Hd, "Nose", V3(16, 22, 18) * s, hcf * CF(0, 27 * s, -36 * s) * ANG(rad(-12), 0, 0), G.STONE2, M.Rock)
  local jaw = (o.jaw or 0)
  ell(Hd, "Mouth", V3(26, 4 + jaw * 10, 6) * s, hcf * CF(0, 12 * s, -32 * s), C(60, 44, 36), M.SmoothPlastic)
  -- the beard: moss, roots and hanging grass
  for i = 1, 12 do
    local x = (i - 6.5) * 4.2
    local len = (26 + (i % 3) * 8) * s
    local top = hcf * CF(x * s, 10 * s - jaw * 3 * s, -31 * s + math.abs(x) * 0.3 * s)
    ell(Hd, "Beard", V3(7, len, 6) * s / s, top * CF(0, -len / 2, 0) * ANG(rad(-14), 0, rad(x * 0.6)), (i % 4 == 0) and G.EARTH or G.MOSS:Lerp(G.MOSS2, (i % 3) / 3), (i % 4 == 0) and M.Wood or M.Grass)
  end
  -- arms
  local Arms = K.model("Arms", m)
  local SR, SL = (tcf * CF(76 * s, 160 * s, 0)).Position, (tcf * CF(-76 * s, 160 * s, 0)).Position
  local L1, L2 = 118 * s, 108 * s
  local function restHand(side)
    local sx = side == "R" and 1 or -1
    return tcf * CF(sx * 100 * s, 40 * s, -30 * s) * ANG(-pi / 2, 0, 0)
  end
  local out = {m = m}
  for _, side in ipairs({"R", "L"}) do
    local h = (side == "R") and o.rHand or o.lHand
    local wcf = (h and h.cf) or restHand(side)
    local S = side == "R" and SR or SL
    local hint = side == "R" and (tcf.RightVector - tcf.UpVector * 0.3) or (-tcf.RightVector - tcf.UpVector * 0.3)
    arm(Arms, S, wcf.Position, L1, L2, 22 * s, (tcf.UpVector * -1):Cross(hint).Magnitude > 0 and hint or V3(0, 1, 0))
    local hm, tips, tip = G.hand(Arms, wcf, s, side, (h and h.pose) or "flat")
    out[side] = hm
    if side == "R" and o.splinter ~= false then
      local sw = G.sword(m, tip * CF(0, 0, -5.5 * s) * ANG(rad(-90), 0, 0) * ANG(0, 0, rad(o.swordLean or 9)) * CF(0, 4.2, 0), 1.25)
      out.splinter = sw
    end
    if side == "L" and o.swords then
      local hilts = {{C(226, 186, 70), C(226, 186, 70), C(176, 30, 40)}, {C(110, 110, 118), C(70, 70, 76), C(36, 84, 170)}, {C(236, 226, 200), C(214, 204, 180), C(40, 130, 80)},
        {C(190, 120, 60), C(176, 110, 52), C(140, 50, 140)}, {C(40, 40, 44), C(30, 30, 34), C(240, 140, 40)}, {C(216, 220, 228), C(200, 204, 212), C(245, 245, 240)}}
      for f = 1, 4 do
        local tc = tips[f]
        local hl = hilts[f]
        G.sword(m, tc * CF(0, 2 * s, -2 * s) * ANG(rad(-60), 0, 0) * CF(0, 6, 0), 1.25, {name = "Sword" .. f, guard = hl[1], pommel = hl[2], flag = hl[3], grip = hl[2]:Lerp(C(60, 40, 20), 0.5)})
      end
      -- two more: one in the thumb, one between the fingers
      local t = hm:GetAttribute("TipCF")
      G.sword(m, t * CF(0, 4 * s, 0) * ANG(rad(-40), 0, 0) * CF(0, 6, 0), 1.25, {name = "Sword5", guard = hilts[5][1], pommel = hilts[5][2], flag = hilts[5][3]})
      G.sword(m, tips[2]:Lerp(tips[3], 0.5) * CF(0, 6 * s, 4 * s) * ANG(rad(-75), 0, 0) * CF(0, 6, 0), 1.25, {name = "Sword6", guard = hilts[6][1], pommel = hilts[6][2], flag = hilts[6][3]})
    end
  end
  -- shoulder trees (slide off with o.trees)
  local Tr = K.model("ShoulderTrees", m)
  local tr = o.trees or 0
  -- trees grow out of the chest / belly / shoulders along the chest normal (straight up while he lies as the hill)
  local spots = {{-62, 168, -40}, {-24, 150, -52}, {66, 164, -42}, {30, 120, -56}, {-40, 70, -58}, {48, 40, -54}, {-8, 186, -30}}
  local grow = tcf.Rotation * ANG(-pi / 2, 0, 0)
  for i, sp in ipairs(spots) do
    local base = tcf * CF(sp[1] * s, sp[2] * s, sp[3] * s)
    local slide = tr * (20 + i * 9) * s
    local tilt = ANG(rad(tr * (35 + i * 9)), 0, rad((i % 2 == 0 and 1 or -1) * tr * 30))
    local p = (base * CF(0, -slide, 0)).Position + V3(0, -tr * (6 + i * 7) * s, 0)
    gtree(Tr, p, 1.5 * s / 0.9, i * 31, grow * tilt)
  end
  -- attachments
  local function att(name, cf) local a = Instance.new("Attachment"); a.Name = name; local h = Body:FindFirstChild("Chest"); a.Parent = h; a.WorldCFrame = cf end
  att("Mouth", hcf * CF(0, 12 * s, -34 * s)); att("EyeL", hcf * CF(-14 * s, 37 * s, -34 * s)); att("EyeR", hcf * CF(14 * s, 37 * s, -34 * s))
  m:SetAttribute("HeadCF", hcf); m:SetAttribute("TorsoCF", tcf)
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CastShadow = true end end
  m.Parent = o.par or workspace
  out.head = hcf; out.torso = tcf
  return out
end

-- the giant asleep: a long green hill beside the south wall, right arm buried under the road with the thumb tip in the square
G.LIE = CF(K.O.hill + V3(-20, 0, 0)) * ANG(0, rad(90), 0)        -- lying: pelvis here, legs to the west, head to the east
G.SEAT = CF(K.O.sq + V3(-20, 0, 318))                              -- seated: facing north over the wall
function G.stoneCF(rise, yaw, s)
  -- wrist frame with the forearm vertical and the thumb straight up, so the thumb tip (the stone) ends at the square centre,
  -- 'rise' studs higher (0 = buried: ~7 studs of stone showing above the cobbles)
  s = s or 0.9
  local top = 7 + (rise or 0)
  local wy = top - (30 + 26 + 3 + 6.75) * s
  return CF(K.O.sq) * ANG(0, rad(yaw or 0), 0) * CF(7 * s, wy, -7 * s) * ANG(rad(90), 0, 0)
end
return G
