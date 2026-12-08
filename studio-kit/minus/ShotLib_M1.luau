-- ReplicatedStorage.ShotLib_M1 (Claude, 12-08): shots 1-25 of "MY MINUS ONE SWORD BROKE THEM ALL."
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("MinusHelp"):Clone())
local M = H.M
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp = H.sm, H.lerp
local function look(a, b) return CFrame.lookAt(a, b) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local HP, OP = H.HERO_P, H.OPP_P
local W90, E90 = rad(-90), rad(90)
-- every shot: background people, hero tag, crowd faces
local function common(S, t, cam, o)
  o = o or {}
  local skip = {Hero = true}
  if o.skip then for k in pairs(o.skip) do skip[k] = true end end
  H.idleAll(S, t, skip)
  local g = S.act("Grandma"); if g and not (o.skip and o.skip.Grandma) then H.place(g, H.GRAN, 0) end
  local k = S.act("King"); if k and not (o.skip and o.skip.King) then H.place(k, H.LOGE, rad(180)) end
  local p = S.act("Prince"); if p and not (o.skip and o.skip.Prince) then H.place(p, V3(8011, 0, 39), 0); S.face(p, "smug") end
  for i = 1, 10 do local f = S.act("Fan" .. i); if f and not (o.skip and o.skip.Fans) then f:SetAttribute("Ph", i * 0.71) end end
  local h = S.act("Hero")
  if h and not o.noHero then
    if o.hero then H.place(h, o.hero[1], o.hero[2]) end
    if not o.heroAnim then M.idle(h, t, 0.3) end
  end
  if h and o.tag ~= false then
    H.swordTag(S, "HTag", h, cam, o.tagShow or 1, o.tagPop or 0, o.tagLift or 1.4)
    H.glitch(S, "HTag", t, o.glitch or 0.6)
  end
  return h
end
local function fans(S, t, cam, mode, ts, lookAt, raise, tags)
  H.fence(S, t, mode, ts, lookAt, raise)
  if tags then H.fenceTags(S, cam, 1, t) end
end
local function champ(S, pos, yaw) local c = S.act("Champion"); if c then H.place(c, pos, yaw) end; return c end
-- ===================== THE RULE =====================
-- 1  0.00-2.89  "In this town, a tag floats over every sword."  FRAME 0: crash down onto the kid's red -1 among a whole arena of tags
L[1] = {t0 = 0.0, t1 = 2.89, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local e = H.eout(clamp(t / 1.15, 0, 1))
  local camFrom, camTo = V3(8004, 15, 30), V3(7994.0, 4.2, 9.8)
  local cam = camFrom:Lerp(camTo, e) + V3(0.6 * sm(1.2, 2.89, t), 0.3 * sm(1.2, 2.89, t), -0.8 * sm(1.2, 2.89, t))
  local h = common(S, t, cam, {hero = {HP, 0}, heroAnim = true, tagLift = 1.5})
  if h then M.idle(h, t, 0.3); H.arm(h, 62, 25); S.hface(h, "determined") end
  local c = champ(S, V3(7998.5, 0, -20), rad(180))
  if c then M.idle(c, t, 0.9); H.arm(c, 148, 10); S.face(c, "smug"); H.swordTag(S, "CTagGold", c, cam, 1, 0, 1.4) end
  fans(S, t, cam, nil, nil, V3(7997, 3, 4), 138, true)
  H.crowdTags(S, cam, 1, nil, 0, t)
  local tgt = V3(7998.0, 5.2, 0.5):Lerp(V3(7998.2, 5.6, -0.4), sm(1.2, 2.89, t))
  return look(cam, V3(7999, 6, -30):Lerp(tgt, e)), lerp(66, 52, e), 0.004 * (1 - e)
end, focus = function(t) return lerp(40, 9, H.eout(clamp(t / 1.15, 0, 1))) end, focusR = 12, far = 0.15}
-- 2  2.89-4.78  "It shows how rare that sword is."  a fan at the fence draws his sword; the grey tag pops up over it
L[2] = {t0 = 2.89, t1 = 4.78, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7992.6, 3.2, 31.5):Lerp(V3(7993.6, 3.4, 32.6), S.ease(k))
  common(S, t, cam, {hero = {V3(7990, 0, 20), rad(180)}})
  local f = S.act("Fan4")
  H.fence(S, t, nil, nil, V3(7993, 4, 31), nil)
  for i = 1, 10 do local m = S.act("Fan" .. i); if m and i ~= 4 then H.arm(m, 40, 20) end end
  local draw = sm(3.0, 3.45, t)
  if f then H.arm(f, lerp(20, 140, draw), lerp(60, 8, draw)); S.face(f, "smile") end
  local pop = sm(3.4, 3.55, t) * (1 - sm(3.55, 3.85, t))
  if f then H.swordTag(S, "FTag4", f, cam, sm(3.38, 3.52, t), pop, 1.4, "1 IN 10") end
  for i = 1, 10 do if i ~= 4 then H.tag(S, "FTag" .. i, V3(0, -300, 0), cam, 0) end end
  local tgt = f and H.tip(f) or V3(7996, 6, 38.5)
  return look(cam, (V3(7996, 4.2, 38.5)):Lerp(tgt + V3(0, 0.6, 0), 0.55)), 52
end, focus = function() return 8.5 end, focusR = 4, far = 0.4}
-- 3  4.78-6.23  "Most say one in ten."  dolly along the fence: everyone's sword up, grey tags in a row
L[3] = {t0 = 4.78, t1 = 6.23, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7992, 3.6, 29.8):Lerp(V3(8006, 3.9, 30.2), S.ease(k))
  common(S, t, cam, {hero = {V3(8010, 0, 20), rad(180)}, tag = false})
  H.tag(S, "HTag", V3(0, -300, 0), cam, 0)
  fans(S, t, cam, "cheer", 4.7, cam, 140, true)
  return look(cam, cam + V3(9, 1.6, 9)), 58
end, focus = function() return 11 end, focusR = 8, far = 0.3}
-- 4  6.23-8.39  "The king's champion has a gold blade."  low hero angle, the gold blade up into a god ray
L[4] = {t0 = 6.23, t1 = 8.39, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7993.2, 0.9, -14.5):Lerp(V3(7992.6, 1.1, -16.2), S.ease(k))
  common(S, t, cam, {noHero = true, tag = false})
  local h = S.act("Hero"); if h then H.place(h, V3(7970, 0, 30), 0) end
  H.tag(S, "HTag", V3(0, -300, 0), cam, 0)
  local c = champ(S, V3(7990, 0, -26), rad(160))
  if c then M.idle(c, t, 0.9); local r = sm(6.3, 6.9, t); H.arm(c, lerp(60, 148, r), lerp(40, 6, r), {waist = {rad(4), 0, 0}}); S.face(c, "smug") end
  local ray = S.act("Ray"); if ray then ray:PivotTo(CF(7990, 34, -27)) end
  return look(cam, V3(7990, 7.5, -26):Lerp(V3(7990, 9.5, -26), S.ease(k))), 60
end, focus = function() return 12 end, focusR = 8, far = 0.25}
-- 5  8.39-9.92  "One in ten million."  push in: the rainbow tag bursts on over the gold tip
L[5] = {t0 = 8.39, t1 = 9.92, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local c = champ(S, V3(7990, 0, -26), rad(160))
  if c then M.idle(c, t, 0.9); H.arm(c, 148 + 2 * sin(t * 2), 6); S.face(c, "smug") end
  local tip = c and H.tip(c) or V3(7990, 14, -26)
  local cam = (tip + V3(6.0, -2.6, 12)):Lerp(tip + V3(4.8, -1.8, 9.5), S.ease(k))
  common(S, t, cam, {noHero = true, tag = false})
  H.tag(S, "HTag", V3(0, -300, 0), cam, 0)
  local pop = sm(8.45, 8.6, t) * (1 - sm(8.6, 8.95, t))
  if c then H.swordTag(S, "CTagGold", c, cam, sm(8.42, 8.56, t), pop, 2.0) end
  if t > 8.47 and once(S, "spk") then H.burst(S, "Spark", tip + V3(0, 2, 0), 60) end
  return look(cam, tip + V3(0, 1.4, 0)), 50
end, focus = function() return 7 end, focusR = 4, far = 0.5}
-- ===================== GRANDMA'S SWORD =====================
-- 6  9.92-12.06  "My grandma's sword is older than this town,"  Grandma hands it over the fence
L[6] = {t0 = 9.92, t1 = 12.06, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7992.6, 3.3, 34.2):Lerp(V3(7992.0, 3.4, 35.0), S.ease(k))
  local h = common(S, t, cam, {hero = {V3(7988, 0, 37.6), rad(180)}, heroAnim = true, tagShow = 0})
  H.tag(S, "HTag", V3(0, -300, 0), cam, 0)
  local g = S.act("Grandma")
  if g then H.place(g, V3(7988, 0, 41.2), 0); S.face(g, "wise"); M.lookAt(g, V3(7988, 3, 37.6), 1) end
  if h then M.idle(h, t, 0.3); local r = sm(10.0, 10.8, t); H.arm(h, lerp(30, 95, r), lerp(20, 40, r)); S.hface(h, "shocked"); M.lookAt(h, V3(7988, 4.5, 41), 0.8) end
  fans(S, t, cam, nil, nil, V3(7988, 3, 39), 40, false)
  return look(cam, V3(7988, 3.6, 39.4)), 48
end, focus = function() return 9 end, focusR = 4, far = 0.3}
-- 7  12.06-14.29  "and its tag says minus one."  low under the raised sword: the red -1 glitches on
L[7] = {t0 = 12.06, t1 = 14.29, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local h = S.act("Hero")
  local cam = V3(7988.6, 3.0, 30.2):Lerp(V3(7988.4, 3.2, 31.2), S.ease(k))
  common(S, t, cam, {hero = {V3(7988, 0, 37.0), 0}, heroAnim = true, tagShow = sm(13.2, 13.32, t), tagPop = sm(13.3, 13.42, t) * (1 - sm(13.42, 13.75, t)), glitch = 1.2, tagLift = 1.0})
  if h then M.idle(h, t, 0.3); H.arm(h, 138, 12); S.hface(h, t < 13.3 and "determined" or "shocked"); M.lookAt(h, (H.tip(h) or V3(7988, 8, 37)) + V3(0, 1, 0), 1) end
  if t > 13.24 and once(S, "spk") and h then H.burst(S, "Spark", (H.tip(h) or V3(7988, 8, 37)) + V3(0, 1.0, 0), 40) end
  local g = S.act("Grandma"); if g then H.place(g, V3(7988.6, 0, 41.2), 0); S.face(g, "smile"); M.lookAt(g, V3(7988, 5, 37), 0.8) end
  return look(cam, V3(7988.2, 5.6, 37.4)), 56
end, focus = function() return 7.2 end, focusR = 4, far = 0.3}
-- 8  14.29-16.06  "Not one in anything."  high wide: one red -1 alone in the middle of a whole arena of numbers
L[8] = {t0 = 14.29, t1 = 16.06, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8034, 26, 32):Lerp(V3(8030, 23, 28), S.ease(k))
  local h = common(S, t, cam, {hero = {HP, rad(-60)}, tagLift = 1.6})
  if h then H.arm(h, 40, 25); S.hface(h, "overlooked") end
  local p = S.act("HTag"); if p and h then local tp = H.tip(h); if tp then H.tag(S, "HTag", tp + V3(0, 2.2, 0), cam, 2.2, 0) end end
  fans(S, t, cam, nil, nil, V3(7997, 3, 4), 138, true)
  H.crowdTags(S, cam, 1, nil, 0, t)
  return look(cam, V3(7999, 1, 3)), 46
end, focus = function() return 45 end, focusR = 30, far = 0.05}
-- 9  16.06-17.82  "So when I signed up for the king's tournament,"  the herald's ledger; the kid steps up
L[9] = {t0 = 16.06, t1 = 17.82, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8037.0, 5.0, -29.3):Lerp(V3(8036.9, 5.0, -29.0), S.ease(k))
  common(S, t, cam, {heroAnim = true, tag = false})
  local h = S.act("Hero")
  M.walk(h, t, 15.4, 17.0, V3(8033.5, 0, -13), V3(8036.1, 0, -21.2), {y = (h and (h:GetAttribute("Hip") or 3) or 3)})
  if h then H.arm(h, 70, 20); S.hface(h, "determined") end
  local hd = S.act("Herald")
  if hd then H.place(hd, V3(8040.2, 0, -29.4), rad(180) + rad(-30)); M.idle(hd, t, 0.4); S.face(hd, "deadpan"); M.lookAt(hd, V3(8036.3, 4, -23.6), 1) end
  local hp = (h and h:FindFirstChild("Head")) and h.Head.Position or V3(8036.1, 4.5, -21.2)
  H.tag(S, "HTag", hp + V3(0, 2.3, 0), cam, 1, 0); H.glitch(S, "HTag", t, 0.6)
  return look(cam, hp + V3(0, 0.7, 0)), 50
end, focus = function() return 9 end, focusR = 6, far = 0.3}
-- 10  17.82-19.41  "the whole arena laughed."  the fence crowd doubles over, swords waving
L[10] = {t0 = 17.82, t1 = 19.41, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8001, 2.6, 26.5):Lerp(V3(7999.5, 2.8, 27.6), S.ease(k))
  common(S, t, cam, {hero = {V3(8037, 0, -26.8), 0}})
  fans(S, t, cam, "laugh", 17.85, nil, nil, false)
  for i = 1, 10 do local m = S.act("Fan" .. i); if m then S.face(m, "laugh") end end
  local p = S.act("Prince"); if p then M.gesture(p, t, "laugh", 17.9, {loop = true}); S.face(p, "laugh") end
  return look(cam, V3(8001, 4.6, 39)), 66
end, focus = function() return 12 end, focusR = 8, far = 0.25}
-- 11  19.41-21.17  "Worse than common!"  the prince points and yells it
L[11] = {t0 = 19.41, t1 = 21.17, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8008.3, 4.4, 33.6):Lerp(V3(8008.9, 4.6, 34.6), S.ease(k))
  common(S, t, cam, {hero = {V3(8037, 0, -26.8), 0}, skip = {Prince = true}})
  local p = S.act("Prince")
  if p then H.place(p, V3(8011, 0, 39), rad(10)); M.gesture(p, t, "point", 19.3, {holdAt = 0.5}); S.face(p, "laugh"); M.talk(p, t, "Prince", 1.2) end
  fans(S, t, cam, "laugh", 19.0, nil, nil, false)
  return look(cam, V3(8011, 5.0, 39)), 44
end, focus = function() return 6.5 end, focusR = 3, far = 0.45}
-- ===================== ROUND ONE =====================
local function boyAt(S) local b = S.act("Boy"); if b then H.place(b, V3(OP.X - 0.6, 0, OP.Z), E90) end; return b end
-- 12  21.17-23.44  "Round one was a boy with a blue blade."  over the kid's shoulder: the boy in guard, blade glowing
L[12] = {t0 = 21.17, t1 = 23.44, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7994.2, 4.8, 8.6):Lerp(V3(7994.8, 4.7, 8.0), S.ease(k))
  local h = common(S, t, cam, {hero = {HP, W90}, tag = false})
  if h then H.guard(h, 75); S.hface(h, "determined") end
  local b = boyAt(S); if b then M.idle(b, t, 0.2); H.guard(b, 78); S.face(b, "determined"); H.tag(S, "BTag", V3(0, -300, 0), cam, 0) end
  return look(cam, V3(8001.8, 3.4, 3.8)), 48
end, focus = function() return 9 end, focusR = 5, far = 0.35}
-- 13  23.44-24.57  "One in a thousand."  push in, the blue tag pops
L[13] = {t0 = 23.44, t1 = 24.57, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7994.4, 3.8, 6.2):Lerp(V3(7995.2, 3.9, 5.9), S.ease(k))
  common(S, t, cam, {hero = {V3(7990, 0, 6), W90}, tag = false})
  local h = S.act("Hero"); if h then H.guard(h, 75) end
  local b = boyAt(S)
  if b then M.idle(b, t, 0.2); H.guard(b, 78 + 6 * sm(23.5, 23.9, t)); S.face(b, "smug")
    H.tag(S, "BTag", b.Head.Position + V3(0, 2.2, 0), cam, sm(23.47, 23.6, t), sm(23.58, 23.7, t) * (1 - sm(23.7, 24.0, t))) end
  if t > 23.5 and once(S, "spk") and b then H.burst(S, "Spark", (H.tip(b) or V3(8001, 5, 4)) + V3(0, 1.2, 0), 30) end
  return look(cam, V3(8001.8, 5.4, 4)), 52
end, focus = function() return 7.4 end, focusR = 3, far = 0.45}
-- 14  24.57-25.30  "He swung."  side, low: the overhead chop comes down
L[14] = {t0 = 24.57, t1 = 25.30, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7999.6, 2.4, 20.0):Lerp(V3(7999.6, 2.5, 19.2), S.ease(k))
  local h = common(S, t, cam, {hero = {HP, W90}})
  if h then H.guard(h, lerp(75, 120, sm(24.75, 25.05, t))); S.hface(h, "determined") end
  local b = boyAt(S); if b then H.chop(b, t, 24.85, 25.25, {up = 205, down = 95}); S.face(b, "angry"); H.tag(S, "BTag", V3(0, -300, 0), cam, 0) end
  return look(cam, V3(7999.6, 3.2, 4)), 46, 0.004
end, focus = function() return 9.5 end, focusR = 5, far = 0.3}
-- 15  25.30-26.58  "Our swords touched."  the clash: flash, sparks
L[15] = {t0 = 25.30, t1 = 26.58, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7999.6, 4.3, 12.8):Lerp(V3(7999.4, 4.4, 12.0), S.ease(k))
  local h = common(S, t, cam, {hero = {HP, W90}})
  if h then H.guard(h, 120); S.hface(h, sm(25.5, 25.7, t) > 0.5 and "shocked" or "determined") end
  local b = boyAt(S); if b then H.arm(b, 98, 15, {waist = {rad(-12), 0, 0}}); S.face(b, "angry") end
  local cp = (h and H.tip(h) or V3(8000, 5, 4)):Lerp(b and H.bladeMid(b) or V3(8001, 5, 4), 0.5)
  H.flash(S, "Flash", t, 25.42, cp, 4.5, 0.3)
  if t > 25.42 and once(S, "spk") then H.burst(S, "Spark", cp, 80) end
  return look(cam, cp + V3(0, -0.6, 0)), 44, 0.002 + 0.02 * sm(25.42, 25.48, t) * (1 - sm(25.5, 25.9, t))
end, focus = function() return 5 end, focusR = 3, far = 0.4}
-- 16  26.58-28.33  "His snapped in half."  the top half spins up into the sky; the boy stares at his handle
L[16] = {t0 = 26.58, t1 = 28.33, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8006.6, 0.9, 9.6):Lerp(V3(8007.0, 0.8, 10.4), S.ease(k))
  local h = common(S, t, cam, {hero = {HP, W90}})
  if h then H.guard(h, 110); S.hface(h, "shocked") end
  local b = boyAt(S)
  local tb = 26.82
  if b then H.arm(b, lerp(98, 70, sm(26.9, 27.5, t)), 25); S.face(b, sm(26.9, 27.1, t) > 0.5 and "shock" or "angry"); H.breakBlade(b, t >= tb); M.lookAt(b, H.tip(b) or V3(8003, 4, 4), sm(27.0, 27.4, t)) end
  local top = S.act("BlueTop")
  if top then
    if t < tb then top:PivotTo(CF(0, -300, 0)) else
      local dt = t - tb; local o = b and H.bladeMid(b) or V3(8002, 4, 4)
      if once(S, "o") then S._o = o end; o = S._o or o
      local pos = o + V3(2.2 * dt, 14 * dt - 9 * dt * dt, 1.4 * dt)
      top:PivotTo(CF(pos) * CFrame.Angles(dt * 11, dt * 4, dt * 7))
    end
  end
  if t > tb and once(S, "spk") then H.burst(S, "Spark", b and H.bladeMid(b) or V3(8002, 4, 4), 70); H.flash(S, "Flash", t, tb, V3(8002, 4, 4), 3, 0.2) end
  return look(cam, V3(8003.4, 4.6, 4):Lerp(V3(8004, 8, 5), sm(27.0, 28.0, t))), 64, 0.003
end, focus = function() return 7 end, focusR = 6, far = 0.25}
-- 17  28.33-30.30  "The crowd yelled, 'Lucky hit!'"  the fence crowd points and shouts
L[17] = {t0 = 28.33, t1 = 30.30, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8022, 6.5, 25.5):Lerp(V3(8020.6, 6.0, 26.4), S.ease(k))
  common(S, t, cam, {hero = {HP, W90}, skip = {Prince = true}})
  local b = boyAt(S); if b then H.breakBlade(b, true); H.arm(b, 70, 25) end
  fans(S, t, cam, "point", 28.4, V3(7999, 3, 4), nil, false)
  for i = 1, 10 do local m = S.act("Fan" .. i); if m then S.face(m, i % 2 == 0 and "shout" or "laugh") end end
  local p = S.act("Prince"); if p then H.place(p, V3(8011, 0, 39), rad(10)); M.gesture(p, t, "point", 28.6, {holdAt = 0.5}); S.face(p, "shout"); M.talk(p, t, "Prince", 1.2) end
  return look(cam, V3(8005, 4.6, 39)), 56
end, focus = function() return 16 end, focusR = 9, far = 0.2}
-- ===================== THE WISH =====================
-- 18  30.30-33.10  "I didn't care. The winner gets one wish from the king,"  over the kid's shoulder to the royal box
L[18] = {t0 = 30.30, t1 = 33.10, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7998.2, 4.4, 12.6):Lerp(V3(7998.6, 4.9, 9.4), S.ease(k))
  local h = common(S, t, cam, {hero = {HP, 0}, tagLift = 1.3})
  if h then H.arm(h, 35, 20); M.lookAt(h, H.LOGE + V3(0, 5, 0), 1) end
  local kg = S.act("King"); if kg then S.face(kg, "smug"); M.gesture(kg, t, "wave", 31.3, {}) end
  local b = S.act("Boy"); if b then H.place(b, V3(8030, 0, 30), 0) end
  return look(cam, V3(8000.4, 11.5, -57)), lerp(38, 30, S.ease(k))
end, focus = function() return 60 end, focusR = 30, far = 0.05}
-- 19  33.10-36.19  "and I already knew mine. A real number on my tag."  low front: the kid stares up at his flickering -1
L[19] = {t0 = 33.10, t1 = 36.19, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local h = S.act("Hero")
  local a = rad(lerp(-30, 12, S.ease(k)))
  local c0 = HP + V3(0, 0, 0)
  local cam = c0 + V3(4.2 * cos(a), 2.4, -4.2 * sin(a))
  common(S, t, cam, {hero = {HP, W90}, heroAnim = true, glitch = 1.5, tagLift = 1.2})
  if h then M.idle(h, t, 0.3); H.arm(h, 135, 18); S.hface(h, t < 34.6 and "overlooked" or "determined"); M.lookAt(h, (H.tip(h) or HP + V3(1, 6, 0)) + V3(0, 1.2, 0), 1) end
  local p = S.act("HTag")
  if p and t > 34.3 and t < 35.7 then local f = math.floor(t * 12) % 2; if f == 0 then p.CFrame = p.CFrame * CF(0, 0, 0) end end
  return look(cam, HP + V3(0.6, 5.0, 0)), 64
end, focus = function() return 4 end, focusR = 4, far = 0.4}
-- ===================== ROUND TWO =====================
local function knightAt(S, pos) local n = S.act("Knight"); if n then H.place(n, pos or V3(OP.X + 0.4, 0, OP.Z), E90) end; return n end
-- 20  36.19-38.41  "Round two was a knight with a purple blade."  he strides in from the east gate
L[20] = {t0 = 36.19, t1 = 38.41, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local n = S.act("Knight")
  local cam = V3(8044, 2.6, 13.5):Lerp(V3(8046, 2.8, 12.2), S.ease(k))
  common(S, t, cam, {hero = {HP, W90}, tag = false, skip = {Knight = true}})
  local pos = M.walk(n, t, 36.0, 40.2, V3(8070, 0, 3), V3(8040, 0, 3.6), {y = n and (n:GetAttribute("Hip") or 3) or 3})
  H.tag(S, "HTag", V3(0, -300, 0), cam, 0)
  if n then H.arm(n, 75, 20); S.face(n, "determined"); H.tag(S, "NTag", V3(0, -300, 0), cam, 0) end
  local p = pos or V3(8050, 0, 3)
  return look(cam, p + V3(0, 4.2, 0)), 52
end, focus = function() return 11 end, focusR = 6, far = 0.3}
-- 21  38.41-40.01  "One in a hundred thousand."  low: he spins the blade; the purple tag bursts on
L[21] = {t0 = 38.41, t1 = 40.01, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7998.0, 1.3, 0.6):Lerp(V3(7998.6, 1.4, 1.0), S.ease(k))
  common(S, t, cam, {hero = {HP, W90}})
  local n = knightAt(S)
  if n then M.idle(n, t, 0.5); local sp = sm(38.45, 39.2, t); H.arm(n, 100 + 70 * sin(sp * math.pi), 20, {rw = {0, rad(360) * sp, 0}}); S.face(n, "smug")
    H.swordTag(S, "NTag", n, cam, sm(38.45, 38.6, t), sm(38.58, 38.7, t) * (1 - sm(38.7, 39.0, t)), 1.5) end
  if t > 38.48 and once(S, "spk") and n then H.burst(S, "Spark2", (H.tip(n) or V3(8004, 6, 4)) + V3(0, 1.2, 0), 50) end
  return look(cam, V3(8002.8, 6.4, 4)), 64
end, focus = function() return 5 end, focusR = 4, far = 0.4}
-- 22  40.01-40.77  "Clang."  from the far side: impact
L[22] = {t0 = 40.01, t1 = 40.77, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8000.0, 6.6, -9.0):Lerp(V3(8000.0, 6.8, -8.4), S.ease(k))
  local h = common(S, t, cam, {hero = {HP, W90}})
  if h then H.guard(h, 122); S.hface(h, "determined") end
  local n = knightAt(S); if n then H.chop(n, t, 39.9, 40.12, {up = 205, down = 100}); S.face(n, "angry"); H.tag(S, "NTag", V3(0, -300, 0), cam, 0) end
  local cp = (h and H.tip(h) or V3(8000, 6, 4)):Lerp(n and H.bladeMid(n) or V3(8001, 6, 4), 0.5)
  H.flash(S, "Flash", t, 40.12, cp, 6, 0.3)
  if t > 40.12 and once(S, "spk") then H.burst(S, "Spark2", cp, 90); H.burst(S, "Spark", cp, 50) end
  return look(cam, V3(8000.0, 3.8, 4)), 58, 0.002 + 0.03 * sm(40.12, 40.16, t) * (1 - sm(40.2, 40.6, t))
end, focus = function() return 9.5 end, focusR = 5, far = 0.3}
-- 23  40.77-42.86  "His blade broke like a cracker."  purple shards rain onto the sand; the knight freezes
L[23] = {t0 = 40.77, t1 = 42.86, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7999.4, 4.2, 10.0):Lerp(V3(7999.8, 4.0, 9.2), S.ease(k))
  local h = common(S, t, cam, {hero = {HP, W90}})
  if h then H.guard(h, 100); S.hface(h, "shocked") end
  local n = knightAt(S)
  local tb = 40.86
  if n then H.arm(n, 100 - 20 * sm(41.2, 41.8, t), 20); S.face(n, t > 41.0 and "shock" or "angry"); H.breakBlade(n, t >= tb); M.lookAt(n, H.tip(n) or V3(8003, 4, 4), sm(41.0, 41.4, t)) end
  if once(S, "o") then S._o = n and H.bladeMid(n) or V3(8002, 5, 4) end
  H.pieces(S, "PShard", 14, t, tb, S._o or V3(8002, 5, 4), {spread = 6, up = 7, g = 30, floor = 0.1})
  if t > tb and once(S, "spk") then H.burst(S, "Spark2", S._o or V3(8002, 5, 4), 80) end
  return look(cam, V3(8002.0, 3.6, 4)), 54, 0.002
end, focus = function() return 7.5 end, focusR = 5, far = 0.3}
-- 24  42.86-44.97  "I know what you're thinking. Lucky twice."  the kid looks at his own sword, then at us
L[24] = {t0 = 42.86, t1 = 44.97, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8000.6, 3.8, 1.6):Lerp(V3(8000.2, 3.7, 2.0), S.ease(k))
  local h = common(S, t, cam, {hero = {HP, W90}, tagLift = 1.2})
  if h then H.arm(h, 95, 40); S.hface(h, "shocked")
    if t < 43.9 then M.lookAt(h, H.tip(h) or HP + V3(1, 5, 0), 1) else M.lookAt(h, cam, 1) end end
  local n = S.act("Knight"); if n then H.place(n, V3(8005, 0, 4.2), E90); H.breakBlade(n, true); S.face(n, "shock") end
  return look(cam, HP + V3(0, 3.7, 0)), 42
end, focus = function() return 4.2 end, focusR = 2.5, far = 0.5}
-- 25  44.97-46.46  "I was thinking it too."  Grandma at the fence, calm as tea, while everyone gasps
L[25] = {t0 = 44.97, t1 = 46.46, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7984.4, 4.0, 33.4):Lerp(V3(7985.2, 4.1, 34.4), S.ease(k))
  common(S, t, cam, {hero = {HP, W90}, tag = false})
  H.tag(S, "HTag", V3(0, -300, 0), cam, 0)
  local g = S.act("Grandma"); if g then S.face(g, "wise"); M.lookAt(g, HP + V3(0, 3, 0), 1) end
  fans(S, t, cam, nil, nil, HP + V3(0, 3, 0), nil, false)
  for i = 1, 10 do local m = S.act("Fan" .. i); if m then S.face(m, "shock") end end
  return look(cam, V3(7988, 4.6, 41)), 46
end, focus = function() return 9 end, focusR = 4, far = 0.4}
return L
