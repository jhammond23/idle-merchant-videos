-- ReplicatedStorage.CTCommon (Claude, 12-12): shared helpers for "I FROZE THE WHOLE TOWN". Keys 801-849 = shots.
-- World: everything persistent lives in workspace.CT (built by CTWorld in Edit). Square centre O = (-8000, 0, 8000), ground y = 0.
-- -Z = north (the clock tower), +Z = south (the forge side). The tower interior, the castle hall and the sky set are separate sets.
local K = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad = math.rad

-- shot start times (ct-voice-final.mp3, 101.53 s). Shot n covers LS[n-800] .. LS[n-799].
K.LS = {0.000, 1.411, 3.989, 5.140, 6.637, 8.197, 9.733, 12.390, 15.061, 16.621, 19.317, 20.700, 23.203, 24.826, 26.547, 29.657,
  32.330, 34.647, 36.689, 38.558, 40.511, 43.667, 45.802, 47.599, 49.049, 51.069, 53.336, 56.629, 58.691, 60.622, 62.354, 64.938,
  67.444, 69.412, 71.501, 74.012, 76.280, 78.063, 80.820, 83.320, 85.329, 87.037, 88.166, 90.363, 91.253, 94.319, 96.713, 98.369, 99.892, 101.53}
K.END = 101.53

local O = V3(-8000, 0, 8000)
K.O = {
  sq = O,                                   -- the fountain (centre of the square)
  tower = O + V3(0, 0, -86),                -- centre of the clock tower's footprint (north side of the square)
  towerFace = O + V3(0, 88, -71.6),         -- centre of the clock face (on the tower's south face)
  door = O + V3(0, 0, -71.4),               -- foot of the oak door (south face of the tower)
  gearDoor = O + V3(10.5, 0, -71.4),        -- the iron gear door beside the oak door (the blacksmith hits it)
  forge = O + V3(-46, 0, 46),               -- the forge's anvil (south-west corner)
  soup = O + V3(38, 0, 6),                  -- the king's soup table (east side)
  ribbonFoot = O + V3(-10, 0, -30),         -- where the frozen fire ribbon touches the cobbles (between fountain and tower)
  inside = V3(-8000, 0, 9400),              -- tower interior set (spiral stairwell + gear room)
  hall = V3(-8600, 0, 9400),                -- castle hall (the three portraits)
}
K.FOCUS = O + V3(0, 10, 0)

-- texture maps already in the bank (Fish Food generate_material colour maps; no new uploads)
K.TEX = {
  quay = "rbxassetid://103768775324933", plaster = "rbxassetid://120212426194200", roof = "rbxassetid://128738437201903",
  drift = "rbxassetid://101577125984727", thatch = "rbxassetid://103261905759433", ancient = "rbxassetid://101554251152077",
  scales = "rbxassetid://112815500790278",
}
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
function K.root() local f = workspace:FindFirstChild("CT"); if not f then f = Instance.new("Folder"); f.Name = "CT"; f.Parent = workspace end; return f end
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

-- ===== lighting presets =====
K.PRE = {
  -- bright noon in the square: blue sky, white clouds, warm sun, saturated
  ct_noon = {clock = 12.7, br = 3.4, ex = 0.14, amb = C(150, 140, 130), out = C(186, 180, 174), atmD = 0.22, atmC = C(214, 230, 250), atmDecay = C(150, 190, 235), haze = 0.6, glare = 0.25, off = 0.05,
    tint = C(255, 249, 240), sat = 0.3, con = 0.12, bloom = 0.35, bthr = 1.25, rays = 0.05, cloud = {0.42, 0.6, C(255, 255, 255)}, stars = 0, lat = 22},
  -- frame 0: the freeze grade, a touch brighter (brightness check: mean >= 85, black < 35 %)
  ct_f0 = {clock = 12.9, br = 3.7, ex = 0.34, amb = C(160, 166, 182), out = C(196, 202, 214), atmD = 0.2, atmC = C(214, 232, 252), atmDecay = C(160, 200, 240), haze = 0.5, glare = 0.2, off = 0.04,
    tint = C(248, 251, 255), sat = 0.22, con = 0.12, bloom = 0.38, bthr = 1.25, rays = 0.05, cloud = {0.44, 0.6, C(255, 255, 255)}, stars = 0, lat = 22},
  -- the freeze: noon, slightly cool shadows, ~10 % less saturation, never dark
  ct_freeze = {clock = 12.7, br = 3.4, ex = 0.16, amb = C(146, 152, 168), out = C(180, 186, 200), atmD = 0.22, atmC = C(214, 232, 252), atmDecay = C(150, 192, 240), haze = 0.55, glare = 0.2, off = 0.05,
    tint = C(246, 250, 255), sat = 0.2, con = 0.13, bloom = 0.36, bthr = 1.25, rays = 0.05, cloud = {0.42, 0.6, C(248, 252, 255)}, stars = 0, lat = 22},
  -- inside the tower: warm dusty sunbeams (late morning sun low through the slit windows), amber fill
  ct_tower = {clock = 9.6, br = 3.0, ex = 0.42, amb = C(120, 92, 66), out = C(170, 136, 104), atmD = 0.34, atmC = C(255, 220, 170), atmDecay = C(220, 160, 100), haze = 1.4, glare = 0.6, off = 0.1,
    tint = C(255, 238, 214), sat = 0.24, con = 0.16, bloom = 0.5, bthr = 1.0, rays = 0.12, cloud = {0.3, 0.5, C(255, 236, 214)}, stars = 0, lat = 22},
  -- the tower interior after the key is pulled (stillness): same, a touch cooler
  ct_tower2 = {clock = 9.6, br = 3.0, ex = 0.38, amb = C(116, 96, 80), out = C(164, 140, 118), atmD = 0.34, atmC = C(250, 224, 190), atmDecay = C(210, 165, 120), haze = 1.4, glare = 0.5, off = 0.1,
    tint = C(252, 240, 226), sat = 0.18, con = 0.17, bloom = 0.45, bthr = 1.0, rays = 0.1, cloud = {0.3, 0.5, C(255, 236, 214)}, stars = 0, lat = 22},
  -- the castle hall: bright window light, warm stone
  ct_hall = {clock = 11.2, br = 3.2, ex = 0.5, amb = C(140, 120, 104), out = C(180, 166, 150), atmD = 0.2, atmC = C(240, 228, 210), atmDecay = C(200, 180, 150), haze = 0.6, glare = 0.2, off = 0.05,
    tint = C(255, 246, 236), sat = 0.24, con = 0.12, bloom = 0.4, bthr = 1.1, rays = 0.06, cloud = {0.4, 0.6, C(255, 255, 255)}, stars = 0, lat = 22},
}
local L = game:GetService("Lighting")
local function eff(cls, name) local e = L:FindFirstChildOfClass(cls); if not e then e = Instance.new(cls); e.Name = name; e.Parent = L end; return e end
K.curLight = nil
function K.light(name, over)
  local p = K.PRE[name]; if not p then return end
  if over then local q = {}; for k, v in pairs(p) do q[k] = v end; for k, v in pairs(over) do q[k] = v end; p = q end
  L.ClockTime = p.clock; L.Brightness = p.br; L.ExposureCompensation = p.ex; L.Ambient = p.amb; L.OutdoorAmbient = p.out
  L.GeographicLatitude = p.lat or 30; L.EnvironmentDiffuseScale = 1; L.EnvironmentSpecularScale = 1
  local a = eff("Atmosphere", "CTAtm"); a.Density = p.atmD; a.Color = p.atmC; a.Decay = p.atmDecay; a.Haze = p.haze; a.Glare = p.glare; a.Offset = p.off or 0
  local cc = eff("ColorCorrectionEffect", "CTCC"); cc.TintColor = p.tint; cc.Saturation = p.sat; cc.Contrast = p.con; cc.Enabled = true
  local b = eff("BloomEffect", "CTBloom"); b.Intensity = p.bloom; b.Size = 28; b.Threshold = p.bthr or 1.1
  local sr = eff("SunRaysEffect", "CTRays"); sr.Intensity = p.rays or 0; sr.Spread = 0.6
  local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.StarCount = p.stars or 0; sky.MoonAngularSize = p.moon or 11; sky.SunAngularSize = p.sun or 14; sky.CelestialBodiesShown = true end
  local cl = workspace.Terrain:FindFirstChildOfClass("Clouds"); if not cl then cl = Instance.new("Clouds"); cl.Parent = workspace.Terrain end
  cl.Cover = p.cloud[1]; cl.Density = p.cloud[2]; cl.Color = p.cloud[3]; cl.Enabled = true
  local dof = L:FindFirstChildOfClass("DepthOfFieldEffect"); if dof then dof.Enabled = p.dof ~= false; dof.FarIntensity = p.far or 0.1; dof.NearIntensity = p.near or 0; dof.FocusDistance = p.focus or 80; dof.InFocusRadius = p.focusR or 120 end
  K.curLight = name
end
function K.regLights(S)
  if S._ctLights then return end; S._ctLights = true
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
