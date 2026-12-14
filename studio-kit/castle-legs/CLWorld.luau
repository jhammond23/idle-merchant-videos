-- ReplicatedStorage.CLWorld (Claude, 12-14): the town of "I DREW LEGS ON THE CASTLE", built once in Edit into workspace.CL.
-- W.build(step) builds one part per call (terrain, plateau, square, main, ours, fields, hill, trees, dress); W.buildAll() does all.
-- Every building is a Model (PrimaryPart = "Base", the plinth; attrs W, D, H, Kind, Front = facing yaw) so ChalkLegs can lift it.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("CLCommon"):Clone())
local W = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local part, wedge = K.part, K.wedge
local O = K.O.town
local OT = O - V3(0, 2, 0)     -- terrain fills: a full voxel row ending at y 0 renders its surface at y 2 (= O.Y)
local T = workspace.Terrain

W.COL = {
  cream = C(240, 226, 196), cream2 = C(232, 214, 178), cream3 = C(246, 236, 212), stone = C(214, 200, 172), stone2 = C(190, 176, 150),
  timber = C(98, 66, 44), timber2 = C(124, 86, 56), door = C(46, 86, 160), door2 = C(140, 56, 44), door3 = C(70, 110, 70),
  roofR = C(180, 82, 58), roofB = C(52, 84, 150), roofS = C(96, 100, 112), thatch = C(204, 168, 96), glass = C(60, 84, 110), frame = C(246, 244, 236),
  flower = {C(230, 70, 90), C(250, 200, 60), C(240, 120, 170), C(120, 90, 210), C(250, 250, 250)}, leaf = C(70, 128, 52), path = C(196, 170, 128),
  paving = C(222, 206, 172), paving2 = C(204, 186, 150),
}
local COL = W.COL

-- ===== terrain helpers =====
local function fillBlock(cf, size, mat) T:FillBlock(cf, size, mat) end
local function fillBall(p, r, mat) T:FillBall(p, r, mat) end
local function fillCyl(cf, h, r, mat) T:FillCylinder(cf, h, r, mat) end
-- height of the ground at world x,z (analytic: matches what W.terrain builds)
local HILLS = {}
function W.groundY(x, z)
  local y = OT.Y
  for _, h in ipairs(HILLS) do
    local d2 = (x - h[1]) ^ 2 + (z - h[3]) ^ 2
    if d2 < h[4] * h[4] then y = math.max(y, math.sqrt(h[4] * h[4] - d2) + h[2]) end
  end
  return y + 2
end
local function hill(p, r) HILLS[#HILLS + 1] = {p.X, p.Y, p.Z, r} end
-- the southern ridge (the hill road's crest) and the round hill west of the castle; the far ridges north and east
local function defineHills()
  HILLS = {}
  for x = -900, 900, 150 do hill(OT + V3(x, -420, 660 + math.abs(x) * 0.08), 490) end          -- southern ridge, top about y 70 at z 660
  hill(K.O.roundHill - V3(0, 2, 0) + V3(0, -125, 0), 305)                                                 -- the round hill (top y 180)
  for x = -1400, 1400, 250 do hill(OT + V3(x, -560, -1150 + math.abs(x) * 0.15), 720) end      -- far ridge north (top y 160)
  for z = -900, 700, 230 do hill(OT + V3(1050, -480, z), 600) end                               -- east hills
  for z = -900, 700, 230 do hill(OT + V3(-1100, -480, z), 610) end                              -- west hills
end
defineHills()

function W.terrain()
  -- grass ground 3200 x 3200 (in 400-stud chunks)
  for x = -1600, 1200, 400 do
    for z = -1600, 1200, 400 do
      fillBlock(CF(OT + V3(x + 200, -6, z + 200)), V3(400, 12, 400), M.Grass)
    end
    task.wait()
  end
  for i, h in ipairs(HILLS) do
    fillBall(V3(h[1], h[2], h[3]), h[4], M.Grass)
    if i % 3 == 0 then task.wait() end
  end
  -- cut everything below the ground slab that the balls left (none) and clear air above y = 0 in the town area is already air
  T:SetMaterialColor(M.Grass, C(108, 168, 72))
  T:SetMaterialColor(M.Ground, C(150, 120, 86))
  T:SetMaterialColor(M.Mud, C(132, 102, 70))
  T:SetMaterialColor(M.Rock, C(150, 146, 140))
  T.Decoration = false
  pcall(function() T.WaterColor = C(70, 150, 190); T.WaterTransparency = 0.55; T.WaterReflectance = 0.6; T.WaterWaveSize = 0.08; T.WaterWaveSpeed = 6 end)
  return "terrain ok, hills " .. #HILLS
end

-- ===== the castle plateau with its moat =====
function W.plateau()
  local P = K.O.plat
  local PT = P - V3(0, 2, 0)
  local base = V3(P.X, OT.Y, P.Z)
  -- the plateau: a smooth dome (R 440) cut flat at y 20 (top radius about 118, foot radius about 175)
  fillCyl(CF(base + V3(0, 22, 0)), 44, 180, M.Air)
  task.wait()
  fillBall(base + V3(0, -403.9, 0), 440, M.Grass)
  fillBall(K.O.roundHill - V3(0, 2, 0) + V3(0, -125, 0), 305, M.Grass)     -- the round hill again (the clearing cut into its east foot)
  task.wait()
  -- flatten the top exactly at y 20 (terrain voxels are 4 studs), then the moat ring: carve to y 12, water to y 16, restore the island
  fillCyl(CF(PT + V3(0, 14, 0)), 28, 140, M.Air)
  fillCyl(CF(PT + V3(0, -4, 0)), 8, K.O.moatR1, M.Air)
  fillCyl(CF(PT + V3(0, -6, 0)), 4, K.O.moatR1, M.Water)
  fillCyl(CF(PT + V3(0, -4, 0)), 8, K.O.moatR0, M.Grass)
  -- the castle yard (bare earth under the castle, seen once it has walked away)
  fillBlock(CF(PT + V3(0, -2, 0)), V3(104, 4, 104), M.Ground)
  task.wait()
  local F = K.folder("Plateau", K.root())
  -- the causeway over the moat (cream stone) and its low walls
  local cz = K.O.cause
  part(F, "Causeway", V3(22, 2, 18), CF(cz + V3(0, -1, 0)), COL.stone, M.Cobblestone)
  for _, sx in ipairs({-1, 1}) do
    part(F, "CausewayWall", V3(1.4, 2.2, 18), CF(cz + V3(sx * 10.6, 1.1, 0)), COL.stone2, M.Brick)
    for k = -1, 1 do part(F, "Lamp", V3(0.6, 4, 0.6), CF(cz + V3(sx * 10.6, 4.2, k * 8)), C(60, 56, 52), M.Metal) end
  end
  -- the road from the square up the slope to the causeway, laid on the terrain surface
  local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {T}
  local function surf(x, z) local r = workspace:Raycast(V3(x, 300, z), V3(0, -400, 0), rp); return r and r.Position.Y or 0 end
  local prev
  for z = -84, -160, -4 do
    local p = V3(O.X, 0, O.Z + z); p = V3(p.X, surf(p.X, p.Z) + 0.1, p.Z)
    if prev then local d = p - prev; part(F, "Road", V3(16, 0.4, d.Magnitude + 0.6), CFrame.lookAt((p + prev) / 2, p), COL.path, M.Ground) end
    prev = p
  end
  -- reeds and wildflowers round the moat
  local rng = Random.new(5)
  for i = 1, 90 do
    local a = rng:NextNumber(0, 2 * pi); local r = (i % 2 == 0) and K.O.moatR0 + rng:NextNumber(-1, 0.5) or K.O.moatR1 + rng:NextNumber(-0.5, 1)
    local p = P + V3(cos(a) * r, 0, sin(a) * r)
    local hit = workspace:Raycast(V3(p.X, 300, p.Z), V3(0, -400, 0), rp)
    if hit and hit.Material ~= M.Water then p = V3(p.X, hit.Position.Y + 1.0, p.Z) else p = nil end
    if p and (math.abs(p.X - P.X) > 14 or p.Z < P.Z) then
      local h = rng:NextNumber(2, 4)
      local rd2 = part(F, "Reed", V3(0.2, h, 0.2), CF(p + V3(0, h / 2 - 1.2, 0)) * ANG(rng:NextNumber(-0.2, 0.2), 0, rng:NextNumber(-0.2, 0.2)), C(96, 140, 60), M.Grass)
      if i % 3 == 0 then K.ball(F, "ReedHead", 0.5, p + V3(0, h - 1.2, 0), C(120, 84, 50), M.Fabric) end
    end
  end
  for i = 1, 140 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(60, 82)
    if not (a > rad(80) and a < rad(100)) then
      local p = P + V3(cos(a) * r, 0, sin(a) * r); p = V3(p.X, surf(p.X, p.Z) + 0.2, p.Z)
      K.ball(F, "Flower", rng:NextNumber(0.4, 0.7), p, COL.flower[rng:NextInteger(1, #COL.flower)], M.Fabric)
    end
    if i % 40 == 0 then task.wait() end
  end
  return "plateau ok"
end

-- ===== buildings =====
local function tagB(m, kind, w, d, h, yaw)
  m:SetAttribute("Kind", kind); m:SetAttribute("W", w); m:SetAttribute("D", d); m:SetAttribute("H", h); m:SetAttribute("Front", yaw)
end
-- a gable roof over a w x d box whose top is at y (local), ridge along x; returns the ridge height
local function gableRoof(F, cf, w, d, y, rise, col, mat, tex)
  local over = 1.4
  local half = d / 2 + over
  local L = math.sqrt(half * half + rise * rise)
  local ang = math.atan2(rise, half)
  for _, s in ipairs({-1, 1}) do
    local p = part(F, "Roof", V3(w + over * 2, 0.9, L), cf * CF(0, y + rise / 2, s * half / 2) * ANG(s * ang, 0, 0), col, mat)
    if tex then K.tex(p, tex, 6, C(255, 255, 255), {Enum.NormalId.Top}) end
  end
  part(F, "Ridge", V3(w + over * 2 + 0.4, 0.8, 0.8), cf * CF(0, y + rise + 0.2, 0), COL.timber, M.Wood)
  -- the gable triangles (two wedges each end)
  for _, sx in ipairs({-1, 1}) do
    for _, sz2 in ipairs({-1, 1}) do
      local wd = wedge(F, "Gable", V3(0.8, rise, d / 2), cf * CF(sx * (w / 2 - 0.4), y + rise / 2, sz2 * d / 4) * ANG(0, (sz2 > 0) and pi or 0, 0), COL.cream3, M.Plaster)
    end
  end
  return y + rise
end
-- one window (front face at local z = zf, facing -Z if zf < 0)
local function window(F, cf, x, y, zf, s, flowers)
  local dz = (zf < 0) and -1 or 1
  part(F, "Window", V3(2.2 * s, 2.8 * s, 0.3), cf * CF(x, y, zf + dz * 0.1), COL.glass, M.Glass).Reflectance = 0.25
  part(F, "WinFrame", V3(2.6 * s, 0.3, 0.4), cf * CF(x, y + 1.45 * s, zf + dz * 0.15), COL.frame, M.Wood)
  part(F, "WinFrame", V3(2.6 * s, 0.3, 0.4), cf * CF(x, y - 1.45 * s, zf + dz * 0.15), COL.frame, M.Wood)
  part(F, "WinFrame", V3(0.25, 2.8 * s, 0.4), cf * CF(x, y, zf + dz * 0.15), COL.frame, M.Wood)
  for _, sx in ipairs({-1, 1}) do
    part(F, "Shutter", V3(1.1 * s, 2.9 * s, 0.2), cf * CF(x + sx * 1.75 * s, y, zf + dz * 0.12), COL.door, M.WoodPlanks)
  end
  if flowers then
    part(F, "FlowerBox", V3(2.6 * s, 0.6, 0.8), cf * CF(x, y - 1.9 * s, zf + dz * 0.45), COL.timber2, M.Wood)
    for k = -2, 2 do K.ball(F, "Bloom", 0.55, (cf * CF(x + k * 0.5 * s, y - 1.4 * s, zf + dz * 0.5)).Position, COL.flower[(k + 3) % #COL.flower + 1], M.Fabric) end
  end
end
-- a storybook town house: o = {w, d, floors, wall, roof, roofMat, roofTex, door, timber(true), name, kind}
function W.house(par, cf, o)
  o = o or {}
  local w, d, fl = o.w or 16, o.d or 13, o.floors or 2
  local fh = 9
  local h = fl * fh
  local m = Instance.new("Model"); m.Name = o.name or "House"
  local base = part(m, "Base", V3(w + 0.8, 1.2, d + 0.8), cf * CF(0, 0.6, 0), COL.stone2, M.Cobblestone)
  m.PrimaryPart = base
  local wall = part(m, "Walls", V3(w, h, d), cf * CF(0, 1.2 + h / 2, 0), o.wall or COL.cream, M.Plaster)
  -- timber frame: floor beams all round, corner posts, braces on the front
  if o.timber ~= false then
    for f = 1, fl do
      local y = 1.2 + f * fh - (f == fl and 0.4 or 0)
      part(m, "Beam", V3(w + 0.5, 0.7, d + 0.5), cf * CF(0, y, 0), COL.timber, M.Wood)
    end
    for _, sx in ipairs({-1, 1}) do for _, sz2 in ipairs({-1, 1}) do
      part(m, "Post", V3(0.8, h, 0.8), cf * CF(sx * (w / 2), 1.2 + h / 2, sz2 * (d / 2)), COL.timber, M.Wood)
    end end
    for f = 1, fl do
      for _, sx in ipairs({-1, 1}) do
        local y0 = 1.2 + (f - 1) * fh; local x0 = sx * (w / 2 - 0.4)
        local L = math.sqrt(fh * fh + 9)
        part(m, "Brace", V3(0.5, L - 0.6, 0.3), cf * CF(x0 - sx * 1.5, y0 + fh / 2, -d / 2 - 0.1) * ANG(0, 0, sx * math.atan2(3, fh)), COL.timber, M.Wood)
      end
    end
  end
  -- the door (front = local -Z) with a stone step and a lamp bracket
  part(m, "Door", V3(3.4, 6.2, 0.4), cf * CF(o.doorX or 0, 1.2 + 3.1, -d / 2 - 0.1), o.door or COL.door2, M.WoodPlanks)
  part(m, "DoorFrame", V3(4.2, 0.6, 0.5), cf * CF(o.doorX or 0, 1.2 + 6.4, -d / 2 - 0.15), COL.timber, M.Wood)
  part(m, "Step", V3(4.6, 0.6, 1.6), cf * CF(o.doorX or 0, 0.9, -d / 2 - 0.9), COL.stone, M.Slate)
  -- windows: ground floor beside the door, upper floors in a row; back and sides get some too
  local nx = math.max(1, math.floor(w / 6))
  for f = 1, fl do
    local y = 1.2 + (f - 1) * fh + 5.2
    for i = 1, nx do
      local x = -w / 2 + (i - 0.5) * (w / nx)
      if not (f == 1 and math.abs(x - (o.doorX or 0)) < 3.2) then window(m, cf, x, y, -d / 2, 1, f > 1 or i % 2 == 1) end
      if f > 1 or i % 2 == 0 then window(m, cf, x, y, d / 2, 1, false) end
    end
    if d > 10 then window(m, cf * ANG(0, pi / 2, 0), 0, y, -w / 2, 0.9, false); window(m, cf * ANG(0, -pi / 2, 0), 0, y, -w / 2, 0.9, false) end
  end
  -- the roof (ridge along x), roof colours vary
  local top = gableRoof(m, cf, w, d, 1.2 + h, o.rise or (d * 0.42), o.roof or COL.roofR, o.roofMat or M.Slate, o.roofTex or "roof")
  tagB(m, o.kind or "house", w, d, top, select(2, cf:ToEulerAnglesYXZ()))
  m.Parent = par
  return m
end
-- our house: a small cream cottage, thatched, blue door, flower boxes, a bench
function W.ours(par, cf)
  local m = W.house(par, cf, {name = "OurHouse", kind = "ours", w = 15, d = 12, floors = 1, wall = COL.cream3, roof = COL.thatch, roofMat = M.Grass, roofTex = "thatch", door = COL.door, rise = 7.5, timber = true})
  part(m, "Bench", V3(5, 0.5, 1.4), cf * CF(4.5, 2.4, -7.6), COL.timber2, M.Wood)
  for _, sx in ipairs({-1, 1}) do part(m, "BenchLeg", V3(0.4, 1.2, 1.2), cf * CF(4.5 + sx * 2.1, 1.7, -7.6), COL.timber2, M.Wood) end
  return m
end
-- the bakery: two floors, a striped awning, a hanging loaf sign, loaves on the sill, flour sacks
function W.bakery(par, cf)
  local m = W.house(par, cf, {name = "Bakery", kind = "bakery", w = 18, d = 13, floors = 2, wall = C(244, 224, 190), roof = COL.roofR, door = COL.door3, doorX = -4})
  for i = 0, 5 do
    part(m, "Awning", V3(3, 0.3, 3.4), cf * CF(-7.5 + i * 3, 9.2, -8.2) * ANG(rad(-22), 0, 0), (i % 2 == 0) and C(214, 60, 60) or C(250, 246, 236), M.Fabric)
  end
  part(m, "SignArm", V3(0.4, 0.4, 3.4), cf * CF(6.5, 13.5, -8.2), C(50, 46, 44), M.Metal)
  local sg = part(m, "Sign", V3(3.2, 2.2, 0.3), cf * CF(6.5, 12, -9.4), C(236, 214, 170), M.Wood)
  K.ell(m, "SignLoaf", V3(2.2, 1.1, 0.6), cf * CF(6.5, 12, -9.7), C(196, 132, 62), M.Sand)
  for k = -2, 2 do K.ell(m, "Loaf", V3(1.4, 0.8, 0.8), cf * CF(3 + k * 1.5, 3.4, -7.3), C(200, 136, 64), M.Sand) end
  part(m, "Sill", V3(8, 0.4, 1.6), cf * CF(3, 2.9, -7.2), COL.timber2, M.Wood)
  for k = 0, 2 do K.ell(m, "Sack", V3(1.8, 2.2, 1.8), cf * CF(-9 + k * 1.3, 2.3, -8.6), C(236, 228, 210), M.Fabric) end
  return m
end
-- the bell tower: a tall cream stone tower, an open belfry with a bronze bell, a blue pyramid roof
function W.bellTower(par, cf)
  local m = Instance.new("Model"); m.Name = "BellTower"
  local s = 12; local h = 40
  local base = part(m, "Base", V3(s + 1.6, 1.6, s + 1.6), cf * CF(0, 0.8, 0), COL.stone2, M.Cobblestone); m.PrimaryPart = base
  local t = part(m, "Tower", V3(s, h, s), cf * CF(0, 1.6 + h / 2, 0), COL.stone, M.Limestone)
  part(m, "Band", V3(s + 0.8, 1, s + 0.8), cf * CF(0, 1.6 + h, 0), COL.stone2, M.Limestone)
  part(m, "Door", V3(3.6, 6.5, 0.4), cf * CF(0, 1.6 + 3.25, -s / 2 - 0.1), COL.door2, M.WoodPlanks)
  for _, y in ipairs({14, 26}) do window(m, cf, 0, y, -s / 2, 0.8, false) end
  -- belfry: four corner pillars and a floor
  local by = 1.6 + h + 0.5
  part(m, "BelfryFloor", V3(s, 0.6, s), cf * CF(0, by, 0), COL.stone2, M.Limestone)
  for _, sx in ipairs({-1, 1}) do for _, sz2 in ipairs({-1, 1}) do part(m, "Pillar", V3(1.8, 9, 1.8), cf * CF(sx * (s / 2 - 0.9), by + 4.5, sz2 * (s / 2 - 0.9)), COL.stone, M.Limestone) end end
  part(m, "BelfryTop", V3(s + 0.8, 1, s + 0.8), cf * CF(0, by + 9.4, 0), COL.stone2, M.Limestone)
  local bell = Instance.new("Model"); bell.Name = "Bell"
  local b1 = K.ball(bell, "BellBody", 4.2, (cf * CF(0, by + 5.6, 0)).Position, C(176, 128, 54), M.Metal)
  part(bell, "BellLip", V3(0.8, 5.0, 5.0), cf * CF(0, by + 4.0, 0) * ANG(0, 0, rad(90)), C(160, 112, 46), M.Metal, Enum.PartType.Cylinder)
  part(bell, "Yoke", V3(s - 2, 0.7, 0.7), cf * CF(0, by + 8.2, 0), COL.timber, M.Wood)
  bell.PrimaryPart = b1; bell.Parent = m
  -- the spire roof: stacked shrinking blue slabs (a stepped pyramid)
  local ry = by + 9.9; local rise = 10
  for k = 0, 7 do
    local w2 = (s + 1.8) * (1 - k / 8.4)
    part(m, "Roof", V3(w2, rise / 8 + 0.05, w2), cf * CF(0, ry + (k + 0.5) * rise / 8, 0), COL.roofB, M.Slate)
  end
  local top = ry + rise
  part(m, "Finial", V3(0.5, 3, 0.5), cf * CF(0, top + 1.2, 0), C(220, 180, 70), M.Metal)
  tagB(m, "bell", s, s, top, select(2, cf:ToEulerAnglesYXZ()))
  m.Parent = par
  return m
end
-- the windmill: a white round tower, a cap, four lattice sails on a hub facing local -Z (sails = Model "Sails", spins about its hub)
function W.windmill(par, cf)
  local m = Instance.new("Model"); m.Name = "Windmill"
  local base = part(m, "Base", V3(1.6, 17, 17), cf * CF(0, 0.8, 0) * ANG(0, 0, rad(90)), COL.stone2, M.Cobblestone, Enum.PartType.Cylinder); m.PrimaryPart = base
  local hgt = 30
  for i = 0, 5 do
    local r = 7.4 - i * 0.55
    local p = part(m, "Tower", V3(hgt / 6 + 0.05, r * 2, r * 2), cf * CF(0, 1.6 + (i + 0.5) * hgt / 6, 0) * ANG(0, 0, rad(90)), C(248, 246, 238), M.Plaster, Enum.PartType.Cylinder)
  end
  part(m, "Door", V3(3.2, 6, 0.6), cf * CF(0, 4.6, -7.3), COL.door2, M.WoodPlanks)
  window(m, cf, 0, 18, -6.3, 0.7, false)
  -- the cap (stacked discs, red)
  for i = 0, 3 do part(m, "Cap", V3(1.6, 9.6 - i * 2.2, 9.6 - i * 2.2), cf * CF(0, 1.6 + hgt + 0.8 + i * 1.5, 0) * ANG(0, 0, rad(90)), COL.roofR, M.Slate, Enum.PartType.Cylinder) end
  local hubP = cf * CF(0, 1.6 + hgt - 1, -5.6)
  local S = Instance.new("Model"); S.Name = "Sails"
  local hub = part(S, "Hub", V3(1.8, 2.2, 2.2), hubP * ANG(0, rad(90), 0), COL.timber, M.Wood, Enum.PartType.Cylinder)
  for k = 0, 3 do
    local a = k * pi / 2 + rad(20)
    local r = hubP * ANG(0, 0, a)
    part(S, "Spar", V3(0.7, 17, 0.7), r * CF(0, 8.8, -0.6), COL.timber, M.Wood)
    local cl = part(S, "Cloth", V3(4.2, 13, 0.2), r * CF(2.4, 10, -0.5), C(250, 246, 234), M.Fabric)
    for j = 0, 3 do part(S, "Lath", V3(4.4, 0.25, 0.3), r * CF(2.4, 4 + j * 4, -0.7), COL.timber2, M.Wood) end
  end
  S.PrimaryPart = hub; S:SetAttribute("Hub", hubP); S.Parent = m
  tagB(m, "mill", 15, 15, 1.6 + hgt + 6, select(2, cf:ToEulerAnglesYXZ()))
  m.Parent = par
  return m
end

-- ===== the town square =====
function W.square()
  local F = K.folder("Square", K.root())
  local S = K.O.sq
  -- paving: big slabs (cream, two tones) with a pale ring round the well
  local rng = Random.new(21)
  for x = -64, 64, 8 do
    for z = -48, 48, 8 do
      local p = part(F, "Slab", V3(7.9, 0.6, 7.9), CF(S + V3(x, 0.2, z)), (rng:NextNumber() < 0.5) and COL.paving or COL.paving2, M.Pavement)
    end
    task.wait()
  end
  -- the well
  part(F, "WellRing", V3(3, 9, 9), CF(S + V3(18, 1.5, 10)) * ANG(0, 0, rad(90)), COL.stone2, M.Cobblestone, Enum.PartType.Cylinder)
  local wtr = part(F, "WellWater", V3(0.2, 7.4, 7.4), CF(S + V3(18, 2.6, 10)) * ANG(0, 0, rad(90)), C(60, 120, 160), M.Glass, Enum.PartType.Cylinder); wtr.Transparency = 0.2
  for _, sx in ipairs({-1, 1}) do part(F, "WellPost", V3(0.7, 7, 0.7), CF(S + V3(18 + sx * 3.8, 4.5, 10)), COL.timber, M.Wood) end
  part(F, "WellRoof", V3(10, 0.6, 5.4), CF(S + V3(18, 8.4, 10)) * ANG(0, 0, 0), COL.roofB, M.Slate)
  -- the royal law board (north-west of the well, facing south): a gold-framed cream board with a painted cat, a crown seal, a measuring bar
  local LB = CF(S + V3(-22, 0, -10))
  W.LAWCF = LB * CF(0, 9.5, -0.4)
  for _, sx in ipairs({-1, 1}) do part(F, "LawPost", V3(1, 13, 1), LB * CF(sx * 6.4, 6.5, 0), COL.timber, M.Wood) end
  local bd = part(F, "LawBoard", V3(12, 8, 0.6), LB * CF(0, 9.5, 0), C(246, 236, 210), M.Wood)
  for _, y in ipairs({-4.1, 4.1}) do part(F, "LawFrame", V3(12.8, 0.6, 0.8), LB * CF(0, 9.5 + y, 0), C(222, 176, 62), M.Foil) end
  for _, x in ipairs({-6.1, 6.1}) do part(F, "LawFrame", V3(0.6, 8.6, 0.8), LB * CF(x, 9.5, 0), C(222, 176, 62), M.Foil) end
  part(F, "LawCrest", V3(2.4, 1.6, 0.5), LB * CF(0, 14.4, 0), C(222, 176, 62), M.Foil)
  for i = -1, 1 do part(F, "LawCrestPt", V3(0.5, 1.1, 0.5), LB * CF(i * 0.8, 15.6, 0), C(222, 176, 62), M.Foil) end
  -- whitewashed walls round the square for the chalk drawings (west wall: small doodles; north-east wall: the horse wall)
  W.WALLS = {}
  local function wallAt(name, cf, w, h, col)
    local p = part(F, name, V3(w, h, 2), cf * CF(0, h / 2, 0), col or C(246, 242, 232), M.Plaster)
    part(F, name .. "Cap", V3(w + 0.6, 0.8, 2.6), cf * CF(0, h + 0.4, 0), COL.stone2, M.Limestone)
    W.WALLS[name] = cf * CF(0, 0, -1.05)          -- the face (local -Z) at ground level
    return p
  end
  wallAt("DoodleWall", CF(S + V3(-58, 0, 26)) * ANG(0, -pi / 2, 0), 40, 9, C(188, 112, 90))
  wallAt("HorseWall", CF(S + V3(40, 0, -40)) * ANG(0, rad(-60), 0), 34, 12, C(118, 126, 138))
  wallAt("BirdWall", CF(S + V3(-30, 0, 44)) * ANG(0, pi, 0), 26, 9, C(104, 138, 178))
  -- market awnings (blue/white stripes), barrels, the hay wagon
  for i, p in ipairs({V3(-40, 0, -30), V3(42, 0, 18), V3(-44, 0, 6)}) do
    local cf = CF(S + p) * ANG(0, (i == 2) and -pi / 2 or pi / 2, 0)
    part(F, "Stall", V3(10, 3.2, 4), cf * CF(0, 1.6, 0), COL.timber2, M.WoodPlanks)
    for k = -2, 2 do part(F, "StallAwning", V3(2, 0.25, 5.6), cf * CF(k * 2, 7.6, 0.4) * ANG(rad(-14), 0, 0), (k % 2 == 0) and C(60, 100, 180) or C(250, 248, 240), M.Fabric) end
    for _, sx in ipairs({-1, 1}) do part(F, "StallPost", V3(0.5, 7.6, 0.5), cf * CF(sx * 4.8, 3.8, -1.8), COL.timber, M.Wood) end
    for k = -1, 1 do K.ball(F, "Produce", 1.0, (cf * CF(k * 2.6, 3.6, 0)).Position, ({C(220, 60, 50), C(250, 190, 60), C(120, 170, 70)})[k + 2], M.Fabric) end
  end
  local wag = workspace.Bank.Props:FindFirstChild("HayWagon")
  if wag then local wc = wag:Clone(); wc:PivotTo(CF(S + V3(30, 0, 30)) * ANG(0, rad(100), 0)); local cf2, sz2 = wc:GetBoundingBox(); wc:PivotTo(wc:GetPivot() + V3(0, -(cf2.Y - sz2.Y / 2) + S.Y, 0)); wc.Name = "HayWagon"; wc.Parent = F; W.WAGON = wc end
  return "square ok"
end

-- ===== the buildings round the square and along main street =====
local function rowHouse(par, i, cf, rng)
  local roofs = {COL.roofR, COL.roofB, COL.roofS, COL.roofR, COL.thatch}
  local walls = {COL.cream, COL.cream2, COL.cream3, C(236, 220, 200), C(240, 230, 206)}
  local doors = {COL.door, COL.door2, COL.door3}
  local r = roofs[rng:NextInteger(1, #roofs)]
  return W.house(par, cf, {name = "House" .. i, w = rng:NextInteger(14, 19), d = rng:NextInteger(11, 14), floors = rng:NextInteger(1, 3) == 1 and 1 or 2,
    wall = walls[rng:NextInteger(1, #walls)], roof = r, roofMat = (r == COL.thatch) and M.Grass or M.Slate, roofTex = (r == COL.thatch) and "thatch" or "roof", door = doors[rng:NextInteger(1, #doors)]})
end
function W.town()
  local F = K.folder("Town", K.root())
  F:ClearAllChildren()
  local rng = Random.new(77)
  local S = K.O.sq
  local n = 0
  local function add(p, yaw) n += 1; local m = rowHouse(F, n, CF(p) * ANG(0, yaw, 0), rng); if n % 3 == 0 then task.wait() end; return m end
  -- square: west side (facing east), east side (facing west), south side either side of main street (facing north)
  for _, z in ipairs({-34, -6, 46}) do add(S + V3(-76, 0, z), -pi / 2) end
  for _, z in ipairs({-30, 0, 34}) do add(S + V3(76, 0, z), pi / 2) end
  for _, x in ipairs({-44, -24, 26, 46}) do add(S + V3(x, 0, 64), 0) end
  -- main street: both sides, z 40..190 (not where our street joins at z 92..108 on the east)
  for _, z in ipairs({40, 70, 130, 160, 190}) do add(O + V3(-28, 0, z), -pi / 2) end
  for _, z in ipairs({40, 66, 136, 166, 192}) do add(O + V3(28, 0, z), pi / 2) end
  -- our street (east): our house, the bakery, two neighbours, the bell tower (south side), the windmill at the end
  W.ours(F, CF(K.O.ours) * ANG(0, pi, 0))
  W.bakery(F, CF(K.O.bakery) * ANG(0, pi, 0))
  add(O + V3(140, 0, 80), pi); add(O + V3(78, 0, 124), 0); add(O + V3(104, 0, 124), 0)
  W.bellTower(F, CF(K.O.bell))
  W.windmill(F, CF(K.O.mill) * ANG(0, pi / 2, 0))
  return "town ok, houses " .. n
end

-- ===== roads, fields, hedges, the pond, trees =====
local function roadSeg(F, a, b, w, col)
  local d = b - a; local L = d.Magnitude
  local p = part(F, "Road", V3(w, 0.3, L + 0.5), CFrame.lookAt((a + b) / 2, b) * CF(0, 0.15, 0), col or COL.path, M.Ground)
  return p
end
function W.roads()
  local F = K.folder("Roads", K.root())
  F:ClearAllChildren()
  roadSeg(F, O + V3(0, 0.05, 8), O + V3(0, 0.05, 205), 24)
  roadSeg(F, O + V3(12, 0.06, 102), O + V3(232, 0.06, 102), 16)
  -- the hill road: follow the ground from the end of main street over the crest
  local prev
  for z = 205, 900, 15 do
    local x = 14 * sin((z - 205) / 160)
    local p = O + V3(x, 0, z); p = V3(p.X, W.groundY(p.X, p.Z) + 0.05, p.Z)
    if prev then roadSeg(F, prev, p, 14) end
    prev = p
  end
  return "roads ok"
end
local function tree(F, p, s, rng)
  local y = W.groundY(p.X, p.Z)
  local base = V3(p.X, y, p.Z)
  part(F, "Trunk", V3(1.4 * s, 9 * s, 1.4 * s), CF(base + V3(0, 4.5 * s, 0)), C(110, 78, 50), M.Wood)
  for k = 1, 4 do
    local o = V3(rng:NextNumber(-2.5, 2.5), rng:NextNumber(0, 3), rng:NextNumber(-2.5, 2.5)) * s
    K.ball(F, "Leaves", rng:NextNumber(7, 9.5) * s, base + V3(0, 10 * s, 0) + o, (k % 2 == 0) and C(78, 138, 56) or C(98, 156, 64), M.LeafyGrass)
  end
end
function W.fields()
  local F = K.folder("Fields", K.root())
  F:ClearAllChildren()
  local rng = Random.new(9)
  -- crop strips south of the town (gold wheat and green rows) either side of the road, up to the foot of the ridge
  for i = 0, 11 do
    for _, side in ipairs({-1, 1}) do
      local x = side * (30 + i * 30)
      local col = (i % 3 == 0) and C(214, 186, 92) or ((i % 3 == 1) and C(124, 176, 70) or C(160, 190, 84))
      local z0, z1 = 215, 440
      for z = z0, z1 - 1, 45 do
        local zc = z + 22.5
        local y = W.groundY(O.X + x, O.Z + zc)
        local p = part(F, "Crop", V3(28, 0.6, 44), CF(O + V3(x, y + 0.25, zc)), col, (i % 3 == 0) and M.Grass or M.LeafyGrass)
      end
      -- a hedge along the strip's edge
      local hz = 215 + 112
      part(F, "Hedge", V3(2.4, 3, 225), CF(O + V3(x + side * 15, 1.4, hz)), C(70, 120, 50), M.LeafyGrass)
    end
    task.wait()
  end
  -- sheep in one field (white balls with dark heads)
  for k = 1, 10 do
    local p = O + V3(rng:NextNumber(-260, -120), 0, rng:NextNumber(240, 400)); local y = W.groundY(p.X, p.Z)
    K.ell(F, "Sheep", V3(3.2, 2.2, 2.2), CF(V3(p.X, y + 1.8, p.Z)) * ANG(0, rng:NextNumber(0, 6), 0), C(246, 244, 236), M.Fabric)
  end
  -- trees: along the roads, round the town, on the hills
  for k = 1, 70 do
    local a = rng:NextNumber(0, 2 * pi); local r = rng:NextNumber(260, 620)
    local p = O + V3(cos(a) * r, 0, sin(a) * r * 0.9 + 80)
    local q = p - O
    local onPlat = (V3(q.X, 0, q.Z) - V3(0, 0, -260)).Magnitude < 175
    local inTown = math.abs(q.X) < 120 and q.Z > -110 and q.Z < 235
    local onOurs = q.X > 0 and q.X < 250 and q.Z > 60 and q.Z < 145
    if math.abs(q.X) > 40 and not onPlat and not inTown and not onOurs then tree(F, p, rng:NextNumber(0.9, 1.6), rng) end
    if k % 10 == 0 then task.wait() end
  end
  for _, p in ipairs({V3(-110, 0, -110), V3(110, 0, -110), V3(-150, 0, -10), V3(160, 0, -20), V3(-70, 0, 210), V3(70, 0, 212), V3(250, 0, 150), V3(-260, 0, 120)}) do tree(F, O + p, 1.3, rng) end
  return "fields ok"
end
-- far mountains (rock, hazy) north and south-east, so every horizon has a feature
function W.far()
  for _, p in ipairs({V3(-700, -200, -2200), V3(0, -260, -2400), V3(800, -220, -2100), V3(1800, -300, -900), V3(-1900, -300, -600), V3(1600, -320, 1400), V3(-1500, -320, 1500)}) do
    fillBall(OT + p, 700, M.Rock)
    task.wait()
  end
  return "far ok"
end

function W.doodles()
  local X = require(RS:WaitForChild("CLFX"):Clone())
  local F = K.folder("Doodles", K.root()); F:ClearAllChildren()
  local sq = K.root():FindFirstChild("Square"); if not sq then return "no square" end
  local function face(name) local w = sq:FindFirstChild(name); return w.CFrame * CF(0, -w.Size.Y / 2, -w.Size.Z / 2 - 0.03), w end
  local list = {
    {"DoodleWall", "sun", -14, 6.2, 0.9}, {"DoodleWall", "flower", -9, 2.0, 0.9}, {"DoodleWall", "flower", -7, 2.2, 0.8}, {"DoodleWall", "house", 10, 3.0, 1.1},
    {"DoodleWall", "mouse", 13, 1.2, 0.6}, {"DoodleWall", "flower", 16, 2.0, 0.9},
    {"BirdWall", "flower", 7.5, 2.0, 0.9}, {"BirdWall", "sun", 9.5, 6.2, 0.7}, {"BirdWall", "house", -8, 3.0, 1.0}, {"BirdWall", "flower", -11, 2.0, 0.8},
    {"HorseWall", "flower", 11, 2.0, 0.9}, {"HorseWall", "sun", -12, 8.5, 0.8}, {"HorseWall", "mouse", -9, 1.2, 0.6},
  }
  for i, d in ipairs(list) do
    local fc = face(d[1])
    X.drawing(F, d[2], fc * CF(d[3], d[4], 0), d[5], {w = 0.22, seed = i})
  end
  -- doodles on the paving (flowers, a hopscotch-like ladder of houses, a sun)
  local S = K.O.sq
  for i, p in ipairs({V3(-30, 0.37, 30), V3(-36, 0.37, 18), V3(26, 0.37, -26), V3(8, 0.37, 36), V3(-12, 0.37, -30)}) do
    X.drawing(F, (i % 2 == 0) and "sun" or "flower", CF(S + p) * ANG(rad(90), 0, 0) * ANG(0, 0, rad(i * 50)), 1.1, {w = 0.24, seed = 20 + i})
  end
  return "doodles " .. #F:GetChildren()
end

-- every town building on ChalkLegs (re-run after a new model kit): attach, then lift building + rig so the rig Root (its ground) sits on the
-- town ground (M2 attach puts the Root standH below the building), and remember the Root as HomeRoot. Buildings must be at home first.
function W.legs()
  local CLg = require(RS:WaitForChild("ChalkLegs"))
  local n = 0
  for i, b in ipairs(K.root().Town:GetChildren()) do
    if b:IsA("Model") then
      local old = b:FindFirstChild("ChalkLegs")
      if old then
        local ok, rig = pcall(CLg.get, b)
        if ok and rig then pcall(function() rig:pose({draw = 0, stand = 0, walk = 0, t = 0}) end) end
        local hr = b:GetAttribute("HomeRoot"); local r = old:FindFirstChild("Root")
        if hr and r then b:PivotTo(hr * r.CFrame:Inverse() * b:GetPivot()) end
        pcall(function() rig:detach() end); old = b:FindFirstChild("ChalkLegs"); if old then old:Destroy() end
      end
      local ground = b:GetAttribute("HomeCF") or b:GetPivot()
      local ok, rig = pcall(CLg.attach, b, {seed = i * 7})
      if ok and rig then
        rig:pose({draw = 0, stand = 0, walk = 0, t = 0})
        local root = b.ChalkLegs.Root
        local gy = b.PrimaryPart and (b.PrimaryPart.Position.Y - b.PrimaryPart.Size.Y / 2) or ground.Position.Y
        if b.PrimaryPart and b.PrimaryPart.Name == "Pivot" then gy = b.PrimaryPart.Position.Y - 0.5 end
        b:PivotTo(b:GetPivot() + V3(0, gy - root.Position.Y, 0))
        rig:pose({draw = 0, stand = 0, walk = 0, t = 0})
        b:SetAttribute("HomeRoot", root.CFrame)
        n += 1
      end
      task.wait()
    end
  end
  return "legs " .. n
end

local STEPS = {"terrain", "plateau", "square", "town", "roads", "fields", "far", "doodles"}
W.STEPS = STEPS
function W.build(step) return W[step]() end
function W.buildAll() local r = {}; for _, s in ipairs(STEPS) do r[#r + 1] = W[s]() end; return table.concat(r, "; ") end
return W
