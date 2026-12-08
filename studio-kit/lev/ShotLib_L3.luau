-- ReplicatedStorage.ShotLib_L3 (Claude, 12-07): shots 38-54 of "THE LEVIATHAN KNELT TO ME." (the gate, the throne room, the eye)
local L = {}
local RS = game:GetService("ReplicatedStorage")
local H = require(RS:WaitForChild("LevHelp"):Clone())
local M = require(RS:WaitForChild("Motion"):Clone())
local K = H.K
local V3, CF = Vector3.new, CFrame.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp
local function look(a, b) return CFrame.lookAt(a, b) end
local function prepAll(S) local list = {} for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then list[#list + 1] = m end end; M.preload(list, {"idle", "walk", "run", "point", "cheer"}) end
local function eout(x) x = clamp(x, 0, 1); return 1 - (1 - x) ^ 2.4 end
local function hash(i, k) local v = sin(i * 12.9898 + k * 78.233) * 43758.5453; return v - math.floor(v) end
local function hideAll(list, on)
  for _, d in ipairs(list) do
    if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then d.LocalTransparencyModifier = on and 1 or 0 end
  end
end
-- flying debris: pieces leave their base CFrame at ta along v with gravity and spin
local function debris(S, prefix, n, t, ta, v0, spread, hidden)
  for i = 1, n do
    local p = S.act(prefix .. i)
    if p then
      local b = p:GetAttribute("B")
      if b then
        if t < ta then p.CFrame = hidden and CF(0, -500, 0) or b
        else
          local u = t - ta
          local v = v0 + V3((hash(i, 1) - 0.5) * spread, (hash(i, 2) - 0.2) * spread * 0.6, (hash(i, 3) - 0.5) * spread * 0.5)
          local pos = b.Position + v * u + V3(0, -45 * u * u, 0)
          p.CFrame = CF(pos) * (b - b.Position) * CFrame.Angles(u * (hash(i, 4) - 0.5) * 14, u * (hash(i, 5) - 0.5) * 10, u * (hash(i, 6) - 0.5) * 14)
        end
      end
    end
  end
end

-- ======================= 38: the gate =======================
local gateBank
local function gateCtrl(hz, sw)
  return {V3(7000, -80, hz + 160), V3(7000, -50, hz + 125), V3(7000, -20, hz + 92), V3(7000 + sw * 0.3, 0, hz + 62), V3(7000 + sw * 0.6, 9, hz + 32), V3(7000 + sw, 12, hz)}
end
local function gateHz(t)
  local a = H.sm(66.89, 67.05, t) * 22
  local r = H.sm(67.05, 67.16, t) * 3 * (1 - H.sm(67.16, 67.3, t))
  local ram = eout((t - 67.22) / 1.1) * 24
  return 6 - a + r - ram
end
-- 38  66.89-68.38  "and put its head through his gate." inside the gate passage: the portcullis bursts, the head comes at us
L[38] = {t0 = 66.89, t1 = 68.38, light = "golden", need = {"Leviathan", "PBar1"}, settle = 4,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  if not gateBank then
    local gh = workspace.Bank.Worlds.CastleGate.Set["The twin gatehouse"]
    gateBank = {}
    for _, d in ipairs(gh:GetDescendants()) do
      local inP = false; local a = d.Parent
      while a and a ~= gh do if a.Name == "Portcullis" then inP = true end; a = a.Parent end
      if d.Name == "Portcullis" or inP then if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then gateBank[#gateBank + 1] = d end end
    end
  end
  hideAll(gateBank, true)
  local m = S.act("Leviathan")
  local hz = gateHz(t)
  local roar = H.sm(67.25, 67.5, t)
  if m then K.pose(m, gateCtrl(hz, 0.6 * sin(t * 3)), {headDir = V3(0, -0.06, -1).Unit, dorsal = V3(0, 1, 0.2), jaw = 0.05 + 0.5 * roar}) end
  -- the bars: shove at 67.05, burst at 67.3
  local shove = H.sm(67.03, 67.07, t) * (1 - H.sm(67.1, 67.3, t))
  if t < 67.3 then
    for i = 1, 13 do local p = S.act("PBar" .. i); if p then local b = p:GetAttribute("B"); local c = 1 - math.abs(i - 7) / 7; p.CFrame = b * CF(0, 0, -0.9 * shove * c) * CFrame.Angles(rad(-5) * shove * c, 0, 0) end end
    for j = 1, 4 do local p = S.act("PRail" .. j); if p then p.CFrame = p:GetAttribute("B") * CF(0, 0, -0.7 * shove) end end
  else
    debris(S, "PBar", 13, t, 67.3, V3(0, 6, -26), 16)
    debris(S, "PRail", 4, t, 67.3, V3(0, 8, -22), 12)
  end
  if t >= 67.3 and not S._dust then S._dust = true; S.emit("GateDust", 90) end
  local imp = H.sm(67.28, 67.32, t) * (1 - H.sm(67.36, 67.9, t)) + 0.5 * H.sm(67.03, 67.06, t) * (1 - H.sm(67.08, 67.3, t))
  local e = S.ease(k)
  return look(V3(7021, 18, 48):Lerp(V3(7017, 15, 38), e), V3(7000, 14, -22):Lerp(V3(7000, 13, -30), e)), 56, 0.002 + 0.012 * imp
end, focus = function() return 60 end, focusR = 40, far = 0.03}

-- ======================= throne room =======================
local DOOR_T = 68.66
local doorBank, S_chand
local function doors(t)
  if not doorBank then
    doorBank = {}
    local ent = workspace.Bank.Worlds.ThroneRoom.Set:FindFirstChild("Carved heralds' entrance")
    if ent then
      for _, d in ipairs(ent:GetDescendants()) do
        local p = d:IsA("BasePart") and d or ((d:IsA("Decal") or d:IsA("Texture")) and d.Parent:IsA("BasePart") and d.Parent)
        if p then
          local q = p.Position
          if math.abs(q.X - 6000) < 10.5 and q.Y < 15.5 and math.abs(q.Z - 45.5) < 3 then doorBank[#doorBank + 1] = d end
        end
      end
    end
  end
  hideAll(doorBank, t >= DOOR_T)
  if not S_chand then
    S_chand = {}
    for _, d in ipairs(workspace.Bank.Worlds.ThroneRoom:GetDescendants()) do
      if d:IsA("Model") and d.Name == "Forged sunwheel chandelier" then
        local cf = d:GetBoundingBox()
        if cf.Position.Z > -6 then for _, q in ipairs(d:GetDescendants()) do if q:IsA("BasePart") then S_chand[#S_chand + 1] = q elseif q:IsA("Light") then q.Enabled = false end end end
      end
    end
  end
  hideAll(S_chand, true)
end
local function thrHz(t) if t < 68.5 then return 84 end; return 84 - 44 * eout((t - 68.5) / 0.8) end
local function thrCtrl(hz, sw, lift)
  lift = lift or 0
  return {V3(6000, -70, hz + 150), V3(6000, -40, hz + 115), V3(6000, -8, hz + 82), V3(6000 + sw * 0.3, 8, hz + 52), V3(6000 + sw * 0.6, 13 + lift * 0.5, hz + 26), V3(6000 + sw, 14 + lift, hz)}
end
local THD = V3(0, -0.12, -1).Unit
local function thrLev(S, t, opts)
  local m = S.act("Leviathan"); if not m then return end
  opts = opts or {}
  local hz = thrHz(t)
  local sw = 0.8 * sin(t * 1.1)
  local roar = H.sm(68.62, 68.85, t) * (1 - H.sm(69.4, 69.9, t))
  local lift = 1.2 * sin(t * 1.3) * H.sm(69.5, 70.5, t) + (opts.lift or 0)
  local head = K.pose(m, thrCtrl(hz, sw, lift), {headDir = (THD + V3(0, opts.up or 0, 0)).Unit, dorsal = V3(0, 1, 0.25), jaw = 0.05 + 0.55 * roar + (opts.jaw or 0)})
  S._levHead = head
  return head
end
local CAGED = {"C_Phoenix", "C_Unicorn", "C_DragonB", "C_DragonG", "C_DragonP", "C_WarBear", "C_Griffin", "C_DireWolf"}
local function cages(S, t, bowAt)
  for i, n in ipairs(CAGED) do
    local m = S.act(n)
    if m then
      local base = m:GetAttribute("Base")
      local ord = m:GetAttribute("Ord") or i
      local b = bowAt and H.sm(bowAt + (ord - 1) * 0.16, bowAt + (ord - 1) * 0.16 + 0.55, t) or 0
      if base then m:PivotTo(base * CFrame.Angles(-rad(15) * b + 0.012 * sin(t * 2.1 + i), 0, 0)) end
      S.cj(m, "Neck", CFrame.Angles(-rad(34) * b + 0.05 * sin(t * 1.7 + i), 0.14 * sin(t * 0.9 + i * 2) * (1 - b), 0))
      S.cj(m, "Head", CFrame.Angles(-rad(22) * b, 0, 0))
      if m:FindFirstChild("WingL", true) then pcall(S.wings, m, 0.12 + 0.12 * (1 - b), 0) end
    end
  end
end
local TAGS = {{"T_Phoenix", 5988, 10}, {"T_Unicorn", 5988, -2}, {"T_Dragons", 5988, -14}, {"T_WarBear", 6012, 10}, {"T_Griffin", 6012, -2}, {"T_DireWolf", 6012, -14}}
local function cageTags(S, t, show)
  for i, g in ipairs(TAGS) do
    local s = show and H.sm(show + i * 0.08, show + i * 0.08 + 0.25, t) or 0
    H.tag(S, g[1], V3(g[2], 13.2, g[3]), s, 1 - H.sm(show or 0, (show or 0) + 0.5, t))
  end
end
local function king(S, t, face)
  local kg = S.act("King")
  if kg then
    M.idle(kg, t, 0.7)
    S.face(kg, face or "smug")
  end
  for i, n in ipairs({"GuardL", "GuardR"}) do local g = S.act(n); if g then M.idle(g, t, i * 1.3) end end
  return kg
end
local function kingHead(kg) local h = kg and kg:FindFirstChild("Head"); return h and h.Position or V3(6000, 7.6, -28.5) end
local function rider(S, t, head)
  local h = S.act("Hero")
  if h and head then H.heroOnHead(S, h, head, 0); M.idle(h, t, 0.3) end
  return h
end
local function heroHeadPos(h) local hd = h and h:FindFirstChild("Head"); return hd and hd.Position or (h and h:GetPivot().Position + V3(0, 1.5, 0)) or V3(6000, 26, 24) end
local function throne(S, t, opts)
  opts = opts or {}
  local LG = game.Lighting
  LG.ExposureCompensation = -0.55
  local bl = LG:FindFirstChildOfClass("BloomEffect"); if bl then bl.Intensity = 0.3 end
  doors(t)
  local head = thrLev(S, t, opts.lev)
  local h = rider(S, t, head)
  cages(S, t, opts.bowAt)
  cageTags(S, t, opts.tags)
  debris(S, "Plank", 12, t, DOOR_T, V3(0, 5, -24), 18, true)
  local gfill = S.act("HeroGlow")
  if gfill and h then gfill.CFrame = CF(heroHeadPos(h) + V3(0, 2, -6)); local l = gfill:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 1.6 end end
  if t >= DOOR_T and not S._dd then S._dd = true; S.emit("DoorDust", 80) end
  for _, n in ipairs({"TagQ", "TagM", "TagB", "TagO"}) do if not (opts.keepTags and opts.keepTags[n]) then H.tag(S, n, V3(0, -200, 0), 0, 0) end end
  return head, h
end

-- 39  68.38-71.02  "Inside, the walls were lined with cages." the head smashes through the doors at the end of the hall
L[39] = {t0 = 68.38, t1 = 71.02, light = "golden", need = {"Leviathan", "C_Phoenix", "King"}, settle = 5,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  throne(S, t, {tags = 69.9})
  king(S, t, "smug")
  local imp = H.sm(DOOR_T - 0.02, DOOR_T + 0.02, t) * (1 - H.sm(DOOR_T + 0.05, DOOR_T + 0.6, t))
  local e = S.ease(k)
  return look(V3(6009, 27, -41):Lerp(V3(6008, 24, -38), e), V3(6000, 11, 44):Lerp(V3(6000, 10, 26), e)), 66, 0.0025 + 0.01 * imp
end, focus = function() return 40 end, focusR = 40, far = 0.03}
-- 40  71.02-73.05  "Every rare creature he ever took." dolly past the west cages, tags over each
L[40] = {t0 = 71.02, t1 = 73.05, light = "golden", need = {"C_Phoenix", "T_Phoenix"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  throne(S, t, {tags = 0})
  king(S, t, "smug")
  local e = S.ease(k)
  return look(V3(6003.5, 5.2, -27):Lerp(V3(6003, 5.6, -17), e), V3(5989, 8, -6):Lerp(V3(5989, 8.4, 4), e)), 56, 0.0015
end, focus = function() return 16 end, focusR = 12, far = 0.06}
-- 41  73.05-75.17  "The king wasn't scared. He was smiling."
L[41] = {t0 = 73.05, t1 = 75.17, light = "golden", need = {"King"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  throne(S, t, {tags = 0})
  local kg = king(S, t, "smug")
  local kh = kingHead(kg)
  local e = S.ease(k)
  return look(V3(6006.5, 2.4, -13):Lerp(V3(6005, 2.8, -16), e), V3(6000, 6.2, -29)), 50, 0.0012
end, focus = function() return 15 end, focusR = 6, far = 0.15}
-- 42  75.17-78.87  the king: "A Leviathan only bows to something rarer than it is."
L[42] = {t0 = 75.17, t1 = 78.87, light = "golden", need = {"King"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  throne(S, t, {tags = 0})
  local kg = king(S, t, "smug")
  if kg then M.talk(kg, t, "King", 1.15); M.lookAt(kg, kingHead(kg) + V3(0, 1.5 + 0.6 * sin(t * 1.4), 12), 0.5) end
  local kh = kingHead(kg)
  local e = S.ease(k)
  return look(kh + V3(-4.4, -1.3, 9.4):Lerp(V3(-3.5, -1.1, 8.0), e), kh + V3(0, 0.1, 0)), 40, 0.0012
end, focus = function() return 9 end, focusR = 3, far = 0.3}
-- 43  78.87-80.68  "So, boy. What are you?" over the king's shoulder, up at me on the Leviathan
L[43] = {t0 = 78.87, t1 = 80.68, light = "golden", need = {"King", "Hero"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head, h = throne(S, t, {tags = 0})
  local kg = king(S, t, "smug")
  if kg then M.talk(kg, t, "King", 1.15); M.gesture(kg, t, "point", 79.45, {holdAt = 0.6}); M.lookAt(kg, heroHeadPos(h), 0.7) end
  if h then S.hface(h, "grin0") end
  local kh = kingHead(kg)
  local e = S.ease(k)
  return look(kh + V3(4.4, -0.4, -1.4):Lerp(V3(4.0, -0.5, -1.7), e), heroHeadPos(h):Lerp(kh, 0.16)), 40, 0.0012
end, focus = function() return 30 end, focusR = 30, far = 0.04}
-- hero tag sequence over my head
local function heroTags(S, t, h, cam)
  local hp = heroHeadPos(h) + V3(0, 3.4, 0)
  local q = H.sm(80.82, 81.05, t) * (1 - H.sm(82.2, 82.27, t))
  local m = H.sm(82.27, 82.4, t) * (1 - H.sm(83.33, 83.4, t))
  local b = H.sm(83.4, 83.55, t) * (1 - H.sm(85.05, 85.11, t))
  local o = H.sm(85.11, 85.3, t)
  local gl = (H.sm(83.3, 83.4, t) * (1 - H.sm(83.5, 83.7, t)) + H.sm(85.0, 85.1, t) * (1 - H.sm(85.15, 85.35, t)))
  local jit = V3(sin(t * 97) * 0.5, cos(t * 83) * 0.4, 0) * gl
  H.tag(S, "TagQ", hp + jit, q, 1 - H.sm(80.82, 81.2, t))
  H.tag(S, "TagM", hp + jit, m, 1 - H.sm(82.27, 82.6, t))
  H.tag(S, "TagB", hp + jit + V3(0, 0.1, 0), b * (1 + 0.06 * sin(t * 40) * (1 - H.sm(83.4, 84.2, t))), 1 - H.sm(83.4, 83.8, t))
  H.tag(S, "TagO", hp + V3(0, 0.6, 0), o, 1 - H.sm(85.11, 85.6, t))
  return o
end
local function glow(S, t, h, amt)
  local g = S.act("HeroGlow"); if not g then return end
  g.CFrame = CF(heroHeadPos(h) + V3(0, 1.5, -4))
  local l = g:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 1.6 + 6 * amt end
end
-- 44  80.68-82.27  "A number lit up over my head."
L[44] = {t0 = 80.68, t1 = 82.27, light = "golden", need = {"Hero", "TagQ"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head, h = throne(S, t, {tags = 0, keepTags = {TagQ = true, TagM = true, TagB = true, TagO = true}})
  king(S, t, "smug")
  if h then S.hface(h, "grin1"); M.lookAt(h, heroHeadPos(h) + V3(0, 6, -2), 0.5) end
  heroTags(S, t, h)
  local hp = heroHeadPos(h)
  local e = S.ease(k)
  return look(hp + V3(4.6, -2.6, -15):Lerp(V3(3.7, -2.1, -13), e), hp + V3(0, 2.4, 0)), 52, 0.0015
end, focus = function() return 9 end, focusR = 5, far = 0.15}
-- 45  82.27-85.11  "Not one in a million. Not one in a billion."
L[45] = {t0 = 82.27, t1 = 85.11, light = "golden", need = {"Hero", "TagM"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head, h = throne(S, t, {tags = 0, keepTags = {TagQ = true, TagM = true, TagB = true, TagO = true}})
  local kg = king(S, t, "smug")
  if kg then M.lookAt(kg, heroHeadPos(h), 0.7) end
  if h then S.hface(h, "grin1") end
  heroTags(S, t, h)
  local hp = heroHeadPos(h)
  local gl = H.sm(83.3, 83.4, t) * (1 - H.sm(83.5, 83.8, t))
  local e = S.ease(k)
  return look(hp + V3(-8, 3.5, -19):Lerp(V3(-6, 3.8, -15), e), hp + V3(0, 2.6, 0)), S.lerp(56, 50, e), 0.0015 + 0.008 * gl
end, focus = function() return 30 end, focusR = 20, far = 0.05}
-- 46  85.11-86.83  "One of one." gold tag, a ring of light bursts out, low and wide
L[46] = {t0 = 85.11, t1 = 86.83, light = "golden", need = {"Hero", "TagO", "HeroRing"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head, h = throne(S, t, {tags = 0, keepTags = {TagQ = true, TagM = true, TagB = true, TagO = true}, lev = {lift = 1.5 * H.sm(85.2, 86, t)}})
  local kg = king(S, t, "smug")
  if kg then M.lookAt(kg, heroHeadPos(h), 0.7) end
  if h then S.hface(h, "grin2"); M.gesture(h, t, "cheer", 85.25, {holdAt = 0.5}) end
  local o = heroTags(S, t, h)
  glow(S, t, h, H.sm(85.11, 85.3, t) * (1 - 0.4 * H.sm(85.6, 86.5, t)))
  local fp = (h and h:GetPivot().Position or V3(6000, 22, 24)) - V3(0, (h and h:GetAttribute("Hip") or 3) - 0.2, 0)
  H.ring(S, "HeroRing", t, 85.15, fp, 26)
  local imp = H.sm(85.11, 85.16, t) * (1 - H.sm(85.2, 85.7, t))
  local e = S.ease(k)
  local hp = heroHeadPos(h)
  return look(hp + V3(16, -4, -14):Lerp(V3(13, -3, -11), e), hp + V3(0, 2.2, 0)), 62, 0.002 + 0.01 * imp
end, focus = function() return 26 end, focusR = 26, far = 0.04}
-- 47  86.83-89.45  "Every creature in his cages bowed. To me." the east cages, one after another
L[47] = {t0 = 86.83, t1 = 89.45, light = "golden", need = {"C_WarBear", "C_Griffin"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  local head, h = throne(S, t, {tags = nil, bowAt = 86.95, keepTags = {TagO = true}})
  local kg = king(S, t, "smug")
  if h then S.hface(h, "grin2") end
  glow(S, t, h, 0.4)
  H.tag(S, "TagO", heroHeadPos(h) + V3(0, 4, 0), 1, 0)
  local e = S.ease(k)
  return look(V3(5998, 4.2, -26):Lerp(V3(5998.5, 4.8, -16), e), V3(6011, 4.6, -6):Lerp(V3(6010, 6.5, 8), e)), 58, 0.0015
end, focus = function() return 16 end, focusR = 10, far = 0.08}
-- 48  89.45-90.85  "The king stopped smiling."
L[48] = {t0 = 89.45, t1 = 90.85, light = "golden", need = {"King"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  throne(S, t, {bowAt = 80})
  local f = t < 89.9 and "smug" or (t < 90.25 and "deadpan" or "angry")
  local kg = king(S, t, f)
  local kh = kingHead(kg)
  local e = S.ease(k)
  return look(kh + V3(2.9, -0.5, 5.4):Lerp(V3(2.3, -0.4, 4.4), e), kh + V3(0, 0, 0)), 40, 0.001
end, focus = function() return 5.5 end, focusR = 2.5, far = 0.35}
-- 49  90.85-91.89  "He stamped his foot." dust ring off the dais, the hall shakes
L[49] = {t0 = 90.85, t1 = 91.89, light = "golden", need = {"King", "StampRing"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  throne(S, t, {bowAt = 80})
  local kg = king(S, t, "angry")
  if kg then
    local lift = H.sm(90.95, 91.2, t) * (1 - H.sm(91.24, 91.32, t))
    local stomp = H.sm(91.24, 91.32, t) * (1 - H.sm(91.5, 91.85, t))
    M.over(kg, {rh = {rad(48) * lift, 0, 0}, rk = {rad(-62) * lift, 0, 0}, waist = {rad(-6) * stomp, 0, 0}, root = CF(0, -0.25 * stomp, 0)})
  end
  if t >= 91.3 and not S._st then S._st = true; S.emit("StampDust", 22) end
  H.ring(S, "StampRing", t, 91.3, V3(6000, 2.75, -28), 14)
  local imp = H.sm(91.28, 91.32, t) * (1 - H.sm(91.36, 91.85, t))
  local e = S.ease(k)
  return look(V3(6006.5, 3.0, -20.5):Lerp(V3(6005.6, 2.8, -22.2), e), V3(6000, 4.4, -28.5)), 58, 0.0015 + 0.02 * imp
end, focus = function() return 14 end, focusR = 8, far = 0.1}

-- ======================= 50-54: the black rock =======================
local function turtle(S, t)
  local tt = S.act("BigTurtle"); if not tt then return end
  local base = tt:GetAttribute("Base"); if not base then return end
  local r = 14 * eout((t - 94.84) / 1.7) + 0.8 * sin(t * 1.2) * H.sm(95.5, 96.7, t)
  local tilt = rad(3) * H.sm(94.84, 95.6, t) * (1 - H.sm(95.8, 96.8, t))
  local cf = base * CFrame.Angles(tilt, 0, 0) + V3(0, r, 0)
  tt:PivotTo(cf)
  local rel = tt:GetAttribute("EyeRel")
  local ef = tt:FindFirstChild("TurtleEye")
  if rel and ef then
    local ecf = cf * rel
    local op = H.sm(93.38, 93.75, t)
    local g, pu, so = ef:FindFirstChild("EyeGlow"), ef:FindFirstChild("Pupil"), ef:FindFirstChild("Socket")
    if so then so.CFrame = ecf * CF(0, 0, 0.9) end
    if g then g.Size = V3(11, 0.6 + 11.4 * op, 4); g.CFrame = ecf; local l = g:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 0.6 + 4.4 * op end end
    if pu then pu.Size = V3(1.6, 0.5 + 9.5 * op, 0.6); pu.CFrame = ecf * CF(0.4 * sin(t * 1.7) * op, 0, -1.9) end
  end
  if t > 94.9 and not S._rs then S._rs = true; for i = 1, 4 do S.rate("RiseSpray" .. i, 160) end end
  if t > 96.9 and S._rs and not S._rs2 then S._rs2 = true; for i = 1, 4 do S.rate("RiseSpray" .. i, 30) end end
  return tt, cf
end
local function eyePos(S)
  local tt = S.act("BigTurtle"); local ef = tt and tt:FindFirstChild("TurtleEye"); local g = ef and ef:FindFirstChild("EyeGlow")
  return g and g.CFrame or CF(13916, 20, -141)
end
local THEAD = V3(13895, 17, -148)
-- Leviathan off the turtle's nose: body from the harbor side, head up facing the turtle
local function extCtrl(hy, sw)
  return {V3(14005, -90, -40), V3(14000, -50, -60), V3(13990, -14, -80), V3(13981 + sw * 0.3, 10 + (hy - 30) * 0.3, -98), V3(13974 + sw * 0.6, hy * 0.75, -108), V3(13967 + sw, hy, -118)}
end
local function extLev(S, t, hy, jaw)
  local m = S.act("Leviathan"); if not m then return end
  local sw = 1.2 * sin(t * 1.1)
  local c = extCtrl(hy, sw)
  local tgt = THEAD + V3(0, 14 + 10, 0)
  local hd = (tgt - c[6]).Unit
  local head = K.pose(m, c, {headDir = hd, dorsal = V3(0.3, 1, 0.3).Unit, jaw = jaw or 0.05})
  S._levHead = head
  local h = S.act("Hero"); if h then H.heroOnHead(S, h, head, 0); M.idle(h, t, 0.3); S.hface(h, "grin2") end
  local w = S.act("Wake"); if w then w.CFrame = CF(13990, -6.4, -82) end
  return head, h
end
-- 50  91.89-94.84  "And the black rock under his castle opened one eye."
L[50] = {t0 = 91.89, t1 = 94.84, light = "golden", need = {"BigTurtle"}, settle = 5,
init = function(S) prepAll(S) end,
update = function(t, k, S)
  turtle(S, t)
  local ecf = eyePos(S)
  local n = ecf.LookVector
  local e = S.ease(clamp(k * 1.15, 0, 1))
  local ep = ecf.Position
  return look(ep + n * S.lerp(75, 24, e) + V3(0, S.lerp(26, 3, e), 0), ep:Lerp(ep + V3(-20, 22, -30), 1 - e)), S.lerp(58, 44, e), 0.0015
end, focus = function() return 30 end, focusR = 30, far = 0.04}
-- 51  94.84-96.69  "His castle was sitting on his creature." the rock rises out of the bay
L[51] = {t0 = 94.84, t1 = 96.69, light = "golden", need = {"BigTurtle", "RiseSpray1"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  turtle(S, t)
  local e = S.ease(k)
  return look(V3(14012, 10, -52):Lerp(V3(14008, 13, -58), e), V3(13890, 26, -190):Lerp(V3(13890, 38, -190), e)), 62, 0.002
end, focus = function() return 150 end, focusR = 100, far = 0.02}
-- 52  96.69-98.77  "It was ten times bigger than mine."
L[52] = {t0 = 96.69, t1 = 98.77, light = "golden", need = {"BigTurtle", "Leviathan"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  turtle(S, t)
  extLev(S, t, 30 + 1.5 * sin(t * 1.3))
  local e = S.ease(k)
  return look(V3(13800, 40, -40):Lerp(V3(13806, 42, -46), e), V3(13935, 30, -150)), 66, 0.0015
end, focus = function() return 150 end, focusR = 120, far = 0.02}
-- 53  98.77-100.97  "My Leviathan did not bow." it rears up taller, facing the rock
L[53] = {t0 = 98.77, t1 = 100.97, light = "golden", need = {"BigTurtle", "Leviathan"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  turtle(S, t)
  local hy = 30 + 26 * eout((t - 98.9) / 1.0)
  local head = extLev(S, t, hy)
  local hp = head and head.Position or V3(13967, hy, -118)
  local e = S.ease(k)
  return look(V3(14002, 4, -92):Lerp(V3(14000, 4.5, -96), e), hp:Lerp(THEAD + V3(0, 24, 0), 0.35)), 60, 0.002
end, focus = function() return 60 end, focusR = 50, far = 0.03}
-- 54  100.97-102.10  "It showed its teeth." close on the jaw opening, push in
L[54] = {t0 = 100.97, t1 = 102.10, light = "golden", need = {"Leviathan", "RoarSpray2"},
init = function(S) prepAll(S) end,
update = function(t, k, S)
  turtle(S, t)
  local jaw = 0.05 + 0.95 * H.sm(101.1, 101.45, t)
  local head = extLev(S, t, 56, jaw)
  if head then
    local sp = S.act("RoarSpray2"); if sp then sp.CFrame = head * CF(0, -0.5 * K.H, -3.6 * K.H) end
    if t > 101.3 and not S._rr then S._rr = true; S.rate("RoarSpray2", 90) end
  end
  local hc = head or CF(13967, 56, -118)
  local e = S.ease(k)
  local from = hc.Position + hc.LookVector * S.lerp(40, 30, e) + hc.RightVector * S.lerp(12, 9, e) + V3(0, S.lerp(-6, -8, e), 0)
  local imp = H.sm(101.3, 101.4, t)
  return look(from, hc.Position + hc.LookVector * 7 + V3(0, -4.5, 0)), 52, 0.002 + 0.004 * imp
end, focus = function() return 24 end, focusR = 12, far = 0.08}
return L
