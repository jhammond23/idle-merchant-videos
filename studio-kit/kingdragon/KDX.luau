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
  local castle = Sets.castleCutaway(F, CF(X.O.cut))
  local ember = Ember.new(F, castle.Marks.Ember)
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
  local H = Sets.harbor(F, CF(X.O.hb))
  local o = {H = H}
  if not opts.noShip then o.ship = Sets.ironShip(F, H.Marks.Ship) end
  if not opts.noBoat then o.boat = Sets.firewoodBoat(F, H.Marks.Firewood) end
  local floor = H.Marks.DragonQuay.Position
  o.floor = floor
  o.fuel = o.boat and o.boat.Marks.Firewood.Position or (H.Marks.Firewood.Position + V3(0, 17, 0))
  if not opts.noEmber then
    o.E = Ember.new(F, CFrame.lookAt(floor, V3(o.fuel.X, floor.Y, o.fuel.Z)))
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
return X
