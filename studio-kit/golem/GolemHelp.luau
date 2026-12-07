-- ReplicatedStorage.GolemHelp (Claude, 12-07): golem rig poses + the golem's whole timeline, shared by the ShotLib_* parts.
-- Every shot asks H.golemAt(S, g, t) for the golem at story time t, so it is in the same place and pose in every angle.
local H = {}
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, pi, clamp, max, min, abs = math.rad, math.sin, math.cos, math.pi, math.clamp, math.max, math.min, math.abs
local function look(a, b) return CFrame.lookAt(a, b) end
local function part(m, n) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d.Name == n then return d end end end
local hcache = setmetatable({}, {__mode = "k"})
local function gPart(g, n) hcache[g] = hcache[g] or {}; local p = hcache[g][n]; if not p then p = part(g, n); hcache[g][n] = p end; return p end
local function gHead(g) local p = gPart(g, "Head"); return p and p.Position or V3(7914, 36, 0) end
local function headOf(m) local h = m:FindFirstChild("FaceHead") or m:FindFirstChild("Head"); return h.Position end
H.part = part; H.gPart = gPart; H.gHead = gHead; H.headOf = headOf
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
H.sm = sm

-- ===== geography =====
H.GATE = CF(7914.5, 11.2, 0) * CFrame.Angles(0, rad(-90), 0)   -- sitting on the West Gate, facing +X
H.S0 = V3(7926, 0, 0)                 -- where he lands
H.HP = V3(7962, 0, 10)                -- the kid on the squire line
local d0 = H.HP - H.S0; H.F = V3(d0.X, 0, d0.Z).Unit
H.RIGHT = V3(-H.F.Z, 0, H.F.X)
H.KR = H.HP - H.F * 10.5               -- golem root when kneeling to the kid
H.YAW = math.atan2(-H.F.X, -H.F.Z)    -- facing the kid
H.B1 = H.S0 + H.F * 14                -- war bear when he steps over it (riders facing the golem)
H.B2 = H.HP + H.F * 14                -- war bear later, in front of the kid
H.TROUGH = H.HP + H.F * 15 + H.RIGHT * 6.5
H.PATH = (H.KR - H.S0).Magnitude

-- ===== poses (degrees; Body may carry y = drop) =====
local GJ = {"Body", "Neck", "Head", "Jaw", "Tail", "FrontL", "FrontR", "FrontLKnee", "FrontRKnee", "FrontLFoot", "FrontRFoot",
  "HindL", "HindR", "HindLKnee", "HindRKnee", "HindLFoot", "HindRFoot"}
H.GJ = GJ
local function zero(p) for _, n in ipairs(GJ) do p[n] = p[n] or {0, 0, 0} end; p.y = p.y or 0; return p end
function H.blend(a, b, x)
  local r = {}
  for _, n in ipairs(GJ) do
    local va, vb = a[n] or {0, 0, 0}, b[n] or {0, 0, 0}
    r[n] = {(va[1] or 0) + ((vb[1] or 0) - (va[1] or 0)) * x, (va[2] or 0) + ((vb[2] or 0) - (va[2] or 0)) * x, (va[3] or 0) + ((vb[3] or 0) - (va[3] or 0)) * x}
  end
  r.y = (a.y or 0) + ((b.y or 0) - (a.y or 0)) * x
  return r
end
function H.apply(S, g, p)
  for _, n in ipairs(GJ) do
    local v = p[n]
    local c = v and CFrame.Angles(rad(v[1] or 0), rad(v[2] or 0), rad(v[3] or 0)) or CFrame.identity
    if n == "Body" then c = CF(0, p.y or 0, 0) * c end
    S.cj(g, n, c)
  end
end
function H.SIT(sleep, lift, look)
  return zero({HindL = {80, 0, -6}, HindR = {80, 0, 6}, HindLKnee = {-75}, HindRKnee = {-75},
    FrontL = {28, 0, 8}, FrontR = {28, 0, -8}, FrontLKnee = {-40}, FrontRKnee = {-40},
    Neck = {-26 * sleep + (lift or 0), look or 0, 0}, Head = {-8 * sleep}})
end
H.STAND = zero({FrontL = {2, 0, -7}, FrontR = {2, 0, 7}, FrontLKnee = {8}, FrontRKnee = {8}, HindL = {2, 0, -4}, HindR = {2, 0, 4}, HindLKnee = {-3}, HindRKnee = {-3}})
H.LEAN = zero({Body = {-24}, HindL = {92, 0, -8}, HindR = {92, 0, 8}, HindLKnee = {-95}, HindRKnee = {-95}, HindLFoot = {20}, HindRFoot = {20},
  FrontL = {70, 0, 6}, FrontR = {70, 0, -6}, FrontLKnee = {-15}, FrontRKnee = {-15}, Neck = {14}, Head = {4}})
H.FALL = zero({Body = {-8}, HindL = {28, 0, -10}, HindR = {14, 0, 10}, HindLKnee = {-30}, HindRKnee = {-18}, HindLFoot = {10}, HindRFoot = {6},
  FrontL = {-30, 0, -38}, FrontR = {-30, 0, 38}, FrontLKnee = {25}, FrontRKnee = {25}, Neck = {6}})
H.CROUCH = zero({Body = {-16}, y = -3.6, HindL = {66, 0, -10}, HindR = {62, 0, 10}, HindLKnee = {-92}, HindRKnee = {-88}, HindLFoot = {30}, HindRFoot = {28},
  FrontL = {-12, 0, -30}, FrontR = {-12, 0, 30}, FrontLKnee = {35}, FrontRKnee = {35}, Neck = {12}, Head = {4}})
H.KNEEL = zero({Body = {-20}, y = -5.5, HindL = {110, 0, -4}, HindLKnee = {-90}, HindLFoot = {0}, HindR = {18, 0, 6}, HindRKnee = {-92}, HindRFoot = {58},
  FrontL = {46, 0, 2}, FrontLKnee = {22}, FrontR = {22, 0, 8}, FrontRKnee = {12}, Neck = {-26}, Head = {-12}})

-- biped walk; dist drives the phase so planted feet never slide (step 9 studs, leg 11.5)
function H.walkPose(dist, speed)
  local step, L, duty = 9, 11.5, 0.6
  local ph = dist / (2 * step)
  local amt = clamp(speed / 1.2, 0, 1)
  local A = 27 * amt
  local BL = 5 * amt
  local p = {}
  local drop, imp = 0, 0
  local angs = {}
  local function leg(n, off, side)
    local q = (ph + off) % 1
    local ang, knee, foot
    if q < duty then
      local x = q / duty; ang = A * (1 - 2 * x); knee = -7 * amt * sin(pi * x); foot = -ang * 0.55
      drop = max(drop, L * (1 - cos(rad(ang))))
      if x < 0.12 then imp = max(imp, (1 - x / 0.12) * amt) end
    else
      local x = (q - duty) / (1 - duty); local e = x * x * (3 - 2 * x); ang = -A + 2 * A * e; knee = -58 * amt * sin(pi * x); foot = 18 * amt * sin(pi * x)
    end
    angs[n] = ang
    p[n] = {ang + BL, 0, side * 7}; p[n .. "Knee"] = {knee}; p[n .. "Foot"] = {foot}
  end
  leg("HindL", 0, -1); leg("HindR", 0.5, 1)
  p.FrontL = {-0.55 * angs.HindL + 4, 0, -9}; p.FrontR = {-0.55 * angs.HindR + 4, 0, 9}
  p.FrontLKnee = {14 + 6 * amt * sin(2 * pi * ph)}; p.FrontRKnee = {14 - 6 * amt * sin(2 * pi * ph)}
  local w = 2 * pi * ph
  p.Body = {-BL, 4 * amt * sin(w), 3.5 * amt * sin(w)}
  p.Neck = {4 * amt + 2 * amt * sin(2 * w), -3 * amt * sin(w), -2.5 * amt * sin(w)}
  p.Head = {2 * amt * sin(2 * w + 1)}
  p.y = -drop
  return zero(p), imp
end

-- ===== the golem's timeline =====
H.T = {wake = 29.95, fis0 = 30.97, fis1 = 31.75, lift0 = 33.39, lift1 = 35.2, lookDown = 38.9, push = 42.87, hop = 43.42, land = 44.45, stood = 45.6,
  walk0 = 47.5, walk1 = 49.18, walk2 = 52.55, kneel1 = 54.0, tap0 = 64.85, tap1 = 65.8, lift0 = 73.3, lift1 = 74.3}
H.TAP = {40, -41, 24}   -- FrontR X, FrontR Z, elbow (deg) that put the fist on the kid's right shoulder at HP
function H.walkS(t)
  local T = H.T
  if t <= T.walk0 then return 0, 0 end
  if t <= T.walk1 then local D = T.walk1 - T.walk0; local u = (t - T.walk0) / D; return 18 * u ^ 1.3, 18 * 1.3 * u ^ 0.3 / D end
  if t <= T.walk2 then local D = T.walk2 - T.walk1; local u = (t - T.walk1) / D; local rest = H.PATH - 18; return 18 + rest * (1 - (1 - u) ^ 2), rest * 2 * (1 - u) / D end
  return H.PATH, 0
end
-- returns impact (0..1) for camera shake on footfalls / landing
function H.golemAt(S, g, t, opts)
  opts = opts or {}
  local T = H.T
  local pose, root, imp = nil, nil, 0
  if t < T.push then
    local awake = sm(T.lift0, T.lift1, t)
    local sleep = 1 - awake
    local lift = 2 * awake
    local lk = sm(T.lookDown, T.lookDown + 0.8, t)
    pose = H.SIT(sleep, lift - 14 * lk + 1.2 * sin(t * 1.3) * awake, (opts.lookYaw or 0) * lk)
    pose.Body = {1.0 * sin(t * 1.1) * awake, 0, 0}
    root = H.GATE
  elseif t < T.land then
    local a = sm(T.push, T.hop, t)
    local sitp = H.SIT(0, 2 - 14)
    if t < T.hop then
      pose = H.blend(sitp, H.LEAN, a); root = H.GATE
    else
      local u = clamp((t - T.hop) / (T.land - T.hop), 0, 1)
      pose = H.blend(H.LEAN, H.FALL, sm(0, 0.55, u))
      local x = 7914.5 + (H.S0.X - 7914.5) * (1 - (1 - u) ^ 1.6)
      local y = 11.2 + 2.2 * sin(pi * min(1, u * 1.6)) * (1 - u) - 11.2 * u ^ 2.2
      root = CF(x, max(0, y), 0) * CFrame.Angles(0, rad(-90), 0)
    end
  elseif t < T.walk0 then
    root = CF(H.S0) * CFrame.Angles(0, rad(-90), 0)
    if t < T.stood then
      local u = (t - T.land) / (T.stood - T.land)
      local down = sm(0, 0.22, u); local up = sm(0.35, 1, u)
      pose = H.blend(H.blend(H.FALL, H.CROUCH, down), H.STAND, up)
      imp = max(0, 1 - (t - T.land) / 0.5)
    else
      pose = H.blend(H.STAND, H.STAND, 0)
      pose.Body = {-2 + 0.6 * sin(t * 1.2), 0, 0}
      pose.Neck = {-24 + 1.5 * sin(t * 0.9), 0, 0}; pose.Head = {-6}
    end
  elseif t < T.walk2 then
    local s, v = H.walkS(t)
    local wp, wi = H.walkPose(s, v)
    pose = wp; imp = wi * clamp(v / 4, 0.3, 1)
    local yaw = rad(-90) + (H.YAW - rad(-90)) * sm(T.walk0, T.walk0 + 0.9, t)
    root = CF(H.S0 + H.F * s) * CFrame.Angles(0, yaw, 0)
    pose.Neck[1] = pose.Neck[1] - 14 * sm(T.walk1 + 1.2, T.walk2, t)
  else
    local k = sm(T.walk2, T.kneel1, t)
    local k2 = sm(T.walk2 + 0.2, T.kneel1 + 0.3, t)
    pose = H.blend(H.STAND, H.KNEEL, k)
    pose.y = H.STAND.y + (H.KNEEL.y - H.STAND.y) * k2
    local br = sin(t * 1.15)
    pose.Body = {pose.Body[1] + 0.8 * br * k, 0, 0}
    pose.Neck = {pose.Neck[1] - 8 * sm(T.kneel1 - 0.3, T.kneel1 + 0.9, t) + 0.8 * br, 0, 0}
    -- the tap: right hand reaches forward-down onto the kid's right shoulder (solved by FK for the kid at HP), two little taps, rests, lifts away
    local a = sm(T.tap0, T.tap1, t) * (1 - sm(T.lift0, T.lift1, t))
    if a > 0 then
      local dip = 7 * sin(pi * clamp((t - 66.0) / 0.22, 0, 1)) + 7 * sin(pi * clamp((t - 66.32) / 0.22, 0, 1))
      local fr, fe = pose.FrontR, pose.FrontRKnee
      pose.FrontR = {fr[1] + (H.TAP[1] - dip - fr[1]) * a, 0, fr[3] + (H.TAP[2] - fr[3]) * a}
      pose.FrontRKnee = {fe[1] + (H.TAP[3] - fe[1]) * a, 0, 0}
      pose.Neck = {pose.Neck[1] - 6 * a, 0, 0}
    end
    root = CF(H.KR) * CFrame.Angles(0, H.YAW, 0)
    if t > T.kneel1 - 0.55 and t < T.kneel1 + 0.1 then imp = 1 - abs(t - (T.kneel1 - 0.35)) / 0.45 end
  end
  if opts.pose then opts.pose(pose, t) end
  g:PivotTo(root)
  H.apply(S, g, pose)
  S.golemGlow(g, sm(T.wake, T.wake + 0.45, t), sm(T.fis0, T.fis1, t))
  return max(0, imp)
end

-- old helpers (shots 1-12)
local function gSit(S, g, sleep, lift) H.apply(S, g, H.SIT(sleep, lift)) end
H.gSit = gSit
local function sleepGolem(S) local g = S.act("Golem"); if g then g:PivotTo(H.GATE); local t = S._t or 0; local p = H.SIT(1, 0.6 * sin(t * 0.8)); p.Body = {0.5 * sin(t * 0.8), 0, 0}; H.apply(S, g, p); S.golemGlow(g, 0) end; return g end
H.sleepGolem = sleepGolem
-- a knight's shoulder tap as joint overrides (pair with Motion.over); k01 is time in 0..1 over the gesture
function H.tapSpec(k, left, raise)
  local up = sm(0.0, 0.38, k) - 0.12 * sm(0.38, 0.5, k)   -- raise with a little settle
  local tap = 0.10 * sin(pi * clamp((k - 0.5) / 0.14, 0, 1)) + 0.10 * sin(pi * clamp((k - 0.66) / 0.14, 0, 1))
  local down = sm(0.82, 1.0, k)
  local a = (up + tap) * (1 - down)
  -- AnimationConstraint rigs (house cast): shoulder +X raises the arm forward, elbow +X flexes, +Z swings the LEFT arm inward
  local sh = {rad((raise or 70) * a), 0, rad(left and 12 or -12) * a}
  local el = {rad(26 * a), 0, 0}
  if left then return {ls = sh, le = el} end
  return {rs = sh, re = el}
end
function H.tap(S, m, k, a, b, left)  -- legacy procedural version (no animator)
  local up = S.sm(a, a + (b - a) * 0.45, k); local down = S.sm(a + (b - a) * 0.45, b, k)
  if left then S.pose(m, {ls = {rad(-110 * up + 40 * down), 0, rad(-8)}, le = {rad(-20 * up), 0, 0}})
  else S.pose(m, {rs = {rad(-110 * up + 40 * down), 0, rad(8)}, re = {rad(-20 * up), 0, 0}}) end
end
return H
