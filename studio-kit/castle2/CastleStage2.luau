-- ServerStorage.CastleStage2 (Claude, 12-09): staging for "THE LAST CASTLE DAY 2". Built on the Day 1 world + Stager.
-- Shot keys: 101-105 = opening look A (gold dusk), 111-115 = opening look B (night). 120+ = the rest.
local SS = game.ServerStorage
local G = require(SS.CastleStage)               -- Stager G, plus G.flash / G.burst
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end -- drop Day 1's stagings (Day 1 libs: Castle_ShotLib_*)
local S = G.SHOTS
local C, M = Color3.fromRGB, Enum.Material
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad = math.rad
local function stage() return workspace.Stage end
local GY, CX, CZ, WY = 2.0, 20000, 0, 9.0
local WORLD = workspace.Bank.Worlds.LastCastle
-- ===== the wall the shares built: 836 stones = 11 courses x 76, top at y 15 (the giant's knee) =====
local WALL = {R = 42.3, GAP = 17.5, COURSES = 11, PER = 76, TOP = 15.0, THICK = 3.0}
function G.d2setup()   -- park Day 1's wooden stockade (kept, not deleted); restore with G.d2restore()
  local st = WORLD.Set:FindFirstChild("Stockade")
  if st then
    local pk = SS:FindFirstChild("D2_Parked") or Instance.new("Folder"); pk.Name = "D2_Parked"; pk.Parent = SS
    st.Parent = pk
  end
end
function G.d2restore()
  local pk = SS:FindFirstChild("D2_Parked"); local st = pk and pk:FindFirstChild("Stockade")
  if st then st.Parent = WORLD.Set end
end
function G.stoneSlot(c, k)   -- cf, size of stone (course c 0..10, index k 0..75)
  local da = (360 - 2 * WALL.GAP) / WALL.PER
  local a = rad(WALL.GAP + (k + 0.5 + (c % 2) * 0.5) * da)
  local h = (WALL.TOP - GY) / WALL.COURSES
  local p = V3(CX + math.sin(a) * WALL.R, GY + h * (c + 0.5), CZ + math.cos(a) * WALL.R)
  return CF(p, p + V3(math.sin(a), 0, math.cos(a))), V3(rad(da) * WALL.R * 0.985, h - 0.04, WALL.THICK)
end
function G.wall(n)   -- builds stones 1..n (default 836) into Stage.StoneWall; stone i has attribute Idx
  G.d2setup()
  local m = Instance.new("Model"); m.Name = "StoneWall"
  local rng = Random.new(836); local idx = 0
  for c = 0, WALL.COURSES - 1 do
    for k = 0, WALL.PER - 1 do
      idx += 1
      if idx <= (n or 836) then
        local cf, sz = G.stoneSlot(c, k)
        local g = rng:NextInteger(122, 156)
        local p = G.part("S" .. idx, sz, cf, C(g, g + 2, g + 8), M.Slate, nil, m)
        p:SetAttribute("Idx", idx); p:SetAttribute("C", c); p:SetAttribute("K", k); p:SetAttribute("Rest", p.CFrame)
      end
    end
  end
  m.Parent = stage(); return m
end
function G.torches(parent, step)   -- warm torches along the wall top
  local da = (360 - 2 * WALL.GAP) / WALL.PER
  for k = 3, WALL.PER - 1, step or 8 do
    local cf = G.stoneSlot(WALL.COURSES - 1, k)
    local p = G.part("Torch" .. k, V3(0.5, 0.9, 0.5), cf * CF(0, 1.1, 0.8), C(255, 150, 60), M.Neon, nil, parent)
    p.CanCollide = false; p.CastShadow = false
    local l = Instance.new("PointLight"); l.Color = C(255, 170, 90); l.Brightness = 2.4; l.Range = 22; l.Parent = p
  end
end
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
local function tag(name, text, w, h, col)   -- a gold "+1" (SurfaceGui, both faces)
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
local function fxCore() G.flash("Flash"); G.burst("Spark", C(255, 236, 170)); G.burst("Dust", nil, "dust") end
function G.giantAt(z, x, yaw)   -- feet on the ground at (x, z). nil z = back home (-75, faces +z). yaw defaults to facing the castle centre
  local g = workspace:FindFirstChild("BoneGiant"); if not g then return end
  z = z or -75; x = x or CX
  g:PivotTo(CF(x, GY, z) * ANG(0, yaw or (z > 0 and 0 or math.pi), 0))
  pcall(function() workspace.Terrain.Decoration = false end)   -- no heavy foreground grass blades in the Day 2 opening
end
-- ===== opening (both looks share the staging; the lib differs in light and camera) =====
local function open1(night)
  local gx, gz = CX + (night and -8 or 8), -5; G.giantAt(gz, gx, math.atan2(-(CX + (night and -42 or 42) - gx), -(52 - gz))); G.wall();
  if night then   -- warm torch light on the face from front/below, blue moon rim from behind
    local f = (V3(CX - 42, 0, 52) - V3(gx, 0, gz)).Unit
    local wl = G.part("FaceWarm", V3(0.5, 0.5, 0.5), CF(V3(gx, 40, gz) + f * 11), C(0, 0, 0)); wl.Transparency = 1; wl.CanCollide = false
    local l1 = Instance.new("PointLight"); l1.Color = C(255, 150, 70); l1.Brightness = 2.6; l1.Range = 40; l1.Parent = wl
    local bl = G.part("RimBlue", V3(0.5, 0.5, 0.5), CF(V3(gx, 62, gz) - f * 14), C(0, 0, 0)); bl.Transparency = 1; bl.CanCollide = false
    local l2 = Instance.new("PointLight"); l2.Color = C(90, 140, 255); l2.Brightness = 5; l2.Range = 40; l2.Parent = bl
  end if night then G.torches(stage().StoneWall, 8) end
  fxCore()
end
local function open2(night)
  G.giantAt(nil); G.wall(); if night then G.torches(stage().StoneWall, 8) end
  villager(1, CX + 3, CZ + 70, 180, 0); tag("Plus1", "+1", 4.4, 2.8); fxCore()
end
local function open3(night)
  G.giantAt(nil); G.wall(); if night then G.torches(stage().StoneWall, 8) end
  crowd(46, CX + 1, CZ + 18, 15, 13, 7); fxCore()
end
local function open4(night)
  G.giantAt(nil); G.wall(); if night then G.torches(stage().StoneWall, 8) end
  local fl = G.part("FlyStone", V3(3.1, 1.15, 3.0), CF(0, -300, 0), C(150, 152, 158), M.Slate); tag("Plus1", "+1 STONE", 6.5, 2.2); fxCore()
end
local function open5(night)
  G.giantAt(nil); G.wall(); if night then G.torches(stage().StoneWall, 8) end
  fxCore()
end
for i, f in ipairs({open1, open2, open3, open4, open5}) do
  S[100 + i] = function() f(false) end   -- look A (gold dusk)
  S[110 + i] = function() f(true) end    -- look B (night)
end

-- ===== Day 2 shots 6-32: keys 200 + plan shot number =====
local function polar(a, r) return CX + math.sin(rad(a)) * r, CZ + math.cos(rad(a)) * r end
local BONE = C(150, 145, 128)
local function dark(name, size, cf, col, mat) local p = G.part(name, size, cf, col, mat or M.SmoothPlastic); p.CanCollide = false; p.CastShadow = false; return p end
function G.giantBury()   -- the giant waits under the graveyard, facing the castle
  local g = workspace:FindFirstChild("BoneGiant"); if not g then return end
  g:PivotTo(CF(CX - 12, GY - 90, 100)); pcall(function() workspace.Terrain.Decoration = false end)
end
local function base(o)   -- night scene: wall, torches, warm fill
  o = o or {}
  G.giantBury(); G.wall(); G.torches(stage().StoneWall, 8)
  if o.fire ~= false then
    local f = dark("Fire", V3(0.5, 0.5, 0.5), CF(CX + 2, 5, CZ + 14), C(0, 0, 0)); f.Transparency = 1
    local l = Instance.new("PointLight"); l.Color = C(255, 160, 80); l.Brightness = 0.8; l.Range = 45; l.Parent = f
  end
  fxCore()
end
local function giantLights()   -- cold moonlight key from the camera side, only a little warm fire rim; giant at (CX-12, 100) facing the castle (-Z)
  local GXX = CX - 12
  local function lt(n, pos, col, br, rng) local p = dark(n, V3(0.5, 0.5, 0.5), CF(pos), C(0, 0, 0)); p.Transparency = 1; local l = Instance.new("PointLight"); l.Color = col; l.Brightness = br; l.Range = rng; l.Parent = p end
  lt("MoonKey", V3(GXX, 62, 70), C(170, 200, 255), 6, 90)
  lt("MoonLow", V3(GXX, 30, 66), C(150, 185, 255), 4, 70)
  lt("FireRim", V3(GXX + 18, 8, 80), C(255, 150, 70), 1.2, 40)
end
local function loafPart(name, cf)
  local p = dark(name, V3(1.9, 1.0, 1.0), cf or CF(0, -300, 0), C(150, 98, 50), M.SmoothPlastic)
  local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p; return p
end
local function bowFor(name)   -- a small wooden bow (3 segments), positioned each frame by the lib
  local m = Instance.new("Model"); m.Name = name
  local a = dark("A", V3(0.18, 1.5, 0.18), CF(0, -300, 0), C(120, 76, 40), M.Wood); local b = dark("B", V3(0.18, 1.5, 0.18), CF(0, -300, 0), C(120, 76, 40), M.Wood)
  local s = dark("S", V3(0.05, 2.6, 0.05), CF(0, -300, 0), C(235, 230, 210)); a.Parent = m; b.Parent = m; s.Parent = m; m.PrimaryPart = a; m.Parent = stage(); return m
end
-- crude skeleton (9 parts) facing -Z, feet at y=0; for the mob
local function crude(parent, x, z, i, scale)
  local m = Instance.new("Model"); m.Name = "Mb" .. i; scale = scale or 1
  local function pt(n, sz, off, col, shape, mat)
    local p = Instance.new("Part"); p.Name = n; p.Size = sz * scale; p.Color = col; p.Material = mat or M.SmoothPlastic; p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
    if shape then p.Shape = shape end; p.CFrame = CF(off * scale); p.Parent = m; return p
  end
  local torso = pt("T", V3(1.1, 1.5, 0.6), V3(0, 2.6, 0), BONE)
  pt("H", V3(1.15, 1.15, 1.15), V3(0, 3.95, 0), BONE, Enum.PartType.Ball)
  pt("LL", V3(0.38, 1.9, 0.38), V3(-0.35, 0.95, 0), BONE); pt("RL", V3(0.38, 1.9, 0.38), V3(0.35, 0.95, 0), BONE)
  pt("LA", V3(0.34, 1.6, 0.34), V3(-0.85, 2.6, -0.25), BONE); pt("RA", V3(0.34, 1.6, 0.34), V3(0.85, 2.6, -0.25), BONE)
  pt("SL", V3(0.36, 0.4, 0.2), V3(-0.27, 4.0, -0.5), C(15, 15, 20), Enum.PartType.Ball); pt("SR", V3(0.36, 0.4, 0.2), V3(0.27, 4.0, -0.5), C(15, 15, 20), Enum.PartType.Ball)
  pt("EL", V3(0.15, 0.15, 0.1), V3(-0.27, 4.0, -0.58), C(110, 255, 235), Enum.PartType.Ball, M.Neon); pt("ER", V3(0.15, 0.15, 0.1), V3(0.27, 4.0, -0.58), C(110, 255, 235), Enum.PartType.Ball, M.Neon)
  pt("MO", V3(0.55, 0.1, 0.1), V3(0, 3.55, -0.56), C(15, 15, 20))
  m.PrimaryPart = torso
  m:SetAttribute("X", x); m:SetAttribute("Z", z); m:SetAttribute("Ph", (i * 0.37) % 6.28)
  m:PivotTo(CF(x, GY + 2.6 * scale, z)); m.Parent = parent; return m
end
local function mob(n, zmin, zmax, seed)
  local rng = Random.new(seed or 3); local f = Instance.new("Model"); f.Name = "Mob"
  for i = 1, n do
    local z = rng:NextNumber(zmin, zmax); local x = CX + rng:NextNumber(-42, 42)
    local mm = crude(f, x, z, i, rng:NextNumber(0.95, 1.2)); mm:SetAttribute("Z0", z)
  end
  f.Parent = stage(); return f
end
local function plate(name, text, w, h, col, bg)
  local p = dark(name, V3(w, h, 0.25), CF(0, -300, 0), bg or C(30, 24, 18), M.SmoothPlastic)
  for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
    local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.CanvasSize = Vector2.new(100 * w / h, 100); sg.LightInfluence = 0
    local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.Text = text; tl.TextScaled = true; tl.Font = Enum.Font.FredokaOne; tl.TextColor3 = col or C(255, 225, 120)
    local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = C(20, 10, 0); st.Parent = tl; tl.Parent = sg; sg.Parent = p
  end
  return p
end
local function crateAt(x, z)
  local w = C(190, 138, 82)
  dark("CrateFloor", V3(3.6, 0.3, 3.0), CF(x, GY + 0.2, z), w, M.Wood)
  dark("CrateF", V3(3.6, 1.5, 0.3), CF(x, GY + 0.9, z - 1.5), w, M.Wood); dark("CrateB", V3(3.6, 1.5, 0.3), CF(x, GY + 0.9, z + 1.5), w, M.Wood)
  dark("CrateL", V3(0.3, 1.5, 3.0), CF(x - 1.8, GY + 0.9, z), w, M.Wood); dark("CrateR", V3(0.3, 1.5, 3.0), CF(x + 1.8, GY + 0.9, z), w, M.Wood)
  for i = 1, 3 do loafPart("In" .. i, CF(x - 0.9 + i * 0.7, GY + 0.75, z + (i % 2) * 0.5 - 0.3) * ANG(0, i * 1.7, 0)) end
end
local function warmAt(pos, br, rng) local f = dark("Warm", V3(0.5, 0.5, 0.5), CF(pos), C(0, 0, 0)); f.Transparency = 1; local l = Instance.new("PointLight"); l.Color = C(255, 195, 120); l.Brightness = br; l.Range = rng; l.Parent = f end
S[206] = function() base(); warmAt(V3(CX + 14, 9, 27), 1.1, 32); warmAt(V3(CX + 14, 6, 19), 0.7, 20); crateAt(CX + 14, 22); villager(1, CX + 17.8, 22.2, 0); loafPart("FlyLoaf"); tag("Plus1", "+1 BREAD", 6.0, 2.0) end
S[207] = function() base() end
S[208] = function() base() end
local function pile(n)
  local f = Instance.new("Model"); f.Name = "Pile"; local rng = Random.new(353)
  for i = 1, n do
    local r = 9.5 * math.sqrt(rng:NextNumber()); local a = rng:NextNumber(0, 6.283)
    local h = 4.6 * (1 - (r / 9.5) ^ 2) ^ 0.8 + rng:NextNumber(0, 0.6)
    local p = loafPart("L" .. i, CF(CX + 14 + math.cos(a) * r, GY + 0.5 + h, 22 + math.sin(a) * r) * ANG(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6.283), rng:NextNumber(-0.4, 0.4)))
    p.Color = C(rng:NextInteger(112, 140), rng:NextInteger(74, 92), rng:NextInteger(38, 54)); p.Parent = f
  end
  f.Parent = stage(); return f
end
S[209] = function() base(); pile(353) end
S[210] = function() base(); pile(353); for i = 1, 6 do villager(i, CX - 8 + i * 1.2, 32 - i * 1.4, 0); loafPart("CL" .. i) end end
S[211] = function()
  base(); G.creature("Pebble", CF(CX, -60, CZ), "Pebble"); loafPart("Munch"); for i = 1, 4 do local p = loafPart("Crust" .. i); p.Size = V3(0.7, 0.35, 0.45) end
end
S[212] = function() base(); for i = 1, 36 do villager(i, CX + math.random(-8, 8), 60 + i * 2.2, 180); end end
S[213] = function() base(); crowd(64, CX + 2, CZ + 14, 20, 18, 11) end
S[214] = function() base(); mob(500, 50, 105, 5) end
S[215] = function() base(); villager(1, CX - 6, 18, 0); castAt("Skeleton", "Sk1", CX - 18, 52, 0) end
S[216] = function()
  base(); for i = 1, 6 do local x, z = polar(24 + i * 4.4, 42.3); local v = villager(i, x, z, 0, 15); bowFor("Bow" .. i); local a = dark("Arrow" .. i, V3(0.08, 0.08, 2.4), CF(0, -300, 0), C(235, 220, 170)); end
end
S[217] = function() base(); G.creature("Pebble", CF(CX, -60, CZ), "Pebble"); local c = dark("Cannon", V3(4.2, 1.3, 1.3), CF(0, -300, 0), C(40, 42, 48), M.Metal); c.Shape = Enum.PartType.Cylinder end
S[218] = function()
  base(); G.creature("Pebble", CF(CX, -60, CZ), "Pebble"); local c = dark("Cannon", V3(4.2, 1.3, 1.3), CF(0, -300, 0), C(40, 42, 48), M.Metal); c.Shape = Enum.PartType.Cylinder
  castAt("King", "King", select(1, polar(-32, 42.3)), select(2, polar(-32, 42.3)), 0, 15); plate("KingPlate", "KING HURLEY", 9, 2.0); plate("ShellPlate", "KING HURLEY", 4.6, 1.2)
  mob(260, 62, 110, 4)
end
S[219] = function()
  base(); G.creature("Pebble", CF(CX, -60, CZ), "Pebble"); local c = dark("Cannon", V3(4.2, 1.3, 1.3), CF(0, -300, 0), C(40, 42, 48), M.Metal); c.Shape = Enum.PartType.Cylinder
  local b = dark("Ball", V3(0.9, 0.9, 0.9), CF(0, -300, 0), C(30, 30, 34), M.Metal); b.Shape = Enum.PartType.Ball; mob(260, 62, 130, 4); tag("Miss", "MISS!", 5, 1.8, C(255, 120, 90))
end
S[220] = function() base(); local b = dark("Ball", V3(0.9, 0.9, 0.9), CF(0, -300, 0), C(30, 30, 34), M.Metal); b.Shape = Enum.PartType.Ball; mob(200, 62, 110, 4) end
local function cracks()
  local f = Instance.new("Model"); f.Name = "Cracks"; local rng = Random.new(21)
  for i = 1, 14 do
    local a = rng:NextNumber(0, 6.283); local len = rng:NextNumber(7, 17)
    local p = dark("Cr" .. i, V3(0.5, 0.15, len), CF(0, -300, 0), C(255, 90, 25), M.Neon); p:SetAttribute("A", a); p:SetAttribute("Len", len); p.Parent = f
  end
  for i = 1, 24 do local r = dark("Rock" .. i, V3(rng:NextNumber(0.8, 2.4), rng:NextNumber(0.8, 2.0), rng:NextNumber(0.8, 2.4)), CF(0, -300, 0), C(90, 86, 82), M.Slate); r:SetAttribute("X", rng:NextNumber(-14, 14)); r:SetAttribute("Z", rng:NextNumber(-12, 12)); r:SetAttribute("T0", rng:NextNumber(0, 1)); r.Parent = f end
  f.Parent = stage()
end
S[221] = function() base(); cracks(); giantLights() end
S[222] = function() base(); cracks(); giantLights() end
S[223] = function() base(); cracks(); giantLights() end
S[224] = function() base(); giantLights(); castAt("CaptainMax", "Max", select(1, polar(-22, 42.3)), select(2, polar(-22, 42.3)), 0, 15) end
S[225] = function() base(); giantLights(); castAt("CaptainMax", "Max", select(1, polar(-22, 42.3)), select(2, polar(-22, 42.3)), 0, 15) end
local function ghost()
  local f = Instance.new("Model"); f.Name = "Ghost"
  for k = 0, 71 do
    local a0, a1 = rad(18 + k * 4.5), rad(18 + (k + 1) * 4.5)
    local p0 = V3(CX + math.sin(a0) * 42.3, 31.7, CZ + math.cos(a0) * 42.3); local p1 = V3(CX + math.sin(a1) * 42.3, 31.7, CZ + math.cos(a1) * 42.3)
    local b = dark("R" .. k, V3(0.3, 0.3, (p1 - p0).Magnitude + 0.1), CF((p0 + p1) / 2, p1), C(110, 255, 235), M.Neon); b.Transparency = 0.2; b.Parent = f
    if k % 3 == 0 then local v = dark("P" .. k, V3(0.25, 16.7, 0.25), CF(p0 - V3(0, 8.35, 0)), C(110, 255, 235), M.Neon); v.Transparency = 0.45; v.Parent = f end
  end
  f.Parent = stage()
end
S[226] = function() base(); giantLights(); castAt("CaptainMax", "Max", select(1, polar(-22, 42.3)), select(2, polar(-22, 42.3)), 0, 15); ghost() end
S[227] = function() base(); pile(353); castAt("CaptainMax", "Max", CX + 6, 21, 0); loafPart("MaxLoaf")
  local bk = WORLD.Dressing.Bakery:GetPivot()
  for i, o in ipairs({-3.5, 0, 3.5}) do local p = dark("Win" .. i, V3(2.0, 2.2, 0.2), CF(bk.Position + bk.RightVector * o + bk.LookVector * 5.2 + V3(0, 1.2, 0), bk.Position + bk.LookVector * 9 + V3(0, 1.2, 0)), C(255, 200, 100), M.Neon) end end
S[228] = function() base(); villager(1, CX + 1, 56, 180); local f = dark("Lantern", V3(0.6, 0.8, 0.6), CF(0, -300, 0), C(255, 180, 90), M.Neon); local l = Instance.new("PointLight"); l.Color = C(255, 170, 90); l.Range = 14; l.Brightness = 3; l.Parent = f end
S[229] = function() base(); giantLights();  for i = 1, 22 do villager(i, CX + math.random(-8, 8), 56 + i * 1.8, 180) end end
S[230] = function() base(); castAt("CaptainMax", "Max", CX + 19, 32.5, 0, WY) end
local function doorGlow()
  local g = dark("DoorGlow", V3(3.4, 6.4, 0.2), CF(CX - 22.9, 3.5, -16.55), C(255, 200, 120), M.Neon); g.Transparency = 0.25
  for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.LightInfluence = 0; local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BorderSizePixel = 0; fr.BackgroundColor3 = C(255, 255, 255); local gr = Instance.new("UIGradient"); gr.Rotation = 90; gr.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C(255, 225, 160)), ColorSequenceKeypoint.new(0.6, C(255, 150, 60)), ColorSequenceKeypoint.new(1, C(120, 50, 15))}); gr.Parent = fr; fr.Parent = sg; sg.Parent = g end
  local f = dark("DoorLight", V3(0.5, 0.5, 0.5), CF(CX - 22.9, 4.5, -13.5), C(0, 0, 0)); f.Transparency = 1
  local l = Instance.new("PointLight"); l.Color = C(255, 175, 100); l.Brightness = 4; l.Range = 30; l.Parent = f
end
S[231] = function() base(); doorGlow() end
S[232] = function() base(); doorGlow() end
return G
