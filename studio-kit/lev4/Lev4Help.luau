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
  if st.cage3 and (o.caged or (t >= 16.05 and t < B.hold)) then cf = st.cage3 * CF(0, 0.25 + hip, 1.0)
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

-- ===================== Part 3: I BEAT THE WHOLE SEA WITH ONE COIN =====================
-- One timeline for the whole film. Shots call H.w3(S, t, opts) and then only place the camera.
local T3 = {stood = 6.9, tagx = 9.2, send = 12.9, foot = 15.7, chest = 17.8, chomp = 20.5, regrow = 21.6, jump = 22.9, apex = 24.2, hit = 26.45,
  cheer = 27.9, freeze = 29.37, up = 29.95, formed = 31.0, flick1 = 32.64, levLand = 34.95, turtLand = 36.75, laugh = 40.85, hand0 = 43.44, back = 45.6,
  throw = 55.35, palm = 56.33, arm = 58.2, crown2 = 59.75, cloud = 61.0, ripple = 61.6, hole = 64.9, landed = 66.8, taginf = 70.55, flick2 = 75.95,
  fly = 76.0, flat = 78.85, bay = 79.5, sopen = 85.3, coins = 86.3, kcatch = 90.0, kthrow = 91.5, khit = 93.0, out = 94.9, one = 96.9, grow = 97.8}
H.T3 = T3
H.ROOT3 = V3(13950, -30, -440)
H.SROOT = V3(13950, -30, -680)
H.KING3 = V3(14035, -8, -150)
H.HAZ = V3(14013.4, -1, -18.6)
H.LAMP = V3(13932, 64, -77)
H.TFLIP = V3(13975, 6, -190)            -- where the turtle lands on its back
H.BIGSTAR = V3(14500, 2300, -1500)
local T2 = 92                           -- Part 2's end state for the turtle, the castle, the tower and the cages

-- ===== light =====
H.PRE.lev3_day = {ClockTime = 14.2, Brightness = 2.9, Exposure = 0.02, Ambient = C(92, 96, 108), Outdoor = C(150, 154, 164), AtmD = 0.13, AtmC = C(208, 226, 246), AtmDecay = C(150, 178, 212), Haze = 0.5, Glare = 0.2, Tint = C(255, 252, 246), Sat = 0.2, Con = 0.1, Bloom = 0.45, Diff = 1}
H.PRE.lev3_shade = {ClockTime = 14.2, Brightness = 1.5, Exposure = -0.22, Ambient = C(70, 90, 112), Outdoor = C(104, 130, 152), AtmD = 0.13, AtmC = C(190, 216, 240), AtmDecay = C(130, 164, 204), Haze = 0.5, Glare = 0, Tint = C(226, 240, 255), Sat = 0.14, Con = 0.14, Bloom = 0.5, Diff = 1}
H.PRE.lev3_dusk = {ClockTime = 18.55, Brightness = 1.6, Exposure = 0.8, Ambient = C(108, 114, 172), Outdoor = C(132, 140, 208), AtmD = 0.14, AtmC = C(70, 78, 150), AtmDecay = C(24, 26, 66), Haze = 0.5, Glare = 0, Tint = C(224, 230, 255), Sat = 0.16, Con = 0.14, Bloom = 1.0, Diff = 0.8}
H.PRE.lev3_dark = {ClockTime = 19.3, Brightness = 0.3, Exposure = 0.25, Ambient = C(52, 56, 96), Outdoor = C(64, 70, 120), AtmD = 0.18, AtmC = C(20, 22, 50), AtmDecay = C(6, 6, 20), Haze = 0.5, Glare = 0, Tint = C(214, 222, 255), Sat = 0.1, Con = 0.2, Bloom = 1.1, Diff = 0.6}
H.PRE.lev3_star = {ClockTime = 19.3, Brightness = 0.3, Exposure = 0.5, Ambient = C(126, 120, 104), Outdoor = C(150, 144, 124), AtmD = 0.16, AtmC = C(60, 56, 70), AtmDecay = C(10, 10, 24), Haze = 0.5, Glare = 0, Tint = C(255, 246, 226), Sat = 0.12, Con = 0.18, Bloom = 1.3, Diff = 0.6}
H.SKY.lev3_day = {0.42, 0.62, C(255, 255, 255), 0}
H.SKY.lev3_shade = {0.5, 0.66, C(250, 252, 255), 0}
H.SKY.lev3_dusk = {0.3, 0.5, C(126, 124, 176), 0}
H.SKY.lev3_dark = {0.18, 0.5, C(44, 44, 76), 0}
H.SKY.lev3_star = {0.18, 0.5, C(120, 112, 110), 0}
function H.lightAt(S, t)
  if t < T3.hand0 then H.light(S, "lev3_day")
  elseif t < T3.arm then H.light(S, "lev3_day", "lev3_shade", sm(T3.hand0, T3.hand0 + 2.2, t))
  elseif t < T3.hole then H.light(S, "lev3_shade", "lev3_day", sm(T3.arm, T3.arm + 1.6, t))
  elseif t < T3.out then H.light(S, "lev3_day", "lev3_dusk", sm(T3.hole, T3.hole + 2.2, t))
  elseif t < T3.grow then H.light(S, "lev3_dusk", "lev3_dark", sm(T3.out, T3.out + 1.8, t))
  else H.light(S, "lev3_dark", "lev3_star", sm(T3.grow - 0.4, T3.grow + 1.8, t)) end
end

-- ===== the sea (the bay is drained from the first frame; it comes back when the giant falls flat) =====
function H.dry3(t) return 1 - sm(T3.flat + 0.05, T3.flat + 1.9, t) end
function H.sea3(S, t, st, o)
  local d = H.dry3(t); st.dry = d
  local wy = lerp(H.WATER, -27, d); st.wy = wy
  for i = 1, 2 do
    local p = S.act("FarSea" .. i)
    if p then local b = p:GetAttribute("B"); p.CFrame = b + V3(i == 2 and -2400 * d or 0, -3 * d, i == 1 and -2400 * d or 0) end
  end
  local slab = S.act("WaterSlab"); if slab then slab.CFrame = CF(13905, wy - 12, -10 - 900 * d) end
  local rf = S.act("ReturnFoam")
  if rf then
    if d > 0.02 and d < 0.98 then
      rf.CFrame = CF(13930, -4, 300 - 900 * d)
      if not S._rfOn then S._rfOn = true; S.rate("ReturnFoam", 70) end
    elseif S._rfOn and not S._rfOff then S._rfOff = true; S.rate("ReturnFoam", 0) end
  end
end

-- ===== the Island Turtle (it leaps, drops on the giant, gets flicked, lands on its back) =====
local TREST = H.turtleCF(T2)
local TGROUND = V3(13925, K.SIT, -335)
function H.turtle3(t)
  if t < T3.jump then return TREST, 0 end
  if t < T3.apex then
    local u = (t - T3.jump) / (T3.apex - T3.jump); local q = u * u * 0.3 + u * 0.7
    local A, Bc, Cc = TREST.Position, V3(13850, 760, -250), V3(13950, 1060, -440)
    local p = A:Lerp(Bc, q):Lerp(Bc:Lerp(Cc, q), q)
    return CF(p) * H.TROT * CFrame.Angles(rad(-30) * sin(u * math.pi), 0, rad(8) * sin(u * 6)), 0
  end
  if t < T3.hit then
    local u = ((t - T3.apex) / (T3.hit - T3.apex)) ^ 1.7
    return CF(13950, lerp(1060, 615, u), lerp(-440, -412, u)) * H.TROT * CFrame.Angles(rad(8) * u, 0, 0), 0
  end
  if t < T3.flick1 then
    local u = clamp((t - T3.hit) / 1.0, 0, 1)
    local p = V3(13950, 615, -412):Lerp(TGROUND, u * u)
    local b = (u >= 1) and 2.2 * math.exp(-(t - T3.hit - 1.0) * 5) * math.abs(sin((t - T3.hit - 1.0) * 10)) or 0
    return CF(p + V3(0, b, 0)) * H.TROT, 0
  end
  if t < T3.turtLand then
    local u = (t - T3.flick1) / (T3.turtLand - T3.flick1)
    local p = TGROUND:Lerp(H.TFLIP, u) + V3(0, 460 * 4 * u * (1 - u), 0)
    return CF(p) * H.TROT * CFrame.Angles(0, 0, rad(180 + 720) * u) * CFrame.Angles(rad(40) * sin(u * 9), 0, 0), u
  end
  if t < T3.bay + 0.1 then
    local u = t - T3.turtLand
    local b = 3 * math.exp(-u * 4) * math.abs(sin(u * 9))
    return CF(H.TFLIP + V3(0, b, 0)) * H.TROT * CFrame.Angles(0, 0, rad(180)) * CFrame.Angles(rad(2.5) * sin(t * 5), 0, rad(3) * sin(t * 6.3)), 1
  end
  return TREST + V3(0, 2 + 0.4 * sin(t * 0.9), 0), 0
end
function H.back3(S, t, st, o)
  local T, flip = H.turtle3(t)
  if o.T then T = o.T end
  st.T = T; st.flip = flip
  local tt = S.act("BigTurtle")
  if tt then
    tt:PivotTo(T); H.turtlePose(S, tt, T2, T, st)
    if flip > 0.02 then
      local k = (flip >= 1) and 1 or 0.5
      S.cj(tt, "FrontL", CFrame.Angles(rad(30) * sin(t * 13) * k, 0, 0)); S.cj(tt, "FrontR", CFrame.Angles(rad(30) * sin(t * 13 + 2) * k, 0, 0))
      S.cj(tt, "HindL", CFrame.Angles(rad(28) * sin(t * 12 + 1) * k, 0, 0)); S.cj(tt, "HindR", CFrame.Angles(rad(28) * sin(t * 12 + 3.4) * k, 0, 0))
      S.cj(tt, "Head", CF(0, 0, -5 * k) * CFrame.Angles(rad(10) * sin(t * 3), rad(14) * sin(t * 2.2), 0))
    else
      for _, j in ipairs({"FrontR", "HindL", "HindR"}) do S.cj(tt, j, CF()) end
    end
  end
  local CC = (flip > 0.02) and CF(13880, -900, -205) or H.castleCF(T2, T)
  st.CC = CC
  local cr = S.act("CastleRoot"); if cr then cr.CFrame = CC end
  H.tower(S, T2, CC); H.cages(S, T2, st, {})
end

-- ===== the giants =====
local function gput(S, m, cf, melt, wide)
  m:PivotTo(cf)
  S._sk = S._sk or {}
  local sk = S._sk[m]; if sk == nil then sk = m:FindFirstChild("Skin", true) or false; S._sk[m] = sk end
  if sk then
    local rel, s0 = sk:GetAttribute("Rel"), sk:GetAttribute("Size0")
    if rel and s0 then
      if melt and melt > 0.001 then
        local ky, kx = 1 - 0.96 * melt, 1 + (wide or 1.3) * melt
        sk.Size = V3(s0.X * kx, s0.Y * ky, s0.Z * kx)
        sk.CFrame = cf * CF(rel.Position.X * kx, rel.Position.Y * ky, rel.Position.Z * kx) * (rel - rel.Position)
      elseif sk.Size ~= s0 then sk.Size = s0; sk.CFrame = cf * rel end
    end
  end
end
local function park(S, name, far)
  local m = S.act(name); if not m then return end
  S._parked = S._parked or {}
  if not S._parked[name] then S._parked[name] = true; m:PivotTo(CF(H.ROOT3 + V3(0, far or -3000, 0))) end
end
local function unpark(S, name) if S._parked then S._parked[name] = nil end end
local function eyesOf(S, m, col, size, alpha)
  for _, a in ipairs({"EyeA", "EyeB"}) do
    local e = m:FindFirstChild(a)
    if e then
      e.Color = col; e.Size = V3(size, size, size); e.Transparency = alpha or 0
      local l = e:FindFirstChildOfClass("PointLight"); if l then l.Color = col; l.Enabled = (alpha or 0) < 0.5 end
    end
  end
end
function H.gwhich(t)
  if t >= T3.hit and t < T3.up then return false end
  if t >= T3.flat + 0.75 then return false end
  if t >= T3.laugh and t < T3.hole then return "GHold" end
  return "GStand"
end
function H.giant3(S, t, st, o)
  local which = o.g; if which == nil then which = H.gwhich(t) end
  local rise = (t < T3.stood) and lerp(-380, 0, eout(t / T3.stood)) or 0
  local melt = 0
  if t >= T3.up and t < T3.formed + 0.2 then melt = 1 - sm(T3.up, T3.formed - 0.1, t) end
  if t >= T3.flat - 0.15 then melt = sm(T3.flat - 0.15, T3.flat + 0.55, t) end
  local yaw = 180 * sm(T3.hole + 0.1, T3.hole + 1.5, t)
  local lean, pos = 0.6 * sin(t * 0.5), H.ROOT3 + V3(0, rise, 0)
  if which == "GHold" then yaw = -8; lean = 6 + 0.5 * sin(t * 0.5) end
  if t >= T3.hole + 1.2 and t < T3.flick2 then lean = -5 end
  if t >= T3.flick2 then
    local u = clamp((t - T3.flick2) / (T3.flat - T3.flick2), 0, 1)
    local q = eout(u)
    lean = -5 - 72 * q
    yaw = 180 - 72 * sm(0, 0.5, u)
    pos = H.ROOT3 + V3(0, 150 * sin(u * math.pi) + 30 * q, 0) + V3(-0.95, 0, 0.31) * (170 * q)
  end
  if o.gyaw then yaw = o.gyaw end
  if o.lean then lean = o.lean end
  local eyeS = 22 * (1 + 0.3 * sm(T3.apex + 0.3, T3.apex + 0.8, t) * (1 - sm(T3.hit - 0.05, T3.hit, t)) + 0.35 * sm(T3.crown2, T3.crown2 + 0.2, t) * (1 - sm(T3.hole + 2, T3.hole + 3, t)) + 0.5 * sm(T3.flick2 - 1.3, T3.flick2 - 0.9, t))
  local eyeA = (t < 5.9) and 1 or 0
  for _, nm in ipairs({"GStand", "GHold"}) do
    local m = S.act(nm)
    if m then
      if nm == which then
        unpark(S, nm)
        local cf = CF(pos) * CFrame.Angles(0, rad(yaw), 0) * CFrame.Angles(rad(lean), 0, 0)
        gput(S, m, cf, melt, (t >= T3.flick2) and 0.25 or nil)
        eyesOf(S, m, C(255, 70, 48), eyeS * (o.eyeK or 1), (melt > 0.4) and 1 or eyeA)
        st.g = m; st.gname = nm; st.gcf = cf
        st.gtop = cf * (m:GetAttribute("Top") or V3(0, 600, 40))
        st.ghead = cf * (m:GetAttribute("Head") or V3(0, 566, 40))
        st.gheart = cf * (m:GetAttribute("Heart") or V3(0, 430, 30))
        st.gpalm = cf * (m:GetAttribute("Palm") or V3(190, 215, 48))
        st.gmelt = melt
      else park(S, nm) end
    end
  end
  -- the star giant
  local s = S.act("SStand")
  if s then
    local son = o.star; if son == nil then son = t >= T3.hole end
    if son then
      unpark(S, "SStand")
      local drop = (t < T3.landed) and lerp(2200, 0, eout((t - T3.hole) / (T3.landed - T3.hole))) or 0
      local settle = (t >= T3.landed) and 14 * math.exp(-(t - T3.landed) * 3) * sin((t - T3.landed) * 6) or 0
      local cf = CF(H.SROOT + V3(0, drop - math.abs(settle), 0)) * CFrame.Angles(rad(0.4 * sin(t * 0.4) + (o.slean or 0)), 0, 0)
      s:PivotTo(cf)
      st.scf = cf; st.stop = cf * s:GetAttribute("Top"); st.shead = cf * s:GetAttribute("Head"); st.sheart = cf * s:GetAttribute("Heart"); st.shand = cf * s:GetAttribute("HandA")
      local dark = sm(T3.out, T3.out + 1.7, t)
      if S._sdark ~= math.floor(dark * 40) then
        S._sdark = math.floor(dark * 40)
        local sk = s:FindFirstChild("Skin", true); if sk then sk.Color = C(42, 34, 124):Lerp(C(6, 6, 14), dark) end
        local h = s:FindFirstChild("Rim"); if h then h.OutlineTransparency = lerp(0.05, 0.9, dark); h.FillTransparency = lerp(0.66, 1, dark) end
      end
      eyesOf(S, s, C(255, 252, 236), 84, (dark > 0.85) and 1 or 0)
      if t >= T3.landed and not S._sland then S._sland = true; S.emit("StarDust", 60) end
      if dark > 0.05 and not S._sOff then S._sOff = true; for _, d in ipairs(s:GetDescendants()) do if d:IsA("ParticleEmitter") then d.Rate = 0 end end end
    else park(S, "SStand", -4000) end
  end
end
-- the crown of foam on the active sea giant's head
function H.crown3(S, t, st, o)
  local cm = S.act("GCrown"); if not cm then return end
  S._crown = S._crown or (function() local l = {} for i = 1, 10 do l[i] = cm:FindFirstChild("B" .. i) end return l end)()
  local parts, cfs = {}, {}
  local k = sm(6.3, 6.9, t)                                      -- it bursts out as the giant straightens
  local base = st.gtop and (CF(st.gtop) * (st.gcf - st.gcf.Position)) or nil
  local inMouth = t >= T3.chomp and t < T3.regrow
  if inMouth then k = 1 - sm(T3.chomp + 0.25, T3.regrow - 0.05, t) * 0.9 end
  if t >= T3.regrow and t < T3.regrow + 0.8 then k = eout((t - T3.regrow) / 0.6) * (1 + 0.25 * sin((t - T3.regrow) * 14) * math.exp(-(t - T3.regrow) * 5)) end
  if t >= T3.formed - 0.5 and t < T3.formed + 0.4 then k = sm(T3.formed - 0.4, T3.formed + 0.2, t) end
  local pop = (t >= T3.crown2 and t < T3.crown2 + 1.6) and (t - T3.crown2) or nil
  if o.crown ~= nil then k = o.crown end
  if (not base) or (st.gmelt or 0) > 0.2 or k < 0.01 then
    if not S._crownOff then S._crownOff = true; for i = 1, 10 do local b = S._crown[i]; if b then b.CFrame = CF(i * 50, -3000, 0) end end end
    return
  end
  S._crownOff = false
  local mouth = (inMouth and st.levHead) and (st.levHead * CF(0, 1.5, -9)) or nil
  for i = 1, 10 do
    local b = S._crown[i]
    if b then
      local a = (i - 1) / 8 * 6.283
      local spike = i <= 8
      local hK = spike and ((i % 2 == 0) and 2.5 or 1.7) or ((i == 9) and 0.42 or 0.6)
      local wK = spike and 0.56 or ((i == 9) and 2.75 or 2.4)
      local sc = k * (spike and (0.94 + 0.12 * hash(i, 4)) or 1) * (1 + 0.03 * sin(t * 3 + i))
      local off = spike and V3(cos(a) * 42, 8 + 21 * hK * math.max(sc, 0.02), sin(a) * 42) or V3(0, (i == 9) and 4 or 12, 0)
      local cf
      if mouth then cf = mouth * CF(V3(cos(a) * 44, 6 + 6 * (i % 2), sin(a) * 44) * 0.22 * k)
      elseif pop then
        local v = (off.Unit * 60 + V3(0, 150, 0))
        cf = base * CF(off + v * pop + V3(0, -120 * pop * pop, 0)); sc = sc * (1 - sm(0.7, 1.4, pop))
        if pop > 1.0 then cf = base * CF(off); sc = k * sm(1.0, 1.5, pop) end
      else cf = base * CF(off) end
      local sz = (mouth and 13 or 42) * math.max(sc, 0.02)
      if mouth then b.Size = V3(sz, sz * 0.86, sz) else b.Size = V3(sz * wK, sz * hK, sz * wK) end
      parts[#parts + 1] = b; cfs[#cfs + 1] = cf
    end
  end
  workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  if t >= T3.chomp and not S._chomp then S._chomp = true; local e = S.act("CrownPop"); if e then e.CFrame = CF(st.gtop) end; S.emit("CrownPop", 40) end
  if t >= T3.crown2 and not S._pop2 then S._pop2 = true; local e = S.act("CrownPop"); if e then e.CFrame = CF(st.gtop) end; S.emit("CrownPop", 50) end
end
-- three ships hanging in its chest (only shots that ask for them)
function H.ships3(S, t, st, o)
  local sm3 = S.act("Ships"); if not sm3 then return end
  local on = o.ships and st.gheart
  local h = sm3:FindFirstChild("ShipGlow"); if h and h.Enabled ~= (on and true or false) then h.Enabled = on and true or false end
  local sl3 = S.act("ShipSails"); local h2 = sl3 and sl3:FindFirstChild("SailGlow"); if h2 and h2.Enabled ~= (on and true or false) then h2.Enabled = on and true or false end
  local OFF = {V3(-64, 40, -30), V3(58, -6, -40), V3(-10, -66, -20)}
  for i = 1, 3 do
    local s = sm3:FindFirstChild("Ship" .. i)
    if s then
      if on then
        local p = st.gheart + (st.gcf - st.gcf.Position) * OFF[i] + V3(0, 5 * sin(t * 0.9 + i * 2), 0)
        if typeof(o.ships) == "Vector3" then p = o.ships + (p - o.ships) * 0.3 end
        local scf = CF(p) * CFrame.Angles(rad(6) * sin(t * 0.8 + i), rad(70 + i * 40 + 8 * t), rad(8) * sin(t * 0.7 + i * 1.3))
        s:PivotTo(scf); local q = sl3 and sl3:FindFirstChild("Sails" .. i); if q then q:PivotTo(scf) end
        S._shipsOut = false
      elseif not S._shipsOut then s:PivotTo(CF(i * 200, -3000, 0)); local q = sl3 and sl3:FindFirstChild("Sails" .. i); if q then q:PivotTo(CF(i * 200, -3000, 0)) end end
    end
  end
  if not on then S._shipsOut = true end
end
-- a hand, and the stretched arm that joins it to its giant
local function armLink(S, name, a, b, w)
  local m = S.act(name); if not m then return end
  if not a then
    if not (S._armOut and S._armOut[name]) then S._armOut = S._armOut or {}; S._armOut[name] = true; for i = 1, 2 do local p = m:FindFirstChild("A" .. i); if p then p.CFrame = CF(0, -3000, i * 100) end end end
    return
  end
  if S._armOut then S._armOut[name] = false end
  local mid = (a + b) / 2 + V3(0, (a - b).Magnitude * 0.12, 0)
  for i, sg in ipairs({{a, mid, w * 1.1}, {mid, b, w}}) do
    local p = m:FindFirstChild("A" .. i)
    if p then
      local len = (sg[2] - sg[1]).Magnitude
      p.Size = V3(sg[3], len * 1.22, sg[3]); p.CFrame = CFrame.lookAt((sg[1] + sg[2]) / 2, sg[2]) * CFrame.Angles(rad(90), 0, 0)
    end
  end
end
local DOWN = CFrame.Angles(0, 0, math.pi)              -- palm down
function H.handCF(t)                                   -- the sea giant's hand, by story time
  if t >= T3.formed - 0.1 and t < T3.flick1 + 0.9 then
    local come = eout((t - T3.formed + 0.1) / 1.2)
    local w = sm(T3.flick1 - 0.5, T3.flick1 - 0.12, t)
    local f = sm(T3.flick1 - 0.02, T3.flick1 + 0.07, t)
    local ang = 96 + 22 * w - 66 * f
    local p = V3(13958, lerp(330, 132, come), -356) + V3(0, 0, -10 * w + 26 * f)
    return CF(p) * CFrame.Angles(rad(ang), 0, 0), "flick"
  end
  if t >= T3.hand0 - 0.2 and t < T3.cloud then
    local d = sm(T3.hand0 - 0.2, T3.hand0 + 2.6, t)
    local d2 = sm(T3.back, T3.throw, t)
    local up = sm(T3.arm, T3.arm + 2.2, t)
    local p = V3(14006, 330, -260):Lerp(V3(14040, 200, -150), d):Lerp(V3(14052, 182, -126), d2) + V3(0, 140 * up + 2 * sin(t * 1.2), -60 * up)
    return CF(p) * CFrame.Angles(rad(38), 0, 0) * DOWN, "dock"
  end
  return nil
end
function H.shandCF(t)                                  -- the star giant's hand
  if t >= T3.flick2 - 1.45 and t < T3.flick2 + 0.8 then
    local come = eout((t - T3.flick2 + 1.45) / 0.9)
    local w = sm(T3.flick2 - 0.55, T3.flick2 - 0.12, t)
    local f = sm(T3.flick2 - 0.02, T3.flick2 + 0.07, t)
    local ang = 96 + 22 * w - 66 * f
    local p = V3(13950, lerp(900, 648, come), -548) + V3(0, 0, -12 * w + 30 * f)
    return CF(p) * CFrame.Angles(rad(ang), 0, 0), "flick"
  end
  if t >= T3.sopen - 0.8 and t < T3.out then
    local d = eout((t - T3.sopen + 0.8) / 1.4)
    local p = V3(14020, 620, -420):Lerp(V3(14030, 300, -170), d) + V3(0, 3 * sin(t * 1.1), 0)
    return CF(p) * CFrame.Angles(rad(30), 0, 0) * DOWN, "open"
  end
  return nil
end
function H.hands3(S, t, st, o)
  local hand = S.act("GHand")
  if hand then
    local hcf, kind = o.hand, "shot"
    if hcf == nil then hcf, kind = H.handCF(t) end
    if hcf and st.g then
      unpark(S, "GHand"); hand:PivotTo(hcf); st.hand = hcf; st.handKind = kind
      st.palm = hcf * (hand:GetAttribute("Palm") or V3(0, 78, 20))
      st.wrist = hcf * V3(0, 45, -100)
      armLink(S, "GArm", st.gpalm, st.wrist, 78)
    else park(S, "GHand"); armLink(S, "GArm", nil) end
  end
  local sh = S.act("SHand")
  if sh then
    local hcf, kind = o.shand, "shot"
    if hcf == nil then hcf, kind = H.shandCF(t) end
    if hcf and st.scf then
      unpark(S, "SHand"); sh:PivotTo(hcf); st.shandCF = hcf; st.shandKind = kind
      st.spalm = hcf * (sh:GetAttribute("Palm") or V3(0, 78, 20))
      armLink(S, "SArm", st.shand, hcf * V3(0, 45, -100), 110)
    else park(S, "SHand"); armLink(S, "SArm", nil) end
  end
end

-- ===== my Leviathan =====
local Q = {V3(13972, -19, 0), V3(13975, -19, -150), V3(13985, -19, -300), V3(14005, -19, -420), V3(14018, 40, -440), V3(14016, 250, -440), V3(13975, 340, -435),
  V3(13950, 420, -420), V3(13950, 430, -330), V3(13950, 560, -290), V3(13950, 660, -350), V3(13950, 590, -398)}
local QS = {0}
for i = 2, #Q do QS[i] = QS[i - 1] + (Q[i] - Q[i - 1]).Magnitude end
local function qAt(s)
  if s <= 0 then return Q[1] + (Q[1] - Q[2]).Unit * (-s) end
  if s >= QS[#QS] then return Q[#Q] end
  for i = 2, #Q do if s <= QS[i] then return Q[i - 1]:Lerp(Q[i], (s - QS[i - 1]) / (QS[i] - QS[i - 1])) end end
  return Q[#Q]
end
local function followPath(sHead, lift)
  local c = {}
  for i = 1, 18 do c[i] = qAt(sHead - (18 - i) * 22.6) end
  if lift and lift > 0 then c[18] = c[18] + V3(0, 34 * lift, 0); c[17] = c[17] + V3(0, 21 * lift, 0); c[16] = c[16] + V3(0, 8 * lift, 0); c[15] = c[15] + V3(0, 2 * lift, 0) end
  return c
end
local function ringPose(c, R, ph, turns, tilt)
  local o = {}
  local rot = CFrame.Angles(tilt or 0, 0, 0)
  for i = 1, 18 do
    local a = ph + i * (6.283 * (turns or 2.2) / 18)
    o[i] = c + rot * V3(cos(a) * R, (i - 9.5) * 0.9, sin(a) * R)
  end
  return o
end
local GCOIL = V3(13988, -17, -326)
local function groundCoil(t, lookUp)
  local o = ringPose(GCOIL, 30, 0.4, 1.9)
  for i = 1, 18 do o[i] = V3(o[i].X, -19 + math.max(0, i - 14) * 1.5, o[i].Z) end
  o[16] = GCOIL + V3(6, -6, 10); o[17] = GCOIL + V3(4, 6 + 10 * lookUp, 16); o[18] = GCOIL + V3(2, 16 + 18 * lookUp, 20)
  return o
end
local SCARF = {}
do
  local L0 = H.LAMP
  local pts = {V3(26, -44, 22), V3(22, -40, 12), V3(17, -34, 4), V3(13, -22, 1), V3(11, -10, 0)}
  for _, p in ipairs(pts) do SCARF[#SCARF + 1] = L0 + p end
  for k = 0, 7 do local a = rad(0 + k * 56); SCARF[#SCARF + 1] = L0 + V3(cos(a) * 10.5, 0.6 * k - 2, sin(a) * 10.5) end
  for _, p in ipairs({V3(12, -6, -6), V3(14, -18, -9), V3(15, -28, -10), V3(15, -36, -9), V3(14.5, -42, -7)}) do SCARF[#SCARF + 1] = L0 + p end
end
local REST_S = 150
function H.levPose3(t, st)
  -- back beside the jetty for the ending
  if t >= T3.coins + 0.6 then
    local back = sm(T3.coins + 0.6, T3.coins + 2.6, t)
    local c = followPath(REST_S, 1)
    local fl = math.max(0, (st.wy or -27) - 1.2 - (-19))
    for i = 1, 18 do c[i] = c[i] + V3(0, fl * ((i < 15) and 1 or 0.6), 0) end
    c[18] = c[18] + V3(20, 4 + 0.8 * sin(t * 1.1), 106); c[17] = c[17] + V3(12, 0, 64); c[16] = c[16] + V3(5, 0, 28)
    local teeth = sm(T3.grow, T3.grow + 0.6, t)
    local c2 = mix(SCARF, c, back)
    return c2, {headDir = V3(-0.25, 0.42 + 0.25 * teeth, -0.87).Unit, jaw = 0.06 + 0.5 * teeth}
  end
  if t >= T3.levLand - 0.05 then
    local c = table.clone(SCARF)
    local wob = math.exp(-(t - T3.levLand) * 3) * sin((t - T3.levLand) * 12)
    for i = 14, 18 do c[i] = c[i] + V3(3 * wob, 0, 2 * wob) * ((i - 13) / 5) end
    local wave = sm(38.9, 39.2, t) * (1 - sm(39.7, 40.0, t))
    c[1] = c[1] + V3(0, 14 * wave + 3 * wave * sin(t * 22), -4 * wave); c[2] = c[2] + V3(0, 6 * wave, 0)
    return c, {headDir = V3(0.5, -0.75, 0.42).Unit, jaw = 0.12 + 0.1 * math.abs(wob)}
  end
  if t >= T3.flick1 then
    local u = (t - T3.flick1) / (T3.levLand - T3.flick1)
    local p = GCOIL:Lerp(H.LAMP + V3(4, 10, 0), u) + V3(0, 330 * 4 * u * (1 - u), 0)
    local c = ringPose(p, 24, t * 9, 2.4, t * 5)
    if u > 0.9 then c = mix(c, SCARF, sm(0.9, 1, u)) end
    return c, {jaw = 0.6}
  end
  if t >= T3.hit then
    local u = sm(T3.hit, T3.hit + 1.1, t)
    local c = mix(followPath(QS[#QS], 0), groundCoil(t, 0), u)
    local look = sm(T3.formed - 0.6, T3.formed + 0.3, t)
    if u >= 1 then c = groundCoil(t, look) end
    return c, {headDir = V3(-0.3, -0.2 + 1.2 * look, -0.6).Unit, jaw = 0.1 + 0.35 * look}
  end
  -- the charge: up the leg, out of the chest, onto the crown
  local s, lift, jaw = REST_S, 1, 0.06
  if t >= T3.send then
    local a = sm(T3.send, T3.foot, t)
    s = lerp(REST_S, QS[4], a * a * 0.5 + a * 0.5); lift = 1 - sm(T3.send, T3.send + 0.5, t); jaw = 0.25
  end
  if t >= T3.foot then s = lerp(QS[4], QS[8], (t - T3.foot) / (T3.chest - T3.foot)); lift = 0 end
  if t >= T3.chest then s = lerp(QS[8], QS[9], eout((t - T3.chest) / 0.5)); jaw = 0.5 end
  if t >= T3.chest + 0.5 then s = lerp(QS[9], QS[11], sm(T3.chest + 0.5, T3.chomp - 0.05, t)); jaw = 1 end
  if t >= T3.chomp - 0.05 then s = lerp(QS[11], QS[12], sm(T3.chomp - 0.05, T3.chomp + 0.12, t)); jaw = 1 - sm(T3.chomp, T3.chomp + 0.06, t) * 0.9 end
  local c = followPath(s, lift)
  local opt = {jaw = jaw}
  if t < T3.send then
    c[18] = c[18] + V3(26, 6 + 1.2 * sin(t * 1.1), 96); c[17] = c[17] + V3(16, 2, 58); c[16] = c[16] + V3(6, 0, 24)      -- its head is up beside the jetty
    opt.headDir = V3(-0.2, 0.5, -0.85).Unit
  elseif t >= T3.regrow - 0.3 and t < T3.hit then
    opt.headDir = V3(0.3, -0.5, 0.8).Unit       -- staring at the new crown
  end
  return c, opt
end
function H.lev3(S, t, st, o)
  local lev = S.act("Leviathan"); if not lev then return end
  local c, op
  if o.lev then c, op = o.lev(t, st) else c, op = H.levPose3(t, st) end
  st.levHead = K.pose(lev, c, op); S._levHead = st.levHead; st.levC = c
  local top = o.levTop; if top == nil then top = (t >= T3.foot - 0.1 and t < T3.chest + 0.15) end
  if S._levTop ~= top then
    S._levTop = top
    local h = lev:FindFirstChild("Aura")
    if h then h.DepthMode = top and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded; h.FillTransparency = top and 0.25 or 0.95; h.OutlineTransparency = top and 0 or 0.3 end
  end
end

-- ===== people =====
local function hipOf(m) return m:GetAttribute("Hip") or 3 end
function H.people3(S, t, st, o)
  local h = S.act("Hero")
  if h then
    local cf = CF(H.JETTY.X, H.JETTY.Y + hipOf(h), H.JETTY.Z) * CFrame.Angles(0, rad(o.heroYaw or 0), 0)
    h:PivotTo(cf); st.hero = cf
  end
  local z = S.act("LilHaz")
  if z then
    local cf = CF(H.HAZ.X, H.HAZ.Y + hipOf(z), H.HAZ.Z) * CFrame.Angles(0, rad(o.hazYaw or 0), 0)
    z:PivotTo(cf); st.haz = cf
  end
  local k = S.act("King")
  if k then
    local hip = hipOf(k)
    local p
    if t < T3.bay then p = V3(H.KING3.X, math.max(H.groundAt(H.KING3.X, H.KING3.Z), -9.5) + hip, H.KING3.Z)
    else
      if not H._k4 then
        local best, bx = 99, 14026
        for x = 14019, 14031, 0.5 do local g = H.groundAt(x, -36); if math.abs(g + 8.6) < best then best = math.abs(g + 8.6); bx = x end end
        H._k4 = V3(bx, H.groundAt(bx, -36), -36)
      end
      p = H._k4 + V3(0, hip, 0)
    end
    local look = o.kingLook or ((t < T3.bay) and V3(-0.2, 0, 1) or V3(-0.75, 0, 0.66))
    local cf = CFrame.lookAt(p, p + look)
    k:PivotTo(cf); st.king = cf
  end
  -- the town steps back from the hand
  local b = sm(T3.back, T3.back + 1.5, t) * (1 - sm(T3.landed + 9, T3.landed + 10.5, t))
  if S._backB ~= math.floor(b * 60) then
    S._backB = math.floor(b * 60)
    for _, m in ipairs(S.stage:GetChildren()) do
      if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and m.Name ~= "Hero" and m.Name ~= "King" and m.Name ~= "LilHaz" then
        local home = m:GetAttribute("Home3"); if not home then home = m:GetPivot(); m:SetAttribute("Home3", home) end
        local d = V3(14034, home.Y, -6) - home.Position; d = V3(d.X, 0, d.Z)
        local step = (d.Magnitude > 0.5) and d.Unit * math.min(7, d.Magnitude * 0.7) or V3()
        m:PivotTo(home + step * b)
      end
    end
  end
end

-- ===== rain, rainbow, rings, night, stars, coins =====
local function emitterOf(S, name)
  S._em = S._em or {}
  local e = S._em[name]
  if e == nil then local p = S.act(name); e = p and p:FindFirstChildOfClass("ParticleEmitter") or false; S._em[name] = e end
  return e or nil
end
function H.fx3(S, t, st, o)
  local slow = 1 / (S.SLOW or 3)
  -- the burst
  if t >= T3.hit and t < T3.hit + 0.4 and not S._burst then
    S._burst = true
    local R = H.ROOT3
    for i, off in ipairs({V3(0, 420, 30), V3(0, 560, 40), V3(-150, 330, 40), V3(150, 330, 40), V3(0, 150, 30)}) do local p = S.act("Burst" .. i); if p then p.CFrame = CF(R + off) end; S.emit("Burst" .. i, 34) end
  end
  local raining = (t >= T3.hit + 0.1 and t < T3.freeze)
  local frozen = (t >= T3.freeze and t < T3.up)
  local rising = (t >= T3.up and t < T3.formed + 0.3)
  local mode = raining and 1 or (frozen and 2 or (rising and 3 or 0))
  if S._rainMode ~= mode then
    S._rainMode = mode
    for _, nm in ipairs({"RainSheet", "DockRain"}) do
      local e = emitterOf(S, nm)
      if e then
        e.Rate = (mode == 1) and ((nm == "RainSheet") and 520 or 200) or 0
        e.TimeScale = (mode == 2) and 0 or slow
        e.Acceleration = (mode == 3) and V3(0, (nm == "RainSheet") and 520 or 150, 0) or V3(0, 0, 0)
        if mode == 0 then e:Clear() end
      end
    end
  end
  local rb = S.act("Rainbow")
  if rb then
    local a = 0.5 * sm(T3.hit + 0.9, T3.cheer, t) * (1 - sm(T3.freeze + 0.1, T3.up + 0.3, t))
    if o.rainbow then a = o.rainbow end
    if S._rbA ~= math.floor(a * 30) then S._rbA = math.floor(a * 30); for _, p in ipairs(rb:GetChildren()) do p.Transparency = 1 - a end end
  end
  -- rings spreading under the clouds
  for r = 1, 3 do
    local m = S.act("SkyRing" .. r)
    if m then
      local u = (t - (T3.ripple - 0.5 + (r - 1) * 0.5)) / 3.0
      if u > 0 and u < 1 then
        local R = 60 + 1500 * eout(u); local a = 1 - (0.25 + 0.75 * u)
        local c0 = V3(13950, 1320, -420)
        for i, p in ipairs(m:GetChildren()) do
          local an = i / 36 * 6.283
          local pos = c0 + V3(cos(an) * R, 0, sin(an) * R)
          p.Size = V3(R * 6.283 / 36 + 6, 8, 14 + 10 * u); p.CFrame = CFrame.lookAt(pos, pos + V3(cos(an), 0, sin(an))); p.Transparency = 1 - a
        end
        S["_ring" .. r] = true
      elseif S["_ring" .. r] then S["_ring" .. r] = false; for _, p in ipairs(m:GetChildren()) do p.Transparency = 1; p.CFrame = CF(0, -3000, 0) end end
    end
  end
  -- the night opening over the bay, the shaft of light
  local nd = S.act("NightDisc")
  if nd then
    local u = (t >= T3.hole - 0.1 and t < T3.landed + 1.7) and eout((t - T3.hole + 0.1) / 1.3) * (1 - sm(T3.landed + 0.5, T3.landed + 1.6, t)) or 0
    if o.disc then u = o.disc end
    if u > 0.01 then nd.Size = V3(8, 2040 * u, 2040 * u); nd.CFrame = CF(13950, 2120, -680) * CFrame.Angles(0, 0, rad(90)) else nd.CFrame = CF(13950, -3000, -680) * CFrame.Angles(0, 0, rad(90)) end
  end
  local shf = S.act("Shaft")
  if shf then
    local u = sm(T3.hole + 0.1, T3.hole + 0.7, t) * (1 - sm(T3.landed + 0.6, T3.landed + 1.8, t))
    if u > 0.01 then shf.Size = V3(2040, 760, 760); shf.CFrame = CF(13950, 1000, -680) * CFrame.Angles(0, 0, rad(90)); shf.Transparency = 1 - 0.2 * u else shf.CFrame = CF(13950, -3000, -680) * CFrame.Angles(0, 0, rad(90)) end
  end
  -- the stars
  local dome = S.act("Dome")
  if dome then
    S._stars = S._stars or dome:GetChildren()
    S._starA = S._starA or {}
    local on = sm(T3.hole + 0.6, T3.hole + 2.6, t)
    for i, p in ipairs(S._stars) do
      local a = on * (1 - sm(T3.out + 1.5 * hash(i, 3), T3.out + 1.5 * hash(i, 3) + 0.14, t))
      local q = math.floor(a * 12)
      if S._starA[i] ~= q then S._starA[i] = q; p.Transparency = 1 - a end
    end
  end
  local big = S.act("BigStar")
  if big then
    local on = (o.bigStar ~= nil) and o.bigStar or sm(T3.hole + 0.6, T3.hole + 2.6, t)
    if on > 0.01 then
      local g = sm(T3.grow, T3.grow + 5.2, t)
      local sz = lerp(34, 620, g * g * 0.5 + g * 0.5)
      big.Size = V3(sz, sz, sz); big.CFrame = CF(H.BIGSTAR); big.Transparency = 1 - on
    else big.CFrame = CF(14500, -3000, -1500) end
  end
  -- the thrown coin and its comet
  local zc = st.haz and (st.haz.Position + V3(0.9, 1.4, -0.6)) or H.HAZ
  if st.palm and t >= T3.throw - 0.05 and t < T3.palm + 0.05 then
    local c = S.act("LastCoin"); if c then local tr = c:FindFirstChildOfClass("Trail"); if tr and not tr.Enabled then tr.Enabled = true; tr.WidthScale = NumberSequence.new(0.07) end end
    H.coin(S, "LastCoin", t, T3.throw, T3.palm - T3.throw, zc, st.palm, 10)
  else local c = S.act("LastCoin"); if c and c.Transparency < 1 then c.Transparency = 1 end end
  local cm = S.act("Comet")
  if cm then
    local path = S._cpath
    if st.palm and st.g and t >= T3.palm - 0.02 and t < T3.cloud + 0.5 then
      local R = st.gcf
      path = {st.palm, st.palm + (st.wrist - st.palm) * 0.9, (st.wrist + st.gpalm) / 2 + V3(0, 30, 0), st.gpalm, R * V3(150, 500, 30), R * V3(40, 545, 44), st.gtop - V3(0, 20, 0), st.gtop + V3(0, 1100, 0)}
      local TT = {T3.palm, T3.palm + 1.2, T3.arm + 0.25, T3.arm + 0.6, T3.arm + 1.0, T3.crown2 - 0.2, T3.crown2, T3.cloud}
      local function at(tt)
        if tt <= TT[1] then return path[1] end
        for i = 2, #TT do if tt <= TT[i] then return path[i - 1]:Lerp(path[i], (tt - TT[i - 1]) / (TT[i] - TT[i - 1])) end end
        return path[#path]
      end
      for i = 1, 10 do local b = cm:FindFirstChild("C" .. i); if b then b.CFrame = CF(at(t - (i - 1) * 0.035)) end end
      S._cometOut = false
    elseif not S._cometOut then S._cometOut = true; for i = 1, 10 do local b = cm:FindFirstChild("C" .. i); if b then b.CFrame = CF(i * 20, -3000, 0) end end end
  end
  if st.palm then
    for i = 1, 3 do H.ring(S, "PalmRing" .. i, t, T3.palm + (i - 1) * 0.16, st.palm, 22 + i * 12, 1.1) end
  end
  -- the king's coin
  if st.king and st.sheart and t >= T3.kthrow - 0.05 and t < T3.khit + 0.1 then
    local c = S.act("KCoin"); if c then local tr = c:FindFirstChildOfClass("Trail"); if tr and not tr.Enabled then tr.Enabled = true; tr.WidthScale = NumberSequence.new(0.07) end end
    H.coin(S, "KCoin", t, T3.kthrow, T3.khit - T3.kthrow, st.king.Position + V3(0.6, 2.2, 0), st.sheart, 60)
  else local c = S.act("KCoin"); if c and c.Transparency < 1 then c.Transparency = 1 end end
  -- coins over the town
  local cr = S.act("CoinRain")
  if cr then
    S._rain = S._rain or cr:GetChildren()
    if t >= T3.coins - 0.2 and t < T3.out then
      local parts, cfs = {}, {}
      for i, c in ipairs(S._rain) do
        local x, z, t0, v = c:GetAttribute("X"), c:GetAttribute("Z"), c:GetAttribute("T"), c:GetAttribute("V")
        local u = t - T3.coins - t0
        local y = 120 - v * u * 3
        local land = (x > 13996 and x < 14052 and z > -24 and z < 30) and 4.4 or 0
        if u < 0 or y < land - 0.2 then cfs[#cfs + 1] = CF(i, -3000, 0) else cfs[#cfs + 1] = CF(x + 2 * sin(t * 1.3 + i), y, z + 2 * cos(t * 1.1 + i)) * CFrame.Angles(t * 5 + i, t * 3, rad(90)) end
        parts[#parts + 1] = c
      end
      workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
      if not S._cgOn then S._cgOn = true; S.rate("CoinGlitter", 90) end
      S._crOut = false
    elseif not S._crOut then
      S._crOut = true; for i, c in ipairs(S._rain) do c.CFrame = CF(i, -3000, 0) end
      if S._cgOn then S.rate("CoinGlitter", 0) end
    end
  end
  -- flick rings
  for i, tf in ipairs({T3.flick1, T3.flick2}) do
    local r = S.act("FlickRing" .. i)
    if r then
      local u = (t - tf) / 0.45
      local at = (i == 1) and (st.hand and st.hand * V3(0, 0, 100)) or (st.shandCF and st.shandCF * V3(0, 0, 100))
      if u > 0 and u < 1 and at then local R = 30 + ((i == 1) and 220 or 190) * eout(u); r.Size = V3(2, R * 2, R * 2); r.CFrame = CF(at) * CFrame.Angles(0, rad(90), 0); r.Transparency = 0.4 + 0.6 * u
      else r.CFrame = CF(0, -900, 0); r.Transparency = 1 end
    end
  end
  -- when the giant falls flat
  if t >= T3.flat and not S._flat then S._flat = true; S.emit("FlatSplash", 80) end
end
-- auras: my rainbow one-of-one glow from the start; Lil Haz once the sky answers
function H.aura3(S, t, st, o)
  local h = S.act("Hero")
  local ha = S.act("HeroAura")
  if ha and st.hero then
    ha.CFrame = CF(st.hero.Position + V3(0, -2.6, 0))
    local l = ha:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 0.9; l.Color = Color3.fromHSV((t * 0.45) % 1, 0.25, 1) end
    if not S._haOn then S._haOn = true; S.rate("HeroAura", 16) end
  end
  if h then local a = h:FindFirstChild("Aura"); if a then a.Enabled = true; a.OutlineColor = Color3.fromHSV((t * 0.45) % 1, 0.6, 1) end end
  local za = S.act("HazAura")
  if za and st.haz then
    za.CFrame = CF(st.haz.Position + V3(0, -2.4, 0))
    if t >= T3.landed and not S._zaOn then S._zaOn = true; S.rate("HazAura", 14) end
  end
  local tt = S.act("BigTurtle"); if tt then local a = tt:FindFirstChild("Aura"); if a then a.Enabled = true; a.OutlineTransparency = 0.5 + 0.2 * sin(t * 3) end end
end
-- name and rarity tags that most shots want
function H.tags3(S, t, st, o)
  if st.hero then H.tag(S, "TagH", st.hero.Position + V3(0, 4.4, 0), (o.tagMe == true) and 1 or 0, 0) end
  local tz = S.act("TagHaz"); local bz = tz and tz:FindFirstChildOfClass("BillboardGui"); if bz then bz.Brightness = (t >= T3.hole) and 0.42 or 1 end
  if st.haz then H.tag(S, "TagHaz", st.haz.Position + V3(0, o.tagHazY or 5.6, 0), (o.tagHaz ~= true) and 0 or sm(47.9, 48.1, t) * (1 + 0.3 * math.exp(-math.max(0, t - 48.1) * 8)), 0) end
end
function H.reset3(S)
  H.reset(S)
  H.hideTags(S, {"TagXG", "TagInf", "TagHaz", "TagK2"})
  for _, n in ipairs({"KCoin", "PalmRing1", "PalmRing2", "PalmRing3"}) do local p = S.act(n); if p then p.Transparency = 1 end end
  for _, n in ipairs({"CoinGlitter", "ReturnFoam", "HazAura", "HeroAura", "SandRush", "KingDrip", "LampSpark", "PalmGold"}) do S.rate(n, 0) end
  for r = 1, 3 do local m = S.act("SkyRing" .. r); if m then for _, q in ipairs(m:GetChildren()) do q.Transparency = 1; q.CFrame = CF(0, -3000, 0) end end end
  for k in pairs(S) do if type(k) == "string" and k:sub(1, 1) == "_" then S[k] = nil end end
  S._parked = nil; S._armOut = nil; S._crownOff = nil; S._shipsOut = nil; S._cometOut = nil; S._crOut = nil; S._backB = nil; S._rainMode = nil; S._rbA = nil; S._starA = nil; S._sdark = nil; S._levTop = nil
end
-- everything, for story time t
function H.w3(S, t, o)
  o = o or {}
  local st = {}
  H.lightAt(S, o.lightT or t)
  H.back3(S, t, st, o); H.sea3(S, t, st, o); H.giant3(S, t, st, o); H.hands3(S, t, st, o)
  H.lev3(S, t, st, o); H.crown3(S, t, st, o); H.ships3(S, t, st, o)
  H.people3(S, t, st, o); H.fx3(S, t, st, o); H.aura3(S, t, st, o); H.tags3(S, t, st, o)
  return st
end
-- ===================== Part 4: THE STAR EATER KNELT TO ME. =====================
-- One timeline for the whole film, in FINAL VOICE time (voice-final.mp3, 93.3 s). Shots call H.w4(S, t, opts) and then only place the camera.
-- Appended to Lev3Help (same chunk: park, unpark, eyesOf, armLink, followPath, REST_S, mix, hash, sm, lerp, eout, ein and the other locals are in scope).
local T4 = {tagx = 8.59, bow = 13.59, knee = 17.19, laugh = 17.82, knelt = 22.34, stand = 23.06, coinUp = 24.94, coinEnd = 29.3, wipe = 29.48, frost = 31.29,
  swallow = 31.98, haz = 33.66, dark = 35.83, sunT = 37.2, stare = 39.0, seen = 44.4, grab = 48.8, scoop = 50.08, lift = 51.97, eyeT = 55.18, held = 55.69,
  kneelSE = 59.02, spit = 64.76, pour = 66.73, hazOn = 68.92, coinBack = 69.4, kingBay = 70.82, fin = 79.11, endT = 84.33, mouthEnd = 89.46, likeT = 91.29}
H.T4 = T4
H.SE_ROOT = V3(14010, -30, -900)                  -- the Star Eater's feet (it faces +Z, toward the town); it kneels 260 studs closer
H.HAZG = V3(13430, -30, -980)                     -- Lil Haz's star giant (left of the Star Eater from the jetty)
H.BAYPT = V3(14030, -8, -70)                      -- where the bay glitters (the pupil drops here)
H.DAWN = V3(11600, 6, -150)                       -- the thin line of dawn on the open (west) horizon, over the sea
local LEGH, TORH, HEADD, RIMPAD, SE_RIMBACK = 520, 680, 400, V3(14, 14, 14), 40

-- ===== lighting =====
H.PRE.lev4_gold = {ClockTime = 17.4, Brightness = 3.0, Exposure = 0.1, Ambient = C(190, 160, 110), Outdoor = C(220, 184, 130), AtmD = 0.05, AtmC = C(255, 218, 150), AtmDecay = C(255, 180, 90), Haze = 0.4, Glare = 0.4, Tint = C(255, 240, 214), Sat = 0.3, Con = 0.08, Bloom = 0.6, Diff = 1}
H.PRE.lev4_dim = {ClockTime = 18.7, Brightness = 1.4, Exposure = 0.5, Ambient = C(132, 112, 100), Outdoor = C(150, 126, 108), AtmD = 0.05, AtmC = C(170, 122, 90), AtmDecay = C(60, 40, 40), Haze = 0.8, Glare = 0.2, Tint = C(255, 232, 210), Sat = 0.2, Con = 0.14, Bloom = 1.0, Diff = 0.9}
H.PRE.lev4_dark = {ClockTime = 19.6, Brightness = 0.9, Exposure = 1.0, Ambient = C(92, 100, 158), Outdoor = C(112, 122, 188), AtmD = 0.05, AtmC = C(16, 18, 44), AtmDecay = C(6, 6, 18), Haze = 0.5, Glare = 0, Tint = C(255, 240, 226), Sat = 0.22, Con = 0.2, Bloom = 0.8, Diff = 0.6}
H.PRE.lev4_night = {ClockTime = 21.5, Brightness = 1.0, Exposure = 1.0, Ambient = C(100, 108, 160), Outdoor = C(120, 128, 190), AtmD = 0.05, AtmC = C(34, 38, 86), AtmDecay = C(8, 10, 30), Haze = 0.5, Glare = 0, Tint = C(255, 242, 230), Sat = 0.22, Con = 0.2, Bloom = 0.9, Diff = 0.7}
H.SKY.lev4_gold = {1, 1, C(255, 178, 66), 0}
H.SKY.lev4_dim = {0.9, 0.9, C(140, 98, 74), 0}
H.SKY.lev4_dark = {0, 0, C(36, 38, 70), 0}
H.SKY.lev4_night = {0, 0, C(60, 66, 120), 0}
local light3 = H.light
function H.light(S, name, b, x)
  light3(S, name, b, x)
  if name:sub(1, 4) == "lev4" then local sk = game.Lighting:FindFirstChildOfClass("Sky"); if sk then sk.CelestialBodiesShown = false end end
end
function H.lightAt4(S, t)
  if t < T4.swallow then H.light(S, "lev4_gold")
  elseif t < T4.dark then H.light(S, "lev4_gold", "lev4_dim", sm(T4.swallow, T4.dark - 0.4, t))
  elseif t < T4.sunT + 0.6 then H.light(S, "lev4_dim", "lev4_dark", sm(T4.dark, T4.dark + 1.0, t))
  elseif t < T4.pour then H.light(S, "lev4_dark")
  elseif t < T4.hazOn + 1.5 then H.light(S, "lev4_dark", "lev4_night", sm(T4.pour, T4.hazOn + 1.5, t))
  else H.light(S, "lev4_night") end
end

-- ===== the Star Eater =====
-- everything about the pose that depends on time only (no look target: the pupil is set after, by H.sePupil)
function H.seState(t, o)
  o = o or {}
  local P = {t = t}
  local kn = sm(T4.kneelSE, T4.kneelSE + 2.2, t)
  local chin = sm(T4.fin, T4.fin + 1.4, t)
  P.k = kn; P.chin = chin
  P.root = CF(H.SE_ROOT + V3(0, 0, 260 * kn))
  P.lean = rad(0.5 * sin(t * 0.4))
  local hy = -rad(40) * sm(T4.sunT + 0.2, T4.sunT + 1.2, t) * (1 - sm(T4.stare - 0.6, T4.stare + 0.2, t))      -- the head starts to turn toward the dawn (east)
  P.hy = hy
  P.hp = rad(14) * sm(T4.stare, T4.stare + 0.7, t) + rad(22) * kn + rad(6) * chin
  P.eyeK = 1 + 0.15 * sm(0, 2.5, t) + 0.2 * sm(T4.tagx - 0.1, T4.tagx + 0.1, t) * (1 - sm(T4.tagx + 0.1, T4.tagx + 1.2, t)) - 0.12 * kn
  P.pupil = 1 + 0.5 * sm(T4.seen - 0.4, T4.seen + 0.2, t) * (1 - sm(T4.seen + 1.8, T4.seen + 2.8, t)) + 0.4 * kn + 0.3 * chin + 0.06 * sin(t * 2.3)
  -- the mouth is open only while it eats: stars (0-6.9), coins (25-29.3), the last stars (32-37), the spit (64.8-70.8), a little coin at the end
  local starsA = 0.5 * (1 - sm(6.2, 6.9, t))
  local coins = sm(T4.coinUp + 0.4, T4.coinUp + 1.3, t) * (1 - sm(T4.coinEnd - 0.3, T4.coinEnd + 0.1, t))
  local stars2 = sm(T4.swallow - 0.2, T4.swallow + 0.3, t) * (1 - sm(36.6, 37.1, t))
  local spit = 0.9 * sm(T4.spit, T4.spit + 0.6, t) * (1 - sm(T4.hazOn + 1.2, T4.hazOn + 2.2, t))
  local last = 0.7 * sm(T4.mouthEnd - 0.1, T4.mouthEnd + 0.4, t) * (1 - sm(T4.likeT - 0.2, T4.likeT + 0.3, t))
  P.mouth = math.min(1, starsA + coins + stars2 + spit + last)
  P.eatSky = math.min(1, (starsA * 2) + stars2)                  -- beams from the sky
  P.eatTown = math.min(1, coins + last)                          -- beams from the town
  P.spit = spit
  P.chest = (t >= 42.5 and t < 45.0)
  P.reach = sm(T4.wipe - 0.6, T4.wipe - 0.05, t) * (1 - sm(T4.frost + 0.3, T4.swallow, t))
  if o.se then for k, v in pairs(o.se) do P[k] = v end end
  return P
end
-- put every piece of SEBody in place. P: state from seState; st: filled with eye / head / mouth / hand points for the shot cameras.
function H.sePose(S, P, st)
  local m = S.act("SEBody"); if not m then return end
  local N = S._se
  if not N then N = {}; for _, c in ipairs(m:GetChildren()) do N[c.Name] = c end; S._se = N end
  local r, k, t = P.root, P.k or 0, P.t or 0
  local ps, cfs = {}, {}
  local back = r.LookVector * SE_RIMBACK                           -- the gold twin of each piece sits behind it (r.LookVector is the giant's BACK: it faces +Z)
  local function put(name, cf, size)
    local p = N[name]; if not p then return end
    if size and p.Size ~= size then p.Size = size end
    ps[#ps + 1] = p; cfs[#cfs + 1] = cf
    local tw = N["R_" .. name]
    if tw then
      if size and tw.Size ~= size + RIMPAD then tw.Size = size + RIMPAD end
      ps[#ps + 1] = tw; cfs[#cfs + 1] = (name == "FingerR") and CF(0, -4000, 0) or (cf + back)
    end
  end
  local FAR = CF(0, -4000, 0)
  local hLeg = LEGH * (1 - 0.55 * k)
  put("LegL", r * CF(-115, hLeg / 2, 0), V3(190, hLeg, 190))
  put("LegR", r * CF(115, hLeg / 2, 0), V3(190, hLeg, 190))
  local sk = math.max(k, 0.02)
  if k > 0.04 then
    put("ShinL", r * CF(-115, 85, -280 * k), V3(170, 170, 560 * sk)); put("ShinR", r * CF(115, 85, -280 * k), V3(170, 170, 560 * sk))
  else put("ShinL", FAR, V3(2, 2, 2)); put("ShinR", FAR, V3(2, 2, 2)) end
  local tp = r * CF(0, hLeg - 40, 0) * CFrame.Angles((P.lean or 0) + rad(12) * k, 0, 0)
  put("Torso", tp * CF(0, TORH / 2, 0), V3(440, TORH, 300))
  local shL, shR = tp * V3(-255, 600, 0), tp * V3(255, 600, 0)
  put("ShL", CF(shL), V3(240, 240, 240)); put("ShR", CF(shR), V3(240, 240, 240))
  local np = tp * CF(0, TORH - 20, 10) * CFrame.Angles(0, P.hy or 0, 0) * CFrame.Angles(P.hp or 0, 0, 0)
  local hcf = np * CF(0, 170, 0)
  put("Head", hcf, V3(HEADD, HEADD, HEADD))
  local fwd = -hcf.LookVector                                       -- the head's front
  -- the eye, its halo, and (set later by sePupil) the pupil
  local eK = P.eyeK or 1
  local eyeC = hcf * V3(0, 15, 178)
  local eye, halo = N.Eye, N.Halo
  if eye then eye.Size = V3(190, 190, 190) * eK; ps[#ps + 1] = eye; cfs[#cfs + 1] = CF(eyeC) end
  if halo then halo.Size = V3(300, 300, 300) * eK; halo.Transparency = 0.93 - 0.04 * sin(t * 3.1); ps[#ps + 1] = halo; cfs[#cfs + 1] = CF(eyeC) end
  -- the mouth (round swirl of concentric gold and black discs)
  local mo = P.mouth or 0
  local mc = hcf * V3(0, -100, 176)
  local on = mo > 0.03
  local dia = 20 + 190 * mo
  local fr = {1, 0.86, 0.66, 0.52, 0.34, 0.2}
  for i = 1, 6 do
    local d = N["M" .. i]
    if d then
      if on then
        local pos = mc + fwd * (i * 3 - 2)
        d.Size = V3(4, dia * fr[i], dia * fr[i]); d.Transparency = 0
        ps[#ps + 1] = d; cfs[#cfs + 1] = CFrame.lookAt(pos, pos + fwd) * CFrame.Angles(0, rad(90), 0)
      else d.Transparency = 1; ps[#ps + 1] = d; cfs[#cfs + 1] = FAR end
    end
  end
  local mp = S.act("SEMouth")
  local mouthW = mc + fwd * 14
  if mp then
    mp.CFrame = CFrame.lookAt(mouthW, mouthW + fwd)
    local sw, so = S.act("SEMouthSwirl"), S.act("SEMouthOut")
    if sw then sw.CFrame = CF(mouthW) end
    if so then so.CFrame = CFrame.lookAt(mouthW, mouthW + fwd) * CFrame.Angles(-rad(90), 0, 0) end        -- its Top (the emit direction) points out of the mouth
    local rIn = math.floor(P.mouth * 100 * math.max(P.eatSky or 0, P.eatTown or 0) + 0.5)
    local rOut = math.floor((P.spit or 0) * 100 + 0.5)
    if S._seIn ~= rIn then S._seIn = rIn; S.rate("SEMouthSwirl", rIn) end
    if S._seOut ~= rOut then S._seOut = rOut; S.rate("SEMouthOut", rOut * 1.2) end
    -- beams: from sky points (stars) or from the town (coins) into the mouth
    local a = math.max(P.eatSky or 0, P.eatTown or 0)
    local mode = ((P.eatTown or 0) > (P.eatSky or 0)) and "town" or "sky"
    for i = 1, 6 do
      local src = S.act("SEBeamSrc" .. i)
      if src then
        local b = src:FindFirstChild("Beam")
        if a > 0.05 then
          local ang = i / 6 * 6.283 + t * 0.35
          local pos
          if mode == "sky" then pos = V3(13980 + cos(ang) * 2300, 1500 + 700 * sin(ang * 1.7), -300 + sin(ang) * 1800)
          else pos = V3(14040 + cos(ang) * 40, 14 + 10 * i, 4 + sin(ang) * 40) end
          src.CFrame = CF(pos)
          if b then b.Enabled = true; b.Width0 = ((mode == "sky") and 110 or 12) * a; b.Width1 = ((mode == "sky") and 10 or 6) * a end
        elseif b and b.Enabled then b.Enabled = false; src.CFrame = FAR end
      end
    end
  end
  -- the chest window with its slow spiral of swallowed stars (no water)
  local cwp = N.ChestWin
  if cwp then
    if P.chest then
      local cw = tp * CF(0, 330, 152) * CFrame.Angles(0, -rad(90), 0)
      cwp.Size = V3(3, 300, 300); ps[#ps + 1] = cwp; cfs[#cfs + 1] = cw
      for i = 1, 60 do
        local s = N["CS" .. i]
        if s then
          local rr = 14 + 128 * (i / 60) ^ 0.8
          local an = i * 0.52 + t * (0.45 - 0.2 * i / 60)
          ps[#ps + 1] = s; cfs[#cfs + 1] = tp * CF(0, 330, 158 + 5 * ((i * 7) % 5)) * CF(rr * cos(an), rr * sin(an), 0)
        end
      end
    else
      ps[#ps + 1] = cwp; cfs[#cfs + 1] = FAR
      for i = 1, 60 do local s = N["CS" .. i]; if s then ps[#ps + 1] = s; cfs[#cfs + 1] = FAR end end
    end
  end
  -- arms: one stretchy link from each shoulder to its hand (the hand can reach all the way to the dock)
  local function hand(side, sh)
    local hang = sh + r:VectorToWorldSpace(V3(side * 40, -560, 70))
    local knee = r * V3(side * 210, hLeg + 20, 250)
    local chinP = hcf * V3(side * 100, -170, 250)
    local h = hang:Lerp(knee, k):Lerp(chinP, P.chin or 0)
    return h
  end
  local hL, hR = hand(-1, shL), hand(1, shR)
  if P.handL then hL = hL:Lerp(P.handL, P.handLa or 1) end
  local reach = P.reach or 0
  local tipPos, fingerLen
  if reach > 0.02 and P.reachTip then
    local hh = P.reachTip + V3(14, 300, -240)                       -- the hand hangs above-and-behind the fingertip
    hR = hR:Lerp(hh, reach); tipPos = P.reachTip
  end
  local function arm(name, sh, h)
    local len = (h - sh).Magnitude
    if len > 2 then put(name, CFrame.lookAt((sh + h) / 2, h) * CFrame.Angles(0, rad(90), 0), V3(len, 120, 120)) end
  end
  arm("ArmL", shL, hL); arm("ArmR", shR, hR)
  put("HandL", CF(hL), V3(200, 200, 200)); put("HandR", CF(hR), V3(200, 200, 200))
  if tipPos and reach > 0.02 then
    local len = (tipPos - hR).Magnitude
    put("FingerR", CFrame.lookAt((hR + tipPos) / 2, tipPos), V3(14, 14, len * 1.1))
  else put("FingerR", FAR, V3(2, 2, 2)) end
  workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  st.seCF = r; st.seHead = hcf.Position; st.seEye = eyeC; st.seFwd = fwd; st.seMouth = mouthW; st.seHeadCF = hcf
  st.seChest = tp * V3(0, 330, 152); st.seHandR = hR; st.seHandL = hL; st.seTop = hcf * V3(0, 330, 0); st.seTP = tp
  st.seMouthOpen = mo
end
-- the pupil: a black ball on the eye's surface that looks at a world point; it shrinks and widens
function H.sePupil(S, P, st, look)
  local pu = S.act("SEBody") and S._se and S._se.Pupil; if not pu or not st.seEye then return end
  local eK = P.eyeK or 1
  local dir = (look or (st.seEye + st.seFwd * 100)) - st.seEye
  dir = (dir.Magnitude > 1) and dir.Unit or st.seFwd
  local pD = 70 * (P.pupil or 1) * eK
  pu.Size = V3(pD, pD, pD)
  pu.CFrame = CF(st.seEye + dir * (95 * eK - 0.2 * pD))
end

-- ===== the stars (the dome built by Part 3): the ones it keeps eating, the last ones it swallows, and the pour back =====
function H.stars4(S, t, st, o)
  local dm = S.act("Dome"); if not dm then return end
  local D = S._dome
  if not D then
    D = {p = {}, home = {}, s0 = {}, h = {}}
    for i = 1, 230 do
      local p = dm:FindFirstChild("St" .. i); D.p[i] = p
      if p then
        D.home[i] = p.Position; D.s0[i] = p.Size.X; D.h[i] = hash(i, 11); p.Transparency = 0
        if not p:FindFirstChild("SeTrail") then
          local a0 = Instance.new("Attachment"); a0.Name = "TA0"; a0.Position = V3(0, p.Size.X * 0.5, 0); a0.Parent = p
          local a1 = Instance.new("Attachment"); a1.Name = "TA1"; a1.Position = V3(0, -p.Size.X * 0.5, 0); a1.Parent = p
          local tr = Instance.new("Trail"); tr.Name = "SeTrail"; tr.Attachment0 = a0; tr.Attachment1 = a1; tr.FaceCamera = true; tr.LightEmission = 1; tr.Lifetime = 0.25 * (S.SLOW or 3)
          tr.Color = ColorSequence.new(C(255, 252, 232), C(255, 206, 100)); tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)}); tr.Parent = p
        end
      end
    end
    S._dome = D
  end
  local mouth = st.seMouth or V3(14010, 1180, -700)
  local FARC = CF(0, -5000, 0)
  local ps, cfs = {}, {}
  local showAll = o.starsOn                                          -- shots that want every star lit regardless of time
  for i = 1, 230 do
    local p = D.p[i]
    if p then
      local h, hm = D.h[i], D.home[i]
      local cf = CF(hm)
      if showAll then cf = CF(hm)
      elseif o.stream or t < T4.swallow - 0.25 then
        if h < (o.stream and 0.65 or 0.3) then                                                -- the ones it is eating right now (frame 0 is already moving)
          local cyc = 3.2
          local u = ((t + h * 9.7) % cyc) / cyc
          local pos = hm:Lerp(mouth, u ^ 1.7) + V3(sin(h * 50 + u * 8) * 140 * (1 - u), cos(h * 37 + u * 8) * 140 * (1 - u), 0)
          cf = (u < 0.97) and CF(pos) or FARC
        end
      elseif t < T4.pour - 0.1 then                                    -- the last stars: swallowed one after another
        local u = (t - (T4.swallow + h * 2.2)) / 1.5
        if u <= 0 then cf = CF(hm)
        elseif u >= 1 then cf = FARC
        else cf = CF(hm:Lerp(mouth, ein(u)) + V3(sin(h * 50 + u * 8) * 120 * (1 - u), cos(h * 37 + u * 8) * 120 * (1 - u), 0)) end
      else                                                             -- the pour back: every star flies home
        local u = (t - (T4.pour + h * 1.6)) / 1.8
        if u <= 0 then cf = FARC
        elseif u >= 1 then cf = CF(hm)
        else cf = CF(mouth:Lerp(hm, eout(u)) + V3(sin(h * 50 + u * 8) * 140 * (1 - u), cos(h * 37 + u * 8) * 140 * (1 - u), 0)) end
      end
      ps[#ps + 1] = p; cfs[#cfs + 1] = cf
    end
  end
  workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- ===== Lil Haz's star giant (it bows, loses its stars, goes dark, and lights back up from the feet) =====
function H.haz4(S, t, st, o)
  local s = S.act("SStand"); if not s then return end
  local bow = sm(T4.knee - 0.3, T4.knee + 0.9, t) * (1 - sm(T4.hazOn, T4.hazOn + 1.4, t))
  local cf = CF(H.HAZG + V3(0, -240 * bow, 0)) * CFrame.Angles(rad(16) * bow + rad(0.4 * sin(t * 0.4)), 0, 0)
  s:PivotTo(cf)
  st.hcf = cf; st.htop = cf * s:GetAttribute("Top"); st.hhead = cf * s:GetAttribute("Head"); st.hheart = cf * s:GetAttribute("Heart")
  local dk = sm(T4.haz + 0.2, T4.dark + 0.2, t) * (1 - sm(T4.hazOn, T4.hazOn + 1.5, t))
  if o.hazDark then dk = o.hazDark end
  if S._hdk ~= math.floor(dk * 40) then
    S._hdk = math.floor(dk * 40)
    local sk = s:FindFirstChild("Skin", true); if sk then sk.Color = C(16, 22, 64):Lerp(C(6, 6, 14), dk) end
    local h = s:FindFirstChild("Rim"); if h then h.OutlineTransparency = lerp(0.05, 0.9, dk); h.FillTransparency = lerp(0.9, 1, dk); h.FillColor = C(30, 50, 120) end
    local bd = s:FindFirstChild("Body"); local e = bd and bd:FindFirstChild("BodyStarsPE"); if e then e.Rate = 60 * (1 - dk) end
    eyesOf(S, s, C(255, 252, 236), 84, (dk > 0.85) and 1 or 0)
  end
  -- stars leave it (feet first) and rush into the mouth; on the pour they come home
  local hs = S.act("HazStars")
  if hs then
    local mouth = st.seMouth or V3(14010, 1180, -700)
    local ps, cfs = {}, {}
    for i = 1, 70 do
      local p = hs:FindFirstChild("HS" .. i)
      if p then
        local h1, h2, h3 = hash(i, 5), hash(i, 6), hash(i, 7)
        local home = cf * V3((h1 - 0.5) * 380, 100 + h2 * 1450, 26 + (h3 - 0.5) * 180)
        local pos = CF(0, -5000, 0)
        local ta = T4.haz + (home.Y - H.HAZG.Y) / 1700 * 1.8
        local u = (t - ta) / 1.6
        if t < T4.pour then
          if u > 0 and u < 1 then pos = CF(home:Lerp(mouth, ein(u)) + V3(sin(i + u * 7) * 90 * (1 - u), cos(i * 2 + u * 7) * 90 * (1 - u), 0)) end
        else
          local u2 = (t - (T4.pour + 0.4 + h2 * 1.0)) / 1.6
          if u2 > 0 and u2 < 1 then pos = CF(mouth:Lerp(home, eout(u2)) + V3(sin(i + u2 * 7) * 90 * (1 - u2), cos(i * 2 + u2 * 7) * 90 * (1 - u2), 0)) end
        end
        ps[#ps + 1] = p; cfs[#cfs + 1] = pos
      end
    end
    workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  end
  -- the relight band sweeping up from the feet
  local band = S.act("FlickRing1")
  if band then
    local u = (t - T4.hazOn) / 1.6
    if u > 0 and u < 1 then
      band.Size = V3(8, 760, 760); band.Transparency = 0.35 + 0.6 * u
      band.CFrame = CF(H.HAZG + V3(0, 1800 * eout(u), 26)) * CFrame.Angles(0, 0, rad(90))
    else band.Transparency = 1; band.CFrame = CF(0, -4000, 0) end
  end
end

-- ===== the coins that fall UP (stall, a kid's pocket, the whole town) and rain back down =====
function H.coins4(S, t, st, o)
  local cu = S.act("UpCoins"); if not cu then return end
  local C4 = S._uc
  if not C4 then
    C4 = {p = {}, a = {}, st = {}}
    local stl = S.act("Stall4"); local top = stl and stl:GetAttribute("Top") or V3(14043, 6.5, 8)
    local haz = st.haz and st.haz.Position or V3(14013, 2, -18)
    for i = 1, 139 do
      C4.p[i] = cu:FindFirstChild("UC" .. i)
      local h1, h2 = hash(i, 3), hash(i, 4)
      if i <= 60 then C4.st[i] = top + V3((h1 - 0.5) * 8, 0.5, (h2 - 0.5) * 3.4); C4.a[i] = {t0 = T4.coinUp + h1 * 1.0, up = 0.9, rise = 5, fly = 1.9}
      elseif i <= 100 then C4.st[i] = haz + V3(0.8, 1.6 + (h1 - 0.5) * 0.8, 0.4 + (h2 - 0.5) * 0.6); C4.a[i] = {t0 = 26.22 + h1 * 0.55, up = 0.6, rise = 4, fly = 1.7}
      else C4.st[i] = V3(13990 + h1 * 130, 6 + h2 * 4, -50 + hash(i, 8) * 120); C4.a[i] = {t0 = 27.3 + h1 * 1.3, up = 0.7, rise = 8, fly = 1.5} end
    end
    S._uc = C4
  end
  local mouth = st.seMouth or V3(14010, 1180, -700)
  local FARC = CF(0, -5000, 0)
  local ps, cfs, szs = {}, {}, {}
  for i = 1, 139 do
    local p = C4.p[i]
    if p then
      local a, s0 = C4.a[i], C4.st[i]
      local cf, sz = FARC, 1.0
      local ground = (i > 100) and s0 or s0
      if t >= T4.coinBack - 0.02 then                                  -- the rain back: from the mouth down to where each coin came from
        local u = (t - (T4.coinBack + hash(i, 12) * 0.9)) / 1.7
        if u > 0 and u < 1 then
          local pos = mouth:Lerp(s0, eout(u)) + V3(0, 120 * sin(u * 3.14159) * (1 - u), 0)
          cf = CF(pos) * CFrame.Angles(t * 7 + i, t * 4, rad(90)); sz = 3 + 9 * (1 - u)
        elseif u >= 1 and u < 1.9 then cf = CF(s0) * CFrame.Angles(0, i, rad(90)); sz = 1.0        -- they lie where they fell, then are gone from the frame
        end
      else
        local u1 = (t - a.t0) / a.up
        local u2 = (t - (a.t0 + a.up)) / a.fly
        if u1 > 0 and u2 < 1 then
          local p1 = s0 + V3(sin(i) * 0.6, a.rise * (math.min(u1, 1) ^ 2), cos(i) * 0.6)
          if u2 <= 0 then cf = CF(p1) * CFrame.Angles(t * 6 + i, t * 3, rad(90)); sz = 1.0
          else
            local pos = p1:Lerp(mouth, ein(u2)) + V3(sin(i * 3 + u2 * 6) * 40 * (1 - u2), 80 * sin(u2 * 3.14159), cos(i * 3 + u2 * 6) * 40 * (1 - u2))
            cf = CF(pos) * CFrame.Angles(t * 8 + i, t * 5, rad(90)); sz = 1.0 + 14 * u2
          end
        elseif u1 <= 0 then cf = FARC end
      end
      if i == 3 and t >= T4.mouthEnd - 0.05 then                       -- one stray coin goes in at the end (the like-button coin stays)
        local u = (t - (T4.mouthEnd + 0.1)) / 1.4
        if u > 0 and u < 1 then cf = CF(s0:Lerp(mouth, ein(u)) + V3(0, 60 * sin(u * 3.14159), 0)) * CFrame.Angles(t * 8, t * 5, rad(90)); sz = 3 + 14 * u
        elseif u <= 0 then cf = CF(s0 + V3(0, 0.4, 0)) * CFrame.Angles(0, 0.3, rad(90)); sz = 3 else cf = FARC end
      end
      ps[#ps + 1] = p; cfs[#cfs + 1] = cf; szs[#szs + 1] = sz
    end
  end
  for i, p in ipairs(ps) do p.Size = V3(0.4, szs[i], szs[i]); local mt = (szs[i] < 3.5) and Enum.Material.SmoothPlastic or Enum.Material.Neon; if p.Material ~= mt then p.Material = mt end end
  workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  -- the table's own six coins vanish with the first ones
end
-- the coin that stays near the like button: placed in SCREEN terms from the shot's camera cf (rests lower right; it lands at ta)
function H.likeCoin4(S, cam, t, ta, off)
  local c = S.act("LikeCoin4"); if not c then return end
  off = off or V3(5.2, -7.2, -22)                                    -- x right, y down, z forward (studs in front of the lens); tune on the end plate
  local rest = cam * off
  local u = (t - ta) / 0.9
  if u < 0 then c.CFrame = CF(0, -5000, 0); return end
  local pos = rest
  if u < 1 then pos = rest + cam:VectorToWorldSpace(V3(1.5 * (1 - u), 9 * (1 - eout(u)), 0)) end
  c.CFrame = CF(pos) * (cam - cam.Position) * CFrame.Angles(0, rad(90), 0) * CFrame.Angles((u < 1) and (u * 12) or 0, 0, 0)     -- the disc faces the lens
  local e = S.act("LikeGlint")
  if e then e.CFrame = CF(pos); if S._lgOn ~= (u >= 1) then S._lgOn = (u >= 1); S.rate("LikeGlint", (u >= 1) and 6 or 0) end end
end

-- ===== the goldfish in the bay (the 260 built for Part 2) =====
function H.fish4(S, t, st, o)
  local f = S.act("GoldFish"); if not f then return end
  local F = S._gf
  if not F then
    F = {b = {}, tl = {}, s = {}}
    for i = 1, K.NFISH do F.b[i] = f:FindFirstChild("B" .. i); F.tl[i] = f:FindFirstChild("T" .. i); F.s[i] = F.b[i] and F.b[i]:GetAttribute("S") or 1 end
    S._gf = F
  end
  local vis = o.fishVis or (0.05 + 0.95 * sm(T4.stare + 0.2, T4.stare + 1.6, t))
  local fk = o.fishK or 2.4
  local jump = sm(T4.fin + 1.0, T4.fin + 1.4, t)
  local ps, cfs = {}, {}
  for i = 1, K.NFISH do
    local b = F.b[i]
    if b then
      local tl = F.tl[i]
      local h1, h2, h3, h4, h5, h6 = hash(i, 21), hash(i, 22), hash(i, 23), hash(i, 24), hash(i, 25), hash(i, 26)
      if (i <= 12) or (h6 < vis) then
        local c = (i <= 12) and (V3(14027, 0, -36) + V3((h1 - 0.5) * 5, 0, (h2 - 0.5) * 5)) or V3(14030 + (h1 - 0.5) * 140, 0, -40 - h2 * 300)
        local rr = (i <= 12) and (2 + 2 * h3) or (6 + h3 * 12)
        local w = ((h4 > 0.5) and 1 or -1) * (0.3 + h4 * 0.4)
        local a = t * w + h5 * 6.283
        local y = H.WATER - 0.9 - h5 * 1.0 + 0.2 * sin(t * 3 + i)
        if jump > 0 and i % 9 == 0 then y = y + jump * 26 * math.max(0, sin(((t * 0.9 + h1 * 5) % 1) * 3.14159)) end
        local pos = V3(c.X + cos(a) * rr, y, c.Z + sin(a) * rr)
        local dir = V3(-sin(a) * ((w > 0) and 1 or -1), 0, cos(a) * ((w > 0) and 1 or -1))
        local cf = CFrame.lookAt(pos, pos + dir)
        local s = F.s[i] * fk
        b.Size = V3(0.85, 1.05, 1.9) * s; ps[#ps + 1] = b; cfs[#cfs + 1] = cf
        if tl then tl.Size = V3(0.14, 1.0, 0.75) * s; ps[#ps + 1] = tl; cfs[#cfs + 1] = cf * CF(0, 0, 1.2 * s) * CFrame.Angles(0, 0.5 * sin(t * 9 + i), 0) end
      else
        ps[#ps + 1] = b; cfs[#cfs + 1] = CF(i, -400, 0)
        if tl then ps[#ps + 1] = tl; cfs[#cfs + 1] = CF(i, -402, 0) end
      end
    end
  end
  workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  -- the glitter on the bay while the goldfish are the only light
  local gl = (t >= T4.stare + 1.0) and 1 or 0
  if S._gg ~= gl then S._gg = gl; S.rate("GoldGlint", gl * 45) end
end

-- ===== the king's crown: gold, then wiped grey, then a bowl with one goldfish =====
local function headOf4(m) local h = m and m:FindFirstChild("Head"); return (h and h.Position) or (m and (m:GetPivot().Position + V3(0, 2, 0))) or V3() end
local function heroHand(cf) return cf * V3(1.0, 0.7, -1.4) end       -- right hand, roughly (hero faces -Z; test)
function H.crownT(S, t, st, o)
  local cm = S.act("Crown4"); if not cm then return end
  local N = S._cr
  if not N then N = {}; for _, c in ipairs(cm:GetChildren()) do N[c.Name] = c end; S._cr = N end
  local kingHead = st.king and (st.king.Position + V3(0, 2.7, 0)) or V3(14027, -2, -36)
  local kp = S.act("King"); if kp then kingHead = headOf4(kp) + V3(0, 0.45, 0) end
  if kp and not S._kcHide then S._kcHide = true; local ac = kp:FindFirstChild("Golden Crown", true); if ac then for _, d in ipairs(ac:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1 end end end end
  local hh = st.hero and heroHand(st.hero) or V3(14011, 0, -19)
  local cf, inWater = CF(kingHead), false
  local WP = V3(14012.5, H.WATER + 0.9, -25)
  if o.crown then cf = o.crown
  elseif t < T4.grab then cf = CF(kingHead)
  elseif t < T4.grab + 0.6 then
    local u = eout((t - T4.grab) / 0.6); cf = CF(kingHead:Lerp(hh, u) + V3(0, 3 * sin(u * 3.14159), 0))
  elseif t < T4.lift then
    local dip = sm(T4.scoop, T4.scoop + 0.7, t) * (1 - sm(T4.scoop + 1.1, T4.scoop + 1.7, t))
    cf = CF(hh:Lerp(WP, dip)) * CFrame.Angles(rad(28) * dip, 0, 0)
    inWater = dip > 0.8 or t > T4.scoop + 1.7
  else
    local up = sm(T4.eyeT, T4.held + 0.2, t)
    local base = st.hero and heroHand(st.hero) or hh
    cf = CF(base + (st.hero and st.hero:VectorToWorldSpace(V3(0.2, 2.6 * up, -0.6 * up)) or V3()))
    inWater = true
  end
  if o.crownWater ~= nil then inWater = o.crownWater end
  local g = 1 - sm(T4.wipe + 0.1, T4.frost + 0.3, t)                 -- 1 = gold, 0 = plain grey
  local CR = o.crownScale or 0.32
  local col = C(176, 160, 132):Lerp(C(255, 206, 70), g)
  local ps, cfs = {}, {}
  for i = 1, 12 do
    local p = N["B" .. i]; local a = i / 12 * 6.283
    if p then p.Color = col; p.Size = V3(0.6, 1.6, 1.5) * CR; ps[#ps + 1] = p; cfs[#cfs + 1] = cf * CF(cos(a) * 2.5 * CR, 0.8 * CR, sin(a) * 2.5 * CR) * CFrame.Angles(0, -a, 0) end
  end
  for i = 1, 8 do
    local p = N["P" .. i]; local a = i / 8 * 6.283
    if p then p.Color = col; p.Size = V3(0.5, 2.4, 0.8) * CR; ps[#ps + 1] = p; cfs[#cfs + 1] = cf * CF(cos(a) * 2.6 * CR, 2.4 * CR, sin(a) * 2.6 * CR) * CFrame.Angles(0, -a, 0) end
  end
  local fl = N.Floor; if fl then fl.Transparency = inWater and 0 or 1; fl.Color = col; fl.Size = V3(0.4, 4.6, 4.6) * CR; ps[#ps + 1] = fl; cfs[#cfs + 1] = cf * CF(0, 0.2 * CR, 0) * CFrame.Angles(0, 0, rad(90)) end
  local w = N.Water; if w then w.Size = V3(0.3, 4.3, 4.3) * CR; w.Transparency = inWater and 0.35 or 1; ps[#ps + 1] = w; cfs[#cfs + 1] = cf * CF(0, 1.1 * CR, 0) * CFrame.Angles(0, 0, rad(90)) end
  workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  local fish = S.act("CrownFish4")
  if fish then
    if inWater then fish:PivotTo(cf * CF(1.0 * CR * cos(t * 2.4), 1.0 * CR, 1.0 * CR * sin(t * 2.4)) * CFrame.Angles(0, -t * 2.4, 0))
    else fish:PivotTo(CF(0, -4000, 0)) end
  end
  st.crownCF = cf; st.crownGold = g
  -- the gold lifts off in sparkles while the fingertip passes (wiped like frosting)
  local sw = (t > T4.wipe and t < T4.frost + 0.4) and 1 or 0
  local e = S.act("CrownGold")
  if e then e.CFrame = cf * CF(0, 2 * CR, 0); if S._cg ~= sw then S._cg = sw; S.rate("CrownGold", sw * 28) end end
end

-- ===== my Leviathan: bows, then lifts me up to the Star Eater's eye and follows the eye down =====
local function liftPath(restHead, eyeTarget)
  return {restHead, V3(13992, 40, -52), V3(13946, 150, -104), V3(13952, 430, -300), V3(13985, 840, -560), eyeTarget}
end
local function lpAt(P, u)                                           -- u 0..1 along the polyline, with arc length
  local n = #P - 1
  local lens, tot = {}, 0
  for i = 1, n do lens[i] = (P[i + 1] - P[i]).Magnitude; tot = tot + lens[i] end
  local d = clamp(u, 0, 1) * tot
  for i = 1, n do
    if d <= lens[i] or i == n then return P[i]:Lerp(P[i + 1], clamp(d / lens[i], 0, 1)), (P[i + 1] - P[i]).Unit, tot end
    d = d - lens[i]
  end
end
function H.levPose4(t, st, o)
  local rc, ro = H.levPose3(T3.coins + 3, {wy = H.WATER})          -- rest: head up beside the jetty
  local c = {}; for i = 1, #rc do c[i] = rc[i] end
  local opt = {headDir = ro.headDir, jaw = 0.06}
  local bow = sm(T4.bow - 0.1, T4.bow + 0.5, t) * (1 - sm(T4.lift - 0.8, T4.lift - 0.05, t))
  if bow > 0 then
    c[18] = c[18]:Lerp(V3(c[18].X, H.WATER + 1.4, c[18].Z), bow); c[17] = c[17]:Lerp(V3(c[17].X, H.WATER + 1.6, c[17].Z), bow * 0.8)
    opt.headDir = ro.headDir:Lerp(V3(-0.2, -0.85, -0.45).Unit, bow).Unit; opt.jaw = 0.02
  end
  local out = sm(T4.lift, T4.eyeT, t) * (1 - sm(T4.hazOn - 0.4, T4.kingBay - 0.2, t))
  if t >= T4.hazOn - 0.4 then out = 1 - sm(T4.hazOn - 0.4, T4.kingBay - 0.2, t) end
  if out > 0.001 and st.seEye then
    local tgt = st.seEye + V3(-8, -34, 300)
    local P = liftPath(c[18], tgt)
    local pos, dir, tot = lpAt(P, out)
    local body = {}
    for i = 1, 18 do local q = lpAt(P, math.max(0, out - (18 - i) * 22.6 / tot)); body[i] = q end
    local mixA = sm(0, 0.04, out)
    c = H.mix(c, body, mixA)
    opt.headDir = ro.headDir:Lerp(dir, sm(0.02, 0.2, out)).Unit; opt.jaw = 0.06
    st.levOut = out
  end
  return c, opt
end

-- ===== tags =====
function H.tags4t(S, t, st, o)
  if st.seHead then
    local topP = st.seTop or (st.seHead + V3(0, 330, 0))
    if t < T4.tagx then H.tag(S, "TagNone", topP + ((t < 3) and V3(10, 190, 0) or V3(0, 90, 0)), (o.tagNone ~= false) and ((t < 3) and 0 or 0.8) or 0, 0)
    elseif t < 22 then
      local fade = 1 - sm(21.2, 22.0, t)
      local sl = H.slam(S, "TagNone", topP + V3(0, 90, 0), t, T4.tagx, 1.7 * fade)
    elseif t >= T4.eyeT + 2.0 and t < T4.seen + 20 and o.tagNone ~= false then
      local on = sm(T4.eyeT + 2.0, T4.eyeT + 2.2, t) * (1 - sm(62.0, 62.23, t))
      H.tag(S, "TagNone", (st.seEye or topP) + V3(120, 190, 150), 0.5 * on, 0)
    else H.tag(S, "TagNone", V3(0, -400, 0), 0, 0) end
    local fl = (t > T4.tagx + 0.2 and t < T4.tagx + 1.8) and ((sin(t * 47) > 0.1) and 1 or 0) or 0
    H.tag(S, "TagSNE", topP + V3(0, 10, 0), 1 * fl * (o.tagSNE ~= false and 1 or 0), 0)
    local nv = (t > 62.23 and t < 64.76) and 1 or 0
    H.tag(S, "TagNever", (st.seEye or topP) + V3(0, 230, 120), 0.9 * nv, 0)
  end
  if st.levHead then
    local on = sm(12.34, 12.5, t) * (1 - sm(14.6, 14.84, t))
    H.tag(S, "TagL", st.levHead.Position + V3(0, 14, 0), (o.tagLK or 0.2) * on, 0)
  end
  if st.htop then
    H.slam(S, "TagInf", st.htop + V3(0, 200, 0), t, 16.06, (o.tagInfK or 1.3) * (1 - sm(17.8, 18.4, t)))
  end
  if st.crownCF then
    local on = (t >= 57.22 and t < 62.23) and 1 or 0
    H.tag(S, "TagTwo", st.crownCF.Position + (o.twoOff or V3(3.4, 3.4, 0)), (o.tagTwoK or 0.16) * on, 0)
  end
end

function H.reset4(S)
  H.reset3(S)
  H.hideTags(S, {"TagNone", "TagSNE", "TagNever", "TagTwo", "TagInf", "TagL"})
  for _, n in ipairs({"SEMouthSwirl", "SEMouthOut", "GoldGlint", "CrownGold", "LikeGlint"}) do S.rate(n, 0) end
  for i = 1, 6 do local src = S.act("SEBeamSrc" .. i); if src then local b = src:FindFirstChild("Beam"); if b then b.Enabled = false end end end
  local dw = S.act("Dawn"); if dw then dw.CFrame = CF(0, -4000, 0) end
  local ef = S.act("EyeFish"); if ef then ef.CFrame = CF(0, -5000, 0) end
  local lc = S.act("LikeCoin4"); if lc then lc.CFrame = CF(0, -5000, 0) end
end

-- ===== everything, for story time t =====
function H.w4(S, t, o)
  o = o or {}
  local st = {}
  H.lightAt4(S, o.lightT or t)
  local t3 = 99                                                      -- Part 3's finished world: bay full, king at the quay shallows, turtle gone
  H.back3(S, t3, st, {T = CF(13900, -700, -1500)})
  H.sea3(S, t3, st, o)
  for _, n in ipairs({"GStand", "GHold", "GHand", "SHand", "GArm", "SArm"}) do park(S, n) end
  H.people3(S, t3, st, o)
  if st.hero and o.heroYaw == nil then end
  local P = H.seState(t, o)
  local kp = S.act("King")
  if kp then local tp0 = headOf4(kp) + V3(0, 8, 0); local sw = clamp((t - T4.wipe - 0.2) / 1.6, 0, 1); P.reachTip = tp0 + V3(5 * math.sin(sw * 9) * (1 - sw), 0, 0) end
  -- the Star Eater first (the Leviathan and I follow its eye)
  H.sePose(S, P, st)
  H.haz4(S, t, st, o)
  H.lev3(S, t, st, {lev = function(tt, s2) return H.levPose4(tt, st, o) end, levTop = false})
  -- me: on the jetty, then on the Leviathan's nose (the cut at 51.97 hides the jump), then back on the jetty
  local onNose = (t >= T4.lift and t < T4.kingBay) and st.levHead ~= nil
  local h = S.act("Hero")
  if h and onNose and not o.heroStay then
    local eyeDir = (st.seEye - st.levHead.Position) * V3(1, 0, 1)
    local pos = st.levHead.Position + (o.nose or V3(0, 6.5, 8)) + V3(0, h:GetAttribute("Hip") or 3, 0)
    local lvm = S.act("Leviathan"); local rg = lvm and lvm:FindFirstChild("NoseRidge", true)
    if rg then pos = rg.Position + V3(0, 0.75 + (rg.Size.Y * 0.5) + (h:GetAttribute("Hip") or 3), 0) + (o.noseOff or V3(0, 0, 0)) end
    local cf = CFrame.lookAt(pos, pos + ((eyeDir.Magnitude > 1) and eyeDir.Unit or V3(0, 0, -1)))
    h:PivotTo(cf); st.hero = cf; st.onNose = true
  end
  H.crownT(S, t, st, o)
  -- the look: it watches me, then the dawn, then the bay, then me again, then the fish, then the bay
  local look
  if t < T4.sunT then look = st.hero and (st.hero.Position + V3(0, 3, 0)) or H.JETTY
  elseif t < T4.stare then look = H.DAWN
  elseif t < T4.eyeT then look = H.BAYPT
  elseif t < T4.fin then look = (st.crownCF and st.crownCF.Position) or (st.hero and st.hero.Position) or H.BAYPT
  else look = H.BAYPT + V3(0, 14, 0) end
  if o.look then look = o.look end
  H.sePupil(S, P, st, look)
  H.stars4(S, t, st, o)
  H.coins4(S, t, st, o)
  H.fish4(S, t, st, o)
  H.aura3(S, t, st, o); H.tags3(S, t, st, o); H.tags4t(S, t, st, o)
  -- the thin line of dawn
  local dw = S.act("Dawn")
  if dw then
    if t > T4.sunT - 0.4 and t < T4.stare + 2.0 then
      dw.CFrame = CFrame.new(H.DAWN) * CFrame.Angles(0, rad(90), 0); dw.Transparency = 1 - 0.8 * sm(T4.sunT - 0.4, T4.sunT + 0.6, t) * (1 - sm(T4.stare, T4.stare + 2.0, t))
    else dw.CFrame = CF(0, -4000, 0) end
  end
  do local fg = S.stage and S.stage:FindFirstChild("FishGlow"); if fg and not o.fglow then fg.CFrame = CF(0, -4000, 0) end end
  st.P = P; st.tip = P.reachTip
  return st
end

function H.fishGlow(S, pos, size, tr)
  local fg = S.stage:FindFirstChild("FishGlow")
  if not fg then
    fg = Instance.new("Part"); fg.Name = "FishGlow"; fg.Shape = Enum.PartType.Ball; fg.Anchored = true; fg.CanCollide = false; fg.CanQuery = false; fg.CanTouch = false; fg.CastShadow = false
    fg.Material = Enum.Material.Neon; fg.Color = Color3.fromRGB(255, 176, 70)
    local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(255, 200, 110); l.Brightness = 8; l.Range = 60; l.Shadows = false; l.Parent = fg
    fg.Parent = S.stage
  end
  fg.Size = Vector3.new(size, size, size); fg.Transparency = tr; fg.CFrame = CFrame.new(pos)
end
return H
