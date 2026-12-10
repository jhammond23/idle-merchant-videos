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
-- ReplicatedStorage.ShotLib_Q3 (Claude, 12-09): shots 38-55 of "THE STAR EATER KNELT TO ME." (the kneel, the pour, the king, the final image, the end screen)
local KS = V3(0.15, 0, 1)
local function crownCam(S, t, st, cam, off)
  H.crownT(S, t, st, {crown = cam * (off or CF(0.5, -0.5, -5.6)) * CFrame.Angles(rad(12), 0, 0), crownWater = true})
end
local function noseRig(S, t, st, back, up, side)
  local d = toEye(st); local p = st.hero.Position
  return CFrame.lookAt(p - d * (back or 4.5) + V3(side or 0, up or 2.6, 0), st.seEye), d
end
-- 38  SHARE MOMENT: it kneels, chin dipping, eye level with the fish. KNELT. TO A GOLDFISH. is burned in for 2 s. No shake.
D(38, 59.02, 60.62, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "neutral", st.seEye)
  heroDo(S, t, "grin1", {rs = {rad(150), 0, rad(6)}, neck = {rad(14), 0, 0}})
  local cam = noseRig(S, t, st, 4.5, 2.6)
  crownCam(S, t, st, cam)
  return cam, 62, 0.001
end})
-- 39  second angle: the fish close, 1 IN 2 beside it
D(39, 60.62, 62.23, {focus = function() return 5 end, focusR = 6, far = 0.2, update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "smile", st.seEye)
  heroDo(S, t, "grin1", {rs = {rad(150), 0, rad(6)}, neck = {rad(14), 0, 0}})
  local cp = st.crownCF.Position
  return look(cp + V3(0.5, -2.2, 3.2 - 0.4 * k), cp + V3(0, 1.8, 0)), 50, 0.001
end})
-- 40  third angle: wide from the lighthouse, the kneeling cut-out, tiny me, the fish glowing; UP THERE: NEVER SEEN beside the eye
D(40, 62.23, 64.76, {update = function(t, k, S)
  local st = H.w4(S, t, {fglow = true}); town(S, t, "smile", st.seEye)
  heroDo(S, t, "grin1", {rs = {rad(150), 0, rad(6)}, neck = {rad(14), 0, 0}})
  if st.crownCF then H.fishGlow(S, st.crownCF.Position + V3(0, 1, 0), 36, 0.45) end
  return look(V3(14700, 430, 120):Lerp(V3(14660, 440, 100), k), V3(14010, 520, -330)), 70, 0.003
end})

-- 41  my face, calm: "Spit out the stars." The mouth opens
D(41, 64.76, 66.73, {focus = function() return 7 end, focusR = 6, far = 0.25, update = function(t, k, S)
  local st = H.w4(S, t, {tagNone = false}); town(S, t, "smile", st.seEye)
  local h = heroDo(S, t, false, {rs = {rad(60), 0, rad(8)}}); if h then heroTalk(S, h, t) end
  local d = toEye(st); local p = st.hero.Position
  return look(p + d * 3.4 + V3(0, 2.2, 0), p + V3(0, 1.8, 0)), 32, 0.001
end})
-- 42  ACT 3: the star waterfall: stars pour up out of the mouth and spread back across the sky
D(42, 66.73, 68.79, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "gasp", st.seMouth); hazDo(S, t, "shock", UP)
  return look(V3(14016, 4, -6), st.seMouth:Lerp(V3(14010, 1100, -400), S.ease(k))), 84, 0.003
end})
-- 43  Lil Haz's giant relights from the feet up; the coins rain back down and one lands near the like button and stays
D(43, 68.79, 70.82, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "cheer", st.hhead); hazDo(S, t, "open", {ls = {rad(160), 0, rad(-14)}, rs = {rad(160), 0, rad(14)}})
  local cam = look(V3(14040, 25, 10):Lerp(V3(14034, 22, 2), k), st.hhead:Lerp(st.hcf.Position + V3(0, 500, 0), 0.5))
  H.likeCoin4(S, cam, t, T4.coinBack + 0.5)
  return cam, 66, 0.003
end})
-- 44  the king, crownless, looking at the gold bay
D(44, 70.82, 72.49, {focus = function() return 7 end, focusR = 8, far = 0.2, update = function(t, k, S)
  local st = H.w4(S, t, {kingLook = V3(0.8, 0, -0.6)}); town(S, t, "smile", st.seEye)
  local kg = kingDo(S, t, "neutral", {neck = {rad(6), 0, 0}}); if kg then M.talk(kg, t, "King", 0.5) end
  local kh = headOf(kg)
  return look(kh + V3(5.2, -0.4, 3.8), kh + V3(0, 0, 0)), 36, 0.001
end})
-- 45  the bay full of goldfish in gold light, over the king's shoulder
D(45, 72.49, 74.80, {update = function(t, k, S)
  local st = H.w4(S, t, {kingLook = V3(0.2, 0, -1)}); town(S, t, "smile", st.seEye)
  local kg = kingDo(S, t, "neutral", {neck = {rad(8), 0, 0}}); if kg then M.talk(kg, t, "King", 0.5) end
  local kh = headOf(kg)
  return look(kh + V3(-1.6, 1.2, 3.2), V3(14030, -8, -120)), 60, 0.002
end})
-- 46  the king close, then pull out to the bay glittering with thousands of fish
D(46, 74.80, 77.56, {update = function(t, k, S)
  local st = H.w4(S, t, {kingLook = V3(0.4, 0, -1), fishK = 3.4}); town(S, t, "smile", st.seEye)
  local kg = kingDo(S, t, "neutral", {neck = {rad(8), 0, 0}}); if kg then M.talk(kg, t, "King", 0.5) end
  local kh = headOf(kg); local e = S.ease(k)
  return look((kh + V3(3.0, 0.3, -4.0)):Lerp(kh + V3(9, 6, -5), e), kh:Lerp(V3(14030, -8, -140), e)), lerp(40, 66, e), 0.002
end})
-- 47  "Lucky you." Me with the crown under my arm, a small grin
D(47, 77.56, 79.11, {focus = function() return 7 end, focusR = 6, far = 0.25, update = function(t, k, S)
  local st = H.w4(S, t, {tagMe = true}); town(S, t, "smile", st.seEye); kingDo(S, t, "neutral")
  local h = heroDo(S, t, false, {neck = {rad(-2), 0, 0}}); if h then heroTalk(S, h, t) end
  return look(V3(14009.4, 3.9, -23.2), V3(14010.1, 3.72, -17.5)), 36, 0.001
end})
-- 48  FINAL IMAGE: the Star Eater kneeling on the horizon, chin on its hands, pupil huge; stars back, the bay gold
D(48, 79.11, 80.85, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "smile", st.seEye)
  return look(V3(14011, 6, 6):Lerp(V3(14011, 7, 2), k), V3(14010, 370, -400)), 84, 0.003
end})
-- 49  goldfish jump at its eye
D(49, 80.85, 82.84, {update = function(t, k, S)
  local st = H.w4(S, t, {fishK = 3.0}); town(S, t, "smile", st.seEye)
  return look(H.BAYPT + V3(0, 1.4, 40), st.seEye + V3(0, -60, 0)), 44, 0.003
end})
-- 50  the chin-on-hands pose: a big kid at a fish tank
D(50, 82.84, 84.33, {update = function(t, k, S)
  local st = H.w4(S, t, {}); town(S, t, "smile", st.seEye)
  return look(V3(14040, 300, -200), st.seHead + V3(0, -120, 0)), 50, 0.003
end})
-- 51-55  END SCREEN plate: the kneeling Star Eater over the bay at night (text, chips and credit are added in post)
local function plate(n, t0, t1, camFn, fov, o)
  D(n, t0, t1, {update = function(t, k, S)
    local st = H.w4(S, t, o or {}); town(S, t, "smile", st.seEye)
    local cam = camFn(t, k, st)
    if t >= T4.coinBack then H.likeCoin4(S, cam, t, T4.coinBack + 0.5) end
    return cam, fov(k), 0.003
  end})
end
plate(51, 84.33, 85.65, function(t, k, st) return look(V3(14011, 6, 6), V3(14010, 370, -400)) end, function(k) return 84 end)
plate(52, 85.65, 87.26, function(t, k, st) return look(V3(14040, 10, 24), V3(14000, 300, -500)) end, function(k) return 70 end)
plate(53, 87.26, 89.46, function(t, k, st) return look(V3(14011, 4.5, 5), V3(14010, 200, -400)) end, function(k) return 76 end, {fishK = 3.4})
plate(54, 89.46, 91.29, function(t, k, st) return look(V3(14011, 6, 6):Lerp(V3(14015, 8, -4), k), st.seMouth:Lerp(st.seHead, 0.3)) end, function(k) return lerp(74, 50, k) end)
plate(55, 91.29, 93.32, function(t, k, st) return look(V3(14011, 6, 6):Lerp(V3(14011, 7, 2), k), V3(14010, 370, -400)) end, function(k) return 84 end)
return L
