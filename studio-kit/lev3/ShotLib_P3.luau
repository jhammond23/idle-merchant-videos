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
-- ReplicatedStorage.ShotLib_P3 (Claude, 12-09): shots 47-68 (one in infinity, the second flick, the bay again, the coins, the king's throw, one star)
local function stag(S, st, t) if st.stop then H.slam(S, "TagInf", st.stop + V3(0, 190, 0), t, T3.taginf, 1.25) end end
local STARLOOK = H.BIGSTAR
-- 47  from beside its shoulder: stars in the foreground, the sea giant and the town far below
D(47, 69.00, 70.45, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false})
  local hd = st.shead or (SR + V3(0, 1875, 13))
  local e = S.ease(k)
  return look(V3(14110, lerp(1540, 1600, e), -330), hd + V3(0, -40, 0)), 46, 0.001
end})
-- 48  1 IN (infinity) slams in over its head
D(48, 70.45, 71.89, {update = function(t, k, S)
  local st = H.w3(S, t); stag(S, st, t)
  local imp = sm(T3.taginf - 0.01, T3.taginf + 0.05, t) * math.exp(-math.max(0, t - T3.taginf - 0.05) * 5)
  local hd = st.shead or (SR + V3(0, 1875, 13))
  return look(V3(14050, 1820, 430), hd + V3(0, 120, 0)), 56 - 5 * sm(T3.taginf - 0.05, T3.taginf + 0.05, t), 0.002 + 0.01 * imp
end})
-- 49  two tiny kids on the jetty in front of two giants
D(49, 71.89, 73.20, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false}); stag(S, st, t); town(S, t, "gasp", SR + V3(0, 900, 0))
  heroDo(S, t, "grin1", UP); hazDo(S, t, "open", UP)
  return look(V3(14014.6, 3.4, -2.5), V3(13966, 720, -600)), 104, 0.0008
end})
-- 50  Lil Haz: "I rolled the sky."
D(50, 73.20, 74.54, {focus = function() return 5 end, focusR = 4, far = 0.3, update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = true, tagHazY = 4.5})
  local z = hazDo(S, t, "smile", {neck = {rad(14), 0, 0}}); if z then M.talk(z, t, "LilHaz", 1.0) end
  local gl = S.act("HeroGlow"); if gl and z then gl.CFrame = CF(headOf(z) + V3(1.8, 0.2, -5.0)); local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Color = Color3.fromRGB(214, 222, 255); l.Range = 24; l.Brightness = 1.3 end end
  heroDo(S, t, "grin2", nil, H.HAZ + V3(0, 5, 0), 0.6)
  local zh = headOf(z)
  return look(zh + V3(1.5, -1.0, -5.8), zh + V3(0.1, 1.4, 0)), 46, 0.0008
end})
-- 51  one night-blue finger in front of the sea giant's face
D(51, 74.54, 75.80, {update = function(t, k, S)
  local st = H.w3(S, t)
  local hd = st.ghead or (R3 + V3(0, 566, -40))
  return look(V3(14230, 600, -250):Lerp(V3(14220, 598, -256), k), hd + V3(0, 30, -70)), 58, 0.0008
end})
-- 52  FLICK
D(52, 75.80, 76.71, {update = function(t, k, S)
  local st = H.w3(S, t)
  local imp = sm(T3.flick2 - 0.01, T3.flick2 + 0.04, t) * math.exp(-math.max(0, t - T3.flick2 - 0.04) * 4)
  local back = sm(T3.flick2, T3.flick2 + 0.2, t)
  local hd = st.ghead or (R3 + V3(0, 566, -40))
  return look(V3(14220, 598, -256), hd + V3(0, 30 - 16 * back, -70 * (1 - back))), lerp(58, 66, back), 0.002 + 0.02 * imp
end})
-- 53  the king's one of one flies backward over the bay
D(53, 76.71, 78.25, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false}); town(S, t, "flinch", st.ghead)
  heroDo(S, t, "grin2", UP); hazDo(S, t, "open", UP)
  local gp = st.gcf and (st.gcf * V3(0, 300, 0)) or V3(13950, 300, -440)
  return look(V3(14030, 40, 40), gp:Lerp(V3(13760, 200, -380), 0.3)), 84, 0.003
end})
-- 54  it lands flat, and it is a wave
D(54, 78.25, 79.50, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false})
  local imp = sm(T3.flat - 0.01, T3.flat + 0.05, t) * math.exp(-math.max(0, t - T3.flat - 0.05) * 4)
  return look(V3(14090, 190, 60), V3(13600, 10, -300)), 68, 0.002 + 0.012 * imp
end})
-- 55  it is just the bay again
D(55, 79.50, 81.07, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = true}); town(S, t, "cheer"); heroDo(S, t, "grin2", {rs = {rad(160), 0, rad(10)}, ls = {rad(160), 0, rad(-10)}}); hazDo(S, t, "open", {rs = {rad(150), 0, rad(12)}, ls = {rad(150), 0, rad(-12)}})
  return look(V3(14013.4, 4.2, -8.5), V3(13992, 26, -160)), 72, 0.0015
end})
-- 56  over my shoulder, down at the king
D(56, 81.07, 82.08, {focus = function() return 26 end, focusR = 20, far = 0.06, update = function(t, k, S)
  local st = H.w3(S, t, {heroYaw = -40, tagHaz = false})
  local kg = kingDo(S, t, "angry", {ls = {rad(20), 0, rad(-20)}, rs = {rad(20), 0, rad(20)}}, H.JETTY + V3(0, 6, 0), 0.7)
  heroDo(S, t, "grin1"); hazDo(S, t, "smile")
  local kh = headOf(kg)
  local e = S.act("KingDrip"); if e then e.CFrame = CF(kh + V3(0, 1.4, 0)) end
  if once(S, "kd") then S.rate("KingDrip", 30) end
  return look(V3(14007.6, 7.0, -13.6), kh + V3(-3, 1, 2)), 44, 0.001
end})
-- 57  "Sixty years of coins. He needed one."
D(57, 82.08, 84.55, {focus = function() return 5 end, focusR = 5, far = 0.25, update = function(t, k, S)
  local st = H.w3(S, t, {heroYaw = -30, tagHaz = false})
  local h = heroDo(S, t, false); if h then heroTalk(S, h, t) end
  hazDo(S, t, "smile")
  local hh = headOf(h)
  local gl = S.act("HeroGlow"); if gl then gl.CFrame = CF(hh + V3(2.4, 1.2, -4.4)); local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Color = Color3.fromRGB(214, 222, 255); l.Range = 24; l.Brightness = 0.9 end end
  return look(hh + V3(2.7, -0.9, -4.9), hh + V3(0.1, 0.25, 0)), 38, 0.0008
end})
-- 58  the star giant opens its hand over the town
D(58, 84.55, 86.32, {update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false})
  local sp = st.spalm or V3(14030, 240, -170)
  if t >= T3.sopen and once(S, "pg") then local e = S.act("PalmGold"); if e then e.CFrame = CF(sp + V3(0, -30, 20)) end; S.rate("PalmGold", 60) end
  return look(V3(14022, 5, -4), sp + V3(-10, 30, -40)), 80, 0.001
end})
-- 59  coins fall slowly over the rooftops and the dock
D(59, 86.32, 87.72, {update = function(t, k, S)
  local st = H.w3(S, t); town(S, t, "catch")
  heroDo(S, t, "grin2", UP); hazDo(S, t, "open", UP)
  local e = S.ease(k)
  return look(V3(14118, lerp(104, 96, e), 82), V3(14010, 22, -30)), 62, 0.0008
end})
-- 60  the kids each catch one
D(60, 87.72, 89.42, {focus = function() return 14 end, focusR = 12, far = 0.1, update = function(t, k, S)
  local st = H.w3(S, t, {tagHaz = false}); town(S, t, "catch")
  heroDo(S, t, "grin2", UP); hazDo(S, t, "open", UP)
  return look(V3(14021, 2.6, -30):Lerp(V3(14022, 2.8, -29), k), V3(14024, 4.6, -15)), 50, 0.0008
end})
-- 61  the king catches one, and looks up
D(61, 89.42, 91.19, {focus = function() return 7 end, focusR = 6, far = 0.2, update = function(t, k, S)
  local up = sm(90.5, 91.1, t)
  local st = H.w3(S, t)
  local kg = kingDo(S, t, up > 0.5 and "smug" or "neutral", {rs = {rad(84), 0, rad(-10)}, neck = {rad(-14) + rad(40) * up, 0, 0}})
  local kh = headOf(kg)
  local hand = kg and kg:FindFirstChild("RightHand")
  local c = S.act("Coin2")
  if c and hand then
    local u = clamp((t - (T3.kcatch - 0.5)) / 0.5, 0, 1)
    c.Transparency = 0; c.CFrame = CF(hand.Position + V3(0, 0.6 + 14 * (1 - u), 0)) * CFrame.Angles(t * 6 * (1 - u), 0, rad(90))
  end
  local e = S.ease(k)
  return look(kh + V3(-4.4 + 0.8 * e, -0.7, 4.4 - 0.8 * e), kh + V3(0, 0.2 + 0.5 * up, 0)), 38, 0.0008
end})
-- 62  he throws it into the star giant
D(62, 91.19, 93.00, {update = function(t, k, S)
  local st = H.w3(S, t, {kingLook = V3(-0.1, 0, -1)})
  local w = sm(91.19, 91.4, t); local r = sm(T3.kthrow - 0.04, T3.kthrow + 0.08, t)
  local kg = kingDo(S, t, "angry", {rs = {rad(lerp(40, 200, r) - 70 * w * (1 - r)), 0, rad(-10)}, waist = {rad(lerp(10, -16, r)), 0, 0}, neck = {rad(24), 0, 0}})
  local kh = headOf(kg)
  return look(kh + V3(3.2, -0.6, 8.5), kh + V3(-8, lerp(12, 48, sm(T3.kthrow, 93.0, t)), -40)), 84, 0.0015
end})
-- 63  my face: I had just shown him how
D(63, 93.00, 94.56, {focus = function() return 5 end, focusR = 4, far = 0.3, update = function(t, k, S)
  local st = H.w3(S, t)
  local h = heroDo(S, t, "shocked", UP)
  local hh = headOf(h)
  local e = S.ease(k)
  return look(hh + V3(-1.2, -0.6, lerp(-6.2, -4.6, e)), hh + V3(0, 0.15, 0)), 32, 0.0006
end})
-- 64  every star in the sky goes out
D(64, 94.56, 96.87, {update = function(t, k, S)
  local st = H.w3(S, t); town(S, t, "gasp", SR + V3(0, 900, 0)); heroDo(S, t, "shocked", UP); hazDo(S, t, "shock", UP)
  return look(V3(14017, 6, -1), V3(13958, 640, -700)), 90, 0.0006
end})
-- 65  except one
D(65, 96.87, 97.76, {update = function(t, k, S)
  local st = H.w3(S, t)
  return look(V3(14012, 3, -12), STARLOOK), 40, 0.0004
end})
-- 66  it is getting bigger
D(66, 97.76, 98.94, {update = function(t, k, S)
  local st = H.w3(S, t)
  return look(V3(14012, 3, -12), STARLOOK), lerp(40, 26, S.ease(k)), 0.0012
end})
-- 67  me in the growing light, my Leviathan beside me showing its teeth
D(67, 98.94, 100.20, {focus = function() return 8 end, focusR = 30, far = 0.04, update = function(t, k, S)
  local st = H.w3(S, t, {heroYaw = 0, tagHaz = false})
  local h = heroDo(S, t, "determined", UP, STARLOOK, 0.5); hazDo(S, t, "shock", UP)
  local hh = headOf(h)
  local gl = S.act("HeroGlow"); if gl then gl.CFrame = CF(hh + V3(3, 6, -12)); local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Color = Color3.fromRGB(255, 244, 214); l.Range = 34; l.Brightness = 0.5 + 0.7 * k end end
  return look(V3(14004.5, 2.4, -27.5), hh + V3(0.8, 0.2, 0)), 50, 0.001
end})
-- 68  the three of us under the growing star
D(68, 100.20, 103.00, {update = function(t, k, S)
  local st = H.w3(S, t, {heroYaw = 0, tagHaz = false}); town(S, t, "gasp", STARLOOK)
  heroDo(S, t, "determined", UP); hazDo(S, t, "shock", UP)
  return look(V3(14012.6, 3.4, -5):Lerp(V3(14012.6, 3.6, -4), k), V3(14046, 360, -420)), 88, 0.0008
end})
return L
