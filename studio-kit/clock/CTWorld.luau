-- ReplicatedStorage.CTWorld (Claude, 12-12): builds the persistent world of "I FROZE THE WHOLE TOWN" in workspace.CT (Edit).
-- The square (a clock-dial paving round a three-tier fountain), the clock tower on its north side, timber and plaster houses,
-- the blacksmith's open forge (south-west), the king's outdoor soup table (east), market stalls and bunting.
-- Separate sets: the tower interior (spiral stairwell + gear room) at K.O.inside, the castle hall (three portraits) at K.O.hall.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("CTCommon"):Clone())
local W = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local T = workspace.Terrain
local part, ball, cyl, wedge, tex, ell, disc = K.part, K.ball, K.cyl, K.wedge, K.tex, K.ell, K.disc
local CYLT = Enum.PartType.Cylinder
local O = K.O.sq
local TW = K.O.tower
local BANK = workspace:FindFirstChild("Bank")

-- palette
local STONE, STONE2, STONED = C(222, 204, 170), C(206, 186, 150), C(170, 150, 120)     -- honey limestone
local SLATE = C(78, 92, 118)
local GOLD = C(232, 186, 72)
local BLUE = C(34, 70, 150)
local OAK = C(116, 76, 44)
local IRON = C(58, 58, 64)

-- ===== terrain: meadow round the town, rolling hills, a river to the south-east =====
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
  for x = O.X - 2400, O.X + 2400, 1024 do
    for z = O.Z - 2400, O.Z + 3200, 1024 do
      local r = Region3.new(V3(x, -200, z), V3(x + 1024, 500, z + 1024)):ExpandToGrid(4)
      for _, m in ipairs({M.Grass, M.LeafyGrass, M.Ground, M.Mud, M.Rock, M.Slate, M.Sandstone, M.Limestone, M.Water, M.Basalt, M.Cobblestone, M.Pavement}) do T:ReplaceMaterial(r, 4, m, M.Air) end
      task.wait()
    end
  end
end
function W.terrain()
  local x0, z0 = O.X, O.Z
  fill(x0 - 2200, x0 + 2200, z0 - 2200, z0 + 2200, -16, -4, M.Ground)
  fill(x0 - 2200, x0 + 2200, z0 - 2200, z0 + 2200, -4, 0, M.Grass)
  local rng = Random.new(7)
  for i = 0, 17 do
    local cx = x0 + ((i % 2 == 0) and 1 or -1) * rng:NextNumber(360, 1000)
    local cz = z0 + rng:NextNumber(-900, 900)
    local mat = ({M.LeafyGrass, M.Ground, M.LeafyGrass, M.Grass, M.Mud})[rng:NextInteger(1, 5)]
    T:FillBlock(CF(cx, -2, cz) * ANG(0, rad(rng:NextNumber(-25, 25)), 0), V3(rng:NextNumber(120, 260), 4, rng:NextNumber(60, 140)), mat)
    if i % 4 == 0 then task.wait() end
  end
  -- the castle hill to the north-east, rolling hills on the horizon
  T:FillBall(V3(x0 + 330, -150, z0 - 520), 260, M.Grass); T:FillBall(V3(x0 + 330, -158, z0 - 520), 252, M.LeafyGrass)
  local far = {{-1500, -1300, 520}, {-600, -1700, 600}, {500, -1700, 560}, {1500, -1200, 540}, {1900, -200, 480}, {1800, 900, 520}, {900, 1700, 560},
    {-300, 1900, 620}, {-1400, 1500, 560}, {-1950, 400, 520}, {-1900, -600, 500}}
  for _, h in ipairs(far) do T:FillBall(V3(x0 + h[1], -h[3] * 0.62, z0 + h[2]), h[3], M.Grass); T:FillBall(V3(x0 + h[1] * 1.04, -h[3] * 0.7, z0 + h[2] * 1.04), h[3] * 0.9, M.LeafyGrass); task.wait() end
  for i = 0, 34 do local a = i / 34; T:FillBlock(CF(x0 + 380 + sin(a * 5) * 50, -2.5, z0 - 900 + a * 1900), V3(30, 5, 64), M.Water) end
  -- the town sits on cobbled ground just under the paving (no meadow grass poking through the square)
  for x = -260, 220, 120 do for z = -260, 220, 120 do
    T:FillBlock(CF(x0 + x + 60, 4, z0 + z + 60), V3(120, 24, 120), M.Air)
    T:FillBlock(CF(x0 + x + 60, -6.6, z0 + z + 60), V3(120, 8, 120), M.Cobblestone)
  end end
  return "terrain"
end

-- ===== props =====
local BUNT = {C(70, 150, 230), C(255, 255, 250), C(240, 196, 70), C(110, 190, 240), C(255, 255, 250), C(232, 120, 60)}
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
    local fl = wedge(par, "Pennant", V3(0.08, fh, d.Magnitude * 0.82), CFrame.lookAt(mid, mid + d) * CF(0, -fh / 2 - 0.05, 0) * ANG(0, 0, rad(180)), (o.cols or BUNT)[(i + (o.seed or 0)) % #(o.cols or BUNT) + 1], M.Fabric)
    fl.CastShadow = false; fl:SetAttribute("Pennant", true)
  end
end
function W.flag(par, pos, h, col, o)
  o = o or {}
  local m = K.model("Flag", par)
  part(m, "Pole", V3(0.5, h, 0.5), CF(pos + V3(0, h / 2, 0)), o.poleCol or C(120, 88, 58), M.Wood)
  ball(m, "Finial", 0.9, pos + V3(0, h + 0.35, 0), GOLD, M.Metal)
  local fw, fh = o.w or 7, o.fh or 4.2
  local yaw = o.yaw or 0
  local base = CF(pos + V3(0, h - 0.3, 0)) * ANG(0, rad(yaw), 0)
  local cf = base * ANG(-rad(52), 0, 0)
  for i = 1, 4 do
    local wav = rad(8) * sin(i * 1.7 + pos.X)
    cf = cf * ANG(0, wav, 0)
    local s = part(m, "Cloth" .. i, V3(0.12, fh, fw / 4 + 0.05), cf * CF(0, -fh / 2, -fw / 8), (o.stripe and i % 2 == 0) and o.stripe or col, M.Fabric); s.CastShadow = false
    cf = cf * CF(0, 0, -fw / 4)
  end
  return m
end
function W.tree(par, pos, s, kind, seed)
  s = s or 1
  local rng = Random.new(seed or math.floor(pos.X * 7 + pos.Z * 3))
  local m = K.model("Tree", par)
  if kind == "pine" then
    part(m, "Trunk", V3(1.2, 10, 1.2) * s, CF(pos + V3(0, 5 * s, 0)), C(92, 64, 44), M.Wood)
    for i = 0, 4 do local w = (9 - i * 1.6) * s; part(m, "Bough", V3(w, 3.2 * s, w), CF(pos + V3(0, (5 + i * 3) * s, 0)) * ANG(0, rad(i * 37), 0), C(40, 92, 56):Lerp(C(70, 120, 66), i * 0.12), M.Grass) end
  else
    part(m, "Trunk", V3(1.4, 8, 1.4) * s, CF(pos + V3(0, 4 * s, 0)) * ANG(0, 0, rad(rng:NextNumber(-4, 4))), C(100, 72, 50), M.Wood)
    for i = 1, 6 do
      local off = V3(rng:NextNumber(-2.8, 2.8), rng:NextNumber(7.5, 11.5), rng:NextNumber(-2.8, 2.8)) * s
      ball(m, "Crown", rng:NextNumber(5.5, 7.5) * s, pos + off, C(70, 136, 62):Lerp(C(130, 170, 74), rng:NextNumber(0, 0.6)), M.LeafyGrass)
    end
  end
  return m
end
function W.lamp(par, pos, h)
  h = h or 10
  local m = K.model("Lamp", par)
  part(m, "LampPost", V3(0.6, h, 0.6), CF(pos + V3(0, h / 2, 0)), C(38, 40, 48), M.Metal)
  part(m, "LampArm", V3(2.2, 0.3, 0.3), CF(pos + V3(0.9, h - 0.4, 0)), C(38, 40, 48), M.Metal)
  local g = part(m, "Lamp", V3(1, 1.4, 1), CF(pos + V3(1.8, h - 1.2, 0)), C(255, 224, 160), M.Glass); g.Transparency = 0.2
  part(m, "LampCap", V3(1.3, 0.4, 1.3), CF(pos + V3(1.8, h - 0.35, 0)), C(38, 40, 48), M.Metal)
  return m
end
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
-- world text (engraved / painted): a SurfaceGui on a thin invisible part
function W.label(par, name, cf, w, h, text, col, font, face)
  local p = part(par, name, V3(w, h, 0.05), cf, C(255, 255, 255), M.SmoothPlastic); p.Transparency = 1; p.CastShadow = false
  local g = Instance.new("SurfaceGui"); g.Face = face or Enum.NormalId.Back; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 40; g.LightInfluence = 1; g.Parent = p
  local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Text = text; t.TextScaled = true; t.TextColor3 = col
  t.FontFace = font or Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold); t.Parent = g
  return p
end

-- whitewashed / plaster house with a tiled roof, shutters, flower boxes; cf0 = ground centre of the front wall, front faces +Z of cf0
local WALLS = {C(250, 244, 230), C(248, 236, 210), C(240, 226, 214), C(232, 238, 244), C(246, 240, 222), C(238, 218, 186), C(226, 236, 226)}
local SHUT = {C(46, 110, 176), C(52, 140, 150), C(60, 96, 170), C(216, 150, 40), C(90, 130, 70), C(70, 120, 190)}
local ROOFS = {C(184, 92, 60), C(170, 82, 56), C(84, 98, 128), C(70, 88, 120), C(150, 74, 60), C(96, 108, 134)}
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
  if rng:NextNumber() < 0.6 then
    for i = -1, 1, 2 do part(m, "Beam", V3(0.6, h, 0.4), cf0 * CF(i * (w / 2 - 0.2), h / 2, d / 2 + 0.15), C(92, 58, 36), M.Wood) end
    for f = 1, math.floor(h / 7) - 0 do part(m, "BeamH", V3(w, 0.6, 0.4), cf0 * CF(0, f * 7 + 0.4, d / 2 + 0.15), C(92, 58, 36), M.Wood) end
  end
  local pitch = rad(rng:NextNumber(32, 42))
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
  part(m, "Chimney", V3(2.2, 6, 2.2), cf0 * CF(chx, h + rh + 1.2, -d / 5), C(150, 110, 90), M.Brick)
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
      if rng:NextNumber() < 0.65 then
        part(m, "Planter", V3(2.8, 0.7, 0.8), cf0 * CF(x, y - 1.35, d / 2 + 0.6), C(150, 90, 60), M.Wood)
        for k = -2, 2 do ball(m, "Bloom", 0.6, (cf0 * CF(x + k * 0.55, y - 0.85, d / 2 + 0.6)).Position, ({C(240, 70, 90), C(255, 170, 200), C(250, 220, 80), C(250, 120, 60), C(120, 160, 240)})[(k + seed) % 5 + 1], M.SmoothPlastic) end
      end
    end
  end end
  -- a shop awning on some ground floors
  if rng:NextNumber() < 0.4 then
    local ac = ({C(60, 130, 200), C(240, 196, 70), C(220, 90, 70), C(70, 150, 110)})[rng:NextInteger(1, 4)]
    for i = 0, math.floor(w / 1.6) - 1 do
      wedge(m, "Awning", V3(1.6, 1.6, 3.2), cf0 * CF(-w / 2 + 0.8 + i * 1.6, 7.2, d / 2 + 1.6) * ANG(0, pi, 0), (i % 2 == 0) and ac or C(250, 248, 240), M.Fabric)
    end
  end
  return m
end

-- ===== the square: a clock-dial paving (12 numeral stones round a dark ring), the fountain at the centre =====
local ROMAN = {"XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"}
function W.square(par)
  local S = K.model("Square", par)
  local slab = part(S, "Paving", V3(176, 1, 156), CF(O + V3(0, -0.4, 4)), C(182, 170, 152), M.Cobblestone)
  tex(slab, "quay", 13, C(222, 210, 192), {Enum.NormalId.Top})
  for _, e in ipairs({{V3(0, 0, -74), V3(176, 1.02, 3)}, {V3(0, 0, 82), V3(176, 1.02, 3)}, {V3(-88, 0, 4), V3(3, 1.02, 156)}, {V3(88, 0, 4), V3(3, 1.02, 156)}}) do
    local b = part(S, "Kerb", e[2], CF(O + e[1] + V3(0, -0.38, 0)), C(150, 140, 128), M.Slate); tex(b, "quay", 3, C(200, 190, 176), {Enum.NormalId.Top})
  end
  -- the dial: an outer ring of blue-grey setts, 12 numeral stones, an inner ring, hour lines
  local dial = disc(S, "DialRing", O + V3(0, 0.12, 0), 72, 0.3, C(112, 124, 146), M.Slate); tex(dial, "quay", 4, C(170, 182, 204), {Enum.NormalId.Right, Enum.NormalId.Left})
  local dial2 = disc(S, "DialField", O + V3(0, 0.14, 0), 66, 0.32, C(196, 186, 168), M.Cobblestone); tex(dial2, "quay", 5, C(236, 226, 208), {Enum.NormalId.Right, Enum.NormalId.Left})
  local dial3 = disc(S, "DialInner", O + V3(0, 0.16, 0), 30, 0.34, C(120, 132, 154), M.Slate); tex(dial3, "quay", 3, C(170, 182, 204), {Enum.NormalId.Right, Enum.NormalId.Left})
  local dial4 = disc(S, "DialHub", O + V3(0, 0.18, 0), 26, 0.36, C(204, 194, 176), M.Cobblestone); tex(dial4, "quay", 4, C(236, 226, 208), {Enum.NormalId.Right, Enum.NormalId.Left})
  for i = 0, 11 do
    local a = rad(i * 30)
    local dir = V3(sin(a), 0, -cos(a))          -- XII points north (toward the tower)
    local p = O + dir * 30.5
    local st = part(S, "NumeralStone", V3(6.4, 0.5, 4.2), CFrame.lookAt(p + V3(0, 0.2, 0), p + V3(0, 0.2, 0) + dir), C(226, 216, 196), M.Marble)
    tex(st, "quay", 3, C(250, 244, 232), {Enum.NormalId.Top})
    local lab = W.label(S, "Numeral", CFrame.lookAt(p + V3(0, 0.47, 0), p + V3(0, 0.47, 0) + dir) * ANG(rad(90), 0, 0), 5.6, 3.4, ROMAN[i + 1], C(46, 64, 110), nil, Enum.NormalId.Front)
    for _, r in ipairs({17, 24}) do
      local q = O + dir * r
      part(S, "HourLine", V3(0.9, 0.42, 5), CFrame.lookAt(q + V3(0, 0.05, 0), q + V3(0, 0.05, 0) + dir), C(120, 132, 154), M.Slate)
    end
  end
  -- streets out of the square
  local rd = part(S, "RoadS", V3(18, 1, 60), CF(O + V3(0, -0.42, 112)), C(170, 158, 142), M.Cobblestone); tex(rd, "quay", 6, C(216, 204, 188), {Enum.NormalId.Top})
  for _, sx in ipairs({-1, 1}) do
    local ln = part(S, "Lane", V3(80, 1, 12), CF(O + V3(sx * 128, -0.42, 30)), C(170, 158, 142), M.Cobblestone); tex(ln, "quay", 6, C(216, 204, 188), {Enum.NormalId.Top})
  end
  return S
end

-- ===== the fountain: three carved tiers (water parts are FX, built by CTFX) =====
W.FOUNT = {base = 22, mid = 11, top = 5.4, yBase = 2.6, yMid = 7.4, yTop = 11.4, yFin = 14.6}
function W.fountain(par)
  local F = K.model("Fountain", par)
  local P = W.FOUNT
  local st, st2 = C(232, 226, 214), C(206, 198, 186)
  -- base basin: an octagon of carved kerb blocks
  for i = 0, 7 do
    local a = rad(i * 45 + 22.5)
    local r = P.base / 2
    local p = O + V3(cos(a) * r * 0.924, 1.3, sin(a) * r * 0.924)
    local b = part(F, "BasinWall", V3(1.6, 2.6, r * 0.82), CFrame.lookAt(p, O + V3(0, 1.3, 0)) * ANG(0, rad(90), 0), st, M.Marble)
    tex(b, "quay", 3, C(250, 246, 238))
    local cap = part(F, "BasinCap", V3(2.4, 0.5, r * 0.86), CFrame.lookAt(p + V3(0, 1.5, 0), O + V3(0, 2.8, 0)) * ANG(0, rad(90), 0), st2, M.Marble)
    local pp = O + V3(cos(rad(i * 45)) * r, 1.5, sin(rad(i * 45)) * r)
    part(F, "BasinPost", V3(2.2, 3.4, 2.2), CF(pp) * ANG(0, rad(-i * 45), 0), st2, M.Marble)
    ball(F, "PostBall", 1.4, pp + V3(0, 2.3, 0), GOLD, M.Metal)
  end
  disc(F, "BasinFloor", O + V3(0, 0.4, 0), P.base - 1, 0.6, C(120, 150, 160), M.Slate)
  -- the pillar and the middle bowl
  local col = part(F, "Stem", V3(P.yMid - 0.4, 3.2, 3.2), CF(O + V3(0, (P.yMid - 0.4) / 2, 0)) * ANG(0, 0, rad(90)), st, M.Marble, CYLT)
  for i = 0, 3 do part(F, "StemFin", V3(0.8, 4.2, 2.4), CF(O + V3(0, 3, 0)) * ANG(0, rad(i * 90 + 45), 0) * CF(0, 0, 1.6), st2, M.Marble) end
  local mb = ell(F, "MidBowl", V3(P.mid, 2.8, P.mid), CF(O + V3(0, P.yMid - 0.7, 0)), st, M.Marble)
  disc(F, "MidRim", O + V3(0, P.yMid + 0.25, 0), P.mid + 0.4, 0.5, st2, M.Marble)
  local stem2 = part(F, "Stem2", V3(P.yTop - P.yMid, 1.8, 1.8), CF(O + V3(0, (P.yTop + P.yMid) / 2, 0)) * ANG(0, 0, rad(90)), st, M.Marble, CYLT)
  local tb = ell(F, "TopBowl", V3(P.top, 1.8, P.top), CF(O + V3(0, P.yTop - 0.45, 0)), st, M.Marble)
  disc(F, "TopRim", O + V3(0, P.yTop + 0.18, 0), P.top + 0.3, 0.36, st2, M.Marble)
  -- the finial: a little gilded clock-bell with four lion spouts
  part(F, "FinialStem", V3(2.6, 0.9, 0.9), CF(O + V3(0, P.yTop + 1.3, 0)) * ANG(0, 0, rad(90)), GOLD, M.Metal, CYLT)
  ball(F, "FinialBell", 1.9, O + V3(0, P.yTop + 2.6, 0), GOLD, M.Metal)
  ball(F, "FinialTop", 0.7, O + V3(0, P.yTop + 3.7, 0), GOLD, M.Metal)
  for i = 0, 3 do
    local a = rad(i * 90)
    local sp = O + V3(cos(a) * 1.0, P.yTop + 2.1, sin(a) * 1.0)
    part(F, "Spout", V3(0.4, 0.4, 1.1), CFrame.lookAt(sp, sp + V3(cos(a), -0.3, sin(a))), GOLD, M.Metal)
  end
  -- coins glinting in the basin
  local rng = Random.new(4)
  for i = 1, 24 do local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(3, P.base / 2 - 1.5); part(F, "WishCoin", V3(0.08, 0.5, 0.5), CF(O + V3(cos(a) * r, 0.75, sin(a) * r)) * ANG(0, 0, rad(90)) * ANG(rng:NextNumber(-0.3, 0.3), 0, 0), GOLD, M.Metal, CYLT) end
  return F
end

-- ===== the clock tower =====
-- returns the clock-face centre CF (facing out of the south face) for the hands
local function clockFace(par, cf, r, name)
  local F = K.model(name or "ClockFace", par)
  -- cf: centre, LookVector = out of the wall. out(z) = z studs in front of the wall plane.
  local function out(z) return cf * CF(0, 0, -z) end
  local DIAL, DIAL2, DIAL3 = C(22, 46, 116), C(30, 62, 146), C(40, 80, 170)
  part(F, "Dial", V3(0.6, r * 2, r * 2), out(0) * ANG(0, rad(90), 0), DIAL, M.SmoothPlastic, CYLT)
  part(F, "DialField", V3(0.05, r * 1.25, r * 1.25), out(0.31) * ANG(0, rad(90), 0), DIAL2, M.SmoothPlastic, CYLT)
  part(F, "DialHeart", V3(0.05, r * 0.5, r * 0.5), out(0.32) * ANG(0, rad(90), 0), DIAL3, M.SmoothPlastic, CYLT)
  -- a gilt sunburst round the hub and painted stars on the blue
  for k = 0, 15 do part(F, "Ray", V3(0.22, r * 0.2, 0.05), out(0.33) * ANG(0, 0, rad(k * 22.5)) * CF(0, r * 0.2, 0), C(232, 190, 96), M.Metal) end
  local rng = Random.new(12)
  for i = 1, 22 do local a = rng:NextNumber(0, 2 * pi); local rr = rng:NextNumber(r * 0.34, r * 0.58); local s = rng:NextNumber(0.25, 0.42)
    part(F, "Star", V3(s, s, 0.05), out(0.33) * CF(cos(a) * rr, sin(a) * rr, 0) * ANG(0, 0, rad(45)), C(236, 206, 120), M.Metal) end
  -- the gold chapter ring and the gilded rim; a carved stone surround behind
  local ring = Instance.new("Model"); ring.Name = "Rim"; ring.Parent = F
  K.ring(ring, "RimSeg", out(0.3) * ANG(rad(90), 0, 0), r + 0.15, 1.0, GOLD, M.Metal, 56)
  K.ring(ring, "ChapterSeg", out(0.34) * ANG(rad(90), 0, 0), r * 0.64, 0.32, GOLD, M.Metal, 48)
  K.ring(ring, "InnerSeg", out(0.34) * ANG(rad(90), 0, 0), r * 0.96, 0.22, GOLD, M.Metal, 56)
  K.ring(ring, "OuterSeg", out(0.05) * ANG(rad(90), 0, 0), r + 1.5, 1.8, C(232, 214, 182), M.Limestone, 56)
  -- numerals and minute marks (clockwise as you look at the face)
  for i = 0, 59 do
    local a = rad(i * 6)
    local d = V3(-sin(a), cos(a), 0)
    local big = (i % 5 == 0)
    part(F, big and "HourMark" or "MinMark", V3(big and 0.55 or 0.2, big and 1.1 or 0.5, 0.08), out(0.35) * CF(d * (r - 0.55)) * ANG(0, 0, a), GOLD, M.Metal)
    if big then
      local h = i / 5
      local lab = W.label(F, "Numeral", out(0.37) * CF(d * (r * 0.79)), 4.6, 3.0, ROMAN[h + 1], C(255, 214, 96), Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Heavy), Enum.NormalId.Front)
      local tl = lab:FindFirstChildOfClass("SurfaceGui"):FindFirstChildOfClass("TextLabel"); tl.TextStrokeColor3 = C(60, 36, 12); tl.TextStrokeTransparency = 0.35
    end
  end
  -- hub and the two hands (both at XII): dark iron under gold so they read from the square
  local function hand(name, len, w, z)
    local h = K.model(name, F)
    local base = out(z)
    part(h, "ShaftBack", V3(w * 1.5, len * 0.96, 0.12), base * CF(0, len * 0.48, 0.08), C(30, 28, 34), M.Metal)
    part(h, "Shaft", V3(w, len, 0.16), base * CF(0, len / 2, 0), GOLD, M.Metal)
    part(h, "SpadeBack", V3(w * 3.4, w * 3.4, 0.12), base * CF(0, len * 0.8, 0.08) * ANG(0, 0, rad(45)), C(30, 28, 34), M.Metal)
    part(h, "Spade", V3(w * 2.8, w * 2.8, 0.18), base * CF(0, len * 0.8, 0) * ANG(0, 0, rad(45)), GOLD, M.Metal)
    part(h, "Tip", V3(w * 0.55, len * 0.16, 0.16), base * CF(0, len * 1.04, 0), GOLD, M.Metal)
    for k = 0, 9 do local a = rad(k * 36); part(h, "Scroll", V3(w * 0.45, w * 0.7, 0.16), base * CF(cos(a) * w * 1.3, len * 0.42 + sin(a) * w * 1.3, 0) * ANG(0, 0, a), GOLD, M.Metal) end
    part(h, "Tail", V3(w * 1.2, len * 0.22, 0.16), base * CF(0, -len * 0.11, 0), GOLD, M.Metal)
    part(h, "TailDisc", V3(0.18, w * 2.6, w * 2.6), base * CF(0, -len * 0.24, 0) * ANG(0, rad(90), 0), GOLD, M.Metal, CYLT)
    h:SetAttribute("Z", z); h.WorldPivot = base
    return h
  end
  hand("HourHand", r * 0.52, 0.75, 0.55)
  hand("MinuteHand", r * 0.8, 0.55, 0.8)
  part(F, "Hub", V3(0.5, 1.8, 1.8), out(1.05) * ANG(0, rad(90), 0), GOLD, M.Metal, CYLT)
  ball(F, "HubCap", 0.9, (out(1.3)).Position, C(255, 220, 120), M.Metal)
  F:SetAttribute("Centre", cf.Position); F:SetAttribute("Normal", cf.LookVector); F:SetAttribute("R", r)
  return F
end
W.clockFace = clockFace
-- rotate a clock's hands: minuteDeg / hourDeg clockwise from XII
function W.setHands(face, minuteDeg, hourDeg)
  if not face then return end
  local c, n = face:GetAttribute("Centre"), face:GetAttribute("Normal")
  local base = CFrame.lookAt(c, c + n)
  for _, pair in ipairs({{"MinuteHand", minuteDeg or 0}, {"HourHand", hourDeg or 0}}) do
    local h = face:FindFirstChild(pair[1])
    if h then h:PivotTo(base * CF(0, 0, -(h:GetAttribute("Z") or 0.6)) * ANG(0, 0, rad(pair[2]))) end
  end
end

function W.tower(par)
  local Tw = K.model("ClockTower", par)
  local c = TW
  local HONEY = C(236, 206, 158)
  local function blockT(name, size, pos, col, mat, tk)
    local p = part(Tw, name, size, CF(pos), col or STONE, mat or M.Limestone)
    tex(p, tk or "quay", 4, col and col:Lerp(HONEY, 0.5) or HONEY)
    return p
  end
  local TRIM = C(226, 204, 166)
  local function trim(name, size, cf0, col)
    local p = part(Tw, name, size, cf0, col or TRIM, M.Limestone)
    tex(p, "quay", 2.5, C(246, 228, 196))
    return p
  end
  -- plinth (rusticated) and the steps up to the door
  blockT("Plinth", V3(36, 1.2, 36), c + V3(0, 0.6, 0), STONED, M.Slate)
  blockT("BaseBand", V3(31.4, 4.8, 31.4), c + V3(0, 3.6, 0), STONED, M.Slate)
  -- shaft with string courses and corner quoins
  blockT("Shaft", V3(30, 68.8, 30), c + V3(0, 35.6, 0))
  for y = 22, 66, 16 do trim("Course", V3(31.4, 1.3, 31.4), CF(c + V3(0, y, 0))); part(Tw, "CourseShadow", V3(31.0, 0.4, 31.0), CF(c + V3(0, y - 0.85, 0)), C(150, 126, 96), M.Limestone) end
  -- depth: two pilaster strips on every face of the shaft (three bays), stepped corner buttresses at the base
  for _, f in ipairs({V3(0, 0, 1), V3(1, 0, 0), V3(-1, 0, 0), V3(0, 0, -1)}) do
    local side = f:Cross(V3(0, 1, 0))
    for _, k in ipairs({-1, 1}) do
      local p = c + f * 15.5 + side * k * 6.5 + V3(0, 38, 0)
      trim("Pilaster", V3(2.2, 60, 1.0), CFrame.lookAt(p, p + f), C(222, 198, 158))
    end
    -- a carved shield with the golden key and crown above every face's lowest course (the king's arms)
    local sp = c + f * 15.9 + V3(0, 28.5, 0)
    local sh = trim("Shield", V3(4.6, 5.6, 0.8), CFrame.lookAt(sp, sp + f), C(214, 188, 150))
    local skf = CFrame.lookAt(sp + f * 0.5, sp + f * 2)
    part(Tw, "ShieldField", V3(3.8, 4.6, 0.1), skf, C(40, 70, 140), M.SmoothPlastic)
    part(Tw, "ShieldKey", V3(0.45, 3.0, 0.12), skf * CF(0, -0.3, -0.05), GOLD, M.Metal)
    K.ring(Tw, "ShieldBow", skf * CF(0, 1.45, -0.05) * ANG(rad(90), 0, 0), 0.65, 0.3, GOLD, M.Metal, 14)
    part(Tw, "ShieldBit", V3(0.9, 0.4, 0.12), skf * CF(0.45, -1.6, -0.05), GOLD, M.Metal)
    part(Tw, "ShieldCrown", V3(1.6, 0.5, 0.12), skf * CF(0, 2.3, -0.05), GOLD, M.Metal)
  end
  for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
    for k = 0, 2 do
      local w = 5.2 - k * 1.2
      local h = 8 - k * 1.5
      local y = 1.2 + k * 7 + h / 2
      trim("Buttress", V3(w, h, w), CF(c + V3(sx * (15.8 + (2 - k) * 0.6), y, sz * (15.8 + (2 - k) * 0.6))), C(214, 190, 150))
    end
  end end
  for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
    for k = 0, 16 do
      local y = 3.2 + k * 4
      local big = k % 2 == 0
      local q = trim("Quoin", V3(big and 4.4 or 2.6, 3.8, big and 2.6 or 4.4), CF(c + V3(sx * (15 - (big and 1.9 or 1) + 0.6), y, sz * (15 - (big and 1 or 1.9) + 0.6))))
    end
  end end
  -- slit windows up the shaft (all four faces)
  for _, f in ipairs({{V3(0, 0, 1), 0}, {V3(1, 0, 0), 90}, {V3(-1, 0, 0), -90}, {V3(0, 0, -1), 180}}) do
    for _, y in ipairs({30, 46, 60}) do
      local p = c + f[1] * 15.1 + V3(0, y, 0)
      local w = part(Tw, "Slit", V3(1.6, 5, 0.4), CFrame.lookAt(p, p + f[1]), C(36, 30, 28), M.Slate)
      trim("SlitArch", V3(2.8, 0.9, 0.7), CFrame.lookAt(p + V3(0, 2.9, 0), p + V3(0, 2.9, 0) + f[1]))
      trim("SlitSill", V3(2.8, 0.5, 0.8), CFrame.lookAt(p + V3(0, -2.7, 0), p + V3(0, -2.7, 0) + f[1]))
    end
  end
  -- the wide oak door (arched), iron studs and bands, a lantern each side
  local D = K.model("OakDoor", Tw)
  local dz = c.Z + 15.2
  trim("DoorArch", V3(14.4, 2.4, 1.6), CF(c.X, 14.4, dz + 0.3))
  trim("DoorHood", V3(16, 0.9, 2.4), CF(c.X, 16.0, dz + 0.6))
  for _, sx in ipairs({-1, 1}) do trim("DoorJamb", V3(2.2, 13.4, 1.6), CF(c.X + sx * 6.3, 7.9, dz + 0.3)) end
  local leafCol = OAK
  for _, sx in ipairs({-1, 1}) do
    local lf = part(D, "DoorLeaf", V3(5.2, 12, 0.8), CF(c.X + sx * 2.65, 7.2, dz + 0.1), leafCol, M.WoodPlanks)
    tex(lf, "drift", 3, C(196, 150, 110), {Enum.NormalId.Front, Enum.NormalId.Back})
    for j = 0, 2 do part(D, "Band", V3(5.2, 0.6, 0.95), CF(c.X + sx * 2.65, 3.2 + j * 4, dz + 0.15), IRON, M.Metal) end
    for j = 0, 2 do for q = -1, 1 do ball(D, "Stud", 0.45, V3(c.X + sx * 2.65 + q * 1.6, 3.2 + j * 4, dz + 0.65), C(40, 40, 44), M.Metal) end end
    ball(D, "RingPull", 1.0, V3(c.X + sx * 0.9, 7.2, dz + 0.75), C(40, 40, 44), M.Metal)
  end
  part(D, "DoorTop", V3(10.4, 1.5, 0.8), CF(c.X, 13.9, dz + 0.1), leafCol, M.WoodPlanks)
  for _, sx in ipairs({-1, 1}) do
    part(D, "LanternArm", V3(0.3, 0.3, 1.6), CF(c.X + sx * 8.4, 10.6, dz + 0.9), IRON, M.Metal)
    local lp = part(D, "Lantern", V3(1.1, 1.6, 1.1), CF(c.X + sx * 8.4, 9.8, dz + 1.6), C(255, 220, 150), M.Glass); lp.Transparency = 0.25
  end
  -- the iron gear door (east of the oak door): a riveted iron plate with a big gear emblem
  local G = K.model("GearDoor", Tw)
  local gx = c.X + 10.5
  trim("GearFrame", V3(6.6, 9.6, 1.0), CF(gx, 5.9, dz + 0.25))
  local plate = part(G, "GearPlate", V3(5.2, 8.2, 0.6), CF(gx, 5.9, dz + 0.55), C(70, 72, 80), M.DiamondPlate)
  for k = 0, 11 do local a = rad(k * 30); part(G, "Tooth", V3(0.7, 0.7, 0.4), CF(gx + sin(a) * 2.0, 6.8 + cos(a) * 2.0, dz + 0.95) * ANG(0, 0, -a), C(96, 98, 106), M.Metal) end
  part(G, "GearDisc", V3(0.4, 3.6, 3.6), CF(gx, 6.8, dz + 0.9) * ANG(0, rad(90), 0), C(96, 98, 106), M.Metal, CYLT)
  part(G, "GearHub", V3(0.5, 1.2, 1.2), CF(gx, 6.8, dz + 1.1) * ANG(0, rad(90), 0), C(40, 40, 44), M.Metal, CYLT)
  for k = 0, 5 do ball(G, "Rivet", 0.35, V3(gx - 2.2 + (k % 2) * 4.4, 2.6 + math.floor(k / 2) * 3.2, dz + 0.9), C(40, 40, 44), M.Metal) end
  G:SetAttribute("Hit", V3(gx, 6.8, dz + 1.2))
  -- the clock stage: wider, with corbels and a balustrade
  blockT("ClockStage", V3(34, 36, 34), c + V3(0, 88, 0))
  for i = -3, 3 do for _, f in ipairs({{V3(0, 0, 1), V3(1, 0, 0)}, {V3(1, 0, 0), V3(0, 0, 1)}, {V3(-1, 0, 0), V3(0, 0, 1)}, {V3(0, 0, -1), V3(1, 0, 0)}}) do
    local p = c + f[1] * 15.6 + f[2] * (i * 4.4) + V3(0, 68.6, 0)
    wedge(Tw, "Corbel", V3(1.6, 2.6, 2.2), CFrame.lookAt(p, p - f[1]) * ANG(0, 0, pi), C(214, 190, 150), M.Limestone)
  end end
  trim("StageCourseLo", V3(35.6, 1.6, 35.6), CF(c + V3(0, 70.4, 0)))
  trim("StageCourseHi", V3(36.4, 2.2, 36.4), CF(c + V3(0, 106.3, 0)))
  trim("StageCornice", V3(37.4, 1.0, 37.4), CF(c + V3(0, 107.6, 0)))
  part(Tw, "FriezeBand", V3(34.3, 2.4, 34.3), CF(c + V3(0, 103.6, 0)), C(40, 70, 140), M.SmoothPlastic)
  for _, f in ipairs({V3(0, 0, 1), V3(1, 0, 0), V3(-1, 0, 0), V3(0, 0, -1)}) do
    local side = f:Cross(V3(0, 1, 0))
    for k = -7, 7 do ball(Tw, "FriezeStud", 0.7, c + f * 17.2 + side * k * 2.2 + V3(0, 103.6, 0), GOLD, M.Metal) end
  end
  -- clock faces on all four sides (the south face is the hero face)
  local faces = K.folder("Clocks", Tw)
  for _, f in ipairs({{V3(0, 0, 1), "ClockS"}, {V3(1, 0, 0), "ClockE"}, {V3(-1, 0, 0), "ClockW"}, {V3(0, 0, -1), "ClockN"}}) do
    local cc = c + f[1] * 17.25 + V3(0, 88, 0)
    clockFace(faces, CFrame.lookAt(cc, cc + f[1]), 13, f[2])
    -- carved surround
    for _, sx in ipairs({-1, 1}) do
      local p = cc + f[1] * 0.3 + (f[1]:Cross(V3(0, 1, 0))) * sx * 15.2
      trim("ClockPilaster", V3(2.4, 34, 1.4), CFrame.lookAt(p, p + f[1]))
    end
  end
  -- the bird's nest wedged in the south hands (twigs, a straw cup, two eggs)
  local N = K.model("Nest", faces.ClockS)
  local nc = c + V3(0, 88 + 9.4, 17.25 + 2.0)
  local rng = Random.new(8)
  local TW = {C(122, 88, 54), C(104, 74, 46), C(140, 104, 64), C(96, 70, 44)}
  for layer = 0, 3 do
    local r0 = 1.05 + layer * 0.28
    for k = 1, 16 do
      local a = (k / 16) * 2 * pi + layer * 0.4
      local p = nc + V3(cos(a) * r0, -0.55 + layer * 0.3, sin(a) * r0 * 0.8)
      local tw = part(N, "Twig", V3(0.16, 0.16, rng:NextNumber(0.9, 1.6)), CFrame.lookAt(p, p + V3(-sin(a), rng:NextNumber(-0.25, 0.25), cos(a))), TW[rng:NextInteger(1, 4)], M.Wood)
    end
  end
  disc(N, "NestFloor", nc + V3(0, -0.6, 0), 2.4, 0.3, C(86, 62, 40), M.Grass)
  for i = 1, 14 do local a = rng:NextNumber(0, 2 * pi); local p = nc + V3(cos(a) * 1.7, rng:NextNumber(-0.5, 0.4), sin(a) * 1.3)
    part(N, "Straw", V3(0.08, 0.08, rng:NextNumber(1.2, 2.4)), CFrame.lookAt(p, p + V3(cos(a), rng:NextNumber(-0.6, 0.1), sin(a))), C(200, 170, 110), M.Fabric) end
  ell(N, "Egg", V3(0.55, 0.7, 0.55), CF(nc + V3(-0.35, -0.15, 0.1)), C(196, 226, 236), M.SmoothPlastic)
  ell(N, "Egg", V3(0.55, 0.7, 0.55), CF(nc + V3(0.3, -0.18, -0.15)) * ANG(0, 0, 0.3), C(196, 226, 236), M.SmoothPlastic)
  part(N, "Feather", V3(0.05, 0.25, 0.9), CF(nc + V3(1.4, 0.2, 0.6)) * ANG(0.3, 0.6, 0.2), C(236, 236, 240), M.SmoothPlastic)
  -- cobwebs across the lower numerals (thin pale strands)
  local CW = K.model("Cobwebs", faces.ClockS)
  local cfc = c + V3(0, 88, 17.25 + 0.5)
  for _, spot in ipairs({{-7.5, -6}, {7, -7}, {-9.5, 3}}) do
    local ctr = cfc + V3(spot[1], spot[2], 0)
    for k = 0, 7 do local a = rad(k * 45); local s = part(CW, "Strand", V3(0.05, 3.4, 0.05), CF(ctr + V3(cos(a) * 1.7, sin(a) * 1.7, 0)) * ANG(0, 0, a + pi / 2), C(240, 240, 240), M.SmoothPlastic); s.Transparency = 0.45; s.CastShadow = false end
    for _, rr in ipairs({0.9, 1.8, 2.7}) do
      for k = 0, 7 do local a = rad(k * 45 + 22.5); local s = part(CW, "Strand", V3(0.04, rr * 0.8, 0.04), CF(ctr + V3(cos(a) * rr, sin(a) * rr, 0)) * ANG(0, 0, a), C(240, 240, 240), M.SmoothPlastic); s.Transparency = 0.5; s.CastShadow = false end
    end
  end
  -- the belfry: arched openings, a bronze bell
  local bc = c + V3(0, 118, 0)
  for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
    blockT("BelfryPier", V3(6, 22, 6), bc + V3(sx * 11, 0, sz * 11), STONE)
    local pin = c + V3(sx * 13.5, 131, sz * 13.5)
    part(Tw, "Pinnacle", V3(3, 6, 3), CF(pin + V3(0, 3, 0)), C(214, 190, 150), M.Limestone)
    local cone = wedge(Tw, "PinnacleTop", V3(3, 4, 1.5), CF(pin + V3(0, 8, 0.75)), SLATE, M.Slate)
    wedge(Tw, "PinnacleTop", V3(3, 4, 1.5), CF(pin + V3(0, 8, -0.75)) * ANG(0, pi, 0), SLATE, M.Slate)
    ball(Tw, "PinnacleBall", 1.0, pin + V3(0, 10.4, 0), GOLD, M.Metal)
  end end
  for _, f in ipairs({V3(0, 0, 1), V3(1, 0, 0), V3(-1, 0, 0), V3(0, 0, -1)}) do
    local side = f:Cross(V3(0, 1, 0))
    local p = bc + f * 13 + V3(0, 9, 0)
    part(Tw, "BelfryLintel", V3(16, 4, 3), CFrame.lookAt(p, p + f), STONE, M.Limestone)
    part(Tw, "BelfrySill", V3(16, 1.4, 3.4), CFrame.lookAt(bc + f * 13 + V3(0, -10.4, 0), bc + f * 13 + V3(0, -10.4, 0) + f), C(214, 190, 150), M.Limestone)
    part(Tw, "Louver", V3(10, 0.4, 2), CFrame.lookAt(bc + f * 12.4 + V3(0, -6, 0), bc + f * 12.4 + V3(0, -6, 0) + f) * ANG(rad(-25), 0, 0), C(90, 64, 44), M.Wood)
  end
  part(Tw, "BelfryFloor", V3(28, 1.4, 28), CF(bc + V3(0, -10.6, 0)), C(214, 190, 150), M.Limestone)
  part(Tw, "BelfryCeil", V3(29, 3, 29), CF(bc + V3(0, 12.5, 0)), STONE, M.Limestone)
  local bell = ell(Tw, "Bell", V3(9, 9, 9), CF(bc + V3(0, 1.5, 0)), C(176, 128, 56), M.Metal)
  part(Tw, "BellLip", V3(1.2, 10.2, 10.2), CF(bc + V3(0, -2.2, 0)) * ANG(0, 0, rad(90)), C(166, 118, 50), M.Metal, CYLT)
  part(Tw, "BellBeam", V3(26, 1.6, 1.6), CF(bc + V3(0, 7.8, 0)), C(90, 64, 44), M.Wood)
  -- the spire: four slate planes to a gilded finial and a dragon weathervane
  local sb = c.Y + 132
  local H = 40
  -- slate courses (each row overhangs the next like shingles)
  for i = 0, 23 do
    local u = i / 24
    local s0 = 30.6 * (1 - u) + 0.6
    local p = part(Tw, "SpireCourse", V3(s0, H / 24 + 0.15, s0), CF(c.X, sb + (i + 0.5) * H / 24, c.Z), (i % 2 == 0) and SLATE or SLATE:Lerp(C(40, 50, 70), 0.25), M.Slate)
  end
  part(Tw, "SpireBand", V3(31, 1.4, 31), CF(c.X, sb + 0.4, c.Z), C(214, 190, 150), M.Limestone)
  local tip = V3(c.X, sb + H, c.Z)
  part(Tw, "FinialRod", V3(0.5, 10, 0.5), CF(tip + V3(0, 5, 0)), GOLD, M.Metal)
  ball(Tw, "FinialOrb", 2.2, tip + V3(0, 2.4, 0), GOLD, M.Metal)
  ball(Tw, "FinialOrb2", 1.2, tip + V3(0, 6.4, 0), GOLD, M.Metal)
  local vane = K.model("Weathervane", Tw)
  part(vane, "VaneArrow", V3(0.25, 0.4, 7), CF(tip + V3(0, 8.8, 0)), GOLD, M.Metal)
  wedge(vane, "VaneTail", V3(0.2, 2.2, 2.2), CF(tip + V3(0, 9.6, 3)), GOLD, M.Metal)
  wedge(vane, "VaneHead", V3(0.2, 1.2, 1.6), CF(tip + V3(0, 8.8, -4.0)) * ANG(0, pi, 0), GOLD, M.Metal)
  -- ivy up one corner and pigeons' perch ledges
  local ivy = K.model("Ivy", Tw)
  for i = 1, 70 do local y = rng:NextNumber(4, 58); local sx = -1
    ball(ivy, "Leafy", rng:NextNumber(1.2, 2.6), c + V3(sx * 15.6 + rng:NextNumber(-0.6, 0.4), y, 13 - (58 - y) * 0.05 + rng:NextNumber(-3, 2.4)), C(66, 120, 58):Lerp(C(110, 150, 70), rng:NextNumber(0, 1)), M.LeafyGrass) end
  Tw:SetAttribute("FaceCentre", c + V3(0, 88, 17.25))
  return Tw
end

-- ===== houses: the bank's timber houses ring the square, built plaster houses fill the town =====
local function kmHouses()
  local out = {}
  local km = BANK and BANK.Worlds:FindFirstChild("KingdomMarket"); if not km then return out end
  for _, m in ipairs(km.Set:GetChildren()) do if m:IsA("Model") and m.Name:lower():find("timber") then out[#out + 1] = m end end
  return out
end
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
  -- the inner ring: tall built houses right on the square (their fronts face the fountain)
  local rng = Random.new(77)
  local ring = {
    -- west side (x = -96), facing east
    {V3(-96, 0, -58), 0, 22, 28}, {V3(-96, 0, -34), 0, 20, 35}, {V3(-96, 0, -10), 0, 22, 28}, {V3(-96, 0, 50), 0, 20, 35}, {V3(-96, 0, 72), 0, 18, 28},
    -- east side (x = +96), facing west
    {V3(96, 0, -58), 0, 22, 35}, {V3(96, 0, -34), 0, 20, 28}, {V3(96, 0, -10), 0, 20, 35}, {V3(96, 0, 50), 0, 22, 28}, {V3(96, 0, 72), 0, 18, 35},
    -- south side (z = +90), facing north (gap for the road at x 0)
    {V3(-70, 0, 92), 0, 22, 28}, {V3(-46, 0, 92), 0, 22, 35}, {V3(-22, 0, 92), 0, 18, 28}, {V3(22, 0, 92), 0, 18, 28}, {V3(46, 0, 92), 0, 22, 35}, {V3(70, 0, 92), 0, 22, 28},
    -- north side flanking the tower (z = -80), facing south
    {V3(-62, 0, -82), 0, 24, 28}, {V3(-36, 0, -82), 0, 18, 35}, {V3(36, 0, -82), 0, 18, 35}, {V3(62, 0, -82), 0, 24, 28},
  }
  for i, s in ipairs(ring) do
    local p = O + s[1]
    local face
    if math.abs(s[1].X) >= 95 then face = V3(O.X, 0, p.Z) elseif s[1].Z > 80 then face = V3(p.X, 0, O.Z) else face = V3(p.X, 0, O.Z) end
    local cf = CFrame.lookAt(p, p + (p - face))   -- local +Z (the house front) faces the square
    -- every third one is a bank timber house, the rest built plaster houses
    if #src > 0 and i % 3 == 0 then placeFacing(src[(i * 5) % #src + 1], H, p, face, kmC)
    else W.house(H, CF(p) * cf.Rotation * CF(0, 0, 0), s[3], 16, s[4], 1000 + i * 37) end
    if i % 3 == 0 then task.wait() end
  end
  -- outer rings
  local n = 0
  for r0 = 1, 3 do
    local r = 118 + r0 * 30
    local step = 26 / r
    local a = rng:NextNumber(0, step)
    while a < 2 * pi do
      local p = V3(sin(a) * r * 1.05, 0, cos(a) * r * 0.95)
      local inTower = math.abs(p.X) < 40 and p.Z < -60 and p.Z > -150
      local inRoad = math.abs(p.X) < 14 and p.Z > 80
      local inLane = math.abs(p.Z - 30) < 9 and math.abs(p.X) > 80
      if not (inTower or inRoad or inLane) then
        local w, d, h = rng:NextNumber(14, 22), rng:NextNumber(12, 16), ({14, 21, 21, 28, 28, 35})[rng:NextInteger(1, 6)]
        local face = CFrame.lookAt(O + p, O + p * 2)    -- fronts face the square
        W.house(H, CF(O + p) * face.Rotation, w, d, h, rng:NextInteger(1, 9999))
        n += 1
        if n % 4 == 0 then task.wait() end
      end
      a = a + step * rng:NextNumber(0.95, 1.25)
    end
  end
  return "houses " .. #H:GetChildren()
end

-- ===== the castle (far, on the north-east hill): the bank keep, for the skyline only =====
function W.castle(par)
  local Cs = K.model("Castle", par)
  local cg = BANK and BANK.Worlds:FindFirstChild("CastleGate")
  local keep = cg and cg.Set:FindFirstChild("Upper ward and the royal keep")
  if keep then
    local m = keep:Clone()
    local cz = m:FindFirstChild("Stone causeway to the upper ward"); if cz then cz:Destroy() end
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
    local cf, sz = m:GetBoundingBox()
    m:PivotTo(CF(O.X + 330, 99 + sz.Y / 2, O.Z - 520) * ANG(0, rad(200), 0) * cf:ToObjectSpace(m:GetPivot()))
    T:FillBlock(CF(O.X + 330, 98, O.Z - 520), V3(sz.X + 30, 8, sz.Z + 30), M.LeafyGrass)
    T:FillBlock(CF(O.X + 330, 80, O.Z - 520), V3(sz.X + 70, 30, sz.Z + 70), M.Grass)
    m.Name = "Keep"; m.Parent = Cs
  end
  return Cs
end

-- ===== the forge (south-west): open timber shed, stone hearth and chimney, anvil, bellows, tools =====
function W.forge(par)
  local Fg = K.model("Forge", par)
  local a = K.O.forge
  local base = CF(a) * ANG(0, rad(45), 0)       -- opens toward the fountain (north-east)
  local function at(x, y, z) return base * CF(x, y, z) end
  local floor = part(Fg, "ForgeFloor", V3(22, 0.6, 16), at(0, 0.3, 4), C(140, 120, 100), M.Slate); tex(floor, "quay", 4, C(190, 170, 150), {Enum.NormalId.Top})
  for _, p in ipairs({{-10, 0}, {10, 0}, {-10, 12}, {10, 12}}) do part(Fg, "Post", V3(1.2, 14, 1.2), at(p[1], 7, p[2] - 2), C(96, 64, 40), M.Wood) end
  part(Fg, "Beam", V3(22, 1.2, 1.2), at(0, 14, -2), C(96, 64, 40), M.Wood); part(Fg, "Beam", V3(22, 1.2, 1.2), at(0, 14, 10), C(96, 64, 40), M.Wood)
  for _, sz in ipairs({-1, 1}) do
    local r = part(Fg, "ForgeRoof", V3(25, 0.7, 9.6), at(0, 16.2, 4 + sz * 4) * ANG(sz * rad(28), 0, 0), C(96, 64, 50), M.WoodPlanks)
    tex(r, "thatch", 5, C(200, 160, 120), {Enum.NormalId.Top})
  end
  -- back wall (stone) with the hearth and the chimney
  local bw = part(Fg, "BackWall", V3(22, 14, 2), at(0, 7, 11.5), C(150, 132, 112), M.Cobblestone); tex(bw, "quay", 4, C(200, 182, 160))
  local hearth = part(Fg, "Hearth", V3(8, 4, 5), at(-5, 2, 8.5), C(120, 100, 86), M.Brick)
  local coals = part(Fg, "Coals", V3(6, 0.6, 3.4), at(-5, 4.2, 8.4), C(255, 110, 30), M.Neon)
  coals:SetAttribute("Glow", true)
  K.plight(coals, C(255, 140, 60), 2.5, 14, false)
  part(Fg, "Hood", V3(8.4, 5, 5), at(-5, 9, 9), C(130, 110, 96), M.Brick)
  local ch = part(Fg, "Chimney", V3(5, 16, 5), at(-5, 19, 10), C(150, 120, 100), M.Brick); tex(ch, "quay", 3, C(200, 170, 150))
  local sm = K.emitter(ch, "ChimneySmoke", {rate = 0, col = C(200, 200, 200), s0 = 3, s1 = 9, a0 = 0.6, a1 = 0.85, l0 = 4, l1 = 6, v0 = 3, v1 = 5, spread = 15, acc = V3(1, 0.5, 0)})
  -- anvil (bank prop) on a stump, the quench barrel, bellows, tool rack
  local stump = part(Fg, "Stump", V3(3, 2.6, 3), at(1, 1.6, 4), C(110, 78, 50), M.Wood, CYLT); stump.CFrame = at(1, 1.6, 4) * ANG(0, 0, rad(90)); stump.Size = V3(2.6, 3, 3)
  local anv = W.prop("Anvil", Fg, (at(1, 2.9, 4)).Position, 45, 1.6)
  if anv then anv.Name = "Anvil" end
  Fg:SetAttribute("AnvilTop", (at(1, 5.0, 4)).Position)
  local bar = part(Fg, "QuenchBarrel", V3(3.4, 3, 3), at(6.5, 1.8, 7.5), C(120, 84, 52), M.WoodPlanks, CYLT); bar.CFrame = at(6.5, 1.8, 7.5) * ANG(0, 0, rad(90)); bar.Size = V3(3.4, 3, 3)
  disc(Fg, "QuenchWater", (at(6.5, 3.45, 7.5)).Position, 2.6, 0.1, C(60, 90, 110), M.Glass)
  local bel = part(Fg, "Bellows", V3(3, 1, 4.2), at(-10.4 + 3, 3.2, 8.0), C(120, 76, 44), M.Leather)
  for i = 0, 5 do part(Fg, "Tool", V3(0.3, 3.2, 0.3), at(4 + i * 1.2, 8, 10.3), IRON, M.Metal); part(Fg, "ToolHead", V3(1.0, 0.6, 0.5), at(4 + i * 1.2, 9.6, 10.2), C(70, 70, 76), M.Metal) end
  part(Fg, "ToolRack", V3(8.5, 0.4, 0.6), at(7, 6.6, 10.3), C(96, 64, 40), M.Wood)
  -- horseshoes, swords on the rack, a sign
  for i = 0, 3 do K.ring(Fg, "Horseshoe", at(-9.4, 6 + i * 1.6, 2 + i * 0.3) * ANG(0, 0, rad(90)), 0.6, 0.18, IRON, M.Metal, 10) end
  local sign = part(Fg, "Sign", V3(6, 2.2, 0.3), at(0, 12.4, -2.6), C(120, 84, 52), M.Wood)
  W.label(Fg, "SignText", at(0, 12.4, -2.8), 5.4, 1.8, "SMITHY", C(250, 230, 180), nil, Enum.NormalId.Back)
  return Fg
end

-- ===== the king's soup table (east): white cloth, the giant silver bowl, the fat gold bag, a high chair, a parasol =====
W.SOUP = {table = K.O.soup + V3(0, 3.2, 0)}
function W.soupTable(par)
  local St = K.model("SoupTable", par)
  local p = K.O.soup
  -- dais (two steps of red carpet)
  local dais = part(St, "Dais", V3(16, 0.8, 12), CF(p + V3(2, 0.4, 0)), C(176, 36, 44), M.Fabric)
  part(St, "DaisTrim", V3(16.4, 0.3, 12.4), CF(p + V3(2, 0.85, 0)), GOLD, M.Fabric)
  -- the table and its long white cloth
  local tb = part(St, "TableTop", V3(4.8, 0.4, 8), CF(p + V3(0, 3.6, 0)), C(110, 70, 40), M.Wood)
  local cloth = part(St, "Cloth", V3(5.4, 0.12, 8.6), CF(p + V3(0, 3.86, 0)), C(232, 222, 200), M.Fabric)
  for _, sx in ipairs({-1, 1}) do part(St, "ClothDrop", V3(0.12, 2.6, 8.6), CF(p + V3(sx * 2.7, 2.6, 0)), C(232, 222, 200), M.Fabric) end
  for _, sz in ipairs({-1, 1}) do part(St, "ClothDrop", V3(5.4, 2.6, 0.12), CF(p + V3(0, 2.6, sz * 4.3)), C(232, 222, 200), M.Fabric) end
  part(St, "ClothRunner", V3(1.6, 0.14, 8.7), CF(p + V3(0, 3.88, 0)), C(40, 66, 140), M.Fabric)
  -- the high chair (the king sits on the east side, facing west toward the fountain)
  local ch = K.model("HighChair", St)
  part(ch, "Seat", V3(3.4, 0.6, 3.2), CF(p + V3(4.6, 2.9, 0)), C(176, 36, 44), M.Fabric)
  part(ch, "SeatFrame", V3(3.6, 0.5, 3.4), CF(p + V3(4.6, 2.5, 0)), GOLD, M.Metal)
  part(ch, "Back", V3(0.6, 7.4, 3.4), CF(p + V3(6.2, 5.6, 0)), C(176, 36, 44), M.Fabric)
  part(ch, "BackFrame", V3(0.7, 7.8, 0.5), CF(p + V3(6.25, 5.6, 1.85)), GOLD, M.Metal); part(ch, "BackFrame", V3(0.7, 7.8, 0.5), CF(p + V3(6.25, 5.6, -1.85)), GOLD, M.Metal)
  ball(ch, "BackOrb", 1.1, p + V3(6.25, 9.8, 1.85), GOLD, M.Metal); ball(ch, "BackOrb", 1.1, p + V3(6.25, 9.8, -1.85), GOLD, M.Metal)
  for _, sz in ipairs({-1, 1}) do for _, sx in ipairs({-1, 1}) do part(ch, "Leg", V3(0.4, 2.5, 0.4), CF(p + V3(4.6 + sx * 1.4, 1.25, sz * 1.4)), GOLD, M.Metal) end end
  -- the parasol (striped red/white, gold fringe)
  -- the parasol stands at the south-east corner of the dais, so the king stays visible from the dragon in the north-west
  part(St, "ParasolPole", V3(0.4, 14, 0.4), CF(p + V3(5.6, 7, 9.2)), C(96, 62, 38), M.Wood)
  local pc = p + V3(4.4, 13.6, 7.6)
  for i = 0, 15 do
    local a = rad(i * 22.5)
    local q = pc + V3(cos(a) * 4.2, -0.9, sin(a) * 4.2)
    local w = wedge(St, "ParasolPanel", V3(3.4, 1.8, 8.4), CFrame.lookAt(q, pc + V3(0, -0.9, 0)) * ANG(rad(-12), 0, 0), (i % 2 == 0) and C(200, 40, 48) or C(252, 248, 240), M.Fabric)
  end
  ball(St, "ParasolTop", 1.0, pc + V3(0, 0.6, 0), GOLD, M.Metal)
  return St
end

-- ===== market dressing: stalls, produce, barrels, bunting, lamps, trees, flags =====
function W.dressing(par)
  local D = K.folder("Dressing", par); D:ClearAllChildren()
  local F = K.folder("Flags", par); F:ClearAllChildren()
  local rng = Random.new(29)
  local FC = {C(44, 98, 180), C(240, 196, 70), C(250, 250, 246), C(70, 150, 220), C(200, 60, 56)}
  for i, h in ipairs(par.Houses:GetChildren()) do
    if rng:NextNumber() < 0.4 then
      local top = h:GetAttribute("RidgeTop")
      if not top then local cf, sz = h:GetBoundingBox(); top = cf.Position + V3(0, sz.Y / 2 - 1, 0) end
      W.flag(F, top, rng:NextNumber(6, 10), FC[rng:NextInteger(1, #FC)], {stripe = (rng:NextNumber() < 0.5) and FC[rng:NextInteger(1, #FC)] or nil, w = rng:NextNumber(5, 7.5), fh = rng:NextNumber(3.2, 4.4), yaw = rng:NextNumber(-30, 30)})
    end
  end
  -- bunting: from the tower's lower corners out to the houses, and across the south of the square
  local bb = K.folder("Bunting", par); bb:ClearAllChildren()
  local tc = K.O.tower
  W.bunting(bb, tc + V3(-16, 34, 16), O + V3(-87, 26, -30), {seed = 1, sag = 4, fh = 2.2, gap = 3})
  W.bunting(bb, tc + V3(16, 34, 16), O + V3(87, 26, -30), {seed = 3, sag = 4, fh = 2.2, gap = 3})
  W.bunting(bb, O + V3(-87, 24, 40), O + V3(87, 24, 46), {seed = 5, sag = 6, fh = 2.2, gap = 3.2})
  W.bunting(bb, O + V3(-87, 22, 66), O + V3(-18, 20, 84), {seed = 2, sag = 3, fh = 2, gap = 3})
  W.bunting(bb, O + V3(87, 22, 66), O + V3(18, 20, 84), {seed = 4, sag = 3, fh = 2, gap = 3})
  -- market stalls along the west and east edges and the south
  local stalls = {{V3(-72, 0, -40), 90}, {V3(-72, 0, -14), 90}, {V3(-74, 0, 14), 90}, {V3(72, 0, -42), -90}, {V3(72, 0, -18), -90}, {V3(72, 0, 34), -90}, {V3(-30, 0, 70), 180}, {V3(30, 0, 70), 180}}
  for i, s in ipairs(stalls) do W.prop("MarketStall", D, O + s[1], s[2]) end
  -- produce on the stalls (apples, pumpkins), barrels and crates by the walls
  for i = 1, 30 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(62, 76)
    local p = O + V3(sin(a) * r * 1.1, 0, cos(a) * r * 0.92)
    local nearTower = math.abs(p.X - O.X) < 24 and p.Z < O.Z - 50
    local nearSoup = (p - K.O.soup).Magnitude < 14
    local nearForge = (p - K.O.forge).Magnitude < 18
    if not (nearTower or nearSoup or nearForge) then W.prop(({"Barrel", "Crate", "Sacks", "Barrel", "HayBales", "Pumpkins"})[rng:NextInteger(1, 6)], D, p, rng:NextNumber(0, 360)) end
  end
  W.prop("MerchantCart", D, O + V3(58, 0, 58), -30)
  W.prop("HayWagon", D, O + V3(-64, 0, -60), 60)
  for _, p in ipairs({V3(-80, 0, -66), V3(80, 0, -66), V3(-80, 0, 76), V3(80, 0, 76), V3(-16, 0, 78), V3(16, 0, 78), V3(-24, 0, -66), V3(24, 0, -66)}) do W.lamp(D, O + p, 11) end
  -- planters with flowers round the fountain dial
  for i = 0, 5 do
    local a = rad(i * 60 + 30)
    local p = O + V3(sin(a) * 40, 0, -cos(a) * 40)
    if (p - K.O.soup).Magnitude > 14 and (p - K.O.forge).Magnitude > 14 and (p - K.O.ribbonFoot).Magnitude > 10 then
      local box = part(D, "Planter", V3(5, 1.6, 2.4), CFrame.lookAt(p + V3(0, 0.8, 0), O + V3(0, 0.8, 0)), C(130, 84, 50), M.WoodPlanks)
      for k = 1, 9 do ball(D, "Flower", rng:NextNumber(0.6, 1.0), (box.CFrame * CF(rng:NextNumber(-2.1, 2.1), 1.0 + rng:NextNumber(0, 0.4), rng:NextNumber(-0.8, 0.8))).Position, ({C(240, 70, 90), C(255, 210, 80), C(120, 170, 240), C(250, 250, 246), C(255, 150, 190)})[rng:NextInteger(1, 5)], M.SmoothPlastic) end
      for k = 1, 5 do ball(D, "Leaves", 1.2, (box.CFrame * CF(rng:NextNumber(-2, 2), 0.9, rng:NextNumber(-0.7, 0.7))).Position, C(70, 140, 60), M.LeafyGrass) end
    end
  end
  -- trees in the lanes and outside the town
  for _, p in ipairs({V3(-128, 0, 30), V3(128, 0, 30), V3(-112, 0, -96), V3(112, 0, -96), V3(-60, 0, 122), V3(60, 0, 122)}) do W.tree(D, O + p, 1.3, nil) end
  local OT = K.folder("Outside", par); OT:ClearAllChildren()
  for i = 1, 120 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(260, 900)
    local p = O + V3(sin(a) * r, 0, cos(a) * r)
    if (p - (O + V3(330, 0, -520))).Magnitude > 240 then W.tree(OT, p, rng:NextNumber(1.6, 2.6), (rng:NextNumber() < 0.35) and "pine" or nil, i) end
    if i % 15 == 0 then task.wait() end
  end
  return "dressing"
end

-- ===================== THE TOWER INTERIOR (separate set) =====================
-- the spiral stairwell (open well, steps cantilevered from the wall) at I, the gear room at I + (0, 0, 90)
function W.stairwell(par)
  local S = K.model("Stairwell", par)
  local I = K.O.inside
  local R, H = 13, 84
  -- the round wall: 32 tall stone staves with texture
  for i = 0, 31 do
    local a = (i / 32) * 2 * pi
    local p = I + V3(cos(a) * (R + 0.9), H / 2, sin(a) * (R + 0.9))
    local s = part(S, "WellWall", V3(2.6, H, 2 * pi * (R + 0.9) / 32 + 0.3), CFrame.lookAt(p, I + V3(0, H / 2, 0)) * ANG(0, rad(90), 0), C(214, 190, 150), M.Limestone)
    tex(s, "quay", 4, C(250, 236, 210))
  end
  -- 3.5 turns of steps, 26 per turn, each 1.2 high; the deepest steps fade into shadow
  local n = 91
  for i = 0, n - 1 do
    local a = i * (2 * pi / 26)
    local y = H - 2 - i * 0.9
    local dir = V3(cos(a), 0, sin(a))
    local mid = I + dir * (R - 4.3) + V3(0, y, 0)
    local st = part(S, "Step", V3(8.8, 0.9, 3.4), CFrame.lookAt(mid, mid + dir) * ANG(0, rad(90), 0), (i % 2 == 0) and C(214, 196, 162) or C(202, 182, 148), M.Limestone)
    tex(st, "quay", 3, C(250, 238, 214), {Enum.NormalId.Top})
    -- the inner rail post every other step and the oak handrail
    if i % 2 == 0 then
      local pp = I + dir * (R - 8.4) + V3(0, y + 1.6, 0)
      part(S, "RailPost", V3(0.35, 3.2, 0.35), CF(pp), C(110, 74, 44), M.Wood)
    end
    local a2 = (i + 1) * (2 * pi / 26)
    local p1 = I + dir * (R - 8.4) + V3(0, y + 3.3, 0); local p2 = I + V3(cos(a2), 0, sin(a2)) * (R - 8.4) + V3(0, y + 2.4, 0)
    cyl(S, "Rail", p1, p2, 0.22, C(120, 80, 48), M.Wood)
    if i % 9 == 4 then
      -- a wall lantern (warm pool of light down the well)
      local lp = I + dir * (R - 0.6) + V3(0, y + 5, 0)
      local lan = part(S, "WallLantern", V3(1, 1.5, 1), CF(lp), C(255, 210, 140), M.Neon)
      K.plight(lan, C(255, 190, 120), 1.4, 16, false)
    end
    if i % 13 == 0 then task.wait() end
  end
  -- slit windows with sunbeams (beams are thin neon slabs, very transparent)
  for k = 0, 3 do
    local a = rad(40 + k * 95); local y = 70 - k * 18
    local dir = V3(cos(a), 0, sin(a))
    local wp = I + dir * (R + 0.6) + V3(0, y, 0)
    local w = part(S, "WellSlit", V3(1.6, 5.5, 0.6), CFrame.lookAt(wp, wp + dir), C(255, 250, 236), M.Neon)
    local inn = I + dir * (R - 6) + V3(0, y - 6, 0)
    local b = cyl(S, "SunBeam", wp - dir * 0.6, inn, 1.0, C(255, 234, 190), M.Neon); b.Transparency = 0.9; b.CastShadow = false
  end
  -- floor at the bottom (dark), the top landing ring (where the camera looks down)
  disc(S, "WellFloor", I + V3(0, 0.5, 0), R * 2 + 2, 1, C(90, 76, 62), M.Cobblestone)
  -- dust motes in the well
  local dm = part(S, "DustBox", V3(R * 1.4, H * 0.8, R * 1.4), CF(I + V3(0, H * 0.5, 0)), C(255, 255, 255)); dm.Transparency = 1
  K.emitter(dm, "Dust", {rate = 30, col = C(255, 236, 200), s0 = 0.12, s1 = 0.12, a0 = 0.3, a1 = 0.5, l0 = 8, l1 = 12, v0 = 0.1, v1 = 0.4, le = 0.6, li = 0.4,
    shape = Enum.ParticleEmitterShape.Box, tex = "rbxasset://textures/particles/sparkles_main.dds"})
  S:SetAttribute("Top", I + V3(0, H, 0))
  return S
end

-- a toothed wheel: axis = cf.LookVector; r = pitch radius; teeth = count; thick = width along the axis
function W.gear(par, name, cf, r, teeth, thick, col, o)
  o = o or {}
  local g = K.model(name, par)
  local dark = col:Lerp(C(40, 30, 24), 0.3)
  local function rimRing(r0, radial, axial, n, cc)
    local seg = 2 * pi * r0 / n * 1.1
    for i = 1, n do
      local a = (i / n) * 2 * pi
      part(g, "RimSeg", V3(radial, seg, axial), cf * CF(cos(a) * r0, sin(a) * r0, 0) * ANG(0, 0, a), cc, M.CorrodedMetal)
    end
  end
  if r > 2.6 then
    rimRing(r - r * 0.08, r * 0.17, thick, math.max(16, math.floor(r * 5)), col)
    rimRing(r * 0.42, r * 0.08, thick * 0.9, 14, dark)
    for k = 0, (o.spokes or 6) - 1 do
      local a = rad(k * 360 / (o.spokes or 6))
      part(g, "Spoke", V3(r * 0.13, r * 1.72, thick * 0.8), cf * ANG(0, 0, a), col, M.CorrodedMetal)
    end
  else
    part(g, "Disc", V3(thick, r * 2, r * 2), cf * ANG(0, rad(90), 0), col, M.CorrodedMetal, CYLT)
  end
  part(g, "Hub", V3(thick + 0.8, r * 0.3, r * 0.3), cf * ANG(0, rad(90), 0), dark, M.CorrodedMetal, CYLT)
  for k = 0, teeth - 1 do
    local a = (k / teeth) * 2 * pi
    local tw = 2 * pi * r / teeth * 0.5
    part(g, "Tooth", V3(tw, r * 0.12 + 0.55, thick), cf * ANG(0, 0, a) * CF(0, r + 0.2, 0), col:Lerp(C(150, 90, 50), 0.15), M.CorrodedMetal)
  end
  g:SetAttribute("R", r); g:SetAttribute("Teeth", teeth); g.WorldPivot = cf
  return g
end

W.GEAR = {}
function W.gearRoom(par)
  local G = K.model("GearRoom", par)
  local I = K.O.inside + V3(0, 0, 90)
  -- room 44 x 30 x 40; floor planks, stone walls, roof beams; the back of the clock face is the south wall's round window
  local fl = part(G, "Floor", V3(44, 1, 40), CF(I + V3(0, -0.5, 0)), C(132, 96, 64), M.WoodPlanks); tex(fl, "drift", 4, C(190, 150, 110), {Enum.NormalId.Top})
  for _, w in ipairs({{V3(-22.5, 15, 0), V3(1, 30, 40)}, {V3(22.5, 15, 0), V3(1, 30, 40)}, {V3(0, 15, -20.5), V3(46, 30, 1)}}) do
    local p = part(G, "Wall", w[2], CF(I + w[1]), C(214, 190, 150), M.Limestone); tex(p, "quay", 5, C(240, 222, 192))
  end
  -- south wall with the clock-face window (from inside: the dial is translucent, lit by the sun)
  local sw = I + V3(0, 15, 20.5)
  local swall = part(G, "SouthWall", V3(46, 30, 1), CF(sw + V3(0, 0, 0.5)), C(214, 190, 150), M.Limestone); tex(swall, "quay", 5, C(240, 222, 192))
  local glow = part(G, "FaceGlow", V3(0.3, 20, 20), CF(sw + V3(0, 0, -0.1)) * ANG(0, rad(90), 0), C(226, 238, 255), M.Neon, CYLT); glow.Transparency = 0.12
  local win = part(G, "FaceWindow", V3(0.3, 20.4, 20.4), CF(sw + V3(0, 0, -0.35)) * ANG(0, rad(90), 0), C(150, 186, 236), M.Glass, CYLT); win.Transparency = 0.55
  K.ring(G, "FaceFrame", CF(sw + V3(0, 0, -0.4)) * ANG(rad(90), 0, 0), 10.3, 0.9, C(110, 84, 60), M.CorrodedMetal, 40)
  for i = 0, 11 do
    local a = rad(i * 30)
    part(G, "BackMark", V3(0.9, 2.6, 0.2), CF(sw + V3(sin(a) * 8.2, cos(a) * 8.2, -0.5)) * ANG(0, 0, -a), C(40, 52, 84), M.SmoothPlastic)
  end
  for k = 0, 3 do local a = rad(k * 45); part(G, "Mullion", V3(0.35, 20, 0.25), CF(sw + V3(0, 0, -0.55)) * ANG(0, 0, a), C(90, 70, 52), M.CorrodedMetal) end
  -- the hands' arbor through the window centre
  cyl(G, "Arbor", sw + V3(0, 0, -0.2), sw + V3(0, 0, -6), 0.6, C(120, 84, 56), M.CorrodedMetal)
  local roof = part(G, "Ceiling", V3(46, 1, 42), CF(I + V3(0, 30.5, 0)), C(110, 80, 56), M.WoodPlanks)
  for k = -2, 2 do part(G, "RoofBeam", V3(44, 1.6, 1.6), CF(I + V3(0, 28.8, k * 8)), C(100, 70, 44), M.Wood) end
  -- the big timber frame that holds the gear train
  for _, x in ipairs({-11, 11}) do
    part(G, "FramePost", V3(1.6, 26, 1.6), CF(I + V3(x, 13, 2)), C(100, 70, 44), M.Wood)
    part(G, "FramePost", V3(1.6, 26, 1.6), CF(I + V3(x, 13, -8)), C(100, 70, 44), M.Wood)
    part(G, "FrameRail", V3(1.4, 1.4, 11.6), CF(I + V3(x, 25, -3)), C(100, 70, 44), M.Wood)
  end
  part(G, "FrameTop", V3(23.6, 1.6, 1.6), CF(I + V3(0, 25.8, 2)), C(100, 70, 44), M.Wood)
  part(G, "FrameTop", V3(23.6, 1.6, 1.6), CF(I + V3(0, 25.8, -8)), C(100, 70, 44), M.Wood)
  -- the gear train (axes along Z; faces toward the window). The great wheel is bigger than the kid.
  local rust = C(140, 78, 44)
  local TR = K.folder("Train", G)
  local function ax(x, y, z) return CF(I + V3(x, y, z)) end
  W.GEAR.great = W.gear(TR, "GreatWheel", ax(-2, 10.4, 0), 9.2, 48, 1.4, rust)
  W.GEAR.pinion = W.gear(TR, "Pinion", ax(8.4, 3.6, 0.0), 3.2, 16, 1.6, C(150, 96, 56))
  W.GEAR.second = W.gear(TR, "SecondWheel", ax(12.4, 17.6, -3.2), 6.2, 36, 1.2, C(128, 82, 52))
  W.GEAR.third = W.gear(TR, "ThirdWheel", ax(-12.2, 21.0, -4.4), 5.0, 30, 1.2, C(150, 92, 54))
  W.GEAR.escape = W.gear(TR, "EscapeWheel", ax(4.4, 22.8, -5.0), 3.4, 20, 0.8, C(170, 120, 70))
  W.GEAR.small = W.gear(TR, "SmallWheel", ax(-14.8, 6.4, -2.0), 3.6, 22, 1.0, C(132, 80, 46))
  G:SetAttribute("KeySpot", I + V3(5.7, 5.36, 0))
  for _, g in pairs(W.GEAR) do
    local c = g:GetPivot().Position
    cyl(G, "Axle", c + V3(0, 0, 2.4), c + V3(0, 0, -9.4), 0.45, C(70, 60, 54), M.Metal)
  end
  -- the pendulum: a long rod from the escapement down through a floor slot, a brass bob
  local P = K.model("Pendulum", G)
  local pv = I + V3(4.4, 26.6, -6.2)
  P:SetAttribute("Pivot", pv)
  local rod = part(P, "Rod", V3(0.5, 21, 0.5), CF(pv + V3(0, -10.5, 0)), C(150, 120, 70), M.Metal)
  local bob = part(P, "Bob", V3(1.2, 5.4, 5.4), CF(pv + V3(0, -21.5, 0)) * ANG(0, rad(90), 0), C(210, 170, 80), M.Metal, CYLT)
  part(P, "BobRim", V3(0.9, 5.8, 5.8), CF(pv + V3(0, -21.5, 0)) * ANG(0, rad(90), 0), C(170, 130, 60), M.Metal, CYLT)
  part(P, "BobBoss", V3(1.6, 1.4, 1.4), CF(pv + V3(0, -21.5, 0)) * ANG(0, rad(90), 0), C(240, 200, 100), M.Metal, CYLT)
  P.WorldPivot = CF(pv)
  -- the hatch the kid climbs up through (north-east), its trapdoor standing open
  part(G, "Hatch", V3(5, 1.04, 5), CF(I + V3(14, -0.5, -12)), C(22, 16, 12), M.Wood)
  local td = part(G, "Trapdoor", V3(5, 5, 0.4), CF(I + V3(14, 2.5, -14.7)) * ANG(rad(-8), 0, 0), C(120, 84, 52), M.WoodPlanks); tex(td, "drift", 3, C(180, 140, 100), {Enum.NormalId.Front, Enum.NormalId.Back})
  for k = 0, 2 do part(G, "HatchRung", V3(3, 0.3, 0.3), CF(I + V3(14, -1.2 - k * 1.6, -10)), C(140, 100, 60), M.Wood) end
  -- tool shelf, oil cans, a sweep's ladder, cobwebs in the corners
  part(G, "Shelf", V3(8, 0.5, 2), CF(I + V3(-18, 8, -19)), C(110, 74, 44), M.Wood)
  for i = 0, 3 do part(G, "OilCan", V3(0.9, 1.4, 0.9), CF(I + V3(-21 + i * 1.6, 9, -19)), C(80, 90, 70), M.Metal, CYLT).CFrame = CF(I + V3(-21 + i * 1.6, 9, -19)) * ANG(0, 0, rad(90)) end
  for _, s in ipairs({-1, 1}) do part(G, "LadderRail", V3(0.4, 16, 0.4), CF(I + V3(18 + s * 1.2, 8, -18.6)) * ANG(rad(-12), 0, 0), C(140, 100, 60), M.Wood) end
  for k = 0, 6 do part(G, "LadderRung", V3(2.6, 0.3, 0.3), CF(I + V3(18, 1.5 + k * 2.2, -18.6 + k * 0.47)), C(140, 100, 60), M.Wood) end
  -- sunbeams through the side windows and through the clock face
  for _, s in ipairs({-1, 1}) do
    local wp = I + V3(s * 22, 20, -6)
    part(G, "SideWindow", V3(0.6, 6, 2.4), CF(wp), C(255, 246, 220), M.Neon)
    local b = cyl(G, "SunBeam", wp, I + V3(s * 6, 0.5, 4), 1.6, C(255, 232, 180), M.Neon); b.Transparency = 0.92; b.CastShadow = false
  end
  local fb = cyl(G, "FaceBeam", sw + V3(0, 0, -0.6), I + V3(-2, 0.5, -10), 6.5, C(255, 236, 200), M.Neon); fb.Transparency = 0.94; fb.CastShadow = false
  -- warm fill lights
  local fill1 = part(G, "Fill", V3(1, 1, 1), CF(I + V3(0, 18, 8)), C(255, 255, 255)); fill1.Transparency = 1; K.plight(fill1, C(255, 200, 140), 1.6, 40, false)
  local fill2 = part(G, "Fill", V3(1, 1, 1), CF(sw + V3(0, 0, -4)), C(255, 255, 255)); fill2.Transparency = 1; K.plight(fill2, C(220, 236, 255), 1.4, 26, false)
  -- dust in the air
  local dm = part(G, "DustBox", V3(40, 26, 36), CF(I + V3(0, 14, 0)), C(255, 255, 255)); dm.Transparency = 1
  K.emitter(dm, "Dust", {rate = 40, col = C(255, 236, 200), s0 = 0.1, s1 = 0.1, a0 = 0.25, a1 = 0.45, l0 = 10, l1 = 14, v0 = 0.05, v1 = 0.3, le = 0.7, li = 0.3,
    shape = Enum.ParticleEmitterShape.Box, tex = "rbxasset://textures/particles/sparkles_main.dds"})
  G:SetAttribute("Origin", I)
  return G
end

-- ===================== THE CASTLE HALL (separate set): three portraits of the king =====================
function W.hall(par)
  local Hh = K.model("Hall", par)
  local H = K.O.hall
  local fl = part(Hh, "Floor", V3(70, 1, 34), CF(H + V3(0, -0.5, 0)), C(196, 186, 170), M.Marble); tex(fl, "quay", 6, C(236, 228, 214), {Enum.NormalId.Top})
  part(Hh, "Carpet", V3(66, 0.12, 7), CF(H + V3(0, 0.06, 2)), C(160, 30, 40), M.Fabric)
  part(Hh, "CarpetTrim", V3(66, 0.13, 0.5), CF(H + V3(0, 0.07, -1.6)), GOLD, M.Fabric); part(Hh, "CarpetTrim", V3(66, 0.13, 0.5), CF(H + V3(0, 0.07, 5.6)), GOLD, M.Fabric)
  -- the portrait wall (north), panelled oak to 8, stone above; windows on the south wall
  local nw = part(Hh, "PortraitWall", V3(70, 34, 1.4), CF(H + V3(0, 17, -17)), C(206, 190, 160), M.Limestone); tex(nw, "quay", 5, C(246, 232, 206))
  part(Hh, "Wainscot", V3(70, 1.6, 0.6), CF(H + V3(0, 0.8, -16.1)), C(110, 70, 42), M.WoodPlanks)
  for _, x in ipairs({-35, 35}) do local e = part(Hh, "EndWall", V3(1.4, 34, 34), CF(H + V3(x, 17, 0)), C(206, 190, 160), M.Limestone); tex(e, "quay", 5, C(246, 232, 206)) end
  local sw = part(Hh, "WindowWall", V3(70, 34, 1.4), CF(H + V3(0, 17, 17)), C(206, 190, 160), M.Limestone); tex(sw, "quay", 5, C(246, 232, 206))
  for k = -2, 2 do
    local p = H + V3(k * 13, 17, 16.4)
    local g = part(Hh, "TallWindow", V3(5, 16, 0.5), CF(p), C(255, 248, 230), M.Neon)
    part(Hh, "WindowArch", V3(5.6, 1.2, 1), CF(p + V3(0, 8.6, 0)), GOLD, M.Metal)
  end
  local ceil = part(Hh, "Ceiling", V3(70, 1, 34), CF(H + V3(0, 34, 0)), C(120, 80, 50), M.WoodPlanks)
  for k = -3, 2 do part(Hh, "CeilingBeam", V3(1.6, 2, 34), CF(H + V3(k * 10 + 5, 32.8, 0)), C(96, 60, 36), M.Wood) end
  -- banners either side of the portrait stack, candle sconces
  for _, x in ipairs({-12, 12}) do
    part(Hh, "Banner", V3(4, 22, 0.2), CF(H + V3(x, 20, -16.1)), C(36, 70, 150), M.Fabric)
    part(Hh, "BannerKey", V3(1.0, 5, 0.25), CF(H + V3(x, 22, -16.0)), GOLD, M.Metal)
    ball(Hh, "BannerBow", 2.0, H + V3(x, 25.2, -16.0), GOLD, M.Metal)
    part(Hh, "BannerRod", V3(5, 0.5, 0.5), CF(H + V3(x, 31.2, -16.0)), GOLD, M.Metal)
    local c = part(Hh, "Sconce", V3(0.6, 1.4, 0.6), CF(H + V3(x, 8, -15.6)), C(255, 210, 140), M.Neon); K.plight(c, C(255, 200, 130), 0.8, 12, false)
  end
  local fill = part(Hh, "Fill", V3(1, 1, 1), CF(H + V3(0, 20, 4)), C(255, 255, 255)); fill.Transparency = 1; K.plight(fill, C(255, 236, 210), 1.2, 50, false)
  -- three gilt frames stacked up the wall, oldest at the top (the paintings are built by CTCast.portraits)
  local P = K.folder("Portraits", Hh)
  -- a deep blue velvet hanging behind the stack, gold-bordered, so the gilt and the faces pop off the stone
  part(Hh, "Hanging", V3(15, 33, 0.2), CF(H + V3(0, 16.6, -16.2)), C(30, 40, 78), M.Fabric)
  for _, x in ipairs({-7.6, 7.6}) do part(Hh, "HangingTrim", V3(0.4, 33, 0.25), CF(H + V3(x, 16.6, -16.15)), C(200, 156, 70), M.Fabric) end
  for k = -7, 7 do ball(Hh, "Tassel", 0.5, H + V3(k, 0.6, -16.0), C(200, 156, 70), M.Fabric) end
  local GILT, GILT2 = C(200, 156, 70), C(150, 108, 44)
  for i, y in ipairs({27.6, 16.8, 6.0}) do
    local f = K.model("Frame" .. i, P)
    local c = H + V3(0, y, -16.0)
    local cv = part(f, "Canvas", V3(7.0, 8.0, 0.3), CF(c), C(40, 30, 24), M.Fabric)
    cv:SetAttribute("KS", 2.0); cv:SetAttribute("KY", 1.35)
    -- antique gilt: an outer moulding, a dark inner lip, corner rosettes
    local W2, H2 = 3.5, 4.0
    for _, e in ipairs({{V3(0, H2 + 0.4, 0.8), V3(W2 * 2 + 1.6, 0.8, 1.6)}, {V3(0, -H2 - 0.4, 0.8), V3(W2 * 2 + 1.6, 0.8, 1.6)}, {V3(-W2 - 0.4, 0, 0.8), V3(0.8, H2 * 2, 1.6)}, {V3(W2 + 0.4, 0, 0.8), V3(0.8, H2 * 2, 1.6)}}) do
      part(f, "Gilt", e[2], CF(c + e[1]), GILT, M.Metal)
    end
    for _, e in ipairs({{V3(0, H2 + 0.05, 1.0), V3(W2 * 2 + 0.1, 0.12, 1.3)}, {V3(0, -H2 - 0.05, 1.0), V3(W2 * 2 + 0.1, 0.12, 1.3)}, {V3(-W2 - 0.05, 0, 1.0), V3(0.12, H2 * 2, 1.3)}, {V3(W2 + 0.05, 0, 1.0), V3(0.12, H2 * 2, 1.3)}}) do
      part(f, "GiltLip", e[2], CF(c + e[1]), GILT2, M.Metal)
    end
    for _, e in ipairs({{V3(0, H2 + 0.4, 1.62), V3(W2 * 2 + 1.0, 0.22, 0.1)}, {V3(0, -H2 - 0.4, 1.62), V3(W2 * 2 + 1.0, 0.22, 0.1)}, {V3(-W2 - 0.4, 0, 1.62), V3(0.22, H2 * 2 + 0.6, 0.1)}, {V3(W2 + 0.4, 0, 1.62), V3(0.22, H2 * 2 + 0.6, 0.1)}}) do
      part(f, "GiltBead", e[2], CF(c + e[1]), C(236, 196, 104), M.Foil)
    end
    for _, cr in ipairs({V3(-W2 - 0.4, H2 + 0.4, 1.5), V3(W2 + 0.4, H2 + 0.4, 1.5), V3(-W2 - 0.4, -H2 - 0.4, 1.5), V3(W2 + 0.4, -H2 - 0.4, 1.5)}) do ball(f, "GiltKnot", 1.15, c + cr, C(226, 180, 80), M.Metal) end
    ball(f, "GiltCrest", 1.0, c + V3(0, H2 + 0.75, 1.5), C(226, 180, 80), M.Metal)
    part(f, "Plaque", V3(3.4, 0.56, 0.1), CF(c + V3(0, -H2 - 0.4, 1.66)), C(64, 44, 26), M.Wood)
    W.label(f, "PlaqueText", CF(c + V3(0, -H2 - 0.4, 1.72)), 3.2, 0.5, ({"100 YEARS AGO", "50 YEARS AGO", "LAST YEAR"})[i], C(236, 200, 110), nil, Enum.NormalId.Back)
    f:SetAttribute("Canvas", c + V3(0, 0, 0.16))
  end
  return Hh
end

-- ===== build everything (Edit). Run in steps so Studio stays responsive =====
function W.build(step)
  local root = K.root()
  if step == "terrain" then W.purgeTerrain(); W.terrain(); return "terrain ok" end
  if step == "town" then
    for _, n in ipairs({"Square", "Fountain", "ClockTower", "Forge", "SoupTable", "Castle"}) do local o = root:FindFirstChild(n); if o then o:Destroy() end end
    W.square(root); task.wait(); W.fountain(root); task.wait(); W.tower(root); task.wait(); W.forge(root); task.wait(); W.soupTable(root); task.wait(); W.castle(root)
    return "town ok"
  end
  if step == "houses" then return W.houses(root) end
  if step == "dressing" then return W.dressing(root) end
  if step == "inside" then
    for _, n in ipairs({"Stairwell", "GearRoom", "Hall"}) do local o = root:FindFirstChild(n); if o then o:Destroy() end end
    W.stairwell(root); task.wait(); W.gearRoom(root); task.wait(); W.hall(root)
    return "inside ok"
  end
end
return W
