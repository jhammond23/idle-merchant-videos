-- ReplicatedStorage.Lev3Kit (Claude, 12-09): THE WHOLE SEA, the king's water giant in "THE WHOLE SEA KNELT TO ME." (Leviathan Part 3)
-- build() makes the parts (server); pose() places every part from a table of joints (client, every frame).
local GK = {}
local V3, CF = Vector3.new, CFrame.new
local C = Color3.fromRGB
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
GK.SC = 0.75                                   -- 600 studs tall
GK.ROOT = V3(13950, -22.6, -440)               -- between its feet, on the seabed; it faces the town (+Z)
GK.WATER = C(22, 112, 142)
GK.DEEP = C(16, 64, 92)
GK.LIT = C(150, 255, 236)
local SIDES = {"A", "B"}                       -- A = +X (the scooping arm, the Leviathan's side), B = -X

-- key poses: joints in giant space (800-stud figure, scaled by SC), +Z is forward
local function P(t) return t end
GK.POSE = {}
GK.POSE.stand = P{pel = V3(0, 392, 0), chest = V3(0, 640, 4), head = V3(0, 735, 14),
  shA = V3(128, 628, 0), elA = V3(160, 420, 14), haA = V3(168, 220, 40), shB = V3(-128, 628, 0), elB = V3(-160, 420, 14), haB = V3(-168, 220, 40),
  hipA = V3(58, 372, 0), knA = V3(64, 190, 16), ftA = V3(66, 0, 0), hipB = V3(-58, 372, 0), knB = V3(-64, 190, 16), ftB = V3(-66, 0, 0)}
-- bent double, the way a wave stands up
GK.POSE.form = P{pel = V3(0, 300, -50), chest = V3(0, 430, 150), head = V3(0, 392, 250),
  shA = V3(124, 430, 150), elA = V3(150, 270, 210), haA = V3(150, 110, 230), shB = V3(-124, 430, 150), elB = V3(-150, 270, 210), haB = V3(-150, 110, 230),
  hipA = V3(58, 290, -50), knA = V3(64, 160, 60), ftA = V3(66, 0, 0), hipB = V3(-58, 290, -50), knB = V3(-64, 160, 60), ftB = V3(-66, 0, 0)}
-- leaning down to take the Leviathan (the timeline solves arm A for the real target)
GK.POSE.reach = P{pel = V3(0, 300, -24), chest = V3(14, 486, 150), head = V3(18, 560, 232),
  shA = V3(140, 474, 160), elA = V3(170, 300, 250), haA = V3(150, 110, 300), shB = V3(-112, 490, 130), elB = V3(-170, 310, 100), haB = V3(-180, 130, 90),
  hipA = V3(58, 286, -24), knA = V3(64, 170, 80), ftA = V3(66, 0, 0), hipB = V3(-58, 286, -24), knB = V3(-64, 170, 80), ftB = V3(-66, 0, 0)}
-- standing, the Leviathan held in one cupped hand in front of the chest
GK.POSE.hold = P{pel = V3(0, 392, 0), chest = V3(0, 638, 10), head = V3(6, 728, 34),
  shA = V3(128, 626, 6), elA = V3(196, 432, 70), haA = V3(110, 452, 236), shB = V3(-128, 626, 6), elB = V3(-160, 420, 14), haB = V3(-168, 220, 40),
  hipA = V3(58, 372, 0), knA = V3(64, 190, 16), ftA = V3(66, 0, 0), hipB = V3(-58, 372, 0), knB = V3(-64, 190, 16), ftB = V3(-66, 0, 0)}
-- on one knee, head bowed, the hand still held out
GK.POSE.kneel = P{pel = V3(0, 214, 0), chest = V3(0, 440, 70), head = V3(0, 498, 152),
  shA = V3(128, 430, 74), elA = V3(196, 270, 150), haA = V3(118, 250, 300), shB = V3(-128, 430, 74), elB = V3(-180, 220, 90), haB = V3(-150, 24, 150),
  hipA = V3(58, 210, 0), knA = V3(68, 236, 186), ftA = V3(68, 0, 196), hipB = V3(-58, 210, 0), knB = V3(-62, 36, 44), ftB = V3(-64, 22, -180)}
-- still kneeling, the forearm laid down to the sand like a slide
GK.POSE.slide = P{pel = V3(0, 214, 0), chest = V3(0, 430, 84), head = V3(0, 486, 168),
  shA = V3(128, 420, 88), elA = V3(190, 200, 180), haA = V3(150, 16, 372), shB = V3(-128, 420, 88), elB = V3(-180, 214, 100), haB = V3(-150, 24, 150),
  hipA = V3(58, 210, 0), knA = V3(68, 236, 186), ftA = V3(68, 0, 196), hipB = V3(-58, 210, 0), knB = V3(-62, 36, 44), ftB = V3(-64, 22, -180)}
-- lying back across the bay
GK.POSE.lie = P{pel = V3(0, 26, -120), chest = V3(0, 30, -370), head = V3(0, 28, -470),
  shA = V3(128, 26, -360), elA = V3(250, 20, -230), haA = V3(330, 14, -90), shB = V3(-128, 26, -360), elB = V3(-250, 20, -230), haB = V3(-330, 14, -90),
  hipA = V3(58, 24, -110), knA = V3(90, 26, 60), ftA = V3(120, 10, 230), hipB = V3(-58, 24, -110), knB = V3(-90, 26, 60), ftB = V3(-120, 10, 230)}
function GK.mix(a, b, x)
  if x <= 0 then return a elseif x >= 1 then return b end
  local o = {}
  for k, v in pairs(a) do o[k] = v:Lerp(b[k], x) end
  return o
end
function GK.rootCF(y) return CF(GK.ROOT + V3(0, y or 0, 0)) end
-- giant space -> world
function GK.world(J, rootCF)
  local o = {}
  for k, v in pairs(J) do o[k] = rootCF * (v * GK.SC) end
  return o
end
function GK.toLocal(p, rootCF) return rootCF:PointToObjectSpace(p) / GK.SC end
-- two-bone reach: the elbow for shoulder a and wrist c (the wrist is pulled in if it is too far)
function GK.ik(a, c, l1, l2, pole)
  local v = c - a; local d = v.Magnitude
  if d > (l1 + l2) * 0.985 then d = (l1 + l2) * 0.985; c = a + v.Unit * d end
  local u = v.Unit
  local x = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
  local h = math.sqrt(math.max(0, l1 * l1 - x * x))
  local pl = pole - u * pole:Dot(u); if pl.Magnitude < 0.01 then pl = V3(1, 0, 0) end
  return a + u * x + pl.Unit * h, c
end

-- ===== build =====
local function shell(m, name, shape)
  local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
  p.Material = Enum.Material.Glass; p.Color = GK.WATER; p.Transparency = 0.12; p.Reflectance = 0.2
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  p.Size = V3(4, 4, 4); p.CFrame = CF(GK.ROOT + V3(0, -900, 0))
  if shape == "ball" then p.Shape = Enum.PartType.Ball elseif shape == "cyl" then p.Shape = Enum.PartType.Cylinder
  else local mh = Instance.new("SpecialMesh"); mh.MeshType = Enum.MeshType.Sphere; mh.Parent = p end
  p.Parent = m
  return p
end
local function core(m, name)
  local p = shell(m, name); p.Material = Enum.Material.Neon; p.Color = GK.DEEP; p.Transparency = 0; p.Reflectance = 0
  return p
end
local FOAM = "rbxasset://textures/particles/smoke_main.dds"
local function emitter(part, name, pr)
  local e = Instance.new("ParticleEmitter"); e.Name = name
  e.Texture = pr.tex or FOAM; e.Color = ColorSequence.new(pr.col or C(240, 250, 255))
  e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, pr.s0), NumberSequenceKeypoint.new(1, pr.s1)})
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, pr.a0 or 0.35), NumberSequenceKeypoint.new(0.7, 0.6), NumberSequenceKeypoint.new(1, 1)})
  e.Lifetime = NumberRange.new(pr.l0, pr.l1); e.Speed = NumberRange.new(pr.v0, pr.v1); e.SpreadAngle = Vector2.new(pr.spread or 20, pr.spread or 20)
  e.Acceleration = pr.acc or V3(0, 0, 0); e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-20, 20)
  e.LightEmission = pr.le or 0.25; e.LightInfluence = pr.li or 0.6; e.EmissionDirection = pr.dir or Enum.NormalId.Top
  e.Shape = Enum.ParticleEmitterShape.Box; e.Rate = 0; e:SetAttribute("BaseRate", pr.rate or 0); e.Parent = part
  return e
end
-- water running down the skin: {size at birth, size at the end, rate} (800-stud figure)
local FLOW = {Chest = {26, 46, 18}, Belly = {22, 40, 11}, Pelvis = {22, 40, 9}, Head = {12, 24, 8}, UArm = {12, 24, 8}, FArm = {11, 22, 8}, Thigh = {16, 32, 10}, Shin = {14, 28, 9}}
local function flow(p, key)
  local f = FLOW[key]; if not f then return end
  local e = emitter(p, "Flow", {s0 = f[1] * GK.SC, s1 = f[2] * GK.SC, a0 = 0.5, l0 = 1.8, l1 = 3.2, v0 = 1, v1 = 5, spread = 10, acc = V3(0, -20, 0), rate = f[3], le = 0.3, li = 0.7})
  e.Shape = Enum.ParticleEmitterShape.Sphere; e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface; e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
  e.Color = ColorSequence.new(C(214, 244, 252), C(120, 204, 226))
end
function GK.build(parent, name)
  local m = Instance.new("Model"); m.Name = name or "Giant"
  for _, n in ipairs({"Pelvis", "Belly", "Chest", "Neck", "Head"}) do flow(shell(m, n), n) end
  for _, n in ipairs({"cBelly", "cChest", "cHead"}) do core(m, n) end
  for _, s in ipairs(SIDES) do
    for _, n in ipairs({"UArm", "FArm", "Palm", "Thigh", "Shin", "Foot"}) do flow(shell(m, n .. s), n) end
    for _, n in ipairs({"Shoulder", "Elbow", "Knee"}) do shell(m, n .. s, "ball") end
    for _, n in ipairs({"cUArm", "cFArm", "cThigh", "cShin"}) do core(m, n .. s) end
    for f = 1, 5 do shell(m, "F" .. f .. "a" .. s); shell(m, "F" .. f .. "b" .. s) end
    local eye = Instance.new("Part"); eye.Name = "Eye" .. s; eye.Shape = Enum.PartType.Ball; eye.Anchored = true; eye.CanCollide = false; eye.CanQuery = false; eye.CastShadow = false
    eye.Material = Enum.Material.Neon; eye.Color = C(255, 70, 48); eye.Size = V3(20, 20, 20); eye.CFrame = CF(GK.ROOT + V3(0, -900, 0)); eye.Parent = m
    local l = Instance.new("PointLight"); l.Color = eye.Color; l.Range = 60; l.Brightness = 2; l.Shadows = false; l.Parent = eye
  end
  -- white water: a crown of surf, falls off the arms, foam round the feet
  local function fx(nm) local p = Instance.new("Part"); p.Name = nm; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false; p.Transparency = 1; p.Size = V3(4, 4, 4); p.CFrame = CF(GK.ROOT + V3(0, -900, 0)); p.Parent = m; return p end
  emitter(fx("Crown"), "CrownPE", {s0 = 16, s1 = 34, a0 = 0.3, l0 = 1.6, l1 = 2.8, v0 = 8, v1 = 20, spread = 35, acc = V3(0, -14, 0), rate = 26})
  for _, s in ipairs(SIDES) do
    emitter(fx("ArmFall" .. s), "ArmFallPE", {s0 = 10, s1 = 26, a0 = 0.4, l0 = 2.2, l1 = 3.6, v0 = 4, v1 = 12, spread = 12, dir = Enum.NormalId.Bottom, acc = V3(0, -30, 0), rate = 14})
    emitter(fx("ShFall" .. s), "ShFallPE", {s0 = 12, s1 = 30, a0 = 0.45, l0 = 2.6, l1 = 4.2, v0 = 4, v1 = 10, spread = 10, dir = Enum.NormalId.Bottom, acc = V3(0, -26, 0), rate = 10})
  end
  emitter(fx("FootFoam"), "FootFoamPE", {s0 = 20, s1 = 46, a0 = 0.3, l0 = 2, l1 = 3.6, v0 = 3, v1 = 12, spread = 70, acc = V3(0, -4, 0), rate = 20})
  local h = Instance.new("Highlight"); h.Name = "GiantRim"; h.DepthMode = Enum.HighlightDepthMode.Occluded
  h.OutlineColor = C(196, 246, 255); h.OutlineTransparency = 0.15; h.FillColor = C(40, 150, 170); h.FillTransparency = 0.86; h.Adornee = m; h.Parent = m
  m.Parent = parent
  return m
end

-- ===== pose =====
local cache = setmetatable({}, {__mode = "k"})
local function bind(m)
  local c = cache[m]
  if not c then c = {}; for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then c[p.Name] = p end end; cache[m] = c end
  return c
end
GK.bind = bind
local function place(list, cfs, p, a, b, w, d, right, ext)
  if not p then return end
  local v = b - a; local len = v.Magnitude; if len < 0.01 then return end
  local y = v / len
  local x = right - y * right:Dot(y); if x.Magnitude < 0.01 then x = y:Cross(V3(0, 0, 1)) end; x = x.Unit
  p.Size = V3(w, len + (ext or 0), d)
  list[#list + 1] = p; cfs[#cfs + 1] = CFrame.fromMatrix((a + b) / 2, x, y, x:Cross(y))
end
-- J: joints in world space. o: headDir, palmA / palmB (palm normal), fdirA / fdirB (finger direction), curlA / curlB (0 open .. 1 fist),
--    lit (0..1 the lantern), eye (0 red .. 1 gold), fade (0..1 gone), rootCF
function GK.pose(m, J, o)
  o = o or {}
  local c = bind(m)
  local s = GK.SC
  local list, cfs = {}, {}
  local rx = (J.shA - J.shB).Unit                      -- the giant's own left-right
  local up = (J.chest - J.pel).Unit
  local fw = rx:Cross(up)                              -- forward
  place(list, cfs, c.Pelvis, J.pel - up * 60 * s, J.pel + up * 70 * s, 250 * s, 176 * s, rx)
  local mid = J.pel:Lerp(J.chest, 0.42)
  place(list, cfs, c.Belly, J.pel + up * 10 * s, J.pel:Lerp(J.chest, 0.72), 226 * s, 166 * s, rx, 40 * s)
  local c0, c1 = J.pel:Lerp(J.chest, 0.5), J.chest + up * 34 * s
  place(list, cfs, c.Chest, c0, c1, 336 * s, 200 * s, rx, 30 * s)
  place(list, cfs, c.cBelly, J.pel, mid, 90 * s, 70 * s, rx, 20 * s)
  place(list, cfs, c.cChest, mid, J.chest - up * 20 * s, 150 * s, 90 * s, rx, 20 * s)
  local hd = o.headDir or fw
  local hcf = CFrame.lookAt(J.head, J.head + hd, up)
  place(list, cfs, c.Neck, J.chest + up * 10 * s, J.head, 96 * s, 96 * s, rx, 30 * s)
  if c.Head then c.Head.Size = V3(132, 156, 140) * s; list[#list + 1] = c.Head; cfs[#cfs + 1] = hcf end
  if c.cHead then c.cHead.Size = V3(60, 70, 60) * s; list[#list + 1] = c.cHead; cfs[#cfs + 1] = hcf * CF(0, 0, 6 * s) end
  for _, sd in ipairs(SIDES) do
    local sg = (sd == "A") and 1 or -1
    local sh, el, ha = J["sh" .. sd], J["el" .. sd], J["ha" .. sd]
    place(list, cfs, c["UArm" .. sd], sh, el, 100 * s, 100 * s, fw, 50 * s)
    place(list, cfs, c["FArm" .. sd], el, ha, 88 * s, 88 * s, fw, 40 * s)
    place(list, cfs, c["cUArm" .. sd], sh, el, 34 * s, 34 * s, fw)
    place(list, cfs, c["cFArm" .. sd], el, ha, 30 * s, 30 * s, fw)
    for nm, q in pairs({Shoulder = {sh, 126}, Elbow = {el, 92}}) do local p = c[nm .. sd]; if p then p.Size = V3(1, 1, 1) * q[2] * s; list[#list + 1] = p; cfs[#cfs + 1] = CF(q[1]) end end
    -- the hand
    local fdir = o["fdir" .. sd] or (ha - el).Unit
    local pn = o["palm" .. sd] or (rx * -sg)
    pn = pn - fdir * pn:Dot(fdir); if pn.Magnitude < 0.01 then pn = fw end
    local hcf2 = CFrame.lookAt(ha, ha + fdir, pn.Unit)
    J["hand" .. sd] = hcf2
    local palm = c["Palm" .. sd]
    if palm then palm.Size = V3(112, 40, 124) * s; list[#list + 1] = palm; cfs[#cfs + 1] = hcf2 * CF(0, 0, -58 * s) end
    local curl = o["curl" .. sd] or 0.25
    for f = 1, 5 do
      local a, b = c["F" .. f .. "a" .. sd], c["F" .. f .. "b" .. sd]
      local base, r1
      if f == 5 then base = hcf2 * CF(sg * 54 * s, 0, -44 * s) * CFrame.Angles(0, -sg * rad(55), 0); r1 = 34
      else base = hcf2 * CF((f - 2.5) * 27 * s, 0, -112 * s) * CFrame.Angles(0, -(f - 2.5) * rad(5), 0); r1 = 30 end
      local k1 = base * CFrame.Angles(rad(8 + 62 * curl), 0, 0)
      local L1, L2 = ((f == 5) and 46 or 58) * s, ((f == 5) and 38 or 48) * s
      local p1 = k1 * V3(0, 0, -L1)
      local k2 = CFrame.new(p1) * (k1 - k1.Position) * CFrame.Angles(rad(10 + 70 * curl), 0, 0)
      local p2 = k2 * V3(0, 0, -L2)
      place(list, cfs, a, base.Position, p1, r1 * s, r1 * s, k1.RightVector, 14 * s)
      place(list, cfs, b, p1, p2, (r1 - 4) * s, (r1 - 4) * s, k2.RightVector, 12 * s)
    end
    -- the leg
    local hip, kn, ft = J["hip" .. sd], J["kn" .. sd], J["ft" .. sd]
    place(list, cfs, c["Thigh" .. sd], hip, kn, 142 * s, 142 * s, rx, 60 * s)
    place(list, cfs, c["Shin" .. sd], kn, ft, 112 * s, 112 * s, rx, 40 * s)
    place(list, cfs, c["cThigh" .. sd], hip, kn, 44 * s, 44 * s, rx)
    place(list, cfs, c["cShin" .. sd], kn, ft, 36 * s, 36 * s, rx)
    local kp = c["Knee" .. sd]; if kp then kp.Size = V3(1, 1, 1) * 118 * s; list[#list + 1] = kp; cfs[#cfs + 1] = CF(kn) end
    local foot = c["Foot" .. sd]
    if foot then
      local shin = (ft - kn); local toe = V3(shin.X, 0, shin.Z); toe = (toe.Magnitude > 20 * s) and -toe.Unit or fw
      if o.toe then toe = o.toe end
      foot.Size = V3(104, 56, 190) * s; list[#list + 1] = foot; cfs[#cfs + 1] = CFrame.lookAt(ft + V3(0, 22 * s, 0), ft + V3(0, 22 * s, 0) + toe) * CF(0, 0, -46 * s)
    end
    local eye = c["Eye" .. sd]
    if eye then
      local ek = o.eye or 0
      local col = C(255, 70, 48):Lerp(C(255, 206, 92), ek)
      eye.Color = col; local l = eye:FindFirstChildOfClass("PointLight"); if l then l.Color = col end
      eye.Size = V3(1, 1, 1) * 26 * s * (o.eyeSize or 1)
      list[#list + 1] = eye; cfs[#cfs + 1] = hcf * CF(sg * 30 * s, 10 * s, -62 * s)
    end
    local af = c["ArmFall" .. sd]; if af then af.Size = V3(60, 4, 60) * s; list[#list + 1] = af; cfs[#cfs + 1] = CF(el:Lerp(ha, 0.5) - V3(0, 30 * s, 0)) end
    local sf = c["ShFall" .. sd]; if sf then sf.Size = V3(70, 4, 70) * s; list[#list + 1] = sf; cfs[#cfs + 1] = CF(sh + rx * sg * 30 * s - V3(0, 40 * s, 0)) end
  end
  if c.Crown then c.Crown.Size = V3(120, 6, 120) * s; list[#list + 1] = c.Crown; cfs[#cfs + 1] = hcf * CF(0, 74 * s, 0) end
  if c.FootFoam then c.FootFoam.Size = V3(330, 4, 240) * s; list[#list + 1] = c.FootFoam; cfs[#cfs + 1] = CF((J.ftA + J.ftB) / 2 + V3(0, 6, 0)) end
  workspace:BulkMoveTo(list, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  -- the look: clear dark water; lit from inside for the lantern; fading as it goes home
  local lit, fade = o.lit or 0, o.fade or 0
  local key = math.floor(lit * 50) * 1000 + math.floor(fade * 50) + (o.eye or 0) * 1e6
  if c._key ~= key then
    c._key = key
    local tr = 0.12 + 0.3 * lit
    tr = tr + (1 - tr) * fade
    local col = GK.WATER:Lerp(C(70, 190, 196), lit)
    local cc = GK.DEEP:Lerp(GK.LIT, lit)
    for nm, p in pairs(c) do
      if typeof(p) == "Instance" then
        local ch = nm:sub(1, 1)
        if ch == "c" then p.Color = cc; p.Transparency = (fade > 0.3) and 1 or 0
        elseif nm:sub(1, 3) == "Eye" then p.Transparency = (fade > 0.6) and 1 or 0
        elseif p.Material == Enum.Material.Glass then p.Transparency = tr; p.Color = col end
      end
    end
    local hl = m:FindFirstChild("GiantRim"); if hl then hl.OutlineTransparency = 0.15 + 0.85 * fade; hl.FillTransparency = 0.86 + 0.14 * fade end
  end
  return hcf
end
return GK
