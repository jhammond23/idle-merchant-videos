-- StarterPlayerScripts.CLTestDirector (Claude model builder): plays the M2 motion test at story time / Slow.
-- Portrait: camera rolled 90 degrees; three grey timecode squares at the left edge (SeqDirector encoding).
if not workspace:GetAttribute("CLTest") then return end
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local cam = workspace.CurrentCamera
local ROLL = CFrame.Angles(0, 0, math.rad(90))
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 100
local tcs = {}
for i = 1, 3 do local f = Instance.new("Frame"); f.BorderSizePixel = 0; f.Size = UDim2.fromOffset(40, 90); f.Position = UDim2.fromOffset(0, 180 + i * 120); f.BackgroundColor3 = Color3.new(1, 1, 1); f.Parent = gui; tcs[i] = f end
gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local function tc(t) local tf = math.max(0, math.floor(t * 100 + 0.5)); local a = (tf % 50) * 5; local b = (math.floor(tf / 50) % 25) * 10; local c = math.floor(tf / 1250) * 25
	tcs[1].BackgroundColor3 = Color3.fromRGB(a, a, a); tcs[2].BackgroundColor3 = Color3.fromRGB(b, b, b); tcs[3].BackgroundColor3 = Color3.fromRGB(c, c, c) end
local function sentinel() for i = 1, 3 do tcs[i].BackgroundColor3 = Color3.new(1, 1, 1) end end
local m = workspace:WaitForChild("CLLab"):WaitForChild("WalkingCastle")
local bf = Instance.new("BindableFunction"); bf.Name = "CLCtl"
bf.OnInvoke = function(cmd, t0, t1, slow)
	if cmd == "ping" then return "ready " .. tostring(cam.ViewportSize) end
	local S = require(RS:WaitForChild("CLTestShot"):Clone())
	slow = slow or 4
	S.init(m, slow)
	cam.CameraType = Enum.CameraType.Scriptable
	local function place(t)
		local ok, cf, V, sh = pcall(S.update, m, t)
		if not ok then return tostring(cf) end
		sh = sh or 0
		local shake = CFrame.Angles(math.noise(t * 9, 0.5) * sh * 3, math.noise(t * 9, 5.5) * sh * 3, 0)
		cam.CFrame = cf * shake * ROLL
		cam.FieldOfView = math.deg(2 * math.atan(math.tan(math.rad(V) / 2) * 9 / 16))
	end
	if cmd == "stage" then sentinel() local e = place(t0) return e or ("staged " .. t0) end
	local acc, done, err = 0, false, nil
	sentinel()
	RunS:BindToRenderStep("CLTest", Enum.RenderPriority.Last.Value, function(dt)
		acc += dt
		local t = t0 + acc / slow
		if t > t1 then sentinel(); done = true; RunS:UnbindFromRenderStep("CLTest"); return end
		local e = place(t)
		if e then err = e; done = true; sentinel(); RunS:UnbindFromRenderStep("CLTest"); return end
		tc(t)
	end)
	repeat task.wait() until done
	return err and ("ERR " .. err) or ("done " .. t0 .. "-" .. t1)
end
bf.Parent = RS
print("CLTEST READY")
