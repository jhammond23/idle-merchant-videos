-- ReplicatedStorage.Lev2Help (Claude, 12-08): one timeline for "I ASKED THE KING WHAT HE ROLLED." (Leviathan Part 2)
-- The turtle, the castle, the cages, the tower, the goldfish, the Leviathan, the king, the hero and the sea are all
-- functions of story time, so every camera angle agrees. Shots call H.world(S, t, opts) and then only place the camera.
local H = {}
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("Lev2Kit"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local C = Color3.fromRGB
H.K, H.M = K, M
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function eout(x) x = clamp(x, 0, 1); return 1 - (1 - x) ^ 2.4 end
local function ein(x) x = clamp(x, 0, 1); return x ^ 2.2 end
local function hash(i, k) local v = sin(i * 12.9898 + k * 78.233) * 43758.5453; return v - math.floor(v) end
H.sm, H.lerp, H.eout, H.ein, H.hash = sm, lerp, eout, ein, hash
H.WATER, H.BED = -7, -22.6
H.JETTY = V3(14010, -1, -17.5)          -- the hero's spot on the jetty (faces north, out to sea)
H.QUAY = V3(14030, 3, -22)              -- where the town watches from
H.KW = V3(14008, -7, -196)              -- where the king comes up (the channel east of the islet, open water to the north)
H.COIN1 = V3(14010, -7, -268)           -- where the last coin lands
H.SHADOW = V3(14010, 0, -720)
-- beats
H.T = {rise = 23.88, slip = 28.42, slide = 29.58, flop = 30.4, foot = 31.27, reach = 46.37, knock = 48.45, crack = 48.95, glass = 50.99,
  turn = 66.97, sit = 75.45, hit = 75.75, tip = 76.12, burst = 78.25, kslide = 80.47, pop = 82.4, free = 83.82, drop = 85.15, catch = 86.05, hold = 86.95,
  up = 88.38, throw = 93.6, plip = 94.92, drain = 96.07, rise2 = 100.28, tagx = 103.64}
local B = H.T

-- ===== light =====
H.PRE = {
  lev_day = {ClockTime = 14.2, Brightness = 2.9, Exposure = 0.02, Ambient = C(92, 96, 108), Outdoor = C(150, 154, 164), AtmD = 0.2, AtmC = C(208, 226, 246), AtmDecay = C(150, 178, 212), Haze = 0.9, Glare = 0.25, Tint = C(255, 252, 246), Sat = 0.2, Con = 0.1, Bloom = 0.45, Diff = 1},
  lev_storm = {ClockTime = 16.2, Brightness = 1.3, Exposure = 0.3, Ambient = C(84, 90, 110), Outdoor = C(112, 122, 148), AtmD = 0.28, AtmC = C(98, 106, 130), AtmDecay = C(40, 46, 66), Haze = 2.0, Glare = 0, Tint = C(214, 224, 246), Sat = -0.05, Con = 0.22, Bloom = 0.9, Diff = 0.5},
}
H.SKY = {lev_day = {0.42, 0.62, C(255, 255, 255), 0}, lev_storm = {0.96, 0.95, C(64, 68, 84), 0}}
function H.light(S, name, b, x)
  for k, v in pairs(H.PRE) do S.presets[k] = v end
  for k, v in pairs(H.SKY) do S.sky[k] = v end
  if b then S.lerpLight(name, b, x) else S.light(name) end
end

-- ===== the Island Turtle =====
H.TROT = CFrame.Angles(0, rad(K.TYAW), 0)
function H.turtleY(t)
  if t < B.rise then return K.REST end
  if t < 74.98 then return lerp(K.REST, K.STAND, eout((t - B.rise) / 1.5)) + 1.3 * sin(clamp((t - 24.7) / 1.0, 0, 1) * math.pi) end
  if t < B.sit then return K.STAND + 3 * sm(74.98, 75.4, t) end
  if t < B.hit then return lerp(K.STAND + 3, K.SIT, ein((t - B.sit) / (B.hit - B.sit))) end
  return K.SIT + 1.6 * math.exp(-(t - B.hit) * 5) * sin((t - B.hit) * 16)
end
function H.turtleCF(t)
  local tilt = rad(2.5) * sm(B.rise, 24.5, t) * (1 - sm(24.8, 25.6, t))
  local bob = (t > 26 and t < 74.9) and 0.35 * sin(t * 0.9) or 0
  return CF(K.TPOS.X, H.turtleY(t) + bob, K.TPOS.Z) * H.TROT * CFrame.Angles(tilt, 0, 0)
end
local HJ = V3(0, 27.5, -35.5)       -- head joint in turtle space
function H.turtlePose(S, tt, t, T, st)
  local out = sm(24.3, 25.8, t)
  local back = sm(B.turn, B.turn + 1.5, t) * (1 - sm(75.2, 75.7, t))
  local tuck = sm(75.3, B.hit, t) * 0.5 + sm(101.3, 102.4, t) * 0.35
  local ret = clamp((1 - out) + tuck, 0, 1)
  -- looking back: the neck swings out to the turtle's right and up, and the head lies across the front of the castle with one eye on the king
  local np = rad(55 * back + 8 * out * (1 - back))
  local neck = CF(0, -10 * ret, 36 * ret) * CFrame.Angles(0, rad(-67) * back, 0) * CFrame.Angles(np, 0, 0) * CF(0, 0, -69.5 * back)
  local head = neck * CFrame.Angles(-rad(55) * back, 0, 0) * CFrame.Angles(0, rad(157) * back, 0)
  S.cj(tt, "Head", head)
  local ne = S.act("NeckExt")
  if ne then
    if back > 0.03 then
      local J = T * (HJ + V3(0, 2, -4)); local E = (T * CF(HJ) * neck).Position
      local len = (E - J).Magnitude
      ne.Size = V3(len + 16, 19, 19); ne.CFrame = CFrame.lookAt((J + E) / 2, E) * CFrame.Angles(0, rad(90), 0)
    else ne.CFrame = CF(0, -400, 0) end
  end
  local step = sm(25.31, 25.75, t) * (1 - sm(25.9, 26.2, t))
  local foot = (sm(31.0, 31.5, t) * (1 - sm(31.9, 32.7, t)) * 26 + sm(31.9, 32.7, t) * 9) * (1 - sm(75.3, 75.6, t))
  S.cj(tt, "FrontL", CFrame.Angles(rad(44) * step + rad(foot), 0, 0))
  st.turtleHead = T * CF(HJ) * head       -- the head joint frame (the face is about 24 studs along its look vector)
  st.back = back
end
-- the eye that looks at the king while the head is turned back
function H.turtleEye(st) return st.turtleHead * V3(-18.2, 11.5, -36.6) end

-- ===== castle =====
function H.castleCF(t, T)
  local tip = 0
  if t > B.tip then local u = t - B.tip; tip = rad(13) * (1 - math.exp(-u * 4.5) * cos(u * 9)) end
  local shake = CF()
  if t > 22.42 and t < B.rise then shake = CF(0.2 * sin(t * 61), 0.12 * sin(t * 47), 0.2 * sin(t * 53)) * CFrame.Angles(rad(0.5) * sin(t * 39), 0, rad(0.5) * sin(t * 43)) end
  return T * K.CREL * shake * CFrame.Angles(-tip, 0, 0)
end
function H.breach(CC) local d = K.TDIR; return CC * (K.TOWER + V3(0, 9, 0) + d * (K.GLASSR + 0.5)), CC:VectorToWorldSpace(d) end
-- water (and fish, and the king) pouring from the tank: ballistic from the breach
function H.fallPos(CC, u, side)
  local b, d = H.breach(CC)
  local p = b + d * (15 * u) + V3(0, -32 * u * u, 0) + (side or 0) * V3(-d.Z, 0, d.X)
  return p, d
end
function H.fallTime(CC) local b = H.breach(CC); return math.sqrt(math.max(0.1, (b.Y - H.WATER)) / 32) end

function H.tower(S, t, CC)
  if not S._shell then
    local r = S.act("CastleRoot"); local n = r and r:GetAttribute("NShell") or 0
    S._shell = {}; for i = 1, n do local p = S.act("Shell" .. i); if p then S._shell[#S._shell + 1] = {p, p:GetAttribute("Rel"), i} end end
  end
  local parts, cfs = {}, {}
  local tw = K.TOWER
  for _, e in ipairs(S._shell) do
    local p, rel, i = e[1], e[2], e[3]
    local base = CC * rel
    local cf = base
    local ry = rel.Position.Y
    local dl = B.crack + 0.2 + math.abs(ry - 36) / 40 * 0.8 + hash(i, 3) * 0.25
    if t >= dl then
      local u = t - dl
      local out = rel.Position - V3(tw.X, ry, tw.Z)
      out = (out.Magnitude > 0.5) and out.Unit or V3(hash(i, 7) - 0.5, 0, hash(i, 8) - 0.5).Unit
      local v = CC:VectorToWorldSpace(out) * (9 + 12 * hash(i, 1)) + V3(0, 5 + 8 * hash(i, 2), 0)
      local pos = base.Position + v * u + V3(0, -36 * u * u, 0)
      cf = CF(pos) * (base - base.Position) * CFrame.Angles(u * (hash(i, 4) - 0.5) * 9, u * (hash(i, 5) - 0.5) * 7, u * (hash(i, 6) - 0.5) * 9)
      if pos.Y < -30 then cf = CF(pos.X, -400, pos.Z) end
    end
    parts[#parts + 1] = p; cfs[#cfs + 1] = cf
  end
  if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
  -- glowing cracks on the stone, then cracks on the glass, then the glass is gone
  local root = S.act("CastleRoot"); if not root then return end
  local sg = sm(B.knock + 0.02, B.knock + 0.5, t) * (1 - sm(B.crack + 0.3, B.crack + 0.9, t))
  local gg = sm(76.5, 77.6, t) * (1 - sm(B.burst, B.burst + 0.15, t))
  for i = 1, 6 do
    local a = root:FindFirstChild("SCrack" .. i); if a then a.Transparency = 1 - clamp(sg * 6 - (i - 1) * 0.8, 0, 1) end
    local b = root:FindFirstChild("GCrack" .. i); if b then b.Transparency = 1 - clamp(gg * 6 - (i - 1) * 0.8, 0, 1) end
  end
  local gl = root:FindFirstChild("Glass"); if gl then gl.Transparency = lerp(0.72, 0.9, sm(B.burst, B.burst + 0.2, t)) end
  -- gold rays out of the tank at the reveal (S._rays: 0..1 set by the shot, default from the timeline)
  local ra = S._rays or (sm(B.glass - 0.1, B.glass + 0.25, t) * (1 - sm(53.0, 54.2, t)))
  local c0 = CC * (tw + V3(0, 34, 0))
  for i = 1, 9 do
    local r = S.act("Ray" .. i)
    if r then
      if ra > 0.01 then
        local a = (i / 9) * 6.283 + t * 0.35
        local dir = (CC:VectorToWorldSpace(K.TDIR) * 1.0 + V3(cos(a) * 0.55, sin(a) * 0.45, sin(a * 1.7) * 0.3)).Unit
        r.CFrame = CFrame.lookAt(c0 + dir * 92, c0 + dir * 200); r.Transparency = 1 - 0.42 * ra
      else r.CFrame = CF(0, -400, 0) end
    end
  end
end

-- ===== goldfish =====
local SW0, SW1, SW2 = V3(13934, -7.1, -190), V3(14000, -7.1, -222), V3(14010, -7.1, -330)
local function swim(s, lat, t, i)
  local p
  if s < 210 then local q = s / 210; p = SW0:Lerp(SW1, q):Lerp(SW1:Lerp(SW2, q), q) else p = SW2 + V3(0, 0, -(s - 210)) end
  local q2 = math.min(1, (s + 2) / 210)
  local p2 = (s + 2 < 210) and SW0:Lerp(SW1, q2):Lerp(SW1:Lerp(SW2, q2), q2) or (SW2 + V3(0, 0, -(s + 2 - 210)))
  local dir = (p2 - p).Unit; local side = V3(-dir.Z, 0, dir.X)
  p = p + side * (lat + 2.5 * sin(t * 5 + i)) + V3(0, 0.5 * math.max(0, sin(t * 3 + i * 1.7)), 0)
  return CFrame.lookAt(p, p + dir)
end
function H.fish(S, t, CC, st)
  local F = S._fish
  if not F then
    local f = S.act("GoldFish"); if not f then return end
    F = {b = {}, tl = {}, s = {}}
    for i = 1, K.NFISH do F.b[i] = f:FindFirstChild("B" .. i); F.tl[i] = f:FindFirstChild("T" .. i); F.s[i] = F.b[i] and F.b[i]:GetAttribute("S") or 1 end
    S._fish = F
  end
  local parts, cfs = {}, {}
  local tw = K.TOWER
  local ft = H.fallTime(CC)
  st.fishCF = {}
  for i = 1, K.NFISH do
    local b = F.b[i]
    if b then
      local s = F.s[i]
      local cf
      local leave = B.burst + hash(i, 9) * 2.6
      if t < leave then
        local sgn = (i % 2 == 0) and 1 or -1
        local a = hash(i, 1) * 6.283 + t * (0.25 + 0.3 * hash(i, 2)) * sgn
        local r = (K.GLASSR - 1.3) * math.sqrt(hash(i, 3))
        local y = 2.5 + (K.TOWH - 5.5) * hash(i, 4) + 0.5 * sin(t * 1.3 + i)
        if t > B.burst then y = math.max(3, y - (t - B.burst) * 22) end
        local lp = V3(tw.X + cos(a) * r, y, tw.Z + sin(a) * r)
        cf = CC * CFrame.lookAt(lp, lp + V3(-sin(a), 0, cos(a)) * sgn)
      elseif t < B.drain + 0.4 then
        local u = t - leave
        if u < ft then
          local p, d = H.fallPos(CC, u, (hash(i, 5) - 0.5) * 12)
          cf = CFrame.lookAt(p, p + d * 15 + V3(0, -64 * u, 0)) * CFrame.Angles(0, 0, u * 6 + i)
        else cf = swim(26 * (u - ft), (hash(i, 6) - 0.5) * 22, t, i) end
      else cf = CF(i, -400, 0) end
      parts[#parts + 1] = b; cfs[#cfs + 1] = cf
      local tl = F.tl[i]; if tl then parts[#parts + 1] = tl; cfs[#cfs + 1] = cf * CF(0, 0, 1.2 * s) * CFrame.Angles(0, 0.5 * sin(t * 9 + i), 0) end
      if i % 10 == 0 then st.fishCF[i / 10] = cf end
    end
  end
  workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  -- little grey tags on some of them (S._ftScale makes them readable from the quay)
  local sc = S._ftScale or 1
  for k = 1, 24 do
    local cf = st.fishCF[k]
    local show = sm(52.9 + (k % 6) * 0.22, 53.1 + (k % 6) * 0.22, t) * (1 - sm(B.tip, B.tip + 0.4, t))
    if S._ftWave then show = sm(S._ftWave + (k % 8) * 0.16, S._ftWave + 0.15 + (k % 8) * 0.16, t) end
    if cf then H.tag(S, "FT" .. k, cf.Position + V3(0, 1.3 * sc, 0), show * sc, 0) end
  end
end

-- ===== the Leviathan =====
local function ellp(phi, y, k) k = k or 1; local a = rad(phi); return V3(-40 * k * sin(a), y, 2 - 46 * k * cos(a)) end
function H.coil(T, k, lift)
  k = k or 1; lift = lift or 0
  local c = {V3(13958, -34, -150), V3(13944, -8, -166)}
  for j = 0, 9 do c[#c + 1] = T * ellp(40 + j * 36, 40 + j * 0.5, k) end
  c[#c + 1] = T * ellp(390, 52, k * 0.92)
  c[#c + 1] = T * V3(-26, 64, -42)
  c[#c + 1] = T * V3(-28, 76 + lift * 0.4, -46 - lift * 0.3)
  c[#c + 1] = T * V3(-22, 87 + lift * 0.7, -50 - lift * 0.6)
  c[#c + 1] = T * V3(-14, 93 + lift, -52 - lift * 0.8)
  c[#c + 1] = T * V3(-6, 95 + lift, -50 - lift)
  return c
end
H.FLOP = {V3(13914, -12, -182), V3(13924, -8.6, -177), V3(13940, -7.6, -184), V3(13962, -7.2, -190), V3(13986, -7, -186), V3(13999, -7, -174), V3(13990, -7, -163), V3(13968, -7, -166), V3(13946, -7, -166),
  V3(13936, -7, -155), V3(13946, -7, -145), V3(13968, -7, -148), V3(13990, -7, -146), V3(14000, -7, -135), V3(13994, -6.8, -124), V3(13980, -6.5, -116), V3(13982, -5.5, -104), V3(13992, -4, -96)}
local function with(base, n0, pts) local o = table.clone(base); for j, p in ipairs(pts) do o[n0 + j - 1] = p end return o end
H.REACH = with(H.FLOP, 14, {V3(13982, 4, -156), V3(13970, 28, -168), V3(13956, 56, -178), V3(13944, 76, -185), V3(13937, 84, -188.5)})
H.WATCH = with(H.FLOP, 14, {V3(13984, 2, -154), V3(13974, 22, -164), V3(13964, 42, -172), V3(13956, 56, -176), V3(13950, 62, -178)})
H.REAR = with(H.FLOP, 1, {V3(13914, -30, -182), V3(13924, -22, -177), V3(13940, -18, -184), V3(13962, -16, -190), V3(13986, -15, -186), V3(13999, -15, -174), V3(13990, -15, -163), V3(13968, -15, -166), V3(13946, -15, -166),
  V3(13936, -15, -155), V3(13946, -14, -145), V3(13958, -12, -146), V3(13956, -8, -150), V3(13950, 8, -152), V3(13942, 28, -154), V3(13934, 48, -157), V3(13926, 62, -160), V3(13918, 68, -162)})
local function mix(a, b, x) local o = {} for i = 1, #a do o[i] = a[i]:Lerp(b[i], x) end return o end
H.mix = mix
-- a neck from the pile (point 13) up to a head joint J, bowed through a control point
local function neckTo(base, J, ctrl)
  local A = base[13]; local o = table.clone(base)
  for j = 1, 5 do local q = j / 5; o[13 + j] = A:Lerp(ctrl, q):Lerp(ctrl:Lerp(J, q), q) end
  return o
end
-- where the falling cage is caught (out past the turtle's nose)
function H.catchPoint(T) return T * V3(-14, 46, -78) end
local FREE = with(H.FLOP, 1, {V3(13932, -16, -168), V3(13938, -8.5, -168)})
function H.levPose(t, T, st)
  local quay = V3(0.45, 0.05, 0.89).Unit
  if t < B.slip then
    local pull = sm(22.42, 22.8, t)
    local c = H.coil(T, 1 - 0.05 * pull + 0.005 * sin(t * 50) * pull, 6 * pull + 0.6 * sin(t * 33) * pull)
    local look = ((T * V3(0, 84, -21)) - c[18]).Unit
    return c, {headDir = look, jaw = 0.25 * pull}
  end
  if t < B.flop then
    local loose = sm(B.slip, B.slide, t)
    local c = H.coil(T, 0.95 + 0.13 * loose, 6 * (1 - loose))
    for i = 3, 18 do c[i] = c[i] + V3(3, -3, 5) * loose end
    local x = ein((t - B.slide) / (B.flop - B.slide))
    local look = ((T * V3(0, 84, -21)) - c[18]).Unit
    return mix(c, H.FLOP, x), {headDir = look:Lerp(quay, x).Unit, jaw = 0.75 * loose * (1 - x) + 0.15}
  end
  if t < B.reach then
    local c = table.clone(H.FLOP)
    local bounce = 2.2 * math.exp(-(t - B.flop) * 4) * math.abs(sin((t - B.flop) * 9))
    local sigh = sm(33.57, 33.95, t) * (1 - sm(34.3, 34.8, t))
    local strain = sm(44.86, 45.3, t)
    for i = 3, 18 do c[i] = c[i] + V3(0, bounce * (i / 18), 0) + V3(4, 0, 3) * strain * ((i - 2) / 16) * (1 + 0.15 * sin(t * 14)) end
    c[18] = c[18] + V3(0, 0.6 * sin(t * 1.2) - 1.6 * sigh + 5 * strain, 0); c[17] = c[17] + V3(0, 2.5 * strain, 0)
    return c, {headDir = quay:Lerp(V3(0.9, 0.2, -0.3).Unit, strain).Unit, jaw = 0.08 + 0.2 * sigh}
  end
  local tower = st.CC * (K.TOWER + V3(0, 36, 0))
  if t < B.free then
    local x = sm(B.reach, 48.15, t)
    local c = mix(H.FLOP, H.REACH, x)
    local away = sm(B.knock + 0.25, 50.2, t)
    c = mix(c, H.WATCH, away)
    local hd = (tower - c[18]); hd = V3(hd.X, hd.Y * 0.3, hd.Z).Unit
    local jab = -5 * sm(48.21, 48.38, t) * (1 - sm(48.38, B.knock, t)) + 2.6 * sm(48.38, B.knock, t) * (1 - sm(B.knock + 0.05, B.knock + 0.3, t))
    c[18] = c[18] + hd * jab + V3(0, 0.8 * sin(t * 1.1), 0); c[17] = c[17] + hd * jab * 0.6
    local look = hd
    if t > B.turn then look = look:Lerp(((st.turtleHead and st.turtleHead.Position or tower) - c[18]).Unit, sm(B.turn, B.turn + 1, t)).Unit end
    return c, {headDir = look, jaw = 0.05}
  end
  -- free: catch the cage, then hold the hero up over the king
  local CP = H.catchPoint(T)
  local d = V3(-0.97, 0, 0.23)
  local JC = CP - d * 6.3 - V3(0, 8.1, 0)
  local JH = V3(14000, 26, -226)
  local catch = neckTo(FREE, JC, V3(13972, 26, -150))
  local hold = neckTo(FREE, JH, V3(13988, 36, -186))
  local c, look
  if t < B.hold then
    local x = sm(B.free, B.catch - 0.05, t)
    c = mix(with(H.WATCH, 1, {FREE[1]:Lerp(H.WATCH[1], 1 - x), FREE[2]:Lerp(H.WATCH[2], 1 - x)}), catch, x)
    local dip = -3 * sm(B.catch - 0.05, B.catch + 0.1, t) * (1 - sm(B.catch + 0.1, B.catch + 0.45, t))
    c[18] = c[18] + V3(0, dip, 0)
    local y = sm(B.catch + 0.15, B.hold, t)
    c = mix(c, hold, y)
    look = d:Lerp(V3(0.18, -0.6, 0.66).Unit, y).Unit
  else
    c = table.clone(hold)
    local dr = sm(B.drain, B.drain + 1.6, t)
    for i = 1, 13 do c[i] = c[i] + V3(0, -10.5 * dr, 0) end
    c[18] = c[18] + V3(0, 0.8 * sin(t * 1.1) - 4 * dr, 0) + V3(0, 3, 7) * sm(101.2, 102.3, t)
    look = V3(0.18, -0.6, 0.66).Unit
    local coin = sm(B.throw, B.throw + 0.5, t) * (1 - sm(B.drain, B.drain + 0.5, t))
    look = look:Lerp(V3(0.1, 0.3, -0.95).Unit, coin):Lerp(V3(0.05, 0.4, -0.92).Unit, sm(B.drain + 0.6, B.drain + 1.6, t)).Unit
  end
  return c, {headDir = look, jaw = 0.05}
end
H.CROWN = CF(0, 3.85 * K.H, -3.0 * K.H)
function H.heroOnHead(h, head, yawOff)
  local hip = h:GetAttribute("Hip") or 3
  local look = head.LookVector; local flat = V3(look.X, 0, look.Z); if flat.Magnitude < 0.05 then flat = V3(0, 0, -1) end
  local p = (head * H.CROWN).Position
  local cf = CFrame.lookAt(p, p + flat.Unit) * CFrame.Angles(0, yawOff or 0, 0) + V3(0, hip, 0)
  h:PivotTo(cf); return cf
end

local gcache = {}
function H.groundAt(x, z)
  local k = math.floor(x) .. "_" .. math.floor(z)
  if gcache[k] == nil then
    local rp = RaycastParams.new(); rp.IgnoreWater = true; rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {workspace.Terrain}
    local r = workspace:Raycast(V3(x, 200, z), V3(0, -400, 0), rp)
    gcache[k] = r and r.Position.Y or H.BED
  end
  return gcache[k]
end
-- ===== cages, pets, the hero and the king =====
function H.cage3CF(t, st, o)
  local hang = st.CC * CF(0, K.CAGEY, K.CAGEZ)
  if o.caged then return hang end
  if t < 15.72 then return nil end
  if t < 16.785 then
    local u = (t - 15.72) / 0.3
    local y = (u < 1) and lerp(24, 0, u * u) or (1.2 * math.exp(-(u - 1) * 3) * math.abs(sin((u - 1) * 5)))
    return CF(H.JETTY.X, H.JETTY.Y + 0.3 + y, H.JETTY.Z)
  end
  if t < 19.14 then
    local e = eout((t - 16.785) / 2.2)
    return st.CC * CF(0.8 * sin(t * 3) * (1 - e), lerp(-30, K.CAGEY, e), lerp(-62, K.CAGEZ, e ^ 2.5))
  end
  if t < B.drop then return hang * CFrame.Angles(0, 0, rad(1.2) * sin(t * 1.3)) end
  if t < B.catch then
    local u = (t - B.drop) / (B.catch - B.drop)
    local P1 = st.T * V3(0, 56, -52); local P2 = H.catchPoint(st.T) + V3(0, 0.4, 0)
    local q = u * u * 0.4 + u * 0.6
    local p = hang.Position:Lerp(P1, q):Lerp(P1:Lerp(P2, q), q)
    return CF(p) * (hang - hang.Position) * CFrame.Angles(rad(360) * u, 0, rad(30) * sin(u * math.pi))
  end
  if t < B.hold then
    local head = st.levHead; if not head then return nil end
    local look = head.LookVector; local flat = V3(look.X, 0, look.Z).Unit
    local p = (head * H.CROWN).Position
    return CFrame.lookAt(p, p + flat) * CF(0, 0.3, 0)
  end
  return nil
end
local function door(cage, base, open)
  local d = cage:FindFirstChild("Door"); if not d then return end
  d.CFrame = base * d:GetAttribute("Rel") * CFrame.Angles(0, rad(118) * open, 0)
end
function H.cages(S, t, st, o)
  for i = 1, 5 do
    local cage = S.act("Cage" .. i)
    if cage then
      local base
      if i == 3 then base = H.cage3CF(t, st, o) else base = st.CC * CF(K.CAGEX[i], K.CAGEY, K.CAGEZ) * CFrame.Angles(0, 0, rad(1) * sin(t * 1.1 + i)) end
      local tp = B.pop + (i - 1) * 0.2
      local u = (t - tp) / 0.25
      local open = (u <= 0) and 0 or ((u < 1) and (u * u * (3 - 2 * u)) or (1 + 0.12 * math.exp(-(u - 1) * 2.5) * cos((u - 1) * 7)))
      if base then
        cage.Base.CFrame = base; door(cage, base, open)
        if i == 3 then st.cage3 = base end
        if t >= tp and not S["_pop" .. i] then S["_pop" .. i] = true; local e = S.act("Pop" .. i); if e then e.CFrame = base * CF(0, 4, -3) end; S.emit("Pop" .. i, 26) end
      else cage.Base.CFrame = CF(i * 20, -400, 0); door(cage, cage.Base.CFrame, 0) end
      local pet = S.act("Pet" .. i)
      if pet and base then
        local yaw = rad(pet:GetAttribute("Yaw") or 0)
        local cf = base * CF(0, 0.5, 0.3) * CFrame.Angles(0, yaw, 0)
        local v = math.max(0, t - tp - 0.15)
        if v > 0 and (i == 1 or i == 2) then        -- the griffin and the phoenix fly off
          local dir = (i == 1) and V3(-0.5, 0.55, 0.6) or V3(0.45, 0.7, 0.5)
          cf = CFrame.lookAt(base.Position + V3(0, 3, 0) + st.CC:VectorToWorldSpace(V3(0, 0, -1)) * math.min(v, 0.4) * 14 + dir * math.max(0, v - 0.3) * 34, base.Position + dir * 400)
          S.wings(pet, 1, 0.7 * sin(t * 16))
        elseif v > 0 then cf = base * CF(0, 0.5, -1.2 * math.min(1, v * 3)) * CFrame.Angles(rad(18) * math.min(1, v * 4) * math.abs(sin(t * 5)), yaw * (1 - math.min(1, v * 3)), 0)
        elseif i == 1 or i == 2 then S.wings(pet, 0.15, 0) end
        pet:PivotTo(cf)
      end
    end
  end
  if not o.serp then local sc = S.act("SerpCage"); if sc then sc.Base.CFrame = CF(0, -420, 0); door(sc, sc.Base.CFrame, 0) end end
end
function H.hero(S, t, st, o)
  local h = S.act("Hero"); if not h then return end
  local hip = h:GetAttribute("Hip") or 3
  local cf
  if st.cage3 and (o.caged or (t >= 15.95 and t < B.hold)) then cf = st.cage3 * CF(0, 0.25 + hip, 1.0)
  elseif t >= B.hold and st.levHead then cf = H.heroOnHead(h, st.levHead, o.heroYaw or 0); st.hero = cf; return cf
  else cf = CF(H.JETTY.X, H.JETTY.Y + hip, H.JETTY.Z) end
  h:PivotTo(cf); st.hero = cf
  return cf
end
function H.king(S, t, st, o)
  local k = S.act("King"); if not k then return end
  local hip = k:GetAttribute("Hip") or 3
  local cf
  if t < B.kslide then
    cf = st.CC * CF(K.BALC + V3(0, hip, 0))
    if t > 22.42 and t < B.rise then cf = cf * CFrame.Angles(rad(5) * sin(t * 13), 0, rad(6) * sin(t * 11)) end
  elseif t < 82.3 then
    local u = (t - B.kslide) / (82.3 - B.kslide)
    local P0 = (st.CC * CF(K.BALC + V3(0, hip, 0))).Position; local b = H.breach(st.CC); local P2 = V3(13936, H.WATER + 1, -191)
    local q = u * u * 0.6 + u * 0.4
    local p = P0:Lerp(b + V3(0, 9, 0), q):Lerp((b + V3(0, 9, 0)):Lerp(P2, q), q)
    cf = CFrame.lookAt(p, p + V3(0.9, 0, 0.43)) * CFrame.Angles(rad(70), 0, 0) * CFrame.Angles(0, u * 5, 0)
  elseif t < B.up then cf = CF(H.KW + V3(0, -14, 0))
  else
    local wy = H.waterY(t)
    local rise = eout((t - B.up) / 0.4)
    local y = math.max(H.groundAt(H.KW.X, H.KW.Z) + hip, lerp(wy - 9, wy - 0.4, rise) + 0.25 * sin(t * 3.2))
    cf = CFrame.lookAt(V3(H.KW.X, y, H.KW.Z), V3(H.KW.X, y, H.KW.Z) + (o.kingLook or V3(0.6, 0, 0.8)))
  end
  k:PivotTo(cf); st.king = cf
  -- the goldfish on his crown (it hops off with the water)
  local f = S.act("CrownFish")
  if f then
    if t >= B.up and t < B.drain + 0.7 then
      local hd = k:FindFirstChild("Head")
      local p = (hd and hd.Position or cf.Position + V3(0, 2, 0)) + V3(0, 1.75, 0)
      local hop = (t - B.drain) / 0.7
      if hop > 0 then p = p + V3(-6, 0, -8) * hop + V3(0, 5 * 4 * hop * (1 - hop) - 6 * hop, 0) end
      f:PivotTo(CFrame.lookAt(p, p + V3(sin(t * 2), 0, cos(t * 2))) * CFrame.Angles(0, 0, 0.35 * sin(t * 14)))
      H.tag(S, "TagG", p + V3(0, 1.5, 0), 0.55 * sm(89.25, 89.4, t) * (1 - sm(B.throw - 1.2, B.throw - 1, t)), 0)
    else f:PivotTo(CF(0, -400, 30)); H.tag(S, "TagG", V3(0, -400, 0), 0, 0) end
  end
  return cf
end

-- ===== the sea =====
function H.waterY(t)
  if t < B.drain then return H.WATER end
  return lerp(H.WATER, -26, sm(B.drain, B.drain + 1.5, t))
end
function H.sea(S, t, st)
  local dr = ein((t - B.drain) / 1.6)
  for i = 1, 2 do
    local p = S.act("FarSea" .. i)
    if p then local b = p:GetAttribute("B"); p.CFrame = (t < B.drain) and b or (b + V3(i == 2 and -2400 * dr or 0, -3 * dr, i == 1 and -2400 * dr or 0)) end
  end
  local slab = S.act("WaterSlab")
  if slab then
    local wy = H.waterY(t)
    slab.CFrame = CF(13905, wy - 12, -10 - 900 * ein((t - B.drain - 0.2) / 1.6))
  end
  local wall = S.act("SeaWall")
  if wall then
    if t > B.drain + 0.3 then
      local z = -330 - 240 * eout((t - B.drain - 0.3) / 5)
      wall.CFrame = CF(13880, -2, z); wall.Transparency = 0.25
      local wf = S.act("SeaWallFoam"); if wf then wf.CFrame = CF(13880, 30, z + 10) end
      if not S._wallOn then S._wallOn = true; S.rate("SeaWallFoam", 60) end
    else wall.CFrame = CF(13880, -400, -500) end
  end
  -- the wave from the rise rolls to the quay
  local rw = S.act("RWave")
  if rw then
    local u = (t - 25.2) / 1.9
    if u > 0 and u < 1.15 then
      local dir = (V3(H.QUAY.X, 0, H.QUAY.Z) - V3(K.TPOS.X, 0, K.TPOS.Z)).Unit
      local p = V3(K.TPOS.X, H.WATER + 1.2 - 1.2 * u, K.TPOS.Z) + dir * lerp(62, 236, u)
      rw.CFrame = CFrame.lookAt(p, p + dir); rw.Transparency = 0.2 + 0.5 * u; rw.Size = V3(200, 7 - 3 * u, 9)
      local f = S.act("RWaveFoam"); if f then f.CFrame = CF(p + V3(0, 3, 0)); f.Size = V3(150, 1, 6) end
      if not S._rwOn then S._rwOn = true; S.rate("RWaveFoam", 90) end
      if u > 0.93 and not S._quayHit then S._quayHit = true; S.emit("QuaySplash", 70) end
    else rw.CFrame = CF(0, -400, 0); if S._rwOn and u >= 1.15 and not S._rwOff then S._rwOff = true; S.rate("RWaveFoam", 0) end end
  end
  -- water pouring off the shell while it stands up
  local T = st.T
  local on = (t > B.rise + 0.1 and t < 27.4)
  for i = 1, 8 do
    local e = S.act("RimFall" .. i)
    if e then local a = (i / 8) * 6.283 + 0.4; e.CFrame = T * CF(cos(a) * 43, 26, 2 + sin(a) * 49) end
  end
  if on and not S._rimOn then S._rimOn = true; for i = 1, 8 do S.rate("RimFall" .. i, 70) end; for i = 1, 6 do S.rate("Spray" .. i, 40) end end
  if (not on) and S._rimOn and not S._rimOff then S._rimOff = true; for i = 1, 8 do S.rate("RimFall" .. i, 0) end; for i = 1, 6 do S.rate("Spray" .. i, 0) end end
  for i = 1, 6 do
    local e = S.act("Spray" .. i)
    if e then local a = (i / 6) * 6.283; e.CFrame = CF(K.TPOS.X + cos(a) * 62, H.WATER + 1, K.TPOS.Z + sin(a) * 76) end
  end
  -- the waterfall out of the tank
  local wf = sm(B.burst, B.burst + 0.25, t) * (1 - sm(81.6, 82.6, t))
  local ft = H.fallTime(st.CC)
  for i = 1, 3 do
    local sh = S.act("FallSheet" .. i); local fo = S.act("FallFoam" .. i)
    local u0, u1 = ft * (i - 1) / 3, ft * i / 3
    local p0 = H.fallPos(st.CC, u0); local p1 = H.fallPos(st.CC, u1)
    if sh then
      if wf > 0.01 then sh.Size = V3(13 + 3 * i, 1.6, (p1 - p0).Magnitude + 1); sh.CFrame = CFrame.lookAt((p0 + p1) / 2, p1); sh.Transparency = 1 - 0.55 * wf else sh.CFrame = CF(0, -400, 0) end
    end
    if fo then fo.CFrame = CF(p1) end
  end
  if wf > 0.5 and not S._fallOn then S._fallOn = true; for i = 1, 3 do S.rate("FallFoam" .. i, 55) end end
  if wf < 0.5 and S._fallOn and not S._fallOff and t > 81 then S._fallOff = true; for i = 1, 3 do S.rate("FallFoam" .. i, 0) end end
  -- the turtle sits: a ring of white water runs out from it
  local sw = S.act("SitWave")
  if sw then
    local u = (t - B.hit) / 1.3
    if u > 0 and u < 1 then local r = 60 + 170 * eout(u); sw.Size = V3(0.6, 2 * r, 2 * r); sw.CFrame = CF(K.TPOS.X, H.WATER + 0.4, K.TPOS.Z) * CFrame.Angles(0, 0, rad(90)); sw.Transparency = 0.45 + 0.55 * u
      if not S._sitSp then S._sitSp = true; for i = 1, 6 do S.emit("Spray" .. i, 60) end end
    else sw.CFrame = CF(0, -400, 0) end
  end
end

-- ===== tags, coins, rings =====
function H.tag(S, name, pos, show, pop)
  local p = S.act(name); if not p then return end
  p.CFrame = CF(pos)
  local bb = p:FindFirstChildOfClass("BillboardGui")
  if bb then
    bb.Enabled = show > 0.01
    local base = p:GetAttribute("W") or 6
    local hgt = p:GetAttribute("Hh") or 1.6
    local s = show * (1 + 0.35 * (pop or 0))
    bb.Size = UDim2.fromScale(hgt * s, base * s)
  end
end
-- a tag that slams in at ta: big, then settles
function H.slam(S, name, pos, t, ta, scale)
  local u = (t - ta) / 0.22
  if u < 0 then H.tag(S, name, pos, 0, 0); return 0 end
  local s = (u < 1) and lerp(2.4, 1, 1 - (1 - u) ^ 2) or (1 + 0.1 * math.exp(-(u - 1) * 3) * cos((u - 1) * 6))
  H.tag(S, name, pos, s * (scale or 1), 0); return 1
end
function H.hideTags(S, names) for _, n in ipairs(names) do H.tag(S, n, V3(0, -400, 0), 0, 0) end end
function H.coin(S, name, t, ta, dur, p0, p1, apex)
  local c = S.act(name); if not c then return end
  local u = (t - ta) / dur
  if u < 0 or u > 1 then c.Transparency = 1; if u < 0 then c.CFrame = CF(p0) end; return nil end
  c.Transparency = 0
  local pos = p0:Lerp(p1, u) + V3(0, apex * 4 * u * (1 - u), 0)
  c.CFrame = CF(pos) * CFrame.Angles(t * 25, t * 9, rad(90))
  return pos
end
function H.ring(S, name, t, ta, pos, maxR, dur)
  local r = S.act(name); if not r then return end
  local u = (t - ta) / (dur or 0.9)
  if u < 0 or u > 1 then r.Transparency = 1; return end
  local rr = 0.5 + (maxR or 5) * (1 - (1 - u) ^ 2)
  r.Size = V3(0.15, rr * 2, rr * 2); r.CFrame = CF(pos) * CFrame.Angles(0, 0, rad(90)); r.Transparency = 0.2 + 0.8 * u
end

-- put shot-only props away (quick stages keep the same objects from shot to shot)
function H.reset(S)
  H.hideTags(S, {"TagL", "TagT", "TagO", "TagS", "Tag1", "Tag2", "Tag3", "TagP2", "TagP4", "TagH", "TagG", "TagX"})
  for i = 1, 24 do H.tag(S, "FT" .. i, V3(0, -400, 0), 0, 0) end
  local gl = S.act("HeroGlow"); if gl then local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 0 end end
  for _, n in ipairs({"Fish1", "Fish2", "Fish3", "Serpent", "StareFish", "CrownFish", "ShockRing"}) do local m = S.act(n); if m then m:PivotTo(CF(0, -400, 0)) end end
  for _, n in ipairs({"Coin1", "Coin2", "Coin3", "Coin4", "LastCoin", "Ring1", "Ring2", "Ring3", "Ring4", "LastRing"}) do local p = S.act(n); if p then p.Transparency = 1 end end
  local sh = S.act("Shadow"); if sh then sh:PivotTo(sh:GetAttribute("Base") or CF(13930, -700, -700)) end
  local sr = S.act("ShockRing"); if sr then for _, p in ipairs(sr:GetChildren()) do if p.Name == "Seg" then p.Transparency = 1 end end end
  local kd = S.act("KnockDust"); if kd then kd.Size = V3(1, 1, 1) end
  for _, d in ipairs(S.stage:GetDescendants()) do if d:IsA("ParticleEmitter") then local r = d:GetAttribute("BaseRate"); if r then d.Rate = r end end end
end
-- auras: the hero's rainbow glow once he is "one of one", the turtle's purple glow once it stands, gold sparkle on the open tank, red on the shadow
function H.aura(S, t, st, o)
  local h = S.act("Hero")
  local on = (o.caged or t >= 12.6) and 1 or 0
  local ha = S.act("HeroAura")
  if ha and st.hero then
    ha.CFrame = CF(st.hero.Position + V3(0, -2.6, 0))
    local l = ha:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 0.9 * on; l.Color = Color3.fromHSV((t * 0.45) % 1, 0.25, 1) end
    if on > 0 and not S._haOn then S._haOn = true; S.rate("HeroAura", 16) end
  end
  if h then local a = h:FindFirstChild("Aura"); if a then a.Enabled = on > 0; a.OutlineColor = Color3.fromHSV((t * 0.45) % 1, 0.6, 1) end end
  local tt = S.act("BigTurtle")
  if tt then
    local a = tt:FindFirstChild("Aura"); local up = t >= B.rise + 0.8
    if a then a.Enabled = up; a.OutlineTransparency = 0.5 + 0.2 * sin(t * 3) end
    if up and not S._tmOn then S._tmOn = true; for _, d in ipairs(tt:GetChildren()) do if d.Name:sub(1, 5) == "AuraP" then local e = d:FindFirstChildOfClass("ParticleEmitter"); if e then e.Rate = 7 end end end end
  end
  local ts = S.act("TankSpark")
  if ts then ts.CFrame = st.CC * CF(K.TOWER + V3(0, 34, 0)); if t >= B.glass and t < B.burst and not S._tsOn then S._tsOn = true; S.rate("TankSpark", 26) end
    if t >= B.burst and S._tsOn and not S._tsOff then S._tsOff = true; S.rate("TankSpark", 0) end end
  if t >= B.rise2 + 0.5 and not S._smOn then S._smOn = true; S.rate("ShadowAura", 40) end
end
-- ===== everything, for story time t =====
-- opts: lev = function(t, T) -> ctrl, opts (overrides the Leviathan), caged = true (the hero is already in his cage), noLev = true,
--       serp = true (the shot places the serpent cage itself), heroYaw, kingLook
function H.world(S, t, o)
  o = o or {}
  local st = {}
  local T = H.turtleCF(t); st.T = T
  local tt = S.act("BigTurtle")
  if tt then tt:PivotTo(T); H.turtlePose(S, tt, t, T, st) end
  local CC = H.castleCF(t, T); st.CC = CC
  local cr = S.act("CastleRoot"); if cr then cr.CFrame = CC end
  H.tower(S, t, CC); H.fish(S, t, CC, st)
  local lev = S.act("Leviathan")
  if lev then
    local c, op
    if o.lev then c, op = o.lev(t, T, st) else c, op = H.levPose(t, T, st) end
    st.levHead = K.pose(lev, c, op); S._levHead = st.levHead
  end
  H.cages(S, t, st, o); H.hero(S, t, st, o); H.king(S, t, st, o); H.sea(S, t, st); H.aura(S, t, st, o)
  return st
end
-- the Leviathan standing up by the jetty (Part 1's rise), for the opening
function H.jettyLev(hy, sway, look)
  local f = hy + 24
  local c = {}
  for i = 1, 12 do c[i] = V3(13977, -520 + i * 36, -58) end
  c[13] = V3(13979, -46, -57); c[14] = V3(13980, -24 + 0.28 * f, -55.5); c[15] = V3(13981 + sway * 0.3, -24 + 0.56 * f, -52)
  c[16] = V3(13983 + sway * 0.7, -24 + 0.82 * f, -48.5); c[17] = V3(13985 + sway * 0.9, -24 + 0.93 * f, -47); c[18] = V3(13986 + sway, hy, -46)
  return c, {headDir = look or (V3(14010, 3, -17.5) - c[18]).Unit, dorsal = V3(-0.7, 0.2, -0.7)}
end
return H
