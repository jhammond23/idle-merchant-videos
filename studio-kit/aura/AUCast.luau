-- ReplicatedStorage.AUCast (Claude, 12-12): the cast of "MY AURA BROKE THE STONE" (house Cast clones, dressed, posed with Motor6D transforms;
-- FK in Edit for stills). The stable boy (hero), the prince (kid-sized), the king, the baker's son, the blacksmith's daughter, the small girl,
-- four guards, the old aura-reader, the townsfolk, and their props (hay stalk, spears, shields, the loaf, the big book).
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("AUCommon"):Clone())
local CA = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local part, ball = K.part, K.ball
local CYLT = Enum.PartType.Cylinder
local GOLD = C(236, 190, 72)

local function src(name) return (SS:FindFirstChild("Cast") and SS.Cast:FindFirstChild(name)) or workspace.Bank.Cast:FindFirstChild(name) end
function CA.cast(name, as, pos, face, par, o)
  o = o or {}
  local m = src(name):Clone(); m.Name = as or name
  if o.scale and o.scale ~= 1 then m:ScaleTo(m:GetScale() * o.scale) end
  if o.height then local cf, sz = m:GetBoundingBox(); m:ScaleTo(m:GetScale() * o.height / sz.Y) end
  local hum = m:FindFirstChildOfClass("Humanoid"); local hrp = m:FindFirstChild("HumanoidRootPart")
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = (d == hrp); d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end end
  local hip = hum.HipHeight + hrp.Size.Y / 2
  m:SetAttribute("Hip", hip)
  local d = V3(face.X - pos.X, 0, face.Z - pos.Z); if d.Magnitude < 0.01 then d = V3(0, 0, -1) end
  local p0 = pos + V3(0, hip, 0)
  m:PivotTo(CFrame.lookAt(p0, p0 + d))
  local a = hum:FindFirstChildOfClass("Animator"); if a then a:Destroy() end
  hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
  m.Parent = par
  return m
end
function CA.place(m, pos, face, tilt)
  local hip = m:GetAttribute("Hip") or 3
  local d = V3(face.X - pos.X, 0, face.Z - pos.Z); if d.Magnitude < 0.01 then d = V3(0, 0, -1) end
  local p0 = pos + V3(0, hip, 0)
  m:PivotTo(CFrame.lookAt(p0, p0 + d) * (tilt or CF()))
end
local function weld(m, limbName, p, off)
  local limb = m:FindFirstChild(limbName, true); if not limb then p:Destroy(); return nil end
  p.CFrame = limb.CFrame * off
  p.Anchored = false; p.Massless = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
  local w = Instance.new("WeldConstraint"); w.Part0 = limb; w.Part1 = p; w.Parent = p; p.Parent = m
  return p
end
CA.weld = weld
local function ell(par, name, size, col, mat)
  local p = part(par, name, size, CF(), col, mat)
  local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = p
  return p
end
CA.ell = ell
local function sz(m, n) local p = m:FindFirstChild(n); return p and p.Size or V3(2, 2, 1) end

-- ===== poses (Play: Motor6D.Transform; Edit: FK from the root) =====
local J = {neck = "Neck", waist = "Waist", ls = "LeftShoulder", rs = "RightShoulder", le = "LeftElbow", re = "RightElbow", lh = "LeftHip", rh = "RightHip", lk = "LeftKnee", rk = "RightKnee", lw = "LeftWrist", rw = "RightWrist", la = "LeftAnkle", ra = "RightAnkle"}
CA.J = J
local RunSvc = game:GetService("RunService")
function CA.pose(m, spec)
  local rots = {}
  for k, v in pairs(spec) do rots[J[k] or k] = ANG(v[1] or 0, v[2] or 0, v[3] or 0) end
  if RunSvc:IsRunning() then
    for _, d in ipairs(m:GetDescendants()) do
      if (d:IsA("AnimationConstraint") or d:IsA("Motor6D")) then d.Transform = rots[d.Name] or CF() end
    end
    return
  end
  local list = {}
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
      list[#list + 1] = {j = d, p0 = d.Attachment0.Parent, p1 = d.Attachment1.Parent, J0 = d.Attachment0.CFrame}
    elseif d:IsA("Motor6D") and d.Part0 and d.Part1 then
      list[#list + 1] = {j = d, p0 = d.Part0, p1 = d.Part1, J0 = d.C0}
    end
  end
  for _, e in ipairs(list) do
    local rest = e.j:GetAttribute("RestRel")
    if not rest then rest = e.p0.CFrame:ToObjectSpace(e.p1.CFrame); e.j:SetAttribute("RestRel", rest) end
    e.rest = rest
    e.j.Enabled = false
  end
  local root = m:FindFirstChild("HumanoidRootPart")
  local newCF = {[root] = root.CFrame}
  local order = {}
  local progress = true
  while progress do
    progress = false
    for _, e in ipairs(list) do
      if newCF[e.p0] and not newCF[e.p1] then
        local r = rots[e.j.Name] or CF()
        newCF[e.p1] = newCF[e.p0] * e.J0 * r * e.J0:Inverse() * e.rest
        order[#order + 1] = e.p1; progress = true
      end
    end
  end
  for _, p in ipairs(order) do p.CFrame = newCF[p] end
end
CA.POSES = {
  stand = {neck = {0, 0, 0}, rs = {0.05, 0, 0.1}, ls = {0.05, 0, -0.1}},
  laugh = {neck = {0.35, 0, 0}, waist = {0.18, 0, 0}, rs = {1.4, 0, 0.2}, re = {0.3, 0, 0}, ls = {0.35, 0, -0.5}, le = {1.4, 0, 0}},
  laugh2 = {neck = {0.45, 0.2, 0.1}, waist = {0.25, 0.1, 0}, rs = {0.3, 0, 0.6}, re = {1.6, 0, 0}, ls = {0.3, 0, -0.6}, le = {1.6, 0, 0}},
  laughBend = {neck = {0.1, 0, 0}, waist = {-0.35, 0, 0}, rs = {0.6, 0, 0.3}, re = {1.2, 0, 0}, ls = {0.6, 0, -0.3}, le = {1.2, 0, 0}},
  point = {neck = {0.1, 0, 0}, rs = {1.55, 0, 0.05}, re = {0.05, 0, 0}, ls = {0.1, 0, -0.1}},
  pointup = {neck = {0.35, 0, 0}, waist = {0.12, 0, 0}, rs = {2.6, 0, 0.1}, re = {0.1, 0, 0}, ls = {0.5, 0, -0.5}, le = {1.4, 0, 0}, lh = {0.25, 0, 0}, rh = {-0.15, 0, 0}},
  cheer = {neck = {0.2, 0, 0}, rs = {2.9, 0, 0.3}, ls = {2.9, 0, -0.3}, re = {0.2, 0, 0}, le = {0.2, 0, 0}},
  gasp = {neck = {0.15, 0, 0}, waist = {-0.1, 0, 0}, rs = {1.0, 0, 0.5}, re = {1.9, 0, 0}, ls = {1.0, 0, -0.5}, le = {1.9, 0, 0}},
  lookup = {neck = {0.55, 0, 0}, waist = {0.1, 0, 0}, rs = {0.2, 0, 0.2}, ls = {0.2, 0, -0.2}},
  walk = {rh = {0.55, 0, 0.05}, lh = {-0.5, 0, -0.05}, rk = {-0.2, 0, 0}, lk = {-0.55, 0, 0}, ls = {0.45, 0, -0.08}, rs = {-0.45, 0, 0.08}, le = {0.3, 0, 0}, re = {0.3, 0, 0}},
  run = {waist = {-0.2, 0, 0}, rh = {1.0, 0, 0.05}, lh = {-0.8, 0, -0.05}, rk = {-0.5, 0, 0}, lk = {-1.3, 0, 0}, ls = {1.0, 0, -0.1}, rs = {-0.9, 0, 0.1}, le = {1.2, 0, 0}, re = {1.2, 0, 0}},
  juggle = {neck = {0.45, 0, 0}, rs = {1.3, 0, 0.25}, re = {0.9, 0, 0}, ls = {1.5, 0, -0.25}, le = {0.7, 0, 0}},
  eat = {neck = {-0.05, 0, 0}, rs = {0.9, 0, 0.4}, re = {2.1, 0, 0}, ls = {0.2, 0, -0.1}},
  wave = {neck = {0.05, 0.2, 0}, rs = {2.7, 0, 0.5}, re = {0.6, 0, 0}, ls = {0.1, 0, -0.1}},
  clap = {neck = {0.1, 0, 0}, rs = {1.2, 0, -0.5}, re = {1.2, 0, 0}, ls = {1.2, 0, 0.5}, le = {1.2, 0, 0}},
  arms = {neck = {0.05, 0, 0}, rs = {0.6, 0, 1.0}, re = {1.7, 0, 0}, ls = {0.6, 0, -1.0}, le = {1.7, 0, 0}},
  frozen = {neck = {0.4, 0, 0}, waist = {0.2, 0, 0}, rs = {0.5, 0, 0.4}, re = {1.6, 0, 0}, ls = {0.5, 0, -0.4}, le = {1.6, 0, 0}},
  -- the kid
  sweep = {neck = {-0.35, 0, 0}, waist = {-0.3, 0.2, 0}, rs = {0.8, 0, -0.35}, re = {0.6, 0, 0}, ls = {0.9, 0, 0.45}, le = {0.5, 0, 0}, rh = {0.15, 0, 0.05}, lh = {-0.2, 0, -0.05}},
  drip = {neck = {-0.25, 0, 0}, waist = {0.05, 0, 0}, rs = {0.15, 0, 0.18}, ls = {0.15, 0, -0.18}, re = {0.2, 0, 0}, le = {0.2, 0, 0}},
  climbStep = {neck = {0.3, 0, 0}, waist = {-0.2, 0, 0}, rh = {1.1, 0, 0.05}, rk = {-1.0, 0, 0}, lh = {-0.2, 0, -0.05}, lk = {-0.3, 0, 0}, rs = {0.9, 0, 0.3}, ls = {-0.3, 0, -0.3}, le = {0.4, 0, 0}, re = {0.4, 0, 0}},
  leanKey = {neck = {0.2, 0, 0}, waist = {-0.25, 0, 0}, rs = {1.6, 0, 0.1}, re = {0.3, 0, 0}, ls = {0.4, 0, -0.3}, le = {0.6, 0, 0}},
  yank = {neck = {0.15, 0, 0}, waist = {0.35, 0, 0}, rs = {1.7, 0, 0.15}, ls = {1.7, 0, -0.15}, re = {0.2, 0, 0}, le = {0.2, 0, 0}, rh = {1.3, 0, 0.1}, rk = {-1.1, 0, 0}, lh = {-0.25, 0, -0.05}, lk = {-0.2, 0, 0}},
  keyUp = {neck = {0.18, 0, 0}, rs = {2.95, 0, 0.18}, re = {0.15, 0, 0}, ls = {0.25, 0, -0.35}, le = {0.5, 0, 0}, rh = {0.05, 0, 0.12}, lh = {-0.05, 0, -0.12}},
  tipBucket = {neck = {0.25, 0, 0}, waist = {0.05, 0, 0}, rs = {2.2, 0, -0.2}, ls = {2.2, 0, 0.2}, re = {0.5, 0, 0}, le = {0.5, 0, 0}},
  weighBag = {neck = {0.05, 0, 0}, rs = {1.2, 0, 0.25}, re = {1.3, 0, 0}, ls = {0.1, 0, -0.2}},
  bagShoulder = {neck = {0.08, 0, 0}, rs = {2.2, 0, -0.3}, re = {2.4, 0, 0}, ls = {0.5, 0, -0.25}, le = {0.6, 0, 0}, rh = {0.05, 0, 0.15}, lh = {-0.05, 0, -0.15}},
  leanIn = {neck = {0.05, 0, 0}, waist = {-0.3, 0, 0}, rs = {0.2, 0, 0.2}, ls = {0.2, 0, -0.2}, re = {0.3, 0, 0}, le = {0.3, 0, 0}},
  lookDown = {neck = {-0.6, 0, 0}, waist = {-0.15, 0, 0}, rs = {0.5, 0, 0.6}, re = {0.4, 0, 0}, ls = {0.5, 0, -0.6}, le = {0.4, 0, 0}},
  -- the prince
  shout = {waist = {-0.25, 0, 0}, neck = {0.5, 0, 0}, rs = {2.6, 0, 0.35}, re = {0.3, 0, 0}, ls = {0.4, 0, -0.5}, le = {1.6, 0, 0}},
  stomp = {waist = {0.1, 0, 0}, neck = {0.1, 0, 0}, rh = {0.8, 0, 0.05}, rk = {-0.9, 0, 0}, ls = {0.3, 0, -0.6}, le = {1.8, 0, 0}, rs = {0.3, 0, 0.6}, re = {1.8, 0, 0}},
  dump = {neck = {-0.15, 0, 0}, waist = {0.15, 0, 0}, rs = {2.4, 0, -0.25}, ls = {2.4, 0, 0.25}, re = {0.3, 0, 0}, le = {0.3, 0, 0}},
  throwUp = {neck = {0.25, 0, 0}, waist = {-0.1, 0, 0}, rs = {2.95, 0, -0.15}, ls = {2.95, 0, 0.15}, re = {0.1, 0, 0}, le = {0.1, 0, 0}, rh = {0.15, 0, 0.05}},
  -- the king
  slurp = {neck = {-0.25, 0, 0}, waist = {-0.3, 0, 0}, rs = {1.3, 0, 0.1}, re = {1.5, 0, 0}, ls = {0.8, 0, -0.3}, le = {1.0, 0, 0}},
  bagUp = {neck = {0.15, 0, 0}, rs = {2.5, 0, 0.2}, re = {0.3, 0, 0}, ls = {0.4, 0, -0.3}, le = {0.6, 0, 0}},
  sitHand = {neck = {-0.2, 0, 0}, waist = {-0.25, 0, 0}, rs = {1.25, 0, 0.12}, re = {1.4, 0, 0}, ls = {0.95, 0, -0.18}, le = {0.75, 0, 0}},
  calm = {neck = {0.02, 0.12, 0}, rs = {0.1, 0, 0.12}, ls = {0.1, 0, -0.12}},
  keyTurn = {neck = {0.05, 0, 0}, rs = {0.55, 0, 0.3}, re = {1.1, 0, 0}, ls = {0.15, 0, -0.15}},
  keyRaise = {neck = {0.12, 0, 0}, waist = {0.04, 0, 0}, rs = {1.15, 0, 0.85}, re = {1.75, 0, 0}, ls = {0.15, 0, -0.15}},
  keyDraw = {neck = {-0.1, 0, 0}, rs = {0.9, 0, -0.4}, re = {2.3, 0, 0}, ls = {0.1, 0, -0.1}},
  -- the blacksmith
  swing = {waist = {-0.3, 0.1, 0}, neck = {0.1, 0, 0}, rs = {1.2, 0, 0.1}, ls = {1.2, 0, -0.1}, re = {0.2, 0, 0}, le = {0.2, 0, 0}, rh = {0.3, 0, 0}, lh = {-0.3, 0, 0}},
  windup = {waist = {0.3, 0.2, 0}, neck = {0.2, 0, 0}, rs = {3.0, 0, 0.1}, ls = {3.0, 0, -0.1}, re = {0.4, 0, 0}, le = {0.4, 0, 0}, rh = {0.2, 0, 0}, lh = {-0.25, 0, 0}},
  stunned = {neck = {0.1, 0.1, 0}, waist = {0.1, 0, 0}, rs = {0.6, 0, 0.6}, re = {1.2, 0, 0}, ls = {0.6, 0, -0.6}, le = {1.2, 0, 0}},
}
function CA.face(m, name) local S = require(RS:WaitForChild("ShotCore")); pcall(S.face, m, name) end

-- carry a prop model in a hand: weld every part to the hand at the given hand-local offset
function CA.hold(m, hand, prop, off)
  local h = m:FindFirstChild(hand); if not h then return end
  prop:PivotTo(h.CFrame * off)
  for _, p in ipairs(prop:GetDescendants()) do
    if p:IsA("BasePart") then p.Anchored = false; p.Massless = true; local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p; w.Parent = p end
  end
  prop.Parent = m
  return prop
end

-- ===== costume helpers =====
function CA.noCape(m)
  for _, a in ipairs(m:GetChildren()) do
    if a:IsA("Accessory") then
      local n = a.Name:lower()
      local back = false; pcall(function() back = (a.AccessoryType == Enum.AccessoryType.Back) end)
      if back or n:find("cape") or n:find("cloak") or n:find("coat") then a:Destroy() end
    end
  end
end
function CA.dropAcc(m, pat) for _, a in ipairs(m:GetChildren()) do if a:IsA("Accessory") and a.Name:lower():find(pat) then a:Destroy() end end end
-- swap in another cast member's hair accessory
function CA.hairFrom(m, donor, pat)
  local d = src(donor); if not d then return end
  for _, a in ipairs(d:GetChildren()) do
    if a:IsA("Accessory") and a.Name:lower():find(pat) then
      local c = a:Clone()
      local hum = m:FindFirstChildOfClass("Humanoid")
      local h = c:FindFirstChild("Handle"); local att = h and h:FindFirstChildOfClass("Attachment")
      local head = m:FindFirstChild("Head"); local hatt = head and att and head:FindFirstChild(att.Name)
      if h and att and hatt then
        local sc = m:GetScale() / (d:GetScale())
        if math.abs(sc - 1) > 0.01 then h.Size = h.Size * sc; att.Position = att.Position * sc end
        h.CFrame = hatt.WorldCFrame * att.CFrame:Inverse()
        h.Anchored = false; h.CanCollide = false; h.CanQuery = false; h.CanTouch = false; h.Massless = true
        local w = Instance.new("WeldConstraint"); w.Part0 = head; w.Part1 = h; w.Parent = h
        c.Parent = m
        return c
      end
    end
  end
end
local PATCH = {C(150, 70, 60), C(90, 120, 150), C(170, 140, 90), C(110, 130, 80), C(200, 180, 140), C(180, 110, 70)}

local function shellMaker(F)
  local base = CF(0, 600, 0)
  return function(name, limb, frontZ, w, h, yc, R, t, col, mat, back)
    -- frontZ: torso-local z of the apex (outer surface, negative = in front); yc: torso-local y of the piece centre
    local zc = frontZ + R
    local o = K.part(workspace, "o", V3(h, 2 * R, 2 * R), base * CF(0, yc, zc) * ANG(0, 0, rad(90)), col, mat, Enum.PartType.Cylinder)
    local i = K.part(workspace, "i", V3(h + 1, 2 * (R - t), 2 * (R - t)), base * CF(0, yc, zc) * ANG(0, 0, rad(90)), col, mat, Enum.PartType.Cylinder)
    local bx = K.part(workspace, "b", V3(w, h, 0.6), base * CF(0, yc, frontZ + 0.3 - 0.02), col, mat)
    local ok, sh = pcall(function() return o:SubtractAsync({i}) end)
    local res
    if ok and sh then sh.Parent = workspace; local ok2, r2 = pcall(function() return sh:IntersectAsync({bx}) end); if ok2 then res = r2 end; sh:Destroy() end
    o:Destroy(); i:Destroy(); bx:Destroy()
    if not res then return nil end
    res.Name = name; res.UsePartColor = true; res.Color = col; res.Material = mat; res.Anchored = true; res.CanCollide = false; res.CanQuery = false; res.CanTouch = false; res.CastShadow = true
    local off = base:ToObjectSpace(res.CFrame)
    if back then off = ANG(0, math.pi, 0) * off end          -- the same shell turned round onto the back
    res:SetAttribute("Limb", limb); res:SetAttribute("Off", off)
    res.Parent = F
    return res
  end
end
-- weld stored cloth pieces (a ServerStorage folder) onto a character; returns true if used
local function clothFrom(m, folder)
  local ok, SSv = pcall(function() return game:GetService("ServerStorage") end)
  local F = ok and SSv and SSv:FindFirstChild(folder); if not F then return false end
  for _, pc in ipairs(F:GetChildren()) do
    local c = pc:Clone()
    if not weld(m, pc:GetAttribute("Limb"), c, pc:GetAttribute("Off")) then return false end
  end
  return true
end
-- ===== townsfolk =====
CA.TOWN = {"Farmer", "Grandma", "Bard", "Baker", "Merchant", "TownKidNell", "TownKidBea", "TownKidPip", "Mira", "Farmer", "Merchant", "Grandma", "Herald", "Brick", "OldSage", "Baker", "TownKidNell", "TownKidPip", "TownKidFinn", "Princess", "Queen", "Wizard", "FriendlyWitch"}
local CAPS = {C(176, 40, 44), C(32, 52, 96), C(214, 160, 40), C(60, 110, 70), C(120, 70, 50), C(200, 200, 196), C(70, 130, 190)}
function CA.dress(m, rng)
  local h = m:FindFirstChild("Head"); if not h then return end
  local hasHat = false
  for _, c in ipairs(m:GetChildren()) do if c:IsA("Accessory") then local ok, t = pcall(function() return c.AccessoryType end); if ok and t == Enum.AccessoryType.Hat then hasHat = true end end end
  if not hasHat and rng:NextNumber() < 0.35 then
    local s = h.Size
    local cap = ell(m, "Cap", V3(s.X * 1.08, s.Y * 0.55, s.Z * 1.08), CAPS[rng:NextInteger(1, #CAPS)], M.Fabric)
    weld(m, "Head", cap, CF(0, s.Y * 0.38, 0.02))
  end
  if rng:NextNumber() < 0.3 then
    local u = sz(m, "UpperTorso")
    local nk = part(m, "Scarf", V3(u.X * 0.7, 0.3, u.Z * 1.08), CF(), CAPS[rng:NextInteger(1, #CAPS)], M.Fabric)
    weld(m, "UpperTorso", nk, CF(0, u.Y * 0.45, 0))
  end
end
-- spots = {{pos, face, scale?, pose?}}; o = {seed, prefix, names}
function CA.crowd(par, spots, o)
  o = o or {}
  local rng = Random.new(o.seed or 11)
  local out = {}
  for i, s in ipairs(spots) do
    local names = o.names or CA.TOWN
    local nm = names[rng:NextInteger(1, #names)]
    local ok, m = pcall(CA.cast, nm, (o.prefix or "Town") .. i, s[1], s[2], par, {scale = s[3] or 1})
    if ok and m then
      CA.dress(m, rng)
      m:SetAttribute("Seed", rng:NextNumber(0, 10)); m:SetAttribute("Base", s[1]); m:SetAttribute("Look", s[2])
      if s[4] then m:SetAttribute("Pose", s[4]) end
      out[#out + 1] = m
    end
    if i % 10 == 0 then task.wait() end
  end
  return out
end


-- ===== extra poses for this story =====
local PX = {
  -- the stable boy: hands in his trouser pockets, weight on one leg, shoulders low, chin down
  pockets = {neck = {-0.12, 0.05, -0.05}, waist = {0.02, 0, 0.04}, rs = {-0.25, 0.3, -0.3}, re = {0.9, 0.4, 0}, rw = {0.2, 0, 0}, ls = {-0.25, -0.3, 0.3}, le = {0.9, -0.4, 0}, lw = {0.2, 0, 0},
    rh = {0.02, 0, 0.07}, lh = {0.04, 0, -0.02}, lk = {-0.14, 0, 0}},
  lean = {neck = {-0.08, 0.25, -0.05}, waist = {0, 0.15, -0.06}, rs = {-0.25, 0.3, -0.3}, re = {0.9, 0.4, 0}, rw = {0.2, 0, 0}, ls = {0.1, 0, 0.1}, le = {1.4, 0, 0}, rh = {0.1, 0, 0.12}, lh = {-0.05, 0, -0.05}, lk = {-0.2, 0, 0}},
  touch = {neck = {0.05, 0, 0}, rs = {1.45, 0, 0.05}, re = {0.15, 0, 0}, ls = {-0.25, -0.3, 0.3}, le = {0.9, -0.4, 0}, lw = {0.2, 0, 0}},
  shrug = {neck = {-0.05, 0, 0.05}, rs = {-0.1, 0.2, -0.05}, re = {0.6, 0.3, 0}, ls = {-0.1, -0.2, 0.05}, le = {0.6, -0.3, 0}, waist = {0.03, 0, 0}},
  -- the prince
  strut = {neck = {0.25, 0, 0}, waist = {0.08, 0, 0}, rs = {0.3, 0, 0.35}, re = {0.5, 0, 0}, ls = {-0.1, 0, -0.45}, le = {1.2, 0, 0}},
  oneFinger = {neck = {0.2, -0.2, 0}, rs = {1.5, 0, 0.1}, re = {0.05, 0, 0}, ls = {0.3, 0, -0.9}, le = {1.6, 0, 0}},
  bow = {neck = {-0.4, 0, 0}, waist = {-0.6, 0, 0}, rs = {0.6, 0, 0.9}, re = {0.2, 0, 0}, ls = {0.1, 0, -0.2}, le = {1.8, 0, 0}},
  bowPeek = {neck = {-0.15, 0.45, 0}, waist = {-0.85, 0, 0}, rs = {0.8, 0, 0.9}, re = {0.2, 0, 0}, ls = {0.1, 0, -0.2}, le = {1.8, 0, 0}},
  grab = {neck = {0.5, 0, 0}, waist = {-0.25, 0, 0}, rs = {2.2, 0, 0.1}, re = {0.3, 0, 0}, ls = {2.2, 0, -0.1}, le = {0.3, 0, 0}, rh = {0.5, 0, 0}, rk = {-0.5, 0, 0}, lh = {-0.4, 0, 0}},
  touchThroat = {neck = {0.1, 0, 0}, rs = {0.9, 0, 0.5}, re = {2.2, 0, 0}, ls = {0.1, 0, -0.2}},
  -- the king
  armsWide = {neck = {0.25, 0, 0}, waist = {0.1, 0, 0}, rs = {1.6, 0, 1.1}, re = {0.2, 0, 0}, ls = {1.6, 0, -1.1}, le = {0.2, 0, 0}},
  waveBack = {neck = {0.2, 0, 0}, rs = {2.4, 0, 0.8}, re = {0.9, 0, 0}, ls = {2.4, 0, -0.8}, le = {0.9, 0, 0}, waist = {0.1, 0, 0}},
  gripRail = {neck = {-0.25, 0, 0}, waist = {-0.3, 0, 0}, rs = {1.2, 0, 0.3}, re = {0.6, 0, 0}, ls = {1.2, 0, -0.3}, le = {0.6, 0, 0}},
  -- townsfolk
  handsMouth = {neck = {0.05, 0, 0}, rs = {1.2, 0, -0.4}, re = {2.3, 0, 0}, ls = {1.2, 0, 0.4}, le = {2.3, 0, 0}},
  backAway = {neck = {0.2, 0, 0}, waist = {0.2, 0, 0}, rs = {0.9, 0, 0.5}, re = {1.4, 0, 0}, ls = {0.9, 0, -0.5}, le = {1.4, 0, 0}, rh = {-0.4, 0, 0}, lh = {0.3, 0, 0}, rk = {-0.3, 0, 0}},
  shieldUp = {neck = {0.1, 0, 0}, ls = {1.6, 0, -0.5}, le = {1.4, 0, 0}, rs = {0.2, 0, 0.2}, re = {0.6, 0, 0}},
  spearHold = {rs = {0.35, 0, 0.12}, re = {1.0, 0, 0}, ls = {0.15, 0, -0.25}, le = {0.6, 0, 0}},
  spearDrop = {rs = {0.25, 0, 0.3}, re = {0.5, 0, 0}, ls = {0.15, 0, -0.25}, le = {0.6, 0, 0}, neck = {0.25, 0, 0}},
  slapHand = {neck = {0.05, 0, 0}, rs = {1.6, 0, 0.0}, re = {0.1, 0, 0}, ls = {0.3, 0, -0.2}, le = {0.8, 0, 0}},
  palmOut = {neck = {0.3, 0, 0}, rs = {1.1, 0, 0.2}, re = {0.9, 0, 0}, ls = {0.1, 0, -0.1}},
  readBook = {neck = {-0.35, 0, 0}, waist = {-0.15, 0, 0}, rs = {0.9, 0, 0.2}, re = {1.2, 0, 0}, ls = {0.6, 0, -0.2}, le = {1.0, 0, 0}},
}
for k, v in pairs(PX) do CA.POSES[k] = v end

-- ===== the stable boy's face: HeroFaceKit + AUFaces (his own half-lidded set; EditableImages, nothing uploaded) =====
function CA.heroFace(m, name)
  local HF = require(RS:WaitForChild("HeroFaceKit"))
  if not m:GetAttribute("FacePrepped") then pcall(HF.prepareHead, m, m:GetAttribute("Skin") or C(232, 184, 146)); m:SetAttribute("FacePrepped", true) end
  local fh = m:FindFirstChild("FaceHead"); local d = fh and fh:FindFirstChild("face")
  local RSv = game:GetService("RunService")
  if RSv:IsRunning() and RSv:IsServer() then return end     -- EditableImages never replicate: faces are set where they are seen
  local AF = RS:FindFirstChild("AUFaces") and require(RS.AUFaces)
  if AF and AF.has(name) then
    if d then d.TextureContent = Content.fromObject(AF.image(name)) end
    m:SetAttribute("HeroFace", name)
  else pcall(HF.set, m, name) end
end

-- ===== props =====
-- the hay stalk: a long bright straw with a wheat ear at the tip (obviously hay); local +Z = along the stalk from the mouth end
function CA.hay(par, cf)
  local h = K.model("Hay", par)
  local HAY, HAY2 = C(240, 206, 96), C(214, 172, 70)
  local L = 1.6
  -- the stalk in three slightly bent pieces
  local p = cf
  for i = 1, 3 do
    local seg = part(h, "Stalk", V3(0.055, 0.055, L / 3 + 0.02), p * CF(0, 0, -L / 6), HAY, M.SmoothPlastic, nil)
    p = p * CF(0, 0, -L / 3) * ANG(rad(-2), rad(2), 0)
    if i == 2 then part(h, "Node", V3(0.08, 0.08, 0.06), p * CF(0, 0, 0.02), HAY2, M.SmoothPlastic) end
  end
  -- the wheat ear: two rows of plump grains and a few awns
  for k = 0, 9 do
    local side = (k % 2 == 0) and 1 or -1
    local q = p * CF(side * 0.04, 0, -0.04 - k * 0.034) * ANG(0, side * rad(22), 0)
    local g = K.ell(h, "Grain", V3(0.07, 0.06, 0.12), q * CF(0, 0, -0.04), C(232, 190, 84), M.SmoothPlastic)
  end
  for k = 0, 5 do
    local side = (k % 2 == 0) and 1 or -1
    part(h, "Awn", V3(0.012, 0.012, 0.3), p * CF(side * 0.05, 0, -0.1 - k * 0.05) * ANG(0, side * rad(28), 0) * CF(0, 0, -0.15), C(246, 222, 140), M.SmoothPlastic)
  end
  part(h, "Tip", V3(0.05, 0.05, 0.1), p * CF(0, 0, -0.38), C(232, 190, 84), M.SmoothPlastic)
  for _, d in ipairs(h:GetDescendants()) do if d:IsA("BasePart") then d.CastShadow = false end end
  h.WorldPivot = cf
  return h
end
-- a guard's spear: ash shaft, an iron leaf blade, a small iron butt cap. Local: +Y up the shaft from the butt (origin)
function CA.spear(par, cf, s)
  s = s or 1
  local m = K.model("Spear", par)
  part(m, "Shaft", V3(0.24, 9.4, 0.24) * s, cf * CF(0, 4.7 * s, 0), C(170, 132, 88), M.Wood)
  part(m, "Butt", V3(0.3, 0.4, 0.3) * s, cf * CF(0, 0.2 * s, 0), C(70, 70, 76), M.Metal)
  part(m, "Socket", V3(0.3, 0.6, 0.3) * s, cf * CF(0, 9.5 * s, 0), C(70, 70, 76), M.Metal)
  local tip = cf * CF(0, 10.4 * s, 0)
  part(m, "Blade", V3(0.42, 1.3, 0.1) * s, tip, C(190, 194, 204), M.Metal)
  K.wedge(m, "BladeTip", V3(0.1, 0.6, 0.21) * s, tip * CF(0.105 * s, 0.95 * s, 0) * ANG(0, rad(90), 0), C(190, 194, 204), M.Metal)
  K.wedge(m, "BladeTip", V3(0.1, 0.6, 0.21) * s, tip * CF(-0.105 * s, 0.95 * s, 0) * ANG(0, rad(-90), 0), C(190, 194, 204), M.Metal)
  part(m, "Tassel", V3(0.18, 0.5, 0.18) * s, cf * CF(0.18 * s, 9.1 * s, 0), C(196, 30, 44), M.Fabric)
  m.WorldPivot = cf
  return m
end
-- a round guard shield (local -Z = the face): planks, an iron rim, a boss, the royal sun painted on blue
function CA.shield(par, cf, s)
  s = s or 1
  local m = K.model("Shield", par)
  local d = 3.0 * s
  part(m, "Board", V3(0.22, d, d) * 1, cf * ANG(0, rad(90), 0), C(40, 70, 160), M.WoodPlanks, CYLT)
  K.ring(m, "Rim", cf * ANG(rad(90), 0, 0), d / 2, 0.18 * s, C(150, 150, 160), M.Metal, 28)
  part(m, "Boss", V3(0.35, 0.8 * s, 0.8 * s), cf * CF(0, 0, -0.18) * ANG(0, rad(90), 0), C(220, 186, 80), M.Metal, CYLT)
  for k = 0, 7 do
    local a = k / 8 * 2 * pi
    part(m, "Ray", V3(0.22 * s, 0.6 * s, 0.05), cf * CF(cos(a) * 0.85 * s, sin(a) * 0.85 * s, -0.13) * ANG(0, 0, a - pi / 2), C(250, 206, 70), M.SmoothPlastic)
  end
  part(m, "Strap", V3(1.6 * s, 0.25, 0.1), cf * CF(0, 0, 0.17), C(90, 60, 38), M.Leather)
  m.WorldPivot = cf
  return m
end
-- the baker's son's loaf
function CA.loaf(par, cf)
  local m = K.model("Loaf", par)
  K.ell(m, "Crust", V3(0.8, 0.55, 1.5), cf, C(204, 140, 66), M.SmoothPlastic)
  for k = -1, 1 do part(m, "Score", V3(0.5, 0.06, 0.1), cf * CF(0, 0.26, k * 0.35) * ANG(0, rad(30), 0), C(240, 210, 150), M.SmoothPlastic) end
  m.WorldPivot = cf
  return m
end
-- the aura-reader's big book. state: "open" (aura swatches), "blank" (an empty page; ink = 0..1 night spread), "closed"
local SW = {C(120, 200, 90), C(250, 140, 40), C(236, 190, 70), C(230, 120, 160), C(90, 150, 240), C(170, 110, 220), C(240, 80, 70), C(120, 220, 220), C(250, 230, 120)}
function CA.book(par, cf, state)
  local m = K.model("Book", par)
  local W_, H_ = 2.4, 3.0
  local leather = C(120, 52, 38)
  part(m, "Cover", V3(W_ * 2 + 0.2, 0.08, H_ + 0.2), cf * CF(0, -0.08, 0), leather, M.Leather)
  part(m, "Spine", V3(0.3, 0.25, H_ + 0.2), cf * CF(0, -0.02, 0), C(96, 40, 30), M.Leather)
  for _, sx in ipairs({-1, 1}) do
    local pg = part(m, sx < 0 and "PageL" or "PageR", V3(W_, 0.18, H_), cf * CF(sx * (W_ / 2 + 0.06), 0.06, 0) * ANG(0, 0, rad(-sx * 3)), C(244, 232, 204), M.SmoothPlastic)
    local g = Instance.new("SurfaceGui"); g.Name = "Page"; g.Face = Enum.NormalId.Top; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 80; g.LightInfluence = 1; g.Parent = pg
    local root = Instance.new("Frame"); root.Size = UDim2.fromScale(1, 1); root.BackgroundTransparency = 1; root.Parent = g
    if sx < 0 or state ~= "blank" then
      -- painted aura swatches: rows of soft colour blots with ink labels
      for r = 0, 2 do for c = 0, 1 do
        local f = Instance.new("Frame"); f.Name = "Swatch"; f.Size = UDim2.fromScale(0.34, 0.2); f.Position = UDim2.fromScale(0.1 + c * 0.46, 0.08 + r * 0.3)
        f.BackgroundColor3 = SW[(r * 2 + c + (sx > 0 and 3 or 0)) % #SW + 1]; f.BorderSizePixel = 0; f.Parent = root
        local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0.5, 0); u.Parent = f
        local gr = Instance.new("UIGradient"); gr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.45)}); gr.Rotation = 35; gr.Parent = f
        local ln = Instance.new("Frame"); ln.Size = UDim2.fromScale(0.3, 0.015); ln.Position = UDim2.fromScale(0.12 + c * 0.46, 0.3 + r * 0.3); ln.BackgroundColor3 = C(70, 50, 40); ln.BorderSizePixel = 0; ln.Parent = root
      end end
    else
      -- the blank page; the night ink spreads from the centre (scaled by the FX)
      local ink = Instance.new("Frame"); ink.Name = "Ink"; ink.AnchorPoint = Vector2.new(0.5, 0.5); ink.Position = UDim2.fromScale(0.5, 0.5); ink.Size = UDim2.fromScale(0, 0)
      ink.BackgroundColor3 = C(22, 20, 62); ink.BorderSizePixel = 0; ink.Parent = root
      local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0.5, 0); u.Parent = ink
      local gr = Instance.new("UIGradient"); gr.Color = ColorSequence.new(C(14, 12, 40), C(40, 44, 110)); gr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0.05), NumberSequenceKeypoint.new(1, 0.6)}); gr.Rotation = 90; gr.Parent = ink
      local rng = Random.new(3)
      for k = 1, 14 do
        local st = Instance.new("Frame"); st.Name = "Star"; st.AnchorPoint = Vector2.new(0.5, 0.5); st.Size = UDim2.fromScale(0.03, 0.03); st.Position = UDim2.fromScale(rng:NextNumber(0.15, 0.85), rng:NextNumber(0.15, 0.85))
        st.BackgroundColor3 = (k == 7) and C(255, 200, 110) or C(235, 240, 255); st.BorderSizePixel = 0; st.Rotation = 45; st.BackgroundTransparency = 1; st.Parent = ink
      end
    end
  end
  part(m, "Ribbon", V3(0.12, 0.04, 1.4), cf * CF(0.2, 0.17, H_ / 2 + 0.5), C(160, 30, 40), M.Fabric)
  m.WorldPivot = cf
  return m
end
-- spectacles (brass) on a head; quill
function CA.specs(m)
  local h = m:FindFirstChild("Head"); if not h then return end
  local s = h.Size
  for _, sx in ipairs({-1, 1}) do
    local rim = part(m, "SpecRim", V3(0.06, 0.34, 0.34), CF(), C(200, 160, 70), M.Metal, CYLT); CA.weld(m, "Head", rim, CF(sx * s.X * 0.17, s.Y * 0.08, -s.Z * 0.52) * ANG(0, rad(90), 0))
    local gl = part(m, "SpecGlass", V3(0.03, 0.28, 0.28), CF(), C(220, 230, 240), M.Glass, CYLT); gl.Transparency = 0.6; gl.Reflectance = 0.3; CA.weld(m, "Head", gl, CF(sx * s.X * 0.17, s.Y * 0.08, -s.Z * 0.53) * ANG(0, rad(90), 0))
  end
  local br = part(m, "SpecBridge", V3(0.14, 0.04, 0.04), CF(), C(200, 160, 70), M.Metal); CA.weld(m, "Head", br, CF(0, s.Y * 0.1, -s.Z * 0.54))
end
function CA.quill(par, cf)
  local m = K.model("Quill", par)
  part(m, "Shaft", V3(0.04, 0.04, 1.4), cf * CF(0, 0, -0.7), C(240, 236, 226), M.SmoothPlastic)
  K.ell(m, "Vane", V3(0.04, 0.28, 0.9), cf * CF(0.0, 0.08, -0.95), C(250, 248, 240), M.SmoothPlastic)
  m.WorldPivot = cf
  return m
end

-- ===== cloth pieces built once in Edit (curved CSG shells, ServerStorage.AUCloth_<name>) =====
function CA.makeCloth(name, castName, spec)
  local SSv = game:GetService("ServerStorage")
  local old = SSv:FindFirstChild("AUCloth_" .. name); if old then old:Destroy() end
  local F = Instance.new("Folder"); F.Name = "AUCloth_" .. name
  local probe = CA.cast(castName, "Probe", V3(0, 600, 0), V3(0, 600, -10), workspace, spec.o)
  local u = sz(probe, "UpperTorso"); local l = sz(probe, "LowerTorso")
  probe:Destroy()
  local shell = shellMaker(F)
  for _, pc in ipairs(spec.pieces) do pc(shell, u, l) end
  F.Parent = SSv
  return #F:GetChildren()
end
function CA.buildCloth()
  local res = {}
  -- the baker's son: a white flour apron
  res[#res + 1] = CA.makeCloth("FlourApron", "TownKidPip", {o = {scale = 0.92}, pieces = {
    function(shell, u, l) shell("Bib", "UpperTorso", -(u.Z / 2 + 0.03), u.X * 0.6, u.Y * 0.62, -u.Y * 0.18, 1.2, 0.05, C(250, 248, 240), M.Fabric) end,
    function(shell, u, l) shell("Skirt", "LowerTorso", -(l.Z / 2 + 0.05), l.X * 0.9, l.Y * 2.2, -l.Y * 0.64, 1.2, 0.05, C(250, 248, 240), M.Fabric) end}})
  -- the blacksmith's daughter: a leather apron
  res[#res + 1] = CA.makeCloth("LeatherApron", "TownKidBea", {o = {scale = 0.92}, pieces = {
    function(shell, u, l) shell("Bib", "UpperTorso", -(u.Z / 2 + 0.03), u.X * 0.66, u.Y * 0.75, -u.Y * 0.12, 1.2, 0.06, C(96, 62, 38), M.Leather) end,
    function(shell, u, l) shell("Skirt", "LowerTorso", -(l.Z / 2 + 0.05), l.X * 0.92, l.Y * 2.3, -l.Y * 0.66, 1.2, 0.06, C(96, 62, 38), M.Leather) end}})
  -- the hero: a moss-green tunic hem below the belt (front and back) so the tunic reads as cloth over the trousers
  res[#res + 1] = CA.makeCloth("Tunic", "Hero", {o = {scale = 0.92}, pieces = {
    function(shell, u, l) shell("TunicHem", "LowerTorso", -(l.Z / 2 + 0.035), l.X * 1.02, l.Y * 0.85, l.Y * 0.05, 1.15, 0.05, C(98, 124, 66), M.Fabric) end,
    function(shell, u, l) shell("TunicHemB", "LowerTorso", -(l.Z / 2 + 0.035), l.X * 1.02, l.Y * 0.85, l.Y * 0.05, 1.15, 0.05, C(98, 124, 66), M.Fabric, true) end}})
  return table.concat(res, ",")
end

-- ===== the stable boy: messy chestnut hair, moss-green patched tunic (rolled sleeves), brown trousers with pockets, rust neckerchief, scuffed boots =====
CA.HERO = {moss = C(98, 124, 66), moss2 = C(78, 100, 52), trousers = C(112, 80, 52), rust = C(170, 74, 40), boot = C(74, 50, 34), hair = C(122, 70, 40), skin = C(232, 184, 146)}
function CA.hero(par, pos, face, o)
  o = o or {}
  local H = CA.HERO
  local m = CA.cast("Hero", "Hero", pos, face, par, {scale = 0.92})
  CA.noCape(m)
  for _, a in ipairs(m:GetChildren()) do
    if a:IsA("Accessory") and not a.Name:lower():find("hair") then a:Destroy() end
  end
  local sh = m:FindFirstChildOfClass("Shirt"); if sh then sh:Destroy() end
  local pn = m:FindFirstChildOfClass("Pants"); if pn then pn:Destroy() end
  local skin = H.skin
  m:SetAttribute("Skin", skin)
  local bc = m:FindFirstChildOfClass("BodyColors"); if bc then bc:Destroy() end
  local function dye(n, col, mat) local p = m:FindFirstChild(n); if p then p.Color = col; p.Material = mat or M.Fabric; if p:IsA("MeshPart") then p.TextureID = "" end end end
  dye("UpperTorso", H.moss); dye("LowerTorso", H.trousers)
  for _, n in ipairs({"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand"}) do dye(n, skin, M.SmoothPlastic) end
  for _, n in ipairs({"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg"}) do dye(n, H.trousers) end
  for _, n in ipairs({"LeftFoot", "RightFoot"}) do dye(n, H.boot, M.Leather) end
  local head = m:FindFirstChild("Head"); if head then head.Color = skin end
  -- hair: the house hero's messy hair, dyed chestnut (texture kept)
  for _, a in ipairs(m:GetChildren()) do
    if a:IsA("Accessory") and a.Name:lower():find("hair") then local hd = a:FindFirstChild("Handle"); if hd then hd.Color = H.hair; if hd:IsA("MeshPart") then hd.TextureID = "" ; hd.Material = M.SmoothPlastic end end end
  end
  local u = sz(m, "UpperTorso"); local l = sz(m, "LowerTorso")
  -- sleeves: a fitted moss-green sleeve over the upper arm, rolled to a darker cuff above the elbow (the arm mesh itself stays skin:
  -- this rig's arm meshes are skinned, so dyeing a part would colour the hand too)
  for _, a in ipairs({"LeftUpperArm", "RightUpperArm"}) do
    local s = sz(m, a); local d = (CA.SLEEVED or 0.6)
    local sl = part(m, "Sleeve", V3(s.Y * 0.5, d, d), CF(), H.moss, M.Fabric, CYLT); CA.weld(m, a, sl, CF(0, s.Y * 0.2, 0) * ANG(0, 0, rad(90)))
    local cf2 = part(m, "Cuff", V3(0.16, d + 0.07, d + 0.07), CF(), H.moss2, M.Fabric, CYLT); CA.weld(m, a, cf2, CF(0, -s.Y * 0.06, 0) * ANG(0, 0, rad(90)))
  end
  -- the tunic hem over the trousers, a rope belt
  if not clothFrom(m, "AUCloth_Tunic") then
    local hm = part(m, "TunicHem", V3(l.X + 0.08, l.Y * 0.8, l.Z + 0.08), CF(), H.moss, M.Fabric); CA.weld(m, "LowerTorso", hm, CF(0, l.Y * 0.1, 0))
  end
  local belt = part(m, "Belt", V3(0.1, l.Z * 0.98, l.X * 0.98), CF(), C(150, 120, 80), M.Fabric, CYLT); CA.weld(m, "LowerTorso", belt, CF(0, l.Y * 0.42, 0) * ANG(0, 0, rad(90)))
  -- patches on the tunic (flush, darker and lighter green, stitched)
  local p1 = part(m, "Patch", V3(0.34, 0.3, 0.02), CF(), C(120, 140, 80), M.Fabric); CA.weld(m, "UpperTorso", p1, CF(u.X * 0.22, -u.Y * 0.18, -(u.Z / 2 + 0.012)) * ANG(0, 0, rad(8)))
  local p2 = part(m, "Patch", V3(0.26, 0.24, 0.02), CF(), C(84, 104, 58), M.Fabric); CA.weld(m, "UpperTorso", p2, CF(-u.X * 0.3, u.Y * 0.12, (u.Z / 2 + 0.012)) * ANG(0, 0, rad(-6)))
  -- trouser pockets (flaps at the hips, front)
  for _, sx in ipairs({-1, 1}) do
    local pk = part(m, "Pocket", V3(0.36, 0.3, 0.03), CF(), C(92, 64, 40), M.Fabric); CA.weld(m, "LowerTorso", pk, CF(sx * l.X * 0.32, -l.Y * 0.05, -(l.Z / 2 + 0.03)) * ANG(0, 0, rad(sx * 10)))
  end
  -- the rust neckerchief: a knotted band and a small triangle hanging to one side
  local nb = part(m, "Neckerchief", V3(0.14, u.Z * 0.7, u.X * 0.46), CF(), H.rust, M.Fabric, CYLT); CA.weld(m, "UpperTorso", nb, CF(0, u.Y * 0.47, 0) * ANG(0, 0, rad(90)))
  local tri = K.wedge(m, "NeckTri", V3(0.04, 0.32, 0.36), CF(), H.rust, M.Fabric); CA.weld(m, "UpperTorso", tri, CF(u.X * 0.12, u.Y * 0.3, -(u.Z / 2 + 0.03)) * ANG(0, rad(90), 0) * ANG(rad(180), 0, 0))
  ball(m, "NeckKnot", 0.13, V3(), H.rust, M.Fabric); CA.weld(m, "UpperTorso", m.NeckKnot, CF(u.X * 0.2, u.Y * 0.44, -(u.Z / 2 + 0.05)))
  -- scuffed boots: a darker cuff and a pale scuff on each toe
  for _, n in ipairs({"LeftLowerLeg", "RightLowerLeg"}) do local s = sz(m, n)
    local bt = part(m, "Boot", V3(s.X + 0.06, s.Y * 0.5, s.Z + 0.06), CF(), H.boot, M.Leather); CA.weld(m, n, bt, CF(0, -s.Y * 0.25, 0))
    local bc2 = part(m, "BootCuff", V3(s.X + 0.12, 0.12, s.Z + 0.12), CF(), C(96, 66, 44), M.Leather); CA.weld(m, n, bc2, CF(0, 0.0, 0)) end
  for _, n in ipairs({"LeftFoot", "RightFoot"}) do local s = sz(m, n)
    local sc = part(m, "Scuff", V3(s.X * 0.5, 0.02, s.Z * 0.25), CF(), C(130, 104, 82), M.Leather); CA.weld(m, n, sc, CF(0, s.Y * 0.5, -s.Z * 0.3)) end
  -- hay bits on his left shoulder
  for k = 1, 4 do
    local hb = part(m, "HayBit", V3(0.03, 0.03, 0.28 + k * 0.04), CF(), C(236, 204, 110), M.SmoothPlastic); hb.CastShadow = false
    CA.weld(m, "UpperTorso", hb, CF(-u.X * 0.36 + k * 0.05, u.Y * 0.5 + 0.02, -0.05 + k * 0.06) * ANG(rad(k * 14), rad(k * 47), rad(80)))
  end
  m:SetAttribute("IsHero", true)
  CA.heroFace(m, o.face or "unbothered")
  -- the hay stalk at the right corner of his mouth (FaceHead-local), angled down and out
  local fh = m:FindFirstChild("FaceHead")
  if fh and o.hay ~= false then
    local hs = fh.Size
    local hcf = fh.CFrame * CF(hs.X * (CA.HAYX or 0.1), -hs.Y * (CA.HAYY or 0.21), -hs.Z * 0.47) * ANG(rad(CA.HAYP or -6), rad(CA.HAYYAW or -26), rad(CA.HAYR or 0))
    local hay = CA.hay(m, hcf)
    for _, p in ipairs(hay:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = false; p.Massless = true; local w = Instance.new("WeldConstraint"); w.Part0 = fh; w.Part1 = p; w.Parent = p end end
  end
  return m
end

-- hide / show his hands (in the pockets)
function CA.handsIn(m, on)
  for _, n in ipairs({"LeftHand", "RightHand"}) do local h = m:FindFirstChild(n); if h then h.LocalTransparencyModifier = on and 1 or 0; h.Transparency = on and 1 or 0 end end
end
-- ===== the prince: house Prince scaled to the hero's height, gold tabard (cloth), his short cape kept, a gold circlet =====
function CA.prince(par, pos, face, kidHeight)
  local m = CA.cast("Prince", "Prince", pos, face, par, {height = kidHeight or 5.05})
  local u = sz(m, "UpperTorso")
  if not clothFrom(m, "CTTabard") then
    for _, f in ipairs({-1, 1}) do
      local t = part(m, "Tabard", V3(u.X * 0.84, u.Y * 1.3, 0.06), CF(), C(232, 186, 66), M.Fabric)
      CA.weld(m, "UpperTorso", t, CF(0, -u.Y * 0.36, f * (u.Z / 2 + 0.04)))
    end
  end
  local h = m:FindFirstChild("Head")
  if h then
    local s = h.Size
    local band = part(m, "Circlet", V3(s.X * 1.02, 0.18, s.Z * 1.02), CF(), C(255, 206, 80), M.Foil); CA.weld(m, "Head", band, CF(0, s.Y * 0.36, 0))
    for i = -1, 1 do local pt = part(m, "CircletPoint", V3(0.16, 0.34, 0.16), CF(), C(255, 206, 80), M.Foil); CA.weld(m, "Head", pt, CF(i * 0.3, s.Y * 0.48, -s.Z * 0.5) * ANG(0, rad(45), 0)) end
  end
  m:SetAttribute("IsPrince", true)
  return m
end
-- ===== the king: house King (crown, robe, beard) =====
function CA.king(par, pos, face, o)
  o = o or {}
  local m = CA.cast("King", "King", pos, face, par, {scale = o.scale or 1})
  m:SetAttribute("IsKing", true)
  return m
end
-- ===== the town kids =====
function CA.bakerSon(par, pos, face)
  local m = CA.cast("TownKidPip", "BakerSon", pos, face, par, {scale = 0.92})
  for _, a in ipairs(m:GetChildren()) do if a:IsA("Accessory") then local ok, t = pcall(function() return a.AccessoryType end); if (ok and t == Enum.AccessoryType.Hat) or a.Name:lower():find("hat") then a:Destroy() end end end
  clothFrom(m, "AUCloth_FlourApron")
  -- flour on his cheek and sleeve
  local hh = m:FindFirstChild("Head"); if hh then local fl = K.ell(m, "Flour", V3(0.3, 0.2, 0.1), CF(), C(250, 250, 246), M.SmoothPlastic); fl.Transparency = 0.25; CA.weld(m, "Head", fl, CF(hh.Size.X * 0.28, -hh.Size.Y * 0.1, -hh.Size.Z * 0.48)) end
  local h = m:FindFirstChild("Head")
  if h then local s = h.Size; local cap = K.ell(m, "BakerCap", V3(s.X * 1.15, s.Y * 0.55, s.Z * 1.15), CF(), C(252, 250, 244), M.Fabric); CA.weld(m, "Head", cap, CF(0, s.Y * 0.42, 0.04)) end
  m:SetAttribute("Kid", "baker")
  return m
end
function CA.smithDaughter(par, pos, face)
  local m = CA.cast("TownKidBea", "SmithDaughter", pos, face, par, {scale = 0.92})
  clothFrom(m, "AUCloth_LeatherApron")
  -- leather gloves (the hands themselves dyed leather) with a short cuff, a soot smudge on her cheek
  for _, n in ipairs({"LeftHand", "RightHand"}) do local h = m:FindFirstChild(n); if h then h.Color = C(124, 84, 52); h.Material = M.Leather; if h:IsA("MeshPart") then h.TextureID = "" end end end
  for _, n in ipairs({"LeftLowerArm", "RightLowerArm"}) do local s = sz(m, n); local d = math.min(s.X, s.Z) * 0.95 + 0.06; local g = part(m, "GloveCuff", V3(0.3, d, d), CF(), C(110, 72, 44), M.Leather, CYLT); CA.weld(m, n, g, CF(0, -s.Y * 0.36, 0) * ANG(0, 0, rad(90))) end
  local hh = m:FindFirstChild("Head"); if hh then local so = K.ell(m, "Soot", V3(0.26, 0.16, 0.08), CF(), C(60, 56, 56), M.SmoothPlastic); so.Transparency = 0.35; CA.weld(m, "Head", so, CF(-hh.Size.X * 0.26, -hh.Size.Y * 0.12, -hh.Size.Z * 0.48)) end
  m:SetAttribute("Kid", "smith")
  return m
end
function CA.smallGirl(par, pos, face)
  local m = CA.cast("TownKidNell", "SmallGirl", pos, face, par, {scale = 0.8})
  m:SetAttribute("Kid", "girl")
  return m
end
-- ===== the four guards (spear + round shield) =====
function CA.guard(par, i, pos, face)
  local names = {"GuardEast", "GuardWest", "GuardEast", "GuardWest"}
  local m = CA.cast(names[i] or "GuardEast", "Guard" .. i, pos, face, par, {scale = 1.0})
  m:SetAttribute("Guard", i)
  return m
end
-- ===== the old aura-reader: house Grandma, shawl, brass spectacles =====
function CA.reader(par, pos, face)
  local m = CA.cast("Grandma", "Reader", pos, face, par, {scale = 0.98})
  local u = sz(m, "UpperTorso")
  local sh = part(m, "Shawl", V3(u.X + 0.5, u.Y * 0.5, u.Z + 0.5), CF(), C(108, 70, 120), M.Fabric); CA.weld(m, "UpperTorso", sh, CF(0, u.Y * 0.28, 0))
  local sh2 = K.wedge(m, "ShawlTip", V3(u.X * 0.9, u.Y * 0.6, 0.08), CF(), C(108, 70, 120), M.Fabric); CA.weld(m, "UpperTorso", sh2, CF(0, -u.Y * 0.1, u.Z / 2 + 0.25) * ANG(0, 0, rad(180)) * ANG(rad(90), 0, 0))
  CA.specs(m)
  m:SetAttribute("IsReader", true)
  return m
end

-- re-pose a list of townsfolk for a still
function CA.repose(list, poses, face, seed)
  local rng = Random.new(seed or 3)
  for i, m in ipairs(list) do
    if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then
      CA.pose(m, CA.POSES[poses[rng:NextInteger(1, #poses)]] or {})
      if face then CA.face(m, face) end
    end
    if i % 20 == 0 then task.wait() end
  end
end
return CA
