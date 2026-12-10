-- ServerStorage.CastleStage3 (Claude, 12-10): staging for "THE LAST CASTLE DAY 3". Built on the Day 2 kit (CastleStage2 -> CastleStage -> Stager).
-- Shot keys 301-333 = shot-plan numbers (301-305 opening, 311-313 = [COMMENT BUILD] block). Shots animate in ShotLib_E1 (301-318) / ShotLib_E2 (319-333) with E3Common.
local SS, RS = game.ServerStorage, game:GetService("ReplicatedStorage")
local G = require(SS.CastleStage2)
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end   -- drop Day 2's stagings (Day 2 libs: ShotLib_D*)
local S = G.SHOTS
local K = require(RS.E3Common)
local C, M = Color3.fromRGB, Enum.Material
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos = math.rad, math.sin, math.cos
local GY, CX, CZ = K.GY, K.CX, K.CZ
local WORLD = workspace.Bank.Worlds.LastCastle
local function stage() return workspace.Stage end
local function dark(name, size, cf, col, mat, parent)
  local p = G.part(name, size, cf, col, mat or M.SmoothPlastic); p.CanCollide = false; p.CastShadow = false
  if parent then p.Parent = parent end; return p
end
local function solid(name, size, cf, col, mat, parent) local p = dark(name, size, cf, col, mat, parent); p.CastShadow = true; return p end
local function fxCore() G.flash("Flash"); G.burst("Spark", C(255, 236, 170)); G.burst("Dust", nil, "dust") end
-- ===== cast (same helpers as Day 2) =====
local function hip(m) local hum = m:FindFirstChildOfClass("Humanoid"); m:SetAttribute("Hip", hum.HipHeight + m.HumanoidRootPart.Size.Y / 2); return m end
local function castAt(name, as, x, z, yaw, y) if y == nil or y == 0 then y = GY end; return hip(G.cast(name, x, z, yaw, as, y)) end
local VILL = {"Baker", "Farmer", "Blacksmith", "Merchant", "Bard", "TownKidPip", "TownKidNell", "TownKidBea", "TownKidFinn", "Mira", "OldSage", "FriendlyWitch", "Brick", "Grandma", "Herald", "Wizard"}
local function villager(i, x, z, yaw, y) return castAt(VILL[(i - 1) % #VILL + 1], "V" .. i, x, z, yaw, y) end
local function crowd(n, cx, cz, rx, rz, seed)
  local rng = Random.new(seed or 5)
  for i = 1, n do
    local x, z
    for _ = 1, 20 do
      x = cx + rng:NextNumber(-rx, rx); z = cz + rng:NextNumber(-rz, rz)
      local ok = true
      for j = 1, i - 1 do local o = stage():FindFirstChild("V" .. j); if o and (V3(x, 0, z) - V3(o:GetPivot().X, 0, o:GetPivot().Z)).Magnitude < 2.1 then ok = false break end end
      if ok then break end
    end
    local m = villager(i, x, z, rng:NextNumber(150, 210)); m:SetAttribute("Ph", rng:NextNumber(0, 5))
  end
end
local function plate(name, text, w, h, col, bg)
  local p = dark(name, V3(w, h, 0.25), CF(0, -300, 0), bg or C(30, 24, 18), M.SmoothPlastic)
  for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
    local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.CanvasSize = Vector2.new(100 * w / h, 100); sg.LightInfluence = 0
    local tl = Instance.new("TextLabel"); tl.Name = "T"; tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.Text = text; tl.TextScaled = true; tl.Font = Enum.Font.FredokaOne; tl.TextColor3 = col or C(255, 225, 120)
    local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = C(20, 10, 0); st.Parent = tl; tl.Parent = sg; sg.Parent = p
  end
  return p
end
local function loafPart(name, cf, parent)
  local p = dark(name, V3(1.9, 1.0, 1.0), cf or CF(0, -300, 0), C(150, 98, 50), M.SmoothPlastic, parent)
  local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p; return p
end
local function ball(name, cf, d) local b = dark(name, V3(d or 1.4, d or 1.4, d or 1.4), cf or CF(0, -300, 0), C(34, 34, 40), M.Metal); b.Shape = Enum.PartType.Ball; return b end
local function lightAt(pos, col, br, rng, name) local f = dark(name or "Lt", V3(0.5, 0.5, 0.5), CF(pos), C(0, 0, 0)); f.Transparency = 1; local l = Instance.new("PointLight"); l.Color = col; l.Brightness = br; l.Range = rng; l.Parent = f; return f end
-- ===== the wall the shares built: E3_WALLN stones (default 1500), 76 per course, same ring/gate gap/radius as Day 2 =====
local H0 = (15 - GY) / 11
function G.wall3()
  G.d2setup()   -- parks Day 1's stockade
  local n = K.walln(); local courses = math.ceil(n / 76)
  local m = Instance.new("Model"); m.Name = "StoneWall"
  local rng = Random.new(836); local idx = 0; local da = (360 - 35) / 76
  for c = 0, courses - 1 do for k = 0, 75 do
    idx += 1
    if idx <= n then
      local a = rad(17.5 + (k + 0.5 + (c % 2) * 0.5) * da)
      local p = V3(CX + sin(a) * 42.3, GY + H0 * (c + 0.5), CZ + cos(a) * 42.3)
      local g = rng:NextInteger(122, 156)
      local s = G.part("S" .. idx, V3(rad(da) * 42.3 * 0.985, H0 - 0.04, 3.0), CF(p, p + V3(sin(a), 0, cos(a))), C(g, g + 2, g + 8), M.Slate, nil, m)
      s:SetAttribute("Idx", idx); s:SetAttribute("C", c); s:SetAttribute("K", k); s:SetAttribute("Rest", s.CFrame)
    end
  end end
  m.Parent = stage(); return m
end
function G.torches3(step)
  local top = K.topY(); local da = (360 - 35) / 76
  for k = 3, 75, step or 9 do
    local a = rad(17.5 + (k + 0.5) * da)
    local p = V3(CX + sin(a) * 42.3, top + 1.1, CZ + cos(a) * 42.3) + V3(sin(a), 0, cos(a)) * 0.8
    local t = dark("Torch" .. k, V3(0.5, 0.9, 0.5), CF(p), C(255, 150, 60), M.Neon)
    local l = Instance.new("PointLight"); l.Color = C(255, 170, 90); l.Brightness = 2.4; l.Range = 22; l.Parent = t
  end
end
-- stairs up the inside of the wall (tangential flight starting near the gate): step i at angle A0 + i*DA
local ST = {A0 = 40, DA = 1.55, R = 38.4}
function G.stairs3()
  local top = K.topY(); local n = math.ceil((top - GY) / 1.0); local f = Instance.new("Model"); f.Name = "Stairs"
  for i = 0, n - 1 do
    local a = rad(ST.A0 + i * ST.DA); local h = 1.0 * (i + 1)
    local p = V3(CX + sin(a) * ST.R, GY + h / 2, CZ + cos(a) * ST.R)
    local s = dark("St" .. i, V3(4.6, h, 2.2), CF(p, p + V3(sin(a), 0, cos(a))), C(150, 148, 142), M.Slate, f); s.CanCollide = true; s.CastShadow = true
  end
  f.Parent = stage(); f:SetAttribute("N", n); return f
end
function G.stairPos(i) local a = rad(ST.A0 + i * ST.DA); return V3(CX + sin(a) * ST.R, GY + 1.0 * (i + 1), CZ + cos(a) * ST.R), a end
-- ===== the bakery (own building, liftable roof). The world's Bakery is parked, not deleted =====
function G.e3setup()
  local pk = SS:FindFirstChild("E3_Parked") or Instance.new("Folder"); pk.Name = "E3_Parked"; pk.Parent = SS
  local b = WORLD.Dressing:FindFirstChild("Bakery"); if b then b.Parent = pk end
end
function G.e3restore() local pk = SS:FindFirstChild("E3_Parked"); local b = pk and pk:FindFirstChild("Bakery"); if b then b.Parent = WORLD.Dressing end end
function G.bakery3()
  G.e3setup()
  local pos = K.polar(K.BAKE_A, K.BAKE_R); local root = CF(V3(pos.X, GY, pos.Z), V3(CX, GY, CZ))   -- -Z (front, door) faces the castle centre
  local m = Instance.new("Model"); m.Name = "Bakery3"; m.Parent = stage()
  local W, D, Hh = 17, 13, 8.5
  local plaster, timber, terra = C(238, 214, 170), C(112, 72, 40), C(176, 88, 58)
  local function b(n, sz, off, col, mat) return solid(n, sz, root * CF(off), col, mat or M.SmoothPlastic, m) end
  b("Floor", V3(W + 1, 0.5, D + 1), V3(0, 0.25, 0), C(120, 100, 80), M.Wood)
  b("WallBack", V3(W, Hh, 0.8), V3(0, Hh / 2, D / 2), plaster); b("WallL", V3(0.8, Hh, D), V3(-W / 2, Hh / 2, 0), plaster); b("WallR", V3(0.8, Hh, D), V3(W / 2, Hh / 2, 0), plaster)
  b("FrontL", V3(5.5, Hh, 0.8), V3(-5.75, Hh / 2, -D / 2), plaster); b("FrontR", V3(5.5, Hh, 0.8), V3(5.75, Hh / 2, -D / 2), plaster); b("FrontTop", V3(6, 3.0, 0.8), V3(0, Hh - 1.5, -D / 2), plaster)
  for _, x in ipairs({-8.4, -2.9, 2.9, 8.4}) do b("Post", V3(0.7, Hh, 0.7), V3(x, Hh / 2, -D / 2 - 0.5), timber, M.Wood) end
  b("Beam", V3(W + 0.6, 0.7, 0.7), V3(0, Hh - 0.35, -D / 2 - 0.5), timber, M.Wood)
  b("Door", V3(3.6, 5.6, 0.4), V3(0, 2.8, -D / 2), C(130, 82, 44), M.Wood)
  for _, x in ipairs({-5.8, 5.8}) do local w = b("Window", V3(2.6, 2.6, 0.3), V3(x, 4.2, -D / 2 - 0.35), C(255, 205, 120), M.Neon); w.CastShadow = false end
  b("Counter", V3(10, 2.2, 2.2), V3(0, 1.6, -D / 2 + 2.6), C(140, 96, 56), M.Wood)
  for i = 1, 18 do loafPart("Loaf" .. i, root * CF(-4.5 + (i % 9) * 1.1, 3.0 + math.floor(i / 9) * 0.0, -D / 2 + 2.6 + ((i % 2) - 0.5) * 0.7) * ANG(0, i * 0.7, 0), m) end
  for _, y in ipairs({3.2, 5.4}) do b("Shelf", V3(12, 0.3, 1.6), V3(0, y, D / 2 - 1.2), timber, M.Wood)
    for i = 1, 8 do loafPart("SLoaf" .. y .. i, root * CF(-5 + i * 1.2, y + 0.65, D / 2 - 1.2) * ANG(0, i, 0), m) end end
  local oven = b("Oven", V3(4, 3.4, 3), V3(-W / 2 + 3, 1.7, D / 2 - 2.2), C(110, 100, 96), M.Slate)
  local glow = b("OvenGlow", V3(2.2, 1.2, 0.2), V3(-W / 2 + 3, 1.6, D / 2 - 3.65), C(255, 130, 40), M.Neon); glow.CastShadow = false
  lightAt((root * CF(0, 4.5, 0)).Position, C(255, 195, 120), 1.8, 18, "BakeryLight").Parent = m
  b("Chimney", V3(2.2, 5.0, 2.2), V3(5.2, Hh + 3.2, 3.0), C(150, 120, 100), M.Brick)
  local pe = Instance.new("ParticleEmitter"); pe.Texture = "rbxasset://textures/particles/smoke_main.dds"; pe.Color = ColorSequence.new(C(230, 225, 215)); pe.Rate = 5; pe.Lifetime = NumberRange.new(2.5, 4); pe.Speed = NumberRange.new(2, 3)
  pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 3.5)}); pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1)}); pe.Parent = m.Chimney
  local sign = plate("Sign", "BAKERY", 6.4, 1.8, C(255, 230, 150), C(112, 72, 40)); sign.CFrame = root * CF(0, Hh + 0.3, -D / 2 - 0.9); sign.Parent = m
  -- the roof: one model, pivot at the ridge centre (lib lifts it with PivotTo)
  local roof = Instance.new("Model"); roof.Name = "BakeryRoof"; roof.Parent = m
  local rc = root * CF(0, Hh + 2.4, 0)
  local half = W / 2 + 1.2; local slope = rad(28); local len = half / cos(slope)
  for _, s in ipairs({-1, 1}) do
    local sl = solid("Slab", V3(len, 0.7, D + 2.4), rc * ANG(0, 0, -s * slope) * CF(-s * len / 2 * 0 + s * (half / 2) * 0, 0, 0), terra, M.Slate, roof)
    sl.CFrame = rc * CF(s * half / 2, -half / 2 * math.tan(slope), 0) * ANG(0, 0, -s * slope) * CF(0, 0, 0)
    sl.Size = V3(len, 0.7, D + 2.4)
    for r = 1, 6 do local sh = solid("Shingle", V3(len, 0.2, 0.5), sl.CFrame * CF(0, 0.45, -D / 2 - 1.2 + r * (D + 2.4) / 7), C(150, 70, 48), M.Slate, roof) end
  end
  local ridge = solid("Ridge", V3(0.9, 0.9, D + 2.8), rc * CF(0, 0.25, 0), C(120, 56, 38), M.Slate, roof); roof.PrimaryPart = ridge
  roof:SetAttribute("Rest", roof:GetPivot()); roof:SetAttribute("TopY", Hh + 2.4)
  m:SetAttribute("Root", root); return m
end
-- ===== the Bone Giant: chin bar off, SurfaceAppearance Color (255,236,205), eyes back on, rest pose =====
function G.giantPrep3()
  local g = K.giant(); if not g then return end
  local bar = g:FindFirstChild("GoldChinLine"); if bar then bar:Destroy() end
  local mp = g:FindFirstChild("Mesh_0"); local sa = mp and mp:FindFirstChildOfClass("SurfaceAppearance"); if sa then sa.Color = C(255, 236, 205) end
  if mp then mp.Transparency = 0 end
  for _, n in ipairs({"EyeL", "EyeR"}) do local e = g:FindFirstChild(n); if e then e.Transparency = 0; local l = e:FindFirstChildOfClass("PointLight"); if l then l.Enabled = true end
    for _, pe in ipairs(e:GetChildren()) do if pe:IsA("ParticleEmitter") then pe.Enabled = true end end end end
  K.pose(g, K.STAND); K.place(g, K.GIANT_A, K.GIANT_R, 0)
  pcall(function() workspace.Terrain.Decoration = false end)
end
-- ===== BoneDragon stand-in (parts). If workspace.BoneDragon exists (Meshy), it is used and this is skipped =====
local function triParts(parent, a, b, c, col, group, thick, k)   -- two wedges forming a triangle; coordinates in the group's local frame
  a, b, c = a * k, b * k, c * k
  local ab, ac, bc = b - a, c - a, c - b
  local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
  if abd > acd and abd > bcd then c, a = a, c elseif acd > bcd and acd > abd then a, b = b, a end
  ab, ac, bc = b - a, c - a, c - b
  local right = ac:Cross(ab); if right.Magnitude < 1e-4 then return end; right = right.Unit
  local up = bc:Cross(right).Unit; local back = bc.Unit
  local height = math.abs(ab:Dot(up))
  for i = 1, 2 do
    local w = Instance.new("WedgePart"); w.Anchored = true; w.CanCollide = false; w.CanQuery = false; w.CanTouch = false; w.Material = M.Fabric; w.Color = col; w.CastShadow = true
    local cf
    if i == 1 then w.Size = V3(thick, height, math.abs(ab:Dot(back))); cf = CFrame.fromMatrix((a + b) / 2, right, up, back)
    else w.Size = V3(thick, height, math.abs(ac:Dot(back))); cf = CFrame.fromMatrix((a + c) / 2, -right, up, -back) end
    w:SetAttribute("G", group); w:SetAttribute("L", cf); w.Parent = parent
  end
end
function G.boneDragon(parent, k)
  local ex = workspace:FindFirstChild("BoneDragon"); if ex then ex:SetAttribute("Meshy", true); return ex end
  k = k or 1
  local m = Instance.new("Model"); m.Name = "BoneDragon"; m.Parent = parent or stage()
  local IV, IV2, DK, CY = C(255, 236, 205), C(226, 204, 168), C(26, 30, 42), C(110, 255, 235)
  local function put(p, group, lcf) p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p:SetAttribute("G", group); p:SetAttribute("L", lcf); p.Parent = m; return p end
  local function ballL(group, pos, sz, col, mat, name) local p = Instance.new("Part"); p.Name = name or "B"; p.Shape = Enum.PartType.Ball; p.Size = sz * k; p.Color = col or IV; p.Material = mat or M.SmoothPlastic; return put(p, group, CF(pos * k)) end
  local function blockL(group, pos, sz, col, rot, name, mat) local p = Instance.new("Part"); p.Name = name or "K"; p.Size = sz * k; p.Color = col or IV; p.Material = mat or M.SmoothPlastic; return put(p, group, CF(pos * k) * (rot or CF())) end
  local function rodL(group, a, b, d, col) local p = Instance.new("Part"); p.Name = "Rod"; p.Size = V3(d, d, (b - a).Magnitude) * k; p.Color = col or IV; p.Material = M.SmoothPlastic; return put(p, group, CFrame.lookAt((a + b) / 2 * k, b * k)) end
  -- spine, chest, ribs, pelvis
  for i = 0, 9 do ballL("body", V3(0, 0.3 * math.sin(i * 0.5), -8 + i * 2.1), V3(3.0 - i * 0.12, 2.8 - i * 0.1, 2.4), IV2, nil, "Vert") end
  blockL("body", V3(0, -0.4, 7.2), V3(4.6, 2.2, 3.0), IV2, nil, "Pelvis")
  for j = 1, 6 do local z = -7 + j * 1.5
    for _, s in ipairs({-1, 1}) do
      local pts = {V3(0.6 * s, 1.4, z), V3(3.0 * s, 1.0, z), V3(3.7 * s, -1.4, z), V3(2.4 * s, -3.6, z + 0.4)}
      for q = 1, 3 do rodL("body", pts[q], pts[q + 1], 0.42, IV) end
    end
  end
  blockL("body", V3(0, 0.2, -3), V3(4.2, 3.4, 8), DK, nil, "ChestDark", M.SmoothPlastic)
  local core = ballL("body", V3(0, 0.3, -4), V3(2.4, 2.4, 2.4), CY, M.Neon, "Core"); core.CastShadow = false
  local cl = Instance.new("PointLight"); cl.Color = CY; cl.Brightness = 1.2; cl.Range = 22; cl.Parent = core
  -- tail
  local prev = V3(0, -0.4, 8.5)
  for i = 1, 16 do local p = V3(math.sin(i * 0.45) * 1.8 * (i / 6), -0.5 - i * 0.12, 8.5 + i * 1.8); rodL("body", prev, p, math.max(0.3, 1.2 - i * 0.06), IV); ballL("body", p, V3(1, 1, 1) * math.max(0.5, 1.7 - i * 0.09), IV2); prev = p end
  -- legs with claws
  for _, z in ipairs({-5.5, 4}) do for _, s in ipairs({-1, 1}) do
    local a, b, c = V3(2.4 * s, -1.2, z), V3(3.6 * s, -4.2, z - 1.0), V3(3.8 * s, -7.6, z + 0.4)
    rodL("body", a, b, 0.9, IV); rodL("body", b, c, 0.7, IV); ballL("body", b, V3(1.2, 1.2, 1.2), IV2)
    for q = -1, 1 do rodL("body", c, c + V3(q * 0.7, -0.5, -1.6), 0.28, C(235, 225, 200)) end
  end end
  -- neck (7 vertebrae)
  for i = 0, 6 do local u = i / 6; ballL("neck", V3(0, 0.6 + u * 4.8, -8.4 - u * 4.6), V3(2.2 - u * 0.5, 2.2 - u * 0.5, 2.2), IV2, nil, "NV") end
  -- head (frame at the skull; pose puts it at HeadOff)
  ballL("head", V3(0, 0, 0), V3(4.6, 4.0, 5.0), IV, nil, "Skull")
  blockL("head", V3(0, -0.5, -3.6), V3(2.4, 1.8, 5.2), IV, nil, "Snout")
  blockL("head", V3(0, 0.8, -1.6), V3(3.8, 0.7, 2.4), IV2, nil, "Brow")
  for _, s in ipairs({-1, 1}) do
    rodL("head", V3(1.5 * s, 1.6, 1.0), V3(3.4 * s, 4.6, 4.2), 0.55, IV2); rodL("head", V3(1.2 * s, 1.5, 1.8), V3(2.2 * s, 3.2, 5.0), 0.4, IV2)
    ballL("head", V3(0, 0, 0), V3(0.01, 0.01, 0.01), IV, nil, "Pad")
    blockL("head", V3(1.65 * s, 0.4, -2.4), V3(1.5, 1.4, 1.2), DK, nil, "Socket", M.SmoothPlastic)
    local e = ballL("head", V3(1.7 * s, 0.4, -2.9), V3(0.95, 0.95, 0.95), CY, M.Neon, "Eye"); e.CastShadow = false
    local l = Instance.new("PointLight"); l.Color = CY; l.Brightness = 1.4; l.Range = 18; l.Parent = e
    blockL("head", V3(0.5 * s, -0.5, -6.2), V3(0.4, 0.4, 0.4), DK, nil, "Nostril")
  end
  for q = -2, 2 do blockL("jaw", V3(q * 0.42, 0.55, -4.7), V3(0.24, 0.55, 0.24), C(255, 250, 235), nil, "Fang") end
  blockL("jaw", V3(0, -1.6, -3.3), V3(1.9, 0.7, 5.0), IV, nil, "LowerJaw")
  local mouth = blockL("head", V3(0, -1.2, -4), V3(0.5, 0.5, 0.5), C(0, 0, 0), nil, "MistPoint"); mouth.Transparency = 1
  local pe = Instance.new("ParticleEmitter"); pe.Texture = "rbxasset://textures/particles/smoke_main.dds"; pe.Color = ColorSequence.new(C(150, 215, 255)); pe.LightEmission = 0.4; pe.Rate = 14
  pe.Lifetime = NumberRange.new(1.5, 2.5); pe.Speed = NumberRange.new(2, 4); pe.SpreadAngle = Vector2.new(25, 25); pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 3)})
  pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1)}); pe.EmissionDirection = Enum.NormalId.Front; pe.Parent = mouth
  -- wings (build the right wing, mirror for the left): inner frame at the shoulder (+X out), outer frame at the wrist
  local ARM = 24
  for _, s in ipairs({-1, 1}) do
    local nm = s < 0 and "L" or "R"; local gi, go = "wingIn" .. nm, "wingOut" .. nm
    local function X(v) return V3(v.X * s, v.Y, v.Z) end
    rodL(gi, X(V3(0, 0, 0)), X(V3(ARM, 0, 0)), 1.1, IV); ballL(gi, X(V3(0, 0, 0)), V3(2, 2, 2), IV2); ballL(gi, X(V3(ARM, 0, 0)), V3(1.8, 1.8, 1.8), IV2)
    rodL(gi, X(V3(0, -0.2, 0)), X(V3(-0.5, -0.4, 8)), 0.5, IV)
    local tips = {V3(19, 0.5, -9), V3(31, -0.5, 1.5), V3(30, -1.5, 14), V3(21, -2.5, 22)}
    for _, t in ipairs(tips) do rodL(go, X(V3(0, 0, 0)), X(t), 0.55, IV); ballL(go, X(t), V3(0.8, 0.8, 0.8), IV2) end
    local memb = C(34, 38, 52)
    -- inner membrane: shoulder, wrist, body trailing edge
    triParts(m, X(V3(0, -0.5, 0)), X(V3(ARM, -0.5, 0)), X(V3(-1.5, -1.5, 22)), memb, gi, 0.12, k)
    -- outer fan with notched (tattered) trailing edges
    local fan = {V3(0, -0.5, 0), tips[1], tips[2], tips[3], tips[4], V3(-26, -1.5, 22)}
    for i = 2, 5 do local a, b = fan[i], fan[i + 1]; local mid = (a + b) / 2 * 0.82 + V3(0, -0.3, 0)
      triParts(m, X(V3(0, -0.5, 0)), X(a), X(mid), memb, go, 0.12, k); triParts(m, X(V3(0, -0.5, 0)), X(mid), X(b), memb, go, 0.12, k) end
    triParts(m, X(V3(0, -0.5, 0)), X(fan[5]), X(fan[6]), memb, go, 0.12, k)
    triParts(m, X(V3(0, -0.5, 0)), X(tips[1]), X(V3(8, 0, -2)), memb, go, 0.12, k)
  end
  m:SetAttribute("Shoulder", V3(4.5, 2.6, -2.2) * k); m:SetAttribute("Arm", ARM * k); m:SetAttribute("HeadOff", V3(0, 6.4, -13.5) * k); m:SetAttribute("Scale", k)
  m.PrimaryPart = nil
  K.dragonPose(m, CF(0, -400, 0), 0, 0.2, 0, 0, 0)
  return m
end
-- ===== scene builder =====
local function scene(o)
  o = o or {}
  pcall(function()   -- Day 2's name sign hangs on the wall; Day 3 builds its own plates, so park it for the run (client-side only, gone when play stops)
    local np = workspace.Bank.Worlds.LastCastle.Dressing:FindFirstChild("NamePlank")
    if np and not np:GetAttribute("E3Away") then np:SetAttribute("E3Away", true); np:PivotTo(np:GetPivot() + V3(0, -300, 0)) end
  end)
  G.giantPrep3()
  G.wall3(); G.torches3(o.torch or 9)
  if o.bakery ~= false then G.bakery3() end
  if o.stairs then G.stairs3() end
  if o.fire then lightAt(V3(CX + 2, 6, CZ + 14), C(255, 160, 80), 0.8, 45, "Fire") end
  fxCore()
end
local PEB_P = function() return K.pebblePost() end
-- 1-2 opening: close over Pebble (the rig is created by the lib)
S[301] = function() scene({}) end
S[302] = function() scene({}) end
-- 3 follow / 4 share / 5 save
S[303] = function() scene({})
  for i = 1, 10 do villager(i, CX, CZ + 10, 0, 0)
    if i % 2 == 0 then local st = dark("Carry" .. i, V3(2.2, 1.6, 2.2), CF(0, -300, 0), C(150, 152, 158), M.Slate); st.CanCollide = false else loafPart("Carry" .. i) end end end
S[304] = function() scene({}); local fl = G.part("FlyStone", V3(3.1, 1.15, 3.0), CF(0, -300, 0), C(150, 152, 158), M.Slate); fl.CanCollide = false end
S[305] = function() scene({}); loafPart("FlyLoaf"); villager(1, CX + 13, CZ + 26.2, 0)
  local x, z = CX + 9, CZ + 26; local w = C(190, 138, 82)
  dark("CrateFloor", V3(3.6, 0.3, 3.0), CF(x, GY + 0.2, z), w, M.Wood); dark("CrateF", V3(3.6, 1.5, 0.3), CF(x, GY + 0.9, z - 1.5), w, M.Wood); dark("CrateB", V3(3.6, 1.5, 0.3), CF(x, GY + 0.9, z + 1.5), w, M.Wood)
  dark("CrateL", V3(0.3, 1.5, 3.0), CF(x - 1.8, GY + 0.9, z), w, M.Wood); dark("CrateR", V3(0.3, 1.5, 3.0), CF(x + 1.8, GY + 0.9, z), w, M.Wood)
  for i = 1, 3 do loafPart("In" .. i, CF(x - 0.9 + i * 0.7, GY + 0.75, z + (i % 2) * 0.5 - 0.3) * ANG(0, i * 1.7, 0)) end end
-- 6-7 the wall climbs the giant's leg; tilt up to the chin: a glowing goal line on the leg
local function goalLine() local f = dark("KneeLine", V3(40, 0.35, 0.35), CF(0, -300, 0), C(255, 205, 90), M.Neon); f.Transparency = 0.15; return f end
S[306] = function() scene({}); goalLine() end
S[307] = function() scene({}); goalLine() end
-- 8-10 night: survivors on the stairs pass cannonballs
local function chain(n)
  for i = 1, n do local p, a = G.stairPos(2 + (i - 1) * 3); local v = villager(i, p.X, p.Z, 0, p.Y); ball("Ball" .. i); loafPart("Bite" .. i) end
end
S[308] = function() scene({stairs = true, torch = 5}); chain(8); lightAt(V3(CX + 20, K.topY() + 4, CZ + 30), C(255, 190, 120), 1.5, 40, "Warm") end
S[309] = function() scene({stairs = true, torch = 5}); chain(8); lightAt(V3(CX + 20, K.topY() + 4, CZ + 30), C(255, 190, 120), 1.5, 40, "Warm") end
S[310] = function() scene({torch = 5}); loafPart("PebLoaf"); for i = 1, 6 do ball("Stack" .. i) end end
-- 311-313 [COMMENT BUILD] block (filled tonight): 311 plaque, 312 name plate reveal, 313 the build working (stub = giant looks at the wall)
S[311] = function() scene({}); plate("CommentPlaque", RS:GetAttribute("E3_COMMENT") or "MOST LIKED COMMENT", 9.5, 4.2, C(60, 40, 20), C(180, 150, 100)); plate("LikeCount", RS:GetAttribute("E3_LIKES") or "0 LIKES", 4.2, 1.3, C(255, 120, 130), C(60, 40, 30)) end
S[312] = function() scene({}); plate("NamePlate", RS:GetAttribute("E3_NAME") or "YOUR NAME", 8.0, 1.8, C(255, 225, 120), C(110, 80, 40)); plate("BuiltFrom", "BUILT FROM A COMMENT", 11, 1.4, C(255, 255, 255), C(40, 40, 50)) end
S[313] = function() scene({}) end
-- 14-16 the bakery roof lifts off; roof-off view from inside; Pebble's eyes
S[314] = function() scene({}); G.torches3(9) end
S[315] = function() scene({}); for i = 1, 4 do villager(i, K.polar(K.BAKE_A, K.BAKE_R - 12).X + i * 1.2 - 3, K.polar(K.BAKE_A, K.BAKE_R - 12).Z, 0) end end
S[316] = function() scene({}) end
-- 17-18 aim at the knee; fire
S[317] = function() scene({}) end
S[318] = function() scene({}); local kc = dark("Kneecap", V3(5.4, 5.0, 4.0), CF(0, -300, 0), C(255, 236, 205), M.SmoothPlastic); kc.Shape = Enum.PartType.Ball; plate("Pop", "POP", 7, 3.2, C(255, 230, 90), C(0, 0, 0)).Transparency = 1 end
-- 19-20 the kneel and the chin landing; 21 face to face; 22 fuse
local function kneelScene() scene({}); local kc = dark("Kneecap", V3(5.4, 5.0, 4.0), CF(0, -300, 0), C(255, 236, 205), M.SmoothPlastic); kc.Shape = Enum.PartType.Ball; kc.Transparency = 1 end
S[319] = kneelScene; S[320] = kneelScene; S[321] = kneelScene
S[322] = function() kneelScene() end
-- 23 one shot: skull flies, bones fall like blocks; 24 cheer
S[323] = function() kneelScene(); local sp = dark("Pop2", V3(1, 1, 1), CF(0, -300, 0), C(255, 255, 255), M.Neon); sp.Transparency = 1 end
S[324] = function() scene({}); crowd(26, CX + 6, CZ + 30, 12, 8, 17) end
-- 25-26 the old tower cracks like an egg: neon cracks, inner glow
local function crackLines()
  local f = Instance.new("Model"); f.Name = "EggCracks"; local rng = Random.new(8)
  for i = 1, 22 do local p = dark("Cr" .. i, V3(0.35, 0.35, rng:NextNumber(3, 8)), CF(0, -300, 0), C(110, 255, 235), M.Neon); p:SetAttribute("S", rng:NextNumber(0, 1)); p:SetAttribute("A", rng:NextNumber(0, 6.283)); p:SetAttribute("Hh", rng:NextNumber(0, 1)); p.Parent = f end
  f.Parent = stage()
  local g = lightAt(V3(CX - 25, 14, -16), C(110, 255, 235), 0, 40, "EggGlow")
end
S[325] = function() scene({}); crackLines() end
S[326] = function() scene({}); crackLines() end
-- 27-28 the dragon climbs out and spreads its wings
S[327] = function() scene({}); crackLines() end
S[328] = function() scene({}) end
-- 29-30 the roof: ghost outline + stones filling it; bread crates
local function ghostRoof()
  local f = Instance.new("Model"); f.Name = "RoofGhost"; local top = K.topY() + 7
  for k = 0, 71 do
    local a0, a1 = rad(18 + k * 4.5), rad(18 + (k + 1) * 4.5)
    local p0 = V3(CX + sin(a0) * 42.3, top, CZ + cos(a0) * 42.3); local p1 = V3(CX + sin(a1) * 42.3, top, CZ + cos(a1) * 42.3)
    dark("R" .. k, V3(0.3, 0.3, (p1 - p0).Magnitude + 0.1), CF((p0 + p1) / 2, p1), C(110, 255, 235), M.Neon, f).Transparency = 0.25
  end
  for r = 1, 8 do local a = rad(r * 40); dark("Beam" .. r, V3(0.3, 0.3, 84), CF(V3(CX, top, CZ), V3(CX + sin(a), top, CZ + cos(a))), C(110, 255, 235), M.Neon, f).Transparency = 0.4 end
  f.Parent = stage()
  local fill = Instance.new("Model"); fill.Name = "RoofStones"; local rng = Random.new(42)
  for i = 1, 90 do local a = rng:NextNumber(0, 6.283); local r = 8 + 32 * math.sqrt(rng:NextNumber()); local g = rng:NextInteger(130, 160)
    local s = dark("RS" .. i, V3(rng:NextNumber(5, 8), 1.0, rng:NextNumber(4, 6)), CF(0, -300, 0), C(g, g + 2, g + 8), M.Slate, fill); s:SetAttribute("X", CX + sin(a) * r); s:SetAttribute("Z", CZ + cos(a) * r); s:SetAttribute("Y", top); s:SetAttribute("R", rng:NextNumber(0, 6.28)) end
  fill.Parent = stage()
end
S[329] = function() scene({}); ghostRoof() end
S[330] = function() scene({}); ghostRoof()
  for i = 1, 4 do local x, z = CX - 12 + i * 5, CZ + 12; local w = C(190, 138, 82)
    dark("CrateFloor" .. i, V3(3.6, 0.3, 3.0), CF(x, GY + 0.2, z), w, M.Wood); dark("CrateF" .. i, V3(3.6, 1.5, 0.3), CF(x, GY + 0.9, z - 1.5), w, M.Wood); dark("CrateB" .. i, V3(3.6, 1.5, 0.3), CF(x, GY + 0.9, z + 1.5), w, M.Wood)
    dark("CrateL" .. i, V3(0.3, 1.5, 3.0), CF(x - 1.8, GY + 0.9, z), w, M.Wood); dark("CrateR" .. i, V3(0.3, 1.5, 3.0), CF(x + 1.8, GY + 0.9, z), w, M.Wood)
    for j = 1, 5 do loafPart("CL" .. i .. j, CF(x - 1.2 + (j % 3) * 1.1, GY + 0.8 + (j > 3 and 0.8 or 0), z + (j % 2) * 0.6 - 0.3) * ANG(0, j, 0)) end end end
-- 31 gate opens for one more survivor under the shadow; 32 blank plate on new stones; 33 the dragon's eye
S[331] = function() scene({}); villager(1, CX, CZ + 66, 180, 0); local t = dark("Plus1", V3(4.4, 2.8, 0.05), CF(0, -300, 0), C(0, 0, 0)); t.Transparency = 1 end
S[332] = function() scene({}); plate("YourName", "YOUR NAME HERE", 9, 2.4, C(70, 48, 16), C(214, 168, 62))
  for i = 1, 40 do local g = math.random(130, 160); dark("NS" .. i, V3(3.0, 1.2, 2.4), CF(CX - 14 + (i % 14) * 3.1, GY + 0.6 + math.floor((i - 1) / 14) * 1.2, CZ + 22 + ((i * 7) % 5) * 0.5) * ANG(0, i * 0.3, 0), C(g, g + 2, g + 8), M.Slate) end end
S[333] = function() scene({}); local pr = dark("EyeRef", V3(1, 1, 1), CF(0, -300, 0), C(255, 255, 255), M.Neon); pr.Transparency = 1 end
-- 34 THE SURVIVOR WALL: a carved stone monument inside the castle; names are K.SURVIVORS; the last slot is chiselled in the shot
function G.survivorWall()
  local old = workspace.Stage:FindFirstChild("SurvivorWall"); if old then old:Destroy() end
  local f = Instance.new("Model"); f.Name = "SurvivorWall"
  local names = K.SURVIVORS; local cols = K.WALL_COLS; local cell = K.WALL_CELL
  local rows = math.ceil((#names + 1) / cols); local W = cols * cell.X + 1.6; local Hh = rows * cell.Y + 4.2
  local a = K.WALL_A; local ctr = K.polar(a, K.WALL_R); local inward = (V3(CX, 0, CZ) - ctr) * V3(1, 0, 1); inward = inward.Unit
  local base = CF(V3(ctr.X, GY + Hh / 2, ctr.Z), V3(ctr.X, GY + Hh / 2, ctr.Z) + inward)   -- front (-Z local) faces the courtyard
  local slab = solid("Slab", V3(W + 1.4, Hh + 1.0, 2.4), base * CF(0, 0, 0.2), C(70, 66, 66), M.Slate, f)
  local face = solid("Face", V3(W, Hh, 0.5), base * CF(0, 0, -1.2), C(138, 132, 128), M.Slate, f)
  local cap = solid("Cap", V3(W + 2.4, 1.2, 3.2), base * CF(0, Hh / 2 + 0.9, 0.2), C(60, 56, 56), M.Slate, f)
  local sg = Instance.new("SurfaceGui"); sg.Name = "Names"; sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.LightInfluence = 0.8; sg.Brightness = 0.9; sg.Parent = face
  local PX = 60
  local function engr(parent, text, x, y, w, h, size, key)
    for i = 1, 2 do
      local l = Instance.new("TextLabel"); l.BackgroundTransparency = 1; l.Text = text; l.Font = Enum.Font.Antique; l.TextSize = size; l.TextScaled = false
      l.Size = UDim2.fromOffset(w, h); l.Position = UDim2.fromOffset(x + (i == 1 and 2 or 0), y + (i == 1 and 2 or 0))
      l.TextColor3 = i == 1 and Color3.fromRGB(238, 214, 176) or Color3.fromRGB(38, 28, 22); l.TextTransparency = i == 1 and 0.35 or 0.05
      l.Name = key and (key .. i) or "T"; l.Parent = parent
    end
  end
  engr(sg, "THE SURVIVORS", 0, 0.4 * PX, W * PX, 2.2 * PX, 96, "Title")
  for i = 1, #names + 1 do
    local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
    local x = 0.8 * PX + c * cell.X * PX; local y = (3.4 + r * cell.Y) * PX
    local you = i == #names + 1
    engr(sg, you and "" or names[i], x, y, cell.X * PX, cell.Y * PX, 60, you and "You" or nil)
  end
  -- the empty slot: a pale carved outline waiting for the chisel
  local c, r = #names % cols, math.floor(#names / cols)
  local sx = (-W / 2 + 0.8 + c * cell.X + cell.X / 2); local sy = (Hh / 2 - 3.4 - r * cell.Y - cell.Y / 2)
  f:SetAttribute("SlotX", -sx); f:SetAttribute("SlotY", sy); f:SetAttribute("Cols", cols); f:SetAttribute("Rows", rows)
  f:SetAttribute("Cell", cell.X); f:SetAttribute("W", W); f:SetAttribute("H", Hh)
  f:SetAttribute("Inward", inward); f:SetAttribute("Base", base)
  f.Parent = workspace.Stage
  -- two torches either side (warm flicker animated by the lib)
  for i, sx2 in ipairs({-W / 2 - 1.2, W / 2 + 1.2}) do
    local tp = base * CF(sx2, -Hh / 2 + 7.5, -1.6)
    local pole = dark("TorchPole" .. i, V3(0.35, 3.0, 0.35), tp, C(70, 46, 26), M.Wood, f)
    local fl = dark("TorchFlame" .. i, V3(0.9, 1.5, 0.9), tp * CF(0, 1.9, 0), C(255, 170, 70), M.Neon, f)
    local l = Instance.new("PointLight"); l.Name = "Flame"; l.Color = C(255, 170, 90); l.Brightness = 2.4; l.Range = 34; l.Shadows = false; l.Parent = fl
  end
  for _, nm in ipairs({"Chisel", "HammerHead", "HammerHandle"}) do local q = dark(nm, V3(0.3, 0.3, 0.3), CF(0, -300, 0), C(150, 150, 158), M.Metal, f); if nm == "HammerHandle" then q.Color = C(110, 74, 40); q.Material = M.Wood end end
end
S[334] = function() scene({}); G.survivorWall() end
return G
