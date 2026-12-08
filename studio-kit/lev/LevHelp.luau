-- ReplicatedStorage.LevHelp (Claude, 12-07): one timeline for the harbor of "THE LEVIATHAN KNELT TO ME."
-- Water level, the ships, the Leviathan pose and the hero ride as functions of story time, so every camera angle agrees.
local H = {}
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("LevKit"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos = math.rad, math.sin, math.cos
local clamp = math.clamp
H.K = K
H.DECK = -1                       -- jetty deck top
H.WFULL, H.WLOW = -6.6, -25.5     -- water surface full / drained
H.HERO = V3(14010, 0, -17.5)      -- hero on the north jetty end, facing north (yaw 0)
H.PRINCE = V3(14017, 0, -19.2)
H.KIDS = {{"TownKidFinn", 14021}, {"TownKidPip", 14025}, {"TownKidNell", 14029}, {"TownKidBea", 14013.5}, {"Mira", 14033}}
H.SERP = V3(14022, 0, -31)        -- duke's sea serpent, north of the jetty
H.RISE = V3(13981, 0, -55)        -- where the Leviathan comes up (lighthouse behind it from the jetty)
H.ROCK = V3(13880, 0, -205)       -- the king's black rock (turtle) with the castle
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
H.sm, H.lerp = sm, lerp
-- ===== water =====
function H.waterY(t)
  if t < 14.55 then return H.WFULL end
  if t < 53.7 then
    local x = clamp((t - 14.55) / 1.85, 0, 1); x = x * x * (3 - 2 * x)
    return lerp(H.WFULL, H.WLOW, x)
  end
  local x = clamp((t - 53.7) / 1.5, 0, 1); x = 1 - (1 - x) ^ 2
  return lerp(H.WLOW, H.WFULL, x)
end
local origs = {}
local function harbor() return workspace.Bank.Worlds.Harbor end
local function orig(m) if not origs[m] then origs[m] = m:GetAttribute("OrigPivot") or m:GetPivot() end return origs[m] end
function H.world(S, t)
  local wy = H.waterY(t)
  local slab = S.act("WaterSlab")
  local wf = S.act("WaveFront")
  if wf then local u = math.clamp((t - 53.7) / 1.5, 0, 1); wf.CFrame = CF(13905, wy - 1 + 4 * (1 - u), -270 + 330 * u); wf.Transparency = (u <= 0 or u >= 1) and 1 or 0.15 end
  if slab then slab.CFrame = CF(slab.Position.X, wy - slab.Size.Y / 2, slab.Position.Z) end
  local drop = clamp(H.WFULL - wy, 0, 30)
  local hb = harbor()
  local ship = hb.Set:FindFirstChild("The Kestrel")
  if ship and not S._noShip then
    local d = math.min(drop, 13.2)
    local sat = sm(16.9, 17.5, t) * (1 - sm(53.9, 54.9, t))
    local bump = (t > 17.15 and t < 17.6) and sin((t - 17.15) / 0.45 * math.pi) * 0.9 or 0
    local cf = orig(ship) * CF(0, -d + bump, 0) * CFrame.Angles(rad(2.2) * sat, 0, rad(-6.5) * sat)
    if (ship:GetPivot().Position - cf.Position).Magnitude > 0.01 or sat > 0 then ship:PivotTo(cf) end
  end
  local same = S._lastDrop and math.abs(drop - S._lastDrop) < 0.01
  S._lastDrop = drop
  local craft = hb.Life["Wind, sea and lanterns"]:FindFirstChild("Harbor craft at their buoys")
  if craft and not same then
    for i, b in ipairs(craft:GetChildren()) do
      if b:IsA("Model") then
        local d = math.min(drop, 16.5)
        local sat = clamp((drop - 12) / 6, 0, 1)
        b:PivotTo(orig(b) * CF(0, -d, 0) * CFrame.Angles(rad(4) * sat, 0, rad(i % 2 == 0 and 9 or -8) * sat))
      end
    end
  end
  for _, nm in ipairs({"Wind ruffles, tide races and foam", "Harbor channel markers"}) do
    local f = hb.Life["Wind, sea and lanterns"]:FindFirstChild(nm)
    if f and not same then f:PivotTo(orig(f) * CF(0, -(drop > 0.5 and 60 or 0), 0)) end
  end
  return wy
end
-- ===== Leviathan =====
local B0, B1 = V3(13977, -90, -58), V3(13979, -46, -57)
local function riseCtrl(hy, sway)
  local f = (hy + 24)
  return {B0, B1, V3(13980, -24 + 0.28 * f, -55.5), V3(13981 + sway * 0.3, -24 + 0.56 * f, -52), V3(13983 + sway * 0.7, -24 + 0.82 * f, -48.5), V3(13986 + sway, hy, -46)}
end
local KNEEL = {B0, B1, V3(13981, 0, -58), V3(13992, 22, -62), V3(14004, 14, -58.5), V3(14010, 4.5, -50.1)}
local SNIFF = {B0, B1, V3(13981, 0, -58), V3(13993, 22, -63), V3(14007, 15, -59.5), V3(14012.6, 5.4, -51.8)}
local BRIDGE = {B0, B1, V3(13983, -18, -60), V3(13994, -6, -63), V3(14003, 6, -59), V3(14010, 8.7, -48.3)}
local LIFT = {B0, B1, V3(13980, 0, -57), V3(13984, 40, -58), V3(13990, 76, -57), V3(13995, 92, -52)}
H.KNEEL, H.BRIDGE, H.LIFT = KNEEL, BRIDGE, LIFT
local function mix(a, b, x) local o = {} for i = 1, #a do o[i] = a[i]:Lerp(b[i], x) end return o end
local function dirTo(a, b) return (b - a).Unit end
local KDIR = V3(0, -0.14, 0.99).Unit
local SDIR = V3(0.15, -0.1, 0.98).Unit
local BDIR = V3(0, -0.21, 0.98).Unit
local LDIR = V3(0.15, -0.17, 0.97).Unit
local NDIR = V3(-0.48, -0.08, -0.87).Unit
local function heroLook() return V3(14010, 3, -17.5) end
-- swim path toward the rock
local SW0, SW1 = V3(13992, 16, -84), V3(13900, 18, -178)
local function swimCtrl(t)
  local u = clamp((t - 63.4) / (66.9 - 63.4), 0, 1.2)
  local hpos = SW0:Lerp(SW1, u) + V3(0, 1.5 * sin(t * 6), 0)
  local dir = (SW1 - SW0).Unit
  local o = {}
  for i = 1, 5 do
    local d = (6 - i) * 24
    local p = hpos - dir * d
    local y = -10 + 11 * sin(i * 1.7 - t * 4.5)
    if i == 5 then y = 2 + 4 * sin(t * 4.5) end
    o[#o + 1] = V3(p.X, (i <= 1) and -40 or y, p.Z)
  end
  o[#o + 1] = hpos
  return o, dir
end
-- returns ctrl, opts for story time t (harbor part, t < 66.9)
function H.levPose(t)
  if t < 19.6 then return riseCtrl(-60, 0), {headDir = Vector3.yAxis, dorsal = V3(-0.8, 0, -0.6)} end
  if t < 21.6 then
    local x = clamp((t - 19.6) / 1.9, 0, 1)
    local e = 1 - (1 - x) ^ 2.2
    local hy = lerp(-50, 90, e) + 3 * sin(x * math.pi)
    local look = dirTo(V3(13986, 88, -46), heroLook())
    local hd = Vector3.yAxis:Lerp(look, sm(0.55, 1, x)).Unit
    return riseCtrl(hy, 0), {headDir = hd, dorsal = V3(-0.7, 0, -0.7), jaw = 0.25 * sm(0.3, 0.8, x)}
  end
  local roar = sm(21.55, 21.85, t) * (1 - sm(22.65, 23.1, t))
  if t < 32.77 then
    local sw = 1.8 * sin(t * 1.1)
    local hy = 88 + 1.4 * sin(t * 1.35)
    local look = dirTo(V3(13986 + sw, hy, -46), heroLook())
    return riseCtrl(hy, sw), {headDir = look, dorsal = V3(-0.7, 0.2, -0.7), jaw = 0.05 + 0.95 * roar}
  end
  if t < 44.36 then
    local x = sm(32.77, 35.06, t)
    local a = riseCtrl(88 + 1.4 * sin(32.77 * 1.35), 1.8 * sin(32.77 * 1.1))
    local c = mix(a, KNEEL, x)
    local look0 = dirTo(a[6], heroLook())
    local hd = look0:Lerp(KDIR, x).Unit
    local breathe = sm(35.06, 36, t) * 0.25 * sin(t * 2.2)
    c[6] = c[6] + V3(0, breathe, 0)
    return c, {headDir = hd, dorsal = V3(-0.5, 0.6, -0.5):Lerp(V3(0, 1, -0.4), x), jaw = 0.04}
  end
  if t < 47.5 then
    local x = sm(44.36, 45.1, t) * (1 - sm(46.0, 47.0, t))
    local c = mix(KNEEL, SNIFF, x)
    local hd = KDIR:Lerp(SDIR, x).Unit
    c[6] = c[6] + V3(0, 0.3 * sin(t * 14) * x, 0)
    return c, {headDir = hd, dorsal = V3(0, 1, -0.4), jaw = 0.04, sniff = x}
  end
  if t < 51.8 then
    local x = sm(47.5, 49.2, t)
    local c = mix(KNEEL, BRIDGE, x)
    return c, {headDir = KDIR:Lerp(BDIR, x).Unit, dorsal = V3(0, 1, -0.4), jaw = 0}
  end
  if t < 63.4 then
    local x = sm(51.8, 53.5, t)
    local c = mix(BRIDGE, LIFT, x)
    local hd = BDIR:Lerp(LDIR, x).Unit
    local turn = sm(61.6, 63.2, t)
    hd = hd:Lerp(NDIR, turn).Unit
    c[6] = c[6] + V3(0, 1.0 * sin(t * 1.3) * x, 0)
    return c, {headDir = hd, dorsal = V3(-0.4, 0.6, -0.3), jaw = 0}
  end
  local c, dir = swimCtrl(t)
  local x = sm(63.4, 64.2, t)
  local lc = mix(LIFT, c, x)
  local hd = NDIR:Lerp((dir + V3(0, -0.05, 0)).Unit, x).Unit
  return lc, {headDir = hd, dorsal = Vector3.yAxis, jaw = 0}
end
function H.lev(S, t, m, extra)
  m = m or S.act("Leviathan"); if not m then return end
  local c, o = H.levPose(t)
  if extra then for k, v in pairs(extra) do o[k] = v end end
  local head = K.pose(m, c, o)
  S._levHead = head
  return head, c, o
end
-- crown point (where the hero stands) in head space
H.CROWN = CF(0, 3.85 * K.H, -3.0 * K.H)
function H.heroOnHead(S, h, head, yawOff, t)
  local hip = h:GetAttribute("Hip") or 3
  local look = head.LookVector; local flat = V3(look.X, 0, look.Z); if flat.Magnitude < 0.05 then flat = V3(0, 0, -1) end
  local p = (head * H.CROWN).Position
  local cf = CFrame.lookAt(p, p + flat.Unit) * CFrame.Angles(0, yawOff or 0, 0) + V3(0, hip, 0)
  h:PivotTo(cf)
  return cf
end
-- ===== tags (BillboardGui made by LevStage.tag) =====
function H.tag(S, name, pos, show, pop)
  local p = S.act(name); if not p then return end
  p.CFrame = CF(pos)
  local bb = p:FindFirstChildOfClass("BillboardGui")
  if bb then
    bb.Enabled = show > 0.01
    local base = p:GetAttribute("W") or 6
    local hgt = p:GetAttribute("Hh") or 1.6
    local s = show * (1 + 0.35 * (pop or 0))
    bb.Size = UDim2.fromScale(hgt * s, base * s)
  end
end
-- ===== kids, crowd, fish, coins =====
function H.crowdPose(S, t, mode, amt, prefix)
  local M = S._M
  for _, m in ipairs(S.stage:GetChildren()) do
    if m:IsA("Model") and m.Name:sub(1, #(prefix or "Crowd")) == (prefix or "Crowd") then
      local ph = (m:GetAttribute("Ph") or 0)
      if mode == "cheer" then
        local b = sin(t * 10 + ph)
        M.over(m, {ls = {rad(150 + 14 * b) * amt, 0, rad(-12)}, rs = {rad(150 - 14 * b) * amt, 0, rad(12)}, neck = {rad(10) * amt, 0, 0}})
        S.face(m, "open")
      elseif mode == "gasp" then
        M.over(m, {waist = {rad(7) * amt, 0, 0}, neck = {rad(18) * amt, 0, 0}, ls = {rad(25) * amt, 0, rad(10)}, rs = {rad(25) * amt, 0, rad(-10)}})
        S.face(m, "shock")
      elseif mode == "look" then
        M.over(m, {neck = {rad(28) * amt, rad(8 * sin(ph)), 0}})
        S.face(m, "shock")
      elseif mode == "bow" then
        M.over(m, {waist = {rad(-35) * amt, 0, 0}, neck = {rad(-20) * amt, 0, 0}})
      end
    end
  end
end
-- fish leap: start (in water), apex height, duration
function H.fish(S, name, t, ta, dur, p0, p1, apex)
  local f = S.act(name); if not f then return nil end
  local u = (t - ta) / dur
  if u < 0 or u > 1.25 then f:PivotTo(CF(p0 - V3(0, 30, 0))); return nil end
  local uu = math.min(u, 1)
  local pos = p0:Lerp(p1, uu) + V3(0, apex * 4 * uu * (1 - uu), 0)
  if u > 1 then pos = p1 + V3(0, -6 * (u - 1), 0) end
  local vel = (p1 - p0) / dur + V3(0, apex * 4 * (1 - 2 * uu) / dur, 0)
  local cf = CFrame.lookAt(pos, pos + vel) * CFrame.Angles(0, 0, sin(t * 30) * 0.25)
  f:PivotTo(cf)
  return pos
end
function H.coin(S, name, t, ta, dur, p0, p1, apex)
  local c = S.act(name); if not c then return end
  local u = (t - ta) / dur
  if u < 0 then c.CFrame = CF(p0) * CFrame.Angles(0, 0, rad(90)); c.Transparency = 1; return end
  if u > 1 then c.Transparency = 1; return end
  c.Transparency = 0
  local pos = p0:Lerp(p1, u) + V3(0, apex * 4 * u * (1 - u), 0)
  c.CFrame = CF(pos) * CFrame.Angles(t * 25, t * 9, rad(90))
  return pos
end
-- splash ring: grows after a hit
function H.ring(S, name, t, ta, pos, maxR)
  local r = S.act(name); if not r then return end
  local u = (t - ta) / 0.9
  if u < 0 or u > 1 then r.Transparency = 1; return end
  local rr = 0.5 + (maxR or 5) * (1 - (1 - u) ^ 2)
  r.Size = V3(0.15, rr * 2, rr * 2); r.CFrame = CF(pos) * CFrame.Angles(0, 0, rad(90)); r.Transparency = 0.2 + 0.8 * u
end
return H
