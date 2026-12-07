-- ServerStorage.Stager (exported from SnailStudio.rbxl, 12-07 final: cinematic sky, shots 11/21/43 v2)
local SS = game.ServerStorage
local C = Color3.fromRGB
local M = Enum.Material
local G = {}
local function stage() return workspace.Stage end
function G.clear() stage():ClearAllChildren() end
function G.groundY(x, z, ignore)
  local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = {stage(), workspace:FindFirstChild("Creatures") or Instance.new("Folder")}
  local r = workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -300, 0), rp)
  return r and r.Position.Y or 0
end
-- place a cast member standing on the ground at x,z facing yaw (deg, 0 = facing -Z)
function G.cast(name, x, z, yaw, as, y)
  local src = SS.Cast:FindFirstChild(name); local m = src:Clone(); m.Name = as or name
  local hum = m:FindFirstChildOfClass("Humanoid")
  local hrp = m.HumanoidRootPart; hrp.Anchored = true
  local gy = y or G.groundY(x, z)
  local hip = hum.HipHeight + hrp.Size.Y / 2
  m:PivotTo(CFrame.new(x, gy + hip, z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
  m.Parent = stage(); return m
end
function G.creature(name, cf, as, scale)
  local lib = SS:FindFirstChild("CreatureLib"); local src = lib and lib:FindFirstChild(name)
  local m
  if src then m = src:Clone() else
    m = Instance.new("Model"); local p = Instance.new("Part"); p.Name = "Root"; p.Size = Vector3.new(4, 4, 6); p.Color = C(255,0,255); p.Anchored = true; p.Parent = m; m.PrimaryPart = p
  end
  m.Name = as or name
  if scale and scale ~= 1 then m:ScaleTo(scale) end
  m:PivotTo(cf); m.Parent = stage(); return m
end
function G.part(name, size, cf, col, mat, shape, parent)
  local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or M.SmoothPlastic
  if shape then p.Shape = shape end; p.Parent = parent or stage(); return p
end
function G.hay(m)
  local h = m.Head
  for i = 1, 9 do
    local p = Instance.new("Part"); p.Name = "Hay"; p.Size = Vector3.new(0.08, 0.08, 0.9); p.Color = C(226, 196, 90); p.Material = M.Fabric; p.CanCollide = false; p.Massless = true
    p.CFrame = h.CFrame * CFrame.new(math.random(-40, 40) / 100, h.Size.Y / 2 + 0.25 + math.random(0, 20) / 100, math.random(-40, 40) / 100) * CFrame.Angles(math.random() * 3, math.random() * 3, 0)
    local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p; w.Parent = p; p.Parent = m
  end
end
function G.emitter(name, cf, props, parentPart)
  local p = parentPart or G.part(name, Vector3.new(1, 1, 1), cf, C(0,0,0)); if not parentPart then p.Transparency = 1 end
  local e = Instance.new("ParticleEmitter"); e.Name = name .. "PE"
  e.Texture = props.tex or "rbxasset://textures/particles/smoke_main.dds"; e.Rate = props.rate or 0
  e.Color = ColorSequence.new(props.col or C(220,200,170)); e.LightEmission = props.le or 0; e.LightInfluence = props.li or 1
  e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, props.s0 or 1), NumberSequenceKeypoint.new(1, props.s1 or 3)})
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, props.a0 or 0.3), NumberSequenceKeypoint.new(1, 1)})
  e.Lifetime = NumberRange.new(props.l0 or 0.8, props.l1 or 1.6); e.Speed = NumberRange.new(props.v0 or 2, props.v1 or 6)
  e.SpreadAngle = Vector2.new(props.spread or 180, props.spread or 180); e.Acceleration = props.acc or Vector3.new(0, 0, 0); e.Drag = props.drag or 1
  e.EmissionDirection = props.dir or Enum.NormalId.Top; e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-40, 40)
  if props.shape then e.Shape = props.shape; e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume end
  e.Parent = p; return p
end
G.SHOTS = {}
local S = G.SHOTS
S[9] = function()
  local gy = G.groundY(1000, 10)
  local pr = G.cast("Prince", 1010, 33, 0); G.hay(pr)
  G.cast("Grandma", 1019, 40, -90, "Grandma")
end
S[10] = function()
  G.cast("Hero", 599.3, -150.2, 160, "Hero", 0.1)
  G.cast("Wizard", 603, -146.5, 0, "Wizard", 0.1)
end
S[11] = function()
  local w = G.cast("Wizard", 603, -146.5, 0, "Wizard", 0.1)
  local ut = w:FindFirstChild("UpperTorso") or w.HumanoidRootPart
  local cf = ut.CFrame * CFrame.new(0, 0.35, -1.55)
  local egg = G.part("MagicEgg", Vector3.new(0.78, 1.02, 0.78), cf, C(175,72,20), M.Neon)
  egg.Transparency = 0.05; egg.CastShadow = false
  local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = egg
  local core = G.part("EggCore", Vector3.new(0.5, 0.68, 0.5), cf, C(255,120,30), M.Neon); core.CastShadow = false
  local sm2 = Instance.new("SpecialMesh"); sm2.MeshType = Enum.MeshType.Sphere; sm2.Parent = core
  local pl = Instance.new("PointLight"); pl.Color = C(255,150,60); pl.Range = 10; pl.Brightness = 2; pl.Shadows = true; pl.Parent = egg
  local sp = G.emitter("EggSpark", cf, {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 10, col = C(255,205,130), le = 1, s0 = 0.22, s1 = 0.04, a0 = 0, l0 = 0.7, l1 = 1.5, v0 = 0.4, v1 = 1.4, spread = 180})
  sp.Size = Vector3.new(1.2, 1.4, 1.2); sp.EggSparkPE.Shape = Enum.ParticleEmitterShape.Box
end
S[15] = function()
  local win = workspace.SnailWorld.Home.Window
  local top = G.part("ShaftA", Vector3.new(0.2, 0.2, 0.2), win.CFrame, C(0,0,0)); top.Transparency = 1
  local bot = G.part("ShaftB", Vector3.new(0.2, 0.2, 0.2), win.CFrame * CFrame.new(0, -9, -14), C(0,0,0)); bot.Transparency = 1
  local a0, a1 = Instance.new("Attachment", top), Instance.new("Attachment", bot)
  local b = Instance.new("Beam"); b.Name = "WinShaft"; b.Attachment0 = a0; b.Attachment1 = a1; b.Width0 = 4; b.Width1 = 10; b.FaceCamera = true; b.LightEmission = 1; b.LightInfluence = 0
  b.Color = ColorSequence.new(C(255,150,60)); b.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(1, 1)}); b.Parent = top
  G.emitter("Motes", CFrame.new(852, 6, 132), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 25, col = C(255,190,120), le = 1, li = 0, s0 = 0.15, s1 = 0, l0 = 3, l1 = 5, v0 = 0.1, v1 = 0.3, shape = Enum.ParticleEmitterShape.Box})
  workspace.Stage.Motes.Size = Vector3.new(20, 10, 20)
end
S[16] = function()
  G.cast("King", 1410, 28.6, 0, "King", 6)
end
S[17] = function()
  local h = G.cast("Herald", 1776, -14, 0, "Herald", 8.6)
  -- giant curled horn made of segments, mouthpiece at the herald's mouth, bell up-forward
  local head = h.Head
  local base = head.CFrame * CFrame.new(0, -0.15, -0.7)
  local horn = Instance.new("Model"); horn.Name = "Horn"; horn.Parent = workspace.Stage
  local cf = base
  for i = 0, 11 do
    local r = 0.16 + i * 0.09
    local seg = G.part("HornSeg", Vector3.new(0.6, r * 2, r * 2), cf * CFrame.Angles(0, math.rad(90), 0), C(222,182,70), M.Metal, Enum.PartType.Cylinder, horn)
    cf = cf * CFrame.new(0, 0.05 * i, -0.5) * CFrame.Angles(math.rad(7), math.rad(-6), 0)
  end
  local bell = G.part("HornBell", Vector3.new(0.5, 3.2, 3.2), cf * CFrame.Angles(0, math.rad(90), 0), C(236,196,80), M.Metal, Enum.PartType.Cylinder, horn)
  G.emitter("HornBlast", cf * CFrame.new(0, 0, -1), {rate = 0, col = C(255,240,210), s0 = 1, s1 = 6, a0 = 0.5, l0 = 0.4, l1 = 0.8, v0 = 20, v1 = 30, spread = 25, dir = Enum.NormalId.Front})
end
S[21] = function()
  G.cast("King", 1410, 31, 0, "King", 6)
  -- v2 (12-07): fill the stands in front of the long lens so "the whole town" reads as a crowd
  local crowd = workspace.SnailWorld.Crowd:GetChildren()
  table.sort(crowd, function(p, q) return p.Name < q.Name end)
  local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
  rp.FilterDescendantsInstances = {stage(), workspace.SnailWorld.Crowd, workspace:FindFirstChild("Creatures") or Instance.new("Folder")}
  local rng = Random.new(21); local n = 0
  for _, z in ipairs({26, 30, 34, 38}) do
    for x = 1679, 1713, 2.7 do
      local near = false
      for _, f in ipairs(crowd) do local p = f:GetPivot().Position; if math.abs(p.X - x) < 2.2 and math.abs(p.Z - z) < 1.5 then near = true break end end
      if not near then
        local r = workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -100, 0), rp)
        if r and r.Position.Y > 1.0 then
          local m = crowd[rng:NextInteger(1, #crowd)]:Clone(); n += 1; m.Name = "XFan" .. n
          for _, s in ipairs(m:GetDescendants()) do if s:IsA("LuaSourceContainer") then s:Destroy() end end
          local hum = m:FindFirstChildOfClass("Humanoid"); local hrp = m:FindFirstChild("HumanoidRootPart")
          local hip = (hum and hum.HipHeight or 2) + (hrp and hrp.Size.Y / 2 or 1)
          m:PivotTo(CFrame.new(x + rng:NextNumber(-0.3, 0.3), r.Position.Y + hip, z + rng:NextNumber(-0.3, 0.3)) * CFrame.Angles(0, math.rad(rng:NextNumber(-14, 14)), 0))
          if hrp then hrp.Anchored = true end
          m.Parent = stage()
        end
      end
    end
  end
end
S[24] = function()
  local pr = G.cast("Prince", 1556, 2, 0, "Prince", 0.1); G.hay(pr)
end
S[26] = function()
  G.cast("Mira", 1445, 25.6, 0, "Mira", 1.5)
end
S[40] = function()
  G.cast("King", 1410, 31, 0, "King", 6)
  G.emitter("Gust", CFrame.new(1410, 9, 26), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(255,230,140), le = 0.6, s0 = 0.3, s1 = 0.1, l0 = 0.8, l1 = 1.4, v0 = 25, v1 = 40, spread = 30, dir = Enum.NormalId.Back})
end
S[41] = function()
  local pr = G.cast("Prince", 1404, -1, 90, "Prince", 0.3); G.hay(pr)
  G.emitter("StompDust", CFrame.new(1404, 0.6, -1), {rate = 0, col = C(190,160,120), s0 = 0.6, s1 = 2.5, a0 = 0.4, l0 = 0.5, l1 = 1, v0 = 3, v1 = 6, spread = 80})
end
local ORANGE = C(255,140,40)
function G.seat(rider, mount, yOff)
  local seat = mount:FindFirstChild("Saddle", true)
  local hrp = rider.HumanoidRootPart
  local lt = rider.LowerTorso
  local d = hrp.Position.Y - (lt.Position.Y - lt.Size.Y / 2)
  rider:PivotTo(seat.CFrame * CFrame.new(0, seat.Size.Y / 2 + d - 0.35 + (yOff or 0), 0.2))
  hrp.Anchored = false
  local w = Instance.new("WeldConstraint"); w.Part0 = seat; w.Part1 = hrp; w.Parent = hrp
  rider:SetAttribute("Seated", true)
  return rider
end
function G.fxclone(name, cf, scale, recolor)
  local m = workspace.FX[name]:Clone()
  if scale and scale ~= 1 then
    m:ScaleTo(scale)
    for _, d in ipairs(m:GetDescendants()) do
      if d:IsA("ParticleEmitter") then
        local kps = {}; for _, kp in ipairs(d.Size.Keypoints) do table.insert(kps, NumberSequenceKeypoint.new(kp.Time, kp.Value * scale, kp.Envelope * scale)) end
        d.Size = NumberSequence.new(kps); d.Speed = NumberRange.new(d.Speed.Min * scale, d.Speed.Max * scale)
      elseif d:IsA("Beam") then d.Width0 = d.Width0 * scale; d.Width1 = d.Width1 * scale end
    end
  end
  if recolor then
    for _, d in ipairs(m:GetDescendants()) do
      if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
        local c0 = d.Color.Keypoints[1].Value
        local lum = (c0.R + c0.G + c0.B) / 3
        d.Color = ColorSequence.new(C(255, 230, 170):Lerp(C(255, 120, 30), 1 - lum * 0.6), C(255, 90, 20))
      elseif d:IsA("PointLight") then d.Color = C(255, 140, 50)
      elseif d:IsA("BasePart") and d.Material == M.Neon then d.Color = recolor end
    end
  end
  m:PivotTo(cf); m.Parent = stage(); return m
end
function G.shards(name, at, n, col)
  local f = Instance.new("Folder"); f.Name = name; f.Parent = stage()
  local rng = Random.new(5)
  for i = 1, n do
    local p = Instance.new("WedgePart"); p.Name = "Shard"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
    p.Size = Vector3.new(rng:NextNumber(0.3, 0.9), rng:NextNumber(0.5, 1.4), rng:NextNumber(0.1, 0.25)); p.Color = col or C(246, 222, 170); p.Material = M.SmoothPlastic
    p.CFrame = CFrame.new(at); p.Transparency = 1
    p:SetAttribute("Dir", Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.3, 1.2), rng:NextNumber(-1, 1)).Unit * rng:NextNumber(8, 22))
    p:SetAttribute("Spin", Vector3.new(rng:NextNumber(-6, 6), rng:NextNumber(-6, 6), rng:NextNumber(-6, 6)))
    p:SetAttribute("Origin", at)
    p.Parent = f
  end
  return f
end
function G.flashBall(cf) local b = G.part("Flash", Vector3.new(1, 1, 1), cf, C(255, 236, 200), M.Neon, Enum.PartType.Ball); b.Transparency = 1; b.CastShadow = false; return b end
function G.shock(cf) local d = G.part("Shock", Vector3.new(0.08, 1, 1), cf * CFrame.Angles(0, 0, math.rad(90)), C(255, 210, 150), M.Neon, Enum.PartType.Cylinder); d.Transparency = 1; d.CastShadow = false; return d end
local RACE_Y = 0.3
S[22] = function()
  G.cast("Hero", 1606, -1.5, 90, "Hero", RACE_Y)
  G.creature("PebbleShell", CFrame.new(1604, RACE_Y, 0.6) * CFrame.Angles(0, math.rad(90), 0), "Shell")
  local gr = G.creature("Griffin", CFrame.new(1470, RACE_Y, -2) * CFrame.Angles(0, math.rad(90), 0), "Griffin")
  G.seat(G.cast("Prince", 0, 0, 0, "Prince", 50), gr)
  local b = G.creature("Boar", CFrame.new(1490, RACE_Y, 3) * CFrame.Angles(0, math.rad(90), 0), "Boar", 1.35)
  G.seat(G.cast("Brick", 0, 0, 0, "Brick", 50), b)
end
S[23] = function()
  G.cast("Hero", 1568, 0.5, 90, "Hero", 0.1)
  G.creature("PebbleShell", CFrame.new(1566.5, 0.1, -1.2) * CFrame.Angles(0, math.rad(-90), 0), "Shell")
  local gr = G.creature("Griffin", CFrame.new(1552, 0.1, 0) * CFrame.Angles(0, math.rad(-90), 0), "Griffin")
  G.seat(G.cast("Prince", 0, 0, 0, "Prince", 50), gr)
  G.emitter("LandDust", CFrame.new(1552, 0.5, 0), {rate = 0, col = C(200,180,150), s0 = 1.5, s1 = 5, a0 = 0.4, l0 = 0.6, l1 = 1.2, v0 = 6, v1 = 12, spread = 80})
end
S[25] = function()
  G.creature("PebbleShell", CFrame.new(1561, 0.1, -3) * CFrame.Angles(0, math.rad(-90), 0), "Shell")
  local gr = G.creature("Griffin", CFrame.new(1546, 0.1, 1) * CFrame.Angles(0, math.rad(-90), 0), "Griffin")
  G.seat(G.cast("Prince", 0, 0, 0, "Prince", 50), gr)
  G.emitter("WingDust", CFrame.new(1559, 0.6, -1), {rate = 0, col = C(220,200,170), s0 = 1, s1 = 4, a0 = 0.5, l0 = 0.5, l1 = 1, v0 = 8, v1 = 16, spread = 60, dir = Enum.NormalId.Front})
end
local function canyonFX()
  local mist = G.emitter("Mist", CFrame.new(1561, -62, -14), {rate = 12, col = C(200,210,230), s0 = 8, s1 = 16, a0 = 0.8, l0 = 4, l1 = 6, v0 = 0.5, v1 = 1.5, spread = 180, shape = Enum.ParticleEmitterShape.Box})
  mist.Size = Vector3.new(30, 4, 60)
end
S[27] = function()
  G.creature("PebbleShell", CFrame.new(1561, -6, -14), "Shell")
  canyonFX()
end
S[28] = function()
  G.creature("PebbleShell", CFrame.new(1561, -30, -14), "Shell")
  canyonFX()
  G.fxclone("CircleA", CFrame.new(1561, -67.5, -14), 2.4, ORANGE); stage().CircleA.Name = "CircA"
  G.fxclone("CircleB", CFrame.new(1561, -67.45, -14), 2.4, ORANGE); stage().CircleB.Name = "CircB"
  local up = G.emitter("Droplets", CFrame.new(1561, -67, -14), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(190,225,255), le = 0.8, li = 0, s0 = 0.35, s1 = 0.1, a0 = 0.1, l0 = 2.5, l1 = 4, v0 = 5, v1 = 10, spread = 6, shape = Enum.ParticleEmitterShape.Box})
  up.Size = Vector3.new(22, 1, 22)
  local emb = G.emitter("Embers", CFrame.new(1561, -30, -14), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(255,150,50), le = 1, li = 0, s0 = 0.3, s1 = 0, a0 = 0, l0 = 0.8, l1 = 1.6, v0 = 2, v1 = 6, spread = 180})
end
S[29] = function()
  local sh = G.creature("PebbleShell", CFrame.new(1561, -30, -14), "Shell")
  canyonFX()
  G.fxclone("CircleA", CFrame.new(1561, -67.5, -14), 2.4, ORANGE); stage().CircleA.Name = "CircA"
  G.fxclone("CircleB", CFrame.new(1561, -67.45, -14), 2.4, ORANGE); stage().CircleB.Name = "CircB"
  G.shards("Shards", Vector3.new(1561, -28.9, -14), 22)
  G.flashBall(CFrame.new(1561, -28.9, -14))
  G.shock(CFrame.new(1561, -67.3, -14))
  local d = G.creature("PebbleDragon", CFrame.new(1561, -34, -14), "Dragon", 1.3)
  G.fxclone("AuraMax", CFrame.new(1561, -28, -14), 3, ORANGE); stage().AuraMax.Name = "AuraMaxO"
  G.emitter("Burst", CFrame.new(1561, -29, -14), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(255,200,120), le = 1, li = 0, s0 = 0.8, s1 = 0, a0 = 0, l0 = 0.6, l1 = 1.2, v0 = 20, v1 = 45, spread = 180})
end
S[30] = function()
  canyonFX()
  local d = G.creature("PebbleDragon", CFrame.new(1561, -9, -18), "Dragon", 1.15)
  G.fxclone("CircleA", CFrame.new(1561, -67.5, -14), 2.4, ORANGE); stage().CircleA.Name = "CircA"
  G.fxclone("CircleB", CFrame.new(1561, -67.45, -14), 2.4, ORANGE); stage().CircleB.Name = "CircB"
  G.fxclone("AuraBolt", CFrame.new(1561, -30, -12), 3.2, ORANGE); stage().AuraBolt.Name = "AuraBoltO"
  local sp = G.emitter("Spray", CFrame.new(1561, -67, -12), {rate = 0, col = C(220,235,255), s0 = 2, s1 = 7, a0 = 0.3, l0 = 1, l1 = 2, v0 = 15, v1 = 30, spread = 35})
  local emb = G.emitter("Embers", CFrame.new(1561, -36, -12), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 40, col = C(255,150,50), le = 1, li = 0, s0 = 0.45, s1 = 0, a0 = 0, l0 = 1.5, l1 = 3, v0 = 3, v1 = 9, spread = 180})
  for _, nm in ipairs({"AuraBoltO", "Embers"}) do local o = stage():FindFirstChild(nm); if o then if o:IsA("Model") then o:PivotTo(o:GetPivot() + Vector3.new(0, 27, -6)) elseif o:IsA("BasePart") then o.CFrame = o.CFrame + Vector3.new(0, 27, -6) end end end
end
S[31] = function()
  canyonFX()
  G.creature("PebbleDragon", CFrame.new(1561, -36, -12), "Dragon", 1.3)
  G.fxclone("AuraBolt", CFrame.new(1561, -30, -12), 3.2, ORANGE); stage().AuraBolt.Name = "AuraBoltO"
  local emb = G.emitter("Embers", CFrame.new(1561, -26, -18), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 30, col = C(255,150,50), le = 1, li = 0, s0 = 0.4, s1 = 0, a0 = 0, l0 = 1.5, l1 = 3, v0 = 2, v1 = 6, spread = 180})
  local mist2 = G.emitter("FaceMist", CFrame.new(1561, -22, -22), {rate = 10, col = C(255,190,140), s0 = 5, s1 = 10, a0 = 0.75, l0 = 2, l1 = 3, v0 = 1, v1 = 3, spread = 180, shape = Enum.ParticleEmitterShape.Box})
  mist2.Size = Vector3.new(12, 2, 4)
end
S[32] = function()
  G.cast("Hero", 1556, -1, 0, "Hero", 0.1)
  G.creature("PebbleDragon", CFrame.new(1561, 8, -30) * CFrame.Angles(0, math.rad(180), 0), "Dragon", 1.3)
  G.fxclone("AuraBolt", CFrame.new(1561, 14, -30), 3.2, ORANGE); stage().AuraBolt.Name = "AuraBoltO"
end
S[33] = function()
  G.cast("Hero", 1556, -1, -90, "Hero", 0.1)
  G.creature("PebbleDragon", CFrame.new(1561, -60, -15) * CFrame.Angles(0, math.rad(90), 0), "Dragon", 1.3)
  local sp = G.emitter("WaterSpiral", CFrame.new(1561, -60, -15), {rate = 0, col = C(210,230,255), s0 = 2.5, s1 = 6, a0 = 0.3, l0 = 0.8, l1 = 1.6, v0 = 2, v1 = 6, spread = 180})
  G.emitter("LandDust", CFrame.new(1572, 0.6, 0), {rate = 0, col = C(210,190,160), s0 = 2, s1 = 7, a0 = 0.35, l0 = 0.8, l1 = 1.5, v0 = 14, v1 = 22, spread = 88, dir = Enum.NormalId.Top})
end

local function mount(name, cf, rider, scale)
  local m = G.creature(name, cf, name, scale)
  if rider then G.seat(G.cast(rider, 0, 0, 0, rider, 50), m) end
  return m
end
local Y90 = CFrame.Angles(0, math.rad(90), 0)
S[18] = function()
  local gy = G.groundY(1772, 0)
  for _, e in ipairs({{"Griffin","Prince",1772.5,-8.5},{"Boar","Brick",1771.5,-3},{"Ram","RacerRam",1772.2,1.6},{"Lizard","RacerLizard",1771.8,5.4},{"Stag","RacerStag",1772.6,9.4}}) do
    mount(e[1], CFrame.new(e[3], gy, e[4]) * Y90, e[2])
  end
  G.part("Chalk", Vector3.new(0.35, 0.05, 24), CFrame.new(1769, gy + 0.02, 0), C(240,240,235))
  local d = G.emitter("StartDust", CFrame.new(1773, gy + 0.6, 0), {rate = 0, col = C(205,185,145), s0 = 3, s1 = 10, a0 = 0.35, l0 = 1.2, l1 = 2.4, v0 = 3, v1 = 9, spread = 70})
  d.Size = Vector3.new(6, 1, 22); d.StartDustPE.Shape = Enum.ParticleEmitterShape.Box
end
S[19] = function()
  local gy = G.groundY(1770, 0)
  G.part("Chalk", Vector3.new(0.35, 0.05, 24), CFrame.new(1769, gy + 0.02, 0), C(240,240,235))
  G.creature("PebbleShell", CFrame.new(1770.55, gy, 0) * Y90, "Shell")
  local h = G.emitter("Haze", CFrame.new(1770, gy + 2.5, 0), {rate = 5, col = C(225,200,150), s0 = 5, s1 = 9, a0 = 0.8, l0 = 4, l1 = 6, v0 = 0.2, v1 = 0.6, spread = 180})
  h.Size = Vector3.new(14, 3, 10); h.HazePE.Shape = Enum.ParticleEmitterShape.Box
end
S[20] = function()
  local gy = G.groundY(1764, 0)
  G.cast("Hero", 1764.5, 1.2, 90, "Hero")
  G.creature("PebbleShell", CFrame.new(1763.2, gy, -1.0) * Y90, "Shell")
  local lt = Instance.new("Model"); lt.Name = "Lettuce"; lt.Parent = stage()
  G.part("Stick", Vector3.new(0.14, 0.14, 3.4), CFrame.new(1762, 2, 0), C(120,84,50), Enum.Material.Wood, nil, lt)
  G.part("Leaf", Vector3.new(1.0, 0.12, 0.9), CFrame.new(1760, 1.5, 0), C(120,190,70), Enum.Material.Grass, nil, lt)
  G.part("Leaf2", Vector3.new(0.8, 0.1, 0.7), CFrame.new(1760, 1.4, 0), C(150,210,90), Enum.Material.SmoothPlastic, nil, lt)
end
S[34] = function()
  mount("PebbleDragon", CFrame.new(1572, 0.1, 0) * Y90, "Hero", 1.3).Name = "Dragon"
  local f = Instance.new("Folder"); f.Name = "SpeedLines"; f.Parent = stage()
  for i = 1, 26 do local p = G.part("Line" .. i, Vector3.new(0.06, 0.06, 7), CFrame.new(1600, 50, 0), C(255,245,225), Enum.Material.Neon, nil, f); p.Transparency = 1 end
  G.emitter("Trail", CFrame.new(1572, 6, 0), {rate = 0, col = C(255,150,60), le = 1, s0 = 0.6, s1 = 0, a0 = 0.2, l0 = 0.5, l1 = 0.9, v0 = 0, v1 = 1, spread = 180})
end
S[35] = function()
  local gy = G.groundY(1500, -2)
  mount("Boar", CFrame.new(1500, gy, -2) * Y90, "Brick")
  mount("PebbleDragon", CFrame.new(1560, 24, 0) * Y90, "Hero", 1.3).Name = "Dragon"
  local sh = G.part("Shadow", Vector3.new(0.05, 22, 22), CFrame.new(1560, gy + 0.08, 0) * CFrame.Angles(0, 0, math.rad(90)), C(0,0,0), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder); sh.Transparency = 0.55
  G.emitter("Gust", CFrame.new(1500, gy + 0.5, -2), {rate = 0, col = C(205,185,145), s0 = 2, s1 = 7, a0 = 0.35, l0 = 0.8, l1 = 1.6, v0 = 8, v1 = 16, spread = 80})
end
S[36] = function()
  mount("Griffin", CFrame.new(1470, 16, 0) * Y90, "Prince")
  mount("PebbleDragon", CFrame.new(1520, 20, -4) * Y90, "Hero", 1.3).Name = "Dragon"
  G.emitter("Wake", CFrame.new(1520, 20, -4), {rate = 0, col = C(255,255,255), le = 0.6, s0 = 0.5, s1 = 0, a0 = 0.3, l0 = 0.35, l1 = 0.6, v0 = 0, v1 = 2, spread = 180})
end
S[37] = function()
  local gy = G.groundY(1470, 0)
  for _, e in ipairs({{"Boar","Brick",1505,-2},{"Ram","RacerRam",1490,3},{"Lizard","RacerLizard",1476,-2.5},{"Stag","RacerStag",1462,2.5},{"Griffin","Prince",1444,-1}}) do
    mount(e[1], CFrame.new(e[3], gy, e[4]) * Y90, e[2])
  end
  mount("PebbleDragon", CFrame.new(1530, 30, 0) * Y90, "Hero", 1.3).Name = "Dragon"
  local sh = G.part("Shadow", Vector3.new(0.05, 26, 26), CFrame.new(1530, gy + 0.08, 0) * CFrame.Angles(0, 0, math.rad(90)), C(0,0,0), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder); sh.Transparency = 0.6
end
S[38] = function()
  local gy = G.groundY(1444, -1)
  mount("Griffin", CFrame.new(1444, gy, -1) * Y90, "Prince")
end
S[39] = function()
  mount("PebbleDragon", CFrame.new(1484, 16, 0) * Y90, "Hero", 1.3).Name = "Dragon"
  local cf = G.emitter("Confetti", CFrame.new(1410, 17, 0), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(255,215,90), le = 0.4, s0 = 0.5, s1 = 0.3, a0 = 0, l0 = 1.5, l1 = 2.5, v0 = 10, v1 = 22, spread = 70})
  local pe = cf.ConfettiPE
  pe.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C(255,215,90)), ColorSequenceKeypoint.new(0.5, C(255,140,50)), ColorSequenceKeypoint.new(1, C(255,255,255))})
  pe.Acceleration = Vector3.new(0, -14, 0); pe.RotSpeed = NumberRange.new(-300, 300); pe.Shape = Enum.ParticleEmitterShape.Box
  cf.Size = Vector3.new(2, 1, 22)
  G.part("Banner1", Vector3.new(0.1, 7, 3.2), CFrame.new(1408.3, 13.5, -7.5), C(200,40,40), Enum.Material.Fabric)
  G.part("Banner2", Vector3.new(0.1, 7, 3.2), CFrame.new(1408.3, 13.5, 7.5), C(230,180,40), Enum.Material.Fabric)
  G.emitter("Gust", CFrame.new(1410, 0.8, 0), {rate = 0, col = C(205,185,145), s0 = 2, s1 = 8, a0 = 0.35, l0 = 0.8, l1 = 1.6, v0 = 10, v1 = 20, spread = 80})
end
S[42] = function()
  local gy = G.groundY(1392, 0)
  G.creature("PebbleDragon", CFrame.new(1391, gy, 0.5) * Y90, "Dragon", 1.0); G.cast("Hero", 1384, -3.5, 0, "Hero")
  local ring = G.emitter("SmokeRing", CFrame.new(1380, 10, 0), {rate = 0, col = C(235,230,225), s0 = 0.7, s1 = 1.5, a0 = 0.15, l0 = 1.8, l1 = 2.4, v0 = 0.7, v1 = 0.9, spread = 0})
  ring.Size = Vector3.new(1.6, 0.2, 1.6)
  local pe = ring.SmokeRingPE
  pe.Shape = Enum.ParticleEmitterShape.Cylinder; pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface; pe.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
  pe.Acceleration = Vector3.new(-1.4, 0.25, 0)
end

local function sphereMesh(p) local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = p; return p end
local function stoneify(m)
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") then d.Material = Enum.Material.Slate; local g = 150 + math.random(-12, 12); d.Color = C(g, g, g - 4)
      if d:IsA("MeshPart") then pcall(function() d.TextureID = "" end) end
    elseif d:IsA("Decal") then d.Transparency = 1
    elseif d:IsA("SurfaceAppearance") or d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Highlight") then d:Destroy() end
  end
  for _, a in ipairs(m:GetDescendants()) do if a:IsA("Accessory") or a:IsA("BodyColors") or a:IsA("Clothing") or a:IsA("ShirtGraphic") then a:Destroy() end end
end
S[1] = function()
  G.cast("Hero", 600, -305, 0, "Hero")
  G.creature("Griffin", CFrame.new(600, 0.5 - 16, -322) * CFrame.Angles(0, math.rad(180), 0), "Griffin")
  G.shards("Shards", Vector3.new(600, 7.2, -322), 26)
  G.flashBall(CFrame.new(600, 7.2, -322))
  local gl = G.part("EggGlow", Vector3.one, CFrame.new(600, 7.2, -318), C(0,0,0)); gl.Transparency = 1
  local pl = Instance.new("PointLight"); pl.Color = C(255, 205, 110); pl.Range = 34; pl.Brightness = 0; pl.Parent = gl
  G.emitter("Sparks", CFrame.new(600, 7.2, -322), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(255,215,110), le = 1, s0 = 0.6, s1 = 0.1, a0 = 0, l0 = 0.8, l1 = 1.6, v0 = 18, v1 = 34, spread = 180})
end
S[2] = function()
  local cols = {C(245,238,220), C(170,205,235), C(160,215,150), C(235,150,140)}
  local list = {{"RacerRam","Ram",1},{"RacerLizard","Lizard",0.8},{"RacerStag","Stag",0.75},{"Brick","Boar",0.45}}
  for i, e in ipairs(list) do
    local z = 50 + (i - 1) * 7
    local gy = G.groundY(1248, z)
    G.cast(e[1], 1250.5, z, 90, e[1])
    sphereMesh(G.part("Egg" .. i, Vector3.new(1.7, 2.3, 1.7), CFrame.new(1247.6, gy + 1.15, z), cols[i]))
    local c = G.creature(e[2], CFrame.new(1247.2, gy - 40, z) * CFrame.Angles(0, math.rad(90), 0), "Beast" .. i, e[3])
    c:SetAttribute("GY", gy)
    G.emitter("Pop" .. i, CFrame.new(1247.6, gy + 1.2, z), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(255,225,140), le = 1, s0 = 0.5, s1 = 0.1, a0 = 0, l0 = 0.5, l1 = 1.0, v0 = 6, v1 = 14, spread = 180})
  end
end
S[3] = function()
  local kinds = {{"Ram", 0.85}, {"Stag", 0.8}, {"Boar", 0.55}, {"Lizard", 0.6}, {"Griffin", 0.4}}
  local riders = {"Herald", "Brick", "Prince", "RacerLizard", "King"}
  local i = 0
  for _, x in ipairs({1110, 1124, 1138, 1152, 1166}) do for _, z in ipairs({176, 196}) do
    i += 1; local kd = kinds[(i - 1) % 5 + 1]
    local m = G.creature(kd[1], CFrame.new(x, 4, z) * CFrame.Angles(0, math.rad(z < 186 and 180 or 0), 0), "Statue" .. i, kd[2])
    local r = G.cast(riders[(i + 1) % 5 + 1], 0, 0, 0, "Rider" .. i, 60)
    pcall(function() r:ScaleTo(math.clamp(kd[2] * 1.1, 0.6, 1)) end)
    pcall(function() G.seat(r, m) end)
    local hrp = r:FindFirstChild("HumanoidRootPart"); if hrp then hrp.Anchored = true end
    stoneify(m); stoneify(r)
  end end
  local pl = G.part("GoldPlaque", Vector3.new(0.12, 0.9, 2.4), CFrame.new(1183.35, 3.4, 186), C(240,180,70), Enum.Material.Neon)
  local sh = G.part("Shaft", Vector3.new(36, 7, 7), CFrame.new(1188, 20, 186) * CFrame.Angles(0, 0, math.rad(90)), C(255,225,150), Enum.Material.Neon, Enum.PartType.Cylinder); sh.Transparency = 0.94
  local dm = G.emitter("Motes", CFrame.new(1188, 8, 186), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 8, col = C(255,230,170), le = 1, s0 = 0.15, s1 = 0.15, a0 = 0.2, l0 = 4, l1 = 6, v0 = 0.2, v1 = 0.5, spread = 180})
  dm.Size = Vector3.new(6, 10, 6); dm.MotesPE.Shape = Enum.ParticleEmitterShape.Box
end
S[4] = function()
  local gy = G.groundY(1072, 161)
  local g = G.creature("Griffin", CFrame.new(1070, gy, 161) * CFrame.Angles(0, math.rad(-90), 0), "Griffin")
  G.seat(G.cast("Prince", 0, 0, 0, "Prince", 50), g)
end
S[6] = function()
  local gy = G.groundY(851, 134)
  G.cast("Hero", 851, 135.8, 0, "Hero")
  G.creature("PebbleShell", CFrame.new(851, gy, 133.2) * CFrame.Angles(0, math.rad(20), 0), "Shell")
  for i, dx in ipairs({-1.9, 1.9}) do
    sphereMesh(G.part("Half" .. i, Vector3.new(1.8, 0.8, 1.8), CFrame.new(851 + dx, gy + 0.35, 133.9) * CFrame.Angles(0, 0, math.rad(dx > 0 and 25 or -25)), C(245,238,220)))
  end
end
S[7] = function()
  local gy = G.groundY(799, 150)
  G.creature("PebbleShell", CFrame.new(799, gy, 150) * CFrame.Angles(0, math.rad(90), 0), "Shell")
end
S[8] = function()
  local gy = G.groundY(1010, 30)
  local g = G.creature("Griffin", CFrame.new(1012, gy, 32) * CFrame.Angles(0, math.rad(90), 0), "Griffin")
  G.seat(G.cast("Prince", 0, 0, 0, "Prince", 50), g)
  local hay = Instance.new("Model"); hay.Name = "HayPile"; hay.Parent = stage()
  for i = 1, 7 do local a = i * 0.9; local r = (i % 3) * 0.9
    sphereMesh(G.part("Hay" .. i, Vector3.new(4.2 - r, 2.6 - r * 0.4, 4.2 - r), CFrame.new(1012 + math.cos(a) * r, gy + 0.9, 25 + math.sin(a) * r), C(222,190,90), Enum.Material.Grass, nil, hay)) end
  G.emitter("HayPoof", CFrame.new(1012, gy + 1.5, 25), {rate = 0, col = C(230,200,110), s0 = 0.4, s1 = 0.2, a0 = 0, l0 = 0.8, l1 = 1.4, v0 = 6, v1 = 12, spread = 70})
end
S[12] = function()
  G.cast("Mira", 604.6, -1.0, -90, "Mira", 0.5)
  G.creature("PebbleShell", CFrame.new(607, 1.35, -1) * CFrame.Angles(0, math.rad(-60), 0), "Shell")
  local sign = G.part("PebbleSign", Vector3.new(3.2, 1.3, 0.15), CFrame.new(606, 2.1, -2.3), C(205,160,105), Enum.Material.Wood)
  local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(320, 130); sg.Parent = sign
  local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.Text = "PEBBLE"; tl.Font = Enum.Font.Cartoon; tl.TextScaled = true; tl.TextColor3 = C(235,110,40); tl.Parent = sg
  local sh = G.part("SunShaft", Vector3.new(16, 3.4, 3.6), CFrame.lookAt(Vector3.new(611, 8, 0), Vector3.new(605, 1, -1)) * CFrame.new(0, 0, -7) * CFrame.Angles(0, math.rad(90), 0), C(255,225,160), Enum.Material.Neon); sh.Transparency = 0.9
end
S[13] = function()
  G.cast("Mira", 605.0, -1.0, -90, "Mira", 0.5)
  G.creature("PebbleShell", CFrame.new(607, 1.35, -1) * CFrame.Angles(0, math.rad(-60), 0), "Shell")
end
S[14] = function()
  local gy = G.groundY(850, 166)
  G.creature("PebbleShell", CFrame.new(850, gy, 166) * CFrame.Angles(0, math.rad(30), 0), "Shell")
  local tree = Instance.new("Model"); tree.Name = "Tree"; tree.Parent = stage()
  G.part("Trunk", Vector3.new(1.6, 9, 1.6), CFrame.new(856, gy + 4.5, 169), C(110,80,55), Enum.Material.Wood, nil, tree)
  sphereMesh(G.part("Crown", Vector3.new(9, 7, 9), CFrame.new(856, gy + 10.5, 169), C(90,150,70), Enum.Material.Grass, nil, tree))
  local au = Instance.new("Model"); au.Name = "Autumn"; au.Parent = stage()
  for i = 1, 40 do G.part("Leaf", Vector3.new(0.6, 0.06, 0.45), CFrame.new(842 + math.random() * 18, gy + 0.05, 159 + math.random() * 16) * CFrame.Angles(0, math.random() * 6, 0), ({C(220,120,40), C(200,80,30), C(235,170,60)})[i % 3 + 1], Enum.Material.SmoothPlastic, nil, au) end
  for i = 1, 6 do G.part("ShellLeaf", Vector3.new(0.6, 0.06, 0.45), CFrame.new(849.5 + math.random(), gy + 2.0 + math.random() * 0.3, 165.5 + math.random()) * CFrame.Angles(0.3, math.random() * 6, 0.2), C(220,120,40), Enum.Material.SmoothPlastic, nil, au) end
  local lf = G.emitter("LeafFall", CFrame.new(856, gy + 11, 169), {rate = 0, col = C(220,120,40), s0 = 0.4, s1 = 0.4, a0 = 0, l0 = 3, l1 = 4, v0 = 1, v1 = 2, spread = 40, dir = Enum.NormalId.Bottom})
  lf.Size = Vector3.new(9, 2, 9); lf.LeafFallPE.Shape = Enum.ParticleEmitterShape.Box
  local wi = Instance.new("Model"); wi.Name = "Winter"; wi.Parent = stage()
  G.part("SnowGround", Vector3.new(30, 0.3, 22), CFrame.new(850, gy + 0.15, 167), C(240,244,250), Enum.Material.Snow, nil, wi)
  sphereMesh(G.part("SnowCap", Vector3.new(2.2, 1.1, 2.8), CFrame.new(850, gy + 2.3, 166), C(245,248,252), Enum.Material.Snow, nil, wi))
  local sf = G.emitter("SnowFall", CFrame.new(850, gy + 14, 166), {rate = 0, col = C(255,255,255), s0 = 0.25, s1 = 0.25, a0 = 0, l0 = 4, l1 = 5, v0 = 2, v1 = 3, spread = 30, dir = Enum.NormalId.Bottom})
  sf.Size = Vector3.new(30, 1, 24); sf.SnowFallPE.Shape = Enum.ParticleEmitterShape.Box
  local sp = Instance.new("Model"); sp.Name = "Spring"; sp.Parent = stage()
  for i = 1, 36 do local x, z = 842 + math.random() * 18, 159 + math.random() * 16
    if (Vector3.new(x, 0, z) - Vector3.new(850, 0, 166)).Magnitude > 2 then
      G.part("Stem", Vector3.new(0.08, 0.7, 0.08), CFrame.new(x, gy + 0.35, z), C(70,140,60), Enum.Material.SmoothPlastic, nil, sp)
      G.part("Bloom", Vector3.new(0.45, 0.45, 0.45), CFrame.new(x, gy + 0.75, z), ({C(250,120,160), C(255,220,80), C(170,140,250), C(255,255,255)})[i % 4 + 1], Enum.Material.SmoothPlastic, Enum.PartType.Ball, sp) end end
end
S[43] = function()
  G.cast("King", 960, 178.0, 0, "King", 6.5)
  G.cast("Hero", 960, 174.3, 0, "Hero", 5.2)
  G.creature("PebbleDragon", CFrame.new(962.2, 7.7, 183), "Dragon", 1.0)
  local sw = Instance.new("Model"); sw.Name = "Sword"; sw.Parent = stage()
  local blade = G.part("Blade", Vector3.new(0.28, 4.2, 0.1), CFrame.new(960, 10, 178), C(220,225,235), Enum.Material.Metal, nil, sw)
  G.part("Guard", Vector3.new(1.4, 0.2, 0.25), CFrame.new(960, 7.8, 178), C(230,185,60), Enum.Material.Metal, nil, sw)
  G.part("Grip", Vector3.new(0.22, 0.9, 0.22), CFrame.new(960, 7.25, 178), C(90,55,35), Enum.Material.Wood, nil, sw)
  sw.PrimaryPart = blade
  local gs = G.emitter("GoldSparkle", CFrame.new(960, 12, 175), {tex = "rbxasset://textures/particles/sparkles_main.dds", rate = 0, col = C(255,215,110), le = 1, s0 = 0.4, s1 = 0.1, a0 = 0, l0 = 1.5, l1 = 2.5, v0 = 0.5, v1 = 2, spread = 180})
  gs.Size = Vector3.new(22, 8, 10); gs.GoldSparklePE.Shape = Enum.ParticleEmitterShape.Box
  local shf = G.part("Shaft", Vector3.new(30, 6, 6), CFrame.new(960, 21, 176.5) * CFrame.Angles(0, 0, math.rad(90)), C(255,225,150), Enum.Material.Neon, Enum.PartType.Cylinder); shf.Transparency = 0.9
end
S[44] = function()
  local gy = G.groundY(1594, -14)
  local d = G.creature("PebbleDragon", CFrame.new(1594, gy, -14) * CFrame.Angles(0, math.rad(-90), 0), "Dragon", 1.3)
  G.seat(G.cast("Hero", 0, 0, 0, "Hero", 50), d)
end
S[45] = function()
  local gy = G.groundY(1768, 2)
  G.cast("Mira", 1768, 2, 0, "Mira")
  G.creature("Turtle", CFrame.new(1768, gy + 3, 0.5), "Turtle")
end

S[5] = function()
  local gy = G.groundY(915, -10)
  mount("Boar", CFrame.new(912.5, gy, -14) * CFrame.Angles(0, math.rad(180), 0), "Brick")
  local w = Instance.new("Model"); w.Name = "Wagon"; w.Parent = stage()
  local wx, wz = 919.2, 4
  G.part("Bed", Vector3.new(5, 0.8, 9), CFrame.new(wx, gy + 2.3, wz), C(120,82,50), Enum.Material.WoodPlanks, nil, w)
  for _, s in ipairs({-1, 1}) do G.part("Side", Vector3.new(0.3, 1.2, 9), CFrame.new(wx + s * 2.4, gy + 3.2, wz), C(105,72,44), Enum.Material.WoodPlanks, nil, w) end
  for _, s in ipairs({-1, 1}) do for _, f in ipairs({-1, 1}) do
    G.part("Wheel", Vector3.new(0.5, 3.4, 3.4), CFrame.new(wx + s * 2.75, gy + 1.7, wz + f * 3.2), C(90,62,40), Enum.Material.Wood, Enum.PartType.Cylinder, w) end end
  G.part("Tongue", Vector3.new(0.35, 0.35, 5), CFrame.new(wx, gy + 1.9, wz + 6.8) * CFrame.Angles(math.rad(-12), 0, 0), C(105,72,44), Enum.Material.Wood, nil, w)
  sphereMesh(G.part("Hay", Vector3.new(5.2, 3.6, 8.8), CFrame.new(wx, gy + 3.9, wz), C(222,190,90), Enum.Material.Grass, nil, w))
  G.emitter("Snort", CFrame.new(915, gy + 3, -8), {rate = 0, col = C(215,195,160), s0 = 0.8, s1 = 3, a0 = 0.3, l0 = 0.6, l1 = 1.1, v0 = 6, v1 = 10, spread = 25, dir = Enum.NormalId.Front})
  local kd = G.emitter("KickDust", CFrame.new(915, gy + 0.5, -14), {rate = 0, col = C(205,185,145), s0 = 1.5, s1 = 4, a0 = 0.45, l0 = 0.6, l1 = 1.2, v0 = 2, v1 = 5, spread = 70})
end

return G
