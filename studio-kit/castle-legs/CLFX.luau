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
-- 12-14 v2 horse: a clear kid-drawn horse in profile (body, long neck, oval head with snout, ears, eye, zigzag mane, flowing tail, four legs with hoof flicks)
local function rell(cx, cy, rx, ry, rot, n) local pts = {}; n = n or 12; for i = 0, n do local a = 2 * pi * i / n; local x, y = cos(a) * rx, sin(a) * ry; pts[#pts + 1] = {cx + x * cos(rot) - y * sin(rot), cy + x * sin(rot) + y * cos(rot)} end; return pts end
DEF.horse = {bones = {body = {0, 0}, neck = {2.0, 0.8}, tail = {-2.6, 0.5}, legFF = {1.9, -0.9}, legFB = {1.3, -0.9}, legBF = {-1.6, -0.9}, legBB = {-2.2, -0.9}},
  strokes = {
    {"body", circle(0, 0, 2.6, 1.15, 18)},
    {"neck", line(2.2, 0.55, 2.75, 1.5, 3.25, 2.25)}, {"neck", line(1.45, 1.0, 1.95, 2.1, 2.55, 2.95)},
    {"neck", rell(3.55, 2.55, 1.15, 0.52, -0.45, 14)},
    {"neck", line(2.65, 3.05, 2.8, 3.7, 3.05, 3.12)}, {"neck", line(2.98, 2.95, 3.3, 3.5, 3.38, 2.88)},
    {"neck", circle(3.45, 2.78, 0.1, 0.1, 5), 0.9}, {"neck", circle(4.4, 2.08, 0.07, 0.07, 4), 0.7}, {"neck", line(4.05, 1.9, 4.35, 1.78)},
    {"neck", line(2.45, 3.0, 1.95, 2.75, 2.25, 2.45, 1.75, 2.15, 2.05, 1.85, 1.5, 1.5, 1.7, 1.2)},
    {"tail", line(-2.6, 0.5, -3.45, 0.65, -3.95, -0.2, -3.75, -1.45), 1.1}, {"tail", line(-2.6, 0.3, -3.2, -0.3, -3.35, -1.25)},
    {"legFF", line(1.95, -0.85, 2.05, -2.1, 2.0, -3.0, 2.4, -3.02)}, {"legFB", line(1.3, -1.0, 1.22, -2.1, 1.28, -3.0, 1.66, -3.02)},
    {"legBF", line(-1.55, -1.0, -1.72, -2.1, -1.62, -3.0, -1.25, -3.02)}, {"legBB", line(-2.2, -0.75, -2.4, -2.0, -2.32, -3.0, -1.95, -3.02)}}}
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
-- Strokes are capsule chains (a cylinder per segment + a ball per node, the same build as the castle's chalk legs), smoothed with
-- Catmull-Rom so curves read as one hand-drawn line; chalk material (the model builder's CL_ChalkV variant when it exists).
-- o = {w = line width (studs, scale 1), col, mat, seed}
local function catmull(pts, step)
  local out = {}
  local n = #pts
  for i = 1, n - 1 do
    local p0 = pts[math.max(1, i - 1)]; local p1 = pts[i]; local p2 = pts[i + 1]; local p3 = pts[math.min(n, i + 2)]
    local L = math.sqrt((p2[1] - p1[1]) ^ 2 + (p2[2] - p1[2]) ^ 2)
    local k = math.max(1, math.floor(L / step + 0.5))
    for j = 0, k - 1 do
      local t = j / k; local t2, t3 = t * t, t * t * t
      local function cr(a, b2, c2, d) return 0.5 * ((2 * b2) + (-a + c2) * t + (2 * a - 5 * b2 + 4 * c2 - d) * t2 + (-a + 3 * b2 - 3 * c2 + d) * t3) end
      out[#out + 1] = {cr(p0[1], p1[1], p2[1], p3[1]), cr(p0[2], p1[2], p2[2], p3[2])}
    end
  end
  out[#out + 1] = pts[n]
  return out
end
local MSv = game:GetService("MaterialService")
local function mkP(m, shape, col, mat)
  local p = Instance.new("Part"); p.Shape = shape; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
  p.Material = mat or M.Salt; p.Color = col; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  p.Size = V3(0.3, 0.3, 0.3); p.CFrame = CF(0, -500, 0); p.Parent = m
  return p
end
function X.drawing(par, kind, cf, scale, o)
  o = o or {}
  local def = DEF[kind]; assert(def, "no drawing " .. tostring(kind))
  local m = Instance.new("Model"); m.Name = "Drawing_" .. kind
  local rng = Random.new(o.seed or 3)
  local D = {m = m, def = def, cf = cf, s = scale or 1, strokes = {}, kind = kind, len = 0, col = o.col or X.CHALK, r = (o.w or 0.26) / 2, th = o.thick or 0.07}
  -- scribbled chalk (12-14 v2, to match the castle's stroke-bundle legs): every line is a thin core plus 2 looser passes with jitter,
  -- ragged ends and one cool-grey pass; painted drawings (o.mat given, e.g. the law board) stay single lines
  local passes = o.passes or ((o.mat == nil) and 3 or 1)
  local GREY = C(212, 220, 232)
  for si, st in ipairs(def.strokes) do
    local at0 = D.len
    local drip0 = rng:NextNumber(0.4, 1.0)
    for pz = 1, passes do
      local jit = (pz == 1) and 0.02 or 0.055
      local offu, offv = (pz == 1) and 0 or rng:NextNumber(-0.075, 0.075), (pz == 1) and 0 or rng:NextNumber(-0.075, 0.075)
      local raw = {}
      for _, q in ipairs(st[2]) do raw[#raw + 1] = {q[1] + offu + rng:NextNumber(-jit, jit), q[2] + offv + rng:NextNumber(-jit, jit)} end
      local pts = catmull(raw, ((pz == 1) and 0.28 or 0.42) / math.max(0.4, D.s))
      if pz > 1 and #pts > 6 then
        local a, b = rng:NextInteger(1, 2), #pts - rng:NextInteger(0, 2)
        local tp = {}; for i = a, b do tp[#tp + 1] = pts[i] end; pts = tp
      end
      local col = D.col
      if pz == 3 and o.mat == nil then col = (D.col == X.CHALK) and GREY or D.col:Lerp(C(255, 250, 225), 0.4) end
      local rr = D.r * (st[3] or 1) * ((passes == 1) and rng:NextNumber(0.9, 1.1) or ((pz == 1) and 0.74 or rng:NextNumber(0.42, 0.6)))
      local S2 = {bone = st[1], pts = pts, cyl = {}, ball = {}, at = at0, r = rr, drip = (pz == 1) and drip0 or clamp(drip0 + rng:NextNumber(-0.3, 0.3), 0.3, 1.1), seed = rng:NextNumber(0, 10), core = (pz == 1)}
      local Ls = 0
      for i = 1, #pts - 1 do Ls += math.sqrt((pts[i + 1][1] - pts[i][1]) ^ 2 + (pts[i + 1][2] - pts[i][2]) ^ 2) end
      S2.L = Ls; if pz == 1 then D.len += Ls end
      for i = 1, #pts - 1 do S2.cyl[i] = mkP(m, Enum.PartType.Block, col, o.mat) end
      for i = 1, #pts do S2.ball[i] = mkP(m, Enum.PartType.Cylinder, col, o.mat) end
      -- milky streaks that run down from the line while it is washed off (core pass only)
      if pz == 1 and o.mat == nil then
        S2.streak = {}
        for k = 1, math.min(3, math.max(1, math.floor(#pts / 6))) do
          local sp = mkP(m, Enum.PartType.Block, C(236, 240, 244), M.SmoothPlastic); sp.Transparency = 1
          S2.streak[k] = {p = sp, i = math.clamp(math.floor(#pts * (k - 0.5) / 3) + 1, 1, #pts), len = rng:NextNumber(0.7, 1.4)}
        end
      end
      D.strokes[#D.strokes + 1] = S2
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
local FARCF = CF(0, -500, 0)
local function frameX(pos, dir)
  local m = dir.Magnitude; if m < 1e-6 then return CF(pos) end
  local x = dir / m; local ref = (abs(x.Y) < 0.95) and Vector3.yAxis or Vector3.xAxis
  local z = x:Cross(ref).Unit; local y = z:Cross(x)
  return CFrame.fromMatrix(pos, x, y, z)
end
function X.setDrawing(D, o)
  o = o or {}
  local s = D.s
  local base = D.cf * (o.move or CF())
  if D.kind == "horse" and (o.rear or 0) > 0 then base = base * CF(-2.0 * s, -3.0 * s, 0) * ANG(0, 0, (o.rear or 0) * 0.38) * CF(2.0 * s, 3.0 * s, 0) end
  local lift = (o.peel or 0) * (o.lift or 0.6)
  local reveal = o.reveal and (o.reveal * D.len) or math.huge
  local wash = o.wash or 0
  local Pl, Cl = {}, {}
  for _, st in ipairs(D.strokes) do
    local piv, du, dv, r, sx, sy = boneXf(D, st.bone, o)
    local rr = st.r * s
    local tr = o.alpha or 0
    local drop = 0
    if wash > 0 then
      local wv = clamp(wash * 1.25 - st.drip * 0.25, 0, 1)
      drop = wv * wv * (6 + st.drip * 6)
      rr = rr * (1 - 0.6 * wv); tr = clamp(wv * 1.1 - 0.15, 0, 1)
    end
    local wp = {}
    local th = D.th * math.max(0.6, s)
    for i, q in ipairs(st.pts) do
      local a = apply2(q, piv, du, dv, r, sx, sy)
      local dd = drop * (1 + 0.15 * sin(st.seed + i * 0.7))
      wp[i] = base * V3(a[1] * s, (a[2] - dd) * s, -(lift + th * 0.5 + 0.01))
    end
    local nrm = base:VectorToWorldSpace(V3(0, 0, -1))
    if st.streak then
      local wv = (wash > 0) and clamp(wash * 1.25 - st.drip * 0.25, 0, 1) or 0
      local dn = base:VectorToWorldSpace(V3(0, -1, 0))
      for _, sk in ipairs(st.streak) do
        local top = wp[sk.i]
        if wv > 0.02 and top and not o.hide then
          local Lk = wv * (2.5 + st.drip * 5) * sk.len * s
          sk.p.Transparency = clamp(0.2 + 0.7 * wv * wv, 0, 0.95)
          sk.p.Size = V3(math.max(rr * 1.3, 0.05), Lk, th * 0.8)
          Pl[#Pl + 1] = sk.p; Cl[#Cl + 1] = CFrame.fromMatrix(top + dn * (Lk / 2), nrm:Cross(dn).Unit, -dn)
        else
          sk.p.Transparency = 1; Pl[#Pl + 1] = sk.p; Cl[#Cl + 1] = FARCF
        end
      end
    end
    local acc = st.at
    local tailIdx = -1
    local show = not o.hide and acc < reveal
    local lastX = base:VectorToWorldSpace(V3(1, 0, 0))
    local function disc(b0, p, xdir)
      local y2 = nrm:Cross(xdir); if y2.Magnitude < 1e-4 then y2 = base:VectorToWorldSpace(V3(0, 1, 0)) end
      if abs(b0.Size.Y - 2 * rr) > 0.005 or abs(b0.Size.X - th) > 0.005 then b0.Size = V3(th, 2 * rr, 2 * rr) end
      Pl[#Pl + 1] = b0; Cl[#Cl + 1] = CFrame.fromMatrix(p, nrm, y2.Unit)
    end
    for i = 1, #wp - 1 do
      local c = st.cyl[i]; local b0 = st.ball[i]
      local a1, a2 = wp[i], wp[i + 1]
      local L = (a2 - a1).Magnitude
      local seg = L / math.max(s, 1e-3)
      local vis = show and acc < reveal
      if vis and acc + seg > reveal then a2 = a1:Lerp(a2, clamp((reveal - acc) / math.max(seg, 1e-4), 0, 1)); L = (a2 - a1).Magnitude end
      acc += seg
      if vis and L > 1e-4 then
        c.Transparency = tr; b0.Transparency = tr
        local xA = (a2 - a1) / L; lastX = xA
        local yA = nrm:Cross(xA)
        if abs(c.Size.X - L) > 0.01 or abs(c.Size.Y - 2 * rr) > 0.005 or abs(c.Size.Z - th) > 0.005 then c.Size = V3(math.max(L, 0.01), 2 * rr, th) end
        Pl[#Pl + 1] = c; Cl[#Cl + 1] = CFrame.fromMatrix((a1 + a2) / 2, xA, yA.Unit)
        disc(b0, a1, xA)
        local nb = st.ball[i + 1]
        if (i == #wp - 1) or acc >= reveal then nb.Transparency = tr; disc(nb, a2, xA); tailIdx = i + 1 end
      else
        c.Transparency = 1; Pl[#Pl + 1] = c; Cl[#Cl + 1] = FARCF
        if i ~= tailIdx then b0.Transparency = 1; Pl[#Pl + 1] = b0; Cl[#Cl + 1] = FARCF end
      end
    end
    if not show then local nb = st.ball[#st.ball]; nb.Transparency = 1; Pl[#Pl + 1] = nb; Cl[#Cl + 1] = FARCF end
  end
  workspace:BulkMoveTo(Pl, Cl, Enum.BulkMoveMode.FireCFrameChanged)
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
-- ===== a thrown stream of water (12-14 v2): a continuous arc of clear blue segments with a white foam core, widening as it flies =====
function X.stream(par, name, n)
  n = n or 9
  local F = Instance.new("Model"); F.Name = name
  local segs = {}
  for i = 1, n do
    local w = Instance.new("Part"); w.Name = "Jet"; Instance.new("SpecialMesh", w).MeshType = Enum.MeshType.Sphere; w.Anchored = true; w.CanCollide = false; w.CanQuery = false; w.CanTouch = false; w.CastShadow = false
    w.Material = M.SmoothPlastic; w.Color = C(168, 214, 246); w.Transparency = 0.25; w.Size = V3(1, 1, 1); w.CFrame = CF(0, -500, 0); w.Parent = F
    local f = Instance.new("Part"); f.Name = "Foam"; Instance.new("SpecialMesh", f).MeshType = Enum.MeshType.Sphere; f.Anchored = true; f.CanCollide = false; f.CanQuery = false; f.CanTouch = false; f.CastShadow = false
    f.Material = M.SmoothPlastic; f.Color = C(244, 250, 255); f.Transparency = 0.12; f.Size = V3(1, 1, 1); f.CFrame = CF(0, -500, 0); f.Parent = F
    segs[i] = {w, f}
  end
  local head = Instance.new("Part"); head.Name = "Head"; head.Anchored = true; head.CanCollide = false; head.CanQuery = false; head.CanTouch = false; head.Transparency = 1; head.Size = V3(0.4, 0.4, 0.4); head.Parent = F
  K.emitter(head, "Drops", {tex = "rbxasset://textures/particles/sparkles_main.dds", col = C(190, 225, 255), s0 = 0.3, s1 = 0.15, a0 = 0.1, a1 = 0.4, l0 = 0.4, l1 = 0.8, v0 = 1, v1 = 4, spread = 180, acc = V3(0, -30, 0), le = 0.3, li = 0.7, rate = 60})
  F.Parent = par
  return {m = F, segs = segs, head = head}
end
-- u = head progress along the arc a -> b (0..1+), len = stream length (fraction of the arc), w = width at the far end
function X.setStream(S, a, b, u, w, arc, len)
  len = len or 0.5; w = w or 1.6
  local function at(x) return a:Lerp(b, x) + V3(0, sin(x * pi) * (arc or 4), 0) end
  local s1 = clamp(u, 0, 1); local s0 = clamp(u - len, 0, 1)
  local n = #S.segs
  local Pl, Cl = {}, {}
  local vis = (s1 - s0) > 0.01
  for i, sg in ipairs(S.segs) do
    local x0 = s0 + (s1 - s0) * (i - 1) / n; local x1 = s0 + (s1 - s0) * i / n
    local p0, p1 = at(x0), at(x1)
    local L = (p1 - p0).Magnitude
    if vis and L > 0.02 then
      local ww = w * (0.45 + 0.75 * (x0 + x1) / 2) * (1 - 0.35 * (1 - (i / n)) * (u > 1 and 1 or 0))
      sg[1].Size = V3(L * 1.5, ww, ww * 0.8); sg[2].Size = V3(L * 1.4, ww * 0.45, ww * 0.36)
      local cf = CFrame.lookAt((p0 + p1) / 2, p1) * ANG(0, rad(90), 0)
      Pl[#Pl + 1] = sg[1]; Cl[#Cl + 1] = cf; Pl[#Pl + 1] = sg[2]; Cl[#Cl + 1] = cf * CF(0, ww * 0.12, 0)
    else
      Pl[#Pl + 1] = sg[1]; Cl[#Cl + 1] = CF(0, -500, 0); Pl[#Pl + 1] = sg[2]; Cl[#Cl + 1] = CF(0, -500, 0)
    end
  end
  workspace:BulkMoveTo(Pl, Cl, Enum.BulkMoveMode.FireCFrameChanged)
  S.head.CFrame = CF(at(s1))
  for _, e in ipairs(S.head:GetChildren()) do if e:IsA("ParticleEmitter") then e.Enabled = vis and u < 1 end end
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
