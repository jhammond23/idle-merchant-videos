-- ReplicatedStorage.IceHelp (Claude, 12-08): shared timelines for "THE ICE DRAGON KNELT TO ME."
-- Dragon poses as functions of story time (town and castle), snowballs, tags, torches, so every angle agrees.
local H = {}
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("IceKit"):Clone())
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos = math.rad, math.sin, math.cos
local clamp = math.clamp
H.K = K
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function eout(x) x = clamp(x, 0, 1); return 1 - (1 - x) ^ 2.4 end
local function hash(i, k) local v = sin(i * 12.9898 + k * 78.233) * 43758.5453; return v - math.floor(v) end
H.sm, H.lerp, H.eout, H.hash = sm, lerp, eout, hash
local function mix(a, b, x) local o = {} for i = 1, #a do o[i] = a[i]:Lerp(b[i], x) end return o end
H.mix = mix
-- ===== ground =====
local GRP = RaycastParams.new(); GRP.FilterType = Enum.RaycastFilterType.Exclude
function H.ground(S, x, z, top)
  GRP.FilterDescendantsInstances = {S.stage}
  local r = workspace:Raycast(V3(x, top or 140, z), V3(0, -300, 0), GRP)
  return r and r.Position.Y or 0
end
local TRP = RaycastParams.new(); TRP.FilterType = Enum.RaycastFilterType.Include; TRP.FilterDescendantsInstances = {workspace.Terrain}
function H.terrain(x, z)
  local r = workspace:Raycast(V3(x, 300, z), V3(0, -400, 0), TRP)
  return r and r.Position.Y or 0
end
-- ===== snowballs =====
-- place a snowball model: centre pos, radius r, roll angle about axis
function H.ball(S, name, pos, r, axis, ang, vis)
  local m = S.act(name); if not m then return end
  local r0 = m:GetAttribute("R") or 1
  local sc = math.max(0.05, r / r0)
  if math.abs(m:GetScale() - sc) > 0.002 then m:ScaleTo(sc) end
  local rot = (axis and axis.Magnitude > 0.01) and CFrame.fromAxisAngle(axis.Unit, ang or 0) or CFrame.identity
  m:PivotTo(CF(pos) * rot)
  if vis ~= nil then
    local key = vis and 1 or 0
    if m:GetAttribute("Vis") ~= key then
      m:SetAttribute("Vis", key)
      for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = vis and 0 or 1 end end
    end
  end
  return m
end
-- a ball rolling down terrain along +Z from z0 to z1 at x (story times ta..tb, eased in), stopping with a bounce
function H.slopeBall(S, name, t, ta, tb, x, z0, z1, r, opts)
  opts = opts or {}
  local u = clamp((t - ta) / (tb - ta), 0, 1)
  local e = opts.linear and u or (u * u * (3 - 2 * u))
  if opts.accel then e = u * u end
  local z = lerp(z0, z1, e)
  local xx = x + (opts.dx or 0) * e
  local gy = H.terrain(xx, z)
  local bump = 0
  if opts.hop then bump = math.abs(sin(e * 18)) * 0.9 * (1 - e) end
  local pos = V3(xx, gy + r + bump, z)
  local dist = math.abs(z - z0)
  H.ball(S, name, pos, r, V3(1, 0, 0), dist / r)
  return pos, e
end
-- ===== tags (BillboardGui made by IceStage.tag) =====
function H.tag(S, name, pos, show, pop, text)
  local p = S.act(name); if not p then return end
  p.CFrame = CF(pos)
  local bb = p:FindFirstChildOfClass("BillboardGui")
  if bb then
    bb.Enabled = show > 0.01
    local base = p:GetAttribute("W") or 6
    local hgt = p:GetAttribute("Hh") or 1.6
    local s = show * (1 + 0.35 * (pop or 0))
    bb.Size = UDim2.fromScale(hgt * s, base * s)
    if text then local tl = bb:FindFirstChildWhichIsA("TextLabel", true); if tl and tl.Text ~= text then tl.Text = text end end
  end
end
-- ===== people =====
function H.place(m, pos, yaw)
  if not m then return end
  local hip = m:GetAttribute("Hip") or 3
  m:PivotTo(CF(pos + V3(0, hip, 0)) * CFrame.Angles(0, yaw or 0, 0))
end
function H.heroOn(S, h, head, yawOff, lift)
  local hip = h:GetAttribute("Hip") or 3
  local look = head.LookVector; local flat = V3(look.X, 0, look.Z); if flat.Magnitude < 0.05 then flat = V3(0, 0, -1) end
  local p = K.crown(head).Position + V3(0, lift or 0, 0)
  local cf = CFrame.lookAt(p, p + flat.Unit) * CFrame.Angles(0, yawOff or 0, 0) + V3(0, hip, 0)
  h:PivotTo(cf)
  return cf
end
-- ===== torches =====
function H.torch(S, m, on)
  if not m then return end
  local key = on and 1 or 0
  if m:GetAttribute("TorchOn") == key then return end
  m:SetAttribute("TorchOn", key)
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("ParticleEmitter") and d:GetAttribute("Fire") then d.Enabled = on
    elseif d:IsA("PointLight") and d:GetAttribute("Fire") then d.Enabled = on end
  end
  if not on then
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("ParticleEmitter") and d.Name == "PuffPE" then d:Emit(14) end end
  end
end
-- ===== TOWN dragon (KingdomMarket, x 5000) =====
H.HERO_T = V3(5000, 0, -12)
H.PRINCE_T = V3(4986, 0, -15)
H.WOLF_T = V3(4981, 0, -23)
local STAND = {V3(5020, 3, -70), V3(5012, 4, -58), V3(4994, 5, -48), V3(4990, 8, -36), V3(5004, 18, -40), V3(5006, 40, -44), V3(5000, 62, -46), V3(5000, 80, -40)}
local KNEEL = {V3(5030, 6, -130), V3(5026, 8, -118), V3(5018, 14, -100), V3(5000, 24, -84), V3(4996, 24, -68), V3(5000, 15, -56), V3(5000, 9, -48), V3(5000, 5.2, -40)}
local HILL = {V3(5030, 6, -130), V3(5026, 10, -118), V3(5016, 20, -100), V3(5002, 26, -84), V3(4998, 22, -70), V3(5000, 15, -60), V3(5000, 8.5, -50), V3(5000, 3.6, -40)}
local LIFT = {V3(5030, 6, -130), V3(5020, 10, -116), V3(4998, 18, -96), V3(4985, 30, -82), V3(4979, 46, -70), V3(4977, 62, -62), V3(4977, 76, -58), V3(4978, 86, -54)}
local GLOBE = {V3(5030, 6, -130), V3(5020, 14, -110), V3(5004, 34, -90), V3(4998, 60, -72), V3(4999, 84, -56), V3(5000, 100, -40), V3(5000, 110, -26), V3(5000, 116, -12)}
H.STAND, H.KNEEL, H.HILL, H.LIFT = STAND, KNEEL, HILL, LIFT
local function dirTo(a, b) return (b - a).Unit end
local HEROLOOK = V3(5000, 4, -12)
local SOLD = V3(5022, 4, -18)
local PRN = V3(4986, 4, -15)
-- rise: control points scaled up from the snowball spot (5000, 0, -34)
local BASE = V3(5000, 0, -40)
local function riseCtrl(f)
  local o = {}
  for i, p in ipairs(STAND) do
    local d = p - BASE
    o[i] = BASE + V3(d.X, d.Y * f, d.Z) + V3(0, (1 - f) * -4, 0)
  end
  return o
end
-- returns ctrl, opts, form (0..1) for story time t
function H.townPose(t)
  if t < 19.9 then return riseCtrl(0.05), {headDir = V3(0, 1, 0), dorsal = V3(0, 0, 1)}, 0 end
  if t < 22.3 then
    local x = clamp((t - 19.9) / 2.2, 0, 1)
    local e = 1 - (1 - x) ^ 2
    local c = riseCtrl(lerp(0.08, 1, e))
    local hd = Vector3.yAxis:Lerp(dirTo(STAND[8], HEROLOOK + V3(0, 30, 0)), sm(0.6, 1, x)).Unit
    return c, {headDir = hd, dorsal = V3(0, 0.3, 1).Unit, jaw = 0.1}, clamp(x * 1.15, 0, 1)
  end
  local roar = sm(22.62, 22.85, t) * (1 - sm(23.6, 24.1, t))
  if t < 33.71 then
    local c = {}
    for i, p in ipairs(STAND) do c[i] = p + V3(1.6 * sin(t * 1.1 + i * 0.4) * (i / 8), 1.2 * sin(t * 1.3) * (i / 8), 0) end
    local hd = dirTo(c[8], HEROLOOK + V3(0, 12, 0))
    if t > 31.3 then hd = hd:Lerp(dirTo(c[8], SOLD), sm(31.6, 32.6, t)).Unit end
    return c, {headDir = hd, dorsal = V3(0, 0.3, 1).Unit, jaw = 0.08 + 0.9 * roar}, 1
  end
  if t < 37.4 then
    local x = sm(33.71, 35.2, t)
    local c0 = {} for i, p in ipairs(STAND) do c0[i] = p + V3(1.6 * sin(33.71 * 1.1 + i * 0.4) * (i / 8), 1.2 * sin(33.71 * 1.3) * (i / 8), 0) end
    local c = mix(c0, KNEEL, x)
    local hd = dirTo(c0[8], SOLD):Lerp(V3(0, -0.1, 1).Unit, x).Unit
    local bow = sm(35.75, 36.3, t)
    c[8] = c[8] + V3(0, -0.8 * bow, 0); c[7] = c[7] + V3(0, -1.6 * bow, 0)
    return c, {headDir = (hd + V3(0, -0.12 * bow, 0)).Unit, dorsal = V3(0, 1, 0.3).Unit, jaw = 0.04}, 1
  end
  if t < 39.95 then -- breath toward the soldiers
    local x = sm(37.4, 37.85, t) * (1 - sm(39.3, 39.9, t))
    local c = mix(KNEEL, KNEEL, 0)
    c[8] = c[8] + V3(2 * x, 3 * x, 0)
    local hd = V3(0, -0.1, 1).Unit:Lerp(dirTo(c[8], SOLD + V3(0, -2, 0)), x).Unit
    return c, {headDir = hd, dorsal = V3(0, 1, 0), jaw = 0.04 + 0.5 * x * sm(37.75, 37.95, t)}, 1, {breath = x * sm(37.8, 37.95, t) * (1 - sm(39.2, 39.5, t))}
  end
  if t < 45.4 then
    local c = mix(KNEEL, KNEEL, 0)
    local br = 0.4 * sin(t * 1.6)
    c[8] = c[8] + V3(0, br, 0)
    return c, {headDir = V3(0, -0.1, 1).Unit, dorsal = V3(0, 1, 0), jaw = 0.03}, 1
  end
  if t < 48.6 then -- sneeze at the prince
    local x = sm(45.4, 45.9, t) * (1 - sm(47.6, 48.5, t))
    local c = mix(KNEEL, KNEEL, 0)
    local wind = sm(45.9, 46.33, t) * (1 - sm(46.33, 46.45, t))
    local jerk = sm(46.33, 46.45, t) * (1 - sm(46.5, 47.0, t))
    c[8] = c[8] + V3(-4 * x, 2.5 * x + 2.5 * wind - 1.2 * jerk, 2 * jerk)
    local hd = V3(0, -0.1, 1).Unit:Lerp(dirTo(c[8], PRN), x).Unit
    hd = (hd + V3(0, 0.35 * wind - 0.3 * jerk, 0)).Unit
    return c, {headDir = hd, dorsal = V3(0, 1, 0), jaw = 0.02 + 0.25 * wind}, 1, {sneeze = jerk, flare = wind}
  end
  if t < 50.4 then
    return mix(KNEEL, KNEEL, 0), {headDir = V3(0, -0.1, 1).Unit, dorsal = V3(0, 1, 0), jaw = 0.03}, 1
  end
  if t < 53.3 then -- neck comes down like a sledding hill
    local x = sm(50.5, 51.9, t)
    local c = mix(KNEEL, HILL, x)
    return c, {headDir = V3(0, -0.22 * x - 0.1 * (1 - x), 1).Unit, dorsal = V3(0, 1, 0), jaw = 0}, 1
  end
  if t < 56.25 then
    local x = sm(53.6, 55.9, t)
    local c = mix(HILL, LIFT, x)
    local hd = V3(0, -0.22, 1).Unit:Lerp(V3(0.3, -0.05, 0.95).Unit, x).Unit
    return c, {headDir = hd, dorsal = V3(0.1, 0.6, 0.8).Unit, jaw = 0}, 1
  end
  local x = sm(56.25, 57.4, t)
  local c = mix(LIFT, GLOBE, x)
  return c, {headDir = V3(0.3, -0.05, 0.95).Unit:Lerp(V3(0, -0.35, 0.94).Unit, x).Unit, dorsal = V3(0, 0.6, 0.8).Unit, jaw = 0}, 1
end
function H.town(S, t, m)
  m = m or S.act("IceDragon"); if not m then return end
  local c, o, f, fx = H.townPose(t)
  K.form(m, f)
  local head = K.pose(m, c, o)
  S._head = head; S._fx = fx or {}
  return head, f, S._fx
end
-- ===== CASTLE dragon (CastleGate, x 7000) =====
-- approach from the south over the moat; head at the gate; then up onto the gatehouse terrace (floor y 56)
H.TER = 56.2
local GATE_A = {V3(7000, 4, 190), V3(7000, 6, 160), V3(7000, 10, 130), V3(7000, 18, 100), V3(7000, 30, 76), V3(7000, 42, 56), V3(7000, 46, 40), V3(7000, 44, 26)}
local STEP = {V3(7000, 4, 140), V3(7000, 8, 112), V3(7000, 14, 86), V3(7000, 22, 62), V3(7000, 24, 40), V3(7000, 22, 22), V3(7000, 18, 8), V3(7000, 15, -2)}
local GATEH = {V3(7000, 6, 120), V3(7000, 9, 96), V3(7000, 14, 72), V3(7000, 18, 50), V3(7000, 18, 30), V3(7000, 15, 16), V3(7000, 13, 6), V3(7000, 12, -6)}
local REST = {V3(7000, 6, 110), V3(7000, 12, 88), V3(7000, 22, 64), V3(7000, 36, 44), V3(7000, 50, 28), V3(7000, 60, 14), V3(7000, 63, 4), V3(7000, 62.5, -6)}
H.GATE_A, H.STEP, H.GATEH, H.REST = GATE_A, STEP, GATEH, REST
H.HERO_TER = V3(7000, 56.2, -27)
H.QUEEN_TER = V3(7000, 56.2, -42)
function H.gatePose(t)
  if t < 63.6 then
    local c = {} for i, p in ipairs(GATE_A) do c[i] = p + V3(1.4 * sin(t * 1.2 + i * 0.5) * (i / 8), 0.8 * sin(t * 1.4) * (i / 8), 0) end
    return c, {headDir = V3(0, -0.25, -1).Unit, dorsal = V3(0, 1, -0.2).Unit, jaw = 0.04}
  end
  if t < 65.9 then
    local x = sm(63.7, 65.3, t)
    local c = mix(GATE_A, STEP, x)
    local arc = sin(x * math.pi) * 10
    for i = 5, 8 do c[i] = c[i] + V3(0, arc * (i - 4) / 4, 0) end
    return c, {headDir = V3(0, -0.25, -1).Unit:Lerp(V3(0, -0.12, -1).Unit, x).Unit, dorsal = V3(0, 1, -0.2).Unit, jaw = 0.04}, {step = x}
  end
  if t < 69.3 then
    local x = sm(65.9, 66.6, t)
    local c = mix(STEP, GATEH, x)
    local inh = sm(66.2, 66.6, t) * (1 - sm(66.62, 66.75, t))
    local blow = sm(66.62, 66.75, t) * (1 - sm(67.9, 68.4, t))
    c[8] = c[8] + V3(0, 1.5 * inh, 2.0 * inh - 1.5 * blow)
    return c, {headDir = V3(0, -0.12, -1).Unit, dorsal = V3(0, 1, 0), jaw = 0.1 * inh + 0.85 * blow}, {breath = blow}
  end
  local c = {} for i, p in ipairs(REST) do c[i] = p + V3(0.8 * sin(t * 0.9 + i * 0.5) * (i / 8), 0.4 * sin(t * 1.2) * (i / 8), 0) end
  return c, {headDir = V3(0, -0.08, -1).Unit, dorsal = V3(0, 1, 0), jaw = 0.03}
end
function H.gate(S, t, m, override)
  m = m or S.act("IceDragon"); if not m then return end
  local c, o, fx
  if override then c, o, fx = override(t) else c, o, fx = H.gatePose(t) end
  K.form(m, 1)
  local head = K.pose(m, c, o)
  S._head = head; S._fx = fx or {}
  return head, S._fx
end
-- ===== moon =====
H.MOON = V3(7330, 430, -1380)
H.MOON_R = 150
function H.moon(S, t, glowAmt)
  local m = S.act("Moon"); if not m then return end
  local roll = sm(95.0, 96.9, t)
  local u = math.max(0, t - 95.0)
  local pos = H.MOON + V3(-40 * u, -46 * u * u * 0.5 - 20 * u, 80 * u)
  local rot = CFrame.Angles(-u * 0.55, 0, u * 0.12)
  m:PivotTo(CF(pos) * rot)
  return pos
end
return H
