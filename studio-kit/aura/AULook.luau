-- ReplicatedStorage.AULook (Claude, 12-13 v3 realism upgrade): the town as a place, real light, physical effects.
-- LK.dress()      Edit, once (saved with the place): laundry lines, chimney smoke, warm window lights, edge clutter with contact shadows,
--                 distant hills (terrain), a material pass on the plastic background (OuterTown), banner hinges.
-- LK.live(S, t, o) client, every frame: banners, pennants and laundry move in the wind; birds wheel over the roofs.
-- LK.crack*/LK.debris/LK.sky* : the physical stone break (a crack that travels, thick fragments on gravity that bounce and rest, a dust
--                 plume) and the noon sky going dark as a sky event (light drains, shadows swing and stretch, stars come out one by one).
local LK = {}
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local K = require(RS:WaitForChild("AUCommon"):Clone())
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, clamp, pi, abs, floor = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs, math.floor
local M = Enum.Material
local O = K.O.sq
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function noise(x, s) return math.noise(x, (s or 0) * 1.37 + 0.31, 0.77) * 2 end
local NS, NK, CS, CK = NumberSequence.new, NumberSequenceKeypoint.new, ColorSequence.new, ColorSequenceKeypoint.new

local function part(par, name, size, cf, col, mat, shape)
  local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or M.SmoothPlastic
  p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  if shape then p.Shape = shape end
  p.Parent = par
  return p
end
LK.part = part
local function folder(name, par) local f = par:FindFirstChild(name); if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = par end; return f end
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local GLOW = "rbxasset://textures/particles/forcefield_glow_main.dds"

-- a soft contact shadow (ambient occlusion) under an object: a dark radial blob on the ground
function LK.blob(par, pos, rx, rz, a)
  local p = part(par, "ContactShadow", V3(rx * 2, 0.02, rz * 2), CF(pos.X, pos.Y + 0.015, pos.Z), C(0, 0, 0))
  p.Transparency = 1; p.CastShadow = false
  local d = Instance.new("Decal"); d.Face = Enum.NormalId.Top; d.Texture = GLOW; d.Color3 = C(0, 0, 0); d.Transparency = 1 - (a or 0.55); d.Parent = p
  return p
end

-- ===== the dressing (Edit, once) =====
local LINEN = {C(232, 226, 210), C(214, 204, 184), C(176, 160, 132), C(150, 82, 64), C(92, 110, 140), C(196, 188, 164), C(122, 140, 98)}
function LK.dress()
  local root = K.root()
  local old = root:FindFirstChild("Dress3"); if old then old:Destroy() end
  local F = folder("Dress3", root)
  local rng = Random.new(1213)
  local report = {}
  -- 1. chimney smoke and warm windows on the inner ring of houses
  local nsmoke, nwin = 0, 0
  for _, h in ipairs(root.Houses:GetChildren()) do
    local piv = h:GetPivot().Position
    local inward = V3(piv.X - O.X, 0, piv.Z - O.Z); inward = inward.Magnitude > 0.1 and inward.Unit or V3(0, 0, 1)
    local cap = h:FindFirstChild("ChimneyCap", true) or h:FindFirstChild("Chimney", true)
    if cap and rng:NextNumber() < 0.7 then
      local a = Instance.new("Attachment"); a.Name = "SmokeAt"; a.WorldPosition = cap.Position + V3(0, cap.Size.Y / 2 + 0.3, 0); a.Parent = cap
      local e = Instance.new("ParticleEmitter"); e.Name = "ChimneySmoke"; e.Texture = SMOKE; e.Rate = rng:NextNumber(2.5, 4.5)
      e.Lifetime = NumberRange.new(7, 11); e.Speed = NumberRange.new(1.4, 2.4); e.SpreadAngle = Vector2.new(8, 8); e.EmissionDirection = Enum.NormalId.Top
      e.Size = NS({NK(0, 1.2), NK(0.4, 4.2), NK(1, 8.5)}); e.Transparency = NS({NK(0, 0.62), NK(0.2, 0.5), NK(1, 1)})
      e.Color = CS(C(218, 214, 208), C(196, 194, 192)); e.LightInfluence = 1; e.LightEmission = 0; e.Acceleration = V3(1.1, 0.35, 0.5); e.Drag = 0.25
      e.RotSpeed = NumberRange.new(-12, 12); e.Rotation = NumberRange.new(0, 360); e.ZOffset = 0; e.Parent = a
      nsmoke += 1
    end
    for _, g in ipairs(h:GetDescendants()) do
      if g:IsA("BasePart") and (g.Name == "Glass" or g.Name == "DormerGlass" or g.Name == "ShopGlass") and rng:NextNumber() < 0.45 then
        local a = Instance.new("Attachment"); a.Name = "RoomLight"; a.WorldPosition = g.Position + inward * 2.2; a.Parent = g
        local l = Instance.new("PointLight"); l.Name = "Warm"; l.Color = C(255, 184, 110); l.Brightness = 1.6; l.Range = 7; l.Shadows = false; l.Parent = a
        g:SetAttribute("Warm", true)
        nwin += 1
      end
    end
  end
  report[#report + 1] = "smoke " .. nsmoke .. " warm windows " .. nwin
  -- 2. laundry lines across the gaps between neighbouring houses (upper floor height), shirts and sheets that move in the wind
  local houses = {}
  for _, h in ipairs(root.Houses:GetChildren()) do
    local p = h:GetPivot().Position; local d = V3(p.X - O.X, 0, p.Z - O.Z)
    if d.Magnitude < 80 then houses[#houses + 1] = {h = h, a = math.atan2(d.X, -d.Z), r = d.Magnitude} end
  end
  table.sort(houses, function(a, b) return a.a < b.a end)
  local LF = folder("Laundry", F)
  local nl = 0
  for i = 1, #houses do
    local a, b = houses[i], houses[i % #houses + 1]
    local da = (b.a - a.a) % (2 * pi)
    if da > 0.12 and da < 0.5 and rng:NextNumber() < 0.6 then
      local r = math.min(a.r, b.r) - 2.5
      local y = 13 + rng:NextNumber(-1, 1.5)
      local p0 = O + V3(sin(a.a + 0.05) * r, y, -cos(a.a + 0.05) * r)
      local p1 = O + V3(sin(b.a - 0.05) * r, y, -cos(b.a - 0.05) * r)
      local L = (p1 - p0).Magnitude
      if L > 6 and L < 30 then
        nl += 1
        local line = Instance.new("Model"); line.Name = "Line" .. nl; line.Parent = LF
        local sag = 0.06 * L
        local function at(u) return p0:Lerp(p1, u) - V3(0, sag * 4 * u * (1 - u), 0) end
        local N = 10
        for k = 0, N - 1 do
          local q0, q1 = at(k / N), at((k + 1) / N)
          local rp = part(line, "Rope", V3(0.06, 0.06, (q1 - q0).Magnitude + 0.04), CFrame.lookAt((q0 + q1) / 2, q1), C(150, 128, 96), M.Fabric)
          rp.CastShadow = false
        end
        local u = rng:NextNumber(0.08, 0.16)
        while u < 0.9 do
          local w = rng:NextNumber(1.0, 2.4); local hgt = rng:NextNumber(1.2, 2.6)
          local top = at(u)
          local dir = (p1 - p0).Unit
          local cl = part(line, "Cloth", V3(w, hgt, 0.05), CFrame.lookAt(top, top + dir:Cross(V3(0, 1, 0))) * CF(0, -hgt / 2, 0), LINEN[rng:NextInteger(1, #LINEN)], M.Fabric)
          cl:SetAttribute("Hinge", CFrame.lookAt(top, top + dir:Cross(V3(0, 1, 0))))
          cl:SetAttribute("H", hgt)
          for _, pg in ipairs({-0.42, 0.42}) do part(line, "Peg", V3(0.08, 0.22, 0.1), CF(top + dir * (pg * w)), C(196, 170, 120), M.Wood) end
          u += (w + rng:NextNumber(0.4, 1.4)) / L
        end
      end
    end
  end
  report[#report + 1] = "laundry lines " .. nl
  -- 3. edge clutter in clusters round the square's rim (r 58-64), clear of the lanes; each object sits on a contact shadow
  local CL = folder("Clutter", F)
  local lanes = {{214, 236}, {350, 10}, {160, 200}}   -- the stable lane, the gate front, the hero's path south
  local function inLane(deg) for _, l in ipairs(lanes) do local a, b = l[1], l[2]; if (a < b and deg > a and deg < b) or (a > b and (deg > a or deg < b)) then return true end end; return false end
  local nc = 0
  for k = 0, 23 do
    local deg = k * 15 + rng:NextNumber(-4, 4)
    if not inLane(deg) then
      local a = rad(deg); local r = rng:NextNumber(58.5, 63.5)
      local base = O + V3(sin(a) * r, 0, -cos(a) * r)
      local out = V3(sin(a), 0, -cos(a))
      local side = out:Cross(V3(0, 1, 0))
      local kind = k % 6
      if kind == 0 then      -- sacks
        for s = 1, 3 do
          local p = base + side * (s - 2) * 1.3 + out * rng:NextNumber(-0.3, 0.3)
          local sk = part(CL, "Sack", V3(1.2, 1.5, 1.0), CF(p + V3(0, 0.72, 0)) * ANG(rad(rng:NextNumber(-8, 8)), rng:NextNumber(0, 6), rad(rng:NextNumber(-6, 6))), C(186, 160, 116), M.Fabric)
          local mm = Instance.new("SpecialMesh"); mm.MeshType = Enum.MeshType.Sphere; mm.Parent = sk
          LK.blob(CL, p, 0.9, 0.8, 0.5)
        end
      elseif kind == 1 then  -- a woodpile against the wall
        for row = 0, 2 do for c = 0, 4 - row do
          local p = base + side * ((c - (4 - row) / 2) * 0.62) + V3(0, 0.32 + row * 0.56, 0)
          part(CL, "Log", V3(2.2, 0.6, 0.6), CFrame.lookAt(p, p + out) * ANG(0, rad(90), 0) * ANG(rad(rng:NextNumber(0, 360)), 0, 0), C(118, 84, 56):Lerp(C(150, 116, 80), rng:NextNumber()), M.Wood, Enum.PartType.Cylinder)
        end end
        LK.blob(CL, base, 2.0, 1.4, 0.55)
      elseif kind == 2 then  -- baskets with apples / bread
        for s = 1, 2 do
          local p = base + side * (s - 1.5) * 1.6
          part(CL, "Basket", V3(0.9, 1.4, 1.4), CF(p + V3(0, 0.45, 0)) * ANG(0, 0, rad(90)), C(170, 130, 78), M.WoodPlanks, Enum.PartType.Cylinder)
          for f = 1, 6 do part(CL, "Apple", V3(0.34, 0.34, 0.34), CF(p + V3(rng:NextNumber(-0.4, 0.4), 0.92 + rng:NextNumber(0, 0.12), rng:NextNumber(-0.4, 0.4))), (s == 1) and C(170, 40, 36) or C(196, 150, 84), M.SmoothPlastic, Enum.PartType.Ball) end
          LK.blob(CL, p, 0.9, 0.9, 0.55)
        end
      elseif kind == 3 then  -- a hand cart, tipped forward on its legs
        local cf = CFrame.lookAt(base + V3(0, 0, 0), base + side) * ANG(0, rad(rng:NextNumber(-20, 20)), 0)
        part(CL, "CartBed", V3(2.4, 0.25, 3.6), cf * CF(0, 1.35, 0) * ANG(rad(-8), 0, 0), C(132, 96, 62), M.WoodPlanks)
        for _, sx in ipairs({-1, 1}) do
          part(CL, "CartSide", V3(0.12, 0.7, 3.6), cf * CF(sx * 1.2, 1.7, 0) * ANG(rad(-8), 0, 0), C(120, 86, 56), M.WoodPlanks)
          part(CL, "Wheel", V3(0.22, 2.2, 2.2), cf * CF(sx * 1.35, 1.1, 0.6), C(96, 70, 48), M.Wood, Enum.PartType.Cylinder)
          part(CL, "Handle", V3(0.14, 0.14, 2.2), cf * CF(sx * 0.9, 1.0, -2.6) * ANG(rad(-20), 0, 0), C(140, 104, 66), M.Wood)
        end
        part(CL, "Hay", V3(2.0, 0.6, 3.0), cf * CF(0, 1.75, 0.1) * ANG(rad(-8), 0, 0), C(214, 180, 96), M.Grass)
        LK.blob(CL, base, 2.0, 2.4, 0.5)
      elseif kind == 4 then  -- buckets and a broom against the wall
        for s = 1, 2 do local p = base + side * (s - 1.5) * 1.1; part(CL, "Bucket", V3(1.0, 0.9, 0.9), CF(p + V3(0, 0.5, 0)) * ANG(0, 0, rad(90)), C(110, 90, 70), M.WoodPlanks, Enum.PartType.Cylinder); LK.blob(CL, p, 0.6, 0.6, 0.5) end
        local bp = base + out * 1.0 + side * 1.8
        part(CL, "BroomStick", V3(0.12, 4.0, 0.12), CF(bp + V3(0, 2.0, 0)) * ANG(rad(-14), 0, 0), C(150, 116, 76), M.Wood)
        part(CL, "BroomHead", V3(0.9, 0.9, 0.35), CF(bp + V3(0, 0.45, -0.45)) * ANG(rad(-14), 0, 0), C(196, 166, 96), M.Grass)
      else                   -- stacked crates with a sheet thrown over
        for s = 1, 2 do local p = base + side * (s - 1.5) * 1.9; part(CL, "Crate", V3(1.8, 1.6, 1.8), CF(p + V3(0, 0.8, 0)) * ANG(0, rad(rng:NextNumber(-10, 10)), 0), C(150, 112, 74), M.WoodPlanks); LK.blob(CL, p, 1.2, 1.2, 0.55) end
        part(CL, "Crate", V3(1.6, 1.4, 1.6), CF(base + V3(0, 2.3, 0)) * ANG(0, rad(18), 0), C(140, 104, 70), M.WoodPlanks)
        part(CL, "Sheet", V3(2.2, 0.08, 2.0), CF(base + V3(0.2, 3.05, 0)) * ANG(rad(4), rad(18), rad(-6)), C(196, 186, 160), M.Fabric)
      end
      nc += 1
    end
  end
  report[#report + 1] = "clutter clusters " .. nc
  -- 4. contact shadows under the existing props (stalls, barrels, crates, tubs, lamp posts)
  local nb = 0
  local dr = root:FindFirstChild("Dressing")
  if dr then
    for _, m in ipairs(dr:GetChildren()) do
      if m.Name == "MarketStall" or m.Name == "Barrel" or m.Name == "Crate" or m.Name == "Tub" or m.Name == "LampPost" then
        local ok, cf, size = pcall(function() return m:GetBoundingBox() end)
        if ok then LK.blob(CL, V3(cf.Position.X, 0, cf.Position.Z), size.X * 0.62 + 0.3, size.Z * 0.62 + 0.3, m.Name == "MarketStall" and 0.45 or 0.55); nb += 1 end
      end
    end
  end
  report[#report + 1] = "prop shadows " .. nb
  -- 5. distant hills (terrain), so the far background is layered country, not a void
  local T = workspace.Terrain
  local nh = 0
  for k = 0, 17 do
    local a = k / 18 * 2 * pi + rng:NextNumber(-0.1, 0.1)
    local r = rng:NextNumber(560, 820)
    local c = O + V3(sin(a) * r, -60 + rng:NextNumber(-10, 30), -cos(a) * r)
    pcall(function() T:FillBall(c, rng:NextNumber(110, 170), (k % 3 == 0) and M.LeafyGrass or M.Grass) end)
    nh += 1
  end
  report[#report + 1] = "hills " .. nh
  -- 6. the plastic background (OuterTown, the clock town's far houses) gets real materials by colour
  local nm = 0
  local ot = root:FindFirstChild("OuterTown")
  if ot then
    for _, d in ipairs(ot:GetDescendants()) do
      if d:IsA("BasePart") and (d.Material == M.SmoothPlastic or d.Material == M.Plastic) and not d:FindFirstChildOfClass("Texture") then
        local h, s, v = d.Color:ToHSV()
        local nmMat
        if s < 0.15 and v > 0.7 then nmMat = M.Plaster elseif (h > 0.02 and h < 0.12) and s > 0.3 and v < 0.6 then nmMat = M.WoodPlanks
        elseif (h < 0.05 or h > 0.95) and s > 0.35 then nmMat = M.ClayRoofTiles elseif s < 0.2 and v < 0.7 then nmMat = M.Slate else nmMat = M.Plaster end
        pcall(function() d.Material = nmMat end); nm += 1
      end
    end
  end
  report[#report + 1] = "outer materials " .. nm
  return table.concat(report, " | ")
end

-- ===== the live world (client, every frame) =====
local LIVE = {}
local function hinges()
  if LIVE.flags then return LIVE.flags end
  local list = {}
  local root = K.root()
  local bl = root:FindFirstChild("BannerLines")
  if bl then
    for _, d in ipairs(bl:GetDescendants()) do
      if d:IsA("BasePart") and (d.Name == "Flag" or d.Name == "Pennant" or d.Name == "FlagTip") then
        -- hinge = the top edge of the part (the rope); it swings about the rope's direction
        local cf = d.CFrame
        local up = cf.UpVector
        local hinge = cf * CF(0, d.Size.Y / 2, 0)
        list[#list + 1] = {p = d, cf0 = cf, hinge = hinge, seed = (d.Position.X * 0.37 + d.Position.Z * 0.21) % 10, up = up, h = d.Size.Y}
      end
    end
  end
  local lf = root:FindFirstChild("Dress3") and root.Dress3:FindFirstChild("Laundry")
  if lf then
    for _, d in ipairs(lf:GetDescendants()) do
      if d:IsA("BasePart") and d.Name == "Cloth" then
        local hg = d:GetAttribute("Hinge")
        if hg then list[#list + 1] = {p = d, cf0 = d.CFrame, hinge = hg, seed = (d.Position.X * 0.29 + d.Position.Z * 0.43) % 10, h = d:GetAttribute("H") or 2, cloth = true} end
      end
    end
  end
  LIVE.flags = list
  return list
end
-- wind 0 (limp, the hush) .. 1 (normal breeze) .. 3 (the boom gust); t = action time
function LK.wind(t, wind)
  wind = wind or 1
  for _, f in ipairs(hinges()) do
    if f.p.Parent then
      local g = (0.55 + 0.45 * noise(t * 0.35, f.seed)) * wind
      local flut = noise(t * (f.cloth and 1.6 or 2.6), f.seed + 3) * (f.cloth and 0.10 or 0.16) * math.min(wind, 1.5)
      local ang = rad(f.cloth and 14 or 22) * g + flut
      local tw = rad(6) * noise(t * 0.9, f.seed + 7) * math.min(wind, 1)
      local rel = f.hinge:ToObjectSpace(f.cf0)
      f.p.CFrame = f.hinge * ANG(-ang, tw, 0) * rel
    end
  end
end
function LK.windReset() for _, f in ipairs(hinges()) do if f.p.Parent then f.p.CFrame = f.cf0 end end end
-- birds: a few dark birds wheeling high over the roofs (scripted, deterministic on time)
function LK.birds(par, t, on)
  local B = LIVE.birds
  if not (B and B[1] and B[1].Parent) then
    B = {}
    for k = 1, 9 do
      local m = Instance.new("Model"); m.Name = "Bird" .. k
      local body = part(m, "Body", V3(0.35, 0.3, 0.9), CF(0, -500, 0), C(60, 58, 62), M.SmoothPlastic); body.CastShadow = false
      local wl = part(m, "WingL", V3(1.3, 0.06, 0.5), CF(0, -500, 0), C(70, 68, 72), M.SmoothPlastic); wl.CastShadow = false
      local wr = part(m, "WingR", V3(1.3, 0.06, 0.5), CF(0, -500, 0), C(70, 68, 72), M.SmoothPlastic); wr.CastShadow = false
      m.Parent = par; B[k] = m
    end
    LIVE.birds = B
  end
  for k, m in ipairs(B) do
    if not on then m:PivotTo(CF(0, -500, 0)) else
      local ph = k * 0.7
      local R = 34 + (k % 3) * 9
      local a = t * (0.32 + 0.04 * (k % 4)) + ph
      local c = O + V3(-10 + (k % 2) * 25, 46 + (k % 4) * 4 + 3 * sin(t * 0.6 + k), -20)
      local p = c + V3(cos(a) * R, 0, sin(a) * R)
      local dir = V3(-sin(a), 0.05 * cos(t + k), cos(a))
      local cf = CFrame.lookAt(p, p + dir) * ANG(0, 0, rad(-18))
      local flap = sin(t * 9 + k * 1.3) * rad(34) * (0.6 + 0.4 * sin(t * 0.5 + k))
      m.Body.CFrame = cf
      m.WingL.CFrame = cf * CF(-0.15, 0, 0) * ANG(0, 0, flap) * CF(-0.62, 0, 0)
      m.WingR.CFrame = cf * CF(0.15, 0, 0) * ANG(0, 0, -flap) * CF(0.62, 0, 0)
    end
  end
end

-- ===== the stone breaking =====
-- the crack that travels: a jagged path up and down the stone's front from the handprint; u 0..1 = how far it has run
function LK.crackPath()
  if LIVE.cpath then return LIVE.cpath end
  local rng = Random.new(41)
  local pts = {}
  local x = 0
  for y = 3.4, 16.6, 0.55 do x = clamp(x + rng:NextNumber(-0.32, 0.32), -0.55, 0.55); pts[#pts + 1] = V3(x, y, 0) end
  local down = {}
  x = 0
  for y = 3.4, 0.6, -0.55 do x = clamp(x + rng:NextNumber(-0.25, 0.25), -0.4, 0.4); down[#down + 1] = V3(x, y, 0) end
  LIVE.cpath = {up = pts, down = down}
  return LIVE.cpath
end
function LK.crack(par, u, glow, front)
  local cp = LK.crackPath()
  local C0 = LIVE.crack
  if not (C0 and C0.F and C0.F.Parent) then
    C0 = {F = Instance.new("Model"), segs = {}}
    C0.F.Name = "TravelCrack"; C0.F.Parent = par
    local all = {}
    for i = 1, #cp.up - 1 do all[#all + 1] = {cp.up[i], cp.up[i + 1], (i - 1) / (#cp.up - 1)} end
    for i = 1, #cp.down - 1 do all[#all + 1] = {cp.down[i], cp.down[i + 1], (i - 1) / (#cp.down - 1) * 0.6} end
    for i, s in ipairs(all) do
      -- the fissure itself is dark broken stone; a faint light sits deep inside it; every 4th segment carries a light inside the stone
      local p = part(C0.F, "Crack", V3(0.09, 0.09, (s[2] - s[1]).Magnitude + 0.05), CF(0, -500, 0), C(36, 36, 42), M.Slate)
      p.CastShadow = false
      local g = part(C0.F, "Deep", V3(0.035, 0.035, (s[2] - s[1]).Magnitude), CF(0, -500, 0), C(200, 212, 240), M.Neon); g.CastShadow = false; g.Transparency = 1
      local l = nil
      if i % 4 == 0 then l = Instance.new("PointLight"); l.Range = 7; l.Color = C(206, 218, 255); l.Brightness = 0; l.Shadows = true; l.Parent = g end
      C0.segs[i] = {p = p, g = g, l = l, a = s[1], b = s[2], at = s[3]}
    end
    local tip = part(C0.F, "Tip", V3(0.2, 0.2, 0.2), CF(0, -500, 0), C(230, 236, 255), M.Neon); tip.Transparency = 1
    local l = Instance.new("PointLight"); l.Range = 10; l.Color = C(214, 226, 255); l.Brightness = 0; l.Shadows = true; l.Parent = tip
    C0.tip = tip; C0.light = l
    LIVE.crack = C0
  end
  -- the stone's front face: the handprint side (+Z of the stone)
  local base = CF(K.O.stone) * CF(0, 0, front or 2.35)
  local maxAt = 0
  for _, s in ipairs(C0.segs) do
    local on = u > 0 and s.at <= u
    if on then
      local a, b = base * s.a, base * s.b
      local k = clamp((u - s.at) * 8, 0, 1)
      s.p.CFrame = CFrame.lookAt((a + b) / 2, b); s.p.Transparency = 1 - k
      local inside = CF(0, 0, -0.16)   -- deeper into the stone than the dark edges
      s.g.CFrame = CFrame.lookAt((a + b) / 2, b) * inside; s.g.Transparency = 1 - 0.55 * k * (glow or 1)
      if s.l then s.l.Brightness = 2.2 * k * (glow or 1) end
      if s.at > maxAt then maxAt = s.at; C0.tip.CFrame = CF(b) * CF(0, 0, -0.5) end
    else s.p.CFrame = CF(0, -500, 0); s.g.CFrame = CF(0, -500, 0); if s.l then s.l.Brightness = 0 end end
  end
  C0.light.Brightness = (u > 0 and u < 1.2) and 2.5 * (glow or 1) or 0
end
function LK.crackHide() local C0 = LIVE.crack; if C0 and C0.F then for _, s in ipairs(C0.segs) do s.p.CFrame = CF(0, -500, 0) end; C0.light.Brightness = 0 end end

-- thick stone fragments on gravity: they burst from the seam, fall, bounce on the dais (restitution 0.3) and come to rest.
-- tau = action time since the crack (seconds). Deterministic, so slow motion simply plays tau slower.
local G = 38   -- studs / s^2 (Roblox scale: 1 stud ~ 0.28 m)
local function ground(p)
  local r = V3(p.X - O.X, 0, p.Z - O.Z).Magnitude
  if r < 6.2 then return 2.7 elseif r < 7.3 then return 1.8 elseif r < 8.4 then return 0.9 end
  return 0
end
function LK.debris(par, tau, o)
  o = o or {}
  local D = LIVE.debris
  if not (D and D.F and D.F.Parent) then
    D = {F = Instance.new("Model"), bits = {}}
    D.F.Name = "Debris"; D.F.Parent = par
    local rng = Random.new(925)
    for k = 1, (o.n or 64) do
      local big = k <= 10
      local s = big and V3(rng:NextNumber(0.6, 1.2), rng:NextNumber(0.35, 0.75), rng:NextNumber(0.5, 1.0)) or V3(rng:NextNumber(0.16, 0.45), rng:NextNumber(0.12, 0.32), rng:NextNumber(0.15, 0.4))
      local p
      if k % 3 == 0 then p = Instance.new("Part") elseif k % 3 == 1 then p = Instance.new("WedgePart") else p = Instance.new("CornerWedgePart") end
      p.Name = "Chip"; p.Size = s; p.CFrame = CF(0, -500, 0); p.Color = C(92, 92, 98):Lerp(C(126, 124, 128), rng:NextNumber()); p.Material = M.Slate
      p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Parent = D.F
      p.CastShadow = true
      local y0 = rng:NextNumber(3.2, 16)
      local side = (k % 2 == 0) and 1 or -1
      local pos0 = K.O.stone + V3(side * rng:NextNumber(0.05, 0.4), y0, rng:NextNumber(-1.2, 2.2))
      local v0 = V3(side * rng:NextNumber(2, 9), rng:NextNumber(1, 7), rng:NextNumber(-3, 8))
      D.bits[k] = {p = p, p0 = pos0, v0 = v0, spin = V3(rng:NextNumber(-9, 9), rng:NextNumber(-9, 9), rng:NextNumber(-9, 9)), t0 = rng:NextNumber(0, 0.12) + (y0 - 3.4) / 13 * 0.18, rot0 = ANG(rng:NextNumber(0, 6), rng:NextNumber(0, 6), rng:NextNumber(0, 6)), hh = s.Y / 2}
    end
    LIVE.debris = D
  end
  for _, b in ipairs(D.bits) do
    local tt = tau - b.t0
    if tt <= 0 then b.p.CFrame = CF(0, -500, 0) else
      -- integrate the bounces analytically (up to 3), then rest
      local p, v, t = b.p0, b.v0, tt
      local spinK = 1
      for bounce = 0, 3 do
        local gy = ground(p) + b.hh
        -- time to hit the ground from p with v: solve p.y + v.y s - G/2 s^2 = gy
        local A, Bq, Cq = -G / 2, v.Y, p.Y - gy
        local disc = Bq * Bq - 4 * A * Cq
        local th = disc >= 0 and ((-Bq - math.sqrt(disc)) / (2 * A)) or 1e9
        if th < 0 then th = 0 end
        if t < th or bounce == 3 then
          if bounce == 3 then t = math.min(t, th) end
          p = p + V3(v.X, 0, v.Z) * t + V3(0, v.Y * t - G / 2 * t * t, 0)
          break
        end
        p = p + V3(v.X, 0, v.Z) * th + V3(0, v.Y * th - G / 2 * th * th, 0)
        v = V3(v.X * 0.55, -(v.Y - G * th) * 0.32, v.Z * 0.55)
        spinK = spinK * 0.5
        t = t - th
        if v.Y < 0.8 then v = V3(v.X * 0.4, 0, v.Z * 0.4); local slide = math.min(t, 0.3); p = p + V3(v.X, 0, v.Z) * slide; p = V3(p.X, ground(p) + b.hh, p.Z); t = 0; break end
      end
      local ang = b.spin * math.min(tt, 1.6) * spinK
      b.p.CFrame = CF(p) * b.rot0 * ANG(ang.X, ang.Y, ang.Z)
    end
  end
end
function LK.debrisHide() local D = LIVE.debris; if D and D.F then for _, b in ipairs(D.bits) do b.p.CFrame = CF(0, -500, 0) end end end
-- the dust plume from the split: billowing, lit, rising slowly and spreading (an emitter burst + a slow column)
function LK.dust(par, on, k)
  local d = LIVE.dust
  if not (d and d.p and d.p.Parent) then
    local p = part(par, "DustSrc", V3(1.2, 12, 2.4), CF(K.O.stone + V3(0, 9, 0.8)), C(0, 0, 0)); p.Transparency = 1
    local e = Instance.new("ParticleEmitter"); e.Name = "Plume"; e.Texture = SMOKE; e.Rate = 0; e.Shape = Enum.ParticleEmitterShape.Box
    e.Lifetime = NumberRange.new(2.5, 4.5); e.Speed = NumberRange.new(1.5, 5); e.SpreadAngle = Vector2.new(70, 70)
    e.Size = NS({NK(0, 1.2), NK(0.3, 3.2), NK(1, 6.5)}); e.Transparency = NS({NK(0, 0.62), NK(0.35, 0.74), NK(1, 1)})
    e.Color = CS(C(146, 140, 130), C(122, 118, 112)); e.LightInfluence = 1; e.LightEmission = 0; e.Acceleration = V3(0, 0.6, 0); e.Drag = 1.6
    e.RotSpeed = NumberRange.new(-20, 20); e.Rotation = NumberRange.new(0, 360); e.Parent = p
    local g = Instance.new("ParticleEmitter"); g.Name = "Grit"; g.Texture = GLOW; g.Rate = 0; g.Shape = Enum.ParticleEmitterShape.Box
    g.Lifetime = NumberRange.new(1.2, 2.2); g.Speed = NumberRange.new(2, 7); g.SpreadAngle = Vector2.new(80, 80)
    g.Size = NS({NK(0, 0.12), NK(1, 0.06)}); g.Transparency = NS({NK(0, 0.1), NK(1, 0.6)}); g.Color = CS(C(120, 116, 110)); g.LightInfluence = 1; g.Acceleration = V3(0, -G * 0.8, 0); g.Drag = 0.4; g.Parent = p
    d = {p = p, e = e, g = g, fired = false}; LIVE.dust = d
  end
  if on and not d.fired then d.fired = true; d.e:Emit(70); d.g:Emit(90) end
  if not on then d.fired = false; d.e:Clear(); d.g:Clear() end
end

-- ===== the noon sky going dark: a sky event =====
-- u 0..1 over the event: the sun dims and slides lower (shadows swing and stretch), the ambient drains, stars come out one by one
-- (each star has its own threshold), a warm-to-silver rim of light stays at the horizon. Returns overrides for K.light.
function LK.skyLight(u, base)
  local e = u * u * (3 - 2 * u)
  return {clock = (base and base.clock or 12.6) + 3.4 * e, br = (base and base.br or 3.0) * (1 - 0.22 * e), ex = (base and base.ex or 0) - 0.15 * e,
    amb = C(140, 142, 154):Lerp(C(62, 64, 84), e), out = C(166, 168, 182):Lerp(C(78, 80, 104), e), envD = 1 - 0.55 * e, rays = 0.12 * sin(pi * e), soft = 0.12 + 0.06 * e}
end
return LK
