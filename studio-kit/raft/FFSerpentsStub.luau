-- ReplicatedStorage.FFSerpentsStub (Claude, 12-11): GREY STAND-IN with the same API as Astra's Serpents.luau, so shots can be blocked
-- before the real serpents arrive. When RS.Serpents exists, FFStills uses it instead (see FFStills.SV).
-- Model space: origin = where the neck leaves the water (y = 0 is the waterline), the serpent faces -Z, the body trails to +Z under water.
-- Scale 1 = hero (head 14 studs long, neck rises 70, body 220). Army 0.6-0.9. Colossal about 20.
local SV = {}
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos = math.rad, math.sin, math.cos
local M = Enum.Material
local N = 36

local COL = {hero = C(150, 156, 170), colossal = C(70, 74, 86)}
local function mk(par, name, size, col, shape)
  local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = col; p.Material = M.SmoothPlastic
  p.Anchored = true; p.CanCollide = false; p.CanQuery = true; p.CanTouch = false
  if shape then p.Shape = shape end
  p.Parent = par; return p
end

function SV.build(variant, scale)
  scale = scale or 1
  local m = Instance.new("Model"); m.Name = "Serpent_" .. tostring(variant)
  m:SetAttribute("Variant", variant); m:SetAttribute("Scale", scale); m:SetAttribute("Stub", true)
  local col = COL[variant] or C(128, 132, 140)
  local root = mk(m, "Root", V3(1, 1, 1) * scale, col); root.Transparency = 1; m.PrimaryPart = root
  local lod = tostring(variant):find("_lod") ~= nil
  local n = lod and 14 or N
  for i = 1, n do
    local u = (i - 1) / (n - 1)                      -- 0 = behind the head, 1 = tail tip
    local r = (3.2 + 2.6 * math.sin(math.min(1, u * 2.2) * math.pi * 0.5) - 4.6 * math.max(0, u - 0.45)) * scale
    r = math.max(0.6 * scale, r)
    local p = mk(m, "Seg", V3(2 * r, 2 * r, 2 * r), col, Enum.PartType.Ball); p:SetAttribute("I", i); p:SetAttribute("U", u)
  end
  m:SetAttribute("N", n)
  local head = mk(m, "Head", V3(6.5, 5.5, 14) * scale, col); head:SetAttribute("Head", true)
  local snout = mk(m, "Snout", V3(5.5, 5.5, 5.5) * scale, col, Enum.PartType.Ball); snout:SetAttribute("Off", CF(0, -0.3 * scale, -6.5 * scale))
  local jaw = mk(m, "Jaw", V3(5.6, 1.6, 11) * scale, col:Lerp(C(255, 255, 255), 0.2)); jaw:SetAttribute("Off", CF(0, -2.9 * scale, -1 * scale))
  local crest = mk(m, "Crest", V3(0.6, 4, 9) * scale, col:Lerp(C(0, 0, 0), 0.25)); crest:SetAttribute("Off", CF(0, 4.2 * scale, 2 * scale))
  local function att(name, cf) local a = Instance.new("Attachment"); a.Name = name; a.CFrame = cf; a.Parent = head; return a end
  att("RiderSpot", CF(0, 2.75 * scale, 1.5 * scale))
  att("ReinL", CF(-2.5 * scale, 1 * scale, -4 * scale)); att("ReinR", CF(2.5 * scale, 1 * scale, -4 * scale))
  if variant == "colossal" then att("Eye", CF(0, 1.6 * scale, -5 * scale))
  else att("EyeL", CF(-3.2 * scale, 1.3 * scale, -3 * scale)); att("EyeR", CF(3.2 * scale, 1.3 * scale, -3 * scale)) end
  local seg3 = m:FindFirstChild("Seg"); local a = Instance.new("Attachment"); a.Name = "PaintSpot"; a.Parent = seg3
  SV.pose(m, {rise = 1})
  return m
end

-- spine in model space: neck from the waterline (origin) up to the head, the body trailing back under water with S-waves
local function spine(m, p)
  local s = m:GetAttribute("Scale") or 1
  local rise = p.rise or 1; local arc = p.arc or 0.3; local twist = p.twist or 0; local swim = p.swim or 0
  local H = 70 * s * rise
  local pts = {}
  local n = m:GetAttribute("N")
  local L = 220 * s
  for i = 1, n do
    local u = (i - 1) / (n - 1)
    local d = u * L
    local x, y, z
    local neckLen = H * 1.25 + 8 * s
    if d < neckLen then
      local t = d / math.max(neckLen, 1e-3)      -- 0 at the head, 1 at the waterline
      y = H * (1 - t)
      z = -arc * H * 0.45 * sin(t * math.pi) + t * 6 * s
      x = 0
    else
      local k = d - neckLen
      y = -10 * s - 6 * s * sin(k / (22 * s) + swim)
      z = 6 * s + k * 0.95
      x = 10 * s * sin(k / (30 * s) + swim)
    end
    local v = CFrame.Angles(0, rad(twist), 0) * V3(x, y, z)
    pts[i] = v
  end
  return pts
end

function SV.pose(m, p)
  p = p or {}
  local pv = m:GetPivot()
  local pts = spine(m, p)
  local s = m:GetAttribute("Scale") or 1
  local parts, cfs = {}, {}
  local wy = p.waterY
  for _, c in ipairs(m:GetChildren()) do
    if c:IsA("BasePart") then
      local i = c:GetAttribute("I")
      if i then
        local q = pts[i]
        parts[#parts + 1] = c; cfs[#cfs + 1] = pv * CF(q)
        if wy then c.Transparency = ((pv * q).Y < wy - c.Size.Y * 0.5) and 1 or 0 end
      end
    end
  end
  -- head: at the neck top, facing -Z, pitch/yaw
  local top = pts[1]
  local dir = (pts[1] - pts[3]); dir = V3(dir.X, 0, dir.Z); if dir.Magnitude < 1e-3 then dir = V3(0, 0, -1) end
  local hcf = CFrame.lookAt(top, top + V3(0, 0, -1)) * CFrame.Angles(0, rad(p.headYaw or 0) + rad(p.twist or 0), 0) * CFrame.Angles(rad(p.headPitch or 0), 0, 0) * CF(0, 2.5 * s, -3 * s)
  local head = m:FindFirstChild("Head")
  parts[#parts + 1] = head; cfs[#cfs + 1] = pv * hcf
  for _, n in ipairs({"Snout", "Jaw", "Crest"}) do
    local c = m:FindFirstChild(n); local off = c:GetAttribute("Off")
    if n == "Jaw" then off = off * CFrame.Angles(rad(-20 * (p.jaw or 0)), 0, 0) end
    parts[#parts + 1] = c; cfs[#cfs + 1] = pv * hcf * off
  end
  workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
  return m
end

function SV.setPaint(m, on)
  local a = m:FindFirstChild("PaintSpot", true); if not a then return end
  local seg = a.Parent
  local g = seg:FindFirstChild("StubPaint")
  if on and not g then
    g = Instance.new("BillboardGui"); g.Name = "StubPaint"; g.Size = UDim2.fromScale(seg.Size.X * 1.6, seg.Size.X * 0.6); g.AlwaysOnTop = false; g.LightInfluence = 0
    local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Text = "FISH FOOD"; t.TextScaled = true; t.Font = Enum.Font.Bangers; t.TextColor3 = C(255, 230, 60); t.Parent = g
    g.Parent = seg
  elseif g then g.Enabled = on end
end

function SV.splash(m, strength)
  strength = strength or 1
  local s = m:GetAttribute("Scale") or 1
  local f = m:FindFirstChild("StubSplash"); if f then f:Destroy() end
  f = Instance.new("Folder"); f.Name = "StubSplash"; f.Parent = m
  local pv = m:GetPivot()
  local ring = mk(f, "Foam", V3(0.5, 18 * s * strength, 18 * s * strength), C(245, 250, 255), Enum.PartType.Cylinder)
  ring.CFrame = CF(pv.Position + V3(0, 0.2, 0)) * ANG(0, 0, rad(90)); ring.Transparency = 0.3; ring.CanQuery = false
  return f
end

-- world helpers used by the shot code (work with the real module too, through the attachments)
function SV.riderSpot(m) local a = m:FindFirstChild("RiderSpot", true); return a and a.WorldCFrame end
return SV
