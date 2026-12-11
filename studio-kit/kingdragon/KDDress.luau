-- ReplicatedStorage.KDDress (Claude, 12-10 night): set dressing for the King Sold My Dragon video. Textured props, lanterns, gulls, mist, hills.
-- Every builder takes a parent Folder (X.folder()) so X.clear() removes everything. Animated bits (gulls) use one Heartbeat connection, stopped by D.stop().
local D = {}
local RunSvc = game:GetService("RunService")
local C = Color3.fromRGB
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material

local function P(par, name, size, cf, col, mat, shape)
  local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = col; p.Material = mat or M.Wood
  p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = true
  if shape then p.Shape = shape end
  p.CFrame = cf; p.Parent = par; return p
end
local function glow(par, name, size, cf, col, bright, range)
  local p = P(par, name, size, cf, col, M.Neon, Enum.PartType.Ball); p.CastShadow = false
  local l = Instance.new("PointLight"); l.Color = col; l.Brightness = bright or 1.6; l.Range = range or 26; l.Shadows = false; l.Parent = p
  return p
end
D.conns = {}
function D.stop() for _, c in ipairs(D.conns) do pcall(function() c:Disconnect() end) end; D.conns = {} end

local WOODS = {C(120, 78, 46), C(104, 66, 38), C(138, 92, 56), C(92, 60, 36)}
local function barrel(par, cf, i)
  local m = Instance.new("Model"); m.Name = "Barrel"; m.Parent = par
  local w = WOODS[i % #WOODS + 1]
  local b = P(m, "Body", V3(3.6, 3.2, 3.2), cf * CF(0, 1.8, 0) * ANG(0, 0, rad(90)), w, M.WoodPlanks, Enum.PartType.Cylinder)
  for _, y in ipairs({0.55, 3.05}) do P(m, "Band", V3(0.3, 3.3, 3.3), cf * CF(0, y, 0) * ANG(0, 0, rad(90)), C(60, 58, 60), M.CorrodedMetal, Enum.PartType.Cylinder) end
  P(m, "Lid", V3(0.2, 3.0, 3.0), cf * CF(0, 3.4, 0) * ANG(0, 0, rad(90)), w:Lerp(C(0, 0, 0), 0.2), M.WoodPlanks, Enum.PartType.Cylinder)
end
local function crate(par, cf, i, s)
  s = s or 3
  local m = Instance.new("Model"); m.Name = "Crate"; m.Parent = par
  local w = WOODS[(i + 1) % #WOODS + 1]
  P(m, "Box", V3(s, s, s), cf * CF(0, s / 2, 0), w, M.WoodPlanks)
  for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do P(m, "Post", V3(0.3, s + 0.1, 0.3), cf * CF(sx * (s / 2), s / 2, sz * (s / 2)), w:Lerp(C(0, 0, 0), 0.35), M.Wood) end end
  P(m, "Slat", V3(s + 0.1, 0.35, s + 0.1), cf * CF(0, s * 0.5, 0), w:Lerp(C(0, 0, 0), 0.25), M.Wood)
end
local function rope(par, cf)
  local m = Instance.new("Model"); m.Name = "RopeCoil"; m.Parent = par
  for k = 0, 2 do P(m, "Coil", V3(0.45 + 0, 2.6 - k * 0.25, 2.6 - k * 0.25), cf * CF(0, 0.25 + k * 0.4, 0) * ANG(0, 0, rad(90)), C(196, 170, 118), M.Fabric, Enum.PartType.Cylinder) end
end
local function fishCrate(par, cf, i)
  local m = Instance.new("Model"); m.Name = "FishCrate"; m.Parent = par
  P(m, "Tray", V3(4, 1.2, 2.6), cf * CF(0, 0.6, 0), C(150, 108, 68), M.WoodPlanks)
  for k = 0, 5 do
    local c = (k % 2 == 0) and C(150, 170, 190) or C(196, 120, 96)
    P(m, "Fish", V3(1.7, 0.5, 0.7), cf * CF(-1.2 + (k % 3) * 1.2, 1.3 + (k // 3) * 0.35, -0.5 + (k // 3) * 1.0) * ANG(0, 0.5 * k, 0), c, M.Metal, Enum.PartType.Ball)
  end
end
local function post(par, cf, h)
  local m = Instance.new("Model"); m.Name = "DockPost"; m.Parent = par
  P(m, "Post", V3(h, 1.4, 1.4), cf * CF(0, h / 2, 0) * ANG(0, 0, rad(90)), C(88, 62, 42), M.Wood, Enum.PartType.Cylinder)
  P(m, "Cap", V3(0.5, 1.7, 1.7), cf * CF(0, h, 0) * ANG(0, 0, rad(90)), C(60, 48, 40), M.CorrodedMetal, Enum.PartType.Cylinder)
  P(m, "RopeWrap", V3(0.7, 1.55, 1.55), cf * CF(0, h * 0.7, 0) * ANG(0, 0, rad(90)), C(190, 164, 112), M.Fabric, Enum.PartType.Cylinder)
end
local function lamp(par, cf, h)
  local m = Instance.new("Model"); m.Name = "LampPost"; m.Parent = par
  P(m, "Pole", V3(h, 0.7, 0.7), cf * CF(0, h / 2, 0) * ANG(0, 0, rad(90)), C(46, 44, 48), M.Metal, Enum.PartType.Cylinder)
  P(m, "Arm", V3(2.2, 0.4, 0.4), cf * CF(1.0, h - 0.3, 0), C(46, 44, 48), M.Metal)
  P(m, "Cage", V3(1.5, 1.9, 1.5), cf * CF(2.0, h - 1.5, 0), C(40, 40, 44), M.Metal)
  glow(m, "Flame", V3(1.1, 1.3, 1.1), cf * CF(2.0, h - 1.5, 0), C(255, 196, 96), 1.8, 30)
end
local function flag(par, cf, h, col, t0)
  local m = Instance.new("Model"); m.Name = "Flag"; m.Parent = par
  P(m, "Pole", V3(h, 0.5, 0.5), cf * CF(0, h / 2, 0) * ANG(0, 0, rad(90)), C(74, 56, 40), M.Wood, Enum.PartType.Cylinder)
  P(m, "Finial", V3(0.9, 0.9, 0.9), cf * CF(0, h + 0.3, 0), C(220, 180, 70), M.Metal, Enum.PartType.Ball)
  local f = P(m, "Cloth", V3(0.15, 3.6, 7), cf * CF(0, h - 2.2, 3.7), col, M.Fabric)
  P(m, "Stripe", V3(0.2, 0.9, 7.1), cf * CF(0, h - 1.2, 3.7), C(255, 232, 176), M.Fabric)
  local base = f.CFrame
  D.conns[#D.conns + 1] = RunSvc.Heartbeat:Connect(function() if f.Parent then f.CFrame = base * ANG(0, sin(os.clock() * 2.2 + t0) * 0.12, sin(os.clock() * 3.1 + t0) * 0.04) end end)
end
local function net(par, cf)
  local m = Instance.new("Model"); m.Name = "NetPile"; m.Parent = par
  for k = 0, 3 do P(m, "Net", V3(5.5 - k * 0.8, 0.5, 4.6 - k * 0.6), cf * CF(0, 0.3 + k * 0.4, 0) * ANG(0, k * 0.6, 0), C(150, 140, 110):Lerp(C(110, 100, 80), k / 4), M.Fabric) end
  P(m, "Float", V3(0.9, 0.9, 0.9), cf * CF(1.4, 1.5, 0.5), C(220, 90, 60), M.Plastic, Enum.PartType.Ball)
  P(m, "Float", V3(0.9, 0.9, 0.9), cf * CF(-1.2, 1.3, -0.8), C(235, 205, 90), M.Plastic, Enum.PartType.Ball)
end

-- ===== HARBOR: edges of the quay, lamps, flags, gulls, mist, distant coast. O = harbor origin (X.O.hb) =====
function D.harbor(F, O)
  D.stop()
  local m = Instance.new("Model"); m.Name = "HarborDress"; m.Parent = F
  local function at(x, z, yaw) return CF(O.X + x, 6, O.Z + z) * ANG(0, rad(yaw or 0), 0) end
  -- back and left edge stacks
  local rng = Random.new(7)
  for i = 0, 7 do
    local x = -94 + i * 13.5; local z = -165
    if i % 3 == 0 then barrel(m, at(x, z, rng:NextInteger(0, 90)), i); barrel(m, at(x + 3.8, z + 0.6, 0), i + 1); barrel(m, at(x + 1.9, z, 0) * CF(0, 3.3, 0), i + 2)
    elseif i % 3 == 1 then crate(m, at(x, z, rng:NextInteger(-12, 12)), i); crate(m, at(x + 3.4, z + 0.4, 7), i + 1, 2.4); crate(m, at(x + 0.7, z, 5) * CF(0, 3, 0), i + 2, 2.2)
    else fishCrate(m, at(x, z, 10), i); rope(m, at(x + 5, z + 1)); fishCrate(m, at(x + 1.5, z + 3.2, -8), i + 1) end
  end
  for i = 0, 5 do
    local z = -158 + i * 11; local x = -96
    if i % 2 == 0 then crate(m, at(x, z, 4), i, 3.2); barrel(m, at(x + 4, z + 1, 0), i) else net(m, at(x + 2, z)); rope(m, at(x + 6, z - 2)) end
  end
  -- dock posts along the water edges (front z=-91.5, side x=9)
  for i = 0, 9 do post(m, at(-98 + i * 10.5, -91.5), 4.2) end
  for i = 0, 6 do post(m, at(8.5, -168 + i * 11.5), 4.2) end
  -- pier strip posts
  for i = 0, 5 do post(m, at(-71, -88 + i * 10), 4.2); post(m, at(-99, -88 + i * 10), 4.2) end
  -- lamps + flags
  for _, p in ipairs({{-90, -96}, {-60, -165}, {-20, -165}, {6, -150}, {-98, -130}, {6, -112}}) do lamp(m, at(p[1], p[2], 0), 11) end
  flag(m, at(-80, -160), 22, C(176, 48, 60), 0); flag(m, at(-30, -164), 24, C(44, 96, 176), 1.7); flag(m, at(7, -140), 20, C(232, 176, 52), 3.1)
  -- gulls
  local gulls = {}
  for g = 1, 9 do
    local gm = Instance.new("Model"); gm.Name = "Gull"; gm.Parent = m
    local body = P(gm, "Body", V3(0.9, 0.7, 2.0), CF(), C(248, 248, 250), M.SmoothPlastic, Enum.PartType.Ball); body.CastShadow = false
    local wl = P(gm, "WingL", V3(3.2, 0.12, 1.0), CF(), C(240, 242, 246), M.SmoothPlastic); local wr = P(gm, "WingR", V3(3.2, 0.12, 1.0), CF(), C(240, 242, 246), M.SmoothPlastic)
    wl.CastShadow = false; wr.CastShadow = false
    gulls[g] = {body = body, wl = wl, wr = wr, cx = O.X - 50 + rng:NextNumber(-90, 90), cz = O.Z - 120 + rng:NextNumber(-80, 80), r = rng:NextNumber(18, 60), y = rng:NextNumber(26, 70), sp = rng:NextNumber(0.25, 0.55) * (g % 2 == 0 and 1 or -1), ph = rng:NextNumber(0, 6.28), fl = rng:NextNumber(5, 8)}
  end
  D.conns[#D.conns + 1] = RunSvc.Heartbeat:Connect(function()
    local t = os.clock()
    for _, g in ipairs(gulls) do
      if g.body.Parent then
        local a = g.ph + t * g.sp
        local pos = V3(g.cx + cos(a) * g.r, g.y + sin(t * 0.7 + g.ph) * 2.5, g.cz + sin(a) * g.r)
        local dir = (g.sp > 0) and V3(-sin(a), 0, cos(a)) or V3(sin(a), 0, -cos(a))
        local cf = CFrame.lookAt(pos, pos + dir) * ANG(0, 0, -g.sp * 0.8)
        local fl = sin(t * g.fl + g.ph) * 0.55
        g.body.CFrame = cf
        g.wl.CFrame = cf * CF(-1.7, 0.05, 0) * ANG(0, 0, fl) * CF(-0.0, 0, 0)
        g.wr.CFrame = cf * CF(1.7, 0.05, 0) * ANG(0, 0, -fl)
      end
    end
  end)
  -- mist on the water (very low, soft)
  -- buoys and a few small boats on the water
  for i = 1, 7 do
    local bx, bz = O.X + rng:NextNumber(-150, 150), O.Z + rng:NextNumber(-60, 120)
    P(m, "Buoy", V3(2.2, 2.6, 2.2), CF(bx, 1.4, bz), (i % 2 == 0) and C(230, 70, 56) or C(240, 230, 210), M.Plastic, Enum.PartType.Ball)
    P(m, "BuoyTop", V3(0.5, 1.8, 0.5), CF(bx, 3.4, bz), C(60, 60, 64), M.Metal)
  end
  -- distant coast: layered hills and blue-grey mountains all round, so no horizon is empty
  for i = 1, 22 do
    local a = i / 22 * 2 * pi + 0.3; local rr = 560 + (i % 3) * 36
    local w = rng:NextNumber(170, 330); local h = rng:NextNumber(50, 100)
    local col = C(86 + (i % 4) * 10, 128 + (i % 3) * 8, 82 + (i % 5) * 6):Lerp(C(150, 176, 200), 0.38)
    P(m, "Hill", V3(w, h * 2, w * 0.7), CF(O.X + cos(a) * rr, -h * 0.35, O.Z - 100 + sin(a) * rr), col, M.Grass, Enum.PartType.Ball)
  end
  for i = 1, 14 do
    local a = i / 14 * 2 * pi + 0.1; local rr = 760
    local h = rng:NextNumber(150, 300); local w = rng:NextNumber(220, 400)
    local col = C(120, 134, 156):Lerp(C(190, 208, 232), 0.35)
    local pk = P(m, "Mountain", V3(w, h * 2, w), CF(O.X + cos(a) * rr, h * 0.25, O.Z - 100 + sin(a) * rr), col, M.Slate, Enum.PartType.Ball)
    P(m, "Snow", V3(w * 0.36, h * 0.5, w * 0.36), CF(O.X + cos(a) * rr, h * 1.2, O.Z - 100 + sin(a) * rr), C(240, 246, 252), M.Snow, Enum.PartType.Ball)
  end
  return m
end

-- ===== BASEMENT (castle cutaway): torches, straw, barrels, fish crates, hanging chains, puddles, dust =====
function D.cut(F, O)
  D.stop()
  local m = Instance.new("Model"); m.Name = "CutDress"; m.Parent = F
  local function at(x, z, yaw) return CF(O.X + x, 0, O.Z + z) * ANG(0, rad(yaw or 0), 0) end
  local rng = Random.new(11)
  -- torches on the side walls
  for _, z in ipairs({-30, -6, 18, 36}) do
    for _, sx in ipairs({-1, 1}) do
      local c = CF(O.X + sx * 58.5, 13, O.Z + z)
      P(m, "Bracket", V3(0.7, 3.4, 0.7), c * ANG(0, 0, rad(sx * 12)), C(70, 50, 36), M.Wood)
      P(m, "Cup", V3(1.4, 0.8, 1.4), c * CF(-sx * 0.4, 1.9, 0), C(40, 38, 40), M.Metal)
      glow(m, "Torch", V3(1.5, 2.1, 1.5), c * CF(-sx * 0.5, 2.9, 0), C(255, 150, 60), 1.4, 30)
    end
  end
  -- straw piles + barrels + crates in the back corners
  for i = 1, 9 do
    local sx = (i % 2 == 0) and 1 or -1
    local x = sx * (38 + (i * 7) % 18); local z = 14 + (i * 5) % 26
    for k = 1, 4 do P(m, "Straw", V3(rng:NextNumber(6, 10), rng:NextNumber(1.2, 2.2), rng:NextNumber(5, 8)), CF(O.X + x + rng:NextNumber(-3, 3), 0.8, O.Z + z + rng:NextNumber(-3, 3)) * ANG(0, rng:NextNumber(0, 3), rng:NextNumber(-0.12, 0.12)), C(214, 184, 102):Lerp(C(178, 140, 70), rng:NextNumber(0, 1)), M.Grass, Enum.PartType.Ball) end
  end
  for _, sx in ipairs({-1, 1}) do
    barrel(m, at(sx * 50, -20, 0), 1); barrel(m, at(sx * 53.8, -18, 0), 2); barrel(m, at(sx * 51.5, -19, 0) * CF(0, 3.3, 0), 3)
    crate(m, at(sx * 46, -38, 9), 4, 3.2); crate(m, at(sx * 50, -37, -5), 5, 2.6)
  end
  fishCrate(m, at(-14, -40, 20), 1); fishCrate(m, at(-18, -33, -10), 2); fishCrate(m, at(-11, -36, 5), 3)
  -- hanging chains from the ceiling
  for _, p in ipairs({{-44, -12}, {-34, 20}, {36, 8}, {46, -24}, {26, 34}, {-24, 34}}) do
    for k = 0, 8 do P(m, "Link", V3(0.5, 1.5, 1.0), CF(O.X + p[1], 36 - k * 1.25, O.Z + p[2]) * ANG(0, (k % 2) * pi / 2, 0), C(70, 66, 66), M.CorrodedMetal, Enum.PartType.Ball) end
    P(m, "Hook", V3(1.8, 0.6, 1.8), CF(O.X + p[1], 36.7, O.Z + p[2]), C(50, 48, 50), M.Metal)
  end
  -- puddles
  for _, p in ipairs({{-26, -28, 9, 5}, {18, -30, 7, 4}, {-6, 30, 12, 6}, {30, 22, 8, 5}}) do
    local pd = P(m, "Puddle", V3(p[3], 0.08, p[4]), CF(O.X + p[1], 0.12, O.Z + p[2]), C(120, 140, 160), M.Glass, Enum.PartType.Block); pd.Transparency = 0.35; pd.Reflectance = 0.35; pd.CastShadow = false
  end
  -- dust motes drifting in the glow
  local dp = P(m, "Dust", V3(110, 30, 80), CF(O.X, 18, O.Z), C(255, 220, 170), M.SmoothPlastic); dp.Transparency = 1; dp.CastShadow = false
  local pe = Instance.new("ParticleEmitter"); pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"; pe.Rate = 38; pe.Lifetime = NumberRange.new(5, 9)
  pe.Speed = NumberRange.new(0.4, 1.4); pe.SpreadAngle = Vector2.new(180, 180); pe.Size = NumberSequence.new(0.22, 0.12); pe.LightEmission = 1; pe.Color = ColorSequence.new(C(255, 214, 150))
  pe.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.35), NumberSequenceKeypoint.new(0.8, 0.5), NumberSequenceKeypoint.new(1, 1)})
  pe.Shape = Enum.ParticleEmitterShape.Box; pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume; pe.EmissionDirection = Enum.NormalId.Top; pe.Parent = dp
  return m
end

-- ===== CLOUD SEA: three billow layers, bright tops and blue-grey bellies; sunlit rim cones; distant peaks =====
function D.sky(F, center, topY, n, warm)
  local m = Instance.new("Model"); m.Name = "CloudSea"; m.Parent = F
  local rng = Random.new(5)
  P(m, "CloudFloor", V3(3400, 40, 3400), CF(center.X, topY - 70, center.Z), warm and C(255, 242, 232) or C(236, 244, 255), M.SmoothPlastic).CastShadow = false
  local function billow(x, z, y, r, tint)
    local col = C(255, 255, 255):Lerp(warm and C(255, 214, 176) or tint, rng:NextNumber(0, warm and 0.2 or 0.5))
    local b = P(m, "Cloud", V3(r * 2.2, r * 0.8, r * 1.9), CF(x, y, z), col, M.SmoothPlastic, Enum.PartType.Ball); b.CastShadow = false
    -- belly: darker, bluer
    local u = P(m, "Belly", V3(r * 2.1, r * 0.5, r * 1.8), CF(x, y - r * 0.28, z), warm and C(246, 218, 210) or C(196, 212, 236), M.SmoothPlastic, Enum.PartType.Ball); u.CastShadow = false
  end
  for i = 1, (n or 240) do
    local r = rng:NextNumber(34, 110)
    billow(center.X + rng:NextNumber(-1300, 1300), center.Z + rng:NextNumber(-1300, 1300), topY - r * 0.35 + rng:NextNumber(-14, 6), r, C(228, 236, 252))
  end
  for i = 1, 90 do -- smaller puffs standing proud of the base layer
    local r = rng:NextNumber(14, 36)
    billow(center.X + rng:NextNumber(-380, 380), center.Z + rng:NextNumber(-380, 380), topY + rng:NextNumber(-4, 14), r, C(244, 246, 255))
  end
  if warm then
    for i = 1, 190 do -- a denser, fluffier sea round the flight path
      local r = rng:NextNumber(18, 58)
      billow(center.X + rng:NextNumber(-760, 760), center.Z + rng:NextNumber(-760, 760), topY + rng:NextNumber(-8, 22), r, C(250, 240, 236))
    end
  end
  for i = 1, 8 do -- distant peaks poking through
    local a = i / 8 * 2 * pi; local rr = 1100
    local h = rng:NextNumber(220, 380)
    P(m, "Peak", V3(260, h * 2, 260), CF(center.X + cos(a) * rr, topY + h * 0.15, center.Z + sin(a) * rr), C(150, 164, 190), M.Slate, Enum.PartType.Ball)
    P(m, "PeakSnow", V3(120, h * 0.6, 120), CF(center.X + cos(a) * rr, topY + h * 0.95, center.Z + sin(a) * rr), C(246, 250, 255), M.Snow, Enum.PartType.Ball)
  end
  return m
end


-- ===== little sailboats, wakes and floating crates on the open water (top-down shots): c = water point to scatter around =====
function D.sailboats(F, c, n, rmin, rmax, skip)
  local m = Instance.new("Model"); m.Name = "Sailboats"; m.Parent = F
  local rng = Random.new(31)
  local SAILS = {C(250, 248, 240), C(232, 80, 70), C(250, 214, 90), C(120, 176, 236)}
  local made = 0
  for i = 1, n * 4 do
    if made >= n then break end
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(rmin, rmax)
    local p = V3(c.X + cos(a) * r, 0.9, c.Z + sin(a) * r)
    if not (skip and skip(p)) then
      made = made + 1
      local yaw = rng:NextNumber(0, 2 * pi); local base = CF(p) * ANG(0, yaw, 0)
      P(m, "Hull", V3(5.2, 1.9, 13), base * CF(0, 0.2, 0), C(150, 100, 60), M.WoodPlanks, Enum.PartType.Block)
      P(m, "HullBow", V3(5.2, 1.9, 5), base * CF(0, 0.2, -8.2) * ANG(0, rad(0), 0), C(150, 100, 60), M.WoodPlanks, Enum.PartType.Ball)
      P(m, "HullStripe", V3(5.3, 0.5, 13.2), base * CF(0, 0.9, 0), C(232, 224, 200), M.SmoothPlastic)
      P(m, "Mast", V3(0.4, 14, 0.4), base * CF(0, 8, -1), C(110, 76, 46), M.Wood)
      P(m, "Sail", V3(0.25, 11, 7), base * CF(0, 8.5, 2.6), SAILS[made % #SAILS + 1], M.Fabric)
      P(m, "Jib", V3(0.2, 8, 4.4), base * CF(0, 6.5, -4.6) * ANG(rad(-6), 0, 0), SAILS[(made + 1) % #SAILS + 1], M.Fabric)
      local wk = P(m, "Wake", V3(8, 0.1, 18), base * CF(0, -0.35, 8), C(232, 246, 255), M.SmoothPlastic); wk.Transparency = 0.55; wk.CastShadow = false
    end
  end
  for i = 1, 14 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(rmin * 0.8, rmax * 1.1)
    local p = V3(c.X + cos(a) * r, 0.5, c.Z + sin(a) * r)
    if not (skip and skip(p)) then P(m, "FloatCrate", V3(2.6, 1.6, 2.6), CF(p) * ANG(0, rng:NextNumber(0, 3), 0), C(170, 120, 70), M.WoodPlanks) end
  end
  return m
end

return D
