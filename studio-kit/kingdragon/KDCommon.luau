-- ReplicatedStorage.KDCommon (Claude, 12-10): shared helpers for "THE KING SOLD MY DRAGON (FOR FIREWOOD)" (KDStage + ShotLib_KD1/KD2).
-- Keys 401-441 = script lines 1-41. Real voice timings (kd-voice-final.mp3, 103.75 s). Every shot fn runs on LOCAL seconds, so a retime = editing K.LS only.
local RS = game:GetService("ReplicatedStorage")
local K = {}
local C = Color3.fromRGB
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad = math.rad

-- line start times (final mp3). Shot n covers LS[n] .. LS[n+1]; line 1 starts at 0, the last shot ends at 103.75.
K.LS = {0.0, 3.378, 6.165, 7.767, 9.433, 12.828, 16.586, 18.653, 21.897, 24.274, 25.798, 28.676, 31.455, 33.524, 36.037, 36.816, 40.685, 44.69, 47.73, 51.411, 52.426, 54.125, 56.774, 57.8, 60.652, 62.177, 63.281, 66.665, 67.81, 70.632, 73.592, 76.63, 77.424, 79.516, 81.627, 84.466, 87.497, 91.032, 93.665, 97.081, 99.367, 103.75}
K.GO, K.SNAP, K.WHICH = 66.665, 67.81, 76.63

-- set origins (all far from the other worlds; StreamingEnabled is off). Each shot stages only its own set(s).
K.P = {
  bake = V3(40000, 0, 0), throne = V3(40600, 0, 0), frozen = V3(40600, 0, 500), window = V3(41200, 0, 0), harbor = V3(41800, 0, 0),
  cliff = V3(42400, 0, 0), field = V3(43000, 0, 0), basement = V3(43600, 0, 0), sky = V3(44200, 2400, 0), far = V3(44800, 0, 0), forge = V3(45400, 0, 0), stairs = V3(46000, 0, 0), cut = V3(47000, 0, 0), hb = V3(48000, 0, 0), st2 = V3(49000, 0, 0), fg2 = V3(50000, 0, 0), sky2 = V3(51000, 3000, 0), far2 = V3(52000, 0, 0),
}
K.FOCUS = V3(40000, 10, 0)

function K.hip(m) local hum = m:FindFirstChildOfClass("Humanoid"); m:SetAttribute("Hip", hum.HipHeight + m.HumanoidRootPart.Size.Y / 2); return m end

-- ===== lighting presets (registered into ShotCore, same field shape as the house presets) =====
function K.regLights(S)
  if S._kdLights then return end; S._kdLights = true
  local P, Sk = S.presets, S.sky
  local function add(name, p, sky) P[name] = p; Sk[name] = sky end
  add("kd_day", {ClockTime = 10.4, Brightness = 2.2, Exposure = -0.12, Ambient = C(95, 90, 90), Outdoor = C(150, 150, 155), AtmD = 0.22, AtmC = C(215, 225, 240), AtmDecay = C(150, 170, 200), Haze = 0.8, Glare = 0.2, Tint = C(255, 248, 238), Sat = 0.2, Con = 0.1, Bloom = 0.5, Diff = 1}, {0.45, 0.6, C(255, 255, 255), 0})
  add("kd_throne", {ClockTime = 13.7, Brightness = 2.4, Exposure = 0.1, Ambient = C(160, 152, 171), Outdoor = C(191, 180, 173), AtmD = 0.1, AtmC = C(220, 215, 225), AtmDecay = C(170, 150, 150), Haze = 0.4, Glare = 0, Tint = C(255, 244, 232), Sat = 0.2, Con = 0.1, Bloom = 0.6, Diff = 1}, {0.4, 0.5, C(255, 255, 255), 0})
  add("kd_frozen", {ClockTime = 13.7, Brightness = 1.2, Exposure = 0.0, Ambient = C(150, 165, 195), Outdoor = C(150, 170, 205), AtmD = 0.15, AtmC = C(190, 215, 245), AtmDecay = C(120, 150, 200), Haze = 0.5, Glare = 0, Tint = C(225, 238, 255), Sat = 0.0, Con = 0.16, Bloom = 0.03, Diff = 1}, {0.0, 0.1, C(215, 225, 240), 0})
  add("kd_basement", {ClockTime = 12.5, Brightness = 1.4, Exposure = 0.25, Ambient = C(175, 140, 118), Outdoor = C(140, 120, 105), AtmD = 0.15, AtmC = C(120, 70, 40), AtmDecay = C(90, 40, 20), Haze = 0.8, Glare = 0, Tint = C(255, 225, 200), Sat = 0.25, Con = 0.12, Bloom = 0.9, Diff = 1}, {0.0, 0.0, C(0, 0, 0), 0})
  add("kd_harbor_sunrise", {ClockTime = 7.4, Brightness = 3.2, Exposure = 0.15, Ambient = C(165, 150, 150), Outdoor = C(205, 180, 165), AtmD = 0.2, AtmC = C(225, 215, 200), AtmDecay = C(255, 205, 140), Haze = 0.5, Glare = 0.3, Tint = C(255, 244, 232), Sat = 0.25, Con = 0.12, Bloom = 0.6, Diff = 1}, {0.55, 0.7, C(255, 225, 200), 0})
  add("kd_cliff", {ClockTime = 15.6, Brightness = 2.8, Exposure = 0, Ambient = C(138, 145, 161), Outdoor = C(184, 197, 194), AtmD = 0.25, AtmC = C(200, 220, 235), AtmDecay = C(140, 170, 200), Haze = 1.0, Glare = 0.3, Tint = C(255, 250, 242), Sat = 0.22, Con = 0.1, Bloom = 0.5, Diff = 1}, {0.5, 0.65, C(255, 255, 255), 0})
  add("kd_sunfield", {ClockTime = 6.55, Brightness = 3.2, Exposure = 0.0, Ambient = C(110, 100, 90), Outdoor = C(180, 150, 120), AtmD = 0.3, AtmC = C(255, 210, 150), AtmDecay = C(230, 140, 80), Haze = 1.6, Glare = 2.0, Tint = C(255, 240, 215), Sat = 0.25, Con = 0.1, Bloom = 0.9, Diff = 1}, {0.2, 0.4, C(255, 235, 205), 0})
  add("kd_cloudsky", {ClockTime = 6.4, Brightness = 3.0, Exposure = 0.05, Ambient = C(125, 105, 110), Outdoor = C(185, 150, 140), AtmD = 0.1, AtmC = C(255, 205, 170), AtmDecay = C(240, 140, 90), Haze = 0.4, Glare = 0.8, Tint = C(255, 236, 218), Sat = 0.3, Con = 0.12, Bloom = 0.5, Diff = 1}, {0.05, 0.2, C(255, 225, 200), 0})
  add("kd_awe", {ClockTime = 10, Brightness = 3.2, Exposure = 0.1, Ambient = C(165, 170, 190), Outdoor = C(200, 195, 190), AtmD = 0.35, AtmC = C(150, 195, 255), AtmDecay = C(190, 220, 255), Haze = 1.2, Glare = 0, Tint = C(255, 242, 226), Sat = 0.32, Con = 0.12, Bloom = 0.22, Diff = 1}, {0.0, 0.1, C(255, 255, 255), 0})
  add("kd_dawn", {ClockTime = 6.3, Brightness = 3.4, Exposure = 0.1, Ambient = C(190, 160, 150), Outdoor = C(235, 195, 165), AtmD = 0.1, AtmC = C(255, 215, 175), AtmDecay = C(255, 170, 100), Haze = 0.3, Glare = 1.0, Tint = C(255, 238, 218), Sat = 0.35, Con = 0.12, Bloom = 0.55, Diff = 1}, {0.0, 0.1, C(255, 230, 200), 0})
  add("kd_window", {ClockTime = 11.5, Brightness = 2.8, Exposure = 0.12, Ambient = C(125, 115, 118), Outdoor = C(175, 170, 172), AtmD = 0.3, AtmC = C(225, 232, 245), AtmDecay = C(185, 200, 225), Haze = 1.6, Glare = 0.2, Tint = C(255, 246, 236), Sat = 0.2, Con = 0.1, Bloom = 0.5, Diff = 1}, {0.5, 0.65, C(255, 255, 255), 0})
  add("kd_forge", {ClockTime = 0.3, Brightness = 0.0, Exposure = 0.8, Ambient = C(105, 70, 55), Outdoor = C(70, 50, 45), AtmD = 0.15, AtmC = C(120, 70, 40), AtmDecay = C(90, 40, 20), Haze = 0.7, Glare = 0, Tint = C(255, 225, 200), Sat = 0.25, Con = 0.12, Bloom = 1.0, Diff = 1}, {0.0, 0.0, C(0, 0, 0), 0})
end

-- ===== lip sync for the in-scene spoken lines (KD_LipSync: Hero, King, Dragon). Patches Motion.lipAt so RS.LipSync is left alone =====
function K.patchLips()
  local M = require(RS:WaitForChild("Motion"))
  if M._kdLips then return end; M._kdLips = true
  local LS
  function M.lipAt(who, t)
    LS = LS or require(RS:WaitForChild("KD_LipSync"))
    for _, w in ipairs(LS) do
      if w.who == who and t >= w.t0 and t < w.t1 then
        local x = (t - w.t0) * 100; local i = math.floor(x); local f = x - i
        local function g(a) local v0, v1 = a[i + 1] or 0, a[i + 2] or 0; return (v0 + (v1 - v0) * f) / 99 end
        return g(w.jaw), g(w["round"]), g(w.wide), true
      end
    end
    return 0, 0, 0, false
  end
end

-- ===== stand-in dragon (blocking only: ~70 studs standing, 160-stud wingspan). Replace with Astra's EmberDragon =====
function K.standIn(parent, cf)
  local m = Instance.new("Model"); m.Name = "Dragon"
  local function p(n, sz, off, col, mat, shape)
    local x = Instance.new("Part"); x.Name = n; x.Size = sz; x.CFrame = cf * off; x.Color = col; x.Material = mat or Enum.Material.SmoothPlastic
    x.Anchored = true; x.CanCollide = false; x.CanQuery = false; x.CastShadow = false
    if shape then x.Shape = shape end; x.Parent = m; return x
  end
  local red, dk = C(190, 52, 28), C(70, 24, 20)
  p("Body", V3(34, 30, 52), CF(0, 24, 0), red, nil, Enum.PartType.Ball)
  p("Belly", V3(24, 18, 40), CF(0, 20, -6), C(255, 140, 40), Enum.Material.Neon, Enum.PartType.Ball)
  p("Neck", V3(12, 12, 34), CF(0, 44, -26) * ANG(rad(-40), 0, 0), red, nil, Enum.PartType.Ball)
  local h = p("Head", V3(18, 16, 26), CF(0, 62, -38), red, nil, Enum.PartType.Ball)
  p("EyeL", V3(3, 3, 3), CF(-5, 65, -46), C(255, 190, 40), Enum.Material.Neon, Enum.PartType.Ball)
  p("EyeR", V3(3, 3, 3), CF(5, 65, -46), C(255, 190, 40), Enum.Material.Neon, Enum.PartType.Ball)
  p("Tail", V3(8, 8, 60), CF(0, 8, 52) * ANG(rad(10), 0, 0), red, nil, Enum.PartType.Ball)
  for _, s in ipairs({-1, 1}) do
    p("Wing" .. s, V3(70, 1.2, 36), CF(s * 52, 44, 8) * ANG(0, 0, rad(-18 * s)), dk)
    p("Leg" .. s, V3(9, 22, 9), CF(s * 12, 8, -10), red)
  end
  m.Parent = parent; m.PrimaryPart = m:FindFirstChild("Body"); return m
end

-- ===== math / camera helpers =====
function K.look(a, b) return CFrame.lookAt(a, b) end
function K.bobbed(t, a) return V3(math.sin(t * 1.7) * a, math.sin(t * 2.3) * a * 0.6, 0) end

-- ===== shot factory + helpers (12-10 builder) =====
K.PAD = 0.5   -- head and tail around every shot; fn still gets the ORIGINAL local seconds (lt runs -PAD .. dur+PAD)
local RunSvc = game:GetService("RunService")
local function clampf(x, a, b) return math.max(a, math.min(b, x)) end
K.clamp = clampf
function K.sm(a, b, t) local x = clampf((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
function K.lerp(a, b, x) return a + (b - a) * x end
function K.eout(x) x = clampf(x, 0, 1); return 1 - (1 - x) ^ 2.6 end
function K.ein(x) x = clampf(x, 0, 1); return x ^ 2.2 end
-- mk(L, n, light, fn, opts): fn(lt, dur, S, t) -> camCF, V (portrait-vertical fov), shake
function K.mk(L, n, light, fn, o)
  o = o or {}
  local t0, t1 = K.LS[n - 400], K.LS[n - 399]
  L[n] = {t0 = t0 - ((n == 401) and 0 or K.PAD), t1 = t1 + K.PAD, light = light, settle = o.settle or 1.0, need = o.need, quick = o.quick,
    far = o.far, focusR = o.focusR,
    focus = o.focus and function(t, S) local d = o.focus; if type(d) == "function" then return d(t - t0, t1 - t0, S) end return d end or nil,
    init = function(S) pcall(function() workspace.Terrain.Decoration = false end)
      if _G.KD_LASTLIGHT ~= light then _G.KD_LASTLIGHT = light; if o.noprobe ~= true then task.wait(o.probe or 9) end end   -- the lighting probe lags ~8 s behind a new preset: let it settle before the take
      if o.init then o.init(S, t1 - t0, t0) end end,
    update = function(t, k, S) S.light(S._kdLt or light); local ca = workspace:GetAttribute("KDCAM"); if ca then local n = {}; for w in ca:gmatch("[%-%d%.]+") do n[#n + 1] = tonumber(w) end; return K.cam(V3(n[1], n[2], n[3]), V3(n[4], n[5], n[6])), n[7] or 60, 0.002 end; return fn(t - t0, t1 - t0, S, t) end}   -- re-apply the preset every frame: something resets the lighting mid-take
  return L[n]
end
-- joint override: Motion.over in play, plus a direct Transform in Edit (previews)
function K.over(m, spec)
  if not m then return end
  require(RS:WaitForChild("Motion")).over(m, spec)
  if not RunSvc:IsRunning() then require(RS:WaitForChild("ShotCore")).pose(m, spec) end
end
function K.sit(m, extra)
  local spec = {lh = {1.45, 0, 0.08}, rh = {1.45, 0, -0.08}, lk = {-1.4, 0, 0}, rk = {-1.4, 0, 0}}
  if extra then for k, v in pairs(extra) do spec[k] = v end end
  K.over(m, spec)
end
function K.face(m, name) require(RS:WaitForChild("ShotCore")).face(m, name) end
function K.stageActs(S, names) local t = {}; for _, n in ipairs(names) do t[#t + 1] = S.stage:FindFirstChild(n, true) end; return t end
-- camera: position + target with an optional yaw/pitch offset (radians) for whip pans
function K.cam(pos, target, yaw, pitch, roll)
  local cf = CFrame.lookAt(pos, target)
  if yaw or pitch or roll then cf = cf * CFrame.Angles(pitch or 0, yaw or 0, roll or 0) end
  return cf
end
-- atmosphere override (after S.light each frame): d = density, h = haze, off = offset (1 = the sky is fully the haze colour), col / decay = Color3
function K.atm(d, h, off, col, decay)
  local a = game:GetService("Lighting"):FindFirstChildOfClass("Atmosphere"); if not a then return end
  a.Density = d; a.Haze = h; a.Offset = off; if col then a.Color = col end; if decay then a.Decay = decay end
end
-- light switch inside a shot (once per change)
function K.lightOnce(S, name) if S._kdLt ~= name then S._kdLt = name end end
-- soft head/tail shake
function K.shk(lt, dur, base, peak, at, w) return (base or 0.002) + (peak or 0) * math.exp(-((lt - (at or 0)) / (w or 0.15)) ^ 2) end

return K
