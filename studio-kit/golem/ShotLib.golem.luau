-- ReplicatedStorage.ShotLib for "THE STONE GOLEM KNELT TO [ME.]" (Claude, 12-07). Story times from pkg/golem/word-timings.json.
local L = {}
local V3, CF = Vector3.new, CFrame.new
local rad, sin = math.rad, math.sin
local function look(a, b) return CFrame.lookAt(a, b) end
local function part(m, n) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d.Name == n then return d end end end
local hcache = {}
local function gHead(g) local p = hcache[g]; if not p then p = part(g, "Head"); hcache[g] = p end; return p and p.Position or V3(7911, 27, 0) end
local function headOf(m) local h = m:FindFirstChild("FaceHead") or m:FindFirstChild("Head"); return h.Position end
-- golem sitting on the gate; sleep 1 = head bowed
local function gSit(S, g, sleep, lift)
  S.gpose(g, {HindL = {rad(80), 0, rad(-6)}, HindR = {rad(80), 0, rad(6)}, HindLKnee = {rad(-75), 0, 0}, HindRKnee = {rad(-75), 0, 0},
    FrontL = {rad(28), 0, rad(8)}, FrontR = {rad(28), 0, rad(-8)}, FrontLKnee = {rad(-40), 0, 0}, FrontRKnee = {rad(-40), 0, 0},
    Neck = {rad(-26 * sleep + (lift or 0)), 0, 0}, Head = {rad(-8 * sleep), 0, 0}})
end
L.gSit = gSit; L.gHead = gHead; L.headOf = headOf
local function sleepGolem(S) local g = S.act("Golem"); if g then gSit(S, g, 1); S.golemGlow(g, 0) end; return g end
local function tap(S, m, k, a, b)  -- knight's right-arm tap between k=a..b
  local up = S.sm(a, a + (b - a) * 0.45, k); local down = S.sm(a + (b - a) * 0.45, b, k)
  S.pose(m, {rs = {rad(-110 * up + 40 * down), 0, rad(8)}, re = {rad(-20 * up), 0, 0}})
end
-- 1  0.00-2.69  FRAME 0: crash zoom from the sleeping golem down to the overlooked kid; knights gallop out under the gate
L[1] = {t0 = 0.00, t1 = 2.69, light = "sunrise_gold", need = {"Golem", "Hero", "Horse1", "Horse2"}, settle = 4,
update = function(t, k, S)
  local g, h = sleepGolem(S), S.act("Hero")
  S.hface(h, "overlooked"); S.pose(h, {neck = {rad(4), 0, 0}})
  local h1, h2 = S.act("Horse1"), S.act("Horse2")
  local x1 = 7905 + 31 * S.clamp((t + 0.3) / 2.9, 0, 1); local x2 = 7898 + 30 * S.clamp(t / 2.69, 0, 1)
  h1:PivotTo(CF(x1, 0, -4) * CFrame.Angles(0, rad(-90), 0)); h2:PivotTo(CF(x2, 0, 11) * CFrame.Angles(0, rad(-90), 0))
  S.creatureWalk(h1, t, 0.75, 15); S.creatureWalk(h2, t + 0.25, 0.75, 15)
  local gp = gHead(g)
  local x = S.ease(S.sm(0.06, 0.40, k))
  local aim = gp:Lerp(V3(7930, 11.5, 2.4), x)
  local V = S.lerp(12, 64, x) - 4 * S.sm(0.40, 1, k)
  local from = V3(7949.6 - 1.0 * S.sm(0.40, 1, k), 3.4, 4.7)
  return look(from, aim), V, 0.002 + 0.006 * S.sm(0.12, 0.25, k) * (1 - S.sm(0.25, 0.45, k))
end, focus = function() return 5.6 end, focusR = 3.5, far = 0.06}
-- 2  2.69-5.04  wide: the whole Arena, golem asleep on the far gate
L[2] = {t0 = 2.69, t1 = 5.04, light = "golden", need = {"Golem"},
update = function(t, k, S)
  sleepGolem(S)
  return look(V3(8042, 42, 64):Lerp(V3(8030, 37, 57), S.ease(k)), V3(7928, 8, 0)), 58, 0.0015
end, focus = function() return 120 end, focusR = 90, far = 0.05}
-- 3  5.04-6.01  "...last one standing." low angle on the sleeping stone face
L[3] = {t0 = 5.04, t1 = 6.01, light = "sunrise_gold", need = {"Golem"},
update = function(t, k, S)
  local g = sleepGolem(S); local gp = gHead(g)
  return look(gp + V3(13.5, -9.5, 4.5):Lerp(gp + V3(11, -8.6, 3.6), S.ease(k)), gp + V3(0, 0.4, 0)), 40, 0.0015
end, focus = function() return 16 end, focusR = 6, far = 0.3}
-- 4  6.01-7.83  "Knights pick their squires under him." the Captain taps Finn; golem on the gate behind
L[4] = {t0 = 6.01, t1 = 7.83, light = "golden", need = {"Golem", "Hero", "Captain", "TownKidFinn"},
update = function(t, k, S)
  sleepGolem(S)
  S.hface(S.act("Hero"), "overlooked")
  tap(S, S.act("Captain"), k, 0.1, 0.55)
  if k > 0.55 then S.face(S.act("TownKidFinn"), "smile") end
  return look(V3(7990.5, 4.6, 4.2):Lerp(V3(7989.5, 4.5, 4.4), S.ease(k)), V3(7966, 4.6, 8.0)), 58, 0.0018
end, focus = function() return 22 end, focusR = 12, far = 0.15}
-- 5  7.83-9.37  "Nobody ever picks me." medium on the kid; a knight walks past without looking
L[5] = {t0 = 7.83, t1 = 9.37, light = "golden", need = {"Hero", "Walker"},
update = function(t, k, S)
  local h = S.act("Hero"); S.hface(h, "overlooked")
  local w = S.act("Walker"); w:PivotTo(CF(7956.5 + 11 * k, w:GetPivot().Y, 7.2) * CFrame.Angles(0, rad(-90), 0)); S.walk(w, t, 0.55, 9)
  local hp = headOf(h)
  return look(hp + V3(0.5, 0.1, -5.6):Lerp(hp + V3(0.4, 0.05, -4.8), S.ease(k)), hp + V3(0, -0.35, 0)), 46, 0.0015
end, focus = function() return 5.2 end, focusR = 1.6, far = 0.35}
-- 6  9.37-11.49  "For five years..." time-lapse: the kid never moves while the sky runs from gold to night
L[6] = {t0 = 9.37, t1 = 11.49, light = "golden", need = {"Hero"},
update = function(t, k, S)
  sleepGolem(S); S.hface(S.act("Hero"), "overlooked")
  S.lerpLight("golden", "night_blue", S.sm(0.05, 0.95, k))
  return look(V3(7949.5, 2.2, 1.5), V3(7963, 3.6, 10.5)), 52, 0.001
end, focus = function() return 16 end, focusR = 8, far = 0.2}
-- 7  11.49-13.05  "...until the last torch went out." the torches die one by one around him
L[7] = {t0 = 11.49, t1 = 13.05, light = "night_blue", need = {"Hero", "TorchA", "TorchB", "TorchC"},
update = function(t, k, S)
  sleepGolem(S); S.hface(S.act("Hero"), "overlooked")
  for i, n in ipairs({"TorchA", "TorchB", "TorchC"}) do
    local on = k < 0.18 + i * 0.2
    local p = S.act(n); if p then local pe = p:FindFirstChildOfClass("ParticleEmitter"); if pe then pe.Enabled = on end; local l = p:FindFirstChild("TorchLight"); if l then l.Enabled = on end end
  end
  local hp = headOf(S.act("Hero"))
  return look(hp + V3(0.8, -1.8, -6.5):Lerp(hp + V3(0.6, -1.6, -5.8), S.ease(k)), hp + V3(0, -0.8, 0)), 52, 0.0012
end, focus = function() return 6.2 end, focusR = 3, far = 0.3}
-- 8  13.05-14.70  "The champion, the Dark Knight," low angle as he strides in
L[8] = {t0 = 13.05, t1 = 14.70, light = "golden", need = {"DK"},
update = function(t, k, S)
  local d = S.act("DK"); local y = d:GetPivot().Y
  d:PivotTo(CF(8004 - 6.5 * k, y, 2) * CFrame.Angles(0, rad(90), 0)); S.walk(d, t, 0.5, 7)
  local hp = headOf(d)
  return look(V3(7991, 0.9, 3.4), hp + V3(0, -0.4, 0)), 52, 0.002
end, focus = function(t, S) return (headOf(S.act("DK")) - V3(7991, 0.9, 3.4)).Magnitude end, focusR = 4, far = 0.4}
-- 9  14.70-16.88  "...picked the Prince with one tap on the shoulder." (staged wide)
L[9] = {t0 = 14.70, t1 = 16.88, light = "golden", need = {"DK", "Prince"},
update = function(t, k, S)
  sleepGolem(S)
  tap(S, S.act("DK"), k, 0.35, 0.8)
  S.face(S.act("Prince"), k > 0.75 and "smug" or "smile")
  return look(V3(8006.5, 3.4, 8.6):Lerp(V3(8005.6, 3.5, 8.5), S.ease(k)), V3(7997.6, 4.0, 8.4)), 54, 0.0016
end, focus = function() return 8.5 end, focusR = 4, far = 0.4}
-- 10 16.88-18.16  "Every other kid got picked," knights lead the kids away
L[10] = {t0 = 16.88, t1 = 18.16, light = "golden", need = {"Hero", "Silver", "Captain"},
update = function(t, k, S)
  sleepGolem(S); S.hface(S.act("Hero"), "overlooked")
  local pairsK = {{"Captain", "TownKidFinn"}, {"Silver", "TownKidPip"}, {"Azure", "TownKidNell"}, {"Crimson", "TownKidBea"}}
  for i, pr in ipairs(pairsK) do
    local kn, kd = S.act(pr[1]), S.act(pr[2])
    local dx, dz = 9 * k, -7 * k
    local base = 7968 + (i - 1) * 6
    if kn then kn:PivotTo(CF(base + dx, kn:GetPivot().Y, 7.0 + dz) * CFrame.Angles(0, rad(-130), 0)); S.walk(kn, t + i, 0.5, 8) end
    if kd then kd:PivotTo(CF(base + 0.8 + dx, kd:GetPivot().Y, 10 + dz) * CFrame.Angles(0, rad(-130), 0)); S.walk(kd, t + i, 0.6, 10) end
  end
  local b = S.act("Brick"); if b then b:PivotTo(CF(7992 + 8 * k, b:GetPivot().Y, 10 - 5 * k) * CFrame.Angles(0, rad(-120), 0)); S.walk(b, t, 0.6, 9) end
  return look(V3(7979, 15.5, -13):Lerp(V3(7978, 15, -12), S.ease(k)), V3(7976, 1, 9)), 58, 0.0015
end, focus = function() return 26 end, focusR = 14, far = 0.1}
-- 11 18.16-19.79  "...until the line was just me." high shot, one kid on an empty line
L[11] = {t0 = 18.16, t1 = 19.79, light = "golden", need = {"Hero"},
update = function(t, k, S)
  sleepGolem(S); S.hface(S.act("Hero"), "overlooked")
  return look(V3(7969, 22, 17):Lerp(V3(7972, 28, 19), S.ease(k)), V3(7965, 0, 10.2)), 46, 0.0012
end, focus = function() return 26 end, focusR = 10, far = 0.1}
-- 12 19.79-21.29  "Go home, stable boy," over the kid's shoulder at the Prince
L[12] = {t0 = 19.79, t1 = 21.29, light = "golden", need = {"Prince", "Hero", "DK"},
update = function(t, k, S)
  sleepGolem(S)
  local p = S.act("Prince"); S.face(p, "smug"); S.pose(p, {rs = {rad(-90 * S.sm(0, 0.3, k)), 0, rad(6)}})
  S.face(S.act("DK"), "smug")
  local pp = headOf(p)
  return look(V3(7959.4, 4.7, 11.9):Lerp(V3(7959.9, 4.65, 11.6), S.ease(k)), pp + V3(0, -0.2, 0)), 40, 0.0016
end, focus = function(t, S) return (headOf(S.act("Prince")) - V3(7959.6, 4.7, 11.8)).Magnitude end, focusR = 2.5, far = 0.4}
return L
