-- ReplicatedStorage.ShotLib_KD5 (Claude, 12-10): Ember shots, part 3 (412 forge, 416 handshake, 418-420 captain, 434/436 window, 440 sky, 441 far castle).
local L = {}
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("KDCommon"):Clone())
local X = require(RS:WaitForChild("KDX"):Clone())
local S0 = require(RS:WaitForChild("ShotCore")); K.regLights(S0); K.patchLips()
local M = require(RS:WaitForChild("Motion"))
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp, pi = math.rad, math.sin, math.cos, math.clamp, math.pi
local sm, lerp, eout = K.sm, K.lerp, K.eout
local mk = function(n, light, fn, o) return K.mk(L, n, light, fn, o) end
local P = K.P
local OC, OH = X.O.cut, X.O.hb
local function hy(m, base) return (base or 0.3) + (m:GetAttribute("Hip") or 3) end
local function pivot(m, pos, face, y) if m then m:PivotTo(CF(pos.X, y or pos.Y, pos.Z) * ANG(0, M.yawOf(V3(face.X - pos.X, 0, face.Z - pos.Z)), 0)) end end
local function show(m, names, on) for _, n in ipairs(names) do for _, d in ipairs(m:GetDescendants()) do if d.Name == n and d:IsA("BasePart") then d.Transparency = on and 0 or 1 end end end end
local function tint(m, names, col, ...) for _, n in ipairs(names) do for _, d in ipairs(m:GetDescendants()) do if d.Name == n and d:IsA("BasePart") then d.Color = col end end end end

-- ===== 412  And every year, the king added another chain. (forge; hard cut on the hammer hit) =====
mk(412, "kd_basement", function(lt, dur, S)
  local f = X.h.forge
  f:seek(1.05 + lt + 0.5)
  local sh = f.Shots[2]
  local fp = sh.Focus.Position
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(sh.CFrame.Position + V3(1.0 - 2.0 * u, 0, 1.5 * u), fp), 48 - 6 * u, 0.002 + 0.015 * math.exp(-(((lt + 0.5) % 1.72 - 0.2) / 0.12) ^ 2)
end, {init = function(S) X.clear(); X.forge() end, far = 0.1, focus = 12, focusR = 15})

-- ===== 416  the king shakes hands with a foreign envoy; pan to the boat stacked with logs =====
mk(416, "kd_throne", function(lt, dur, S)
  local T = P.throne
  local split = 2.2
  if lt < split then
    local king, env = X.act(S, "King"), X.act(S, "Envoy")
    local p = sin(lt * 7) * 0.12
    if king then M.idle(king, lt); K.over(king, {rs = {rad(78 + 8 * p), 0, rad(-6)}, re = {rad(-10), 0, 0}}); K.face(king, "smug") end
    if env then M.idle(env, lt, 1); K.over(env, {ls = {rad(78 - 8 * p), 0, rad(6)}, le = {rad(-10), 0, 0}}) end
    local u = clamp((lt + 0.5) / (split + 0.5), 0, 1)
    return K.cam(T + V3(5.6 - 1.4 * u, 3.2, -6.6), T + V3(0, 4.3, -12)), 52, 0.002
  end
  S.flashLevel = clamp(math.exp(-((lt - split) / 0.07) ^ 2) * 0.9, 0, 1)
  local u = clamp((lt - split) / (dur + 0.5 - split), 0, 1)
  local h = X.h.H
  local B = OH + V3(40, 0, -72)
  return K.cam(B + V3(-34 + 8 * u, 8 + 4 * u, -52 + 12 * u), B + V3(0, lerp(8, 20, sm(0, 1, u)), 0)), 56, 0.002
end, {init = function(S) X.clear(); local o = X.harbor({noEmber = true, noShip = false}); X.h.H = o end, far = 0.1, focus = 12, focusR = 30})

-- ===== 418  Its captain marched down to the basement with fifty soldiers. (top-down spiral stairwell by torchlight) =====
mk(418, "kd_basement", function(lt, dur, S)
  local cap = X.act(S, "Captain")
  local t = lt + 0.5
  for i, s in ipairs(X.sol) do
    local s0 = 0.97 - i * 0.0185 - t * 0.024
    if s0 < 0 then s0 = 0 end
    local pos, tan = X.helix(s0)
    s:set(CF(pos.X, pos.Y + 3.1, pos.Z) * ANG(0, M.yawOf(tan), 0), {l = sin(t * 8 + i) * 0.7, r = sin(t * 8 + i) * 0.6, armL = nil})
  end
  if cap then local pos, tan = X.helix(0.99 - t * 0.024); pivot(cap, pos + tan * 0, pos + tan, pos.Y + 3.1); M.idle(cap, lt, 4) end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local O = X.O.stairs
  return K.cam(O + V3(3, lerp(86, 66, u), 2), O + V3(0, 10, 0)), 58, 0.002
end, {init = function(S)
  X.clear(); X.stairs(); X.sol = {}
  for i = 1, 50 do X.sol[i] = X.soldier(X.folder(), i, 1.0) end
end, far = 0.05, focus = 60, focusR = 80})

-- ===== 419  My dragon sneezed, and the captain's feather went up like a birthday candle. =====
mk(419, "kd_basement", function(lt, dur, S)
  local E, cap = X.h.ember, X.act(S, "Captain")
  X.cues(E, {{-0.5, function(E) E:eyeOpen() end}, {0.9, function(E) E:sneeze(OC + V3(10, 24, -90)) end}}, lt, 0.65)
  X.h.castle:seek(1.35 + math.max(lt, 0))
  local tIg, tOut = 2.25, 3.3
  if cap then
    for _, ac in ipairs(cap:GetChildren()) do if ac:IsA("Accessory") and ac.Name:find("Helmet") then ac:Destroy() end end   -- bare head: the face reads under the plume
    pivot(cap, OC + V3(-2, 0.3, -42), OC + V3(0, 0, -100), 0.3 + (cap:GetAttribute("Hip") or 3)); M.idle(cap, lt, 3); K.over(cap, {neck = {rad(-3), 0, 0}})
    K.face(cap, lt < tIg and "smug" or (lt < tOut and "shock" or "open"))
    local tip = cap:FindFirstChild("FeatherTip", true)
    if lt >= tIg and not X.h.fire then
      X.h.fire = true
      X.h.fl = X.flame(tip, 1.15)
    end
    if lt >= tIg and lt < tOut then tint(cap, {"FeatherTip"}, Color3.fromRGB(255, 140, 30)) end
    if lt >= tOut and not X.h.out then
      X.h.out = true; if X.h.fl then X.h.fl.Enabled = false end
      tint(cap, {"FeatherVane", "FeatherTip", "FeatherQuill"}, Color3.fromRGB(40, 36, 34))
      show(cap, {"FeatherTip"}, false)
      X.puff(tip.Position, Color3.fromRGB(80, 76, 74), 18, 1.6, 1.4)
    end
  end
  local top = cap and cap:FindFirstChild("FeatherTip", true)
  local ch = cap and cap:FindFirstChild("Head"); local hp = ch and ch.Position or (OC + V3(-2, 8, -42))
  local front = V3(0.25, 0, -1).Unit                                 -- the captain faces -Z
  if lt < 2.0 then            -- proud: his face and the huge feather above it
    local u = clamp((lt + 0.5) / 2.5, 0, 1)
    return K.cam(hp + front * lerp(17, 15, u) + V3(0, 0.6, 0), hp + V3(0, 3.2, 0)), 38, 0.002
  elseif lt < tOut then       -- the feather burns like a candle on his helmet
    local p = top and top.Position or (hp + V3(0, 4, 0))
    local u = clamp((lt - 2.0) / 1.3, 0, 1)
    return K.cam(hp + front * lerp(14, 12.5, u) + V3(0.4, 0.5, 0), hp + V3(0, 3.0, 0)), 36, 0.002 + 0.015 * math.exp(-((lt - 2.3) / 0.15) ^ 2)
  else                        -- he puffs it out: back on the face, soot drifting up
    local u = clamp((lt - tOut) / 1.0, 0, 1)
    return K.cam(hp + front * lerp(14, 12, u) + V3(0, 0.5, 0), hp + V3(0, 2.4, 0)), 34, 0.002
  end
end, {init = function(S) X.clear(); X.cutaway() end, far = 0.15, focus = 10, focusR = 8})

-- ===== 420  But it didn't fight. (ropes and hooks fly over the dragon; its eyes stay on the kid) =====
mk(420, "kd_basement", function(lt, dur, S)
  local E = X.h.ember
  local hero = X.act(S, "Hero")
  X.cues(E, {{-0.5, function(E) E:eyeOpen() end}}, lt, 0.9)
  if hero then pivot(hero, OC + V3(26, 0, -44), OC + V3(0, 0, -30), 0.3 + (hero:GetAttribute("Hip") or 3)); M.idle(hero, lt); K.face(hero, "neutral") end
  X.h.castle:seek(1.35 + math.max(lt, 0))
  local t = lt + 0.5
  for i, s in ipairs(X.sol) do
    local row, col = math.floor((i - 1) / 10), (i - 1) % 10
    local pos = OC + V3(-52 + col * 11, 0.3, -62 + row * 6)
    s:set(CF(pos.X, pos.Y + 3.1, pos.Z) * ANG(0, M.yawOf(V3(0, 0, 1)), 0), {r = (t > 0.2 and t < 0.8) and -2.2 or 0, l = 0})
  end
  for i, r in ipairs(X.h.ropes) do
    local s = X.sol[i * 3 - 1]
    local a = s.pos + V3(0, 6, 0)
    local tgt = OC + V3(-30 + i * 10, 24 + sin(i) * 6, 2)
    local u = clamp((t - 0.1 - i * 0.04) / 0.6, 0, 1)
    local e = a:Lerp(tgt, eout(u)) + V3(0, 14 * sin(u * pi), 0)
    local d = e - a
    r.Size = V3(0.25, 0.25, math.max(d.Magnitude, 0.1)); r.CFrame = CFrame.lookAt((a + e) / 2, e)
    X.h.hooks[i].CFrame = CF(e) * ANG(u * 6, 0, 0)
  end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(OC + V3(-4 + 6 * u, 7, -78), OC + V3(2, 12, -10)), 62, 0.002
end, {init = function(S)
  X.clear(); X.cutaway(); X.sol = {}; X.h.ropes = {}; X.h.hooks = {}
  for i = 1, 50 do local s = X.soldier(X.folder(), i, 1.0); local row, col = math.floor((i - 1) / 10), (i - 1) % 10; s.pos = OC + V3(-52 + col * 11, 0.3, -62 + row * 6); X.sol[i] = s end
  for i = 1, 6 do
    X.h.ropes[i] = X.part("Rope", V3(0.25, 0.25, 4), CF(), Color3.fromRGB(190, 150, 90), Enum.Material.Fabric)
    X.h.hooks[i] = X.part("Hook", V3(0.8, 1.6, 0.8), CF(), Color3.fromRGB(90, 90, 98), Enum.Material.Metal)
  end
end, far = 0.15, focus = 60, focusR = 60})

local function dayAtm() K.atm(0.28, 2.0, 1, Color3.fromRGB(205, 224, 248), Color3.fromRGB(175, 205, 240)); local sk = game.Lighting:FindFirstChildOfClass("Sky"); if sk then sk.SunAngularSize = 3 end end
-- ===== window helpers (434 / 436): Ember hovering outside the throne-room tower =====
local function winEmber(root)
  X.clear()
  local F = X.folder()
  local E = X.reg(X.Ember.new(F, root)); X.h.E = E; return E
end

-- ===== 434  We shot straight past the throne room window. (rider POV: rocketing up the castle wall in daylight; stone blurs by, the window rushes past) =====
mk(434, "kd_window", function(lt, dur, S)
  local E = X.h.E
  local W0 = P.window
  X.cues(E, {{-0.5, function(E) E:wingsOpen() end}}, lt, 0.3)
  dayAtm()
  local want = lerp(24, 122, sm(-0.5, dur + 0.5, lt) ^ 1.12)        -- the rider's height; the window (62-75) rushes past in the middle of the shot
  local root = CF(W0.X + 5, want - 6, W0.Z + 23) * ANG(0, rad(90), 0) * ANG(rad(88), 0, 0)   -- back toward +X, left flank to the wall
  E.Model:PivotTo(root)
  local mp = E.RiderMount.WorldCFrame
  E.Model:PivotTo(root + V3(0, want - mp.Position.Y, 0))
  mp = E.RiderMount.WorldCFrame
  local hero = X.act(S, "Hero")
  if hero then hero:PivotTo(CF(mp.Position + V3(0, 0.5, 0)) * mp.Rotation); M.idle(hero, lt); K.face(hero, "determined") end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local c = mp.Position
  return K.cam(c + V3(lerp(26, 21, u), -3, lerp(13, 10, u)), c + V3(-17, lerp(9, 14, u), -28)), lerp(72, 66, u), 0.006 + 0.01 * sin(lt * 32)
end, {init = function(S) winEmber(CF(P.window + V3(5, 18, 23)) * ANG(0, rad(90), 0) * ANG(rad(88), 0, 0)) end, far = 0.02, focus = 20, focusR = 80, settle = 1.0})

-- ===== 436  "You sold it," I said. "Enjoy your firewood." (the kid hovers at the window on the dragon, totally calm, points down) =====
mk(436, "kd_window", function(lt, dur, S)
  local E = X.h.E
  dayAtm()
  X.cues(E, {{-0.5, function(E) E:wingsOpen() end}}, lt, 0.6 + math.max(lt, 0) * 0.5)
  local hero = X.act(S, "Hero")
  local mp = E.RiderMount.WorldCFrame
  if hero then
    hero:PivotTo(CF(mp.Position + V3(0, 0.5, 0)) * ANG(0, rad(180), 0)); M.idle(hero, lt); K.face(hero, "smug")
    local pt = sm(0.7, 1.2, lt)
    K.over(hero, {rs = {rad(lerp(10, 100, pt)), 0, 0}, lh = {1.3, 0, 0}, rh = {1.3, 0, 0}, lk = {-1.2, 0, 0}, rk = {-1.2, 0, 0}})
  end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(mp.Position + V3(-5 + 2 * u, -3.4, 13), mp.Position + V3(0, 1.8, 0)), 44, 0.002
end, {init = function(S) winEmber(CF(P.window + V3(4, 49, 44)) * ANG(rad(8), 0, 0)) end, far = 0.1, focus = 14, focusR = 14, settle = 1.0})

-- ===== 440  And my dragon finally saw the sky. (golden sunrise over a sea of clouds; it bursts out with wings wide and the kid on its neck; side tracking shot) =====
local SKY = X.O.sky
mk(440, "kd_dawn", function(lt, dur, S)
  local E = X.h.E
  local t = lt + 0.5
  X.cues(E, {{-0.5, function(E) E:wingsOpen(); E:takeOff() end}}, lt, 0.5)
  local u = clamp(t / (dur + 1.0), 0, 1)
  local K440 = {8, -2, -120, 40, -70}
  do local ov = workspace:GetAttribute("K440"); if ov then K440 = {}; for _, v in ipairs(string.split(ov, ",")) do table.insert(K440, tonumber(v)) end end end
  local root = CF(SKY.X, SKY.Y - 60 + 85 * eout(u), SKY.Z - 30 + 60 * u) * ANG(rad(K440[1] + K440[2] * u), rad(180), 0)
  E.Model:PivotTo(root)
  K.atm(0.08, 0.6, 1, Color3.fromRGB(255, 244, 232), Color3.fromRGB(255, 205, 150))
  local sk = game.Lighting:FindFirstChildOfClass("Sky"); if sk then sk.SunAngularSize = 4 end
  local hero = X.act(S, "Hero")
  local mp = E.RiderMount.WorldCFrame
  if hero then hero:PivotTo(CF(mp.Position + V3(0, 0.5, 0)) * mp.Rotation); M.idle(hero, lt); K.face(hero, "shock"); K.over(hero, {lh = {1.3, 0, 0}, rh = {1.3, 0, 0}, lk = {-1.2, 0, 0}, rk = {-1.2, 0, 0}}) end
  local L = game.Lighting
  local sr = L:FindFirstChildOfClass("SunRaysEffect"); if sr then sr.Intensity = 0.32; sr.Spread = 0.9 end
  local sd = L:GetSunDirection()
  if X.h.sun then
    X.h.sun.CFrame = CF(mp.Position + sd * 1700); X.h.sun1.CFrame = X.h.sun.CFrame; X.h.sun2.CFrame = X.h.sun.CFrame
  end
  local c = mp.Position
  return K.cam(c + V3(K440[3] * (1 - 0.15 * u), K440[4], K440[5]), c + V3(0, 1.5, 3)), lerp(60, 54, u), 0.003
end, {init = function(S)
  X.clear(); X.cloudSea(SKY, SKY.Y - 20, 520, true)
  local E = X.reg(X.Ember.new(X.folder(), CF(SKY + V3(0, -70, 0)))); X.h.E = E
  X.h.sun = X.part("DawnSun", V3(260, 260, 260), CF(SKY), Color3.fromRGB(255, 236, 170), Enum.Material.Neon, Enum.PartType.Ball)
  X.h.sun1 = X.part("DawnSunHalo", V3(520, 520, 520), CF(SKY), Color3.fromRGB(255, 200, 120), Enum.Material.Neon, Enum.PartType.Ball, 0.84)
  X.h.sun2 = X.part("DawnSunHalo2", V3(960, 960, 960), CF(SKY), Color3.fromRGB(255, 180, 110), Enum.Material.Neon, Enum.PartType.Ball, 0.94)
  X.h.sun.CastShadow = false; X.h.sun1.CastShadow = false; X.h.sun2.CastShadow = false
end, far = 0.03, focus = 120, focusR = 200, settle = 1.0})

-- ===== 441  Then, far away, under another king's castle, something roared back. (over the kid's and Ember's shoulders toward the distant castle on its peak, glowing beneath; cut to black on the roar) =====
mk(441, "kd_cloudsky", function(lt, dur, S)
  local E = X.h.E
  local t = lt + 0.5
  local FP = P.far
  local castle = FP + V3(0, 700, 0)
  X.cues(E, {{-0.5, function(E) E:wingsOpen() end}, {0.4, function(E) E:lookAt(castle) end}, {2.6, function(E) E:roar() end}}, lt, 0.6)
  E.Model:PivotTo(CF(FP.X - 150, 600, FP.Z + 430))
  local hero = X.act(S, "Hero")
  local mp = E.RiderMount.WorldCFrame
  if hero then hero:PivotTo(CF(mp.Position + V3(0, 0.5, 0)) * mp.Rotation); M.idle(hero, lt); K.face(hero, "shock"); K.over(hero, {lh = {1.3, 0, 0}, rh = {1.3, 0, 0}, lk = {-1.2, 0, 0}, rk = {-1.2, 0, 0}}) end
  local u = clamp(t / (dur + 1.0), 0, 1)
  K.atm(0.2, 1.8, 1, Color3.fromRGB(255, 205, 165), Color3.fromRGB(255, 160, 90))
  if lt > dur - 0.1 then S.flashLevel = -1 else S.flashLevel = nil end
  local cp = mp.Position + V3(lerp(-2, 0, u), lerp(32, 29, u), lerp(24, 19, u))
  return K.cam(cp, castle + V3(lerp(0, 2, u), lerp(-28, -34, u), 0)), lerp(48, 38, u), 0.002 + 0.02 * math.exp(-((lt - 3.0) / 0.4) ^ 2)
end, {init = function(S)
  X.clear(); X.cloudSea(P.far, 470, 220, true)
  local E = X.reg(X.Ember.new(X.folder(), CF(P.far + V3(-150, 600, 430)))); X.h.E = E
end, far = 0.03, focus = 600, focusR = 400, settle = 1.0})

-- ===== 435  Our king leaned out and yelled, "That's my dragon!" (outside the tower window, the dragon blurs past at the end) =====
mk(435, "kd_window", function(lt, dur, S, t)
  local O = P.window
  local E = X.h.E
  dayAtm()
  local king = X.act(S, "King")
  local head = O + V3(0, 65.0, 2.4)
  if king then
    M.idle(king, lt, 0.4)
    local lean = sm(-0.3, 0.45, lt)
    local yell = (t >= 83.2 and t < 84.4)
    local fl = sin(lt * 15)
    K.over(king, {waist = {rad(-36) * lean, 0, 0}, neck = {rad(14) * lean, rad(6) * sin(lt * 9) * lean, rad(10 + 7 * sin(lt * 11)) * lean},
      rs = {rad(52 + 8 * fl), 0, rad(-16)}, ls = {rad(52 - 8 * fl), 0, rad(16)}, re = {rad(12), 0, 0}, le = {rad(12), 0, 0}})
    K.face(king, yell and "shout" or "angry")
    M.talk(king, t, "King", 1.0)
    local h = king:FindFirstChild("Head"); if h then head = h.Position end
  end
  X.cues(E, {{-0.5, function(E) E:wingsOpen() end}}, lt, 0.6 + math.max(lt, 0) * 0.5)
  local pass = sm(dur - 0.95, dur + 0.45, lt)
  E.Model:PivotTo(CF(O.X + 6 - 10 * pass, lerp(-40, 150, pass), O.Z + 14) * ANG(rad(90), 0, 0))
  local u = clamp(lt / dur, -0.2, 1.2)
  local whip = sm(dur - 0.42, dur + 0.05, lt)
  local pos = O + V3(0.9 - 0.3 * u, 65.9, 9.8 - 0.9 * u)
  return K.cam(pos, head + V3(0, 0.7, 0), rad(75) * whip, rad(8) * whip, rad(6) * whip), lerp(34, 30, u) + 26 * whip, 0.002 + 0.03 * whip
end, {init = function(S) X.clear(); local E = X.reg(X.Ember.new(X.folder(), CF(P.window + V3(6, -40, 14)) * ANG(rad(90), 0, 0))); X.h.E = E end, far = 0.1, focus = 22, focusR = 30})
return L
