-- ServerStorage.FFStage (Claude, 12-11): Play-mode stages for "FISH FOOD". SeqServer calls G.clear() then G.SHOTS[n]() (n = 601..655).
-- Persistent crowds live in the world (built once in Edit, saved in FF-Bank): workspace.FF.Town (pier + quay) and workspace.FF.Isles (beach).
-- Each stage builds only the principal actors and props into workspace.Stage, unposed (the client shot lib animates them with Motion),
-- and leaves named points as attributes on Stage.Marks for the camera.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("FFCommon"):Clone())
local W = require(RS:WaitForChild("FFWorld"):Clone())
local CA = require(RS:WaitForChild("FFCast"):Clone())
local ST = require(RS:WaitForChild("FFStills"):Clone())
local G = {SHOTS = {}}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, cos, sin = math.rad, math.cos, math.sin
local M = Enum.Material
local O = K.O
G.K, G.W, G.CA, G.ST = K, W, CA, ST

local function stage() return workspace.Stage end
function G.clear()
  local s = workspace:FindFirstChild("Stage"); if s then s:ClearAllChildren() end
  local a = workspace.FF:FindFirstChild("Act"); if a then a:ClearAllChildren() end
  ST.clearExtras()
end
local function marks(t)
  local m = stage():FindFirstChild("Marks") or Instance.new("Configuration"); m.Name = "Marks"; m.Parent = stage()
  for k, v in pairs(t) do m:SetAttribute(k, v) end
  return m
end
G.marks = marks
local function hide(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1; d.CastShadow = false elseif d:IsA("Decal") or d:IsA("Texture") then d.Transparency = 1 elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then d.Enabled = false elseif d:IsA("ParticleEmitter") then d.Enabled = false end end end

-- ===== persistent crowds (Edit) =====
function G.buildTown()
  local root = K.root()
  local old = root:FindFirstChild("Town"); if old then old:Destroy() end
  local T = K.folder("Town", root)
  local rng = Random.new(77)
  local spots = {}
  local tip = O.pierEnd.Z
  -- pier: one row along each rail, a second looser row; densest near the tip
  for _, side in ipairs({-1, 1}) do
    local z = tip - 16.5
    while z > O.quay.Z + 20 do
      local x = 64000 + side * (4.3 + rng:NextNumber(-0.3, 0.3))
      spots[#spots + 1] = {V3(x, 5, z), V3(64000 - side * 30, 5, z + 34)}
      if z > tip - 90 and rng:NextNumber() < 0.55 then spots[#spots + 1] = {V3(64000 + side * (2.7 + rng:NextNumber(-0.2, 0.2)), 5, z - 0.9), V3(64000 - side * 30, 5, z + 40)} end
      z = z - ((z > tip - 90) and rng:NextNumber(1.9, 2.4) or rng:NextNumber(2.6, 4.2))
    end
  end
  -- quay: a deep jittered crowd facing the pier tip
  for row = 0, 4 do
    local z = O.quay.Z + 11 - row * 2.8
    local x = 63946 + rng:NextNumber(0, 1.5)
    while x < 64056 do
      if math.abs(x - 64000) > 7.5 or row > 2 then spots[#spots + 1] = {V3(x + rng:NextNumber(-0.4, 0.4), 6, z + rng:NextNumber(-0.5, 0.5)), V3(64000 + (x - 64000) * 0.3, 6, O.pierEnd.Z)} end
      x = x + rng:NextNumber(2.5, 3.3) + row * 0.25
    end
  end
  local list = CA.townsfolk(T, spots, {seed = 15, prefix = "Town"})
  ST.extraBunting(T)
  return "town " .. #list
end
function G.buildIsles()
  local root = K.root()
  local old = root:FindFirstChild("Isles"); if old then old:Destroy() end
  local I = K.folder("Isles", root)
  local L = O.lagoon
  local rng = Random.new(8)
  local spots = {}
  for i = 1, 900 do
    if #spots >= 190 then break end
    local a = rad(rng:NextNumber(64, 116)); local rr = rng:NextNumber(224, 262)
    local x, z = L.X + cos(a) * rr, L.Z + sin(a) * rr
    local g = W.ground(x, z)
    if g.Y > 0.8 then spots[#spots + 1] = {g, V3(L.X + rng:NextNumber(-60, 60), g.Y, L.Z - 120), (i % 5 == 0) and rng:NextNumber(1.12, 1.3) or rng:NextNumber(0.72, 1.02)} end
  end
  local names = {"TownKidFinn", "TownKidNell", "TownKidBea", "Mira", "Bard", "Farmer", "Merchant", "Grandma", "CaptainMax", "TownKidFinn", "TownKidBea", "TownKidNell"}
  local list = CA.townsfolk(I, spots, {seed = 4, prefix = "Isle", names = names, fisher = false})
  local r2 = Random.new(5)
  for i, m in ipairs(list) do
    CA.ropeBelt(m, ({C(196, 166, 110), C(120, 200, 200), C(240, 150, 120)})[r2:NextInteger(1, 3)])
    if r2:NextNumber() < 0.6 then CA.shellNecklace(m, i) end
    if r2:NextNumber() < 0.5 then CA.headband(m, ({C(30, 150, 170), C(230, 90, 70), C(250, 200, 60), C(120, 80, 170)})[r2:NextInteger(1, 4)]) end
  end
  return "isles " .. #list
end

-- ===== the harbor opening (602-608): the raft sits on the pier-tip boards =====
local R0 = V3(64000, 5.62, -1856)
local DECKTOP = 6.33
G.R0 = R0
local function deckRaft(carve, pos, yaw)
  return W.raft(stage(), CF(pos or R0) * ANG(0, rad(yaw or -90), 0), {name = "HeroRaft", s = 1, carve = carve and {rot = 0} or false})
end
local function sitKid(pos, face, name)
  local kid = CA.heroKid(stage(), pos + V3(0, 0.6, 0), face)
  if name then kid.Name = name end
  kid:PivotTo(kid:GetPivot() + V3(0, -1.6, 0))
  return kid
end
local function son(pos, face)
  local m = CA.captainSon(stage(), pos, face)
  return m
end
local function bigNail(m)
  for _, n in ipairs({"Nail", "NailHead"}) do local x = m:FindFirstChild(n); if x then x:Destroy() end end
  local hand = m:FindFirstChild("RightHand")
  local iron, rust = C(62, 64, 72), C(110, 66, 40)
  local sh = K.part(m, "Nail", V3(0.32, 2.4, 0.32), CF(), iron, M.Metal, Enum.PartType.Cylinder)
  sh.Size = V3(2.4, 0.32, 0.32)
  CA.weld(m, "RightHand", sh, CF(0, -0.45, -0.55) * ANG(rad(70), 0, 0) * ANG(0, 0, rad(90)))
  local hd = K.part(m, "NailHead", V3(0.18, 0.82, 0.82), CF(), iron, M.Metal, Enum.PartType.Cylinder)
  CA.weld(m, "RightHand", hd, CF(0, -0.45, -0.55) * ANG(rad(70), 0, 0) * CF(0, 1.2, 0) * ANG(0, 0, rad(90)))
  local tip = K.part(m, "NailTip", V3(0.34, 0.2, 0.2), CF(), rust, M.Metal)
  CA.weld(m, "RightHand", tip, CF(0, -0.45, -0.55) * ANG(rad(70), 0, 0) * CF(0, -1.2, 0) * ANG(0, 0, rad(90)))
  return sh
end
G.bigNail = bigNail

local function harborOpening(o)
  o = o or {}
  local raft = deckRaft(o.carve)
  local kid = sitKid(V3(R0.X, DECKTOP, R0.Z + 0.6), V3(R0.X, DECKTOP, R0.Z - 20))
  local s = son(V3(R0.X + 4.6, 5, R0.Z - 2.2), V3(R0.X, 5, R0.Z))
  bigNail(s)
  marks({kidHead = kid.Head.Position, sonHead = s.Head.Position, raft = R0})
  return raft, kid, s
end
-- OPENING FIX (12-12 night, trial re-cut): 602 and 603 stay on the grown hero and his serpent (sunny open sea) instead of the harbor wides
local function heroAtSea(at, yaw, pose)
  local hero = G.serpent({name = "HeroSerp", variant = "hero", scale = 1.3, at = at, yaw = yaw, pose = pose, paint = true, rider = "hero"})
  marks({heroHead = hero.Head.Position, p0 = at})
  return hero
end
-- 602: swimming low and fast toward the west, south of the harbor (the camera rides beside it at sea level, the harbor on the horizon)
G.SHOTS[602] = function() heroAtSea(V3(64234, 0, -1490), 90, {rise = 0.22, arc = 0.02, headPitch = -4}) end
-- 603: reared up high off the pier tip: from his shoulder, far below, the packed pier and the tiny raft
G.SHOTS[603] = function()
  harborOpening()
  heroAtSea(V3(64005, 0, -1672), 0, {rise = 0.82, arc = 0.12, headPitch = -10})
end
G.SHOTS[604] = function() harborOpening() end
G.SHOTS[605] = function() harborOpening() end

-- 606: the carving insert. The son kneels at the raft's right side, reaching over; FISH FO + a half-carved O; curls of wood
G.SHOTS[606] = function()
  local raft = deckRaft(false, nil, -90)
  local deck = raft:FindFirstChild("Deck")
  local g, clip = W.carvePartial(deck, 0.45)
  local s = son(V3(R0.X + 3.5, 5, R0.Z + 3.16), V3(R0.X - 0.7, 5, R0.Z + 3.16))
  s:PivotTo(s:GetPivot() + V3(0, -1.25, 0))
  bigNail(s)
  -- curls of wood around the O
  local rng = Random.new(2)
  local ox = (g:GetAttribute("OX") + clip:GetAttribute("W") * 0.5) / 26
  local oy = (g:GetAttribute("OY") + g:GetAttribute("Size") * 0.43) / 26
  -- SurfaceGui Top: canvas x along the part's +X? map canvas (u, v) to world via the deck CFrame (u right, v down = part -Z .. +Z)
  local dcf = deck.CFrame
  local function cw(u, v) return (dcf * CF(-deck.Size.X / 2 + u, deck.Size.Y / 2, -deck.Size.Z / 2 + v)).Position end
  local oc = cw(ox, oy)
  oc = V3(2 * deck.Position.X - oc.X, oc.Y, 2 * deck.Position.Z - oc.Z) + V3(-0.7, 0, 1.96)   -- measured on the frame: the half O
  for i = 1, 26 do
    local cp = oc + V3(rng:NextNumber(-1.3, 1.3), 0.05 + rng:NextNumber(0, 0.08), rng:NextNumber(-1.0, 1.0))
    local sh = K.part(stage(), "Shaving", V3(rng:NextNumber(0.2, 0.42), 0.04, 0.11), CF(cp) * ANG(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6), rng:NextNumber(-0.4, 0.4)), C(232, 204, 160), M.Wood)
    sh.CastShadow = false
  end
  marks({oCentre = oc, deckTop = deck.Position + V3(0, deck.Size.Y / 2, 0), sonHead = s.Head.Position})
end

-- 607: the finished carving, top-down; the kid sits at the near edge looking at it
G.SHOTS[607] = function()
  local raft = deckRaft(true)
  local kid = sitKid(V3(R0.X - 0.6, 5.0, R0.Z + 4.9), V3(R0.X, 5.0, R0.Z - 20))
  marks({raft = R0, kidHead = kid.Head.Position})
end

-- 608 / 632: the kick off the WEST wing of the pier tip; camera low on the boards to the south, the pier crowd behind (north). The mirror pair.
local KR = V3(63992.4, 5.62, -1860.2)     -- raft centre, overhanging the west wing edge (x 63990)
local KD = V3(-1, 0, 0.1).Unit             -- kick direction (west, a touch toward the sea)
local KCAM = V3(63998.6, 6.5, -1856.6)
G.KR = KR
local function kickSplash(at)
  local sp = K.part(stage(), "KickSplash", V3(6, 1, 6), CF(at), C(255, 255, 255), M.SmoothPlastic); sp.Transparency = 1
  K.emitter(sp, "Drops", {rate = 0, col = C(235, 248, 255), s0 = 0.5, s1 = 0.15, a0 = 0.05, a1 = 0.5, l0 = 0.7, l1 = 1.3, v0 = 10, v1 = 22, spread = 35, acc = V3(0, -50, 0), dir = Enum.NormalId.Top, le = 0.3})
  K.emitter(sp, "Mist", {rate = 0, col = C(240, 250, 255), s0 = 2, s1 = 6, a0 = 0.3, a1 = 0.85, l0 = 0.8, l1 = 1.6, v0 = 3, v1 = 8, spread = 60, acc = V3(0, -6, 0), dir = Enum.NormalId.Top})
end
local SONP = V3(63998.1, 5, -1860.4)
-- a few laughers crowding the corner right behind the raft (with the pier crowd behind them)
local function tipLaughers()
  local spots = {}
  for i, q in ipairs({{63994.5, -1865.0}, {63995.2, -1866.0}, {63994.4, -1867.2}, {63993.4, -1864.4}, {63995.6, -1864.4}}) do
    spots[#spots + 1] = {V3(q[1], 5, q[2]), V3(KR.X + 2, 5, KR.Z + 3)}
  end
  CA.townsfolk(stage(), spots, {seed = 31, prefix = "TipFolk"})
end
local KIDP = V3(KR.X + 0.3, DECKTOP, KR.Z + 0.4)
local KIDF = V3(KCAM.X, DECKTOP, KCAM.Z) + V3(2, 0, 4)
G.SHOTS[608] = function()
  local raft = deckRaft(true, KR, -90)
  local kid = sitKid(KIDP, KIDF)
  local s = son(SONP, SONP + KD * 20)
  bigNail(s)
  tipLaughers()
  kickSplash(V3(KR.X, 0.3, KR.Z) + KD * 6)
  marks({raft = KR, kickDir = KD, cam = KCAM, sonHead = s.Head.Position, kidHead = kid.Head.Position})
end
G.SHOTS[632] = function()
  local raft = deckRaft(true, KR, -90)
  local kid = CA.cast("TownKidNell", "LittleKid", KIDP + V3(0, 0.6, 0), KIDF, stage(), {scale = 0.8})
  kid:PivotTo(kid:GetPivot() + V3(0, -1.35, 0))
  local cp = SONP - KD * 0.7
  local cap = CA.captain(stage(), cp, cp + KD * 20)
  tipLaughers()
  kickSplash(V3(KR.X, 0.3, KR.Z) + KD * 6)
  marks({raft = KR, kickDir = KD, cam = KCAM, capHead = cap.Head.Position, kidHead = kid.Head.Position})
end

-- 609: the wall of laughing faces on the quay (persistent crowd only)
G.SHOTS[609] = function() marks({quay = O.quay}) end

-- 610 / 642: the king on the balcony; a foreground row of the street crowd for depth
local KP = V3(63800, 36, -2093)
local function balcony(fgPoses)
  local king = CA.king(stage(), KP, V3(63990, 36, -1900))
  local h = CA.cast("Herald", "Herald", KP + V3(7, 0, -2.5), V3(63990, 36, -1900), stage())
  local camPos = KP + V3(9, 3.2, 16)
  local dir = (KP - camPos); dir = V3(dir.X, 0, dir.Z).Unit
  local side = V3(-dir.Z, 0, dir.X)
  local fg = {}
  for i = 1, 7 do local q = camPos + dir * (5.3 + (i % 2) * 1.2) + side * ((i - 4) * 1.8); fg[#fg + 1] = {V3(q.X, camPos.Y - 8.1 - (i % 3) * 0.35, q.Z), V3(KP.X, 40, KP.Z)} end
  for i = 1, 8 do local q = camPos + dir * 9.6 + side * ((i - 4.5) * 2.2); fg[#fg + 1] = {V3(q.X, camPos.Y - 8.3 - (i % 2) * 0.4, q.Z), V3(KP.X, 40, KP.Z)} end
  CA.townsfolk(stage(), fg, {seed = 12, prefix = "Fg"})
  marks({king = KP, kingHead = king.Head.Position, camPos = camPos})
end
G.SHOTS[610] = function() balcony() end
G.SHOTS[642] = function() balcony() end

-- 611: drifting, time-lapse (open sea, day to sunset)
G.SHOTS[611] = function()
  local P = O.night
  local raft = W.raft(stage(), CF(P.X, 0.4, P.Z), {name = "HeroRaft", s = 1, carve = {rot = 0}})
  local kid = CA.heroKid(stage(), V3(P.X, 1.6, P.Z), V3(P.X, 1.6, P.Z - 10))
  kid:PivotTo(CF(P.X - 0.2, 1.75, P.Z + 0.3) * ANG(rad(-90), rad(15), 0))
  for i = 1, 5 do
    local g = Instance.new("Model"); g.Name = "Gull" .. i; g.Parent = stage()
    local b = K.part(g, "Body", V3(0.7, 0.6, 2.0), CF(P.X, 30, P.Z), C(245, 245, 245), M.SmoothPlastic)
    local wl = K.part(g, "WingL", V3(2.6, 0.12, 0.8), CF(P.X - 1.6, 30, P.Z), C(235, 235, 238), M.SmoothPlastic)
    local wr = K.part(g, "WingR", V3(2.6, 0.12, 0.8), CF(P.X + 1.6, 30, P.Z), C(235, 235, 238), M.SmoothPlastic)
    local tipL = K.part(g, "TipL", V3(0.8, 0.13, 0.7), CF(P.X - 3.2, 30, P.Z), C(40, 40, 44), M.SmoothPlastic)
    local tipR = K.part(g, "TipR", V3(0.8, 0.13, 0.7), CF(P.X + 3.2, 30, P.Z), C(40, 40, 44), M.SmoothPlastic)
    g.PrimaryPart = b
  end
  marks({raft = V3(P.X, 0.4, P.Z)})
end

-- 612 / 613 / 616: the night sea
local function nightLightServer()
  local L = game:GetService("Lighting"); local p = K.PRE.ff_night
  L.ClockTime = p.clock; L.GeographicLatitude = p.lat or 30
  return L:GetMoonDirection()
end
local function nightRaft(o)
  o = o or {}
  local P = O.night
  local raft = W.raft(stage(), CF(P.X, 0.4, P.Z) * ANG(0, rad(o.yaw or 20), 0), {name = "HeroRaft", s = 1, carve = {rot = 0}})
  local kid = CA.heroKid(stage(), V3(P.X, 1.6 + 0.6, P.Z + (o.kz or 0)), o.face or V3(P.X, 1.6, P.Z - 10))
  kid:PivotTo(kid:GetPivot() + V3(0, -1.6, 0))
  local lan = K.part(stage(), "RaftLantern", V3(0.8, 1.2, 0.8), CF(P.X + 1.8, 2.8, P.Z + 1.4), C(255, 196, 100), M.Neon)
  K.plight(lan, C(255, 180, 90), 4, 28)
  local post = K.part(stage(), "LanternPost", V3(0.18, 2.2, 0.18), CF(P.X + 1.8, 1.9, P.Z + 1.4), C(90, 70, 50), M.Wood)
  return raft, kid, lan
end
G.SHOTS[612] = function()
  local P = O.night
  local md = nightLightServer()
  local raft, kid = nightRaft({face = V3(P.X + md.X * 50, 1.6, P.Z + md.Z * 50)})
  -- the moon path: glitter flecks on a band from the raft toward the moon
  local dir = V3(md.X, 0, md.Z).Unit; local side = V3(-dir.Z, 0, dir.X)
  local rng = Random.new(41)
  for i = 1, 1400 do
    local along = rng:NextNumber(-30, 900); local wv = rng:NextNumber(-1, 1); wv = wv * math.abs(wv) * (6 + along * 0.06)
    local pos = V3(P.X, 0.35, P.Z) + dir * along + side * wv
    local s = rng:NextNumber(0.3, 1.6) * (1 + along / 300)
    local f = K.part(stage(), "Glitter", V3(s, 0.08, s * rng:NextNumber(0.2, 0.45)), CF(pos) * ANG(0, math.atan2(side.X, side.Z) + rng:NextNumber(-0.2, 0.2), 0), C(220, 234, 255), M.Neon)
    f.Transparency = rng:NextNumber(0.1, 0.65); f.CastShadow = false
    if i % 200 == 0 then task.wait() end
  end
  marks({raft = V3(P.X, 0.4, P.Z), moonDir = md})
end
G.SHOTS[613] = function()
  local A = stage()
  local info = ST.S.nighttop2(A)
  -- group the shadow (beams rig + bioluminescent specks) so the client can slide it
  local sh = Instance.new("Model"); sh.Name = "Shadow"; sh.Parent = A
  for _, d in ipairs(A:GetChildren()) do
    if d:IsA("BasePart") and (d.Name == "ShadowRig" or d.Name == "Biolum") then d.Parent = sh end
  end
  marks({camCF = info.cam, camV = info.V, raft = V3(O.night.X, 0.4, O.night.Z)})
  -- nighttop2 built a kid + raft with Edit poses: re-make the kid unposed
  local k = A:FindFirstChild("HeroKid"); if k then k:Destroy() end
  local P = O.night
  local kid = CA.heroKid(A, V3(P.X, 1.6 + 0.6, P.Z), V3(P.X + 10, 1.6, P.Z - 10)); kid:PivotTo(kid:GetPivot() + V3(0, -1.6, 0))
end
G.SHOTS[616] = function()
  local P = O.night
  nightLightServer()
  local raft, kid = nightRaft({yaw = 0, kz = -1.6, face = V3(P.X, 1.6, P.Z + 20)})
  -- the eye's glow under the water in front of the raft
  local glow = K.part(stage(), "EyeGlow", V3(0.2, 34, 34), CF(P.X, -2.5, P.Z + 16) * ANG(0, 0, rad(90)), C(255, 176, 40), M.Neon, Enum.PartType.Cylinder)
  glow.Transparency = 0.35; glow.CastShadow = false
  local core = K.part(stage(), "EyeCore", V3(0.2, 14, 14), CF(P.X, -2.4, P.Z + 16) * ANG(0, 0, rad(90)), C(255, 220, 120), M.Neon, Enum.PartType.Cylinder)
  core.Transparency = 0.2; core.CastShadow = false
  local lp = K.part(stage(), "GoldUp", V3(1, 1, 1), CF(P.X, 0.2, P.Z + 3.2), C(0, 0, 0), M.SmoothPlastic); lp.Transparency = 1
  local l = Instance.new("SpotLight"); l.Face = Enum.NormalId.Top; l.Angle = 100; l.Brightness = 0; l.Range = 16; l.Color = C(255, 150, 40); l.Shadows = false; l.Parent = lp
  marks({kidHead = kid.Head.Position, raft = V3(P.X, 0.4, P.Z)})
end

-- 621 / 622 / 624 / 625: the island at dawn
G.SHOTS[621] = function() marks({lagoon = O.lagoon}) end
G.SHOTS[622] = function()
  local L = O.lagoon
  local rng = Random.new(22)
  local names = {"TownKidBea", "Grandma", "TownKidFinn", "Mira", "Farmer", "TownKidNell", "CaptainMax", "Bard", "TownKidFinn", "Merchant", "Baker", "TownKidBea", "Blacksmith", "TownKidNell", "Mira", "Farmer"}
  local scales = {0.72, 1.18, 0.8, 1.02, 1.22, 0.76, 1.12, 1.0, 0.86, 1.15, 0.94, 0.7, 1.2, 0.84, 1.0, 1.1}
  local pts = {}
  for i = 1, 16 do
    local a = rad(80 + i * 1.25); local rr = 247 + rng:NextNumber(-0.6, 0.6) + (i % 2) * 1.4
    local g = W.ground(L.X + cos(a) * rr, L.Z + sin(a) * rr)
    local m = CA.cast(names[i], "Line" .. i, g, V3(L.X + cos(a) * 150, g.Y, L.Z + sin(a) * 150), stage(), {scale = scales[i]})
    CA.ropeBelt(m, ({C(196, 166, 110), C(120, 200, 200), C(240, 150, 120)})[i % 3 + 1])
    if i % 2 == 0 then CA.shellNecklace(m, i) end
    if i % 3 == 0 then CA.headband(m, ({C(30, 150, 170), C(230, 90, 70), C(250, 200, 60)})[i % 3 + 1]) end
    m:SetAttribute("Seed", i * 0.7)
    pts[#pts + 1] = g
  end
  marks({first = pts[1], last = pts[#pts], mid = pts[8]})
end
G.SHOTS[624] = function()
  local L = O.lagoon
  local rng = Random.new(13)
  local kids = {}
  for i = 1, 16 do
    local aa = rad(88.2 + i * 1.45 + rng:NextNumber(-0.25, 0.25)); local rr = 257 + rng:NextNumber(-1.5, 1.5)
    local x, z = L.X + cos(aa) * rr, L.Z + sin(aa) * rr
    local face = (i % 3 == 0) and V3(L.X + cos(aa) * 300, 0, L.Z + sin(aa) * 300) or V3(L.X + cos(aa - 0.06) * 240, 0, L.Z + sin(aa - 0.06) * 240)
    kids[#kids + 1] = {W.ground(x, z), face, (i % 4 == 0) and rng:NextNumber(1.1, 1.25) or rng:NextNumber(0.72, 1.0)}
  end
  local list = CA.townsfolk(stage(), kids, {seed = 19, prefix = "Fence", names = {"TownKidFinn", "TownKidNell", "TownKidBea", "Mira", "Bard", "Farmer", "Merchant", "Grandma"}, fisher = false})
  for i, m in ipairs(list) do CA.ropeBelt(m); if i % 2 == 0 then CA.shellNecklace(m, i) end end
  local a0, a1 = rad(85), rad(99)
  marks({p = W.ground(L.X + cos(a0) * 243, L.Z + sin(a0) * 243), q = W.ground(L.X + cos(a1) * 268, L.Z + sin(a1) * 268)})
end
G.SHOTS[625] = function()
  local L = O.lagoon
  marks({p = W.ground(L.X + cos(rad(89)) * 249, L.Z + sin(rad(89)) * 249), p2 = W.ground(L.X + cos(rad(90.6)) * 249.5, L.Z + sin(rad(90.6)) * 249.5), q = W.ground(L.X + cos(rad(97)) * 270, L.Z + sin(rad(97)) * 270)})
end

-- 633 / 634: the new weakest kid drifts out; the king laughs again on the balcony behind
local function newKidRaft(pos)
  local raft = W.raft(stage(), CF(pos) * ANG(0, rad(-90), 0), {name = "KidRaft", s = 0.85, carve = {rot = 0}})
  local kid = CA.cast("TownKidNell", "LittleKid", pos + V3(0, 1.0 + 0.6, 0), pos + V3(0, 0, 20), stage(), {scale = 0.8})
  CA.patches(kid, 11)
  kid:PivotTo(kid:GetPivot() + V3(0, -1.35, 0))
  return raft, kid
end
G.SHOTS[633] = function()
  local RP = V3(63993, 0.4, -1842)
  local raft, kid = newKidRaft(RP)
  local king = CA.king(stage(), KP, V3(63990, 36, -1900))
  local h = CA.cast("Herald", "Herald", KP + V3(7, 0, -2.5), V3(63990, 36, -1900), stage())
  local cap = CA.captain(stage(), V3(63996, 5, -1853), V3(63993, 5, -1830))
  marks({raft = RP, king = KP, kingHead = king.Head.Position, camPos = KP + V3(9, 3.2, 16)})
end
G.SHOTS[634] = function()
  local RP = V3(63991, 0.4, -1832)
  local raft, kid = newKidRaft(RP)
  local cap = CA.captain(stage(), V3(63996, 5, -1853), V3(63991, 5, -1830))
  -- three ripple rings, each a loop of thin foam segments the client spreads out
  for r = 1, 3 do for k = 1, 36 do
    local sg = K.part(stage(), "Rip" .. r .. "_" .. k, V3(0.9, 0.08, 0.35), CF(RP.X, -5, RP.Z), C(240, 248, 255), M.SmoothPlastic)
    sg.Transparency = 1; sg.CastShadow = false
  end end
  marks({raft = RP})
end

-- 638: the captain close-up (pale, pointing up at the hero, mouth moving)
G.SHOTS[638] = function()
  local z1 = O.pierEnd.Z
  local cap = CA.captain(stage(), V3(64000, 5, z1 - 4), V3(64020, 5, z1 + 30))
  CA.pale(cap, 0.45)
  local head = cap.Head.Position
  local spray = K.part(stage(), "Spray", V3(30, 1, 30), CF(head + V3(10, 22, 18)), C(255, 255, 255), M.SmoothPlastic); spray.Transparency = 1
  K.emitter(spray, "Drops", {rate = 80, col = C(230, 245, 255), s0 = 0.3, s1 = 0.18, a0 = 0.1, a1 = 0.4, l0 = 2, l1 = 3, v0 = 1, v1 = 3, spread = 20, acc = V3(0, -30, 0), dir = Enum.NormalId.Bottom, shape = Enum.ParticleEmitterShape.Box, le = 0.4})
  marks({capHead = head, hero = V3(64030, 60, z1 + 40)})
end

-- 639 / 640: the grown hero high on his serpent's head (the serpent itself is out of frame and hidden until Astra's module arrives)
local function heroHigh()
  local tip = O.pierEnd
  local m, hero, top = ST.serp(stage(), "hero", V3(64030, 0, tip.Z + 40), 10, 1, {rise = 0.55, arc = 0.2, rider = "hero", pose = "calm", face = V3(64000, 40, tip.Z - 200), splash = false})
  if m and not game:GetService("ReplicatedStorage"):FindFirstChild("Serpents") then hide(m) end
  hero.Name = "HeroOld"
  -- unposed: re-place standing on the spot
  CA.place(hero, top, V3(64000, top.Y, tip.Z - 200))
  marks({heroHead = hero.Head.Position, top = top, look = V3(64000, top.Y, tip.Z - 200)})
  return hero
end
G.SHOTS[639] = heroHigh
G.SHOTS[640] = heroHigh


-- =====================================================================================
-- GATE 2: the serpents (Astra's ReplicatedStorage.Serpents). Built here on the server; the client shot lib poses them every frame.
-- =====================================================================================
local SV = RS:FindFirstChild("Serpents") and require(RS.Serpents:Clone()) or nil
G.SV = SV
local T = workspace.Terrain
local TEX = "rbxasset://fishfoodserpents/"
local RIDERS = {"TownKidFinn", "TownKidNell", "TownKidBea", "Mira", "Bard", "Farmer", "Merchant", "Grandma", "CaptainMax"}
G.RIDERS = RIDERS
-- o = {name, variant, scale, at, yaw, roll, pose, paint, rider = "hero" | "old" | castName, rs}
function G.serpent(o)
  local m = SV.build(o.variant, o.scale or 1)
  m.Name = o.name
  m:PivotTo(CF(o.at) * ANG(0, rad(o.yaw or 0), 0) * ANG(0, 0, rad(o.roll or 0)))
  m.Parent = stage()
  local p = {waterY = 0}; for k, v in pairs(o.pose or {}) do p[k] = v end
  SV.pose(m, p)
  if o.paint then SV.setPaint(m, true) end
  if o.rider then G.rider(m, o.rider, o.rs, o.seed) end
  return m
end
local function yawFrame(spot)
  local w = spot.WorldCFrame; local l = V3(w.LookVector.X, 0, w.LookVector.Z)
  if l.Magnitude < 0.05 then l = V3(0, 0, -1) end
  return CFrame.lookAt(w.Position, w.Position + l.Unit)
end
G.yawFrame = yawFrame
function G.rider(m, who, rs, seed)
  local old = m:GetAttribute("Rider"); if old then local r0 = stage():FindFirstChild(old); if r0 then r0:Destroy() end end
  local F = yawFrame(m.Head.RiderSpot)
  local top, face = F.Position, F.Position + F.LookVector * 10
  local r
  if who == "hero" then r = CA.heroOld(stage(), top, face)
  elseif who == "kid" then r = CA.heroKid(stage(), top, face)
  elseif who == "old" then
    r = CA.oldRider(stage(), top, face)
    -- the first exile: a gnarled staff planted at his right hand, his banner planted at his left (both move with him)
    local R, Fw = F.RightVector, F.LookVector
    local sp = top + R * 1.25 + Fw * 0.9
    K.part(r, "Staff", V3(0.32, 6.6, 0.32), CF(sp + V3(0, 3.3, 0)), C(104, 76, 50), M.Wood)
    K.part(r, "StaffKnot", V3(0.6, 0.6, 0.6), CF(sp + V3(0, 6.6, 0)), C(92, 66, 44), M.Wood, Enum.PartType.Ball)
    local bp = top - R * 1.9 + Fw * 0.2
    K.part(r, "BannerPole", V3(0.28, 12, 0.28), CF(bp + V3(0, 6, 0)), C(120, 90, 60), M.Wood)
    K.part(r, "BannerTop", V3(0.5, 0.5, 0.5), CF(bp + V3(0, 12.1, 0)), C(236, 190, 70), M.Metal, Enum.PartType.Ball)
    local flag = K.part(r, "Banner", V3(4.6, 2.8, 0.08), (F - F.Position) + bp + V3(0, 10.4, 0) - R * 2.3, C(226, 220, 204), M.Fabric)
    local st = K.part(r, "BannerStripe", V3(4.6, 0.5, 0.09), (F - F.Position) + bp + V3(0, 10.8, 0) - R * 2.3, C(228, 96, 74), M.Fabric)
    -- a long white beard that reads from a distance, and a warm key light that travels with him
    local hd = r:FindFirstChild("Head")
    if hd then
      local hs = hd.Size
      local bd = CA.ell(r, "LongBeard", V3(hs.X * 0.78, hs.Y * 1.15, hs.Z * 0.5), C(214, 214, 208), M.Fabric)
      CA.weld(r, "Head", bd, CF(0, -hs.Y * 0.62, -hs.Z * 0.36))
      local mo = CA.ell(r, "Moustache", V3(hs.X * 0.62, hs.Y * 0.16, hs.Z * 0.22), C(214, 214, 208), M.Fabric)
      CA.weld(r, "Head", mo, CF(0, -hs.Y * 0.16, -hs.Z * 0.5))
    end
    local kl = K.part(r, "KeyLight", V3(0.2, 0.2, 0.2), CF(top + Fw * 5 + R * -2 + V3(0, 6.5, 0)), C(0, 0, 0), M.SmoothPlastic); kl.Transparency = 1
    K.plight(kl, C(255, 226, 180), 1.0, 14)
  else
    r = CA.cast(who, "Rider", top, face, stage(), {scale = rs or 1})
    CA.ropeBelt(r); CA.shellNecklace(r, seed or 1)
  end
  r.Name = m.Name .. "_Rider"
  r:SetAttribute("Seed", (seed or 1) * 0.37)
  m:SetAttribute("Rider", r.Name)
  return r
end
-- rotate a whole serpent about one of its head attachments so that attachment's look vector points along dir
function G.aim(m, attName, dir)
  local a = m.Head:FindFirstChild(attName); if not a then return end
  local n = a.WorldCFrame.LookVector; local d = dir.Unit
  local ax = n:Cross(d)
  if ax.Magnitude < 1e-4 then return end
  local ang = math.acos(math.clamp(n:Dot(d), -1, 1))
  local E = a.WorldPosition
  local R = CF(E) * CFrame.fromAxisAngle(ax.Unit, ang) * CF(-E)
  m:PivotTo(R * m:GetPivot())
  local r = m:GetAttribute("Rider") and stage():FindFirstChild(m:GetAttribute("Rider"))
  if r then r:PivotTo(R * r:GetPivot()) end
end
-- move a serpent so one head attachment lands on a world point
function G.put(m, attName, target)
  local a = m.Head:FindFirstChild(attName); local d = target - a.WorldPosition
  m:PivotTo(m:GetPivot() + d)
  local r = m:GetAttribute("Rider") and stage():FindFirstChild(m:GetAttribute("Rider"))
  if r then r:PivotTo(r:GetPivot() + d) end
end
-- story-timed spray (emitters at Rate 0, slowed by the director with the rest of the stage; the client Emits on cue)
function G.spray(name, pos, s, o)
  o = o or {}
  local p = K.part(stage(), name, V3(s * 6, 1, s * 6), CF(pos), C(255, 255, 255), M.SmoothPlastic); p.Transparency = 1
  K.emitter(p, "Drops", {tex = TEX .. "spray-bead.png", rate = 0, col = C(240, 252, 255), s0 = 0.5 * s, s1 = 0.12 * s, a0 = 0, a1 = 0.35, l0 = 0.8, l1 = 1.6, v0 = 9 * s, v1 = 22 * s, spread = o.spread or 30, acc = V3(0, -26 * s, 0), dir = Enum.NormalId.Top, le = 0.25, shape = Enum.ParticleEmitterShape.Box})
  K.emitter(p, "Mist", {rate = 0, col = C(236, 246, 250), s0 = 3 * s, s1 = 9 * s, a0 = 0.25, a1 = 0.8, l0 = 1.2, l1 = 2.4, v0 = 3 * s, v1 = 8 * s, spread = 50, acc = V3(0, -2 * s, 0), dir = Enum.NormalId.Top, shape = Enum.ParticleEmitterShape.Box})
  local ring = K.part(stage(), name .. "Foam", V3(s * 14, 0.06, s * 14), CF(pos.X, (o.waterY or 0) + 0.15, pos.Z), C(255, 255, 255), M.SmoothPlastic); ring.Transparency = 1; ring.CastShadow = false
  local fd = Instance.new("Decal"); fd.Name = "Foam"; fd.Face = Enum.NormalId.Top; fd.Texture = TEX .. "foam.png"; fd.Transparency = 1; fd.Parent = ring
  return p
end
-- a cascade emitter (water pouring off the body); the client moves it onto a link and drives its Rate
function G.cascade(name, s)
  local p = K.part(stage(), name, V3(s * 8, s * 2, s * 8), CF(0, -500, 0), C(255, 255, 255), M.SmoothPlastic); p.Transparency = 1
  K.emitter(p, "Fall", {tex = TEX .. "spray-bead.png", rate = 0, col = C(235, 250, 255), s0 = 0.55 * s, s1 = 0.2 * s, a0 = 0.05, a1 = 0.4, l0 = 1.2, l1 = 2.2, v0 = 1 * s, v1 = 4 * s, spread = 60, acc = V3(0, -30 * s, 0), dir = Enum.NormalId.Bottom, le = 0.2, shape = Enum.ParticleEmitterShape.Box})
  K.emitter(p, "Sheet", {rate = 0, col = C(230, 244, 250), s0 = 2 * s, s1 = 5 * s, a0 = 0.35, a1 = 0.85, l0 = 1, l1 = 1.8, v0 = 1 * s, v1 = 3 * s, spread = 30, acc = V3(0, -22 * s, 0), dir = Enum.NormalId.Bottom, shape = Enum.ParticleEmitterShape.Box})
  return p
end
local function extraWater(cf, size)
  T:FillBlock(cf, size, M.Water)
  table.insert(_G.FFEXTRAS, {cf, size})
end
local function extraBall(c, r)
  T:FillBall(c, r, M.Water)
  local top = c.Y + r
  if top > 0 then table.insert(_G.FFEXTRAS, {CF(c.X, top / 2 + 0.01, c.Z), V3(r * 2 + 8, top + 0.02, r * 2 + 8)}) end
end
G.extraWater, G.extraBall = extraWater, extraBall
local ARMY = {"emerald", "teal", "coral", "gold", "pearl", "royal"}

-- ---------- 601: FRAME 0. The grown hero on his sapphire serpent; behind him the army rises out of a wall of sea ----------
G.SHOTS[601] = function()
  local H0 = V3(64000, 0, -1250)
  local hero = G.serpent({name = "HeroSerp", variant = "hero", scale = 1.3, at = H0, yaw = 0, pose = {rise = 0.82, arc = 0.12, headPitch = -6}, paint = true, rider = "hero"})
  local rng = Random.new(3)
  local n, nf = 0, 0
  for row = 0, 7 do
    local z = -1170 + row * 95
    local cnt = 6 + row * 2
    for k = 1, cnt do
      local x = 64000 + (k - (cnt + 1) / 2) * ((700 + row * 90) / cnt) + rng:NextNumber(-18, 18)
      if not (row <= 1 and math.abs(x - 64000) < 70) then
        local lod = row >= 2
        n = n + 1
        local ride = (not lod) and rng:NextNumber() < 0.7
        G.serpent({name = "Army" .. n, variant = ARMY[rng:NextInteger(1, #ARMY)] .. (lod and "_lod" or ""), scale = rng:NextNumber(1.8, 2.3) + row * 0.2, at = V3(x, 0, z + rng:NextNumber(-25, 25)),
          yaw = rng:NextNumber(-20, 20), pose = {rise = rng:NextNumber(0.62, 1), arc = rng:NextNumber(-0.25, 0.55), twist = rng:NextNumber(-0.6, 0.6), swim = rng:NextNumber(0, 6)}, paint = true,
          rider = ride and RIDERS[rng:NextInteger(1, #RIDERS)] or nil, seed = n})
        if not lod then nf = nf + 1 end
      end
      if n % 10 == 0 then task.wait() end
    end
  end
  -- the wall of sea along the horizon, with a spray line on top
  extraWater(CF(64000, 26, -330), V3(2600, 52, 90))
  for x = 62900, 65100, 200 do G.spray("WallSpray" .. x, V3(x, 52, -330), 6) end
  marks({heroHead = hero.Head.Position, army = n, full = nf})
end

-- ---------- 615 / 617: the eye under the raft (the night serpent is the hero's, shown huge: its eye is bigger than the raft) ----------
local NIGHT_S = 6
local function nightEye(kind)
  local P = O.night
  nightLightServer()
  local raft, kid = nightRaft({face = V3(P.X + 10, 1.6, P.Z + 10)})
  -- the root stays level (the body is ~1,200 studs long: tilting it would lift the tail out of the sea); roll about the long axis turns the eye up for the top-down
  local m = G.serpent({name = "NightSerp", variant = "hero", scale = (kind == 617) and 9 or NIGHT_S, at = V3(P.X, -60, P.Z + 60), yaw = (kind == 615) and 150 or 200, roll = (kind == 617) and 80 or 0,
    pose = {rise = 0, arc = 0.1, swim = 0.6, blink = (kind == 615) and 1 or 0, waterY = (kind == 615) and -900 or 0}})
  local E = (kind == 615) and V3(P.X + 4, -24, P.Z + 6) or V3(P.X + 0.5, -11, P.Z + 0.8)
  G.put(m, "EyeR", E)
  local n = m.Head.EyeR.WorldCFrame.LookVector
  if kind == 617 then
    local ang = math.deg(math.acos(math.clamp(n:Dot(V3(0, 1, 0)), -1, 1)))
    if ang > 3 and ang < 35 then G.aim(m, "EyeR", V3(0, 1, 0)); G.put(m, "EyeR", E) end
  end
  SV.pose(m, {})
  n = m.Head.EyeR.WorldCFrame.LookVector
  local camPos = E + V3(n.X, 0, n.Z).Unit * 34 + V3(0, -14, 0)
  -- the eye's own golden glow (driven by the client as the lid opens) and a cool moon key from above
  local gl = K.part(stage(), "EyeGlowL", V3(1, 1, 1), CF(E + n * 5), C(0, 0, 0), M.SmoothPlastic); gl.Transparency = 1
  K.plight(gl, C(255, 196, 70), 0, 34)
  local key = K.part(stage(), "MoonKey", V3(1, 1, 1), CF(m.Head.Position + V3(0, 40, 0)), C(0, 0, 0), M.SmoothPlastic); key.Transparency = 1
  local sl = Instance.new("SpotLight"); sl.Face = Enum.NormalId.Bottom; sl.Angle = 80; sl.Range = 110; sl.Brightness = (kind == 615) and 2.2 or 0.6; sl.Color = C(150, 190, 255); sl.Shadows = false; sl.Parent = key
  if kind == 615 then
    local rp = V3(P.X, 0, P.Z); local dir = (rp - camPos).Unit
    local moon = K.part(stage(), "FakeMoon", V3(300, 300, 300), CF(rp + dir * 2400), C(220, 236, 255), M.Neon, Enum.PartType.Ball); moon.CastShadow = false
    local halo = K.part(stage(), "MoonHalo", V3(640, 640, 640), CF(rp + dir * 2500), C(110, 150, 220), M.Neon, Enum.PartType.Ball); halo.Transparency = 0.8; halo.CastShadow = false
    local rig = K.part(stage(), "RayRig", V3(1, 1, 1), CF(rp), C(0, 0, 0), M.SmoothPlastic); rig.Transparency = 1
    local rng = Random.new(9)
    for i = 1, 9 do
      local top = rp + V3(rng:NextNumber(-30, 30), -0.5, rng:NextNumber(-30, 30))
      local a0 = Instance.new("Attachment"); a0.WorldPosition = top; a0.Parent = rig
      local a1 = Instance.new("Attachment"); a1.WorldPosition = top + V3(-dir.X * 30, -110, -dir.Z * 30); a1.Parent = rig
      local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 1
      b.Width0 = rng:NextNumber(2, 6); b.Width1 = rng:NextNumber(8, 16); b.LightEmission = 1; b.LightInfluence = 0
      b.Color = ColorSequence.new(C(170, 205, 255)); b.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 1)})
      b.Parent = rig
    end
    for i = 1, 3 do G.spray("Bubbles" .. i, E + V3(rng:NextNumber(-8, 8), 4, rng:NextNumber(-8, 8)), 0.5) end
  end
  marks({eye = E, eyeN = n, cam = camPos, raft = V3(P.X, 0.4, P.Z), kidHead = kid.Head.Position})
end
G.SHOTS[615] = function() nightEye(615) end
G.SHOTS[617] = function() nightEye(617) end

-- ---------- 635: the eruption. It bows over the dock at the end; the raft sits where its snout breaks the surface ----------
local function lerp(a, b, x) return a + (b - a) * x end
local function sm(a, b, t) local x = math.clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
function G.eruptPose(t)
  local x = math.clamp((t - 53.85) / 2.6, 0, 1)
  local rise = (t <= 53.85) and 0 or 0.62 * (1 - (1 - x) ^ 3.2)
  return {rise = rise, swim = 0.2 + t * 0.35, headPitch = lerp(26, -6, sm(54.2, 55.9, t)), arc = 0.1 + 0.65 * sm(54.5, 56.0, t), headYaw = -6, twist = 0.15 * sm(54.5, 56, t)}
end
G.SHOTS[635] = function()
  local m = G.serpent({name = "HeroSerp", variant = "hero", scale = 1.8, at = V3(64000, 0, -1700), yaw = 8, pose = G.eruptPose(56.4), rider = "hero"})
  local h = m.Head
  local function snout() return (h.CFrame * CF(0, h.Size.Y * 0.28, -h.Size.Z * 0.32)).Position end
  -- the head ends bowing over the water just off the pier tip
  local sp = snout()
  G.put(m, "RiderSpot", m.Head.RiderSpot.WorldPosition + V3(63999 - sp.X, 0, -1824 - sp.Z))
  -- where the snout first breaks the surface: the kid's raft waits there
  local at = V3(63991, 0.4, -1832)
  for t = 53.85, 56.2, 0.02 do SV.pose(m, G.eruptPose(t)); local q = snout(); if q.Y > 0.3 then at = V3(q.X, 0.4, q.Z); break end end
  local raft, kid = newKidRaft(at)
  SV.pose(m, G.eruptPose(53.0))
  G.spray("Erupt", V3(at.X, 0.2, at.Z), 2.2, {spread = 25})
  for i = 1, 8 do G.cascade("Fall" .. i, 1.2) end
  marks({raft = at})
end

-- ---------- 641: the whole sea stands up behind the hero ----------
G.SHOTS[641] = function()
  local hero = G.serpent({name = "HeroSerp", variant = "hero", scale = 1.3, at = V3(64018, 0, -1770), yaw = -8, pose = {rise = 0.5, arc = 0.45, headPitch = -14, headYaw = 8}, paint = true, rider = "hero"})
  G.put(hero, "RiderSpot", V3(63983, 31, -1806))
  local rng = Random.new(41)
  local n = 0
  for row = 0, 9 do
    local z = -1480 + row * 75 + rng:NextNumber(-10, 10)
    local cnt = 7 + row * 2
    for k = 1, cnt do
      local x = 64000 + (k - (cnt + 1) / 2) * ((760 + row * 120) / cnt) + rng:NextNumber(-20, 20)
      local lod = row >= 2
      n = n + 1
      local ride = (not lod) and rng:NextNumber() < 0.6
      local m = G.serpent({name = "Army" .. n, variant = ARMY[rng:NextInteger(1, #ARMY)] .. (lod and "_lod" or ""), scale = rng:NextNumber(2.3, 2.9) + row * 0.22, at = V3(x, 0, z),
        yaw = rng:NextNumber(-25, 25), pose = {rise = 0, arc = 0, twist = 0}, paint = true, rider = ride and RIDERS[rng:NextInteger(1, #RIDERS)] or nil, seed = n})
      m:SetAttribute("Row", row)
      if n % 10 == 0 then task.wait() end
    end
  end
  for x = 63300, 64700, 100 do G.spray("WallSpray" .. x, V3(x, 0.2, -1490 + rng:NextNumber(-20, 20)), 5) end
  for x = 63100, 64900, 180 do G.spray("BackSpray" .. x, V3(x, 0.2, -900 + rng:NextNumber(-30, 30)), 6) end
  marks({heroHead = hero.Head.Position, army = n})
end

-- ---------- 653-655: the first exile's colossal rises beside the island ----------
-- The colossal holds one tall pose (rise .86); the client lifts the whole creature out of the deep (root Y), so the head comes up inside the
-- water mountain first, then the neck pours up out of the sea. Head xz sits east of the island so both read from our side.
local COLS = 2.0
local CHEAD = V3(64650, 0, 1380)
local function colossalSet(o)
  o = o or {}
  local col = G.serpent({name = "Colossal", variant = "colossal", scale = COLS, at = V3(65400, 0, 2700), yaw = 36, pose = {rise = 0.72, arc = 0.5, twist = 0.25, headPitch = -16, swim = 0.2, blink = 1, eyeGlow = 0.1}, rider = "old"})
  local hp = col.Head.Position
  G.put(col, "RiderSpot", col.Head.RiderSpot.WorldPosition + V3(CHEAD.X - hp.X, 0, CHEAD.Z - hp.Z))
  SV.pose(col, {})
  local eyeFull = col.Head.Eye.WorldPosition
  local D0 = col.Head.Position.Y + 600
  G.put(col, "RiderSpot", col.Head.RiderSpot.WorldPosition + V3(0, -D0, 0))
  SV.pose(col, {})
  -- the water mountain over the head
  if not o.grow then extraBall(V3(CHEAD.X, -230, CHEAD.Z), 380)
  else
    -- 652/653: the client grows the dome itself; spray rigs ride its base
    for i = 1, 14 do G.spray("DomeSpray" .. i, V3(CHEAD.X, 0.5, CHEAD.Z), 18, {spread = 35}) end
  end
  for i = 1, 10 do G.cascade("Fall" .. i, 12) end
  G.spray("ColSplash", V3(CHEAD.X, 0, CHEAD.Z), 26, {spread = 40})
  -- our side: the hero and the army in the foreground, at sea north of the island, looking south-east at it
  local hero = G.serpent({name = "HeroSerp", variant = "hero", scale = 1.3, at = V3(63990, 0, 470), yaw = 150, pose = {rise = 0.72, arc = 0.15, headYaw = 0, headPitch = 4}, paint = true, rider = "hero"})
  local rng = Random.new(55)
  local spots = {{63930, 430, 1.2}, {64090, 440, 1.25}, {63870, 520, 1.1}, {64150, 520, 1.15}, {63990, 560, 1.0}, {64060, 600, 1.05}}
  for i, q in ipairs(spots) do
    G.serpent({name = "Army" .. i, variant = ARMY[(i % #ARMY) + 1], scale = q[3], at = V3(q[1], 0, q[2]), yaw = 150 + rng:NextNumber(-12, 12), pose = {rise = rng:NextNumber(0.6, 0.9), arc = rng:NextNumber(0, 0.4), twist = rng:NextNumber(-0.4, 0.4)}, paint = true, rider = RIDERS[rng:NextInteger(1, #RIDERS)], seed = i})
  end
  marks({D0 = D0, eyeFullY = eyeFull.Y, head = CHEAD, headFullY = hp.Y})
end
G.SHOTS[653] = function() colossalSet({grow = true}) end
G.SHOTS[654] = colossalSet
G.SHOTS[655] = colossalSet
G.SHOTS[656] = colossalSet   -- the first exile beat (plays before 655)

-- =====================================================================================
-- GATE 3 (12-11): the remaining serpent shots. Shots that share a set share one stage, so a take can film them back to back (runq).
-- =====================================================================================
local function snoutOf(m) local h = m.Head; return (h.CFrame * CF(0, -h.Size.Y * 0.1, -h.Size.Z * 0.3)).Position end
G.snoutOf = snoutOf
local function moon(sz)
  local mo = K.part(stage(), "BigMoon", V3(sz, sz, sz), CF(0, -3000, 0), C(228, 238, 255), M.Neon, Enum.PartType.Ball); mo.CastShadow = false
  local ha = K.part(stage(), "BigMoonHalo", V3(sz * 2.1, sz * 2.1, sz * 2.1), CF(0, -3000, 0), C(110, 150, 220), M.Neon, Enum.PartType.Ball); ha.Transparency = 0.84; ha.CastShadow = false
end
local function stack(name, base, w, h, rng)
  local f = K.model(name, stage())
  local y = base.Y - 6; local k = 0
  while y < base.Y + h do
    k = k + 1
    local ww = w * (1 - 0.45 * (y - base.Y) / h) * rng:NextNumber(0.85, 1.1)
    local hh = rng:NextNumber(10, 18)
    local p = K.part(f, "Rock" .. k, V3(ww, hh, ww * rng:NextNumber(0.8, 1.1)), CF(base.X + rng:NextNumber(-2, 2), y + hh / 2, base.Z + rng:NextNumber(-2, 2)) * ANG(rng:NextNumber(-0.08, 0.08), rng:NextNumber(0, 6.28), rng:NextNumber(-0.08, 0.08)), C(58, 60, 66), M.Slate)
    y = y + hh * 0.8
  end
  return f
end

-- ---------- 614 / 618 / 619 / 620: the night rise. The hero's serpent comes up under the raft and lifts it high; then it carries him off at dawn ----------
local NR_S = 1.8
function G.nrPose(t, rb)
  local r = (t < 23.2) and rb * math.clamp((t - 22.55) / 0.65, 0, 1) or (rb + (0.8 - rb) * sm(23.2, 26.6, t))
  return {rise = r, arc = 0.06 + 0.42 * sm(23.4, 26.2, t), twist = 0.42 * sm(23.6, 26.4, t), headPitch = lerp(0, 30, sm(22.9, 24.6, t)) - 18 * sm(24.6, 26.2, t), headYaw = 0, swim = 0.3 + t * 0.22, blink = 0, waterY = 0}
end
local function nightRise()
  local P = O.night
  nightLightServer()
  local raft, kid = nightRaft({yaw = 20, face = V3(P.X + 14, 1.6, P.Z - 6)})
  local m = G.serpent({name = "HeroSerp", variant = "hero", scale = NR_S, at = V3(P.X - 20, 0, P.Z + 150), yaw = 8, pose = G.nrPose(23.2, 0.2)})
  -- the rise value at which the snout reaches the surface
  local rb = 0.2
  for r = 0.02, 0.9, 0.01 do SV.pose(m, {rise = r}); if m.Head.RiderSpot.WorldPosition.Y > 0.6 then rb = r; break end end
  SV.pose(m, G.nrPose(23.2, rb))
  local sn = m.Head.RiderSpot.WorldPosition
  G.put(m, "RiderSpot", m.Head.RiderSpot.WorldPosition + V3(P.X - sn.X, 0, P.Z - sn.Z))
  m:SetAttribute("C0Pivot", m:GetPivot())
  SV.pose(m, G.nrPose(22.0, rb))
  moon(420)
  G.spray("Break", V3(P.X, 0.2, P.Z), 1.6, {spread = 28})
  for i = 1, 4 do G.spray("Ridge" .. i, V3(P.X, 0.2, P.Z), 1.0, {spread = 20}) end
  for i = 1, 8 do G.cascade("Fall" .. i, 0.9) end
  for i = 1, 2 do G.spray("Wake" .. i, V3(P.X, 0.2, P.Z), 1.1, {spread = 35}) end
  -- 620: sea stacks along the dawn run toward the island
  local Q0 = V3(61600, 0, 500); local d = (V3(O.island.X, 0, O.island.Z) - Q0).Unit; local sd = V3(-d.Z, 0, d.X)
  local rng = Random.new(620)
  for i = 1, 9 do
    local side = (i % 2 == 0) and 1 or -1
    local b = Q0 + d * (60 + i * 55) + sd * side * rng:NextNumber(42, 80)
    local w, h = rng:NextNumber(16, 26), rng:NextNumber(30, 64)
    T:FillCylinder(CF(b.X, (h - 10) / 2, b.Z), h + 10, w / 2, M.Rock)
    T:FillBall(V3(b.X + rng:NextNumber(-2, 2), h - w * 0.2, b.Z + rng:NextNumber(-2, 2)), w * 0.42, M.Rock)
    T:FillBall(V3(b.X + rng:NextNumber(-w * 0.3, w * 0.3), h * 0.4, b.Z + rng:NextNumber(-w * 0.3, w * 0.3)), w * 0.6, M.Slate)
    table.insert(_G.FFEXTRAS, {CF(b.X, (h + w) / 2 + 0.03, b.Z), V3(w * 1.8, h + w, w * 1.8)})
  end
  marks({raft = V3(P.X, 0.4, P.Z), rb = rb, q0 = Q0, qd = d})
end
G.SHOTS[614] = nightRise; G.SHOTS[618] = nightRise; G.SHOTS[619] = nightRise; G.SHOTS[620] = nightRise

-- ---------- 623 / 626-629: the lagoon. Dozens surface in a wave toward camera; the training pair works in front ----------
local function lagoonSet()
  local L = O.lagoon
  local rng = Random.new(12)
  local cam0 = V3(L.X + 20, 30, L.Z - 290)
  local n = 0
  for row = 0, 5 do
    local z = L.Z - 160 + row * 62
    local cnt = 4 + row
    for k = 1, cnt do
      local x = L.X + (k - (cnt + 1) / 2) * ((300 + row * 30) / cnt) + rng:NextNumber(-14, 14)
      local zz = z + rng:NextNumber(-14, 14)
      local yaw = math.deg(math.atan2(-(cam0.X - x), -(cam0.Z - zz))) + rng:NextNumber(-30, 30)
      local lod = row >= 3
      n = n + 1
      local m = G.serpent({name = "Lag" .. n, variant = ARMY[rng:NextInteger(1, #ARMY)] .. (lod and "_lod" or ""), scale = rng:NextNumber(1.0, 1.3) + row * 0.05, at = V3(x, 0, zz), yaw = yaw,
        pose = {rise = 0, arc = 0, twist = 0}, rider = (row <= 3) and RIDERS[rng:NextInteger(1, #RIDERS)] or nil, rs = rng:NextNumber(0.8, 1.15), seed = n})
      m:SetAttribute("Row", row)
      if n % 8 == 0 then task.wait() end
    end
  end
  -- the training pair, north of the crowd of serpents (facing west, side by side)
  local kidS = G.serpent({name = "KidSerp", variant = "hero", scale = 1.0, at = V3(L.X - 10, 0, L.Z - 238), yaw = 90, pose = {rise = 0.42, arc = 0.2, headPitch = -4}, rider = "kid"})
  local teach = G.serpent({name = "TeachSerp", variant = "teal", scale = 1.3, at = V3(L.X - 8, 0, L.Z - 216), yaw = 90, pose = {rise = 0.5, arc = 0.2, headPitch = -4}, rider = "Mira", rs = 1.05, seed = 3})
  G.put(teach, "RiderSpot", V3(kidS.Head.RiderSpot.WorldPosition.X - 3, teach.Head.RiderSpot.WorldPosition.Y, kidS.Head.RiderSpot.WorldPosition.Z + 16))
  for _, m in ipairs({kidS, teach}) do m:SetAttribute("C0Pivot", m:GetPivot()) end
  local kh = kidS.Head.RiderSpot.WorldPosition
  G.spray("KidSplash", V3(kh.X - 1, 0.2, kh.Z - 6), 1.2, {spread = 24})
  for i = 1, 3 do G.spray("PairSpray" .. i, V3(kh.X, 0.2, kh.Z), 0.8) end
  marks({kidTop = kh, cam0 = cam0, n = n})
end
for _, k in ipairs({623, 626, 627, 628, 629}) do G.SHOTS[k] = lagoonSet end

-- ---------- 630 / 631: home through the fog ----------
local function fogSet()
  local hero = G.serpent({name = "HeroSerp", variant = "hero", scale = 1.3, at = V3(64030, 0, -1540), yaw = 2, pose = {rise = 0.6, arc = 0.32, headPitch = -6}, paint = true, rider = "hero"})
  hero:SetAttribute("C0Pivot", hero:GetPivot())
  for i = 1, 2 do G.spray("Wake" .. i, V3(64030, 0.2, -1560), 0.9, {spread = 35}) end
  local fb = K.part(stage(), "FogBank", V3(260, 30, 260), CF(64030, 18, -1640), C(255, 255, 255), M.SmoothPlastic); fb.Transparency = 1
  K.emitter(fb, "Wisp", {rate = 0, col = C(226, 232, 240), s0 = 26, s1 = 48, a0 = 0.86, a1 = 1, l0 = 7, l1 = 11, v0 = 1, v1 = 3, spread = 180, acc = V3(0, 0, 0), dir = Enum.NormalId.Top, shape = Enum.ParticleEmitterShape.Box})
  marks({h0 = hero:GetPivot().Position})
end
G.SHOTS[630] = fogSet; G.SHOTS[631] = fogSet

-- ---------- 636 / 637: the head lowers to the pier tip; the kid steps off; the captain backs away ----------
function G.dockPose(t)
  local a = sm(56.2, 57.6, t); local b = sm(57.9, 58.9, t)
  return {rise = lerp(0.6, 0.47, a) + 0.05 * b, arc = lerp(0.75, 0.9, a) + 0.1 * b, twist = 0.15, headPitch = lerp(-6, 16, a) + 10 * b, headYaw = -6 + 4 * b, swim = 0.2 + t * 0.2, blink = 0, waterY = 0}
end
local function dockSet()
  local m = G.serpent({name = "HeroSerp", variant = "hero", scale = 1.8, at = V3(64000, 0, -1700), yaw = 8, pose = G.dockPose(57.7)})
  local sn = snoutOf(m)
  G.put(m, "RiderSpot", m.Head.RiderSpot.WorldPosition + (V3(63998, 8.0, -1843.5) - sn))
  m:SetAttribute("C0Pivot", m:GetPivot())
  SV.pose(m, G.dockPose(56.2))
  G.rider(m, "hero")   -- seated after the final pose, so the client caches the right offset
  local raft, kid = newKidRaft(V3(63998, 9, -1838))
  local cap = CA.captain(stage(), V3(64002.5, 5, -1857.5), V3(63999, 5, -1840))
  CA.pale(cap, 0.45)
  for i = 1, 4 do G.cascade("Fall" .. i, 1.0) end
  marks({deck = V3(63998, DECKTOP, -1851), capP = V3(64002.5, 5, -1857.5)})
end
G.SHOTS[636] = dockSet; G.SHOTS[637] = dockSet

-- ---------- 643-646: the armada sweeps into the harbor ----------
local function armadaSet()
  local rng = Random.new(64)
  local n = 0
  local hero = G.serpent({name = "HeroSerp", variant = "hero", scale = 1.4, at = V3(64010, 0, -1585), yaw = 0, pose = {rise = 0.72, arc = 0.3, headPitch = -6}, paint = true, rider = "hero"})
  for row = 0, 7 do
    local z = -1545 + row * 85
    local cnt = 9 + row
    for k = 1, cnt do
      local x = 64000 + (k - (cnt + 1) / 2) * ((840 + row * 70) / cnt) + rng:NextNumber(-25, 25)
      if not (row == 0 and math.abs(x - 64010) < 45) then
        local lod = row >= 3
        n = n + 1
        local m = G.serpent({name = "Army" .. n, variant = ARMY[rng:NextInteger(1, #ARMY)] .. (lod and "_lod" or ""), scale = rng:NextNumber(1.05, 1.5) + row * 0.06, at = V3(x, 0, z + rng:NextNumber(-22, 22)),
          yaw = rng:NextNumber(-14, 14), pose = {rise = rng:NextNumber(0.5, 0.9), arc = rng:NextNumber(-0.2, 0.5), twist = rng:NextNumber(-0.55, 0.55), swim = rng:NextNumber(0, 6), headPitch = rng:NextNumber(-10, 8)},
          paint = true, rider = (not lod) and RIDERS[rng:NextInteger(1, #RIDERS)] or nil, rs = rng:NextNumber(0.8, 1.15), seed = n})
        m:SetAttribute("Row", row)
        if n % 8 == 0 then task.wait() end
      end
    end
  end
  -- three tall ones already in the harbor mouth, towering over the pier
  local tw = {{63930, -1745, 2.3, 12}, {64085, -1715, 2.5, -10}, {64005, -1690, 2.7, 3}}
  for i, q in ipairs(tw) do
    n = n + 1
    local m = G.serpent({name = "Tower" .. i, variant = ARMY[(i % #ARMY) + 1], scale = q[3], at = V3(q[1], 0, q[2]), yaw = q[4], pose = {rise = 0.95, arc = 0.25, twist = (i - 2) * 0.35, headPitch = 10}, paint = true, rider = RIDERS[i + 2], rs = 1.1, seed = 90 + i})
    m:SetAttribute("Row", -1)
  end
  for _, m in ipairs(stage():GetChildren()) do if m:IsA("Model") and m:FindFirstChild("Body") then m:SetAttribute("C0Pivot", m:GetPivot()) end end
  marks({n = n})
end
for _, k in ipairs({643, 644, 645, 646}) do G.SHOTS[k] = armadaSet end

-- ---------- 647-650: the war paint (and the old raft lashed to the hero's neck) ----------
local function paintSet()
  local function painted(name, v, sc, at, yaw, pose)
    local m = G.serpent({name = name, variant = v, scale = sc, at = at, yaw = yaw, pose = pose})
    m:SetAttribute("UsePaintDecal", true); SV.setPaint(m, true)
    m:SetAttribute("C0Pivot", m:GetPivot())
    return m
  end
  painted("CoralP", "coral", 1.6, V3(63700, 0, -1300), 20, {rise = 0.72, arc = 0.3, twist = 0.2, headPitch = -4})
  painted("GoldP", "gold", 1.5, V3(63860, 0, -1240), -15, {rise = 0.7, arc = 0.35, twist = -0.3, headPitch = -6})
  painted("GreenP", "emerald", 1.5, V3(63935, 0, -1225), 10, {rise = 0.66, arc = 0.25, twist = 0.35, headPitch = -2})
  local hero = painted("HeroSerp", "hero", 1.4, V3(64150, 0, -1290), -10, {rise = 0.7, arc = 0.3, twist = 0.15, headPitch = -6})
  G.rider(hero, "hero")
  -- the old raft, worn smooth, lashed to the neck like a shield (the client keeps it on its link)
  local raft = W.raft(stage(), CF(64150, -200, -1290), {name = "ShieldRaft", s = 1.15, carve = {rot = 0}, tint = C(214, 200, 176)})
  for i = 1, 3 do
    local rope = K.part(stage(), "Lash" .. i, V3(0.35, 0.35, 9), CF(64150, -200, -1290), C(150, 120, 80), M.Fabric)
  end
  marks({})
end
for _, k in ipairs({647, 648, 649, 650}) do G.SHOTS[k] = paintSet end

-- ---------- 651: a serpent nudges the captain off the dock ----------
G.SHOTS[651] = function()
  local cap = CA.captain(stage(), V3(63991.5, 5, -1856), V3(63980, 5, -1856))
  -- faces east, toward the pier tip: the snout comes up under the captain from the water and flips him in
  local m = G.serpent({name = "NudgeSerp", variant = "coral", scale = 1.5, at = V3(63900, 0, -1856), yaw = -90, pose = {rise = 0.45, arc = 0.55, headPitch = 6, twist = 0.1}, paint = true, rider = "TownKidBea", rs = 0.85, seed = 4})
  local sn = snoutOf(m)
  G.put(m, "RiderSpot", m.Head.RiderSpot.WorldPosition + (V3(63987.5, 5.0, -1856) - sn))
  m:SetAttribute("C0Pivot", m:GetPivot())
  local m2 = G.serpent({name = "GrinSerp", variant = "gold", scale = 1.4, at = V3(63905, 0, -1890), yaw = 80, pose = {rise = 0.62, arc = 0.35, twist = -0.3, headPitch = -2}, paint = true, rider = "TownKidFinn", rs = 0.85, seed = 5})
  local m3 = G.serpent({name = "GrinSerp2", variant = "pearl", scale = 1.4, at = V3(63930, 0, -1760), yaw = 40, pose = {rise = 0.66, arc = 0.25, twist = 0.35, headPitch = -2}, paint = true, rider = "Mira", rs = 1, seed = 6})
  G.spray("CapSplash", V3(63984, 0.2, -1847), 1.3, {spread = 22})
  -- seaweed for his head when he pops up
  local sw = K.model("Seaweed", stage())
  local rng = Random.new(51)
  for i = 1, 7 do
    local p = K.part(sw, "Weed" .. i, V3(0.25, rng:NextNumber(1.4, 2.6), 0.08), CF(0, -300, 0), C(48 + rng:NextInteger(0, 30), 110 + rng:NextInteger(0, 40), 50), M.SmoothPlastic)
  end
  marks({entry = V3(63984, 0, -1847)})
end
G.SHOTS[652] = function() colossalSet({grow = true}) end

return G
