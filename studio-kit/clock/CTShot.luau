-- ReplicatedStorage.CTShot (Claude, 12-12): shared shot helpers for the ShotLib_CT* parts of "I FROZE THE WHOLE TOWN".
-- update(t) runs on story time; fn(lt, dur, S, t) gets LOCAL seconds (lt = -pad .. dur + pad).
-- Client-only world state (the dragon, its fire ribbon, the fountain water, the pigeons, rings, little props) lives in workspace.CTClient
-- and in _G.CTW, so it survives the director re-requiring the libs at every stage. Everything also works in Edit for stills.
local H = {}
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local K = require(RS:WaitForChild("CTCommon"):Clone())
local CA = require(RS:WaitForChild("CTCast"):Clone())
local X = require(RS:WaitForChild("CTFX"):Clone())
local W = require(RS:WaitForChild("CTWorld"):Clone())
local SC = require(RS:WaitForChild("ShotCore")); K.regLights(SC)
local HF = require(RS:WaitForChild("HeroFaceKit"))
H.K, H.CA, H.X, H.W, H.SC, H.HF = K, CA, X, W, SC, HF
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, clamp, pi, abs = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs
local O = K.O.sq
H.O = O
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function look(a, b) return CFrame.lookAt(a, b) end
H.sm, H.lerp, H.look = sm, lerp, look
local function running() return RunS:IsRunning() end
H.running = running
_G.CTW = _G.CTW or {}
local WS = _G.CTW
H.WS = WS

-- ===== story constants =====
H.TICK = 45.19
H.FREEZE0 = 45.62                 -- the ground ring leaves the tower base
H.RINGV = 250                     -- studs per second
-- the time the ring reaches a point
function H.tf(p) local d = (V3(p.X, 0, p.Z) - V3(K.O.tower.X, 0, K.O.tower.Z)).Magnitude; return H.FREEZE0 + math.max(0, d - 16) / H.RINGV end

-- ===== lip sync (CT_LipSync: 100 Hz jaw/round/wide per in-scene line) =====
local LSD
function H.lipAt(who, t)
  LSD = LSD or (RS:FindFirstChild("CT_LipSync") and require(RS.CT_LipSync)) or {}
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
    for k, v in pairs(spec) do local n = JN[k] or k; local j = mm[n]; if j then j.Transform = ANG(v[1] or 0, v[2] or 0, v[3] or 0); seen[n] = true end end
    for n, j in pairs(mm) do if not seen[n] then j.Transform = CF() end end
  else
    CA.pose(m, spec)
  end
end
-- blend two pose specs (+ a breathing bob when t is given)
function H.mix(a, b, x, t, seed)
  local out = {}
  local keys = {}
  for k in pairs(a or {}) do keys[k] = true end; for k in pairs(b or {}) do keys[k] = true end
  for k in pairs(keys) do
    local va, vb = (a and a[k]) or {0, 0, 0}, (b and b[k]) or {0, 0, 0}
    out[k] = {lerp(va[1] or 0, vb[1] or 0, x), lerp(va[2] or 0, vb[2] or 0, x), lerp(va[3] or 0, vb[3] or 0, x)}
  end
  if t then
    local br = sin(t * 2.4 + (seed or 0)) * 0.035
    out.neck = out.neck or {0, 0, 0}; out.neck = {out.neck[1] + br, out.neck[2], out.neck[3]}
    out.waist = out.waist or {0, 0, 0}; out.waist = {out.waist[1] - br * 0.5, out.waist[2], out.waist[3]}
  end
  return out
end
local P = CA.POSES
H.P = P
-- the kid's HeroFaceKit faces are client-built EditableImages: track them client-side
local KIDFACE = setmetatable({}, {__mode = "k"})
function H.face(m, name)
  if not m then return end
  if m:GetAttribute("IsKid") then
    if KIDFACE[m] ~= name then KIDFACE[m] = name; pcall(CA.heroFace, m, name) end
  elseif m:GetAttribute("Fc") ~= name then m:SetAttribute("Fc", name); pcall(SC.face, m, name) end
end
-- set FaceControls directly (king's blink, smile)
function H.fc(m, props)
  local h = m and m:FindFirstChild("Head"); local fc = h and h:FindFirstChildOfClass("FaceControls"); if not fc then return end
  m:SetAttribute("Fc", nil)
  for _, k in ipairs({"JawDrop", "MouthStretch", "UpperLipRaiser", "LowerLipDepressor", "BrowLowerer", "LeftLipCornerPuller", "RightLipCornerPuller", "LeftCheekRaiser", "RightCheekRaiser", "LeftEyeClosed", "RightEyeClosed", "LeftBrowLowerer", "LeftUpperLidRaiser", "RightUpperLidRaiser", "LeftBrowRaiser", "RightBrowRaiser", "Funneler"}) do
    pcall(function() fc[k] = props[k] or 0 end)
  end
end
-- talking: the kid swaps HeroFaceKit grin faces, house cast drive FaceControls (over a base face table)
function H.talk(m, t, who, base)
  local j, r, w, on = H.lipAt(who, t)
  if m:GetAttribute("IsKid") then
    local name = base or "grin0"
    if on then if r > 0.45 and j > 0.25 then name = "grinO" elseif j > 0.45 then name = "grin2" elseif j > 0.14 then name = "grin1" else name = "grin0" end end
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
-- hold a prop model at a hand (hand-local offset)
function H.hold(m, hand, prop, off)
  if not (m and prop) then return end
  local h = m:FindFirstChild(hand); if not h then return end
  prop:PivotTo(h.CFrame * (off or CF()))
end
function H.hide(model, on)
  if not model then return end
  for _, d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = on and 1 or 0 end end
end

-- ===== the town crowd (persistent world crowd in workspace.CT.Crowd) =====
local CROWD
local function crowdList()
  if CROWD and #CROWD > 0 and CROWD[1].Parent then return CROWD end
  CROWD = {}
  local f = workspace:FindFirstChild("CT") and workspace.CT:FindFirstChild("Crowd")
  if f then for _, m in ipairs(f:GetChildren()) do if m:IsA("Model") then CROWD[#CROWD + 1] = m end end end
  return CROWD
end
H.crowdList = crowdList
-- busy motion of one townsperson at time t -> pose spec, face, position, look target
local SHOW = 43.6   -- the dragon's noon fire show starts; townsfolk look up and point
local function busy(m, t, i, mode)
  local role = m:GetAttribute("Role") or "idle"
  local ph = (m:GetAttribute("Seed") or i) * 1.7
  local base, lk = m:GetAttribute("Base"), m:GetAttribute("Look")
  local pos, face = base, lk
  local spec, fc
  local show = (mode ~= "early") and sm(SHOW, SHOW + 0.8, t) or 0
  if mode == "laughAtKid" and (role == "queue" or role == "walk" or role == "shop") then
    local b = sin(t * 13 + ph)
    spec = (i % 3 == 0) and {waist = {-0.3 + 0.08 * b, 0, 0}, neck = {0.1, 0, 0}, rs = {0.6, 0, 0.3}, re = {1.2, 0, 0}, ls = {0.6, 0, -0.3}, le = {1.2, 0, 0}}
      or ((i % 3 == 1) and {rs = {1.5, 0, 0.05}, re = {0.05, 0, 0}, neck = {0.3 + 0.08 * b, 0, 0}, waist = {0.12, 0, 0}, ls = {0.35, 0, -0.5}, le = {1.4, 0, 0}}
      or {waist = {0.1 + 0.12 * b, 0, 0}, neck = {0.3 + 0.1 * sin(t * 13 + ph + 1), 0, 0}, ls = {0.5, 0, -0.4}, rs = {0.5, 0, 0.4}, le = {1.5, 0, 0}, re = {1.5, 0, 0}})
    fc = "laugh"
    if mode == "laughAtKid" and WS.laughAt then face = WS.laughAt end
  elseif role == "walk" then
    local dir = (lk - base); dir = V3(dir.X, 0, dir.Z).Unit
    local s = ((t * 3.2 + ph * 4) % 24) - 12
    local back = math.floor(((t * 3.2 + ph * 4) % 48) / 24) == 1
    if back then s = 12 - (s + 12); dir = -dir end
    pos = base + dir * s * (back and 1 or 1); face = pos + dir
    local w = sin(t * 7 + ph)
    spec = {rh = {0.55 * w, 0, 0.05}, lh = {-0.55 * w, 0, -0.05}, rk = {-0.3 - 0.3 * math.max(0, -w), 0, 0}, lk = {-0.3 - 0.3 * math.max(0, w), 0, 0}, ls = {0.45 * w, 0, -0.08}, rs = {-0.45 * w, 0, 0.08}, le = {0.3, 0, 0}, re = {0.3, 0, 0}}
    fc = (i % 2 == 0) and "smile" or "neutral"
  elseif role == "juggler" then
    spec = H.mix(P.juggle, P.juggle, 0, t, ph); fc = "smile"
  elseif role == "watchJ" or role == "kids" then
    local b = sin(t * 9 + ph)
    spec = (i % 2 == 0) and {neck = {0.2, 0, 0}, rs = {2.6 + 0.2 * b, 0, 0.3}, ls = {2.6 - 0.2 * b, 0, -0.3}, re = {0.2, 0, 0}, le = {0.2, 0, 0}} or H.mix(P.clap, P.laugh, 0.5 + 0.5 * b, t, ph)
    fc = "laugh"
  elseif role == "watch" then
    spec = H.mix(P.stand, (i % 2 == 0) and P.clap or P.laugh2, 0.5 + 0.5 * sin(t * 2 + ph), t, ph); fc = "smile"
  elseif role == "shop" then
    spec = H.mix(P.stand, (i % 3 == 0) and P.eat or P.point, 0.5 + 0.5 * sin(t * 1.3 + ph), t, ph); fc = (i % 2 == 0) and "smile" or "neutral"
  else
    spec = H.mix(P.stand, P.arms, 0.5 + 0.5 * sin(t * 0.9 + ph), t, ph); fc = "neutral"
  end
  -- the noon fire show: most look up and point at the dragon's fire, some cheer
  if show > 0 and role ~= "juggler" then
    local up = (i % 4 == 0) and P.cheer or ((i % 4 == 1) and P.pointup or ((i % 4 == 2) and P.lookup or P.gasp))
    spec = H.mix(spec, up, show, t, ph)
    fc = (i % 4 == 3) and "shock" or ((i % 4 == 0) and "laugh" or "open")
    if WS.showAt then face = WS.showAt end
  end
  return spec, fc, pos, face
end
-- mode: "busy" (live), "frozen" (each holds the pose it had when the ring reached it), "laughAtKid"; o.freezeT overrides the freeze moment
function H.crowd(t, mode, o)
  o = o or {}
  for i, m in ipairs(crowdList()) do
    if not m:GetAttribute("Hidden") then
      local tt = t
      if mode == "frozen" then tt = math.min(t, o.freezeT or H.tf(m:GetAttribute("Base") or O)) end
      local spec, fc, pos, face = busy(m, tt, i, o.sub)
      if pos and face and (pos - (m:GetAttribute("Last") or V3(1e9, 0, 0))).Magnitude > 0.01 then CA.place(m, pos, face); m:SetAttribute("Last", pos) end
      H.pose(m, spec)
      H.face(m, fc)
    end
  end
end
-- hide crowd members inside a box (relative to O) or near a point
function H.hideNear(p, r)
  for _, m in ipairs(crowdList()) do
    local b = m:GetAttribute("Base")
    local on = b and (V3(b.X, 0, b.Z) - V3(p.X, 0, p.Z)).Magnitude < r
    if on ~= (m:GetAttribute("Hidden") or false) then m:SetAttribute("Hidden", on or nil); H.hide(m, on) end
  end
end
function H.unhideAll() for _, m in ipairs(crowdList()) do if m:GetAttribute("Hidden") then m:SetAttribute("Hidden", nil); H.hide(m, false) end end end

-- ===== the dragon (client-side Ember) =====
-- the frozen pose, relative to O: position of the root, heading (deg, 0 = +X), pitch (deg, - = nose down), roll, wing clock
H.DRAGON = {pos = V3(-80, 89, -86), yaw = 45, pitch = -26, roll = -6, clock = 2.37}
function H.dragonPose()
  local d = WS.dOverride or H.DRAGON
  local a = workspace:GetAttribute("CTDRAGON")
  if a and a ~= "" then local q = {}; for w in a:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end; d = {pos = V3(q[1], q[2], q[3]), yaw = q[4], pitch = q[5], roll = q[6], clock = q[7] or 2.37} end
  local dir = V3(cos(rad(d.yaw)), 0, sin(rad(d.yaw)))
  local p = O + d.pos
  return CFrame.lookAt(p, p + dir) * ANG(rad(d.pitch), 0, rad(d.roll)), d.clock
end
function H.dragon()
  local E = WS.E
  if E and E.Model and E.Model.Parent then return E end
  local Ember = require(RS:WaitForChild("CTEmber"):Clone())
  X.clear("Dragon")
  local root = H.dragonPose()
  local ok, e = pcall(Ember.new, X.sub("Dragon"), root)
  if not ok then warn("EMBER " .. tostring(e)); return nil end
  WS.E = e; WS.ribbon = nil
  for _, d in ipairs(e.Model:GetDescendants()) do if d:IsA("BasePart") then d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end end
  return e
end
-- frozen mid-flight, breathing fire (mouth open), eyes shut tight. awake 0..1 opens the eyes.
function H.dragonFrozen(awake, over)
  local E = H.dragon(); if not E then return nil end
  local root, clock = H.dragonPose()
  local key = string.format("%s|%.3f", tostring(root), awake or 0)
  if WS.dKey ~= key or over then
    WS.dKey = key
    E:freezeAt({root = over and over.root or root, clock = over and over.clock or clock, air = 1, wings = 1, awake = awake or 0, squint = 0, glow = 1, action = "roar", actionT = 0.8})
  end
  return E
end
-- flying free (pre-freeze loop over the rooftops): u = clock time, root given
function H.dragonFly(root, clock, awake)
  local E = H.dragon(); if not E then return nil end
  WS.dKey = nil
  E:freezeAt({root = root, clock = clock, air = 1, wings = 1, awake = awake or 1, squint = 0, glow = 1, action = "idle", actionT = 0})
  return E
end
-- the loop the dragon flies before noon: a wide circle round the tower, 150 up
function H.loopRoot(t)
  local a = t * 0.16 + 1.2
  local c = K.O.tower + V3(0, 150, 60)
  local p = c + V3(cos(a) * 230, 12 * sin(t * 0.7), sin(a) * 230)
  local dir = V3(-sin(a), 0, cos(a))
  return CFrame.lookAt(p, p + dir) * ANG(0, 0, rad(16))
end
function H.mouth(E) local m = E.Muzzle; return m.WorldPosition, m.WorldCFrame.LookVector end
function H.rider(E) return E.RiderMount.WorldCFrame end
function H.eye(E, side) local g = E.Model:FindFirstChild("Eye globe " .. (side or 1)); local p = g and g:FindFirstChildWhichIsA("BasePart"); return p and p.Position or O, p end

-- ===== the frozen fire ribbon (built once from the frozen dragon's mouth) =====
H.FOOT = V3(-26, 0, -6)
function H.footPos()
  local a = workspace:GetAttribute("CTFOOT")
  if a and a ~= "" then local q = {}; for w in a:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end; return V3(q[1], 0, q[2]), q[3], q[4] end
  if WS.footOverride then return WS.footOverride[1], WS.footOverride[2], WS.footOverride[3] end
  return H.FOOT
end
function H.ribbon(state)
  -- keep the dragon as frozenSquare left it (awake or not); freeze it only if nothing has yet
  local E = (WS.dKey and H.dragon()) or H.dragonFrozen(0); if not E then return nil end
  -- rebuild when the dragon placement or the foot changes (frame 0 has its own placement)
  local fp, k1, k2 = H.footPos()
  local rkey = tostring(H.dragonPose()) .. tostring(fp)
  if WS.ribbon and WS.ribbonKey ~= rkey then WS.ribbon = nil end
  if not (WS.ribbon and WS.ribbon.model and WS.ribbon.model.Parent) then
    X.clear("Ribbon")
    WS.ribbonKey = rkey
    local m0, d0 = H.mouth(E)
    local foot = O + fp
    local L = (foot - m0).Magnitude
    local hz = V3(foot.X - m0.X, 0, foot.Z - m0.Z)
    local d0h = V3(d0.X, d0.Y * 0.6, d0.Z).Unit        -- the fire leaves the jaws, falls, and runs out onto the cobbles (a slide)
    local p1 = m0 + d0h * L * (k1 or 0.34)
    local p2 = foot - hz.Unit * L * (k2 or 0.26) + V3(0, L * 0.08, 0)
    WS.ribbon = X.ribbon(X.sub("Ribbon"), {m0 - d0 * 1.8, p1, p2, foot}, {state = state or 1})   -- starts inside the open jaws
  end
  if state then X.ribbonState(WS.ribbon, state, os.clock()) end
  return WS.ribbon
end

-- ===== the fountain water =====
function H.fountain(state, t)
  if not (WS.fw and WS.fw.model and WS.fw.model.Parent) then X.clear("Fountain"); WS.fw = X.fountainWater(X.sub("Fountain"), O) end
  X.fountainState(WS.fw, state, t or 0)
  return WS.fw
end
-- ===== the pigeons: a ground flock (pecking) that bursts up at the fire show; frozen in the air =====
H.FLOCK = {centre = V3(-14, 0, -14), takeoff = 44.55}
function H.flock()
  if not (WS.flock and WS.flock[1] and WS.flock[1].q.m.Parent) then
    X.clear("Pigeons")
    local f = X.sub("Pigeons")
    local rng = Random.new(41)
    WS.flock = {}
    for i = 1, 46 do
      local q = X.bird(f, rng:NextNumber(0.95, 1.15))
      local g = O + H.FLOCK.centre + V3(rng:NextNumber(-12, 12), 0, rng:NextNumber(-12, 12))
      local d = V3(rng:NextNumber(-0.7, 0.9), rng:NextNumber(0.55, 1.0), rng:NextNumber(-0.9, 0.5)).Unit
      WS.flock[i] = {q = q, g = g, d = d, v = rng:NextNumber(9, 15), ph = rng:NextNumber(0, 2 * pi), yaw = rng:NextNumber(0, 2 * pi), delay = rng:NextNumber(0, 0.35)}
    end
  end
  return WS.flock
end
-- t = story time; tFreeze = when they stop (nil = never); takeoff = when they burst up
-- the king's eyes come alive after the blink: bigger glossy black eyes with a white glint over the face's eye dashes.
-- open 0 = hidden (the plain frozen face), 1 = wide open; between = a sly squint (vertical scale)
local KEYES = {{V3(0.108, 0.185, -0.58), V3(0.19, 0, -0.98)}, {V3(-0.111, 0.185, -0.58), V3(-0.19, 0, -0.98)}}
function H.kingEyes(S, kg, open)
  local hd = kg and kg:FindFirstChild("Head"); if not hd then return end
  if not (S._cKEyes and S._cKEyes[1].Parent) then
    S._cKEyes = {}
    local f = X.sub("Props")
    for i = 1, 2 do
      local e = K.ell(f, "KingEye", V3(0.1, 0.18, 0.03), CF(0, -500, 0), C(14, 10, 12), Enum.Material.SmoothPlastic); e.CastShadow = false
      local g = K.ball(f, "KingGlint", 0.035, V3(0, -500, 0), C(255, 255, 255), Enum.Material.SmoothPlastic); g.CastShadow = false
      S._cKEyes[i] = e; S._cKEyes[i + 2] = g
    end
  end
  local sc = hd.Size.Y / 1.18
  -- the face's own eye dashes go to thin lines under the overlays
  local fcx = hd:FindFirstChildOfClass("FaceControls")
  if fcx and open > 0.02 then fcx.LeftEyeClosed = 1; fcx.RightEyeClosed = 1 end
  for i = 1, 2 do
    local e, g = S._cKEyes[i], S._cKEyes[i + 2]
    if open <= 0.02 then e.CFrame = CF(0, -500, 0); g.CFrame = CF(0, -500, 0)
    else
      local lp, ln = KEYES[i][1] * sc, KEYES[i][2]
      local p = hd.CFrame:PointToWorldSpace(lp); local n = hd.CFrame:VectorToWorldSpace(ln)
      local cf = CFrame.lookAt(p + n * 0.012 * sc, p + n, hd.CFrame.UpVector)
      e.Size = V3(0.165, 0.16 * math.max(0.2, open), 0.03) * sc; e.CFrame = cf
      g.Size = V3(0.035, 0.035, 0.035) * sc * math.min(1, open * 1.4)
      g.CFrame = cf * CF(0.017 * sc, 0.032 * sc * open, -0.018 * sc)
    end
  end
end
-- the dragon's neck keels (big dark spikes right in front of the rider): hidden for shots from the saddle
function H.keels(hide)
  local E = WS.E; local k = E and E.Model and E.Model:FindFirstChild("Neck keels", true)
  if k then k.LocalTransparencyModifier = hide and 1 or 0; k.CastShadow = not hide end
end
-- hide the pigeons that would sit right in front of a lens (within r of the camera); nil cam shows them all
function H.birdClear(cam, r)
  if not (WS.flock and WS.flock[1]) then return end
  for _, b in ipairs(WS.flock) do
    local body = b.q.p.Body
    local hide = cam and body and (body.Position - cam).Magnitude < (r or 6)
    if b._hidden ~= hide then b._hidden = hide; for _, pt in pairs(b.q.p) do pt.LocalTransparencyModifier = hide and 1 or 0 end end
  end
end
function H.flockAt(t, tFreeze, takeoff)
  local list = H.flock()
  takeoff = takeoff or H.FLOCK.takeoff
  for _, b in ipairs(list) do
    local tt = tFreeze and math.min(t, tFreeze + b.delay * 0.2) or t
    local fly = tt - takeoff - b.delay
    if fly <= 0 then
      local peck = abs(sin(tt * 5 + b.ph)) > 0.7 and 1 or 0
      local cf = CF(b.g + V3(0, 0.55 * b.q.s, 0)) * ANG(0, b.yaw + sin(tt * 0.6 + b.ph) * 0.4, 0) * ANG(-0.5 * peck, 0, 0)
      X.birdPose(b.q, cf, 0, 1)
    else
      local p = b.g + V3(0, 0.6, 0) + b.d * b.v * fly * (1 + fly * 0.25) + V3(0, fly * 2, 0)
      local dir = (b.d + V3(0, 0.1, 0)).Unit
      X.birdPose(b.q, CFrame.lookAt(p, p + dir) * ANG(rad(10), 0, 0), sin(tt * 15 + b.ph) * 0.95 + 0.15, 0)
    end
  end
  return list
end

-- ===== clock hands =====
function H.hands(minute)
  local cl = workspace:FindFirstChild("CT") and workspace.CT:FindFirstChild("ClockTower")
  cl = cl and cl:FindFirstChild("Clocks")
  if not cl then return end
  if WS.handsAt == minute then return end
  WS.handsAt = minute
  for _, n in ipairs({"ClockS", "ClockE", "ClockW", "ClockN"}) do W.setHands(cl:FindFirstChild(n), minute, minute / 12) end
end
function H.clockCentre() return K.O.tower + V3(0, 88, 17.25 + 0.7) end

-- ===== rings =====
function H.ring(name)
  WS.rings = WS.rings or {}
  local h = WS.rings[name]
  if not (h and h.model.Parent) then h = X.ring(X.sub("Rings"), 72, name); WS.rings[name] = h end
  return h
end
function H.ringsOff() if WS.rings then for _, h in pairs(WS.rings) do X.ringSet(h, CF(0, -500, 0), 1, 0) end end end

-- ===== a bag of little client props (per shot): rebuilt at init =====
function H.props() X.clear("Props"); return X.sub("Props") end

-- ===== the frozen-world switch: particles held still everywhere except the kid =====
function H.freezeAll(on)
  if WS.frozen == on then return end
  WS.frozen = on
  X.freezeEmitters(workspace.CT, on)
  X.freezeEmitters(X.folder(), on)
  local st = workspace:FindFirstChild("Stage"); if st then X.freezeEmitters(st, on) end
end
-- exterior dust motes round a point (they hang still in the freeze)
function H.motes(at, size)
  local f = H.props()
  local e = X.dust(f, CF(at), size or V3(60, 30, 60), 0, C(255, 250, 236))
  e:Emit(240)
  return e
end


-- ===================== scenes shared by all the shot libs =====================
local P = CA.POSES
local act, pose, mix, face = H.act, H.pose, H.mix, H.face
H.SEAT = K.O.soup + V3(4.6, 0.05, 0)
-- the live square before noon (crowd busy, fountain running, pigeons pecking, the dragon on its loop)
function H.liveSquare(t, o)
  o = o or {}
  H.freezeAll(false)
  H.hands(0)
  H.crowd(t, "busy", {sub = o.sub})
  H.fountain(0, t)
  H.flockAt(t, nil, o.takeoff or 99)
  if o.dragon ~= false then H.dragonFly(o.droot or H.loopRoot(t), t * 1.0 + 0.3, 1) end
  local rb = H.WS.ribbon; if rb then H.hide(rb.model, true) end
end
-- the frozen square (frame 0 and everything after the ring has passed)
function H.frozenSquare(t, o)
  o = o or {}
  H.freezeAll(true)
  H.hands(6)
  H.crowd(99, "frozen")
  H.fountain(1, 0)
  H.flockAt(99, H.tf(O + H.FLOCK.centre))
  local E = H.dragonFrozen(o.awake or 0)
  local rb = H.ribbon(1); if rb then H.hide(rb.model, false) end
  return E, rb
end
-- the kid's held props
function H.kidProps(S, kd, o)
  o = o or {}
  local br = H.act(S, "Broom")
  if br then
    if o.broom == "left" then
      -- upright at his left side, bristles on the ground, the handle through his left hand
      local lh = kd:FindFirstChild("LeftHand")
      local hrp = kd:FindFirstChild("HumanoidRootPart")
      if lh and hrp then
        local g = hrp.Position.Y - (kd:GetAttribute("Hip") or 2.9)
        local base = V3(lh.Position.X, g + 1.85, lh.Position.Z) + hrp.CFrame.LookVector * 0.15
        br:PivotTo(CFrame.lookAt(base, base + hrp.CFrame.LookVector) * ANG(rad(-6), 0, rad(-4)))
      end
    elseif o.broom == "hide" then br:PivotTo(CF(0, -500, 0))
    elseif o.broomCF then br:PivotTo(o.broomCF) end
  end
  local key = H.act(S, "Key1")
  if key then
    if o.key == "up" then H.hold(kd, "RightHand", key, CF(0, -1.25, 0) * ANG(pi, 0, 0))
    elseif o.keyCF then key:PivotTo(o.keyCF)
    else key:PivotTo(CF(0, -500, 0)) end
  end
  local bag = H.act(S, "CarryBag")
  if bag then
    if o.bag == "shoulder" then H.hold(kd, "RightHand", bag, CF(0, 0.2, 0.8))
    elseif o.bag == "hip" then H.hold(kd, "RightHand", bag, CF(0, -0.6, 0.1) * ANG(0, rad(30), 0))
    elseif o.bag == "back" then H.hold(kd, "UpperTorso", bag, CF(0.2, 0.1, 1.05) * ANG(rad(-15), 0, rad(-20)))
    elseif o.bagCF then bag:PivotTo(o.bagCF)
    else bag:PivotTo(CF(0, -500, 0)) end
  end
end

function H.pendulum(a)
  local pd = workspace.CT:FindFirstChild("GearRoom") and workspace.CT.GearRoom:FindFirstChild("Pendulum")
  if pd then local pv = pd:GetAttribute("Pivot"); pd:PivotTo(CF(pv) * ANG(0, 0, a)) end
end
H.SITPOSE = {lh = {1.45, 0, -0.04}, rh = {1.45, 0, 0.04}, lk = {-1.45, 0, 0}, rk = {-1.45, 0, 0}}
function H.seat(kg, extra, lt, seed)
  H.place(kg, H.SEAT, H.SEAT + V3(-10, 0, 0))
  local spec = H.mix(extra, extra, 0, lt, seed)
  for k, v in pairs(H.SITPOSE) do spec[k] = v end
  H.pose(kg, spec)
end

-- the prince frozen by the door, bucket raised high, the water leaving it in a frozen sheet (turned = the kid has turned it round)
H.PFROZEN = O + V3(3.4, 0, -61.5)
function H.sheet(S)
  if S._cSheet and S._cSheet[1].Parent then return S._cSheet end
  local f = X.sub("Props")
  local list = {}
  for i = 1, 9 do
    local d = K.ell(f, "WaterSheet", V3(1, 1, 1), CF(0, -500, 0), C(186, 226, 250), Enum.Material.Glass); d.Transparency = 0.22; d.CastShadow = false; list[i] = d
  end
  for i = 10, 22 do local d = K.ball(f, "WaterDrop", 0.24, V3(0, -500, 0), C(214, 240, 255), Enum.Material.Glass); d.Transparency = 0.18; d.CastShadow = false; list[i] = d end
  S._cSheet = list
  return list
end
-- lay the frozen water along a curve from the bucket mouth m0 (direction d0) down to the end point e
function H.sheetAlong(S, m0, d0, e)
  local list = H.sheet(S)
  local p1 = m0 + d0 * 1.4
  local p2 = e + V3(0, 1.4, 0)
  local rng = Random.new(9)
  for i = 1, 9 do
    local u = (i - 1) / 8
    local p = X.bez(m0, p1, p2, e, u)
    local q = X.bez(m0, p1, p2, e, math.min(1, u + 0.08))
    local w = lerp(1.7, 1.0, u)
    list[i].Size = V3(w * 1.25, 0.55 + 0.25 * (1 - u), (q - p).Magnitude * 2.6 + 0.6)
    list[i].CFrame = CFrame.lookAt(p, p + (q - p + V3(0, 0, 1e-3)))
  end
  for i = 10, 22 do
    local u = rng:NextNumber(0, 1)
    local p = X.bez(m0, p1, p2, e, u)
    list[i].CFrame = CF(p + V3(rng:NextNumber(-1.2, 1.2), rng:NextNumber(-0.9, 0.3), rng:NextNumber(-1.2, 1.2)))
  end
end
function H.princeFrozen(S, pr, turned)
  local p = H.PFROZEN
  H.place(pr, p, p + V3(-0.8, 0, -10))
  pose(pr, mix(P.throwUp, P.throwUp, 0))
  H.fc(pr, {LeftLipCornerPuller = 1, RightLipCornerPuller = 0.55, LeftEyeClosed = 0.35, RightEyeClosed = 0.25, LeftBrowLowerer = 0.4, LeftCheekRaiser = 0.5})
  local b = act(S, "PrinceBucket")
  local lh, rh = pr:FindFirstChild("LeftHand"), pr:FindFirstChild("RightHand")
  local hd = pr:FindFirstChild("Head")
  if not (b and lh and rh and hd) then return end
  local top = hd.Position + V3(0, hd.Size.Y * 0.5 + 0.38, 0)       -- top of his hair
  local mid = (lh.Position + rh.Position) / 2
  if not turned then
    -- raised high, tipped toward the door: the mouth points north and down, the water leaving it in a frozen sheet
    local cf = CF(mid + V3(0, 0.9, 0)) * ANG(rad(-70), 0, 0)
    b:PivotTo(cf)
    local m0 = (cf * CF(0, 1.1, 0)).Position
    local d0 = cf.UpVector
    H.sheetAlong(S, m0, d0, m0 + V3(0, -3.6, -3.4))
  else
    -- turned round over his own head: the mouth faces back and down; the sheet stops one inch above his hair
    local cf = CF(top + V3(0, 3.3, 1.5)) * ANG(rad(118), 0, 0)
    b:PivotTo(cf)
    local m0 = (cf * CF(0, 1.1, 0)).Position
    H.sheetAlong(S, m0, cf.UpVector, top + V3(0, 0.36, 0.1))
  end
end
-- the king frozen over his soup: seated, spoon at his lips, soup drops hanging, his left hand on the bag of gold
function H.kingFrozen(S, kg, o)
  o = o or {}
  H.seat(kg, o.spec or P.slurp, nil, 1)
  -- frozen mid-slurp with his eyes OPEN (so the blink at s842 reads as the first thing that moves)
  if not o.face then H.fc(kg, {Funneler = 0.9, JawDrop = 0.15, LeftEyeClosed = 0.12, RightEyeClosed = 0.12, LeftCheekRaiser = 0.35, RightCheekRaiser = 0.35}) end
  local sp = act(S, "Spoon"); if sp then H.hold(kg, "RightHand", sp, CF(0, -0.4, -0.2) * ANG(rad(-70), 0, 0)) end
  local bag = act(S, "TableBag")
  local lh = kg:FindFirstChild("LeftHand")
  if bag and lh and o.bag ~= false then bag:PivotTo(CF(lh.Position + V3(-0.3, -1.25, 0.2)) * ANG(0, rad(30), 0)) end
  -- hanging soup drops between the spoon and the bowl
  if not (S._cDrops and S._cDrops[1].Parent) then
    S._cDrops = {}
    local f = X.sub("Props")
    for i = 1, 7 do S._cDrops[i] = K.ball(f, "SoupDrop", 0.2 + 0.05 * (i % 3), V3(0, -500, 0), C(240, 176, 90), Enum.Material.Glass) end
  end
  local sph = sp and sp:FindFirstChild("SpoonBowl")
  local bowl = act(S, "TableBowl")
  if sph and bowl and o.drops ~= false then
    local a, b = sph.Position, bowl:GetPivot().Position + V3(0, 1.0, 0)
    for i, d in ipairs(S._cDrops) do d.CFrame = CF(a:Lerp(b, i / 8) + V3(0.1 * sin(i * 2), -0.2 * (i % 2), 0.1 * cos(i * 3))); d.Transparency = 0.1 end
  elseif S._cDrops then for _, d in ipairs(S._cDrops) do d.CFrame = CF(0, -500, 0) end end
end

-- ===== shot factory =====
local PAD = 0.15
function H.mk(L, n, light, fn, o)
  o = o or {}
  local t0, t1
  if o.t0 then t0, t1 = o.t0, o.t1 else t0, t1 = K.LS[n - 800], K.LS[n - 799] end
  local PD = o.pad or ((n == 801) and 0 or PAD)
  L[n] = {t0 = t0 - PD, t1 = t1 + PD, light = light, settle = o.settle or 2, need = o.need, quick = o.quick, far = o.far or 0.15, focusR = o.focusR or 60,
    focus = function(t, S) local d = o.focus; if type(d) == "function" then return d(t - t0, t1 - t0, S) end; return d or 80 end,
    init = function(S)
      pcall(function() workspace.Terrain.Decoration = false end)
      H.unhideAll()
      H.ringsOff()
      H.hide(workspace.CT:FindFirstChild("Bunting"), false)
      X.clear("Props")
      WS.handsAt = nil; WS.dKey = nil; WS.laughAt = nil; WS.showAt = nil
      WS.dOverride = o.dragon; WS.footOverride = o.foot     -- per-shot dragon placement (frame 0 only); nil = the story placement
      local dm = WS.E and WS.E.Model; local osd = dm and dm:FindFirstChild("Neck keels", true); if osd then osd.LocalTransparencyModifier = 0; osd.CastShadow = true end
      H.birdClear(nil)
      local st_ = workspace.CT:FindFirstChild("SoupTable"); if st_ then H.hide(st_:FindFirstChild("HighChair"), false); for _, pp in ipairs(st_:GetChildren()) do if pp.Name:find("Parasol") then pp.LocalTransparencyModifier = 0 end end end
      for k in pairs(S) do if type(k) == "string" and k:sub(1, 2) == "_c" then S[k] = nil end end
      K.light(light, o.over)
      if o.init then o.init(S, t1 - t0, t0) end
    end,
    update = function(t, k, S)
      local ov = o.over
      if S._cover then ov = {}; for k2, v2 in pairs(o.over or {}) do ov[k2] = v2 end; for k2, v2 in pairs(S._cover) do ov[k2] = v2 end end
      K.light(light, ov)
      local a, b, c = fn(t - t0, t1 - t0, S, t)
      for _, m in ipairs(S.stage:GetChildren()) do
        if m:GetAttribute("IsKid") and KIDFACE[m] == nil then H.face(m, "overlooked") end
      end
      local ca = workspace:GetAttribute("CTCAM")
      if ca and ca ~= "" then local q = {}; for w in ca:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end; a, b, c = look(O + V3(q[1], q[2], q[3]), O + V3(q[4], q[5], q[6])), q[7] or 60, 0.001 end
      return a, b, c
    end}
  return L[n]
end
-- live tuning knobs (workspace attribute CTK = "n1 n2 ..."); returns default when unset
function H.knob(i, d)
  local a = workspace:GetAttribute("CTK"); if not a or a == "" then return d end
  local q = {}; for w in a:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end
  return q[i] or d
end
return H
