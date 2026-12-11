-- ReplicatedStorage.FFWorld (Claude, 12-11): builds the persistent world of "FISH FOOD" in workspace.FF (Edit mode) + terrain.
-- Sea level y = 0. The home harbor "Saltmere" faces south (+Z = open sea). The island lies south at z ~1250.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("FFCommon"):Clone())
local W = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local T = workspace.Terrain
local part, ball, cyl, wedge, tex = K.part, K.ball, K.cyl, K.wedge, K.tex
local BALL, CYLT = Enum.PartType.Ball, Enum.PartType.Cylinder

function W.restoreLight()
  local L = game:GetService("Lighting")
  L.ClockTime = 15.85
  local a = L:FindFirstChildOfClass("Atmosphere"); a.Density = 0.19; a.Haze = 1.02; a.Glare = 0.1; a.Offset = 0; a.Color = Color3.new(0.788, 0.749, 0.635); a.Decay = Color3.new(0.51, 0.58, 0.616)
  local cl = T:FindFirstChildOfClass("Clouds"); cl.Cover = 0.35; cl.Density = 0.52; cl.Color = Color3.new(0.89, 0.88, 0.87)
  T.WaterColor = Color3.new(0.2196, 0.4235, 0.4549); T.WaterTransparency = 0.34; T.WaterReflectance = 0.16; T.WaterWaveSize = 0.132; T.WaterWaveSpeed = 10.5
  local sky = L:FindFirstChildOfClass("Sky"); sky.StarCount = 0; sky.MoonAngularSize = 9; sky.SunAngularSize = 14
end

-- ===== terrain =====
local function fillChunks(x0, x1, z0, z1, y0, y1, mat, step)
  step = step or 1024
  local n = 0
  for x = x0, x1 - 1, step do
    for z = z0, z1 - 1, step do
      local sx, sz = math.min(step, x1 - x), math.min(step, z1 - z)
      T:FillBlock(CF(x + sx / 2, (y0 + y1) / 2, z + sz / 2), V3(sx, y1 - y0, sz), mat)
      n = n + 1
      if n % 6 == 0 then task.wait() end
    end
  end
end
W.fillChunks = fillChunks
function W.ocean()
  fillChunks(57000, 71000, -2200, 6200, -44, -40, M.Basalt)
  fillChunks(57000, 71000, -2200, 6200, -40, 0, M.Water)
  T:FillBlock(CF(K.O.night.X, -100, K.O.night.Z), V3(900, 120, 900), M.Water)
  T:FillBlock(CF(K.O.night.X, -164, K.O.night.Z), V3(900, 8, 900), M.Basalt)
  return "ocean"
end
-- remove every FF terrain material from the FF region (other worlds untouched)
function W.purgeTerrain()
  for x = 57000, 70999, 1024 do
    for z = -3200, 6199, 1024 do
      local r = Region3.new(V3(x, -200, z), V3(math.min(x + 1024, 71000), 600, math.min(z + 1024, 6200))):ExpandToGrid(4)
      for _, m in ipairs({M.Water, M.Basalt, M.Sand, M.Grass, M.LeafyGrass, M.Rock, M.Ground, M.Mud, M.Slate, M.Sandstone, M.Limestone, M.Cobblestone}) do T:ReplaceMaterial(r, 4, m, M.Air) end
      task.wait()
    end
  end
end
function W.purge() local f = workspace:FindFirstChild("FF"); if f then f:Destroy() end; W.purgeTerrain() end

-- coast: the town hill north of the quay, two headlands, hills behind
function W.coast()
  local qz = K.O.quay.Z
  for x = 61800, 66399, 1150 do T:FillBlock(CF(x + 575, 150, -2676), V3(1150, 400, 1248), M.Air); task.wait() end
  T:FillBlock(CF(64000, -19, qz - 600), V3(2600, 50, 1196), M.Ground)
  T:FillBlock(CF(64000, -26, qz + 120), V3(900, 8, 240), M.Sand)
  for _, row in ipairs({{-2100, 6}, {-2140, 16}, {-2178, 26}, {-2216, 36}, {-2254, 46}}) do
    T:FillBlock(CF(64000, (row[2] - 44) / 2 + 2, row[1] - 70), V3(1400, row[2] + 40, 120), M.Ground)
  end
  local hills = {{63600, -2560, 220, 200}, {64000, -2700, 300, 240}, {64450, -2560, 240, 190}, {63150, -2380, 260, 150}, {64900, -2380, 240, 140}, {62700, -2600, 300, 200}, {65400, -2600, 320, 220}}
  for _, h in ipairs(hills) do
    T:FillBall(V3(h[1], h[4] - h[3], h[2]), h[3], M.Grass)
    T:FillBall(V3(h[1] + 40, h[4] - h[3] - 30, h[2] + 60), h[3] * 0.8, M.Rock)
  end
  T:FillBall(V3(63480, -60, qz + 40), 150, M.Rock)
  T:FillBall(V3(63430, -40, qz - 30), 130, M.Grass)
  T:FillBall(V3(64560, -60, qz + 60), 150, M.Rock)
  T:FillBall(V3(64600, -40, qz - 10), 120, M.Grass)
  for x = 62000, 63300, 130 do T:FillBall(V3(x, -70, qz - 20 + ((x / 130) % 3) * 30), 110, M.Rock) end
  for x = 64750, 66200, 130 do T:FillBall(V3(x, -70, qz - 10 + ((x / 130) % 3) * 30), 110, M.Rock) end
  for x = 62000, 66200, 200 do if x < 63250 or x > 64750 then T:FillBall(V3(x, -30, qz - 160), 140, M.Grass) end end
  return "coast"
end

-- the island: crescent beach around a lagoon that opens north, a green peak behind, sea stacks
function W.island()
  local L = K.O.lagoon
  T:FillCylinder(CF(L.X, -22, L.Z), 8, 330, M.Sand)
  for t = 0, 359, 9 do
    if math.abs(t - 270) > 32 then
      local ang = rad(t)
      T:FillBall(V3(L.X + cos(ang) * 290, -150, L.Z + sin(ang) * 290), 158, M.Sand)
    end
    if t % 45 == 0 then task.wait() end
  end
  T:FillBall(V3(L.X, -200, L.Z + 580), 330, M.Grass)
  T:FillBall(V3(L.X + 170, -170, L.Z + 540), 260, M.Grass)
  T:FillBall(V3(L.X - 180, -175, L.Z + 530), 250, M.Grass)
  T:FillBall(V3(L.X + 40, -120, L.Z + 680), 230, M.Rock)
  T:FillBall(V3(L.X + 230, -150, L.Z + 640), 200, M.Rock)
  T:FillBall(V3(L.X - 250, -150, L.Z + 620), 190, M.Rock)
  T:FillBall(V3(L.X + 60, 40, L.Z + 640), 70, M.Rock)
  T:FillBall(V3(L.X - 40, -60, L.Z + 600), 210, M.LeafyGrass)
  T:FillBall(V3(L.X + 200, -90, L.Z + 560), 170, M.LeafyGrass)
  T:FillBall(V3(L.X - 220, -100, L.Z + 540), 160, M.LeafyGrass)
  for i = 0, 17 do local a = rad(i * 20); T:FillBall(V3(L.X + cos(a) * 345, -6, L.Z + sin(a) * 345), 16 + (i % 3) * 6, M.Rock) end
  local st = {{L.X - 520, L.Z - 360, 40, 70}, {L.X - 640, L.Z - 160, 30, 90}, {L.X + 540, L.Z - 300, 36, 60}, {L.X + 660, L.Z + 60, 44, 110}, {L.X - 720, L.Z + 200, 50, 80}}
  for _, s in ipairs(st) do
    T:FillCylinder(CF(s[1], s[4] / 2 - 20, s[2]), s[4] + 40, s[3], M.Rock)
    T:FillBall(V3(s[1], s[4] - 20, s[2]), s[3] * 0.9, M.Rock)
    T:FillBall(V3(s[1], s[4] - 6, s[2]), s[3] * 0.55, M.Grass)
  end
  return "island"
end

-- ===== props =====
local PLANK = C(196, 170, 136)
-- raft: logs lashed with rope, deck boards, cross planks; carve = {text, font, rot, col}; s = size (1 = 7.5 x 8 studs)
function W.raft(par, cf, o)
  o = o or {}
  local s = o.s or 1
  local m = K.model(o.name or "Raft", par)
  local logs = o.logs or 6
  local w = 1.25 * s
  local tint = o.tint or C(255, 255, 255)
  for i = 1, logs do
    local x = (i - (logs + 1) / 2) * w
    local len = (8 + ((i * 37) % 5) * 0.25) * s
    local p = part(m, "Log", V3(len, w * 0.98, w * 0.98), cf * CF(x, 0, ((i * 13) % 3 - 1) * 0.15 * s) * ANG(0, rad(90), 0), C(170, 140, 104), M.Wood, CYLT)
    tex(p, "drift", 3 * s, tint)
  end
  local deck = part(m, "Deck", V3(logs * w * 0.96, 0.3 * s, 6.2 * s), cf * CF(0, w * 0.45, 0), PLANK, M.WoodPlanks)
  tex(deck, "drift", 3.4 * s, tint)
  for _, z in ipairs({-3.4, 3.4}) do
    local b = part(m, "Cross", V3(logs * w + 0.6 * s, 0.5 * s, 0.9 * s), cf * CF(0, w * 0.55, z * s), C(150, 118, 84), M.Wood)
    tex(b, "drift", 2.5 * s, tint)
    for i = 1, logs, 2 do
      local x = (i - (logs + 1) / 2) * w
      part(m, "Lash", V3(0.35 * s, w * 1.1, 1.1 * s), cf * CF(x, w * 0.2, z * s), C(176, 150, 104), M.Fabric)
    end
  end
  m.PrimaryPart = deck
  if o.carve ~= false then
    local cv = o.carve or {}
    local g, t = K.label(deck, Enum.NormalId.Top, cv.text or "FISH\nFOOD", {font = cv.font or Enum.Font.PermanentMarker, col = cv.col or C(34, 18, 8), ppu = 26, li = 1, stroke = C(20, 10, 4), strokeT = 0.55})
    t.Rotation = cv.rot or 0
    t.TextTransparency = cv.tt or 0
    t.LineHeight = 0.86
    local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0.04, 0); pad.PaddingRight = UDim.new(0.04, 0); pad.PaddingTop = UDim.new(0.03, 0); pad.PaddingBottom = UDim.new(0.03, 0); pad.Parent = t
    local hl = t:Clone(); hl.TextColor3 = C(236, 214, 176); hl.TextTransparency = 0.45; hl.Position = UDim2.fromOffset(2, 2); hl.ZIndex = 0; hl.Parent = g
    t.ZIndex = 2
  end
  return m
end

-- the carving built letter group by letter group, so the last O can be half-done (frac 0..1 of its width).
-- Clip frame "OClip" (attribute W = full O width in px) is what the film animates.
function W.carvePartial(deck, frac, o)
  o = o or {}
  local TS = game:GetService("TextService")
  local font = o.font or Enum.Font.PermanentMarker
  local ppu = 26
  local g = Instance.new("SurfaceGui"); g.Name = "CarveGui"; g.Face = Enum.NormalId.Top; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = ppu
  g.LightInfluence = 1; g.ClipsDescendants = false
  local W0, H0 = deck.Size.X * ppu, deck.Size.Z * ppu
  local size = 120
  local function w(txt, sz) return TS:GetTextSize(txt, sz or size, font, Vector2.new(4000, 4000)).X end
  while size > 10 and (math.max(w("FISH"), w("FOOD")) > W0 * 0.86 or size * 2 * 0.86 > H0 * 0.9) do size = size - 2 end
  local lh = size * 0.86
  local y1 = H0 / 2 - lh + 2; local y2 = H0 / 2 - 2
  local function lab(par, txt, x, y, ww)
    local out = {}
    for k = 1, 2 do
      local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Text = txt; t.Font = font; t.TextSize = size; t.TextScaled = false
      t.TextXAlignment = Enum.TextXAlignment.Left; t.TextYAlignment = Enum.TextYAlignment.Top
      t.Size = UDim2.fromOffset(ww + 8, lh + 10)
      if k == 1 then t.Position = UDim2.fromOffset(x + 2, y + 2); t.TextColor3 = C(236, 214, 176); t.TextTransparency = 0.45; t.ZIndex = 1
      else t.Position = UDim2.fromOffset(x, y); t.TextColor3 = C(34, 18, 8); t.TextStrokeColor3 = C(20, 10, 4); t.TextStrokeTransparency = 0.55; t.ZIndex = 2 end
      t.Parent = par; out[k] = t
    end
    return out
  end
  lab(g, "FISH", (W0 - w("FISH")) / 2, y1, w("FISH"))
  local wl = w("FOOD"); local x2 = (W0 - wl) / 2
  local wFO, wFOO = w("FO"), w("FOO")
  lab(g, "FO", x2, y2, wFO)
  local clip = Instance.new("Frame"); clip.Name = "OClip"; clip.BackgroundTransparency = 1; clip.ClipsDescendants = true
  clip.Position = UDim2.fromOffset(x2 + wFO, y2 - 4); clip.Size = UDim2.fromOffset((wFOO - wFO) * frac, lh + 16)
  clip:SetAttribute("W", wFOO - wFO); clip.Parent = g
  local ls = lab(clip, "O", 0, 4, wFOO - wFO)
  g:SetAttribute("OX", x2 + wFO); g:SetAttribute("OY", y2); g:SetAttribute("Size", size); g:SetAttribute("W0", W0); g:SetAttribute("H0", H0)
  g.Parent = deck
  return g, clip
end

-- bunting string between two points: triangular pennants on a sagging line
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
    local p0, p1 = pt(u0), pt(u1)
    local d = p1 - p0
    local ln = part(par, "Line", V3(0.12, 0.12, d.Magnitude), CFrame.lookAt((p0 + p1) / 2, p1), C(240, 236, 220), M.Fabric); ln.CastShadow = false
    local mid = pt((u0 + u1) / 2)
    local fl = wedge(par, "Pennant", V3(0.08, fh, d.Magnitude * 0.82), CFrame.lookAt(mid, mid + d) * CF(0, -fh / 2 - 0.05, 0) * ANG(0, 0, rad(180)), BUNT[(i + (o.seed or 0)) % #BUNT + 1], M.Fabric)
    fl.CastShadow = false
  end
end

-- whitewashed house with terracotta roof, shutters, flower boxes; base = ground centre of the front wall, faces +Z
local WALLS = {C(250, 246, 236), C(250, 236, 205), C(246, 226, 214), C(226, 236, 246), C(244, 240, 222), C(238, 214, 182), C(250, 222, 196)}
local SHUT = {C(40, 110, 170), C(46, 140, 120), C(176, 60, 50), C(70, 90, 160), C(216, 150, 40), C(90, 130, 70)}
function W.house(par, base, w, d, h, seed)
  local m = K.model("House", par)
  local rng = Random.new(seed)
  local wall = WALLS[rng:NextInteger(1, #WALLS)]
  local sh = SHUT[rng:NextInteger(1, #SHUT)]
  local cf0 = CF(base) * CF(0, 0, -d / 2)
  local body = part(m, "Walls", V3(w, h, d), cf0 * CF(0, h / 2, 0), wall, M.Plaster)
  tex(body, "plaster", 9, wall)
  local plinth = part(m, "Plinth", V3(w + 0.4, 1.6, d + 0.4), cf0 * CF(0, 0.8, 0), C(190, 180, 164), M.Slate)
  tex(plinth, "quay", 6, C(220, 210, 196))
  local pitch = rad(28)
  local rl = (d / 2 + 1.4) / cos(pitch)
  local rh = math.tan(pitch) * d / 2
  for _, sz in ipairs({-1, 1}) do
    local r = part(m, "Roof", V3(w + 2.4, 0.7, rl), cf0 * CF(0, h + rh / 2 + 0.25, sz * d / 4) * ANG(sz * pitch, 0, 0), C(200, 96, 60), M.Slate)
    tex(r, "roof", 7, C(255, 255, 255), {Enum.NormalId.Top})
  end
  for _, sx in ipairs({-1, 1}) do
    for _, sz in ipairs({-1, 1}) do
      local g = wedge(m, "Gable", V3(0.6, rh, d / 2), cf0 * CF(sx * (w / 2 - 0.3), h + rh / 2, sz * d / 4) * ANG(0, sz > 0 and pi or 0, 0), wall, M.Plaster)
      tex(g, "plaster", 9, wall)
    end
  end
  part(m, "Ridge", V3(w + 2.6, 0.9, 0.9), cf0 * CF(0, h + rh + 0.3, 0), C(170, 80, 50), M.Slate, CYLT)
  local ch = part(m, "Chimney", V3(2.2, 5, 2.2), cf0 * CF(rng:NextNumber(-w / 3, w / 3), h + rh + 1.2, -d / 5), wall:Lerp(C(150, 120, 100), 0.3), M.Brick)
  tex(ch, "plaster", 6, wall)
  local floors = math.max(1, math.floor(h / 7))
  local cols = math.max(1, math.floor(w / 7))
  local doorCol = rng:NextInteger(1, cols)
  for f = 1, floors do
    for c = 1, cols do
      local x = -w / 2 + (c - 0.5) * (w / cols)
      local y = (f - 1) * 7 + 4.2
      if f == 1 and c == doorCol then
        part(m, "DoorFrame", V3(4.2, 6.6, 0.5), cf0 * CF(x, 3.3, d / 2 + 0.05), C(110, 76, 50), M.Wood)
        local dr = part(m, "Door", V3(3.4, 6.0, 0.4), cf0 * CF(x, 3.0, d / 2 + 0.18), sh:Lerp(C(80, 50, 30), 0.35), M.WoodPlanks)
        tex(dr, "drift", 3, sh:Lerp(C(255, 255, 255), 0.25), {Enum.NormalId.Front, Enum.NormalId.Back})
        ball(m, "Knob", 0.35, (cf0 * CF(x + 1.2, 3.0, d / 2 + 0.45)).Position, C(210, 170, 60), M.Metal)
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
          for k = -2, 2 do ball(m, "Leaf", 0.55, (cf0 * CF(x + k * 0.55 + 0.25, y - 1.0, d / 2 + 0.75)).Position, C(70, 140, 70), M.Grass) end
        end
      end
    end
  end
  if rng:NextNumber() < 0.45 then
    local ac = ({C(220, 60, 50), C(40, 110, 180), C(46, 150, 100), C(230, 150, 40)})[rng:NextInteger(1, 4)]
    for i = 0, math.floor(w / 1.5) - 1 do
      part(m, "Awning", V3(1.5, 0.15, 3.4), cf0 * CF(-w / 2 + 0.75 + i * 1.5, 7.2, d / 2 + 1.5) * ANG(rad(20), 0, 0), (i % 2 == 0) and ac or C(250, 248, 240), M.Fabric)
    end
  end
  return m
end

function W.lamp(par, pos, h)
  h = h or 9
  part(par, "LampPost", V3(0.5, h, 0.5), CF(pos + V3(0, h / 2, 0)), C(40, 40, 46), M.Metal)
  part(par, "LampArm", V3(2, 0.3, 0.3), CF(pos + V3(0.8, h - 0.4, 0)), C(40, 40, 46), M.Metal)
  local g = part(par, "Lamp", V3(0.9, 1.3, 0.9), CF(pos + V3(1.6, h - 1.2, 0)), C(255, 210, 120), M.Neon)
  g.CastShadow = false
  K.plight(g, C(255, 200, 120), 1.2, 16)
end

function W.flagPole(par, pos, h, col)
  part(par, "Pole", V3(0.45, h, 0.45), CF(pos + V3(0, h / 2, 0)), C(130, 96, 64), M.Wood)
  ball(par, "Finial", 0.8, pos + V3(0, h + 0.3, 0), C(220, 180, 70), M.Metal)
  local f = wedge(par, "Flag", V3(0.1, 2.6, 5.2), CF(pos + V3(0, h - 1.6, 2.6)) * ANG(0, 0, rad(180)), col, M.Fabric)
  f.CastShadow = false
end

function W.tree(par, pos, s, kind)
  s = s or 1
  if kind == "cypress" then
    part(par, "Trunk", V3(0.8, 3, 0.8) * s, CF(pos + V3(0, 1.5 * s, 0)), C(90, 64, 44), M.Wood)
    for i = 0, 3 do ball(par, "Cyp", (4.2 - i * 0.8) * s, pos + V3(0, (4 + i * 2.6) * s, 0), C(46, 92, 50):Lerp(C(70, 120, 60), i * 0.15), M.Grass) end
  else
    part(par, "Trunk", V3(1.1, 6, 1.1) * s, CF(pos + V3(0, 3 * s, 0)), C(100, 74, 50), M.Wood)
    for i = 1, 4 do ball(par, "Crown", (5.5 - i * 0.4) * s, pos + V3(((i * 7) % 3 - 1) * 1.6 * s, (6.5 + (i % 2) * 1.2) * s, ((i * 5) % 3 - 1) * 1.6 * s), C(76, 130, 64):Lerp(C(110, 150, 70), (i % 3) * 0.2), M.Grass) end
  end
end

function W.palm(par, pos, s, lean, yaw)
  s = s or 1
  local m = K.model("Palm", par)
  local dir = (CF() * ANG(0, rad(yaw or 0), 0)).LookVector
  local p = pos
  local n = 9
  for i = 1, n do
    local up = V3(0, 1, 0) + dir * (lean or 0.25) * (i / n) ^ 1.5
    local q = p + up.Unit * 2.6 * s
    local seg = cyl(m, "Trunk", p, q, (0.75 - i * 0.035) * s, C(150, 118, 84), M.Wood)
    tex(seg, "drift", 1.8 * s, C(200, 170, 130))
    p = q
  end
  for i = 1, 8 do
    local a = rad(i * 45 + (yaw or 0))
    local out = V3(cos(a), 0, sin(a))
    local q1 = p + out * 3.2 * s + V3(0, 0.9 * s, 0)
    local q2 = q1 + out * 3.4 * s + V3(0, -1.4 * s, 0)
    local q3 = q2 + out * 2.6 * s + V3(0, -2.2 * s, 0)
    for _, sg in ipairs({{p, q1, 1.5}, {q1, q2, 1.3}, {q2, q3, 0.9}}) do
      local d = sg[2] - sg[1]
      part(m, "Frond", V3(sg[3] * s, 0.15 * s, d.Magnitude + 0.3 * s), CFrame.lookAt((sg[1] + sg[2]) / 2, sg[2]), C(64, 140, 58):Lerp(C(110, 170, 70), (i % 3) * 0.2), M.Grass)
    end
  end
  for i = 1, 3 do ball(m, "Coconut", 0.9 * s, p + V3(cos(i * 2.1), -0.6, sin(i * 2.1)) * 0.9 * s, C(110, 80, 40), M.Wood) end
  return m
end

-- ===== the home harbor =====
function W.harbor()
  local root = K.root()
  local old = root:FindFirstChild("Harbor"); if old then old:Destroy() end
  local H = K.folder("Harbor", root)
  local qz = K.O.quay.Z
  local quay = part(H, "QuayWall", V3(860, 48, 16), CF(64000, -18, qz + 8), C(180, 170, 156), M.Slate)
  tex(quay, "quay", 9, C(230, 222, 210))
  local street = part(H, "Street", V3(900, 2, 46), CF(64000, 5, qz - 23), C(150, 136, 118), M.Cobblestone)
  part(H, "QuayCap", V3(860, 0.8, 3), CF(64000, 6.4, qz + 15), C(210, 200, 184), M.Slate)
  for x = 63640, 64360, 40 do
    if math.abs(x - 64000) > 12 then cyl(H, "Bollard", V3(x, 6, qz + 13), V3(x, 8.4, qz + 13), 0.8, C(50, 50, 56), M.Metal) end
  end
  local rows = {{-2100, 6}, {-2140, 16}, {-2178, 26}, {-2216, 36}, {-2254, 46}}
  for i = 2, #rows do
    local z, y = rows[i][1], rows[i][2]
    local rw = part(H, "Terrace", V3(760, y - rows[i - 1][2] + 0.6, 4), CF(64000, (y + rows[i - 1][2]) / 2, z + 18), C(176, 166, 150), M.Slate)
    tex(rw, "quay", 7, C(220, 210, 196))
    part(H, "TerraceTop", V3(760, 1, 10), CF(64000, y - 0.5, z + 13), C(150, 136, 118), M.Cobblestone)
  end
  local seed = 1
  for ri, row in ipairs(rows) do
    local z, y = row[1], row[2]
    local x = 63700 + ((ri * 13) % 9)
    while x < 64330 do
      local rng = Random.new(seed)
      local w = rng:NextInteger(12, 20)
      local h = (ri == 1) and rng:NextInteger(14, 21) or rng:NextInteger(10, 18)
      local d = rng:NextInteger(14, 18)
      local skip = (ri == 1 and math.abs(x + w / 2 - 64000) < 16) or (ri <= 2 and x < 63880)
      if not skip then W.house(H, V3(x + w / 2, y, z), w, d, h, seed) end
      x = x + w + rng:NextInteger(1, 5)
      seed = seed + 1
    end
    task.wait()
  end
  W.palace(H)
  W.pier(H)
  for x = 63660, 64340, 36 do W.lamp(H, V3(x, 6, qz - 2)) end
  for x = 63672, 64330, 30 do W.bunting(H, V3(x, 15, qz - 44), V3(x + 18, 13, qz - 3), {seed = x}) end
  for x = 63660, 64320, 44 do W.bunting(H, V3(x, 13.5, qz - 2), V3(x + 44, 13.5, qz - 2), {seed = x + 3}) end
  for x = 63680, 64320, 64 do W.flagPole(H, V3(x, 6, qz + 6), 18, BUNT[(x / 64) % #BUNT + 1]) end
  W.lighthouse(H, V3(64600, 50, qz - 20))
  local rng = Random.new(5)
  for i = 1, 420 do
    local px, pz = rng:NextNumber(63200, 64900), rng:NextNumber(qz - 700, qz - 230)
    local res = workspace:Raycast(V3(px, 400, pz), V3(0, -500, 0))
    if res and res.Instance == T and res.Material ~= M.Water and res.Position.Y > 40 then W.tree(H, res.Position, rng:NextNumber(1.6, 3.0), (i % 3 == 0) and "cypress" or nil) end
    if i % 30 == 0 then task.wait() end
  end
  W.boats(H)
  return "harbor"
end

function W.pier(H)
  local qz = K.O.quay.Z
  local P = K.folder("Pier", H)
  local z0, z1 = qz + 16, K.O.pierEnd.Z
  local len = z1 - z0
  local deck = part(P, "Deck", V3(12, 1, len), CF(64000, 4.5, (z0 + z1) / 2), PLANK, M.WoodPlanks)
  tex(deck, "drift", 5, C(255, 236, 210), {Enum.NormalId.Top})
  local tip = part(P, "TipDeck", V3(20, 1, 14), CF(64000, 4.5, z1 - 7), PLANK, M.WoodPlanks)
  tex(tip, "drift", 5, C(255, 236, 210), {Enum.NormalId.Top})
  for z = z0 + 4, z1, 10 do
    for _, sx in ipairs({-1, 1}) do
      local p = cyl(P, "Post", V3(64000 + sx * 6.2, -30, z), V3(64000 + sx * 6.2, 6.2, z), 0.7, C(92, 70, 52), M.Wood)
      tex(p, "drift", 3, C(170, 140, 110))
    end
    part(P, "Beam", V3(13.4, 0.8, 0.8), CF(64000, 3.6, z), C(100, 76, 54), M.Wood)
  end
  for _, sx in ipairs({-1, 1}) do
    part(P, "Rail", V3(0.4, 0.4, len), CF(64000 + sx * 6.1, 7.4, (z0 + z1) / 2), C(120, 90, 62), M.Wood)
    for z = z0 + 4, z1 - 14, 10 do W.flagPole(P, V3(64000 + sx * 6.2, 5, z + 5), 14, BUNT[((z / 10) + sx) % #BUNT + 1]) end
  end
  for z = z0 + 9, z1 - 20, 20 do
    W.bunting(P, V3(63993.8, 18.5, z), V3(63993.8, 18.5, z + 20), {seed = z})
    W.bunting(P, V3(64006.2, 18.5, z), V3(64006.2, 18.5, z + 20), {seed = z + 2})
    W.bunting(P, V3(63993.8, 18.5, z), V3(64006.2, 18.5, z + 20), {seed = z + 4, sag = 2.5})
  end
  for i = 0, 3 do part(P, "Step", V3(8, 0.8, 2), CF(64000, 3.4 - i * 1.0, z1 + 1 + i * 2), PLANK, M.WoodPlanks) end
  W.lamp(P, V3(63991, 5, z1 - 2), 8); W.lamp(P, V3(64009, 5, z1 - 2), 8)
  return P
end

function W.palace(H)
  local P = K.folder("Palace", H)
  local base = V3(63790, 6, -2100)
  local stone = C(214, 200, 176)
  local function st(name, size, cf) local p = part(P, name, size, cf, stone, M.Slate); tex(p, "quay", 5, C(255, 246, 230)); return p end
  local function pl(name, size, cf) local p = part(P, name, size, cf, C(246, 232, 206), M.Plaster); tex(p, "plaster", 12, C(252, 240, 216)); return p end
  pl("Keep", V3(110, 58, 60), CF(base + V3(0, 29, -30)))
  st("TowerW", V3(22, 78, 22), CF(base + V3(-58, 39, -12)))
  st("TowerE", V3(22, 78, 22), CF(base + V3(58, 39, -12)))
  for _, sx in ipairs({-1, 1}) do
    for i = 0, 5 do
      local r = (13 - i * 2.2)
      part(P, "SpireRing", V3(4, r * 2, r * 2), CF(base + V3(sx * 58, 80 + i * 4, -12)) * ANG(0, 0, rad(90)), C(52, 84, 160):Lerp(C(80, 120, 200), i * 0.1), M.Slate, CYLT)
    end
    W.flagPole(P, V3(base.X + sx * 58, 104, base.Z - 12), 14, C(200, 40, 50))
  end
  for x = -54, 54, 6 do st("Merlon", V3(3.4, 4, 3.4), CF(base + V3(x, 60, 0))) end
  local by = 30
  st("BalconyFloor", V3(34, 2, 12), CF(base + V3(10, by - 1, 6)))
  local marble = C(238, 230, 214)
  for x = -6, 26, 2.0 do
    local b0 = base + V3(x, by, 11.4)
    part(P, "BalBase", V3(1.2, 0.35, 1.2), CF(b0 + V3(0, 0.18, 0)), marble, M.Marble)
    part(P, "BalFoot", V3(0.5, 0.8, 0.8), CF(b0 + V3(0, 0.6, 0)) * ANG(0, 0, rad(90)), marble, M.Marble, CYLT)
    ball(P, "BalBelly", 1.05, b0 + V3(0, 1.25, 0), marble, M.Marble)
    part(P, "BalNeck", V3(0.9, 0.42, 0.42), CF(b0 + V3(0, 2.0, 0)) * ANG(0, 0, rad(90)), marble, M.Marble, CYLT)
    ball(P, "BalRing", 0.62, b0 + V3(0, 2.4, 0), marble, M.Marble)
    part(P, "BalCap", V3(1.0, 0.3, 1.0), CF(b0 + V3(0, 2.72, 0)), marble, M.Marble)
  end
  part(P, "Rail", V3(34.6, 0.6, 1.7), CF(base + V3(10, by + 3.2, 11.4)), marble, M.Marble)
  part(P, "RailMould", V3(35, 0.3, 1.9), CF(base + V3(10, by + 2.85, 11.4)), marble, M.Marble)
  for _, x in ipairs({-7.2, 27.2}) do st("Newel", V3(1.8, 4.2, 1.8), CF(base + V3(x, by + 2.1, 11.4))); ball(P, "NewelBall", 1.4, base + V3(x, by + 4.9, 11.4), C(236, 196, 90), M.Metal) end
  st("BalconyCorbel", V3(34, 2.4, 3), CF(base + V3(10, by - 2.6, 10.6)))
  for x = -4, 24, 4 do wedge(P, "Corbel", V3(1.4, 3, 3), CF(base + V3(x, by - 4.6, 10.2)) * ANG(0, 0, 0), stone, M.Slate) end
  for _, x in ipairs({0, 20}) do
    part(P, "BalconyBanner", V3(7, 13, 0.3), CF(base + V3(x, by + 8, 0.5)), C(176, 26, 40), M.Fabric)
    part(P, "BalconyBannerTrim", V3(7.4, 0.8, 0.4), CF(base + V3(x, by + 14.4, 0.6)), C(236, 190, 70), M.Fabric)
    part(P, "BalconyCrest", V3(3.4, 3.4, 0.2), CF(base + V3(x, by + 9, 0.8)) * ANG(0, 0, rad(45)), C(240, 200, 80), M.Fabric)
  end
  part(P, "BalconyDoor", V3(10, 14, 0.4), CF(base + V3(10, by + 7, 0.3)), C(150, 24, 36), M.Fabric)
  part(P, "BalconyDoorCrest", V3(5, 5, 0.2), CF(base + V3(10, by + 8.5, 0.55)) * ANG(0, 0, rad(45)), C(236, 190, 70), M.Fabric)
  part(P, "BalconyDoorCrest2", V3(3.2, 3.2, 0.2), CF(base + V3(10, by + 8.5, 0.7)) * ANG(0, 0, rad(45)), C(150, 24, 36), M.Fabric)
  for k = 0, 4 do part(P, "BalconyDoorStripe", V3(0.4, 14, 0.2), CF(base + V3(5.6 + k * 2.2, by + 7, 0.5)), C(200, 150, 50), M.Fabric) end
  part(P, "BalconyArch", V3(10, 1.4, 0.8), CF(base + V3(10, by + 12.4, 0.5)), C(220, 200, 160), M.Marble)
  for _, x in ipairs({-6, 26}) do cyl(P, "Column", base + V3(x, by, 1.5), base + V3(x, by + 16, 1.5), 1.2, C(240, 232, 214), M.Marble) end
  part(P, "Canopy", V3(36, 1, 14), CF(base + V3(10, by + 16.5, 5)) * ANG(rad(-10), 0, 0), C(176, 30, 44), M.Fabric)
  for x = -8, 28, 3 do wedge(P, "Valance", V3(0.1, 1.6, 3), CF(base + V3(x, by + 15.2, 12.2)) * ANG(0, rad(90), rad(180)), (x % 6 == 0) and C(230, 180, 60) or C(176, 30, 44), M.Fabric) end
  for _, x in ipairs({-30, -16, 36, 48}) do
    part(P, "Banner", V3(7, 22, 0.3), CF(base + V3(x, 40, 0.4)), C(170, 28, 40), M.Fabric)
    part(P, "BannerTrim", V3(7.4, 1, 0.4), CF(base + V3(x, 51, 0.5)), C(230, 184, 60), M.Fabric)
    part(P, "BannerCrest", V3(4, 4, 0.2), CF(base + V3(x, 42, 0.7)) * ANG(0, 0, rad(45)), C(240, 196, 70), M.Fabric)
  end
  st("Arch", V3(16, 20, 4), CF(base + V3(-24, 10, 1)))
  part(P, "Door", V3(10, 15, 0.5), CF(base + V3(-24, 7.5, 3.2)), C(90, 54, 34), M.WoodPlanks)
  for _, x in ipairs({-44, -30, 40, 50}) do for _, y in ipairs({20, 36}) do part(P, "Win", V3(4, 7, 0.4), CF(base + V3(x, y, 0.3)), C(60, 56, 70), M.Glass) end end
  return P
end

function W.lighthouse(H, pos)
  local P = K.folder("Lighthouse", H)
  for i = 0, 7 do
    local r = 9 - i * 0.5
    part(P, "Tower", V3(6, r * 2, r * 2), CF(pos + V3(0, 3 + i * 6, 0)) * ANG(0, 0, rad(90)), (i % 2 == 0) and C(245, 242, 236) or C(200, 50, 50), M.Plaster, CYLT)
  end
  part(P, "Gallery", V3(1, 15, 15), CF(pos + V3(0, 50, 0)) * ANG(0, 0, rad(90)), C(50, 50, 56), M.Metal, CYLT)
  local lamp = part(P, "Lamp", V3(7, 7, 7), CF(pos + V3(0, 54.5, 0)), C(255, 236, 170), M.Neon, BALL)
  K.plight(lamp, C(255, 230, 160), 3, 60)
  part(P, "Cap", V3(4, 10, 10), CF(pos + V3(0, 59, 0)) * ANG(0, 0, rad(90)), C(40, 40, 48), M.Metal, CYLT)
  return P
end

-- place a model so its bounding-box bottom sits at y (keeps its own rotation, adds yaw)
function W.placeOn(m, pos, yaw, sink)
  local pv = m:GetPivot()
  local rot = pv - pv.Position
  m:PivotTo(CF(pos) * ANG(0, rad(yaw or 0), 0) * rot)
  local cf, sz = m:GetBoundingBox()
  m:PivotTo(m:GetPivot() + V3(0, pos.Y - (cf.Position.Y - sz.Y / 2) - (sink or 0), 0))
end

function W.boats(H)
  local P = K.folder("Boats", H)
  local src = workspace.Bank.Props:FindFirstChild("Rowboat")
  local spots = {{63962, -2010, 20}, {64040, -2000, -15}, {63930, -1960, 40}, {64072, -1940, -30}, {63900, -2025, 80}, {64110, -2028, -80}, {63950, -1900, 10}, {64062, -1880, -20}, {64160, -1990, 60}, {63850, -1985, -60}}
  if src then
    for _, s in ipairs(spots) do
      local b = src:Clone(); b.Parent = P
      b:ScaleTo(b:GetScale() * 1.5)
      W.placeOn(b, V3(s[1], 0, s[2]), s[3], 1.4)
    end
  end
  local ship = workspace.Bank.Worlds.Harbor.Set:FindFirstChild("The Kestrel")
  if ship then
    local s = ship:Clone(); s.Parent = P
    W.placeOn(s, V3(64200, 0, -2002), 90, 5)
  end
  return P
end

-- ===== island set: palms, driftwood huts, the raft fence, canoes, nets =====
local FONTS = {Enum.Font.PermanentMarker, Enum.Font.IndieFlower, Enum.Font.Kalam, Enum.Font.PatrickHand, Enum.Font.AmaticSC, Enum.Font.SpecialElite, Enum.Font.Fondamento, Enum.Font.Bangers, Enum.Font.LuckiestGuy, Enum.Font.Cartoon, Enum.Font.Antique, Enum.Font.GrenzeGotisch, Enum.Font.Garamond, Enum.Font.Creepster}
W.FONTS = FONTS
local function ground(x, z)
  local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = {T}
  local res = workspace:Raycast(V3(x, 400, z), V3(0, -600, 0), params)
  if res then return res.Position, res.Material end
  return V3(x, 0, z), M.Air
end
W.ground = ground
function W.hut(par, pos, yaw, s, seed)
  s = s or 1
  local m = K.model("Hut", par)
  local cf = CF(pos) * ANG(0, rad(yaw), 0)
  local rng = Random.new(seed or 1)
  for _, p in ipairs({{-5, -4}, {5, -4}, {-5, 4}, {5, 4}}) do
    local post = part(m, "Stilt", V3(0.9, 6, 0.9) * s, cf * CF(p[1] * s, 1.5 * s, p[2] * s), C(150, 120, 90), M.Wood)
    tex(post, "drift", 2 * s, C(210, 190, 160))
  end
  local floor = part(m, "Floor", V3(12, 0.6, 10) * s, cf * CF(0, 4.6 * s, 0), C(180, 150, 110), M.WoodPlanks)
  tex(floor, "drift", 3 * s, C(230, 210, 180))
  for _, sx in ipairs({-1, 1}) do
    local w = part(m, "Wall", V3(0.5, 5.5, 10) * s, cf * CF(sx * 5.75 * s, 7.6 * s, 0), C(170, 140, 104), M.WoodPlanks)
    tex(w, "drift", 2.6 * s, C(220, 200, 170))
  end
  local back = part(m, "Back", V3(12, 5.5, 0.5) * s, cf * CF(0, 7.6 * s, 4.75 * s), C(170, 140, 104), M.WoodPlanks)
  tex(back, "drift", 2.6 * s, C(220, 200, 170))
  for _, sx in ipairs({-1, 1}) do
    local f = part(m, "FrontPanel", V3(3.6, 5.5, 0.5) * s, cf * CF(sx * 4.2 * s, 7.6 * s, -4.75 * s), C(170, 140, 104), M.WoodPlanks)
    tex(f, "drift", 2.6 * s, C(220, 200, 170))
  end
  local pitch = rad(36)
  for _, sx in ipairs({-1, 1}) do
    local r = part(m, "Thatch", V3(7.8, 0.9, 13.4) * s, cf * CF(sx * 3.2 * s, 12.6 * s, 0) * ANG(0, 0, -sx * pitch), C(214, 180, 110), M.Fabric)
    tex(r, "thatch", 4 * s, C(255, 236, 190))
  end
  for _, sz in ipairs({-1, 1}) do
    local g = wedge(m, "Gable", V3(0.4, 4.4, 6) * s, cf * CF(0, 12.5 * s, sz * 4.9 * s) * ANG(0, rad(90), 0), C(170, 140, 104), M.WoodPlanks)
    local g2 = wedge(m, "Gable", V3(0.4, 4.4, 6) * s, cf * CF(0, 12.5 * s, sz * 4.9 * s) * ANG(0, rad(-90), 0), C(170, 140, 104), M.WoodPlanks)
  end
  -- ladder, hanging net and shells
  for i = 0, 4 do part(m, "Rung", V3(3, 0.3, 0.3) * s, cf * CF(0, (0.6 + i * 0.9) * s, -6.2 * s), C(140, 110, 80), M.Wood) end
  for _, sx in ipairs({-1, 1}) do part(m, "LadderRail", V3(0.3, 5, 0.3) * s, cf * CF(sx * 1.5 * s, 2.5 * s, -6.2 * s), C(140, 110, 80), M.Wood) end
  local net = part(m, "Net", V3(4, 3.4, 0.1) * s, cf * CF(4.2 * s, 8 * s, -5.1 * s), C(200, 190, 160), M.Fabric)
  net.Transparency = 0.35
  for i = 1, 4 do ball(m, "Shell", 0.5 * s, (cf * CF((-4 + i * 1.6) * s, 10.2 * s, -5.2 * s)).Position, ({C(250, 220, 210), C(240, 160, 150), C(120, 200, 210), C(250, 240, 220)})[i], M.SmoothPlastic) end
  -- a flag of a kid's raft colours on top
  W.flagPole(m, (cf * CF(0, 14.5 * s, 0)).Position, 5 * s, BUNT[rng:NextInteger(1, #BUNT)])
  return m
end
-- the raft fence: old rafts stood upright side by side along the top of the beach, FISH FOOD carved on each in a different hand
function W.raftFence(par, pts, o)
  o = o or {}
  local f = K.folder("RaftFence", par)
  local rng = Random.new(o.seed or 9)
  local idx = 0
  for i = 1, #pts - 1 do
    local a, b = pts[i], pts[i + 1]
    local d = b - a
    local n = math.floor(d.Magnitude / 8.6)
    for k = 0, n - 1 do
      idx = idx + 1
      local u = (k + 0.5) / n
      local p = a:Lerp(b, u)
      local g = ground(p.X, p.Z)
      local yaw = math.atan2(d.X, d.Z)
      local face = CFrame.lookAt(V3(), V3(-d.Z, 0, d.X)).LookVector
      local age = rng:NextNumber()
      local tint = C(255, 255, 255):Lerp(C(150, 150, 150), age * 0.6)
      local cf = CF(g + V3(0, 4.2, 0)) * CFrame.fromMatrix(V3(), d.Unit, V3(0, 1, 0)) * ANG(rad(90 + rng:NextNumber(-6, 6)), 0, rad(rng:NextNumber(-3, 3)))
      local font = FONTS[(idx % #FONTS) + 1]
      local r = W.raft(f, cf, {name = "OldRaft", s = rng:NextNumber(0.92, 1.12), logs = rng:NextInteger(5, 7), tint = tint, carve = {font = font, rot = 90 + rng:NextNumber(-8, 8), col = C(48, 30, 18):Lerp(C(90, 70, 50), age), tt = age * 0.25}})
      if idx % 6 == 0 then task.wait() end
    end
  end
  -- posts and a rope rail
  return f
end
function W.canoe(par, cf, col)
  local m = K.model("Canoe", par)
  local hull = part(m, "Hull", V3(3, 1.6, 14), cf, col or C(150, 100, 60), M.Wood)
  tex(hull, "drift", 3, C(230, 200, 170))
  for _, sz in ipairs({-1, 1}) do wedge(m, "Bow", V3(3, 1.6, 3), cf * CF(0, 0, sz * 8.5) * ANG(0, sz > 0 and 0 or math.pi, 0), col or C(150, 100, 60), M.Wood) end
  part(m, "Paddle", V3(0.3, 0.2, 7), cf * CF(1, 1, 0) * ANG(0, rad(10), 0), C(180, 150, 110), M.Wood)
  return m
end
function W.islandSet()
  local root = K.root()
  local old = root:FindFirstChild("Island"); if old then old:Destroy() end
  local I = K.folder("Island", root)
  local L = K.O.lagoon
  local rng = Random.new(31)
  -- palms on the beach ring and the slopes
  local np = 0
  for i = 1, 1400 do
    local a = rng:NextNumber(0, math.pi * 2)
    local rr = rng:NextNumber(300, 700)
    local x, z = L.X + math.cos(a) * rr, L.Z + math.sin(a) * rr
    local g, mat = ground(x, z)
    if g.Y > 4 and mat ~= M.Water and mat ~= M.Rock and np < 520 then
      if rng:NextNumber() < 0.6 then W.palm(I, g, rng:NextNumber(1.1, 1.7), rng:NextNumber(0.1, 0.5), rng:NextNumber(0, 360)); np = np + 1
      else for k = 1, 3 do ball(I, "Bush", rng:NextNumber(8, 16), g + V3(rng:NextNumber(-6, 6), rng:NextNumber(0, 3), rng:NextNumber(-6, 6)), C(52, 118, 54):Lerp(C(110, 160, 70), rng:NextNumber()), M.Grass) end end
    end
    if i % 30 == 0 then task.wait() end
  end
  -- the village: huts on stilts around the south beach, facing the lagoon
  local V = K.folder("Village", I)
  for i = 0, 13 do
    local a = rad(52 + i * 5.8 + rng:NextNumber(-1, 1))
    local rr = 304 + rng:NextNumber(-6, 6)
    local x, z = L.X + math.cos(a) * rr, L.Z + math.sin(a) * rr
    local g = ground(x, z)
    if g.Y > 1 then W.hut(V, g, math.deg(math.atan2(L.X - x, L.Z - z)) + 180, rng:NextNumber(1.1, 1.4), i) end
  end
  -- the raft fence along the top of the south beach (an arc)
  local pts = {}
  for a = 34, 146, 5 do local ang = rad(a); pts[#pts + 1] = V3(L.X + math.cos(ang) * 270, 0, L.Z + math.sin(ang) * 270) end
  W.raftFence(I, pts)
  -- canoes, campfire, drying nets on the sand
  for i = 1, 8 do
    local a = rad(40 + i * 13)
    local x, z = L.X + math.cos(a) * 238, L.Z + math.sin(a) * 238
    local g = ground(x, z)
    W.canoe(I, CF(g + V3(0, 0.8, 0)) * ANG(0, a, 0), ({C(150, 100, 60), C(60, 120, 150), C(170, 70, 50)})[(i % 3) + 1])
  end
  return "island set palms " .. np
end

return W
