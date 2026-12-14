-- ReplicatedStorage.ShotLib_CL4 (Claude, film builder #2, 12-14): "I DREW LEGS ON THE CASTLE" the gold lion, s1121-s1127,
-- written against the model builder's ChalkLion README (draw, charge = distance, lookUp = Lion.steps(u), cower, roar, t).
-- The lion is built client-side into CLClient.Shot (cleared at every shot init) so it never leaks into other shots.
-- Face-off geometry: the castle stands at HOME; the hero waits on the ledge in front of it; the lion charges north over the causeway,
-- skids, looks up three times (one rising cut each), then backs off and hides behind the prince.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("CLShot"):Clone())
local K, CA, X = H.K, H.CA, H.X
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp, pi, abs = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs
local sm, lerp, look = H.sm, H.lerp, H.look
local SQ = K.O.sq
local PL = K.O.plat
local P = H.P
local act, pose, add, knob = H.act, H.pose, H.add, H.knob
-- every lion shot: after the shot fn picks its camera, the lion's drawn face turns toward the lens (ChalkLion v2 `face`), unless S._noFace
local mk = function(n, light, fn, o)
  return H.mk(L, n, light, function(lt, dur, S, tt)
    local a, b, c = fn(lt, dur, S, tt)
    if S._lion and S._lion.Parent and typeof(a) == "CFrame" and not S._noFace then local LM = require(RS:WaitForChild("ChalkLion")); pcall(LM.pose, S._lion, {face = a.Position}) end
    return a, b, c
  end, o)
end
local UP = V3(0, 1, 0)
local HOME = H.HOME
local okL2, L2 = pcall(function() return require(RS:WaitForChild("ShotLib_CL2"):Clone()) end)
local function wcAtt(m, n) local a = m and m:FindFirstChild(n, true); return a and a.WorldPosition end

local LionM
local function Lion() if LionM then return LionM end; local ok, r = pcall(function() return require(RS:WaitForChild("ChalkLion")) end); if ok then LionM = r end; return LionM end
local function lion(S)
  if S._lion and S._lion.Parent then return S._lion end
  local LM = Lion(); if not LM then return nil end
  local m = LM.build(1); m.Parent = X.sub("Shot"); S._lion = m
  return m
end
local function poseLion(m, cf, p) if not m then return end; m:PivotTo(cf * CFrame.new(0, 0, (p and p.charge) or 0)); pcall(Lion().pose, m, p) end   -- b3: charge already moves the body along -Z
local function goldPuff(S, key, at, n)
  local a = S["_gp" .. key]
  if not a then a = X.puffEmitter(X.sub("Shot"), "GoldPuff" .. key, X.GOLD, 2.2); S["_gp" .. key] = a end
  a.Position = at
  if n and not S["_gpn" .. key] then S["_gpn" .. key] = true; X.emit(a, n) end
  return a
end
-- ground height under (x, z) (terrain and set pieces; cast, FX and the castle excluded)
local RP = RaycastParams.new(); RP.FilterType = Enum.RaycastFilterType.Exclude
local function ground(x, z)
  RP.FilterDescendantsInstances = {X.folder(), workspace:FindFirstChild("Stage") or X.folder(), H.castle() or X.folder()}
  local r = workspace:Raycast(V3(x, PL.Y + 60, z), V3(0, -160, 0), RP)
  return r and r.Position.Y or PL.Y
end
L.ground = ground

-- ===== the face-off line (story time) =====
local HP = PL + V3(8, 0, 60)                 -- the hero on the ledge, facing south (the lion)
local LS = PL + V3(0, 0, 132)                -- the lion's start (south of the moat, on the causeway line)
local LDIR = ((HP - LS) * V3(1, 0, 1)).Unit  -- the charge direction (north)
local LRT = LDIR:Cross(UP)
local DMAX = (HP - LS).Magnitude - 13        -- it skids to a stop 13 studs short of him
local function chargeD(tt) local x = clamp((tt - 36.45) / (39.0 - 36.45), 0, 1); return DMAX * (0.35 * x + 0.65 * x * (2 - x)) end
local function lionAt(d, side) local p = LS + LDIR * d + LRT * (side or 0); return V3(p.X, ground(p.X, p.Z), p.Z) end
local function lookU(tt) return clamp((tt - 38.74) / (40.89 - 38.74), 0, 1) end
L.HP, L.LDIR = HP, LDIR

local function standCastle(tt, o)
  o = o or {}
  local p = {draw = 1, stand = 1, walk = 0, sit = 0, t = tt, eyes = 1, wag = o.wag or 0.25, dust = 1, bridge = 0, tip = 0, wobble = 0, mood = o.mood or "proud"}
  p.look = o.look or false
  return H.castlePose(HOME, p)
end
local function hero(S, face)
  local h = act(S, "Hero")
  if h then local hp = V3(HP.X, ground(HP.X, HP.Z), HP.Z); H.place(h, hp, hp - LDIR * 10); pose(h, add(P.handsBack, {neck = {0.05, 0, 0}})); H.heroFace(h, face or "calm") end
  return h
end

-- ===== 1121: "and he drew a gold lion" -- the gold lines rise off the paving and wrap into the lion; it shakes its mane and roars =====
local LC = SQ + V3(10, 0, -20)
mk(1121, "cl_noon", function(lt, dur, S, tt)
  standCastle(tt)
  H.park(S, {"Prince"})
  -- the flat outline from 1120 peels away as the standing lion is drawn
  local D = H.drawing("lionOutline", "lionOutline", CF(LC + V3(0, 0.8, 0)) * ANG(rad(90), 0, 0) * ANG(0, 0, rad(15)), 1.45, {w = 0.55, col = X.GOLD, seed = 3, mat = Enum.Material.Sand})
  X.setDrawing(D, {t = tt, reveal = 1 - sm(0.05, dur * 0.7, lt)})
  local m = lion(S)
  local cf = CFrame.lookAt(LC, LC + V3(0, 0, 1))
  local roar = sm(dur * 0.6, dur * 0.78, lt)
  poseLion(m, cf, {t = tt, draw = lerp(0.08, 1, sm(0, dur * 0.72, lt)), charge = 0, lookUp = 0, cower = 0, roar = roar})
  goldPuff(S, "a", LC + V3(0, 3, 0), lt > 0.05 and 50 or nil)
  if roar > 0.3 then goldPuff(S, "b", LC + V3(0, 9, 8), 40) end
  local pr = act(S, "Prince")
  if pr then local p = LC + V3(-9.5, 0, 9); H.place(pr, p, LC + V3(0, 0, 4)); pose(pr, P.armsCrossed); H.castFace(pr, "proud") end
  H.crowd("Square", tt, "gasp", {lookAt = LC + V3(0, 8, 0), start = 34.6})
  local u = sm(0, 1, lt / dur)
  local cam = LC + V3(lerp(3.5, 2.0, u), lerp(2.0, 2.6, u), lerp(25, 19, u))
  return look(cam, LC + V3(-1.5, lerp(5.5, 8.5, u), 0)), 62
end, {focus = 20, far = 0.06})

-- ===== 1122: "the size of a wagon." -- side wide: the lion beside the hay wagon, the same size; townsfolk scatter =====
-- b4: props between the lens and the lion/wagon (market stalls, people) are hidden client-side for this shot (_G.B4HID; restored by
-- L.unhide() at the next shot's init), and the lion strides forward along the wagon, roaring.
local function segHitsBox(cf, size, a, b)
  local pa, pb = cf:PointToObjectSpace(a), cf:PointToObjectSpace(b)
  local d = pb - pa; local t0, t1 = 0, 1; local hs = size / 2
  for _, ax in ipairs({"X", "Y", "Z"}) do
    local p0, dd, hh = pa[ax], d[ax], hs[ax]
    if abs(dd) < 1e-6 then if abs(p0) > hh then return false end
    else local u1, u2 = (-hh - p0) / dd, (hh - p0) / dd; if u1 > u2 then u1, u2 = u2, u1 end; t0 = math.max(t0, u1); t1 = math.min(t1, u2); if t0 > t1 then return false end end
  end
  return true
end
function L.unhide() for _, p in ipairs(_G.B4HID or {}) do if p.Parent then p.LocalTransparencyModifier = 0 end end; _G.B4HID = {} end
local function clearView(cam, targets, skip)
  L.unhide()
  local root = K.root(); local hid, seen = {}, {}
  local cc = targets[1]; for i = 2, #targets do cc = cc + targets[i] end; cc = cc / #targets
  local midp, rad0 = (cam + cc) / 2, (cam - cc).Magnitude / 2 + 16
  for _, d in ipairs(root:GetDescendants()) do
    if d:IsA("BasePart") and d.Transparency < 1 and d.Position.Y > SQ.Y + 0.6 and d.Size.X * d.Size.Z < 900 and (d.Position - midp).Magnitude < rad0 + d.Size.Magnitude / 2 then
      local ok = true
      for _, sk in ipairs(skip) do if sk and d:IsDescendantOf(sk) then ok = false; break end end
      if ok then
        for _, t in ipairs(targets) do
          if segHitsBox(d.CFrame, d.Size, cam, t) then
            local top = d; while top.Parent and top.Parent ~= root and not top.Parent:IsA("Folder") do top = top.Parent end
            if not seen[top] then seen[top] = true; hid[#hid + 1] = top end
            break
          end
        end
      end
    end
  end
  local list = {}
  for _, top in ipairs(hid) do
    if top:IsA("BasePart") then list[#list + 1] = top end
    for _, x in ipairs(top:GetDescendants()) do if x:IsA("BasePart") then list[#list + 1] = x end end
  end
  for _, x in ipairs(list) do x.LocalTransparencyModifier = 1 end
  _G.B4HID = list
  return #hid
end
mk(1122, "cl_noon", function(lt, dur, S, tt)
  standCastle(tt)
  H.park(S, {"Prince"})
  local wag = K.root():FindFirstChild("HayWagon", true)
  local wcf, wsz = CF(SQ + V3(30, 0, 30)), V3(10, 8, 22)
  if wag then wcf, wsz = wag:GetBoundingBox() end
  local longA, shortA, shortS
  if wsz.X > wsz.Z then longA, shortA, shortS = wcf.RightVector, wcf.LookVector, wsz.Z else longA, shortA, shortS = wcf.LookVector, wcf.RightVector, wsz.X end
  longA = (longA * V3(1, 0, 1)).Unit; shortA = (shortA * V3(1, 0, 1)).Unit
  -- put the lion on the side of the wagon that faces the square centre
  if (SQ - wcf.Position):Dot(shortA) < 0 then shortA = -shortA end
  local wg = V3(wcf.X, SQ.Y, wcf.Z)
  local lp = wg + shortA * (shortS / 2 + 5.8) + longA * 2
  local ch = lerp(0.5, 5.5, clamp((lt + 0.15) / (dur + 0.3), 0, 1))
  local m = lion(S)
  poseLion(m, CFrame.lookAt(lp, lp + longA), {t = tt, draw = 1, charge = ch, lookUp = 0, cower = 0, roar = 0.55 + 0.25 * sin(tt * 3)})
  local pr = act(S, "Prince")
  if pr then local p = lp + shortA * 6.5 + longA * 9; H.place(pr, p, p + shortA * 5); pose(pr, P.armsCrossed); H.castFace(pr, "proud") end
  H.crowd("Square", tt, "gasp", {lookAt = lp + V3(0, 6, 0), start = 35.2})
  local mid = lp + shortA * -1
  if m then local bc = m:GetBoundingBox(); mid = V3(bc.X, SQ.Y, bc.Z) end
  S._mid = S._mid or mid
  mid = S._mid
  local cam = mid + shortA * knob(1, 60) + longA * lerp(-2, 2, lt / dur) + UP * knob(2, 5)
  if not S._clr then
    -- b4 v2: hide the square's stall + well (loose parts in CL.Square) and the townsfolk standing in the lens-to-lion corridor
    S._clr = true
    L.unhide()
    local list = {}
    local sqF = K.root():FindFirstChild("Square")
    if sqF then for _, d in ipairs(sqF:GetDescendants()) do if d:IsA("BasePart") and (d.Name:match("^Stall") or d.Name:match("^Produce") or d.Name:match("^Well")) then list[#list + 1] = d end end end
    local cq = K.root():FindFirstChild("Crowd_Square")
    local c0 = mid + shortA * knob(1, 60) + UP * knob(2, 5)
    if cq then
      local a, b = c0 * V3(1, 0, 1), mid * V3(1, 0, 1); local ab = b - a
      for _, pm in ipairs(cq:GetChildren()) do
        if pm:IsA("Model") then
          local p = pm:GetPivot().Position * V3(1, 0, 1)
          local t = clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
          if t > 0.02 and t < 0.97 and ((a + ab * t) - p).Magnitude < 14 * t + 3 then for _, x in ipairs(pm:GetDescendants()) do if x:IsA("BasePart") then list[#list + 1] = x end end end
        end
      end
    end
    for _, x in ipairs(list) do x.LocalTransparencyModifier = 1 end
    _G.B4HID = list
  end
  return look(cam, mid + UP * 6.5), knob(3, 46)
end, {focus = 60, far = 0.03, focusR = 60, init = function() L.unhide() end})

-- ===== 1123: "The gold lion charged at me, then it" -- over the hero's shoulder: the lion thunders over the causeway at the lens =====
mk(1123, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  standCastle(tt)
  local h = hero(S, "calm")
  local d = chargeD(tt)
  local lp = lionAt(d)
  local m = lion(S)
  poseLion(m, CFrame.lookAt(lp, lp + LDIR), {t = tt, draw = 1, charge = d, lookUp = 0, cower = 0, roar = 0.55})
  local hg = V3(HP.X, ground(HP.X, HP.Z), HP.Z)
  local cam = hg + LDIR * knob(1, 3.4) + LRT * knob(2, -1.6) + UP * knob(3, 5.6)
  return look(cam, lp + UP * 7 + LRT * 0.5), knob(4, 58)
end, {focus = function(lt, dur, S) return 12 end, far = 0.05, focusR = 80})

-- ===== 1124: "looked up," -- low beside the lion: it skids and tips its head up; a white leg rises out of frame =====
mk(1124, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Hero"})
  local cm = standCastle(tt)
  hero(S, "grin")
  local d = chargeD(tt)
  local lp = lionAt(d)
  local m = lion(S)
  poseLion(m, CFrame.lookAt(lp, lp + LDIR), {t = tt, draw = 1, charge = d, lookUp = Lion() and Lion().steps(lookU(tt)) or 0, cower = 0, roar = 0.2 * (1 - sm(0, 0.3, lt))})
  local f1, f2 = wcAtt(cm, "Foot1"), wcAtt(cm, "Foot2")
  local foot = (f1 and f2) and ((f1.X > f2.X) and f1 or f2) or (PL + V3(55, 0, 41))
  local head = lp + UP * 11 + LDIR * 7.5
  local legMid = foot + UP * 62
  local away = ((head - legMid) * V3(1, 0, 1)).Unit
  local cam = head + away * knob(1, 13) + LRT * knob(2, -3)
  cam = V3(cam.X, ground(cam.X, cam.Z) + knob(3, 1.4), cam.Z)
  if m and not S._skid then S._skid = true; goldPuff(S, "s", lp + LDIR * 9, 45) end
  return look(cam, head:Lerp(legMid, knob(4, 0.42))), knob(5, 72)
end, {focus = 13, far = 0.04, focusR = 200})

-- ===== 1125: "and up," -- the lion's eyeline: the legs, the knees, the castle's torn underside above =====
mk(1125, "cl_noon", function(lt, dur, S, tt)
  -- b3 v2: "and up," -- in front of the lion, low, past the hero's shoulder: its face tips up, eyes rolling up
  H.park(S, {"Hero"})
  standCastle(tt)
  hero(S, "grin")
  local d = chargeD(tt)
  local lp = lionAt(d)
  local m = lion(S)
  local cam = lp + LDIR * 21 + LRT * 6 + UP * 2.2
  local lu = Lion() and Lion().steps(lookU(tt)) or 0
  poseLion(m, CFrame.lookAt(lp, lp + LDIR), {t = tt, draw = 1, charge = d, lookUp = lu, cower = 0, roar = 0, face = cam})
  return look(cam, lp + LDIR * 7 + UP * (9 + 5 * lu)), 56
end, {focus = 15, far = 0.04, focusR = 60})

mk(1126, "cl_noon", function(lt, dur, S, tt)
  -- b3 v2: "and up." -- close on the lion's face at the top of its look-up, eyes wide, the white legs looming behind
  H.park(S, {})
  standCastle(tt)
  local d = chargeD(tt)
  local lp = lionAt(d)
  local m = lion(S)
  local cam = lp + LDIR * 13 + LRT * 3.5 + UP * 8.8     -- b4: higher, flatter look: the sun stays out of frame
  local lu = Lion() and Lion().steps(lookU(tt)) or 0
  poseLion(m, CFrame.lookAt(lp, lp + LDIR), {t = tt, draw = 1, charge = d, lookUp = lu, cower = 0, roar = 0, face = cam})
  return look(cam - LDIR * 0.6 * lt, lp + LDIR * 7 + UP * (9.6 + 1.2 * lu)), 50
end, {focus = 8, far = 0.04, focusR = 40})

-- ===== 1127: "The lion hid behind the prince like a scared kitten." -- it backs off and cowers behind the (much smaller) prince =====
mk(1127, "cl_noon", function(lt, dur, S, tt)
  H.park(S, {"Prince"})
  standCastle(tt, {mood = "happy"})
  local d0 = DMAX
  local pd = DMAX - 22                                 -- the prince stands on the line, 22 studs behind where the lion stopped
  local back = sm(0, 0.75, lt)
  local d = lerp(d0, pd - 9.5, back)                   -- it backs up (the gait runs backward: distance drives it)
  local lp = lionAt(d, 2.6 * back)
  local m = lion(S)
  local cow = sm(0.35, 1.0, lt)
  local cf = CFrame.lookAt(lp, lp + LDIR) * ANG(0, rad(-12 * back), 0)
  poseLion(m, cf, {t = tt, draw = 1, charge = d, lookUp = 0.55 * (1 - sm(0, 0.4, lt)), cower = cow, roar = 0})
  local pp = lionAt(pd)
  local pr = act(S, "Prince")
  if pr then H.place(pr, pp + UP * 2.8, pp + LDIR * 10); pose(pr, P.armsCrossed); H.castFace(pr, lt > 0.9 and "angry" or "proud", {x = sm(0.8, 1.3, lt)}) end
  local u = sm(0.6, dur, lt)
  local cam = pp + LDIR * lerp(knob(1, 19), knob(2, 9.5), u) + LRT * lerp(knob(3, -6), knob(4, -3.2), u) + UP * lerp(4.2, 5.2, u)
  return look(cam, pp + UP * lerp(5.5, 5.8, u) - LDIR * lerp(3, 2.2, u) + LRT * lerp(0.5, 1.2, u)), lerp(knob(5, 55), knob(6, 38), u)
end, {focus = function(lt) return lerp(19, 10, sm(0.6, 2.85, lt)) end, far = 0.06, focusR = 40})

return L
