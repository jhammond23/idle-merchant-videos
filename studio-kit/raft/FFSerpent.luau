-- ReplicatedStorage.FFSerpent (Claude, 12-11): the sea serpents of "FISH FOOD" (generated textured meshes, kept in ServerStorage.FFBank).
-- hero = the hero's sapphire serpent (biggest, gold crest). Army: teal, coral, gold, green, pearl, hero2 (royal blue). colossal = the first exile's titan.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("FFCommon"):Clone())
local SP = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad = math.rad
local M = Enum.Material

SP.KIND = {hero = "Serp_Hero2", hero2 = "Serp_Hero1", teal = "Serp_Teal", coral = "Serp_Coral", gold = "Serp_Gold", green = "Serp_Green", pearl = "Serp_Pearl", colossal = "Serp_Colossal2"}
SP.ARMY = {"teal", "coral", "gold", "green", "pearl", "hero2"}
-- face = yaw (deg) added so that yaw 0 makes the head face world -Z (calibrated from top-down captures)
SP.CAL = {hero = {face = -90}, hero2 = {face = 90}, teal = {face = 0}, coral = {face = -90}, gold = {face = 0}, green = {face = -90}, pearl = {face = -90}, colossal = {face = -56}}

function SP.bank() return SS:FindFirstChild("FFBank") end
-- place(par, kind, pos (water-line point), yaw (deg, 0 = facing -Z), height (studs, total model height), o = {sink = fraction below water})
function SP.place(par, kind, pos, yaw, height, o)
  o = o or {}
  local src = SP.bank():FindFirstChild(SP.KIND[kind] or kind)
  local m = src:Clone()
  local _, s0 = m:GetBoundingBox()
  m:ScaleTo(m:GetScale() * (height / s0.Y))
  local face = src:GetAttribute("Face") or (SP.CAL[kind] or {face = 0}).face
  local pv = m:GetPivot()
  m:PivotTo(CF(pos) * ANG(0, rad((yaw or 0) + face), 0) * (pv - pv.Position))
  local cf, sz = m:GetBoundingBox()
  m:PivotTo(m:GetPivot() + V3(pos.X - cf.Position.X, pos.Y - (cf.Position.Y - sz.Y / 2) - (o.sink or 0.1) * sz.Y, pos.Z - cf.Position.Z))
  m:SetAttribute("Kind", kind)
  m.Parent = par
  return m
end

-- head top (world): highest smooth spot on the mesh found with a grid of down rays
function SP.top(m, o)
  o = o or {}
  local cf, sz = m:GetBoundingBox()
  local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = {m}
  local n = o.n or 36
  local step = math.max(sz.X, sz.Z) / n
  local H = {}
  local best, bestY
  for i = 0, n do
    H[i] = {}
    for j = 0, n do
      local p = cf.Position + V3(-sz.X / 2 + i * sz.X / n, sz.Y, -sz.Z / 2 + j * sz.Z / n)
      local res = workspace:Raycast(p, V3(0, -sz.Y * 2.2, 0), params)
      H[i][j] = res and res.Position.Y or -1e9
    end
  end
  for i = 1, n - 1 do
    for j = 1, n - 1 do
      local h = H[i][j]
      if h > -1e8 then
        local ok = true
        for di = -1, 1 do for dj = -1, 1 do if math.abs(H[i + di][j + dj] - h) > step * (o.flat or 0.9) then ok = false end end end
        if ok and (not bestY or h > bestY) then bestY = h; best = cf.Position + V3(-sz.X / 2 + i * sz.X / n, 0, -sz.Z / 2 + j * sz.Z / n) end
      end
    end
  end
  if not best then return cf.Position + V3(0, sz.Y / 2, 0) end
  return V3(best.X, bestY, best.Z)
end

-- surface point seen from a direction: ray from far along dir toward the model at height frac (0 bottom .. 1 top)
function SP.surface(m, from, frac, lateral)
  local cf, sz = m:GetBoundingBox()
  local y = cf.Position.Y - sz.Y / 2 + sz.Y * frac
  local c = V3(cf.Position.X, y, cf.Position.Z)
  local d = V3(from.X - c.X, 0, from.Z - c.Z).Unit
  local side = V3(-d.Z, 0, d.X)
  local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include; params.FilterDescendantsInstances = {m}
  local best, bestD
  for k = -6, 6 do
    local o = c + d * (sz.Magnitude) + side * ((lateral or 0) + k * sz.X * 0.03)
    local res = workspace:Raycast(o, -d * sz.Magnitude * 2, params)
    if res then local dd = (res.Position - o).Magnitude; if not bestD or dd < bestD then best, bestD = res, dd end end
  end
  return best
end

-- war paint: FISH FOOD on the neck facing 'from' (camera position). o = {frac, w, h, rot, col, stroke, font, lateral}
function SP.paint(par, m, from, o)
  o = o or {}
  local hit = SP.surface(m, from, o.frac or 0.55, o.lateral)
  if not hit then return nil end
  local n = hit.Normal
  local nf = V3(n.X, n.Y * 0.3, n.Z).Unit
  nf = V3(nf.X, 0, nf.Z).Unit
  local cf = CFrame.lookAt(hit.Position + nf * (o.off or 0.25), hit.Position - nf * 5, V3(0, 1, 0))
  local p = K.part(par, "WarPaint", V3(o.w or 10, o.h or 4, 0.05), cf, C(255, 255, 255), M.SmoothPlastic)
  p.Transparency = 1; p.CastShadow = false
  local g, t = K.label(p, Enum.NormalId.Back, o.text or "FISH FOOD", {font = o.font or Enum.Font.Bangers, col = o.col or C(255, 214, 40), stroke = o.stroke or C(30, 10, 10), strokeT = 0, ppu = o.ppu or 24, li = 0.7, br = 1.3})
  t.Rotation = o.rot or 0
  for _, dy in ipairs(o.stripes == false and {} or {0.62, -0.62}) do
    local s = K.part(par, "PaintSwipe", V3((o.w or 10) * 0.9, (o.h or 4) * 0.12, 0.05), cf * CF(0, dy * (o.h or 4), 0) * ANG(0, 0, rad(dy > 0 and -3 or 4)), C(255, 255, 255), M.SmoothPlastic)
    s.Transparency = 1; s.CastShadow = false
    s.CFrame = s.CFrame + nf * 0.05
    local g2 = Instance.new("SurfaceGui"); g2.Face = Enum.NormalId.Back; g2.LightInfluence = 0.7; g2.Brightness = 1.2
    local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = o.col2 or C(240, 70, 60); fr.BorderSizePixel = 0; fr.Parent = g2
    local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0.5, 0); cr.Parent = fr
    g2.Parent = s
  end
  return p, hit, nf
end

-- foam + spray at the water line around a serpent (static ring + emitters)
function SP.splash(par, pos, r, o)
  o = o or {}
  local f = Instance.new("Folder"); f.Name = "Splash"; f.Parent = par
  local ring = K.part(f, "Foam", V3(0.4, r * 2.2, r * 2.2), CF(pos + V3(0, 0.15, 0)) * ANG(0, 0, rad(90)), C(240, 250, 255), M.SmoothPlastic, Enum.PartType.Cylinder)
  ring.Transparency = o.foamT or 0.72; ring.CastShadow = false
  local inner = K.part(f, "Foam2", V3(0.45, r * 1.5, r * 1.5), CF(pos + V3(0, 0.2, 0)) * ANG(0, 0, rad(90)), C(255, 255, 255), M.SmoothPlastic, Enum.PartType.Cylinder)
  inner.Transparency = o.innerT or 0.55; inner.CastShadow = false
  local e = K.part(f, "SprayEmit", V3(r * 1.6, 1, r * 1.6), CF(pos + V3(0, 1, 0)), C(255, 255, 255), M.SmoothPlastic)
  e.Transparency = 1; e.CastShadow = false
  K.emitter(e, "Spray", {rate = o.rate or 40, col = C(235, 248, 255), s0 = r * 0.25, s1 = r * 0.6, a0 = 0.15, a1 = 0.55, l0 = 0.8, l1 = 1.6, v0 = r * 0.6, v1 = r * 1.4, spread = 35, acc = V3(0, -r * 1.2, 0), shape = Enum.ParticleEmitterShape.Box, style = Enum.ParticleEmitterShapeStyle.Surface})
  K.emitter(e, "Mist", {rate = (o.rate or 40) * 0.3, col = C(230, 240, 250), s0 = r * 0.6, s1 = r * 1.6, a0 = 0.6, a1 = 0.85, l0 = 2, l1 = 3.5, v0 = 1, v1 = 3, spread = 60, shape = Enum.ParticleEmitterShape.Box})
  return f
end

-- waterfall pouring off a lifted head: falling streaks on both sides of the neck (velocity-stretched), plus mist where it hits the sea
function SP.waterfall(par, top, r, h, o)
  o = o or {}
  local f = Instance.new("Folder"); f.Name = "Waterfall"; f.Parent = par
  for _, side in ipairs(o.sides or {V3(1, 0, 0), V3(-1, 0, 0), V3(0, 0, 1)}) do
    local e = K.part(f, "FallEmit", V3(r * 0.6, 0.5, r * 0.6), CF(top + side * r), C(255, 255, 255), M.SmoothPlastic)
    e.Transparency = 1; e.CastShadow = false
    local pe = K.emitter(e, "Streams", {rate = (o.rate or 200) / 3, col = C(225, 244, 255), s0 = r * 0.12, s1 = r * 0.2, a0 = 0.15, a1 = 0.35, l0 = 1.6, l1 = 2.4, v0 = 4, v1 = 10, spread = 25, acc = V3(0, -h * 0.75, 0), shape = Enum.ParticleEmitterShape.Box, dir = Enum.NormalId.Top, le = 0.3})
    pe.Orientation = Enum.ParticleOrientation.VelocityParallel
    pe.Squash = NumberSequence.new(1.6)
    pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    local pe2 = K.emitter(e, "Drops", {rate = (o.rate or 200) / 4, col = C(240, 250, 255), s0 = r * 0.05, s1 = r * 0.03, a0 = 0, a1 = 0.2, l0 = 1.5, l1 = 2.5, v0 = 6, v1 = 16, spread = 50, acc = V3(0, -h * 0.75, 0), shape = Enum.ParticleEmitterShape.Box, le = 0.6, tex = "rbxasset://textures/particles/sparkles_main.dds"})
  end
  local base = K.part(f, "MistEmit", V3(r * 3, 1, r * 3), CF(V3(top.X, 2, top.Z)), C(255, 255, 255), M.SmoothPlastic)
  base.Transparency = 1; base.CastShadow = false
  K.emitter(base, "Mist", {rate = 20, col = C(240, 248, 255), s0 = r * 0.8, s1 = r * 2.2, a0 = 0.55, a1 = 0.85, l0 = 2, l1 = 4, v0 = 3, v1 = 8, spread = 80, shape = Enum.ParticleEmitterShape.Box})
  return f
end
return SP
