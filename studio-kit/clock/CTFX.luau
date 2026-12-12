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
-- The body is one smooth procedural mesh (EditableMesh -> MeshPart, nothing uploaded): an amber glass skin with rippled frozen-flame
-- ridges, and a glowing core inside it. Licks, a frost rim and hanging embers are small parts.
local AMBER, AMBER2, CORE, FROST = C(255, 136, 40), C(255, 178, 76), C(255, 92, 18), C(214, 236, 255)
local AS = game:GetService("AssetService")
local RunS = game:GetService("RunService")
local function scoped(mesh)
  local content = Content.fromObject(mesh)
  if RunS:IsRunning() then
    local st, rep = AS:CreateDataModelContentAsync(content)
    assert(st == Enum.CreateContentResult.Success, "ribbon mesh budget: " .. tostring(st))
    return rep
  end
  return content
end
-- a tube along a bezier; rad(u, a) -> (w, h) half-widths; col(u, a) -> Color3. Returns a MeshPart (Anchored) or nil
local function tube(par, name, pts, N, Mr, rad, col)
  local P = {}
  for i = 0, N do P[i] = bez(pts[1], pts[2], pts[3], pts[4], i / N) end
  local lo, hi = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
  for i = 0, N do lo = lo:Min(P[i]); hi = hi:Max(P[i]) end
  local centre = (lo + hi) / 2
  local mesh = AS:CreateEditableMesh()
  local rings = {}
  local colorIds = {}
  for i = 0, N do
    local u = i / N
    local d = (P[math.min(N, i + 1)] - P[math.max(0, i - 1)]); if d.Magnitude < 1e-4 then d = V3(0, -1, 0) end; d = d.Unit
    local side = d:Cross(V3(0, 1, 0)); if side.Magnitude < 1e-3 then side = V3(1, 0, 0) end; side = side.Unit
    local up = side:Cross(d).Unit
    local ring = {}
    for j = 0, Mr - 1 do
      local a = (j / Mr) * 2 * pi
      local w, h = rad(u, a)
      local pos = P[i] + side * cos(a) * w + up * sin(a) * h
      local nrm = (side * cos(a) / math.max(w, 0.05) + up * sin(a) / math.max(h, 0.05)).Unit
      local c = col(u, a)
      local key = c:ToHex()
      if not colorIds[key] then colorIds[key] = mesh:AddColor(c, 1) end
      ring[j + 1] = {v = mesh:AddVertex(pos - centre), n = mesh:AddNormal(nrm), c = colorIds[key], p = pos, nv = nrm}
    end
    rings[i] = ring
  end
  local function tri(a, b, c)
    local cross = (b.p - a.p):Cross(c.p - a.p)
    if cross.Magnitude < 1e-6 then return end
    if cross:Dot(a.nv + b.nv + c.nv) < 0 then b, c = c, b end
    local f = mesh:AddTriangle(a.v, b.v, c.v)
    mesh:SetFaceNormals(f, {a.n, b.n, c.n}); mesh:SetFaceColors(f, {a.c, b.c, c.c})
  end
  for i = 0, N - 1 do
    for j = 1, Mr do
      local j2 = j % Mr + 1
      local a, b, c2, d = rings[i][j], rings[i][j2], rings[i + 1][j2], rings[i + 1][j]
      tri(a, b, c2); tri(a, c2, d)
    end
  end
  local ok, mp = pcall(AS.CreateMeshPartAsync, AS, scoped(mesh), {CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise})
  if not ok then warn("RIBBON MESH " .. tostring(mp)); return nil end
  mp.Name = name; mp.Anchored = true; mp.CanCollide = false; mp.CanQuery = false; mp.CanTouch = false; mp.CastShadow = false
  mp.CFrame = CF(centre); mp.Color = C(255, 255, 255); mp.Parent = par
  return mp
end
X.tube = tube
function X.ribbon(par, pts, o)
  o = o or {}
  local f = K.model("FireRibbon", par)
  local h = {model = f, segs = {}, cores = {}, licks = {}, embers = {}, frost = {}, steps = {}, pts = pts}
  local rng = Random.new(o.seed or 17)
  local w0, w1, t0, t1 = o.w0 or 4.4, o.w1 or 7.4, o.t0 or 2.6, o.t1 or 1.8
  local function width(u) return (w0 + w1 * u ^ 0.8) * 0.5 end
  local function thick(u) return (t0 + t1 * u ^ 0.7) * 0.5 end
  h.width, h.thick = width, thick
  -- the glass skin: frozen-flame ridges ripple along it and round it
  local skin = tube(f, "RibbonGlass", pts, 90, 20, function(u, a)
    local rip = 1 + 0.13 * sin(u * 46 + a * 3) + 0.07 * sin(u * 97 - a * 5)
    local tongue = 1 + 0.18 * math.max(0, sin(a)) * math.max(0, sin(u * 31 + 1.3))
    return width(u) * rip, thick(u) * rip * tongue
  end, function(u, a)
    local top = math.max(0, sin(a))
    return C(255, 128, 34):Lerp(C(255, 196, 96), top * 0.7):Lerp(C(255, 230, 170), math.max(0, sin(u * 46 + a * 3)) * 0.25)
  end)
  if skin then skin.Material = M.Glass; skin.Transparency = 0.2; h.segs[#h.segs + 1] = skin end
  local core = tube(f, "RibbonCore", pts, 60, 12, function(u, a) return width(u) * 0.42, thick(u) * 0.42 end, function(u, a) return C(255, 110, 24):Lerp(C(255, 70, 12), u) end)
  if core then core.Material = M.Neon; core.Transparency = 0.35; h.cores[#h.cores + 1] = core end
  for i = 1, 70 do
    local u = i / 70
    local p = bez(pts[1], pts[2], pts[3], pts[4], u)
    local q = bez(pts[1], pts[2], pts[3], pts[4], math.min(1, u + 0.02))
    local d = (q - p); if d.Magnitude < 1e-4 then d = V3(0, -1, 0) end; d = d.Unit
    local side = d:Cross(V3(0, 1, 0)); if side.Magnitude < 1e-3 then side = V3(1, 0, 0) end; side = side.Unit
    local up = side:Cross(d).Unit
    local w, th = width(u), thick(u)
    -- frozen flame licks off both edges, swept back toward the mouth
    if i % 4 == 0 then
      for _, sx in ipairs({-1, 1}) do
        local L = rng:NextNumber(1.8, 3.6) * (0.6 + u * 0.6)
        local lp = p + side * sx * w * 0.85 + up * th * 0.2
        local tipDir = (-d * 0.7 + side * sx * 0.6 + up * rng:NextNumber(0.2, 0.9)).Unit
        local lk = K.ell(f, "Lick", V3(L * 0.34, L * 0.24, L), CFrame.lookAt(lp + tipDir * L * 0.4, lp + tipDir * L), AMBER2, M.Glass)
        lk.Transparency = 0.25; lk.CastShadow = false
        h.licks[#h.licks + 1] = lk
      end
    end
    -- the frost rim along the top edges (cold fire)
    if i % 2 == 0 then
      for _, sx in ipairs({-1, 1}) do
        local fr = part(f, "Frost", V3(0.22, 0.16, 2.0), CFrame.lookAt(p + side * sx * w * 0.72 + up * th * 0.72, p + side * sx * w * 0.72 + up * th * 0.72 + d), FROST, M.Glass)
        fr.Transparency = 0.35; fr.CastShadow = false
        h.frost[#h.frost + 1] = fr
      end
    end
    if u > 0.08 then h.steps[#h.steps + 1] = {u = u} end
    if i % 3 == 0 then
      local ep = p + side * rng:NextNumber(-w * 2, w * 2) + up * rng:NextNumber(-1, 3) + V3(0, rng:NextNumber(-1, 2), 0)
      local e = ball(f, "Ember", rng:NextNumber(0.18, 0.42), ep, C(255, 170, 70), M.Neon)
      e.CastShadow = false
      h.embers[#h.embers + 1] = {p = e, base = ep, ph = rng:NextNumber(0, 6), v = V3(rng:NextNumber(-1, 1), rng:NextNumber(0.5, 2), rng:NextNumber(-1, 1))}
    end
  end
  -- splash crown where it meets the cobbles (frozen glass flames splaying out)
  local foot = pts[4]
  for k = 0, 11 do
    local a = rad(k * 30 + rng:NextNumber(-10, 10))
    local L = rng:NextNumber(2.4, 5.0)
    local dir = V3(cos(a), rng:NextNumber(0.4, 1.0), sin(a)).Unit
    local sp = K.ell(f, "Splash", V3(L * 0.3, L * 0.22, L), CFrame.lookAt(foot + dir * L * 0.45, foot + dir * L), AMBER2, M.Glass)
    sp.Transparency = 0.22; sp.CastShadow = false
    h.licks[#h.licks + 1] = sp
  end
  local pool = K.ell(f, "FootPool", V3(11, 1.2, 11), CF(foot + V3(0, 0.25, 0)), AMBER, M.Glass); pool.Transparency = 0.2; pool.CastShadow = false
  h.licks[#h.licks + 1] = pool
  for _, u in ipairs({0.25, 0.6, 0.95}) do
    local lp = part(f, "RibbonLight", V3(0.2, 0.2, 0.2), CF(bez(pts[1], pts[2], pts[3], pts[4], u)), C(255, 255, 255)); lp.Transparency = 1
    h.light = h.light or {}; h.light[#h.light + 1] = K.plight(lp, C(255, 160, 70), 1.4, 26, false)
  end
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
  local th = h.thick and h.thick(u) * 2 or 3
  local d = (p1 - p0); if d.Magnitude < 1e-4 then d = V3(0, 0, -1) end
  return p0 + V3(0, th * 0.5 + 0.15, 0), d.Unit
end
-- state 0 = live (bright, flickering), 1 = frozen glass; t = time (for the flicker)
function X.ribbonState(h, state, t)
  local live = 1 - state
  for i, s in ipairs(h.segs) do
    s.Material = (state > 0.5) and M.Glass or M.Neon
    s.Transparency = (state > 0.5) and 0.2 or (0.3 + 0.12 * sin(t * 30 + i))
  end
  for i, c in ipairs(h.cores) do c.Transparency = (state > 0.5) and 0.35 or (0.05 + 0.08 * sin(t * 24 + i * 1.7)) end
  for _, fr in ipairs(h.frost) do fr.Transparency = (state > 0.5) and 0.3 or 1 end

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
local GREY, GREY2, NECK = C(100, 104, 120), C(80, 84, 100), C(70, 120, 104)
local TIPROT = {[1] = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, -1, 0), Vector3.new(0, 0, 1)), [-1] = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 1, 0), Vector3.new(0, 0, 1))}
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
    parts["Wing" .. sd] = K.ell(b, "Wing" .. sd, V3(1.3, 0.1, 0.72) * s, CF(), GREY, M.SmoothPlastic)
    parts["Bar" .. sd] = part(b, "Bar" .. sd, V3(0.9, 0.11, 0.08) * s, CF(), C(48, 50, 60), M.SmoothPlastic)
    -- primaries: a tapered wedge, pointed at the tip, swept trailing edge
    parts["Tip" .. sd] = K.wedge(b, "Tip" .. sd, V3(0.07, 0.8, 1.55) * s, CF(), C(56, 58, 70), M.SmoothPlastic)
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
  local peak = centre + V3(0, 18.2, 0)
  tube({top, top:Lerp(peak, 0.5), peak}, 0.34)
  -- the crown: a water umbrella. Each arc leaves the top outward and a little up, then falls in a parabola into the middle bowl
  for k = 0, 15 do
    local a = rad(k * (360 / 16) + 10)
    local d = V3(cos(a), 0, sin(a))
    local R, rise, land = 4.9, 2.2, FW.yMid + 0.3
    local g = (peak.Y + rise) - land
    local pts = {}
    for i = 0, 12 do
      local u = i / 12
      pts[#pts + 1] = centre + d * (0.35 + R * u) + V3(0, peak.Y - centre.Y + rise * u - g * u * u, 0)
    end
    tube(pts, 0.12)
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
