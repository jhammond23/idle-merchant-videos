-- ServerStorage.IceStage (Claude, 12-08): staging for "THE ICE DRAGON KNELT TO ME." Requires Stager helpers.
local G = require(game.ServerStorage.Stager)
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end
local S = G.SHOTS
local RS = game.ReplicatedStorage
local K = require(RS.IceKit:Clone())
local C, M = Color3.fromRGB, Enum.Material
local V3, CF = Vector3.new, CFrame.new
local rad = math.rad
local function stage() return workspace.Stage end
local function ycf(x, y, z, yaw) return CF(x, y, z) * CFrame.Angles(0, rad(yaw or 0), 0) end
local function hip(m) local hum = m:FindFirstChildOfClass("Humanoid"); m:SetAttribute("Hip", hum.HipHeight + m.HumanoidRootPart.Size.Y / 2); return m end
local function ell(name, size, cf, col, mat, parent)
  local p = G.part(name, size, cf, col, mat, nil, parent)
  local mh = Instance.new("SpecialMesh"); mh.MeshType = Enum.MeshType.Sphere; mh.Parent = p
  return p
end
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
-- ===== tags =====
local TAGSTYLE = {
  grey = {bg = {C(70, 74, 86), C(44, 46, 56)}, fg = C(255, 255, 255), st = C(20, 20, 26)},
  blue = {bg = {C(60, 140, 255), C(24, 60, 170)}, fg = C(255, 255, 255), st = C(10, 24, 70)},
  ice = {bg = {C(150, 236, 255), C(40, 120, 220)}, fg = C(255, 255, 255), st = C(10, 40, 90)},
  rainbow = {rainbow = true, fg = C(255, 255, 255), st = C(30, 10, 50)},
  gold = {bg = {C(255, 232, 140), C(210, 140, 30)}, fg = C(255, 255, 255), st = C(90, 46, 0)},
}
function G.tag(name, text, style, w, h, pos)
  local p = G.part(name, V3(0.2, 0.2, 0.2), CF(pos or V3(0, -200, 0)), C(0, 0, 0)); p.Transparency = 1
  p:SetAttribute("W", w or 6); p:SetAttribute("Hh", h or 1.6)
  local st = TAGSTYLE[style] or TAGSTYLE.grey
  local W0, H0 = w or 6, h or 1.6
  local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(H0, W0); bb.LightInfluence = 0; bb.AlwaysOnTop = false; bb.MaxDistance = 3000; bb.Enabled = false
  local fr = Instance.new("Frame"); fr.AnchorPoint = Vector2.new(0.5, 0.5); fr.Position = UDim2.fromScale(0.5, 0.5); fr.Size = UDim2.fromScale(W0 / H0, H0 / W0); fr.Rotation = 90
  fr.BackgroundColor3 = C(255, 255, 255); fr.BorderSizePixel = 0; fr.Parent = bb
  local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0.28, 0); cr.Parent = fr
  local us = Instance.new("UIStroke"); us.Thickness = 3; us.Color = st.st; us.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; us.Parent = fr
  local gr = Instance.new("UIGradient"); gr.Rotation = 90
  if st.rainbow then
    gr.Rotation = 0
    gr.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C(255, 70, 90)), ColorSequenceKeypoint.new(0.2, C(255, 170, 50)), ColorSequenceKeypoint.new(0.4, C(255, 240, 80)),
      ColorSequenceKeypoint.new(0.6, C(80, 230, 120)), ColorSequenceKeypoint.new(0.8, C(70, 150, 255)), ColorSequenceKeypoint.new(1, C(190, 90, 255))})
  else gr.Color = ColorSequence.new(st.bg[1], st.bg[2]) end
  gr.Parent = fr
  local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(0.92, 0.84); tl.Position = UDim2.fromScale(0.04, 0.08); tl.BackgroundTransparency = 1
  tl.Text = text; tl.TextScaled = true; tl.Font = Enum.Font.FredokaOne; tl.TextColor3 = st.fg; tl.Parent = fr
  local ts = Instance.new("UIStroke"); ts.Thickness = 2.5; ts.Color = st.st; ts.Parent = tl
  bb.Parent = p
  return p
end
-- ===== props =====
function G.ring(name)
  local r = G.part(name, V3(0.15, 1, 1), CF(0, -200, 0), C(200, 240, 255), M.Neon, Enum.PartType.Cylinder)
  r.Transparency = 1; r.CastShadow = false; return r
end
function G.snowball(name, r, cf)
  local m = Instance.new("Model"); m.Name = name
  local core = G.part("Core", V3(2 * r, 2 * r, 2 * r), CF(), C(246, 249, 253), M.Snow, Enum.PartType.Ball, m)
  local rng = Random.new(#name * 7 + 3)
  for i = 1, 12 do
    local d = V3(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)).Unit
    local s = r * rng:NextNumber(0.3, 0.5)
    G.part("Lump", V3(s, s, s), CF(d * r * 0.86), C(214, 226, 242), M.Snow, Enum.PartType.Ball, m)
  end
  for i = 1, 3 do
    local d = V3(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)).Unit
    G.part("Twig", V3(0.12 * r, 0.12 * r, 0.7 * r), CFrame.lookAt(d * r * 0.95, d * r * 2), C(96, 66, 44), M.Wood, nil, m)
  end
  m.PrimaryPart = core; m:SetAttribute("R", r)
  m:PivotTo(cf or CF(0, -300, 0)); m.Parent = stage()
  return m
end
function G.bunny(name, cf, s)
  s = s or 1
  local m = Instance.new("Model"); m.Name = name
  local W, P, D = C(250, 252, 255), C(255, 168, 190), C(20, 22, 30)
  local body = ell("Body", V3(2.3, 2.1, 2.6) * s, CF(0, 1.05 * s, 0.2 * s), W, M.Snow, m)
  ell("Head", V3(1.8, 1.7, 1.7) * s, CF(0, 2.5 * s, -0.7 * s), W, M.Snow, m)
  for sd = -1, 1, 2 do
    ell("Ear", V3(0.6, 2.4, 0.4) * s, CF(sd * 0.4 * s, 4.0 * s, -0.5 * s) * CFrame.Angles(0, 0, sd * rad(-12)), W, M.Snow, m)
    ell("Inner", V3(0.32, 1.8, 0.2) * s, CF(sd * 0.4 * s, 4.0 * s, -0.7 * s) * CFrame.Angles(0, 0, sd * rad(-12)), P, M.SmoothPlastic, m)
    G.part("Eye", V3(0.32, 0.32, 0.32) * s, CF(sd * 0.45 * s, 2.7 * s, -1.45 * s), D, M.SmoothPlastic, Enum.PartType.Ball, m)
    ell("Foot", V3(0.7, 0.5, 1.3) * s, CF(sd * 0.7 * s, 0.25 * s, -0.6 * s), W, M.Snow, m)
  end
  G.part("Nose", V3(0.28, 0.28, 0.28) * s, CF(0, 2.4 * s, -1.55 * s), P, M.SmoothPlastic, Enum.PartType.Ball, m)
  G.part("Tail", V3(0.8, 0.8, 0.8) * s, CF(0, 1.0 * s, 1.5 * s), W, M.Snow, Enum.PartType.Ball, m)
  m.PrimaryPart = body; m.WorldPivot = CF()
  m:PivotTo(cf or CF(0, -300, 0)); m.Parent = stage()
  return m
end
local SADDLE = {"saddle", "stirrup", "girth", "seat", "cantle", "pommel", "blanket", "hem", "piping", "lozenge", "strap", "skirt", "rein", "bridle", "harness", "collar", "tag"}
local function strip(m, words)
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") then local n = d.Name:lower(); for _, w in ipairs(words) do if n:find(w) then d:Destroy(); break end end end
  end
end
function G.frostWolf(cf, sc)
  local w = G.creature("DireWolf", cf, "FrostWolf")
  strip(w, SADDLE)
  if sc and sc ~= 1 then w:ScaleTo(w:GetScale() * sc); w:PivotTo(cf) end
  for _, d in ipairs(w:GetDescendants()) do
    if d:IsA("BasePart") then
      local c = d.Color; local lum = (c.R + c.G + c.B) / 3
      if d.Name:lower():find("eye") and not d.Name:lower():find("socket") then d.Color = C(90, 220, 255); d.Material = M.Neon
      elseif lum < 0.12 then d.Color = C(40, 60, 90)
      else d.Color = C(150, 190, 228):Lerp(C(248, 251, 255), math.clamp(lum * 1.6, 0, 1)) end
    end
  end
  w:SetAttribute("Base", cf)
  return w
end
local function torchFor(m, i)
  local hand = m:FindFirstChild("RightHand"); if not hand then return end
  local st = Instance.new("Part"); st.Name = "TorchStick"; st.Size = V3(0.32, 3.2, 0.32); st.Color = C(90, 60, 38); st.Material = M.Wood
  st.CanCollide = false; st.CanQuery = false; st.Massless = true; st.Anchored = false
  st.CFrame = hand.CFrame * CF(0, -0.2, -0.6) * CFrame.Angles(rad(-90), 0, 0) * CF(0, 1.2, 0)
  local w = Instance.new("WeldConstraint"); w.Part0 = hand; w.Part1 = st; w.Parent = st; st.Parent = m
  local head = Instance.new("Part"); head.Name = "TorchHead"; head.Size = V3(0.55, 0.7, 0.55); head.Color = C(60, 40, 30); head.Material = M.Fabric
  head.CanCollide = false; head.CanQuery = false; head.Massless = true; head.Anchored = false
  head.CFrame = st.CFrame * CF(0, 1.75, 0)
  local w2 = Instance.new("WeldConstraint"); w2.Part0 = st; w2.Part1 = head; w2.Parent = head; head.Parent = m
  local fx = workspace.Bank.FX.TorchFire:Clone()
  for _, d in ipairs(fx:GetDescendants()) do
    if d:IsA("ParticleEmitter") then d:SetAttribute("Fire", true) end
  end
  local em = fx:FindFirstChild("Emitter")
  for _, d in ipairs(em:GetChildren()) do d.Parent = head end
  fx:Destroy()
  for _, a in ipairs(head:GetChildren()) do if a:IsA("Attachment") then a.Position = a.Position * 0.6 + V3(0, 0.4, 0) end end
  local l = Instance.new("PointLight"); l.Color = C(255, 170, 80); l.Range = 12; l.Brightness = 1.2; l:SetAttribute("Fire", true); l.Parent = head
  local pe = Instance.new("ParticleEmitter"); pe.Name = "PuffPE"; pe.Texture = "rbxasset://textures/particles/smoke_main.dds"; pe.Rate = 0
  pe.Color = ColorSequence.new(C(200, 205, 215)); pe.Size = NumberSequence.new(0.6, 2.2); pe.Transparency = NumberSequence.new(0.35, 1)
  pe.Lifetime = NumberRange.new(0.8, 1.4); pe.Speed = NumberRange.new(1, 3); pe.SpreadAngle = Vector2.new(40, 40); pe.Parent = head
end
-- ===== cast =====
local function castAt(name, as, x, z, yaw, y) local m = G.cast(name, x, z, yaw, as, y); return hip(m) end
-- ======================= MOUNTAIN (FrozenPeak, x 16000) =======================
local MT_KIDS = {{"TownKidBea", 16012}, {"TownKidFinn", 16020}, {"Prince", 16028}, {"Hero", 16036}, {"TownKidPip", 16044}, {"Mira", 16052}}
G.MT_KIDS = MT_KIDS
local function mtSlope()
  for _, k in ipairs(MT_KIDS) do castAt(k[1], k[1], k[2], -109, 180) end
  for i, k in ipairs(MT_KIDS) do G.snowball("Ball" .. i, 2.0, CF(k[2], -300, -104)) end
end
local function mtBottom(skip)
  for i, k in ipairs(MT_KIDS) do
    if not (skip and skip[k[1]]) then castAt(k[1], k[1], k[2] + 2.6, -67.5, 180) end
  end
end
local function burst(name, cf, col, n)
  G.emitter(name, cf, {rate = 0, col = col or C(245, 250, 255), s0 = 1.2, s1 = 3.4, a0 = 0.15, l0 = 0.6, l1 = 1.2, v0 = 8, v1 = 18, spread = 90, acc = V3(0, -18, 0), drag = 2})
end
local function sparkle(name, cf)
  G.emitter(name, cf, {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(200, 245, 255), le = 1, s0 = 0.6, s1 = 0.1, a0 = 0, l0 = 0.5, l1 = 1.0, v0 = 6, v1 = 14, spread = 180})
end
S[1] = function() mtSlope(); G.bfx("Snow", "SnowFX", CF(16032, 40, -96)) 
  for i = 1, 6 do burst("Kick" .. i, CF(MT_KIDS[i][2], -300, -104), C(240, 246, 255)) end end
S[2] = function() mtSlope(); for i = 1, 6 do burst("Kick" .. i, CF(MT_KIDS[i][2], -300, -104)) end end
local function bottomBalls(n)
  for i = 1, 6 do G.snowball("Ball" .. i, 2.0, CF(MT_KIDS[i][2], -300, -62)); burst("Pop" .. i, CF(MT_KIDS[i][2], -300, -62)); sparkle("Spk" .. i, CF(MT_KIDS[i][2], -300, -62)) end
  for _, i in ipairs({1, 2, 5, 6}) do G.bunny("Bunny" .. i, CF(MT_KIDS[i][2], -300, -62), 1.0) end
end
S[3] = function() mtBottom({Hero = true}); bottomBalls() end
S[4] = function() mtBottom({Hero = true}); bottomBalls(); G.tag("Tag2", "1 IN 2", "grey", 3.6, 1.2) end
S[5] = function() mtBottom({Hero = true}); bottomBalls(); for _, i in ipairs({1, 2, 5, 6}) do G.tag("TagB" .. i, "1 IN 2", "grey", 3.6, 1.2) end end
S[6] = function() mtBottom({Hero = true}); bottomBalls(); G.frostWolf(ycf(16028, -300, -62, 180), 0.9)
  G.emitter("WolfBurst", CF(16028, -300, -62), {rate = 0, col = C(235, 245, 255), s0 = 2, s1 = 6, a0 = 0.1, l0 = 0.8, l1 = 1.6, v0 = 14, v1 = 30, spread = 80, acc = V3(0, -14, 0), drag = 2})
  sparkle("WolfSpk", CF(16028, -300, -62)) end
S[7] = function() mtBottom({Hero = true}); bottomBalls(); G.frostWolf(ycf(16028, -300, -62, 180), 0.9); G.tag("TagW", "1 IN 1,000", "ice", 6, 1.5)
  for _, i in ipairs({1, 2, 5, 6}) do G.tag("TagB" .. i, "1 IN 2", "grey", 3.6, 1.2) end end
S[8] = function() castAt("Hero", "Hero", 16036, -109, 180); mtBottom({Hero = true}); bottomBalls(); G.frostWolf(ycf(16028, -300, -62, 180), 0.9)
  G.snowball("HeroBall", 2.0, CF(16036, -300, -104)); burst("HeroKick", CF(16036, -300, -104)) end
S[9] = function() mtBottom({Hero = true}); bottomBalls(); G.frostWolf(ycf(16028, -300, -62, 180), 0.9); G.snowball("HeroBall", 2.0, CF(16036, -300, -104))
  G.emitter("Wake", CF(16036, -300, -60), {rate = 0, col = C(245, 250, 255), s0 = 1.5, s1 = 4, a0 = 0.15, l0 = 0.6, l1 = 1.2, v0 = 6, v1 = 14, spread = 70, acc = V3(0, -10, 0), drag = 2}) end
S[10] = function() G.snowball("HeroBall", 2.0, CF(16036, -300, -40))
  G.emitter("Wake", CF(16036, -300, -40), {rate = 0, col = C(245, 250, 255), s0 = 3, s1 = 9, a0 = 0.15, l0 = 0.8, l1 = 1.6, v0 = 8, v1 = 18, spread = 70, acc = V3(0, -10, 0), drag = 2})
  local streams = {{15930, 60, -120}, {16080, 70, -130}, {15950, 50, 60}, {16090, 50, 70}, {16000, 90, -150}, {16110, 40, 0}}
  for i, s in ipairs(streams) do
    local from = V3(s[1], s[2], s[3]); local to = V3(16020, 10, 10)
    G.emitter("Stream" .. i, CFrame.lookAt(from, to) * CFrame.Angles(rad(-90), 0, 0), {rate = 0, col = C(240, 248, 255), s0 = 4, s1 = 1.5, a0 = 0.2, l0 = 2.2, l1 = 3.0, v0 = 50, v1 = 70, spread = 6, drag = 0, shape = Enum.ParticleEmitterShape.Box})
  end
  for _, d in ipairs(stage():GetChildren()) do if d.Name:match("^Stream") then d.Size = V3(30, 2, 30) end end end
-- ======================= TOWN (KingdomMarket, x 5000) =======================
local TOWN_KIDS = {{"TownKidBea", 4992, -4, -10}, {"TownKidFinn", 5008, -3, 15}, {"TownKidPip", 4996, 1, -5}, {"TownKidNell", 5005, 2, 10}, {"Mira", 4989, 2, -20}}
local CROWD = {{"Baker", 4975, 6, 30}, {"Farmer", 4980, 14, 15}, {"Grandma", 5020, 12, -20}, {"Merchant", 5026, 6, -40}, {"Bard", 4972, -4, 50},
  {"Blacksmith", 5030, 16, -30}, {"OldSage", 4968, 14, 35}, {"FriendlyWitch", 5016, 20, -10}, {"Herald", 4984, 22, 10}}
local function townCast(opts)
  opts = opts or {}
  castAt("Hero", "Hero", 5000, -12, 0)
  for _, k in ipairs(TOWN_KIDS) do castAt(k[1], k[1], k[2], k[3], k[4]) end
  for i, c in ipairs(CROWD) do local m = castAt(c[1], "Crowd" .. i, c[2], c[3], c[4]); m:SetAttribute("Ph", i * 0.83) end
  if not opts.noPrince then castAt("Prince", "Prince", 4986, -15, -30) end
  if not opts.noWolf then G.frostWolf(ycf(4981, G.groundY(4981, -23), -23, -40), 0.9) end
end
local function dragon() return K.build(stage(), "IceDragon") end
local function soldiers(n)
  local names = {"GuardEast", "GuardWest", "KnightSilver", "KnightAzure", "KnightCrimson"}
  for i = 1, n do
    local m = castAt(names[(i - 1) % #names + 1], "Soldier" .. i, 5040 + ((i - 1) // 2) * 3.4, -6 + ((i - 1) % 2) * 2.6, 90)
    m:SetAttribute("Ph", i * 0.57); torchFor(m, i)
  end
  local cap = castAt("KnightCaptain", "Captain", 5036, -4.7, 90); torchFor(cap, 0)
end
local function townFX() G.bfx("Snow", "SnowFX", CF(5000, 40, -10), 2) end
local function breathFX()
  G.emitter("Breath", CF(0, -300, 0), {rate = 0, col = C(220, 245, 255), le = 0.3, s0 = 2, s1 = 9, a0 = 0.4, l0 = 0.9, l1 = 1.6, v0 = 40, v1 = 60, spread = 14, dir = Enum.NormalId.Front, drag = 1.5})
  G.emitter("BreathSpk", CF(0, -300, 0), {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(200, 245, 255), le = 1, s0 = 0.8, s1 = 0.2, a0 = 0, l0 = 0.6, l1 = 1.2, v0 = 40, v1 = 70, spread = 18, dir = Enum.NormalId.Front})
end
S[11] = function() G.snowball("BigBall", 4, CF(5010, -300, 60))
  G.emitter("Wake", CF(5010, -300, 60), {rate = 0, col = C(245, 250, 255), s0 = 4, s1 = 10, a0 = 0.15, l0 = 0.8, l1 = 1.6, v0 = 8, v1 = 18, spread = 70, acc = V3(0, -10, 0), drag = 2})
  for i = 1, 8 do G.emitter("RoofSnow" .. i, CF(0, -300, 0), {rate = 0, col = C(245, 250, 255), s0 = 3, s1 = 1.5, a0 = 0.1, l0 = 1.4, l1 = 2.2, v0 = 20, v1 = 34, spread = 20, drag = 0}) end
  townCast({noPrince = true, noWolf = true}) end
S[12] = function() townCast({noWolf = true}); G.snowball("BigBall", 10, CF(5000, 10, -40)); dragon()
  G.emitter("Column", CF(5000, 2, -40), {rate = 0, col = C(240, 248, 255), s0 = 6, s1 = 14, a0 = 0.1, l0 = 1.2, l1 = 2.2, v0 = 30, v1 = 60, spread = 25, drag = 1, shape = Enum.ParticleEmitterShape.Disc})
  sparkle("ColSpk", CF(5000, 4, -40)); townFX() end
S[13] = function() townCast({noWolf = true}); dragon()
  G.emitter("Column", CF(5000, 2, -40), {rate = 0, col = C(240, 248, 255), s0 = 8, s1 = 16, a0 = 0.15, l0 = 1.2, l1 = 2.4, v0 = 40, v1 = 70, spread = 25, drag = 1})
  townFX() end
S[14] = function() townCast(); dragon(); breathFX(); townFX() end
S[15] = function() townCast(); dragon(); townFX(); G.tag("TagD", "1 IN 1,000,000,000", "rainbow", 44, 8) end
S[19] = function() townCast(); dragon(); soldiers(10); townFX() end
for n = 20, 32 do S[n] = function() townCast(); dragon(); soldiers(10); townFX(); breathFX()
  G.emitter("Sneeze", CF(0, -300, 0), {rate = 0, col = C(240, 248, 255), le = 0.2, s0 = 3, s1 = 10, a0 = 0.05, l0 = 0.7, l1 = 1.3, v0 = 30, v1 = 50, spread = 22, dir = Enum.NormalId.Front, drag = 2})
  sparkle("SnowmanSpk", CF(0, -300, 0))
  local sm = Instance.new("Model"); sm.Name = "Snowman"
  G.part("SBot", V3(5.2, 5.2, 5.2), CF(0, -300, 0), C(246, 249, 253), M.Snow, Enum.PartType.Ball, sm)
  G.part("SMid", V3(4.0, 4.0, 4.0), CF(0, -300, 0), C(246, 249, 253), M.Snow, Enum.PartType.Ball, sm)
  for i = 1, 3 do G.part("SBtn" .. i, V3(0.5, 0.5, 0.5), CF(0, -300, 0), C(30, 30, 36), M.SmoothPlastic, Enum.PartType.Ball, sm) end
  sm.Parent = stage()
  local gl = G.part("Globe", V3(200, 200, 200), CF(5000, -10, -12), C(225, 240, 255), M.Glass, Enum.PartType.Ball)
  gl.Transparency = 1; gl.Reflectance = 0.25; gl.CastShadow = false
end end
-- ======================= CASTLE (CastleGate, x 7000) =======================
local TER = 56.2
local function terrace()
  local f = Instance.new("Model"); f.Name = "Terrace"
  local stone, dark, gold = C(150, 150, 160), C(104, 104, 116), C(200, 160, 70)
  G.part("Floor", V3(34, 1.2, 26), CF(7000, TER - 0.6, -36), stone, M.Slate, nil, f)
  for i = -4, 4 do
    G.part("Merlon", V3(2.4, 3.2, 1.4), CF(7000 + i * 3.8, TER + 1.6, -23.6), dark, M.Cobblestone, nil, f)
  end
  G.part("Parapet", V3(34, 1.4, 1.4), CF(7000, TER + 0.7, -23.6), dark, M.Cobblestone, nil, f)
  -- queen's throne (clone of the Dawn Crest throne)
  local th = workspace.Bank.Worlds.ThroneRoom.Set:FindFirstChild("Throne of the Dawn Crest")
  if th then
    local t = th:Clone(); t.Name = "QueenThrone"
    local cf, sz = t:GetBoundingBox()
    local off = t:GetPivot():ToObjectSpace(cf)
    t:PivotTo(ycf(7000, TER + sz.Y / 2, -43.5, 0) * off:Inverse())
    t.Parent = f
  end
  -- brazier
  local bz = V3(6993.5, TER, -38)
  G.part("BrazierBowl", V3(1.6, 5.2, 5.2), CF(bz + V3(0, 3.2, 0)) * CFrame.Angles(0, 0, rad(90)), C(60, 56, 54), M.Metal, Enum.PartType.Cylinder, f)
  G.part("BrazierRim", V3(0.4, 5.8, 5.8), CF(bz + V3(0, 4.0, 0)) * CFrame.Angles(0, 0, rad(90)), gold, M.Metal, Enum.PartType.Cylinder, f)
  for k = 0, 2 do G.part("BrazierLeg", V3(0.5, 3.2, 0.5), CF(bz + V3(1.8 * math.cos(k * 2.09), 1.6, 1.8 * math.sin(k * 2.09))), C(50, 46, 44), M.Metal, nil, f) end
  for k = 0, 3 do G.part("Log", V3(0.8, 0.8, 4.0), CF(bz + V3(0, 4.3, 0)) * CFrame.Angles(0, k * rad(45), rad(8)), C(70, 46, 30), M.Wood, Enum.PartType.Cylinder, f) end
  local banner = function(x) G.part("Banner", V3(3, 9, 0.2), CF(x, TER + 8, -48.6), C(40, 70, 150), M.Fabric, nil, f); G.part("BannerPole", V3(0.4, 14, 0.4), CF(x, TER + 7, -48.9), gold, M.Metal, nil, f) end
  banner(6988); banner(7012)
  f.Parent = stage()
  local fire = G.bfx("CampfireFire", "QFire", CF(bz + V3(0, 4.6, 0)), 1.1)
  for _, d in ipairs(fire:GetDescendants()) do if d:IsA("ParticleEmitter") then d:SetAttribute("Fire", true) end end
  local pl = Instance.new("PointLight"); pl.Name = "FireLight"; pl.Color = C(255, 160, 70); pl.Range = 26; pl.Brightness = 2.2; pl.Parent = fire:FindFirstChildWhichIsA("BasePart")
  G.emitter("FireSmoke", CF(bz + V3(0, 5, 0)), {rate = 0, col = C(210, 214, 222), s0 = 2, s1 = 6, a0 = 0.3, l0 = 1.2, l1 = 2.4, v0 = 3, v1 = 6, spread = 25})
  G.emitter("FrostFloor", CF(7000, TER + 0.2, -30), {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(190, 240, 255), le = 1, s0 = 0.8, s1 = 0.1, a0 = 0, l0 = 0.6, l1 = 1.2, v0 = 2, v1 = 6, spread = 60, shape = Enum.ParticleEmitterShape.Box})
end
local function queen() local q = castAt("Queen", "Queen", 7000, -42.2, 180, TER + 2.3)
  local f = G.part("QueenFill", V3(0.2, 0.2, 0.2), CF(7000, TER + 7, -35), C(0, 0, 0)); f.Transparency = 1
  local l = Instance.new("PointLight"); l.Color = C(255, 214, 170); l.Range = 14; l.Brightness = 1.3; l.Shadows = false; l.Parent = f
  return q end
local function moon(day)
  local m = Instance.new("Model"); m.Name = "Moon"
  local r = 75
  local core = G.part("MoonCore", V3(2 * r, 2 * r, 2 * r), CF(), day and C(200, 206, 220) or C(188, 198, 216), M.Neon, Enum.PartType.Ball, m)
  core.CastShadow = false
  local rng = Random.new(9)
  for i = 1, 16 do
    local d = V3(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)).Unit
    local s = r * rng:NextNumber(0.22, 0.42)
    local p = G.part("Crater", V3(s, s, s), CF(d * r * 0.9), C(150, 162, 186), M.Snow, Enum.PartType.Ball, m); p.CastShadow = false
  end
  local halo = G.part("Halo", V3(2.5 * r, 2.5 * r, 2.5 * r), CF(), C(220, 235, 255), M.Neon, Enum.PartType.Ball, m)
  halo.Transparency = day and 0.97 or 0.93; halo.CastShadow = false
  m.PrimaryPart = core
  m:PivotTo(CF(6695, 414, -489)); m.Parent = stage()
  return m
end
G.moon = moon
local function portcullis()
  for i = 1, 13 do local x = 6988 + (i - 1) * 2; local p = G.part("PBar" .. i, V3(0.8, 28, 0.8), CF(x, 13.5, -28), C(52, 50, 54), M.Metal); p:SetAttribute("B", p.CFrame) end
  for j, y in ipairs({3, 10, 17, 24}) do local p = G.part("PRail" .. j, V3(26, 0.7, 0.9), CF(7000, y, -28), C(60, 56, 58), M.Metal); p:SetAttribute("B", p.CFrame) end
end
local function gateCrew()
  local names = {"GuardEast", "GuardWest", "KnightSilver", "KnightAzure", "KnightCrimson", "GuardEast", "GuardWest", "KnightSilver"}
  for i, n in ipairs(names) do
    local m = castAt(n, "Soldier" .. i, 6992 + (i - 1) % 4 * 5.2, -16 - ((i - 1) // 4) * 4, 180, -1.0)
    m:SetAttribute("Ph", i * 0.6)
  end
  castAt("KnightCaptain", "Captain", 7000, -9, 180, -1.0)
end
-- 16-18: the queen on her terrace (day)
for n = 16, 18 do S[n] = function() terrace(); queen(); moon(true); local d = dragon(); d:SetAttribute("Far", true) end end
S[33] = function() dragon(); castAt("Hero", "Hero", 7000, 0, 180); portcullis(); gateCrew() end
S[34] = S[33]
S[35] = function() dragon(); castAt("Hero", "Hero", 7000, 0, 180); portcullis(); gateCrew()
  local ice = G.part("IceSheet", V3(0.3, 1, 1), CF(7000, -300, 0) * CFrame.Angles(0, 0, rad(90)), C(200, 235, 255), M.Glass, Enum.PartType.Cylinder); ice.Transparency = 0.25
  G.emitter("StepBurst", CF(0, -300, 0), {rate = 0, col = C(240, 248, 255), s0 = 4, s1 = 12, a0 = 0.1, l0 = 0.9, l1 = 1.8, v0 = 14, v1 = 30, spread = 80, acc = V3(0, -10, 0), drag = 2})
  G.bfx("WaterSplash", "Splash", CF(0, -300, 0), 2.5) end
S[36] = function() dragon(); castAt("Hero", "Hero", 7000, 0, 180); portcullis(); breathFX() end
S[37] = function() dragon(); castAt("Hero", "Hero", 7000, 0, 180); portcullis(); breathFX()
  G.shards("GateShards", V3(7000, 12, -28), 140, C(190, 236, 255))
  for _, p in ipairs(stage().GateShards:GetChildren()) do p.Material = M.Glass; p.Size = p.Size * 2.2; p.Reflectance = 0.2 end
  sparkle("GateSpk", CF(7000, 12, -27)) end
local function terraceAll(day)
  terrace(); queen(); moon(day); dragon()
  castAt("Hero", "Hero", 7000, -27, 0, TER)
  G.tag("TagN", "1 IN 1,000,000,000", "rainbow", 9, 1.8)
  G.ring("HeroRing")
  local gl = G.part("HeroGlow", V3(0.2, 0.2, 0.2), CF(0, -200, 0), C(0, 0, 0)); gl.Transparency = 1
  local l = Instance.new("PointLight"); l.Color = C(140, 230, 255); l.Range = 30; l.Brightness = 0; l.Shadows = false; l.Parent = gl
  G.emitter("HandFrost", CF(0, -300, 0), {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(180, 240, 255), le = 1, s0 = 1, s1 = 0.2, a0 = 0, l0 = 0.6, l1 = 1.2, v0 = 6, v1 = 16, spread = 50})
  G.emitter("Inhale", CF(0, -300, 0), {rate = 0, col = C(230, 245, 255), s0 = 3, s1 = 1, a0 = 0.2, l0 = 0.9, l1 = 1.2, v0 = 30, v1 = 40, spread = 40, dir = Enum.NormalId.Back, drag = 0})
  G.emitter("MoonTrail", CF(0, -300, 0), {rate = 0, col = C(240, 246, 255), s0 = 40, s1 = 90, a0 = 0.2, l0 = 2, l1 = 3.5, v0 = 10, v1 = 30, spread = 50})
  for i = 1, 8 do castAt(({"GuardEast", "GuardWest", "KnightSilver", "KnightAzure"})[(i - 1) % 4 + 1], "WallGuard" .. i, 6943 + ((i - 1) % 2) * 4, -24 - ((i - 1) // 2) * 7, -33) end
end
for n = 38, 52 do S[n] = function() terraceAll(false) end end
S[45] = function() dragon(); terrace(); queen(); moon(false) end
S[50] = function() terraceAll(false) end
return G
