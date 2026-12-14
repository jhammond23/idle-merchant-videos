-- Lion motion test shot (Claude model builder): load its source into ReplicatedStorage.CLTestShot to film it with CLTestDirector.
-- 0-1.9 the prince draws it (lines peel up), 1.9-3.4 charge at the camera, 3.5-6.3 three look-ups, 6.4-8 slinks behind the prince and cowers.
local RS = game:GetService("ReplicatedStorage")
local Lion = require(RS:WaitForChild("ChalkLion"))
local CL = require(RS:WaitForChild("ChalkLegs"))
local V3 = Vector3.new
local seg, smooth = CL.seg01, CL.smooth
local S = {}
local lion, base0, hide
function S.init(m, slow)
	lion = workspace.CLLab:FindFirstChild("ChalkLion1")
	base0 = CFrame.new(39652, 0, -282) * CFrame.Angles(0, math.rad(8), 0)
	hide = CFrame.new(39641, 0, -291) * CFrame.Angles(0, math.rad(-25), 0)
end
local function chargeAt(t)
	local u = seg(t, 1.9, 3.4)
	return 24 * (0.3 * u + 0.7 * smooth(u))
end
function S.update(m, t)
	local camPos = V3(39645 + 2 * seg(t, 0, 8), 4.5, -338 + 6 * smooth(seg(t, 0, 3.4)))
	local d = chargeAt(t)
	local mv = smooth(seg(t, 6.4, 7.1))
	local charged = base0 * CFrame.new(0, 0, -24)
	if mv > 0 then
		lion.Root.CFrame = charged:Lerp(hide, mv)
		d = 0
	else
		lion.Root.CFrame = base0
	end
	local look = Lion.steps(seg(t, 3.5, 6.3)) * (1 - seg(t, 6.3, 6.6))
	Lion.pose(lion, {
		t = t, draw = seg(t, 0.1, 1.8), charge = d, roar = 0.8 * seg(t, 1.9, 2.3) * (1 - seg(t, 3.0, 3.5)),
		lookUp = look, cower = smooth(seg(t, 6.5, 7.3)), face = camPos,
	})
	local target = lion.Root.Position + V3(-2, 7 + 4 * look - 3 * seg(t, 6.5, 7.3), 0)
	return CFrame.lookAt(camPos, target), 62, 0.0015 * (seg(t, 2.0, 2.1) * (1 - seg(t, 3.2, 3.6)))
end
return S
