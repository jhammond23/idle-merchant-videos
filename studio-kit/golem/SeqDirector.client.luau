-- StarterPlayerScripts.SeqDirector (Claude, 12-07): plays several shots in one Play session.
-- Between shots the screen is black and the 3 timecode squares are WHITE (sentinel) so cutseq can split the take.
local seqStr = workspace:GetAttribute("Seq"); if not seqStr then return end
local RSv = game:GetService("RunService"); local Lg = game:GetService("Lighting"); local RS = game:GetService("ReplicatedStorage")
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local cam = workspace.CurrentCamera
local cc = Lg:FindFirstChildOfClass("ColorCorrectionEffect"); local dof = Lg:FindFirstChildOfClass("DepthOfFieldEffect")
cc.Brightness = -1; cam.CameraType = Enum.CameraType.Scriptable
local ROLL = CFrame.Angles(0, 0, math.rad(90))
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 100
local tcs = {}
for i = 1, 3 do local f = Instance.new("Frame"); f.BorderSizePixel = 0; f.Size = UDim2.fromOffset(40, 90); f.Position = UDim2.fromOffset(0, 180 + i * 120); f.BackgroundColor3 = Color3.new(1, 1, 1); f.Parent = gui; tcs[i] = f end
gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local function tc(t) local tf = math.max(0, math.floor(t * 100 + 0.5)); local a = (tf % 50) * 5; local b = (math.floor(tf / 50) % 25) * 10; local c = math.floor(tf / 1250) * 25
  tcs[1].BackgroundColor3 = Color3.fromRGB(a, a, a); tcs[2].BackgroundColor3 = Color3.fromRGB(b, b, b); tcs[3].BackgroundColor3 = Color3.fromRGB(c, c, c) end
local function sentinel() for i = 1, 3 do tcs[i].BackgroundColor3 = Color3.new(1, 1, 1) end end
local S = require(RS:WaitForChild("ShotCore")); local LIB = {}
local SLOW = workspace:GetAttribute("Slow") or 5; S.SLOW = SLOW
local plr = game:GetService("Players").LocalPlayer
local fp = workspace:GetAttribute("FocusPos") or Vector3.new(7960, 10, 0)
cam.CFrame = CFrame.lookAt(fp + Vector3.new(0, 5, 40), fp)
pcall(function() plr:RequestStreamAroundAsync(fp, 30) end)
task.wait(workspace:GetAttribute("Preroll") or 8)
local stageShot = RS:WaitForChild("StageShot")
local slowed = setmetatable({}, {__mode = "k"})
local function slowAll(root)
  for _, d in ipairs(root:GetDescendants()) do
    if not slowed[d] then
      if d:IsA("ParticleEmitter") then d.TimeScale = 1 / SLOW; slowed[d] = true
      elseif d:IsA("Beam") then d.TextureSpeed = d.TextureSpeed / SLOW; slowed[d] = true end
    end
  end
end
slowAll(workspace)
local cur = nil
local function stageN(n)
  LIB = {}
  for _, m in ipairs(RS:GetChildren()) do
    if m:IsA("ModuleScript") and m.Name:match("^ShotLib_") then
      local ok, part = pcall(require, m:Clone())
      if ok and type(part) == "table" then for k, v in pairs(part) do LIB[k] = v end else warn("SHOTLIB PART ERR " .. m.Name .. " " .. tostring(part)) end
    end
  end
  local shot = LIB[n]; if not shot then return "noshot" end
  cc.Brightness = -1; sentinel()
  local cnt = stageShot:InvokeServer(n)
  local t0w = os.clock()
  while #S.stage:GetChildren() < cnt and os.clock() - t0w < 20 do task.wait(0.1) end
  for _, nm in ipairs(shot.need or {}) do while not S.stage:FindFirstChild(nm, true) and os.clock() - t0w < 20 do task.wait(0.1) end end
  task.wait(shot.settle or 2.5)
  slowAll(S.stage)
  for _, m in ipairs(S.stage:GetDescendants()) do if m:IsA("Humanoid") then S.prep(m.Parent) end end
  for k in pairs(S) do if type(k) == "string" and k:sub(1, 1) == "_" then S[k] = nil end end
  S.flashLevel = nil
  S.light(shot.light or "golden")
  if shot.init then local ok, e = pcall(shot.init, S); if not ok then warn("INIT ERR " .. n .. " " .. tostring(e)) end end
  local ok, cf, V = pcall(shot.update, shot.t0, 0, S)
  cam.CameraType = Enum.CameraType.Scriptable
  if ok and cf then cam.CFrame = cf * ROLL; cam.FieldOfView = math.deg(2 * math.atan(math.tan(math.rad(V) / 2) * 9 / 16)) end
  cur = n
  return "staged " .. n .. " (" .. tostring(cnt) .. " items, " .. string.format("%.1f", os.clock() - t0w) .. " s)"
end
local function runN(n)
  local shot = LIB[n]; if cur ~= n then stageN(n) end
  task.wait(0.8)
  local T0, T1 = shot.t0 - 0.12, shot.t1 + 0.08
  local acc, done, err = 0, false, nil
  local BIND = "SeqShot" .. n
  local conn = {Disconnect = function() RSv:UnbindFromRenderStep(BIND) end}
  cam.CameraType = Enum.CameraType.Scriptable
  RSv:BindToRenderStep(BIND, Enum.RenderPriority.Last.Value, function(dt)
    cam.CameraType = Enum.CameraType.Scriptable
    acc += dt
    local t = T0 + acc / SLOW
    if t > T1 then cc.Brightness = -1; sentinel(); done = true; conn:Disconnect(); return end
    local k = (t - shot.t0) / (shot.t1 - shot.t0)
    local ok, camCF, V, shake = pcall(shot.update, t, k, S)
    if not ok then err = tostring(camCF); cc.Brightness = -1; sentinel(); done = true; conn:Disconnect(); return end
    tc(t)
    shake = shake or 0.002
    local sh = CFrame.Angles(math.noise(t * 7, 0.5) * shake * 3, math.noise(t * 7, 5.5) * shake * 3, 0)
    cam.CFrame = camCF * sh * ROLL
    cam.FieldOfView = math.deg(2 * math.atan(math.tan(math.rad(V) / 2) * 9 / 16))
    if dof then dof.FocusDistance = shot.focus and shot.focus(t, S) or 14; dof.InFocusRadius = shot.focusR or 10; dof.FarIntensity = shot.far or 0.35; dof.NearIntensity = 0.2 end
    cc.Brightness = S.flashLevel or 0
  end)
  repeat task.wait() until done
  task.wait(0.5)
  cur = nil
  return err and ("ERR " .. err) or ("done " .. n)
end
local bf = Instance.new("BindableFunction"); bf.Name = "SeqCtl"
bf.OnInvoke = function(cmd, n)
  if cmd == "stage" then return stageN(n) elseif cmd == "run" then return runN(n) elseif cmd == "ping" then return "ready" end
end
bf.Parent = RS
print("SEQREADY")
