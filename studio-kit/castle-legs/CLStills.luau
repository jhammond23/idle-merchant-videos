-- ReplicatedStorage.CLStills (Claude, 12-14): Gate stills in Edit = a shot's stage + its camera at local fraction k.
-- ST.run(n, k, o) builds CLStage.SHOTS[n], runs the ShotLib_CL* init + update at story time, sets light, depth of field and the portrait camera.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local K = require(RS:WaitForChild("CLCommon"):Clone())
local ST = {}
local function lib()
  local LIB = {}
  for _, m in ipairs(RS:GetChildren()) do
    if m:IsA("ModuleScript") and m.Name:match("^ShotLib_CL") then
      local ok, part = pcall(require, m:Clone())
      if ok and type(part) == "table" then for k, v in pairs(part) do LIB[k] = v end else warn("LIB ERR " .. m.Name .. " " .. tostring(part)) end
    end
  end
  return LIB
end
ST.lib = lib
function ST.run(n, k, o)
  o = o or {}
  local G = require(SS:WaitForChild("CLStage"):Clone())
  local LIB = lib()
  if not o.keep then G.clear(); if G.SHOTS[n] then G.SHOTS[n]() end end
  local shot = LIB[n]; if not shot then return "noshot " .. n end
  local S = {stage = workspace.Stage}
  shot.init(S)
  local a, b = shot.t0 + 0.15, shot.t1 - 0.15
  if n == 1101 then a = shot.t0 end
  local t = o.t or (a + (k or 0.5) * (b - a))
  local cf, V
  for i = 1, 3 do cf, V = shot.update(t, k or 0.5, S) end
  if o.cf then cf = o.cf end; if o.V then V = o.V end
  K.setCam(cf, V)
  local cf2, V2 = shot.update(t, k or 0.5, S); if not o.cf then cf, V = cf2, V2 end
  K.setCam(cf, V)
  local L = game:GetService("Lighting")
  local dof = L:FindFirstChildOfClass("DepthOfFieldEffect")
  if dof then dof.Enabled = true; dof.FocusDistance = shot.focus and shot.focus(t, S) or 60; dof.InFocusRadius = shot.focusR or 90; dof.FarIntensity = shot.far or 0.1; dof.NearIntensity = 0 end
  _G.CLLAST = {cf = cf, V = V, light = shot.light, n = n, t = t}
  local O = K.O.town
  return string.format("still %d t=%.2f cam (%.1f,%.1f,%.1f) V=%.0f", n, t, cf.X - O.X, cf.Y - O.Y, cf.Z - O.Z, V)
end
function ST.aim() local r = _G.CLLAST; if r then K.setCam(r.cf, r.V) end; return "aim" end
function ST.finish()
  local G = require(SS:WaitForChild("CLStage"):Clone())
  G.clear()
  local f = workspace:FindFirstChild("CLClient"); if f then f:Destroy() end
  _G.CLW = {}
  return "finish"
end
-- a plain view for place stills: camera at O + c looking at O + a, portrait V
function ST.view(c, a, V, light)
  local O = K.O.town
  K.light(light or "cl_noon")
  local L = game:GetService("Lighting"); local dof = L:FindFirstChildOfClass("DepthOfFieldEffect"); if dof then dof.Enabled = false end
  local cf = CFrame.lookAt(O + c, O + a)
  K.setCam(cf, V or 60)
  _G.CLLAST = {cf = cf, V = V or 60}
  return "view"
end
return ST
