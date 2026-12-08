-- ReplicatedStorage.Motion (Claude, 12-07): natural movement for the step director.
-- People: Roblox's own R15 animations (idle, walk, run, point, cheer, laugh, sit), sampled at STORY time so they
--   stay in sync with the slow-motion capture. Walk/run phase comes from distance walked, so feet never slide.
-- Joint overrides (taps, head turns) are applied after the animation step (PreSimulation), so they win.
-- Creatures: procedural gaits whose phase is driven by distance travelled (planted feet stay planted).
local RunService = game:GetService("RunService")
local M = {}
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, abs, clamp, pi, max, min = math.rad, math.sin, math.cos, math.abs, math.clamp, math.pi, math.max, math.min

M.IDS = {idle = 507766666, idle2 = 507766951, walk = 507777826, run = 507767714, wave = 507770239, point = 507770453,
  laugh = 507770818, cheer = 507770677, sit = 2506281703}
local MOVE = Enum.AnimationPriority.Movement
M.PRI = {idle = MOVE, idle2 = MOVE, walk = MOVE, run = MOVE, sit = MOVE}

local tracks = setmetatable({}, {__mode = "k"})
local function animator(m)
  local h = m:FindFirstChildOfClass("Humanoid"); if not h then return nil end
  local a = h:FindFirstChildOfClass("Animator"); if not a then a = Instance.new("Animator"); a.Parent = h end
  return a
end
function M.track(m, name)
  if not m then return nil end
  local tm = tracks[m]; if not tm then tm = {}; tracks[m] = tm end
  local tr = tm[name]
  if not tr then
    local a = animator(m); if not a then return nil end
    local an = Instance.new("Animation"); an.AnimationId = "rbxassetid://" .. tostring(M.IDS[name] or name)
    local ok, t = pcall(function() return a:LoadAnimation(an) end); if not ok then return nil end
    tr = t; tr.Priority = M.PRI[name] or Enum.AnimationPriority.Action
    tr:Play(0, 0.0001, 0)
    tm[name] = tr
  end
  return tr
end
-- load every listed animation on every listed model and wait until they have a length (call from shot.init)
function M.preload(models, names, timeout)
  local t0 = os.clock()
  for _, m in ipairs(models) do for _, n in ipairs(names) do M.track(m, n) end end
  for _, m in ipairs(models) do for _, n in ipairs(names) do
    local tr = M.track(m, n); while tr and tr.Length == 0 and os.clock() - t0 < (timeout or 8) do task.wait() end
  end end
end
-- full animation state of m: w = {name = {time, weight, hold}}; any loaded track not listed goes to weight 0
function M.set(m, w)
  if not m then return end
  local tm = tracks[m]
  if tm then for name, tr in pairs(tm) do if not w[name] then tr:AdjustWeight(0.0001, 0) end end end
  for name, s in pairs(w) do
    local tr = M.track(m, name)
    if tr and tr.Length > 0 then
      local L = tr.Length
      tr.TimePosition = s[3] and clamp(s[1], 0, L - 0.03) or (s[1] % L)
      tr:AdjustWeight(max(s[2] or 1, 0.0001), 0)
    end
  end
end
function M.idle(m, t, seed, extra)
  local w = {idle = {t + (seed or 0), 1}}
  if extra then for k, v in pairs(extra) do w[k] = v end end
  M.set(m, w)
end
-- a one-shot gesture (point, cheer, laugh, wave) that starts at story time ts, blended in/out over ~0.2 s
function M.gesture(m, t, name, ts, opts)
  opts = opts or {}
  local tr = M.track(m, name); local L = (tr and tr.Length > 0) and tr.Length or 1.5
  local rate = opts.rate or 1
  local lt = (t - ts) * rate
  local w = clamp(lt / 0.2, 0, 1)
  if not opts.loop and not opts.holdEnd then w = w * clamp((L - lt) / 0.25, 0, 1) end
  local layers = {idle = {t + (opts.seed or 0), 1}}
  if opts.holdAt then lt = min(lt, opts.holdAt); w = clamp((t - ts) * rate / 0.2, 0, 1) end
  if lt > 0 then layers[name] = {opts.loop and lt or min(lt, L - 0.03), max(w, 0.0001), not opts.loop} end
  if opts.extra then for k, v in pairs(opts.extra) do layers[k] = v end end
  M.set(m, layers)
end

-- House-cast rigs use AnimationConstraints: shoulder/hip +X = forward, elbow +X = flex, neck +X = look up, waist -X = lean forward.
-- joint overrides, applied after the animation step every frame (shared across module clones)
local JN = {neck = "Neck", waist = "Waist", root = "Root", ls = "LeftShoulder", rs = "RightShoulder", le = "LeftElbow", re = "RightElbow",
  lw = "LeftWrist", rw = "RightWrist", lh = "LeftHip", rh = "RightHip", lk = "LeftKnee", rk = "RightKnee", la = "LeftAnkle", ra = "RightAnkle"}
_G.MotionQ = _G.MotionQ or {}
_G.MotionJC = _G.MotionJC or setmetatable({}, {__mode = "k"})
local function joint(m, key)
  local jc = _G.MotionJC; jc[m] = jc[m] or {}
  local j = jc[m][key]
  if j == nil then
    j = false
    local nm = JN[key] or key
    for _, d in ipairs(m:GetDescendants()) do if d.Name == nm and (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) then j = d; break end end
    jc[m][key] = j
  end
  return j or nil
end
-- The animation step can run several times per rendered frame when the PC is busy (render 15 fps, sim 60 Hz),
-- so the latest overrides are re-applied after EVERY animation step until the next frame queues new ones.
_G.MotionCur = _G.MotionCur or {}
if _G.MotionConn then _G.MotionConn:Disconnect() end
_G.MotionConn = RunService.PreSimulation:Connect(function()
  if next(_G.MotionQ) ~= nil then _G.MotionCur = _G.MotionQ; _G.MotionQ = {} end
  for m, spec in pairs(_G.MotionCur) do
    if m.Parent then
      for key, v in pairs(spec) do
        local j = joint(m, key)
        if j then j.Transform = (typeof(v) == "CFrame") and v or CFrame.Angles(v[1] or 0, v[2] or 0, v[3] or 0) end
      end
    end
  end
end)
function M.over(m, spec)
  if not m then return end
  local q = _G.MotionQ[m]; if not q then q = {}; _G.MotionQ[m] = q end
  for k, v in pairs(spec) do q[k] = v end
end
-- head turn toward a world point (yaw + pitch, limited), as a neck override
function M.lookAt(m, target, amt, pitchBias)
  local head = m:FindFirstChild("Head"); if not head or not target then return end
  local root = m:FindFirstChild("HumanoidRootPart") or head
  local lp = root.CFrame:PointToObjectSpace(target)
  local yaw = math.atan2(-lp.X, -lp.Z)
  local hp = root.CFrame:PointToObjectSpace(head.Position)
  local pitch = math.atan2(lp.Y - hp.Y, V3(lp.X, 0, lp.Z).Magnitude)
  amt = amt or 1
  M.over(m, {neck = {clamp(pitch + (pitchBias or 0), -0.6, 0.7) * amt, clamp(yaw, -1.1, 1.1) * amt, 0}})
end

-- speed profile: distance fraction s and speed factor v (x len/T) for a trapezoid (accel a0, decel a1)
local function trap(u, a0, a1)
  u = clamp(u, 0, 1)
  local vmax = 1 / (1 - a0 / 2 - a1 / 2)
  if a0 > 0 and u < a0 then return vmax * u * u / (2 * a0), vmax * u / a0 end
  if a1 > 0 and u > 1 - a1 then local r = 1 - u; return 1 - vmax * r * r / (2 * a1), vmax * r / a1 end
  return vmax * (a0 / 2 + (u - a0)), vmax
end
M.trap = trap
function M.isKid(m)
  local h = m:FindFirstChildOfClass("Humanoid")
  return (h and h.HipHeight < 2.2) or false
end
function M.yawOf(dir) return math.atan2(-dir.X, -dir.Z) end
-- a person walks (or runs) p0 -> p1 between story times ta..tb; feet are locked to the distance walked
function M.walk(m, t, ta, tb, p0, p1, opts)
  if not m then return end
  opts = opts or {}
  local D = V3(p1.X - p0.X, 0, p1.Z - p0.Z); local len = D.Magnitude
  local u = (t - ta) / (tb - ta)
  local s, vf = trap(u, opts.a0 or 0.22, opts.a1 or 0.22)
  if u <= 0 then s, vf = 0, 0 elseif u >= 1 then s, vf = 1, 0 end
  local v = vf * len / (tb - ta)
  local dir = len > 0.01 and D.Unit or V3(0, 0, -1)
  local pos = V3(p0.X, 0, p0.Z) + dir * (s * len)
  local yaw = opts.face or M.yawOf(dir)
  local y = opts.y or m:GetPivot().Y
  m:PivotTo(CF(pos.X, y, pos.Z) * CFrame.Angles(0, yaw, 0))
  local kid = M.isKid(m)
  local nm = opts.run and "run" or "walk"
  local vA = opts.vAnim or (opts.run and (kid and 10.3 or 11.1) or (kid and 9.7 or 11.4))
  local w = clamp(v / (opts.blendV or 2.5), 0, 1)
  local layers = {idle = {t + (opts.seed or 0), 1 - w}, [nm] = {s * len / vA + (opts.phase or 0), max(w, 0.0001)}}
  if opts.extra then for k2, v2 in pairs(opts.extra) do layers[k2] = v2 end end
  M.set(m, layers)
  return pos, v
end

-- QUADRUPED gait (Warhorse, WarBear): legs sweep back at ground speed during stance, fold and swing forward.
-- dist = distance travelled (studs), speed = current speed (st/s); opts.stride = studs per full cycle
local function legQ(S, m, name, p, A, duty, front, amt)
  local ang, fold
  if p < duty then local x = p / duty; ang = A * (1 - 2 * x); fold = 0.12 * sin(pi * x)
  else local x = (p - duty) / (1 - duty); local e = x * x * (3 - 2 * x); ang = -A + 2 * A * e; fold = sin(pi * min(1, x * 1.15)) end
  S.cj(m, name, CFrame.Angles(ang, 0, 0))
  S.cj(m, name .. "Knee", CFrame.Angles((front and -1.5 or 1.1) * fold * amt, 0, 0))
  S.cj(m, name .. "Foot", CFrame.Angles((front and 0.9 or -0.8) * fold * amt, 0, 0))
end
function M.quad(S, m, dist, speed, opts)
  if not m then return end
  opts = opts or {}
  local gallop = (opts.gallop ~= false) and speed > (opts.trotBelow or 6)
  local stride = opts.stride or (gallop and 9 or 5)
  local ph = dist / stride
  local amt = clamp(speed / 3, 0, 1)
  local A = rad(opts.A or (gallop and 34 or 22)) * amt
  local duty = gallop and 0.38 or 0.5
  local off = gallop and {0, 0.08, 0.5, 0.6} or {0, 0.5, 0.5, 0}   -- HindL, HindR, FrontL, FrontR
  legQ(S, m, "HindL", (ph + off[1]) % 1, A, duty, false, amt)
  legQ(S, m, "HindR", (ph + off[2]) % 1, A, duty, false, amt)
  legQ(S, m, "FrontL", (ph + off[3]) % 1, A, duty, true, amt)
  legQ(S, m, "FrontR", (ph + off[4]) % 1, A, duty, true, amt)
  local w = 2 * pi * ph
  local bob = gallop and (0.35 * sin(w + 0.6)) or (0.12 * sin(2 * w))
  local pitch = gallop and rad(5) * sin(w + 1.4) or rad(1.5) * sin(2 * w)
  S.cj(m, "Body", CF(0, bob * amt * (opts.size or 1), 0) * CFrame.Angles(pitch * amt, 0, rad(1.2) * sin(w) * amt))
  S.cj(m, "Neck", CFrame.Angles(-pitch * 1.4 * amt + rad(opts.neck or 0), 0, 0))
  S.cj(m, "Head", CFrame.Angles(-pitch * 0.6 * amt, 0, 0))
  S.cj(m, "Tail", CFrame.Angles(rad(12) * amt * sin(w + 0.4) + rad(opts.tail or 0), rad(8) * sin(w * 0.5), 0))
  if opts.jaw then S.cj(m, "Jaw", CFrame.Angles(rad(opts.jaw), 0, 0)) end
end
-- creature standing still but alive: breathing, weight shifts, ear/head motion
function M.quadIdle(S, m, t, opts)
  opts = opts or {}
  local b = sin(t * 2.1)
  for _, n in ipairs({"HindL", "HindR", "FrontL", "FrontR"}) do S.cj(m, n, CFrame.identity); S.cj(m, n .. "Knee", CFrame.identity); S.cj(m, n .. "Foot", CFrame.identity) end
  S.cj(m, "Body", CF(0, 0.04 * b, 0) * CFrame.Angles(rad(0.6) * b, 0, 0))
  S.cj(m, "Neck", CFrame.Angles(rad(opts.neck or 0) + rad(2) * sin(t * 0.9), rad(opts.turn or 0) + rad(4) * sin(t * 0.37), 0))
  S.cj(m, "Head", CFrame.Angles(rad(1.5) * sin(t * 1.3 + 1), 0, 0))
  S.cj(m, "Tail", CFrame.Angles(rad(6) * sin(t * 1.7), rad(10) * sin(t * 0.8), 0))
  if opts.jaw then S.cj(m, "Jaw", CFrame.Angles(rad(opts.jaw), 0, 0)) end
end
-- move a creature along p0 -> p1 between ta..tb with a speed profile; returns dist, speed
function M.drive(m, t, ta, tb, p0, p1, opts)
  opts = opts or {}
  local D = V3(p1.X - p0.X, 0, p1.Z - p0.Z); local len = D.Magnitude
  local u = (t - ta) / (tb - ta)
  local s, vf = trap(u, opts.a0 or 0, opts.a1 or 0)
  if u <= 0 then s, vf = 0, (opts.a0 or 0) > 0 and 0 or 1 elseif u >= 1 then s, vf = 1, (opts.a1 or 0) > 0 and 0 or 1 end
  local dir = len > 0.01 and D.Unit or V3(0, 0, -1)
  local pos = V3(p0.X, 0, p0.Z) + dir * (s * len)
  local yaw = opts.face or M.yawOf(dir)
  m:PivotTo(CF(pos.X, opts.y or p0.Y, pos.Z) * CFrame.Angles(0, yaw, 0))
  return s * len + (opts.dist0 or 0), vf * len / (tb - ta), pos
end
-- ===== talking =====
-- lip-sync from LipSync (one open/close per syllable, built from the word timings); call AFTER S.face so it wins
local LS
function M.lipAt(who, t)
  LS = LS or require(game:GetService("ReplicatedStorage"):WaitForChild("LipSync"))
  for _, w in ipairs(LS) do
    if w.who == who and t >= w.t0 and t < w.t1 then
      local x = (t - w.t0) * 100; local i = math.floor(x); local f = x - i
      local function g(a) local v0, v1 = a[i + 1] or 0, a[i + 2] or 0; return (v0 + (v1 - v0) * f) / 99 end
      return g(w.jaw), g(w["round"]), g(w.wide), true
    end
  end
  return 0, 0, 0, false
end
function M.talk(m, t, who, gain)
  local j, r, w, on = M.lipAt(who, t)
  if not on or not m then return 0 end
  local h = m:FindFirstChild("Head"); local fc = h and h:FindFirstChildOfClass("FaceControls"); if not fc then return j end
  gain = gain or 1
  local function set(p, v) pcall(function() fc[p] = clamp(v, 0, 1) end) end
  set("JawDrop", j * 0.9 * gain); set("Funneler", r * 0.75); set("Pucker", r * 0.25)
  set("LeftLipStretcher", w * 0.45); set("RightLipStretcher", w * 0.45)
  set("LeftUpperLipRaiser", j * 0.4); set("RightUpperLipRaiser", j * 0.4)
  set("LeftLowerLipDepressor", j * 0.5); set("RightLowerLipDepressor", j * 0.5)
  set("LipsTogether", j < 0.06 and 0.4 or 0)
  return j
end
-- closed helmet (Dark Knight): the head jerks on each syllable and the eye slits flare
local eyesC = setmetatable({}, {__mode = "k"})
function M.talkHelm(m, t, who, extraNeck)
  local j, _, _, on = M.lipAt(who, t)
  if not m then return 0 end
  local eyes = eyesC[m]
  if not eyes then
    eyes = {}
    for _, d in ipairs(m:GetDescendants()) do
      if d:IsA("BasePart") and d.Material == Enum.Material.Neon and d.Color.R > 0.5 and d.Color.G < 0.4 then eyes[#eyes + 1] = {d, d.Color} end
    end
    eyesC[m] = eyes
  end
  for _, e in ipairs(eyes) do e[1].Color = e[2]:Lerp(Color3.fromRGB(255, 150, 120), on and j * 0.8 or 0) end
  if on then M.over(m, {neck = {rad(10) * j + (extraNeck or 0), 0, rad(3) * sin(t * 23) * j}}) end
  return j
end
-- crowd in the Arena stands (world dressing, not Stage): mode "laugh" | "jolt" | "bow" | "cheer" | nil (reset)
local crowdList
function M.crowd(S, t, mode, amt)
  if not crowdList then
    crowdList = {}
    local f = workspace:FindFirstChild("Bank") and workspace.Bank:FindFirstChild("Worlds") and workspace.Bank.Worlds:FindFirstChild("Arena")
    f = f and f:FindFirstChild("Dressing"); f = f and f:FindFirstChild("Spectators and officials")
    if f then for i, m in ipairs(f:GetChildren()) do if m:IsA("Model") then crowdList[#crowdList + 1] = {m, i * 0.61} end end end
  end
  amt = amt or 1
  for _, c in ipairs(crowdList) do
    local m, ph = c[1], c[2]
    if mode == "laugh" then
      local b = sin(t * 15 + ph)
      M.over(m, {waist = {rad(-4 + 7 * b) * amt, 0, 0}, neck = {rad(14 + 6 * sin(t * 15 + ph + 1)) * amt, 0, 0},
        ls = {rad(35) * amt, 0, rad(18) * amt}, rs = {rad(35) * amt, 0, rad(-18) * amt}, le = {rad(70) * amt, 0, 0}, re = {rad(70) * amt, 0, 0}})
      S.face(m, "laugh")
    elseif mode == "cheer" then
      local b = sin(t * 11 + ph)
      M.over(m, {ls = {rad(160 + 12 * b) * amt, 0, rad(-12)}, rs = {rad(160 - 12 * b) * amt, 0, rad(12)}, neck = {rad(12) * amt, 0, 0}})
      S.face(m, "open")
    elseif mode == "jolt" then
      M.over(m, {waist = {rad(8 * amt * sin(t * 30 + ph)), 0, 0}, neck = {rad(12) * amt, 0, 0}})
      S.face(m, "shock")
    elseif mode == "bow" then
      M.over(m, {waist = {rad(-38) * amt, 0, 0}, neck = {rad(-25) * amt, 0, 0}, ls = {rad(12) * amt, 0, 0}, rs = {rad(12) * amt, 0, 0}})
      S.face(m, "neutral")
    elseif mode == "gasp" then
      M.over(m, {waist = {rad(6) * amt, 0, 0}, neck = {rad(16) * amt, 0, 0}})
      S.face(m, "shock")
    else
      M.over(m, {waist = {0, 0, 0}, neck = {0, 0, 0}, ls = {0, 0, 0}, rs = {0, 0, 0}, le = {0, 0, 0}, re = {0, 0, 0}})
      S.face(m, "neutral")
    end
  end
end
return M
