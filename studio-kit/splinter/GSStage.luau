-- ServerStorage.GSStage (Claude, 12-12): stages for "I PULLED OUT A GIANT'S SPLINTER". SeqServer calls G.clear() then G.SHOTS[n]() (n = 701..760).
-- Works in Edit too (GSStills). The persistent square crowd lives in workspace.GS.Crowd (built once in Edit by G.buildCrowd, unposed).
-- Each stage builds the principal actors + the giant (Astra's HillGiant) into workspace.Stage and leaves marks for the camera.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("GSCommon"):Clone())
local W = require(RS:WaitForChild("GSWorld"):Clone())
local CA = require(RS:WaitForChild("GSCast"):Clone())
local HG = require(RS:WaitForChild("HillGiant"))
local G = {SHOTS = {}}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, cos, sin = math.rad, math.cos, math.sin
local M = Enum.Material
local O = K.O.sq
G.K, G.W, G.CA, G.HG = K, W, CA, HG

-- giant placements: HOME = asleep east-west just outside the south wall, thumb tip on the square centre, facing west when seated
G.HOME = CF(K.O.hill) * ANG(0, rad(90), 0)
-- KNEEL: KneelSpot just outside the gate (kid on the dirt apron), the giant kneeling south of the wall facing north
G.KNEEL = CF(O + V3(-18, 0, 92 + 265.5)) * ANG(0, 0, 0)

local function stage() local s = workspace:FindFirstChild("Stage"); if not s then s = Instance.new("Folder"); s.Name = "Stage"; s.Parent = workspace end; return s end
G.stage = stage
function G.clear()
  stage():ClearAllChildren()
  local hg = workspace.GS:FindFirstChild("HillGiant"); if hg then hg:Destroy() end
end
local function marks(t)
  local m = stage():FindFirstChild("Marks") or Instance.new("Configuration"); m.Name = "Marks"; m.Parent = stage()
  for k, v in pairs(t) do m:SetAttribute(k, v) end
  return m
end
G.marks = marks

-- ===== the giant =====
function G.giant(params, root, name)
  local m = HG.build(1); m.Name = name or "HillGiant"
  m:PivotTo(root or G.HOME)
  HG.pose(m, params or {sit = 0, blink = 1, rightArm = "buried"})
  G.hideBuried(m, (params and params.rightArm) or "buried")
  m.Parent = stage()
  return m
end
-- the buried upper arm breaks the ground inside the south wall: hide the arm segments while the arm is buried
function G.hideBuried(m, armMode)
  for _, n in ipairs({"ArmR", "ElbowR", "ForearmR", "FernR", "DrapeR"}) do
    local p = m:FindFirstChild(n, true)
    if p and p:IsA("BasePart") then
      if p:GetAttribute("T0") == nil then p:SetAttribute("T0", p.Transparency) end
      p.Transparency = (armMode == "buried") and 1 or p:GetAttribute("T0")
    end
  end
end

-- ===== the persistent square crowd (Edit, once): a loose ring round the stone + the queue on the velvet rope =====
function G.buildCrowd()
  local root = K.root()
  local old = root:FindFirstChild("Crowd"); if old then old:Destroy() end
  local F = K.folder("Crowd", root)
  local rng = Random.new(23)
  local spots = {}
  -- the queue (south of the stone, between the velvet ropes), facing the stone
  for i = 0, 8 do spots[#spots + 1] = {O + V3(rng:NextNumber(-0.8, 0.8), 0, 14 + i * 3.2), O + V3(0, 0, 0)} end
  -- rings round the stone (keep the booth, the queue lane and the north stairs approach clear)
  for ring = 0, 3 do
    local r = 18 + ring * 7
    local n = math.floor(2 * math.pi * r / 4.4)
    for i = 1, n do
      local a = (i / n) * 2 * math.pi + ring * 0.37 + rng:NextNumber(-0.06, 0.06)
      local p = O + V3(sin(a) * r, 0, cos(a) * r * 0.86)
      local inQueue = math.abs(p.X - O.X) < 6 and p.Z > O.Z + 8
      local inBooth = p.X > O.X + 6 and p.X < O.X + 22 and p.Z > O.Z - 4 and p.Z < O.Z + 12
      local inStairs = math.abs(p.X - O.X) < 16 and p.Z < O.Z - 14
      if not (inQueue or inBooth or inStairs) and rng:NextNumber() < 0.86 then
        spots[#spots + 1] = {p + V3(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)), O + V3(rng:NextNumber(-4, 4), 0, rng:NextNumber(-4, 4))}
      end
    end
  end
  local list = CA.crowd(F, spots, {seed = 31, prefix = "Town"})
  for i, m in ipairs(list) do m:SetAttribute("Queue", i <= 9) end
  return "crowd " .. #list
end
-- put every Edit-posed persistent crowd member back to rest with joints enabled (so Play can animate them)
function G.unposeCrowd()
  local F = K.root():FindFirstChild("Crowd"); if not F then return 0 end
  local n = 0
  for _, m in ipairs(F:GetChildren()) do
    if m:IsA("Model") then
      CA.pose(m, {})
      for _, d in ipairs(m:GetDescendants()) do if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then d.Enabled = true end end
      n += 1
    end
  end
  return n
end

-- ===== props =====
-- the pullers' step: a two-tread oak step on the south side of the stone (the boots stay on it)
function G.pullStep(par)
  local m = K.model("PullStep", par or stage())
  local wood = C(120, 82, 50)
  local a = K.part(m, "Tread1", V3(6, 1.5, 3), CF(O + V3(0, 0.75, 8.6)), wood, M.WoodPlanks); K.tex(a, "drift", 3, C(180, 130, 90))
  local b = K.part(m, "Tread2", V3(6, 3, 3), CF(O + V3(0, 1.5, 6.2)), wood, M.WoodPlanks); K.tex(b, "drift", 3, C(180, 130, 90))
  for _, sx in ipairs({-1, 1}) do K.part(m, "Rail", V3(0.4, 3.4, 5.2), CF(O + V3(sx * 3.1, 1.7, 7.4)), wood:Lerp(C(0, 0, 0), 0.2), M.Wood) end
  return m
end
local function bootsAt(fill) return W.boots(stage(), O + V3(-1.2, 3, 6.4), 180, fill) end
G.bootsAt = bootsAt
-- the sword's grip in world space (Astra's Splinter carries a Grip attachment)
function G.grip(m)
  local s = m:FindFirstChild("Splinter", true)
  local g = s and s:FindFirstChild("Grip", true)
  return g and g.WorldCFrame or (m:FindFirstChild("ThumbTip", true).WorldCFrame * CF(0, 6, 0))
end

-- ===== the principals =====
local function kid(pos, face, faceName, pose)
  local m = CA.kid(stage(), pos, face)
  if pose then CA.pose(m, CA.POSES[pose] or {}) end
  CA.heroFace(m, faceName or "overlooked")
  return m
end
local function king(pos, face, pose)
  local m = CA.king(stage(), pos, face)
  if pose then CA.pose(m, CA.POSES[pose] or {}) end
  return m
end
G.kidAt, G.kingAt = kid, king
-- the king at his booth (behind the table, facing the queue = south)
local BOOTH_KING = O + V3(13, 0, 2.2)
local function boothKing(pose) return king(BOOTH_KING, BOOTH_KING + V3(0, 0, 10), pose) end

-- ===== SHOTS =====
local function square(o)
  o = o or {}
  G.pullStep()
  if o.boots then bootsAt(o.bootsFill or 0) end
  if o.giant ~= false then G.giant(o.gp or {sit = 0, blink = 1, rightArm = "buried", leftHand = "rest"}, o.root) end
end
G.square = square

-- hold the right wrist where a sit-0 rise put it (root-local), so the hand stays over the square while the body sits up
function G.holdWrist(g, rise)
  HG.pose(g, {sit = 0, rightArm = "rise", rise = rise})
  local palm = g:FindFirstChild("Palm", true)
  return g.Root.CFrame:ToObjectSpace(palm.WorldCFrame) * CF(0, -10, 20)
end
G.SHOTS[701] = function()  -- frame 0: the kid on the rising thumb above the rooftops, the hill half sat up, the king small below
  local g = G.giant({sit = 0, rightArm = "rise", rise = 0.62, blink = 1})
  HG.wrists[g] = {R = G.holdWrist(g, 0.62)}
  HG.pose(g, {sit = 0.5, slide = 0.55, blink = 0.2, headPitch = -6, headYaw = -45, brow = 0.3})
  G.hideBuried(g, "rise")
  G.pullStep(); bootsAt(0)
  local gr = G.grip(g)
  local k = kid(gr.Position - V3(0, 4, 0), gr.Position + V3(0, -4, -10), "shocked", "hang")
  k:SetAttribute("Hang", true); k:SetAttribute("FaceDir", V3(0, 0, -1))
  king(O + V3(5, 0, -9), O + V3(-5, 60, 40), "gasp")
  marks({grip = gr.Position})
end
G.SHOTS[702] = function() square({boots = false}); boothKing("hero") end
G.SHOTS[703] = function() square({boots = false}); boothKing("hero") end
G.SHOTS[704] = function() square({boots = false}) end
G.SHOTS[705] = function() square({boots = false}); boothKing("hero") end
G.SHOTS[706] = function()
  square({boots = false}); boothKing("laugh")
  local s = CA.smith(stage(), O + V3(0, 3, 6.4), O + V3(0, 3, 0), false)
  CA.pose(s, CA.POSES.heave)
end
G.SHOTS[707] = function()
  square({boots = true}); boothKing("laugh")
  local s = CA.smith(stage(), O + V3(0, 3, 9), O + V3(0, 3, 0), true)
  CA.pose(s, CA.POSES.tumble)
end
-- the prince's team: 4 abreast, 5 deep, facing west, traces back to the hilt
local function team(sit)
  local T = K.model("Team", stage())
  local hs = {}
  for row = 0, 4 do for col = 0, 3 do
    local p = O + V3(-22 - row * 11, 0, (col - 1.5) * 5.2)
    local h = CA.horse(T, p, p + V3(-10, 0, 0), sit or 0, row * 4 + col)
    if h then h:SetAttribute("Row", row); h:SetAttribute("Col", col); hs[#hs + 1] = h end
  end task.wait() end
  -- the main rope from the hilt to a spreader beam, traces to each column
  local gp = O + V3(0, 11.5, 0)
  local beam = O + V3(-15, 4.2, 0)
  K.cyl(T, "Rope", gp, beam, 0.22, C(200, 170, 120), M.Fabric)
  K.part(T, "Spreader", V3(1, 1, 20), CF(beam), C(110, 76, 46), M.Wood)
  for col = 0, 3 do
    local z = (col - 1.5) * 5.2
    K.cyl(T, "Trace", beam + V3(0, 0, z), O + V3(-63, 4.2, z), 0.14, C(120, 80, 46), M.Leather)
  end
  return T, hs
end
G.team = team
G.SHOTS[708] = function()
  square({boots = true})
  team(0)
  local p = CA.prince(stage(), O + V3(-6, 0, 5), O + V3(30, 0, 20)); CA.pose(p, CA.POSES.cool)
end
G.SHOTS[709] = function()
  square({boots = true})
  team(0)
  local p = CA.prince(stage(), O + V3(-6, 0, 5), O + V3(-40, 0, 6)); CA.pose(p, CA.POSES.cool)
end
G.SHOTS[710] = function()
  square({boots = true}); boothKing("hero")
  local f = CA.cast("Farmer", "Puller", O + V3(0, 3, 6.4), O + V3(0, 3, 0), stage())
  CA.pose(f, CA.POSES.heave)
end
G.SHOTS[711] = function() square({boots = true}) end
G.SHOTS[712] = function() square({boots = true}) end
-- the quarry
G.SHOTS[713] = function()
  local Q = K.O.quarry
  local k = kid(Q + V3(-12, 0, 40), Q + V3(-40, 0, 44), "determined", "carry")
  local rock = K.ell(stage(), "Rock", V3(3.8, 3.2, 3.4), CF(), C(214, 182, 140), M.Sandstone)
  rock:SetAttribute("Carried", true)
  -- workers in the background
  local wk = {}
  for i = 1, 6 do wk[#wk + 1] = {Q + V3(-60 + i * 18, 0, -10 + (i % 3) * 14), Q + V3(-60 + i * 18 + 5, 0, 30)} end
  local list = CA.crowd(stage(), wk, {seed = 4, prefix = "Worker", names = {"Farmer", "Brick", "Merchant", "Bard"}})
  for _, m in ipairs(list) do CA.pose(m, CA.POSES.carry) end
end
G.SHOTS[714] = function()
  local Q = K.O.quarry
  local k = kid(Q + V3(35.5, 0, -19.2), Q + V3(39, 0, -10), "overlooked", "palms")
  local coin = K.part(stage(), "Coin", V3(0.12, 0.8, 0.8), CF(), C(240, 196, 64), M.Metal, Enum.PartType.Cylinder)
  coin.Reflectance = 0.3
end
G.SHOTS[715] = function() square({boots = true}); boothKing("hero"); kid(O + V3(12.2, 0, 8.6), O + V3(12.2, 0, 0), "determined", "point") end
G.SHOTS[716] = function() square({boots = true}); boothKing("laugh"); kid(O + V3(0.2, 3, 5.6), O + V3(0, 3, 0), "determined", "hugstone") end
G.SHOTS[717] = G.SHOTS[716]
G.SHOTS[718] = function() square({boots = true}); boothKing("laugh"); kid(O + V3(0.2, 3, 5.6), O + V3(0, 3, 0), "overlooked", "hugstone") end
G.SHOTS[719] = function() square({boots = true}); kid(O + V3(0.2, 3, 5.6), O + V3(0, 3, 0), "overlooked", "hugstone") end
G.SHOTS[720] = function() square({boots = true}); kid(O + V3(0.2, 3, 5.6), O + V3(0, 3, 0), "shocked", "hugstone") end
G.SHOTS[721] = function() square({boots = true}); boothKing("gasp"); kid(O + V3(0.2, 3, 5.6), O + V3(0, 3, 0), "shocked", "hugstone") end
G.SHOTS[722] = G.SHOTS[721]
G.SHOTS[723] = function() square({boots = true}); boothKing("gasp"); kid(O + V3(0.2, 3, 5.6), O + V3(0, 3, 0), "determined", "heave") end
local function riseStage(r0)
  local g = G.giant({sit = 0, blink = 1, rightArm = "rise", rise = r0, leftHand = "rest"})
  G.pullStep(); bootsAt(0)
  local gr = G.grip(g)
  local k = kid(gr.Position - V3(0, 6, 0), O + V3(0, 0, 30), "shocked", "hang")
  k:SetAttribute("Hang", true); k:SetAttribute("FaceDir", V3(0.5, 0, -0.85).Unit)
  boothKing("gasp")
  return g, k
end
G.SHOTS[724] = function() riseStage(0.03) end
G.SHOTS[725] = function() riseStage(0.35) end
G.SHOTS[726] = function() riseStage(0.6) end
G.SHOTS[727] = function() riseStage(0.9) end
G.SHOTS[728] = function() riseStage(0.9) end
G.SHOTS[729] = function() riseStage(0.9) end
G.SHOTS[730] = function() riseStage(0.92) end
G.SHOTS[731] = function() riseStage(0.95) end
G.SHOTS[732] = function() riseStage(1) end
G.SHOTS[733] = function() local g = G.giant({sit = 1, blink = 0, rightArm = "rise", rise = 1, leftHand = "rest"}); G.pullStep(); bootsAt(0); boothKing("gasp"); kid(O, O + V3(0, 0, 20), "shocked", "hang") end
G.SHOTS[734] = function() local g = G.giant({sit = 1, blink = 0, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 0, pluck = 0}) end
G.SHOTS[735] = function() local g = G.giant({sit = 1, blink = 0, rightArm = "rise", rise = 1, leftHand = "rest"}); local s = g:FindFirstChild("Splinter", true); if s then s.Transparency = 1 end end
G.SHOTS[736] = function() G.giant({sit = 1, blink = 0.6, rightArm = "rise", rise = 1, leftHand = "rest", sigh = 1}) end
local BAL = K.O.balcony
local function balconyKing(pose) return king(BAL + V3(0, -1.0, 1.5), BAL + V3(0, -1, 30), pose) end
G.balconyKing = balconyKing
G.SHOTS[737] = function() G.giant({sit = 1, blink = 0, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 1, pluck = 1}); balconyKing("shout") end
G.SHOTS[738] = function() G.giant({sit = 1, blink = 0, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 1, pluck = 1}); balconyKing("shout") end
G.SHOTS[739] = G.SHOTS[738]
G.SHOTS[740] = function() G.giant({sit = 1, blink = 0, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 1, pluck = 1}); balconyKing("shout") end
G.SHOTS[741] = function() G.giant({sit = 1, blink = 0, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 1, pluck = 1}) end
G.SHOTS[742] = G.SHOTS[741]
G.SHOTS[743] = G.SHOTS[741]
G.SHOTS[744] = function() G.giant({sit = 1, blink = 0, rightArm = "rise", rise = 1, leftHand = "pinch", pinch = 1, pluck = 1}); balconyKing("gasp") end
-- the palm to the king: wrist override so the open palm meets the real balcony
G.PALM = CF(BAL + V3(0, -6, 26)) * ANG(0, rad(180), 0)
function G.palmWrist(m, worldPalm)
  -- Astra's Palm attachment sits at wrist*C(0,10,-20): solve the wrist for a palm-centre target (root-local, unscaled)
  local root = m.Root.CFrame
  local want = root:ToObjectSpace(worldPalm or G.PALM)
  return want * CF(0, -10, 20)
end
G.SHOTS[745] = function()
  local g = G.giant({sit = 1, blink = 0, rightArm = "palmOut", reach = 1, leftHand = "rest"})
  HG.wrists[g] = {R = G.palmWrist(g)}; HG.pose(g, {})
  balconyKing("gulp")
end
G.SHOTS[746] = function()
  local g = G.giant({sit = 1, blink = 0, rightArm = "palmOut", reach = 1, leftHand = "rest"}); HG.wrists[g] = {R = G.palmWrist(g)}; HG.pose(g, {})
  balconyKing("gulp"); kid(O + V3(0, 9.4, -72.5), O + V3(0, 9.4, -110), "determined", "cool")
end
G.SHOTS[747] = G.SHOTS[746]
G.SHOTS[748] = G.SHOTS[746]
G.SHOTS[749] = function()
  local g = G.giant({sit = 1, blink = 0, rightArm = "palmOut", reach = 1, leftHand = "rest"}); HG.wrists[g] = {R = G.palmWrist(g)}; HG.pose(g, {})
  balconyKing("gulp")
end
G.SHOTS[750] = function() G.SHOTS[749](); kid(O + V3(0, 9.4, -72.5), O + V3(0, 9.4, -110), "determined", "cool") end
-- the coin river: the palm lowered to rest on the square in front of the stairs
G.PALM2 = CF(O + V3(26, 6, -40)) * ANG(0, rad(150), 0)
local function riverStage(o)
  local g = G.giant({sit = 1, blink = 0, rightArm = "palmOut", reach = 1, leftHand = "rest"})
  HG.wrists[g] = {R = G.palmWrist(g, G.PALM2)}; HG.pose(g, {})
  bootsAt(o and o.fill or 0)
  return g
end
G.SHOTS[751] = function() riverStage(); balconyKing("gasp") end
G.SHOTS[752] = function() riverStage() end
G.SHOTS[753] = function() riverStage() end
G.SHOTS[754] = function() riverStage() end
G.SHOTS[755] = function() riverStage(); local s = CA.smith(stage(), O + V3(-5, 0, 14), O + V3(-1.2, 0, 6.4), true); CA.pose(s, CA.POSES.laugh) end
-- the kneel, outside the gate
local function kneelStage(lower, swordInHands)
  local g = G.giant({sit = 1, kneel = 1, blink = 0.13, rightArm = "layInHands", reach = 1, lower = lower or 0, headPitch = -23, headYaw = -6, gazeY = -12, brow = 0.29, leftHand = "rest"}, G.KNEEL)
  local ks = g:FindFirstChild("KneelSpot", true).WorldCFrame
  local k = kid(ks.Position, ks.Position + ks.LookVector * 10, "shocked", "palms")
  marks({kneel = ks.Position})
  return g, k
end
G.SHOTS[756] = function() kneelStage(0.3) end
G.SHOTS[757] = function() kneelStage(0.7) end
-- the other hand
local function revealStage()
  local g = G.giant({sit = 1, blink = 0, rightArm = "rise", rise = 0.92, leftHand = "openReveal", spread = 0, headPitch = -21, headYaw = 15, gazeY = -7})
  local s = g:FindFirstChild("Splinter", true); if s then s.Transparency = 1 end
  return g
end
G.SHOTS[758] = revealStage
G.SHOTS[759] = revealStage
G.SHOTS[760] = revealStage
return G
