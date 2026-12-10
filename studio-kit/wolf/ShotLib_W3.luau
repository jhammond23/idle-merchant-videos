-- ReplicatedStorage.ShotLib_W3 (Claude, 12-08): shots 31-51 of "THE TITAN WOLF KNELT TO ME." (market, gate, throne room, Dragon Cliff at dusk)
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("WolfHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, eout, hash = H.sm, H.lerp, H.eout, H.hash
local X0 = H.X0
local THRONE = V3(6000, 0, -33)
local CHAINED = {}
for side = -1, 1, 2 do for row = 1, 2 do for i = 1, 7 do table.insert(CHAINED, {6000 + side * (10 + (row - 1) * 6.5), -12 + i * 6.4, side}) end end end
local function look(a, b) return CFrame.lookAt(a, b) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function idleAll(S, t) for i, m in ipairs(humans(S)) do M.idle(m, t, i * 0.77) end end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local function rideHero(S, w)
  local hero = S.act("Hero"); if not (hero and w) then return end
  local c = H.crown(w)
  local hip = hero:GetAttribute("Hip") or 3
  hero:PivotTo(CF(c.Position + V3(0, hip - 1.2, 0)) * CFrame.Angles(0, math.atan2(-c.LookVector.X, -c.LookVector.Z), 0))
  M.over(hero, {lh = {rad(80), 0, rad(-12)}, rh = {rad(80), 0, rad(12)}, lk = {rad(-70), 0, 0}, rk = {rad(-70), 0, 0}, ls = {rad(30), 0, rad(-25)}, rs = {rad(30), 0, rad(25)}})
  return hero
end
local function sitWolf(S, w, t, ph)
  if not w then return end
  M.quadIdle(S, w, t + (ph or 0), {neck = 8})
  S.cj(w, "HindL", CFrame.Angles(rad(55), 0, 0)); S.cj(w, "HindR", CFrame.Angles(rad(55), 0, 0))
  S.cj(w, "HindLKnee", CFrame.Angles(rad(-100), 0, 0)); S.cj(w, "HindRKnee", CFrame.Angles(rad(-100), 0, 0))
  S.cj(w, "Body", CF(0, -0.12, 0) * CFrame.Angles(rad(22), 0, 0))
end
local function lieWolf(S, w, t, ph)
  if not w then return end
  M.quadIdle(S, w, t + (ph or 0), {neck = -12})
  for _, n in ipairs({"FrontL", "FrontR"}) do S.cj(w, n, CFrame.Angles(rad(-70), 0, 0)); S.cj(w, n .. "Knee", CFrame.Angles(rad(80), 0, 0)) end
  for _, n in ipairs({"HindL", "HindR"}) do S.cj(w, n, CFrame.Angles(rad(70), 0, 0)); S.cj(w, n .. "Knee", CFrame.Angles(rad(-110), 0, 0)) end
  S.cj(w, "Body", CF(0, -0.55, 0))
end
local function howlWolf(S, w, t, a, ph)
  if not w then return end
  sitWolf(S, w, t, ph)
  S.cj(w, "Neck", CFrame.Angles(rad(34) * a, 0, 0)); S.cj(w, "Head", CFrame.Angles(rad(10) * a, 0, 0))
  S.cj(w, "Jaw", CFrame.Angles(rad(26) * a * (0.75 + 0.25 * sin(t * 11 + (ph or 0))), 0, 0))
end
local function kingSit(S, t)
  local k = S.act("King"); if not k then return end
  S.sit(k)
  return k
end
-- the titan lies along the outside of the end wall, facing -X, so its right eye fills the open doorway (door at z 45-48.5)
local EYE_AT = V3(6000, 8.6, 54.5)
local function doorEye(S)
  local w = S.act("Titan"); if not w then return nil, EYE_AT end
  if S._noTitan then w:PivotTo(CF(6000, -600, 400)); return w, EYE_AT end
  local rel = S._eyeRel
  if not rel then rel = w:GetPivot():PointToObjectSpace(H.eyePos(w, 1)); S._eyeRel = rel end
  local rot = CFrame.Angles(0, rad(90), 0)
  w:PivotTo(CF(EYE_AT - rot:VectorToWorldSpace(rel)) * rot)
  return w, EYE_AT
end
local DOORS = {["Carved heralds' entrance"] = {"Bronze-bound oak door", "Heavy entry strap"}, ["Westleaf relief and the small wicket door"] = true, ["Vaulted stone envelope"] = {"Continuous end wall and gable"}}
local function openDoors()
  local W = workspace.Bank.Worlds:FindFirstChild("ThroneRoom"); if not W or W:GetAttribute("DoorsOpen") then return end
  W:SetAttribute("DoorsOpen", true)
  for _, d in ipairs(W:GetDescendants()) do
    if d:IsA("BasePart") then
      local rule = DOORS[d.Parent.Name]
      local hit = rule == true or (type(rule) == "table" and table.find(rule, d.Name) ~= nil)
      if hit and d.Position.Z > 40 then d.Transparency = 1; d.CastShadow = false end
    end
  end
end
local function wolvesState(S, t, mode, u)
  -- mode: "lie" (chained, resting), "howl", "cross" (u = 0..1 progress), "behind"
  doorEye(S)
  for i, c in ipairs(CHAINED) do
    local w = S.act("CW" .. i)
    if w then
      local base = w:GetAttribute("Base")
      if mode == "lie" then w:PivotTo(base); lieWolf(S, w, t, i)
      elseif mode == "howl" then w:PivotTo(base); howlWolf(S, w, t, u, i)
      else
        -- crossing to sit in rows behind me (I stand at z 40 facing the throne, so "behind me" is toward the doors)
        local row = (i - 1) % 4; local col = math.floor((i - 1) / 4)
        local dest = V3(6000 + (col - 3) * 6.0, base.Y, 25.5 + row * 4.6 + (col % 2) * 1.5)
        local d0 = base.Position
        local uu = clamp((u - (i % 7) * 0.035) / 0.75, 0, 1)
        local p = d0:Lerp(dest, eout(uu))
        local dir = (dest - d0); dir = V3(dir.X, 0, dir.Z)
        if uu < 1 and dir.Magnitude > 0.1 then
          w:PivotTo(CFrame.lookAt(p, p + dir.Unit))
          M.quad(S, w, (p - d0).Magnitude, 18, {gallop = true, stride = 5, size = 0.95})
        else
          w:PivotTo(CF(p) * CFrame.Angles(0, rad(180), 0)); sitWolf(S, w, t, i)
        end
      end
    end
  end
end
local function throneLight(S, close, keep)
  H.light(S, close and "wolf_throne" or "wolf_hall")
  openDoors()
  local W = workspace.Bank.Worlds:FindFirstChild("ThroneRoom"); if not W then return end
  for _, d in ipairs(W:GetDescendants()) do
    if d:IsA("Light") then
      local p = d.Parent; local pos = (p:IsA("BasePart") and p.Position) or (p:IsA("Attachment") and p.WorldPosition)
      if pos then
        if not d:GetAttribute("B0") then d:SetAttribute("B0", d.Brightness) end
        local near = (pos - (THRONE + V3(0, 6, 0))).Magnitude < 34
        d.Brightness = d:GetAttribute("B0") * ((close and near) and 0.12 or 1)
        -- optional light cull (shot 39): lights outside keep = {center, radius} are switched off so the renderer's light budget cannot flip mid-shot
        if d:GetAttribute("En0") == nil then d:SetAttribute("En0", d.Enabled) end
        d.Enabled = d:GetAttribute("En0") and not (keep and (pos - keep[1]).Magnitude > keep[2])
      end
    end
  end
end
local function chainsVisible(S, on)
  for i = 1, #CHAINED do local ch = S.act("Ch" .. i); if ch then for _, p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.Transparency = on and 0 or 1 end end end end
end

-- ===================== 31  61.70-64.00  "Every dog on Market Street ran behind us." bird's-eye =====================
L[31] = {t0 = 61.70, t1 = 64.00, light = "golden", need = {"Titan", "Dog12"}, settle = 6,
init = function(S) H.light(S, "wolf_day"); prepAll(S) end,
update = function(t, k, S)
  local w = S.act("Titan")
  local u = clamp((t - 61.7) / 2.3, 0, 1)
  local x = lerp(4930, 4990, u)
  if w then w:PivotTo(CF(x, 0, 14) * CFrame.Angles(0, rad(-90), 0)); M.quad(S, w, x - 4930, 26, {gallop = false, stride = 42, A = 24, size = 24}) end
  rideHero(S, w)
  for i = 1, 12 do
    local d = S.act("Dog" .. i)
    if d then
      local lag = d:GetAttribute("Lag"); local lane = d:GetAttribute("Lane")
      local dx = x - 60 - lag + 8 * sin(t * 2 + i)
      d:PivotTo(CF(dx, 0.2 + math.abs(sin(t * 12 + i)) * 0.6, 14 + lane * 3.4) * CFrame.Angles(0, rad(-90), 0))
      M.quad(S, d, dx, 18, {gallop = true, stride = 2.5, size = 0.35})
    end
  end
  local e = S.ease(k)
  return look(V3(x - 150, 64, -58), V3(x - 36, 16, 14)), 60, 0.003
end, focus = function() return 170 end, focusR = 80, far = 0.05}

-- ===================== 32  64.00-66.20  "My Titan Wolf pushed the castle gate open with its nose" =====================
local function portcullis()
  local w = workspace.Bank.Worlds.CastleGate.Set["The twin gatehouse"]
  return w:FindFirstChild("Portcullis", true)
end
local GATEPOSE = {pitch = -16, neck = -44, head = 14, fl = 0.75, crouch = 34, tail = 8}
L[32] = {t0 = 64.00, t1 = 66.20, light = "golden", need = {"Titan", "GateGuard1"}, settle = 6,
init = function(S) H.light(S, "wolf_day"); prepAll(S); local p = portcullis(); if p and not p:GetAttribute("P0") then p:SetAttribute("P0", p:GetPivot()) end end,
update = function(t, k, S)
  idleAll(S, t)
  local w = S.act("Titan")
  local push = sm(64.5, 65.6, t)
  if w then w:PivotTo(CF(7000, 0, 120 - 10 * push)); H.titanPose(S, w, GATEPOSE) end
  rideHero(S, w)
  local p = portcullis(); if p then p:PivotTo(p:GetAttribute("P0") + V3(0, 24 * push, 0)) end
  if t > 64.6 and once(S, "gdust") then S.emit("GateDust", 40) end
  for i = 1, 2 do local g = S.act("GateGuard" .. i); if g then
    local b = g:GetAttribute("B0"); if not b then b = g:GetPivot(); g:SetAttribute("B0", b) end
    local run = sm(64.9, 65.4, t); g:PivotTo(b * CF((i == 1 and 1 or -1) * 9 * run, 0, -6 * run)); S.face(g, "shock")
    M.over(g, {ls = {rad(150) * run, 0, 0}, rs = {rad(150) * run, 0, 0}}) end end
  local shake = 0.003 + 0.03 * sm(64.5, 64.7, t) * (1 - sm(64.8, 65.3, t))
  return look(V3(7000, 22, -78), V3(7000, 28, -20)), 60, shake
end, focus = function() return 50 end, focusR = 30, far = 0.2}

-- ===================== 33  66.20-67.60  "and looked inside." the eye fills the gateway =====================
L[33] = {t0 = 66.20, t1 = 67.60, light = "golden", need = {"Titan"}, settle = 6,
init = function(S) H.light(S, "wolf_day"); local p = portcullis(); if p then if not p:GetAttribute("P0") then p:SetAttribute("P0", p:GetPivot()) end; p:PivotTo(p:GetAttribute("P0") + V3(0, 24, 0)) end end,
update = function(t, k, S)
  local w = S.act("Titan")
  local eye = V3(7000, 14, -26)
  if w then
    local rel = S._gateRel; if not rel then rel = w:GetPivot():PointToObjectSpace(H.eyePos(w, 1)); S._gateRel = rel end
    local rot = CFrame.Angles(0, rad(90), 0)
    w:PivotTo(CF(eye + V3(0, 26 * (1 - eout(k * 2.2)), 0) - rot:VectorToWorldSpace(rel)) * rot)
    H.blink(w, sm(67.0, 67.06, t) * (1 - sm(67.1, 67.2, t)))
  end
  local e = S.ease(k)
  return look(V3(7000, 9, -66):Lerp(V3(7000, 10, -54), e), V3(7000, 13, -26)), lerp(50, 44, e), 0.002
end, focus = function() return 60 end, focusR = 30, far = 0.2}

-- ===================== 34  67.60-71.00  "The king sat on his throne with ninety-nine chained wolves." =====================
L[34] = {t0 = 67.60, t1 = 71.00, light = "golden", need = {"King", "CW28", "Ch28"}, settle = 6,
init = function(S) S._noTitan = true; throneLight(S, false); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); kingSit(S, t)
  local kg = S.act("King"); if kg then S.face(kg, "smug") end
  wolvesState(S, t, "lie")
  local e = eout(k)
  local cam = V3(6000, 4.6, 32):Lerp(V3(6000, 6.4, 4), e)
  return look(cam, V3(6000, 7.4, -31.5)), lerp(70, 58, e), 0.002
end, focus = function() return 40 end, focusR = 30, far = 0.1}

-- ===================== 35  71.00-72.80  "He looked up at my Titan Wolf and said," OTS behind the throne to the door =====================
L[35] = {t0 = 71.00, t1 = 72.80, light = "golden", need = {"King", "Titan"}, settle = 6,
init = function(S) throneLight(S, false); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); local kg = kingSit(S, t)
  local w, eye = doorEye(S)
  if w then H.blink(w, sm(72.0, 72.06, t) * (1 - sm(72.1, 72.2, t))) end
  if kg then M.lookAt(kg, eye, 1); S.face(kg, "neutral") end
  wolvesState(S, t, "lie")
  local e = S.ease(k)
  return look(V3(6002.5, 9.5, -26):Lerp(V3(6001, 8.8, -8), e), eye + V3(0, -0.6, 0)), lerp(62, 54, e), 0.002
end, focus = function() return 80 end, focusR = 40, far = 0.1}

-- ===================== 36  72.80-74.15  "One hundred." low on the king =====================
L[36] = {t0 = 72.80, t1 = 74.15, light = "golden", need = {"King"}, settle = 6,
init = function(S) S._noTitan = true; throneLight(S, true); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); local kg = kingSit(S, t)
  if kg then M.lookAt(kg, V3(6000, 20, 60), 1); S.face(kg, "smug"); M.talk(kg, t, "King", 1.1) end
  wolvesState(S, t, "lie")
  local hp = kg and kg.Head.Position or V3(6000, 8, -33)
  local e = S.ease(k)
  return look((hp + V3(-2.2, -2.6, 6.5)):Lerp(hp + V3(-1.8, -2.2, 5.2), e), hp + V3(0, 0.4, 0)), 48, 0.002
end, focus = function() return 6 end, focusR = 3, far = 0.4}

-- ===================== 37  74.15-77.70  "Then he frowned. 'Titan Wolves don't kneel to kids. So what are you?'" Dutch =====================
L[37] = {t0 = 74.15, t1 = 77.70, light = "golden", need = {"King"}, settle = 6,
init = function(S) S._noTitan = true; throneLight(S, true); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); local kg = kingSit(S, t)
  if kg then
    M.lookAt(kg, V3(6000, 10, 60), 1); S.face(kg, "angry")
    local lean = sm(74.3, 74.8, t); M.over(kg, {waist = {rad(-14) * lean, 0, 0}})
    M.talk(kg, t, "King", 1.1)
  end
  wolvesState(S, t, "lie")
  local hp = kg and kg.Head.Position or V3(6000, 8, -33)
  local e = S.ease(k)
  return look((hp + V3(3.6, 0.4, 9.5)):Lerp(hp + V3(2.6, 0.3, 6.8), e), hp + V3(0, 0, 0)) * CFrame.Angles(0, 0, rad(12)), 50, 0.003
end, focus = function() return 8 end, focusR = 4, far = 0.4}

-- ===================== 38  77.70-78.90  "I didn't know." close on me, silence =====================
L[38] = {t0 = 77.70, t1 = 78.90, light = "golden", need = {"Hero"}, settle = 6,
init = function(S) throneLight(S, false); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); kingSit(S, t)
  local hero = S.act("Hero")
  if hero then M.lookAt(hero, V3(5990, 2, 20), 1, -0.4); S.face(hero, "neutral") end
  wolvesState(S, t, "lie")
  local hp = hero and hero.Head.Position or V3(6000, 5, 20)
  local e = S.ease(k)
  return look((hp + V3(-2.6, 0.2, -5.0)):Lerp(hp + V3(-2.1, 0.1, -4.2), e), hp), 44, 0.001
end, focus = function() return 4.5 end, focusR = 2, far = 0.6}

-- ===================== 39  78.90-79.60  "So I howled." low, the giant eye behind me =====================
L[39] = {t0 = 78.90, t1 = 79.60, light = "golden", need = {"Hero", "Titan"}, settle = 6,
init = function(S) throneLight(S, false, {V3(6000, 6, 22), 30}); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); kingSit(S, t)
  local hero = S.act("Hero")
  local a = sm(78.95, 79.15, t)
  if hero then M.over(hero, {neck = {rad(13) * a, 0, 0}, waist = {rad(5) * a, 0, 0}, ls = {rad(-10) * a, 0, rad(-14) * a}, rs = {rad(-10) * a, 0, rad(14) * a}}); S.face(hero, a > 0.3 and "open" or "neutral") end
  wolvesState(S, t, "lie")
  local hp = hero and hero.Head.Position or V3(6000, 5, 20)
  return look(hp + V3(2.4, -1.6, -9), hp + V3(0, 1.2, 3)), 52, 0.003
end, focus = function() return 5 end, focusR = 3, far = 0.3}

-- ===================== 40  79.60-81.85  "All ninety-nine wolves howled back." high orbit =====================
L[40] = {t0 = 79.60, t1 = 81.85, light = "golden", need = {"CW28", "King"}, settle = 6,
init = function(S) S._noTitan = true; throneLight(S, false); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); local kg = kingSit(S, t); if kg then S.face(kg, "shock") end
  wolvesState(S, t, "howl", sm(79.65, 80.0, t))
  local hero = S.act("Hero"); if hero then M.over(hero, {neck = {rad(30), 0, 0}}); S.face(hero, "open") end
  local e = S.ease(k)
  return look(V3(6000, 11.5, 38):Lerp(V3(6000, 14, 40), e), V3(6000, 4, -20)), lerp(72, 76, e), 0.004
end, focus = function() return 30 end, focusR = 20, far = 0.1}

-- ===================== 41  81.85-83.75  "Their chains snapped like thread." low tracking along the row =====================
L[41] = {t0 = 81.85, t1 = 83.75, light = "golden", need = {"CW28", "Ch1"}, settle = 6,
init = function(S) throneLight(S, false); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); kingSit(S, t)
  wolvesState(S, t, "howl", 1 - sm(82.5, 82.9, t))
  -- chains snap one after another down the row: links fly off with a spark
  for i, c in ipairs(CHAINED) do
    local ts = 82.05 + (i % 7) * 0.09 + (c[3] > 0 and 0.04 or 0)
    local ch = S.act("Ch" .. i)
    if ch then
      local u = clamp((t - ts) / 0.5, 0, 1)
      local b = ch:GetAttribute("B0"); if not b then b = ch:GetPivot(); ch:SetAttribute("B0", b) end
      ch:PivotTo(b * CF(0, 3 * u - 6 * u * u, 0) * CFrame.Angles(u * 2, u * 3, 0))
      for _, p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.Transparency = sm(0.4, 0.9, u) end end
      if u > 0 and i <= 6 and once(S, "sp" .. i) then local sp = S.act("Spark" .. i); if sp then sp.CFrame = b; S.emit("Spark" .. i, 25) end end
    end
  end
  local x = lerp(5992, 5992, k)
  local z = lerp(-14, 26, S.ease(k))
  return look(V3(5997.5, 3.2, z - 4), V3(5987, 4.2, z + 9)), 62, 0.004
end, focus = function() return 9 end, focusR = 6, far = 0.3}

-- ===================== 42  83.75-85.70  "They crossed the hall and sat down behind me." bird's-eye =====================
L[42] = {t0 = 83.75, t1 = 85.70, light = "golden", need = {"CW28", "Hero"}, settle = 6,
init = function(S) throneLight(S, false); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); local kg = kingSit(S, t); if kg then S.face(kg, "shock") end
  wolvesState(S, t, "cross", clamp((t - 83.8) / 1.7, 0, 1))
  local hero = S.act("Hero"); if hero then S.face(hero, "smile") end
  return look(V3(6000, 13.5, -8):Lerp(V3(6000, 12.5, -4), S.ease(k)), V3(6000, 3, 30)), 66, 0.002
end, focus = function() return 60 end, focusR = 30, far = 0.05}

-- ===================== 43  85.70-87.60  "I said, 'Count again.'" low on me, the pack behind =====================
L[43] = {t0 = 85.70, t1 = 87.60, light = "golden", need = {"Hero", "CW28"}, settle = 6,
init = function(S) throneLight(S, false); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); kingSit(S, t)
  wolvesState(S, t, "cross", 1)
  local hero = S.act("Hero")
  if hero then S.face(hero, "smug"); M.over(hero, {ls = {rad(60), rad(40), rad(-50)}, rs = {rad(60), rad(-40), rad(50)}, le = {rad(100), 0, 0}, re = {rad(100), 0, 0}}); M.talk(hero, t, "Hero", 1) end
  local hp = hero and hero.Head.Position or V3(6000, 5, 20)
  local e = S.ease(k)
  return look((hp + V3(2.0, -2.4, -6.8)):Lerp(hp + V3(1.6, -2.2, -5.6), e), hp + V3(0, 0.6, 3)), 56, 0.002
end, focus = function() return 6 end, focusR = 4, far = 0.3}

-- ===================== 44  87.60-90.70  "Then a word lit up over my head. Not a number. Alpha." =====================
L[44] = {t0 = 87.60, t1 = 90.70, light = "golden", need = {"Hero", "Alpha"}, settle = 6,
init = function(S) throneLight(S, false); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); kingSit(S, t)
  wolvesState(S, t, "cross", 1)
  local hero = S.act("Hero")
  local hp = hero and hero.Head.Position or V3(6000, 5, 20)
  if hero then M.lookAt(hero, hp + V3(0, 8, -1), 1); S.face(hero, t > 89.9 and "smile" or "open") end
  H.tag(S, "Alpha", hp + V3(0, 3.4, 0), sm(87.9, 88.2, t), 1 - sm(88.2, 88.6, t) + 0.6 * sm(89.85, 89.95, t) * (1 - sm(90.0, 90.4, t)))
  local a = rad(lerp(200, 150, S.ease(k)))
  local cam = hp + V3(sin(a) * 7, lerp(-0.5, 1.8, S.ease(k)), cos(a) * 7)
  return look(cam, hp + V3(0, 1.8, 0)), 54, 0.002
end, focus = function() return 7 end, focusR = 4, far = 0.4}

-- ===================== 45  90.70-92.60  "The king didn't count. He smiled." high on the king =====================
L[45] = {t0 = 90.70, t1 = 92.60, light = "golden", need = {"King"}, settle = 6,
init = function(S) S._noTitan = true; throneLight(S, true); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t); local kg = kingSit(S, t)
  if kg then M.lookAt(kg, V3(6000, 5, 20), 1); S.face(kg, t > 91.9 and "smile" or "neutral") end
  wolvesState(S, t, "cross", 1)
  local hp = kg and kg.Head.Position or V3(6000, 8, -33)
  local e = S.ease(k)
  return look((hp + V3(-1.5, 5.5, 6.5)):Lerp(hp + V3(-1.2, 4.6, 5.4), e), hp), 46, 0.002
end, focus = function() return 7 end, focusR = 3, far = 0.4}

-- ===================== 46  92.60-95.35  "'I was ten once, too.' And he howled." low, the king stands and howls =====================
L[46] = {t0 = 92.60, t1 = 95.35, light = "golden", need = {"King"}, settle = 6,
init = function(S) S._noTitan = true; throneLight(S, true); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t)
  local kg = S.act("King")
  local up = sm(94.2, 94.6, t)
  if kg then
    local b = kg:GetAttribute("B0"); if not b then b = kg:GetPivot(); kg:SetAttribute("B0", b) end
    if up < 0.5 then S.sit(kg) end
    kg:PivotTo(b * CF(0, 1.4 * up, -1.2 * up))
    local hw = sm(94.55, 94.8, t)
    M.over(kg, {neck = {rad(44) * hw, 0, 0}, waist = {rad(10) * hw, 0, 0}})
    S.face(kg, hw > 0.3 and "open" or "smile"); M.talk(kg, t, "King", 1)
  end
  wolvesState(S, t, "cross", 1)
  local hp = kg and kg.Head.Position or V3(6000, 8, -33)
  return look(hp + V3(-2.6, -3.6, 7.6), hp + V3(0, 0.8, 0)), 54, 0.003
end, focus = function() return 8 end, focusR = 4, far = 0.4}

-- ===================== 47  95.35-98.20  "Far away, on the cliff where I stood that morning," dusk =====================
L[47] = {t0 = 95.35, t1 = 98.20, light = "golden", need = {"Hat_Fall1"}, settle = 5,
init = function(S) H.light(S, "wolf_dusk"); H.restForest() end,
update = function(t, k, S)
  local hats = {{"Hat_Fall1", V3(26003, 45.3, 19)}, {"Hat_Fall2", V3(25995.5, 45.3, 16.5)}, {"Hat_Fall3", V3(26008, 45.3, 13)}}
  for i, h in ipairs(hats) do local m = S.act(h[1]); if m then m:PivotTo(CF(h[2]) * CFrame.Angles(rad(70) * (i % 2), i, 0)) end end
  local e = S.ease(k)
  return look(V3(X0 + 30, 26, 120):Lerp(V3(X0 + 22, 30, 92), e), V3(X0, 48, 14)), 46, 0.002
end, focus = function() return 90 end, focusR = 60, far = 0.1}

-- ===================== 48  98.20-99.35  "something roared back." eyes open above the cliff =====================
local function dragonAt(S, t, rise, open, flap)
  local d = S.act("Dragon"); if not d then return end
  local y = lerp(-40, 18, rise)
  d:PivotTo(CF(X0, y, -150) * CFrame.Angles(0, rad(180), 0) * CFrame.Angles(rad(-8), 0, 0))
  S.wings(d, open, flap)
  return d
end
L[48] = {t0 = 98.20, t1 = 99.35, light = "golden", need = {"Dragon"}, settle = 6,
init = function(S) H.light(S, "wolf_dusk"); H.restForest() end,
update = function(t, k, S)
  dragonAt(S, t, sm(98.2, 99.2, t), 0.2 * sm(98.8, 99.3, t), 0)
  local zoom = sm(98.3, 98.5, t)
  return look(V3(X0 + 10, 44, 150), V3(X0, 64, -150)), lerp(44, 30, zoom), 0.003 + 0.04 * zoom * (1 - sm(98.5, 99.0, t))
end, focus = function() return 200 end, focusR = 100, far = 0.05}

-- ===================== 49  99.35-101.70  "My Titan Wolf's ears went flat." close 3/4 on the wolf's face =====================
L[49] = {t0 = 99.35, t1 = 101.70, light = "golden", need = {"Titan", "Hero"}, settle = 6,
init = function(S) H.light(S, "wolf_dusk"); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t)
  local w = S.act("Titan")
  local f = sm(99.5, 100.2, t)
  if w then w:PivotTo(CF(X0, 45, -190) * CFrame.Angles(0, rad(180), 0)); H.titanPose(S, w, {neck = -18 * f, head = -10 * f, tail = -25 * f, crouch = 8 * f, jaw = 4 * f}) end
  local hero = rideHero(S, w); if hero then S.face(hero, "shock"); M.lookAt(hero, V3(X0, 80, 300), 0.8) end
  local hp = H.headPos(w)
  local e = S.ease(k)
  return look(hp + V3(64, 10, 80):Lerp(V3(56, 9, 70), e), hp + V3(0, 4, 6)), 44, 0.003
end, focus = function() return 50 end, focusR = 20, far = 0.15}

-- ===================== 50  101.70-102.35  "But it did not run." low front: it plants its paws and growls =====================
L[50] = {t0 = 101.70, t1 = 102.35, light = "golden", need = {"Titan", "Hero"}, settle = 6,
init = function(S) H.light(S, "wolf_dusk"); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t)
  local w = S.act("Titan")
  if w then w:PivotTo(CF(X0, 45, -190) * CFrame.Angles(0, rad(180), 0)); H.titanPose(S, w, {neck = -24, head = 6, crouch = 14, fl = 0.15, jaw = 16 * sm(101.75, 101.95, t), tail = 10}) end
  local hero = rideHero(S, w); if hero then S.face(hero, "determined") end
  return look(V3(X0 - 8, 48, -60), V3(X0, 100, -150)), 64, 0.004
end, focus = function() return 90 end, focusR = 50, far = 0.1}

-- ===================== 51  102.35-105.10  "And now I knew why they call it Dragon Cliff." the wings open over the cliff =====================
L[51] = {t0 = 102.35, t1 = 105.10, light = "golden", need = {"Dragon"}, settle = 6,
init = function(S) H.light(S, "wolf_dusk"); H.restForest() end,
update = function(t, k, S)
  dragonAt(S, t, 1, sm(102.5, 103.8, t), 0.15 * sin(t * 3) * sm(103.6, 104.0, t))
  local e = S.ease(k)
  return look(V3(X0 + 34, 40, 170):Lerp(V3(X0 + 26, 46, 140), e), V3(X0, 66, -150)), lerp(42, 36, e), 0.002
end, focus = function() return 400 end, focusR = 200, far = 0.05}

return L
