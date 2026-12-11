-- ReplicatedStorage.KDX (Claude, 12-10): CLIENT-side builders for the Ember shots. Astra's Ember + DragonSets run on the filming client (init of each shot); everything is parented to workspace.KDClient.
local RS = game:GetService("ReplicatedStorage")
local X = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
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
  local iron, cloth = Cc(150, 156, 168), Cc(70, 76, 96)
  local skin = Cc(240, 190, 150)
  local o = {Model = m, scale = scale, parts = {}}
  local function add(name, size, col, mat, shape) local p = sp(m, name, size * scale, col, mat, shape); return p end
  o.legL = add("LegL", V3(0.9, 2.2, 0.9), cloth); o.legR = add("LegR", V3(0.9, 2.2, 0.9), cloth)
  o.torso = add("Torso", V3(2, 2.2, 1.1), iron, Enum.Material.Metal)
  o.armL = add("ArmL", V3(0.8, 2.0, 0.8), iron, Enum.Material.Metal); o.armR = add("ArmR", V3(0.8, 2.0, 0.8), iron, Enum.Material.Metal)
  o.head = add("Head", V3(1.3, 1.3, 1.3), skin, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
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
function X.clear() X.fired = 0; X.lastT = 0; for _, o in ipairs(_G.KDX_LIVE) do pcall(function() o:destroy() end) end; _G.KDX_LIVE = {}; return clear0() end
function X.part(name, size, cf, col, mat, shape, tr)
  local p = sp(X.folder(), name, size, col, mat, shape); p.CFrame = cf; if tr then p.Transparency = tr end; return p
end
-- front wall of the furnace room (z = -49) with a small doorway; chalk drawings revealed by X.chalk(frac)
function X.frontWall(withDoor)
  local O = X.O.cut; local C = Color3.fromRGB
  local stone = C(176, 172, 168)
  local function w(x, y, z, sx, sy) X.part("FrontWall", V3(sx, sy, 3), CF(O.X + x, y, O.Z + z), stone, Enum.Material.Slate) end
  if withDoor then
    w(-31.5, 18.5, -49.5, 61, 37); w(34.5, 18.5, -49.5, 55, 37); w(3, 24.5, -49.5, 8, 25)
    X.part("DoorGlow", V3(8, 12, 0.3), CF(O.X + 3, 6, O.Z - 52.2), C(255, 244, 214), Enum.Material.Neon)
  else w(0, 18.5, -49.5, 130, 37) end
  X.h.chalk = {}
  local function line(a, b) local d = b - a; local p = X.part("Chalk", V3(0.35, 0.35, d.Magnitude), CFrame.lookAt((a + b) / 2, b), C(255, 255, 250), Enum.Material.Neon); p.Transparency = 1; X.h.chalk[#X.h.chalk + 1] = p end
  local z = O.Z - 47.9
  local sx, sy = O.X - 38, 22
  for k = 0, 11 do local a = k / 12 * math.pi * 2; line(V3(sx + math.cos(a) * 3, sy + math.sin(a) * 3, z), V3(sx + math.cos(a) * 6, sy + math.sin(a) * 6, z)) end
  for k = 0, 15 do local a = k / 16 * math.pi * 2; local a2 = (k + 1) / 16 * math.pi * 2; line(V3(sx + math.cos(a) * 3, sy + math.sin(a) * 3, z), V3(sx + math.cos(a2) * 3, sy + math.sin(a2) * 3, z)) end
  for r = 0, 2 do for k = 0, 5 do line(V3(O.X - 24 + k * 3, 14 - r * 3.2 + (k % 2) * 1.4, z), V3(O.X - 24 + (k + 1) * 3, 14 - r * 3.2 + ((k + 1) % 2) * 1.4, z)) end end
  for k = 0, 9 do local a = k / 10 * math.pi; local a2 = (k + 1) / 10 * math.pi; line(V3(O.X - 8 + math.cos(a) * 6, 25 + math.sin(a) * 3.5, z), V3(O.X - 8 + math.cos(a2) * 6, 25 + math.sin(a2) * 3.5, z)) end
  for _, q in ipairs({{-46, 4, -46, 9}, {-46, 9, -43, 12}, {-43, 12, -40, 9}, {-40, 9, -40, 4}, {-40, 4, -46, 4}}) do line(V3(O.X + q[1], q[2], z), V3(O.X + q[3], q[4], z)) end
  for k = 0, 8 do line(V3(O.X + 22 + k * 1.6, 8 + (k % 3) * 2, z), V3(O.X + 23.6 + k * 1.6, 10 + (k % 2) * 3, z)) end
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
  local rng = Random.new(5); local F = X.folder()
  local m = Instance.new("Model"); m.Name = "CloudSea"; m.Parent = F
  for i = 1, (n or 260) do
    local r = rng:NextNumber(30, 95)
    local p = sp(m, "Cloud", V3(r * 2.2, r * 0.9, r * 1.9), (white and Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(226, 236, 252), rng:NextNumber(0, 0.6)) or Color3.fromRGB(255, 244, 236):Lerp(Color3.fromRGB(255, 214, 190), rng:NextNumber(0, 0.5))), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
    p.CFrame = CF(center.X + rng:NextNumber(-1100, 1100), topY - r * 0.35 + rng:NextNumber(-12, 6), center.Z + rng:NextNumber(-1100, 1100))
    p.CastShadow = false
  end
  local floor = sp(m, "CloudFloor", V3(3000, 40, 3000), (white and Color3.fromRGB(246, 250, 255) or Color3.fromRGB(255, 232, 214)), Enum.Material.SmoothPlastic); floor.CFrame = CF(center.X, topY - 60, center.Z); floor.CastShadow = false
  return m
end
return X
