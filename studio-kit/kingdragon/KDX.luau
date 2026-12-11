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
return X
