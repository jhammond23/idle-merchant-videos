local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("Lev3Help"):Clone())
local M, K, T3 = H.M, H.K, H.T3
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, eout, ein, hash = H.sm, H.lerp, H.eout, H.ein, H.hash
local R3, SR = H.ROOT3, H.SROOT
local function look(a, b) return CFrame.lookAt(a, b) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local function headOf(m) local h = m and m:FindFirstChild("Head"); return (h and h.Position) or (m and (m:GetPivot().Position + V3(0, 2, 0))) or V3() end
-- the town (kids, the prince, the quay crowd): idle, look somewhere, one mood
local function town(S, t, mode, target)
  for i, m in ipairs(humans(S)) do
    if m.Name ~= "Hero" and m.Name ~= "King" and m.Name ~= "LilHaz" then
      M.idle(m, t, i * 0.77)
      if target then M.lookAt(m, target, 0.8) end
      local ph = i * 0.83
      if mode == "gasp" then M.over(m, {waist = {rad(7), 0, 0}, ls = {rad(25), 0, rad(10)}, rs = {rad(25), 0, rad(-10)}}); S.face(m, "shock")
      elseif mode == "cheer" then local b = sin(t * 12 + ph); M.over(m, {ls = {rad(160 + 12 * b), 0, rad(-16)}, rs = {rad(160 - 12 * b), 0, rad(16)}, waist = {rad(-6), 0, 0}}); S.face(m, "open")
      elseif mode == "flinch" then M.over(m, {waist = {rad(-14), 0, 0}, ls = {rad(120), 0, rad(-30)}, rs = {rad(120), 0, rad(30)}}); S.face(m, "shock")
      elseif mode == "catch" then M.over(m, {rs = {rad(96), 0, rad(8)}, neck = {rad(-16), 0, 0}}); S.face(m, "smile")
      elseif mode == "smile" then S.face(m, "smile")
      elseif mode == "shock" then S.face(m, "shock")
      else S.face(m, "neutral") end
    end
  end
end
local function heroDo(S, t, face, over, at, amt) local h = S.act("Hero"); if h then M.idle(h, t, 0.3); if over then M.over(h, over) end; if face ~= false then S.hface(h, face or "determined") end; if at then M.lookAt(h, at, amt or 0.6) end end return h end
local function hazDo(S, t, face, over, at, amt) local z = S.act("LilHaz"); if z then M.idle(z, t, 1.3); if over then M.over(z, over) end; S.face(z, face or "neutral"); if at then M.lookAt(z, at, amt or 0.6) end end return z end
local function kingDo(S, t, face, over, at, amt) local k = S.act("King"); if k then M.idle(k, t, 0.5); if over then M.over(k, over) end; if face then S.face(k, face) end; if at then M.lookAt(k, at, amt or 0.6) end end return k end
-- the hero speaking: his grin opens with the recorded line
local function heroTalk(S, h, t) local j = select(1, M.lipAt("Hero", t)) or 0; S.hface(h, j > 0.5 and "grin2" or (j > 0.14 and "grin1" or "grin0")) end
local UP = {neck = {rad(26), 0, 0}}
local POINTUP = {rs = {rad(150), 0, rad(6)}, neck = {rad(20), 0, 0}}
local WIDE = {focus = function() return 160 end, focusR = 160, far = 0.02}
local function D(n, t0, t1, def)
  def.t0 = t0; def.t1 = t1; def.light = "golden"; def.need = def.need or {"BigTurtle", "Leviathan", "CastleRoot", "GStand", "GHold", "SStand", "Dome", "CoinRain", "LilHaz"}; def.settle = def.settle or 3
  if not def.focus then def.focus = WIDE.focus; def.focusR = WIDE.focusR; def.far = WIDE.far end
  local init = def.init
  def.init = function(S) H.reset3(S); H.light(S, "lev3_day"); prepAll(S); if init then init(S) end end
  L[n] = def
end
local function near(d, r, far) return function() return d end, r or 8, far or 0.12 end
local function gtag(S, st, t, ta, scale) if st.gtop then H.slam(S, "TagXG", st.gtop + V3(0, 235, 0), t, ta, scale or 1.7) end end
-- ReplicatedStorage.ShotLib_P1 (Claude, 12-09): shots 1-24 of "I BEAT THE WHOLE SEA WITH ONE COIN." (the stand-up, the Leviathan, the turtle, the burst, the flick)
local DOCKCAM = V3(14017, 4.2, -7)
local TOWNCAM = V3(14075, 60, 150)
-- 1  frame 0: the sea giant still rising behind the town; me in front, my Leviathan beside the jetty
D(1, 0.00, 1.35, {update = function(t, k, S)
  local st = H.w3(S, t, {heroYaw = 0}); town(S, t, "gasp", R3 + V3(0, 300, 0))
  heroDo(S, t, "shocked", {neck = {rad(30), 0, 0}}); hazDo(S, t, "shock", nil, R3 + V3(0, 300, 0))
  local e = eout(k * 1.4)
  return look(V3(14011.6, 1.3, -8.6), V3(13962, lerp(250, 300, e), -430)), lerp(84, 66, e), 0.004 + 0.012 * (1 - e)
end})
-- 2  from above its shoulder: the town far below
D(2, 1.35, 3.05, {update = function(t, k, S)
  local st = H.w3(S, t); town(S, t, "gasp", R3 + V3(0, 300, 0)); heroDo(S, t, "shocked", UP)
  local e = S.ease(k)
  return look(V3(13770, 600, -500):Lerp(V3(13780, 560, -480), e), V3(14000, 0, -40)), 46, 0.002
end})
-- 3  the king, soaked and smug, the giant's legs behind him like towers
D(3, 3.05, 4.30, {focus = function() return 12 end, focusR = 30, far = 0.05, update = function(t, k, S)
  local st = H.w3(S, t)
  local kg = kingDo(S, t, "smug", {ls = {rad(60), 0, rad(-70)}, rs = {rad(60), 0, rad(70)}, waist = {rad(-8), 0, 0}})
  local kh = headOf(kg)
  local dir = V3(0.28, 0, 0.96)
  return look(kh + dir * 11 + V3(0, -3.4, 0), kh + V3(0, 3.5, 0)) * CFrame.Angles(0, 0, rad(8)), 62, 0.0015
end})
-- 4  the whole empty bay, and the last of the sea running into its legs
D(4, 4.30, 5.40, {update = function(t, k, S)
  local st = H.w3(S, t)
  local e = S.ease(k)
  return look(V3(13600, -10, -250):Lerp(V3(13612, -8, -256), e), V3(13950, 110, -440)), 72, 0.003
end})
-- 5  it straightens to full height; two red glows open; the crown bursts out
D(5, 5.40, 7.30, {update = function(t, k, S)
  local st = H.w3(S, t)
  local e = S.ease(k)
  local imp = sm(6.85, 6.95, t) * math.exp(-math.max(0, t - 6.95) * 4)
  return look(V3(14040, lerp(250, 300, e), -130), V3(13950, lerp(430, 560, e), -400)), 56, 0.003 + 0.02 * imp
end})
-- 6  three ships hang in its chest like toys in a bottle
D(6, 7.30, 9.12, {update = function(t, k, S)
  local e = S.ease(k)
  local c = R3 + V3(0, 430, 30)
  local from = c + V3(lerp(50, 24, e), lerp(-70, -50, e), lerp(440, 380, e))
  local st = H.w3(S, t, {ships = from})
  return look(from, c + V3(0, 46, 0)), 56, 0.001
end})
-- 7  ONE OF ONE slams in over its head
D(7, 9.12, 10.58, {update = function(t, k, S)
  local st = H.w3(S, t); town(S, t, "gasp", st.ghead); heroDo(S, t, "shocked", UP)
  gtag(S, st, t, T3.tagx + 0.08)
  local imp = sm(T3.tagx + 0.06, T3.tagx + 0.12, t) * math.exp(-math.max(0, t - T3.tagx - 0.12) * 6)
  return look(V3(14016, 5, -10), V3(13951, 520 + 6 * k, -400)), 62 - 3 * imp, 0.002 + 0.02 * imp
end})
-- 8  the king, pointing up: "Nothing beats a one of one!"
D(8, 10.58, 12.37, {focus = function() return 7 end, focusR = 6, far = 0.25, update = function(t, k, S)
  local st = H.w3(S, t)
  local kg = kingDo(S, t, "smug", {rs = {rad(160), 0, rad(14)}, ls = {rad(20), 0, rad(-30)}, waist = {rad(-10), 0, 0}, neck = {rad(-8), 0, 0}})
  if kg then M.talk(kg, t, "King", 1.2) end
  local kh = headOf(kg)
  return look(kh + V3(2.2, -1.0, 6.2), kh + V3(0, 0.25, 0)), 34 - 2 * k, 0.001
end})
-- 9  me on the jetty, pointing; my Leviathan launches
D(9, 12.37, 13.95, {focus = function() return 9 end, focusR = 12, far = 0.1, update = function(t, k, S)
  local st = H.w3(S, t)
  local h = heroDo(S, t, "determined", {rs = {rad(98), 0, rad(-6)}, waist = {rad(-6), 0, 0}})
  hazDo(S, t, "shock", nil, st.levHead and st.levHead.Position)
  town(S, t, "gasp", st.levHead and st.levHead.Position)
  local hh = headOf(h)
  return look(hh + V3(-3.4, -3.0, -7.0), hh + V3(0.3, -0.5, 0)), 46, 0.002 + 0.01 * sm(T3.send, T3.send + 0.2, t) * (1 - sm(T3.send + 0.2, T3.send + 0.7, t))
end})
-- 10  it tears across the dry seabed toward the giant's feet
D(10, 13.95, 15.68, {update = function(t, k, S)
  local st = H.w3(S, t)
  local hp = st.levHead and st.levHead.Position or V3(13985, -15, -300)
  local e = S.act("SandRush"); if e then e.CFrame = CF(hp + V3(0, -3, 40)) end
  if once(S, "sand") then S.rate("SandRush", 90) end
  H.tag(S, "TagL", hp + V3(0, 30, 0), 0.5 * sm(14.0, 14.2, t), 0)
  local e = sm(13.95, 14.8, t)
  return look(hp + V3(50, lerp(120, 44, e), lerp(120, 64, e)), hp + V3(0, 8, -10)), 60, 0.006
end})
-- 11  a glowing serpent races up inside the giant's leg
D(11, 15.68, 17.77, {update = function(t, k, S)
  local st = H.w3(S, t)
  local hp = st.levHead and st.levHead.Position or R3
  local e = S.ease(k)
  return look(V3(14030, -14, -262), V3(lerp(14016, 13965, e), lerp(110, 360, e), -436)), 78, 0.003
end})
-- 12  it bursts out of the chest
D(12, 17.77, 19.05, {update = function(t, k, S)
  local st = H.w3(S, t)
  if t >= 17.86 and once(S, "bs") then local e = S.act("BiteSpray"); if e then e.CFrame = CF(13950, 428, -336) end; S.emit("BiteSpray", 60) end
  local imp = sm(17.84, 17.9, t) * math.exp(-math.max(0, t - 17.9) * 4)
  return look(V3(13690, 420, -160), V3(13950, 450 + 50 * k, -310)), 50 + 6 * imp, 0.003 + 0.03 * imp
end})
-- 13  it arcs over the giant's face toward the crown, jaws wide
D(13, 19.05, 20.40, {update = function(t, k, S)
  local st = H.w3(S, t)
  local hp = st.levHead and st.levHead.Position or (R3 + V3(0, 640, 100))
  return look(V3(13712, 560, -300), V3(13950, (hp.Y + 590) / 2, -350)), 44, 0.002
end})
-- 14  CHOMP: the crown comes away in its teeth
D(14, 20.40, 21.30, {update = function(t, k, S)
  local st = H.w3(S, t)
  local top = st.gtop or (R3 + V3(0, 600, 40))
  local imp = sm(T3.chomp - 0.02, T3.chomp + 0.04, t) * math.exp(-math.max(0, t - T3.chomp - 0.04) * 5)
  return look(top + V3(130, 150, 250), top + V3(0, 30, 0)), 46 - 8 * sm(T3.chomp - 0.05, T3.chomp + 0.05, t), 0.003 + 0.02 * imp
end})
-- 15  the crown grows right back; the Leviathan stares
D(15, 21.30, 22.86, {update = function(t, k, S)
  local st = H.w3(S, t)
  local top = st.gtop or (R3 + V3(0, 600, 40))
  return look(top + V3(230, -30, 200), top + V3(0, 0, 30)), 46, 0.0015
end})
-- 16  the Island Turtle leaps from behind Gull Rock, up past the giant's head
D(16, 22.86, 24.20, {update = function(t, k, S)
  local st = H.w3(S, t)
  local tp = st.T.Position
  H.tag(S, "TagT", tp + V3(0, 112, 0), 0.9 * sm(22.95, 23.1, t), 0)
  local from = tp + V3(150, -20 - 90 * k, 230)
  return look(V3(from.X, math.max(from.Y, 10), from.Z), tp + V3(-10, 20, -30)), 62, 0.004
end})
-- 17  from above the falling turtle: the giant below, looking up
D(17, 24.20, 25.87, {update = function(t, k, S)
  local st = H.w3(S, t)
  local tp = st.T.Position
  local hd = st.ghead or V3(13950, 566, -400)
  return look(tp + V3(60, 260, 170), tp:Lerp(hd, 0.6)), 42, 0.004 + 0.008 * k
end})
-- 18  impact: the whole giant bursts like a water balloon
D(18, 25.87, 27.92, {update = function(t, k, S)
  local st = H.w3(S, t); town(S, t, t > T3.hit and "flinch" or "gasp", R3 + V3(0, 300, 0)); heroDo(S, t, "shocked", UP)
  local imp = sm(T3.hit - 0.01, T3.hit + 0.04, t) * math.exp(-math.max(0, t - T3.hit - 0.04) * 3)
  local back = sm(T3.hit, T3.hit + 0.25, t)
  return look(TOWNCAM, V3(13950, lerp(330, 250, back), -430)), lerp(64, 86, back), 0.003 + 0.05 * imp
end})
-- 19  the town cheers in the rain; a rainbow in the mist
D(19, 27.92, 29.33, {focus = function() return 16 end, focusR = 30, far = 0.04, update = function(t, k, S)
  local st = H.w3(S, t, {heroYaw = 0}); town(S, t, "cheer")
  heroDo(S, t, "grin2", {rs = {rad(160), 0, rad(10)}, ls = {rad(160), 0, rad(-10)}}); hazDo(S, t, "open", {rs = {rad(150), 0, rad(12)}, ls = {rad(150), 0, rad(-12)}})
  return look(V3(14005, 2.2, -31):Lerp(V3(14006, 2.4, -30), k), V3(14016, 3.4, -17)), 54, 0.002
end})
-- 20  every raindrop stops; then the rain stands back up
D(20, 29.33, 31.00, {update = function(t, k, S)
  local st = H.w3(S, t); town(S, t, "gasp", R3 + V3(0, 300, 0)); heroDo(S, t, "shocked", UP); hazDo(S, t, "shock", UP)
  return look(V3(14032, 8, -4), V3(13950, lerp(170, 300, sm(T3.up, T3.formed, t)), -430)), 78, 0.0008 + 0.01 * sm(T3.up + 0.3, T3.formed, t) * (1 - sm(T3.formed - 0.15, T3.formed, t))
end})
-- 21  my Leviathan and the turtle, small on the sand, under one huge finger
D(21, 31.00, 32.45, {update = function(t, k, S)
  local st = H.w3(S, t)
  return look(V3(13846, 54, -196):Lerp(V3(13852, 50, -202), k), V3(13956, 34, -342)), 66, 0.0015
end})
-- 22  FLICK: two streaks arc away over the town
D(22, 32.45, 33.50, {update = function(t, k, S)
  local st = H.w3(S, t); town(S, t, "gasp")
  local imp = sm(T3.flick1 - 0.01, T3.flick1 + 0.04, t) * math.exp(-math.max(0, t - T3.flick1 - 0.04) * 4)
  local back = sm(T3.flick1, T3.flick1 + 0.18, t)
  return look(V3(14060, 40, 110), V3(13950, lerp(90, 250, back), -330)), lerp(56, 92, back), 0.003 + 0.04 * imp
end})
-- 23  the Leviathan spinning through the air toward the lighthouse
D(23, 33.50, 34.90, {update = function(t, k, S)
  local st = H.w3(S, t)
  local c = st.levC and st.levC[9] or H.LAMP
  return look(c + V3(150, -40, 190), c + V3(-10, 6, 0)), 52, 0.004
end})
-- 24  it lands wrapped round the lantern like a scarf
D(24, 34.90, 36.31, {update = function(t, k, S)
  local st = H.w3(S, t)
  if t >= T3.levLand and once(S, "lamp") then S.emit("LampSpark", 30) end
  local imp = sm(T3.levLand - 0.01, T3.levLand + 0.04, t) * math.exp(-math.max(0, t - T3.levLand - 0.04) * 6)
  return look(V3(14004, 34, -158), V3(13938, 46, -74)), 52 - 4 * imp, 0.002 + 0.02 * imp
end})
return L
