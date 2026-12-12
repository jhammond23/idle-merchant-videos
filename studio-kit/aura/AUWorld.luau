-- ReplicatedStorage.AUWorld (Claude, 12-12): builds the persistent world of "MY AURA BROKE THE STONE" in workspace.AU (Edit).
-- The Aura Square: round, cobbles in concentric rings, a three-step pale dais with the Aura Stone (granite, a milky crystal vein from a worn
-- handprint to the top; built as two halves that meet along the vein so it can split). North: the castle gate (two round towers, portcullis,
-- the royal balcony with a purple canopy; the west tower top is the dragon's perch). A ring of half-timbered houses with painted shutters,
-- flower boxes and banner lines; the stable in the south-west; the aura-reader's lectern on the east edge of the dais.
-- The outer town (plaster houses, trees, the hill keep) is kept from the bank copy. Nothing of the clock square is used.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("AUCommon"):Clone())
local W = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local T = workspace.Terrain
local part, ball, cyl, wedge, tex, ell, disc = K.part, K.ball, K.cyl, K.wedge, K.tex, K.ell, K.disc
local CYLT = Enum.PartType.Cylinder
local O = K.O.sq
local BANK = workspace:FindFirstChild("Bank")
local function dir(th) return V3(sin(th), 0, -cos(th)) end        -- bearing (0 = north, pi/2 = east)
W.dir = dir

-- palette
local PALE, PALE2, PALED = C(228, 216, 192), C(214, 200, 174), C(194, 180, 156)      -- the dais limestone
local GRAN, GRAN2 = C(86, 84, 92), C(70, 68, 76)                                      -- the stone
local WALL, WALL2 = C(206, 192, 168), C(186, 172, 150)                                -- castle masonry
local TIMBER = C(70, 46, 32)
local GOLD = C(236, 188, 70)
local PURPLE, PURPLE2 = C(92, 44, 140), C(120, 64, 172)
W.BANNER = {C(196, 30, 44), C(34, 74, 186), C(52, 150, 64), C(250, 200, 40), C(128, 56, 176), C(250, 248, 240)}   -- crimson, royal blue, leaf green, sun yellow, violet, white
W.SHUT = {C(186, 34, 48), C(36, 80, 180), C(48, 140, 70), C(236, 178, 36), C(120, 60, 170), C(30, 140, 150)}
W.PLASTER = {C(250, 240, 214), C(246, 222, 196), C(232, 238, 222), C(250, 232, 232), C(240, 230, 250), C(255, 246, 226), C(226, 238, 246)}
W.ROOF = {C(176, 84, 52), C(156, 70, 48), C(190, 104, 64), C(92, 100, 126), C(140, 66, 52)}
W.FLOWERS = {C(240, 60, 90), C(255, 160, 200), C(255, 214, 60), C(255, 120, 50), C(140, 120, 255), C(255, 255, 255)}

-- ===== terrain: pave the town under y = 0 (the bank copy's terrain sits at -2.6 inside the town) =====
function W.terrain()
  for x = -280, 260, 90 do for z = -300, 280, 90 do
    T:FillBlock(CF(O.X + x + 45, -3, O.Z + z + 45), V3(90, 6, 90), M.Cobblestone)
  end task.wait() end
  T:SetMaterialColor(M.Cobblestone, C(150, 140, 128))
  return "terrain"
end

-- ===== clear the bank copy's clock world: keep only the outer town (houses beyond r 125), the trees and the hill keep =====
function W.purgeOld()
  local ct = workspace:FindFirstChild("CT"); if not ct then return "no CT" end
  local root = K.root()
  local outer = K.folder("OuterTown", root)
  local n = 0
  local hs = ct:FindFirstChild("Houses")
  if hs then
    for _, h in ipairs(hs:GetChildren()) do
      local p = h:IsA("Model") and h:GetBoundingBox().Position or (h:IsA("BasePart") and h.Position)
      if p and V3(p.X - O.X, 0, p.Z - O.Z).Magnitude >= 125 then h.Parent = outer; n += 1 end
    end
  end
  for _, nm in ipairs({"Outside", "Castle"}) do local f = ct:FindFirstChild(nm); if f then f.Parent = root end end
  ct:Destroy()
  for _, nm in ipairs({"CTClient"}) do local f = workspace:FindFirstChild(nm); if f then f:Destroy() end end
  return "kept outer houses " .. n
end

-- ===== the cobbles: concentric rings of stones round the dais (the boom, the pebbles and the pool read from any height) =====
local COB = {C(164, 150, 132), C(152, 140, 126), C(176, 162, 142), C(142, 132, 120), C(160, 144, 124), C(182, 170, 150), C(148, 134, 116), C(170, 158, 140)}
function W.cobbles(par)
  local F = K.folder("Cobbles", par); F:ClearAllChildren()
  disc(F, "Mortar", O + V3(0, -0.15, 0), K.R * 2 + 6, 0.4, C(86, 80, 74), M.Concrete)
  T:FillCylinder(CF(O + V3(0, 4, 0)), 12, K.R + 3, M.Air)
  local rng = Random.new(41)
  local r = 15.55; local ring = 0
  while r < K.R do
    local accent = (ring % 9 == 4)
    local rw = accent and 0.9 or 1.06
    local n = math.max(12, math.floor(2 * pi * r / (accent and 1.05 or 1.42)))
    local a0 = rng:NextNumber(0, 2 * pi)
    local seg = 2 * pi / n
    local chunk = Instance.new("Folder"); chunk.Name = "Ring" .. ring
    for i = 0, n - 1 do
      local a = a0 + (i + rng:NextNumber(-0.08, 0.08)) * seg
      local len = 2 * pi * r / n - rng:NextNumber(0.12, 0.2)
      local h = rng:NextNumber(0.4, 0.58)
      local col = accent and C(92, 88, 90):Lerp(C(118, 112, 110), rng:NextNumber()) or COB[rng:NextInteger(1, #COB)]:Lerp(C(128, 118, 106), rng:NextNumber(0, 0.3))
      local p = O + V3(sin(a) * r, h / 2 - 0.22, -cos(a) * r)
      local cf = CFrame.lookAt(p, p + V3(sin(a), 0, -cos(a))) * ANG(rad(rng:NextNumber(-2, 2)), rad(rng:NextNumber(-3, 3)), rad(rng:NextNumber(-2.5, 2.5)))
      local s = part(chunk, "Cobble", V3(len, h, rw - rng:NextNumber(0.1, 0.16)), cf, col, accent and M.Basalt or M.Slate)
      s.CastShadow = false
    end
    chunk.Parent = F
    r += rw; ring += 1
    task.wait()
  end
  K.ring(F, "Kerb", CF(O + V3(0, 0.15, 0)), K.R + 0.9, 1.6, C(150, 142, 132), M.Granite, 96)
  return "cobbles rings " .. ring
end

-- ===== the dais: three round steps of pale stone =====
function W.dais(par)
  local D = K.model("Dais", par)
  for i, rr in ipairs({15, 12, 9}) do
    local y0 = (i - 1) * 0.9
    local core = disc(D, "Step" .. i, O + V3(0, y0 + 0.45, 0), rr * 2 - 0.3, 0.9, PALE2, M.Limestone)
    -- the edge: dressed blocks with joints, slightly proud
    local n = math.floor(2 * pi * rr / 3.2)
    for k = 0, n - 1 do
      local a = (k + 0.5) / n * 2 * pi
      local p = O + V3(sin(a) * (rr - 0.55), y0 + 0.45, -cos(a) * (rr - 0.55))
      local b = part(D, "Edge", V3(2 * pi * rr / n - 0.12, 0.9, 1.2), CFrame.lookAt(p, p + V3(sin(a), 0, -cos(a))), (k % 3 == 0) and PALED or PALE, M.Limestone)
    end
    task.wait()
  end
  -- flagstone joints on each tread
  for i, rr in ipairs({15, 12, 9}) do
    local y = i * 0.9 + 0.005
    local r0 = (i < 3) and ({12, 9})[i] or 0.6
    local n = (i < 3) and 16 or 10
    for k = 0, n - 1 do
      local a = k / n * 2 * pi + i * 0.3
      local r1 = rr - 1.2
      local mid = (r0 + r1) / 2
      local p = O + V3(sin(a) * mid, y, -cos(a) * mid)
      local j = part(D, "Joint", V3(0.12, 0.03, r1 - r0), CFrame.lookAt(p, p + V3(sin(a), 0, -cos(a))), C(150, 138, 118), M.Concrete); j.CastShadow = false
    end
  end
  -- a carved inlay ring on the top
  K.ring(D, "Inlay", CF(O + V3(0, 2.72, 0)), 7.2, 0.25, C(196, 170, 120), M.Marble, 48)
  return D
end

-- ===== the Aura Stone: two CSG halves that meet along the crystal vein =====
-- stone-local frame: origin at the foot centre on the dais top, +Z = the front (south), +Y up. Height 14.
W.STONE = {h = 14, hand = V3(0, 3.45, 0)}
-- the seam / vein polyline in the stone's XY (x as a function of y), from the foot to the top; passes through the handprint
local SEAM = {{0.35, -0.6}, {0.2, 1.4}, {-0.15, 2.6}, {0.0, 3.45}, {0.32, 4.6}, {0.05, 5.8}, {-0.3, 7.1}, {-0.05, 8.3}, {0.28, 9.6}, {0.0, 10.9}, {-0.22, 12.1}, {0.06, 13.3}, {0.1, 15.5}}
W.SEAM = SEAM
function W.seamX(y)
  for i = 1, #SEAM - 1 do
    local a, b = SEAM[i], SEAM[i + 1]
    if y <= b[2] then local u = math.clamp((y - a[2]) / (b[2] - a[2]), 0, 1); return a[1] + (b[1] - a[1]) * u end
  end
  return SEAM[#SEAM][1]
end
-- front surface z of the stone at height y (it tapers back toward the top)
function W.frontZ(y) return 1.72 - 0.5 * math.clamp(y / 14, 0, 1) end
function W.stone(par)
  local old = par:FindFirstChild("AuraStone"); if old then old:Destroy() end
  local S = K.model("AuraStone", par)
  local base = CF(K.O.stone)
  local tmp = Instance.new("Folder"); tmp.Name = "_tmp"; tmp.Parent = workspace
  local rng = Random.new(W.STONESEED or 17)
  -- a hewn, weathered monolith: a tall slab shaved by random planar cuts (a convex, faceted stone; no slivers)
  local slab = part(tmp, "Slab", V3(6.2, 15.6, 3.8), base * CF(0, 7.6, 0), GRAN, M.Slate)
  local cuts = {}
  local function cut(p, n)
    n = n.Unit
    local up = (math.abs(n.Y) > 0.8) and V3(0, 0, 1) or V3(0, 1, 0)
    local cf = CFrame.lookAt(p, p + n, up) * CF(0, 0, -15)   -- a 30-stud box whose back face sits on the plane through p (normal n)
    cuts[#cuts + 1] = part(tmp, "Cut", V3(40, 40, 30), base * cf, GRAN, M.Slate)
  end
  -- taper: the sides lean in, the back leans forward, the front leans back a little
  cut(V3(-2.85, 0, 0), V3(-1, 0.07, 0)); cut(V3(2.85, 0, 0), V3(1, 0.075, 0))
  cut(V3(0, 0, -1.72), V3(0, 0.035, -1)); cut(V3(0, 0, 1.72), V3(0, 0.036, 1))
  -- the crown: a lopsided, rounded-off top
  cut(V3(0, 13.9, 0), V3(0.05, 1, 0)); cut(V3(-1.2, 13.2, 0), V3(-0.8, 1, 0.05)); cut(V3(1.3, 13.5, 0), V3(0.55, 1, -0.05))
  cut(V3(0, 13.0, 1.0), V3(0.1, 0.9, 1)); cut(V3(0, 13.0, -1.0), V3(-0.1, 0.8, -1)); cut(V3(-1.7, 12.6, 0.6), V3(-0.8, 0.8, 0.6)); cut(V3(1.6, 12.4, -0.6), V3(0.8, 0.9, -0.5))
  -- chamfered vertical edges: long facets (nearly vertical planes) along the four edges, two per edge at different angles
  for sx = -1, 1, 2 do for sz = -1, 1, 2 do
    for k = 1, 2 do
      local y = 6
      local hwid, hdep = 2.85 - 0.07 * y, 1.72 - 0.035 * y
      local p = V3(sx * hwid, y, sz * hdep) - V3(sx, 0, sz) * rng:NextNumber(0.3, 0.55)
      local a = (k == 1) and rng:NextNumber(0.5, 0.9) or rng:NextNumber(1.3, 2.0)
      cut(p, V3(sx * a, rng:NextNumber(-0.03, 0.05), sz * 1))
    end
  end end
  -- chips: small tilted blocks bitten out of the edges and the crown (local, concave)
  for k = 1, 16 do
    local sx = (rng:NextNumber() < 0.5) and 1 or -1
    local sz = (rng:NextNumber() < 0.5) and 1 or -1
    local y = rng:NextNumber(0.6, 13.2)
    local hwid, hdep = 2.85 - 0.07 * y, 1.72 - 0.035 * y
    local c = V3(sx * hwid, y, sz * hdep * rng:NextNumber(0.2, 1.0))
    if not (sz > 0 and math.abs(y - W.STONE.hand.Y) < 1.6 and math.abs(c.X) < 1.4) then
      local cs = rng:NextNumber(0.7, 1.4)
      cuts[#cuts + 1] = part(tmp, "Chip", V3(cs, cs * rng:NextNumber(0.8, 1.6), cs), base * CF(c) * ANG(rad(rng:NextNumber(0, 90)), rad(rng:NextNumber(0, 90)), rad(rng:NextNumber(0, 90))), GRAN, M.Slate)
    end
  end
  -- shallow facets on the broad faces (worn, uneven front and back)
  for k = 1, 6 do
    local sz = (k % 2 == 0) and 1 or -1
    local y = rng:NextNumber(1, 12.5)
    local x = rng:NextNumber(-1.6, 1.6)
    if not (sz > 0) then
      cut(V3(x, y, sz * (1.72 - 0.036 * y - rng:NextNumber(0.04, 0.12))), V3(rng:NextNumber(-0.12, 0.12), rng:NextNumber(-0.05, 0.05), sz))
    end
  end
  local full = slab:SubtractAsync(cuts)
  full.Parent = tmp
  slab:Destroy(); for _, c in ipairs(cuts) do c:Destroy() end
  full.SmoothingAngle = 0
  -- find the front surface along the seam (raycast) so the hand and the vein sit on the rock
  full.CanQuery = true
  local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {full}
  local function surf(x, y)
    local o = base * V3(x, y, 6)
    local r = workspace:Raycast(o, base:VectorToWorldSpace(V3(0, 0, -12)), rp)
    if r then return base:PointToObjectSpace(r.Position).Z, base:VectorToObjectSpace(r.Normal) end
    return W.frontZ(y), V3(0, 0, 1)
  end
  W.surf = surf
  -- the worn handprint hollow (round palm, four fingers, thumb), pressed 0.22 into the front
  local hp = W.STONE.hand
  local hz = surf(hp.X, hp.Y)
  local cut = {}
  cut[#cut + 1] = part(tmp, "H", V3(1.05, 1.05, 0.44), base * CF(hp.X, hp.Y - 0.12, hz), GRAN, M.Granite, CYLT); cut[#cut].CFrame = base * CF(hp.X, hp.Y - 0.12, hz) * ANG(0, rad(90), 0)
  for _, f in ipairs({{-0.36, 0.55}, {-0.12, 0.66}, {0.12, 0.64}, {0.35, 0.5}}) do
    local fcf = base * CF(hp.X + f[1], hp.Y + 0.3 + f[2] / 2, hz) * ANG(0, 0, rad(-f[1] * 14))
    cut[#cut + 1] = part(tmp, "F", V3(0.21, f[2], 0.44), fcf, GRAN, M.Granite)
    cut[#cut + 1] = part(tmp, "Ft", V3(0.21, 0.21, 0.21), fcf * CF(0, f[2] / 2, 0), GRAN, M.Granite, Enum.PartType.Ball)
  end
  cut[#cut + 1] = part(tmp, "T", V3(0.22, 0.58, 0.44), base * CF(hp.X - 0.6, hp.Y - 0.05, hz) * ANG(0, 0, rad(52)), GRAN, M.Granite)
  local ok, holed = pcall(function() return full:SubtractAsync(cut) end)
  if ok and holed then holed.Parent = tmp; full:Destroy(); full = holed; full.CanQuery = true; rp.FilterDescendantsInstances = {full} end
  -- the left cutter: rotated boxes whose right faces follow the seam
  local cl = {}
  for i = 1, #SEAM - 1 do
    local a, b = SEAM[i], SEAM[i + 1]
    local pa, pb = V3(a[1], a[2], 0), V3(b[1], b[2], 0)
    local mid = (pa + pb) / 2; local d = pb - pa
    local ang = math.atan2(d.X, d.Y)
    local cf = base * CF(mid) * ANG(0, 0, -ang) * CF(-6, 0, 0)
    cl[#cl + 1] = part(tmp, "C", V3(12, d.Magnitude + 0.35, 8), cf, GRAN, M.Granite)
  end
  local cutL = cl[1]:UnionAsync({table.unpack(cl, 2)}); cutL.Parent = tmp
  -- vein and seam placement on the intact surface (before the split)
  local VEIN = {}
  for y = -0.2, 14.0, 0.3 do
    local x0, x1 = W.seamX(y), W.seamX(y + 0.3)
    local z0 = surf(x0, y); local z1, nrm = surf(x1, y + 0.3)
    VEIN[#VEIN + 1] = {V3(x0, y, z0), V3(x1, y + 0.3, z1), nrm, y}
  end
  local left = full:IntersectAsync({cutL})
  local right = full:SubtractAsync({cutL})
  for _, h in ipairs({{left, "HalfL"}, {right, "HalfR"}}) do
    local u = h[1]; u.Name = h[2]; u.UsePartColor = true; u.Color = GRAN; u.Material = W.STONEMAT or M.Slate; u.SmoothingAngle = 0
    u.Anchored = true; u.CanCollide = false; u.CanQuery = false; u.CanTouch = false; u.CastShadow = true
    u.Parent = S
  end
  tmp:Destroy()
  -- the crystal vein (milky quartz with small facets) from the handprint to the top; the hidden silver seam from the foot to the top
  local V = K.model("Vein", S)
  local SM = K.model("Seam", S)
  for i, v in ipairs(VEIN) do
    local pa, pb, nrm, y = v[1], v[2], v[3], v[4]
    local mid = (pa + pb) / 2
    local up = (nrm.Magnitude > 0.1) and nrm.Unit or V3(0, 0, 1)
    local cf = base * CFrame.lookAt(mid + up * 0.02, mid + up * 0.02 + (pb - pa), up)
    if y >= W.STONE.hand.Y + 0.5 then
      local w = 0.26 + 0.1 * sin(y * 2.3) + 0.05 * sin(y * 7.1)
      for _, sd in ipairs({-1, 1}) do
        local vv = part(V, sd < 0 and "VeinL" or "VeinR", V3(w / 2 + 0.01, 0.1, (pb - pa).Magnitude + 0.05), cf * CF(sd * w / 4, 0, 0), C(232, 234, 244), M.Glass)
        vv.Transparency = 0.18; vv.Reflectance = 0.08; vv.CastShadow = false; vv:SetAttribute("Y", y); vv:SetAttribute("I", i)
      end
      if i % 3 == 0 then
        local sd = (i % 2 == 0) and -1 or 1
        local q = part(V, sd < 0 and "VeinL" or "VeinR", V3(0.14, 0.14, 0.26), cf * CF(sd * w * 0.45, 0.04, 0) * ANG(rad(30), rad(45), rad(20)), C(240, 242, 250), M.Glass)
        q.Transparency = 0.1; q.Reflectance = 0.2; q.CastShadow = false; q:SetAttribute("Y", y); q:SetAttribute("I", i)
      end
    end
    local sl = part(SM, "SeamLine", V3(0.08, 0.12, (pb - pa).Magnitude + 0.04), cf * CF(0, 0.05, 0), C(236, 242, 255), M.Neon)
    sl.Transparency = 1; sl.CastShadow = false; sl:SetAttribute("Y", y)
  end
  -- glowing inner faces (seen when the halves lean apart)
  for _, side in ipairs({-1, 1}) do
    local G = K.model(side < 0 and "InnerL" or "InnerR", S)
    for y = -0.4, 14.4, 0.8 do
      local x0, x1 = W.seamX(y), W.seamX(y + 0.8)
      local d = 2 * W.frontZ(y + 0.4) - 0.4
      local pa, pb = V3(x0 - side * 0.06, y, 0), V3(x1 - side * 0.06, y + 0.8, 0)
      local mid = (pa + pb) / 2
      local cf = base * CFrame.lookAt(mid, mid + (pb - pa), V3(0, 0, 1))
      local g = part(G, "Glow", V3(0.05, d, (pb - pa).Magnitude + 0.05), cf, C(214, 224, 255), M.Neon)
      g.Transparency = 1; g.CastShadow = false
    end
  end
  local vl = part(S, "VeinLight", V3(0.2, 0.2, 0.2), base * CF(W.seamX(4), 4, W.frontZ(4) + 0.6), C(255, 255, 255)); vl.Transparency = 1
  K.plight(vl, C(255, 255, 255), 0, 10, false)
  local cl2 = part(S, "CrackLight", V3(0.2, 0.2, 0.2), base * CF(0, 6, 2.6), C(255, 255, 255)); cl2.Transparency = 1
  K.plight(cl2, C(220, 230, 255), 0, 16, false)
  local pw = part(S, "PalmWorn", V3(0.05, 0.95, 0.95), base * CF(hp.X, hp.Y - 0.12, hz - 0.2) * ANG(0, rad(90), 0), C(64, 62, 70), M.Slate, CYLT); pw.CastShadow = false
  S:SetAttribute("Built", true)
  return S
end

-- ===== the castle gate (north): two round towers, the gatehouse with its portcullis, the royal balcony, curtain walls =====
local function roundTower(par, name, c, r, h, o)
  o = o or {}
  local Tm = K.model(name, par)
  local n = 18
  local side = 2 * r * math.tan(pi / n) + 0.15
  for k = 0, n - 1 do
    local a = (k + 0.5) / n * 2 * pi
    local p = c + V3(sin(a) * (r - 0.6), h / 2, -cos(a) * (r - 0.6))
    local w = part(Tm, "Wall", V3(side, h, 1.2), CFrame.lookAt(p, p + V3(sin(a), 0, -cos(a))), WALL:Lerp(WALL2, (k % 3) * 0.3), M.Cobblestone)
  end
  part(Tm, "Core", V3(h, 2 * r - 2, 2 * r - 2), CF(c + V3(0, h / 2, 0)) * ANG(0, 0, rad(90)), WALL2, M.Cobblestone, CYLT)
  -- string courses, a battered plinth, arrow slits
  for _, y in ipairs({0.6, 14, 28}) do
    K.ring(Tm, "Course", CF(c + V3(0, y, 0)), r + 0.25, y < 1 and 1.4 or 0.6, C(168, 156, 136), M.Limestone, 36)
  end
  for _, y in ipairs({10, 21, 33}) do
    for _, a in ipairs(o.slits or {rad(150), rad(180), rad(210)}) do
      local p = c + V3(sin(a) * (r + 0.05), y, -cos(a) * (r + 0.05))
      part(Tm, "Slit", V3(0.55, 2.6, 0.3), CFrame.lookAt(p, p + V3(sin(a), 0, -cos(a))), C(30, 28, 30), M.SmoothPlastic)
    end
  end
  -- the crenellated top: corbels, a parapet ring, merlons
  local top = h
  for k = 0, 23 do
    local a = (k + 0.5) / 24 * 2 * pi
    local p = c + V3(sin(a) * (r + 0.5), top - 0.6, -cos(a) * (r + 0.5))
    part(Tm, "Corbel", V3(1.2, 1.2, 1.6), CFrame.lookAt(p, p + V3(sin(a), 0, -cos(a))), C(176, 164, 144), M.Limestone)
  end
  local nm = 16
  for k = 0, nm - 1 do
    local a = (k + 0.5) / nm * 2 * pi
    local p = c + V3(sin(a) * (r + 0.6), top + 1.2, -cos(a) * (r + 0.6))
    part(Tm, "Parapet", V3(2 * (r + 0.6) * math.tan(pi / nm) + 0.1, 2.4, 1.2), CFrame.lookAt(p, p + V3(sin(a), 0, -cos(a))), WALL, M.Cobblestone)
    if k % 2 == 0 then
      local q = c + V3(sin(a) * (r + 0.6), top + 3.3, -cos(a) * (r + 0.6))
      part(Tm, "Merlon", V3(2.4, 1.8, 1.2), CFrame.lookAt(q, q + V3(sin(a), 0, -cos(a))), WALL, M.Cobblestone)
    end
  end
  local floor = disc(Tm, "Roof", c + V3(0, top + 0.1, 0), 2 * r + 0.6, 0.4, C(150, 140, 126), M.Slate)
  return Tm
end
W.roundTower = roundTower
local function banner(par, cf, w, h, col, trim, o)
  -- a long hanging banner (top centre at cf), swallowtail foot, gold rod and trim; o.emblem = a sun/crown device
  o = o or {}
  local B = K.model("Banner", par)
  part(B, "Rod", V3(w + 0.8, 0.3, 0.3), cf * CF(0, 0, 0) * ANG(0, 0, 0), GOLD, M.Metal)
  for _, sx in ipairs({-1, 1}) do ball(B, "Knob", 0.5, (cf * CF(sx * (w / 2 + 0.45), 0, 0)).Position, GOLD, M.Metal) end
  local cloth = part(B, "Cloth", V3(w, h, 0.1), cf * CF(0, -h / 2 - 0.15, 0.05), col, M.Fabric)
  cloth.CastShadow = true; cloth:SetAttribute("BannerCloth", true)
  for _, sx in ipairs({-1, 1}) do
    wedge(B, "Tail", V3(0.1, w * 0.42, w / 2), cf * CF(sx * w / 4, -h - 0.15 - w * 0.21, 0.05) * ANG(0, rad(90 * sx), 0) * ANG(rad(180), 0, 0), col, M.Fabric)
  end
  if trim then
    part(B, "TrimL", V3(w * 0.08, h, 0.12), cf * CF(-w * 0.42, -h / 2 - 0.15, 0.07), trim, M.Fabric)
    part(B, "TrimR", V3(w * 0.08, h, 0.12), cf * CF(w * 0.42, -h / 2 - 0.15, 0.07), trim, M.Fabric)
  end
  if o.emblem then
    local e = cf * CF(0, -h * 0.42, 0.12)
    disc(B, "Sun", e.Position, w * 0.42, 0.06, o.emblem, M.Fabric).CFrame = e * ANG(0, rad(90), 0)
    for k = 0, 7 do
      local a = k / 8 * 2 * pi
      part(B, "Ray", V3(w * 0.06, w * 0.18, 0.06), e * CF(cos(a) * w * 0.3, sin(a) * w * 0.3, 0) * ANG(0, 0, a - pi / 2), o.emblem, M.Fabric)
    end
  end
  return B
end
W.banner = banner
W.GATE = {towerR = 9, towerH = 44, towerX = 19, z = -88}
function W.gate(par)
  local old = par:FindFirstChild("Gate"); if old then old:Destroy() end
  local G = K.model("Gate", par)
  local g = W.GATE
  local cW = O + V3(-g.towerX, 0, g.z); local cE = O + V3(g.towerX, 0, g.z)
  roundTower(G, "TowerW", cW, g.towerR, g.towerH, {slits = {rad(120), rad(160), rad(200)}})
  roundTower(G, "TowerE", cE, g.towerR, g.towerH, {slits = {rad(160), rad(200), rad(240)}})
  -- the gatehouse between the towers: 22 wide, 34 tall, 10 deep, a round-headed arch 12 wide x 19 tall
  local GH = K.model("Gatehouse", G)
  local zf = g.z + 4      -- front face z (south)
  local hw = 11
  local fz = O.Z + zf
  local function blk(name, x0, x1, y0, y1, z0, z1, col, mat) return part(GH, name, V3(x1 - x0, y1 - y0, z1 - z0), CF(O.X + (x0 + x1) / 2, (y0 + y1) / 2, O.Z + (z0 + z1) / 2), col or WALL, mat or M.Cobblestone) end
  blk("Pier", -hw, -6, 0, 34, zf - 9, zf)
  blk("Pier", 6, hw, 0, 34, zf - 9, zf)
  blk("Over", -6, 6, 19.5, 34, zf - 9, zf)
  -- the arch head (voussoirs) and the dark passage
  for k = 0, 10 do
    local a = pi * k / 10
    local p = V3(O.X + cos(a) * 6.4, 13.5 + sin(a) * 6.4, fz + 0.25)
    part(GH, "Voussoir", V3(1.0, 2.4, 1.4), CFrame.lookAt(p, p + V3(0, 0, 1)) * ANG(0, 0, a - pi / 2), C(214, 202, 180), M.Limestone)
  end
  for k = 0, 8 do
    local a = pi * (k + 0.5) / 9
    local p = V3(O.X + cos(a) * 3.2, 13.5 + sin(a) * 3.2, fz - 0.6)
    part(GH, "ArchFill", V3(6.4 / 9 * pi * 0.9, 6.6, 1.0), CF(p) * ANG(0, 0, a - pi / 2), WALL, M.Cobblestone)
  end
  part(GH, "Passage", V3(12, 19.5, 0.4), CF(O.X, 9.75, fz - 8.6), C(24, 22, 24), M.SmoothPlastic)
  for _, sx in ipairs({-1, 1}) do part(GH, "PassageWall", V3(0.4, 19.5, 8.6), CF(O.X + sx * 6, 9.75, fz - 4.3), C(120, 112, 100), M.Cobblestone) end
  part(GH, "PassageRoof", V3(12, 0.4, 8.6), CF(O.X, 19.6, fz - 4.3), C(90, 84, 76), M.Cobblestone)
  part(GH, "PassageFloor", V3(12, 0.3, 9), CF(O.X, 0.05, fz - 4.3), C(130, 122, 110), M.Cobblestone)
  -- the portcullis, half raised (an iron grid with spiked feet)
  local PC = K.model("Portcullis", GH)
  local py = 8.5
  for k = -5, 5 do part(PC, "Bar", V3(0.32, 13, 0.32), CF(O.X + k * 1.05, py + 6.5, fz - 1.4), C(52, 50, 54), M.Metal) end
  for k = 0, 6 do part(PC, "Rail", V3(11.6, 0.3, 0.36), CF(O.X, py + 0.8 + k * 1.9, fz - 1.4), C(52, 50, 54), M.Metal) end
  for k = -5, 5 do wedge(PC, "Spike", V3(0.32, 0.7, 0.32), CF(O.X + k * 1.05, py - 0.35, fz - 1.4) * ANG(rad(180), 0, 0), C(60, 58, 62), M.Metal) end
  -- crenellated top of the gatehouse
  for k = -5, 5 do part(GH, k % 2 == 0 and "Merlon" or "Parapet", V3(1.95, k % 2 == 0 and 3.2 or 1.6, 1.2), CF(O.X + k * 2, 34 + (k % 2 == 0 and 1.6 or 0.8), fz - 0.6), WALL, M.Cobblestone) end
  part(GH, "String", V3(22.4, 0.6, 0.5), CF(O.X, 32.2, fz + 0.1), C(168, 156, 136), M.Limestone)
  -- the royal crest over the arch (gold sun on a blue shield)
  local cr = CF(O.X, 29, fz + 0.15)
  part(GH, "Shield", V3(3.6, 4.2, 0.3), cr, C(40, 70, 160), M.SmoothPlastic)
  wedge(GH, "ShieldTip", V3(0.3, 1.4, 3.6), cr * CF(0, -2.8, 0) * ANG(0, rad(90), 0) * ANG(0, 0, rad(180)), C(40, 70, 160), M.SmoothPlastic)
  disc(GH, "CrestSun", (cr * CF(0, 0.2, 0.2)).Position, 2.0, 0.12, GOLD, M.Foil).CFrame = cr * CF(0, 0.2, 0.2) * ANG(0, rad(90), 0)
  -- the royal balcony over the arch: a stone platform on corbels, a balustrade, a purple canopy on gold poles, the king's chair
  local B = K.model("Balcony", G)
  local by = 21.5
  part(B, "Floor", V3(18, 1.0, 7), CF(O.X, by, fz + 3.0), C(200, 188, 166), M.Limestone)
  for k = -3, 3 do wedge(B, "Corbel", V3(1.4, 2.6, 6), CF(O.X + k * 2.6, by - 1.8, fz + 3.0) * ANG(0, rad(180), 0) * ANG(rad(180), 0, 0), C(186, 174, 152), M.Limestone) end
  part(B, "Rail", V3(18.4, 0.5, 0.8), CF(O.X, by + 3.2, fz + 6.3), C(214, 204, 184), M.Limestone)
  for k = -8, 8 do part(B, "Baluster", V3(0.5, 2.6, 0.5), CF(O.X + k * 1.07, by + 1.8, fz + 6.3), C(226, 216, 196), M.Limestone, nil) end
  for _, sx in ipairs({-1, 1}) do part(B, "RailSide", V3(0.8, 3.4, 7), CF(O.X + sx * 9, by + 1.7, fz + 3.0), C(214, 204, 184), M.Limestone) end
  -- the hanging royal drape over the balustrade (purple, gold fringe, the sun device)
  part(B, "Drape", V3(10, 4.6, 0.12), CF(O.X, by + 0.9, fz + 6.8), PURPLE, M.Fabric)
  part(B, "DrapeFringe", V3(10, 0.35, 0.16), CF(O.X, by - 1.45, fz + 6.82), GOLD, M.Fabric)
  disc(B, "DrapeSun", V3(O.X, by + 1.0, fz + 6.9), 1.9, 0.08, GOLD, M.Fabric).CFrame = CF(O.X, by + 1.0, fz + 6.9) * ANG(0, rad(90), 0)
  -- canopy: four gold poles, a purple cloth roof with a scalloped valance
  for _, sx in ipairs({-1, 1}) do for _, zz in ipairs({0.6, 5.8}) do
    part(B, "Pole", V3(0.35, 8.4, 0.35), CF(O.X + sx * 7.6, by + 4.7, fz + zz), GOLD, M.Metal)
    ball(B, "Finial", 0.7, V3(O.X + sx * 7.6, by + 9.1, fz + zz), GOLD, M.Metal)
  end end
  part(B, "CanopyRoof", V3(16.4, 0.3, 6.6), CF(O.X, by + 8.7, fz + 3.2) * ANG(rad(-6), 0, 0), PURPLE, M.Fabric)
  for k = -7, 7 do
    local p = CF(O.X + k * 1.1, by + 8.05, fz + 6.5)
    part(B, "Valance", V3(1.06, 1.1, 0.1), p, (k % 2 == 0) and PURPLE2 or PURPLE, M.Fabric)
    ball(B, "Scallop", 0.5, (p * CF(0, -0.6, 0)).Position, GOLD, M.Fabric)
  end
  -- the king's chair (bank throne if present)
  local th = W.prop("Throne", B, V3(O.X, by + 0.5, fz + 1.6), 0, 0.62)
  if not th then
    part(B, "ChairSeat", V3(3, 0.6, 2.6), CF(O.X, by + 2.0, fz + 1.8), C(150, 40, 60), M.Fabric)
    part(B, "ChairBack", V3(3.2, 5.4, 0.5), CF(O.X, by + 3.6, fz + 0.5), GOLD, M.Foil)
  end
  -- royal banners down the tower fronts
  for i, cc in ipairs({cW, cE}) do
    local a = rad(180)
    local p = cc + V3(0, 38.5, g.towerR + 0.45)
    banner(G, CF(p), 5.2, 17, PURPLE, GOLD, {emblem = GOLD})
  end
  -- curtain walls out to the house ring (walkway, crenellations)
  for _, sx in ipairs({-1, 1}) do
    local x0, x1 = sx * (g.towerX + 6), sx * 66
    local cx = (x0 + x1) / 2; local len = math.abs(x1 - x0)
    part(G, "Curtain", V3(len, 28, 7), CF(O.X + cx, 14, O.Z + g.z - 1), WALL, M.Cobblestone)
    part(G, "CurtainCourse", V3(len, 0.6, 7.4), CF(O.X + cx, 26.6, O.Z + g.z - 1), C(168, 156, 136), M.Limestone)
    local n = math.floor(len / 2.6)
    for k = 0, n - 1 do
      local x = math.min(x0, x1) + (k + 0.5) * len / n
      if k % 2 == 0 then part(G, "Merlon", V3(len / n - 0.1, 2.6, 1.2), CF(O.X + x, 29.3, O.Z + g.z + 2.0), WALL, M.Cobblestone) end
    end
    part(G, "Parapet", V3(len, 1.4, 1.2), CF(O.X + cx, 28.7, O.Z + g.z + 2.0), WALL, M.Cobblestone)
  end
  -- the castle keep behind the gate (skyline): the bank keep, moved in close behind the wall
  return G
end

-- ===== props from the bank =====
function W.prop(name, par, pos, yaw, scale)
  local src = BANK and BANK.Props:FindFirstChild(name); if not src then return nil end
  local m = src:Clone()
  if scale and scale ~= 1 then m:ScaleTo(m:GetScale() * scale) end
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false end end
  local cf, sz = m:GetBoundingBox()
  local off = m:GetPivot().Position - cf.Position
  m:PivotTo(CF(pos + V3(0, sz.Y / 2, 0)) * ANG(0, rad(yaw or 0), 0) * CF(off))
  m.Parent = par
  return m
end

-- ===== a half-timbered house: stone ground floor, jettied plaster-and-timber upper floors, painted shutters, flower boxes, clay tile roof =====
-- cf0 = ground centre of the front wall, the front faces +Z of cf0. o = {floors, gable = "front"|"side", seed}
function W.thouse(par, cf0, w, d, o)
  o = o or {}
  local rng = Random.new(o.seed or 1)
  local m = K.model("THouse", par)
  local floors = o.floors or rng:NextInteger(2, 3)
  local plaster = W.PLASTER[rng:NextInteger(1, #W.PLASTER)]
  local shut = W.SHUT[rng:NextInteger(1, #W.SHUT)]
  local roofC = W.ROOF[rng:NextInteger(1, #W.ROOF)]
  local stone = C(196, 182, 156):Lerp(C(176, 166, 150), rng:NextNumber())
  local G0 = 8
  local function P(name, size, lcf, col, mat, shape) return part(m, name, size, cf0 * lcf, col, mat, shape) end
  -- ground floor (stone) with a plinth
  P("Ground", V3(w, G0, d), CF(0, G0 / 2, -d / 2), stone, M.Cobblestone)
  P("Plinth", V3(w + 0.3, 1.0, d + 0.3), CF(0, 0.5, -d / 2), C(150, 142, 130), M.Slate)
  -- ground-floor frontage: a door, and a shop window or a second door
  local doorX = (rng:NextNumber() < 0.5 and -1 or 1) * w * 0.25
  P("DoorFrame", V3(3.8, 6.6, 0.5), CF(doorX, 3.3, 0.1), C(120, 92, 64), M.Wood)
  local dr = P("Door", V3(3.0, 6.0, 0.3), CF(doorX, 3.0, 0.3), shut:Lerp(C(90, 60, 40), 0.45), M.WoodPlanks)
  for _, y in ipairs({1.4, 4.6}) do P("Hinge", V3(2.2, 0.18, 0.1), CF(doorX - 0.3, y, 0.48), C(40, 38, 40), M.Metal) end
  P("Step", V3(4.2, 0.4, 1.4), CF(doorX, 0.2, 0.7), C(170, 160, 146), M.Slate)
  local shopX = -doorX
  if w >= 13 then
    P("ShopFrame", V3(5.4, 4.0, 0.5), CF(shopX, 4.0, 0.1), TIMBER, M.Wood)
    local gl = P("ShopGlass", V3(4.8, 3.4, 0.2), CF(shopX, 4.0, 0.3), C(60, 70, 90), M.Glass); gl.Reflectance = 0.12
    for k = -1, 1 do P("Mullion", V3(0.14, 3.4, 0.12), CF(shopX + k * 1.6, 4.0, 0.42), TIMBER, M.Wood) end
    P("ShopSill", V3(5.8, 0.4, 1.0), CF(shopX, 1.9, 0.5), C(170, 160, 146), M.Slate)
    -- a striped awning
    local ac = W.SHUT[rng:NextInteger(1, #W.SHUT)]
    for i = 0, 5 do wedge(m, "Awning", V3(1.0, 1.4, 2.6), cf0 * CF(shopX - 2.5 + i * 1.0, 6.9, 1.3) * ANG(0, pi, 0), (i % 2 == 0) and ac or C(250, 248, 240), M.Fabric) end
  end
  -- upper floors: jettied, plaster with a dark timber frame
  local y = G0
  local front = 0
  for f = 1, floors do
    front = front + (f == 1 and 0.9 or 0.6)
    local h = 7
    local body = P("Upper", V3(w + (f == 1 and 0.4 or 0.6), h, d + front), CF(0, y + h / 2, -d / 2 + front / 2), plaster, M.Plaster)
    -- the jetty beam and joist ends
    P("Jetty", V3(w + 0.8, 0.6, 0.7), CF(0, y + 0.3, front + 0.05), TIMBER, M.Wood)
    for k = 0, math.floor(w / 1.4) do P("Joist", V3(0.45, 0.45, 0.6), CF(-w / 2 + 0.4 + k * 1.4, y - 0.2, front - 0.25), TIMBER, M.Wood) end
    -- frame: rails and studs on the front
    local zf = front + 0.08
    P("RailTop", V3(w + 0.6, 0.5, 0.3), CF(0, y + h - 0.25, zf), TIMBER, M.Wood)
    P("RailMid", V3(w + 0.6, 0.4, 0.3), CF(0, y + 2.2, zf), TIMBER, M.Wood)
    local bays = math.max(3, math.floor(w / 3.0))
    local bw = (w + 0.4) / bays
    for b = 0, bays do P("Stud", V3(0.45, h, 0.3), CF(-w / 2 - 0.2 + b * bw, y + h / 2, zf), TIMBER, M.Wood) end
    for b = 0, bays - 1 do
      local cx = -w / 2 - 0.2 + (b + 0.5) * bw
      local win = (b % 2 == 1) or (bays == 3 and b == 1) or (rng:NextNumber() < 0.25)
      if win then
        -- a leaded window with open painted shutters and a flower box
        local wy = y + 4.3
        local gl = P("Glass", V3(bw * 0.62, 2.6, 0.2), CF(cx, wy, zf + 0.02), C(70, 84, 108), M.Glass); gl.Reflectance = 0.2
        P("Lead", V3(0.1, 2.6, 0.06), CF(cx, wy, zf + 0.14), C(40, 40, 44), M.Metal)
        P("Lead", V3(bw * 0.62, 0.1, 0.06), CF(cx, wy, zf + 0.14), C(40, 40, 44), M.Metal)
        P("WinFrame", V3(bw * 0.7, 0.3, 0.4), CF(cx, wy + 1.4, zf + 0.1), TIMBER, M.Wood)
        for _, sx in ipairs({-1, 1}) do
          local s = P("Shutter", V3(bw * 0.34, 2.8, 0.18), CF(cx + sx * bw * 0.5, wy, zf + 0.35) * ANG(0, sx * rad(-24), 0), shut, M.WoodPlanks)
          P("ShutterBar", V3(bw * 0.3, 0.16, 0.06), CF(cx + sx * bw * 0.5, wy + 0.7, zf + 0.46) * ANG(0, sx * rad(-24), 0), shut:Lerp(C(255, 255, 255), 0.4), M.Wood)
        end
        P("FlowerBox", V3(bw * 0.78, 0.6, 0.8), CF(cx, wy - 1.75, zf + 0.45), C(130, 84, 54), M.Wood)
        for k = -2, 2 do
          local fc = W.FLOWERS[(k + b + (o.seed or 0)) % #W.FLOWERS + 1]
          ball(m, "Bloom", 0.55, (cf0 * CF(cx + k * bw * 0.15, wy - 1.25 + (k % 2) * 0.12, zf + 0.5)).Position, fc, M.SmoothPlastic)
        end
        for k = -1, 1 do ball(m, "Leaf", 0.5, (cf0 * CF(cx + k * bw * 0.22, wy - 1.35, zf + 0.7)).Position, C(64, 140, 60), M.LeafyGrass) end
      else
        -- a St Andrew's cross brace below, plain plaster above
        local bl = math.sqrt(bw * bw + 2.0 * 2.0)
        local ang = math.atan2(2.0, bw)
        P("Brace", V3(bl, 0.32, 0.26), CF(cx, y + 1.1, zf) * ANG(0, 0, ang), TIMBER, M.Wood)
        P("Brace", V3(bl, 0.32, 0.26), CF(cx, y + 1.1, zf) * ANG(0, 0, -ang), TIMBER, M.Wood)
        P("Brace", V3(0.3, h - 2.7, 0.26), CF(cx, y + 2.4 + (h - 2.7) / 2, zf) * ANG(0, 0, rad(18) * (b % 2 == 0 and 1 or -1)), TIMBER, M.Wood)
      end
    end
    y = y + h
  end
  -- the roof
  local H = y
  local gable = o.gable or (rng:NextNumber() < 0.55 and "front" or "side")
  local ov = 0.9
  local dd = d + front
  local zc = -d / 2 + front / 2
  if gable == "front" then
    local pitch = rad(rng:NextNumber(48, 56))
    local half = w / 2 + 0.5
    local rh = math.tan(pitch) * half
    local sl = half / cos(pitch) + ov
    for _, sx in ipairs({-1, 1}) do
      local r = P("Roof", V3(sl, 0.7, dd + 2 * ov), CF(sx * (half / 2 + ov * cos(pitch) / 2 - 0.05), H + rh / 2 - ov * sin(pitch) / 2 + 0.35, zc) * ANG(0, 0, -sx * pitch), roofC, M.ClayRoofTiles)
    end
    -- the front gable: plaster with timbers
    for _, sz in ipairs({1, -1}) do
      local gz = (sz > 0) and (front + 0.02) or (-d - 0.02)
      for _, sx in ipairs({-1, 1}) do
        wedge(m, "Gable", V3(0.4, rh, half), cf0 * CF(sx * half / 2, H + rh / 2, gz - 0.2 * sz) * ANG(0, sx > 0 and -pi / 2 or pi / 2, 0), plaster, M.Plaster)
      end
    end
    P("KingPost", V3(0.45, rh, 0.3), CF(0, H + rh / 2, front + 0.1), TIMBER, M.Wood)
    P("Collar", V3(half * 1.1, 0.4, 0.3), CF(0, H + rh * 0.42, front + 0.1), TIMBER, M.Wood)
    -- a little gable window
    local gw = P("GableGlass", V3(1.6, 1.8, 0.2), CF(0, H + rh * 0.22 + 0.4, front + 0.1), C(70, 84, 108), M.Glass); gw.Reflectance = 0.2
    for _, sx in ipairs({-1, 1}) do P("Barge", V3(sl, 0.5, 0.5), CF(sx * (half / 2 + ov * cos(pitch) / 2), H + rh / 2 - ov * sin(pitch) / 2 + 0.7, front + ov + 0.05) * ANG(0, 0, -sx * pitch), C(240, 236, 226), M.Wood) end
    P("Ridge", V3(0.9, 0.9, dd + 2 * ov), CF(0, H + rh + 0.25, zc), roofC:Lerp(C(0, 0, 0), 0.25), M.ClayRoofTiles)
    m:SetAttribute("Top", (cf0 * CF(0, H + rh + 0.6, front)).Position)
  else
    local pitch = rad(rng:NextNumber(44, 52))
    local half = dd / 2 + 0.3
    local rh = math.tan(pitch) * half
    local sl = half / cos(pitch) + ov
    for _, sz in ipairs({-1, 1}) do
      P("Roof", V3(w + 2 * ov, 0.7, sl), CF(0, H + rh / 2 - ov * sin(pitch) / 2 + 0.35, zc + sz * (half / 2 + ov * cos(pitch) / 2 - 0.05)) * ANG(sz * pitch, 0, 0), roofC, M.ClayRoofTiles)
    end
    for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
      wedge(m, "Gable", V3(0.4, rh, half), cf0 * CF(sx * (w / 2 + 0.1), H + rh / 2, zc + sz * half / 2) * ANG(0, sz > 0 and pi or 0, 0), plaster, M.Plaster)
    end end
    P("Ridge", V3(w + 2 * ov + 0.2, 0.9, 0.9), CF(0, H + rh + 0.25, zc), roofC:Lerp(C(0, 0, 0), 0.25), M.ClayRoofTiles)
    -- a dormer on the front slope
    local dz = front - 1.2
    P("Dormer", V3(3.2, 3.0, 3.0), CF(0, H + 1.4, dz), plaster, M.Plaster)
    local dg = P("DormerGlass", V3(2.0, 1.8, 0.2), CF(0, H + 1.4, dz + 1.52), C(70, 84, 108), M.Glass); dg.Reflectance = 0.2
    for _, sx in ipairs({-1, 1}) do P("DormerRoof", V3(2.4, 0.4, 3.6), CF(sx * 0.95, H + 3.3, dz) * ANG(0, 0, -sx * rad(38)), roofC, M.ClayRoofTiles) end
    m:SetAttribute("Top", (cf0 * CF(0, H + rh + 0.6, zc)).Position)
  end
  -- a brick chimney
  local chx = (rng:NextNumber() < 0.5 and -1 or 1) * w * 0.3
  P("Chimney", V3(1.8, 7, 1.8), CF(chx, H + 4, -d * 0.55), C(150, 96, 76), M.Brick)
  P("ChimneyCap", V3(2.2, 0.4, 2.2), CF(chx, H + 7.6, -d * 0.55), C(120, 110, 100), M.Slate)
  -- sometimes a hanging shop sign on an iron bracket
  if o.sign or rng:NextNumber() < 0.35 then
    local sx = (doorX > 0) and (w / 2 - 0.6) or (-w / 2 + 0.6)
    P("SignArm", V3(0.18, 0.18, 2.6), CF(sx, 9.2, 1.3), C(40, 38, 40), M.Metal)
    local sg = P("Sign", V3(0.18, 1.6, 2.0), CF(sx, 8.1, 1.9), W.SHUT[rng:NextInteger(1, #W.SHUT)], M.WoodPlanks)
    P("SignRim", V3(0.22, 1.8, 2.2), CF(sx, 8.1, 1.9), GOLD, M.Wood).Transparency = 0
    sg.CFrame = sg.CFrame * CF(0.03, 0, 0)
  end
  return m
end

-- ===== the house ring round the square (fronts on radius 69); gaps: the gate (north), lanes east / south / west, the stable (south-west) =====
W.RH = 69.5
function W.houses(par)
  local old = par:FindFirstChild("Houses"); if old then old:Destroy() end
  local Hs = K.model("Houses", par)
  local rng = Random.new(123)
  local gaps = {{-32, 32}, {84, 96}, {173, 187}, {222, 242}, {264, 276}}   -- degrees: gate, east lane, south lane, stable, west lane
  local function inGap(a0, a1) for _, g in ipairs(gaps) do if a1 > g[1] and a0 < g[2] then return g end end end
  local a = 34
  local i = 0
  while a < 330 do
    local w = rng:NextNumber(13, 18)
    local da = math.deg(w / W.RH)
    local g = inGap(a, a + da)
    if g then a = g[2] + 0.6
    else
      local th = rad(a + da / 2)
      local p = O + dir(th) * W.RH
      local cf = CFrame.lookAt(p, p + dir(th))
      i += 1
      W.thouse(Hs, cf, w - 0.2, 12 + rng:NextNumber(0, 3), {seed = 500 + i * 13, floors = (i % 3 == 0) and 3 or 2})
      a = a + da
      task.wait()
    end
  end
  -- the second row behind (simpler, taller roofs for the high shots)
  local n2 = 0
  local b = 30
  while b < 330 do
    local w = rng:NextNumber(16, 22)
    local da = math.deg(w / 96)
    if not (b > 330 or b + da > 340) and not (b + da > -30 and b < 30) then
      local th = rad(b + da / 2)
      local p = O + dir(th) * 96
      W.thouse(Hs, CFrame.lookAt(p, p + dir(th)), w, 14, {seed = 900 + n2 * 7, floors = rng:NextInteger(2, 3), gable = (n2 % 2 == 0) and "side" or "front"})
      n2 += 1
    end
    b = b + da + rng:NextNumber(1, 4)
    if n2 % 3 == 0 then task.wait() end
  end
  return "houses " .. i .. " + " .. n2
end

-- ===== the stable (south-west corner): timber barn, open half-door, hay cart, hay bales, one horse looking out =====
function W.stable(par)
  local old = par:FindFirstChild("Stable"); if old then old:Destroy() end
  local S = K.model("Stable", par)
  local th = rad(232)
  local p = O + dir(th) * (W.RH + 1)
  local cf0 = CFrame.lookAt(p, p + dir(th))       -- +Z faces the square
  local w, d, h = 20, 16, 10
  local wood, wood2 = C(126, 84, 52), C(104, 68, 42)
  local function P(name, size, lcf, col, mat, shape) return part(S, name, size, cf0 * lcf, col, mat, shape) end
  P("Back", V3(w, h, 0.6), CF(0, h / 2, -d), wood2, M.WoodPlanks)
  for _, sx in ipairs({-1, 1}) do P("Side", V3(0.6, h, d), CF(sx * w / 2, h / 2, -d / 2), wood2, M.WoodPlanks) end
  -- the front: plank wall with a big Dutch door (lower half shut, upper open) and a window
  P("FrontL", V3(w / 2 - 3, h, 0.6), CF(-w / 4 - 1.5, h / 2, 0), wood, M.WoodPlanks)
  P("FrontR", V3(w / 2 - 3, h, 0.6), CF(w / 4 + 1.5, h / 2, 0), wood, M.WoodPlanks)
  P("Lintel", V3(6, h - 7.2, 0.6), CF(0, 7.2 + (h - 7.2) / 2, 0), wood, M.WoodPlanks)
  P("DoorLow", V3(6, 3.4, 0.4), CF(0, 1.7, 0.05), C(150, 96, 56), M.WoodPlanks)
  P("DoorBrace", V3(6.4, 0.4, 0.2), CF(0, 1.7, 0.3) * ANG(0, 0, rad(28)), C(110, 70, 40), M.Wood)
  P("DoorUpper", V3(0.4, 3.6, 6), CF(-3.2, 5.3, 3.0), C(150, 96, 56), M.WoodPlanks)       -- swung open against the wall
  for _, sx in ipairs({-1, 1}) do P("Post", V3(0.9, h + 1.5, 0.9), CF(sx * (w / 2 + 0.2), (h + 1.5) / 2, 0.4), C(90, 60, 38), M.Wood) end
  P("Inside", V3(6, 7, 0.3), CF(0, 3.5, -3.5), C(40, 30, 22), M.SmoothPlastic)
  P("InsideFloor", V3(6, 0.3, 4), CF(0, 0.15, -1.8), C(190, 160, 90), M.Fabric)
  -- deep eaves (the hero starts in their shade): a thatched roof
  local pitch = rad(40)
  local half = d / 2 + 2.5
  local rh = math.tan(pitch) * half
  local sl = half / cos(pitch) + 1
  for _, sz in ipairs({-1, 1}) do
    local r = P("Thatch", V3(w + 3, 1.4, sl + 1.5), CF(0, h + rh / 2 - 0.2, -d / 2 + sz * (half / 2 + 0.6)) * ANG(sz * pitch, 0, 0), C(196, 160, 92), M.Fabric)
    tex(r, "thatch", 6, C(255, 240, 210), {Enum.NormalId.Top})
  end
  for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do wedge(S, "Gable", V3(0.6, rh, half), cf0 * CF(sx * w / 2, h + rh / 2, -d / 2 + sz * half / 2) * ANG(0, sz > 0 and pi or 0, 0), wood2, M.WoodPlanks) end end
  P("HayLoft", V3(3.4, 3, 0.4), CF(0, h + 2.0, 1.5), C(40, 30, 22), M.SmoothPlastic)
  P("LoftHay", V3(3.2, 1.2, 1.2), CF(0, h + 0.9, 1.8), C(220, 186, 96), M.Fabric)
  P("Beam", V3(0.6, 0.6, 5), CF(0, h + 3.8, 2.6), C(90, 60, 38), M.Wood)
  P("Pulley", V3(0.4, 0.7, 0.7), CF(0, h + 3.3, 4.8), C(60, 56, 54), M.Metal, CYLT)
  -- props: the hay cart, bales, a pitchfork, a water trough
  W.prop("HayWagon", S, (cf0 * CF(7.5, 0, 5)).Position, math.deg(th) + 110, 0.8)
  W.prop("HayBales", S, (cf0 * CF(-7, 0, 3.5)).Position, math.deg(th) + 20, 0.9)
  P("Trough", V3(5, 1.4, 1.6), CF(-6.5, 0.7, 7.5), C(110, 74, 46), M.WoodPlanks)
  P("TroughWater", V3(4.6, 0.1, 1.2), CF(-6.5, 1.3, 7.5), C(120, 170, 190), M.Glass).Transparency = 0.2
  for k = 1, 9 do
    local q = cf0 * CF(k * 0.9 - 4, 0.08, 2.4 + (k % 3) * 0.7)
    part(S, "Straw", V3(1.6, 0.08, 0.12), q * ANG(0, rad(k * 41), 0), C(226, 196, 110), M.Fabric)
  end
  S:SetAttribute("Door", (cf0 * CF(0, 0, 0.8)).Position)
  S:SetAttribute("Facing", dir(th))
  return S
end

-- ===== the aura-reader's lectern (east edge of the dais): carved oak lectern, an ink pot, a quill rest =====
function W.lectern(par)
  local old = par:FindFirstChild("Lectern"); if old then old:Destroy() end
  local Lm = K.model("Lectern", par)
  local p = K.O.lectern
  local cf0 = CFrame.lookAt(p, V3(O.X, 0, O.Z + 3))     -- the reader faces the stone; her back to the east houses
  local oak, oak2 = C(110, 70, 42), C(86, 54, 32)
  local function P(name, size, lcf, col, mat, shape) return part(Lm, name, size, cf0 * lcf, col, mat, shape) end
  P("Foot", V3(2.6, 0.5, 2.0), CF(0, 0.25, 0), oak2, M.Wood)
  P("Post", V3(0.9, 3.4, 0.9), CF(0, 2.2, 0), oak, M.Wood)
  for k = 0, 3 do P("Rib", V3(0.3, 2.8, 0.3), CF(0, 2.1, 0) * ANG(0, rad(k * 90 + 45), 0) * CF(0, 0, -0.55), oak2, M.Wood) end
  P("Desk", V3(3.0, 0.3, 2.3), CF(0, 4.3, 0.1) * ANG(rad(24), 0, 0), oak, M.Wood)
  P("Lip", V3(3.0, 0.35, 0.18), CF(0, 4.0, -0.95) * ANG(rad(24), 0, 0), oak2, M.Wood)
  -- ink pot and quill rest on a side shelf
  P("Shelf", V3(0.9, 0.2, 0.9), CF(1.7, 3.8, 0.2), oak, M.Wood)
  ball(Lm, "InkPot", 0.55, (cf0 * CF(1.7, 4.15, 0.2)).Position, C(30, 30, 44), M.Glass)
  P("InkNeck", V3(0.22, 0.2, 0.22), CF(1.7, 4.45, 0.2), C(30, 30, 44), M.Glass)
  Lm:SetAttribute("Desk", (cf0 * CF(0, 4.55, 0.1)).Position)
  Lm:SetAttribute("Face", cf0.LookVector)
  return Lm
end

-- ===== banner lines: ropes from the gate towers to the house roofs, long swallowtail banners in six colours; pennant bunting round the ring =====
local function rope(par, a, b, sag, name)
  local n = math.max(6, math.floor((a - b).Magnitude / 3))
  local pts = {}
  for i = 0, n do local u = i / n; pts[i + 1] = a:Lerp(b, u) - V3(0, sag * 4 * u * (1 - u), 0) end
  for i = 1, n do
    local p0, p1 = pts[i], pts[i + 1]
    local ln = part(par, name or "Rope", V3(0.16, 0.16, (p1 - p0).Magnitude + 0.05), CFrame.lookAt((p0 + p1) / 2, p1), C(236, 226, 200), M.Fabric); ln.CastShadow = false
  end
  return function(u) return a:Lerp(b, u) - V3(0, sag * 4 * u * (1 - u), 0) end
end
W.rope = rope
function W.bunting(par, a, b, o)
  o = o or {}
  local f = rope(par, a, b, o.sag or ((a - b).Magnitude * 0.06), "BuntLine")
  local n = math.max(4, math.floor((a - b).Magnitude / (o.gap or 2.4)))
  for i = 1, n do
    local u0, u1 = (i - 1) / n, i / n
    local p0, p1 = f(u0), f(u1); local d = p1 - p0
    local mid = f((u0 + u1) / 2)
    local fh = o.fh or 1.7
    local fl = wedge(par, "Pennant", V3(0.08, fh, d.Magnitude * 0.82), CFrame.lookAt(mid, mid + d) * CF(0, -fh / 2 - 0.05, 0) * ANG(0, 0, rad(180)), W.BANNER[(i + (o.seed or 0)) % #W.BANNER + 1], M.Fabric)
    fl.CastShadow = false; fl:SetAttribute("Pennant", true)
  end
end
function W.bannerLines(par)
  local old = par:FindFirstChild("BannerLines"); if old then old:Destroy() end
  local BL = K.model("BannerLines", par)
  local hs = par:FindFirstChild("Houses")
  local tops = {}
  if hs then for _, h in ipairs(hs:GetChildren()) do local t = h:GetAttribute("Top"); if t and V3(t.X - O.X, 0, t.Z - O.Z).Magnitude < 80 then tops[#tops + 1] = t end end end
  local g = W.GATE
  local anchors = {O + V3(-g.towerX, 41, g.z + g.towerR), O + V3(g.towerX, 41, g.z + g.towerR)}
  -- each tower sends four lines across the square to houses on the far side
  local k = 0
  for ti, an in ipairs(anchors) do
    local wantB = ti == 1 and {200, 232, 258, 298} or {160, 128, 102, 62}
    for _, bd in ipairs(wantB) do
      local want = O + dir(rad(bd)) * W.RH
      local best, bd2 = nil, 1e9
      for _, t in ipairs(tops) do local dd = (V3(t.X, 0, t.Z) - V3(want.X, 0, want.Z)).Magnitude; if dd < bd2 then best, bd2 = t, dd end end
      if best then
        k += 1
        local L = K.model("Line" .. k, BL)
        local f = rope(L, an, best + V3(0, -0.4, 0), (an - best).Magnitude * 0.07)
        local n = math.floor((an - best).Magnitude / 5.5)
        for i = 1, n - 1 do
          local u = i / n
          local p = f(u)
          local q = f(u + 0.01)
          local d = (q - p); local fw = V3(d.X, 0, d.Z).Unit
          local col = W.BANNER[(i + k) % #W.BANNER + 1]
          local cf = CFrame.lookAt(p, p + fw:Cross(V3(0, 1, 0)))
          local bw, bh = 1.7, 3.2 + (i % 3) * 0.4
          local cloth = part(L, "Flag", V3(bw, bh, 0.08), cf * CF(0, -bh / 2 - 0.1, 0), col, M.Fabric)
          cloth.CastShadow = false; cloth:SetAttribute("BannerCloth", true); cloth:SetAttribute("Sway", i * 0.7 + k)
          wedge(L, "FlagTip", V3(0.08, 0.9, bw / 2), cf * CF(-bw / 4, -bh - 0.55, 0) * ANG(0, rad(90), 0) * ANG(rad(180), 0, 0), col, M.Fabric).CastShadow = false
          wedge(L, "FlagTip", V3(0.08, 0.9, bw / 2), cf * CF(bw / 4, -bh - 0.55, 0) * ANG(0, rad(-90), 0) * ANG(rad(180), 0, 0), col, M.Fabric).CastShadow = false
        end
        L:SetAttribute("A", an); L:SetAttribute("B", best)
      end
    end
  end
  -- the dove rope: low across the gate front between the towers (twelve doves sit here)
  local dv = K.model("DoveRope", BL)
  local da, db = O + V3(-g.towerX + 7.8, 37.6, g.z + 6.4), O + V3(g.towerX - 7.8, 37.6, g.z + 6.4)
  rope(dv, da, db, 1.2)
  dv:SetAttribute("A", da); dv:SetAttribute("B", db); dv:SetAttribute("Sag", 1.2)
  -- pennant bunting between neighbouring ring houses
  table.sort(tops, function(a, b) return math.atan2(a.X - O.X, -(a.Z - O.Z)) < math.atan2(b.X - O.X, -(b.Z - O.Z)) end)
  for i = 1, #tops - 1, 2 do
    local a, b = tops[i], tops[i + 1]
    if (a - b).Magnitude < 30 then W.bunting(BL, a - V3(0, 5, 0), b - V3(0, 5, 0), {seed = i}) end
  end
  return "banner lines " .. k
end

-- ===== market dressing: fruit stalls, flower carts, barrels, crates, lanterns, potted trees =====
local FRUIT = {C(214, 40, 40), C(250, 150, 30), C(130, 190, 60), C(120, 50, 140), C(255, 220, 60), C(230, 90, 60)}
function W.dressing(par)
  local old = par:FindFirstChild("Dressing"); if old then old:Destroy() end
  local D = K.model("Dressing", par)
  local rng = Random.new(5)
  local function stall(th, r)
    local p = O + dir(th) * r
    local s = W.prop("MarketStall", D, p, math.deg(math.atan2(-dir(th).X, -dir(th).Z)), 0.85)
    -- produce piles on the counter
    for k = 1, 3 do
      local c = p + dir(th + rad((k - 2) * 2.2)) * 0 + V3(0, 3.4, 0)
      local base = p - dir(th) * 1.2 + V3(0, 3.3, 0) + dir(th + pi / 2) * ((k - 2) * 1.6)
      local col = FRUIT[rng:NextInteger(1, #FRUIT)]
      for j = 1, 9 do ball(D, "Fruit", 0.55, base + V3(rng:NextNumber(-0.6, 0.6), (j > 6 and 0.45 or 0), rng:NextNumber(-0.4, 0.4)), col, M.SmoothPlastic) end
    end
  end
  for _, bd in ipairs({48, 66, 112, 148, 200, 300, 318}) do stall(rad(bd), 60.5); task.wait() end
  -- flower carts / tubs and barrels by the house fronts
  for i = 1, 26 do
    local th = rad(rng:NextNumber(36, 324))
    local bad = (math.deg(th) > 170 and math.deg(th) < 190) or (math.deg(th) > 220 and math.deg(th) < 244)
    if not bad then
      local p = O + dir(th) * rng:NextNumber(63, 66)
      if i % 3 == 0 then W.prop("Barrel", D, p, rng:NextNumber(0, 360), 0.9)
      elseif i % 3 == 1 then W.prop("Crate", D, p, rng:NextNumber(0, 360), 0.9)
      else
        part(D, "Tub", V3(2.2, 1.4, 2.2), CF(p + V3(0, 0.7, 0)) * ANG(0, 0, rad(90)), C(130, 84, 54), M.WoodPlanks, CYLT)
        for j = 1, 7 do ball(D, "Bloom", 0.7, p + V3(rng:NextNumber(-0.7, 0.7), 1.7 + rng:NextNumber(0, 0.4), rng:NextNumber(-0.7, 0.7)), W.FLOWERS[rng:NextInteger(1, #W.FLOWERS)], M.SmoothPlastic) end
        for j = 1, 5 do ball(D, "Leaf", 0.7, p + V3(rng:NextNumber(-0.8, 0.8), 1.4, rng:NextNumber(-0.8, 0.8)), C(64, 140, 60), M.LeafyGrass) end
      end
    end
  end
  -- iron lanterns on posts round the kerb
  for k = 0, 11 do
    local th = rad(15 + k * 30)
    if math.abs(math.deg(th) - 180) > 8 then
      local p = O + dir(th) * (K.R + 1.2)
      part(D, "LampPost", V3(0.5, 9, 0.5), CF(p + V3(0, 4.5, 0)), C(38, 40, 46), M.Metal)
      part(D, "LampArm", V3(0.25, 0.25, 1.8), CF(p + V3(0, 8.6, 0) - dir(th) * 0.8) * CFrame.lookAt(V3(), dir(th)).Rotation, C(38, 40, 46), M.Metal)
      local lp = part(D, "Lamp", V3(0.9, 1.3, 0.9), CF(p + V3(0, 7.8, 0) - dir(th) * 1.5), C(255, 226, 160), M.Glass); lp.Transparency = 0.2
      part(D, "LampCap", V3(1.2, 0.35, 1.2), CF(p + V3(0, 8.6, 0) - dir(th) * 1.5), C(38, 40, 46), M.Metal)
    end
  end
  return "dressing"
end

-- ===== build everything (Edit). Run in steps so Studio stays responsive =====
function W.build(step)
  local root = K.root()
  if step == "purge" then return W.purgeOld() end
  if step == "terrain" then return W.terrain() end
  if step == "cobbles" then return W.cobbles(root) end
  if step == "dais" then local o = root:FindFirstChild("Dais"); if o then o:Destroy() end; W.dais(root); W.stone(root); return "dais + stone" end
  if step == "stone" then W.stone(root); return "stone" end
  if step == "gate" then W.gate(root); return "gate" end
  if step == "houses" then return W.houses(root) end
  if step == "stable" then W.stable(root); W.lectern(root); return "stable + lectern" end
  if step == "lines" then return W.bannerLines(root) end
  if step == "dressing" then return W.dressing(root) end
end
return W
