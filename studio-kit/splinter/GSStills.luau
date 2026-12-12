-- ReplicatedStorage.GSStills (Claude, 12-12): Gate 1 stills in Edit = a shot's stage + its camera at local fraction k.
-- ST.run(n, k) builds GSStage.SHOTS[n], runs the ShotLib_GS init + update at story time, sets light + the portrait camera.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("GSCommon"):Clone())
local ST = {}
function ST.run(n, k, over)
  local G = require(SS:WaitForChild("GSStage"):Clone())
  local L = require(RS:WaitForChild("ShotLib_GS"):Clone())
  G.clear()
  G.SHOTS[n]()
  local shot = L[n]
  local S = {stage = workspace.Stage}
  shot.init(S)
  local a, b = shot.t0 + 0.5, shot.t1 - 0.5
  local t = a + (k or 0.5) * (b - a)
  local cf, V
  for i = 1, 3 do cf, V = shot.update(t, k or 0.5, S) end
  if over then cf = over.cf or cf; V = over.V or V end
  K.setCam(cf, V)
  _G.GSLAST = {cf = cf, V = V, light = shot.light, n = n}
  return string.format("still %d k=%.2f cam (%.0f,%.0f,%.0f) V=%d", n, k or 0.5, cf.X - 40000, cf.Y, cf.Z, V)
end
-- re-apply the last still's camera + light (after a screen_capture moved things)
function ST.aim() local r = _G.GSLAST; if r then K.light(r.light); K.setCam(r.cf, r.V) end; return "aim" end
return ST
