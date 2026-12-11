-- ReplicatedStorage.KDX (Claude, 12-10): CLIENT-side builders for the Ember shots. Astra's Ember + DragonSets run on the filming client (init of each shot); everything is parented to workspace.KDClient.
local RS = game:GetService("ReplicatedStorage")
local X = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local Dress = require(game:GetService("ReplicatedStorage"):WaitForChild("KDDress"))
local rad = math.rad
X.O = {cut = V3(47000, 0, 0), hb = V3(48000, 0, 0), stairs = V3(49000, 0, 0), forge = V3(50000, 0, 0), sky = V3(51000, 3000, 0), far = V3(52000, 0, 0)}
local bank = RS:WaitForChild("EmberStory")
local Ember = require(bank:WaitForChild("EmberDragon"):Clone())
local Sets = require(bank:WaitForChild("DragonSets"):Clone())
X.Ember, X.Sets = Ember, Sets
_G.KDX_LIVE = _G.KDX_LIVE or {}
function X.reg(o) table.insert(_G.KDX_LIVE, o); if type(o) == "table" and o.Seat then task.wait(2.5) end; return o end
local reg = X.reg
function X.clear()
  local f = workspace:FindFirstChild("KDClient"); if f then f:Destroy() end
  f = Instance.new("Folder"); f.Name = "KDClient"; f.Parent = workspace; X.F = f; X.h = {}
  return f
end
function X.folder() return X.F or X.clear() end
X.h = {}
-- frame 0: cutaway castle + coiled, chained Ember
function X.cutaway()
  local F = X.folder()
  local castle = reg(Sets.castleCutaway(F, CF(X.O.cut)))
  local ember = reg(Ember.new(F, castle.Marks.Ember))
  ember:coil():seek(2.45); ember:chainsAdd(6):seek(0.24); ember:glow(1.12):seek(0.65); castle:seek(1.35)
  X.h.castle, X.h.ember = castle, ember
  Dress.cut(F, X.O.cut)
  return castle, ember
end

local function P3(a, b, c) return V3(a, b, c) end
-- harbor world: harbor + iron ship + firewood boat (+ Ember standing on the dragon quay, facing the boat)
-- opts: noEmber, noShip, noBoat
function X.harbor(opts)
  opts = opts or {}
  local F = X.folder()
  local H = reg(Sets.harbor(F, CF(X.O.hb)))
  local o = {H = H}
  if not opts.noShip then o.ship = reg(Sets.ironShip(F, H.Marks.Ship)) end
  if not opts.noBoat then o.boat = reg(Sets.firewoodBoat(F, H.Marks.Firewood)) end
  local floor = H.Marks.DragonQuay.Position
  o.floor = floor
  o.fuel = o.boat and o.boat.Marks.Firewood.Position or (H.Marks.Firewood.Position + V3(0, 17, 0))
  if not opts.noEmber then
    o.E = reg(Ember.new(F, CFrame.lookAt(floor, V3(o.fuel.X, floor.Y, o.fuel.Z))))
  end
  X.h.H, X.h.ship, X.h.boat, X.h.E = H, o.ship, o.boat, o.E
  Dress.harbor(F, X.O.hb)
  return o
end
-- ===== soldier: light client-side figure (10 parts) with a tall plume =====
local function sp(par, name, size, col, mat, shape)
  local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
  p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = true
  if shape then p.Shape = shape end; p.Parent = par; return p
end
local Cc = Color3.fromRGB
local PLUMES = {Cc(235, 50, 50), Cc(255, 245, 235), Cc(235, 50, 50), Cc(250, 190, 40)}
-- returns object with :set(cf, a) where a = {l=legswing, r=armswing, tilt=...}; root cf at the pelvis centre, facing -Z
function X.soldier(par, idx, scale)
  scale = scale or 1
  local m = Instance.new("Model"); m.Name = "Soldier" .. idx
  local TUN = {Cc(64, 78, 120), Cc(110, 44, 52), Cc(54, 96, 80), Cc(96, 84, 60), Cc(80, 60, 110), Cc(60, 70, 74)}
  local IRON = {Cc(150, 156, 168), Cc(128, 134, 146), Cc(170, 170, 176), Cc(112, 118, 128)}
  local SK = {Cc(240, 190, 150), Cc(206, 150, 112), Cc(150, 104, 76), Cc(255, 214, 180), Cc(112, 76, 56)}
  local iron, cloth = IRON[idx % #IRON + 1], TUN[idx % #TUN + 1]
  local skin = SK[(idx * 3) % #SK + 1]
  local o = {Model = m, scale = scale, parts = {}}
  local function add(name, size, col, mat, shape) local p = sp(m, name, size * scale, col, mat, shape); return p end
  o.legL = add("LegL", V3(0.9, 2.2, 0.9), cloth, Enum.Material.Fabric); o.legR = add("LegR", V3(0.9, 2.2, 0.9), cloth, Enum.Material.Fabric)
  o.torso = add("Torso", V3(2, 2.2, 1.1), iron, Enum.Material.Metal)
  o.armL = add("ArmL", V3(0.8, 2.0, 0.8), iron, Enum.Material.Metal); o.armR = add("ArmR", V3(0.8, 2.0, 0.8), iron, Enum.Material.Metal)
  o.head = add("Head", V3(1.3, 1.3, 1.3), skin, Enum.Material.Leather, Enum.PartType.Ball)
  o.helm = add("Helm", V3(1.6, 1.3, 1.6), iron, Enum.Material.Metal, Enum.PartType.Ball)
  o.plume = add("Plume", V3(0.35, 2.6, 1.2), PLUMES[idx % #PLUMES + 1], Enum.Material.Fabric)
  o.sash = add("Sash", V3(2.05, 0.4, 1.15), PLUMES[(idx + 2) % #PLUMES + 1], Enum.Material.Fabric)
  m.Parent = par
  function o:set(cf, a)
    a = a or {}
    local s = self.scale
    local function put(p, off) p.CFrame = cf * off end
    local l, r = a.l or 0, a.r or 0
    put(self.legL, CF(-0.5 * s, 0, 0) * ANG(l, 0, 0) * CF(0, -1.1 * s, 0)); put(self.legR, CF(0.5 * s, 0, 0) * ANG(-l, 0, 0) * CF(0, -1.1 * s, 0))
    put(self.torso, CF(0, 1.1 * s, 0)); put(self.sash, CF(0, 1.4 * s, 0))
    local ra = a.armUp
    put(self.armL, CF(-1.4 * s, 2.0 * s, 0) * ANG(a.armL or -r, 0, 0) * CF(0, -1.0 * s, 0)); put(self.armR, CF(1.4 * s, 2.0 * s, 0) * ANG(a.armR or r, 0, 0) * CF(0, -1.0 * s, 0))
    put(self.head, CF(0, 2.95 * s, 0)); put(self.helm, CF(0, 3.2 * s, 0)); put(self.plume, CF(0, 4.5 * s, 0.1 * s) * ANG(a.plumeTilt or 0.12, 0, 0))
  end
  o:set(CF(0, 3, 0))
  return o
end
-- ===== cue scheduler: list = {{t, function(E)}...} sorted; fires each once when lt >= t, then E:seek(time since last cue) =====
function X.cues(E, list, lt, pre)
  local n = X.fired or 0
  while n < #list and lt >= list[n + 1][1] do n = n + 1; list[n][2](E); X.lastT = list[n][1] end
  X.fired = n
  if n == 0 then E:seek(pre or 0) else E:seek(lt - X.lastT) end
end
local clear0 = X.clear
function X.clear() Dress.stop(); X.fired = 0; X.lastT = 0; for _, o in ipairs(_G.KDX_LIVE) do pcall(function() o:destroy() end) end; _G.KDX_LIVE = {}; return clear0() end
function X.part(name, size, cf, col, mat, shape, tr)
  local p = sp(X.folder(), name, size, col, mat, shape); p.CFrame = cf; if tr then p.Transparency = tr end; return p
end
-- front wall of the furnace room (z = -49): rough stone blocks, a small doorway, and a COLOURED chalk mural revealed by X.chalk(frac)
function X.frontWall(withDoor)
  local O = X.O.cut; local C = Color3.fromRGB
  local mortar = C(74, 66, 62)
  local function w(x, y, z, sx, sy) X.part("FrontWall", V3(sx, sy, 3), CF(O.X + x, y, O.Z + z), mortar, Enum.Material.Slate) end
  if withDoor then
    w(-31.5, 18.5, -49.5, 61, 37); w(34.5, 18.5, -49.5, 55, 37); w(3, 24.5, -49.5, 8, 25)
    X.part("DoorGlow", V3(8, 12, 0.3), CF(O.X + 3, 6, O.Z - 52.2), C(255, 244, 214), Enum.Material.Neon)
  else w(0, 18.5, -49.5, 130, 37) end
  -- stone blocks, offset courses, varied colours (the mortar shows between them)
  local PAL = {C(168, 158, 148), C(150, 142, 136), C(184, 172, 156), C(138, 130, 126), C(176, 164, 150), C(158, 148, 142)}
  local rng = Random.new(21)
  local zf = O.Z - 48.0
  local row = 0
  local y = 0
  while y < 36.5 do
    local h = rng:NextNumber(3.7, 4.5); local x = -62 + ((row % 2) * 4.0)
    while x < 62 do
      local wd = rng:NextNumber(6.5, 10.5)
      local cx, cy = x + wd / 2, y + h / 2
      local inDoor = withDoor and (cx + wd / 2 > -1.5) and (cx - wd / 2 < 7.5) and (cy - h / 2 < 12.2)
      if not inDoor then
        local p = X.part("Block", V3(wd - 0.45, h - 0.45, 0.7), CF(O.X + cx, cy, zf + 0.15), PAL[rng:NextInteger(1, #PAL)], Enum.Material.Cobblestone)
      end
      x = x + wd
    end
    y = y + h; row = row + 1
  end
  if withDoor then   -- stone arch trim round the doorway
    X.part("DoorTrim", V3(1.2, 13, 1.2), CF(O.X - 1.6, 6.5, zf + 0.95), C(120, 96, 76), Enum.Material.Wood)
    X.part("DoorTrim", V3(1.2, 13, 1.2), CF(O.X + 7.6, 6.5, zf + 0.95), C(120, 96, 76), Enum.Material.Wood)
    X.part("DoorTrim", V3(10.4, 1.4, 1.2), CF(O.X + 3, 13, zf + 0.95), C(120, 96, 76), Enum.Material.Wood)
  end
  -- the mural: each element is a group of parts; X.chalk(frac) reveals them in order (sun, sea, boat, clouds, houses, birds)
  X.h.chalk = {}
  local z = zf + 0.78
  local function el(name, size, cf, col, shape)
    local p = X.part(name, size, cf, col, Enum.Material.SmoothPlastic, shape); p.Transparency = 1; p.CastShadow = false
    X.h.chalk[#X.h.chalk + 1] = p; return p
  end
  local function bar(a, b, wd, col)
    local d = b - a; el("Chalk", V3(wd, 0.35, d.Magnitude), CFrame.lookAt((a + b) / 2, b), col)
  end
  local YEL, ORG, BLU, LBL, WHT, RED, GRN, BRN, PNK = C(255, 218, 64), C(255, 150, 40), C(60, 140, 235), C(130, 190, 250), C(250, 250, 245), C(232, 70, 60), C(90, 190, 96), C(150, 96, 54), C(250, 140, 170)
  -- sun (far left, big)
  local sx, sy = O.X - 40, 25
  el("ChalkSun", V3(0.35, 9, 9), CF(sx, sy, z) * ANG(0, math.rad(90), 0), YEL, Enum.PartType.Cylinder)
  for k = 0, 11 do local a = k / 12 * math.pi * 2; bar(V3(sx + math.cos(a) * 6, sy + math.sin(a) * 6, z), V3(sx + math.cos(a) * 9.6, sy + math.sin(a) * 9.6, z), 0.9, ORG) end
  -- waves: three rows of blue zigzags
  for r = 0, 2 do for k = 0, 7 do
    local x0 = O.X - 30 + k * 3.4
    bar(V3(x0, 12.2 - r * 3.4, z), V3(x0 + 1.7, 14.0 - r * 3.4, z), 0.8, (r == 1) and LBL or BLU); bar(V3(x0 + 1.7, 14.0 - r * 3.4, z), V3(x0 + 3.4, 12.2 - r * 3.4, z), 0.8, (r == 1) and LBL or BLU)
  end end
  -- boat on the waves
  local bx, by = O.X - 18, 15.2
  el("Hull", V3(7.5, 1.6, 0.35), CF(bx, by, z), BRN); el("Hull", V3(5.6, 1.0, 0.35), CF(bx, by - 0.9, z), BRN)
  el("Mast", V3(0.35, 7, 0.35), CF(bx, by + 4.4, z), BRN)
  el("Sail", V3(3.6, 5.2, 0.3), CF(bx + 1.9, by + 4.6, z), WHT); el("SailB", V3(2.8, 3.6, 0.3), CF(bx - 1.6, by + 3.8, z), RED)
  -- clouds (white puffs) and a few birds
  for _, c in ipairs({{-10, 28}, {2, 31}, {12, 27}}) do
    for i = 0, 3 do el("Cloud", V3(4.8 - i * 0.4, 2.8 + (i % 2) * 0.7, 0.35), CF(O.X + c[1] + (i - 1.5) * 2.7, c[2] + (i % 2) * 0.9, z), WHT, Enum.PartType.Ball) end
  end
  for _, b in ipairs({{-2, 22}, {6, 24.5}, {16, 22.5}}) do bar(V3(O.X + b[1] - 1.2, b[2] + 0.6, z), V3(O.X + b[1], b[2], z), 0.4, C(40, 40, 50)); bar(V3(O.X + b[1], b[2], z), V3(O.X + b[1] + 1.2, b[2] + 0.6, z), 0.4, C(40, 40, 50)) end
  -- houses and trees (left of the door and right), little chalk village
  local function house(hx, hy, wd, ht, roof, wall)
    el("HouseWall", V3(wd, ht, 0.35), CF(hx, hy + ht / 2, z), wall)
    el("HouseRoof", V3(wd * 1.25, ht * 0.5, 0.3), CF(hx, hy + ht + ht * 0.22, z), roof)
    el("HouseDoor", V3(wd * 0.28, ht * 0.5, 0.3), CF(hx, hy + ht * 0.25, z - 0.05), BRN)
    el("HouseWin", V3(wd * 0.22, wd * 0.22, 0.3), CF(hx + wd * 0.28, hy + ht * 0.62, z - 0.05), YEL)
  end
  house(O.X - 46, 3, 6, 5, RED, PNK); house(O.X - 38, 3, 5, 4, BLU, WHT)
  house(O.X + 18, 3, 7, 6, RED, YEL); house(O.X + 28, 3, 5.5, 5, GRN, WHT); house(O.X + 38, 3, 7, 5.5, BLU, PNK)
  for _, tx in ipairs({O.X - 31, O.X + 46}) do el("TreeTrunk", V3(0.8, 3, 0.3), CF(tx, 4.5, z), BRN); el("TreeTop", V3(4.6, 4.6, 0.3), CF(tx, 8, z), GRN, Enum.PartType.Ball) end
  -- a chalk sun-in-the-corner flower row
  for i = 0, 5 do el("Flower", V3(1.2, 1.2, 0.3), CF(O.X + 8 + i * 1.8, 2.2 + (i % 2) * 0.6, z), (i % 2 == 0) and PNK or YEL, Enum.PartType.Ball) end
end
function X.chalk(frac) local c = X.h.chalk; if not c then return end; local n = math.floor(frac * #c + 0.5); for i, p in ipairs(c) do p.Transparency = (i <= n) and 0 or 1 end end
function X.puff(pos, col, n, size, life)
  local p = sp(X.folder(), "Puff", V3(0.3, 0.3, 0.3), col or Color3.fromRGB(70, 70, 70)); p.Transparency = 1; p.CFrame = CF(pos)
  local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Rate = 0; e.Color = ColorSequence.new(col or Color3.fromRGB(70, 70, 70))
  e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, size or 1.5), NumberSequenceKeypoint.new(1, (size or 1.5) * 3)})
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
  e.Lifetime = NumberRange.new(life or 1, (life or 1) * 1.6); e.Speed = NumberRange.new(2, 8); e.SpreadAngle = Vector2.new(180, 180); e.Parent = p; e:Emit(n or 20); return p
end
function X.flame(parent, size)
  local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/fire_main.dds"; e.Rate = 40; e.LightEmission = 1
  e.Color = ColorSequence.new(Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 80, 20))
  e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, size or 1), NumberSequenceKeypoint.new(1, 0)})
  e.Lifetime = NumberRange.new(0.4, 0.8); e.Speed = NumberRange.new(2, 5); e.SpreadAngle = Vector2.new(15, 15); e.EmissionDirection = Enum.NormalId.Top; e.Parent = parent; return e
end
function X.splash(pos, n)
  local p = sp(X.folder(), "Splash", V3(0.3, 0.3, 0.3), Color3.new(1, 1, 1)); p.Transparency = 1; p.CFrame = CF(pos)
  local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Rate = 0; e.Color = ColorSequence.new(Color3.fromRGB(235, 248, 255))
  e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.5), NumberSequenceKeypoint.new(1, 6)})
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
  e.Lifetime = NumberRange.new(0.8, 1.4); e.Speed = NumberRange.new(14, 30); e.SpreadAngle = Vector2.new(35, 35); e.EmissionDirection = Enum.NormalId.Top; e.Acceleration = V3(0, -40, 0); e.Parent = p; e:Emit(n or 30)
  return p
end
function X.act(S, n) return S.stage:FindFirstChild(n, true) end

-- forge (Astra): blacksmiths hammer the giant link
function X.forge()
  local F = X.folder(); local set = reg(Sets.forge(F, CF(X.O.forge))); X.h.forge = set; return set
end
-- spiral stairs (Astra) + helix math: s in 0..1 from the cellar landing (0) to the top landing (1)
function X.stairs()
  local F = X.folder(); local set = reg(Sets.spiralStairs(F, CF(X.O.stairs))); X.h.stairs = set; return set
end
function X.helix(s)
  local y = 0.4 + s * 42.8
  local th = rad(43.6 + (y - 2.1) / 2.7 * 49.8)
  local O = X.O.stairs
  local pos = V3(O.X + 11.2 * math.cos(th), O.Y + y + 0.4, O.Z + 11.2 * math.sin(th))
  local tan = V3(math.sin(th), 0, -math.cos(th))   -- going DOWN
  return pos, tan
end
-- big cloud sea: white puffs, peach-lit
function X.cloudSea(center, topY, n, white)
  return Dress.sky(X.folder(), center, topY, n, white)
end
return X
