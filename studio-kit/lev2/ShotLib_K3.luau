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
-- ReplicatedStorage.ShotLib_K3 (Claude, 12-08): shots 49-65 of "I ASKED THE KING WHAT HE ROLLED." (the sit, the waterfall, the catch, the last coin, the shadow)
local function towerMid(st, y) return st.CC * (K.TOWER + V3(0, y or 34, 0)) end
local function kingIdle(S, t, face) local kg = S.act("King"); if kg then M.idle(kg, t, 0.5); if face then S.face(kg, face) end end return kg end
local function heroUp(S, t, face) local h = S.act("Hero"); if h then M.idle(h, t, 0.3); S.hface(h, face or "grin2") end return h end
-- lightning: quick flashes of the whole picture
local function storm(S, t, x)
  H.light(S, "lev_day", "lev_storm", x)
  local f = 0
  for _, tf in ipairs({97.1, 99.3, 101.9, 103.7}) do local u = t - tf; if u > 0 and u < 0.28 then f = math.max(f, (u < 0.05 or (u > 0.12 and u < 0.17)) and 0.22 or 0.04) end end
  S.flashLevel = f * x
end
-- 49  Then it sat down (FX5: held still, then the hit)
D(49, 74.98, 76.12, {update = function(t, k, S)
  local st = H.world(S, t); town(S, t, t > B.hit and "flinch" or "gasp", CASTLE)
  local imp = sm(B.hit - 0.01, B.hit + 0.03, t) * math.exp(-math.max(0, t - B.hit) * 5)
  return look(KIDCAM, V3(13890, 30, -197)), 52, 0.0006 + 0.05 * imp
end})
-- 50  The castle tipped, and the glass split
D(50, 76.12, 78.25, {update = function(t, k, S)
  S._ftScale = 0
  local st = H.world(S, t)
  local kg = kingIdle(S, t, "shock"); if kg then M.over(kg, {ls = {rad(80), 0, rad(-50)}, rs = {rad(80), 0, rad(50)}, waist = {rad(12) * sin(t * 9), 0, 0}}) end
  local e = S.ease(k)
  local roll = rad(12) * sm(76.12, 77.0, t)
  return look(st.T * V3(lerp(-74, -68, e), lerp(74, 70, e), lerp(-98, -92, e)), towerMid(st, lerp(30, 24, e))) * CFrame.Angles(0, 0, roll), 60, 0.004 + 0.02 * math.exp(-(t - 76.12) * 2.5)
end})
-- 51  The goldfish rode a waterfall down to the bay (second share picture)
D(51, 78.25, 80.47, {update = function(t, k, S)
  S._ftScale = 0
  local st = H.world(S, t)
  local kg = kingIdle(S, t, "shock")
  local e = S.ease(k)
  return look(V3(13962, 24, -126):Lerp(V3(13958, 22, -130), e), V3(13918, lerp(20, 10, e), -197)), 62, 0.005
end})
-- 52  and the king slid down behind them
D(52, 80.47, 82.32, {focus = function() return 16 end, focusR = 14, far = 0.08, update = function(t, k, S)
  S._ftScale = 0
  local st = H.world(S, t)
  local kg = S.act("King"); if kg then M.over(kg, {ls = {rad(150), 0, rad(-30) + rad(20) * sin(t * 20)}, rs = {rad(150), 0, rad(30) - rad(20) * sin(t * 20)}, lh = {rad(40), 0, 0}, rh = {rad(-20), 0, 0}}); S.face(kg, "shock") end
  local kp = st.king and st.king.Position or V3(13920, 20, -196)
  local e = S.ease(k)
  local cp = kp + V3(lerp(13, 10, e), 4, lerp(12, 9, e))
  return look(V3(cp.X, math.max(cp.Y, -2), cp.Z), kp), 52, 0.006
end})
-- 53  Every cage popped open
D(53, 82.32, 83.82, {update = function(t, k, S)
  S._ftScale = 0
  local st = H.world(S, t)
  local h = heroUp(S, t, "grin2")
  local x = lerp(-19, 19, clamp((t - 82.36) / 1.1, 0, 1))
  return look(st.CC * V3(x * 0.8, 12, K.CAGEZ - 20), st.CC * V3(x, 11, K.CAGEZ)), 46, 0.004
end})
-- 54  My Leviathan slid free
D(54, 83.82, 85.15, {update = function(t, k, S)
  S._ftScale = 0
  local st = H.world(S, t)
  if t > 84.2 and once(S, "fr") then local e = S.act("FlopSplash"); if e then e.CFrame = CF(13934, -6.5, -170); e.Size = V3(18, 1, 18) end; S.emit("FlopSplash", 26) end
  local e = S.ease(k)
  return look(V3(13950, 26, -140):Lerp(V3(13948, 22, -143), e), V3(13934, -6, -171)), 56, 0.004
end})
-- 55  and caught my cage like a ball
D(55, 85.15, 86.95, {update = function(t, k, S)
  S._ftScale = 0
  local st = H.world(S, t)
  local h = heroUp(S, t, t < B.catch and "shocked" or "grin2")
  local c = st.cage3 and st.cage3.Position or H.catchPoint(st.T)
  local e = S.ease(k)
  local imp = sm(B.catch - 0.02, B.catch + 0.03, t) * (1 - sm(B.catch + 0.08, B.catch + 0.4, t))
  return look(V3(13944, 14, -96):Lerp(V3(13940, 17, -100), e), c + V3(0, 2, 0)), lerp(62, 50, sm(B.catch, B.hold, t)), 0.004 + 0.02 * imp
end})
-- 56  The goldfish swam free: an orange swirl heading out to sea
D(56, 86.95, 88.38, {update = function(t, k, S)
  S._ftScale = 0
  local st = H.world(S, t)
  local e = S.ease(k)
  return look(V3(14016, 46, -232):Lerp(V3(14018, 52, -238), e), V3(14004, -7, -272):Lerp(V3(14006, -7, -282), e)), 66, 0.002
end})
-- 57  The king came up with one on his crown
D(57, 88.38, 90.33, {focus = function() return 9 end, focusR = 6, far = 0.2, update = function(t, k, S)
  local st = H.world(S, t, {kingLook = V3(0.62, 0, 0.78)})
  local kg = S.act("King"); if kg then M.over(kg, {ls = {rad(30), 0, rad(-60) + rad(10) * sin(t * 6)}, rs = {rad(30), 0, rad(60) - rad(10) * sin(t * 6)}}); S.face(kg, "angry") end
  if once(S, "ks") then local e = S.act("FlopSplash"); if e then e.CFrame = CF(H.KW + V3(0, 0.5, 0)); e.Size = V3(5, 1, 5) end; S.emit("FlopSplash", 12) end
  local hp = headOf(kg)
  local e = S.ease(k)
  return look(H.KW + V3(lerp(6.4, 5.8, e), 2.0, lerp(8.2, 7.4, e)), V3(H.KW.X, hp.Y + 1.3, H.KW.Z)), 38, 0.002
end})
-- 58  I said, "Whatever comes up is yours."
D(58, 90.33, 92.42, {focus = function() return 40 end, focusR = 26, far = 0.06, update = function(t, k, S)
  local st = H.world(S, t, {kingLook = V3(0.4, 0, 0.9)})
  local kg = S.act("King"); if kg then S.face(kg, "angry") end
  local h = S.act("Hero"); local hp = headOf(h)
  if h then M.idle(h, t, 0.3); M.over(h, {neck = {rad(-22), 0, 0}, ls = {rad(20), 0, rad(-30)}, rs = {rad(20), 0, rad(30)}}); heroTalk(S, h, t) end
  local e = S.ease(k)
  local dir = (hp - H.KW); local flat = V3(dir.X, 0, dir.Z).Unit
  return look(hp - flat * lerp(26, 22, e) + V3(0, lerp(-17, -15, e), 0), hp + V3(0, -1, 0)), 44, 0.002
end})
-- 59  He was so angry, he threw one more coin (FX6: the shooting-star trail)
local function lastCoin(S, t)
  local c = S.act("LastCoin"); if not c then return H.COIN1 end
  local p0 = H.KW + V3(0.6, 3.2, 0)
  local tr = c:FindFirstChildOfClass("Trail")
  if tr and not S._trSet then S._trSet = true; tr.Lifetime = 0.7 * (S.SLOW or 5) end
  local pos = H.coin(S, "LastCoin", t, B.throw, B.plip - B.throw, p0, H.COIN1, 46)
  if tr then tr.Enabled = pos ~= nil end
  local sp = S.act("CoinSpark"); if sp and pos then sp.CFrame = CF(pos) end
  if pos and once(S, "spk") then S.rate("CoinSpark", 60) end
  if (not pos) and t > B.plip and once(S, "spk0") then S.rate("CoinSpark", 0) end
  return pos
end
D(59, 92.42, 94.92, {update = function(t, k, S)
  local st = H.world(S, t, {kingLook = (H.COIN1 - H.KW) * V3(1, 0, 1)})
  local kg = S.act("King")
  local wind = sm(92.9, 93.45, t) * (1 - sm(B.throw - 0.02, B.throw + 0.12, t)); local thr = sm(B.throw - 0.02, B.throw + 0.12, t)
  if kg then M.over(kg, {rs = {rad(60 + 110 * wind + 70 * thr), 0, rad(-20) * wind}, waist = {rad(14) * wind - rad(16) * thr, 0, 0}, ls = {rad(30), 0, rad(-40)}}); S.face(kg, "angry") end
  local pos = lastCoin(S, t)
  local e = sm(B.throw, B.throw + 0.25, t)
  local tgt = (H.KW + V3(0, 1.2, 0)):Lerp(pos or (H.KW + V3(0, 3, 0)), e)
  return look((H.KW + V3(9, 2.2, 5)):Lerp(H.KW + V3(7, 4, 12), e), tgt), lerp(46, 60, e), 0.003
end})
-- 60  The bay went quiet: one small ring, nobody moves
D(60, 94.92, 96.07, {update = function(t, k, S)
  local st = H.world(S, t, {kingLook = (H.COIN1 - H.KW) * V3(1, 0, 1)})
  lastCoin(S, t)
  H.ring(S, "LastRing", t, B.plip, H.COIN1 + V3(0, 0.3, 0), 10, 1.3)
  return look(H.KW + V3(-3, 14, 26), H.COIN1 + V3(0, 2, 0)), 60, 0.0004
end})
-- 61  Then the sea drained (FX6: the sky turns, the water rips back)
D(61, 96.07, 97.60, {update = function(t, k, S)
  storm(S, t, sm(96.07, 96.9, t))
  local st = H.world(S, t, {kingLook = V3(0, 0, -1)})
  local e = S.ease(k)
  town(S, t, "gasp", CASTLE)
  return look(V3(14022, 7, -13):Lerp(V3(14021, 8, -14), e), V3(13925, lerp(-4, -12, e), -150)), 66, 0.006 + 0.02 * sm(96.1, 96.5, t)
end})
-- 62  All of it
D(62, 97.60, 98.51, {update = function(t, k, S)
  storm(S, t, 1)
  local st = H.world(S, t, {kingLook = V3(0, 0, -1)})
  local e = S.ease(k)
  return look(V3(14040, 124, -84):Lerp(V3(14038, 132, -80), e), V3(13950, -20, -204)), 64, 0.003
end})
-- 63  Sixty years of goldfish: the king, small, looking up
D(63, 98.51, 100.28, {focus = function() return 9 end, focusR = 7, far = 0.18, update = function(t, k, S)
  storm(S, t, 1)
  local st = H.world(S, t, {kingLook = V3(0, 0, -1)})
  local kg = kingIdle(S, t)
  local grin = sm(99.6, 99.9, t)
  if kg then S.face(kg, grin > 0.5 and "smug" or "shock"); M.over(kg, {neck = {rad(18), 0, 0}}) end
  local hp = headOf(kg)
  local e = S.ease(k)
  return look(hp + V3(lerp(1.6, 0.9, e), -0.6, lerp(-12, -7, e)), hp + V3(0, 0.15, 0)), lerp(40, 32, e), 0.002
end})
-- the shadow: up out of the fog, then two lights
local function shadow(S, t)
  local m = S.act("Shadow"); if not m then return V3(H.SHADOW.X, 100, H.SHADOW.Z) end
  local up = eout((t - B.rise2 - 0.1) / 2.6)
  local y = lerp(-640, -70, up)
  m:PivotTo(CF(H.SHADOW.X, y, H.SHADOW.Z))
  local open = sm(102.1, 102.45, t)
  for _, p in ipairs(m:GetChildren()) do if p.Name == "Eye" then local mh = p:FindFirstChildOfClass("SpecialMesh"); if mh then mh.Scale = V3(1, 0.05 + 0.95 * open, 1) end; p.Transparency = (open > 0.02) and 0 or 1 end end
  return V3(H.SHADOW.X, y + 250, H.SHADOW.Z)
end
-- 64  And today, of all days, the king got lucky
D(64, 100.28, 103.64, {update = function(t, k, S)
  storm(S, t, 1)
  local st = H.world(S, t, {kingLook = V3(0, 0, -1)})
  local kg = kingIdle(S, t, "smug"); if kg then M.over(kg, {neck = {rad(24), 0, 0}, ls = {rad(150) * sm(102.4, 103, t), 0, rad(-20)}, rs = {rad(150) * sm(102.4, 103, t), 0, rad(20)}}) end
  heroUp(S, t, "shocked")
  local eye = shadow(S, t)
  local kp = st.king and st.king.Position or V3(H.KW.X, H.BED + 3, H.KW.Z)
  local e = S.ease(k)
  return look(kp + V3(lerp(5, 3.5, e), lerp(-0.6, -0.2, e), lerp(13, 10, e)), V3(H.SHADOW.X, lerp(10, 150, e), H.SHADOW.Z)), 72, 0.003 + 0.012 * sm(100.4, 101.5, t)
end})
-- 65  One of one
D(65, 103.64, 104.76, {update = function(t, k, S)
  storm(S, t, 1)
  local st = H.world(S, t, {kingLook = V3(0, 0, -1)})
  local kg = kingIdle(S, t, "smug"); if kg then M.over(kg, {neck = {rad(24), 0, 0}, ls = {rad(150), 0, rad(-20)}, rs = {rad(150), 0, rad(20)}}) end
  local h = heroUp(S, t, "shocked"); local hp = headOf(h)
  local eye = shadow(S, t)
  H.slam(S, "TagX", V3(H.SHADOW.X - 6, 360, H.SHADOW.Z + 190), t, 103.7, 0.72)
  H.tag(S, "TagO", hp + V3(0, 4.6, 0), 0.75, 0)
  local kp = st.king and st.king.Position or V3(H.KW.X, H.BED + 3, H.KW.Z)
  return look(kp + V3(9, 2.5, 25), V3(H.SHADOW.X - 16, 170, H.SHADOW.Z)), 70, 0.002
end})
return L
