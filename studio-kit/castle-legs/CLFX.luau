-- ReplicatedStorage.CLFX (Claude, 12-14): effects for "I DREW LEGS ON THE CASTLE": living chalk drawings (bird, cat, mouse, dog, horse,
-- flowers, sun, the prince's gold lion outline), chalk dust puffs, thrown water, splashes, the milky puddle.
-- A drawing is flat hand-drawn strokes (matte white Sand ribbons, a little uneven) on a plane: local u = right, v = up, the plane's
-- front = local -Z. D = X.drawing(parent, kind, cf, scale, o); X.setDrawing(D, o) poses it from story time (pure function: scrubbable).
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("CLCommon"):Clone())
local X = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi, clamp, abs = math.rad, math.sin, math.cos, math.pi, math.clamp, math.abs
local M = Enum.Material
X.CHALK = C(250, 250, 244)
X.GOLD = C(246, 198, 70)

-- client FX live in workspace.CLClient (Play: made by the client; Edit: stills)
function X.folder()
  local f = workspace:FindFirstChild("CLClient"); if not f then f = Instance.new("Folder"); f.Name = "CLClient"; f.Parent = workspace end
  return f
end
function X.sub(name) return K.folder(name, X.folder()) end
function X.clear(name) local f = X.folder():FindFirstChild(name); if f then f:Destroy() end end

-- ===== stroke shapes (drawing-local 2D points) =====
local function circle(cx, cy, rx, ry, n, a0, a1)
  local pts = {}; n = n or 12; a0 = a0 or 0; a1 = a1 or 2 * pi
  for i = 0, n do local a = a0 + (a1 - a0) * i / n; pts[#pts + 1] = {cx + cos(a) * rx, cy + sin(a) * ry} end
  return pts
end
local function line(...) local a = {...}; local pts = {}; for i = 1, #a, 2 do pts[#pts + 1] = {a[i], a[i + 1]} end; return pts end
-- defs: list of {bone, pts, w (width mult)}; bones: name -> pivot {u, v}
local DEF = {}
DEF.bird = {bones = {body = {0, 0}, wingF = {0.2, 0.35}, wingB = {0.0, 0.35}, tail = {-1.1, 0.1}},
  strokes = {
    {"body", circle(0, 0, 1.25, 0.8, 14)}, {"body", circle(1.35, 0.75, 0.55, 0.55, 10)}, {"body", line(1.85, 0.85, 2.5, 0.65, 1.88, 0.5)},
    {"body", circle(1.5, 0.9, 0.09, 0.09, 4), 0.8}, {"body", line(-0.1, -0.75, -0.2, -1.4, -0.45, -1.5)}, {"body", line(0.35, -0.75, 0.3, -1.4, 0.05, -1.5)},
    {"wingF", line(0.2, 0.35, -0.2, 1.6, -0.9, 2.2, -0.5, 1.2, -1.2, 1.5, -0.4, 0.5)}, {"wingB", line(0.0, 0.35, -0.6, 1.3, -1.5, 1.5, -0.8, 0.7)},
    {"tail", line(-1.15, 0.1, -2.1, 0.6, -1.9, 0.0, -2.2, -0.3, -1.1, -0.2)}}}
DEF.cat = {bones = {body = {0, 0}, head = {1.6, 0.7}, tail = {-1.6, 0.3}, legFF = {1.0, -0.5}, legFB = {0.7, -0.5}, legBF = {-1.0, -0.5}, legBB = {-1.3, -0.5}},
  strokes = {
    {"body", circle(0, 0, 1.7, 0.75, 16)},
    {"head", circle(2.0, 0.9, 0.75, 0.68, 12)}, {"head", line(1.5, 1.4, 1.55, 2.05, 1.9, 1.55)}, {"head", line(2.15, 1.58, 2.5, 2.05, 2.6, 1.4)},
    {"head", circle(1.85, 1.0, 0.08, 0.1, 4), 0.7}, {"head", circle(2.3, 1.0, 0.08, 0.1, 4), 0.7}, {"head", line(2.65, 0.75, 3.3, 0.85)}, {"head", line(2.65, 0.65, 3.25, 0.5)},
    {"tail", line(-1.65, 0.3, -2.4, 0.9, -2.6, 1.8, -2.2, 2.4)},
    {"legFF", line(1.1, -0.5, 1.2, -1.75)}, {"legFB", line(0.7, -0.6, 0.6, -1.75)}, {"legBF", line(-1.0, -0.6, -0.9, -1.75)}, {"legBB", line(-1.35, -0.5, -1.5, -1.75)}}}
DEF.dog = {bones = {body = {0, 0}, head = {1.9, 0.9}, tail = {-1.9, 0.4}, legFF = {1.2, -0.6}, legFB = {0.8, -0.6}, legBF = {-1.2, -0.6}, legBB = {-1.6, -0.6}},
  strokes = {
    {"body", circle(0, 0, 2.1, 0.95, 16)},
    {"head", circle(2.4, 1.2, 0.95, 0.8, 12)}, {"head", line(3.2, 1.0, 3.9, 0.9, 3.9, 0.55, 3.2, 0.6)}, {"head", circle(3.95, 0.75, 0.16, 0.16, 5), 0.9},
    {"head", line(1.9, 1.85, 1.6, 1.1, 1.95, 0.7)}, {"head", circle(2.6, 1.45, 0.09, 0.11, 4), 0.7}, {"head", line(3.0, 0.45, 3.2, 0.1, 3.4, 0.5)},
    {"tail", line(-2.05, 0.4, -2.7, 1.2, -3.0, 1.9)},
    {"legFF", line(1.4, -0.6, 1.5, -2.2)}, {"legFB", line(0.9, -0.8, 0.8, -2.2)}, {"legBF", line(-1.2, -0.8, -1.1, -2.2)}, {"legBB", line(-1.7, -0.6, -1.9, -2.2)}}}
DEF.mouse = {bones = {body = {0, 0}, tail = {-0.6, 0}},
  strokes = {{"body", circle(0, 0, 0.6, 0.38, 10)}, {"body", circle(0.55, 0.32, 0.18, 0.2, 6)}, {"body", line(0.6, 0.0, 0.95, -0.05)}, {"tail", line(-0.6, 0.0, -1.1, 0.3, -1.5, 0.05, -1.8, 0.25)}}}
DEF.horse = {bones = {body = {0, 0}, neck = {2.2, 0.8}, tail = {-2.6, 0.6}, legFF = {1.7, -0.9}, legFB = {1.2, -0.9}, legBF = {-1.7, -0.9}, legBB = {-2.2, -0.9}},
  strokes = {
    {"body", circle(0, 0, 2.7, 1.25, 18)},
    {"neck", line(1.9, 0.9, 2.7, 2.8, 3.3, 3.6, 4.6, 3.2, 4.7, 2.7, 3.6, 2.6, 2.8, 0.6)}, {"neck", line(3.0, 3.75, 3.2, 4.4, 3.5, 3.8)}, {"neck", circle(3.75, 3.25, 0.12, 0.12, 4), 0.8},
    {"neck", line(2.1, 1.4, 1.9, 2.1, 2.5, 1.9, 2.3, 2.7, 2.9, 2.5, 2.8, 3.3, 3.2, 3.5)},
    {"tail", line(-2.7, 0.6, -3.6, 0.4, -4.0, -0.6, -3.7, -1.6), 1.2}, {"tail", line(-2.7, 0.4, -3.3, -0.2, -3.4, -1.3)},
    {"legFF", line(1.8, -0.9, 2.0, -2.2, 1.8, -3.4)}, {"legFB", line(1.2, -1.1, 1.1, -2.3, 1.3, -3.4)}, {"legBF", line(-1.7, -1.1, -1.9, -2.3, -1.6, -3.4)}, {"legBB", line(-2.3, -0.9, -2.5, -2.2, -2.4, -3.4)}}}
DEF.flower = {bones = {body = {0, 0}}, strokes = {{"body", line(0, -1.6, 0.05, 0.4)}, {"body", circle(0, 0.75, 0.35, 0.35, 8)}, {"body", circle(0.55, 0.85, 0.3, 0.25, 7)}, {"body", circle(-0.55, 0.85, 0.3, 0.25, 7)}, {"body", circle(0, 1.3, 0.25, 0.3, 7)}, {"body", line(0.02, -0.8, 0.6, -0.4)}}}
DEF.sun = {bones = {body = {0, 0}}, strokes = (function() local s = {{"body", circle(0, 0, 0.9, 0.9, 14)}}; for k = 0, 7 do local a = k * pi / 4; s[#s + 1] = {"body", line(cos(a) * 1.2, sin(a) * 1.2, cos(a) * 1.9, sin(a) * 1.9)} end; s[#s + 1] = {"body", line(-0.35, -0.25, 0, -0.45, 0.35, -0.25)}; return s end)()}
DEF.house = {bones = {body = {0, 0}}, strokes = {{"body", line(-1, -1, 1, -1, 1, 0.6, -1, 0.6, -1, -1)}, {"body", line(-1.3, 0.5, 0, 1.7, 1.3, 0.5)}, {"body", line(-0.25, -1, -0.25, -0.1, 0.25, -0.1, 0.25, -1)}}}
-- the prince's lion outline on the paving (lying flat; u along the lion, v across): big, scribbly
DEF.lionOutline = {bones = {body = {0, 0}}, strokes = (function()
  local s = {{"body", circle(0, 0, 6, 2.6, 20)}, {"body", circle(7.4, 1.3, 2.1, 2.0, 14)}, {"body", line(-6, 0.8, -9.5, 2.5, -10.5, 4.5)}, {"body", circle(-10.6, 4.9, 0.6, 0.6, 6)}}
  for k = 0, 13 do local a = k * 2 * pi / 14; s[#s + 1] = {"body", line(7.4 + cos(a) * 2.2, 1.3 + sin(a) * 2.1, 7.4 + cos(a + 0.2) * 3.6, 1.3 + sin(a + 0.2) * 3.4, 7.4 + cos(a + 0.4) * 2.4, 1.3 + sin(a + 0.4) * 2.3)} end
  for _, x in ipairs({3.8, 2.6, -3.2, -4.6}) do s[#s + 1] = {"body", line(x, -2.2, x + 0.4, -6.2, x + 1.6, -6.4)} end
  return s end)()}
X.DEF = DEF

-- ===== a drawing instance =====
-- o = {w = stroke width (studs, scale 1), col, depth, mat, seed}
function X.drawing(par, kind, cf, scale, o)
  o = o or {}
  local def = DEF[kind]; assert(def, "no drawing " .. tostring(kind))
  local m = Instance.new("Model"); m.Name = "Drawing_" .. kind
  local rng = Random.new(o.seed or 3)
  local D = {m = m, def = def, cf = cf, s = scale or 1, segs = {}, kind = kind, len = 0, col = o.col or X.CHALK}
  local w = (o.w or 0.26)
  for si, st in ipairs(def.strokes) do
    local pts = st[2]
    for i = 1, #pts - 1 do
      local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
      p.Material = o.mat or M.Sand; p.Color = D.col; p.Name = "Stroke"; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
      local j1 = {pts[i][1] + rng:NextNumber(-0.03, 0.03), pts[i][2] + rng:NextNumber(-0.03, 0.03)}
      local j2 = {pts[i + 1][1] + rng:NextNumber(-0.03, 0.03), pts[i + 1][2] + rng:NextNumber(-0.03, 0.03)}
      local L = math.sqrt((j2[1] - j1[1]) ^ 2 + (j2[2] - j1[2]) ^ 2)
      local sg = {p = p, bone = st[1], a = j1, b = j2, w = w * (st[3] or 1) * rng:NextNumber(0.85, 1.15), L = L, at = D.len, drip = rng:NextNumber(0.4, 1.0), seed = rng:NextNumber(0, 10)}
      D.len += L
      p.Parent = m
      D.segs[#D.segs + 1] = sg
    end
  end
  m.Parent = par
  X.setDrawing(D, {})
  return D
end
-- bone transforms (2D: {du, dv, rot (rad), sx, sy} about the bone pivot) for kind at anim time t, mode
local function boneXf(D, bone, o)
  local t = o.t or 0; local mode = o.mode
  local piv = D.def.bones[bone] or {0, 0}
  local du, dv, r, sx, sy = 0, 0, 0, 1, 1
  if D.kind == "bird" then
    local fl = sin(t * 14) * (o.flap or 0)
    if bone == "wingF" then r = fl * 0.9 elseif bone == "wingB" then r = fl * 0.7 elseif bone == "tail" then r = sin(t * 5) * 0.1 end
  elseif D.kind == "cat" or D.kind == "dog" then
    local tr = o.trot or 0; local ph = t * 9
    if bone == "tail" then r = (D.kind == "dog") and sin(t * 18) * 0.45 * (o.wag or 1) or (sin(t * 3) * 0.25) end
    if bone == "legFF" or bone == "legBB" then r = sin(ph) * 0.5 * tr end
    if bone == "legFB" or bone == "legBF" then r = -sin(ph) * 0.5 * tr end
    if o.stretch and o.stretch > 0 then
      local s = o.stretch
      if bone == "legFF" or bone == "legFB" then r = r - 1.1 * s; du = 0.5 * s end
      if bone == "body" then r = -0.18 * s end
      if bone == "head" then dv = -0.55 * s; du = 0.4 * s end
      if bone == "legBF" or bone == "legBB" then r = r + 0.15 * s end
      if bone == "tail" then r = r + 0.5 * s end
    end
    if bone == "body" or bone == "head" then dv = dv + abs(sin(ph)) * 0.08 * tr end
  elseif D.kind == "horse" then
    if bone == "tail" then r = sin(t * 4) * 0.15 end
    if bone == "legFF" then r = 0.9 * (o.rear or 0) + sin(t * 8) * 0.3 * (o.rear or 0) end
    if bone == "legFB" then r = 1.2 * (o.rear or 0) - sin(t * 8) * 0.25 * (o.rear or 0) end
    if bone == "neck" then r = 0.2 * (o.rear or 0) + sin(t * 3) * 0.05 end
  elseif D.kind == "mouse" then
    if bone == "tail" then r = sin(t * 12) * 0.35 end
  elseif D.kind == "flower" or D.kind == "sun" then
    if bone == "body" then r = sin(t * 2 + (D.cf.X % 7)) * 0.08 end
  end
  return piv, du, dv, r, sx, sy
end
local function apply2(pt, piv, du, dv, r, sx, sy)
  local x, y = (pt[1] - piv[1]) * sx, (pt[2] - piv[2]) * sy
  local c, s = cos(r), sin(r)
  return {piv[1] + x * c - y * s + du, piv[2] + x * s + y * c + dv}
end
-- o = {t, mode, flap, trot, stretch, wag, rear, reveal (0..1 of the drawn length), wash (0..1), peel (0..1 lift off the plane, studs = o.lift),
--      move (CFrame offset in drawing space applied after peel), hide, alpha}
function X.setDrawing(D, o)
  o = o or {}
  local s = D.s
  local base = D.cf * (o.move or CF())
  -- rearing: the whole drawing rotates about the hind feet
  if D.kind == "horse" and (o.rear or 0) > 0 then base = base * CF(-2.3 * s, -3.4 * s, 0) * ANG(0, 0, (o.rear or 0) * 0.55) * CF(2.3 * s, 3.4 * s, 0) end
  local lift = (o.peel or 0) * (o.lift or 0.6)
  local reveal = o.reveal and (o.reveal * D.len) or math.huge
  local wash = o.wash or 0
  for _, sg in ipairs(D.segs) do
    local p = sg.p
    if o.hide or sg.at >= reveal then p.Transparency = 1; p.CFrame = CF(0, -500, 0)
    else
      local piv, du, dv, r, sx, sy = boneXf(D, sg.bone, o)
      local a = apply2(sg.a, piv, du, dv, r, sx, sy); local b = apply2(sg.b, piv, du, dv, r, sx, sy)
      local part = clamp((reveal - sg.at) / math.max(sg.L, 1e-3), 0, 1)
      if part < 1 then b = {a[1] + (b[1] - a[1]) * part, a[2] + (b[2] - a[2]) * part} end
      local w = sg.w * s
      if wash > 0 then
        local wv = clamp(wash * 1.25 - sg.drip * 0.25, 0, 1)
        local drop = wv * wv * (6 + sg.drip * 6)
        a = {a[1], a[2] - drop}; b = {b[1], b[2] - drop * (0.9 + 0.2 * sin(sg.seed))}
        w = w * (1 - 0.6 * wv)
        p.Transparency = clamp(wv * 1.1 - 0.15, 0, 1)
      else p.Transparency = o.alpha or 0 end
      local pa = base * V3(a[1] * s, a[2] * s, -lift); local pb = base * V3(b[1] * s, b[2] * s, -lift)
      local d = pb - pa; local L = d.Magnitude
      local nrm = base:VectorToWorldSpace(V3(0, 0, -1))
      if L < 1e-4 then p.CFrame = CF(0, -500, 0) else
        local xA = d / L; local zA = nrm; local yA = zA:Cross(xA)
        p.Size = V3(L + w * 0.9, w, math.max(0.06, w * 0.45))
        p.CFrame = CFrame.fromMatrix((pa + pb) / 2, xA, yA, -zA)
      end
    end
  end
end
function X.destroy(D) if D and D.m then D.m:Destroy() end end

-- ===== particles =====
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
-- a chalk-dust puff emitter at a point (Emit n); col white or gold
function X.puffEmitter(par, name, col, size)
  local a = Instance.new("Part"); a.Name = name; a.Anchored = true; a.CanCollide = false; a.CanQuery = false; a.CanTouch = false; a.Transparency = 1; a.Size = V3(0.2, 0.2, 0.2); a.Parent = par
  local e = K.emitter(a, "Puff", {tex = SMOKE, col = col or C(255, 255, 250), s0 = 0.3 * (size or 1), s1 = 1.6 * (size or 1), a0 = 0.25, a1 = 0.7, l0 = 0.6, l1 = 1.3, v0 = 0.6, v1 = 2.4, spread = 180, drag = 3, acc = V3(0, -0.6, 0), le = 0.15, li = 0.8})
  return a, e
end
-- falling chalk flecks (a box emitter that rains small white bits)
function X.flecks(par, name, cf, size, rate, col)
  local a = Instance.new("Part"); a.Name = name; a.Anchored = true; a.CanCollide = false; a.CanQuery = false; a.CanTouch = false; a.Transparency = 1; a.Size = size; a.CFrame = cf; a.Parent = par
  local e = K.emitter(a, "Flecks", {tex = SPARK, col = col or C(255, 255, 255), s0 = 0.12, s1 = 0.05, a0 = 0.1, a1 = 0.4, l0 = 1.5, l1 = 3, v0 = 0, v1 = 0.5, spread = 30, acc = V3(0, -6, 0), le = 0.4, li = 0.6, rate = rate or 30, shape = Enum.ParticleEmitterShape.Box})
  return a, e
end
-- splash: water spray + droplets (Emit at impact)
function X.splashEmitter(par, name)
  local a = Instance.new("Part"); a.Name = name; a.Anchored = true; a.CanCollide = false; a.CanQuery = false; a.CanTouch = false; a.Transparency = 1; a.Size = V3(0.3, 0.3, 0.3); a.Parent = par
  K.emitter(a, "Spray", {tex = SMOKE, col = C(220, 240, 255), s0 = 0.6, s1 = 2.6, a0 = 0.2, a1 = 0.6, l0 = 0.5, l1 = 1.0, v0 = 6, v1 = 16, spread = 70, acc = V3(0, -30, 0), drag = 1.5, le = 0.2, li = 0.9})
  K.emitter(a, "Drops", {tex = SPARK, col = C(160, 210, 255), s0 = 0.35, s1 = 0.2, a0 = 0, a1 = 0.3, l0 = 0.6, l1 = 1.2, v0 = 10, v1 = 24, spread = 80, acc = V3(0, -50, 0), le = 0.3, li = 0.8})
  return a
end
function X.emit(a, n) for _, e in ipairs(a:GetChildren()) do if e:IsA("ParticleEmitter") then e:Emit(n) end end end

-- ===== thrown water: a slug of water along an arc from a to b; u = 0..1 progress (balls trail behind the head) =====
function X.water(par, name)
  local F = Instance.new("Model"); F.Name = name
  for i = 1, 9 do
    local b = Instance.new("Part"); b.Shape = Enum.PartType.Ball; b.Name = "Drop"; b.Anchored = true; b.CanCollide = false; b.CanQuery = false; b.CanTouch = false; b.CastShadow = false
    b.Material = M.Glass; b.Color = C(120, 190, 235); b.Transparency = 0.35; b.Size = V3(1, 1, 1); b.Parent = F
  end
  F.Parent = par
  return F
end
function X.setWater(F, a, b, u, s, arc)
  s = s or 1
  local kids = F:GetChildren()
  for i, d in ipairs(kids) do
    local uu = u - (i - 1) * 0.045
    if uu <= 0 or uu >= 1.02 then d.CFrame = CF(0, -500, 0)
    else
      uu = math.min(uu, 1)
      local p = a:Lerp(b, uu) + V3(0, sin(uu * pi) * (arc or 4), 0)
      local sz = s * (1.6 - (i - 1) * 0.12)
      d.Size = V3(sz, sz * 0.8, sz); d.CFrame = CF(p)
    end
  end
end
-- the milky puddle (a flat translucent disc) at cf (ground), radius r, amount 0..1
function X.puddle(par, name, cf, r)
  local p = Instance.new("Part"); p.Shape = Enum.PartType.Cylinder; p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
  p.Material = M.Glass; p.Color = C(236, 240, 244); p.Transparency = 0.25; p.Size = V3(0.1, 0.1, 0.1); p.CastShadow = false
  p:SetAttribute("R", r); p:SetAttribute("CF", cf); p.Parent = par
  return p
end
function X.setPuddle(p, u)
  local r = p:GetAttribute("R") * clamp(u, 0, 1); local cf = p:GetAttribute("CF")
  if r < 0.05 then p.CFrame = CF(0, -500, 0) else p.Size = V3(0.12, r * 2, r * 2.4); p.CFrame = cf * CF(0, 0.06, 0) * ANG(0, 0, rad(90)) end
end
return X
