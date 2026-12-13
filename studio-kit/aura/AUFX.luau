-- ReplicatedStorage.AUFX (Claude, 12-12): effects for "MY AURA BROKE THE STONE" (work in Edit for stills and on the filming client).
-- The Aura Stone states (vein light, hairline, split), the prince's gold pillar (8-segment bendable spine, ribbon light, a crown of light,
-- nine fan rays), the hero's STARFALL aura (silver eyes with smoke ribbons and wisps, the starfall, the one gold star, the patch of night,
-- floating pebbles, rim Highlight, back light), the black noon sky dome, the drain (in-engine greyscale wave), kid auras, sparks, doves.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("AUCommon"):Clone())
local X = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi, clamp = math.rad, math.sin, math.cos, math.pi, math.clamp
local M = Enum.Material
local part, ball = K.part, K.ball
local CYLT = Enum.PartType.Cylinder
local O = K.O.sq
local NS, NK, CS, CK = NumberSequence.new, NumberSequenceKeypoint.new, ColorSequence.new, ColorSequenceKeypoint.new
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
X.sm = sm
-- sprites (K.SPR, overridable by uploaded sprites in workspace attribute AUTEX = "star=id;glow=id;wisp=id")
local function spr(k)
  local a = workspace:GetAttribute("AUTEX")
  if a and a ~= "" then for key, id in a:gmatch("(%w+)=(%d+)") do if key == k then return "rbxassetid://" .. id end end end
  return K.SPR[k] or K.SPR.star
end
X.spr = spr
-- ===== runtime images (EditableImages, nothing uploaded). They render on BillboardGui / SurfaceGui ImageLabels
-- (NOT on ParticleEmitters or Beams, tested 12-12), so every soft sprite of the aura is a billboard. Cached per client in _G.AUIMG.
_G.AUIMG = _G.AUIMG or {}
local IMG = {
  -- a soft shockwave ring (the boom): a bright thin rim with a soft inner wash, nothing in the middle
  ring = {256, function(u, v)
    local x, y = u * 2 - 1, v * 2 - 1; local r = math.sqrt(x * x + y * y)
    return math.clamp(math.exp(-((r - 0.9) / 0.045) ^ 2) + 0.35 * math.exp(-((r - 0.78) / 0.12) ^ 2), 0, 1) end},
  -- a 4-point glint: a bright core, a soft halo, four tapered rays and a faint diagonal cross
  star4 = {128, function(u, v)
    local x, y = u * 2 - 1, v * 2 - 1; local r = math.sqrt(x * x + y * y)
    local core = math.clamp(1 - r / 0.1, 0, 1) ^ 1.1
    local halo = math.clamp(1 - r / 0.5, 0, 1) ^ 2.4 * 0.5
    local rx = math.clamp(1 - math.abs(y) / (0.045 * (1 - math.abs(x)) + 0.004), 0, 1) * math.clamp(1 - math.abs(x), 0, 1) ^ 1.4
    local ry = math.clamp(1 - math.abs(x) / (0.045 * (1 - math.abs(y)) + 0.004), 0, 1) * math.clamp(1 - math.abs(y), 0, 1) ^ 1.4
    local du, dv = (x + y) * 0.7071, (x - y) * 0.7071
    local d1 = math.clamp(1 - math.abs(dv) / 0.02, 0, 1) * math.clamp(1 - math.abs(du) / 0.45, 0, 1) ^ 2 * 0.35
    local d2 = math.clamp(1 - math.abs(du) / 0.02, 0, 1) * math.clamp(1 - math.abs(dv) / 0.45, 0, 1) ^ 2 * 0.35
    return math.clamp(core + halo + rx + ry + d1 + d2, 0, 1) end},
  -- a long thin cross-flare (big stars)
  flare = {128, function(u, v)
    local x, y = u * 2 - 1, v * 2 - 1
    local rx = math.clamp(1 - math.abs(y) / 0.02, 0, 1) * math.clamp(1 - math.abs(x), 0, 1) ^ 2.2
    local ry = math.clamp(1 - math.abs(x) / 0.02, 0, 1) * math.clamp(1 - math.abs(y), 0, 1) ^ 2.2
    return math.clamp(rx + ry, 0, 1) end},
  -- a flat disc with a soft feathered rim (the pool body)
  disc = {128, function(u, v) local r = math.sqrt((u * 2 - 1) ^ 2 + (v * 2 - 1) ^ 2); local x = math.clamp((1 - r) / 0.28, 0, 1); return x * x * (3 - 2 * x) end},
  -- a soft round glow (eye halos, ribbon puffs, pool light)
  glow = {64, function(u, v) local r = math.sqrt((u * 2 - 1) ^ 2 + (v * 2 - 1) ^ 2); return math.clamp(1 - r, 0, 1) ^ 2.2 end},
  -- a tighter glow with a hot centre (eye cores)
  core = {64, function(u, v) local r = math.sqrt((u * 2 - 1) ^ 2 + (v * 2 - 1) ^ 2); return math.clamp(math.clamp(1 - r / 0.35, 0, 1) ^ 1.3 + math.clamp(1 - r, 0, 1) ^ 3 * 0.5, 0, 1) end},
}
function X.img(kind)
  local c = _G.AUIMG[kind]; if c then return c end
  local spec = IMG[kind]; if not spec then return nil end
  local N, fn = spec[1], spec[2]
  local ok, img = pcall(function() return game:GetService("AssetService"):CreateEditableImage({Size = Vector2.new(N, N)}) end)
  if not ok or not img then return nil end
  local b = buffer.create(N * N * 4)
  for y = 0, N - 1 do for x = 0, N - 1 do
    local a = fn((x + 0.5) / N, (y + 0.5) / N)
    local i = (y * N + x) * 4
    buffer.writeu8(b, i, 255); buffer.writeu8(b, i + 1, 255); buffer.writeu8(b, i + 2, 255); buffer.writeu8(b, i + 3, math.clamp(math.floor(a * 255 + 0.5), 0, 255))
  end end
  img:WritePixelsBuffer(Vector2.zero, Vector2.new(N, N), b)
  c = Content.fromObject(img); _G.AUIMG[kind] = c
  return c
end
-- a billboard sprite on an attachment: returns {a = attachment, g = gui, i = imagelabel}
function X.bb(parentPart, kind, size, col, o)
  o = o or {}
  local a = Instance.new("Attachment"); a.Name = o.name or "BB"; a.Parent = parentPart
  local g = Instance.new("BillboardGui"); g.Size = UDim2.fromScale(size, size); g.LightInfluence = 0; g.Brightness = o.br or 2; g.AlwaysOnTop = false
  g.MaxDistance = o.maxd or 2000; g.StudsOffset = o.off or V3(); g.ResetOnSpawn = false; g.Adornee = a; g.Parent = a
  local il = Instance.new("ImageLabel"); il.Size = UDim2.fromScale(1, 1); il.BackgroundTransparency = 1; il.ImageColor3 = col or C(255, 255, 255)
  local c = X.img(kind); if c then il.ImageContent = c end
  il.ImageTransparency = o.tr or 0; il.Parent = g
  return {a = a, g = g, i = il}
end
function X.bbSet(h, pos, size, tr, rot, col)
  h.a.WorldPosition = pos
  if size then h.g.Size = UDim2.fromScale(size, size) end
  if tr then h.i.ImageTransparency = tr; h.g.Enabled = tr < 0.995 end
  if rot then h.i.Rotation = rot end
  if col then h.i.ImageColor3 = col end
end
function X.use(inst, kind) return inst end
X.SILVER, X.PALEBLUE, X.INDIGO, X.INDIGO2, X.GOLD = C(235, 240, 255), C(150, 170, 255), C(20, 18, 60), C(8, 8, 28), C(255, 200, 110)
X.PGOLD = C(255, 205, 70)

function X.folder()
  local f = workspace:FindFirstChild("AUClient")
  if not f then f = Instance.new("Folder"); f.Name = "AUClient"; f.Parent = workspace end
  return f
end
function X.sub(name) local f = X.folder():FindFirstChild(name); if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = X.folder() end; return f end
function X.clear(name) local f = X.folder():FindFirstChild(name); if f then f:Destroy() end end
local function emitter(par, name, o) return K.emitter(par, name, o) end
X.emitter = emitter
local function invis(par, name, cf, sz) local p = part(par, name, sz or V3(0.2, 0.2, 0.2), cf, C(255, 255, 255)); p.Transparency = 1; p.CastShadow = false; return p end
X.invis = invis
local function bez(p0, p1, p2, p3, u) local v = 1 - u; return p0 * v ^ 3 + p1 * 3 * v * v * u + p2 * 3 * v * u * u + p3 * u ^ 3 end
X.bez = bez

-- ===================== the Aura Stone =====================
local function stone() return workspace:FindFirstChild("AU") and workspace.AU:FindFirstChild("AuraStone") end
X.stone = stone
local function cf0(p) local c = p:GetAttribute("CF0"); if not c then c = p.CFrame; p:SetAttribute("CF0", c) end; return c end
-- vein light: colour col climbs from the handprint to fraction u of the vein (0 = dark); glow = 0..1 brightness
function X.vein(col, u, glow)
  local S = stone(); if not S then return end
  local n = 0
  local list = S.Vein:GetChildren()
  local maxY = 14
  for _, v in ipairs(list) do
    local y = v:GetAttribute("Y") or 0
    local f = clamp((y - 3.9) / (maxY - 3.9), 0, 1)
    local on = col and u > 0 and f <= u
    if on then v.Material = M.Neon; v.Color = col; v.Transparency = 0.15
    else v.Material = M.Glass; v.Color = C(226, 230, 244); v.Transparency = 0.22 end
  end
  local vl = S:FindFirstChild("VeinLight")
  if vl then
    local l = vl:FindFirstChildOfClass("PointLight")
    vl.CFrame = CF(K.O.stone + V3(0, 3.9 + (maxY - 3.9) * clamp(u, 0, 1), 2.6))
    if l then l.Color = col or C(255, 255, 255); l.Brightness = (col and u > 0) and 3 * (glow or 1) or 0; l.Range = 12 end
  end
end
-- hairline: the silver seam lights from the handprint upward (u 0..1) and downward to the foot
function X.seam(u, bright)
  local S = stone(); if not S then return end
  local hy = 3.45
  for _, s in ipairs(S.Seam:GetChildren()) do
    local y = s:GetAttribute("Y") or 0
    local d = math.abs(y - hy) / 10.5
    s.Transparency = (u > 0 and d <= u) and (1 - (bright or 1)) or 1
  end
  local cl = S:FindFirstChild("CrackLight"); local l = cl and cl:FindFirstChildOfClass("PointLight")
  if l then l.Brightness = 4 * clamp(u, 0, 1) * (bright or 1); l.Range = 14 end
end
-- the split: halves lean apart (u 0..1 -> 8 degrees each), inner faces glow silver
function X.split(u, glow)
  local S = stone(); if not S then return end
  local base = CF(K.O.stone)
  local ang = rad(8) * u
  local pivL = base * CF(-2.6, 0, 0); local pivR = base * CF(2.6, 0, 0)
  local rotL = pivL * ANG(0, 0, ang) * pivL:Inverse()
  local rotR = pivR * ANG(0, 0, -ang) * pivR:Inverse()
  local function move(p, rot) p.CFrame = rot * cf0(p) end
  move(S.HalfL, rotL); move(S.HalfR, rotR)
  for _, v in ipairs(S.Vein:GetChildren()) do move(v, v.Name == "VeinL" and rotL or rotR) end
  for _, g in ipairs(S.InnerL:GetChildren()) do move(g, rotL); g.Transparency = (u > 0.02) and (1 - 0.42 * (glow or 1)) or 1 end
  for _, g in ipairs(S.InnerR:GetChildren()) do move(g, rotR); g.Transparency = (u > 0.02) and (1 - 0.42 * (glow or 1)) or 1 end
  local pw = S:FindFirstChild("PalmWorn"); if pw then pw.Transparency = (u > 0.02) and 1 or 0 end
  for _, s in ipairs(S.Seam:GetChildren()) do if u > 0.05 then s.Transparency = 1 end end
  local cl = S:FindFirstChild("CrackLight"); local l = cl and cl:FindFirstChildOfClass("PointLight")
  if l and u > 0.02 then l.Brightness = 1.6 * (glow or 1); l.Range = 12; l.Color = C(220, 230, 255) end
end
function X.stoneReset() X.split(0, 0); X.seam(0); X.vein(nil, 0) end

-- ===================== the prince's gold pillar (it shows off) =====================
-- handle h = {segs = {att...}, beams, emitters, crown, rays, light}. X.pillarSet(h, baseCF, o) every frame.
local GOLDSEQ = CS({CK(0, C(255, 190, 50)), CK(0.5, C(255, 170, 30)), CK(1, C(255, 214, 110))})
function X.pillar(par)
  local F = K.model("GoldPillar", par)
  local h = {F = F, segs = {}, beams = {}, ems = {}, flecks = {}, rays = {}, crown = {}}
  local anchor = invis(F, "Anchor", CF(0, -500, 0))
  h.anchor = anchor
  local NSEG = 16
  h.n = NSEG
  for i = 0, NSEG do
    local a = Instance.new("Attachment"); a.Name = "S" .. i; a.Parent = anchor
    h.segs[i] = a
  end
  -- the body: three layered untextured beams, each ONE smooth Bezier from the feet to the crown (soft falloff by layering)
  h.a0 = Instance.new("Attachment"); h.a0.Name = "Base"; h.a0.Parent = anchor
  h.a1 = Instance.new("Attachment"); h.a1.Name = "Tip"; h.a1.Parent = anchor
  -- {width, transparency, LightEmission}: low emission keeps the gold saturated (additive layers + bloom went white at Gate 2)
  for k, w in ipairs({{13, 0.86, 0.12}, {7.5, 0.7, 0.25}, {3.4, 0.35, 0.5}, {1.2, 0.12, 0.8}}) do
    local b = Instance.new("Beam"); b.Name = "Body" .. k; b.Attachment0 = h.a0; b.Attachment1 = h.a1
    b.Width0 = w[1]; b.Width1 = w[1] * 0.6; b.FaceCamera = true; b.LightEmission = w[3]; b.LightInfluence = 0; b.Segments = 48
    b.Texture = ""; b.Color = GOLDSEQ; b.Transparency = NS({NK(0, 1), NK(0.04, w[2]), NK(0.9, w[2] + (1 - w[2]) * 0.3), NK(1, 1)}); b.Parent = anchor
    h.beams[#h.beams + 1] = {b = b, t = w[2], k = k}
  end
  for i = 1, NSEG do
    -- light ribbons rising up the spine and gold-leaf flecks
    local p = invis(F, "Seg" .. i, CF(0, -500, 0), V3(2.4, 3.5, 2.4))
    local e = emitter(p, "Ribbon", {tex = spr("wisp"), rate = 35, col = CS(C(255, 176, 36), C(255, 214, 110)), le = 0.25, li = 0, size = NS({NK(0, 2.2), NK(0.4, 3.6), NK(1, 0)}),
      l0 = 0.9, l1 = 0.9, v0 = 8, v1 = 10, spread = 6, a0 = 0.35, a1 = 0.6, shape = Enum.ParticleEmitterShape.Box, rs0 = -20, rs1 = 20})
    e.Transparency = NS({NK(0, 1), NK(0.2, 0.62), NK(0.7, 0.75), NK(1, 1)}); e.Squash = NS(1.6); X.use(e, "wisp")
    local f = emitter(p, "Flecks", {tex = spr("star"), rate = 20, col = C(255, 220, 120), le = 1, li = 0, size = NS({NK(0, 0.25), NK(1, 0.05)}), l0 = 1.0, l1 = 1.6, v0 = 3, v1 = 6, spread = 40, a0 = 0.1, a1 = 0.3,
      shape = Enum.ParticleEmitterShape.Box, acc = V3(0, 2, 0), rs0 = -90, rs1 = 90})
    X.use(f, "star")
    if i % 2 == 0 then e.Rate = 0 end
    h.ems[#h.ems + 1] = {p = p, e = e, f = f, i = i}
  end
  -- the crown of light at the tip: five small flares
  for k = 1, 5 do
    local c = part(F, "Flare" .. k, V3(0.9, 0.9, 0.9), CF(0, -500, 0), C(255, 226, 120), M.Neon, Enum.PartType.Ball); c.CastShadow = false
    local e = emitter(c, "Glint", {tex = spr("star"), rate = 6, col = C(255, 236, 160), le = 1, li = 0, size = NS({NK(0, 2.6), NK(1, 0.4)}), l0 = 0.5, l1 = 0.7, v0 = 0, v1 = 0, a0 = 0.1, a1 = 0.5, rs0 = -30, rs1 = 30})
    h.crown[k] = {p = c, e = e}
  end
  -- the peacock fan: nine gold rays behind him
  local fanA = Instance.new("Attachment"); fanA.Name = "FanRoot"; fanA.Parent = anchor; h.fanRoot = fanA
  for k = 1, 9 do
    local a = Instance.new("Attachment"); a.Name = "Ray" .. k; a.Parent = anchor
    local b = Instance.new("Beam"); b.Name = "Ray" .. k; b.Attachment0 = fanA; b.Attachment1 = a; b.Width0 = 0.9; b.Width1 = 4.2; b.FaceCamera = true; b.LightEmission = 0.8; b.LightInfluence = 0
    b.Texture = ""; b.Color = GOLDSEQ; b.Transparency = NS({NK(0, 0.15), NK(0.8, 0.35), NK(1, 1)}); b.Segments = 4; b.Parent = anchor
    h.rays[k] = {a = a, b = b}
  end
  local lp = invis(F, "GoldLight", CF(0, -500, 0)); h.light = K.plight(lp, C(255, 200, 90), 0, 60, false); h.lightP = lp
  return h
end
-- base = CFrame at his feet (look = his facing); o = {height, bend (0..1), target (Vector3: where the crown bows to), fan (0..1), bright (0..1), sat (0..1), rate}
function X.pillarSet(h, base, o)
  o = o or {}
  local H = o.height or 60
  local bright = o.bright or 1
  local up = V3(0, 1, 0)
  local p0 = base.Position + V3(0, 1.0, 0) - base.LookVector * 0.6
  local tgt = o.target or (p0 + base.LookVector * 40)
  local b = o.bend or 0
  -- straight pillar: control points on a vertical line; bowed: an arc over to the target
  local s1, s2, s3 = p0 + up * H * 0.33, p0 + up * H * 0.66, p0 + up * H
  local flat = V3(tgt.X - p0.X, 0, tgt.Z - p0.Z)
  local b1, b2, b3 = p0 + up * H * 0.55 + flat * 0.1, tgt + up * H * 0.62 - flat * 0.05, tgt + V3(0, 0.4, 0)
  local e = b * b * (3 - 2 * b)
  local c1, c2, c3 = s1:Lerp(b1, e), s2:Lerp(b2, e), s3:Lerp(b3, e)
  -- the lean (o.lean adds a sideways sway without bowing)
  h.anchor.CFrame = CF(p0)
  local pts = {}
  local NS_ = h.n or 8
  for i = 0, NS_ do
    local u = i / NS_
    local p = bez(p0, c1, c2, c3, u)
    if o.jitter then p = p + V3(sin(o.jitter * 31 + i) * 0.25 * u, 0, cos(o.jitter * 27 + i * 2) * 0.25 * u) end
    pts[i] = p
    h.segs[i].WorldPosition = p
  end
  local gold = C(255, 184, 44):Lerp(C(200, 180, 140), 1 - (o.sat or 1))
  -- the Bezier beams: control points (p0, c1, c2, c3)
  local ax0 = (c1 - p0); local ax1 = (c3 - c2)
  if ax0.Magnitude < 0.01 then ax0 = V3(0, 1, 0) end; if ax1.Magnitude < 0.01 then ax1 = V3(0, 1, 0) end
  h.a0.WorldCFrame = CFrame.fromMatrix(p0, ax0.Unit, (math.abs(ax0.Unit.Y) > 0.9 and V3(0, 0, 1) or V3(0, 1, 0)):Cross(ax0.Unit).Unit:Cross(ax0.Unit))
  h.a1.WorldCFrame = CFrame.fromMatrix(c3, ax1.Unit, (math.abs(ax1.Unit.Y) > 0.9 and V3(0, 0, 1) or V3(0, 1, 0)):Cross(ax1.Unit).Unit:Cross(ax1.Unit))
  for _, bb in ipairs(h.beams) do
    bb.b.CurveSize0 = ax0.Magnitude; bb.b.CurveSize1 = ax1.Magnitude
    local tr = 1 - (1 - bb.t) * bright
    bb.b.Transparency = NS({NK(0, 1), NK(0.04, clamp(tr, 0, 1)), NK(0.9, clamp(tr + (1 - tr) * 0.3, 0, 1)), NK(1, 1)})
    bb.b.Color = CS(gold, gold:Lerp(C(255, 214, 120), 0.3))
  end
  for _, em in ipairs(h.ems) do
    local a, c = pts[em.i - 1], pts[em.i]
    local d = (c - a)
    local mid = (a + c) / 2
    em.p.CFrame = CFrame.lookAt(mid, mid + (d.Magnitude > 0.01 and d or V3(0, 1, 0)), V3(1, 0, 0)) * ANG(rad(-90), 0, 0)
    em.e.Rate = (em.i % 2 == 0 and 0 or 35) * bright * (o.rate or 1); em.f.Rate = 10 * bright * (o.rate or 1)
    em.e.Color = CS(gold, gold:Lerp(C(255, 224, 140), 0.5))
    em.e.Enabled = bright > 0.02; em.f.Enabled = bright > 0.02
  end
  -- crown at the tip (pointing along the last segment)
  local tip, pre = pts[NS_], pts[NS_ - 1]
  local dirT = (tip - pre).Unit
  local side = dirT:Cross(V3(0, 0, 1)); if side.Magnitude < 0.1 then side = dirT:Cross(V3(1, 0, 0)) end; side = side.Unit
  local side2 = dirT:Cross(side).Unit
  for k = 1, 5 do
    local a = (k - 1) / 5 * 2 * pi
    local cr = h.crown[k]
    cr.p.CFrame = CF(tip + dirT * 1.2 + (side * cos(a) + side2 * sin(a)) * 2.2)
    cr.p.Transparency = 1 - 0.9 * bright * (o.crown or 1)
    cr.p.Color = gold:Lerp(C(255, 255, 220), 0.4)
    cr.e.Rate = 6 * bright
  end
  -- the fan: nine rays opening behind him like a peacock tail
  local fan = o.fan or 0
  local back = -base.LookVector
  local right = base.RightVector
  local root = p0 + V3(0, 2.2, 0) + back * 0.8
  h.fanRoot.WorldPosition = root
  for k = 1, 9 do
    local a = rad(-80 + (k - 1) * 20) * fan
    local L = (14 + 4 * math.cos((k - 5) * 0.5)) * (0.25 + 0.75 * fan)
    local d = (V3(0, cos(a), 0) + right * sin(a)) * 0.92 + back * 0.4
    local r = h.rays[k]
    r.a.WorldPosition = root + d.Unit * L
    r.b.Transparency = NS({NK(0, 1 - (0.85 * bright * (o.fanBright or 1))), NK(0.8, 1 - 0.65 * bright * (o.fanBright or 1)), NK(1, 1)})
    r.b.Color = CS(gold, gold:Lerp(C(255, 240, 200), 0.5))
    r.b.Enabled = fan > 0.02
  end
  h.lightP.CFrame = CF(p0 + V3(0, 8, 0)); h.light.Brightness = 1.1 * bright * (o.lightMul or 1); h.light.Range = 32
end

-- ===================== the hero's aura: STARFALL =====================
-- eyes: two Neon spheres + PointLights on his FaceHead; smoke ribbons (Beams to trailing attachments); wisps
X.EYE = {x = 0.15, y = 0.1, z = 0.46}    -- FaceHead-local fractions of its size (the drawn eyes on the face decal)
-- ===== a glowing eye: a soft halo and a hot core (billboards, pulled 0.25 studs toward the camera so the head never clips them),
-- a soft light, and a smoke ribbon = two chains of soft billboard puffs (a wide tapered sheath + a thin bright line) that follow
-- the eye's recent path (history) and drift back and up; with no history (Edit stills) they lie along a curve behind the head.
local NR = 22
function X.glowEye(par, name, scale)
  scale = scale or 1
  local F = Instance.new("Model"); F.Name = name; F.Parent = par
  local hold = invis(F, "Hold", CF(0, -500, 0), V3(0.1, 0.1, 0.1))
  local lp = invis(F, "Light", CF(0, -500, 0), V3(0.1, 0.1, 0.1))
  local h = {F = F, s = scale, hold = hold, lp = lp, hist = {}}
  h.light = K.plight(lp, C(200, 218, 255), 0, 4 * scale, false)
  -- no StudsOffset: a camera-space Z offset hides billboards under the rolled portrait camera; glowEyeSet moves them toward the camera instead
  h.halo = X.bb(hold, "glow", 0.5 * scale, C(150, 178, 255), {br = 1.4, name = "Halo"})
  h.core = X.bb(hold, "core", 0.13 * scale, C(238, 244, 255), {br = 2.5, name = "Core"})
  h.glint = X.bb(hold, "star4", 0.55 * scale, C(226, 236, 255), {br = 2, name = "Glint"})
  h.sheath, h.line, h.haze = {}, {}, {}
  for k = 1, NR do
    h.haze[k] = X.bb(hold, "glow", 0.6 * scale, C(80, 92, 196), {br = 1, name = "Haze"})
    h.sheath[k] = X.bb(hold, "glow", 0.4 * scale, X.SILVER, {br = 1.3, name = "Sheath"})
    h.line[k] = X.bb(hold, "glow", 0.12 * scale, C(226, 234, 255), {br = 2.2, name = "Line"})
  end
  h.wisp = emitter(lp, "Wisp", {tex = K.SPR.smoke, rate = 0, col = CS(C(214, 224, 255), C(150, 166, 250)), le = 0.8, li = 0, size = NS({NK(0, 0.1 * scale), NK(0.4, 0.4 * scale), NK(1, 0)}),
    l0 = 0.8, l1 = 1.2, v0 = 0.3 * scale, v1 = 0.5 * scale, spread = 60, acc = V3(0, 0.6 * scale, 0), drag = 2, a0 = 0.72, a1 = 0.92, rs0 = -40, rs1 = 40})
  return h
end
local function histAt(h, t)
  local H = h.hist; local n = #H
  if n == 0 then return nil end
  if t >= H[n][1] then return H[n][2] end
  for k = n - 1, 1, -1 do
    if H[k][1] <= t then local a, b = H[k], H[k + 1]; local u = (t - a[1]) / math.max(1e-4, b[1] - a[1]); return a[2]:Lerp(b[2], u) end
  end
  return nil
end
-- pos = eye position, fr = a CFrame whose LookVector is where the face looks (ribbon flows back from it), side = +1 / -1 (outer side)
-- o = {t (story time), len (studs), life (s), drift (Vector3 per life), curl, glint (0..1), slow}
function X.glowEyeSet(h, pos, fr, on, o)
  o = o or {}
  local s = h.s
  local t = o.t
  -- history (Play): eye positions over the last 1.5 s of story time
  if t then
    local H = h.hist
    if #H > 0 and t < H[#H][1] - 0.05 then table.clear(H) end
    if #H == 0 or t > H[#H][1] + 1e-3 then H[#H + 1] = {t, pos} end
    while #H > 2 and H[1][1] < t - 1.5 do table.remove(H, 1) end
  end
  h.hold.CFrame = CF(pos); h.lp.CFrame = CF(pos + fr.LookVector * 0.3 * s)
  local tw = 0.5 + 0.5 * math.sin((t or 0) * 3.1 + s)
  local gs = o.gs or 1
  -- halo, core and glint sit a little toward the camera (so the head never clips them); the drawn silver iris and pupil show through:
  -- a pale-blue halo, a small soft core, a thin 4-point glint
  local camP = o.camPos or workspace.CurrentCamera.CFrame.Position
  local toCam = (camP - pos).Magnitude > 0.01 and (camP - pos).Unit or V3()
  local pv = pos + toCam * 0.22 * s
  X.bbSet(h.halo, pv, 0.32 * s * gs * (0.94 + 0.08 * tw) * (on > 0 and on < 1 and (1.5 - 0.5 * on) or 1), 1 - math.min(0.9, 0.3 * on * (o.gop or 1)))
  X.bbSet(h.core, pv + toCam * 0.01, 0.07 * s * math.sqrt(gs), 1 - 0.42 * on)
  X.bbSet(h.glint, pv + toCam * 0.02, 0.5 * s * gs * (0.85 + 0.3 * tw), 1 - math.min(0.95, 0.4 * on * (o.glint or 1) * (o.gop or 1)), 20 + 10 * tw)
  h.light.Brightness = (o.light or 0) * on; h.light.Range = 2.6 * s
  h.wisp.Rate = 4 * on * (o.wisp or 1); h.wisp.TimeScale = (o.ts or 1) * (_G.AUTS or 1)
  local len = (o.len or 2.6) * s
  local life = o.life or 0.5
  -- o.flow (world vector) overrides "back from the face" (a face turned to the camera would hide its own ribbon behind the head)
  local back = o.flow and o.flow.Unit or -fr.LookVector; local up = fr.UpVector; local side = fr.RightVector * (o.side or 1) * (o.flow and 0.4 or 1)
  local drift = o.drift or V3()
  for k = 1, NR do
    local u = (k - 0.5) / NR
    local base = (t and histAt(h, t - u * life)) or pos
    local curl = (o.curl or 0.6) * math.sin(u * 3.4 + (t or 0) * 1.7 + s) * 0.12 * len
    local p = base + back * len * u * 0.85 + side * len * (0.12 * u + 0.22 * u * u) + up * len * (0.08 * u + 0.25 * u * u) + side * curl + drift * u * u
    -- the sheath widens a little then tapers to nothing; the line tapers from the eye
    local w = (0.1 + 0.55 * math.sin(math.min(1, u * 1.25) * math.pi * 0.9)) * s * (o.wscale or 1)
    local fin = math.min(1, u / 0.18)
    local trS = 1 - math.min(0.92, on * (0.68 * (o.topa or 1)) * fin * (1 - u) ^ 0.7)
    local trL = 1 - on * (0.5 * math.min(1, u / 0.1) * (1 - u) ^ 1.5)
    -- pale silver-blue near the eye, deepening to blue-indigo at the tail (so it reads against the pale grey world)
    local col = C(206, 218, 255):Lerp(C(142, 160, 255), math.min(1, u * 1.6)):Lerp(C(96, 104, 214), math.max(0, u - 0.5) * 2)
    X.bbSet(h.sheath[k], p, w, (len > 0.05) and trS or 1, nil, col)
    -- a soft blue-indigo haze around the ribbon: the contrast that makes the silver read against a pale grey world
    X.bbSet(h.haze[k], p, w * 1.7, (len > 0.05) and (1 - math.min(0.8, on * 0.42 * (o.topa or 1) * fin * (1 - u) ^ 0.6)) or 1)
    X.bbSet(h.line[k], p, 0.08 * s * (1 - 0.7 * u), (len > 0.05) and trL or 1)
  end
end
-- the hero's two eyes (handles kept in S._eyes); faceHead-local placement from X.EYE
function X.eyes(m)
  local fh = m:FindFirstChild("FaceHead"); if not fh then return nil end
  local old = m:FindFirstChild("AuraEyes"); if old then old:Destroy() end
  local F = Instance.new("Folder"); F.Name = "AuraEyes"; F.Parent = m
  local h = {F = F, fh = fh, eyes = {}}
  local sz = fh.Size
  for k, sx in ipairs({1, -1}) do
    local e = X.glowEye(F, "Eye" .. k, 1)
    e.off = CF(sx * sz.X * X.EYE.x, sz.Y * X.EYE.y, -sz.Z * X.EYE.z); e.sx = sx
    h.eyes[k] = e
  end
  return h
end
-- on: 0..1; o = {t, len, life, drift, curl, wisp, ts, wscale}
function X.eyesSet(h, on, o)
  if not h then return end
  o = o or {}
  local fh = h.fh
  for k, e in ipairs(h.eyes) do
    local pos = (fh.CFrame * e.off).Position
    local q = {}; for a, b in pairs(o) do q[a] = b end; q.side = e.sx
    X.glowEyeSet(e, pos, fh.CFrame, on, q)
  end
end
-- the rim Highlight on the hero (tweened, never added mid-shot)
function X.rim(m, a)
  local hl = m:FindFirstChild("AuraRim")
  if not hl then hl = Instance.new("Highlight"); hl.Name = "AuraRim"; hl.FillTransparency = 1; hl.OutlineColor = C(220, 230, 255); hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Adornee = m; hl.Parent = m end
  hl.OutlineTransparency = 1 - 0.45 * clamp(a, 0, 1)
  hl.Enabled = a > 0.01
end
-- the silver back light (a spot behind and above him)
function X.backLight(par, m, a)
  local p = par:FindFirstChild("BackLight") or invis(par, "BackLight", CF(0, -500, 0))
  local l = p:FindFirstChildOfClass("SpotLight") or K.slight(p, C(210, 222, 255), 0, 12, Enum.NormalId.Front, 40, false)
  local hrp = m and m:FindFirstChild("HumanoidRootPart")
  if hrp then p.CFrame = CFrame.lookAt(hrp.Position - hrp.CFrame.LookVector * 4 + V3(0, 4.5, 0), hrp.Position + V3(0, 2.4, 0)) end
  l.Brightness = 0.7 * a
end

-- ===== the starfall: scripted 4-point glints (billboards), deterministic on story time so stills and takes match.
-- Each star falls from 28 studs above the spot where he was when it was born, slowly (3-5 studs/s), drifting and turning, twinkling,
-- silver to pale blue; a few big ones carry a long cross-flare. A thin indigo star-dust emitter (2/3 less than before) goes with them.
local SMALL, BIG = 230, 16
function X.starfall(par)
  local F = Instance.new("Model"); F.Name = "Starfall"; F.Parent = par
  local hold = invis(F, "Hold", CF(0, -500, 0), V3(0.1, 0.1, 0.1))
  local rng = Random.new(58)
  local h = {F = F, hold = hold, small = {}, big = {}}
  for i = 1, SMALL do
    local st = {a = rng:NextNumber(0, 2 * pi), r = math.sqrt(rng:NextNumber()) , ph = rng:NextNumber(), v = rng:NextNumber(3.6, 5.2), sz = rng:NextNumber(0.42, 0.78),
      tw = rng:NextNumber(2.2, 5.0), tp = rng:NextNumber(0, 6.28), rot = rng:NextNumber(-30, 30), rs = rng:NextNumber(-25, 25), dx = rng:NextNumber(-1, 1), dz = rng:NextNumber(-1, 1),
      col = X.SILVER:Lerp(C(150, 172, 255), rng:NextNumber(0.1, 0.7))}
    st.b = X.bb(hold, "star4", st.sz, st.col, {br = 2.6, tr = 1})
    h.small[i] = st
  end
  for i = 1, BIG do
    local st = {a = rng:NextNumber(0, 2 * pi), r = math.sqrt(rng:NextNumber()), ph = rng:NextNumber(), v = rng:NextNumber(2.8, 3.4), sz = rng:NextNumber(1.3, 1.9),
      tw = rng:NextNumber(1.2, 2.2), tp = rng:NextNumber(0, 6.28), rot = rng:NextNumber(-10, 10), rs = rng:NextNumber(-8, 8), dx = rng:NextNumber(-1, 1), dz = rng:NextNumber(-1, 1),
      col = X.SILVER:Lerp(C(176, 192, 255), rng:NextNumber(0, 0.4))}
    st.b = X.bb(hold, "star4", st.sz, st.col, {br = 3.2, tr = 1})
    st.f = X.bb(hold, "flare", st.sz * 3.2, C(210, 222, 255), {br = 2.5, tr = 1})
    h.big[i] = st
  end
  -- the star dust: a thin indigo glimmer (emitter, built-in texture)
  local plate = invis(F, "DustPlate", CF(0, -500, 0), V3(18, 1, 18))
  h.dust = emitter(plate, "Dust", {tex = K.SPR.glow, rate = 0, col = C(120, 128, 236), le = 0.6, li = 0, size = NS({NK(0, 0.14), NK(1, 0.1)}), l0 = 6, l1 = 6, v0 = 3, v1 = 3,
    dir = Enum.NormalId.Bottom, spread = 6, shape = Enum.ParticleEmitterShape.Disc, a0 = 0.35, a1 = 0.5})
  h.plate = plate
  return h
end
-- centreAt(time) -> Vector3 (where he was); tau = seconds since the starfall began (story time, already slowed if slow-mo);
-- o = {mult (1..2.4: how many small stars), radius, height, bigOn, t (story time for twinkles)}
function X.starfallSet(h, centreAt, tau, o)
  o = o or {}
  if typeof(centreAt) == "Vector3" then local c0 = centreAt; centreAt = function() return c0 end end
  local R = o.radius or 9; local Hh = o.height or 28
  local tt = o.t or tau
  local nSmall = math.floor(SMALL * math.clamp((o.mult or 1) / 2.4, 0, 1))
  local function one(st, i, isBig)
    local P = Hh / st.v + 0.8
    local born = tau + 100 - st.ph * P
    if tau <= 0 or (not isBig and i > nSmall) then X.bbSet(st.b, V3(0, -500, 0), nil, 1); if st.f then X.bbSet(st.f, V3(0, -500, 0), nil, 1) end; return end
    local age = born % P
    local birth = math.max(0, tau - age)
    local c = centreAt(birth)
    local y = Hh - st.v * age
    -- they begin to fall: the first stars come down out of the black as a front (about 9 studs/s), so the first ones land by ~3 s
    if y < Hh - 9 * tau then X.bbSet(st.b, V3(0, -500, 0), nil, 1); if st.f then X.bbSet(st.f, V3(0, -500, 0), nil, 1) end; return end
    local land = math.clamp((0.75 - y) / 0.6, 0, 1)
    y = math.max(y, 0.75)
    local drift = V3(st.dx, 0, st.dz) * 0.22 * age + V3(math.sin(age * 0.7 + st.tp) * 0.35, 0, math.cos(age * 0.6 + st.tp) * 0.35)
    local p = V3(c.X, 0, c.Z) + V3(math.cos(st.a) * st.r * R, y, math.sin(st.a) * st.r * R) + drift
    local fadeIn = math.clamp(math.min(age, tau) / 0.5, 0, 1)
    local tw = 0.5 + 0.5 * math.sin(tt * st.tw + st.tp)
    local tr = 1 - fadeIn * (1 - land) * (0.55 + 0.45 * tw)
    X.bbSet(st.b, p, st.sz * (0.85 + 0.3 * tw), tr, st.rot + st.rs * tt)
    if st.f then X.bbSet(st.f, p, st.sz * 3.2 * (0.8 + 0.4 * tw), 1 - (1 - tr) * 0.7 * (o.bigOn or 1), 45 + st.rot * 0.3 + 6 * math.sin(tt * 0.5 + st.tp)) end
  end
  for i, st in ipairs(h.small) do one(st, i, false) end
  for i, st in ipairs(h.big) do one(st, i, true) end
  local c = centreAt(tau)
  h.plate.CFrame = CF(V3(c.X, Hh, c.Z)); h.plate.Size = V3(2 * R, 1, 2 * R)
  h.dust.Rate = (tau > 0) and 30 * math.min(1.6, o.mult or 1) or 0
  h.dust.TimeScale = (o.ts or 1) * (_G.AUTS or 1)
end
-- the one gold star (a scripted part): a small warm core, a gold 4-point glint and a warm glow (billboards), a warm light
function X.goldStar(par)
  local g = part(par, "GoldStar", V3(0.3, 0.3, 0.3), CF(0, -500, 0), X.GOLD, M.Neon, Enum.PartType.Ball); g.CastShadow = false
  K.plight(g, C(255, 200, 110), 1.4, 6, false)
  X.bb(g, "glow", 0.85, C(255, 196, 96), {br = 2, tr = 0.55, name = "GoldGlow"})
  X.bb(g, "star4", 1.7, C(255, 214, 130), {br = 3, tr = 0.0, name = "GoldGlint", off = V3(0, 0, 0.1)})
  return g
end
-- the patch of night: a round piece of starry night sky lying on the cobbles. Lit from within (a brighter indigo centre, a soft light),
-- a faint milky band, stars twinkling INSIDE it (4-point glints in the surface + a few glinting just above it), feathered edges, and a
-- soft colour smear of him toward the camera (his reflection). Never a dark hole: no rim, no dark centre.
function X.pool(par)
  local P = K.model("NightPool", par)
  local top = part(P, "Face", V3(14, 0.02, 14), CF(0, -500, 0), C(255, 255, 255)); top.Transparency = 1; top.CastShadow = false
  local g = Instance.new("SurfaceGui"); g.Name = "Night"; g.Face = Enum.NormalId.Top; g.LightInfluence = 0; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 36; g.Brightness = 1.0; g.Parent = top
  local root = Instance.new("Frame"); root.Size = UDim2.fromScale(1, 1); root.BackgroundTransparency = 1; root.Parent = g
  local glowImg = X.img("glow"); local starImg = X.img("star4")
  -- the body: a deep indigo disc with a soft feathered rim (one smooth image, no steps), lit from within by a softer, lighter centre
  local function img(name, x, y, w, hgt, col, tr, kind, z)
    local il = Instance.new("ImageLabel"); il.Name = name; il.AnchorPoint = Vector2.new(0.5, 0.5); il.Position = UDim2.fromScale(x, y); il.Size = UDim2.fromScale(w, hgt)
    il.BackgroundTransparency = 1; il.ImageColor3 = col; il.ImageTransparency = tr; local c = X.img(kind); if c then il.ImageContent = c end; il.ZIndex = z or 1; il.Parent = root
    return il
  end
  img("Body", 0.5, 0.5, 1.0, 1.0, C(16, 16, 52), 0.02, "disc", 1)
  img("Body2", 0.5, 0.5, 0.8, 0.8, C(26, 26, 76), 0.15, "disc", 1)
  -- the inner light and the milky band
  local function blob(name, x, y, w, hgt, rot, col, tr, img)
    local il = Instance.new("ImageLabel"); il.Name = name; il.AnchorPoint = Vector2.new(0.5, 0.5); il.Position = UDim2.fromScale(x, y); il.Size = UDim2.fromScale(w, hgt)
    il.Rotation = rot or 0; il.BackgroundTransparency = 1; il.ImageColor3 = col; il.ImageTransparency = tr; if img then il.ImageContent = img end; il.ZIndex = 2; il.Parent = root
    return il
  end
  blob("InnerLight", 0.5, 0.5, 0.7, 0.7, 0, C(70, 76, 170), 0.5, glowImg)
  blob("Milky", 0.5, 0.5, 0.95, 0.2, 32, C(120, 128, 210), 0.68, glowImg)
  blob("Milky2", 0.46, 0.53, 0.6, 0.08, 32, C(190, 196, 240), 0.72, glowImg)
  -- stars inside: many small glints, a few bigger ones, denser along the milky band
  local rng = Random.new(11)
  local stars = {}
  for k = 1, 70 do
    local x, y
    if k <= 30 then local u2 = rng:NextNumber(-0.42, 0.42); local v2 = rng:NextNumber(-0.06, 0.06); local a = math.rad(32); x = 0.5 + u2 * math.cos(a) - v2 * math.sin(a); y = 0.5 + u2 * math.sin(a) + v2 * math.cos(a)
    else local a = rng:NextNumber(0, 2 * pi); local r = math.sqrt(rng:NextNumber()) * 0.4; x = 0.5 + math.cos(a) * r; y = 0.5 + math.sin(a) * r end
    local z = (k % 11 == 0) and rng:NextNumber(0.07, 0.1) or rng:NextNumber(0.022, 0.045)
    local il = blob("Star", x, y, z, z, rng:NextNumber(0, 40), X.SILVER:Lerp(C(160, 180, 255), rng:NextNumber()), 0.1, starImg)
    il.ZIndex = 3
    stars[k] = {i = il, tw = rng:NextNumber(1.5, 4.5), ph = rng:NextNumber(0, 6.28)}
  end
  -- his reflection: a soft moss-green body and a chestnut head smear (placed toward the camera each frame)
  local reflB = blob("ReflBody", 0.5, 0.5, 0.1, 0.26, 0, C(90, 140, 80), 0.55, glowImg); reflB.ZIndex = 2
  local reflH = blob("ReflHead", 0.5, 0.5, 0.08, 0.08, 0, C(170, 120, 90), 0.55, glowImg); reflH.ZIndex = 2
  local reflE = blob("ReflEyes", 0.5, 0.5, 0.06, 0.06, 0, C(220, 230, 255), 0.4, glowImg); reflE.ZIndex = 2
  local light = K.plight(top, C(150, 160, 255), 0, 9, false)
  -- a few glints just above the surface
  local hold = invis(P, "GlintHold", CF(0, -500, 0), V3(0.1, 0.1, 0.1))
  local glints = {}
  for k = 1, 10 do glints[k] = {b = X.bb(hold, "star4", 0.5, X.SILVER, {br = 3, tr = 1}), a = rng:NextNumber(0, 2 * pi), r = math.sqrt(rng:NextNumber()) * 0.85, tw = rng:NextNumber(1.2, 3), ph = rng:NextNumber(0, 6.28)} end
  local tw = emitter(top, "Twinkle", {tex = spr("star"), rate = 0, col = C(206, 216, 255), le = 1, li = 0, size = NS({NK(0, 0), NK(0.5, 0.28), NK(1, 0)}), l0 = 0.6, l1 = 1.2, v0 = 0, v1 = 0,
    shape = Enum.ParticleEmitterShape.Box, a0 = 0, a1 = 0.1, lock = true})
  return {P = P, top = top, g = g, stars = stars, reflB = reflB, reflH = reflH, reflE = reflE, light = light, glints = glints, tw = tw}
end
-- o = {t, cam (camera position, for the reflection), refl (0..1)}
function X.poolSet(h, centre, r, o)
  o = o or {}
  local R = math.max(r, 0.01)
  h.top.Size = V3(2 * R, 0.02, 2 * R)
  h.top.CFrame = CF(centre.X, (centre.Y or 0) + 0.62, centre.Z)
  h.g.Enabled = r > 0.05
  local t = o.t or 0
  for _, st in ipairs(h.stars) do st.i.ImageTransparency = 0.05 + 0.6 * (0.5 + 0.5 * math.sin(t * st.tw + st.ph)) ^ 2 end
  h.light.Brightness = 0.9 * math.clamp(r / 7, 0, 1); h.light.Range = 4 + r
  -- reflection toward the camera (surface-gui space: x along the part's X, y along its Z)
  local on = (o.refl or 1) * math.clamp(r / 4, 0, 1)
  if o.cam then
    local d = V3(o.cam.X - centre.X, 0, o.cam.Z - centre.Z); if d.Magnitude < 0.01 then d = V3(0, 0, 1) end; d = d.Unit
    local s0 = 2.2 / (2 * R)   -- studs to gui fraction
    h.reflB.Position = UDim2.fromScale(0.5 + d.X * s0 * 1.4, 0.5 + d.Z * s0 * 1.4); h.reflB.Rotation = math.deg(math.atan2(d.X, -d.Z))
    h.reflB.Size = UDim2.fromScale(s0 * 1.0, s0 * 2.6)
    h.reflH.Position = UDim2.fromScale(0.5 + d.X * s0 * 3.0, 0.5 + d.Z * s0 * 3.0); h.reflH.Size = UDim2.fromScale(s0 * 0.8, s0 * 0.8)
    h.reflE.Position = h.reflH.Position; h.reflE.Size = UDim2.fromScale(s0 * 0.45, s0 * 0.45)
  end
  h.reflB.ImageTransparency = 1 - 0.42 * on; h.reflH.ImageTransparency = 1 - 0.42 * on; h.reflE.ImageTransparency = 1 - 0.55 * on * (o.eyes or 1)
  for _, gl in ipairs(h.glints) do
    local p = V3(centre.X, 0.85, centre.Z) + V3(math.cos(gl.a), 0, math.sin(gl.a)) * gl.r * R
    local tw = 0.5 + 0.5 * math.sin(t * gl.tw + gl.ph)
    X.bbSet(gl.b, p, 0.45 + 0.3 * tw, (r > 0.5) and (1 - 0.8 * tw ^ 3) or 1, gl.ph * 30)
  end
  h.tw.Rate = 12 * math.clamp(r / 7, 0, 1) * (r > 0.05 and 1 or 0)
end
-- floating pebbles: n near (within 14 studs) + far across the square; lift u (0..1) with stagger; tm = time for the slow spin/bob
local PCOL = {C(150, 140, 128), C(168, 156, 140), C(128, 120, 112), C(176, 166, 150), C(110, 104, 100)}
function X.pebbles(par, centre, nNear, nFar, seed)
  local F = K.model("Pebbles", par)
  local rng = Random.new(seed or 4)
  local list = {}
  local function add(p0, s, hmin, hmax)
    local p = K.ell(F, "Pebble", V3(s, s * rng:NextNumber(0.55, 0.8), s * rng:NextNumber(0.7, 1.1)), CF(p0), PCOL[rng:NextInteger(1, #PCOL)], M.Slate)
    p.CastShadow = true
    list[#list + 1] = {p = p, p0 = p0, h = rng:NextNumber(hmin or 2, hmax or 5), st = rng:NextNumber(0, 0.8), rot = V3(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)).Unit, w = rng:NextNumber(0.3, 0.8), ph = rng:NextNumber(0, 6), r0 = ANG(rng:NextNumber(0, 6), rng:NextNumber(0, 6), rng:NextNumber(0, 6))}
  end
  for i = 1, nNear do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(2, 14)
    add(centre + V3(cos(a) * r, 0.5, sin(a) * r), rng:NextNumber(0.22, 0.5))
  end
  for i = 1, nFar do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(10, K.R - 3)
    add(O + V3(cos(a) * r, 0.5, sin(a) * r), rng:NextNumber(0.5, 1.1), 3, 10)
  end
  return {F = F, list = list}
end
function X.pebblesSet(h, u, tm, avoid, cam)
  for _, q in ipairs(h.list) do
    if cam then q.p.LocalTransparencyModifier = ((q.p.Position - cam).Magnitude < (_G.AUPEBR or 6)) and 1 or 0 end
    local k = clamp((u * 1.8 - q.st) / 1, 0, 1); k = k * k * (3 - 2 * k)
    local y = q.h * k + 0.2 * sin(tm * 1.3 + q.ph) * k
    local p = q.p0 + V3(0, y, 0)
    if avoid then
      local d = V3(p.X - avoid.X, 0, p.Z - avoid.Z)
      if d.Magnitude < 3 then p = p + (d.Magnitude > 0.01 and d.Unit or V3(1, 0, 0)) * (3 - d.Magnitude) * k end
    end
    q.p.CFrame = CF(p) * q.r0 * CFrame.fromAxisAngle(q.rot, tm * q.w * k)
  end
end

-- ===================== the black noon sky: a dome of rings, black at the top, clear by the band above the roofs =====================
-- cover: 0..1 (how far the black has poured down from the zenith); edge: elevation (degrees) where the black ends when fully poured
-- one smooth dome mesh (EditableMesh, runtime, nothing uploaded) with a colour per vertex: deep indigo night, darkest at the zenith,
-- a faint milky band, pouring down from the zenith to 'edge' degrees, a soft gradient into a pale grey band above the roofs.
function X.skyDome(par)
  local F = K.model("SkyDome", par)
  local AS = game:GetService("AssetService")
  local R = 290
  local em = AS:CreateEditableMesh()
  local NA = 120
  local rows = {}
  local e = 90
  local list = {}
  while e >= -6 do rows[#rows + 1] = e; e = e - ((e > 80) and 2.5 or 1.25) end
  local vid, cid, dir = {}, {}, {}
  for i, el in ipairs(rows) do
    local er = rad(el)
    for j = 0, NA - 1 do
      local a = j / NA * 2 * pi
      local dv = V3(cos(a) * cos(er), math.sin(er), sin(a) * cos(er))
      local k = (i - 1) * NA + j
      vid[k] = em:AddVertex(dv * R); cid[k] = em:AddColor(C(10, 10, 36), 1); dir[k] = {dv, el}
    end
  end
  for i = 1, #rows - 1 do
    for j = 0, NA - 1 do
      local j2 = (j + 1) % NA
      local a, b, c, d = (i - 1) * NA + j, (i - 1) * NA + j2, i * NA + j, i * NA + j2
      local f1 = em:AddTriangle(vid[a], vid[c], vid[b]); em:SetFaceColors(f1, {cid[a], cid[c], cid[b]})
      local f2 = em:AddTriangle(vid[b], vid[c], vid[d]); em:SetFaceColors(f2, {cid[b], cid[c], cid[d]})
    end
    if i % 12 == 0 then task.wait() end
  end
  local mp = AS:CreateMeshPartAsync(Content.fromObject(em), {CollisionFidelity = Enum.CollisionFidelity.Box})
  mp.Name = "SkyMesh"; mp.Anchored = true; mp.CanCollide = false; mp.CanQuery = false; mp.CanTouch = false; mp.CastShadow = false
  mp.Material = M.Neon; mp.Color = C(255, 255, 255); mp.Transparency = 1
  -- CreateMeshPartAsync keeps the mesh origin (= the dome's centre): put it on the square (the rim at -5 deg sinks under the roofs)
  mp.CFrame = CF(O); mp.Parent = F
  local bandN = V3(0.62, 0.35, -0.7).Unit
  -- sky stars (4-point glints, denser along the band)
  local hold = invis(F, "StarHold", CF(0, -500, 0), V3(0.1, 0.1, 0.1))
  local rng = Random.new(90)
  local stars = {}
  local tries = 0
  while #stars < 150 and tries < 3000 do
    tries += 1
    local dv = V3(rng:NextNumber(-1, 1), rng:NextNumber(0.25, 1), rng:NextNumber(-1, 1)).Unit
    local dd = math.abs(dv:Dot(bandN))
    if rng:NextNumber() < (0.25 + 0.75 * math.exp(-(dd / 0.16) ^ 2)) then
      local el = math.deg(math.asin(dv.Y))
      local big = rng:NextNumber() < 0.08
      local sz = big and rng:NextNumber(5, 7.5) or rng:NextNumber(1.8, 3.6)
      local b = X.bb(hold, "star4", sz, X.SILVER:Lerp(C(170, 186, 255), rng:NextNumber()), {br = 2.4, tr = 1, maxd = 5000})
      b.a.WorldPosition = O + dv * (R - 12)
      stars[#stars + 1] = {b = b, el = el, sz = sz, tw = rng:NextNumber(0.8, 2.6), ph = rng:NextNumber(0, 6.28)}
    end
  end
  return {F = F, mp = mp, em = em, cid = cid, dir = dir, n = #rows * NA, stars = stars, bandN = bandN}
end
X.PALESKY = C(112, 114, 126)
X.ZENITH = C(10, 10, 40)
X.LOWNIGHT = C(30, 30, 90)
X.BAND = C(70, 72, 140)
-- show: 0..1 (the pale neutral sky appears with the drain); cover: 0..1 (the night pours from the zenith down to 'edge' degrees)
function X.skySet(h, cover, edge, show, t)
  edge = edge or 42
  show = show or 1
  h.mp.Transparency = 1 - show
  local key = string.format("%.3f|%.1f", cover, edge)
  local front = 90 - (90 - edge) * clamp(cover, 0, 1)
  if h.key ~= key and show > 0 then
    h.key = key
    local soft = 16
    for k = 0, h.n - 1 do
      local d = h.dir[k]; local dv, el = d[1], d[2]
      local a = (cover > 0) and clamp((el - (front - soft)) / soft, 0, 1) or 0
      a = a * a * (3 - 2 * a)
      local pale = X.PALESKY:Lerp(C(128, 128, 134), clamp((15 - el) / 15, 0, 1))
      local night = X.ZENITH:Lerp(X.LOWNIGHT, clamp((90 - el) / (90 - edge + 4), 0, 1) ^ 1.5)
      local band = math.exp(-(math.abs(dv:Dot(h.bandN)) / 0.16) ^ 2) * 0.85
      h.em:SetColor(h.cid[k], pale:Lerp(night:Lerp(X.BAND, band), a))
    end
  end
  for _, st in ipairs(h.stars) do
    local vis = (cover > 0) and clamp((st.el - (front - 4)) / 10, 0, 1) or 0
    -- 12-13 v3: stars come out a few at a time (each its own delay after the black arrives)
    st.dl = st.dl or (((st.ph or 0) * 7.31) % 1) * 1.3
    vis = vis * clamp(((t or 0) - (K.T.sky + 0.25) - st.dl) / 0.3, 0, 1)
    local tw = 0.5 + 0.5 * math.sin((t or 0) * st.tw + st.ph)
    st.b.i.ImageTransparency = 1 - vis * show * (0.45 + 0.5 * tw)
    st.b.g.Enabled = vis * show > 0.01
    st.b.g.Size = UDim2.fromScale(st.sz * (0.85 + 0.3 * tw), st.sz * (0.85 + 0.3 * tw))
  end
end

-- ===================== the boom: a ring of force running out from the stone along the cobbles =====================
function X.boom(par)
  local F = K.model("Boom", par)
  local top = part(F, "Ring", V3(2, 0.05, 2), CF(0, -500, 0), C(255, 255, 255)); top.Transparency = 1; top.CastShadow = false
  local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Top; g.LightInfluence = 0; g.Brightness = 2.2; g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; g.CanvasSize = Vector2.new(1024, 1024); g.Parent = top
  local il = Instance.new("ImageLabel"); il.Size = UDim2.fromScale(1, 1); il.BackgroundTransparency = 1; il.ImageColor3 = C(236, 240, 255)
  local c = X.img("ring"); if c then il.ImageContent = c end; il.Parent = g
  local dust = emitter(top, "Dust", {tex = K.SPR.smoke, rate = 0, col = CS(C(232, 232, 236), C(200, 200, 206)), le = 0.1, li = 0.6, size = NS({NK(0, 0.6), NK(1, 2.4)}),
    l0 = 0.5, l1 = 0.9, v0 = 1, v1 = 3, spread = 180, acc = V3(0, 1.5, 0), drag = 3, a0 = 0.55, a1 = 1, rs0 = -30, rs1 = 30})
  local hold = invis(F, "RingHold", CF(0, -500, 0), V3(0.2, 0.2, 0.2))
  local puffs = {}
  for k = 1, 24 do
    local a = Instance.new("Attachment"); a.Name = "P" .. k; a.Parent = hold
    local e = Instance.new("ParticleEmitter"); e.Name = "Puff"; e.Texture = K.SPR.smoke; e.Rate = 0; e.EmissionDirection = Enum.NormalId.Front
    e.Color = CS(C(236, 232, 224), C(210, 206, 200)); e.LightEmission = 0.05; e.LightInfluence = 0.7
    e.Size = NS({NK(0, 1.0), NK(0.5, 2.6), NK(1, 3.6)}); e.Transparency = NS({NK(0, 0.6), NK(0.6, 0.8), NK(1, 1)})
    e.Lifetime = NumberRange.new(0.7, 1.1); e.Speed = NumberRange.new(9, 15); e.SpreadAngle = Vector2.new(25, 12); e.Drag = 3.5; e.Acceleration = V3(0, 2, 0)
    e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-40, 40); e.Parent = a
    puffs[k] = {a = a, e = e}
  end
  return {F = F, top = top, il = il, dust = dust, hold = hold, puffs = puffs}
end
-- r = ring radius (studs), a = 0..1 strength
function X.boomSet(h, centre, r, a)
  if a <= 0.001 or r <= 0.05 then h.top.CFrame = CF(0, -500, 0); h.dust.Rate = 0; return end
  h.top.Size = V3(2 * r / 0.9 + 0.1, 0.05, 2 * r / 0.9 + 0.1)
  h.top.CFrame = CF(centre + V3(0, 0.12, 0))
  h.il.ImageTransparency = 1 - math.clamp(a, 0, 1) * 0.85
  h.dust.Rate = 0
  for k, q in ipairs(h.puffs or {}) do
    local an = (k - 0.5) / #h.puffs * 2 * math.pi
    local dir = V3(math.cos(an), 0, math.sin(an))
    local p = centre + dir * r + V3(0, 0.4, 0)
    q.a.WorldCFrame = CFrame.lookAt(p, p + dir + V3(0, 0.25, 0))
    q.e.Rate = 13 * math.clamp(a, 0, 1)
  end
end

-- ===================== the drain: the world goes greyscale as a wave from the stone (in-engine, once) =====================
-- X.drainPrep(roots, keep) caches every BasePart / Texture / Decal / emitter / light colour under roots (except anything under keep);
-- X.drainAt(r) greys everything within distance r of the stone (a soft 6-stud wavefront). Faces with SurfaceAppearance get a hue-cancelling tint.
_G.AUDrain = _G.AUDrain or {}
local DR = _G.AUDrain
local function lum(c) return 0.3 * c.R + 0.59 * c.G + 0.11 * c.B end
function X.drainPrep(roots, keep)
  DR.items = {}
  local function isKept(d) for _, k in ipairs(keep or {}) do if k and d:IsDescendantOf(k) then return true end end; return false end
  for _, root in ipairs(roots) do
    for _, d in ipairs(root:GetDescendants()) do
      if not isKept(d) and not d:GetAttribute("KeepColour") then
        local pos
        local bp = d:IsA("BasePart") and d or d:FindFirstAncestorWhichIsA("BasePart")
        if bp then pos = bp.Position
        else local md = d:FindFirstAncestorWhichIsA("Model"); if md then pos = md:GetPivot().Position end end
        if pos then
          local dist = V3(pos.X - O.X, 0, pos.Z - O.Z).Magnitude
          -- originals persist as attributes (AUC0 / AUT0) so a restart never loses them while the world is grey
          if d:IsA("BasePart") then
            local c0 = d:GetAttribute("AUC0") or d.Color
            local t0 = d:GetAttribute("AUT0") or (d:IsA("MeshPart") and d.TextureID or nil)
            DR.items[#DR.items + 1] = {d = d, k = "part", c0 = c0, cg = K.grey(c0, 0.04), r = dist, tex = t0}
          elseif d:IsA("Texture") or d:IsA("Decal") then
            DR.items[#DR.items + 1] = {d = d, k = "tex", c0 = d:GetAttribute("AUC0") or d.Color3, r = dist}
          elseif d:IsA("SurfaceAppearance") then
            DR.items[#DR.items + 1] = {d = d, k = "sa", c0 = d:GetAttribute("AUC0") or d.Color, r = dist}
          elseif d:IsA("Shirt") or d:IsA("Pants") then
            DR.items[#DR.items + 1] = {d = d, k = "cloth", c0 = d.Color3, r = dist, tmpl = d:GetAttribute("AUT0") or (d:IsA("Shirt") and d.ShirtTemplate or d.PantsTemplate)}
          elseif d:IsA("ParticleEmitter") then
            DR.items[#DR.items + 1] = {d = d, k = "pe", c0 = d.Color, r = dist}
          elseif d:IsA("Light") then
            DR.items[#DR.items + 1] = {d = d, k = "light", c0 = d.Color, r = dist}
          elseif d:IsA("SurfaceGui") then
            DR.items[#DR.items + 1] = {d = d, k = "gui", r = dist}
          end
        end
      end
    end
  end
  table.sort(DR.items, function(a, b) return a.r < b.r end)
  DR.state = {}
  DR.prepped = true
  return #DR.items
end
local SKIN_HEAD = C(234, 190, 160)
local WARM = {[M.Limestone] = M.Concrete, [M.Sandstone] = M.Concrete, [M.Brick] = M.Slate, [M.ClayRoofTiles] = M.Slate, [M.Grass] = M.Concrete, [M.LeafyGrass] = M.Concrete}
local function greyItem(it, w)
  local d = it.d
  if not d.Parent then return end
  if w > 0 and not d:GetAttribute("AUC0") and it.c0 then pcall(function() d:SetAttribute("AUC0", it.c0) end) end
  if w > 0 and (it.tex or it.tmpl) and not d:GetAttribute("AUT0") then d:SetAttribute("AUT0", it.tex or it.tmpl) end
  if it.k == "part" then
    d.Color = it.c0:Lerp(it.cg, w)
    if it.tex and it.tex ~= "" then d.TextureID = (w > 0.5) and "" or it.tex end
    -- warm-textured materials read beige even when grey: swap to a neutral stone while drained
    local m0 = d:GetAttribute("AUM0")
    if w > 0.5 and WARM[d.Material] then d:SetAttribute("AUM0", d.Material.Name); d.Material = WARM[d.Material]
    elseif w <= 0.5 and m0 then d.Material = Enum.Material[m0]; d:SetAttribute("AUM0", nil) end
  elseif it.k == "tex" then
    local g = K.grey(it.c0, 0.25)
    d.Color3 = it.c0:Lerp(g, w); d.Transparency = (d:IsA("Texture") and w > 0) and 0.35 * w or d.Transparency
  elseif it.k == "sa" then
    local host = it.host or d.Parent
    if host and host:IsA("BasePart") and host.Name == "Head" then
      -- cancel the skin hue: tint = grey / skin per channel (normalised)
      local sk = SKIN_HEAD; local y = lum(sk)
      local t = Color3.new(y / sk.R, y / sk.G, y / sk.B); local mx = math.max(t.R, t.G, t.B); t = Color3.new(t.R / mx, t.G / mx, t.B / mx)
      d.Color = it.c0:Lerp(t, w)
    elseif host then
      it.host = host
      local held = host:FindFirstChild("AUHeldSA")
      if w > 0.5 then
        if not held then held = Instance.new("Folder"); held.Name = "AUHeldSA"; held.Parent = host end
        d.Parent = held
      else d.Parent = host end
    end
  elseif it.k == "cloth" then
    if d:IsA("Shirt") then d.ShirtTemplate = (w > 0.5) and "" or it.tmpl else d.PantsTemplate = (w > 0.5) and "" or it.tmpl end
  elseif it.k == "pe" then
    local kp = it.c0.Keypoints; local out = {}
    for i, k in ipairs(kp) do out[i] = CK(k.Time, k.Value:Lerp(K.grey(k.Value, 0.3), w)) end
    d.Color = CS(out)
  elseif it.k == "light" then
    d.Color = it.c0:Lerp(C(255, 255, 255), w)
  elseif it.k == "gui" then
    for _, f in ipairs(d:GetDescendants()) do
      if f:IsA("Frame") then
        local c0 = f:GetAttribute("C0") or f.BackgroundColor3; f:SetAttribute("C0", c0); f.BackgroundColor3 = c0:Lerp(K.grey(c0, 0.2), w)
      end
    end
  end
end
-- r = wavefront radius from the stone (studs); band = feather width
function X.drainAt(r, band)
  if not DR.prepped then return end
  band = band or 6
  for _, it in ipairs(DR.items) do
    local w = clamp((r - it.r) / band, 0, 1)
    if DR.state[it] ~= w then DR.state[it] = w; greyItem(it, w) end
  end
end
-- the terrain and the water go grey with the world
function X.drainTerrain(w)
  local T = workspace.Terrain
  DR.water = DR.water or T.WaterColor
  T.WaterColor = DR.water:Lerp(C(150, 150, 154), w)
  DR.terr = DR.terr or {}
  for _, m in ipairs({M.Grass, M.LeafyGrass, M.Cobblestone, M.Ground, M.Mud, M.Rock}) do
    local c0 = DR.terr[m] or T:GetMaterialColor(m); DR.terr[m] = c0
    T:SetMaterialColor(m, c0:Lerp(K.grey(c0, 0.3), w))
  end
end

-- one-way grey for a subtree (the staged principals after the drain); keep(d) -> true leaves d in colour
-- the staged principals go a DARKER grey than the world (no lift, x0.74): pale faces and clothes read as grey, not as white blobs
local function dgrey(c, f) local g = K.grey(c, 0); f = f or 0.86; return Color3.new(0.1 + g.R * f, 0.1 + g.G * f, 0.1 + g.B * f * 1.01) end
function X.greyNow(root, keep)
  local saved = DR.items; local savedP = DR.prepped; local savedS = DR.state
  DR.items = {}
  for _, d in ipairs(root:GetDescendants()) do
    if not (keep and keep(d)) and not d:GetAttribute("KeepColour") then
      if d:IsA("BasePart") then table.insert(DR.items, {d = d, k = "part", c0 = d.Color, cg = dgrey(d.Color), r = 0, tex = d:IsA("MeshPart") and d.TextureID or nil})
      elseif d:IsA("Texture") or d:IsA("Decal") then table.insert(DR.items, {d = d, k = "tex", c0 = d.Color3, r = 0})
      elseif d:IsA("SurfaceAppearance") then table.insert(DR.items, {d = d, k = "sa", c0 = d.Color, r = 0})
      elseif d:IsA("Shirt") or d:IsA("Pants") then table.insert(DR.items, {d = d, k = "cloth", c0 = d.Color3, r = 0, tmpl = d:IsA("Shirt") and d.ShirtTemplate or d.PantsTemplate})
      elseif d:IsA("SurfaceGui") then table.insert(DR.items, {d = d, k = "gui", r = 0}) end
    end
  end
  for _, it in ipairs(DR.items) do
    if it.k == "gui" then
      for _, f in ipairs(it.d:GetDescendants()) do if f:IsA("Frame") and not f:GetAttribute("KeepColour") and not (f.Name == "Ink" or f:IsDescendantOf(it.d:FindFirstChild("Ink", true) or f)) then f.BackgroundColor3 = K.grey(f.BackgroundColor3, 0.2) end end
    else
      local d = it.d
      if it.k == "part" then
        d.Color = it.cg
        if d.Name == "Head" and it.tex and it.tex ~= "" then
          -- keep the face texture (its eyes and mouth) and grey it with a translucent grey fill (a Highlight): the face still reads
          local hl = d:FindFirstChild("AUGreyFace") or Instance.new("Highlight")
          hl.Name = "AUGreyFace"; hl.Adornee = d; hl.FillColor = Color3.fromRGB(128, 128, 134); hl.FillTransparency = 0.5; hl.OutlineTransparency = 1
          hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = d
        elseif it.tex and it.tex ~= "" then d.TextureID = "" end
      elseif it.k == "tex" then d.Color3 = dgrey(it.c0, 0.8)
      elseif it.k == "sa" then
        if d.Parent and d.Parent.Name == "Head" then local sk = SKIN_HEAD; local y = lum(sk); local t = Color3.new(y / sk.R, y / sk.G, y / sk.B); local mx = math.max(t.R, t.G, t.B) / 0.85; d.Color = Color3.new(t.R / mx, t.G / mx, t.B / mx)
        else d:Destroy() end
      elseif it.k == "cloth" then if d:IsA("Shirt") then d.ShirtTemplate = "" else d.PantsTemplate = "" end end
    end
  end
  DR.items = saved; DR.prepped = savedP; DR.state = savedS
end

-- ===================== kid auras and the spark fountain =====================
function X.glowBall(par, name, col, size)
  local g = part(par, name, V3(size, size, size), CF(0, -500, 0), col, M.Neon, Enum.PartType.Ball); g.Transparency = 0.75; g.CastShadow = false
  K.plight(g, col, 2, size * 3, false)
  return g
end
function X.motes(par, col, rate, size)
  local p = invis(par, "Motes", CF(0, -500, 0), V3(2, 2, 2))
  emitter(p, "M", {tex = spr("star"), rate = rate or 12, col = col, le = 1, li = 0, size = NS({NK(0, size or 0.3), NK(1, 0)}), l0 = 1, l1 = 2, v0 = 0.5, v1 = 1.5, spread = 180, acc = V3(0, 1, 0), a0 = 0.1, a1 = 0.4, shape = Enum.ParticleEmitterShape.Sphere})
  return p
end
function X.sparks(par, name)
  local p = invis(par, name or "Sparks", CF(0, -500, 0), V3(0.6, 0.6, 0.6))
  local e = emitter(p, "S", {tex = spr("spark"), rate = 0, col = CS(C(255, 240, 180), C(255, 140, 40)), le = 1, li = 0, size = NS({NK(0, 0.35), NK(1, 0.05)}), l0 = 0.6, l1 = 1.1, v0 = 14, v1 = 22, spread = 18,
    acc = V3(0, -30, 0), a0 = 0, a1 = 0.2, rs0 = 0, rs1 = 0})
  e.Squash = NS(-1.2); e.Orientation = Enum.ParticleOrientation.VelocityParallel
  return p, e
end

-- ===== pigeons =====
local GREY, GREY2, NECK = C(246, 246, 250), C(232, 232, 238), C(236, 236, 244)   -- white doves
local TIPROT = {[1] = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, -1, 0), Vector3.new(0, 0, 1)), [-1] = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 1, 0), Vector3.new(0, 0, 1))}
function X.bird(par, s)
  s = s or 1
  local b = K.model("Dove", par)
  local body = K.ell(b, "Body", V3(0.9, 0.85, 1.6) * s, CF(), GREY, M.SmoothPlastic)
  local breast = K.ell(b, "Breast", V3(0.8, 0.8, 0.9) * s, CF(), C(250, 250, 252), M.SmoothPlastic)
  local neck = K.ell(b, "Neck", V3(0.55, 0.6, 0.55) * s, CF(), NECK, M.SmoothPlastic)
  local head = K.ell(b, "Head", V3(0.46, 0.46, 0.52) * s, CF(), GREY2, M.SmoothPlastic)
  local beak = part(b, "Beak", V3(0.12, 0.1, 0.28) * s, CF(), C(230, 150, 120), M.SmoothPlastic)
  local tail = part(b, "Tail", V3(0.7, 0.08, 0.8) * s, CF(), GREY2, M.SmoothPlastic)
  local parts = {Body = body, Breast = breast, Neck = neck, Head = head, Beak = beak, Tail = tail}
  for _, sd in ipairs({"L", "R"}) do
    parts["Wing" .. sd] = K.ell(b, "Wing" .. sd, V3(1.3, 0.1, 0.72) * s, CF(), GREY, M.SmoothPlastic)
    parts["Bar" .. sd] = part(b, "Bar" .. sd, V3(0.9, 0.11, 0.08) * s, CF(), C(226, 226, 232), M.SmoothPlastic)
    -- primaries: a tapered wedge, pointed at the tip, swept trailing edge
    parts["Tip" .. sd] = K.wedge(b, "Tip" .. sd, V3(0.07, 0.8, 1.55) * s, CF(), C(220, 220, 228), M.SmoothPlastic)
  end
  for _, p in pairs(parts) do p.CastShadow = true end
  return {m = b, p = parts, s = s}
end
-- pose a pigeon: cf = body (looking along -Z), flap = wing angle (radians, + = up), fold 0..1 (1 = wings folded, on the ground)
function X.birdPose(q, cf, flap, fold)
  local p, s = q.p, q.s
  fold = fold or 0
  p.Body.CFrame = cf
  p.Breast.CFrame = cf * CF(0, -0.1 * s, -0.45 * s)
  p.Neck.CFrame = cf * CF(0, 0.3 * s, -0.7 * s) * ANG(rad(-20), 0, 0)
  p.Head.CFrame = cf * CF(0, 0.55 * s, -0.92 * s)
  p.Beak.CFrame = cf * CF(0, 0.5 * s, -1.25 * s)
  p.Tail.CFrame = cf * CF(0, 0.05 * s, 1.1 * s) * ANG(rad(-8), 0, 0)
  for _, sd in ipairs({-1, 1}) do
    local n = sd < 0 and "L" or "R"
    local sh = cf * CF(sd * 0.35 * s, 0.25 * s, -0.1 * s)
    if fold > 0.5 then
      p["Wing" .. n].CFrame = cf * CF(sd * 0.45 * s, 0.12 * s, 0.25 * s) * ANG(0, sd * rad(-80), 0) * ANG(0, 0, sd * rad(70))
      p["Bar" .. n].CFrame = cf * CF(sd * 0.47 * s, 0.1 * s, 0.3 * s) * ANG(0, sd * rad(-80), 0) * ANG(0, 0, sd * rad(70))
      p["Tip" .. n].CFrame = cf * CF(sd * 0.42 * s, 0.05 * s, 0.85 * s) * ANG(0, sd * rad(-85), 0) * ANG(0, 0, sd * rad(70)) * TIPROT[sd]
    else
      local w1 = sh * ANG(0, 0, sd * flap) * CF(sd * 0.6 * s, 0, 0)
      p["Wing" .. n].CFrame = w1
      p["Bar" .. n].CFrame = w1 * CF(sd * 0.05 * s, 0.01 * s, 0.12 * s)
      -- primaries: long, narrow, swept back
      p["Tip" .. n].CFrame = w1 * CF(sd * 0.55 * s, 0, 0) * ANG(0, 0, -sd * flap * 0.25) * ANG(0, sd * rad(-10), 0) * CF(sd * 0.75 * s, 0, 0.02 * s) * TIPROT[sd]
    end
  end
end

return X
