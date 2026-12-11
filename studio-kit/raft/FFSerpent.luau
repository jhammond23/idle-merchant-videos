-- ReplicatedStorage.FFSerpent (Claude, 12-11): the sea serpents of "FISH FOOD". NEW creature (not the Leviathan):
-- round cranium, long tapering snout with a smiling mouth line, HUGE expressive eyes with lids, fan fin-ears, a tall swept fin crest,
-- barbels, a long scaled body (textured balls) with a cream belly band, dorsal sail fins and a fluke. Colossal = one cyclops eye.
-- build(par, o) -> model ; pose(m, headCF, pts) lays the body along a Catmull-Rom spine through pts (world) and moves every part.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("FFCommon"):Clone())
local SP = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad = math.rad
local M = Enum.Material
local BALL, CYL = Enum.PartType.Ball, Enum.PartType.Cylinder

SP.PAL = {
  hero = {body = C(36, 78, 178), belly = C(238, 230, 208), crest = C(255, 198, 72), eye = C(255, 196, 60), spot = C(110, 240, 255), lid = C(28, 62, 150), mouth = C(60, 24, 40)},
  teal = {body = C(28, 162, 160), belly = C(232, 238, 214), crest = C(206, 250, 236), eye = C(255, 214, 90), lid = C(22, 130, 130), mouth = C(50, 30, 40)},
  coral = {body = C(244, 116, 92), belly = C(255, 230, 204), crest = C(255, 214, 120), eye = C(80, 200, 255), lid = C(210, 90, 74), mouth = C(90, 30, 40)},
  gold = {body = C(234, 180, 52), belly = C(255, 242, 206), crest = C(214, 84, 56), eye = C(70, 160, 255), lid = C(200, 148, 40), mouth = C(80, 34, 30)},
  green = {body = C(34, 112, 74), belly = C(222, 232, 184), crest = C(140, 230, 150), eye = C(255, 200, 70), lid = C(26, 88, 58), mouth = C(40, 30, 30)},
  pearl = {body = C(238, 232, 242), belly = C(255, 250, 246), crest = C(196, 160, 232), eye = C(120, 90, 220), lid = C(214, 204, 224), mouth = C(90, 50, 80)},
  violet = {body = C(116, 74, 182), belly = C(236, 224, 246), crest = C(90, 226, 232), eye = C(255, 210, 80), lid = C(94, 58, 150), mouth = C(50, 24, 50)},
  sky = {body = C(96, 176, 236), belly = C(240, 246, 252), crest = C(255, 160, 80), eye = C(255, 220, 90), lid = C(76, 150, 210), mouth = C(40, 40, 70)},
  colossal = {body = C(26, 34, 58), belly = C(70, 82, 104), crest = C(30, 60, 90), eye = C(120, 255, 240), lid = C(22, 28, 46), mouth = C(10, 10, 16), spot = C(80, 220, 255)},
}
SP.ORDER = {"teal", "coral", "gold", "green", "pearl", "violet", "sky"}

local function mk(m, name, size, col, mat, shape, seg, off, opt)
  local p = Instance.new(opt and opt.wedge and "WedgePart" or "Part")
  p.Name = name; p.Size = size; p.Color = col; p.Material = mat or M.SmoothPlastic
  if shape and not (opt and opt.wedge) then p.Shape = shape end
  p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = not (opt and opt.noShadow)
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  p:SetAttribute("Seg", seg); p:SetAttribute("Off", off)
  if opt and opt.tr then p.Transparency = opt.tr end
  p.CFrame = off; p.Parent = m
  return p
end

-- ===== build =====
-- o = {pal = "teal"|table, s = scale (1 = 24-stud head), lod = 0|1|2, len = body length (studs, unscaled 150), hero = bool, colossal = bool, name}
function SP.build(par, o)
  o = o or {}
  local s = o.s or 1
  local P = type(o.pal) == "table" and o.pal or SP.PAL[o.pal or "teal"]
  local lod = o.lod or 0
  local m = Instance.new("Model"); m.Name = o.name or "Serpent"
  m:SetAttribute("S", s); m:SetAttribute("Lod", lod); m:SetAttribute("Colossal", o.colossal == true); m:SetAttribute("Hero", o.hero == true)
  local tex = lod <= 1
  local scaleKey = o.colossal and "ancient" or "scales"
  local sptS = (o.colossal and 7 or 3.2) * s
  local function T(p, key, spt, tint, tr) if tex then K.tex(p, key, spt, tint, nil, tr) end; return p end
  -- head part helper: off in unit head space (R = 6), size unit
  local function hp(name, off, size, col, mat, shape, opt)
    local o2 = off - off.Position + off.Position * s
    return mk(m, name, size * s, col, mat, shape, 0, o2, opt)
  end
  local body, belly, crest = P.body, P.belly, P.crest
  -- skull and snout
  T(hp("Cranium", CF(0, 0, 0), V3(12, 12, 12), body, M.SmoothPlastic, BALL), scaleKey, sptS, body)
  T(hp("Occiput", CF(0, -0.6, 4.2), V3(11, 11, 11), body, M.SmoothPlastic, BALL), scaleKey, sptS, body)
  T(hp("Snout1", CF(0, -0.9, -5.0), V3(10.6, 10.6, 10.6), body, M.SmoothPlastic, BALL), scaleKey, sptS, body)
  T(hp("Snout2", CF(0, -1.3, -9.4), V3(9.0, 9.0, 9.0), body, M.SmoothPlastic, BALL), scaleKey, sptS, body)
  T(hp("Snout3", CF(0, -1.5, -13.2), V3(7.6, 7.6, 7.6), body, M.SmoothPlastic, BALL), scaleKey, sptS, body)
  T(hp("NoseTip", CF(0, -1.5, -16.4), V3(6.6, 6.6, 6.6), body, M.SmoothPlastic, BALL), scaleKey, sptS, body)
  -- chin / throat (belly colour)
  for i, z in ipairs({-3.5, -8.0, -12.0, -15.2}) do
    local d = ({10.2, 8.6, 7.2, 5.8})[i]
    T(hp("Jaw", CF(0, -3.3 - i * 0.12, z), V3(d, d, d), belly, M.SmoothPlastic, BALL), "belly", 2.2 * s, belly)
  end
  -- smile: mouth line along each side, curling up at the back
  for _, sx in ipairs({-1, 1}) do
    local a, b, c = V3(sx * 2.35, -2.6, -17.2), V3(sx * 3.75, -2.75, -10.5), V3(sx * 4.6, -1.7, -6.0)
    for k, seg in ipairs({{a, b}, {b, c}}) do
      local p0, p1 = seg[1] * s, seg[2] * s
      local d = p1 - p0
      mk(m, "Mouth", V3(d.Magnitude + 0.3 * s, 0.32 * s, 0.32 * s), P.mouth, M.SmoothPlastic, CYL, 0, CFrame.lookAt((p0 + p1) / 2, p1) * ANG(0, rad(90), 0), {noShadow = true})
    end
    -- cheeks
    T(hp("Cheek", CF(sx * 3.9, -1.7, -3.2), V3(6.6, 6.6, 6.6), body, M.SmoothPlastic, BALL), scaleKey, sptS, body)
    -- nostrils
    hp("Nostril", CF(sx * 1.5, 1.4, -18.2), V3(1.0, 1.0, 1.0), P.mouth, M.SmoothPlastic, BALL, {noShadow = true})
  end
  -- nose ridge (darker stripe down the snout)
  local ridgeCol = body:Lerp(C(0, 0, 0), 0.25)
  do
    local p0, p1 = V3(0, 5.2, -2.5) * s, V3(0, 2.0, -16.6) * s
    local d = p1 - p0
    T(mk(m, "Ridge", V3(d.Magnitude, 2.6 * s, 2.6 * s), ridgeCol, M.SmoothPlastic, CYL, 0, CFrame.lookAt((p0 + p1) / 2, p1) * ANG(0, rad(90), 0)), scaleKey, sptS, ridgeCol)
  end
  -- ===== eyes =====
  local eyeN = {}
  local function eye(side, center, d, n)
    -- n = outward unit normal (unit head space)
    local cpos = center * s
    local function ep(name, pos, dd, col, mat, opt)
      local p = mk(m, name, V3(dd, dd, dd) * s, col, mat, BALL, 0, CF(pos), opt); p:SetAttribute("Eye", side); return p
    end
    local sclera = ep("Sclera", cpos, d, C(252, 250, 244), M.SmoothPlastic)
    local iris = ep("Iris", cpos + n * (d * 0.19) * s, d * 0.74, P.eye, M.SmoothPlastic, {noShadow = true})
    local ring = ep("IrisRing", cpos + n * (d * 0.165) * s, d * 0.8, P.eye:Lerp(C(0, 0, 0), 0.45), M.SmoothPlastic, {noShadow = true})
    local pupil = ep("Pupil", cpos + n * (d * 0.36) * s, d * 0.44, C(8, 8, 14), M.SmoothPlastic, {noShadow = true})
    local glint = ep("Glint", cpos + n * (d * 0.49) * s + V3(0, d * 0.13, -d * 0.06) * s, d * 0.13, C(255, 255, 255), M.Neon, {noShadow = true})
    local glint2 = ep("Glint2", cpos + n * (d * 0.48) * s + V3(0, -d * 0.1, d * 0.08) * s, d * 0.06, C(255, 255, 255), M.Neon, {noShadow = true})
    for _, p in ipairs({sclera, iris, ring, pupil, glint, glint2}) do p:SetAttribute("EyeC", cpos); p:SetAttribute("EyeRel", p:GetAttribute("Off").Position - cpos) end
    -- lids (body coloured balls that cover the top/bottom of the eye ball; LidOpen 0..1 moves them)
    local lidU = mk(m, "LidU", V3(d * 1.12, d * 1.12, d * 1.12) * s, P.lid, M.SmoothPlastic, BALL, 0, CF(cpos + V3(0, d * 0.62, d * 0.1) * s))
    lidU:SetAttribute("Eye", side); lidU:SetAttribute("EyeC", cpos); lidU:SetAttribute("LidOpenOff", V3(0, d * 0.62, d * 0.1) * s); lidU:SetAttribute("LidShutOff", V3(0, d * 0.08, d * 0.06) * s)
    T(lidU, scaleKey, sptS, P.lid)
    local lidL = mk(m, "LidL", V3(d * 1.06, d * 1.06, d * 1.06) * s, P.lid, M.SmoothPlastic, BALL, 0, CF(cpos + V3(0, -d * 0.7, d * 0.12) * s))
    lidL:SetAttribute("Eye", side); lidL:SetAttribute("EyeC", cpos); lidL:SetAttribute("LidOpenOff", V3(0, -d * 0.7, d * 0.12) * s); lidL:SetAttribute("LidShutOff", V3(0, -d * 0.2, d * 0.1) * s)
    T(lidL, scaleKey, sptS, P.lid)
    -- brow fin above the eye
    local bc = (center + V3(0, d * 0.62, d * 0.25)) * s
    local bw = mk(m, "Brow", V3(0.5, d * 0.62, d * 1.25) * s, crest, M.SmoothPlastic, nil, 0, CFrame.lookAt(bc, bc + V3(0, 0, 1)) * ANG(rad(-22), 0, side == "L" and rad(-18) or rad(18)), {wedge = true})
    T(bw, "fin", 2 * s, crest)
    eyeN[side] = n
  end
  if o.colossal then
    eye("C", V3(0, 4.4, -6.2), 7.4, V3(0, 0.55, -0.84).Unit)
  else
    eye("L", V3(-4.55, 2.55, -4.6), 6.2, V3(-0.8, 0.24, -0.55).Unit)
    eye("R", V3(4.55, 2.55, -4.6), 6.2, V3(0.8, 0.24, -0.55).Unit)
  end
  -- ===== crest: tall swept fin sails along the top of the skull =====
  local crestN = o.colossal and 9 or 6
  for i = 1, crestN do
    local u = (i - 1) / (crestN - 1)
    local h = (o.colossal and 11 or 8.6) * (1 - 0.45 * u) * (i == 1 and 0.75 or 1)
    local w = 4.2
    local base = V3(0, 5.2 - u * 1.4, -1.5 + u * 9.5)
    local cf = CF(base * s) * ANG(rad(14 + u * 8), 0, 0) * CF(0, h * 0.5 * s, 0)
    local f = mk(m, "Crest", V3(0.42, h, w) * s, crest, M.SmoothPlastic, nil, 0, cf, {wedge = true})
    T(f, "fin", 2.2 * s, crest)
    -- spine rod on the leading edge
    local a = (cf * CF(0, -h * 0.5 * s, -w * 0.5 * s)).Position; local b = (cf * CF(0, h * 0.5 * s, w * 0.5 * s)).Position
    local d = b - a
    mk(m, "Spine", V3(d.Magnitude, 0.5 * s, 0.5 * s), crest:Lerp(C(255, 255, 255), 0.25), M.SmoothPlastic, CYL, 0, CFrame.lookAt((a + b) / 2, b) * ANG(0, rad(90), 0))
  end
  -- fan fin-ears (3 discs per side)
  for _, sx in ipairs({-1, 1}) do
    for k = 0, 2 do
      local ang = rad(-35 + k * 30)
      local cf = CF(V3(sx * 5.4, 0.4, 3.2) * s) * ANG(0, sx * rad(-28), 0) * ANG(ang, 0, 0) * CF(0, 0, 2.6 * s)
      local f = mk(m, "FinEar", V3(0.35, 5.2 - k * 0.6, 5.2 - k * 0.6) * s, crest, M.SmoothPlastic, CYL, 0, cf * ANG(0, 0, 0), {tr = 0.05})
      T(f, "fin", 2 * s, crest)
    end
    -- barbels: long whiskers from the snout (3 pieces, drooping)
    local p = V3(sx * 2.6, -1.2, -16.0)
    local dir = V3(sx * 0.55, -0.15, 0.82).Unit
    for k = 1, 3 do
      local L = (o.colossal and 7 or 5) - k
      local q = p + dir * L
      local a, b = p * s, q * s
      local d = b - a
      mk(m, "Barbel", V3(d.Magnitude + 0.2 * s, (0.5 - k * 0.1) * s, (0.5 - k * 0.1) * s), crest:Lerp(body, 0.35), M.SmoothPlastic, CYL, 0, CFrame.lookAt((a + b) / 2, b) * ANG(0, rad(90), 0))
      p = q; dir = (dir + V3(0, -0.35, 0.1)).Unit
    end
  end
  -- hero: glowing aqua freckles + a pale lightning mark across the nose ridge (reads in every shot)
  if o.hero or o.colossal then
    local spots = {V3(-2.6, 4.6, -1.0), V3(2.6, 4.6, -1.0), V3(-3.6, 3.4, 2.4), V3(3.6, 3.4, 2.4), V3(-4.8, 1.0, 1.4), V3(4.8, 1.0, 1.4), V3(-2.2, 3.2, -9.5), V3(2.2, 3.2, -9.5)}
    for _, sp in ipairs(spots) do local p = hp("Spot", CF(sp), V3(0.9, 0.9, 0.9), P.spot or C(110, 240, 255), M.Neon, BALL, {noShadow = true}); p:SetAttribute("Glow", true) end
  end
  if o.hero then
    local pts = {V3(-1.9, 4.15, -6.0), V3(0.6, 4.3, -8.2), V3(-0.7, 4.0, -9.4), V3(1.8, 3.55, -12.2)}
    for i = 1, #pts - 1 do
      local a, b = pts[i] * s, pts[i + 1] * s; local d = b - a
      mk(m, "Mark", V3(d.Magnitude + 0.5 * s, 0.7 * s, 0.25 * s), C(236, 244, 255), M.SmoothPlastic, nil, 0, CFrame.lookAt((a + b) / 2, b, V3(0, 1, 0)) * ANG(rad(-12), rad(90), 0), {noShadow = true})
    end
  end
  if o.colossal then
    -- barnacles and coral on the skull
    local rng = Random.new(7)
    for i = 1, 70 do
      local th, ph = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0.15, 1.2)
      local base = V3(math.cos(th) * math.sin(ph), math.cos(ph), math.sin(th) * math.sin(ph)) * 6
      local zoff = rng:NextNumber(-12, 4)
      local pos = V3(base.X, base.Y - 0.3, base.Z * 0.6 + zoff)
      local d = rng:NextNumber(0.5, 1.4)
      hp("Barnacle", CF(pos), V3(d, d, d), C(200, 196, 180):Lerp(C(150, 150, 140), rng:NextNumber()), M.Slate, BALL)
      if i % 6 == 0 then hp("Coral", CF(pos + V3(0, 0.6, 0)) * ANG(rng:NextNumber(-0.5, 0.5), 0, rng:NextNumber(-0.5, 0.5)), V3(0.4, 2.2, 0.4), ({C(255, 120, 120), C(255, 170, 90), C(230, 110, 200)})[(i % 3) + 1], M.SmoothPlastic) end
    end
  end
  -- ===== body =====
  local len = (o.len or 150) * s
  local Rb = (o.colossal and 6.4 or 5.4) * s
  local segs = {}
  local acc = 0
  local i = 0
  while acc < len do
    local u = acc / len
    local prof
    if u < 0.1 then prof = 0.86 + 0.14 * (u / 0.1) elseif u < 0.5 then prof = 1 else local x = (u - 0.5) / 0.5; prof = 1 - 0.8 * x ^ 1.4 end
    local r = Rb * prof
    i = i + 1
    segs[i] = {d = acc, r = r}
    acc = acc + r * (lod == 2 and 0.8 or 0.46)
  end
  m:SetAttribute("N", i)
  for k, sg in ipairs(segs) do
    local r = sg.r
    local p = mk(m, "Body", V3(2 * r, 2 * r, 2 * r), body, M.SmoothPlastic, BALL, k, CF())
    p:SetAttribute("D", sg.d)
    T(p, scaleKey, sptS, body)
    if lod <= 1 then
      local b = mk(m, "Belly", V3(1.7 * r, 1.7 * r, 1.7 * r), belly, M.SmoothPlastic, BALL, k, CF(0, -0.3 * r, 0))
      T(b, "belly", 2.4 * s, belly)
    end
    if (lod == 0 and k % 2 == 0) or (lod == 1 and k % 3 == 0) or (lod == 2 and k % 2 == 0) then
      local h = r * 1.05; local w = r * 1.5
      local f = mk(m, "Sail", V3(0.32 * s, h, w), crest, M.SmoothPlastic, nil, k, CF(0, r * 0.78 + h * 0.45, 0) * ANG(rad(8), 0, 0), {wedge = true})
      if lod <= 1 then T(f, "fin", 2.2 * s, crest) end
    end
    if (o.hero or o.colossal) and k % 2 == 1 and lod <= 1 then
      for _, sx in ipairs({-1, 1}) do local sp = mk(m, "Spot", V3(0.16 * r, 0.16 * r, 0.16 * r), P.spot or C(110, 240, 255), M.Neon, BALL, k, CF(sx * 0.93 * r, 0.22 * r, 0), {noShadow = true}); sp:SetAttribute("Glow", true) end
    end
    if k == 3 or k == 4 then
      for _, sx in ipairs({-1, 1}) do
        local f = mk(m, "Flipper", V3(0.35 * s, r * 1.3, r * 2.1), crest, M.SmoothPlastic, nil, k, CF(sx * r * 1.15, -r * 0.25, r * 0.4) * ANG(0, sx * rad(30), sx * rad(55)), {wedge = true})
        if lod <= 1 then T(f, "fin", 2 * s, crest) end
      end
    end
  end
  for _, q in ipairs(m:GetChildren()) do local sg = q:GetAttribute("Seg"); if sg and sg > 0 and q:GetAttribute("D") == nil then q:SetAttribute("D", segs[sg].d) end end
  -- tail fluke
  local nt = #segs
  for _, sx in ipairs({-1, 1}) do
    local r = segs[nt].r
    local f = mk(m, "Fluke", V3(0.35 * s, r * 3, r * 7), crest, M.SmoothPlastic, nil, nt, CF(sx * r * 2.2, 0, r * 2.5) * ANG(0, sx * rad(25), sx * rad(90)), {wedge = true})
    f:SetAttribute("D", segs[nt].d)
    if lod <= 1 then T(f, "fin", 2 * s, crest) end
  end
  m.Parent = par
  return m
end

-- ===== spline =====
local function cr(p0, p1, p2, p3, t)
  local t2, t3 = t * t, t * t * t
  return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end
local function sample(pts, step)
  local out = {pts[1]}
  local n = #pts
  for i = 1, n - 1 do
    local p0, p1, p2, p3 = pts[math.max(1, i - 1)], pts[i], pts[i + 1], pts[math.min(n, i + 2)]
    local L = (p2 - p1).Magnitude
    local k = math.max(2, math.ceil(L / step))
    for j = 1, k do out[#out + 1] = cr(p0, p1, p2, p3, j / k) end
  end
  local acc = {0}
  for i = 2, #out do acc[i] = acc[i - 1] + (out[i] - out[i - 1]).Magnitude end
  return out, acc
end
local function at(out, acc, d)
  if d <= 0 then return out[1], (out[2] - out[1]).Unit end
  for i = 2, #out do
    if acc[i] >= d then
      local x = (d - acc[i - 1]) / math.max(1e-6, acc[i] - acc[i - 1])
      local p = out[i - 1]:Lerp(out[i], x)
      return p, (out[i] - out[i - 1]).Unit
    end
  end
  local n = #out
  return out[n] + (out[n] - out[n - 1]).Unit * (d - acc[n]), (out[n] - out[n - 1]).Unit
end

-- pose(m, headCF, pts): headCF = cranium centre frame (-Z = snout). pts = world points of the spine starting at the back of the head.
-- o.lid = 0..1 (eye open), o.look = world point for the pupils, o.hide = hide segments deeper than this y
function SP.pose(m, headCF, pts, o)
  o = o or {}
  local s = m:GetAttribute("S") or 1
  local start = (headCF * CF(0, -0.6 * s, 7.5 * s)).Position
  local full = {start}
  for _, p in ipairs(pts) do full[#full + 1] = p end
  local out, acc = sample(full, 2 * s)
  local parts, cfs = {}, {}
  local frames = {}
  local lastUp = headCF.UpVector
  local lid = o.lid or 0.85
  for _, p in ipairs(m:GetChildren()) do
    if p:IsA("BasePart") then
      local seg = p:GetAttribute("Seg")
      local off = p:GetAttribute("Off")
      local cf
      if seg == 0 then
        if p.Name == "LidU" or p.Name == "LidL" then
          local c = p:GetAttribute("EyeC"); local a, b = p:GetAttribute("LidShutOff"), p:GetAttribute("LidOpenOff")
          cf = headCF * CF(c + a:Lerp(b, lid))
        elseif p:GetAttribute("EyeRel") and o.look then
          local c = p:GetAttribute("EyeC"); local rel = p:GetAttribute("EyeRel")
          local wc = headCF * c
          local tgt = headCF:PointToObjectSpace(o.look) - c
          local base = rel.Magnitude > 0.01 and rel.Unit or V3(0, 0, -1)
          -- rotate rel from its rest normal toward the target direction (max 35 deg)
          local want = tgt.Unit
          local ang = math.acos(math.clamp(base:Dot(want), -1, 1))
          local axis = base:Cross(want)
          local lim = math.min(ang, rad(o.lookMax or 32))
          local rot = (axis.Magnitude > 1e-4) and CFrame.fromAxisAngle(axis.Unit, lim) or CF()
          cf = headCF * CF(c + rot:VectorToWorldSpace(rel))
          local _ = wc
        else
          cf = headCF * off
        end
      else
        local fr = frames[seg]
        if not fr then
          local d = p:GetAttribute("D")
          if d == nil then
            for _, q in ipairs(m:GetChildren()) do if q.Name == "Body" and q:GetAttribute("Seg") == seg then d = q:GetAttribute("D"); break end end
          end
          local pos, tan = at(out, acc, d or 0)
          local up = V3(0, 1, 0) - tan * tan:Dot(V3(0, 1, 0))
          if up.Magnitude < 0.2 then up = lastUp end
          up = up.Unit
          fr = CFrame.lookAt(pos, pos - tan, up)   -- -Z points back toward the head, so a part's local -Z faces forward
          frames[seg] = fr
        end
        cf = fr * off
      end
      parts[#parts + 1] = p; cfs[#cfs + 1] = cf
    end
  end
  workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  if o.hide then for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") and p:GetAttribute("Seg") ~= 0 then p.Transparency = (p.Position.Y < o.hide) and 1 or (p.Name == "FinEar" and 0.05 or 0) end end end
  return m
end

-- rider point on the head (world CFrame for a standing character's feet, facing the snout)
function SP.top(m, headCF)
  local s = m:GetAttribute("S") or 1
  return headCF * CF(0, 6.0 * s, 1.2 * s)
end

-- a simple rising pose: head at headCF, neck drops back into the water, then nh humps
-- o = {neck = drop length, humps = n, hh = hump height, hl = hump length, water = y}
function SP.risePath(m, headCF, o)
  o = o or {}
  local s = m:GetAttribute("S") or 1
  local wy = o.water or 0
  local back = -headCF.LookVector; back = V3(back.X, 0, back.Z).Unit
  local side = V3(-back.Z, 0, back.X)
  local pts = {}
  local hp = headCF.Position
  local p1 = hp + back * 14 * s + V3(0, -10 * s, 0)
  pts[#pts + 1] = p1
  local yb = wy - 18 * s
  local p2 = V3(hp.X, yb, hp.Z) + back * (30 * s + (hp.Y - wy) * 0.35)
  pts[#pts + 1] = p2
  local cur = p2
  local sw = o.sway or 0.25
  for h = 1, (o.humps or 2) do
    local hl = (o.hl or 46) * s
    local hh = (o.hh or 18) * s * (1 - (h - 1) * 0.25)
    local mid = cur + back * hl * 0.5 + side * (h % 2 == 0 and -1 or 1) * hl * sw
    pts[#pts + 1] = V3(mid.X, wy + hh, mid.Z)
    cur = cur + back * hl + side * (h % 2 == 0 and -1 or 1) * hl * sw * 0.5
    pts[#pts + 1] = V3(cur.X, yb, cur.Z)
  end
  if o.tail ~= false then
    local tp = cur + back * 30 * s
    pts[#pts + 1] = V3(tp.X, wy + 6 * s, tp.Z)
    pts[#pts + 1] = V3(tp.X, wy + 16 * s, tp.Z) + back * 10 * s
  end
  return pts
end

-- glow mode for night: Neon spots brighter, eyes emissive
function SP.glow(m, on, col)
  for _, p in ipairs(m:GetDescendants()) do
    if p:IsA("BasePart") and (p.Name == "Iris") then
      p.Material = on and M.Neon or M.SmoothPlastic
      local l = p:FindFirstChildOfClass("PointLight")
      if on and not l then l = K.plight(p, col or p.Color, 6, p.Size.X * 5) end
      if l then l.Enabled = on end
    end
  end
end

-- war paint: "FISH FOOD" on both sides of the neck at body segment k (+ tribal stripes)
function SP.paint(m, k, o)
  o = o or {}
  local s = m:GetAttribute("S") or 1
  local seg
  for _, q in ipairs(m:GetChildren()) do if q.Name == "Body" and q:GetAttribute("Seg") == k then seg = q; break end end
  if not seg then return end
  local r = seg.Size.X / 2
  local col = o.col or C(255, 240, 90)
  for _, sx in ipairs(o.sides or {-1, 1}) do
    local p = mk(m, "Paint", V3(0.1, r * 0.95, r * 3.4), col, M.SmoothPlastic, nil, k, CF(sx * (r * 1.02), r * 0.12, -r * 0.6) * ANG(0, 0, sx * rad(-12)), {noShadow = true})
    p.Transparency = 1
    local g, t = K.label(p, sx > 0 and Enum.NormalId.Right or Enum.NormalId.Left, "FISH FOOD", {font = o.font or Enum.Font.Bangers, col = col, stroke = o.stroke or C(20, 12, 10), strokeT = 0.15, ppu = 30, li = 0.6, br = 1.4})
    t.Rotation = 0
    -- stripes above and below the words
    for j, dy in ipairs({0.62, -0.48}) do
      local st = mk(m, "PaintStripe", V3(0.12, r * 0.12, r * 3.3), o.col2 or C(255, 90, 70), M.SmoothPlastic, nil, k, CF(sx * (r * 1.0), r * dy, -r * 0.6) * ANG(0, 0, sx * rad(-12 + (j == 1 and -18 or 12))), {noShadow = true})
      st:SetAttribute("PaintStripe", true)
    end
  end
end
return SP
