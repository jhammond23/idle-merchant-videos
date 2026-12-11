-- ReplicatedStorage.FFStills (Claude, 12-11): Gate 1 still setups for "FISH FOOD". Each still builds its actors into workspace.FF.Act,
-- then sets the lighting preset and the portrait camera (rolled 90 for the landscape canvas). ST.run(name) -> info string.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("FFCommon"):Clone())
local W = require(RS:WaitForChild("FFWorld"):Clone())
local SP = require(RS:WaitForChild("FFSerpent"):Clone())   -- splash/waterfall helpers (the old mesh placement is retired)
local SV = RS:FindFirstChild("Serpents") and require(RS.Serpents:Clone()) or require(RS:WaitForChild("FFSerpentsStub"):Clone())
local CA = require(RS:WaitForChild("FFCast"):Clone())
local ST = {S = {}}
ST.SV = SV
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, cos, sin = math.rad, math.cos, math.sin
local M = Enum.Material
local T = workspace.Terrain
local O = K.O

function ST.act()
  local root = K.root()
  local a = root:FindFirstChild("Act"); if a then a:Destroy() end
  a = Instance.new("Folder"); a.Name = "Act"; a.Parent = root
  return a
end
-- terrain extras that a still adds (the wall of water, the bulge); removed by ST.clearExtras()
_G.FFEXTRAS = _G.FFEXTRAS or {}
function ST.clearExtras()
  for _, e in ipairs(_G.FFEXTRAS) do T:FillBlock(e[1], e[2], M.Air) end
  _G.FFEXTRAS = {}
end
local function waterBlock(cf, size) T:FillBlock(cf, size, M.Water); table.insert(_G.FFEXTRAS, {cf, size}) end
local function waterBall(c, r)
  T:FillBall(c, r, M.Water)
  local top = c.Y + r
  if top > 0 then table.insert(_G.FFEXTRAS, {CF(c.X, top / 2 + 0.01, c.Z), V3(r * 2 + 8, top + 0.02, r * 2 + 8)}) end
end

-- serpent with an optional rider standing on its head top
local RIDERS = {"TownKidFinn", "TownKidNell", "TownKidBea", "Mira", "Prince", "Princess", "Brick", "Bard", "Herald", "Bandit", "Merchant", "Farmer"}
-- serp(A, variant, waterPoint, yaw, scale, o): builds through the Serpents API (Astra's module or the stub), poses, places, splashes, adds a rider on RiderSpot
-- o = {rise, arc, twist, headPitch, headYaw, jaw, swim, rider = true|"hero"|"kid"|castName, pose, face, splash (strength or false), paint}
local function serp(A, kind, pos, yaw, s, o)
  o = o or {}
  local m = SV.build(kind, s)
  m.Parent = A
  m:PivotTo(CF(pos.X, pos.Y, pos.Z) * ANG(0, rad(yaw or 0), 0))
  SV.pose(m, {rise = o.rise or 1, arc = o.arc or 0.3, twist = o.twist or 0, headPitch = o.headPitch or 0, headYaw = o.headYaw or 0, jaw = o.jaw or 0, swim = o.swim or 0, blink = 0, eyeGlow = o.eyeGlow or 0, waterY = pos.Y})
  if o.splash ~= false then SV.splash(m, o.splash or 1) end
  if o.paint then SV.setPaint(m, true) end
  if o.rider then
    local spot = m:FindFirstChild("RiderSpot", true)
    local top = spot.WorldPosition
    local face = o.face or (top + spot.WorldCFrame.LookVector * 10)
    local r
    if o.rider == "hero" then r = CA.heroOld(A, top, face)
    elseif o.rider == "kid" then r = CA.heroKid(A, top, face)
    else
      local ok
      ok, r = pcall(CA.cast, o.rider == true and RIDERS[(math.floor(pos.X + pos.Z) % #RIDERS) + 1] or o.rider, "Rider", top, face, A, {scale = o.rs or 1})
      if ok and r then CA.ropeBelt(r); CA.shellNecklace(r, math.floor(pos.X)) else r = nil end
    end
    if r then CA.pose(r, CA.POSES[o.pose or "hero"]) end
    return m, r, top
  end
  return m
end
ST.serp = serp

-- camera relative to a serpent's head top: fwd = the serpent's facing (yaw), positive d = in front of the face
function ST.rel(top, yaw, d, dy, side, look)
  local f = (CF() * ANG(0, rad(yaw), 0)).LookVector
  local r = V3(-f.Z, 0, f.X)
  local pos = top + f * d + V3(0, dy, 0) + r * (side or 0)
  local tgt = top + (look or V3(0, 3, 0))
  return CFrame.lookAt(pos, tgt)
end

-- ===== the armada (used by f0, sea standing up, aerial, paint) =====
function ST.armada(A, o)
  o = o or {}
  local rng = Random.new(o.seed or 77)
  local n = o.n or 140
  local made = 0
  local x0, x1, z0, z1 = o.x0 or 63350, o.x1 or 64650, o.z0 or -1700, o.z1 or -500
  for i = 1, n do
    local x, z = rng:NextNumber(x0, x1), rng:NextNumber(z0, z1)
    local skip = o.clear and (V3(x, 0, z) - o.clear).Magnitude < (o.clearR or 120)
    if not skip then
      local kind = SP.ARMY[rng:NextInteger(1, #SP.ARMY)]
      local h = rng:NextNumber(o.h0 or 55, o.h1 or 95)
      local yaw = (o.yaw or 0) + rng:NextNumber(-35, 35)
      local near = o.riderNear and (V3(x, 0, z) - o.riderNear).Magnitude < (o.riderR or 260)
      serp(A, kind, V3(x, 0, z), yaw, h, {rider = near and true or nil, splash = true, rate = 12, pose = (i % 3 == 0) and "cheer" or "hero"})
      made = made + 1
    end
    if i % 8 == 0 then task.wait() end
  end
  return made
end

-- ===== STILLS =====
-- 601 frame 0: the grown hero on his serpent's head, the whole sea of serpents rising behind
ST.S.f0 = function(A)
  local H = V3(64000, 0, -1250)
  local m, hero, top = serp(A, "hero", H, -25, 112, {rider = "hero", pose = "hero", face = V3(64010, 100, -1400), sink = 0.08})
  ST.armada(A, {n = 130, z0 = -1190, z1 = -380, x0 = 63450, x1 = 64550, yaw = 0, h0 = 70, h1 = 150, riderNear = V3(64000, 0, -1080), riderR = 150, seed = 3, clear = H, clearR = 45})
  waterBlock(CF(64000, 30, -360), V3(2400, 60, 80))
  for x = 62900, 65100, 220 do SP.splash(A, V3(x, 60, -360), 60, {rate = 30, foamT = 1, innerT = 1}) end
  CA.heroFace(hero, "determined")
  hero:ScaleTo(hero:GetScale() * 1.45); hero:SetAttribute("Hip", hero:GetAttribute("Hip") * 1.45); CA.place(hero, top, top + (CF() * ANG(0, rad(-25), 0)).LookVector * 50)
  local f = (CF() * ANG(0, rad(-25), 0)).LookVector
  local cam = CFrame.lookAt(top + f * 58 + V3(0, 2, 0) + V3(-f.Z, 0, f.X) * 22, top - f * 70 + V3(0, -22, 0))
  return {light = "ff_f0", cam = cam, V = 72, info = "top " .. tostring(top)}
end

-- 602 festival harbor wide: the crowd on the pier and quay, the tiny raft at the pier tip
local function pierCrowd(A, n, poses, face, seed)
  local spots = {}
  local rng = Random.new(seed or 5)
  local z0, z1 = O.quay.Z + 20, O.pierEnd.Z - 16
  for i = 1, n do
    local side = (i % 2 == 0) and -1 or 1
    local z = z0 + (z1 - z0) * rng:NextNumber()
    local x = 64000 + side * rng:NextNumber(1.5, 4.8)
    spots[#spots + 1] = {V3(x, 5, z), face or V3(64000 + side * -30, 5, z + 30)}
  end
  for i = 1, math.floor(n * 0.8) do
    local x = 63700 + 600 * rng:NextNumber()
    if math.abs(x - 64000) > 10 then spots[#spots + 1] = {V3(x, 6, O.quay.Z + rng:NextNumber(4, 12)), face or V3(64000, 6, -1860)} end
  end
  return CA.crowd(A, spots, {poses = poses, seed = seed})
end
ST.pierCrowd = pierCrowd
local function kidRaft(A, pos, yaw, rot, kz)
  local r = W.raft(A, CF(pos) * ANG(0, rad(yaw or 0), 0), {name = "HeroRaft", s = 1, carve = rot and {rot = rot} or nil})
  pos = pos + V3(0, 0, kz or 0)
  local kid = CA.heroKid(A, pos + V3(0, 1.2, 0), pos + V3(0, 1.2, -10))
  CA.heroFace(kid, "overlooked")
  CA.pose(kid, CA.POSES.hugup)
  kid:PivotTo(kid:GetPivot() + V3(0, -1.6, 0))
  return r, kid
end
ST.kidRaft = kidRaft
ST.S.harbor = function(A)
  pierCrowd(A, 110, {"laugh", "point", "laugh2", "cheer"}, nil, 5)
  local raft, kid = kidRaft(A, V3(64000, 0.4, O.pierEnd.Z + 12), 0)
  CA.heroFace(kid, "overlooked")
  local son = CA.captainSon(A, V3(64000, 5, O.pierEnd.Z - 4), V3(64000, 5, O.pierEnd.Z + 20))
  CA.face(son, "smug")
  local cam = CFrame.lookAt(V3(64046, 30, -1772), V3(63994, 9, -1950))
  return {light = "ff_gold", cam = cam, V = 66}
end

-- 610 the king laughing on his balcony
ST.S.king = function(A)
  local p = V3(63800, 36, -2093)
  local king = CA.king(A, p, V3(63990, 36, -1900))
  CA.pose(king, CA.POSES.kinglaugh); CA.face(king, "laugh")
  local h = CA.cast("Herald", "Herald", p + V3(7, 0, -3), V3(63990, 36, -1900), A); CA.pose(h, CA.POSES.point); CA.face(h, "laugh")
  local cam = CFrame.lookAt(p + V3(9, 3.6, 15), p + V3(0.5, 5.4, 0))
  return {light = "ff_gold", cam = cam, V = 40}
end

-- 613 night top-down: the speck raft, the shadow bigger than the harbor slides under it
ST.S.nighttop = function(A)
  local P = O.night
  local raft, kid = kidRaft(A, V3(P.X, 0.4, P.Z), 20)
  CA.pose(kid, CA.POSES.sitlook)
  local m = SP.place(A, "hero", V3(P.X - 60, -26, P.Z + 40), 60, 460, {sink = 0.5})
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("MeshPart") then d.TextureID = ""; d.Color = C(6, 8, 16) end end
  local cf, sz = m:GetBoundingBox(); m:PivotTo(m:GetPivot() + V3(0, -3.5 - (cf.Position.Y + sz.Y / 2), 0))
  ST.freckles(A, m, 220, 1.7)
  local lan = K.part(A, "RaftLantern", V3(0.7, 1, 0.7), CF(P.X + 1.6, 2.2, P.Z + 1.2), C(255, 200, 110), M.Neon)
  K.plight(lan, C(255, 190, 110), 2.5, 22)
  local cam = CFrame.lookAt(V3(P.X, 300, P.Z), V3(P.X, 0, P.Z), V3(0, 0, -1)) * ANG(0, 0, rad(8))
  return {light = "ff_night", over = {water = {C(34, 80, 132), 0.72, 0.45, 0.08, 6}}, cam = cam, V = 60}
end

-- glowing aqua freckles on a serpent's back (down rays onto the mesh)
function ST.freckles(A, m, n, d)
  local cf, sz = m:GetBoundingBox()
  local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = {m}
  local rng = Random.new(5)
  local made = 0
  for i = 1, n * 4 do
    if made >= n then break end
    local p = cf.Position + V3(rng:NextNumber(-sz.X / 2, sz.X / 2), sz.Y, rng:NextNumber(-sz.Z / 2, sz.Z / 2))
    local res = workspace:Raycast(p, V3(0, -sz.Y * 2, 0), params)
    if res then
      local b = K.part(A, "Freckle", V3(d, d, d), CF(res.Position + V3(0, d * 0.2, 0)), C(110, 240, 255), M.Neon, Enum.PartType.Ball)
      b.CastShadow = false; made = made + 1
    end
  end
  return made
end

-- 615 underwater: the raft's silhouette above, a golden eye the size of a house opens below
-- the giant eye: an illustrated glowing eye on a SurfaceGui (radial layers, slit pupil, glint), set in a dark socket
local function circ(par, size, col, z, tr)
  local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(0.5, 0.5); f.Size = UDim2.fromScale(size, size)
  f.BackgroundColor3 = col; f.BorderSizePixel = 0; f.ZIndex = z; f.BackgroundTransparency = tr or 0
  local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = f
  f.Parent = par; return f
end
function ST.eye(A, pos, d, look, open, look2)
  local f = Instance.new("Model"); f.Name = "GiantEye"; f.Parent = A
  local cf = CFrame.lookAt(pos, look)
  local skin = K.part(f, "Socket", V3(d * 1.5, d * 1.5, d * 1.5), cf * CF(0, 0, d * 0.5), C(10, 16, 32), M.SmoothPlastic, Enum.PartType.Ball); skin.CastShadow = false
  local board = K.part(f, "EyeBoard", V3(d * 1.3, d * 1.3, 0.2), cf * CF(0, 0, -d * 0.2), C(0, 0, 0), M.SmoothPlastic); board.Transparency = 1; board.CastShadow = false
  local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.CanvasSize = Vector2.new(1024, 1024); g.LightInfluence = 0; g.Brightness = 1.15; g.Parent = board
  circ(g, 1.0, C(255, 150, 30), 1, 0.75)
  circ(g, 0.9, C(255, 170, 40), 2, 0.45)
  local iris = circ(g, 0.8, C(255, 255, 255), 3)
  local gr = Instance.new("UIGradient"); gr.Rotation = 90
  gr.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C(255, 236, 150)), ColorSequenceKeypoint.new(0.5, C(255, 180, 40)), ColorSequenceKeypoint.new(1, C(200, 90, 10))}); gr.Parent = iris
  local st = Instance.new("UIStroke"); st.Thickness = 18; st.Color = C(110, 40, 6); st.Parent = iris
  for k = 0, 23 do
    local r = Instance.new("Frame"); r.AnchorPoint = Vector2.new(0.5, 0.5); r.Size = UDim2.fromScale(0.012, 0.34); r.Rotation = k * 15
    local a = math.rad(k * 15); r.Position = UDim2.fromScale(0.5 + math.sin(a) * 0.24, 0.5 - math.cos(a) * 0.24)
    r.BackgroundColor3 = (k % 2 == 0) and C(255, 246, 200) or C(190, 100, 20); r.BackgroundTransparency = 0.35; r.BorderSizePixel = 0; r.ZIndex = 4; r.Parent = g
  end
  circ(g, 0.36, C(255, 250, 220), 5, 0.55)
  local pu = Instance.new("Frame"); pu.AnchorPoint = Vector2.new(0.5, 0.5); pu.Position = UDim2.fromScale(0.5, 0.5); pu.Size = UDim2.fromScale(0.13, 0.66 * (open or 0.85))
  pu.BackgroundColor3 = C(6, 4, 10); pu.BorderSizePixel = 0; pu.ZIndex = 6; pu.Parent = g
  local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0.5, 0); pc.Parent = pu
  local gl = circ(g, 0.11, C(255, 255, 255), 7); gl.Position = UDim2.fromScale(0.64, 0.33)
  local gl2 = circ(g, 0.05, C(255, 255, 255), 7); gl2.Position = UDim2.fromScale(0.36, 0.66)
  if look2 then local lp = K.part(f, "EyeLight", V3(1, 1, 1), cf * CF(0, 0, -d * 0.6), C(255, 255, 255), M.SmoothPlastic); lp.Transparency = 1; K.plight(lp, C(255, 186, 70), 1.2, d * 1.2) end
  local be = K.part(f, "BubbleEmit", V3(d, 1, d), cf * CF(0, d * 0.5, -d * 0.2), C(255, 255, 255), M.SmoothPlastic); be.Transparency = 1
  K.emitter(be, "Bubbles", {rate = 20, col = C(200, 230, 255), s0 = 0.4, s1 = 0.8, a0 = 0.3, a1 = 0.6, l0 = 3, l1 = 6, v0 = 3, v1 = 6, spread = 25, le = 0.5, tex = "rbxasset://textures/particles/sparkles_main.dds"})
  return f
end
ST.S.eye = function(A)
  local P = O.night
  local raft, kid = kidRaft(A, V3(P.X, 0.4, P.Z), 20)
  CA.pose(kid, CA.POSES.sitlook)
  local camPos = V3(P.X + 10, -78, P.Z - 46)
  local rp = V3(P.X, 0, P.Z)
  local dir = (rp - camPos).Unit
  -- a big moon straight behind the raft (seen through the surface): the raft becomes a silhouette in its glow
  local moon = K.part(A, "FakeMoon", V3(360, 360, 360), CF(rp + dir * 2600), C(220, 236, 255), M.Neon, Enum.PartType.Ball); moon.CastShadow = false
  local halo = K.part(A, "MoonHalo", V3(700, 700, 700), CF(rp + dir * 2700), C(120, 160, 230), M.Neon, Enum.PartType.Ball); halo.Transparency = 0.75; halo.CastShadow = false
  -- the serpent's head mass around the eye
  local m = SP.place(A, "hero", V3(P.X - 20, -90, P.Z + 40), 160, 260, {sink = 0.5})
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("MeshPart") then d.TextureID = ""; d.Color = C(12, 20, 40) end end
  local cf, sz = m:GetBoundingBox(); m:PivotTo(m:GetPivot() + V3(0, -62 - (cf.Position.Y + sz.Y / 2), 0))
  ST.freckles(A, m, 120, 1.6)
  local ep = V3(P.X + 7, -44, P.Z - 16)
  ST.eye(A, ep, 24, camPos, 0.85)
  local lk = K.part(A, "KidUnderLight", V3(1, 1, 1), CF(P.X, -3, P.Z), C(255, 255, 255), M.SmoothPlastic); lk.Transparency = 1
  local sl = Instance.new("SpotLight"); sl.Face = Enum.NormalId.Top; sl.Color = C(255, 190, 80); sl.Brightness = 6; sl.Range = 16; sl.Angle = 70; sl.Parent = lk
  local cam = CFrame.lookAt(camPos, rp:Lerp(ep, 0.42))
  return {light = "ff_under", over = {water = {C(30, 80, 140), 0.92, 0.1, 0.05, 4}, bloom = 0.35, bthr = 1.4, ex = 1.1}, cam = cam, V = 80}
end

-- neon disc eye (reads through water from above)
function ST.eyeNeon(A, pos, d, look, open)
  local f = Instance.new("Model"); f.Name = "GiantEyeN"; f.Parent = A
  local cf = CFrame.lookAt(pos, look)
  local function disc(n, dd, z, col, mat, tr)
    local x = K.part(f, n, V3(0.4, dd, dd), cf * CF(0, 0, -z) * ANG(0, rad(90), 0), col, mat, Enum.PartType.Cylinder)
    x.CastShadow = false; if tr then x.Transparency = tr end; return x
  end
  disc("Glow", d * 1.35, 0, C(150, 60, 8), M.Neon, 0.7)
  disc("Rim", d * 1.06, 0.2, C(90, 34, 4), M.Neon)
  disc("Iris", d, 0.4, C(210, 104, 8), M.Neon)
  disc("IrisMid", d * 0.68, 0.6, C(236, 150, 30), M.Neon)
  disc("IrisCore", d * 0.34, 0.8, C(250, 196, 90), M.Neon)
  for k = 0, 17 do
    local a = rad(k * 20)
    local s = K.part(f, "Fleck", V3(d * 0.025, d * 0.3, 0.3), cf * CF(math.cos(a) * d * 0.33, math.sin(a) * d * 0.33, -0.9) * ANG(0, 0, a + rad(90)), (k % 2 == 0) and C(250, 190, 90) or C(120, 50, 6), M.Neon); s.CastShadow = false
  end
  local pu = K.part(f, "Pupil", V3(d * 0.13, d * 0.74 * (open or 0.85), 0.5), cf * CF(0, 0, -1.1), C(4, 4, 8), M.SmoothPlastic); pu.CastShadow = false
  local pc = K.part(f, "PupilEndA", V3(0.5, d * 0.13, d * 0.13), cf * CF(0, d * 0.37 * (open or 0.85), -1.1) * ANG(0, rad(90), 0), C(4, 4, 8), M.SmoothPlastic, Enum.PartType.Cylinder)
  local pd = K.part(f, "PupilEndB", V3(0.5, d * 0.13, d * 0.13), cf * CF(0, -d * 0.37 * (open or 0.85), -1.1) * ANG(0, rad(90), 0), C(4, 4, 8), M.SmoothPlastic, Enum.PartType.Cylinder)
  local g1 = K.part(f, "Glint", V3(d * 0.08, d * 0.08, d * 0.08), cf * CF(d * 0.15, d * 0.18, -1.3), C(255, 255, 255), M.Neon, Enum.PartType.Ball); g1.CastShadow = false
  return f
end

-- 617 (Gate 1 "eye under the raft"): above the glassy night water, the raft sits over a giant glowing eye
ST.S.eyetop = function(A)
  local P = O.night
  local raft, kid = kidRaft(A, V3(P.X, 0.4, P.Z), 20)
  CA.pose(kid, CA.POSES.sitlook); CA.heroFace(kid, "shocked")
  local m = SP.place(A, "hero", V3(P.X + 20, -60, P.Z + 60), 200, 300, {sink = 0.5})
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("MeshPart") then d.TextureID = ""; d.Color = C(12, 20, 40) end end
  local cf, sz = m:GetBoundingBox(); m:PivotTo(m:GetPivot() + V3(0, -14 - (cf.Position.Y + sz.Y / 2), 0))
  ST.freckles(A, m, 200, 1.8)
  ST.eyeNeon(A, V3(P.X + 1, -7, P.Z + 2), 30, V3(P.X + 1, 100, P.Z - 30), 0.85)
  local lk = K.part(A, "KidUnderLight", V3(1, 1, 1), CF(P.X, -1, P.Z), C(255, 255, 255), M.SmoothPlastic); lk.Transparency = 1
  local sl = Instance.new("SpotLight"); sl.Face = Enum.NormalId.Top; sl.Color = C(255, 190, 80); sl.Brightness = 5; sl.Range = 14; sl.Angle = 80; sl.Parent = lk
  local cam = CFrame.lookAt(V3(P.X + 12, 46, P.Z - 26), V3(P.X + 1, -4, P.Z + 1))
  return {light = "ff_night", over = {water = {C(20, 60, 110), 0.95, 0.35, 0.05, 4}}, cam = cam, V = 66}
end

-- 621 island dawn reveal
ST.S.island = function(A)
  local L = O.lagoon
  local spots = {}
  local rng = Random.new(8)
  for i = 1, 150 do
    local a = rad(rng:NextNumber(48, 132)); local rr = rng:NextNumber(222, 256)
    local x, z = L.X + cos(a) * rr, L.Z + sin(a) * rr
    local g = W.ground(x, z)
    if g.Y > 0.5 then spots[#spots + 1] = {g, V3(L.X, g.Y, L.Z - 200), (i % 5 == 0) and rng:NextNumber(1.15, 1.3) or rng:NextNumber(0.72, 1.05)} end
  end
  CA.islanders(A, spots, {seed = 4})
  local sp = {{-62, 150, 30}, {70, 165, 34}, {-20, 196, 28}, {40, 206, 26}, {-95, 205, 24}, {105, 215, 25}, {5, 120, 22}}
  for i, s in ipairs(sp) do
    serp(A, SP.ARMY[(i % #SP.ARMY) + 1], V3(L.X + s[1], 0, L.Z + s[2]), 180 + rng:NextNumber(-40, 40), s[3], {rider = true, rate = 14, pose = (i % 2 == 0) and "cheer" or "hero"})
  end
  for i = 1, 10 do
    local a = rng:NextNumber(0, math.pi * 2); local rr = rng:NextNumber(40, 170)
    serp(A, SP.ARMY[(i % #SP.ARMY) + 1], V3(L.X + cos(a) * rr, 0, L.Z + sin(a) * rr - 40), rng:NextNumber(0, 360), rng:NextNumber(30, 44), {rider = (i % 2 == 0) and true or nil, rate = 10, pose = "cheer"})
  end
  local cam = CFrame.lookAt(V3(L.X - 300, 120, L.Z - 230), V3(L.X + 60, 10, L.Z + 190))
  return {light = "ff_dawn", cam = cam, V = 70}
end

-- 623 the lagoon: dozens of serpents surface at once, riders standing on their heads
ST.S.lagoon = function(A)
  local L = O.lagoon
  local rng = Random.new(12)
  local cam0 = V3(L.X + 20, 30, L.Z - 290)
  local n = 0
  for row = 0, 5 do
    local z = L.Z - 175 + row * 62
    local cnt = 4 + row
    for k = 1, cnt do
      local x = L.X + (k - (cnt + 1) / 2) * (300 / cnt) + rng:NextNumber(-14, 14)
      local zz = z + rng:NextNumber(-14, 14)
      local yaw = math.deg(math.atan2(-(cam0.X - x), -(cam0.Z - zz))) + rng:NextNumber(-35, 35)
      serp(A, SP.ARMY[rng:NextInteger(1, #SP.ARMY)], V3(x, 0, zz), yaw, rng:NextNumber(34, 50), {rider = true, rate = 40, pose = (n % 3 == 0) and "cheer" or "hero"})
      n = n + 1
    end
  end
  local cam = CFrame.lookAt(cam0, V3(L.X, 16, L.Z + 40))
  return {light = "ff_dawn", cam = cam, V = 64, info = "serpents " .. n}
end

-- 624 the raft fence
ST.S.fence = function(A)
  local L = O.lagoon
  local rng = Random.new(3)
  local kids = {}
  for i = 1, 7 do local aa = rad(101 + i * 2.6); local x, z = L.X + cos(aa) * 259, L.Z + sin(aa) * 259; kids[#kids + 1] = {W.ground(x, z), V3(L.X, 0, L.Z), rng:NextNumber(0.75, 1.1)} end
  CA.islanders(A, kids, {seed = 9, poses = {"point", "arms", "hero"}})
  local wide = _G.FFFENCEWIDE
  local a0, a1 = rad(wide and 80 or 89), rad(wide and 112 or 97)
  local p = W.ground(L.X + cos(a0) * (wide and 238 or 249), L.Z + sin(a0) * (wide and 238 or 249))
  local q = W.ground(L.X + cos(a1) * 270, L.Z + sin(a1) * 270)
  local cam = CFrame.lookAt(p + V3(0, wide and 16 or 5.5, 0), q + V3(0, 4.2, 0))
  return {light = "ff_dawn", cam = cam, V = wide and 62 or 50}
end

-- 631 fog return: rear rider shot, the harbor appears
ST.S.fog = function(A)
  local H = V3(64030, 0, -1730)
  local m, hero, top = serp(A, "hero", H, 0, 120, {rider = "hero", pose = "hero", face = V3(64000, 60, -2100), sink = 0.08, rate = 30})
  CA.pose(hero, CA.POSES.arms)
  local pos = top + V3(10, 12, 34)
  local cam = CFrame.lookAt(pos, V3(63990, 10, -2080))
  return {light = "ff_fog", cam = cam, V = 64}
end

-- 635 the eruption: extreme low angle from the dock boards
-- front-most point of the head (highest band of the mesh, furthest along f)
function ST.snout(m, f, band)
  local cf, sz = m:GetBoundingBox()
  local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = {m}
  local best, bestS
  local topY = -1e9
  local hits = {}
  for i = 0, 40 do for j = 0, 40 do
    local p = cf.Position + V3(-sz.X / 2 + i * sz.X / 40, sz.Y, -sz.Z / 2 + j * sz.Z / 40)
    local res = workspace:Raycast(p, V3(0, -sz.Y * 2.2, 0), params)
    if res then hits[#hits + 1] = res.Position; if res.Position.Y > topY then topY = res.Position.Y end end
  end end
  for _, h in ipairs(hits) do
    if h.Y > topY - (band or 8) then local s = h:Dot(f); if not bestS or s > bestS then bestS = s; best = h end end
  end
  return best, topY
end
-- drop a point onto the serpent surface (ray down)
function ST.onSurf(m, p)
  local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = {m}
  local res = workspace:Raycast(p + V3(0, 60, 0), V3(0, -200, 0), params)
  return res and res.Position or p
end
ST.S.erupt = function(A)
  local tip = O.pierEnd
  local H = V3(64016, 0, tip.Z + 120)
  local yaw = -12
  local m = SP.place(A, "hero", H, yaw, 128, {sink = 0.04})
  SP.splash(A, V3(H.X, 0, H.Z), 46, {rate = 90, foamT = 0.4, innerT = 0.2})
  local top = SP.top(m, {n = 34})
  local f = (CF() * ANG(0, rad(yaw), 0)).LookVector
  local sn = ST.snout(m, f, 9)
  local rp = ST.onSurf(m, sn - f * 3)
  local hero = CA.heroOld(A, rp, rp + f * 40); hero:ScaleTo(hero:GetScale() * 1.3); hero:SetAttribute("Hip", hero:GetAttribute("Hip") * 1.3); CA.place(hero, rp, rp + f * 40)
  CA.pose(hero, CA.POSES.arms); CA.heroFace(hero, "determined")
  SP.waterfall(A, top + V3(0, -16, 4), 10, 110, {rate = 300})
  local kp = ST.onSurf(m, sn - f * 2 + V3(-f.Z, 0, f.X) * 5)
  local r = W.raft(A, CF(kp + V3(0, 0.6, 0)) * ANG(0, rad(yaw + 20), 0) * ANG(rad(-16), 0, rad(6)), {name = "LittleRaft", s = 0.9, carve = {font = Enum.Font.IndieFlower}})
  local lk = CA.cast("TownKidBea", "LittleKid", kp + V3(0, 1.3, 0), kp + V3(0, 1.3, 0) + f * 30, A, {scale = 0.85}); CA.pose(lk, CA.POSES.hug); CA.face(lk, "shock")
  lk:PivotTo(lk:GetPivot() + V3(0, -1.4, 0))
  local spots = {}
  for i = 1, 12 do spots[#spots + 1] = {V3(64000 + ((i % 2 == 0) and -4.5 or 4.5), 5, tip.Z - 44 - i * 5), V3(64016, 80, tip.Z + 70)} end
  CA.crowd(A, spots, {poses = {"gasp"}, face = "shock", seed = 2})
  local cam = CFrame.lookAt(V3(63998, 6.3, tip.Z - 34), top + V3(0, -52, 0))
  return {light = "ff_gold", cam = cam, V = 80}
end

-- 641 the whole sea stood up: wide from the dock past the hero
-- a rising wall of sea: stepped water blocks (a slope), foam and spray on every lip
function ST.seaWall(A, x0, x1, z, steps)
  local tops = {}
  for i, s in ipairs(steps) do
    local zz = z + (i - 1) * s[2]
    waterBlock(CF((x0 + x1) / 2, s[1] / 2, zz), V3(x1 - x0, s[1], s[2] + 2))
    for x = x0 + 80, x1 - 80, 150 do SP.splash(A, V3(x, s[1], zz - s[2] / 2), 55 + i * 10, {rate = 22, foamT = 1, innerT = 1}) end
    tops[i] = {s[1], zz}
  end
  return tops
end
ST.S.seaup = function(A)
  local tip = O.pierEnd
  local WZ = tip.Z + 400
  local tops = ST.seaWall(A, 61800, 66200, WZ, {{70, 70}, {150, 70}, {230, 70}, {300, 90}})
  local rng = Random.new(21)
  for i = 1, 110 do
    local k = rng:NextInteger(1, #tops)
    local y, zz = tops[k][1], tops[k][2]
    local x = 64000 + rng:NextNumber(-1000, 1000)
    serp(A, SP.ARMY[rng:NextInteger(1, #SP.ARMY)], V3(x, y, zz + rng:NextNumber(-20, 20)), rng:NextNumber(-40, 40), rng:NextNumber(90, 190) * (0.7 + k * 0.12), {splash = (i % 3 == 0), rate = 20, sink = 0.15})
    if i % 10 == 0 then task.wait() end
  end
  for i = 1, 18 do
    local x = 64000 + rng:NextNumber(-500, 500)
    serp(A, SP.ARMY[rng:NextInteger(1, #SP.ARMY)], V3(x, 0, WZ - rng:NextNumber(40, 140)), rng:NextNumber(-40, 40), rng:NextNumber(70, 110), {rate = 30, sink = 0.15})
  end
  local H = V3(64020, 0, tip.Z + 150)
  local m, hero, top = serp(A, "hero", H, -8, 110, {rider = "hero", pose = "arms", face = V3(64000, 60, tip.Z - 200), sink = 0.05, rate = 40})
  CA.heroFace(hero, "determined")
  local spots = {}
  for i = 1, 10 do spots[#spots + 1] = {V3(64000 + ((i % 2 == 0) and -4.5 or 4.5), 5, tip.Z - 20 + i * 1.6), V3(64020, 80, tip.Z + 300)} end
  CA.crowd(A, spots, {poses = {"gasp", "point"}, face = "shock", seed = 7})
  local cam = CFrame.lookAt(V3(64000, 24, tip.Z - 62), V3(64012, 128, WZ))
  return {light = "ff_clear", cam = cam, V = 78}
end

-- 643 armada aerial
ST.S.aerial = function(A)
  ST.armada(A, {n = 280, z0 = -1820, z1 = -700, x0 = 63300, x1 = 64700, yaw = 0, riderNear = V3(64200, 0, -1250), riderR = 260, seed = 9, h0 = 60, h1 = 120})
  local cam = CFrame.lookAt(V3(64340, 300, -1150), V3(64010, 0, -1820))
  return {light = "ff_clear", cam = cam, V = 66}
end

-- 650 FISH FOOD huge on the hero's serpent
ST.S.paint = function(A)
  local H = V3(64000, 0, -1300)
  local m = SP.place(A, "hero", H, 0, 150, {sink = 0.08})
  SP.splash(A, V3(H.X, 0, H.Z), 30, {rate = 30})
  local guess = V3(63930, 60, -1360)
  local p, hit, nf = SP.paint(A, m, guess, {frac = 0.42, w = 16, h = 7, ppu = 18, col = C(255, 220, 40), col2 = C(240, 70, 60), off = 0.6})
  -- a second painted serpent behind (coral, white paint)
  local c2 = SP.place(A, "coral", hit.Position + nf * 120 + V3(-70, 0, 0) - V3(0, hit.Position.Y, 0) + (V3(-nf.Z, 0, nf.X)) * 60, -30, 95, {sink = 0.08})
  local camPos = hit.Position + nf * 33 + V3(0, 4, 0)
  SP.paint(A, c2, camPos, {frac = 0.5, w = 11, h = 4.5, ppu = 22, col = C(255, 255, 255), col2 = C(40, 160, 220)})
  local cam = CFrame.lookAt(camPos, hit.Position + V3(0, 9, 0))
  return {light = "ff_clear", cam = cam, V = 60}
end

-- 655 the colossal: bigger than the island, a tiny old rider on top
ST.S.colossal = function(A)
  local Cpos = V3(64230, 0, 2380)
  local m = SP.place(A, "colossal", Cpos, 0, 1650, {sink = 0.24})
  local cf, sz = m:GetBoundingBox()
  waterBall(V3(Cpos.X, -470, Cpos.Z - 160), 700)
  for i = 1, 12 do local a = rad(i * 30); SP.splash(A, V3(Cpos.X + cos(a) * 420, 90, Cpos.Z - 120 + sin(a) * 320), 140, {rate = 25, foamT = 1, innerT = 1}) end
  local top = SP.top(m, {n = 40})
  local old = CA.oldRider(A, top, top + V3(0, 0, -100))
  old:ScaleTo(old:GetScale() * 5); old:SetAttribute("Hip", old:GetAttribute("Hip") * 5); CA.place(old, top, top + V3(0, 0, -100))
  local lan = K.part(A, "Lantern", V3(10, 10, 10), CF(top + V3(12, 36, 0)), C(255, 230, 150), M.Neon, Enum.PartType.Ball)
  K.plight(lan, C(255, 220, 140), 8, 160)
  -- ONE great eye: hide the mesh's side eyes under dark scale caps, put a single huge glowing cyclops eye in the middle of the face
  local camPos = V3(63960, 46, 300)
  local EF = _G.FFEYEFRAC or 0.86
  for _, sd in ipairs({-1, 1}) do
    local side = Cpos + V3(sd * 3000, 0, 0)
    for _, fr in ipairs({EF - 0.03, EF, EF + 0.03}) do
      local h = SP.surface(m, side, fr)
      if h then local cap = K.part(A, "EyeCap", V3(1, 1, 1) * sz.Y * 0.06, CF(h.Position + h.Normal * 2), C(20, 30, 54), M.Slate, Enum.PartType.Ball); cap.CastShadow = false end
    end
  end
  local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = {m}
  local cf2, sz2 = m:GetBoundingBox()
  local aim = V3(cf2.Position.X, cf2.Position.Y - sz2.Y / 2 + sz2.Y * (_G.FFEYEY or 0.8), cf2.Position.Z)
  local hit = workspace:Raycast(camPos, (aim - camPos) * 1.5, params)
  if hit then
    local d = sz.Y * 0.13
    ST.eyeNeon(A, hit.Position + (camPos - hit.Position).Unit * 3, d, camPos, 0.8)
    for _, p in ipairs(A:FindFirstChild("GiantEyeN"):GetChildren()) do
      if p.Name ~= "Pupil" and not p.Name:find("PupilEnd") and p.Name ~= "Glint" then p.Color = p.Color:Lerp(C(90, 255, 235), 0.85) end
    end
    local gl = K.part(A, "EyeLight", V3(1, 1, 1), CF(hit.Position + (camPos - hit.Position).Unit * 30), C(255, 255, 255), M.SmoothPlastic); gl.Transparency = 1
    K.plight(gl, C(120, 255, 240), 5, 500)
  end
  local cam = CFrame.lookAt(camPos, V3(64190, 480, Cpos.Z))
  return {light = "ff_storm", over = {atmD = 0.07, haze = 0.7, off = 0.05}, cam = cam, V = 74, info = "top " .. tostring(top) .. " h " .. sz.Y}
end

-- extras: the kid on the raft at the pier tip (604) and the carved words (607)
ST.S.kid = function(A)
  pierCrowd(A, 30, {"laugh", "point", "laugh2"}, nil, 6)
  local raft, kid = kidRaft(A, V3(64000, 0.4, O.pierEnd.Z + 12), 0)
  CA.heroFace(kid, "overlooked")
  local cam = CFrame.lookAt(V3(64003, 9.5, O.pierEnd.Z + 3), kid:GetPivot().Position + V3(0, 0.4, 0))
  return {light = "ff_gold", cam = cam, V = 46}
end
ST.S.carved = function(A)
  local r = W.raft(A, CF(V3(64000, 0.4, O.pierEnd.Z + 12)), {name = "HeroRaft", s = 1})
  local kid = CA.heroKid(A, V3(64000, 1.6, O.pierEnd.Z + 16.5), V3(64000, 1.6, O.pierEnd.Z + 30))
  local cam = CFrame.lookAt(V3(64000, 13, O.pierEnd.Z + 12), V3(64000, 0, O.pierEnd.Z + 12), V3(0, 0, 1))
  return {light = "ff_gold", cam = cam, V = 50}
end

-- ================= GATE 1 v2 stills (12-11 evening) =================
local function quayCrowd(A, n, poses, face, seed, x0, x1, z0, z1)
  local rng = Random.new(seed or 1)
  local spots = {}
  for i = 1, n do
    local x = rng:NextNumber(x0, x1); local z = rng:NextNumber(z0, z1)
    if math.abs(x - 64000) > 7 or z < O.quay.Z - 2 then spots[#spots + 1] = {V3(x, 6, z), face or V3(64000, 6, -1860)} end
  end
  return CA.crowd(A, spots, {poses = poses, seed = seed})
end
local function extraBunting(A)
  local qz = O.quay.Z
  for x = 63700, 64300, 26 do W.bunting(A, V3(x, 24, qz - 44), V3(x + 13, 17, qz + 6), {seed = x + 11, fh = 2.4}) end
  for z = qz + 25, O.pierEnd.Z - 20, 14 do W.bunting(A, V3(63993.8, 19, z), V3(64006.2, 19, z + 14), {seed = z + 7, sag = 2, fh = 2.2}) end
end

ST.quayCrowd = quayCrowd
ST.extraBunting = extraBunting
ST.S.harbor2 = function(A)
  local qz = O.quay.Z
  pierCrowd(A, 130, {"laugh", "point", "laugh2", "cheer"}, nil, 5)
  quayCrowd(A, 150, {"laugh", "point", "laugh2", "cheer"}, nil, 15, 63972, 64048, qz - 36, qz + 12)
  extraBunting(A)
  local raft, kid = kidRaft(A, V3(64000, 0.4, O.pierEnd.Z + 12), 0, 90, -2.6)
  local son = CA.captainSon(A, V3(64000, 5, O.pierEnd.Z - 4), V3(64000, 5, O.pierEnd.Z + 20)); CA.face(son, "smug")
  local cam = CFrame.lookAt(V3(64013, 19, -1792), V3(63988, 12, -1990))
  return {light = "ff_gold", cam = cam, V = 64}
end

ST.S.king2 = function(A)
  local p = V3(63800, 36, -2093)
  local camPos = p + V3(9, 3.2, 16)
  local king = CA.king(A, p, V3(63990, 36, -1900)); CA.pose(king, CA.POSES.kinglaugh); CA.face(king, "laugh")
  local h = CA.cast("Herald", "Herald", p + V3(7, 0, -2.5), V3(63990, 36, -1900), A); CA.pose(h, CA.POSES.point); CA.face(h, "laugh")
  -- the laughing crowd below: a foreground row (heads and raised arms crossing the bottom of frame, out of focus)
  local dir = (p - camPos); dir = V3(dir.X, 0, dir.Z).Unit
  local side = V3(-dir.Z, 0, dir.X)
  local fg = {}
  for i = 1, 7 do
    local q = camPos + dir * (5.3 + (i % 2) * 1.2) + side * ((i - 4) * 1.8)
    fg[#fg + 1] = {V3(q.X, camPos.Y - 7.2 - (i % 3) * 0.35, q.Z), V3(p.X, 40, p.Z)}
  end
  for i = 1, 8 do
    local q = camPos + dir * 9.6 + side * ((i - 4.5) * 2.2)
    fg[#fg + 1] = {V3(q.X, camPos.Y - 7.3 - (i % 2) * 0.4, q.Z), V3(p.X, 40, p.Z)}
  end
  CA.crowd(A, fg, {poses = {"point", "cheer", "laugh2", "point", "cheer", "laugh", "cheer", "laugh2", "point", "cheer", "laugh", "laugh2", "cheer", "point", "laugh"}, seed = 12})
  local tgt = p + V3(0, 5.0, 0)
  local cam = CFrame.lookAt(camPos, tgt + V3(0, -0.8, 0))
  return {light = "ff_gold", over = {focus = (tgt - camPos).Magnitude, focusR = 3, near = 0.9, far = 0.4}, cam = cam, V = 44}
end

ST.S.nighttop2 = function(A)
  local P = O.night
  local SC = 3.4 -- 'a shadow bigger than the harbor': the raft is a warm speck, the shape is ~1,100 studs long
  local raft, kid = kidRaft(A, V3(P.X, 1.0, P.Z), 20)
  CA.pose(kid, CA.POSES.sitlook)
  local lan = K.part(A, "RaftLantern", V3(0.8, 1.2, 0.8), CF(P.X + 1.8, 2.8, P.Z + 1.4), C(255, 196, 100), M.Neon)
  K.plight(lan, C(255, 180, 90), 4, 28)
  for k, rr in ipairs({8, 16, 28}) do
    local glow = K.part(A, "LanternPool", V3(0.2, rr * 2, rr * 2), CF(P.X + 1, 0.75 + k * 0.02, P.Z + 1) * ANG(0, 0, rad(90)), C(255, 150, 60), M.Neon, Enum.PartType.Cylinder)
    glow.Transparency = 0.9; glow.CastShadow = false
  end
  -- moonlight glitter path: a band of tiny bright flecks running diagonally through the raft
  local rng = Random.new(31)
  local dir = V3(0.55, 0, -0.84).Unit; local side = V3(-dir.Z, 0, dir.X)
  for i = 1, 1500 do
    local along = rng:NextNumber(-260, 260) * SC; local w = rng:NextNumber(-1, 1)
    w = w * math.abs(w) * 34 * SC
    local pos = V3(P.X, 0.3, P.Z) + dir * along + side * w
    local s = rng:NextNumber(0.4, 2.2) * SC * 0.8 * (1 - math.abs(w) / (50 * SC))
    local f = K.part(A, "Glitter", V3(s, 0.1, s * rng:NextNumber(0.25, 0.6)), CF(pos) * ANG(0, rng:NextNumber(-0.3, 0.3), 0), C(215, 232, 255), M.Neon)
    f.Transparency = rng:NextNumber(0.05, 0.6); f.CastShadow = false
    if i % 150 == 0 then task.wait() end
  end
  -- THE SHADOW: a huge serpent silhouette just under the surface, running the long way through the frame,
  -- the raft riding right over its neck. One-layer strips (no stacking), three widths for a soft edge.
  local N = 70
  local pts, rs = {}, {}
  for k = 0, N do
    local u = k / N
    local z = P.Z + SC * (270 - u * 320)
    local x = P.X + SC * (20 + 45 * math.sin(u * math.pi * 1.5 + 0.3) * (1 - u * 0.6))
    pts[#pts + 1] = V3(x, 0, z)
    local r = 5 + 21 * math.sin(math.min(1, u * 1.35) * math.pi * 0.5)
    if u > 0.78 then r = r - 5 * math.sin(math.min(1, (u - 0.78) / 0.12) * math.pi * 0.5) end
    rs[#rs + 1] = r * SC
  end
  -- smooth ribbons: a chain of camera-facing Beams (Bezier between attachments whose X axis follows the spine)
  local hold = K.part(A, "ShadowRig", V3(1, 1, 1), CF(P.X, -30, P.Z), C(0, 0, 0), M.SmoothPlastic); hold.Transparency = 1; hold.CastShadow = false
  local tgEnd = (pts[#pts] - pts[#pts - 3]).Unit
  local hc = pts[#pts] + tgEnd * 16 * SC
  local ctrl = {}
  for k = 1, #pts, 2 do ctrl[#ctrl + 1] = {pts[k], rs[k] * 2} end
  if (ctrl[#ctrl][1] - pts[#pts]).Magnitude > 1 then ctrl[#ctrl + 1] = {pts[#pts], rs[#rs] * 2} end
  ctrl[#ctrl + 1] = {pts[#pts] + tgEnd * 14 * SC, 50 * SC}
  ctrl[#ctrl + 1] = {pts[#pts] + tgEnd * 40 * SC, 12 * SC}
  local att = {}
  for c = 1, #ctrl do
    local a = ctrl[math.max(1, c - 1)][1]; local b = ctrl[math.min(#ctrl, c + 1)][1]
    local t = (b - a).Unit
    local at = Instance.new("Attachment"); at.Parent = hold
    at.WorldCFrame = CFrame.fromMatrix(ctrl[c][1] + V3(0, 0.5, 0), t, V3(-t.Z, 0, t.X).Unit) -- beam width runs along the attachment's Y: keep it flat on the water
    att[c] = at
  end
  local layers = {{"ShadowHalo2", function(w) return w + 26 * SC end, C(30, 110, 130), 0.86, 0, 0}, {"ShadowHalo", function(w) return w + 12 * SC end, C(40, 150, 165), 0.8, 0, 0.02},
    {"ShadowMid", function(w) return w end, C(4, 14, 30), 0.45, 0, 0.04}, {"ShadowCore", function(w) return w * 0.6 end, C(1, 5, 14), 0.4, 0, 0.06}}
  for _, L in ipairs(layers) do
    for c = 1, #ctrl - 1 do
      local bm = Instance.new("Beam"); bm.Name = L[1]
      bm.Attachment0 = att[c]; bm.Attachment1 = att[c + 1]
      local d = (ctrl[c + 1][1] - ctrl[c][1]).Magnitude
      bm.CurveSize0 = 0; bm.CurveSize1 = 0
      bm.Width0 = L[2](ctrl[c][2]); bm.Width1 = L[2](ctrl[c + 1][2])
      bm.FaceCamera = false; bm.Segments = 1
      bm.Color = ColorSequence.new(L[3]); bm.Transparency = NumberSequence.new(L[4])
      bm.LightEmission = L[5]; bm.LightInfluence = 0; bm.ZOffset = L[6]
      bm.Parent = hold
    end
  end
  -- bioluminescent specks tracing the outline (and the head)
  for k = 2, #pts - 1 do
    local t = (pts[k + 1] - pts[k - 1]).Unit; local nrm = V3(-t.Z, 0, t.X)
    for _, sd in ipairs({-1, 1, -1, 1}) do
      if rng:NextNumber() < 0.85 then
        local q = pts[k] + nrm * sd * (rs[k] + rng:NextNumber(-1.5, 5) * SC) + t * rng:NextNumber(-2, 2) * SC
        local sp = K.part(A, "Biolum", V3(1, 1, 1) * rng:NextNumber(0.6, 1.5) * SC * 0.8, CF(q.X, 0.7, q.Z), C(110, 255, 235), M.Neon, Enum.PartType.Ball)
        sp.CastShadow = false; sp.Transparency = rng:NextNumber(0, 0.45)
      end
    end
  end
  local hn = V3(-tgEnd.Z, 0, tgEnd.X)
  for i = 1, 90 do
    local f = rng:NextNumber(0, 40)
    local r0 = rs[#rs] / SC
    local hw = (f < 14) and (r0 + (25 - r0) * f / 14) or (25 - 19 * (f - 14) / 26)
    local q = pts[#pts] + tgEnd * f * SC + hn * ((i % 2 == 0) and 1 or -1) * (hw + rng:NextNumber(0, 4)) * SC
    local sp = K.part(A, "Biolum", V3(1, 1, 1) * rng:NextNumber(0.6, 1.4) * SC * 0.8, CF(q.X, 0.7, q.Z), C(110, 255, 235), M.Neon, Enum.PartType.Ball)
    sp.CastShadow = false; sp.Transparency = rng:NextNumber(0, 0.45)
  end
  local cam = CFrame.lookAt(V3(P.X + 10, 330 * SC, P.Z + 10), V3(P.X + 10, 0, P.Z + 10), V3(0, 0, -1)) * ANG(0, 0, rad(6))
  return {light = "ff_night", over = {ex = 0.55, sat = -0.1, amb = C(50, 64, 100), out = C(70, 90, 140), cloud = {0, 0.3, C(90, 110, 160)}, water = {C(16, 44, 78), 0.3, 0.55, 0.04, 4}, bloom = 0.7, bthr = 0.9}, cam = cam, V = 62}
end

ST.S.fence2 = function(A)
  -- low and close along the fence line: the carved rafts recede diagonally, islanders at medium size in front
  local L = O.lagoon
  local rng = Random.new(13)
  local kids = {}
  for i = 1, 16 do
    local aa = rad(88.2 + i * 1.45 + rng:NextNumber(-0.25, 0.25)); local rr = 257 + rng:NextNumber(-1.5, 1.5)
    local x, z = L.X + cos(aa) * rr, L.Z + sin(aa) * rr
    local face = (i % 3 == 0) and V3(L.X + cos(aa) * 300, 0, L.Z + sin(aa) * 300) or V3(L.X + cos(aa - 0.06) * 240, 0, L.Z + sin(aa - 0.06) * 240)
    kids[#kids + 1] = {W.ground(x, z), face, (i % 4 == 0) and rng:NextNumber(1.1, 1.25) or rng:NextNumber(0.72, 1.0)}
  end
  CA.islanders(A, kids, {seed = 19, poses = {"point", "arms", "hero", "cheer", "point", "laugh2"}})
  local a0, a1 = rad(85), rad(99)
  local p = W.ground(L.X + cos(a0) * 243, L.Z + sin(a0) * 243)
  local q = W.ground(L.X + cos(a1) * 268, L.Z + sin(a1) * 268)
  local cam = CFrame.lookAt(p + V3(0, 13, 0), q + V3(0, 2.5, 0))
  return {light = "ff_dawn", over = {focus = 30, focusR = 40, near = 0, far = 0.2}, cam = cam, V = 54}
end

-- 608 the boot shoves the raft off the pier tip; the town laughs behind
ST.S.kick = function(A)
  -- 608: the boot shoves the raft off the pier tip; the raft tips into the air with the kid clinging; the pier crowd laughs
  local z1 = O.pierEnd.Z
  local son = CA.captainSon(A, V3(64000, 5, z1 - 1.2), V3(64000, 5, z1 + 20))
  CA.pose(son, {waist = {-0.2, 0, 0}, rh = {1.2, 0, 0}, rk = {-0.15, 0, 0}, lh = {-0.3, 0, 0}, lk = {-0.25, 0, 0}, rs = {-0.7, 0, 0.45}, ls = {1.0, 0, -0.4}, le = {0.7, 0, 0}, neck = {-0.1, 0, 0}})
  CA.face(son, "smug")
  local foot = son:FindFirstChild("RightFoot") and son.RightFoot.Position or V3(64000.5, 6.2, z1 + 1)
  local tilt = rad(16)
  local rc = CF(V3(foot.X + 0.2, foot.Y - 1.75, foot.Z + 4.15)) * ANG(tilt, rad(4), rad(-3))
  local raft = W.raft(A, rc, {name = "HeroRaft", s = 1})
  local kid = CA.heroKid(A, (rc * CF(0, 1.15, 0.6)).Position, (rc * CF(0, 1.15, -10)).Position)
  CA.pose(kid, {neck = {0.5, 0, 0}, waist = {0.15, 0, 0}, rs = {1.3, 0, 0.7}, re = {0.9, 0, 0}, ls = {1.3, 0, -0.7}, le = {0.9, 0, 0}, rh = {1.5, 0, 0.15}, lh = {1.5, 0, -0.15}, rk = {-2.0, 0, 0}, lk = {-2.0, 0, 0}})
  CA.face(kid, "shock")
  kid:PivotTo(kid:GetPivot() * ANG(-tilt * 0.6, 0, 0) + V3(0, -1.4, 0))
  local spots = {}
  for i = 1, 44 do
    local side = (i % 2 == 0) and -1 or 1
    local row = (i % 4 < 2) and 0 or 1
    spots[#spots + 1] = {V3(64000 + side * (3.4 + row * 1.5), 5, z1 - 4.5 - math.floor((i - 1) / 2) * 1.5), V3(64000 + side * 0.5, 5, z1 + 4)}
  end
  CA.crowd(A, spots, {poses = {"laugh", "point", "laugh2", "laugh", "point"}, seed = 8})
  local cam = CFrame.lookAt(V3(64008.5, 8.6, z1 + 12.5), V3(63999.8, 6.8, z1 + 0.5))
  return {light = "ff_gold", over = {focus = 14, focusR = 6, far = 0.25}, cam = cam, V = 62}
end

-- 606 the carving: a nail scrapes FISH F... into the raft deck, curls of wood
ST.S.carve = function(A)
  local z1 = O.pierEnd.Z
  local son = CA.captainSon(A, V3(64002.4, 5, z1 - 6), V3(64002.4, 5, z1 + 10)); CA.pose(son, CA.POSES.carve2); CA.face(son, "smug")
  local hand = son:FindFirstChild("RightHand").Position
  local rcY = 5 + 0.62
  local raft = W.raft(A, CF(V3(hand.X - 2.6, rcY, hand.Z + 0.4)) * ANG(0, rad(90), 0), {name = "HeroRaft", s = 1, carve = {text = "FISH F", font = Enum.Font.PermanentMarker, rot = 180}})
  local deckTop = rcY + 0.71
  for _, d in ipairs(raft:GetDescendants()) do if d:IsA("TextLabel") then d.TextScaled = false; d.TextWrapped = false; d.TextSize = 40; d.Text = "FISH F" end end -- one line: the last F ends at the nail
  -- an iron nail held point-down, its tip biting the plank at the end of the last letter
  local tip = V3(hand.X - 0.2, deckTop, hand.Z + 0.1)
  local top = hand + V3(0, 0.3, 0)
  local mid = (tip + top) / 2
  local rng = Random.new(2)
  for i = 1, 30 do
    local cp = tip + V3(rng:NextNumber(-1.2, 0.5), 0.03 + rng:NextNumber(0, 0.06), rng:NextNumber(-0.6, 0.6))
    local sh = K.part(A, "Shaving", V3(rng:NextNumber(0.18, 0.36), 0.035, 0.09), CF(cp) * ANG(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 6), rng:NextNumber(-0.5, 0.5)), C(232, 204, 160), M.Wood)
    sh.CastShadow = false
  end
  -- looking down over the planks from the open side: the words read left to right and END at the nail
  local tgt = V3(hand.X - 2.0, deckTop, hand.Z + 0.5)
  local cam = CFrame.lookAt(tgt + V3(0, 8.0, 4.6), tgt, V3(0, 0, -1))
  return {light = "ff_gold", over = {focus = 9.2, focusR = 6, far = 0.25, near = 0}, cam = cam, V = 50}
end

-- 638 the grown captain, pale, pointing up: "You were the weakest!"
ST.S.captain = function(A)
  local z1 = O.pierEnd.Z
  local cap = CA.captain(A, V3(64000, 5, z1 - 4), V3(64020, 5, z1 + 30)); CA.pose(cap, CA.POSES.pointup); CA.face(cap, "shock"); CA.pale(cap, 0.45)
  local head = cap:FindFirstChild("Head").Position
  local spray = K.part(A, "Spray", V3(30, 1, 30), CF(head + V3(10, 22, 18)), C(255, 255, 255), M.SmoothPlastic); spray.Transparency = 1
  K.emitter(spray, "Drops", {rate = 120, col = C(230, 245, 255), s0 = 0.35, s1 = 0.2, a0 = 0.1, a1 = 0.4, l0 = 2, l1 = 3, v0 = 1, v1 = 3, spread = 20, acc = V3(0, -30, 0), dir = Enum.NormalId.Bottom, shape = Enum.ParticleEmitterShape.Box, le = 0.4})
  local f = (head - V3(64020, head.Y, z1 + 30)).Unit
  local cam = CFrame.lookAt(head + V3(4.5, -1.6, 7.5), head + V3(0, 0.3, 0))
  return {light = "ff_gold", over = {focus = 9, focusR = 3, far = 0.5}, cam = cam, V = 40}
end

-- 640 the grown hero, calm close-up on his serpent's head (HeroFaceKit -> captured in Play)
ST.S.heroclose = function(A)
  local tip = O.pierEnd
  local m, hero, top = serp(A, "hero", V3(64030, 0, tip.Z + 40), 10, 1, {rise = 0.55, arc = 0.2, rider = "hero", pose = "calm", face = V3(64000, 40, tip.Z - 200), splash = 1})
  hero:SetAttribute("FFFace", "winning")
  CA.freeze(hero)
  local hp = hero:FindFirstChild("Head").Position
  local fwd = V3(64000, hp.Y, tip.Z - 200) - hp; fwd = fwd.Unit
  -- face and hair render fine in Edit here (no HeroFaceKit call), so this is an Edit capture; level camera puts the calm sea horizon behind his shoulders
  local cam = CFrame.lookAt(hp + fwd * 8.2 + V3(1.4, 0.2, 0), hp + V3(0, -0.9, 0))
  return {light = "ff_gold", over = {focus = 8.3, focusR = 2.5, far = 0.35}, cam = cam, V = 40}
end

-- 628 training: the kid tumbles off a (stand-in) serpent's head into the lagoon, big comic splash
ST.S.splashfall = function(A)
  -- 628 "and how to fall off": side-on, locked wide. The teacher laughs on the (stand-in) teal head; the kid tumbles off into a big comic splash.
  local L = O.lagoon
  local P = V3(L.X - 30, 0, L.Z + 60)
  local m, teacher, top = serp(A, "teal", P, 0, 0.75, {rise = 0.5, arc = 0.3, splash = 0.6, rider = "Mira", pose = "laugh2"})
  if teacher then CA.face(teacher, "laugh") end
  local kidPos = top + V3(5.5, -(top.Y - 3) * 0.48, -1.5)
  local kid = CA.heroKid(A, kidPos, kidPos + V3(-10, 0, 3)); CA.pose(kid, CA.POSES.tumble); CA.face(kid, "shock")
  kid:PivotTo(kid:GetPivot() * ANG(rad(25), 0, rad(-35)))
  local c = V3(top.X + 7.5, 0, top.Z - 2.5)
  local rng = Random.new(6)
  local f = Instance.new("Folder"); f.Name = "SplashCrown"; f.Parent = A
  for i = 1, 22 do
    local a = rad(i * (360 / 22) + rng:NextNumber(-6, 6)); local h = rng:NextNumber(2.5, 6)
    local base = c + V3(math.cos(a) * 2.6, 0, math.sin(a) * 2.6)
    local sp = K.part(f, "Spike", V3(0.7, h, 0.7), CFrame.lookAt(base, base + V3(math.cos(a), 0, math.sin(a))) * ANG(rad(-70), 0, 0) * CF(0, h / 2, 0), C(240, 250, 255), M.SmoothPlastic)
    sp.Transparency = 0.15; sp.CastShadow = false
    local tipp = (sp.CFrame * CF(0, h / 2, 0)).Position
    K.ball(f, "Drop", rng:NextNumber(0.4, 0.9), tipp + V3(0, rng:NextNumber(0.3, 1.5), 0), C(245, 252, 255), M.SmoothPlastic).Transparency = 0.1
  end
  for i = 1, 50 do K.ball(f, "Drop", rng:NextNumber(0.2, 0.6), c + V3(rng:NextNumber(-6, 6), rng:NextNumber(1.5, 10), rng:NextNumber(-6, 6)), C(245, 252, 255), M.SmoothPlastic).Transparency = 0.15 end
  local foam = K.part(f, "Foam", V3(0.4, 10, 10), CF(c + V3(0, 0.25, 0)) * ANG(0, 0, rad(90)), C(250, 252, 255), M.SmoothPlastic, Enum.PartType.Cylinder); foam.Transparency = 0.2
  local foam2 = K.part(f, "Foam2", V3(0.35, 17, 17), CF(c + V3(0, 0.2, 0)) * ANG(0, 0, rad(90)), C(250, 252, 255), M.SmoothPlastic, Enum.PartType.Cylinder); foam2.Transparency = 0.6
  local mid = V3(top.X + 3.5, top.Y * 0.5, top.Z - 1.5)
  local cam = CFrame.lookAt(mid + V3(46, 1.5, 7), mid)
  return {light = "ff_dawn", cam = cam, V = 58}
end

function ST.run(name)
  if _G.FFHOLD then _G.FFHOLD:Disconnect(); _G.FFHOLD = nil end
  ST.clearExtras()
  local A = ST.act()
  local r = ST.S[name](A)
  K.light(r.light, r.over)
  K.setCam(r.cam, r.V)
  _G.FFLAST = r
  return name .. " ok " .. (r.info or "")
end
function ST.aim() local r = _G.FFLAST; if r then K.light(r.light, r.over); K.setCam(r.cam, r.V) end; return "aim" end
-- hold the FF camera + light for a few seconds, then put back whatever was there before (another builder shares this Studio)
function ST.hold(sec, prev)
  local r = _G.FFLAST; if not r then return "nothing" end
  if _G.FFHOLD then _G.FFHOLD:Disconnect() end
  local t0 = os.clock()
  K.light(r.light, r.over); K.setCam(r.cam, r.V)
  _G.FFHOLD = game:GetService("RunService").Heartbeat:Connect(function()
    if os.clock() - t0 > (sec or 4) then
      _G.FFHOLD:Disconnect(); _G.FFHOLD = nil
      if prev then K.unsnap(prev) end
      return
    end
    K.light(r.light, r.over)
    K.setCam(r.cam, r.V)
  end)
  return "hold"
end
return ST
