-- ReplicatedStorage.WolfHelp (Claude, 12-08): shared layout + timelines for "THE TITAN WOLF KNELT TO ME."
-- WolfValley (x 26000): plateau top y 45 (z < 0), Dragon Cliff lip juts to z 23, valley floor y 0 (z > 0) packed with pines.
local H = {}
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function eout(x) x = clamp(x, 0, 1); return 1 - (1 - x) ^ 2.4 end
local function hash(i, k) local v = sin(i * 12.9898 + k * 78.233) * 43758.5453; return v - math.floor(v) end
H.sm, H.lerp, H.eout, H.hash = sm, lerp, eout, hash

H.X0 = 26000
H.LIPZ = 19          -- kids stand here (lip top y 45)
H.TOP = 45
H.KIDS = {{"TownKidBea", 25988.5}, {"TownKidFinn", 25992.5}, {"TownKidNell", 25996.5}, {"Hero", 26000.5}, {"TownKidPip", 26004.5}, {"Mira", 26008.5}}
H.PRINCE = V3(26016, 45, 16)
H.DIRE = V3(26021.5, 45, 15.5)
H.CROWD = {{"Baker", 25984, 5}, {"Farmer", 25991, 3}, {"Merchant", 25998, 2}, {"Grandma", 26005, 3}, {"Blacksmith", 26012, 5},
  {"Bard", 25978, 9}, {"Herald", 26020, 7}, {"OldSage", 26027, 11}, {"FriendlyWitch", 25972, 12}, {"KnightSilver", 26032, 12}}
H.HATCOL = {Color3.fromRGB(220, 70, 60), Color3.fromRGB(60, 120, 220), Color3.fromRGB(240, 190, 60), Color3.fromRGB(90, 170, 90), Color3.fromRGB(170, 90, 200), Color3.fromRGB(240, 140, 60)}
H.TS = 18            -- titan scale
-- titan pivot positions (pivot = ground under the body, facing -Z)
H.KNEEL = V3(26000, 0, 104)
H.TOE = V3(26014, 4.0, 73.5)   -- front-right inner toe in the kneel pose

-- ===== ground =====
local GRP = RaycastParams.new(); GRP.FilterType = Enum.RaycastFilterType.Exclude
function H.ground(S, x, z, top)
  GRP.FilterDescendantsInstances = {S.stage}
  local r = workspace:Raycast(V3(x, top or 140, z), V3(0, -300, 0), GRP)
  return r and r.Position.Y or 0
end
local TRP = RaycastParams.new(); TRP.FilterType = Enum.RaycastFilterType.Include; TRP.FilterDescendantsInstances = {workspace.Terrain}
function H.terrain(x, z)
  local r = workspace:Raycast(V3(x, 300, z), V3(0, -400, 0), TRP)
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
-- ===== hats: sit on the head until tBlow, then fly up and back over the crowd =====
function H.hat(S, m, hatName, t, tBlow, seed)
  local hat = S.act(hatName); if not (hat and m) then return end
  local head = m:FindFirstChild("Head"); if not head then return end
  local onHead = head.CFrame * CF(0, head.Size.Y * 0.62, 0)
  if t < tBlow then hat:PivotTo(onHead); return end
  local u = t - tBlow
  local back = -head.CFrame.LookVector
  local p = onHead.Position + back * (14 * u + 3 * u * u) + V3((hash(seed, 1) - 0.5) * 6 * u, 9 * u - 2.2 * u * u, 0)
  hat:PivotTo(CF(p) * CFrame.Angles(u * (6 + 4 * hash(seed, 2)), u * 3, u * (5 + 5 * hash(seed, 3))))
end
-- ===== titan wolf =====
-- pose table: {pitch, neck, head, jaw, tail, fl (front leg fold 0..1), hl, crouch (studs)}
function H.titanPose(S, w, P)
  if not w then return end
  P = P or {}
  local fl, hl = P.fl or 0, P.hl or 0
  S.cj(w, "FrontL", CFrame.Angles(rad(-40) * fl, 0, 0)); S.cj(w, "FrontR", CFrame.Angles(rad(-40) * fl, 0, 0))
  S.cj(w, "FrontLKnee", CFrame.Angles(rad(95) * fl, 0, 0)); S.cj(w, "FrontRKnee", CFrame.Angles(rad(95) * fl, 0, 0))
  S.cj(w, "FrontLFoot", CFrame.Angles(rad(-50) * fl, 0, 0)); S.cj(w, "FrontRFoot", CFrame.Angles(rad(-50) * fl, 0, 0))
  S.cj(w, "HindL", CFrame.Angles(rad(30) * hl, 0, 0)); S.cj(w, "HindR", CFrame.Angles(rad(30) * hl, 0, 0))
  S.cj(w, "HindLKnee", CFrame.Angles(rad(-70) * hl, 0, 0)); S.cj(w, "HindRKnee", CFrame.Angles(rad(-70) * hl, 0, 0))
  S.cj(w, "Body", CF(0, -(P.crouch or 0) / H.TS, 0) * CFrame.Angles(rad(P.pitch or 0), 0, 0))
  S.cj(w, "Neck", CFrame.Angles(rad(P.neck or 0), rad(P.turn or 0), 0))
  S.cj(w, "Head", CFrame.Angles(rad(P.head or 0), 0, rad(P.tilt or 0)))
  S.cj(w, "Jaw", CFrame.Angles(rad(P.jaw or 0), 0, 0))
  S.cj(w, "Tail", CFrame.Angles(rad(P.tail or 0), rad(P.wag or 0), 0))
end
-- eye blink: scale the eye parts' Y (client side only)
function H.blink(w, amt)
  if not w then return end
  local c = w:GetAttribute("EyeCache")
  for _, n in ipairs({"EyeL", "EyeR"}) do
    local e = w:FindFirstChild(n, true)
    if e then
      local base = e:GetAttribute("BaseSize") or e.Size
      if not e:GetAttribute("BaseSize") then e:SetAttribute("BaseSize", e.Size) end
      e.Size = V3(base.X, base.Y * math.max(0.08, 1 - amt), base.Z)
    end
  end
end
function H.headPos(w) local h = w and w:FindFirstChild("Head"); return h and h.Position or V3() end
function H.eyePos(w, side) local e = w and w:FindFirstChild(side == 1 and "EyeR" or "EyeL", true); return e and e.Position or H.headPos(w) end
-- the top of the titan's head between the ears (where the kid rides)
function H.crown(w)
  local ears = w:GetAttribute("_ears")
  local list = {}
  for _, d in ipairs(w:GetDescendants()) do if d:IsA("BasePart") and d.Name == "Base of ear" then table.insert(list, d) end end
  local h = w:FindFirstChild("Head")
  if #list == 0 then return h.CFrame end
  local sum = V3()
  for _, d in ipairs(list) do sum += d.Position end
  local mid = sum / #list
  local up = h.CFrame.UpVector
  local fwd = w:GetPivot().LookVector
  local s = w:GetScale()
  return CFrame.lookAt(mid + up * (0.5 * s / 18) - fwd * (3 * s / 18), mid + up * (0.5 * s / 18) - fwd * (3 * s / 18) + fwd)
end
-- ===== forest =====
-- trees keep their rest pivot in attribute "P0" (set on the server); bendAll tips them about their base
function H.forest()
  local W = workspace.Bank.Worlds:FindFirstChild("WolfValley"); return W and W:FindFirstChild("Forest")
end
H._trees = nil
function H.trees()
  if H._trees then return H._trees end
  local list = {}
  local F = H.forest(); if not F then return list end
  for _, b in ipairs(F:GetChildren()) do
    for _, t in ipairs(b:GetChildren()) do
      local p0 = t:GetAttribute("P0")
      if p0 then
        local parts, offs = {}, {}
        for _, p in ipairs(t:GetChildren()) do if p:IsA("BasePart") then table.insert(parts, p); table.insert(offs, p0:ToObjectSpace(p.CFrame)) end end
        table.insert(list, {m = t, p0 = p0, parts = parts, offs = offs, pos = p0.Position})
      end
    end
  end
  H._trees = list
  return list
end
-- bend(tree) -> angle (rad) about the axis perpendicular to dir; dir = direction the tops fall toward
function H.bendForest(fn, region)
  local parts, cfs = {}, {}
  for i, tr in ipairs(H.trees()) do
    local p = tr.pos
    if (not region) or (math.abs(p.X - region.X) < region.Z and p.Z < region.Y) then
      local ang, dir = fn(tr, i)
      if ang then
        local axis = V3(0, 1, 0):Cross(dir)
        local cf
        if ang >= 3 then cf = tr.p0 - V3(0, 300, 0)   -- hidden
        else cf = (axis.Magnitude > 1e-3) and (CF(p) * CFrame.fromAxisAngle(axis.Unit, ang) * CF(-p) * tr.p0) or tr.p0 end
        for j, pt in ipairs(tr.parts) do table.insert(parts, pt); table.insert(cfs, cf * tr.offs[j]) end
      end
    end
  end
  if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
end
function H.restForest()
  H.bendForest(function() return 0, V3(0, 0, -1) end)
end

-- ===== wolf light presets (thin air so the valley reads; warm morning; dusk; throne hall) =====
local C = Color3.fromRGB
H.PRE = {
  wolf_gold = {ClockTime = 6.45, Brightness = 2.4, Exposure = 0.1, Ambient = C(84,66,58), Outdoor = C(150,120,100), AtmD = 0.26, AtmC = C(255,198,150), AtmDecay = C(190,120,110), Haze = 1.5, Glare = 0.9, Tint = C(255,236,214), Sat = 0.16, Con = 0.13, Bloom = 0.6, Diff = 1},
  wolf_day = {ClockTime = 9.0, Brightness = 2.6, Exposure = 0.02, Ambient = C(74,72,78), Outdoor = C(132,130,136), AtmD = 0.18, AtmC = C(220,226,240), AtmDecay = C(140,156,186), Haze = 0.6, Glare = 0.3, Tint = C(255,250,244), Sat = 0.12, Con = 0.1, Bloom = 0.45, Diff = 1},
  wolf_dusk = {ClockTime = 18.35, Brightness = 1.9, Exposure = 1.0, Ambient = C(130,112,170), Outdoor = C(170,150,215), AtmD = 0.3, AtmC = C(150,100,140), AtmDecay = C(60,40,80), Haze = 1.6, Glare = 0.4, Tint = C(240,232,255), Sat = 0.1, Con = 0.2, Bloom = 0.8, Diff = 0.5},
  wolf_hall = {ClockTime = 14.0, Brightness = 2.0, Exposure = -0.15, Ambient = C(70,62,58), Outdoor = C(110,100,92), AtmD = 0.1, AtmC = C(220,200,180), AtmDecay = C(120,100,90), Haze = 0.2, Glare = 0, Tint = C(255,244,232), Sat = 0.1, Con = 0.14, Bloom = 0.35, Diff = 1},
  wolf_throne = {ClockTime = 14.0, Brightness = 0.35, Exposure = -0.5, Ambient = C(120,106,98), Outdoor = C(110,100,92), AtmD = 0.1, AtmC = C(220,200,180), AtmDecay = C(120,100,90), Haze = 0.2, Glare = 0, Tint = C(255,244,232), Sat = 0.1, Con = 0.14, Bloom = 0.2, Diff = 1},
}
H.SKY = {wolf_gold = {0.6, 0.78, C(255,200,170), 0}, wolf_day = {0.5, 0.7, C(255,255,255), 0}, wolf_dusk = {0.6, 0.8, C(150,110,160), 400}, wolf_hall = {0.5, 0.7, C(255,255,255), 0}, wolf_throne = {0.5, 0.7, C(255,255,255), 0}}
function H.light(S, name)
  for k, v in pairs(H.PRE) do S.presets[k] = v end
  for k, v in pairs(H.SKY) do S.sky[k] = v end
  S.light(name)
end
return H
