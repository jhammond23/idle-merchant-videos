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
-- ReplicatedStorage.ShotLib_K1 (Claude, 12-08): shots 1-22 of "I ASKED THE KING WHAT HE ROLLED." (the rule, the cage, the castle stands up, the noodle)
local JET = {caged = false, lev = levDown}
local function rear(t, T, st)
  local c = table.clone(H.REAR); c[18] = c[18] + V3(0, 1.2 * sin(t * 2), 0)
  return c, {headDir = (st.CC * V3(0, 9, -27) - c[18]).Unit, jaw = 0.55}
end
-- 1  frame 0: the gold cages on the castle wall, the Leviathan rearing up at them, the town watching
D(1, 0.00, 1.17, {update = function(t, k, S)
  local st = H.world(S, t, {caged = true, lev = rear})
  town(S, t, "gasp", CASTLE)
  local h = S.act("Hero"); if h then bored(h, t); S.hface(h, "overlooked") end
  local g = S.act("Glint"); if g then g.CFrame = st.CC * CF(K.CAGEX[1 + math.floor(t * 9) % 5], 12, K.CAGEZ - 3.4) end
  if once(S, "g" .. math.floor(t * 9)) then S.emit("Glint", 3) end
  local e = eout(k * 2.2)
  return look(V3(14035, 4.6, -13), V3(13893, lerp(30, 40, e), -184)), lerp(78, 44, e), 0.002 + 0.01 * (1 - e)
end})
-- 2  whatever your coin pulls out of the sea is yours: coins and creatures along the jetty, from above
D(2, 1.17, 2.91, {init = function(S) fishScale(S, "Fish1", 1); fishScale(S, "Fish3", 1) end, update = function(t, k, S)
  H.world(S, t, JET); town(S, t, "smile")
  local xs = {14021, 14025, 14029}
  for i = 1, 3 do
    local ta = 1.2 + (i - 1) * 0.28
    local hit = H.coin(S, "Coin" .. i, t, ta, 0.42, V3(xs[i], 3, -19.6), V3(xs[i], -7, -25.5), 3.5)
    H.ring(S, "Ring" .. i, t, ta + 0.42, V3(xs[i], -6.8, -25.5), 4)
    local p = leap(S, "Fish" .. i, t, ta + 0.5, 0.7, V3(xs[i], -8, -25.5), V3(xs[i] + 0.6, -5.5, -23.2), 3.6)
    if i == 2 then local tu = S.act("Fish2"); if tu and t > ta + 0.5 then tu:PivotTo(CF(xs[2], -8.6 + 2.2 * sm(ta + 0.5, ta + 0.8, t) + 0.2 * sin(t * 6), -24.6) * CFrame.Angles(0, rad(180), 0)); p = tu:GetPivot().Position + V3(0, 1, 0) end end
    H.tag(S, "Tag" .. i, (p or V3(xs[i], -6, -24)) + V3(0, 2.2, 0), sm(ta + 0.75, ta + 0.9, t), 0)
    local kid = S.act(({"TownKidFinn", "TownKidPip", "TownKidNell"})[i]); if kid then M.gesture(kid, t, "cheer", ta + 0.6, {holdAt = 0.5}); S.face(kid, "open") end
  end
  local e = S.ease(k)
  return look(V3(14031, 13, -39):Lerp(V3(14030, 11.5, -37), e), V3(14024.5, -1.5, -22)), 58, 0.002
end})
-- 3  Forever: Bea hugs her fish
D(3, 2.91, 4.38, {init = function(S) fishScale(S, "Fish1", 0.6) end, focus = function() return 5 end, focusR = 5, far = 0.2, update = function(t, k, S)
  H.world(S, t, JET); town(S, t, "smile")
  hide(S, {"Fish2", "Fish3"}); H.hideTags(S, {"Tag2", "Tag3"})
  local b = S.act("TownKidBea"); local hp = headOf(b)
  if b then M.over(b, {ls = {rad(66), 0, rad(38)}, rs = {rad(66), 0, rad(-38)}, neck = {rad(8) + rad(3) * sin(t * 5), 0, rad(8)}, waist = {0, rad(8) * sin(t * 4), 0}}); S.face(b, "laugh") end
  local f = S.act("Fish1"); local fp = hp + V3(0, -1.5, -0.9)
  if f then f:PivotTo(CF(fp) * CFrame.Angles(0, rad(90) + 0.3 * sin(t * 11), 0.25 * sin(t * 17))) end
  H.slam(S, "Tag1", hp + V3(0, 1.9, -1.6), t, 3.05, 0.4)
  local e = S.ease(k)
  return look(hp + V3(lerp(-4.4, -3.8, e), 0.2, -2.4), hp + V3(0, -0.5, -0.5)), 36, 0.0015
end})
-- 4  Unless it's rare: the sea serpent bursts up beside the duke's son
local function serp(S, t, y) local s = S.act("Serpent"); if s then s:PivotTo(CF(14022, y, -31) * CFrame.Angles(0, rad(180), 0)) end end
D(4, 4.38, 5.43, {update = function(t, k, S)
  H.world(S, t, JET); town(S, t, "gasp", V3(14022, 6, -31))
  hide(S, {"Fish1", "Fish2", "Fish3"}); H.hideTags(S, {"Tag1", "Tag2", "Tag3"})
  local up = eout((t - 4.4) / 0.4)
  serp(S, t, lerp(-30, -6, up) + 0.5 * sin(t * 5))
  if once(S, "sp") then local e = S.act("RiseSpray"); if e then e.CFrame = CF(14022, -6, -31); e.Size = V3(10, 1, 10) end; S.emit("RiseSpray", 16) end
  local p = S.act("Prince"); if p then M.over(p, {ls = {rad(58), 0, rad(46)}, rs = {rad(58), 0, rad(-46)}}); S.face(p, "smug") end
  H.slam(S, "TagS", V3(14022, 13.5, -31), t, 4.85, 1)
  local w = eout(k * 3.2)
  return look(V3(14005.5, 1.6, -17.5), V3(14014, 3, -19.4):Lerp(V3(14021.5, 5.5, -30.5), w)), 62, 0.003
end})
-- 5  Then it belongs to the king: a gold cage comes down over it, the castle far behind
D(5, 5.43, 6.72, {update = function(t, k, S)
  H.world(S, t, {lev = levDown, serp = true}); town(S, t, "shock", V3(14022, 6, -31))
  hide(S, {"Fish1", "Fish2", "Fish3"}); H.hideTags(S, {"Tag1", "Tag2", "Tag3"})
  serp(S, t, -6 + 0.4 * sin(t * 5))
  H.tag(S, "TagS", V3(14022, 13.5, -31), 1, 0)
  local u = (t - 5.5) / 0.28
  local y = (u < 1) and lerp(46, 0, clamp(u, 0, 1) ^ 2) or (1.5 * math.exp(-(u - 1) * 3) * math.abs(sin((u - 1) * 5)))
  local sc = S.act("SerpCage")
  if sc then local b = CF(14022, -9 + y, -31); sc.Base.CFrame = b; local d = sc:FindFirstChild("Door"); if d then d.CFrame = b * d:GetAttribute("Rel") end end
  if u >= 1 and once(S, "cl") then S.emit("RiseSpray", 30) end
  local p = S.act("Prince"); if p then S.face(p, u > 1 and "shock" or "smug") end
  local e = S.ease(k)
  local imp = sm(5.76, 5.8, t) * (1 - sm(5.85, 6.3, t))
  return look(V3(14041, 11.5, -6.5):Lerp(V3(14040, 11, -8), e), V3(14022, 8, -31)) * CFrame.Angles(0, 0, rad(11)), 62, 0.002 + 0.02 * imp
end})
-- 6  This morning, I rolled a Leviathan: it stands up behind me
local function rise(t)
  local x = clamp((t - 6.95) / 1.6, 0, 1); local e = 1 - (1 - x) ^ 2.2
  return lerp(-60, 90, e) + 3 * sin(x * math.pi) + 1.4 * sin(t * 1.35), x
end
local function jlev(roar) return function(t)
  local hy, x = rise(t)
  local c, o = H.jettyLev(hy, 1.8 * sin(t * 1.1))
  o.headDir = Vector3.yAxis:Lerp((V3(14010, 3, -17.5) - c[18]).Unit, sm(0.5, 1, x)).Unit
  o.jaw = 0.1 + 0.9 * (roar and (sm(9.25, 9.5, t) * (1 - sm(10.1, 10.5, t))) or 0)
  return c, o
end end
D(6, 6.72, 9.04, {update = function(t, k, S)
  local st = H.world(S, t, {lev = jlev(false)}); town(S, t, t > 7.3 and "gasp" or "smile", V3(13986, 60, -46))
  hide(S, {"Fish1", "Fish2", "Fish3", "Serpent"}); H.hideTags(S, {"Tag1", "Tag2", "Tag3", "TagS"})
  if t > 6.95 and once(S, "rs") then local e = S.act("RiseSpray"); if e then e.CFrame = CF(13981, -6, -55); e.Size = V3(24, 1, 24) end; S.rate("RiseSpray", 120) end
  if t > 8.5 and once(S, "rs2") then S.rate("RiseSpray", 12) end
  local h = S.act("Hero"); if h then M.idle(h, t, 0.3); S.hface(h, t > 7.6 and "grin2" or "shocked"); M.lookAt(h, V3(13986, 40, -46), 0.6) end
  local _, x = rise(t)
  local e = sm(7.0, 8.5, t)
  return look(V3(14015.6, -0.6, -16.9), V3(14010, 2.4, -17.5):Lerp(V3(13992, 62, -42), e)), lerp(62, 74, e), 0.002 + 0.02 * sm(6.95, 7.3, t) * (1 - sm(8.2, 9, t))
end})
-- 7  One in ten million: the tag slams on, it roars
D(7, 9.04, 10.58, {update = function(t, k, S)
  local st = H.world(S, t, {lev = jlev(true)}); town(S, t, "gasp", V3(13986, 60, -46))
  hide(S, {"Fish1", "Fish2", "Fish3", "Serpent"}); H.hideTags(S, {"Tag1", "Tag2", "Tag3", "TagS"})
  local hp = st.levHead and st.levHead.Position or V3(13986, 90, -46)
  H.slam(S, "TagL", hp + V3(0, 15, 0), t, 9.12, 0.42)
  local a = rad(lerp(48, 74, S.ease(k)))
  return look(hp + V3(cos(a) * 60, -8, sin(a) * 60), hp + V3(0, 4, 0)), 56, 0.002 + 0.012 * sm(9.25, 9.5, t) * (1 - sm(10.1, 10.5, t))
end})
-- 8  Then a number lit up over my own head (FX1 starts: light, flicker)
D(8, 10.58, 12.62, {focus = function() return 5 end, focusR = 6, far = 0.15, update = function(t, k, S)
  local st = H.world(S, t, {lev = jlev(false)})
  hide(S, {"Fish1", "Fish2", "Fish3", "Serpent"}); H.hideTags(S, {"Tag1", "Tag2", "Tag3", "TagS", "TagL"})
  local glow = sm(10.9, 12.5, t)
  for i, m in ipairs(humans(S)) do if m.Name ~= "Hero" and m.Name ~= "King" then M.idle(m, t, i * 0.77); M.lookAt(m, H.JETTY + V3(0, 5, 0), 0.8); M.over(m, {waist = {rad(-8) * glow, 0, 0}}); S.face(m, "shock") end end
  local h = S.act("Hero"); local hp = headOf(h)
  if h then M.idle(h, t, 0.3); S.hface(h, "shocked"); M.lookAt(h, hp + V3(0, 6, -1), 0.7 * glow) end
  local gl = S.act("HeroGlow"); if gl then gl.CFrame = CF(hp + V3(0, 2.5, 0)); local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 7 * glow * (0.8 + 0.2 * sin(t * 40)) end end
  local fl = (t > 11.5) and ((hash(math.floor(t * 24), 3) > 0.55) and 1 or 0) or 0
  H.tag(S, "TagO", hp + V3(0, 3.2, 0), fl * 0.32, 0)
  local e = S.ease(k)
  return look(V3(14008.4, 0.0, -21.4):Lerp(V3(14008.9, 0.5, -20.4), e), hp + V3(0, 0.6, 0)), 46, 0.002 + 0.006 * glow
end})
-- 9  One of one: the plaque slams in, a gold ring runs out over the water
D(9, 12.62, 13.88, {update = function(t, k, S)
  local st = H.world(S, t, {lev = jlev(false)})
  hide(S, {"Fish1", "Fish2", "Fish3", "Serpent"}); H.hideTags(S, {"Tag1", "Tag2", "Tag3", "TagS", "TagL"})
  local u = (t - 12.66) / 1.15
  town(S, t, u > 0.08 and "flinch" or "shock", H.JETTY + V3(0, 6, 0))
  local h = S.act("Hero"); local hp = headOf(h)
  if h then M.idle(h, t, 0.3); S.hface(h, "grin2"); M.over(h, {ls = {rad(20), 0, rad(-24)}, rs = {rad(20), 0, rad(24)}}) end
  H.slam(S, "TagO", hp + V3(0, 5.2, 0), t, 12.64, 1)
  local gl = S.act("HeroGlow"); if gl then gl.CFrame = CF(hp + V3(0, 2.5, 0)); local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 8 end end
  local sr = S.act("ShockRing")
  if sr and u > 0 and u < 1 then
    local r = 6 + 150 * (1 - (1 - u) ^ 2)
    sr:ScaleTo(r / 10); sr:PivotTo(CF(H.JETTY.X, -5.9, H.JETTY.Z - 3))
    for _, p in ipairs(sr:GetChildren()) do if p.Name == "Seg" then p.Transparency = 0.05 + 0.95 * u ^ 2.5 end end
  end
  local e = S.ease(k)
  return look(V3(14017, 33, 3):Lerp(V3(14018, 37, 6), e), V3(14010, 0, -25)), 62, 0.002 + 0.02 * sm(12.64, 12.7, t) * (1 - sm(12.8, 13.4, t))
end})
-- 10  Rarer than anything he owns: the king looks down from his balcony
D(10, 13.88, 15.72, {focus = function() return 7 end, focusR = 6, far = 0.15, update = function(t, k, S)
  local st = H.world(S, t, {lev = levDown})
  local kg = S.act("King")
  if kg then M.idle(kg, t, 0.5); M.over(kg, {waist = {rad(-16), 0, 0}, ls = {rad(46), 0, rad(-14)}, rs = {rad(46), 0, rad(14)}}); S.face(kg, "angry"); M.lookAt(kg, V3(14010, 4, -17.5), 0.7) end
  local e = S.ease(k)
  return look(st.CC * V3(lerp(3.6, 3.0, e), lerp(24.4, 24.8, e), lerp(-30.5, -29.6, e)), headOf(kg) + V3(0, -0.2, 0)) * CFrame.Angles(0, 0, rad(-9)), 46, 0.002
end})
-- 11  So he took me too: a gold cage drops over me
D(11, 15.72, 16.79, {update = function(t, k, S)
  local st = H.world(S, t, {lev = jlev(false)})
  hide(S, {"Fish1", "Fish2", "Fish3", "Serpent"}); H.hideTags(S, {"Tag1", "Tag2", "Tag3", "TagS", "TagL"})
  town(S, t, "shock", H.JETTY + V3(0, 3, 0))
  local h = S.act("Hero"); local hp = headOf(h)
  if h then bored(h, t); S.hface(h, "overlooked") end
  H.tag(S, "TagO", hp + V3(0, 5.2, 0), 0.8 * (1 - sm(15.74, 15.9, t)), 0)
  local imp = sm(16.0, 16.04, t) * (1 - sm(16.1, 16.5, t))
  local e = S.ease(k)
  return look(V3(14005.2, 4.6, -26):Lerp(V3(14005.8, 4.2, -25), e), V3(14010, 3, -17.6)), 56, 0.002 + 0.03 * imp
end})
-- 12  He put me in a gold cage on his castle wall: winched up, the bay falling away
D(12, 16.79, 19.14, {update = function(t, k, S)
  local st = H.world(S, t, {lev = levDown})
  local h = S.act("Hero"); if h then bored(h, t); S.hface(h, "overlooked") end
  local c = st.cage3 or st.CC
  local e = S.ease(k)
  return look(st.CC * V3(lerp(13, 11, e), lerp(18, 14, e), K.CAGEZ - lerp(14, 11, e)), c * V3(0, 4.4, 0)), 60, 0.003
end})
-- 13  between a phoenix and a unicorn: three cages, three plaques
D(13, 19.14, 20.98, {update = function(t, k, S)
  local st = H.world(S, t, {lev = levDown})
  local h = S.act("Hero")
  if h then M.idle(h, t, 0.3); M.over(h, {rs = {rad(128), 0, rad(-34)}, ls = {rad(52), 0, rad(44)}, neck = {rad(6), 0, rad(-12)}}); S.hface(h, "overlooked") end
  for i = 1, 5 do local p = S.act("Pet" .. i); if p then S.creatureWalk(p, t, 0.12, 3) end end
  local x = lerp(-10, 10, S.ease(clamp((k - 0.12) / 0.8, 0, 1)))
  H.slam(S, "TagP2", st.CC * V3(K.CAGEX[2], 5.0, K.CAGEZ - 3.4), t, 19.2, 1)
  H.slam(S, "TagH", st.CC * V3(0, 5.0, K.CAGEZ - 3.4), t, 19.85, 1)
  H.slam(S, "TagP4", st.CC * V3(K.CAGEX[4], 5.0, K.CAGEZ - 3.4), t, 20.35, 1)
  return look(st.CC * V3(x * 0.9, 10, K.CAGEZ - 21.5), st.CC * V3(x, 10.4, K.CAGEZ)), 40, 0.002
end})
-- 14  My Leviathan wrapped around the whole (castle): the coil from the air
D(14, 20.98, 22.42, {update = function(t, k, S)
  local st = H.world(S, t)
  local a = rad(lerp(52, 78, S.ease(k)))
  local c = st.T * V3(0, 62, 0)
  return look(c + V3(cos(a) * 150, 46, sin(a) * 150), c + V3(0, 6, 0)), 60, 0.002
end})
-- 15  and pulled: the coils tighten, the king wobbles
D(15, 22.42, 23.88, {update = function(t, k, S)
  local st = H.world(S, t)
  local kg = S.act("King"); if kg then M.over(kg, {ls = {rad(70), 0, rad(-60)}, rs = {rad(70), 0, rad(60)}}); S.face(kg, "shock") end
  local h = S.act("Hero"); if h then S.hface(h, "grin1") end
  local e = S.ease(k)
  return look(st.T * V3(lerp(-50, -46, e), 47, lerp(-74, -70, e)), st.CC * V3(2, 18, -22)), 62, 0.014
end})
-- 16  Then the castle stood up (FX2)
D(16, 23.88, 25.31, {update = function(t, k, S)
  local st = H.world(S, t); town(S, t, "gasp", CASTLE)
  local e = S.ease(k)
  return look(KIDCAM, V3(13888, lerp(26, 46, e), -196)), lerp(50, 56, e), 0.006 + 0.02 * sm(23.9, 24.3, t)
end})
-- 17  It was sitting on an Island (Turtle): the leg, then the head
D(17, 25.31, 26.43, {update = function(t, k, S)
  local st = H.world(S, t)
  if t > 25.95 and once(S, "st") then local e = S.act("FlopSplash"); if e then e.CFrame = CF(st.T * V3(-35, 12, -44)); e.Size = V3(26, 1, 26) end; S.emit("FlopSplash", 50) end
  local e = S.ease(k)
  local imp = sm(25.95, 26.0, t) * (1 - sm(26.05, 26.4, t))
  return look(st.T * V3(lerp(-52, -46, e), 7, lerp(-112, -106, e)), st.T * V3(-10, lerp(30, 38, e), -52)), 74, 0.004 + 0.03 * imp
end})
-- 18  Turtle: the wave reaches the quay
D(18, 26.43, 27.11, {update = function(t, k, S)
  local st = H.world(S, t)
  town(S, t, t > 26.9 and "flinch" or "gasp", CASTLE)
  local e = S.ease(k)
  return look(V3(14046, 15, -4):Lerp(V3(14045, 14, -5), e), V3(14024, -1, -36)), 62, 0.004 + 0.03 * sm(26.93, 26.98, t)
end})
-- 19  One in a billion: pull back, the Leviathan is a ribbon on it
D(19, 27.11, 28.42, {update = function(t, k, S)
  local st = H.world(S, t)
  H.slam(S, "TagT", st.T * V3(0, 174, 0), t, 27.16, 0.7)
  local e = eout(k * 1.3)
  return look(V3(13972, 26, -128):Lerp(V3(14024, 14, -52), e), st.T * V3(0, lerp(70, 82, e), 0)), lerp(60, 66, e), 0.003
end})
-- 20  My Leviathan slid off: its grip goes (slow motion)
D(20, 28.42, 29.58, {update = function(t, k, S)
  local st = H.world(S, t)
  local hd = st.levHead or CF(st.T * V3(-6, 95, -50))
  local e = S.ease(k)
  return look(hd.Position + hd.RightVector * lerp(52, 46, e) + hd.LookVector * 20 + V3(0, 7, 0), hd.Position + hd.LookVector * 12), 44, 0.003
end})
-- 21  like a noodle off a spoon: side-on, the whole slide (smears and the snap are added in finishing)
D(21, 29.58, 30.46, {update = function(t, k, S)
  local st = H.world(S, t)
  if t > B.flop - 0.04 and once(S, "fl") then local e = S.act("FlopSplash"); if e then e.CFrame = CF(13968, -6, -160); e.Size = V3(60, 1, 50) end; S.emit("FlopSplash", 120) end
  local e = S.ease(k)
  return look(V3(14044, 15, -106):Lerp(V3(14042, 12, -108), e), V3(13930, lerp(34, 12, e), -176)), 62, 0.003 + 0.03 * sm(B.flop - 0.02, B.flop + 0.03, t)
end})
-- 22  (splash) I watch from my cage
D(22, 30.46, 31.27, {focus = function() return 3.6 end, focusR = 4, far = 0.2, update = function(t, k, S)
  local st = H.world(S, t)
  local h = S.act("Hero"); local hp = headOf(h)
  if h then bored(h, t); S.hface(h, "overlooked"); M.lookAt(h, V3(13968, -6, -150), 0.25) end
  local c = st.cage3 or st.CC
  return look(c * V3(-0.7, 4.5, -2.6), hp + V3(0, 0, 0)), 40, 0.002
end})
return L
