-- ReplicatedStorage.KnightHelp (Claude, 12-09): shared layout + helpers for "THE EMPTY KNIGHT KNELT TO ME."
-- The square (KingdomMarket, x 5000): the Iron Door stands at the south end (z 60) facing north; the Empty Knight
-- builds itself in front of it (z 36) and kneels toward me (z 13, just south of the fountain).
-- The king's hall (ThroneRoom, x 6000). The king's castle (CastleGate, x 7000): it rides up on the king's knight.
local H = {}
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function eout(x) x = clamp(x, 0, 1); return 1 - (1 - x) ^ 2.4 end
local function hash(i, k) local v = sin(i * 12.9898 + k * 78.233) * 43758.5453; return v - math.floor(v) end
H.sm, H.lerp, H.eout, H.hash = sm, lerp, eout, hash
local C = Color3.fromRGB

H.X0 = 5000
H.GY = -1                    -- square paving top
H.DZ = 60                    -- Iron Door plane (faces -Z)
H.KZ = 36                    -- Empty Knight pivot z (standing)
H.HERO = V3(5000, 0, 13)     -- me, south of the fountain, facing +Z (the door)
H.KS = 14                    -- Empty Knight scale
H.KIDS = {{"TownKidBea", 4991}, {"TownKidFinn", 4995}, {"TownKidNell", 4999.5}, {"TownKidPip", 5004}, {"Mira", 5008.5}}
H.KIDZ = 48
H.PRINCE = V3(5017, 0, 44)
H.PALADIN = V3(5021.5, 0, 47)
H.CROWD = {{"Baker", 4979, 26}, {"Farmer", 4983, 33}, {"Merchant", 4977, 40}, {"Grandma", 5023, 27}, {"Blacksmith", 5027, 34},
  {"Bard", 4985, 22}, {"OldSage", 5016, 21}, {"FriendlyWitch", 4972, 30}, {"Queen", 5031, 41}, {"Herald", 4986, 46}}
H.WAGON = V3(5018, 0, 38)

-- ===== ground =====
local GRP = RaycastParams.new(); GRP.FilterType = Enum.RaycastFilterType.Exclude
function H.ground(S, x, z, top)
  GRP.FilterDescendantsInstances = {S.stage}
  local r = workspace:Raycast(V3(x, top or 140, z), V3(0, -300, 0), GRP)
  return r and r.Position.Y or 0
end

-- ===== tags (billboards pre-rotated for the rolled camera) =====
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
function H.place(m, pos, yaw)
  if not m then return end
  local hip = m:GetAttribute("Hip") or 3
  m:PivotTo(CF(pos + V3(0, hip, 0)) * CFrame.Angles(0, yaw or 0, 0))
end

-- ===== the Empty Knight: poses (house-cast rig: shoulder/hip +X forward, elbow +X flex, knee -X flex, neck +X up, waist -X lean) =====
-- P fields (degrees): kneel 0..1, bow 0..1, lArm/rArm = {sx, sy, sz, elbow}, head yaw, lean
H.KNEEL_DROP = 19            -- pivot drop at full kneel (tuned by peek)
function H.kpose(M, w, P)
  if not w then return end
  P = P or {}
  local k = P.kneel or 0; local b = P.bow or 0
  local spec = {
    rh = {rad(96 * k), 0, rad(4 * k)}, rk = {rad(-96 * k), 0, 0}, ra = {rad(0), 0, 0},
    lh = {rad(-12 * k), 0, rad(-3 * k)}, lk = {rad(-98 * k), 0, 0}, la = {rad(30 * k), 0, 0},
    waist = {rad(-(P.lean or 0) - 22 * b), rad(P.wy or 0), 0},
    neck = {rad(-28 * b + (P.nx or 0)), rad(P.ny or 0), 0},
    root = P.root or CFrame.new(),
  }
  local la, ra = P.lArm, P.rArm
  if la then spec.ls = {rad(la[1] or 0), rad(la[2] or 0), rad(la[3] or 0)}; spec.le = {rad(la[4] or 0), 0, 0} else spec.ls = {rad(6 * k), 0, rad(-6)}; spec.le = {rad(10 + 20 * k), 0, 0} end
  if ra then spec.rs = {rad(ra[1] or 0), rad(ra[2] or 0), rad(ra[3] or 0)}; spec.re = {rad(ra[4] or 0), 0, 0} else spec.rs = {rad(6 * k), 0, rad(6)}; spec.re = {rad(10 + 20 * k), 0, 0} end
  if P.extra then for kk, v in pairs(P.extra) do spec[kk] = v end end
  M.over(w, spec)
end
-- pivot of the knight standing on the ground at x,z facing yaw (0 = -Z); drop for kneels
function H.kat(w, x, z, yaw, drop)
  if not w then return end
  local base = w:GetAttribute("Stand") or 0
  w:PivotTo(CF(x, base - (drop or 0), z) * CFrame.Angles(0, yaw or 0, 0))
end
-- visor glow: soft cyan, no eyes (it is empty)
function H.visor(w, a)
  for _, n in ipairs({"VisorLightL", "VisorLightR"}) do
    local v = w and w:FindFirstChild(n, true)
    if v then v.Transparency = 1 - 0.95 * a; local pl = v:FindFirstChildOfClass("PointLight"); if pl then pl.Brightness = 1.2 * a; pl.Range = 16 end end
  end
end
function H.headPos(w) local h = w and w:FindFirstChild("Head"); return h and h.Position or V3() end
function H.handPos(w, side) local h = w and w:FindFirstChild(side == "L" and "LeftHand" or "RightHand"); return h and h.Position or V3() end
-- build-up: every part hidden until its time, then drops into place from above with a flash
H.BUILD = {LeftFoot = 0.00, RightFoot = 0.06, LeftLowerLeg = 0.14, RightLowerLeg = 0.2, LeftUpperLeg = 0.28, RightUpperLeg = 0.34,
  LowerTorso = 0.42, UpperTorso = 0.52, LeftUpperArm = 0.62, RightUpperArm = 0.66, LeftLowerArm = 0.72, RightLowerArm = 0.76,
  LeftHand = 0.82, RightHand = 0.84, Head = 0.92}
function H.buildVis(w, u)
  if not w then return end
  for _, d in ipairs(w:GetDescendants()) do
    if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
      local owner = d
      if d.Parent:IsA("Accessory") then
        local n = d.Parent.Name
        owner = (n:find("Helmet") or n:find("Mask")) and w.Head or (n:find("Generated") and w.UpperTorso) or w.UpperTorso
      elseif d.Name:find("Visor") then owner = w.Head end
      local ts = H.BUILD[owner.Name] or 0.5
      d.LocalTransparencyModifier = (u >= ts) and 0 or 1
    end
  end
end

-- ===== the king's castle on the client: every castle model rides up with the king's knight =====
H.CASTLE = {"The lower bailey", "The twin gatehouse", "The oak drawbridge", "West curtain wall", "West bailey wall", "East curtain wall",
  "East bailey wall", "North-west crosswall", "North-east crosswall", "Upper ward and the royal keep"}
_G.KnightCastleOrig = _G.KnightCastleOrig or {}
local _orig = _G.KnightCastleOrig
function H.castleLift(dy)
  local set = workspace.Bank.Worlds.CastleGate.Set
  for _, n in ipairs(H.CASTLE) do
    local m = set:FindFirstChild(n)
    if m then
      if not _orig[n] then _orig[n] = m:GetPivot() end
      local want = _orig[n] + V3(0, dy, 0)
      if (m:GetPivot().Position - want.Position).Magnitude > 0.01 then m:PivotTo(want) end
    end
  end
end
H.CASTLE_C = V3(7000, 0, -95)     -- castle centre on the ground

-- ===== lights =====
H.PRE = {
  k_noon = {ClockTime = 12.6, Brightness = 2.8, Exposure = 0.0, Ambient = C(78,76,82), Outdoor = C(138,134,140), AtmD = 0.2, AtmC = C(214,226,246), AtmDecay = C(130,150,190), Haze = 0.7, Glare = 0.2, Tint = C(255,250,242), Sat = 0.14, Con = 0.1, Bloom = 0.45, Diff = 1},
  k_after = {ClockTime = 15.6, Brightness = 2.6, Exposure = 0.05, Ambient = C(84,74,70), Outdoor = C(140,124,112), AtmD = 0.24, AtmC = C(240,214,180), AtmDecay = C(170,130,110), Haze = 1.0, Glare = 0.5, Tint = C(255,244,228), Sat = 0.14, Con = 0.12, Bloom = 0.5, Diff = 1},
  k_hall = {ClockTime = 14.0, Brightness = 1.6, Exposure = -0.1, Ambient = C(92,80,72), Outdoor = C(110,100,92), AtmD = 0.1, AtmC = C(220,200,180), AtmDecay = C(120,100,90), Haze = 0.2, Glare = 0, Tint = C(255,242,226), Sat = 0.1, Con = 0.14, Bloom = 0.35, Diff = 1},
  k_hall2 = {ClockTime = 14.0, Brightness = 1.25, Exposure = -0.5, Ambient = C(92,80,72), Outdoor = C(110,100,92), AtmD = 0.1, AtmC = C(220,200,180), AtmDecay = C(120,100,90), Haze = 0.2, Glare = 0, Tint = C(255,242,226), Sat = 0.1, Con = 0.14, Bloom = 0.2, Diff = 1},
  k_sunset = {ClockTime = 17.85, Brightness = 2.4, Exposure = 0.25, Ambient = C(110,80,90), Outdoor = C(170,120,120), AtmD = 0.3, AtmC = C(255,170,120), AtmDecay = C(150,80,100), Haze = 1.8, Glare = 1.0, Tint = C(255,230,210), Sat = 0.18, Con = 0.16, Bloom = 0.7, Diff = 0.8},
}
H.SKY = {k_noon = {0.5, 0.7, C(255,255,255), 0}, k_after = {0.55, 0.72, C(255,236,214), 0}, k_hall = {0.5, 0.7, C(255,255,255), 0}, k_hall2 = {0.5, 0.7, C(255,255,255), 0}, k_sunset = {0.62, 0.78, C(255,180,150), 0}}
function H.light(S, name)
  for k, v in pairs(H.PRE) do S.presets[k] = v end
  for k, v in pairs(H.SKY) do S.sky[k] = v end
  S.light(name)
end
return H
