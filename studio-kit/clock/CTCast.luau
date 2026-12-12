-- ReplicatedStorage.CTCast (Claude, 12-12): the cast of "I FROZE THE WHOLE TOWN" (house Cast clones, dressed, posed with Motor6D transforms;
-- FK in Edit for stills). The sweeper kid, the prince (kid-sized), the young king, the blacksmith, the townsfolk, and their props.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("CTCommon"):Clone())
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

-- ===== the kid's face: HeroFaceKit faces + his own freckles (a second decal, EditableImage, nothing uploaded) =====
local FRECKLES
local function freckleImage()
  if FRECKLES then return FRECKLES end
  local ok, img = pcall(function() return game:GetService("AssetService"):CreateEditableImage({Size = Vector2.new(512, 512)}) end)
  if not ok or not img then return nil end
  local rng = Random.new(5)
  for _, cx in ipairs({158, 354}) do
    for i = 1, 13 do
      local x = cx + rng:NextNumber(-44, 44); local y = 262 + rng:NextNumber(-18, 22) - math.abs(x - cx) * 0.18
      img:DrawCircle(Vector2.new(x, y), rng:NextNumber(3.6, 5.6), C(176, 104, 62), 0.18, Enum.ImageCombineType.BlendSourceOver)
    end
  end
  for i = 1, 5 do img:DrawCircle(Vector2.new(256 + rng:NextNumber(-22, 22), 248 + rng:NextNumber(-10, 6)), rng:NextNumber(3, 4.4), C(176, 104, 62), 0.25, Enum.ImageCombineType.BlendSourceOver) end
  FRECKLES = img
  return img
end
function CA.heroFace(m, name)
  local HF = require(RS:WaitForChild("HeroFaceKit"))
  if not m:GetAttribute("FacePrepped") then pcall(HF.prepareHead, m, C(240, 192, 156)); m:SetAttribute("FacePrepped", true) end
  pcall(HF.set, m, name)
  local fh = m:FindFirstChild("FaceHead")
  -- the freckles are an EditableImage, which never replicates: build them where they are seen (Edit, or the Play client),
  -- never on the Play server (a server-made decal shows as a magenta checkerboard on the client)
  local RSv = game:GetService("RunService")
  local isServer = RSv:IsRunning() and RSv:IsServer()
  local old = fh and fh:FindFirstChild("freckles")
  if old and RSv:IsRunning() and RSv:IsClient() and not old:GetAttribute("Local") then old:Destroy(); old = nil end
  if fh and not old and not isServer then
    local img = freckleImage()
    if img then local d = Instance.new("Decal"); d.Name = "freckles"; d:SetAttribute("Local", true); d.Face = Enum.NormalId.Front; d.TextureContent = Content.fromObject(img); d.Parent = fh end
  end
end

-- ===== props =====
-- the sweeper's broom: ash handle, a straw head bound with twine
function CA.broom(par, cf)
  local b = K.model("Broom", par)
  part(b, "Handle", V3(0.26, 5.2, 0.26), cf * CF(0, 2.6, 0), C(176, 140, 96), M.Wood)
  local head = K.ell(b, "Straw", V3(1.5, 1.5, 0.7), cf * CF(0, -0.55, 0), C(214, 180, 104), M.Fabric)
  for k = -3, 3 do part(b, "Bristle", V3(0.14, 0.9, 0.14), cf * CF(k * 0.2, -1.4, (k % 2) * 0.12 - 0.06) * ANG(0, 0, rad(k * 4)), C(200, 164, 90), M.Fabric) end
  for k = 0, 1 do part(b, "Twine", V3(0.9 - k * 0.2, 0.16, 0.6), cf * CF(0, 0.05 - k * 0.35, 0), C(140, 96, 56), M.Fabric) end
  b.WorldPivot = cf
  return b
end
-- the wooden mop bucket (opening = local +Y). water: nil = none, "full" = water inside
function CA.bucket(par, cf, water)
  local b = K.model("Bucket", par)
  local body = part(b, "Staves", V3(2.0, 2.2, 2.2), cf * ANG(0, 0, rad(90)), C(138, 96, 58), M.WoodPlanks, CYLT)
  K.tex(body, "drift", 1.5, C(200, 150, 100))
  for k = -1, 1, 2 do part(b, "Hoop", V3(0.18, 2.34, 2.34), cf * CF(0, k * 0.62, 0) * ANG(0, 0, rad(90)), C(70, 66, 64), M.Metal, CYLT) end
  part(b, "Rim", V3(0.2, 2.26, 2.26), cf * CF(0, 1.0, 0) * ANG(0, 0, rad(90)), C(120, 82, 50), M.Wood, CYLT)
  part(b, "Inside", V3(0.1, 1.9, 1.9), cf * CF(0, 0.98, 0) * ANG(0, 0, rad(90)), C(70, 46, 30), M.Wood, CYLT)
  local h = K.model("Handle", b)
  for k = 0, 8 do local a = rad(k * 22.5); part(h, "Bail", V3(0.12, 0.12, 0.5), cf * CF(cos(a) * 1.1, 1.0 + sin(a) * 1.3, 0) * ANG(0, 0, a + pi / 2) * ANG(0, rad(90), 0), C(70, 66, 64), M.Metal) end
  if water then local w = part(b, "Water", V3(0.12, 1.85, 1.85), cf * CF(0, 0.85, 0) * ANG(0, 0, rad(90)), C(120, 190, 230), M.Glass, CYLT); w.Transparency = 0.25 end
  b.WorldPivot = cf
  return b
end
-- the golden key: a ring bow with a little crown on top, a long shaft, a stepped bit. Local: shaft along -Y from the bow at the origin.
function CA.key(par, cf, s, name)
  s = s or 1
  local k = K.model(name or "GoldenKey", par)
  local gold, gold2 = C(255, 204, 72), C(230, 170, 50)
  -- bow ring (in the local XY plane)
  for i = 0, 15 do
    local a = (i / 16) * 2 * pi
    part(k, "Bow", V3(0.26 * s, 0.38 * s, 0.24 * s), cf * CF(cos(a) * 0.55 * s, 0.55 * s + sin(a) * 0.55 * s, 0) * ANG(0, 0, a), gold, M.Foil)
  end
  part(k, "BowJewel", V3(0.12 * s, 0.32 * s, 0.32 * s), cf * CF(0, 0.55 * s, 0) * ANG(0, rad(90), 0), C(200, 40, 60), M.Glass, CYLT)
  -- the little crown on the bow
  part(k, "CrownBand", V3(0.9 * s, 0.22 * s, 0.24 * s), cf * CF(0, 1.2 * s, 0), gold, M.Foil)
  for i = -2, 2 do
    part(k, "CrownPoint", V3(0.13 * s, (0.34 + (i == 0 and 0.12 or 0)) * s, 0.13 * s), cf * CF(i * 0.2 * s, 1.45 * s + (i == 0 and 0.06 * s or 0), 0) * ANG(0, rad(45), 0), gold, M.Foil)
    ball(k, "CrownPearl", 0.12 * s, (cf * CF(i * 0.2 * s, 1.66 * s + (i == 0 and 0.12 * s or 0), 0)).Position, C(255, 250, 230), M.SmoothPlastic)
  end
  -- collar, shaft and bit
  part(k, "Collar", V3(0.36 * s, 0.2 * s, 0.36 * s), cf * CF(0, -0.08 * s, 0), gold2, M.Foil)
  part(k, "Shaft", V3(0.2 * s, 2.3 * s, 0.2 * s), cf * CF(0, -1.25 * s, 0), gold, M.Foil)
  part(k, "Bit1", V3(0.5 * s, 0.2 * s, 0.16 * s), cf * CF(0.3 * s, -2.1 * s, 0), gold2, M.Foil)
  part(k, "Bit2", V3(0.36 * s, 0.18 * s, 0.16 * s), cf * CF(0.24 * s, -1.75 * s, 0), gold2, M.Foil)
  part(k, "Bit3", V3(0.16 * s, 0.5 * s, 0.16 * s), cf * CF(0.48 * s, -1.95 * s, 0), gold2, M.Foil)
  local glint = part(k, "Glint", V3(0.1, 0.1, 0.1), cf * CF(0, 0.55 * s, 0.2 * s), C(255, 255, 255)); glint.Transparency = 1
  K.plight(glint, C(255, 214, 120), 0.8, 5 * s, false)
  k.WorldPivot = cf
  return k
end
-- the fat gold bag: a gold velvet sack, red drawstring, a gold coin badge, coins peeking out
function CA.goldBag(par, cf, s)
  s = s or 1
  local b = K.model("GoldBag", par)
  local sack = K.ell(b, "Sack", V3(2.2, 2.1, 2.0) * s, cf, C(226, 176, 56), M.Fabric)
  K.ell(b, "SackNeck", V3(1.0, 0.8, 0.95) * s, cf * CF(0, 1.1 * s, 0), C(214, 164, 50), M.Fabric)
  part(b, "Tie", V3(1.06, 0.2, 1.0) * s, cf * CF(0, 0.9 * s, 0), C(180, 30, 40), M.Fabric)
  K.ell(b, "Ruffle", V3(1.2, 0.5, 1.15) * s, cf * CF(0, 1.45 * s, 0), C(232, 186, 66), M.Fabric)
  for i = 1, 5 do part(b, "PeekCoin", V3(0.08, 0.5, 0.5) * s, cf * CF((i - 3) * 0.2 * s, 1.68 * s, (i % 2) * 0.1 * s) * ANG(0, 0, rad(90)) * ANG(0, 0, rad(i * 14)), C(255, 210, 80), M.Foil, CYLT) end
  part(b, "Badge", V3(0.1, 0.9, 0.9) * s, cf * CF(0, 0.05 * s, -1.0 * s) * ANG(0, rad(90), 0), C(255, 214, 90), M.Foil, CYLT)
  b.WorldPivot = cf
  return b
end
-- the giant silver soup bowl (opening up), creamy soup, steam
function CA.soupBowl(par, cf, s)
  s = s or 1
  local b = K.model("SoupBowl", par)
  local silver = C(214, 218, 226)
  K.ell(b, "BowlBody", V3(3.6, 1.8, 3.6) * s, cf * CF(0, 0.2 * s, 0), silver, M.Foil)
  K.ring(b, "BowlRim", cf * CF(0, 0.95 * s, 0), 1.85 * s, 0.24 * s, silver, M.Foil, 28)
  part(b, "Soup", V3(0.1, 3.4, 3.4) * s, cf * CF(0, 0.9 * s, 0) * ANG(0, 0, rad(90)), C(236, 170, 86), M.SmoothPlastic, CYLT)
  for i = 1, 6 do local a = rad(i * 60 + 10); ball(b, "Veg", 0.32 * s, (cf * CF(cos(a) * 0.9 * s, 0.95 * s, sin(a) * 0.9 * s)).Position, ({C(240, 120, 40), C(90, 160, 60), C(250, 230, 200)})[i % 3 + 1], M.SmoothPlastic) end
  part(b, "Foot", V3(0.4, 1.6, 1.6) * s, cf * CF(0, -0.62 * s, 0) * ANG(0, 0, rad(90)), silver, M.Foil, CYLT)
  for _, sx in ipairs({-1, 1}) do local h = part(b, "Handle", V3(0.3, 0.7, 0.9) * s, cf * CF(sx * 2.05 * s, 0.7 * s, 0), silver, M.Foil) end
  local st = part(b, "Steam", V3(2.4, 0.2, 2.4) * s, cf * CF(0, 1.0 * s, 0), C(255, 255, 255)); st.Transparency = 1
  K.emitter(st, "SteamFX", {rate = 6, col = C(255, 255, 255), s0 = 0.6 * s, s1 = 2.2 * s, a0 = 0.65, a1 = 0.85, l0 = 2.4, l1 = 3.4, v0 = 1.2, v1 = 2.2, spread = 12, acc = V3(0, 0.4, 0),
    shape = Enum.ParticleEmitterShape.Box})
  b.WorldPivot = cf
  return b
end
function CA.spoon(par, cf, s)
  s = s or 1
  local b = K.model("Spoon", par)
  part(b, "SpoonHandle", V3(0.16, 2.4, 0.1) * s, cf * CF(0, 1.2 * s, 0), C(220, 224, 232), M.Foil)
  K.ell(b, "SpoonBowl", V3(0.7, 0.9, 0.28) * s, cf * CF(0, -0.2 * s, 0), C(220, 224, 232), M.Foil)
  b.WorldPivot = cf
  return b
end
function CA.hammer(par, cf, s)
  s = s or 1
  local h = K.model("Hammer", par)
  part(h, "Haft", V3(0.34, 4.2, 0.34) * s, cf * CF(0, 2.1 * s, 0), C(130, 90, 56), M.Wood, CYLT and nil)
  part(h, "Grip", V3(0.42, 1.3, 0.42) * s, cf * CF(0, 0.85 * s, 0), C(84, 52, 32), M.Leather)
  for k = 0, 2 do part(h, "GripWrap", V3(0.46, 0.08, 0.46) * s, cf * CF(0, (0.4 + k * 0.45) * s, 0), C(60, 36, 22), M.Leather) end
  part(h, "Pommel", V3(0.5, 0.22, 0.5) * s, cf * CF(0, 0.1 * s, 0), C(150, 150, 160), M.Metal)
  part(h, "HammerHead", V3(2.2, 1.0, 1.0) * s, cf * CF(0, 4.3 * s, 0), C(78, 78, 84), M.Slate)
  for _, sx in ipairs({-1, 1}) do
    part(h, "Face", V3(0.22, 1.12, 1.12) * s, cf * CF(sx * 1.15 * s, 4.3 * s, 0), C(176, 176, 186), M.Metal)
    part(h, "Band", V3(0.16, 1.08, 1.08) * s, cf * CF(sx * 0.62 * s, 4.3 * s, 0), C(196, 150, 70), M.Metal)
  end
  part(h, "Wedge", V3(0.4, 0.12, 0.4) * s, cf * CF(0, 4.82 * s, 0), C(150, 150, 160), M.Metal)
  h.WorldPivot = cf
  return h
end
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

-- ===== the kid's cloth apron: curved canvas shells (CSG, built once in Edit into ServerStorage.CTApron) =====
-- each piece is a slice of a vertical cylinder shell (radius R) so it curves round the body; offsets are stored torso-local.
local APR_CANVAS, APR_HEM = C(196, 170, 132), C(150, 124, 92)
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
function CA.makeApron(u, l)
  local SSv = game:GetService("ServerStorage")
  local old = SSv:FindFirstChild("CTApron"); if old then old:Destroy() end
  local F = Instance.new("Folder"); F.Name = "CTApron"
  local shell = shellMaker(F)
  local fu = -(u.Z / 2 + (CA.APRFU or 0.025))     -- hugging the chest
  local fl = -(l.Z / 2 + (CA.APRFL or 0.05))
  local R = CA.APRR or 1.25
  -- one plain canvas bib and skirt, edges hemmed in the same cloth (patches dropped: on camera they read as windows)
  shell("ApronBib", "UpperTorso", fu, u.X * 0.56, u.Y * 0.6, -u.Y * 0.19, R, 0.05, APR_CANVAS, M.Fabric)
  shell("ApronSkirt", "LowerTorso", fl, l.X * 0.86, l.Y * 2.1, -l.Y * 0.62, R, 0.05, APR_CANVAS, M.Fabric)
  shell("ApronSkirtHem", "LowerTorso", fl - 0.008, l.X * 0.86, 0.06, -l.Y * 0.62 - l.Y * 1.05 + 0.05, R, 0.05, APR_HEM, M.Fabric)
  F.Parent = SSv
  return #F:GetChildren()
end
-- the prince's gold tabard: curved cloth front and back, a blue hem and a small blue crown crest (ServerStorage.CTTabard)
function CA.makeTabard(u)
  local SSv = game:GetService("ServerStorage")
  local old = SSv:FindFirstChild("CTTabard"); if old then old:Destroy() end
  local F = Instance.new("Folder"); F.Name = "CTTabard"
  local shell = shellMaker(F)
  local fz = -(u.Z / 2 + 0.03); local R = 1.3
  local GOLDT, BLUE = C(226, 180, 64), C(40, 70, 150)
  for _, back in ipairs({false, true}) do
    shell("Tabard", "UpperTorso", fz, u.X * 0.78, u.Y * 1.25, -u.Y * 0.33, R, 0.05, GOLDT, M.Fabric, back)
    shell("TabardHem", "UpperTorso", fz - 0.008, u.X * 0.78, 0.1, -u.Y * 0.33 - u.Y * 0.625 + 0.07, R, 0.05, BLUE, M.Fabric, back)
  end
  shell("TabardCrest", "UpperTorso", fz - 0.01, 0.42, 0.34, -u.Y * 0.08, R, 0.04, BLUE, M.Fabric)
  shell("TabardCrestGold", "UpperTorso", fz - 0.018, 0.22, 0.1, -u.Y * 0.08 + 0.05, R, 0.04, C(255, 214, 90), M.Foil)
  F.Parent = SSv
  return #F:GetChildren()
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
-- weld the stored apron pieces onto a kid (server or Edit); returns true if the cloth apron was used
local function clothApron(m)
  local ok, SSv = pcall(function() return game:GetService("ServerStorage") end)
  local F = ok and SSv and SSv:FindFirstChild("CTApron"); if not F then return false end
  for _, pc in ipairs(F:GetChildren()) do
    local c = pc:Clone()
    if not weld(m, pc:GetAttribute("Limb"), c, pc:GetAttribute("Off")) then return false end
  end
  return true
end

-- ===== the sweeper kid: copper hair, freckles, sky-blue tunic, a patched canvas apron, broom and bucket =====
local SKY, SKY2, CANVAS = C(120, 186, 236), C(92, 160, 218), C(232, 220, 192)
function CA.kid(par, pos, face, o)
  o = o or {}
  local m = CA.cast("Hero", "Kid", pos, face, par, {scale = 0.92})
  CA.noCape(m)
  CA.dropAcc(m, "hair")
  CA.hairFrom(m, "TownKidFinn", "hair")
  local u = sz(m, "UpperTorso"); local l = sz(m, "LowerTorso")
  -- the sky-blue tunic is the body itself (no boxes): the shirt comes off, the torso and upper arms are dyed sky-blue cloth,
  -- forearms bare (sleeves rolled), so the tunic follows the rounded body mesh
  local sh = m:FindFirstChildOfClass("Shirt"); if sh then sh:Destroy() end
  local skin = (m:FindFirstChild("Head") and m.Head.Color) or C(236, 186, 148)
  local bc = m:FindFirstChildOfClass("BodyColors")
  if bc then bc.TorsoColor3 = SKY; bc.LeftArmColor3 = skin; bc.RightArmColor3 = skin end
  local ut = m:FindFirstChild("UpperTorso"); if ut then ut.Color = SKY; ut.Material = M.Fabric end
  for _, n in ipairs({"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand"}) do local p = m:FindFirstChild(n); if p then p.Color = skin end end
  -- round sleeves (cylinders along the upper arm) with a darker rolled cuff
  for _, a in ipairs({"LeftUpperArm", "RightUpperArm"}) do local s = sz(m, a); local d = math.max(s.X, s.Z) + 0.12
    local sl = part(m, "Sleeve", V3(s.Y * 0.82, d, d), CF(), SKY, M.Fabric, Enum.PartType.Cylinder); weld(m, a, sl, CF(0, s.Y * 0.08, 0) * ANG(0, 0, rad(90)))
    local cf2 = part(m, "Cuff", V3(0.16, d + 0.06, d + 0.06), CF(), SKY2, M.Fabric, Enum.PartType.Cylinder); weld(m, a, cf2, CF(0, -s.Y * 0.33, 0) * ANG(0, 0, rad(90))) end
  -- the patched canvas apron: curved cloth shells (CA.makeApron) with thin straps; old flat panels only as a fallback
  if not clothApron(m) then
    local ap = part(m, "Apron", V3(u.X * 0.74, u.Y * 0.62, 0.04), CF(), APR_CANVAS, M.Fabric); weld(m, "UpperTorso", ap, CF(0, -u.Y * 0.18, -((u.Z + 0.16) / 2 + 0.03)))
    local ap2 = part(m, "ApronSkirt", V3(l.X * 0.96, l.Y * 2.4, 0.04), CF(), APR_CANVAS, M.Fabric); weld(m, "LowerTorso", ap2, CF(0, -l.Y * 0.75, -((l.Z + 0.24) / 2 + 0.03)))
  end
  local tie = part(m, "ApronTie", V3(l.X * 0.9, 0.08, l.Z + 0.02), CF(), APR_HEM, M.Fabric); weld(m, "LowerTorso", tie, CF(0, l.Y * 0.3, 0))
  local st = part(m, "ApronStrap", V3(u.X * 0.5, 0.06, 0.06), CF(), APR_HEM, M.Fabric); weld(m, "UpperTorso", st, CF(0, u.Y * 0.2, -(u.Z / 2 + 0.03)))

  -- stitch marks round two patches
  m:SetAttribute("IsKid", true)
  CA.heroFace(m, o.face or "overlooked")
  return m
end

-- ===== the prince: house Prince scaled to the kid's height, gold tabard, a little gold circlet =====
function CA.prince(par, pos, face, kidHeight)
  local m = CA.cast("Prince", "Prince", pos, face, par, {height = kidHeight or 5.05})
  CA.noCape(m)
  local u = sz(m, "UpperTorso"); local l = sz(m, "LowerTorso")
  if clothFrom(m, "CTTabard") then
    -- cloth tabard in place; only the circlet below
  else for _, f in ipairs({-1, 1}) do
    local t = part(m, "Tabard", V3(u.X * 0.84, u.Y * 1.3, 0.06), CF(), C(232, 186, 66), M.Fabric)
    weld(m, "UpperTorso", t, CF(0, -u.Y * 0.36, f * (u.Z / 2 + 0.04)))
    local tr = part(m, "TabardTrim", V3(u.X * 0.88, 0.14, 0.08), CF(), C(40, 70, 150), M.Fabric)
    weld(m, "UpperTorso", tr, CF(0, -u.Y * 0.98, f * (u.Z / 2 + 0.05)))
    local st = part(m, "TabardCrown", V3(0.55, 0.4, 0.05), CF(), C(40, 70, 150), M.Fabric)
    weld(m, "UpperTorso", st, CF(0, -u.Y * 0.05, f * (u.Z / 2 + 0.08)))
  end end
  local h = m:FindFirstChild("Head")
  if h then
    local s = h.Size
    local band = part(m, "Circlet", V3(s.X * 1.02, 0.18, s.Z * 1.02), CF(), C(255, 206, 80), M.Foil); weld(m, "Head", band, CF(0, s.Y * 0.36, 0))
    for i = -1, 1 do local pt = part(m, "CircletPoint", V3(0.16, 0.34, 0.16), CF(), C(255, 206, 80), M.Foil); weld(m, "Head", pt, CF(i * 0.3, s.Y * 0.48, -s.Z * 0.5) * ANG(0, rad(45), 0)) end
  end
  return m
end

-- ===== the king: house King made young (no beard, golden hair), crown and robe; spoon; the hidden key on its chain =====
function CA.king(par, pos, face, o)
  o = o or {}
  local m = CA.cast("King", "King", pos, face, par, {scale = o.scale or 1})
  CA.dropAcc(m, "beard")
  for _, a in ipairs(m:GetChildren()) do
    if a:IsA("Accessory") and a.Name:lower():find("hair") then
      local h = a:FindFirstChild("Handle")
      if h and h:IsA("MeshPart") then h.TextureID = ""; h.Color = C(214, 168, 86); h.Material = M.SmoothPlastic end
    end
  end
  -- the second key on a gold chain, hidden under his collar until s846 (Transparency 1)
  local u = sz(m, "UpperTorso")
  local kc = K.model("ChainKey", m)
  local key = CA.key(kc, CF(), 1.0, "Key2")
  for i = 0, 9 do part(kc, "Chain", V3(0.1, 0.1, 0.3), CF(), C(255, 206, 80), M.Foil) end
  for _, p in ipairs(kc:GetDescendants()) do if p:IsA("BasePart") then p.Transparency = 1; p:SetAttribute("T0", p.Name == "Glint" and 1 or 0) end; if p:IsA("PointLight") then p.Enabled = false end end
  m:SetAttribute("IsKing", true)
  return m
end
-- show the chain key in his hand (vis 0..1)
function CA.kingKey(m, vis)
  local kc = m:FindFirstChild("ChainKey"); if not kc then return end
  for _, p in ipairs(kc:GetDescendants()) do
    if p:IsA("BasePart") then p.Transparency = (p:GetAttribute("T0") == 1) and 1 or (1 - vis) end
    if p:IsA("PointLight") then p.Enabled = vis > 0.5 end
  end
end

-- ===== the blacksmith =====
function CA.smith(par, pos, face)
  local m = CA.cast("Blacksmith", "Blacksmith", pos, face, par, {scale = 1.15})
  local u = sz(m, "UpperTorso"); local l = sz(m, "LowerTorso")
  local ap = part(m, "Apron", V3(u.X * 0.86, u.Y * 0.95, 0.1), CF(), C(92, 58, 34), M.Leather); weld(m, "UpperTorso", ap, CF(0, -u.Y * 0.08, -(u.Z / 2 + 0.07)))
  local ap2 = part(m, "ApronSkirt", V3(l.X * 0.95, l.Y * 2.6, 0.1), CF(), C(92, 58, 34), M.Leather); weld(m, "LowerTorso", ap2, CF(0, -l.Y * 0.9, -(l.Z / 2 + 0.08)))
  return m
end

-- ===== townsfolk =====
CA.TOWN = {"Farmer", "Grandma", "Bard", "Baker", "Merchant", "TownKidNell", "TownKidBea", "TownKidPip", "Mira", "Farmer", "Merchant", "Grandma", "Herald", "Brick", "OldSage", "Baker", "TownKidNell", "TownKidPip"}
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

-- ===== the three portraits: the same young king, 100, 50 and 1 year ago =====
-- Each is a deep gilt shadow-box: a painted backdrop, the king's bust (a cast clone, everything below the frame hidden) and a tinted
-- varnish pane in front (sepia, faded, bright). Real geometry, so it renders the same in Edit stills and in Play.
function CA.portraits(hall)
  local P = hall:FindFirstChild("Portraits", true); if not P then return 0 end
  local n = 0
  for i = 1, 3 do
    local f = P:FindFirstChild("Frame" .. i)
    local cv = f and f:FindFirstChild("Canvas")
    if cv then
      local old = f:FindFirstChild("Painting"); if old then old:Destroy() end
      local g0 = cv:FindFirstChildOfClass("SurfaceGui"); if g0 then g0:Destroy() end
      local pm = K.model("Painting", f)
      local c = cv.Position                     -- canvas centre, wall face toward +Z
      local W2, H2 = cv.Size.X / 2, cv.Size.Y / 2
      -- the painted backdrop: red drapery, a marble column, a sky window
      local tones = {
        {drape = C(110, 84, 60), col = C(170, 150, 120), sky = C(190, 170, 136), pane = C(150, 122, 86), paneT = 0.55, mono = 1.0},
        {drape = C(92, 110, 130), col = C(214, 206, 190), sky = C(186, 206, 220), pane = C(238, 228, 206), paneT = 0.62, mono = 0.5},
        {drape = C(34, 66, 120), col = C(230, 222, 206), sky = C(130, 186, 240), pane = C(255, 250, 240), paneT = 0.88, mono = 0},
      }
      local tn = tones[i]
      part(pm, "Drape", V3(W2 * 2, H2 * 2, 0.2), CF(c + V3(0, 0, 0.2)), tn.drape, M.Fabric)
      part(pm, "PaintedSky", V3(2.4, 3.2, 0.1), CF(c + V3(W2 - 1.5, H2 - 2.0, 0.32)), tn.sky, M.SmoothPlastic)
      part(pm, "PaintedColumn", V3(0.9, H2 * 2, 0.4), CF(c + V3(-W2 + 0.8, 0, 0.4)), tn.col, M.Marble)
      for k = 0, 4 do part(pm, "DrapeFold", V3(0.25, H2 * 2, 0.25), CF(c + V3(-W2 + 1.6 + k * 0.45, 0, 0.34)), tn.drape:Lerp(C(0, 0, 0), 0.18), M.Fabric) end
      -- the king's bust
      local king = CA.king(pm, V3(c.X, 0, c.Z - 0.2), V3(c.X - 0.4, 0, c.Z + 20), {scale = (cv:GetAttribute("KS") or 1.9)})
      CA.pose(king, {neck = {0.04, -0.1, 0}, rs = {0.12, 0, 0.06}, re = {0.35, 0, 0}, ls = {0.12, 0, -0.06}, le = {0.35, 0, 0}})
      CA.face(king, "smile")
      local hd = king:FindFirstChild("Head")
      local dy = (c.Y + (cv:GetAttribute("KY") or 1.6)) - hd.Position.Y
      king:PivotTo(king:GetPivot() + V3(0, dy, 0))
      local bottom, left, right = c.Y - H2 + 0.05, c.X - W2 + 0.05, c.X + W2 - 0.05
      for _, d in ipairs(king:GetDescendants()) do
        if d:IsA("BasePart") then
          d.Anchored = true
          if d.Position.Y < bottom or d.Position.X < left or d.Position.X > right or d.Name:find("Leg") or d.Name:find("Foot") or d.Name:find("LowerArm") or d.Name:match("Hand$") then d.Transparency = 1 end
          if tn.mono > 0 and d.Transparency < 1 then local cc = d.Color; local y = 0.3 * cc.R + 0.59 * cc.G + 0.11 * cc.B; d.Color = cc:Lerp(Color3.new(y, y * 0.92, y * 0.8), tn.mono) end
        end
      end
      -- the varnish pane in front (sepia / faded / bright)
      local pane = part(pm, "Varnish", V3(W2 * 2, H2 * 2, 0.05), CF(c + V3(0, 0, 1.45)), tn.pane, M.SmoothPlastic)
      pane.Transparency = tn.paneT; pane.CastShadow = false
      n += 1
    end
  end
  return n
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
