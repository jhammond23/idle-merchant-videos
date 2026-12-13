-- ServerStorage.CTStage (Claude, 12-12): stages for "I FROZE THE WHOLE TOWN". SeqServer calls G.clear() then G.SHOTS[n]() (n = 801..849, 851+ split shots).
-- Works in Edit too (CTStills). The persistent town crowd lives in workspace.CT.Crowd (built once in Edit by G.buildCrowd, unposed).
-- Each stage builds the principal actors into workspace.Stage at their marks; ShotLib_CT* moves and poses them every frame.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("CTCommon"):Clone())
local CA = require(RS:WaitForChild("CTCast"):Clone())
local G = {SHOTS = {}}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos = math.rad, math.sin, math.cos
local O = K.O.sq
G.K, G.CA = K, CA

local function stage() local s = workspace:FindFirstChild("Stage"); if not s then s = Instance.new("Folder"); s.Name = "Stage"; s.Parent = workspace end; return s end
G.stage = stage
function G.clear() stage():ClearAllChildren() end

-- ===== the persistent town crowd (Edit, once). Roles: queue, shop, watch (the king), kids (fountain), juggle, walk, stall =====
G.KIDH = 4.81
function G.buildCrowd()
  local root = K.root()
  local old = root:FindFirstChild("Crowd"); if old then old:Destroy() end
  local F = K.folder("Crowd", root)
  local rng = Random.new(23)
  local spots = {}
  local function add(p, look, role, sc) spots[#spots + 1] = {O + p, O + look, sc or 1, role} end
  -- the queue at the tower door: a curving line west along the tower front, facing the door
  for i = 0, 13 do
    local p = V3(-7 - i * 3.1, 0, -63 + i * 1.1 + rng:NextNumber(-0.5, 0.5))
    add(p, p + V3(3, 0, -1), "queue")
  end
  -- shoppers at the stalls (west x -72, east x +72, south z +70)
  for _, st in ipairs({{V3(-66, 0, -40), V3(-74, 0, -40)}, {V3(-66, 0, -14), V3(-74, 0, -14)}, {V3(-68, 0, 14), V3(-76, 0, 14)}, {V3(66, 0, -42), V3(74, 0, -42)}, {V3(66, 0, -18), V3(74, 0, -18)}, {V3(66, 0, 34), V3(74, 0, 34)}, {V3(-30, 0, 63), V3(-30, 0, 72)}, {V3(30, 0, 63), V3(30, 0, 72)}}) do
    for k = 1, 2 do add(st[1] + V3(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3)), st[2], "shop") end
  end
  -- watchers by the king's soup table (east), facing him
  for k = 1, 6 do local a = rad(150 + k * 14); local p = V3(38 + cos(a) * 13, 0, 6 + sin(a) * 13); add(p, V3(42, 0, 6), "watch") end
  -- kids round the fountain rim
  for k = 1, 6 do local a = rad(k * 60 + 20); local p = V3(cos(a) * 13.5, 0, sin(a) * 13.5); add(p, V3(0, 0, 0), "kids", 0.92) end
  -- the juggler (south-west) and his ring of watchers
  add(V3(-34, 0, 22), V3(-30, 0, 30), "juggler")
  for k = 1, 6 do local a = rad(40 + k * 22); local p = V3(-34 + cos(a) * 8, 0, 22 + sin(a) * 8); add(p, V3(-34, 0, 22), "watchJ", (k % 2 == 0) and 0.92 or 1) end
  -- walkers crossing the square (they move along their facing direction)
  for k = 1, 16 do
    local p = V3(rng:NextNumber(-60, 60), 0, rng:NextNumber(-48, 56))
    local nearDoor = math.abs(p.X) < 22 and p.Z < -46
    if p.Magnitude > 18 and (p - V3(38, 0, 6)).Magnitude > 16 and (p - V3(-34, 0, 22)).Magnitude > 12 and not nearDoor then
      local a = rng:NextNumber(0, 2 * math.pi); add(p, p + V3(cos(a), 0, sin(a)) * 10, "walk", (k % 4 == 0) and 0.92 or 1)
    end
  end
  -- bystanders by the forge and the door lanterns
  for k = 1, 4 do add(V3(-34 + k * 2.4, 0, 36 + k), V3(-46, 0, 46), "forge") end
  local list = CA.crowd(F, spots, {seed = 31, prefix = "Town"})
  for i, m in ipairs(list) do m:SetAttribute("Role", spots[i] and spots[i][4] or "idle"); m:SetAttribute("Idx", i) end
  -- the juggler is the Bard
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
      local b = m:GetAttribute("Base"); local l = m:GetAttribute("Look"); if b and l then CA.place(m, b, l) end
      n += 1
    end
  end
  return n
end

-- ===== the principals =====
local function headTop(m)
  local h = m:FindFirstChild("Head"); local hrp = m:FindFirstChild("HumanoidRootPart")
  return h and hrp and (h.Position.Y + h.Size.Y / 2 - (hrp.Position.Y - (m:GetAttribute("Hip") or 3))) or 5
end
G.headTop = headTop
function G.kid(pos, face, o)
  o = o or {}
  local m = CA.kid(stage(), pos or O + V3(0, 0, 20), face or O, {face = o.face})
  if o.broom ~= false then local b = CA.broom(stage(), CF(pos or O)); b.Name = "Broom"; b:SetAttribute("Owner", "Kid") end
  if o.bucket then local b = CA.bucket(stage(), CF(pos or O), o.water); b.Name = "KidBucket" end
  if o.key then local k = CA.key(stage(), CF(pos or O), 0.82, "Key1") end
  if o.bag then local b = CA.goldBag(stage(), CF(pos or O), 0.62); b.Name = "CarryBag" end
  return m
end
function G.prince(pos, face, o)
  o = o or {}
  local m = CA.prince(stage(), pos or O + V3(4, 0, -62), face or O + V3(4, 0, -80), G.KIDH)
  if o.bucket ~= false then local b = CA.bucket(stage(), CF(pos or O), true); b.Name = "PrinceBucket" end
  return m
end
function G.king(pos, face, o)
  o = o or {}
  local m = CA.king(stage(), pos or (K.O.soup + V3(4.6, 0, 0)), face or (K.O.soup + V3(-10, 0, 0)))
  local sp = CA.spoon(stage(), CF(pos or O)); sp.Name = "Spoon"
  return m
end
function G.smith(pos, face)
  local m = CA.smith(stage(), pos or O + V3(10.5, 0, -64), face or O + V3(10.5, 0, -80))
  local h = CA.hammer(stage(), CF(O)); h.Name = "Hammer"
  return m
end
-- the table setting: the giant silver soup bowl and the fat gold bag (stage props, so the kid can take the bag)
function G.tableSet(o)
  o = o or {}
  local t = K.O.soup
  local bowl = CA.soupBowl(stage(), CF(t + V3(0.6, 4.95, 0.3)), 1); bowl.Name = "TableBowl"
  if o.bag ~= false then local bag = CA.goldBag(stage(), CF(t + V3(1.3, 5.0, -2.8)) * ANG(0, rad(30), 0), 0.95); bag.Name = "TableBag" end
end
local function marks(t)
  local m = stage():FindFirstChild("Marks") or Instance.new("Configuration"); m.Name = "Marks"; m.Parent = stage()
  for k, v in pairs(t) do m:SetAttribute(k, v) end
  return m
end
G.marks = marks

-- ===== SHOTS (what each shot needs on stage; ShotLib_CT* places and poses every frame) =====
local function frozenSquare(o)
  o = o or {}
  if o.kid ~= false then G.kid(nil, nil, {key = o.key, bag = o.bag, bucket = false}) end
  if o.prince ~= false then G.prince() end
  if o.king ~= false then G.king(); G.tableSet({bag = o.tableBag}) end
end
G.frozenSquare = frozenSquare
local S = G.SHOTS
S[801] = function() frozenSquare({key = true, prince = true, king = true}) end
S[802] = function() G.kid(O + V3(0.6, 0, -21.5), O + V3(1.2, 0, -31.5), {}) end   -- S802 retake: the tiny kid far below in the square
S[803] = function() G.kid(nil, nil, {}) end
S[804] = function() end
S[805] = function() G.king(); G.tableSet({bag = false}); local b = CA.goldBag(stage(), CF(O), 1.0); b.Name = "HeldBag" end
S[806] = function() G.prince() end
S[807] = function() end
S[808] = function() G.king(); G.tableSet() end
S[809] = function() G.smith() end
S[810] = function() G.smith() end
S[851] = function() G.smith() end           -- s810b: the blacksmith's face drops
S[811] = function() G.prince(nil, nil, {bucket = false}) end
S[812] = function() G.prince(nil, nil, {bucket = false}) end
S[813] = function() G.prince(nil, nil, {bucket = false}) end
S[814] = function() G.kid(nil, nil, {}) end
S[815] = function() G.kid(nil, nil, {broom = true}); G.prince() end
S[816] = function() G.kid(nil, nil, {}) end
S[817] = function() G.kid(nil, nil, {}) end
S[818] = function() G.kid(nil, nil, {key = true}) end
S[819] = function() G.kid(nil, nil, {key = true}) end
S[820] = function() G.kid(nil, nil, {key = true}) end
S[821] = function() G.kid(nil, nil, {key = true}) end
S[822] = function() end
S[823] = function() G.prince(); G.king(); G.tableSet() end
S[824] = function() end
S[825] = function() end
S[826] = function() end
S[827] = function() G.kid(nil, nil, {key = true}) end
S[828] = function() G.kid(nil, nil, {key = true}) end
S[829] = function() G.prince() end
S[830] = function() G.prince() end
S[831] = function() G.kid(nil, nil, {}); G.prince() end
S[832] = function() G.prince() end
S[833] = function() G.king(); G.tableSet() end
S[834] = function() G.king(); G.tableSet() end
S[835] = function() G.kid(nil, nil, {bag = true}); G.king(); G.tableSet({bag = false}) end
S[836] = function() G.kid(nil, nil, {bag = true}); G.king(); G.tableSet({bag = false}) end
S[837] = function() G.kid(nil, nil, {bag = true}) end
S[838] = function() G.kid(nil, nil, {bag = true}) end
S[839] = function() G.kid(nil, nil, {bag = true}) end
S[840] = function() G.kid(nil, nil, {bag = true}); G.king(); G.tableSet({bag = false}) end
S[841] = function() G.kid(nil, nil, {bag = true}); G.king(); G.tableSet({bag = false}) end
S[842] = function() G.king(); G.tableSet({bag = false}) end
S[843] = function() G.king(); G.tableSet({bag = false}) end
S[844] = function() G.king(); G.tableSet({bag = false}) end
S[845] = function() G.kid(nil, nil, {bag = true}); G.king(); G.tableSet({bag = false}) end
S[846] = function() G.king(); G.tableSet({bag = false}) end
S[847] = function() G.king(); G.tableSet({bag = false}) end
S[848] = function() G.kid(nil, nil, {bag = true}) end
S[849] = function() G.kid(nil, nil, {bag = true}) end
return G
