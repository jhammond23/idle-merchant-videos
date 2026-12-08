-- ReplicatedStorage.ShotLib_M2 (Claude, 12-08): shots 26-49 of "MY MINUS ONE SWORD BROKE THEM ALL."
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
local CP = V3(8004.9, 0, 4) -- champion spot (he is 1.35x)
local IMPACT = 61.15
local function common(S, t, cam, o)
  o = o or {}
  local skip = {Hero = true}
  if o.skip then for k in pairs(o.skip) do skip[k] = true end end
  H.idleAll(S, t, skip)
  local g = S.act("Grandma"); if g and not skip.Grandma then H.place(g, H.GRAN, 0) end
  local k = S.act("King"); if k and not skip.King then H.place(k, H.LOGE, rad(180)) end
  local p = S.act("Prince"); if p and not skip.Prince then H.place(p, V3(8011, 0, 39), 0); S.face(p, o.princeFace or "shock") end
  local h = S.act("Hero")
  if h and not o.noHero then
    H.place(h, (o.hero and o.hero[1]) or HP, (o.hero and o.hero[2]) or W90)
    if not o.heroAnim then M.idle(h, t, 0.3) end
  end
  if h and o.tag ~= false then
    H.swordTag(S, "HTag", h, cam, o.tagShow or 1, o.tagPop or 0, o.tagLift or 1.4)
    H.glitch(S, "HTag", t, o.glitch or 0.5)
  elseif o.tag == false then H.tag(S, "HTag", V3(0, -300, 0), cam, 0) end
  return h
end
local function champ(S, pos, yaw) local c = S.act("Champion"); if c then H.place(c, pos or CP, yaw or E90) end; return c end
local function fansLook(S, t, cam, mode, ts, at, raise, tags) H.fence(S, t, mode, ts, at, raise); if tags then H.fenceTags(S, cam, 1, t) end end
-- ===================== THE FINAL =====================
-- 26  46.46-48.48  "The final was against the king's champion."  he walks in from the east gate, straight at the lens
L[26] = {t0 = 46.46, t1 = 48.48, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8022, 1.3, 7.5):Lerp(V3(8024, 1.2, 7.0), S.ease(k))
  common(S, t, cam, {tag = false, skip = {Champion = true}})
  local c = S.act("Champion")
  local pos = M.walk(c, t, 45.8, 49.6, V3(8070, 0, 2.5), V3(8040, 0, 3.2), {y = c and (c:GetAttribute("Hip") or 4) or 4, vAnim = 15})
  if c then H.arm(c, 40, 15); S.face(c, "deadpan"); H.tag(S, "CTagGold", V3(0, -300, 0), cam, 0) end
  fansLook(S, t, cam, "cheer", 46.5, pos or V3(8050, 4, 3), nil, false)
  return look(cam, (pos or V3(8050, 0, 3)) + V3(0, 5.2, 0)), 50
end, focus = function(t, S) local c = S.act("Champion"); return c and (c:GetPivot().Position - V3(8023, 1.3, 7.3)).Magnitude or 20 end, focusR = 6, far = 0.35}
-- 27  48.48-51.09  "His gold blade was forged from a fallen star,"  a star streaks down the sky into his raised blade
L[27] = {t0 = 48.48, t1 = 51.09, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7996.5, 1.0, 12.0):Lerp(V3(7996.0, 0.9, 13.2), S.ease(k))
  common(S, t, cam, {tag = false})
  local c = champ(S)
  if c then H.arm(c, lerp(60, 148, sm(48.5, 49.2, t)), 8); S.face(c, "smug") end
  local tip = c and H.tip(c) or CP + V3(0, 14, 0)
  local st = S.act("Star")
  local u = clamp((t - 49.2) / 1.25, 0, 1)
  if st then
    if t < 49.2 or u >= 1 then st.Transparency = 1; st.CFrame = CF(0, -300, 0) else
      local p = (tip + V3(-26, 44, -34)):Lerp(tip, u * u)
      st.Transparency = 0; st.Size = V3(4.5, 4.5, 4.5) * (1 - 0.5 * u); st.CFrame = CF(p)
    end
  end
  local tr = S.act("StarTrail"); if tr and st then tr.CFrame = st.CFrame; if t > 49.2 and once(S, "tr") then S.rate("StarTrail", 160) end; if u >= 1 and once(S, "tr0") then S.rate("StarTrail", 0) end end
  H.flash(S, "Flash", t, 50.45, tip, 7, 0.45)
  if t > 50.45 and once(S, "spk") then H.burst(S, "Spark", tip, 120) end
  return look(cam, CP + V3(-1, 9, 0)), 64, 0.002 + 0.015 * sm(50.45, 50.5, t) * (1 - sm(50.55, 50.9, t))
end, focus = function() return 12 end, focusR = 8, far = 0.15}
-- 28  51.09-52.40  "and it had never lost."  he drives the point into the sand; a ring of dust rolls across the arena
L[28] = {t0 = 51.09, t1 = 52.40, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8012.5, 0.8, 12.5):Lerp(V3(8013.4, 0.9, 13.6), S.ease(k))
  common(S, t, cam, {tag = false})
  local c = champ(S)
  local slam = sm(51.2, 51.42, t)
  if c then H.arm(c, lerp(150, 20, slam), lerp(10, 5, slam), {waist = {rad(-18) * slam, 0, 0}}); S.face(c, "angry") end
  if t > 51.42 and once(S, "dust") then H.burst(S, "Dust", CP + V3(-1.5, 0.4, 0), 90); H.burst(S, "Spark", CP + V3(-1.5, 0.6, 0), 40) end
  return look(cam, CP + V3(-1, 3.4, 0)), 58, 0.002 + 0.03 * sm(51.42, 51.46, t) * (1 - sm(51.5, 51.9, t))
end, focus = function() return 13 end, focusR = 6, far = 0.25}
-- 29  52.40-53.57  "He didn't even look at me."  side, low: the giant champion looks over the kid's head
L[29] = {t0 = 52.40, t1 = 53.57, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8000.6, 2.0, 19.0):Lerp(V3(8000.9, 2.1, 18.0), S.ease(k))
  local h = common(S, t, cam, {tagLift = 1.2})
  if h then H.arm(h, 40, 25); S.hface(h, "determined"); M.lookAt(h, CP + V3(0, 7, 0), 1) end
  local c = champ(S, CP - V3(0.8, 0, 0)); if c then H.arm(c, 30, 10); S.face(c, "deadpan"); M.lookAt(c, V3(7960, 12, 4), 1) end
  return look(cam, V3(8000.8, 4.6, 4)), 50
end, focus = function() return 11 end, focusR = 6, far = 0.3}
-- 30  53.57-56.02  "He looked at my tag, and he smiled."  past the red -1 to his face: the smirk
L[30] = {t0 = 53.57, t1 = 56.02, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local h = S.act("Hero")
  local tagPos = (h and H.tip(h) or HP + V3(1, 5, 0)) + V3(0, 1.4, 0)
  local c = champ(S, CP - V3(0.8, 0, 0))
  local face = c and c:FindFirstChild("Head") and c.Head.Position or CP + V3(0, 8, 0)
  local d0 = tagPos - face; local dir = V3(d0.X, 0, d0.Z).Unit
  local cam = (tagPos + dir * 5.6 + V3(0, -0.9, 2.6)):Lerp(tagPos + dir * 4.6 + V3(0, -0.8, 2.2), S.ease(k))
  common(S, t, cam, {tagLift = 1.4, glitch = 1})
  if h then H.arm(h, 45, 25) end
  if c then H.arm(c, 30, 10); M.lookAt(c, tagPos, sm(53.7, 54.3, t)); S.face(c, t > 54.85 and "smug" or "deadpan") end
  return look(cam, face:Lerp(tagPos, 0.45)), 46
end, focus = function(t, S) return 9 end, focusR = 3, far = 0.4}
-- 31  56.02-56.89  "The bell rang."  the herald heaves the great bell
L[31] = {t0 = 56.02, t1 = 56.89, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8036.5, 4.2, -18.5):Lerp(V3(8037.4, 4.4, -19.6), S.ease(k))
  common(S, t, cam, {tag = false})
  local hd = S.act("Herald"); if hd then H.place(hd, V3(8042.0, 0, -29), rad(-90)); M.idle(hd, t, 0.4); H.arm(hd, lerp(150, 70, sm(56.05, 56.25, t)), 15, {ls = {rad(lerp(150, 70, sm(56.05, 56.25, t))), 0, 0}}); S.face(hd, "shout") end
  local b = S.act("Bell")
  if b then local sw = rad(22) * sin(math.max(0, t - 56.2) * 7) * math.exp(-math.max(0, t - 56.2) * 1.2) * sm(56.15, 56.25, t)
    b:PivotTo(CF(8046, 12.2, -30) * CFrame.Angles(0, 0, sw)) end
  if t > 56.22 and once(S, "dust") then H.burst(S, "Dust", V3(8046, 9, -30), 30) end
  return look(cam, V3(8045, 7.6, -30)), 52, 0.002 + 0.02 * sm(56.22, 56.26, t) * (1 - sm(56.3, 56.7, t))
end, focus = function() return 14 end, focusR = 8, far = 0.25}
-- 32  56.89-58.66  "He swung with everything he had."  low behind the kid: the gold blade winds up to the sky
L[32] = {t0 = 56.89, t1 = 58.66, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7990.6, 1.4, 8.6):Lerp(V3(7991.2, 1.3, 8.2), S.ease(k))
  local h = common(S, t, cam, {tag = false})
  if h then H.guard(h, 80); S.hface(h, "determined") end
  local c = champ(S)
  if c then local w = sm(56.95, 57.7, t); H.arm(c, lerp(40, 165, w) - 25 * sm(58.0, 58.66, t), 15, {waist = {rad(10) * w, rad(10) * w, 0}, ls = {rad(40) * w, 0, rad(-10)}}); S.face(c, "angry") end
  return look(cam, CP + V3(-1.0, 10.5, 0)), 62, 0.003
end, focus = function() return 9 end, focusR = 6, far = 0.25}
-- 33  58.66-61.15  "I closed my eyes and held Grandma's sword up."  the kid, eyes shut, sword up; the gold blade comes down on him slow
L[33] = {t0 = 58.66, t1 = 61.15, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7999.2, 1.0, 12.5):Lerp(V3(7999.4, 1.1, 11.6), S.ease(k))
  local h = common(S, t, cam, {tagLift = 1.3, glitch = 0.3})
  if h then H.arm(h, lerp(80, 118, sm(59.6, 60.5, t)), 25); S.hface(h, "hurt") end
  local c = champ(S)
  local d = sm(58.66, IMPACT, t)
  if c then H.arm(c, lerp(180, 112, d * d), 15, {waist = {rad(-12) * d, 0, 0}}); S.face(c, "angry") end
  local g = S.act("Grandma"); if g then S.face(g, "wise") end
  return look(cam, HP + V3(3.2, 6.4, 0)), 60, 0.0015
end, focus = function() return 4.6 end, focusR = 4, far = 0.35}
-- 34  61.15-63.66  "It sounded like a window breaking."  IMPACT: the star blade bursts into gold
L[34] = {t0 = 61.15, t1 = 63.66, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8000.4, 7.0, -8.0):Lerp(V3(8000.6, 7.4, -9.4), S.ease(k))
  local h = common(S, t, cam, {tagLift = 1.3})
  if h then H.arm(h, 118, 25); S.hface(h, "hurt") end
  local c = champ(S)
  if c then H.arm(c, 112 - 8 * sm(61.3, 62.0, t), 15, {waist = {rad(-12), 0, 0}}); S.face(c, "shock"); H.breakBlade(c, t >= IMPACT + 0.03) end
  local cp = h and H.tip(h) or HP + V3(1, 6, 0)
  if once(S, "o") then S._o = cp end
  H.flash(S, "Flash", t, IMPACT + 0.02, S._o, 12, 0.5)
  H.pieces(S, "Gold", 80, t, IMPACT + 0.03, S._o, {spread = 16, up = 16, g = 16, floor = 0.15})
  if t > IMPACT + 0.03 and once(S, "spk") then H.burst(S, "Spark", S._o, 150); H.burst(S, "Dust", HP + V3(1.5, 0.4, 0), 70) end
  return look(cam, HP + V3(2.6, 4.6, 0)), 66, 0.003 + 0.045 * sm(IMPACT, IMPACT + 0.06, t) * (1 - sm(IMPACT + 0.1, IMPACT + 0.9, t))
end, focus = function() return 13 end, focusR = 8, far = 0.2}
-- 35  63.66-65.97  "When I opened my eyes, he was holding a handle."  front on the kid; the champion's empty hilt in the foreground
L[35] = {t0 = 63.66, t1 = 65.97, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8003.2, 5.4, 6.6):Lerp(V3(8003.0, 5.2, 7.4), S.ease(k))
  local h = common(S, t, cam, {tagLift = 1.3})
  if h then H.arm(h, 110, 25); S.hface(h, t < 64.3 and "hurt" or "shocked"); M.lookAt(h, CP + V3(0, 7, 0), sm(64.4, 64.9, t)) end
  local c = champ(S); if c then H.arm(c, 95, 20); S.face(c, "shock"); H.breakBlade(c, true); M.lookAt(c, (H.bladeCF(c) or CF(CP)).Position, 1) end
  H.pieces(S, "Gold", 80, t, IMPACT + 0.03, S._o or HP + V3(1, 6, 0), {spread = 16, up = 16, g = 16, floor = 0.15})
  return look(cam, HP + V3(0.3, 3.6, 0)), 44
end, focus = function() return 7 end, focusR = 3, far = 0.4}
-- 36  65.97-66.80  "Nothing else."  the champion stares at his hilt
L[36] = {t0 = 65.97, t1 = 66.80, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local c = champ(S)
  local head = c and c:FindFirstChild("Head") and c.Head.Position or CP + V3(0, 8, 0)
  local cam = (head + V3(-9.0, -3.4, 3.6)):Lerp(head + V3(-8.0, -3.0, 3.0), S.ease(k))
  common(S, t, cam, {tag = false})
  if c then H.arm(c, 95, 35); S.face(c, "shock"); H.breakBlade(c, true); M.lookAt(c, (H.bladeCF(c) or CF(CP)).Position, 1) end
  return look(cam, head + V3(0, -2.4, 0)), 50
end, focus = function() return 6.5 end, focusR = 3, far = 0.4}
-- 37  66.80-69.51  "Gold pieces rained down onto the sand."  high and wide: gold falling all over the arena, everyone looking up
L[37] = {t0 = 66.80, t1 = 69.51, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7972, 18, 30):Lerp(V3(7976, 15, 27), S.ease(k))
  local h = common(S, t, cam, {tagLift = 1.3})
  if h then H.arm(h, 70, 25); M.lookAt(h, HP + V3(0, 20, 0), 0.6) end
  local c = champ(S); if c then H.arm(c, 95, 35); S.face(c, "shock"); H.breakBlade(c, true) end
  fansLook(S, t, cam, "cheer", 66.9, HP + V3(0, 25, 0), nil, false)
  -- gold falls from the sky (fresh rain, not the impact burst)
  for i = 1, 80 do
    local p = S.act("Gold" .. i)
    if p then
      local x = HP.X + (H.hash(i, 11) - 0.5) * 60; local z = HP.Z + (H.hash(i, 12) - 0.5) * 50
      local y0 = 26 + H.hash(i, 13) * 24
      local y = y0 - (t - 66.8) * (7 + 3 * H.hash(i, 14))
      if y < 0.15 then y = 0.15 end
      local sp = (t - 66.8) * (4 + 6 * H.hash(i, 15))
      p.CFrame = CF(x + 0.6 * sin(t * 3 + i), y, z + 0.6 * cos(t * 2.5 + i)) * CFrame.Angles(sp, sp * 0.8 + i, sp * 0.3)
    end
  end
  if t > 66.85 and once(S, "spk") then S.rate("Spark", 0) end
  return look(cam, HP + V3(4, 4, -2)), 62
end, focus = function() return 32 end, focusR = 20, far = 0.08}
-- 38  69.51-71.67  "I told him, 'Lucky hit.'"  the kid, sword on his shoulder, says it to the champion's face
L[38] = {t0 = 69.51, t1 = 71.67, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8001.8, 3.6, 0.6):Lerp(V3(8001.4, 3.7, 1.2), S.ease(k))
  local h = common(S, t, cam, {tagLift = 1.0})
  if h then H.arm(h, lerp(110, 168, sm(69.6, 70.1, t)), lerp(25, 70, sm(69.6, 70.1, t))); S.hface(h, "winning"); M.lookAt(h, CP + V3(0, 7, 0), 1)
    if t > 70.15 and t < 71.1 then M.talk(h, t, "Hero", 1.0) end end
  local c = champ(S); if c then H.arm(c, 80, 35); S.face(c, "shock"); H.breakBlade(c, true); M.lookAt(c, HP + V3(0, 3, 0), 1) end
  for i = 1, 80 do local p = S.act("Gold" .. i); if p then local x = HP.X + (H.hash(i, 11) - 0.5) * 30; local z = HP.Z + (H.hash(i, 12) - 0.5) * 24; p.CFrame = CF(x, 0.15, z) * CFrame.Angles(0, i, 0) end end
  return look(cam, HP + V3(0, 3.4, 0)), 42
end, focus = function() return 5.2 end, focusR = 3, far = 0.45}
-- ===================== THE KING =====================
local function kingAt(S, t, standT)
  local kg = S.act("King"); if not kg then return end
  local st = sm(standT or 72.0, (standT or 72.0) + 0.5, t)
  local seat = V3(8000.2, 8.94, -60.0)
  H.place(kg, seat:Lerp(H.LOGE, st), rad(180))
  if st < 0.5 then M.idle(kg, t, 0.1, {sit = {t, 1 - st * 2}}) end
  return kg, st
end
local function pale(kg, x)
  local hd = kg and kg:FindFirstChild("Head"); if not hd then return end
  if not kg:GetAttribute("Skin") then kg:SetAttribute("Skin", hd.Color) end
  hd.Color = kg:GetAttribute("Skin"):Lerp(Color3.fromRGB(240, 240, 236), x)
end
-- 39  71.67-73.84  "The king stood up. His face was white."  up from the sand to the royal box
L[39] = {t0 = 71.67, t1 = 73.84, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8003.0, 11.5, -45):Lerp(V3(8002.4, 12.0, -48), S.ease(k))
  common(S, t, cam, {tag = false, skip = {King = true}})
  local kg = kingAt(S, t, 71.95)
  if kg then S.face(kg, t > 72.4 and "shock" or "smug"); pale(kg, sm(72.6, 73.4, t)) end
  return look(cam, H.LOGE + V3(0, 4.0, 0)), 44
end, focus = function() return 11 end, focusR = 8, far = 0.3}
-- 40  73.84-75.13  "Break that sword!"  he points down at the kid and roars it
L[40] = {t0 = 73.84, t1 = 75.13, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8001.8, 11.6, -49.5):Lerp(V3(8001.5, 11.8, -51.2), S.ease(k))
  common(S, t, cam, {tag = false, skip = {King = true}})
  local kg = S.act("King")
  if kg then H.place(kg, H.LOGE, rad(180)); M.gesture(kg, t, "point", 73.6, {holdAt = 0.5}); S.face(kg, "angry"); pale(kg, 1); M.talk(kg, t, "King", 1.3) end
  return look(cam, H.LOGE + V3(0, 4.4, 0)), 40, 0.004
end, focus = function() return 7 end, focusR = 3, far = 0.4}
-- ===================== TWENTY GUARDS =====================
local NG = 20
local RING = 4.6
local function guardPos(i, t)
  local a = (i - 1) / NG * math.pi * 2 + 0.12
  local ring = HP + V3(RING * cos(a), 0, RING * sin(a))
  local start = V3(HP.X + (i - NG / 2) * 1.6, 0, -16)
  local u = clamp((t - (75.2 + (i % 5) * 0.05)) / 1.5, 0, 1)
  local e = u * u * (3 - 2 * u)
  local p = start:Lerp(ring, e)
  local hop = 3.2 * sin(math.pi * clamp((t - 75.2) / 0.55, 0, 1))
  return p + V3(0, hop, 0), math.atan2(-(HP.X - ring.X), -(HP.Z - ring.Z)), u
end
local function guards(S, t, strikeT, broken)
  for i = 1, NG do
    local g = S.act("Guard" .. i)
    if g then
      local pos, yaw, u = guardPos(i, t)
      H.place(g, pos, yaw)
      if u < 1 then M.set(g, {idle = {t, 1 - math.min(1, u * 4)}, run = {t * 1.3 + i, math.max(0.0001, math.min(1, u * 4))}}) else M.idle(g, t, i * 0.3) end
      if strikeT then H.chop(g, t, strikeT, strikeT + 0.25, {up = 205, down = 118, wind = 0.5}) else H.arm(g, 60, 20) end
      if broken ~= nil then H.breakBlade(g, broken) end
      S.face(g, (broken and "shock") or "angry")
    end
  end
end
-- 41  75.13-77.76  "Twenty guards jumped down and swung at it together."  high crane: they vault the barrier and close a ring
L[41] = {t0 = 75.13, t1 = 77.76, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7999, 26, 24):Lerp(V3(7998.4, 22, 19), S.ease(k))
  local h = common(S, t, cam, {tagLift = 1.6, skip = {}})
  if h then H.arm(h, lerp(70, 150, sm(76.6, 77.2, t)), 20); S.hface(h, "determined") end
  for i = 1, NG do local g = S.act("Guard" .. i); if g then H.breakBlade(g, false) end end
  guards(S, t, 77.5, false)
  return look(cam, HP + V3(0, 1, -2)), 52
end, focus = function() return 26 end, focusR = 14, far = 0.1}
-- 42  77.76-79.91  "Twenty blades broke at once."  ground level: twenty blades hit the old sword and burst together
L[42] = {t0 = 77.76, t1 = 79.91, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = (HP + V3(5.5, 9.5, 5.5)):Lerp(HP + V3(6.2, 10.2, 6.2), S.ease(k))
  local h = common(S, t, cam, {tagLift = 1.6})
  if h then H.arm(h, 150, 20); S.hface(h, t > 78.6 and "powered" or "determined") end
  local TB = 78.48
  guards(S, t, TB - 0.25, t >= TB)
  local tp = h and H.tip(h) or HP + V3(0, 7, 0)
  H.flash(S, "Flash", t, TB, tp, 5, 0.22)
  H.pieces(S, "GShard", 60, t, TB, tp, {spread = 18, up = 12, g = 30, floor = 0.1})
  if t > TB and once(S, "spk") then H.burst(S, "Spark", tp, 160); H.burst(S, "Dust", HP + V3(0, 0.4, 0), 110) end
  return look(cam, HP + V3(0, 3.2, 0)), 62, 0.003 + 0.05 * sm(TB, TB + 0.05, t) * (1 - sm(TB + 0.1, TB + 1.0, t))
end, focus = function() return 11 end, focusR = 7, far = 0.25}
-- 43  79.91-83.35  "Then every tag in the arena turned to face my sword."  slow orbit: hundreds of tags swing round to the old blade
L[43] = {t0 = 79.91, t1 = 83.35, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = (HP + V3(-1.6, 9.0, -7.5)):Lerp(HP + V3(-1.0, 8.4, -5.6), S.ease(k))
  local h = common(S, t, cam, {tagLift = 1.8})
  if h then H.arm(h, 150, 20); S.hface(h, "powered") end
  guards(S, 90, nil, true)
  for i = 1, NG do local g = S.act("Guard" .. i); if g then H.arm(g, 40, 30); S.face(g, "shock"); M.lookAt(g, HP + V3(0, 7, 0), 1) end end
  local tip = h and H.tip(h) or HP + V3(0, 7, 0)
  local turn = sm(80.3, 82.3, t)
  H.crowdTags(S, cam, 1, tip, turn, t, H.LOGE)
  H.fence(S, t, nil, nil, tip, 140)
  for i = 1, 10 do local m = S.act("Fan" .. i); if m then local tp = H.tip(m); if tp then
    local p = tp + V3(0, 1.3, 0); local f = H.LOGE:Lerp(V3(tip.X, p.Y, tip.Z), turn); H.tag(S, "FTag" .. i, p, f, 1, 0) end end end
  H.kidGlow(h, 0.25 * turn)
  return look(cam, V3(7999, 4, 40)), 62
end, focus = function() return 38 end, focusR = 25, far = 0.05}
-- ===================== GRANDMA =====================
-- 44  83.35-85.42  "Grandma leaned over the rail and smiled."  low and close: she leans in
L[44] = {t0 = 83.35, t1 = 85.42, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7989.4, 3.0, 36.6):Lerp(V3(7989.1, 3.2, 37.4), S.ease(k))
  common(S, t, cam, {tag = false, skip = {Grandma = true}})
  local g = S.act("Grandma")
  if g then H.place(g, H.GRAN, 0); local l = sm(83.4, 84.2, t); M.over(g, {waist = {rad(-20) * l, 0, 0}, neck = {rad(8) * l, 0, 0}}); S.face(g, t > 84.5 and "smile" or "wise") end
  fansLook(S, t, cam, nil, nil, HP + V3(0, 4, 0), nil, false)
  return look(cam, H.GRAN + V3(0, 4.2, -0.6)), 42
end, focus = function() return 5.2 end, focusR = 2.5, far = 0.45}
-- 45  85.42-87.91  "Minus one doesn't mean worse than common."  her line, push in from the other side
L[45] = {t0 = 85.42, t1 = 87.91, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7988.8, 4.4, 36.2):Lerp(V3(7988.6, 4.5, 37.2), S.ease(k))
  common(S, t, cam, {tag = false, skip = {Grandma = true}})
  local g = S.act("Grandma")
  if g then H.place(g, H.GRAN, rad(-15)); M.over(g, {waist = {rad(-20), 0, 0}}); S.face(g, "smile"); M.talk(g, t, "Grandma", 1.0); M.lookAt(g, HP + V3(0, 4, 0), 0.25) end
  return look(cam, H.GRAN + V3(0, 4.4, -0.6)), 40
end, focus = function() return 4.8 end, focusR = 2.5, far = 0.45}
-- 46  87.91-90.60  "It means it came before number one."  the old blade wakes: gold light, an ancient -1, a beam to the sky
L[46] = {t0 = 87.91, t1 = 90.60, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(8001.6, 1.0, 1.2):Lerp(V3(8002.2, 0.9, 1.9), S.ease(k))
  local h = common(S, t, cam, {tag = false})
  if h then H.arm(h, 150, 15); S.hface(h, "powered") end
  local glow = sm(88.3, 89.2, t)
  H.kidGlow(h, glow)
  local tp = h and H.tip(h) or HP + V3(0, 7, 0)
  H.tag(S, "HTag", tp + V3(0, 1.4, 0), cam, 1 - sm(88.6, 88.8, t), 0)
  H.tag(S, "HTagGold", tp + V3(0, 1.8, 0), cam, sm(88.75, 88.95, t), sm(88.9, 89.05, t) * (1 - sm(89.05, 89.4, t)))
  local ray = S.act("Ray"); if ray then ray:PivotTo(CF(tp + V3(0, 20, 0))) end
  H.flash(S, "Flash", t, 88.85, tp, 4, 0.25)
  if t > 88.85 and once(S, "spk") then H.burst(S, "Spark", tp, 140) end
  return look(cam, HP + V3(0.6, 5.2, 0)), 60, 0.002 + 0.02 * sm(88.85, 88.9, t) * (1 - sm(88.95, 89.5, t))
end, focus = function() return 5 end, focusR = 5, far = 0.3}
-- 47  90.60-92.70  "I didn't need a real number anymore."  the kid grins, glowing sword on his shoulder, the fence crowd cheering behind
L[47] = {t0 = 90.60, t1 = 92.70, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  local cam = V3(7997.4, 3.6, -2.6):Lerp(V3(7997.2, 3.7, -1.8), S.ease(k))
  local h = common(S, t, cam, {tag = false, hero = {HP, rad(20)}})
  if h then H.arm(h, 168, 70); S.hface(h, "winning"); H.kidGlow(h, 1) end
  local hd = (h and h:FindFirstChild("Head")) and h.Head.Position or HP + V3(0, 4.5, 0)
  H.tag(S, "HTagGold", hd + V3(0, 2.3, 0), cam, 1, 0)
  fansLook(S, t, cam, "cheer", 90.4, HP + V3(0, 4, 0), nil, false)
  return look(cam, HP + V3(0, 4.6, 0)), 50
end, focus = function() return 6.4 end, focusR = 4, far = 0.35}
-- 48  92.70-96.46  "Up in the royal box, the king drew a sword I had never seen."  the sky darkens as he draws it
L[48] = {t0 = 92.70, t1 = 96.46, light = "golden",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  S.lerpLight("golden", "storm", sm(93.4, 95.6, t) * 0.75)
  local cam = V3(8004.5, 12.0, -40):Lerp(V3(8002.6, 12.5, -46), S.ease(k))
  common(S, t, cam, {tag = false, skip = {King = true}})
  local kg = S.act("King")
  if kg then H.place(kg, H.LOGE, rad(180)); pale(kg, 1); local d = sm(94.0, 95.3, t); H.arm(kg, lerp(25, 148, d), 15); S.face(kg, d > 0.6 and "smug" or "angry")
    H.tag(S, "KTag", V3(0, -300, 0), cam, 0) end
  local ray = S.act("Ray"); if ray then ray:PivotTo(CF(H.LOGE + V3(0, 30, 0))) end
  return look(cam, H.LOGE + V3(0, 5.5, 0)), lerp(48, 36, S.ease(k))
end, focus = function() return 30 end, focusR = 10, far = 0.25}
-- 49  96.46-98.74  "Its tag said one of one."  the black blade, and over it: 1 OF 1
L[49] = {t0 = 96.46, t1 = 98.74, light = "storm",
init = function(S) H.prepAll(S) end,
update = function(t, k, S)
  S.lerpLight("golden", "storm", 0.75)
  local kg = S.act("King")
  if kg then H.place(kg, H.LOGE, rad(180)); pale(kg, 1); H.arm(kg, 148 + 2 * sin(t * 2), 10); S.face(kg, "smug") end
  local tip = kg and H.tip(kg) or H.LOGE + V3(0, 14, 0)
  local cam = (tip + V3(3.0, -5.0, 12.5)):Lerp(tip + V3(2.4, -4.4, 10.5), S.ease(k))
  common(S, t, cam, {tag = false, skip = {King = true}})
  H.swordTag(S, "KTag", kg, cam, sm(97.55, 97.7, t), sm(97.68, 97.8, t) * (1 - sm(97.8, 98.2, t)), 2.0)
  if t > 97.6 and once(S, "spk") then H.burst(S, "Spark", tip + V3(0, 2, 0), 90) end
  return look(cam, tip + V3(0, -1.6, 0)), 56, 0.002
end, focus = function() return 8 end, focusR = 4, far = 0.45}
return L
