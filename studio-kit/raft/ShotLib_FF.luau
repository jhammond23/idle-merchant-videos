-- ReplicatedStorage.ShotLib_FF (Claude, 12-11): the filmed shots of "FISH FOOD" that need no finished serpent.
-- Keys 601-655 = shot numbers. Times come from FFCommon.LS (the real voice). Every fn runs on LOCAL seconds (lt = -0.5 .. dur+0.5).
-- People are animated with Motion (Roblox R15 idle / laugh / point / cheer / wave, sampled at story time); talking via FF_LipSync.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local Lg = game:GetService("Lighting")
local K = require(RS:WaitForChild("FFCommon"):Clone())
local S0 = require(RS:WaitForChild("ShotCore")); K.regLights(S0)
local M = require(RS:WaitForChild("Motion"))
local HF = require(RS:WaitForChild("HeroFaceKit"))
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, clamp, pi, abs = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs
local O = K.O
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function eout(x) x = clamp(x, 0, 1); return 1 - (1 - x) ^ 2.6 end
local function ein(x) x = clamp(x, 0, 1); return x ^ 2.2 end
local function lerp(a, b, x) return a + (b - a) * x end
local function look(a, b, up) return CFrame.lookAt(a, b, up or Vector3.yAxis) end

-- ===== lip sync for the in-scene lines (FF_LipSync) =====
if not M._ffLips then
  M._ffLips = true
  local LSD
  function M.lipAt(who, t)
    LSD = LSD or require(RS:WaitForChild("FF_LipSync"))
    for _, w in ipairs(LSD) do
      if w.who == who and t >= w.t0 and t < w.t1 then
        local x = (t - w.t0) * 100; local i = math.floor(x); local f = x - i
        local function g(a) local v0, v1 = a[i + 1] or 0, a[i + 2] or 0; return (v0 + (v1 - v0) * f) / 99 end
        return g(w.jaw), g(w["round"]), g(w.wide), true
      end
    end
    return 0, 0, 0, false
  end
end
-- the hero's talking face set (HeroFaceKit grin0/1/2/O) from the lip values
local function heroTalk(m, t, rest)
  local j, r, w, on = M.lipAt("Hero", t)
  local name = rest or "grin0"
  if on then
    if r > 0.45 and j > 0.25 then name = "grinO" elseif j > 0.45 then name = "grin2" elseif j > 0.14 then name = "grin1" else name = "grin0" end
  end
  if m:GetAttribute("HeroFace") ~= name then pcall(HF.set, m, name) end
end

-- ===== poses (radians; shoulder/hip +X = forward, elbow/knee flex, neck +X = look up, waist -X = lean forward) =====
local P = {
  hug = {neck = {-0.35, 0, 0}, waist = {0.2, 0, 0}, rs = {0.85, 0, -0.28}, re = {1.55, 0, 0}, ls = {0.85, 0, 0.28}, le = {1.55, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.2, 0, 0}, lk = {-2.2, 0, 0}},
  sitLook = {neck = {0.35, 0, 0}, waist = {0.12, 0, 0}, rs = {0.85, 0, -0.28}, re = {1.55, 0, 0}, ls = {0.85, 0, 0.28}, le = {1.55, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.2, 0, 0}, lk = {-2.2, 0, 0}},
  kneel = {waist = {-0.35, 0, 0}, neck = {-0.3, 0, 0}, rs = {0.95, 0, 0.18}, re = {0.3, 0, 0}, ls = {0.95, 0, -0.18}, le = {0.3, 0, 0}, rh = {1.35, 0, 0.12}, lh = {1.35, 0, -0.12}, rk = {-2.3, 0, 0}, lk = {-2.3, 0, 0}},
  arms = {rs = {0.75, 0, -0.55}, re = {1.9, 0, 0}, ls = {0.75, 0, 0.55}, le = {1.9, 0, 0}},
  gasp = {waist = {0.12, 0, 0}, neck = {0.12, 0, 0}, rs = {0.5, 0, 0.25}, re = {1.4, 0, 0}, ls = {0.5, 0, -0.25}, le = {1.4, 0, 0}},
}
L.P = P

-- persistent crowd members too close to a camera path are moved away for that shot only (client-local), and put back at the next init
_G.FF_HID = _G.FF_HID or {}
local function restoreHidden()
  for m, cf in pairs(_G.FF_HID) do if m.Parent then if m:IsA("BasePart") then m.CFrame = cf; m.Size = m:GetAttribute("OrigSize") or m.Size else m:PivotTo(cf) end end end
  _G.FF_HID = {}
end
-- the pier's west rail ends before the tip (the kick shots need the wing clear)
local function shortRail()
  local pier = workspace.FF:FindFirstChild("Pier", true); if not pier then return end
  for _, r in ipairs(pier:GetChildren()) do
    if r.Name == "Rail" and r:IsA("BasePart") and r.Position.X < 64000 then
      _G.FF_HID[r] = r.CFrame; r:SetAttribute("OrigSize", r.Size)
      local z0 = r.Position.Z - r.Size.Z / 2; local z1 = -1867
      r.Size = V3(r.Size.X, r.Size.Y, z1 - z0); r.CFrame = CF(r.Position.X, r.Position.Y, (z0 + z1) / 2)
    end
  end
end
local function hideNear(folderName, pts, r)
  local f = workspace.FF:FindFirstChild(folderName); if not f then return 0 end
  local n = 0
  for _, m in ipairs(f:GetChildren()) do
    if m:IsA("Model") then
      local p = m:GetPivot().Position
      for _, q in ipairs(pts) do if (V3(p.X, 0, p.Z) - V3(q.X, 0, q.Z)).Magnitude < r then _G.FF_HID[m] = m:GetPivot(); m:PivotTo(m:GetPivot() + V3(0, -400, 0)); n = n + 1; break end end
    end
  end
  return n
end

-- ===== shot factory =====
local PAD = 0.5
local function mk(n, light, fn, o)
  o = o or {}
  local t0, t1 = K.LS[n - 600], K.LS[n - 599]
  L[n] = {t0 = t0 - PAD, t1 = t1 + PAD, light = light, settle = o.settle or 1.5, need = o.need, quick = o.quick,
    far = o.far or 0.25, focusR = o.focusR or 40,
    focus = function(t, S) local d = o.focus; if type(d) == "function" then return d(t - t0, t1 - t0, S) end; return d or 60 end,
    init = function(S)
      pcall(function() workspace.Terrain.Decoration = false end)
      S._ffLt = nil; S._ffOver = nil
      restoreHidden()
      K.light(light, o.over)
      if _G.FF_LASTLIGHT ~= light then _G.FF_LASTLIGHT = light; task.wait(o.probe or 7) end
      if o.init then o.init(S, t1 - t0, t0) end
    end,
    update = function(t, k, S)
      K.light(S._ffLt or light, S._ffOver or o.over)
      local a, b, c = fn(t - t0, t1 - t0, S, t)
      local ca = workspace:GetAttribute("FFCAM")
      if ca and ca ~= "" then local q = {}; for w in ca:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end; return look(V3(q[1], q[2], q[3]), V3(q[4], q[5], q[6])), q[7] or 60, 0.001 end
      return a, b, c
    end}
  return L[n]
end
L.mk = mk

-- ===== helpers =====
local function act(S, n) return S.stage:FindFirstChild(n, true) end
local function mark(S, key) local m = S.stage:FindFirstChild("Marks"); return m and m:GetAttribute(key) end
local function humans(folder, out, center, r)
  out = out or {}
  if folder then for _, m in ipairs(folder:GetChildren()) do
    if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and (not center or (m:GetPivot().Position - center).Magnitude < r) then out[#out + 1] = m end
  end end
  return out
end
local function town(center, r) return humans(workspace.FF:FindFirstChild("Town"), nil, center, r) end
local function isles(center, r) return humans(workspace.FF:FindFirstChild("Isles"), nil, center, r) end
local function prefixed(S, pre) local l = {}; for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m.Name:sub(1, #pre) == pre and m:FindFirstChildOfClass("Humanoid") then l[#l + 1] = m end end; return l end
local ANIMS = {"idle", "laugh", "point", "cheer", "wave"}
local FACE = {laugh = "laugh", point = "laugh", cheer = "smile", wave = "smile", idle = "smile", gasp = "shock", arms = "smile"}
-- give every member of list a mood from mix ({{mood, weight}, ...}); gestures start at ts0 + a per-person jitter
local function crowd(S, list, mix, ts0, jitter, face)
  local cr = {}
  local tot = 0; for _, e in ipairs(mix) do tot = tot + e[2] end
  for i, m in ipairs(list) do
    local sd = m:GetAttribute("Seed") or (i * 0.37)
    local r = ((i * 0.6180339 + sd * 0.13) % 1) * tot
    local mood = mix[1][1]
    for _, e in ipairs(mix) do if r < e[2] then mood = e[1]; break end; r = r - e[2] end
    cr[#cr + 1] = {m = m, sd = sd, mood = mood, ts = (ts0 or 0) + ((sd * 0.37) % 1) * (jitter or 0.6)}
    pcall(S.face, m, face or FACE[mood] or "smile")
  end
  return cr
end
local function prep(list, timeout) M.preload(list, ANIMS, timeout or 10) end
-- per frame: o.look = world point heads turn to; o.freeze = story time when everyone stops (laughs hold, faces go to shock)
local function tick(S, cr, t, o)
  o = o or {}
  for _, c in ipairs(cr) do
    local m, sd, mood, ts = c.m, c.sd, c.mood, c.ts
    local hold = o.freeze and (t > o.freeze) and (o.freeze - ts) or nil
    if mood == "laugh" then M.gesture(m, t, "laugh", ts, {loop = true, seed = sd, holdAt = hold})
    elseif mood == "point" then M.gesture(m, t, "point", ts, {seed = sd, holdAt = hold or 0.85, holdEnd = true})
    elseif mood == "cheer" then M.gesture(m, t, "cheer", ts, {loop = true, seed = sd, holdAt = hold})
    elseif mood == "wave" then M.gesture(m, t, "wave", ts, {loop = true, seed = sd, holdAt = hold})
    elseif mood == "gasp" then M.idle(m, t, sd); M.over(m, P.gasp)
    elseif mood == "arms" then M.idle(m, t, sd); M.over(m, P.arms)
    else M.idle(m, t, sd) end
    if o.look and (mood == "idle" or mood == "gasp" or mood == "arms" or (hold and mood ~= "point")) then M.lookAt(m, o.look, 0.55) end
    if o.freeze and t > o.freeze and not c.frozen then c.frozen = true; pcall(S.face, m, "shock") end
  end
end
local function kidFace(S, m, name) if m then pcall(HF.prepareHead, m); pcall(HF.set, m, name) end end
local function idle(m, t, sd, over) if m then M.idle(m, t, sd or 0); if over then M.over(m, over) end end end
-- rigid follow: keep a model at a fixed offset from a moving frame
local function follow(m, base, off) if m then m:PivotTo(base * off) end end

-- the harbor opening: the kid on his raft on the pier-tip boards, the smug son beside him
local function opening(S, t, kidPose)
  local kid, son = act(S, "HeroKid"), act(S, "CaptainSon")
  idle(kid, t, 1.3, kidPose or P.hug)
  if son then
    M.idle(son, t, 0.4)
    local tap = sin(t * 7) * 0.22
    M.over(son, {rs = {0.55 + tap, 0, 0.12}, re = {1.25 + tap * 0.5, 0, 0}, ls = {0.45, 0, -0.1}, le = {1.3, 0, 0}, neck = {0.06, 0.25, 0}})
  end
end
local function openingInit(S, mix, center, r, ts0, kidF)
  S._cr = crowd(S, town(center or V3(64000, 5, -1950), r or 260), mix, ts0, 0.9)
  local list = {}; for _, c in ipairs(S._cr) do list[#list + 1] = c.m end
  local kid, son = act(S, "HeroKid"), act(S, "CaptainSon")
  if kid then list[#list + 1] = kid end; if son then list[#list + 1] = son end
  prep(list)
  kidFace(S, kid, kidF or "overlooked")
  if son then pcall(S.face, son, "smug") end
end

-- ================= 602  the weakest kid gets  (high crane over the bunting, sinking) =================
mk(602, "ff_gold", function(lt, dur, S, t)
  opening(S, t)
  tick(S, S._cr, t)
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = V3(64016, 28, -1790):Lerp(V3(64010, 16, -1808), u)
  local tgt = V3(63992, 8, -1990):Lerp(V3(63989, 11, -1990), u)
  return look(pos, tgt), 64, 0.0015
end, {need = {"HeroKid", "CaptainSon"}, focus = 90, focusR = 220, far = 0.08,
  init = function(S) openingInit(S, {{"cheer", 3}, {"wave", 2}, {"idle", 2}, {"laugh", 1}}, nil, 300, -1.5, "overlooked") end})

-- ================= 603  pushed out to sea on a raft.  (low over the water, pushing in at the pier tip) =================
mk(603, "ff_gold", function(lt, dur, S, t)
  opening(S, t)
  tick(S, S._cr, t)
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = V3(64003.5, 10.8, -1798):Lerp(V3(64002, 10.4, -1820), u)
  return look(pos, V3(63999.5, 7.0, -1862)), 50, 0.002
end, {need = {"HeroKid"}, focus = function(lt) return 44 - 22 * sm(-0.4, 2.1, lt) end, focusR = 30, far = 0.25,
  init = function(S) openingInit(S, {{"laugh", 4}, {"point", 3}, {"idle", 1}}, nil, 300, 1.6, "overlooked") end})

-- ================= 604  This year, it was me.  (slow push down onto the kid on his raft) =================
mk(604, "ff_gold", function(lt, dur, S, t)
  opening(S, t, P.sitLook)
  tick(S, S._cr, t)
  local H = mark(S, "kidHead")
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = H + V3(0.9, 3.4, -6.6):Lerp(V3(0.5, 2.3, -4.3), u)
  return look(pos, H + V3(0, -0.5, 0)), 44, 0.0015
end, {need = {"HeroKid"}, focus = function(lt, dur) return 7.4 - 2.6 * sm(-0.4, dur + 0.4, lt) end, focusR = 1.6, far = 0.55,
  init = function(S) openingInit(S, {{"laugh", 3}, {"point", 1}, {"idle", 1}}, V3(64000, 5, -1880), 70, 0, "overlooked") end})

-- ================= 605  The captain's son  (low angle up at him against the bunting) =================
mk(605, "ff_gold", function(lt, dur, S, t)
  opening(S, t)
  tick(S, S._cr, t)
  local H = mark(S, "sonHead")
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = H + V3(1.4, -4.0, 8.0):Lerp(V3(1.1, -3.9, 7.0), u)
  return look(pos, H + V3(0, -0.3, 0)), 44, 0.0015
end, {need = {"CaptainSon"}, focus = 5.5, focusR = 2.5, far = 0.45,
  init = function(S) openingInit(S, {{"laugh", 3}, {"cheer", 1}, {"idle", 1}}, V3(64000, 5, -1900), 120, 0, "overlooked") end})

-- ================= 606  carved two words into my raft.  (macro over the planks: FISH FO and the O being carved) =================
mk(606, "ff_gold", function(lt, dur, S, t)
  local son = act(S, "CaptainSon")
  if son then
    M.idle(son, t, 0.4)
    local w = t * 9
    M.over(son, {waist = {-0.45, 0.2, 0}, neck = {0.5, 0.65, 0}, rh = {1.25, 0, 0.12}, lh = {1.25, 0, -0.12}, rk = {-2.0, 0, 0}, lk = {-2.0, 0, 0},
      rs = {0.95 + 0.12 * sin(w), 0, 0.18 + 0.08 * cos(w)}, re = {0.85 + 0.12 * cos(w), 0, 0}, ls = {0.55, 0, -0.35}, le = {1.0, 0, 0}})
  end
  -- the O grows as he scrapes
  local deck = S._deck
  if deck then
    local clip = deck:FindFirstChild("OClip", true)
    if clip then local f = lerp(0.18, 0.62, sm(-0.3, dur + 0.2, lt)); clip.Size = UDim2.fromOffset(clip:GetAttribute("W") * f, clip.Size.Y.Offset) end
  end
  local D = mark(S, "deckTop")
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = D + V3(-0.4 + 0.3 * u, 8.8 - 0.6 * u, 8.6 - 0.4 * u)
  return look(pos + V3(-1.0, 0, 0), D + V3(-0.1, 0.4, -0.6), V3(0, 0, -1)), 54, 0.0012
end, {need = {"CaptainSon", "HeroRaft"}, focus = 12.2, focusR = 5, far = 0.3,
  init = function(S)
    local son = act(S, "CaptainSon"); prep({son}); pcall(S.face, son, "smug")
    local r = act(S, "HeroRaft"); S._deck = r and r:FindFirstChild("Deck")
  end})

-- ================= 607  Fish food.  (straight down: the finished carving fills the frame, the kid at the edge) =================
mk(607, "ff_gold", function(lt, dur, S, t)
  local kid = act(S, "HeroKid")
  idle(kid, t, 1.3, {neck = {-0.6, 0, 0}, waist = {-0.2, 0, 0}, rs = {0.9, 0, 0.5}, re = {1.2, 0, 0}, ls = {0.9, 0, -0.5}, le = {1.2, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.2, 0, 0}, lk = {-2.2, 0, 0}})
  local R = mark(S, "raft")
  local u = sm(-0.4, dur + 0.4, lt)
  local ang = rad(-4 + 6 * u)
  local pos = R + V3(0, 14.0 - 1.6 * u, 1.6)
  return look(pos, R + V3(0, 0.7, 1.2), V3(sin(ang), 0, -cos(ang))), 56, 0.001
end, {need = {"HeroKid", "HeroRaft"}, focus = 13, focusR = 6, far = 0.15,
  init = function(S) local kid = act(S, "HeroKid"); prep({kid}); kidFace(S, kid, "hurt") end})

-- ================= 608  Then he kicked my raft off the dock,  (low on the boards: the boot huge in front, the raft tipping off, the crowd laughing) =================
local function kickRaft(S, lt, tKick)
  local raft, kid = act(S, "HeroRaft") or act(S, "KidRaft"), act(S, "HeroKid") or act(S, "LittleKid")
  if not raft then return end
  S._r0 = S._r0 or raft:GetPivot()
  if kid and not S._kOff then S._kOff = S._r0:ToObjectSpace(kid:GetPivot()) end
  local u = clamp((lt - tKick) / 1.0, 0, 1)
  local d = mark(S, "kickDir") or V3(0, 0, 1)
  local slide = 2.4 * sm(0, 0.3, u) + 4.6 * sm(0.25, 1, u)
  local drop = 5.0 * clamp((u - 0.3) / 0.6, 0, 1) ^ 2
  local roll = rad(34) * sm(0.2, 0.65, u) - rad(26) * sm(0.85, 1, u)
  local after = math.max(0, lt - tKick - 1.0)
  local p0 = S._r0.Position + d * (slide + after * 1.4) + V3(0, -drop + (u >= 1 and sin(after * 6) * 0.12 or 0), 0)
  local axis = V3(d.Z, 0, -d.X)
  local cf = CF(p0) * CFrame.fromAxisAngle(axis, roll) * (S._r0 - S._r0.Position)
  raft:PivotTo(cf)
  if kid then kid:PivotTo(cf * S._kOff) end
  if u > 0.82 and not S._splashed then S._splashed = true; S.emit("KickSplash", 90) end
  return u
end
local function kickLeg(m, lt, tKick, sd, t)
  if not m then return end
  M.idle(m, t, sd)
  local wind = sm(tKick - 0.45, tKick - 0.12, lt) * (1 - sm(tKick - 0.12, tKick, lt))
  local swing = sm(tKick - 0.12, tKick + 0.05, lt) * (1 - sm(tKick + 0.7, tKick + 1.2, lt))
  local kh = -0.65 * wind + 1.45 * swing
  local kk = -1.0 * wind - 0.1 * swing
  M.over(m, {lh = {kh, 0, 0}, lk = {kk, 0, 0}, rh = {-0.2 * swing, 0, 0}, rk = {-0.25 * swing, 0, 0}, waist = {0.18 * swing, 0, 0},
    ls = {-0.7 * swing, 0, -0.45}, rs = {0.9 * swing + 0.2, 0, 0.4}, re = {0.6, 0, 0}, neck = {-0.2 * swing, 0, 0}})
end
mk(608, "ff_gold", function(lt, dur, S, t)
  local son, kid = act(S, "CaptainSon"), act(S, "HeroKid")
  kickLeg(son, lt, 0.32, 0.4, t)
  kickRaft(S, lt, 0.36)
  if kid then M.idle(kid, t, 1.3); M.over(kid, {neck = {0.2, 0.3, 0}, waist = {0.25, 0, 0}, rs = {2.4 + 0.35 * sin(t * 15), 0, 0.5}, re = {0.4, 0, 0}, ls = {2.1 + 0.35 * cos(t * 13), 0, -0.6}, le = {0.5, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.0, 0, 0}, lk = {-1.6, 0, 0}}) end
  tick(S, S._cr, t)
  local u = sm(-0.4, dur + 0.4, lt)
  local c = mark(S, "cam") + V3(-0.8, -0.75, -0.8)
  local pos = c + V3(0.1 * u, 0.06 * u, 0.3 * u)
  return look(pos, c + V3(-13.4, 3.4, -14.9)), 76, 0.002 + 0.012 * math.exp(-((lt - 0.38) / 0.08) ^ 2)
end, {need = {"HeroKid", "CaptainSon", "HeroRaft"}, focus = 9, focusR = 7, far = 0.3,
  init = function(S)
    S._r0 = nil; S._kOff = nil; S._splashed = nil
    shortRail()
    openingInit(S, {{"laugh", 5}, {"point", 3}, {"idle", 1}}, V3(64000, 5, -1900), 120, -1, "shocked")
    local more = crowd(S, prefixed(S, "TipFolk"), {{"laugh", 3}, {"point", 2}}, 8.6, 0.6)
    for _, c in ipairs(more) do S._cr[#S._cr + 1] = c end
    local l = {}; for _, c in ipairs(more) do l[#l + 1] = c.m end; prep(l)
    pcall(S.face, act(S, "CaptainSon"), "laugh")
  end})

-- ================= 609  and the whole town laughed.  (whip pan, then a long lens along the quay's wall of laughing faces) =================
mk(609, "ff_gold", function(lt, dur, S, t)
  tick(S, S._cr, t)
  local w = 1 - eout((lt + 0.05) / 0.32)
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = V3(64041, 10.6, -2030.5):Lerp(V3(64037, 10.4, -2031.5), u)
  local cf = look(pos, V3(63956, 8.6, -2046)) * ANG(0, rad(-55) * w, 0)
  return cf, 21, 0.002 + 0.02 * w
end, {focus = function(lt) return 44 end, focusR = 22, far = 0.45,
  init = function(S)
    S._cr = crowd(S, town(V3(64000, 6, -2050), 75), {{"laugh", 6}, {"point", 3}}, 0.2, 0.5)
    local l = {}; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end; prep(l)
  end})

-- ================= 610 / 642  the king on his balcony =================
local function balconyInit(S, mixFg, ts0)
  local king, her = act(S, "King"), act(S, "Herald")
  S._cr = crowd(S, prefixed(S, "Fg"), mixFg, ts0, 0.4)
  local l = {king, her}; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end
  prep(l)
  pcall(S.face, king, "laugh"); pcall(S.face, her, "laugh")
end
mk(610, "ff_gold", function(lt, dur, S, t)
  local king, her = act(S, "King"), act(S, "Herald")
  if king then M.gesture(king, t, "laugh", K.LS[10] - 0.6, {loop = true, seed = 0.2}) end
  if her then M.gesture(her, t, "point", K.LS[10] - 0.3, {seed = 0.5, holdAt = 0.85, holdEnd = true}) end
  tick(S, S._cr, t)
  local cp = mark(S, "camPos"); local KP = mark(S, "king")
  local z = eout((lt - 0.02) / 0.22)
  local tgt = (KP + V3(-4, -16, 14)):Lerp(KP + V3(0, 4.2, 0), z)
  local V = lerp(78, 44, z)
  return look(cp + V3(0, 0, 0) * z, tgt), V, 0.002 + 0.012 * math.exp(-((lt - 0.2) / 0.08) ^ 2)
end, {need = {"King", "Herald"}, focus = function() return 17.6 end, focusR = 3, far = 0.4,
  init = function(S) balconyInit(S, {{"laugh", 3}, {"cheer", 2}, {"point", 2}}, K.LS[10] - 1) end})
mk(642, "ff_clear", function(lt, dur, S, t)
  local king, her = act(S, "King"), act(S, "Herald")
  local stop = 66.48
  if king then M.gesture(king, t, "laugh", 64.9, {loop = true, seed = 0.2, holdAt = (t > stop) and (stop - 64.9) or nil}) end
  if her then M.gesture(her, t, "point", 65.3, {seed = 0.5, holdAt = 0.85, holdEnd = true}) end
  if king and t > stop and not S._kf then S._kf = true; pcall(S.face, king, "shock") end
  tick(S, S._cr, t, {freeze = stop + 0.12, look = V3(64100, 60, -1500)})
  -- the shadow of the standing sea falls over the balcony: the sun goes, the light turns cold
  local sh = sm(0.15, 0.6, lt)
  S._ffOver = {br = lerp(3.4, 0.7, sh), ex = lerp(0.2, -0.15, sh), amb = C(150, 150, 155):Lerp(C(70, 88, 120), sh), out = C(190, 195, 200):Lerp(C(80, 100, 135), sh),
    tint = C(255, 250, 244):Lerp(C(196, 214, 240), sh), sat = lerp(0.26, -0.05, sh), con = lerp(0.12, 0.2, sh), rays = 0.04 * (1 - sh), bloom = 0.3}
  local cp = mark(S, "camPos"); local KP = mark(S, "king")
  local u = sm(-0.4, dur + 0.4, lt)
  return look(cp + V3(0.3, 0.1, -0.8) * u, KP + V3(0, 4.3, 0)), 44, 0.0015
end, {need = {"King", "Herald"}, focus = function() return 17.6 end, focusR = 3, far = 0.4,
  init = function(S)
    S._kf = nil
    balconyInit(S, {{"laugh", 4}, {"cheer", 1}, {"point", 2}}, 65.0)
    S._sun = Lg:GetSunDirection()
  end})

-- ================= 611  For two days, I drifted.  (top-down that rises; day to sunset; gulls) =================
local GOLD, SUN = K.PRE.ff_gold, K.PRE.ff_sunset
local function lerpPre(a, b, x)
  local o = {}
  for k, v in pairs(a) do
    local w = b[k]
    if type(v) == "number" and type(w) == "number" then o[k] = lerp(v, w, x)
    elseif typeof(v) == "Color3" and typeof(w) == "Color3" then o[k] = v:Lerp(w, x)
    elseif type(v) == "table" and type(w) == "table" then
      local q = {}; for i = 1, math.max(#v, #w) do local p, r = v[i], w[i]; if type(p) == "number" and type(r) == "number" then q[i] = lerp(p, r, x) elseif typeof(p) == "Color3" and typeof(r) == "Color3" then q[i] = p:Lerp(r, x) else q[i] = (x < 0.5) and p or r end end; o[k] = q
    else o[k] = (x < 0.5) and v or w end
  end
  return o
end
mk(611, "ff_gold", function(lt, dur, S, t)
  local u = sm(-0.5, dur + 0.5, lt)
  S._ffOver = lerpPre(GOLD, SUN, 0.7 * u); S._ffOver.ex = (S._ffOver.ex or 0) + 0.45 * u
  local R = mark(S, "raft")
  local raft, kid = act(S, "HeroRaft"), act(S, "HeroKid")
  if raft then
    S._r0 = S._r0 or raft:GetPivot()
    if kid and not S._kOff then S._kOff = S._r0:ToObjectSpace(kid:GetPivot()) end
    local cf = CF(S._r0.Position + V3(sin(lt * 0.9) * 3, sin(lt * 2.1) * 0.1, lt * 2.5)) * ANG(0, 0.5 * u, 0) * (S._r0 - S._r0.Position)
    raft:PivotTo(cf); if kid then kid:PivotTo(cf * S._kOff); M.idle(kid, t, 2); M.over(kid, {rs = {0.2, 0, 1.3}, ls = {0.2, 0, -1.3}, re = {0.3, 0, 0}, le = {0.3, 0, 0}, rh = {0.1, 0, 0.18}, lh = {0.1, 0, -0.18}}) end
  end
  -- gulls stream past under the rising camera (time-lapse speed)
  for i = 1, 5 do
    local g = act(S, "Gull" .. i)
    if g then
      local ph = i * 1.7
      local dir = V3(cos(ph), 0, sin(ph))
      local side = V3(-dir.Z, 0, dir.X)
      local p = R + dir * (-140 + ((lt * 95 + i * 47) % 280)) + side * ((i - 3) * 14) + V3(0, 18 + i * 7, 0)
      local flap = sin(t * 22 + i) * 0.55
      local bcf = CFrame.lookAt(p, p + dir)
      local b = g:FindFirstChild("Body"); if b then b.CFrame = bcf end
      local wl, wr = g:FindFirstChild("WingL"), g:FindFirstChild("WingR")
      local tl, tr = g:FindFirstChild("TipL"), g:FindFirstChild("TipR")
      if wl then wl.CFrame = bcf * CF(-0.3, 0, 0) * ANG(0, 0, flap) * CF(-1.3, 0, 0) end
      if wr then wr.CFrame = bcf * CF(0.3, 0, 0) * ANG(0, 0, -flap) * CF(1.3, 0, 0) end
      if tl then tl.CFrame = bcf * CF(-0.3, 0, 0) * ANG(0, 0, flap) * CF(-2.9, 0, 0) * ANG(0, 0, flap * 0.6) end
      if tr then tr.CFrame = bcf * CF(0.3, 0, 0) * ANG(0, 0, -flap) * CF(2.9, 0, 0) * ANG(0, 0, -flap * 0.6) end
    end
  end
  local h = lerp(34, 300, ein(u))
  local ang = 0.35 * u
  local c = (raft and raft:GetPivot().Position) or R
  return look(c + V3(0, h, 0.01), c, V3(sin(ang), 0, -cos(ang))), 60, 0.001
end, {need = {"HeroRaft", "HeroKid", "Gull1"}, focus = function(lt, dur) return lerp(34, 300, ein(sm(-0.5, dur + 0.5, lt))) end, focusR = 200, far = 0.05,
  init = function(S) S._r0 = nil; S._kOff = nil; local kid = act(S, "HeroKid"); prep({kid}); kidFace(S, kid, "overlooked") end})

-- ================= 612  On the third night,  (water level, the moon path, the raft a silhouette) =================
mk(612, "ff_night", function(lt, dur, S, t)
  local R, md = mark(S, "raft"), mark(S, "moonDir")
  local f = V3(md.X, 0, md.Z).Unit
  local side = V3(-f.Z, 0, f.X)
  local u = sm(-0.4, dur + 0.4, lt)
  local kid = act(S, "HeroKid"); idle(kid, t, 1.3, P.sitLook)
  local raft = act(S, "HeroRaft")
  if raft then S._r0 = S._r0 or raft:GetPivot(); raft:PivotTo(S._r0 * CF(0, sin(t * 1.6) * 0.06, 0) * ANG(sin(t * 1.3) * 0.02, 0, cos(t * 1.1) * 0.02)) end
  local pos = R - f * lerp(64, 56, u) + side * 4 + V3(0, 1.5, 0)
  local el = math.asin(clamp(md.Y, -1, 1))
  local tgt = R + f * 300 + V3(0, 300 * math.tan(el) * 0.62, 0)
  return look(pos, tgt), 60, 0.001
end, {need = {"HeroKid", "HeroRaft"}, focus = 60, focusR = 200, far = 0.05,
  over = {cloud = {0.12, 0.3, C(80, 100, 150)}, ex = 0.9},
  init = function(S) S._r0 = nil; local kid = act(S, "HeroKid"); prep({kid}); kidFace(S, kid, "overlooked") end})

-- ================= 613  a shadow bigger than the harbor  (top-down, held still; the shape slides under the lantern speck) =================
mk(613, "ff_night", function(lt, dur, S, t)
  local sh = act(S, "Shadow")
  if sh then
    S._s0 = S._s0 or sh:GetPivot()
    local u = sm(-0.5, dur + 0.5, lt)
    sh:PivotTo(S._s0 + V3(0, 0, 300 * (1 - u)))
    if S._spk then for i = (math.floor(t * 30) % 3) + 1, #S._spk, 3 do S._spk[i].Transparency = 0.05 + ((i * 7.3 + t * 3.1) % 1) * 0.5 end end
  end
  local kid = act(S, "HeroKid"); idle(kid, t, 1.3, P.sitLook)
  local cf = mark(S, "camCF")
  return cf, (mark(S, "camV") or 62) * (1 - 0.025 * sm(-0.5, dur + 0.5, lt)), 0.0006
end, {need = {"Shadow", "HeroKid"}, focus = 1100, focusR = 2000, far = 0,
  over = {ex = 0.55, sat = -0.1, amb = C(50, 64, 100), out = C(70, 90, 140), cloud = {0, 0.3, C(90, 110, 160)}, water = {C(16, 44, 78), 0.3, 0.55, 0.04, 4}, bloom = 0.7, bthr = 0.9},
  init = function(S)
    S._s0 = nil
    local sh = act(S, "Shadow"); S._spk = {}
    if sh then for _, d in ipairs(sh:GetChildren()) do if d.Name == "Biolum" then S._spk[#S._spk + 1] = d end end end
    local kid = act(S, "HeroKid"); prep({kid})
  end})

-- ================= 616  It was bigger  (close-up from the water's edge: the kid's face lit gold from below) =================
mk(616, "ff_night", function(lt, dur, S, t)
  local kid = act(S, "HeroKid")
  idle(kid, t, 1.3, {waist = {-0.3, 0, 0}, neck = {-0.42, 0, 0}, rs = {1.0, 0, 0.2}, re = {0.35, 0, 0}, ls = {1.0, 0, -0.2}, le = {0.35, 0, 0}, rh = {1.4, 0, 0.12}, lh = {1.4, 0, -0.12}, rk = {-2.3, 0, 0}, lk = {-2.3, 0, 0}})
  local g = act(S, "GoldUp"); local l = g and g:FindFirstChildOfClass("SpotLight")
  local up = sm(-0.4, 0.3, lt)
  if l then l.Brightness = 1.9 * up * (1 + 0.08 * sin(t * 9)) end
  local eg = act(S, "EyeGlow"); if eg then eg.Transparency = lerp(0.85, 0.3, up) end
  local H = mark(S, "kidHead")
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = H + V3(1.3, -2.7, 5.6):Lerp(V3(1.0, -2.5, 4.7), u)
  return look(pos, H + V3(0, -0.45, 0)), 42, 0.001
end, {need = {"HeroKid", "GoldUp"}, focus = 5.8, focusR = 1.8, far = 0.55,
  over = {ex = 0.2},
  init = function(S) local kid = act(S, "HeroKid"); prep({kid}); kidFace(S, kid, "shocked") end})

-- ================= 621  On the beach were hundreds of kids.  (crane down out of the pink dawn sky to the crowded beach) =================
mk(621, "ff_dawn", function(lt, dur, S, t)
  tick(S, S._cr, t)
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = V3(64004, 150, 1010):Lerp(V3(64004, 14, 1206), u)
  local tgt = V3(64000, 330, 1560):Lerp(V3(64000, 6, 1300), sm(0.05, 0.95, u))
  return look(pos, tgt), 62, 0.0015
end, {focus = function(lt, dur) return lerp(400, 115, sm(-0.4, dur + 0.4, lt)) end, focusR = 200, far = 0.05,
  init = function(S)
    S._cr = crowd(S, isles(), {{"cheer", 3}, {"wave", 3}, {"idle", 2}}, 26.5, 1.2)
    local l = {}; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end; prep(l)
  end})

-- ================= 622  Every weakest kid this town ever pushed out.  (dolly along a line of grinning faces of every age) =================
mk(622, "ff_dawn", function(lt, dur, S, t)
  tick(S, S._cr, t)
  local Lc = O.lagoon
  local mid = mark(S, "mid")
  local u = sm(-0.4, dur + 0.4, lt)
  local a = rad(lerp(81.5, 90.5, u))
  local rr = 235.5
  local pos = V3(Lc.X + cos(a) * rr, mid.Y + 4.9, Lc.Z + sin(a) * rr)
  local a2 = a + rad(2.4)
  local tgt = V3(Lc.X + cos(a2) * 247.5, mid.Y + 4.0, Lc.Z + sin(a2) * 247.5)
  return look(pos, tgt), 50, 0.0015
end, {focus = 15, focusR = 7, far = 0.35,
  init = function(S)
    local Lc = O.lagoon
    local pts = {}; for a = 78, 102, 1.5 do for _, rr in ipairs({232, 238, 244, 250}) do pts[#pts + 1] = V3(Lc.X + cos(rad(a)) * rr, 0, Lc.Z + sin(rad(a)) * rr) end end
    hideNear("Isles", pts, 5.5)
    local l = prefixed(S, "Line")
    S._cr = crowd(S, l, {{"idle", 3}, {"arms", 2}, {"wave", 2}}, 29.5, 1.0, "smile")
    prep(l)
  end})

-- ================= 624  And every raft on that beach  (high along the raft fence) =================
mk(624, "ff_dawn", function(lt, dur, S, t)
  tick(S, S._cr, t)
  local p, q = mark(S, "p"), mark(S, "q")
  local u = sm(-0.4, dur + 0.4, lt)
  local dir = V3(q.X - p.X, 0, q.Z - p.Z).Unit
  local pos = p + V3(0, 13.5 - 2 * u, 0) + dir * (6 * u)
  return look(pos, q + V3(0, 2.5, 0) + dir * (4 * u)), 54, 0.0015
end, {focus = 30, focusR = 40, far = 0.2,
  init = function(S)
    local p = mark(S, "p")
    hideNear("Isles", {p, p + (mark(S, "q") - p).Unit * 8}, 13)
    local l = prefixed(S, "Fence")
    local more = isles(mark(S, "p"), 40)
    for _, m in ipairs(more) do l[#l + 1] = m end
    S._cr = crowd(S, l, {{"point", 3}, {"cheer", 2}, {"idle", 2}, {"wave", 1}}, 34.3, 0.8)
    prep(l)
  end})

-- ================= 625  said the same two words.  (macro along the carved rafts, rack focus) =================
mk(625, "ff_dawn", function(lt, dur, S, t)
  local p, p2, q = mark(S, "p"), mark(S, "p2"), mark(S, "q")
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = p:Lerp(p2, u) + V3(0, 5.5, 0)
  return look(pos, q + V3(0, 4.2, 0)), 50, 0.001
end, {focus = function(lt, dur) return lerp(9, 22, sm(0.1, dur - 0.1, lt)) end, focusR = 2.5, far = 0.75,
  init = function(S)
    local p, q = mark(S, "p"), mark(S, "q")
    local pts = {}; for i = 0, 10 do pts[#pts + 1] = p:Lerp(q, i / 10) end
    hideNear("Isles", pts, 6)
  end})

-- ================= 632  The captain's son was the captain now, and he was kicking  (mirror of 608) =================
mk(632, "ff_gold", function(lt, dur, S, t)
  local cap, kid = act(S, "Captain"), act(S, "LittleKid")
  local tK = 49.33 - K.LS[32]
  kickLeg(cap, lt, tK, 0.7, t)
  if lt < tK - 0.5 then M.over(cap, {rs = {0.25, 0, 0.35}, ls = {0.25, 0, -0.35}, re = {0.3, 0, 0}, le = {0.3, 0, 0}, neck = {0.12, 0.2, 0}}) end
  kickRaft(S, lt, tK + 0.04)
  if kid then M.idle(kid, t, 1.3); M.over(kid, P.hug) end
  tick(S, S._cr, t)
  local u = sm(-0.4, dur + 0.4, lt)
  local c = mark(S, "cam")
  local pos = c + V3(0.1 * u, 0.08 * u, 0.3 * u)
  -- first the grown captain himself (low, from the front: coat, tricorn, smug), then a whip to the boot angle: the mirror of 608
  local H = mark(S, "capHead")
  local w = sm(tK - 0.42, tK - 0.12, lt)
  local cB = c + V3(-0.8, -0.75, -0.8)
  local pA = V3(63992.2, 6.0, -1854.2) + V3(0.3 * u, 0, -0.2 * u)
  local tA = H + V3(0, -1.2, 0)
  local tB = cB + V3(-13.4, 4.0, -14.9)
  local pos = pA:Lerp(cB, w)
  local tgt = tA:Lerp(tB, w)
  return look(pos, tgt), lerp(56, 76, w), 0.002 + 0.008 * math.sin(math.pi * w) + 0.012 * math.exp(-((lt - tK - 0.02) / 0.08) ^ 2)
end, {need = {"Captain", "LittleKid", "HeroRaft"}, focus = 9.5, focusR = 7, far = 0.3,
  init = function(S)
    S._r0 = nil; S._kOff = nil; S._splashed = nil
    shortRail()
    S._cr = crowd(S, town(V3(64000, 5, -1900), 120), {{"laugh", 4}, {"point", 2}, {"cheer", 1}}, 47.5, 0.9)
    for _, c in ipairs(crowd(S, prefixed(S, "TipFolk"), {{"laugh", 3}, {"point", 2}}, 47.6, 0.6)) do S._cr[#S._cr + 1] = c end
    local l = {act(S, "Captain"), act(S, "LittleKid")}; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end; prep(l)
    pcall(S.face, act(S, "Captain"), "smug"); pcall(S.face, act(S, "LittleKid"), "shock")
  end})

-- ================= 633  this year's weakest kid out to sea.  (from the water: the raft in front, the laughing town and the king behind) =================
mk(633, "ff_gold", function(lt, dur, S, t)
  local raft, kid, king, cap, her = act(S, "KidRaft"), act(S, "LittleKid"), act(S, "King"), act(S, "Captain"), act(S, "Herald")
  if raft then
    S._r0 = S._r0 or raft:GetPivot()
    if kid and not S._kOff then S._kOff = S._r0:ToObjectSpace(kid:GetPivot()) end
    local cf = CF(S._r0.Position + V3(0.3, 0, 1) * (3.5 * sm(-0.6, dur + 0.6, lt)) + V3(0, sin(t * 2.2) * 0.1, 0)) * ANG(sin(t * 1.7) * 0.04, 0.08 * lt, cos(t * 1.5) * 0.04) * (S._r0 - S._r0.Position)
    raft:PivotTo(cf); if kid then kid:PivotTo(cf * S._kOff) end
  end
  if kid then M.idle(kid, t, 1.3); M.over(kid, {neck = {0.15, 0.7, 0}, rs = {0.85, 0, -0.28}, re = {1.55, 0, 0}, ls = {0.85, 0, 0.28}, le = {1.55, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.2, 0, 0}, lk = {-2.2, 0, 0}}) end
  if king then M.gesture(king, t, "laugh", 49.0, {loop = true, seed = 0.2}) end
  if her then M.gesture(her, t, "laugh", 49.3, {loop = true, seed = 0.5}) end
  if cap then M.gesture(cap, t, "laugh", 49.4, {loop = true, seed = 0.6}) end
  tick(S, S._cr, t)
  if t >= 50.98 then   -- the king laughs again (insert, same balcony angle as 610)
    local cp, KP = mark(S, "camPos"), mark(S, "king")
    S._ffFocus = 17.6
    return look(cp + V3(0.4, 0.2, -1.2) * sm(50.98, 51.9, t), KP + V3(0, 4.2, 0)), 44, 0.0015
  end
  S._ffFocus = nil
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = V3(63993.5, 2.4, -1827.5):Lerp(V3(63993.6, 2.5, -1829.0), u)
  return look(pos, V3(63999, 12, -1960)), 52, 0.0015
end, {need = {"KidRaft", "LittleKid", "King", "Captain"}, focus = function(lt, dur, S) return S._ffFocus or 20 end, focusR = 14, far = 0.15,
  init = function(S)
    S._r0 = nil; S._kOff = nil; S._ffFocus = nil
    S._cr = crowd(S, town(V3(64000, 5, -1950), 260), {{"laugh", 5}, {"point", 3}}, 49.0, 0.8)
    local l = {act(S, "LittleKid"), act(S, "King"), act(S, "Captain"), act(S, "Herald")}; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end; prep(l)
    pcall(S.face, act(S, "LittleKid"), "shock"); pcall(S.face, act(S, "King"), "laugh"); pcall(S.face, act(S, "Captain"), "laugh"); pcall(S.face, act(S, "Herald"), "laugh")
  end})

-- ================= 634  The kid's raft stopped dead.  (medium on the raft; it stops, a ripple ring; the laughter dies) =================
mk(634, "ff_gold", function(lt, dur, S, t)
  local raft, kid, cap = act(S, "KidRaft"), act(S, "LittleKid"), act(S, "Captain")
  local stop = 52.67 - K.LS[34]
  if raft then
    S._r0 = S._r0 or raft:GetPivot()
    if kid and not S._kOff then S._kOff = S._r0:ToObjectSpace(kid:GetPivot()) end
    local d = V3(0.1, 0, 1)
    local tt = math.min(lt, stop)
    local s = (tt - stop) * 2.6
    local jolt = (lt > stop) and (math.exp(-(lt - stop) * 6) * sin((lt - stop) * 30) * 0.18) or 0
    local cf = CF(S._r0.Position + d * s + V3(0, sin(t * 2.2) * 0.08 * (lt < stop and 1 or 0.2), 0)) * ANG(jolt, 0, 0) * (S._r0 - S._r0.Position)
    raft:PivotTo(cf); if kid then kid:PivotTo(cf * S._kOff) end
  end
  if kid then
    M.idle(kid, t, 1.3)
    local j = (lt > stop) and math.exp(-(lt - stop) * 5) or 0
    M.over(kid, {waist = {-0.5 * j, 0, 0}, neck = {-0.35 - 0.2 * j, 0.3, 0}, rs = {0.9, 0, 0.5}, re = {1.2, 0, 0}, ls = {0.9, 0, -0.5}, le = {1.2, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.2, 0, 0}, lk = {-2.2, 0, 0}})
  end
  local p = raft and raft:GetPivot().Position or mark(S, "raft")
  for r = 1, 3 do
    local x = clamp((lt - stop - (r - 1) * 0.22) / 1.3, 0, 1)
    local R = 3.5 + 30 * eout(x)
    local tr = (x <= 0 or x >= 1) and 1 or lerp(0.1, 1, x ^ 0.8)
    for k = 1, 36 do
      local sg = S._rip and S._rip[r][k]
      if sg then
        local a = (k / 36) * 2 * pi
        sg.Size = V3(R * 2 * pi / 36 * 1.05, 0.08, 0.35 * (1 - 0.5 * x))
        sg.CFrame = CF(p.X + cos(a) * R, 0.5, p.Z + sin(a) * R) * ANG(0, -a + pi / 2, 0)
        sg.Transparency = tr
      end
    end
  end
  local stopT = K.LS[34] + stop
  if cap then M.gesture(cap, t, "laugh", 51.2, {loop = true, seed = 0.6, holdAt = (t > stopT + 0.1) and (stopT + 0.1 - 51.2) or nil}) end
  if cap and t > stopT + 0.1 and not S._cf then S._cf = true; pcall(S.face, cap, "shock") end
  tick(S, S._cr, t, {freeze = stopT + 0.15, look = mark(S, "raft")})
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = V3(63975, 2.6, -1815):Lerp(V3(63976.5, 2.5, -1817), u)
  return look(pos, V3(63994.3, 4.5, -1838)), 46, 0.0015
end, {need = {"KidRaft", "LittleKid", "Captain"}, focus = 22, focusR = 10, far = 0.25,
  init = function(S)
    S._r0 = nil; S._kOff = nil; S._cf = nil
    S._rip = {}; for r = 1, 3 do S._rip[r] = {}; for k = 1, 36 do S._rip[r][k] = act(S, "Rip" .. r .. "_" .. k) end end
    S._cr = crowd(S, town(V3(64000, 5, -1900), 120), {{"laugh", 5}, {"point", 3}}, 51.0, 0.6)
    local l = {act(S, "LittleKid"), act(S, "Captain")}; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end; prep(l)
    pcall(S.face, act(S, "LittleKid"), "shock"); pcall(S.face, act(S, "Captain"), "laugh")
  end})

-- ================= 638  "You were the weakest!"  (tight, slightly low: the pale captain points up at the hero, mouth moving) =================
mk(638, "ff_gold", function(lt, dur, S, t)
  local cap = act(S, "Captain")
  if cap then
    M.idle(cap, t, 0.7)
    local jit = sin(t * 23) * 0.04
    M.over(cap, {rs = {2.25 + jit, 0, 0.08}, re = {0.04, 0, 0}, ls = {-0.35, 0, -1.05}, le = {0.15, 0, 0}, waist = {0.16, 0, 0}, neck = {0.32, 0.12, 0}})
    pcall(S.face, cap, "shock")
    M.talk(cap, t, "Captain", 1.2)
    local fg = cap:FindFirstChild("IndexFinger"); local hd = cap:FindFirstChild("RightHand")
    if fg and hd then fg.Color = cap.Head.Color; fg.Material = Enum.Material.SmoothPlastic; fg.Size = Vector3.new(hd.Size.X * 0.2, hd.Size.Y * 0.62, hd.Size.Z * 0.22) end
  end
  local H = mark(S, "capHead")
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = H + V3(7.6, -1.2, 5.4):Lerp(V3(6.8, -1.1, 4.8), u)
  return look(pos, H + V3(0.4, 2.2, 0.2)), 56, 0.002
end, {need = {"Captain"}, focus = function(lt, dur) return 8.4 - 1.2 * sm(-0.4, dur + 0.4, lt) end, focusR = 2.6, far = 0.5,
  init = function(S) prep({act(S, "Captain")}) end})

-- ================= 639 / 640  the grown hero, calm, on his serpent's head =================
local function heroInit(S) local h = act(S, "HeroOld"); prep({h}); pcall(HF.prepareHead, h); pcall(HF.set, h, "grin0") end
mk(639, "ff_gold", function(lt, dur, S, t)
  local h = act(S, "HeroOld")
  if h then idle(h, t, 0.9, {neck = {-0.12, 0.05, 0}, rs = {0.08, 0, 0.12}, ls = {0.08, 0, -0.12}}); heroTalk(h, t, "grin0") end
  local H, lk = mark(S, "heroHead"), mark(S, "look")
  local f = V3(lk.X - H.X, 0, lk.Z - H.Z).Unit; local side = V3(-f.Z, 0, f.X)
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = H + f * lerp(7.4, 6.6, u) + side * 1.6 + V3(0, -3.5, 0)
  return look(pos, H + V3(0, -0.25, 0)), 42, 0.0015
end, {need = {"HeroOld"}, focus = 7.8, focusR = 2.5, far = 0.3, init = heroInit})
mk(640, "ff_gold", function(lt, dur, S, t)
  local h = act(S, "HeroOld")
  if h then idle(h, t, 0.9, {neck = {0.02, 0.1, 0}, rs = {0.08, 0, 0.12}, ls = {0.08, 0, -0.12}}); heroTalk(h, t, (t > 63.0) and "winning" or "grin0") end
  local H, lk = mark(S, "heroHead"), mark(S, "look")
  local f = V3(lk.X - H.X, 0, lk.Z - H.Z).Unit; local side = V3(-f.Z, 0, f.X)
  local u = sm(-0.4, dur - 0.6, lt)
  local pos = H + f * lerp(9.6, 7.6, u) + side * 1.4 + V3(0, 0.2, 0)
  return look(pos, H + V3(0, -0.9, 0)), 40, 0.001
end, {need = {"HeroOld"}, focus = function(lt, dur) return lerp(9.7, 7.7, sm(-0.4, dur - 0.6, lt)) end, focusR = 2.5, far = 0.35, init = heroInit})

-- =====================================================================================
-- GATE 2: the serpents (Astra's module). The server builds them; here every frame poses them, re-seats the riders, and fires the spray on cue.
-- =====================================================================================
local SV = RS:FindFirstChild("Serpents") and require(RS.Serpents:Clone()) or nil
local function yawFrame(spot)
  local w = spot.WorldCFrame; local l = V3(w.LookVector.X, 0, w.LookVector.Z)
  if l.Magnitude < 0.05 then l = V3(0, 0, -1) end
  return CFrame.lookAt(w.Position, w.Position + l.Unit)
end
-- cache each rider's offset from its serpent's RiderSpot (as the server placed it), re-apply after every pose
local function riderInit(S)
  S._roff = {}; S._riders = {}
  for _, m in ipairs(S.stage:GetChildren()) do
    local rn = m:IsA("Model") and m:GetAttribute("Rider")
    if rn and m:FindFirstChild("Head") then
      local r = S.stage:FindFirstChild(rn)
      if r then S._roff[m] = {r, yawFrame(m.Head.RiderSpot):ToObjectSpace(r:GetPivot())}; S._riders[#S._riders + 1] = r end
    end
  end
  prep(S._riders)
  for _, r in ipairs(S._riders) do
    if r.Name:find("HeroSerp") then pcall(HF.prepareHead, r); pcall(HF.set, r, "determined") else pcall(S.face, r, "smile") end
  end
end
local function spose(S, m, p)
  if not m then return end
  SV.pose(m, p)
  local e = S._roff and S._roff[m]
  if e and m.Name == "Colossal" then
    -- the colossal's RiderSpot sits ~1.15 skull units inside its rock-crested skull (measured with a precise-collision probe): stand him on the surface
    local spot = m.Head.RiderSpot
    local F = yawFrame(spot)
    local s = m:GetAttribute("StudScale") or 42.8
    local feet = (spot.WorldCFrame * CF(0, 1.15 * s, 0)).Position
    e[1]:PivotTo((F - F.Position) * ANG(0, rad(S._oldYaw or 0), 0) + feet + V3(0, e[1]:GetAttribute("Hip") or 2.9, 0))   -- S._oldYaw: 656 turns him to face the lens
  elseif e then e[1]:PivotTo(yawFrame(m.Head.RiderSpot) * e[2]) end
end
local STANCE = {rs = {0.15, 0, 0.32}, ls = {0.15, 0, -0.32}, re = {0.25, 0, 0}, le = {0.25, 0, 0}, rh = {0.08, 0, 0.12}, lh = {0.08, 0, -0.12}}
-- the first exile: standing tall, right hand on his staff, chin up
local OLDSTANCE = {rs = {0.42, 0, 0.32}, re = {0.55, 0, 0}, ls = {0.08, 0, -0.1}, le = {0.15, 0, 0}, neck = {0.16, 0, 0}, waist = {0.04, 0, 0}}
local function riderTick(S, t, look)
  for i, r in ipairs(S._riders or {}) do
    M.idle(r, t, (r:GetAttribute("Seed") or i) * 0.7)
    M.over(r, r.Name:find("Colossal") and OLDSTANCE or STANCE)
    if look and not (S._oldYaw and r.Name:find("Colossal")) then M.lookAt(r, look, 0.5) end
  end
end
-- Astra's splash(), with its particles slowed to the filming speed (its own tweens still run in real time)
local function svSplash(S, m, k)
  local ok, ring = pcall(SV.splash, m, k)
  local ts = 1 / (S.SLOW or 3)
  if ok and ring then for _, d in ipairs(ring:GetDescendants()) do if d:IsA("ParticleEmitter") then d.TimeScale = ts end end end
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("ParticleEmitter") then d.TimeScale = ts end end
end
-- story-timed spray: emit once at t0, the foam ring spreads and fades over 1.8 s
local function splashAt(S, name, t, t0, n)
  if t >= t0 and not S["_sp" .. name] then S["_sp" .. name] = true; S.emit(name, n) end
  local ring = S.stage:FindFirstChild(name .. "Foam")
  if ring then
    local d = ring:GetAttribute("D0"); if not d then d = ring.Size.X; ring:SetAttribute("D0", d) end
    local x = (t - t0) / 1.8
    local fd = ring:FindFirstChild("Foam")
    if x > 0 and x < 1 then local q = d * (1 + 1.8 * eout(x)); ring.Size = V3(q, 0.06, q); if fd then fd.Transparency = lerp(0.05, 1, x ^ 1.3) end
    elseif fd then fd.Transparency = 1 end
  end
end
-- water pouring off the body: cascade rig i sits on parts[i]
local function cascades(S, prefix, parts, rate, water)
  for i, l in ipairs(parts) do
    local p = S.stage:FindFirstChild(prefix .. i)
    if p and l then
      local above = l.Position.Y > (water or 0) + 2
      p.CFrame = CF(l.Position)
      for _, e in ipairs(p:GetChildren()) do if e:IsA("ParticleEmitter") then e.Rate = above and (rate * ((e.Name == "Sheet") and 0.35 or 1)) or 0 end end
    end
  end
end
local function serpents(S, prefix) local l = {}; for _, m in ipairs(S.stage:GetChildren()) do if m:IsA("Model") and m.Name:sub(1, #prefix) == prefix and m:FindFirstChild("Body") and m:FindFirstChild("Head") then l[#l + 1] = m end end; return l end
local function yawTo(m, target)   -- headYaw (deg) that turns a serpent's head toward a world point, limited
  local f = m:GetPivot().LookVector; local d = target - m:GetPivot().Position
  local a = math.deg(math.atan2(f.X * d.Z - f.Z * d.X, f.X * d.X + f.Z * d.Z))
  return clamp(-a, -45, 45)
end

-- ================= 601  In this town,  (FRAME 0: low past the snout up at the hero; the army rises from a wall of sea) =================
mk(601, "ff_f0", function(lt, dur, S, t)
  local hero = act(S, "HeroSerp")
  spose(S, hero, {swim = 0.4 + t * 0.8, headPitch = -6 + 2 * sin(t * 1.3)})
  for _, a in ipairs(S._army) do spose(S, a[1], {swim = a[2] + t * 1.1, rise = a[3] + 0.03 * sin(t * 2 + a[2])}) end
  riderTick(S, t)
  local H = mark(S, "heroHead")
  local u = sm(-0.5, dur + 0.5, lt)
  local pos = H + V3(14 - 1.5 * u, -6 + 1.2 * u, -20 + 2.5 * u)
  return look(pos, H + V3(-2, 5, 12)), 70, 0.0015
end, {need = {"HeroSerp"}, focus = 40, focusR = 400, far = 0.04, probe = 8,
  init = function(S)
    riderInit(S)
    S._army = {}
    for _, m in ipairs(serpents(S, "Army")) do S._army[#S._army + 1] = {m, m:GetAttribute("swim") or 0, m:GetAttribute("rise") or 0.8} end
    for _, d in ipairs(S.stage:GetChildren()) do if d.Name:sub(1, 9) == "WallSpray" then for _, e in ipairs(d:GetChildren()) do if e:IsA("ParticleEmitter") then e.Rate = (e.Name == "Mist") and 6 or 30 end end end end
  end})

-- ================= 615  Then an eye opened under the water.  (underwater, looking up: the raft a silhouette in the moon; the eye opens on "opened") =================
local function nightTick(S, t, kidPose)
  local raft, kid = act(S, "HeroRaft"), act(S, "HeroKid")
  if raft then
    S._r0 = S._r0 or raft:GetPivot()
    if kid and not S._kOff then S._kOff = S._r0:ToObjectSpace(kid:GetPivot()) end
    local cf = S._r0 * CF(0, sin(t * 1.5) * 0.08, 0) * ANG(sin(t * 1.2) * 0.02, 0, cos(t * 1.0) * 0.02)
    raft:PivotTo(cf); if kid then kid:PivotTo(cf * S._kOff) end
  end
  idle(kid, t, 1.3, kidPose)
end
mk(615, "ff_under", function(lt, dur, S, t)
  local m = act(S, "NightSerp")
  local b = 1 - eout((t - 19.42) / 0.42)
  spose(S, m, {blink = b, swim = 0.6 + 0.04 * sin(t * 0.8), headYaw = 1.5 * sin(t * 0.9), jaw = 0.05})
  local g = act(S, "EyeGlowL"); local l = g and g:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 3.2 * (1 - b) end
  nightTick(S, t, P.sitLook)
  if (math.floor(t * 4) % 3 == 0) and not S["_b" .. math.floor(t * 4)] then S["_b" .. math.floor(t * 4)] = true; S.emit("Bubbles" .. (math.floor(t * 4) % 3 + 1), 2) end
  local C0, E, R = mark(S, "cam"), mark(S, "eye"), mark(S, "raft")
  local u = sm(-0.5, dur + 0.5, lt)
  local pos = C0:Lerp(E, 0.12 * u)
  return look(pos, E:Lerp(R, 0.5)), 74, 0.0012
end, {need = {"NightSerp", "HeroRaft"}, focus = 40, focusR = 60, far = 0,
  over = {water = {C(26, 70, 120), 0.9, 0.1, 0.05, 4}, bloom = 0.45, bthr = 1.2, ex = 1.1},
  init = function(S) S._r0 = nil; S._kOff = nil; local kid = act(S, "HeroKid"); prep({kid}); kidFace(S, kid, "overlooked") end})

-- ================= 617  than my raft.  (straight down: the tiny raft sits on the glowing pupil, the iris spreads far beyond it) =================
mk(617, "ff_night", function(lt, dur, S, t)
  local m = act(S, "NightSerp")
  spose(S, m, {swim = 0.6 + 0.03 * sin(t * 0.7), blink = 0})
  local g = act(S, "EyeGlowL"); local l = g and g:FindFirstChildOfClass("PointLight"); if l then l.Brightness = 3.4 + 0.3 * sin(t * 3) end
  nightTick(S, t, {neck = {-0.7, 0, 0}, waist = {-0.35, 0, 0}, rs = {1.2, 0, 0.3}, re = {0.4, 0, 0}, ls = {1.2, 0, -0.3}, le = {0.4, 0, 0}, rh = {1.4, 0, 0.12}, lh = {1.4, 0, -0.12}, rk = {-2.2, 0, 0}, lk = {-2.2, 0, 0}})
  local R = mark(S, "raft")
  local u = sm(-0.5, dur + 0.5, lt)
  local ang = rad(8 + 10 * u)
  return look(R + V3(0, 46 + 10 * u, 0.01), R, V3(sin(ang), 0, -cos(ang))), 56, 0.001
end, {need = {"NightSerp", "HeroRaft"}, focus = 50, focusR = 60, far = 0,
  over = {ex = 0.9, water = {C(20, 60, 96), 0.88, 0.18, 0.04, 4}, cloud = {0.1, 0.3, C(80, 100, 150)}},
  init = function(S) S._r0 = nil; S._kOff = nil; local kid = act(S, "HeroKid"); prep({kid}); kidFace(S, kid, "shocked") end})

-- ================= 635  My serpent rose out of the harbor, right under it.  (extreme low from the dock boards: the eruption, the raft lifted on the snout) =================
mk(635, "ff_gold", function(lt, dur, S, t)
  local m = act(S, "HeroSerp")
  local rS = mark(S, "rS")
  local tS = 54.25   -- the snout breaks the surface on "rose"
  local x = clamp((t - 53.85) / 2.6, 0, 1)
  local rise = (t <= 53.85) and 0 or 0.62 * (1 - (1 - x) ^ 3.2)
  spose(S, m, {rise = rise, swim = 0.2 + t * 0.35, headPitch = lerp(26, -6, sm(54.2, 55.9, t)), arc = 0.1 + 0.65 * sm(54.5, 56.0, t), headYaw = -6, twist = 0.15 * sm(54.5, 56, t)})
  -- the raft rides the snout once it is up
  local raft, kid = act(S, "KidRaft"), act(S, "LittleKid")
  local h = m.Head
  local sn = (h.CFrame * CF(0, h.Size.Y * 0.28, -h.Size.Z * 0.32)).Position
  if raft then
    S._r0 = S._r0 or raft:GetPivot()
    if kid and not S._kOff then S._kOff = S._r0:ToObjectSpace(kid:GetPivot()) end
    local cf
    if sn.Y > S._r0.Position.Y then
      local f = V3(h.CFrame.LookVector.X, 0, h.CFrame.LookVector.Z).Unit
      cf = ((h.CFrame - h.CFrame.Position) + sn) * CF(0, 0.55, 0) * ANG(0, rad(90), 0) * ANG(rad(3) * sin(t * 3), 0, rad(3) * cos(t * 2.4))
    else
      cf = S._r0 * CF(0, sin(t * 2.2) * 0.1, 0)
    end
    raft:PivotTo(cf); if kid then kid:PivotTo(cf * S._kOff) end
  end
  if kid then M.idle(kid, t, 1.3); M.over(kid, {neck = {0.5, 0.2, 0}, waist = {0.2, 0, 0}, rs = {2.3, 0, 0.6}, re = {0.3, 0, 0}, ls = {2.1, 0, -0.6}, le = {0.3, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.0, 0, 0}, lk = {-1.8, 0, 0}}) end
  if t > tS and not S._spl then S._spl = true; svSplash(S, m, 2) end
  splashAt(S, "Erupt", t, tS, 70)
  local parts = {h}; for i = 38, 24, -2 do parts[#parts + 1] = m.Body:FindFirstChild(string.format("Link%02d", i)) end
  cascades(S, "Fall", parts, (t > tS) and lerp(70, 25, sm(55, 56.4, t)) or 0, 0)
  riderTick(S, t)
  tick(S, S._cr, t, {look = h.Position})
  -- camera: low on the dock boards, tilting up with the head
  local u = sm(-0.5, dur + 0.5, lt)
  local pos = V3(63996.5, 5.8, -1853.6) + V3(0, 0.2 * u, 0.6 * u)
  local R0 = mark(S, "raft")
  local tgt = (R0 + V3(0, 6, 0)):Lerp(h.Position + V3(0, -14, 0), sm(54.0, 55.4, t))
  return look(pos, tgt), 84, 0.002 + 0.02 * math.exp(-((t - tS - 0.1) / 0.18) ^ 2)
end, {need = {"HeroSerp", "KidRaft", "LittleKid", "Erupt"}, focus = 30, focusR = 80, far = 0.08,
  init = function(S)
    S._r0 = nil; S._kOff = nil; S._spl = nil
    hideNear("Town", {V3(63996.5, 0, -1853.6)}, 7)
    -- the pier-tip lamps and the near rail stand in the eyeline: out for this shot (restored at the next shot)
    local pier = workspace.FF:FindFirstChild("Pier", true)
    if pier then for _, p in ipairs(pier:GetChildren()) do
      if p:IsA("BasePart") and (((p.Name == "LampPost" or p.Name == "LampArm" or p.Name == "Lamp") and p.Position.Z < -1840) or (p.Name == "Rail" and p.Position.X < 64000)) then _G.FF_HID[p] = p.CFrame; p:SetAttribute("OrigSize", p.Size); p.CFrame = p.CFrame + V3(0, -400, 0) end
    end end
    riderInit(S)
    S._cr = crowd(S, town(V3(64000, 5, -1880), 70), {{"gasp", 5}, {"idle", 1}}, 54.3, 0.5, "shock")
    local l = {act(S, "LittleKid")}; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end; prep(l)
    pcall(S.face, act(S, "LittleKid"), "shock")
  end})

-- ================= 641  Behind me, the whole sea stood up.  (from the dock past the hero: the army surges up out of the sea) =================
mk(641, "ff_clear", function(lt, dur, S, t)
  local hero = act(S, "HeroSerp")
  spose(S, hero, {swim = 0.3 + t * 0.4, headPitch = -14 + 2 * sin(t)})
  for _, a in ipairs(S._army) do
    local m, q = a[1], a[2]
    local u = eout((t - q.t0) / q.d)
    if t > q.t0 and not q.sp then q.sp = true; svSplash(S, m, q.lod and 0.8 or 1.4) end
    spose(S, m, {rise = q.r * u, arc = q.a * u, twist = q.tw * u, swim = q.sw + t * 1.4, headPitch = lerp(35, q.hp, u), headYaw = q.hy})
  end
  for _, sp in ipairs(S._walls) do splashAt(S, sp[1], t, sp[2], sp[3]) end
  riderTick(S, t)
  local u = sm(-0.5, dur + 0.5, lt)
  local pos = V3(64004, 6.2, -1852.5) + V3(0, 1.0 * u, 0.8 * u)
  return look(pos, V3(63997, 46 + 16 * sm(64.4, 65.8, t), -1640)), 78, 0.0015 + 0.004 * sm(64.6, 65.2, t)
end, {need = {"HeroSerp"}, focus = 60, focusR = 500, far = 0.04,
  init = function(S)
    riderInit(S)
    local camP = V3(64003, 6, -1852)
    local rng = Random.new(77)
    S._army = {}
    for _, m in ipairs(serpents(S, "Army")) do
      local row = m:GetAttribute("Row") or 0
      local lod = m.Name and m:GetAttribute("Variant"):find("_lod") ~= nil
      S._army[#S._army + 1] = {m, {t0 = 64.45 + row * 0.07 + rng:NextNumber(0, 0.55), d = rng:NextNumber(0.8, 1.2), r = rng:NextNumber(0.62, 1), a = rng:NextNumber(0, 0.55), tw = rng:NextNumber(-0.45, 0.45),
        sw = rng:NextNumber(0, 6), hp = rng:NextNumber(-14, 6), hy = yawTo(m, camP) * rng:NextNumber(0.5, 1), lod = lod}}
    end
    S._walls = {}
    for _, d in ipairs(S.stage:GetChildren()) do
      if d.Name:sub(1, 9) == "WallSpray" then S._walls[#S._walls + 1] = {d.Name, 64.5 + rng:NextNumber(0, 0.5), 40}
      elseif d.Name:sub(1, 9) == "BackSpray" then S._walls[#S._walls + 1] = {d.Name, 64.8 + rng:NextNumber(0, 0.6), 40} end
    end
  end})

-- ================= 653-655  the first exile's colossal, behind the island =================
local function colTick(S, t)
  local col = act(S, "Colossal")
  local D0, eF = mark(S, "D0"), mark(S, "eyeFullY")
  local eye = (t < 84.95) and -340 or lerp(-340, 70, eout((t - 84.95) / 1.1))
  local lift = eye - (eF - D0)
  if t >= 86.55 then lift = lerp(lift, D0, 1 - (1 - clamp((t - 86.55) / 1.9, 0, 1)) ^ 2.4) end
  if not col:GetAttribute("C0Pivot") then col:SetAttribute("C0Pivot", col:GetPivot()) end   -- the sunk pivot (survives quick re-runs)
  col:PivotTo(col:GetAttribute("C0Pivot") + V3(0, lift, 0))
  local b = 1 - eout((t - 85.35) / 0.5)
  spose(S, col, {blink = b, eyeGlow = 0.1 + 0.9 * sm(85.35, 86.4, t), headPitch = lerp(-6, -16, sm(86.5, 88.4, t)), arc = lerp(0.5, 0.88, sm(87.45, 88.6, t)), swim = 0.2 + 0.06 * sin(t * 0.7), waterY = 0})
  if t > 86.55 and not S._cs then S._cs = true; svSplash(S, col, 2) end
  splashAt(S, "ColSplash", t, 86.55, 70)
  local parts = {col.Head}; for i = 38, 20, -2 do parts[#parts + 1] = col.Body:FindFirstChild(string.format("Link%02d", i)) end
  cascades(S, "Fall", parts, (t > 86.5) and lerp(90, 40, sm(87.6, 88.6, t)) or 0, 0)
  for i, m in ipairs(S._fg) do spose(S, m, {swim = (m:GetAttribute("swim") or 0) + 0.15 * sin(t * 0.6 + i), headYaw = yawTo(m, col.Head.Position) * 0.6, headPitch = 8 * sm(86.5, 88.2, t)}) end
  spose(S, act(S, "HeroSerp"), {swim = 0.3 + 0.15 * sin(t * 0.5), headYaw = yawTo(act(S, "HeroSerp"), col.Head.Position) * 0.5, headPitch = 6 * sm(86.5, 88.2, t)})
  riderTick(S, t, col.Head.Position)
  return col
end
local function colInit(S)
  S._c0 = nil; S._cs = nil; S._oldYaw = nil
  riderInit(S)
  S._fg = serpents(S, "Army")
end
local COLOVER = {rays = 0.16, atmD = 0.11, haze = 0.7, cloud = {0.7, 0.72, Color3.fromRGB(86, 124, 104)}}
mk(653, "ff_storm", function(lt, dur, S, t)
  colTick(S, t)
  local u = sm(-0.5, dur + 0.5, lt)
  local H = mark(S, "head")
  local pos = V3(63815, 12, 422)   -- locked off: the foreground necks hold their places, nothing sweeps the lens
  return look(pos, H:Lerp(V3(64350, 0, 1250), 0.2) + V3(0, 80, 0)), lerp(37, 33, u), 0.0012
end, {need = {"Colossal", "HeroSerp"}, focus = 1200, focusR = 2000, far = 0, over = COLOVER, init = colInit})
mk(654, "ff_storm", function(lt, dur, S, t)
  local col = colTick(S, t)
  local e = col.Head.Eye.WorldPosition
  local u = sm(-0.5, dur + 0.5, lt)
  return look(V3(63860, 45, 300), V3(e.X, math.max(e.Y, 40), e.Z) + V3(0, 10 * u, 0)), lerp(20, 16, u), 0.0008
end, {need = {"Colossal"}, focus = 1500, focusR = 700, far = 0, over = COLOVER, init = colInit})
mk(655, "ff_storm", function(lt, dur, S, t)
  local col = colTick(S, t)
  local u = sm(-0.5, dur + 0.5, lt)
  local H = mark(S, "head")
  local k = sm(86.6, 88.4, t)
  local pos = V3(63890, 5, 330) + V3(0, 0, 10 * u)
  local hF = mark(S, "headFullY")
  local tgt = (H + V3(-160, 140, -60)):Lerp(V3(H.X - 260, hF * 0.46, H.Z - 120), k)
  return look(pos, tgt), lerp(70, 84, k), 0.0012 + 0.006 * sm(86.5, 87.2, t) * (1 - sm(87.6, 88.4, t))
end, {need = {"Colossal", "HeroSerp"}, focus = 1500, focusR = 2000, far = 0, over = COLOVER, init = colInit})

-- shots on their own windows (656: the first exile beat on "His serpent", then 655 the wide on "was bigger than the island.")
local function mkAt(n, ta, tb, light, fn, o)
  local LS0 = K.LS
  local c = table.clone(LS0); c[n - 600] = ta; c[n - 599] = tb; K.LS = c
  local r = mk(n, light, fn, o)
  K.LS = LS0
  return r
end
local function attrNums(name) local a = workspace:GetAttribute(name); if not a or a == "" then return nil end; local q = {}; for w in a:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end; return q end
local function flutter(S, t)
  local r = S.stage:FindFirstChild("Colossal_Rider"); if not r then return end
  local pole, flag, st = r:FindFirstChild("BannerPole"), r:FindFirstChild("Banner"), r:FindFirstChild("BannerStripe")
  if not (pole and flag) then return end
  local F = r:GetPivot()   -- the banner turns with him
  local base = (F - F.Position) + pole.Position + V3(0, pole.Size.Y / 2 - 1.6, 0)
  local cf = base * ANG(0, 0.22 * sin(t * 7.3) + 0.08 * sin(t * 13.1), 0) * CF(-flag.Size.X / 2, 0, 0)
  flag.CFrame = cf; if st then st.CFrame = cf * CF(0, 0.4, 0.01) end
end
-- 656: a medium on the colossal's brow as it rises out of the water mountain: the tiny old man with the white beard, staff and banner
mkAt(656, 86.55, 87.18, "ff_storm", function(lt, dur, S, t)
  local q = attrNums("FF656") or {-5, 6.2, -23.5, -2.2, 4.0, 0, 40, 180}   -- up-slope of him, as close to the rising crown as the lens can sit
  S._oldYaw = q[8] or 180   -- he turns to face the lens: behind him the brow drops away to the sea far below
  local col = colTick(S, t)
  flutter(S, t)
  local rd = S.stage:FindFirstChild("Colossal_Rider")
  local F = rd and rd:GetPivot() or yawFrame(col.Head.RiderSpot)
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = (F * CF(q[1], q[2], q[3] + 1.5 * u)).Position
  local tgt = (F * CF(q[4], q[5], q[6])).Position
  S._fd = (pos - F.Position).Magnitude
  return look(pos, tgt), q[7], 0.0015
end, {need = {"Colossal", "Colossal_Rider"}, focus = function(lt, dur, S) return S._fd or 20 end, focusR = 6, far = 0.3, over = COLOVER, init = colInit})
-- 655 (re-timed to start on "was"): the wide, the head filling the upper third and blocking the sky
mkAt(655, 87.18, 88.52, "ff_storm", function(lt, dur, S, t)
  local col = colTick(S, t)
  flutter(S, t)
  local q = attrNums("FF655") or {64120, 6, 470, 64420, 470, 1150, 78}
  local u = sm(-0.4, dur + 0.4, lt)
  local pos = V3(q[1], q[2], q[3]) + V3(0, 0, 8 * u)
  return look(pos, V3(q[4], q[5], q[6])), q[7], 0.0012 + 0.005 * (1 - sm(87.3, 88.2, t))
end, {need = {"Colossal", "HeroSerp"}, focus = 1500, focusR = 2000, far = 0, over = COLOVER,
  init = function(S)
    colInit(S)
    -- the water mountain has done its work: clear the dome above the swell (client-local; the server rebuilds it for 653/654)
    local H = mark(S, "head")
    task.wait(2.5)   -- let the server's terrain (the dome it just built) finish replicating, then clear it locally
    if H then workspace.Terrain:FillBlock(CF(H.X, 86, H.Z), V3(780, 148, 780), Enum.Material.Air) end
  end})

return L
