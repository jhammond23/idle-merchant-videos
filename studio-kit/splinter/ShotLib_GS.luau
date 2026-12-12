-- ReplicatedStorage.ShotLib_GS (Claude, 12-12): the 60 filmed shots of "I PULLED OUT A GIANT'S SPLINTER" (keys 701-760).
-- Times from GSCommon.LS (the real voice). update(t) runs on story time; fn(lt, dur, S) gets LOCAL seconds (lt = -0.5 .. dur + 0.5).
-- People: procedural joint poses (Motor6D.Transform in Play, FK in Edit for stills). The giant: Astra's HillGiant.pose every frame.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local K = require(RS:WaitForChild("GSCommon"):Clone())
local W = require(RS:WaitForChild("GSWorld"):Clone())
local CA = require(RS:WaitForChild("GSCast"):Clone())
local HG = require(RS:WaitForChild("HillGiant"))
local SC = require(RS:WaitForChild("ShotCore")); K.regLights(SC)
local HF = require(RS:WaitForChild("HeroFaceKit"))
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, clamp, pi, abs = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs
local O = K.O.sq
local HOME = CF(K.O.hill) * ANG(0, rad(90), 0)
local KNEEL = CF(O + V3(-18, 0, 92 + 265.5))
local BAL = K.O.balcony
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function look(a, b) return CFrame.lookAt(a, b) end
local function running() return RunS:IsRunning() end

-- ===== lip sync (GS_LipSync: 100 Hz jaw/round/wide per in-scene line) =====
local LSD
local function lipAt(who, t)
  LSD = LSD or (RS:FindFirstChild("GS_LipSync") and require(RS.GS_LipSync)) or {}
  for _, w in ipairs(LSD) do
    if w.who == who and t >= w.t0 and t < w.t1 then
      local x = (t - w.t0) * 100; local i = math.floor(x); local f = x - i
      local function g(a) local v0, v1 = a[i + 1] or 0, a[i + 2] or 0; return (v0 + (v1 - v0) * f) / 99 end
      return g(w.jaw), g(w["round"]), g(w.wide), true
    end
  end
  return 0, 0, 0, false
end
L.lipAt = lipAt

-- ===== fast posing =====
local JN = {neck = "Neck", waist = "Waist", ls = "LeftShoulder", rs = "RightShoulder", le = "LeftElbow", re = "RightElbow", lh = "LeftHip", rh = "RightHip", lk = "LeftKnee", rk = "RightKnee", lw = "LeftWrist", rw = "RightWrist"}
local MOT = setmetatable({}, {__mode = "k"})
local function motors(m)
  local t = MOT[m]; if t then return t end
  t = {}
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then t[d.Name] = d end end
  MOT[m] = t; return t
end
local function pose(m, spec)
  if not m then return end
  if running() then
    local mm = motors(m)
    local seen = {}
    for k, v in pairs(spec) do local n = JN[k] or k; local j = mm[n]; if j then j.Transform = ANG(v[1] or 0, v[2] or 0, v[3] or 0); seen[n] = true end end
    for n, j in pairs(mm) do if not seen[n] then j.Transform = CF() end end
  else
    local s2 = {}; for k, v in pairs(spec) do s2[k] = v end
    CA.pose(m, s2)
  end
end
-- blend two pose specs (+ a breathing bob)
local function mix(a, b, x, t, seed)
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
L.pose, L.mix = pose, mix
local P = CA.POSES
-- the kid's HeroFaceKit faces are client-built EditableImages: track them client-side (the HeroFace attribute replicates from the server build, where the image does not)
local KIDFACE = setmetatable({}, {__mode = "k"})
local function kidFace(m, name)
  if KIDFACE[m] ~= name then KIDFACE[m] = name; pcall(HF.set, m, name) end
end
local function face(m, name)
  if not m then return end
  if m:GetAttribute("IsKid") then
    kidFace(m, name)
  elseif m:GetAttribute("Fc") ~= name then m:SetAttribute("Fc", name); pcall(SC.face, m, name) end
end
-- talking: the kid swaps HeroFaceKit grin faces, house cast drive FaceControls
local function talk(m, t, who, rest)
  local j, r, w, on = lipAt(who, t)
  if m:GetAttribute("IsKid") then
    local name = rest or "grin0"
    if on then if r > 0.45 and j > 0.25 then name = "grinO" elseif j > 0.45 then name = "grin2" elseif j > 0.14 then name = "grin1" else name = "grin0" end end
    kidFace(m, name)
    return j
  end
  local h = m:FindFirstChild("Head"); local fc = h and h:FindFirstChildOfClass("FaceControls")
  if fc then
    m:SetAttribute("Fc", nil)
    pcall(function() fc.JawDrop = clamp(j * 0.95, 0, 1); fc.MouthStretch = clamp(w * 0.5, 0, 1); fc.Funneler = clamp(r * 0.7, 0, 1); fc.BrowLowerer = 0.5; fc.UpperLipRaiser = clamp(j * 0.4, 0, 1) end)
  end
  return j
end

-- ===== the persistent crowd =====
local CROWD
local function crowdList()
  if CROWD and #CROWD > 0 and CROWD[1].Parent then return CROWD end
  CROWD = {}
  local f = workspace:FindFirstChild("GS") and workspace.GS:FindFirstChild("Crowd")
  if f then for i, m in ipairs(f:GetChildren()) do if m:IsA("Model") then CROWD[#CROWD + 1] = m end end end
  return CROWD
end
-- modes: idle, cheer, laugh, gasp, frozen, lookup, point (at a world point), scatter
local function crowd(t, mode, o)
  o = o or {}
  for i, m in ipairs(crowdList()) do
    local ph = (m:GetAttribute("Seed") or i) * 1.7
    local spec
    if mode == "cheer" then local b = sin(t * 9 + ph); spec = {ls = {2.8 + 0.2 * b, 0, -0.3}, rs = {2.8 - 0.2 * b, 0, 0.3}, neck = {0.25, 0, 0}, le = {0.2, 0, 0}, re = {0.2, 0, 0}}; face(m, "laugh")
    elseif mode == "laugh" then local b = sin(t * 14 + ph); spec = {waist = {0.1 + 0.12 * b, 0, 0}, neck = {0.3 + 0.1 * sin(t * 14 + ph + 1), 0, 0}, ls = {0.5, 0, -0.4}, rs = {0.5, 0, 0.4}, le = {1.5, 0, 0}, re = {1.5, 0, 0}}; face(m, "laugh")
    elseif mode == "gasp" then spec = mix(P.gasp, P.gasp, 0, t, ph); face(m, "shock")
    elseif mode == "frozen" then spec = P.frozen; face(m, "shock")
    elseif mode == "lookup" then spec = mix(P.lookup, P.lookup, 0, t, ph); face(m, (i % 3 == 0) and "open" or "neutral")
    elseif mode == "puzzle" then spec = mix((i % 3 == 0) and P.puzzle or P.lookup, P.lookup, 0, t, ph); face(m, "deadpan")
    elseif mode == "point" then
      local tgt = o.at or BAL
      local hrp = m:FindFirstChild("HumanoidRootPart")
      local yaw, pit = 0, 0.6
      if hrp then local lp = hrp.CFrame:PointToObjectSpace(tgt); yaw = clamp(math.atan2(-lp.X, -lp.Z), -1.2, 1.2); pit = clamp(math.atan2(lp.Y, V3(lp.X, 0, lp.Z).Magnitude), -0.4, 1.2) end
      local amt = sm(0, 0.35, t - (o.t0 or 0) - (i % 7) * 0.04)
      spec = {rs = {1.55 * (1 - amt) * 0 + (1.4 + pit) * amt, 0, 0.1 - yaw * 0.6 * amt}, re = {0.05, 0, 0}, neck = {pit * 0.6 * amt, yaw * 0.7 * amt, 0}, waist = {0, yaw * 0.3 * amt, 0}, ls = {0.15, 0, -0.15}}
      face(m, (i % 2 == 0) and "angry" or "smug")
    elseif mode == "wade" then local b = sin(t * 6 + ph); spec = {ls = {1.0 + 0.6 * b, 0, -0.5}, rs = {1.0 - 0.6 * b, 0, 0.5}, waist = {0.1, 0.2 * b, 0}, neck = {0.2, 0, 0}}; face(m, "laugh")
    else spec = mix({}, {}, 0, t, ph); face(m, "smile") end
    pose(m, spec)
  end
end
L.crowd = crowd

-- ===== the giant =====
local function giant(S) local g = S.stage:FindFirstChild("HillGiant"); return g end
local function gpose(S, p)
  local g = giant(S); if not g then return nil end
  if S._wr then HG.wrists[g] = S._wr end
  HG.pose(g, p)
  -- the shoulder trees have fallen away once slide reaches 1 (they would hang mid-air in front of him)
  local gone = (p.slide or 0) >= 0.999
  if S._treesGone ~= gone then
    S._treesGone = gone
    local f = g:FindFirstChild("ShoulderTrees", true)
    if f then for _, d in ipairs(f:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = gone and 1 or 0 end end end
  end
  return g
end
local function gpart(g, n) return g and g:FindFirstChild(n, true) end
local function gripCF(g)
  local s = gpart(g, "Splinter"); local gr = s and s:FindFirstChild("Grip", true)
  if gr then return gr.WorldCFrame end
  local tt = gpart(g, "ThumbTip"); return tt and tt.WorldCFrame * CF(0, 6, 0) or CF(O)
end
local function headPos(g)
  local l, r = gpart(g, "EyeL"), gpart(g, "EyeR")
  if l and r then return (l.WorldPosition + r.WorldPosition) / 2 end
  return O + V3(0, 230, 180)
end
local function palmWrist(g, worldPalm) return g.Root.CFrame:ToObjectSpace(worldPalm) * CF(0, -10, 20) end
-- the kid clings to the outside of the thumb-tip stone (arms up round it, legs dangling down its side), on the OutDir side
local CLING = {neck = {0.3, 0, 0}, waist = {-0.15, 0, 0}, rs = {2.5, 0, -0.55}, ls = {2.5, 0, 0.55}, re = {0.7, 0, 0}, le = {0.7, 0, 0}, rh = {0.35, 0, 0.12}, lh = {-0.15, 0, -0.12}, rk = {-0.7, 0, 0}, lk = {-0.3, 0, 0}}
local function hangKid(S, g, t, swing)
  local k = S.stage:FindFirstChild("QuarryKid"); if not k or not g then return end
  local st = gpart(g, "RThumbTip"); if not st then return end
  local D = k:GetAttribute("OutDir") or V3(0, 0, -1); D = V3(D.X, 0, D.Z).Unit
  -- cling on the side the lens sees (25 deg off the camera line so he reads in three-quarter)
  local cp = workspace.CurrentCamera.CFrame.Position - st.Position; cp = V3(cp.X, 0, cp.Z)
  if cp.Magnitude > 2 and not S._fixOut then D = (ANG(0, rad(S._outRot or 25), 0) * cp.Unit) end
  local r = math.min(st.Size.X, st.Size.Z) * 0.42
  local sw = (swing or 1) * sin(t * 3.1) * 0.08
  local c = st.Position
  local p = c + D * (r + 1.1) + V3(0, -0.8, 0)
  k:PivotTo(CFrame.lookAt(p, p - D) * ANG(sw, 0, sw * 0.6))
  pose(k, mix(CLING, CLING, 0, t, 2))
end

-- live tuning knobs (workspace attribute GSK = "n1 n2 ..."); returns default when unset
local function knob(i, d)
  local a = workspace:GetAttribute("GSK"); if not a or a == "" then return d end
  local q = {}; for w in a:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end
  return q[i] or d
end
L.knob = knob
-- the kid dangles by both hands from the sword's grip, body hanging straight down, facing faceDir, legs kicking
local DANGLE = {neck = {-0.15, 0, 0}, waist = {0.05, 0, 0}, rs = {3.0, 0, 0.12}, ls = {3.0, 0, -0.12}, re = {0.12, 0, 0}, le = {0.12, 0, 0}}
local function dangleKid(S, g, t, faceDir, kick)
  local k = S.stage:FindFirstChild("QuarryKid"); if not k or not g then return end
  local gp = gripCF(g).Position
  local w = sin(t * 8.5) * (kick or 1)
  local spec = {}; for j, v in pairs(DANGLE) do spec[j] = v end
  spec.rs = {knob(13, 3.0), 0, knob(14, -0.35)}; spec.ls = {knob(13, 3.0), 0, -knob(14, -0.35)}
  face(k, "shocked")
  spec.rh = {0.35 + 0.4 * w, 0, 0.12}; spec.lh = {-0.1 - 0.4 * w, 0, -0.12}
  spec.rk = {-0.35 - 0.45 * math.max(0, w), 0, 0}; spec.lk = {-0.35 - 0.45 * math.max(0, -w), 0, 0}
  pose(k, spec)
  local F = V3(faceDir.X, 0, faceDir.Z).Unit
  local sw = sin(t * 2.7) * 0.05
  local R = CFrame.lookAt(V3(), F) * ANG(sw, 0, sw * 0.6)
  local off = S._kOff or V3(0, 3.4, 0)
  local piv = CF(gp - R:VectorToWorldSpace(off)) * R
  k:PivotTo(piv)
  local lh, rh = k:FindFirstChild("LeftHand", true), k:FindFirstChild("RightHand", true)
  if lh and rh then
    local o = piv:PointToObjectSpace((lh.Position + rh.Position) / 2)
    if o.Magnitude < 8 then S._kOff = o end
  end
end
L.dangleKid = dangleKid
-- lean the held thumb toward -Z (the camera side) by tilt degrees, then slide the hand so the thumb-tip stone centre sits at target
local function tiltWrist(g, wr, tilt, target, tiltZ)
  local root = g.Root.CFrame
  local W = root * wr
  local W2 = CF(W.Position) * ANG(0, 0, rad(tiltZ or 0)) * ANG(-rad(tilt), 0, 0) * (W - W.Position)
  HG.wrists[g] = {R = root:ToObjectSpace(W2)}; HG.pose(g, {sit = 0, rightArm = "rise", rise = 0.5})
  local st = gpart(g, "RThumbTip")
  local W3 = W2 + (target - st.Position)
  return root:ToObjectSpace(W3)
end
L.tiltWrist = tiltWrist
-- slide the sword part-way out of the thumb-tip along its own axis (re-fastened so it rides the thumb)
local function pullSword(g, d)
  local sp = gpart(g, "Splinter"); if not sp or d == 0 then return end
  local j = sp:FindFirstChild("Fastener"); if not j or not j.Part0 then return end
  j.Enabled = false; sp.Anchored = true
  sp.CFrame = sp.CFrame * CF(0, d, 0)
  j.C0 = j.Part0.CFrame:ToObjectSpace(sp.CFrame); j.Enabled = true; sp.Anchored = false
end
L.pullSword = pullSword

-- ===== client-local effects =====
local function fx(S) local f = S.stage:FindFirstChild("ClientFX"); if not f then f = Instance.new("Folder"); f.Name = "ClientFX"; f.Parent = S.stage end; return f end
local function birds(S, origin, n, seed)
  local f = fx(S); local list = {}
  local rng = Random.new(seed or 3)
  for i = 1, n do
    local b = Instance.new("Model"); b.Name = "Bird"; b.Parent = f
    local body = K.part(b, "Body", V3(0.8, 0.5, 1.6), CF(origin), C(40, 38, 44), Enum.Material.SmoothPlastic)
    local w1 = K.part(b, "WingL", V3(2.2, 0.12, 1), CF(origin), C(54, 50, 58), Enum.Material.SmoothPlastic)
    local w2 = K.part(b, "WingR", V3(2.2, 0.12, 1), CF(origin), C(54, 50, 58), Enum.Material.SmoothPlastic)
    list[i] = {b = b, o = origin + V3(rng:NextNumber(-60, 60), rng:NextNumber(-10, 20), rng:NextNumber(-40, 40)), d = V3(rng:NextNumber(-1, 1), rng:NextNumber(0.6, 1.4), rng:NextNumber(-1, 0.2)).Unit, v = rng:NextNumber(14, 26), ph = rng:NextNumber(0, 6), s = rng:NextNumber(1.6, 3)}
  end
  return list
end
local function birdsUpdate(list, lt, t0)
  for _, q in ipairs(list) do
    local tt = math.max(0, lt - (t0 or 0))
    local p = q.o + q.d * q.v * tt * (1 + tt * 0.4)
    local flap = sin(lt * 18 + q.ph) * 0.7
    local base = CFrame.lookAt(p, p + q.d) * CF(0, 0, 0)
    q.b.Body.Size = V3(0.8, 0.5, 1.6) * q.s; q.b.Body.CFrame = base
    q.b.WingL.Size = V3(2.2, 0.12, 1) * q.s; q.b.WingL.CFrame = base * CF(-1.1 * q.s, 0, 0) * ANG(0, 0, flap) * CF(-0.0, 0, 0)
    q.b.WingR.Size = V3(2.2, 0.12, 1) * q.s; q.b.WingR.CFrame = base * CF(1.1 * q.s, 0, 0) * ANG(0, 0, -flap)
    local vis = tt > 0 and 0 or 1
    q.b.Body.Transparency = vis; q.b.WingL.Transparency = vis; q.b.WingR.Transparency = vis
  end
end
local function emitterAt(S, name, pos, o)
  local p = K.part(fx(S), name, o.box or V3(1, 1, 1), CF(pos), C(255, 255, 255), Enum.Material.SmoothPlastic); p.Transparency = 1
  local e = K.emitter(p, name, o)
  return e, p
end
-- the coin river: coins travel a polyline from the vault door down the stairs and across the square
local RIVER = {O + V3(0, 13.2, -103), O + V3(0, 12.6, -92), O + V3(0, 12.2, -77.5), O + V3(0, 0.9, -54), O + V3(-6, 0.8, -36), O + V3(4, 0.8, -18), O + V3(-2, 0.8, 0), O + V3(2, 0.8, 16), O + V3(0, 0.8, 34)}
local RLEN, SEG = 0, {}
for i = 1, #RIVER - 1 do local l = (RIVER[i + 1] - RIVER[i]).Magnitude; SEG[i] = {RIVER[i], RIVER[i + 1], RLEN, l}; RLEN += l end
local function riverAt(s)
  s = clamp(s, 0, RLEN - 0.01)
  for _, sg in ipairs(SEG) do if s <= sg[3] + sg[4] then local u = (s - sg[3]) / sg[4]; return sg[1]:Lerp(sg[2], u), (sg[2] - sg[1]).Unit end end
  return RIVER[#RIVER], V3(0, 0, 1)
end
local function coinRiver(S, n, seed)
  local f = fx(S); local list = {}
  local rng = Random.new(seed or 9)
  local gold = {C(250, 206, 72), C(236, 186, 60), C(255, 222, 110), C(214, 160, 44)}
  for i = 1, n do
    local c = Instance.new("Part"); c.Name = "Coin"; c.Shape = Enum.PartType.Cylinder; c.Size = V3(0.16, 0.95, 0.95)
    c.Material = Enum.Material.Metal; c.Color = gold[rng:NextInteger(1, 4)]; c.Reflectance = 0.25
    c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.CanTouch = false; c.CastShadow = false; c.Parent = f
    list[i] = {p = c, s0 = rng:NextNumber(-RLEN * 1.4, 0), w = rng:NextNumber(-1, 1), h = rng:NextNumber(0, 1), sp = rng:NextNumber(26, 34), rot = V3(rng:NextNumber(-6, 6), rng:NextNumber(-6, 6), rng:NextNumber(-6, 6)), ph = rng:NextNumber(0, 6)}
  end
  return list
end
-- k = how far the river front has run (studs); width grows on the square
local function riverUpdate(list, lt, front)
  for _, q in ipairs(list) do
    local s = q.s0 + lt * q.sp
    if s < 0 or s > front then q.p.Transparency = 1 else
      q.p.Transparency = 0
      local p, d = riverAt(s)
      local onSquare = p.Y < 2
      local width = onSquare and (8 + math.min(18, (s - 60) * 0.25)) or 9
      local side = d:Cross(V3(0, 1, 0)).Unit
      local bob = abs(sin(lt * 9 + q.ph)) * (onSquare and 1.2 or 2.6) * q.h
      q.p.CFrame = CF(p + side * q.w * width + V3(0, 0.4 + q.h * (onSquare and 1.6 or 2.4) + bob, 0)) * ANG(q.rot.X * lt + q.ph, q.rot.Y * lt, q.rot.Z * lt)
    end
  end
end
-- a gold body under the coins (the river's mass): stretched gold slabs along the path, revealed with the front
local function riverBody(S)
  local f = fx(S); local list = {}
  for i, sg in ipairs(SEG) do
    local a, b = sg[1], sg[2]
    local onSquare = a.Y < 2 and b.Y < 2
    local p = Instance.new("Part"); p.Name = "GoldFlow"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
    p.Material = Enum.Material.Metal; p.Color = C(232, 180, 56); p.Reflectance = 0.2; p.Parent = f
    local tex = Instance.new("Texture"); tex.Texture = "rbxasset://textures/particles/sparkles_main.dds"; tex.StudsPerTileU = 2; tex.StudsPerTileV = 2; tex.Face = Enum.NormalId.Top; tex.Color3 = C(255, 240, 170); tex.Transparency = 0.3; tex.Parent = p
    list[i] = {p = p, a = a, b = b, s0 = sg[3], l = sg[4], w = onSquare and 16 or 18}
  end
  return list
end
local function riverBodyUpdate(list, front, swell)
  for _, q in ipairs(list) do
    local u = clamp((front - q.s0) / q.l, 0, 1)
    if u <= 0 then q.p.Transparency = 1 else
      q.p.Transparency = 0
      local e = q.a:Lerp(q.b, u)
      local mid = (q.a + e) / 2
      local len = math.max(0.5, (e - q.a).Magnitude)
      local th = 1.2 + (swell or 0)
      q.p.Size = V3(q.w + (swell or 0) * 6, th, len + 2)
      q.p.CFrame = CFrame.lookAt(mid + V3(0, th / 2 - 0.2, 0), e + V3(0, th / 2 - 0.2, 0))
    end
  end
end

-- hide townsfolk standing right in front of the lens (crowd members within r studs of the camera)
local CROWDF
-- the hidden set lives in _G: the director re-requires this module at every stage
_G.GS_HID = _G.GS_HID or {}
local function setHidden(m, on) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = on and 1 or 0 end end end
_G.GS_BOX = _G.GS_BOX or {}
local function unhideAll()
  for m, v in pairs(_G.GS_HID) do if v then setHidden(m, false) end end; _G.GS_HID = {}
  for m in pairs(_G.GS_BOX) do if m:IsA("BasePart") then m.LocalTransparencyModifier = 0 else setHidden(m, false) end end; _G.GS_BOX = {}
end
-- hide every townsperson inside a box (x0,z0)-(x1,z1) relative to the square (e.g. where the horse team stands)
local function hideBox(x0, z0, x1, z1)
  local cr = K.root():FindFirstChild("Crowd"); if not cr then return end
  for _, m in ipairs(cr:GetChildren()) do
    local h = m:FindFirstChild("Head") or m.PrimaryPart
    if h then local d = h.Position - O; if d.X > x0 and d.X < x1 and d.Z > z0 and d.Z < z1 then _G.GS_BOX[m] = true; setHidden(m, true) end end
  end
end
local function clearCam(S, cf, r, V)
  CROWDF = (CROWDF and CROWDF.Parent) and CROWDF or K.root():FindFirstChild("Crowd")
  if not CROWDF then return end
  local cp, lv = cf.Position, cf.LookVector
  local cosA = math.cos(math.rad(math.min(80, (V or 60) / 2 + 12)))
  for _, m in ipairs(CROWDF:GetChildren()) do
    local h = m:FindFirstChild("Head") or m.PrimaryPart
    if h and not _G.GS_BOX[m] then
      local d = h.Position - cp; local dist = d.Magnitude
      local near = dist < math.min(5.5, r) or (dist < r and d:Dot(lv) > cosA * dist)
      if near ~= (_G.GS_HID[m] or false) then
        _G.GS_HID[m] = near
        for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = near and 1 or 0 end end
      end
    end
  end
end
-- ===== shot factory =====
local PAD = 0.3
local function mk(n, light, fn, o)
  o = o or {}
  local t0, t1 = K.LS[n - 700], K.LS[n - 699]
  local PD = (n <= 703) and PAD or 0.15
  L[n] = {t0 = t0 - PD, t1 = t1 + PD, light = light, settle = o.settle or 2, need = o.need, quick = o.quick, far = o.far or 0.2, focusR = o.focusR or 60,
    focus = function(t, S) local d = o.focus; if type(d) == "function" then return d(t - t0, t1 - t0, S) end; return d or 80 end,
    init = function(S)
      pcall(function() workspace.Terrain.Decoration = false end)
      unhideAll()
      -- client-only FX live in Stage.ClientFX, which the server's stage clear never removes: start every shot clean
      do local old = S.stage and S.stage:FindFirstChild("ClientFX"); if old then old:Destroy() end end
      do local g0 = S.stage and S.stage:FindFirstChild("HillGiant"); if g0 then HG.wrists[g0] = nil end end
      if o.box then hideBox(o.box[1], o.box[2], o.box[3], o.box[4]) end
      if o.hideGiant then
        local g0 = S.stage and S.stage:FindFirstChild("HillGiant")
        if g0 then for _, d in ipairs(g0:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = 1; _G.GS_BOX[d] = true end end end
      end
      S._wr = nil; S._treesGone = nil; S._f0key = nil; S._kOff = nil
      K.light(light, o.over)
      if o.init then o.init(S, t1 - t0, t0) end
    end,
    update = function(t, k, S)
      K.light(light, S._over or o.over)
      local a, b, c = fn(t - t0, t1 - t0, S, t)
      for _, m in ipairs(S.stage:GetChildren()) do
        if m:GetAttribute("IsKid") and KIDFACE[m] == nil then kidFace(m, m:GetAttribute("HeroFace") or "overlooked") end
      end
      local ca = workspace:GetAttribute("GSCAM")
      if ca and ca ~= "" then local q = {}; for w in ca:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end; a, b, c = look(V3(q[1], q[2], q[3]), V3(q[4], q[5], q[6])), q[7] or 60, 0.001 end
      if a then clearCam(S, a, o.clear or 9, b) end
      return a, b, c
    end}
  return L[n]
end
L.mk = mk
local function act(S, n) return S.stage:FindFirstChild(n, true) end
local function mark(S, key) local m = S.stage:FindFirstChild("Marks"); return m and m:GetAttribute(key) end
local function wind(w, yaw, ph) pcall(W.wind, w, yaw, ph) end

-- ===================== SHOTS =====================
-- 701 FRAME 0: the kid hangs on the rising thumb above the rooftops, the hill half sat up behind the wall, the king small below
local function holdWrist(g, rise)
  HG.pose(g, {sit = 0, rightArm = "rise", rise = rise})
  local palm = gpart(g, "Palm")
  return g.Root.CFrame:ToObjectSpace(palm.WorldCFrame) * CF(0, -10, 20)
end
L.holdWrist = holdWrist
mk(701, "gs_f0", function(lt, dur, S, t)
  -- the thumb leans 75 deg west so the half-pulled sword sticks out sideways and the kid dangles from its grip in open air;
  -- camera north of the kid, low, looking up past him at the half-risen face (title band = clear sky)
  local g = giant(S)
  local key = table.concat({knob(1, 0), knob(2, 50), knob(3, -6), knob(11, 75)}, ",")
  if g and S._f0key ~= key then
    S._f0key = key; S._wr = nil; HG.wrists[g] = nil
    S._wr = {R = tiltWrist(g, holdWrist(g, 0.5), knob(1, 0), O + V3(6, knob(2, 50), knob(3, -6)), knob(11, 75))}
  end
  g = gpose(S, {sit = knob(4, 0.6) + 0.035 * sm(0, 1.4, lt), slide = knob(5, 0.65) + 0.06 * sm(0, 1.4, lt), rightArm = "rise", rise = 0.5, blink = 0.1, headPitch = knob(7, -25), headYaw = knob(6, -70), brow = 0.35})
  pullSword(g, knob(12, 2.5))
  -- Oak3 would sit right over his eye from this angle
  for _, n in ipairs({"Oak3", "Turf3"}) do local tr = g and g:FindFirstChild(n, true); if tr then for _, d in ipairs(tr:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end end; if tr:IsA("BasePart") then tr.LocalTransparencyModifier = 1 end end end
  local fy = rad(knob(8, 180))
  dangleKid(S, g, t, V3(math.sin(fy), 0, math.cos(fy)), 1)
  crowd(t, "gasp")
  local cam = O + V3(-8, 46, -40) + V3(0.4, -0.6, 1.2) * sm(-0.3, 1.3, lt)
  return look(cam, O + V3(-1, 92, 48)), 76, 0.002
end, {settle = 3})

-- 702 the king charges one coin: low push-in past the bucket rim at the booth, the queue behind
mk(702, "gs_noon", function(lt, dur, S, t)
  local kg = act(S, "King")
  if kg then pose(kg, mix(P.hero, {ls = {0.9 + 0.35 * sin(t * 11), 0, -0.25}, le = {1.2, 0, 0}, rs = {0.4, 0, 0.3}, neck = {0.1, 0, 0}}, 1, t, 2)); face(kg, "smug") end
  crowd(t, "idle")
  local tgt = O + V3(13.6, 5.4, 2.2)
  local cam = (O + V3(9.4, 4.3, 13.0)):Lerp(O + V3(10.1, 4.7, 10.2), sm(-0.5, dur + 0.5, lt))
  return look(cam, tgt), 50, 0.002
end)

-- 703 to pull the sword from the stone: crane down from the bunting onto the hilt, crowd ringed round, castle behind
mk(703, "gs_noon", function(lt, dur, S, t)
  crowd(t, "idle")
  local u = sm(-0.5, dur + 0.5, lt)
  local cam = (O + V3(22, 40, 34)):Lerp(O + V3(10, 11, 16), u)
  return look(cam, O + V3(0, lerp(4, 10, u), lerp(-12, 0, u))), 52, 0.002
end)

-- 704 that stone is not a stone: macro slide over the granite, the slate nail edge and faint ridges
mk(704, "gs_noon", function(lt, dur, S, t)
  -- the slate nail is on the east-north-east side: slow macro slide up across the nail and its pale rim to the dome
  local u = sm(-0.5, dur + 0.5, lt)
  local cam = (O + V3(16.5, 5.2, -16.5)):Lerp(O + V3(15.5, 6.6, -15.2), u)
  return look(cam, (O + V3(3, 4.0, -2)):Lerp(O + V3(3, 5.2, -2), u)), 46, 0.001
end, {init = function(S) emitterAt(S, "Motes", O + V3(0, 5, 0), {box = V3(10, 6, 10), rate = 20, col = C(255, 244, 220), s0 = 0.12, s1 = 0.08, a0 = 0.2, a1 = 0.5, l0 = 3, l1 = 5, v0 = 0.1, v1 = 0.4, shape = Enum.ParticleEmitterShape.Box, le = 0.6}) end})

-- 705 nobody has moved the sword in a thousand years: top-down slowly rotating over the worn ring, the queue, the crowd
mk(705, "gs_noon", function(lt, dur, S, t)
  crowd(t, "idle")
  local a = rad(20) + lt * 0.12
  local up = V3(sin(a), 0, -cos(a))
  local h = lerp(78, 62, sm(-0.5, dur + 0.5, lt))
  return CFrame.lookAt(O + V3(0, h, 0.01), O, up), 48, 0.001
end)

-- 706 the blacksmith pulled so hard: low from the cobbles, heaving on the hilt
mk(706, "gs_noon", function(lt, dur, S, t)
  local s = act(S, "Blacksmith")
  if s then
    local b = sin(t * 9) * 0.5 + 0.5
    local A = 1.75
    local HV = {waist = {-0.32 - 0.08 * b, 0, 0}, neck = {-0.2, 0, 0}, rs = {A + 0.06 * b, 0, 0.1}, ls = {A + 0.06 * b, 0, -0.1}, re = {0.15, 0, 0}, le = {0.15, 0, 0}, rh = {0.45, 0, 0.1}, lh = {-0.15, 0, -0.1}, rk = {-0.35, 0, 0}, lk = {-0.15, 0, 0}}
    pose(s, mix(HV, HV, 0, t, 3)); face(s, "angry")
  end
  local kg = act(S, "King"); if kg then pose(kg, mix(P.laugh, P.laugh2, sin(t * 6) * 0.5 + 0.5, t, 1)); face(kg, "laugh") end
  crowd(t, "cheer")
  local cam = (O + V3(9, 5, 14)):Lerp(O + V3(8, 5.3, 12.6), sm(-0.5, dur + 0.5, lt))
  return look(cam, O + V3(0, 10.2, 2.5)), 46, 0.004
end)

-- 707 his boots came off: wide, locked; he flies backward out of them, the boots stay on the step
mk(707, "gs_noon", function(lt, dur, S, t)
  local s = act(S, "Blacksmith")
  if s then
    local u = clamp((lt + 0.2) / 1.1, 0, 1)
    local p = (O + V3(0, 3, 6.6)):Lerp(O + V3(0, 0.6, 21), u) + V3(0, sin(u * pi) * 6, 0)
    local hip = s:GetAttribute("Hip") or 3
    s:PivotTo(CFrame.lookAt(p + V3(0, hip, 0), p + V3(0, hip, -10)) * ANG(rad(-70) * u, 0, 0))
    pose(s, mix(P.heave, P.tumble, sm(0, 0.3, u), t, 3)); face(s, "shock")
  end
  local kg = act(S, "King"); if kg then pose(kg, mix(P.laugh, P.laugh2, sin(t * 9) * 0.5 + 0.5, t, 1)); face(kg, "laugh") end
  crowd(t, "laugh")
  return look(O + V3(19, 5, 24), O + V3(0, 4.5, 9)), 56, 0.002
end, {clear = 17})

-- 708 the prince tied on twenty horses: tracking down the team from the smug prince
mk(708, "gs_noon", function(lt, dur, S, t)
  local pr = act(S, "Prince"); if pr then pose(pr, mix(P.cool, P.cool, 0, t, 4)); face(pr, "smug") end
  crowd(t, "idle")
  local u = sm(-0.5, dur + 0.5, lt)
  local cam = (O + V3(-2, 4.5, 20)):Lerp(O + V3(-40, 7, 24), u)
  return look(cam, O + V3(lerp(-8, -48, u), 4.5, 0)), 50, 0.002
end, {box = {-75, -16, -12, 16}})

-- 709 and all twenty sat down: side-on wide, a domino of horses sitting row by row; the prince's face drops
mk(709, "gs_noon", function(lt, dur, S, t)
  local team = act(S, "Team")
  if team then
    for _, h in ipairs(team:GetChildren()) do
      if h:IsA("Model") and h.Name == "Horse" then
        local row = h:GetAttribute("Row") or 0
        local s = sm(0.05 + row * 0.2, 0.45 + row * 0.2, lt)
        if h:GetAttribute("S") ~= s then
          h:SetAttribute("S", s)
          local base = h:GetAttribute("Base") or h:GetPivot(); h:SetAttribute("Base", base)
          h:PivotTo(base * CF(0, -2.1 * s, 0))
          local spec = {Body = {0.55 * s, 0, 0}, HindL = {1.25 * s, 0, 0}, HindR = {1.25 * s, 0, 0}, HindLKnee = {-1.9 * s, 0, 0}, HindRKnee = {-1.9 * s, 0, 0}, HindLFoot = {0.9 * s, 0, 0}, HindRFoot = {0.9 * s, 0, 0}, FrontL = {-0.5 * s, 0, 0}, FrontR = {-0.5 * s, 0, 0}, Neck = {-0.25 * s, 0, 0}}
          if running() then local mm = motors(h); for k, v in pairs(spec) do if mm[k] then mm[k].Transform = ANG(v[1], v[2], v[3]) end end else CA.poseRig(h, spec, "Root") end
        end
      end
    end
  end
  local pr = act(S, "Prince"); if pr then local d = sm(0.6, 1.3, lt); pose(pr, mix(P.cool, P.gasp, d, t, 4)); face(pr, d > 0.5 and "shock" or "smug") end
  crowd(t, lt > 0.8 and "laugh" or "idle")
  -- head-on down the team from the west end: the rows recede to the stone, the domino sits toward camera
  local cam = (O + V3(-73.5, 7.6, 7.2)):Lerp(O + V3(-71.5, 7.3, 6.4), sm(-0.5, dur + 0.5, lt))
  return look(cam, O + V3(-38, 3, 0)), 62, 0.002
end, {box = {-75, -16, -12, 16}})

-- 710 every time someone pulls: over the queue, push to the farmer heaving on the hilt
mk(710, "gs_noon", function(lt, dur, S, t)
  local f = act(S, "Puller"); if f then pose(f, mix(P.heave, P.tug, sin(t * 6) * 0.5 + 0.5, t, 5)); face(f, "angry") end
  crowd(t, "cheer")
  local u = sm(-0.5, dur + 0.5, lt)
  local cam = (O + V3(-2.5, 7.5, 34)):Lerp(O + V3(-1.5, 8, 18), u)
  return look(cam, O + V3(0, 8.5, 4)), 44, 0.002
end)

-- 711 the green hill groans: from the south wall walk, the hill big and calm; birds burst off it
mk(711, "gs_noon", function(lt, dur, S, t)
  local g = gpose(S, {sit = 0, sigh = 0.5 + 0.5 * sin(lt * 3), blink = 1, rightArm = "buried"})
  if S._birds then birdsUpdate(S._birds, lt, 0.2) end
  local u = sm(-0.5, dur + 0.5, lt)
  -- from high beyond the castle: towers and roofs below, the whole green hill beyond the wall, the bird cloud bursting off it
  return look((O + V3(-60, 150, -300)):Lerp(O + V3(-56, 148, -292), u), O + V3(-15, 95, 180)), 50, 0.003 + 0.004 * sm(0.1, 0.4, lt) * (1 - sm(0.9, 1.4, lt))
end, {init = function(S) S._birds = birds(S, O + V3(-30, 150, 220), 46, 7) end})

-- 712 everybody calls it thunder: townsfolk look up at a cloudless sky, puzzled
mk(712, "gs_noon", function(lt, dur, S, t)
  crowd(t, "puzzle")
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(-24, 2.0, 34)):Lerp(O + V3(-22, 2.2, 31), u), O + V3(-14, 30, 4)), 58, 0.002
end, {clear = 0.01})

-- 713 I haul rocks at the quarry: low tracking beside the kid carrying a rock bigger than his torso, dusty sunbeams
mk(713, "gs_quarry", function(lt, dur, S, t)
  local Q = K.O.quarry
  local k = act(S, "QuarryKid")
  local u = (lt + 0.5) / (dur + 1)
  local p = Q + V3(-8 - u * 9, 0, 40)
  if k then
    local hip = k:GetAttribute("Hip") or 2.6
    local step = sin(t * 7)
    k:PivotTo(CFrame.lookAt(p + V3(0, hip + abs(step) * 0.12, 0), p + V3(-10, hip, 0)))
    pose(k, mix(P.carry, {rh = {0.4 * step, 0, 0.1}, lh = {-0.4 * step, 0, -0.1}, rk = {-0.3 - 0.3 * math.max(0, -step), 0, 0}, lk = {-0.3 - 0.3 * math.max(0, step), 0, 0}, waist = {0.28, 0, 0}, rs = {1.05, 0, -0.42}, ls = {1.05, 0, 0.42}, re = {1.25, 0, 0}, le = {1.25, 0, 0}}, 0.6, t, 6)); face(k, "determined")
    local rock = act(S, "Rock"); local ut = k:FindFirstChild("UpperTorso")
    if rock and ut then rock.CFrame = ut.CFrame * CF(0, -0.2, -2.0) end
  end
  return look(p + V3(-7.5, 2.2, 6.5), p + V3(0, 3.0, 0)), 52, 0.004
end, {focus = 9})

-- 714 saving one coin took me all year: slide along the chalk tally wall to the kid pressing his coin to his chest
mk(714, "gs_quarry", function(lt, dur, S, t)
  local Q = K.O.quarry
  local k = act(S, "QuarryKid")
  if k then pose(k, mix(P.palms, {rs = {1.25, 0, -0.55}, re = {1.9, 0, 0}, ls = {1.1, 0, 0.5}, le = {1.9, 0, 0}, neck = {-0.25, 0, 0}}, 0.8, t, 7)); face(k, "overlooked")
    local c = act(S, "Coin"); local h = k:FindFirstChild("RightHand"); if c and h then c.CFrame = h.CFrame * CF(0, -0.3, -0.45) * ANG(0, 0, rad(90)) end end
  local u = sm(-0.5, dur + 0.5, lt)
  local cam = (Q + V3(52, 9.5, -14)):Lerp(Q + V3(40.5, 6.2, -12.5), u)
  return look(cam, (Q + V3(46, 9, -24)):Lerp(Q + V3(35.8, 4.6, -19.2), u)), 44, 0.002
end, {focus = 9})

-- 715 I paid the king: macro on the bucket rim, the coin drops in, the king's grin behind
mk(715, "gs_noon", function(lt, dur, S, t)
  local kg = act(S, "King"); if kg then pose(kg, mix(P.hero, {ls = {0.7, 0, -0.15}, le = {1.0, 0, 0}, neck = {0.15, 0, 0}}, 1, t, 2)); face(kg, "smug") end
  local kd = act(S, "QuarryKid"); if kd then pose(kd, mix(P.point, {rs = {1.4, 0, 0.1}, re = {0.2, 0, 0}}, 1, t, 3)); face(kd, "determined") end
  local b = act(S, "CoinBucket")
  local bp = b and b:FindFirstChild("Bucket") and b.Bucket.Position or O + V3(12, 4.5, 3)
  local coin = act(S, "PaidCoin")
  if coin then local u = sm(0.0, 0.5, lt); coin.CFrame = CF((bp + V3(0, 3.4, 0.4)):Lerp(bp + V3(0, 0.9, 0), u)) * ANG(lt * 9, 0, rad(90)); coin.Transparency = (lt > 0.62) and 1 or 0 end
  crowd(t, "idle")
  local kp = kg and kg:FindFirstChild("Head") and kg.Head.Position or bp + V3(-1.5, 1.5, -1.5)
  return look(bp + V3(knob(9, 1.0), knob(10, 1.4), knob(11, 3.6)), (bp + V3(0, 0.6, 0)):Lerp(kp, 0.55)), 44, 0.001
end, {init = function(S) local c = K.part(fx(S), "PaidCoin", V3(0.14, 0.9, 0.9), CF(), C(240, 196, 64), Enum.Material.Metal, Enum.PartType.Cylinder); c.Reflectance = 0.3 end, focus = 4})

-- the kid stands on the lower tread, chest against the stone's south face (the visible dome is wider than the old mark)
local function hugKid(S)
  local kd = act(S, "QuarryKid"); if not kd then return nil end
  local p = O + V3(0.2, knob(2, 4.1), knob(1, 9.0))
  kd:PivotTo(CFrame.lookAt(p, p + V3(0, 0, -10)))
  return kd
end
L.hugKid = hugKid
-- 716 and grabbed the stone: low wide; the kid hugs the stone itself; the queue laughs
mk(716, "gs_noon", function(lt, dur, S, t)
  local kd = hugKid(S); if kd then pose(kd, mix(P.hugstone, P.hugstone, 0, t, 3)); face(kd, "determined") end
  local kg = act(S, "King"); if kg then pose(kg, mix(P.laugh, P.laugh2, sin(t * 8) * 0.5 + 0.5, t, 1)); face(kg, "laugh") end
  crowd(t, "laugh")
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(10, 2.2, 22)):Lerp(O + V3(9, 2.4, 20), u), O + V3(0, 4.5, 7)), 54, 0.002
end)

-- 717 the stone was warm: macro on the rope-wrapped hands, a heat shimmer and thin steam
mk(717, "gs_noon", function(lt, dur, S, t)
  local kd = hugKid(S)
  if kd then
    kd:PivotTo(kd:GetPivot() + V3(0, 0, knob(12, 1.0)))
    local PALMS = {waist = {-0.1, 0, 0}, neck = {-0.25, 0, 0}, rs = {knob(13, 1.45), 0, -0.2}, ls = {knob(13, 1.45), 0, 0.2}, re = {0.25, 0, 0}, le = {0.25, 0, 0}, rh = {0.1, 0, 0}, lh = {-0.1, 0, 0}}
    pose(kd, mix(PALMS, PALMS, 0, t * 0.5, 3))
  end
  local h = kd and kd:FindFirstChild("RightHand")
  local hp = h and h.Position or O + V3(1, 4, 5)
  local u = sm(-0.5, dur + 0.5, lt)
  return look((hp + V3(knob(3, 2.6), knob(4, 1.6), knob(5, 1.0))):Lerp(hp + V3(knob(3, 2.6) * 0.8, knob(4, 1.6) * 0.8, knob(5, 1.0) * 0.8), u), hp + V3(-0.5, -0.1, -0.3)), 36, 0.001
end, {init = function(S)
  emitterAt(S, "Steam", O + V3(0, 5.5, 8.2), {box = V3(6, 2, 2), rate = 26, col = C(255, 255, 255), s0 = 0.5, s1 = 1.8, a0 = 0.75, a1 = 0.9, l0 = 1.2, l1 = 2.2, v0 = 0.6, v1 = 1.4, acc = V3(0, 1.4, 0), shape = Enum.ParticleEmitterShape.Box, li = 0.5})
  emitterAt(S, "Shimmer", O + V3(0, 6, 7.8), {box = V3(5, 1, 1), rate = 40, col = C(255, 230, 200), s0 = 0.08, s1 = 0.05, a0 = 0.4, a1 = 0.7, l0 = 0.6, l1 = 1.0, v0 = 1.5, v1 = 2.5, acc = V3(0, 2, 0), shape = Enum.ParticleEmitterShape.Box, le = 0.8})
end, focus = 3})

-- 718 rocks are never warm: the kid's face, puzzled, a slight push
mk(718, "gs_noon", function(lt, dur, S, t)
  local kd = hugKid(S); if kd then pose(kd, mix(P.hugstone, {neck = {0.2, knob(6, -0.7), 0}, waist = {-0.3, 0.15, 0}, rs = {1.35, 0, -0.45}, ls = {1.35, 0, 0.45}, re = {1.0, 0, 0}, le = {1.0, 0, 0}}, sm(0, 0.6, lt), t, 3)); face(kd, "overlooked") end
  crowd(t, "laugh")
  local hd = kd and kd:FindFirstChild("Head"); local hp = hd and hd.Position or O + V3(0, 5, 5.6)
  local u = sm(-0.5, dur + 0.5, lt)
  return look((hp + V3(knob(7, 6), 0.3, knob(8, -1.8))):Lerp(hp + V3(knob(7, 6) * 0.8, 0.25, knob(8, -1.8) * 0.8), u), hp + V3(0, 0.05, 0)), 36, 0.001
end, {focus = 3.5})

-- 719 the hill groaned again: long lens from the square past the stone to the hill; a tree on it sways
mk(719, "gs_noon", function(lt, dur, S, t)
  local g = gpose(S, {sit = 0.02 * (0.5 + 0.5 * sin(lt * 5)), sigh = 0.6 + 0.4 * sin(lt * 4), blink = 1, rightArm = "buried"})
  if S._birds then birdsUpdate(S._birds, lt, 0.3) end
  crowd(t, "gasp")
  -- from north of the stone: the sword-stone in the foreground, the hill beyond the roofs (the link)
  return look((O + V3(-12, 8.5, -24)):Lerp(O + V3(-11.5, 8.6, -22.5), sm(-0.5, dur + 0.5, lt)), O + V3(-4, 40, 200)), 44, 0.003
end, {init = function(S) S._birds = birds(S, O + V3(-30, 150, 220), 30, 11) end})

-- 720 that groan was never thunder: over his shoulder toward the hill, eyes wide
mk(720, "gs_noon", function(lt, dur, S, t)
  local kd = hugKid(S)
  if kd then pose(kd, mix(P.hugstone, {neck = {0.25, 2.4 * 0.5, 0}, waist = {-0.2, 0.5, 0}, rs = {1.3, 0, -0.4}, ls = {1.3, 0, 0.4}, re = {1.0, 0, 0}, le = {1.0, 0, 0}}, sm(0, 0.5, lt), t, 3)); face(kd, "shocked") end
  local hd = kd and kd:FindFirstChild("Head"); local hp = hd and hd.Position or O + V3(0, 5, 5.6)
  local u = sm(-0.5, dur + 0.5, lt)
  return look((hp + V3(-2.2, 1.5, -3.2)):Lerp(hp + V3(-1.5, 1.0, -2.3), u), hp + V3(0, -0.1, 0)), 44, 0.001
end, {focus = 3})

-- 721 it was the stone saying "ouch": the stone flinches; dust jumps from the cracks; the sword quivers
mk(721, "gs_noon", function(lt, dur, S, t)
  local fl = sm(1.0, 1.12, lt) * (1 - sm(1.12, 1.5, lt))
  local g = gpose(S, {sit = 0, blink = 1, rightArm = "rise", rise = 0.012 * fl})
  local kd = hugKid(S); if kd then pose(kd, mix(P.hugstone, P.recoil, sm(1.05, 1.3, lt), t, 3)); face(kd, "shocked") end
  if lt > 1.0 and not S._puffed then S._puffed = true; local e = act(S, "Puff"); e = e and (e:IsA("ParticleEmitter") and e or e:FindFirstChildOfClass("ParticleEmitter")); if e then e:Emit(60) end end
  crowd(t, lt > 1.1 and "gasp" or "idle")
  local cam = (O + V3(8, 1.8, 15)):Lerp(O + V3(6.2, 2.4, 12), sm(1.0, 1.15, lt))
  return look(cam, O + V3(0, 5, 0)), 44, 0.002 + 0.03 * fl
end, {init = function(S) local e = emitterAt(S, "Puff", O + V3(0, 0.6, 0), {box = V3(14, 0.5, 14), rate = 0, col = C(222, 208, 186), s0 = 1, s1 = 3.5, a0 = 0.4, a1 = 0.85, l0 = 0.8, l1 = 1.6, v0 = 4, v1 = 9, spread = 40, shape = Enum.ParticleEmitterShape.Box}); S._puffed = false end})

-- 722 I didn't pull out the sword: tilt down from the untouched hilt to his hands on the stone
mk(722, "gs_noon", function(lt, dur, S, t)
  local kd = hugKid(S); if kd then pose(kd, mix(P.hugstone, P.hugstone, 0, t, 3)); face(kd, "determined") end
  crowd(t, "gasp")
  local u = sm(-0.4, dur + 0.3, lt)
  return look((O + V3(4.2, 12.5, 5.2)):Lerp(O + V3(4.8, 6.8, 12), u), (O + V3(0, 12, 0)):Lerp(O + V3(0, 5.2, 7.6), u)), 42, 0.001
end)

-- 723 I pulled out the whole stone: low; the stone lifts out of the cobbles; cracks run; setts pop
mk(723, "gs_noon", function(lt, dur, S, t)
  local r = 0.05 * sm(0.2, dur + 0.5, lt)
  local g = gpose(S, {sit = 0, blink = 1, rightArm = "rise", rise = r})
  local kd = hugKid(S); if kd then pose(kd, mix(P.heave, P.hugstone, 0.4, t, 3)); face(kd, "determined") end
  if S._setts then for i, q in ipairs(S._setts) do local u = clamp(lt - q.d, 0, 1.2); q.p.CFrame = CF(q.o + q.v * u + V3(0, -6 * u * u, 0)) * ANG(u * q.r.X, u * q.r.Y, 0); q.p.Transparency = (lt < q.d) and 1 or 0 end end
  crowd(t, "gasp")
  return look(O + V3(10, 1.2, 15), O + V3(0, 6, 3)), 52, 0.006
end, {init = function(S)
  local rng = Random.new(5); S._setts = {}
  for i = 1, 26 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(7, 11)
    local p = K.part(fx(S), "Sett", V3(1.4, 0.6, 1.0), CF(), C(176, 166, 150), Enum.Material.Cobblestone)
    S._setts[i] = {p = p, o = O + V3(sin(a) * r, 0.3, cos(a) * r), v = V3(sin(a) * rng:NextNumber(2, 6), rng:NextNumber(4, 9), cos(a) * rng:NextNumber(2, 6)), r = V3(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8), 0), d = rng:NextNumber(0.2, 1.2)}
  end
  for i = 0, 7 do local a = rad(i * 45 + 10); K.part(fx(S), "Crack", V3(0.35, 0.06, rng:NextNumber(6, 13)), CFrame.lookAt(O + V3(sin(a) * 11, 0.11, cos(a) * 11), O + V3(sin(a) * 30, 0.11, cos(a) * 30)), C(40, 34, 30), Enum.Material.SmoothPlastic) end
end})

-- 724 the stone rose up with me hanging on: low tilt-up following the rise; the crowd scatters back
mk(724, "gs_noon", function(lt, dur, S, t)
  local r = lerp(0.05, 0.32, sm(-0.3, dur + 0.3, lt))
  local g = gpose(S, {sit = 0, blink = 1, rightArm = "rise", rise = r})
  hangKid(S, g, t, 1)
  local kg = act(S, "King"); if kg then pose(kg, mix(P.gasp, P.gasp, 0, t, 1)); face(kg, "shock") end
  crowd(t, "gasp")
  local gr = gripCF(g).Position
  return look(O + V3(14, 2.2, 26), gr + V3(0, -5, 0)), 58, 0.004
end, {settle = 3})

-- 725 the stone was the tip of a thumb: pull-back crane, the thumb with its slate nail and knuckles rising
mk(725, "gs_noon", function(lt, dur, S, t)
  local r = lerp(0.32, 0.6, sm(-0.3, dur + 0.3, lt))
  local g = gpose(S, {sit = 0, blink = 1, rightArm = "rise", rise = r})
  hangKid(S, g, t, 1)
  crowd(t, "gasp")
  local gr = gripCF(g).Position
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(30, 24, 44)):Lerp(O + V3(52, 40, 86), u), gr + V3(0, -14, 0)), 54, 0.002
end, {settle = 3})

-- 726 behind it came a hand bigger than the church: wide with the church tower for scale, the road heaving
mk(726, "gs_noon", function(lt, dur, S, t)
  local r = lerp(0.6, 0.9, sm(-0.3, dur + 0.3, lt))
  local g = gpose(S, {sit = 0, blink = 1, rightArm = "rise", rise = r})
  hangKid(S, g, t, 1)
  crowd(t, "gasp")
  local u = sm(-0.5, dur + 0.5, lt)
  -- from high over the west roofs: the whole hand towering beside the church bell tower
  return look((O + V3(-126, 72, -57)):Lerp(O + V3(-134, 76, -63), u), O + V3(20, 56, 0)), 58, 0.002
end, {settle = 3})

-- 727 the whole town went (silent): high wide, the crowd frozen round the hand; an apple rolls
mk(727, "gs_noon", function(lt, dur, S, t)
  local g = gpose(S, {sit = 0, blink = 1, rightArm = "rise", rise = 0.9})
  hangKid(S, g, t, 0.3)
  crowd(t, "frozen")
  local ap = act(S, "Apple"); if ap then ap.CFrame = CF(O + V3(16 - lt * 3.5, 0.45, -14 + lt * 1.2)) * ANG(0, 0, lt * 7) end
  return look(O + V3(65, 62, -55), O + V3(0, 8, 2)), 56, 0.001
end, {init = function(S) K.ball(fx(S), "Apple", 0.9, O + V3(16, 0.45, -14), C(200, 30, 36), Enum.Material.SmoothPlastic) end})

-- 728 silent: static row of frozen faces and the king, bucket tilting; total silence (no camera move)
mk(728, "gs_noon", function(lt, dur, S, t)
  local g = gpose(S, {sit = 0, blink = 1, rightArm = "rise", rise = 0.9})
  hangKid(S, g, t, 0.15)
  local kg = act(S, "King"); if kg then pose(kg, mix(P.frozen, {ls = {0.6 + 0.25 * sm(0, dur, lt), 0, -0.3}, le = {1.2, 0, 0}, neck = {0.45, 0, 0}}, 0.6, nil)); face(kg, "shock") end
  crowd(t, "frozen")
  return look(O + V3(9, 3.9, 13), O + V3(13.4, 6.4, 2.4)), 44, 0
end)

-- 729 THEN THE GREEN HILL SAT UP: extreme low angle from the square, wide; grass and trees sliding; long shadow
mk(729, "gs_noon", function(lt, dur, S, t)
  if not S._wr then local g0 = giant(S); if g0 then S._wr = {R = holdWrist(g0, 0.9)} end end
  local u = sm(-0.2, dur + 0.4, lt)
  local g = gpose(S, {sit = lerp(0.0, 0.62, u), slide = lerp(0, 0.72, u), blink = lerp(1, 0.7, u), rightArm = "rise", rise = 0.9})
  hangKid(S, g, t, 0.6)
  crowd(t, "gasp")
  -- from high north-west of the town: roofs and the packed square below, the whole hill sitting up behind the wall, trees and birds sliding off
  return look((O + V3(-111, 45, -212)):Lerp(O + V3(-104, 43, -197), u), O + V3(-10, 115, 170)), 70, 0.004
end, {settle = 3})

-- 730 the hill was a giant: the face rises, eyes opening; medium from the wall walk
mk(730, "gs_noon", function(lt, dur, S, t)
  if not S._wr then local g0 = giant(S); if g0 then S._wr = {R = holdWrist(g0, 0.9)} end end
  local u = sm(-0.3, dur + 0.3, lt)
  local g = gpose(S, {sit = lerp(0.62, 0.86, u), slide = lerp(0.72, 0.85, u), blink = lerp(0.7, 0.05, sm(0.2, 1.0, lt)), brow = 0.3, headYaw = -20 * u, rightArm = "rise", rise = lerp(0.9, 0.93, u)})
  hangKid(S, g, t, 0.5)
  local hp = headPos(g)
  -- out in front of him (west), a little below the eyes: the face rising into frame, eyes opening
  return look((O + V3(-176, 176, 134)):Lerp(O + V3(-164, 179, 138), u), hp + V3(0, -10, 0)), 54, 0.002
end, {settle = 3})

-- 731 trees slid off his shoulders like crumbs: low on the meadow looking up the shoulder
mk(731, "gs_noon", function(lt, dur, S, t)
  if not S._wr then local g0 = giant(S); if g0 then S._wr = {R = holdWrist(g0, 0.9)} end end
  local u = sm(-0.3, dur + 0.3, lt)
  local g = gpose(S, {sit = lerp(0.86, 0.97, u), slide = lerp(0.85, 1, u), blink = 0.05, headYaw = -20, rightArm = "rise", rise = lerp(0.93, 0.96, u)})
  hangKid(S, g, t, 0.5)
  if S._birds then birdsUpdate(S._birds, lt, -0.2) end
  local sh = gpart(g, "ShoulderR"); local sp = sh and sh.Position or O + V3(0, 160, 120)
  -- low on the meadow west of the wall, past his great stone toes: trees tumbling off the shoulder toward us, the face above
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(-300, 6, 60)):Lerp(O + V3(-292, 7, 64), u), O + V3(-15, 135, 110)), 62, 0.003
end, {settle = 3, init = function(S) S._birds = birds(S, O + V3(20, 170, 150), 24, 13) end})

-- 732 the sword was a splinter in his thumb: over the amber eye to the thumb, the kid hanging on the hilt
mk(732, "gs_noon", function(lt, dur, S, t)
  if not S._wr then local g0 = giant(S); if g0 then S._wr = {R = holdWrist(g0, 0.9)} end end
  local u = sm(-0.3, dur + 0.3, lt)
  local g = gpose(S, {sit = 1, slide = 1, blink = 0, headPitch = -22, headYaw = lerp(-68, -75, u), gazeX = 0, gazeY = -8, rightArm = "rise", rise = lerp(0.96, 1, u)})
  hangKid(S, g, t, 0.4)
  local hp = headPos(g); local gr = gripCF(g).Position
  local cam = (O + V3(52, 150, -68)):Lerp(O + V3(49, 152, -62), u)
  return look(cam, hp:Lerp(gr, 0.5)), 58, 0.002
end, {settle = 3})

-- 733 the giant set me down: low in the square, the hand descending with the kid onto the cobbles
mk(733, "gs_noon", function(lt, dur, S, t)
  local u = 0.78 * sm(-0.3, dur + 0.2, lt)
  local g = giant(S)
  if g then
    local hi = HOME:ToObjectSpace(CF(O + V3(-30, 150, 30)))
    local lo = CF(O + V3(-4, 30, 26)) * ANG(rad(-60), rad(160), 0)
    S._wr = {R = palmWrist(g, CF((O + V3(-20, 120, 40)):Lerp(O + V3(4, 9, 12), u)) * ANG(0, rad(160), 0))}
    gpose(S, {sit = 1, slide = 1, blink = 0, headPitch = lerp(-10, -30, u), headYaw = -25, rightArm = "palmOut", reach = 1})
  end
  local kd = act(S, "QuarryKid")
  if kd and g then
    local palm = gpart(g, "Palm")
    local pp = palm and palm.WorldPosition or O
    local hip = kd:GetAttribute("Hip") or 2.6
    local p = pp + V3(0, hip + 1.4, 0)
    if u > 0.95 then p = O + V3(4, hip, 12) end
    kd:PivotTo(CFrame.lookAt(p, p + V3(0, 0, 10))); pose(kd, mix(P.gasp, P.hero, u, t, 3)); face(kd, "shocked")
  end
  crowd(t, "gasp")
  local palm = g and gpart(g, "Palm"); local pp = palm and palm.WorldPosition or O + V3(0, 20, 14)
  -- side-on and a little above the landing spot, tracking the open palm down with the kid riding in it
  local cam = V3(O.X + 24, math.max(pp.Y + 9, 7), O.Z + 44) + V3(0, 0, -6 * u)
  return look(cam, pp + V3(0, 3, 0)), 56, 0.002
end, {settle = 3})

-- 734 and plucked the sword out: close on the two-fingertip pinch pulling the sword free
mk(734, "gs_noon", function(lt, dur, S, t)
  local u = sm(-0.4, 0.5, lt); local v = sm(0.4, dur + 0.3, lt)
  local g = gpose(S, {sit = 1, slide = 1, blink = 0, headPitch = -10, headYaw = -12, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = u, pluck = 0})
  if g and v > 0 then
    if not S._sw then
      local hold = gpart(g, "PinchPoint")
      local sword = HG.detach(g, "Splinter", S.stage)
      S._sw = sword; S._off = hold.WorldCFrame:ToObjectSpace(sword.CFrame)
    end
    HG.pose(g, {pluck = v})
    local hold = gpart(g, "PinchPoint"); S._sw.CFrame = hold.WorldCFrame * S._off
  end
  local tt = gpart(g, "ThumbTip"); local tp = tt and tt.WorldPosition or O + V3(0, 130, 100)
  local cu = sm(-0.5, dur + 0.5, lt)
  return look(tp + V3(70, 25, -60):Lerp(V3(60, 22, -52), cu), tp + V3(0, 10, 0)), 50, 0.002
end, {settle = 3})

-- 735 his sigh blew: the face, eyes closing, a great sigh
mk(735, "gs_noon", function(lt, dur, S, t)
  local u = sm(-0.4, dur + 0.3, lt)
  local g = gpose(S, {sit = 1, slide = 1, blink = lerp(0.1, 0.85, u), brow = 0.5, sigh = sin(u * pi), jaw = 0.25 * sin(u * pi), headPitch = lerp(-6, 6, u), headYaw = -15, rightArm = "rise", rise = 1})
  local hp = headPos(g)
  local fwd = g.Root.CFrame.LookVector
  local camd = (fwd * 1 + V3(0, 0, -0.8)).Unit
  return look(hp + camd * 95 + V3(0, -10, 0), hp + V3(0, -8, 0)), 40, 0.002
end, {settle = 3})

-- 736 every flag in town straight out: sweeping along the rooftops as the wind hits
mk(736, "gs_noon", function(lt, dur, S, t)
  local w = sm(-0.2, 0.25, lt)
  wind(w, 0, t * 9)
  gpose(S, {sit = 1, slide = 1, blink = 0.6 * (1 - sm(0.5, 1.5, lt)), sigh = 1 - sm(0, 1.2, lt), rightArm = "rise", rise = 1})
  crowd(t, "gasp")
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(-110, 44, 40)):Lerp(O + V3(-84, 48, -70), u), (O + V3(-30, 30, -30)):Lerp(O + V3(10, 34, -110), u)), 60, 0.006 * w
end, {settle = 3, init = function(S) wind(0, 0, 0) end})

-- 737 the king shouted: wide from the square, low; the king on the balcony, fist up
mk(737, "gs_noon", function(lt, dur, S, t)
  wind(0.2, 0, t * 3)
  local SH = {rs = {2.8, 0, 0.25}, re = {0.25, 0, 0}, waist = {-0.15, 0, 0}, neck = {0.35, 0, 0}, ls = {0.15, 0, -0.35}, le = {0.25, 0, 0}}
  local kg = act(S, "King"); if kg then pose(kg, mix(SH, SH, 0, t, 1)); face(kg, "angry") end
  crowd(t, "lookup")
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(13, 29, -60)):Lerp(O + V3(11, 31, -64), u), BAL + V3(0, 3.5, 1.5)), 50, 0.002
end, {settle = 3})

-- 738 "Everything under my town is mine!": low medium under the balcony rail, lip sync
mk(738, "gs_noon", function(lt, dur, S, t)
  wind(0.1, 0, t * 3)
  local kg = act(S, "King"); if kg then local j = talk(kg, t, "King"); pose(kg, mix({rs = {2.5, 0, 0.3}, re = {0.5, 0, 0}, neck = {0.25 + j * 0.15, 0, 0}, ls = {0.15, 0, -0.35}, le = {0.25, 0, 0}}, {rs = {2.9, 0, 0.2}, re = {0.2, 0, 0}, waist = {-0.15, 0, 0}, neck = {0.35 + j * 0.15, 0, 0}, ls = {0.15, 0, -0.35}, le = {0.25, 0, 0}}, sin(t * 6) * 0.5 + 0.5, t, 1)) end
  local kh = kg and kg:FindFirstChild("Head")
  local u = sm(-0.5, dur + 0.5, lt)
  return look((BAL + V3(6, 0.5, 15)):Lerp(BAL + V3(4.8, 0.8, 12.3), u), (kh and kh.Position or BAL + V3(0, 4.6, 1.5)) + V3(0, -0.6, 0)), 40, 0.002
end, {settle = 3})

-- 739 "Kneel, giant!": over the king's shoulder up at the giant's calm face far above
mk(739, "gs_noon", function(lt, dur, S, t)
  local SH = {rs = {2.8, 0, 0.25}, re = {0.25, 0, 0}, waist = {-0.15, 0, 0}, neck = {0.35, 0, 0}, ls = {0.15, 0, -0.35}, le = {0.25, 0, 0}}
  local kg = act(S, "King"); if kg then talk(kg, t, "King"); pose(kg, mix(SH, SH, 0, t, 1)) end
  local g = gpose(S, {sit = 1, slide = 1, blink = 0.1, headPitch = -4, headYaw = -80, rightArm = "rise", rise = 1})
  local hp = headPos(g)
  local kp = BAL + V3(0, 4, 1.5)
  local cam = kp + V3(-2.6, -0.6, -3)
  return look(cam, hp:Lerp(kp, 0.22)), 70, 0.002
end, {settle = 3, init = function(S)
  -- the balcony canopy would roof the shot: hide it for this angle only
  local cs = K.root():FindFirstChild("Balcony", true)
  if cs then for _, d in ipairs(cs:GetDescendants()) do if d:IsA("BasePart") and (d.Name == "Canopy" or d.Name == "CanopyTrim") then d.LocalTransparencyModifier = 1; _G.GS_BOX[d] = true end end end
end})

-- 740 the giant did not look down: wide on the giant, serene, looking at his splinter; the castle small below
mk(740, "gs_noon", function(lt, dur, S, t)
  local g = gpose(S, {sit = 1, slide = 1, blink = 0.12 + 0.6 * sm(0.6, 0.8, lt) * (1 - sm(0.8, 1.0, lt)), headPitch = 2, headYaw = 12, gazeX = 8, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 1, pluck = 1})
  local hp = headPos(g)
  local u = sm(-0.5, dur + 0.5, lt)
  -- far out in front of him (west): the whole seated giant, serene, eyes on the splinter in his pinch; the town small at his feet
  return look((O + V3(-430, 190, 40)):Lerp(O + V3(-420, 193, 47), u), O + V3(-80, 165, 140)), 58, 0.002
end, {settle = 3})

-- 741 the giant asked: from the crowd looking up as the head lowers over the rooftops
mk(741, "gs_noon", function(lt, dur, S, t)
  local u = sm(-0.4, dur + 0.3, lt)
  local g = gpose(S, {sit = 1, slide = 1, blink = 0.1, headPitch = lerp(0, -30, u), headYaw = lerp(-20, -60, u), gazeY = -10, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 1, pluck = 1})
  crowd(t, "lookup")
  local hp = headPos(g)
  -- from the west side of the square (clear of the raised arm), past townsfolk up at the lowering face
  return look((O + V3(-44, 3.2, -26)):Lerp(O + V3(-46, 3.4, -30), u), hp + V3(0, -16, 0)), 64, 0.002
end, {settle = 3})

-- 742 "Who charged a coin": the giant close, slow jaw (lip sync)
mk(742, "gs_noon", function(lt, dur, S, t)
  local j = lipAt("Giant", t)
  local g = gpose(S, {sit = 1, slide = 1, blink = 0.1, brow = 0.2, jaw = clamp(j * 1.1, 0, 1), headPitch = -14, headYaw = -60, gazeY = -12, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 1, pluck = 0.25})
  local hp = headPos(g)
  local el, er = gpart(g, "EyeL"), gpart(g, "EyeR")
  local f = el and (el.WorldCFrame.LookVector + er.WorldCFrame.LookVector) or V3(-1, 0, 0); f = V3(f.X, 0, f.Z).Unit
  local u = sm(-0.5, dur + 0.5, lt)
  return look(hp + f * lerp(150, 132, u) + V3(0, 12, 0), hp + V3(0, -20, 0)), 44, 0.001
end, {settle = 3})

-- 743 "to pull my splinter?": the splinter held up between two fingers over the crowd
mk(743, "gs_noon", function(lt, dur, S, t)
  local j = lipAt("Giant", t)
  local g = gpose(S, {sit = 1, slide = 1, blink = 0.1, jaw = clamp(j * 1.1, 0, 1), headPitch = -30, headYaw = -60, gazeY = -12, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 1, pluck = 1})
  crowd(t, "lookup")
  local pp = gpart(g, "PinchPoint"); local p = pp and pp.WorldPosition or O + V3(0, 150, 60)
  -- out west of the wall, close under the pinch: the tiny sword between two huge fingertips, his amber eye above
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(-204, 124, 96)):Lerp(O + V3(-196, 127, 102), u), O + V3(-128, 152, 148)), 46, 0.002
end, {settle = 3})

-- 744 the whole town pointed at the king: reverse from behind the king, every finger on him
mk(744, "gs_noon", function(lt, dur, S, t)
  local kg = act(S, "King"); if kg then pose(kg, mix(P.gasp, P.gulp, sm(0.6, 1.4, lt), t, 1)); face(kg, "shock") end
  crowd(t, "point", {at = BAL + V3(0, 4, 0), t0 = -0.1})
  local u = sm(-0.5, dur + 0.5, lt)
  -- from among the crowd, behind their raised pointing arms, up to the king on his balcony
  return look((O + V3(0, 20, 60)):Lerp(O + V3(0, 20.4, 56), u), BAL + V3(0, -28, 0)), 54, 0.002
end, {settle = 3, clear = 3})

-- 745 the giant held out his palm to the king: side wide, the open palm arrives before the balcony
mk(745, "gs_noon", function(lt, dur, S, t)
  local u = sm(-0.4, dur * 0.8, lt)
  local g = giant(S)
  if g then
    local from = CF(O + V3(-20, 90, 20)) * ANG(0, rad(170), 0)
    local to = CF(O + V3(26, 6, -40)) * ANG(0, rad(150), 0)
    S._wr = {R = palmWrist(g, from:Lerp(to, u))}
    gpose(S, {sit = 1, slide = 1, blink = 0.1, headPitch = -18, headYaw = -50, rightArm = "palmOut", reach = 1, leftHand = "rest"})
  end
  local kg = act(S, "King"); if kg then pose(kg, mix(P.gulp, P.gulp, 0, t, 1)); face(kg, "shock") end
  -- from the square's east side: the open hand, fingers flat, arrives before the castle front
  return look(O + V3(85, 30, 30), O + V3(0, 48, -84)), 52, 0.002
end, {settle = 3})

-- the open palm waits at the foot of the king's stairs (east side), where the coin river will fill it
local PALM_WAIT = CF(O + V3(26, 6, -40)) * ANG(0, rad(150), 0)
-- the balcony king steps up to the rail (so a low lens can see his face over it)
local function kingFront(S)
  local kg = act(S, "King"); if not kg then return nil end
  local base = kg:GetAttribute("BaseCF") or kg:GetPivot(); kg:SetAttribute("BaseCF", base)
  kg:PivotTo(base + V3(0, 0.5, 1.8))
  return kg
end
local function palmHold(S, g)
  S._wr = {R = palmWrist(g, PALM_WAIT)}
  gpose(S, {sit = 1, slide = 1, blink = 0.1, headPitch = -18, headYaw = -50, rightArm = "palmOut", reach = 1, leftHand = "rest"})
end
-- 746 I told the king: low from behind the kid on the stairs, looking up at the balcony
mk(746, "gs_noon", function(lt, dur, S, t)
  local g = giant(S); if g then palmHold(S, g) end
  local kd = act(S, "QuarryKid"); if kd then pose(kd, mix(P.cool, P.cool, 0, t, 3)); face(kd, "determined") end
  local kg = kingFront(S); if kg then pose(kg, mix(P.gulp, P.gulp, 0, t, 1)); face(kg, "shock") end
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(3.5, 13.2, -61)):Lerp(O + V3(3.1, 13, -63), u), O + V3(0, 34, -98)), 60, 0.002
end, {settle = 3})
-- 747 "You charged for every pull,": low angle on the kid, cool (lip sync)
mk(747, "gs_noon", function(lt, dur, S, t)
  local g = giant(S); if g then palmHold(S, g) end
  local kd = act(S, "QuarryKid"); if kd then talk(kd, t, "Hero", "grin0"); pose(kd, mix(P.cool, {neck = {0.25, 0, 0}, rs = {0.35, 0, 0.12}, ls = {0.35, 0, -0.12}}, 0.5, t, 3)) end
  local hd = kd and kd:FindFirstChild("Head"); local hp = hd and hd.Position or O + V3(0, 13, -72)
  return look(hp + V3(2.6, -1.1, -5.2), hp + V3(0, -0.4, 0)), 50, 0.001
end, {settle = 3, focus = 5})
-- 748 "so pay for every ouch.": closer, a smirk; the giant behind him
mk(748, "gs_noon", function(lt, dur, S, t)
  local g = giant(S); if g then palmHold(S, g) end
  local kd = act(S, "QuarryKid"); if kd then talk(kd, t, "Hero", "grin1"); pose(kd, mix(P.cool, P.cool, 0, t, 3)) end
  local hd = kd and kd:FindFirstChild("Head"); local hp = hd and hd.Position or O + V3(0, 13, -72)
  local u = sm(-0.5, dur + 0.5, lt)
  return look((hp + V3(-1.2, -0.6, -3.4)):Lerp(hp + V3(-0.9, -0.5, -2.6), u), hp + V3(0, 0.1, 0)), 40, 0.001
end, {settle = 3, focus = 3})
-- 749 the king gulped: tight
mk(749, "gs_noon", function(lt, dur, S, t)
  local g = giant(S); if g then palmHold(S, g) end
  local kg = kingFront(S); if kg then pose(kg, mix(P.gulp, {neck = {-0.35, 0, 0}, waist = {0.15, 0, 0}, rs = {0.7, 0, 0.5}, re = {2.0, 0, 0}}, sm(0.1, 0.4, lt), t, 1)); face(kg, lt > 0.3 and "shock" or "open") end
  local hd = kg and kg:FindFirstChild("Head"); local hp = hd and hd.Position or BAL + V3(0, 3, 1.5)
  return look(hp + V3(1.8, -0.4, 4.2), hp + V3(0, -0.4, 0)), 36, 0.001
end, {settle = 3, focus = 4.5})
-- 750 and opened his vault: low on the stairs, the vault doors swing open, gold light spills out
mk(750, "gs_gold", function(lt, dur, S, t)
  local g = giant(S); if g then palmHold(S, g) end
  local u = sm(-0.1, dur + 0.3, lt)
  pcall(W.vault, u)
  local gl = act(S, "VaultGlow"); if gl then gl.Brightness = 6 * u end
  return look(O + V3(8, 9.5, -66), O + V3(0, 22, -104)), 54, 0.002
end, {settle = 3, init = function(S) pcall(W.vault, 0); local p = K.part(fx(S), "VaultLight", V3(1, 1, 1), CF(O + V3(0, 22, -108)), C(255, 210, 120), Enum.Material.Neon); p.Transparency = 1; local l = K.plight(p, C(255, 196, 90), 0, 60, false); l.Name = "VaultGlow" end})

-- 751 THE COIN RIVER: low at the foot of the stairs, gold pouring out of the vault down at us
local function riverInit(S, n)
  pcall(W.vault, 1)
  S._coins = coinRiver(S, n or 1400, 9); S._body = riverBody(S)
  local p = K.part(fx(S), "VaultLight", V3(1, 1, 1), CF(O + V3(0, 22, -108)), C(255, 210, 120), Enum.Material.Neon); p.Transparency = 1; K.plight(p, C(255, 196, 90), 6, 70, false)
  emitterAt(S, "Glitter", O + V3(0, 2, -40), {box = V3(24, 3, 80), rate = 160, col = C(255, 230, 140), s0 = 0.25, s1 = 0.05, a0 = 0.1, a1 = 0.4, l0 = 0.5, l1 = 1.0, v0 = 0.5, v1 = 2, shape = Enum.ParticleEmitterShape.Box, le = 1, tex = "rbxasset://textures/particles/sparkles_main.dds"})
end
mk(751, "gs_gold", function(lt, dur, S, t)
  local g = giant(S); if g then S._wr = {R = palmWrist(g, CF(O + V3(26, 6, -40)) * ANG(0, rad(150), 0))}; gpose(S, {sit = 1, slide = 1, blink = 0.1, headPitch = -24, headYaw = -46, rightArm = "palmOut", reach = 1}) end
  local front = (lt + 0.6) * 30
  riverUpdate(S._coins, lt + 0.6, front); riverBodyUpdate(S._body, front - 8, 0.4 * sm(0, dur, lt))
  local kg = act(S, "King"); if kg then pose(kg, mix(P.gasp, P.gasp, 0, t, 1)); face(kg, "shock") end
  crowd(t, "gasp")
  return look((O + V3(-10, 2.6, -24)):Lerp(O + V3(-9, 2.4, -27), sm(-0.5, dur + 0.5, lt)), O + V3(2, 10, -90)), 58, 0.004
end, {settle = 3, hideGiant = true, init = function(S) riverInit(S, 1400) end})
-- 752 like a river: high crane, the golden river snakes across the square
mk(752, "gs_gold", function(lt, dur, S, t)
  local g = giant(S); if g then S._wr = {R = palmWrist(g, CF(O + V3(26, 6, -40)) * ANG(0, rad(150), 0))}; gpose(S, {sit = 1, slide = 1, blink = 0.1, headPitch = -24, headYaw = -46, rightArm = "palmOut", reach = 1}) end
  local front = (lt + 3.2) * 30
  riverUpdate(S._coins, lt + 3.2, front); riverBodyUpdate(S._body, front - 8, 0.6)
  crowd(t, "cheer")
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(48, 96, 58)):Lerp(O + V3(40, 102, 50), u), O + V3(0, 0, -30)), 56, 0.001
end, {settle = 3, hideGiant = true, init = function(S) riverInit(S, 1400) end})
-- 753 they filled the giant's palm: low across the palm heaping with coins
mk(753, "gs_gold", function(lt, dur, S, t)
  local g = giant(S); if g then S._wr = {R = palmWrist(g, CF(O + V3(26, 6, -40)) * ANG(0, rad(150), 0))}; gpose(S, {sit = 1, slide = 1, blink = 0.1, headPitch = -24, headYaw = -46, rightArm = "palmOut", reach = 1}) end
  local pl = g and gpart(g, "Palm"); local pp = pl and pl.WorldPosition or O + V3(26, 6, -40)
  if S._heap then for i, q in ipairs(S._heap) do local on = lt + 0.6 > q.d; q.p.Transparency = on and 0 or 1; if on then local u = clamp((lt + 0.6 - q.d) * 3, 0, 1); q.p.CFrame = CF(pp + q.o + V3(0, 8 * (1 - u), 0)) * q.r end end end
  return look(pp + V3(22, 6, 16), pp + V3(0, 2, 0)), 46, 0.002
end, {settle = 3, init = function(S)
  pcall(W.vault, 1); S._heap = {}
  local rng = Random.new(3)
  for i = 1, 220 do
    local c = K.part(fx(S), "HeapCoin", V3(0.16, 1.1, 1.1), CF(), ({C(250, 206, 72), C(236, 186, 60), C(255, 222, 110)})[i % 3 + 1], Enum.Material.Metal, Enum.PartType.Cylinder); c.Reflectance = 0.25
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(0, 1) ^ 0.6 * 16
    S._heap[i] = {p = c, o = V3(cos(a) * r, 1.5 + (16 - r) * 0.18 + rng:NextNumber(0, 1.5), sin(a) * r), r = ANG(rng:NextNumber(-1, 1), rng:NextNumber(0, 6), rad(90) + rng:NextNumber(-0.6, 0.6)), d = (16 - r) / 16 * 1.4 + rng:NextNumber(0, 0.3)}
  end
end})
-- 754 the square: the square knee-deep in gold, people wading and laughing
local function goldSea(S)
  local sea = K.part(fx(S), "GoldSea", V3(150, 2.4, 128), CF(O + V3(0, 1.0, 0)), C(232, 180, 56), Enum.Material.Metal); sea.Reflectance = 0.25
  local tx = Instance.new("Texture"); tx.Texture = "rbxasset://textures/particles/sparkles_main.dds"; tx.StudsPerTileU = 3; tx.StudsPerTileV = 3; tx.Face = Enum.NormalId.Top; tx.Color3 = C(255, 240, 170); tx.Transparency = 0.2; tx.Parent = sea
  local rng = Random.new(8)
  for i = 1, 700 do local c = K.part(fx(S), "SeaCoin", V3(0.16, 1.0, 1.0), CF(O + V3(rng:NextNumber(-60, 60), 2.3 + rng:NextNumber(0, 0.4), rng:NextNumber(-50, 50))) * ANG(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 6), rad(90)), ({C(250, 206, 72), C(236, 186, 60), C(255, 222, 110)})[i % 3 + 1], Enum.Material.Metal, Enum.PartType.Cylinder); c.Reflectance = 0.25 end
  emitterAt(S, "Glitter", O + V3(0, 3, 0), {box = V3(80, 2, 80), rate = 200, col = C(255, 230, 140), s0 = 0.3, s1 = 0.05, a0 = 0.1, a1 = 0.4, l0 = 0.5, l1 = 1.0, v0 = 0.5, v1 = 2, shape = Enum.ParticleEmitterShape.Box, le = 1, tex = "rbxasset://textures/particles/sparkles_main.dds"})
end
L.goldSea = goldSea
mk(754, "gs_gold", function(lt, dur, S, t)
  crowd(t, "wade")
  return look((O + V3(30, 13, 40)):Lerp(O + V3(27, 13.5, 36), sm(-0.5, dur + 0.5, lt)), O + V3(0, 2, -2)), 62, 0.002
end, {settle = 3, hideGiant = true, init = function(S) goldSea(S) end})
-- 755 and the blacksmith's empty boots: macro, the boots fill and overflow; the blacksmith laughs
mk(755, "gs_gold", function(lt, dur, S, t)
  local s = act(S, "Blacksmith"); if s then pose(s, mix(P.laugh, P.laugh2, sin(t * 9) * 0.5 + 0.5, t, 3)); face(s, "laugh") end
  if S._fall then for i, q in ipairs(S._fall) do local tt = lt + 0.4 - q.d; if tt < 0 then q.p.Transparency = 1 else q.p.Transparency = 0; local y = math.max(q.y1, q.y0 - 22 * tt * tt); q.p.CFrame = CF(q.x.X, y, q.x.Z) * ANG(tt * 7 * (y > q.y1 and 1 or 0) + q.r, q.r * 2, rad(90)) end end end
  local mid = S._bootMid or O + V3(-1.2, 5.9, 6.15)
  local u = sm(-0.5, dur + 0.5, lt)
  return look((mid + V3(3.5, 6.5, 11)):Lerp(mid + V3(3.0, 5.8, 9.6), u), mid + V3(0, -0.8, 0.6)), 34, 0.001
end, {settle = 3, focus = 5, init = function(S)
  goldSea(S)
  local b = S.stage:FindFirstChild("Boots")
  local ops = {}
  if b then for _, d in ipairs(b:GetDescendants()) do if d.Name == "Opening" and d:IsA("BasePart") then ops[#ops + 1] = d.Position end end end
  if #ops == 0 then ops = {O + V3(-0.06, 5.9, 6.15), O + V3(-2.34, 5.9, 6.15)} end
  S._bootMid = (ops[1] + ops[#ops]) / 2
  S._fall = {}; local rng = Random.new(4)
  local cnt = {0, 0}
  for i = 1, 140 do
    local c = K.part(fx(S), "BootCoin", V3(0.1, 0.42, 0.42), CF(), ({C(250, 206, 72), C(236, 186, 60), C(255, 222, 110)})[i % 3 + 1], Enum.Material.Metal, Enum.PartType.Cylinder); c.Reflectance = 0.25
    local k = (i % 2) + 1; cnt[k] += 1
    local op = ops[math.min(k, #ops)]
    local n = cnt[k]
    -- the first coins drop inside the shaft; later ones heap above the cuff and spill over
    local spread = n < 45 and 0.45 or 0.6 + (n - 45) * 0.04
    local x = op + V3(rng:NextNumber(-spread, spread), 0, rng:NextNumber(-spread, spread))
    local y1 = n < 45 and (op.Y - 0.1 + n * 0.022) or 2.3 + rng:NextNumber(0, 0.3)
    S._fall[i] = {p = c, x = x, y0 = op.Y + 9 + rng:NextNumber(0, 5), y1 = y1, d = i * 0.011, r = rng:NextNumber(-0.6, 0.6)}
  end
end})

-- 756 the giant knelt to me: wide along the wall, the giant on one knee outside the gate, head low before the kid
mk(756, "gs_gold", function(lt, dur, S, t)
  local u = sm(-0.4, dur + 0.3, lt)
  local g = gpose(S, {kneel = lerp(0.75, 1, u), lower = 0.3})
  local kd = act(S, "QuarryKid"); if kd then pose(kd, mix(P.gasp, P.lookup, 0.6, t, 3)); face(kd, "shocked") end
  local ks = mark(S, "kneel") or O + V3(0, 0, 92)
  -- low behind the kid's shoulder: the giant's great face bowed right down to him at the gate
  local cu = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(5, 3.2, 82)):Lerp(O + V3(4.2, 3.4, 84), cu), O + V3(-7, 45, 135)), 70, 0.002
end, {settle = 3})
-- 757 he laid the sword in my hands: close, warm
mk(757, "gs_gold", function(lt, dur, S, t)
  local u = sm(-0.3, dur + 0.2, lt)
  local g = gpose(S, {kneel = 1, lower = lerp(0.6, 1, u)})
  local kd = act(S, "QuarryKid"); if kd then pose(kd, mix(P.palms, P.palms, 0, t, 3)); face(kd, u > 0.75 and "winning" or "shocked") end
  local lh, rh = kd and kd:FindFirstChild("LeftHand"), kd and kd:FindFirstChild("RightHand")
  local hands = (lh and rh) and (lh.Position + rh.Position) / 2 or O + V3(0, 3.3, 93)
  -- the splinter-sword comes down out of the giant's fingertips and settles across his open palms
  if g and not S._sw then local ok, sw = pcall(HG.detach, g, "Splinter", fx(S)); if ok then S._sw = sw end end
  if S._sw then
    local d = sm(0, 0.75, lt)
    local rest = CF(hands + V3(0, 0.45, 0)) * ANG(0, 0, rad(90)) * ANG(0, rad(90), 0)
    local from = CF(hands + V3(1.5, 7, 4)) * ANG(rad(40), 0, rad(70))
    S._sw.CFrame = from:Lerp(rest, d)
  end
  local hd = kd and kd:FindFirstChild("Head"); local hp = hd and hd.Position or O + V3(0, 5, 92)
  local cu = sm(-0.5, dur + 0.5, lt)
  return look((hp + V3(8, 1.6, 7)):Lerp(hp + V3(6.8, 1.3, 6), cu), hp:Lerp(hands, 0.5) + V3(0, -0.3, -0.5)), 50, 0.001
end, {settle = 3, focus = 6})
-- 758 then the giant opened his other hand: medium on the hand turning open
mk(758, "gs_gold", function(lt, dur, S, t)
  local u = sm(-0.2, dur + 0.3, lt)
  local g = gpose(S, {sit = 1, blink = 0.1, leftHand = "openReveal", spread = u, headPitch = -21, headYaw = 15, gazeY = -7, rightArm = "rise", rise = 0.92})
  local rv = gpart(g, "Reveal"); local rp = rv and rv.WorldPosition or O + V3(0, 100, 100)
  local cu = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(-80, 250, 215)):Lerp(O + V3(-88, 242, 218), cu), O + V3(-212, 104, 240)), 62, 0.002
end, {settle = 3})
-- 759 six more swords: a slow push across the fingertips
mk(759, "gs_gold", function(lt, dur, S, t)
  local g = gpose(S, {sit = 1, blink = 0.1, leftHand = "openReveal", spread = 1, headPitch = -21, headYaw = 15, gazeY = -7, rightArm = "rise", rise = 0.92})
  local rv = gpart(g, "Reveal"); local rp = rv and rv.WorldPosition or O + V3(0, 100, 100)
  local u = sm(-0.5, dur + 0.5, lt)
  return look((O + V3(-102, 216, 223)):Lerp(O + V3(-116, 202, 226), u), O + V3(-219, 104, 242)), 58, 0.001
end, {settle = 3})
-- 760 each with a different king's flag: hold, slight push; cut to black on "flag."
mk(760, "gs_gold", function(lt, dur, S, t)
  local g = gpose(S, {sit = 1, blink = 0.1, leftHand = "openReveal", spread = 1, headPitch = -21, headYaw = 15, gazeY = -7, rightArm = "rise", rise = 0.92})
  local rv = gpart(g, "Reveal"); local rp = rv and rv.WorldPosition or O + V3(0, 100, 100)
  local u = sm(-0.5, dur + 0.5, lt)
  -- from out west, low: the open hand with its six swords and flags against the sky, his face behind
  return look((O + V3(-352, 79, 215)):Lerp(O + V3(-340, 83, 218), u), O + V3(-216, 128, 236)), 56, 0.001
end, {settle = 3})
return L
