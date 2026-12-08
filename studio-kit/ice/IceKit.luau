-- ReplicatedStorage.IceKit (Claude, 12-08): the ice dragon for "THE ICE DRAGON KNELT TO ME."
-- A long Eastern-style dragon made of ice and snow: serpent body on a Catmull-Rom spine (from LevKit), four clawed legs,
-- antlers, a snow mane and glowing whiskers. build() runs on the server; pose() and form() run on the client every frame.
local K = {}
local V3, CF = Vector3.new, CFrame.new
local rad = math.rad
K.N = 36; K.SEG = 3.5; K.H = 1.65; K.RS = 0.82
local C3 = Color3.fromRGB
K.COL = {body = C3(178, 214, 240), plate = C3(214, 240, 255), belly = C3(242, 248, 255), spike = C3(168, 222, 255),
  glow = C3(120, 228, 255), eye = C3(70, 210, 255), horn = C3(226, 246, 255), mane = C3(250, 252, 255),
  mouth = C3(34, 62, 118), tooth = C3(246, 252, 255), nose = C3(40, 66, 110), claw = C3(205, 238, 255), whisk = C3(170, 240, 255)}
local MAT = Enum.Material
function K.radius(i)
  local u = (i - 1) / (K.N - 1)
  if u < 0.42 then return K.RS * (1.3 + 5.1 * math.min(1, u / 0.42) ^ 0.75) end
  return K.RS * (6.4 - 1.9 * (u - 0.42) / 0.58)
end
K.LEGS = {{K.N - 6, -1, true}, {K.N - 6, 1, true}, {K.N - 21, -1, false}, {K.N - 21, 1, false}}
local function mk(model, seg, off, size, col, mat, shape, name, extra)
  local p = Instance.new("Part")
  p.Name = name or "IcePart"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
  p.Size = size; p.Color = col; p.Material = mat or MAT.SmoothPlastic
  if shape then p.Shape = shape end
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  p:SetAttribute("Seg", seg); p:SetAttribute("Off", off)
  if extra then extra(p) end
  p.CFrame = off; p.Parent = model
  return p
end
local function glass(t) return function(p) p.Transparency = t; p.CastShadow = false end end
function K.build(parent, name)
  local m = Instance.new("Model"); m.Name = name or "IceDragon"
  local C = K.COL; local SG = K.SEG
  for i = 1, K.N do
    local r = K.radius(i)
    mk(m, i, CFrame.Angles(0, rad(90), 0), V3(SG * 1.3, 2 * r, 2 * r), C.body, MAT.Glacier, Enum.PartType.Cylinder, "Core")
    mk(m, i, CF(0, 0, -SG * 0.5), V3(2 * r * 1.01, 2 * r * 1.01, 2 * r * 1.01), C.body, MAT.Glacier, Enum.PartType.Ball, "Joint")
    mk(m, i, CF(0, -0.8 * r, 0), V3(1.3 * r, 0.42 * r, SG * 1.02), C.belly, MAT.Snow, nil, "Belly")
    mk(m, i, CF(0, 0.6 * r, 0) * CFrame.Angles(rad(-8), 0, 0), V3(0.95 * r, 0.45 * r, SG * 0.9), C.plate, MAT.Glass, nil, "Plate", glass(0.35))
    local sh = 0.7 + 0.45 * math.abs(math.sin(i * 0.9))
    mk(m, i, CF(0, 1.0 * r, SG * 0.15) * CFrame.Angles(rad(-34), 0, 0), V3(0.3 * r, 1.25 * r * sh, 0.5 * r), C.spike, MAT.Glass, nil, "Spike", glass(0.12))
    if i % 2 == 0 then
      for s = -1, 1, 2 do
        mk(m, i, CF(s * 0.94 * r, 0.1 * r, 0), V3(0.26 * r, 0.26 * r, 0.26 * r), C.glow, MAT.Neon, Enum.PartType.Ball, "Glow", function(p) p.CastShadow = false end)
      end
    end
    if i >= K.N - 7 then -- snow mane along the neck
      for s = -1, 1, 2 do
        mk(m, i, CF(s * 0.62 * r, 0.72 * r, SG * 0.1 * s), V3(0.8 * r, 0.8 * r, 0.8 * r), C.mane, MAT.Snow, Enum.PartType.Ball, "Mane")
      end
    end
  end
  -- legs: seg = 100 + leg index, built in a hip frame (-Z = forward, +Y = up)
  for k, L in ipairs(K.LEGS) do
    local s = L[2]; local front = L[3]
    local LS = K.RS
    local function lp(off, size, col, mat, shape, nm, ex) local o = off - off.Position + off.Position * LS; return mk(m, 100 + k, o, size * LS, col, mat, shape, nm, ex) end
    local up0 = CF(0, 0, 0) * CFrame.Angles(rad(front and 18 or -12), 0, s * rad(-28))
    lp(up0 * CF(0, -3.4, 0), V3(3.2, 7.4, 3.2), C.body, MAT.Glacier, nil, "Thigh")
    lp(up0 * CF(0, 0, 0), V3(4.2, 4.2, 4.2), C.body, MAT.Glacier, Enum.PartType.Ball, "Hip")
    local knee = up0 * CF(0, -7, 0)
    lp(knee, V3(3, 3, 3), C.body, MAT.Glacier, Enum.PartType.Ball, "Knee")
    local lo = knee * CFrame.Angles(rad(front and -30 or 24), 0, s * rad(24))
    lp(lo * CF(0, -3.2, 0), V3(2.4, 6.6, 2.4), C.body, MAT.Glacier, nil, "Shin")
    local paw = lo * CF(0, -6.6, 0)
    lp(paw * CF(0, 0, -0.4), V3(3.4, 1.8, 4.2), C.belly, MAT.Snow, Enum.PartType.Ball, "Paw")
    for c = -1, 1 do
      lp(paw * CF(c * 1.05, -0.2, -2.4) * CFrame.Angles(rad(-60), c * rad(-10), 0), V3(0.55, 2.0, 0.55), C.claw, MAT.Glass, nil, "Claw", glass(0.08))
    end
    lp(up0 * CF(s * 1.5, -1.5, 1.0) * CFrame.Angles(rad(30), 0, s * rad(40)), V3(0.6, 3.4, 2.4), C.mane, MAT.Snow, nil, "Fetlock")
  end
  -- head (seg 0), head-local: -Z forward, +Y up; built at H = 1 then scaled
  local H = K.H
  local function hp(off, size, col, mat, shape, nm, ex) local o = off - off.Position + off.Position * H; return mk(m, 0, o, size * H, col, mat, shape, nm, ex) end
  local function jp(off, size, col, mat, shape, nm, ex) local o = off - off.Position + off.Position * H; return mk(m, -1, o, size * H, col, mat, shape, nm, ex) end
  local CYZ = CFrame.Angles(0, rad(90), 0)
  hp(CF(0, 1.0, -3.0), V3(5.8, 5.6, 5.8), C.body, MAT.Glacier, Enum.PartType.Ball, "Skull")
  hp(CF(0, 0.35, -8.0) * CYZ, V3(8.0, 4.4, 4.4), C.body, MAT.Glacier, Enum.PartType.Cylinder, "Snout")
  hp(CF(0, 0.3, -11.8) * CYZ, V3(3.0, 4.0, 4.0), C.body, MAT.Glacier, Enum.PartType.Cylinder, "Snout2")
  hp(CF(0, 0.3, -13.2), V3(4.0, 3.6, 3.4), C.body, MAT.Glacier, Enum.PartType.Ball, "NoseTip")
  hp(CF(0, 2.35, -8.8) * CFrame.Angles(rad(-9), 0, 0), V3(2.6, 0.8, 8.4), C.plate, MAT.Ice, nil, "NoseRidge")
  for s = -1, 1, 2 do
    hp(CF(s * 1.95, 0.1, -5.6), V3(3.3, 3.3, 3.3), C.body, MAT.Glacier, Enum.PartType.Ball, "Cheek")
    hp(CF(s * 1.05, 1.6, -14.0), V3(0.5, 0.5, 0.5), C3(80, 130, 180), nil, Enum.PartType.Ball, "Nostril")
    hp(CF(s * 2.15, 3.2, -6.3) * CFrame.Angles(rad(-6), s * rad(-12), s * rad(22)), V3(1.5, 0.6, 4.4), C.spike, MAT.Glass, nil, "Brow", glass(0.15))
    hp(CF(s * 2.45, 2.3, -6.9), V3(1.9, 1.9, 1.9), C.eye, MAT.Neon, Enum.PartType.Ball, "Eye", function(p) p.CastShadow = false
      local l = Instance.new("PointLight"); l.Color = C.eye; l.Brightness = 1.6; l.Range = 12; l.Shadows = false; l.Parent = p end)
    hp(CF(s * 3.32, 2.3, -6.95), V3(0.12, 1.35, 0.34), C.nose, nil, nil, "Pupil", function(p) p.CastShadow = false end)
    -- antlers: a main beam with two tines
    local pos = V3(s * 1.9, 3.4, -2.4); local dir = V3(s * 0.42, 0.42, 0.8).Unit
    local L, R = {3.0, 2.8, 2.4, 2.0}, {0.72, 0.6, 0.48, 0.34}
    for k = 1, 4 do
      local c = pos + dir * L[k] / 2
      hp(CFrame.lookAt(c, c + dir) * CYZ, V3(L[k], 2 * R[k], 2 * R[k]), C.horn, MAT.Ice, Enum.PartType.Cylinder, "Horn")
      if k == 2 or k == 3 then
        local td = (dir + V3(s * 0.2, 0.9, -0.4)).Unit; local tc = pos + dir * L[k] * 0.6 + td * 1.0
        hp(CFrame.lookAt(tc, tc + td) * CYZ, V3(2.0, 0.6, 0.6), C.horn, MAT.Ice, Enum.PartType.Cylinder, "Tine")
      end
      pos = pos + dir * L[k] * 0.92
      dir = (dir + V3(0, 0.1, 0.12)).Unit
    end
    hp(CF(pos), V3(0.7, 0.7, 0.7), C.glow, MAT.Neon, Enum.PartType.Ball, "HornTip", function(p) p.CastShadow = false end)
    -- snow cheek ruff
    for f = 0, 3 do
      local a = rad(-40 + f * 26)
      hp(CF(s * 2.7, 0.4, -2.0) * CFrame.Angles(0, s * rad(-30), 0) * CFrame.Angles(a, 0, 0) * CF(0, 0, 2.1), V3(0.5, 1.2, 4.2), C.mane, MAT.Snow, nil, "Ruff")
    end
    for z = 0, 5 do
      hp(CF(s * 1.55, -1.5, -6.4 - z * 1.15) * CFrame.Angles(0, rad(45), 0), V3(0.5, 1.1, 0.5), C.tooth, nil, nil, "Tooth", function(p) p.CastShadow = false end)
    end
    hp(CF(s * 1.15, -1.4, -12.6) * CFrame.Angles(0, rad(45), 0), V3(0.6, 1.7, 0.6), C.tooth, nil, nil, "Fang", function(p) p.CastShadow = false end)
    -- whiskers: three glowing segments curling back from the upper lip
    local wp = V3(s * 1.9, 0.6, -12.4); local wd = V3(s * 0.9, -0.05, 0.42).Unit
    for k = 1, 4 do
      local len = 2.6 - k * 0.25
      local c = wp + wd * len / 2
      hp(CFrame.lookAt(c, c + wd) * CYZ, V3(len, 0.3, 0.3), C.whisk, MAT.Neon, Enum.PartType.Cylinder, "Whisker", function(p) p.CastShadow = false end)
      wp = wp + wd * len * 0.95; wd = (wd + V3(0, -0.16, 0.34)).Unit
    end
  end
  for k = 0, 3 do hp(CF(0, 3.9 - k * 0.35, -1.6 + k * 1.5) * CFrame.Angles(rad(-35), 0, 0), V3(0.55, 2.4 - k * 0.45, 1.4), C.spike, MAT.Glass, nil, "Crest", glass(0.1)) end
  hp(CF(0, -1.2, -8.6), V3(3.0, 0.4, 8.8), C.mouth, nil, nil, "MouthRoof")
  jp(CF(0, -0.75, -5.4) * CYZ, V3(9.0, 2.6, 2.6), C.body, MAT.Glacier, Enum.PartType.Cylinder, "Jaw")
  jp(CF(0, -0.75, -10.0), V3(2.6, 2.6, 2.6), C.body, MAT.Glacier, Enum.PartType.Ball, "Chin")
  jp(CF(0, -1.55, -5.4), V3(2.2, 0.3, 8.4), C.belly, MAT.Snow, nil, "JawBelly")
  jp(CF(0, 0.2, -5.2), V3(1.8, 0.3, 6.8), C.mouth, nil, nil, "Tongue")
  for s = -1, 1, 2 do
    for z = 0, 5 do jp(CF(s * 1.1, 0.55, -3.0 - z * 1.15) * CFrame.Angles(0, rad(45), 0), V3(0.45, 0.95, 0.45), C.tooth, nil, nil, "Tooth", function(p) p.CastShadow = false end) end
  end
  for k = -1, 1 do jp(CF(k * 0.8, -2.2, -8.8 + math.abs(k) * 0.8) * CFrame.Angles(rad(14), 0, k * rad(10)), V3(0.5, 2.6 - math.abs(k) * 0.6, 0.5), C.spike, MAT.Glass, nil, "Beard", glass(0.1)) end
  m:SetAttribute("Ice", true)
  m.Parent = parent
  return m
end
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
-- ctrl: list of Vector3 from the tail end to the head joint. opts: headDir, headUp, jaw (0..1), dorsal, wave {amp,len,speed,t},
-- legs = {[k] = CFrame extra rotation at the hip}, legDown (bool: legs hang toward world-down instead of body-down)
function K.pose(m, ctrl, opts)
  opts = opts or {}
  local c = K.bind(m)
  local n = #ctrl
  local P = {ctrl[1] + (ctrl[1] - ctrl[2]), table.unpack(ctrl)}; P[#P + 1] = ctrl[n] + (ctrl[n] - ctrl[n - 1])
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
  local jaw = head * CF(0, -0.6 * K.H, -2.6 * K.H) * CFrame.Angles(rad(36 * (opts.jaw or 0)), 0, 0)
  -- hips
  local hips = {}
  for k, L in ipairs(K.LEGS) do
    local f = frames[L[1]]; local r = K.radius(L[1])
    local hp = (f * CF(L[2] * 0.82 * r, -0.45 * r, 0)).Position
    local hf
    if opts.legDown == false then hf = f - f.Position + hp
    else
      local fw = f.LookVector; local flat = V3(fw.X, 0, fw.Z)
      if flat.Magnitude < 0.15 then flat = V3(f.UpVector.X, 0, f.UpVector.Z) * -1 end
      if flat.Magnitude < 0.05 then flat = V3(0, 0, -1) end
      hf = CFrame.lookAt(hp, hp + flat.Unit)
    end
    local ex = opts.legs and opts.legs[k]
    if ex then hf = hf * ex end
    hips[100 + k] = hf
  end
  local cfs = c.cfs
  for k, p in ipairs(c.parts) do
    local sg = c.seg[k]
    local base = sg == 0 and head or (sg == -1 and jaw or (sg > 100 and hips[sg] or frames[sg]))
    cfs[k] = base * c.off[k]
  end
  workspace:BulkMoveTo(c.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  return head, frames
end
-- formation: f = 0 (nothing) .. 1 (whole dragon). Builds from the tail up, legs with their segment, head last.
function K.form(m, f)
  local c = K.bind(m)
  if c.lastForm == f then return end; c.lastForm = f
  for k, p in ipairs(c.parts) do
    local sg = c.seg[k]
    local ord
    if sg == 0 or sg == -1 then ord = 0.97 elseif sg > 100 then ord = (K.LEGS[sg - 100][1] / K.N) * 0.92 else ord = (sg / K.N) * 0.92 end
    p.LocalTransparencyModifier = (f >= ord) and 0 or 1
  end
end
function K.mouth(head) return head * CF(0, -0.4 * K.H, -14.8 * K.H) end
function K.nose(head) return head * CF(0, 1.6 * K.H, -14.8 * K.H) end
function K.crown(head) return head * CF(0, 3.7 * K.H, -3.4 * K.H) end
return K
