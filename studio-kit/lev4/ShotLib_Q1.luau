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
-- ReplicatedStorage.ShotLib_Q1 (Claude, 12-09): shots 1-19 of "THE STAR EATER KNELT TO ME." (frame 0, the reveal, the tag, the bows, the king, the town kneels, the coins fall up)
local DOCK = V3(14017, 4.2, -7)
local QUAY = V3(14075, 60, 150)
local KS = V3(0.15, 0, 1)                                           -- the king faces south (toward the camera) in his close shots
-- 1  FRAME 0 (bright): the black cut-out against the gold sky, one star-eye, me on the jetty with my rainbow tag; crash zoom to the eye
D(1, 0.00, 2.50, {update = function(t, k, S)
  local st = H.w4(S, t, {tagMe = true, heroYaw = 0}); town(S, t, "gasp", st.seEye); heroDo(S, t, "shocked", {neck = {rad(30), 0, 0}}); hazDo(S, t, "shock", nil, st.seEye)
  local e = eout(k * 1.1)
  return look(V3(14011.6, 1.3, -8.6), st.seHead + V3(0, lerp(-150, 15, e), 0)), lerp(76, 44, e), 0.004 + 0.012 * (1 - e)
end})
-- 2  the king in the shallows, arms up, smug; goldfish glint around his knees
D(2, 2.50, 4.01, {focus = function() return 12 end, focusR = 30, far = 0.05, update = function(t, k, S)
  local st = H.w4(S, t, {kingLook = KS})
  local kg = kingDo(S, t, "smug", {ls = {rad(60), 0, rad(-70)}, rs = {rad(60), 0, rad(70)}, waist = {rad(-8), 0, 0}})
  local kh = headOf(kg)
  return look(kh + V3(0.15, 0, 1) * 11 + V3(0, -3.2, 0), kh + V3(0, 4, 0)) * CFrame.Angles(0, 0, rad(8)), 62, 0.0015
end})
-- 3  streams of stars pour from the gold sky into the mouth
D(3, 4.01, 5.02, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.seMouth); heroDo(S, t, "shocked", UP)
  return look(V3(14040, 20, 10), st.seMouth + V3(0, 120 * k, 0)), 70, 0.003
end})
-- 4  worm's-eye up the black cut-out: a giant-shaped hole in the gold sky
D(4, 5.02, 6.70, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.seHead); heroDo(S, t, "shocked", UP)
  return look(V3(14011, 2, -9), st.seChest:Lerp(st.seHead, S.ease(k))), 88, 0.003
end})
-- 5  push to the head; the eye looks down; a flare builds
D(5, 6.70, 8.59, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.seHead); heroDo(S, t, "shocked", UP)
  local e = S.ease(k)
  return look(V3(14030, lerp(60, 480, e), -250), st.seHead), 46, 0.003
end})
-- 6  1 OF NONE slams in over its head, SHOULD NOT EXIST flickers under it
D(6, 8.59, 10.32, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.seHead); heroDo(S, t, "shocked", UP)
  local imp = sm(T4.tagx, T4.tagx + 0.06, t) * math.exp(-math.max(0, t - T4.tagx - 0.06) * 6)
  return look(V3(14030, 480, -250), st.seHead + V3(0, 120, 0)), 40 - 3 * imp, 0.002 + 0.02 * imp
end})
-- 7  the eye looks down at the whole town; the pupil narrows
D(7, 10.32, 11.54, {update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false}); town(S, t, "gasp", st.seEye); heroDo(S, t, "shocked", UP)
  return look(V3(14016, 5, -8), st.seEye), 60 - 4 * k, 0.003
end})
-- 8  my Leviathan, 1 IN 10,000,000
D(8, 11.54, 13.59, {focus = function() return 30 end, focusR = 40, far = 0.05, update = function(t, k, S)
  local st = H.w4(S, t, {tagLK = 0.2}); town(S, t, "gasp", st.seEye); heroDo(S, t, "determined", UP)
  local lh = st.levHead.Position
  return look(lh + V3(22, 6, 26), lh + V3(0, 3, 0)), 52, 0.002
end})
-- 9  it bows: its head goes down
D(9, 13.59, 14.84, {focus = function() return 30 end, focusR = 40, far = 0.05, update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.seEye); heroDo(S, t, "determined", UP)
  local lh = st.levHead.Position
  return look(lh + V3(lerp(20, 14, k), lerp(10, 4, k), lerp(24, 18, k)), lh + V3(0, 1, 0)), 50, 0.002
end})
-- 10  Lil Haz and me; far behind us his star giant, still lit
D(10, 14.84, 16.06, {focus = function() return 14 end, focusR = 30, far = 0.04, update = function(t, k, S)
  local st = H.w4(S, t, {heroYaw = 0, tagMe = true}); town(S, t, "gasp", st.hhead); heroDo(S, t, "determined", UP); hazDo(S, t, "smile", UP)
  return look(V3(14024, 3.5, -6), V3(13960, 70, -190):Lerp(st.hhead, 0.3)), 55, 0.002
end})
-- 11  1 IN INFINITY slams over Lil Haz's giant; it drops to one knee
D(11, 16.06, 17.82, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.hhead); heroDo(S, t, "determined", UP); hazDo(S, t, "shock", UP)
  return look(V3(14040, 40, 30), st.hhead:Lerp(st.hcf.Position + V3(0, 600, 0), 0.4)), 66, 0.003
end})
-- 12  the king laughs, gold light on his face
D(12, 17.82, 18.83, {focus = function() return 14 end, focusR = 30, far = 0.05, update = function(t, k, S)
  local st = H.w4(S, t, {kingLook = KS})
  local kg = kingDo(S, t, "open", {ls = {rad(70), 0, rad(-40)}, rs = {rad(70), 0, rad(40)}, waist = {rad(-14), 0, 0}, neck = {rad(-18), 0, 0}}); town(S, t, "gasp", st.seEye)
  local kh = headOf(kg)
  return look(kh + V3(0.15, 0, 1) * 15 + V3(0, -4, 0), kh + V3(0, 3, 0)) * CFrame.Angles(0, 0, rad(-6)), 60, 0.002
end})
-- 13  the king shouts: "Nothing is rarer than none."
D(13, 18.83, 20.63, {focus = function() return 7 end, focusR = 6, far = 0.25, update = function(t, k, S)
  local st = H.w4(S, t, {})
  local kg = kingDo(S, t, "smug", {rs = {rad(160), 0, rad(14)}, ls = {rad(20), 0, rad(-30)}, waist = {rad(-10), 0, 0}, neck = {rad(-8), 0, 0}}); town(S, t, "gasp", st.seEye)
  if kg then M.talk(kg, t, "King", 1.2) end
  local kh = headOf(kg)
  return look(kh + V3(2.2, -1.0, 6.2), kh + V3(0, 0.25, 0)), 34 - 2 * k, 0.001
end})
-- 14  "Kneel, boy!" The king points straight at me
D(14, 20.63, 21.66, {focus = function() return 7 end, focusR = 6, far = 0.25, update = function(t, k, S)
  local st = H.w4(S, t, {})
  local kg = kingDo(S, t, "smug", {rs = {rad(100), 0, rad(-20)}, ls = {rad(20), 0, rad(-30)}, waist = {rad(-6), 0, 0}}); town(S, t, "gasp", st.seEye)
  if kg then M.talk(kg, t, "King", 1.2) end
  local kh = headOf(kg)
  return look(kh + V3(-2.6, -0.4, 5.8), kh + V3(0.2, 0.2, 0)), 34, 0.001
end})
-- 15  the whole dock kneels in a wave; only I am still standing
D(15, 21.66, 23.06, {update = function(t, k, S)
  local st = H.w4(S, t, {tagMe = true}); town(S, t, "neutral", nil); heroDo(S, t, "determined"); hazDo(S, t, "neutral")
  return look(V3(14070, 3.5, -14) + V3(-60 * k, 0, 0), V3(14010, 1, -18)), 60, 0.002
end})
-- 16  I stand alone, lit gold, the black giant over me; push to my face on "nothing"
D(16, 23.06, 24.94, {focus = function() return 7 end, focusR = 6, far = 0.25, update = function(t, k, S)
  local st = H.w4(S, t, {tagMe = true}); town(S, t, "neutral", nil)
  local h = heroDo(S, t, "grin1", {neck = {rad(-4), 0, 0}}); if h then heroTalk(S, h, t) end
  local e = S.ease(k)
  return look(V3(14008.6, 3.2, -21.5):Lerp(V3(14010, 3.9, -19.6), e), V3(14010.2, 5.2, -17.5)), lerp(52, 32, e), 0.001
end})
-- 17  a market stall's coins lift off, one by one
D(17, 24.94, 26.22, {focus = function() return 9 end, focusR = 14, far = 0.1, update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.seEye); heroDo(S, t, "shocked", UP)
  local stl = S.act("Stall4"); local top = stl and stl:GetAttribute("Top") or V3(14043, 6.5, 8)
  return look(top + V3(3, 1.6, 8), top + V3(0, 2.4 + 4 * k, 0)), 50, 0.002
end})
-- 18  coins float out of a kid's pocket and stream up past his face
D(18, 26.22, 27.44, {focus = function() return 5 end, focusR = 6, far = 0.2, update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.seEye); heroDo(S, t, "shocked", UP); hazDo(S, t, "shock", {neck = {rad(26), 0, 0}})
  local hz = st.haz.Position
  return look(hz + V3(3.0, 1.0, 3.4), hz + V3(0, 1.6 + 6 * k, 0)), 56, 0.002
end})
-- 19  ACT 2: rain going backward: the whole town streaks gold into the mouth
D(19, 27.44, 29.36, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.seMouth); heroDo(S, t, "shocked", UP); hazDo(S, t, "shock", UP)
  return look(QUAY, V3(14030, 160, -100):Lerp(st.seMouth, S.ease(k))), 80, 0.003
end})
return L
