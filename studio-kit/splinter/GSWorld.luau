-- ReplicatedStorage.GSWorld (Claude, 12-11): builds the persistent world of "I PULLED OUT A GIANT'S SPLINTER" in workspace.GS (Edit).
-- Town square centre O = (40000, 0, 0), ground y = 0. North (-Z): the castle keep (cloned from the bank's CastleGate, dropped onto a
-- terrace with grand stairs and a vault door). East: the church (bank bell tower + a built nave). South: the road, the gate in the
-- town wall, and outside the wall the long green hill (the sleeping giant, GSGiant). The quarry is a separate pit at (43000, 0, 0).
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("GSCommon"):Clone())
local W = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local T = workspace.Terrain
local part, ball, cyl, wedge, tex, ell = K.part, K.ball, K.cyl, K.wedge, K.tex, K.ell
local CYLT = Enum.PartType.Cylinder
local O = K.O.sq
local BANK = workspace:FindFirstChild("Bank")

-- ===== park Fish Food (never deleted): workspace.FF -> ServerStorage.FF_World, chunked =====
function W.parkFF()
  local f = workspace:FindFirstChild("FF"); if not f then return "no FF" end
  local dst = game.ServerStorage:FindFirstChild("FF_World") or Instance.new("Folder"); dst.Name = "FF_World"; dst.Parent = game.ServerStorage
  local n = 0
  for _, c in ipairs(f:GetChildren()) do c.Parent = dst; n += 1; task.wait() end
  f:Destroy()
  return "parked " .. n
end
function W.unparkFF()
  local s = game.ServerStorage:FindFirstChild("FF_World"); if not s then return "none" end
  local f = workspace:FindFirstChild("FF") or Instance.new("Folder"); f.Name = "FF"; f.Parent = workspace
  for _, c in ipairs(s:GetChildren()) do c.Parent = f; task.wait() end
  s:Destroy(); return "restored"
end

-- ===== terrain =====
local function fill(x0, x1, z0, z1, y0, y1, mat, step)
  step = step or 512; local n = 0
  for x = x0, x1 - 1, step do for z = z0, z1 - 1, step do
    local sx, sz = math.min(step, x1 - x), math.min(step, z1 - z)
    T:FillBlock(CF(x + sx / 2, (y0 + y1) / 2, z + sz / 2), V3(sx, y1 - y0, sz), mat)
    n += 1; if n % 8 == 0 then task.wait() end
  end end
end
W.fill = fill
function W.purgeTerrain()
  for x = O.X - 2600, O.X + 4600, 1024 do
    for z = -2600, 2599, 1024 do
      local r = Region3.new(V3(x, -120, z), V3(x + 1024, 500, z + 1024)):ExpandToGrid(4)
      for _, m in ipairs({M.Grass, M.LeafyGrass, M.Ground, M.Mud, M.Rock, M.Slate, M.Sandstone, M.Limestone, M.Water, M.Basalt, M.Cobblestone, M.Pavement}) do T:ReplaceMaterial(r, 4, m, M.Air) end
      task.wait()
    end
  end
end
function W.terrain()
  local x0, z0 = O.X, O.Z
  fill(x0 - 2400, x0 + 2400, z0 - 2400, z0 + 2400, -16, -4, M.Ground)
  fill(x0 - 2400, x0 + 2400, z0 - 2400, z0 + 2400, -4, 0, M.Grass)
  -- patchwork fields east and west (strips of crop, meadow, plough)
  local rng = Random.new(5)
  for i = 0, 15 do
    local cx = x0 + ((i % 2 == 0) and 1 or -1) * rng:NextNumber(420, 1100)
    local cz = z0 + rng:NextNumber(-900, 700)
    local mat = ({M.LeafyGrass, M.Ground, M.LeafyGrass, M.Grass, M.Mud})[rng:NextInteger(1, 5)]
    T:FillBlock(CF(cx, -2, cz) * ANG(0, rad(rng:NextNumber(-20, 20)), 0), V3(rng:NextNumber(120, 260), 4, rng:NextNumber(60, 140)), mat)
    if i % 4 == 0 then task.wait() end
  end
  -- a low wooded ridge behind the castle, rolling hills on the horizon
  for i = 0, 8 do T:FillBall(V3(x0 - 700 + i * 175, -230, z0 - 620 - (i % 3) * 40), 300, (i % 2 == 0) and M.LeafyGrass or M.Grass); task.wait() end
  local far = {{-1600, -1400, 520}, {-700, -1800, 600}, {400, -1700, 560}, {1400, -1300, 540}, {1900, -300, 480}, {1800, 900, 520}, {900, 1700, 560},
    {-300, 1900, 620}, {-1400, 1500, 560}, {-1950, 400, 520}, {-1900, -600, 500}}
  for _, h in ipairs(far) do T:FillBall(V3(x0 + h[1], -h[3] * 0.62, z0 + h[2]), h[3], M.Grass); T:FillBall(V3(x0 + h[1] * 1.04, -h[3] * 0.7, z0 + h[2] * 1.04), h[3] * 0.9, M.LeafyGrass); task.wait() end
  -- a brook west of the town
  for i = 0, 30 do local a = i / 30; T:FillBlock(CF(x0 - 430 + sin(a * 6) * 40, -2.5, z0 - 900 + a * 1800), V3(26, 5, 64), M.Water) end
  return "terrain"
end

-- ===== the quarry: a stepped sandstone pit at K.O.quarry =====
function W.quarryTerrain()
  local Q = K.O.quarry
  fill(Q.X - 520, Q.X + 520, Q.Z - 520, Q.Z + 520, -16, 0, M.Ground)
  T:FillBlock(CF(Q.X, 45, Q.Z - 40), V3(420, 90, 340), M.Sandstone)
  T:FillBlock(CF(Q.X, 89, Q.Z - 40), V3(440, 4, 360), M.Grass)
  -- benches: each step 22 high, set back 14
  for k = 0, 3 do
    local w, d = 230 + k * 30, 170 + k * 28
    T:FillBlock(CF(Q.X, 11 + k * 22 + 60, Q.Z + 30 + k * 6), V3(w, 120, d), M.Air)
    task.wait()
  end
  -- the open side (south) where carts leave: a ramp
  T:FillBlock(CF(Q.X + 60, 40, Q.Z + 150), V3(120, 80, 120), M.Air)
  for i = 0, 12 do T:FillBlock(CF(Q.X + 60, i * 1.8 - 0.9, Q.Z + 118 - i * 6), V3(40, 2, 8), M.Ground) end
  -- rock bands and rubble
  local rng = Random.new(9)
  for i = 1, 40 do T:FillBall(V3(Q.X + rng:NextNumber(-110, 110), rng:NextNumber(-3, 2), Q.Z + rng:NextNumber(-50, 110)), rng:NextNumber(2, 5), (i % 3 == 0) and M.Slate or M.Sandstone) end
  for k = 0, 3 do
    for i = 1, 10 do T:FillBall(V3(Q.X + rng:NextNumber(-140, 140), 22 * k + 21, Q.Z - 60 - k * 14 + rng:NextNumber(-6, 6)), rng:NextNumber(3, 6), M.Slate) end
    task.wait()
  end
  T:FillBlock(CF(Q.X, -1, Q.Z + 30), V3(230, 2, 170), M.Sandstone)
  return "quarry terrain"
end

-- ===== props =====
local BUNT = {C(232, 64, 58), C(255, 206, 60), C(52, 140, 220), C(255, 255, 250), C(60, 180, 110), C(240, 120, 40), C(180, 70, 170)}
W.BUNT = BUNT
function W.bunting(par, a, b, o)
  o = o or {}
  local sag = o.sag or ((a - b).Magnitude * 0.08)
  local n = math.max(4, math.floor((a - b).Magnitude / (o.gap or 2.6)))
  local fh = o.fh or 1.9
  local function pt(u) return a:Lerp(b, u) - V3(0, sag * 4 * u * (1 - u), 0) end
  for i = 1, n do
    local u0, u1 = (i - 1) / n, i / n
    local p0, p1 = pt(u0), pt(u1); local d = p1 - p0
    local ln = part(par, "Line", V3(0.12, 0.12, d.Magnitude), CFrame.lookAt((p0 + p1) / 2, p1), C(240, 236, 220), M.Fabric); ln.CastShadow = false
    local mid = pt((u0 + u1) / 2)
    local fl = wedge(par, "Pennant", V3(0.08, fh, d.Magnitude * 0.82), CFrame.lookAt(mid, mid + d) * CF(0, -fh / 2 - 0.05, 0) * ANG(0, 0, rad(180)), BUNT[(i + (o.seed or 0)) % #BUNT + 1], M.Fabric)
    fl.CastShadow = false; fl:SetAttribute("Pennant", true)
  end
end
-- flag on a pole; the cloth is 4 hinged strips so W.wind() can swing it from hanging to straight out
function W.flag(par, pos, h, col, o)
  o = o or {}
  local m = K.model("Flag", par)
  local pole = part(m, "Pole", V3(0.5, h, 0.5), CF(pos + V3(0, h / 2, 0)), o.poleCol or C(120, 88, 58), M.Wood)
  ball(m, "Finial", 0.9, pos + V3(0, h + 0.35, 0), C(226, 186, 70), M.Metal)
  local fw, fh = o.w or 7, o.fh or 4.2
  m:SetAttribute("Top", pos + V3(0, h - 0.3, 0)); m:SetAttribute("FW", fw); m:SetAttribute("FH", fh); m:SetAttribute("Yaw", o.yaw or 0)
  for i = 1, 4 do
    local s = part(m, "Cloth" .. i, V3(0.12, fh, fw / 4 + 0.05), CF(), (o.stripe and i % 2 == 0) and o.stripe or col, M.Fabric)
    s.CastShadow = false
  end
  if o.emblem then
    local e = part(m, "Emblem", V3(0.14, fh * 0.45, fh * 0.45), CF(), o.emblem, M.Fabric); e.CastShadow = false
  end
  W.poseFlag(m, o.wind or 0, 0)
  return m
end
-- wind 0 = hanging limp (drapes down the pole), 1 = snapped straight out; phase ripples the strips
function W.poseFlag(m, w, ph)
  local top = m:GetAttribute("Top"); if not top then return end
  local fw, fh, yaw = m:GetAttribute("FW"), m:GetAttribute("FH"), (m:GetAttribute("WindYaw") or m:GetAttribute("Yaw"))
  local base = CF(top) * ANG(0, rad(yaw), 0)
  local hang = (1 - w) * rad(78)
  local cf = base * ANG(-hang, 0, 0)
  local seg = fw / 4
  for i = 1, 4 do
    local s = m:FindFirstChild("Cloth" .. i)
    local wav = w * sin(ph + i * 1.3) * rad(10) + (1 - w) * rad(4) * sin(ph * 0.5 + i)
    cf = cf * ANG(0, wav, 0)
    s.CFrame = cf * CF(0, -fh / 2, -seg / 2)
    if i == 2 then local e = m:FindFirstChild("Emblem"); if e then e.CFrame = cf * CF(0.03, -fh / 2, -seg) * ANG(rad(45), 0, 0) end end
    cf = cf * CF(0, 0, -seg)
  end
end
function W.wind(w, yaw, ph)
  local f = K.root():FindFirstChild("Flags"); if not f then return 0 end
  local n = 0
  for _, m in ipairs(f:GetDescendants()) do
    if m:IsA("Model") and m.Name == "Flag" then
      if yaw then m:SetAttribute("WindYaw", yaw) else m:SetAttribute("WindYaw", nil) end
      W.poseFlag(m, w, (ph or 0) + n * 0.7); n += 1
    end
  end
  return n
end

function W.tree(par, pos, s, kind, seed)
  s = s or 1
  local rng = Random.new(seed or math.floor(pos.X * 7 + pos.Z * 3))
  local m = K.model("Tree", par)
  if kind == "pine" then
    part(m, "Trunk", V3(1.2, 10, 1.2) * s, CF(pos + V3(0, 5 * s, 0)), C(92, 64, 44), M.Wood)
    for i = 0, 4 do local w = (9 - i * 1.6) * s; local c = part(m, "Bough", V3(w, 3.2 * s, w), CF(pos + V3(0, (5 + i * 3) * s, 0)) * ANG(0, rad(i * 37), 0), C(40, 92, 56):Lerp(C(70, 120, 66), i * 0.12), M.Grass) end
  else
    part(m, "Trunk", V3(1.4, 8, 1.4) * s, CF(pos + V3(0, 4 * s, 0)) * ANG(0, 0, rad(rng:NextNumber(-4, 4))), C(100, 72, 50), M.Wood)
    for i = 1, 5 do
      local off = V3(rng:NextNumber(-2.6, 2.6), rng:NextNumber(7.5, 11), rng:NextNumber(-2.6, 2.6)) * s
      ball(m, "Crown", rng:NextNumber(5.5, 7.5) * s, pos + off, C(64, 128, 58):Lerp(C(120, 160, 70), rng:NextNumber(0, 0.6)), M.LeafyGrass)
    end
  end
  return m
end
function W.lamp(par, pos, h)
  h = h or 10
  local m = K.model("Lamp", par)
  part(m, "LampPost", V3(0.6, h, 0.6), CF(pos + V3(0, h / 2, 0)), C(38, 38, 44), M.Metal)
  part(m, "LampArm", V3(2.2, 0.3, 0.3), CF(pos + V3(0.9, h - 0.4, 0)), C(38, 38, 44), M.Metal)
  local g = part(m, "Lamp", V3(1, 1.4, 1), CF(pos + V3(1.8, h - 1.2, 0)), C(255, 214, 140), M.Glass); g.Transparency = 0.2
  return m
end
-- clone a bank prop and place it with its bounding-box bottom on y
function W.prop(name, par, pos, yaw, scale)
  local src = BANK and BANK.Props:FindFirstChild(name); if not src then return nil end
  local m = src:Clone()
  if scale and scale ~= 1 then m:ScaleTo(m:GetScale() * scale) end
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
  local cf, sz = m:GetBoundingBox()
  local off = m:GetPivot().Position - cf.Position
  m:PivotTo(CF(pos + V3(0, sz.Y / 2, 0)) * ANG(0, rad(yaw or 0), 0) * CF(off))
  m.Parent = par
  return m
end

-- whitewashed / plaster house with a tiled roof, shutters, flower boxes; base = ground centre of the front wall, faces +Z of cf
local WALLS = {C(250, 244, 230), C(250, 234, 200), C(244, 222, 206), C(230, 236, 240), C(246, 240, 220), C(236, 212, 178), C(250, 220, 190)}
local SHUT = {C(40, 110, 170), C(46, 140, 120), C(176, 60, 50), C(70, 90, 160), C(216, 150, 40), C(90, 130, 70)}
local ROOFS = {C(200, 96, 60), C(176, 80, 54), C(120, 120, 140), C(70, 96, 140), C(150, 70, 60)}
function W.house(par, cf0, w, d, h, seed)
  local m = K.model("House", par)
  local rng = Random.new(seed)
  local wall = WALLS[rng:NextInteger(1, #WALLS)]
  local sh = SHUT[rng:NextInteger(1, #SHUT)]
  local roofC = ROOFS[rng:NextInteger(1, #ROOFS)]
  cf0 = cf0 * CF(0, 0, -d / 2)
  local body = part(m, "Walls", V3(w, h, d), cf0 * CF(0, h / 2, 0), wall, M.Plaster)
  tex(body, "plaster", 9, wall)
  local plinth = part(m, "Plinth", V3(w + 0.4, 1.6, d + 0.4), cf0 * CF(0, 0.8, 0), C(190, 180, 164), M.Slate)
  tex(plinth, "quay", 6, C(220, 210, 196))
  -- timber frame accents
  if rng:NextNumber() < 0.5 then
    for i = -1, 1, 2 do part(m, "Beam", V3(0.6, h, 0.4), cf0 * CF(i * (w / 2 - 0.2), h / 2, d / 2 + 0.15), C(92, 58, 36), M.Wood) end
    part(m, "BeamH", V3(w, 0.6, 0.4), cf0 * CF(0, 7.4, d / 2 + 0.15), C(92, 58, 36), M.Wood)
  end
  local pitch = rad(rng:NextNumber(30, 40))
  local rl = (d / 2 + 1.4) / cos(pitch)
  local rh = math.tan(pitch) * d / 2
  for _, sz in ipairs({-1, 1}) do
    local r = part(m, "Roof", V3(w + 2.4, 0.7, rl), cf0 * CF(0, h + rh / 2 + 0.25, sz * d / 4) * ANG(sz * pitch, 0, 0), roofC, M.Slate)
    tex(r, "roof", 7, C(255, 255, 255), {Enum.NormalId.Top})
  end
  for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
    local g = wedge(m, "Gable", V3(0.6, rh, d / 2), cf0 * CF(sx * (w / 2 - 0.3), h + rh / 2, sz * d / 4) * ANG(0, sz > 0 and pi or 0, 0), wall, M.Plaster)
    tex(g, "plaster", 9, wall)
  end end
  part(m, "Ridge", V3(w + 2.6, 0.9, 0.9), cf0 * CF(0, h + rh + 0.3, 0), roofC:Lerp(C(0, 0, 0), 0.2), M.Slate, CYLT)
  local chx = rng:NextNumber(-w / 3, w / 3)
  local ch = part(m, "Chimney", V3(2.2, 6, 2.2), cf0 * CF(chx, h + rh + 1.2, -d / 5), C(150, 110, 90), M.Brick)
  m:SetAttribute("RidgeTop", (cf0 * CF(rng:NextNumber(-w / 3, w / 3), h + rh + 0.6, 0)).Position)
  local floors = math.max(1, math.floor(h / 7)); local cols = math.max(1, math.floor(w / 7)); local doorCol = rng:NextInteger(1, cols)
  for f = 1, floors do for c = 1, cols do
    local x = -w / 2 + (c - 0.5) * (w / cols); local y = (f - 1) * 7 + 4.2
    if f == 1 and c == doorCol then
      part(m, "DoorFrame", V3(4.2, 6.6, 0.5), cf0 * CF(x, 3.3, d / 2 + 0.05), C(110, 76, 50), M.Wood)
      local dr = part(m, "Door", V3(3.4, 6.0, 0.4), cf0 * CF(x, 3.0, d / 2 + 0.18), sh:Lerp(C(80, 50, 30), 0.35), M.WoodPlanks)
      tex(dr, "drift", 3, sh:Lerp(C(255, 255, 255), 0.25), {Enum.NormalId.Front, Enum.NormalId.Back})
    else
      part(m, "Glass", V3(2.4, 3.2, 0.3), cf0 * CF(x, y, d / 2 + 0.02), C(40, 46, 60), M.Glass).Reflectance = 0.15
      part(m, "Frame", V3(2.9, 0.35, 0.5), cf0 * CF(x, y + 1.75, d / 2 + 0.1), C(240, 236, 226), M.Wood)
      part(m, "Sill", V3(3.2, 0.4, 0.9), cf0 * CF(x, y - 1.8, d / 2 + 0.3), C(220, 210, 196), M.Slate)
      for _, sx in ipairs({-1, 1}) do
        local s = part(m, "Shutter", V3(1.3, 3.3, 0.25), cf0 * CF(x + sx * 2.05, y, d / 2 + 0.2) * ANG(0, sx * rad(-18), 0), sh, M.WoodPlanks)
        tex(s, "drift", 2.2, sh:Lerp(C(255, 255, 255), 0.35), {Enum.NormalId.Front, Enum.NormalId.Back})
      end
      if rng:NextNumber() < 0.6 then
        part(m, "Planter", V3(2.8, 0.7, 0.8), cf0 * CF(x, y - 1.35, d / 2 + 0.6), C(150, 90, 60), M.Wood)
        for k = -2, 2 do ball(m, "Bloom", 0.6, (cf0 * CF(x + k * 0.55, y - 0.85, d / 2 + 0.6)).Position, ({C(240, 70, 90), C(255, 170, 200), C(250, 220, 80), C(250, 120, 60)})[(k + seed) % 4 + 1], M.SmoothPlastic) end
      end
    end
  end end
  return m
end

-- ===== the square =====
function W.square(par)
  local S = K.model("Square", par)
  -- paving slab (textured cobbles), a darker band round the edge, gutters
  local slab = part(S, "Paving", V3(150, 1, 128), CF(O + V3(0, -0.4, 0)), C(176, 166, 150), M.Cobblestone)
  tex(slab, "quay", 7, C(226, 214, 196), {Enum.NormalId.Top})
  for _, e in ipairs({{V3(0, 0, -64), V3(150, 1.02, 3)}, {V3(0, 0, 64), V3(150, 1.02, 3)}, {V3(-75, 0, 0), V3(3, 1.02, 128)}, {V3(75, 0, 0), V3(3, 1.02, 128)}}) do
    local b = part(S, "Kerb", e[2], CF(O + e[1] + V3(0, -0.38, 0)), C(150, 140, 128), M.Slate); tex(b, "quay", 3, C(200, 190, 176), {Enum.NormalId.Top})
  end
  -- the stone's plinth ring: a round worn step, a groove worn by a thousand years of pullers
  local step = part(S, "StoneStep", V3(0.8, 26, 26), CF(O + V3(0, 0.1, 0)) * ANG(0, 0, rad(90)), C(168, 160, 150), M.Slate, CYLT)
  tex(step, "quay", 4, C(214, 206, 196), {Enum.NormalId.Right, Enum.NormalId.Left})
  local groove = part(S, "WornRing", V3(0.84, 17, 17), CF(O + V3(0, 0.12, 0)) * ANG(0, 0, rad(90)), C(120, 112, 104), M.Slate, CYLT)
  local inner = part(S, "InnerRing", V3(0.9, 13.5, 13.5), CF(O + V3(0, 0.14, 0)) * ANG(0, 0, rad(90)), C(150, 142, 134), M.Cobblestone, CYLT)
  -- radiating paving lines (a sunburst of darker setts)
  for i = 0, 11 do
    local a = rad(i * 30)
    local p = O + V3(cos(a), 0, sin(a)) * 34
    local r = part(S, "Ray", V3(1.4, 1.02, 40), CFrame.lookAt(p + V3(0, -0.38, 0), O + V3(0, -0.38, 0)), C(150, 140, 128), M.Slate)
  end
  -- the south road to the gate and a lane east and west
  local rd = part(S, "Road", V3(18, 1, 22), CF(O + V3(0, -0.42, 70)), C(168, 156, 140), M.Cobblestone); tex(rd, "quay", 6, C(214, 202, 186), {Enum.NormalId.Top})
  for _, sx in ipairs({-1, 1}) do
    local ln = part(S, "Lane", V3(120, 1, 12), CF(O + V3(sx * 135, -0.42, 30)), C(168, 156, 140), M.Cobblestone); tex(ln, "quay", 6, C(214, 202, 186), {Enum.NormalId.Top})
  end
  return S
end

-- ===== houses: the bank's timber houses ring the square, built plaster houses fill the town to the wall =====
local function kmHouses()
  local out = {}
  local km = BANK and BANK.Worlds:FindFirstChild("KingdomMarket"); if not km then return out end
  for _, m in ipairs(km.Set:GetChildren()) do if m:IsA("Model") and m.Name:find("timber house") then out[#out + 1] = m end end
  return out
end
-- place a bank model so the side that faced the KM square centre now faces 'toward'
local function placeFacing(src, par, ground, toward, srcCentre)
  local m = src:Clone()
  local cf, sz = m:GetBoundingBox()
  local d0 = V3(srcCentre.X - cf.X, 0, srcCentre.Z - cf.Z)
  local a0 = math.atan2(d0.X, d0.Z); a0 = math.floor(a0 / (pi / 2) + 0.5) * (pi / 2)
  local d1 = V3(toward.X - ground.X, 0, toward.Z - ground.Z)
  local a1 = math.atan2(d1.X, d1.Z); a1 = math.floor(a1 / (pi / 2) + 0.5) * (pi / 2)
  local bottom = cf.Y - sz.Y / 2
  local rel = CF(cf.X, bottom, cf.Z):ToObjectSpace(m:GetPivot())
  m:PivotTo(CF(ground) * ANG(0, a1 - a0, 0) * rel)
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
  m.Parent = par
  return m
end
W.placeFacing = placeFacing
function W.houses(par)
  local H = K.folder("Houses", par)
  H:ClearAllChildren()
  local src = kmHouses()
  local kmC = V3(5000, 0, 0)
  local spots = {
    -- west side, fronts facing east into the square
    {V3(-87, 0, -42), V3(0, 0, -42)}, {V3(-87, 0, -19), V3(0, 0, -19)}, {V3(-87, 0, 4), V3(0, 0, 4)}, {V3(-87, 0, 27), V3(0, 0, 27)}, {V3(-87, 0, 50), V3(0, 0, 50)},
    -- the castle avenue corners (north-west and north-east of the square), facing the square
    {V3(-100, 0, -62), V3(0, 0, -62)}, {V3(100, 0, -70), V3(0, 0, -70)},
    -- east side north and south of the church, facing west
    {V3(88, 0, -46), V3(0, 0, -46)}, {V3(88, 0, 42), V3(0, 0, 42)},
    -- the castle corners, facing south
    {V3(-68, 0, -78), V3(-68, 0, 0)}, {V3(68, 0, -78), V3(68, 0, 0)},
  }
  for i, s in ipairs(spots) do
    if #src > 0 then placeFacing(src[(i * 3) % #src + 1], H, O + s[1], O + s[2], kmC) end
    if i % 3 == 0 then task.wait() end
  end
  -- the second ring: built plaster houses along the lanes and inside the wall
  local rng = Random.new(41)
  local n = 0
  for ring = 1, 3 do
    local r = 112 + ring * 26
    local step = 26 / r
    local a = rng:NextNumber(0, step)
    while a < 2 * pi do
      local p = V3(sin(a) * r * 1.2, 0, cos(a) * r * 0.78 - 70)
      local inSquare = math.abs(p.X) < 96 and p.Z > -78 and p.Z < 80
      local inCastle = p.Z < -66 and math.abs(p.X) < 80
      local inChurch = p.X > 64 and p.X < 176 and math.abs(p.Z) < 34
      local inLane = math.abs(p.Z - 30) < 9 and math.abs(p.X) > 76
      local outside = (p.X / (K.O.wallRX - 16)) ^ 2 + ((p.Z + 80) / (K.O.wallRZ - 16)) ^ 2 > 0.9
      local inRoad = false
      if not (inRoad or inCastle or inChurch or inLane or outside or inSquare) then
        local w, d, h = rng:NextNumber(14, 22), rng:NextNumber(12, 16), ({14, 14, 21, 21, 28})[rng:NextInteger(1, 5)]
        local face = CFrame.lookAt(O + p, O + V3(0, 0, 0))
        W.house(H, CF((O + p)) * face.Rotation, w, d, h, rng:NextInteger(1, 9999))
        n += 1
        if n % 4 == 0 then task.wait() end
      end
      a = a + step * rng:NextNumber(0.95, 1.25)
    end
  end
  return "houses " .. #H:GetChildren()
end

-- ===== the castle: the bank keep on a terrace, grand stairs, the vault door, the king's balcony =====
function W.castle(par)
  local Cs = K.model("Castle", par)
  local cg = BANK and BANK.Worlds:FindFirstChild("CastleGate")
  local keep = cg and cg.Set:FindFirstChild("Upper ward and the royal keep")
  if keep then
    local m = keep:Clone()
    local cz = m:FindFirstChild("Stone causeway to the upper ward"); if cz then cz:Destroy() end
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
    -- source door threshold y = 47 at z = -146, x = 7025  ->  y = 12, z = -104, x = O.X
    m:PivotTo(CF(O.X - 7025, 12 - 47, -104 + 146) * m:GetPivot())
    m.Name = "Keep"; m.Parent = Cs
  end
  local stone, stoneT = C(168, 172, 182), C(222, 222, 228)
  -- terrace (the keep's undercroft continues out to the stairs), same blue-grey ashlar as the keep
  local ter = part(Cs, "Terrace", V3(96, 12, 30), CF(O + V3(0, 6, -91)), stone, M.Limestone)
  for _, sx in ipairs({-1, 1}) do
    local wing = part(Cs, "TerraceWing", V3(22, 12, 30), CF(O + V3(sx * 59, 6, -91)), stone, M.Limestone)
  end
  for i = 0, 5 do part(Cs, "Course", V3(140.2, 0.35, 30.2), CF(O + V3(0, 1.8 + i * 1.9, -91)), C(150, 154, 164), M.Limestone) end
  -- balustrade along the terrace edge (left and right of the stairs)
  for _, sx in ipairs({-1, 1}) do
    for i = 0, 15 do
      local x = sx * (22 + i * 2.2)
      part(Cs, "Baluster", V3(0.9, 2.6, 0.9), CF(O + V3(x, 13.3, -76.8)), C(236, 232, 222), M.Marble, CYLT).CFrame = CF(O + V3(x, 13.3, -76.8)) * ANG(0, 0, rad(90))
    end
    local rail = part(Cs, "Rail", V3(36, 0.8, 1.6), CF(O + V3(sx * 39, 15, -76.8)), C(236, 232, 222), M.Marble)
  end
  -- grand stairs: 16 steps from the terrace (y 12) down to the square (y 0), 40 wide
  for i = 0, 15 do
    local y = 12 - (i + 1) * 0.75
    local hgt = 12 - i * 0.75
    local s = part(Cs, "Step", V3(40, hgt, 1.45), CF(O + V3(0, hgt / 2, -76.3 + i * 1.45)), (i % 2 == 0) and C(206, 206, 212) or C(196, 198, 206), M.Limestone)
    part(Cs, "Nosing", V3(40.1, 0.16, 0.3), CF(O + V3(0, hgt - 0.08, -76.3 + i * 1.45 + 0.6)), C(150, 154, 164), M.Limestone)
    if i % 8 == 0 then task.wait() end
  end
  for _, sx in ipairs({-1, 1}) do
    local cheek = wedge(Cs, "StairCheek", V3(3, 13, 24), CF(O + V3(sx * 21.5, 6.5, -65)) * ANG(0, pi, 0), stone, M.Limestone)
    local ped = part(Cs, "Pedestal", V3(4, 3, 4), CF(O + V3(sx * 21.5, 13.5, -77)), stone, M.Limestone)
    ball(Cs, "Urn", 2.8, O + V3(sx * 21.5, 16.2, -77), C(214, 170, 70), M.Metal)
  end
  -- the vault door (replaces the keep's small oak door): tall iron-banded oak with gold studs in a carved stone arch
  local VD = K.model("VaultDoor", Cs)
  local arch = part(VD, "VaultArchL", V3(4, 22, 4), CF(O + V3(-10.5, 23, -103.2)), C(160, 156, 152), M.Slate); tex(arch, "quay", 3, stoneT)
  local arch2 = part(VD, "VaultArchR", V3(4, 22, 4), CF(O + V3(10.5, 23, -103.2)), C(160, 156, 152), M.Slate); tex(arch2, "quay", 3, stoneT)
  local lint = part(VD, "VaultLintel", V3(25, 4, 4.2), CF(O + V3(0, 35.5, -103.2)), C(160, 156, 152), M.Slate); tex(lint, "quay", 3, stoneT)
  local key = part(VD, "Keystone", V3(4, 5, 4.6), CF(O + V3(0, 36, -103)), C(214, 176, 80), M.Metal)
  part(VD, "VaultDark", V3(17, 22, 0.5), CF(O + V3(0, 23, -104.4)), C(26, 20, 16), M.SmoothPlastic)
  for _, sx in ipairs({-1, 1}) do
    local leaf = K.model("Leaf" .. (sx < 0 and "L" or "R"), VD)
    local hinge = O + V3(sx * 8.5, 12, -103.6)
    leaf:SetAttribute("Hinge", hinge); leaf:SetAttribute("Side", sx)
    local dcf = CF(hinge) * CF(-sx * 4.25, 11, 0)
    local planks = part(leaf, "Planks", V3(8.5, 22, 1.2), dcf, C(108, 70, 40), M.WoodPlanks); tex(planks, "drift", 3, C(170, 120, 80), {Enum.NormalId.Front, Enum.NormalId.Back})
    for j = 0, 3 do part(leaf, "Band", V3(8.6, 1, 1.4), dcf * CF(0, -8 + j * 5.4, 0), C(60, 58, 62), M.Metal) end
    for j = 0, 3 do for q = -1, 1 do ball(leaf, "Stud", 0.6, (dcf * CF(q * 2.8, -8 + j * 5.4, -0.75)).Position, C(226, 186, 70), M.Metal) end end
    ball(leaf, "Ring", 1.6, (dcf * CF(sx * 2.6, -1, -0.9)).Position, C(226, 186, 70), M.Metal)
  end
  W.vault(0)
  -- the king's balcony above the vault door: carved balusters, gold rail, red drapery
  local B = K.model("Balcony", Cs)
  local slab = part(B, "BalconyFloor", V3(26, 1.4, 9), CF(O + V3(0, 44.3, -99.5)), C(214, 210, 202), M.Marble); tex(slab, "quay", 3, C(240, 236, 230))
  for i = -2, 2 do wedge(B, "Corbel", V3(1.6, 4, 5), CF(O + V3(i * 5.5, 41.6, -101.5)) * ANG(0, pi, pi), C(200, 196, 188), M.Marble) end
  for i = 0, 22 do
    local x = -11.6 + i * 1.05
    local bl = part(B, "Baluster", V3(2.6, 0.62, 0.62), CF(O + V3(x, 46.3, -95.4)) * ANG(0, 0, rad(90)), C(240, 236, 228), M.Marble, CYLT)
    ball(B, "BalusterBulb", 0.86, O + V3(x, 46.0, -95.4), C(240, 236, 228), M.Marble)
  end
  for _, sx in ipairs({-1, 1}) do
    for i = 0, 7 do
      local z = -103.6 + i * 1.05
      part(B, "Baluster", V3(2.6, 0.62, 0.62), CF(O + V3(sx * 12.6, 46.3, z)) * ANG(0, 0, rad(90)), C(240, 236, 228), M.Marble, CYLT)
    end
    part(B, "SideRail", V3(0.9, 0.7, 9), CF(O + V3(sx * 12.6, 47.8, -99.6)), C(226, 186, 70), M.Metal)
  end
  part(B, "Rail", V3(26, 0.7, 0.9), CF(O + V3(0, 47.8, -95.4)), C(226, 186, 70), M.Metal)
  local drape = part(B, "Drape", V3(20, 3.4, 0.2), CF(O + V3(0, 45.6, -94.9)), C(176, 30, 40), M.Fabric)
  for i = -3, 3 do part(B, "Tassel", V3(0.3, 1.2, 0.3), CF(O + V3(i * 3, 43.4, -94.8)), C(226, 186, 70), M.Fabric) end
  local back = part(B, "BalconyDoor", V3(9, 11, 0.6), CF(O + V3(0, 50, -104.1)), C(40, 28, 22), M.Wood)
  local canopy = wedge(B, "Canopy", V3(26, 2.4, 6), CF(O + V3(0, 57.2, -100.6)) * ANG(0, pi, 0), C(176, 30, 40), M.Fabric)
  for i = 0, 6 do part(B, "CanopyTrim", V3(1.4, 0.5, 0.3), CF(O + V3(-10.5 + i * 3.5, 55.6, -97.5)), C(226, 186, 70), M.Fabric) end
  -- banners down the keep face, either side of the balcony
  for _, sx in ipairs({-1, 1}) do
    local b = part(Cs, "Banner", V3(6, 20, 0.2), CF(O + V3(sx * 20, 46, -104.2)), C(176, 30, 40), M.Fabric)
    part(Cs, "BannerTrim", V3(6.2, 0.6, 0.3), CF(O + V3(sx * 20, 35.8, -104.1)), C(226, 186, 70), M.Fabric)
    local em = part(Cs, "BannerCoin", V3(0.3, 4.2, 4.2), CF(O + V3(sx * 20, 48, -104.05)) * ANG(0, rad(90), 0), C(236, 196, 70), M.Metal, CYLT)
    part(Cs, "BannerRod", V3(7.2, 0.5, 0.5), CF(O + V3(sx * 20, 56.2, -104.0)), C(226, 186, 70), M.Metal)
  end
  return Cs
end
-- open the vault door: 0 shut .. 1 wide open (leaves swing outward toward the square)
function W.vault(open)
  local VD = K.root():FindFirstChild("VaultDoor", true); if not VD then return end
  for _, leaf in ipairs(VD:GetChildren()) do
    if leaf:IsA("Model") and leaf:GetAttribute("Hinge") then
      local h = leaf:GetAttribute("Hinge"); local sx = leaf:GetAttribute("Side")
      if not leaf:GetAttribute("Rest") then leaf:SetAttribute("Rest", leaf:GetPivot()) end
      local rest = leaf:GetAttribute("Rest")
      leaf:PivotTo(CF(h) * ANG(0, sx * -rad(100) * open, 0) * CF(-h) * rest)
    end
  end
end

-- ===== the church: the bank's bell tower (scaled up) as the west tower + a built nave =====
function W.church(par)
  local Ch = K.model("Church", par)
  local p0 = K.O.church
  local km = BANK and BANK.Worlds:FindFirstChild("KingdomMarket")
  local bt = km and km.Set:FindFirstChild("Bell tower of the pears")
  if bt then
    local m = bt:Clone(); m:ScaleTo(m:GetScale() * 1.3)
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
    local cf, sz = m:GetBoundingBox()
    local rel = CF(cf.X, cf.Y - sz.Y / 2, cf.Z):ToObjectSpace(m:GetPivot())
    m:PivotTo(CF(p0 + V3(9, 0, 0)) * ANG(0, rad(90), 0) * rel)
    m.Name = "ChurchTower"; m.Parent = Ch
  end
  local wallC, trim = C(222, 214, 196), C(196, 188, 172)
  local nx0, nx1, nw, nh = p0.X + 18, p0.X + 78, 34, 30
  local cx = (nx0 + nx1) / 2
  local nave = part(Ch, "Nave", V3(nx1 - nx0, nh, nw), CF(cx, nh / 2, p0.Z), wallC, M.Limestone); tex(nave, "quay", 8, C(240, 232, 214))
  local plinth = part(Ch, "Plinth", V3(nx1 - nx0 + 1, 3, nw + 1), CF(cx, 1.5, p0.Z), trim, M.Slate); tex(plinth, "quay", 4, C(214, 206, 190))
  local pitch = rad(50); local rl = (nw / 2 + 2) / cos(pitch); local rh = math.tan(pitch) * nw / 2
  for _, sz in ipairs({-1, 1}) do
    local r = part(Ch, "NaveRoof", V3(nx1 - nx0 + 3, 0.9, rl), CF(cx, nh + rh / 2 + 0.3, p0.Z + sz * nw / 4) * ANG(-sz * pitch, 0, 0) , C(84, 96, 120), M.Slate)
    r.CFrame = CF(cx, nh + rh / 2 + 0.3, p0.Z + sz * nw / 4) * ANG(sz * pitch, 0, 0)
    tex(r, "roof", 6, C(170, 190, 230), {Enum.NormalId.Top})
  end
  for _, ex in ipairs({nx0, nx1}) do
    for _, sz in ipairs({-1, 1}) do
      local g = wedge(Ch, "Gable", V3(0.8, rh, nw / 2), CF(ex, nh + rh / 2, p0.Z + sz * nw / 4) * ANG(0, sz > 0 and pi or 0, 0), wallC, M.Limestone); tex(g, "quay", 8, C(240, 232, 214))
    end
  end
  part(Ch, "Ridge", V3(nx1 - nx0 + 3, 1.2, 1.2), CF(cx, nh + rh + 0.4, p0.Z), C(70, 80, 100), M.Slate, CYLT)
  -- tall arched windows (stained glass) and buttresses along both sides
  local GL = {C(60, 110, 200), C(200, 60, 60), C(230, 190, 60), C(60, 160, 100)}
  for i = 0, 4 do
    local x = nx0 + 7 + i * 11.5
    for _, sz in ipairs({-1, 1}) do
      local z = p0.Z + sz * (nw / 2 + 0.05)
      local g = part(Ch, "Stained", V3(4, 13, 0.3), CF(x, 15, z), GL[i % 4 + 1], M.Glass); g.Transparency = 0.05
      ball(Ch, "ArchTop", 4, V3(x, 21.5, z), GL[(i + 1) % 4 + 1], M.Glass).Size = V3(4, 4, 0.32)
      part(Ch, "WinFrame", V3(5, 0.6, 0.6), CF(x, 8.2, z + sz * 0.2), trim, M.Slate)
      local bt2 = part(Ch, "Buttress", V3(3, 22, 4), CF(x + 5.75, 11, p0.Z + sz * (nw / 2 + 2)), trim, M.Slate); tex(bt2, "quay", 4, C(214, 206, 190))
      wedge(Ch, "ButtressCap", V3(3, 4, 4), CF(x + 5.75, 24, p0.Z + sz * (nw / 2 + 2)) * ANG(0, sz > 0 and pi or 0, 0), trim, M.Slate)
    end
  end
  -- rose window on the east gable
  local rose = part(Ch, "Rose", V3(0.4, 10, 10), CF(nx1 + 0.3, nh + 4, p0.Z) , C(200, 80, 140), M.Glass, CYLT)
  for i = 0, 7 do local a = rad(i * 45); part(Ch, "RoseSpoke", V3(0.5, 0.5, 9.6), CF(nx1 + 0.45, nh + 4, p0.Z) * ANG(a, 0, 0), trim, M.Slate) end
  -- churchyard: low wall, two yews
  W.tree(Ch, V3(nx0 + 4, 0, p0.Z - 26), 1.2, "pine", 3); W.tree(Ch, V3(nx0 + 30, 0, p0.Z + 27), 1.1, "pine", 4)
  return Ch
end

-- ===== the town wall: an oval ring with round towers and the south gate =====
function W.wall(par)
  local Wl = K.model("TownWall", par)
  local RX, RZ, H, TH = K.O.wallRX, K.O.wallRZ, 24, 8
  local C0 = K.O.wallC
  local stone, st2 = C(178, 170, 156), C(214, 206, 190)
  local function at(a) return C0 + V3(sin(a) * RX, 0, cos(a) * RZ) end
  local N = 64
  for i = 0, N - 1 do
    local a0, a1 = (i / N) * 2 * pi, ((i + 1) / N) * 2 * pi
    local p0, p1 = at(a0), at(a1)
    local mid = (p0 + p1) / 2
    local gap = math.abs(mid.X - O.X) < 15 and mid.Z > O.Z + 40
    if not gap then
      local len = (p1 - p0).Magnitude + 0.6
      local cf = CFrame.lookAt(mid, mid + (p1 - p0)) -- Z along the wall
      local seg = part(Wl, "Wall", V3(TH, H, len), cf * CF(0, H / 2, 0), stone, M.Slate); tex(seg, "quay", 6, st2)
      part(Wl, "Walk", V3(TH + 1.2, 0.8, len), cf * CF(0, H + 0.4, 0), C(150, 140, 126), M.Slate)
      -- merlons on the outer edge
      local outward = (mid - C0); outward = V3(outward.X, 0, outward.Z).Unit
      local side = (cf.RightVector:Dot(outward) > 0) and 1 or -1
      for k = 0, math.floor(len / 4) - 1 do
        local m = part(Wl, "Merlon", V3(1.6, 3.2, 2.2), cf * CF(side * (TH / 2 - 0.6), H + 2.4, -len / 2 + 2 + k * 4), stone, M.Slate); tex(m, "quay", 3, st2)
      end
    end
    if i % 8 == 0 then task.wait() end
  end
  -- round towers every 45 degrees except the gate (south) where the gatehouse stands
  for i = 0, 7 do
    local a = rad(i * 45 + 22.5)
    local p = at(a)
    local tw = part(Wl, "Tower", V3(34, 18, 18), CF(p + V3(0, 17, 0)) * ANG(0, 0, rad(90)), stone, M.Slate, CYLT); tex(tw, "quay", 6, st2)
    for k = 0, 9 do local b = rad(k * 36); part(Wl, "TMerlon", V3(2, 3.6, 2.6), CF(p + V3(cos(b) * 8.2, 35.6, sin(b) * 8.2)) * ANG(0, -b, 0), stone, M.Slate) end
    local cone = part(Wl, "TowerTop", V3(1, 17, 17), CF(p + V3(0, 34.2, 0)) * ANG(0, 0, rad(90)), C(150, 140, 126), M.Slate, CYLT)
  end
  -- gatehouse: two square towers, an arch, open oak doors
  local g = K.O.gate
  for _, sx in ipairs({-1, 1}) do
    local t = part(Wl, "GateTower", V3(16, 36, 18), CF(g + V3(sx * 17, 18, 0)), stone, M.Slate); tex(t, "quay", 6, st2)
    for k = 0, 3 do part(Wl, "GMerlon", V3(2.4, 3.4, 2.4), CF(g + V3(sx * 17 + (k - 1.5) * 4, 37.7, -8.4)), stone, M.Slate); part(Wl, "GMerlon", V3(2.4, 3.4, 2.4), CF(g + V3(sx * 17 + (k - 1.5) * 4, 37.7, 8.4)), stone, M.Slate) end
    local door = part(Wl, "GateDoor", V3(1.2, 20, 9), CF(g + V3(sx * 13.8, 10, -9)) * ANG(0, rad(sx * 8), 0), C(108, 70, 40), M.WoodPlanks); tex(door, "drift", 3, C(170, 120, 80))
    local fl = W.flag(K.folder("Flags", K.root()), g + V3(sx * 17, 39.4, 0), 12, C(176, 30, 40), {stripe = C(226, 186, 70), w = 8, fh = 4.6, yaw = 90})
  end
  local lint = part(Wl, "GateLintel", V3(18, 12, 18), CF(g + V3(0, 30, 0)), stone, M.Slate); tex(lint, "quay", 6, st2)
  for k = 0, 8 do
    local a = rad(k * 22.5)
    part(Wl, "ArchStone", V3(2.4, 2, 18.2), CF(g + V3(-cos(a) * 9, 20 + sin(a) * 4, 0)) * ANG(0, 0, -a + pi / 2), st2:Lerp(C(160, 150, 136), 0.3), M.Slate)
  end
  return Wl
end

-- ===== dressing: flags on every roof and tower, bunting, stalls, lamps, trees, the king's booth =====
function W.dressing(par)
  local D = K.folder("Dressing", par); D:ClearAllChildren()
  local F = K.folder("Flags", par)
  local rng = Random.new(19)
  local FC = {C(176, 30, 40), C(36, 84, 170), C(226, 186, 70), C(40, 130, 80), C(240, 240, 236), C(140, 50, 140)}
  -- flags on house ridges (about half of them)
  for i, h in ipairs(par.Houses:GetChildren()) do
    if rng:NextNumber() < 0.55 then
      local top = h:GetAttribute("RidgeTop")
      if not top then local cf, sz = h:GetBoundingBox(); top = cf.Position + V3(0, sz.Y / 2 - 1, 0) end
      W.flag(F, top, rng:NextNumber(7, 11), FC[rng:NextInteger(1, #FC)], {stripe = (rng:NextNumber() < 0.4) and FC[rng:NextInteger(1, #FC)] or nil, w = rng:NextNumber(5.5, 8), fh = rng:NextNumber(3.4, 4.6), yaw = rng:NextNumber(-20, 20)})
    end
    if i % 10 == 0 then task.wait() end
  end
  -- castle tower flags (big royal red and gold)
  local ck = par:FindFirstChild("Castle")
  if ck and ck:FindFirstChild("Keep") then
    for _, t in ipairs(ck.Keep:GetChildren()) do
      if t:IsA("Model") and (t.Name:find("tower") or t.Name:find("turret") or t.Name:find("lantern")) then
        local cf, sz = t:GetBoundingBox()
        W.flag(F, V3(cf.X, cf.Y + sz.Y / 2 - 0.5, cf.Z), 14, C(176, 30, 40), {stripe = C(226, 186, 70), w = 11, fh = 6, emblem = C(236, 196, 70), yaw = 0})
      end
    end
  end
  -- wall tower flags
  for _, t in ipairs(par.TownWall:GetChildren()) do
    if t.Name == "TowerTop" then W.flag(F, t.Position + V3(0, 0.5, 0), 10, FC[rng:NextInteger(1, 4)], {w = 7, fh = 4.2, yaw = 0}) end
  end
  -- tall festival masts round the square
  for _, p in ipairs({V3(-66, 0, -56), V3(66, 0, -56), V3(-66, 0, 56), V3(66, 0, 56), V3(-30, 0, -58), V3(30, 0, -58)}) do
    W.flag(F, O + p, 22, FC[rng:NextInteger(1, #FC)], {stripe = C(255, 255, 250), w = 9, fh = 5, yaw = 0})
  end
  -- bunting across the square and the road
  local bb = K.folder("Bunting", par)
  for _, z in ipairs({-34, 46}) do W.bunting(bb, O + V3(-74, 27, z), O + V3(74, 27, z + 8), {seed = z, sag = 5, fh = 2.4, gap = 3.2}) end
  W.bunting(bb, O + V3(-74, 25, -60), O + V3(-30, 30, -66), {seed = 2, sag = 2, fh = 2.4, gap = 3.2}); W.bunting(bb, O + V3(74, 25, -60), O + V3(30, 30, -66), {seed = 5, sag = 2, fh = 2.4, gap = 3.2})
  -- market stalls, barrels, crates along the square edges
  local stalls = {{V3(-60, 0, -36), 90}, {V3(-60, 0, -6), 90}, {V3(-60, 0, 24), 90}, {V3(-40, 0, 54), 0}, {V3(40, 0, 54), 0}, {V3(60, 0, 30), -90}, {V3(60, 0, -34), -90}}
  for i, s in ipairs(stalls) do W.prop("MarketStall", D, O + s[1], s[2]) end
  for i = 1, 26 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(52, 66)
    local p = O + V3(sin(a) * r * 1.1, 0, cos(a) * r * 0.82)
    if math.abs(p.X - O.X) > 12 or p.Z < O.Z then W.prop(({"Barrel", "Crate", "Sacks", "Barrel", "HayBales", "Pumpkins"})[rng:NextInteger(1, 6)], D, p, rng:NextNumber(0, 360)) end
  end
  W.prop("HayWagon", D, O + V3(-48, 0, 40), 30)
  W.prop("MerchantCart", D, O + V3(46, 0, -42), -60)
  for _, p in ipairs({V3(-70, 0, -60), V3(70, 0, -60), V3(-70, 0, 60), V3(70, 0, 60), V3(-14, 0, 58), V3(14, 0, 58)}) do W.lamp(D, O + p, 11) end
  -- town trees and the meadows outside the wall
  for _, p in ipairs({V3(-170, 0, -40), V3(170, 0, -110), V3(-110, 0, -170), V3(120, 0, -170), V3(-150, 0, 10), V3(160, 0, 20)}) do W.tree(D, O + p, 1.3, nil) end
  local OT = K.folder("Outside", par); OT:ClearAllChildren()
  for i = 1, 110 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(300, 900)
    local p = O + V3(sin(a) * r, 0, cos(a) * r)
    local inHill = math.abs(p.X - K.O.hill.X) < 340 and p.Z > O.Z + 60 and p.Z < O.Z + 420
    local inRoad = false
    if not inHill and not inRoad then W.tree(OT, p, rng:NextNumber(1.6, 2.6), (rng:NextNumber() < 0.35) and "pine" or nil, i) end
    if i % 15 == 0 then task.wait() end
  end
  -- a dirt apron outside the gate, the road forking east and west along the wall (the hill lies right across the way)
  T:FillBlock(CF(O.X, -1.5, O.Z + 84), V3(30, 3, 22), M.Ground)
  for i = 0, 14 do for _, sx in ipairs({-1, 1}) do T:FillBlock(CF(O.X + sx * (24 + i * 24), -1.5, O.Z + 92 - i * 2), V3(26, 3, 14), M.Ground) end end
  return "dressing"
end

-- the king's coin booth beside the stone: striped canopy, a table, a coin-sign, a velvet-rope queue toward the stone
function W.booth(par)
  local B = K.model("Booth", par)
  local p = O + V3(13, 0, 4)
  local red, gold = C(176, 30, 40), C(226, 186, 70)
  for _, c in ipairs({V3(-4, 0, -3), V3(4, 0, -3), V3(-4, 0, 3), V3(4, 0, 3)}) do part(B, "Post", V3(0.5, 10, 0.5), CF(p + c + V3(0, 5, 0)), gold, M.Metal) end
  for i = 0, 8 do part(B, "Canopy", V3(1, 0.3, 7.6), CF(p + V3(-4 + i, 10.2, 0)) * ANG(0, 0, 0), (i % 2 == 0) and red or C(250, 240, 220), M.Fabric) end
  for i = 0, 8 do wedge(B, "Valance", V3(0.1, 1.2, 1), CF(p + V3(-4 + i, 9.4, -3.85)) * ANG(0, rad(90), pi), (i % 2 == 0) and red or gold, M.Fabric) end
  local tb = part(B, "Table", V3(8, 0.6, 3.2), CF(p + V3(0, 3.6, 1)), C(110, 70, 40), M.Wood); tex(tb, "drift", 3, C(170, 120, 80))
  part(B, "Cloth", V3(8.2, 3, 0.15), CF(p + V3(0, 2.1, 2.65)), red, M.Fabric)
  part(B, "ClothTrim", V3(8.2, 0.35, 0.2), CF(p + V3(0, 0.75, 2.67)), gold, M.Fabric)
  local chest = W.prop("TreasureChest", B, p + V3(2.2, 3.9, 1), 0, 0.6)
  -- the sign: a painted gold coin on a board (no words), facing the queue (south)
  local sign = part(B, "Sign", V3(4.2, 4.2, 0.3), CF(p + V3(0, 8, 3.9)), C(240, 230, 210), M.Wood)
  part(B, "SignCoin", V3(0.4, 3.2, 3.2), CF(p + V3(0, 8, 4.1)) * ANG(0, rad(90), 0), gold, M.Metal, CYLT)
  part(B, "SignCoinRim", V3(0.38, 3.6, 3.6), CF(p + V3(0, 8, 4.06)) * ANG(0, rad(90), 0), C(170, 120, 40), M.Metal, CYLT)
  -- velvet rope queue from the south toward the stone
  local Q = K.model("Queue", par)
  for i = 0, 6 do
    for _, sx in ipairs({-1, 1}) do
      local q = O + V3(sx * 3.2, 0, 12 + i * 5)
      part(Q, "RopePost", V3(0.5, 3.2, 0.5), CF(q + V3(0, 1.6, 0)), gold, M.Metal); ball(Q, "PostTop", 0.8, q + V3(0, 3.4, 0), gold, M.Metal)
      if i < 6 then
        local a, b = q + V3(0, 2.8, 0), q + V3(0, 2.8, 5)
        for k = 0, 3 do local u0, u1 = k / 4, (k + 1) / 4; local p0 = a:Lerp(b, u0) - V3(0, 0.9 * 4 * u0 * (1 - u0), 0); local p1 = a:Lerp(b, u1) - V3(0, 0.9 * 4 * u1 * (1 - u1), 0); cyl(Q, "Velvet", p0, p1, 0.16, red, M.Fabric) end
      end
    end
  end
  return B
end

-- the blacksmith's boots (left by the stone from line 4 on). fill = 0..1 coins heaped in them
function W.boots(par, pos, yaw, fill)
  local m = K.model("Boots", par)
  local brown, sole = C(96, 58, 32), C(46, 30, 20)
  for _, sx in ipairs({-1, 1}) do
    local base = CF(pos) * ANG(0, rad(yaw or 0), 0) * CF(sx * 1.1, 0, 0) * ANG(0, sx * rad(8), 0)
    local shaft = part(m, "Shaft", V3(1.5, 2.6, 1.7), base * CF(0, 1.6, 0.25), brown, M.Leather)
    part(m, "Cuff", V3(1.7, 0.45, 1.9), base * CF(0, 2.95, 0.25), brown:Lerp(C(0, 0, 0), 0.2), M.Leather)
    local foot = part(m, "Foot", V3(1.5, 1.1, 3.0), base * CF(0, 0.6, -0.55), brown, M.Leather)
    ell(m, "Toe", V3(1.5, 1.1, 1.4), base * CF(0, 0.6, -1.9), brown, M.Leather)
    part(m, "Sole", V3(1.6, 0.25, 3.9), base * CF(0, 0.12, -0.75), sole, M.Leather)
    part(m, "Opening", V3(1.2, 0.05, 1.4), base * CF(0, 2.9, 0.25), C(20, 14, 10), M.SmoothPlastic)
    if fill and fill > 0 then
      for k = 1, math.floor(6 + fill * 10) do
        local rr = Random.new(k * 13 + (sx > 0 and 7 or 0))
        part(m, "Coin", V3(0.12, 0.7, 0.7), base * CF(rr:NextNumber(-0.5, 0.5), 2.9 + fill * rr:NextNumber(0, 0.9), 0.25 + rr:NextNumber(-0.5, 0.5)) * ANG(rr:NextNumber(-1, 1), rr:NextNumber(0, 6), rad(90) + rr:NextNumber(-0.6, 0.6)), C(236, 190, 60), M.Metal, CYLT)
      end
    end
  end
  return m
end

-- ===== the quarry dressing: crane, scaffolds, ladders, cut blocks, carts, tally wall, dust =====
function W.quarry(par)
  local Qm = K.model("Quarry", par)
  local Q = K.O.quarry
  local wood, rope = C(130, 92, 58), C(200, 170, 120)
  local sand = C(222, 186, 140)
  -- cut blocks: stacked and scattered
  local rng = Random.new(31)
  for i = 1, 40 do
    local p = Q + V3(rng:NextNumber(-95, 95), 0, rng:NextNumber(-40, 95))
    local s = V3(rng:NextNumber(3, 7), rng:NextNumber(2.5, 4.5), rng:NextNumber(3, 6))
    local b = part(Qm, "Block", s, CF(p + V3(0, s.Y / 2, 0)) * ANG(0, rng:NextNumber(0, pi), 0), sand:Lerp(C(190, 150, 110), rng:NextNumber(0, 0.6)), M.Sandstone)
    if i % 3 == 0 then part(Qm, "Block", s * 0.8, CF(p + V3(0, s.Y + s.Y * 0.4, 0)) * ANG(0, rng:NextNumber(0, pi), 0), sand, M.Sandstone) end
  end
  -- the A-frame crane with rope and a hanging block
  local cp = Q + V3(-30, 0, 20)
  local top = cp + V3(0, 34, -6)
  cyl(Qm, "CraneLeg", cp + V3(-8, 0, 4), top, 0.8, wood, M.Wood); cyl(Qm, "CraneLeg", cp + V3(8, 0, 4), top, 0.8, wood, M.Wood)
  cyl(Qm, "CraneBack", cp + V3(0, 0, 14), top, 0.7, wood, M.Wood)
  local tip = top + V3(0, 6, -22)
  cyl(Qm, "Jib", top + V3(0, -6, 2), tip, 0.6, wood, M.Wood)
  cyl(Qm, "Rope", tip, tip + V3(0, -26, 0), 0.12, rope, M.Fabric)
  part(Qm, "Hanging", V3(5, 3.5, 4), CF(tip + V3(0, -28, 0)) * ANG(0, 0.3, 0), sand, M.Sandstone)
  part(Qm, "Wheel", V3(1, 12, 12), CF(cp + V3(0, 6, 14)) * ANG(0, rad(90), 0), wood, M.WoodPlanks, CYLT)
  -- scaffolds and ladders against the north benches
  for k = 0, 2 do
    local x = Q.X - 80 + k * 70; local z = Q.Z - 50 - k * 8
    for i = 0, 3 do cyl(Qm, "Pole", V3(x + (i % 2) * 14, 0, z + math.floor(i / 2) * 6), V3(x + (i % 2) * 14, 24 + k * 6, z + math.floor(i / 2) * 6), 0.4, wood, M.Wood) end
    for y = 8, 24, 8 do local pl = part(Qm, "Plank", V3(16, 0.5, 7), CF(x + 7, y, z + 3), wood, M.WoodPlanks); tex(pl, "drift", 3, C(190, 150, 110), {Enum.NormalId.Top}) end
    local l0, l1 = V3(x - 3, 0, z + 9), V3(x - 3, 22, z + 3)
    cyl(Qm, "LadderRail", l0 + V3(-1, 0, 0), l1 + V3(-1, 0, 0), 0.22, wood, M.Wood); cyl(Qm, "LadderRail", l0 + V3(1, 0, 0), l1 + V3(1, 0, 0), 0.22, wood, M.Wood)
    for r = 1, 10 do local q = l0:Lerp(l1, r / 11); cyl(Qm, "Rung", q + V3(-1, 0, 0), q + V3(1, 0, 0), 0.14, wood, M.Wood) end
  end
  -- carts and barrows
  W.prop("Wheelbarrow", Qm, Q + V3(14, 0, 30), 40); W.prop("HayWagon", Qm, Q + V3(55, 0, 70), -20)
  W.prop("Wheelbarrow", Qm, Q + V3(-55, 0, 52), 120)
  for i = 1, 6 do W.prop(({"Crate", "Barrel", "Sacks"})[i % 3 + 1], Qm, Q + V3(-70 + i * 6, 0, 80), i * 50) end
  -- the tally wall: a smooth cut face with a year of chalk marks (groups of five)
  local tw = part(Qm, "TallyFace", V3(26, 14, 1.4), CF(Q + V3(42, 7, -24)), C(214, 180, 136), M.Sandstone)
  Qm:SetAttribute("Tally", tw.Position)
  local chalk = C(250, 248, 240)
  local n = 0
  for row = 0, 7 do for g = 0, 8 do
    if n < 72 then
      local base = Q + V3(42 - 11.5 + g * 2.7, 12 - row * 1.55, -24 + 0.75)
      for s = 0, 3 do part(Qm, "Chalk", V3(0.14, 1.05, 0.05), CF(base + V3(s * 0.36, 0, 0)), chalk, M.SmoothPlastic).CastShadow = false end
      local sl = part(Qm, "Chalk", V3(0.14, 1.7, 0.05), CF(base + V3(0.55, 0, 0.01)) * ANG(0, 0, rad(-60)), chalk, M.SmoothPlastic); sl.CastShadow = false
      n += 1
    end
  end end
  -- hanging dust in the morning light
  local dz = part(Qm, "Dust", V3(180, 30, 120), CF(Q + V3(0, 16, 20)), C(255, 255, 255), M.SmoothPlastic); dz.Transparency = 1
  K.emitter(dz, "Haze", {rate = 18, col = C(255, 228, 190), s0 = 10, s1 = 18, a0 = 0.86, a1 = 0.9, l0 = 8, l1 = 12, v0 = 0.2, v1 = 1, spread = 180, shape = Enum.ParticleEmitterShape.Box, li = 1, le = 0.2})
  K.emitter(dz, "Motes", {rate = 60, col = C(255, 240, 210), s0 = 0.18, s1 = 0.12, a0 = 0.2, a1 = 0.5, l0 = 6, l1 = 10, v0 = 0.1, v1 = 0.6, spread = 180, shape = Enum.ParticleEmitterShape.Box, le = 0.6, li = 0.6})
  return Qm
end

-- ===== build everything (Edit). Run in steps so Studio stays responsive =====
function W.build(step)
  local root = K.root()
  if step == "terrain" then W.purgeTerrain(); W.terrain(); W.quarryTerrain(); return "terrain ok" end
  if step == "town" then
    for _, n in ipairs({"Square", "Castle", "Church", "TownWall", "Booth", "Queue"}) do local o = root:FindFirstChild(n); if o then o:Destroy() end end
    local f = root:FindFirstChild("Flags"); if f then f:Destroy() end
    W.square(root); task.wait(); W.castle(root); task.wait(); W.church(root); task.wait(); W.wall(root); task.wait(); W.booth(root)
    return "town ok"
  end
  if step == "houses" then return W.houses(root) end
  if step == "dressing" then return W.dressing(root) end
  if step == "quarry" then local q = root:FindFirstChild("Quarry"); if q then q:Destroy() end; W.quarry(root); return "quarry ok" end
end
return W
