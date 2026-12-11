-- ReplicatedStorage.ShotLib_KD3 (Claude, 12-10): Ember shots, part 1 (furnace-room family 401-413). Client-built sets via KDX.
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
local O = X.O.cut
local function R(x, y, z) return O + V3(x, y, z) end
local KID = R(3, 0.3, -44)
local LT = "kd_basement"
local function hy(h) return 0.3 + (h:GetAttribute("Hip") or 3) end
local function hero(S) return X.act(S, "Hero") end
local function place(m, pos, face, y) if m then m:PivotTo(CF(pos.X, y or pos.Y, pos.Z) * ANG(0, M.yawOf(V3(face.X - pos.X, 0, face.Z - pos.Z)), 0)) end end
local function show(m, names, on) for _, n in ipairs(names) do for _, d in ipairs(m:GetDescendants()) do if d.Name == n and d:IsA("BasePart") then d.Transparency = on and 0 or 1 end end end end
local function soot(m, on)
  local h = m and m:FindFirstChild("Head"); if not h then return end
  local o = X.h.sootPart
  if on and not o then o = X.part("Soot", h.Size * 1.1, h.CFrame, Color3.fromRGB(30, 26, 24), Enum.Material.SmoothPlastic, Enum.PartType.Ball, 0.3); X.h.sootPart = o end
  if o then o.Transparency = on and 0.3 or 1; if on then o.CFrame = h.CFrame end end
end
local function cutInit(o) return function(S, dur)
  X.clear(); X.cutaway(); if o and o.wall then X.frontWall(o.door) end
  local h = hero(S); if h then X.h.hero = h; h:SetAttribute("SkinC", h:FindFirstChild("Head") and h.Head.Color) end
  if o and o.init then o.init(S, dur) end
end end

-- ===== 401  FRAME 0: castle cutaway, crane down from the towers into the glow =====
mk(401, "kd_day", function(lt, dur, S)
  local E, C = X.h.ember, X.h.castle
  if E then E:seek(1.1 + math.max(lt, 0) * 0.4) end
  if C then C:seek(1.35 + math.max(lt, 0)) end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local pos = R(0, lerp(52, 49, u), lerp(-158, -148, u))
  local tgt = R(0, lerp(51, 48, u), 0)
  return K.cam(pos, tgt), lerp(60, 57, u), 0.002
end, {init = cutInit(), far = 0.05, focus = 160, focusR = 120, settle = 0.5})

-- ===== 402  chained in the basement, somebody has to feed it (low, behind the claw, toward the tiny door; the kid walks in) =====
mk(402, LT, function(lt, dur, S)
  local E, h = X.h.ember, X.h.hero
  X.cues(E, {}, lt, 0.65 + math.max(lt, 0) * 0.5); X.h.castle:seek(1.35 + math.max(lt, 0))
  if h then M.walk(h, lt, 0.2, dur - 0.1, V3(O.X - 30, 0, O.Z - 44), V3(O.X + 3, 0, O.Z - 44), {y = hy(h)}); K.face(h, "deadpan") end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(R(-15 + 4 * u, 1.8, -4 - 2 * u), R(-1, 8.5, -46), 0), 64 - 6 * u, 0.002
end, {init = cutInit({wall = true, door = true}), far = 0.2, focus = 30, focusR = 40})

-- ===== 403  That somebody was me. (kid, deadpan, bucket; the eye opens behind him and fills the frame) =====
mk(403, LT, function(lt, dur, S)
  local E, h = X.h.ember, X.h.hero
  X.cues(E, {{0.35, function(E) E:eyeOpen() end}}, lt, 0.65)
  X.h.castle:seek(1.35 + math.max(lt, 0))
  if h then place(h, KID, KID + V3(0, 0, -20), hy(h)); M.idle(h, lt); K.face(h, "deadpan") end
  local a = sm(0.9, 1.7, lt)
  local gp, gcf = E.LeftGaze.WorldPosition, E.LeftGaze.WorldCFrame
  local pos = R(4.4, 4.6, -53):Lerp(gp + gcf.LookVector * 10 + gcf.RightVector * 1.2, a)
  local tgt = R(3.6, 4.8, -44):Lerp(gp, a)
  return K.cam(pos, tgt), lerp(34, 24, a), 0.002
end, {init = cutInit(), far = 0.5, focus = 9, focusR = 3})

-- ===== 405  a bucket of fish and a dragon that sneezes fire (low angle up at the nostrils, snap zoom) =====
mk(405, LT, function(lt, dur, S)
  local E, h = X.h.ember, X.h.hero
  X.cues(E, {{0.9, function(E) E:sniff() end}}, lt, 0.65 + math.max(lt, 0) * 0.5); X.h.castle:seek(1.35 + math.max(lt, 0))
  if h then place(h, R(0.5, 0.3, -47), R(6, 0, -34), hy(h)); M.idle(h, lt); K.face(h, "deadpan"); K.over(h, {ls = {rad(160), 0, rad(8)}, le = {rad(-10), 0, 0}}) end
  local z = sm(1.95, 2.2, lt)
  local pos = R(-8 + 3 * sm(0, 3.4, lt), 4.6, -56 + 2 * sm(0, 3.4, lt))
  return K.cam(pos, R(4.5, 4.6, -41)), lerp(54, 30, z), 0.002 + 0.01 * math.exp(-((lt - 2.2) / 0.1) ^ 2)
end, {init = cutInit(), far = 0.2, focus = 16, focusR = 14})

-- ===== 406  first night: sniffed, sneezed, eyebrows gone (symmetrical, deadpan) =====
mk(406, LT, function(lt, dur, S)
  local E, h = X.h.ember, X.h.hero
  X.cues(E, {{0.2, function(E) E:eyeOpen() end}, {0.8, function(E) E:sneeze(R(3, 20, -90)) end}}, lt, 0.65)
  X.h.castle:seek(1.35 + math.max(lt, 0))
  if h then place(h, KID, KID + V3(0, 0, -20), hy(h)); M.idle(h, lt); K.face(h, "deadpan") end
  local pos = R(3.4, 5.4, -54)
  local fl = math.exp(-((lt - 1.95) / 0.22) ^ 2)
  if not X.h.fb then
    X.h.fb = X.part("FireBall", V3(22, 22, 22), CF(pos), Color3.fromRGB(255, 120, 24), Enum.Material.Neon, Enum.PartType.Ball, 1)
    X.h.fb2 = X.part("FireCore", V3(14, 14, 14), CF(pos), Color3.fromRGB(255, 226, 120), Enum.Material.Neon, Enum.PartType.Ball, 1)
  end
  X.h.fb.CFrame = CF(pos + V3(0, 0, 13)); X.h.fb.Transparency = 1 - clamp(fl * 1.3, 0, 1) * 0.9
  X.h.fb2.CFrame = CF(pos + V3(0, 0, 11)); X.h.fb2.Transparency = 1 - clamp(fl * 1.3, 0, 1) * 0.95
  if X.h.sooted then soot(h, true) end
  if lt >= 2.15 and not X.h.sooted then X.h.sooted = true; soot(h, true); X.puff(KID + V3(0, 5.5, -1), Color3.fromRGB(60, 56, 54), 26, 2.2, 1.6) end
  return K.cam(pos, R(3.4, 5.4, -44)), 40, 0.002 + 0.03 * math.exp(-((lt - 1.95) / 0.3) ^ 2)
end, {init = cutInit(), far = 0.2, focus = 10, focusR = 12})

-- ===== 407  They grew back. I came back anyway. (sooty blink, then a wide through the doorway: mitts and a pot) =====
mk(407, LT, function(lt, dur, S)
  local E, h = X.h.ember, X.h.hero
  X.cues(E, {}, lt, 0.65 + math.max(lt, 0) * 0.5); X.h.castle:seek(1.35 + math.max(lt, 0))
  local second = lt >= 1.0
  if h then
    if not X.h.init7 then X.h.init7 = true; show(h, {"Mitt", "MittDot", "Pot", "PotRim", "PotHandle"}, false); show(h, {"Bucket", "BucketBand", "Fish", "FishTail", "FishEye"}, false) end
    if not second then
      X.h.sooted = true; soot(h, true); place(h, KID, KID + V3(0, 0, -20), hy(h)); M.idle(h, lt)
      local b = (math.abs(lt - 0.35) < 0.09 or math.abs(lt - 0.7) < 0.09)
      K.face(h, b and "laugh" or "deadpan")
    else
      if not X.h.shown7 then X.h.shown7 = true; show(h, {"Mitt", "MittDot", "Pot", "PotRim", "PotHandle"}, true); X.h.sooted = false; soot(h, false) end
      M.walk(h, lt, 1.0, dur + 0.4, V3(O.X - 12, 0, O.Z - 52), V3(O.X + 2, 0, O.Z - 46), {y = hy(h)}); K.face(h, "deadpan")
    end
  end
  if not second then return K.cam(R(-3.6 + 0.8 * lt, 5.7, -49.5), R(3.2, 5.5, -44)), 30, 0.002 end
  local u = (lt - 1.0) / (dur - 0.6)
  return K.cam(R(-16 + 3 * u, 4.0, -64), R(3, 6, -42)), 50, 0.002
end, {init = cutInit(), far = 0.2, focus = 10, focusR = 14})

-- ===== 408  three years of pictures (over the dragon's shoulder; the wall fills with chalk) =====
mk(408, LT, function(lt, dur, S)
  local E, h = X.h.ember, X.h.hero
  X.cues(E, {}, lt, 0.65 + math.max(lt, 0) * 0.5); X.h.castle:seek(1.35 + math.max(lt, 0))
  X.chalk(clamp((lt + 0.2) / (dur - 0.2), 0, 1))
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  if h then
    local hx = lerp(-36, -10, u)
    place(h, R(hx, 0.3, -46.5), R(hx, 0, -60), hy(h)); M.idle(h, lt)
    K.over(h, {rs = {rad(150 + 12 * sin(lt * 6)), 0, rad(-8)}, re = {rad(-12), 0, 0}, neck = {rad(-12), 0, 0}}); K.face(h, "smile")
  end
  return K.cam(R(lerp(-10, -5, u), 3.2, -33), R(lerp(-32, -18, u), 6, -47)), 62, 0.002
end, {init = cutInit({wall = true, door = true}), far = 0.2, focus = 26, focusR = 20})

-- ===== 410  It had never seen any of them. (extreme close-up on the eye, drifts up to the ceiling) =====
mk(410, LT, function(lt, dur, S)
  local E = X.h.ember
  X.cues(E, {{-0.5, function(E) E:eyeOpen() end}, {0.7, function(E) E:lookAt(R(8, 60, -20)) end}}, lt, 0.9)
  X.h.castle:seek(1.35 + math.max(lt, 0))
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local gp, gcf = E.LeftGaze.WorldPosition, E.LeftGaze.WorldCFrame
  -- the chalk sun, reflected in the eye: a small warm disc with orange rays and a blue wave on the glassy globe (radius 2.18)
  if not X.h.refl then
    X.h.refl = {}
    X.h.refl[1] = X.part("ReflSun", V3(0.1, 0.9, 0.9), CF(gp), Color3.fromRGB(255, 226, 90), Enum.Material.Neon, Enum.PartType.Cylinder, 0.1)
    for i = 1, 8 do X.h.refl[#X.h.refl + 1] = X.part("ReflRay", V3(0.5, 0.1, 0.06), CF(gp), Color3.fromRGB(255, 170, 50), Enum.Material.Neon, Enum.PartType.Block, 0.1) end
    X.h.refl[#X.h.refl + 1] = X.part("ReflWave", V3(1.2, 0.14, 0.06), CF(gp), Color3.fromRGB(90, 160, 240), Enum.Material.Neon, Enum.PartType.Block, 0.15)
    X.h.refl[#X.h.refl + 1] = X.part("ReflWave", V3(0.9, 0.12, 0.06), CF(gp), Color3.fromRGB(130, 190, 250), Enum.Material.Neon, Enum.PartType.Block, 0.15)
  end
  local look = gcf.LookVector; local rt, up = gcf.RightVector, gcf.UpVector
  local nrm = (look * 2.0 + rt * 0.45 + up * -0.2).Unit
  local base = gp + nrm * 2.3
  local cf0 = CFrame.lookAt(base, base + nrm)
  local fade = sm(0.7, 1.3, lt)
  local nr = #X.h.refl
  X.h.refl[1].CFrame = cf0 * ANG(0, rad(90), 0); X.h.refl[1].Transparency = 1 - 0.95 * fade
  for i = 1, 8 do local a = (i - 1) / 8 * pi * 2; X.h.refl[i + 1].CFrame = cf0 * ANG(0, 0, a) * CF(0.72, 0, 0); X.h.refl[i + 1].Transparency = 1 - 0.9 * fade end
  X.h.refl[nr - 1].CFrame = cf0 * CF(0.15, -0.8, 0); X.h.refl[nr - 1].Transparency = 1 - 0.85 * fade
  X.h.refl[nr].CFrame = cf0 * CF(0.3, -1.0, 0); X.h.refl[nr].Transparency = 1 - 0.85 * fade
  return K.cam(gp + gcf.LookVector * (14 - 1.5 * u) + gcf.RightVector * -0.6 + V3(0, 1.2, 0), gp + up * (0.4 * u)), 30 - 4 * u, 0.0015
end, {init = cutInit(), far = 0.1, focus = 7, focusR = 2.5})

-- ===== 411  In three years, it never said a single word. (wide two-shot from the floor; the kid chats, the dragon blinks) =====
mk(411, LT, function(lt, dur, S)
  local E, h = X.h.ember, X.h.hero
  X.cues(E, {{-0.5, function(E) E:eyeOpen() end}}, lt, 0.9 + math.max(lt, 0) * 0.3); X.h.castle:seek(1.35 + math.max(lt, 0))
  if h then
    place(h, R(-7, 0.3, -44), R(6, 0, -36), hy(h)); M.idle(h, lt)
    local a = sin(lt * 7)
    K.over(h, {rs = {rad(150 + 20 * a), 0, rad(-10)}, ls = {rad(150 - 20 * a), 0, rad(10)}, neck = {rad(-6 * a), 0, 0}}); K.face(h, "open")
  end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(R(-3 + 2 * u, 3.0, -64 + 3 * u), R(4, 7.5, -38)), 44, 0.002
end, {init = cutInit(), far = 0.1, focus = 40, focusR = 40})

-- ===== 413  Every year, the dragon let him. (dozens of chains, calm, chin down next to the kid; top-down crane up) =====
mk(413, LT, function(lt, dur, S)
  local E, h = X.h.ember, X.h.hero
  X.cues(E, {{-0.5, function(E) E:chainsAdd(20) end}}, lt, 0.5 + math.max(lt, 0) * 0.4); X.h.castle:seek(1.35 + math.max(lt, 0))
  if h then place(h, R(-6, 0.3, -30), R(8, 0, -26), hy(h) - 1.3); M.idle(h, lt); K.sit(h, {neck = {rad(-6), 0, 0}}); K.face(h, "smile") end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  return K.cam(R(lerp(-4, 4, u), lerp(46, 40, u), -76), R(4, 0, -18)), lerp(62, 56, u), 0.002
end, {init = cutInit({wall = false}), far = 0.1, focus = 60, focusR = 60})
return L
