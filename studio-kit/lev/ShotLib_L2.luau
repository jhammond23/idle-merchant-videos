-- ReplicatedStorage.ShotLib_L2 (Claude, 12-07): shots 20-37 of "THE LEVIATHAN KNELT TO ME." (the kneel to the swim)
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("LevHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local L1 = require(RS:WaitForChild("ShotLib_L1"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos = math.rad, math.sin, math.cos
local function look(a, b) return CFrame.lookAt(a, b) end
local KIDS = {"TownKidBea", "TownKidFinn", "TownKidPip", "TownKidNell", "Mira"}
local function prepAll(S) local list = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then list[#list + 1] = m end end; M.preload(list, {"idle", "walk", "run", "point", "cheer"}) end
local function common(S, t)
  S._M = M; S._t = t
  H.world(S, t)
  for i, n in ipairs(KIDS) do local m = S.act(n); if m then M.idle(m, t, i * 0.77) end end
  for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m.Name:sub(1, 5) == "Crowd" then M.idle(m, t, m:GetAttribute("Ph") or 0) end end
  local p = S.act("Prince"); if p then M.idle(p, t, 1.9) end
  if S.act("Soldier1") then L1.soldiers(S, t) end
  return H.lev(S, t)
end
local function heroIdle(S, t) local h = S.act("Hero"); if h then M.idle(h, t, 0.3) end; return h end
-- serpent on the seabed beside the jetty, head up at deck height
local function serpentSeabed(S, t, bow, hide, dn, dh, lean)
  local s = S.act("Serpent"); if not s then return end
  s:PivotTo(CF(14030.2, (s:GetAttribute("SeabedY") or -13), -29.4) * CFrame.Angles(0, rad(180), 0) * CFrame.Angles(-rad(lean or 0) * (bow or 0), 0, 0))
  S.cj(s, "Neck", CFrame.Angles(rad(28) * (dn or 1) * (bow or 0) + rad(14) * (hide or 0) + rad(2) * sin(t * 2), 0, 0))
  S.cj(s, "Head", CFrame.Angles(rad(30) * (dh or 1) * (bow or 0) + rad(10) * (hide or 0), 0, 0))
  return s
end
-- 20  31.51-33.50  "In front of the whole town, the Leviathan..." wide from the quay crowd
L[20] = {t0 = 31.51, t1 = 33.50, light = "golden", need = {"Leviathan", "Crowd8", "Soldier10"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); heroIdle(S, t)
  H.crowdPose(S, t, "gasp", 1)
  return look(V3(14052, 11, 4):Lerp(V3(14049, 10, 1), S.ease(k)), V3(13995, 30, -42)), 68, 0.002
end, focus = function() return 60 end, focusR = 45, far = 0.05}
-- 21  33.50-34.93  "...lowered its giant head." low behind the hero, the head comes down
L[21] = {t0 = 33.50, t1 = 34.93, light = "golden", need = {"Leviathan", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); local h = heroIdle(S, t)
  if h then S.hface(h, "shocked"); M.lookAt(h, head.Position, 0.9) end
  local hp = head.Position
  return look(V3(14013.2, 0.2, -12.2), V3(14010, 3, -17.5):Lerp(hp, 0.55)), 70, 0.003
end, focus = function() return 9 end, focusR = 8, far = 0.08}
-- 22  34.93-36.77  "It knelt. To me." low on the seabed: the head bowed at the jetty edge before the kid
L[22] = {t0 = 34.93, t1 = 36.77, light = "golden", need = {"Leviathan", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); local h = heroIdle(S, t)
  if h then S.hface(h, "shocked"); M.lookAt(h, (head * CF(0, 2 * H.K.H, -7 * H.K.H)).Position, 0.8) end
  S.flashLevel = 0.18 * (1 - H.sm(35.1, 35.8, t)) * H.sm(35.0, 35.08, t)
  local e = S.ease(k)
  return look(V3(13968, 10, -26):Lerp(V3(13970, 9.5, -26.5), e), V3(14008, 2.8, -22.5)), 56, 0.002
end, focus = function() return 22 end, focusR = 14, far = 0.08}
-- 23  36.77-38.13  "The soldiers froze." frozen mid-stride
L[23] = {t0 = 36.77, t1 = 38.13, light = "golden", need = {"Soldier12", "Captain"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t); heroIdle(S, t)
  return look(V3(14007, 4.5, -7.5):Lerp(V3(14007.8, 4.4, -8.2), S.ease(k)), V3(14025, 3, -16.2)), 52, 0.0015
end, focus = function() return 11 end, focusR = 7, far = 0.15}
-- 24  38.13-39.56  "Even the sea serpent bowed." on the seabed below the duke's son
L[24] = {t0 = 38.13, t1 = 39.56, light = "golden", need = {"Serpent", "Prince"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t); heroIdle(S, t)
  serpentSeabed(S, t, H.sm(38.2, 39.0, t), nil, -2.0, -1.2, 14)
  local p = S.act("Prince"); if p then S.face(p, "shock"); M.lookAt(p, V3(14031, 8, -26), 0.8) end
  local e = S.ease(k)
  return look(V3(14050, 16, -20.5):Lerp(V3(14049, 15, -21.5), e), V3(14029, 9, -27):Lerp(V3(14029, 6, -26), e)), 60, 0.0015
end, focus = function() return 22 end, focusR = 12, far = 0.08}
-- 25  39.56-42.59  the duke's son: "My father will buy that monster!"
L[25] = {t0 = 39.56, t1 = 42.59, light = "golden", need = {"Prince", "Leviathan"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); heroIdle(S, t); serpentSeabed(S, t, 1)
  local p = S.act("Prince")
  if p then
    p:PivotTo(CF(14017, -1 + (p:GetAttribute("Hip") or 3), -19.2) * CFrame.Angles(0, rad(60), 0))
    M.gesture(p, t, "point", 40.4, {holdAt = 0.85}); M.lookAt(p, V3(14010, 3.5, -17.5), 0.5)
    S.face(p, "angry"); M.talk(p, t, "Prince", 1.1)
  end
  return look(V3(14011.8, 3.8, -17.2):Lerp(V3(14012.4, 3.8, -17.6), S.ease(k)), V3(14017, 3.7, -19.2)), 50, 0.0015
end, focus = function() return 9.5 end, focusR = 4, far = 0.3}
-- 26  42.59-44.36  me: "Ask it." with the giant eye behind me
L[26] = {t0 = 42.59, t1 = 44.36, light = "golden", need = {"Hero", "Leviathan"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); local h = heroIdle(S, t)
  if h then
    M.lookAt(h, V3(14017, 3.5, -19.2), 0.85)
    local j = M.lipAt and select(1, M.lipAt("Hero", t)) or 0
    S.hface(h, j > 0.5 and "grin2" or (j > 0.14 and "grin1" or "grin0"))
  end
  return look(V3(14015.5, 3.9, -16.0):Lerp(V3(14015.0, 3.9, -16.3), S.ease(k)), V3(14010, 3.8, -17.7)), 46, 0.0015
end, focus = function() return 7.5 end, focusR = 3, far = 0.45}
-- 27  44.36-45.66  "The Leviathan sniffed him."
L[27] = {t0 = 44.36, t1 = 45.66, light = "golden", need = {"Prince", "Leviathan"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head, c, o = common(S, t); heroIdle(S, t); serpentSeabed(S, t, 1)
  local p = S.act("Prince")
  if p then S.face(p, "shock"); M.over(p, {waist = {rad(10) * H.sm(44.8, 45.1, t), 0, 0}}); M.lookAt(p, (head * CF(0, 0, -13 * H.K.H)).Position, 0.9) end
  return look(V3(14025, 7, -12.5):Lerp(V3(14024, 6.5, -13), S.ease(k)), V3(14014, 2.5, -22)), 58, 0.0015
end, focus = function() return 12 end, focusR = 6, far = 0.2}
-- 28  45.66-47.50  "He hid behind his own sea serpent."
L[28] = {t0 = 45.66, t1 = 47.50, light = "golden", need = {"Prince", "Serpent"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t); heroIdle(S, t)
  local x = H.sm(45.7, 46.3, t)
  serpentSeabed(S, t, 1 - x, x)
  local p = S.act("Prince")
  if p then
    M.walk(p, t, 45.7, 46.35, V3(14017, 0, -19.2), V3(14034.5, 0, -18.2), {run = true})
    local cr = H.sm(46.25, 46.6, t)
    M.over(p, {waist = {rad(-32) * cr, 0, 0}, neck = {rad(20) * cr, 0, 0}, lk = {rad(-60) * cr, 0, 0}, rk = {rad(-60) * cr, 0, 0}, lh = {rad(40) * cr, 0, 0}, rh = {rad(40) * cr, 0, 0}, root = CF(0, -1.2 * cr, 0)})
    S.face(p, "shock")
  end
  return look(V3(14021, 15, -31):Lerp(V3(14021.8, 14, -30.2), S.ease(k)), V3(14032, 2, -19.5)), 56, 0.0015
end, focus = function() return 12 end, focusR = 6, far = 0.2}
-- 29  47.50-49.69  "Its neck lay across the dock like a bridge." high over the quay
L[29] = {t0 = 47.50, t1 = 49.69, light = "golden", need = {"Leviathan", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  common(S, t); heroIdle(S, t)
  return look(V3(14032, 27, 1):Lerp(V3(14030, 29, -1), S.ease(k)), V3(13998, -4, -44)), 64, 0.0015
end, focus = function() return 50 end, focusR = 40, far = 0.05}
-- hero climbing onto the head and up to the crown
local KH = H.K.H
local RIDGE = {CF(0, 1.95 * KH, -13.6 * KH), CF(0, 2.6 * KH, -9.0 * KH), CF(0, 3.2 * KH, -5.5 * KH), H.CROWN}
local function climb(S, t, h, head)
  if not h then return end
  local hip = h:GetAttribute("Hip") or 3
  if t < 50.2 then
    M.walk(h, t, 49.7, 50.2, V3(14010, 0, -17.5), V3(14010, 0, -19.6), {face = 0})
    return
  end
  local function onHead(u)
    local seg = math.clamp(u * 3, 0, 2.999); local i = math.floor(seg); local f = seg - i
    return (head * RIDGE[i + 1]).Position:Lerp((head * RIDGE[i + 2]).Position, f)
  end
  if t < 50.65 then
    local u = H.sm(50.2, 50.65, t)
    local p0 = V3(14010, -1, -19.6); local p1 = onHead(0)
    local p = p0:Lerp(p1, u) + V3(0, 2.5 * sin(u * math.pi), 0)
    h:PivotTo(CF(p + V3(0, hip, 0)) * CFrame.Angles(0, 0, 0))
    M.set(h, {idle = {t, 0.3}, run = {u * 0.8, 0.7}})
    M.over(h, {ls = {rad(150) * (1 - u), 0, 0}, rs = {rad(150) * (1 - u), 0, 0}})
    return
  end
  local u = H.sm(50.65, 51.7, t)
  local p = onHead(u)
  local fwd = (onHead(math.min(1, u + 0.05)) - onHead(math.max(0, u - 0.05))); fwd = V3(fwd.X, 0, fwd.Z)
  local yaw = fwd.Magnitude > 0.05 and M.yawOf(fwd.Unit) or math.pi
  h:PivotTo(CF(p + V3(0, hip, 0)) * CFrame.Angles(0, yaw, 0))
  M.set(h, {idle = {t, 1 - math.sin(u * math.pi)}, walk = {u * 2.6, math.max(0.0001, math.sin(u * math.pi))}})
end
-- 30  49.69-51.80  "You would have climbed on too. So did I."
L[30] = {t0 = 49.69, t1 = 51.80, light = "golden", need = {"Leviathan", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); local h = S.act("Hero")
  climb(S, t, h, head)
  if h then S.hface(h, t > 50.9 and "grin1" or "determined") end
  local hp = h and h:GetPivot().Position or V3(14010, 3, -20)
  return look(V3(14038, 7, -27):Lerp(V3(14036, 15, -31), S.ease(k)), hp:Lerp(V3(14010, 8, -30), 0.3)), 62, 0.0015
end, focus = function() return 22 end, focusR = 10, far = 0.1}
-- riding: stand on the crown
local function ride(S, t, head, extraYaw)
  local h = S.act("Hero"); if not h then return end
  H.heroOnHead(S, h, head, extraYaw)
  M.idle(h, t, 0.3)
  M.over(h, {ls = {rad(55), 0, rad(-25)}, le = {rad(40), 0, 0}})
  return h
end
-- 31  51.80-53.64  "It lifted me higher than the lighthouse." crane up with the head
L[31] = {t0 = 51.80, t1 = 53.64, light = "golden", need = {"Leviathan", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  local h = ride(S, t, head)
  if h then S.hface(h, "grin2") end
  local hp = h and h:GetPivot().Position or head.Position
  local e = S.ease(k)
  local from = hp + V3(-13 - 1.2 * e, 6 - 2 * e, 7 + 1 * e)
  return look(from, hp + V3(0, 0.5, 0)), 56, 0.0025
end, focus = function() return 16 end, focusR = 8, far = 0.08}
-- 32  53.64-55.49  "The sea rushed back in under us." aerial looking up the bay
L[32] = {t0 = 53.64, t1 = 55.49, light = "golden", need = {"Leviathan", "WaterSlab", "WaveFront"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); ride(S, t, head)
  return look(V3(14026, 64, 46):Lerp(V3(14022, 62, 40), S.ease(k)), V3(13935, -8, -120)), 70, 0.002
end, focus = function() return 120 end, focusR = 90, far = 0.04}
-- 33  55.49-57.61  "The tall ships looked like bath toys." over my shoulder, straight down
L[33] = {t0 = 55.49, t1 = 57.61, light = "golden", need = {"Leviathan", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); local h = ride(S, t, head)
  if h then M.lookAt(h, V3(14002, -6, 22), 0.9) end
  local hc = h and h:GetPivot() or head
  local fw = V3(hc.LookVector.X, 0, hc.LookVector.Z).Unit
  local rt = V3(hc.RightVector.X, 0, hc.RightVector.Z).Unit
  local e = S.ease(k)
  local from = hc.Position + fw * 1.0 + rt * (5.5 + 0.9 * e) + V3(0, 5.5 + 0.9 * e, 0)
  return look(from, V3(14001, 2, 18)), 64, 0.002
end, focus = function() return 110 end, focusR = 60, far = 0.02}
-- 34  57.61-60.62  the captain: "The king will hear about this!"
L[34] = {t0 = 57.61, t1 = 60.62, light = "golden", need = {"Captain"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); ride(S, t, head)
  local c = S.act("Captain")
  if c then
    c:PivotTo(CF(14018.5, -1 + (c:GetAttribute("Hip") or 3), -16) * CFrame.Angles(0, rad(70), 0)); M.idle(c, t, 0.5)
    M.lookAt(c, head.Position, 0.8); S.face(c, "angry"); M.talk(c, t, "Captain", 1.1)
    local sh = sin(t * 18) * H.sm(58.9, 59.1, t)
    M.over(c, {rs = {rad(150 + 12 * sh), 0, rad(8)}, re = {rad(30), 0, 0}})
  end
  local e = S.ease(k)
  return look(V3(14024.6, 0.8, -16.2):Lerp(V3(14023.6, 1.3, -16.9), e), V3(14009, 16, -22):Lerp(V3(14006, 22, -24), e)), 66, 0.0015
end, focus = function() return 12 end, focusR = 30, far = 0.05}
-- 35  60.62-63.05  me: "Good. Let's go tell him." on the crown, pointing north
L[35] = {t0 = 60.62, t1 = 63.05, light = "golden", need = {"Leviathan", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  local h = S.act("Hero")
  if h then
    H.heroOnHead(S, h, head, 0); M.idle(h, t, 0.3)
    M.gesture(h, t, "point", 61.5, {holdAt = 0.85})
    local j = select(1, M.lipAt("Hero", t))
    S.hface(h, j > 0.5 and "grin2" or (j > 0.14 and "grin1" or "grin0"))
  end
  local hc = h and h:GetPivot() or head
  local from = hc.Position + hc.LookVector * 9.5 + hc.RightVector * -2.5 + V3(0, 0.2, 0)
  return look(from, hc.Position + V3(0, 1.5, 0)), 50, 0.002
end, focus = function() return 7.5 end, focusR = 3, far = 0.2}
-- 36  63.05-65.56  "The king's castle sits on a black rock in the bay." the Leviathan swims for it
L[36] = {t0 = 63.05, t1 = 65.56, light = "golden", need = {"Leviathan", "BigTurtle"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); ride(S, t, head)
  if t > 63.5 and not S._w then S._w = true; S.rate("Wake", 40) end
  local w = S.act("Wake"); if w then w.CFrame = CF(head.Position.X, -6.4, head.Position.Z) end
  return look(V3(14035, 44, -5):Lerp(V3(13995, 36, -55), S.ease(k)), V3(13900, 12, -180)), 58, 0.002
end, focus = function() return 110 end, focusR = 80, far = 0.03}
-- 37  65.56-66.89  "My Leviathan swam there" tracking alongside, spray
L[37] = {t0 = 65.56, t1 = 66.89, light = "golden", need = {"Leviathan", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t); local h = ride(S, t, head)
  if h then S.hface(h, "grin2") end
  local w = S.act("Wake"); if w then w.CFrame = CF(head.Position.X, -6.4, head.Position.Z) end
  local hp = head.Position
  local side = head.RightVector; side = V3(side.X, 0, side.Z).Unit
  local fw = V3(head.LookVector.X, 0, head.LookVector.Z).Unit
  return look(hp + side * 40 + V3(0, 9, 0) + fw * (16 - 4 * k), hp + V3(0, 5.5, 0) + fw * 3), 50, 0.004
end, focus = function() return 30 end, focusR = 16, far = 0.06}
return L
