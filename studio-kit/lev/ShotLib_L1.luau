-- ReplicatedStorage.ShotLib_L1 (Claude, 12-07): shots 1-19 of "THE LEVIATHAN KNELT TO ME." (harbor, coins to soldiers)
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("LevHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos = math.rad, math.sin, math.cos
local function look(a, b) return CFrame.lookAt(a, b) end
local KIDS = {"TownKidBea", "TownKidFinn", "TownKidPip", "TownKidNell", "Mira"}
local KX = {TownKidBea = 14013.5, TownKidFinn = 14021, TownKidPip = 14025, TownKidNell = 14029, Mira = 14033}
local function idleAll(S, t, list) for i, n in ipairs(list) do local m = S.act(n); if m then M.idle(m, t, i * 0.77) end end end
local function crowdIdle(S, t) for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m.Name:sub(1, 5) == "Crowd" then M.idle(m, t, m:GetAttribute("Ph") or 0) end end end
local function prepAll(S) local list = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then list[#list + 1] = m end end; M.preload(list, {"idle", "walk", "run", "point", "cheer"}) end
-- throwing arm: wind up behind, swing forward, follow through
local function throw(m, t, ta)
  if not m then return end
  local u = (t - ta) / 0.42
  local a
  if u < 0 then a = -15 * H.sm(-1.2, 0, u)
  elseif u < 0.45 then a = -15 - 40 * H.sm(0, 0.45, u)
  else a = -55 + 175 * H.sm(0.45, 0.8, u) - 60 * H.sm(0.9, 2.2, u) end
  M.over(m, {rs = {rad(a), 0, rad(-6)}, waist = {rad(-8) * H.sm(0.4, 0.9, u) * (1 - H.sm(1.2, 2.4, u)), 0, 0}})
end
local function handPos(m) local h = m and m:FindFirstChild("RightHand"); return h and h.Position or V3() end
local GRP = RaycastParams.new(); GRP.FilterType = Enum.RaycastFilterType.Exclude
local function groundAt(S, x, z)
  GRP.FilterDescendantsInstances = {S.stage}
  local r = workspace:Raycast(V3(x, 60, z), V3(0, -120, 0), GRP)
  return r and r.Position.Y or -1
end
local function common(S, t)
  S._M = M; S._t = t
  H.world(S, t)
  idleAll(S, t, KIDS); crowdIdle(S, t)
  local h = S.act("Hero"); if h then M.idle(h, t, 0.3) end
  local p = S.act("Prince"); if p then M.idle(p, t, 1.9) end
end
-- 1  0.00-1.33  FRAME 0: a line of kids throws coins at once, crash push down onto them
L[1] = {t0 = 0.00, t1 = 1.33, light = "golden", need = {"Hero", "Coin7", "Leviathan"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local lv = S.act("Leviathan")
  if lv then
    local sw = 1.2 * sin(t * 2.4)
    H.K.pose(lv, {V3(13925, -60, -118), V3(13938, -26, -96), V3(13962 + sw, -21, -74), V3(13984, -18.5, -57), V3(13999 - sw, -16.5, -45), V3(14008, -15.5, -35.5 + 1.5 * t)},
      {headDir = V3(0.28, 0.04, 1).Unit, dorsal = Vector3.yAxis, jaw = 0})
  end
  local names = {"Hero", "TownKidBea", "Prince", "TownKidFinn", "TownKidPip", "TownKidNell", "Mira"}
  for i, n in ipairs(names) do
    local m = S.act(n); local ta = -0.25 + i * 0.07
    throw(m, t, ta)
    local hp = m and V3(m:GetPivot().X + 0.6, 3.2, -19.6) or V3()
    local land = V3(hp.X + (i % 3 - 1) * 2.5, H.WFULL, -27 - (i % 4) * 2.2)
    local cp = H.coin(S, "Coin" .. i, t, ta + 0.3, 1.15, hp, land, 7)
    H.ring(S, "Ring" .. i, t, ta + 1.45, land + V3(0, 0.05, 0), 3)
  end
  local e = S.ease(k)
  return look(V3(14031, 34, -58):Lerp(V3(14027, 17, -44), e), V3(14014, -9, -33):Lerp(V3(14016, -2, -24), e)), S.lerp(66, 56, e), 0.003
end, focus = function() return 30 end, focusR = 20, far = 0.08}
-- 2  1.33-3.31  "the sea gives you a creature": a little turtle pops up for Nell
L[2] = {t0 = 1.33, t1 = 3.31, light = "golden", need = {"LittleTurtle", "TownKidNell"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local nell = S.act("TownKidNell")
  H.ring(S, "Ring1", t, 1.55, V3(14029, H.WFULL + 0.05, -24.5), 4)
  local tu = S.act("LittleTurtle")
  local up = H.sm(1.95, 2.35, t)
  if tu then tu:PivotTo(CF(14029, -10 + 3.6 * up + 0.25 * sin(t * 3), -24.2) * CFrame.Angles(rad(-18) * up, rad(180), 0)) end
  local show = H.sm(2.4, 2.55, t)
  H.tag(S, "TagT", V3(14029, -1.0 + 0.2 * sin(t * 2), -24.4), show, 1 - H.sm(2.55, 2.75, t))
  if nell then
    local ch = H.sm(2.45, 2.7, t)
    M.over(nell, {ls = {rad(150) * ch, 0, rad(-14)}, rs = {rad(150) * ch, 0, rad(14)}, neck = {rad(-22) * (1 - ch) + rad(8) * ch, 0, 0}})
    S.face(nell, ch > 0.4 and "laugh" or "open")
  end
  return look(V3(14034.5, -2.4, -34):Lerp(V3(14033.5, -2.2, -32.6), S.ease(k)), V3(14029, -1.2, -22)), 50, 0.002
end, focus = function() return 9 end, focusR = 5, far = 0.3}
-- 3  3.31-4.50  "You throw one coin." Pip throws, the coin flies over the camera
L[3] = {t0 = 3.31, t1 = 4.50, light = "golden", need = {"TownKidPip", "Coin1"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local pip = S.act("TownKidPip")
  throw(pip, t, 3.35)
  local hp = V3(14025.6, 3.4, -19.8)
  H.coin(S, "Coin1", t, 3.67, 0.8, hp, V3(14023.5, H.WFULL, -30.5), 4.2)
  if pip then S.face(pip, "determined") end
  return look(V3(14023.6, -4.6, -27.8):Lerp(V3(14023.9, -4.2, -27.0), S.ease(k)), V3(14025, 2.4, -20)), 56, 0.002
end, focus = function() return 8 end, focusR = 4, far = 0.3}
-- 4  4.50-6.83  "Whatever comes up is yours. Forever." golden rings bloom under the whole jetty
L[4] = {t0 = 4.50, t1 = 6.83, light = "golden", need = {"Hero", "Ring5"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  for i = 1, 5 do H.ring(S, "Ring" .. i, t, 4.55 + i * 0.32, V3(14011 + i * 4.3, H.WFULL + 0.05, -24 - (i % 2) * 2.5), 5) end
  for i, n in ipairs(KIDS) do local m = S.act(n); if m then M.over(m, {neck = {rad(-24), 0, 0}, waist = {rad(-10), 0, 0}}) end end
  local e = S.ease(k)
  return look(V3(14002, 5, -50):Lerp(V3(14010, 4, -49), e), V3(14021, -1.5, -20)), 46, 0.0015
end, focus = function() return 32 end, focusR = 16, far = 0.1}
-- 5  6.83-8.06  "Most kids get a fish." a fish jumps in front of Finn
L[5] = {t0 = 6.83, t1 = 8.06, light = "golden", need = {"TownKidFinn", "Fish1"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local fp = H.fish(S, "Fish1", t, 6.9, 0.95, V3(14021.5, -7.5, -27.5), V3(14020.8, -7.5, -22.6), 9.5)
  if fp then H.tag(S, "Tag1", fp + V3(0, 2.6, 0), H.sm(7.15, 7.3, t), 1 - H.sm(7.3, 7.5, t)) end
  local f = S.act("TownKidFinn")
  if f then M.over(f, {neck = {rad(6), 0, 0}}); S.face(f, t > 7.35 and "deadpan" or "open") end
  return look(V3(14018.6, 1.2, -27.6):Lerp(V3(14019.0, 1.6, -26.6), S.ease(k)), V3(14021, 2.2, -20.5)), 52, 0.002
end, focus = function() return 7.5 end, focusR = 4, far = 0.3}
-- 6  8.06-9.89  "The number over it says one in two." fish after fish down the line
L[6] = {t0 = 8.06, t1 = 9.89, light = "golden", need = {"Fish5", "Tag5"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  for i, n in ipairs(KIDS) do
    local x = KX[n]; local ta = 8.05 + (i - 1) * 0.34
    local fp = H.fish(S, "Fish" .. i, t, ta, 0.85, V3(x + 0.5, -7.5, -27), V3(x - 0.3, -7.5, -22.5), 8.5)
    local pk = (t - ta) / 0.85
    H.tag(S, "Tag" .. i, (fp or V3(x, 6, -24.5)) + V3(0, 2.6, 0), H.sm(0.3, 0.42, pk), 1 - H.sm(0.42, 0.6, pk))
    local m = S.act(n); if m then S.face(m, pk > 0.4 and "deadpan" or "open") end
  end
  local e = S.ease(k)
  return look(V3(14011, 2.8, -31):Lerp(V3(14031, 2.8, -31), e), V3(14013, 2, -21):Lerp(V3(14033, 2, -21), e)), 54, 0.0015
end, focus = function() return 10 end, focusR = 6, far = 0.2}
-- serpent helper: base CF + head pose
local function serpent(S, t, y, lean)
  local s = S.act("Serpent"); if not s then return end
  s:PivotTo(CF(14022, y, -31) * CFrame.Angles(0, rad(180), 0))
  S.cj(s, "Neck", CFrame.Angles(rad(-12) * (lean or 0) + rad(3) * sin(t * 2.1), 0, rad(2) * sin(t * 1.3)))
  S.cj(s, "Head", CFrame.Angles(rad(8) * (lean or 0), rad(6) * sin(t * 1.7), 0))
  S.cj(s, "Tail", CFrame.Angles(0, rad(10) * sin(t * 2.4), 0))
  return s
end
-- 7  9.89-11.69  "The duke's son got a sea serpent." it bursts out beside the jetty
L[7] = {t0 = 9.89, t1 = 11.69, light = "golden", need = {"Serpent", "Prince"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local up = 1 - (1 - H.sm(9.95, 10.75, t)) ^ 2
  serpent(S, t, -32 + 17.5 * up + 0.6 * sin(t * 2), 0)
  if t > 10.0 and not S._spr then S._spr = true; S.emit("Spray", 90) end
  local p = S.act("Prince")
  if p then local ch = H.sm(10.4, 10.7, t); M.over(p, {ls = {rad(155) * ch, 0, rad(-12)}, rs = {rad(155) * ch, 0, rad(12)}}); S.face(p, ch > 0.5 and "laugh" or "open") end
  return look(V3(14011.5, 0.6, -13.5):Lerp(V3(14012.5, 0.9, -14.2), S.ease(k)), V3(14021, 4 + 6 * up, -30)), 54, 0.003 * (1 - H.sm(10.6, 11.3, t))
end, focus = function() return 18 end, focusR = 10, far = 0.15}
-- 8  11.69-13.28  "One in ten thousand." blue tag; the duke's son smug, points at me
L[8] = {t0 = 11.69, t1 = 13.28, light = "golden", need = {"Serpent", "Prince", "TagS"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local s = serpent(S, t, -15 + 0.6 * sin(t * 2), 1)
  local hd = s and s:FindFirstChild("Head", true)
  local hp = hd and hd.Position or V3(14021, 8, -25)
  H.tag(S, "TagS", hp + V3(0, 5.5, 0), H.sm(11.75, 11.9, t), 1 - H.sm(11.9, 12.15, t))
  local p = S.act("Prince")
  if p then M.gesture(p, t, "point", 12.2, {holdAt = 0.85}); M.lookAt(p, V3(14010, 3, -17.5), 0.8); S.face(p, "smug") end
  local h = S.act("Hero"); if h then S.hface(h, "overlooked") end
  return look(V3(14030.5, 1.0, -27.5):Lerp(V3(14029.6, 1.2, -26.6), S.ease(k)), V3(14018, 5.5, -21.5)), 54, 0.0015
end, focus = function() return 13 end, focusR = 7, far = 0.2}
-- 9  13.28-14.48  "I threw my coin," gold glint
L[9] = {t0 = 13.28, t1 = 14.48, light = "golden", need = {"Hero", "Coin1"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local h = S.act("Hero")
  throw(h, t, 13.32)
  if h then S.hface(h, "determined") end
  serpent(S, t, -15 + 0.6 * sin(t * 2), 1)
  local c = S.act("Coin1"); if c then c.Size = V3(0.2, 1.5, 1.5) end
  H.coin(S, "Coin1", t, 13.64, 0.78, V3(14010.6, 3.4, -18.2), V3(14004, H.WFULL, -31), 5.5)
  H.ring(S, "Ring1", t, 14.42, V3(14004, H.WFULL + 0.05, -31), 9)
  return look(V3(14000.8, 1.4, -22.8):Lerp(V3(14001.6, 1.7, -23.6), S.ease(k)), V3(14009.5, 2.6, -18.5)), 50, 0.002
end, focus = function() return 9.5 end, focusR = 5, far = 0.3}
-- 10  14.48-16.57  "...and the whole sea drained out of the harbor." high wide
L[10] = {t0 = 14.48, t1 = 16.57, light = "golden", need = {"WaterSlab", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  H.crowdPose(S, t, "gasp", H.sm(15.0, 15.6, t))
  local e = S.ease(k)
  return look(V3(14036, 34, 8):Lerp(V3(14034, 42, 12), e), V3(13955, -14, -78)), 66, 0.002 + 0.004 * H.sm(14.6, 15.2, t) * (1 - H.sm(15.8, 16.5, t))
end, focus = function() return 80 end, focusR = 60, far = 0.05}
-- 11  16.57-18.40  "Every ship sat down on the sand." low on the seabed
L[11] = {t0 = 16.57, t1 = 18.40, light = "golden", need = {"Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  if t > 17.17 and not S._d then S._d = true; S.emit("ShipDust", 120) end
  local sh = (t > 17.15 and t < 17.7) and 0.012 or 0.002
  return look(V3(13968, -21.5, 2):Lerp(V3(13970, -21, 4), S.ease(k)), V3(14002, -9, 18)), 58, sh
end, focus = function() return 36 end, focusR = 20, far = 0.1}
-- the Leviathan in every later harbor shot
local function lev(S, t) return H.lev(S, t) end
-- 12  18.40-19.72  "Then something..." the sand bulges and cracks with gold light (over the hero's shoulder)
L[12] = {t0 = 18.40, t1 = 19.72, light = "golden", need = {"Hero", "Mound", "Leviathan"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  lev(S, t)
  local x = H.sm(18.5, 19.7, t)
  local mo = S.act("Mound"); if mo then mo.CFrame = CF(13966, -42 + 10 * x, -55) end
  for i = 1, 6 do local c = S.act("Crack" .. i); if c then c.Transparency = 1 - 0.9 * H.sm(18.7 + i * 0.1, 19.2 + i * 0.1, t) end end
  local h = S.act("Hero"); if h then S.hface(h, "shocked"); M.lookAt(h, V3(13966, -20, -55), 0.7) end
  H.crowdPose(S, t, "look", 1)
  return look(V3(14012.5, 4.4, -13.5):Lerp(V3(14012.0, 4.2, -14.3), S.ease(k)), V3(13968, -19, -55)), 44, 0.002 + 0.006 * x
end, focus = function() return 50 end, focusR = 30, far = 0.08}
-- 13  19.72-21.50  "...stood up, taller than the lighthouse." low angle from the jetty
L[13] = {t0 = 19.72, t1 = 21.50, light = "golden", need = {"Hero", "Leviathan"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local head = lev(S, t)
  if t > 19.75 and not S._b then S._b = true; S.emit("SandBurst", 160) end
  local mo = S.act("Mound"); if mo then mo.Transparency = 1 end
  for i = 1, 6 do local c = S.act("Crack" .. i); if c then c.Transparency = 1 end end
  local hp = head and head.Position or V3(13971, 40, -46)
  local aim = V3(13950, 20, -62):Lerp(V3(13958, math.max(30, hp.Y * 0.62), -60), H.sm(19.8, 21.2, t))
  return look(V3(14005, 0.4, -15.5):Lerp(V3(14006, 0.2, -14.5), S.ease(k)), aim), 74, 0.004 + 0.01 * H.sm(19.75, 20.0, t) * (1 - H.sm(20.4, 21.0, t))
end, focus = function() return 60 end, focusR = 50, far = 0.05}
-- 14  21.50-22.59  "A Leviathan." the head roars
L[14] = {t0 = 21.50, t1 = 22.59, light = "golden", need = {"Leviathan"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local head = lev(S, t)
  if t > 21.7 and not S._r then S._r = true; S.emit("RoarSpray", 120) end
  local hp = head.Position
  local from = hp + V3(26, -12, -22):Lerp(V3(23, -11, -19), S.ease(k))
  return look(from, (head * CF(0, 0, -6 * H.K.H)).Position), 52, 0.003 + 0.006 * H.sm(21.6, 21.8, t)
end, focus = function() return 34 end, focusR = 14, far = 0.15}
-- 15  22.59-24.51  "One in ten million." rainbow tag slams in; tiny kids in the foreground
L[15] = {t0 = 22.59, t1 = 24.51, light = "golden", need = {"Leviathan", "TagL"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  local head = lev(S, t)
  H.tag(S, "TagL", head.Position + V3(0, 20, 0), H.sm(22.62, 22.74, t), 1 - H.sm(22.74, 23.05, t))
  H.crowdPose(S, t, "look", 1)
  local h = S.act("Hero"); if h then M.lookAt(h, head.Position, 0.9) end
  return look(V3(14028, 2.6, -7):Lerp(V3(14027, 3.2, -8.5), S.ease(k)), V3(13980, 52, -50)), 72, 0.002
end, focus = function() return 70 end, focusR = 60, far = 0.04}
-- 16  24.51-26.14  "The king has one law." the black rock castle at the far end of the bay
L[16] = {t0 = 24.51, t1 = 26.14, light = "golden", need = {"BigTurtle"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t)
  lev(S, t)
  local e = S.ease(k)
  return look(V3(13915, 14, -118):Lerp(V3(13911, 15, -126), e), V3(13878, 22, -205)), 48, 0.002
end, focus = function() return 90 end, focusR = 60, far = 0.04}
-- soldiers: two rows running west along the jetty, front stops near the hero
local function soldiers(S, t)
  for i = 1, 16 do
    local m = S.act("Soldier" .. i); if not m then break end
    local r = (i - 1) % 2; local c = (i - 1) // 2
    local z = r == 0 and -17.0 or -15.1
    local x0 = 14070 + c * 3.2
    local stop = 14016 + c * 2.7
    local tStop = 26.3 + (x0 - stop) / 6.4
    local x = (t < tStop) and (x0 - 6.4 * math.max(0, t - 26.3)) or stop
    local frz = H.sm(tStop, tStop + 0.6, t)
    local y = groundAt(S, x, z) + (m:GetAttribute("Hip") or 3)
    m:PivotTo(CF(x, y, z) * CFrame.Angles(0, rad(90), 0))
    local dist = math.max(0, math.min(t, tStop) - 26.3) * 6.4
    M.set(m, {idle = {t + i, 0.0001}, run = {dist / 10.8 + i * 0.3, 1}})
    if frz > 0.5 then S.face(m, "shock") end
  end
  local cap = S.act("Captain")
  if cap then
    local x0, stop = 14067, 14018.5
    local tStop = 26.3 + (x0 - stop) / 6.4
    local x = (t < tStop) and (x0 - 6.4 * math.max(0, t - 26.3)) or stop
    local frz = H.sm(tStop, tStop + 0.6, t)
    cap:PivotTo(CF(x, groundAt(S, x, -16) + (cap:GetAttribute("Hip") or 3), -16) * CFrame.Angles(0, rad(90), 0))
    M.set(cap, {idle = {t, frz}, run = {math.max(0, math.min(t, tStop) - 26.3) * 6.4 / 10.8, math.max(1 - frz, 0.0001)}})
    S.face(cap, "angry")
  end
end
L.soldiers = soldiers
-- 17  26.14-28.88  "Anything that rare belongs to him. Forever." soldiers pour onto the jetty
L[17] = {t0 = 26.14, t1 = 28.88, light = "golden", need = {"Soldier12", "Captain"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t); lev(S, t); soldiers(S, t)
  return look(V3(14021, 2.4, -16.2):Lerp(V3(14020, 2.2, -16.2), S.ease(k)), V3(14046, 3, -16.5)), 52, 0.0025
end, focus = function() return 22 end, focusR = 14, far = 0.12}
-- 18  28.88-30.28  "A hundred soldiers ran down..." low on the deck
L[18] = {t0 = 28.88, t1 = 30.28, light = "golden", need = {"Soldier14", "Captain"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t); lev(S, t); soldiers(S, t)
  return look(V3(14013.5, -0.2, -16.0), V3(14030, 3.2, -16.0)), 58, 0.004
end, focus = function() return 12 end, focusR = 8, far = 0.2}
-- 19  30.28-31.51  "...the dock with chains." over the soldiers toward the giant
L[19] = {t0 = 30.28, t1 = 31.51, light = "golden", need = {"Soldier14", "Leviathan"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t); local head = lev(S, t); soldiers(S, t)
  return look(V3(14042, 7, -11):Lerp(V3(14039, 7.5, -12), S.ease(k)), V3(13985, 50, -48)), 66, 0.003
end, focus = function() return 60 end, focusR = 45, far = 0.05}
return L
