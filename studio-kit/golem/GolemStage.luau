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
return G
