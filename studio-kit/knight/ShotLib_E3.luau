-- ReplicatedStorage.ShotLib_E3 (Claude, 12-09): "THE EMPTY KNIGHT KNELT TO ME."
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
  if g then g.Transparency = 1 - 0.32 * a; local l = g:FindFirstChildOfClass("SurfaceLight"); if l then l.Brightness = 0.9 * a end end
  local dm = workspace:FindFirstChild("Stage") and workspace.Stage:FindFirstChild("DoorMotes", true); if dm and dm:IsA("ParticleEmitter") then dm.Rate = 30 * a end
  local ml = d:FindFirstChild("MouthLight"); local pl = ml and ml:FindFirstChildOfClass("PointLight"); if pl then pl.Brightness = 1.0 * a end
  local hz = d:FindFirstChild("Haze"); if hz then hz.Transparency = noHaze and 1 or (1 - 0.08 * a) end
  local hz2 = d:FindFirstChild("Haze2"); if hz2 then hz2.Transparency = noHaze and 1 or (1 - 0.12 * a) end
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
-- ===== ShotLib_E3: shots 41-61 (the king's hall, KNIGHT 1 OF 1, the knocks, the king's knight, the visor) =====
local GOLD = C3(255, 200, 90)
local function heroGlow(S, h, a)
  if not h then return end
  local ut = h:FindFirstChild("UpperTorso"); if not ut then return end
  local pl = ut:FindFirstChild("KGlow")
  if not pl then pl = Instance.new("PointLight"); pl.Name = "KGlow"; pl.Color = GOLD; pl.Range = 16; pl.Shadows = false; pl.Parent = ut end
  pl.Brightness = 1.0 * a
end
local function htag(S, h, t, ts)
  local show = sm(ts, ts + 0.12, t)
  H.tag(S, "HTag", headOf(h) + V3(0, 3.6, 0), show, imp(t, ts + 0.12, 8))
  return show
end
local function trophyTurn(S, t, ts, target, kneel, kts)
  for i = 1, 8 do
    local m = S.act("Tro" .. i)
    if m then
      if kneel then personKneel(m, ein(sm(kts + i * 0.04, kts + 0.14 + i * 0.04, t)), nil, 1.5) end
      local a = ts and sm(ts + i * 0.09, ts + 0.14 + i * 0.09, t) or 1
      M.lookAt(m, target, a)
    end
  end
end
-- the finale: the king's knight rises with the castle on its head (e 0..1); returns the castle lift
local function giant(S, e)
  local g = S.act("KingKnight"); if not g then return 0 end
  local hip = g:GetAttribute("Hip") or 412
  local stand = hip - 0.3
  local py = stand - 690 * (1 - e)
  g:PivotTo(CF(7000, py, -95) * CFrame.Angles(0, rad(180), 0))
  -- the castle IS its helmet: hide the bare head and seat the castle on the neck
  local hd = g:FindFirstChild("Head")
  if hd and hd.LocalTransparencyModifier < 1 then
    hd.LocalTransparencyModifier = 1
    for _, d in ipairs(hd:GetDescendants()) do if d:IsA("Decal") then d.Transparency = 1 end end
  end
  local neck = (hd and hd.Position.Y - hd.Size.Y / 2) or (py + 143)
  local dy = max(0, neck - 6)
  H.castleLift(dy)
  local ride = S.act("CastleRide")
  if ride then
    if not ride:GetAttribute("BaseCF") then ride:SetAttribute("BaseCF", ride:GetPivot()) end
    ride:PivotTo(ride:GetAttribute("BaseCF") + V3(0, dy, 0))
  end
  return dy
end
local function visorOpen(S, o, dy)
  local ride = S.act("CastleRide"); local pl = ride and ride:FindFirstChild("VisorPlate"); if not pl then return end
  if not pl:GetAttribute("BaseCF") then pl:SetAttribute("BaseCF", pl:GetPivot() - V3(0, dy, 0)) end
  pl:PivotTo(pl:GetAttribute("BaseCF") + V3(0, dy + 47 * o, 0))
end
local function eyes(S, a)
  local ride = S.act("CastleRide"); if not ride then return end
  for _, n in ipairs({"EyeL", "EyeR"}) do
    local e = ride:FindFirstChild(n)
    if e then e.Transparency = 1 - a; local l = e:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 6 * a end end
  end
end
local KHOLD = {lArm = {78, 0, 14, 70}}
local function mine(S, t, P)
  local w = kn(S); if not w then return end
  M.idle(w, t, 0.2); kpose(S, w, P or KHOLD, 7000, 230, 0); visor(w, t)
  local h = S.act("Hero"); if h then M.idle(h, t, 0.3); rideHand(S, h, w, "L", 0, true); S.hface(h, "determined") end
  return w, h
end
local function swordTo(S, w)
  local sw = S.act("Sword"); local hand = w and w:FindFirstChild("RightHand"); if not (sw and hand) then return end
  sw:PivotTo(hand.CFrame * CFrame.Angles(rad(-90), 0, 0) * CF(0, -8.7, 0))
  return sw
end

-- 41  60.15-62.55  "full of rare knights lined up like trophies."  from the rafters: the nave lined with knights on pedestals
D(41, 60.15, 62.55, {pre = "k_hall", need = {"Hero", "King", "Tro8"}, update = function(t, k, S)
  hallBase(S, t)
  local h = S.act("Hero"); local hip = h and h:GetAttribute("Hip") or 2.2
  M.walk(h, t, 59.4, 62.9, V3(HX, 0, 40), V3(HX, 0, 14), {a0 = 0, a1 = 0.2, y = floorY(S, HX, 30) + hip})
  if h then S.hface(h, "determined") end
  local e = S.ease(k)
  return look(V3(HX + 7, 21, 22):Lerp(V3(HX + 7, 23, 34), e), V3(HX, 2, -14)), 64, 0.001
end})

-- 42  62.55-63.55  "The king laughed."  low and tilted: the king laughing on his throne
D(42, 62.55, 63.55, {pre = "k_hall", need = {"King", "Hero"}, update = function(t, k, S)
  hallBase(S, t, {kingFace = "laugh"})
  local kg = S.act("King"); M.over(kg, {waist = {rad(8 + 5 * sin(t * 14)), 0, 0}, neck = {rad(14), 0, 0}, ls = {rad(30), 0, rad(-20)}, rs = {rad(30), 0, rad(20)}})
  heroHall(S, t, 8, "overlooked")
  local e = S.ease(k)
  return dutch(look(V3(HX + 3.5, 3.0, -23.5 - e), headOf(kg) + V3(0, 0.5, 0)), 10), 50, 0.001
end})

-- 43  63.55-65.05  ""That isn't a knight, boy."  close and low on the king
D(43, 63.55, 65.05, {pre = "k_hall", need = {"King"}, focus = function() return 6 end, focusR = 4, far = 0.2, update = function(t, k, S)
  hallBase(S, t, {kingFace = "smug"})
  local kg = S.act("King"); M.over(kg, {rs = {rad(40), 0, rad(-10)}, re = {rad(50), 0, 0}}); M.talk(kg, t, "King", 1.2)
  local hd = headOf(kg)
  local e = S.ease(k)
  return look(hd + V3(1.6, -1.2, 5.6 - 0.5 * e), hd + V3(0, 0.2, 0)), 38, 0.0008
end})

-- 44  65.05-68.60  "It's empty armor, waiting a thousand years for the knight it fits."  from behind the throne, past the king, to me; the visor fills the doorway
D(44, 65.05, 68.60, {pre = "k_hall", need = {"King", "Hero", "DoorKnight"}, update = function(t, k, S)
  hallBase(S, t, {kingFace = "smug", head = DOORHEAD})
  local kg = S.act("King"); M.over(kg, {rs = {rad(55), 0, rad(-14)}, re = {rad(30), 0, 0}}); M.talk(kg, t, "King", 1.2)
  heroHall(S, t, 8, "overlooked")
  local e = S.ease(k)
  return look(V3(HX + 3.2, 10.2, -36.6):Lerp(V3(HX + 2.6, 9.6, -35.4), e), V3(HX, 6, 30)), 48, 0.0008
end})

-- 45  68.60-69.60  "I looked around."  close on me, unsure; the hall silent
D(45, 68.60, 69.60, {pre = "k_hall", need = {"Hero", "DoorKnight"}, focus = function() return 4.5 end, focusR = 3, far = 0.25, update = function(t, k, S)
  hallBase(S, t, {head = DOORHEAD})
  local h = heroHall(S, t, 8, "hurt")
  if h then M.over(h, {neck = {rad(-6), rad(40 * sin((t - 68.6) * 3.2)), 0}}) end
  local hd = headOf(h)
  return look(hd + V3(0.7, -0.3, -4.6), hd), 44, 0.0008
end})

-- 46  69.60-71.85  "Every helmet in the hall had turned to me."  low orbit: every trophy knight's head snaps round to me
D(46, 69.60, 71.85, {pre = "k_hall", need = {"Hero", "Tro1", "Tro8", "DoorKnight"}, update = function(t, k, S)
  hallBase(S, t, {head = DOORHEAD})
  local h = heroHall(S, t, 8, "shocked")
  trophyTurn(S, t, 69.9, headOf(h))
  local e = S.ease(k)
  local phi = rad(lerp(150, 215, e))
  local c = V3(HX, 0, 8)
  return look(c + V3(9 * sin(phi), 1.5, 9 * cos(phi)), c + V3(0, 6.5, 0)), 66, 0.001
end})

-- 47  71.85-73.60  "A word lit up over my head."  the camera rises round me as a gold word lights over my head
D(47, 71.85, 73.60, {pre = "k_hall", need = {"Hero", "HTag", "DoorKnight"}, update = function(t, k, S)
  hallBase(S, t, {head = DOORHEAD})
  local h = heroHall(S, t, 8, "shocked")
  trophyTurn(S, t, nil, headOf(h))
  local show = htag(S, h, t, 72.1)
  heroGlow(S, h, show)
  local e = S.ease(k)
  local hd = headOf(h)
  return look(hd + V3(lerp(5.5, 3.5, e), lerp(-2.6, 5.5, e), lerp(-6.5, -7.2, e)), hd + V3(0, 1.5 + 1.5 * e, 0)), 54, 0.001
end})

-- 48  73.60-75.45  "Knight. One of one."  low on me, lit gold, the word above me (KNIGHT / ONE OF ONE)
D(48, 73.60, 75.45, {pre = "k_hall", need = {"Hero", "HTag", "DoorKnight"}, update = function(t, k, S)
  hallBase(S, t, {head = DOORHEAD})
  local h = heroHall(S, t, 8, "powered")
  trophyTurn(S, t, nil, headOf(h))
  htag(S, h, t, -1); heroGlow(S, h, 1)
  local e = S.ease(k)
  return look(V3(HX + 0.8, 1.2, 2.0 - 0.6 * e), V3(HX, 6.8, 8)), 54, 0.001
end})

-- 49  75.45-77.45  "Every trophy knelt. To me."  high orbit: every trophy knight drops to one knee at once
D(49, 75.45, 77.45, {pre = "k_hall", need = {"Hero", "HTag", "Tro1", "Tro8", "DoorKnight"}, update = function(t, k, S)
  hallBase(S, t, {head = DOORHEAD, kingFace = "shock"})
  local h = heroHall(S, t, 8, "grin2")
  trophyTurn(S, t, nil, headOf(h), true, 75.6)
  htag(S, h, t, -1); heroGlow(S, h, 1)
  local e = S.ease(k)
  local phi = rad(lerp(35, 58, e))
  local c = V3(HX, 0, 8)
  return look(c + V3(22 * sin(phi), 21, 22 * cos(phi)), c + V3(0, 2, -4)), 60, 0.001 + 0.012 * imp(t, 75.75, 8)
end})

-- 50  77.45-78.95  "The king stopped laughing."  high angle on the king, his face falling
D(50, 77.45, 78.95, {pre = "k_hall2", need = {"King"}, update = function(t, k, S)
  hallBase(S, t, {kingFace = "shock"})
  local kg = S.act("King"); M.over(kg, {waist = {rad(-4), 0, 0}, neck = {rad(-10), 0, 0}})
  local hd = headOf(kg)
  local e = S.ease(k)
  return look(hd + V3(0.9, 3.4 - 0.7 * e, 6.4 - 1.4 * e), hd + V3(0, -0.3, 0)), 46, 0.0008
end})

-- 51  78.95-80.40  "You only get one knock."  slow tilted push on the king's hand over the arm of his throne
D(51, 78.95, 80.40, {pre = "k_hall2", need = {"King"}, focus = function() return 6 end, focusR = 4, far = 0.2, update = function(t, k, S)
  hallBase(S, t, {kingFace = "angry"})
  local kg = S.act("King"); M.over(kg, {rs = {rad(28), 0, rad(-6)}, re = {rad(50), 0, 0}})
  local hand = kg and kg:FindFirstChild("RightHand")
  local hp = hand and hand.Position or V3(HX - 2, 5, -30)
  local e = S.ease(k)
  return dutch(look(hp + V3(lerp(-6.5, -4.6, e), lerp(2.4, 1.6, e), lerp(4.5, 3.2, e)), hp), 12), 44, 0.0006
end})

-- 52  80.40-82.80  "The king knocked twice, on his own throne."  two knocks; gold rings run out through the floor; dust falls from the vault
local KNOCKS = {81.45, 81.95}
D(52, 80.40, 82.80, {pre = "k_hall2", need = {"King"}, init = function(S)
  local f = fxf()
  local p = Instance.new("Part"); p.Name = "VaultDust"; p.Anchored = true; p.CanCollide = false; p.Transparency = 1; p.Size = V3(40, 1, 60); p.CFrame = CF(HX, 38, -8); p.Parent = f
  local pe = Instance.new("ParticleEmitter"); pe.Rate = 0; pe.Color = ColorSequence.new(C3(200, 186, 160)); pe.Size = NumberSequence.new(1.2, 3)
  pe.Transparency = NumberSequence.new(0.5, 1); pe.Lifetime = NumberRange.new(2, 3.5); pe.Speed = NumberRange.new(2, 5); pe.Acceleration = V3(0, -8, 0)
  pe.EmissionDirection = Enum.NormalId.Bottom; pe.SpreadAngle = Vector2.new(20, 20); pe.Parent = p
  for i = 1, 2 do
    local r = Instance.new("Folder"); r.Name = "Ring" .. i; r.Parent = f
    for j = 1, 36 do
      local sgm = Instance.new("Part"); sgm.Name = "S" .. j; sgm.Anchored = true; sgm.CanCollide = false; sgm.CanQuery = false; sgm.CastShadow = false
      sgm.Material = Enum.Material.Neon; sgm.Color = GOLD; sgm.Transparency = 1; sgm.Size = V3(0.45, 0.12, 1); sgm.Parent = r
    end
  end
end, update = function(t, k, S)
  hallBase(S, t, {kingFace = "angry"})
  local kg = S.act("King")
  local lift = 0
  for _, tk in ipairs(KNOCKS) do local u = clamp((t - (tk - 0.22)) / 0.22, 0, 1); lift = max(lift, sin(math.pi * u)) end
  M.over(kg, {rs = {rad(28 + 30 * lift), 0, rad(-6)}, re = {rad(50 + 25 * lift), 0, 0}})
  local f = fxf()
  local fy = floorY(S, HX, -26)
  local sh = 0
  for i, tk in ipairs(KNOCKS) do
    if t >= tk and once(S, "kn" .. i) then local d = f:FindFirstChild("VaultDust"); if d then d.ParticleEmitter:Emit(60) end end
    local r = f:FindFirstChild("Ring" .. i)
    if r then
      local u = clamp((t - tk) / 0.9, 0, 1)
      local rr = 2 + 46 * eout(u)
      local tr = (t < tk) and 1 or (0.3 + 0.7 * u)
      for j, sgm in ipairs(r:GetChildren()) do
        local a = (j - 1) / 36 * 2 * math.pi
        local pos = V3(HX + math.cos(a) * rr, fy + 0.1, -31 + math.sin(a) * rr)
        sgm.Size = V3(0.45, 0.12, 2 * math.pi * rr / 36 * 1.04)
        sgm.CFrame = CFrame.lookAt(pos, pos + V3(-math.sin(a), 0, math.cos(a)))
        sgm.Transparency = tr
      end
    end
    sh += 0.04 * imp(t, tk, 7)
  end
  return look(V3(HX + 6, 1.4, -17.5), V3(HX, 6, -32)), 56, 0.0008 + sh
end})

-- 53  82.80-84.55  "My armor lifted me clear."  the knight's giant hand comes in through the heralds' door and scoops me out
D(53, 82.80, 84.55, {pre = "k_hall", need = {"Hero", "Arm", "King"}, update = function(t, k, S)
  hallBase(S, t, {kingFace = "shock"})
  local w = S.act("Arm")
  local hz = 13
  local a = sm(82.85, 83.5, t); local b = sm(83.75, 84.5, t)
  local hd = V3(HX, 6.5, 64):Lerp(V3(HX, 4.2, hz + 3), eout(a)):Lerp(V3(HX, 7.5, 66), ein(b))
  if w then
    M.idle(w, t, 0.4)
    M.over(w, {rs = {rad(88), 0, rad(-4)}, re = {rad(8), 0, 0}, ls = {rad(10), 0, rad(-8)}, root = CFrame.new()})
    local hand = w:FindFirstChild("RightHand")
    if hand then w:PivotTo(w:GetPivot() + (hd - hand.Position)) end
    visor(w, t)
  end
  local h = S.act("Hero")
  if t < 83.55 then
    heroHall(S, t, hz, t < 83.0 and "shocked" or "grin1", rad(180))
  else
    M.idle(h, t, 0.3); rideHand(S, h, w, "R", rad(180), true); S.hface(h, "grin2")
  end
  trophyTurn(S, t, nil, headOf(h))
  return look(V3(HX + 7, 1.6, -4), V3(HX + 0.5, 5, 22)), 58, 0.002
end})

-- 54  84.55-86.40  "The hill under his castle stood up."  extreme wide at sunset: the ground bursts and the castle rises
D(54, 84.55, 86.40, {pre = "k_sunset", need = {"KingKnight", "CastleRide", "Knight", "RiseDust"}, settle = 5, update = function(t, k, S)
  local e = S.ease(sm(84.7, 86.25, t))
  local dy = giant(S, e)
  local A = game.Lighting:FindFirstChildOfClass("Atmosphere"); if A then A.Density = 0.16 end
  if t >= 84.7 and once(S, "rise") then S.emit("RiseDust", 220); S.rate("RiseDust", 40) end
  mine(S, t)
  local rum = sm(84.6, 84.8, t)
  return look(V3(7090 - 8 * e, 300, 330 + 12 * e), V3(7000, 40 + 0.8 * dy, -40)), 62, 0.002 + 0.008 * rum * (1 - 0.6 * e)
end})

-- 55  86.40-87.85  "His castle was a helmet,"  low, pulling back from its chest: the castle sits on a giant gold head
D(55, 86.40, 87.85, {pre = "k_sunset", need = {"KingKnight", "CastleRide", "Knight"}, settle = 5, update = function(t, k, S)
  local dy = giant(S, 1)
  mine(S, t)
  local e = S.ease(k)
  return look(V3(7060, 470, 25):Lerp(V3(7110, 430, 235), e), V3(7000, dy - 20, -95)), 58, 0.001
end})

-- 56  87.85-90.00  "on a knight ten times bigger than mine."  from behind my knight: small, in front of the gold giant (share moment)
D(56, 87.85, 90.00, {pre = "k_sunset", need = {"KingKnight", "CastleRide", "Knight"}, settle = 5, update = function(t, k, S)
  giant(S, 1)
  mine(S, t)
  local e = S.ease(k)
  return look(V3(7070 - 8 * e, 16, 470 - 10 * e), V3(7000, 300, -95)), 64, 0.001
end})

-- 57  90.00-91.35  "My armor did not kneel."  low: my knight plants its feet, me in its hand
D(57, 90.00, 91.35, {pre = "k_sunset", need = {"KingKnight", "Knight", "StompDust"}, settle = 5, update = function(t, k, S)
  giant(S, 1)
  local st = sm(90.05, 90.3, t)
  mine(S, t, {lArm = {78, 0, 14, 70}, extra = {lh = {0, 0, rad(-12 * st)}, rh = {0, 0, rad(12 * st)}}, drop = 2 * st})
  if t >= 90.3 and once(S, "stomp") then S.emit("StompDust", 80) end
  local e = S.ease(k)
  return look(V3(7028, 2.5, 198 + 2 * e), V3(7000, 55, 232)), 62, 0.001 + 0.03 * imp(t, 90.3, 6)
end})

-- 58  91.35-92.50  "It drew its sword."  low side: the sword sweeps up to guard, a glint runs along it
D(58, 91.35, 92.50, {pre = "k_sunset", need = {"KingKnight", "Knight", "Sword"}, settle = 5, update = function(t, k, S)
  giant(S, 1)
  local u = S.ease(sm(91.4, 92.05, t))
  local w = mine(S, t, {lArm = {78, 0, 14, 70}, rArm = {lerp(-10, 118, u), 0, lerp(8, -22, u), lerp(10, 42, u)}, extra = {lh = {0, 0, rad(-12)}, rh = {0, 0, rad(12)}}, drop = 2})
  local sw = swordTo(S, w)
  if sw then
    local f = fxf(); local gl = f:FindFirstChild("Glint")
    if not gl then gl = Instance.new("Part"); gl.Name = "Glint"; gl.Anchored = true; gl.CanCollide = false; gl.Shape = Enum.PartType.Ball; gl.Material = Enum.Material.Neon; gl.Color = C3(255, 255, 240); gl.Parent = f end
    local g = imp(t, 92.1, 5) * sm(92.05, 92.12, t)
    local tip = sw:GetPivot() * CF(0, lerp(20, 64, sm(92.1, 92.35, t)), 0)
    gl.CFrame = CF(tip.Position); gl.Size = V3(1, 1, 1) * (0.5 + 5 * g); gl.Transparency = 1 - 0.9 * g
  end
  return look(V3(7048, 3, 248), V3(7000, 62, 228)), 58, 0.001
end})

-- 59  92.50-94.60  "Then the king's knight opened its visor."  slow push on the castle gate: the visor plate lifts, dark inside
D(59, 92.50, 94.60, {pre = "k_sunset", need = {"KingKnight", "CastleRide"}, settle = 5, update = function(t, k, S)
  local dy = giant(S, 1)
  visorOpen(S, S.ease(sm(92.8, 94.3, t)), dy); eyes(S, 0)
  local e = S.ease(k)
  return look(V3(7000, 26 + dy, lerp(150, 80, e)), V3(7000, 22 + dy, -24)), 40, 0.0006
end})

-- 60  94.60-95.60  "Mine was empty."  close on my knight's dark visor, soft cyan glow
D(60, 94.60, 95.60, {pre = "k_sunset", need = {"Knight", "Sword"}, settle = 4, focus = function() return 18 end, focusR = 8, far = 0.08, update = function(t, k, S)
  giant(S, 1)
  local w = mine(S, t, {lArm = {78, 0, 14, 70}, rArm = {118, 0, -22, 42}, extra = {lh = {0, 0, rad(-12)}, rh = {0, 0, rad(12)}}, drop = 2})
  swordTo(S, w)
  local hd = H.headPos(w)
  local e = S.ease(k)
  return look(hd + V3(lerp(4, 2, e), -3, -lerp(50, 42, e)), hd + V3(0, -2, 0)), 36, 0.0006
end})

-- 61  95.60-96.54  "His wasn't."  crash zoom: two gold eyes open inside the gate. Hard cut.
D(61, 95.60, 96.54, {pre = "k_sunset", need = {"KingKnight", "CastleRide"}, settle = 5, update = function(t, k, S)
  local dy = giant(S, 1)
  visorOpen(S, 1, dy); eyes(S, sm(95.78, 95.95, t))
  local z = eout(sm(95.62, 96.0, t))
  return look(V3(7000, 20 + dy, lerp(120, 34, z)), V3(7000, 18 + dy, -27.5)), lerp(46, 26, z), 0.001 + 0.01 * imp(t, 95.85, 6)
end})
return L
