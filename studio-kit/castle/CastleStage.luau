-- ServerStorage.CastleStage (Claude, 12-08): staging for "DAY 1: THE LAST CASTLE". Requires Stager helpers.
local G = require(game.ServerStorage.Stager)
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end
local S = G.SHOTS
local SS = game.ServerStorage
local C, M = Color3.fromRGB, Enum.Material
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad = math.rad
local function stage() return workspace.Stage end
local function hip(m) local hum = m:FindFirstChildOfClass("Humanoid"); m:SetAttribute("Hip", hum.HipHeight + m.HumanoidRootPart.Size.Y / 2); return m end
local GY = 2.0
local function castAt(name, as, x, z, yaw, y) if y == nil or y == 0 then y = GY end; local m = G.cast(name, x, z, yaw, as, y); return hip(m) end
local CX, CZ, R, WY = 20000, 0, 42, 9.0
local KIT = SS.CastleKit
local function kit(name, as) local m = KIT[name]:Clone(); m.Name = as or name; m.Parent = stage(); return m end
local function polar(a, r) return CX + math.sin(rad(a)) * r, CZ + math.cos(rad(a)) * r end
-- ===== FX =====
function G.flash(name, col, mat)
  local p = G.part(name, V3(1, 1, 1), CF(0, -300, 0), col or C(255, 250, 230), mat or M.Neon, Enum.PartType.Ball)
  p.CastShadow = false; p.Transparency = 1; return p
end
local function pe(name, tex, col, size, life, speed, spread, parent, light)
  local e = Instance.new("ParticleEmitter"); e.Name = name; e.Texture = tex; e.Color = ColorSequence.new(col); e.LightEmission = light or 0.6
  e.Size = size; e.Lifetime = life; e.Speed = speed; e.SpreadAngle = spread; e.Rate = 0; e.Parent = parent; return e
end
function G.burst(name, col, kind)
  local p = G.part(name, V3(0.2, 0.2, 0.2), CF(0, -300, 0), C(0, 0, 0)); p.Transparency = 1
  if kind == "dust" then
    pe("PE", "rbxasset://textures/particles/smoke_main.dds", col or C(150, 120, 90), NumberSequence.new(1.0, 4.5), NumberRange.new(0.8, 1.6), NumberRange.new(5, 12), Vector2.new(80, 10), p, 0).Transparency = NumberSequence.new(0.35, 1)
  else
    local e = pe("PE", "rbxasset://textures/particles/sparkles_main.dds", col or C(255, 230, 150), NumberSequence.new(0.6, 0), NumberRange.new(0.3, 0.8), NumberRange.new(10, 28), Vector2.new(180, 180), p, 1)
    e.Drag = 4
  end
  return p
end
local function fog(name, cf, size, col)
  local p = G.part(name, size, cf, C(0, 0, 0)); p.Transparency = 1
  local e = pe("Fog", "rbxasset://textures/particles/smoke_main.dds", col or C(200, 190, 210), NumberSequence.new(5, 9), NumberRange.new(6, 9), NumberRange.new(0.2, 0.6), Vector2.new(10, 10), p, 0)
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.82), NumberSequenceKeypoint.new(1, 1)})
  e.Rate = 8; e.Shape = Enum.ParticleEmitterShape.Box; e.EmissionDirection = Enum.NormalId.Top; e:SetAttribute("Warm", 6)
  return p
end
-- a gold "+1" tag (SurfaceGui, both faces)
local function tag(name, text, w, h, col)
  local p = G.part(name, V3(w, h, 0.05), CF(0, -300, 0), C(0, 0, 0)); p.Transparency = 1; p.CastShadow = false
  for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
    local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.CanvasSize = Vector2.new(100 * w / h, 100); sg.LightInfluence = 0; sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
    local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.Text = text; tl.TextScaled = true; tl.Font = Enum.Font.FredokaOne
    tl.TextColor3 = col or C(255, 220, 90); tl.Parent = sg
    local st = Instance.new("UIStroke"); st.Thickness = 5; st.Color = C(60, 30, 0); st.Parent = tl
    sg.Parent = p
  end
  return p
end
-- ===== cast =====
local function max(x, z, yaw, y) return castAt("CaptainMax", "Max", x, z, yaw, y) end
local function pebble() return G.creature("Pebble", CF(CX, -60, CZ), "Pebble") end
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
    local m = villager(i, x, z, 180 + rng:NextNumber(-25, 25)); m:SetAttribute("Ph", rng:NextNumber(0, 5))
  end
end
local function hands() local h = kit("BoneHands", "Hands"); for _, m in ipairs(h:GetChildren()) do m:SetAttribute("Rest", m:GetPivot()) end; return h end
local function leaf() local l = kit("Leaf", "Leaf"); l:SetAttribute("Rest", l:GetPivot()); return l end
local WARRIORS = {"SkeletonWarrior", "SkelSpear", "SkelArcher", "SkeletonWarrior", "SkelBrute", "SkelSpear", "Skeleton"}
local function skel(i, x, z, yaw, y, warrior) return castAt(warrior and WARRIORS[(i - 1) % #WARRIORS + 1] or "Skeleton", "Sk" .. i, x, z, yaw, y) end
-- a far skeleton: a static copy of one of the armored types (no Humanoid), feet on the ground, facing the castle (+Z)
local FARSRC = {}
local function farSkel(i, x, z, y)
  local name = WARRIORS[(i * 7 - 1) % #WARRIORS + 1]
  local src = FARSRC[name]
  if not src then
    src = SS.Cast[name]:Clone()
    for _, d in ipairs(src:GetDescendants()) do
      if d:IsA("Humanoid") or d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CastShadow = false end
    end
    local hrp = src:FindFirstChild("HumanoidRootPart"); local look = hrp.CFrame.LookVector
    src:PivotTo(CF(0, 0, 0) * ANG(0, math.pi - math.atan2(-look.X, -look.Z), 0) * (src:GetPivot() - src:GetPivot().Position))
    local cf, sz = src:GetBoundingBox(); src:SetAttribute("Foot", src:GetPivot().Y - (cf.Y - sz.Y / 2))
    FARSRC[name] = src
  end
  local m = src:Clone(); m.Name = "F" .. i
  local p = m:GetPivot()
  m:PivotTo(CF(x, y + src:GetAttribute("Foot"), z) * (p - p.Position))
  m.Parent = stage(); return m
end
local function ground(x, z) return G.groundY(x, z) end
local function army(rows, cols, z0, dz, spacing, nearWarriors)
  local i = 0
  for r = 0, rows - 1 do
    for c = 0, cols - 1 do
      i += 1
      local x = CX + (c - (cols - 1) / 2) * spacing + ((r % 2) * spacing / 2) + math.sin(i * 7.1) * 0.8
      local z = z0 - r * dz + math.cos(i * 3.3) * 0.6
      local y = ground(x, z)
      if r < nearWarriors then local m = skel(i, x, z, 180, y, true); m:SetAttribute("Ph", (i * 0.37) % 5)
      else farSkel(i, x, z, y) end
    end
  end
end
local function banner(name, x, z)
  local y = ground(x, z); local m = Instance.new("Model"); m.Name = name
  G.part("Pole", V3(0.4, 14, 0.4), CF(x, y + 7, z), C(60, 44, 32), M.Wood, nil, m)
  G.part("Flag", V3(4.5, 3.2, 0.1), CF(x + 2.3, y + 12.4, z), C(30, 28, 34), M.Fabric, nil, m)
  G.part("Skull", V3(1.4, 1.4, 1.4), CF(x + 2.3, y + 12.5, z + 0.1), C(232, 226, 206), M.SmoothPlastic, Enum.PartType.Ball, m)
  m.Parent = stage(); return m
end
-- ===== props built per shot =====
local function ghostWall()
  local f = Instance.new("Model"); f.Name = "Ghost"
  local n = 64
  for k = 0, n - 1 do
    local a = 2 * math.pi * (k + 0.5) / n; local dx, dz = math.sin(a), math.cos(a)
    local pos = V3(CX + dx * 47.5, -12, CZ + dz * 47.5)
    local p = G.part("G" .. k, V3(2 * math.pi * 47.5 / n + 0.15, 26, 3), CF(pos, pos + V3(dx, 0, dz)) * ANG(0, rad(90), 0), C(255, 214, 110), M.Neon, nil, f)
    p.Transparency = 0.55; p.CastShadow = false; p:SetAttribute("Rest", p.CFrame)
    if k % 2 == 0 then
      local mer = G.part("M" .. k, V3(2.2, 2.4, 3.2), CF(pos + V3(0, 14.2, 0), pos + V3(dx, 14.2, dz)), C(255, 228, 140), M.Neon, nil, f)
      mer.Transparency = 0.5; mer.CastShadow = false; mer:SetAttribute("Rest", mer.CFrame)
    end
  end
  f.Parent = stage(); return f
end
local function moat()
  local f = Instance.new("Model"); f.Name = "Moat"
  local n = 72
  for k = 0, n - 1 do
    local a = 2 * math.pi * (k + 0.5) / n; local dx, dz = math.sin(a), math.cos(a)
    local pos = V3(CX + dx * 53, GY + 0.45, CZ + dz * 53)
    local p = G.part("W" .. k, V3(2 * math.pi * 53 / n + 0.2, 0.6, 7), CF(pos, pos + V3(dx, 0, dz)) * ANG(0, rad(90), 0), C(40, 150, 230), M.Glass, nil, f)
    p.Transparency = 1; p:SetAttribute("Rest", p.CFrame)
    local bank = G.part("Bk" .. k, V3(2 * math.pi * 53 / n + 0.2, 0.3, 8.4), CF(pos + V3(0, -0.2, 0), pos + V3(dx, -0.2, dz)) * ANG(0, rad(90), 0), C(84, 66, 48), M.Ground, nil, f)
  end
  f.Parent = stage(); return f
end
local function catapult(name, a, r, cabbages)
  local x, z = polar(a, r); local m = Instance.new("Model"); m.Name = name
  local face = CF(V3(x, WY, z), V3(CX + math.sin(rad(a)) * 80, WY, CZ + math.cos(rad(a)) * 80))  -- looks outward
  local wood = C(120, 84, 50)
  G.part("Base", V3(3, 0.6, 4.4), face * CF(0, 0.3, 0), wood, M.WoodPlanks, nil, m)
  for _, sx in ipairs({-1.2, 1.2}) do G.part("Side", V3(0.4, 2.6, 0.4), face * CF(sx, 1.6, 0.4), wood, M.Wood, nil, m) end
  G.part("Axle", V3(2.8, 0.35, 0.35), face * CF(0, 2.6, 0.4) * ANG(0, 0, 0), C(70, 60, 50), M.Metal, Enum.PartType.Cylinder, m)
  for _, sx in ipairs({-1.55, 1.55}) do for _, sz in ipairs({-1.6, 1.6}) do G.part("Wheel", V3(0.3, 1.2, 1.2), face * CF(sx, 0.6, sz), C(80, 56, 36), M.Wood, Enum.PartType.Cylinder, m) end end
  local arm = Instance.new("Model"); arm.Name = "Arm"; arm.Parent = m
  local pivot = G.part("Pivot", V3(0.3, 0.3, 0.3), face * CF(0, 2.6, 0.4), wood, M.Wood, nil, arm); pivot.Transparency = 1
  G.part("Beam", V3(0.45, 0.45, 4.6), face * CF(0, 2.6, 2.0), wood, M.Wood, nil, arm)
  G.part("Bucket", V3(1.3, 0.5, 1.3), face * CF(0, 2.85, 4.2), C(90, 62, 38), M.Wood, nil, arm)
  local ammo = G.part("Ammo", V3(1.0, 1.0, 1.0), face * CF(0, 3.45, 4.2), cabbages and C(120, 190, 80) or C(120, 116, 110), cabbages and M.SmoothPlastic or M.Slate, Enum.PartType.Ball, m)
  arm.PrimaryPart = pivot; m:SetAttribute("Face", face); arm:SetAttribute("Rest", pivot.CFrame)
  if cabbages then for i = 1, 4 do G.part("Cab", V3(0.9, 0.9, 0.9), face * CF(1.9 + (i % 2) * 0.8, 0.45 + math.floor(i / 3) * 0.7, -0.6 + i * 0.5), C(110 + i * 8, 186, 76), M.SmoothPlastic, Enum.PartType.Ball, m) end end
  m.Parent = stage(); return m
end
local function fxCore() G.flash("Flash"); G.burst("Spark", C(255, 236, 170)); G.burst("Dust", nil, "dust"); G.burst("Dust2", C(110, 84, 60), "dust") end
-- ===== shots =====
local BELL_MAX = V3(20002.6, 0, 91.7)   -- where Max stands to pull the rope
S[1] = function() local h = max(BELL_MAX.X, BELL_MAX.Z, 180); pebble(); hands(); fog("Fog", CF(CX, 2.5, 98), V3(44, 1, 34)); fxCore() end
S[2] = function() hands(); for i, p in ipairs({{19996, 98}, {19999.6, 101.5}, {19992.4, 100.5}, {20003.5, 104}, {19989, 104}}) do skel(i, p[1], p[2], 180 + (i - 3) * 12, 0, i > 3) end; fog("Fog", CF(CX, 2.5, 98), V3(44, 1, 34)); fxCore() end
S[3] = function() pebble(); leaf() end
S[4] = function() max(BELL_MAX.X, BELL_MAX.Z, 180); leaf(); fxCore() end
S[5] = function() pebble(); leaf(); G.burst("Wind", C(220, 230, 200), "dust") end
S[6] = function() max(BELL_MAX.X, BELL_MAX.Z, 180); hands(); fog("Fog", CF(CX, 2.5, 98), V3(44, 1, 34)) end
-- the wide-shot armies (built once in ServerStorage.CastleKit): Horde on the far ridge, Vanguard crossing the plain
local function kitClone(name, dz, clearBox)
  local m = KIT[name]:Clone()
  if clearBox then
    for _, f in ipairs(m:GetChildren()) do
      if f:IsA("Model") then local p = f:GetPivot().Position; if math.abs(p.X - CX) < clearBox[1] and p.Z > clearBox[2] then f:Destroy() end end
    end
  end
  if dz and dz ~= 0 then m:PivotTo(m:GetPivot() + V3(0, 0, dz)) end
  m.Parent = stage(); return m
end

S[7] = function() crowd(24, CX + 2, CZ + 6, 13, 11, 4) end
S[8] = function() local x, z = polar(25, 39.4); max(x, z, 0, WY); for i = 1, 6 do villager(i, CX + 6 + i * 1.8, CZ + 18 + (i % 2) * 2, 180, 0) end end
S[9] = function() local x, z = polar(25, 39.4); max(x, z, 0, WY); pebble() end
S[10] = function() crowd(42, CX + 2, CZ + 8, 14, 12, 9) end
S[11] = function() for i = 1, 10 do villager(i, CX - 3 + (i % 5) * 1.5, CZ + 52 + math.floor(i / 5) * 2.5, 180, 0) end; fxCore() end
S[12] = function() local x, z = polar(-18, 39.4); max(x, z, 0, WY); for i = 1, 3 do local vx, vz = polar(-18 - i * 3.2, 39.4); villager(i, vx, vz, 0, WY) end end
S[13] = function() max(CX - 4.5, CZ + 22, 0); for i = 1, 5 do villager(i, CX - 15 + i * 2.4, CZ + 15.5 - (i % 2) * 1.6, 0, 0) end end
S[14] = function() local fx, fz = polar(-112, 33); local fl = G.part("Fill", V3(0.2, 0.2, 0.2), CF(fx, 9, fz), C(0, 0, 0)); fl.Transparency = 1; local pl = Instance.new("PointLight"); pl.Brightness = 2.2; pl.Range = 24; pl.Color = C(255, 196, 140); pl.Parent = fl
  villager(1, CX - 43, CZ - 19, 0, 0); for i = 2, 6 do villager(i, CX - 30 + i * 1.6, CZ - 10 + (i % 2) * 1.8, 0, 0) end; tag("Plus1", "+1", 1.8, 1.2); G.burst("Spark", C(255, 230, 120)) end
S[15] = function()
  for i = 1, 6 do local x, z = polar(62 + i * 5, 34.5 - (i % 2) * 1.6); villager(i, x, z, 0, 0) end
  for _, y in ipairs({4.6, 12.6}) do
    for a = 53, 113, 2.5 do
      local x, z = polar(a, 41.05); local p = V3(x, y, z)
      local w = 2 * math.pi * 41.05 * 2.5 / 360 + 0.12
      local b = G.part("Band", V3(w, 0.5, 0.24), CF(p, V3(CX, y, CZ)), C(70, 72, 78), M.DiamondPlate); b.Transparency = 1; b:SetAttribute("A", a); b:SetAttribute("W", w)
    end
  end
  local sh = G.part("Shine", V3(0.5, 15, 1.6), CF(0, -300, 0), C(255, 200, 90), M.Neon); sh.Transparency = 1; sh.CastShadow = false
  G.burst("Spark", C(255, 230, 150))
end
S[16] = function() G.burst("Spark", C(255, 230, 150)) end
S[17] = function() pebble(); max(CX + 15.2, CZ + 11.5, 0); for i = 1, 8 do G.part("Crumb" .. i, V3(0.12, 0.08, 0.12), CF(0, -300, 0), C(214, 158, 88), M.SmoothPlastic) end
  local bl = G.part("BiteLoaf", V3(1.3, 0.65, 0.75), CF(0, -300, 0), C(205, 140, 70), M.SmoothPlastic); local mh = Instance.new("SpecialMesh"); mh.MeshType = Enum.MeshType.Sphere; mh.Parent = bl end
S[18] = function() local x, z = polar(84, 37.6); max(x, z, 0, 0) end
S[19] = function() pebble(); G.burst("Dust", C(140, 110, 80), "dust") end
S[20] = function() army(5, 22, -238, 4.2, 4.6, 1); kitClone("Horde", 0, {54, -258}); banner("Banner1", CX - 22, -246); banner("Banner2", CX + 25, -250); banner("Banner3", CX + 2, -252) end
S[21] = function() ghostWall(); for i = 1, 5 do villager(i, CX + 8 + i * 1.9, CZ + 22 + (i % 2) * 1.5, 0, 0) end; G.burst("Spark", C(255, 220, 120)) end
S[22] = function() kitClone("Vanguard", 14); for i = 1, 9 do local row = math.floor((i - 1) / 3); skel(i, CX - 3.2 + ((i - 1) % 3) * 3.2 + row * 1.2, -118 - row * 3.4, 180, ground(CX, -118 - row * 3.4), true) end; fog("Fog", CF(CX, 2.5, -120), V3(30, 1, 20), C(150, 150, 170)) end
S[23] = function() local x, z = polar(12, 39.4); max(x, z, 0, WY); pebble() end
S[24] = function()
  -- four villagers watching the tower, far enough from the lens to read as heads along the bottom edge
  local ce, tw = V3(CX - 3.0, 0, CZ - 4.8), V3(CX - 23, 0, CZ - 22)
  local f = (tw - ce).Unit; local r = V3(-f.Z, 0, f.X)
  for i, o in ipairs({{-1.7, 0}, {-0.55, 0.8}, {0.6, 0.3}, {1.75, 1.0}}) do local p = ce + f * (11 + o[2]) + r * o[1]; villager(i, p.X, p.Z, 0, 0) end
end
S[25] = function() max(CX - 17, CZ - 6, 0) end
S[26] = function() G.burst("Dust", C(160, 150, 150), "dust"); G.burst("Dust2", C(120, 110, 110), "dust")
  for i, d in ipairs({{0, 2.6, 3.2, 2.4, C(190, 150, 255)}, {2.5, 4.5, 6.5, 1.4, C(255, 200, 150)}}) do
    local lp = G.part("DoorLight" .. i, V3(0.2, 0.2, 0.2), CF(19977.1 + d[1], d[2], -16.85 + d[3]), C(0, 0, 0)); lp.Transparency = 1
    local pl = Instance.new("PointLight"); pl.Brightness = d[4]; pl.Range = 14; pl.Color = d[5]; pl.Parent = lp
  end
end
S[27] = function() crowd(20, CX + 2, CZ + 8, 13, 11, 12); kitClone("Horde") end
S[28] = function() local x, z = polar(-38, 39.4); max(x, z, 0, WY) end
S[29] = function() moat(); crowd(12, CX + 2, CZ + 8, 12, 10, 14) end
S[30] = function() catapult("Catapult", 160, 39.4, false); for i = 1, 2 do local x, z = polar(160 + i * 4.5, 39.4); villager(i, x, z, 0, WY) end end
S[31] = function()
  catapult("Launcher", 140, 39.4, true); pebble(); G.burst("Spark", C(200, 255, 150))
  -- the bonk target peeks over the wall top just outside the stockade (head ~17.3 up)
  local x, z = polar(146, 43.6)
  local m = skel(1, x, z, 140, GY, false)
  local hh = m.Head.Position.Y - GY
  m:SetAttribute("P0", V3(x, 17.3 - hh, z)); m:SetAttribute("Yaw", rad(140))
  local hb = G.part("BonkHelm", V3(1.5, 0.7, 1.5), CF(0, -300, 0), C(150, 152, 162), M.Metal, Enum.PartType.Ball)
  local rim = G.part("BonkRim", V3(0.12, 1.9, 1.9), CF(0, -300, 0), C(112, 114, 124), M.Metal, Enum.PartType.Cylinder)
  local w = Instance.new("WeldConstraint"); rim.CFrame = hb.CFrame * CF(0, -0.2, 0) * ANG(0, 0, rad(90)); hb.Anchored = true; rim.Anchored = false; w.Part0 = hb; w.Part1 = rim; w.Parent = rim
end
S[32] = function() local x, z = polar(31.5, 39.0); max(x, z, 0, WY) end
return G
