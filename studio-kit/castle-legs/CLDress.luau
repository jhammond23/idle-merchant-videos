-- ReplicatedStorage.CLDress (Claude, 12-14, Gate-1 review): dressing that makes the town of "I DREW LEGS ON THE CASTLE" read as a real place.
-- D.build(step): mound (rock faces, stone moat banks, an arched bridge, the yard pit), streets (cobbles, kerbs, pavements), gardens (walls,
-- picket fences, flower beds), props (bank props + own barrels, carts, laundry lines, lanterns), clumps (tree clumps, hedgerows, haystacks,
-- sheep), river. Everything lives in workspace.CL.Dress_<step>. Built once in Edit.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("CLCommon"):Clone())
local D = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local part = K.part
local O = K.O.town
local T = workspace.Terrain
local RP = RaycastParams.new(); RP.FilterType = Enum.RaycastFilterType.Include; RP.FilterDescendantsInstances = {T}
local function gy(x, z) local r = workspace:Raycast(V3(x, 400, z), V3(0, -600, 0), RP); return r and r.Position.Y or O.Y, r and r.Material end
D.gy = gy
local function folder(n) local f = K.root():FindFirstChild("Dress_" .. n); if f then f:Destroy() end; return K.folder("Dress_" .. n, K.root()) end
local STONE, STONE2, MOSS = C(196, 184, 160), C(168, 156, 134), C(110, 130, 80)
local FLOW = {C(230, 70, 90), C(250, 200, 60), C(240, 120, 170), C(140, 100, 220), C(250, 250, 250), C(255, 140, 60)}

-- a prop from the bank, seated on the ground at (x, z), yaw a, uniform scale s
local function prop(F, name, x, z, a, s)
  local src = workspace.Bank.Props:FindFirstChild(name); if not src then return nil end
  local m = src:Clone()
  if s and s ~= 1 then m:ScaleTo(m:GetScale() * s) end
  local y = gy(x, z)
  m:PivotTo(CF(x, y + 50, z) * ANG(0, a or 0, 0))
  local cf, sz = m:GetBoundingBox()
  m:PivotTo(m:GetPivot() + V3(0, y - (cf.Y - sz.Y / 2), 0))
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end end
  m.Parent = F
  return m
end
D.prop = prop
local function barrel(F, x, z, s)
  s = s or 1
  local y = gy(x, z)
  local b = part(F, "Barrel", V3(2.6 * s, 2.0 * s, 2.0 * s), CF(x, y + 1.3 * s, z) * ANG(0, 0, rad(90)), C(140, 94, 54), M.Wood, Enum.PartType.Cylinder)
  for _, h in ipairs({0.45, 2.15}) do part(F, "Hoop", V3(0.18 * s, 2.08 * s, 2.08 * s), CF(x, y + h * s, z) * ANG(0, 0, rad(90)), C(70, 64, 60), M.Metal, Enum.PartType.Cylinder) end
  part(F, "Lid", V3(0.1, 1.8 * s, 1.8 * s), CF(x, y + 2.61 * s, z) * ANG(0, 0, rad(90)), C(120, 80, 46), M.Wood, Enum.PartType.Cylinder)
end
local function flowerBed(F, cf, w, d)
  local y = gy(cf.X, cf.Z)
  local base = CF(cf.X, y, cf.Z) * (cf - cf.Position)
  part(F, "Bed", V3(w, 0.7, d), base * CF(0, 0.35, 0), C(96, 70, 48), M.Ground)
  part(F, "BedEdge", V3(w + 0.4, 0.5, 0.3), base * CF(0, 0.4, -d / 2), STONE2, M.Cobblestone)
  local rng = Random.new(math.floor(cf.X * 7 + cf.Z))
  for i = 1, math.floor(w * d / 1.6) do
    local p = base * CF(rng:NextNumber(-w / 2 + 0.4, w / 2 - 0.4), 0.9 + rng:NextNumber(0, 0.6), rng:NextNumber(-d / 2 + 0.3, d / 2 - 0.3))
    K.ball(F, "Bloom", rng:NextNumber(0.5, 0.85), p.Position, FLOW[rng:NextInteger(1, #FLOW)], M.Fabric)
    if i % 2 == 0 then K.ball(F, "Leaf", 0.8, p.Position - V3(0, 0.35, 0), C(70, 130, 56), M.LeafyGrass) end
  end
end
local function picket(F, a, b, h)
  local d = b - a; local L = d.Magnitude; local n = math.floor(L / 0.9)
  local cf = CFrame.lookAt(a, b)
  for _, y in ipairs({0.9, 2.0}) do part(F, "Rail", V3(0.2, 0.25, L), cf * CF(0, y, -L / 2), C(246, 244, 236), M.Wood) end
  for i = 0, n do local p = part(F, "Picket", V3(0.45, h or 2.8, 0.15), cf * CF(0, (h or 2.8) / 2, -i * L / n), C(250, 248, 242), M.Wood) end
end
local function gardenWall(F, a, b, h)
  local d = b - a; local L = d.Magnitude
  local cf = CFrame.lookAt(a, b)
  part(F, "GardenWall", V3(1.2, h or 2.6, L), cf * CF(0, (h or 2.6) / 2, -L / 2), STONE, M.Cobblestone)
  part(F, "WallCap", V3(1.5, 0.35, L + 0.2), cf * CF(0, (h or 2.6) + 0.15, -L / 2), STONE2, M.Slate)
end
local function tree(F, x, z, s, rng)
  local y = gy(x, z)
  part(F, "Trunk", V3(1.5 * s, 10 * s, 1.5 * s), CF(x, y + 5 * s, z) * ANG(rng:NextNumber(-0.05, 0.05), 0, rng:NextNumber(-0.05, 0.05)), C(104, 74, 48), M.Wood)
  local cols = {C(72, 132, 52), C(92, 150, 60), C(64, 118, 48), C(110, 160, 70)}
  for k = 1, 5 do
    local o = V3(rng:NextNumber(-3, 3), rng:NextNumber(0, 4), rng:NextNumber(-3, 3)) * s
    K.ball(F, "Leaves", rng:NextNumber(6.5, 9.5) * s, V3(x, y + 11 * s, z) + o, cols[rng:NextInteger(1, #cols)], M.LeafyGrass)
  end
end
D.tree = tree

-- ===== the mound: rock faces on the slope, stone moat banks, an arched bridge, the pit the castle leaves =====
function D.mound()
  local F = folder("mound")
  local P = K.O.plat
  local rng = Random.new(12)
  -- rock outcrops round the slope (terrain rock, half buried), keeping the road (south) clear
  for i = 1, 26 do
    local a = (i / 26) * 2 * pi + rng:NextNumber(-0.08, 0.08)
    if math.abs(((a + pi) % (2 * pi)) - pi - pi / 2) > 0.22 then
      local r = rng:NextNumber(122, 150)
      local x, z = P.X + cos(a) * r, P.Z + sin(a) * r
      local y = gy(x, z)
      T:FillBall(V3(x, y - 2, z), rng:NextNumber(6, 11), M.Rock)
      if i % 3 == 0 then T:FillBall(V3(x + rng:NextNumber(-6, 6), y - 1, z + rng:NextNumber(-6, 6)), rng:NextNumber(4, 7), M.Rock) end
    end
    if i % 6 == 0 then task.wait() end
  end
  T:SetMaterialColor(M.Rock, C(160, 150, 136))
  -- stone banks: the inner island edge and the outer edge of the moat (cut stone, a mossy course at the waterline)
  for _, ring in ipairs({{K.O.moatR0 + 0.4, -1}, {K.O.moatR1 - 0.4, 1}}) do
    local R = ring[1]; local n = 72
    for i = 0, n - 1 do
      local a = i * 2 * pi / n
      if not (ring[2] == 1 and math.abs(a - pi / 2) < 0.09) and not (ring[2] == -1 and math.abs(a - pi / 2) < 0.1) then
        local L = 2 * pi * R / n + 0.3
        local cf = CF(P.X + cos(a) * R, P.Y - 2.6, P.Z + sin(a) * R) * ANG(0, -a + pi / 2, 0)
        part(F, "Bank", V3(L, 6.4, 1.4), cf, (i % 2 == 0) and STONE or STONE2, M.Cobblestone)
        part(F, "BankMoss", V3(L, 0.6, 1.5), cf * CF(0, -2.6, 0), MOSS, M.Grass)
        part(F, "BankCap", V3(L, 0.4, 1.9), cf * CF(0, 3.3, 0), STONE2, M.Slate)
      end
    end
    task.wait()
  end
  -- the bridge: parapets with crenels, lamp posts, an arch under the deck
  local cz = K.O.cause
  for _, sx in ipairs({-1, 1}) do
    for k = -4, 4 do part(F, "Crenel", V3(1.6, 1.0, 1.4), CF(cz + V3(sx * 10.6, 2.7, k * 2.0)), STONE, M.Brick) end
  end
  for k = 0, 8 do
    local a = (k / 8) * pi
    part(F, "Arch", V3(20, 0.9, 1.6), CF(cz + V3(0, -2 - 3 * sin(a), cos(a) * 8)) * ANG(a - pi / 2, 0, 0), STONE2, M.Brick)
  end
  -- the yard pit: bare earth sunk where the castle stands (the hole it leaves when it walks away), rubble at the rim
  T:FillBlock(CF(P + V3(0, -3.5, 0)), V3(100, 3, 80), M.Air)
  T:FillBlock(CF(P + V3(0, -5.5, 0)), V3(100, 1.5, 80), M.Mud)
  for i = 1, 24 do
    local x = rng:NextNumber(-52, 52); local z = (i % 2 == 0) and rng:NextNumber(38, 44) or rng:NextNumber(-44, -38)
    local p = part(F, "Rubble", V3(rng:NextNumber(1.2, 3), rng:NextNumber(0.8, 1.8), rng:NextNumber(1.2, 3)), CF(P + V3(x, rng:NextNumber(-1.5, 0), z)) * ANG(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 6), rng:NextNumber(-0.5, 0.5)), STONE2, M.Cobblestone)
  end
  -- banners and flower beds on the island lawn
  for _, x in ipairs({-38, 38}) do flowerBed(F, CF(P + V3(x, 0, 62)) * ANG(0, 0, 0), 14, 3) end
  return "mound ok"
end

-- ===== streets: cobbles with kerbs and pavements =====
local function street(F, a, b, w, pave)
  local d = b - a; local L = d.Magnitude
  local cf = CFrame.lookAt(a, b)
  part(F, "Cobbles", V3(w, 0.35, L), cf * CF(0, 0.18, -L / 2), C(168, 158, 142), M.Cobblestone)
  for _, sx in ipairs({-1, 1}) do
    part(F, "Kerb", V3(0.8, 0.6, L), cf * CF(sx * (w / 2 + 0.4), 0.3, -L / 2), C(206, 200, 188), M.Concrete)
    part(F, "Pavement", V3(pave or 4, 0.55, L), cf * CF(sx * (w / 2 + 0.8 + (pave or 4) / 2), 0.28, -L / 2), C(214, 204, 184), M.Pavement)
  end
end
function D.streets()
  local F = folder("streets")
  street(F, O + V3(0, 0.02, 10), O + V3(0, 0.02, 204), 18, 4.5)
  street(F, O + V3(14, 0.03, 102), O + V3(234, 0.03, 102), 12, 3.5)
  -- a kerb ring round the square's paving
  local S = K.O.sq
  for _, e in ipairs({{V3(-68, 0, -52), V3(68, 0, -52)}, {V3(-68, 0, -52), V3(-68, 0, 52)}, {V3(68, 0, -52), V3(68, 0, 52)}}) do
    local a, b = S + e[1], S + e[2]; local L = (b - a).Magnitude
    part(F, "SquareKerb", V3(0.9, 0.6, L), CFrame.lookAt(a, b) * CF(0, 0.3, -L / 2), C(206, 200, 188), M.Concrete)
  end
  return "streets ok"
end

-- ===== gardens, props and life along the streets and round the square =====
function D.gardens()
  local F = folder("gardens")
  local rng = Random.new(41)
  local town = K.root():FindFirstChild("Town")
  for _, m in ipairs(town and town:GetChildren() or {}) do
    if m:IsA("Model") and m.PrimaryPart then
      local b = m.PrimaryPart
      local w, d = m:GetAttribute("W") or 14, m:GetAttribute("D") or 12
      local cf = b.CFrame                     -- front = -Z
      local front = cf * CF(0, 0, -d / 2 - 0.5)
      local kind = m:GetAttribute("Kind")
      if kind == "house" or kind == "ours" then
        local r = rng:NextNumber()
        if r < 0.45 then
          picket(F, (front * CF(-w / 2 - 1, -0.6, -3.2)).Position, (front * CF(-1.6, -0.6, -3.2)).Position, 2.6)
          picket(F, (front * CF(1.6, -0.6, -3.2)).Position, (front * CF(w / 2 + 1, -0.6, -3.2)).Position, 2.6)
        elseif r < 0.8 then
          gardenWall(F, (front * CF(-w / 2 - 1, -0.6, -3.4)).Position, (front * CF(-1.7, -0.6, -3.4)).Position, 2.4)
          gardenWall(F, (front * CF(1.7, -0.6, -3.4)).Position, (front * CF(w / 2 + 1, -0.6, -3.4)).Position, 2.4)
        end
        flowerBed(F, front * CF(-w / 4 - 0.6, -0.6, -1.6), w / 2 - 2.2, 2.0)
        flowerBed(F, front * CF(w / 4 + 0.6, -0.6, -1.6), w / 2 - 2.2, 2.0)
        if rng:NextNumber() < 0.5 then barrel(F, (front * CF(w / 2 + 1.6, 0, 1)).X, (front * CF(w / 2 + 1.6, 0, 1)).Z, 1) end
        if rng:NextNumber() < 0.35 then local p = front * CF(-w / 2 - 2, 0, 2); prop(F, ({"Crate", "Pumpkins", "HayBales", "Wheelbarrow"})[rng:NextInteger(1, 4)], p.X, p.Z, rng:NextNumber(0, 6), 1) end
        local lp = (front * CF(2.6, 6.6, 0.2)).Position
        part(F, "LampArm", V3(0.25, 0.25, 1.4), CFrame.lookAt(lp, lp + cf.LookVector) * CF(0, 0, -0.7), C(50, 46, 44), M.Metal)
        local lamp = part(F, "LampGlass", V3(0.8, 1.1, 0.8), CF(lp + cf.LookVector * 1.3 - V3(0, 0.7, 0)), C(255, 214, 140), M.Glass); lamp.Transparency = 0.2
      end
    end
    task.wait()
  end
  -- laundry lines across the alleys on main street (between neighbours on the same side)
  local cols = {C(240, 80, 80), C(80, 140, 230), C(250, 250, 245), C(250, 210, 80), C(120, 200, 120), C(240, 150, 200)}
  for _, seg in ipairs({{V3(-30, 12, 52), V3(-30, 12, 62)}, {V3(30, 12, 50), V3(30, 12, 58)}, {V3(-30, 12, 142), V3(-30, 12, 150)}, {V3(30, 12, 148), V3(30, 12, 154)}, {V3(-12, 13, 25), V3(12, 13, 25)}, {V3(70, 11, 92), V3(70, 11, 112)}}) do
    local a, b = O + seg[1], O + seg[2]; local L = (b - a).Magnitude
    part(F, "Line", V3(0.08, 0.08, L), CFrame.lookAt(a, b) * CF(0, 0, -L / 2), C(220, 210, 190), M.Fabric)
    local n = math.floor(L / 1.8)
    for i = 1, n - 1 do
      local p = a:Lerp(b, i / n)
      local cl = part(F, "Cloth", V3(1.3, rng:NextNumber(1.2, 2.2), 0.08), CFrame.lookAt(p, p + (b - a):Cross(V3(0, 1, 0))) * CF(0, -0.9, 0), cols[rng:NextInteger(1, #cols)], M.Fabric)
    end
  end
  -- market corner of the square: stalls, a cart, crates, pumpkins, sacks
  local S = K.O.sq
  prop(F, "MarketStall", S.X - 46, S.Z + 30, pi / 2, 1)
  prop(F, "MarketStall", S.X + 50, S.Z - 12, -pi / 2, 1)
  prop(F, "MerchantCart", S.X - 20, S.Z + 40, 0.6, 1)
  prop(F, "Wheelbarrow", S.X + 36, S.Z + 40, 2.2, 1)
  for i, p in ipairs({V3(-52, 0, 18), V3(-50, 0, 40), V3(54, 0, -24), V3(52, 0, 4), V3(14, 0, 46), V3(-6, 0, -44)}) do
    prop(F, ({"Crate", "Pumpkins", "HayBales"})[i % 3 + 1], S.X + p.X, S.Z + p.Z, i, 1); barrel(F, S.X + p.X + 2.6, S.Z + p.Z + 1.5, 1)
  end
  for i, p in ipairs({V3(-60, 0, -40), V3(60, 0, -40), V3(-60, 0, 50), V3(60, 0, 50), V3(-14, 0, 52), V3(14, 0, 52)}) do prop(F, "Lantern", S.X + p.X, S.Z + p.Z, 0, 1.6) end
  -- flower beds round the well and the law board
  flowerBed(F, CF(S + V3(18, 0, 4)), 9, 2); flowerBed(F, CF(S + V3(-22, 0, -4)), 12, 2)
  -- our street: a cart by the bakery, barrels, sacks of flour, a bench, the windmill's sacks
  prop(F, "HayWagon", K.O.bakery.X + 14, K.O.bakery.Z + 14, pi / 2, 1)
  barrel(F, K.O.bakery.X - 10, K.O.bakery.Z + 9, 1); barrel(F, K.O.bakery.X - 7.5, K.O.bakery.Z + 9.5, 1)
  prop(F, "Crate", K.O.mill.X - 10, K.O.mill.Z + 8, 0.3, 1); prop(F, "HayBales", K.O.mill.X - 9, K.O.mill.Z - 8, 1.1, 1)
  return "gardens ok"
end

-- ===== trees in clumps, hedgerows across the fields, haystacks, sheep =====
function D.clumps()
  local F = folder("clumps")
  local rng = Random.new(5)
  local centres = {V3(-150, 0, -40), V3(170, 0, -60), V3(-170, 0, 140), V3(140, 0, 210), V3(-260, 0, 260), V3(280, 0, 330), V3(-120, 0, 470), V3(160, 0, 520),
    V3(-330, 0, -150), V3(340, 0, -170), V3(-80, 0, -420), V3(90, 0, -430), V3(-200, 0, 600), V3(230, 0, 640), V3(330, 0, 40), V3(-320, 0, 40)}
  for _, c in ipairs(centres) do
    local n = rng:NextInteger(3, 7)
    for i = 1, n do tree(F, O.X + c.X + rng:NextNumber(-16, 16), O.Z + c.Z + rng:NextNumber(-16, 16), rng:NextNumber(0.9, 1.7), rng) end
    task.wait()
  end
  -- hedgerows: field boundaries east-west across the fields (with gaps for the road), dotted with trees
  for _, z in ipairs({250, 300, 350, 400, 450}) do
    for _, side in ipairs({-1, 1}) do
      local x0, x1 = side * 16, side * 380
      local n = 12
      for i = 0, n - 1 do
        local xa = x0 + (x1 - x0) * i / n; local xb = x0 + (x1 - x0) * (i + 1) / n
        local xm = (xa + xb) / 2; local y = gy(O.X + xm, O.Z + z)
        part(F, "Hedge", V3(math.abs(xb - xa) + 0.5, 3.4, 2.8), CF(O.X + xm, y + 1.3, O.Z + z), (i % 2 == 0) and C(68, 118, 50) or C(78, 128, 54), M.LeafyGrass)
        if i % 4 == 2 then tree(F, O.X + xm, O.Z + z, 1.1, rng) end
      end
    end
    task.wait()
  end
  -- haystacks and sheep in the fields
  local CA = require(RS:WaitForChild("CLCast"):Clone())
  for i, p in ipairs({V3(-90, 0, 270), V3(-140, 0, 330), V3(110, 0, 280), V3(200, 0, 380), V3(-220, 0, 420), V3(60, 0, 420)}) do
    local y = gy(O.X + p.X, O.Z + p.Z)
    CA.haystack(F, CF(O.X + p.X, y, O.Z + p.Z) * ANG(0, i, 0), 1.2)
  end
  for k = 1, 14 do
    local x, z = O.X + rng:NextNumber(-300, -120), O.Z + rng:NextNumber(310, 440); local y = gy(x, z)
    local cf = CF(x, y + 1.6, z) * ANG(0, rng:NextNumber(0, 6), 0)
    K.ell(F, "Sheep", V3(3.0, 2.2, 2.2), cf, C(246, 244, 236), M.Fabric)
    K.ell(F, "SheepHead", V3(1.0, 1.1, 0.9), cf * CF(-1.7, 0.4, 0), C(60, 54, 50), M.Fabric)
  end
  return "clumps ok"
end

-- ===== a river: east of the town, north to south, meandering, under a small stone bridge on our street's line =====
function D.river()
  local F = folder("river")
  local pts = {}
  for z = -700, 900, 20 do pts[#pts + 1] = V3(O.X + 300 + 40 * sin(z / 140), 0, O.Z + z) end
  for i = 1, #pts - 1 do
    local a, b = pts[i], pts[i + 1]; local m = (a + b) / 2
    local y = gy(m.X, m.Z)
    local cf = CFrame.lookAt(V3(m.X, y, m.Z), V3(b.X, y, b.Z))
    T:FillBlock(cf * CF(0, -2, 0), V3(22, 10, (b - a).Magnitude + 6), M.Air)
    T:FillBlock(cf * CF(0, -5.5, 0), V3(22, 3, (b - a).Magnitude + 6), M.Water)
    T:FillBlock(cf * CF(0, -8.5, 0), V3(26, 3, (b - a).Magnitude + 6), M.Mud)
    if i % 8 == 0 then task.wait() end
  end
  -- reeds and stones along the banks
  local rng = Random.new(8)
  for i = 1, #pts, 2 do
    local p = pts[i]
    for _, sx in ipairs({-1, 1}) do
      local x = p.X + sx * rng:NextNumber(11, 13); local y = gy(x, p.Z)
      local h = rng:NextNumber(2, 4)
      part(F, "Reed", V3(0.25, h, 0.25), CF(x, y + h / 2, p.Z + rng:NextNumber(-4, 4)) * ANG(rng:NextNumber(-0.2, 0.2), 0, rng:NextNumber(-0.2, 0.2)), C(100, 140, 60), M.Grass)
    end
  end
  -- the little bridge where our street meets the river
  local bz = O.Z + 102; local bx = O.X + 300 + 40 * sin(102 / 140)
  part(F, "BridgeDeck", V3(30, 1.2, 12), CF(bx, O.Y + 1.2, bz), STONE, M.Cobblestone)
  for _, sz in ipairs({-1, 1}) do part(F, "BridgeWall", V3(30, 1.6, 1.0), CF(bx, O.Y + 2.4, bz + sz * 5.6), STONE2, M.Brick) end
  return "river ok"
end

D.STEPS = {"mound", "streets", "gardens", "clumps", "river"}
function D.build(step) return D[step]() end
return D
