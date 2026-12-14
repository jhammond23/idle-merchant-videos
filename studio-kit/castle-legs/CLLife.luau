-- ReplicatedStorage.CLLife (Claude, 12-13 v3 realism upgrade): how people move, faces, secondary motion, slow motion.
-- * Real R15 animation: Roblox's default walk / idle / cheer / point / laugh / wave, baked into ReplicatedStorage.CLAnims (tools_luau/bake_anims.luau)
--   and sampled at STORY (action) time, so they layer with our own poses, run in slow motion and work in Edit stills. Walk phase = distance.
-- * Weight: everyone breathes and shifts weight on their own phase; every move eases (L.ease, L.env) with a small anticipation and settle.
-- * Faces: the hero's live drawn face (CLFaces.F.live: lids, gaze, brows, a continuous mouth from CL_LipSync) with blinks every 3-5 s and
--   eye darts; the speaking house cast (king, reader, prince) on FaceControls with expressions, blinks, eye direction and lip sync.
-- * Secondary motion: hair and the hay stalk lag behind the head (springs in action time).
-- * Slow motion: L.slow(t, t0, k) maps story time to action time (the voice clock never changes; the action inside the shot slows).
local L = {}
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local CA = require(RS:WaitForChild("CLCast"):Clone())
local okF, AF = pcall(function() return require(RS:WaitForChild("CLFaces")) end)
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp, pi, abs, floor = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs, math.floor
local ID = CFrame.identity
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
L.sm, L.lerp = sm, lerp

-- ===== easing =====
-- an eased 0..1 with a small anticipation (dips back first) and a small settle (overshoots, comes back): how a person starts and stops
function L.ease(a, b, t, ant, set)
  local x = clamp((t - a) / (b - a), 0, 1)
  local e = x * x * (3 - 2 * x)
  ant = ant or 0.06; set = set or 0.05
  e = e - ant * sin(pi * clamp(x / 0.3, 0, 1)) * (1 - clamp(x / 0.3, 0, 1)) + set * sin(pi * clamp((x - 0.7) / 0.3, 0, 1))
  return e
end
-- an envelope: 0 before a, eases up to 1 over ra, holds, eases down over rb before b
function L.env(t, a, b, ra, rb) return sm(a, a + (ra or 0.25), t) * (1 - sm(b - (rb or 0.25), b, t)) end
-- deterministic noise in [-1, 1]
function L.n(x, s) return math.noise(x, (s or 0) * 1.37 + 0.31, 0.77) * 2 end

-- ===== baked animations =====
local ANIM = {}
function L.anim(name)
  local a = ANIM[name]; if a then return a end
  local f = RS:FindFirstChild("CLAnims"); local ms = f and f:FindFirstChild(name); if not ms then return nil end
  local ok, raw = pcall(require, ms); if not ok then return nil end
  local j = {}
  for jn, list in pairs(raw.j) do
    local ks = {}
    for i, k in ipairs(list) do ks[i] = {t = k[1], cf = CFrame.new(k[2], k[3], k[4], k[5], k[6], k[7], k[8]), st = k[9]} end
    table.sort(ks, function(x, y) return x.t < y.t end)
    j[jn] = ks
  end
  a = {len = raw.len, loop = raw.loop, j = j}
  ANIM[name] = a
  return a
end
local function ez(x, st) if st == 1 then return 0 elseif st == 2 then return x * x * (3 - 2 * x) end; return x end
-- joint CFrames of animation `name` at time tm (seconds into it); loop wraps, otherwise clamps
function L.sample(name, tm, loop)
  local a = L.anim(name); if not a then return {} end
  local len = a.len
  local lp = (loop ~= false) and a.loop
  if lp and len > 0 then tm = tm % len else tm = clamp(tm, 0, len) end
  local out = {}
  for jn, ks in pairs(a.j) do
    local n = #ks
    if n == 1 or tm <= ks[1].t then out[jn] = ks[1].cf
    elseif tm >= ks[n].t then
      if lp then local k0, k1 = ks[n], ks[1]; local span = len - k0.t + k1.t; out[jn] = k0.cf:Lerp(k1.cf, ez(span > 0 and (tm - k0.t) / span or 0, k0.st))
      else out[jn] = ks[n].cf end
    else
      local lo, hi = 1, n
      while hi - lo > 1 do local mid = (lo + hi) // 2; if ks[mid].t <= tm then lo = mid else hi = mid end end
      local k0, k1 = ks[lo], ks[lo + 1]
      out[jn] = k0.cf:Lerp(k1.cf, ez((tm - k0.t) / math.max(1e-4, k1.t - k0.t), k0.st))
    end
  end
  return out
end
function L.len(name) local a = L.anim(name); return a and a.len or 1 end
-- per-joint blends and layers (maps of joint name -> CFrame)
function L.blend(a, b, w)
  local out = {}
  for k, v in pairs(a) do out[k] = v:Lerp(b[k] or ID, w) end
  for k, v in pairs(b) do if not out[k] then out[k] = ID:Lerp(v, w) end end
  return out
end
function L.scale(a, s) local out = {}; for k, v in pairs(a) do out[k] = ID:Lerp(v, s) end; return out end
function L.mul(a, b)
  local out = {}; for k, v in pairs(a) do out[k] = v end
  for k, v in pairs(b) do out[k] = (out[k] or ID) * v end
  return out
end
function L.over(a, b, keys) local out = {}; for k, v in pairs(a) do out[k] = v end; for k, v in pairs(b) do if not keys or keys[k] then out[k] = v end end; return out end
-- a CA / H pose spec ({rs = {rx, ry, rz [, tx, ty, tz]}}) as joint CFrames
function L.spec(spec)
  local out = {}
  for k, v in pairs(spec or {}) do
    out[CA.J[k] or k] = (typeof(v) == "CFrame") and v or (CF(v[4] or 0, v[5] or 0, v[6] or 0) * ANG(v[1] or 0, v[2] or 0, v[3] or 0))
  end
  return out
end
local ARMS = {LeftShoulder = true, LeftElbow = true, LeftWrist = true, RightShoulder = true, RightElbow = true, RightWrist = true}
local LEGS = {LeftHip = true, LeftKnee = true, LeftAnkle = true, RightHip = true, RightKnee = true, RightAnkle = true, Root = true}
L.ARMS, L.LEGS = ARMS, LEGS
-- apply joint CFrames to a model (Play: Transform on the cached joints; Edit: CA.pose's forward kinematics)
local JC = setmetatable({}, {__mode = "k"})
function L.apply(m, cfs)
  if not m then return end
  if RunS:IsRunning() then
    local js = JC[m]
    if not js then js = {}; for _, d in ipairs(m:GetDescendants()) do if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then js[#js + 1] = d end end; JC[m] = js end
    for _, d in ipairs(js) do d.Transform = cfs[d.Name] or ID end
  else
    CA.pose(m, cfs)
  end
end

-- ===== bodies =====
-- breathing and weight shift (additive): each person on their own phase. amt 1 = standing calm; 0.4 = subtle
function L.breath(t, seed, amt)
  amt = amt or 1; seed = seed or 0
  local per = 3.4 + (seed * 0.37) % 1.4
  local b = sin(2 * pi * (t / per) + seed)
  local sway = L.n(t * 0.18, seed) * amt
  local sway2 = L.n(t * 0.11 + 4, seed) * amt
  return {
    Waist = ANG(rad(-0.9) * b * amt, rad(1.2) * sway2, rad(0.8) * sway),
    Neck = ANG(rad(0.7) * b * amt + rad(1.5) * L.n(t * 0.23 + 9, seed) * amt, rad(2.5) * L.n(t * 0.15 + 2, seed) * amt, rad(-0.8) * sway),
    Root = CF(0.04 * sway, 0.012 * b * amt, 0) * ANG(0, 0, rad(-1.1) * sway),
    LeftHip = ANG(0, 0, rad(1.1) * sway), RightHip = ANG(0, 0, rad(1.1) * sway),
    LeftShoulder = ANG(0, 0, rad(-0.6) * b * amt), RightShoulder = ANG(0, 0, rad(0.6) * b * amt),
  }
end
-- the hero's hands-in-pockets stroll: real R15 walk legs (phase = distance walked, so the planted foot never slides), the approved pockets
-- arms (Gate A costume pose, locked), hips and shoulders counter-rotating, a head that settles on each step.
-- dist = studs walked, v = ground speed (studs per second of ACTION time), ta = action time. Returns joint CFrames.
L.D_WALK = 6.47      -- studs per full cycle of the default walk at full amplitude (kid size, as the house Motion module)
function L.stroll(dist, v, ta, o)
  o = o or {}
  local cad = o.cad or 0.92                                  -- cycles per second for a lazy stroll
  local amp = clamp(v / (cad * L.D_WALK), 0, o.maxAmp or 0.62)
  local Dc = math.max(0.25, amp * L.D_WALK)
  local ph = dist / Dc + (o.phase or 0)
  local walk = L.sample("walk", ph * L.len("walk"))
  local idle = L.sample("idle", ta * 0.8 + (o.seed or 0))
  local legs = L.blend(L.scale(idle, 0.5), walk, clamp(amp / 0.62, 0, 1) * 0.9)
  local out = L.over({}, legs, LEGS)
  -- torso: counter-rotation and the step's weight (the waist turns against the hips, the head stays level and settles on each foot plant)
  local w = 2 * pi * ph
  local k = clamp(amp / 0.5, 0, 1)
  out.Waist = ANG(rad(-2.5) * k + rad(1.2) * cos(2 * w) * k, rad(-6) * sin(w) * k, rad(1.5) * sin(w) * k)
  out.Root = (out.Root or ID) * CF(0, -0.05 * k * (0.5 + 0.5 * cos(2 * w)), 0) * ANG(0, rad(4) * sin(w) * k, rad(-2.2) * sin(w) * k)
  out.Neck = ANG(rad(-1.5) * cos(2 * w - 0.6) * k, rad(5) * sin(w) * k, rad(-1.2) * sin(w) * k)
  -- arms: the approved pockets pose, with a small shoulder roll that follows the torso
  local arms = L.spec(o.arms or CA.POSES.pockets)
  for jn in pairs(ARMS) do out[jn] = arms[jn] or ID end
  out.LeftShoulder = out.LeftShoulder * ANG(rad(2.2) * sin(w) * k, 0, 0)
  out.RightShoulder = out.RightShoulder * ANG(rad(-2.2) * sin(w) * k, 0, 0)
  return out, ph
end
-- standing still with life: the given base pose (spec or joint CFrames) plus breathing and weight shift
function L.alive(base, t, seed, amt)
  local b = (base and next(base) and typeof(select(2, next(base))) ~= "CFrame") and L.spec(base) or (base or {})
  return L.mul(b, L.breath(t, seed, amt))
end

-- ===== faces =====
-- blinks every 3-5 s (seeded); returns 0..1 closure. A blink: close 0.06 s, hold 0.03, open 0.08.
function L.blink(t, seed)
  seed = seed or 0
  local rng = Random.new(floor(seed * 1000) + 17)
  local tb = -2 + rng:NextNumber(0, 3)
  while tb < t + 1 do
    local d = t - tb
    if d >= 0 and d < 0.17 then
      if d < 0.06 then return d / 0.06 elseif d < 0.09 then return 1 else return 1 - (d - 0.09) / 0.08 end
    end
    tb += rng:NextNumber(3.0, 5.0)
  end
  return 0
end
-- eye darts: the gaze holds, then jumps fast (0.05 s) to a new nearby target every 0.9-2.4 s. Returns gx, gy (-1..1)
function L.darts(t, seed, amt)
  seed = seed or 0; amt = amt or 1
  local rng = Random.new(floor(seed * 1000) + 91)
  local tb, gx, gy, px, py = -3, 0, 0, 0, 0
  while true do
    local nx = tb + rng:NextNumber(0.9, 2.4)
    if nx > t then break end
    px, py = gx, gy; gx = rng:NextNumber(-1, 1) * 0.7; gy = rng:NextNumber(-0.5, 0.4); tb = nx
  end
  local u = sm(tb, tb + 0.05, t)
  return lerp(px, gx, u) * amt, lerp(py, gy, u) * amt
end
-- lip sync from CL_LipSync (jaw / round / wide, 100 Hz) for `who` at story time t
local LSD
function L.lip(who, t)
  LSD = LSD or (RS:FindFirstChild("CL_LipSync") and require(RS.CL_LipSync)) or {}
  for _, w in ipairs(LSD) do
    if w.who == who and t >= w.t0 and t < w.t1 then
      local x = (t - w.t0) * 100; local i = floor(x); local f = x - i
      local function g(a) local v0, v1 = a[i + 1] or 0, a[i + 2] or 0; return (v0 + (v1 - v0) * f) / 99 end
      return g(w.jaw), g(w["round"]), g(w.wide), true
    end
  end
  return 0, 0, 0, false
end
-- the hero's live face. o = {t (story time), ta (action time for blinks/darts), talk = "Hero"|nil, silver, smirk 0..1, lid (base), look = Vector2
--   (gaze -1..1), lift, cock, seed, blink = false}
local HEADC = setmetatable({}, {__mode = "k"})
function L.heroFace(m, o)
  if not (m and okF and AF and AF.live) then return end
  local d = HEADC[m]
  if not d or not d.Parent then
    local fh = m:FindFirstChild("FaceHead"); d = fh and fh:FindFirstChild("face"); HEADC[m] = d
    if not d then pcall(CA.heroFace, m, "unbothered"); fh = m:FindFirstChild("FaceHead"); d = fh and fh:FindFirstChild("face"); HEADC[m] = d end
  end
  if not d then return end
  if RunS:IsRunning() and RunS:IsServer() then return end
  local ta = o.ta or o.t or 0
  local bl = (o.blink == false) and 0 or L.blink(ta, o.seed or 3.1)
  local dx, dy = L.darts(ta, (o.seed or 3.1) + 5, o.dart or 1)
  local lk = o.look or Vector2.zero
  local j, r, w, on = 0, 0, 0, false
  if o.talk then j, r, w, on = L.lip(o.talk, o.t) end
  local base = o.lid or 0.44
  local lid = lerp(base, 1, bl)
  local p = {lidL = lid + (o.lidD or 0), lidR = lid - (o.lidD or 0) * 0.5, gx = clamp((lk.X + dx * 0.35) * 9, -11, 11), gy = clamp((lk.Y + dy * 0.35) * 7, -8, 8),
    lift = o.lift or 0, cock = o.cock or 3, furrow = o.furrow or 0, j = on and clamp(j * 1.05 * (o.gain or 1), 0, 1) or (o.j or 0), r = on and r or 0, w = on and w or 0,
    s = o.smirk or 0, press = (on and j < 0.05) and 1 or (o.press or 0), silver = o.silver, mk = o.mk}
  AF.live(d, p)
  m:SetAttribute("LiveFace", true)
  return p.j
end
-- FaceControls cast (king, reader, prince): expression presets, blinks, eye direction toward a world point, lip sync
L.EXPR = {
  neutral = {},
  proud = {LeftLipCornerPuller = 0.45, RightLipCornerPuller = 0.45, LeftCheekRaiser = 0.3, RightCheekRaiser = 0.3, LeftOuterBrowRaiser = 0.4, RightOuterBrowRaiser = 0.4, LeftInnerBrowRaiser = 0.2, RightInnerBrowRaiser = 0.2},
  shout = {LeftInnerBrowRaiser = 0.6, RightInnerBrowRaiser = 0.6, LeftOuterBrowRaiser = 0.8, RightOuterBrowRaiser = 0.8, LeftEyeUpperLidRaiser = 0.5, RightEyeUpperLidRaiser = 0.5, LeftLipCornerPuller = 0.35, RightLipCornerPuller = 0.35, LeftCheekRaiser = 0.4, RightCheekRaiser = 0.4},
  shaken = {LeftInnerBrowRaiser = 0.75, RightInnerBrowRaiser = 0.75, Corrugator = 0.3, LeftLipStretcher = 0.35, RightLipStretcher = 0.35, LeftEyeUpperLidRaiser = 0.6, RightEyeUpperLidRaiser = 0.6, JawDrop = 0.12},
  bored = {LeftEyeClosed = 0.35, RightEyeClosed = 0.35, LeftLipCornerDown = 0.2, RightLipCornerDown = 0.2, LipPresser = 0.2},
  awe = {LeftEyeUpperLidRaiser = 0.8, RightEyeUpperLidRaiser = 0.8, LeftInnerBrowRaiser = 0.65, RightInnerBrowRaiser = 0.65, LeftOuterBrowRaiser = 0.55, RightOuterBrowRaiser = 0.55, JawDrop = 0.12},
  smug = {LeftLipCornerPuller = 0.6, RightLipCornerPuller = 0.25, LeftCheekRaiser = 0.25, LeftBrowLowerer = 0.25, RightBrowLowerer = 0.15, LeftEyeClosed = 0.2, RightEyeClosed = 0.2},
  unsure = {LeftInnerBrowRaiser = 0.5, RightInnerBrowRaiser = 0.5, Corrugator = 0.3, LipPresser = 0.35, LeftLipCornerDown = 0.2, RightLipCornerDown = 0.2},
  stunned = {JawDrop = 0.42, LeftEyeUpperLidRaiser = 0.9, RightEyeUpperLidRaiser = 0.9, LeftInnerBrowRaiser = 0.8, RightInnerBrowRaiser = 0.8, LeftOuterBrowRaiser = 0.7, RightOuterBrowRaiser = 0.7},
  laugh = {JawDrop = 0.35, LeftLipCornerPuller = 0.8, RightLipCornerPuller = 0.8, LeftCheekRaiser = 0.7, RightCheekRaiser = 0.7, LeftEyeClosed = 0.45, RightEyeClosed = 0.45},
  cheer = {JawDrop = 0.45, LeftLipCornerPuller = 0.7, RightLipCornerPuller = 0.7, LeftCheekRaiser = 0.5, RightCheekRaiser = 0.5, LeftOuterBrowRaiser = 0.6, RightOuterBrowRaiser = 0.6},
  gasp = {JawDrop = 0.38, Funneler = 0.3, LeftEyeUpperLidRaiser = 0.8, RightEyeUpperLidRaiser = 0.8, LeftInnerBrowRaiser = 0.6, RightInnerBrowRaiser = 0.6},
}
local FCPROPS = {"JawDrop", "Funneler", "Pucker", "LipsTogether", "LipPresser", "Corrugator", "LeftLipStretcher", "RightLipStretcher", "LeftUpperLipRaiser", "RightUpperLipRaiser",
  "LeftLowerLipDepressor", "RightLowerLipDepressor", "LeftLipCornerPuller", "RightLipCornerPuller", "LeftLipCornerDown", "RightLipCornerDown", "LeftCheekRaiser", "RightCheekRaiser",
  "LeftEyeClosed", "RightEyeClosed", "LeftEyeUpperLidRaiser", "RightEyeUpperLidRaiser", "LeftBrowLowerer", "RightBrowLowerer", "LeftInnerBrowRaiser", "RightInnerBrowRaiser",
  "LeftOuterBrowRaiser", "RightOuterBrowRaiser", "EyesLookLeft", "EyesLookRight", "EyesLookUp", "EyesLookDown"}
function L.fcFace(m, o)
  local h = m and m:FindFirstChild("Head"); local fc = h and h:FindFirstChildOfClass("FaceControls"); if not fc then return 0 end
  m:SetAttribute("Fc", nil)
  local v = {}
  -- expression: a mix of two presets (a -> b at x)
  local ea, eb = L.EXPR[o.expr or "neutral"] or {}, L.EXPR[o.expr2 or o.expr or "neutral"] or {}
  local x = o.x or 0
  for _, k in ipairs(FCPROPS) do v[k] = lerp(ea[k] or 0, eb[k] or 0, x) * (o.amt or 1) end
  -- blink and eye darts
  local ta = o.ta or o.t or 0
  local bl = (o.blink == false) and 0 or L.blink(ta, o.seed or 1)
  v.LeftEyeClosed = lerp(v.LeftEyeClosed, 1, bl); v.RightEyeClosed = lerp(v.RightEyeClosed, 1, bl)
  local gx, gy = 0, 0
  if o.lookAt then
    local lp = h.CFrame:PointToObjectSpace(o.lookAt)
    gx = clamp(math.atan2(lp.X, -lp.Z) / 0.6, -1, 1); gy = clamp(math.atan2(lp.Y, -lp.Z) / 0.5, -1, 1)
  end
  local dx, dy = L.darts(ta, (o.seed or 1) + 7, o.dart or 0.25)
  gx = clamp(gx + dx, -1, 1); gy = clamp(gy + dy * 0.6, -1, 1)
  v.EyesLookRight = math.max(0, gx); v.EyesLookLeft = math.max(0, -gx); v.EyesLookUp = math.max(0, gy); v.EyesLookDown = math.max(0, -gy)
  -- lip sync on top
  local j, r, w, on = 0, 0, 0, false
  if o.talk then j, r, w, on = L.lip(o.talk, o.t) end
  if on then
    local g = o.gain or 1
    v.JawDrop = math.min(o.jawMax or 0.5, math.max(v.JawDrop * 0.4, clamp(j * 0.95 * g, 0, 1))); v.Funneler = clamp(r * 0.8, 0, 1); v.Pucker = clamp(r * 0.35, 0, 1)
    v.LeftLipStretcher = math.max(v.LeftLipStretcher, w * 0.45); v.RightLipStretcher = math.max(v.RightLipStretcher, w * 0.45)
    v.LeftUpperLipRaiser = clamp(j * 0.4, 0, 1); v.RightUpperLipRaiser = clamp(j * 0.4, 0, 1)
    v.LeftLowerLipDepressor = clamp(j * 0.5, 0, 1); v.RightLowerLipDepressor = clamp(j * 0.5, 0, 1)
    v.LipsTogether = (j < 0.06) and 0.45 or 0
  end
  for k, val in pairs(v) do pcall(function() fc[k] = clamp(val, 0, 1) end) end
  return j
end

-- ===== the cast's live drawn faces (12-13 v3 Gate B): king, prince, reader, kids, guards and front-row townsfolk =====
-- the dynamic head is swapped for a head with the same live drawn face system as the hero (HeroFaceKit.prepareHead, client side), with real
-- eyes (whites, coloured iris, pupil, lids, gaze, blinks), brows that move and a mouth with an inside (teeth line, tongue tone), never black.
L.DFX = {
  neutral = {lid = 0.28}, smile = {lid = 0.32, sm = 0.45}, proud = {lid = 0.22, lift = 4, sm = 0.4}, shout = {lid = 0.05, lift = 10, sm = 0.15},
  shaken = {lid = 0.02, lift = 8, worry = 1, fr = 0.35}, bored = {lid = 0.55, lift = -2, fr = 0.15}, awe = {lid = 0.0, lift = 9, worry = 0.4, j = 0.12},
  smug = {lid = 0.4, s = 0.6, cock = 6, lift = 1}, unsure = {lid = 0.2, worry = 0.8, fr = 0.25, press = 0.5}, stunned = {lid = 0.0, lift = 12, j = 0.45, r = 0.3},
  laugh = {lid = 0.74, sm = 1, j = 0.8, w = 1, lift = 5}, bigLaugh = {lid = 1, sq = 1, sm = 1, j = 0.95, w = 1, lift = 8, mk = 1.95}, cheer = {lid = 0.25, sm = 0.7, j = 0.45, lift = 6}, gasp = {lid = 0.0, lift = 10, j = 0.38, r = 0.55, worry = 0.3},
  sure = {lid = 0.0, lift = 6, sm = 0.75, s = 0.35, cock = 4, j = 0.06}, rage = {lid = 0.06, lift = -3, furrow = 1, fr = 0.7, j = 0.38, w = 0.6, r = 0.1},
  grin = {lid = 0.35, sm = 0.9, s = 0.2}, open = {lid = 0.1, lift = 6, j = 0.3}, shock = {lid = 0.0, lift = 11, j = 0.4, r = 0.4, worry = 0.4}, whisper = {lid = 0.12, lift = 6, worry = 0.5},
}
L.FACEMAP = {smile = "smile", neutral = "neutral", laugh = "laugh", shock = "shock", open = "open", grin = "grin", sad = "unsure", angry = "rage", proud = "proud", happy = "smile", surprised = "gasp", scared = "shaken"}
L.STYLE = {
  King = {iris = {92, 112, 142}, browC = {236, 236, 240}, old = true}, Reader = {iris = {96, 122, 92}, browC = {204, 202, 200}, old = true},
  Prince = {iris = {70, 112, 172}, browC = {150, 110, 60}}, BakerSon = {iris = {96, 70, 46}, browC = {120, 84, 50}}, SmithDaughter = {iris = {62, 92, 70}, browC = {70, 44, 30}},
  SmallGirl = {iris = {112, 80, 50}, browC = {140, 96, 60}}, Guard = {iris = {80, 82, 92}, browC = {60, 44, 34}},
}
function L.castFace(m, o)
  if not (m and okF and AF and AF.live) then return end
  if RunS:IsRunning() and RunS:IsServer() then return end
  o = o or {}
  local d = HEADC[m]
  if not d or not d.Parent then
    local fh = m:FindFirstChild("FaceHead")
    if not fh then
      local okH, HF = pcall(function() return require(RS:WaitForChild("HeroFaceKit")) end)
      local hd = m:FindFirstChild("Head"); local lh = m:FindFirstChild("LeftHand") or m:FindFirstChild("RightHand")
      local skin = m:GetAttribute("Skin") or (lh and lh.Color) or (hd and hd.Color)
      if okH then pcall(HF.prepareHead, m, skin) end
      fh = m:FindFirstChild("FaceHead")
    end
    d = fh and fh:FindFirstChild("face"); HEADC[m] = d
  end
  if not d then return end
  local e = L.DFX[L.FACEMAP[o.expr or ""] or o.expr or "neutral"] or L.DFX.neutral
  local e2 = L.DFX[L.FACEMAP[o.expr2 or ""] or o.expr2 or ""] or e
  local x = o.x or 0
  local function g(k, dflt) return lerp(e[k] or dflt, e2[k] or dflt, x) end
  local ta = o.ta or o.t or 0
  local seed = o.seed or ((#m.Name * 1.7 + (m:GetAttribute("Idx") or 0) * 0.61) % 9)
  local bl = (o.blink == false) and 0 or L.blink(ta, seed)
  local gx, gy = 0, 0
  if o.lookAt then
    local hd = m:FindFirstChild("Head")
    if hd then local lp = hd.CFrame:PointToObjectSpace(o.lookAt); gx = clamp(math.atan2(lp.X, -lp.Z) / 0.6, -1, 1); gy = clamp(math.atan2(lp.Y, -lp.Z) / 0.5, -1, 1) end
  end
  local dx, dy = 0, 0
  if o.dart ~= 0 then dx, dy = L.darts(ta, seed + 5, o.dart or 0.5) end
  local j, r, w, on = 0, 0, 0, false
  if o.talk then j, r, w, on = L.lip(o.talk, o.t or ta) end
  local lid = lerp(g("lid", 0.28), 1, bl)
  local grey = m:GetAttribute("Grey") == true
  if not grey and (_G.CLDRAINR or 0) > 0 and _G.CLSQ and m:IsDescendantOf(workspace) and not m:GetAttribute("IsHero") then
    local pv = m:GetPivot().Position; grey = Vector3.new(pv.X - _G.CLSQ.X, 0, pv.Z - _G.CLSQ.Z).Magnitude < _G.CLDRAINR
  end
  local st = L.STYLE[m.Name] or (m.Name:match("^Guard") and L.STYLE.Guard) or {iris = {80 + floor(seed * 37) % 60, 66 + floor(seed * 23) % 40, 46}, browC = {86, 60, 42}}
  AF.live(d, {lidL = lid, lidR = lid, gx = clamp((gx + dx * 0.35) * 9, -11, 11), gy = clamp((-gy * 0.6 + dy * 0.35) * 7, -8, 8), lift = g("lift", 0), cock = g("cock", 2),
    furrow = g("furrow", 0), worry = g("worry", 0), j = on and clamp(math.max(j * 1.05 * (o.gain or 1), g("j", 0) * 0.5), 0, 1) or (o.j or g("j", 0)), r = on and r or g("r", 0),
    w = on and w or g("w", 0), s = g("s", 0), sm = g("sm", 0), fr = g("fr", 0), press = (on and j < 0.05) and 1 or g("press", 0),
    whites = true, iris = st.iris, browC = st.browC, old = st.old, sid = m.Name, grey = grey, mk = o.mk or g("mk", 1), sq = o.sq or g("sq", 0)})
  m:SetAttribute("LiveFace", true)
end

-- ===== secondary motion (springs in action time; stateful per model, reset on a jump) =====
local SEC = setmetatable({}, {__mode = "k"})
local function hairOf(m)
  for _, a in ipairs(m:GetChildren()) do
    if a:IsA("Accessory") and (a.AccessoryType == Enum.AccessoryType.Hair or a.Name:lower():find("hair")) then
      local hd = a:FindFirstChild("Handle"); local w = hd and hd:FindFirstChildWhichIsA("JointInstance")
      if w then return w end
    end
  end
end
-- hair and hay lag behind the head and bob with each step; wind adds a slow sway. dt = action-time step since the last call
function L.secondary(m, ta, o)
  if not m then return end
  o = o or {}
  local head = m:FindFirstChild("Head"); if not head then return end
  local s = SEC[m]
  local hc = head.CFrame
  if not s or not s.prev or abs(ta - s.ta) > 0.5 or ta < s.ta then
    s = {prev = hc, ta = ta, vx = 0, vz = 0, ox = 0, oz = 0}; SEC[m] = s
  end
  local dt = math.max(1e-4, ta - s.ta)
  -- head acceleration in head space drives the hair
  local dp = hc:VectorToObjectSpace(hc.Position - s.prev.Position) / dt
  local rx, ry, rz = (s.prev:ToObjectSpace(hc)):ToEulerAnglesXYZ()
  local tx = clamp(-dp.Z * 0.03 + rx / dt * 0.02, -0.25, 0.25)
  local tz = clamp(dp.X * 0.03 - ry / dt * 0.015, -0.25, 0.25)
  local k, c = 60, 9
  s.vx += ((tx - s.ox) * k - s.vx * c) * dt; s.ox += s.vx * dt
  s.vz += ((tz - s.oz) * k - s.vz * c) * dt; s.oz += s.vz * dt
  s.prev, s.ta = hc, ta
  local wind = o.wind or 0.4
  local wx = rad(2.2) * wind * L.n(ta * 0.7, 3); local wz = rad(1.6) * wind * L.n(ta * 0.9, 8)
  local hw = hairOf(m)
  if hw then
    local c0 = hw:GetAttribute("C00"); if not c0 then c0 = hw.C0; hw:SetAttribute("C00", c0) end
    hw.C0 = c0 * ANG(s.ox * 0.5 + wx, 0, s.oz * 0.5 + wz)
  end
  -- the hay stalk: bobs with the jaw (chew) and the step, lags behind turns
  local hay = m:FindFirstChild("Hay")
  if hay and o.hayBase then
    local chew = o.chew or 0
    hay:PivotTo(o.hayBase * ANG(rad(3) * sin(ta * 7.5) * chew + s.ox * 0.6 + rad(1.5) * (o.step or 0), s.oz * 0.6, 0))
  end
end

-- v4b: the hay stalk rides the jaw. j = the jaw value drawn this frame (0 = shut). The stalk's rest offset from the FaceHead is read once per
-- build (attribute HayLocal) and the stalk is re-pinned every frame: tip up and the mouth end down a hair as the jaw opens.
function L.hayJaw(m, j, k)
  local hay = m and m:FindFirstChild("Hay"); local fh = m and m:FindFirstChild("FaceHead")
  if not (hay and fh) then return end
  local loc = hay:GetAttribute("HayLocal")
  if typeof(loc) ~= "CFrame" then loc = fh.CFrame:ToObjectSpace(hay:GetPivot()); hay:SetAttribute("HayLocal", loc) end
  j = clamp(j or 0, 0, 1); k = k or 1
  hay:PivotTo(fh.CFrame * loc * CF(0, -0.05 * j * k, 0) * ANG(rad(16) * j * k, rad(-4) * j * k, 0))
end

-- ===== slow motion =====
-- action time inside a slow-motion shot: story t from t0 runs at factor k (0.3 = 30 % speed). Optional ramp: normal speed until tr, then
-- eases into k over rampLen (a "speed ramp" on a hard downbeat).
function L.slow(t, t0, k, tr, rampLen)
  if not tr then return t0 + (t - t0) * k end
  if t <= tr then return t end
  local rl = rampLen or 0.25
  local x = t - tr
  if x < rl then local u = x / rl; return tr + x * (1 - (1 - k) * u * 0.5) end
  return tr + rl * (1 - (1 - k) * 0.5) + (x - rl) * k
end
-- emitters inside a slowed shot: TimeScale = k / SLOW (SeqDirector already divides by SLOW); call every frame on a folder
function L.slowEmitters(root, k)
  local SLOW = workspace:GetAttribute("Slow") or 3
  for _, d in ipairs(root:GetDescendants()) do
    if d:IsA("ParticleEmitter") then d.TimeScale = k / SLOW end
  end
end

-- ===== crowd life =====
-- each townsperson: idle sampled on their own clock, breathing, heads turning to a target with the eyes leading (dart first, then the head),
-- and reactions (cheer / laugh / point / wave / gasp) that start late by 0.1-0.4 s (some later, some differently)
function L.person(m, i, t, mode, o)
  o = o or {}
  local seed = (m:GetAttribute("Seed") or i) * 1.37 + i * 0.11
  local rng = Random.new(i * 97 + 13)
  local delay = rng:NextNumber(0.1, 0.4) + ((i % 7 == 0) and 0.35 or 0)
  local ts = (o.start or 0) + delay
  local cfs = L.sample(((i % 3) == 0) and "idle2" or "idle", t * (0.85 + 0.3 * rng:NextNumber()) + seed * 3)
  local react = 0
  if mode and mode ~= "idle" then
    react = L.ease(ts, ts + 0.35, t, 0.12, 0.04)
    local name = mode
    if mode == "cheer" then name = ({"cheer", "cheer", "wave", "point", "cheer"})[i % 5 + 1] end
    if mode == "laugh" then name = "laugh" end
    if name ~= "gasp" then
      local g = L.sample(name, (t - ts) * (0.9 + 0.25 * rng:NextNumber()) + rng:NextNumber() * 0.5, true)
      cfs = L.blend(cfs, g, clamp(react, 0, 1))
    end
  end
  cfs = L.mul(cfs, L.breath(t, seed, 0.6))
  -- head toward the action: the head follows 0.15 s after the eyes
  if o.lookAt then
    local hrp = m:FindFirstChild("HumanoidRootPart")
    if hrp then
      local lp = hrp.CFrame:PointToObjectSpace(o.lookAt)
      local yaw = clamp(math.atan2(-lp.X, -lp.Z), -1.0, 1.0)
      local pitch = clamp(math.atan2(lp.Y - 2.5, V3(lp.X, 0, lp.Z).Magnitude), -0.5, 0.6)
      local u = L.ease(ts - 0.15, ts + 0.45, t, 0.05, 0.06)
      cfs.Neck = (cfs.Neck or ID) * ANG(pitch * 0.6 * u, yaw * 0.55 * u, 0)
      cfs.Waist = (cfs.Waist or ID) * ANG(0, yaw * 0.3 * u, 0)
    end
  end
  L.apply(m, cfs)
  return react, seed
end
return L
