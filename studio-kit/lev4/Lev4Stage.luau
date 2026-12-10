-- ServerStorage.Lev2Stage (Claude, 12-08): staging for "I ASKED THE KING WHAT HE ROLLED." (Leviathan Part 2). Requires Stager helpers.
local G = require(game.ServerStorage.Stager)
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end
local S = G.SHOTS
local RS = game.ReplicatedStorage
local K = require(RS.Lev2Kit:Clone())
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
  dark = {bg = {C(46, 4, 8), C(6, 4, 8)}, fg = C(255, 40, 40), st = C(0, 0, 0)},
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
-- ===================== Part 2 =====================
local SADDLE = {"saddle", "stirrup", "girth", "seat", "cantle", "pommel", "blanket", "hem", "piping", "lozenge", "strap", "skirt", "rein", "bridle", "harness"}
local ZR = CFrame.Angles(0, 0, rad(90))     -- cylinder axis up
local TCF = ycf(K.TPOS.X, K.REST, K.TPOS.Z, K.TYAW)
local function ell(name, size, cf, col, mat, parent)
  local p = G.part(name, size, cf, col, mat, nil, parent)
  local mh = Instance.new("SpecialMesh"); mh.MeshType = Enum.MeshType.Sphere; mh.Parent = p
  return p
end
-- a piece welded to an anchored root (moves when the root's CFrame is set)
local function weld(root, name, size, wcf, col, mat, shape, parent)
  local p = Instance.new("Part"); p.Name = name; p.Anchored = false; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true
  p.Size = size; p.Color = col; p.Material = mat or M.SmoothPlastic; if shape then p.Shape = shape end
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  p.CFrame = wcf; local wc = Instance.new("WeldConstraint"); wc.Part0 = root; wc.Part1 = p; wc.Parent = p; p.Parent = parent or root
  return p
end
-- an always-on emitter: BaseRate is restored by the timeline's reset at the start of every shot
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local function aura(part, name, props, rate)
  local p = G.emitter(name, part.CFrame, props, part)
  local e = part:FindFirstChild(name .. "PE"); if e then e.Rate = rate; e:SetAttribute("BaseRate", rate) end
  return e
end
local function glow(model, col, outline, fill)
  local h = Instance.new("Highlight"); h.Name = "Aura"; h.Adornee = model; h.DepthMode = Enum.HighlightDepthMode.Occluded
  h.OutlineColor = col; h.OutlineTransparency = outline or 0.35; h.FillColor = col; h.FillTransparency = fill or 0.94; h.Parent = model
  return h
end
function G.lev()
  local m = K.build(stage(), "Leviathan")
  local n = 0
  for _, p in ipairs(m:GetChildren()) do
    if p.Name == "Glow" then
      n += 1
      local l = Instance.new("PointLight"); l.Color = C(255, 200, 90); l.Range = 9; l.Brightness = 0.9; l.Shadows = false; l.Parent = p
      if n % 3 == 0 then aura(p, "LevMote", {col = C(140, 236, 255), s0 = 1.5, s1 = 0.1, a0 = 0.1, l0 = 0.9, l1 = 1.7, v0 = 1, v1 = 4, spread = 180, le = 1, li = 0, tex = SPARK, acc = V3(0, 3, 0)}, 3) end
    elseif p.Name == "Eye" then
      aura(p, "EyeFire", {col = C(255, 214, 90), s0 = 1.6, s1 = 0.2, a0 = 0.2, l0 = 0.35, l1 = 0.7, v0 = 3, v1 = 7, spread = 25, le = 1, li = 0, acc = V3(0, 10, 0)}, 14)
    end
  end
  glow(m, C(120, 226, 255), 0.3, 0.95)
  return m
end
-- ===== the open sea beyond the harbor terrain, and the sand under it =====
function G.farSea()
  for i, c in ipairs({V3(13880, -7.7, -1310), V3(12726, -7.7, 738)}) do
    local p = G.part("FarSea" .. i, V3(2048, 1, 2048), CF(c), C(52, 104, 112), M.SmoothPlastic); p.Reflectance = 0.1; p.CastShadow = false; p:SetAttribute("B", CF(c))
    local b = G.part("FarBed" .. i, V3(2048, 1, 2048), CF(c.X, -23.3, c.Z), C(196, 178, 136), M.Sand); b.CastShadow = false
  end
end
-- ===== the Island Turtle =====
function G.turtle()
  local t = G.creature("Turtle", TCF, "BigTurtle")
  strip(t, {"helmet", "race", "numeral", "roundel", "chinstrap", "strap stud"})
  t:ScaleTo(t:GetScale() * 58); t:PivotTo(TCF)
  local rng = Random.new(5)
  local KEEP = {["warm sclera"] = 1, eyel = 1, eyer = 1, ["dark pupil"] = 1, ["eye catchlight"] = 1, ["secondary glint"] = 1, ["dark eye socket"] = 1, ["little smile"] = 1, ["speckled nostril"] = 1, root = 1}
  for _, d in ipairs(t:GetDescendants()) do
    if d:IsA("BasePart") then
      local n = d.Name:lower(); local v = rng:NextNumber(-7, 7)
      if KEEP[n] then
      elseif n:find("scute seam") then d.Color = C(22, 26, 26); d.Material = M.Slate
      elseif n:find("scute") then d.Color = (rng:NextNumber() < 0.22) and C(58 + v, 92 + v, 60 + v) or C(54 + v, 60 + v, 66 + v); d.Material = M.Slate
      elseif n:find("rim") then d.Color = C(40 + v, 44 + v, 48 + v); d.Material = M.Slate
      elseif n:find("plastron") then d.Color = C(112 + v, 104 + v, 84 + v); d.Material = M.Slate
      elseif n:find("nail") then d.Color = C(204, 198, 180)
      else d.Color = C(88 + v, 106 + v, 94 + v); d.Material = M.Slate end
    end
  end
  local body = t:FindFirstChild("Body")
  for i = 1, 26 do
    local a = rng:NextNumber(0, 6.283); local rr = rng:NextNumber(0.64, 0.92)
    local x, z = math.cos(a) * 44 * rr, math.sin(a) * 50 * rr
    local y = 23 + 35 * math.sqrt(math.max(0, 1 - rr * rr)) - 1
    if i <= 16 then
      local p = weld(body, "Moss", V3(rng:NextNumber(8, 15), 3.2, rng:NextNumber(8, 15)), TCF * CF(x, y, z + 2), C(72, 120, 64), M.Grass, nil, t)
      local mh = Instance.new("SpecialMesh"); mh.MeshType = Enum.MeshType.Sphere; mh.Parent = p
    else
      local h = rng:NextNumber(8, 13)
      weld(body, "Trunk", V3(1.1, h * 0.4, 1.1), TCF * CF(x, y + h * 0.2, z + 2), C(84, 60, 40), M.Wood, nil, t)
      for k = 0, 2 do local d = (h * 0.55) * (1 - k * 0.25); weld(body, "Pine", V3(h * 0.3, d, d), TCF * CF(x, y + h * (0.45 + k * 0.2), z + 2) * ZR, C(40, 88, 56), M.Grass, Enum.PartType.Cylinder, t) end
    end
  end
  local ne = G.part("NeckExt", V3(10, 17, 17), CF(0, -400, 0), C(88, 106, 94), M.Slate, Enum.PartType.Cylinder)
  glow(t, C(196, 120, 255), 0.55, 0.97).Enabled = false
  for i = 1, 6 do
    local a = i / 6 * 6.283
    local ap = weld(body, "AuraP" .. i, V3(14, 2, 14), TCF * CF(math.cos(a) * 40, 30, 2 + math.sin(a) * 46), C(0, 0, 0), M.SmoothPlastic, nil, t); ap.Transparency = 1
    G.emitter("TurtleMote", ap.CFrame, {rate = 0, col = C(206, 150, 255), s0 = 3.2, s1 = 0.2, a0 = 0.15, l0 = 1.6, l1 = 3, v0 = 3, v1 = 9, spread = 40, le = 1, li = 0, tex = SPARK, acc = V3(0, 5, 0), shape = Enum.ParticleEmitterShape.Box}, ap)
  end
  t:SetAttribute("Base", TCF)
  return t
end
-- ===== the castle on the shell: one anchored root, everything welded to it =====
function G.castle()
  local CC = TCF * K.CREL
  local root = G.part("CastleRoot", V3(2, 2, 2), CC, C(0, 0, 0)); root.Transparency = 1
  local stone, dark, roof, ban, gold, wood = C(152, 152, 162), C(106, 106, 118), C(52, 74, 128), C(176, 34, 44), C(244, 196, 76), C(96, 66, 42)
  local function w(name, size, off, col, mat, shape) return weld(root, name, size, CC * off, col, mat or M.Cobblestone, shape) end
  w("Plat", V3(40, 12, 40), CF(0, -6, 0), dark)
  w("WallF", V3(36, 22, 4), CF(0, 11, -18), stone)
  for i = -4, 4 do w("Merlon", V3(2.4, 2.4, 4.4), CF(i * 4.1, 23.2, -18), dark) end
  for s = -1, 1, 2 do
    w("WallS", V3(4, 18, 34), CF(s * 18, 9, -1), stone)
    for i = -3, 3 do w("Merlon", V3(4.4, 2.2, 2.4), CF(s * 18, 19.1, -1 + i * 4.6), dark) end
  end
  w("WallB", V3(36, 18, 4), CF(0, 9, 16), stone)
  w("Walk", V3(32, 1, 11), CF(0, 21.5, -12.5), dark)
  for _, o in ipairs({{18, -18}, {18, 16}, {-18, 16}}) do
    w("Turret", V3(30, 7, 7), CF(o[1], 15, o[2]) * ZR, stone, M.Cobblestone, Enum.PartType.Cylinder)
    for k = 0, 3 do w("TRoof", V3(2.4, 8.4 - k * 2, 8.4 - k * 2), CF(o[1], 31.2 + k * 2.2, o[2]) * ZR, roof, M.Slate, Enum.PartType.Cylinder) end
    w("Pole", V3(0.3, 6, 0.3), CF(o[1], 42, o[2]), dark, M.Metal); w("Flag", V3(0.15, 2, 3.4), CF(o[1], 43.6, o[2] + 1.7), ban, M.Fabric)
  end
  w("Keep", V3(22, 34, 20), CF(2, 17, 3), stone)
  w("KeepTop", V3(23.4, 1.6, 21.4), CF(2, 34.6, 3), dark)
  for k = 0, 4 do w("KRoof", V3(24 - k * 5, 2.4, 22 - k * 4.4), CF(2, 36.4 + k * 2.3, 3), roof, M.Slate) end
  for i = -1, 1 do local wn = w("Window", V3(1.6, 3, 0.3), CF(2 + i * 6, 29, -7.1), C(236, 178, 96), M.SmoothPlastic); wn.CastShadow = false end
  w("Door", V3(5, 7.5, 0.5), CF(0, 25.8, -7.2), C(52, 38, 30), M.Wood)
  -- the king's balcony
  w("Balc", V3(14, 1, 7.5), CF(0, 23.5, -21.6), dark)
  w("BalcUnder", V3(12, 1.4, 5), CF(0, 22.4, -21), stone)
  w("Rail", V3(14, 0.5, 0.5), CF(0, 26.6, -25.1), gold, M.Metal)
  for i = -3, 3 do w("RailPost", V3(0.45, 2.4, 0.45), CF(i * 2.25, 25.3, -25.1), gold, M.Metal) end
  for s = -1, 1, 2 do w("RailS", V3(0.5, 0.5, 4), CF(s * 6.9, 26.6, -23.2), gold, M.Metal); w("Banner", V3(3, 6, 0.2), CF(s * 5.2, 20.4, -25.5), ban, M.Fabric) end
  -- beams and chains for the cages
  local top = K.CAGEY + K.CAGE.Y + 2.4
  for i, x in ipairs(K.CAGEX) do
    if i ~= 3 then w("Beam", V3(1, 1, 14), CF(x, 20.6, -24.5), wood, M.Wood) else w("Beam", V3(1, 1, 7), CF(x, 22.4, -27.6), wood, M.Wood) end
    local hi = (i == 3) and 22 or 20.2
    w("Chain", V3(0.35, hi - top, 0.35), CF(x, (hi + top) / 2, K.CAGEZ), C(60, 60, 68), M.Metal)
  end
  -- the tallest tower: a gold-rimmed glass tank; the stone shell around it is separate pieces
  local tw = K.TOWER
  local GR, TH = K.GLASSR, K.TOWH
  w("TowerFoot", V3(14, 2 * GR + 3, 2 * GR + 3), CF(tw.X, -7, tw.Z) * ZR, dark, M.Cobblestone, Enum.PartType.Cylinder)
  local gl = w("Glass", V3(TH, 2 * GR, 2 * GR), CF(tw.X, TH / 2, tw.Z) * ZR, C(176, 232, 242), M.SmoothPlastic, Enum.PartType.Cylinder); gl.Transparency = 0.72; gl.Reflectance = 0.12; gl.CastShadow = false
  w("GRim0", V3(1.3, 2 * GR + 0.9, 2 * GR + 0.9), CF(tw.X, 0.65, tw.Z) * ZR, gold, M.Metal, Enum.PartType.Cylinder)
  w("GRim1", V3(1.3, 2 * GR + 0.9, 2 * GR + 0.9), CF(tw.X, TH - 0.65, tw.Z) * ZR, gold, M.Metal, Enum.PartType.Cylinder)
  w("GDome", V3(2 * GR, 2 * GR, 2 * GR), CF(tw.X, TH, tw.Z), gold, M.Metal, Enum.PartType.Ball)
  local d = K.TDIR; local side = V3(-d.Z, 0, d.X)
  local zig = {{0, 30, 0, 9, 14}, {1.2, 38, 0, 8, -20}, {-0.6, 45, 0, 8, 22}, {0.9, 22, 0, 8, -16}, {-1.0, 14, 0, 9, 12}, {0.4, 52, 0, 7, -10}}
  for i, z in ipairs(zig) do
    for _, kind in ipairs({"S", "G"}) do
      local r = (kind == "S") and (K.TOWR + 0.35) or (GR + 0.12)
      local at = V3(tw.X, z[2], tw.Z) + d * r + side * z[1]
      local c = w(kind .. "Crack" .. i, V3(0.5, z[4], 0.22), CFrame.lookAt(at, at + d) * CFrame.Angles(0, 0, rad(z[5])), (kind == "S") and C(255, 214, 120) or C(255, 255, 255), M.Neon)
      c.Transparency = 1; c.CastShadow = false
    end
  end
  local n = 0
  local function piece(size, rel, col, mat, shape)
    n += 1
    local p = G.part("Shell" .. n, size, CC * rel, col, mat or M.Cobblestone, shape); p:SetAttribute("Rel", rel); return p
  end
  for ring = 0, 6 do
    for sg = 0, 7 do
      local a = (sg + (ring % 2) * 0.5) / 8 * 6.2832
      piece(V3(5.7, 10.1, 2.2), CF(tw.X, ring * 10 + 1, tw.Z) * CFrame.Angles(0, a, 0) * CF(0, 0, -(K.TOWR - 0.9)), ((ring * 8 + sg) % 3 == 0) and dark or stone)
    end
  end
  for k = 0, 5 do piece(V3(2.4, 16.5 - k * 2.9, 16.5 - k * 2.9), CF(tw.X, 67.2 + k * 2.4, tw.Z) * ZR, roof, M.Slate, Enum.PartType.Cylinder) end
  for _, y in ipairs({24, 31}) do piece(V3(1.1, 2 * K.TOWR + 1.1, 2 * K.TOWR + 1.1), CF(tw.X, y, tw.Z) * ZR, C(48, 48, 56), M.Metal, Enum.PartType.Cylinder) end
  local lk = V3(tw.X, 27.5, tw.Z) + d * (K.TOWR + 1.1)
  piece(V3(4.2, 5, 1.6), CFrame.lookAt(lk, lk + d), gold, M.Metal)
  piece(V3(0.7, 3.4, 3.4), CFrame.lookAt(lk + V3(0, 3, 0), lk + V3(0, 3, 0) + d) * CFrame.Angles(0, rad(90), 0), C(60, 60, 68), M.Metal, Enum.PartType.Cylinder)
  root:SetAttribute("NShell", n)
  -- gold rays for the reveal
  for i = 1, 9 do local r = G.part("Ray" .. i, V3(1.2, 1.2, 170), CF(0, -400, 0), C(255, 226, 140), M.Neon); r.Transparency = 1; r.CastShadow = false end
  return root
end
-- ===== gold display cages =====
function G.goldCage(name, scale)
  local m = Instance.new("Model"); m.Name = name
  local gold, dk = C(246, 198, 74), C(176, 126, 44)
  local W, Hh, D = K.CAGE.X, K.CAGE.Y, K.CAGE.Z
  local O = CF(0, 300, 0)
  local base = G.part("Base", V3(W + 0.5, 0.5, D + 0.5), O, dk, M.Metal, nil, m)
  local function w(nm, size, off, col, shape, root) root = root or base; return weld(root, nm, size, root.CFrame * off, col or gold, M.Metal, shape, m) end
  for s = -1, 1, 2 do w("TopX", V3(W + 0.5, 0.45, 0.5), CF(0, Hh, s * D / 2), dk); w("TopZ", V3(0.5, 0.45, D + 0.5), CF(s * W / 2, Hh, 0), dk) end
  for i = -1, 1 do w("TopBar", V3(0.2, 0.2, D), CF(i * W / 4, Hh, 0)) end
  w("TopMid", V3(W, 0.2, 0.2), CF(0, Hh, 0))
  local dm = w("Dome", V3(1.9, 1.3, 1.9), CF(0, Hh + 0.5, 0), gold); local mh = Instance.new("SpecialMesh"); mh.MeshType = Enum.MeshType.Sphere; mh.Parent = dm
  w("Ring", V3(0.4, 1.5, 1.5), CF(0, Hh + 2.1, 0), gold, Enum.PartType.Cylinder)
  for _, sd in ipairs({{1, 1}, {1, -1}, {-1, 1}, {-1, -1}}) do w("Post", V3(0.5, Hh, 0.5), CF(sd[1] * W / 2, Hh / 2, sd[2] * D / 2)) end
  for i = 1, 4 do w("Bar", V3(0.2, Hh, 0.2), CF((i / 5 - 0.5) * W, Hh / 2, D / 2)) end
  for i = 1, 3 do for s = -1, 1, 2 do w("Bar", V3(0.2, Hh, 0.2), CF(s * W / 2, Hh / 2, (i / 4 - 0.5) * D)) end end
  w("Plaque", V3(3.8, 1.1, 0.25), CF(0, -0.95, -D / 2 - 0.1), gold)
  local door = G.part("Door", V3(0.3, Hh - 0.4, 0.3), O * CF(-W / 2, Hh / 2 + 0.1, -D / 2), gold, M.Metal, nil, m); door:SetAttribute("Rel", CF(-W / 2, Hh / 2 + 0.1, -D / 2))
  for i = 1, 4 do w("DBar", V3(0.2, Hh - 0.6, 0.2), CF(i / 5 * W, 0, 0), gold, nil, door) end
  w("DTop", V3(W, 0.3, 0.3), CF(W / 2, Hh / 2 - 0.4, 0), gold, nil, door); w("DBot", V3(W, 0.3, 0.3), CF(W / 2, -Hh / 2 + 0.4, 0), gold, nil, door)
  local l = Instance.new("PointLight"); l.Color = C(255, 214, 120); l.Range = 14; l.Brightness = 1.2; l.Shadows = false; l.Parent = base
  if not scale then aura(base, "CageGlint", {col = C(255, 238, 160), s0 = 1.3, s1 = 0.1, a0 = 0, l0 = 0.4, l1 = 0.8, v0 = 0.5, v1 = 2, spread = 180, le = 1, li = 0, tex = SPARK, shape = Enum.ParticleEmitterShape.Box}, 5) end
  m.PrimaryPart = base
  if scale and scale ~= 1 then m:ScaleTo(scale); door:SetAttribute("Rel", CF(-W / 2 * scale, (Hh / 2 + 0.1) * scale, -D / 2 * scale)) end
  m:SetAttribute("Sc", scale or 1)
  m.Parent = stage(); return m
end
local PETS = {{"Griffin", 0.36, 20}, {"Phoenix", 0.4, -15}, false, {"Unicorn", 0.62, 25}, {"WarBear", 0.66, -20}}
function G.cages()
  for i = 1, 5 do
    G.goldCage("Cage" .. i)
    local p = PETS[i]
    if p then
      local m = G.creature(p[1], CF(0, 300, i * 30), "Pet" .. i); strip(m, SADDLE)
      m:ScaleTo(m:GetScale() * p[2]); m:PivotTo(CF(0, 300, i * 30)); m:SetAttribute("Yaw", p[3])
      local root = m.PrimaryPart or m:FindFirstChild("Root")
      if root then
        if p[1] == "Phoenix" then aura(root, "PhFire", {col = C(255, 150, 50), s0 = 1.4, s1 = 0.2, a0 = 0.2, l0 = 0.4, l1 = 0.9, v0 = 2, v1 = 5, spread = 40, le = 1, li = 0, acc = V3(0, 8, 0)}, 22); glow(m, C(255, 170, 60), 0.4, 0.9)
        elseif p[1] == "Unicorn" then aura(root, "UnSpark", {col = C(255, 220, 255), s0 = 0.9, s1 = 0.1, a0 = 0, l0 = 0.6, l1 = 1.2, v0 = 1, v1 = 3, spread = 180, le = 1, li = 0, tex = SPARK}, 14); glow(m, C(236, 190, 255), 0.4, 0.92)
        elseif p[1] == "Griffin" then aura(root, "GrSpark", {col = C(255, 226, 130), s0 = 0.8, s1 = 0.1, a0 = 0, l0 = 0.6, l1 = 1.1, v0 = 1, v1 = 3, spread = 180, le = 1, li = 0, tex = SPARK}, 8)
        else aura(root, "BrSpark", {col = C(255, 120, 100), s0 = 0.8, s1 = 0.1, a0 = 0, l0 = 0.6, l1 = 1.1, v0 = 1, v1 = 3, spread = 180, le = 1, li = 0, tex = SPARK}, 6) end
      end
    end
  end
  G.tag("TagP2", "1 IN 8,000,000", "rainbow", 5.6, 1.25); G.tag("TagP4", "1 IN 2,000,000", "purple", 5.6, 1.25); G.tag("TagH", "ONE OF ONE", "rainbow", 5.6, 1.35)
  G.goldCage("SerpCage", 3.4)
end
-- ===== sixty years of goldfish =====
function G.goldfish()
  local f = Instance.new("Folder"); f.Name = "GoldFish"
  local rng = Random.new(21)
  for i = 1, K.NFISH do
    local s = rng:NextNumber(0.8, 1.25)
    local col = (i % 9 == 0) and C(255, 236, 214) or C(255, rng:NextInteger(118, 170), rng:NextInteger(30, 60))
    local b = Instance.new("Part"); b.Name = "B" .. i; b.Anchored = true; b.CanCollide = false; b.CanQuery = false; b.CanTouch = false; b.CastShadow = false
    b.Size = V3(0.85, 1.05, 1.9) * s; b.Color = col; b.Material = M.SmoothPlastic; b.CFrame = CF(i, -300, 0)
    local mh = Instance.new("SpecialMesh"); mh.MeshType = Enum.MeshType.Sphere; mh.Parent = b
    local tl = Instance.new("Part"); tl.Name = "T" .. i; tl.Anchored = true; tl.CanCollide = false; tl.CanQuery = false; tl.CanTouch = false; tl.CastShadow = false
    tl.Size = V3(0.14, 1.0, 0.75) * s; tl.Color = col:Lerp(C(255, 255, 255), 0.25); tl.Material = M.SmoothPlastic; tl.CFrame = CF(i, -302, 0)
    b:SetAttribute("S", s); b.Parent = f; tl.Parent = f
    if i % 40 == 0 then task.wait() end
  end
  f.Parent = stage()
  for i = 1, 24 do G.tag("FT" .. i, "1 IN 2", "grey", 2.6, 0.85) end
  G.fishModel("StareFish", C(255, 140, 40), 2.6)
  G.fishModel("CrownFish", C(255, 150, 44), 0.8)
  G.tag("TagG", "1 IN 2", "grey", 3.2, 1.0)
end
-- ===== the king's last roll: only ever a shadow =====
function G.shadow()
  local m = Instance.new("Model"); m.Name = "Shadow"
  local blk = C(8, 10, 16)
  local O = CF(13930, -700, -700)
  local root = G.part("Root", V3(4, 4, 4), O, blk, M.SmoothPlastic, nil, m); root.Transparency = 1
  local function e(nm, size, off, col, mat) local p = ell(nm, size, O * off, col or blk, mat or M.SmoothPlastic, m); p.CastShadow = false; return p end
  e("Dome", V3(380, 440, 300), CF(0, 150, 0))
  e("Brow", V3(300, 90, 120), CF(0, 285, 120))
  for s = -1, 1, 2 do
    e("Eye", V3(48, 20, 14), CF(s * 72, 248, 146) * CFrame.Angles(0, 0, s * rad(14)), C(255, 44, 28), M.Neon)
    local h = G.part("Horn", V3(36, 210, 36), O * CF(s * 132, 390, -10) * CFrame.Angles(0, 0, s * rad(-22)), blk, M.SmoothPlastic, nil, m); h.CastShadow = false
    local h2 = G.part("Horn2", V3(22, 120, 22), O * CF(s * 190, 520, -10) * CFrame.Angles(0, 0, s * rad(-48)), blk, M.SmoothPlastic, nil, m); h2.CastShadow = false
  end
  for i = -3, 3 do local sp = G.part("Spine", V3(24, 100 - math.abs(i) * 14, 24), O * CF(i * 44, 372 - math.abs(i) * 20, -30), blk, M.SmoothPlastic, nil, m); sp.CastShadow = false end
  m.PrimaryPart = root; m.Parent = stage()
  m:SetAttribute("Base", O)
  local sa = G.part("ShadowAura", V3(420, 30, 200), O * CF(0, 60, 120), blk, M.SmoothPlastic, nil, m); sa.Transparency = 1
  G.emitter("ShadowMote", sa.CFrame, {rate = 0, col = C(255, 60, 40), s0 = 16, s1 = 2, a0 = 0.2, l0 = 2, l1 = 4, v0 = 20, v1 = 60, spread = 20, le = 1, li = 0, tex = SPARK, shape = Enum.ParticleEmitterShape.Box}, sa)
  G.tag("TagX", "ONE OF ONE", "dark", 300, 64)
  return m
end
-- ===== effects that every shot can reach for =====
function G.fx()
  local white, foam = C(240, 250, 255), C(214, 240, 248)
  for i = 1, 8 do G.emitter("RimFall" .. i, CF(0, 300, 0), {rate = 0, col = white, s0 = 5, s1 = 11, a0 = 0.2, l0 = 1.2, l1 = 2.0, v0 = 4, v1 = 12, spread = 25, dir = Enum.NormalId.Bottom, acc = V3(0, -60, 0)}) end
  for i = 1, 6 do local p = G.emitter("Spray" .. i, CF(0, 300, 0), {rate = 0, col = white, s0 = 6, s1 = 16, a0 = 0.25, l0 = 1.0, l1 = 2.2, v0 = 14, v1 = 34, spread = 55, acc = V3(0, -40, 0), shape = Enum.ParticleEmitterShape.Box}); p.Size = V3(40, 1, 40) end
  local wv = G.part("RWave", V3(190, 6, 9), CF(0, 300, 0), C(196, 232, 240), M.SmoothPlastic); wv.Transparency = 1; wv.CastShadow = false
  G.emitter("RWaveFoam", CF(0, 300, 0), {rate = 0, col = white, s0 = 3, s1 = 8, a0 = 0.25, l0 = 0.5, l1 = 1.1, v0 = 4, v1 = 12, spread = 50, shape = Enum.ParticleEmitterShape.Box}, nil)
  local qs = G.emitter("QuaySplash", CF(14022, -3, -40), {rate = 0, col = white, s0 = 4, s1 = 11, a0 = 0.25, l0 = 0.8, l1 = 1.6, v0 = 22, v1 = 44, spread = 40, acc = V3(0, -60, 0), shape = Enum.ParticleEmitterShape.Box}); qs.Size = V3(60, 1, 6)
  local rs = G.emitter("RiseSpray", CF(13981, -6, -55), {rate = 0, col = white, s0 = 5, s1 = 14, a0 = 0.25, l0 = 1.0, l1 = 2.2, v0 = 16, v1 = 38, spread = 45, acc = V3(0, -40, 0), shape = Enum.ParticleEmitterShape.Box}); rs.Size = V3(22, 1, 22)
  local fs = G.emitter("FlopSplash", CF(13968, -6, -160), {rate = 0, col = white, s0 = 7, s1 = 18, a0 = 0.25, l0 = 1.0, l1 = 2.4, v0 = 20, v1 = 46, spread = 50, acc = V3(0, -50, 0), shape = Enum.ParticleEmitterShape.Box}); fs.Size = V3(60, 1, 50)
  G.emitter("KnockDust", CF(0, 300, 0), {rate = 0, col = C(210, 205, 195), s0 = 2, s1 = 7, a0 = 0.3, l0 = 0.7, l1 = 1.6, v0 = 8, v1 = 22, spread = 70, acc = V3(0, -8, 0)})
  for i = 1, 3 do local p = G.emitter("FallFoam" .. i, CF(0, 300, 0), {rate = 0, col = foam, s0 = 4, s1 = 10, a0 = 0.2, l0 = 0.9, l1 = 1.6, v0 = 6, v1 = 18, spread = 30, dir = Enum.NormalId.Bottom, acc = V3(0, -50, 0), shape = Enum.ParticleEmitterShape.Box}); p.Size = V3(10, 2, 6) end
  for i = 1, 3 do local sh = G.part("FallSheet" .. i, V3(9, 1, 1), CF(0, 300, 0), C(120, 206, 224), M.SmoothPlastic); sh.Transparency = 1; sh.CastShadow = false; sh.Reflectance = 0.1 end
  G.emitter("Bubbles", CF(0, 300, 0), {rate = 0, col = white, s0 = 0.8, s1 = 2.2, a0 = 0.15, l0 = 0.8, l1 = 1.5, v0 = 3, v1 = 8, spread = 25, acc = V3(0, 6, 0)})
  for i = 1, 5 do G.emitter("Pop" .. i, CF(0, 300, 0), {rate = 0, col = C(255, 226, 130), s0 = 0.8, s1 = 0.2, a0 = 0, l0 = 0.4, l1 = 0.8, v0 = 10, v1 = 22, spread = 180, le = 1, tex = "rbxasset://textures/particles/sparkles_main.dds", acc = V3(0, -20, 0)}) end
  G.emitter("Glint", CF(0, 300, 0), {rate = 0, col = C(255, 240, 170), s0 = 2.4, s1 = 0.4, a0 = 0, l0 = 0.3, l1 = 0.6, v0 = 0, v1 = 1, spread = 180, le = 1, tex = "rbxasset://textures/particles/sparkles_main.dds"})
  local sw = G.part("SitWave", V3(0.6, 20, 20), CF(0, 300, 0), white, M.SmoothPlastic, Enum.PartType.Cylinder); sw.Transparency = 1; sw.CastShadow = false
  local sr = Instance.new("Model"); sr.Name = "ShockRing"
  local sc = G.part("Center", V3(0.2, 0.2, 0.2), CF(0, 300, 0), C(0, 0, 0), M.SmoothPlastic, nil, sr); sc.Transparency = 1
  for i = 1, 48 do
    local a = i / 48 * 6.2832
    local sp = G.part("Seg", V3(1.45, 0.25, 0.55), CF(0, 300, 0) * CFrame.Angles(0, a, 0) * CF(0, 0, -10), C(255, 220, 120), M.Neon, nil, sr); sp.CastShadow = false; sp.Transparency = 1
  end
  sr.PrimaryPart = sc; sr.Parent = stage()
  local gl = G.part("HeroGlow", V3(0.2, 0.2, 0.2), CF(0, 300, 0), C(0, 0, 0)); gl.Transparency = 1
  local l = Instance.new("PointLight"); l.Color = C(255, 205, 90); l.Range = 46; l.Brightness = 0; l.Shadows = false; l.Parent = gl
  -- "one of one": rainbow motes around the hero (the timeline moves this to him and turns it on)
  local ha = G.emitter("HeroAura", CF(0, 300, 0), {rate = 0, col = C(255, 255, 255), s0 = 0.9, s1 = 0.1, a0 = 0, l0 = 0.7, l1 = 1.3, v0 = 2, v1 = 5, spread = 30, le = 1, li = 0, tex = SPARK, acc = V3(0, 4, 0), shape = Enum.ParticleEmitterShape.Box}); ha.Size = V3(3.4, 0.4, 3.4)
  local pe = ha:FindFirstChild("HeroAuraPE"); if pe then pe.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C(255, 90, 110)), ColorSequenceKeypoint.new(0.25, C(255, 220, 80)), ColorSequenceKeypoint.new(0.5, C(90, 240, 130)), ColorSequenceKeypoint.new(0.75, C(80, 160, 255)), ColorSequenceKeypoint.new(1, C(210, 110, 255))}) end
  local hl = Instance.new("PointLight"); hl.Color = C(255, 214, 120); hl.Range = 14; hl.Brightness = 0; hl.Shadows = false; hl.Parent = ha
  local ts = G.emitter("TankSpark", CF(0, 300, 0), {rate = 0, col = C(255, 232, 140), s0 = 1.8, s1 = 0.1, a0 = 0, l0 = 0.8, l1 = 1.6, v0 = 2, v1 = 8, spread = 180, le = 1, li = 0, tex = SPARK, shape = Enum.ParticleEmitterShape.Box}); ts.Size = V3(16, 60, 16)
  -- the last coin, with a shooting-star trail
  local c = G.coin("LastCoin"); c.Size = V3(0.3, 2.2, 2.2)
  local a0 = Instance.new("Attachment"); a0.Position = V3(0, 1.1, 0); a0.Parent = c
  local a1 = Instance.new("Attachment"); a1.Position = V3(0, -1.1, 0); a1.Parent = c
  local tr = Instance.new("Trail"); tr.Attachment0 = a0; tr.Attachment1 = a1; tr.Lifetime = 1.1; tr.LightEmission = 1; tr.FaceCamera = true; tr.Enabled = false
  tr.Color = ColorSequence.new(C(255, 244, 190), C(255, 170, 60)); tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
  tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 0.05)}); tr.Parent = c
  G.emitter("CoinSpark", CF(0, 300, 0), {rate = 0, col = C(255, 236, 150), s0 = 1.2, s1 = 0.1, a0 = 0, l0 = 0.3, l1 = 0.7, v0 = 1, v1 = 5, spread = 180, le = 1, tex = "rbxasset://textures/particles/sparkles_main.dds"})
  for i = 1, 4 do G.coin("Coin" .. i); G.ring("Ring" .. i) end
  G.ring("LastRing")
  local wall = G.part("SeaWall", V3(1400, 60, 30), CF(13880, -400, -500), C(58, 118, 130), M.SmoothPlastic); wall.Transparency = 1; wall.CastShadow = false; wall.Reflectance = 0.08
  local wf = G.emitter("SeaWallFoam", CF(13880, -400, -500), {rate = 0, col = white, s0 = 14, s1 = 30, a0 = 0.3, l0 = 1.5, l1 = 3, v0 = 6, v1 = 20, spread = 40, shape = Enum.ParticleEmitterShape.Box}); wf.Size = V3(900, 4, 20)
end
-- ===== tags =====
function G.tags()
  G.tag("TagL", "1 IN 10,000,000", "rainbow", 60, 11)
  G.tag("TagT", "1 IN 1,000,000,000", "purple", 120, 17)
  G.tag("TagO", "ONE OF ONE", "rainbow", 13, 3.4)
  G.tag("TagS", "1 IN 10,000", "blue", 7, 1.6)
  for i = 1, 3 do G.tag("Tag" .. i, i == 2 and "1 IN 3" or "1 IN 2", "grey", 4, 1.25) end
end
-- ===== shots: one stage for the whole video; the ending drains the bay =====
local function base(full)
  G.water(full)
  workspace.Terrain.WaterTransparency = 0.34
  if not full then G.seabed(); G.slab() end
end
local function all(drained)
  base(not drained)
  G.farSea(); G.turtle(); G.castle(); task.wait(); G.cages(); G.goldfish(); task.wait(); G.lev(); task.wait()
  G.fx(); G.tags(); G.shadow()
  local hero = G.hero(14010, -17.5, 0, -1); glow(hero, C(255, 220, 120), 0.2, 1).Enabled = false
  hip(G.cast("King", 13886, -183, 0, "King", 46))
  G.kids(); G.prince(); G.crowd()
  G.serpent(ycf(14022, -30, -31, 180), 1.6)
  local cols = {C(240, 140, 60), C(120, 170, 110), C(250, 200, 80)}
  for i = 1, 3 do if i == 2 then local t = G.creature("Turtle", ycf(14025, -40, -24, 180), "Fish2"); t:ScaleTo(t:GetScale() * 2.0) else G.fishModel("Fish" .. i, cols[i], 1.6) end end
end
for n = 1, 60 do S[n] = function() all(false) end end
for n = 61, 65 do S[n] = function() all(true) end end
-- ===================== Part 3: I BEAT THE WHOLE SEA WITH ONE COIN =====================
local ROOT3 = V3(13950, -30, -440)             -- between the sea giant's feet (its surf base sits in the sand)
local SROOT = V3(13950, -30, -680)             -- the star giant
local KING3 = V3(14035, -8, -150)              -- the king's spot in the east shallows
local white3 = C(240, 250, 255)
local BOX = Enum.ParticleEmitterShape.Box
TAGSTYLE.inf = {bg = {C(255, 255, 255), C(255, 214, 110)}, fg = C(40, 28, 90), st = C(255, 255, 255)}
TAGSTYLE.name = {bg = {C(255, 255, 255), C(224, 232, 246)}, fg = C(24, 28, 40), st = C(255, 255, 255)}
local function pe(part, name) return part:FindFirstChild(name .. "PE") end
local function hlight(m, name, col, outT, fillT, top)
  local h = Instance.new("Highlight"); h.Name = name; h.Adornee = m
  h.DepthMode = top and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
  h.OutlineColor = col; h.OutlineTransparency = outT; h.FillColor = col; h.FillTransparency = fillT; h.Parent = m
  return h
end
-- the giants: statues from ServerStorage.Lev3Bank (the timeline shows the ones a shot needs)
function G.giants3()
  local bank = game.ServerStorage:FindFirstChild("Lev3Bank"); if not bank then warn("Lev3Stage: no Lev3Bank"); return end
  local function take(src, as)
    local s = bank:FindFirstChild(src); if not s then warn("Lev3Stage: bank has no " .. src); return nil end
    local m = s:Clone(); m.Name = as
    local sk = m:FindFirstChild("Skin", true)
    if sk then sk:SetAttribute("Rel", m:GetPivot():ToObjectSpace(sk.CFrame)); sk:SetAttribute("Size0", sk.Size) end
    return m, sk
  end
  local function eyes(m, col, size)
    local piv = m:GetPivot()
    for _, a in ipairs({"EyeA", "EyeB"}) do
      local e = G.part(a, V3(size, size, size), CF(piv * (m:GetAttribute(a) or V3(0, 500, 60))), col, M.Neon, Enum.PartType.Ball, m); e.CastShadow = false
      local l = Instance.new("PointLight"); l.Color = col; l.Range = 60; l.Brightness = 3; l.Shadows = false; l.Parent = e
    end
  end
  for _, nm in ipairs({"GStand", "GHold"}) do
    local m = take(nm, nm)
    if m then
      local piv = m:GetPivot()
      eyes(m, C(255, 70, 48), 22)
      local ft = G.part("Surf", V3(330, 6, 330), CF(piv.Position + V3(0, 14, 0)), white3, M.SmoothPlastic, nil, m); ft.Transparency = 1
      aura(ft, "SurfFoam", {col = white3, s0 = 22, s1 = 50, a0 = 0.3, l0 = 2, l1 = 3.6, v0 = 4, v1 = 14, spread = 70, acc = V3(0, -6, 0), shape = BOX}, 26)
      local ch = G.part("Mist", V3(260, 120, 160), CF(piv * (m:GetAttribute("Heart") or V3(0, 400, 30))), white3, M.SmoothPlastic, nil, m); ch.Transparency = 1
      aura(ch, "MistFall", {col = C(214, 244, 252), s0 = 10, s1 = 26, a0 = 0.55, l0 = 2.4, l1 = 4, v0 = 2, v1 = 8, spread = 20, dir = Enum.NormalId.Bottom, acc = V3(0, -22, 0), shape = BOX}, 16)
      local h = m:FindFirstChild("Rim"); if h then h.Adornee = m; h.OutlineTransparency = 0.2; h.FillColor = C(110, 226, 240); h.FillTransparency = 0.9 end
      m:PivotTo(CF(ROOT3 + V3(0, -3000, 0))); m.Parent = stage(); task.wait()
    end
  end
  for _, nm in ipairs({"GHand", "SHand"}) do
    local m, sk = take("GHand", nm)
    if m then
      local h = m:FindFirstChild("Rim")
      if nm == "SHand" then
        if sk then sk.Color = C(92, 82, 214); sk.Material = M.Neon; sk.Reflectance = 0 end
        if h then h.Adornee = m; h.OutlineColor = C(214, 200, 255); h.OutlineTransparency = 0.25; h.FillColor = C(70, 50, 170); h.FillTransparency = 0.88 end
        local pm = G.part("Motes", V3(110, 30, 130), m:GetPivot() * CF(0, 60, 10), white3, M.SmoothPlastic, nil, m); pm.Transparency = 1
        aura(pm, "HandStars", {col = C(255, 244, 210), s0 = 4, s1 = 0.4, a0 = 0, l0 = 0.8, l1 = 1.8, v0 = 1, v1 = 6, spread = 180, le = 1, li = 0, tex = SPARK, shape = BOX}, 30)
      else
        local pm = G.part("Drip", V3(90, 4, 110), m:GetPivot() * CF(0, 70, 20), white3, M.SmoothPlastic, nil, m); pm.Transparency = 1
        aura(pm, "HandDrip", {col = C(214, 244, 252), s0 = 5, s1 = 12, a0 = 0.5, l0 = 1.4, l1 = 2.4, v0 = 2, v1 = 7, spread = 20, dir = Enum.NormalId.Bottom, acc = V3(0, -30, 0), shape = BOX}, 16)
        if h then h.Adornee = m; h.OutlineTransparency = 0.2; h.FillColor = C(110, 226, 240); h.FillTransparency = 0.9 end
      end
      m:PivotTo(CF(ROOT3 + V3(0, -3000, 0))); m.Parent = stage(); task.wait()
    end
  end
  local s, ssk = take("SStand", "SStand")
  if s then
    local K = 1.33
    s:ScaleTo(s:GetScale() * K)
    if ssk then ssk.TextureID = ""; ssk.Material = M.Neon; ssk.Color = C(42, 34, 124); ssk.Reflectance = 0 end
    for _, a in ipairs({"Top", "Head", "EyeA", "EyeB", "Heart", "HandA", "HandB", "ShA"}) do local v = s:GetAttribute(a); if v then s:SetAttribute(a, v * K) end end
    if ssk then ssk:SetAttribute("Rel", s:GetPivot():ToObjectSpace(ssk.CFrame)); ssk:SetAttribute("Size0", ssk.Size) end
    local piv = s:GetPivot()
    eyes(s, C(255, 252, 236), 84)
    local bd = G.part("Body", V3(500, 1700, 400), CF(piv * V3(0, 930, 26)), white3, M.SmoothPlastic, nil, s); bd.Transparency = 1
    aura(bd, "BodyStars", {col = C(255, 246, 220), s0 = 9, s1 = 0.6, a0 = 0, l0 = 1.2, l1 = 2.6, v0 = 1, v1 = 6, spread = 180, le = 1, li = 0, tex = SPARK, shape = BOX}, 60)
    local ft = G.part("Mist", V3(520, 8, 520), CF(piv.Position + V3(0, 16, 0)), white3, M.SmoothPlastic, nil, s); ft.Transparency = 1
    aura(ft, "FootMist", {col = C(196, 190, 255), s0 = 40, s1 = 90, a0 = 0.55, l0 = 2.4, l1 = 4, v0 = 3, v1 = 12, spread = 80, shape = BOX}, 16)
    local h = s:FindFirstChild("Rim"); if h then h.Adornee = s; h.OutlineColor = C(206, 214, 255); h.OutlineTransparency = 0.05; h.FillColor = C(150, 132, 255); h.FillTransparency = 0.66 end
    s:PivotTo(CF(SROOT + V3(0, -4000, 0))); s.Parent = stage(); task.wait()
  end
  -- the stretched arms that join a hand to its giant
  for _, nm in ipairs({"GArm", "SArm"}) do
    local m = Instance.new("Model"); m.Name = nm
    for i = 1, 2 do
      local p = ell("A" .. i, V3(70, 200, 70), CF(0, -3000, i * 100), nm == "GArm" and C(18, 128, 164) or C(70, 60, 176), nm == "GArm" and M.Glass or M.Neon, m)
      p.CastShadow = false; p.Reflectance = (nm == "GArm") and 0.12 or 0
    end
    if nm == "GArm" then hlight(m, "Rim", C(200, 248, 255), 0.2, 0.9) else hlight(m, "Rim", C(214, 200, 255), 0.25, 0.88) end
    m.Parent = stage()
  end
end
-- the foam crown (it can be bitten off and it grows back), and the ships in the giant's chest
function G.crown3()
  local m = Instance.new("Model"); m.Name = "GCrown"
  for i = 1, 10 do
    local b = ell("B" .. i, V3(42, 36, 42), CF(i * 50, -3000, 0), (i <= 8) and C(150, 226, 255) or white3, (i <= 8) and M.Neon or M.SmoothPlastic, m); b.CastShadow = false
  end
  m.Parent = stage()
  G.emitter("CrownPop", CF(0, -900, 0), {rate = 0, col = white3, s0 = 12, s1 = 34, a0 = 0.25, l0 = 0.8, l1 = 1.8, v0 = 20, v1 = 60, spread = 80, acc = V3(0, -40, 0)})
  local sm = Instance.new("Model"); sm.Name = "Ships"
  local sl = Instance.new("Model"); sl.Name = "ShipSails"
  for i = 1, 3 do
    local s = Instance.new("Model"); s.Name = "Ship" .. i
    local wood, sail = C(120, 78, 44), C(244, 238, 222)
    local s2 = Instance.new("Model"); s2.Name = "Sails" .. i
    local hull = G.part("Hull", V3(16, 10, 56), CF(i * 200, -3000, 0), wood, M.Wood, nil, s)
    local bow = Instance.new("WedgePart"); bow.Name = "Bow"; bow.Anchored = true; bow.CanCollide = false; bow.CanQuery = false; bow.Size = V3(16, 10, 16); bow.Color = wood; bow.Material = M.Wood
    bow.CFrame = hull.CFrame * CF(0, 0, -36) * CFrame.Angles(0, rad(180), 0); bow.Parent = s
    G.part("Deck", V3(18, 4, 20), hull.CFrame * CF(0, 6, 20), wood:Lerp(C(0, 0, 0), 0.2), M.Wood, nil, s)
    for k, z in ipairs({-12, 8}) do
      G.part("Mast", V3(2, 46 - k * 6, 2), hull.CFrame * CF(0, 26 - k * 3, z), wood, M.Wood, nil, s)
      G.part("Sail", V3(26, 22, 1.4), hull.CFrame * CF(0, 30 - k * 3, z - 1.6), sail, M.Fabric, nil, s2)
      G.part("Sail2", V3(20, 12, 1.4), hull.CFrame * CF(0, 46 - k * 4, z - 1.6), sail, M.Fabric, nil, s2)
    end
    for _, d in ipairs(s:GetChildren()) do d.CastShadow = false end
    for _, d in ipairs(s2:GetChildren()) do d.CastShadow = false end
    s.PrimaryPart = hull; s.Parent = sm; s2.WorldPivot = hull.CFrame; s2.Parent = sl
    s:ScaleTo(0.3); s2:ScaleTo(0.3)
  end
  hlight(sm, "ShipGlow", C(60, 180, 232), 0.25, 0.5, false).Enabled = false
  hlight(sl, "SailGlow", C(60, 180, 232), 0.25, 0.62, false).Enabled = false
  sm.Parent = stage(); sl.Parent = stage()
end
-- rain, rainbow, the sky's rings, the night disc, the stars
function G.sky3()
  for i = 1, 5 do G.emitter("Burst" .. i, CF(0, -900, i * 40), {rate = 0, col = white3, s0 = 40, s1 = 130, a0 = 0.2, l0 = 1.2, l1 = 2.6, v0 = 80, v1 = 250, spread = 180, acc = V3(0, -90, 0)}) end
  local rs = G.emitter("RainSheet", CF(13950, 560, -380), {rate = 0, col = C(206, 238, 252), s0 = 2.6, s1 = 2.6, a0 = 0.15, l0 = 3.2, l1 = 4.2, v0 = 130, v1 = 170, spread = 4, dir = Enum.NormalId.Bottom, le = 0.3, li = 0.6, drag = 0, shape = BOX})
  rs.Size = V3(820, 12, 640)
  local e = pe(rs, "RainSheet"); if e then e.Squash = NumberSequence.new(-2.4); e.Orientation = Enum.ParticleOrientation.VelocityParallel; e.RotSpeed = NumberRange.new(0); e.Rotation = NumberRange.new(0) end
  local dk = G.emitter("DockRain", CF(14022, 34, -16), {rate = 0, col = C(206, 238, 252), s0 = 0.5, s1 = 0.5, a0 = 0.2, l0 = 1.0, l1 = 1.4, v0 = 34, v1 = 44, spread = 3, dir = Enum.NormalId.Bottom, le = 0.3, li = 0.6, drag = 0, shape = BOX})
  dk.Size = V3(60, 2, 30)
  local e2 = pe(dk, "DockRain"); if e2 then e2.Squash = NumberSequence.new(-2.2); e2.Orientation = Enum.ParticleOrientation.VelocityParallel; e2.RotSpeed = NumberRange.new(0); e2.Rotation = NumberRange.new(0) end
  -- a rainbow in the mist west of the dock
  local rb = Instance.new("Model"); rb.Name = "Rainbow"
  local cols = {C(255, 70, 90), C(255, 160, 50), C(255, 236, 80), C(80, 226, 120), C(70, 150, 255), C(180, 90, 255)}
  local RC = V3(13900, -24, -140)
  for k, col in ipairs(cols) do
    local R = 196 - k * 7
    for i = 0, 17 do
      local a = rad(8 + i * (164 / 17))
      local p = RC + V3(0, math.sin(a) * R, -math.cos(a) * R)
      local seg = G.part("S", V3(4, 7.2, R * rad(164 / 17) + 1.5), CFrame.lookAt(p, p + V3(0, math.cos(a), math.sin(a))), col, M.Neon, nil, rb); seg.Transparency = 1; seg.CastShadow = false
    end
  end
  rb.Parent = stage()
  -- three rings that spread under the clouds
  for r = 1, 3 do
    local m = Instance.new("Model"); m.Name = "SkyRing" .. r
    for i = 1, 36 do local p = G.part("S", V3(60, 8, 14), CF(0, -3000, 0), C(255, 244, 206), M.Neon, nil, m); p.Transparency = 1; p.CastShadow = false end
    m.Parent = stage()
  end
  local nd = G.part("NightDisc", V3(8, 10, 10), CF(13950, -3000, -680) * CFrame.Angles(0, 0, rad(90)), C(8, 8, 34), M.SmoothPlastic, Enum.PartType.Cylinder); nd.CastShadow = false
  local sh = G.part("Shaft", V3(1600, 10, 10), CF(13950, -3000, -680) * CFrame.Angles(0, 0, rad(90)), C(206, 196, 255), M.Neon, Enum.PartType.Cylinder); sh.Transparency = 1; sh.CastShadow = false
  local dome = Instance.new("Model"); dome.Name = "Dome"
  local rng = Random.new(31)
  for i = 1, 230 do
    local az, el = rng:NextNumber(0, 6.283), rad(rng:NextNumber(10, 82))
    local R = 2700
    local p = V3(13980, 0, -300) + V3(math.cos(az) * math.cos(el), math.sin(el), math.sin(az) * math.cos(el)) * R
    local sz = rng:NextNumber(10, 26)
    local b = G.part("St" .. i, V3(sz, sz, sz), CF(p), (i % 7 == 0) and C(255, 236, 200) or C(255, 255, 255), M.Neon, Enum.PartType.Ball, dome); b.Transparency = 1; b.CastShadow = false
  end
  dome.Parent = stage()
  local big = G.part("BigStar", V3(30, 30, 30), CF(14500, -3000, -1500), C(255, 250, 232), M.Neon, Enum.PartType.Ball); big.CastShadow = false
  G.emitter("StarDust", CF(SROOT + V3(0, 20, 0)), {rate = 0, col = C(214, 206, 255), s0 = 40, s1 = 120, a0 = 0.4, l0 = 1.6, l1 = 3, v0 = 60, v1 = 160, spread = 88, acc = V3(0, -10, 0)})
end
-- coins: the gold comet inside the arm, and the gentle fall over the town
function G.coins3()
  local cm = Instance.new("Model"); cm.Name = "Comet"
  for i = 1, 10 do local b = G.part("C" .. i, V3(1, 1, 1) * (16 - i * 1.2), CF(i * 20, -3000, 0), C(255, 214, 90), M.Neon, Enum.PartType.Ball, cm); b.CastShadow = false end
  hlight(cm, "Glow", C(255, 220, 110), 0.1, 0.1, true)
  local l = Instance.new("PointLight"); l.Color = C(255, 214, 120); l.Range = 60; l.Brightness = 4; l.Shadows = false; l.Parent = cm.C1
  cm.Parent = stage()
  local cr = Instance.new("Model"); cr.Name = "CoinRain"
  local rng = Random.new(12)
  for i = 1, 90 do
    local c = Instance.new("Part"); c.Name = "R" .. i; c.Shape = Enum.PartType.Cylinder; c.Size = V3(0.3, 2.4, 2.4); c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.CanTouch = false; c.CastShadow = false
    c.Material = M.Neon; c.Color = C(255, 200, 60); c.CFrame = CF(i, -3000, 0)
    c:SetAttribute("X", rng:NextNumber(13990, 14110)); c:SetAttribute("Z", rng:NextNumber(-60, 70)); c:SetAttribute("T", rng:NextNumber(0, 2.6)); c:SetAttribute("V", rng:NextNumber(13, 20))
    local pl = Instance.new("PointLight"); pl.Color = C(255, 214, 120); pl.Range = 8; pl.Brightness = 1.2; pl.Shadows = false; pl.Parent = c
    c.Parent = cr
  end
  cr.Parent = stage()
  G.emitter("CoinGlitter", CF(14030, 60, -5), {rate = 0, col = C(255, 236, 160), s0 = 3.4, s1 = 0.3, a0 = 0, l0 = 0.6, l1 = 1.4, v0 = 0, v1 = 2, spread = 180, le = 1, li = 0, tex = SPARK, shape = BOX}).Size = V3(120, 90, 130)
  G.emitter("PalmGold", CF(0, -900, 0), {rate = 0, col = C(255, 226, 130), s0 = 4, s1 = 0.4, a0 = 0, l0 = 0.6, l1 = 1.4, v0 = 2, v1 = 10, spread = 180, le = 1, li = 0, tex = SPARK})
  for i = 1, 3 do G.ring("PalmRing" .. i) end
  local c2 = G.coin("KCoin"); c2.Size = V3(0.3, 2.0, 2.0)
  local a0 = Instance.new("Attachment"); a0.Position = V3(0, 1, 0); a0.Parent = c2
  local a1 = Instance.new("Attachment"); a1.Position = V3(0, -1, 0); a1.Parent = c2
  local tr = Instance.new("Trail"); tr.Attachment0 = a0; tr.Attachment1 = a1; tr.Lifetime = 0.5; tr.LightEmission = 1; tr.FaceCamera = true; tr.Enabled = false
  tr.Color = ColorSequence.new(C(255, 244, 190), C(255, 170, 60)); tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}); tr.Parent = c2
end
-- sixty years of thrown coins on the seabed
function G.bedCoins()
  local f = Instance.new("Model"); f.Name = "Coins"
  local rng = Random.new(7)
  local n = 0
  for i = 1, 1400 do
    if n >= 300 then break end
    local x, z = rng:NextNumber(13952, 14050), rng:NextNumber(-270, -30)
    local y = G.groundY(x, z)
    if y and y < -15 then
      n += 1
      local d = rng:NextNumber(2.4, 6)
      local c = Instance.new("Part"); c.Name = "Coin"; c.Shape = Enum.PartType.Cylinder; c.Size = V3(0.5, d, d); c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.CanTouch = false; c.CastShadow = false
      c.Material = M.Foil; c.Color = C(255, rng:NextInteger(186, 226), rng:NextInteger(50, 110)); c.Reflectance = 0.25
      c.CFrame = CF(x, y + 0.35, z) * CFrame.Angles(rng:NextNumber(-0.22, 0.22), rng:NextNumber(0, 6.28), rad(90) + rng:NextNumber(-0.22, 0.22))
      c.Parent = f
    end
    if i % 200 == 0 then task.wait() end
  end
  f.Parent = stage()
end
function G.props3()
  G.emitter("BiteSpray", CF(0, -900, 0), {rate = 0, col = white3, s0 = 14, s1 = 44, a0 = 0.25, l0 = 0.8, l1 = 1.8, v0 = 40, v1 = 120, spread = 70, acc = V3(0, -60, 0)})
  G.emitter("SandRush", CF(0, -900, 0), {rate = 0, col = C(226, 208, 164), s0 = 5, s1 = 16, a0 = 0.35, l0 = 0.8, l1 = 1.6, v0 = 6, v1 = 22, spread = 60, acc = V3(0, -14, 0)})
  G.emitter("LandDust", CF(0, -900, 0), {rate = 0, col = C(226, 208, 164), s0 = 10, s1 = 34, a0 = 0.35, l0 = 1.0, l1 = 2.2, v0 = 20, v1 = 60, spread = 85, acc = V3(0, -20, 0)})
  G.emitter("LampSpark", CF(13932, 64, -77), {rate = 0, col = C(255, 240, 170), s0 = 3, s1 = 0.3, a0 = 0, l0 = 0.5, l1 = 1.0, v0 = 6, v1 = 20, spread = 180, le = 1, li = 0, tex = SPARK})
  G.emitter("ReturnFoam", CF(13930, -900, -300), {rate = 0, col = white3, s0 = 16, s1 = 40, a0 = 0.3, l0 = 1.4, l1 = 2.6, v0 = 8, v1 = 22, spread = 40, shape = BOX}).Size = V3(520, 4, 40)
  G.emitter("FlatSplash", CF(13540, -10, -300), {rate = 0, col = white3, s0 = 30, s1 = 100, a0 = 0.25, l0 = 1.4, l1 = 3, v0 = 60, v1 = 180, spread = 80, acc = V3(0, -70, 0), shape = BOX}).Size = V3(520, 4, 300)
  G.emitter("KingDrip", CF(0, -900, 0), {rate = 0, col = C(200, 236, 250), s0 = 0.5, s1 = 0.9, a0 = 0.2, l0 = 0.5, l1 = 0.9, v0 = 1, v1 = 3, spread = 40, dir = Enum.NormalId.Bottom, acc = V3(0, -30, 0)})
  G.emitter("HazAura", CF(0, -900, 0), {rate = 0, col = C(255, 244, 206), s0 = 0.8, s1 = 0.1, a0 = 0, l0 = 0.7, l1 = 1.3, v0 = 2, v1 = 5, spread = 30, le = 1, li = 0, tex = SPARK, acc = V3(0, 3, 0)})
  for i = 1, 2 do local r = G.part("FlickRing" .. i, V3(1, 20, 20), CF(0, -900, 0), white3, M.Neon, Enum.PartType.Cylinder); r.Transparency = 1; r.CastShadow = false end
  G.tag("TagXG", "ONE OF ONE", "dark", 190, 44)
  G.tag("TagInf", "1 IN \u{221E}", "inf", 430, 100)
  G.tag("TagHaz", "lil_haz8585", "name", 5.6, 1.15)
end
local function all3()
  base(false)                      -- the terrain water is out; the slab and the far plates are the sea, and the timeline moves them
  G.farSea(); G.turtle(); G.castle(); task.wait(); G.cages(); task.wait(); G.lev(); task.wait()
  G.fx(); G.tags()
  local hero = G.hero(14010, -17.5, 0, -1); glow(hero, C(255, 220, 120), 0.2, 1).Enabled = false
  hip(G.cast("King", KING3.X, KING3.Z, 0, "King", -6))
  G.kids({TownKidPip = true}); G.prince(); G.crowd()
  hip(G.cast("TownKidPip", 14013.4, -18.6, 0, "LilHaz", -1))
  task.wait()
  G.giants3(); G.crown3(); task.wait(); G.sky3(); task.wait(); G.coins3(); G.props3(); G.bedCoins()
end
for n = 1, 70 do S[n] = nil end
for n = 1, 68 do S[n] = all3 end
-- ===================== Part 4: THE STAR EATER KNELT TO ME. =====================
-- Appended after _head + _body + _body3 (same chunk: ell, aura, hlight, pe, BOX, white3, SPARK, TAGSTYLE, stage, C, M, V3, CF, rad are in scope).
-- The Star Eater is ORIGINAL and built only from primitives: a giant-shaped hole in the sky. Smooth black ball head, black body, one
-- white-gold star-eye, a faint star-dust rim, a round swirl mouth only while it eats. Black and gold only. No armour, no helmet, no fins.
TAGSTYLE.none = {bg = {C(255, 252, 232), C(255, 214, 110)}, fg = C(18, 12, 4), st = C(0, 0, 0)}     -- 1 OF NONE: solid white-gold, black stroke
TAGSTYLE.ghost = {bg = {C(16, 16, 20), C(0, 0, 0)}, fg = C(255, 236, 170), st = C(255, 255, 255)}   -- SHOULD NOT EXIST, UP THERE: NEVER SEEN
local SE_SC = 7.5
local SE_BLK = C(3, 3, 5)
local SE_GOLD = C(255, 232, 168)
-- the Star Eater: SEBody (positioned every frame by H.sePose in Lev4Help)
function G.star4()
  local m = Instance.new("Model"); m.Name = "SEBody"
  local function blk(name, size, cyl)
    local p, r
    if cyl then
      p = G.part(name, size, CF(0, -4000, 0), SE_BLK, M.SmoothPlastic, Enum.PartType.Cylinder, m)
      r = G.part("R_" .. name, size, CF(0, -4000, 0), SE_GOLD, M.Neon, Enum.PartType.Cylinder, m)
    else
      p = ell(name, size, CF(0, -4000, 0), SE_BLK, M.SmoothPlastic, m)
      r = ell("R_" .. name, size, CF(0, -4000, 0), SE_GOLD, M.Neon, m)
    end
    p.CastShadow = false; p.Reflectance = 0; r.CastShadow = false; r.Transparency = 0.3
    return p
  end
  for _, n in ipairs({"LegL", "LegR", "ShinL", "ShinR", "Torso", "ShL", "ShR", "Head", "HandL", "HandR", "FingerR"}) do blk(n, V3(100, 100, 100), false) end
  for _, n in ipairs({"ArmL", "ArmR"}) do blk(n, V3(100, 100, 100), true) end
  -- the one eye: neon ball, black pupil in front, soft halo, a light
  local eye = ell("Eye", V3(190, 190, 190), CF(0, -4000, 0), C(246, 253, 255), M.Neon, m); eye.CastShadow = false
  local lt = Instance.new("PointLight"); lt.Color = C(200, 236, 255); lt.Range = 60; lt.Brightness = 4; lt.Shadows = false; lt.Parent = eye
  local halo = ell("Halo", V3(420, 420, 420), CF(0, -4000, 0), C(190, 232, 255), M.Neon, m); halo.CastShadow = false; halo.Transparency = 0.84
  local pu = ell("Pupil", V3(70, 70, 70), CF(0, -4000, 0), C(20, 52, 66), M.SmoothPlastic, m); pu.CastShadow = false
  -- the mouth: concentric gold and black discs (a round swirl); only visible while it eats
  for i = 1, 6 do
    local d = G.part("M" .. i, V3(4, 100, 100), CF(0, -4000, 0), C(214, 242, 255), M.Neon, Enum.PartType.Cylinder, m)
    d.CastShadow = false
  end
  -- the chest window: a dark disc with swallowed stars turning slowly in front of it (shown in the "inside its chest" shot only)
  local cw = G.part("ChestWin", V3(3, 300, 300), CF(0, -4000, 0), C(6, 8, 24), M.SmoothPlastic, Enum.PartType.Cylinder, m); cw.CastShadow = false
  for i = 1, 60 do
    local s = G.part("CS" .. i, V3(1, 1, 1) * (12 + 14 * ((i * 37) % 10) / 10), CF(0, -4000, 0), (i % 5 == 0) and C(150, 228, 255) or C(246, 253, 255), M.Neon, Enum.PartType.Ball, m); s.CastShadow = false; s.Size = V3(1, 1, 1) * (4 + 5 * ((i * 37) % 10) / 10)
  end
  -- star-dust along the edge of the head, shoulders and chest
  for _, n in ipairs({"Head", "Torso", "ShL", "ShR"}) do
    local p = m:FindFirstChild(n)
    local e = aura(p, "SEDust_" .. n, {col = SE_GOLD, s0 = 7, s1 = 0.4, a0 = 0.05, l0 = 1.6, l1 = 3.2, v0 = 3, v1 = 12, spread = 70, le = 1, li = 0, tex = SPARK, acc = V3(0, 6, 0)}, 12)
    if e then e.Shape = Enum.ParticleEmitterShape.Sphere; e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface; e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward end
  end
  hlight(m, "Rim", SE_GOLD, 0.4, 1, false)             -- Highlights may not draw far away: the gold twins above are the reliable rim
  do
    local rh = m:FindFirstChild("Rim"); if rh then rh:Destroy() end
    local FP = m:FindFirstChild("FingerR"); if FP then FP.Color = C(205, 240, 255); FP.Material = M.Neon; FP.Transparency = 0.12 end
    for _, nm in ipairs({"Head", "Torso", "ShL", "ShR"}) do local pp = m:FindFirstChild(nm); if pp then for _, c in ipairs(pp:GetChildren()) do if c:IsA("ParticleEmitter") then c:Destroy() end end end end
    local SRC = workspace:FindFirstChild("StarEater"); local MESH = SRC and SRC:FindFirstChild("Mesh_0")
    if MESH then
      local SA = MESH:FindFirstChildOfClass("SurfaceAppearance")
      local function mp(name, mul, mat, col, tex, tr)
        local p = MESH:Clone(); p.Name = name
        if name ~= "Body" then for _, c in ipairs(p:GetChildren()) do c:Destroy() end end
        p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Massless = true
        p.Size = MESH.Size * SE_SC * mul; p.CFrame = CF(0, -4000, 0)
        if mat then p.Material = mat; p.Color = col; p.TextureID = tex or ""; p.Transparency = tr end
        p.Parent = m; return p
      end
      mp("Body", 1)
      mp("Glow", 1.004, M.Neon, C(200, 236, 248), "rbxassetid://100352626581335", 0.42)                 -- the cracks glow from inside
      mp("RimM", 1.04, M.Neon, C(150, 214, 255), "", 0.6)                                          -- soft cold rim behind it
      local body = m.Body
      aura(body, "SEDust", {col = C(235, 250, 255), s0 = 36, s1 = 2, a0 = 0.05, l0 = 2.5, l1 = 4.5, v0 = 10, v1 = 40, spread = 180, le = 1, li = 0, tex = SPARK, acc = V3(0, 25, 0)}, 40)
      local iris = ell("Iris", V3(100, 100, 20), CF(0, -4000, 0), C(110, 200, 235), M.Neon, m); iris.CastShadow = false
      local es = G.part("EyeStar", V3(2, 2, 2), CF(0, -4000, 0), C(255, 255, 255), M.Neon, Enum.PartType.Ball, m); es.Transparency = 1; es.CastShadow = false
      aura(es, "SEFlare", {col = C(240, 252, 255), s0 = 110, s1 = 100, a0 = 0.45, l0 = 1.0, l1 = 1.0, v0 = 0, v1 = 0, spread = 0, le = 1, li = 0, tex = SPARK}, 4)
      for _, nm in ipairs({"Body", "Glow", "RimM"}) do local pp = m:FindFirstChild(nm); if pp then pp:SetAttribute("SEmesh", true) end end
    end
  end
  m.Parent = stage()
  -- the mouth anchor: swirl sparks and the star beams meet here (moved by H.sePose)
  local mp = G.part("SEMouth", V3(2, 2, 2), CF(0, -4000, 0), C(255, 226, 140), M.Neon, Enum.PartType.Ball); mp.Transparency = 1; mp.CastShadow = false
  -- inflow sparks (spawn on a sphere around the mouth and rush in) and outflow sparks (the spit); both are their own parts, moved to the mouth every frame
  local sw = G.emitter("SEMouthSwirl", CF(0, -4000, 0), {rate = 0, col = C(220, 246, 255), s0 = 22, s1 = 2, a0 = 0, l0 = 0.5, l1 = 0.9, v0 = 200, v1 = 380, spread = 10, le = 1, li = 0, tex = SPARK, drag = 0})
  sw.Size = V3(300, 300, 300)
  local swe = pe(sw, "SEMouthSwirl"); if swe then swe.Shape = Enum.ParticleEmitterShape.Sphere; swe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface; swe.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward end
  G.emitter("SEMouthOut", CF(0, -4000, 0), {rate = 0, col = C(235, 250, 255), s0 = 30, s1 = 6, a0 = 0, l0 = 1.0, l1 = 2.0, v0 = 200, v1 = 420, spread = 25, le = 1, li = 0, tex = SPARK, drag = 0})
  -- star beams: six Neon beams from points in the sky to the mouth (they only show while it eats)
  local ma = Instance.new("Attachment"); ma.Name = "MouthAtt"; ma.Parent = mp
  for i = 1, 6 do
    local src = G.part("SEBeamSrc" .. i, V3(1, 1, 1), CF(0, -4000, 0), white3, M.SmoothPlastic, Enum.PartType.Ball); src.Transparency = 1; src.CastShadow = false
    local a0 = Instance.new("Attachment"); a0.Parent = src
    local b = Instance.new("Beam"); b.Name = "Beam"; b.Attachment0 = a0; b.Attachment1 = ma; b.FaceCamera = true; b.LightEmission = 1; b.LightInfluence = 0
    b.Color = ColorSequence.new(C(246, 253, 255), C(140, 215, 255)); b.Segments = 14; b.Width0 = 90; b.Width1 = 8
    b.CurveSize0 = ((i % 2 == 0) and 1 or -1) * (240 + 40 * i); b.CurveSize1 = ((i % 2 == 0) and -1 or 1) * 160
    b.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.35), NumberSequenceKeypoint.new(1, 0.1)})
    b.Enabled = false; b.Parent = src
  end
end
-- coins that fall UP (from the stall and from a kid's pocket), the stall itself, stars that stream (Lil Haz's giant), the dawn line
function G.pools4()
  local cu = Instance.new("Model"); cu.Name = "UpCoins"
  for i = 1, 140 do
    local c = Instance.new("Part"); c.Name = "UC" .. i; c.Shape = Enum.PartType.Cylinder; c.Size = V3(0.4, 3, 3); c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.CanTouch = false; c.CastShadow = false
    c.Material = M.Neon; c.Color = C(255, 206, 70); c.CFrame = CF(i, -4000, 0); c.Parent = cu
  end
  cu.Parent = stage()
  local hs = Instance.new("Model"); hs.Name = "HazStars"
  for i = 1, 70 do G.part("HS" .. i, V3(1, 1, 1) * 16, CF(i, -4000, 0), (i % 6 == 0) and C(255, 232, 170) or C(255, 252, 238), M.Neon, Enum.PartType.Ball, hs).CastShadow = false end
  hs.Parent = stage()
  -- the market stall (a plain table, six coins on it; the coins are lifted by the UpCoins pool)
  local st = Instance.new("Model"); st.Name = "Stall4"
  local gx, gz = 14043, 8
  local gy = G.groundY(gx, gz) or 3
  G.part("Top", V3(9, 0.6, 4.4), CF(gx, gy + 3.2, gz), C(150, 100, 60), M.Wood, nil, st)
  for _, o in ipairs({V3(-4, 0, -1.8), V3(4, 0, -1.8), V3(-4, 0, 1.8), V3(4, 0, 1.8)}) do G.part("Leg", V3(0.6, 3.2, 0.6), CF(gx + o.X, gy + 1.6, gz + o.Z), C(120, 80, 48), M.Wood, nil, st) end
  st:SetAttribute("Top", V3(gx, gy + 3.7, gz)); st.Parent = stage()
  local lc = G.part("LikeCoin4", V3(0.6, 4, 4), CF(0, -5000, 0), C(255, 206, 70), M.Neon, Enum.PartType.Cylinder); lc.CastShadow = false
  local ll = Instance.new("PointLight"); ll.Color = C(255, 214, 120); ll.Range = 10; ll.Brightness = 2; ll.Shadows = false; ll.Parent = lc
  local ef = ell("EyeFish", V3(12, 8, 24), CF(0, -5000, 0), C(255, 150, 40), M.Neon, stage()); ef.CastShadow = false      -- only a reflection in the eye, never a fish in the air
  local dw = G.part("Dawn", V3(5200, 14, 4), CF(14010, -4000, -2700), C(255, 196, 120), M.Neon); dw.Transparency = 0.2; dw.CastShadow = false
  G.emitter("GoldGlint", CF(14030, -5.5, -120), {rate = 0, col = C(255, 236, 160), s0 = 2.6, s1 = 0.2, a0 = 0, l0 = 0.7, l1 = 1.5, v0 = 0, v1 = 2, spread = 180, le = 1, li = 0, tex = SPARK, shape = BOX}).Size = V3(130, 2, 320)
  G.emitter("CrownGold", CF(0, -4000, 0), {rate = 0, col = C(255, 214, 100), s0 = 0.7, s1 = 0.1, a0 = 0, l0 = 0.7, l1 = 1.4, v0 = 6, v1 = 20, spread = 60, le = 1, li = 0, tex = SPARK, acc = V3(0, 90, -20)})
  G.emitter("LikeGlint", CF(0, -4000, 0), {rate = 0, col = C(255, 232, 160), s0 = 1.2, s1 = 0.1, a0 = 0, l0 = 0.6, l1 = 1.2, v0 = 1, v1 = 5, spread = 180, le = 1, li = 0, tex = SPARK})
end
-- the king's crown (gold; it loses its gold and turns grey) that becomes a bowl with a goldfish in it. The fish is always in water.
function G.crown4()
  local m = Instance.new("Model"); m.Name = "Crown4"
  local gold = C(255, 206, 70)
  for i = 1, 12 do G.part("B" .. i, V3(1.5, 1.6, 0.6), CF(0, -4000, 0), gold, Enum.Material.SmoothPlastic, nil, m) end
  for i = 1, 8 do G.part("P" .. i, V3(0.8, 2.4, 0.5), CF(0, -4000, 0), gold, Enum.Material.SmoothPlastic, nil, m) end
  local fl = G.part("Floor", V3(0.4, 4.6, 4.6), CF(0, -4000, 0), gold, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, m)
  local w = G.part("Water", V3(0.3, 4.3, 4.3), CF(0, -4000, 0), C(120, 220, 236), M.Glass, Enum.PartType.Cylinder, m); w.Transparency = 0.35; w.CastShadow = false
  for _, d in ipairs(m:GetChildren()) do d.CastShadow = false end
  m.PrimaryPart = fl
  local l = Instance.new("PointLight"); l.Color = C(255, 214, 120); l.Range = 14; l.Brightness = 1.2; l.Shadows = false; l.Parent = fl
  m.Parent = stage()
  local f = G.fishModel("CrownFish4", C(255, 150, 40), 0.45)
  f:PivotTo(CF(0, -4000, 0))
end
-- the new tags
function G.tags4()
  G.tag("TagNone", "1 OF NONE", "none", 520, 120)
  G.tag("TagSNE", "SHOULD NOT EXIST", "ghost", 170, 26)
  G.tag("TagNever", "UP THERE: NEVER SEEN", "ghost", 190, 26)
  G.tag("TagTwo", "1 IN 2", "grey", 40, 10)
end
-- everything Part 3 built (the town, the lighthouse, the king, the hero, Lil Haz, my Leviathan, Lil Haz's star giant SStand, the dome of stars), but the bay is FULL of water
local function all4()
  base(true)
  G.farSea(); G.turtle(); G.castle(); task.wait(); G.cages(); task.wait(); G.lev(); task.wait()
  G.fx(); G.tags()
  local hero = G.hero(14010, -17.5, 0, -1); glow(hero, C(255, 220, 120), 0.2, 1).Enabled = false
  hip(G.cast("King", KING3.X, KING3.Z, 0, "King", -6))
  G.kids({TownKidPip = true}); G.prince(); G.crowd()
  hip(G.cast("TownKidPip", 14013.4, -18.6, 0, "LilHaz", -1))
  task.wait()
  G.giants3(); G.crown3(); task.wait(); G.sky3(); task.wait(); G.coins3(); G.props3()
  G.goldfish(); task.wait()
  do local gf = stage():FindFirstChild("GoldFish"); if gf then for _, d in ipairs(gf:GetChildren()) do if d:IsA("BasePart") and d.Color == C(255, 236, 214) then d.Color = C(255, 184, 72) elseif d:IsA("BasePart") and d.Color == C(255, 236, 214):Lerp(C(255, 255, 255), 0.25) then d.Color = C(255, 200, 100) end end end end
  G.star4(); task.wait(); G.pools4(); G.crown4(); G.tags4()
end
for n = 1, 70 do S[n] = nil end
for n = 1, 55 do S[n] = all4 end
return G
