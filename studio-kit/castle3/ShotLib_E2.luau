-- ReplicatedStorage.ShotLib_E2 (Claude, 12-10): shots 19-33 of "THE LAST CASTLE DAY 3" (keys 319-333): the kneel, the skull, the egg, the dragon, the asks, the last look.
-- ESTIMATED times (3.4 words/s). Retime by editing t0/t1 only; shot functions run on local seconds.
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
local DROP = K.KNEEL_DROP
local OUT, TAN = K.out(PA), K.tan(PA)
local DAWN = "sunset"
local PAD = 0.5   -- extra head and tail around every shot so it can be retimed to the real voice; fn still gets the ORIGINAL local seconds (lt runs -PAD .. dur+PAD)
local function mk(n, t0, t1, light, fn)
  local h = (t0 > 0.01) and PAD or 0
  L[n] = {t0 = t0 - h, t1 = t1 + PAD, light = light, settle = 1.0,
    init = function(S) pcall(function() workspace.Terrain.Decoration = false end) end,
    update = function(t, k, S) if workspace.Terrain.Decoration then workspace.Terrain.Decoration = false end return fn(t - t0, t1 - t0, clamp((t - t0) / (t1 - t0), 0, 1), S) end}
end
local P0 = K.pebblePost
local function stonesNear(S, pos, rr) return cache(S, "sn" .. floor(pos.X) .. floor(pos.Z), function() local a = {}; local w = S.stage:FindFirstChild("StoneWall")
  if w then for _, p in ipairs(w:GetChildren()) do if (p.Position - pos).Magnitude < rr then a[#a + 1] = p end end end; return a end) end
local function glowStones(S, pos, rr, t, t0, dur)
  local u = t - t0
  for _, p in ipairs(stonesNear(S, pos, rr)) do
    local d = (p.Position - pos).Magnitude / rr; local on = u > d * 0.5 and u < d * 0.5 + dur
    if not p:GetAttribute("Base") then p:SetAttribute("Base", p.Color) end
    p.Material = on and Enum.Material.Neon or Enum.Material.Slate; p.Color = on and Color3.fromRGB(255, 205, 90) or p:GetAttribute("Base")
  end
end
-- ===== the kneel: u 0 (standing) .. 1 (knees down, chin on the wall). The solver puts the chin on the real wall top =====
local function kneelSol(S) return cache(S, "ks", function()
  local g = K.giant(); K.pose(g, K.KNEEL); K.place(g, A, R, -DROP); K.alignKnee(g, A); return K.kneelSolve(g) end) end
local function giantKneel(S, u, dyExtra)
  local g = K.giant(); local ks = kneelSol(S)
  K.pose(g, K.mix(K.STAND, K.KNEEL, u)); K.place(g, A, R + ks.dr * u, -DROP * u + ks.dy * u + (dyExtra or 0)); K.alignKnee(g, A)
  return g, ks
end
local function popTag(S, name, pos, cam, t, t0, size, rise)
  local p = S.act(name); if not p then return end
  local u = sm(t0, t0 + 0.2, t); if u <= 0 then hide(p) return end
  p.CFrame = CF(pos + V3(0, (rise or 0.8) * sm(t0, t0 + 0.8, t), 0), cam) * ANG(0, rad(180), 0); p.Size = size * (0.4 + 0.6 * eout(u))
end
local function sideCam(M0, dist, y, wantGiantLeft)   -- tangent-side camera; flips so the giant (outward) sits on the left of frame
  for _, s in ipairs({1, -1}) do
    local pos = V3(M0.X, y, M0.Z) + TAN * s * dist; local lv = (M0 - pos).Unit; local right = lv:Cross(V3(0, 1, 0)).Unit
    if (OUT:Dot(right) < 0) == (wantGiantLeft ~= false) then return pos end
  end
  return V3(M0.X, y, M0.Z) + TAN * dist
end
local function shadow(S, pos, w, h, alpha)
  local p = cache(S, "shadow", function() local q = Instance.new("Part"); q.Name = "WingShadow"; q.Shape = Enum.PartType.Cylinder; q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CastShadow = false
    q.Color = Color3.new(0, 0, 0); q.Material = Enum.Material.SmoothPlastic; q.Parent = S.stage; return q end)
  p.Size = V3(0.2, h, w); p.CFrame = CF(pos.X, GY + 0.15, pos.Z) * ANG(0, 0, pi / 2); p.Transparency = 1 - alpha
end
-- 19 THE GIANT DROPPED TO ITS KNEES, CHIN LANDED ON THE WALL YOU BUILT (SHARE MOMENT): side-on wide, low-ish; the wall holds, every stone flashes gold
mk(319, 42.00, 45.00, DAWN, function(lt, dur, k, S)
  local p = lt / dur
  local u = sm(0.05, 0.62, p); local land = p >= 0.62
  local bounce = land and (-0.5 * math.max(0, 1 - (p - 0.62) * 6) * math.abs(sin((p - 0.62) * 22))) or 0
  local g, ks = giantKneel(S, u, bounce)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10); rig.aim(30, 0)
  local chin = K.chinPos(g)
  if land and once(S, "thud") then H.burst(S, "Dust", V3(chin.X, K.topY(), chin.Z), 60); H.burst(S, "Spark", V3(chin.X, K.topY() + 1, chin.Z), 30) end
  if land then glowStones(S, V3(chin.X, K.topY(), chin.Z), 36, p, 0.62, 0.7) end
  local M0 = V3(chin.X, 18, chin.Z) - OUT * 8
  local cam = sideCam(M0, 82, 12, true); cam = cam + OUT * lerp(0, -6, S.ease(k))
  return look(cam, M0 + V3(0, 6, 0)), 54, (land and p < 0.75) and 0.06 or 0.003
end)
-- 20 close from inside the castle, low: the chin resting on the stones above the wall top; gold flash running along the wall
mk(320, 45.00, 47.00, DAWN, function(lt, dur, k, S)
  local g = giantKneel(S, 1, 0)
  local chin = K.chinPos(g); local P = P0(); local rig = K.pebble(S, P, P + OUT * 10); rig.aim(30, 0)
  glowStones(S, V3(chin.X, K.topY(), chin.Z), 36, lt, 0.0, 0.9)
  local cam = (K.polar(A - 7, 30) + V3(0, 2.6, 0)):Lerp(K.polar(A - 6, 28) + V3(0, 3.4, 0), S.ease(k))
  return look(cam, chin + V3(0, 1.0, 0)), 56, 0.004
end)
-- 21 NOW THE GIANT WAS FACE TO FACE WITH A SNAIL: profile two-shot. Hold. Music stops.
mk(321, 47.00, 50.00, DAWN, function(lt, dur, k, S)
  local g = giantKneel(S, 1, 0)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10)
  local eye = K.eyeMid(g)
  rig.aim(math.deg(math.atan2(eye.Y - (P.Y + 3.2), (V3(eye.X, 0, eye.Z) - V3(P.X, 0, P.Z)).Magnitude)), 0)
  local M0 = (eye + (P + V3(0, 2.5, 0))) / 2
  local cam = sideCam(M0, 30 - 2 * S.ease(k), M0.Y - 1.0, true)
  return look(cam, M0 + V3(0, 0.3, 0)), 44, 0.0
end)
-- 22 PEBBLE FIRED ONCE: extreme close on the fuse, sliding down the barrel to the muzzle; the flash holds at the mid-fire pose
mk(322, 50.00, 51.00, DAWN, function(lt, dur, k, S)
  local g = giantKneel(S, 1, 0)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10)
  local eye = K.eyeMid(g)
  local fire = lt >= dur * 0.5
  local fz = fire and cache(S, "fz", function() return rig.fire(eye) end) or nil
  if not fire then rig.aim(math.deg(math.atan2(eye.Y - (P.Y + 3.2), (V3(eye.X, 0, eye.Z) - V3(P.X, 0, P.Z)).Magnitude)), 0)
    if floor(lt * 30) ~= S._f then S._f = floor(lt * 30); local b = rig.Model:FindFirstChild("Recoil barrel"); if b then local cf, sz = b:GetBoundingBox(); H.burst(S, "Spark", (cf * CF(0, sz.Y * 0.5, sz.Z * 0.5)).Position, 2) end end
  else fz:seek(math.min(0.084, (lt - dur * 0.5) * 0.17)) end
  local b = rig.Model:FindFirstChild("Recoil barrel"); local cf, sz = b:GetBoundingBox()
  local back, front = (cf * CF(0, sz.Y * 0.9, sz.Z * 0.5)).Position, (cf * CF(0, sz.Y * 0.4, -sz.Z * 0.7)).Position
  local cam = back:Lerp(front, sm(0.0, 0.55, lt / dur)) + cf.RightVector * 0.9
  return look(cam, cam + (front - back).Unit * 5 + V3(0, 0.3, 0)), 38, 0.004
end)
-- 23 THE SKULL FLEW OFF... LIKE A DROPPED BOX OF BLOCKS: ONE shot, ~4.5 s. Camera on the wall top beside Pebble; the skull pops, tracks up and away; bones fall outside the wall
mk(323, 51.00, 55.50, DAWN, function(lt, dur, k, S)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10)
  local ks = kneelSol(S); local g = K.giant()
  local HIT = 0.12                    -- seconds after the shot starts that the ball lands
  local u = lt - HIT
  local function kneelPlace(extra, spec) K.pose(g, spec); K.place(g, A, R + ks.dr, -DROP + ks.dy - (extra or 0)); K.alignKnee(g, A) end
  -- one-time caches (all measured on the clean kneel pose, BEFORE the collapse pose is applied)
  local st = cache(S, "st", function()
    kneelPlace(0, K.KNEEL)
    local eye = K.eyeMid(g); local lcf = CFrame.lookAt(eye + V3(0, 1.0, 0), eye + V3(0, 1.0, 0) - OUT)
    local sk = K.skullProxy(S.stage, lcf, 1.0); local ch = K.chunks(S.stage, g, 56)
    return {eye = eye, lcf = lcf, skull = sk, chunks = ch}
  end)
  local shot = cache(S, "shot", function() return rig.fire(st.eye) end)
  shot:seek(clamp(shot.impactTime - HIT + lt, 0, shot.duration))
  -- the kneel pose, then the collapse
  local col = sm(0.0, 1.0, u / 1.0); local sink = sm(0.0, 0.3, u / 1.0)
  kneelPlace(u > 0 and 5 * col or 0, u > 0 and K.mix(K.KNEEL, K.COLLAPSE, col) or K.KNEEL)
  K.hideHead(g, u > 0 and sink or 0)
  -- proxy skull launched
  if u <= 0 then st.skull:PivotTo(st.lcf) else
    local vel = OUT * 15 + TAN * 5 + V3(0, 34, 0)
    local pos = st.lcf.Position + vel * u + V3(0, -0.5 * 38 * u * u, 0)
    local gy = GY + 6.5
    if pos.Y < gy then pos = V3(pos.X, gy + math.abs(sin(u * 6)) * 0.6 * math.max(0, 1 - (u - 1.6) * 0.6), pos.Z) end
    local spin = math.min(u, 2.2)
    st.skull:PivotTo(CF(pos) * st.lcf.Rotation * ANG(spin * 7, spin * 3, spin * 2))
  end
  local mp = g:FindFirstChild("Mesh_0")
  if u > 0.25 then K.chunkStep(st.chunks, u - 0.25, OUT, GY) else for _, c in ipairs(st.chunks:GetChildren()) do hide(c) end end
  if mp then mp.Transparency = sm(0.25, 0.9, u) end
  if u > 0 and once(S, "flash") then H.burst(S, "Spark", st.eye, 40); H.burst(S, "Dust", st.eye, 30) end
  if u > 0.25 and once(S, "pile") then H.burst(S, "Dust", K.polar(A, 54) + V3(0, 4, 0), 60) end
  if u > 0.9 and once(S, "pile2") then H.burst(S, "Dust", K.polar(A + 8, 56) + V3(0, 3, 0), 60) end
  -- camera: wall top beside Pebble, looking at the skull, then up and away with it
  local cam = P - TAN * 9 - OUT * 0.5 + V3(0, 3.4, 0)
  local skullPos = st.skull:GetPivot().Position
  local aim = (u <= 0) and st.eye or skullPos:Lerp(st.eye + V3(0, -10, 0) + OUT * 6, sm(1.6, 3.2, u))
  local fov = lerp(60, 66, sm(0.0, 2.5, u))
  return look(cam, aim), fov, (u > 0 and u < 0.5) and 0.06 * (1 - u / 0.5) or 0.004
end)
-- 24 the crowd cheers, Pebble blows the smoke off the cannon (inside, low, crowd in the foreground)
mk(324, 55.50, 57.00, DAWN, function(lt, dur, k, S)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10)
  local ks = kneelSol(S); local g = K.giant()
  local sh = cache(S, "shot", function() rig.aim(30, 0); return rig.fire(P + OUT * 60 + V3(0, 30, 0)) end)
  sh:seek(clamp(0.5 + lt * 0.12, 0, sh.duration))
  if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  for i = 1, 26 do local m = S.act("V" .. i); if not m then break end
    local pp = m:GetPivot().Position; H.place(m, V3(pp.X, GY, pp.Z), H.yaw(V3(pp.X, 0, pp.Z), P))
    M.gesture(m, lt, "cheer", (i % 7) * 0.05, {loop = true, seed = i}) end
  local pile = cache(S, "chunks", function() K.pose(g, K.KNEEL); K.place(g, A, R + ks.dr, -DROP + ks.dy); K.alignKnee(g, A); local c = K.chunks(S.stage, g, 56); K.chunkStep(c, 3.2, OUT, GY); return c end)
  local cam = (K.polar(PA - 6, 26) + V3(0, 2.2, 0)):Lerp(K.polar(PA - 5, 24) + V3(0, 2.6, 0), S.ease(k))
  return look(cam, P + V3(0, 3.0, 0)), 56, 0.003
end)
-- ===== the egg =====
local function tower(S) return K.towerParts(S) end
local function cracks(S, u)
  local t = tower(S); local grp = S.stage:FindFirstChild("EggCracks"); if not grp then return end
  local door = workspace.Bank.Worlds.LastCastle.Set.OldTower:FindFirstChild("TowerDoor"); local dp = door and door:GetPivot().Position or t.center + V3(-3, 3, 0)
  local a0 = math.atan2(dp.X - t.center.X, dp.Z - t.center.Z)
  for _, c in ipairs(grp:GetChildren()) do
    local s, aa, hh = c:GetAttribute("S"), c:GetAttribute("A"), c:GetAttribute("Hh")
    local reach = sm(s * 0.5, s * 0.5 + 0.5, u)
    local y = GY + 2 + hh * (t.height - 2) * (0.25 + 0.75 * clamp(u * 1.3, 0, 1))
    if reach <= 0 or y > GY + 2 + (t.height - 2) * clamp(u * 1.4, 0, 1) then hide(c) else
      local az = a0 + (aa - 3.14) * 0.38 * (0.4 + hh)
      local pos = V3(t.center.X + sin(az) * (t.radius + 0.15), y, t.center.Z + cos(az) * (t.radius + 0.15))
      c.CFrame = CF(pos, pos + V3(sin(az), 0, cos(az))) * ANG(rad(80 + (aa * 17) % 40), 0, (aa * 9) % 1 - 0.5); c.Size = V3(0.35, 0.35, 3 + 6 * reach)
    end
  end
  local gl = S.act("EggGlow"); if gl then local l = gl:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 6 * sm(0.3, 1.0, u) end; gl.CFrame = CF(t.center + V3(0, t.height * 0.6, 0)) end
end
local function doorOpen(S, a)
  local d = workspace.Bank.Worlds.LastCastle.Set.OldTower:FindFirstChild("TowerDoor"); local rest = d and d:GetAttribute("Rest"); if not rest then return end
  local hinge = rest.Position - rest.RightVector * 2.0
  d:PivotTo(CF(hinge) * ANG(0, a, 0) * CF(-hinge) * rest)
end
-- 25 THEN THE OLD TOWER... CRACKED OPEN LIKE AN EGG: cracks run up from the open door (low, push in). The cheer has cut off.
mk(325, 57.00, 59.50, DAWN, function(lt, dur, k, S)
  local t = tower(S); K.towerReset(S); doorOpen(S, -1.9)
  local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  local u = lt / dur; cracks(S, u)
  local dp = workspace.Bank.Worlds.LastCastle.Set.OldTower.TowerDoor:GetPivot().Position
  local dirTo = (V3(dp.X, 0, dp.Z) - V3(t.center.X, 0, t.center.Z)); dirTo = dirTo.Magnitude > 0 and dirTo.Unit or V3(-1, 0, 0)
  local cam = (t.center + dirTo * (t.radius + 15) + V3(0, 3.0, 0)):Lerp(t.center + dirTo * (t.radius + 9) + V3(0, 4.0, 0), S.ease(k)) + TAN * 0
  return look(cam, V3(dp.X, GY + t.height * (0.15 + 0.35 * u), dp.Z)), lerp(56, 48, S.ease(k)), 0.003 + 0.04 * sm(0.5, 1.0, u)
end)
-- 26 shell pieces fall away like eggshell, cyan light inside (tilt up from the base, from the courtyard side)
mk(326, 59.50, 62.00, DAWN, function(lt, dur, k, S)
  local t = tower(S); doorOpen(S, -1.9)
  local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  local u = lt / dur; K.towerCrack(S, sm(0.08, 0.92, u)); cracks(S, 1)
  if u > 0.3 and once(S, "shards") then H.burst(S, "Dust", t.center + V3(0, t.height * 0.8, 0), 70) end
  local cam = (t.center + V3(26, 2.2, 8)):Lerp(t.center + V3(22, 3.4, 10), S.ease(k))
  return look(cam, t.center + V3(0, lerp(t.height * 0.4, t.height * 1.1, sm(0.1, 0.9, u)), 0)), 62, 0.03
end)
-- ===== the dragon =====
local function dragonRoot(pos, facing) return CFrame.lookAt(pos, V3(facing.X, pos.Y, facing.Z)) end
local function peb() return P0() end
-- 27 A DRAGON MADE OF BONES CLIMBED OUT: low from the courtyard, claws over the rim, the head rises
mk(327, 62.00, 64.50, DAWN, function(lt, dur, k, S)
  local t = tower(S); K.towerCrack(S, 1); doorOpen(S, -1.9)
  local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  local dr = K.dragon(); local u = lt / dur
  local pos = V3(t.center.X, t.top - 12 + 15 * sm(0.0, 0.8, u), t.center.Z)
  local root = dragonRoot(pos, peb()) * ANG(rad(-14 * (1 - sm(0.5, 1, u))), 0, 0)
  K.dragonPose(dr, root, 0.35 * sin(lt * 2.5), 0.12 + 0.1 * sm(0.4, 1.0, u), sm(0.6, 0.9, u), 0, rad(-12) * sm(0.2, 0.8, u))
  cracks(S, 1)
  local cam = (t.center + V3(18, 1.8, 14)):Lerp(t.center + V3(16, 2.6, 12), S.ease(k))
  return look(cam, V3(t.center.X, t.top + 2 + 4 * sm(0.1, 0.9, u), t.center.Z)), lerp(60, 54, S.ease(k)), 0.02 * (1 - sm(0.6, 1, u)) + 0.003
end)
-- 28 WITH WINGS WIDER THAN OUR CASTLE: wide from the wall top, the wings spread, the shadow slides across the courtyard
mk(328, 64.50, 67.00, DAWN, function(lt, dur, k, S)
  local t = tower(S); K.towerCrack(S, 1); doorOpen(S, -1.9)
  local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  local dr = K.dragon(); local u = lt / dur
  local pos = V3(t.center.X, t.top + 3 + 22 * sm(0.0, 1.0, u), t.center.Z) + (peb() - t.center) * 0.12 * sm(0.3, 1.0, u)
  local root = dragonRoot(pos, peb()) * ANG(rad(-10), 0, 0)
  K.dragonPose(dr, root, sin(lt * 5.5) * 0.9, sm(0.0, 0.55, u), 0.8, 0, rad(-6))
  shadow(S, V3(pos.X, 0, pos.Z) + (V3(CX, 0, CZ) - V3(pos.X, 0, pos.Z)) * (0.2 + 0.5 * u), 130, 70, 0.55 * sm(0.15, 0.5, u))
  local P = P0()
  local cam = P + V3(-4, 3.0, 2) - OUT * 3; cam = cam:Lerp(cam + OUT * -1.5 + V3(0, 1, 0), S.ease(k))
  return look(cam, V3(pos.X, pos.Y - 4, pos.Z):Lerp(V3(CX, 20, CZ), 0.25)), lerp(78, 70, S.ease(k)), 0.004
end)
-- 29 A WALL CANNOT STOP SOMETHING THAT FLIES, SO WE NEED A STONE ROOF: straight down, the ghost roof, stones filling in, the dragon's shadow crossing
local function flyPos(u) local a = u * 2.2; return V3(CX + sin(a) * 30, 70 + 4 * sin(u * 5), CZ + cos(a) * 30) end
mk(329, 67.00, 71.00, DAWN, function(lt, dur, k, S)
  local t = tower(S); K.towerCrack(S, 1); doorOpen(S, -1.9)
  local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  local u = lt / dur; local dr = K.dragon()
  local pos = flyPos(u + 0.1); local nxt = flyPos(u + 0.12)
  K.dragonPose(dr, CFrame.lookAt(pos, nxt) * ANG(0, 0, rad(12)), sin(lt * 4.6) * 0.8, 1.0, 0.3, 0, 0)
  shadow(S, V3(pos.X, 0, pos.Z) + V3(8, 0, 6), 120, 65, 0.5)
  local fill = S.stage:FindFirstChild("RoofStones")
  if fill then local n = floor(90 * sm(0.1, 0.9, u))
    for i, s in ipairs(fill:GetChildren()) do
      if i <= n then local lu = clamp((u - 0.1 - (i / 90) * 0.7) / 0.1, 0, 1); local y = lerp(s:GetAttribute("Y") + 40, s:GetAttribute("Y"), eout(lu))
        s.CFrame = CF(s:GetAttribute("X"), y, s:GetAttribute("Z")) * ANG(0, s:GetAttribute("R"), 0) else hide(s) end
    end end
  local a = u * 0.6
  local cam = V3(CX + sin(a) * 10, 128, CZ + cos(a) * 10)
  return CFrame.lookAt(cam, V3(CX, 0, CZ)) * ANG(0, 0, a * 0.5), 62, 0.003
end)
-- 30 THAT TAKES N SHARES AND N LOAVES: low dolly along the bread crates, the ghost roof beams above, the dragon's shadow sweeping over the lens
mk(330, 71.00, 75.00, DAWN, function(lt, dur, k, S)
  local t = tower(S); K.towerCrack(S, 1); doorOpen(S, -1.9)
  local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  local u = lt / dur
  local pos = flyPos(0.5 + u * 0.4)
  shadow(S, V3(CX - 14 + 36 * u, 0, CZ + 12), 90, 50, 0.5)
  local cam = V3(CX - 15 + 24 * u, 2.8, CZ + 7.5)
  return look(cam + V3(8, 0.2, 0), V3(CX - 7 + 24 * u, 3.0 + 7 * sm(0.4, 1.0, u), CZ + 12)), 58, 0.002
end)
-- 31 FOLLOW TO BECOME A SURVIVOR: the gate opens for one more survivor running in under the dragon's shadow
mk(331, 75.00, 80.00, DAWN, function(lt, dur, k, S)
  local t = tower(S); K.towerCrack(S, 1); doorOpen(S, -1.9)
  local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  local u = lt / dur; H.gate(sm(0.0, 0.2, u))
  local out, inside = V3(CX, GY, 66), V3(CX, GY, 34)
  local v = S.act("V1"); if v then M.walk(v, lt, 0.5, dur - 0.5, out, inside, {y = GY + (v:GetAttribute("Hip") or 3)}) end
  local vp = v and v:GetPivot().Position or inside
  local pos = V3(CX + 20 - 34 * u, 62, CZ + 90 - 30 * u); local dr = K.dragon()
  K.dragonPose(dr, CFrame.lookAt(pos, V3(CX, 60, CZ)) * ANG(0, 0, rad(8)), sin(lt * 4) * 0.7, 1.0, 0.2, 0, 0)
  shadow(S, V3(vp.X, 0, vp.Z) + V3(0, 0, -5), 70, 40, 0.5)
  local cam = V3(CX - 3, 2.2, 22):Lerp(V3(CX - 2, 2.6, 24), S.ease(k))
  popTag(S, "Plus1", vp + V3(0, 3.4, 0), cam, lt, dur * 0.8, V3(4.4, 2.8, 0.05))
  return look(cam, V3(CX, 14 + 8 * u, 70)), 56, 0.002
end)
-- 32 MOST LIKED COMMENT GETS BUILT TOMORROW: a blank brass plate on a pile of new stones (slow push, low)
mk(332, 80.00, 84.00, DAWN, function(lt, dur, k, S)
  local t = tower(S); K.towerCrack(S, 1); doorOpen(S, -1.9)
  local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  local pos = V3(CX + 1, GY + 4.4, CZ + 21); local p = S.act("YourName"); if p then p.CFrame = CF(pos, pos + V3(0, 0, 1)) * ANG(0, rad(180), 0) end
  local u = lt / dur; local dr = K.dragon(); K.dragonPose(dr, CFrame.lookAt(V3(CX + 10, 74, CZ + 30), V3(CX, 70, CZ)), sin(lt * 4) * 0.6, 1.0, 0, 0, 0)
  local cam = V3(CX + 4, GY + 1.6, CZ + 5):Lerp(V3(CX + 2.4, GY + 3.0, CZ + 10), S.ease(k))
  return look(cam, pos + V3(0, 0.3, 0)), 50, 0.002
end)
-- 33 AND THE DRAGON IS LOOKING STRAIGHT AT PEBBLE: its skull turns, the cyan eye fills the frame with Pebble reflected in it; he hides in his shell. Cut to black.
mk(333, 84.00, 86.50, DAWN, function(lt, dur, k, S)
  local t = tower(S); K.towerCrack(S, 1); doorOpen(S, -1.9)
  local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end
  local u = lt / dur; local dr = K.dragon()
  local pos = V3(t.center.X, t.top + 3, t.center.Z); local P = P0()
  local turn = sm(0.0, 0.7, u)
  local base = dragonRoot(pos, P)
  K.dragonPose(dr, base, 0.15 * sin(lt * 3), 0.65, 0, rad(-70) * (1 - turn), rad(-4))
  -- the eye: world position of the dragon's right eye (head frame offset)
  local head = base * CF(dr:GetAttribute("HeadOff") or V3(0, 6.4, -13.5)) * ANG(rad(-4), rad(-70) * (1 - turn), 0)
  local eyeW = head * CF(1.7, 0.4, -2.9)
  local cam = (eyeW * CF(0.3, 0.1, -2.8)).Position:Lerp((eyeW * CF(0.2, 0.05, -1.8)).Position, S.ease(k))
  -- mini Pebble "reflected": a tiny rig floating just off the eye, sinking into the dark as he hides
  local rig = cache(S, "refl", function() local r = require(RS:WaitForChild("PebbleCannon")).new(S.stage, CF(0, -400, 0)); r.Model:ScaleTo(0.10); return r end)
  local hideU = sm(0.55, 1.0, u)
  rig.Model:PivotTo(eyeW * CF(0.0, -0.45 - 0.5 * hideU, -0.65) * ANG(0, pi, 0))
  return look(cam, eyeW.Position), 36, 0.002
end)
return L
