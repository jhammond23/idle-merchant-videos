-- ReplicatedStorage.CLShot (Claude, 12-14): shared shot helpers for the ShotLib_CL* parts of "I DREW LEGS ON THE CASTLE".
-- update(t) runs on story time; fn(lt, dur, S, tt) gets LOCAL seconds (lt) and the (possibly slowed) story time tt.
-- Persistent client-side state (drawings, water, the castle's pose cache) lives in workspace.CLClient and _G.CLW. Works in Edit for stills.
local H = {}
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local K = require(RS:WaitForChild("CLCommon"):Clone())
local CA = require(RS:WaitForChild("CLCast"):Clone())
local X = require(RS:WaitForChild("CLFX"):Clone())
local okW, W = pcall(function() return require(RS:WaitForChild("CLWorld"):Clone()) end)
local okSC, SC = pcall(require, RS:WaitForChild("ShotCore")); if okSC then K.regLights(SC) end
local okLF, LF = pcall(function() return require(RS:FindFirstChild("CLLife"):Clone()) end)
H.K, H.CA, H.X, H.W, H.SC, H.LF = K, CA, X, okW and W or nil, SC, okLF and LF or nil
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local C = Color3.fromRGB
local rad, sin, cos, clamp, pi, abs = math.rad, math.sin, math.cos, math.clamp, math.pi, math.abs
local O = K.O.town
H.O = O
local T = K.T
local function sm(a, b, t) local x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x) end
local function lerp(a, b, x) return a + (b - a) * x end
local function look(a, b) return CFrame.lookAt(a, b) end
H.sm, H.lerp, H.look = sm, lerp, look
local function running() return RunS:IsRunning() end
H.running = running
_G.CLW = _G.CLW or {}
local WS = _G.CLW
H.WS = WS
local P = CA.POSES
H.P = P

-- ===== posing (principals breathe on their own phase; joint specs {rx, ry, rz [, tx, ty, tz]} or CFrames) =====
local JN = CA.J
local MOT = setmetatable({}, {__mode = "k"})
local function motors(m)
  local t = MOT[m]; if t then return t end
  t = {}
  for _, d in ipairs(m:GetDescendants()) do if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then t[d.Name] = d end end
  MOT[m] = t; return t
end
function H.pose(m, spec, o)
  if not m then return end
  if running() and LF then
    local cfs = LF.spec(spec or {})
    cfs = LF.mul(cfs, LF.breath(_G.CLT or 0, #m.Name * 1.31 + (o and o.seed or 0), (o and o.breath) or 0.8))
    LF.apply(m, cfs)
  else
    CA.pose(m, spec or {})
  end
end
function H.mix(a, b, x)
  local out = {}; local keys = {}
  for k in pairs(a or {}) do keys[k] = true end; for k in pairs(b or {}) do keys[k] = true end
  for k in pairs(keys) do
    local va, vb = (a and a[k]) or {0, 0, 0}, (b and b[k]) or {0, 0, 0}
    out[k] = {lerp(va[1] or 0, vb[1] or 0, x), lerp(va[2] or 0, vb[2] or 0, x), lerp(va[3] or 0, vb[3] or 0, x), lerp(va[4] or 0, vb[4] or 0, x), lerp(va[5] or 0, vb[5] or 0, x), lerp(va[6] or 0, vb[6] or 0, x)}
  end
  return out
end
function H.add(a, b)
  local out = {}
  for k, v in pairs(a or {}) do out[k] = {v[1] or 0, v[2] or 0, v[3] or 0, v[4] or 0, v[5] or 0, v[6] or 0} end
  for k, v in pairs(b or {}) do local o = out[k] or {0, 0, 0, 0, 0, 0}; out[k] = {o[1] + (v[1] or 0), o[2] + (v[2] or 0), o[3] + (v[3] or 0), (o[4] or 0) + (v[4] or 0), (o[5] or 0) + (v[5] or 0), (o[6] or 0) + (v[6] or 0)} end
  return out
end
-- a baked R15 clip (CLAnims: walk, run, idle, cheer, point, laugh, wave) at time tm, plus an optional spec on top
function H.clip(m, name, tm, extra, o)
  if not (m and LF) then return end
  local cfs = LF.sample(name, tm)
  if extra then cfs = LF.mul(cfs, LF.spec(extra)) end
  if running() then LF.apply(m, cfs) else
    local spec = {}; for jn, cf in pairs(cfs) do spec[jn] = cf end; CA.pose(m, spec)
  end
end
-- running / walking on the ground: phase from distance so feet never slide (D = studs per cycle at full stride)
function H.runAt(m, dist, name, extra, D)
  local L = LF and LF.len(name or "run") or 1
  H.clip(m, name or "run", (dist / (D or 9.5)) * L, extra)
end

-- ===== faces =====
local HEROPRE = {grin = {lid = 0.1, smirk = 1, j = 0.26}, grinTalk = {lid = 0.14, smirk = 0.7}, calm = {lid = 0.2, smirk = 0.55}, shock = {lid = 0, smirk = 0, j = 0.45, lift = 1},
  scared = {lid = 0.02, smirk = 0, j = 0.25, lift = 0.8, furrow = 0.4}, joy = {lid = 0.12, smirk = 1, j = 0.42}, focus = {lid = 0.3, smirk = 0.2, furrow = 0.5}, whistle = {lid = 0.2, smirk = 0, j = 0.15}}
-- the hero's live face (o.talk = "Hero" for the stick-it lip sync)
function H.heroFace(m, name, o)
  if not (m and LF) then return end
  o = o or {}
  local pr = HEROPRE[name or "grin"] or HEROPRE.grin
  LF.heroFace(m, {t = _G.CLT or 0, ta = _G.CLT or 0, talk = o.talk, lid = o.lid or pr.lid, smirk = o.smirk or pr.smirk, j = o.j or pr.j, lift = pr.lift, furrow = pr.furrow, look = o.look, seed = 3.1, gain = 1.1, mk = o.mk or 1.7})
end
-- everyone else: drawn live faces with expression presets (smile, neutral, laugh, shock, open, grin, sad, angry, proud, happy, surprised, scared)
function H.castFace(m, expr, o)
  if not (m and LF) then return end
  o = o or {}
  local f = LF.FACEMAP[expr] or expr
  LF.castFace(m, {t = _G.CLT or 0, ta = _G.CLT or 0, expr = f, expr2 = o.expr2, x = o.x, talk = o.talk, gain = o.gain or 1, mk = o.mk or 1.6, blink = o.blink})
end
function H.talk(m, who, expr, o)
  o = o or {}
  if m:GetAttribute("IsHero") then return H.heroFace(m, "grinTalk", {talk = who}) end
  return H.castFace(m, expr or "angry", {talk = who, expr2 = o.expr2 or "shout", x = 1, gain = o.gain or 1.0, mk = 1.7})
end

-- ===== stage helpers =====
function H.act(S, n) return S.stage and S.stage:FindFirstChild(n) end
function H.place(m, pos, faceTo, tilt) if m then CA.place(m, pos, faceTo, tilt) end end
function H.hide(model, on)
  if not model then return end
  for _, d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = on and 1 or 0 end end
end
-- park everyone on the stage except `keep` (far below the town)
function H.park(S, keep)
  local k = {}; for _, n in ipairs(keep or {}) do k[n] = true end
  if not S.stage then return end
  for i, m in ipairs(S.stage:GetChildren()) do
    if m:IsA("Model") and not k[m.Name] then m:PivotTo(CF(O + V3(i * 8, -400, 0))) end
  end
end
-- numbered knobs from workspace attribute CLK ("a b c ..."), for tuning a shot without a new kit
function H.knob(i, d)
  local a = workspace:GetAttribute("CLK"); if not a or a == "" then return d end
  local q = {}; for w in a:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end
  return q[i] or d
end
-- a client-side object that survives re-requires (built once per session)
function H.ensure(name, build)
  local f = X.folder():FindFirstChild(name)
  if f and WS[name] then return WS[name] end
  if f then f:Destroy() end
  f = X.sub(name)
  WS[name] = build(f)
  return WS[name]
end

-- ===== the town crowd (persistent in workspace.CL.Crowd*, built in Edit by CLStage.buildCrowd) =====
function H.crowd(group, t, mode, o)
  o = o or {}
  local F = K.root():FindFirstChild("Crowd_" .. group); if not F then return end
  for i, m in ipairs(F:GetChildren()) do
    if m:IsA("Model") then
      local base = m:GetAttribute("Base"); local lk = o.at or m:GetAttribute("Look")
      if base then local j = o.jit or 0; CA.place(m, base + ((j > 0) and V3(sin(t * 37 + i * 1.3) * j, 0, cos(t * 29 + i * 0.7) * j) or V3()), lk) end
      if LF and running() then
        local react = LF.person(m, i, t, mode or "idle", {start = o.start, lookAt = o.lookAt})
        if o.faces ~= false then H.castFace(m, (react > 0.4 and o.fc) or ((i % 2 == 0) and "smile" or "neutral")) end
      else
        CA.pose(m, P[o.pose or "gasp"] or {})
      end
    end
  end
end
function H.crowdHide(group, on) local F = K.root():FindFirstChild("Crowd_" .. group); if F then H.hide(F, on) end end

-- ===== the castle (model builder's WalkingCastle, persistent in workspace.CL.Castle) =====
local WC
function H.wc()
  if WC then return WC end
  local m = RS:FindFirstChild("WalkingCastle"); if not m then return nil end
  local ok, r = pcall(require, m); if ok then WC = r end
  return WC
end
function H.castle() return K.root():FindFirstChild("Castle") end
-- p = WalkingCastle controls; at = CFrame of the castle's root (ground centre, facing local -Z = its face)
function H.castlePose(at, p)
  local m = H.castle(); local wc = H.wc(); if not (m and wc) then return nil end
  if at then m:PivotTo(at) end
  if p and p.awake == nil then p.awake = ((p.stand or 0) > 0 or (p.draw or 0) >= 0.6) and 1 or 0 end
  if p and p.awake == 0 and p.eyes == nil then p.eyes = 0 end
  pcall(wc.pose, m, p)
  return m
end
-- the castle's home on the plateau, facing south (its face toward the town)
H.HOME = CF(K.O.plat) * ANG(0, pi, 0)

-- ===== drawings (client-side) =====
function H.drawing(key, kind, cf, scale, o)
  local d = WS["D_" .. key]
  if d and d.m and d.m.Parent then return d end
  d = X.drawing(X.sub("Drawings"), kind, cf, scale, o)
  WS["D_" .. key] = d
  return d
end
function H.clearDrawings() X.clear("Drawings"); for k in pairs(WS) do if type(k) == "string" and k:sub(1, 2) == "D_" then WS[k] = nil end end end

-- ===== camera helpers =====
-- orbit a point: radius r, height h, angle a (deg, 0 = from +Z)
function H.orbit(c, r, h, a) local rr = rad(a); return c + V3(sin(rr) * r, h, cos(rr) * r) end
-- vertical FOV for a dolly zoom that keeps a subject of height hgt at the same frame size at distance d
function H.dollyV(hgt, d, frac) return math.deg(2 * math.atan(hgt / (2 * d * (frac or 0.5)))) end

-- ===== shot factory =====
local PAD = 0.15
H.SLOWMO = {}       -- [n] = {k = speed, at = the story time that stays put} (filled by the libs)
function H.mk(L, n, light, fn, o)
  o = o or {}
  local t0, t1 = K.LS[n - 1100], K.LS[n - 1099]
  local PD = o.pad or ((n == 1101) and 0 or PAD)
  L[n] = {t0 = t0 - PD, t1 = t1 + PD, light = light, settle = o.settle or 2, need = o.need, quick = o.quick, far = o.far or 0.1, focusR = o.focusR or 90,
    focus = function(t, S) local d = o.focus; if type(d) == "function" then return d(t - t0, t1 - t0, S) end; return d or 60 end,
    init = function(S)
      pcall(function() workspace.Terrain.Decoration = false end)
      X.clear("Shot")
      pcall(function() local cm = H.castle(); local wc = H.wc(); local fx = cm and cm:FindFirstChild("FX"); if fx then fx:ClearAllChildren() end; if wc and wc.getRig and cm then local r = wc.getRig(cm); if r then r.fxObjs = {} end end end)
      for _, g in ipairs({"Square", "Moat", "Main", "Ours"}) do H.crowdHide(g, false) end
      local OF = K.root():FindFirstChild("Crowd_Ours")           -- 1154 borrows our street's townsfolk: send them home
      if OF and n ~= 1154 then for _, m in ipairs(OF:GetChildren()) do local b = m:IsA("Model") and m:GetAttribute("Base"); if b then CA.place(m, b, m:GetAttribute("Look")) end end end
      for k in pairs(S) do if type(k) == "string" and k:sub(1, 1) == "_" then S[k] = nil end end
      K.light(light, o.over)
      if o.init then o.init(S, t1 - t0, t0) end
    end,
    update = function(t, k, S)
      K.light(light, o.over)
      local tt = t
      local sl = o.slow or H.SLOWMO[n]
      if sl and workspace:GetAttribute("CLNOSLOW") ~= true then local at = sl.at or (t0 + t1) / 2; tt = at + (t - at) * sl.k; S._slowK = sl.k end
      _G.CLT = tt
      local SLOWv = running() and (workspace:GetAttribute("Slow") or 6) or 1
      _G.CLTS = (S._slowK or 1) / SLOWv
      S._tsn = (S._tsn or 0) + 1
      if S._tsn % 15 == 1 then for _, d in ipairs(X.folder():GetDescendants()) do if d:IsA("ParticleEmitter") and not d:GetAttribute("OwnTS") then d.TimeScale = _G.CLTS end end end
      local a, b, c = fn(t - t0, t1 - t0, S, tt)
      local ca = workspace:GetAttribute("CLCAM")
      if ca and ca ~= "" then local q = {}; for w in ca:gmatch("[%-%d%.]+") do q[#q + 1] = tonumber(w) end; a, b, c = look(O + V3(q[1], q[2], q[3]), O + V3(q[4], q[5], q[6])), q[7] or 60, 0.001 end
      return a, b, c
    end}
  return L[n]
end
return H
