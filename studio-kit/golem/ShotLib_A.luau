-- ReplicatedStorage.ShotLib_A (Claude, 12-07, v2 motion): shots 1-12 of "THE STONE GOLEM KNELT TO [ME.]"
-- People use Roblox's own animations through Motion (idle/walk/sit/point), creatures use distance-driven gaits.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("GolemHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin = math.rad, math.sin
local function look(a, b) return CFrame.lookAt(a, b) end
local gHead, headOf, sleepGolem = H.gHead, H.headOf, H.sleepGolem
local KIDS = {"TownKidFinn", "TownKidPip", "TownKidNell", "TownKidBea", "Brick", "Prince"}
local function acts(S, names) local t = {} for _, n in ipairs(names) do local m = S.act(n); if m then t[#t + 1] = m end end return t end
local function idleAll(S, t, names, skip)
  for i, n in ipairs(names) do if not (skip and skip[n]) then local m = S.act(n); if m then M.idle(m, t, i * 0.77) end end end
end
-- 1  0.00-2.69  FRAME 0: crash zoom from the sleeping golem down to the overlooked kid; knights gallop out under the gate
L[1] = {t0 = 0.00, t1 = 2.69, light = "sunrise_gold", need = {"Golem", "Hero", "Horse1", "Horse2"}, settle = 4,
init = function(S) M.preload(acts(S, {"Hero", "Rider1", "Rider2"}), {"idle", "sit"}) end,
update = function(t, k, S)
  S._t = t
  local g, h = sleepGolem(S), S.act("Hero")
  S.hface(h, "overlooked"); M.idle(h, t, 0.4); M.over(h, {neck = {rad(10), rad(-6), 0}})
  for i, nm in ipairs({"Horse1", "Horse2"}) do
    local hm = S.act(nm)
    local z = i == 1 and -1.5 or 9.5
    local x0 = i == 1 and 7902 or 7895
    local dist, v = M.drive(hm, t, -0.3 - (i - 1) * 0.2, 2.69, V3(x0, 0, z), V3(x0 + 31, 0, z), {face = rad(-90), y = 0})
    M.quad(S, hm, dist + i * 3.1, v, {size = 1})
    local r = S.act("Rider" .. i); if r then M.set(r, {sit = {0.2, 1}}); M.over(r, {waist = {rad(-10 + 4 * sin(dist * 0.7)), 0, 0}}) end
  end
  local gp = gHead(g)
  local x = S.ease(S.sm(0.06, 0.40, k))
  local aim = gp:Lerp(V3(7930, 14, 2.4), x)
  local V = S.lerp(12, 68, x) - 4 * S.sm(0.40, 1, k)
  local from = V3(7949.6 - 1.0 * S.sm(0.40, 1, k), 3.4, 4.7)
  return look(from, aim), V, 0.002 + 0.006 * S.sm(0.12, 0.25, k) * (1 - S.sm(0.25, 0.45, k))
end, focus = function() return 5.6 end, focusR = 3.5, far = 0.06}
-- 2  2.69-5.04  wide: the whole Arena, golem asleep on the far gate
L[2] = {t0 = 2.69, t1 = 5.04, light = "golden", need = {"Golem"},
update = function(t, k, S)
  S._t = t; sleepGolem(S)
  return look(V3(8042, 42, 64):Lerp(V3(8030, 37, 57), S.ease(k)), V3(7928, 8, 0)), 58, 0.0015
end, focus = function() return 120 end, focusR = 90, far = 0.05}
-- 3  5.04-6.01  "...last one standing." low angle on the sleeping stone face
L[3] = {t0 = 5.04, t1 = 6.01, light = "sunrise_gold", need = {"Golem"},
update = function(t, k, S)
  S._t = t
  local g = sleepGolem(S); local gp = gHead(g)
  return look((gp + V3(20, -15, 6.5)):Lerp(gp + V3(17, -13.5, 5.4), S.ease(k)), gp + V3(0, 0.8, 0)), 40, 0.0015
end, focus = function() return 25 end, focusR = 6, far = 0.3}
-- 4  6.01-7.83  "Knights pick their squires under him." the Captain steps up and taps Finn on the shoulder
L[4] = {t0 = 6.01, t1 = 7.83, light = "golden", need = {"Golem", "Hero", "Captain", "TownKidFinn"},
init = function(S) M.preload(acts(S, {"Hero", "Captain", "Silver", "Azure", "Crimson", table.unpack(KIDS)}), {"idle", "walk"}) end,
update = function(t, k, S)
  S._t = t; sleepGolem(S)
  local h = S.act("Hero"); S.hface(h, "overlooked")
  local cap, finn = S.act("Captain"), S.act("TownKidFinn")
  idleAll(S, t, KIDS, {TownKidFinn = true}); idleAll(S, t + 3, {"Silver", "Azure", "Crimson"})
  M.idle(h, t, 0.2); M.lookAt(h, headOf(cap), 0.7)
  M.walk(cap, t, 5.85, 6.75, V3(7968, 0, 6.2), V3(7968, 0, 7.4), {face = rad(180), a0 = 0.3, a1 = 0.45})
  local tk = (t - 6.75) / 0.95
  if tk > 0 then M.over(cap, H.tapSpec(math.clamp(tk, 0, 1), false, 60)) end
  M.lookAt(cap, headOf(finn) - V3(0, 0.6, 0), 0.8)
  M.idle(finn, t, 1.3); M.lookAt(finn, headOf(cap), 0.9)
  if t > 7.15 then S.face(finn, "smile") end
  for i, nm in ipairs({"Silver", "Azure", "Crimson"}) do local kn = S.act(nm); if kn then M.lookAt(kn, headOf(S.act(KIDS[i + 1])), 0.6) end end
  -- down the corridor between the knights and the kids: Captain and Finn in profile, the golem asleep above them
  return look(V3(7973.6, 4.5, 8.6):Lerp(V3(7973.0, 4.6, 8.6), S.ease(k)), V3(7966.8, 6.2, 8.6)), 62, 0.0018
end, focus = function() return 5.8 end, focusR = 2.5, far = 0.2}
-- 5  7.83-9.37  "Nobody ever picks me." medium on the kid; a knight walks past without looking
L[5] = {t0 = 7.83, t1 = 9.37, light = "golden", need = {"Hero", "Walker"},
init = function(S) M.preload(acts(S, {"Hero", "Walker", table.unpack(KIDS)}), {"idle", "walk"}) end,
update = function(t, k, S)
  S._t = t
  local h = S.act("Hero"); S.hface(h, "overlooked")
  idleAll(S, t, KIDS)
  local w = S.act("Walker")
  M.walk(w, t, 7.2, 9.9, V3(7952.5, 0, 7.2), V3(7968.5, 0, 7.2), {a0 = 0, a1 = 0})
  local hp = headOf(h)
  M.idle(h, t, 0.2)
  local hope = S.sm(0.15, 0.45, k) * (1 - S.sm(0.62, 0.9, k))
  M.lookAt(h, headOf(w), 0.25 + 0.55 * hope, -0.25 * (1 - hope))
  return look((hp + V3(0.5, 0.1, -5.6)):Lerp(hp + V3(0.4, 0.05, -4.8), S.ease(k)), hp + V3(0, -0.35, 0)), 46, 0.0015
end, focus = function() return 5.2 end, focusR = 1.6, far = 0.35}
-- 6  9.37-11.49  "For five years..." time-lapse: the kid never moves while the sky runs from gold to night
L[6] = {t0 = 9.37, t1 = 11.49, light = "golden", need = {"Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; sleepGolem(S)
  local h = S.act("Hero"); S.hface(h, "overlooked"); M.idle(h, t * 3, 0.2); M.over(h, {neck = {rad(-8), 0, 0}})
  S.lerpLight("golden", "night_blue", S.sm(0.05, 0.95, k))
  return look(V3(7949.5, 2.2, 1.5), V3(7963, 3.6, 10.5)), 52, 0.001
end, focus = function() return 16 end, focusR = 8, far = 0.2}
-- 7  11.49-13.05  "...until the last torch went out." the torches die one by one around him
L[7] = {t0 = 11.49, t1 = 13.05, light = "night_blue", need = {"Hero", "TorchA", "TorchB", "TorchC"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; sleepGolem(S)
  local h = S.act("Hero"); S.hface(h, "overlooked"); M.idle(h, t, 0.2); M.over(h, {neck = {rad(-6), 0, 0}})
  for i, n in ipairs({"TorchA", "TorchB", "TorchC"}) do
    local on = k < ({0.3, 0.5, 0.74})[i]
    local p = S.act(n); if p then local pe = p:FindFirstChildOfClass("ParticleEmitter"); if pe then pe.Enabled = on end; local l = p:FindFirstChild("TorchLight"); if l then l.Enabled = on; l.Brightness = (i == 3 and 0.8 or 0.42) * (1 + 0.18 * math.noise(t * 6, i)); l.Range = i == 3 and 12 or 9 end end
  end
  local hp = headOf(h)
  return look((hp + V3(0.8, -1.8, -6.5)):Lerp(hp + V3(0.6, -1.6, -5.8), S.ease(k)), hp + V3(0, -0.8, 0)), 52, 0.0012
end, focus = function() return 6.2 end, focusR = 3, far = 0.3}
-- 8  13.05-14.70  "The champion, the Dark Knight," low angle as he strides in and stops
L[8] = {t0 = 13.05, t1 = 14.70, light = "golden", need = {"DK"},
init = function(S) M.preload(acts(S, {"DK"}), {"idle", "walk"}) end,
update = function(t, k, S)
  S._t = t; sleepGolem(S)
  local d = S.act("DK")
  M.walk(d, t, 12.7, 14.55, V3(8007.5, 0, 2), V3(7998.5, 0, 2), {a0 = 0, a1 = 0.35})
  local hp = headOf(d)
  return look(V3(7991, 0.9, 3.4), hp + V3(0, -0.4, 0)), 52, 0.002
end, focus = function(t, S) return (headOf(S.act("DK")) - V3(7991, 0.9, 3.4)).Magnitude end, focusR = 4, far = 0.4}
-- 9  14.70-16.88  "...picked the Prince with one tap on the shoulder."
L[9] = {t0 = 14.70, t1 = 16.88, light = "golden", need = {"DK", "Prince"},
init = function(S) M.preload(acts(S, {"DK", "Hero", table.unpack(KIDS)}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; sleepGolem(S)
  local dk, pr = S.act("DK"), S.act("Prince")
  idleAll(S, t, KIDS, {Prince = true}); M.idle(S.act("Hero"), t, 0.2)
  M.idle(dk, t, 2.2); M.idle(pr, t, 0.9)
  local tk = (t - 14.95) / 1.25
  if tk > 0 then M.over(dk, H.tapSpec(math.clamp(tk, 0, 1), true, 58)) end
  M.lookAt(dk, headOf(pr) - V3(0, 0.6, 0), 0.8); M.lookAt(pr, headOf(dk), 0.9)
  S.face(pr, t > 15.75 and "smug" or "smile")
  return look(V3(8011.0, 4.4, 8.9):Lerp(V3(8010.0, 4.5, 8.7), S.ease(k)), V3(7998, 4.8, 8.3)), 54, 0.0016
end, focus = function() return 12.5 end, focusR = 5, far = 0.3}
-- 10 16.88-18.16  "Every other kid got picked," knights walk their squires off; Brick tags along
L[10] = {t0 = 16.88, t1 = 18.16, light = "golden", need = {"Hero", "Silver", "Captain"},
init = function(S) M.preload(acts(S, {"Hero", "Captain", "Silver", "Azure", "Crimson", table.unpack(KIDS)}), {"idle", "walk"}) end,
update = function(t, k, S)
  S._t = t; sleepGolem(S)
  local h = S.act("Hero"); S.hface(h, "overlooked"); M.idle(h, t, 0.2)
  local pairsK = {{"Captain", "TownKidFinn"}, {"Silver", "TownKidPip"}, {"Azure", "TownKidNell"}, {"Crimson", "TownKidBea"}}
  local dir = V3(5.5, 0, -4.3)
  for i, pr in ipairs(pairsK) do
    local base = 7968 + (i - 1) * 6
    local st = 16.55 + i * 0.07
    M.walk(S.act(pr[1]), t, st, st + 1.9, V3(base, 0, 7.6), V3(base, 0, 7.6) + dir * 1.25, {a0 = 0.15, a1 = 0, seed = i})
    M.walk(S.act(pr[2]), t, st + 0.05, st + 1.95, V3(base + 0.6, 0, 9.6), V3(base + 0.6, 0, 9.6) + dir * 1.25, {a0 = 0.15, a1 = 0, seed = i + 3})
  end
  M.walk(S.act("Brick"), t, 16.75, 18.7, V3(7992, 0, 10), V3(7992, 0, 10) + dir * 1.15, {a0 = 0.2, a1 = 0, seed = 7})
  M.idle(S.act("Prince"), t, 0.9)
  M.lookAt(h, headOf(S.act("TownKidPip")), 0.6)
  return look(V3(7979, 15.5, -13):Lerp(V3(7978, 15, -12), S.ease(k)), V3(7976, 1, 9)), 58, 0.0015
end, focus = function() return 26 end, focusR = 14, far = 0.1}
-- 11 18.16-19.79  "...until the line was just me." high shot, one kid on an empty line
L[11] = {t0 = 18.16, t1 = 19.79, light = "golden", need = {"Hero"},
init = function(S) M.preload(acts(S, {"Hero"}), {"idle"}) end,
update = function(t, k, S)
  S._t = t; sleepGolem(S)
  local h = S.act("Hero"); S.hface(h, "overlooked"); M.idle(h, t, 0.2); M.over(h, {neck = {rad(-10), 0, 0}})
  return look(V3(7969, 22, 17):Lerp(V3(7972, 28, 19), S.ease(k)), V3(7965, 0, 10.2)), 46, 0.0012
end, focus = function() return 26 end, focusR = 10, far = 0.1}
-- 12 19.79-21.29  "Go home, stable boy," over the kid's shoulder at the pointing Prince
L[12] = {t0 = 19.79, t1 = 21.29, light = "golden", need = {"Prince", "Hero", "DK"},
init = function(S) M.preload(acts(S, {"Prince", "Hero", "DK"}), {"idle", "point"}) end,
update = function(t, k, S)
  S._t = t; sleepGolem(S)
  local p = S.act("Prince"); S.face(p, "smug")
  M.gesture(p, t, "point", 19.55, {holdAt = 0.85, rate = 1.1, seed = 0.9})
  local d = S.act("DK"); S.face(d, "smug"); M.idle(d, t, 2.2)
  local h = S.act("Hero"); S.hface(h, "hurt"); M.idle(h, t, 0.2)
  local pp, hp = headOf(p), headOf(h)
  M.lookAt(p, hp, 0.8); M.lookAt(d, hp, 0.5)
  M.talk(p, t, "Prince")
  local dd = V3(pp.X - hp.X, 0, pp.Z - hp.Z).Unit; local side = V3(-dd.Z, 0, dd.X)
  local from = hp - dd * 2.8 + side * 1.0 + V3(0, 0.5, 0)
  S._fd12 = (pp - from).Magnitude
  return look(from:Lerp(from + dd * 0.45, S.ease(k)), pp + V3(0, -0.3, 0)), 44, 0.0016
end, focus = function(t, S) return S._fd12 or 8 end, focusR = 2.5, far = 0.4}
return L
