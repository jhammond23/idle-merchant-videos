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
-- ===== procedural sprites: EditableImages drawn at runtime (nothing uploaded). Assigned via TextureContent =====
_G.AUSPR = _G.AUSPR or {}
local function noise2(x, y) return math.noise(x, y, 0.37) end
local SPRITE = {
  -- beams map the texture's U along their length and V across their width: the falloff is across V
  col = {32, 128, function(u, v) local d = math.abs(v - 0.5) * 2; return math.clamp(1 - d, 0, 1) ^ 1.8 end},
  dot = {64, 64, function(u, v) local d = math.sqrt((u - 0.5) ^ 2 + (v - 0.5) ^ 2) * 2; return math.clamp(1 - d, 0, 1) ^ 2 end},
  star = {128, 128, function(u, v)
    local x, y = (u - 0.5) * 2, (v - 0.5) * 2; local r = math.sqrt(x * x + y * y)
    local core = math.clamp(1 - r / 0.16, 0, 1) ^ 1.5
    local halo = math.clamp(1 - r, 0, 1) ^ 3 * 0.45
    local rayX = math.clamp(1 - math.abs(y) / 0.045, 0, 1) * math.clamp(1 - math.abs(x), 0, 1) ^ 1.6
    local rayY = math.clamp(1 - math.abs(x) / 0.045, 0, 1) * math.clamp(1 - math.abs(y), 0, 1) ^ 1.6
    return math.clamp(core + halo + rayX + rayY, 0, 1) end},
  wisp = {128, 128, function(u, v)
    local x, y = (u - 0.5) * 2, (v - 0.5) * 2; local r = math.sqrt(x * x + y * y)
    local n = 0.5 + 0.35 * noise2(u * 4, v * 4) + 0.2 * noise2(u * 9 + 3, v * 9 + 1)
    return math.clamp((1 - r) ^ 1.6 * n * 1.4, 0, 1) end},
  ring = {128, 128, function(u, v)
    local r = math.sqrt((u - 0.5) ^ 2 + (v - 0.5) ^ 2) * 2
    return math.clamp(1 - math.abs(r - 0.85) / 0.12, 0, 1) ^ 1.5 end},
}
function X.sprite(kind)
  local c = _G.AUSPR[kind]; if c then return c end
  local spec = SPRITE[kind]; if not spec then return nil end
  local Wd, Ht, fn = spec[1], spec[2], spec[3]
  local ok, img = pcall(function() return game:GetService("AssetService"):CreateEditableImage({Size = Vector2.new(Wd, Ht)}) end)
  if not ok or not img then return nil end
  local b = buffer.create(Wd * Ht * 4)
  for y = 0, Ht - 1 do for x = 0, Wd - 1 do
    local a = fn((x + 0.5) / Wd, (y + 0.5) / Ht)
    local i = (y * Wd + x) * 4
    buffer.writeu8(b, i, 255); buffer.writeu8(b, i + 1, 255); buffer.writeu8(b, i + 2, 255); buffer.writeu8(b, i + 3, math.clamp(math.floor(a * 255 + 0.5), 0, 255))
  end end
  img:WritePixelsBuffer(Vector2.zero, Vector2.new(Wd, Ht), b)
  c = Content.fromObject(img); _G.AUSPR[kind] = c
  return c
end
-- put a procedural sprite on an emitter / beam / trail (falls back to the built-in texture if EditableImages are unavailable)
function X.use(inst, kind)
  return inst          -- kept for later: EditableImage sprites render as untextured bands on Beams, so the built-in textures are used
end
-- aura palette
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
  for k, w in ipairs({{13, 0.8, 0.5}, {7.5, 0.6, 0.7}, {3.4, 0.25, 0.9}, {1.2, 0.05, 1}}) do
    local b = Instance.new("Beam"); b.Name = "Body" .. k; b.Attachment0 = h.a0; b.Attachment1 = h.a1
    b.Width0 = w[1]; b.Width1 = w[1] * 0.6; b.FaceCamera = true; b.LightEmission = w[3]; b.LightInfluence = 0; b.Segments = 48
    b.Texture = ""; b.Color = GOLDSEQ; b.Transparency = NS({NK(0, 1), NK(0.04, w[2]), NK(0.9, w[2] + (1 - w[2]) * 0.3), NK(1, 1)}); b.Parent = anchor
    h.beams[#h.beams + 1] = {b = b, t = w[2], k = k}
  end
  for i = 1, NSEG do
    -- light ribbons rising up the spine and gold-leaf flecks
    local p = invis(F, "Seg" .. i, CF(0, -500, 0), V3(2.4, 3.5, 2.4))
    local e = emitter(p, "Ribbon", {tex = spr("wisp"), rate = 35, col = CS(C(255, 176, 36), C(255, 214, 110)), le = 0.55, li = 0, size = NS({NK(0, 2.2), NK(0.4, 3.6), NK(1, 0)}),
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
  h.lightP.CFrame = CF(p0 + V3(0, 8, 0)); h.light.Brightness = 2.5 * bright; h.light.Range = 60
end

-- ===================== the hero's aura: STARFALL =====================
-- eyes: two Neon spheres + PointLights on his FaceHead; smoke ribbons (Beams to trailing attachments); wisps
X.EYE = {x = 0.152, y = 0.082, z = 0.445, d = 0.16}    -- FaceHead-local fractions of its size (tuned on camera)
function X.eyes(m)
  local fh = m:FindFirstChild("FaceHead"); if not fh then return nil end
  local old = m:FindFirstChild("AuraEyes"); if old then old:Destroy() end
  local F = Instance.new("Folder"); F.Name = "AuraEyes"; F.Parent = m
  local h = {F = F, eyes = {}, fh = fh, on = 0}
  local s = fh.Size
  for k, sx in ipairs({1, -1}) do
    local e = part(F, "Eye" .. k, V3(X.EYE.d, X.EYE.d, X.EYE.d), fh.CFrame, X.SILVER, M.Neon, Enum.PartType.Ball); e.CastShadow = false; e.Transparency = 1
    local off = CF(sx * s.X * X.EYE.x, s.Y * X.EYE.y, -s.Z * X.EYE.z)
    e.CFrame = fh.CFrame * off
    e.Anchored = true
    local pl = K.plight(e, C(200, 220, 255), 0, 5, false)
    local a0 = Instance.new("Attachment"); a0.Name = "A0"; a0.Parent = e
    local tail = invis(F, "Tail" .. k, e.CFrame); tail.Anchored = true
    local a1 = Instance.new("Attachment"); a1.Name = "A1"; a1.Parent = tail
    local beams = {}
    -- the smoke ribbon: a thin bright line and a widening smoky sheath (tiled smoke, drifting), plus a particle stream of silver smoke
    -- (1) a thin bright core, (2) an additive silver smoke sheath, (3) a non-additive pale blue-indigo veil so the ribbon still reads against the pale sky band
    for j, spec in ipairs({{0.06, 0.02, 0.3, "", Enum.TextureMode.Stretch, 1}, {0.16, 0.95, 0.5, K.SPR.smoke, Enum.TextureMode.Wrap, 1}, {0.2, 0.9, 0.45, "", Enum.TextureMode.Stretch, 0.25}}) do
      local b = Instance.new("Beam"); b.Name = "Smoke" .. j; b.Attachment0 = a0; b.Attachment1 = a1
      b.Width0 = spec[1]; b.Width1 = spec[2]; b.FaceCamera = true; b.LightEmission = spec[6]; b.LightInfluence = 0; b.Segments = 24
      b.Texture = spec[4]; b.TextureMode = spec[5]; b.TextureSpeed = 0.35; b.TextureLength = 1.4
      b.Color = (spec[6] < 1) and CS({CK(0, C(196, 208, 255)), CK(0.5, C(150, 166, 250)), CK(1, C(104, 112, 214))}) or CS({CK(0, X.SILVER), CK(0.6, C(206, 216, 255)), CK(1, X.PALEBLUE)})
      b.Transparency = NS({NK(0, 1), NK(1, 1)}); b.Parent = e
      X.use(b, j == 1 and "col" or "wisp")
      beams[j] = {b = b, w = spec[1], w1 = spec[2], t0 = spec[3], t1 = (j == 1) and 0.7 or ((j == 3) and 0.9 or 0.85)}
    end
    local stream = emitter(e, "Stream", {tex = K.SPR.smoke, rate = 0, col = CS(X.SILVER, X.PALEBLUE), le = 1, li = 0, size = NS({NK(0, 0.1), NK(0.5, 0.42), NK(1, 0.7)}), l0 = 0.9, l1 = 1.3, v0 = 1.2, v1 = 1.8,
      dir = Enum.NormalId.Back, spread = 30, acc = V3(0, 1.4, 0), drag = 1.2, a0 = 0.35, a1 = 0.75, rs0 = -30, rs1 = 30})
    X.use(stream, "wisp")
    local wisp = emitter(e, "Wisp", {tex = K.SPR.smoke, rate = 0, col = CS(X.SILVER, X.PALEBLUE), le = 1, li = 0, size = NS({NK(0, 0.12), NK(0.4, 0.45), NK(1, 0)}), l0 = 0.8, l1 = 1.2, v0 = 0.4, v1 = 0.4,
      spread = 50, acc = V3(0, 0.6, 0), drag = 2, a0 = 0.45, a1 = 0.8, rs0 = -40, rs1 = 40})
    X.use(wisp, "wisp")
    h.eyes[k] = {p = e, light = pl, tail = tail, beams = beams, wisp = wisp, stream = stream, sx = sx, off = off}
  end
  return h
end
-- on: 0..1 (with the size overshoot as it switches on); trail = {len, drift (Vector3 world), curl, life}; speed: emitter time scale
function X.eyesSet(h, on, o)
  if not h then return end
  o = o or {}
  local over = ((on > 0 and on < 1) and (0.22 - 0.06 * on) or 0.16) * 0.45
  local fh = h.fh
  for k, e in ipairs(h.eyes) do
    e.p.CFrame = fh.CFrame * e.off
    e.p.Transparency = 1 - on
    e.p.Size = V3(over, over, over) * (o.scale or 1)
    e.light.Brightness = 0.9 * on; e.light.Range = 4
    e.wisp.Rate = 12 * on * (o.wisp or 1); e.wisp.TimeScale = o.ts or 1
    -- the smoke ribbon: from the eye, back past his ear, curling (o.len studs long), drifting with o.drift
    local len = (o.len or 2.6) * on
    local back = -fh.CFrame.LookVector
    local up = fh.CFrame.UpVector
    local side = fh.CFrame.RightVector * e.sx
    local tailP = e.p.Position + back * len * 0.75 + side * len * 0.42 + up * len * 0.22 + (o.drift or V3())
    e.tail.CFrame = CF(tailP)
    for _, bb in ipairs(e.beams) do
      bb.b.Width0 = bb.w * (o.wscale or 1); bb.b.Width1 = (bb.w1 or bb.w * 0.2) * (o.wscale or 1)
      bb.b.CurveSize0 = (o.curl or 0.6) * len * 0.12 * (k == 1 and 1 or -1); bb.b.CurveSize1 = -(o.curl or 0.6) * len * 0.1 * (k == 1 and 1 or -1)
      bb.b.Transparency = NS({NK(0, 1 - (1 - bb.t0) * on), NK(0.5, 1 - (1 - (bb.t0 + bb.t1) / 2) * on), NK(1, 1)})
      bb.b.Enabled = on > 0.01 and len > 0.05
    end
    e.stream.Rate = 40 * on * (o.stream or 1); e.stream.TimeScale = o.ts or 1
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
  l.Brightness = 2.2 * a
end

-- the starfall: an anchored plate 28 studs above him (follows his X/Z), emitting down; S1 small stars, S2 star dust, S3 big slow stars
function X.starfall(par)
  local p = invis(par, "StarPlate", CF(0, -500, 0), V3(1, 1, 1))
  local h = {p = p}
  local down = Enum.NormalId.Bottom
  h.s1 = emitter(p, "S1", {tex = spr("star"), rate = 0, col = CS(X.SILVER, C(225, 232, 255)), le = 1, li = 0, size = NS({NK(0, 0.35), NK(0.5, 0.45), NK(1, 0.25)}), l0 = 5, l1 = 7, v0 = 4, v1 = 6, dir = down, spread = 4,
    shape = Enum.ParticleEmitterShape.Disc, style = Enum.ParticleEmitterShapeStyle.Volume, rs0 = -40, rs1 = 40})
  h.s1.Transparency = NS({NK(0, 1), NK(0.06, 0.05), NK(0.3, 0.3), NK(0.45, 0.0), NK(0.7, 0.35), NK(0.85, 0.05), NK(1, 1)})
  h.s1.Brightness = 4
  h.s2 = emitter(p, "S2", {tex = spr("dot"), rate = 0, col = C(170, 186, 255), le = 0.8, li = 0, size = NS({NK(0, 0.1), NK(1, 0.08)}), l0 = 6, l1 = 6, v0 = 3, v1 = 3, dir = down, spread = 6,
    shape = Enum.ParticleEmitterShape.Disc, a0 = 0.3, a1 = 0.4})
  h.s3 = emitter(p, "S3", {tex = spr("star"), rate = 0, col = CS(C(240, 244, 255), C(200, 214, 255)), le = 1, li = 0, size = NS({NK(0, 1.0), NK(0.5, 1.3), NK(1, 0.9)}), l0 = 7, l1 = 7, v0 = 3.5, v1 = 3.5, dir = down, spread = 3,
    shape = Enum.ParticleEmitterShape.Disc, a0 = 0.05, a1 = 0.2, rs0 = -15, rs1 = 15})
  h.s3.Squash = NS(0.6); h.s3.Brightness = 3
  X.use(h.s1, "star"); X.use(h.s2, "dot"); X.use(h.s3, "star")
  for _, e in ipairs({h.s1, h.s2, h.s3}) do e.LightInfluence = 0 end
  return h
end
function X.starfallSet(h, centre, a, o)
  o = o or {}
  h.p.CFrame = CF(centre + V3(0, o.height or 28, 0))
  h.p.Size = V3(1, 1, 1) * 2 * (o.radius or 9)
  h.s1.Rate = 45 * a * (o.mult or 1); h.s2.Rate = 90 * a; h.s3.Rate = 3 * a * (o.mult or 1)
  for _, e in ipairs({h.s1, h.s2, h.s3}) do e.TimeScale = o.ts or 1 end
end
-- the one gold star (a scripted part): a warm Neon sphere with a star glint and a warm light
function X.goldStar(par)
  local g = part(par, "GoldStar", V3(0.42, 0.42, 0.42), CF(0, -500, 0), X.GOLD, M.Neon, Enum.PartType.Ball); g.CastShadow = false
  K.plight(g, C(255, 200, 110), 1.4, 6, false)
  local e = emitter(g, "Glint", {tex = spr("star"), rate = 6, col = C(255, 196, 100), le = 1, li = 0, size = NS({NK(0, 1.3), NK(0.5, 1.6), NK(1, 1.2)}), l0 = 0.6, l1 = 0.6, v0 = 0, v1 = 0, a0 = 0.15, a1 = 0.3, rs0 = -10, rs1 = 10})
  e.LockedToPart = true; X.use(e, "star")
  return g
end

-- the patch of night: a flat disc of deep indigo (feathered edge, twinkles, edge wisps) under him
function X.pool(par)
  local P = K.model("NightPool", par)
  local d = part(P, "Disc", V3(0.04, 14, 14), CF(0, -500, 0), C(16, 14, 48), M.SmoothPlastic, CYLT); d.CastShadow = false; d.Transparency = 1
  local top = part(P, "Face", V3(14, 0.02, 14), CF(0, -500, 0), C(255, 255, 255)); top.Transparency = 1; top.CastShadow = false
  local g = Instance.new("SurfaceGui"); g.Name = "Night"; g.Face = Enum.NormalId.Top; g.LightInfluence = 0; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 24; g.Brightness = 1.0; g.Parent = top
  -- concentric discs: a deep core, lighter indigo rings, a soft silver rim, feathered by rising transparency
  -- a smooth radial gradient: many thin concentric discs, the outer ones lighter and more transparent (a feathered edge)
  local layers = {}
  for i = 0, 13 do
    local u = i / 13                                     -- 0 = the rim, 1 = the centre
    local sz = 1.0 - 0.92 * u
    local col = C(66, 70, 150):Lerp(C(14, 14, 44), math.clamp(u * 1.4, 0, 1))
    local tr = (i == 0) and 0.72 or ((i == 1) and 0.55 or ((i == 2) and 0.35 or 0))
    layers[#layers + 1] = {sz, col, tr}
  end
  for i, L in ipairs(layers) do
    local f = Instance.new("Frame"); f.Name = "L" .. i; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(0.5, 0.5); f.Size = UDim2.fromScale(L[1], L[1])
    f.BackgroundColor3 = L[2]; f.BackgroundTransparency = L[3]; f.BorderSizePixel = 0; f.Parent = g
    local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0.5, 0); u.Parent = f
  end
  local rim = Instance.new("Frame"); rim.Name = "Rim"; rim.AnchorPoint = Vector2.new(0.5, 0.5); rim.Position = UDim2.fromScale(0.5, 0.5); rim.Size = UDim2.fromScale(0.97, 0.97); rim.BackgroundTransparency = 1; rim.Parent = g
  local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0.5, 0); rc.Parent = rim
  local st = Instance.new("UIStroke"); st.Color = C(190, 206, 255); st.Thickness = 3; st.Transparency = 0.45; st.Parent = rim
  -- a few faint painted stars, small (the twinkle particles carry the sparkle)
  local rng = Random.new(11)
  for k = 1, 22 do
    local a = rng:NextNumber(0, 2 * pi); local r = math.sqrt(rng:NextNumber()) * 0.38
    local st = Instance.new("Frame"); st.Name = "Pt"; st.AnchorPoint = Vector2.new(0.5, 0.5); st.Position = UDim2.fromScale(0.5 + cos(a) * r, 0.5 + sin(a) * r)
    local z = rng:NextNumber(0.003, 0.006); st.Size = UDim2.fromScale(z, z); st.Rotation = 45; st.BackgroundColor3 = C(200, 210, 255); st.BackgroundTransparency = rng:NextNumber(0.3, 0.6); st.BorderSizePixel = 0; st.Parent = g
  end
  -- twinkles and edge wisps
  local tw = emitter(top, "Twinkle", {tex = spr("star"), rate = 25, col = X.SILVER, le = 1, li = 0, size = NS({NK(0, 0), NK(0.5, 0.3), NK(1, 0)}), l0 = 0.6, l1 = 1.2, v0 = 0, v1 = 0,
    shape = Enum.ParticleEmitterShape.Box, a0 = 0, a1 = 0.1, lock = true})
  X.use(tw, "star")
  local wi = emitter(top, "EdgeWisp", {tex = spr("wisp"), rate = 20, col = CS(C(40, 40, 120), C(90, 100, 200)), le = 0.6, li = 0, size = NS({NK(0, 0.6), NK(1, 1.6)}), l0 = 1.2, l1 = 1.8, v0 = 0.3, v1 = 0.6,
    shape = Enum.ParticleEmitterShape.Cylinder, style = Enum.ParticleEmitterShapeStyle.Surface, a0 = 0.6, a1 = 0.8, acc = V3(0, 0.25, 0)})
  return {P = P, d = d, top = top, g = g, tw = tw, wi = wi}
end
function X.poolSet(h, centre, r)
  local R = math.max(r, 0.01)
  h.top.Size = V3(2 * R, 0.02, 2 * R)
  h.top.CFrame = CF(centre.X, (centre.Y or 0) + 0.62, centre.Z)
  h.g.Enabled = r > 0.05
  h.tw.Rate = 25 * clamp(r / 7, 0, 1) * (r > 0.05 and 1 or 0)
  h.wi.Rate = 20 * clamp(r / 7, 0, 1) * (r > 0.05 and 1 or 0)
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
function X.pebblesSet(h, u, tm, avoid)
  for _, q in ipairs(h.list) do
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
function X.skyDome(par)
  local F = K.model("SkyDome", par)
  local R = 300
  local rings = {}
  local n = 72
  local e = 90
  while e > -4 do
    local step = (e > 84) and 6 or ((e > 60) and 2 or 1.25)
    local e0, e1 = e, e - step
    local re = (rad(e0) + rad(e1)) / 2
    local RR = R - 4 * (e / 90)            -- upper (darker) rings sit slightly in front, so lower ring corners never peek through
    local r = RR * cos(re); local y = RR * sin(re)
    local seg = {}
    local cnt = math.max(16, math.floor(n * cos(re) + 0.5))
    for k = 0, cnt - 1 do
      local a = (k + 0.5) / cnt * 2 * pi
      local w = 2 * pi * RR * cos(rad(e1)) / cnt + 2.5     -- as wide as the ring's lower (wider) edge, plus overlap
      local hgt = R * rad(step) + 2.0
      local p = O + V3(cos(a) * r, y, sin(a) * r)
      local pc = part(F, "Sky", V3(w, hgt, 1), CFrame.lookAt(p, O), C(4, 4, 12), M.Neon)
      pc.CastShadow = false; pc.Transparency = 1
      seg[#seg + 1] = pc
    end
    rings[#rings + 1] = {e = (e0 + e1) / 2, parts = seg}
    e = e1
    if #rings % 8 == 0 then task.wait() end
  end
  -- a solid cap over the zenith
  local cap = part(F, "Sky", V3(1, 2 * R * cos(rad(82)) + 6, 2 * R * cos(rad(82)) + 6), CF(O + V3(0, (R - 4) * sin(rad(86)), 0)) * ANG(0, 0, rad(90)), C(4, 4, 12), M.Neon, CYLT)
  cap.CastShadow = false; cap.Transparency = 1
  table.insert(rings, 1, {e = 89, parts = {cap}})
  local stars = {}
  for k, sp in ipairs({{40, 70}, {160, 58}, {280, 64}}) do
    local a, el = rad(sp[1]), rad(sp[2])
    local p = O + V3(cos(a) * cos(el), sin(el), sin(a) * cos(el)) * (R - 5)
    local st = part(F, "FixedStar", V3(1.6, 1.6, 1.6), CF(p), C(235, 240, 255), M.Neon, Enum.PartType.Ball); st.Transparency = 1; st.CastShadow = false
    stars[k] = st
  end
  return {F = F, rings = rings, stars = stars}
end
X.PALESKY = C(132, 136, 150)
X.BLACKSKY = C(9, 10, 30)
-- show: 0..1 (the pale neutral sky fades in with the drain); cover: 0..1 (the black pours from the zenith down to 'edge' degrees)
function X.skySet(h, cover, edge, show)
  edge = edge or 42
  show = show or 1
  local soft = 20
  local front = 90 - (90 - edge) * clamp(cover, 0, 1)
  for _, rg in ipairs(h.rings) do
    local a = (cover > 0) and clamp((rg.e - (front - soft)) / soft, 0, 1) or 0
    a = a * a * (3 - 2 * a)
    -- below the band the sky is a pale bright grey; a little warmer white right at the horizon
    local pale = X.PALESKY:Lerp(C(150, 150, 156), clamp((20 - rg.e) / 20, 0, 1))
    local col = pale:Lerp(X.BLACKSKY, a)
    local tr = 1 - show
    for _, p in ipairs(rg.parts) do p.Color = col; p.Transparency = tr end
  end
  for _, st in ipairs(h.stars) do st.Transparency = 1 - 0.8 * clamp((cover - 0.6) / 0.4, 0, 1) * show end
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
local function greyItem(it, w)
  local d = it.d
  if not d.Parent then return end
  if w > 0 and not d:GetAttribute("AUC0") and it.c0 then pcall(function() d:SetAttribute("AUC0", it.c0) end) end
  if w > 0 and (it.tex or it.tmpl) and not d:GetAttribute("AUT0") then d:SetAttribute("AUT0", it.tex or it.tmpl) end
  if it.k == "part" then
    d.Color = it.c0:Lerp(it.cg, w)
    if it.tex and it.tex ~= "" then d.TextureID = (w > 0.5) and "" or it.tex end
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
  DR.terr = DR.terr or {}
  for _, m in ipairs({M.Grass, M.LeafyGrass, M.Cobblestone, M.Ground, M.Mud, M.Rock}) do
    local c0 = DR.terr[m] or T:GetMaterialColor(m); DR.terr[m] = c0
    T:SetMaterialColor(m, c0:Lerp(K.grey(c0, 0.3), w))
  end
end

-- one-way grey for a subtree (the staged principals after the drain); keep(d) -> true leaves d in colour
function X.greyNow(root, keep)
  local saved = DR.items; local savedP = DR.prepped; local savedS = DR.state
  DR.items = {}
  for _, d in ipairs(root:GetDescendants()) do
    if not (keep and keep(d)) and not d:GetAttribute("KeepColour") then
      if d:IsA("BasePart") then table.insert(DR.items, {d = d, k = "part", c0 = d.Color, cg = K.grey(d.Color, 0.16), r = 0, tex = d:IsA("MeshPart") and d.TextureID or nil})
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
      if it.k == "part" then d.Color = it.cg; if it.tex and it.tex ~= "" then d.TextureID = "" end
      elseif it.k == "tex" then d.Color3 = K.grey(it.c0, 0.25)
      elseif it.k == "sa" then
        if d.Parent and d.Parent.Name == "Head" then local sk = SKIN_HEAD; local y = lum(sk); local t = Color3.new(y / sk.R, y / sk.G, y / sk.B); local mx = math.max(t.R, t.G, t.B); d.Color = Color3.new(t.R / mx, t.G / mx, t.B / mx)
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
