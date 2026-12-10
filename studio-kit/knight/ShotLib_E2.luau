-- ReplicatedStorage.ShotLib_E2 (Claude, 12-09): "THE EMPTY KNIGHT KNELT TO ME."
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("KnightHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp, abs, exp, max, min = math.rad, math.sin, math.cos, math.clamp, math.abs, math.exp, math.max, math.min
local sm, lerp, eout, hash = H.sm, H.lerp, H.eout, H.hash
local X0, DZ, KZ = H.X0, H.DZ, H.KZ
local HX = 6000
local C3 = Color3.fromRGB
local function look(a, b) return CFrame.lookAt(a, b) end
local function dutch(cf, deg) return cf * CFrame.Angles(0, 0, rad(deg)) end
local function humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
local function prepAll(S) M.preload(humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local function headOf(m) local h = m and m:FindFirstChild("Head"); return (h and h.Position) or (m and (m:GetPivot().Position + V3(0, 2, 0))) or V3() end
local function imp(t, ta, k) if t < ta then return 0 end return exp(-(t - ta) * (k or 6)) end
local function ein(x) x = clamp(x, 0, 1); return x * x end
local function yawTo(a, b) return math.atan2(-(b.X - a.X), -(b.Z - a.Z)) end
local CROWDN, KIDN = {}, {}
for _, c in ipairs(H.CROWD) do CROWDN[c[1]] = true end
for _, k in ipairs(H.KIDS) do KIDN[k[1]] = true end
-- client-only fx live in workspace.KnightFX (cleared at every shot start)
local function fxf() local f = workspace:FindFirstChild("KnightFX"); if not f then f = Instance.new("Folder"); f.Name = "KnightFX"; f.Parent = workspace end return f end
local function fxClear() local f = workspace:FindFirstChild("KnightFX"); if f then f:ClearAllChildren() end end
local function hideAll(m, a) if not m then return end for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = a end end end
-- place a person standing on the ground at x,z facing yaw (radians); y = ground (optional)
local function stand(S, m, x, z, yaw, y, drop)
  if not m then return end
  local gy = y or H.ground(S, x, z)
  m:PivotTo(CF(x, gy + (m:GetAttribute("Hip") or 3) - (drop or 0), z) * CFrame.Angles(0, yaw or 0, 0))
end
-- the people in the square: idle + one mood, looking at a target
local ARMSX = {ls = {rad(60), 0, rad(-70)}, rs = {rad(60), 0, rad(70)}, le = {rad(95), 0, 0}, re = {rad(95), 0, 0}}
local function town(S, t, mode, target, skip)
  local i = 0
  for _, m in ipairs(S.stage:GetChildren()) do
    local n = m.Name
    if (CROWDN[n] or KIDN[n] or n == "Prince") and not (skip and skip[n]) then
      i += 1
      local ph = i * 0.83
      if mode == "laugh" then M.gesture(m, t, "laugh", -3 + (i % 5) * 0.13, {loop = true, seed = ph}); S.face(m, "laugh")
      else
        M.idle(m, t, ph)
        if mode == "cheer" then local b = sin(t * 12 + ph); M.over(m, {ls = {rad(160 + 12 * b), 0, rad(-16)}, rs = {rad(160 - 12 * b), 0, rad(16)}, waist = {rad(-6), 0, 0}}); S.face(m, "open")
        elseif mode == "gasp" then M.over(m, {waist = {rad(7), 0, 0}, ls = {rad(25), 0, rad(10)}, rs = {rad(25), 0, rad(-10)}}); S.face(m, "shock")
        elseif mode == "flinch" then M.over(m, {waist = {rad(-14), 0, 0}, ls = {rad(120), 0, rad(-30)}, rs = {rad(120), 0, rad(30)}}); S.face(m, "shock")
        elseif mode == "smile" then S.face(m, "smile")
        elseif mode == "shock" then S.face(m, "shock")
        else S.face(m, "neutral") end
      end
      if target then M.lookAt(m, target, 0.8) end
    end
  end
end
local function heroDo(S, t, face, over, at, amt) local h = S.act("Hero"); if h then M.idle(h, t, 0.3); if over then M.over(h, over) end; if face ~= false then S.hface(h, face or "determined") end; if at then M.lookAt(h, at, amt or 0.6) end end return h end
local function heroTalk(S, h, t) local j = select(1, M.lipAt("Hero", t)) or 0; S.hface(h, j > 0.5 and "grin2" or (j > 0.14 and "grin1" or "grin0")) end
-- knocking: arm up, elbow taps
local function knock(m, t, ts, te)
  if not m then return end
  local a = sm(ts - 0.15, ts, t) * (1 - sm(te, te + 0.2, t))
  local tap = max(0, sin((t - ts) * 17))
  M.over(m, {rs = {rad(95 * a), 0, rad(-6 * a)}, re = {rad((45 + 35 * tap) * a), 0, 0}})
end
-- ===== the Iron Door =====
local function doorSet(S, swing, fall)
  local d = S.act("IronDoor"); local lf = d and d:FindFirstChild("Leaf"); if not lf then return end
  local hinge = lf:GetAttribute("Base"); if not hinge then return end
  if once(S, "inn") then
    local inn = workspace.Bank.Worlds.KingdomMarket.Set:FindFirstChild("Lane-end inn 5")
    if inn then for _, p in ipairs(inn:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end end
    local W = workspace.Bank.Worlds.KingdomMarket
    for _, fn in ipairs({"Dressing", "Life"}) do local f = W:FindFirstChild(fn); if f then for _, p in ipairs(f:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 elseif p:IsA("ParticleEmitter") then p.Enabled = false end end end end
  end
  local cf = hinge * CFrame.Angles(rad(fall or 0), rad(swing or 0), 0)
  for _, p in ipairs(lf:GetChildren()) do
    if p:IsA("BasePart") then
      local rel = p:GetAttribute("Rel"); if not rel then rel = hinge:ToObjectSpace(p.CFrame); p:SetAttribute("Rel", rel) end
      p.CFrame = cf * rel
    end
  end
end
local function glow(S, a, noHaze)
  local d = S.act("IronDoor"); if not d then return end
  local g = d:FindFirstChild("GoldGlow")
  if g then g.Transparency = 1 - 0.62 * a; local l = g:FindFirstChildOfClass("SurfaceLight"); if l then l.Brightness = 2.6 * a end end
  local dm = workspace:FindFirstChild("Stage") and workspace.Stage:FindFirstChild("DoorMotes", true); if dm and dm:IsA("ParticleEmitter") then dm.Rate = 30 * a end
  local ml = d:FindFirstChild("MouthLight"); local pl = ml and ml:FindFirstChildOfClass("PointLight"); if pl then pl.Brightness = 1.8 * a end
  local hz = d:FindFirstChild("Haze"); if hz then hz.Transparency = noHaze and 1 or (1 - 0.08 * a) end
  local hz2 = d:FindFirstChild("Haze2"); if hz2 then hz2.Transparency = noHaze and 1 or (1 - 0.38 * a) end
end
local RUNE_ON, RUNE_OFF = C3(255, 200, 90), C3(52, 46, 40)
local function runes(S, a, wave, w)
  local d = S.act("IronDoor"); local r = d and d:FindFirstChild("Runes"); if not r then return end
  for _, p in ipairs(r:GetChildren()) do
    local k = p:GetAttribute("K") or 0
    local b = a
    if wave then local dd = abs(((k / 28 - wave + 0.5) % 1) - 0.5) * 28; b = max(b, (w or 1) * exp(-dd * dd / 3)) end
    b = clamp(b, 0, 1)
    p.Color = RUNE_OFF:Lerp(RUNE_ON, b)
    p.Material = b > 0.3 and Enum.Material.Neon or Enum.Material.Metal
    p.Transparency = 0
  end
end
-- ===== the Empty Knight =====
local function kn(S) return S.act("Knight") end
local function kpose(S, w, P, x, z, yaw)
  if not w then return end
  P = P or {}
  H.kpose(M, w, P)
  H.kat(w, x or X0, z or KZ, yaw or 0, H.KNEEL_DROP * (P.kneel or 0) + (P.drop or 0))
end
local function visor(w, t, a) H.visor(w, (a or 1) * (0.75 + 0.25 * sin(t * 2.2))) end
-- soldier / trophy kneel (house rig): drop the pivot, right knee up, left knee down
local function personKneel(m, k, base, drop)
  if not m then return end
  if not m:GetAttribute("BaseCF") then m:SetAttribute("BaseCF", m:GetPivot()) end
  local b = base or m:GetAttribute("BaseCF")
  m:PivotTo(b - V3(0, (drop or 1.7) * k, 0))
  M.over(m, {rh = {rad(88 * k), 0, 0}, rk = {rad(-92 * k), 0, 0}, lh = {rad(-14 * k), 0, 0}, lk = {rad(-100 * k), 0, 0}, la = {rad(30 * k), 0, 0}, waist = {rad(-6 * k), 0, 0}})
end
-- the crawling glove: the knight's right forearm and gauntlet cloned into one anchored model (client only)
local function gloveFrom(S, src)
  local f = fxf()
  local g = f:FindFirstChild("GloveC"); if g then return g end
  if not src then return end
  g = Instance.new("Model"); g.Name = "GloveC"
  local keep = {RightHand = true, RightLowerArm = true}
  local hand
  for _, d in ipairs(src:GetDescendants()) do
    if d:IsA("BasePart") and keep[d.Name] and d.Parent == src then
      local c = d:Clone()
      for _, x in ipairs(c:GetChildren()) do if not (x:IsA("SurfaceAppearance") or x:IsA("SpecialMesh")) then x:Destroy() end end
      c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.LocalTransparencyModifier = 0; c.Transparency = 0
      c.CFrame = d.CFrame; c.Parent = g
      if d.Name == "RightHand" then hand = c end
    end
  end
  if not hand then return end
  g.PrimaryPart = hand
  g.WorldPivot = CF(hand.Position) * src:GetPivot().Rotation
  g.Parent = f
  return g
end
-- put the glove at x,z on the ground with a rotation, lifted so its lowest point touches the ground (+bob)
local function gloveAt(S, g, x, z, rot, bob, gy)
  if not g then return end
  local y0 = gy or H.ground(S, x, z)
  g:PivotTo(CF(x, y0 + 20, z) * rot)
  local cf, sz = g:GetBoundingBox()
  local bottom = cf.Y - sz.Y / 2
  g:PivotTo(CF(x, y0 + 20 + (y0 - bottom) + (bob or 0), z) * rot)
end
local function topOf(p)
  local cf, s = p.CFrame, p.Size
  return p.Position.Y + abs(cf.RightVector.Y) * s.X / 2 + abs(cf.UpVector.Y) * s.Y / 2 + abs(cf.LookVector.Y) * s.Z / 2
end
-- a kid on the knight's hand: standing (sit=false) or sitting
local function rideHand(S, h, w, side, yaw, sit, dx, dz)
  if not (h and w) then return end
  local hand = w:FindFirstChild(side == "L" and "LeftHand" or "RightHand"); if not hand then return end
  local top = topOf(hand)
  local p = hand.Position + V3(dx or 0, 0, dz or 0)
  local hip = h:GetAttribute("Hip") or 2.2
  h:PivotTo(CF(p.X, top + (sit and hip * 0.42 or hip) - 0.3, p.Z) * CFrame.Angles(0, yaw or 0, 0))
  if sit then M.over(h, {lh = {rad(84), 0, rad(-6)}, rh = {rad(84), 0, rad(6)}, lk = {rad(-78), 0, 0}, rk = {rad(-78), 0, 0}}) end
end
local WIDE = {focus = function() return 160 end, focusR = 160, far = 0.02}
local function near(d, r, far) return function() return d end, r or 8, far or 0.12 end
-- square clean-up on the client: no frozen market extras or bunting; the fountain is gone once the giant is in the square
local function squareSet(n)
  local W = workspace.Bank.Worlds:FindFirstChild("KingdomMarket"); if not W then return end
  if not _G.KnightDressHidden then
    _G.KnightDressHidden = true
    for _, fn in ipairs({"Dressing", "Life"}) do local f = W:FindFirstChild(fn); if f then for _, p in ipairs(f:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 elseif p:IsA("ParticleEmitter") then p.Enabled = false end end end end
  end
  local fo = W.Set:FindFirstChild("Saint Orin fountain")
  if fo then local a = (n >= 16) and 1 or 0; for _, p in ipairs(fo:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = a elseif p:IsA("ParticleEmitter") or p:IsA("Beam") then p.Enabled = a == 0 end end end
end
-- camera clearance: people (and the wagon) the camera would sit inside or brush against are hidden for that frame
local function clearCam(S, cf)
  if not cf then return end
  local cp = cf.Position
  for _, m in ipairs(S.stage:GetChildren()) do
    if m:IsA("Model") and (m:FindFirstChildOfClass("Humanoid") or m.Name == "Wagon") and m.Name ~= "Knight" and m.Name ~= "Arm" and m.Name ~= "DoorKnight" and m.Name ~= "Glove" and m.Name ~= "KingKnight" then
      local bcf, sz = m:GetBoundingBox()
      local lp = bcf:PointToObjectSpace(cp)
      local pad = 1.6
      local inside = math.abs(lp.X) < sz.X / 2 + pad and math.abs(lp.Y) < sz.Y / 2 + pad and math.abs(lp.Z) < sz.Z / 2 + pad
      local want = inside and 1 or 0
      if (m:GetAttribute("CamHid") or 0) ~= want then
        m:SetAttribute("CamHid", want)
        for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = want end end
      end
    end
  end
end
local function D(n, t0, t1, def)
  def.t0 = t0; def.t1 = t1; def.light = "golden"; def.need = def.need or {}
  local big = false; for _, nm in ipairs(def.need) do if nm == "Knight" or nm == "KingKnight" or nm == "Arm" or nm == "DoorKnight" then big = true end end
  def.settle = def.settle or (big and 2.5 or 1.2)
  if not def.focus then def.focus = WIDE.focus; def.focusR = WIDE.focusR; def.far = WIDE.far end
  local init, pre = def.init, def.pre or "k_noon"
  def.init = function(S) fxClear(); H.castleLift(0); squareSet(n); H.light(S, pre); prepAll(S); if init then init(S) end end
  local upd = def.update
  def.update = function(t, k, S) local cf, v, sh = upd(t, k, S); clearCam(S, cf); return cf, v, sh end
  L[n] = def
end
-- ===== the king's hall =====
local KSEAT = 5.0           -- throne seat height (tuned by peek)
local function floorY(S, x, z) return H.ground(S, x, z, 6) end
local function kingSit(S, t, face)
  local kg = S.act("King"); if not kg then return end
  local hip = kg:GetAttribute("Hip") or 3
  kg:PivotTo(CF(HX, KSEAT + hip * 0.45, -31.2) * CFrame.Angles(0, rad(180), 0))
  M.idle(kg, t, 0.5)
  M.over(kg, {lh = {rad(84), 0, rad(-6)}, rh = {rad(84), 0, rad(6)}, lk = {rad(-80), 0, 0}, rk = {rad(-80), 0, 0}})
  if face then S.face(kg, face) end
  return kg
end
local function doorHead(S, pos)
  local w = S.act("DoorKnight"); if not w then return end
  local hd = w:FindFirstChild("Head"); if not hd then return end
  local want = pos or V3(HX, -400, 120)
  w:PivotTo(w:GetPivot() + (want - hd.Position))
  return w
end
local DOORHEAD = V3(HX, 9, 53)
local function hallBase(S, t, o)
  o = o or {}
  kingSit(S, t, o.kingFace or "smug")
  for i = 1, 8 do local m = S.act("Tro" .. i); if m then M.idle(m, t, i * 0.7) end end
  local dh = doorHead(S, o.head); if dh then visor(dh, t) end
end
local function heroHall(S, t, z, face, yaw)
  local h = S.act("Hero"); if not h then return end
  stand(S, h, HX, z or 8, yaw or 0, floorY(S, HX, z or 8))
  M.idle(h, t, 0.3); if face then S.hface(h, face) end
  return h
end
-- ===== ShotLib_E2: shots 21-40 (the king sends soldiers, the kneel, the armor, the duke's son and the glove, the ride up, ten steps) =====
local GY = H.GY
local SOL = {{4980, 22}, {4975, 32}, {4978, 44}, {5020, 22}, {5025, 32}, {5022, 44}, {4988, 16}, {5012, 16}, {5006, 19}}
local function chains(S, a) for i = 1, 8 do hideAll(S.act("Chain" .. i), a) end end
local function haul(S, t, i, m)
  M.idle(m, t, i * 0.6)
  M.over(m, {ls = {rad(75), 0, rad(-10)}, rs = {rad(75), 0, rad(10)}, le = {rad(30), 0, 0}, re = {rad(30), 0, 0}, waist = {rad(12 + 3 * sin(t * 5 + i)), 0, 0}})
end
local function solAll(S, t, fn) for i = 1, 9 do local m = S.act("Sol" .. i); if m then fn(i, m) end end end
local function kneeling(S, t, extra)
  local w = kn(S); M.idle(w, t, 0.2)
  local P = {kneel = 1, bow = 1}
  if extra then for kk, v in pairs(extra) do P[kk] = v end end
  kpose(S, w, P); visor(w, t)
  return w
end
local GLOVE = V3(5016, 0, 12)
local GLOVEROT = CFrame.Angles(0, rad(90), 0) * CFrame.Angles(0, 0, rad(-90))
local function gloveDown(S, wob)
  local g = fxf():FindFirstChild("GloveC")
  gloveAt(S, g, GLOVE.X, GLOVE.Z, GLOVEROT * CFrame.Angles(rad(wob or 0), 0, 0), 0, GY)
  return g
end
-- the drawbridge hand: the left arm lowers flat in front of me (u 0..1)
-- (solved by FK search: the gauntlet lies palm up on the cobbles at about (4991.6, 5.6, 21.4), fingers toward me)
local function bridgeP(u)
  return {kneel = 1, bow = 1, lean = 43 * u, drop = 2 * u, nx = 38 * u,
    lArm = {lerp(6, 116, u), lerp(0, 112, u), lerp(-6, -53, u), lerp(30, 13, u)}, extra = {lw = {0, rad(-13 * u), rad(84 * u)}}}
end

-- 21  30.50-32.30  "The king takes knights that rare."  the king on his castle wall points; soldiers stream out over the drawbridge
D(21, 30.50, 32.30, {pre = "k_after", need = {"King", "March1", "March10"}, update = function(t, k, S)
  local kg = S.act("King")
  M.idle(kg, t, 0.5); M.over(kg, {rs = {rad(115), 0, rad(-8)}, waist = {rad(-6), 0, 0}, neck = {rad(-6), 0, 0}}); S.face(kg, "angry")
  for i = 1, 10 do
    local m = S.act("March" .. i)
    if m then
      if not m:GetAttribute("BaseCF") then m:SetAttribute("BaseCF", m:GetPivot()) end
      local b = m:GetAttribute("BaseCF").Position
      local p1 = b + V3(14 + (i % 3) * 2, 0, 34)
      M.walk(m, t, 29.9 + (i % 4) * 0.1, 32.6, V3(b.X, 0, b.Z), V3(p1.X, 0, p1.Z), {run = true, a0 = 0.1, a1 = 0, y = b.Y, seed = i})
      S.face(m, "angry")
    end
  end
  local e = S.ease(k)
  return dutch(look(V3(7017 - 2 * e, 1.6, 36), V3(7005, 30, -26)), 10), 70, 0.0015
end})

-- 22  32.30-34.30  "A hundred soldiers ran in to chain it."  soldiers run into the square with chains, toward its legs
D(22, 32.30, 34.30, {need = {"Knight", "Sol1", "Sol9", "Chain1"}, update = function(t, k, S)
  doorSet(S, 0, 88); glow(S, 0); runes(S, 0.03)
  local w = kn(S); M.idle(w, t, 0.2); kpose(S, w, {}); visor(w, t)
  local track
  solAll(S, t, function(i, m)
    local s = SOL[i]
    local p1 = V3(s[1], 0, s[2]); local out = (p1 - V3(X0, 0, KZ)).Unit
    if not m:GetAttribute("BaseCF") then m:SetAttribute("BaseCF", m:GetPivot()) end
    local p0 = V3(s[1] < X0 and 4984 - (i % 3) or 5016 + (i % 3), 0, -22 - (i % 3) * 3)
    local pos = M.walk(m, t, 32.0 + (i % 3) * 0.1, 34.0, p0, p1, {run = true, a0 = 0, a1 = 0.2, y = m:GetAttribute("BaseCF").Y, seed = i})
    S.face(m, "angry")
    if i == 1 then track = pos end
    hideAll(S.act("Chain" .. i), t >= 34.0 and 0 or 1)
  end)
  heroDo(S, t, "shocked", nil, V3(X0 - 20, 3, 22), 0.5)
  town(S, t, "gasp", V3(X0, 10, KZ))
  local p = track or V3(SOL[1][1], 0, SOL[1][2])
  return look(p + V3(7, 2.6, -4), p + V3(4, 10, 22)), 62, 0.003
end})

-- 23  34.30-35.70  "In front of the whole town,"  high wide: chains looped round its legs, the town in a ring
D(23, 34.30, 35.70, {need = {"Knight", "Sol1", "Chain1"}, update = function(t, k, S)
  doorSet(S, 0, 88); glow(S, 0); runes(S, 0.03)
  local w = kn(S); M.idle(w, t, 0.2); kpose(S, w, {}); visor(w, t)
  solAll(S, t, function(i, m) haul(S, t, i, m); S.face(m, "angry") end)
  heroDo(S, t, "determined", nil, H.headPos(w), 0.8)
  town(S, t, "gasp", V3(X0, 20, KZ))
  local e = S.ease(k)
  return look(V3(X0 + 46 - 4 * e, 58, -6 + 2 * e), V3(X0, 10, KZ - 2)), 60, 0.001
end})

-- 24  35.70-36.70  "my knight knelt."  it drops to one knee; a ring of dust; the soldiers stagger
D(24, 35.70, 36.70, {need = {"Knight", "Sol1", "KneelDust"}, update = function(t, k, S)
  doorSet(S, 0, 88); glow(S, 0); runes(S, 0.03)
  local w = kn(S); M.idle(w, t, 0.2)
  local kk = ein(sm(35.8, 36.18, t))
  kpose(S, w, {kneel = kk, bow = sm(36.02, 36.5, t)}); visor(w, t)
  if t >= 36.18 and once(S, "kd") then S.emit("KneelDust", 110) end
  local hit = imp(t, 36.18, 5)
  solAll(S, t, function(i, m) if t < 36.18 then haul(S, t, i, m) else M.idle(m, t, i); M.over(m, {waist = {rad(-14), 0, 0}, ls = {rad(60), 0, rad(-30)}, rs = {rad(60), 0, rad(30)}}) end; S.face(m, t < 36.18 and "angry" or "shock") end)
  town(S, t, t > 36.2 and "gasp" or "neutral", V3(X0, 20, KZ))
  return look(V3(X0 + 16, 3, -4), V3(X0, 28, KZ - 4)), 66, 0.001 + 0.05 * hit
end})

-- 25  36.70-37.35  "To me."  over my shoulder: the bowed visor in front of me
D(25, 36.70, 37.35, {need = {"Knight", "Hero"}, update = function(t, k, S)
  local w = kneeling(S, t)
  chains(S, 1)
  local hp = H.headPos(w)
  heroDo(S, t, "shocked", nil, hp, 0.9)
  local e = S.ease(k)
  return look(V3(X0 + 1.9, 2.9, 10.4 + 0.4 * e), hp + V3(0, -2, 0)), 58, 0.001
end})

-- 26  37.35-38.75  "The soldiers did not kneel."  low: the soldiers stand firm, chests out
D(26, 37.35, 38.75, {need = {"Knight", "Sol4", "Sol5", "Sol6", "Sol8"}, update = function(t, k, S)
  kneeling(S, t); chains(S, 1)
  solAll(S, t, function(i, m) M.idle(m, t, i); M.over(m, {waist = {rad(9), 0, 0}, neck = {rad(10), 0, 0}, ls = {rad(-8), 0, rad(-10)}, rs = {rad(-8), 0, rad(10)}}); S.face(m, "smug") end)
  local e = S.ease(k)
  return look(V3(5009, 1.4, 21 + 1.5 * e), V3(5024, 5, 33)), 60, 0.001
end})

-- 27  38.75-39.75  "Their armor did."  every soldier yanked down to one knee at once (share moment)
D(27, 38.75, 39.75, {need = {"Knight", "Sol1", "Sol9"}, update = function(t, k, S)
  kneeling(S, t); chains(S, 1)
  local y = ein(sm(38.93, 39.05, t))
  solAll(S, t, function(i, m) M.idle(m, t, i); personKneel(m, y, nil, 1.6); S.face(m, y > 0.5 and "shock" or "smug") end)
  heroDo(S, t, y > 0.5 and "grin1" or "determined")
  town(S, t, y > 0.5 and "gasp" or "neutral", V3(X0, 3, 22))
  local hit = imp(t, 39.05, 7)
  return look(V3(X0 - 36, 12, 2), V3(X0 - 2, 2, 30)), 66 - 5 * hit, 0.001 + 0.03 * hit
end})

-- 28  39.75-41.40  "The soldiers were still inside it."  two soldiers stuck kneeling, shocked, arms pinned, wriggling
D(28, 39.75, 41.40, {need = {"Knight", "Sol1", "Sol7"}, focus = function() return 8 end, focusR = 6, far = 0.12, update = function(t, k, S)
  kneeling(S, t); chains(S, 1)
  solAll(S, t, function(i, m)
    M.idle(m, t, i); personKneel(m, 1, nil, 1.6)
    M.over(m, {ls = {rad(-12 + 8 * sin(t * 13 + i)), 0, rad(-8)}, rs = {rad(-12 + 8 * sin(t * 11 + i)), 0, rad(8)}, waist = {rad(-6 + 5 * sin(t * 9 + i)), rad(8 * sin(t * 7 + i)), 0}})
    S.face(m, "shock")
  end)
  stand(S, S.act("Bard"), 4968, 12, rad(40), GY); stand(S, S.act("Herald"), 4972, 52, rad(140), GY)
  local e = S.ease(k)
  return look(V3(4995.5 - e, 4.6, 29.5 - e), V3(4984, 1.8, 19)), 50, 0.001
end})

-- 29  41.40-42.65  "The duke's son shouted,"  the duke's son stamps and points at the knight
D(29, 41.40, 42.65, {need = {"Knight", "Prince", "Paladin"}, update = function(t, k, S)
  kneeling(S, t)
  solAll(S, t, function(i, m) M.idle(m, t, i); personKneel(m, 1, nil, 1.6); S.face(m, "shock") end)
  local pp = V3(5017, 0, 44)
  local pr = S.act("Prince"); stand(S, pr, pp.X, pp.Z, rad(64.8), GY)
  M.gesture(pr, t, "point", 41.45, {holdEnd = true})
  local st = max(0, sin((t - 41.4) * 11)) * sm(41.45, 41.6, t) * (1 - sm(42.3, 42.5, t))
  M.over(pr, {rh = {rad(40 * st), 0, 0}, rk = {rad(-50 * st), 0, 0}}); S.face(pr, "angry")
  local lp = V3(5021.5, 0, 46.5); local pal = S.act("Paladin"); stand(S, pal, lp.X, lp.Z, rad(64.8), GY); M.idle(pal, t, 1)
  town(S, t, "neutral", headOf(pr), {Prince = true})
  return dutch(look(V3(5012.6, 4.3, 38.6), headOf(pr) + V3(0, -0.6, 0)), -9), 50, 0.0015
end})

-- 30  42.65-44.30  "My father will buy that knight!"  close and low on the duke's son, the paladin behind him
D(30, 42.65, 44.30, {need = {"Knight", "Prince", "Paladin"}, focus = function() return 4.5 end, focusR = 3, far = 0.25, update = function(t, k, S)
  kneeling(S, t)
  solAll(S, t, function(i, m) M.idle(m, t, i); personKneel(m, 1, nil, 1.6) end)
  local e = S.ease(k)
  local cam = V3(5013.2, 3.3, 39.2):Lerp(V3(5013.9, 3.6, 40.0), e)
  local pp = V3(5017, 0, 44)
  local pr = S.act("Prince"); stand(S, pr, pp.X, pp.Z, yawTo(pp, cam) + rad(15), GY)
  M.idle(pr, t, 0.7); M.over(pr, {rs = {rad(70), 0, rad(-20)}, re = {rad(20), 0, 0}, neck = {rad(8), 0, 0}}); S.face(pr, "angry"); M.talk(pr, t, "Prince", 1.3)
  local lp = V3(5021.5, 0, 46.5); local pal = S.act("Paladin"); stand(S, pal, lp.X, lp.Z, yawTo(lp, cam), GY); M.idle(pal, t, 1)
  town(S, t, "neutral", headOf(pr), {Prince = true})
  return look(cam, headOf(pr) + V3(0, 0.2, 0)), 40, 0.0008
end})

-- 31  44.30-45.75  "I said, "Try it on.""  low on me, smug, the kneeling knight behind me
D(31, 44.30, 45.75, {need = {"Knight", "Hero"}, focus = function() return 7 end, focusR = 5, far = 0.12, update = function(t, k, S)
  kneeling(S, t)
  solAll(S, t, function(i, m) M.idle(m, t, i); personKneel(m, 1, nil, 1.6) end)
  local e = S.ease(k)
  local cam = V3(4994, 1.2, 8.6):Lerp(V3(4994.6, 1.3, 9.2), e)
  local hp = V3(X0, 0, 13)
  local h = S.act("Hero"); stand(S, h, hp.X, hp.Z, yawTo(hp, cam) + rad(28), GY)
  M.idle(h, t, 0.3); M.over(h, {neck = {rad(6), rad(-14), 0}}); heroTalk(S, h, t)
  town(S, t, "neutral", headOf(h))
  return look(cam, headOf(h) + V3(0.5, 2.2, 3)), 58, 0.0008
end})

-- 32  45.75-48.55  "He climbed into the giant glove and got lost in the thumb."  the gauntlet lies palm up; he walks in at the cuff
D(32, 45.75, 48.55, {need = {"Knight", "Prince"}, init = function(S) gloveFrom(S, kn(S)) end, update = function(t, k, S)
  kneeling(S, t, {rArm = {38, 0, 10, 40}})
  solAll(S, t, function(i, m) M.idle(m, t, i); personKneel(m, 1, nil, 1.6) end)
  local th = imp(t, 48.0, 5) * sin((t - 48.0) * 30)
  gloveDown(S, 3 * th)
  local pr = S.act("Prince")
  local pos = M.walk(pr, t, 45.8, 48.1, V3(5014, 0, -18), V3(5016, 0, 9), {a0 = 0.15, a1 = 0.0, y = GY + (pr and pr:GetAttribute("Hip") or 2.2)})
  S.face(pr, "smug")
  local inside = pos and sm(4, 8, pos.Z) or 0
  if pr then for _, d in ipairs(pr:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = inside end end end
  town(S, t, t > 47.3 and "smile" or "neutral", V3(5016, 3, 0), {Prince = true})
  heroDo(S, t, "grin1", nil, V3(5016, 3, 0), 0.6)
  local e = S.ease(k)
  return look(V3(5010 + e, 4.5, -16), V3(5016, 4, 10)), 58, 0.001
end})

-- 33  48.55-49.45  "He was fine."  he wobbles back out of the cuff, fine
D(33, 48.55, 49.45, {need = {"Knight", "Prince"}, focus = function() return 7 end, focusR = 5, far = 0.12, init = function(S) gloveFrom(S, kn(S)) end, update = function(t, k, S)
  kneeling(S, t, {rArm = {38, 0, 10, 40}})
  gloveDown(S, 0)
  local pr = S.act("Prince")
  M.walk(pr, t, 48.5, 49.3, V3(5016, 0, -6), V3(5015, 0, -13.5), {a0 = 0.2, a1 = 0.4, y = GY + (pr and pr:GetAttribute("Hip") or 2.2)})
  M.over(pr, {waist = {rad(-6), rad(10 * sin(t * 7)), rad(6 * sin(t * 5))}, neck = {rad(-6), rad(14 * sin(t * 6)), 0}}); S.face(pr, "deadpan")
  return look(V3(5009, 3.0, -20), V3(5015, 3.3, -12)), 46, 0.001
end})

-- 34  49.45-50.90  "Now the square laughed at him."  low wide: the whole square laughing at the duke's son by the glove
D(34, 49.45, 50.90, {need = {"Knight", "Prince"}, init = function(S) gloveFrom(S, kn(S)) end, update = function(t, k, S)
  kneeling(S, t, {rArm = {38, 0, 10, 40}})
  solAll(S, t, function(i, m) M.idle(m, t, i); personKneel(m, 1, nil, 1.6); S.face(m, "laugh") end)
  gloveDown(S, 0)
  local pp = V3(5015, 0, -14)
  for i, c in ipairs(H.CROWD) do
    local a = rad(-80 + (i - 1) * (160 / (#H.CROWD - 1)))
    local q = pp + V3(math.sin(a) * 11, 0, math.cos(a) * 11)
    stand(S, S.act(c[1]), q.X, q.Z, yawTo(q, pp), GY)
  end
  local pr = S.act("Prince"); stand(S, pr, pp.X, pp.Z, yawTo(pp, V3(5026, 0, -26)), GY)
  M.idle(pr, t, 0.7); M.over(pr, ARMSX); S.face(pr, "angry")
  town(S, t, "laugh", nil, {Prince = true})
  heroDo(S, t, "grin2", nil, headOf(pr), 0.6)
  local e = S.ease(k)
  return look(V3(5025 - e, 3.2, -24), V3(5014, 3.5, -10)), 62, 0.001
end})

-- 35  50.90-53.25  "The knight's other hand came down like a drawbridge."  worm's-eye: the left hand lowers flat in front of me
D(35, 50.90, 53.25, {need = {"Knight", "Hero"}, update = function(t, k, S)
  local w = kn(S); M.idle(w, t, 0.2)
  local u = S.ease(sm(51.0, 52.9, t))
  kpose(S, w, bridgeP(u)); visor(w, t)
  if t > 52.9 and once(S, "land35") then S.emit("KneelDust", 30) end
  heroDo(S, t, "shocked", nil, H.handPos(w, "L"), 0.8)
  town(S, t, "gasp", H.handPos(w, "L"))
  return look(V3(X0 + 7, 1.2, 4), V3(X0 - 6, 16, 22)), 74, 0.001 + 0.02 * imp(t, 52.9, 7)
end})

-- 36  53.25-54.55  "You would have climbed on too."  I run and hop onto the palm
D(36, 53.25, 54.55, {need = {"Knight", "Hero"}, update = function(t, k, S)
  local w = kn(S); M.idle(w, t, 0.2); kpose(S, w, bridgeP(1)); visor(w, t)
  local hand = w and w:FindFirstChild("LeftHand")
  local h = S.act("Hero"); local hip = h and h:GetAttribute("Hip") or 2.2
  local hpos = hand and hand.Position or V3(X0 - 8, 4, 20)
  local top = hand and topOf(hand) or 4
  local p0, p1 = V3(X0, 0, 13), V3(hpos.X + 1, 0, hpos.Z - 9.5)
  local yaw = yawTo(p0, V3(hpos.X, 0, hpos.Z))
  local pos
  if t < 53.95 then
    pos = M.walk(h, t, 53.3, 53.95, p0, p1, {run = true, a0 = 0.15, a1 = 0.1, y = GY + hip})
  else
    -- scramble up the fingers in pulls, then stand on the palm
    local u = clamp((t - 53.95) / 0.55, 0, 1)
    local s = u * 3; local st = math.floor(s); local f = s - st
    local v = math.min(1, (st + sm(0.1, 0.8, f)) / 3)
    local q = p1:Lerp(V3(hpos.X, 0, hpos.Z - 1.5), v)
    pos = q
    h:PivotTo(CF(q.X, lerp(GY + hip, top + hip - 0.3, v), q.Z) * CFrame.Angles(0, yaw, 0))
    local r = (u < 1) and sin(math.pi * f) or 0
    local alt = (st % 2 == 0) and 1 or -1
    M.idle(h, t, 0.3); M.over(h, {ls = {rad(130 + 30 * r * alt), 0, 0}, rs = {rad(130 - 30 * r * alt), 0, 0}, lh = {rad(50 * r), 0, 0}, lk = {rad(-60 * r), 0, 0}, rh = {rad(20 * r), 0, 0}, waist = {rad(-18 * (1 - v * 0.6)), 0, 0}})
  end
  if h then S.hface(h, "grin2") end
  town(S, t, "gasp", headOf(h))
  pos = pos or p0
  return look(V3(pos.X + 11, 4.5, pos.Z - 3), V3(pos.X - 3, 3.5, pos.Z + 5)), 64, 0.002
end})

-- 37  54.55-55.40  "So did I."  me sitting on the palm, grinning
D(37, 54.55, 55.40, {need = {"Knight", "Hero"}, focus = function() return 6 end, focusR = 4, far = 0.15, update = function(t, k, S)
  local w = kn(S); M.idle(w, t, 0.2); kpose(S, w, bridgeP(1)); visor(w, t)
  local h = S.act("Hero"); M.idle(h, t, 0.3)
  rideHand(S, h, w, "L", 0, true)
  if h then S.hface(h, "grin2") end
  local hc = h and h.Head.CFrame or CF(headOf(h))
  local e = S.ease(k)
  local lv = V3(hc.LookVector.X, 0, hc.LookVector.Z).Unit
  local rv = V3(-lv.Z, 0, lv.X)
  return look(hc.Position + lv * (5.6 - 0.5 * e) + rv * 1.8 - V3(0, 1.4, 0), hc.Position + V3(0, 0.4, 0)), 50, 0.0008
end})

-- 38  55.40-57.80  "From up there, my town looked like a toy."  the hand rises; the square far below like a toy
D(38, 55.40, 57.80, {need = {"Knight", "Hero"}, update = function(t, k, S)
  local w = kn(S); M.idle(w, t, 0.2)
  local u = S.ease(sm(55.4, 57.5, t))
  local B = bridgeP(1)
  kpose(S, w, {kneel = 1 - u, bow = 1 - u, lean = B.lean * (1 - u), drop = B.drop * (1 - u), nx = B.nx * (1 - u),
    lArm = {lerp(116, 78, u), lerp(112, 0, u), lerp(-53, 14, u), lerp(13, 70, u)}, extra = {lw = {0, rad(-13 * (1 - u)), rad(84 * (1 - u))}}}); visor(w, t)
  local h = S.act("Hero"); M.idle(h, t, 0.3)
  rideHand(S, h, w, "L", 0, true)
  if h then S.hface(h, "grin2") end
  town(S, t, "cheer", headOf(h))
  local hc = h and h.Head.CFrame or CF(headOf(h))
  local lv = V3(hc.LookVector.X, 0, hc.LookVector.Z).Unit
  local rv = V3(-lv.Z, 0, lv.X)
  local cam = hc.Position - lv * 4.5 + rv * 2 + V3(0, 3.4, 0)
  if w then
    local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {w}
    local o = hc.Position + V3(0, 1.2, 0)
    local hit = workspace:Raycast(o, cam - o, rp)
    if hit then cam = o + (hit.Position - o) * 0.85 end
  end
  return look(cam, hc.Position + lv * 30 - V3(0, 30, 0)), 66, 0.0015
end})

-- 39  57.80-58.90  "Ten steps later,"  sunset: the knight striding across the valley toward the king's castle
D(39, 57.80, 58.90, {pre = "k_sunset", need = {"Knight"}, update = function(t, k, S)
  local w = kn(S)
  local base = w and w:GetAttribute("Stand") or 50
  M.walk(w, t, 57.3, 59.4, V3(7000, 0, 380), V3(7000, 0, 290), {a0 = 0, a1 = 0, y = base, vAnim = 11.4 * 14})
  if w then H.kpose(M, w, {lArm = {78, 0, 14, 70}}) end
  visor(w, t)
  local ph = (t - 57.3) * 2.0
  local sh = 0.004 * abs(sin(ph * math.pi))
  return look(V3(7062, 38, 540), V3(7000, 60, -60)), 52, 0.001 + sh
end})

-- 40  58.90-60.15  "I was in the king's hall,"  I walk in through the heralds' door
D(40, 58.90, 60.15, {pre = "k_hall", need = {"Hero", "King", "Tro1"}, update = function(t, k, S)
  hallBase(S, t)
  local h = S.act("Hero"); local hip = h and h:GetAttribute("Hip") or 2.2
  M.walk(h, t, 58.6, 60.4, V3(HX, 0, 44), V3(HX, 0, 30), {a0 = 0, a1 = 0.2, y = floorY(S, HX, 36) + hip})
  if h then S.hface(h, "determined") end
  local e = S.ease(k)
  return look(V3(HX + 0.8, 1.6, 22 - e), V3(HX, 4.5, 40)), 54, 0.001
end})
return L
