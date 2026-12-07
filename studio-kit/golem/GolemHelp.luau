-- ReplicatedStorage.GolemHelp (Claude, 12-07): helpers shared by the ShotLib_* parts.
local H = {}
local V3, CF = Vector3.new, CFrame.new
local rad, sin = math.rad, math.sin
local function look(a, b) return CFrame.lookAt(a, b) end
local function part(m, n) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d.Name == n then return d end end end
local hcache = {}
local function gHead(g) local p = hcache[g]; if not p then p = part(g, "Head"); hcache[g] = p end; return p and p.Position or V3(7914, 36, 0) end
local function headOf(m) local h = m:FindFirstChild("FaceHead") or m:FindFirstChild("Head"); return h.Position end
-- golem sitting on the gate; sleep 1 = head bowed
local function gSit(S, g, sleep, lift)
  S.gpose(g, {HindL = {rad(80), 0, rad(-6)}, HindR = {rad(80), 0, rad(6)}, HindLKnee = {rad(-75), 0, 0}, HindRKnee = {rad(-75), 0, 0},
    FrontL = {rad(28), 0, rad(8)}, FrontR = {rad(28), 0, rad(-8)}, FrontLKnee = {rad(-40), 0, 0}, FrontRKnee = {rad(-40), 0, 0},
    Neck = {rad(-26 * sleep + (lift or 0)), 0, 0}, Head = {rad(-8 * sleep), 0, 0}})
end
H.gSit = gSit; H.gHead = gHead; H.headOf = headOf; H.part = part
local function sleepGolem(S) local g = S.act("Golem"); if g then gSit(S, g, 1); S.golemGlow(g, 0) end; return g end
H.sleepGolem = sleepGolem
function H.tap(S, m, k, a, b, left)  -- knight's arm tap between k=a..b (right arm unless left)
  local up = S.sm(a, a + (b - a) * 0.45, k); local down = S.sm(a + (b - a) * 0.45, b, k)
  if left then S.pose(m, {ls = {rad(-110 * up + 40 * down), 0, rad(-8)}, le = {rad(-20 * up), 0, 0}})
  else S.pose(m, {rs = {rad(-110 * up + 40 * down), 0, rad(8)}, re = {rad(-20 * up), 0, 0}}) end
end

return H
