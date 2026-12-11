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

-- ===== 401-403  ONE continuous camera move (0-7.77 s): crane down the cutaway, through the ground line, along a chain to the collar, whip to the tiny door, the door bangs open, the kid steps in =====
local LIGHTSVC = game:GetService("Lighting")
local C3 = Color3.fromRGB
local OPENB = {[401] = 0, [402] = 3.378, [403] = 6.165}
local KFT = {0, 1.6, 3.38, 4.2, 4.75, 5.2, 5.55, 5.9, 6.25, 6.9, 7.77, 8.4}
local KFP = {R(0, 52, -158), R(-4, 42, -136), R(-26, 18, -106), R(-50, 8, -62), R(-49, 6, -40), R(-42, 8, -29), R(-28, 14, -28), R(-17, 18, -29), R(-17, 16, -31), R(-17, 15, -32), R(-15, 13, -33), R(-14, 12.5, -34)}
local KFQ = {R(0, 50, 0), R(0, 32, -4), R(-20, 8, -14), R(-50, 3, -24), R(-44, 4, -21), R(-28, 8, -20), R(-14, 15, -19), R(-3, 18, -17), R(3, 7, -46), R(3, 7, -48), R(3, 7, -48), R(3, 7, -48)}
local KFF = {60, 58, 56, 54, 52, 50, 48, 46, 44, 42, 41, 40}
local function hz(arr, T, isNum)
  local n = #KFT
  T = clamp(T, KFT[1], KFT[n])
  local i = 1
  while i < n - 1 and T > KFT[i + 1] do i = i + 1 end
  local t0, t1 = KFT[i], KFT[i + 1]
  local function tan(k)
    local ka, kb = math.max(k - 1, 1), math.min(k + 1, n)
    return (arr[kb] - arr[ka]) / (KFT[kb] - KFT[ka])
  end
  local d = t1 - t0; local sx = (T - t0) / d
  local m0, m1 = tan(i) * d, tan(i + 1) * d
  local s2, s3 = sx * sx, sx * sx * sx
  return arr[i] * (2 * s3 - 3 * s2 + 1) + m0 * (s3 - 2 * s2 + sx) + arr[i + 1] * (-2 * s3 + 3 * s2) + m1 * (s3 - s2)
end
local RATTLE = {3.95, 4.55, 5.1, 5.7}
local BANG = 6.55
local function rattleEnv(T)
  local e = 0
  for _, b in ipairs(RATTLE) do if T >= b then e = e + math.exp(-(T - b) / 0.14) end end
  return clamp(e, 0, 1.2)
end
local function emitter(par, o)
  local e = Instance.new("ParticleEmitter"); e.Texture = o.tex or "rbxasset://textures/particles/smoke_main.dds"; e.Rate = o.rate or 0
  e.Color = ColorSequence.new(o.col or C3(255, 255, 255)); e.LightEmission = o.le or 0; e.LightInfluence = o.li or 1
  e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, o.s0 or 1), NumberSequenceKeypoint.new(1, o.s1 or 3)})
  e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, o.a0 or 0.5), NumberSequenceKeypoint.new(0.7, o.a1 or 0.8), NumberSequenceKeypoint.new(1, 1)})
  e.Lifetime = NumberRange.new(o.l0 or 1, o.l1 or 2); e.Speed = NumberRange.new(o.v0 or 2, o.v1 or 4); e.SpreadAngle = Vector2.new(o.spread or 25, o.spread or 25)
  e.Acceleration = o.acc or V3(); e.EmissionDirection = o.dir or Enum.NormalId.Top; e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-30, 30)
  e.Parent = par; return e
end
local function openInit(S, dur)
  X.clear(); X.cutaway()
  local H = X.h
  H.hero = hero(S)
  if H.hero then H.hero:SetAttribute("SkinC", H.hero:FindFirstChild("Head") and H.hero.Head.Color) end
  X.frontWall(true)
  H.wall = {}
  for _, d in ipairs(X.folder():GetChildren()) do
    if d:IsA("BasePart") and (d.Name == "FrontWall" or d.Name == "Block" or d.Name == "DoorTrim") then H.wall[#H.wall + 1] = d; d.Transparency = 1; d.CastShadow = false end
    if d.Name == "DoorGlow" then H.glow = d; d.Transparency = 1; d.CastShadow = false end
  end
  local leaf = X.part("DoorLeaf", V3(9, 12.2, 0.9), CF(), C3(112, 76, 46), Enum.Material.Wood); leaf.Transparency = 1; leaf.CastShadow = false; H.leaf = leaf
  for k = 1, 3 do local b = X.part("DoorBand", V3(9.05, 0.7, 1.0), CF(), C3(48, 46, 50), Enum.Material.Metal); b.Transparency = 1; b.CastShadow = false; H.leafBands = H.leafBands or {}; H.leafBands[k] = b end
  local dl = Instance.new("PointLight"); dl.Color = C3(255, 236, 190); dl.Range = 70; dl.Brightness = 0; dl.Shadows = false
  local lp = X.part("DoorLight", V3(1, 1, 1), CF(R(3, 7, -50)), C3(255, 255, 255), Enum.Material.SmoothPlastic, Enum.PartType.Ball, 1); lp.CastShadow = false; dl.Parent = lp; H.doorLight = dl
  -- the dragon's belly light and breath
  local E = H.ember
  local th = E.Model:FindFirstChild("Thorax, shoulder girdle and pelvis")
  H.thorax = th
  local bp = X.part("BellyLight", V3(1, 1, 1), CF(R(0, 14, 6)), C3(255, 255, 255), Enum.Material.SmoothPlastic, Enum.PartType.Ball, 1); bp.CastShadow = false
  local bl = Instance.new("PointLight"); bl.Color = C3(255, 150, 70); bl.Range = 55; bl.Brightness = 1.5; bl.Shadows = false; bl.Parent = bp; H.belly = bl; H.bellyPart = bp
  H.shimmer = emitter(bp, {rate = 3, col = C3(255, 220, 190), a0 = 0.93, a1 = 0.96, s0 = 14, s1 = 30, l0 = 2.5, l1 = 3.5, v0 = 5, v1 = 9, spread = 10, li = 0})
  if E.Muzzle then H.smoke = emitter(E.Muzzle, {rate = 0, col = C3(185, 178, 175), a0 = 0.35, a1 = 0.7, s0 = 1.2, s1 = 5.5, l0 = 1.5, l1 = 2.6, v0 = 2, v1 = 5, spread = 14, acc = V3(0, 2.4, 0), dir = Enum.NormalId.Front}) end
  -- chimney smoke on the castle
  H.chim = {}
  for _, d in ipairs(workspace.KDClient:GetDescendants()) do
    if d:IsA("BasePart") and d.Name:lower():find("chimney") and d.Position.Y > 30 and #H.chim < 5 then H.chim[#H.chim + 1] = emitter(d, {rate = 4, col = C3(225, 225, 228), a0 = 0.45, a1 = 0.8, s0 = 1.6, s1 = 7, l0 = 3, l1 = 5, v0 = 3, v1 = 5, spread = 8, acc = V3(1.2, 0.6, 0), li = 1}) end
  end
  -- chains: remember every link
  H.tether = {}
  local tt = E.Model:FindFirstChild("Iron tethers")
  if tt then for _, m in ipairs(tt:GetChildren()) do
    local ps = {}; for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then ps[#ps + 1] = d end end
    H.tether[#H.tether + 1] = {ps = ps, orig = {}, big = (m.Name:find("2") ~= nil)}
  end end
  -- dust that falls from the ceiling at each rattle
  local dp = X.part("DustSrc", V3(40, 1, 24), CF(R(30, 33, -30)), C3(255, 255, 255), Enum.Material.SmoothPlastic, Enum.PartType.Block, 1); dp.CastShadow = false
  H.dustPart = dp
  H.dust = emitter(dp, {rate = 0, col = C3(176, 150, 120), a0 = 0.45, a1 = 0.75, s0 = 0.5, s1 = 1.1, l0 = 1.6, l1 = 2.6, v0 = 0, v1 = 3, spread = 40, acc = V3(0, -9, 0), dir = Enum.NormalId.Bottom, li = 0})
  H.dust.Shape = Enum.ParticleEmitterShape.Box
  -- townsfolk strolling on the grass on top
  H.folk = {}
  for i, n in ipairs({"Farmer", "Grandma", "Bard", "Baker", "Merchant"}) do local m = X.act(S, n); if m then H.folk[#H.folk + 1] = {m = m, i = i} end end
  H.lastT = -1
end
local GY = 36
local function openFrame(S, T, cpos, clook)
  local H = X.h
  local E, C = H.ember, H.castle
  if not E then return end
  E:seek(1.1 + T * 0.45); C:seek(1.35 + T)
  local ph = T * 2 * pi / 2.6
  local br = 0.5 + 0.5 * sin(ph - 1.2)          -- 0..1 breath
  local ex = 0.5 + 0.5 * sin(ph - 1.2 + pi)       -- exhale
  if H.belly then H.belly.Brightness = 0.7 + 2.6 * br end
  if H.thorax then local ok, pv = pcall(function() return H.thorax:GetPivot().Position end); if ok then H.bellyPart.Position = pv + V3(0, -2, -6) end end
  if H.smoke then H.smoke.Rate = 5 + 34 * ex ^ 2 end
  -- chains: tighten / slacken with each breath, jump on the rattles
  local rt = rattleEnv(T)
  for _, ch in ipairs(H.tether) do
    local n = #ch.ps
    for i, p in ipairs(ch.ps) do
      if not ch.orig[i] then ch.orig[i] = p.CFrame end
      local u = (i - 1) / math.max(n - 1, 1)
      local w = sin(pi * u)
      local dy = -0.8 * (0.5 - br) * w + (ch.big and 1.0 or 0.45) * rt * w * sin(T * 47 + i * 1.7) * 0.9
      local dx = (ch.big and 1.0 or 0.45) * rt * w * sin(T * 39 + i * 2.3) * 0.5
      p.CFrame = ch.orig[i] + V3(dx, dy, 0)
    end
  end
  -- dust: a burst on every rattle
  for _, b in ipairs(RATTLE) do if H.lastT < b and T >= b and H.lastT >= 0 then H.dust:Emit(40) end end
  H.dust.Rate = 14 * clamp(rt, 0, 1) + (T > 6.45 and T < 7.2 and 10 or 0)
  if cpos then H.dustPart.Position = V3(cpos.X + clook.X * 16, 33, cpos.Z + clook.Z * 16) end
  if T >= BANG and H.lastT < BANG and H.lastT >= 0 then H.dust:Emit(90) end
  H.lastT = T
  -- the front wall comes in once the camera is inside; the door
  local wa = 1 - sm(4.75, 5.25, T)
  for _, p in ipairs(H.wall) do p.Transparency = wa; p.CastShadow = wa < 0.5 end
  local oa = clamp((T - BANG) / 0.18, 0, 1)
  local sw = oa < 1 and rad(108) * (1 - (1 - oa) ^ 3) or rad(100 + 8 * math.exp(-(T - BANG - 0.18) / 0.25) * cos((T - BANG - 0.18) * 20))
  local hinge = R(7.5, 6.1, -48.4)
  local lcf = CF(hinge) * ANG(0, sw, 0) * CF(-4.5, 0, 0)
  H.leaf.CFrame = lcf; H.leaf.Transparency = wa
  for k, b in ipairs(H.leafBands) do b.CFrame = lcf * CF(0, -4.2 + k * 3.0, 0); b.Transparency = wa end
  local open = T >= BANG
  H.glow.Transparency = open and 0 or 1
  H.doorLight.Brightness = open and (0.5 + 1.4 * math.exp(-(T - BANG) / 0.4)) or 0
  H.doorLight.Parent.Position = R(3, 7, -60)
  -- the kid steps through with the bucket
  local h = H.hero
  if h then
    if T >= BANG + 0.12 then M.walk(h, T, BANG + 0.12, 8.0, V3(O.X + 3, 0, O.Z - 54), V3(O.X + 3, 0, O.Z - 44.5), {y = hy(h)}); K.face(h, "deadpan")
    else h:PivotTo(CF(O.X + 3, -300, O.Z - 60)) end
  end
  -- folk on top
  for _, f in ipairs(H.folk) do
    local x0 = -34 + f.i * 11
    local dir = (f.i % 2 == 0) and 1 or -1
    M.walk(f.m, T, 0, 10, V3(O.X + x0 - dir * 6, 0, O.Z - 40 - (f.i % 3) * 3), V3(O.X + x0 + dir * 14, 0, O.Z - 40 - (f.i % 3) * 3), {y = GY + hy(f.m) - 3.3})
  end
  -- light: bright morning on the outside, warm firelight once inside
  local b = sm(1.5, 3.9, T)
  LIGHTSVC.Ambient = C3(95, 90, 90):Lerp(C3(170, 130, 104), b)
  LIGHTSVC.OutdoorAmbient = C3(150, 150, 155):Lerp(C3(150, 118, 98), b)
  LIGHTSVC.ExposureCompensation = lerp(-0.12, 0.22, b)
  local at = LIGHTSVC:FindFirstChildOfClass("Atmosphere"); if at then at.Color = C3(215, 225, 240):Lerp(C3(150, 95, 60), b); at.Decay = C3(150, 170, 200):Lerp(C3(90, 40, 20), b) end
end
local function openCam(T)
  local pos, tgt, fov = hz(KFP, T), hz(KFQ, T), hz(KFF, T)
  local sh = rattleEnv(T) * 0.16 + (T >= BANG and 0.5 * math.exp(-(T - BANG) / 0.3) or 0)
  if sh > 0 then pos = pos + V3(sin(T * 71) * sh, cos(T * 83) * sh, sin(T * 59) * sh * 0.5) end
  return pos, tgt, fov
end
_G.KD_OPENCAM = openCam
for _, n in ipairs({401, 402, 403}) do
  mk(n, "kd_day", function(lt, dur, S)
    local T = tonumber(workspace:GetAttribute("KDTT")) or (lt + OPENB[n])
    if workspace:GetAttribute("KDSCAN") then
      workspace:SetAttribute("KDSCAN", nil)
      local out = {}
      local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.FilterDescendantsInstances = {workspace.KDClient}
      for TT = 0, 8.4, 0.15 do
        local pp = openCam(TT)
        local hits = {}
        for _, q in ipairs(workspace:GetPartBoundsInRadius(pp, 2.4, op)) do
          if q.Transparency < 0.95 and q.Name ~= "DoorGlow" and not q.Name:find("Chalk") and q.Name ~= "DustSrc" and q.Name ~= "BellyLight" and q.Name ~= "DoorLight" and not (TT < 5 and (q.Name == "Block" or q.Name == "FrontWall")) then hits[q.Parent.Name .. "/" .. q.Name] = true end
        end
        local str = ""; for k in pairs(hits) do str = str .. k .. "; " end
        if str ~= "" then out[#out + 1] = string.format("T%.2f (%.0f,%.0f,%.0f): %s", TT, pp.X - 47000, pp.Y, pp.Z, str:sub(1, 150)) end
      end
      workspace:SetAttribute("KDSCANRES", #out .. " hits\n" .. table.concat(out, "\n"))
    end
    local pos, tgt, fov = openCam(T)
    openFrame(S, T, pos, (tgt - pos).Unit)
    return K.cam(pos, tgt), fov, 0.002
  end, {init = openInit, far = 0.06, focus = 70, focusR = 110, settle = 0.5})
end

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
