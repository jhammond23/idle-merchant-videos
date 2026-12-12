-- ReplicatedStorage.GSCommon (Claude, 12-11): shared helpers for "I PULLED OUT A GIANT'S SPLINTER". Keys 701-760 = shots.
-- World: everything lives in workspace.GS (persistent, built by GSWorld in Edit) + terrain (town meadow, distant hills, the quarry).
-- Town square centre O = (40000, 0, 0). +Z = south (the town wall, the gate and the green hill), -Z = north (the castle).
local K = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad = math.rad

-- shot start times (gs-voice-final.mp3, 97.66 s). Shot n covers LS[n-700] .. LS[n-699].
K.LS = {0.000, 0.926, 2.373, 4.122, 6.062, 8.674, 10.098, 11.433, 13.153, 14.896, 16.389, 18.086, 19.616, 21.213, 23.633, 24.477, 25.730, 26.993, 28.472, 29.917, 31.896, 33.930, 35.220, 36.887, 39.218, 41.074, 43.455, 44.540, 46.117, 47.932, 49.300, 51.624, 53.715, 54.867, 56.149, 57.067, 59.279, 60.238, 62.588, 64.132, 65.746, 66.777, 68.777, 70.398, 72.248, 74.305, 75.563, 77.258, 79.005, 79.954, 80.872, 83.415, 84.179, 85.779, 86.552, 88.379, 89.694, 91.910, 93.729, 95.933, 97.710}
K.END = 97.71

local O = V3(40000, 0, 0)
K.O = {
  sq = O,                                  -- the stone (thumb tip) in the middle of the square
  castle = O + V3(0, 0, -104),             -- front wall of the keep (vault doors)
  steps = O + V3(0, 0, -66),               -- foot of the grand stairs
  balcony = O + V3(0, 46, -100),           -- the king's balcony rail centre
  church = O + V3(84, 0, -6),              -- foot of the church tower (west front)
  gate = O + V3(0, 0, 72),                 -- south gate, straight off the square's south edge onto the hill
  hill = O + V3(-12, 0, 180),              -- HillGiant root at home (asleep east-west just outside the south wall)
  wallC = O + V3(0, 0, -80), wallRX = 252, wallRZ = 152,
  quarry = V3(43000, 0, 0),                -- the quarry floor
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
function K.wedge(par, name, size, cf, col, mat)
  local p = Instance.new("WedgePart"); p.Name = name; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
  p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Parent = par; return p
end
-- ellipsoid: a block with a Sphere SpecialMesh
function K.ell(par, name, size, cf, col, mat)
  local p = K.part(par, name, size, cf, col, mat)
  local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = p
  return p
end
function K.model(name, par) local m = Instance.new("Model"); m.Name = name; m.Parent = par; return m end
function K.folder(name, par) local f = par:FindFirstChild(name); if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = par end; return f end
function K.root() local f = workspace:FindFirstChild("GS"); if not f then f = Instance.new("Folder"); f.Name = "GS"; f.Parent = workspace end; return f end
function K.plight(par, col, br, rng, shadows) local l = Instance.new("PointLight"); l.Color = col; l.Brightness = br; l.Range = rng; l.Shadows = shadows or false; l.Parent = par; return l end
function K.emitter(par, name, o)
  local e = Instance.new("ParticleEmitter"); e.Name = name; e.Texture = o.tex or "rbxasset://textures/particles/smoke_main.dds"; e.Rate = o.rate or 0
  e.Color = typeof(o.col) == "ColorSequence" and o.col or ColorSequence.new(o.col or C(255, 255, 255)); e.LightEmission = o.le or 0; e.LightInfluence = o.li or 1
  e.Size = typeof(o.size) == "NumberSequence" and o.size or NumberSequence.new({NumberSequenceKeypoint.new(0, o.s0 or 1), NumberSequenceKeypoint.new(1, o.s1 or 2)})
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, o.a0 or 0.2), NumberSequenceKeypoint.new(0.7, o.a1 or 0.6), NumberSequenceKeypoint.new(1, 1)})
  e.Lifetime = NumberRange.new(o.l0 or 1, o.l1 or 2); e.Speed = NumberRange.new(o.v0 or 2, o.v1 or 6); e.SpreadAngle = Vector2.new(o.spread or 180, o.spread or 180)
  e.Acceleration = o.acc or V3(); e.Drag = o.drag or 0; e.EmissionDirection = o.dir or Enum.NormalId.Top; e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-40, 40)
  if o.shape then e.Shape = o.shape; e.ShapeStyle = o.style or Enum.ParticleEmitterShapeStyle.Volume; e.ShapeInOut = o.inout or Enum.ParticleEmitterShapeInOut.Outward end
  e.Parent = par; return e
end

-- ===== lighting presets =====
K.PRE = {
  -- bright noon in the square: blue sky, white clouds, warm sun, saturated
  gs_noon = {clock = 13.2, br = 3.4, ex = 0.12, amb = C(150, 140, 130), out = C(185, 180, 175), atmD = 0.2, atmC = C(214, 230, 250), atmDecay = C(150, 190, 235), haze = 0.6, glare = 0.2, off = 0.05,
    tint = C(255, 248, 238), sat = 0.3, con = 0.12, bloom = 0.35, bthr = 1.25, rays = 0.05, cloud = {0.46, 0.62, C(255, 255, 255)}, stars = 0, lat = 25},
  -- frame 0: noon, a touch brighter (brightness check: mean >= 85, black < 35 %)
  gs_f0 = {clock = 13.6, br = 3.7, ex = 0.32, amb = C(165, 158, 150), out = C(200, 196, 190), atmD = 0.18, atmC = C(214, 232, 252), atmDecay = C(160, 200, 240), haze = 0.5, glare = 0.2, off = 0.04,
    tint = C(255, 248, 240), sat = 0.3, con = 0.1, bloom = 0.35, bthr = 1.3, rays = 0.05, cloud = {0.48, 0.6, C(255, 255, 255)}, stars = 0, lat = 25},
  -- the quarry: dusty early morning, low warm sun through hanging rock dust
  gs_quarry = {clock = 7.35, br = 2.9, ex = 0.25, amb = C(150, 125, 105), out = C(200, 165, 135), atmD = 0.36, atmC = C(255, 222, 176), atmDecay = C(230, 160, 100), haze = 1.7, glare = 0.9, off = 0.1,
    tint = C(255, 236, 214), sat = 0.22, con = 0.16, bloom = 0.55, bthr = 1.0, rays = 0.18, cloud = {0.3, 0.5, C(255, 214, 180)}, stars = 0, lat = 34},
  -- late golden light from the coin river to the end
  gs_gold = {clock = 16.75, br = 3.2, ex = 0.15, amb = C(160, 130, 105), out = C(205, 165, 130), atmD = 0.2, atmC = C(255, 212, 160), atmDecay = C(240, 160, 95), haze = 0.9, glare = 0.6, off = 0.05,
    tint = C(255, 236, 210), sat = 0.36, con = 0.14, bloom = 0.5, bthr = 1.1, rays = 0.1, cloud = {0.44, 0.6, C(255, 220, 190)}, stars = 0, lat = 28},
}
local L = game:GetService("Lighting")
local function eff(cls, name) local e = L:FindFirstChildOfClass(cls); if not e then e = Instance.new(cls); e.Name = name; e.Parent = L end; return e end
function K.light(name, over)
  local p = K.PRE[name]; if not p then return end
  if over then local q = {}; for k, v in pairs(p) do q[k] = v end; for k, v in pairs(over) do q[k] = v end; p = q end
  L.ClockTime = p.clock; L.Brightness = p.br; L.ExposureCompensation = p.ex; L.Ambient = p.amb; L.OutdoorAmbient = p.out
  L.GeographicLatitude = p.lat or 30; L.EnvironmentDiffuseScale = 1; L.EnvironmentSpecularScale = 1
  local a = eff("Atmosphere", "GSAtm"); a.Density = p.atmD; a.Color = p.atmC; a.Decay = p.atmDecay; a.Haze = p.haze; a.Glare = p.glare; a.Offset = p.off or 0
  local cc = eff("ColorCorrectionEffect", "GSCC"); cc.TintColor = p.tint; cc.Saturation = p.sat; cc.Contrast = p.con; cc.Brightness = 0; cc.Enabled = true
  local b = eff("BloomEffect", "GSBloom"); b.Intensity = p.bloom; b.Size = 28; b.Threshold = p.bthr or 1.1
  local sr = eff("SunRaysEffect", "GSRays"); sr.Intensity = p.rays or 0; sr.Spread = 0.6
  local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.StarCount = p.stars or 0; sky.MoonAngularSize = p.moon or 11; sky.SunAngularSize = p.sun or 16; sky.CelestialBodiesShown = true end
  local cl = workspace.Terrain:FindFirstChildOfClass("Clouds"); if not cl then cl = Instance.new("Clouds"); cl.Parent = workspace.Terrain end
  cl.Cover = p.cloud[1]; cl.Density = p.cloud[2]; cl.Color = p.cloud[3]; cl.Enabled = true
  local dof = L:FindFirstChildOfClass("DepthOfFieldEffect"); if dof then dof.Enabled = p.dof ~= false; dof.FarIntensity = p.far or 0.1; dof.NearIntensity = p.near or 0; dof.FocusDistance = p.focus or 80; dof.InFocusRadius = p.focusR or 120 end
end
function K.regLights(S)
  if S._gsLights then return end; S._gsLights = true
  for name, p in pairs(K.PRE) do
    S.presets[name] = {ClockTime = p.clock, Brightness = p.br, Exposure = p.ex, Ambient = p.amb, Outdoor = p.out, AtmD = p.atmD, AtmC = p.atmC, AtmDecay = p.atmDecay, Haze = p.haze, Glare = p.glare, Tint = p.tint, Sat = p.sat, Con = p.con, Bloom = p.bloom, Diff = 1}
    S.sky[name] = {p.cloud[1], p.cloud[2], p.cloud[3], p.stars or 0}
  end
end

-- portrait camera (rolled 90 for the landscape canvas)
K.ROLL = ANG(0, 0, rad(90))
function K.setCam(cf, V)
  local cam = workspace.CurrentCamera
  cam.CameraType = Enum.CameraType.Scriptable
  cam.CFrame = cf * K.ROLL
  cam.FieldOfView = math.deg(2 * math.atan(math.tan(rad(V) / 2) * 9 / 16))
end
function K.lerp(a, b, x) return a + (b - a) * x end
function K.sm(a, b, t) local x = math.clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
function K.snap()
  local t = {L = {}, A = {}, C = {}, B = {}, R = {}, S = {}, CL = {}}
  for _, k in ipairs({"ClockTime", "Brightness", "ExposureCompensation", "Ambient", "OutdoorAmbient", "GeographicLatitude"}) do t.L[k] = L[k] end
  local a = L:FindFirstChildOfClass("Atmosphere"); if a then for _, k in ipairs({"Density", "Color", "Decay", "Haze", "Glare", "Offset"}) do t.A[k] = a[k] end end
  local cc = L:FindFirstChildOfClass("ColorCorrectionEffect"); if cc then for _, k in ipairs({"TintColor", "Saturation", "Contrast", "Brightness", "Enabled"}) do t.C[k] = cc[k] end end
  local b = L:FindFirstChildOfClass("BloomEffect"); if b then for _, k in ipairs({"Intensity", "Size", "Threshold"}) do t.B[k] = b[k] end end
  local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then for _, k in ipairs({"Intensity", "Spread"}) do t.R[k] = sr[k] end end
  local cl = workspace.Terrain:FindFirstChildOfClass("Clouds"); if cl then for _, k in ipairs({"Cover", "Density", "Color", "Enabled"}) do t.CL[k] = cl[k] end end
  return t
end
return K
