-- ReplicatedStorage.ShotLib_W2 (Claude, 12-08): shots 17-30 of "THE TITAN WOLF KNELT TO ME." (howl again, hunters, the chain, the ride)
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("WolfHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local sm, lerp, eout, hash = H.sm, H.lerp, H.eout, H.hash
local X0 = H.X0
local function look(a, b) return CFrame.lookAt(a, b) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function idleAll(S, t) for i, m in ipairs(humans(S)) do M.idle(m, t, i * 0.77) end end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local function howl(m, a)
  if not m then return end
  M.over(m, {neck = {rad(42) * a, 0, 0}, waist = {rad(10) * a, 0, 0}, ls = {rad(-6), 0, rad(-10)}, rs = {rad(-6), 0, rad(10)}})
end
local function pupSit(S, w, t, ph)
  if not w then return end
  M.quadIdle(S, w, t + (ph or 0), {neck = 10})
  S.cj(w, "HindL", CFrame.Angles(rad(55), 0, 0)); S.cj(w, "HindR", CFrame.Angles(rad(55), 0, 0))
  S.cj(w, "HindLKnee", CFrame.Angles(rad(-100), 0, 0)); S.cj(w, "HindRKnee", CFrame.Angles(rad(-100), 0, 0))
  S.cj(w, "Body", CF(0, -0.12, 0) * CFrame.Angles(rad(22), 0, 0))
  S.cj(w, "Tail", CFrame.Angles(rad(10), rad(30) * sin(t * 9 + (ph or 0)), 0))
end
local function pupsAll(S, t) for _, k in ipairs({1, 2, 3, 5, 6}) do local p = S.act("Pup" .. k); if p then pupSit(S, p, t, k) end end end
local function kneelPose(u, extra)
  local P = {pitch = -12 * u, neck = -30 * u, head = 8 * u, fl = 0.55 * u, crouch = 10 * u, tail = 5}
  if extra then for k, v in pairs(extra) do P[k] = v end end
  return P
end
local function titanKneel(S, t, extra)
  local w = S.act("Titan")
  if w then w:PivotTo(CF(H.KNEEL)); H.titanPose(S, w, kneelPose(1, extra)) end
  return w
end
local function stillTrees(S, w, hide)
  -- trees under the kneeling titan lie flat (or are hidden); the rest stand
  if not w then return end
  local piv = w:GetPivot()
  H.bendForest(function(tr)
    local d = tr.pos - piv.Position
    local side = d:Dot(piv.RightVector); local along = d:Dot(piv.LookVector)
    if math.abs(side) < 30 and along < 100 and along > -105 then return hide and rad(180) or rad(72), piv.RightVector * (side > 0 and 1 or -1) end
    if hide and math.abs(side) < 60 and along < 140 and along > -60 and d:Dot(piv.RightVector) > 0 then return rad(180), piv.RightVector end
    return 0, V3(0, 0, 1)
  end, Vector3.new(X0, 400, 200))
end
local function lipCrowd(S, t, target)
  for i, m in ipairs(humans(S)) do
    if m.Name ~= "Hero" and m.Name ~= "Prince" then M.lookAt(m, target, 0.9); S.face(m, "open") end
  end
end

-- ===================== 17  31.70-34.80  "The duke's son yelled, 'He cheated! Make him howl again!'" Dutch tilt =====================
L[17] = {t0 = 31.70, t1 = 34.80, light = "golden", need = {"Prince", "Titan"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = titanKneel(S, t); stillTrees(S, w)
  local pr = S.act("Prince"); local hero = S.act("Hero")
  if pr then
    local b = pr:GetAttribute("B0"); if not b then b = pr:GetPivot(); pr:SetAttribute("B0", b) end
    local hp = hero and hero:GetPivot().Position or V3(X0, 48, 19)
    local pos = b.Position
    local stamp = math.abs(sin((t - 33.0) * 14)) * sm(32.95, 33.05, t) * (1 - sm(33.5, 33.6, t))
    pr:PivotTo(CFrame.lookAt(pos, V3(hp.X, pos.Y, hp.Z)) * CF(0, 0.25 * stamp, 0))
    local pt = sm(32.55, 32.8, t)
    M.over(pr, {rs = {rad(95) * pt, 0, rad(-8) * pt}, re = {0, 0, 0}, ls = {rad(-10), 0, rad(-25) * pt}, neck = {rad(8), 0, rad(6) * sin(t * 9)}, waist = {rad(-6), 0, 0}})
    S.face(pr, "angry"); M.talk(pr, t, "Prince", 1.2)
  end
  local d = S.act("Dire"); if d then M.quadIdle(S, d, t, {neck = 6, turn = -20}) end
  if hero then M.lookAt(hero, pr and pr.Head.Position or V3(), 0.8); S.face(hero, "neutral") end
  local e = S.ease(k)
  local cam = V3(26008.9, 50.6, 19.9):Lerp(V3(26009.7, 50.7, 19.3), e)
  return look(cam, V3(26016.0, 50.9, 16.2)) * CFrame.Angles(0, 0, rad(-8)), 44, 0.006
end, focus = function() return 7 end, focusR = 4, far = 0.4}

-- ===================== 18  34.80-35.90  "So I howled again." low on me, the giant face beside =====================
L[18] = {t0 = 34.80, t1 = 35.90, light = "golden", need = {"Hero", "Titan"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = titanKneel(S, t, {head = 8 + 4 * sin(t * 2)}); stillTrees(S, w)
  local hero = S.act("Hero")
  if hero then
    local sh = sm(34.85, 35.0, t) * (1 - sm(35.05, 35.2, t))
    local a = sm(35.15, 35.4, t)
    M.over(hero, {neck = {rad(13) * a, 0, 0}, waist = {rad(4) * a, 0, 0}, ls = {rad(-10) * a, 0, rad(-14) * a}, rs = {rad(-10) * a, 0, rad(14) * a}})
    if a < 0.1 then M.over(hero, {ls = {0, 0, rad(-40) * sh}, rs = {0, 0, rad(40) * sh}, le = {rad(60) * sh, 0, 0}, re = {rad(60) * sh, 0, 0}}) end
    S.face(hero, a > 0.3 and "open" or "smug")
  end
  lipCrowd(S, t, hero and hero.Head.Position or V3())
  local e = S.ease(k)
  return look(V3(25997.2, 49.1, 24.2):Lerp(V3(25997.6, 49.3, 23.6), e), V3(26000.5, 50.8, 19.0)), 36, 0.003
end, focus = function() return 7 end, focusR = 5, far = 0.3}

-- ===================== 19  35.90-38.55  "And the duke's son's own dire wolf howled back." =====================
L[19] = {t0 = 35.90, t1 = 38.55, light = "golden", need = {"Dire", "Prince"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = titanKneel(S, t); stillTrees(S, w)
  local d = S.act("Dire")
  local a = sm(36.7, 37.0, t) * (1 - sm(38.2, 38.5, t))
  if d then
    M.quadIdle(S, d, t, {neck = 0})
    S.cj(d, "Neck", CFrame.Angles(rad(36) * a, rad(-25) * (1 - a), 0)); S.cj(d, "Head", CFrame.Angles(rad(12) * a, 0, 0))
    S.cj(d, "Jaw", CFrame.Angles(rad(26) * a * (0.75 + 0.25 * sin(t * 10)), 0, 0)); S.cj(d, "Body", CFrame.Angles(rad(-6) * a, 0, 0))
  end
  local pr = S.act("Prince")
  if pr then M.lookAt(pr, d and d:GetPivot().Position + V3(0, 6, 0) or V3(), 1, -0.3); S.face(pr, t > 36.9 and "shock" or "angry")
    local g = sm(36.9, 37.2, t); M.over(pr, {ls = {rad(40) * g, 0, rad(-30) * g}, rs = {rad(40) * g, 0, rad(30) * g}}) end
  local e = S.ease(k)
  return look(V3(26032.0, 50.0, 28.5):Lerp(V3(26031.0, 50.3, 27.0), e), V3(26021.3, 52.6, 15.6)), 58, 0.003
end, focus = function() return 8 end, focusR = 5, far = 0.3}

-- ===================== 20  38.55-39.45  "To me." the dire wolf trots over and sits by me =====================
local DW0, DW1 = V3(26021.5, 0, 15.5), V3(26004.0, 0, 16.6)
L[20] = {t0 = 38.55, t1 = 39.45, light = "golden", need = {"Dire", "Hero"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = titanKneel(S, t); stillTrees(S, w)
  local d = S.act("Dire")
  local u = clamp((t - 38.55) / 0.72, 0, 1)
  local p
  if d then
    local by = d:GetAttribute("Base").Y
    p = DW0:Lerp(DW1, eout(u)) + V3(0, by, 0)
    if u < 1 then
      d:PivotTo(CF(p) * CFrame.Angles(0, rad(90), 0))
      M.quad(S, d, (p - DW0).Magnitude, 22, {gallop = true, stride = 6, size = 1.4})
    else
      d:PivotTo(CF(p) * CFrame.Angles(0, rad(180), 0)); pupSit(S, d, t, 3)
    end
  end
  local hero = S.act("Hero"); if hero then M.lookAt(hero, p or V3(), 1, -0.3); S.face(hero, "smile") end
  local pr = S.act("Prince"); if pr then M.lookAt(pr, p or V3(), 1); S.face(pr, "shock") end
  local cx = p and p.X or 26010
  return look(V3(cx + 2.5, 50.2, 28.0), V3(cx - 1.0, 50.5, 16)), 68, 0.004
end, focus = function() return 12 end, focusR = 6, far = 0.3}

-- ===================== 21  39.45-41.85  "Now I had two wolves. He had none." high wide, the empty leash =====================
L[21] = {t0 = 39.45, t1 = 41.85, light = "golden", need = {"Dire", "Hero", "Leash"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = titanKneel(S, t, {head = 8 + 3 * sin(t * 1.5)}); stillTrees(S, w)
  local d = S.act("Dire"); if d then d:PivotTo(CF(DW1 + V3(0, d:GetAttribute("Base").Y, 0)) * CFrame.Angles(0, rad(180), 0)); pupSit(S, d, t, 3) end
  local hero = S.act("Hero"); if hero then S.face(hero, "smug"); M.over(hero, {ls = {0, 0, rad(-30)}, rs = {0, 0, rad(30)}}) end
  local pr = S.act("Prince")
  if pr then
    S.face(pr, "angry")
    M.over(pr, {rs = {rad(50), 0, rad(10)}, neck = {rad(-14), 0, 0}, waist = {rad(-6), 0, 0}})
    local hand = pr:FindFirstChild("RightHand")
    local leash, col = S.act("Leash"), S.act("Collar")
    if hand and leash then
      local hp = hand.Position
      local sway = sin(t * 3) * 0.3
      leash.CFrame = CFrame.lookAt(hp, hp + V3(sway, -3, 0.8)) * CF(0, 0, -1.6)
      if col then col.CFrame = CF(hp + V3(sway * 1.1, -3.0, 0.8)) * CFrame.Angles(0, 0, rad(90)) end
    end
  end
  lipCrowd(S, t, hero and hero.Head.Position or V3())
  local e = S.ease(k)
  return look(V3(26013, 60, -14):Lerp(V3(26012, 58, -12), e), V3(26006, 46.5, 20)), 56, 0.002
end, focus = function() return 26 end, focusR = 14, far = 0.15}

-- ===================== 22  41.85-43.75  "Then the king's hunters rode up the cliff." tracking at hoof height =====================
local function ride(S, t, ta, tb, z0, z1, stopAt)
  local out = {}
  for i, n in ipairs({"Horse1", "Horse2", "Horse3"}) do
    local h = S.act(n)
    if h then
      local b = h:GetAttribute("B0"); if not b then b = h:GetPivot(); h:SetAttribute("B0", b) end
      local u = clamp((t - ta) / (tb - ta), 0, 1)
      local e = stopAt and (1 - (1 - u) ^ 2) or u
      local dz = lerp(0, z1 - z0, e)
      h:PivotTo(b * CF(0, 0, -dz) + V3(0, 0, 0))
      local speed = stopAt and (1 - u) * 40 or 40
      M.quad(S, h, math.abs(dz) + i * 3, speed, {gallop = speed > 8, stride = 9, size = 1})
      out[i] = h:GetPivot().Position
    end
  end
  local cart = S.act("Cart")
  if cart then
    local b = cart:GetAttribute("B0"); if not b then b = cart:GetPivot(); cart:SetAttribute("B0", b) end
    local u = clamp((t - ta) / (tb - ta), 0, 1)
    cart:PivotTo(b * CF(0, 0.15 * sin(t * 18), -lerp(0, z1 - z0, stopAt and (1 - (1 - u) ^ 2) or u)))
  end
  return out
end
L[22] = {t0 = 41.85, t1 = 43.75, light = "golden", need = {"Horse1", "Captain", "Cart"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t)
  local p = ride(S, t, 41.85, 43.75, 0, 44)
  local cap = S.act("Captain"); if cap then S.face(cap, "determined") end
  local c = p[1] or V3(X0, 48, -40)
  return look(V3(c.X + 4.5, c.Y + 3.6, c.Z + 12), V3(c.X + 0.3, c.Y + 5.4, c.Z - 1)) * CFrame.Angles(0, 0, rad(-5)), 54, 0.008
end, focus = function() return 13 end, focusR = 8, far = 0.35}

-- ===================== 23  43.75-47.45  "The king keeps every rare wolf on a chain. He has ninety-nine." the decree =====================
L[23] = {t0 = 43.75, t1 = 47.45, light = "golden", need = {"Captain", "Decree"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t)
  for _, n in ipairs({"Horse1", "Horse2", "Horse3"}) do local h = S.act(n); if h then M.quadIdle(S, h, t + #n, {neck = 4}) end end
  local cap = S.act("Captain")
  local dec = S.act("Decree")
  local c = V3(X0 + 10, 50, -14)
  if cap then
    S.face(cap, "smug")
    local u = sm(44.1, 44.6, t)
    M.over(cap, {ls = {rad(75) * u, 0, rad(-12)}, rs = {rad(75) * u, 0, rad(12)}, le = {rad(35) * u, 0, 0}, re = {rad(35) * u, 0, 0}, neck = {rad(6), 0, 0}})
    local hrp = cap.HumanoidRootPart
    c = hrp.Position
    if dec then
      local open = sm(44.3, 44.8, t)
      dec:PivotTo(hrp.CFrame * CF(0, 0.9, -1.9))
      dec:ScaleTo(math.max(0.05, open))
    end
  end
  local snap = sm(45.6, 45.8, t)
  local cam = (c + V3(-2.6, -1.4, 9.5)):Lerp(c + V3(-0.5, 0.7, 8.4), snap)
  local tgt = (c + V3(0, 2.0, 0)):Lerp(c + V3(0, 0.9, -1.9), snap)
  return look(cam, tgt) * CFrame.Angles(0, 0, rad(9) * (1 - snap)), lerp(56, 44, snap), 0.003
end, focus = function() return 7 end, focusR = 4, far = 0.35}

-- ===================== 24  47.45-49.00  "They brought chain number one hundred." high: guards haul the chain to the paw =====================
local function pullers(S, t, pull)
  for i = 1, 4 do
    local m = S.act("Puller" .. i)
    if m then
      local b = m:GetAttribute("B0"); if not b then b = m:GetPivot(); m:SetAttribute("B0", b) end
      m:PivotTo(b * CF(0, 0, -0.8 * pull * sin(t * 8 + i)))
      M.over(m, {waist = {rad(-20), 0, 0}, ls = {rad(70), 0, 0}, rs = {rad(70), 0, 0}, le = {rad(30), 0, 0}, re = {rad(30), 0, 0}})
      S.face(m, "determined")
    end
  end
end
L[24] = {t0 = 47.45, t1 = 49.00, light = "golden", need = {"BigChain", "ChainTag", "Loop"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t)
  local w = titanKneel(S, t); stillTrees(S, w, true)
  pullers(S, t, 1)
  H.tag(S, "ChainTag", H.TOE + V3(-9, 6.5, -5), 1, 0)
  local e = S.ease(k)
  return look(V3(26046, 26, 58):Lerp(V3(26042, 23, 60), e), V3(26010, 3, 70)), 52, 0.002
end, focus = function() return 40 end, focusR = 20, far = 0.15}

-- ===================== 25  49.00-50.95  "It didn't even fit around one toe." low by the toe =====================
L[25] = {t0 = 49.00, t1 = 50.95, light = "golden", need = {"BigChain", "Loop"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t)
  local w = titanKneel(S, t, {head = 8 - 6 * sm(50.2, 50.7, t), turn = -8 * sm(50.2, 50.7, t)}); stillTrees(S, w, true)
  pullers(S, t, 1 - sm(50.0, 50.4, t))
  for i = 1, 4 do local m = S.act("Puller" .. i); if m and t > 50.1 then S.face(m, "shock") end end
  local up = sm(50.25, 50.9, t)
  local toe = H.TOE
  return look(V3(26016.5, 4.8, 49.0):Lerp(V3(26015.5, 5.4, 51.5), up), V3(26007, 6.5, 72):Lerp(V3(26007, 14, 72), up)), 62, 0.003
end, focus = function() return 10 end, focusR = 8, far = 0.3}

-- ===================== 26  50.95-52.65  "The Titan Wolf lowered its head." side wide =====================
L[26] = {t0 = 50.95, t1 = 52.65, light = "golden", need = {"Titan", "Hero"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local u = eout(clamp((t - 51.0) / 1.2, 0, 1))
  local w = S.act("Titan")
  if w then w:PivotTo(CF(H.KNEEL)); H.titanPose(S, w, kneelPose(1, {neck = -30 - 10 * u, head = 8 + 6 * u, crouch = 10 + 8 * u})) end
  stillTrees(S, w)
  local hero = S.act("Hero"); if hero then M.lookAt(hero, H.headPos(w), 1); S.face(hero, "smile") end
  lipCrowd(S, t, H.headPos(w))
  return look(V3(X0 - 78, 56, 40), V3(X0 + 2, 49, 24)), 50, 0.002
end, focus = function() return 54 end, focusR = 20, far = 0.15}

-- ===================== 27  52.65-54.80  "I climbed on, right behind its ears." high over the head =====================
L[27] = {t0 = 52.65, t1 = 54.80, light = "golden", need = {"Titan", "Hero"}, settle = 4,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t); pupsAll(S, t)
  local w = S.act("Titan")
  if w then w:PivotTo(CF(H.KNEEL)); H.titanPose(S, w, kneelPose(1, {neck = -40, head = 14, crouch = 18})) end
  stillTrees(S, w)
  local crown = H.crown(w)
  local hero = S.act("Hero")
  if hero then
    local hip = hero:GetAttribute("Hip") or 3
    local u = clamp((t - 52.7) / 1.5, 0, 1)
    local start = V3(26000.5, 45, 19)
    local nose, top = V3(26000.2, 50.5, 23.0), V3(26000, 66.0, 43.5)
    local NS = 6
    local s = u * NS; local st = math.floor(s); local f = s - st
    local uu = math.min(1, (st + sm(0.15, 0.75, f)) / NS)
    local p = uu < 0.2 and start:Lerp(nose, uu / 0.2) or nose:Lerp(top, (uu - 0.2) / 0.8)
    local reach = (u < 1) and sin(math.pi * f) or 0
    -- keep my feet on the fur: drop onto the Titan's face/head surface under the path
    if w and not S._fur27 then
      S._fur27 = {}
      for _, d in ipairs(w:GetDescendants()) do if d:IsA("BasePart") and d.Transparency < 0.3 and d.Size.Magnitude > 4 then d.CanQuery = true; table.insert(S._fur27, d) end end
    end
    local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = S._fur27 or {}
    local hit = w and uu > 0.05 and workspace:Raycast(V3(p.X, p.Y + 12, p.Z), V3(0, -40, 0), rp)
    local py = hit and math.clamp(hit.Position.Y, p.Y - 6, p.Y + 1.5) or p.Y
    hero:PivotTo(CF(p.X, py + hip * 0.85, p.Z) * CFrame.Angles(0, rad(180), 0))
    local climb = (u < 1) and 1 or 0
    local alt = (st % 2 == 0) and 1 or -1
    M.over(hero, {ls = {rad(130 + 40 * reach * alt) * climb, 0, rad(-12) * climb}, rs = {rad(130 - 40 * reach * alt) * climb, 0, rad(12) * climb},
      le = {rad(40 * (1 - reach)) * climb, 0, 0}, re = {rad(40 * (1 - reach)) * climb, 0, 0},
      lh = {rad(50 * reach * alt) * climb, 0, 0}, rh = {rad(-50 * reach * alt) * climb, 0, 0}, lk = {rad(-60 * reach) * climb, 0, 0}, rk = {rad(-60 * reach) * climb, 0, 0},
      waist = {rad(-14) * climb, 0, 0}})
    if u >= 1 then M.over(hero, {ls = {rad(20), 0, rad(-30)}, rs = {rad(20), 0, rad(30)}, lh = {rad(80), 0, 0}, rh = {rad(80), 0, 0}}) end
    S.face(hero, u >= 1 and "laugh" or "determined")
  end
  local e = S.ease(k)
  return look(V3(25980.5, 65.5, 3.0):Lerp(V3(25983.5, 67.0, 6.0), e), V3(26000, lerp(60.5, 64, e), 37)), 50, 0.002
end, focus = function() return 40 end, focusR = 30, far = 0.1}

-- ===================== 28  54.80-57.70  "It stood up, and the castle towers looked like candles." =====================
local function rideHero(S, w, t)
  local hero = S.act("Hero"); if not (hero and w) then return end
  local c = H.crown(w)
  local hip = hero:GetAttribute("Hip") or 3
  hero:PivotTo(CF(c.Position + V3(0, hip - 1.2 + 6.6, 0)) * CFrame.Angles(0, math.atan2(-c.LookVector.X, -c.LookVector.Z), 0))
  M.over(hero, {lh = {rad(80), 0, rad(-12)}, rh = {rad(80), 0, rad(12)}, lk = {rad(-70), 0, 0}, rk = {rad(-70), 0, 0}, ls = {rad(30), 0, rad(-25)}, rs = {rad(30), 0, rad(25)}})
  return hero
end
L[28] = {t0 = 54.80, t1 = 57.70, light = "golden", need = {"Titan", "Hero"}, settle = 5,
init = function(S) H.light(S, "wolf_gold"); prepAll(S); H.restForest() end,
update = function(t, k, S)
  idleAll(S, t)
  local w = S.act("Titan")
  local u = eout(clamp((t - 54.85) / 1.6, 0, 1))
  if w then w:PivotTo(CF(X0, 45, -30)); H.titanPose(S, w, {crouch = 60 * (1 - u), fl = 0.5 * (1 - u), hl = 0.4 * (1 - u), neck = 10 * u - 20 * (1 - u), tail = 10}) end
  local hero = rideHero(S, w, t)
  if hero then S.face(hero, "laugh"); M.lookAt(hero, V3(26200, 80, -470), 0.6) end
  local c = H.crown(w).Position
  local cam = c + V3(-5, 17.5, 15)
  return look(cam, c:Lerp(V3(26200, 70, -470), 0.92)), 60, 0.003
end, focus = function() return 300 end, focusR = 300, far = 0.05}

-- ===================== 29  57.70-59.50  "The king wanted my wolf on a chain." tracking low at its legs =====================
local function bigWalk(S, w, t, z0, z1, ta, tb)
  local u = clamp((t - ta) / (tb - ta), 0, 1)
  local z = lerp(z0, z1, u)
  w:PivotTo(CF(X0, 45, z))
  M.quad(S, w, math.abs(z - z0), math.abs(z1 - z0) / (tb - ta), {gallop = false, stride = 95, A = 26, size = 24})
  return z
end
L[29] = {t0 = 57.70, t1 = 59.50, light = "golden", need = {"Titan", "Hero"}, settle = 5,
init = function(S) H.light(S, "wolf_gold"); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t)
  local w = S.act("Titan")
  local z = w and bigWalk(S, w, t, -60, -150, 57.7, 59.5) or -60
  local hero = rideHero(S, w, t); if hero then S.face(hero, "determined") end
  return look(V3(X0 + 70, 50, z - 30), V3(X0 + 4, 62, z - 10)), 62, 0.004
end, focus = function() return 70 end, focusR = 30, far = 0.2}

-- ===================== 30  59.50-61.70  "So I rode it to his door to tell him no." worm's-eye, a paw slams past =====================
L[30] = {t0 = 59.50, t1 = 61.70, light = "golden", need = {"Titan", "Hero"}, settle = 5,
init = function(S) H.light(S, "wolf_gold"); prepAll(S) end,
update = function(t, k, S)
  idleAll(S, t)
  local w = S.act("Titan")
  local z = w and bigWalk(S, w, t, -60, -150, 59.5, 61.7) or -60
  local hero = rideHero(S, w, t); if hero then S.face(hero, "determined"); M.lookAt(hero, V3(26200, 60, -470), 0.8) end
  local slam = sm(60.55, 60.6, t) * (1 - sm(60.65, 61.0, t))
  return look(V3(X0 - 38, 56, -214), V3(X0 - 4, 110, -140)), 78, 0.004 + 0.05 * slam
end, focus = function() return 60 end, focusR = 40, far = 0.2}

return L
