-- ReplicatedStorage.ShotLib_KD2 (Claude, 12-10): shots 422-441 (script lines 22-41) of "THE KING SOLD MY DRAGON (FOR FIREWOOD)". See ShotLib_KD1 for the conventions.
local L = {}
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("KDCommon"):Clone())
local S0 = require(RS:WaitForChild("ShotCore")); K.regLights(S0); K.patchLips()
local M = require(RS:WaitForChild("Motion"))
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, clamp, pi, floor = math.rad, math.sin, math.cos, math.clamp, math.pi, math.floor
local sm, lerp, eout = K.sm, K.lerp, K.eout
local P = K.P
local mk = function(n, light, fn, o) return K.mk(L, n, light, fn, o) end
local function act(S, n) return S.stage:FindFirstChild(n, true) end
local function idle(m, t, seed) if m then M.idle(m, t, seed or 0) end end

-- ===== 439  That winter, the king's castle was the coldest house in town.  (wide symmetrical, snow in the throne room, icicles, steaming breath, windows glowing warm) =====
mk(439, "kd_frozen", function(lt, dur, S, t)
  local O = P.frozen
  local king = act(S, "King")
  if king then
    idle(king, lt, 0.2)
    K.sit(king, {ls = {rad(55), 0, rad(-30)}, rs = {rad(55), 0, rad(30)}, le = {rad(80), 0, 0}, re = {rad(80), 0, 0}, neck = {rad(16), 0, rad(sin(lt * 40) * 2.5)}})
    K.face(king, "shock")
    local base = S._kBase; if not base then base = king:GetPivot(); S._kBase = base end
    king:PivotTo(base * CF(sin(lt * 52) * 0.035, 0, 0))
    local per = floor(lt / 0.8); if per >= 0 and S._br ~= per then S._br = per; S.emit("Breath", 7) end
  end
  local u = clamp(lt / dur, -0.2, 1.2)
  local pos = O + V3(0, 7.0, -5.6 - 0.6 * u)
  return K.cam(pos, O + V3(0, 7.05, -18.5)), 24, 0.0015
end, {far = 0.05, focus = 40, focusR = 80})

return L
