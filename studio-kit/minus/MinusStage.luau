-- ServerStorage.MinusStage (Claude, 12-08): staging for "MY MINUS ONE SWORD BROKE THEM ALL." Requires Stager helpers.
local G = require(game.ServerStorage.Stager)
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end
local S = G.SHOTS
local C, M = Color3.fromRGB, Enum.Material
local V3, CF = Vector3.new, CFrame.new
local rad = math.rad
local function stage() return workspace.Stage end
local function hip(m) local hum = m:FindFirstChildOfClass("Humanoid"); m:SetAttribute("Hip", hum.HipHeight + m.HumanoidRootPart.Size.Y / 2); return m end
local function castAt(name, as, x, z, yaw, y) local m = G.cast(name, x, z, yaw, as, y); return hip(m) end
-- ===== Bank FX clone =====
function G.bfx(name, as, cf, scale)
  local m = workspace.Bank.FX[name]:Clone(); m.Name = as or name
  if scale and scale ~= 1 then
    m:ScaleTo(scale)
    for _, d in ipairs(m:GetDescendants()) do
      if d:IsA("ParticleEmitter") then
        local kps = {}; for _, kp in ipairs(d.Size.Keypoints) do table.insert(kps, NumberSequenceKeypoint.new(kp.Time, kp.Value * scale, kp.Envelope * scale)) end
        d.Size = NumberSequence.new(kps); d.Speed = NumberRange.new(d.Speed.Min * scale, d.Speed.Max * scale)
      end
    end
  end
  m:PivotTo(cf); m.Parent = stage(); return m
end
-- ===== world-space tags (SurfaceGui, so they can turn) =====
local TAG = {
  grey = {bg = {C(96, 100, 112), C(52, 54, 64)}, fg = C(255, 255, 255), st = C(20, 20, 26)},
  green = {bg = {C(110, 225, 120), C(30, 130, 60)}, fg = C(255, 255, 255), st = C(10, 50, 20)},
  blue = {bg = {C(70, 150, 255), C(24, 60, 180)}, fg = C(255, 255, 255), st = C(10, 24, 70)},
  purple = {bg = {C(190, 110, 255), C(90, 30, 170)}, fg = C(255, 255, 255), st = C(40, 10, 70)},
  gold = {bg = {C(255, 236, 150), C(220, 140, 20)}, fg = C(255, 255, 255), st = C(100, 50, 0)},
  rainbow = {rainbow = true, fg = C(255, 255, 255), st = C(30, 10, 50)},
  red = {bg = {C(235, 40, 50), C(90, 0, 10)}, fg = C(255, 255, 255), st = C(30, 0, 4)},
  ancient = {bg = {C(255, 246, 200), C(240, 170, 40)}, fg = C(80, 30, 0), st = C(255, 255, 255)},
  void = {bg = {C(34, 30, 44), C(0, 0, 0)}, fg = C(255, 255, 255), st = C(255, 255, 255)},
}
function G.stag(name, text, style, w, h)
  local st = TAG[style] or TAG.grey
  local p = G.part(name, V3(w, h, 0.05), CF(0, -300, 0), C(0, 0, 0)); p.Transparency = 1; p.CastShadow = false
  p:SetAttribute("W", w); p:SetAttribute("H", h); p:SetAttribute("Style", style)
  local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(100 * w / h, 100); sg.LightInfluence = 0
  sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.AlwaysOnTop = false; sg.MaxDistance = 4000
  local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = C(255, 255, 255); fr.BorderSizePixel = 0; fr.Parent = sg
  local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0.3, 0); cr.Parent = fr
  local us = Instance.new("UIStroke"); us.Thickness = 5; us.Color = st.st; us.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; us.Parent = fr
  local gr = Instance.new("UIGradient"); gr.Rotation = 90
  if st.rainbow then
    gr.Rotation = 0
    gr.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C(255, 70, 90)), ColorSequenceKeypoint.new(0.2, C(255, 170, 50)), ColorSequenceKeypoint.new(0.4, C(255, 240, 80)),
      ColorSequenceKeypoint.new(0.6, C(80, 230, 120)), ColorSequenceKeypoint.new(0.8, C(70, 150, 255)), ColorSequenceKeypoint.new(1, C(190, 90, 255))})
  else gr.Color = ColorSequence.new(st.bg[1], st.bg[2]) end
  gr.Parent = fr
  local tl = Instance.new("TextLabel"); tl.Name = "Txt"; tl.Size = UDim2.fromScale(0.9, 0.8); tl.Position = UDim2.fromScale(0.05, 0.1); tl.BackgroundTransparency = 1
  tl.Text = text; tl.TextScaled = true; tl.Font = Enum.Font.FredokaOne; tl.TextColor3 = st.fg; tl.Parent = fr
  local ts = Instance.new("UIStroke"); ts.Thickness = 4; ts.Color = st.st; ts.Parent = tl
  sg.Parent = p
  -- back face too (tags seen from behind still read)
  local sg2 = sg:Clone(); sg2.Face = Enum.NormalId.Back; sg2.Parent = p
  return p
end
-- ===== swords =====
G.SWA = 210 -- sword axis = arm line tilted 30 deg forward
local SW = {
  kid = {len = 3.0, wid = 0.42, blade = {C(132, 134, 140), M.Slate}, edge = {C(70, 40, 36), M.Slate}, grip = C(70, 46, 30), guard = {C(110, 100, 86), M.CorrodedMetal}},
  blue = {len = 2.7, wid = 0.4, blade = {C(80, 150, 255), M.Glass}, edge = {C(150, 210, 255), M.Neon}, grip = C(30, 40, 80), guard = {C(200, 210, 230), M.Metal}},
  purple = {len = 3.6, wid = 0.46, blade = {C(150, 80, 230), M.Glass}, edge = {C(210, 140, 255), M.Neon}, grip = C(50, 20, 60), guard = {C(60, 40, 80), M.Metal}},
  gold = {len = 4.8, wid = 0.6, blade = {C(255, 205, 70), M.Foil}, edge = {C(255, 240, 160), M.Neon}, grip = C(90, 40, 20), guard = {C(255, 200, 60), M.Foil}},
  steel = {len = 3.2, wid = 0.42, blade = {C(178, 184, 196), M.Metal}, edge = {C(225, 230, 240), M.Metal}, grip = C(60, 40, 30), guard = {C(120, 120, 130), M.Metal}},
  crowd = {len = 2.8, wid = 0.36, blade = {C(170, 176, 186), M.Metal}, edge = {C(215, 220, 230), M.Metal}, grip = C(80, 52, 30), guard = {C(130, 110, 80), M.Metal}},
  void = {len = 4.4, wid = 0.55, blade = {C(18, 16, 24), M.Glass}, edge = {C(255, 255, 255), M.Neon}, grip = C(10, 10, 10), guard = {C(240, 240, 250), M.Neon}},
}
local function wpart(name, size, cf, col, mat, parent, hand, shape)
  local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat
  if shape then p.Shape = shape end
  p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true; p.Anchored = false; p.CastShadow = true
  local w = Instance.new("WeldConstraint"); w.Part0 = hand; w.Part1 = p; w.Parent = p; p.Parent = parent
  return p
end
function G.sword(m, style, scale)
  local hand = m:FindFirstChild("RightHand"); if not hand then return end
  local sp = SW[style]; local s = scale or 1
  local L, W = sp.len * s, sp.wid * s
  local base = hand.CFrame * CF(0, -0.32, 0) * CFrame.Angles(rad(G.SWA), 0, 0)
  local f = Instance.new("Model"); f.Name = "Sword"; f:SetAttribute("Style", style); f:SetAttribute("Len", L); f.Parent = m
  wpart("Grip", V3(0.2 * s, 0.9 * s, 0.2 * s), base, sp.grip, M.Fabric, f, hand)
  wpart("Pommel", V3(0.36 * s, 0.36 * s, 0.36 * s), base * CF(0, -0.55 * s, 0), sp.guard[1], sp.guard[2], f, hand, Enum.PartType.Ball)
  wpart("Guard", V3(1.25 * s, 0.2 * s, 0.32 * s), base * CF(0, 0.52 * s, 0), sp.guard[1], sp.guard[2], f, hand)
  local b = wpart("Blade", V3(W, L, 0.12 * s), base * CF(0, 0.62 * s + L / 2, 0), sp.blade[1], sp.blade[2], f, hand)
  wpart("Edge", V3(W * 0.22, L * 0.9, 0.14 * s), base * CF(0, 0.62 * s + L * 0.47, 0), sp.edge[1], sp.edge[2], f, hand)
  local tip = wpart("Tip", V3(0.12 * s, W * 0.72, W * 0.72), base * CF(0, 0.62 * s + L + W * 0.2, 0) * CFrame.Angles(rad(45), 0, 0), sp.blade[1], sp.blade[2], f, hand)
  tip:SetAttribute("Blade", true); b:SetAttribute("Blade", true)
  if style == "gold" or style == "void" or style == "purple" or style == "blue" then
    local pe = Instance.new("ParticleEmitter"); pe.Name = "Glint"; pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    pe.Color = ColorSequence.new(sp.edge[1]); pe.LightEmission = 1; pe.Size = NumberSequence.new(0.35 * s, 0); pe.Lifetime = NumberRange.new(0.5, 0.9)
    pe.Rate = (style == "gold" or style == "void") and 18 or 8; pe.Speed = NumberRange.new(0.3, 1); pe.SpreadAngle = Vector2.new(180, 180); pe.Parent = b
    local l = Instance.new("PointLight"); l.Color = sp.edge[1]; l.Range = 10 * s; l.Brightness = (style == "gold") and 2 or 1.2; l.Parent = b
  end
  return f
end
-- loose pieces (animated by the shot): shards of a broken blade, gold rain
function G.shards(prefix, n, col, mat, size, neonEvery)
  for i = 1, n do
    local sz = size * (0.6 + 0.8 * ((i * 37 % 11) / 10))
    local p = G.part(prefix .. i, V3(sz * 0.35, sz, sz * 0.12), CF(0, -300, 0), col, (neonEvery and i % neonEvery == 0) and M.Neon or mat)
    p.CastShadow = false
  end
end
function G.half(name, style, len)
  local sp = SW[style]
  local m = Instance.new("Model"); m.Name = name
  local b = G.part("B", V3(sp.wid, len, 0.12), CF(0, -300, 0), sp.blade[1], sp.blade[2], nil, m)
  local e = G.part("E", V3(sp.wid * 0.22, len * 0.9, 0.14), CF(0, -300, 0), sp.edge[1], sp.edge[2], nil, m)
  m.PrimaryPart = b; m.Parent = stage()
  local wc = Instance.new("WeldConstraint"); wc.Part0 = b; wc.Part1 = e; wc.Parent = b; e.Anchored = false
  return m
end
function G.flash(name, col, mat)
  local p = G.part(name, V3(1, 1, 1), CF(0, -300, 0), col or C(255, 250, 230), mat or M.Neon, Enum.PartType.Ball)
  p.CastShadow = false; p.Transparency = 1; return p
end
local function pe(name, tex, col, size, life, speed, spread, parent, light)
  local e = Instance.new("ParticleEmitter"); e.Name = name; e.Texture = tex; e.Color = ColorSequence.new(col); e.LightEmission = light or 0.6
  e.Size = size; e.Lifetime = life; e.Speed = speed; e.SpreadAngle = spread; e.Rate = 0; e.Parent = parent; return e
end
function G.burst(name, col, kind)
  local p = G.part(name, V3(0.2, 0.2, 0.2), CF(0, -300, 0), C(0, 0, 0)); p.Transparency = 1
  if kind == "dust" then
    pe("PE", "rbxasset://textures/particles/smoke_main.dds", col or C(236, 214, 170), NumberSequence.new(1.2, 5), NumberRange.new(0.8, 1.6), NumberRange.new(6, 14), Vector2.new(80, 10), p, 0).Transparency = NumberSequence.new(0.3, 1)
  else
    local e = pe("PE", "rbxasset://textures/particles/sparkles_main.dds", col or C(255, 230, 150), NumberSequence.new(0.6, 0), NumberRange.new(0.3, 0.8), NumberRange.new(14, 34), Vector2.new(180, 180), p, 1)
    e.Drag = 4
  end
  return p
end
-- ===== props =====
function G.bell()
  local m = Instance.new("Model"); m.Name = "Bell"
  local x, z = 8046, -30
  local wood, dark = C(110, 76, 46), C(70, 48, 30)
  G.part("PostL", V3(0.8, 12, 0.8), CF(x - 3.4, 6, z), wood, M.Wood, nil, m)
  G.part("PostR", V3(0.8, 12, 0.8), CF(x + 3.4, 6, z), wood, M.Wood, nil, m)
  G.part("Beam", V3(8.4, 0.9, 1.0), CF(x, 12.2, z), dark, M.Wood, nil, m)
  local cup = G.part("BellCup", V3(4.2, 4.6, 4.2), CF(x, 9.3, z), C(200, 150, 60), M.Foil, Enum.PartType.Cylinder, m)
  cup.Shape = Enum.PartType.Ball; cup.Size = V3(4.4, 4.4, 4.4)
  local lip = G.part("BellLip", V3(0.6, 5.2, 5.2), CF(x, 7.3, z) * CFrame.Angles(0, 0, rad(90)), C(220, 170, 70), M.Foil, Enum.PartType.Cylinder, m)
  local clap = G.part("Clapper", V3(0.9, 0.9, 0.9), CF(x, 7.2, z), C(60, 50, 40), M.Metal, Enum.PartType.Ball, m)
  m.Parent = stage(); m:SetAttribute("Pivot0", CF(x, 12.2, z)); return m
end
function G.ledger()
  local m = Instance.new("Model"); m.Name = "Ledger"
  G.part("Book", V3(3.2, 0.3, 2.2), CF(8037, 5.1, -30.6), C(240, 226, 190), M.SmoothPlastic, nil, m)
  G.part("Cover", V3(3.4, 0.2, 2.4), CF(8037, 4.95, -30.6), C(120, 30, 30), M.Fabric, nil, m)
  G.part("Quill", V3(0.1, 0.1, 1.6), CF(8038, 5.6, -30.3) * CFrame.Angles(rad(30), rad(40), 0), C(245, 245, 245), M.SmoothPlastic, nil, m)
  m.Parent = stage(); return m
end
-- ===== crowd tags over the arena's own spectators =====
local CROWD_TEXT = {{"1 IN 10", "grey"}, {"1 IN 10", "grey"}, {"1 IN 10", "grey"}, {"1 IN 10", "grey"}, {"1 IN 100", "green"}, {"1 IN 10", "grey"}, {"1 IN 1,000", "blue"}, {"1 IN 10", "grey"}}
function G.crowdTags(maxN)
  local sp = workspace.Bank.Worlds.Arena.Dressing["Spectators and officials"]
  local heads = {}
  for _, m in ipairs(sp:GetDescendants()) do
    if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then local h = m:FindFirstChild("Head"); if h then table.insert(heads, h.Position) end end
  end
  table.sort(heads, function(a, b) return a.X + a.Z * 0.37 < b.X + b.Z * 0.37 end)
  local n = 0
  for i, p in ipairs(heads) do
    if n >= (maxN or 90) then break end
    n += 1
    local tt = CROWD_TEXT[(i % #CROWD_TEXT) + 1]
    local t = G.stag("CTag" .. n, tt[1], tt[2], 4.2, 1.3); t:SetAttribute("Pos", p + V3(0, 2.7, 0))
  end
  stage():SetAttribute("CTags", n)
end
-- ===== cast =====
local HERO_P, OPP_P = V3(7997, 0, 4), V3(8002.4, 0, 4)
G.HERO_P, G.OPP_P = HERO_P, OPP_P
local FENCE = {{"Baker", 7974}, {"Farmer", 7979}, {"Merchant", 7983.5}, {"Blacksmith", 7996}, {"Bard", 8001}, {"TownKidBea", 8005}, {"Mira", 8017}, {"Bandit", 8022}, {"TownKidNell", 8026.5}, {"OldSage", 8031}}
local function fenceCrowd(sw)
  for i, f in ipairs(FENCE) do
    local m = castAt(f[1], "Fan" .. i, f[2], 38.5, 0); m:SetAttribute("Ph", i * 0.71)
    if sw then G.sword(m, "crowd", 0.9); G.stag("FTag" .. i, (i == 4 or i == 8) and "1 IN 100" or "1 IN 10", (i == 4 or i == 8) and "green" or "grey", 3.6, 1.15) end
  end
end
local function hero(x, z, yaw) local h = castAt("Hero", "Hero", x or HERO_P.X, z or HERO_P.Z, yaw or -90); G.sword(h, "kid", 0.95); G.stag("HTag", "-1", "red", 2.6, 1.5); return h end
local function grandma(x, z, yaw) local g = castAt("Grandma", "Grandma", x or 7988, z or 41.5, yaw or 0); return g end
local function king(drawn) local k = castAt("King", "King", 8000.4, -57.1, 180, 8.94); if drawn then G.sword(k, "void", 1.1); G.stag("KTag", "1 OF 1", "void", 6.4, 1.7) end; return k end
local function prince() return castAt("Prince", "Prince", 8011, 39, 0) end
local function boy() local b = castAt("TownKidFinn", "Boy", OPP_P.X - 0.6, OPP_P.Z, 90); G.sword(b, "blue", 0.9); G.stag("BTag", "1 IN 1,000", "blue", 3.4, 1.05); G.half("BlueTop", "blue", 1.4); return b end
local function knight(x, z) local k = castAt("KnightCrimson", "Knight", x or OPP_P.X + 0.4, z or OPP_P.Z, 90); G.sword(k, "purple", 1); G.stag("NTag", "1 IN 100,000", "purple", 4.4, 1.15); G.shards("PShard", 14, C(170, 100, 245), M.Glass, 0.9, 3); return k end
local function champion(x, z, yaw)
  local c = castAt("KnightCaptain", "Champion", x or OPP_P.X + 1.2, z or OPP_P.Z, yaw or 90)
  c:ScaleTo(1.35); c:PivotTo(c:GetPivot()); hip(c)
  G.sword(c, "gold", 1.35); G.stag("CTagGold", "1 IN 10,000,000", "rainbow", 5.4, 1.25)
  return c
end
local function goldRain(n) G.shards("Gold", n or 70, C(255, 205, 70), M.Foil, 0.8, 4) end
local function guards(n)
  local names = {"GuardEast", "GuardWest", "KnightAzure", "KnightSilver"}
  for i = 1, n do
    local a = (i - 1) / n * math.pi * 2
    local m = castAt(names[(i - 1) % 4 + 1], "Guard" .. i, HERO_P.X + 7 * math.cos(a), HERO_P.Z + 7 * math.sin(a), 0)
    m:SetAttribute("Ang", a); G.sword(m, "steel", 1)
  end
  G.shards("GShard", 60, C(190, 196, 206), M.Metal, 0.8, 5)
end
local function herald() local h = castAt("Herald", "Herald", 8037, -33.5, 0); return h end
-- ===== FX that most shots use =====
local function fxCore()
  G.flash("Flash"); G.burst("Spark", C(255, 236, 170)); G.burst("Dust", nil, "dust"); G.burst("Spark2", C(200, 160, 255))
end
-- ===== shots =====
local function arena(opts)
  opts = opts or {}
  local h = hero(opts.hx, opts.hz, opts.hyaw)
  if not opts.noGrandma then grandma() end
  if not opts.noKing then king(opts.kingDrawn) end
  if not opts.noFence then fenceCrowd(opts.swords) end
  if not opts.noPrince then prince() end
  fxCore()
  return h
end
S[1] = function() arena({swords = true, hx = 7930, hz = 0, hyaw = -90}); G.crowdTags(110); champion(8000, -24, 180) end
S[2] = function() arena({swords = true}); G.crowdTags(60) end
S[3] = function() arena({swords = true}); G.crowdTags(60) end
S[4] = function() arena(); champion(7990, -26, 0); G.bfx("GodRay", "Ray", CF(7990, 30, -26)) end
S[5] = function() arena(); champion(7990, -26, 0) end
S[6] = function() arena({hx = 7988, hz = 37.2, hyaw = 0}) end
S[7] = function() arena({hx = 7988, hz = 37.2, hyaw = 0}) end
S[8] = function() arena({swords = true}); G.crowdTags(60) end
S[9] = function() arena({hx = 8037, hz = -26.5, hyaw = 0}); herald(); G.ledger() end
S[10] = function() arena({swords = false, hx = 8037, hz = -26.5, hyaw = 0}); herald(); G.ledger() end
S[11] = function() arena({swords = true}) end
for n = 12, 17 do S[n] = function() arena({swords = n == 17}); boy() end end
S[18] = function() arena() end
S[19] = function() arena() end
for n = 20, 25 do S[n] = function() arena(); knight(n == 20 and 8070 or nil, n == 20 and 2 or nil) end end
for n = 26, 38 do S[n] = function() arena({swords = n == 37}); champion(n == 26 and 8072 or nil, n == 26 and 2 or nil); goldRain(n >= 33 and 80 or 0); if n == 31 then herald(); G.bell() end end end
S[31] = function() arena({noFence = true}); champion(); herald(); G.bell() end
for n = 39, 40 do S[n] = function() arena() end end
for n = 41, 43 do S[n] = function() arena({swords = n == 43}); guards(20); if n == 43 then G.crowdTags(110) end end end
for n = 44, 47 do S[n] = function() arena(); if n >= 46 then G.stag("HTagGold", "-1", "ancient", 3.2, 1.8); guards(20) end; if n == 46 then G.bfx("GodRay", "Ray", CF(7997, 30, 4)) end end end
S[27] = function() arena(); champion(); G.flash("Star", C(255, 244, 200)); G.burst("StarTrail", C(255, 236, 160)) end
for n = 48, 49 do S[n] = function() arena({kingDrawn = true}); G.bfx("GodRay", "Ray", CF(8000.4, 40, -57)) end end
return G
