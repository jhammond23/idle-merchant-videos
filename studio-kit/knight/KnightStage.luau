-- ServerStorage.KnightStage (Claude, 12-09): staging for "THE EMPTY KNIGHT KNELT TO ME." Requires Stager helpers.
local G = require(game.ServerStorage.Stager)
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end
local S = G.SHOTS
local RS = game.ReplicatedStorage

local C, M = Color3.fromRGB, Enum.Material
local V3, CF = Vector3.new, CFrame.new
local rad = math.rad
local function stage() return workspace.Stage end
local function ycf(x, y, z, yaw) return CF(x, y, z) * CFrame.Angles(0, rad(yaw or 0), 0) end
local function hip(m) local hum = m:FindFirstChildOfClass("Humanoid"); m:SetAttribute("Hip", hum.HipHeight + m.HumanoidRootPart.Size.Y / 2); return m end
local function ell(name, size, cf, col, mat, parent)
  local p = G.part(name, size, cf, col, mat, nil, parent)
  local mh = Instance.new("SpecialMesh"); mh.MeshType = Enum.MeshType.Sphere; mh.Parent = p
  return p
end
-- ===== Bank FX clone =====
function G.bfx(name, as, cf, scale)
  local m = workspace.Bank.FX[name]:Clone(); m.Name = as or name
  if scale and scale ~= 1 then
    m:ScaleTo(scale)
    for _, d in ipairs(m:GetDescendants()) do
      if d:IsA("ParticleEmitter") then
        local kps = {}; for _, kp in ipairs(d.Size.Keypoints) do table.insert(kps, NumberSequenceKeypoint.new(kp.Time, kp.Value * scale, kp.Envelope * scale)) end
        d.Size = NumberSequence.new(kps); d.Speed = NumberRange.new(d.Speed.Min * scale, d.Speed.Max * scale)
      end
    end
  end
  m:PivotTo(cf); m.Parent = stage(); return m
end
-- ===== tags =====
local TAGSTYLE = {
  grey = {bg = {C(70, 74, 86), C(44, 46, 56)}, fg = C(255, 255, 255), st = C(20, 20, 26)},
  blue = {bg = {C(60, 140, 255), C(24, 60, 170)}, fg = C(255, 255, 255), st = C(10, 24, 70)},
  ice = {bg = {C(150, 236, 255), C(40, 120, 220)}, fg = C(255, 255, 255), st = C(10, 40, 90)},
  rainbow = {rainbow = true, fg = C(255, 255, 255), st = C(30, 10, 50)},
  gold = {bg = {C(255, 232, 140), C(210, 140, 30)}, fg = C(255, 255, 255), st = C(90, 46, 0)},
}
function G.tag(name, text, style, w, h, pos)
  local p = G.part(name, V3(0.2, 0.2, 0.2), CF(pos or V3(0, -200, 0)), C(0, 0, 0)); p.Transparency = 1
  p:SetAttribute("W", w or 6); p:SetAttribute("Hh", h or 1.6)
  local st = TAGSTYLE[style] or TAGSTYLE.grey
  local W0, H0 = w or 6, h or 1.6
  local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(H0, W0); bb.LightInfluence = 0; bb.AlwaysOnTop = false; bb.MaxDistance = 3000; bb.Enabled = false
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
local SS = game.ServerStorage
local H = require(RS:WaitForChild("KnightHelp"):Clone())
local X0 = H.X0
local function castAt(name, as, x, z, yaw, y) local m = G.cast(name, x, z, yaw, as, y); return hip(m) end
local function recolor(m, fn) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then fn(d) end end end

-- ======================= props =======================
-- the Iron Door: stone arch at z DZ facing -Z, an iron leaf hinged at its left edge (swing) and bottom back edge (fall),
-- a ring of gold runes, the dark gate behind, a gold light panel for when it opens on a normal knight
local function door(state)
  local m = Instance.new("Model"); m.Name = "IronDoor"
  local gy = G.groundY(X0, H.DZ - 8)
  local DZ = H.DZ
  local stone, dark, tun = C(170, 156, 136), C(112, 100, 90), C(72, 52, 36)
  G.part("PierL", V3(8, 42, 11), CF(X0 - 18, gy + 21, DZ), stone, M.Slate, nil, m)
  G.part("PierR", V3(8, 42, 11), CF(X0 + 18, gy + 21, DZ), stone, M.Slate, nil, m)
  G.part("Lintel", V3(44, 9, 12), CF(X0, gy + 46, DZ), stone, M.Slate, nil, m)
  G.part("Cap", V3(48, 3, 13), CF(X0, gy + 52, DZ), dark, M.Slate, nil, m)
  G.part("Plinth", V3(52, 0.4, 5), CF(X0, gy + 0.0, DZ - 5.5), dark, M.Slate, nil, m)
  -- the dark tunnel behind the leaf; the gold glow panel at its far end
  G.part("TunL", V3(1.5, 43, 46), CF(X0 - 15, gy + 21.5, DZ + 27.5), tun, M.Slate, nil, m)
  G.part("TunR", V3(1.5, 43, 46), CF(X0 + 15, gy + 21.5, DZ + 27.5), tun, M.Slate, nil, m)
  G.part("TunTop", V3(31.5, 1.5, 46), CF(X0, gy + 42.5, DZ + 27.5), tun, M.Slate, nil, m)
  G.part("TunFloor", V3(31.5, 1, 46), CF(X0, gy - 0.45, DZ + 27.5), C(44, 40, 44), M.Slate, nil, m)
  for _, dz in ipairs({9, 19, 29, 39}) do
    local rc = C(44, 32, 24)
    G.part("RibL", V3(2.4, 43, 2.4), CF(X0 - 14.2, gy + 21.5, DZ + dz), rc, M.Slate, nil, m)
    G.part("RibR", V3(2.4, 43, 2.4), CF(X0 + 14.2, gy + 21.5, DZ + dz), rc, M.Slate, nil, m)
    G.part("RibT", V3(31.5, 2.4, 2.4), CF(X0, gy + 41.6, DZ + dz), rc, M.Slate, nil, m)
  end
  G.part("Gate", V3(31.5, 43, 1), CF(X0, gy + 21.5, DZ + 51), C(14, 8, 4), M.SmoothPlastic, nil, m)
  local glow = G.part("GoldGlow", V3(28, 40, 0.4), CF(X0, gy + 20.5, DZ + 50.2), C(255, 160, 60), M.Neon, nil, m); glow.Transparency = 1
  local gl = Instance.new("SurfaceLight"); gl.Face = Enum.NormalId.Front; gl.Range = 60; gl.Brightness = 0; gl.Angle = 90; gl.Color = C(255, 210, 140); gl.Parent = glow
  local haze = G.part("Haze", V3(28.5, 41, 0.2), CF(X0, gy + 20.5, DZ + 2.2), C(255, 150, 60), M.Neon, nil, m); haze.Transparency = 1; haze.CastShadow = false
  local haze2 = G.part("Haze2", V3(29, 42, 0.2), CF(X0, gy + 21, DZ + 18), C(255, 140, 50), M.Neon, nil, m); haze2.Transparency = 1; haze2.CastShadow = false
  local mouth = G.part("MouthLight", V3(1, 1, 1), CF(X0, gy + 16, DZ + 2), C(0, 0, 0), M.SmoothPlastic, nil, m); mouth.Transparency = 1
  local ml = Instance.new("PointLight"); ml.Range = 40; ml.Brightness = 0; ml.Color = C(255, 205, 130); ml.Shadows = false; ml.Parent = mouth
  -- the leaf (hinged at its left edge for the swing in, and at its bottom for the fall in)
  local leaf = Instance.new("Model"); leaf.Name = "Leaf"; leaf.Parent = m
  local iron = C(120, 104, 92)
  local slab = G.part("Slab", V3(27.5, 41, 1.8), CF(X0, gy + 20.5, DZ - 0.6), iron, M.Concrete, nil, leaf)
  for i = -2, 2 do G.part("Band", V3(28, 1.7, 0.7), CF(X0, gy + 20.5 + i * 7.8, DZ - 1.8), C(60, 54, 50), M.Concrete, nil, leaf) end
  G.part("Frame", V3(28.4, 41.4, 0.5), CF(X0, gy + 20.5, DZ - 1.55), C(60, 54, 50), M.Concrete, nil, leaf)
  for i = -2, 2 do for j = -3, 3 do G.part("Rivet", V3(1, 1, 1), CF(X0 + j * 3.8, gy + 20.5 + i * 7.8, DZ - 2.2), C(196, 150, 72), M.Metal, Enum.PartType.Ball, leaf) end end
  G.part("Crest", V3(0.6, 9, 9), CF(X0, gy + 24.4, DZ - 2.4) * CFrame.Angles(0, rad(90), 0), C(214, 162, 60), M.Metal, Enum.PartType.Cylinder, leaf)
  G.part("CrestIn", V3(0.7, 6.4, 6.4), CF(X0, gy + 24.4, DZ - 2.5) * CFrame.Angles(0, rad(90), 0), C(40, 30, 24), M.Metal, Enum.PartType.Cylinder, leaf)
  G.part("RingPull", V3(0.7, 4.6, 4.6), CF(X0 + 7, gy + 16, DZ - 2.6) * CFrame.Angles(0, rad(90), 0), C(214, 162, 60), M.Metal, Enum.PartType.Cylinder, leaf)
  leaf.WorldPivot = CF(X0 - 13.75, gy, DZ - 0.6)
  leaf:SetAttribute("Base", leaf.WorldPivot)
  -- the ring of runes on the arch
  local runes = Instance.new("Model"); runes.Name = "Runes"; runes.Parent = m
  for k = 0, 27 do
    local a = rad(-90 + (k + 0.5) * (360 / 28))
    local x, y = X0 + math.cos(a) * 19.5, gy + 23 + math.sin(a) * 26.5
    if y > gy + 2 then
      local r = G.part("Rune" .. k, V3(2.0, 4.3, 0.5), CF(x, y, DZ - 5.8) * CFrame.Angles(0, 0, a), C(255, 196, 80), M.Neon, nil, runes)
      r:SetAttribute("K", k); r.Transparency = 0.15
    end
  end
  local key = G.part("DoorKey", V3(1, 1, 1), CF(X0 + 6, gy + 30, DZ - 30) * CFrame.lookAt(V3(), V3(-6, -12, 30).Unit).Rotation, C(0, 0, 0), M.SmoothPlastic, nil, m); key.Transparency = 1
  local sl = Instance.new("SpotLight"); sl.Face = Enum.NormalId.Front; sl.Range = 70; sl.Angle = 70; sl.Brightness = 5; sl.Color = C(255, 222, 180); sl.Shadows = true; sl.Parent = key
  m.Parent = stage()
  G.emitter("DoorMotes", CF(X0, gy + 18, DZ + 4), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(255, 190, 90), le = 1, s0 = 0.5, s1 = 0, l0 = 1.5, l1 = 3, v0 = 1, v1 = 4, spread = 60, a0 = 0.2})
  G.emitter("DoorDust", CF(X0, gy + 2, DZ - 6), {rate = 0, col = C(190, 176, 156), s0 = 3, s1 = 10, l0 = 1.2, l1 = 2.6, v0 = 6, v1 = 18, spread = 70, a0 = 0.35})
  G.emitter("DoorFlash", CF(X0, gy + 22, DZ - 4), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(255, 220, 140), le = 1, s0 = 1.5, s1 = 0, l0 = 0.5, l1 = 1.1, v0 = 8, v1 = 22, a0 = 0})
  return m
end
function G.prop(name, as, cf)
  local m = workspace.Bank.Props[name]:Clone(); m.Name = as or name
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
  m:PivotTo(cf or CF(0, -500, 0)); m.Parent = stage(); return m
end
local function wagon() local w = G.prop("HayWagon", "Wagon", CF(H.WAGON)); G.ground(w, H.WAGON.X, H.WAGON.Z, -12) return w end
function G.ground(m, x, z, yaw, y)
  local cf, sz = m:GetBoundingBox()
  local off = m:GetPivot().Y - (cf.Y - sz.Y / 2)
  local gy = y or G.groundY(x, z)
  m:PivotTo(CF(x, gy + off, z) * CFrame.Angles(0, rad(yaw or 0), 0))
  m:SetAttribute("Base", m:GetPivot())
  return m
end
-- the Empty Knight: DarkKnight at 14x, cyan visor glow, no eyes
local function knight(as, x, z, yaw, opts)
  opts = opts or {}
  local m = G.cast("DarkKnight", x, z, yaw or 0, as or "Knight")
  m:ScaleTo(H.KS * (opts.scale or 1))
  local hum = m:FindFirstChildOfClass("Humanoid")
  local hipH = hum.HipHeight + m.HumanoidRootPart.Size.Y / 2
  local gy = opts.y or G.groundY(x, z)
  m:PivotTo(CF(x, gy + hipH, z) * CFrame.Angles(0, rad(yaw or 0), 0))
  m:SetAttribute("Stand", gy + hipH); m:SetAttribute("Hip", hipH)
  for _, n in ipairs({"VisorLightL", "VisorLightR"}) do
    local v = m:FindFirstChild(n, true)
    if v then
      v.Color = C(140, 230, 255); v.Material = M.Neon; v.Size = v.Size * V3(1.25, 0.7, 1)
      local pl = v:FindFirstChildOfClass("PointLight"); if pl then pl.Color = C(130, 220, 255); pl.Range = 30; pl.Brightness = 4 end
    end
  end
  local hl = Instance.new("Highlight"); hl.Name = "Rim"; hl.FillTransparency = 1; hl.OutlineColor = C(120, 220, 255); hl.OutlineTransparency = 0.55
  hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = m
  if opts.tag then G.tag("KTag", "1 IN 10,000,000", "rainbow", 46, 8) end
  return m
end
local function hero(x, z, yaw) return castAt("Hero", "Hero", x or H.HERO.X, z or H.HERO.Z, yaw or 180) end
local function kids(opts)
  opts = opts or {}
  for i, k in ipairs(H.KIDS) do if not (opts.skip and opts.skip[k[1]]) then castAt(k[1], k[1], k[2], H.KIDZ, 180) end end
end
local function crowd(n, yawFn)
  for i, c in ipairs(H.CROWD) do
    if i > (n or 99) then break end
    local yaw = yawFn and yawFn(c) or math.deg(math.atan2(-(X0 - c[2]), -(H.KZ - c[3])))
    castAt(c[1], c[1], c[2], c[3], yaw, H.GY)
  end
end
local function prince(x, z, yaw) return castAt("Prince", "Prince", x or H.PRINCE.X, z or H.PRINCE.Z, yaw or 140) end
local function paladin(x, z, yaw)
  local m = castAt("KnightCaptain", "Paladin", x or H.PALADIN.X, z or H.PALADIN.Z, yaw or 130)
  local hl = Instance.new("Highlight"); hl.Name = "Gold"; hl.FillColor = C(255, 196, 60); hl.FillTransparency = 0.72; hl.OutlineColor = C(255, 230, 150); hl.OutlineTransparency = 0.3
  hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = m
  local pl = Instance.new("PointLight"); pl.Color = C(255, 210, 120); pl.Range = 14; pl.Brightness = 1.6; pl.Parent = m.UpperTorso
  return m
end
local function squire(as, x, z, yaw)
  local m = castAt("KnightSilver", as, x, z, yaw or 0)
  m:ScaleTo(0.74)
  local hum = m:FindFirstChildOfClass("Humanoid"); local hipH = hum.HipHeight + m.HumanoidRootPart.Size.Y / 2
  m:PivotTo(CF(x, G.groundY(x, z) + hipH, z) * CFrame.Angles(0, rad(yaw or 0), 0)); m:SetAttribute("Hip", hipH)
  return m
end
-- the empty helmet (1.4x the knight's own helmet)
local function helm()
  local src = SS.Cast.DarkKnight:FindFirstChild("Accessory (HelmetAccessory)")
  local h = src and src:FindFirstChild("Handle")
  if not h then return end
  local p = h:Clone(); p.Name = "Helm"; for _, d in ipairs(p:GetChildren()) do if d:IsA("Attachment") or d:IsA("JointInstance") or d:IsA("Constraint") then d:Destroy() end end
  p.Size = p.Size * 1.5; p.Anchored = true; p.CanCollide = false; p.CFrame = CF(X0, H.GY + 1.2, H.DZ + 6); p.Parent = stage()
  return p
end
-- chains
local function chainLink(name, cf, sz, col, parent)
  local m = Instance.new("Model"); m.Name = name
  local L, W, T = sz * 1.6, sz, sz * 0.28
  G.part("A", V3(T, L, T), cf * CF(-W / 2, 0, 0), col, M.Metal, nil, m)
  G.part("B", V3(T, L, T), cf * CF(W / 2, 0, 0), col, M.Metal, nil, m)
  G.part("C", V3(W + T, T, T), cf * CF(0, L / 2, 0), col, M.Metal, nil, m)
  G.part("D", V3(W + T, T, T), cf * CF(0, -L / 2, 0), col, M.Metal, nil, m)
  m.Parent = parent or stage(); return m
end
function G.chain(name, p0, p1, sz, col)
  local m = Instance.new("Model"); m.Name = name
  local d = (p1 - p0); local n = math.max(2, math.floor(d.Magnitude / (sz * 1.25)))
  for i = 0, n do
    local p = p0 + d * (i / n)
    local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(rad(90), 0, 0) * CFrame.Angles(0, (i % 2) * rad(90), 0)
    chainLink("L" .. i, cf, sz, col or C(150, 150, 160), m)
  end
  m.Parent = stage(); return m
end
-- soldiers: a ring round the knight's feet, each with a chain to the nearest shin
H.SOL = {{"KnightSilver", 4980, 22}, {"GuardEast", 4975, 32}, {"GuardWest", 4978, 44}, {"KnightSilver", 5020, 22}, {"GuardWest", 5025, 32},
  {"GuardEast", 5022, 44}, {"KnightSilver", 4988, 16}, {"GuardEast", 5012, 16}, {"KnightCaptain", 5006, 19}}
local function soldiers(withChains, n)
  for i, s in ipairs(H.SOL) do
    if i > (n or 99) then break end
    local yaw = math.deg(math.atan2(-(X0 - s[2]), -(H.KZ - s[3])))
    local m = castAt(s[1], "Sol" .. i, s[2], s[3], yaw, H.GY)
    if withChains and s[1] ~= "KnightCaptain" then
      local hp = m.HumanoidRootPart.Position
      local tgt = V3(X0 + (s[2] < X0 and -6 or 6), hp.Y + 8, H.KZ)
      G.chain("Chain" .. i, hp + V3(0, 0.5, 0), tgt, 0.7, C(140, 140, 150))
    end
  end
end
-- pedestals and trophy knights in the hall (6000): four a side, facing the nave
local HX = 6000
H.TROPHY = {{"KnightAzure", -13, 26}, {"KnightCrimson", 13, 26}, {"KnightSilver", -13, 14}, {"GuardEast", 13, 14},
  {"KnightCaptain", -13, 2}, {"DarkKnight", 13, 2}, {"GuardWest", -13, -10}, {"KnightAzure", 13, -10}}
local function floorAt(x, z)
  local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.FilterDescendantsInstances = {stage()}
  local r = workspace:Raycast(V3(x, 8, z), V3(0, -30, 0), p)
  return r and r.Position.Y or 0
end
local function trophies()
  for i, t in ipairs(H.TROPHY) do
    local x, z = HX + t[2], t[3]
    local gy = floorAt(x, z)
    G.part("Ped" .. i, V3(6, 2.4, 6), CF(x, gy + 1.2, z), C(200, 190, 176), M.Marble, nil, nil)
    G.part("PedTrim" .. i, V3(6.4, 0.5, 6.4), CF(x, gy + 2.5, z), C(214, 170, 70), M.Metal, nil, nil)
    local m = castAt(t[1], "Tro" .. i, x, z, t[2] < 0 and -90 or 90, gy + 2.75)
    m:SetAttribute("Ped", gy + 2.75)
  end
end
-- the king on his throne
local function king()
  local m = castAt("King", "King", HX, -31.5, 180)
  return m
end
-- the knight's head in the heralds' doorway of the hall (everything but the head hidden)
local function doorHead()
  local m = knight("DoorKnight", HX, 140, 0, {y = 0})
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") then
      local keep = d.Name == "Head" or d.Name:find("Visor") or (d.Parent:IsA("Accessory") and (d.Parent.Name:find("Helmet") or d.Parent.Name:find("Mask")))
      if not keep then d.Transparency = 1 end
    end
  end
  return m
end
-- the king's knight: KnightCaptain in gold at H.GS, the castle as its helmet
H.GS = 115
local function kingKnight()
  local m = G.cast("KnightCaptain", 7000, -95, 180, "KingKnight", 0)
  m:ScaleTo(H.GS)
  local hum = m:FindFirstChildOfClass("Humanoid")
  local hipH = hum.HipHeight + m.HumanoidRootPart.Size.Y / 2
  m:SetAttribute("Hip", hipH)
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("Accessory") and d.Name:find("Helmet") then d:Destroy() end
  end
  local hl = Instance.new("Highlight"); hl.Name = "Gold"; hl.FillColor = C(255, 190, 70); hl.FillTransparency = 0.82; hl.OutlineColor = C(255, 220, 140); hl.OutlineTransparency = 0.4
  hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = m
  return m
end
-- the visor on the castle: an iron plate over the gate arch, darkness behind, two gold eyes
local function castleVisor()
  local m = Instance.new("Model"); m.Name = "CastleRide"
  G.part("GateDark", V3(30, 44, 3), CF(7000, 22, -30), C(4, 3, 6), M.SmoothPlastic, nil, m)
  local plate = Instance.new("Model"); plate.Name = "VisorPlate"; plate.Parent = m
  G.part("Plate", V3(28, 44, 2), CF(7000, 22, -21.5), C(70, 62, 52), M.DiamondPlate, nil, plate)
  for i = -2, 2 do G.part("Bar", V3(28.4, 1.4, 0.8), CF(7000, 22 + i * 8, -20.2), C(40, 34, 30), M.Metal, nil, plate) end
  for j = -3, 3 do G.part("Slat", V3(1.2, 44.4, 0.8), CF(7000 + j * 3.9, 22, -20.0), C(48, 42, 36), M.Metal, nil, plate) end
  for _, sx in ipairs({-1, 1}) do
    local e = G.part("Eye" .. (sx < 0 and "L" or "R"), V3(3.4, 1.5, 0.6), CF(7000 + sx * 2.9, 18, -27.5) * CFrame.Angles(0, 0, rad(-sx * 12)), C(255, 196, 70), M.Neon, nil, m)
    local em = Instance.new("SpecialMesh"); em.MeshType = Enum.MeshType.Sphere; em.Parent = e
    e.Transparency = 1
    local pl = Instance.new("PointLight"); pl.Color = C(255, 190, 80); pl.Range = 22; pl.Brightness = 0; pl.Parent = e
  end
  m.Parent = stage()
  return m
end
local function bigDust(name, cf, scale)
  G.emitter(name, cf, {rate = 0, col = C(170, 150, 130), s0 = 20 * scale, s1 = 70 * scale, l0 = 2.5, l1 = 5, v0 = 40 * scale, v1 = 120 * scale, spread = 80, a0 = 0.25})
end
local function sword(as)
  local s = G.prop("KnightSword", as or "Sword")
  s:ScaleTo(H.KS * 1.1)
  return s
end

-- ======================= THE SQUARE (noon) =======================
local function square(o)
  o = o or {}
  door(o.door)
  if o.kids ~= false then kids(o.kidOpts) end
  if o.crowd ~= false then crowd(o.crowd) end
  if o.prince ~= false then prince() end
  if o.paladin then paladin() end
  if o.hero ~= false then hero(o.heroX, o.heroZ, o.heroYaw) end
  if o.wagon then wagon() end
end
S[1] = function() square({kids = false, prince = false, heroX = X0 + 4, heroZ = 4, heroYaw = 180}); knight("Knight", X0, H.KZ, 0, {tag = true}) end
S[2] = function() square({hero = false}) end
S[3] = function() square({hero = false}); squire("Squire1", X0 + 1, H.DZ - 2, 0) end
S[4] = function() square({hero = false}); squire("Squire1", X0 + 1, H.DZ - 2, 0) end
S[5] = function() square({hero = false}); for i = 1, 4 do local k = H.KIDS[i == 4 and 5 or i]; squire("Squire" .. i, k[2] + 1.7, H.KIDZ - 0.4, 180); G.tag("STag" .. i, "1 IN 2", "grey", 4.6, 1.2) end end
S[6] = function() square({hero = false}); paladin(X0, H.DZ - 3, 0); G.tag("PTag", "1 IN 10,000", "blue", 6.5, 1.5) end
S[7] = function() square({paladin = true, hero = false}); G.tag("PTag", "1 IN 10,000", "blue", 6.5, 1.5) end
S[8] = function() square({hero = false}) end
S[9] = function() square({hero = false}); squire("Squire1", X0, H.DZ - 2, 0) end
S[10] = function() square({hero = false}) end
S[11] = function() square({kids = false, heroX = X0, heroZ = H.DZ - 7, heroYaw = 180}) end
S[12] = function() square({kids = false, heroX = X0 + 2, heroZ = H.DZ - 12, heroYaw = 180}); helm() end
S[13] = function() square({kids = false, heroX = X0 + 2, heroZ = H.DZ - 12, heroYaw = 180}); helm() end
S[14] = function() square({kids = false, heroX = X0 + 2, heroZ = H.DZ - 16, heroYaw = 180}) end
S[15] = function() square({kids = false, heroX = X0 + 6, heroZ = H.DZ - 22, heroYaw = 180, wagon = true}); local g = knight("Glove", X0, H.KZ, 0) end
S[16] = function()
  square({kids = false, heroX = X0, heroZ = H.HERO.Z, heroYaw = 180, wagon = true}); knight("Knight", X0, H.KZ, 0)
  for i, y in ipairs({4, 26, 50, 76}) do
    G.emitter("BuildFX" .. i, CF(X0, y, H.KZ - 4), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(150, 230, 255), le = 1, s0 = 3, s1 = 0, l0 = 0.4, l1 = 0.9, v0 = 20, v1 = 50, spread = 180, a0 = 0})
  end
end
S[17] = S[16]
S[18] = function()
  square({kids = false, heroX = X0, heroZ = H.HERO.Z, heroYaw = 180}); knight("Knight", X0, H.KZ, 0)
  G.emitter("Motes", CF(X0, 74, H.KZ - 16), {rate = 14, col = C(230, 220, 200), s0 = 0.35, s1 = 0.35, l0 = 3, l1 = 5, v0 = 0.4, v1 = 1.4, spread = 180, a0 = 0.45})
end
S[19] = function() square({kids = false, heroX = X0, heroZ = H.HERO.Z, heroYaw = 180}); knight("Knight", X0, H.KZ, 0) end
S[20] = function() square({kids = false, heroX = X0, heroZ = H.HERO.Z, heroYaw = 180}); knight("Knight", X0, H.KZ, 0, {tag = true}) end

-- ======================= THE KING'S CASTLE (afternoon): the king on the wall, soldiers out =======================
S[21] = function()
  castAt("King", "King", 7007, -27, 180)
  for i = 1, 10 do
    local col = (i % 3 == 0) and "GuardEast" or ((i % 3 == 1) and "KnightSilver" or "GuardWest")
    castAt(col, "March" .. i, 7000 + ((i % 2 == 0) and 4 or -4), -10 + math.floor((i - 1) / 2) * 7, 180)
  end
end

-- ======================= THE SQUARE: soldiers, the kneel, the duke's son =======================
S[22] = function() square({kids = false, prince = true}); knight("Knight", X0, H.KZ, 0); soldiers(true); bigDust("KneelDust", CF(X0 + 4, 1, 22), 0.3) end
S[23] = S[22]
S[24] = S[22]
S[25] = S[22]
S[26] = S[22]
S[27] = S[22]
S[28] = S[22]
S[29] = function() square({kids = false, paladin = true}); knight("Knight", X0, H.KZ, 0); soldiers(false, 6) end
S[30] = S[29]
S[31] = S[29]
S[32] = function() square({kids = false, paladin = true}); knight("Knight", X0, H.KZ, 0); soldiers(false, 6) end
S[33] = S[32]
S[34] = S[32]
S[35] = function() square({kids = false}); knight("Knight", X0, H.KZ, 0); bigDust("KneelDust", CF(X0 - 8, 1, 21), 0.2) end
S[36] = S[35]
S[37] = S[35]
S[38] = S[35]

-- ======================= THE VALLEY: ten steps =======================
S[39] = function() knight("Knight", 7000, 330, 0, {y = G.groundY(7000, 330)}) end

-- ======================= THE KING'S HALL =======================
local function hall(o)
  o = o or {}
  trophies(); king()
  if o.hero ~= false then castAt("Hero", "Hero", HX, o.heroZ or 8, 0) end
  if o.head then doorHead() end
end
S[40] = function() hall({heroZ = 40, head = true}) end
S[41] = S[40]
for n = 42, 52 do S[n] = function() hall({heroZ = 8, head = true}); if n >= 47 then G.tag("HTag", "KNIGHT  1 OF 1", "gold", 9, 1.8) end end end
S[53] = function() hall({heroZ = 8}); knight("Arm", HX, 140, 0, {y = 0}) end

-- ======================= THE KING'S KNIGHT (sunset) =======================
local function finale(o)
  o = o or {}
  kingKnight(); castleVisor()
  local k = knight("Knight", o.kx or 7000, o.kz or 230, 0, {y = G.groundY(o.kx or 7000, o.kz or 230)})
  castAt("Hero", "Hero", 7000, 262, 180)
  if o.sword then sword("Sword") end
  bigDust("RiseDust", CF(7000, 0, -95), 1)
  bigDust("StompDust", CF(o.kx or 7000, 2, o.kz or 230), 0.25)
end
for n = 54, 61 do S[n] = function() finale({sword = n >= 57}) end end
return G
