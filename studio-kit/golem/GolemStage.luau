-- ServerStorage.GolemStage (Claude, 12-07): staging for "THE STONE GOLEM KNELT TO ME." Requires Stager helpers.
local G = require(game.ServerStorage.Stager)
for k in pairs(G.SHOTS) do G.SHOTS[k] = nil end
local S = G.SHOTS
local C, M = Color3.fromRGB, Enum.Material
local rad = math.rad
local function ycf(x, y, z, yaw) return CFrame.new(x, y, z) * CFrame.Angles(0, rad(yaw or 0), 0) end
G.ycf = ycf
G.GATE = ycf(7914.5, 11.2, 0, -90)     -- golem (x1.8) sitting on the West Gate facade, legs over the sign, facing into the Arena
G.GS = 1.8
local LZ = 10                          -- squire line z; kids face north (yaw 0)
local function golem(cf) local g = G.creature("StoneGolem", cf or G.GATE, "Golem"); g:ScaleTo(g:GetScale() * G.GS); g:PivotTo(cf or G.GATE); return g end
function G.key(name, pos, br, range) local p = G.part(name or "Key", Vector3.new(0.2, 0.2, 0.2), CFrame.new(pos), C(0, 0, 0)); p.Transparency = 1; local l = Instance.new("PointLight"); l.Color = C(255, 222, 190); l.Brightness = br or 1.2; l.Range = range or 9; l.Shadows = false; l.Parent = p; return p end
local function hero(x, z, yaw) return G.cast("Hero", x or 7962, z or LZ, yaw or 0, "Hero") end
local function chalk() local s = G.part("LineChalk", Vector3.new(44, 0.05, 1.1), CFrame.new(7982, 0.03, LZ + 1.4), C(238, 230, 208)); s.Transparency = 0.2; return s end
local KIDS = {{"TownKidFinn", 7968}, {"TownKidPip", 7974}, {"TownKidNell", 7980}, {"TownKidBea", 7986}, {"Brick", 7992}, {"Prince", 7998}}
local function kids(skip) for _, k in ipairs(KIDS) do if not (skip and skip[k[1]]) then G.cast(k[1], k[2], LZ, 0, k[1]) end end end
local function torch(name, x, z, h, br, rng)
  G.part(name .. "Post", Vector3.new(0.35, h, 0.35), CFrame.new(x, h / 2, z), C(64, 46, 32), M.Wood)
  local f = G.emitter(name, CFrame.new(x, h + 0.35, z), {rate = 45, col = C(255, 150, 50), s0 = 0.7, s1 = 0.1, a0 = 0.05, l0 = 0.35, l1 = 0.7, v0 = 1.2, v1 = 2.6, spread = 18, le = 1, tex = "rbxasset://textures/particles/fire_main.dds"})
  local pl = Instance.new("PointLight"); pl.Name = "TorchLight"; pl.Color = C(255, 160, 70); pl.Range = rng or 14; pl.Brightness = br or 1.1; pl.Shadows = true; pl.Parent = f
  return f
end
G.torch = torch; G.golem = golem; G.hero = hero; G.chalk = chalk; G.kids = kids
-- 1 frame 0: sleeping golem on the gate, two knights gallop out under it, the kid in front
S[1] = function()
  golem(); local h = hero(7944, 4, -90)
  local h1 = G.creature("Warhorse", ycf(7905, 0, -1.5, -90), "Horse1"); G.seat(G.cast("KnightSilver", 0, 0, 0, "Rider1", 50), h1)
  local h2 = G.creature("Warhorse", ycf(7898, 0, 9.5, -90), "Horse2"); G.seat(G.cast("KnightAzure", 0, 0, 0, "Rider2", 50), h2)
  G.key("Key1", Vector3.new(7947.5, 5.2, 4.3), 1.4, 7)
  G.emitter("GateDust", CFrame.new(7915, 0.4, 3), {rate = 18, col = C(214, 190, 150), s0 = 2, s1 = 6, a0 = 0.55, l0 = 1, l1 = 2, v0 = 2, v1 = 5, spread = 60})
end
S[2] = function() golem() end
S[3] = function() golem(); G.emitter("MossDust", CFrame.new(7913, 26, 0), {rate = 6, col = C(190, 200, 170), s0 = 0.2, s1 = 0.5, a0 = 0.3, l0 = 2, l1 = 3, v0 = 0.3, v1 = 0.8, spread = 180, acc = Vector3.new(0, -0.6, 0)}) end
S[4] = function()
  golem(); hero(); chalk(); kids()
  G.cast("KnightCaptain", 7968, 6.6, 180, "Captain"); G.cast("KnightSilver", 7974, 6.6, 180, "Silver")
  G.cast("KnightAzure", 7980, 6.6, 180, "Azure"); G.cast("KnightCrimson", 7986, 6.6, 180, "Crimson")
end
S[5] = function() golem(); hero(); chalk(); kids(); G.cast("KnightSilver", 7957, 7.2, -90, "Walker") end
S[6] = function() golem(); hero(); chalk() end
S[7] = function() golem(); hero(); chalk(); torch("TorchA", 7958.6, 7.2, 4.2, 1.7, 11); torch("TorchB", 7965.6, 7.6, 4.2, 1.7, 11); torch("TorchC", 7962.4, 14.5, 5, 1.4, 12) end
S[8] = function() golem(); G.cast("DarkKnight", 8004, 2, 90, "DK") end
S[9] = function() golem(); chalk(); hero(); kids(); G.cast("DarkKnight", 7998.3, 7.3, 180, "DK") end
S[10] = function()
  golem(); hero(); chalk(); kids({Prince = true})
  G.cast("KnightSilver", 7974, 7.0, 180, "Silver"); G.cast("KnightAzure", 7980, 7.0, 180, "Azure"); G.cast("KnightCrimson", 7986, 7.0, 180, "Crimson")
  G.cast("KnightCaptain", 7968, 7.0, 180, "Captain")
end
S[11] = function() golem(); hero(); chalk() end
S[12] = function() golem(); hero(7962, LZ, -61); G.cast("Prince", 7968, 6.6, 119, "Prince"); G.cast("DarkKnight", 7971.5, 4.2, 125, "DK") end
-- ===== shots 13-34 (Claude, 12-07 v2) =====
local H = require(game.ReplicatedStorage.GolemHelp:Clone())
local V3 = Vector3.new
local function seatAt(rider, mount, off)
  local seat = mount:FindFirstChild("Saddle", true)
  local hrp = rider.HumanoidRootPart; local lt = rider.LowerTorso
  local d = hrp.Position.Y - (lt.Position.Y - lt.Size.Y / 2)
  rider:PivotTo(seat.CFrame * CFrame.new(0, seat.Size.Y / 2 + d - 0.35, 0) * (off or CFrame.identity))
  hrp.Anchored = false
  local w = Instance.new("WeldConstraint"); w.Part0 = seat; w.Part1 = hrp; w.Parent = hrp
  rider:SetAttribute("Seated", true); return rider
end
local function bear(pos, yaw, riders)
  local b = G.creature("WarBear", CFrame.new(pos.X, 0, pos.Z) * CFrame.Angles(0, yaw, 0), "Bear")
  if riders ~= false then
    seatAt(G.cast("DarkKnight", 0, 0, 0, "DK", 50), b, CFrame.new(0, 0, -0.3))
    seatAt(G.cast("Prince", 0, 0, 0, "Prince", 50), b, CFrame.new(0, -0.12, 1.75))
  end
  return b
end
local function goldLight(name, pos, br, range)
  local p = G.part(name, V3(0.2, 0.2, 0.2), CFrame.new(pos), C(0, 0, 0)); p.Transparency = 1
  local l = Instance.new("PointLight"); l.Color = C(255, 196, 90); l.Brightness = br or 0; l.Range = range or 10; l.Shadows = false; l.Parent = p
  return p
end
local function dust(name, pos, size, col)
  return G.emitter(name, CFrame.new(pos), {rate = 0, col = col or C(214, 190, 150), s0 = size or 3, s1 = (size or 3) * 2.6, a0 = 0.45, l0 = 1.2, l1 = 2.4, v0 = 6, v1 = 14, spread = 80, acc = V3(0, -1.5, 0)})
end
local function trough()
  local cf = CFrame.new(H.TROUGH) * CFrame.Angles(0, H.YAW, 0)
  local wood = C(112, 80, 50)
  G.part("TroughBase", V3(3.6, 0.4, 9.6), cf * CFrame.new(0, 0.2, 0), wood, M.WoodPlanks)
  G.part("TroughL", V3(0.4, 2.5, 9.6), cf * CFrame.new(-1.6, 1.25, 0), wood, M.WoodPlanks)
  G.part("TroughR", V3(0.4, 2.5, 9.6), cf * CFrame.new(1.6, 1.25, 0), wood, M.WoodPlanks)
  G.part("TroughF", V3(3.6, 2.5, 0.4), cf * CFrame.new(0, 1.25, -4.6), wood, M.WoodPlanks)
  G.part("TroughB", V3(3.6, 2.5, 0.4), cf * CFrame.new(0, 1.25, 4.6), wood, M.WoodPlanks)
  local w = G.part("TroughWater", V3(2.8, 1.7, 8.8), cf * CFrame.new(0, 1.3, 0), C(78, 150, 176), M.Glass); w.Transparency = 0.3
  return cf
end
G.bear = bear; G.trough = trough; G.goldLight = goldLight; G.dust = dust
local SITTING = function() return golem() end
S[13] = function() golem(); hero(7962, LZ, -61); G.cast("Prince", 7968, 6.6, 119, "Prince"); G.cast("DarkKnight", 7971.5, 4.2, 125, "DK") end
S[14] = function() golem(); hero(7962, LZ, 0) end
S[15] = function() golem(); hero(7962, LZ, 0) end
S[16] = function() golem(); hero(7962, LZ, 0); local c = G.part("LineChalk2", V3(30, 0.05, 0.9), CFrame.new(7962, 0.03, 9.1), C(238, 230, 208)); c.Transparency = 0.15
  G.emitter("SandDrift", CFrame.new(7958, 0.3, 9.6), {rate = 26, col = C(222, 200, 160), s0 = 0.12, s1 = 0.3, a0 = 0.35, l0 = 1.2, l1 = 2.2, v0 = 2.5, v1 = 4, spread = 12, acc = V3(0, 0, 0)}) end
S[17] = function() golem() end
S[18] = function() golem(); G.emitter("BrowDust", CFrame.new(7917.5, 35, 0), {rate = 0, col = C(190, 200, 170), s0 = 0.15, s1 = 0.35, a0 = 0.25, l0 = 1.5, l1 = 2.5, v0 = 0.4, v1 = 1.2, spread = 70, acc = V3(0, -2, 0)}) end
S[19] = function() golem(); goldLight("ChestGlow", V3(7919, 27, 0), 0, 26) end
S[20] = function() golem(); hero(7962, LZ, 90); goldLight("LanternLight", V3(7958.5, 7.5, 10.4), 0, 9) end
S[21] = function() golem()
  dust("NeckDust", V3(7916, 33, 0), 1.6, C(188, 190, 170)); dust("ShoulderDustL", V3(7915, 30, -6.5), 1.4, C(188, 190, 170)); dust("ShoulderDustR", V3(7915, 30, 6.5), 1.4, C(188, 190, 170))
  G.emitter("MossFall", CFrame.new(7916, 33, 0), {rate = 0, col = C(110, 150, 90), s0 = 0.25, s1 = 0.4, a0 = 0.1, l0 = 1.6, l1 = 2.4, v0 = 2, v1 = 4, spread = 60, acc = V3(0, -12, 0)}) end
S[22] = function() golem(); hero(7962, LZ, 90); bear(H.B1 + V3(30, 0, -9), math.rad(73), true) end
S[23] = function() golem(); bear(H.B1, H.YAW + math.pi, true) end
S[24] = function() golem(); bear(H.B1, H.YAW + math.pi, true) end
S[25] = function() golem(); hero(7962, LZ, 90); bear(H.B1, H.YAW + math.pi, true) end
S[26] = function() golem(); bear(H.B1, H.YAW + math.pi, true); dust("LandDust", H.S0 + V3(0, 0.6, 0), 4.5); dust("LandDust2", H.S0 + V3(3, 0.4, 2), 3) end
S[27] = function() golem(); bear(H.B1, H.YAW + math.pi, true) end
S[28] = function() golem(); hero(7962, LZ, 74.5); bear(H.B1, H.YAW + math.pi, true); dust("StepDust", H.B1 + V3(0, 0.4, 0), 3) end
S[29] = function() golem(); hero(H.HP.X, H.HP.Z, math.deg(H.YAW) + 180); dust("StepDust", H.KR - H.F * 6 + V3(0, 0.4, 0), 3) end
S[30] = function() golem(); hero(H.HP.X, H.HP.Z, math.deg(H.YAW) + 180); chalk() end
S[31] = function() golem(); hero(H.HP.X, H.HP.Z, math.deg(H.YAW) + 180); chalk(); dust("KneelDust", H.KR - H.F * 1.5 + H.RIGHT * 3 + V3(0, 0.4, 0), 3.5) end
S[32] = function() golem(); bear(H.B2, H.YAW + math.pi, true) end
S[33] = function() golem(); hero(H.HP.X, H.HP.Z, math.deg(H.YAW) + 180); goldLight("FaceGold", H.HP + H.F * -1.2 + V3(0, 6, 0), 1.2, 9) end
S[34] = function() golem(); local b = bear(H.B2, H.YAW + math.pi, false); seatAt(G.cast("DarkKnight", 0, 0, 0, "DK", 50), b, CFrame.new(0, 0, -0.3))
  local p = G.cast("Prince", 0, 0, 0, "Prince", 50); local back = b:FindFirstChild("Saddle", true)
  p:PivotTo(back.CFrame * CFrame.new(0, 3.0, 1.8)); p:SetAttribute("StandOn", true) end
-- ===== shots 35-58 =====
local KIDYAW = math.deg(H.YAW)          -- kid facing F (toward the bear), back to the kneeling golem
local function aura()
  G.emitter("Aura", CFrame.new(H.HP + V3(0, 2.4, 0)), {rate = 0, col = C(255, 200, 80), s0 = 0.35, s1 = 0.05, a0 = 0.15, l0 = 0.8, l1 = 1.6, v0 = 1.5, v1 = 3.5, spread = 180, le = 1, acc = V3(0, 3, 0), tex = "rbxasset://textures/particles/sparkles_main.dds", shape = Enum.ParticleEmitterShape.Cylinder})
  goldLight("KidGlow", H.HP + V3(0, 3, 0) + H.F * 1.2, 0, 10)
end
local function shockF(name, pos)
  local d = G.part(name, V3(0.12, 1, 1), CFrame.lookAt(pos, pos + H.F) * CFrame.Angles(0, math.rad(90), 0), C(255, 214, 120), M.Neon, Enum.PartType.Cylinder)
  d.Transparency = 1; d.CastShadow = false; return d
end
local function standKid() return hero(H.HP.X, H.HP.Z, KIDYAW) end
local function riderFree(name, as)  -- a rider that is NOT welded (for the flight into the trough)
  return G.cast(name, 0, 0, 0, as, 50)
end
local function sword(king)
  local hand = king:FindFirstChild("RightHand"); if not hand then return end
  local function wpart(n, size, off, col, mat)
    local p = Instance.new("Part"); p.Name = n; p.Size = size; p.Color = col; p.Material = mat; p.CanCollide = false; p.Massless = true; p.Anchored = false
    p.CFrame = hand.CFrame * off; local w = Instance.new("WeldConstraint"); w.Part0 = hand; w.Part1 = p; w.Parent = p; p.Parent = king; return p
  end
  wpart("SwordGrip", V3(0.2, 0.9, 0.2), CFrame.new(0, -0.1, 0), C(80, 50, 30), M.Wood)
  wpart("SwordGuard", V3(1.1, 0.16, 0.24), CFrame.new(0, -0.6, 0), C(220, 180, 70), M.Metal)
  wpart("SwordBlade", V3(0.24, 3.6, 0.07), CFrame.new(0, -2.45, 0), C(220, 226, 235), M.Metal)
end
local function broom(m)
  local hand = m:FindFirstChild("RightHand"); if not hand then return end
  local function wpart(n, size, off, col, mat)
    local p = Instance.new("Part"); p.Name = n; p.Size = size; p.Color = col; p.Material = mat; p.CanCollide = false; p.Massless = true; p.Anchored = false
    p.CFrame = hand.CFrame * off; local w = Instance.new("WeldConstraint"); w.Part0 = hand; w.Part1 = p; w.Parent = p; p.Parent = m; return p
  end
  wpart("BroomHandle", V3(0.16, 4.4, 0.16), CFrame.new(0, -1.6, 0), C(120, 86, 52), M.Wood)
  wpart("BroomHead", V3(1.1, 0.9, 0.35), CFrame.new(0, -3.9, 0), C(214, 182, 96), M.Fabric)
end
local function haystrew(center)
  for i = 1, 26 do
    local p = G.part("Straw", V3(0.08, 0.06, 0.9), CFrame.new(center + V3(math.random(-30, 30) / 10, 0.05, math.random(-30, 30) / 10)) * CFrame.Angles(0, math.random() * 6.28, 0), C(226, 196, 90), M.Fabric)
  end
end
local LINE = {{"TownKidFinn", 7970}, {"TownKidPip", 7975}, {"TownKidNell", 7980}, {"TownKidBea", 7985}, {"Brick", 7990}, {"Mira", 7995}}
local function newLine() for _, k in ipairs(LINE) do G.cast(k[1], k[2], -6, 180, k[1]) end end
S[35] = function() golem(); standKid(); aura() end
S[36] = function() golem(); standKid(); G.emitter("FeetDust", CFrame.new(H.HP + V3(0, 0.3, 0)), {rate = 14, col = C(222, 200, 160), s0 = 0.4, s1 = 1.4, a0 = 0.5, l0 = 1, l1 = 1.8, v0 = 1, v1 = 2.5, spread = 90}) end
S[37] = function() golem(); standKid(); aura() end
S[38] = function() golem(); standKid(); aura() end
S[39] = function() golem(); standKid(); aura()
  G.emitter("GoldPour", CFrame.new(H.HP + V3(0, 4.6, 0) + H.RIGHT * 0.7), {rate = 0, col = C(255, 210, 90), s0 = 0.45, s1 = 0.1, a0 = 0.05, l0 = 0.5, l1 = 0.9, v0 = 3, v1 = 6, spread = 25, le = 1, dir = Enum.NormalId.Bottom, tex = "rbxasset://textures/particles/sparkles_main.dds"}) end
S[40] = function() golem(); standKid(); aura() end
S[41] = function() golem(); standKid() end
S[42] = function() golem(); standKid(); aura() end
S[43] = function() golem(); standKid(); bear(H.HP + H.F * 26, H.YAW + math.pi, true) end
S[44] = function() golem(); standKid(); aura(); bear(H.HP + H.F * 26, H.YAW + math.pi, true)
  G.emitter("BearDust", CFrame.new(H.HP + H.F * 20 + V3(0, 0.4, 0)), {rate = 0, col = C(214, 190, 150), s0 = 1.2, s1 = 3.5, a0 = 0.45, l0 = 0.8, l1 = 1.6, v0 = 2, v1 = 5, spread = 70}) end
S[45] = function() golem(); standKid(); aura(); bear(H.HP + H.F * 12, H.YAW + math.pi, true) end
S[46] = function() golem(); standKid(); aura(); bear(H.HP + H.F * 6, H.YAW + math.pi, true); shockF("ShockHand", H.HP + H.F * 1.4 + V3(0, 3.6, 0))
  dust("BounceDust", H.HP + H.F * 15 + V3(0, 0.5, 0), 3); dust("HitDust", H.HP + H.F * 2.5 + V3(0, 0.5, 0), 2) end
S[47] = function() golem(); standKid(); aura(); bear(H.HP + H.F * 15, H.YAW + math.pi, true); shockF("ShockPush", H.HP + H.F * 1.4 + V3(0, 3.6, 0)) end
S[48] = function() golem(); standKid(); bear(H.HP + H.F * 15, H.YAW + math.pi, false); trough()
  riderFree("DarkKnight", "DK"); riderFree("Prince", "Prince")
  G.emitter("Splash", CFrame.new(H.TROUGH + V3(0, 2.2, 0)), {rate = 0, col = C(170, 214, 235), s0 = 0.5, s1 = 1.2, a0 = 0.2, l0 = 0.7, l1 = 1.3, v0 = 12, v1 = 20, spread = 35, acc = V3(0, -40, 0), drag = 0.5}) end
S[49] = function() golem(); trough(); local dk = G.cast("DarkKnight", H.TROUGH.X, H.TROUGH.Z, KIDYAW, "DK", 0.4)
  G.emitter("DripDK", CFrame.new(), {rate = 40, col = C(170, 214, 235), s0 = 0.12, s1 = 0.05, a0 = 0.1, l0 = 0.5, l1 = 0.9, v0 = 0.2, v1 = 1, spread = 180, acc = V3(0, -30, 0)}, dk:FindFirstChild("UpperTorso")) end
S[50] = function() golem(); standKid(); aura(); trough(); G.cast("DarkKnight", H.TROUGH.X - H.RIGHT.X * 3, H.TROUGH.Z - H.RIGHT.Z * 3, math.deg(H.YAW) + 180, "DK")
  for i, kn in ipairs({"KnightCaptain", "KnightSilver", "KnightAzure", "KnightCrimson"}) do local pos = H.HP + H.F * 7 + H.RIGHT * (-7.5 + i * 3); G.cast(kn, pos.X, pos.Z, math.deg(H.YAW) + 180, kn) end end
S[51] = function() golem(); trough(); local p = G.cast("Prince", H.TROUGH.X, H.TROUGH.Z, KIDYAW + 180, "Prince", 0.4)
  G.emitter("DripP", CFrame.new(), {rate = 40, col = C(170, 214, 235), s0 = 0.1, s1 = 0.04, a0 = 0.1, l0 = 0.5, l1 = 0.9, v0 = 0.2, v1 = 1, spread = 180, acc = V3(0, -30, 0)}, p:FindFirstChild("Head")); G.hay(p) end
S[52] = function() golem(); standKid(); aura() end
S[53] = function() golem(); trough(); local p = G.cast("Prince", H.TROUGH.X, H.TROUGH.Z, KIDYAW + 180, "Prince", 0.4)
  G.emitter("DripP", CFrame.new(), {rate = 30, col = C(170, 214, 235), s0 = 0.1, s1 = 0.04, a0 = 0.1, l0 = 0.5, l1 = 0.9, v0 = 0.2, v1 = 1, spread = 180, acc = V3(0, -30, 0)}, p:FindFirstChild("Head")); G.hay(p)
  local hp = H.TROUGH + H.RIGHT * 4.2 - H.F * 1.0
  G.creature("Warhorse", CFrame.lookAt(hp, H.TROUGH) * CFrame.new(0, 0, 0), "Horse") end
S[54] = function() golem(); standKid(); local kp = H.HP + H.F * 3.2; local k = G.cast("King", kp.X, kp.Z, KIDYAW + 180, "King"); sword(k) end
S[55] = function() golem(); newLine(); hero(7966, -3.2, -90) end
S[56] = function() local p = G.cast("Prince", 7990, 12, -90, "Prince"); broom(p); G.hay(p); haystrew(V3(7990, 0, 12))
  G.creature("Warhorse", CFrame.new(7984, 0, 16.5) * CFrame.Angles(0, math.rad(-20), 0), "Horse"); G.creature("Warhorse", CFrame.new(7996, 0, 17) * CFrame.Angles(0, math.rad(10), 0), "Horse2") end
S[57] = function() golem(); G.cast("Prince", 7962, LZ, 0, "Prince"); chalk(); torch("TorchA", 7958.6, 7.2, 4.2, 1.0, 11); torch("TorchB", 7965.6, 7.6, 4.2, 1.0, 11) end
S[58] = function() golem(); newLine(); hero(7995, -3.4, 0) end
return G
