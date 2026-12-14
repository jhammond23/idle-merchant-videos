-- ReplicatedStorage.CLCommon (Claude, 12-14): shared helpers for "I DREW LEGS ON THE CASTLE". Keys 1101-1160 = shots.
-- World: everything persistent lives in workspace.CL (built by CLWorld in Edit). Town origin O = (34000, 2, 0): the ground surface is y 2.
-- -Z = north (the castle plateau with its moat), +Z = south (main street, the fields, the hill road over the southern ridge).
local K = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad = math.rad

-- shot start times (castle-legs-voice-final.mp3, 100.91 s + 1.0 s hold). Shot n covers LS[n-1100] .. LS[n-1099].
K.LS = {0.000, 1.400, 2.810, 3.880, 6.000, 7.290, 9.010, 10.620, 12.400, 13.720, 15.160, 17.630, 19.910, 21.840, 23.510, 25.140, 26.370, 27.970, 29.360, 31.290, 33.710, 35.380, 36.620, 38.740, 39.420, 40.180, 40.890, 43.740, 44.530, 46.240, 47.100, 49.620, 51.590, 52.950, 54.840, 55.960, 58.160, 59.430, 60.720, 63.280, 64.370, 65.740, 67.470, 69.820, 71.760, 73.660, 74.700, 76.940, 78.320, 79.830, 80.890, 82.010, 84.060, 86.370, 89.560, 90.370, 92.340, 94.740, 97.380, 99.540, 101.900}
K.END = 101.90
-- story beats (word starts)
K.T = {shook = 9.62, beat0 = 9.96, rise = 10.62, kingOut = 13.72, putDown = 15.80, law = 17.63, wash = 21.84, stick = 26.37, smaller = 27.97,
  drop = 29.36, prince = 31.29, lion = 33.71, charge = 36.62, up1 = 38.96, up2 = 39.65, up3 = 40.41, hid = 41.42, whistle = 43.89, sat = 45.18,
  puppy = 46.24, climb = 49.81, walk = 51.89, step = 53.40, pond = 54.84, guards = 57.20, hit = 60.27, drip = 61.90, wobble = 63.89, used = 66.27,
  pick = 68.38, myTurn = 70.87, redraw = 71.91, thick = 73.66, house = 77.62, bakery = 78.92, windmill = 80.14, bell = 81.12, every = 84.29,
  stood = 87.36, dropped = 88.72, ran = 89.71, bridge = 91.05, slid = 92.95, hay = 93.93, away = 96.11, law2 = 98.44, last = 100.30}

local O = V3(34000, 2, 0)          -- y 2: the rendered terrain surface (terrain voxel fills are made 2 studs lower, at OT)
K.O = {
  town = O,
  sq = O + V3(0, 0, -40),                  -- centre of the town square (paving 130 x 100)
  plat = O + V3(0, 20, -260),              -- centre of the castle plateau top (y 20): the castle's home (its south face = the face, drawbridge)
  moatR0 = 84, moatR1 = 98,                -- the moat ring on the plateau (water surface y 16)
  ledge = O + V3(0, 20, -191),             -- the grass ledge in front of the castle's south wall, where the kid draws the four lines
  cause = O + V3(0, 20, -169),             -- the causeway over the moat (south)
  main = O + V3(0, 0, 100),                -- main street (road x -12..12, z 10..200)
  ours = O + V3(60, 0, 80),                -- our house (north side of our street, door south)
  bakery = O + V3(102, 0, 80),
  bell = O + V3(140, 0, 126),
  mill = O + V3(222, 0, 100),
  fields = O + V3(0, 0, 300),
  crest = O + V3(0, 70, 650),              -- the hill road's crest (southern ridge)
  roundHill = O + V3(-420, 0, -300),       -- the round hill west of the castle ("as tall as a hill")
}
K.FOCUS = O + V3(0, 20, -120)

-- texture maps already in the bank (Fish Food generate_material colour maps; no new uploads)
K.TEX = {
  quay = "rbxassetid://103768775324933", plaster = "rbxassetid://120212426194200", roof = "rbxassetid://128738437201903",
  drift = "rbxassetid://101577125984727", thatch = "rbxassetid://103261905759433", ancient = "rbxassetid://101554251152077",
  scales = "rbxassetid://112815500790278",
}
-- particle sprites (built-in until the aura sprites are uploaded; AUTEX overrides)
K.SPR = {star = "rbxasset://textures/particles/sparkles_main.dds", glow = "rbxasset://textures/particles/forcefield_glow_main.dds", smoke = "rbxasset://textures/particles/smoke_main.dds",
  dot = "rbxasset://textures/particles/forcefield_glow_main.dds", ring = "rbxasset://textures/particles/explosion01_shockwave_main.dds", spark = "rbxasset://textures/particles/sparkles_main.dds",
  wisp = "rbxasset://textures/particles/smoke_main.dds"}
local FACES = Enum.NormalId:GetEnumItems()
function K.tex(p, key, spt, tint, faces, tr)
  local id = K.TEX[key] or key
  for _, f in ipairs(faces or FACES) do
    local t = Instance.new("Texture"); t.Texture = id; t.Face = f; t.StudsPerTileU = spt or 8; t.StudsPerTileV = spt or 8
    t.Color3 = tint or C(255, 255, 255); t.Transparency = tr or 0
    t.OffsetStudsU = (p.Position.X * 0.37) % (spt or 8); t.OffsetStudsV = (p.Position.Z * 0.29 + p.Position.Y * 0.11) % (spt or 8)
    t.Parent = p
  end
  return p
end

function K.part(par, name, size, cf, col, mat, shape)
  local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
  p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  if shape then p.Shape = shape end
  p.Parent = par; return p
end
function K.ball(par, name, d, pos, col, mat) return K.part(par, name, V3(d, d, d), CF(pos), col, mat, Enum.PartType.Ball) end
function K.cyl(par, name, a, b, r, col, mat)
  local d = b - a; local cf = CFrame.lookAt((a + b) / 2, b) * ANG(0, rad(90), 0)
  return K.part(par, name, V3(d.Magnitude, r * 2, r * 2), cf, col, mat, Enum.PartType.Cylinder)
end
-- a flat disc (cylinder axis = world Y) centred at pos
function K.disc(par, name, pos, d, h, col, mat) return K.part(par, name, V3(h, d, d), CF(pos) * ANG(0, 0, rad(90)), col, mat, Enum.PartType.Cylinder) end
function K.wedge(par, name, size, cf, col, mat)
  local p = Instance.new("WedgePart"); p.Name = name; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
  p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Parent = par; return p
end
function K.ell(par, name, size, cf, col, mat)
  local p = K.part(par, name, size, cf, col, mat)
  local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = p
  return p
end
-- a ring (torus-ish) of n short cylinders round a centre cf (ring lies in the cf's XZ plane)
function K.ring(par, name, cf, r, thick, col, mat, n)
  n = n or 24
  local seg = 2 * math.pi * r / n * 1.12
  for i = 1, n do
    local a = (i / n) * 2 * math.pi
    local p = cf * CF(math.cos(a) * r, 0, math.sin(a) * r)
    K.part(par, name, V3(thick, thick, seg), p * ANG(0, -a, 0), col, mat)
  end
end
function K.model(name, par) local m = Instance.new("Model"); m.Name = name; m.Parent = par; return m end
function K.folder(name, par) local f = par:FindFirstChild(name); if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = par end; return f end
function K.root() local f = workspace:FindFirstChild("CL"); if not f then f = Instance.new("Folder"); f.Name = "CL"; f.Parent = workspace end; return f end
function K.plight(par, col, br, rng, shadows) local l = Instance.new("PointLight"); l.Color = col; l.Brightness = br; l.Range = rng; l.Shadows = shadows or false; l.Parent = par; return l end
function K.slight(par, col, br, rng, face, angle, shadows) local l = Instance.new("SpotLight"); l.Color = col; l.Brightness = br; l.Range = rng; l.Face = face or Enum.NormalId.Front; l.Angle = angle or 60; l.Shadows = shadows or false; l.Parent = par; return l end
function K.emitter(par, name, o)
  local e = Instance.new("ParticleEmitter"); e.Name = name; e.Texture = o.tex or "rbxasset://textures/particles/smoke_main.dds"; e.Rate = o.rate or 0
  e.Color = typeof(o.col) == "ColorSequence" and o.col or ColorSequence.new(o.col or C(255, 255, 255)); e.LightEmission = o.le or 0; e.LightInfluence = o.li or 1
  e.Size = typeof(o.size) == "NumberSequence" and o.size or NumberSequence.new({NumberSequenceKeypoint.new(0, o.s0 or 1), NumberSequenceKeypoint.new(1, o.s1 or 2)})
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, o.a0 or 0.2), NumberSequenceKeypoint.new(0.7, o.a1 or 0.6), NumberSequenceKeypoint.new(1, 1)})
  e.Lifetime = NumberRange.new(o.l0 or 1, o.l1 or 2); e.Speed = NumberRange.new(o.v0 or 2, o.v1 or 6); e.SpreadAngle = Vector2.new(o.spread or 180, o.spread or 180)
  e.Acceleration = o.acc or V3(); e.Drag = o.drag or 0; e.EmissionDirection = o.dir or Enum.NormalId.Top; e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(o.rs0 or -40, o.rs1 or 40)
  if o.shape then e.Shape = o.shape; e.ShapeStyle = o.style or Enum.ParticleEmitterShapeStyle.Volume; e.ShapeInOut = o.inout or Enum.ParticleEmitterShapeInOut.Outward end
  if o.lock then e.LockedToPart = true end
  if o.ts then e.TimeScale = o.ts end
  e.Parent = par; return e
end

-- luminance grey of a colour, lifted toward a pale pencil-drawing grey (the drain)
function K.grey(c, lift)
  local y = 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
  y = y + (1 - y) * (lift or 0.18)
  return Color3.new(y, y, y * 1.01)
end
-- ===== lighting presets =====
K.PRE = {
  -- bright storybook noon: deep blue sky, big white clouds, light haze, saturated, warm cream stone, white chalk that glows a little
  cl_noon = {clock = 12.6, br = 3.2, ex = 0.08, amb = C(112, 108, 104), out = C(160, 154, 146), envS = 0.55, soft = 0.12, atmD = 0.26, atmC = C(206, 224, 250), atmDecay = C(150, 186, 236), haze = 1.4, glare = 0.2, off = 0.15,
    tint = C(255, 250, 240), sat = 0.12, con = 0.12, bloom = 0.35, bsize = 24, bthr = 1.6, rays = 0.06, cloud = {0.62, 0.78, C(255, 255, 255)}, stars = 0, lat = 40},
  -- the same, a touch warmer and brighter for frame 0 (brightness check mean >= 85)
  cl_f0 = {clock = 12.6, br = 3.4, ex = 0.16, amb = C(118, 114, 108), out = C(166, 160, 150), envS = 0.55, soft = 0.12, atmD = 0.26, atmC = C(206, 224, 250), atmDecay = C(150, 186, 236), haze = 1.3, glare = 0.2, off = 0.15,
    tint = C(255, 250, 240), sat = 0.14, con = 0.12, bloom = 0.35, bsize = 24, bthr = 1.6, rays = 0.06, cloud = {0.62, 0.78, C(255, 255, 255)}, stars = 0, lat = 40},
}
local L = game:GetService("Lighting")
local function eff(cls, name) local e = L:FindFirstChildOfClass(cls); if not e then e = Instance.new(cls); e.Name = name; e.Parent = L end; return e end
K.curLight = nil
function K.light(name, over)
  local p = K.PRE[name]; if not p then return end
  if over then local q = {}; for k, v in pairs(p) do q[k] = v end; for k, v in pairs(over) do q[k] = v end; p = q end
  L.ClockTime = p.clock; L.Brightness = p.br; L.ExposureCompensation = p.ex; L.Ambient = p.amb; L.OutdoorAmbient = p.out
  L.GeographicLatitude = p.lat or 30; L.EnvironmentDiffuseScale = p.envD or 1; L.EnvironmentSpecularScale = p.envS or 1
  pcall(function() L.ShadowSoftness = p.soft or 0.12 end)   -- 12-13 v3: crisper sun shadows by default
  local a = eff("Atmosphere", "CLAtm"); a.Density = p.atmD; a.Color = p.atmC; a.Decay = p.atmDecay; a.Haze = p.haze; a.Glare = p.glare; a.Offset = p.off or 0
  local cc = eff("ColorCorrectionEffect", "CLCC"); cc.TintColor = p.tint; cc.Saturation = p.sat; cc.Contrast = p.con; cc.Enabled = true
  local b = eff("BloomEffect", "CLBloom"); b.Intensity = p.bloom; b.Size = p.bsize or 24; b.Threshold = p.bthr or 1.5
  local sr = eff("SunRaysEffect", "CLRays"); sr.Intensity = p.rays or 0; sr.Spread = 0.6
  local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.StarCount = p.stars or 0; sky.MoonAngularSize = p.moon or 11; sky.SunAngularSize = p.sun or 14; sky.CelestialBodiesShown = p.bodies ~= false end
  local cl = workspace.Terrain:FindFirstChildOfClass("Clouds"); if not cl then cl = Instance.new("Clouds"); cl.Parent = workspace.Terrain end
  cl.Cover = p.cloud[1]; cl.Density = p.cloud[2]; cl.Color = p.cloud[3]; cl.Enabled = p.cloud[1] > 0
  local dof = L:FindFirstChildOfClass("DepthOfFieldEffect"); if dof then dof.Enabled = p.dof ~= false; dof.FarIntensity = p.far or 0.1; dof.NearIntensity = p.near or 0; dof.FocusDistance = p.focus or 80; dof.InFocusRadius = p.focusR or 120 end
  K.curLight = name
end
function K.regLights(S)
  if S._clLights then return end; S._clLights = true
  for name, p in pairs(K.PRE) do
    S.presets[name] = {ClockTime = p.clock, Brightness = p.br, Exposure = p.ex, Ambient = p.amb, Outdoor = p.out, AtmD = p.atmD, AtmC = p.atmC, AtmDecay = p.atmDecay, Haze = p.haze, Glare = p.glare, Tint = p.tint, Sat = p.sat, Con = p.con, Bloom = p.bloom, Diff = 1}
    S.sky[name] = {p.cloud[1], p.cloud[2], p.cloud[3], p.stars or 0}
  end
end

-- portrait camera (rolled 90 for the landscape canvas). V = vertical FOV of the PORTRAIT frame (its long side).
K.ROLL = ANG(0, 0, rad(90))
function K.setCam(cf, V)
  local cam = workspace.CurrentCamera
  cam.CameraType = Enum.CameraType.Scriptable
  cam.CFrame = cf * K.ROLL
  cam.FieldOfView = math.deg(2 * math.atan(math.tan(rad(V) / 2) * 9 / 16))
end
function K.lerp(a, b, x) return a + (b - a) * x end
function K.sm(a, b, t) local x = math.clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
return K
