-- ReplicatedStorage.CLTestShot (Claude model builder, M2 motion test): story time t -> castle pose, FX, camera.
local RS = game:GetService("ReplicatedStorage")
local WC = require(RS:WaitForChild("WalkingCastle"))
local CL = WC.ChalkLegs
local V3 = Vector3.new
local seg, smooth = CL.seg01, CL.smooth
local S = {T0 = 0, T1 = 12}
local X0 = 40000
local function walkFn(t)
	local u = seg(t, 5.2, 9.2)
	return 60 * (0.75 * u + 0.25 * smooth(u))
end
S.walkFn = walkFn
local falls
function S.init(m, slow)
	for _, e in ipairs(WC.emitters(m)) do e.TimeScale = 1 / slow end
	m.FX:ClearAllChildren()
	WC.getRig(m).fxObjs = {}
	falls = {}
	for _, f in ipairs(WC.footfalls(m, 0, 60)) do
		local lo, hi = 5.2, 9.3
		for _ = 1, 30 do local mid = (lo + hi) / 2 if walkFn(mid) < f.d then lo = mid else hi = mid end end
		falls[#falls + 1] = hi
	end
end
local function lerpV(a, b, u) return a:Lerp(b, u) end
function S.update(m, t)
	local eyes = seg(t, 2.3, 2.75)
	local mood = (t < 5.2) and "surprised" or ((t < 9.8) and "happy" or "puppy")
	local camPos, look, V
	if t < 2.2 then
		local u = seg(t, 0, 2.2)
		camPos = lerpV(V3(X0 - 70, 6, -100), V3(X0 - 58, 7, -108), u)
		look = lerpV(V3(X0 - 50, 7, -42), V3(X0 - 36, 8, -38), u)
		V = 56
	elseif t < 5.2 then
		local u = seg(t, 2.2, 5.2)
		camPos = lerpV(V3(X0 - 150, 5, -235), V3(X0 - 175, 6, -265), u)
		look = V3(X0, 25 + 95 * smooth(u), 0)
		V = 74
	else
		local u = seg(t, 5.2, 12)
		camPos = lerpV(V3(X0 + 34, 4, -262), V3(X0 + 30, 4, -246), smooth(u))
		local ly = 104 - 52 * smooth(seg(t, 9.9, 11.2))
		look = V3(X0, ly, -walkFn(t) - 30)
		V = 74
	end
	local stand = seg(t, 1.8, 5.0)
	WC.pose(m, {
		t = t, draw = seg(t, 0.15, 1.75), stand = stand, walk = walkFn(t), stop = seg(t, 9.2, 9.8), sit = seg(t, 9.8, 11.3),
		awake = seg(t, 1.9, 2.7), eyes = eyes, blink = (t > 3) and WC.autoBlink(t, 0.4) or 0, look = camPos, mood = mood,
		bridge = WC.flop(seg(t, 10.3, 11.4)), wag = smooth(seg(t, 10.6, 11.2)), flagYaw = 60, dust = 1,
	})
	WC.fx(m, walkFn, t, {t0 = 5.2})
	-- camera shake: the crack, the settle thump, every footfall
	local sh = 0.004 * (1 - seg(t, 1.85, 2.5)) * seg(t, 1.78, 1.85) + 0.0025 * (1 - seg(t, 4.75, 5.15)) * seg(t, 4.65, 4.75)
	for _, tf in ipairs(falls or {}) do
		if t > tf then sh += 0.003 * math.exp(-(t - tf) * 7) end
	end
	return CFrame.lookAt(camPos, look), V, sh
end
return S
