local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("Lev4Help"):Clone())
local M, K, T3, T4 = H.M, H.K, H.T3, H.T4
local V3, CF = Vector3.new, CFrame.new
local C = Color3.fromRGB
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, eout, ein, hash = H.sm, H.lerp, H.eout, H.ein, H.hash
local function look(a, b) return CFrame.lookAt(a, b) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function headOf(m) local h = m and m:FindFirstChild("Head"); return (h and h.Position) or (m and (m:GetPivot().Position + V3(0, 2, 0))) or V3() end
-- the town: idle, look somewhere, one mood. From 22.34 the whole crowd KNEELS in a wave along the dock (me and the king stay standing) until the Star Eater kneels (60 s).
local function town(S, t, mode, target)
  for i, m in ipairs(humans(S)) do
    if m.Name ~= "Hero" and m.Name ~= "King" then
      M.idle(m, t, i * 0.77)
      if target then M.lookAt(m, target, 0.8) end
      local ph = i * 0.83
      if mode == "gasp" then M.over(m, {waist = {rad(7), 0, 0}, ls = {rad(25), 0, rad(10)}, rs = {rad(25), 0, rad(-10)}}); S.face(m, "shock")
      elseif mode == "cheer" then local b = sin(t * 12 + ph); M.over(m, {ls = {rad(160 + 12 * b), 0, rad(-16)}, rs = {rad(160 - 12 * b), 0, rad(16)}, waist = {rad(-6), 0, 0}}); S.face(m, "open")
      elseif mode == "smile" then S.face(m, "smile")
      elseif mode == "shock" then S.face(m, "shock")
      else S.face(m, "neutral") end
      local home = m:GetAttribute("Home3")
      if home then
        local w = (home.Position.X - 13990) / 130 * 0.8
        local kk = sm(T4.knelt + w, T4.knelt + w + 0.5, t) * (1 - sm(60.0, 60.8, t))
        if kk > 0.01 then
          M.over(m, {waist = {rad(38) * kk, 0, 0}, neck = {rad(28) * kk, 0, 0}, ls = {rad(20) * kk, 0, rad(8)}, rs = {rad(20) * kk, 0, rad(-8)}})
          m:PivotTo(home * CF(0, -1.7 * kk, 0))
        end
      end
    end
  end
end
local function heroDo(S, t, face, over, at, amt) local h = S.act("Hero"); if h then M.idle(h, t, 0.3); if over then M.over(h, over) end; if face ~= false then S.hface(h, face or "determined") end; if at then M.lookAt(h, at, amt or 0.6) end end return h end
local function hazDo(S, t, face, over, at, amt) local z = S.act("LilHaz"); if z then M.idle(z, t, 1.3); if over then M.over(z, over) end; S.face(z, face or "neutral"); if at then M.lookAt(z, at, amt or 0.6) end end return z end
local function kingDo(S, t, face, over, at, amt) local k = S.act("King"); if k then M.idle(k, t, 0.5); if over then M.over(k, over) end; if face then S.face(k, face) end; if at then M.lookAt(k, at, amt or 0.6) end end return k end
local function heroTalk(S, h, t) local j = select(1, M.lipAt("Hero", t)) or 0; S.hface(h, j > 0.5 and "grin2" or (j > 0.14 and "grin1" or "grin0")) end
local UP = {neck = {rad(26), 0, 0}}
local POINTUP = {rs = {rad(150), 0, rad(6)}, neck = {rad(20), 0, 0}}
local WIDE = {focus = function() return 160 end, focusR = 160, far = 0.02}
local FACE = {focus = function() return 7 end, focusR = 6, far = 0.25}
local NEED = {"SEBody", "Leviathan", "CastleRoot", "SStand", "Dome", "UpCoins", "HazStars", "Crown4", "GoldFish", "LilHaz", "King", "Hero", "LikeCoin4"}
local function D(n, t0, t1, def)
  def.t0 = t0; def.t1 = t1; def.light = "golden"; def.need = def.need or NEED; def.settle = def.settle or 3
  if not def.focus then def.focus = WIDE.focus; def.focusR = WIDE.focusR; def.far = WIDE.far end
  local init = def.init
  def.init = function(S) H.reset4(S); H.light(S, "lev4_gold"); prepAll(S); if init then init(S) end end
  L[n] = def
end
-- the direction from me (on the Leviathan's nose) to the Star Eater's eye, flat
local function toEye(st) local d = (st.seEye - st.hero.Position) * V3(1, 0, 1); return (d.Magnitude > 1) and d.Unit or V3(0, 0, -1) end
-- ReplicatedStorage.ShotLib_Q2 (Claude, 12-09): shots 20-37 of "THE STAR EATER KNELT TO ME." (the fingertip, the dark, the staring, the crown and the goldfish, the climb to the eye)
local KS = V3(0.15, 0, 1)
-- 20  a black fingertip the size of a ship comes down over the king and touches his crown
D(20, 29.36, 30.77, {focus = function() return 30 end, focusR = 60, far = 0.04, update = function(t, k, S)
  local st = H.w4(S, t, {kingLook = KS})
  local kg = kingDo(S, t, "shock", {ls = {rad(30), 0, rad(-20)}, rs = {rad(30), 0, rad(20)}}); town(S, t, "gasp", st.seMouth)
  local kh = headOf(kg); local tip = st.tip or (kh + V3(0, 8, 0))
  return look(kh + V3(-19, 3.4, 1.5), kh + V3(1, 4.4, -0.6)), 62, 0.002
end})
-- 21  the gold lifts off the crown in a ribbon and goes up the finger; the crown turns grey; then the king's face
D(21, 30.77, 31.98, {focus = function() return 7 end, focusR = 10, far = 0.2, update = function(t, k, S)
  local st = H.w4(S, t, {kingLook = KS})
  local kg = kingDo(S, t, "shock", {ls = {rad(30), 0, rad(-20)}, rs = {rad(30), 0, rad(20)}}); town(S, t, "gasp", st.seMouth)
  local kh = headOf(kg); local cp = (st.crownCF and st.crownCF.Position) or (kh + V3(0, 3, 0))
  if k < 0.55 then return look(cp + V3(2.4, 1.0, 7.4), cp + V3(0, 1.3, 0)), 36, 0.001 end
  return look(kh + V3(2.2, -0.2, 5.5), kh + V3(0, 0.2, 0)), 34, 0.001
end})
-- 22  the last stars stream into the mouth; the sky behind them dims
D(22, 31.98, 33.66, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "shock", st.seMouth); heroDo(S, t, "shocked", UP)
  return look(V3(14040, 6, -8), st.seMouth + V3(0, 500, 0)), 80, 0.003
end})
-- 23  stars drain out of Lil Haz's giant and rush up to the mouth; it goes dark from the feet up
D(23, 33.66, 35.83, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "shock", st.hheart); heroDo(S, t, "shocked", UP); hazDo(S, t, "shock", UP)
  return look(V3(14030, 30, -20), st.hheart:Lerp(st.seMouth, S.ease(k) * 0.7)), 70, 0.003
end})
-- 24  the gold leaves the sky; the town becomes silhouettes
D(24, 35.83, 37.20, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "shock", st.seHead); heroDo(S, t, "shocked", UP); hazDo(S, t, "shock", UP)
  return look(V3(14017, 4, -7), st.seHead + V3(0, -280, 0)), 70, 0.003
end})
-- 25  a thin line of dawn on the east horizon; the black head starts to turn toward it
D(25, 37.20, 39.00, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "shock", H.DAWN); heroDo(S, t, "shocked", UP, H.DAWN)
  return look(V3(14070, 40, 100), V3(12900, 30, -140):Lerp(H.DAWN + V3(0, 50, 0), S.ease(k))), 70, 0.003
end})
-- 26  the head stops; the pupil drops to the bay
D(26, 39.00, 40.61, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "neutral", H.BAYPT); heroDo(S, t, "determined", nil, H.BAYPT)
  return look(V3(14070, 700, -330), st.seEye), 30, 0.003
end})
-- 27  the bay glitters with goldfish, the only light left
D(27, 40.61, 42.64, {update = function(t, k, S)
  local st = H.w4(S, t, {fishK = 5}); town(S, t, "neutral", H.BAYPT); heroDo(S, t, "determined", nil, H.BAYPT)
  return look(V3(13990, 55, -40):Lerp(V3(13996, 58, -46), k), V3(14030, -6, -140):Lerp(V3(14030, -6, -215), k)), 66, 0.003
end})
-- 28  inside its chest: a slow spiral of swallowed stars (no water)
D(28, 42.64, 44.40, {update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false}); town(S, t, "neutral", H.BAYPT)
  local c = st.seChest
  return look(c + V3(0, -30, lerp(720, 450, S.ease(k))), c), 40, 0.003
end})
-- 29  an eye that fills the frame: one goldfish reflected small in it
D(29, 44.40, 45.93, {update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false}); town(S, t, "neutral", H.BAYPT)
  local ef = S.act("EyeFish")
  if ef then
    local dir = (H.BAYPT - st.seEye).Unit
    ef.CFrame = CFrame.lookAt(st.seEye + dir * 97 + V3(0, 6, 0), st.seEye + dir * 200) * CFrame.Angles(0, 0, rad(90))
  end
  local pu = S.act("SEBody") and S.act("SEBody"):FindFirstChild("Pupil"); local pp = pu and pu.Position or (st.seEye + V3(0, -70, 40))
  return look(pp + V3(0, 6, lerp(170, 150, k)), pp + V3(0, 3, 0)), 30, 0.002
end})
-- 30  the crowd looks up, hands over their pockets; the king stares at my Leviathan
D(30, 45.93, 47.61, {focus = function() return 12 end, focusR = 30, far = 0.05, update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false, kingLook = V3(-1, 0, 0.1)}); town(S, t, "gasp", st.seEye); heroDo(S, t, "determined", UP)
  local kg = kingDo(S, t, "shock", {neck = {rad(-6), 0, 0}}); local kh = headOf(kg)
  return look(kh + V3(5, -1, 8), kh + V3(-6, 0, 0)), 56, 0.002
end})
-- 31  my face: the idea lands, a small smile
D(31, 47.61, 48.80, {focus = function() return 7 end, focusR = 6, far = 0.25, update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false}); town(S, t, "neutral", st.seEye)
  heroDo(S, t, "grin1", {neck = {rad(-3), 0, 0}})
  return look(V3(14009.4, 3.9, -23.2), V3(14010.1, 3.72, -17.5)), 38 - 4 * k, 0.001
end})
-- 32  I lift the grey crown off the king's head
D(32, 48.80, 50.08, {update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false, kingLook = V3(0, 0, 1)}); town(S, t, "neutral", st.seEye)
  heroDo(S, t, "determined", {rs = {rad(110), 0, rad(8)}}); kingDo(S, t, "shock")
  local mid = (st.hero.Position + st.king.Position) / 2
  return look(V3(14000, 3.8, -22), V3(14016, 0.6, -27)), 46, 0.002
end})
-- 33  I dip the crown off the jetty; one goldfish swims in the water-filled crown
D(33, 50.08, 51.97, {focus = function() return 5 end, focusR = 6, far = 0.2, update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false}); town(S, t, "neutral", st.seEye)
  heroDo(S, t, "determined", {rs = {rad(70), 0, rad(8)}, waist = {rad(14), 0, 0}})
  local WP = V3(14012.5, H.WATER + 0.9, -25)
  return look(WP + V3(2.2, 1.2, 3.6), WP + V3(0, 0.5 + 0.8 * k, 0)), 44, 0.001
end})
-- 34  straight down the Leviathan's neck as it rises past the lighthouse (I am on its nose)
D(34, 51.97, 53.51, {update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false}); town(S, t, "neutral", st.seEye)
  heroDo(S, t, "determined", {rs = {rad(100), 0, rad(8)}})
  local d = toEye(st); local p = st.hero.Position
  return look(p - d * 8 + V3(1.5, 12, 0), p + d * 40 + V3(0, 40 + 120 * k, 0)), 76, 0.003
end})
-- 35  past the lantern; then the eye fills the frame
D(35, 53.51, 55.69, {update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false}); town(S, t, "neutral", st.seEye)
  heroDo(S, t, "determined", {rs = {rad(110), 0, rad(8)}})
  local d = toEye(st); local p = st.hero.Position; local e = S.ease(k)
  local sd = V3(0, 1, 0):Cross(d).Unit; local cp = p - d * 2.5 + sd * 10.5 + V3(0, 2.4, 0); local dH = (p + V3(0, 1.5, 0) - cp).Unit; local dE = (st.seEye - cp).Unit
  local ang = math.deg(math.acos(math.clamp(dH:Dot(dE), -1, 1)))
  return look(cp, cp + (dH + dE).Unit * 50), math.clamp(ang + 20, 44, 100), 0.003
end})
-- 36  I stand steady on its nose, the crown held up with one goldfish swimming in water
D(36, 55.69, 57.22, {focus = function() return 14 end, focusR = 30, far = 0.04, update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false}); town(S, t, "neutral", st.seEye)
  heroDo(S, t, "determined", {rs = {rad(150), 0, rad(6)}, neck = {rad(14), 0, 0}})
  local d = toEye(st); local p = st.hero.Position
  local sd = V3(0, 1, 0):Cross(d).Unit; local cp = p - d * 2 + sd * 10 + V3(0, 2, 0); local dH = (p + V3(0, 2.5, 0) - cp).Unit; local dE = (st.seEye - cp).Unit
  local ang = math.deg(math.acos(math.clamp(dH:Dot(dE), -1, 1)))
  return look(cp, cp + (dH * 0.7 + dE * 0.3).Unit * 50), math.clamp(ang + 26, 46, 100), 0.002
end})
-- 37  forced perspective: the crown and fish near the lens as big as the star-eye behind; 1 IN 2 and 1 OF NONE side by side
D(37, 57.22, 59.02, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "neutral", st.seEye)
  heroDo(S, t, "determined", {rs = {rad(150), 0, rad(6)}, neck = {rad(14), 0, 0}})
  local d = toEye(st); local cp = st.hero.Position - d * 4.5 + V3(0, 2.6, 0)
  local cam = look(cp, st.seEye + V3(0, -10 * k, 0))
  H.crownT(S, t, st, {crown = cam * CF(0.5, -0.5, -5.6) * CFrame.Angles(rad(12), 0, 0), crownWater = true})
  return cam, 62, 0.001
end})
return L
