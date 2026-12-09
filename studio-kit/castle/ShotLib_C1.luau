-- ReplicatedStorage.ShotLib_C1 (Claude, 12-08): shots 1-16 of "DAY 1: THE LAST CASTLE".
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("CastleHelp"):Clone())
local M = H.M
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, eout = H.sm, H.lerp, H.eout
local function look(a, b) return CFrame.lookAt(a, b) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local BM, SIGN = H.BELL_MAX, H.SIGN
local CX, CZ, WY, GY = H.CX, H.CZ, H.WY, H.GY
local function maxRope(S, t, hang, swingArms)
  local h = S.act("Max"); if not h then return end
  H.place(h, BM + V3(0, hang or 0, 0), math.pi)
  M.idle(h, t, 0.3)
  local s = swingArms or 0
  H.arms(h, 168 - 6 * s, 164 + 4 * s, 18, 4)
  if (hang or 0) > 0 then M.over(h, {rh = {rad(-8), 0, 0}, lh = {rad(6), 0, 0}, rk = {rad(25), 0, 0}, lk = {rad(32), 0, 0}}) end
  return h
end
-- ===================== THE OOPS =====================
-- 1  0.00-2.26  "Day one, and, well..."  FRAME 0: Max hanging off the bell rope, bony hands all around, bell still swinging
L[1] = {t0 = 0.00, t1 = 2.26, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local z = eout(clamp(t / 0.55, 0, 1))
  local cam = V3(20017, 26, 124):Lerp(V3(20006.2, 5.0, 103.2), z) + V3(0.3 * sin(t * 1.3), 0.15 * sin(t * 1.7), 0)
  local h = maxRope(S, t, 0.9)
  if h then S.hface(h, "shocked"); M.lookAt(h, BM + V3(sin(t * 5) > 0 and 6 or -6, 3, 4), sm(1.05, 1.3, t)) end
  H.hands(S, t, 1, false)
  H.bell(0.28 * cos(t * 3.6) * (1 - 0.15 * t))
  local st = H.signTop(); H.pebbleAt(S, st, H.yaw(st, cam), {look = sin(t * 4) * 0.4, tilt = 0.2})
  if once(S, "fog") then H.warmFog(S) end
  return look(cam, BM + V3(1.2, 4.4, 0)), lerp(62, 52, z), 0.002
end, focus = function(t) return lerp(25, 11, sm(0, 0.55, t)) end, focusR = 6, far = 0.25}
-- 2  2.26-4.95  "I may have accidentally woken up a skeleton army."  worm's-eye at grave level, skeletons haul out, crane up to the rows
L[2] = {t0 = 2.26, t1 = 4.95, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local c = sm(3.6, 4.95, t)
  local cam = V3(19993.2, 2.9, 106.5):Lerp(V3(19992.0, 9.5, 111.5), c)
  H.hands(S, t, sm(2.3, 4.6, t), true, V3(19996, 2, 99))
  local spots = {{19996, 98, 2.35}, {19999.6, 101.5, 2.6}, {19992.4, 100.5, 2.85}, {20003.5, 104, 3.3}, {19989, 104, 3.5}}
  for i, sp in ipairs(spots) do
    local m = S.act("Sk" .. i)
    if m then
      local r = eout(sm(sp[3], sp[3] + 1.1, t))
      H.place(m, V3(sp[1], -4.6 * (1 - r), sp[2]), rad(180 + (i - 3) * 12))
      M.idle(m, t, i)
      H.arms(m, lerp(175, 120, r), lerp(170, 110, r), 25, 10)
      M.over(m, {waist = {rad(-20 * (1 - r)), 0, 0}, neck = {rad(-15 + 25 * r), rad(10 * sin(t * 3 + i)), 0}})
      if t > sp[3] and once(S, "d" .. i) then H.burst(S, i % 2 == 0 and "Dust" or "Dust2", V3(sp[1], 2.3, sp[2]), 60) end
    end
  end
  if once(S, "fog") then H.warmFog(S) end
  return look(cam, V3(19996.5, lerp(6.5, 4.5, c), 99)), lerp(64, 58, c), 0.004 * (1 - c)
end, focus = function() return 8 end, focusR = 6, far = 0.25}
-- 3  4.95-6.52  "In my defense, the sign said"  the sign: DO [leaf] RING, Pebble on top; slow push
L[3] = {t0 = 4.95, t1 = 6.52, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = H.signCam(11.2, 0.6, 1.5):Lerp(H.signCam(9.6, 0.5, 1.3), S.ease(k))
  H.bell(0); H.leaf(S, 0, t)
  local st = H.signTop(); H.pebbleAt(S, st, H.yaw(st, cam), {look = sin(t * 2) * 0.2})
  return look(cam, H.board().Position + V3(0, 1.0, 0)), 58
end, focus = function() return 10.4 end, focusR = 4, far = 0.4}
-- 4  6.52-7.84  "Do ring."  low under the bell: Max grins and yanks the rope; BONG
L[4] = {t0 = 6.52, t1 = 7.84, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(20008.2, 5.0, 97.4):Lerp(V3(20007.6, 5.2, 96.6), S.ease(k))
  local pull = sm(6.75, 7.0, t) - 0.6 * sm(7.0, 7.3, t) + 0.6 * sm(7.3, 7.55, t)
  local h = S.act("Max")
  if h then
    H.place(h, BM, math.pi); M.idle(h, t, 0.3)
    H.arms(h, lerp(110, 168, sm(6.55, 6.8, t)) - 30 * pull, lerp(100, 164, sm(6.6, 6.85, t)) - 30 * pull, 20 + 40 * pull, 4)
    M.over(h, {waist = {rad(-8 * pull), 0, 0}})
    S.hface(h, t < 6.75 and "derp2" or "derpO")
  end
  H.bell(0.32 * sin(clamp(t - 7.0, 0, 9) * 3.6) * sm(6.95, 7.1, t))
  H.leaf(S, 0, t)
  if t > 7.0 and once(S, "bong") then H.burst(S, "Spark", V3(20001, 11, 92), 20) end
  return look(cam, BM + V3(-0.6, 6.6, 0.2)), 62, 0.006 * sm(7.0, 7.05, t) * (1 - sm(7.1, 7.6, t))
end, focus = function() return 4.3 end, focusR = 4, far = 0.3}
-- 5  7.84-8.84  "Turns out,"  a gust blows the leaf off: DO NOT RING
L[5] = {t0 = 7.84, t1 = 8.84, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = H.signCam(4.3, 0.4, 0.2):Lerp(H.signCam(3.9, 0.35, 0.15), S.ease(k))
  H.leaf(S, sm(7.95, 8.6, t), t)
  local st = H.signTop(); H.pebbleAt(S, st, H.yaw(st, cam), {look = -0.5 * sm(8.0, 8.3, t), tilt = 0.3 * sm(8.0, 8.3, t)})
  local B = H.board().CFrame
  if t > 7.95 and once(S, "wind") then H.burst(S, "Wind", (B * CF(-3.4, -0.3, -1.0)).Position, 30) end
  return look(cam, B.Position + V3(0, 0.1, 0)), 44
end, focus = function() return 4.8 end, focusR = 3, far = 0.4}
-- 6  8.84-9.95  "there was a leaf on it."  Max deadpan, slowly lets go of the rope; hands behind him
L[6] = {t0 = 8.84, t1 = 9.95, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(20005.0, 6.4, 97.6)
  local h = S.act("Max")
  if h then
    H.place(h, BM, math.pi); M.idle(h, t, 0.3)
    local off = sm(9.2, 9.8, t)
    H.arms(h, lerp(166, 15, off), lerp(162, 12, off), lerp(18, 8, off), 4)
    S.hface(h, "overlooked"); M.lookAt(h, cam, 0.9)
  end
  H.hands(S, t, 1, false)
  H.bell(0.06 * sin(t * 3.6))
  if once(S, "fog") then H.warmFog(S) end
  return look(cam, BM + V3(0.2, 4.3, 0)), 44
end, focus = function() return 6.6 end, focusR = 3, far = 0.35}
-- ===================== THE CASTLE =====================
-- 7  9.95-11.72  "Welcome to the last castle standing."  extreme wide: the fort alone on the plain among smoking ruins of fallen castles
L[7] = {t0 = 9.95, t1 = 11.72, light = "sunset",
init = function(S) H.prepAll(S); H.clearAir() end,
update = function(t, k, S)
  -- world-building wide: the little fort alone on the plain, the smoking ruins of the castles that already fell, mountains all round
  local cam = V3(20330, 230, 420):Lerp(V3(20296, 212, 382), S.ease(k))
  H.gate(0); H.idleAll(S, t)
  return look(cam, V3(20000, 0, -20)), 70
end, focus = function() return 500 end, focusR = 300, far = 0.02}
-- 8  11.72-12.79  "I'm Captain Max."  low hero angle on the walkway; salute, the helmet slips over his eyes
L[8] = {t0 = 11.72, t1 = 12.79, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local mp = H.polar(25, 39.4, WY)
  local cam = H.polar(15.8, 38.8, WY + 2.3):Lerp(H.polar(16.9, 38.9, WY + 2.45), S.ease(k))
  local h = S.act("Max")
  if h then
    H.place(h, mp, H.yaw(mp, cam)); M.idle(h, t, 0.3); M.lookAt(h, cam, 0.9)
    local sal = sm(11.75, 11.95, t)
    H.arm(h, lerp(10, 132, sal), lerp(8, 128, sal), {waist = {rad(4), 0, 0}})
    H.helmet(h, sm(12.25, 12.38, t))
    if t < 12.3 then H.talk(S, h, t) else S.hface(h, "shocked") end
  end
  H.idleAll(S, t, {Max = true})
  return look(cam, mp + V3(0, 4.7, 0)), 50
end, focus = function() return 5.4 end, focusR = 6, far = 0.25}
-- 9  12.79-14.34  "This is Pebble. He's a snail."  macro at Pebble's eye level on the walkway
L[9] = {t0 = 12.79, t1 = 14.34, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local pp = H.polar(27.5, 39.6, WY)
  local cam = (pp + V3(-2.7, 2.3, -5.8)):Lerp(pp + V3(-2.4, 2.2, -5.1), S.ease(k))
  local yaw = H.yaw(pp, cam)
  H.pebbleAt(S, pp, yaw, {look = lerp(0.9, 0, sm(13.0, 13.4, t)), tilt = 0.15 * sm(13.7, 14.0, t)})
  local h = S.act("Max"); if h then H.place(h, H.polar(24, 39.2, WY), yaw); M.idle(h, t, 0.3) end
  return look(cam, pp + V3(0, 1.6, 0)), 44
end, focus = function() return 6.2 end, focusR = 2, far = 0.55}
-- 10  14.34-16.50  "Fourteen thousand, three hundred eighty of you"  high over the cheering crowd
L[10] = {t0 = 14.34, t1 = 16.50, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(19999, 27, 36):Lerp(V3(20002, 24.5, 33), S.ease(k))
  H.crowd(S, t, "cheer", 14.4, cam, V3(CX + 2, GY, CZ + 40))
  H.gate(0)
  return look(cam, V3(CX + 2, 3.5, CZ + 7)), 56
end, focus = function() return 30 end, focusR = 14, far = 0.15}
-- 11  16.50-18.17  "made it inside before the gate slammed shut."  low from inside: last villagers sprint in, the doors SLAM
L[11] = {t0 = 16.50, t1 = 18.17, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local slam = 17.42
  local close = sm(16.95, slam, t)
  H.gate(1 - close * close)
  for i = 1, 10 do
    local m = S.act("V" .. i)
    if m then
      local st = 16.4 + (i % 5) * 0.12 + math.floor((i - 1) / 5) * 0.18
      local a = V3(CX - 3 + (i % 5) * 1.5, 0, CZ + 52 + math.floor((i - 1) / 5) * 2.5)
      local b = V3(CX - 8 + (i % 5) * 2.6, 0, CZ + 31 + math.floor((i - 1) / 5) * 2)
      M.walk(m, t, st, st + 1.0, a, b, {y = GY + (m:GetAttribute("Hip") or 3), run = true})
    end
  end
  local cam0 = V3(20005.0, 7.4, 22.0)
  local zoom = eout(sm(slam, slam + 0.15, t)) * (1 - sm(slam + 0.3, slam + 0.8, t) * 0.4)
  local cam = cam0:Lerp(V3(20004.2, 7.8, 26.5), zoom * 0.7)
  if t > slam and once(S, "slam") then H.burst(S, "Dust", V3(CX, 2.5, 40.5), 90); H.burst(S, "Dust2", V3(CX, 8, 40.5), 40) end
  return look(cam, V3(CX, 7.4, 41.6)), 60, 0.02 * sm(slam, slam + 0.03, t) * (1 - sm(slam + 0.05, slam + 0.5, t))
end, focus = function() return 16 end, focusR = 10, far = 0.15}
-- 12  18.17-20.25  "If you follow this page, you're one of us."  Max points straight into the lens; villagers beside him
L[12] = {t0 = 18.17, t1 = 20.25, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local mp = H.polar(-18, 39.4, WY)
  local cam = (mp + V3(3.6, 2.4, -8.5)):Lerp(mp + V3(3.0, 2.3, -7.4), S.ease(k))
  local h = S.act("Max")
  if h then
    H.place(h, mp, H.yaw(mp, cam) + rad(18)); M.idle(h, t, 0.3)
    local pt = sm(18.3, 18.55, t)
    M.over(h, {rs = {rad(lerp(10, 72, pt)), 0, rad(-16 * pt)}, re = {rad(lerp(8, 4, pt)), 0, 0}, waist = {rad(-6 * pt), 0, 0}})
    H.talk(S, h, t); M.lookAt(h, cam, 0.8)
  end
  for i = 1, 3 do
    local m = S.act("V" .. i)
    if m then
      local p = H.polar(-18 - i * 3.2, 39.4, WY); H.place(m, p, H.yaw(p, cam) + rad(20))
      if t > 19.4 then M.gesture(m, t, "cheer", 19.45 + i * 0.06, {loop = true, seed = i}) else M.idle(m, t, i) end
    end
  end
  return look(cam, mp + V3(-0.6, 4.4, 0)), 46
end, focus = function() return 8.6 end, focusR = 4, far = 0.3}
-- 13  20.25-21.55  "Here's how we stay alive."  whip pan to the RULES board; Max slaps it
L[13] = {t0 = 20.25, t1 = 21.55, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local rb = H.WORLD.Dressing.RulesBoard:GetPivot()
  local board = rb.Position
  local cam = board + rb.LookVector * 12.6 + V3(0, 1.5, 0) - rb.RightVector * 0.6
  local whip = 1 - eout(sm(20.25, 20.5, t))
  local tgt = board + V3(0, 0.5, 0) + rb.RightVector * (14 * whip)
  local h = S.act("Max")
  if h then
    local mp = (rb * CF(-4.3, 0, -1.6)).Position; mp = V3(mp.X, GY, mp.Z)
    H.place(h, mp, H.yaw(mp, cam:Lerp(board, 0.5))); M.idle(h, t, 0.3)
    local slap = sm(20.62, 20.75, t) * (1 - 0.4 * sm(20.9, 21.2, t))
    H.arm(h, lerp(30, 95, slap), lerp(60, 10, slap), {waist = {0, rad(-25 * slap), 0}})
    H.talk(S, h, t); M.lookAt(h, cam, 0.7)
  end
  H.crowd(S, t, nil, nil, board)
  return look(cam, tgt), 54, 0.004 * sm(20.72, 20.75, t) * (1 - sm(20.8, 21.0, t))
end, focus = function() return 12.6 end, focusR = 5, far = 0.3}
-- 14  21.55-23.36  "One follow, one survivor."  a villager steps through the side door, "+1"
L[14] = {t0 = 21.55, t1 = 23.36, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local door = H.polar(-115, 42, 0)
  local inside = H.polar(-115, 35.5, 0); local out = H.polar(-115, 45.5, 0)
  local cam = H.polar(-100, 30, GY + 4.4):Lerp(H.polar(-104, 30.5, GY + 4.2), S.ease(k))
  local v = S.act("V1")
  if v then M.walk(v, t, 21.6, 22.6, out, inside, {y = GY + (v:GetAttribute("Hip") or 3)}); if t > 22.6 then S.face(v, "smile") end end
  for i = 2, 6 do local m = S.act("V" .. i); if m then local p = m:GetPivot().Position; H.place(m, V3(p.X, GY, p.Z), H.yaw(V3(p.X, 0, p.Z), door)); if t > 22.7 then M.gesture(m, t, "cheer", 22.75 + i * 0.05, {loop = true, seed = i}) else M.idle(m, t, i) end end end
  local plus = S.act("Plus1")
  if plus then
    local u = sm(22.45, 22.65, t)
    local vp = v and v:GetPivot().Position or inside
    if u > 0 then plus.CFrame = CF(vp + V3(0, 3.0 + 0.5 * sm(22.45, 23.3, t), 0), cam) * ANG(0, rad(180), 0); plus.Size = V3(3.0, 2.0, 0.05) * (0.4 + 0.6 * eout(u)) else plus.CFrame = CF(0, -300, 0) end
  end
  if t > 22.45 and once(S, "pop") then H.burst(S, "Spark", (v and v:GetPivot().Position or inside) + V3(0, 3.6, 0), 30) end
  return look(cam, (v and v:GetPivot().Position or inside):Lerp(door, 0.3) + V3(0, 2.4, 0)), 54
end, focus = function() return 8 end, focusR = 5, far = 0.3}
-- 15  23.36-25.16  "Every share makes our wall stronger."  villagers hammer a new log in; a glow ripples along the wall
L[15] = {t0 = 23.36, t1 = 25.16, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = H.polar(47, 35.2, GY + 9.6):Lerp(H.polar(50, 35.0, GY + 9.2), S.ease(k))
  local sweep = lerp(52, 114, sm(23.55, 24.85, t))
  for _, b in ipairs(S.stage:GetChildren()) do
    if b.Name == "Band" then
      local a = b:GetAttribute("A")
      local on = sm(a - 2, a, sweep)
      b.Transparency = 1 - on; b.Size = V3(b:GetAttribute("W"), 1.0 * (0.4 + 0.6 * on), 0.3)
      local glow = on > 0.02 and (sweep - a) < 7
      b.Material = glow and Enum.Material.Neon or Enum.Material.DiamondPlate
      b.Color = glow and Color3.fromRGB(255, 205, 90) or Color3.fromRGB(150, 152, 160)
    end
  end
  local sh = S.act("Shine")
  if sh then local p = H.polar(sweep, 41.0, 9.0); sh.CFrame = CF(p, V3(H.CX, 9.0, H.CZ)); sh.Transparency = (sweep <= 52.5 or sweep >= 113.5) and 1 or 0.6 end
  local i = math.floor((sweep - 52) / 9)
  if t > 23.6 and i >= 0 and once(S, "sp" .. i) then H.burst(S, "Spark", H.polar(sweep, 40.6, 9.0), 26) end
  H.crowd(S, t, "cheer", 23.9, cam, cam)
  return look(cam, H.polar(84, 41, GY + 5.4)), 58
end, focus = function() return 22 end, focusR = 12, far = 0.2}
-- 16  25.16-27.57  "Every save is one loaf of bread."  top-down on the bread crate: a loaf pops in
L[16] = {t0 = 25.16, t1 = 27.57, light = "sunset",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local c = H.CRATE
  local cam = (c + V3(2.8, 6.6, 4.6)):Lerp(c + V3(2.4, 6.0, 4.0), S.ease(k))
  H.loaves(t > 26.1 and 5 or 4)
  local D = H.WORLD.Dressing; local l5 = D:FindFirstChild("Loaf5")
  if l5 then
    if not l5:GetAttribute("CF") then l5:SetAttribute("CF", l5.CFrame) end
    local u = sm(26.1, 26.35, t); local b = 0.25 * sin(clamp((t - 26.35) * 14, 0, math.pi)) * (1 - sm(26.35, 26.6, t))
    H.setLoaf(l5, l5:GetAttribute("CF") * CF(0, 2.2 * (1 - u) * (1 - u) + b, 0) * ANG(0, rad(40) * (1 - u), 0))
  end
  if t > 26.3 and once(S, "pop") then H.burst(S, "Spark", c + V3(0, 3.4, 0.4), 30) end
  return look(cam, c + V3(0, 2.6, 0)), 46
end, focus = function() return 7.6 end, focusR = 3, far = 0.4}
return L
