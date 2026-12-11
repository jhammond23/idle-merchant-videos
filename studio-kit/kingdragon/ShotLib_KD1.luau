-- ReplicatedStorage.ShotLib_KD1 (Claude, 12-10): shots 401-421 (script lines 1-21) of "THE KING SOLD MY DRAGON (FOR FIREWOOD)". Keys 401-441 = lines 1-41.
-- Times come from KDCommon.LS (the real voice, 103.75 s). Every fn runs on LOCAL seconds (lt = -0.5 .. dur+0.5), so a retime = editing K.LS only.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("KDCommon"):Clone())
local X = require(RS:WaitForChild("KDX"):Clone())
local S0 = require(RS:WaitForChild("ShotCore")); K.regLights(S0); K.patchLips()
local M = require(RS:WaitForChild("Motion"))
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp, pi = math.rad, math.sin, math.cos, math.clamp, math.pi
local sm, lerp, eout = K.sm, K.lerp, K.eout
local P = K.P
local mk = function(n, light, fn, o) return K.mk(L, n, light, fn, o) end
local function act(S, n) return S.stage:FindFirstChild(n, true) end
local function idle(m, t, seed) if m then M.idle(m, t, seed or 0) end end

-- ===== 404  Other kids got jobs at the bakery.  (bright wide, eye level, whip-pan in) =====
mk(404, "kd_day", function(lt, dur, S)
  local O = P.bake
  for i, n in ipairs({"TownKidFinn", "TownKidPip", "TownKidNell", "TownKidBea", "Baker"}) do
    local m = act(S, n)
    if m then
      idle(m, lt, i * 0.7)
      local b = sin(lt * 5 + i) * 0.12
      local up = (n == "Baker") and 150 or 168
      K.over(m, {rs = {rad(up + 8 * b), 0, rad(-6)}, ls = {rad(up - 8 * b), 0, rad(6)}, re = {rad(6), 0, 0}, le = {rad(6), 0, 0}, neck = {rad(-6), 0, 0}})
      K.face(m, (i % 2 == 0) and "laugh" or "smile")
    end
  end
  -- whip-pan in from the empty street (first 0.45 s), then a slow push
  local w = 1 - eout((lt + 0.1) / 0.42)                    -- 1 -> 0
  local u = clamp(lt / dur, -0.2, 1.2)
  local pos = O + V3(0.6, 3.6, 13.0 - 3.2 * u)
  local tgt = O + V3(0, 4.6, -5)
  return K.cam(pos, tgt, rad(62) * w, 0, rad(2) * w), 54, 0.002 + 0.02 * w
end, {far = 0.1, focus = 18, focusR = 40})

-- ===== 409  The sun. The sea. The sky.  (three ~0.8 s places; each starts on its chalk drawing, then flashes into the real thing) =====
mk(409, "kd_day", function(lt, dur, S)
  local seg = 0.79
  local i = clamp(math.floor(lt / seg), 0, 2)
  local u = lt - i * seg                                    -- local time inside the sub shot (lt<0 -> sub 0, lt>dur -> sub 2 held)
  if lt < 0 then u = lt elseif lt >= 3 * seg then u = lt - 2 * seg end
  local chalk = u < 0.30
  local flash = math.exp(-((u - 0.30) / 0.05) ^ 2)
  S.flashLevel = clamp(flash * 0.9, 0, 1)
  local kinds = {"sun", "sea", "sky"}
  local drawCenter = {P.field + V3(0, 14, 400), P.field + V3(0, 14, 440), P.field + V3(0, 14, 480)}
  if chalk then
    K.lightOnce(S, "kd_day")
    local c = drawCenter[i + 1]
    local d = 30 - 14 * (u + 0.5) / 0.8
    return K.cam(c + V3(0, 0, -d), c + V3(0, 0, 0)), 62, 0.002
  end
  local v = u - 0.30
  if i == 0 then   -- sun low over the wheat, slow push through the stalks
    K.lightOnce(S, "kd_sunfield")
    local O = P.field
    return K.cam(O + V3(4 + 6 * v, 7.0, -2), O + V3(400, 28 + 10 * v, 6)), 78, 0.003
  elseif i == 1 then   -- waves hitting the cliff
    K.lightOnce(S, "kd_cliff")
    local O = P.cliff
    local per = math.floor(v / 0.16); if per >= 0 and S._sp ~= per then S._sp = per; for i = 1, 5 do S.emit("SprayPoint" .. i, 16) end end
    return K.cam(O + V3(30 - 3 * v, -9.2 + 0.6 * v, -43), O + V3(10, -9.5, -23)), 72, 0.004
  else   -- sky full of clouds
    K.lightOnce(S, "kd_cliff")
    local O = X.O.sky
    return K.cam(O + V3(0, 14 + 6 * v, 0), O + V3(700, 70 + 30 * v, 380)), 78, 0.003
  end
end, {init = function(S) X.clear(); X.cloudSea(X.O.sky, X.O.sky.Y, 170) end, far = 0.05, focus = 40, focusR = 200})

-- ===== 414  Then the king found something cheaper to heat the castle.  (throne room, low angle on the smug king, push in) =====
local function throneKing(S, lt, face)
  local king, mer = act(S, "King"), act(S, "Merchant")
  if king then idle(king, lt, 0.3); K.sit(king, {rs = {rad(10), 0, rad(-4)}, ls = {rad(10), 0, rad(4)}, neck = {rad(6), 0, 0}}); K.face(king, face or "smug") end
  if mer then idle(mer, lt, 1.1); K.over(mer, {rs = {rad(35), 0, rad(8)}, re = {rad(40), 0, 0}, neck = {rad(-3), rad(-14), 0}}); K.face(mer, "smile") end
  return king, mer
end
mk(414, "kd_throne", function(lt, dur, S)
  local O = P.throne
  throneKing(S, lt, "smug")
  local u = clamp(lt / dur, -0.2, 1.2)
  local pos = O + V3(3.2 - 0.8 * u, 2.2 + 0.2 * u, -1.6 - 1.2 * u)
  local p = sm(0.12, 0.78, u)                          -- start on the merchant and the mountain of firewood, pan to the smug king
  local tgt = O + V3(lerp(-6.8, 0.1, p), lerp(4.4, 5.9, p), lerp(-10.0, -17.8, p))
  return K.cam(pos, tgt), 74, 0.002
end, {far = 0.1, focus = 15, focusR = 20})

-- ===== 415  Firewood.  (smash cut: the king holds up one log like a trophy, sparkle ding) =====
mk(415, "kd_throne", function(lt, dur, S)
  local O = P.throne
  local king, mer = throneKing(S, lt, "laugh")
  local up = sm(-0.15, 0.2, lt)
  if king then K.over(king, {rs = {rad(60 + 110 * up), 0, rad(-8)}, re = {rad(20 - 10 * up), 0, 0}, neck = {rad(-8), 0, 0}}) end
  if lt >= 0.12 and not S._spk then S._spk = true; S.emit("LogSpark", 36) end
  local u = clamp(lt / dur, -0.3, 1.3)
  local pos = O + V3(0.2, 5.0 - 0.1 * u, -9.4 - 0.7 * u)
  return K.cam(pos, O + V3(0, 7.9, -18.5)), 66, K.shk(lt, dur, 0.002, 0.03, 0.12, 0.12)
end, {far = 0.1, focus = 9, focusR = 12})

return L
