-- ServerStorage.AUStage (Claude, 12-12): stages for "MY AURA BROKE THE STONE". SeqServer calls G.clear() then G.SHOTS[n]() (n = 901..957).
-- Works in Edit too (AUStills). The persistent town crowd lives in workspace.AU.Crowd (built once in Edit by G.buildCrowd).
-- Every stage builds the principals into workspace.Stage at their marks; ShotLib_AU* moves and poses them every frame (or parks them).
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("AUCommon"):Clone())
local CA = require(RS:WaitForChild("AUCast"):Clone())
local G = {SHOTS = {}}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos = math.rad, math.sin, math.cos
local O = K.O.sq
G.K, G.CA = K, CA
local function stage() local s = workspace:FindFirstChild("Stage"); if not s then s = Instance.new("Folder"); s.Name = "Stage"; s.Parent = workspace end; return s end
G.stage = stage
function G.clear() stage():ClearAllChildren() end
G.KIDH = 4.81

-- ===== the persistent crowd: a ring round the dais (lanes left open: the south-west lane from the stable, the queue and the hero's path south) =====
function G.buildCrowd(n)
  local root = K.root()
  local old = root:FindFirstChild("Crowd"); if old then old:Destroy() end
  local F = K.folder("Crowd", root)
  local rng = Random.new(31)
  local spots = {}
  local function clear(p)
    local x, z = p.X, p.Z
    if math.abs(x - (z - 14) * 0.25) < 6.5 and z > 13 then return false end                 -- the queue and his path south
    local a = math.deg(math.atan2(x, -z)) % 360
    if a > 214 and a < 236 then return false end                                            -- the stable lane (south-west)
    if z < -13 and math.abs(x) < 12 then return false end                                   -- the guards' row (north of the dais)
    if x > 12 and x < 23 and math.abs(z - 3) < 7 then return false end                     -- the lectern
    return true
  end
  local tries = 0
  while #spots < (n or 84) and tries < 4000 do
    tries += 1
    local a = rng:NextNumber(0, 2 * math.pi); local r = rng:NextNumber(18.5, 40)
    local p = V3(math.sin(a) * r, 0, -math.cos(a) * r)
    local ok = clear(p)
    if ok then for _, s in ipairs(spots) do if (s[1] - (O + p)).Magnitude < 2.6 then ok = false; break end end end
    if ok then
      local look = O + V3(0, 0, 0) + V3(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3))
      spots[#spots + 1] = {O + p, look, (rng:NextNumber() < 0.28) and 0.9 or 1}
    end
  end
  local list = CA.crowd(F, spots, {seed = 37, prefix = "Town"})
  for i, m in ipairs(list) do m:SetAttribute("Idx", i); m:SetAttribute("HushT", 35.2 + (i % 7) * 0.13) end
  return "crowd " .. #list
end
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

-- ===== the principals at their default marks =====
G.MARK = {
  Hero = {O + V3(-43.8, 0, 43.2), O + V3(-38, 0, 36)},
  Prince = {O + V3(6.6, 0.9, 12.4), O + V3(4, 0, 30)},
  King = {K.O.balcony + V3(0, -1.0, 0.8), K.O.balcony + V3(0, -1.0, 20)},
  BakerSon = {O + V3(-2.2, 0, 17.5), O + V3(0, 0, 0)},
  SmithDaughter = {O + V3(1.8, 0, 19.0), O + V3(0, 0, 0)},
  SmallGirl = {O + V3(-0.8, 0, 21.0), O + V3(0, 0, 0)},
  Reader = {K.O.lectern + V3(1.6, 0, 0.4), O + V3(0, 0, 3)},
}
G.GUARDX = {-2.8, -8.0, 2.8, 8.0}
G.GUARDZ = -17.2
function G.all()
  CA.ensureCloth()     -- 12-13 v3: rebuild the fitted cloth once per session (solid-modelling geometry does not survive serialization)
  local st = stage()
  local m
  m = CA.hero(st, G.MARK.Hero[1], G.MARK.Hero[2], {face = "unbothered"}); m.Name = "Hero"
  m = CA.prince(st, G.MARK.Prince[1], G.MARK.Prince[2], G.KIDH); m.Name = "Prince"
  m = CA.king(st, G.MARK.King[1], G.MARK.King[2]); m.Name = "King"
  m = CA.bakerSon(st, G.MARK.BakerSon[1], G.MARK.BakerSon[2])
  local lf = CA.loaf(st, CF(G.MARK.BakerSon[1] + V3(0.8, 2.4, 0))); lf.Name = "Loaf"
  m = CA.smithDaughter(st, G.MARK.SmithDaughter[1], G.MARK.SmithDaughter[2])
  m = CA.smallGirl(st, G.MARK.SmallGirl[1], G.MARK.SmallGirl[2])
  for i = 1, 4 do
    local p = O + V3(G.GUARDX[i], 0, G.GUARDZ)
    local g = CA.guard(st, i, p, p + V3(0, 0, 10))
    local sp = CA.spear(st, CF(p + V3(1.1, 0, -0.3))); sp.Name = "Spear" .. i
    local sh = CA.shield(st, CFrame.lookAt(p + V3(-1.0, 3.2, -0.2), p + V3(-1.0, 3.2, 10)), 0.95); sh.Name = "Shield" .. i
  end
  m = CA.reader(st, G.MARK.Reader[1], G.MARK.Reader[2])
  local bk = CA.book(st, CF(0, -400, 0), "open"); bk.Name = "Book"
  local bk2 = CA.book(st, CF(0, -400, 0), "blank"); bk2.Name = "BlankBook"
  local q = CA.quill(st, CF(0, -400, 0)); q.Name = "Quill"
end
local S = G.SHOTS
for n = 901, 957 do S[n] = function() G.all() end end
return G
