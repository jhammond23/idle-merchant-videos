-- ReplicatedStorage.ShotLib_E1 (Claude, 12-10): shots 1-18 of "THE LAST CASTLE DAY 3" (keys 301-318). Times are ESTIMATES (3.4 words/s); retime by editing t0/t1 only:
-- every shot function gets LOCAL seconds (lt) and its duration, so nothing inside depends on the absolute time.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("CastleHelp"):Clone())
local K = require(RS:WaitForChild("E3Common"))
local M = H.M
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp, floor, pi = math.rad, math.sin, math.cos, math.clamp, math.floor, math.pi
local sm, lerp, eout = H.sm, H.lerp, H.eout
local function look(a, b) return CFrame.lookAt(a, b) end
local function once(S, key) if S["_" .. key] then return false end S["_" .. key] = true; return true end
local function cache(S, key, fn) local c = S["_c" .. key]; if c == nil then c = fn(); S["_c" .. key] = c end; return c end
local function hide(p) if p then p.CFrame = CF(0, -300, 0) end end
local CX, CZ, GY, A, R = K.CX, K.CZ, K.GY, K.GIANT_A, K.GIANT_R
local PA = K.PEB_A
local PAD = 0.5   -- extra head and tail around every shot so it can be retimed to the real voice; fn still gets the ORIGINAL local seconds (lt runs -PAD .. dur+PAD)
local function mk(n, t0, t1, light, fn)
  local h = (t0 > 0.01) and PAD or 0
  L[n] = {t0 = t0 - h, t1 = t1 + PAD, light = light, settle = 1.0,
    init = function(S) pcall(function() workspace.Terrain.Decoration = false end); pcall(K.clean, S) end,
    update = function(t, k, S) if workspace.Terrain.Decoration then workspace.Terrain.Decoration = false end return fn(t - t0, t1 - t0, clamp((t - t0) / (t1 - t0), 0, 1), S) end}
end
local function stonesNear(S, pos, rad2) return cache(S, "sn" .. floor(pos.X) .. floor(pos.Z), function() local a = {}; local w = S.stage:FindFirstChild("StoneWall")
  if w then for _, p in ipairs(w:GetChildren()) do if (p.Position - pos).Magnitude < rad2 then a[#a + 1] = p end end end; return a end) end
local function jump(S, pos, rr, t, t0, amp)   -- stones near pos hop and settle (impact)
  local u = t - t0; if u < 0 then return end
  for _, p in ipairs(stonesNear(S, pos, rr)) do
    local rest = p:GetAttribute("Rest"); local d = (p.Position - pos).Magnitude
    local e = math.max(0, 1 - u / 0.6) * amp * (1 - d / rr) * math.abs(sin(u * 14 + d))
    p.CFrame = rest * CF(0, e, 0)
  end
end
local function glowStones(S, pos, rr, t, t0, dur)   -- stones flash gold in a ring spreading from pos
  local u = t - t0
  for _, p in ipairs(stonesNear(S, pos, rr)) do
    local d = (p.Position - pos).Magnitude / rr; local on = u > d * 0.5 and u < d * 0.5 + dur
    if not p:GetAttribute("Base") then p:SetAttribute("Base", p.Color) end
    p.Material = on and Enum.Material.Neon or Enum.Material.Slate; p.Color = on and Color3.fromRGB(175, 125, 40) or p:GetAttribute("Base")
  end
end
local function reveal(g) if not g then return end local m = g:FindFirstChild("Mesh_0"); if m and m.Transparency > 0 then m.Transparency = 0 end
  for _, n in ipairs({"EyeL", "EyeR"}) do local e = g:FindFirstChild(n); if e and e.Transparency >= 1 then e.Transparency = 0; local l = e:FindFirstChildOfClass("PointLight"); if l then l.Enabled = true end end end end
local function giantStand(S, spec, r, dy, dt)
  local g = K.giant(); reveal(g); K.pose(g, spec or K.STAND); K.place(g, A, r or R, dy or 0); K.alignKnee(g, A)
  if dt then g:PivotTo(g:GetPivot() + K.tan(A) * dt); K.syncEyes(g) end
  return g
end
local function fusePos(rig) local b = rig.Model:FindFirstChild("Recoil barrel"); if not b then return rig.Model:GetPivot().Position end local cf, sz = b:GetBoundingBox(); return (cf * CF(0, sz.Y * 0.5, sz.Z * 0.5)).Position end
local function popTag(S, name, pos, cam, t, t0, size, rise)
  local p = S.act(name); if not p then return end
  local u = sm(t0, t0 + 0.2, t); if u <= 0 then hide(p) return end
  p.CFrame = CF(pos + V3(0, (rise or 0.8) * sm(t0, t0 + 0.8, t), 0), cam) * ANG(0, rad(180), 0); p.Size = size * (0.4 + 0.6 * eout(u))
end
local P0 = K.pebblePost
local OUT, TAN = K.out(PA), K.tan(PA)
local DAWN, NIGHT = "sunset", "storm"

-- 1  FRAME 0  over Pebble's shell: bronze cannon aimed up, the skull bending down, one huge hand slamming the battlements
local function slamScene(S, lt)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10)
  local g = giantStand(S, K.SLAM, R + 2, 0, 6)
  local hit = K.rt(46.5, 8, K.topY(), PA)
  K.snapTo(g, "RightHand", hit + V3(0, 1.6, 0), V3(1, 1, 1), 16)
  local eye = K.eyeMid(g)
  K.pebbleFace(rig, P, eye)
  rig.aim(clamp(math.deg(math.atan2(eye.Y - (P.Y + 3.2), (V3(eye.X, 0, eye.Z) - V3(P.X, 0, P.Z)).Magnitude)), 20, 78), 0)
  return P, rig, g, hit, eye
end
mk(301, 0.00, 2.60, DAWN, function(lt, dur, k, S)
  local P, rig, g, hit, eye = slamScene(S, lt)
  if lt < 0.05 then H.burst(S, "Dust", hit, 6) end
  if lt >= 0 and once(S, "slam") then H.burst(S, "Dust", hit, 50); H.burst(S, "Spark", hit + V3(0, 1, 0), 18) end
  jump(S, hit, 9, lt, 0, 0.9)
  if floor(lt * 12) ~= S._fz then S._fz = floor(lt * 12); H.burst(S, "Spark", fusePos(rig), 4) end   -- fuse sparks
  local cam = (P - OUT * 26 + V3(0, 9, 0) - TAN * 2.0):Lerp(P - OUT * 23 + V3(0, 8.5, 0) - TAN * 1.5, S.ease(k))
  return look(cam, eye:Lerp(P + V3(0, 4, 0), 0.5)), lerp(66, 60, S.ease(k)), (lt < 0.25) and 0.05 * (1 - lt / 0.25) or 0.004
end)
-- 2  Pebble's tiny face, looking up, a gulp
mk(302, 2.60, 4.50, DAWN, function(lt, dur, k, S)
  local P, rig, g, hit, eye = slamScene(S, lt)
  local gulp = sm(0.9, 1.05, lt) * (1 - sm(1.05, 1.3, lt))
  rig.Model:ScaleTo(K.PEBS * (1 + 0.07 * gulp))
  local f = V3(eye.X - P.X, 0, eye.Z - P.Z).Unit      -- Pebble's nose is about 4.7 studs in front of P along f
  local cam = (P - TAN * 14 + f * 4.0 + V3(0, 5.5, 0)):Lerp(P - TAN * 12 + f * 4.2 + V3(0, 5.6, 0), S.ease(k))
  return look(cam, P + V3(0, 5.0, 0) + f * 3.2), lerp(34, 28, S.ease(k)), 0.003
end)
-- 3  EVERY FOLLOW: a survivor runs in the gate, the giant's legs behind
mk(303, 4.50, 5.80, DAWN, function(lt, dur, k, S)
  giantStand(S, K.STAND, R)
  H.gate(1)
  local c0 = K.polar(2, 2); local d = K.out(40); local lat = K.out(130)
  for i = 1, 10 do
    local v = S.act("V" .. i)
    local from = c0 + d * (13 + math.floor((i - 1) / 5) * 5.5) + lat * ((((i - 1) % 5) - 2) * 3.0)
    local to = from + d * 19
    if v then M.walk(v, lt, 0.04 * i - 0.2, dur + 0.3, from, to, {y = GY + (v:GetAttribute("Hip") or 3)}) end
    local c = S.act("Carry" .. i)
    if c then local pp = v and v:GetPivot().Position or from; c.CFrame = CF(pp + V3(0, 3.7 + 0.25 * math.abs(sin(lt * 9 + i)), 0)) * ANG(0, i, 0) end
  end
  local cam = (c0 + V3(0, 1.9, 0)):Lerp(c0 + d * 3 + V3(0, 2.1, 0), S.ease(k))
  return look(cam, c0 + d * 34 + V3(0, 14, 0)), 60
end)
-- 4  EVERY SHARE: a stone slams into the wall top, the giant's leg behind
mk(304, 5.80, 7.10, DAWN, function(lt, dur, k, S)
  giantStand(S, K.STAND, R)
  local n = K.walln(); local courses = math.ceil(n / 76); local idx = math.min((courses - 2) * 76 + 4, n)
  local wall = S.stage:FindFirstChild("StoneWall"); local target = wall and wall:FindFirstChild("S" .. idx)
  local cf = target and target:GetAttribute("Rest") or CF(CX + 12, 20, 40)
  local hit = dur * 0.5
  local fly = S.act("FlyStone")
  if target then target.Transparency = (lt >= hit) and 0 or 1 end
  if fly then
    local u = clamp(lt / hit, 0, 1)
    if lt < hit then fly.CFrame = (cf * CF(0, 13 * (1 - u) ^ 2, 20 * (1 - u))) * ANG(u * 3, 0, u * 2); fly.Size = V3(3.1, 1.15, 3.0); fly.Material = Enum.Material.Neon; fly.Color = Color3.fromRGB(175, 125, 40)
    else hide(fly) end
  end
  if lt >= hit and once(S, "slam") then H.burst(S, "Dust", cf.Position, 40); H.burst(S, "Spark", cf.Position, 25) end
  local cam = (cf * CF(-9, 1.5, 26)).Position:Lerp((cf * CF(-7, 1.8, 22)).Position, S.ease(k))
  return look(cam, cf.Position + V3(0, 1.5, 0)), 62, (lt >= hit and lt < hit + 0.25) and 0.03 or 0
end)
-- 5  EVERY SAVE: a loaf drops into the crate, giant behind
mk(305, 7.10, 8.60, DAWN, function(lt, dur, k, S)
  giantStand(S, K.STAND, R)
  local crate = V3(CX + 9, GY + 1.0, CZ + 26)
  local v = S.act("V1"); local vp = v and v:GetPivot().Position or V3(CX + 13, 5, CZ + 26)
  local dir = (crate - vp) * V3(1, 0, 1); dir = dir.Magnitude > 0 and dir.Unit or V3(-1, 0, 0)
  if v then M.idle(v, lt, 1) end
  local hand = vp + dir * 1.5 + V3(0, 1.1, 0); local loaf = S.act("FlyLoaf")
  local drop = dur * 0.55
  if loaf then local u = sm(dur * 0.2, drop, lt); local pos = hand:Lerp(crate, u) + V3(0, 3.0 * sin(u * pi), 0)
    if lt < drop then loaf.CFrame = CF(pos, pos + dir) * ANG(u * 4, 0, 0) else loaf.CFrame = CF(crate + V3(0, 0.2, 0), crate + dir) end end
  if lt > drop and once(S, "thud") then H.burst(S, "Dust", crate, 5); H.burst(S, "Spark", crate + V3(0, 1, 0), 22) end
  local cam = V3(CX + 2.5, 2.6, CZ + 18):Lerp(V3(CX + 3.5, 2.9, CZ + 19), S.ease(k))
  return look(cam, crate + V3(2.5, 0.8, 3)), 56
end)
-- 6  YESTERDAY YOU SENT N SHARES: stones fly up the wall past the kneecap, a glowing line climbs the leg (low, outside, along the wall)
mk(306, 8.60, 11.00, DAWN, function(lt, dur, k, S)
  local g = giantStand(S, K.STAND, R)
  local n = K.walln(); local w = S.stage:FindFirstChild("StoneWall"); local courses = math.ceil(n / 76)
  local p = lt / dur
  for _, st in ipairs(cache(S, "all", function() return w:GetChildren() end)) do
    local c = st:GetAttribute("C"); local rest = st:GetAttribute("Rest")
    if c and c >= 11 then
      local u = sm(0.08 + (c - 11) / math.max(courses - 11, 1) * 0.75, 0.22 + (c - 11) / math.max(courses - 11, 1) * 0.75, p)
      if u <= 0 then st.CFrame = CF(0, -300, 0) else st.CFrame = rest * CF(0, 14 * (1 - u) ^ 2, -9 * (1 - u)) end
    end
  end
  local bar = S.act("KneeLine"); local kp = K.kneePos(g); local topY = K.topY()
  if bar then local y = lerp(15, topY, sm(0.45, 0.9, p)); bar.CFrame = CF(V3(kp.X, y, kp.Z) - OUT * 6, V3(kp.X, y, kp.Z) - OUT * 6 + TAN); bar.Transparency = 0.1 end
  local cam = K.rt(38, 62, 10):Lerp(K.rt(38, 54, 12), S.ease(k))
  return look(cam, K.rt(58, 0, lerp(14, topY, sm(0.2, 0.9, p)))), 64, 0.004
end)
-- 7  tilt up from the real wall top, up the giant, to the chin far above (inside the castle, ground level)
mk(307, 11.00, 13.50, DAWN, function(lt, dur, k, S)
  local g = giantStand(S, K.STAND, R)
  local topY = K.topY(); local bar = S.act("KneeLine")
  local kp = K.kneePos(g); if bar then bar.CFrame = CF(V3(kp.X, topY + 0.05, kp.Z) - OUT * 6, V3(kp.X, topY + 0.05, kp.Z) - OUT * 6 + TAN); bar.Transparency = 0.1 end
  local cam = K.rt(8, -4, 2.8)
  local chin = K.chinPos(g)
  local tgt = V3(chin.X, topY, chin.Z):Lerp(chin + V3(0, 10, 0), sm(0.1, 0.95, lt / dur))
  return look(cam, tgt), lerp(72, 60, S.ease(k)), 0.003
end)
-- 8  NIGHT: a chain of survivors on the wall stairs passes cannonballs hand to hand (wide, from the foot of the stairs)
local CHAIN = 8
local function chain(S, lt)
  local st = cache(S, "stairs", function() local t = {}; for i = 1, CHAIN + 1 do local f = workspace.Stage.Stairs; t[i] = f:FindFirstChild("St" .. (2 + (i - 1) * 3 + 1 - 1)) end; return t end)
  local cyc = (lt * 1.1) % 1
  for i = 1, CHAIN do
    local v, b = S.act("V" .. i), S.act("Ball" .. i)
    local a, c = st[i], st[i + 1]
    if v and a then M.idle(v, lt, i) end
    if b and a and c then
      local pa = a.Position + V3(0, 3.4, 0); local pc = c.Position + V3(0, 3.4, 0)
      b.CFrame = CF(pa:Lerp(pc, cyc) + V3(0, 1.0 * sin(cyc * pi), 0))
    elseif b then hide(b) end
    local bite = S.act("Bite" .. i)
    if bite and a then bite.CFrame = CF(a.Position + V3(0, 5.2 + 0.18 * sin(lt * 9 + i), 0) + V3(a.CFrame.LookVector.X, 0, a.CFrame.LookVector.Z) * 0.9) end
  end
end
mk(308, 13.50, 15.50, NIGHT, function(lt, dur, k, S)
  giantStand(S, K.STAND, R + 6, 0)
  for i = 1, CHAIN do local v = S.act("V" .. i); local st = workspace.Stage.Stairs:FindFirstChild("St" .. (2 + (i - 1) * 3)); if v and st then local pos = st.Position; H.place(v, V3(pos.X, st.Position.Y + st.Size.Y / 2, pos.Z), H.yaw(pos, pos + st.CFrame.LookVector * 5)) end end
  chain(S, lt)
  local cam = K.polar(90, 36) + V3(0, 30, 0); cam = cam:Lerp(K.polar(86, 35) + V3(0, 28, 0), S.ease(k))
  return look(cam, K.polar(52, 38) + V3(0, 18, 0)), 56
end)
-- 9  close, low, side-on: ball in hand, loaf in mouth (a push between two survivors)
mk(309, 15.50, 18.00, NIGHT, function(lt, dur, k, S)
  giantStand(S, K.STAND, R + 6, 0)
  for i = 1, CHAIN do local v = S.act("V" .. i); local st = workspace.Stage.Stairs:FindFirstChild("St" .. (2 + (i - 1) * 3)); if v and st then local pos = st.Position; H.place(v, V3(pos.X, st.Position.Y + st.Size.Y / 2, pos.Z), H.yaw(pos, pos + st.CFrame.LookVector * 5)) end end
  chain(S, lt + 0.35)
  local s4 = workspace.Stage.Stairs:FindFirstChild("St8"); local pos = s4 and s4.Position or K.polar(52, 38)
  local cam = (K.polar(88, 35.5) + V3(0, 28.2, 0)):Lerp(K.polar(84, 35.5) + V3(0, 27.4, 0), S.ease(k))   -- from the high end of the stairs, looking back down the line of hands, the giant looming beyond
  return look(cam, K.polar(50, 38) + V3(0, 21, 0)), lerp(68, 64, S.ease(k)), 0.003
end)
-- 10 Pebble at the top with the cannon, eating a loaf himself (night, 3/4 front, low)
mk(310, 18.00, 21.00, NIGHT, function(lt, dur, k, S)
  giantStand(S, K.STAND, R + 6, 0)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10); rig.aim(26, 0)
  local mouth = P + OUT * 3.4 + V3(0, 1.7, 0) + TAN * 0.2
  local loaf = S.act("PebLoaf"); if loaf then local u = sm(0.15, 0.6, lt / dur); local bite = (lt * 5) % 1
    loaf.Size = V3(1.9, 1.0, 1.0) * (1 - 0.55 * sm(0.4, 0.95, lt / dur)); loaf.CFrame = CF(mouth + V3(0, 0.4 * sin(lt * 9) * u, 0)) end
  for i = 1, 6 do local b = S.act("Stack" .. i); if b then local row = i <= 3 and 0 or (i <= 5 and 1 or 2); local col = i <= 3 and i or (i <= 5 and i - 3.5 or 0.5)
    b.Size = V3(1.5, 1.5, 1.5); b.CFrame = CF(P - TAN * 5 + TAN * (col * 1.6 - 3.2 + 3.2) + V3(0, 0.75 + row * 1.3, 0) - OUT * 1) end end
  local cam = (P + OUT * 15 + TAN * 9 + V3(0, 3.4, 0)):Lerp(P + OUT * 12.5 + TAN * 7.5 + V3(0, 3.6, 0), S.ease(k))
  return look(cam, P + V3(0, 3.4, 0) + OUT * 0.8), 50, 0.003
end)
-- 11-13 [COMMENT BUILD] block (about 9-10 s), FILLED TONIGHT. 311 = the comment as a carved plaque with its like count (push in); 312 = the name plate reveal; 313 = the build working (reserved stub)
local function plaqueShot(S, k, name, pos, face, camFrom, camTo, fov)
  local p = S.act(name); if p then p.CFrame = CF(pos, pos + face) * ANG(0, rad(180), 0) end
  local cam = camFrom:Lerp(camTo, S.ease(k)); return look(cam, pos), fov or 44
end
mk(311, 21.00, 24.50, DAWN, function(lt, dur, k, S)
  giantStand(S, K.STAND, R + 2, 0)
  local pos = V3(CX + 6, GY + 6.5, CZ + 20); local face = V3(-0.35, 0, 1).Unit
  local like = S.act("LikeCount"); if like then like.CFrame = CF(pos + V3(0, -3.6, 0) + face * 0.1, pos + V3(0, -3.6, 0) + face) * ANG(0, rad(180), 0) end
  return plaqueShot(S, k, "CommentPlaque", pos, face, pos + face * 15 + V3(1, -2.5, 0), pos + face * 11 + V3(0.5, -1.5, 0), 46)
end)
mk(312, 24.50, 27.50, DAWN, function(lt, dur, k, S)
  giantStand(S, K.STAND, R + 2, 0)
  local pos = V3(CX - 6, GY + 5.5, CZ + 22); local face = V3(0.3, 0, 1).Unit
  local np = S.act("NamePlate"); local u = sm(0.1, 0.7, lt / dur)
  if np then np.CFrame = CF(pos + V3(0, -0.2 + 1.6 * (1 - u), 0), pos + face) * ANG(0, rad(180), 0); np.Size = V3(8.0, 1.8, 0.25) * (0.5 + 0.5 * eout(u)) end
  local bf = S.act("BuiltFrom"); if bf then bf.CFrame = CF(pos + V3(0, 2.4, 0), pos + V3(0, 2.4, 0) + face) * ANG(0, rad(180), 0) end
  return look(pos + face * 13 + V3(-2, 0.5, 0), pos + V3(0, 0.6, 0)), 46
end)
mk(313, 27.50, 31.00, DAWN, function(lt, dur, k, S)   -- RESERVED: replace with the real "one shot of it working" once the build is chosen
  local g = giantStand(S, K.STAND, R, 0); K.snapTo(g, "RightHand", K.pebblePost() + OUT * 2 + V3(0, 3, 0), V3(1, 1, 1), 6)
  local cam = K.polar(PA + 35, 52) + V3(0, 4, 0)
  return look(cam, V3(CX + sin(rad(PA)) * 44, K.topY() + 2, CZ + cos(rad(PA)) * 44)), 58
end)
-- 14 BUT THE WALL WAS STILL TOO SHORT / lifted the roof like a lid: the hand comes over the wall (low, inside, looking up at the hand)
local function roofCF(S) local m = S.stage:FindFirstChild("Bakery3"); return m and m:FindFirstChild("BakeryRoof") end
local function roofLift(S, u, wob)   -- u 0..1: roof rises with a tilt; returns its pivot position
  local roof = roofCF(S); if not roof then return K.polar(K.BAKE_A, K.BAKE_R) + V3(0, 10, 0) end
  local rest = roof:GetAttribute("Rest")
  local cf = rest * CF(0, 16 * u, -3 * u) * ANG(rad(-18) * u + (wob or 0), rad(8) * u, rad(10) * u)
  roof:PivotTo(cf); return cf.Position
end
mk(314, 31.00, 34.00, DAWN, function(lt, dur, k, S)
  local p = lt / dur
  local g = giantStand(S, K.REACH, R - 8, 0)
  local lift = sm(0.45, 0.85, p); local rp = roofLift(S, lift)
  local approach = sm(0.0, 0.45, p)
  local tgt = V3(rp.X, rp.Y + 1.2, rp.Z)
  K.snapTo(g, "RightHand", tgt:Lerp(tgt + K.out(A) * 20 + V3(0, 14, 0), 1 - approach), V3(1, 1, 1), 18)   -- the hand sweeps in from over the wall, then carries the roof up
  if lt > dur * 0.45 and once(S, "lid") then H.burst(S, "Dust", K.polar(K.BAKE_A, K.BAKE_R) + V3(0, 8.5, 0), 30) end
  local cam = K.polar(K.BAKE_A - 34, 14) + V3(0, 2.4, 0); cam = cam:Lerp(K.polar(K.BAKE_A - 30, 15) + V3(0, 2.8, 0), S.ease(k))
  return look(cam, tgt:Lerp(K.polar(K.BAKE_A, K.BAKE_R) + V3(0, 9, 0), 0.5)), 62, (lt > dur * 0.45 and lt < dur * 0.6) and 0.025 or 0.004
end)
-- 15 inside the bakery looking straight up: the roof tilts away, open sky, loaves on the shelf
mk(315, 34.00, 36.40, DAWN, function(lt, dur, k, S)
  local p = lt / dur
  local g = giantStand(S, K.REACH, R - 8, 0)
  local rp = roofLift(S, 1, 0.05 * sin(lt * 3)); K.snapTo(g, "RightHand", rp + V3(0, 1.2, 0), V3(1, 1, 1), 18)
  local bk = K.polar(K.BAKE_A, K.BAKE_R); local bo = K.out(K.BAKE_A); local bt = K.tan(K.BAKE_A)
  local cam = (bk - bo * 36 + bt * 9 + V3(0, 3.0, 0)):Lerp(bk - bo * 32 + bt * 7 + V3(0, 3.8, 0), S.ease(k))
  return look(cam, bk + V3(0, lerp(14, 19, sm(0.0, 0.8, p)), 0) + bo * 5), lerp(70, 66, S.ease(k)), 0.006
end)
-- 16 Pebble's eyes go wide (that is his bakery): extreme close, three-quarter, from above
mk(316, 36.40, 37.60, DAWN, function(lt, dur, k, S)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10); rig.aim(20, 0)
  local g = giantStand(S, K.REACH, R - 8, 0); roofLift(S, 1)
  local pulse = sm(0.05, 0.2, lt) * (1 - sm(0.5, 0.9, lt))
  rig.Model:ScaleTo(K.PEBS * (1 + 0.1 * pulse))
  local kp = K.kneePos(g) + (-OUT) * 3.6; local trun = P + V3(0, 3.2, 0)
  local pitchKnee = math.deg(math.atan2(kp.Y - trun.Y, (V3(kp.X, 0, kp.Z) - V3(trun.X, 0, trun.Z)).Magnitude))
  rig.aim(lerp(24, pitchKnee, sm(0.1, 0.7, (lt + 0.5) / (dur + 1))), 0)
  local cam = (P - OUT * 19 - TAN * 11 + V3(0, 9.0, 0)):Lerp(P - OUT * 17 - TAN * 10 + V3(0, 8.4, 0), S.ease(k))
  local aim = (P + OUT * 2 + V3(0, 3.4, 0)):Lerp(kp, 0.45)
  return look(cam, aim), lerp(62, 58, S.ease(k)), 0.003
end)
-- 17 PEBBLE COULD NOT REACH ITS CHIN: side profile on the wall top, chin tiny and far, the barrel tilts down to the knee
mk(317, 37.60, 40.00, DAWN, function(lt, dur, k, S)
  local g = giantStand(S, K.STAND, R, 0)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10)
  local kp = K.kneePos(g) + (-OUT) * 3.6; local trun = P + V3(0, 3.2, 0)
  local pitchKnee = math.deg(math.atan2(kp.Y - trun.Y, (V3(kp.X, 0, kp.Z) - V3(trun.X, 0, trun.Z)).Magnitude))
  rig.aim(lerp(58, pitchKnee, sm(0.3, 0.8, lt / dur)), 0)
  local cam = (P + TAN * 40 + OUT * 14 + V3(0, 8, 0)):Lerp(P + TAN * 36 + OUT * 14 + V3(0, 7, 0), S.ease(k))
  return look(cam, P + OUT * 17 + V3(0, 7, 0) * 0.9 + V3(0, 0, 0)), 62, 0.003
end)
-- 18 THE KNEECAP POPPED OFF LIKE A BOTTLE CAP: slow-mo, low beside the knee; the ball arrives, the kneecap spins away, the leg wobbles
mk(318, 40.00, 42.00, DAWN, function(lt, dur, k, S)
  local g = giantStand(S, K.STAND, R, 0)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10)
  local kneeBone = K.kneePos(g); local cap0 = kneeBone + (-OUT) * 3.6
  local shot = cache(S, "shot", function() local s = rig.fire(cap0); return s end)
  local rt = lt * 0.5
  shot:seek(math.min(rt, shot.duration))
  local imp = shot.impactTime * 2        -- local seconds at which the ball lands
  local u = math.max(0, lt - imp)
  -- leg wobble after the hit
  local wob = (u > 0) and (sin(u * 16) * 6 * math.max(0, 1 - u / 1.0)) or 0
  K.pose(g, K.mix(K.STAND, {RightUpLeg = {wob, 0, 0}, RightLeg = {-wob * 1.5, 0, 0}, LeftUpLeg = {wob * 0.4, 0, 0}}, 1)); K.place(g, A, R, 0); K.alignKnee(g, A)
  local cap = S.act("Kneecap")
  K.fill(S, cap0 + TAN * -12 - OUT * 4 + V3(0, 4, 0), 3.2, 48)
  if cap then cap.Color = Color3.fromRGB(236, 224, 196); cap.Material = Enum.Material.SmoothPlastic end
  if cap then
    if u <= 0 then cap.CFrame = CF(cap0)
    else cap.CFrame = CF(cap0 + V3((-OUT).X * 0 + OUT.X * 9 * u + TAN.X * 4 * u, 14 * u - 0.5 * 40 * u * u, OUT.Z * 9 * u + TAN.Z * 4 * u)) * ANG(u * 11, u * 7, u * 3) end
  end
  if u > 0 and once(S, "bottlecap") then H.burst(S, "Spark", cap0, 40); H.burst(S, "Dust", cap0, 14) end
  local tag = S.act("Pop")
  local cam = (cap0 + TAN * -14 - OUT * 6 + V3(0, 2.0, 0)):Lerp(cap0 + TAN * -12 - OUT * 7 + V3(0, 3.0, 0), S.ease(k))
  if tag then local tu = sm(imp + 0.05, imp + 0.25, lt); if tu > 0 then tag.Transparency = 0; tag.CFrame = CF(cap0 + V3(0, 3.6 + 1.2 * tu, 0), cam) * ANG(0, rad(180), 0); tag.Size = V3(5.6, 2.4, 0.05) * (0.4 + 0.6 * eout(tu)) else hide(tag) end end
  local sh = (u > 0 and u < 0.18) and 0.05 or 0.004
  return look(cam, cap0 + V3(0, 1.0 + 3.5 * clamp(u, 0, 1) * 0.5, 0)), lerp(50, 44, S.ease(k)), sh
end)
return L
