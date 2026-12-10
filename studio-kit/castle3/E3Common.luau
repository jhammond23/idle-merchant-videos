-- ReplicatedStorage.E3Common (Claude, 12-10): shared helpers for "THE LAST CASTLE DAY 3" (CastleStage3 + ShotLib_E1/E2).
-- Pure functions of time: every update is a function of the shot's local seconds, so seek/retime is safe.
local RS = game:GetService("ReplicatedStorage")
local C = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, sqrt, clamp, floor = math.rad, math.sin, math.cos, math.sqrt, math.clamp, math.floor
local M = Enum.Material
local CX, CZ, GY = 20000, 0, 2.0
C.CX, C.CZ, C.GY = CX, CZ, GY
-- ===== layout (angles are degrees from +Z toward +X; the gate gap is at 0) =====
C.PEB_A   = 30      -- Pebble's post on the wall
C.GIANT_A = 30      -- the giant stands on the same radial
C.GIANT_R = 68      -- feet radius while standing (the face then hangs ~8 studs outside the wall)
C.BAKE_A, C.BAKE_R = 47, 29
C.PEBS = 1.6        -- PebbleCannon:ScaleTo
C.TOWER_C = V3(CX - 25, 0, -16)   -- refined from the real OldTower bounding box at run time
C.KNEE_SIDE = "Right"             -- the knee Pebble shoots (the one nearest his post; flip if it ends up far side)
function C.polar(a, r) return V3(CX + sin(rad(a)) * r, 0, CZ + cos(rad(a)) * r) end
function C.rt(r, t, y, a) a = a or C.GIANT_A; return V3(CX, 0, CZ) + C.out(a) * r + C.tan(a) * t + V3(0, y or 0, 0) end
function C.out(a) return V3(sin(rad(a)), 0, cos(rad(a))) end
function C.walln() return RS:GetAttribute("E3_WALLN") or 1500 end
function C.topY() return GY + ((15 - GY) / 11) * math.ceil(C.walln() / 76) end
local function sm(a, b, x) local u = clamp((x - a) / (b - a), 0, 1); return u * u * (3 - 2 * u) end
local function lerp(a, b, u) return a + (b - a) * u end
C.sm, C.lerp = sm, lerp

-- ===== THE SURVIVOR WALL (shot 334): swap this list tonight (any length; the wall grows). The last slot is always the one being chiselled. =====
C.SURVIVORS = {"AVA", "LEO", "MAYA", "NOAH", "ZOE", "ETHAN", "LILY", "JAX", "MIA", "OWEN", "NORA", "KAI", "ELLA", "FINN", "RUBY",
  "LUCA", "ISLA", "THEO", "AMARA", "COLE", "NINA", "MILO", "JADE", "ARLO", "SAGE", "REMI", "TESS", "DEX", "WREN", "ORION",
  "PIPER", "BEN", "CLEO", "ROWAN", "ZARA", "ASH", "LENA", "FELIX", "IVY"}
C.SURVIVOR_YOU = "YOUR NAME"   -- the slot being chiselled when the shot ends
C.WALL_A, C.WALL_R, C.WALL_COLS, C.WALL_CELL = 150, 34, 3, V3(5.4, 1.9, 0)   -- angle/radius of the monument, columns, cell size (studs)
-- ===== Bone Giant =====
function C.giant() return workspace:FindFirstChild("BoneGiant") end
local function bones(g)
  if C._bones and C._bonesG == g then return C._bones end
  local mp = g:FindFirstChild("Mesh_0"); local t = {}
  for _, d in ipairs(mp:GetDescendants()) do if d:IsA("Bone") then
    local n = d.Name:gsub("mixamorig:", ""); t[n] = d
    if not d:GetAttribute("BaseCF") then d:SetAttribute("BaseCF", d.CFrame) end
  end end
  C._bones = t; C._bonesG = g; return t
end
function C.syncEyes(g)   -- the eye parts are physics-constrained (they fall); anchor them and put them exactly where the head bone's attachment says
  for _, n in ipairs({"EyeL", "EyeR"}) do
    local e = g:FindFirstChild(n); local rc = e and e:FindFirstChildOfClass("RigidConstraint")
    if e and rc and rc.Attachment0 and rc.Attachment1 then e.Anchored = true; e.CFrame = rc.Attachment0.WorldCFrame * rc.Attachment1.CFrame:Inverse() end
  end
end
-- POSE: degrees {x,y,z} per bone, added to the rest CFrame. SIGN GUESS (to verify first in Studio): spine/neck/head forward = -X, arms and thighs swing forward = +X, shin folds back = -X.
local ZERO = {0, 0, 0}
function C.pose(g, spec)   -- spec: table bone -> {x,y,z}; every other bone returns to rest
  local b = bones(g)
  for n, bone in pairs(b) do
    local s = spec[n] or ZERO
    bone.CFrame = bone:GetAttribute("BaseCF") * ANG(rad(s[1]), rad(s[2]), rad(s[3]))
  end
  C.syncEyes(g)
end
local function mix(a, b, u)   -- blend two pose specs
  local o = {}
  for n, v in pairs(a) do local w = b[n] or ZERO; o[n] = {lerp(v[1], w[1], u), lerp(v[2], w[2], u), lerp(v[3], w[3], u)} end
  for n, w in pairs(b) do if not a[n] then o[n] = {lerp(0, w[1], u), lerp(0, w[2], u), lerp(0, w[3], u)} end end
  return o
end
C.mix = mix
C.STAND  = {Head = {-4, 0, 0}, Neck = {-2, 0, 0}, Spine1 = {-2, 0, 0}, RightArm = {10, 0, 6}, LeftArm = {10, 0, -6}}
C.SLAM   = {Spine1 = {-5, 0, 0}, Spine2 = {-5, 0, 0}, Neck = {-8, 0, 0}, Head = {-8, 0, 0}, RightArm = {-40, -20, 60}, LeftArm = {16, 0, -8}}   -- right hand lands ~(r49,t5,y30) when the giant stands at R+10, shifted +6; snapTo finishes the job
C.REACH  = {Head = {-12, 0, 0}, Neck = {-10, 0, 0}, Spine1 = {-10, 0, 0}, Spine2 = {-8, 0, 0}, RightArm = {95, 0, 6}, RightForeArm = {-10, 0, 0}, RightHand = {10, 0, 0}, LeftArm = {14, 0, -6}}
-- MEASURED in Studio (12-10): +x on Spine/Neck/Head leans BACK, so forward = -x; +x on a Leg folds the shin back (kneel = +78); thighs hang vertical at 0.
-- Standing chin is ~37 studs high, the wall top ~25.6, so a full drop of 12 with only a slight lean lands the chin on the wall top.
C.KNEEL  = {RightLeg = {78, 0, 0}, LeftLeg = {78, 0, 0}, RightFoot = {-30, 0, 0}, LeftFoot = {-30, 0, 0}}
C.KNEEL_DROP = 12.0   -- studs the whole giant lowers when fully kneeling (knee y 15 -> ~3)
C.WOBBLE_BONES = {"UpLeg", "Leg"}
C.COLLAPSE = {Spine = {-30, 0, 0}, Spine1 = {-35, 0, 0}, Spine2 = {-30, 0, 0}, RightArm = {20, 0, 70}, LeftArm = {20, 0, -70}, RightUpLeg = {-20, 0, 18}, LeftUpLeg = {-20, 0, -18}, RightLeg = {100, 0, 0}, LeftLeg = {100, 0, 0}, RightFoot = {-30, 0, 0}, LeftFoot = {-30, 0, 0}}
function C.place(g, a, r, dy, extraYaw)   -- feet at (polar a, r), height GY+dy, facing the castle centre
  local p = C.polar(a, r); local f = -C.out(a)
  local yaw = math.atan2(-f.X, -f.Z) + (extraYaw or 0)
  g:PivotTo(CF(p.X, GY + (dy or 0), p.Z) * ANG(0, yaw, 0)); C.syncEyes(g); return p, yaw
end
local function bonePos(bone) return bone.TransformedWorldCFrame.Position end
function C.bonePos(g, name) return bonePos(bones(g)[name]) end
function C.kneePos(g) return bonePos(bones(g)[C.KNEE_SIDE .. "Leg"]) end
function C.eyeMid(g)
  local l, r = g:FindFirstChild("EyeL"), g:FindFirstChild("EyeR"); if not l or not r then return bonePos(bones(g).Head) end
  return (l.Position + r.Position) / 2, l.CFrame
end
function C.chinPos(g)   -- chin bottom at the face-front plane, in the eye part's frame (measured by raycast on the rest pose: 15.6 below the eyes, 3.2 along the eye Look)
  local m, cf = C.eyeMid(g)
  if cf then return m - cf.UpVector * 15.6 + cf.LookVector * 3.2 end
  return m + V3(0, -15.6, 0)
end
-- ===== the head sink (for the skull pop: the real head drops into the chest, a proxy skull flies off) =====
function C.hideHead(g, u)   -- call AFTER pose(): drops the real head into the chest (u 0..1) and hides the eyes; the proxy skull carries the look
  local b = bones(g); local h = b.Head; local cur = h.CFrame
  if not C._sinkK then   -- calibrate once: bone-local units per world stud
    local p0 = bonePos(h); h.CFrame = cur * CF(0, -1, 0); local p1 = bonePos(h); h.CFrame = cur
    local d = (p1 - p0).Magnitude; C._sinkK = d > 0.001 and (14 / d) or 14
  end
  if u > 0 then h.CFrame = cur * CF(0, -C._sinkK * u, 0) end
  C.syncEyes(g)
  for _, n in ipairs({"EyeL", "EyeR"}) do local e = g:FindFirstChild(n); if e then e.Transparency = u > 0.02 and 1 or 0; local l = e:FindFirstChildOfClass("PointLight"); if l then l.Enabled = u <= 0.02 end
    for _, pe in ipairs(e:GetChildren()) do if pe:IsA("ParticleEmitter") then pe.Enabled = u <= 0.02 end end end end
end
function C.skullProxy(parent, cf, size)   -- ivory skull of ~13 studs, cyan eyes, from parts (matches the giant's SurfaceAppearance tone)
  local m = Instance.new("Model"); m.Name = "SkullProxy"; size = size or 1
  local ivory = Color3.fromRGB(255, 236, 205)
  local function pt(n, sz, off, col, shape, mat)
    local p = Instance.new("Part"); p.Name = n; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = true
    p.Size = sz * size; p.Color = col or ivory; p.Material = mat or M.SmoothPlastic; if shape then p.Shape = shape end
    p.CFrame = cf * CF(off * size); p.Parent = m; return p
  end
  pt("Cranium", V3(13, 12.5, 14), V3(0, 1, 0), nil, Enum.PartType.Ball)
  pt("Brow", V3(11, 2.2, 6), V3(0, -0.4, -5.2), ivory)
  pt("Cheeks", V3(10, 3, 7), V3(0, -4, -3.2), ivory, Enum.PartType.Ball)
  pt("Jaw", V3(8.5, 2.6, 8), V3(0, -7, -2.2), ivory)
  for i = -3, 3 do pt("Tooth" .. i, V3(0.9, 1.5, 0.9), V3(i * 1.1, -5.4, -6.2), Color3.fromRGB(255, 250, 235)) end
  for _, s in ipairs({-1, 1}) do
    pt("Socket" .. s, V3(4.2, 4.6, 2.4), V3(3.8 * s, 0.6, -6.2), Color3.fromRGB(20, 22, 30), Enum.PartType.Ball)
    local e = pt("Eye" .. s, V3(2.6, 2.6, 2.6), V3(3.8 * s, 0.6, -6.0), Color3.fromRGB(90, 255, 235), Enum.PartType.Ball, M.Neon)
    local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(90, 255, 235); l.Brightness = 0.9; l.Range = 20; l.Parent = e
  end
  pt("Nose", V3(1.6, 2.4, 1.2), V3(0, -2.2, -6.9), Color3.fromRGB(20, 22, 30))
  m.PrimaryPart = m.Cranium; m.Parent = parent; return m
end

-- ===== the REAL skull: the giant's own mesh cut down to the head (EditableMesh, in-experience), so the flying skull matches the giant exactly =====
function C.skullMesh(parent, g)
  local mp = g:FindFirstChild("Mesh_0"); if not mp then return nil end
  local b = bones(g)
  C.pose(g, {})   -- rest pose: the bind relation between the mesh and the Head bone
  local hl = mp.CFrame:Inverse() * b.Head.WorldCFrame
  local tpl = C._skullTpl
  if not tpl then
    local ok, res = pcall(function()
      local AS = game:GetService("AssetService")
      local em = AS:CreateEditableMeshAsync(Content.fromUri(mp.MeshId), {FixedSize = false})
      local function inbox(v) local q = em:GetPosition(v); return q.Y > 0.04 and math.abs(q.X) < 0.30 and q.Z > -0.56 and q.Z < 0.08 end
      local sx, sy, sz, n = 0, 0, 0, 0; local sc = mp.Size.Y / 1.9
      for _, f in ipairs(em:GetFaces()) do
        local vs = em:GetFaceVertices(f); local keep = true
        for _, v in ipairs(vs) do if not inbox(v) then keep = false; break end end
        if keep then for _, v in ipairs(vs) do local q = em:GetPosition(v); sx = sx + q.X; sy = sy + q.Y; sz = sz + q.Z; n = n + 1 end else em:RemoveFace(f) end
      end
      local part = AS:CreateMeshPartAsync(Content.fromObject(em))
      part.Anchored = true; part.CanCollide = false; part.CanQuery = false; part.CanTouch = false; part.Size = mp.Size
      local sa = mp:FindFirstChildOfClass("SurfaceAppearance"); if sa then sa:Clone().Parent = part end
      part.PivotOffset = CF(sx / n * sc, sy / n * sc, sz / n * sc)
      return part
    end)
    if not ok then warn("skullMesh failed: " .. tostring(res)); return nil end
    tpl = res; C._skullTpl = tpl
  end
  local m = Instance.new("Model"); m.Name = "SkullProxy"
  local part = tpl:Clone(); part.Name = "SkullMesh"; part.Parent = m; m.PrimaryPart = part
  local sk = {Model = m, Part = part, hl = hl, eyes = {}}
  function sk.homeCF() return b.Head.WorldCFrame * hl:Inverse() * part.PivotOffset end   -- where the pivot sits while the skull is still on the neck (call after posing)
  function sk.addEyes()   -- clone the glowing eyes (call while the head is attached)
    for _, n in ipairs({"EyeL", "EyeR"}) do local e = g:FindFirstChild(n)
      if e then local c = e:Clone(); for _, d in ipairs(c:GetDescendants()) do if d:IsA("Constraint") or d:IsA("Attachment") then d:Destroy() end end
        c.Anchored = true; c.CanCollide = false; c.Transparency = 0; c.Parent = m
        local l = c:FindFirstChildOfClass("PointLight"); if l then l.Enabled = true end
        table.insert(sk.eyes, {part = c, rel = sk.homeCF():Inverse() * e.CFrame}) end end
  end
  function sk.set(cf)
    part:PivotTo(cf)
    for _, e in ipairs(sk.eyes) do e.part.CFrame = cf * e.rel end
  end
  function sk.hide() sk.set(CF(0, -400, 0)) end
  m.Parent = parent
  return sk
end
function C.chunks(parent, g, n)   -- the bone "blocks": ivory cubes and rods sampled along the body; each stores its start and launch
  local f = Instance.new("Model"); f.Name = "BoneChunks"; local rng = Random.new(3)
  local names = {"Hips", "Spine", "Spine1", "Spine2", "RightArm", "LeftArm", "RightForeArm", "LeftForeArm", "RightUpLeg", "LeftUpLeg", "RightLeg", "LeftLeg", "RightHand", "LeftHand", "RightFoot", "LeftFoot"}
  local b = bones(g); local ivory = Color3.fromRGB(236, 190, 120)
  for i = 1, n do
    local nm = names[(i - 1) % #names + 1]; local o = bonePos(b[nm])
    local rod = i % 3 == 0
    local s = rng:NextNumber(3.0, 6.5)
    local p = Instance.new("Part"); p.Name = "Chunk" .. i; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
    p.Size = rod and V3(s * 0.45, s * 0.45, s * 2.6) or V3(s, s, s) * rng:NextNumber(0.8, 1.2)
    p.Color = ivory:Lerp(Color3.fromRGB(150, 100, 62), rng:NextNumber()); p.Material = M.Slate
    p:SetAttribute("O", o + V3(rng:NextNumber(-3, 3), rng:NextNumber(-2, 2), rng:NextNumber(-3, 3)))
    p:SetAttribute("V", V3(rng:NextNumber(-9, 9), rng:NextNumber(10, 34), rng:NextNumber(-9, 9)))
    p:SetAttribute("W", V3(rng:NextNumber(-6, 6), rng:NextNumber(-6, 6), rng:NextNumber(-6, 6)))
    p:SetAttribute("R", rng:NextNumber(0, 6.28)); p.CFrame = CF(0, -300, 0); p.Parent = f
  end
  f.Parent = parent; return f
end
function C.chunkStep(f, s, outDir, groundY)   -- closed-form ballistic with one bounce; s = seconds since the pop. outDir = the way the pile falls (away from the wall)
  local g = 46
  for _, p in ipairs(f:GetChildren()) do
    local o, v, w = p:GetAttribute("O"), p:GetAttribute("V"), p:GetAttribute("W")
    local vv = v + outDir * 9
    local y0 = o.Y; local ts = (vv.Y + sqrt(vv.Y * vv.Y + 2 * g * math.max(y0 - groundY - p.Size.Y / 2, 0))) / g
    local pos
    if s <= ts then pos = o + V3(vv.X * s, vv.Y * s - 0.5 * g * s * s, vv.Z * s)
    else
      local vy2 = (vv.Y - g * ts) * -0.28; local d = s - ts; local yb = math.max(vy2 * d - 0.5 * g * d * d, 0)
      pos = V3(o.X + vv.X * (ts + (s - ts) * 0.25), groundY + p.Size.Y / 2 + yb, o.Z + vv.Z * (ts + (s - ts) * 0.25))
    end
    local spin = math.min(s, ts + 0.2)
    p.CFrame = CF(pos) * ANG(w.X * spin, w.Y * spin + p:GetAttribute("R"), w.Z * spin)
  end
end
-- ===== PebbleCannon (Astra's module, installed in ReplicatedStorage) =====
function C.pebble(S, footPos, faceTo)
  local rig = S._peb
  if rig and rig.Model.Parent then return rig end
  local R = require(RS:WaitForChild("PebbleCannon"))
  for _, ch in ipairs(S.stage:GetChildren()) do if ch.Name == "PebbleCannon" then ch:Destroy() end end
  rig = R.new(S.stage, CF(footPos, footPos + (V3(faceTo.X, footPos.Y, faceTo.Z) - footPos)))
  rig.Model:ScaleTo(C.PEBS); rig.Model:PivotTo(CF(footPos, V3(faceTo.X, footPos.Y, faceTo.Z)))
  for _, d in ipairs(rig.Model:GetDescendants()) do   -- the sunset over-exposes the cream parts: pull them down a little
    if d:IsA("BasePart") and d.Color.R + d.Color.G + d.Color.B > 2.2 then d.Color = d.Color:Lerp(Color3.new(0, 0, 0), 0.3) end
  end
  S._peb = rig; return rig
end
function C.pebbleFace(rig, P, target)   -- turn Pebble on the spot so he faces target (level)
  rig.Model:PivotTo(CFrame.lookAt(P, V3(target.X, P.Y, target.Z)))
end
function C.clean(S)   -- client-made props survive a re-stage: wipe the ones the shot libs create (the mound stays; it is reused)
  if not (S and S.stage) then return end
  for _, ch in ipairs(S.stage:GetChildren()) do
    local n = ch.Name
    if n == "BoneChunks" or n == "SkullProxy" or n == "WingShadow" or n == "FillLight" or n == "PebbleCannon" or n == "BoneDragon" or n:find("Ossuary") or n == "EggRuin" then ch:Destroy() end
  end
end
function C.fill(S, pos, br, range, col)   -- invisible warm fill light (the sunset leaves the giant's back side black)
  local p = S.stage:FindFirstChild("FillLight")
  if not p then
    p = Instance.new("Part"); p.Name = "FillLight"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V3(0.5, 0.5, 0.5); p.Parent = S.stage
    local l = Instance.new("PointLight"); l.Shadows = false; l.Parent = p
  end
  p.Position = pos; local l = p:FindFirstChildOfClass("PointLight"); l.Brightness = br or 2.5; l.Range = range or 40; l.Color = col or Color3.fromRGB(255, 232, 200)
end
function C.pebblePost() local p = C.polar(C.PEB_A, 42.3); return V3(p.X, C.topY(), p.Z) end
-- ===== BoneDragon: uses workspace.BoneDragon if Jake supplied a Meshy model, else a parts stand-in built by G.boneDragon (CastleStage3) =====
function C.dragon() return workspace:FindFirstChild("BoneDragon") or (workspace:FindFirstChild("Stage") and workspace.Stage:FindFirstChild("BoneDragon")) end
local function setGroup(dr, name, cf)
  for _, p in ipairs(dr:GetDescendants()) do
    if p:IsA("BasePart") and p:GetAttribute("G") == name then local l = p:GetAttribute("L"); if l then p.CFrame = cf * l end end
  end
end
-- pose: root CFrame; flap -1..1 (down..up); spread 0..1 (folded..fully open); bend elbow; jaw 0..1; headYaw/headPitch rad
function C.dragonPose(dr, root, flap, spread, jaw, headYaw, headPitch)
  if not dr then return end
  if dr:GetAttribute("Meshy") then dr:PivotTo(root); return end
  setGroup(dr, "body", root)
  local sp = dr:GetAttribute("Shoulder") or V3(4.5, 2.6, -2)
  for _, side in ipairs({-1, 1}) do
    local nm = side < 0 and "L" or "R"
    local fold = (1 - spread) * rad(75)
    local lift = flap * rad(34)
    local shoulder = root * CF(sp.X * side, sp.Y, sp.Z) * ANG(0, -side * fold, side * lift)
    setGroup(dr, "wingIn" .. nm, shoulder)
    local wrist = shoulder * CF(side * (dr:GetAttribute("Arm") or 24), 0, 0) * ANG(0, -side * (1 - spread) * rad(50), side * (lift * 0.7 - (1 - spread) * rad(30)))
    setGroup(dr, "wingOut" .. nm, wrist)
  end
  setGroup(dr, "neck", root)
  local head = root * CF(dr:GetAttribute("HeadOff") or V3(0, 6.4, -13.5)) * ANG(headPitch or 0, headYaw or 0, 0)
  setGroup(dr, "head", head)
  setGroup(dr, "jaw", head * ANG(rad(24) * (jaw or 0), 0, 0))
end
-- ===== OldTower egg shell: every BasePart of the tower gets a stored rest CFrame, then flies off outward by height =====
-- (the tower's model frame is rotated, so its bounding box lies: measure the parts' world extents instead. Real tower: Drum r5, 34 tall, roof discs to ~45.)
function C.towerParts(S)
  if S._tw then return S._tw end
  local tw = workspace.Bank.Worlds.LastCastle.Set.OldTower; local list = {}
  local minY, maxY, drum = 1e9, -1e9, nil
  for _, p in ipairs(tw:GetDescendants()) do
    if p:IsA("BasePart") and p.Name ~= "TowerDoor" then
      if not p:GetAttribute("Rest") then p:SetAttribute("Rest", p.CFrame) end
      local cf, sz = p:GetAttribute("Rest"), p.Size
      local ey = math.abs(cf.RightVector.Y) * sz.X / 2 + math.abs(cf.UpVector.Y) * sz.Y / 2 + math.abs(cf.LookVector.Y) * sz.Z / 2
      minY = math.min(minY, cf.Position.Y - ey); maxY = math.max(maxY, cf.Position.Y + ey)
      if p.Name == "Drum" then drum = p end
    end
  end
  for _, p in ipairs(tw:GetDescendants()) do
    if p:IsA("BasePart") and p.Name ~= "TowerDoor" then
      local rest = p:GetAttribute("Rest")
      list[#list + 1] = {p = p, rest = rest, h = (rest.Position.Y - minY) / (maxY - minY)}
    end
  end
  local door = tw:FindFirstChild("TowerDoor"); if door and not door:GetAttribute("Rest") then door:SetAttribute("Rest", door:GetPivot()) end
  local dp = drum and drum:GetAttribute("Rest").Position or V3(CX - 23, 0, -22)
  local rad = drum and (math.min(drum.Size.Y, drum.Size.Z) / 2) or 5
  S._tw = {list = list, center = V3(dp.X, minY, dp.Z), height = maxY - minY, top = maxY, radius = rad}
  return S._tw
end
function C.towerReset(S) local t = C.towerParts(S); for _, o in ipairs(t.list) do o.p.CFrame = o.rest; o.p.LocalTransparencyModifier = 0 end end
function C.towerGone(S) local t = C.towerParts(S); for _, o in ipairs(t.list) do o.p.CFrame = CF(0, -300, 0) end end
-- crack u 0..1: shells part from the top down, each tumbling outward; the last third fades them out
function C.towerCrack(S, u)
  local t = C.towerParts(S); local rng = Random.new(11)
  for i, o in ipairs(t.list) do
    local r1, r2, r3 = rng:NextNumber(), rng:NextNumber(), rng:NextNumber()
    local start = (1 - o.h) * 0.55 + r1 * 0.12          -- upper pieces leave first
    local e = sm(start, start + 0.35, u)
    if e <= 0 then o.p.CFrame = o.rest; o.p.LocalTransparencyModifier = 0
    else
      local dir = o.rest.Position - V3(t.center.X, o.rest.Position.Y, t.center.Z); dir = dir.Magnitude > 0.1 and dir.Unit or V3(1, 0, 0)
      local fall = e * e * (14 + 30 * o.h)
      local pos = o.rest.Position + dir * (e * (7 + 9 * r2)) + V3(0, math.max(e * 5 * (1 - e) * 4 - fall * 0.5, -(o.rest.Position.Y - GY) + 0.3), 0)
      o.p.CFrame = CF(pos) * ANG(e * (r3 - 0.5) * 6, e * (r2 - 0.5) * 5, e * (r1 - 0.5) * 6) * o.rest.Rotation
      o.p.LocalTransparencyModifier = sm(0.75, 1.0, u)
    end
  end
end
-- ===== Astra's BoneDragon (module in ReplicatedStorage): the broken watchtower and the wyrm that climbs out of it =====
local BDmod
local function bd() if not BDmod then BDmod = require(RS:WaitForChild("BoneDragon")) end return BDmod end
function C.rim(S)   -- the ruin's rim CFrame (centre of the broken ring, 24 above ground); -Z points at Pebble, which is also where the breach and the dragon face
  if S._rim then return S._rim end
  local t = C.towerParts(S); local c0 = V3(CX, 0, CZ)
  local rc = V3(t.center.X, 0, t.center.Z) + (c0 - V3(t.center.X, 0, t.center.Z)).Unit * 8
  local pp = C.pebblePost(); local d = V3(pp.X - rc.X, 0, pp.Z - rc.Z).Unit
  S._rim = CFrame.lookAt(V3(rc.X, GY + 24, rc.Z), V3(rc.X + d.X, GY + 24, rc.Z + d.Z)); return S._rim
end
function C.ruin(S)
  local m = S._ruin
  if not (m and m.Parent) then m = bd().crackedTower(S.stage, C.rim(S)); m.Name = "EggRuin"; S._ruin = m end
  return m
end
function C.ruinFade(S, u)   -- 0 hidden .. 1 solid
  local m = C.ruin(S)
  for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = (u <= 0.01) and 1 or (1 - u) end end
end
-- mode "climb" (cue clock t from 0), "flap" (speed), "roar", "idle". place = optional pivot CFrame (the dragon's root) that overrides the cue's own root. gaze = optional point to look at.
function C.wyrm(S, mode, t, speed, place, gaze)
  local d = S._wyrm
  if not (d and d.Model.Parent) or S._wmode ~= mode .. tostring(speed) then
    if d and d.Model.Parent then d:destroy() end
    d = bd().new(S.stage, C.rim(S)); S._wyrm = d; S._wmode = mode .. tostring(speed)
    d:climbOut()
    if mode ~= "climb" then d:seek(2.6) end
    if mode == "flap" then d:flap(speed or 1) elseif mode == "roar" then d:roar() elseif mode == "idle" then d:idle() end
  end
  d:lookAt(gaze)
  d:seek(math.max(0, t))
  if place then d.Model:PivotTo(place) end
  return d
end
function C.wyrmEye(d)   -- the cyan eye (a neon "Witchlight" part) on the dragon's left (-x) or right (+x) side of the head
  local best
  for _, p in ipairs(d.Model:GetDescendants()) do if p:IsA("BasePart") and p.Name == "Witchlight" then
    local lp = d.Model:GetPivot():PointToObjectSpace(p.Position)
    if not best or lp.X > best.lx then best = {p = p, lx = lp.X} end
  end end
  return best and best.p
end
function C.dragon() return nil end
function C.dragonPose() end

-- ===== placement solvers =====
function C.tan(a) return V3(cos(rad(a)), 0, -sin(rad(a))) end
function C.snapTo(g, name, target, mask, maxd)   -- move the whole giant so a bone lands on a world point (clamped)
  local d = (target - C.bonePos(g, name)) * (mask or V3(1, 1, 1)); local m = maxd or 14
  if d.Magnitude > m then d = d.Unit * m end
  g:PivotTo(g:GetPivot() + d); C.syncEyes(g); return d
end
function C.alignKnee(g, a)   -- slide the giant sideways so the shot knee is on Pebble's radial line
  local P = C.pebblePost(); local t = C.tan(a); local dt = (C.kneePos(g) - P):Dot(t); g:PivotTo(g:GetPivot() - t * dt); C.syncEyes(g)
end
function C.kneelSolve(g)   -- g posed KNEEL, placed at GIANT_R with dy = -KNEEL_DROP, knee aligned. Returns dr (radial), dy (vertical), dt (tangent) that put the chin on the wall top in front of Pebble
  local chin = C.chinPos(g); local o, T = C.out(C.GIANT_A), C.tan(C.GIANT_A)
  local now = (chin - V3(CX, 0, CZ)):Dot(o)
  local tn = (chin - V3(CX, 0, CZ)):Dot(T)
  return {dr = clamp(44.3 - now, -30, 30), dy = clamp(C.topY() - 0.3 - chin.Y, -8, 9), dt = -7.5 - tn, chin = chin}
end
-- a low earth mound rises under the kneeling giant (its knees would hang in the air otherwise, because the chin only meets the wall top if the giant is lifted)
function C.mound(S, g, ks, u)
  local m = S.stage:FindFirstChild("KneelMound")
  if not m then
    m = Instance.new("Part"); m.Name = "KneelMound"; m.Shape = Enum.PartType.Ball; m.Anchored = true; m.CanCollide = false; m.CanQuery = false; m.CastShadow = false
    local hit = workspace:Raycast(C.rt(70, 40, 60), V3(0, -300, 0)); local col, mat = Color3.fromRGB(104, 112, 48), M.Grass
    if hit then if hit.Instance:IsA("Terrain") then col = workspace.Terrain:GetMaterialColor(hit.Material); mat = hit.Material else col = hit.Instance.Color; mat = hit.Instance.Material end end
    m.Color = col; m.Material = (mat == Enum.Material.Air) and M.Grass or mat; m.Size = V3(60, 16, 46); m.Parent = S.stage
  end
  local topH = math.max(0, ks.dy + 3.0 - 3.2)   -- knee y at full kneel is GY+3+dy; the mound top sits 3.2 under the knee centre
  local h = topH * u
  local cen = C.rt(C.GIANT_R + ks.dr + 1, -7.5, 0)
  m.CFrame = CFrame.lookAt(V3(cen.X, GY + h - 8, cen.Z), V3(cen.X, GY + h - 8, cen.Z) - C.out(C.GIANT_A)); m.Transparency = h < 0.05 and 1 or 0
end
function C.kneelPlace(S, g, ks, u, extra)   -- put the giant at kneel progress u (0 stand .. 1 chin on wall); the pose must already be set
  C.place(g, C.GIANT_A, C.GIANT_R + ks.dr * u, -C.KNEEL_DROP * u + ks.dy * u + (extra or 0)); C.alignKnee(g, C.GIANT_A)
  g:PivotTo(g:GetPivot() + C.tan(C.GIANT_A) * ks.dt * u); C.syncEyes(g); C.mound(S, g, ks, u)
end
return C
