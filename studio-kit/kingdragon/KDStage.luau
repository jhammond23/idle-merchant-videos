-- ServerStorage.KDStage (Claude, 12-10): stages for "THE KING SOLD MY DRAGON (FOR FIREWOOD)". SeqServer calls G.clear() then G.SHOTS[n]() (n = 401..441 = script lines 1..41).
-- Sets live far apart (KDCommon.P). Dragon / cutaway / ship / boat / forge / stairs are ASTRA's (Ember + DragonSets): here only the stand-in dragon (blocking) is used.
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local KD = require(RS:WaitForChild("KDCommon"):Clone())
local KL = require(RS:WaitForChild("KDLocations"):Clone())
local G = {SHOTS = {}, B = {}}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local M = Enum.Material
local rad, sin, cos, floor, pi = math.rad, math.sin, math.cos, math.floor, math.pi
local P = KD.P

local function stage() return workspace.Stage end
function G.clear() local s = workspace:FindFirstChild("Stage"); if s then s:ClearAllChildren() end end

local function part(par, name, size, cf, col, mat, shape)
  local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or M.SmoothPlastic
  p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  if shape then p.Shape = shape end; p.Parent = par; return p
end
local function ball(par, name, size, cf, col, mat) return part(par, name, size, cf, col, mat, Enum.PartType.Ball) end
local function cyl(par, name, a, b, r, col, mat)   -- cylinder between two points
  local d = b - a; local cf = CFrame.lookAt((a + b) / 2, b) * ANG(0, rad(90), 0)
  return part(par, name, V3(d.Magnitude, r * 2, r * 2), cf, col, mat, Enum.PartType.Cylinder)
end
local function model(name, par) local m = Instance.new("Model"); m.Name = name; m.Parent = par or stage(); return m end
local function light(par, col, br, rng) local l = Instance.new("PointLight"); l.Color = col; l.Brightness = br; l.Range = rng; l.Shadows = false; l.Parent = par; return l end
local function emitter(par, name, o)
  local e = Instance.new("ParticleEmitter"); e.Name = name; e.Texture = o.tex or "rbxasset://textures/particles/smoke_main.dds"; e.Rate = o.rate or 0
  e.Color = ColorSequence.new(o.col or C(255, 255, 255)); e.LightEmission = o.le or 0; e.LightInfluence = o.li or 1
  e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, o.s0 or 1), NumberSequenceKeypoint.new(1, o.s1 or 2)})
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, o.a0 or 0.2), NumberSequenceKeypoint.new(0.8, o.a1 or 0.6), NumberSequenceKeypoint.new(1, 1)})
  e.Lifetime = NumberRange.new(o.l0 or 1, o.l1 or 2); e.Speed = NumberRange.new(o.v0 or 2, o.v1 or 6); e.SpreadAngle = Vector2.new(o.spread or 180, o.spread or 180)
  e.Acceleration = o.acc or V3(); e.Drag = o.drag or 0; e.EmissionDirection = o.dir or Enum.NormalId.Top; e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-40, 40)
  if o.shape then e.Shape = o.shape; e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume end
  e.Parent = par; return e
end
G.part, G.ball, G.cyl, G.model, G.light, G.emitter = part, ball, cyl, model, light, emitter

-- ===== cast =====
local function cast(name, as, pos, face, par, rootY)   -- pos = ground point; face = world point to look at (flat); rootY = absolute y of the root (seated cast)
  local src = SS.Cast:FindFirstChild(name); local m = src:Clone(); m.Name = as or name
  local hum = m:FindFirstChildOfClass("Humanoid"); local hrp = m.HumanoidRootPart; hrp.Anchored = true
  local hip = hum.HipHeight + hrp.Size.Y / 2; m:SetAttribute("Hip", hip)
  local d = V3(face.X - pos.X, 0, face.Z - pos.Z); if d.Magnitude < 0.01 then d = V3(0, 0, -1) end
  local p0 = pos + V3(0, hip, 0); if rootY then p0 = V3(pos.X, rootY, pos.Z) end
  m:PivotTo(CFrame.lookAt(p0, p0 + d)); m.Parent = par or stage(); return m
end
G.cast = cast
local function weld(m, limbName, p, off)   -- hang a part on a limb (massless, follows animation)
  local limb = m:FindFirstChild(limbName, true); p.CFrame = limb.CFrame * off
  p.Anchored = false; p.Massless = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
  local w = Instance.new("WeldConstraint"); w.Part0 = limb; w.Part1 = p; w.Parent = p; p.Parent = m; return p
end
G.weld = weld
local function apron(m)
  local u = m:FindFirstChild("UpperTorso"); local s = u.Size
  local a = part(m, "Apron", V3(s.X * 1.02, s.Y * 1.7, 0.16), u.CFrame, C(250, 248, 240), M.Fabric)
  weld(m, "UpperTorso", a, CF(0, -s.Y * 0.42, -(s.Z / 2 + 0.1)))
  local band = part(m, "ApronBand", V3(s.X * 1.04, 0.22, s.Z + 0.25), u.CFrame, C(226, 70, 60), M.Fabric)
  weld(m, "UpperTorso", band, CF(0, -s.Y * 0.18, 0))
  local top = part(m, "ApronTop", V3(s.X * 0.55, s.Y * 0.5, 0.14), u.CFrame, C(250, 248, 240), M.Fabric)
  weld(m, "UpperTorso", top, CF(0, s.Y * 0.18, -(s.Z / 2 + 0.09)))
end
local function bakerHat(m)
  local h = m:FindFirstChild("Head"); if not h then return end
  local s = h.Size
  local a = part(m, "ChefBand", V3(s.X * 1.02, 0.4, s.Z * 1.02), h.CFrame, C(255, 255, 255), M.Fabric)
  weld(m, "Head", a, CF(0, s.Y * 0.5 + 0.1, 0))
  local b = ball(m, "ChefPuff", V3(s.X * 1.25, s.Y * 0.85, s.Z * 1.25), h.CFrame, C(255, 255, 255), M.Fabric)
  weld(m, "Head", b, CF(0, s.Y * 0.5 + 0.7, 0))
end
local function loaf(par, size, col)
  local l = ball(par, "Loaf", V3(size * 1.7, size * 0.95, size * 1.1), CF(), col or C(222, 152, 62), M.SmoothPlastic)
  return l
end
local function loafSlashes(l)   -- three darker scores on the top
  for i = -1, 1 do local s = part(l.Parent, "Score", V3(l.Size.X * 0.09, 0.06, l.Size.Z * 0.5), l.CFrame, C(160, 96, 36), M.SmoothPlastic); s.Name = "Score"; s:SetAttribute("Dx", i * l.Size.X * 0.22); s:SetAttribute("Dy", l.Size.Y * 0.44) end
end
G.apron, G.bakerHat, G.loaf = apron, bakerHat, loaf

-- ===== BAKERY (404) =====
-- Bright open-fronted bakery on a sunny street. Camera side: +Z. Shop facade at z=-14, kids stand on the street in front of it.
function G.bake()
  local O = P.bake; local m = model("Bake")
  local function at(x, y, z) return CF(O.X + x, O.Y + y, O.Z + z) end
  part(m, "Street", V3(600, 2, 600), at(0, -1, 0), C(128, 112, 92), M.Cobblestone)
  part(m, "Pavement", V3(70, 0.3, 26), at(0, 0.15, -4), C(168, 150, 124), M.Slate)
  -- facade
  local wall, beam, roof, cream = C(244, 222, 178), C(122, 78, 46), C(184, 78, 52), C(250, 236, 205)
  part(m, "FacadeL", V3(26, 18, 2), at(-22, 9, -14), wall, M.SmoothPlastic)
  part(m, "FacadeR", V3(26, 18, 2), at(22, 9, -14), wall, M.SmoothPlastic)
  part(m, "FacadeTop", V3(18, 8, 2), at(0, 14, -14), wall, M.SmoothPlastic)
  part(m, "Sill", V3(18, 4, 2.6), at(0, 2, -13.7), beam, M.WoodPlanks)
  part(m, "Backroom", V3(70, 18, 2), at(0, 9, -30), wall, M.SmoothPlastic)
  part(m, "SideL", V3(2, 18, 18), at(-35, 9, -22), wall, M.SmoothPlastic); part(m, "SideR", V3(2, 18, 18), at(35, 9, -22), wall, M.SmoothPlastic)
  part(m, "Floor", V3(70, 0.4, 18), at(0, 0.2, -22), C(150, 104, 66), M.WoodPlanks)
  part(m, "Ceiling", V3(70, 1, 18), at(0, 18.5, -22), C(120, 76, 44), M.WoodPlanks)
  for _, x in ipairs({-35, -12, 12, 35}) do part(m, "Post", V3(1.6, 18, 1.6), at(x, 9, -13), beam, M.Wood) end
  part(m, "BeamTop", V3(72, 1.6, 1.6), at(0, 18, -13), beam, M.Wood)
  -- roof (two slabs) + chimney
  part(m, "RoofFront", V3(76, 1.4, 20), at(0, 22, -19) * ANG(rad(-18), 0, 0) * CF(0, 0, 4), roof, M.Slate)
  part(m, "RoofBack", V3(76, 1.4, 14), at(0, 22.5, -33) * ANG(rad(20), 0, 0), roof, M.Slate)
  part(m, "Chimney", V3(4, 12, 4), at(-20, 26, -26), C(150, 90, 70), M.Brick)
  -- striped awning over the pavement
  for i = 0, 15 do
    local x = -30 + i * 4
    part(m, "Awning", V3(4, 0.4, 7), at(x + 2, 15.6, -9.6) * ANG(rad(22), 0, 0), (i % 2 == 0) and C(228, 62, 54) or C(255, 250, 240), M.Fabric)
  end
  for _, x in ipairs({-27, -17, 17, 27}) do
    part(m, "WinFrame", V3(6.6, 7.6, 0.6), at(x, 9, -12.8), beam, M.Wood); part(m, "WinGlass", V3(5.4, 6.4, 0.5), at(x, 9, -12.6), C(255, 222, 150), M.Neon)
    part(m, "WinBar", V3(0.4, 6.4, 0.6), at(x, 9, -12.4), beam, M.Wood); part(m, "WinBar", V3(5.4, 0.4, 0.6), at(x, 9, -12.4), beam, M.Wood)
    part(m, "ShutterL", V3(2.4, 7.6, 0.4), at(x - 4.3, 9, -12.7), C(60, 120, 150), M.Wood); part(m, "ShutterR", V3(2.4, 7.6, 0.4), at(x + 4.3, 9, -12.7), C(60, 120, 150), M.Wood)
    part(m, "PlanterBox", V3(6.4, 1.4, 1.4), at(x, 4.8, -12.2), C(120, 80, 48), M.Wood)
    for j = -2, 2 do ball(m, "Flower", V3(1.2, 1.2, 1.2), at(x + j * 1.2, 6, -12.2), (j % 2 == 0) and C(240, 96, 120) or C(255, 214, 90), M.SmoothPlastic) end
  end
  for i = -8, 8 do part(m, "Bunting", V3(1.6, 2, 0.2), at(i * 4.2, 16.4 + (i % 2) * 0.4, -12.4), ({C(240, 80, 80), C(255, 214, 80), C(90, 170, 230), C(120, 200, 110)})[i % 4 + 1], M.Fabric) end
  -- sign
  local sg = part(m, "Sign", V3(20, 4.4, 0.6), at(0, 19.5, -12.6), C(96, 58, 34), M.Wood)
  local gui = Instance.new("SurfaceGui"); gui.Face = Enum.NormalId.Front; gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; gui.PixelsPerStud = 40; gui.Parent = sg
  local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.Text = "BAKERY"; tl.TextColor3 = C(255, 222, 120); tl.Font = Enum.Font.FredokaOne; tl.TextScaled = true; tl.Parent = gui
  -- counter and display inside the open front
  part(m, "Counter", V3(18, 3.4, 3), at(0, 1.7, -10.5), C(150, 100, 60), M.WoodPlanks)
  part(m, "CounterTop", V3(19, 0.4, 3.6), at(0, 3.6, -10.5), C(236, 206, 150), M.Wood)
  for i = -3, 3 do local l = loaf(m, 1.0); l.CFrame = at(i * 2.4, 4.4, -10.5); local sc = part(m, "Crust", V3(0.2, 0.2, 0.2), at(0, -50, 0), C(160, 96, 36)); sc:Destroy() end
  for r = 0, 3 do
    part(m, "Shelf", V3(30, 0.4, 2), at(-20, 4 + r * 3.4, -28.5), beam, M.Wood); part(m, "Shelf", V3(30, 0.4, 2), at(20, 4 + r * 3.4, -28.5), beam, M.Wood)
    for i = 0, 6 do
      local l = loaf(m, 0.9, (i % 2 == 0) and C(222, 152, 62) or C(200, 126, 50)); l.CFrame = at(-31 + i * 4.2, 5.1 + r * 3.4, -28.5)
      local l2 = loaf(m, 0.9, (i % 2 == 0) and C(200, 126, 50) or C(222, 152, 62)); l2.CFrame = at(9 + i * 4.2, 5.1 + r * 3.4, -28.5)
    end
  end
  local oven = part(m, "Oven", V3(10, 9, 4), at(0, 4.5, -27), C(110, 70, 60), M.Brick)
  local fire = part(m, "OvenFire", V3(5, 3.6, 0.5), at(0, 3.6, -24.8), C(255, 160, 60), M.Neon); light(fire, C(255, 190, 110), 2, 26)
  for _, x in ipairs({-18, 18}) do local lamp = ball(m, "Lamp", V3(2, 2, 2), at(x, 13, -20), C(255, 232, 170), M.Neon); light(lamp, C(255, 232, 190), 1.6, 28) end
  -- baskets and crates on the pavement
  for i, x in ipairs({-17, 17}) do
    part(m, "Crate", V3(3.4, 2.4, 3.4), at(x, 1.2, -7), C(170, 120, 70), M.WoodPlanks)
    for j = -1, 1 do local l = loaf(m, 0.7); l.CFrame = at(x + j * 1.1, 2.8, -7) end
  end
  -- side houses and trees so the street is not empty
  local hc = {C(232, 200, 160), C(200, 224, 232), C(238, 214, 186), C(226, 188, 170)}
  for i, h in ipairs({{-58, -8, 22, 26}, {58, -8, 22, 26}, {-90, 12, 26, 20}, {92, 14, 26, 24}, {-62, 40, 24, 22}, {60, 44, 24, 22}}) do
    local x, z, w, ht = h[1], h[2], h[3], h[4]
    part(m, "House", V3(w, ht, w), at(x, ht / 2, z), hc[(i - 1) % 4 + 1], M.SmoothPlastic)
    part(m, "HouseRoof", V3(w + 3, 1.2, w + 3), at(x, ht + 1.4, z), C(170 + i * 4, 80, 56), M.Slate)
    part(m, "HouseRoof2", V3(w - 2, 3, w - 2), at(x, ht + 2.6, z), C(176, 84, 58), M.Slate)
    part(m, "Door", V3(4.4, 7.4, 0.4), at(x, 3.7, z + (z > 0 and -w / 2 - 0.2 or w / 2 + 0.2)), beam, M.Wood)
  end
  for i, tp in ipairs({{-42, 18}, {44, 20}, {-78, 36}, {80, 34}, {-30, 52}, {32, 54}}) do
    cyl(m, "Trunk", at(tp[1], 0, tp[2]).Position, at(tp[1], 9, tp[2]).Position, 1.4, C(110, 76, 48), M.Wood)
    ball(m, "Crown", V3(15, 13, 15), at(tp[1], 12.5, tp[2]), C(96 + i * 3, 156, 78), M.Grass)
    ball(m, "Crown2", V3(10, 9, 10), at(tp[1] + 2, 16.5, tp[2] - 1), C(116, 176, 88), M.Grass)
  end
  -- far hills
  for i = -3, 3 do ball(m, "Hill", V3(240, 80, 200), at(i * 190, -22, 300), C(124 + i * 3, 168, 104), M.Grass) end
  -- fixups for loaf scores
  for _, d in ipairs(m:GetDescendants()) do if d.Name == "Loaf" and d:IsA("BasePart") and d.Parent == m then
    for k = -1, 1 do local s = part(m, "Score", V3(d.Size.X * 0.08, 0.1, d.Size.Z * 0.55), d.CFrame * CF(k * d.Size.X * 0.22, d.Size.Y * 0.44, 0) * ANG(0, rad(22), 0), C(150, 88, 34), M.SmoothPlastic) end
  end end
  -- cast
  local face = O + V3(0, 3, 40)
  local kids = {{"TownKidFinn", -2.1, -3.3}, {"TownKidPip", 2.1, -3.0}, {"TownKidNell", -3.9, -5.6}, {"TownKidBea", 3.9, -5.4}}
  for _, k in ipairs(kids) do
    local c = cast(k[1], k[1], O + V3(k[2], 0, k[3]), face, m); apron(c)
    local l = loaf(c, 0.95); weld(c, "UpperTorso", l, CF(0, 3.5, -0.2)); l.Name = "HeldLoaf"
    for j = -1, 1 do local s = part(c, "Score", V3(l.Size.X * 0.08, 0.1, l.Size.Z * 0.55), CF(), C(150, 88, 34)); weld(c, "UpperTorso", s, CF(j * l.Size.X * 0.22, 3.5 + l.Size.Y * 0.44, -0.2) * ANG(0, rad(22), 0)) end
  end
  local bk = cast("Baker", "Baker", O + V3(0, 0.4, -7.8), face, m); apron(bk); bakerHat(bk)
  local bl = loaf(bk, 1.5); weld(bk, "UpperTorso", bl, CF(0, 4.2, -0.2)); bl.Name = "HeldLoaf"
  return m
end

-- ===== FIELD (sun over fields) =====
function G.field()
  local O = P.field; local m = model("Field")
  local function at(x, y, z) return CF(O.X + x, O.Y + y, O.Z + z) end
  part(m, "Land", V3(1600, 2, 1600), at(0, -1, 0), C(206, 170, 74), M.Grass)
  for i = 0, 5 do part(m, "Row", V3(400, 0.4, 5), at(60, 0.1, -50 + i * 14), C(222, 184, 80 - i * 4), M.Grass) end
  local rng = Random.new(7)
  for i = 1, 520 do
    local x, z = rng:NextNumber(10, 90), rng:NextNumber(-40, 40)
    local h = rng:NextNumber(2.4, 3.4)
    part(m, "Wheat", V3(0.1, h, 0.1), at(x, h / 2, z) * ANG(rng:NextNumber(-0.14, 0.14), 0, rng:NextNumber(-0.14, 0.14)), C(236, 200, 96), M.SmoothPlastic)
    part(m, "WheatHead", V3(0.26, 0.95, 0.26), at(x, h + 0.2, z), C(252, 214, 104), M.SmoothPlastic)
  end
  for i = 0, 22 do part(m, "FencePost", V3(0.7, 4.2, 0.7), at(8 + i * 5.5, 2.1, -16), C(104, 72, 44), M.Wood) end
  part(m, "FenceRail", V3(122, 0.5, 0.4), at(70, 3.6, -16), C(120, 84, 52), M.Wood); part(m, "FenceRail", V3(122, 0.5, 0.4), at(70, 2.2, -16), C(120, 84, 52), M.Wood)
  G.sunDisk(m, O + V3(1500, 150, 20))
  return m
end

function G.sunDisk(par, c)
  ball(par, "SunDisk", V3(260, 260, 260), CF(c), C(255, 236, 170), M.Neon)
  local h = ball(par, "SunHalo", V3(520, 520, 520), CF(c), C(255, 206, 120), M.Neon); h.Transparency = 0.82
  local h2 = ball(par, "SunHalo2", V3(900, 900, 900), CF(c), C(255, 190, 110), M.Neon); h2.Transparency = 0.93
end

-- chalk-drawing wall: stone panel with a chalk picture (kind = "sun" | "sea" | "sky")
function G.drawing(kind, origin)
  local m = model("Draw_" .. kind)
  part(m, "Wall", V3(40, 28, 3), CF(origin), C(176, 168, 158), M.Slate)
  for i = 0, 5 do part(m, "Block", V3(40, 0.25, 3.2), CF(origin) * CF(0, -13 + i * 5.2, 0), C(150, 142, 134), M.Slate) end
  local ch = C(255, 255, 255)
  local z = -1.65
  local function bar(a, b, w)
    local d = b - a; local cf = CFrame.lookAt(CF(origin).Position + (a + b) / 2 + V3(0, 0, z), CF(origin).Position + b + V3(0, 0, z))
    part(m, "Chalk", V3(w or 0.7, 0.4, d.Magnitude), cf, ch, M.Neon)
  end
  if kind == "sun" then
    ball(m, "ChalkSunFill", V3(11, 11, 0.5), CF(origin) * CF(0, 1, z), C(255, 214, 90), M.Neon).CFrame = CF(origin) * CF(0, 1, z) * ANG(0, rad(90), 0)
    for i = 0, 11 do local a = i * pi / 6; bar(V3(cos(a) * 8, 1 + sin(a) * 8, 0), V3(cos(a) * 12.4, 1 + sin(a) * 12.4, 0), 0.9) end
    bar(V3(-18, -8, 0), V3(18, -8, 0), 0.9)
  elseif kind == "sea" then
    for r = 0, 3 do for i = 0, 7 do local x = -17 + i * 4.4; bar(V3(x, 6 - r * 5, 0), V3(x + 2.2, 8 - r * 5, 0), 0.8); bar(V3(x + 2.2, 8 - r * 5, 0), V3(x + 4.4, 6 - r * 5, 0), 0.8) end end
  else
    for _, c in ipairs({{-8, 4, 1.0}, {7, 8, 1.2}, {0, -4, 1.4}}) do
      for i = 0, 3 do ball(m, "ChalkCloud", V3(8 * c[3] - i, 5 * c[3], 0.5), CF(origin) * CF(c[1] + (i - 1.5) * 4.2 * c[3], c[2] + (i % 2) * 1.6, z), C(250, 248, 240), M.Neon) end
    end
  end
  return m
end

-- ===== SEA CLIFF (Astra kit) =====
function G.cliff()
  local k = KL.SeaCliff.new(stage(), CF(P.cliff))
  local sp = model("Spray")
  for i, pos in ipairs({V3(4, -18.4, -24), V3(14, -18.4, -20), V3(-6, -18.4, -17), V3(24, -18.4, -12), V3(-14, -18.4, -9)}) do
    local pt = part(sp, "SprayPoint" .. i, V3(1, 1, 1), CF(P.cliff + pos), C(255, 255, 255)); pt.Transparency = 1
    emitter(pt, "Spray", {rate = 0, col = C(255, 255, 255), s0 = 4, s1 = 16, a0 = 0.05, a1 = 0.5, l0 = 0.9, l1 = 1.6, v0 = 22, v1 = 40, spread = 28, dir = Enum.NormalId.Top, acc = V3(0, -30, 0), li = 0.8})
  end
  return k
end

-- ===== THRONE ROOM (Astra kit) =====
function G.throne(origin) local k = KL.ThroneRoom.new(stage(), CF(origin or P.throne)); return k end

-- a log: rounded wood with pale end rings
local function log(par, name, cf, len, r)
  local l = part(par, name, V3(len, r * 2, r * 2), cf, C(138, 90, 52), M.Wood, Enum.PartType.Cylinder)
  for _, s in ipairs({-1, 1}) do local e = part(par, name .. "End", V3(0.08, r * 1.6, r * 1.6), cf * CF(s * (len / 2 + 0.01), 0, 0), C(226, 190, 128), M.Wood, Enum.PartType.Cylinder) end
  return l
end
G.log = log
function G.woodPile(par, origin, cols, rows, depth, len, r)   -- mountain of firewood (pyramid)
  for row = 0, rows - 1 do
    local n = cols - row
    for i = 0, n - 1 do
      for d = 0, depth - 1 do
        local x = (i - (n - 1) / 2) * (r * 2.05)
        local cf = CF(origin) * CF(x, r + row * r * 1.8, (d - (depth - 1) / 2) * len * 1.0) * ANG(0, rad(90), 0) * ANG(0, 0, rad(((i + row + d) % 3 - 1) * 2))
        -- logs run along Z (axis X rotated 90 deg about Y)
        log(par, "FireLog", cf, len, r * (0.92 + ((i * 7 + d * 3 + row) % 5) * 0.04))
      end
    end
  end
end

function G.throneAct(held)
  local k = G.throne(P.throne); local m = k.Model
  -- king on the throne, merchant on the dais with a mountain of firewood
  local king = cast("King", "King", P.throne + V3(0, 3.9, -18.5), P.throne + V3(0, 0, 40), stage(), P.throne.Y + 5.0)
  local mer = cast("Merchant", "Merchant", P.throne + V3(-4.0, 0.1, -10.2), P.throne + V3(0, 0, -16), stage())
  local pile = model("Firewood")
  G.woodPile(pile, P.throne + V3(-10.4, 0.1, -9.6), 9, 8, 2, 3.2, 0.62)
  if held then
    local base = CF(0, -2.0, 0) * ANG(0, 0, rad(90))
    local l = part(king, "HeldLog", V3(4.2, 1.24, 1.24), CF(), C(138, 90, 52), M.Wood, Enum.PartType.Cylinder); weld(king, "RightHand", l, base)
    for _, sgn in ipairs({-1, 1}) do local e = part(king, "HeldLogEnd", V3(0.1, 1.0, 1.0), CF(), C(226, 190, 128), M.Wood, Enum.PartType.Cylinder); weld(king, "RightHand", e, base * CF(sgn * 2.12, 0, 0)) end
    emitter(l, "LogSpark", {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(255, 226, 140), s0 = 1.4, s1 = 0.2, a0 = 0, a1 = 0.2, l0 = 0.8, l1 = 1.4, v0 = 6, v1 = 14, spread = 180, le = 1, li = 0})
  end
  return k, king, mer
end

-- ===== FROZEN THRONE ROOM (439) =====
local function icicle(par, pos, len, w)
  local top = part(par, "Icicle", V3(w, len * 0.62, w), CF(pos - V3(0, len * 0.31, 0)), C(196, 232, 255), M.Ice, Enum.PartType.Ball); top.Transparency = 0.18
  local tip = part(par, "IcicleTip", V3(w * 0.5, len * 0.7, w * 0.5), CF(pos - V3(0, len * 0.72, 0)), C(214, 240, 255), M.Ice, Enum.PartType.Ball); tip.Transparency = 0.1
  local pt = part(par, "IcicleTip2", V3(w * 0.22, len * 0.5, w * 0.22), CF(pos - V3(0, len * 0.98, 0)), C(232, 248, 255), M.Ice, Enum.PartType.Ball); pt.Transparency = 0.05
end
G.icicle = icicle
function G.frozen()
  local O = P.frozen
  local k = G.throne(O); local m = k.Model
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") then
      local n = d.Name
      if n == "Honed flagstone" then d.Material = M.Ice; d.Color = C(176, 206, 232)
      elseif n == "Lancet glass" then d.Material = M.Neon; d.Color = C(255, 176, 84); d.Transparency = 0
      elseif n == "Velvet runner" then d.Color = d.Color:Lerp(C(240, 246, 255), 0.55)
      else d.Color = d.Color:Lerp(C(226, 238, 255), 0.30) end
    end
  end
  local fx = model("Frost")
  local rng = Random.new(11)
  -- icicles: ceiling ribs, canopy valance, chandeliers, gallery rails
  for i = 1, 70 do
    local x = rng:NextNumber(-15, 15); local z = rng:NextNumber(-24, 22)
    local y = 15.4 + (22.5 - math.abs(x) * 0.55 - 15.4) * 0.55 + 4
    icicle(fx, O + V3(x, math.min(y, 21), z), rng:NextNumber(2.4, 5.2), rng:NextNumber(0.4, 0.8))
  end
  for i = 0, 17 do local u = (i + 0.5) / 18; icicle(fx, O + V3(-4.56 + 9.12 * u, 11.6, -15.7), rng:NextNumber(1.2, 2.4), 0.42) end
  for _, z in ipairs({-9, 12}) do for kk = 0, 7 do local a = kk * pi / 4; icicle(fx, O + V3(2.35 * cos(a), 16.2, z + 2.35 * sin(a)), 1.8, 0.4) end end
  for _, s in ipairs({-1, 1}) do for j = -4, 4 do icicle(fx, O + V3(s * 16.6, 9.2, -6 + j * 5), rng:NextNumber(1.4, 2.4), 0.44) end end
  -- snow drifts
  local function drift(x, z, w, h, d) ball(fx, "Drift", V3(w, h, d), CF(O + V3(x, h * 0.18, z)), C(244, 249, 255), M.Snow) end
  for _, s in ipairs({-1, 1}) do
    for i = 0, 6 do drift(s * (14.5 - (i % 2) * 1.2), -22 + i * 7, 7 + (i % 3) * 2, 3 + (i % 2) * 1.6, 8) end
    drift(s * 9, 14, 9, 2.8, 6)
  end
  drift(-10, -14, 12, 3.4, 8); drift(10, -15, 12, 3.2, 8); drift(0, 20, 18, 2.4, 6); drift(-6, 8, 7, 1.6, 5); drift(7.6, 4, 6, 1.5, 4)
  drift(0, -23, 24, 4.6, 6); drift(-4.4, -13.4, 4, 1.4, 2.6); drift(5, -12.6, 4.4, 1.3, 2.4)
  -- snow cap on the throne back, canopy
  ball(fx, "ThroneSnow", V3(6.2, 1.8, 3.2), CF(O + V3(0, 12.6, -18.6)), C(246, 250, 255), M.Snow)
  for _, s in ipairs({-1, 1}) do ball(fx, "ArmSnow", V3(1.4, 0.7, 3.4), CF(O + V3(s * 2.04, 5.2, -18.5)), C(246, 250, 255), M.Snow) end
  -- falling snow
  local ceil = part(fx, "SnowEmit", V3(34, 0.5, 50), CF(O + V3(0, 21, 0)), C(255, 255, 255)); ceil.Transparency = 1
  emitter(ceil, "Snowfall", {rate = 140, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(255, 255, 255), s0 = 0.22, s1 = 0.16, a0 = 0, a1 = 0.1, l0 = 6, l1 = 8, v0 = 1.2, v1 = 2.4, spread = 25, dir = Enum.NormalId.Bottom, acc = V3(0.3, -1.2, 0), le = 0.7, li = 0.2})
  -- the king, wrapped in the red canopy curtain, breath steaming
  local king = cast("King", "King", O + V3(0, 3.9, -18.5), O + V3(0, 0, 40), stage(), O.Y + 5.0)
  -- wrapped in a red curtain (head free), snow on the shoulders, icicles hanging off the crown, breath steam
  local ut = king:FindFirstChild("UpperTorso"); local us = ut.Size
  local wrap = ball(king, "CurtainWrap", V3(us.X * 1.75, us.Y * 1.55, us.Z * 2.3), ut.CFrame, C(170, 50, 66), M.Fabric); weld(king, "UpperTorso", wrap, CF(0, -0.5, -0.1))
  for i = -1, 1 do local st = ball(king, "WrapFold", V3(0.3, us.Y * 1.5, us.Z * 2.35), ut.CFrame, C(196, 76, 92), M.Fabric); weld(king, "UpperTorso", st, CF(i * us.X * 0.42, -0.5, -0.1)) end
  for _, sgn in ipairs({-1, 1}) do local sn = ball(king, "ShoulderSnow", V3(us.X * 0.85, 0.7, us.Z * 1.6), ut.CFrame, C(246, 250, 255), M.Snow); weld(king, "UpperTorso", sn, CF(sgn * us.X * 0.6, us.Y * 0.5 + 0.05, -0.1)) end
  local hd = king:FindFirstChild("Head"); local hs = hd.Size
  -- icicles hanging DOWN from the crown rim (front arc), a blue nose, a frosty moustache edge
  do
    local rng3 = Random.new(4)
    for i = 0, 10 do
      local a2 = math.rad(-75 + i * 15); local len = rng3:NextNumber(0.22, 0.42)
      local ic = part(king, "CrownIcicle", V3(0.09, len, 0.09), hd.CFrame, C(206, 238, 255), M.Ice, Enum.PartType.Ball); ic.Transparency = 0.1
      weld(king, "Head", ic, CF(math.sin(a2) * hs.X * 0.52, hs.Y * 0.5 - 0.02 - len * 0.5, -math.cos(a2) * hs.Z * 0.52))
    end
    local nose = ball(king, "BlueNose", V3(0.34, 0.3, 0.3), hd.CFrame, C(96, 150, 232), M.SmoothPlastic); weld(king, "Head", nose, CF(0, -hs.Y * 0.04, -hs.Z * 0.5 - 0.02))
    for _, sx in ipairs({-1, 1}) do local ch = ball(king, "BlueCheek", V3(0.45, 0.3, 0.1), hd.CFrame, C(150, 180, 240), M.SmoothPlastic); ch.Transparency = 0.35; weld(king, "Head", ch, CF(sx * hs.X * 0.27, -hs.Y * 0.06, -hs.Z * 0.5 - 0.01)) end
  end
  -- (crown snow cap removed: it read as a white blob)
  local mp = part(king, "BreathPoint", V3(0.2, 0.2, 0.2), hd.CFrame, C(255, 255, 255)); mp.Transparency = 1; weld(king, "Head", mp, CF(0, -hs.Y * 0.2, -hs.Z * 0.55))
  emitter(mp, "Breath", {rate = 0, col = C(235, 245, 255), s0 = 0.5, s1 = 2.0, a0 = 0.5, a1 = 1.0, l0 = 0.9, l1 = 1.4, v0 = 2, v1 = 4, spread = 10, dir = Enum.NormalId.Front, acc = V3(0, 1.0, 0), li = 0.4})
  return k, king
end

-- ===== WINDOW (435): a tall tower wall with a window, the king leaning out =====
function G.window()
  local O = P.window; local m = model("WindowSet")
  local function at(x, y, z) return CF(O.X + x, O.Y + y, O.Z + z) end
  local stone, trim = C(176, 170, 164), C(214, 206, 194)
  -- wall faces +Z (3 thick), opening x[-5,5], y[62.5,74.5]; the king stands behind a waist-high sill
  part(m, "WallL", V3(70, 140, 3), at(-40, 70, 0), stone, M.Slate); part(m, "WallR", V3(70, 140, 3), at(40, 70, 0), stone, M.Slate)
  part(m, "WallBelow", V3(10, 62.5, 3), at(0, 31.25, 0), stone, M.Slate); part(m, "WallAbove", V3(10, 65.5, 3), at(0, 107.25, 0), stone, M.Slate)
  for r = 0, 27 do for _, sx in ipairs({-40, 40}) do part(m, "CourseLine", V3(70, 0.3, 3.3), at(sx, 3 + r * 5, 0), C(132, 126, 122), M.Slate) end end
  for c = 0, 13 do for _, y in ipairs({20, 45, 90, 120}) do part(m, "Block", V3(0.3, 5, 3.3), at(-75 + c * 11 + (y % 2) * 3, y, 0), C(150, 144, 140), M.Slate) end end
  part(m, "Sill", V3(14, 1.4, 4.4), at(0, 62.6, 1.4), trim, M.Limestone)
  part(m, "FrameL", V3(1.6, 12.6, 2), at(-5.8, 68.6, 1.2), trim, M.Limestone); part(m, "FrameR", V3(1.6, 12.6, 2), at(5.8, 68.6, 1.2), trim, M.Limestone)
  part(m, "Lintel", V3(14, 1.8, 2), at(0, 75.4, 1.2), trim, M.Limestone)
  for _, s2 in ipairs({-1, 1}) do part(m, "Pennant", V3(0.4, 14, 5), at(s2 * 16, 80, 2.4), C(176, 52, 66), M.Fabric) end
  -- narrower opening: stone jambs and a low lintel, so the shouting face sits framed in the window
  for _, sx in ipairs({-1, 1}) do part(m, "JambIn", V3(2.0, 13, 2.2), at(sx * 4.1, 68.5, 1.0), C(170, 160, 150), M.Cobblestone) end
  part(m, "LintelIn", V3(10.4, 2.4, 2.2), at(0, 73.4, 1.0), C(176, 166, 154), M.Cobblestone)
  -- warm room behind
  part(m, "RoomBack", V3(40, 40, 1), at(0, 70, -22), C(130, 70, 80), M.Fabric); part(m, "RoomFloor", V3(40, 1, 22), at(0, 59.5, -11), C(120, 90, 70), M.WoodPlanks)
  part(m, "RoomCeil", V3(40, 1, 22), at(0, 79, -11), C(100, 80, 70), M.WoodPlanks); part(m, "RoomSideL", V3(1, 40, 22), at(-20, 70, -11), C(130, 70, 80), M.Fabric); part(m, "RoomSideR", V3(1, 40, 22), at(20, 70, -11), C(130, 70, 80), M.Fabric)
  local lamp = part(m, "RoomLamp", V3(1, 1, 1), at(0, 74, -8), C(255, 220, 160)); lamp.Transparency = 1; light(lamp, C(255, 214, 160), 2.6, 46)
  -- far ground and sea so the drop reads
  part(m, "Ground", V3(2400, 2, 2400), at(0, -1, 1200), C(110, 160, 84), M.Grass)
  for i = 1, 14 do ball(m, "Hill", V3(260, 70, 220), at(-700 + i * 100, -20, 900), C(118 + (i % 3) * 8, 164, 96), M.Grass) end
  for i = 1, 44 do
    local x, z = ((i * 53) % 560) - 280, 90 + ((i * 97) % 640)
    local w, hgt = 14 + (i % 3) * 3, 7 + (i % 4)
    local wall = C(232 - (i % 5) * 9, 208 - (i % 4) * 8, 172 - (i % 3) * 10)
    part(m, "Hut", V3(w, hgt, w * 0.9), at(x, hgt / 2, z), wall, M.Plaster)
    part(m, "Roof", V3(w + 3, 3.4, w * 0.9 + 3), at(x, hgt + 1.4, z), C(176 + (i % 3) * 14, 82, 58), M.ClayRoofTiles)
    part(m, "RoofRidge", V3(w + 3.4, 1.6, 3), at(x, hgt + 3.8, z), C(150, 66, 48), M.ClayRoofTiles)
    part(m, "Chimney", V3(2, 5, 2), at(x + w * 0.25, hgt + 4.4, z + 1), C(130, 90, 76), M.Brick)
    part(m, "Door", V3(2.6, 4, 0.4), at(x, 2, z - w * 0.45 - 0.2), C(100, 66, 40), M.WoodPlanks)
  end
  for i = 1, 12 do local a = i / 12 * math.pi * 0.9 + 0.1; part(m, "Peak", V3(300, 520, 300), at(math.cos(a) * 1300 - 200, 120, 1100 + math.sin(a) * 500), C(120, 134, 156), M.Slate, Enum.PartType.Ball) end
  -- stone block facing around the window (rough, varied), so the wall reads as real masonry
  do
    local PAL = {C(176, 168, 158), C(160, 152, 146), C(190, 180, 166), C(148, 140, 136), C(182, 172, 160)}
    local rng2 = Random.new(5)
    local y = 6; local row = 0
    while y < 138 do
      local h = rng2:NextNumber(4.2, 5.4); local x = -76 + (row % 2) * 4.5
      while x < 76 do
        local w = rng2:NextNumber(7, 11); local cx, cy = x + w / 2, y + h / 2
        local inWin = (cx + w / 2 > -7.2) and (cx - w / 2 < 7.2) and (cy + h / 2 > 60.5) and (cy - h / 2 < 77)
        if not inWin then part(m, "FaceBlock", V3(w - 0.5, h - 0.5, 0.7), at(cx, cy, 1.7), PAL[rng2:NextInteger(1, #PAL)], M.Cobblestone) end
        x = x + w
      end
      y = y + h; row = row + 1
    end
  end
  -- throne-room interior seen through the window: gold-striped tapestries, a crest, sconces, a chandelier, a long carpet, a bookshelf
  for i = -3, 3 do part(m, "TapestryStripe", V3(1.4, 38, 0.3), at(i * 5.4, 70, -21.4), (i % 2 == 0) and C(150, 112, 70) or C(96, 36, 52), M.Fabric) end
  for _, sx in ipairs({-15, 15}) do local sc = ball(m, "Sconce", V3(1.8, 2.4, 1.8), at(sx, 70, -16), C(255, 176, 80), M.Neon); light(sc, C(255, 190, 110), 1.6, 26) end
  for k = 0, 7 do local a = k * pi / 4; ball(m, "ChandBulb", V3(0.9, 1.2, 0.9), at(math.cos(a) * 3.2, 75.4, -11 + math.sin(a) * 3.2), C(255, 226, 150), M.Neon) end
  part(m, "Carpet", V3(8, 0.15, 21), at(0, 60.1, -11), C(150, 36, 46), M.Fabric)
  for r2 = 0, 3 do part(m, "ShelfBook", V3(0.8, 9, 6), at(-18.8, 66 + r2 * 4, -10), C(96 + r2 * 20, 60, 40), M.Wood) end
  -- the king leaning out of the window (looking +Z)
  local king = cast("King", "King", O + V3(0, 59.8, -0.4), O + V3(0, 60, 100), m)
  return m, king
end

-- ===== SKY (above the clouds) =====
function G.sky()
  local O = P.sky; local m = model("SkySet")
  part(m, "SkyAnchor", V3(2, 2, 2), CF(O), C(255, 255, 255)).Transparency = 1
  G.sunDisk(m, O + V3(2600, 60, 400))
  return m
end

-- ===== FAR CASTLE (441): a castle on a mountain, a faint orange glow in the ground beneath =====
function G.far()
  local O = P.far; local m = model("FarCastle")
  local function at(x, y, z) return CF(O.X + x, O.Y + y, O.Z + z) end
  -- the peak: stacked rock, a pedestal, side crags (the cloud sea tops out at y 470)
  local rock = {C(120, 106, 104), C(140, 122, 114), C(160, 140, 126)}
  ball(m, "Crag1", V3(520, 240, 440), at(0, 450, 0), rock[1], M.Slate)
  ball(m, "Crag2", V3(380, 190, 330), at(0, 510, 0), rock[2], M.Slate)
  ball(m, "Crag3", V3(280, 150, 250), at(0, 548, 0), rock[3], M.Slate)
  part(m, "Plateau", V3(26, 228, 228), at(0, 608, 0) * ANG(0, 0, rad(90)), rock[3], M.Slate, Enum.PartType.Cylinder)
  part(m, "PlateauStep", V3(44, 275, 275), at(0, 580, 0) * ANG(0, 0, rad(90)), rock[2], M.Slate, Enum.PartType.Cylinder)
  do
    local rr2 = Random.new(11)
    for i = 1, 22 do
      local a = i / 22 * pi * 2; local r = 114 + rr2:NextNumber(-4, 8); local d = rr2:NextNumber(46, 74)
      ball(m, "RimRock", V3(d, d, d), at(r * cos(a), 596 + rr2:NextNumber(-8, 4), r * sin(a)), rock[1 + i % 3], M.Slate)
    end
    for i = 1, 14 do
      local a = i / 14 * pi * 2 + 0.2; local r = 142; local d = rr2:NextNumber(60, 95)
      ball(m, "RimRock", V3(d, d, d), at(r * cos(a), 566 + rr2:NextNumber(-10, 6), r * sin(a)), rock[1 + (i + 1) % 3], M.Slate)
    end
    for i = 1, 12 do
      local a = pi * (0.12 + 0.76 * (i - 1) / 11) + rr2:NextNumber(-0.05, 0.05); local r = 150 + rr2:NextNumber(0, 20); local d = rr2:NextNumber(14, 26)
      local gpart = ball(m, "RimGlow", V3(d, d, d), at(r * cos(a), 540 + rr2:NextNumber(0, 62), r * sin(a)), C(255, 122, 28), M.Neon)
      gpart.CastShadow = false
    end
  end
  local rg = Random.new(7)
  for i = 1, 9 do
    local a = i / 9 * pi * 2 + rg:NextNumber(-0.2, 0.2); local rr = rg:NextNumber(150, 215)
    ball(m, "SideCrag", V3(rg:NextNumber(70, 130), rg:NextNumber(110, 190), rg:NextNumber(70, 130)), at(cos(a) * rr, 470 + rg:NextNumber(0, 50), sin(a) * rr), rock[i % 3 + 1], M.Slate)
  end
  -- Astra's living-castle masonry (compact: keep, turrets, ring wall, towers), scaled to read from far away
  local Mas = require(RS:WaitForChild("KDMasonry"):Clone()); local Fort = require(RS:WaitForChild("KDFortress"):Clone())
  local cm = Instance.new("Model"); cm.Name = "LivingCastle"; cm.Parent = m
  local b = Mas.at(cm, CF(O.X, 618, O.Z))
  Fort.keep(b)
  local function polar(r, a, y) return CF(r * sin(a), y, r * cos(a)) * ANG(0, a, 0) end
  for _, sp in ipairs({{-17, -6, 3.3, 27}, {17, -6, 3.3, 27}, {-23, -22, 2.9, 20}, {23, -22, 2.9, 20}}) do Fort.tower(b, "Flank tower", sp[1], sp[2], 2, sp[3], sp[4], true, 0) end
  cm:ScaleTo(3.4)
  do
    local bc, bs = cm:GetBoundingBox()
    cm:PivotTo(cm:GetPivot() + V3(O.X - bc.Position.X, 618 - (bc.Position.Y - bs.Y / 2), O.Z - bc.Position.Z))
  end
  for _, d in ipairs(cm:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.CastShadow = false end end
  -- window glow on the keep
  -- the furnace glow in the rock under the castle: bright orange pockets and cracks on the near face, plus light
  for i = 1, 22 do
    local a = rg:NextNumber(-1.25, 1.25); local yy = rg:NextNumber(488, 556)
    local f = math.sqrt(math.max(0, 1 - ((yy - 450) / 120) ^ 2))
    local pk = ball(m, "FurnaceGlow", V3(rg:NextNumber(16, 34), rg:NextNumber(6, 12), rg:NextNumber(16, 34)), at(sin(a) * 260 * f * 0.97, yy, cos(a) * 220 * f * 0.97 + 4), C(255, 96, 20), M.Neon)
    pk.Transparency = 0.1
  end
  for i = 1, 12 do
    local a = rg:NextNumber(-1.2, 1.2); local yy = 490 + i * 5
    local f = math.sqrt(math.max(0, 1 - ((yy - 450) / 120) ^ 2))
    local ck = part(m, "FurnaceCrack", V3(3.5, 1.2, rg:NextNumber(20, 48)), at(sin(a) * 262 * f, yy, cos(a) * 222 * f + 6) * ANG(0, a, rad(rg:NextNumber(-25, 25))), C(255, 120, 30), M.Neon)
  end
  local gl = ball(m, "GroundGlow", V3(60, 20, 40), at(0, 520, 180), C(255, 120, 40), M.Neon); gl.Transparency = 0.7
  light(gl, C(255, 140, 60), 6, 120)
  emitter(gl, "Embers", {rate = 14, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(255, 150, 60), s0 = 3, s1 = 0.5, a0 = 0, l0 = 4, l1 = 6, v0 = 8, v1 = 16, spread = 30, le = 1, li = 0})
  return m
end

-- ===== BASEMENT (bright enough to read, warm dragon glow) =====
function G.basement(withDragon)
  local O = P.basement; local m = model("Basement")
  local function at(x, y, z) return CF(O.X + x, O.Y + y, O.Z + z) end
  local stone, dark = C(138, 120, 108), C(98, 84, 78)
  part(m, "Floor", V3(200, 2, 180), at(0, -1, 0), C(120, 102, 90), M.Cobblestone)
  part(m, "Back", V3(200, 90, 4), at(0, 45, -80), stone, M.Brick)
  part(m, "WallL", V3(4, 90, 180), at(-100, 45, 0), stone, M.Brick); part(m, "WallR", V3(4, 90, 180), at(100, 45, 0), stone, M.Brick)
  part(m, "Front", V3(200, 90, 4), at(0, 45, 80), stone, M.Brick)
  part(m, "Ceiling", V3(200, 4, 180), at(0, 92, 0), dark, M.Slate)
  for i = -2, 2 do part(m, "Arch", V3(6, 8, 180), at(i * 40, 86, 0), dark, M.Slate) end
  for _, s in ipairs({-1, 1}) do for z = -60, 60, 40 do part(m, "Pillar", V3(10, 88, 10), at(s * 78, 44, z), dark, M.Slate) end end
  -- warm glow lights (the dragon belly is the main source)
  local pl = part(m, "GlowSrc", V3(2, 2, 2), at(0, 22, 0), C(255, 150, 60), M.Neon); pl.Transparency = 1; light(pl, C(255, 160, 80), 3.4, 160)
  for _, p in ipairs({{-90, -60}, {90, -60}, {-90, 40}, {90, 40}}) do
    local t = part(m, "Torch", V3(1.4, 7, 1.4), at(p[1], 22, p[2]), C(80, 56, 40), M.Wood); local f = ball(m, "TorchFlame", V3(3, 4.4, 3), at(p[1], 27, p[2]), C(255, 170, 70), M.Neon); light(f, C(255, 190, 110), 2.4, 64)
  end
  -- the kid's door far away at floor level
  part(m, "DoorFrame", V3(12, 14, 3), at(0, 7, 78), C(70, 52, 40), M.Wood); part(m, "DoorGlow", V3(8, 11, 1), at(0, 5.5, 76.6), C(255, 232, 190), M.Neon)
  -- hay and a bucket of fish
  for i = 1, 30 do part(m, "Hay", V3(0.4, 0.4, 5), at(-30 + (i * 37) % 60, 0.4, 20 + (i * 53) % 30 - 15) * ANG(0, i, 0), C(226, 196, 90), M.Fabric) end
  local dragon = nil
  if withDragon then dragon = KD.standIn(m, at(0, 0, 0) * ANG(0, 0, 0)) end
  return m, dragon
end

-- ===== SHOT TABLE =====
local S = G.SHOTS
S[404] = function() G.bake() end
S[409] = function() G.field(); G.cliff(); G.sky()
  G.drawing("sun", P.field + V3(0, 14, 400)); G.drawing("sea", P.field + V3(0, 14, 440)); G.drawing("sky", P.field + V3(0, 14, 480))
end
S[414] = function() G.throneAct() end
S[415] = function() G.throneAct(true) end
S[435] = function() G.window() end
S[439] = function() G.frozen() end
S[441] = function() G.far(); G.sky() end

-- ===== PHASE 2 casts (12-10). The client (KDX / ShotLib_KD3-5) moves + animates these locally; the server just creates them. =====
local OC, OH = P.cut, P.hb
local function metalPart(par, name, size, col) return part(par, name, size, CF(), col, M.Metal) end
local function fishProp(m, handName, off, scale)
  scale = scale or 1
  local f = ball(m, "Fish", V3(0.5, 0.5, 1.7) * scale, CF(), C(150, 190, 220), M.SmoothPlastic); weld(m, handName, f, off)
  local t = part(m, "FishTail", V3(0.12, 0.8, 0.7) * scale, CF(), C(110, 150, 190), M.SmoothPlastic); weld(m, handName, t, off * CF(0, 0, 0.95 * scale))
  local e = ball(m, "FishEye", V3(0.16, 0.16, 0.16) * scale, CF(), C(20, 20, 20), M.SmoothPlastic); weld(m, handName, e, off * CF(0.2 * scale, 0.1 * scale, -0.55 * scale))
  return f
end
local function bucketProp(m, fish)
  local base = CF(0, -1.05, 0)
  local b = part(m, "Bucket", V3(1.2, 1.7, 1.7), CF(), C(150, 104, 64), M.WoodPlanks, Enum.PartType.Cylinder); weld(m, "RightHand", b, base * ANG(0, 0, rad(90)))
  local band = part(m, "BucketBand", V3(0.2, 1.8, 1.8), CF(), C(80, 80, 88), M.Metal, Enum.PartType.Cylinder); weld(m, "RightHand", band, base * CF(0, 0.2, 0) * ANG(0, 0, rad(90)))
  if fish then
    for i, o in ipairs({{-0.3, 0.2}, {0.35, -0.3}, {0, 0.5}}) do fishProp(m, "RightHand", base * CF(o[1], 0.8, o[2]) * ANG(rad(-60 - i * 6), 0, rad(o[1] * 40)), 0.9) end
  end
end
local function mittsAndPot(m)
  for _, side in ipairs({"LeftHand", "RightHand"}) do
    local mt = ball(m, "Mitt", V3(1.25, 1.25, 1.25), CF(), C(220, 60, 50), M.Fabric); weld(m, side, mt, CF(0, -0.1, 0))
    local st = ball(m, "MittDot", V3(0.4, 0.4, 0.4), CF(), C(255, 230, 120), M.Fabric); weld(m, side, st, CF(0, -0.15, -0.55))
  end
  local h = m:FindFirstChild("Head"); local sz = h.Size
  local pot = part(m, "Pot", V3(1.6, 2.0, 2.0), CF(), C(96, 98, 108), M.Metal, Enum.PartType.Cylinder); weld(m, "Head", pot, CF(0, sz.Y * 0.5 + 0.5, 0) * ANG(0, 0, rad(90)))
  local rim = part(m, "PotRim", V3(0.2, 2.3, 2.3), CF(), C(70, 72, 82), M.Metal, Enum.PartType.Cylinder); weld(m, "Head", rim, CF(0, sz.Y * 0.5 - 0.2, 0) * ANG(0, 0, rad(90)))
  for _, sg in ipairs({-1, 1}) do local hd = part(m, "PotHandle", V3(0.5, 0.3, 0.3), CF(), C(70, 72, 82), M.Metal); weld(m, "Head", hd, CF(sg * 1.2, sz.Y * 0.5 + 0.55, 0)) end
end
local function chalkProp(m) local c = part(m, "Chalk", V3(0.2, 0.2, 0.8), CF(), C(255, 255, 250), M.SmoothPlastic); weld(m, "RightHand", c, CF(0, -0.3, -0.3) * ANG(rad(-70), 0, 0)) end
-- feather: a huge orange plume welded to the captain's helmet/head
local function feather(m)
  local h = m:FindFirstChild("Head"); local sz = h.Size
  local base = CF(0, sz.Y * 0.5 + 0.6, 0.1)
  local q = part(m, "FeatherQuill", V3(0.25, 4.2, 0.25), CF(), C(205, 170, 120), M.SmoothPlastic); weld(m, "Head", q, base * CF(0, 1.6, 0))
  for i = 0, 5 do
    local v = ball(m, "FeatherVane", V3(1.6 - i * 0.12, 1.5, 0.35), CF(), C(244 - i * 3, 236 - i * 4, 228 - i * 6), M.Fabric)
    weld(m, "Head", v, base * CF(0, 0.5 + i * 0.75, 0.05) * ANG(0, 0, rad(i % 2 == 0 and 8 or -8)))
  end
  local tip = ball(m, "FeatherTip", V3(0.9, 1.7, 0.3), CF(), C(225, 50, 52), M.Fabric); weld(m, "Head", tip, base * CF(0, 5.2, 0.05))
end
G.feather = feather
-- the house Hero with a prop kit; kind = bucket | fish | mitts | chalk | plain
function G.hero(kind, pos, face, rootY)
  local h = cast("Hero", "Hero", pos, face, stage(), rootY)
  if kind == "bucket" then bucketProp(h, true) elseif kind == "fish" then bucketProp(h, false); fishProp(h, "LeftHand", CF(0, -0.9, 0) * ANG(rad(-90), 0, 0), 1.2)
  elseif kind == "mitts" then mittsAndPot(h) elseif kind == "chalk" then chalkProp(h) end
  return h
end
-- stagehands: extra cast around a set (client positions them). list of {castName, asName}
function G.crew(list, origin)
  for _, e in ipairs(list) do cast(e[1], e[2], origin + (e[3] or V3()), origin + (e[3] or V3()) + V3(0, 0, -10), stage()) end
end
function G.captain(pos, face)
  local c = cast("KnightCaptain", "Captain", pos, face, stage()); feather(c); return c
end
function G.handshake()
  local k = G.throne(P.throne)
  local king = cast("King", "King", P.throne + V3(-1.8, 0.1, -12), P.throne + V3(3, 0, -12), stage())
  local env = cast("DarkKnight", "Envoy", P.throne + V3(1.8, 0.1, -12), P.throne + V3(-3, 0, -12), stage())
  return k, king, env
end
local SP = G.SHOTS

-- cutaway family (hero at the keeper mark; the client walks him around)
local KID = OC + V3(3, 0.3, -44)
S[402] = function() G.hero("bucket", OC + V3(-38, 0.3, -44), KID) end
S[403] = function() G.hero("bucket", KID, KID + V3(0, 0, -20)) end
S[405] = function() G.hero("fish", KID, KID + V3(0, 0, -20)) end
S[406] = function() G.hero("bucket", KID, KID + V3(0, 0, -20)) end
S[407] = function() G.hero("mitts", KID, KID + V3(0, 0, -20)) end
S[408] = function() G.hero("chalk", OC + V3(-10, 0.3, -44), OC + V3(-10, 0, -60)) end
S[411] = function() G.hero("plain", OC + V3(-6, 0.3, -44), KID + V3(0, 0, 20)) end
S[413] = function() G.hero("plain", OC + V3(-8, 0.3, -42), OC + V3(0, 0, 0)) end
S[416] = function() G.handshake() end
S[419] = function() G.captain(OC + V3(-2, 0.3, -42), OC + V3(0, 0, -100)) end
S[420] = function() G.hero("plain", OC + V3(40, 0.3, -42), OC + V3(0, 0, 0)); G.captain(OC + V3(-2, 0.3, -42), OC + V3(0, 0, 0)) end
S[434] = function() G.window() end
S[440] = function() G.sky(); G.hero('plain', P.sky2 + V3(0, 0, 0), P.sky2 + V3(0, 0, -10)) end
S[441] = function() G.far(); G.hero('plain', P.far2 + V3(0, 0, 0), P.far2 + V3(0, 0, -10)) end
S[418] = function() G.captain(P.st2 + V3(30, 43, 13), P.st2 + V3(0, 43, 0)) end
S[412] = function() end

local TOWN = {"Farmer", "Grandma", "Bard", "Baker", "Blacksmith", "Merchant", "TownKidFinn", "TownKidPip", "TownKidNell", "TownKidBea", "OldSage", "Herald"}
local function harborCast(o)
  o = o or {}
  if o.hero ~= false then G.hero("plain", OH + V3(-44, 6, -100), OH + V3(-44, 6, -126)) end
  if o.town ~= false then for _, n in ipairs(TOWN) do cast(n, n, OH + V3(-60, 6, -100), OH + V3(-44, 6, -126), stage()) end end
  if o.captain then G.captain(OH + V3(-30, 6, -110), OH + V3(-44, 6, -126)) end
end
G.harborCast = harborCast
for _, n in ipairs({421, 422, 423, 424, 425, 426, 427, 428, 429, 430}) do S[n] = function() harborCast({captain = true}) end end
for _, n in ipairs({431, 432, 433}) do S[n] = function() harborCast({captain = false}) end end
S[436] = function() G.window(); G.hero("plain", P.window + V3(0, 60, 40), P.window + V3(0, 60, 0), P.window.Y + 62) end
S[437] = function() harborCast({hero = true, town = false}) end
S[438] = function() harborCast({hero = false}) end
setmetatable(S, {__index = function() return function() end end})
return G
