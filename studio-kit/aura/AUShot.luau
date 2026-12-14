-- ReplicatedStorage.AUShot (Claude, 12-12): shared shot helpers for the ShotLib_AU* parts of "MY AURA BROKE THE STONE".
-- update(t) runs on story time; fn(lt, dur, S, t) gets LOCAL seconds. Client-side world state (the aura, the pillar, the dragon, the sky dome,
-- pebbles, doves, sparks) lives in workspace.AUClient and _G.AUW so it survives the director re-requiring the libs. Everything works in Edit for stills.
local H = {}
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local K = require(RS:WaitForChild("AUCommon"):Clone())
local CA = require(RS:WaitForChild("AUCast"):Clone())
local X = require(RS:WaitForChild("AUFX"):Clone())
local W = require(RS:WaitForChild("AUWorld"):Clone())
local okSC, SC = pcall(require, RS:WaitForChild("ShotCore")); if okSC then K.regLights(SC) end
H.K, H.CA, H.X, H.W, H.SC = K, CA, X, W, SC
local okLF, LF = pcall(function() return require(RS:FindFirstChild("AULife"):Clone()) end); H.LF = okLF and LF or nil   -- 12-13 v3 realism layer
local okLK, LKm = pcall(function() return require(RS:FindFirstChild("AULook"):Clone()) end); H.LK = okLK and LKm or nil
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, clamp, pi, abs = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs
local O = K.O.sq
H.O = O
local T = K.T
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function look(a, b) return CFrame.lookAt(a, b) end
H.sm, H.lerp, H.look = sm, lerp, look
local function running() return RunS:IsRunning() end
H.running = running
_G.AUW = _G.AUW or {}
local WS = _G.AUW
H.WS = WS

-- ===== lip sync (AU_LipSync: 100 Hz jaw/round/wide per in-scene line) =====
local LSD
function H.lipAt(who, t)
  LSD = LSD or (RS:FindFirstChild("AU_LipSync") and require(RS.AU_LipSync)) or {}
  for _, w in ipairs(LSD) do
    if w.who == who and t >= w.t0 and t < w.t1 then
      local x = (t - w.t0) * 100; local i = math.floor(x); local f = x - i
      local function g(a) local v0, v1 = a[i + 1] or 0, a[i + 2] or 0; return (v0 + (v1 - v0) * f) / 99 end
      return g(w.jaw), g(w["round"]), g(w.wide), true
    end
  end
  return 0, 0, 0, false
end

-- ===== posing =====
local JN = CA.J
local MOT = setmetatable({}, {__mode = "k"})
local function motors(m)
  local t = MOT[m]; if t then return t end
  t = {}
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then t[d.Name] = d end end
  MOT[m] = t; return t
end
function H.pose(m, spec)
  if not m then return end
  if running() then
    local mm = motors(m)
    local seen = {}
    -- 12-13 v3: nobody is a statue: principals breathe and shift weight on their own phase (not in the frozen hush 35.7-41.7)
    local br = nil
    local tt = _G.AUT
    if H.LF and tt and (H.PRINC[m.Name] or m:GetAttribute("IsHero")) and (m:GetAttribute("IsHero") or not (tt >= T.hush and tt < T.crack)) then br = H.LF.breath(tt, #m.Name * 1.31, 0.8) end
    for k, v in pairs(spec) do local n = JN[k] or k; local j = mm[n]; if j then j.Transform = ((typeof(v) == "CFrame") and v or (CF(v[4] or 0, v[5] or 0, v[6] or 0) * ANG(v[1] or 0, v[2] or 0, v[3] or 0))) * (br and br[n] or CF()); seen[n] = true end end
    for n, j in pairs(mm) do if not seen[n] then j.Transform = br and br[n] or CF() end end
  else
    CA.pose(m, spec)
  end
end
function H.mix(a, b, x, t, seed)
  local out = {}
  local keys = {}
  for k in pairs(a or {}) do keys[k] = true end; for k in pairs(b or {}) do keys[k] = true end
  for k in pairs(keys) do
    local va, vb = (a and a[k]) or {0, 0, 0}, (b and b[k]) or {0, 0, 0}
    out[k] = {lerp(va[1] or 0, vb[1] or 0, x), lerp(va[2] or 0, vb[2] or 0, x), lerp(va[3] or 0, vb[3] or 0, x),
      lerp(va[4] or 0, vb[4] or 0, x), lerp(va[5] or 0, vb[5] or 0, x), lerp(va[6] or 0, vb[6] or 0, x)}
  end
  if t then
    local br = sin(t * 2.4 + (seed or 0)) * 0.03
    out.neck = out.neck or {0, 0, 0}; out.neck = {out.neck[1] + br, out.neck[2], out.neck[3], out.neck[4], out.neck[5], out.neck[6]}
    out.waist = out.waist or {0, 0, 0}; out.waist = {out.waist[1] - br * 0.5, out.waist[2], out.waist[3], out.waist[4], out.waist[5], out.waist[6]}
  end
  return out
end
local P = CA.POSES
H.P = P
-- add (sum) pose specs
function H.add(a, b)
  local out = {}
  for k, v in pairs(a) do out[k] = {v[1] or 0, v[2] or 0, v[3] or 0, v[4] or 0, v[5] or 0, v[6] or 0} end
  for k, v in pairs(b or {}) do local o = out[k] or {0, 0, 0, 0, 0, 0}; out[k] = {o[1] + (v[1] or 0), o[2] + (v[2] or 0), o[3] + (v[3] or 0), (o[4] or 0) + (v[4] or 0), (o[5] or 0) + (v[5] or 0), (o[6] or 0) + (v[6] or 0)} end
  return out
end
-- a stroll cycle (hands in pockets): phase in cycles
function H.stroll(ph, amp)
  amp = amp or 1
  local w = sin(ph * 2 * pi)
  local lift = math.max(0, sin(ph * 2 * pi)) ; local lift2 = math.max(0, -sin(ph * 2 * pi))
  return {rh = {0.42 * w * amp, 0, 0.05}, lh = {-0.42 * w * amp, 0, -0.05}, rk = {-0.12 - 0.45 * lift2 * amp, 0, 0}, lk = {-0.12 - 0.45 * lift * amp, 0, 0},
    waist = {0.02, 0.06 * w * amp, 0}, neck = {-0.1, -0.04 * w * amp, -0.04}}
end
local HEROFACE = setmetatable({}, {__mode = "k"})
-- prewarm the hero's face images (EditableImages) before anything else uses the budget
do local okF, AF = pcall(function() return require(RS:WaitForChild("AUFaces")) end)
  if okF and AF and not RunS:IsServer() or (okF and AF and not RunS:IsRunning()) then for _, n in ipairs({"unbothered", "down", "blink", "smirk", "smirkTalk", "talk0", "talk1", "talk2", "talkO", "silver", "silverSmirk", "silverBlink", "silverTalk0", "silverTalk1", "silverTalk2", "silverTalkO"}) do pcall(AF.image, n) end end end
H.PRINC = {Prince = true, King = true, BakerSon = true, SmithDaughter = true, SmallGirl = true, Guard1 = true, Guard2 = true, Guard3 = true, Guard4 = true, Reader = true}
local HEROPRE = {unbothered = {lid = 0.44}, down = {lid = 0.62, look = Vector2.new(0, 0.9)}, blink = {lid = 1, blink = false}, smirk = {lid = 0.4, smirk = 0.6},
  smirkTalk = {lid = 0.45, smirk = 0.5, j = 0.25}, talk0 = {lid = 0.46}, talk1 = {lid = 0.46, j = 0.3}, talk2 = {lid = 0.46, j = 0.6}, talkO = {lid = 0.46, j = 0.4}}
function H.face(m, name)
  if not m then return end
  -- 12-13 v3: in the film (Play) every hero face and every principal's face is a live drawn face (blinks, darts, real eyes, mouth inside)
  if H.LF and running() then
    local tt = _G.AUT or 0
    if m:GetAttribute("IsHero") then
      local nm = tostring(name or "unbothered"):gsub("^silver", ""); nm = (nm == "") and "unbothered" or (nm:sub(1, 1):lower() .. nm:sub(2))
      local pr = HEROPRE[nm] or HEROPRE.unbothered
      HEROFACE[m] = "live"
      H.LF.heroFace(m, {t = tt, ta = tt, silver = m:GetAttribute("Silver") == true, lid = pr.lid, look = pr.look, smirk = pr.smirk, blink = pr.blink, j = pr.j})
      return
    elseif H.PRINC[m.Name] then
      local frozen = (tt >= T.hush and tt < T.crack)
      H.LF.castFace(m, {t = tt, ta = frozen and (m:GetAttribute("HushT") or 36) or tt, expr = name, blink = not frozen, dart = frozen and 0 or nil})
      return
    end
  end
  if m:GetAttribute("IsHero") and m:GetAttribute("Silver") then
    local map = {unbothered = "silver", smirk = "silverSmirk", blink = "silverBlink", down = "silver", talk0 = "silverTalk0", talk1 = "silverTalk1", talk2 = "silverTalk2", talkO = "silverTalkO", smirkTalk = "silverSmirk"}
    name = map[name] or name
  end
  if m:GetAttribute("IsHero") then
    if HEROFACE[m] ~= name then HEROFACE[m] = name; pcall(CA.heroFace, m, name) end
  elseif m:GetAttribute("Fc") ~= name then m:SetAttribute("Fc", name); if SC then pcall(SC.face, m, name) end end
end
function H.fc(m, props)
  if H.LF and running() and m then
    local jd = props.JawDrop or 0; local smv = math.max(props.LeftLipCornerPuller or 0, props.RightLipCornerPuller or 0)
    -- Gate B: a real laugh (smile + eyes squeezed + jaw) reads as a laugh, not a gasp: squeezed lids, wide smile, the jaw bouncing with it
    local ec = math.max(props.LeftEyeClosed or 0, props.RightEyeClosed or 0)
    if smv > 0.5 and ec > 0.4 then H.LF.castFace(m, {t = _G.AUT or 0, expr = "smile", expr2 = "laugh", x = clamp((jd - 0.2) / 0.7, 0.35, 1), blink = false}); return end
    H.LF.castFace(m, {t = _G.AUT or 0, expr = (smv > 0.3) and "smile" or "neutral", expr2 = (jd > 0.25) and "gasp" or "open", x = clamp(math.max(jd / 0.7, (props.LeftUpperLidRaiser or 0) * 0.6), 0, 1)})
    return
  end
  local h = m and m:FindFirstChild("Head"); local fc = h and h:FindFirstChildOfClass("FaceControls"); if not fc then return end
  m:SetAttribute("Fc", nil)
  for _, k in ipairs({"JawDrop", "MouthStretch", "UpperLipRaiser", "LowerLipDepressor", "BrowLowerer", "LeftLipCornerPuller", "RightLipCornerPuller", "LeftCheekRaiser", "RightCheekRaiser", "LeftEyeClosed", "RightEyeClosed", "LeftBrowLowerer", "LeftUpperLidRaiser", "RightUpperLidRaiser", "LeftBrowRaiser", "RightBrowRaiser", "Funneler", "LeftInnerBrowRaiser", "RightInnerBrowRaiser"}) do
    pcall(function() fc[k] = props[k] or 0 end)
  end
end
-- talking: the hero swaps AUFaces talk shapes; house cast drive FaceControls
function H.talk(m, t, who, base)
  local j, r, w, on = H.lipAt(who, t)
  if H.LF and running() then
    if m:GetAttribute("IsHero") then HEROFACE[m] = "live"; H.LF.heroFace(m, {t = t, ta = t, talk = who, silver = m:GetAttribute("Silver") == true, lid = 0.44}); return j end
    H.LF.castFace(m, {t = t, ta = t, talk = who, expr = (who == "King") and "proud" or "awe", expr2 = (who == "King") and "shout" or "whisper", x = on and 1 or 0, gain = (who == "King") and 0.95 or 1.0, mk = 1.45})   -- v4b: bigger lip shapes (were gain 0.8, mk 1)
    return j
  end
  if m:GetAttribute("IsHero") then
    local name = base or "unbothered"
    if on then if r > 0.45 and j > 0.2 then name = "talkO" elseif j > 0.42 then name = "talk2" elseif j > 0.12 then name = "talk1" else name = "talk0" end end
    H.face(m, name)
    return j
  end
  local p = {}
  for k, v in pairs(base or {}) do p[k] = v end
  p.JawDrop = clamp(j * 0.95, 0, 1); p.MouthStretch = clamp(w * 0.5, 0, 1); p.Funneler = clamp(r * 0.7, 0, 1); p.UpperLipRaiser = clamp(j * 0.4, 0, 1)
  H.fc(m, p)
  return j
end
function H.act(S, n) return S.stage:FindFirstChild(n) end
function H.place(m, pos, faceTo, tilt) if m then CA.place(m, pos, faceTo, tilt) end end
function H.hold(m, hand, prop, off)
  if not (m and prop) then return end
  local h = m:FindFirstChild(hand); if not h then return end
  prop:PivotTo(h.CFrame * (off or CF()))
end
function H.hide(model, on)
  if not model then return end
  for _, d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = on and 1 or 0 end end
end
function H.knob(i, d)
  local a = workspace:GetAttribute("AUK"); if not a or a == "" then return d end
  local q = {}; for w in a:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end
  return q[i] or d
end

-- ===== the hero's path (story time) =====
-- he leans at the stable door (21.7-24.4), strolls up the crowd lane (24.4-26.7), climbs to the stone (26.7-27.3), stands there to 34.7,
-- walks off down the steps and on through the square, slowly, to his stop (79.05-80.3), facing south
H.PATH = {
  {21.673, V3(-43.8, 0, 43.2)}, {24.355, V3(-43.8, 0, 43.2)}, {25.4, V3(-30, 0, 33)}, {26.3, V3(-14, 0, 22)}, {26.9, V3(-3, 0, 15.5)}, {27.4, V3(-0.2, 2.7, 3.45)},
  {34.709, V3(-0.2, 2.7, 3.45)}, {35.717, V3(0.8, 0, 15.6)}, {39.006, V3(2.4, 0, 21.5)}, {45.3, V3(5.2, 0, 26.5)}, {52.5, V3(7.6, 0, 31.0)},
  {60.4, V3(8.6, 0, 36.2)}, {69.3, V3(7.6, 0, 41.6)}, {80.3, V3(5.0, 0, 48.6)}, {200, V3(5.0, 0, 48.6)},
}
function H.heroAt(t)
  local L = H.PATH
  for i = 1, #L - 1 do
    local a, b = L[i], L[i + 1]
    if t <= b[1] then
      local u = clamp((t - a[1]) / (b[1] - a[1]), 0, 1)
      -- Catmull-Rom through the neighbours for a smooth curve
      local p0 = (L[i - 1] or a)[2]; local p3 = (L[i + 2] or b)[2]
      local u2, u3 = u * u, u * u * u
      local p = 0.5 * ((2 * a[2]) + (-p0 + b[2]) * u + (2 * p0 - 5 * a[2] + 4 * b[2] - p3) * u2 + (-p0 + 3 * a[2] - 3 * b[2] + p3) * u3)
      return O + p, (b[2] - a[2]).Magnitude / math.max(0.01, b[1] - a[1])
    end
  end
  return O + L[#L][2], 0
end
function H.heroDir(t)
  local a = H.heroAt(t - 0.25); local b = H.heroAt(t + 0.25)
  local d = V3(b.X - a.X, 0, b.Z - a.Z)
  if d.Magnitude < 0.05 then
    if t > 79 then return V3(0, 0, 1) end
    if t >= 27.4 and t < 34.7 then return V3(0, 0, -1) end
    return V3(0.6, 0, -0.8).Unit
  end
  return d.Unit
end

-- ===== aura state on story time =====
function H.aura(t)
  local s = {}
  s.eyes = clamp((t - T.eyes) / 0.12, 0, 1)
  s.rim = sm(T.drain, T.drain1, t)
  s.drainR = (t < T.drain) and 0 or ((t >= T.drain1) and 3000 or (t - T.drain) / (T.drain1 - T.drain) * 140)
  s.sky = sm(T.sky, T.sky + 1.0, t)
  s.stars = (t >= T.stars) and 1 or 0
  s.pool = 7 * sm(T.pool0, T.pool1, t)
  s.pebbles = clamp((t - 45.3) / 1.2, 0, 1)
  s.seam = (t < T.hairline) and 0 or clamp((t - T.hairline) / 1.0, 0, 0.42)
  s.split = sm(T.crack, T.crack + 0.45, t)
  s.slow = (t >= T.slow0 and t < T.slow1)
  return s
end
-- the prince's pillar on story time: returns opts for X.pillarSet
function H.pillarAt(t, heroPos)
  local o = {height = 60, bend = 0, fan = 0, bright = 0, sat = 1}
  if t < T.blazed then return o end
  o.bright = sm(T.blazed, T.blazed + 0.35, t)
  o.fan = sm(T.blazed + 0.05, T.blazed + 0.55, t)
  o.height = 60 * (0.35 + 0.65 * sm(T.blazed, T.blazed + 0.4, t))
  if t >= T.drain then o.sat = lerp(1, 0.6, sm(T.drain, T.drain1, t)) end
  -- the flicker: two eased dips to 35 %
  for _, f in ipairs({T.flick1, T.flick2}) do local x = (t - f) / 0.27; if x > 0 and x < 1 then o.bright = o.bright * (1 - 0.65 * sin(x * pi)) end end
  if t >= T.flick1 then o.fanBright = lerp(1, 0.55, sm(T.flick1, T.flick2 + 0.3, t)) end
  -- the bend and bow
  -- V4 (Astra item 8): it leans quickly, then the tip SLOWS as it dips below his eyes and settles at his boots on "bowed" (ease-out)
  local xb = clamp((t - T.bend0) / (T.bow - T.bend0), 0, 1)
  o.bend = (1 - (1 - xb) ^ 2.6) * sm(0, 0.12, xb) + (1 - sm(0, 0.12, xb)) * xb * xb
  o.fan = o.fan * (1 - sm(T.bend0, T.bend0 + 1.2, t))
  if t >= T.bow then o.bright = o.bright * lerp(1, 0.3, sm(T.bow, T.bow + 0.4, t)) end
  o.target = heroPos
  return o
end
H.PRINCE = O + V3(6.6, 0.9, 12.4)    -- where he stands from s912 on (first step, south-east), facing the square

-- ===== client-side world state =====
function H.ensure(name, build)
  local v = WS[name]
  if v and (v.F or v.p or v.P or v.Model or v.anchor) then
    local inst = v.F or v.p or v.P or (v.Model) or v.anchor
    if inst and inst.Parent then return v end
  end
  WS[name] = build(X.sub(name))
  return WS[name]
end
function H.pillar() return H.ensure("Pillar", function(f) return X.pillar(f) end) end
function H.starfall() return H.ensure("Starfall", function(f) return X.starfall(f) end) end
function H.pool() return H.ensure("Pool", function(f) return X.pool(f) end) end
function H.sky() return H.ensure("Sky", function(f) return X.skyDome(f) end) end
function H.goldStar() local g = WS.GoldStar; if g and g.Parent then return g end; WS.GoldStar = X.goldStar(X.sub("GoldStar")); return WS.GoldStar end
function H.pebbles() return H.ensure("Pebbles", function(f) return X.pebbles(f, O + V3(5, 0, 28), 24, 230, 4) end) end
function H.boom() return H.ensure("Boom", function(f) return X.boom(f) end) end
-- a soft neutral key light on a grey face (the prince after the drain): keeps him grey, makes his face read
function H.key(m, a, col)
  local hd = m and m:FindFirstChild("Head"); if not hd then return end
  local at = hd:FindFirstChild("AUKey")
  if not at then
    at = Instance.new("Attachment"); at.Name = "AUKey"; at.Position = V3(0.6, 0.5, -2.2); at.Parent = hd
    local l = Instance.new("PointLight"); l.Name = "Key"; l.Range = 5.5; l.Shadows = false; l.Parent = at
    local r = Instance.new("Attachment"); r.Name = "AURim"; r.Position = V3(-1.2, 1.4, 1.6); r.Parent = hd
    local l2 = Instance.new("PointLight"); l2.Name = "Rim"; l2.Range = 4; l2.Shadows = false; l2.Parent = r
  end
  local l = at:FindFirstChild("Key"); l.Brightness = 0.6 * a; l.Color = col or C(246, 246, 255); l.Enabled = a > 0.01
  local r = hd:FindFirstChild("AURim"); local l2 = r and r:FindFirstChild("Rim"); if l2 then l2.Brightness = 0.7 * a; l2.Color = C(214, 222, 255); l2.Enabled = a > 0.01 end
end
function H.hideClient(name, on) local f = X.folder():FindFirstChild(name); if f then H.hide(f, on) end end

-- the hero's aura applied for story time t (m = the hero model)
function H.heroAura(S, m, t, o)
  o = o or {}
  WS.auraTouched = true
  local st = o.storyT or t
  local a = H.aura(st)
  local hrp = m and m:FindFirstChild("HumanoidRootPart")
  local feet = hrp and V3(hrp.Position.X, 0, hrp.Position.Z) or O
  -- eyes (silver irises drawn on the face + billboard glow, core, glint and soft smoke ribbons)
  if m then
    local eh = S._eyes; if not (eh and eh.F and eh.F.Parent) then eh = X.eyes(m); S._eyes = eh end
    local eon = o.eyes or a.eyes
    if (eon > 0.5) ~= (m:GetAttribute("Silver") == true) then m:SetAttribute("Silver", eon > 0.5 or nil); HEROFACE[m] = nil end
    X.eyesSet(eh, eon, {t = st, len = o.trailLen or (a.slow and 3.4 or 2.4), life = o.life or (a.slow and 0.9 or 0.5), drift = o.drift, flow = o.flow, curl = o.curl, wisp = 1, ts = a.slow and 0.4 or 1, wscale = o.wscale, glint = o.glint, gs = o.gs, gop = o.gop, topa = o.topa, light = o.light})
    -- the rim Highlight draws a stray outline of his boots inside the night pool: no rim once the pool is there
    local rimA = o.rim or a.rim
    if (o.pool or a.pool or 0) > 1 then rimA = 0 end
    X.rim(m, rimA)
    X.backLight(X.sub("Lights"), m, (o.rim or a.rim))
  end
  -- the starfall (deterministic), the gold star, the pool
  local sf = H.starfall()
  local centreAt = o.centreAt or function(tb) return H.heroAt(T.stars + tb) end
  local tau = (o.stars == 0) and 0 or (o.starTau or (st - T.stars))
  if (o.stars or a.stars) <= 0 then tau = 0 end
  X.starfallSet(sf, centreAt, tau, {mult = o.starMult or 1, radius = o.starR or 9, t = st, bigOn = 1})
  local pool = H.pool()
  local pr = o.pool or a.pool
  local lag = o.poolAt or feet
  X.poolSet(pool, lag, pr, {t = st, cam = o.cam or workspace.CurrentCamera.CFrame.Position, eyes = (o.eyes or a.eyes)})
  local gs = H.goldStar()
  if (o.gold ~= false) and st >= T.stars then
    local u = sm(T.stars + 0.8, T.pool0, st)
    local hrp2 = m and m:FindFirstChild("HumanoidRootPart")
    local land = feet + V3(0, 0.78, 0) + (hrp2 and (-hrp2.CFrame.RightVector * 1.5 + hrp2.CFrame.LookVector * 0.4) or V3(-1.4, 0, 0))
    gs.CFrame = CF((feet + V3(-6, 16, -3)):Lerp(land, u) + V3(0, 0.12 * sin(st * 2), 0))
    gs.Transparency = 0
  else gs.CFrame = CF(0, -500, 0) end
  local pb = H.pebbles()
  X.pebblesSet(pb, o.pebbles or a.pebbles, st, feet, o.cam or workspace.CurrentCamera.CFrame.Position)
  return a
end

-- ===== the crowd (persistent world crowd in workspace.AU.Crowd) =====
local CROWD
local function crowdList()
  if CROWD and #CROWD > 0 and CROWD[1].Parent then return CROWD end
  CROWD = {}
  local f = workspace:FindFirstChild("AU") and workspace.AU:FindFirstChild("Crowd")
  if f then for _, m in ipairs(f:GetChildren()) do if m:IsA("Model") then CROWD[#CROWD + 1] = m end end end
  return CROWD
end
H.crowdList = crowdList
-- mode: "idle" (festive chatter), "cheer", "laugh", "hush" (frozen mid-laugh), "gasp" (hands to mouths, after the crack), "back" (backing away, u 0..1)
local function crowdPose(m, i, t, mode, u)
  local ph = (m:GetAttribute("Seed") or i) * 1.7
  local b = sin(t * 9 + ph)
  if mode == "cheer" then
    return (i % 3 == 0) and H.mix(P.cheer, P.cheer, 0, t, ph) or ((i % 3 == 1) and {neck = {0.3, 0, 0}, rs = {2.6 + 0.25 * b, 0, 0.3}, ls = {2.6 - 0.25 * b, 0, -0.3}} or H.mix(P.clap, P.wave, 0.5 + 0.5 * b, t, ph)), "laugh"
  elseif mode == "laugh" or mode == "hush" then
    local tt = (mode == "hush") and (m:GetAttribute("HushT") or 36) or t
    local bb = sin(tt * 13 + ph)
    local spec = (i % 3 == 0) and {waist = {-0.3 + 0.08 * bb, 0, 0}, neck = {0.1, 0, 0}, rs = {0.6, 0, 0.3}, re = {1.2, 0, 0}, ls = {0.6, 0, -0.3}, le = {1.2, 0, 0}}
      or ((i % 3 == 1) and {rs = {1.5, 0, 0.05}, re = {0.05, 0, 0}, neck = {0.3 + 0.08 * bb, 0, 0}, waist = {0.12, 0, 0}, ls = {0.35, 0, -0.5}, le = {1.4, 0, 0}}
      or {waist = {0.1 + 0.12 * bb, 0, 0}, neck = {0.3 + 0.1 * sin(tt * 13 + ph + 1), 0, 0}, ls = {0.5, 0, -0.4}, rs = {0.5, 0, 0.4}, le = {1.5, 0, 0}, re = {1.5, 0, 0}})
    return spec, "laugh"
  elseif mode == "gasp" then
    return (i % 2 == 0) and P.handsMouth or P.gasp, (i % 2 == 0) and "shock" or "open"
  elseif mode == "back" then
    return H.mix(P.gasp, P.backAway, u or 1, t, ph), "shock"
  end
  return H.mix(P.stand, (i % 3 == 0) and P.clap or ((i % 3 == 1) and P.arms or P.point), 0.5 + 0.5 * sin(t * 1.1 + ph), t, ph), (i % 2 == 0) and "smile" or "neutral"
end
-- face the crowd toward a point (or their own Look), pose for mode; o.back = push-back distance away from o.from
local CROWDEXPR = {idle = "smile", cheer = "cheer", laugh = "laugh", hush = "laugh", gasp = "gasp", back = "shaken"}
-- front-row townsfolk (near the lens: about a fifth of the frame height or more) get live drawn faces; the far crowd stays simple
function H.frontFaces(t, mode, o)
  if not (H.LF and running()) then return end
  local cam = workspace.CurrentCamera.CFrame.Position
  local R = (o and o.faceR) or 15
  for i, m in ipairs(crowdList()) do
    if not m:GetAttribute("Hidden") and not m:GetAttribute("CamHidden") then
      local hd = m:FindFirstChild("Head")
      if hd and (hd.Position - cam).Magnitude < R then
        local frozen = (mode == "hush")
        H.LF.castFace(m, {t = t, ta = frozen and (m:GetAttribute("HushT") or 36) or t, expr = (mode == "idle" and i % 2 == 1) and "neutral" or CROWDEXPR[mode or "idle"], blink = not frozen, dart = frozen and 0 or 0.5, lookAt = o and o.lookAt, seed = i * 0.73})
      end
    end
  end
end
function H.crowd(t, mode, o)
  o = o or {}
  -- 12-13 v3: real animation for the festive crowd (idle / cheer / laugh), staggered; the posed modes breathe; front-row faces live
  if H.LF and running() and (mode == "idle" or mode == "cheer" or mode == "laugh") and not o.noLife then
    H.crowdLife(t, mode, {at = o.at, lookAt = o.lookAt or o.at, start = o.start or ((mode == "cheer") and T.kingLine + 1.6 or ((mode == "laugh") and 29.64 or nil)), fc = (mode == "laugh") and "laugh" or nil, faceR = o.faceR})
    return
  end
  for i, m in ipairs(crowdList()) do
    if not m:GetAttribute("Hidden") then
      local uu = o.u
      if o.uFn and o.from then local b0 = m:GetAttribute("Base"); if b0 then uu = o.uFn(V3(b0.X - o.from.X, 0, b0.Z - o.from.Z).Magnitude) end end   -- V4: per-person pose progress
      local spec, fc = crowdPose(m, i, t, mode, uu)
      local base = m:GetAttribute("Base"); local lk = m:GetAttribute("Look")
      local pos = base
      if o.back and o.from then local d = V3(base.X - o.from.X, 0, base.Z - o.from.Z); if d.Magnitude > 0.1 then pos = base + d.Unit * (o.backFn and o.backFn(d.Magnitude) or o.back) * clamp(1 - (d.Magnitude - 10) / 50, 0.3, 1) end end   -- V4: o.backFn(dist) = per-person amount (nearest first)
      local face = o.at or lk
      if (pos - (m:GetAttribute("Last") or V3(1e9, 0, 0))).Magnitude > 0.01 or face ~= m:GetAttribute("LastF") then CA.place(m, pos, face); m:SetAttribute("Last", pos); m:SetAttribute("LastF", face) end
      if H.LF and running() and mode ~= "hush" then H.LF.apply(m, H.LF.mul(H.LF.spec(spec), H.LF.breath(t, i * 0.77, 0.7))) else H.pose(m, spec) end
      H.face(m, fc)
    end
  end
  H.frontFaces(t, mode, o)
end
function H.hideNear(p, r)
  for _, m in ipairs(crowdList()) do
    local b = m:GetAttribute("Base")
    local on = b and (V3(b.X, 0, b.Z) - V3(p.X, 0, p.Z)).Magnitude < r
    if on ~= (m:GetAttribute("Hidden") or false) then m:SetAttribute("Hidden", on or nil); H.hide(m, on) end
  end
end
-- V4: hide every townsperson within r of ANY of the points (keeps sightlines clear); the rest are shown
function H.hideNearAny(pts, r)
  for _, m in ipairs(crowdList()) do
    local b = m:GetAttribute("Base"); local on = false
    if b then for _, p in ipairs(pts) do if (V3(b.X, 0, b.Z) - V3(p.X, 0, p.Z)).Magnitude < r then on = true; break end end end
    if on ~= (m:GetAttribute("Hidden") or false) then m:SetAttribute("Hidden", on or nil); H.hide(m, on) end
  end
end
-- hide any townsperson standing within r studs of the camera (so nobody blocks the lens)
function H.camClear(p, r)
  for _, m in ipairs(crowdList()) do
    local hrp = m:FindFirstChild("HumanoidRootPart")
    local near = hrp and (hrp.Position - p).Magnitude < r + 1.5
    if near ~= (m:GetAttribute("CamHidden") or false) then m:SetAttribute("CamHidden", near or nil); if not m:GetAttribute("Hidden") then H.hide(m, near) end end
  end
end
function H.unhideAll() for _, m in ipairs(crowdList()) do if m:GetAttribute("Hidden") then m:SetAttribute("Hidden", nil); H.hide(m, false) end end end
-- hats fly off the crowd as the boom ring passes (accessory welds offset upward and tumbled; restored when u = 0)
function H.hats(centre, r, band)
  for _, m in ipairs(crowdList()) do
    local b = m:GetAttribute("Base")
    if b then
      local d = (V3(b.X, 0, b.Z) - V3(centre.X, 0, centre.Z)).Magnitude
      local u = clamp((r - d) / (band or 10), 0, 1)
      for _, acc in ipairs(m:GetChildren()) do
        if acc:IsA("Accessory") and (acc.AccessoryType == Enum.AccessoryType.Hat or acc.Name:lower():find("hat")) then
          local hd = acc:FindFirstChild("Handle"); local w = hd and hd:FindFirstChildWhichIsA("JointInstance")
          if w then
            local c0 = w:GetAttribute("C00"); if not c0 then c0 = w.C0; w:SetAttribute("C00", c0) end
            local seed = (b.X * 7.3 + b.Z * 3.1) % 1
            w.C0 = c0 * CF(0, 6 * u * (1 - 0.35 * u) + 1.2 * u, -2.5 * u) * ANG(rad(-220 * u), rad(90 * seed * u), rad(60 * (seed - 0.5) * u))
          end
        end
      end
    end
  end
end

-- ===== the drain (world grey) =====
function H.drainPrep()
  if _G.AUDrain and _G.AUDrain.prepped then return end
  local roots = {workspace.AU}
  local keep = {}
  X.drainPrep(roots, keep)
end
function H.drain(r)
  H.drainPrep()
  X.drainAt(r)
  X.drainTerrain(clamp(r / 140, 0, 1))
end

-- ===== the dragon (client-side AUEmber, re-skinned; jaw shut) =====
H.DRAGON = {perch = O + V3(-19, 44.6, -86)}
function H.dragon()
  local E = WS.E
  if E and E.Model and E.Model.Parent then return E end
  local Ember = require(RS:WaitForChild("AUEmber"):Clone())
  X.clear("Dragon")
  local ok, e = pcall(Ember.new, X.sub("Dragon"), CF(O + V3(0, -300, 0)))
  if not ok then warn("EMBER " .. tostring(e)); return nil end
  WS.E = e; WS.Ember = Ember
  for _, d in ipairs(e.Model:GetDescendants()) do
    if d:IsA("BasePart") then d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
      local n = d.Name:lower()
      if n:find("teeth") or n:find("tooth") or n:find("fang") or n:find("fireball") or n:find("ember spark") then d.Transparency = 1 end
    end
    if d:IsA("Beam") or d:IsA("ParticleEmitter") or d:IsA("BillboardGui") or d:IsA("Fire") or d:IsA("Smoke") then pcall(function() d.Enabled = false end) end
  end
  -- the gold crest collar: the riveted collar re-dressed in gold
  local col = e.Model:FindFirstChild("Riveted furnace collar")
  if col then for _, p in ipairs(col:GetDescendants()) do if p:IsA("BasePart") then p.Color = C(236, 186, 70):Lerp(C(255, 220, 120), (p.Name:find("ivet") and 0.5 or 0)); p.Material = Enum.Material.Foil end end end
  for _, n in ipairs({"Iron tethers", "Painted fireball", "Impact"}) do local g = e.Model:FindFirstChild(n); if g then H.hide(g, true) end end
  return e
end
-- pose: o = {root CFrame, clock, air, wings, awake, lower, gaze, coil}
function H.dragonPose(o)
  WS.dTouched = true
  local E = H.dragon(); if not E then return nil end
  local key = string.format("%s|%.2f|%.2f|%.2f|%.2f|%.2f|%s|%.2f|%s|%.3f|%.3f|%.3f", tostring(o.root), o.clock or 1, o.awake or 1, o.wings or 0, o.air or 0, o.lower or 0, tostring(o.lowerAt), o.coil or 0, tostring(o.gaze), o.headYaw or 0, o.headRoll or 0, o.load or 0)
  if WS.dKey ~= key then
    WS.dKey = key
    E:freezeAt({root = o.root, clock = o.clock or 1, air = o.air or 0, wings = o.wings or 0, awake = o.awake or 1, squint = o.squint or 0, glow = 0, coil = o.coil or 0, lower = o.lower or 0, lowerAt = o.lowerAt, action = "idle", actionT = 0, gaze = o.gaze, headYaw = o.headYaw, headRoll = o.headRoll, load = o.load})
    H.dragonSeams()
  end
  return E
end
-- the dragon's two eye globes (world centres) and their midpoint
function H.dragonEyes()
  local E = WS.E; if not E then return nil end
  local function c(n) local g = E.Model:FindFirstChild(n); if not g then return nil end
    local mn, mx = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
    for _, p in ipairs(g:GetDescendants()) do if p:IsA("BasePart") then mn = mn:Min(p.Position); mx = mx:Max(p.Position) end end
    return (mn + mx) / 2 end
  local a, b = c("Eye globe 1"), c("Eye globe -1")
  if not (a and b) then return nil end
  return (a + b) / 2, a, b
end
-- the dragon's eyes glow like his: a billboard halo, a hot core, a glint and short smoke ribbons over each (now silver) iris.
-- on 0..1; o = {t, len, gold (true = warm gold glow, before 99.45)}
function H.dragonSilver(on, o)
  o = o or {}
  local E = WS.E; if not E then return end
  WS.dEyes = WS.dEyes or {}
  local mid, a, b = H.dragonEyes()
  local camP = o.cam or workspace.CurrentCamera.CFrame.Position
  -- the head's forward: level, perpendicular to the eye axis, on the camera's side (the head may be turned: never the model pivot)
  local fwd = (a and b) and (b - a).Unit:Cross(V3(0, 1, 0)) or E.Model:GetPivot().LookVector
  if mid and fwd:Dot(camP - mid) < 0 then fwd = -fwd end
  for k, pos in ipairs({a, b}) do
    local h = WS.dEyes[k]
    if not (h and h.F and h.F.Parent) then h = X.glowEye(X.sub("DragonEyes"), "DEye" .. k, 2.4); WS.dEyes[k] = h end
    if pos and on > 0 then
      local fr = CFrame.lookAt(pos, pos + fwd)
      local side = ((pos - mid):Dot(fr.RightVector) > 0) and 1 or -1
      -- out of the eye globe (radius 0.92) toward the camera, so the glow sits on the silver iris, never inside the ball
      local toCam = (camP - pos).Unit
      X.glowEyeSet(h, pos + toCam * 0.8, fr, on, {t = o.t, len = o.len or 3.2, life = 0.5, side = side, drift = V3(0, 1.2, 0), curl = 0.5, glint = 1,
        camPos = camP, gs = o.gs or 1, gop = o.gop or 1.2, topa = o.topa or 1.2, flow = o.flow})
    else
      X.glowEyeSet(h, V3(0, -500, 0), CF(), 0, {})
    end
  end
end
-- the furnace seams of Astra's rig become the gold belly plates (grey after the drain, until the colour wave reaches them)
function H.dragonSeams()
  local E = WS.E; if not E then return end
  local grey = (WS.dPaint == "grey")
  for _, p in ipairs(E.Model:GetDescendants()) do
    if p:IsA("BasePart") and (p.Name == "Furnace seam" or p.Name == "Luminous neck seam" or p.Name == "Cinder pore") then
      p.Transparency = 1                -- the furnace glow lines (red vertex colours) are not part of the king's dragon
    end
    if p:IsA("Light") and p.Parent and p.Parent:IsA("BasePart") and (p.Parent.Name:find("bounce") or p.Parent.Name:find("seam") or p.Parent.Name:find("heat")) then p.Enabled = false end
  end
end
-- paint: grey (the drain), or the colour wave from the eyes (u 0..1), silver eyes
function H.dragonPaint(mode, u, eyePos)
  local E = WS.E; local Ember = WS.Ember; if not (E and Ember) then return end
  WS.dPaint = mode; WS.dWaveR = (u or 0) * 60; WS.dEye = eyePos
  H.dragonSeams()
  Ember.paint(E.Model, function(p, kind)
    if kind == "iris" then return (mode == "silver" or (mode == "wave" and u > 0)) and "_s" or "" end
    if mode == "grey" then return "_g" end
    if mode == "wave" and eyePos then
      local d = (p.Position - eyePos).Magnitude
      return (d < (u * 60)) and "" or "_g"
    end
    if mode == "silver" then return "" end
    return ""
  end)
end
-- park every principal not named in keep (moved far below the square)
H.ALL = {"Hero", "Prince", "King", "BakerSon", "SmithDaughter", "SmallGirl", "Guard1", "Guard2", "Guard3", "Guard4", "Reader", "Loaf", "Book", "BlankBook", "Quill",
  "Spear1", "Spear2", "Spear3", "Spear4", "Shield1", "Shield2", "Shield3", "Shield4"}
function H.park(S, keep)
  local k = {}; for _, n in ipairs(keep or {}) do k[n] = true end
  for i, n in ipairs(H.ALL) do
    if not k[n] then local m = H.act(S, n); if m then m:PivotTo(CF(O + V3(i * 6, -300, 0))) end end
  end
end
-- the four guards: standing with spears (u = 0) or the spears dropped flat along the dais edge, points north (u = 1 by the end)
function H.guards(S, t, o)
  o = o or {}
  for i = 1, 4 do
    local g = H.act(S, "Guard" .. i); local sp = H.act(S, "Spear" .. i); local sh = H.act(S, "Shield" .. i)
    if g then
      local p = O + V3(H.GX[i], 0, H.GZ)
      H.place(g, p, p + V3(0, 0, 10))
      local drop = (o.dropT and t >= o.dropT[i]) and clamp((t - o.dropT[i]) / 0.45, 0, 1) or (o.dropped and 1 or 0)
      H.pose(g, H.mix(P.spearHold, P.spearDrop, drop, t, i))
      H.face(g, o.face or ((i == 1 and not o.dropped and not o.dropT) and "smile" or (drop > 0 and "shock" or "neutral")))
      local rh = g:FindFirstChild("RightHand"); local lh = g:FindFirstChild("LeftHand")
      if sp and rh then
        local up = CF(rh.Position - V3(0, 3.6, 0) + V3(0, 0, 0.2))
        local flat = CF(p + V3(1.3, 0.18, -2.2)) * ANG(rad(-90), 0, 0)   -- lying flat, the blade toward the gate (north)
        local e = drop * drop
        sp:PivotTo(up:Lerp(flat, e))
      end
      if sh and lh then sh:PivotTo(CFrame.lookAt(lh.Position + g.HumanoidRootPart.CFrame.LookVector * 0.5 + V3(0, 0.2, 0), lh.Position + g.HumanoidRootPart.CFrame.LookVector * 10)) end
    end
  end
end
H.GX = {-2.8, -8.0, 2.8, 8.0}
H.GZ = -17.2

-- ===== the world on story time (stone, drain, sky, pillar, pebbles) =====
function H.lightFor(t)
  if t < T.hush then return "au_noon" elseif t < T.drain then return "au_hush" elseif t < T.slow1 then return "au_drain" end
  return "au_night"
end
function H.world(S, t, o)
  o = o or {}
  local a = H.aura(t)
  -- the stone
  X.vein(nil, 0)
  X.split(a.split, o.splitGlow or 0.55)
  if a.split <= 0 then X.seam(a.seam, 1) end
  -- the drain
  H.drain(o.drainR or a.drainR)
  _G.AUDRAINR = (o.drainR or a.drainR) or 0; _G.AUSQ = O      -- Gate B: live faces inside the grey radius are drawn grey too
  -- the black sky
  local sk = H.sky()
  X.skySet(sk, o.sky or a.sky, o.skyEdge or 40, o.skyShow or sm(T.drain, T.drain1 + 0.4, t), t)
  -- the prince's pillar (he stands at H.PRINCE unless the shot moves him)
  local pl = H.pillar()
  local pr = S and H.act(S, "Prince")
  local hp = H.heroAt(math.min(t, T.bow))
  local toP = V3(H.PRINCE.X - hp.X, 0, H.PRINCE.Z - hp.Z).Unit
  H.BOWAT = hp + toP * 1.1                          -- V4: the crown bows to HIS BOOTS (where he is on "bowed"; it stays there as he walks on)
  local po = H.pillarAt(t, H.BOWAT)
  if o.pillar then for k2, v2 in pairs(o.pillar) do po[k2] = v2 end end
  if o.pillarMul then po.bright = po.bright * o.pillarMul; po.fanBright = (po.fanBright or 1) * o.pillarMul end
  local base = o.pillarBase or (pr and pr:FindFirstChild("HumanoidRootPart") and CF(V3(pr.HumanoidRootPart.Position.X, pr.HumanoidRootPart.Position.Y - (pr:GetAttribute("Hip") or 2.5), pr.HumanoidRootPart.Position.Z)) * pr.HumanoidRootPart.CFrame.Rotation) or CF(H.PRINCE)
  X.pillarSet(pl, base, po)
  if po.bright <= 0.001 then H.hideClient("Pillar", true) else H.hideClient("Pillar", false) end
  -- the aura pieces are off before their moments (frame 0 is a flash-forward that sets its own story time)
  if (o.auraT or t) < T.stars then
    local sf = WS.Starfall; if sf and sf.F and sf.F.Parent then X.starfallSet(sf, function() return O end, 0); sf.dust:Clear() end
    local gs = WS.GoldStar; if gs and gs.Parent then gs.CFrame = CF(0, -500, 0) end
  end
  if (o.auraT or t) < T.pool0 then local pl2 = WS.Pool; if pl2 and pl2.P and pl2.P.Parent then X.poolSet(pl2, O, 0, {}) end end
  -- pebbles (also used by frame 0)
  if a.pebbles <= 0 and not o.pebbles then H.hideClient("Pebbles", true) else H.hideClient("Pebbles", false) end
  -- after the drain the staged principals are grey too (all but the hero; the book's night ink keeps its colour)
  if S and (o.drainR or a.drainR) >= 20 and not S._greyed then
    S._greyed = true
    X.greyNow(S.stage, function(d) local h = S.stage:FindFirstChild("Hero"); return (h and d:IsDescendantOf(h)) end)
    -- Gate B: fitted cloth keeps its baked colour when recoloured -> swap in the white-built twins, tinted grey
    for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m.Name ~= "Hero" then m:SetAttribute("Grey", true) end end
    for _, d in ipairs(S.stage:GetDescendants()) do
      if d:IsA("BasePart") and d:GetAttribute("GreyTwin") then
        local m = d.Parent; local idx = d:GetAttribute("ClothIdx")
        for _, o2 in ipairs(m:GetChildren()) do
          if o2:IsA("BasePart") and o2 ~= d and not o2:GetAttribute("GreyTwin") and o2:GetAttribute("ClothIdx") == idx then
            local c = o2:GetAttribute("AUC0") or o2.Color
            local l = 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
            d.Color = Color3.new(l, l, l * 1.03); d.Transparency = 0; o2.Transparency = 1
          end
        end
      end
    end
  end
  return a
end


-- ===== 12-13 v3 realism helpers =====
-- the hero alive: real stroll legs (o.dist = studs walked, o.v = speed) or a standing base pose (o.base spec), breathing, o.add spec on top,
-- the live face (lids, gaze, blinks, darts, lip sync, smirk), hair and hay lag. ta = action time (slow motion), o.t = story time (lip sync)
function H.heroLive(h, ta, o)
  local LF = H.LF; if not (h and LF) then return end
  o = o or {}
  local cfs
  if o.dist then cfs = LF.stroll(o.dist, o.v or 3, ta, {seed = 2.3, arms = o.arms})
  else cfs = LF.spec(o.base or P.pockets) end
  cfs = LF.mul(cfs, LF.breath(ta, 2.3, o.breath or (o.dist and 0.45 or 1)))
  if o.add then cfs = LF.mul(cfs, LF.spec(o.add)) end
  LF.apply(h, cfs)
  LF.secondary(h, ta, {wind = o.wind or 0.4})
  HEROFACE[h] = "live"
  local jd = LF.heroFace(h, {t = o.t or ta, ta = ta, talk = o.talk, silver = (h:GetAttribute("Silver") == true) or o.silver, lid = o.lid, lidD = o.lidD, smirk = o.smirk, look = o.look,
    lift = o.lift, cock = o.cock, furrow = o.furrow, seed = o.seed or 3.1, dart = o.dart, blink = o.blink, j = o.j, mk = o.mk, gain = o.gain, press = o.press})
  -- v4b: the hay stalk rides his jaw (o.hayJaw = how much; nil = the old welded stalk)
  if o.hayJaw and LF.hayJaw then LF.hayJaw(h, jd or 0, o.hayJaw) end
end
-- the town alive: every visible townsperson on their own idle clock, breathing, heads following o.lookAt, reactions (o.mode) staggered
function H.crowdLife(t, mode, o)
  local LF = H.LF; if not LF then return H.crowd(t, mode, o) end
  o = o or {}
  for i, m in ipairs(crowdList()) do
    if not m:GetAttribute("Hidden") then
      local base = m:GetAttribute("Base"); local lk = o.at or m:GetAttribute("Look")
      if base and (base ~= m:GetAttribute("Last") or lk ~= m:GetAttribute("LastF")) then CA.place(m, base, lk); m:SetAttribute("Last", base); m:SetAttribute("LastF", lk) end
      local react = LF.person(m, i, t, mode, {start = o.start, lookAt = o.lookAt})
      H.face(m, (react > 0.4 and o.fc) or ((i % 2 == 0) and "smile" or "neutral"))
    end
  end
  H.frontFaces(t, mode, o)
end
-- ===== shot factory =====
local PAD = 0.15
-- Gate B: the slow-motion rock moments (UPGRADE-BRIEF #5). The shot function gets SLOWED story time as its 4th argument (the world, the
-- people, the FX, the faces all hang) while lt (the camera's clock) stays real, so the framing still lands where the shot plan wants it.
-- {k = speed, at = the story time that stays put} or {k, from = normal until this time, then slow (eased ramp)}. 901/925 do their own.
H.SLOWMO = {
  [926] = {k = 0.42, at = 43.454},          -- the boom ring rolls out in slow motion (hats hang, cloaks snap slowly)
  [927] = {k = 0.42, at = 45.6},            -- pebbles drift up and hang
  [928] = {k = 0.6, at = 48.4},             -- the grey wave rolls slowly (still completes before the cut)
  [929] = {k = 0.45},                       -- he walks through the grey crowd, steps landing late
  [930] = {k = 0.5, at = 51.604},           -- the eyes switch on exactly on "lit"
  [931] = {k = 0.6, at = 52.556},           -- the tilt shot's world matches its own 0.6 clock
  [940] = {k = 0.45},                       -- "I never looked back": the walk at the lens, hay and hair lagging
  [947] = {k = 0.5, at = 84.2},             -- the riff after the stick-it line: the shadow slides over the prince
  [948] = {k = 0.5, at = 84.976},           -- the landing in slow motion (touchdown stays on its beat)
  [957] = {k = 0.35, from = 104.643},       -- the final hit on "anymore": the power frame hangs
}
H.SLOWMO_RAMP = 0.3
function H.mk(L, n, light, fn, o)
  o = o or {}
  local t0, t1
  if o.t0 then t0, t1 = o.t0, o.t1 else t0, t1 = K.LS[n - 900], K.LS[n - 899] end
  local PD = o.pad or ((n == 901) and 0 or PAD)
  L[n] = {t0 = t0 - PD, t1 = t1 + PD, light = light, settle = o.settle or 2, need = o.need, quick = o.quick, far = o.far or 0.15, focusR = o.focusR or 60,
    focus = function(t, S) local d = o.focus; if type(d) == "function" then return d(t - t0, t1 - t0, S) end; return d or 80 end,
    init = function(S)
      pcall(function() workspace.Terrain.Decoration = false end)
      H.unhideAll()
      X.clear("Props")
      for k in pairs(S) do if type(k) == "string" and k:sub(1, 1) == "_" then S[k] = nil end end
      K.light(light, o.over)
      if o.init then o.init(S, t1 - t0, t0) end
    end,
    update = function(t, k, S)
      local ov = o.over
      if S._cover then ov = {}; for k2, v2 in pairs(o.over or {}) do ov[k2] = v2 end; for k2, v2 in pairs(S._cover) do ov[k2] = v2 end end
      K.light(light, ov)
      WS.dTouched = false; WS.auraTouched = false
      -- 12-13 v3: every FX emitter runs on the story clock (and a shot's slow-motion factor S._slowK); before, emitters made mid-session ran
      -- at real time, i.e. Slow-times too fast in the film
      local tt = t
      local sl = o.slow or H.SLOWMO[n]
      if sl and workspace:GetAttribute("AUNOSLOW") ~= true then
        if sl.from then
          tt = (t <= sl.from) and t or (H.LF and H.LF.slow(t, nil, sl.k, sl.from, H.SLOWMO_RAMP) or t)
          S._slowK = (t <= sl.from) and 1 or ((t - sl.from < H.SLOWMO_RAMP) and (1 - (1 - sl.k) * (t - sl.from) / H.SLOWMO_RAMP) or sl.k)
        else
          local at = sl.at or (t0 + t1) / 2
          tt = at + (t - at) * sl.k; S._slowK = sl.k
        end
      end
      _G.AUT = tt; S._tmid = (t0 + t1) / 2; _G.AUPEBR = nil
      local SLOWv = running() and (workspace:GetAttribute("Slow") or 3) or 1
      _G.AUTS = (S._slowK or 1) / SLOWv
      S._tsn = (S._tsn or 0) + 1
      if S._tsn % 12 == 1 then for _, d in ipairs(X.folder():GetDescendants()) do if d:IsA("ParticleEmitter") and not d:GetAttribute("OwnTS") then d.TimeScale = _G.AUTS end end end
      local a, b, c = fn(t - t0, t1 - t0, S, tt)
      -- a shot that does not run the hero's aura leaves no eye glow, rim or silver eyes from an earlier shot (quick-staged takes)
      if not WS.auraTouched then
        local h = S.stage and S.stage:FindFirstChild("Hero")
        if h then
          if h:GetAttribute("Silver") then h:SetAttribute("Silver", nil); HEROFACE[h] = nil end
          if S._eyes then X.eyesSet(S._eyes, 0, {}) end
          X.rim(h, 0); X.backLight(X.sub("Lights"), h, 0)
        end
      end
      -- a shot that does not pose the dragon leaves it on its tower (before the landing) or parks it out of sight (frame 0 does its own)
      if not WS.dTouched and n ~= 901 then
        if tt < T.shadow then H.perch(S, tt) else H.dragonPose({root = CF(O + V3(0, -300, 0)), clock = 1}) end
      end
      if a and typeof(a) == "CFrame" then H.camClear(a.Position, o.camClear or 4.5) end
      local ca = workspace:GetAttribute("AUCAM")
      if ca and ca ~= "" then local q = {}; for w in ca:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end; a, b, c = look(O + V3(q[1], q[2], q[3]), O + V3(q[4], q[5], q[6])), q[7] or 60, 0.001 end
      return a, b, c
    end}
  return L[n]
end
-- ===== the king's dragon on the west gate tower (curled like a cat on a post); o.away 0..1 turns its head away, o.up 0..1 looks up at the sky =====
function H.perch(S, t, o)
  o = o or {}
  local pp = H.DRAGON.perch
  local toSq = V3(O.X - pp.X, 0, O.Z - pp.Z).Unit
  local root = CFrame.lookAt(pp, pp + toSq) * ANG(0, rad(o.yaw or 0), 0)
  local gaze = (O + V3(0, 30, 0))
  if o.away then gaze = gaze:Lerp(pp + V3(-60, 10, -10), o.away) end
  if o.up then gaze = gaze:Lerp(pp + V3(10, 120, 40), o.up) end
  local E = H.dragonPose({root = root, clock = 1, coil = o.coil or 0.85, awake = 1, wings = 0, air = 0, gaze = gaze})
  if E then H.dragonPaint((t >= T.drain + 0.6) and "grey" or "normal") end
  return E
end
-- the horse looking out of the stable's half-door: its head pokes out over the lower door (head ~2 studs ahead of the pivot)
function H.horseEars(S, flickL, flickR)
  local hm, ears = S._horse, S._horseEars; if not (hm and ears) then return end
  local piv = hm:GetPivot()
  for _, e in ipairs(ears) do
    local f = (e.x < 0) and flickL or flickR
    local cf = piv * e.off
    local hinge = cf * CF(0, -e.p.Size.Y / 2, 0)
    e.p.CFrame = hinge * ANG(rad(-25) * f, rad(20) * f * (e.x < 0 and -1 or 1), 0) * hinge:Inverse() * cf
  end
end
function H.horse(S, door, fdir, lt)
  local hm = S._horse
  if not (hm and hm.Parent) then
    local src = workspace:FindFirstChild("Bank") and workspace.Bank.Creatures:FindFirstChild("Warhorse")
    if not src then return end
    hm = src:Clone()
    for _, d in ipairs(hm:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
    hm:ScaleTo(hm:GetScale() * 0.8)
    -- 12-13 v3: a working stable horse, not a parade toy: barding off, dark wet eyes (no neon), hide instead of plastic; ears can flick
    local piv = hm:GetPivot(); local ears = {}
    for _, d in ipairs(hm:GetDescendants()) do
      if d:IsA("BasePart") then
        local n = d.Name:lower()
        if n:find("caparison") or n:find("breastplate") or n:find("crinet") or n:find("chanfron") or n:find("stirrup") or n:find("seat") or n:find("girth")
          or n:find("piping") or n:find("hem") or n:find("heraldic") or n:find("brass") or n:find("rosette") or n:find("peytral") or n:find("saddle") or n:find("trim") or n:find("keeper") or n:find("lozenge") or d.Material == Enum.Material.Metal then
          d.Transparency = 1
        -- Gate B: no cartoon white ring round the eye, no stick reins, no second glint (all read as a plush toy)
        elseif n:find("sclera") or n:find("secondary glint") or n:find("rein") or n:find("cantle") or n:find("pommel") or n:find("skirt") or n:find("binding") then d.Transparency = 1
        elseif d.Name == "EyeL" or d.Name == "EyeR" or n:find("pupil") then d.Material = Enum.Material.SmoothPlastic; d.Color = Color3.fromRGB(22, 15, 12); d.Reflectance = 0.05
        elseif n:find("socket") then d.Color = Color3.fromRGB(46, 30, 22)
        elseif n:find("catchlight") then d.Material = Enum.Material.SmoothPlastic; d.Color = Color3.fromRGB(200, 200, 200); d.Size = d.Size * 0.4
        elseif d.Material == Enum.Material.SmoothPlastic and d.Transparency < 0.5 and not (n:find("tail") or n:find("forelock") or n:find("mane")) then d.Material = Enum.Material.Leather end
        if (d.Name == "EyeL" or d.Name == "EyeR" or n:find("pupil") or n:find("socket") or n:find("catchlight")) and d.Transparency < 1 then d.Size = d.Size * (H.HORSEEYE or 0.62) end
        if n:find("ear") and not n:find("gear") then ears[#ears + 1] = {p = d, off = piv:ToObjectSpace(d.CFrame), x = piv:PointToObjectSpace(d.Position).X} end
      end
    end
    hm:SetAttribute("Real", true)
    S._horseEars = ears
    hm.Parent = X.sub("Props")
    S._horse = hm
  end
  local pp = door - fdir * (2.9 - 0.25 * math.sin((lt or 0) * 1.4))
  local base = V3(pp.X, door.Y - 0.6, pp.Z)
  local hk = {}; local ha = workspace:GetAttribute("AUHORSE"); if ha and ha ~= "" then for w in ha:gmatch("[%-%d%.]+") do hk[#hk + 1] = tonumber(w) end end
  hm:PivotTo(CFrame.lookAt(base, base + fdir) * ANG(rad((hk[2] or -4) + 4 * math.sin((lt or 0) * 1.4)), rad(hk[1] or H.HORSEYAW or 50), 0))
end
return H
