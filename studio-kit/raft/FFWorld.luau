-- ReplicatedStorage.FFWorld (Claude, 12-11): builds the persistent world of "FISH FOOD" in workspace.FF (Edit mode) + terrain.
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("FFCommon"):Clone())
local SP = require(RS:WaitForChild("FFSerpent"):Clone())
local W = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad = math.rad
local M = Enum.Material
local T = workspace.Terrain

function W.restoreLight()
  local L = game:GetService("Lighting")
  L.ClockTime = 15.85
  local a = L:FindFirstChildOfClass("Atmosphere"); a.Density = 0.19; a.Haze = 1.02; a.Glare = 0.1; a.Offset = 0; a.Color = Color3.new(0.788, 0.749, 0.635); a.Decay = Color3.new(0.51, 0.58, 0.616)
  local cl = T:FindFirstChildOfClass("Clouds"); cl.Cover = 0.35; cl.Density = 0.52; cl.Color = Color3.new(0.89, 0.88, 0.87)
  T.WaterColor = Color3.new(0.2196, 0.4235, 0.4549); T.WaterTransparency = 0.34; T.WaterReflectance = 0.16; T.WaterWaveSize = 0.132; T.WaterWaveSpeed = 10.5
  local sky = L:FindFirstChildOfClass("Sky"); sky.StarCount = 0; sky.MoonAngularSize = 9; sky.SunAngularSize = 14
end

-- ===== terrain =====
local function fillChunks(x0, x1, z0, z1, y0, y1, mat, step)
  step = step or 1024
  local n = 0
  for x = x0, x1 - 1, step do
    for z = z0, z1 - 1, step do
      local sx, sz = math.min(step, x1 - x), math.min(step, z1 - z)
      T:FillBlock(CF(x + sx / 2, (y0 + y1) / 2, z + sz / 2), V3(sx, y1 - y0, sz), mat)
      n = n + 1
      if n % 6 == 0 then task.wait() end
    end
  end
end
W.fillChunks = fillChunks
-- the ocean: water y -40..0, basalt bed -44..-40 (X 57000..71000, Z -2200..6200)
function W.ocean()
  fillChunks(57000, 71000, -2200, 6200, -44, -40, M.Basalt)
  fillChunks(57000, 71000, -2200, 6200, -40, 0, M.Water)
  -- deep hole for the night underwater shots
  T:FillBlock(CF(K.O.night.X, -100, K.O.night.Z), V3(900, 120, 900), M.Water)
  T:FillBlock(CF(K.O.night.X, -164, K.O.night.Z), V3(900, 8, 900), M.Basalt)
  return "ocean"
end
function W.clearTerrain()
  fillChunks(57000, 71000, -3200, 6200, -200, 400, M.Air, 1024)
end

-- ===== serpent helpers =====
function W.serp(par, pal, s, headPos, yaw, pitch, o)
  o = o or {}
  local m = SP.build(par, {pal = pal, s = s, lod = o.lod or 0, hero = o.hero, colossal = o.colossal, len = o.len, name = o.name})
  local hcf = CF(headPos) * ANG(0, rad(yaw or 0), 0) * ANG(rad(pitch or 0), 0, 0)
  local pts = o.pts or SP.risePath(m, hcf, o)
  SP.pose(m, hcf, pts, {lid = o.lid, look = o.look})
  m:SetAttribute("HeadCF", hcf)
  return m, hcf
end

function W.lab()
  local lab = K.folder("Lab", K.root())
  local old = lab:FindFirstChild("SerpLab"); if old then old:Destroy() end
  local f = K.folder("SerpLab", lab)
  local base = V3(60600, 0, 1600)
  local m1, h1 = W.serp(f, "hero", 1.35, base + V3(0, 26, 0), 200, -8, {hero = true, look = base + V3(30, 20, -60)})
  local m2 = W.serp(f, "coral", 1, base + V3(60, 20, 30), 150, -5, {look = base + V3(30, 20, -60)})
  local m3 = W.serp(f, "gold", 1, base + V3(-60, 18, 40), 230, -5, {look = base + V3(30, 20, -60)})
  SP.paint(m2, 7, {col = C(255, 240, 90)})
  return "lab"
end
return W
