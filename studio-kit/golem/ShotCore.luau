-- ReplicatedStorage.ShotCore (exported from SnailStudio.rbxl, 12-07 final: cinematic sky, shots 11/21/43 v2)
local L = game:GetService("Lighting")
local C = Color3.fromRGB
local S = {}
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
S.clamp = clamp
function S.sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
function S.lerp(a, b, x) return a + (b - a) * x end
function S.ease(x) x = clamp(x, 0, 1); return x * x * (3 - 2 * x) end
S.stage = workspace:WaitForChild("Stage")
function S.act(n) return S.stage:FindFirstChild(n) end
local joints = {neck = "Neck", ls = "LeftShoulder", rs = "RightShoulder", lh = "LeftHip", rh = "RightHip", waist = "Waist", le = "LeftElbow", re = "RightElbow", lk = "LeftKnee", rk = "RightKnee"}
local jcache = {}
local function joint(m, key)
  jcache[m] = jcache[m] or {}
  local j = jcache[m][key]
  if j == nil then
    j = false
    for _, d in ipairs(m:GetDescendants()) do
      if d.Name == joints[key] and (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) then j = d; break end
    end
    jcache[m][key] = j
  end
  return j or nil
end
function S.prep(m)
  local h = m:FindFirstChildOfClass("Humanoid")
  if h then local a = h:FindFirstChildOfClass("Animator"); if a then a:Destroy() end end
end
function S.pose(m, spec)
  for key, v in pairs(spec) do
    local j = joint(m, key)
    if j then j.Transform = CFrame.Angles(v[1] or 0, v[2] or 0, v[3] or 0) end
  end
end
function S.walk(m, t, amp, freq, extra)
  local s = math.sin(t * (freq or 8)) * (amp or 0.6)
  local spec = {lh = {s, 0, 0}, rh = {-s, 0, 0}, ls = {-s * 0.8, 0, 0}, rs = {s * 0.8, 0, 0}}
  if extra then for k, v in pairs(extra) do spec[k] = v end end
  S.pose(m, spec)
end
local faces = {
  neutral = {},
  open = {JawDrop = 0.75, MouthStretch = 0.3, UpperLipRaiser = 0.3},
  shout = {JawDrop = 1, MouthStretch = 0.6, UpperLipRaiser = 0.6, LowerLipDepressor = 0.6, BrowLowerer = 0.4},
  smile = {LeftLipCornerPuller = 0.9, RightLipCornerPuller = 0.9, LeftCheekRaiser = 0.4, RightCheekRaiser = 0.4},
  laugh = {JawDrop = 0.6, LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftEyeClosed = 0.7, RightEyeClosed = 0.7, LeftCheekRaiser = 0.8, RightCheekRaiser = 0.8},
  smug = {LeftLipCornerPuller = 0.8, RightLipCornerPuller = 0.2, LeftEyeClosed = 0.3, RightEyeClosed = 0.3, LeftBrowLowerer = 0.4},
  shock = {JawDrop = 1, LeftUpperLidRaiser = 1, RightUpperLidRaiser = 1, LeftBrowRaiser = 1, RightBrowRaiser = 1},
  angry = {BrowLowerer = 1, JawDrop = 0.5, LowerLipDepressor = 0.7, MouthStretch = 0.5},
  wise = {LeftLipCornerPuller = 0.5, RightLipCornerPuller = 0.5, LeftEyeClosed = 0.35, RightEyeClosed = 0.35},
  determined = {BrowLowerer = 0.5, LeftLipCornerPuller = 0.3, RightLipCornerPuller = 0.3},
  deadpan = {LeftEyeClosed = 0.45, RightEyeClosed = 0.45},
}
local fprops = {"JawDrop", "MouthStretch", "UpperLipRaiser", "LowerLipDepressor", "BrowLowerer", "LeftLipCornerPuller", "RightLipCornerPuller", "LeftCheekRaiser", "RightCheekRaiser", "LeftEyeClosed", "RightEyeClosed", "LeftBrowLowerer", "LeftUpperLidRaiser", "RightUpperLidRaiser", "LeftBrowRaiser", "RightBrowRaiser"}
function S.face(m, name)
  local h = m:FindFirstChild("Head"); if not h then return end
  local fc = h:FindFirstChildOfClass("FaceControls"); if not fc then return end
  local f = faces[name] or {}
  for _, p in ipairs(fprops) do pcall(function() fc[p] = f[p] or 0 end) end
end
function S.emit(name, n) local e = S.stage:FindFirstChild(name, true); if e then for _, d in ipairs(e:GetDescendants()) do if d:IsA("ParticleEmitter") then d:Emit(n) end end; if e:IsA("ParticleEmitter") then e:Emit(n) end end end
function S.rate(name, r) local e = S.stage:FindFirstChild(name, true); if e then for _, d in ipairs(e:GetDescendants()) do if d:IsA("ParticleEmitter") then d.Rate = r end end; if e:IsA("ParticleEmitter") then e.Rate = r end end end
S.presets = {
  golden = {ClockTime = 17.2, Brightness = 2.6, Exposure = 0.1, Ambient = C(64,50,40), Outdoor = C(130,105,90), AtmD = 0.33, AtmC = C(255,205,150), AtmDecay = C(205,120,80), Haze = 1.7, Glare = 0.7, Tint = C(255,238,220), Sat = 0.18, Con = 0.14, Bloom = 0.7, Diff = 1},
  sunset = {ClockTime = 17.75, Brightness = 2.2, Exposure = 0.2, Ambient = C(70,46,40), Outdoor = C(140,90,80), AtmD = 0.36, AtmC = C(255,170,110), AtmDecay = C(210,100,70), Haze = 2.2, Glare = 1, Tint = C(255,228,205), Sat = 0.22, Con = 0.16, Bloom = 0.8, Diff = 1},
  day = {ClockTime = 13.5, Brightness = 2.4, Exposure = 0, Ambient = C(70,70,78), Outdoor = C(128,128,135), AtmD = 0.28, AtmC = C(205,215,235), AtmDecay = C(130,150,180), Haze = 1, Glare = 0.2, Tint = C(255,250,245), Sat = 0.12, Con = 0.1, Bloom = 0.5, Diff = 1},
  dawn = {ClockTime = 6.6, Brightness = 1.8, Exposure = 0.25, Ambient = C(70,60,70), Outdoor = C(120,100,120), AtmD = 0.38, AtmC = C(255,190,170), AtmDecay = C(150,110,150), Haze = 2.2, Glare = 0.6, Tint = C(255,236,230), Sat = 0.12, Con = 0.12, Bloom = 0.6, Diff = 1},
  morning_in = {ClockTime = 8.2, Brightness = 2.6, Exposure = 0.35, Ambient = C(80,70,60), Outdoor = C(140,120,100), AtmD = 0.25, AtmC = C(255,230,190), AtmDecay = C(200,160,120), Haze = 1, Glare = 0.3, Tint = C(255,242,225), Sat = 0.12, Con = 0.1, Bloom = 0.6, Diff = 1},
  dusk_in = {ClockTime = 19.8, Brightness = 0.6, Exposure = 1.0, Ambient = C(95,70,55), Outdoor = C(90,75,85), AtmD = 0.3, AtmC = C(120,90,110), AtmDecay = C(60,40,60), Haze = 1, Glare = 0, Tint = C(255,225,200), Sat = 0.15, Con = 0.18, Bloom = 0.9, Diff = 0.5},
  night_hall = {ClockTime = 0.5, Brightness = 0, Exposure = 0.55, Ambient = C(26,24,32), Outdoor = C(30,34,56), AtmD = 0.35, AtmC = C(40,50,90), AtmDecay = C(10,14,30), Haze = 1.4, Glare = 0, Tint = C(240,236,255), Sat = 0.2, Con = 0.2, Bloom = 1.0, Diff = 0.3},
  night_blue = {ClockTime = 0.2, Brightness = 0, Exposure = 0.6, Ambient = C(14,20,40), Outdoor = C(30,46,90), AtmD = 0.4, AtmC = C(30,50,100), AtmDecay = C(8,14,34), Haze = 1.6, Glare = 0, Tint = C(225,235,255), Sat = 0.2, Con = 0.22, Bloom = 1.1, Diff = 0.2},
  storm = {ClockTime = 17.2, Brightness = 0.9, Exposure = 0, Ambient = C(40,40,52), Outdoor = C(70,74,90), AtmD = 0.45, AtmC = C(120,120,140), AtmDecay = C(60,60,80), Haze = 2.4, Glare = 0, Tint = C(225,230,245), Sat = 0.05, Con = 0.2, Bloom = 0.7, Diff = 0.6},
  surge = {ClockTime = 0.5, Brightness = 0.7, Exposure = 0.7, Ambient = C(36,48,92), Outdoor = C(44,64,126), AtmD = 0.38, AtmC = C(40,62,120), AtmDecay = C(6,10,26), Haze = 1.6, Glare = 0, Tint = C(235,240,255), Sat = 0.2, Con = 0.24, Bloom = 1.2, Diff = 0.15},
}
-- v2 cinematic sky (12-07): volumetric clouds, warm atmosphere, sun disk, night stars
do
  local P = S.presets
  P.golden.ClockTime = 17.4; P.golden.AtmD = 0.36; P.golden.AtmC = C(255,200,150); P.golden.AtmDecay = C(190,110,80); P.golden.Haze = 2.2; P.golden.Glare = 1.2
  P.sunset.ClockTime = 17.85; P.sunset.AtmD = 0.38; P.sunset.AtmC = C(255,170,110); P.sunset.AtmDecay = C(200,90,60); P.sunset.Haze = 2.6; P.sunset.Glare = 1.6
  P.day.ClockTime = 15.2; P.day.AtmC = C(215,220,235); P.day.Haze = 1.5; P.day.Glare = 0.5
  P.dawn.Haze = 2.3; P.dawn.Glare = 1.0
end
S.sky = {
  golden = {0.62, 0.75, C(255,236,214), 0}, sunset = {0.60, 0.80, C(255,205,175), 0}, day = {0.55, 0.70, C(255,255,255), 0},
  dawn = {0.58, 0.70, C(255,218,218), 0}, morning_in = {0.5, 0.7, C(255,245,235), 0}, storm = {0.90, 0.90, C(120,125,140), 0},
  surge = {0.45, 0.60, C(70,80,130), 3000}, night_blue = {0.35, 0.50, C(60,70,110), 3000}, night_hall = {0.35, 0.5, C(60,70,110), 3000},
  dusk_in = {0.5, 0.7, C(255,200,170), 0},
}
-- v2b: sun at +X (sunrise) with sunset colours, for shots that look down the +X avenue
S.presets.sunrise_gold = table.clone(S.presets.sunset); S.presets.sunrise_gold.ClockTime = 6.45
S.sky.sunrise_gold = {0.62, 0.80, C(255,205,175), 0}
function S.applySky(a, b, x)
  local cl = workspace.Terrain:FindFirstChildOfClass("Clouds")
  if not cl then cl = Instance.new("Clouds"); cl.Parent = workspace.Terrain end
  local A = S.sky[a] or S.sky.golden; local B = (b and S.sky[b]) or A; x = x or 0
  cl.Cover = S.lerp(A[1], B[1], x); cl.Density = S.lerp(A[2], B[2], x); cl.Color = A[3]:Lerp(B[3], x)
  local sky = L:FindFirstChildOfClass("Sky")
  if sky then sky.CelestialBodiesShown = true; sky.SunAngularSize = 14; sky.MoonAngularSize = 9; sky.StarCount = math.floor(S.lerp(A[4], B[4], x)) end
end
function S.light(name)
  local p = S.presets[name]; if not p then return end
  S.applySky(name)
  L.ClockTime = p.ClockTime; L.Brightness = p.Brightness; L.ExposureCompensation = p.Exposure; L.Ambient = p.Ambient; L.OutdoorAmbient = p.Outdoor; L.EnvironmentDiffuseScale = p.Diff; L.GeographicLatitude = 30
  local a = L:FindFirstChildOfClass("Atmosphere"); a.Density = p.AtmD; a.Color = p.AtmC; a.Decay = p.AtmDecay; a.Haze = p.Haze; a.Glare = p.Glare; a.Offset = 0
  local cc = L:FindFirstChildOfClass("ColorCorrectionEffect"); cc.TintColor = p.Tint; cc.Saturation = p.Sat; cc.Contrast = p.Con
  local b = L:FindFirstChildOfClass("BloomEffect"); b.Intensity = p.Bloom; b.Size = 30; b.Threshold = 0.9
  local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = (p.Brightness > 1) and 0.1 or 0 end
end
function S.lerpLight(a, b, x)
  S.applySky(a, b, x)
  local pa, pb = S.presets[a], S.presets[b]
  local function lc(c1, c2) return c1:Lerp(c2, x) end
  local ca, cb = pa.ClockTime, pb.ClockTime; if cb - ca < -12 then cb = cb + 24 elseif cb - ca > 12 then ca = ca + 24 end
  L.ClockTime = S.lerp(ca, cb, x) % 24; L.Brightness = S.lerp(pa.Brightness, pb.Brightness, x); L.ExposureCompensation = S.lerp(pa.Exposure, pb.Exposure, x)
  L.Ambient = lc(pa.Ambient, pb.Ambient); L.OutdoorAmbient = lc(pa.Outdoor, pb.Outdoor)
  local at = L:FindFirstChildOfClass("Atmosphere"); at.Density = S.lerp(pa.AtmD, pb.AtmD, x); at.Color = lc(pa.AtmC, pb.AtmC); at.Decay = lc(pa.AtmDecay, pb.AtmDecay); at.Haze = S.lerp(pa.Haze, pb.Haze, x)
  local cc = L:FindFirstChildOfClass("ColorCorrectionEffect"); cc.TintColor = lc(pa.Tint, pb.Tint)
end
function S.look(from, to) return CFrame.lookAt(from, to) end
local mcache = {}
function S.cj(m, name, cf)
  mcache[m] = mcache[m] or {}
  local j = mcache[m][name]
  if j == nil then
    j = false
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("Motor6D") and d.Name == name then j = d; break end end
    mcache[m][name] = j
  end
  if j then j.Transform = cf end
end
function S.creatureWalk(m, t, amp, freq)
  local a = math.sin(t * (freq or 9)) * (amp or 0.5)
  S.cj(m, "FrontL", CFrame.Angles(a, 0, 0)); S.cj(m, "HindR", CFrame.Angles(a, 0, 0))
  S.cj(m, "FrontR", CFrame.Angles(-a, 0, 0)); S.cj(m, "HindL", CFrame.Angles(-a, 0, 0))
  S.cj(m, "FrontLKnee", CFrame.Angles(math.max(0, -a) * 1.2, 0, 0)); S.cj(m, "FrontRKnee", CFrame.Angles(math.max(0, a) * 1.2, 0, 0))
end
function S.wings(m, open, flap)
  local f = flap or 0
  S.cj(m, "WingL", CFrame.Angles(0, 0, -(1 - open) * 1.25 + f) * CFrame.Angles(0, (1 - open) * 0.9, 0))
  S.cj(m, "WingR", CFrame.Angles(0, 0, (1 - open) * 1.25 - f) * CFrame.Angles(0, -(1 - open) * 0.9, 0))
end
function S.sit(m, extra)
  local spec = {lh = {-1.45, 0, 0.08}, rh = {-1.45, 0, -0.08}, lk = {1.35, 0, 0}, rk = {1.35, 0, 0}}
  if extra then for k, v in pairs(extra) do spec[k] = v end end
  S.pose(m, spec)
end
function S.shardsUpdate(folder, k)
  if not folder then return end
  for _, p in ipairs(folder:GetChildren()) do
    local o, d, sp = p:GetAttribute("Origin"), p:GetAttribute("Dir"), p:GetAttribute("Spin")
    if k <= 0 then p.Transparency = 1 else
      p.Transparency = math.clamp((k - 0.8) * 2, 0, 1)
      local pos = o + d * k + Vector3.new(0, -9 * k * k, 0)
      p.CFrame = CFrame.new(pos) * CFrame.Angles(sp.X * k, sp.Y * k, sp.Z * k)
    end
  end
end
-- === golem/hero additions (Claude, 12-07) ===
do
  local FK
  function S.hface(m, name)
    if not m or m:GetAttribute("HFace") == name then return end
    FK = FK or require(game:GetService("ReplicatedStorage"):WaitForChild("HeroFaceKit"))
    pcall(FK.set, m, name); m:SetAttribute("HFace", name)
  end
  function S.gpose(m, p) for name, v in pairs(p) do S.cj(m, name, CFrame.Angles(v[1] or 0, v[2] or 0, v[3] or 0)) end end
  local glow = {}
  -- golem awake level 0 (stone, asleep) .. 1 (gold eyes + gold fissures)
  function S.golemGlow(m, x, eyesOnly)
    local g = glow[m]
    if not g then
      g = {eyes = {}, fis = {}, lights = {}}
      for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("BasePart") and d.Material == Enum.Material.Neon then
          if d.Name:lower():find("eye") then table.insert(g.eyes, d) else table.insert(g.fis, d) end
        elseif d:IsA("PointLight") or d:IsA("SurfaceLight") or d:IsA("SpotLight") then table.insert(g.lights, {d, d.Brightness}) end
      end
      glow[m] = g
    end
    local key = x .. "/" .. tostring(eyesOnly)
    if g.x == key then return end; g.x = key
    local gold = Color3.fromRGB(255, 196, 70)
    for _, p in ipairs(g.eyes) do p.Color = Color3.fromRGB(58, 60, 58):Lerp(gold, x); p.Material = x > 0.04 and Enum.Material.Neon or Enum.Material.Slate end
    local fx = (type(eyesOnly) == "number") and eyesOnly or (eyesOnly and 0 or x)
    for _, p in ipairs(g.fis) do p.Color = Color3.fromRGB(96, 104, 98):Lerp(Color3.fromRGB(255, 160, 40), fx); p.Material = fx > 0.04 and Enum.Material.Neon or Enum.Material.Slate end
    for _, l in ipairs(g.lights) do l[1].Color = Color3.fromRGB(255, 180, 70); l[1].Brightness = l[2] * fx end
  end
end

return S
