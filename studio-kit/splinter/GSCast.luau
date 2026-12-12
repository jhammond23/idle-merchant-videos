-- ReplicatedStorage.GSCast (Claude, 12-11): the cast of "I PULLED OUT A GIANT'S SPLINTER" (from FFCast): house Cast clones, dressed, posed with Motor6D transforms
-- (works in Edit for stills; in Play the shot libs drive the same joints through Motion.over).
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("GSCommon"):Clone())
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

-- ===== costumes (from FFCast) =====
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

function CA.beard(m)
  local h = m:FindFirstChild("Head"); if not h then return end
  local s = h.Size
  for i = 0, 3 do local b = ball(m, "Beard", s.X * (0.75 - i * 0.12), V3(), C(244, 244, 240), M.Fabric); weld(m, "Head", b, CF(0, -s.Y * 0.35 - i * s.Y * 0.28, -s.Z * 0.32 + i * 0.05)) end
end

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

function CA.headband(m, col)
  local h = m:FindFirstChild("Head"); if not h then return end
  local b = part(m, "Headband", V3(h.Size.X * 1.04, 0.25, h.Size.Z * 1.04), CF(), col, M.Fabric)
  weld(m, "Head", b, CF(0, h.Size.Y * 0.28, 0))
end

function CA.finger(m, side)
  local hand = m:FindFirstChild((side or "Right") .. "Hand"); if not hand then return end
  local hs = hand.Size
  local skin = (m:FindFirstChild("Head") and m.Head.Color) or hand.Color
  local f = part(m, "IndexFinger", V3(hs.X * 0.28, hs.Y * 0.75, hs.Z * 0.3), CF(), skin, M.SmoothPlastic)
  weld(m, (side or "Right") .. "Hand", f, CF(0, -hs.Y * 0.75, -hs.Z * 0.12))
end


-- ===== GS poses =====
CA.POSES.heave = {waist = {0.32, 0, 0}, neck = {0.4, 0, 0}, rs = {2.65, 0, 0.12}, ls = {2.65, 0, -0.12}, re = {0.35, 0, 0}, le = {0.35, 0, 0}, rh = {-0.35, 0, 0.1}, lh = {0.35, 0, -0.1}, rk = {-0.25, 0, 0}, lk = {-0.5, 0, 0}}
CA.POSES.hang = {neck = {0.45, 0, 0}, rs = {3.05, 0, 0.1}, ls = {3.05, 0, -0.1}, re = {0.1, 0, 0}, le = {0.15, 0, 0}, rh = {0.35, 0, 0.12}, lh = {-0.25, 0, -0.12}, rk = {-0.6, 0, 0}, lk = {-0.25, 0, 0}}
CA.POSES.hugstone = {waist = {-0.35, 0, 0}, neck = {-0.1, 0, 0}, rs = {1.35, 0, -0.45}, ls = {1.35, 0, 0.45}, re = {1.0, 0, 0}, le = {1.0, 0, 0}, rh = {0.25, 0, 0.1}, lh = {-0.15, 0, -0.1}, rk = {-0.35, 0, 0}}
CA.POSES.carry = {waist = {0.28, 0, 0}, neck = {-0.05, 0, 0}, rs = {1.05, 0, -0.42}, ls = {1.05, 0, 0.42}, re = {1.25, 0, 0}, le = {1.25, 0, 0}, rh = {0.35, 0, 0.12}, lh = {-0.2, 0, -0.12}, rk = {-0.45, 0, 0}, lk = {-0.25, 0, 0}}
CA.POSES.shout = {waist = {-0.25, 0, 0}, neck = {0.45, 0, 0}, rs = {2.5, 0, 0.35}, re = {0.6, 0, 0}, ls = {0.55, 0, -0.35}, le = {1.4, 0, 0}}
CA.POSES.palms = {neck = {-0.25, 0, 0}, rs = {1.15, 0, -0.18}, ls = {1.15, 0, 0.18}, re = {0.55, 0, 0}, le = {0.55, 0, 0}}
CA.POSES.lookup = {neck = {0.55, 0, 0}, waist = {0.1, 0, 0}, rs = {0.2, 0, 0.2}, ls = {0.2, 0, -0.2}}
CA.POSES.puzzle = {neck = {0.45, 0.25, 0.1}, rs = {0.55, 0, 0.35}, re = {2.0, 0, 0}, ls = {0.1, 0, -0.15}}
CA.POSES.cool = {neck = {0.05, -0.15, 0}, rs = {0.35, 0, 0.12}, ls = {0.35, 0, -0.12}, re = {0.25, 0, 0}, le = {0.25, 0, 0}, rh = {0.05, 0, 0.18}, lh = {-0.05, 0, -0.18}}
CA.POSES.gulp = {neck = {-0.2, 0, 0}, waist = {0.1, 0, 0}, rs = {0.7, 0, 0.5}, re = {1.9, 0, 0}, ls = {0.55, 0, -0.35}, le = {1.4, 0, 0}}
CA.POSES.tug = {waist = {0.5, 0, 0}, neck = {0.15, 0, 0}, rs = {1.2, 0, 0.1}, ls = {1.2, 0, -0.1}, re = {0.4, 0, 0}, le = {0.4, 0, 0}, rh = {-0.6, 0, 0.1}, lh = {0.6, 0, -0.1}, rk = {-0.2, 0, 0}, lk = {-0.9, 0, 0}}

-- generic FK pose for any rig (horses: root part "Root"); spec keys are Motor6D names
function CA.poseRig(m, spec, rootName)
  local rots = {}
  for k, v in pairs(spec) do rots[k] = ANG(v[1] or 0, v[2] or 0, v[3] or 0) end
  if game:GetService("RunService"):IsRunning() then
    for _, d in ipairs(m:GetDescendants()) do if d:IsA("Motor6D") and rots[d.Name] then d.Transform = rots[d.Name] end end
    return
  end
  local list = {}
  for _, d in ipairs(m:GetDescendants()) do
    if d:IsA("Motor6D") and d.Part0 and d.Part1 then
      local rest = d:GetAttribute("RestRel"); if not rest then rest = d.Part0.CFrame:ToObjectSpace(d.Part1.CFrame); d:SetAttribute("RestRel", rest) end
      list[#list + 1] = {j = d, p0 = d.Part0, p1 = d.Part1, J0 = d.C0, rest = rest}; d.Enabled = false
    end
  end
  local root = m:FindFirstChild(rootName or "Root")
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
  -- carry the welded / unjointed parts with their joint parent
  for _, p in ipairs(order) do p.CFrame = newCF[p] end
end

-- ===== the main characters =====
local LINEN, LINEN2, ROPE = C(196, 170, 128), C(170, 142, 104), C(200, 172, 120)
-- the quarry kid: skinny, dusty linen tunic, rope-wrapped hands, a rust rag headband, dust on everything
function CA.kid(par, pos, face)
  local m = CA.cast("Hero", "QuarryKid", pos, face, par, {scale = 0.92})
  CA.noCape(m)
  local u = sz(m, "UpperTorso"); local l = sz(m, "LowerTorso")
  local tun = part(m, "Tunic", V3(u.X + 0.14, u.Y + 0.05, u.Z + 0.14), CF(), LINEN, M.Fabric); weld(m, "UpperTorso", tun, CF(0, -0.02, 0))
  local sk = part(m, "TunicSkirt", V3(l.X + 0.22, l.Y * 1.9, l.Z + 0.22), CF(), LINEN, M.Fabric); weld(m, "LowerTorso", sk, CF(0, -l.Y * 0.35, 0))
  local hem = part(m, "TunicHem", V3(l.X + 0.26, 0.18, l.Z + 0.26), CF(), LINEN2, M.Fabric); weld(m, "LowerTorso", hem, CF(0, -l.Y * 1.28, 0))
  local nk = part(m, "TunicNeck", V3(u.X * 0.4, 0.16, 0.1), CF(), LINEN2, M.Fabric); weld(m, "UpperTorso", nk, CF(0, u.Y * 0.42, -(u.Z / 2 + 0.08)))
  for _, a in ipairs({"LeftUpperArm", "RightUpperArm"}) do local s = sz(m, a); local sl = part(m, "Sleeve", V3(s.X + 0.12, s.Y * 0.62, s.Z + 0.12), CF(), LINEN, M.Fabric); weld(m, a, sl, CF(0, s.Y * 0.18, 0)) end
  -- dust patches on the tunic
  local rng = Random.new(5)
  for i = 1, 6 do local d = part(m, "Dust", V3(rng:NextNumber(0.4, 0.8), rng:NextNumber(0.3, 0.6), 0.05), CF(), C(214, 196, 164), M.Fabric); weld(m, (i % 2 == 0) and "UpperTorso" or "LowerTorso", d, CF(rng:NextNumber(-0.5, 0.5), rng:NextNumber(-0.4, 0.4), -(u.Z / 2 + 0.12))) end
  CA.ropeBelt(m, ROPE)
  -- rope-wrapped hands (three turns on each hand and wrist)
  for _, h in ipairs({"LeftHand", "RightHand"}) do
    local s = sz(m, h)
    for k = 0, 2 do
      local r = part(m, "HandRope", V3(s.X + 0.14, 0.16, s.Z + 0.14), CF(), ROPE, M.Fabric)
      weld(m, h, r, CF(0, s.Y * (0.3 - k * 0.28), 0) * ANG(0, 0, (k - 1) * 0.25))
    end
  end
  CA.headband(m, C(178, 74, 46))
  m:SetAttribute("IsKid", true)
  return m
end
-- the king: house King + a coin bucket on his left hand
function CA.coinBucket(par, cf, fill)
  local b = K.model("CoinBucket", par)
  local wood, gold = C(120, 78, 44), C(226, 186, 70)
  local body = part(b, "Bucket", V3(2.1, 2.2, 2.2), cf * ANG(0, 0, rad(90)), wood, M.WoodPlanks, Enum.PartType.Cylinder)
  for k = -1, 1, 2 do part(b, "Band", V3(0.2, 2.3, 2.3), cf * CF(0, k * 0.65, 0) * ANG(0, 0, rad(90)), gold, M.Metal, Enum.PartType.Cylinder) end
  for k = 1, 10 do
    local rr = Random.new(k * 7)
    part(b, "Coin", V3(0.12, 0.62, 0.62), cf * CF(rr:NextNumber(-0.55, 0.55), 1.05 + (fill or 1) * rr:NextNumber(0, 0.4), rr:NextNumber(-0.55, 0.55)) * ANG(rr:NextNumber(-0.8, 0.8), 0, rad(90) + rr:NextNumber(-0.5, 0.5)), C(240, 196, 64), M.Metal, Enum.PartType.Cylinder)
  end
  local hd = part(b, "Handle", V3(0.12, 2.6, 0.12), cf * CF(0, 1.4, 0), C(60, 58, 62), M.Metal)
  return b
end
function CA.king(par, pos, face, o)
  o = o or {}
  local m = CA.cast("King", "King", pos, face, par)
  if o.bucket ~= false then
    local hand = m:FindFirstChild("LeftHand")
    if hand then
      local b = CA.coinBucket(m, hand.CFrame * CF(0, -1.6, -0.2), 1)
      for _, p in ipairs(b:GetChildren()) do p.Anchored = false; p.Massless = true; local w = Instance.new("WeldConstraint"); w.Part0 = hand; w.Part1 = p; w.Parent = p end
    end
  end
  return m
end
function CA.prince(par, pos, face)
  local m = CA.cast("Prince", "Prince", pos, face, par)
  CA.noCape(m)
  CA.tabard(m, C(226, 186, 70), C(176, 30, 40))
  return m
end
-- the blacksmith: big, leather apron; bootsOff = grey wool socks (his boots are a world prop)
function CA.smith(par, pos, face, bootsOff)
  local m = CA.cast("Blacksmith", "Blacksmith", pos, face, par, {scale = 1.2})
  local u = sz(m, "UpperTorso"); local l = sz(m, "LowerTorso")
  local ap = part(m, "Apron", V3(u.X * 0.86, u.Y * 0.95, 0.1), CF(), C(92, 58, 34), M.Leather); weld(m, "UpperTorso", ap, CF(0, -u.Y * 0.08, -(u.Z / 2 + 0.07)))
  local ap2 = part(m, "ApronSkirt", V3(l.X * 0.95, l.Y * 2.6, 0.1), CF(), C(92, 58, 34), M.Leather); weld(m, "LowerTorso", ap2, CF(0, -l.Y * 0.9, -(l.Z / 2 + 0.08)))
  local st = part(m, "ApronStrap", V3(u.X * 1.05, 0.25, u.Z * 1.1), CF(), C(70, 44, 26), M.Leather); weld(m, "UpperTorso", st, CF(0, -u.Y * 0.2, 0))
  if bootsOff then
    for _, f in ipairs({"LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg"}) do
      local p = m:FindFirstChild(f)
      if p then
        local s = p.Size
        local sock = part(m, "Sock", s + V3(0.08, f:find("Foot") and 0.06 or -s.Y * 0.4, 0.08), CF(), C(190, 186, 176), M.Fabric)
        weld(m, f, sock, CF(0, f:find("Foot") and 0 or -s.Y * 0.2, 0))
      end
    end
    for _, a in ipairs(m:GetChildren()) do if a:IsA("Accessory") and a.Name:lower():find("boot") then a:Destroy() end end
  end
  return m
end
-- a warhorse in the prince's team; sit = 0 standing .. 1 sat on its rump
function CA.horse(par, pos, face, sit, seed)
  local src = game.ServerStorage.CreatureLib:FindFirstChild("Warhorse"); if not src then return nil end
  local m = src:Clone(); m.Name = "Horse"
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = (d.Name == "Root"); d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end end
  local cf, szb = m:GetBoundingBox()
  local root = m:FindFirstChild("Root")
  local hgt = root.Position.Y - (cf.Y - szb.Y / 2)
  local d = V3(face.X - pos.X, 0, face.Z - pos.Z).Unit
  local s = sit or 0
  m:PivotTo(CFrame.lookAt(pos + V3(0, hgt - 2.1 * s, 0), pos + V3(0, hgt - 2.1 * s, 0) + d) * root.CFrame:ToObjectSpace(m:GetPivot()))
  m.Parent = par
  if s > 0 then
    CA.poseRig(m, {Body = {0.55 * s, 0, 0}, HindL = {1.25 * s, 0, 0}, HindR = {1.25 * s, 0, 0}, HindLKnee = {-1.9 * s, 0, 0}, HindRKnee = {-1.9 * s, 0, 0},
      HindLFoot = {0.9 * s, 0, 0}, HindRFoot = {0.9 * s, 0, 0}, FrontL = {-0.5 * s, 0, 0}, FrontR = {-0.5 * s, 0, 0}, Neck = {-0.25 * s, 0, 0}, Tail = {-0.6 * s, 0, 0}}, "Root")
  end
  return m
end

-- ===== crowds =====
CA.TOWN = {"Farmer", "Grandma", "Bard", "Baker", "Merchant", "TownKidFinn", "TownKidNell", "TownKidBea", "TownKidPip", "Mira", "Farmer", "Merchant", "TownKidFinn", "Grandma", "Herald", "Brick"}
local CAPS = {C(176, 40, 44), C(32, 52, 96), C(214, 160, 40), C(60, 110, 70), C(120, 70, 50), C(200, 200, 196)}
function CA.dress(m, rng)
  local h = m:FindFirstChild("Head"); if not h then return end
  local hasHat = false
  for _, c in ipairs(m:GetChildren()) do if c:IsA("Accessory") then local ok, t = pcall(function() return c.AccessoryType end); if ok and t == Enum.AccessoryType.Hat then hasHat = true end end end
  if not hasHat and rng:NextNumber() < 0.35 then
    local s = h.Size
    local col = CAPS[rng:NextInteger(1, #CAPS)]
    local cap = ell(m, "Cap", V3(s.X * 1.08, s.Y * 0.55, s.Z * 1.08), col, M.Fabric)
    weld(m, "Head", cap, CF(0, s.Y * 0.38, 0.02))
  end
  if rng:NextNumber() < 0.3 then
    local u = sz(m, "UpperTorso")
    local nk = part(m, "Scarf", V3(u.X * 0.7, 0.3, u.Z * 1.08), CF(), CAPS[rng:NextInteger(1, #CAPS)], M.Fabric)
    weld(m, "UpperTorso", nk, CF(0, u.Y * 0.45, 0))
  end
end
-- spots = {{pos, face, scale?}}; o = {poses = {...}, face = "...", seed}
function CA.crowd(par, spots, o)
  o = o or {}
  local rng = Random.new(o.seed or 11)
  local out = {}
  for i, s in ipairs(spots) do
    local nm = (o.names or CA.TOWN)[rng:NextInteger(1, #(o.names or CA.TOWN))]
    local ok, m = pcall(CA.cast, nm, (o.prefix or "Town") .. i, s[1], s[2], par, {scale = s[3] or 1})
    if ok and m then
      CA.dress(m, rng)
      m:SetAttribute("Seed", rng:NextNumber(0, 10)); m:SetAttribute("Base", s[1])
      if o.poses then CA.pose(m, CA.POSES[o.poses[rng:NextInteger(1, #o.poses)]] or {}) end
      if o.face then CA.face(m, o.face) end
      out[#out + 1] = m
    end
    if i % 10 == 0 then task.wait() end
  end
  return out
end
-- re-pose an existing crowd (persistent world crowd) for a still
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
