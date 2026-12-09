-- ServerStorage.WolfStage (Claude, 12-08): staging for "THE TITAN WOLF KNELT TO ME." Requires Stager helpers.
local G = require(game.ServerStorage.Stager)
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end
local S = G.SHOTS
local RS = game.ReplicatedStorage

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
local H = require(RS:WaitForChild("WolfHelp"):Clone())
local X0 = H.X0
-- ===== creatures =====
local function recolor(m, fn) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then fn(d) end end end
local function lum(c) return (c.R + c.G + c.B) / 3 end
local function isEye(d) local n = d.Name:lower(); return n:find("eye") or n:find("pupil") or n:find("catchlight") or n:find("nose") end
-- plain wolves: 'grey' (dire), 'pup' (light tan / white), 'dog' (mixed dog colours)
local DOGCOL = {C(196, 150, 96), C(240, 236, 226), C(60, 50, 44), C(220, 180, 110), C(150, 110, 80), C(110, 110, 118)}
function G.wolf(name, cf, sc, kind, low, seed)
  local w = G.creature(low and "WolfLow" or "WolfPlain", CF(0, -400, 0), name)
  if sc and sc ~= 1 then w:ScaleTo(w:GetScale() * sc) end
  local base
  if kind == "pup" then base = C(226, 214, 196) elseif kind == "dog" then base = DOGCOL[((seed or 1) - 1) % #DOGCOL + 1]
  elseif kind == "dire" then base = C(86, 92, 110) elseif kind == "chained" then base = C(120, 124, 136) end
  if base then
    recolor(w, function(d)
      if not isEye(d) then
        local l = lum(d.Color)
        if l < 0.12 then d.Color = base:Lerp(C(20, 20, 24), 0.7) else d.Color = base:Lerp(C(255, 255, 255), math.clamp((l - 0.55) * 1.4, 0, 0.6)) end
      end
    end)
  end
  w:SetAttribute("Base", cf)
  w:PivotTo(cf)
  return w
end
-- stand a model on the ground at x,z (pivot offset measured from its bounding box)
function G.ground(m, x, z, yaw, y)
  local cf, sz = m:GetBoundingBox()
  local off = m:GetPivot().Y - (cf.Y - sz.Y / 2)
  local gy = y or G.groundY(x, z)
  m:PivotTo(CF(x, gy + off, z) * CFrame.Angles(0, rad(yaw or 0), 0))
  m:SetAttribute("Base", m:GetPivot())
  return m
end
function G.titan(cf, name)
  local w = G.creature("TitanWolf", CF(0, -600, 0), name or "Titan")
  -- a fiercer look: narrower almond eyes and brow ridges (still kid-friendly)
  for _, d in ipairs(w:GetDescendants()) do
    if d:IsA("BasePart") then
      local n = d.Name
      if n == "EyeL" or n == "EyeR" or n == "Eye catchlight" or n == "Dark eye socket" or n == "Warm sclera" or n == "Dark pupil" or n == "Secondary glint" then
        d.Size = V3(d.Size.X, d.Size.Y * 0.58, d.Size.Z)
      end
    end
  end
  for _, sd in ipairs({"EyeL", "EyeR"}) do
    local e = w:FindFirstChild(sd, true)
    if e then
      local brow = G.part("Brow", V3(e.Size.X * 1.5, e.Size.Y * 0.5, e.Size.Z * 1.2), e.CFrame * CF(0, e.Size.Y * 0.75, -e.Size.Z * 0.3) * CFrame.Angles(0, 0, rad(sd == "EyeL" and -14 or 14)), C(14, 14, 18), M.Fabric, nil, w)
      brow.Anchored = false; brow.Massless = true
      local wc = Instance.new("WeldConstraint"); wc.Part0 = e.Parent:IsA("BasePart") and e.Parent or w:FindFirstChild("Head"); wc.Part1 = brow; wc.Parent = brow
    end
  end
  -- epic pass (12-09): slate-blue fur that catches light, a glowing spine ridge, a cyan rim outline, drifting frost motes
  local piv = w:GetPivot()
  for _, d in ipairs(w:GetDescendants()) do
    if d:IsA("BasePart") and d.Material == M.Fabric then
      local l = math.clamp((lum(d.Color) - 0.09) / 0.14, 0, 1)
      local r = piv:PointToObjectSpace(d.Position)
      local top = math.clamp((r.Y - 2.0) / 2.4, 0, 1)
      local k = math.clamp(0.55 * l + 0.45 * top, 0, 1)
      d.Color = C(26, 32, 52):Lerp(C(104, 124, 168), k)
      if d.Name == "Wolf's lean back" and math.abs(r.X) < 0.12 and r.Y > 3.9 then d.Material = M.Neon; d.Color = C(120, 225, 255) end
    end
  end
  local hl = Instance.new("Highlight"); hl.Name = "TitanRim"; hl.FillColor = C(60, 110, 190); hl.FillTransparency = 0.86; hl.OutlineColor = C(120, 230, 255); hl.OutlineTransparency = 0.2
  hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = w
  local body = w:FindFirstChild("Body")
  if body then
    local e = Instance.new("ParticleEmitter"); e.Name = "TitanAura"; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    e.Rate = 26; e.Lifetime = NumberRange.new(1.6, 3.2); e.Speed = NumberRange.new(1.5, 4); e.SpreadAngle = Vector2.new(180, 180)
    e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.5, 0.9), NumberSequenceKeypoint.new(1, 0)})
    e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.25), NumberSequenceKeypoint.new(1, 1)})
    e.Color = ColorSequence.new(C(150, 235, 255)); e.LightEmission = 1; e.Acceleration = V3(0, 2.5, 0); e.Shape = Enum.ParticleEmitterShape.Sphere; e.Parent = body
    e:SetAttribute("BaseRate", 26)
  end
  for _, sd in ipairs({"EyeL", "EyeR"}) do
    local e = w:FindFirstChild(sd, true); local pl = e and e:FindFirstChildOfClass("PointLight")
    if pl then pl.Range = 3.2; pl.Brightness = 3; pl.Color = C(120, 230, 255) end
  end
  w:ScaleTo(H.TS)
  w:PivotTo(cf)
  w:SetAttribute("Base", cf)
  return w
end
-- ===== cast =====
local function castAt(name, as, x, z, yaw, y) local m = G.cast(name, x, z, yaw, as, y); return hip(m) end
local function hat(name, col)
  local m = Instance.new("Model"); m.Name = name
  local brim = G.part("Brim", V3(0.25, 2.3, 2.3), CF() * CFrame.Angles(0, 0, rad(90)), col:Lerp(C(40, 30, 20), 0.25), M.Fabric, Enum.PartType.Cylinder, m)
  local crown = G.part("Crown", V3(1.2, 1.35, 1.35), CF(0, 0.6, 0) * CFrame.Angles(0, 0, rad(90)), col, M.Fabric, Enum.PartType.Cylinder, m)
  G.part("Band", V3(0.3, 1.4, 1.4), CF(0, 0.25, 0) * CFrame.Angles(0, 0, rad(90)), C(250, 240, 220), M.Fabric, Enum.PartType.Cylinder, m)
  m.WorldPivot = CF(); m:PivotTo(CF(0, -300, 0)); m.Parent = stage(); return m
end
local function lipKids(opts)
  opts = opts or {}
  for i, k in ipairs(H.KIDS) do
    if not (opts.skip and opts.skip[k[1]]) then
      castAt(k[1], k[1], k[2], H.LIPZ, 180)
      if opts.hats and k[1] ~= "TownKidPip" then hat("Hat_" .. k[1], H.HATCOL[i]) end
    end
  end
end
local function crowd(n)
  for i, c in ipairs(H.CROWD) do
    if i > (n or 99) then break end
    castAt(c[1], c[1], c[2], c[3], 180 + (c[2] - X0) * 0.6)
  end
end
local function prince(opts)
  castAt("Prince", "Prince", H.PRINCE.X, H.PRINCE.Z, 180 - 20)
  if opts and opts.hat then hat("Hat_Prince", C(120, 40, 160)) end
end
local function dire() local w = G.wolf("Dire", CF(H.DIRE), 1.4, "dire"); return G.ground(w, H.DIRE.X, H.DIRE.Z, 165) end
local function pups(list)
  for i, k in ipairs(list or {1, 2, 3, 5, 6}) do
    local kid = H.KIDS[k]
    local w = G.wolf("Pup" .. k, CF(kid[2] + 0.6, 45, H.LIPZ + 1.6), 0.34, "pup", true); G.ground(w, kid[2] + 0.6, H.LIPZ + 1.8, 180)
  end
end
local function puptags(list) for _, k in ipairs(list or {1, 2, 3, 5, 6}) do G.tag("PTag" .. k, "1 IN 2", "grey", 3.6, 1.2) end end
-- ===== forest-edge wolves (shot 3) =====
local function edgeWolves()
  local spots = {{25987, 150, -40}, {25993, 140, -30}, {26007, 144, 30}, {26013, 156, 40}, {25979, 164, -45}}
  for i, s in ipairs(spots) do local w = G.wolf("Edge" .. i, CF(s[1], 0, s[2]), 1.2, i % 2 == 0 and "dire" or nil, true); G.ground(w, s[1], s[2], s[3]) end
  local eyes = Instance.new("Model"); eyes.Name = "DeepEyes"
  for sd = -1, 1, 2 do
    local e = G.part("Eye", V3(3.2, 2.0, 0.6), CF(X0 + sd * 4.5, 24, 330), C(140, 235, 255), M.Neon, nil, eyes)
    local l = Instance.new("PointLight"); l.Color = C(120, 220, 255); l.Range = 18; l.Brightness = 3; l.Parent = e
  end
  eyes.Parent = stage()
end
-- ===== fx =====
local function dust(name, cf, col, size)
  G.emitter(name, cf, {rate = 0, col = col or C(170, 150, 120), s0 = size or 4, s1 = (size or 4) * 3, a0 = 0.25, l0 = 1.2, l1 = 2.4, v0 = 6, v1 = 18, spread = 80, acc = V3(0, -2, 0), drag = 1.5})
end
local function mist(w)
  local body = w:FindFirstChild("Body"); if not body then return end
  -- the titan's cold aura is already on Body (Mist emitter); make sure it is strong enough at this scale
  for _, d in ipairs(w:GetDescendants()) do if d:IsA("ParticleEmitter") then d.Rate = math.max(d.Rate, 6) end end
end
local function wind(name, cf)
  G.emitter(name, cf, {rate = 0, col = C(230, 235, 240), s0 = 0.6, s1 = 2.5, a0 = 0.5, l0 = 0.5, l1 = 1.0, v0 = 40, v1 = 70, spread = 12, dir = Enum.NormalId.Back})
end
local function titanAt(pos, yaw) local w = G.titan(CF(pos) * CFrame.Angles(0, rad(yaw or 0), 0)); mist(w); return w end

-- ======================= DRAGON CLIFF (WolfValley) =======================
S[1] = function() lipKids({hats = true}); prince({hat = true}); crowd(6) end
S[2] = function() lipKids({hats = true}); prince({hat = true}); crowd() end
S[3] = function() edgeWolves() end
S[4] = function() lipKids({hats = true}); G.ground(G.wolf("RunPup", CF(26030, 45, 9), 0.34, "pup", true), 26030, 9, 90); G.tag("RunTag", "1 IN 2", "grey", 3.6, 1.2) end
S[5] = function() lipKids({hats = true}); pups(); puptags(); prince({hat = true}) end
S[6] = function() lipKids({hats = true}); pups(); prince({hat = true}); dire(); dust("Land", CF(H.DIRE), C(160, 140, 115), 1.2) end
S[7] = function() lipKids({hats = true}); pups(); prince({hat = true}); dire(); G.tag("DTag", "1 IN 10,000", "blue", 6.5, 1.5) end
S[8] = function() lipKids({hats = true}); pups(); prince({hat = true}); dire(); crowd(5) end
S[9] = function() lipKids({hats = true}); pups(); prince({hat = true}); dire(); crowd(); wind("Gust", CF(X0, 50, 40)) end
S[10] = function() lipKids({hats = false}); pups(); crowd(4) end
S[11] = function() titanAt(V3(X0 + 10, 0, 360)); dust("Step", CF(X0 - 4, 1, 330), C(90, 80, 60), 6) end
S[12] = function() titanAt(V3(X0, 0, 250)) end
S[13] = function() lipKids({hats = false}); pups(); prince(); dire(); crowd(); titanAt(V3(X0, 0, 230)); G.tag("TTag", "1 IN 10,000,000", "rainbow", 46, 8) end
S[14] = function() lipKids({hats = false}); pups(); prince(); dire(); crowd(); titanAt(V3(X0, 0, 200)) end
S[15] = function() lipKids({hats = false}); pups(); prince(); dire(); crowd(); titanAt(H.KNEEL); dust("Chin", CF(X0, 46, 26), C(150, 130, 110), 3); hat("Hat_Fall1", H.HATCOL[2]); hat("Hat_Fall2", H.HATCOL[5]) end
S[16] = function() lipKids({hats = false}); pups(); prince(); dire(); crowd(); titanAt(H.KNEEL) end

-- ======================= HUNTERS, THE CHAIN, THE RIDE =======================
local function chainLink(name, cf, sz, col, parent)
  -- one oval link from 4 bars
  local m = Instance.new("Model"); m.Name = name
  local L, W, T = sz * 1.6, sz, sz * 0.28
  G.part("A", V3(T, L, T), cf * CF(-W / 2, 0, 0), col, M.Metal, nil, m)
  G.part("B", V3(T, L, T), cf * CF(W / 2, 0, 0), col, M.Metal, nil, m)
  G.part("C", V3(W + T, T, T), cf * CF(0, L / 2, 0), col, M.Metal, nil, m)
  G.part("D", V3(W + T, T, T), cf * CF(0, -L / 2, 0), col, M.Metal, nil, m)
  m.Parent = parent or stage(); return m
end
function G.chain(name, p0, p1, sz, col)
  local m = Instance.new("Model"); m.Name = name
  local d = (p1 - p0); local n = math.max(2, math.floor(d.Magnitude / (sz * 1.25)))
  for i = 0, n do
    local p = p0 + d * (i / n)
    local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(rad(90), 0, 0) * CFrame.Angles(0, (i % 2) * rad(90), 0)
    chainLink("L" .. i, cf, sz, col or C(150, 150, 160), m)
  end
  m.Parent = stage(); return m
end
local function rider(horseAs, castName, as, cf)
  local h = G.creature("Warhorse", cf, horseAs)
  local r = G.cast(castName, 0, 0, 0, as, 50); hip(r)
  G.seat(r, h)
  return h, r
end
local function hunters(onFoot)
  if onFoot then
    G.creature("Warhorse", ycf(X0 + 4, 45, -24, 180), "Horse1")
    castAt("KnightCaptain", "Captain", X0 + 10, -14, 180)
  else
    rider("Horse1", "KnightCaptain", "Captain", ycf(X0 - 4, 45, -60, 180))
  end
  rider("Horse2", "GuardEast", "Guard1", ycf(X0 + 8, 45, -72, 180))
  rider("Horse3", "GuardWest", "Guard2", ycf(X0 - 14, 45, -76, 180))
  -- the cart with chain number one hundred
  local cart = Instance.new("Model"); cart.Name = "Cart"
  G.part("Bed", V3(9, 1.2, 14), CF(0, 3, 0), C(110, 78, 50), M.Wood, nil, cart)
  for sx = -1, 1, 2 do for sz2 = -1, 1, 2 do
    G.part("Wheel", V3(0.8, 5, 5), CF(sx * 5, 2.5, sz2 * 4.5), C(80, 58, 40), M.Wood, Enum.PartType.Cylinder, cart)
  end end
  for i = 1, 5 do chainLink("Coil" .. i, CF(math.sin(i) * 2, 4.8 + i * 0.5, math.cos(i * 1.3) * 3) * CFrame.Angles(rad(80), rad(i * 37), 0), 2.2, C(140, 140, 150), cart) end
  cart.WorldPivot = CF(); cart:PivotTo(CF(X0 + 2, 45, onFoot and -44 or -95)); cart.Parent = stage()
  local scroll = Instance.new("Model"); scroll.Name = "Decree"
  local paper = G.part("Paper", V3(3.2, 4.4, 0.1), CF(), C(240, 226, 190), M.SmoothPlastic, nil, scroll)
  G.part("RollT", V3(3.6, 0.35, 0.35), CF(0, 2.2, 0) * CFrame.Angles(0, 0, rad(90)), C(200, 170, 120), M.Wood, Enum.PartType.Cylinder, scroll)
  G.part("RollB", V3(3.6, 0.35, 0.35), CF(0, -2.2, 0) * CFrame.Angles(0, 0, rad(90)), C(200, 170, 120), M.Wood, Enum.PartType.Cylinder, scroll)
  local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(320, 440); sg.LightInfluence = 0.4; sg.Parent = paper
  local t1 = Instance.new("TextLabel"); t1.Size = UDim2.fromScale(1, 0.25); t1.BackgroundTransparency = 1; t1.Text = "BY ORDER OF THE KING"; t1.TextScaled = true; t1.Font = Enum.Font.Garamond; t1.TextColor3 = C(80, 40, 20); t1.Parent = sg
  local t2 = Instance.new("TextLabel"); t2.Size = UDim2.fromScale(1, 0.5); t2.Position = UDim2.fromScale(0, 0.25); t2.BackgroundTransparency = 1; t2.Text = "99"; t2.TextScaled = true; t2.Font = Enum.Font.Fondamento; t2.TextColor3 = C(150, 30, 30); t2.Parent = sg
  local t3 = Instance.new("TextLabel"); t3.Size = UDim2.fromScale(1, 0.22); t3.Position = UDim2.fromScale(0, 0.76); t3.BackgroundTransparency = 1; t3.Text = "RARE WOLVES"; t3.TextScaled = true; t3.Font = Enum.Font.Garamond; t3.TextColor3 = C(80, 40, 20); t3.Parent = sg
  scroll.WorldPivot = CF(); scroll:PivotTo(CF(0, -300, 0)); scroll.Parent = stage()
end
-- a giant paw prop resting on the lip (the titan's front paw), with its lower leg going down over the edge
local function bigPaw(cf)
  local w = G.titan(CF(0, -900, 0), "PawSrc")
  local foot = w:FindFirstChild("FrontLFoot", true)
  local knee = w:FindFirstChild("FrontLKnee", true)
  local m = Instance.new("Model"); m.Name = "Paw"
  local ref = foot.CFrame
  for _, d in ipairs(w:GetDescendants()) do
    if d:IsA("BasePart") and d ~= w.PrimaryPart then
      local own = d
      for _, j in ipairs({foot, knee}) do
        if d == j or ((d.Position - j.Position).Magnitude < 10 and j == foot) then
          local c = d:Clone(); c.Anchored = true; c.CanCollide = false
          for _, k in ipairs(c:GetChildren()) do if not k:IsA("DataModelMesh") and not k:IsA("Decal") and not k:IsA("SurfaceAppearance") then k:Destroy() end end
          c.CFrame = cf * ref:ToObjectSpace(d.CFrame); c.Parent = m; break
        end
      end
    end
  end
  w:Destroy()
  m.Parent = stage(); return m
end
S[17] = function() lipKids(); pups(); prince(); dire(); crowd(6); titanAt(H.KNEEL) end
S[18] = S[17]
S[19] = S[17]
S[20] = S[17]
S[21] = function() lipKids(); pups(); prince(); dire(); crowd(6); titanAt(H.KNEEL)
  local pr = stage():FindFirstChild("Prince")
  local leash = G.part("Leash", V3(0.15, 0.15, 3.2), CF(0, -300, 0), C(120, 70, 40), M.Fabric); leash.Name = "Leash"
  local col = G.part("Collar", V3(1.2, 1.2, 0.3), CF(0, -300, 0), C(150, 40, 40), M.Fabric, Enum.PartType.Cylinder); col.Name = "Collar" end
S[22] = function() hunters(); crowd(6) end
S[23] = function() hunters(true); crowd(6); lipKids() end
S[24] = function() titanAt(H.KNEEL)
  local toe = H.TOE
  for i, n in ipairs({"GuardEast", "GuardWest", "KnightCaptain", "KnightSilver"}) do castAt(n, "Puller" .. i, toe.X - 4.5 - i * 3.0, toe.Z - 3.0 - i * 1.2, -72) end
  G.chain("BigChain", V3(toe.X - 18, 3.4, toe.Z - 8.5), V3(toe.X - 2.4, 4.0, toe.Z - 0.8), 1.3)
  -- half a loop round the toe: it does not close
  local loop = Instance.new("Model"); loop.Name = "Loop"
  for i = 0, 4 do
    local a = rad(200 - i * 32)
    local p = toe + V3(math.cos(a) * 2.6, 0.2, math.sin(a) * 2.6)
    chainLink("LL" .. i, CFrame.lookAt(p, toe + V3(0, 0.2, 0)) * CFrame.Angles(0, rad(90), 0) * CFrame.Angles(rad(90) * (i % 2), 0, 0), 1.3, C(150, 150, 160), loop)
  end
  loop.Parent = stage()
  G.tag("ChainTag", "No. 100", "gold", 6, 1.6)
  local fill = G.part("Fill", V3(1, 1, 1), CF(toe + V3(8, 12, -10)), C(0, 0, 0)); fill.Transparency = 1
  local pl = Instance.new("PointLight"); pl.Range = 40; pl.Brightness = 2.5; pl.Color = C(255, 226, 190); pl.Parent = fill end
S[25] = S[24]
S[26] = function() lipKids(); pups(); prince(); dire(); crowd(6); titanAt(H.KNEEL) end
S[27] = S[26]
-- the ride (titan grows to 24x once it stands: "the castle towers looked like candles")
local function bigTitan(cf) local w = G.titan(cf, "Titan"); w:ScaleTo(24); w:PivotTo(cf); w:SetAttribute("Big", true); mist(w); return w end
S[28] = function() bigTitan(CF(X0, 45, -30)); castAt("Hero", "Hero", X0, -300, 180, -300); crowd(8) end
S[29] = function() bigTitan(CF(X0, 45, -60)); castAt("Hero", "Hero", X0, -300, 180, -300) end
S[30] = S[29]

-- ======================= MARKET, GATE =======================
S[31] = function()
  local w = bigTitan(CF(4930, 0, 14) * CFrame.Angles(0, rad(-90), 0)); castAt("Hero", "Hero", 0, -300, 180, -300)
  for i = 1, 12 do
    local d = G.wolf("Dog" .. i, CF(0, -300, 0), 0.32 + (i % 3) * 0.05, "dog", true, i)
    d:SetAttribute("Lane", (i % 4) - 1.5); d:SetAttribute("Lag", 10 + i * 5.5)
  end
end
S[32] = function() local w = bigTitan(CF(7000, 0, 120)); castAt("Hero", "Hero", 0, -300, 180, -300)
  for i, n in ipairs({"GuardEast", "GuardWest"}) do castAt(n, "GateGuard" .. i, 7000 + (i == 1 and 7 or -7), -40, 180) end
  dust("GateDust", CF(7000, 16, -26), C(150, 135, 115), 3) end
S[33] = function() bigTitan(CF(7000, 0, 120)) end
-- ======================= THRONE ROOM (x 6000) =======================
H.THRONE = V3(6000, 0, -33)
local CHAINED = {}
for side = -1, 1, 2 do for row = 1, 2 do for i = 1, 7 do
  table.insert(CHAINED, {6000 + side * (10 + (row - 1) * 6.5), -12 + i * 6.4, side})
end end end
G.CHAINED = CHAINED
local function chainedWolves(withChains)
  for i, c in ipairs(CHAINED) do
    local w = G.wolf("CW" .. i, CF(c[1], 0, c[2]), 0.95, "chained", true)
    G.ground(w, c[1], c[2], c[3] < 0 and -90 or 90, 0.05)
    if withChains then
      local wallX = 6000 + c[3] * 31
      G.chain("Ch" .. i, V3(c[1] + c[3] * 1.5, 4.2, c[2] - 3.2), V3(wallX, 3.5, c[2] - 3.2), 0.55, C(120, 120, 130))
    end
  end
end
local function king()
  local k = castAt("King", "King", H.THRONE.X, H.THRONE.Z + 1.5, 180, 3.2)
  return k
end
local function doorTitan()
  -- the titan's head at the great doors, its right eye in the doorway; its body is outside, below the floor line
  local w = bigTitan(CF(5983, -92, 138))
  return w
end
S[34] = function() chainedWolves(true); king(); doorTitan() end
S[35] = S[34]
S[36] = S[34]
S[37] = S[34]
S[38] = function() chainedWolves(true); king(); doorTitan(); castAt("Hero", "Hero", 6000, 20, 0, 0.1) end
S[39] = S[38]
S[40] = S[38]
S[41] = function() chainedWolves(true); king(); doorTitan(); castAt("Hero", "Hero", 6000, 20, 0, 0.1)
  for i = 1, 6 do G.emitter("Spark" .. i, CF(0, -300, 0), {rate = 0, tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(255, 220, 150), le = 1, s0 = 0.5, s1 = 0.1, a0 = 0, l0 = 0.3, l1 = 0.6, v0 = 10, v1 = 22, spread = 180}) end end
S[42] = function() chainedWolves(false); king(); doorTitan(); castAt("Hero", "Hero", 6000, 20, 0, 0.1) end
S[43] = S[42]
S[44] = function() chainedWolves(false); king(); doorTitan(); castAt("Hero", "Hero", 6000, 20, 0, 0.1); G.tag("Alpha", "ALPHA", "gold", 7, 2.2) end
S[45] = S[42]
S[46] = S[42]
-- ======================= DUSK: the cliff, the dragon =======================
local function dragon()
  local d = G.creature("BabyDragonPurple", CF(0, -600, 0), "Dragon")
  d:ScaleTo(d:GetScale() * 26)
  for _, p in ipairs(d:GetDescendants()) do
    if p:IsA("BasePart") then
      local n = p.Name:lower()
      if n:find("eye") and not n:find("lid") and not n:find("brow") then p.Color = C(255, 140, 40); p.Material = M.Neon
      else p.Color = C(16, 12, 20); p.Material = M.SmoothPlastic end
    elseif p:IsA("Decal") or p:IsA("Texture") then p:Destroy() end
  end
  local hl = Instance.new("Highlight"); hl.Name = "DragonRim"; hl.FillColor = C(255, 90, 40); hl.FillTransparency = 0.82; hl.OutlineColor = C(255, 150, 60); hl.OutlineTransparency = 0.1
  hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = d
  d:PivotTo(CF(X0, -200, -150) * CFrame.Angles(0, rad(180), 0))
  return d
end
S[47] = function() hat("Hat_Fall1", H.HATCOL[2]); hat("Hat_Fall2", H.HATCOL[5]); hat("Hat_Fall3", H.HATCOL[1]) end
S[48] = function() dragon() end
S[49] = function() bigTitan(CF(X0, 45, -190) * CFrame.Angles(0, rad(180), 0)); castAt("Hero", "Hero", 0, -300, 180, -300) end
S[50] = S[49]
S[51] = function() dragon() end
return G
