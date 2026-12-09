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
-- ReplicatedStorage.ShotLib_P2 (Claude, 12-09): shots 25-46 (the landings, the hand over the dock, Lil Haz, the coin, the sky, the star giant)
local function hazHand(S) local z = S.act("LilHaz"); local h = z and (z:FindFirstChild("RightHand") or z:FindFirstChild("Right Arm")); return h and h.Position or (H.HAZ + V3(1, 3, 0)) end
local function coinInHand(S, t, show)
  local c = S.act("Coin1"); if not c then return end
  if c.Size.Y > 0.6 then c.Size = V3(0.1, 0.55, 0.55) end
  if show then c.Transparency = 0; c.CFrame = CF(hazHand(S) + V3(0, 0.4, -0.1)) * CFrame.Angles(0, t * 2.2, rad(90)) else c.Transparency = 1 end
end
-- 25  the turtle thumps down on its back
D(25, 36.31, 37.58, {update = function(t, k, S)
  local st = H.w3(S, t)
  if t >= T3.turtLand and once(S, "td") then local e = S.act("LandDust"); if e then e.CFrame = CF(H.TFLIP + V3(0, -24, 0)) end; S.emit("LandDust", 70) end
  local imp = sm(T3.turtLand - 0.01, T3.turtLand + 0.04, t) * math.exp(-math.max(0, t - T3.turtLand - 0.04) * 5)
  local tp = st.T.Position
  return look(V3(14110, 34, -150), V3(13975, 10, -190):Lerp(tp, 0.5)), 62, 0.003 + 0.04 * imp
end})
-- 26  its legs kicking; its upside-down head pokes out
D(26, 37.58, 38.88, {update = function(t, k, S)
  local st = H.w3(S, t)
  local tp = st.T.Position
  return look(V3(14046, 62, -104):Lerp(V3(14040, 58, -110), k), tp + V3(0, 8, 0)), 58, 0.0015
end})
-- 27  the Leviathan on the lighthouse lifts its tail in a weak wave
D(27, 38.88, 39.82, {update = function(t, k, S)
  local st = H.w3(S, t)
  return look(V3(13852, 54, -122), V3(13936, 50, -76)), 46, 0.001
end})
-- 28  me, alone at the end of the jetty
D(28, 39.82, 40.85, {focus = function() return 9 end, focusR = 7, far = 0.2, update = function(t, k, S)
  local st = H.w3(S, t, {heroYaw = 0})
  local h = heroDo(S, t, "shocked", UP, R3 + V3(0, 420, 0), 0.5)
  hazDo(S, t, "shock", nil, R3 + V3(0, 420, 0)); town(S, t, "gasp", R3 + V3(0, 420, 0))
  local hh = headOf(h)
  local e = S.ease(k)
  return look(hh + V3(0.6, lerp(7.5, 5.2, e), lerp(-9.5, -7.5, e)), hh + V3(0, 0.1, 0)), 40, 0.001
end})
-- 29  the king laughs, the giant huge behind him
D(29, 40.85, 42.15, {update = function(t, k, S)
  local st = H.w3(S, t)
  local kg = kingDo(S, t, "smug", {ls = {rad(150), 0, rad(-26) + rad(8) * sin(t * 12)}, rs = {rad(150), 0, rad(26) - rad(8) * sin(t * 12)}, waist = {rad(-12) + rad(4) * sin(t * 12), 0, 0}})
  local kh = headOf(kg)
  local dir = V3(0.5, 0, 0.87)
  return look(kh + dir * 13 + V3(0, -1.6, 0), kh + V3(-1, 4.5, -5)), 72, 0.002
end})
-- 30  "Now take the boy."
D(30, 42.15, 43.43, {focus = function() return 7 end, focusR = 6, far = 0.25, update = function(t, k, S)
  local st = H.w3(S, t, {kingLook = V3(-0.19, 0, 0.98)})
  local kg = kingDo(S, t, "angry", {rs = {rad(92), 0, rad(-4)}, ls = {rad(16), 0, rad(-24)}, waist = {rad(8), 0, 0}})
  if kg then M.talk(kg, t, "King", 1.2) end
  local kh = headOf(kg)
  return look(kh + V3(-2.6, -0.6, 6.0), kh + V3(0, 0.2, 0)), 34, 0.001
end})
-- 31  the giant's hand comes down over the dock
D(31, 43.43, 45.56, {update = function(t, k, S)
  local st = H.w3(S, t); town(S, t, "gasp", st.palm)
  heroDo(S, t, "shocked", UP, st.palm, 0.6); hazDo(S, t, "shock", UP, st.palm, 0.6)
  return look(V3(14010.5, 5.2, -9.5), V3(14024, lerp(170, 120, S.ease(k)), -130)), 86, 0.0012
end})
-- 32  everyone steps back; two small figures stay
D(32, 45.56, 47.60, {update = function(t, k, S)
  local st = H.w3(S, t); town(S, t, "gasp", st.palm)
  heroDo(S, t, "determined", UP, st.palm, 0.5); hazDo(S, t, "shock", UP, st.palm, 0.5)
  local e = S.ease(k)
  return look(V3(14002, lerp(10, 8, e), lerp(-33, -31, e)), V3(14017, 2.5, -16)), 60, 0.001
end})
-- 33  me and the new kid, side by side; his name tag pops in
D(33, 47.60, 49.54, {focus = function() return 12 end, focusR = 10, far = 0.12, update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = true})
  heroDo(S, t, "determined", nil, H.HAZ + V3(0, 5, 0), 0.5 * sm(47.7, 48.2, t)); hazDo(S, t, "neutral", {rs = {rad(46), 0, rad(-14)}})
  coinInHand(S, t, true); town(S, t, "gasp")
  return look(V3(14014.2, 0.6, -30.6), V3(14012.8, 5.9, -18.4)), 50, 0.001
end})
-- 34  Lil Haz looks at his one coin
D(34, 49.54, 50.90, {focus = function() return 5 end, focusR = 4, far = 0.3, update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false})
  local z = hazDo(S, t, "neutral", {rs = {rad(58), 0, rad(-18)}, neck = {rad(-14) + rad(22) * sm(50.2, 50.6, t), 0, 0}})
  heroDo(S, t, "determined"); coinInHand(S, t, true)
  local zh = headOf(z)
  if once(S, "gl") then local g = S.act("Glint"); if g then g.CFrame = CF(hazHand(S) + V3(0, 0.6, -0.2)) end; S.emit("Glint", 4) end
  return look(zh + V3(1.6, -0.5, -5.2), zh + V3(0.2, -0.5, 0)), 34, 0.0008
end})
-- 35  what he sees: no sea anywhere
D(35, 50.90, 52.80, {update = function(t, k, S)
  local st = H.w3(S, t, {g = false, hand = false})
  local e = S.ease(k)
  return look(V3(14013.4, 6.4, -20.5), V3(lerp(13985, 13970, e), -8, -190)), 78, 0.001
end})
-- 36  "The sea is right there."
D(36, 52.80, 53.92, {focus = function() return 5 end, focusR = 4, far = 0.3, update = function(t, k, S)
  local st = H.w3(S, t)
  local h = heroDo(S, t, false, POINTUP); if h then heroTalk(S, h, t) end
  hazDo(S, t, "neutral", UP); coinInHand(S, t, true)
  local hh = headOf(h)
  return look(hh + V3(-1.9, -1.6, -4.8), hh + V3(0, 0.3, 0)), 36, 0.0008
end})
-- 37  "Throw it at the hand."  (the two of us from below, the palm overhead)
D(37, 53.92, 55.12, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false})
  local h = heroDo(S, t, false, {rs = {rad(150), 0, rad(-14)}, neck = {rad(20), 0, 0}}); if h then heroTalk(S, h, t) end
  hazDo(S, t, "open", UP, st.palm, 0.6); coinInHand(S, t, true)
  local pl = st.palm or V3(14052, 180, -126)
  return look(V3(14007.5, 0.8, -12.6), V3(14030, 130, -100)), 92, 0.001
end})
-- 38  he throws
D(38, 55.12, 56.30, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false})
  heroDo(S, t, "grin1", UP, st.palm, 0.6)
  local w = sm(55.12, 55.3, t); local r = sm(T3.throw - 0.04, T3.throw + 0.08, t)
  hazDo(S, t, "open", {rs = {rad(lerp(40, 200, r) - 70 * w * (1 - r)), 0, rad(-10)}, waist = {rad(lerp(10, -16, r)), 0, 0}, ls = {rad(40), 0, rad(-30)}}, st.palm, 0.5)
  coinInHand(S, t, t < T3.throw)
  local up = sm(T3.throw, 56.25, t)
  local pl = st.palm or V3(14052, 180, -126)
  return look(V3(14004, 2.2, -8.5), V3(14013, 4.5, -18.6):Lerp(pl, up * 0.8)), lerp(58, 76, up), 0.002
end})
-- 39  the coin sinks into the palm and keeps going
D(39, 56.30, 58.19, {update = function(t, k, S)
  local st = H.w3(S, t)
  if t >= T3.palm and once(S, "pg") then local e = S.act("PalmGold"); if e then e.CFrame = CF(st.palm) end; S.emit("PalmGold", 40) end
  local pl = st.palm or V3(14008, 150, -120)
  return look(pl + V3(26, -74, 62), pl + V3(0, 10 + 60 * sm(T3.palm + 0.5, 58.19, t), -30 * sm(T3.palm + 0.5, 58.19, t))), 58, 0.0015
end})
-- 40  a gold comet races up inside the giant's arm
D(40, 58.19, 59.38, {update = function(t, k, S)
  local st = H.w3(S, t)
  return look(V3(13640, 110, -220), V3(13990, 330, -330)), 62, 0.002
end})
-- 41  it shoots out through the crown; the red eyes look up
D(41, 59.38, 60.50, {update = function(t, k, S)
  local st = H.w3(S, t)
  local top = st.gtop or (R3 + V3(0, 600, 40))
  local imp = sm(T3.crown2 - 0.01, T3.crown2 + 0.04, t) * math.exp(-math.max(0, t - T3.crown2 - 0.04) * 5)
  return look(top + V3(60, -150, 250), top + V3(0, 10 + 60 * sm(T3.crown2, 60.5, t), 0)), 52, 0.002 + 0.03 * imp
end})
-- 42  a gold spark punches into the clouds
D(42, 60.50, 61.60, {update = function(t, k, S)
  local st = H.w3(S, t)
  return look(V3(14012, 4, -12), V3(13950, 1500, -420)), 36, 0.001
end})
-- 43  rings spread across the whole sky like a pond
D(43, 61.60, 63.34, {update = function(t, k, S)
  local st = H.w3(S, t, {hand = false, tagHaz = false}); town(S, t, "gasp", V3(13950, 1300, -420))
  heroDo(S, t, "shocked", UP); hazDo(S, t, "shock", UP)
  return look(V3(14012, 2.4, -9), V3(13968, 1500, -430)), 100, 0.0008
end})
-- 44  the two of us looking up, gold light on our faces
D(44, 63.34, 64.88, {focus = function() return 8 end, focusR = 6, far = 0.25, update = function(t, k, S)
  local st = H.w3(S, t, {heroYaw = 0, tagHaz = false})
  local up = {neck = {rad(22), 0, 0}}
  heroDo(S, t, "shocked", up); hazDo(S, t, "shock", up)
  local gl = S.act("HeroGlow"); if gl then gl.CFrame = CF(14011.7, 12, -30); local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Color = Color3.fromRGB(255, 226, 150); l.Range = 30; l.Brightness = 1.1 * k end end
  local e = S.ease(k)
  return look(V3(14011.9, 3.4, lerp(-27.0, -26.0, e)), V3(14011.7, 4.25, -18)), 36, 0.0008
end})
-- 45  the clouds open on a circle of night; a leg comes down through it
D(45, 64.88, 66.75, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false}); town(S, t, "gasp", SR + V3(0, 900, 0)); heroDo(S, t, "shocked", UP); hazDo(S, t, "shock", UP)
  return look(V3(14038, 10, 16), V3(13952, lerp(820, 640, S.ease(k)), -700)), 98, 0.002 + 0.012 * sm(66.2, 66.75, t)
end})
-- 46  SHARE PICTURE: the star giant stands over the sea giant
D(46, 66.75, 69.00, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false}); town(S, t, "gasp", SR + V3(0, 900, 0)); heroDo(S, t, "shocked", UP); hazDo(S, t, "shock", UP)
  local imp = sm(T3.landed - 0.01, T3.landed + 0.05, t) * math.exp(-math.max(0, t - T3.landed - 0.05) * 3)
  return look(V3(14080, 120, 330), V3(13958, lerp(560, 620, S.ease(k)), -600)), 86, 0.0006 + 0.01 * imp
end})
return L
