-- ServerStorage.CLStage (Claude, 12-14): stages for "I DREW LEGS ON THE CASTLE". SeqServer calls G.clear() then G.SHOTS[n]() (n = 1101..1160).
-- Works in Edit too (CLStills). Persistent crowds live in workspace.CL.Crowd_<group> (built once in Edit by G.buildCrowd).
-- Each stage builds only the principals its shot needs into workspace.Stage; ShotLib_CL* moves and poses them every frame.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("CLCommon"):Clone())
local CA = require(RS:WaitForChild("CLCast"):Clone())
local G = {SHOTS = {}}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local O = K.O.town
G.K, G.CA = K, CA
local function stage() local s = workspace:FindFirstChild("Stage"); if not s then s = Instance.new("Folder"); s.Name = "Stage"; s.Parent = workspace end; return s end
G.stage = stage
function G.clear() stage():ClearAllChildren() end
local PARK = O + V3(0, -400, 0)

-- builders by name
local B = {}
B.Hero = function(st) return CA.clHero(st, PARK, PARK + V3(0, 0, -5)) end
B.HeroNoChalk = function(st) local m = CA.clHero(st, PARK, PARK + V3(0, 0, -5), {chalk = false}); m.Name = "Hero"; return m end
B.Sister = function(st) return CA.sister(st, PARK + V3(4, 0, 0), PARK + V3(4, 0, -5)) end
B.SisterNoChalk = function(st) local m = CA.sister(st, PARK + V3(4, 0, 0), PARK + V3(4, 0, -5), {chalk = false}); m.Name = "Sister"; return m end
B.King = function(st) return CA.clKing(st, PARK + V3(8, 0, 0), PARK + V3(8, 0, -5)) end
B.Prince = function(st) return CA.clPrince(st, PARK + V3(12, 0, 0), PARK + V3(12, 0, -5)) end
for i = 1, 6 do B["Guard" .. i] = function(st) return CA.clGuard(st, i, PARK + V3(16 + i * 3, 0, 0), PARK + V3(16 + i * 3, 0, -5)) end end
for i = 1, 8 do B["Kid" .. i] = function(st) return CA.clKid(st, i, PARK + V3(40 + i * 3, 0, 0), PARK + V3(40 + i * 3, 0, -5)) end end
G.B = B
function G.cast(list)
  local st = stage()
  for _, n in ipairs(list) do
    local f = B[n]; if f then local ok, e = pcall(f, st); if not ok then warn("CLStage " .. n .. ": " .. tostring(e)) end end
  end
end
-- props
function G.bucket(name, cf) local b = CA.bucket(stage(), cf or CF(PARK), 1); b.Name = name; return b end
function G.hay(name, cf) local h = CA.haystack(stage(), cf or CF(PARK), 1); h.Name = name; return h end
function G.cat(name)
  -- a real orange cat (for scale): an ellipsoid body, head, ears, tail (anchored; the shot poses it)
  local m = Instance.new("Model"); m.Name = name
  local org, org2 = Color3.fromRGB(232, 140, 60), Color3.fromRGB(250, 236, 214)
  local body = K.ell(m, "Body", V3(1.0, 0.9, 1.8), CF(PARK + V3(0, 0.9, 0)), org, Enum.Material.Fabric)
  K.ell(m, "Head", V3(0.85, 0.8, 0.8), CF(PARK + V3(0, 1.55, -0.95)), org, Enum.Material.Fabric)
  K.ell(m, "Muzzle", V3(0.4, 0.3, 0.3), CF(PARK + V3(0, 1.42, -1.3)), org2, Enum.Material.Fabric)
  for _, s in ipairs({-1, 1}) do K.wedge(m, "Ear", V3(0.12, 0.35, 0.3), CF(PARK + V3(s * 0.25, 2.0, -0.95)), org, Enum.Material.Fabric) end
  K.part(m, "Tail", V3(0.18, 0.18, 1.4), CF(PARK + V3(0, 1.4, 1.4)) * ANG(math.rad(-40), 0, 0), org, Enum.Material.Fabric)
  for _, s in ipairs({-1, 1}) do K.ell(m, "Eye", V3(0.14, 0.2, 0.06), CF(PARK + V3(s * 0.18, 1.65, -1.33)), Color3.fromRGB(40, 70, 30), Enum.Material.SmoothPlastic) end
  m.PrimaryPart = body; m.Parent = stage()
  return m
end

-- ===== crowds: persistent townsfolk in workspace.CL.Crowd_<group> =====
-- spots: n people scattered in a ring/box round centre c (radius r0..r1), looking at lookAt; o.box = {sx, sz} for a box instead
function G.buildCrowd(group, n, c, r0, r1, lookAt, o)
  o = o or {}
  local root = K.root()
  local old = root:FindFirstChild("Crowd_" .. group); if old then old:Destroy() end
  local F = K.folder("Crowd_" .. group, root)
  local rng = Random.new(o.seed or 31)
  local spots = {}
  local tries = 0
  while #spots < n and tries < 3000 do
    tries += 1
    local p
    if o.box then p = c + V3(rng:NextNumber(-o.box[1] / 2, o.box[1] / 2), 0, rng:NextNumber(-o.box[2] / 2, o.box[2] / 2))
    else local a = rng:NextNumber(o.a0 or 0, o.a1 or 2 * math.pi); local r = rng:NextNumber(r0, r1); p = c + V3(math.sin(a) * r, 0, -math.cos(a) * r) end
    local ok = true
    for _, s in ipairs(spots) do if (s[1] - p).Magnitude < 2.8 then ok = false; break end end
    if ok and o.keep and not o.keep(p) then ok = false end
    if ok then spots[#spots + 1] = {p, lookAt + V3(rng:NextNumber(-4, 4), 0, rng:NextNumber(-4, 4)), (rng:NextNumber() < 0.25) and 0.88 or 1} end
  end
  local list = CA.crowd(F, spots, {seed = o.seed or 37, prefix = group})
  for i, m in ipairs(list) do m:SetAttribute("Idx", i) end
  return group .. " " .. #list
end

-- ===== the shots' stages =====
local S = G.SHOTS
local CASTS = {
  [1101] = {"Hero", "King"}, [1102] = {"Kid5"}, [1103] = {"Kid1", "Kid4"}, [1104] = {"Hero"}, [1105] = {"Hero"}, [1106] = {"Hero"},
  [1107] = {"Guard1", "Guard2", "Kid3"}, [1108] = {"Hero"}, [1109] = {"Hero"}, [1110] = {"King"}, [1111] = {"King"},
  [1112] = {"Kid1", "Kid3", "Kid5"}, [1113] = {"Kid3", "Guard1"}, [1114] = {"Guard1", "Guard2", "Kid2", "Kid6"}, [1115] = {"Guard1", "Guard2", "Kid2"},
  [1116] = {"Hero", "King"}, [1117] = {"Hero"}, [1118] = {"King"}, [1119] = {"Sister", "Kid1", "Kid4"}, [1120] = {"Prince"}, [1121] = {"Prince"},
  [1122] = {"Prince"}, [1123] = {"Hero"}, [1124] = {"Hero"}, [1125] = {}, [1126] = {"King"}, [1127] = {"Prince"}, [1128] = {"HeroNoChalk"},
  [1129] = {"Hero"}, [1130] = {"Hero"}, [1131] = {"Hero", "King"}, [1132] = {"HeroNoChalk"}, [1133] = {"HeroNoChalk"}, [1134] = {}, [1135] = {},
  [1136] = {"King"}, [1137] = {"Guard1", "Guard2", "Guard3", "Guard4", "Guard5", "Guard6"}, [1138] = {"Guard1", "Guard2"}, [1139] = {"Guard1", "Guard2", "Guard3"},
  [1140] = {"HeroNoChalk", "King"}, [1141] = {"HeroNoChalk"}, [1142] = {"HeroNoChalk"}, [1143] = {"SisterNoChalk"}, [1144] = {"Sister"}, [1145] = {"Sister", "Guard1", "Guard2"},
  [1146] = {"HeroNoChalk"}, [1147] = {"Sister"}, [1148] = {"Sister"}, [1149] = {}, [1150] = {}, [1151] = {}, [1152] = {"Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Kid7", "Kid8"},
  [1153] = {"Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Kid7", "Kid8"}, [1154] = {"Sister", "Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6", "Kid7", "Guard1", "Guard2", "HeroNoChalk"},
  [1155] = {"Guard1", "Guard2", "Guard3", "Guard4"}, [1156] = {"King"}, [1157] = {"King"}, [1158] = {"HeroNoChalk"}, [1159] = {"King"}, [1160] = {"King", "HeroNoChalk"},
}
G.CASTS = CASTS
for n = 1101, 1160 do
  S[n] = function()
    CA.ensureCloth()
    G.cast(CASTS[n] or {})
    if n == 1113 then G.cat("Cat") end
    for _, m in ipairs(stage():GetChildren()) do if m.Name == "HeroNoChalk" then m.Name = "Hero" elseif m.Name == "SisterNoChalk" then m.Name = "Sister" end end
  end
end
return G
