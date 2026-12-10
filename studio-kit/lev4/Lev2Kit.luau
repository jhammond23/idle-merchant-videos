-- ReplicatedStorage.Lev2Kit (Claude, 12-08): the long Leviathan for "I ASKED THE KING WHAT HE ROLLED." (tail visible, 96 segments)
-- build() (server, stage) makes ~260 anchored parts tagged with Seg (segment index, 0 = head, -1 = jaw) and Off (local CFrame).
-- pose() (client, every frame) lays the body along a Catmull-Rom spine through control points and BulkMoves every part.
local K = {}
local V3, CF = Vector3.new, CFrame.new
local rad = math.rad
K.N = 96; K.SEG = 4.0; K.H = 2.1
K.COL = {body = Color3.fromRGB(24, 36, 62), plate = Color3.fromRGB(40, 72, 112), belly = Color3.fromRGB(160, 124, 70),
  spike = Color3.fromRGB(18, 44, 62), glow = Color3.fromRGB(255, 186, 72), eye = Color3.fromRGB(255, 204, 72),
  horn = Color3.fromRGB(96, 102, 116), frill = Color3.fromRGB(28, 96, 118), tooth = Color3.fromRGB(242, 236, 220),
  mouth = Color3.fromRGB(110, 26, 34), nose = Color3.fromRGB(8, 10, 16)}
-- i = 1 is the tail tip, i = N is the neck behind the head
function K.radius(i)
  local u = (i - 1) / (K.N - 1)
  if u < 0.5 then local x = u / 0.5; x = x * x * (3 - 2 * x); return 1.0 + 6.8 * x end
  return 7.8 - 3.3 * ((u - 0.5) / 0.5) ^ 1.3
end
local function mk(model, seg, off, size, col, mat, shape, name, extra)
  local p = Instance.new("Part")
  p.Name = name or "LevPart"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
  p.Size = size; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
  if shape then p.Shape = shape end
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  p:SetAttribute("Seg", seg); p:SetAttribute("Off", off)
  if extra then extra(p) end
  p.CFrame = off; p.Parent = model
  return p
end
function K.build(parent, name, cf0)
  local m = Instance.new("Model"); m.Name = name or "Leviathan"
  local C = K.COL; local SG = K.SEG
  for i = 1, K.N do
    local r = K.radius(i)
    mk(m, i, CFrame.Angles(0, rad(90), 0), V3(SG * 1.3, 2 * r, 2 * r), C.body, nil, Enum.PartType.Cylinder, "Core")
    mk(m, i, CF(0, 0, -SG * 0.5), V3(2 * r * 1.01, 2 * r * 1.01, 2 * r * 1.01), C.body, nil, Enum.PartType.Ball, "Joint")
    mk(m, i, CF(0, -0.78 * r, 0), V3(1.05 * r, 0.4 * r, SG * 1.02), C.belly, nil, nil, "Belly")
    mk(m, i, CF(0, 0.62 * r, 0) * CFrame.Angles(rad(-8), 0, 0), V3(1.2 * r, 0.5 * r, SG * 0.9), C.plate, nil, nil, "Plate")
    local sh = 0.75 + 0.35 * math.abs(math.sin(i * 0.9))
    mk(m, i, CF(0, 1.0 * r, SG * 0.1) * CFrame.Angles(rad(-40), 0, 0), V3(0.28 * r, 1.5 * r * sh, 0.7 * r), C.spike, nil, nil, "Spike")
    if i % 2 == 0 then
      for s = -1, 1, 2 do
        mk(m, i, CF(s * 0.93 * r, 0.12 * r, 0), V3(0.3 * r, 0.3 * r, 0.3 * r), C.glow, Enum.Material.Neon, Enum.PartType.Ball, "Glow", function(p) p.CastShadow = false end)
      end
    end
    if i == 34 or i == 58 or i == 80 then
      for s = -1, 1, 2 do for f = 0, 2 do
        mk(m, i, CF(s * 0.95 * r, -0.2 * r, 0) * CFrame.Angles(0, 0, s * rad(-30 - f * 22)) * CFrame.Angles(rad(15), 0, 0) * CF(s * 0.9 * r, 0, 0.3 * r), V3(1.8 * r, 0.12 * r, 0.5 * r), C.frill, nil, nil, "Fin", function(p) p.Transparency = 0.1 end)
      end end
    end
  end
  for s = -1, 1, 2 do for f = 0, 2 do
    mk(m, 1, CF(0, 0, SG * 0.4) * CFrame.Angles(0, s * rad(18 + f * 16), 0) * CF(0, 0, 4.5), V3(0.3, 2.6 - f * 0.5, 9), C.frill, nil, nil, "TailFin", function(p) p.Transparency = 0.06 end)
  end end
  -- head (seg 0), head-local: -Z forward, +Y up; built at H = 1 then scaled
  local H = K.H
  local function hp(off, size, col, mat, shape, nm, ex) local o = off - off.Position + off.Position * H; return mk(m, 0, o, size * H, col, mat, shape, nm, ex) end
  local function jp(off, size, col, mat, shape, nm, ex) local o = off - off.Position + off.Position * H; return mk(m, -1, o, size * H, col, mat, shape, nm, ex) end
  local CYZ = CFrame.Angles(0, rad(90), 0)
  hp(CF(0, 1.0, -3.0), V3(5.6, 5.6, 5.6), C.body, nil, Enum.PartType.Ball, "Skull")
  hp(CF(0, 0.35, -8.4) * CYZ, V3(8.6, 4.2, 4.2), C.body, nil, Enum.PartType.Cylinder, "Snout")
  hp(CF(0, 0.25, -12.4) * CYZ, V3(3.6, 3.3, 3.3), C.body, nil, Enum.PartType.Cylinder, "Snout2")
  hp(CF(0, 0.25, -14.0), V3(3.3, 3.3, 3.3), C.body, nil, Enum.PartType.Ball, "NoseTip")
  hp(CF(0, 2.15, -9.2) * CFrame.Angles(rad(-9), 0, 0), V3(2.0, 0.7, 9.0), C.plate, nil, nil, "NoseRidge")
  for s = -1, 1, 2 do
    hp(CF(s * 1.85, 0.0, -5.7), V3(3.2, 3.2, 3.2), C.body, nil, Enum.PartType.Ball, "Cheek")
    hp(CF(s * 1.0, 1.6, -15.0), V3(0.7, 0.7, 0.7), C.nose, nil, Enum.PartType.Ball, "Nostril")
    hp(CF(s * 2.05, 3.05, -6.4) * CFrame.Angles(rad(-6), s * rad(-12), s * rad(22)), V3(2.0, 0.95, 4.8), C.spike, nil, nil, "Brow")
    hp(CF(s * 2.35, 2.25, -6.7), V3(1.45, 1.45, 1.45), C.eye, Enum.Material.Neon, Enum.PartType.Ball, "Eye", function(p) p.CastShadow = false
      local l = Instance.new("PointLight"); l.Color = C.eye; l.Brightness = 1.4; l.Range = 9; l.Shadows = false; l.Parent = p end)
    hp(CF(s * 3.02, 2.25, -6.75), V3(0.12, 1.1, 0.32), C.nose, nil, nil, "Pupil", function(p) p.CastShadow = false end)
    local pos = V3(s * 2.0, 3.3, -2.6); local dir = V3(s * 0.38, 0.33, 0.86).Unit
    local L, R = {3.4, 3.0, 2.6, 2.2}, {1.05, 0.82, 0.6, 0.38}
    for k = 1, 4 do
      local c = pos + dir * L[k] / 2
      hp(CFrame.lookAt(c, c + dir) * CYZ, V3(L[k], 2 * R[k], 2 * R[k]), C.horn, nil, Enum.PartType.Cylinder, "Horn")
      pos = pos + dir * L[k] * 0.92
      dir = (dir + V3(0, 0.16, 0.05)).Unit
    end
    hp(CFrame.new(pos), V3(0.76, 0.76, 0.76), Color3.fromRGB(210, 178, 110), nil, Enum.PartType.Ball, "HornTip")
    for f = 0, 4 do
      local a = rad(-50 + f * 28)
      hp(CF(s * 2.9, 0.6, -1.6) * CFrame.Angles(0, s * rad(-28), 0) * CFrame.Angles(a, 0, 0) * CF(0, 0, 2.3), V3(0.22, 0.9, 4.8), C.frill, nil, nil, "Frill", function(p) p.Transparency = 0.08 end)
    end
    for z = 0, 5 do
      hp(CF(s * 1.55, -1.55, -6.6 - z * 1.15) * CFrame.Angles(0, rad(45), 0), V3(0.5, 1.1, 0.5), C.tooth, nil, nil, "Tooth", function(p) p.CastShadow = false end)
    end
    hp(CF(s * 1.15, -1.45, -13.4) * CFrame.Angles(0, rad(45), 0), V3(0.6, 1.7, 0.6), C.tooth, nil, nil, "Fang", function(p) p.CastShadow = false end)
  end
  for k = 0, 3 do hp(CF(0, 4.0 - k * 0.35, -1.4 + k * 1.5) * CFrame.Angles(rad(-35), 0, 0), V3(0.5, 2.4 - k * 0.45, 1.4), C.spike, nil, nil, "Crest") end
  hp(CF(0, -1.25, -8.8), V3(3.0, 0.4, 9.0), C.mouth, nil, nil, "MouthRoof")
  jp(CF(0, -0.75, -5.6) * CYZ, V3(9.4, 2.6, 2.6), C.body, nil, Enum.PartType.Cylinder, "Jaw")
  jp(CF(0, -0.75, -10.4), V3(2.6, 2.6, 2.6), C.body, nil, Enum.PartType.Ball, "Chin")
  jp(CF(0, -1.55, -5.6), V3(2.2, 0.3, 8.6), C.belly, nil, nil, "JawBelly")
  jp(CF(0, 0.2, -5.4), V3(1.8, 0.3, 7.0), C.mouth, nil, nil, "Tongue")
  for s = -1, 1, 2 do
    for z = 0, 5 do jp(CF(s * 1.1, 0.55, -3.2 - z * 1.15) * CFrame.Angles(0, rad(45), 0), V3(0.45, 0.95, 0.45), C.tooth, nil, nil, "Tooth", function(p) p.CastShadow = false end) end
    jp(CF(s * 0.9, -1.8, -9.6) * CFrame.Angles(rad(20), 0, s * rad(12)), V3(0.3, 2.2, 0.3), C.spike, nil, nil, "Barbel")
  end
  m:SetAttribute("Lev", true)
  m.Parent = parent
  return m
end
-- ===== Part 2 geometry (shared by the stage and the timeline) =====
K.TYAW = 195
K.TPOS = V3(13880, 0, -205)          -- the Island Turtle (head toward the town, +Z)
K.REST, K.STAND, K.SIT = -36, -10, -32
K.CREL = CF(0, 58, 2)                -- castle base (shell apex) in turtle space; castle front is -Z
K.CAGEX = {-16, -8, 0, 8, 16}
K.CAGE = V3(6.5, 8, 6)               -- w, h, d
K.CAGEY, K.CAGEZ = 7, -29.5          -- cage floor (castle space)
K.BALC = V3(0, 24, -23.9)            -- the king's spot on the balcony (castle space)
K.TOWER = V3(-22, 0, -8)             -- tallest tower axis (castle space)
K.TOWR, K.GLASSR, K.TOWH = 6.8, 5.8, 64
K.TDIR = V3(-0.76, 0, -0.65).Unit    -- the side of the tower that faces the bay (castle space)
K.NFISH = 260
-- ===== client side =====
local cache = setmetatable({}, {__mode = "k"})
function K.bind(m)
  local c = cache[m]; if c then return c end
  c = {parts = {}, seg = {}, off = {}, cfs = {}}
  for _, p in ipairs(m:GetDescendants()) do
    if p:IsA("BasePart") and p:GetAttribute("Seg") then
      table.insert(c.parts, p); table.insert(c.seg, p:GetAttribute("Seg")); table.insert(c.off, p:GetAttribute("Off"))
    end
  end
  cache[m] = c; return c
end
local function cr(p0, p1, p2, p3, t)
  local t2, t3 = t * t, t * t * t
  return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end
-- ctrl: list of Vector3 from the buried end to the head joint. opts: headDir, headUp, jaw (0..1), dorsal (Vector3), wave {amp, len, speed, t}
function K.pose(m, ctrl, opts)
  opts = opts or {}
  local c = K.bind(m)
  local n = #ctrl
  local P = {ctrl[1] + (ctrl[1] - ctrl[2]), table.unpack(ctrl)}; P[#P + 1] = ctrl[n] + (ctrl[n] - ctrl[n - 1])
  -- dense samples from head end backwards
  local pts = {}
  for s = #P - 2, 2, -1 do
    for j = 12, 1, -1 do pts[#pts + 1] = cr(P[s - 1], P[s], P[s + 1], P[s + 2], j / 12) end
  end
  pts[#pts + 1] = P[2]
  local acc = {0}
  for i = 2, #pts do acc[i] = acc[i - 1] + (pts[i] - pts[i - 1]).Magnitude end
  local tailDir = (pts[#pts] - pts[#pts - 1]).Unit
  local function at(s)
    if s >= acc[#acc] then return pts[#pts] + tailDir * (s - acc[#acc]) end
    local lo, hi = 1, #acc
    while hi - lo > 1 do local mid = (lo + hi) // 2; if acc[mid] <= s then lo = mid else hi = mid end end
    local f = (s - acc[lo]) / math.max(1e-6, acc[hi] - acc[lo])
    return pts[lo]:Lerp(pts[hi], f)
  end
  local N, SG = K.N, K.SEG
  local frames = {}
  local dorsal = opts.dorsal or Vector3.yAxis
  local w = opts.wave
  local prevUp = nil
  for i = N, 1, -1 do
    local sFromHead = (N - i + 0.5) * SG
    local p = at(sFromHead)
    local q = at(sFromHead + 1.5); local q2 = at(math.max(0, sFromHead - 1.5))
    local T = (q2 - q); T = T.Magnitude > 1e-4 and T.Unit or Vector3.yAxis
    local up = dorsal - T * T:Dot(dorsal)
    if up.Magnitude < 0.2 then up = (prevUp or Vector3.zAxis) - T * T:Dot(prevUp or Vector3.zAxis) end
    up = up.Unit
    if prevUp then up = (up + prevUp * 1.5); up = (up - T * T:Dot(up)).Unit end
    prevUp = up
    if w then
      local side = up:Cross(-T)
      p = p + side * w.amp * math.sin(sFromHead / w.len * 6.283 - w.t * w.speed) * math.clamp(sFromHead / 30, 0, 1)
    end
    frames[i] = CFrame.fromMatrix(p, up:Cross(-T), up, -T)
  end
  local hpos = ctrl[n]
  local fwd = opts.headDir or frames[N].LookVector
  local hup = opts.headUp or frames[N].UpVector
  hup = (hup - fwd * fwd:Dot(hup)).Unit
  local head = CFrame.fromMatrix(hpos, hup:Cross(-fwd), hup, -fwd)
  if opts.headTilt then head = head * opts.headTilt end
  local jaw = head * CF(0, -0.6 * K.H, -2.8 * K.H) * CFrame.Angles(rad(38 * (opts.jaw or 0)), 0, 0)
  local cfs = c.cfs
  for k, p in ipairs(c.parts) do
    local sg = c.seg[k]
    local base = sg == 0 and head or (sg == -1 and jaw or frames[sg])
    cfs[k] = base * c.off[k]
  end
  workspace:BulkMoveTo(c.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  return head, frames
end
-- head position helper for cameras
function K.headCF(m) local c = K.bind(m); for k, p in ipairs(c.parts) do if p.Name == "Skull" then return p.CFrame end end end
return K
