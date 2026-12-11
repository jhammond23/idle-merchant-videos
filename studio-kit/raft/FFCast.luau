-- ReplicatedStorage.FFCast (Claude, 12-11): the cast of "FISH FOOD": house Cast clones, dressed for the story, posed with Motor6D transforms
-- (works in Edit for stills; in Play the shot libs drive the same joints through Motion.over).
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("FFCommon"):Clone())
local CA = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad = math.rad
local M = Enum.Material
local part, ball = K.part, K.ball

function CA.cast(name, as, pos, face, par, o)
  o = o or {}
  local src = SS.Cast:FindFirstChild(name) or workspace.Bank.Cast:FindFirstChild(name)
  local m = src:Clone(); m.Name = as or name
  if o.scale and o.scale ~= 1 then m:ScaleTo(m:GetScale() * o.scale) end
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
-- re-place a cast member (feet at pos, facing face)
function CA.place(m, pos, face)
  local hip = m:GetAttribute("Hip") or 3
  local d = V3(face.X - pos.X, 0, face.Z - pos.Z); if d.Magnitude < 0.01 then d = V3(0, 0, -1) end
  local p0 = pos + V3(0, hip, 0)
  m:PivotTo(CFrame.lookAt(p0, p0 + d))
end

local function weld(m, limbName, p, off)
  local limb = m:FindFirstChild(limbName, true); if not limb then p:Destroy(); return nil end
  p.CFrame = limb.CFrame * off
  p.Anchored = false; p.Massless = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
  local w = Instance.new("WeldConstraint"); w.Part0 = limb; w.Part1 = p; w.Parent = p; p.Parent = m
  return p
end
CA.weld = weld
-- ellipsoid (non-uniform sphere): a block with a Sphere SpecialMesh that fills the part
local function ell(par, name, size, col, mat)
  local p = part(par, name, size, CF(), col, mat)
  local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = p
  return p
end
CA.ell = ell
local function sz(m, n) local p = m:FindFirstChild(n); return p and p.Size or V3(2, 2, 1) end

-- ===== poses (Motor6D.Transform) =====
local J = {neck = "Neck", waist = "Waist", ls = "LeftShoulder", rs = "RightShoulder", le = "LeftElbow", re = "RightElbow", lh = "LeftHip", rh = "RightHip", lk = "LeftKnee", rk = "RightKnee", lw = "LeftWrist", rw = "RightWrist"}
local RunSvc = game:GetService("RunService")
-- joints: AnimationConstraint (Attachment0 on the parent part) or Motor6D. In Play we set Transform;
-- in Edit (no physics) we solve forward kinematics from the root and write part CFrames directly.
local function joints(m)
  local list = {}
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
      list[#list + 1] = {j = d, p0 = d.Attachment0.Parent, p1 = d.Attachment1.Parent, a0 = d.Attachment0, a1 = d.Attachment1}
    elseif d:IsA("Motor6D") and d.Part0 and d.Part1 then
      list[#list + 1] = {j = d, p0 = d.Part0, p1 = d.Part1}
    end
  end
  return list
end
local RunSvc = game:GetService("RunService")
-- Play: joint.Transform. Edit (no solver): disable the joints (so CFrame writes do not drag the whole rig) and place every limb by FK from its stored rest offset.
function CA.pose(m, spec)
  local rots = {}
  for k, v in pairs(spec) do rots[J[k] or k] = ANG(v[1] or 0, v[2] or 0, v[3] or 0) end
  if RunSvc:IsRunning() then
    for _, d in ipairs(m:GetDescendants()) do
      if (d:IsA("AnimationConstraint") or d:IsA("Motor6D")) and rots[d.Name] then d.Transform = rots[d.Name] end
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
  laugh = {neck = {0.35, 0, 0}, waist = {0.18, 0, 0}, rs = {1.4, 0, 0.2}, re = {0.3, 0, 0}, ls = {0.35, 0, -0.5}, le = {1.4, 0, 0}},
  laugh2 = {neck = {0.45, 0.2, 0.1}, waist = {0.25, 0.1, 0}, rs = {0.3, 0, 0.6}, re = {1.6, 0, 0}, ls = {0.3, 0, -0.6}, le = {1.6, 0, 0}},
  point = {neck = {0.1, 0, 0}, rs = {1.55, 0, 0.05}, re = {0.05, 0, 0}, ls = {0.1, 0, -0.1}},
  cheer = {neck = {0.2, 0, 0}, rs = {2.9, 0, 0.3}, ls = {2.9, 0, -0.3}, re = {0.2, 0, 0}, le = {0.2, 0, 0}},
  gasp = {neck = {0.15, 0, 0}, waist = {-0.1, 0, 0}, rs = {1.0, 0, 0.5}, re = {1.9, 0, 0}, ls = {1.0, 0, -0.5}, le = {1.9, 0, 0}},
  hug = {neck = {-0.35, 0, 0}, waist = {-0.25, 0, 0}, rs = {0.9, 0, 0.5}, re = {1.2, 0, 0}, ls = {0.9, 0, -0.5}, le = {1.2, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.2, 0, 0}, lk = {-2.2, 0, 0}},
  hugup = {neck = {-0.45, 0, 0}, waist = {0.2, 0, 0}, rs = {0.9, 0, 0.5}, re = {1.2, 0, 0}, ls = {0.9, 0, -0.5}, le = {1.2, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.2, 0, 0}, lk = {-2.2, 0, 0}},
  sitlook = {neck = {0.3, 0, 0}, rh = {1.5, 0, 0.12}, lh = {1.5, 0, -0.12}, rk = {-1.5, 0, 0}, lk = {-1.5, 0, 0}, rs = {0.2, 0, 0.15}, ls = {0.2, 0, -0.15}},
  hero = {neck = {-0.05, 0, 0}, rs = {0.15, 0, 0.35}, ls = {0.15, 0, -0.35}, rh = {0, 0, 0.12}, lh = {0, 0, -0.12}},
  arms = {neck = {0.05, 0, 0}, rs = {0.6, 0, 1.0}, re = {1.7, 0, 0}, ls = {0.6, 0, -1.0}, le = {1.7, 0, 0}},
  balance = {neck = {-0.1, 0, 0.1}, waist = {0, 0, 0.18}, rs = {0.1, 0, 1.45}, ls = {0.1, 0, -1.6}, rh = {0.2, 0, 0.25}, lh = {-0.25, 0, -0.2}, lk = {-0.3, 0, 0}},
  kick = {waist = {0.1, 0, 0}, rh = {1.25, 0, 0}, rk = {-0.15, 0, 0}, lh = {-0.25, 0, 0}, rs = {-0.4, 0, 0.3}, ls = {0.7, 0, -0.3}, neck = {-0.2, 0, 0}},
  carve = {neck = {-0.55, 0, 0}, waist = {-0.6, 0, 0}, rh = {1.0, 0, 0.1}, lh = {1.0, 0, -0.1}, rk = {-1.6, 0, 0}, lk = {-1.6, 0, 0}, rs = {1.2, 0, 0.1}, re = {0.6, 0, 0}, ls = {0.9, 0, -0.2}, le = {0.9, 0, 0}},
  recoil = {neck = {0.2, 0, 0}, waist = {0.3, 0, 0}, rs = {1.5, 0, 0.1}, re = {0.1, 0, 0}, ls = {0.6, 0, -0.6}, le = {1.2, 0, 0}, lh = {-0.3, 0, 0}, rh = {0.3, 0, 0}},
  kinglaugh = {neck = {0.22, 0.15, 0}, waist = {0.12, 0.1, 0}, rs = {1.25, 0, 0.15}, re = {0.2, 0, 0}, ls = {0.35, 0, -0.45}, le = {1.5, 0, 0}},
  frozen = {neck = {0.4, 0, 0}, waist = {0.2, 0, 0}, rs = {0.5, 0, 0.4}, re = {1.6, 0, 0}, ls = {0.5, 0, -0.4}, le = {1.6, 0, 0}},
}
function CA.face(m, name)
  local S = require(RS:WaitForChild("ShotCore"))
  pcall(S.face, m, name)
end
function CA.heroFace(m, name)
  local HF = require(RS:WaitForChild("HeroFaceKit"))
  if not m:GetAttribute("FacePrepped") then pcall(HF.prepareHead, m); m:SetAttribute("FacePrepped", true) end
  pcall(HF.set, m, name)
end

-- anchor every part (posed Edit-mode actors survive a Play session that way)
function CA.freeze(m) for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end end
-- pale (the captain "went white")
function CA.pale(m, x)
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") and (d.Name == "Head" or d.Name:find("Hand") or d.Name:find("Arm") and not d:GetAttribute("Costume")) then
      local c = d.Color; if c.R > c.B * 1.1 then d.Color = c:Lerp(Color3.fromRGB(236, 232, 226), x or 0.45) end
    end
  end
end
CA.POSES.kickhard = {waist = {-0.15, 0, 0}, rh = {1.45, 0, 0}, rk = {-0.1, 0, 0}, lh = {-0.35, 0, 0}, lk = {-0.2, 0, 0}, rs = {-0.6, 0, 0.4}, ls = {0.9, 0, -0.4}, le = {0.6, 0, 0}, neck = {-0.15, 0, 0}}
CA.POSES.carve2 = {neck = {-0.5, 0, 0}, waist = {-0.55, 0, 0}, rh = {1.25, 0, 0.12}, lh = {1.25, 0, -0.12}, rk = {-2.0, 0, 0}, lk = {-2.0, 0, 0}, rs = {0.9, 0, 0.15}, re = {0.9, 0, 0}, ls = {0.7, 0, -0.3}, le = {1.2, 0, 0}}
CA.POSES.pointup = {neck = {0.25, 0, 0}, waist = {0.12, 0, 0}, rs = {2.5, 0, 0.1}, re = {0.1, 0, 0}, ls = {0.5, 0, -0.5}, le = {1.4, 0, 0}, lh = {0.25, 0, 0}, rh = {-0.15, 0, 0}}
CA.POSES.tumble = {neck = {0.4, 0, 0}, waist = {0.3, 0, 0.3}, rs = {2.6, 0, 0.6}, ls = {2.2, 0, -0.9}, re = {0.5, 0, 0}, le = {0.4, 0, 0}, rh = {0.9, 0, 0.4}, lh = {-0.4, 0, -0.5}, rk = {-1.2, 0, 0}, lk = {-0.3, 0, 0}}
CA.POSES.kinglean = {waist = {-0.62, 0.1, 0}, neck = {0.75, 0.08, 0}, rs = {1.3, 0, 0.35}, re = {0.5, 0, 0}, ls = {1.2, 0, -0.45}, le = {1.0, 0, 0}}
CA.POSES.calm = {neck = {0.02, 0.12, 0}, rs = {0.1, 0, 0.12}, ls = {0.1, 0, -0.12}}

-- ===== costumes =====
local PATCH = {C(150, 70, 60), C(90, 120, 150), C(170, 140, 90), C(110, 130, 80), C(200, 180, 140)}
function CA.patches(m, seed)
  local rng = Random.new(seed or 3)
  for _, limb in ipairs(CA.PATCHLIMBS or {"LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg"}) do
    local s = sz(m, limb)
    for i = 1, (limb == "UpperTorso") and 3 or 1 do
      local face = rng:NextNumber() < 0.6 and -1 or 1
      local p = part(m, "Patch", V3(s.X * rng:NextNumber(0.25, 0.4), s.Y * rng:NextNumber(0.2, 0.35), 0.06), CF(), PATCH[rng:NextInteger(1, #PATCH)], M.Fabric)
      weld(m, limb, p, CF(s.X * rng:NextNumber(-0.25, 0.25), s.Y * rng:NextNumber(-0.25, 0.25), face * (s.Z / 2 + 0.03)) * ANG(0, 0, rng:NextNumber(-0.3, 0.3)))
    end
  end
end
function CA.ropeBelt(m, col)
  local s = sz(m, "LowerTorso")
  local b = part(m, "RopeBelt", V3(s.X * 1.06, 0.35, s.Z * 1.12), CF(), col or C(196, 166, 110), M.Fabric)
  weld(m, "LowerTorso", b, CF(0, s.Y * 0.32, 0))
  local k = ball(m, "Knot", 0.45, V3(), col or C(196, 166, 110), M.Fabric)
  weld(m, "LowerTorso", k, CF(s.X * 0.25, s.Y * 0.2, -s.Z * 0.58))
  for i = 1, 2 do local t = part(m, "RopeEnd", V3(0.14, 0.9, 0.14), CF(), col or C(196, 166, 110), M.Fabric); weld(m, "LowerTorso", t, CF(s.X * 0.25 + (i - 1.5) * 0.2, s.Y * -0.25, -s.Z * 0.6) * ANG(0, 0, (i - 1.5) * 0.4)) end
end
function CA.shellPauldron(m)
  local s = sz(m, "LeftUpperArm")
  for i = 0, 4 do
    local p = ball(m, "Shell", (s.X * 1.6) - i * 0.18, V3(), C(250, 226, 214):Lerp(C(240, 170, 160), i * 0.15), M.SmoothPlastic)
    p.Reflectance = 0.1
    weld(m, "LeftUpperArm", p, CF(-0.1 - i * 0.05, s.Y * 0.38 + i * 0.06, 0) * ANG(0, 0, rad(-20 - i * 8)))
  end
  for i = -2, 2 do local r = part(m, "ShellRib", V3(0.12, 0.12, s.Z * 1.6), CF(), C(236, 190, 170), M.SmoothPlastic); weld(m, "LeftUpperArm", r, CF(-0.15 + i * 0.22, s.Y * 0.55 + math.abs(i) * -0.08, 0)) end
end
function CA.sash(m, text)
  local s = sz(m, "UpperTorso")
  local sh = part(m, "Sash", V3(s.X * 0.42, s.Y * 1.45, 0.08), CF(), C(30, 110, 160), M.Fabric)
  weld(m, "UpperTorso", sh, CF(0, 0, -s.Z / 2 - 0.05) * ANG(0, 0, rad(38)))
  local back = part(m, "SashBack", V3(s.X * 0.42, s.Y * 1.45, 0.08), CF(), C(30, 110, 160), M.Fabric)
  weld(m, "UpperTorso", back, CF(0, 0, s.Z / 2 + 0.05) * ANG(0, 0, rad(-38)))
  if text then
    local g, t = K.label(sh, Enum.NormalId.Front, text, {font = Enum.Font.Bangers, col = C(255, 230, 90), stroke = C(20, 20, 30), strokeT = 0.3, ppu = 120})
    t.Rotation = -90
  end
end
function CA.tabard(m, col, trim)
  for _, f in ipairs({-1, 1}) do
    local s = sz(m, "UpperTorso")
    local t = part(m, "Tabard", V3(s.X * 0.86, s.Y * 1.55, 0.08), CF(), col, M.Fabric)
    weld(m, "UpperTorso", t, CF(0, -s.Y * 0.28, f * (s.Z / 2 + 0.06)))
    local tr = part(m, "TabardTrim", V3(s.X * 0.9, 0.18, 0.1), CF(), trim, M.Fabric)
    weld(m, "UpperTorso", tr, CF(0, -s.Y * 1.04, f * (s.Z / 2 + 0.07)))
    local st = part(m, "TabardStar", V3(0.7, 0.7, 0.05), CF(), trim, M.Fabric)
    weld(m, "UpperTorso", st, CF(0, s.Y * 0.05, f * (s.Z / 2 + 0.11)) * ANG(0, 0, rad(45)))
  end
end
function CA.coat(m)
  local navy, gold = C(28, 44, 96), C(230, 186, 70)
  local s = sz(m, "UpperTorso"); local l = sz(m, "LowerTorso")
  for _, sx in ipairs({-1, 1}) do
    local p = part(m, "CoatFront", V3(s.X * 0.52, s.Y * 1.15, 0.12), CF(), navy, M.Fabric)
    weld(m, "UpperTorso", p, CF(sx * s.X * 0.26, -s.Y * 0.05, -s.Z / 2 - 0.07))
    local tail = part(m, "CoatTail", V3(l.X * 0.55, l.Y * 3.2, 0.14), CF(), navy, M.Fabric)
    weld(m, "LowerTorso", tail, CF(sx * l.X * 0.3, -l.Y * 1.3, l.Z / 2 + 0.08) * ANG(rad(-6), 0, 0))
    local ep = part(m, "Epaulette", V3(s.X * 0.36, 0.25, s.Z * 0.9), CF(), gold, M.Fabric)
    weld(m, "UpperTorso", ep, CF(sx * s.X * 0.48, s.Y * 0.5, 0))
    for i = 0, 6 do local f = part(m, "Fringe", V3(0.08, 0.5, 0.08), CF(), gold, M.Fabric); weld(m, "UpperTorso", f, CF(sx * (s.X * 0.62), s.Y * 0.38, -s.Z * 0.4 + i * s.Z * 0.13)) end
  end
  local back = part(m, "CoatBack", V3(s.X * 1.06, s.Y * 1.1, 0.12), CF(), navy, M.Fabric)
  weld(m, "UpperTorso", back, CF(0, 0, s.Z / 2 + 0.07))
  for i = 0, 3 do local b = ball(m, "Button", 0.3, V3(), gold, M.Metal); weld(m, "UpperTorso", b, CF(-0.25, s.Y * 0.35 - i * s.Y * 0.25, -s.Z / 2 - 0.15)) end
  for _, arm in ipairs({"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm"}) do
    local a = sz(m, arm)
    local sl = part(m, "Sleeve", a + V3(0.12, 0.02, 0.12), CF(), navy, M.Fabric)
    weld(m, arm, sl, CF())
    if arm:find("Lower") then local c = part(m, "Cuff", V3(a.X + 0.2, 0.3, a.Z + 0.2), CF(), gold, M.Fabric); weld(m, arm, c, CF(0, -a.Y * 0.4, 0)) end
  end
end
function CA.tricorn(m)
  local h = m:FindFirstChild("Head"); if not h then return end
  local s = h.Size
  for _, a in pairs(m:GetChildren()) do if a:IsA("Accessory") and (a.Name:lower():find("hat") or a.Name:lower():find("helm") or a.Name:lower():find("crown")) then a:Destroy() end end
  local navy, gold = C(24, 32, 70), C(230, 186, 70)
  local crown = part(m, "HatCrown", V3(s.X * 1.05, s.Y * 0.55, s.Z * 1.05), CF(), navy, M.Fabric)
  weld(m, "Head", crown, CF(0, s.Y * 0.62, 0))
  for i = 0, 2 do
    local a = rad(i * 120)
    local br = part(m, "HatBrim", V3(s.X * 1.35, s.Y * 0.42, 0.18), CF(), navy, M.Fabric)
    weld(m, "Head", br, CF(0, s.Y * 0.5, 0) * ANG(0, a, 0) * CF(0, 0, -s.Z * 0.62) * ANG(rad(-25), 0, 0))
    local tr = part(m, "HatTrim", V3(s.X * 1.37, 0.08, 0.2), CF(), gold, M.Fabric)
    weld(m, "Head", tr, CF(0, s.Y * 0.5, 0) * ANG(0, a, 0) * CF(0, s.Y * 0.2, -s.Z * 0.66) * ANG(rad(-25), 0, 0))
  end
  local fe = part(m, "HatFeather", V3(0.25, s.Y * 1.2, 0.5), CF(), C(250, 250, 250), M.Fabric)
  weld(m, "Head", fe, CF(s.X * 0.35, s.Y * 1.0, s.Z * 0.2) * ANG(rad(-30), 0, rad(-20)))
end
function CA.nail(m)
  local n = part(m, "Nail", V3(0.18, 1.4, 0.18), CF(), C(120, 120, 128), M.Metal)
  weld(m, "RightHand", n, CF(0, -0.6, -0.3) * ANG(rad(70), 0, 0))
  local hd = part(m, "NailHead", V3(0.45, 0.12, 0.45), CF(), C(110, 110, 118), M.Metal)
  weld(m, "RightHand", hd, CF(0, -0.6, -0.3) * ANG(rad(70), 0, 0) * CF(0, 0.7, 0))
end
function CA.shellNecklace(m, seed)
  local s = sz(m, "UpperTorso")
  local rng = Random.new(seed or 1)
  for i = -3, 3 do
    local b = ball(m, "ShellBead", 0.28, V3(), ({C(250, 230, 220), C(240, 170, 150), C(120, 200, 210)})[(i + 4) % 3 + 1], M.SmoothPlastic)
    weld(m, "UpperTorso", b, CF(i * s.X * 0.08, s.Y * 0.42 - math.abs(i) * 0.06 - 0.25, -s.Z / 2 - 0.08))
  end
end
function CA.headband(m, col)
  local h = m:FindFirstChild("Head"); if not h then return end
  local b = part(m, "Headband", V3(h.Size.X * 1.04, 0.25, h.Size.Z * 1.04), CF(), col, M.Fabric)
  weld(m, "Head", b, CF(0, h.Size.Y * 0.28, 0))
end
function CA.beard(m)
  local h = m:FindFirstChild("Head"); if not h then return end
  local s = h.Size
  for i = 0, 3 do local b = ball(m, "Beard", s.X * (0.75 - i * 0.12), V3(), C(244, 244, 240), M.Fabric); weld(m, "Head", b, CF(0, -s.Y * 0.35 - i * s.Y * 0.28, -s.Z * 0.32 + i * 0.05)) end
end

-- ===== the main characters =====
function CA.noCape(m)
  for _, a in ipairs(m:GetChildren()) do
    if a:IsA("Accessory") then
      local n = a.Name:lower()
      local back = false; pcall(function() back = (a.AccessoryType == Enum.AccessoryType.Back) end)
      local h = a:FindFirstChild("Handle"); local att = h and h:FindFirstChildOfClass("Attachment")
      if back or n:find("cape") or n:find("cloak") or n:find("coat") or (att and att.Name:find("Back")) then a:Destroy() end
    end
  end
end
function CA.heroKid(par, pos, face) local m = CA.cast("Hero", "HeroKid", pos, face, par, {scale = 0.92}); CA.noCape(m); CA.patches(m, 7); CA.ropeBelt(m); return m end
function CA.heroOld(par, pos, face)
  local m = CA.cast("Hero", "HeroOld", pos, face, par, {scale = 1.18})
  CA.ropeBelt(m, C(170, 140, 90)); CA.shellPauldron(m); CA.sash(m, "FISH FOOD")
  return m
end
function CA.captainSon(par, pos, face) local m = CA.cast("TownKidPip", "CaptainSon", pos, face, par); CA.tabard(m, C(34, 70, 160), C(236, 196, 80)); CA.nail(m); return m end
-- the grown captain's tailored long coat (lapels, collar, double row of gold buttons, belt with buckle, gold epaulettes, long skirts, cuffs)
function CA.coat2(m)
  local navy, navy2, gold, white, leather = C(26, 40, 92), C(40, 58, 124), C(232, 188, 72), C(240, 236, 226), C(70, 44, 26)
  local u = sz(m, "UpperTorso"); local l = sz(m, "LowerTorso")
  -- body of the coat: a shell slightly bigger than the torso
  local sh = part(m, "CoatBody", V3(u.X + 0.16, u.Y + 0.06, u.Z + 0.16), CF(), navy, M.Fabric)
  weld(m, "UpperTorso", sh, CF(0, 0.02, 0))
  local wa = part(m, "CoatWaist", V3(l.X + 0.18, l.Y + 0.04, l.Z + 0.18), CF(), navy, M.Fabric)
  weld(m, "LowerTorso", wa, CF())
  -- white waistcoat showing in the V between the lapels
  local wc = part(m, "Waistcoat", V3(u.X * 0.34, u.Y * 0.62, 0.06), CF(), white, M.Fabric)
  weld(m, "UpperTorso", wc, CF(0, u.Y * 0.18, -(u.Z / 2 + 0.1)))
  for _, sx in ipairs({-1, 1}) do
    -- lapel: a turned-back wedge from the shoulder down to the chest, lighter blue, gold piping
    local lp = part(m, "Lapel", V3(u.X * 0.2, u.Y * 0.66, 0.08), CF(), navy2, M.Fabric)
    weld(m, "UpperTorso", lp, CF(sx * u.X * 0.2, u.Y * 0.16, -(u.Z / 2 + 0.13)) * ANG(0, 0, rad(sx * 16)))
    local pip = part(m, "LapelPiping", V3(0.06, u.Y * 0.66, 0.09), CF(), gold, M.Fabric)
    weld(m, "UpperTorso", pip, CF(sx * u.X * 0.3, u.Y * 0.16, -(u.Z / 2 + 0.14)) * ANG(0, 0, rad(sx * 16)))
    -- standing collar
    local col = part(m, "Collar", V3(u.X * 0.32, 0.34, u.Z * 0.5), CF(), navy2, M.Fabric)
    weld(m, "UpperTorso", col, CF(sx * u.X * 0.22, u.Y * 0.56, 0.05) * ANG(0, 0, rad(-sx * 12)))
    -- double row of gold buttons
    for i = 0, 3 do local b = ball(m, "Button", 0.24, V3(), gold, M.Metal); weld(m, "UpperTorso", b, CF(sx * u.X * 0.2, u.Y * 0.08 - i * u.Y * 0.17, -(u.Z / 2 + 0.17))) end
    -- epaulette: a gold pad with a fringe hanging off the shoulder
    local ep = part(m, "Epaulette", V3(u.X * 0.34, 0.22, u.Z * 0.95), CF(), gold, M.Metal)
    weld(m, "UpperTorso", ep, CF(sx * u.X * 0.46, u.Y * 0.53, 0))
    local epb = ell(m, "EpauletteBoss", V3(0.5, 0.26, 0.5), gold, M.Metal)
    weld(m, "UpperTorso", epb, CF(sx * u.X * 0.5, u.Y * 0.6, 0))
    for i = 0, 7 do local f = part(m, "Fringe", V3(0.07, 0.55, 0.07), CF(), gold, M.Fabric); weld(m, "UpperTorso", f, CF(sx * (u.X * 0.64), u.Y * 0.34, -u.Z * 0.42 + i * u.Z * 0.12)) end
    -- long skirts: front panel split, back panel, down to the knee
    local sk = part(m, "CoatSkirt", V3(l.X * 0.5, l.Y * 3.4, 0.12), CF(), navy, M.Fabric)
    weld(m, "LowerTorso", sk, CF(sx * l.X * 0.27, -l.Y * 1.45, -(l.Z / 2 + 0.1)) * ANG(rad(4), 0, rad(sx * 3)))
    local skb = part(m, "CoatSkirtBack", V3(l.X * 0.52, l.Y * 3.6, 0.12), CF(), navy, M.Fabric)
    weld(m, "LowerTorso", skb, CF(sx * l.X * 0.27, -l.Y * 1.5, l.Z / 2 + 0.1) * ANG(rad(-6), 0, rad(sx * 3)))
    local sks = part(m, "CoatSkirtSide", V3(0.12, l.Y * 3.4, l.Z + 0.2), CF(), navy, M.Fabric)
    weld(m, "LowerTorso", sks, CF(sx * (l.X / 2 + 0.12), -l.Y * 1.45, 0) * ANG(0, 0, rad(sx * 4)))
    local hem = part(m, "SkirtHem", V3(l.X * 0.5, 0.12, 0.14), CF(), gold, M.Fabric)
    weld(m, "LowerTorso", hem, CF(sx * l.X * 0.27, -l.Y * 3.1, -(l.Z / 2 + 0.17)) * ANG(rad(4), 0, rad(sx * 3)))
  end
  -- belt with a gold buckle over the coat
  local belt = part(m, "Belt", V3(l.X + 0.3, 0.32, l.Z + 0.3), CF(), leather, M.Leather)
  weld(m, "LowerTorso", belt, CF(0, l.Y * 0.36, 0))
  local bk = part(m, "Buckle", V3(0.5, 0.42, 0.08), CF(), gold, M.Metal)
  weld(m, "LowerTorso", bk, CF(0, l.Y * 0.36, -(l.Z / 2 + 0.2)))
  local bki = part(m, "BuckleIn", V3(0.3, 0.24, 0.09), CF(), leather, M.Leather)
  weld(m, "LowerTorso", bki, CF(0, l.Y * 0.36, -(l.Z / 2 + 0.21)))
  -- sleeves with big gold cuffs
  for _, arm in ipairs({"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm"}) do
    local a = sz(m, arm)
    local sl = part(m, "Sleeve", a + V3(0.14, 0.02, 0.14), CF(), navy, M.Fabric)
    weld(m, arm, sl, CF())
    if arm:find("Lower") then
      local c = part(m, "Cuff", V3(a.X + 0.26, 0.42, a.Z + 0.26), CF(), navy2, M.Fabric); weld(m, arm, c, CF(0, -a.Y * 0.32, 0))
      local ct = part(m, "CuffTrim", V3(a.X + 0.28, 0.08, a.Z + 0.28), CF(), gold, M.Fabric); weld(m, arm, ct, CF(0, -a.Y * 0.15, 0))
    end
  end
end
-- a real tricorn: low round crown, three brims turned UP, a point at the front, gold edging and a cockade
function CA.tricorn2(m)
  local h = m:FindFirstChild("Head"); if not h then return end
  local s = h.Size
  local navy, gold = C(20, 26, 58), C(232, 188, 72)
  local crown = part(m, "HatCrown", V3(s.Y * 0.42, s.X * 0.98, s.Z * 0.98), CF(), navy, M.Fabric, Enum.PartType.Cylinder)
  weld(m, "Head", crown, CF(0, s.Y * 0.6, 0.02) * ANG(0, 0, rad(90)))
  local top = ell(m, "HatTop", V3(s.X * 0.98, s.Y * 0.32, s.Z * 0.98), navy, M.Fabric)
  weld(m, "Head", top, CF(0, s.Y * 0.8, 0.02))
  -- triangle corners (top view): front point, back-left, back-right; each brim is a side of the triangle, turned up
  local R = s.X * 0.8
  local P = {V3(0, 0, -R * 1.12), V3(-R * 0.98, 0, R * 0.62), V3(R * 0.98, 0, R * 0.62)}
  for i = 1, 3 do
    local a, b = P[i], P[i % 3 + 1]
    local mid = (a + b) / 2; local len = (b - a).Magnitude
    local out = V3(mid.X, 0, mid.Z).Unit
    local cfb = CFrame.lookAt(V3(0, s.Y * 0.5, 0) + mid, V3(0, s.Y * 0.5, 0) + mid + (b - a)) -- Z along the side
    local br = part(m, "HatBrim", V3(0.16, s.Y * 0.62, len + 0.3), CF(), navy, M.Fabric)
    -- tilt up: rotate about the side axis so the brim leans outward ~25 deg from vertical
    local sideCF = cfb * ANG(0, 0, 0)
    local lean = (sideCF.RightVector:Dot(out) > 0) and rad(25) or rad(-25)
    weld(m, "Head", br, sideCF * ANG(0, 0, -lean) * CF(0, s.Y * 0.22, 0))
    local tr = part(m, "HatEdge", V3(0.2, 0.1, len + 0.34), CF(), gold, M.Metal)
    weld(m, "Head", tr, sideCF * ANG(0, 0, -lean) * CF(0, s.Y * 0.53, 0))
  end
  -- cockade on the left front brim
  local ck = part(m, "Cockade", V3(0.1, 0.5, 0.5), CF(), C(240, 240, 240), M.Fabric, Enum.PartType.Cylinder)
  weld(m, "Head", ck, CF(-R * 0.5, s.Y * 0.95, -R * 0.35) * ANG(0, rad(-30), 0))
  local ckc = part(m, "CockadeC", V3(0.12, 0.24, 0.24), CF(), gold, M.Metal, Enum.PartType.Cylinder)
  weld(m, "Head", ckc, CF(-R * 0.5, s.Y * 0.95, -R * 0.37) * ANG(0, rad(-30), 0))
end
-- sideburns in the hair colour (same black as the boy's hair)
function CA.sideburns(m, col)
  local h = m:FindFirstChild("Head"); if not h then return end
  local s = h.Size
  for _, sx in ipairs({-1, 1}) do
    local sb = part(m, "Sideburn", V3(0.12, s.Y * 0.36, s.Z * 0.2), CF(), col or C(28, 22, 20), M.Fabric)
    weld(m, "Head", sb, CF(sx * (s.X / 2 + 0.02), s.Y * 0.0, -s.Z * 0.12))
  end
end
-- an index finger sticking out of the right hand (the house hands are open mittens)
function CA.finger(m, side)
  local hand = m:FindFirstChild((side or "Right") .. "Hand"); if not hand then return end
  local hs = hand.Size
  local skin = (m:FindFirstChild("Head") and m.Head.Color) or hand.Color
  local f = part(m, "IndexFinger", V3(hs.X * 0.28, hs.Y * 0.75, hs.Z * 0.3), CF(), skin, M.SmoothPlastic)
  weld(m, (side or "Right") .. "Hand", f, CF(0, -hs.Y * 0.75, -hs.Z * 0.12))
end
function CA.captain(par, pos, face)
  local m = CA.cast("TownKidPip", "Captain", pos, face, par, {scale = 1.22})
  -- grown up: the boyhood green cap gives way to the tricorn; the pouch goes under the coat
  for _, c in ipairs(m:GetChildren()) do if c:IsA("Accessory") then local ok, t = pcall(function() return c.AccessoryType end); if ok and (t == Enum.AccessoryType.Hat or t == Enum.AccessoryType.Waist) then c:Destroy() end end end
  CA.coat2(m); CA.tricorn2(m); CA.sideburns(m); CA.finger(m, "Right")
  return m
end
function CA.king(par, pos, face) return CA.cast("King", "King", pos, face, par) end
function CA.oldRider(par, pos, face) local m = CA.cast("OldSage", "FirstExile", pos, face, par); CA.beard(m); CA.ropeBelt(m); return m end

-- crowd: n people around points pts (list of {pos, face}) with pose names and faces
-- townsfolk, fishermen and kids only (no wizards, witches, knights, guards or royals in the harbor crowd)
CA.TOWN = {"Farmer", "Grandma", "Bard", "Baker", "Blacksmith", "Merchant", "TownKidFinn", "TownKidNell", "TownKidBea", "Mira", "CaptainMax", "Farmer", "Merchant", "TownKidFinn", "TownKidBea", "Grandma"}
local KNIT = {C(176, 40, 44), C(32, 52, 96), C(214, 160, 40), C(60, 110, 70), C(120, 70, 50), C(200, 200, 196)}
-- fisherman dressing: knit watch cap, yellow sou'wester or a neckerchief (only on heads without a hat)
function CA.fisher(m, rng)
  local h = m:FindFirstChild("Head"); if not h then return end
  local hasHat = false
  for _, c in ipairs(m:GetChildren()) do if c:IsA("Accessory") then local ok, t = pcall(function() return c.AccessoryType end); if ok and t == Enum.AccessoryType.Hat then hasHat = true end end end
  local s = h.Size
  local r = rng:NextNumber()
  if not hasHat and r < 0.45 then
    local col = KNIT[rng:NextInteger(1, #KNIT)]
    local cap = ell(m, "KnitCap", V3(s.X * 1.08, s.Y * 0.62, s.Z * 1.08), col, M.Fabric)
    weld(m, "Head", cap, CF(0, s.Y * 0.36, 0.02))
    local cuff = part(m, "KnitCuff", V3(0.3, s.X * 1.1, s.Z * 1.1), CF(), col:Lerp(C(0, 0, 0), 0.15), M.Fabric, Enum.PartType.Cylinder)
    weld(m, "Head", cuff, CF(0, s.Y * 0.24, 0.02) * ANG(0, 0, rad(90)))
  elseif not hasHat and r < 0.6 then
    local y = C(236, 196, 40)
    local cr = part(m, "SouWester", V3(s.Y * 0.5, s.X * 1.05, s.Z * 1.05), CF(), y, M.SmoothPlastic, Enum.PartType.Cylinder)
    weld(m, "Head", cr, CF(0, s.Y * 0.42, 0) * ANG(0, 0, rad(90)))
    local br = part(m, "SouBrim", V3(0.12, s.X * 1.75, s.Z * 1.9), CF(), y, M.SmoothPlastic, Enum.PartType.Cylinder)
    weld(m, "Head", br, CF(0, s.Y * 0.22, 0.12) * ANG(rad(-8), 0, rad(90)))
  end
  if rng:NextNumber() < 0.35 then
    local u = sz(m, "UpperTorso")
    local nk = part(m, "Neckerchief", V3(u.X * 0.7, 0.3, u.Z * 1.08), CF(), KNIT[rng:NextInteger(1, #KNIT)], M.Fabric)
    weld(m, "UpperTorso", nk, CF(0, u.Y * 0.45, 0))
  end
end
-- unposed townsfolk (for Play: Motion animates them). spots = {{pos, face}} ; returns the list
function CA.townsfolk(par, spots, o)
  o = o or {}
  local rng = Random.new(o.seed or 11)
  local out = {}
  for i, sp in ipairs(spots) do
    local nm = (o.names or CA.TOWN)[rng:NextInteger(1, #(o.names or CA.TOWN))]
    local ok, m = pcall(CA.cast, nm, (o.prefix or "Town") .. i, sp[1], sp[2], par, {scale = sp[3] or 1})
    if ok and m then
      if o.fisher ~= false then CA.fisher(m, rng) end
      m:SetAttribute("Seed", rng:NextNumber(0, 10)); m:SetAttribute("Base", sp[1])
      out[#out + 1] = m
    end
    if i % 10 == 0 then task.wait() end
  end
  return out
end
function CA.crowd(par, spots, o)
  o = o or {}
  local rng = Random.new(o.seed or 11)
  local out = {}
  for i, s in ipairs(spots) do
    local nm = CA.TOWN[rng:NextInteger(1, #CA.TOWN)]
    local ok, m = pcall(CA.cast, nm, "Town" .. i, s[1], s[2], par)
    if ok and m then
      local pz = o.poses or {"laugh", "laugh2", "point", "laugh"}
      CA.pose(m, CA.POSES[pz[rng:NextInteger(1, #pz)]])
      CA.face(m, o.face or "laugh")
      out[#out + 1] = m
    end
    if i % 12 == 0 then task.wait() end
  end
  return out
end
function CA.islanders(par, spots, o)
  o = o or {}
  local rng = Random.new(o.seed or 21)
  local out = {}
  local names = {"TownKidFinn", "TownKidNell", "TownKidBea", "TownKidPip", "Hero", "Mira", "Prince", "Princess", "Brick", "Bard", "Farmer", "Merchant", "Bandit", "Herald", "Grandma"}
  for i, s in ipairs(spots) do
    local nm = names[rng:NextInteger(1, #names)]
    local ok, m = pcall(CA.cast, nm, "Islander" .. i, s[1], s[2], par, {scale = s[3] or 1})
    if ok and m then
      CA.ropeBelt(m, ({C(196, 166, 110), C(120, 200, 200), C(240, 150, 120)})[rng:NextInteger(1, 3)])
      if rng:NextNumber() < 0.6 then CA.shellNecklace(m, i) end
      if rng:NextNumber() < 0.5 then CA.headband(m, ({C(30, 150, 170), C(230, 90, 70), C(250, 200, 60), C(120, 80, 170)})[rng:NextInteger(1, 4)]) end
      local pz = o.poses or {"cheer", "arms", "hero", "point"}
      CA.pose(m, CA.POSES[pz[rng:NextInteger(1, #pz)]])
      CA.face(m, o.face or "smile")
      out[#out + 1] = m
    end
    if i % 12 == 0 then task.wait() end
  end
  return out
end
return CA
