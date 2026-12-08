-- ReplicatedStorage.ShotLib_I2 (Claude, 12-08): shots 19-32 of "THE ICE DRAGON KNELT TO ME." (the market: torches to the snow globe)
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("IceHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local K = H.K
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp = H.sm, H.lerp
local function look(a, b) return CFrame.lookAt(a, b) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local TK = {"TownKidBea", "TownKidFinn", "TownKidPip", "TownKidNell", "Mira"}
local function soldierStart(i) return V3(5040 + ((i - 1) // 2) * 3.4, 0, -6 + ((i - 1) % 2) * 2.6) end
local function soldierEnd(i) return V3(5017 + ((i - 1) // 2) * 3.4, 0, -6 + ((i - 1) % 2) * 2.6) end
local CAP0, CAP1 = V3(5036, 0, -4.7), V3(5013, 0, -4.7)
local function soldiers(S, t, mode, amt)
  for i = 1, 10 do
    local m = S.act("Soldier" .. i)
    if m then
      local ta = 31.45 + (i % 3) * 0.06
      if t < 33.4 then M.walk(m, t, ta, 33.25, soldierStart(i), soldierEnd(i), {run = true, face = rad(90), seed = i})
      else local p = soldierEnd(i); local y = m:GetPivot().Y; m:PivotTo(CF(p.X, y, p.Z) * CFrame.Angles(0, rad(90), 0)); M.idle(m, t, i * 0.57) end
      local torchUp = (mode == "flinch") and 0.4 or 1
      local fl = (mode == "flinch" or mode == "frost") and amt or 0
      M.over(m, {rs = {rad(115) * torchUp, 0, rad(10)}, waist = {rad(12) * fl, 0, 0}, ls = {rad(70) * fl, 0, rad(-20) * fl}, neck = {rad(14) * fl, 0, 0}})
      S.face(m, fl > 0.3 and "shock" or "angry")
    end
  end
  local c = S.act("Captain")
  if c then
    if t < 33.4 then M.walk(c, t, 31.4, 33.2, CAP0, CAP1, {run = true, face = rad(90)}) else local y = c:GetPivot().Y; c:PivotTo(CF(CAP1.X, y, CAP1.Z) * CFrame.Angles(0, rad(90), 0)); M.idle(c, t, 0.2) end
    M.over(c, {rs = {rad(120), 0, rad(10)}})
  end
end
local function torches(S, t, outT)
  for i = 1, 10 do local m = S.act("Soldier" .. i); if m then H.torch(S, m, not (outT and t > outT + (i - 1) * 0.11)) end end
  local c = S.act("Captain"); if c then H.torch(S, c, not (outT and t > outT + 0.05)) end
end
local function crowd(S, t, mode)
  for _, m in ipairs(S.stage:GetChildren()) do
    if m:IsA("Model") and (m.Name:sub(1, 5) == "Crowd") then
      local ph = m:GetAttribute("Ph") or 0
      M.idle(m, t, ph)
      if mode == "laugh" then M.gesture(m, t, "laugh", 47.9 + (ph % 1) * 0.4, {loop = true}); S.face(m, "laugh")
      elseif mode == "cheer" then local b = sin(t * 10 + ph); M.over(m, {ls = {rad(150 + 14 * b), 0, rad(-12)}, rs = {rad(150 - 14 * b), 0, rad(12)}}); S.face(m, "laugh")
      else M.lookAt(m, V3(5000, 20, -40), 1); S.face(m, "shock") end
    end
  end
end
local function kids(S, t, mode)
  for i, n in ipairs(TK) do
    local m = S.act(n)
    if m then
      M.idle(m, t, i * 0.77)
      if mode == "laugh" then M.gesture(m, t, "laugh", 47.8 + i * 0.13, {loop = true}); S.face(m, "laugh")
      elseif mode == "cheer" then local b = sin(t * 10 + i); M.over(m, {ls = {rad(150 + 14 * b), 0, rad(-12)}, rs = {rad(150 - 14 * b), 0, rad(12)}}); S.face(m, "laugh")
      else M.lookAt(m, V3(5000, 12, -38), 1); S.face(m, "shock") end
    end
  end
end
local WOLF_CF = CF(4981, 0, -23) * CFrame.Angles(0, rad(-40), 0)
local function wolf(S, t)
  local w = S.act("FrostWolf"); if not w then return end
  local base = w:GetAttribute("Base0")
  if not base then base = w:GetPivot(); w:SetAttribute("Base0", base) end
  local _, sz = w:GetBoundingBox()
  local hh = w:GetAttribute("HH"); if not hh then hh = sz.Y; w:SetAttribute("HH", hh) end
  local x = sm(40.1, 40.75, t)
  local wig = (t > 40.75) and sin(t * 9) * 0.08 or 0
  w:PivotTo(base * CF(0, hh * 0.42 * x, 0) * CFrame.Angles(0, 0, math.pi * x + wig) * CF(0, 0, 0))
  local lg = sin(t * 11) * 0.35 * sm(40.6, 40.9, t)
  S.cj(w, "FrontL", CFrame.Angles(lg, 0, 0)); S.cj(w, "FrontR", CFrame.Angles(-lg, 0, 0)); S.cj(w, "HindL", CFrame.Angles(-lg, 0, 0)); S.cj(w, "HindR", CFrame.Angles(lg, 0, 0))
  S.cj(w, "Tail", CFrame.Angles(0, rad(30) * sin(t * 12) * x, 0))
end
local function common(S, t)
  S._M = M
  local head, f, fx = H.town(S, t)
  local h = S.act("Hero"); if h and t < 52.9 then M.idle(h, t, 0.3) end
  local p = S.act("Prince"); if p then M.idle(p, t, 1.9) end
  wolf(S, t)
  return head, fx
end
local function heroFace(S, name) local h = S.act("Hero"); if h then S.hface(h, name) end; return h end
-- 19  31.32-33.71  "Her soldiers charged with torches to melt it." from behind them, torches toward the giant
L[19] = {t0 = 31.32, t1 = 33.71, light = "day", need = {"IceDragon", "Soldier10", "Captain"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "charge", 0); torches(S, t)
  crowd(S, t); kids(S, t)
  heroFace(S, "grin1")
  local e = S.ease(k)
  return look(V3(5009, 3.6, -2.6):Lerp(V3(5006.5, 3.4, -2.9), e), V3(5045, 5.5, -5)), 56, 0.004
end, focus = function() return 30 end, focusR = 20, far = 0.08}
-- 20  33.71-35.70  "The dragon lowered its chin to the street." side: the head comes down, soldiers stop dead
L[20] = {t0 = 33.71, t1 = 35.70, light = "day", need = {"IceDragon", "Soldier10"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "flinch", sm(34.3, 34.8, t)); torches(S, t)
  crowd(S, t); kids(S, t)
  local h = heroFace(S, "grin2"); if h and head then M.lookAt(h, head.Position, 1) end
  if t > 35.05 and once(S, "chin") then end
  local e = S.ease(k)
  local tgt = head and head.Position:Lerp(V3(5000, 6, -28), 0.5) or V3(5000, 10, -32)
  return look(V3(5032, 5, -20):Lerp(V3(5030, 4.4, -22), e), tgt), 62, 0.003 + 0.01 * sm(35.05, 35.15, t) * (1 - sm(35.2, 35.5, t))
end, focus = function() return 30 end, focusR = 18, far = 0.1}
-- 21  35.70-36.42  "It knelt." wide front: the whole dragon bows in the square
L[21] = {t0 = 35.70, t1 = 36.42, light = "day", need = {"IceDragon", "Soldier10"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "flinch", 1); torches(S, t)
  crowd(S, t); kids(S, t)
  heroFace(S, "grin2")
  local e = S.ease(k)
  return look(V3(5017, 15, 33):Lerp(V3(5016, 14, 30), e), V3(5000, 9, -42)), 58, 0.002
end, focus = function() return 60 end, focusR = 40, far = 0.05}
-- 22  36.42-37.59  "To me." the hero turns to us, smug, the dragon's snout right behind him
L[22] = {t0 = 36.42, t1 = 37.59, light = "day", need = {"IceDragon", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "flinch", 1); torches(S, t)
  local h = S.act("Hero")
  if h then local y = h:GetPivot().Y; h:PivotTo(CF(5000, y, -12) * CFrame.Angles(0, rad(180), 0)); S.hface(h, "grin2"); M.over(h, {neck = {rad(6), 0, 0}}) end
  local e = S.ease(k)
  return look(V3(5001.2, 5.6, -3.2):Lerp(V3(5000.9, 5.5, -4.6), e), V3(5000, 6.2, -14)), 50, 0.0015
end, focus = function() return 8.5 end, focusR = 4, far = 0.4}
-- 23  37.59-39.92  "Its cold breath blew every torch out." the head turns and breathes along the line
L[23] = {t0 = 37.59, t1 = 39.92, light = "day", need = {"IceDragon", "Soldier10", "Breath"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head, fx = common(S, t)
  local b = fx and fx.breath or 0
  soldiers(S, t, "frost", sm(37.95, 38.3, t)); torches(S, t, 38.0)
  crowd(S, t); kids(S, t)
  heroFace(S, "grin1")
  local br = S.act("Breath")
  if br and head then br.CFrame = CFrame.lookAt(K.mouth(head).Position, V3(5024, 3, -14)); local r = b > 0.2 and 140 or 0; S.rate("Breath", r); S.rate("BreathSpk", r * 0.6) end
  if S._fr == nil then S._fr = {} end
  local e = S.ease(k)
  return look(V3(5029, 8.5, -24):Lerp(V3(5028, 8, -22.5), e), V3(5012, 5, -8)), 60, 0.003
end, focus = function() return 26 end, focusR = 18, far = 0.1}
-- 24  39.92-41.48  "The frost wolf rolled over." belly up in front of the dragon
L[24] = {t0 = 39.92, t1 = 41.48, light = "day", need = {"FrostWolf", "Prince"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "frost", 1); torches(S, t, 30)
  local p = S.act("Prince"); if p then M.lookAt(p, V3(4981, 2, -23), 1); S.face(p, t > 40.5 and "shock" or "open") end
  local e = S.ease(k)
  return look(V3(4989.5, 3.0, -13):Lerp(V3(4988.5, 2.8, -14.5), e), V3(4981.5, 2.2, -23)), 52, 0.002
end, focus = function() return 12 end, focusR = 6, far = 0.3}
-- 25  41.48-43.97  The mayor's son yelled, "I'll trade you my wolf!"
L[25] = {t0 = 41.48, t1 = 43.97, light = "day", need = {"Prince", "FrostWolf"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "frost", 1); torches(S, t, 30)
  local p = S.act("Prince")
  if p then
    local y = p:GetPivot().Y; p:PivotTo(CF(4986, y, -15) * CFrame.Angles(0, rad(-102), 0))
    if t < 42.5 then M.gesture(p, t, "point", 41.75, {holdAt = 0.45}) else M.gesture(p, t, "point", 42.75, {holdAt = 0.45}) end
    S.face(p, "angry"); M.talk(p, t, "Prince", 1.1)
  end
  local h = S.act("Hero"); if h then M.lookAt(h, V3(4986, 4, -15), 1); S.hface(h, "grin1") end
  local e = S.ease(k)
  return look(V3(4992.8, 4.9, -10.6):Lerp(V3(4992.2, 4.8, -11.2), e), V3(4986, 4.5, -15)), 46, 0.0015
end, focus = function() return 8.5 end, focusR = 4, far = 0.35}
-- 26  43.97-45.60  I said, "Tell the dragon." thumb over the shoulder at the giant head
L[26] = {t0 = 43.97, t1 = 45.60, light = "day", need = {"Hero", "IceDragon"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "frost", 1); torches(S, t, 30)
  local h = S.act("Hero")
  if h then
    local y = h:GetPivot().Y; h:PivotTo(CF(5000, y, -12) * CFrame.Angles(0, rad(78), 0))
    S.hface(h, "grin2"); M.talk(h, t, "Hero", 1.0)
    local th = sm(44.5, 44.75, t)
    M.over(h, {rs = {rad(40) * th, rad(-30) * th, rad(60) * th}, neck = {0, rad(10) * th, 0}})
  end
  local p = S.act("Prince"); if p then M.lookAt(p, V3(5000, 5, -12), 1); S.face(p, "angry") end
  local e = S.ease(k)
  return look(V3(4993.5, 5.4, -8.5):Lerp(V3(4994, 5.3, -9.2), e), V3(5000, 5.4, -12.3)), 48, 0.0015
end, focus = function() return 6.5 end, focusR = 4, far = 0.3}
-- 27  45.60-47.41  "The ice dragon sneezed on him." wind-up... ACHOO, a blizzard over the prince
L[27] = {t0 = 45.60, t1 = 47.41, light = "day", need = {"IceDragon", "Sneeze", "Prince"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head, fx = common(S, t)
  soldiers(S, t, "frost", 1); torches(S, t, 30)
  local sn = S.act("Sneeze")
  if sn and head then sn.CFrame = CFrame.lookAt(K.nose(head).Position, V3(4986, 3, -15)) end
  if t > 46.36 and once(S, "sn") then S.emit("Sneeze", 220) end
  local p = S.act("Prince"); if p then M.lookAt(p, head and head.Position or V3(5000, 8, -30), 1); S.face(p, t > 46.4 and "shock" or "angry")
    local cov = sm(46.4, 46.6, t); M.over(p, {ls = {rad(110) * cov, 0, rad(-20)}, rs = {rad(110) * cov, 0, rad(20)}}) end
  local h = S.act("Hero"); if h then M.lookAt(h, V3(4986, 4, -15), 1); S.hface(h, "grin2") end
  local e = S.ease(k)
  return look(V3(5004, 7, 4):Lerp(V3(5003, 6.6, 2), e), V3(4991, 7, -22)), 58, 0.003 + 0.012 * sm(46.33, 46.4, t) * (1 - sm(46.5, 46.9, t))
end, focus = function() return 22 end, focusR = 14, far = 0.15}
-- snowman: the prince inside two snowballs, head poking out, arms flailing, hopping away
local function snowman(S, t, hopFrom)
  local p = S.act("Prince"); local sm0 = S.act("Snowman"); if not (p and sm0) then return end
  local gx, gz = 4986, -15
  local hop = 0
  if hopFrom and t > hopFrom then
    local d = t - hopFrom
    gx = 4986 - 4.5 * d; gz = -15 + 2.2 * d
    hop = math.abs(sin(d * 9)) * 1.1
  end
  local y = p:GetAttribute("Hip") or 2
  p:PivotTo(CF(gx, y + 2.2 + hop, gz) * CFrame.Angles(0, rad(-160), 0))
  M.idle(p, t, 1.9)
  local fl = sin(t * 14)
  M.over(p, {ls = {rad(20), 0, rad(-80 - 20 * fl)}, rs = {rad(20), 0, rad(80 + 20 * fl)}, neck = {rad(-6), 0, 0}})
  S.face(p, "angry")
  local bot = sm0:FindFirstChild("SBot"); local mid = sm0:FindFirstChild("SMid")
  if bot then bot.CFrame = CF(gx, 2.0 + hop, gz) end
  if mid then mid.CFrame = CF(gx, 4.9 + hop, gz) end
  for i = 1, 3 do local b = sm0:FindFirstChild("SBtn" .. i); if b then b.CFrame = CF(gx, 4.9 + hop, gz) * CFrame.Angles(0, rad(20), 0) * CF(0, 0.9 - (i - 1) * 0.9, -1.9) end end
end
-- 28  47.41-50.53  "Now the mayor's son was a very angry snowman." he stomps off; everyone laughs
L[28] = {t0 = 47.41, t1 = 50.53, light = "day", need = {"Snowman", "Prince"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "frost", 1); torches(S, t, 30)
  snowman(S, t, 48.9)
  kids(S, t, "laugh"); crowd(S, t, "laugh")
  local h = S.act("Hero"); if h then M.gesture(h, t, "laugh", 48.2, {loop = true}); S.hface(h, "grin2") end
  if once(S, "sp") then local s = S.act("SnowmanSpk"); if s then s.CFrame = CF(4986, 4, -15); S.emit("SnowmanSpk", 40) end end
  local e = S.ease(k)
  return look(V3(4984.5, 5.4, -5):Lerp(V3(4983.5, 5.2, -6.5), e), V3(4984, 4.6, -15)), 54, 0.002
end, focus = function() return 10 end, focusR = 6, far = 0.25}
-- 29  50.53-52.86  "The dragon's neck came down like a sledding hill." side view of the long icy slope
L[29] = {t0 = 50.53, t1 = 52.86, light = "day", need = {"IceDragon", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "frost", 1); torches(S, t, 30)
  kids(S, t, "cheer"); crowd(S, t)
  local h = S.act("Hero"); if h then local y = h:GetPivot().Y; h:PivotTo(CF(5000, y, -12) * CFrame.Angles(0, 0, 0)); S.hface(h, "grin2"); M.lookAt(h, V3(5000, 14, -56), 1) end
  local e = S.ease(k)
  return look(V3(5036, 7, -22):Lerp(V3(5035, 9, -26), e), V3(5000, 13, -52)), 60, 0.002
end, focus = function() return 40 end, focusR = 30, far = 0.05}
-- hero climbing onto the head: snout, then the crown
local function climb(S, t, head)
  local h = S.act("Hero"); if not (h and head) then return end
  local hip = h:GetAttribute("Hip") or 3
  local crown = K.crown(head).Position
  local snout = (head * CF(0, 2.4 * K.H, -11 * K.H)).Position
  local p0 = V3(5000, 0, -12)
  local u = clamp((t - 52.95) / 0.7, 0, 1)
  local pos
  if u < 0.5 then local a = u / 0.5; pos = p0:Lerp(snout, a) + V3(0, 2.2 * sin(math.pi * a), 0)
  else local a = (u - 0.5) / 0.5; pos = snout:Lerp(crown, a) + V3(0, 1.6 * sin(math.pi * a), 0) end
  if t < 52.95 then pos = p0 end
  h:PivotTo(CF(pos + V3(0, hip, 0)) * CFrame.Angles(0, 0, 0))
  M.walk(h, t, 52.95, 53.65, V3(0, 0, 0), V3(0, 0, -20), {run = true, y = pos.Y + hip, face = 0})
  h:PivotTo(CF(pos + V3(0, hip, 0)))
  S.hface(h, "grin2")
end
-- 30  52.86-53.92  "I climbed on." up the snout onto its head; the crowd cheers
L[30] = {t0 = 52.86, t1 = 53.92, light = "day", need = {"IceDragon", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  soldiers(S, t, "frost", 1); torches(S, t, 30)
  kids(S, t, "cheer"); crowd(S, t, "cheer")
  climb(S, t, head)
  local e = S.ease(k)
  return look(V3(5004, 4, 2):Lerp(V3(5003.5, 5, 0), e), V3(5000, 6, -26)), 56, 0.002
end, focus = function() return 20 end, focusR = 12, far = 0.1}
-- 31  53.92-56.30  "It lifted me past the queen's tallest tower." riding up past the bell tower
L[31] = {t0 = 53.92, t1 = 56.30, light = "day", need = {"IceDragon", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  local h = S.act("Hero")
  local hp = V3(4978, 80, -54)
  if h and head then local cf = H.heroOn(S, h, head, rad(-20)); hp = cf.Position; M.idle(h, t, 0.3)
    M.over(h, {ls = {rad(150), 0, rad(-20)}, rs = {rad(40), 0, rad(30)}}); S.hface(h, "grin2") end
  local e = S.ease(k)
  local cam = hp + V3(22, -6 + 4 * e, 16)
  return look(cam, hp + V3(-6, -1, -2)), 58, 0.003
end, focus = function() return 24 end, focusR = 14, far = 0.1}
-- 32  56.30-58.33  "The whole town looked like a snow globe." over his shoulder, straight down at the market
L[32] = {t0 = 56.30, t1 = 58.33, light = "day", need = {"IceDragon", "Hero", "Globe"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head = common(S, t)
  kids(S, t, "cheer"); crowd(S, t, "cheer")
  local h = S.act("Hero")
  local hp = V3(5000, 116, -12)
  if h and head then local cf = H.heroOn(S, h, head, 0); hp = cf.Position; M.idle(h, t, 0.3); S.hface(h, "grin2"); M.over(h, {neck = {rad(-35), 0, 0}}) end
  local g = S.act("Globe"); if g then g.Transparency = 0.9 end
  local sf = S.act("SnowFX"); if sf then sf:PivotTo(CF(hp + V3(0, 10, 0))) end
  local e = S.ease(k)
  local cam = hp + V3(1.5, 7 + 3 * e, 6 + 2 * e)
  return look(cam, V3(5000, 0, -12)), lerp(62, 56, e), 0.002
end, focus = function() return 12 end, focusR = 10, far = 0.02}
return L
