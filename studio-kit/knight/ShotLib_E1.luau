-- ReplicatedStorage.ShotLib_E1 (Claude, 12-09): "THE EMPTY KNIGHT KNELT TO ME."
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
-- ===== ShotLib_E1: shots 1-20 (the square: the Iron Door, the squires, the paladin, my helmet, the Empty Knight builds itself) =====
local GY = H.GY
local function hipOf(m, d) return m and m:GetAttribute("Hip") or d or 3 end
-- the helmet rolling on its side (u 0..1 from the door crack to my boots)
local HP0, HP1, HR = V3(X0 + 0.5, 0, DZ + 2), V3(X0 + 1.8, 0, DZ - 10.6), 1.15
local function helmAt(S, u, wob)
  local helm = S.act("Helm")
  local p = HP0:Lerp(HP1, u)
  if not helm then return V3(p.X, GY + HR, p.Z) end
  local dist = (p - HP0).Magnitude
  helm.CFrame = CF(p.X, GY + HR, p.Z) * CFrame.Angles(-dist / HR + (wob or 0), 0, 0) * CFrame.Angles(0, 0, rad(90))
  return V3(p.X, GY + HR, p.Z)
end

-- 1  0.00-0.87  "In this town,"  FRAME 0 (flash-forward): the Empty Knight towering over the square, rainbow 1 IN 10,000,000 over it, me tiny at its feet
D(1, 0.00, 0.87, {need = {"Knight", "KTag", "Hero"}, update = function(t, k, S)
  local sky = game.Lighting:FindFirstChildOfClass("Sky"); if sky then sky.SunAngularSize = 0 end
  local w = kn(S); M.idle(w, t, 0.2); kpose(S, w, {}); visor(w, t)
  local hp = H.headPos(w)
  local tp = hp + V3(0, 25, 0)
  H.tag(S, "KTag", tp, 1, 0)
  heroDo(S, t, "determined", nil, hp, 0.9)
  town(S, t, "gasp", hp)
  local e = eout(k)
  local cam = V3(X0 + 5, 15, -25):Lerp(V3(X0 + 3, 16, -19), e)
  return look(cam, V3(X0, 57, KZ)), lerp(100, 96, e), 0.002
end})

-- 2  0.87-1.94  "when you turn ten,"  bird's-eye whip down from over the fountain: the line of kids at the door
D(2, 0.87, 1.94, {need = {"IronDoor", "Mira"}, update = function(t, k, S)
  local sky = game.Lighting:FindFirstChildOfClass("Sky"); if sky then sky.SunAngularSize = 14 end
  doorSet(S, 0); glow(S, 0); runes(S, 0.55)
  town(S, t, "smile", V3(X0, 18, DZ))
  local e = eout(k * 1.8)
  local cam = V3(X0 - 9 * (1 - e), lerp(34, 26, e), lerp(18, 24, e))
  return look(cam, V3(X0, 6, DZ - 6)), 58, 0.002
end})

-- 3  1.94-3.60  "the Iron Door gives you a knight."  Finn knocks; runes run round the ring; the door opens a crack, gold light
D(3, 1.94, 3.60, {need = {"IronDoor", "TownKidFinn", "Squire1"}, update = function(t, k, S)
  local finn = S.act("TownKidFinn"); stand(S, finn, X0 + 3, DZ - 4.5, rad(180), GY)
  stand(S, S.act("TownKidPip"), 4988, 46, rad(160), GY); stand(S, S.act("Mira"), 4984.5, 47.5, rad(160), GY)
  M.idle(finn, t, 0.4); knock(finn, t, 2.15, 2.7); S.face(finn, t < 3.0 and "determined" or "open")
  local wv = sm(2.5, 3.2, t)
  runes(S, 0.5, wv, (wv > 0 and wv < 1) and 1 or 0)
  local o = sm(3.0, 3.55, t); doorSet(S, 16 * o); glow(S, 0.8 * o)
  if t > 3.0 and once(S, "fl3") then S.emit("DoorFlash", 24) end
  local sq = S.act("Squire1"); stand(S, sq, X0 + 1, DZ + 14, 0, GY)
  town(S, t, "smile", V3(X0, 18, DZ), {TownKidFinn = true})
  local e = S.ease(k)
  return look(V3(X0 + 12 - e, 3.2, DZ - 18 + 0.5 * e), V3(X0 + 1, 11, DZ)), 70, 0.001
end})

-- 4  3.60-5.20  "Most kids get a tin squire."  a tin squire clanks out of the light to Finn; Finn cheers
D(4, 3.60, 5.20, {need = {"IronDoor", "TownKidFinn", "Squire1"}, update = function(t, k, S)
  doorSet(S, 72); glow(S, 0.85); runes(S, 0.6)
  local finn = S.act("TownKidFinn"); stand(S, finn, X0 - 2.5, DZ - 12.5, rad(150), GY)
  stand(S, S.act("TownKidPip"), 5010.5, 47, rad(200), GY); stand(S, S.act("Mira"), 5014.5, 48.5, rad(200), GY)
  stand(S, S.act("TownKidNell"), 4993, 48, rad(170), GY)
  local sq = S.act("Squire1")
  local pos = M.walk(sq, t, 3.6, 4.75, V3(X0 + 1, 0, DZ + 9), V3(X0 + 1, 0, DZ - 11.5), {a0 = 0.1, a1 = 0.3, y = GY + hipOf(sq, 2.5)})
  local arrive = sm(4.55, 4.8, t)
  M.idle(finn, t, 0.4)
  if arrive > 0 then local b = sin(t * 12); M.over(finn, {ls = {rad((160 + 12 * b) * arrive), 0, rad(-16)}, rs = {rad((160 - 12 * b) * arrive), 0, rad(16)}}) end
  S.face(finn, arrive > 0.3 and "open" or "smile")
  town(S, t, "smile", V3(X0 + 1, 3, DZ - 8), {TownKidFinn = true})
  local sz = pos and pos.Z or DZ
  local e = S.ease(k)
  return look(V3(X0 + 4, 2.2, 39 + 2 * e), V3(X0 + 0.5, 3.4, DZ + 4)), 56, 0.002
end})

-- 5  5.20-6.05  "One in two."  the row of kids with their squires, grey 1 IN 2 tags popping down the line
D(5, 5.20, 6.05, {need = {"IronDoor", "Squire1", "STag1", "STag4"}, update = function(t, k, S)
  doorSet(S, 0); glow(S, 0); runes(S, 0.55)
  town(S, t, "smile")
  for i = 1, 4 do
    local sq = S.act("Squire" .. i); if sq then M.idle(sq, t, i) end
    local ts = 5.25 + (i - 1) * 0.12
    H.tag(S, "STag" .. i, headOf(sq) + V3(0, 2.2, 0), sm(ts, ts + 0.1, t), imp(t, ts + 0.1, 8))
  end
  local e = S.ease(k)
  local x = lerp(4986, 5011, e)
  return look(V3(x, 9.5, 58.5), V3(x + 2, 2.2, 45)), 50, 0.001
end})

-- 6  6.05-8.15  "The duke's son got a golden paladin."  the paladin strides out in a gold glint; the duke's son beside it, chin up
D(6, 6.05, 8.15, {need = {"IronDoor", "Paladin", "Prince"}, update = function(t, k, S)
  doorSet(S, 82); glow(S, 1); runes(S, 1)
  if once(S, "fl6") then S.emit("DoorFlash", 40) end
  local pal = S.act("Paladin")
  M.walk(pal, t, 6.05, 7.55, V3(X0, 0, DZ + 8), V3(X0, 0, DZ - 7), {a0 = 0.15, a1 = 0.35, y = GY + hipOf(pal, 3.5)})
  H.tag(S, "PTag", V3(0, -500, 0), 0)
  for i, xz in ipairs({{4985, 47}, {4989, 48}, {5013, 47.5}, {5016.5, 48}, {5020, 47}}) do stand(S, S.act(H.KIDS[i][1]), xz[1], xz[2], rad(180), GY) end
  local pp = V3(X0 + 9, 0, DZ - 9)
  local pr = S.act("Prince"); stand(S, pr, pp.X, pp.Z, yawTo(pp, V3(X0, 0, DZ - 6)), GY)
  M.idle(pr, t, 0.7); M.over(pr, {neck = {rad(16), 0, 0}, waist = {rad(5), 0, 0}}); S.face(pr, "smug")
  town(S, t, "gasp", V3(X0, 6, DZ - 4), {Prince = true})
  local e = S.ease(k)
  return look(V3(X0 + 4.2, 0.45, DZ - 18 + 1.5 * e), V3(X0 + 0.5, lerp(9, 7, e), DZ - 5)), 68, 0.001
end})

-- 7  8.15-9.70  "One in ten thousand."  the duke's son smug, arms crossed; blue 1 IN 10,000 pops over the paladin
D(7, 8.15, 9.70, {need = {"IronDoor", "Paladin", "Prince", "PTag"}, focus = function() return 7 end, focusR = 6, far = 0.15, update = function(t, k, S)
  doorSet(S, 0); glow(S, 0); runes(S, 0.55)
  local e = S.ease(k)
  local cam = V3(5011.5, 2.4, 38.5):Lerp(V3(5012.8, 2.9, 39.8), e)
  local pp, lp = V3(5017, 0, 44), V3(5021.5, 0, 46.5)
  local pr = S.act("Prince"); stand(S, pr, pp.X, pp.Z, yawTo(pp, cam), GY)
  M.idle(pr, t, 0.7); M.over(pr, ARMSX); M.over(pr, {neck = {rad(12), 0, 0}}); S.face(pr, "smug")
  local pal = S.act("Paladin"); stand(S, pal, lp.X, lp.Z, yawTo(lp, cam) + rad(10), GY); M.idle(pal, t, 1.1)
  H.tag(S, "PTag", headOf(pal) + V3(0, 3.4, 0), sm(8.2, 8.3, t), imp(t, 8.3, 8))
  town(S, t, "smile", headOf(pal), {Prince = true})
  return look(cam, headOf(pr) + V3(0.8, 0.6, 0)), 48, 0.0008
end})

-- 8  9.70-10.65  "You knock once."  Nell knocks; a ripple of light runs round the ring of runes
D(8, 9.70, 10.65, {need = {"IronDoor", "TownKidNell"}, update = function(t, k, S)
  doorSet(S, 0); glow(S, 0)
  local nell = S.act("TownKidNell"); stand(S, nell, X0 - 1, DZ - 4.5, rad(180), GY)
  M.idle(nell, t, 0.2); knock(nell, t, 9.78, 10.2); S.face(nell, "determined")
  local wv = sm(9.95, 10.6, t); runes(S, 0.5, wv, (wv > 0 and wv < 1) and 1 or 0)
  town(S, t, "smile", V3(X0, 18, DZ), {TownKidNell = true})
  local e = S.ease(k)
  return look(V3(X0 - 7 + e, 3.0, DZ - 9 + 0.5 * e), V3(X0 + 4, 9, DZ - 2)), 66, 0.001
end})

-- 9  10.65-12.25  "Whatever walks out is yours."  from the dark inside the doorway: a squire walks out toward Nell and the crowd
D(9, 10.65, 12.25, {need = {"IronDoor", "TownKidNell", "Squire1"}, update = function(t, k, S)
  doorSet(S, 84); glow(S, 1, true); runes(S, 0.9)
  local nell = S.act("TownKidNell"); stand(S, nell, X0, DZ - 14, rad(180), GY)
  local sq = S.act("Squire1")
  M.walk(sq, t, 10.65, 11.85, V3(X0 + 0.5, 0, DZ + 7), V3(X0 + 0.2, 0, DZ - 11), {a0 = 0.1, a1 = 0.3, y = GY + hipOf(sq, 2.5)})
  local arr = sm(11.55, 11.9, t)
  M.idle(nell, t, 0.2); M.over(nell, {ls = {rad(lerp(70, 160, arr)), 0, rad(-40)}, rs = {rad(lerp(70, 160, arr)), 0, rad(40)}}); S.face(nell, "open")
  town(S, t, "cheer", V3(X0, 3, DZ - 8), {TownKidNell = true})
  local e = S.ease(k)
  return look(V3(X0 + 3.2, 4.4, DZ + 15 - 2 * e), V3(X0 - 0.5, 3.2, DZ - 26)), 60, 0.001
end})

-- 10  12.25-13.10  "Forever."  the door slams shut; a ring of dust; the kids flinch
D(10, 12.25, 13.10, {need = {"IronDoor", "DoorDust"}, update = function(t, k, S)
  local u = ein(clamp((t - 12.3) / 0.32, 0, 1))
  doorSet(S, 84 * (1 - u)); glow(S, 1 - u); runes(S, 0.55 + 0.4 * (1 - u))
  if t >= 12.62 and once(S, "slam") then S.emit("DoorDust", 90) end
  town(S, t, t > 12.64 and "flinch" or "smile", V3(X0, 12, DZ))
  return look(V3(X0 + 9, 0.55, DZ - 22), V3(X0, 15, DZ)), 70, 0.002 + 0.035 * imp(t, 12.62, 7)
end})

-- 11  13.10-13.90  "I knocked."  me at the foot of the huge door, fist on the iron; the runes stay dark
D(11, 13.10, 13.90, {need = {"IronDoor", "Hero"}, update = function(t, k, S)
  doorSet(S, 0); glow(S, 0); runes(S, 0.03)
  local h = S.act("Hero"); stand(S, h, X0 + 1, DZ - 4.2, rad(180), GY)
  heroDo(S, t, "determined"); knock(h, t, 13.15, 13.55)
  town(S, t, "neutral", V3(X0, 3, DZ - 4))
  local e = S.ease(k)
  return look(V3(X0 - 4.5 + 0.5 * e, 2.4, DZ - 9.5 + e), V3(X0 + 1, 4.2, DZ - 3)), 62, 0.001
end})

-- 12  13.90-15.85  "One empty helmet rolled to my feet."  the door cracks; one helmet rolls out over the cobbles to my boots
D(12, 13.90, 15.85, {need = {"IronDoor", "Hero", "Helm"}, update = function(t, k, S)
  local o = sm(13.95, 14.25, t); doorSet(S, 7 * o); glow(S, 0); runes(S, 0.03)
  local u = sm(14.2, 15.45, t)
  local wob = t > 15.45 and 0.12 * sin((t - 15.45) * 14) * exp(-(t - 15.45) * 4) or 0
  local p = helmAt(S, u, wob)
  local h = S.act("Hero"); stand(S, h, X0 + 2, DZ - 12, rad(180), GY)
  heroDo(S, t, t < 15.1 and "determined" or "overlooked", nil, p, 0.9)
  town(S, t, "neutral", p)
  local cam = V3(X0 + 12, 1.6, DZ - 6 - 2 * u)
  local tgt = V3(X0 - 2, 1.4, DZ - 14):Lerp(V3(p.X - 1.5, 1.4, p.Z - 3), sm(0, 1, clamp(u * 3, 0, 1)))
  return look(cam, tgt), 60, 0.001
end, focus = function() return 5 end, focusR = 14, far = 0.08})

-- 13  15.85-17.40  "The whole square laughed."  the crowd laughs; the duke's son laughs hardest, pointing at me
D(13, 15.85, 17.40, {need = {"IronDoor", "Hero", "Helm", "Prince"}, update = function(t, k, S)
  doorSet(S, 7); glow(S, 0); runes(S, 0.03)
  helmAt(S, 1)
  local hp = V3(X0 + 2, 0, DZ - 12)
  local h = S.act("Hero"); stand(S, h, hp.X, hp.Z, rad(180), GY)
  heroDo(S, t, "overlooked", {neck = {rad(-24), 0, 0}})
  -- the town gathers round me in a half ring and laughs
  for i, c in ipairs(H.CROWD) do
    local a = rad(-70 + (i - 1) * (140 / (#H.CROWD - 1)))
    local r = 10 + (i % 3) * 2.5
    local q = hp + V3(math.sin(a) * r, 0, -math.cos(a) * r)
    stand(S, S.act(c[1]), q.X, q.Z, yawTo(q, hp), GY)
  end
  local pp = hp + V3(-3.5, 0, -7)
  local pr = S.act("Prince"); stand(S, pr, pp.X, pp.Z, yawTo(pp, hp), GY)
  M.gesture(pr, t, "point", 15.9, {holdEnd = true}); M.over(pr, {waist = {rad(-8 + 6 * sin(t * 14)), 0, 0}}); S.face(pr, "laugh")
  town(S, t, "laugh", nil, {Prince = true})
  local e = S.ease(k)
  return look(V3(X0 + 1 + e, 7.5, DZ - 4), V3(X0 + 2, 2, 34)), 66, 0.001
end})

-- 14  17.40-19.75  "Then the Iron Door crashed down."  a rumble, then the door falls in, dust bursts out, the square flinches
D(14, 17.40, 19.75, {need = {"IronDoor", "Hero", "DoorDust"}, update = function(t, k, S)
  local rum = sm(17.5, 17.8, t) * (1 - sm(18.33, 18.4, t))
  local jit = rum * (sin(t * 47) * 0.8 + sin(t * 31) * 0.5)
  local u = ein(clamp((t - 18.38) / 0.42, 0, 1))
  doorSet(S, max(0, jit), 88 * u); glow(S, 0); runes(S, 0.03 + 0.6 * rum * (0.5 + 0.5 * sin(t * 30)))
  if t >= 18.8 and once(S, "crash14") then S.emit("DoorDust", 170) end
  local h = S.act("Hero"); stand(S, h, X0 + 2, DZ - 16, rad(180), GY)
  local fl = sm(18.8, 18.95, t)
  heroDo(S, t, fl > 0.5 and "shocked" or "determined", {waist = {rad(-12 * fl), 0, 0}, ls = {rad(110 * fl), 0, rad(-25 * fl)}, rs = {rad(110 * fl), 0, rad(25 * fl)}})
  town(S, t, fl > 0.5 and "flinch" or "gasp", V3(X0, 18, DZ))
  return look(V3(X0 - 15, 1.6, DZ - 37), V3(X0 + 1, 16, DZ)), 66, 0.002 + 0.003 * rum + 0.045 * imp(t, 18.8, 5)
end})

-- 15  19.75-22.10  "A glove crawled out, as big as a wagon."  a giant gauntlet crawls out of the dust on its fingers, past the hay wagon
local G15A, G15B = V3(X0 - 1, 0, DZ + 8), V3(X0 + 11.5, 0, 33)
local G15DIR = (G15B - G15A).Unit
local G15YAW = math.atan2(-G15DIR.X, -G15DIR.Z)
D(15, 19.75, 22.10, {need = {"IronDoor", "Hero", "Glove", "Wagon"}, init = function(S)
  local src = S.act("Glove"); gloveFrom(S, src); hideAll(src, 1)
end, update = function(t, k, S)
  doorSet(S, 0, 88); glow(S, 0); runes(S, 0.03)
  if once(S, "dust15") then S.rate("DoorDust", 18); S.emit("DoorDust", 40) end
  hideAll(S.act("Glove"), 1)
  local g = fxf():FindFirstChild("GloveC")
  local u = clamp((t - 19.8) / 2.15, 0, 1); u = u * u * (3 - 2 * u) * 0.35 + u * 0.65
  local p = G15A:Lerp(G15B, u)
  local ph = t * 9
  local rot = CFrame.Angles(0, G15YAW, 0) * CFrame.Angles(rad(38), 0, rad(7 * sin(ph)))
  gloveAt(S, g, p.X, p.Z, rot, 1.0 * abs(sin(ph)) + (p.Z > DZ and 1.8 or 0), GY)
  local h = S.act("Hero"); local hp = V3(X0 - 7, 0, DZ - 22)
  stand(S, h, hp.X, hp.Z, yawTo(hp, p), GY)
  local fl = sm(20.6, 20.9, t)
  heroDo(S, t, "shocked", {waist = {rad(-10 * fl), 0, 0}, ls = {rad(60 * fl), 0, rad(-20 * fl)}, rs = {rad(60 * fl), 0, rad(20 * fl)}})
  town(S, t, "flinch", p + V3(0, 4, 0))
  local e = S.ease(k)
  return look(V3(5016.5, 1.3, 20 + e), p + V3(0, 4.5, 0)), 64, 0.002 + 0.002 * abs(sin(ph))
end})

-- 16  22.10-24.10  "A whole suit of armor built itself,"  the parts slam into place from the feet up with sparks; the glove snaps on
D(16, 22.10, 24.10, {need = {"Knight", "Hero", "BuildFX1", "BuildFX4"}, settle = 4, init = function(S)
  gloveFrom(S, kn(S))
end, update = function(t, k, S)
  doorSet(S, 0, 88); glow(S, 0); runes(S, 0.03)
  local w = kn(S)
  local u = clamp((t - 22.2) / 1.75, 0, 1)
  M.idle(w, t, 0.2); kpose(S, w, {}); H.buildVis(w, u); visor(w, t, sm(0.92, 1, u))
  local sh = 0
  for i, th in ipairs({0.0, 0.28, 0.52, 0.92}) do
    local ta = 22.2 + th * 1.75
    if t >= ta and once(S, "b" .. i) then S.emit("BuildFX" .. i, 45) end
    sh += 0.02 * imp(t, ta, 9)
  end
  local g = fxf():FindFirstChild("GloveC")
  if g and w then
    local hand = w:FindFirstChild("RightHand")
    if u >= 0.84 or not hand then hideAll(g, 1) else
      local f = sm(0.66, 0.84, u)
      local a = CF(G15B.X, GY + 6.5, G15B.Z) * CFrame.Angles(0, G15YAW, 0) * CFrame.Angles(rad(38), 0, 0)
      local b = CF(hand.Position) * w:GetPivot().Rotation
      g:PivotTo(a:Lerp(b, ein(f)))
    end
  end
  heroDo(S, t, "shocked", {neck = {rad(26), 0, 0}})
  town(S, t, "gasp", V3(X0, 40, KZ))
  return look(V3(X0 + 15, 1.4, 3), V3(X0, lerp(10, 64, eout(u)), KZ)), 72, 0.002 + sh
end})

-- 17  24.10-25.50  "taller than the bell tower."  extreme wide across the square: the knight beside the bell tower, the crowd tiny
D(17, 24.10, 25.50, {need = {"Knight"}, update = function(t, k, S)
  doorSet(S, 0, 88); glow(S, 0); runes(S, 0.03)
  local w = kn(S); M.idle(w, t, 0.2); kpose(S, w, {}); visor(w, t)
  heroDo(S, t, "shocked", {neck = {rad(30), 0, 0}})
  town(S, t, "gasp", V3(X0, 60, KZ))
  local e = S.ease(k)
  return look(V3(5262 - 6 * e, 72, -114 + 2 * e), V3(4986, 38, 6)), 42, 0.001
end})

-- 18  25.50-26.90  "Nobody was inside."  slow push into the dark visor: soft cyan glow, nothing inside, dust motes
D(18, 25.50, 26.90, {need = {"Knight", "Motes"}, focus = function() return 24 end, focusR = 12, far = 0.08, update = function(t, k, S)
  local w = kn(S); M.idle(w, t, 0.2); kpose(S, w, {}); visor(w, t)
  local hp = H.headPos(w)
  local e = S.ease(k)
  local cam = hp + V3(lerp(3, 0.8, e), lerp(-3, -0.8, e), -lerp(36, 19, e))
  return look(cam, hp + V3(0, -0.5, 0)), 36, 0.0008
end})

-- 19  26.90-28.05  "The Empty Knight."  over my shoulder, low: me looking up, the knight towering over the square
D(19, 26.90, 28.05, {need = {"Knight", "Hero"}, focus = function() return 7 end, focusR = 30, far = 0.05, update = function(t, k, S)
  local w = kn(S); M.idle(w, t, 0.2); kpose(S, w, {}); visor(w, t)
  heroDo(S, t, "shocked", nil, H.headPos(w), 0.9)
  town(S, t, "gasp", V3(X0, 60, KZ))
  local e = S.ease(k)
  return look(V3(X0 + 2.4 - 0.4 * e, 1.7, 10.8 - 0.3 * e), V3(X0 - 0.6, 64, KZ)), 66, 0.001
end})

-- 20  28.05-30.50  "The number over it said one in ten million."  the rainbow tag slams in over its head; the square gasps (TEN MILLION)
D(20, 28.05, 30.50, {need = {"Knight", "KTag", "Hero"}, update = function(t, k, S)
  local w = kn(S); M.idle(w, t, 0.2); kpose(S, w, {}); visor(w, t)
  local hp = H.headPos(w)
  local tp = hp + V3(0, 21, 0)
  local ts = 29.2
  H.tag(S, "KTag", tp, sm(ts, ts + 0.08, t), imp(t, ts + 0.08, 7))
  town(S, t, t > ts + 0.1 and "gasp" or "neutral", tp)
  heroDo(S, t, t > ts + 0.1 and "shocked" or "determined", nil, tp, 0.9)
  local e = S.ease(k)
  local cam = V3(X0 + lerp(12, 10, e), lerp(10, 64, e), lerp(-24, -34, e))
  local tgt = hp:Lerp(tp, sm(0.35, 0.85, k)) + V3(0, -6, 0)
  local hit = imp(t, ts + 0.08, 6)
  return look(cam, tgt), 58 - 4 * hit, 0.001 + 0.02 * hit
end})
return L
