-- ReplicatedStorage.AUCommon (Claude, 12-12): shared helpers for "MY AURA BROKE THE STONE". Keys 901-957 = shots.
-- World: everything persistent lives in workspace.AU (built by AUWorld in Edit). Square centre O = (-8000, 0, 8000), ground y = 0.
-- -Z = north (the castle gate, the balcony, the dragon's west tower), +Z = south (the open square, the stable in the south-west).
local K = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad = math.rad

-- shot start times (aura-voice-final.mp3, 105.25 s + 1.0 s hold). Shot n covers LS[n-900] .. LS[n-899].
K.LS = {0.000, 1.616, 3.176, 4.310, 5.859, 8.057, 9.370, 11.497, 13.786, 15.233, 17.830, 19.346, 21.673, 24.355, 26.735, 28.553, 29.644, 31.025, 32.614, 34.709, 35.717, 37.535, 39.006, 40.127, 41.676, 43.454, 45.278, 47.310, 49.435, 50.997, 52.556, 53.836, 56.381, 58.001, 60.365, 62.975, 64.602, 66.446, 68.062, 69.288, 70.398, 72.663, 75.410, 77.588, 79.048, 81.050, 83.696, 84.740, 86.222, 88.372, 90.049, 91.468, 94.254, 96.207, 98.510, 101.301, 102.892, 106.250}
K.END = 106.25
-- story beats
K.T = {bloom = 2.3, green = 6.6, sparks = 9.0, blazed = 12.944, kingLine = 16.229, twice = 20.996, touch = 27.3, nothing = 28.553, hush = 35.717,
  still0 = 39.006, still1 = 40.127, hairline = 40.6, crack = 41.676, boom = 43.454, pebbles = 45.6, drain = 48.051, drain1 = 49.2, eyes = 51.604,
  slow0 = 52.556, slow1 = 56.381, sky = 56.5, stars = 58.0, pool0 = 60.9, pool1 = 62.5, flick1 = 65.88, flick2 = 66.15, bend0 = 66.6, bow = 68.601,
  bookDrop = 71.813, stickA = 81.050, stickB = 82.463, stickTo = 83.136, shadow = 84.2, land = 84.976, kingWave = 93.151, closed = 97.35,
  opened = 99.452, collar0 = 103.9, collar1 = 104.31, anymore = 104.643}

local O = V3(-8000, 0, 8000)
K.DAISY = 2.7                                -- top of the dais (three round steps of 0.9)
K.O = {
  sq = O,                                   -- centre of the square = centre of the dais = the Aura Stone
  stone = O + V3(0, 2.7, 0),                -- the stone's foot (on the dais top); its front (handprint, crystal vein) faces south (+Z)
  hand = O + V3(0, 6.15, 1.75),             -- the worn handprint hollow on the south face (kid hand height)
  gate = O + V3(0, 0, -86),                 -- foot of the castle gate arch (north)
  balcony = O + V3(0, 23, -81),             -- the king's place on the balcony over the arch (floor top y 22)
  perch = O + V3(-19, 47, -86),             -- top of the west gate tower (the dragon's perch)
  lectern = O + V3(17, 0, 3),               -- the aura-reader's lectern (east edge of the dais)
  stable = O + V3(-47, 0, 47),              -- the stable door (south-west corner)
  stop = O + V3(5, 0, 48.6),                -- where the hero stops walking (s945): facing south, the dais behind him
  land = O + V3(5, 0, 30),                  -- the dragon's chest at touchdown (right behind him)
}
K.FOCUS = O + V3(0, 8, 0)
K.R = 66                                    -- the square's cobbled radius (house fronts just outside)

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
function K.root() local f = workspace:FindFirstChild("AU"); if not f then f = Instance.new("Folder"); f.Name = "AU"; f.Parent = workspace end; return f end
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
  -- 12-13 v3 realism grade: natural, filmic, not candy. Lower ambient (real shading and contact darkness), near-neutral saturation, more
  -- specular (stone and skin catch light), crisp sun shadows, a deeper haze so the far town, castle and hills layer back.
  -- bright warm noon, blue sky, the most colourful square (s902, s904-s920)
  au_noon = {clock = 12.6, br = 3.1, ex = 0.06, amb = C(108, 102, 96), out = C(154, 146, 136), envS = 0.55, soft = 0.1, atmD = 0.3, atmC = C(214, 228, 248), atmDecay = C(160, 190, 232), haze = 1.7, glare = 0.25, off = 0.12,
    tint = C(255, 246, 234), sat = 0.06, con = 0.14, bloom = 0.5, bsize = 30, bthr = 1.25, rays = 0.09, cloud = {0.42, 0.62, C(255, 255, 255)}, stars = 0, lat = 40},
  -- the hush: the same light (the wind and the sound stop; shots set GlobalWind 0)
  au_hush = {clock = 12.6, br = 3.1, ex = 0.04, amb = C(108, 102, 96), out = C(154, 146, 136), envS = 0.55, soft = 0.1, atmD = 0.3, atmC = C(214, 228, 248), atmDecay = C(160, 190, 232), haze = 1.7, glare = 0.25, off = 0.12,
    tint = C(255, 248, 240), sat = 0.02, con = 0.15, bloom = 0.5, bsize = 30, bthr = 1.25, rays = 0.07, cloud = {0.42, 0.62, C(255, 255, 255)}, stars = 0, lat = 40},
  -- after the drain: the same daylight, the world grey (in-engine), a neutral pale sky, contrast +0.2
  au_drain = {envS = 0.45, soft = 0.12, clock = 12.6, br = 3.0, ex = -0.06, amb = C(122, 122, 128), out = C(156, 156, 164), atmD = 0.3, atmC = C(228, 228, 232), atmDecay = C(196, 198, 204), haze = 1.4, glare = 0.05, off = 0.1,
    tint = C(246, 248, 255), sat = -0.12, con = 0.2, bloom = 0.4, bsize = 28, bthr = 1.4, rays = 0.0, cloud = {0.0, 0.0, C(240, 240, 240)}, stars = 0, lat = 40},
  -- the black noon (after the sky event, s933 on): the sun lower behind the black (long shadows), the light drained; silver back lights on the hero
  au_night = {envS = 0.45, soft = 0.35, clock = 16.0, br = 1.8, ex = -0.12, amb = C(100, 102, 122), out = C(124, 126, 150), atmD = 0.3, atmC = C(214, 218, 236), atmDecay = C(176, 182, 214), haze = 1.2, glare = 0.0, off = 0.1,
    bodies = false, tint = C(238, 242, 255), sat = -0.1, con = 0.2, bloom = 0.42, bsize = 28, bthr = 1.35, rays = 0.0, cloud = {0.0, 0.0, C(240, 240, 240)}, stars = 0, lat = 40},
  -- frame 0: au_night, brighter (brightness check: mean >= 85, black < 35 %)
  au_f0 = {envS = 0.45, soft = 0.3, clock = 16.0, br = 2.4, ex = 0.12, amb = C(118, 120, 140), out = C(150, 152, 172), atmD = 0.3, atmC = C(220, 224, 238), atmDecay = C(186, 192, 220), haze = 1.2, glare = 0.0, off = 0.1,
    bodies = false, tint = C(244, 247, 255), sat = -0.06, con = 0.18, bloom = 0.4, bsize = 28, bthr = 1.4, rays = 0.0, cloud = {0.0, 0.0, C(240, 240, 240)}, stars = 0, lat = 40},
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
  local a = eff("Atmosphere", "AUAtm"); a.Density = p.atmD; a.Color = p.atmC; a.Decay = p.atmDecay; a.Haze = p.haze; a.Glare = p.glare; a.Offset = p.off or 0
  local cc = eff("ColorCorrectionEffect", "AUCC"); cc.TintColor = p.tint; cc.Saturation = p.sat; cc.Contrast = p.con; cc.Enabled = true
  local b = eff("BloomEffect", "AUBloom"); b.Intensity = p.bloom; b.Size = p.bsize or 24; b.Threshold = p.bthr or 1.5
  local sr = eff("SunRaysEffect", "AURays"); sr.Intensity = p.rays or 0; sr.Spread = 0.6
  local sky = L:FindFirstChildOfClass("Sky"); if sky then sky.StarCount = p.stars or 0; sky.MoonAngularSize = p.moon or 11; sky.SunAngularSize = p.sun or 14; sky.CelestialBodiesShown = p.bodies ~= false end
  local cl = workspace.Terrain:FindFirstChildOfClass("Clouds"); if not cl then cl = Instance.new("Clouds"); cl.Parent = workspace.Terrain end
  cl.Cover = p.cloud[1]; cl.Density = p.cloud[2]; cl.Color = p.cloud[3]; cl.Enabled = p.cloud[1] > 0
  local dof = L:FindFirstChildOfClass("DepthOfFieldEffect"); if dof then dof.Enabled = p.dof ~= false; dof.FarIntensity = p.far or 0.1; dof.NearIntensity = p.near or 0; dof.FocusDistance = p.focus or 80; dof.InFocusRadius = p.focusR or 120 end
  K.curLight = name
end
function K.regLights(S)
  if S._auLights then return end; S._auLights = true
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
