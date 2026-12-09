local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("Lev2Help"):Clone())
local M, K, B = H.M, H.K, H.T
local Lg = game:GetService("Lighting")
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, eout, ein, hash = H.sm, H.lerp, H.eout, H.ein, H.hash
local function look(a, b) return CFrame.lookAt(a, b) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local function headOf(m) local h = m and m:FindFirstChild("Head"); return (h and h.Position) or (m and (m:GetPivot().Position + V3(0, 2, 0))) or V3() end
local CASTLE = V3(13886, 50, -186)
local KIDCAM = V3(14015.5, -3.2, -24)        -- just off the jetty, down at the water, looking out at the castle
local function fishScale(S, name, sc) local f = S.act(name); if f and f:IsA("Model") then f:ScaleTo(sc) end end
-- the town (kids, the prince, the quay crowd): idle, look somewhere, one mood
local function town(S, t, mode, target)
  for i, m in ipairs(humans(S)) do
    if m.Name ~= "Hero" and m.Name ~= "King" then
      M.idle(m, t, i * 0.77)
      if target then M.lookAt(m, target, 0.8) end
      local ph = i * 0.83
      if mode == "gasp" then M.over(m, {waist = {rad(7), 0, 0}, ls = {rad(25), 0, rad(10)}, rs = {rad(25), 0, rad(-10)}}); S.face(m, "shock")
      elseif mode == "laugh" then local b = sin(t * 11 + ph); M.over(m, {waist = {rad(8 + 5 * b), 0, 0}, ls = {rad(40 + 10 * b), 0, rad(-14)}, rs = {rad(100), 0, rad(8)}}); S.face(m, "laugh")
      elseif mode == "flinch" then M.over(m, {waist = {rad(-14), 0, 0}, ls = {rad(120), 0, rad(-30)}, rs = {rad(120), 0, rad(30)}}); S.face(m, "shock")
      elseif mode == "smile" then S.face(m, "smile")
      elseif mode == "shock" then S.face(m, "shock")
      else S.face(m, "neutral") end
    end
  end
end
local function bored(h, t) M.idle(h, t, 0.3); M.over(h, {ls = {rad(58), 0, rad(46)}, rs = {rad(58), 0, rad(-46)}, neck = {rad(-3), rad(7) * sin(t * 0.7), 0}}) end
local function levDown() return H.jettyLev(-110, 0) end
-- the hero speaking: his grin opens with the recorded line
local function heroTalk(S, h, t) local j = select(1, M.lipAt("Hero", t)) or 0; S.hface(h, j > 0.5 and "grin2" or (j > 0.14 and "grin1" or "grin0")) end
-- a model fish (or the little turtle) leaping out of the sea and back
local function leap(S, name, t, ta, dur, p0, p1, apex)
  local f = S.act(name); if not f then return nil end
  local u = (t - ta) / dur
  if u < 0 or u > 1.2 then f:PivotTo(CF(p0 - V3(0, 40, 0))); return nil end
  local uu = math.min(u, 1)
  local pos = p0:Lerp(p1, uu) + V3(0, apex * 4 * uu * (1 - uu), 0)
  local vel = (p1 - p0) / dur + V3(0, apex * 4 * (1 - 2 * uu) / dur, 0)
  f:PivotTo(CFrame.lookAt(pos, pos + vel) * CFrame.Angles(0, 0, sin(t * 30) * 0.25))
  return pos
end
local function hide(S, names) for _, n in ipairs(names) do local m = S.act(n); if m then if m:IsA("Model") then m:PivotTo(CF(0, -400, 0)) else m.CFrame = CF(0, -400, 0) end end end end
local WIDE = {focus = function() return 160 end, focusR = 160, far = 0.02}
local function D(n, t0, t1, def)
  def.t0 = t0; def.t1 = t1; def.light = "golden"; def.need = def.need or {"BigTurtle", "Leviathan", "CastleRoot", "GoldFish", "Shadow"}; def.settle = def.settle or 3
  if not def.focus then def.focus = WIDE.focus; def.focusR = WIDE.focusR; def.far = WIDE.far end
  local init = def.init
  def.init = function(S) H.light(S, def.sky or "lev_day"); H.reset(S); prepAll(S); if init then init(S) end end
  L[n] = def
end
local function near(d, r, far) return function() return d end, r or 8, far or 0.12 end
-- ReplicatedStorage.ShotLib_K2 (Claude, 12-08): shots 23-48 of "I ASKED THE KING WHAT HE ROLLED." (the foot, the question, the tower, the goldfish, the turtle looks back)
local function towerMid(st, y) return st.CC * (K.TOWER + V3(0, y or 34, 0)) end
local function towerOut(st, dist, y, side) local d = K.TDIR; return st.CC * (K.TOWER + d * dist + V3(-d.Z, 0, d.X) * (side or 0) + V3(0, y or 34, 0)) end
local function kingIdle(S, t, face) local kg = S.act("King"); if kg then M.idle(kg, t, 0.5); if face then S.face(kg, face) end end return kg end
-- 23  The turtle put one foot on my Leviathan's tail
D(23, 31.27, 33.57, {update = function(t, k, S)
  local st = H.world(S, t)
  if t > 32.62 and once(S, "ft") then local e = S.act("FlopSplash"); if e then e.CFrame = CF(13926, -6.5, -176); e.Size = V3(16, 1, 16) end; S.emit("FlopSplash", 18) end
  local e = S.ease(k)
  local imp = sm(32.62, 32.68, t) * (1 - sm(32.75, 33.2, t))
  return look(V3(13910, -5.4, -160):Lerp(V3(13912, -5.2, -162), e), V3(13925, lerp(4, 0, e), -178)), 64, 0.003 + 0.02 * imp
end})
-- 24  That was the whole fight: it sighs
D(24, 33.57, 34.65, {update = function(t, k, S)
  local st = H.world(S, t)
  local hd = st.levHead or CF(13992, -4, -96)
  local b = S.act("Bubbles"); if b then b.CFrame = CF(hd.Position + hd.LookVector * 30 + V3(0, -2.5, 0)) end
  if t > 33.75 and once(S, "bb") then S.rate("Bubbles", 26) end
  if t > 34.3 and once(S, "bb2") then S.rate("Bubbles", 0) end
  local e = S.ease(k)
  return look(hd.Position + hd.LookVector * lerp(74, 68, e) + hd.RightVector * 22 + V3(0, 5, 0), hd.Position + hd.LookVector * 14 + V3(0, 1, 0)), 40, 0.002
end})
-- 25  The king said, "My collection is finished."
D(25, 34.65, 37.42, {update = function(t, k, S)
  local st = H.world(S, t)
  local kg = kingIdle(S, t)
  if kg then local a = sm(35.4, 35.9, t); M.over(kg, {ls = {rad(30) * a, 0, rad(-78) * a}, rs = {rad(30) * a, 0, rad(78) * a}, waist = {rad(6) * a, 0, 0}}); S.face(kg, "smug"); M.talk(kg, t, "King", 1.15) end
  local h = S.act("Hero"); if h then bored(h, t); S.hface(h, "overlooked"); M.lookAt(h, headOf(kg), 0.5) end
  for i = 1, 5 do local p = S.act("Pet" .. i); if p then S.creatureWalk(p, t, 0.1, 3) end end
  local e = S.ease(k)
  return look(st.CC * V3(lerp(6, 4, e), lerp(6, 8, e), lerp(-56, -52, e)), st.CC * V3(0, 20, -26)), 52, 0.002
end})
-- 26  So I asked him: from behind me in the cage, the king leaning over his rail far above
local function kingLean(S, t, h) local kg = S.act("King"); if kg then M.idle(kg, t, 0.5); M.over(kg, {waist = {rad(-34), 0, 0}, neck = {rad(-24), 0, 0}, ls = {rad(34), 0, rad(-10)}, rs = {rad(34), 0, rad(10)}}) end return kg end
D(26, 37.42, 38.26, {update = function(t, k, S)
  local st = H.world(S, t)
  local kg = kingLean(S, t); if kg then S.face(kg, "smug") end
  local h = S.act("Hero"); if h then M.idle(h, t, 0.3); S.hface(h, "determined"); M.over(h, {neck = {rad(34), 0, 0}, ls = {rad(70), 0, rad(-6)}, rs = {rad(70), 0, rad(6)}}) end
  local c = st.cage3 or st.CC
  local e = S.ease(k)
  return look(st.CC * V3(lerp(12, 11, e), 5, K.CAGEZ - 9.5), st.CC * V3(1.2, 17, K.CAGEZ + 3)), 58, 0.002
end})
-- 27  "What did you roll?"
D(27, 38.26, 39.26, {focus = function() return 3.6 end, focusR = 4, far = 0.25, update = function(t, k, S)
  local st = H.world(S, t)
  local kg = kingLean(S, t)
  local h = S.act("Hero"); local hp = headOf(h)
  if h then M.idle(h, t, 0.3); M.over(h, {ls = {rad(72), 0, rad(-6)}, rs = {rad(72), 0, rad(6)}, neck = {rad(12), 0, rad(6)}}); heroTalk(S, h, t) end
  local c = st.cage3 or st.CC
  local e = S.ease(k)
  return look(c * V3(-0.6, lerp(4.5, 4.6, e), lerp(-2.7, -2.5, e)), hp + V3(0, 0.05, 0)), 38, 0.0015
end})
-- 28  The king's smile fell off
D(28, 39.26, 40.84, {focus = function() return 12 end, focusR = 6, far = 0.2, update = function(t, k, S)
  local st = H.world(S, t)
  local kg = kingIdle(S, t)
  local drop = sm(39.72, 39.8, t)
  if kg then S.face(kg, drop > 0.5 and "angry" or "smug"); M.over(kg, {neck = {rad(-10) * drop, 0, 0}, waist = {rad(-12) + rad(-5) * drop, 0, 0}, ls = {rad(20) * (1 - drop), 0, rad(-40) * (1 - drop)}, rs = {rad(20) * (1 - drop), 0, rad(40) * (1 - drop)}}) end
  local hp = headOf(kg)
  local z = eout((t - 39.74) / 0.22)
  return look(st.CC * V3(2.2, 30.5, -37.5), hp + V3(0, 0.1, 0)), lerp(48, 24, z), 0.002 + 0.008 * sm(39.74, 39.8, t) * (1 - sm(39.9, 40.3, t))
end})
-- 29  Nobody has ever seen the king's roll: the town, whispering
D(29, 40.84, 42.84, {focus = function() return 14 end, focusR = 14, far = 0.08, update = function(t, k, S)
  local st = H.world(S, t)
  town(S, t, "shock", CASTLE)
  for i, m in ipairs(humans(S)) do if i % 3 == 0 and m.Name ~= "Hero" and m.Name ~= "King" then M.over(m, {neck = {0, rad(38) * sin(t * 1.6 + i), 0}, rs = {rad(60), 0, rad(-20)}}) end end
  local e = S.ease(k)
  return look(V3(14007.5, 1.0, -22):Lerp(V3(14010, 1.3, -22.5), e), V3(14030, 2.7, -17.5)), 50, 0.002
end})
-- 30  He keeps it locked in his tallest tower
D(30, 42.84, 44.86, {update = function(t, k, S)
  local st = H.world(S, t)
  local e = S.ease(k)
  return look(towerOut(st, lerp(58, 46, e), lerp(2, 8, e), 10), towerMid(st, lerp(16, 60, e))), lerp(58, 50, e), 0.002
end})
-- 31  My Leviathan couldn't get free
D(31, 44.86, 46.37, {update = function(t, k, S)
  local st = H.world(S, t)
  local e = S.ease(k)
  return look(V3(13944, 40, -152):Lerp(V3(13946, 36, -150), e), V3(13934, -6, -175)), 66, 0.004
end})
-- 32  But its nose could reach that tower
D(32, 46.37, 48.21, {update = function(t, k, S)
  local st = H.world(S, t)
  local h = S.act("Hero"); if h then M.idle(h, t, 0.3); S.hface(h, "grin1"); M.gesture(h, t, "point", 46.5, {holdAt = 0.6}) end
  local hd = st.levHead or CF(13937, 84, -188)
  local e = S.ease(k)
  return look(V3(13998, lerp(2, 40, e), lerp(-132, -150, e)), hd.Position:Lerp(towerMid(st, 36), 0.35)), lerp(62, 56, e), 0.003
end})
-- 33  One knock: held still
D(33, 48.21, 48.91, {update = function(t, k, S)
  local st = H.world(S, t)
  if t >= B.knock and once(S, "kn") then local e = S.act("KnockDust"); if e then e.CFrame = CF(towerOut(st, K.TOWR + 0.5, 36)) end; S.emit("KnockDust", 14) end
  local imp = sm(B.knock, B.knock + 0.03, t) * (1 - sm(B.knock + 0.06, B.knock + 0.3, t))
  return look(towerOut(st, 14, 33, 40), towerOut(st, 10, 36, 0)), 40, 0.0006 + 0.02 * imp
end})
-- 34  and the stone cracked off like an eggshell (FX4: cracks, the shell falling past the lens)
D(34, 48.91, 50.99, {update = function(t, k, S)
  S._rays = 0
  local st = H.world(S, t)
  if once(S, "kd") then local e = S.act("KnockDust"); if e then e.CFrame = CF(towerMid(st, 30)); e.Size = V3(16, 50, 16) end; S.rate("KnockDust", 30) end
  local e = S.ease(k)
  return look(towerOut(st, lerp(27, 24, e), -6, 13), towerMid(st, lerp(40, 48, e))), 72, 0.003 + 0.01 * sm(49.0, 49.4, t) * (1 - sm(50.2, 50.9, t))
end})
-- 35  The tower was glass: light pours out of it
D(35, 50.99, 52.55, {update = function(t, k, S)
  S._rays = sm(50.99, 51.25, t)
  local st = H.world(S, t)
  local a = lerp(-24, 22, S.ease(k))
  return look(towerOut(st, 44, lerp(26, 32, k), a), towerMid(st, 36)), 60, 0.002
end})
-- 36  And it was full of goldfish: push in, then the one fish with its face on the glass
D(36, 52.55, 54.28, {focus = function(t) return (t > 53.45) and 8 or 24 end, focusR = 10, far = 0.12, update = function(t, k, S)
  S._rays = 1 - sm(52.55, 53.3, t)
  local st = H.world(S, t)
  local f = S.act("StareFish")
  local fp = towerOut(st, K.GLASSR - 1.7, 30, 0)
  if f then f:PivotTo(CFrame.lookAt(fp, towerOut(st, 20, 30, 0)) * CFrame.Angles(0, 0, rad(3) * sin(t * 5))) end
  local z = eout((t - 53.42) / 0.2)
  local e = S.ease(clamp(k / 0.5, 0, 1))
  return look(towerOut(st, lerp(30, 22, e) - 8 * z, 30.3, lerp(5, 0.4, z)), fp:Lerp(towerMid(st, 30), 0.4 * (1 - z))), lerp(52, 26, z), 0.002 + 0.006 * sm(53.42, 53.5, t) * (1 - sm(53.6, 53.9, t))
end})
-- 37  A coin every morning, for sixty years: coin out, goldfish back, the sun wheeling over
local TOSS = {54.36, 55.12, 55.74, 56.22}
D(37, 54.28, 56.80, {init = function(S) fishScale(S, "Fish1", 0.7); fishScale(S, "Fish3", 0.7) end, update = function(t, k, S)
  S._rays = 0
  local st = H.world(S, t)
  Lg.ClockTime = 7.5 + ((t - 54.28) * 11.5) % 11
  local kg = kingIdle(S, t)
  local hand = st.CC * V3(0.9, 27.4, -25.5)
  local arm, got = 0, 0
  for i, ta in ipairs(TOSS) do
    local d = (i >= 3) and 0.32 or 0.45
    arm = math.max(arm, sm(ta - 0.06, ta + 0.08, t) * (1 - sm(ta + 0.12, ta + 0.3, t)))
    H.coin(S, "Coin" .. i, t, ta, d, hand, st.CC * V3(4, 6, -52), 5)
    local nm = (i % 2 == 1) and "Fish1" or "Fish3"
    local u = (t - (ta + d * 0.6)) / d
    if u > 0 and u < 1.6 then
      local f = S.act(nm)
      if f then
        local p
        if u < 1 then p = (st.CC * V3(3, 8, -48)):Lerp(hand + V3(0, 0.6, 0), u) + V3(0, 7 * 4 * u * (1 - u), 0)
        else local v = (u - 1) / 0.6; p = (hand + V3(0, 0.6, 0)):Lerp(st.CC * V3(-9, 27, -17), v) + V3(0, 3 * 4 * v * (1 - v), 0) end
        f:PivotTo(CF(p) * CFrame.Angles(t * 9, t * 5, 0))
        H.tag(S, (i % 2 == 1) and "Tag1" or "Tag3", p + V3(0, 1.6, 0), (u > 0.7) and 0.6 or 0, 0)
        if u > 0.85 then got = 1 end
      end
    end
  end
  if kg then M.over(kg, {rs = {rad(60 + 80 * arm), 0, rad(10)}, neck = {rad(got * -10), 0, 0}}); S.face(kg, got > 0 and "angry" or "neutral") end
  return look(st.CC * V3(9.5, 27.6, -39), st.CC * V3(0, 26.6, -24.4)), 50, 0.0015
end})
-- 38  Twenty-two thousand goldfish: the whole town sees the tank (the counter is added in finishing)
D(38, 56.80, 58.69, {init = function(S) S._ftScale = 3.0; S._ftWave = 56.9 end, update = function(t, k, S)
  S._rays = 0.35
  local st = H.world(S, t)
  town(S, t, "gasp", CASTLE)
  local e = S.ease(k)
  return look(V3(14035, 4.6, -13):Lerp(V3(14034.4, 4.7, -13.6), e), towerMid(st, lerp(20, 26, e)) + V3(-10, 0, 0)), lerp(40, 36, e), 0.002
end})
-- 39  The most common roll in the sea: Bea looks at her goldfish, then at the tower
D(39, 58.69, 60.37, {init = function(S) fishScale(S, "Fish1", 0.6) end, focus = function() return 4.5 end, focusR = 5, far = 0.2, update = function(t, k, S)
  local st = H.world(S, t); town(S, t, "shock", CASTLE)
  hide(S, {"Fish2", "Fish3"}); H.hideTags(S, {"Tag2", "Tag3"})
  local b = S.act("TownKidBea"); local hp = headOf(b)
  local fp = hp + V3(-0.2, -0.5, -1.5)
  local up = sm(59.45, 59.75, t)
  if b then M.over(b, {ls = {rad(84), 0, rad(26)}, rs = {rad(84), 0, rad(-26)}}); M.lookAt(b, fp:Lerp(CASTLE + V3(0, 40, 0), up), 0.9); S.face(b, up > 0.5 and "shock" or "neutral") end
  local f = S.act("Fish1"); if f then f:PivotTo(CF(fp) * CFrame.Angles(0, rad(90) + 0.2 * sin(t * 9), 0.2 * sin(t * 13))) end
  H.tag(S, "Tag1", fp + V3(0, 1.3, 0), 0.34, 0)
  local e = S.ease(k)
  return look(hp + V3(lerp(-4.8, -4.2, e), 0.3, -2.6), hp + V3(0, -0.4, -1.1)), 38, 0.0015
end})
-- 40  And he has to keep every one: the king in front of his tank
D(40, 60.37, 62.22, {update = function(t, k, S)
  local st = H.world(S, t)
  local kg = kingIdle(S, t, "shock")
  if kg then M.over(kg, {ls = {rad(20), 0, rad(-70)}, rs = {rad(20), 0, rad(70)}, neck = {0, rad(30) * sin(t * 3), 0}}) end
  local e = S.ease(k)
  return look(st.CC * V3(lerp(17, 15, e), lerp(41, 38, e), lerp(-44, -41, e)), st.CC * V3(-4, 26, -19)), 52, 0.002
end})
-- 41  That's why he takes ours
D(41, 62.22, 63.49, {focus = function() return 10 end, focusR = 8, far = 0.12, update = function(t, k, S)
  local st = H.world(S, t)
  local kg = S.act("King")
  local h = S.act("Hero"); local hp = headOf(h)
  if h then M.idle(h, t, 0.3); S.hface(h, "determined"); M.over(h, {rs = {rad(128), 0, rad(8)}, neck = {rad(14), 0, 0}}) end
  for i = 1, 5 do local p = S.act("Pet" .. i); if p then S.creatureWalk(p, t, 0.12, 4) end end
  local e = S.ease(k)
  return look(st.CC * V3(lerp(3.5, 2.5, e), 4.2, K.CAGEZ - lerp(10, 8.5, e)), hp + V3(0, 1.5, 0)), 52, 0.002
end})
-- 42  The king has never once been lucky
D(42, 63.49, 65.37, {update = function(t, k, S)
  local st = H.world(S, t)
  local kg = kingIdle(S, t, "shock")
  if kg then M.over(kg, {neck = {rad(-16), 0, 0}, waist = {rad(-8), 0, 0}, ls = {rad(8), 0, 0}, rs = {rad(8), 0, 0}}) end
  local e = S.ease(k)
  return look(st.CC * V3(lerp(22, 17, e), lerp(54, 47, e), lerp(-56, -48, e)), st.CC * V3(-3, 25, -20)), lerp(54, 46, e), 0.002
end})
-- 43  The whole town laughed
D(43, 65.37, 66.97, {focus = function() return 9 end, focusR = 9, far = 0.1, update = function(t, k, S)
  local st = H.world(S, t)
  town(S, t, "laugh", CASTLE)
  local x = lerp(14013, 14027, S.ease(k))
  return look(V3(x, 2.0, -24.5), V3(x + 4, 2.4, -16.5)), 46, 0.003
end})
-- 44  Then the turtle turned its giant head
D(44, 66.97, 69.02, {update = function(t, k, S)
  local st = H.world(S, t)
  local kg = kingIdle(S, t, "shock")
  local eye = H.turtleEye(st)
  if kg then M.lookAt(kg, eye, 0.8 * sm(67.6, 68.2, t)); M.over(kg, {waist = {rad(10) * sm(67.8, 68.4, t), 0, 0}}) end
  local e = S.ease(k)
  return look(st.CC * V3(lerp(3.4, 2.6, e), 25.3, lerp(-15.5, -17, e)), st.CC * V3(0, lerp(27, 31, e), -40)), 66, 0.003 + 0.008 * sm(67.2, 68.2, t) * (1 - sm(68.3, 68.9, t))
end})
-- 45  All that time, the turtle obeyed him: one enormous eye
D(45, 69.02, 70.93, {focus = function() return 16 end, focusR = 14, far = 0.08, update = function(t, k, S)
  local st = H.world(S, t)
  local kg = kingIdle(S, t, "shock"); local eye = H.turtleEye(st)
  if kg then M.lookAt(kg, eye, 0.9); M.over(kg, {waist = {rad(10), 0, 0}, ls = {rad(30), 0, rad(-20)}, rs = {rad(30), 0, rad(20)}}) end
  local e = S.ease(k)
  return look(st.CC * V3(lerp(3.2, 2.6, e), 26.9, lerp(-19, -19.8, e)), eye:Lerp(headOf(kg), 0.2)), 56, 0.002
end})
local function eyeCam(eye, kg)
  local kh = headOf(kg); local d = (kh - eye) * V3(1, 0, 1)
  d = d.Magnitude > 0.1 and d.Unit or V3(0, 0, -1)
  return eye + d * 4.6 + V3(0, 1.2, 0)
end

-- 46  It thought he'd rolled something bigger: from the eye, a tiny king and a tank of goldfish
D(46, 70.93, 72.57, {update = function(t, k, S)
  S._ftScale = 2
  local st = H.world(S, t)
  local kg = kingIdle(S, t, "shock"); local eye = H.turtleEye(st)
  if kg then M.lookAt(kg, eye, 0.9) end
  local e = S.ease(k)
  local from = eyeCam(eye, kg)
  return look(from, headOf(kg):Lerp(towerMid(st, 30), lerp(0.3, 0.2, e))), lerp(84, 74, e), 0.002
end})
-- 47  It looked at the goldfish
D(47, 72.57, 73.89, {update = function(t, k, S)
  S._ftScale = 2
  local st = H.world(S, t)
  local kg = kingIdle(S, t, "shock"); local eye = H.turtleEye(st)
  local w = eout(k * 3.4)
  local from = eyeCam(eye, kg)
  return look(from, headOf(kg):Lerp(towerMid(st, 30), w)), lerp(70, 54, w), 0.002
end})
-- 48  It looked at the king
D(48, 73.89, 74.98, {update = function(t, k, S)
  local st = H.world(S, t)
  local kg = kingIdle(S, t, "shock"); local eye = H.turtleEye(st)
  if kg then M.lookAt(kg, eye, 0.9); M.over(kg, {rs = {rad(150), 0, rad(18) * sin(t * 16)}, waist = {rad(6), 0, 0}}) end
  local w = eout(k * 3.4)
  local from = eyeCam(eye, kg)
  return look(from, towerMid(st, 30):Lerp(headOf(kg) + V3(0, -0.6, 0), w)), lerp(54, 40, w), 0.002
end})
return L
