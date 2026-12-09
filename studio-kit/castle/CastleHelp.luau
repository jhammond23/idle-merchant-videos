-- ReplicatedStorage.CastleHelp (Claude, 12-08): shared helpers for "DAY 1: THE LAST CASTLE".
local H = {}
local RS = game:GetService("ReplicatedStorage")
local M = require(RS:WaitForChild("Motion"):Clone())
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function eout(x) x = clamp(x, 0, 1); return 1 - (1 - x) ^ 2.6 end
local function hash(i, k) local v = sin(i * 12.9898 + k * 78.233) * 43758.5453; return v - math.floor(v) end
H.sm, H.lerp, H.eout, H.hash, H.M = sm, lerp, eout, hash, M
H.CX, H.CZ, H.R, H.WY, H.GY = 20000, 0, 42, 9.0, 2.0
H.BELL_MAX = V3(20002.6, 2.0, 91.7)
H.SIGN = V3(20008.5, 4.4, 94.0)
H.TOWER_DOOR = V3(19977.1, 3.6, -16.85)
H.CRATE = V3(20012.5, 2.0, 13.5)
local WORLD = workspace:WaitForChild("Bank"):WaitForChild("Worlds"):WaitForChild("LastCastle")
H.WORLD = WORLD
function H.polar(a, r, y) return V3(H.CX + sin(rad(a)) * r, y or 0, H.CZ + cos(rad(a)) * r) end
-- the highest solid surface under (x, z), ignoring the staged actors
function H.topAt(x, z, from)
  local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
  local ex = {}; for _, n in ipairs({"Stage", "Preview"}) do local f = workspace:FindFirstChild(n); if f then ex[#ex + 1] = f end end
  rp.FilterDescendantsInstances = ex
  local r = workspace:Raycast(V3(x, from or 60, z), V3(0, -200, 0), rp)
  return r and r.Position.Y or 0
end
-- ===== people =====
function H.place(m, pos, yaw)
  if not m then return end
  local hip = m:GetAttribute("Hip") or 3
  if pos.Y < 0.5 and pos.Y > -8 then pos = pos + V3(0, H.GY, 0) end  -- y<=0 means 'relative to the ground'
  m:PivotTo(CF(pos + V3(0, hip, 0)) * ANG(0, yaw or 0, 0))
end
function H.yaw(from, to) local d = to - from; return math.atan2(-d.X, -d.Z) end
function H.arm(m, raise, elbow, extra)
  if not m then return end
  local spec = {rs = {rad(raise), 0, 0}, re = {rad(elbow or 10), 0, 0}}
  if extra then for k, v in pairs(extra) do spec[k] = v end end
  M.over(m, spec)
end
-- both arms up (rope, cheer), with optional spread
function H.arms(m, rr, lr, elbow, spread)
  if not m then return end
  local s = rad(spread or 0)
  M.over(m, {rs = {rad(rr), 0, -s}, re = {rad(elbow or 10), 0, 0}, ls = {rad(lr), 0, s}, le = {rad(elbow or 10), 0, 0}})
end
function H.humans(S) local l = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end return l end
-- the stockade log nearest angle a, plus its pointed tips (shot 19 topples it; every shot's init stands it back up)
function H.wallLog(a)
  local St = WORLD.Set:FindFirstChild("Stockade"); if not St then return nil end
  local want = H.polar(a, 41.7, 0)
  local best, bd
  for _, p in ipairs(St:GetChildren()) do
    if p.Name == "Log" and p:IsA("BasePart") then
      local q = p:GetAttribute("RestCF"); q = q and q.Position or p.Position
      local d = (V3(q.X, 0, q.Z) - want).Magnitude
      if not bd or d < bd then best, bd = p, d end
    end
  end
  if not best then return nil end
  local bp = (best:GetAttribute("RestCF") or best.CFrame).Position
  local list = {best}
  for _, p in ipairs(St:GetChildren()) do
    if (p.Name == "Tip" or p.Name == "Tip2") and p:IsA("BasePart") then
      local q = (p:GetAttribute("RestCF") or p.CFrame).Position
      if (V3(q.X, 0, q.Z) - V3(bp.X, 0, bp.Z)).Magnitude < 0.3 then list[#list + 1] = p end
    end
  end
  for _, p in ipairs(list) do if not p:GetAttribute("RestCF") then p:SetAttribute("RestCF", p.CFrame) end end
  return list, bp
end
function H.resetWall()
  local St = WORLD.Set:FindFirstChild("Stockade"); if not St then return end
  for _, p in ipairs(St:GetChildren()) do local r = p:GetAttribute("RestCF"); if r then p.CFrame = r end end
end
-- thin the sunset haze for the big world-building wides (the next shot's staging puts the preset back)
function H.clearAir(d)
  local a = game:GetService("Lighting"):FindFirstChildOfClass("Atmosphere")
  if a then a.Density = d or 0.22; a.Haze = 0.6; a.Offset = 0.1 end
end
function H.prepAll(S) H.resetWall(); M.preload(H.humans(S), {"idle", "walk", "run", "point", "cheer", "laugh"}) end
function H.idleAll(S, t, skip)
  for i, m in ipairs(H.humans(S)) do if not (skip and skip[m.Name]) then M.idle(m, t, m:GetAttribute("Ph") or i * 0.77) end end
end
-- every villager V1..Vn: idle or a looped gesture from ts, facing a point
function H.crowd(S, t, mode, ts, lookAt, faceYawTo)
  for i = 1, 60 do
    local m = S.act("V" .. i)
    if not m then break end
    if faceYawTo then local p = m:GetPivot().Position; H.place(m, V3(p.X, p.Y - (m:GetAttribute("Hip") or 3), p.Z), H.yaw(V3(p.X, 0, p.Z), V3(faceYawTo.X, 0, faceYawTo.Z))) end
    if mode and ts and t >= ts - 0.05 then M.gesture(m, t, mode, ts + (i % 5) * 0.06, {loop = true, seed = i})
    else M.idle(m, t, m:GetAttribute("Ph") or i * 0.71) end
    if lookAt then M.lookAt(m, lookAt, 0.7) end
  end
end
-- Max's goofy talking face from the lip-sync (derp0 closed, derp1 buck teeth, derp2 open, derpO round)
function H.talk(S, h, t, rest)
  if not h then return end
  local j, r, _, on = M.lipAt("Max", t)
  local f = rest or "derp0"
  if on then if r > 0.35 then f = "derpO" elseif j > 0.5 then f = "derp2" elseif j > 0.14 then f = "derp1" else f = "derp0" end end
  S.hface(h, f)
end
function H.lookCam(m, cam, amt) if m and cam then M.lookAt(m, cam, amt or 0.6) end end
-- Max's bucket: 0 = sits crooked on his head, 1 = slipped down over his eyes
function H.helmet(m, slip)
  local h = m and m:FindFirstChild("Helmet"); local w = h and h:FindFirstChild("HelmetWeld")
  local s = slip or 0
  if w then w.C0 = CF(0, lerp(0.40, -0.10, s), 0) * ANG(rad(lerp(5, -10, s)), 0, rad(lerp(6, 2, s))) end
end
-- ===== Pebble =====
local HIDE_AT = V3(0, 1.02, 0.45)
function H.pebble(S, cf, o)
  local p = S.act("Pebble"); if not p then return end
  o = o or {}
  if not p:GetAttribute("Cached") then
    for _, d in ipairs(p:GetDescendants()) do if d:IsA("Weld") then d:SetAttribute("C0", d.C0) end end
    for _, d in ipairs(p:GetDescendants()) do if d:IsA("BasePart") then d:SetAttribute("T0", d.Transparency) end end
    p:SetAttribute("Cached", true)
  end
  p:PivotTo(cf)
  local hide = o.hide or 0; local bob = o.munch or 0; local shake = o.shake or 0; local tilt = o.tilt or 0
  for _, d in ipairs(p:GetDescendants()) do
    if d:IsA("Weld") then
      local c0 = d:GetAttribute("C0"); local n = d.Name; local part = d.Part1
      if n:find("^Shell") or n:find("^Ring") then
        d.C0 = CF(shake * sin(os.clock() * 70) * 0.04, 0, 0) * c0
        part.Transparency = 0
      else
        local pos = c0.Position:Lerp(HIDE_AT, hide)
        if n:find("^Head") or n:find("^Neck") or n:find("^Mouth") or n:find("^Cheek") then pos += V3(0, bob * 0.12 * sin(os.clock() * 22), 0) end
        local rot = c0 - c0.Position
        if n:find("Stalk") or n:find("Eye") or n:find("Pupil") or n:find("Glint") then
          -- eyestalks swing about the head
          local head = V3(0, 1.23, -1.33)
          local rel = c0.Position - head
          local r = CFrame.fromAxisAngle(V3(0, 1, 0), o.look or 0) * CFrame.fromAxisAngle(V3(1, 0, 0), tilt)
          pos = (head + r:VectorToWorldSpace(rel)):Lerp(HIDE_AT, hide); rot = r * rot
        end
        d.C0 = CF(pos) * rot
        part.Transparency = hide > 0.75 and 1 or (part:GetAttribute("T0") or 0)
      end
    end
  end
end
-- Pebble standing on a ground point (the bottom of the shell/foot touches it), facing yaw
function H.pebbleAt(S, ground, yaw, o)
  local p = S.act("Pebble"); if not p then return end
  if not p:GetAttribute("Foot") then
    p:PivotTo(CF(0, 0, 0)); local cf, sz = p:GetBoundingBox(); p:SetAttribute("Foot", -(cf.Y - sz.Y / 2))
  end
  if ground.Y < 0.5 and ground.Y > -8 then ground = ground + V3(0, H.GY, 0) end
  H.pebble(S, CF(ground + V3(0, p:GetAttribute("Foot"), 0)) * ANG(0, yaw or 0, 0), o)
end
function H.signTop(x) return (H.board().CFrame * CF(x or -2.0, 1.2, 0)).Position end
-- ===== graveyard =====
function H.hands(S, t, rise, ripple, origin)
  local f = S.act("Hands"); if not f then return end
  origin = origin or V3(20001, 2, 92)
  for i, m in ipairs(f:GetChildren()) do
    local rest = m:GetAttribute("Rest")
    if rest then
      local d = (V3(rest.X, 0, rest.Z) - origin).Magnitude
      local k = rise
      if ripple then k = clamp((rise * 30 - d) / 4, 0, 1) end
      k = eout(k)
      local wig = 0.08 * sin(t * 6 + i)
      m:PivotTo(rest * CF(0, -2.7 * (1 - k), 0) * ANG(wig * k, 0, wig * k * 0.7))
    end
  end
end
function H.bell(swing)   -- swing in radians about the beam
  local b = WORLD.Set.Graveyard.BellFrame.Bell
  local rest = b:GetAttribute("Rest"); if rest then b:PivotTo(rest * ANG(swing, 0, 0)) end
end
function H.leaf(S, k, t)   -- 0 on the sign, 1 blown away
  local l = S.act("Leaf"); if not l then return end
  local rest = l:GetAttribute("Rest"); if not rest then return end
  local e = eout(k)
  -- blow off the board face: toward the viewer's left (board +X), up, and out from the face (board -Z)
  local B = H.board().CFrame
  local move = B:VectorToWorldSpace(V3(e * 7, e * 3.5 + sin(t * 9) * 0.3 * e, -e * 2.5))
  l:PivotTo(CF(rest.Position + move) * (rest - rest.Position) * ANG(e * 2.2, e * 4, e * 1.5))
end
function H.board() return WORLD.Set.Graveyard.Sign.Board end
-- camera spot in front of the sign: d studs out along its face normal, r studs to the viewer's right
function H.signCam(d, r, up)
  local B = H.board().CFrame
  return B.Position + B.LookVector * d + B.RightVector * -(r or 0) + V3(0, up or 0.3, 0)
end
-- ===== castle =====
function H.gate(open)   -- 0 shut, 1 wide open (doors swing in)
  local g = WORLD.Set.Gate
  for _, n in ipairs({"GateL", "GateR"}) do
    local d = g[n]; local rest = d:GetAttribute("Rest")
    if rest then d:PivotTo(rest * ANG(0, rad((n == "GateL" and 1 or -1) * 88 * open), 0)) end
  end
end
function H.towerDoor(push)
  local d = WORLD.Set.OldTower.TowerDoor; local rest = d:GetAttribute("Rest")
  if rest then d:PivotTo(rest * CF(0, 0, 0.35 * push) * ANG(rad(-3 * push), 0, rad(1.5 * push))) end
end
function H.loaves(n)
  local D = WORLD.Dressing
  for i = 1, 5 do
    local l = D:FindFirstChild("Loaf" .. i)
    if l then local tr = i <= n and 0 or 1; l.Transparency = tr; for _, c in ipairs(l:GetChildren()) do if c:IsA("BasePart") then c.Transparency = tr end end end
  end
end
-- move a loaf (and its crust score marks) to cf
function H.setLoaf(l, cf)
  for _, c in ipairs(l:GetChildren()) do
    if c:IsA("BasePart") then
      if not c:GetAttribute("Off") then c:SetAttribute("Off", l.CFrame:ToObjectSpace(c.CFrame)) end
      c.CFrame = cf * c:GetAttribute("Off")
    end
  end
  l.CFrame = cf
end
function H.flash(S, name, t, ta, pos, size, dur)
  local p = S.act(name); if not p then return end
  local u = (t - ta) / (dur or 0.3)
  if u < 0 or u > 1 then p.Transparency = 1; p.CFrame = CF(0, -300, 0); return end
  local s = (size or 4) * (0.3 + 0.7 * eout(u))
  p.Size = V3(s, s, s); p.CFrame = CF(pos); p.Transparency = clamp(0.2 + 0.8 * u, 0, 1)
end
function H.burst(S, name, pos, n)
  local p = S.act(name); if not p then return end
  p.CFrame = CF(pos); for _, d in ipairs(p:GetChildren()) do if d:IsA("ParticleEmitter") then d:Emit(n or 40) end end
end
function H.warmFog(S)
  local f = S.act("Fog"); if not f then return end
  for _, d in ipairs(f:GetChildren()) do if d:IsA("ParticleEmitter") and not d:GetAttribute("Done") then d:Emit(40); d:SetAttribute("Done", true) end end
end
return H
