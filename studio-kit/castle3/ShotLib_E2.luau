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
    init = function(S) pcall(function() workspace.Terrain.Decoration = false end); pcall(K.clean, S) end,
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
    p.Material = on and Enum.Material.Neon or Enum.Material.Slate; p.Color = on and Color3.fromRGB(175, 125, 40) or p:GetAttribute("Base")
  end
end
-- ===== the kneel: u 0 (standing) .. 1 (knees down, chin on the wall). The solver puts the chin on the real wall top =====
local function kneelSol(S) return cache(S, "ks", function()
  local g = K.giant(); K.pose(g, K.KNEEL); K.place(g, A, R, -DROP); K.alignKnee(g, A); return K.kneelSolve(g) end) end
local function reveal(g) if not g then return end local m = g:FindFirstChild("Mesh_0"); if m and m.Transparency > 0 then m.Transparency = 0 end
  for _, n in ipairs({"EyeL", "EyeR"}) do local e = g:FindFirstChild(n); if e and e.Transparency >= 1 then e.Transparency = 0; local l = e:FindFirstChildOfClass("PointLight"); if l then l.Enabled = true end end end end
local function giantKneel(S, u, dyExtra)
  local g = K.giant(); reveal(g); local ks = kneelSol(S)
  K.pose(g, K.mix(K.STAND, K.KNEEL, u)); K.kneelPlace(S, g, ks, u, dyExtra)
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
  local chin = K.chinPos(g); K.pebbleFace(rig, P, K.eyeMid(g))
  if land and once(S, "thud") then H.burst(S, "Dust", V3(chin.X, K.topY(), chin.Z), 60); H.burst(S, "Spark", V3(chin.X, K.topY() + 1, chin.Z), 30) end
  if land then glowStones(S, V3(chin.X, K.topY(), chin.Z), 36, p, 0.62, 0.7) end
  local cam = K.rt(72, 58, 24):Lerp(K.rt(68, 50, 26), S.ease(k))
  local aim = K.rt(50, -6, 27 + 2 * sm(0.0, 0.6, p))
  return look(cam, aim), 60, (land and p < 0.75) and 0.06 or 0.003
end)
-- 20 close from inside the castle, low: the chin resting on the stones above the wall top; gold flash running along the wall
mk(320, 45.00, 47.00, DAWN, function(lt, dur, k, S)
  local g = giantKneel(S, 1, 0)
  local chin = K.chinPos(g); local P = P0(); local rig = K.pebble(S, P, P + OUT * 10); rig.aim(30, 0); K.pebbleFace(rig, P, K.eyeMid(g))
  glowStones(S, V3(chin.X, K.topY(), chin.Z), 36, lt, 0.0, 0.9)
  local cam = K.rt(24, -12, 11):Lerp(K.rt(26, -10, 13), S.ease(k))
  return look(cam, chin + V3(0, 3.0, 0)), 58, 0.004
end)
-- 21 NOW THE GIANT WAS FACE TO FACE WITH A SNAIL: profile two-shot. Hold. Music stops.
mk(321, 47.00, 50.00, DAWN, function(lt, dur, k, S)
  local g = giantKneel(S, 1, 0)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10)
  local eye = K.eyeMid(g); K.pebbleFace(rig, P, eye)
  rig.aim(math.deg(math.atan2(eye.Y - (P.Y + 3.2), (V3(eye.X, 0, eye.Z) - V3(P.X, 0, P.Z)).Magnitude)), 0)
  local M0 = (eye + (P + V3(0, 2.5, 0))) / 2
  local cam = K.rt(49, 38 - 4 * S.ease(k), M0.Y - 2)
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
  local M0 = (eye + (P + V3(0, 2.5, 0))) / 2
  local cam = K.rt(49, 34 - 4 * S.ease(k), M0.Y - 1)
  return look(cam, M0 + V3(0, 0.3, 0)), 42, 0.004
end)
-- 23 THE SKULL FLEW OFF... LIKE A DROPPED BOX OF BLOCKS: ONE shot, ~4.5 s. Camera on the wall top beside Pebble; the skull pops, tracks up and away; bones fall outside the wall
mk(323, 51.00, 55.50, DAWN, function(lt, dur, k, S)
  local P = P0(); local rig = K.pebble(S, P, P + OUT * 10)
  local ks = kneelSol(S); local g = K.giant()
  local HIT = 0.12                    -- seconds after the shot starts that the ball lands
  local u = lt - HIT
  local function kneelPlace(extra, spec) K.pose(g, spec); K.kneelPlace(S, g, ks, 1, -(extra or 0)) end
  -- one-time caches (all measured on the clean kneel pose, BEFORE the collapse pose is applied)
  local st = cache(S, "st", function()
    kneelPlace(0, K.KNEEL)
    local eye = K.eyeMid(g)
    local sk = K.skullMesh(S.stage, g)
    local lcf
    if sk then kneelPlace(0, K.KNEEL); lcf = sk.homeCF(); sk.addEyes()
    else local l0 = CFrame.lookAt(eye + V3(0, 1.0, 0), eye + V3(0, 1.0, 0) - OUT); local pr = K.skullProxy(S.stage, l0, 1.0); lcf = l0
      sk = {set = function(cf) pr:PivotTo(cf) end, hide = function() pr:PivotTo(CF(0, -400, 0)) end} end
    local ch = K.chunks(S.stage, g, 64)
    local fl = Instance.new("Part"); fl.Name = "OssuaryFlash"; fl.Shape = Enum.PartType.Ball; fl.Anchored = true; fl.CanCollide = false; fl.CanQuery = false; fl.CastShadow = false
    fl.Material = Enum.Material.Neon; fl.Color = Color3.fromRGB(255, 236, 170); fl.Size = V3(1, 1, 1); fl.Position = V3(0, -400, 0); fl.Parent = S.stage
    return {eye = eye, lcf = lcf, skull = sk, chunks = ch, flash = fl}
  end)
  local shot = cache(S, "shot", function() return rig.fire(st.eye) end)
  shot:seek(clamp(shot.impactTime - HIT + lt, 0, shot.duration))
  -- the kneel pose, then the collapse
  local col = sm(0.0, 1.0, u / 1.0); local sink = sm(0.0, 0.15, u / 1.0)
  kneelPlace(u > 0 and 5 * col or 0, u > 0 and K.mix(K.KNEEL, K.COLLAPSE, col) or K.KNEEL)
  K.hideHead(g, u > 0 and sink or 0)
  -- the real skull (cut from the giant's own mesh) is launched
  if u <= 0 then st.skull.hide() else
    local vel = OUT * 15 + TAN * 5 + V3(0, 34, 0)
    local pos = st.lcf.Position + vel * u + V3(0, -0.5 * 38 * u * u, 0)
    local gy = GY + 7.5
    if pos.Y < gy then pos = V3(pos.X, gy + math.abs(sin(u * 6)) * 0.6 * math.max(0, 1 - (u - 1.6) * 0.6), pos.Z) end
    local spin = math.min(u, 2.2)
    st.skull.set(CF(pos) * st.lcf.Rotation * ANG(spin * 4, spin * 2.5, spin * 1.5))
  end
  -- impact flash hides the swap
  local fe = clamp(u / 0.45, 0, 1)
  if u > 0 and u < 0.45 then st.flash.Size = V3(1, 1, 1) * lerp(10, 60, fe); st.flash.Position = st.eye + OUT * 2; st.flash.Transparency = 0.15 + 0.85 * fe * fe else st.flash.Position = V3(0, -400, 0) end
  local mp = g:FindFirstChild("Mesh_0")
  if u > 0.2 then K.chunkStep(st.chunks, (u - 0.2) * 0.6, OUT, GY) else for _, c in ipairs(st.chunks:GetChildren()) do hide(c) end end
  if mp then mp.Transparency = sm(0.2, 0.7, u) end
  if u > 0 and once(S, "flash") then H.burst(S, "Spark", st.eye, 60); H.burst(S, "Dust", st.eye, 60) end
  if u > 0.2 and once(S, "pile") then H.burst(S, "Dust", K.polar(A, 52) + V3(0, 5, 0), 90) end
  if u > 0.8 and once(S, "pile2") then H.burst(S, "Dust", K.polar(A + 7, 55) + V3(0, 3, 0), 90) end
  if u > 1.4 and once(S, "pile3") then H.burst(S, "Dust", K.polar(A - 7, 57) + V3(0, 3, 0), 90) end
  -- camera: wide from the wall top beside Pebble: the skull pops, then pull wide on the bones falling outside the wall
  local w = sm(0.7, 2.2, u)
  local cam = (P - OUT * 18 + TAN * 4 + V3(0, 9.0, 0)):Lerp(K.polar(A, 50) + TAN * 58 + V3(0, 13, 0), w)
  local skullPos = (u <= 0) and st.eye or st.skull.Part and st.skull.Part:GetPivot().Position or st.eye
  local pile = K.polar(A, 56) + V3(0, 9, 0)
  local aim = (u <= 0) and st.eye or skullPos:Lerp(pile, w)
  local fov = lerp(60, 66, w)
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
  local pile = cache(S, "chunks", function() K.pose(g, K.KNEEL); K.kneelPlace(S, g, ks, 1); local c = K.chunks(S.stage, g, 56); K.chunkStep(c, 3.2, OUT, GY); return c end)
  local cam = V3(CX + 17.5, GY + 3.4, CZ + 31):Lerp(V3(CX + 15, GY + 3.6, CZ + 30.5), S.ease(k))
  return look(cam, V3(CX + 5, GY + 4.0, CZ + 30)), 50, 0.003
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
local function flashBall(S, name, pos, diam, a, col)   -- a: 0 hidden .. 1 solid; a big soft neon ball that hides a swap
  local f = cache(S, name, function() local q = Instance.new("Part"); q.Name = "OssuaryFlash" .. name; q.Shape = Enum.PartType.Ball; q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CastShadow = false
    q.Material = Enum.Material.Neon; q.Parent = S.stage; return q end)
  f.Color = col or Color3.fromRGB(255, 240, 200); f.Size = V3(1, 1, 1) * diam; f.Position = a > 0.01 and pos or V3(0, -400, 0); f.Transparency = 1 - 0.9 * clamp(a, 0, 1)
end
local function giantGone(S) local g = K.giant(); if g and g:FindFirstChild("Mesh_0") then g.Mesh_0.Transparency = 1 end; if g then for _, n in ipairs({"EyeL", "EyeR"}) do local e = g:FindFirstChild(n); if e then e.Transparency = 1; local l = e:FindFirstChildOfClass("PointLight"); if l then l.Enabled = false end end end end end
-- after the egg: the old tower is gone, the broken watchtower stands, the wyrm is out
local function afterEgg(S) giantGone(S); K.towerGone(S); K.ruinFade(S, 1); K.mound(S, K.giant(), kneelSol(S), 1) end
-- 25 THEN THE OLD TOWER... CRACKED OPEN LIKE AN EGG: cracks run up from the open door (low, push in). The cheer has cut off.
mk(325, 57.00, 59.50, DAWN, function(lt, dur, k, S)
  local t = tower(S); K.towerReset(S); doorOpen(S, -1.9); giantGone(S); K.ruin(S); K.ruinFade(S, 0)
  local u = clamp(lt / dur, 0, 1); cracks(S, u)
  local dp = workspace.Bank.Worlds.LastCastle.Set.OldTower.TowerDoor:GetPivot().Position
  local dirTo = (V3(dp.X, 0, dp.Z) - V3(t.center.X, 0, t.center.Z)); dirTo = dirTo.Magnitude > 0 and dirTo.Unit or V3(0, 0, 1)
  local cam = (t.center + dirTo * (t.radius + 17) + V3(0, 3.0, 0)):Lerp(t.center + dirTo * (t.radius + 11) + V3(0, 4.0, 0), S.ease(k)) + V3(3, 0, 0)
  return look(cam, V3(dp.X, GY + t.height * (0.18 + 0.32 * u), dp.Z)), lerp(62, 54, S.ease(k)), 0.003 + 0.04 * sm(0.5, 1.0, u)
end)
-- 26 shell pieces fall away like eggshell, cyan light inside; the broken watchtower stands where the egg was (tilt up from the base, courtyard side)
mk(326, 59.50, 62.00, DAWN, function(lt, dur, k, S)
  local t = tower(S); doorOpen(S, -1.9); giantGone(S)
  local u = clamp(lt / dur, 0, 1); K.towerCrack(S, sm(0.06, 0.95, u)); cracks(S, 1)
  K.ruinFade(S, sm(0.48, 0.62, u))
  local fa = math.max(0, 1 - math.abs(u - 0.54) / 0.14)
  flashBall(S, "swap", t.center + V3(0, 14, 0) + (K.rim(S).LookVector) * 6, 64, fa, Color3.fromRGB(255, 244, 205))
  if u > 0.3 and once(S, "shards") then H.burst(S, "Dust", t.center + V3(0, t.height * 0.5, 0), 70) end
  if u > 0.5 and once(S, "shards2") then H.burst(S, "Dust", t.center + V3(0, 8, 0), 120); H.burst(S, "Spark", t.center + V3(0, 14, 0), 60) end
  local rim = K.rim(S); local rp = rim.Position
  local cam = V3(rp.X, GY + 3.5, rp.Z) + rim.LookVector * (44 - 4 * S.ease(k)) + rim.RightVector * 6
  return look(cam, rp + V3(0, lerp(-8, 8, sm(0.1, 0.9, u)), 0)), lerp(66, 62, S.ease(k)), 0.03
end)
-- ===== the dragon =====
-- 27 A DRAGON MADE OF BONES CLIMBED OUT: low from the courtyard, claws over the rim, the head rises (Astra's climbOut cue, 2.55 s)
mk(327, 62.00, 64.50, DAWN, function(lt, dur, k, S)
  afterEgg(S); doorOpen(S, -1.9)
  K.wyrm(S, "climb", lt + 0.0)
  local rim = K.rim(S); local rp = rim.Position
  local u = clamp(lt / dur, 0, 1)
  local cam = V3(rp.X, GY + 2.5, rp.Z) + rim.LookVector * (36 - 3 * S.ease(k)) + rim.RightVector * 9
  return look(cam, rp + V3(0, 1 + 7 * sm(0.1, 0.9, u), 0)), lerp(74, 68, S.ease(k)), 0.02 * (1 - sm(0.6, 1, u)) + 0.004
end)
-- 28 WITH WINGS WIDER THAN OUR CASTLE: it rises over the castle, wings spread, the shadow slides across the courtyard (camera beyond Pebble's wall, looking back across the whole span)
local function shadow(S, pos, w, h, alpha)
  local p = cache(S, "shadow", function() local q = Instance.new("Part"); q.Name = "WingShadow"; q.Shape = Enum.PartType.Cylinder; q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CastShadow = false
    q.Color = Color3.new(0, 0, 0); q.Material = Enum.Material.SmoothPlastic; q.Parent = S.stage; return q end)
  p.Size = V3(0.2, h, w); p.CFrame = CF(pos.X, GY + 0.15, pos.Z) * ANG(0, 0, pi / 2); p.Transparency = 1 - alpha
end
mk(328, 64.50, 67.00, DAWN, function(lt, dur, k, S)
  afterEgg(S); doorOpen(S, -1.9)
  local rim = K.rim(S); local rp = rim.Position; local u = clamp(lt / dur, 0, 1); local lk = rim.LookVector
  local pos = rp + V3(0, 4, 0) + lk * (6 + 26 * sm(0, 1, u)) + V3(0, 24 * sm(0, 1, u), 0)
  local root = CFrame.lookAt(pos, pos + lk * 10 + V3(0, 1.5, 0)) * ANG(0, 0, 0.05 * sin(lt * 2))
  K.wyrm(S, "flap", lt + 0.6, 1.15, root)
  shadow(S, V3(pos.X, 0, pos.Z) + lk * 4, 150, 80, 0.5 * sm(0.1, 0.5, u))
  local P = P0()
  local cam = (P + OUT * 22 + V3(0, 12, 0)):Lerp(P + OUT * 19 + V3(0, 13, 0), S.ease(k))
  return look(cam, V3(pos.X, pos.Y + 2, pos.Z):Lerp(V3(CX, 20, CZ), 0.15)), lerp(78, 72, S.ease(k)), 0.004
end)
-- 29 A WALL CANNOT STOP SOMETHING THAT FLIES, SO WE NEED A STONE ROOF: straight down, the ghost roof, stones filling in, the dragon crossing the castle
local function flyPos(u) local a = u * 2.2 + 2.4; return V3(CX + sin(a) * 28, 78 + 4 * sin(u * 5), CZ + cos(a) * 28) end
mk(329, 67.00, 71.00, DAWN, function(lt, dur, k, S)
  afterEgg(S); doorOpen(S, -1.9)
  local u = clamp(lt / dur, 0, 1)
  local pos = flyPos(u + 0.1); local nxt = flyPos(u + 0.12)
  K.wyrm(S, "flap", lt + 0.6, 1.0, CFrame.lookAt(pos, nxt) * ANG(0, 0, rad(10)))
  shadow(S, V3(pos.X, 0, pos.Z) + V3(8, 0, 6), 150, 80, 0.45)
  local fill = S.stage:FindFirstChild("RoofStones")
  if fill then local n = floor(90 * sm(0.1, 0.9, u))
    for i, s in ipairs(fill:GetChildren()) do
      if i <= n then local lu = clamp((u - 0.1 - (i / 90) * 0.7) / 0.1, 0, 1); local y = lerp(s:GetAttribute("Y") + 40, s:GetAttribute("Y"), eout(lu))
        s.CFrame = CF(s:GetAttribute("X"), y, s:GetAttribute("Z")) * ANG(0, s:GetAttribute("R"), 0) else hide(s) end
    end end
  local a = u * 0.5
  local cam = V3(CX + sin(a) * 10, 205, CZ + cos(a) * 10)
  return CFrame.lookAt(cam, V3(CX, 0, CZ)) * ANG(0, 0, a * 0.5), 62, 0.003
end)
-- 30 THAT TAKES N SHARES AND N LOAVES: low dolly along the bread crates, the ghost roof beams above, the dragon's shadow sweeping over the lens
mk(330, 71.00, 75.00, DAWN, function(lt, dur, k, S)
  afterEgg(S); doorOpen(S, -1.9)
  local u = clamp(lt / dur, 0, 1)
  local pos = flyPos(0.5 + u * 0.4)
  K.wyrm(S, "flap", lt + 0.6, 1.0, CFrame.lookAt(pos, flyPos(0.52 + u * 0.4)) * ANG(0, 0, rad(10)))
  shadow(S, V3(CX - 14 + 36 * u, 0, CZ + 12), 120, 60, 0.5)
  local cam = V3(CX - 9.5 + 10 * u, 6.6, CZ + 5.0)
  return look(cam, V3(CX - 5 + 10 * u, 3.4 + 6 * sm(0.5, 1.0, u), CZ + 12)), 52, 0.002
end)
-- 31 FOLLOW TO BECOME A SURVIVOR: the gate opens for one more survivor running in under the dragon's shadow
mk(331, 75.00, 80.00, DAWN, function(lt, dur, k, S)
  afterEgg(S); doorOpen(S, -1.9)
  local u = clamp(lt / dur, 0, 1); H.gate(sm(0.0, 0.2, u))
  local out, inside = V3(CX, GY, 66), V3(CX, GY, 34)
  local v = S.act("V1"); if v then M.walk(v, lt, 0.5, dur - 0.5, out, inside, {y = GY + (v:GetAttribute("Hip") or 3)}) end
  local vp = v and v:GetPivot().Position or inside
  local pos = V3(CX + 20 - 34 * u, 70, CZ + 100 - 30 * u)
  K.wyrm(S, "flap", lt + 0.6, 0.9, CFrame.lookAt(pos, V3(CX, 62, CZ)) * ANG(0, 0, rad(8)))
  shadow(S, V3(vp.X, 0, vp.Z) + V3(0, 0, -5), 90, 50, 0.5)
  local cam = V3(CX - 3, 2.2, 22):Lerp(V3(CX - 2, 2.6, 24), S.ease(k))
  popTag(S, "Plus1", vp + V3(0, 3.4, 0), cam, lt, dur * 0.8, V3(4.4, 2.8, 0.05))
  return look(cam, V3(CX, 16 + 8 * u, 70)), 60, 0.002
end)
-- 32 MOST LIKED COMMENT GETS BUILT TOMORROW: a blank brass plate on a pile of new stones (slow push, low); the wyrm circles far above
mk(332, 80.00, 84.00, DAWN, function(lt, dur, k, S)
  afterEgg(S); doorOpen(S, -1.9)
  local pos = V3(CX + 10, 74, CZ + 30); local p = S.act("YourName"); if p then p.CFrame = CF(V3(CX + 1, GY + 5.6, CZ + 20.6), V3(CX + 1, GY + 5.6, CZ + 21.6)) * ANG(0, rad(180), 0) end
  local u = clamp(lt / dur, 0, 1)
  K.wyrm(S, "flap", lt + 0.6, 0.8, CFrame.lookAt(pos, V3(CX, 70, CZ)))
  local cam = V3(CX + 3.5, GY + 5.0, CZ - 3.5):Lerp(V3(CX + 2.4, GY + 5.4, CZ + 2.5), S.ease(k))
  return look(cam, V3(CX + 1, GY + 5.4, CZ + 21)), 46, 0.002
end)
-- 33 AND THE DRAGON IS LOOKING STRAIGHT AT PEBBLE: its skull turns, the cyan eye fills the frame with Pebble reflected in it; he hides in his shell. Cut to black.
mk(333, 84.00, 86.50, DAWN, function(lt, dur, k, S)
  afterEgg(S); doorOpen(S, -1.9)
  local u = clamp(lt / dur, 0, 1); local P = P0(); local pc = P + V3(0, 3, 0)
  local dpos = P + (K.rim(S).Position - P) * 0 + V3(-30, 26, 30)       -- hovering in front of Pebble, inside the castle's airspace
  dpos = V3(P.X, 0, P.Z) - OUT * 40 + K.tan(PA) * 14 + V3(0, P.Y + 22, 0)
  local root = CFrame.lookAt(dpos, V3(pc.X, dpos.Y - 4, pc.Z))
  local d = K.wyrm(S, "idle", lt + 0.6, nil, root, pc)
  local eye = K.wyrmEye(d); local ep = eye and eye.Position or dpos
  local toP = (pc - ep).Unit
  local cam = ep + toP * (3.2 - 1.0 * S.ease(k)) + V3(0, 0.25, 0)
  -- Pebble, tiny, "reflected" in the eye: a small rig floating just off the eye, sinking into the dark as he hides
  local rig = cache(S, "refl", function() local r = require(RS:WaitForChild("PebbleCannon")).new(S.stage, CF(0, -400, 0)); r.Model:ScaleTo(0.07); return r end)
  local hideU = sm(0.55, 1.0, u)
  rig.Model:PivotTo(CFrame.lookAt(ep + toP * 1.3 + V3(0, -0.15 - 0.25 * hideU, 0), cam))
  return look(cam, ep), 38, 0.002
end)
-- 34 THE SURVIVOR WALL (goes under "Follow to become a survivor"): torchlit carved names; the camera trucks down the rows and ends on the empty slot while YOUR NAME is chiselled in
mk(334, 86.50, 90.50, DAWN, function(lt, dur, k, S)
  local w = S.stage:FindFirstChild("SurvivorWall"); if not w then return CFrame.new(0, 100, 0), 50 end
  local base = w:GetAttribute("Base"); local W, Hh, cell = w:GetAttribute("W"), w:GetAttribute("H"), w:GetAttribute("Cell")
  local sx, sy = w:GetAttribute("SlotX"), w:GetAttribute("SlotY")
  local u = clamp(lt / dur, 0, 1)
  -- torch flicker
  for i = 1, 2 do local fl = w:FindFirstChild("TorchFlame" .. i); local l = fl and fl:FindFirstChild("Flame")
    if l then l.Brightness = 2.4 + 0.5 * sin(lt * 17 + i * 2) + 0.3 * sin(lt * 31 + i) end end
  K.fill(S, (base * CF(0, 0, -9)).Position + V3(0, 0, 0), 1.3, 40, Color3.fromRGB(255, 190, 120))
  -- the chiselled name
  local you = K.SURVIVOR_YOU; local p = sm(0.38, 0.95, u); local n = math.floor(#you * p + 0.001)
  local sg = w.Face:FindFirstChild("Names")
  for i = 1, 2 do local lb = sg and sg:FindFirstChild("You" .. i); if lb then lb.Text = string.sub(you, 1, n) end end
  local ox = sx + cell * 0.42 - cell * 0.84 * p
  local tap = math.abs(sin(lt * 13)); local pk = (tap > 0.9)
  local ch, hh, hd = w:FindFirstChild("Chisel"), w:FindFirstChild("HammerHead"), w:FindFirstChild("HammerHandle")
  if u > 0.3 and u < 1.0 and ch then
    local cp = base * CF(ox, sy - 0.1, -1.55)
    ch.Size = V3(0.18, 0.18, 1.5); ch.CFrame = cp * ANG(rad(-35), 0, 0)
    local hp = base * CF(ox + 0.5, sy + 1.2 + 0.7 * tap, -1.9)
    hh.Size = V3(0.9, 0.5, 0.5); hh.CFrame = hp * ANG(0, 0, rad(25 * tap))
    hd.Size = V3(0.18, 0.18, 1.8); hd.CFrame = hp * CF(0.5, 0.7, 0) * ANG(rad(90), 0, rad(60))
    if floor(lt * 13) ~= S._tk and tap > 0.7 then S._tk = floor(lt * 13); H.burst(S, "Spark", cp.Position + V3(0, 0, -0.3), 4); H.burst(S, "Dust", cp.Position, 3) end
  else hide(ch); hide(hh); hide(hd) end
  -- camera: parallel truck down the rows, then a slow push-in onto the slot
  local t1 = sm(0.0, 0.62, u); local t2 = sm(0.55, 1.0, u)
  local cx = lerp(lerp(-W * 0.28, sx + 1.0, 0.45 * t1), sx + 0.5, t2)
  local cy = lerp(Hh / 2 - 5.5, sy + 0.6, t1)
  local d = lerp(25, 15, t2)
  local cam = (base * CF(cx, cy, -d)).Position
  local aim = (base * CF(cx - 1.5 * (1 - t2) - 0.3, cy - 0.3, 0)).Position
  return look(cam, aim), lerp(40, 34, t2), 0.003
end)
return L
