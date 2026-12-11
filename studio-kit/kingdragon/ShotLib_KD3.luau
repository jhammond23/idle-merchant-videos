-- ReplicatedStorage.ShotLib_KD3 (Claude, 12-10): Ember shots, part 1 (401-420). Client-built sets via KDX.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("KDCommon"):Clone())
local X = require(RS:WaitForChild("KDX"):Clone())
local S0 = require(RS:WaitForChild("ShotCore")); K.regLights(S0); K.patchLips()
local M = require(RS:WaitForChild("Motion"))
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp, pi = math.rad, math.sin, math.cos, math.clamp, math.pi
local sm, lerp, eout = K.sm, K.lerp, K.eout
local mk = function(n, light, fn, o) return K.mk(L, n, light, fn, o) end
local function act(S, n) return S.stage:FindFirstChild(n, true) end

-- ===== 401  FRAME 0: castle cutaway, crane down from the towers into the glow =====
mk(401, "kd_day", function(lt, dur, S)
  local E, C = X.h.ember, X.h.castle
  if E then E:seek(0.65 + math.max(lt, 0) * 0.5) end
  if C then C:seek(1.35 + math.max(lt, 0)) end
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  local O = X.O.cut
  local pos = O + V3(-6 + 6 * u, lerp(86, 44, u), -215 + 12 * u)
  local tgt = O + V3(0, lerp(66, 30, u), 0)
  return K.cam(pos, tgt), 62, 0.002
end, {init = function(S) X.clear(); X.cutaway() end, far = 0.05, focus = 215, focusR = 120, settle = 0.5})
return L
