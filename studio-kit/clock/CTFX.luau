-- ReplicatedStorage.CTFX (Claude, 12-12): effects for "I FROZE THE WHOLE TOWN" (work in Edit for stills and on the filming client).
-- The frozen fire ribbon (amber glass, frost rim, hanging embers), the freeze ring (white-blue light from the clock face),
-- the pigeon flock, the fountain water (live or frozen glass), dust motes, and the frozen/unfrozen switch for particle emitters.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("CTCommon"):Clone())
local X = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi, clamp = math.rad, math.sin, math.cos, math.pi, math.clamp
local M = Enum.Material
local part, ball = K.part, K.ball
local CYLT = Enum.PartType.Cylinder
local O = K.O.sq

function X.folder()
  local f = workspace:FindFirstChild("CTClient")
  if not f then f = Instance.new("Folder"); f.Name = "CTClient"; f.Parent = workspace end
  return f
end
function X.sub(name) local f = X.folder():FindFirstChild(name); if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = X.folder() end; return f end
function X.clear(name) local f = X.folder():FindFirstChild(name); if f then f:Destroy() end end

-- ===== particle freeze: TimeScale 0 holds every particle where it is (the frozen-moment look) =====
function X.freezeEmitters(root, frozen)
  local slow = workspace:GetAttribute("Slow") or 1
  for _, d in ipairs(root:GetDescendants()) do
    if d:IsA("ParticleEmitter") then
      if frozen then d.TimeScale = 0 else d.TimeScale = 1 / slow end
    end
  end
end

-- ===== bezier =====
local function bez(p0, p1, p2, p3, u) local v = 1 - u; return p0 * v ^ 3 + p1 * 3 * v * v * u + p2 * 3 * v * u * u + p3 * u ^ 3 end
X.bez = bez

-- ===== the fire ribbon =====
-- pts = {p0 (mouth), p1, p2, p3 (foot on the cobbles)}. state: 0 = live fire, 1 = frozen (amber glass). Returns a handle.
local AMBER, AMBER2, CORE, FROST = C(255, 136, 40), C(255, 178, 76), C(255, 92, 18), C(214, 236, 255)
function X.ribbon(par, pts, o)
  o = o or {}
  local f = K.model("FireRibbon", par)
  local N = o.n or 84
  local h = {model = f, segs = {}, cores = {}, licks = {}, embers = {}, frost = {}, steps = {}, pts = pts}
  local rng = Random.new(o.seed or 17)
  local prev = bez(pts[1], pts[2], pts[3], pts[4], 0)
  for i = 1, N do
    local u = i / N
    local p = bez(pts[1], pts[2], pts[3], pts[4], u)
    local mid = (prev + p) / 2
    local d = p - prev
    -- width: narrow at the mouth, widest near the foot (a slide); a lazy twist so it reads as flame, not a pipe
    local w = (o.w0 or 4.4) + (o.w1 or 7.4) * u ^ 0.8 + 0.6 * sin(u * 23)
    local th = (o.t0 or 2.6) + (o.t1 or 1.8) * u ^ 0.7
    local side = d:Cross(V3(0, 1, 0)); if side.Magnitude < 1e-3 then side = V3(1, 0, 0) end; side = side.Unit
    local up = side:Cross(d).Unit
    local twist = sin(u * 5 + 0.6) * 0.12
    local cf = CFrame.lookAt(mid, mid + d, up) * ANG(0, 0, twist)
    local L = math.max(d.Magnitude * 3.2, 1.2)
    local s = K.ell(f, "Glass", V3(w, th, L), cf, AMBER, M.Glass)
    s.CastShadow = false; s.Transparency = 0.3
    h.segs[i] = s
    local c = K.ell(f, "Core", V3(w * 0.42, th * 0.42, L * 0.95), cf * CF(0, -th * 0.04, 0), CORE, M.Neon)
    c.CastShadow = false; c.Transparency = 0.45
    h.cores[i] = c
    -- frozen flame licks along both edges, swept back toward the mouth
    if i % 4 == 0 then
      for _, sx in ipairs({-1, 1}) do
        local L = rng:NextNumber(1.6, 3.4) * (0.6 + u * 0.7)
        local lp = (cf * CF(sx * w * 0.42, th * 0.15, 0)).Position
        local tipDir = (-d.Unit * 0.7 + side * sx * 0.6 + up * rng:NextNumber(0.2, 0.9)).Unit
        local lk = K.ell(f, "Lick", V3(L * 0.34, L * 0.26, L), CFrame.lookAt(lp + tipDir * L * 0.4, lp + tipDir * L), AMBER2, M.Glass)
        lk.Transparency = 0.25; lk.CastShadow = false
        h.licks[#h.licks + 1] = lk
      end
    end
    -- frost rim on the top edges (cold fire)
    if i % 3 == 1 then
      for _, sx in ipairs({-1, 1}) do
        local fr = part(f, "Frost", V3(0.25, 0.2, d.Magnitude * 3.4), cf * CF(sx * w * 0.36, th * 0.42, 0), FROST, M.Glass)
        fr.Transparency = 0.3; fr.CastShadow = false
        h.frost[#h.frost + 1] = fr
      end
    end
    -- amber "steps" on the top surface (where the kid's feet land)
    if u > 0.08 and i % 3 == 1 then
      local st = part(f, "Step", V3(w * 0.62, 0.22, d.Magnitude * 1.2), cf * CF(0, th * 0.47, 0), C(255, 196, 110), M.Glass)
      st.Transparency = 0.35; st.CastShadow = false
      h.steps[#h.steps + 1] = {p = st, u = u}
    end
    -- hanging embers round the ribbon
    for k = 1, (i % 2 == 0) and 1 or 0 do
      local ep = mid + side * rng:NextNumber(-w, w) + up * rng:NextNumber(-1, 3) + V3(0, rng:NextNumber(-1, 2), 0)
      local e = ball(f, "Ember", rng:NextNumber(0.18, 0.42), ep, C(255, 170, 70), M.Neon)
      e.CastShadow = false
      h.embers[#h.embers + 1] = {p = e, base = ep, ph = rng:NextNumber(0, 6), v = V3(rng:NextNumber(-1, 1), rng:NextNumber(0.5, 2), rng:NextNumber(-1, 1))}
    end
    prev = p
  end
  -- splash crown where it meets the cobbles (frozen glass flames splaying out)
  local foot = pts[4]
  for k = 0, 9 do
    local a = rad(k * 36 + rng:NextNumber(-10, 10))
    local L = rng:NextNumber(2.4, 4.6)
    local dir = V3(cos(a), rng:NextNumber(0.5, 1.1), sin(a)).Unit
    local sp = K.ell(f, "Splash", V3(L * 0.3, L * 0.22, L), CFrame.lookAt(foot + dir * L * 0.45, foot + dir * L), AMBER2, M.Glass)
    sp.Transparency = 0.22; sp.CastShadow = false
    h.licks[#h.licks + 1] = sp
  end
  local pool = K.ell(f, "FootPool", V3(9, 1.0, 9), CF(foot + V3(0, 0.2, 0)), AMBER, M.Glass); pool.Transparency = 0.2; pool.CastShadow = false
  h.segs[#h.segs + 1] = pool
  -- a few warm lights along it (the glow it throws on the square)
  for _, u in ipairs({0.25, 0.6, 0.95}) do
    local lp = part(f, "RibbonLight", V3(0.2, 0.2, 0.2), CF(bez(pts[1], pts[2], pts[3], pts[4], u)), C(255, 255, 255)); lp.Transparency = 1
    h.light = h.light or {}; h.light[#h.light + 1] = K.plight(lp, C(255, 160, 70), 1.4, 26, false)
  end
  -- live-fire particles (only while state < 1)
  local fe = part(f, "FireEmitBox", V3(2, 2, 2), CF(pts[1]), C(255, 255, 255)); fe.Transparency = 1
  h.fireBox = fe
  h.fire = K.emitter(fe, "Flames", {rate = 0, tex = "rbxasset://textures/particles/fire_main.dds", col = ColorSequence.new(C(255, 220, 120), C(255, 90, 20)), le = 1, li = 0, s0 = 3, s1 = 6, a0 = 0.1, a1 = 0.5, l0 = 0.4, l1 = 0.7, v0 = 2, v1 = 5, spread = 30})
  X.ribbonState(h, o.state or 1, 0)
  return h
end
function X.ribbonPoint(h, u) local p = h.pts; return bez(p[1], p[2], p[3], p[4], clamp(u, 0, 1)) end
-- top-of-ribbon walking surface at u (position, forward direction, up)
function X.ribbonWalk(h, u)
  local p0 = X.ribbonPoint(h, u); local p1 = X.ribbonPoint(h, u + 0.01)
  local th = 2.6 + 1.8 * u ^ 0.7
  local d = (p1 - p0); if d.Magnitude < 1e-4 then d = V3(0, 0, -1) end
  return p0 + V3(0, th * 0.5 + 0.15, 0), d.Unit
end
-- state 0 = live (bright, flickering), 1 = frozen glass; t = time (for the flicker)
function X.ribbonState(h, state, t)
  local live = 1 - state
  for i, s in ipairs(h.segs) do
    s.Color = AMBER:Lerp(C(255, 200, 90), live * 0.5)
    s.Material = (state > 0.5) and M.Glass or M.Neon
    s.Transparency = (state > 0.5) and 0.3 or (0.3 + 0.15 * sin(t * 30 + i))
  end
  for i, c in ipairs(h.cores) do c.Transparency = (state > 0.5) and 0.45 or (0.1 + 0.1 * sin(t * 24 + i * 1.7)); c.Color = CORE:Lerp(C(255, 230, 140), live * 0.6) end
  for _, fr in ipairs(h.frost) do fr.Transparency = (state > 0.5) and 0.3 or 1 end
  for _, st in ipairs(h.steps) do st.p.Transparency = (state > 0.5) and 0.35 or 1 end
  for _, e in ipairs(h.embers) do
    if state > 0.5 then e.p.CFrame = CF(e.base) else e.p.CFrame = CF(e.base + e.v * ((t * 2 + e.ph) % 2)) end
  end
  if h.fire then h.fire.Rate = (state > 0.5) and 0 or 60 end
  if h.light then for _, l in ipairs(h.light) do l.Brightness = (state > 0.5) and 1.2 or (2 + 0.6 * sin(t * 20)) end end
end

-- ===== the freeze ring =====
-- a ring (torus of glowing segments + a soft halo) in the plane given by cf (ring in cf's XZ plane). Returns a handle; X.ringSet(h, cf, r, alpha)
function X.ring(par, n, name)
  local f = K.model(name or "FreezeRing", par)
  local h = {model = f, core = {}, halo = {}, n = n or 72}
  for i = 1, h.n do
    local c = part(f, "RingCore", V3(1, 1, 1), CF(), C(236, 248, 255), M.Neon); c.CastShadow = false
    local g = part(f, "RingHalo", V3(1, 1, 1), CF(), C(150, 210, 255), M.Neon); g.CastShadow = false
    h.core[i] = c; h.halo[i] = g
  end
  h.sheet = part(f, "RingSheet", V3(0.2, 1, 1), CF(), C(200, 232, 255), M.Neon, CYLT); h.sheet.CastShadow = false
  return h
end
function X.ringSet(h, cf, r, alpha, thick, sheet)
  thick = thick or math.max(0.6, r * 0.012)
  local seg = 2 * pi * r / h.n * 1.06
  for i = 1, h.n do
    local a = (i / h.n) * 2 * pi
    local p = cf * CF(cos(a) * r, 0, sin(a) * r)
    local rot = p * ANG(0, -a, 0)
    h.core[i].Size = V3(thick, thick, seg); h.core[i].CFrame = rot
    h.halo[i].Size = V3(thick * 4, thick * 2.2, seg); h.halo[i].CFrame = rot
    h.core[i].Transparency = 1 - alpha; h.halo[i].Transparency = 1 - alpha * 0.32
  end
  if sheet and sheet > 0 then
    h.sheet.Size = V3(0.2, r * 2, r * 2); h.sheet.CFrame = cf * ANG(0, 0, rad(90)); h.sheet.Transparency = 1 - sheet
  else h.sheet.Transparency = 1 end
end

-- ===== pigeons =====
local GREY, GREY2, NECK = C(118, 122, 138), C(92, 96, 112), C(82, 128, 112)
function X.bird(par, s)
  s = s or 1
  local b = K.model("Pigeon", par)
  local body = K.ell(b, "Body", V3(0.9, 0.85, 1.6) * s, CF(), GREY, M.SmoothPlastic)
  local breast = K.ell(b, "Breast", V3(0.8, 0.8, 0.9) * s, CF(), C(140, 128, 150), M.SmoothPlastic)
  local neck = K.ell(b, "Neck", V3(0.55, 0.6, 0.55) * s, CF(), NECK, M.SmoothPlastic)
  local head = K.ell(b, "Head", V3(0.46, 0.46, 0.52) * s, CF(), GREY2, M.SmoothPlastic)
  local beak = part(b, "Beak", V3(0.12, 0.1, 0.28) * s, CF(), C(60, 56, 56), M.SmoothPlastic)
  local tail = part(b, "Tail", V3(0.7, 0.08, 0.8) * s, CF(), GREY2, M.SmoothPlastic)
  local parts = {Body = body, Breast = breast, Neck = neck, Head = head, Beak = beak, Tail = tail}
  for _, sd in ipairs({"L", "R"}) do
    parts["Wing" .. sd] = K.ell(b, "Wing" .. sd, V3(1.25, 0.12, 0.9) * s, CF(), GREY, M.SmoothPlastic)
    parts["Tip" .. sd] = K.ell(b, "Tip" .. sd, V3(1.1, 0.1, 0.6) * s, CF(), C(58, 60, 72), M.SmoothPlastic)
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
      p["Tip" .. n].CFrame = cf * CF(sd * 0.42 * s, 0.05 * s, 0.85 * s) * ANG(0, sd * rad(-85), 0) * ANG(0, 0, sd * rad(70))
    else
      local w1 = sh * ANG(0, 0, sd * flap) * CF(sd * 0.6 * s, 0, 0)
      p["Wing" .. n].CFrame = w1
      p["Tip" .. n].CFrame = w1 * CF(sd * 0.6 * s, 0, 0) * ANG(0, 0, sd * flap * 0.5) * CF(sd * 0.45 * s, 0, 0.1 * s)
    end
  end
end
-- a flock: n birds; list of {q, o (origin), d (dir), v, ph}
function X.flock(par, n, centre, seed, spread)
  local rng = Random.new(seed or 3)
  local list = {}
  spread = spread or 30
  for i = 1, n do
    local q = X.bird(par, rng:NextNumber(0.9, 1.15))
    local o = centre + V3(rng:NextNumber(-spread, spread), rng:NextNumber(-spread * 0.2, spread * 0.3), rng:NextNumber(-spread, spread))
    local d = V3(rng:NextNumber(-1, 1), rng:NextNumber(0.1, 0.5), rng:NextNumber(-1, 1)).Unit
    list[i] = {q = q, o = o, d = d, v = rng:NextNumber(10, 16), ph = rng:NextNumber(0, 2 * pi)}
  end
  return list
end
-- flying flock at time t (frozen: pass the same t every frame)
function X.flockFly(list, t)
  for _, b in ipairs(list) do
    local p = b.o + b.d * b.v * t
    local flap = sin(t * 14 + b.ph) * 0.9 + 0.2
    X.birdPose(b.q, CFrame.lookAt(p, p + b.d) * ANG(rad(8), 0, 0), flap, 0)
  end
end

-- ===== fountain water =====
-- jets: a tall central plume, 4 arcs from the lion spouts into the middle bowl, 8 overflow sheets into the basin
local FW = {base = 22, mid = 11, top = 5.4, yBase = 2.6, yMid = 7.4, yTop = 11.4, yFin = 14.6}
local function arcPts(a, b, h, n)
  local out = {}
  for i = 0, n do
    local u = i / n
    local p = a:Lerp(b, u) + V3(0, h * 4 * u * (1 - u), 0)
    out[#out + 1] = p
  end
  return out
end
function X.fountainWater(par, centre)
  centre = centre or O
  local f = K.model("FountainWater", par)
  local h = {model = f, tubes = {}, drops = {}, pools = {}, emit = {}}
  local WATER = C(176, 220, 245)
  local function tube(pts, r)
    for i = 1, #pts - 1 do
      local a, b = pts[i], pts[i + 1]
      local c = K.cyl(f, "Jet", a, b, r, WATER, M.Glass); c.Transparency = 0.3; c.CastShadow = false
      c.Size = V3(c.Size.X * 1.25, c.Size.Y, c.Size.Z)
      h.tubes[#h.tubes + 1] = c
    end
  end
  local rng = Random.new(21)
  -- central plume up to y 24, falling back in a crown of 8 arcs
  local top = centre + V3(0, FW.yFin + 1.2, 0)
  local peak = centre + V3(0, 19.5, 0)
  tube({top, top:Lerp(peak, 0.5), peak}, 0.32)
  for k = 0, 13 do
    local a = rad(k * (360 / 14) + 10)
    local land = centre + V3(cos(a) * 2.5, FW.yTop + 0.2, sin(a) * 2.5)
    tube(arcPts(peak, land, 0.9, 6), 0.1)
  end
  -- four arcs from the lion spouts into the middle bowl
  for k = 0, 3 do
    local a = rad(k * 90)
    local sp = centre + V3(cos(a) * 1.5, FW.yTop + 2.0, sin(a) * 1.5)
    local land = centre + V3(cos(a) * 4.6, FW.yMid + 0.3, sin(a) * 4.6)
    tube(arcPts(sp, land, 1.8, 7), 0.2)
  end
  -- overflow sheets from the middle bowl rim to the basin
  for k = 0, 7 do
    local a = rad(k * 45)
    local lip = centre + V3(cos(a) * 5.9, FW.yMid + 0.1, sin(a) * 5.9)
    local land = centre + V3(cos(a) * 8.0, 1.2, sin(a) * 8.0)
    local pts = arcPts(lip, land, 0.6, 6)
    for i = 1, #pts - 1 do
      local s = part(f, "Sheet", V3(2.4, 0.18, (pts[i + 1] - pts[i]).Magnitude * 1.2), CFrame.lookAt((pts[i] + pts[i + 1]) / 2, pts[i + 1]), WATER, M.Glass)
      s.Transparency = 0.35; s.CastShadow = false; h.tubes[#h.tubes + 1] = s
    end
  end
  -- water surfaces in the three bowls
  local function pool(y, d) local p = K.disc(f, "Pool", centre + V3(0, y, 0), d, 0.2, C(120, 186, 220), M.Glass); p.Transparency = 0.25; p.CastShadow = false; h.pools[#h.pools + 1] = p end
  pool(1.9, FW.base - 1.4); pool(FW.yMid - 0.1, FW.mid - 0.6); pool(FW.yTop - 0.05, FW.top - 0.4)
  -- droplets (frozen: hanging glass beads round the crown and the arcs)
  for i = 1, 60 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(0.5, 8.5); local y = rng:NextNumber(2, 24 - r * 1.4)
    local dp = ball(f, "Drop", rng:NextNumber(0.14, 0.32), centre + V3(cos(a) * r, y, sin(a) * r), C(220, 240, 255), M.Glass)
    dp.Transparency = 0.2; dp.CastShadow = false
    h.drops[#h.drops + 1] = {p = dp, base = dp.Position, ph = rng:NextNumber(0, 1)}
  end
  -- splash spray (live only)
  local sb = part(f, "SprayBox", V3(16, 1, 16), CF(centre + V3(0, 2, 0)), C(255, 255, 255)); sb.Transparency = 1
  h.emit[1] = K.emitter(sb, "Spray", {rate = 0, col = C(230, 245, 255), s0 = 0.4, s1 = 1.2, a0 = 0.4, a1 = 0.8, l0 = 0.6, l1 = 1.0, v0 = 3, v1 = 6, spread = 40, acc = V3(0, -20, 0),
    shape = Enum.ParticleEmitterShape.Box, tex = "rbxasset://textures/particles/sparkles_main.dds", le = 0.3})
  return h
end
-- state 0 = running water (shimmer, falling drops), 1 = frozen like glass
function X.fountainState(h, state, t)
  for i, p in ipairs(h.tubes) do
    if state > 0.5 then p.Material = M.Glass; p.Color = C(176, 222, 250); p.Transparency = 0.3
    else p.Material = M.Glass; p.Color = C(170, 214, 242); p.Transparency = 0.3 + 0.12 * sin(t * 18 + i * 0.7) end
  end
  for _, pl in ipairs(h.pools) do pl.Color = (state > 0.5) and C(196, 228, 246) or C(120, 186, 220); pl.Material = (state > 0.5) and M.Ice or M.Glass; pl.Transparency = (state > 0.5) and 0.1 or 0.25 end
  for _, d in ipairs(h.drops) do
    if state > 0.5 then d.p.CFrame = CF(d.base); d.p.Transparency = 0.15
    else local u = (t * 1.6 + d.ph) % 1; d.p.CFrame = CF(d.base - V3(0, u * u * 3, 0)); d.p.Transparency = 0.25 + u * 0.6 end
  end
  if h.emit[1] then h.emit[1].Rate = (state > 0.5) and 0 or 50 end
end

-- ===== dust motes for an area (they hang still in the freeze) =====
function X.dust(par, cf, size, rate, col)
  local p = part(par, "DustBox", size, cf, C(255, 255, 255)); p.Transparency = 1
  local e = K.emitter(p, "Motes", {rate = rate or 30, col = col or C(255, 240, 210), s0 = 0.12, s1 = 0.12, a0 = 0.25, a1 = 0.45, l0 = 10, l1 = 16, v0 = 0.05, v1 = 0.3, le = 0.6, li = 0.4,
    shape = Enum.ParticleEmitterShape.Box, tex = "rbxasset://textures/particles/sparkles_main.dds"})
  return e, p
end

-- ===== little props for the busy square (s804): juggler's balls, a falling apple =====
function X.balls(par, n)
  local list = {}
  local cols = {C(230, 60, 60), C(250, 210, 60), C(70, 140, 230), C(80, 190, 110)}
  for i = 1, n do list[i] = ball(par, "JuggleBall", 0.55, V3(), cols[(i - 1) % #cols + 1], M.SmoothPlastic) end
  return list
end
function X.ballsPose(list, hands, t)
  local n = #list
  for i, b in ipairs(list) do
    local ph = (t * 1.6 + i / n) % 1
    local a = ph * 2 * pi
    b.CFrame = CF(hands + V3(cos(a) * 1.0, 1.6 + sin(a) * 1.6 + 1.2 * math.abs(sin(a)), 0))
  end
end
return X
