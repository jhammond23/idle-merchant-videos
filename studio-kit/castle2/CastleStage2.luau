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
return G
