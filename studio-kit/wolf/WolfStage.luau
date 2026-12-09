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
  local spots = {{25991, 146, 14}, {25999, 138, -4}, {26008, 150, -16}, {26016, 166, -10}, {25984, 162, 10}}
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
return G
