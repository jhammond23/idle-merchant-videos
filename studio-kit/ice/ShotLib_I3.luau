-- ReplicatedStorage.ShotLib_I3 (Claude, 12-08): shots 33-52 of "THE ICE DRAGON KNELT TO ME." (the gate, the queen's terrace, the moon)
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("IceHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local K = H.K
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, hash = H.sm, H.lerp, H.hash
local function look(a, b) return CFrame.lookAt(a, b) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local ICE, ICEM = Color3.fromRGB(196, 232, 252), Enum.Material.Glacier
-- ===== the bank portcullis is hidden; ours (PBar/PRail) freezes and shatters =====
local function hideList(list, on) for _, d in ipairs(list) do if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then d.LocalTransparencyModifier = on and 1 or 0 end end end
local gateBank
local function bankGate()
  if gateBank then return gateBank end
  local gh = workspace.Bank.Worlds.CastleGate.Set["The twin gatehouse"]
  gateBank = {}
  for _, d in ipairs(gh:GetDescendants()) do
    local inP = false; local a = d.Parent
    while a and a ~= gh do if a.Name == "Portcullis" then inP = true end; a = a.Parent end
    if d.Name == "Portcullis" or inP then if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then gateBank[#gateBank + 1] = d end end
  end
  return gateBank
end
local function bars(S, frost, gone)
  for i = 1, 13 do local p = S.act("PBar" .. i); if p then
    local f = clamp((frost * 30 - (28 - (p:GetAttribute("B").Position.Y - 0)) * 0.0) , 0, 1)
    p.Color = Color3.fromRGB(52, 50, 54):Lerp(ICE, frost); p.Material = frost > 0.5 and Enum.Material.Glass or Enum.Material.Metal
    p.Transparency = gone and 1 or (frost > 0.5 and 0.15 or 0)
  end end
  for j = 1, 4 do local p = S.act("PRail" .. j); if p then p.Color = Color3.fromRGB(60, 56, 58):Lerp(ICE, frost); p.Material = frost > 0.5 and Enum.Material.Glass or Enum.Material.Metal; p.Transparency = gone and 1 or (frost > 0.5 and 0.15 or 0) end end
end
-- ===== castle freeze: every part of the CastleGate set turns to ice as a sweep climbs =====
local freezeList
local function castleParts()
  if freezeList then return freezeList end
  freezeList = {}
  local set = workspace.Bank.Worlds.CastleGate.Set
  for _, nm in ipairs({"The twin gatehouse", "West curtain wall", "East curtain wall", "West bailey wall", "East bailey wall", "North-west crosswall", "North-east crosswall", "Upper ward and the royal keep", "The lower bailey", "The oak drawbridge"}) do
    local f = set:FindFirstChild(nm)
    if f then for _, d in ipairs(f:GetDescendants()) do if d:IsA("BasePart") then freezeList[#freezeList + 1] = d end end end
  end
  return freezeList
end
local function freeze(level, sweepY)
  for _, d in ipairs(castleParts()) do
    local want = (level >= 1) or (level > 0 and d.Position.Y < sweepY)
    local key = want and 1 or 0
    if d:GetAttribute("Fz") ~= key then
      if d:GetAttribute("OC") == nil then d:SetAttribute("OC", d.Color); d:SetAttribute("OM", d.Material.Name) end
      d:SetAttribute("Fz", key)
      if want then
        local c = d:GetAttribute("OC"); local lum = (c.R + c.G + c.B) / 3
        d.Color = Color3.fromRGB(150, 200, 238):Lerp(Color3.fromRGB(236, 248, 255), clamp(lum * 1.3, 0, 1)); d.Material = ICEM
      else d.Color = d:GetAttribute("OC"); d.Material = Enum.Material[d:GetAttribute("OM")] end
    end
  end
end
-- ===== people =====
local function soldiersGate(S, t, mode)
  for i = 1, 8 do local m = S.act("Soldier" .. i); if m then M.idle(m, t, i * 0.6)
    if mode == "back" then local b = sm(66.7, 67.0, t); M.over(m, {waist = {rad(14) * b, 0, 0}, ls = {rad(90) * b, 0, rad(-20)}, rs = {rad(90) * b, 0, rad(20)}}); S.face(m, "shock")
    else M.lookAt(m, V3(7000, 44, 26), 1, 0.3); S.face(m, "angry") end end end
end
local function queenSit(S, t)
  local q = S.act("Queen"); if not q then return end
  q:PivotTo(CF(7000, 56.2 + 2.6, -42.4) * CFrame.Angles(0, rad(180), 0))
  M.idle(q, t, 0.4)
  S.sit(q)
  return q
end
local function heroTer(S, t, yaw)
  local h = S.act("Hero"); if not h then return end
  local hip = h:GetAttribute("Hip") or 3
  h:PivotTo(CF(H.HERO_TER + V3(0, hip, 0)) * CFrame.Angles(0, yaw or 0, 0))
  M.idle(h, t, 0.3)
  return h
end
local MOON0 = V3(6695, 414, -489)
local function moon(S, t)
  local m = S.act("Moon"); if not m then return MOON0 end
  local u = math.max(0, t - 95.05)
  local pos = MOON0 + V3(22 * u + 8 * u * u, -34 * u - 22 * u * u, 30 * u + 10 * u * u)
  local core = m:FindFirstChild("MoonCore")
  if core then local snow = t > 93.25; if (core.Material == Enum.Material.Snow) ~= snow then core.Material = snow and Enum.Material.Snow or Enum.Material.Neon; core.Color = snow and Color3.fromRGB(242, 246, 252) or Color3.fromRGB(188, 198, 216) end end
  local wob = (t > 93.2 and t < 95.05) and sin(t * 40) * 0.006 * sm(93.2, 93.4, t) or 0
  local spin = 0.12 * sm(91.9, 95.05, t) * (t - 91.9) + 0.9 * u * u + 0.6 * u
  m:PivotTo(CF(pos) * CFrame.Angles(-spin, wob, spin * 0.25))
  return pos
end
local function terraceCommon(S, t)
  S._M = M
  local head, fx = H.gate(S, t)
  for i = 1, 8 do local g = S.act("WallGuard" .. i); if g then M.idle(g, t, i * 0.5) end end
  return head, fx
end
-- ===================== THE GATE =====================
-- 33  58.33-60.83  Her captain shouted, "You're coming to the queen!" at the gate, pointing up at the hero
L[33] = {t0 = 58.33, t1 = 60.83, light = "sunset", need = {"IceDragon", "Captain", "PBar13"}, settle = 4,
init = function(S) prepAll(S); hideList(bankGate(), true); freeze(0) end,
update = function(t, k, S)
  local head = H.gate(S, t)
  local h = S.act("Hero"); if h and head then H.heroOn(S, h, head, 0); M.idle(h, t, 0.3); S.hface(h, "grin1") end
  bars(S, 0, false)
  soldiersGate(S, t)
  local c = S.act("Captain")
  if c then M.idle(c, t, 0.2); M.gesture(c, t, "point", 59.2, {holdAt = 0.45}); M.lookAt(c, head and head.Position or V3(7000, 44, 20), 1, 0.4); M.talkHelm(c, t, "Captain") end
  local e = S.ease(k)
  return look(V3(7015, 3.5, 2):Lerp(V3(7013, 3.2, 0), e), V3(7000, 8, -10)), 54, 0.002
end, focus = function() return 16 end, focusR = 8, far = 0.2}
-- 34  60.83-63.67  I said, "Better open the gate. We're coming." on the dragon's head above the moat
L[34] = {t0 = 60.83, t1 = 63.67, light = "sunset", need = {"IceDragon", "Hero"}, settle = 3,
init = function(S) prepAll(S); hideList(bankGate(), true); freeze(0) end,
update = function(t, k, S)
  local head = H.gate(S, t)
  local h = S.act("Hero"); local hp = V3(7000, 50, 22)
  if h and head then local cf = H.heroOn(S, h, head, 0); hp = cf.Position; M.idle(h, t, 0.3); S.hface(h, "grin2"); M.talk(h, t, "Hero", 1.0)
    local pt = sm(61.5, 61.8, t) * (1 - sm(62.4, 62.7, t)); M.over(h, {rs = {rad(90) * pt, 0, rad(10)}}) end
  bars(S, 0, false); soldiersGate(S, t)
  local e = S.ease(k)
  return look((hp + V3(-7, 1.2, -9)):Lerp(hp + V3(-6, 1.0, -7.5), e), hp + V3(0, 1.2, 0)), 46, 0.002
end, focus = function() return 9 end, focusR = 5, far = 0.12}
-- 35  63.67-65.87  "My dragon crossed the river in one step." from the moat: the body arcs over, a paw lands
L[35] = {t0 = 63.67, t1 = 65.87, light = "sunset", need = {"IceDragon", "IceSheet"}, settle = 3,
init = function(S) prepAll(S); hideList(bankGate(), true); freeze(0) end,
update = function(t, k, S)
  local head = H.gate(S, t)
  local h = S.act("Hero"); if h and head then H.heroOn(S, h, head, 0); M.idle(h, t, 0.3); S.hface(h, "grin2") end
  bars(S, 0, false); soldiersGate(S, t, "back")
  local ice = S.act("IceSheet")
  local land = V3(6994, -3.4, -12)
  if ice then local u = sm(65.15, 65.8, t); local r = 1 + 34 * u; ice.Size = V3(0.3, r, r); ice.CFrame = CF(land) * CFrame.Angles(0, 0, rad(90)); ice.Transparency = u > 0 and 0.25 or 1 end
  if t > 65.15 and once(S, "land") then local b = S.act("StepBurst"); if b then b.CFrame = CF(land + V3(0, 2, 0)); S.emit("StepBurst", 90) end
    local sp = S.act("Splash"); if sp then sp:PivotTo(CF(land)); for _, d in ipairs(sp:GetDescendants()) do if d:IsA("ParticleEmitter") then d:Emit(40) end end end end
  local e = S.ease(k)
  return look(V3(7040, -1, 10):Lerp(V3(7036, -0.5, 8), e), V3(7000, 14, -2)), 64, 0.003 + 0.014 * sm(65.15, 65.22, t) * (1 - sm(65.3, 65.7, t))
end, focus = function() return 40 end, focusR = 30, far = 0.05}
-- 36  65.87-67.50  "One frosty breath, and her" the breath hits the portcullis; it frosts over
L[36] = {t0 = 65.87, t1 = 67.50, light = "sunset", need = {"IceDragon", "Breath", "PBar13"}, settle = 3,
init = function(S) prepAll(S); hideList(bankGate(), true); freeze(0) end,
update = function(t, k, S)
  local head, fx = H.gate(S, t)
  local h = S.act("Hero"); if h and head then H.heroOn(S, h, head, 0); M.idle(h, t, 0.3); S.hface(h, "grin2") end
  local b = fx and fx.breath or 0
  local br = S.act("Breath"); if br and head then br.CFrame = CFrame.lookAt(K.mouth(head).Position, V3(7000, 12, -28)); local r = b > 0.2 and 160 or 0; S.rate("Breath", r); S.rate("BreathSpk", r * 0.6) end
  bars(S, sm(66.75, 67.35, t), false)
  local e = S.ease(k)
  return look(V3(7012, 18, 14):Lerp(V3(7011, 17, 11), e), V3(7000, 12, -24)), 58, 0.003
end, focus = function() return 30 end, focusR = 20, far = 0.08}
-- 37  67.50-69.38  "gate shattered like glass." from inside the passage: the ice gate bursts toward us
L[37] = {t0 = 67.50, t1 = 69.38, light = "sunset", need = {"IceDragon", "GateShards"}, settle = 3,
init = function(S) prepAll(S); hideList(bankGate(), true); freeze(0) end,
update = function(t, k, S)
  local head = H.gate(S, t)
  local h = S.act("Hero"); if h and head then H.heroOn(S, h, head, 0); M.idle(h, t, 0.3); S.hface(h, "grin2") end
  local gone = t > 67.78
  bars(S, 1, gone)
  local f = S.act("GateShards")
  if f then
    local u = t - 67.78
    for i, p in ipairs(f:GetChildren()) do
      local o = p:GetAttribute("Origin"); local d = p:GetAttribute("Dir"); local sp = p:GetAttribute("Spin")
      if u < 0 then p.Transparency = 1 else
        local start = V3(6988 + hash(i, 7) * 24, 1 + hash(i, 8) * 26, -28)
        local v = V3(d.X * 0.5, d.Y * 0.4 + 3, -math.abs(d.Z) * 1.4 - 10)
        p.CFrame = CF(start + v * u + V3(0, -22 * u * u, 0)) * CFrame.Angles(sp.X * u, sp.Y * u, sp.Z * u)
        p.Transparency = 0.15
      end
    end
  end
  if gone and once(S, "spk") then S.emit("GateSpk", 120) end
  local e = S.ease(k)
  return look(V3(7002, 6.5, -43):Lerp(V3(7001.5, 6.8, -42), e), V3(7000, 12, -26)), 64, 0.003 + 0.016 * sm(67.78, 67.84, t) * (1 - sm(67.9, 68.4, t))
end, focus = function() return 16 end, focusR = 12, far = 0.1}
-- ===================== THE TERRACE (dusk) =====================
local function terInit(S, frozen)
  prepAll(S); hideList(bankGate(), true); freeze(frozen and 1 or 0)
  game.Lighting.ExposureCompensation = 0.1
  local at = game.Lighting:FindFirstChildOfClass("Atmosphere"); if at then at.Density = 0.22; at.Haze = 1.0 end
  local f = S.act("Terrace"); if f then local fl = f:FindFirstChild("Floor"); if fl then fl.Color = frozen and Color3.fromRGB(200, 236, 255) or Color3.fromRGB(150, 150, 160); fl.Material = frozen and ICEM or Enum.Material.Slate end end
  if frozen then local fire = S.act("QFire"); if fire then for _, d in ipairs(fire:GetDescendants()) do if d:IsA("ParticleEmitter") then d.Enabled = false elseif d:IsA("PointLight") then d.Enabled = false end end end end
end
local function fireLight(S, on) local fire = S.act("QFire"); if fire then for _, d in ipairs(fire:GetDescendants()) do if d:IsA("PointLight") then d.Brightness = 2.2 * on end end end end
-- 38  69.38-71.48  "The queen didn't even stand up from her fire." wide: hero on the terrace, queen warming her hands
L[38] = {t0 = 69.38, t1 = 71.48, light = "sunset", need = {"Queen", "Hero", "QFire"}, settle = 4,
init = function(S) terInit(S, false) end,
update = function(t, k, S)
  local head = terraceCommon(S, t)
  local q = queenSit(S, t); if q then S.face(q, "deadpan"); M.over(q, {rs = {rad(55), rad(30), rad(30)}, neck = {rad(-8), rad(28), 0}}) end
  local h = heroTer(S, t, 0); if h then S.hface(h, "grin1") end
  local e = S.ease(k)
  return look(V3(7012, 64.5, -20):Lerp(V3(7011, 64, -21.5), e), V3(7000, 59.5, -37)), 56, 0.0015
end, focus = function() return 24 end, focusR = 14, far = 0.12}
-- 39  71.48-73.28  She said, "A snowball is only as rare
L[39] = {t0 = 71.48, t1 = 73.28, light = "sunset", need = {"Queen", "QFire"},
init = function(S) terInit(S, false) end,
update = function(t, k, S)
  terraceCommon(S, t)
  local q = queenSit(S, t); if q then S.face(q, "wise"); M.talk(q, t, "Queen", 1.0); M.lookAt(q, V3(7000, 61, -27), 1) end
  heroTer(S, t, 0)
  local e = S.ease(k)
  return look(V3(7003.5, 61.2, -34.5):Lerp(V3(7003, 61.1, -35.5), e), V3(7000, 61.0, -42)), 44, 0.0012
end, focus = function() return 8 end, focusR = 3, far = 0.35}
-- 40  73.28-75.08  as the kid who rolls it." reverse: over her shoulder, the hero with the dragon's head behind him
L[40] = {t0 = 73.28, t1 = 75.08, light = "sunset", need = {"Queen", "Hero", "IceDragon"},
init = function(S) terInit(S, false) end,
update = function(t, k, S)
  terraceCommon(S, t)
  local q = queenSit(S, t); if q then S.face(q, "wise"); M.talk(q, t, "Queen", 1.0) end
  local h = heroTer(S, t, 0); if h then S.hface(h, "grin1"); M.lookAt(h, V3(7000, 61, -42), 1) end
  local e = S.ease(k)
  return look(V3(7002.8, 62, -46.5):Lerp(V3(7002.5, 61.8, -45.5), e), V3(7000, 61, -27)), 50, 0.0012
end, focus = function() return 19 end, focusR = 8, far = 0.15}
-- 41  75.08-77.59  "The dragon is not the rare one. You are." she points at him
L[41] = {t0 = 75.08, t1 = 77.59, light = "sunset", need = {"Queen"},
init = function(S) terInit(S, false) end,
update = function(t, k, S)
  terraceCommon(S, t)
  local q = queenSit(S, t)
  if q then S.face(q, t > 76.8 and "smile" or "wise"); M.gesture(q, t, "point", 76.7, {holdAt = 0.45}); S.sit(q); M.talk(q, t, "Queen", 1.0); M.lookAt(q, V3(7000, 61, -27), 1) end
  heroTer(S, t, 0)
  local e = S.ease(k)
  return look(V3(7001.5, 61, -35):Lerp(V3(7001, 61, -37.6), e), V3(7000, 61, -42)), 42, 0.0012
end, focus = function() return 6 end, focusR = 3, far = 0.4}
local function digits(t, n)
  local s = ""
  for i = 1, n do s = s .. tostring(math.floor(hash(i, math.floor(t * 18)) * 10)) end
  return s
end
local function fmtZeros(z) local s = "1 IN 1" for i = 1, z do s = s .. ",000" end return s end
-- 42  77.59-80.46  "Then numbers started spinning over my head." a slot-machine tag spins above him
L[42] = {t0 = 77.59, t1 = 80.46, light = "sunset", need = {"Hero", "TagN"},
init = function(S) terInit(S, false) end,
update = function(t, k, S)
  terraceCommon(S, t); queenSit(S, t)
  local h = heroTer(S, t, 0)
  if h then S.hface(h, t > 79.4 and "grin2" or "grin1"); M.over(h, {neck = {rad(28), 0, 0}}) end
  local hp = H.HERO_TER + V3(0, 7.4 + 0.2 * sin(t * 3), 0)
  local txt = "1 IN " .. digits(t, 1) .. "," .. digits(t + 1, 3) .. "," .. digits(t + 2, 3) .. "," .. digits(t + 3, 3)
  local tg = S.act("TagN"); if tg then tg:SetAttribute("W", 9) end
  H.tag(S, "TagN", hp, sm(78.4, 78.6, t), 1 - sm(78.6, 78.9, t), t > 78.4 and txt or nil)
  local a = rad(lerp(35, 85, S.ease(k)))
  local cam = H.HERO_TER + V3(sin(a) * 8, 6.5, -cos(a) * 8)
  return look(cam, H.HERO_TER + V3(0, 5.8, 0)), 50, 0.0015
end, focus = function() return 10 end, focusR = 5, far = 0.2}
-- 43  80.46-83.23  "Zeros. More zeros. Too many to count." the number grows wider than the sky; he glows
L[43] = {t0 = 80.46, t1 = 83.23, light = "sunset", need = {"Hero", "TagN", "HeroGlow"},
init = function(S) terInit(S, false) end,
update = function(t, k, S)
  terraceCommon(S, t); queenSit(S, t)
  local h = heroTer(S, t, 0)
  if h then S.hface(h, "grin2"); M.over(h, {neck = {rad(22), 0, 0}}) end
  local z = 3 + math.floor(math.max(0, t - 80.4) * 3.6)
  local tg = S.act("TagN"); if tg then tg:SetAttribute("W", 9 + 2.3 * (z - 3)); tg:SetAttribute("Hh", 1.8) end
  H.tag(S, "TagN", H.HERO_TER + V3(0, 7.6, 0), 1, (t * 3.6) % 1 < 0.25 and 0.25 or 0, fmtZeros(z))
  local gl = S.act("HeroGlow"); if gl then gl.CFrame = CF(H.HERO_TER + V3(0, 3, 0)); local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 3 * sm(81.2, 82.8, t) end end
  local e = S.ease(k)
  return look(V3(7000.5, 58.6, -34):Lerp(V3(7000.4, 58.2, -36), e), H.HERO_TER + V3(0, 6.5, 0)), lerp(56, 64, e), 0.002
end, focus = function() return 9 end, focusR = 6, far = 0.15}
-- 44  83.23-84.80  "I lifted one hand, and her whole" frost bursts from his palm and races over the stone
L[44] = {t0 = 83.23, t1 = 84.80, light = "sunset", need = {"Hero", "HandFrost", "Queen"},
init = function(S) terInit(S, false) end,
update = function(t, k, S)
  terraceCommon(S, t)
  local q = queenSit(S, t); if q then S.face(q, t > 84.2 and "shock" or "wise") end
  local h = heroTer(S, t, 0)
  local lift = sm(83.35, 83.7, t)
  if h then S.hface(h, "grin2"); M.over(h, {rs = {rad(165) * lift, 0, rad(10)}}) end
  local hand = h and h:FindFirstChild("RightHand")
  local hf = S.act("HandFrost"); if hf and hand then hf.CFrame = hand.CFrame; if t > 83.7 and once(S, "hf") then S.rate("HandFrost", 120); S.emit("HandFrost", 60) end end
  local fl = S.act("FrostFloor"); if fl and t > 83.8 and once(S, "ff") then fl.Size = V3(30, 0.5, 24); S.rate("FrostFloor", 200) end
  local f = S.act("Terrace")
  if f then local u = sm(83.8, 84.7, t)
    for _, d in ipairs(f:GetChildren()) do if d:IsA("BasePart") and (d.Name == "Floor" or d.Name == "Merlon" or d.Name == "Parapet") then
      if d:GetAttribute("OC") == nil then d:SetAttribute("OC", d.Color) end
      d.Color = d:GetAttribute("OC"):Lerp(Color3.fromRGB(200, 236, 255), u); if u > 0.5 then d.Material = ICEM end end end end
  local e = S.ease(k)
  return look(V3(7006, 59, -31):Lerp(V3(7005.5, 59.2, -32), e), V3(7000, 60.5, -26)), 58, 0.002
end, focus = function() return 7 end, focusR = 6, far = 0.15}
-- 45  84.80-85.94  "castle froze." wide: the whole castle turns to ice from the moat up
L[45] = {t0 = 84.80, t1 = 85.94, light = "sunset", need = {"IceDragon", "Terrace"}, settle = 4,
init = function(S) prepAll(S); hideList(bankGate(), true); freeze(0); castleParts() end,
update = function(t, k, S)
  local head = H.gate(S, t)
  local sw = lerp(-6, 190, sm(84.85, 85.75, t) ^ 1.2)
  freeze(t > 85.8 and 1 or 0.5, sw)
  local e = S.ease(k)
  return look(V3(7034, 26, 96):Lerp(V3(7032, 27, 92), e), V3(7000, 40, -60)), 62, 0.002
end, focus = function() return 150 end, focusR = 100, far = 0}
-- 46  85.94-87.70  "Even her fire went out." frost climbs the brazier, the flames die in a puff
L[46] = {t0 = 85.94, t1 = 87.70, light = "sunset", need = {"QFire", "Queen"},
init = function(S) terInit(S, false); freeze(1)
  local f = S.act("Terrace"); if f then for _, d in ipairs(f:GetChildren()) do if d:IsA("BasePart") and (d.Name == "Floor" or d.Name == "Merlon" or d.Name == "Parapet") then d.Color = Color3.fromRGB(200, 236, 255); d.Material = ICEM end end end end,
update = function(t, k, S)
  terraceCommon(S, t)
  local q = queenSit(S, t); if q then S.face(q, "deadpan"); M.lookAt(q, V3(6993.5, 59.5, -38), 1) end
  local out = t > 86.6
  local fire = S.act("QFire")
  if fire then for _, d in ipairs(fire:GetDescendants()) do if d:IsA("ParticleEmitter") then d.Enabled = not out elseif d:IsA("PointLight") then d.Brightness = 2.2 * (1 - sm(86.5, 86.8, t)) end end end
  if out and once(S, "sm") then S.emit("FireSmoke", 10) end
  local f = S.act("Terrace")
  if f then local u = sm(86.0, 86.7, t) for _, d in ipairs(f:GetChildren()) do if d:IsA("BasePart") and (d.Name:sub(1, 7) == "Brazier" or d.Name == "Log") then
    if d:GetAttribute("OC") == nil then d:SetAttribute("OC", d.Color) end
    d.Color = d:GetAttribute("OC"):Lerp(Color3.fromRGB(200, 236, 255), u); if u > 0.5 then d.Material = ICEM end end end end
  local e = S.ease(k)
  return look(V3(6996.5, 61.8, -31.5):Lerp(V3(6996, 61.4, -32.5), e), V3(6994, 59.8, -38.5)), 50, 0.0012
end, focus = function() return 7 end, focusR = 4, far = 0.3}
local function terFrozen(S) terInit(S, true) end
-- 47  87.70-90.62  The queen smiled. "My snowball never landed."
L[47] = {t0 = 87.70, t1 = 90.62, light = "sunset", need = {"Queen"},
init = function(S) terFrozen(S) end,
update = function(t, k, S)
  terraceCommon(S, t)
  local q = queenSit(S, t); if q then S.face(q, t > 87.85 and "smile" or "deadpan"); M.talk(q, t, "Queen", 1.0); M.lookAt(q, V3(7000, 61, -27), 1) end
  heroTer(S, t, 0)
  local e = S.ease(k)
  return look(V3(7002.4, 61.0, -36):Lerp(V3(7001.6, 60.9, -37.8), e), V3(7000, 60.9, -42)), 40, 0.001
end, focus = function() return 5.5 end, focusR = 3, far = 0.4}
-- 48  90.62-91.89  "She pointed up at the moon." the camera follows her finger up to the moon
L[48] = {t0 = 90.62, t1 = 91.89, light = "sunset", need = {"Queen", "Moon"},
init = function(S) terFrozen(S) end,
update = function(t, k, S)
  terraceCommon(S, t)
  local mp = moon(S, t)
  local q = queenSit(S, t)
  if q then S.face(q, "smile"); local r = sm(90.7, 91.05, t); M.over(q, {rs = {rad(150) * r, rad(-30) * r, rad(-20) * r}}); M.lookAt(q, mp, 1) end
  local e = S.ease(clamp((t - 90.9) / 0.9, 0, 1))
  local from = V3(7004.5, 58.5, -31)
  local tgt = V3(7000, 61.5, -42):Lerp(mp, e)
  return look(from, tgt), lerp(52, 40, e), 0.0015
end, focus = function() return 12 end, focusR = 8, far = 0.1}
-- 49  91.89-95.03  "That is not the moon. That is my snowball." long lens: the moon turns; it is snow
L[49] = {t0 = 91.89, t1 = 95.03, light = "sunset", need = {"Moon"},
init = function(S) terFrozen(S) end,
update = function(t, k, S)
  terraceCommon(S, t)
  local mp = moon(S, t)
  local from = V3(7000, 62, -38)
  local tr = S.act("MoonTrail"); if tr and t > 93.3 then tr.CFrame = CF(mp + (from - mp).Unit * 120 + V3(0, -150, 0)); if once(S, "mt") then S.rate("MoonTrail", 30) end end
  local e = S.ease(k)
  return look(from, mp), lerp(26, 21, e), 0.0008 + 0.002 * sm(93.2, 93.3, t)
end, focus = function() return 1500 end, focusR = 900, far = 0}
-- 50  95.03-96.91  "And it started rolling down the sky." guards on the walls watch it roll toward them
L[50] = {t0 = 95.03, t1 = 96.91, light = "sunset", need = {"Moon", "WallGuard8"},
init = function(S) terFrozen(S)
  local wv = workspace.Bank.Worlds.CastleGate.Set:FindFirstChild("Moat banks and valley")
  local wd = wv and wv:FindFirstChild("Wren valley woodland")
  if wd then for _, al in ipairs(wd:GetChildren()) do
    if al:IsA("Model") and (al:GetPivot().Position - V3(7080, 6, 58)).Magnitude < 45 then hideList(al:GetDescendants(), true) end
  end end
end,
update = function(t, k, S)
  terraceCommon(S, t)
  local mp = moon(S, t)
  for i = 1, 8 do local g = S.act("WallGuard" .. i); if g then M.lookAt(g, mp, 1, 0.5); S.face(g, "shock"); local a = sm(95.3 + i * 0.05, 95.6 + i * 0.05, t); M.over(g, {waist = {rad(10) * a, 0, 0}}) end end
  local tr = S.act("MoonTrail"); if tr then tr.CFrame = CF(mp + V3(10, 90, 20)); if once(S, "mt") then S.rate("MoonTrail", 60) end end
  local e = S.ease(k)
  return look(V3(7082, 6, 62):Lerp(V3(7080, 7, 58), e), V3(6950, 196, -200)), 62, 0.002
end, focus = function() return 20 end, focusR = 15, far = 0.03}
-- 51  96.91-100.39  She said, "Whatever stands up at the bottom is mine." moonlight growing on her face
L[51] = {t0 = 96.91, t1 = 100.39, light = "sunset", need = {"Queen", "Moon"},
init = function(S) terFrozen(S) end,
update = function(t, k, S)
  terraceCommon(S, t)
  local mp = moon(S, t)
  local q = queenSit(S, t); if q then S.face(q, "smug"); M.talk(q, t, "Queen", 1.0); M.lookAt(q, V3(7000, 61, -27), 1) end
  heroTer(S, t, 0)
  local gl = S.act("HeroGlow"); if gl then gl.CFrame = CF(7000, 66, -36); local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Color = Color3.fromRGB(210, 225, 255); l.Brightness = 1.5 * sm(97, 100, t) end end
  local e = S.ease(k)
  return look(V3(6997, 59.4, -34):Lerp(V3(6997.6, 59.8, -36.5), e), V3(7000, 61.2, -42)), 46, 0.0012
end, focus = function() return 7 end, focusR = 4, far = 0.2}
-- 52  100.39-102.64  "My dragon stepped in front of me, and breathed in." it rears up between him and the moon
local FRONT = {V3(7000, 8, 96), V3(7000, 24, 64), V3(7000, 44, 36), V3(7000, 62, 12), V3(7000, 70, -10), V3(7003, 74, -30), V3(7002, 84, -46), V3(7000, 96, -56)}
local function frontPose(t)
  local x = sm(100.45, 101.3, t)
  local c = H.mix(H.REST, FRONT, x)
  local inh = sm(101.8, 102.6, t)
  c[8] = c[8] + V3(0, 2 * inh, 1.5 * inh)
  local hd = V3(0, -0.08, -1).Unit:Lerp(V3(0.35, 0.35, -0.87).Unit, x).Unit
  return c, {headDir = hd, dorsal = V3(0, 1, 0.2).Unit, jaw = 0.03 + 0.25 * inh}, {inhale = inh}
end
L[52] = {t0 = 100.39, t1 = 102.64, light = "sunset", need = {"IceDragon", "Hero", "Moon"},
init = function(S) terFrozen(S) end,
update = function(t, k, S)
  local head, fx = H.gate(S, t, nil, frontPose)
  local mp = moon(S, t)
  queenSit(S, t)
  local h = heroTer(S, t, 0); if h then S.hface(h, "grin1"); M.lookAt(h, V3(7000, 80, -50), 1) end
  local ih = S.act("Inhale"); if ih and head then ih.CFrame = CFrame.lookAt(K.mouth(head).Position + (head.LookVector * 30), K.mouth(head).Position); if t > 101.8 and once(S, "ih") then S.rate("Inhale", 160) end end
  local m = S.act("IceDragon")
  if m and not S._glows then S._glows = {} for _, d in ipairs(m:GetDescendants()) do if d.Name == "Glow" or d.Name == "Eye" then table.insert(S._glows, d) end end end
  local g = sm(101.8, 102.6, t)
  for _, d in ipairs(S._glows or {}) do d.Color = Color3.fromRGB(120, 228, 255):Lerp(Color3.fromRGB(230, 252, 255), g) end
  local e = S.ease(k)
  return look(V3(7016, 62, -21):Lerp(V3(7015.5, 62.5, -22), e), V3(6998, 82, -48)), 68, 0.002 + 0.008 * sm(100.9, 100.97, t) * (1 - sm(101.0, 101.3, t))
end, focus = function() return 20 end, focusR = 16, far = 0.05}
return L
