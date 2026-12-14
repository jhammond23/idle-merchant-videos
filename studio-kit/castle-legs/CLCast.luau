-- ReplicatedStorage.CLCast (Claude, 12-14, from AUCast 12-12): the cast of "I DREW LEGS ON THE CASTLE" (base: the aura film's cast kit) (house Cast clones, dressed, posed with Motor6D transforms;
-- FK in Edit for stills). The stable boy (hero), the prince (kid-sized), the king, the baker's son, the blacksmith's daughter, the small girl,
-- four guards, the old aura-reader, the townsfolk, and their props (hay stalk, spears, shields, the loaf, the big book).
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("CLCommon"):Clone())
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
  -- v = {rx, ry, rz [, tx, ty, tz]}: the optional translation (studs, joint frame) lets a pose sink a shoulder (12-13 reshoot)
  for k, v in pairs(spec) do rots[J[k] or k] = (typeof(v) == "CFrame") and v or (CF(v[4] or 0, v[5] or 0, v[6] or 0) * ANG(v[1] or 0, v[2] or 0, v[3] or 0)) end   -- 12-13 v3: CFrame values too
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
local function clothFrom(m, folder, twin)
  local ok, SSv = pcall(function() return game:GetService("ServerStorage") end)
  local F = ok and SSv and SSv:FindFirstChild(folder); if not F then return false end
  for i, pc in ipairs(F:GetChildren()) do
    local c = pc:Clone()
    c:SetAttribute("ClothIdx", i)
    -- Gate B: a white-built twin of each fitted piece rides along hidden; after the drain the client shows it grey (the colour of a
    -- solid-modelling result is baked from its operands, so recolouring the original never reaches grey)
    if twin then c.Name = c.Name .. "_W"; c.Transparency = 1; c:SetAttribute("GreyTwin", true) end
    if not weld(m, pc:GetAttribute("Limb"), c, pc:GetAttribute("Off")) then return false end
  end
  return true
end
-- ===== townsfolk =====
CA.TOWN = {"Farmer", "Grandma", "Bard", "Baker", "Merchant", "TownKidNell", "TownKidBea", "TownKidPip", "Mira", "Farmer", "Merchant", "Grandma", "Herald", "Brick", "OldSage", "Baker", "TownKidNell", "TownKidPip", "TownKidFinn", "Princess", "Queen", "Wizard", "FriendlyWitch"}
local CAPS = {C(176, 40, 44), C(32, 52, 96), C(214, 160, 40), C(60, 110, 70), C(120, 70, 50), C(200, 200, 196), C(70, 130, 190)}
-- 12-13 reshoot: rigid (non-layered) full cloaks/capes on townsfolk let their arms and legs through in the crowd poses (OldSage's druid
-- cloak, audit 12-13): dropped. Layered clothing (WrapLayer) deforms with the body and stays.
function CA.dropRigidCloaks(m)
  local n = 0
  for _, a in ipairs(m:GetChildren()) do
    if a:IsA("Accessory") then
      local nm = a.Name:lower(); local hd = a:FindFirstChild("Handle")
      if (nm:find("cloak") or nm:find("cape")) and not (hd and hd:FindFirstChildOfClass("WrapLayer")) then a:Destroy(); n += 1 end
    end
  end
  return n
end
function CA.dress(m, rng)
  CA.dropRigidCloaks(m)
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
  -- 12-13 reshoot: the upper arms come in 0.4 rad more (z -0.3 -> -0.7) so each wrist ends 0.3 studs INSIDE the hip, above the belt
  -- (the forearm visibly goes into a side pocket; before, the wrist stopped 0.1 short of the body and the hidden hand left a stump)
  -- (later, 12-13) v2: NO ROLL. Rolling the upper arm inward (z -0.7; 42 deg) tilted the sleeve top and opened a V of background at the
  -- shoulder. Now the upper arm stays upright (elbow a little back) and TWISTS about its own axis (y 1.2) so the bent forearm swings into a
  -- front pocket; the sleeve top keeps its rest silhouette (continuous shoulder line, like standing). FK search: wrist 0.05 inside the hip.
  pockets = {neck = {-0.12, 0.05, -0.05}, waist = {0.02, 0, 0.04}, rs = {-0.5, 1.2, 0}, re = {1.1, 0.6, 0}, rw = {0.2, 0, 0}, ls = {-0.5, -1.2, 0}, le = {1.1, -0.6, 0}, lw = {0.2, 0, 0},
    rh = {0.02, 0, 0.07}, lh = {0.04, 0, -0.02}, lk = {-0.14, 0, 0}},
  lean = {neck = {-0.08, 0.25, -0.05}, waist = {0, 0.15, -0.06}, rs = {-0.5, 1.2, 0}, re = {1.1, 0.6, 0}, rw = {0.2, 0, 0}, ls = {0.1, 0, 0.1}, le = {1.4, 0, 0}, rh = {0.1, 0, 0.12}, lh = {-0.05, 0, -0.05}, lk = {-0.2, 0, 0}},
  touch = {neck = {0.05, 0, 0}, rs = {1.45, 0, 0.05}, re = {0.15, 0, 0}, ls = {0.05, 0, -0.1}},   -- the kids: the free arm hangs (12-13: the old pocket arm put the baker son's hand through his apron)
  heroTouch = {neck = {0.05, 0, 0}, rs = {1.45, 0, 0.05}, re = {0.15, 0, 0}, ls = {-0.5, -1.2, 0}, le = {1.1, -0.6, 0}, lw = {0.2, 0, 0}},   -- the hero: left hand in its pocket
  -- the hands just outside the pockets, in front of the hips (the 12-12 pockets pose): the waypoint when the hands go in
  pocketsOut = {neck = {-0.12, 0.05, -0.05}, waist = {0.02, 0, 0.04}, rs = {-0.25, 0.3, -0.3}, re = {0.9, 0.4, 0}, rw = {0.2, 0, 0}, ls = {-0.25, -0.3, 0.3}, le = {0.9, -0.4, 0}, lw = {0.2, 0, 0},
    rh = {0.02, 0, 0.07}, lh = {0.04, 0, -0.02}, lk = {-0.14, 0, 0}},
  -- the small shrug of s919 (added to stand): arms a little out, elbows a little bent (the 12-12 version swung the hands into the hips)
  shrugAdd = {neck = {-0.05, 0, 0}, rs = {0.1, 0, 0.16}, re = {0.38, 0, 0}, ls = {0.1, 0, -0.16}, le = {0.38, 0, 0}},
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
  -- the aura-reader's version (12-13): arms a little further forward so her forearms clear her fitted shawl
  handsMouthR = {neck = {0.05, 0, 0}, rs = {1.45, 0, -0.3}, re = {2.2, 0, 0}, ls = {1.45, 0, 0.3}, le = {2.2, 0, 0}},
  backAway = {neck = {0.2, 0, 0}, waist = {0.2, 0, 0}, rs = {0.9, 0, 0.5}, re = {1.4, 0, 0}, ls = {0.9, 0, -0.5}, le = {1.4, 0, 0}, rh = {-0.4, 0, 0}, lh = {0.3, 0, 0}, rk = {-0.3, 0, 0}},
  shieldUp = {neck = {0.1, 0, 0}, ls = {1.6, 0, -0.5}, le = {1.4, 0, 0}, rs = {0.2, 0, 0.2}, re = {0.6, 0, 0}},
  spearHold = {rs = {0.35, 0, 0.12}, re = {1.0, 0, 0}, ls = {0.15, 0, -0.25}, le = {0.6, 0, 0}},
  spearDrop = {rs = {0.25, 0, 0.3}, re = {0.5, 0, 0}, ls = {0.15, 0, -0.25}, le = {0.6, 0, 0}, neck = {0.25, 0, 0}},
  slapHand = {neck = {0.05, 0, 0}, rs = {1.6, 0, 0.0}, re = {0.1, 0, 0}, ls = {0.3, 0, -0.2}, le = {0.8, 0, 0}},
  palmOut = {neck = {0.3, 0, 0}, rs = {1.1, 0, 0.2}, re = {0.9, 0, 0}, ls = {0.1, 0, -0.1}},
  readBook = {neck = {-0.35, 0, 0}, waist = {-0.15, 0, 0}, rs = {0.9, 0, 0.2}, re = {1.2, 0, 0}, ls = {0.6, 0, -0.2}, le = {1.0, 0, 0}},
}
-- 12-13 reshoot: the shoulders SINK a little in the hands-in-pockets poses (inward and down, studs in the shoulder joint's torso-aligned
-- frame), so the top of the knit sleeve tucks into the tunic's shoulder instead of standing above it with a V of background between
-- (seen at the s946 three-quarter angle). Tunable in Edit with workspace attribute AUSHT = "dx dy".
do
  local a = workspace:GetAttribute("CLSHT"); local q = {}
  if type(a) == "string" then for w in a:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end end
  local dx, dy = q[1] or CA.SHDX or 0, q[2] or CA.SHDY or 0          -- 0 since the shoulder caps (below) do the job
  CA.SHSINK = {dx, dy}
  local function sink(v, side) return {v[1], v[2], v[3], side * dx, -dy, 0} end
  PX.pockets.rs = sink(PX.pockets.rs, -1); PX.pockets.ls = sink(PX.pockets.ls, 1)
  PX.lean.rs = sink(PX.lean.rs, -1)
end
for k, v in pairs(PX) do CA.POSES[k] = v end
-- the hero's touch keeps the left hand in its pocket (sunk shoulder too)
CA.POSES.heroTouch.ls = {CA.POSES.heroTouch.ls[1], CA.POSES.heroTouch.ls[2], CA.POSES.heroTouch.ls[3], CA.SHSINK[1], -CA.SHSINK[2], 0}

-- ===== the stable boy's face: HeroFaceKit + CLFaces (his own half-lidded set; EditableImages, nothing uploaded) =====
function CA.heroFace(m, name)
  local HF = require(RS:WaitForChild("HeroFaceKit"))
  if not m:GetAttribute("FacePrepped") then pcall(HF.prepareHead, m, m:GetAttribute("Skin") or C(232, 184, 146)); m:SetAttribute("FacePrepped", true) end
  local fh = m:FindFirstChild("FaceHead"); local d = fh and fh:FindFirstChild("face")
  local RSv = game:GetService("RunService")
  if RSv:IsRunning() and RSv:IsServer() then return end     -- EditableImages never replicate: faces are set where they are seen
  local AF = RS:FindFirstChild("CLFaces") and require(RS.CLFaces)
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
    -- Gate B: a real wire rim (a ring of short brass segments), not a solid metal disc over the eye; clear glass so her eyes read
    local cx, cy = sx * s.X * 0.17, s.Y * 0.08
    for i = 0, 11 do
      local a = i * math.pi / 6
      local seg = part(m, "SpecRim", V3(0.088, 0.03, 0.03), CF(), C(200, 160, 70), M.Metal)
      CA.weld(m, "Head", seg, CF(cx + 0.16 * math.cos(a), cy + 0.16 * math.sin(a), -s.Z * 0.52) * ANG(0, 0, a + math.pi / 2))
    end
    local gl = part(m, "SpecGlass", V3(0.02, 0.3, 0.3), CF(), C(226, 232, 240), M.SmoothPlastic, CYLT); gl.Transparency = 0.93; gl.Reflectance = 0; gl.CastShadow = false; CA.weld(m, "Head", gl, CF(cx, cy, -s.Z * 0.53) * ANG(0, rad(90), 0))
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

-- ===== cloth pieces built once in Edit (curved CSG shells, ServerStorage.CLCloth_<name>) =====
function CA.makeCloth(name, castName, spec)
  local SSv = game:GetService("ServerStorage")
  local old = SSv:FindFirstChild("CLCloth_" .. name); if old then old:Destroy() end
  local F = Instance.new("Folder"); F.Name = "CLCloth_" .. name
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

-- ===== exact-fit costume pieces (12-13 reshoot, costume clipping) =====
-- A garment piece is the body part's OWN mesh, inflated by t studs per axis and cut by boxes/cylinders with solid modelling, then welded to
-- that body part. So it follows the body surface exactly: it cannot float off it, leave a gap, or let the body poke through it in any pose.
local function cutPart(sz, cf, shape)
  local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.Size = sz; p.CFrame = cf
  if shape then p.Shape = shape end
  p.Parent = (CA.WORK or workspace)
  return p
end
local function inflate(limb, t)
  local c = limb:Clone(); c:ClearAllChildren(); c.Anchored = true; c.CanCollide = false; c.Transparency = 0
  local tv = typeof(t) == "Vector3" and t or V3(t, t, t)
  c.Size = limb.Size + tv * 2; c.CFrame = limb.CFrame; c.Parent = (CA.WORK or workspace)
  return c
end
-- a box between two limb-local corners a and b (optionally rotated about its centre): {size, cf}
local function box(a, b, rot) local c = (a + b) / 2; return {V3(math.abs(b.X - a.X), math.abs(b.Y - a.Y), math.abs(b.Z - a.Z)), CF(c) * (rot or CF())} end
CA.fbox = box
-- CA.fit(F, probe, limbName, name, col, mat, t, cuts, o): cuts = {{size, limb-local cf, shape?}, ...} (intersected with ALL of them);
-- o.union = {{limbName, t}, ...} more inflated body parts unioned in first; o.sub = cuts subtracted afterwards
function CA.fit(F, probe, limbName, name, col, mat, t, cuts, o)
  o = o or {}
  local limb = probe:FindFirstChild(limbName); if not limb then return nil end
  local WH = o.white and function(p) p.Color = Color3.new(1, 1, 1); if p:IsA("MeshPart") then pcall(function() p.TextureID = "" end) end; return p end or function(p) return p end
  local base = WH(inflate(limb, t))
  if o.union then
    local extra = {}
    for _, u in ipairs(o.union) do extra[#extra + 1] = WH(inflate(probe[u[1]], u[2])) end
    local ok, un = pcall(function() return base:UnionAsync(extra) end)
    for _, e in ipairs(extra) do e:Destroy() end
    if ok and un then un.Parent = (CA.WORK or workspace); base:Destroy(); base = un else warn("fit union fail " .. name .. " " .. tostring(un)) end
  end
  -- one cutter at a time (IntersectAsync with several parts keeps the part inside ANY of them, not inside all of them)
  local res = base
  for _, c in ipairs(cuts) do
    local cp = WH(cutPart(c[1], limb.CFrame * c[2], c[3]))
    local ok, r = pcall(function() return res:IntersectAsync({cp}) end)
    cp:Destroy(); res:Destroy()
    if not (ok and r) then warn("fit fail " .. name .. " " .. tostring(r)); return nil end
    r.Parent = (CA.WORK or workspace); res = r
  end
  if o.sub then
    res.Parent = (CA.WORK or workspace)
    local ss = {}; for _, c in ipairs(o.sub) do ss[#ss + 1] = WH(cutPart(c[1], limb.CFrame * c[2], c[3])) end
    local ok2, r2 = pcall(function() return res:SubtractAsync(ss) end)
    for _, c in ipairs(ss) do c:Destroy() end
    if ok2 and r2 then res:Destroy(); res = r2 end
  end
  -- a true shell: take the body part(s) themselves out of the piece (it looks the same; only the cloth layer is left)
  if o.shell ~= false then
    res.Parent = (CA.WORK or workspace)
    local bodies = {}
    for _, nm in ipairs(o.shellOf or {limbName}) do local b = probe[nm]:Clone(); b:ClearAllChildren(); b.Anchored = true; b.Transparency = 0; WH(b); b.Parent = (CA.WORK or workspace); bodies[#bodies + 1] = b end
    local ok3, r3 = pcall(function() return res:SubtractAsync(bodies) end)
    for _, b in ipairs(bodies) do b:Destroy() end
    if ok3 and r3 then res:Destroy(); res = r3 else warn("fit shell fail " .. name .. " " .. tostring(r3)) end
  end
  res.Name = name; pcall(function() res.UsePartColor = true end); res.Color = col; res.Material = mat
  res.Anchored = true; res.CanCollide = false; res.CanQuery = false; res.CanTouch = false; res.CastShadow = o.shadow ~= false
  pcall(function() res.RenderFidelity = Enum.RenderFidelity.Precise end)
  res:SetAttribute("Limb", limbName); res:SetAttribute("Off", limb.CFrame:ToObjectSpace(res.CFrame))
  res.Parent = F
  return res
end
-- the body surface of a limb along a limb-local line through p: axis "y" = the top surface, "-z" = the front surface, etc.
function CA.surf(limb, p, axis)
  local L = 12
  local sz = (axis == "y" or axis == "-y") and V3(0.03, L, 0.03) or ((axis == "x" or axis == "-x") and V3(L, 0.03, 0.03) or V3(0.03, 0.03, L))
  local c = limb:Clone(); c:ClearAllChildren(); c.Anchored = true; c.Parent = (CA.WORK or workspace)
  local col = cutPart(sz, limb.CFrame * CF(p))
  local ok, r = pcall(function() return c:IntersectAsync({col}) end)
  c:Destroy(); col:Destroy()
  if not (ok and r) then return nil end
  local best
  for _, sx in ipairs({-1, 1}) do for _, sy in ipairs({-1, 1}) do for _, sz2 in ipairs({-1, 1}) do
    local w = r.CFrame * V3(sx * r.Size.X / 2, sy * r.Size.Y / 2, sz2 * r.Size.Z / 2)
    local q = limb.CFrame:PointToObjectSpace(w)
    local v = (axis == "y" and q.Y) or (axis == "-y" and -q.Y) or (axis == "x" and q.X) or (axis == "-x" and -q.X) or (axis == "z" and q.Z) or -q.Z
    if not best or v > best then best = v end
  end end end
  r:Destroy()
  return (axis:sub(1, 1) == "-") and -best or best
end

-- ===== the stable boy: messy chestnut hair, moss-green knit tunic, brown trousers, rust neckerchief, scuffed boots =====
CA.HERO = {moss = C(98, 124, 66), moss2 = C(78, 100, 52), trousers = C(112, 80, 52), rust = C(170, 74, 40), boot = C(74, 50, 34), hair = C(122, 70, 40), skin = C(232, 184, 146),
  rope = C(150, 120, 80), leather = C(150, 104, 62), leather2 = C(120, 80, 46), bootRoll = C(96, 66, 44), scuff = C(122, 96, 74)}
-- the hero's costume pieces, built once in Edit into ServerStorage.CLCloth_Hero (re-run after any change, then save the place)
function CA.buildHeroCloth()
  local H = CA.HERO
  local SSv = game:GetService("ServerStorage")
  local old = SSv:FindFirstChild("CLCloth_Hero"); if old then old:Destroy() end
  local F = Instance.new("Folder"); F.Name = "CLCloth_Hero"
  local P = CA.cast("Hero", "Probe", V3(0, 600, 0), V3(0, 600, -10), (CA.WORK or workspace), {scale = 0.92})
  local FAB, LEA = M.Fabric, M.Leather
  local ut, lt = P.UpperTorso, P.LowerTorso
  local u, l = ut.Size, lt.Size
  local top = u.Y / 2
  local fit = function(...) return CA.fit(F, P, ...) end
  -- (12-13: fillers for the shoulder V -- torso caps, inner sleeve heads, ellipsoids, rest-pose caps -- all rejected; fixed in the pose.)
  -- knit cuffs at the wrists (the sleeves are the arm itself, dyed knit)
  for _, sd in ipairs({"Left", "Right"}) do
    local s = P[sd .. "LowerArm"].Size
    fit(sd .. "LowerArm", "Cuff", H.moss2, FAB, V3(0.045, 0, 0.045), {box(V3(-2, -s.Y / 2 - 0.02, -2), V3(2, -s.Y / 2 + 0.17, 2))})
    fit(sd .. "LowerArm", "CuffRoll", H.moss2, FAB, V3(0.06, 0, 0.06), {box(V3(-2, -s.Y / 2 + 0.1, -2), V3(2, -s.Y / 2 + 0.17, 2))})
  end
  -- the rope belt at the waist: wraps BOTH torso parts (so neither can show through it), welded to the lower torso
  local bY0, bY1 = CA.BELT0 or -0.17, CA.BELT1 or -0.02
  fit("LowerTorso", "Belt", H.rope, FAB, V3(0.055, 0, 0.055), {box(V3(-3, bY0, -3), V3(3, bY1, 3))}, {union = {{"UpperTorso", V3(0.055, 0, 0.055)}}, shellOf = {"LowerTorso", "UpperTorso"}})
  -- the tunic's hem trim at the bottom of the lower torso
  fit("LowerTorso", "Hem", H.moss2, FAB, V3(0.04, 0, 0.04), {box(V3(-3, -l.Y / 2 - 0.05, -3), V3(3, -l.Y / 2 + 0.1, 3))})
  -- a small leather pouch hanging from the belt on his left front hip, with a flap
  fit("LowerTorso", "Pouch", H.leather, LEA, V3(0.1, 0, 0.1), {box(V3(-0.62, -l.Y / 2 + 0.07, -3), V3(-0.3, bY1 + 0.01, -0.05))})   -- ends above the thigh's swing
  fit("LowerTorso", "PouchFlap", H.leather2, LEA, V3(0.118, 0, 0.118), {box(V3(-0.63, bY0 + 0.04, -3), V3(-0.29, bY1 + 0.02, -0.05))})
  -- the rust neckerchief: a band round the base of the neck, a triangle on the chest (right of centre), a knot
  local nk = ut.CFrame:PointToObjectSpace(P.Head.NeckRigAttachment.WorldPosition)
  fit("UpperTorso", "Neckerchief", H.rust, FAB, V3(0.07, 0.05, 0.07), {{V3(1, CA.NECKD or 1.16, CA.NECKD or 1.16), CF(nk.X, top - 0.1, nk.Z) * ANG(0, 0, rad(90)), Enum.PartType.Cylinder}, box(V3(-3, top - 0.24, -3), V3(3, top + 0.3, 3))})
  -- the neckerchief wrapped round the neck itself: fills the space under the rounded head (no floating head), up into the head's base
  local hb0 = ut.CFrame:PointToObjectSpace(P.FaceHead.Position - V3(0, P.FaceHead.Size.Y / 2, 0)).Y
  local nbH0, nbH1 = top - 0.06, math.max(top + 0.02, hb0 + (CA.NECKUP or 0.14))
  local nbD = CA.NECKBAND or 0.72
  local nb = part(F, "NeckBand", V3(nbH1 - nbH0, nbD, nbD), CF(), H.rust, FAB, CYLT); nb.Anchored = true; nb.CanQuery = false; nb.CanTouch = false; nb.CanCollide = false
  nb:SetAttribute("Limb", "UpperTorso"); nb:SetAttribute("Off", CF(nk.X, (nbH0 + nbH1) / 2, nk.Z) * ANG(0, 0, rad(90)))
  local ta = rad(66)
  local apex = V3(u.X * 0.13, top - 0.62, 0)
  fit("UpperTorso", "NeckTri", H.rust, FAB, V3(0.04, 0, 0.04), {
    {V3(4, 4, 4), CF(apex) * ANG(0, 0, ta) * CF(0, 2, 0)}, {V3(4, 4, 4), CF(apex) * ANG(0, 0, -ta) * CF(0, 2, 0)},
    box(V3(-3, top - 0.7, -3), V3(3, top - 0.15, 0))})
  local kz = CA.surf(ut, V3(u.X * 0.17, top - 0.16, 0), "-z") or -u.Z / 2
  local knot = ball(F, "NeckKnot", 0.17, V3(), H.rust, FAB); knot.Anchored = true; knot.CanQuery = false; knot.CanTouch = false; knot.CanCollide = false
  knot:SetAttribute("Limb", "UpperTorso"); knot:SetAttribute("Off", CF(u.X * 0.17, top - 0.16, kz - 0.05))
  -- two knitted patches, flush on the tunic (front lower right, back upper left)
  -- boots: a leather shaft hugging the lower leg, a rolled top, a scuffed toe cap
  for _, sd in ipairs({"Left", "Right"}) do
    local s = P[sd .. "LowerLeg"].Size
    fit(sd .. "LowerLeg", "Boot", H.boot, LEA, V3(0.05, 0, 0.05), {box(V3(-2, -s.Y / 2 - 0.02, -2), V3(2, -s.Y / 2 + 0.5, 2))})
    fit(sd .. "LowerLeg", "BootRoll", H.bootRoll, LEA, V3(0.085, 0, 0.085), {box(V3(-2, -s.Y / 2 + 0.4, -2), V3(2, -s.Y / 2 + 0.54, 2))})
    local f = P[sd .. "Foot"].Size
    fit(sd .. "Foot", "Scuff", H.scuff, LEA, 0.012, {box(V3(-2, 0, -f.Z / 2 - 0.2), V3(2, 2, -f.Z / 2 + 0.3))})
  end
  P:Destroy()
  F.Parent = SSv
  return #F:GetChildren()
end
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
  local function dye(n, col, mat) local p = m:FindFirstChild(n); if p then p.Color = col; p.Material = mat or M.Fabric; if p:IsA("MeshPart") then p.TextureID = ""; pcall(function() p.TextureContent = Content.none end) end end end
  -- 12-13 reshoot: the body IS the garment underneath (so no overlap can ever read as skin): torso and arms knit moss (the tunic and its
  -- sleeves), legs trouser brown, feet boot leather. Hands, neck and face are the only skin.
  dye("UpperTorso", H.moss); dye("LowerTorso", H.moss)
  for _, n in ipairs({"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm"}) do dye(n, H.moss, M.Fabric) end
  -- the hands: this rig RENDERS each hand in its upper arm's colour (the hand's own Color is ignored; tested 12-13: yellow upper arm ->
  -- yellow hand), so with knit sleeves the real hands are hidden for good and a plain skin copy of each hand mesh is welded over it
  for _, n in ipairs({"LeftHand", "RightHand"}) do
    local hd = m:FindFirstChild(n)
    if hd then
      local c = hd:Clone(); c:ClearAllChildren(); c.Name = n .. "Skin"; c.Color = skin; c.Material = M.SmoothPlastic; c.Transparency = 0
      CA.weld(m, n, c, CF())
      hd.Transparency = 1
    end
  end
  for _, n in ipairs({"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg"}) do dye(n, H.trousers) end
  for _, n in ipairs({"LeftFoot", "RightFoot"}) do dye(n, H.boot, M.Leather) end
  local head = m:FindFirstChild("Head"); if head then head.Color = skin end
  -- hair: the house hero's messy hair, dyed chestnut (texture kept)
  for _, a in ipairs(m:GetChildren()) do
    if a:IsA("Accessory") and a.Name:lower():find("hair") then local hd = a:FindFirstChild("Handle"); if hd then hd.Color = H.hair; if hd:IsA("MeshPart") then hd.TextureID = "" ; hd.Material = M.SmoothPlastic end end end
  end
  -- the costume: exact-fit pieces from ServerStorage.CLCloth_Hero (cuffs, rope belt, hem, pouch, neckerchief, patches, boots, hay bits)
  local SSv = game:GetService("ServerStorage")
  if not SSv:FindFirstChild("CLCloth_Hero") then pcall(CA.buildHeroCloth) end
  if not clothFrom(m, "CLCloth_Hero") then warn("CLCast.hero: CLCloth_Hero missing") end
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

-- the prince's gold tabard, fitted (12-13 reshoot): front and back panels on his chest and hips that end at the hip joint (the 12-12 tabard
-- hung 0.5 studs onto his thighs, so his legs went through it whenever he bent or stepped), a darker gold hem, a belt over the waist seam,
-- and the royal crest on his chest. Built for the kid-height prince (CA.prince height 4.81).
function CA.buildTabard(white)
  local SSv = game:GetService("ServerStorage")
  local FN = white and "CLCloth_TabardW" or "CLCloth_Tabard"
  local old = SSv:FindFirstChild(FN); if old then old:Destroy() end
  local F = Instance.new("Folder"); F.Name = FN
  local fit0 = CA.fit
  local fit = white and function(F2, P2, ln, nm, col, mat, t, cuts, o) o = o or {}; o.white = true; return fit0(F2, P2, ln, nm, col, mat, t, cuts, o) end or fit0
  local CA = setmetatable({fit = fit}, {__index = CA})
  local P = CA.cast("Prince", "Probe", V3(0, 600, 0), V3(0, 600, -10), (CA.WORK or workspace), {height = CA.PRINCEH or 4.81})
  local u, l = P.UpperTorso.Size, P.LowerTorso.Size
  local gold, gold2, belt = C(232, 186, 66), C(196, 148, 40), C(120, 70, 40)
  local w = CA.TABW or 0.36
  for _, side in ipairs({-1, 1}) do                                   -- -1 = front (-Z), 1 = back
    local z0, z1 = (side < 0) and -3 or 0, (side < 0) and 0 or 3
    -- the chest panel starts under the belt, so a deep bow cannot push its lower edge into his thighs
    local utY = P.LowerTorso.CFrame:ToObjectSpace(P.UpperTorso.CFrame).Y
    local cut = (CA.PBELT0 or -0.1) + 0.03 - utY
    CA.fit(F, P, "UpperTorso", "Tabard", gold, M.Fabric, V3(0.05, 0, 0.05), {box(V3(-u.X * w, cut, z0), V3(u.X * w, u.Y / 2 - 0.22, z1))})
    CA.fit(F, P, "LowerTorso", "TabardLow", gold, M.Fabric, V3(0.05, 0, 0.05), {box(V3(-u.X * w, -l.Y / 2 - 0.1, z0), V3(u.X * w, l.Y / 2 + 0.1, z1))})
    CA.fit(F, P, "LowerTorso", "TabardHem", gold2, M.Fabric, V3(0.065, 0, 0.065), {box(V3(-u.X * w - 0.02, -l.Y / 2 - 0.1, z0), V3(u.X * w + 0.02, -l.Y / 2 + 0.09, z1))})
  end
  local bY0, bY1 = CA.PBELT0 or -0.1, CA.PBELT1 or 0.06
  CA.fit(F, P, "LowerTorso", "Belt", belt, M.Leather, V3(0.08, 0, 0.08), {box(V3(-3, bY0, -3), V3(3, bY1, 3))}, {union = {{"UpperTorso", V3(0.08, 0, 0.08)}}, shellOf = {"LowerTorso", "UpperTorso"}})
  CA.fit(F, P, "UpperTorso", "TabardCrest", C(150, 30, 40), M.Fabric, V3(0.065, 0, 0.065), {box(V3(-0.17, -u.Y * 0.05 - 0.2, -3), V3(0.17, -u.Y * 0.05 + 0.2, 0))})
  CA.fit(F, P, "UpperTorso", "TabardCrestGold", C(255, 210, 90), M.Foil, V3(0.075, 0, 0.075), {box(V3(-0.06, -u.Y * 0.05 - 0.11, -3), V3(0.06, -u.Y * 0.05 + 0.11, 0))})
  P:Destroy()
  F.Parent = SSv
  return "tabard " .. #F:GetChildren()
end

-- ===== the rest of the cast: exact-fit pieces (12-13 reshoot; built once in Edit, re-run after any change, then save) =====
function CA.buildCastCloth()
  local SSv = game:GetService("ServerStorage")
  local res = {}
  local function folder(name) local old = SSv:FindFirstChild(name); if old then old:Destroy() end; local F = Instance.new("Folder"); F.Name = name; return F end
  -- the blacksmith's daughter: leather glove cuffs fitted round her forearms (the 12-12 cylinders cut into her chest, hands to mouth)
  do
    local F = folder("CLCloth_SmithGloves")
    local P = CA.cast("TownKidBea", "Probe", V3(0, 600, 0), V3(0, 600, -10), (CA.WORK or workspace), {scale = 0.92})
    for _, sd in ipairs({"Left", "Right"}) do
      local sy = P[sd .. "LowerArm"].Size.Y
      CA.fit(F, P, sd .. "LowerArm", "GloveCuff", C(110, 72, 44), M.Leather, V3(0.045, 0, 0.045), {box(V3(-2, -sy / 2 - 0.02, -2), V3(2, -sy / 2 + 0.28, 2))})
    end
    P:Destroy(); F.Parent = SSv; res[#res + 1] = "gloves " .. #F:GetChildren()
  end
  -- the aura-reader: a shawl fitted over her shoulders, chest and back, with its point down her back (the 12-12 block let her forearms through)
  do
    local F = folder("CLCloth_Shawl")
    local P = CA.cast("Grandma", "Probe", V3(0, 600, 0), V3(0, 600, -10), (CA.WORK or workspace), {scale = 0.98})
    local u = P.UpperTorso.Size; local top = u.Y / 2
    local col = C(108, 70, 120)
    CA.fit(F, P, "UpperTorso", "Shawl", col, M.Fabric, V3(0.07, 0.05, 0.07), {box(V3(-3, top - u.Y * (CA.SHAWLY or 0.4), -3), V3(3, top + 0.3, 3))})
    local apex = V3(0, -u.Y * 0.3, 0)
    CA.fit(F, P, "UpperTorso", "ShawlTip", col, M.Fabric, V3(0.075, 0, 0.075), {
      {V3(4, 4, 4), CF(apex) * ANG(0, 0, rad(58)) * CF(0, 2, 0)}, {V3(4, 4, 4), CF(apex) * ANG(0, 0, rad(-58)) * CF(0, 2, 0)},
      box(V3(-3, -u.Y, 0.02), V3(3, top - u.Y * 0.3, 3))})
    P:Destroy(); F.Parent = SSv; res[#res + 1] = "shawl " .. #F:GetChildren()
  end
  if CA.buildTabard then res[#res + 1] = CA.buildTabard(); res[#res + 1] = "W " .. CA.buildTabard(true) end
  return table.concat(res, ", ")
end

-- hide / show his hands (in the pockets)
-- side = "Left" / "Right": only that hand (12-13: the hand that stays in its pocket is hidden in the lean and touch poses)
function CA.handsIn(m, on, side)
  for _, sd in ipairs(side and {side} or {"Left", "Right"}) do
    local h = m:FindFirstChild(sd .. "Hand"); local sk = m:FindFirstChild(sd .. "HandSkin")
    if sk then
      if h then h.Transparency = 1 end
      sk.LocalTransparencyModifier = on and 1 or 0; sk.Transparency = on and 1 or 0
    elseif h then h.LocalTransparencyModifier = on and 1 or 0; h.Transparency = on and 1 or 0 end
  end
end
-- ===== the prince: house Prince scaled to the hero's height, gold tabard (cloth), his short cape kept, a gold circlet =====
function CA.prince(par, pos, face, kidHeight)
  local m = CA.cast("Prince", "Prince", pos, face, par, {height = kidHeight or 5.05})
  local u = sz(m, "UpperTorso")
  local tabOK = clothFrom(m, "CLCloth_Tabard")
  if tabOK then clothFrom(m, "CLCloth_TabardW", true) end
  if not (tabOK or clothFrom(m, "CTTabard")) then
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
  clothFrom(m, "CLCloth_FlourApron")
  -- flour on his cheek and sleeve
  local hh = m:FindFirstChild("Head"); if hh then local fl = K.ell(m, "Flour", V3(0.3, 0.2, 0.1), CF(), C(250, 250, 246), M.SmoothPlastic); fl.Transparency = 0.25; CA.weld(m, "Head", fl, CF(hh.Size.X * 0.28, -hh.Size.Y * 0.1, -hh.Size.Z * 0.48)) end
  local h = m:FindFirstChild("Head")
  if h then local s = h.Size; local cap = K.ell(m, "BakerCap", V3(s.X * 1.15, s.Y * 0.55, s.Z * 1.15), CF(), C(252, 250, 244), M.Fabric); CA.weld(m, "Head", cap, CF(0, s.Y * 0.42, 0.04)) end
  m:SetAttribute("Kid", "baker")
  return m
end
function CA.smithDaughter(par, pos, face)
  local m = CA.cast("TownKidBea", "SmithDaughter", pos, face, par, {scale = 0.92})
  clothFrom(m, "CLCloth_LeatherApron")
  -- leather gloves (the hands themselves dyed leather) with a short cuff, a soot smudge on her cheek
  for _, n in ipairs({"LeftHand", "RightHand"}) do local h = m:FindFirstChild(n); if h then h.Color = C(124, 84, 52); h.Material = M.Leather; if h:IsA("MeshPart") then h.TextureID = "" end end end
  if not clothFrom(m, "CLCloth_SmithGloves") then
    for _, n in ipairs({"LeftLowerArm", "RightLowerArm"}) do local s = sz(m, n); local d = math.min(s.X, s.Z) * 0.95 + 0.06; local g = part(m, "GloveCuff", V3(0.3, d, d), CF(), C(110, 72, 44), M.Leather, CYLT); CA.weld(m, n, g, CF(0, -s.Y * 0.36, 0) * ANG(0, 0, rad(90))) end
  end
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
  -- 12-13 reshoot: no shawl. The 12-12 block shawl let her forearms through; a fitted one sits inside her layered purple dress and pokes
  -- through it in patches. Her dress is the same purple, so she reads the same without it.
  if CA.READERSHAWL then clothFrom(m, "CLCloth_Shawl") end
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
-- ===== 12-13 v3: the fitted cloth has to be rebuilt once per session =====
-- Solid-modelling results on MeshParts keep their geometry only in memory: it is LOST whenever the place is serialized (save_place,
-- the Play copy, a reopen). The saved CLCloth_* pieces then render as white slabs (found 12-13 v3: the Gate A costume never reached Play).
-- So: build them once per session, on the Play server (they replicate to the client) or in an Edit session (stills), before dressing.
function CA.ensureCloth(force)
  if _G.CLClothOK and not force then return "cloth cached" end
  -- in Play the solid modelling works under the SERVER's camera (its contents never replicate), so clients only receive finished pieces
  -- (building in workspace sent large create/remove packets and broke the client's replication on 12-13)
  local RSv = game:GetService("RunService")
  if RSv:IsRunning() and RSv:IsServer() then CA.WORK = workspace.CurrentCamera or workspace end
  local r = {}
  local ok1, e1 = pcall(CA.buildHeroCloth); r[#r + 1] = "hero " .. tostring(ok1 and e1 or ("ERR " .. tostring(e1)))
  local ok2, e2 = pcall(CA.buildCastCloth); r[#r + 1] = "cast " .. tostring(ok2 and e2 or ("ERR " .. tostring(e2)))
  CA.WORK = nil
  _G.CLClothOK = true
  return table.concat(r, " | ")
end


-- ======================================================================================================================
-- ===== "I DREW LEGS ON THE CASTLE" cast (12-14) =====
-- The hero: the house hero with a BLUE tunic (the body IS the garment: torso and arms dyed knit blue, so no skin can show through),
-- dark-blue cuffs, collar band and hem, a leather belt and a chalk pouch, brown trousers, boots; chalk-white dust on both hands and one cheek.
CA.HERO = {moss = C(46, 96, 178), moss2 = C(30, 64, 128), trousers = C(104, 78, 54), rust = C(30, 64, 128), boot = C(74, 50, 34), hair = C(112, 66, 38),
  skin = C(232, 184, 146), rope = C(112, 76, 46), leather = C(150, 104, 62), leather2 = C(120, 80, 46), bootRoll = C(96, 66, 44), scuff = C(122, 96, 74)}
CA.CHALK = C(250, 250, 244)
CA.GOLDCHALK = C(244, 196, 66)
local function dyeP(m, n, col, mat) local p = m:FindFirstChild(n); if p then p.Color = col; p.Material = mat or M.Fabric; if p:IsA("MeshPart") then pcall(function() p.TextureID = "" end); pcall(function() p.TextureContent = Content.none end) end end end
CA.dyeP = dyeP
local function noClothes(m)
  local sh = m:FindFirstChildOfClass("Shirt"); if sh then sh:Destroy() end
  local pn = m:FindFirstChildOfClass("Pants"); if pn then pn:Destroy() end
  local bc = m:FindFirstChildOfClass("BodyColors"); if bc then bc:Destroy() end
end
CA.noClothes = noClothes
-- a stick of chalk (white, or gold for the prince), held in a hand: L studs long
function CA.chalk(par, cf, L, gold, d)
  local col = gold and CA.GOLDCHALK or CA.CHALK
  local p = part(par, gold and "GoldChalk" or "Chalk", V3(L or 0.7, d or 0.2, d or 0.2), cf, col, M.Sand, CYLT)
  p.CastShadow = false
  return p
end
-- weld a chalk stick into a hand (grip at its lower third, pointing along the hand's down axis by default)
function CA.giveChalk(m, hand, L, gold, d)
  local h = m:FindFirstChild(hand or "RightHand"); if not h then return end
  local c = CA.chalk(m, CF(), L, gold, d)
  local Ln = L or 0.7
  CA.weld(m, hand or "RightHand", c, CF(0, -h.Size.Y * 0.35 - Ln * 0.18, -0.05) * ANG(0, 0, rad(90)))
  c.Name = "HeldChalk"
  return c
end
-- a chalk-dust smudge on a body part's surface (a flat translucent white ellipse on the given local face point)
local function smudge(m, limbName, off, size, a)
  local p = K.ell(m, "ChalkDust", size, CF(), C(250, 250, 246), M.SmoothPlastic); p.Transparency = a or 0.3; p.CastShadow = false
  CA.weld(m, limbName, p, off)
  return p
end
function CA.clHero(par, pos, face, o)
  o = o or {}
  local m = CA.hero(par, pos, face, {hay = false, face = o.face})
  -- chalky hands: the skin copies of the hands, tinted toward chalk white
  for _, n in ipairs({"LeftHandSkin", "RightHandSkin"}) do
    local h = m:FindFirstChild(n)
    if h then
      h.Color = CA.HERO.skin; h.Material = M.SmoothPlastic
      local hs = h.Size
      smudge(m, n, CF(hs.X * 0.05, hs.Y * 0.1, hs.Z * 0.42), V3(hs.X * 0.6, hs.Y * 0.4, 0.05), 0.35)
      smudge(m, n, CF(-hs.X * 0.15, -hs.Y * 0.2, -hs.Z * 0.42), V3(hs.X * 0.45, hs.Y * 0.3, 0.05), 0.45)
    end
  end
  -- one chalky cheek (his left cheek, on the face head's front surface)
  local fh = m:FindFirstChild("FaceHead") or m:FindFirstChild("Head")
  if fh then local hs = fh.Size; smudge(m, fh.Name, CF(-hs.X * 0.27, -hs.Y * 0.14, -hs.Z * 0.46) * ANG(0, rad(-28), 0), V3(0.3, 0.17, 0.05), 0.55) end
  if o.chalk ~= false then CA.giveChalk(m, "RightHandSkin", 0.55) end
  m:SetAttribute("IsHero", true)
  return m
end
-- the little sister, about 7: house TownKidBea (two braids), yellow dress (body dyed), a short flared skirt, cream stockings, brown shoes,
-- a stick of white chalk as long as her forearm in her right hand.
function CA.sister(par, pos, face, o)
  o = o or {}
  -- house TownKidBea (two braids), kid-sized: yellow dress (torso and sleeves dyed: no skin can show through), a flared skirt of
  -- twelve thin panels round the hips (the legs swing inside it), cream stockings, brown shoes, skin hand copies, a white collar
  local m = CA.cast("TownKidBea", "Sister", pos, face, par, {height = 3.95})
  noClothes(m)
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d.Name:find(" ") then d:Destroy() end end   -- b3: drop the TownKidBea apron shell
  local Y, Y2 = C(250, 204, 58), C(230, 176, 36)
  local skin = C(238, 190, 156)
  for _, n in ipairs({"UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm"}) do dyeP(m, n, Y) end
  for _, n in ipairs({"LeftLowerArm", "RightLowerArm"}) do dyeP(m, n, skin, M.SmoothPlastic) end
  for _, n in ipairs({"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg"}) do dyeP(m, n, C(246, 240, 226)) end
  for _, n in ipairs({"LeftFoot", "RightFoot"}) do dyeP(m, n, C(120, 72, 44), M.Leather) end
  local hd = m:FindFirstChild("Head"); if hd then hd.Color = skin end
  m:SetAttribute("Skin", skin)
  CA.skinHands(m, skin)
  local l = sz(m, "LowerTorso"); local u = sz(m, "UpperTorso")
  local legL = sz(m, "LeftUpperLeg").Y + sz(m, "LeftLowerLeg").Y
  local ul = sz(m, "LeftUpperLeg")
  CA.aDress(m, u, l, ul, Y, {trim = C(252, 250, 242), inner = Y2})
  local col = part(m, "Collar", V3(0.1, math.max(u.X, u.Z) * 0.6, math.max(u.X, u.Z) * 0.6), CF(), C(252, 250, 242), M.Fabric, CYLT); CA.weld(m, "UpperTorso", col, CF(0, u.Y * 0.47, 0) * ANG(0, 0, rad(90)))
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("SurfaceAppearance") or d:IsA("Decal") and d.Name ~= "face" then d:Destroy() end end
  for _, ac in ipairs(m:GetChildren()) do if ac:IsA("Accessory") then local h = ac:FindFirstChild("Handle"); if h then h.Color = C(150, 92, 46); if h:IsA("MeshPart") then pcall(function() h.TextureID = "" end) end; h.Material = M.SmoothPlastic end end end
  if o.chalk ~= false then CA.giveChalk(m, "RightHandSkin", 1.0, false, 0.21) end
  m:SetAttribute("Kid", "sister")
  return m
end

-- b3: an A-line dress hung from the chest of the UpperTorso (just under the shoulder joints) flaring to the knee: n flat panels on an
-- elliptical ring (fits the boxy torso at the top), a white hem band, an inner ring of darker panels so nothing shows between them
function CA.aDress(m, u, l, ul, col, o)
  o = o or {}
  local n = o.n or 26
  local yTop = u.Y * 0.22
  local len = yTop + u.Y * 0.5 + l.Y + ul.Y * 0.3
  local rx, rz = u.X * 0.52, u.Z * 0.56
  local hemR = math.max(l.X, u.X) * 0.5 * (o.flare or 1.45)
  local dr = hemR - rx
  local at = math.atan(dr / len)
  for layer = 1, 2 do
    local sh = (layer == 2) and 0.94 or 1
    for i = 0, n - 1 do
      local th = (i + (layer == 2 and 0.5 or 0)) * 2 * pi / n
      local sn, cs = math.sin(th), math.cos(th)
      local r = 1 / math.sqrt((sn / rx) ^ 2 + (cs / rz) ^ 2) * sh
      local w = 2 * pi * (r + dr) / n * 1.18
      local L = len / math.cos(at)
      local pnl = part(m, layer == 1 and "Dress" or "DressIn", V3(w, L, 0.08), CF(), layer == 1 and col or (o.inner or col), M.Fabric)
      local off = CF(0, yTop, 0) * ANG(0, th, 0) * CF(0, 0, -r) * ANG(at, 0, 0) * CF(0, -L / 2, 0)
      CA.weld(m, "UpperTorso", pnl, off)
      if layer == 1 and o.trim then
        local tb = part(m, "DressTrim", V3(w * 1.02, L * 0.07, 0.1), CF(), o.trim, M.Fabric)
        CA.weld(m, "UpperTorso", tb, off * CF(0, -L * 0.43, -0.02))
      end
    end
  end
end

-- a skirt / gown of n thin panels round a limb (yTop = limb-local top of the skirt), flared by `tilt`, with a petticoat inside that hides
-- the gaps and anything under it; o.trim = a band colour near the hem
function CA.panelSkirt(m, limbName, yTop, r0, len, tilt, n, col, o)
  o = o or {}
  local a = rad(tilt)
  for i = 0, n - 1 do
    local th = i * 2 * pi / n
    local w = 2 * pi * (r0 + len * math.sin(a)) / n * 1.12
    local pnl = part(m, o.name or "Skirt", V3(w, len, 0.1), CF(), (o.col2 and i % 2 == 1) and o.col2 or col, M.Fabric)
    local off = CF(0, yTop, 0) * ANG(0, th, 0) * CF(0, 0, -r0) * ANG(-a, 0, 0) * CF(0, -len / 2, 0)
    CA.weld(m, limbName, pnl, off)
    if o.trim then
      local tb = part(m, "Trim", V3(w * 1.02, len * 0.08, 0.12), CF(), o.trim, M.Fabric)
      CA.weld(m, limbName, tb, off * CF(0, -len * 0.36, -0.02))
    end
  end
  local pr = r0 * 0.97
  local pt = part(m, "Petticoat", V3(len * 0.55, pr * 2, pr * 2), CF(), o.inner or col, M.Fabric, CYLT)
  CA.weld(m, limbName, pt, CF(0, yTop - len * 0.28, 0) * ANG(0, 0, rad(90)))
end
-- the rig renders each hand in its upper arm's colour: hide the real hands and weld plain skin copies over them
function CA.skinHands(m, skin)
  for _, n in ipairs({"LeftHand", "RightHand"}) do
    local hd = m:FindFirstChild(n)
    if hd and not m:FindFirstChild(n .. "Skin") then
      local c = hd:Clone(); c:ClearAllChildren(); c.Name = n .. "Skin"; c.Color = skin; c.Material = M.SmoothPlastic; c.Transparency = 0
      pcall(function() c.TextureID = "" end)
      CA.weld(m, n, c, CF()); hd.Transparency = 1
    end
  end
end
-- the king: round, red-faced, white nightshirt to the ankles, crown crooked (the house "Golden Crown" re-seated, tipped 18 degrees)
function CA.clKing(par, pos, face, o)
  o = o or {}
  local m = CA.cast("King", "King", pos, face, par, {scale = o.scale or 1})
  CA.noCape(m); noClothes(m)
  local W, W2 = C(248, 246, 238), C(226, 222, 210)
  for _, n in ipairs({"UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg"}) do dyeP(m, n, W) end
  for _, n in ipairs({"LeftFoot", "RightFoot"}) do dyeP(m, n, C(170, 40, 50), M.Fabric) end          -- red slippers
  local red = C(238, 118, 96)
  local hdk = m:FindFirstChild("Head"); if hdk then hdk.Color = red end
  CA.skinHands(m, C(240, 176, 150))
  -- the round belly (a white ellipsoid on the front of both torso parts)
  local u = sz(m, "UpperTorso"); local l = sz(m, "LowerTorso")
  local b = K.ell(m, "Belly", V3(u.X * 1.08, u.Y * 1.05, u.Z * 1.35), CF(), W, M.Fabric); CA.weld(m, "UpperTorso", b, CF(0, -u.Y * 0.32, -u.Z * 0.12))
  -- the nightgown: a long gown to the ankles with a blue hem stripe, a collar with blue trim, four buttons, blue cuffs on the sleeves
  local legL = sz(m, "LeftUpperLeg").Y + sz(m, "LeftLowerLeg").Y
  local BL = C(70, 100, 190)
  CA.panelSkirt(m, "LowerTorso", l.Y * 0.45, math.max(l.X, l.Z) * 0.64, l.Y * 0.95 + legL * 0.98, 8, 26, W, {trim = BL, name = "Gown", inner = W2, col2 = C(150, 180, 236)})
  -- b3: blue pyjama stripes over the belly and chest, and a floppy striped nightcap with a pompom under the crooked crown
  local SB = C(150, 180, 236)
  for k = -2, 2 do local st = part(m, "Stripe", V3(u.X * 0.09, u.Y * 1.0, 0.06), CF(), SB, M.Fabric); CA.weld(m, "UpperTorso", st, CF(k * u.X * 0.22, -u.Y * 0.28, -u.Z * 0.12 - u.Z * 1.35 / 2 * math.cos(k * 0.42) - 0.02)) end
  local hs = sz(m, "Head")
  local hdp = m:FindFirstChild("FaceHead") and "FaceHead" or "Head"
  local capC = {SB, W}
  local prev = CF(0, hs.Y * 0.38, 0.05)
  local seg = {{hs.X * 1.08, hs.Y * 0.42, 0}, {hs.X * 0.82, hs.Y * 0.4, 28}, {hs.X * 0.56, hs.Y * 0.38, 38}, {hs.X * 0.34, hs.Y * 0.36, 40}}
  local cf = prev
  for k, sgm in ipairs(seg) do
    cf = cf * ANG(0, 0, rad(sgm[3]))
    local cp = part(m, "Nightcap", V3(sgm[2], sgm[1], sgm[1]), CF(), capC[(k % 2) + 1], M.Fabric, CYLT)
    CA.weld(m, hdp, cp, cf * CF(0, sgm[2] / 2, 0) * ANG(0, 0, rad(90)))
    cf = cf * CF(0, sgm[2] * 0.9, 0)
  end
  local pp = K.ball(m, "Pompom", hs.X * 0.3, V3(), W, M.Fabric); pp.Anchored = false; CA.weld(m, hdp, pp, cf)
  local cr = part(m, "Collar", V3(0.22, math.max(u.X, u.Z) * 0.66, math.max(u.X, u.Z) * 0.66), CF(), W, M.Fabric, CYLT); CA.weld(m, "UpperTorso", cr, CF(0, u.Y * 0.48, 0) * ANG(0, 0, rad(90)))
  local ct = part(m, "CollarTrim", V3(0.1, math.max(u.X, u.Z) * 0.7, math.max(u.X, u.Z) * 0.7), CF(), BL, M.Fabric, CYLT); CA.weld(m, "UpperTorso", ct, CF(0, u.Y * 0.58, 0) * ANG(0, 0, rad(90)))
  for k = 0, 3 do local bt = K.ball(m, "Button", 0.26, V3(), C(236, 196, 80), M.Foil); bt.Anchored = false; CA.weld(m, "UpperTorso", bt, CF(0, u.Y * (0.3 - k * 0.32), -u.Z * 0.5 - u.Z * 0.35 * (k >= 2 and 1.2 or 0.6))) end
  for _, sd in ipairs({"Left", "Right"}) do
    local la = sz(m, sd .. "LowerArm"); local d = math.max(la.X, la.Z) * 1.18
    local cuff = part(m, "Cuff", V3(0.35, d, d), CF(), BL, M.Fabric, CYLT); CA.weld(m, sd .. "LowerArm", cuff, CF(0, -la.Y * 0.38, 0) * ANG(0, 0, rad(90)))
  end
  -- the crown, crooked
  for _, a in ipairs(m:GetChildren()) do
    if a:IsA("Accessory") and a.Name:lower():find("crown") then
      local h = a:FindFirstChild("Handle"); local wd = h and (h:FindFirstChild("AccessoryWeld") or h:FindFirstChildOfClass("Weld"))
      if wd then wd.C0 = wd.C0 * CF(o.crownX or -0.28, -0.08, 0) * ANG(0, 0, rad(o.crownTilt or 18)) end
      a.Name = "Crown"
    end
  end
  m:SetAttribute("IsKing", true)
  return m
end
-- the prince, a teen: house Prince (kid height), white tunic (body dyed) with the fitted gold tabard, gold circlet, gold chalk
function CA.clPrince(par, pos, face, o)
  o = o or {}
  local m = CA.prince(par, pos, face, o.height or 4.81)
  local sh = m:FindFirstChildOfClass("Shirt"); if sh then sh:Destroy() end
  for _, n in ipairs({"UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm"}) do dyeP(m, n, C(248, 246, 240)) end
  CA.skinHands(m, C(236, 192, 160))
  if o.chalk ~= false then CA.giveChalk(m, "RightHandSkin", 0.8, true, 0.22) end
  return m
end
-- a wooden bucket of water (origin = bottom centre)
function CA.bucket(par, cf, s)
  s = s or 1
  local F = Instance.new("Model"); F.Name = "Bucket"
  local wood = C(146, 100, 58)
  local body = part(F, "Body", V3(1.25 * s, 1.15 * s, 1.15 * s), cf * CF(0, 0.62 * s, 0) * ANG(0, 0, rad(90)), wood, M.Wood, CYLT)
  for _, y in ipairs({0.2, 1.02}) do part(F, "Band", V3(0.12 * s, 1.2 * s, 1.2 * s), cf * CF(0, y * s, 0) * ANG(0, 0, rad(90)), C(70, 66, 64), M.Metal, CYLT) end
  local w = part(F, "Water", V3(0.05, 1.02 * s, 1.02 * s), cf * CF(0, 1.2 * s, 0) * ANG(0, 0, rad(90)), C(90, 170, 210), M.Glass, CYLT); w.Transparency = 0.25
  local hdl = part(F, "Handle", V3(0.08 * s, 0.08 * s, 1.3 * s), cf * CF(0, 1.55 * s, 0) * ANG(0, rad(90), 0), C(60, 56, 54), M.Metal)
  F.PrimaryPart = body; F:SetAttribute("Base", cf)
  F.Parent = par
  return F
end
-- the guards: house guards, a bucket in the right hand
function CA.clGuard(par, i, pos, face, o)
  local names = {"GuardEast", "GuardWest"}
  local m = CA.cast(names[(i - 1) % 2 + 1], "Guard" .. i, pos, face, par, {scale = 0.95})
  m:SetAttribute("Guard", i)
  if not (o and o.bucket == false) then
    local h = m:FindFirstChild("RightHand")
    if h then
      local b = CA.bucket(m, h.CFrame * CF(0, -1.7, 0), 0.85); b.Name = "Bucket"
      for _, p in ipairs(b:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = false; p.Massless = true; local wc = Instance.new("WeldConstraint"); wc.Part0 = h; wc.Part1 = p; wc.Parent = p end end
    end
  end
  return m
end
-- town kids with chalk (bright clothes stay; a stick of chalk each)
CA.KIDS = {"TownKidFinn", "TownKidNell", "TownKidPip", "TownKidBea", "RacerRam", "RacerStag", "RacerLizard", "Brick"}
function CA.clKid(par, i, pos, face, o)
  o = o or {}
  local nm = CA.KIDS[(i - 1) % #CA.KIDS + 1]
  local m = CA.cast(nm, "Kid" .. i, pos, face, par, {height = o.height or (4.2 + (i % 3) * 0.25)})
  CA.noCape(m)
  -- b3: some kid rigs carry Roblox's default yellow skin: recolour it to a real skin tone (the live face reads the Skin attribute)
  local SK = {C(238, 190, 156), C(198, 140, 104), C(150, 100, 70), C(244, 204, 172)}
  local skin = SK[(i - 1) % #SK + 1]
  local yel = false
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") and d.Parent == m and (d.Name == "Head" or d.Name:match("Hand$") or d.Name:match("Arm$")) then
      local c = d.Color
      if c.R > 0.85 and c.G > 0.68 and c.B < 0.35 and c.G < 0.9 then d.Color = skin; d.Material = M.SmoothPlastic; pcall(function() d.TextureID = "" end); yel = true end
    end
  end
  if yel or not m:GetAttribute("Skin") then m:SetAttribute("Skin", skin) end
  if o.chalk ~= false then CA.giveChalk(m, "RightHand", 0.6) end
  m:SetAttribute("Kid", nm)
  return m
end
-- a haystack (origin = ground centre)
function CA.haystack(par, cf, s)
  s = s or 1
  local F = Instance.new("Model"); F.Name = "Haystack"
  local hay, hay2 = C(226, 190, 98), C(200, 160, 70)
  local rng = Random.new(7)
  local base = K.ell(F, "Mound", V3(9 * s, 6 * s, 9 * s), cf * CF(0, 1.6 * s, 0), hay, M.Grass)
  K.tex(base, "thatch", 3, C(255, 236, 190))
  for k = 1, 14 do
    local a = rng:NextNumber(0, 2 * math.pi); local r = rng:NextNumber(1.5, 3.6) * s
    local p = K.ell(F, "Tuft", V3(rng:NextNumber(2, 3.4) * s, rng:NextNumber(1.4, 2.4) * s, rng:NextNumber(2, 3.4) * s), cf * CF(math.cos(a) * r, rng:NextNumber(0.6, 2.8) * s, math.sin(a) * r) * ANG(0, a, rng:NextNumber(-0.3, 0.3)), (k % 3 == 0) and hay2 or hay, M.Grass)
    K.tex(p, "thatch", 3, C(255, 236, 190))
  end
  F.PrimaryPart = base
  F.Parent = par
  return F
end
-- ===== poses for this film (joint frames: shoulder/hip +X forward, elbow +X flex, knee -X flex, neck +X up; right arm +Z = out) =====
local PCL = {
  chalkUp = {neck = {0.15, 0, 0}, waist = {0.05, 0, 0}, rs = {2.55, 0, 0.35}, re = {0.35, 0, 0}, ls = {0.15, 0, -0.18}, le = {0.35, 0, 0}},
  drawLow = {neck = {-0.35, 0, 0}, waist = {-0.35, 0, 0}, rs = {1.25, 0, 0.1}, re = {0.35, 0, 0}, ls = {0.5, 0, -0.2}, le = {0.9, 0, 0}, rh = {1.5, 0, 0.1}, lh = {0.6, 0, -0.1}, rk = {-2.0, 0, 0}, lk = {-1.6, 0, 0}},
  cupHands = {neck = {0.55, 0, 0}, waist = {0.1, 0, 0}, rs = {1.9, 0, -0.55}, re = {1.7, 0, 0}, ls = {1.9, 0, 0.55}, le = {1.7, 0, 0}},
  fourUp = {neck = {0.2, 0, 0}, rs = {2.2, 0, 0.25}, re = {0.6, 0, 0}, ls = {0.12, 0, -0.12}, le = {0.3, 0, 0}},
  handsBack = {neck = {0.1, 0, 0}, rs = {-0.5, 0, -0.28}, re = {1.35, 0, 0}, ls = {-0.5, 0, 0.28}, le = {1.35, 0, 0}},
  whistle = {neck = {0.05, 0, 0}, rs = {1.25, 0, -0.55}, re = {2.35, 0, 0}, ls = {0.1, 0, -0.15}, le = {0.4, 0, 0}},
  armsOut = {neck = {0.2, 0, 0}, rs = {1.4, 0, 1.25}, re = {0.1, 0, 0}, ls = {1.4, 0, -1.25}, le = {0.1, 0, 0}},
  cling = {neck = {-0.1, 0, 0}, waist = {-0.15, 0, 0}, rs = {2.0, 0, -0.35}, re = {1.0, 0, 0}, ls = {1.7, 0, 0.35}, le = {1.1, 0, 0}, rk = {-0.35, 0, 0}, lk = {-0.25, 0, 0}},
  pocketsOutCL = {neck = {-0.3, 0, 0}, rs = {0.45, 0, 0.5}, re = {0.5, 0, 0}, ls = {0.45, 0, -0.5}, le = {0.5, 0, 0}},
  pickUp = {neck = {-0.5, 0, 0}, waist = {-0.6, 0, 0}, rs = {1.3, 0, 0.05}, re = {0.2, 0, 0}, ls = {0.3, 0, -0.2}, le = {0.6, 0, 0}, rh = {1.3, 0, 0}, lh = {0.4, 0, 0}, rk = {-1.6, 0, 0}, lk = {-1.0, 0, 0}},
  swordUp = {neck = {0.12, 0, 0}, waist = {0.05, 0, 0}, rs = {2.3, 0, 0.2}, re = {0.5, 0, 0}, ls = {0.4, 0, -0.35}, le = {0.6, 0, 0}, rh = {0.15, 0, 0}, lh = {-0.15, 0, 0}},
  sweepUp = {neck = {0.45, 0, 0}, waist = {0.15, 0, 0}, rs = {2.9, 0, 0.15}, re = {0.1, 0, 0}, ls = {0.6, 0, -0.5}, le = {0.5, 0, 0}, rh = {0.3, 0, 0}, lh = {-0.35, 0, 0}, lk = {-0.3, 0, 0}},
  cheer = {neck = {0.25, 0, 0}, rs = {2.8, 0, 0.35}, re = {0.2, 0, 0}, ls = {2.8, 0, -0.35}, le = {0.2, 0, 0}},
  gasp = {neck = {0.3, 0, 0}, waist = {-0.05, 0, 0}, rs = {0.5, 0, 0.35}, re = {0.6, 0, 0}, ls = {0.5, 0, -0.35}, le = {0.6, 0, 0}},
  pat = {neck = {-0.1, 0, 0}, rs = {1.5, 0, 0.1}, re = {0.3, 0, 0}, ls = {0.2, 0, -0.2}, le = {0.4, 0, 0}},
  -- the king
  leanOut = {neck = {0.05, 0, 0}, waist = {-0.55, 0, 0}, rs = {1.15, 0, 0.35}, re = {0.5, 0, 0}, ls = {1.15, 0, -0.35}, le = {0.5, 0, 0}},
  shoutFist = {neck = {-0.1, 0, 0}, waist = {-0.45, 0, 0}, rs = {2.5, 0, 0.3}, re = {1.3, 0, 0}, ls = {1.1, 0, -0.35}, le = {0.5, 0, 0}},
  point = {neck = {-0.15, 0, 0}, waist = {-0.4, 0, 0}, rs = {1.25, 0, 0.1}, re = {0.05, 0, 0}, ls = {1.1, 0, -0.35}, le = {0.6, 0, 0}},
  pullCrown = {neck = {0.1, 0, 0}, waist = {-0.3, 0, 0}, rs = {2.5, 0, -0.2}, re = {2.0, 0, 0}, ls = {2.5, 0, 0.2}, le = {2.0, 0, 0}},
  slide = {neck = {0.25, 0, 0}, waist = {-0.2, 0, 0}, rs = {2.6, 0, 0.6}, re = {0.3, 0, 0}, ls = {2.6, 0, -0.6}, le = {0.3, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-0.2, 0, 0}, lk = {-0.2, 0, 0}},
  haySit = {neck = {-0.25, 0, 0}, waist = {-0.1, 0, 0}, rs = {0.4, 0, 0.3}, re = {1.2, 0, 0}, ls = {0.4, 0, -0.3}, le = {1.2, 0, 0}, rh = {1.55, 0, 0.15}, lh = {1.55, 0, -0.15}, rk = {-1.4, 0, 0}, lk = {-1.4, 0, 0}},
  -- the guards
  throwBack = {neck = {0.1, 0, 0}, waist = {0.25, -0.3, 0}, rs = {-0.6, 0, 0.3}, re = {0.4, 0, 0}, ls = {0.9, 0, -0.3}, le = {0.6, 0, 0}, rh = {-0.3, 0, 0}, lh = {0.4, 0, 0}, lk = {-0.3, 0, 0}},
  throwFwd = {neck = {0.1, 0, 0}, waist = {-0.35, 0.3, 0}, rs = {2.1, 0, 0.2}, re = {0.2, 0, 0}, ls = {0.5, 0, -0.3}, le = {0.6, 0, 0}, rh = {0.5, 0, 0}, lh = {-0.4, 0, 0}, rk = {-0.4, 0, 0}},
  carry = {rs = {0.15, 0, 0.15}, re = {0.2, 0, 0}, ls = {0.3, 0, -0.15}, le = {0.8, 0, 0}},
  smug = {neck = {0.2, 0, 0}, rs = {0.1, 0, 0.2}, re = {1.6, 0, 0}, ls = {0.1, 0, -0.2}, le = {1.6, 0, 0}},
  armsCrossed = {neck = {0.15, 0, 0}, rs = {0.45, 0, -0.5}, re = {1.95, 0, 0}, ls = {0.4, 0, 0.5}, le = {1.95, 0, 0}},
}
for k, v in pairs(PCL) do CA.POSES[k] = v end

return CA
