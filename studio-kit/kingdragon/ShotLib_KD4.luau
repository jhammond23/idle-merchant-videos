-- ReplicatedStorage.ShotLib_KD4 (Claude, 12-10): Ember shots, part 2 (harbor family 417, 420-438). Client-built sets via KDX.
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
local OH = X.O.hb

-- ===== 417  ship with a cage as big as a church sails into the harbor (extreme low angle from the dock, slow tilt up) =====
mk(417, "kd_harbor_sunrise", function(lt, dur, S)
  local h = X.h
  local u = clamp((lt + 0.5) / (dur + 1.0), 0, 1)
  if h.ship then h.ship.Model:PivotTo(h.shipBase * CF(0, 0, 70 * (1 - eout(u)))) end
  local pos = OH + V3(-62, 4.0, -38)
  local tgt = OH + V3(0, lerp(12, 62, sm(0, 1, u)), 22)
  return K.cam(pos, tgt), 62, 0.002
end, {init = function(S) X.clear(); local o = X.harbor({noEmber = true}); X.h.shipBase = o.ship.Model:GetPivot() end, far = 0.05, focus = 80, focusR = 80})
return L
