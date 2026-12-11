-- ReplicatedStorage.FFCommon (Claude, 12-11): shared helpers for "FISH FOOD" (The Raft). Keys 601-655 = shots.
-- World: everything lives in workspace.FF (persistent, built by FFWorld in Edit) + workspace.Terrain (ocean, coast, island).
-- Textures: generated maps used as Texture instances (MaterialVariants do not render in this place; Texture children do).
local K = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad = math.rad

-- shot start times (ff-voice-final.mp3, 88.46 s). Shot n covers LS[n-600] .. LS[n-599].
K.LS = {0.000, 0.915, 2.042, 3.747, 5.327, 6.172, 8.147, 9.054, 10.815, 12.403, 13.499, 15.112, 16.097, 17.647, 18.576, 20.691, 21.325, 22.976, 24.380, 26.351, 27.927, 29.872, 32.621, 34.632, 36.181, 37.904, 39.359, 41.085, 42.000, 43.448, 44.504, 47.038, 49.573, 51.861, 53.634, 56.155, 57.822, 59.129, 60.420, 61.783, 63.660, 66.060, 67.567, 68.834, 70.108, 72.432, 73.349, 74.969, 76.377, 78.335, 79.250, 81.262, 83.371, 84.920, 86.550, 88.520}

-- world anchors (sea level y = 0)
K.O = {
  pierEnd = V3(64000, 0, -1850),   -- tip of the long festival pier (the raft sits here)
  quay = V3(64000, 0, -2050),      -- stone quay line (z), town climbs north (-z)
  balcony = V3(63790, 34, -2118),  -- the king's balcony rail centre
  island = V3(64000, 0, 1250),     -- island centre (crescent, lagoon opens north)
  lagoon = V3(64000, 0, 1060),
  night = V3(61000, 0, -300),      -- open night sea (deep water)
  colossal = V3(64250, 0, 2900),   -- the colossal rises here (south, behind the island)
  armada = V3(64000, 0, -1200),
}
K.FOCUS = V3(64000, 10, -1850)

-- generated texture maps (generate_material colour maps)
K.TEX = {
  scales = "rbxassetid://112815500790278", belly = "rbxassetid://135988600487264", fin = "rbxassetid://78151636499190",
  ancient = "rbxassetid://101554251152077", drift = "rbxassetid://101577125984727", thatch = "rbxassetid://103261905759433",
  quay = "rbxassetid://103768775324933", plaster = "rbxassetid://120212426194200", roof = "rbxassetid://128738437201903",
}
local FACES = Enum.NormalId:GetEnumItems()
-- tex(part, key, studsPerTile, tint, faces, transparency)
function K.tex(p, key, spt, tint, faces, tr)
  local id = K.TEX[key] or key
  for _, f in ipairs(faces or FACES) do
    local t = Instance.new("Texture"); t.Texture = id; t.Face = f; t.StudsPerTileU = spt or 8; t.StudsPerTileV = spt or 8
    t.Color3 = tint or C(255, 255, 255); t.Transparency = tr or 0
    t.OffsetStudsU = (p.Position.X * 0.37) % (spt or 8); t.OffsetStudsV = (p.Position.Z * 0.29) % (spt or 8)
    t.Parent = p
  end
  return p
end

-- primitives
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
function K.model(name, par) local m = Instance.new("Model"); m.Name = name; m.Parent = par; return m end
function K.folder(name, par) local f = par:FindFirstChild(name); if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = par end; return f end
function K.root() local f = workspace:FindFirstChild("FF"); if not f then f = Instance.new("Folder"); f.Name = "FF"; f.Parent = workspace end; return f end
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
-- SurfaceGui text on a face: o = {font, col, stroke, strokeT, rot, ppu}
function K.label(p, face, text, o)
  o = o or {}
  local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = o.ppu or 40
  g.LightInfluence = o.li or 1; g.Brightness = o.br or 1; g.AlwaysOnTop = false; g.ClipsDescendants = false
  local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 1); t.Text = text; t.TextScaled = true
  t.Font = o.font or Enum.Font.PermanentMarker; t.TextColor3 = o.col or C(40, 24, 14); t.TextStrokeColor3 = o.stroke or C(0, 0, 0); t.TextStrokeTransparency = o.strokeT or 1
  t.Rotation = o.rot or 0; t.TextTransparency = o.tt or 0
  t.Parent = g; g.Parent = p; return g, t
end

-- ===== lighting presets (full set; applied directly so they work in Edit and Play) =====
K.PRE = {
  ff_gold = {clock = 16.8, br = 3.3, ex = 0.12, amb = C(150, 128, 108), out = C(190, 160, 135), atmD = 0.14, atmC = C(255, 214, 168), atmDecay = C(235, 160, 105), haze = 0.55, glare = 0.35, off = 0.02,
    tint = C(255, 240, 222), sat = 0.34, con = 0.14, bloom = 0.45, bthr = 1.2, rays = 0.06, cloud = {0.5, 0.62, C(255, 226, 200)}, stars = 0,
    water = {C(36, 118, 128), 0.45, 0.35, 0.14, 9}, lat = 28},
  ff_f0 = {clock = 15.2, br = 3.6, ex = 0.35, amb = C(160, 150, 145), out = C(200, 190, 180), atmD = 0.12, atmC = C(220, 232, 250), atmDecay = C(170, 200, 240), haze = 0.45, glare = 0.25, off = 0.02,
    tint = C(255, 246, 236), sat = 0.32, con = 0.1, bloom = 0.35, bthr = 1.3, rays = 0.05, cloud = {0.52, 0.6, C(255, 255, 255)}, stars = 0,
    water = {C(30, 130, 150), 0.4, 0.4, 0.16, 10}, lat = 25},
  ff_clear = {clock = 12.8, br = 3.4, ex = 0.2, amb = C(150, 150, 155), out = C(190, 195, 200), atmD = 0.12, atmC = C(205, 228, 255), atmDecay = C(150, 190, 240), haze = 0.4, glare = 0.15, off = 0.02,
    tint = C(255, 250, 244), sat = 0.26, con = 0.12, bloom = 0.3, bthr = 1.4, rays = 0.04, cloud = {0.36, 0.55, C(255, 255, 255)}, stars = 0,
    water = {C(18, 92, 138), 0.3, 0.45, 0.18, 10}, lat = 20},
  ff_night = {clock = 20.6, br = 1.2, ex = 0.75, amb = C(42, 58, 100), out = C(70, 92, 150), atmD = 0.32, atmC = C(60, 86, 140), atmDecay = C(24, 36, 78), haze = 1.3, glare = 0.5, off = 0.2,
    tint = C(200, 218, 255), sat = 0.1, con = 0.16, bloom = 0.7, bthr = 0.95, rays = 0, cloud = {0.28, 0.45, C(90, 110, 160)}, stars = 3500, moon = 26,
    water = {C(12, 36, 70), 0.35, 0.85, 0.1, 6}, lat = 10},
  ff_dawn = {clock = 6.25, br = 3.1, ex = 0.12, amb = C(175, 150, 150), out = C(230, 190, 175), atmD = 0.2, atmC = C(255, 200, 190), atmDecay = C(255, 150, 110), haze = 0.95, glare = 1.1, off = 0.08,
    tint = C(255, 240, 232), sat = 0.4, con = 0.16, bloom = 0.55, bthr = 1.1, rays = 0.1, cloud = {0.55, 0.6, C(255, 196, 206)}, stars = 0,
    water = {C(40, 120, 140), 0.45, 0.5, 0.12, 8}, lat = 30},
  ff_sunset = {clock = 17.85, br = 2.8, ex = 0.15, amb = C(160, 110, 100), out = C(220, 150, 120), atmD = 0.2, atmC = C(255, 170, 120), atmDecay = C(255, 110, 70), haze = 1.0, glare = 1.2, off = 0.1,
    tint = C(255, 228, 205), sat = 0.38, con = 0.14, bloom = 0.6, bthr = 1.0, rays = 0.12, cloud = {0.5, 0.6, C(255, 170, 140)}, stars = 0,
    water = {C(40, 100, 120), 0.45, 0.55, 0.12, 8}, lat = 30},
  ff_fog = {clock = 12.5, br = 1.5, ex = 0.4, amb = C(170, 176, 186), out = C(190, 198, 210), atmD = 0.45, atmC = C(222, 228, 236), atmDecay = C(204, 212, 226), haze = 2.0, glare = 0, off = 0.25,
    tint = C(238, 244, 255), sat = -0.25, con = 0.06, bloom = 0.2, bthr = 1.4, rays = 0, cloud = {0.9, 0.7, C(226, 230, 236)}, stars = 0,
    water = {C(70, 96, 108), 0.5, 0.35, 0.08, 6}, lat = 30},
  ff_storm = {clock = 15.6, br = 1.7, ex = 0.3, amb = C(105, 130, 115), out = C(120, 150, 130), atmD = 0.42, atmC = C(128, 170, 140), atmDecay = C(60, 104, 84), haze = 2.2, glare = 0.2, off = 0.15,
    tint = C(226, 246, 232), sat = 0.12, con = 0.2, bloom = 0.5, bthr = 1.0, rays = 0.03, cloud = {0.92, 0.8, C(100, 140, 118)}, stars = 0,
    water = {C(20, 74, 76), 0.45, 0.45, 0.2, 12}, lat = 30},
  ff_under = {clock = 20.6, br = 1.2, ex = 0.9, amb = C(30, 60, 110), out = C(40, 80, 130), atmD = 0.3, atmC = C(40, 80, 140), atmDecay = C(10, 30, 70), haze = 1, glare = 0, off = 0,
    tint = C(200, 225, 255), sat = 0.15, con = 0.15, bloom = 0.9, bthr = 0.8, rays = 0, cloud = {0.2, 0.4, C(90, 110, 160)}, stars = 2500, moon = 26,
    water = {C(10, 60, 110), 0.85, 0.6, 0.1, 6}, lat = 10},
}
local L = game:GetService("Lighting")
local function eff(cls, name) local e = L:FindFirstChildOfClass(cls); if not e then e = Instance.new(cls); e.Name = name; e.Parent = L end; return e end
function K.light(name, over)
  local p = K.PRE[name]; if not p then return end
  if over then local q = {}; for k, v in pairs(p) do q[k] = v end; for k, v in pairs(over) do q[k] = v end; p = q end
  L.ClockTime = p.clock; L.Brightness = p.br; L.ExposureCompensation = p.ex; L.Ambient = p.amb; L.OutdoorAmbient = p.out
  L.GeographicLatitude = p.lat or 30; L.EnvironmentDiffuseScale = 1; L.EnvironmentSpecularScale = 1
  local a = eff("Atmosphere", "FFAtm"); a.Density = p.atmD; a.Color = p.atmC; a.Decay = p.atmDecay; a.Haze = p.haze; a.Glare = p.glare; a.Offset = p.off or 0
  local cc = eff("ColorCorrectionEffect", "FFCC"); cc.TintColor = p.tint; cc.Saturation = p.sat; cc.Contrast = p.con; cc.Brightness = 0; cc.Enabled = true
  local b = eff("BloomEffect", "FFBloom"); b.Intensity = p.bloom; b.Size = 28; b.Threshold = p.bthr or 1.1
  local sr = eff("SunRaysEffect", "FFRays"); sr.Intensity = p.rays or 0; sr.Spread = 0.6
  local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.StarCount = p.stars or 0; sky.MoonAngularSize = p.moon or 11; sky.SunAngularSize = p.sun or 16; sky.CelestialBodiesShown = true end
  local cl = workspace.Terrain:FindFirstChildOfClass("Clouds"); if not cl then cl = Instance.new("Clouds"); cl.Parent = workspace.Terrain end
  cl.Cover = p.cloud[1]; cl.Density = p.cloud[2]; cl.Color = p.cloud[3]; cl.Enabled = true
  local T = workspace.Terrain; local w = p.water
  T.WaterColor = w[1]; T.WaterTransparency = w[2]; T.WaterReflectance = w[3]; T.WaterWaveSize = w[4]; T.WaterWaveSpeed = w[5]
  local dof = L:FindFirstChildOfClass("DepthOfFieldEffect"); if dof then dof.Enabled = p.dof ~= false; dof.FarIntensity = p.far or 0.12; dof.NearIntensity = p.near or 0; dof.FocusDistance = p.focus or 60; dof.InFocusRadius = p.focusR or 80 end
end
-- ShotCore compatibility (Gate 2): register names so S.light(name) does not fail; the shot libs call K.light every frame.
function K.regLights(S)
  if S._ffLights then return end; S._ffLights = true
  for name, p in pairs(K.PRE) do
    S.presets[name] = {ClockTime = p.clock, Brightness = p.br, Exposure = p.ex, Ambient = p.amb, Outdoor = p.out, AtmD = p.atmD, AtmC = p.atmC, AtmDecay = p.atmDecay, Haze = p.haze, Glare = p.glare, Tint = p.tint, Sat = p.sat, Con = p.con, Bloom = p.bloom, Diff = 1}
    S.sky[name] = {p.cloud[1], p.cloud[2], p.cloud[3], p.stars or 0}
  end
end

-- portrait camera for stills/filming: cf (portrait, un-rolled) + vertical fov V -> sets workspace camera (rolled 90 for the landscape canvas)
K.ROLL = ANG(0, 0, rad(90))
function K.setCam(cf, V)
  local cam = workspace.CurrentCamera
  cam.CameraType = Enum.CameraType.Scriptable
  cam.CFrame = cf * K.ROLL
  cam.FieldOfView = math.deg(2 * math.atan(math.tan(rad(V) / 2) * 9 / 16))
end

function K.rng(seed) return Random.new(seed) end
function K.lerp(a, b, x) return a + (b - a) * x end
function K.sm(a, b, t) local x = math.clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
-- lighting snapshot so other users of this Studio keep their look: snap() before an FF capture, unsnap() right after
function K.snap()
  local t = {L = {}, A = {}, C = {}, B = {}, R = {}, S = {}, CL = {}, W = {}}
  for _, k in ipairs({"ClockTime", "Brightness", "ExposureCompensation", "Ambient", "OutdoorAmbient", "GeographicLatitude", "EnvironmentDiffuseScale", "EnvironmentSpecularScale"}) do t.L[k] = L[k] end
  local a = L:FindFirstChildOfClass("Atmosphere"); if a then for _, k in ipairs({"Density", "Color", "Decay", "Haze", "Glare", "Offset"}) do t.A[k] = a[k] end end
  local cc = L:FindFirstChildOfClass("ColorCorrectionEffect"); if cc then for _, k in ipairs({"TintColor", "Saturation", "Contrast", "Brightness", "Enabled"}) do t.C[k] = cc[k] end end
  local b = L:FindFirstChildOfClass("BloomEffect"); if b then for _, k in ipairs({"Intensity", "Size", "Threshold"}) do t.B[k] = b[k] end end
  local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then for _, k in ipairs({"Intensity", "Spread"}) do t.R[k] = sr[k] end end
  local sky = L:FindFirstChildOfClass("Sky"); if sky then for _, k in ipairs({"StarCount", "MoonAngularSize", "SunAngularSize"}) do t.S[k] = sky[k] end end
  local cl = workspace.Terrain:FindFirstChildOfClass("Clouds"); if cl then for _, k in ipairs({"Cover", "Density", "Color", "Enabled"}) do t.CL[k] = cl[k] end end
  local T = workspace.Terrain; for _, k in ipairs({"WaterColor", "WaterTransparency", "WaterReflectance", "WaterWaveSize", "WaterWaveSpeed"}) do t.W[k] = T[k] end
  local dof = L:FindFirstChildOfClass("DepthOfFieldEffect"); if dof then t.D = {dof.Enabled, dof.FarIntensity, dof.NearIntensity, dof.FocusDistance, dof.InFocusRadius} end
  local cam = workspace.CurrentCamera; t.cam = {cam.CFrame, cam.FieldOfView, cam.CameraType}
  return t
end
function K.unsnap(t)
  if not t then return end
  for k, v in pairs(t.L) do L[k] = v end
  local function put(o, tt) if o then for k, v in pairs(tt) do o[k] = v end end end
  put(L:FindFirstChildOfClass("Atmosphere"), t.A); put(L:FindFirstChildOfClass("ColorCorrectionEffect"), t.C); put(L:FindFirstChildOfClass("BloomEffect"), t.B)
  put(L:FindFirstChildOfClass("SunRaysEffect"), t.R); put(L:FindFirstChildOfClass("Sky"), t.S); put(workspace.Terrain:FindFirstChildOfClass("Clouds"), t.CL); put(workspace.Terrain, t.W)
  local dof = L:FindFirstChildOfClass("DepthOfFieldEffect"); if dof and t.D then dof.Enabled, dof.FarIntensity, dof.NearIntensity, dof.FocusDistance, dof.InFocusRadius = t.D[1], t.D[2], t.D[3], t.D[4], t.D[5] end
  local cam = workspace.CurrentCamera; cam.CFrame = t.cam[1]; cam.FieldOfView = t.cam[2]; cam.CameraType = t.cam[3]
end
return K
