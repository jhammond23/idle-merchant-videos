-- ReplicatedStorage.MinusHelp (Claude, 12-08): shared helpers for "MY MINUS ONE SWORD BROKE THEM ALL."
local H = {}
local RS = game:GetService("ReplicatedStorage")
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function eout(x) x = clamp(x, 0, 1); return 1 - (1 - x) ^ 2.4 end
local function hash(i, k) local v = sin(i * 12.9898 + k * 78.233) * 43758.5453; return v - math.floor(v) end
H.sm, H.lerp, H.eout, H.hash, H.M = sm, lerp, eout, hash, M
H.HERO_P, H.OPP_P = V3(7997, 0, 4), V3(8002.4, 0, 4)
H.LOGE = V3(8000.4, 8.94, -57.1)
H.GRAN = V3(7988, 0, 41.5)
H.EAST = V3(8084, 0, 2)
-- ===== people =====
function H.place(m, pos, yaw)
  if not m then return end
  local hip = m:GetAttribute("Hip") or 3
  m:PivotTo(CF(pos + V3(0, hip, 0)) * CFrame.Angles(0, yaw or 0, 0))
end
function H.yaw(from, to) local d = to - from; return math.atan2(-d.X, -d.Z) end
-- right arm: raise (deg, + = forward/up), elbow flex, wrist; plus optional waist lean
function H.arm(m, raise, elbow, extra)
  if not m then return end
  local spec = {rs = {rad(raise), 0, 0}, re = {rad(elbow or 10), 0, 0}}
  if extra then for k, v in pairs(extra) do spec[k] = v end end
  M.over(m, spec)
end
-- an overhead chop from story time ta to tb (wind-up before ta), returns 0..1 progress of the strike
function H.chop(m, t, ta, tb, opts)
  opts = opts or {}
  local wind = sm(ta - (opts.wind or 0.45), ta, t)
  local hit = sm(ta, tb, t)
  local up = opts.up or 200; local down = opts.down or 70; local rest = opts.rest or 60
  local r = lerp(lerp(rest, up, wind), down, hit)
  local lean = -rad(14) * hit + rad(8) * wind * (1 - hit)
  H.arm(m, r, 15 + 25 * wind * (1 - hit), {waist = {lean, rad(10) * wind * (1 - hit), 0}, ls = {rad(30) * wind, 0, rad(-10)}})
  return hit
end
function H.guard(m, raise) H.arm(m, raise or 75, 25, {ls = {rad(20), 0, rad(-12)}}) end
-- ===== swords =====
function H.sword(m) return m and m:FindFirstChild("Sword") end
function H.bladeCF(m)
  local s = H.sword(m); if not s then return nil end
  local b = s:FindFirstChild("Blade"); return b and b.CFrame, b and b.Size
end
function H.tip(m)
  local cf, sz = H.bladeCF(m); if not cf then return nil end
  return (cf * CF(0, sz.Y / 2, 0)).Position
end
function H.bladeMid(m) local cf = H.bladeCF(m); return cf and cf.Position end
-- hide the blade (keep the handle): part = "all" | "top" (top half only)
function H.breakBlade(m, broken)
  local s = H.sword(m); if not s then return end
  local key = broken and 1 or 0
  if s:GetAttribute("Broken") == key then return end
  s:SetAttribute("Broken", key)
  for _, n in ipairs({"Blade", "Edge", "Tip"}) do local p = s:FindFirstChild(n); if p then p.LocalTransparencyModifier = broken and 1 or 0
    for _, d in ipairs(p:GetChildren()) do if d:IsA("ParticleEmitter") then d.Enabled = not broken elseif d:IsA("PointLight") then d.Enabled = not broken end end end end
end
function H.swordVis(m, vis)
  local s = H.sword(m); if not s then return end
  for _, d in ipairs(s:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = vis and 0 or 1 end end
end
-- recolour the kid's blade edge (glow amount 0..1)
function H.kidGlow(m, x)
  local s = H.sword(m); if not s then return end
  local e = s:FindFirstChild("Edge"); local b = s:FindFirstChild("Blade")
  if e then
    if x > 0.02 then e.Material = Enum.Material.Neon; e.Color = Color3.fromRGB(255, 200, 90):Lerp(Color3.fromRGB(255, 250, 220), x) else e.Material = Enum.Material.Slate; e.Color = Color3.fromRGB(70, 40, 36) end
  end
  if b then b.Color = Color3.fromRGB(132, 134, 140):Lerp(Color3.fromRGB(235, 220, 180), x * 0.6) end
end
-- ===== tags =====
-- place a world-space tag at pos, facing toward 'face' (camera position or a target); show 0..1, pop 0..1
function H.tag(S, name, pos, face, show, pop, text)
  local p = S.act(name); if not p then return end
  local w, h = p:GetAttribute("W") or 4, p:GetAttribute("H") or 1.3
  local s = math.max(0.001, (show or 1) * (1 + 0.35 * (pop or 0)))
  if (show or 1) < 0.01 then p.CFrame = CF(0, -300, 0); return end
  local sz = V3(w * s, h * s, 0.05)
  if (p.Size - sz).Magnitude > 0.001 then p.Size = sz end
  local fl = V3(face.X, pos.Y, face.Z); if (fl - pos).Magnitude < 0.05 then fl = pos + V3(0, 0, 1) end
  p.CFrame = CFrame.lookAt(pos, fl)
  if text then for _, sg in ipairs(p:GetChildren()) do if sg:IsA("SurfaceGui") then local tl = sg:FindFirstChild("Txt", true); if tl and tl.Text ~= text then tl.Text = text end end end end
end
-- a tag floating above a sword's tip (or a point above a person)
function H.swordTag(S, name, m, face, show, pop, lift, text)
  local tp = H.tip(m); if not tp then return end
  H.tag(S, name, tp + V3(0, lift or 1.6, 0), face, show, pop, text)
end
-- the -1 glitch: small jitter + flicker
function H.glitch(S, name, t, amt)
  local p = S.act(name); if not p or amt <= 0 then return end
  local j = (hash(math.floor(t * 30), 3) - 0.5) * 0.35 * amt
  p.CFrame = p.CFrame * CF(j, 0, 0)
end
-- crowd tags: all of them, facing the camera, or turning toward 'target' by k
function H.crowdTags(S, camPos, show, target, k, t, fromPt)
  local n = S.stage:GetAttribute("CTags") or 0
  for i = 1, n do
    local p = S.act("CTag" .. i)
    if p then
      local pos = p:GetAttribute("Pos")
      if pos then
        local bob = 0.12 * sin((t or 0) * 2.2 + i)
        local delay = target and (hash(i, 7) * 0.35) or 0
        local kk = target and clamp((k - delay) / 0.65, 0, 1) or 0
        local f = camPos
        if target then
          local a = ((fromPt or camPos) - pos); local b = (target - pos)
          local ang = math.atan2(-a.X, -a.Z); local bng = math.atan2(-b.X, -b.Z)
          local d = (bng - ang + math.pi) % (2 * math.pi) - math.pi
          local yy = ang + d * (kk * kk * (3 - 2 * kk))
          f = pos + V3(-sin(yy), 0, -cos(yy))
        end
        H.tag(S, "CTag" .. i, pos + V3(0, bob, 0), f, show, 0)
      end
    end
  end
end
-- ===== pieces =====
-- shards fly out from origin at tb with an outward kick, fall to y=floor, spin; returns nothing
function H.pieces(S, prefix, n, t, tb, origin, opts)
  opts = opts or {}
  local spread, up, g, floor = opts.spread or 14, opts.up or 10, opts.g or 36, opts.floor or 0.1
  local dirBias = opts.dir or V3(0, 0, 0)
  for i = 1, n do
    local p = S.act(prefix .. i)
    if p then
      if t < tb then p.CFrame = CF(0, -300, 0) else
        local dt = t - tb
        local a = hash(i, 1) * math.pi * 2; local e = hash(i, 2)
        local v = V3(cos(a) * spread * (0.4 + 0.6 * e), up * (0.3 + hash(i, 3)), sin(a) * spread * (0.4 + 0.6 * e)) + dirBias
        local pos = origin + v * dt + V3(0, -0.5 * g * dt * dt, 0)
        local landed = false
        if pos.Y < floor then pos = V3(pos.X, floor, pos.Z); landed = true end
        local spin = landed and 0 or dt * (8 + 10 * hash(i, 4))
        p.CFrame = CF(pos) * CFrame.Angles(spin, spin * 0.7 + i, spin * 0.3)
      end
    end
  end
end
-- gold rain: pieces burst from origin at tb, then flutter down over a wide area (slower gravity, wide spread)
function H.goldRain(S, t, tb, origin, n)
  H.pieces(S, "Gold", n or 70, t, tb, origin, {spread = 22, up = 26, g = 18, floor = 0.15})
end
-- a quick bright flash sphere at pos from ta (grows, fades)
function H.flash(S, name, t, ta, pos, size, dur)
  local p = S.act(name); if not p then return end
  local u = (t - ta) / (dur or 0.35)
  if u < 0 or u > 1 then p.Transparency = 1; p.CFrame = CF(0, -300, 0); return end
  local s = (size or 6) * (0.3 + 0.7 * eout(u))
  p.Size = V3(s, s, s); p.CFrame = CF(pos); p.Transparency = clamp(0.1 + 0.9 * u, 0, 1)
end
function H.burst(S, name, pos, n)
  local p = S.act(name); if not p then return end
  p.CFrame = CF(pos); for _, d in ipairs(p:GetChildren()) do if d:IsA("ParticleEmitter") then d:Emit(n or 40) end end
end
-- ===== cast helpers =====
function H.humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
function H.prepAll(S) M.preload(H.humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
function H.idleAll(S, t, skip)
  for i, m in ipairs(H.humans(S)) do if not (skip and skip[m.Name]) then M.idle(m, t, m:GetAttribute("Ph") or i * 0.77) end end
end
-- the fence crowd: idle, optional cheer/laugh/point at ts, swords raised high (or not), looking at a point
function H.fence(S, t, mode, ts, lookAt, raise)
  for i = 1, 10 do
    local m = S.act("Fan" .. i)
    if m then
      if mode and ts and t >= ts - 0.05 then M.gesture(m, t, mode, ts + (i % 4) * 0.07, {loop = mode == "cheer" or mode == "laugh", seed = i})
      else M.idle(m, t, i * 0.71) end
      if lookAt then M.lookAt(m, lookAt, 0.8) end
      if raise and H.sword(m) then H.arm(m, raise + 6 * sin(t * 3 + i), 20) end
    end
  end
end
function H.fenceTags(S, camPos, show, t)
  for i = 1, 10 do local m = S.act("Fan" .. i); if m then H.swordTag(S, "FTag" .. i, m, camPos, show, 0, 1.3 + 0.08 * sin(t * 2 + i)) end end
end
-- hero at the duel spot, facing the opponent
function H.heroDuel(S, t, opts)
  local h = S.act("Hero"); if not h then return end
  opts = opts or {}
  H.place(h, opts.pos or H.HERO_P, opts.yaw or rad(-90))
  if opts.idle ~= false then M.idle(h, t, 0.3) end
  return h
end
function H.lookCam(m, cam, amt) if m and cam then M.lookAt(m, cam, amt or 0.6) end end
return H
