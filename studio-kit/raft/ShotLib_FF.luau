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
      if _G.FF_DOMECLR and (n < 654 or n > 656) then pcall(_G.FF_DOMECLR) end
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

-- (602 and 603 moved below 601: OPENING FIX 12-12 night)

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
      if r then
        -- the offset is cached on the rider the first time (a quick re-run must not pick up the last shot's tumble)
        local off = r:GetAttribute("ROff")
        if typeof(off) ~= "CFrame" then off = yawFrame(m.Head.RiderSpot):ToObjectSpace(r:GetPivot()); r:SetAttribute("ROff", off) end
        S._roff[m] = {r, off}; S._riders[#S._riders + 1] = r
      end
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

-- ================= OPENING FIX (12-12 night, Instagram trial re-cut): 601-603 keep the hero and his serpent on screen to 3.75 s =================
-- client-side spray / cascade emitters for the opening (rebuilt at each init, slowed to the filming speed)
local function openFX(S, list)
  local f = workspace:FindFirstChild("FFOpenFX"); if f then f:Destroy() end
  f = Instance.new("Folder"); f.Name = "FFOpenFX"; f.Parent = workspace
  local ts = 1 / (S.SLOW or 5)
  local out = {}
  for _, o in ipairs(list) do
    local p = K.part(f, o.name, o.size or V3(6, 1, 6), CF(0, -500, 0), C(255, 255, 255), Enum.Material.SmoothPlastic); p.Transparency = 1; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false
    local e1 = K.emitter(p, "Drops", {tex = "rbxasset://fishfoodserpents/spray-bead.png", rate = o.rate or 60, col = C(240, 252, 255), s0 = o.s0 or 0.7, s1 = o.s1 or 0.2, a0 = 0, a1 = 0.4, l0 = 0.6, l1 = 1.3,
      v0 = o.v0 or 10, v1 = o.v1 or 22, spread = o.spread or 35, acc = o.acc or V3(0, -30, 0), dir = o.dir or Enum.NormalId.Top, le = 0.25, shape = Enum.ParticleEmitterShape.Box})
    local e2 = K.emitter(p, "Mist", {rate = (o.rate or 60) * 0.06, col = C(236, 246, 250), s0 = o.m0 or 1.6, s1 = o.m1 or 4, a0 = 0.5, a1 = 0.9, l0 = 0.9, l1 = 1.8, v0 = 2, v1 = 6, spread = 60, acc = V3(0, -3, 0), dir = o.dir or Enum.NormalId.Top, shape = Enum.ParticleEmitterShape.Box})
    e1.TimeScale = ts; e2.TimeScale = ts
    out[o.name] = p
  end
  return out
end
-- the grown hero's cloak snapping in the wind (the back accessory's attachment is swung; the rigid constraint follows in Play)
local function cloakSnap(S, t, amt)
  local r = act(S, "HeroSerp_Rider"); if not r then return end
  for _, a in ipairs(r:GetChildren()) do
    if a:IsA("Accessory") then
      local h = a:FindFirstChild("Handle"); local at = h and h:FindFirstChildOfClass("Attachment")
      if at and at.Name:find("Back") then
        local o = at:GetAttribute("C0"); if typeof(o) ~= "CFrame" then o = at.CFrame; at:SetAttribute("C0", o) end
        at.CFrame = o * ANG(rad(amt * (0.55 + 0.45 * sin(t * 17))), rad(amt * 0.3 * sin(t * 11)), rad(amt * 0.2 * sin(t * 13)))
      end
    end
  end
end
local function heroInit(S)
  riderInit(S)
  local hero = act(S, "HeroSerp")
  if hero then local p0 = hero:GetAttribute("P0"); if typeof(p0) ~= "CFrame" then p0 = hero:GetPivot(); hero:SetAttribute("P0", p0) end; S._p0 = p0 end
end
local function bez3(a, b, c, d, u) local v = 1 - u; return a * v * v * v + b * 3 * v * v * u + c * 3 * v * u * u + d * u * u * u end

-- ================= 601  In this town,  (FRAME 0, MOVING: the sapphire serpent surges at the lens, the camera cranes up past its snout and eye to the hero) =================
mk(601, "ff_f0", function(lt, dur, S, t)
  local hero = act(S, "HeroSerp")
  local sg = 9.5 * (lt + 0.5) + 2.5 * sm(-0.5, 1.5, lt)
  if hero and S._p0 then hero:PivotTo(S._p0 * CF(0, 0, -sg)) end
  spose(S, hero, {swim = 0.4 + t * 0.8, rise = 0.82 + 0.02 * sin(t * 5), arc = 0.12, headPitch = -6 + 3 * sin(t * 3.1)})
  for _, a in ipairs(S._army) do spose(S, a[1], {swim = a[2] + t * 1.1, rise = a[3] + 0.03 * sin(t * 2 + a[2])}) end
  local H0 = mark(S, "heroHead")
  local Hn = (hero and hero.Head.Position) or (H0 + V3(0, 0, -sg))     -- the head itself (it sways with the swim)
  -- the crane: low in front of the snout -> up past the right eye -> level with the hero (fast, an ease-out that still moves at the cut)
  local x = clamp((lt + 0.02) / 0.96, 0, 1)
  local u = 1 - (1 - x) ^ 1.7
  -- mostly world-fixed at first (the head rushes at the lens), locked to the head by the cut
  local base = H0:Lerp(Hn, 0.3 + 0.7 * u)
  local cam = base + bez3(V3(7, -1.5, -27), V3(12.5, 0, -20), V3(8, 5, -14), V3(3.6, 7.0, -10.5), u)
  local aim = (Hn + V3(-1, 3.5, 4)):Lerp(Hn + V3(-0.6, 6.0, 3.5), u)
  riderTick(S, t, cam)
  cloakSnap(S, t, 14)
  local fx = S._fx
  if fx and hero then
    local hd = hero.Head
    fx.Chin.CFrame = hd.CFrame * CF(0, -hd.Size.Y * 0.45, -hd.Size.Z * 0.3)
    fx.Crest.CFrame = hd.CFrame * CF(0, hd.Size.Y * 0.2, hd.Size.Z * 0.2) * ANG(rad(-60), 0, 0)
  end
  return look(cam, aim), lerp(64, 56, u), 0.0018
end, {need = {"HeroSerp"}, focus = function(lt) return lerp(24, 11, clamp(lt / 0.95, 0, 1)) end, focusR = 400, far = 0.04, probe = 8,
  init = function(S)
    heroInit(S)
    S._army = {}
    for _, m in ipairs(serpents(S, "Army")) do S._army[#S._army + 1] = {m, m:GetAttribute("swim") or 0, m:GetAttribute("rise") or 0.8} end
    for _, d in ipairs(S.stage:GetChildren()) do if d.Name:sub(1, 9) == "WallSpray" then for _, e in ipairs(d:GetChildren()) do if e:IsA("ParticleEmitter") then e.Rate = (e.Name == "Mist") and 6 or 30 end end end end
    -- water pouring off the chin and spray thrown back off the crest as it surges
    S._fx = openFX(S, {{name = "Chin", size = V3(10, 2, 8), rate = 90, dir = Enum.NormalId.Bottom, v0 = 2, v1 = 8, acc = V3(0, -34, 0), spread = 40},
      {name = "Crest", size = V3(9, 1, 6), rate = 70, dir = Enum.NormalId.Top, v0 = 10, v1 = 24, acc = V3(0, -20, 18), spread = 30, s0 = 0.6, s1 = 0.15}})
  end})

-- ================= 602  the weakest kid gets  (side-on at sea level: the serpent knifes west through bright water, the harbor small on the horizon) =================
mk(602, "ff_gold", function(lt, dur, S, t)
  local hero = act(S, "HeroSerp")
  local v = 26
  if hero and S._p0 then hero:PivotTo(S._p0 + V3(-v * (lt + 0.5), 0, 140)) end     -- 140 further out to sea: the harbor sits small on the horizon
  spose(S, hero, {swim = 0.3 + t * 3.2, rise = 0.125 + 0.006 * sin(t * 6), arc = 0.1, headPitch = -3 + 2 * sin(t * 4)})
  local hd = hero and hero.Head
  local hp = hd and hd.Position or V3(64100, 22, -1480)
  local x = clamp((lt + 0.5) / (dur + 1), 0, 1)
  local cam = V3(hp.X + lerp(-9, 1, x), 7.4 + 0.4 * sin(t * 7), hp.Z + lerp(17, 15.5, x))      -- low over the water beside it, a little ahead; it pulls past the lens (the harbor right behind him)
  riderTick(S, t, cam)
  local rdr = act(S, "HeroSerp_Rider"); if rdr then M.lookAt(rdr, cam, 0.95) end      -- he turns his face to the lens
  cloakSnap(S, t, 16)
  local fx = S._fx
  if fx then
    fx.Bow.CFrame = CF(hp.X + 7, 0.6, hp.Z)
    fx.Wake.CFrame = CF(hp.X + 26, 0.6, hp.Z + 1)
    fx.Wake2.CFrame = CF(hp.X + 52, 0.6, hp.Z + 2)
  end
  return look(cam, V3(hp.X + 1.5, hp.Y + 7.2, hp.Z - 5)), 60, 0.003
end, {need = {"HeroSerp"}, focus = 30, focusR = 400, far = 0.04,
  init = function(S)
    heroInit(S)
    S._fx = openFX(S, {{name = "Bow", size = V3(6, 1, 12), rate = 240, v0 = 14, v1 = 30, acc = V3(0, -30, 0), spread = 35, s0 = 1.1, s1 = 0.3},
      {name = "Wake", size = V3(14, 1, 10), rate = 80, v0 = 6, v1 = 14, acc = V3(10, -28, 0), spread = 45},
      {name = "Wake2", size = V3(18, 1, 12), rate = 50, v0 = 4, v1 = 10, acc = V3(10, -28, 0), spread = 50}})
  end})

-- ================= 603  pushed out to sea on a raft.  (over his shoulder from the serpent's head, high above: the packed pier far below, the tiny raft at its tip) =================
mk(603, "ff_gold", function(lt, dur, S, t)
  local hero = act(S, "HeroSerp")
  spose(S, hero, {swim = 0.4 + t * 0.9, rise = 0.82 + 0.012 * sin(t * 2.2), arc = 0.12, headPitch = -10 + 1.5 * sin(t * 1.7), headYaw = 2 * sin(t * 1.1)})
  opening(S, t)
  tick(S, S._cr, t)
  local R = mark(S, "raft") or V3(64000, 5.6, -1856)
  local rd = act(S, "HeroSerp_Rider")
  local rh = (rd and rd:FindFirstChild("Head") and rd.Head.Position) or (mark(S, "heroHead") + V3(0, 6, 0))
  riderTick(S, t, R)
  cloakSnap(S, t, 10)
  local u = sm(-0.5, dur + 0.5, lt)
  local cam = (rh + V3(3.4, 3.4, 8.4)):Lerp(rh + V3(2.9, 2.7, 6.2), u)      -- pushes in over his shoulder; his head stays at the left edge
  local aim = (R + V3(-7, 3, 10)):Lerp(R + V3(-6, 3, 2), u)
  return look(cam, aim), lerp(60, 54, u), 0.0012
end, {need = {"HeroSerp", "HeroKid"}, focus = 140, focusR = 300, far = 0.02,
  init = function(S)
    heroInit(S)
    openingInit(S, {{"laugh", 4}, {"point", 3}, {"idle", 1}}, nil, 300, 1.6, "overlooked")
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
  if not m:GetAttribute("C0Pivot") then m:SetAttribute("C0Pivot", m:GetPivot()) end
  local P0 = m:GetAttribute("C0Pivot")
  m:PivotTo(P0)
  spose(S, m, {rise = rise, swim = 0.2 + t * 0.35, headPitch = lerp(-2, -6, sm(54.9, 56.0, t)), arc = 0.1 + 0.65 * sm(54.9, 56.0, t), headYaw = -6, twist = 0.15 * sm(54.9, 56, t)})
  -- the raft rides the snout once it is up
  local raft, kid = act(S, "KidRaft"), act(S, "LittleKid")
  local h = m.Head
  local sn = (h.CFrame * CF(0, h.Size.Y * 0.28, -h.Size.Z * 0.32)).Position
  -- straight up: hold the snout under the raft while it rises, then let it ease over to its bow above the dock
  local R0 = S._R635 or mark(S, "raft")
  local w = 1 - sm(54.95, 56.05, t)
  local dl = V3(R0.X - sn.X, 0, R0.Z - sn.Z) * w
  m:PivotTo(P0 + dl)
  local e = S._roff and S._roff[m]; if e then e[1]:PivotTo(e[1]:GetPivot() + dl) end
  sn = sn + dl
  if raft then
    S._r0 = S._r0 or raft:GetPivot()
    if kid and not S._kOff then S._kOff = S._r0:ToObjectSpace(kid:GetPivot()) end
    local cf
    if sn.Y > S._r0.Position.Y then
      local f = V3(h.CFrame.LookVector.X, 0, h.CFrame.LookVector.Z).Unit
      cf = CFrame.lookAt(sn, sn + f) * CF(0, 0.55, 0) * ANG(rad(-22) * w, 0, 0) * ANG(0, rad(90), 0) * ANG(rad(3) * sin(t * 3), 0, rad(3) * cos(t * 2.4))   -- tipped toward the lens while it is lifted, so the kid on it reads
    else
      cf = S._r0 * CF(0, sin(t * 2.2) * 0.1, 0)
    end
    raft:PivotTo(cf); if kid then kid:PivotTo(cf * S._kOff) end
  end
  if kid then M.idle(kid, t, 1.3); M.over(kid, {neck = {0.5, 0.2, 0}, waist = {0.2, 0, 0}, rs = {2.3, 0, 0.6}, re = {0.3, 0, 0}, ls = {2.1, 0, -0.6}, le = {0.3, 0, 0}, rh = {1.5, 0, 0.1}, lh = {1.5, 0, -0.1}, rk = {-2.0, 0, 0}, lk = {-1.8, 0, 0}}) end
  if t > tS and not S._spl then S._spl = true; svSplash(S, m, 2) end
  splashAt(S, "Erupt", t, tS, 70)
  local parts = {h}; for i = 38, 24, -2 do parts[#parts + 1] = m.Body:FindFirstChild(string.format("Link%02d", i)) end
  cascades(S, "Fall", parts, (t > tS) and lerp(95, 40, sm(55.2, 56.4, t)) or 0, 0)
  riderTick(S, t)
  tick(S, S._cr, t, {look = h.Position})
  -- camera: low on the dock boards, tilting up with the head
  local u = sm(-0.5, dur + 0.5, lt)
  local pos = V3(63996.5, 5.8, -1853.6) + V3(0, 0.2 * u, 0.6 * u)
  local R0 = S._R635 or mark(S, "raft")
  local rp = raft and raft:GetPivot().Position or h.Position
  local tgt = (R0 + V3(0, 6, 0)):Lerp(rp + V3(0, -12, 0), sm(54.0, 54.9, t))   -- the tilt keeps the little raft in frame as it is lifted
  return look(pos, tgt), 84, 0.002 + 0.02 * math.exp(-((t - tS - 0.1) / 0.18) ^ 2)
end, {need = {"HeroSerp", "KidRaft", "LittleKid", "Erupt"}, focus = 30, focusR = 80, far = 0.08, over = {clock = 15.8, lat = -30},   -- the sun behind the lens
  init = function(S)
    S._r0 = nil; S._kOff = nil; S._spl = nil
    hideNear("Town", {V3(63996.5, 0, -1853.6)}, 7)
    -- the raft waits just off the pier tip, in front of the lens: the snout comes straight up under it, close to camera
    local Rn = V3(63997, 0.4, -1800)
    S._R635 = Rn
    do
      local raft, kid = act(S, "KidRaft"), act(S, "LittleKid")
      local R0m = mark(S, "raft")
      if raft and R0m and not raft:GetAttribute("Moved635") then
        local dv = V3(Rn.X - R0m.X, 0, Rn.Z - R0m.Z)
        raft:PivotTo(raft:GetPivot() + dv); raft:SetAttribute("Moved635", true)
        if kid then kid:PivotTo(kid:GetPivot() + dv) end
        for _, nm in ipairs({"Erupt", "EruptFoam"}) do local p = S.stage:FindFirstChild(nm); if p then p.CFrame = p.CFrame + dv end end
      end
      -- the server seated the hero at the final (56.4) pose, then sank the serpent: put it back in that pose so his offset caches right
      local hs = act(S, "HeroSerp")
      if hs then SV.pose(hs, {rise = 0.62, swim = 0.2 + 56.4 * 0.35, headPitch = -6, arc = 0.75, headYaw = -6, twist = 0.15}) end
    end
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
-- the water mountain swelling on the horizon (652-653): a cosine hump of terrain water, written on this client as it grows.
-- 654 cuts to the server's own dome (same place, about the same size).
local DOME = {x = 64700, z = 1500, rb = 320, hmax = 165, n = 14}   -- just beside the colossal's head mark, clear of the island (nearest land 343)
local function attrN(name) local a = workspace:GetAttribute(name); if not a or a == "" then return nil end; local q = {}; for w in a:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end; return q end
local function domeClear()
  local d = _G.FF_DOME; if not d then return end
  workspace.Terrain:FillCylinder(CF(d.x, (d.h + 12) / 2, d.z), d.h + 12, d.rb + 12, Enum.Material.Air)
  _G.FF_DOME = nil
end
_G.FF_DOMECLR = domeClear
local function domeWrite(S, h)
  local H = V3(DOME.x, 0, DOME.z)
  local d = _G.FF_DOME
  if d and h < d.h - 0.5 then domeClear(); d = nil end
  if d and h - d.h < 2.5 then return end
  local T = workspace.Terrain
  for y = 2, h - 1, 4 do
    local r = DOME.rb / pi * math.acos(clamp(2 * y / h - 1, -1, 1))
    if r > 3 then T:FillCylinder(CF(H.X, y, H.Z), 4, r, Enum.Material.Water) end
  end
  _G.FF_DOME = {x = H.X, z = H.Z, rb = DOME.rb + 4, h = h}
end
local function domeH(t) return DOME.hmax * sm(80.9, 84.9, t) end
local function domeTick(S, t)
  local h = domeH(t)
  domeWrite(S, h)
  local H = V3(DOME.x, 0, DOME.z)
  local grow = (domeH(t + 0.05) - h) / 0.05
  for i = 1, DOME.n do
    local p = S.stage:FindFirstChild("DomeSpray" .. i)
    if p then
      local a = i * pi * 2 / DOME.n
      p.CFrame = CF(H.X + cos(a) * DOME.rb * 0.72, 0.19 * h + 1, H.Z + sin(a) * DOME.rb * 0.72)
      for _, em in ipairs(p:GetChildren()) do if em:IsA("ParticleEmitter") then em.Rate = (h > 6) and clamp(grow * 0.5, 3, 30) * ((em.Name == "Mist") and 0.1 or 1) or 0 end end
    end
  end
  return h
end
local STORMC = {}; for k, v in pairs(K.PRE.ff_storm) do STORMC[k] = v end; for k, v in pairs(COLOVER) do STORMC[k] = v end
-- 652/653: the colossal's arching back would break the surface behind the island before the reveal: keep all of it deep until 654
local function sinkCol(S, col)
  local dv = V3(0, -3000, 0)
  col:PivotTo(col:GetPivot() + dv)
  local e = S._roff and S._roff[col]; if e then e[1]:PivotTo(e[1]:GetPivot() + dv) end
end
mk(653, "ff_storm", function(lt, dur, S, t)
  sinkCol(S, colTick(S, t))
  domeTick(S, t)
  local u = sm(-0.5, dur + 0.5, lt)
  local q = attrN("FF653") or {63740, 70, 330, 64560, 25, 1450, 52}
  local pos = V3(q[1], q[2], q[3])   -- locked off: the foreground necks hold their places, nothing sweeps the lens
  return look(pos, V3(q[4], q[5], q[6])), q[7] - 4 * u, 0.0012
end, {need = {"Colossal", "HeroSerp", "DomeSpray1"}, focus = 1200, focusR = 2000, far = 0, over = COLOVER, init = colInit})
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

-- =====================================================================================
-- GATE 3 (12-11): the remaining serpent shots. Shots that share a stage are filmed back to back in one take (runq).
-- =====================================================================================
local NIGHT, DAWN, SUNSET, FOG = K.PRE.ff_night, K.PRE.ff_dawn, K.PRE.ff_sunset, K.PRE.ff_fog
-- (same curves as FFStage.nrPose / dockPose)
local function G_nrPose(t, rb)
  local r = (t < 23.2) and rb * clamp((t - 22.55) / 0.65, 0, 1) or (rb + (0.8 - rb) * sm(23.2, 26.6, t))
  return {rise = r, arc = 0.06 + 0.42 * sm(23.4, 26.2, t), twist = 0.42 * sm(23.6, 26.4, t), headPitch = lerp(0, 30, sm(22.9, 24.6, t)) - 18 * sm(24.6, 26.2, t), headYaw = 0, swim = 0.3 + t * 0.22, blink = 0, waterY = 0}
end
local function G_dockPose(t)
  local a = sm(56.2, 57.6, t); local b = sm(57.9, 58.9, t)
  return {rise = lerp(0.6, 0.47, a) + 0.05 * b, arc = lerp(0.75, 0.9, a) + 0.1 * b, twist = 0.15, headPitch = lerp(-6, 16, a) + 10 * b, headYaw = -6 + 4 * b, swim = 0.2 + t * 0.2, blink = 0, waterY = 0}
end
local CA_TUMBLE = {neck = {0.4, 0, 0}, waist = {0.3, 0, 0.3}, rs = {2.6, 0, 0.6}, ls = {2.2, 0, -0.9}, re = {0.5, 0, 0}, le = {0.4, 0, 0}, rh = {0.9, 0, 0.4}, lh = {-0.4, 0, -0.5}, rk = {-1.2, 0, 0}, lk = {-0.3, 0, 0}}
local function snoutOf(m) local h = m.Head; return (h.CFrame * CF(0, -h.Size.Y * 0.1, -h.Size.Z * 0.3)).Position end
local function c0(m) return m:GetAttribute("C0Pivot") or m:GetPivot() end
local function glide(m, off) if m then m:PivotTo(c0(m) * off) end end
local function flat(v) local f = V3(v.X, 0, v.Z); return (f.Magnitude > 1e-3) and f.Unit or V3(0, 0, -1) end
local CHEER = {rs = {2.5, 0, 0.35}, ls = {2.5, 0, -0.35}, re = {0.3, 0, 0}, le = {0.3, 0, 0}}
local ARMSOUT = {rs = {0.2, 0, 1.3}, ls = {0.2, 0, -1.3}, re = {0.15, 0, 0}, le = {0.15, 0, 0}}
-- riders with a little variety: most stand tall, some fold their arms, some cheer (waving)
local function riderMix(S, t, look)
  for i, r in ipairs(S._riders or {}) do
    local sd = r:GetAttribute("Seed") or i
    M.idle(r, t, sd * 0.7)
    if r.Name:find("Colossal") then M.over(r, OLDSTANCE)
    elseif r.Name:find("HeroSerp") then M.over(r, STANCE)
    else
      local k = math.floor(sd * 10) % 3
      if k == 0 then local w = 0.35 * sin(t * 6 + sd * 3); M.over(r, {rs = {2.4 + w, 0, 0.35}, ls = {2.4 - w, 0, -0.35}, re = {0.3, 0, 0}, le = {0.3, 0, 0}})
      elseif k == 1 then M.over(r, P.arms) else M.over(r, STANCE) end
    end
    if look then M.lookAt(r, look, 0.4) end
  end
end
-- the raft rides the snout, kept level (a gentle rock), once the snout is above its resting height
local function rideRaft(S, m, t, raftName, kidName, lift, onHead)
  local raft, kid = act(S, raftName or "HeroRaft"), act(S, kidName or "HeroKid")
  if not raft then return end
  S._r0 = S._r0 or raft:GetPivot()
  if kid and not S._kOff then S._kOff = S._r0:ToObjectSpace(kid:GetPivot()) end
  local sn = onHead and m.Head.RiderSpot.WorldPosition or snoutOf(m)
  local cf
  if sn.Y + (lift or 0.55) > S._r0.Position.Y then
    local f = flat(m.Head.CFrame.LookVector)
    cf = CFrame.lookAt(sn, sn + f) * CF(0, lift or 0.55, 0) * ANG(0, rad(90), 0) * ANG(rad(2.5) * sin(t * 3), 0, rad(2.5) * cos(t * 2.4))
  else
    cf = S._r0 * CF(0, sin(t * 2.2) * 0.1, 0)
  end
  raft:PivotTo(cf); if kid then kid:PivotTo(cf * S._kOff) end
  return cf
end
local function setMoon(S, pos, size)
  local mo, ha = act(S, "BigMoon"), act(S, "BigMoonHalo")
  if mo then mo.Size = V3(size, size, size); mo.CFrame = CF(pos) end
  if ha then ha.Size = V3(size * 2.1, size * 2.1, size * 2.1); ha.CFrame = CF(pos) end
end
local function emitRate(S, name, rate, pos)
  local p = S.stage:FindFirstChild(name); if not p then return end
  if pos then p.CFrame = CF(pos) end
  for _, e in ipairs(p:GetChildren()) do if e:IsA("ParticleEmitter") then e.Rate = rate * ((e.Name == "Mist") and 0.3 or 1) end end
end
-- where the neck crosses the water (for a wake)
local function waterCross(m, water)
  water = water or 0
  local b = m:FindFirstChild("Body"); if not b then return nil end
  local n = m:GetAttribute("LinkCount") or 38
  local best
  for i = 2, n do
    local a, c = b:FindFirstChild(string.format("Link%02d", i - 1)), b:FindFirstChild(string.format("Link%02d", i))
    if a and c then
      local ya, yc = a.Position.Y - water, c.Position.Y - water
      if ya * yc <= 0 and math.abs(yc - ya) > 1e-3 then best = a.Position:Lerp(c.Position, -ya / (yc - ya)) end
    end
  end
  return best
end
local function upperLinks(m, a, b) local l = {m.Head}; for i = a, b, -2 do l[#l + 1] = m.Body:FindFirstChild(string.format("Link%02d", i)) end; return l end
local function nightOver(x) local o = lerpPre(NIGHT, DAWN, x); o.moon = 0; o.clock = (NIGHT.clock + (DAWN.clock + 24 - NIGHT.clock) * x) % 24; return o end

-- ================= 614  slid under me.  (water level by the raft: a dark ridge breaks the glassy sea beside it; the raft rocks) =================
local function nrInit(S, face)
  S._r0 = nil; S._kOff = nil
  riderInit(S)
  local kid = act(S, "HeroKid"); prep({kid}); kidFace(S, kid, face or "shocked")
end
mk(614, "ff_night", function(lt, dur, S, t)
  local m = act(S, "HeroSerp")
  local R = mark(S, "raft")
  local fwd, side = S._f614, S._s614
  -- the body lies along the surface beside the raft and slides past (its back just breaking the water)
  local slide = -70 + 48 * (t - 17.4)
  local B = V3(R.X, S._lift or -10, R.Z) + side * 30
  m:PivotTo(CFrame.lookAt(B + fwd * slide, B + fwd * (slide + 10)))
  spose(S, m, {rise = 0, arc = -0.06, twist = 0, headPitch = 0, swim = 1.2 + t * 1.6, waterY = -60})
  local raft, kid = act(S, "HeroRaft"), act(S, "HeroKid")
  if raft then
    S._r0 = S._r0 or raft:GetPivot()
    if kid and not S._kOff then S._kOff = S._r0:ToObjectSpace(kid:GetPivot()) end
    local k = sm(17.7, 18.1, t)
    local cf = S._r0 * CF(0, sin(t * 3.1) * 0.12 * k, 0) * ANG(rad(5) * sin(t * 4.2) * k, 0, rad(7) * sin(t * 3.4 + 0.6) * k)
    raft:PivotTo(cf); if kid then kid:PivotTo(cf * S._kOff) end
  end
  idle(kid, t, 1.3, P.hug)
  if kid then M.lookAt(kid, R + side * 30 + V3(0, 1, 0), 0.7) end
  for i = 1, 4 do
    local p = V3(R.X, 0.3, R.Z) + side * 27 + fwd * (-14 + i * 9)
    local sp = S.stage:FindFirstChild("Ridge" .. i); if sp and not S["_rg" .. i] then sp.CFrame = CF(p) end
    splashAt(S, "Ridge" .. i, t, 17.78 + i * 0.12, 26)
  end
  local u = sm(-0.4, dur + 0.4, lt)
  local tg = R + fwd * 8 + side * 7.8
  local cam = tg + (R - fwd * 33.5 - side * 20 + V3(0, 21.6, 0) - tg) * lerp(1.0, 0.86, u)
  return look(cam, tg + V3(0, 0.6 * sin(t * 1.5), 0)), 60, 0.0012
end, {need = {"HeroSerp", "HeroRaft", "HeroKid", "BigMoon"}, focus = 30, focusR = 22, far = 0.2, over = {moon = 0},
  init = function(S)
    nrInit(S, "shocked")
    local R = mark(S, "raft")
    local f = V3(1, 0, 0.35).Unit
    S._f614, S._s614 = f, V3(-f.Z, 0, f.X)
    -- lift so the back just breaks the surface
    local m = act(S, "HeroSerp")
    local B0 = V3(R.X, 0, R.Z) + S._s614 * 30
    m:PivotTo(CFrame.lookAt(B0, B0 + f)); SV.pose(m, {rise = 0, arc = -0.06, twist = 0, headPitch = 0})
    local top = -1e9; for i = 10, 28 do local l = m.Body:FindFirstChild(string.format("Link%02d", i)); if l then top = math.max(top, l.Position.Y + l.Size.Y * 0.46) end end
    S._lift = -top + 4.5
    local cam = R - f * 33.5 - S._s614 * 20 + V3(0, 21.6, 0)
    setMoon(S, cam + (R + f * 8 + S._s614 * 7.8 - cam).Unit * 2600 + V3(0, 900, 0), 560)
  end})

-- ================= 618  The serpent didn't eat me.  (low from the water: the head breaks the surface, the raft balanced on its snout) =================
local function nrTick(S, t)
  local m = act(S, "HeroSerp")
  glide(m, CF())
  spose(S, m, G_nrPose(t, mark(S, "rb") or 0.2))
  local cf = rideRaft(S, m, t, nil, nil, 0.7, true)
  local kid = act(S, "HeroKid")
  idle(kid, t, 1.3, P.hug)
  if t > 23.1 and not S._spl then S._spl = true; svSplash(S, m, 1.4) end
  splashAt(S, "Break", t, 23.15, 60)
  cascades(S, "Fall", upperLinks(m, 38, 26), (t > 23.1) and lerp(60, 26, sm(23.6, 25.4, t)) or 0, 0)
  return m, cf
end
mk(618, "ff_night", function(lt, dur, S, t)
  local m, cf = nrTick(S, t)
  local R = mark(S, "raft")
  local f, sd = S._f, S._s
  local u = sm(-0.4, dur + 0.4, lt)
  local rp = cf and cf.Position or R
  local cam = R + f * 24 + sd * 62 + V3(0, lerp(10, rp.Y + 3, sm(23.0, 24.2, t)), 0)
  return look(cam, R:Lerp(rp, 0.95) + V3(0, -5 + 3 * u, 0)), 46, 0.0015 + 0.004 * math.exp(-((t - 23.2) / 0.2) ^ 2)
end, {need = {"HeroSerp", "HeroRaft", "HeroKid", "BigMoon"}, focus = 48, focusR = 40, far = 0.1, over = {moon = 0},
  init = function(S)
    nrInit(S, "shocked")
    local m = act(S, "HeroSerp"); local R = mark(S, "raft")
    S._f = flat(c0(m).LookVector); S._s = V3(-S._f.Z, 0, S._f.X)
    local cam = R + S._f * 20 + S._s * 58 + V3(0, 14, 0)
    setMoon(S, cam + ((R + V3(0, 26, 0)) - cam).Unit * 2600, 560)
  end})

-- ================= 619  It lifted me up, raft and all,  (wide, the giant moon behind: the neck rises, the tiny raft on top) =================
mk(619, "ff_night", function(lt, dur, S, t)
  local m, cf = nrTick(S, t)
  local u = sm(-0.4, dur + 0.4, lt)
  local cam = S._cam + V3(0, 3 * u, 0)
  local rp = cf and cf.Position or mark(S, "raft")
  return look(cam, S._end:Lerp(rp, 0.35) + V3(0, -12, 0)), 44, 0.0012
end, {need = {"HeroSerp", "HeroRaft", "HeroKid", "BigMoon"}, focus = 240, focusR = 160, far = 0.04, over = {moon = 0},
  init = function(S)
    nrInit(S, "shocked")
    local m = act(S, "HeroSerp"); local R = mark(S, "raft")
    local f = flat(c0(m).LookVector); local sd = V3(-f.Z, 0, f.X)
    glide(m, CF()); SV.pose(m, G_nrPose(26.3, mark(S, "rb") or 0.2))
    local e = m.Head.RiderSpot.WorldPosition; S._end = e
    S._cam = R + f * 110 + sd * 230 + V3(0, 5, 0)
    setMoon(S, S._cam + (e + V3(0, 6, 0) - S._cam).Unit * 2600, 520)
    SV.pose(m, G_nrPose(24.3, mark(S, "rb") or 0.2))
  end})

-- ================= 620  and carried me to an island.  (chase alongside the neck at dawn: sea stacks and spray race past, the island ahead) =================
mk(620, "ff_night", function(lt, dur, S, t)
  local u = sm(-0.5, dur + 0.5, lt)
  S._ffOver = nightOver(0.8 + 0.2 * u)
  local m = act(S, "HeroSerp")
  local q0, d = mark(S, "q0"), mark(S, "qd")
  local s = 74 * (t - 25.9)
  m:PivotTo(CFrame.lookAt(q0 + d * s, q0 + d * (s + 10)))
  spose(S, m, {rise = 0.5 + 0.03 * sin(t * 2.4), arc = 0.42, twist = 0.1 * sin(t * 1.3), headPitch = 2 + 3 * sin(t * 2.4), headYaw = 4 * sin(t * 1.7), swim = t * 3.2})
  local cf = rideRaft(S, m, t, nil, nil, 0.7, true)
  local kid = act(S, "HeroKid")
  idle(kid, t, 1.3, {waist = {-0.35, 0, 0}, neck = {0.35, 0, 0}, rs = {0.6, 0, 0.5}, re = {0.6, 0, 0}, ls = {0.6, 0, -0.5}, le = {0.6, 0, 0}, rh = {1.3, 0, 0.15}, lh = {1.3, 0, -0.15}, rk = {-1.9, 0, 0}, lk = {-1.9, 0, 0}})
  local wc = waterCross(m)
  if wc then emitRate(S, "Wake1", 55, wc + V3(0, 0.3, 0)); emitRate(S, "Wake2", 35, wc + d * 6 + V3(0, 0.3, 0)) end
  cascades(S, "Fall", upperLinks(m, 38, 30), 14, 0)
  local H = m.Head.Position
  local sd = V3(-d.Z, 0, d.X)
  local cam = H - d * (30 - 5 * u) + sd * 11 + V3(0, 17, 0)
  return look(cam, H + d * 45 + V3(0, -9, 0)), 54, 0.003
end, {need = {"HeroSerp", "HeroRaft", "HeroKid"}, focus = 34, focusR = 30, far = 0.06, over = nightOver(0.8),
  init = function(S)
    nrInit(S, "determined"); setMoon(S, V3(0, -3000, 0), 10)
    -- after 619 the raft is up in the air: start this run from its resting pose on the night sea
    local raft, kid = act(S, "HeroRaft"), act(S, "HeroKid")
    if raft and kid then S._kOff = raft:GetPivot():ToObjectSpace(kid:GetPivot()); local p = raft:GetPivot(); S._r0 = CF(mark(S, "raft")) * (p - p.Position) end
  end})

-- ================= 623  All of them riding sea serpents.  (wide lagoon: dozens of heads rise in a wave toward camera, riders on every head) =================
local function lagInit(S, hidePair)
  riderInit(S)
  local rng = Random.new(623)
  S._lag = {}
  for _, m in ipairs(serpents(S, "Lag")) do
    local row = m:GetAttribute("Row") or 0
    local lod = (m:GetAttribute("Variant") or ""):find("_lod") ~= nil
    S._lag[#S._lag + 1] = {m, {t0 = 32.78 + (5 - row) * 0.21 + rng:NextNumber(0, 0.2), d = rng:NextNumber(0.75, 1.05), r = rng:NextNumber(0.52, 0.8), a = rng:NextNumber(-0.15, 0.3), tw = rng:NextNumber(-0.55, 0.55),
      sw = rng:NextNumber(0, 6), hp = rng:NextNumber(-12, 6), hy = rng:NextNumber(-25, 25), lod = lod}}
  end
  local kidS, teach = act(S, "KidSerp"), act(S, "TeachSerp")
  for _, m in ipairs({kidS, teach}) do glide(m, hidePair and CF(0, -600, 0) or CF()); spose(S, m, {}) end
  local list = {}; for _, r in ipairs(S._riders) do list[#list + 1] = r end; prep(list)
  local kid = kidS and S.stage:FindFirstChild(kidS:GetAttribute("Rider") or "")
  if kid then pcall(HF.prepareHead, kid) end
  S._kidR = kid; S._teachR = teach and S.stage:FindFirstChild(teach:GetAttribute("Rider") or "")
end
local function lagTick(S, t, settled)
  for _, a in ipairs(S._lag) do
    local m, q = a[1], a[2]
    local u = settled and 1 or eout((t - q.t0) / q.d)
    if not settled and t > q.t0 and not q.sp then q.sp = true; svSplash(S, m, q.lod and 0.7 or 1.1) end
    spose(S, m, {rise = q.r * u + 0.02 * sin(t * 1.7 + q.sw), arc = q.a * u, twist = q.tw * u, swim = q.sw + t * 0.9, headPitch = lerp(32, q.hp, u), headYaw = q.hy + 5 * sin(t * 0.8 + q.sw)})
  end
end
mk(623, "ff_dawn", function(lt, dur, S, t)
  lagTick(S, t, false)
  riderMix(S, t)
  local u = sm(-0.4, dur + 0.4, lt)
  local c = mark(S, "cam0") + V3(0, 34, -20)
  return look(c + V3(0, -6 * u, 20 * u), V3(64000, 16, 1000)), 60, 0.0015
end, {need = {"KidSerp", "TeachSerp"}, focus = 220, focusR = 200, far = 0.03, probe = 8,
  init = function(S) lagInit(S, true) end})

-- ================= 626-629  training in the lagoon =================
local function pairTick(S, t, kidPose, teachPose, kidOff)
  local kidS, teach = act(S, "KidSerp"), act(S, "TeachSerp")
  spose(S, kidS, {rise = 0.42 + 0.012 * sin(t * 1.6), arc = 0.2, twist = 0, headPitch = -4 + 2 * sin(t * 1.6), swim = 0.15 * sin(t * 0.9)})
  spose(S, teach, {rise = 0.5 + 0.012 * sin(t * 1.4 + 1), arc = 0.2, twist = 0, headPitch = -4 + 2 * sin(t * 1.4 + 1), headYaw = 6, swim = 0.15 * sin(t * 0.8 + 1)})
  local kid, tr = S._kidR, S._teachR
  if kidOff and kid then kid:PivotTo(kidOff(kid:GetPivot())) end
  if kid then M.idle(kid, t, 1.3); if kidPose then M.over(kid, kidPose) end end
  if tr then M.idle(tr, t, 0.4); if teachPose then M.over(tr, teachPose) end end
  return kidS, teach, kid, tr
end
local function pairInit(S, kidFaceName, teachFace)
  lagInit(S, false)
  local kid = S._kidR; if kid then kidFace(S, kid, kidFaceName) end
  if S._teachR then pcall(S.face, S._teachR, teachFace or "smile") end
end
mk(626, "ff_dawn", function(lt, dur, S, t)
  lagTick(S, t, true)
  local w = sin(t * 4.2)
  local kidS, teach, kid, tr = pairTick(S, t, {rs = {0.2, 0, 1.05 + 0.25 * w}, ls = {0.2, 0, -1.05 + 0.25 * w}, re = {0.2, 0, 0}, le = {0.2, 0, 0}, waist = {0, 0, 0.12 * w}, rk = {-0.45, 0, 0}, lk = {-0.45, 0, 0}, rh = {0.3, 0, 0.12}, lh = {0.3, 0, -0.12}},
    {rs = {0.2, 0, 1.35}, ls = {0.2, 0, -1.35}, re = {0.1, 0, 0}, le = {0.1, 0, 0}, rk = {-0.25, 0, 0}, lk = {-0.25, 0, 0}, rh = {0.15, 0, 0.1}, lh = {0.15, 0, -0.1}})
  if tr and kid then M.lookAt(tr, kid.Head.Position, 0.7); M.lookAt(kid, tr.Head.Position, 0.5) end
  local K0 = kidS.Head.RiderSpot.WorldPosition; local T0 = teach.Head.RiderSpot.WorldPosition
  local mid = K0:Lerp(T0, 0.5)
  local u = sm(-0.4, dur + 0.4, lt)
  return look(K0 + V3(-30 + 2 * u, 6, -40 + 4 * u), mid + V3(0, 3, 0)), 44, 0.0015
end, {need = {"KidSerp", "TeachSerp"}, focus = 50, focusR = 16, far = 0.15, init = function(S) pairInit(S, "determined", "smile") end})

mk(627, "ff_dawn", function(lt, dur, S, t)
  lagTick(S, t, true)
  local w, w2 = sin(t * 5.2), sin(t * 9.5)
  local kidS, teach, kid = pairTick(S, t, {rs = {1.4 * w2, 0, 1.3}, ls = {-1.4 * w2, 0, -1.3}, re = {0.3, 0, 0}, le = {0.3, 0, 0}, waist = {0.1, 0, 0.3 * w}, neck = {0.2, 0, -0.2 * w}, rk = {-0.6, 0, 0}, lk = {-0.5, 0, 0}, rh = {0.35, 0, 0.2}, lh = {0.3, 0, -0.2}},
    {rs = {0.1, 0, 0.25}, ls = {0.1, 0, -0.25}}, function(cf) return cf * ANG(0, 0, 0.16 * w) end)
  local H = kid and kid.Head.Position or kidS.Head.Position
  local f = flat(c0(kidS).LookVector); local sd = V3(-f.Z, 0, f.X)
  local cam = H - sd * 8.5 + f * 2.5 + V3(0, -6.5, 0)
  local roll = 0.14 * w
  local dir = (H + V3(0, 0.6, 0) - cam).Unit
  local up = (CFrame.fromAxisAngle(dir, roll) * Vector3.yAxis)
  return look(cam, H + V3(0, 0.6, 0), up), 50, 0.0015
end, {need = {"KidSerp"}, focus = 11, focusR = 4, far = 0.25, init = function(S) pairInit(S, "shocked", "smile") end})

mk(628, "ff_dawn", function(lt, dur, S, t)
  lagTick(S, t, true)
  local tf, te = 41.22, 41.8
  local x = clamp((t - tf) / (te - tf), 0, 1)
  local kidS = act(S, "KidSerp")
  local top = kidS.Head.RiderSpot.WorldPosition
  local f = flat(c0(kidS).LookVector); local sd = V3(-f.Z, 0, f.X)
  local entry = V3(top.X, 0, top.Z) + f * 9 - sd * 1.5
  local kidS2, teach, kid, tr = pairTick(S, t, (t < tf) and {rs = {1.6 * sin(t * 10), 0, 1.3}, ls = {-1.6 * sin(t * 10), 0, -1.3}, waist = {0.2, 0, 0.35 * sin(t * 6)}, rk = {-0.6, 0, 0}, lk = {-0.5, 0, 0}} or CA_TUMBLE,
    nil, function(cf)
      if t < tf then return cf * ANG(0, 0, 0.22 * sin(t * 6)) end
      local p = top + V3(0, 3, 0)
      local pos = p:Lerp(entry + V3(0, 1, 0), x) + V3(0, 3.5 * sin(x * math.pi), 0)
      if t > te + 0.05 then pos = entry + V3(0, -12, 0) end
      return CF(pos) * (cf - cf.Position) * ANG(0, 0, -2.6 * x) * ANG(-1.2 * x, 0, 0)
    end)
  if tr then
    if t > 41.5 then M.gesture(tr, t, "laugh", 41.5, {loop = true, seed = 2}); if not S._tl then S._tl = true; pcall(S.face, tr, "laugh") end end
    if kid then M.lookAt(tr, kid.Head.Position, 0.6) end
  end
  local sp = S.stage:FindFirstChild("KidSplash"); if sp and not S._kp then S._kp = true; sp.CFrame = CF(entry + V3(0, 0.2, 0)); local fo = S.stage:FindFirstChild("KidSplashFoam"); if fo then fo.CFrame = CF(entry.X, 0.15, entry.Z) end end
  splashAt(S, "KidSplash", t, te, 90)
  if t > te and not S._ps then S._ps = true; S.emit("PairSpray1", 30) end
  local mid = top:Lerp(act(S, "TeachSerp").Head.RiderSpot.WorldPosition, 0.4)
  return look(mid - sd * 44 + V3(0, -4, 0), mid + V3(0, -6.5, 0)), 52, 0.0012 + 0.004 * math.exp(-((t - te - 0.05) / 0.12) ^ 2)
end, {need = {"KidSerp", "TeachSerp"}, focus = 46, focusR = 16, far = 0.1, init = function(S) pairInit(S, "shocked", "smile") end})

mk(629, "ff_dawn", function(lt, dur, S, t)
  lagTick(S, t, true)
  local climb = 1 - sm(42.0, 42.45, t)
  local kidS, teach, kid = pairTick(S, t, (climb > 0.05) and {waist = {-0.5 * climb, 0, 0}, rs = {2.2 * climb, 0, 0.2}, ls = {2.2 * climb, 0, -0.2}, rh = {1.2 * climb, 0, 0}, rk = {-1.6 * climb, 0, 0}} or {rs = {0.75, 0, -0.55}, re = {1.9, 0, 0}, ls = {0.75, 0, 0.55}, le = {1.9, 0, 0}, neck = {0.12, 0, 0}},
    nil, function(cf) return cf + V3(0, -2.6 * climb, 0) end)
  if kid and not S._kd and climb < 0.1 then S._kd = true; kidFace(S, kid, "determined") end
  local H = kid and kid.Head.Position or kidS.Head.Position
  local u = sm(-0.4, dur + 0.4, lt)
  local f = flat(c0(kidS).LookVector); local sd = V3(-f.Z, 0, f.X)
  local fk = kid and flat(kid:GetPivot().LookVector) or f
  local cam = H + fk * (9.5 - 1.5 * u) - sd * 5 + V3(0, -6.5, 0)
  return look(cam, H + V3(0, -0.2, 0)), 46, 0.0012
end, {need = {"KidSerp"}, focus = 15, focusR = 6, far = 0.3, over = SUNSET, init = function(S) pairInit(S, "determined", "smile") end})

-- ================= 630 / 631  home through the fog =================
local function fogTick(S, t)
  local m = act(S, "HeroSerp")
  glide(m, CF(0, 0, -13 * (t - 43.0)))
  spose(S, m, {rise = 0.6 + 0.02 * sin(t * 1.3), arc = 0.32, headPitch = -6 + 2 * sin(t * 1.3), headYaw = 3 * sin(t * 0.9), swim = t * 0.9})
  riderMix(S, t)
  local wc = waterCross(m)
  if wc then emitRate(S, "Wake1", 30, wc + V3(0, 0.3, 0)); emitRate(S, "Wake2", 18, wc + V3(-3, 0.3, 4)) end
  return m, S.stage:FindFirstChild(m:GetAttribute("Rider") or "")
end
local function fogInit(S) riderInit(S); local h = act(S, "HeroSerp_Rider"); if h then pcall(HF.prepareHead, h); pcall(HF.set, h, "determined") end; emitRate(S, "FogBank", 3) end
mk(630, "ff_fog", function(lt, dur, S, t)
  local m, rd = fogTick(S, t)
  local F = rd and rd:GetPivot() or m.Head.CFrame
  local u = sm(-0.4, dur + 0.4, lt)
  return look((F * CF(3.6, 5.2, 20 - 2.5 * u)).Position, (F * CF(0, -2.5, -40)).Position), 50, 0.0012
end, {need = {"HeroSerp", "HeroSerp_Rider"}, focus = 20, focusR = 12, far = 0.25, over = {atmD = 0.66, haze = 2.8}, init = fogInit})
mk(631, "ff_fog", function(lt, dur, S, t)
  local u = sm(-0.4, dur + 0.4, lt)
  S._ffOver = {atmD = lerp(0.5, 0.36, u), haze = lerp(2.2, 1.7, u)}
  local m, rd = fogTick(S, t)
  local F = rd and rd:GetPivot() or m.Head.CFrame
  local cam = (F * CF(3.2, 9 - 2 * u, 24 - 8 * u)).Position
  return look(cam, V3(63998, 14, -1960)), 56, 0.0012
end, {need = {"HeroSerp", "HeroSerp_Rider"}, focus = 140, focusR = 140, far = 0.05, over = {atmD = 0.5, haze = 2.2}, init = fogInit})

-- ================= 636 / 637  the head lowers to the pier tip; the kid steps off; the captain backs away =================
local function dockTick(S, t)
  local m = act(S, "HeroSerp")
  spose(S, m, G_dockPose(t))
  riderMix(S, t)
  cascades(S, "Fall", upperLinks(m, 34, 28), 6, 0)
  return m
end
local function dockInit(S)
  S._r0 = nil; S._kOff = nil
  riderInit(S)
  local h = act(S, "HeroSerp_Rider"); if h then pcall(HF.prepareHead, h); pcall(HF.set, h, "grin0") end
  hideNear("Town", {V3(63998, 0, -1846), V3(64002.5, 0, -1857.5)}, 6.5)
  local pier = workspace.FF:FindFirstChild("Pier", true)
  if pier then for _, p in ipairs(pier:GetChildren()) do
    if p:IsA("BasePart") and (p.Name == "LampPost" or p.Name == "LampArm" or p.Name == "Lamp") and p.Position.Z < -1840 then _G.FF_HID[p] = p.CFrame; p:SetAttribute("OrigSize", p.Size); p.CFrame = p.CFrame + V3(0, -400, 0) end
  end end
  S._cr = crowd(S, town(V3(64000, 5, -1890), 70), {{"gasp", 5}, {"idle", 1}}, 0, 0.5, "shock")
  local l = {act(S, "LittleKid"), act(S, "Captain")}; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end; prep(l)
  pcall(S.face, act(S, "LittleKid"), "smile"); pcall(S.face, act(S, "Captain"), "shock")
end
mk(636, "ff_gold", function(lt, dur, S, t)
  local m = dockTick(S, t)
  local raft, kid = act(S, "KidRaft"), act(S, "LittleKid")
  local cf = rideRaft(S, m, t, "KidRaft", "LittleKid", 0.5)
  local deck = mark(S, "deck")
  local x = sm(56.85, 57.55, t)
  if kid and cf and x > 0 then
    local a = cf * S._kOff
    local b = CF(deck + V3(0.5, (kid:GetAttribute("Hip") or 2.2), -1.2)) * (a - a.Position)
    local p = a.Position:Lerp(b.Position, x) + V3(0, 0.9 * sin(x * math.pi), 0)
    kid:PivotTo(CF(p) * (a - a.Position))
  end
  if kid then local st = (x > 0 and x < 1) and sin(t * 14) or 0; M.idle(kid, t, 0.6); M.over(kid, {rh = {0.6 * st, 0, 0.05}, lh = {-0.6 * st, 0, -0.05}, rk = {-0.4 * math.abs(st), 0, 0}, rs = {0.3, 0, 0.35}, ls = {0.3, 0, -0.35}}) end
  local cap = act(S, "Captain"); if cap then idle(cap, t, 0.2, P.gasp); M.lookAt(cap, m.Head.Position, 0.6) end
  tick(S, S._cr, t, {look = m.Head.Position})
  local u = sm(-0.4, dur + 0.4, lt)
  local hp = m.Head.Position
  local tg = hp:Lerp(V3(63999, 10.5, -1848), sm(56.6, 57.5, t)) + V3(0, 0, 0)
  return look(V3(64036 - 1.5 * u, 13, -1838 + 1 * u), tg), 58, 0.0012
end, {need = {"HeroSerp", "KidRaft", "LittleKid", "Captain"}, focus = 36, focusR = 16, far = 0.15, init = dockInit})
mk(637, "ff_gold", function(lt, dur, S, t)
  local m = dockTick(S, t)
  rideRaft(S, m, t, "KidRaft", "LittleKid", 0.5)
  local kid = act(S, "LittleKid"); if kid then local d = mark(S, "deck"); kid:PivotTo(CF(d + V3(0.5, kid:GetAttribute("Hip") or 2.2, -1.2)) * ANG(0, rad(180), 0)); M.idle(kid, t, 0.6) end
  local cap = act(S, "Captain")
  local P0 = mark(S, "capP")
  local x = eout((t - 57.95) / 0.7)
  if cap then
    S._cap0 = S._cap0 or (cap:GetPivot() + V3(-1.2, 0, 7.5))   -- a step nearer the head, so he and its looming jaw share the frame
    cap:PivotTo(S._cap0 + V3(0.4 * x, 0, -3.6 * x))
    M.idle(cap, t, 0.2); M.over(cap, {waist = {0.3 * x, 0, 0}, neck = {0.35, 0, 0}, rs = {1.4 + 0.3 * sin(t * 7), 0, 0.5}, re = {1.2, 0, 0}, ls = {1.2, 0, -0.5}, le = {1.4, 0, 0}, rh = {-0.35 * x, 0, 0}, rk = {-0.5 * x, 0, 0}})
    M.lookAt(cap, m.Head.Position, 0.8)
    -- dynamic head: a gasp (jaw dropped, lips rounded, brows and lids up), trembling
    local fc = cap.Head:FindFirstChildOfClass("FaceControls")
    if fc then
      local j = 0.62 + 0.08 * sin(t * 17)
      for k, v in pairs({JawDrop = j, Funneler = 0.35, LeftUpperLipRaiser = 0.35, RightUpperLipRaiser = 0.35, LeftLowerLipDepressor = 0.5, RightLowerLipDepressor = 0.5, LipsTogether = 0,
        LeftEyeUpperLidRaiser = 0.9, RightEyeUpperLidRaiser = 0.9, LeftInnerBrowRaiser = 0.9, RightInnerBrowRaiser = 0.9, LeftOuterBrowRaiser = 0.8, RightOuterBrowRaiser = 0.8}) do pcall(function() fc[k] = v end) end
    end
  end
  tick(S, S._cr, t, {look = m.Head.Position})
  -- a long-lens medium on him from just behind the serpent's head: its jaw looms at the frame edge, the gasping town behind him
  local ch = cap and cap.Head.Position or P0
  local u = sm(-0.4, dur + 0.4, lt)
  local cam = V3(64008, 6.5, -1826 - 1.2 * u)
  S._fd637 = (cam - ch).Magnitude
  local q = attrNums("FF637") or {-2.6, -0.6, 4, 40}
  return look(cam, ch + V3(q[1], q[2], q[3])), q[4], 0.0012
end, {need = {"HeroSerp", "Captain"}, focus = function(lt, dur, S) return S._fd637 or 16 end, focusR = 8, far = 0.25, init = function(S) dockInit(S); S._cap0 = nil end})

-- ================= 643-646  the armada sweeps into the harbor =================
local function armInit(S)
  riderInit(S)
  local h = act(S, "HeroSerp_Rider"); if h then pcall(HF.prepareHead, h); pcall(HF.set, h, "grin0") end
  S._arm = {}
  for _, m in ipairs(S.stage:GetChildren()) do
    if m:IsA("Model") and m:FindFirstChild("Body") then
      local sw = m:GetAttribute("swim") or 0
      S._arm[#S._arm + 1] = {m, sw, m:GetAttribute("rise") or 0.7, m:GetAttribute("headYaw") or 0, (m:GetAttribute("Row") or 0) >= 0}
    end
  end
  local l = {}; for _, r in ipairs(S._riders) do l[#l + 1] = r end; prep(l)
  S._boats = {}
  local b = workspace.FF:FindFirstChild("Boats", true)
  if b then for i, m in ipairs(b:GetChildren()) do if m:IsA("Model") then S._boats[#S._boats + 1] = {m, m:GetPivot(), i} end end end
end
local function armTick(S, t, look)
  for _, a in ipairs(S._arm) do
    local m = a[1]
    if a[5] then glide(m, CF(0, 0, -16 * (t - 67.0))) end
    spose(S, m, {swim = a[2] + t * 1.2, rise = a[3] + 0.025 * sin(t * 2 + a[2]), headYaw = a[4] + 9 * sin(t * 0.9 + a[2])})
  end
  riderMix(S, t, look)
  for _, b in ipairs(S._boats or {}) do b[1]:PivotTo(b[2] * CF(0, 0.35 * sin(t * 2.6 + b[3]), 0) * ANG(rad(3) * sin(t * 2.1 + b[3]), 0, rad(4) * sin(t * 1.7 + b[3] * 2))) end
end
mk(643, "ff_clear", function(lt, dur, S, t)
  armTick(S, t)
  local u = sm(-0.4, dur + 0.4, lt)
  return look(V3(64420 - 60 * u, 250, -1080 - 70 * u), V3(64010 - 20 * u, 0, -1360 - 70 * u)), 62, 0.001
end, {need = {"HeroSerp", "Tower1"}, focus = 300, focusR = 300, far = 0, probe = 8, init = armInit})
mk(644, "ff_clear", function(lt, dur, S, t)
  armTick(S, t)
  local u = (lt + 0.5) / (dur + 1)
  local z0 = -1545 - 16 * (t - 67.0)
  local x = lerp(63700, 64300, u)
  return look(V3(x, 44, z0 - 26), V3(x + 46, 42, z0 + 8)), 52, 0.002
end, {need = {"HeroSerp"}, focus = 60, focusR = 50, far = 0.05, init = armInit})
mk(645, "ff_clear", function(lt, dur, S, t)
  armTick(S, t)
  local u = sm(-0.4, dur + 0.4, lt)
  return look(V3(63975 + 10 * u, 150 - 15 * u, -1995 + 10 * u), V3(64010, 0, -1700)), 64, 0.001
end, {need = {"HeroSerp", "Tower1"}, focus = 250, focusR = 250, far = 0, init = armInit})
mk(646, "ff_clear", function(lt, dur, S, t)
  local T2 = act(S, "Tower2")
  armTick(S, t)
  tick(S, S._cr, t, {look = T2 and T2.Head.Position or V3(64000, 90, -1720)})
  local u = sm(-0.4, dur + 0.4, lt)
  return look(V3(63966 + 2 * u, 6.4, -2034), V3(64012, 64 + 6 * u, -1760)), 62, 0.0012
end, {need = {"HeroSerp", "Tower2"}, focus = 14, focusR = 20, far = 0.08,
  init = function(S)
    armInit(S)
    S._cr = crowd(S, town(V3(63990, 5, -2040), 45), {{"gasp", 4}, {"point", 2}, {"idle", 1}}, 72.6, 0.5, "shock")
    local l = {}; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end; prep(l)
  end})

-- ================= 647-650  the war paint =================
local function paintInit(S)
  riderInit(S)
  local h = act(S, "HeroSerp_Rider"); if h then pcall(HF.prepareHead, h); pcall(HF.set, h, "grin0") end
  local l = {}; for _, r in ipairs(S._riders) do l[#l + 1] = r end; prep(l)
end
local PRISE = {CoralP = 0.72, GoldP = 0.7, GreenP = 0.66, HeroSerp = 0.7}
local function paintTick(S, t)
  for i, n in ipairs({"CoralP", "GoldP", "GreenP", "HeroSerp"}) do
    local m = act(S, n)
    if m then
      -- the coral swims in open water (its painted side faced the coast rocks)
      if n == "CoralP" then m:PivotTo((c0(m) + V3(300, 0, 200)) * CF(0, 0, -5 * (t - 73))) else glide(m, CF(0, 0, -5 * (t - 73))) end
      spose(S, m, {swim = (n == "HeroSerp") and (4 + 0.25 * sin(t * 0.6)) or (i + t * 0.8), rise = (PRISE[n] or 0.7) + 0.015 * sin(t * 1.5 + i)})
    end
  end
  riderMix(S, t)
  -- the raft rides the hero's neck like a shield (on the link below the paint, on the painted side)
  local m = act(S, "HeroSerp"); local raft = act(S, "ShieldRaft")
  if m and raft then
    local l = m.Body:FindFirstChild("Link27")
    local up = l.CFrame.LookVector
    local n = l.CFrame:VectorToWorldSpace(V3(0.796, 0.605, 0)); n = (n - up * n:Dot(up)).Unit   -- the painted side of this link, square to the neck
    local pos = l.Position + n * (l.Size.X * 0.5 + 0.35)
    local cf = CFrame.fromMatrix(pos, up:Cross(n).Unit, n, -up)
    S._shieldN, S._shieldUp = n, up
    raft:PivotTo(cf * ANG(0, rad(-90), 0))
    for i = 1, 3 do local r = act(S, "Lash" .. i); if r then local c = pos + up * ((i - 2) * 1.9) - n * 0.2; r.Size = V3(0.35, 0.35, l.Size.X * 1.25 + 2); r.CFrame = CFrame.lookAt(c, c + up:Cross(n).Unit) end end
  end
end
local function onPaint(m, back, side, up) local ps = m.Head.PaintSpot.WorldCFrame; return ps.Position + ps.LookVector * back + ps.RightVector * (side or 0) + ps.UpVector * (up or 0), ps end
mk(647, "ff_clear", function(lt, dur, S, t)
  paintTick(S, t)
  local m = act(S, "CoralP")
  local u = sm(-0.4, dur + 0.4, lt)
  local ps = m.Head.PaintSpot.WorldCFrame
  local n = flat(ps.LookVector)
  local cam = ps.Position + n * 13 + V3(-n.Z, 0, n.X) * 3 + V3(0, lerp(-13, -1, u), 0)
  cam = V3(cam.X, math.max(cam.Y, 7), cam.Z)   -- never under the water
  local tg = ps.Position + V3(0, lerp(-9, 0, u), 0)
  return look(cam, tg), 50, 0.0012
end, {need = {"CoralP"}, focus = 13, focusR = 6, far = 0.3, init = paintInit})
mk(648, "ff_clear", function(lt, dur, S, t)
  paintTick(S, t)
  local g, e = act(S, "GoldP"), act(S, "GreenP")
  local w = sm(75.55, 75.85, t)
  local cg, pg = onPaint(g, 14, lerp(-8, 6, sm(74.7, 75.6, t)), 0)
  local ce, pe = onPaint(e, 14, lerp(-6, 4, sm(75.8, 76.6, t)), 0)
  local cam = cg:Lerp(ce, w)
  local tg = pg.Position:Lerp(pe.Position, w)
  return look(cam, tg, (pg.UpVector:Lerp(pe.UpVector, w) + Vector3.yAxis * 2).Unit), 50, 0.0012 + 0.01 * math.exp(-((t - 75.7) / 0.12) ^ 2)
end, {need = {"GoldP", "GreenP"}, focus = 14, focusR = 6, far = 0.3, init = paintInit})
mk(649, "ff_clear", function(lt, dur, S, t)
  paintTick(S, t)
  local m = act(S, "HeroSerp"); local raft = act(S, "ShieldRaft")
  local u = sm(-0.4, dur + 0.4, lt)
  local c = raft and raft:GetPivot().Position or m.Head.Position
  local n, up = S._shieldN or V3(1, 0, 0), S._shieldUp or V3(0, 1, 0)
  local cam = c + n * lerp(24, 13, u) + up:Cross(n).Unit * 3 - up * 2
  return look(cam, c + up * 1.5, (up + Vector3.yAxis).Unit), 48, 0.0012
end, {need = {"HeroSerp", "ShieldRaft"}, focus = function(lt, dur) return lerp(24, 12, sm(-0.4, dur + 0.4, lt)) end, focusR = 6, far = 0.3, init = paintInit})
mk(650, "ff_clear", function(lt, dur, S, t)
  paintTick(S, t)
  local m = act(S, "HeroSerp")
  local u = sm(-0.4, dur + 0.4, lt)
  local cam, ps = onPaint(m, lerp(15, 13, u), 1.2, -3.5)
  return look(cam + V3(0, -1.5, 0), ps.Position, (ps.UpVector + Vector3.yAxis * 2).Unit), 52, 0.0012
end, {need = {"HeroSerp"}, focus = 14, focusR = 6, far = 0.3, init = paintInit})

-- ================= 651  Turns out, the fish liked us.  (a serpent nudges the captain off the dock: splash, seaweed, grins) =================
mk(651, "ff_clear", function(lt, dur, S, t)
  local m = act(S, "NudgeSerp")
  local push = sm(79.4, 79.8, t)
  glide(m, CF(0, -6 * (1 - push), 3 * (1 - push)))
  spose(S, m, {swim = t * 0.8, headPitch = 6 + 10 * push, rise = 0.45 + 0.01 * sin(t * 2)})
  if t > 79.42 and not S._ns then S._ns = true; svSplash(S, m, 0.8) end
  for i, n in ipairs({"GrinSerp", "GrinSerp2"}) do local g = act(S, n); if g then spose(S, g, {swim = i + t * 0.9, headYaw = 10 * sin(t * 0.8 + i)}) end end
  local E = mark(S, "entry")
  local cap = act(S, "Captain")
  local tf, te, tu = 79.78, 80.22, 80.62
  if cap then
    S._cap0 = S._cap0 or cap:GetPivot()
    local x = clamp((t - tf) / (te - tf), 0, 1)
    if t < tf then
      cap:PivotTo(S._cap0); M.idle(cap, t, 0.2); M.over(cap, {rs = {1.3 + 0.4 * sin(t * 8), 0, 0.3}, re = {0.6, 0, 0}, neck = {0.1, 0, 0}})
    elseif t < te + 0.02 then
      local p = S._cap0.Position:Lerp(E + V3(0, 1, 0), x) + V3(0, 3 * sin(x * math.pi), 0)
      cap:PivotTo(CF(p) * (S._cap0 - S._cap0.Position) * ANG(-2.2 * x, 0, 0.4 * x)); M.idle(cap, t, 0.2); M.over(cap, CA_TUMBLE)
    else
      local y = (t < tu) and -9 or lerp(-3.2, -1.7, sm(tu, tu + 0.35, t)) + 0.15 * sin(t * 9)
      cap:PivotTo(CF(E + V3(0, y, 0)) * ANG(0, rad(110), 0)); M.idle(cap, t, 0.2); M.over(cap, {rs = {2.6 + 0.5 * sin(t * 11), 0, 0.6}, ls = {2.4 + 0.5 * sin(t * 11 + 2), 0, -0.6}, neck = {0.3, 0, 0}})
      if t > tu and not S._sw then S._sw = true; pcall(S.face, cap, "shock") end
    end
    -- seaweed draped on his head once he pops up
    local sw = act(S, "Seaweed")
    if sw then
      local on = t > tu
      for i, p in ipairs(sw:GetChildren()) do
        if on then local a = (i - 4) * 0.33; p.CFrame = cap.Head.CFrame * CF(sin(a) * 0.55, 0.45 - p.Size.Y * 0.3, cos(a) * 0.45) * ANG(0.25 * cos(a), 0, -0.35 * sin(a) + 0.1 * sin(t * 6 + i)) * CF(0, -p.Size.Y * 0.3, 0)
        else p.CFrame = CF(0, -300, 0) end
      end
    end
  end
  splashAt(S, "CapSplash", t, te, 26)
  riderMix(S, t)
  for _, r in ipairs(S._riders or {}) do if t > 80.3 then M.gesture(r, t, "laugh", 80.3, {loop = true, seed = 1}) end end
  if t > 80.3 and not S._lf then S._lf = true; for _, r in ipairs(S._riders or {}) do pcall(S.face, r, "laugh") end end
  tick(S, S._cr, t)
  local u = sm(-0.4, dur + 0.4, lt)
  return look(V3(63962 + 1.5 * u, 9, -1826 - 1 * u), V3(63987, 5.5 - 1.2 * sm(80.1, 80.8, t), -1853)), 56, 0.0012 + 0.004 * math.exp(-((t - te - 0.05) / 0.14) ^ 2)
end, {need = {"NudgeSerp", "Captain", "Seaweed"}, focus = 34, focusR = 20, far = 0.12,
  init = function(S)
    S._cap0 = nil; S._ns = nil
    local cs = S.stage:FindFirstChild("CapSplash"); local mi = cs and cs:FindFirstChild("Mist"); if mi then mi:Destroy() end   -- the mist puff hid him popping up
    riderInit(S)
    hideNear("Town", {V3(63991.5, 0, -1856), V3(63996, 0, -1856)}, 5)
    local pier = workspace.FF:FindFirstChild("Pier", true)
    if pier then for _, p in ipairs(pier:GetChildren()) do
      if p:IsA("BasePart") and (p.Name == "LampPost" or p.Name == "LampArm" or p.Name == "Lamp") and p.Position.Z < -1840 then _G.FF_HID[p] = p.CFrame; p:SetAttribute("OrigSize", p.Size); p.CFrame = p.CFrame + V3(0, -400, 0) end
    end end
    S._cr = crowd(S, town(V3(64000, 5, -1890), 70), {{"laugh", 4}, {"point", 2}, {"idle", 1}}, 80.25, 0.4)
    local l = {act(S, "Captain")}; for _, r in ipairs(S._riders) do l[#l + 1] = r end; for _, c in ipairs(S._cr) do l[#l + 1] = c.m end; prep(l)
    pcall(S.face, act(S, "Captain"), "smug")
    for _, r in ipairs(S._riders) do pcall(S.face, r, "smile") end
  end})

-- ================= 652  Then the sea behind us rose again.  (over the hero's shoulder: every head turns to the horizon; the ocean bulges) =================
mk(652, "ff_storm", function(lt, dur, S, t)
  S._ffOver = lerpPre(K.PRE.ff_clear, STORMC, sm(81.3, 82.9, t))   -- the light goes storm-green
  local col = colTick(S, t)
  sinkCol(S, col)
  domeTick(S, t)
  local turn = sm(81.5, 82.7, t)
  for i, m in ipairs(S._fg) do spose(S, m, {headYaw = lerp(m:GetAttribute("yaw0") or 0, yawTo(m, mark(S, "head")), turn), headPitch = 8 * turn}) end
  local hero = act(S, "HeroSerp")
  spose(S, hero, {headYaw = lerp(-30, yawTo(hero, mark(S, "head")), turn)})
  local rd = S.stage:FindFirstChild(hero:GetAttribute("Rider") or "")
  if rd then M.lookAt(rd, mark(S, "head") + V3(0, 150, 0), 0.6 * turn) end
  -- over his shoulder toward the dome, framed in world space so he is in frame from the first frame
  local u = sm(-0.4, dur + 0.4, lt)
  local H = mark(S, "head")
  local P = rd and rd:GetPivot().Position or hero.Head.Position
  local d = flat(H - P); local sd = V3(-d.Z, 0, d.X)
  local q = attrNums("FF652") or {17, 2.5, 4.5, 80, 16, 50}
  local cam = P - d * (q[1] - 1.5 * u) + sd * q[2] + V3(0, q[3], 0)
  return look(cam, P + d * q[4] + V3(0, q[5], 0)), q[6], 0.0012
end, {need = {"Colossal", "HeroSerp", "DomeSpray1"}, focus = 12, focusR = 8, far = 0.12, over = COLOVER,
  init = function(S)
    colInit(S)
    local rng = Random.new(652)
    for _, m in ipairs(S._fg) do m:SetAttribute("yaw0", rng:NextNumber(-40, 40)) end
    -- two of the army in front of him, in frame, so their heads are seen turning to the dome
    local hero = act(S, "HeroSerp"); local H = mark(S, "head")
    local P = hero.Head.Position; local d = flat(H - P); local sd = V3(-d.Z, 0, d.X)
    for name, off in pairs({Army5 = {190, -28}, Army6 = {265, 38}}) do
      local m = act(S, name)
      if m then local hp = m.Head.Position; local tg = P + d * off[1] + sd * off[2]; m:PivotTo(m:GetPivot() + V3(tg.X - hp.X, 0, tg.Z - hp.Z)); spose(S, m, {}) end
    end
    local h = act(S, "HeroSerp_Rider"); if h then pcall(HF.prepareHead, h); pcall(HF.set, h, "determined") end
  end})

return L
