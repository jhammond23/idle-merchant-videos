-- ServerStorage.LevStage (Claude, 12-07): staging for "THE LEVIATHAN KNELT TO ME." Requires Stager helpers.
local G = require(game.ServerStorage.Stager)
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end
local S = G.SHOTS
local RS = game.ReplicatedStorage
local K = require(RS.LevKit:Clone())
local C, M = Color3.fromRGB, Enum.Material
local V3, CF = Vector3.new, CFrame.new
local rad = math.rad
local function stage() return workspace.Stage end
local function ycf(x, y, z, yaw) return CF(x, y, z) * CFrame.Angles(0, rad(yaw or 0), 0) end
G.ycf = ycf
local HB = workspace.Bank.Worlds.Harbor
-- ===== harbor water state (server) =====
local BAY = Region3int16.new(Vector3int16.new(3440, -8, -76), Vector3int16.new(3512, -1, 70))   -- cells (x4 studs): x 13760..14052, y -32..-4, z -304..284
function G.water(full)
  local T = workspace.Terrain
  local bk = game.ServerStorage:FindFirstChild("LevWaterBackup")
  if not bk then bk = T:CopyRegion(BAY); bk.Name = "LevWaterBackup"; bk.Parent = game.ServerStorage end
  if full then
    if HB:GetAttribute("Drained") then T:PasteRegion(bk, BAY.Min, true); HB:SetAttribute("Drained", false) end
    HB:SetAttribute("LifeEnabled", true)
  else
    if not HB:GetAttribute("Drained") then
      T:ReplaceMaterial(Region3.new(V3(13760, -32, -304), V3(14052, -4, 284)), 4, Enum.Material.Water, Enum.Material.Air)
      HB:SetAttribute("Drained", true)
    end
    HB:SetAttribute("LifeEnabled", false)
  end
end
function G.slab()
  local p = G.part("WaterSlab", V3(300, 24, 620), CF(13905, -6.6 - 12, -10), C(58, 146, 168), M.Glass)
  p.Transparency = 0.22; p.Reflectance = 0.08; p.CastShadow = false
  return p
end
-- seabed dressing for the drained shots
function G.seabed()
  local rng = Random.new(11)
  for i = 1, 14 do
    local x, z = rng:NextNumber(13840, 14000), rng:NextNumber(-140, 10)
    local y = G.groundY(x, z)
    if y < -18 then
      local pd = G.part("Puddle", V3(0.2, rng:NextNumber(6, 16), rng:NextNumber(6, 16)), CF(x, y + 0.05, z) * CFrame.Angles(0, 0, rad(90)), C(70, 150, 170), M.Glass, Enum.PartType.Cylinder)
      pd.Transparency = 0.25; pd.CastShadow = false
    end
  end
  for i = 1, 26 do
    local x, z = rng:NextNumber(13900, 14005), rng:NextNumber(-90, -20)
    local y = G.groundY(x, z)
    if y < -18 then
      for k = 1, 3 do
        local h = rng:NextNumber(1.5, 3.5)
        G.part("Kelp", V3(0.35, h, 0.6), CF(x + k * 0.5, y + h / 2, z) * CFrame.Angles(rng:NextNumber(-0.5, 0.5), 0, rng:NextNumber(-0.6, 0.6)), C(52, 110, 60), M.SmoothPlastic)
      end
    end
  end
  for i = 1, 8 do
    local x, z = rng:NextNumber(13985, 14030), rng:NextNumber(-34, -24)
    local f = G.fishModel("Flop" .. i, i % 2 == 0 and C(240, 140, 60) or C(190, 200, 210), 1.4)
    f:PivotTo(CF(x, G.groundY(x, z) + 0.5, z) * CFrame.Angles(0, rng:NextNumber(0, 6), rad(90)))
  end
end
-- ===== props =====
function G.fishModel(name, col, s)
  s = s or 1
  local m = Instance.new("Model"); m.Name = name
  local b = G.part("Body", V3(0.9, 1.1, 2.2) * s, CF(), col, M.SmoothPlastic, nil, m)
  local mh = Instance.new("SpecialMesh"); mh.MeshType = Enum.MeshType.Sphere; mh.Parent = b
  local tl = Instance.new("WedgePart"); tl.Name = "Tail"; tl.Anchored = true; tl.CanCollide = false; tl.CanQuery = false
  tl.Size = V3(0.18, 1.1, 0.9) * s; tl.Color = col:Lerp(C(255, 255, 255), 0.15); tl.CFrame = CF(0, 0, 1.4 * s); tl.Parent = m
  for sd = -1, 1, 2 do G.part("Eye", V3(0.22, 0.22, 0.22) * s, CF(sd * 0.38 * s, 0.18 * s, -0.7 * s), C(10, 10, 14), M.SmoothPlastic, Enum.PartType.Ball, m) end
  G.part("Fin", V3(0.12, 0.5, 0.7) * s, CF(0, 0.6 * s, 0.1 * s), col:Lerp(C(0, 0, 0), 0.2), M.SmoothPlastic, nil, m)
  m.PrimaryPart = b; m.Parent = stage()
  return m
end
function G.coin(name)
  local c = G.part(name, V3(0.16, 1.1, 1.1), CF(0, -200, 0), C(255, 200, 60), M.Foil, Enum.PartType.Cylinder)
  c.Transparency = 1; c.CastShadow = false
  local l = Instance.new("PointLight"); l.Color = C(255, 210, 120); l.Range = 4; l.Brightness = 1.5; l.Parent = c
  return c
end
function G.ring(name)
  local r = G.part(name, V3(0.15, 1, 1), CF(0, -200, 0), C(255, 236, 170), M.Neon, Enum.PartType.Cylinder)
  r.Transparency = 1; r.CastShadow = false; return r
end
local TAGSTYLE = {
  grey = {bg = {C(70, 74, 86), C(44, 46, 56)}, fg = C(255, 255, 255), st = C(20, 20, 26)},
  blue = {bg = {C(60, 140, 255), C(24, 60, 170)}, fg = C(255, 255, 255), st = C(10, 24, 70)},
  rainbow = {rainbow = true, fg = C(255, 255, 255), st = C(30, 10, 50)},
  gold = {bg = {C(255, 232, 140), C(210, 140, 30)}, fg = C(255, 255, 255), st = C(90, 46, 0)},
  red = {bg = {C(220, 70, 60), C(120, 20, 24)}, fg = C(255, 255, 255), st = C(50, 0, 0)},
  purple = {bg = {C(190, 110, 255), C(90, 30, 170)}, fg = C(255, 255, 255), st = C(30, 0, 60)},
}
function G.tag(name, text, style, w, h, pos)
  local p = G.part(name, V3(0.2, 0.2, 0.2), CF(pos or V3(0, -200, 0)), C(0, 0, 0)); p.Transparency = 1
  p:SetAttribute("W", w or 6); p:SetAttribute("Hh", h or 1.6)
  local st = TAGSTYLE[style] or TAGSTYLE.grey
  local W0, H0 = w or 6, h or 1.6
  local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(H0, W0); bb.LightInfluence = 0; bb.AlwaysOnTop = false; bb.MaxDistance = 2000; bb.Enabled = false
  local fr = Instance.new("Frame"); fr.AnchorPoint = Vector2.new(0.5, 0.5); fr.Position = UDim2.fromScale(0.5, 0.5); fr.Size = UDim2.fromScale(W0 / H0, H0 / W0); fr.Rotation = 90
  fr.BackgroundColor3 = C(255, 255, 255); fr.BorderSizePixel = 0; fr.Parent = bb
  local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0.28, 0); cr.Parent = fr
  local us = Instance.new("UIStroke"); us.Thickness = 3; us.Color = st.st; us.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; us.Parent = fr
  local gr = Instance.new("UIGradient"); gr.Rotation = 90
  if st.rainbow then
    gr.Rotation = 0
    gr.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C(255, 70, 90)), ColorSequenceKeypoint.new(0.2, C(255, 170, 50)), ColorSequenceKeypoint.new(0.4, C(255, 240, 80)),
      ColorSequenceKeypoint.new(0.6, C(80, 230, 120)), ColorSequenceKeypoint.new(0.8, C(70, 150, 255)), ColorSequenceKeypoint.new(1, C(190, 90, 255))})
  else gr.Color = ColorSequence.new(st.bg[1], st.bg[2]) end
  gr.Parent = fr
  local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(0.92, 0.84); tl.Position = UDim2.fromScale(0.04, 0.08); tl.BackgroundTransparency = 1
  tl.Text = text; tl.TextScaled = true; tl.Font = Enum.Font.FredokaOne; tl.TextColor3 = st.fg; tl.Parent = fr
  local ts = Instance.new("UIStroke"); ts.Thickness = 2.5; ts.Color = st.st; ts.Parent = tl
  bb.Parent = p
  return p
end
-- ===== cast =====
local function hip(m) local hum = m:FindFirstChildOfClass("Humanoid"); m:SetAttribute("Hip", hum.HipHeight + m.HumanoidRootPart.Size.Y / 2); return m end
function G.hero(x, z, yaw, y) return hip(G.cast("Hero", x or 14010, z or -17.5, yaw or 0, "Hero", y or -1)) end
function G.kids(skip)
  local KD = {{"TownKidFinn", 14021}, {"TownKidPip", 14025}, {"TownKidNell", 14029}, {"TownKidBea", 14013.5}, {"Mira", 14033}}
  for _, k in ipairs(KD) do if not (skip and skip[k[1]]) then hip(G.cast(k[1], k[2], -19.0, 0, k[1], -1)) end end
end
function G.prince(x, z, yaw) return hip(G.cast("Prince", x or 14017, z or -19.2, yaw or 0, "Prince", -1)) end
local CROWD = {{"Baker", 14015, -15.2, 0}, {"Farmer", 14019, -15.4, 10}, {"Grandma", 14023.5, -15.2, -5}, {"Merchant", 14027.5, -15.5, 0}, {"Bard", 14031, -15.2, 15},
  {"Blacksmith", 14036, -24, -40}, {"OldSage", 14038, -29, -50}, {"FriendlyWitch", 14041, -21, -30}, {"Herald", 14044, -26, -45}, {"Princess", 14035, -33, -60},
  {"Wizard", 14046, -32, -55}, {"Brick", 14040, -36, -70}, {"Bandit", 14049, -22, -35}}
function G.crowd(n, quayOnly)
  for i, c in ipairs(CROWD) do
    if i > (n or 99) then break end
    if quayOnly and i <= 5 then continue end
    local m = G.cast(c[1], c[2], c[3], c[4], "Crowd" .. i)
    m:SetAttribute("Ph", i * 0.83)
  end
end
local function strip(m, words)
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") then local n = d.Name:lower(); for _, w in ipairs(words) do if n:find(w) then d:Destroy(); break end end end
  end
end
function G.serpent(cf, scale)
  local s = G.creature("SeaSerpent", cf, "Serpent")
  strip(s, {"saddle", "stirrup", "girth", "seat", "cantle", "pommel", "blanket", "hem", "piping", "lozenge", "strap", "skirt"})
  s:ScaleTo(scale or 2.2); s:PivotTo(cf)
  local bb, sz = s:GetBoundingBox()
  local off = s:GetPivot().Y - (bb.Position.Y - sz.Y / 2)
  s:SetAttribute("BottomOff", off)
  if HB:GetAttribute("Drained") then s:SetAttribute("SeabedY", G.groundY(14030.2, -29.4) + off - 1.0); s:PivotTo(CF(14030.2, s:GetAttribute("SeabedY"), -29.4) * CFrame.Angles(0, rad(180), 0)) end
  return s
end
function G.soldiers(n, x0, z0, dx, rows)
  local names = {"GuardEast", "GuardWest", "KnightSilver", "KnightAzure", "KnightCrimson"}
  local out = {}
  for i = 1, n do
    local r = (i - 1) % (rows or 2); local c = (i - 1) // (rows or 2)
    local m = G.cast(names[(i - 1) % #names + 1], x0 + c * (dx or 3.2), z0 + (r - 0.5) * 2.8, 90, "Soldier" .. i, -1)
    m:SetAttribute("Ph", i * 0.57); hip(m)
    local hand = m:FindFirstChild("RightHand")
    if hand then
      for k = 0, 3 do
        local l = Instance.new("Part"); l.Name = "ChainLink"; l.Shape = Enum.PartType.Cylinder; l.Size = V3(0.18, 0.55, 0.55); l.Color = C(70, 72, 80); l.Material = M.Metal
        l.CanCollide = false; l.CanQuery = false; l.Massless = true; l.Anchored = false
        l.CFrame = hand.CFrame * CF(0, -0.4 - k * 0.42, 0) * CFrame.Angles(0, (k % 2) * rad(90), 0)
        local w = Instance.new("WeldConstraint"); w.Part0 = hand; w.Part1 = l; w.Parent = l; l.Parent = m
      end
    end
    out[#out + 1] = m
  end
  return out
end
G.captain = function(x, z, yaw) return hip(G.cast("KnightCaptain", x, z, yaw, "Captain", -1)) end
-- ===== the Leviathan =====
function G.lev() return K.build(stage(), "Leviathan") end
-- ===== the king's black rock: a giant turtle with a castle on its back =====
function G.rock(cf, withEye)
  cf = cf or ycf(13880, -30, -205, 15)
  local t = G.creature("Turtle", cf, "BigTurtle")
  t:ScaleTo(t:GetScale() * 58)
  t:PivotTo(cf)
  local rng = Random.new(3)
  for _, d in ipairs(t:GetDescendants()) do
    if d:IsA("BasePart") then
      local v = rng:NextNumber(-8, 8)
      if d.Name:lower():find("plastron") then d.Color = C(60 + v, 56 + v, 54 + v) else d.Color = C(34 + v, 34 + v, 40 + v) end
      d.Material = M.Slate
    end
  end
  -- castle on the shell
  local _, sz = t:GetBoundingBox()
  local top = cf * CF(0, sz.Y * 0.5 - 2, 2)
  local cs = Instance.new("Model"); cs.Name = "RockCastle"
  local stone, dark, roof, ban = C(120, 120, 132), C(84, 84, 96), C(46, 64, 110), C(170, 30, 40)
  local function blk(sz2, off, col, mat, shp) local p = G.part("Castle", sz2, top * off, col, mat or M.Cobblestone, shp, cs); return p end
  blk(V3(30, 26, 26), CF(0, 13, 0), stone)
  blk(V3(31, 2, 27), CF(0, 26.5, 0), dark)
  for i = -3, 3 do for s = -1, 1, 2 do blk(V3(2.4, 2.4, 1.6), CF(i * 4.2, 28.6, s * 13), dark) blk(V3(1.6, 2.4, 2.4), CF(s * 15, 28.6, i * 3.6), dark) end end
  for _, o in ipairs({{-17, -15}, {17, -15}, {-17, 15}, {17, 15}}) do
    blk(V3(36, 11, 11), CF(o[1], 18, o[2]) * CFrame.Angles(0, 0, rad(90)), stone, M.Cobblestone, Enum.PartType.Cylinder)
    for k = 0, 4 do blk(V3(2.2, 12 - k * 2.4, 12 - k * 2.4), CF(o[1], 37 + k * 2, o[2]) * CFrame.Angles(0, 0, rad(90)), roof, M.Slate, Enum.PartType.Cylinder) end
    blk(V3(0.3, 7, 0.3), CF(o[1], 48, o[2]), dark, M.Metal)
    local f = blk(V3(0.15, 2.2, 3.6), CF(o[1], 50, o[2] + 1.8), ban, M.Fabric)
  end
  blk(V3(16, 16, 16), CF(0, 33, 0), stone)
  for k = 0, 5 do blk(V3(2.2, 18 - k * 3, 18 - k * 3), CF(0, 42 + k * 2, 0) * CFrame.Angles(0, 0, rad(90)), roof, M.Slate, Enum.PartType.Cylinder) end
  for i = -2, 2 do local w = blk(V3(1.4, 2.6, 0.3), CF(i * 5, 16, 13.2), C(255, 200, 110), M.Neon); w.CastShadow = false end
  blk(V3(8, 11, 0.6), CF(0, 5.5, 13.3), C(40, 30, 26), M.Wood)
  cs.Parent = t
  if withEye then
    local head = t:FindFirstChild("Head", true)
    local eyeAt = head and head.CFrame or (cf * CF(0, 0, -sz.Z * 0.45))
    local ef = Instance.new("Model"); ef.Name = "TurtleEye"
    local e = G.part("EyeBall", V3(9, 9, 9), eyeAt, C(190, 255, 70), M.Neon, Enum.PartType.Ball, ef); e.CastShadow = false
    G.part("Pupil", V3(1.2, 7.5, 1.2), eyeAt, C(10, 14, 6), M.SmoothPlastic, nil, ef)
    G.part("LidTop", V3(10.5, 5.6, 10.5), eyeAt, C(30, 30, 36), M.Slate, nil, ef)
    G.part("LidBot", V3(10.5, 5.6, 10.5), eyeAt, C(30, 30, 36), M.Slate, nil, ef)
    ef.Parent = t
  end
  return t
end
-- ===== shots =====
local function base(full, opts)
  G.water(full)
  opts = opts or {}
  workspace.Terrain.WaterTransparency = opts.clear and 0.62 or 0.34
  if not full then G.seabed() end
  if opts.slab then G.slab() end
end
-- 1 frame 0: coins in the air over the jetty
S[1] = function() base(true); G.hero(); G.kids(); G.prince(); G.crowd()
  for i = 1, 7 do local c = G.coin("Coin" .. i); c.Size = V3(0.22, 1.7, 1.7); G.ring("Ring" .. i) end end
-- 2 the sea gives you a creature: a turtle pops up for Nell
S[2] = function() base(true); G.kids(); G.crowd(5); G.coin("Coin1"); G.ring("Ring1")
  local t = G.creature("Turtle", ycf(14013.5, -7.5, -24, 180), "LittleTurtle"); t:ScaleTo(t:GetScale() * 2.2); t:PivotTo(ycf(14013.5, -7.5, -24, 180))
  G.tag("TagT", "1 IN 3", "grey", 4.2, 1.3) end
-- 3 you throw one coin
S[3] = function() base(true); G.kids(); G.hero(); G.prince(); G.crowd(5); G.coin("Coin1"); G.ring("Ring1") end
-- 4 whatever comes up is yours: rings bloom, kids lean in
S[4] = function() base(true); G.kids(); G.hero(); G.prince(); G.crowd()
  for i = 1, 5 do G.ring("Ring" .. i) end end
-- 5 most kids get a fish
S[5] = function() base(true); G.kids(); G.hero(); G.prince(); G.crowd(5); G.fishModel("Fish1", C(240, 140, 60), 1.6); G.tag("Tag1", "1 IN 2", "grey", 4, 1.25) end
-- 6 one in two, down the line
S[6] = function() base(true); G.kids(); G.hero(); G.prince(); G.crowd(5)
  local cols = {C(240, 140, 60), C(190, 200, 210), C(120, 170, 220), C(250, 200, 80), C(230, 110, 120)}
  for i = 1, 5 do G.fishModel("Fish" .. i, cols[i], 1.6); G.tag("Tag" .. i, "1 IN 2", "grey", 4, 1.25) end end
-- 7 the duke's son got a sea serpent
S[7] = function() base(true); G.kids(); G.hero(); G.prince(); G.crowd(8)
  G.serpent(ycf(14024, -26, -35, 180), 1.6)
  G.emitter("Spray", CF(14024.5, -6, -31), {rate = 0, col = C(235, 248, 255), s0 = 2, s1 = 5, a0 = 0.2, l0 = 0.6, l1 = 1.2, v0 = 14, v1 = 26, spread = 35, acc = V3(0, -30, 0)}) end
-- 8 one in ten thousand
S[8] = function() base(true); G.kids(); G.hero(); G.prince(); G.crowd(5); G.serpent(ycf(14022, -6, -31, 180), 1.6); G.tag("TagS", "1 IN 10,000", "blue", 7, 1.6) end
-- 9 I threw my coin
S[9] = function() base(true); G.kids(); G.hero(); G.prince(); G.crowd(5); G.serpent(ycf(14022, -6, -31, 180), 1.6); G.coin("Coin1"); G.ring("Ring1") end
-- 10 the whole sea drained out of the harbor
S[10] = function() base(false, {slab = true}); G.kids(); G.hero(); G.prince(); G.crowd()
  G.emitter("DrainFoam", CF(13940, -8, -120), {rate = 60, col = C(240, 250, 255), s0 = 4, s1 = 9, a0 = 0.3, l0 = 1, l1 = 2, v0 = 10, v1 = 20, spread = 40, dir = Enum.NormalId.Front, shape = Enum.ParticleEmitterShape.Box}) end
-- 11 every ship sat down on the sand
S[11] = function() base(false); G.kids(); G.hero(); G.prince(); G.crowd()
  G.emitter("ShipDust", CF(14002, -22, 20), {rate = 0, col = C(200, 186, 150), s0 = 4, s1 = 10, a0 = 0.35, l0 = 1, l1 = 2, v0 = 8, v1 = 16, spread = 80}) end
-- 12 the sand bulges and glows
S[12] = function() base(false); G.kids(); G.hero(); G.prince(); G.crowd(); G.lev(); G.serpent(ycf(14022, -24, -31, 180), 2.2)
  local mound = G.part("Mound", V3(30, 30, 30), CF(13981, -40, -55), C(196, 178, 136), M.Sand, Enum.PartType.Ball)
  for i = 1, 6 do local c = G.part("Crack" .. i, V3(0.6, 0.6, 18), CF(13981, -24, -55) * CFrame.Angles(0, rad(i * 60), 0) * CF(0, 0, -9), C(255, 200, 80), M.Neon); c.Transparency = 1; c.CastShadow = false end
  G.emitter("SandBurst", CF(13981, -23, -55), {rate = 0, col = C(214, 196, 150), s0 = 5, s1 = 14, a0 = 0.25, l0 = 1.2, l1 = 2.4, v0 = 18, v1 = 40, spread = 50, acc = V3(0, -12, 0)}) end
-- 13 stood up, taller than the lighthouse
S[13] = function() S[12]() end
-- 14 a Leviathan (roar)
S[14] = function() base(false); G.lev(); G.hero(); G.kids(); G.prince(); G.crowd()
  G.emitter("RoarSpray", CF(13987, 86, -44), {rate = 0, col = C(230, 240, 255), s0 = 1, s1 = 4, a0 = 0.3, l0 = 0.5, l1 = 1, v0 = 20, v1 = 40, spread = 25, dir = Enum.NormalId.Back}) end
-- 15 one in ten million
S[15] = function() base(false); G.lev(); G.hero(); G.kids(); G.prince(); G.crowd(); G.tag("TagL", "1 IN 10,000,000", "rainbow", 60, 11) end
-- 16 the king has one law: the black rock castle in the bay
S[16] = function() base(false); G.lev(); G.rock() end
-- 17 anything that rare belongs to him: soldiers pour onto the quay
S[17] = function() base(false); G.lev(); G.hero(); G.kids(); G.crowd(nil, true)
  local sd = G.soldiers(12, 14052, -20, 3.2, 2); G.captain(14049, -17.5, 90) end
-- 18 a hundred soldiers ran down the dock
S[18] = function() base(false); G.lev(); G.hero(); G.kids(); G.prince(); G.crowd(nil, true); G.soldiers(14, 14034, -17.3, 3.0, 2); G.captain(14031, -17.3, 90) end
-- 19 with chains (OTS behind the soldiers)
S[19] = S[18]
local function drained(extra) base(false); G.lev(); G.hero(); G.kids(); G.prince() end
local function crew() G.soldiers(16, 14070, -17.0, 3.2, 2); G.captain(14067, -16, 90) end
local SERP = ycf(14030.2, -13, -29.4, 180)
local function westKids() for _, k in ipairs({{"TownKidBea", 14013.5}}) do local m = G.cast(k[1], k[2], -19.0, 0, k[1], -1); local hum = m:FindFirstChildOfClass("Humanoid"); m:SetAttribute("Hip", hum.HipHeight + m.HumanoidRootPart.Size.Y / 2) end end
local function drainedW() base(false); G.lev(); G.hero(); westKids(); G.prince() end
S[20] = function() drained(); G.crowd(nil, true); crew() end
S[21] = function() drained(); G.crowd(nil, true); crew() end
S[22] = function() drained(); G.crowd(nil, true); crew() end
S[23] = function() drained(); crew() end
S[24] = function() drainedW(); G.serpent(SERP, 2.4) end
S[25] = function() drained(); G.crowd(nil, true) end
S[26] = function() drained() end
S[27] = function() drained() end
S[28] = function() drainedW(); G.serpent(SERP, 2.4) end
S[29] = function() drained(); G.crowd(nil, true); crew() end
S[30] = function() drained() end
S[31] = function() base(false); G.lev(); G.hero() end
S[32] = function() base(false, {slab = true}); G.lev(); G.hero()
  local wf = G.part("WaveFront", V3(300, 7, 10), CF(13905, -200, -270), C(225, 245, 250), M.SmoothPlastic); wf.Transparency = 1; wf.CastShadow = false
  G.emitter("WaveSpray", CF(13905, -6, -100), {rate = 0, col = C(240, 250, 255), s0 = 5, s1 = 12, a0 = 0.3, l0 = 1, l1 = 2, v0 = 10, v1 = 22, spread = 60, shape = Enum.ParticleEmitterShape.Box}) end
S[33] = function() base(true); G.lev(); G.hero() end
S[34] = function() base(true); G.lev(); G.hero(); G.captain(14018.5, -16, 70) end
S[35] = function() base(true); G.lev(); G.hero() end
local function wake() G.emitter("Wake", CF(13990, -6.4, -84), {rate = 0, col = C(240, 250, 255), s0 = 3, s1 = 10, a0 = 0.3, l0 = 1, l1 = 2.2, v0 = 6, v1 = 16, spread = 75}) end
S[36] = function() base(true); G.lev(); G.hero(); G.rock(); wake() end
S[37] = function() base(true); G.lev(); G.hero(); wake() end

-- ===== 38: the castle gate (CastleGate world, x 7000) =====
function G.portcullis()
  for i = 1, 13 do local x = 6988 + (i - 1) * 2; local p = G.part("PBar" .. i, V3(0.8, 28, 0.8), CF(x, 13.5, -28), C(52, 50, 54), M.Metal); p:SetAttribute("B", p.CFrame) end
  for j, y in ipairs({3, 10, 17, 24}) do local p = G.part("PRail" .. j, V3(26, 0.7, 0.9), CF(7000, y, -28), C(60, 56, 58), M.Metal); p:SetAttribute("B", p.CFrame) end
  G.emitter("GateDust", CF(7000, 8, -31), {rate = 0, col = C(190, 175, 150), s0 = 4, s1 = 12, a0 = 0.25, l0 = 1, l1 = 2.2, v0 = 10, v1 = 26, spread = 70, dir = Enum.NormalId.Front, acc = V3(0, -3, 0)})
end
S[38] = function() G.lev(); G.portcullis() end
-- ===== 39-49: the throne room (ThroneRoom world, x 6000) =====
local SADDLE = {"saddle", "stirrup", "girth", "seat", "cantle", "pommel", "blanket", "hem", "piping", "lozenge", "strap", "skirt", "rein", "bridle", "harness"}
function G.king() return hip(G.cast("King", 6000, -28.5, 180, "King", 2.57)) end
function G.cage(name, c, w, h, d, front)
  local m = Instance.new("Model"); m.Name = name
  local iron, gold = C(34, 34, 40), C(196, 150, 60)
  G.part("Floor", V3(w + 0.6, 0.5, d + 0.6), CF(c.X, 0.25, c.Z), iron, M.DiamondPlate, nil, m)
  G.part("Roof", V3(w + 0.6, 0.5, d + 0.6), CF(c.X, h, c.Z), iron, M.Metal, nil, m)
  for _, sd in ipairs({{1, 1}, {1, -1}, {-1, 1}, {-1, -1}}) do G.part("Post", V3(0.45, h, 0.45), CF(c.X + sd[1] * w / 2, h / 2, c.Z + sd[2] * d / 2), gold, M.Metal, nil, m) end
  for i = 1, 4 do
    local f = i / 5 - 0.5
    G.part("Bar", V3(0.2, h, 0.2), CF(c.X + front * w / 2, h / 2, c.Z + f * d), iron, M.Metal, nil, m)
  end
  for i = 1, 2 do
    local f = i / 3 - 0.5
    for _, sd in ipairs({1, -1}) do G.part("Bar", V3(0.2, h, 0.2), CF(c.X + f * w, h / 2, c.Z + sd * d / 2), iron, M.Metal, nil, m) end
  end
  G.part("Trim", V3(0.4, 0.4, d), CF(c.X + front * w / 2, h - 0.6, c.Z), gold, M.Metal, nil, m)
  m.Parent = stage(); return m
end
local CAGES = {
  {"Phoenix", "C_Phoenix", 5988, 10, -90, 0.62, "T_Phoenix", "1 IN 8,000,000", "rainbow"},
  {"Unicorn", "C_Unicorn", 5988, -2, -90, 1.0, "T_Unicorn", "1 IN 2,000,000", "purple"},
  {"BabyDragonBlue", "C_DragonB", 5988, -14, -90, 1.45, "T_Dragons", "1 IN 500,000", "blue"},
  {"WarBear", "C_WarBear", 6012, 10, 90, 1.05, "T_WarBear", "1 IN 900,000", "red"},
  {"Griffin", "C_Griffin", 6012, -2, 90, 0.56, "T_Griffin", "1 IN 3,000,000", "gold"},
  {"DireWolf", "C_DireWolf", 6012, -14, 90, 0.95, "T_DireWolf", "1 IN 750,000", "blue"},
}
local function pet(name, cf, as, sc, ord)
  local m = G.creature(name, cf, as)
  strip(m, SADDLE)
  m:ScaleTo(m:GetScale() * sc); m:PivotTo(cf)
  m:SetAttribute("Base", cf); m:SetAttribute("Ord", ord)
  return m
end
function G.cages()
  for i, c in ipairs(CAGES) do
    G.cage("Cage" .. i, V3(c[3], 0, c[4]), 10, 11, 10, c[3] < 6000 and 1 or -1)
    local cf = ycf(c[3], 0.5, c[4], c[5])
    if c[1] == "BabyDragonBlue" then
      pet("BabyDragonBlue", cf * CF(0, 0, 0.5), "C_DragonB", c[6], i)
      pet("BabyDragonGreen", cf * CF(-2.6, 0, 1.6), "C_DragonG", c[6], i + 0.35)
      pet("BabyDragonPurple", cf * CF(2.6, 0, 1.2), "C_DragonP", c[6], i + 0.7)
    else pet(c[1], cf, c[2], c[6], i) end
    G.tag(c[7], c[8], c[9], 6.5, 1.5)
  end
end
local function throneAll()
  G.lev(); G.hero(6000, 20, 180, 0); G.king()
  for _, g in ipairs({{"GuardEast", 5990, "GuardL"}, {"GuardWest", 6009, "GuardR"}}) do hip(G.cast(g[1], g[2], -31, 180, g[3], 2.48)) end
  G.cages()
  for i = 1, 12 do local p = G.part("Plank" .. i, V3(2.4, 6.5, 0.45), CF(0, -500, 0), C(110, 72, 40), M.WoodPlanks); p:SetAttribute("B", CF(5992 + ((i - 1) % 6) * 3.2, 2.5 + ((i - 1) // 6) * 7, 45.5)) end
  G.emitter("DoorDust", CF(6000, 6, 42), {rate = 0, col = C(200, 180, 150), s0 = 4, s1 = 11, a0 = 0.25, l0 = 1, l1 = 2.2, v0 = 12, v1 = 28, spread = 60, dir = Enum.NormalId.Front, acc = V3(0, -4, 0)})
  G.tag("TagQ", "1 IN ???", "grey", 8, 2)
  G.tag("TagM", "1 IN 1,000,000", "blue", 9, 2.1)
  G.tag("TagB", "1 IN 1,000,000,000", "purple", 10.5, 2.2)
  G.tag("TagO", "ONE OF ONE", "gold", 12, 3.2)
  G.ring("HeroRing")
  local gl = G.part("HeroGlow", V3(0.2, 0.2, 0.2), CF(0, -200, 0), C(0, 0, 0)); gl.Transparency = 1
  local l = Instance.new("PointLight"); l.Color = C(255, 205, 90); l.Range = 40; l.Brightness = 0; l.Shadows = false; l.Parent = gl
  G.emitter("StampDust", CF(6000, 2.8, -27.5), {rate = 0, col = C(140, 120, 100), s0 = 1.5, s1 = 4, a0 = 0.5, l0 = 0.6, l1 = 1.3, v0 = 10, v1 = 18, spread = 90, dir = Enum.NormalId.Top, acc = V3(0, -6, 0)})
  G.ring("StampRing")
end
for n = 39, 49 do S[n] = throneAll end
-- ===== 50-54: the black rock opens one eye (harbor bay) =====
local ROCKCF = ycf(13880, -18, -205, 195)
function G.rockEye()
  local t = G.rock(ROCKCF, false)
  t:SetAttribute("Base", ROCKCF)
  local eyeL, hd
  for _, d in ipairs(t:GetDescendants()) do
    if d:IsA("BasePart") then
      if d.Name == "EyeL" then eyeL = d elseif d.Name == "Friendly turtle head" then hd = d end
    end
  end
  local ep = eyeL and eyeL.Position or V3(13916, 20, -141)
  local hc = hd and hd.Position or V3(13895, 17, -148)
  for _, d in ipairs(t:GetDescendants()) do
    if d:IsA("BasePart") and (d.Name == "EyeL" or d.Name == "Eye catchlight" or d.Name == "Dark eye socket") and (d.Position - ep).Magnitude < 6 then d.Transparency = 1 end
  end
  local n = (ep - hc); n = V3(n.X, n.Y * 0.3, n.Z).Unit
  local ecf = CFrame.lookAt(ep + n * 0.8, ep + n * 10)
  local ef = Instance.new("Model"); ef.Name = "TurtleEye"
  G.part("Socket", V3(13, 14, 2.2), ecf * CF(0, 0, 0.9), C(16, 16, 20), M.Slate, Enum.PartType.Ball, ef)
  local g = G.part("EyeGlow", V3(11, 0.6, 4), ecf, C(205, 255, 60), M.Neon, Enum.PartType.Ball, ef); g.CastShadow = false
  local pl = Instance.new("PointLight"); pl.Color = C(200, 255, 80); pl.Range = 34; pl.Brightness = 0.6; pl.Parent = g
  G.part("Pupil", V3(1.6, 0.5, 0.6), ecf * CF(0, 0, -1.9), C(12, 16, 6), M.SmoothPlastic, nil, ef)
  ef.Parent = t
  t:SetAttribute("EyeRel", ROCKCF:ToObjectSpace(ecf))
  for i, o in ipairs({{-46, 0}, {46, 0}, {0, -80}, {0, 80}}) do
    G.emitter("RiseSpray" .. i, ROCKCF * CF(o[1], 0, o[2]) + V3(0, 30, 0), {rate = 0, col = C(235, 245, 255), s0 = 6, s1 = 16, a0 = 0.25, l0 = 1.2, l1 = 2.4, v0 = 8, v1 = 18, spread = 70, acc = V3(0, -14, 0), shape = Enum.ParticleEmitterShape.Box})
  end
  for _, d in ipairs(stage():GetChildren()) do if d.Name:match("^RiseSpray") then d.Size = V3(60, 1, 60); d.CFrame = CF(d.Position.X, -6, d.Position.Z) end end
  return t
end
S[50] = function() base(true); G.rockEye() end
S[51] = S[50]
local function rockLev() base(true); G.rockEye(); G.lev(); G.hero()
  G.emitter("RoarSpray2", CF(0, -200, 0), {rate = 0, col = C(230, 240, 255), s0 = 1, s1 = 4, a0 = 0.3, l0 = 0.5, l1 = 1, v0 = 20, v1 = 40, spread = 25, dir = Enum.NormalId.Front})
  wake() end
S[52] = rockLev; S[53] = rockLev; S[54] = rockLev

return G
