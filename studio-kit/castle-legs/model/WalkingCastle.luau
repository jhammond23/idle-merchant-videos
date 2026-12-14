-- WalkingCastle (Claude model builder, "I Drew Legs on the Castle", 12-13/14)
-- A storybook stone castle, ripped out of its hill, that stands up and walks on four chalk-drawn legs.
-- Needs ChalkLegs as a sibling ModuleScript.
--   local WC = require(game.ReplicatedStorage.WalkingCastle)
--   local m = WC.build(1)                       -- unparented Model, Root at ground centre, faces local -Z
--   m:PivotTo(CFrame.new(x, groundY, z) * CFrame.Angles(0, yaw, 0)); m.Parent = workspace
--   WC.pose(m, {draw = 1, stand = 1, walk = 40, t = storyTime, eyes = 1, wag = 1, bridge = 1, mood = "happy"})
-- pose() updates only the controls you pass; the rest keep their last values (stored as model attributes).
-- Everything is a pure function of the controls: scrub, rewind, jump.

local WC = {}
WC.VERSION = "wc-m2"
local CL = require(script.Parent:WaitForChild("ChalkLegs"))
WC.ChalkLegs = CL
WC.STAND_CUES = CL.STAND_CUES

local V3 = Vector3.new
local abs, sin, cos, pi, sqrt, floor, max, min, clamp = math.abs, math.sin, math.cos, math.pi, math.sqrt, math.floor, math.max, math.min, math.clamp
local rad, atan2, noise = math.rad, math.atan2, math.noise
local smooth, seg01, lerp = CL.smooth, CL.seg01, CL.lerp

-- colours / materials
local C = {
	stone = Color3.fromRGB(255, 240, 212), trim = Color3.fromRGB(247, 238, 214), base = Color3.fromRGB(214, 196, 166),
	frame = Color3.fromRGB(222, 205, 172), roof = Color3.fromRGB(40, 78, 200), gold = Color3.fromRGB(236, 184, 58),
	wood = Color3.fromRGB(128, 84, 48), woodDark = Color3.fromRGB(88, 56, 34), dark = Color3.fromRGB(40, 30, 26),
	red = Color3.fromRGB(204, 30, 40), blue = Color3.fromRGB(34, 62, 170), carpet = Color3.fromRGB(184, 32, 46),
	glow = Color3.fromRGB(255, 194, 72), winOff = Color3.fromRGB(70, 58, 48), pupil = Color3.fromRGB(26, 15, 8),
	floor = Color3.fromRGB(176, 160, 136), lit = Color3.fromRGB(255, 178, 92),
	earth = Color3.fromRGB(112, 84, 58), earthDark = Color3.fromRGB(84, 62, 44), rock = Color3.fromRGB(128, 122, 114),
	grass = Color3.fromRGB(92, 150, 60), root = Color3.fromRGB(96, 66, 42), water = Color3.fromRGB(150, 200, 230),
}
WC.COLORS = C
local M = Enum.Material
WC.STONE_VARIANT = "CL_Stone"

-- layout at scale 1 (studs). Body frame: origin at the base centre of the outer wall (= hip height), facing -Z.
local K = {
	keepW = 80, keepD = 64, keepH = 62, slab = 8,
	innerW = 48, innerZ0 = -8, innerZ1 = 26, innerH = 86,
	towerX = 44, towerZ = 32, towerR = 12, towerH = 66, coneH = 22, coneR = 15,
	tallZ = 10, tallR = 10, tallH = 120,
	gateW = 18, gateRect = 17, bridgeL = 26,
	eyeX = 14.5, eyeY = 35, eyeR = 6.8,
	winY = 46, poleH = 26, flagL = 82, flagH = 19,
	L = 120, legR = 3.5,
}
WC.LAYOUT = K

-- moods for the brows (lift -1..1, tilt -1..1: + = inner ends up = worried/pleading, - = inner ends down = proud/cross)
WC.MOODS = {
	happy = {brow = 0.55, browTilt = 0.15}, worried = {brow = 0.35, browTilt = 1.0}, proud = {brow = -0.15, browTilt = -0.7},
	surprised = {brow = 1.0, browTilt = 0.1}, sleepy = {brow = -0.5, browTilt = 0.0}, puppy = {brow = 0.7, browTilt = 0.7},
}

------------------------------------------------------------------ build helpers
local function sCF(ctx, cf)
	return CFrame.new(cf.Position * ctx.sc) * cf.Rotation
end

local function part(ctx, shape, size, cf, color, mat, name, opt)
	local p
	if shape == "Wedge" then
		p = Instance.new("WedgePart")
	else
		p = Instance.new("Part")
		p.Shape = Enum.PartType[shape]
	end
	p.Name = name or "P"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = color
	p.Material = mat
	if mat == M.Brick and ctx.stoneVariant then p.MaterialVariant = ctx.stoneVariant end
	p.Size = size * ctx.sc
	local l = sCF(ctx, cf)
	p:SetAttribute("L", l)
	p.CFrame = l
	if opt then
		for k, v in pairs(opt) do p[k] = v end
	end
	p.Parent = ctx.folder
	return p
end

local function vcyl(ctx, r, h, pos, color, mat, name)
	return part(ctx, "Cylinder", V3(h, 2 * r, 2 * r), CFrame.new(pos) * CFrame.Angles(0, 0, pi / 2), color, mat, name)
end

local function zdisc(ctx, r, th, pos, color, mat, name)
	return part(ctx, "Cylinder", V3(th, 2 * r, 2 * r), CFrame.new(pos) * CFrame.Angles(0, pi / 2, 0), color, mat, name)
end

-- triangle from two wedges: returns cf1, size1, cf2, size2 (unscaled points in, unscaled out)
local function triCF(a, b, c, th)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = abs(ab:Dot(up))
	return CFrame.fromMatrix((a + b) / 2, right, up, back), V3(th, height, abs(ab:Dot(back))),
		CFrame.fromMatrix((a + c) / 2, -right, up, -back), V3(th, height, abs(ac:Dot(back)))
end
WC.triCF = triCF

local function tri(ctx, a, b, c, th, color, mat, name)
	local c1, s1, c2, s2 = triCF(a, b, c, th)
	part(ctx, "Wedge", s1, c1, color, mat, name)
	part(ctx, "Wedge", s2, c2, color, mat, name)
end

local function cone(ctx, center, r, h, n, color, mat, name, seed)
	local apex = center + V3(0, h, 0)
	for k = 0, n - 1 do
		local a0, a1 = 2 * pi * k / n, 2 * pi * (k + 1) / n
		local p0 = center + V3(cos(a0) * r, 0, sin(a0) * r)
		local p1 = center + V3(cos(a1) * r, 0, sin(a1) * r)
		local mid = (p0 + p1) / 2
		local out = V3(mid.X - center.X, 0, mid.Z - center.Z).Unit
		local nrm = (out * h + V3(0, r, 0)).Unit
		local o = nrm * 0.35
		local j = noise(seed or 0, k * 0.71, 0.3)
		local col = Color3.new(clamp(color.R * (1 + 0.2 * j), 0, 1), clamp(color.G * (1 + 0.16 * j), 0, 1), clamp(color.B * (1 + 0.1 * j), 0, 1))
		tri(ctx, apex + o, p0 + o, p1 + o, 0.7, col, mat, name)
	end
	vcyl(ctx, r * 0.97, 0.6, center + V3(0, 0.3, 0), C.woodDark, M.WoodPlanks, name .. "Eave")
end

local function ringOf(ctx, center, r, y, n, size, color, mat, name)
	for k = 0, n - 1 do
		local a = 2 * pi * (k + 0.5) / n
		local pos = center + V3(cos(a) * r, y, sin(a) * r)
		part(ctx, "Block", size, CFrame.new(pos) * CFrame.Angles(0, -a + pi / 2, 0), color, mat, name)
	end
end

-- polygonal stone tower (stone courses stay level); faces centred on angle 2*pi*k/n
local function prism(ctx, center, R, y0, h, n, color, mat, name)
	local ap = R * cos(pi / n)
	local w = 2 * R * sin(pi / n) + 0.05
	local th = 2.4
	for k = 0, n - 1 do
		local a = 2 * pi * k / n
		local nrm = V3(cos(a), 0, sin(a))
		local pos = center + nrm * (ap - th / 2) + V3(0, y0 + h / 2, 0)
		part(ctx, "Block", V3(w, h, th), CFrame.lookAt(pos, pos + nrm), color, mat, name)
	end
	vcyl(ctx, ap - th + 0.3, h, center + V3(0, y0 + h / 2, 0), C.base, M.Slate, name .. "Core")
	return ap
end

local function towerWindow(ctx, center, R, ang, y, lit, w, h)
	local ap = R * cos(pi / 16)
	local nrm = V3(cos(ang), 0, sin(ang))
	local pos = center + nrm * (ap + 0.1) + V3(0, y, 0)
	local f = CFrame.lookAt(pos, pos + nrm)
	part(ctx, "Block", V3(w or 2.6, h or 7.5, 0.6), f, lit and C.lit or C.dark, lit and M.Neon or M.Slate, lit and "LitWindow" or "Slit")
	part(ctx, "Block", V3((w or 2.6) + 1.6, 1.1, 1.4), f * CFrame.new(0, -(h or 7.5) / 2 - 0.5, 0), C.trim, M.Limestone, "Sill")
end

local function staticLine(ctx, pts, r, color, mat, name)
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		part(ctx, "Cylinder", V3((b - a).Magnitude + 0.05, 2 * r, 2 * r), CL.frameX((a + b) / 2, b - a), color, mat, name)
	end
	for i = 2, #pts - 1 do
		part(ctx, "Ball", V3(2 * r, 2 * r, 2 * r), CFrame.new(pts[i]), color, mat, name)
	end
end

local function banner(ctx, pos, nrm, w, h, color)
	local f = CFrame.lookAt(pos, pos + nrm)
	part(ctx, "Block", V3(w + 0.8, h + 0.6, 0.25), f * CFrame.new(0, 0, 0.12), C.gold, M.Foil, "BannerGold")
	part(ctx, "Block", V3(w, h, 0.3), f * CFrame.new(0, 0, -0.05), color, M.Fabric, "Banner")
	local bl = f * V3(-w / 2, -h / 2, -0.05)
	local br = f * V3(w / 2, -h / 2, -0.05)
	local tip = f * V3(0, -h / 2 - w * 0.55, -0.05)
	tri(ctx, bl, br, tip, 0.3, color, M.Fabric, "BannerTail")
	part(ctx, "Cylinder", V3(w + 2, 0.6, 0.6), f * CFrame.new(0, h / 2 + 0.4, -0.2), C.woodDark, M.Wood, "BannerRod")
	part(ctx, "Block", V3(w * 0.5, w * 0.22, 0.2), f * CFrame.new(0, h * 0.12, -0.25), C.gold, M.Foil, "Crest")
	for _, dx in ipairs({-0.18, 0, 0.18}) do
		part(ctx, "Wedge", V3(0.2, w * 0.2, w * 0.12), f * CFrame.new(w * dx, h * 0.12 + w * 0.2, -0.25) * CFrame.Angles(0, pi / 2, 0), C.gold, M.Foil, "Crest")
	end
end

------------------------------------------------------------------ build
function WC.build(scale)
	local sc = scale or 1
	CL.ensureVariants()
	local MS = game:GetService("MaterialService")
	local hasStone = MS:FindFirstChild(WC.STONE_VARIANT, true) ~= nil
	local m = Instance.new("Model")
	m.Name = "WalkingCastle"
	m:SetAttribute("Scale", sc)
	m:SetAttribute("WCVersion", WC.VERSION)
	pcall(function() m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic end)

	local root = Instance.new("Part")
	root.Name = "Root"
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
	root.Transparency = 1
	root.Size = V3(4, 1, 4)
	root.CFrame = CFrame.new()
	root.Parent = m
	m.PrimaryPart = root

	local bodyF = Instance.new("Model")
	bodyF.Name = "Body"
	bodyF.Parent = m
	local ctx = {sc = sc, folder = bodyF, stoneVariant = hasStone and WC.STONE_VARIANT or nil}
	local S, T, B = C.stone, C.trim, C.base
	local stoneM, trimM = M.Brick, M.Limestone
	local hw, hd, H = K.keepW / 2, K.keepD / 2, K.keepH
	local zf = -hd
	local sl = K.slab
	local gw = K.gateW / 2
	local gr = K.gateRect

	-- outer wall + front slab around the gate (the mouth recess is 8 deep)
	part(ctx, "Block", V3(K.keepW, H, K.keepD - sl), CFrame.new(0, H / 2, (zf + sl + hd) / 2), S, stoneM, "Keep")
	part(ctx, "Block", V3(hw - gw, H, sl), CFrame.new(-(gw + (hw - gw) / 2), H / 2, zf + sl / 2), S, stoneM, "SlabL")
	part(ctx, "Block", V3(hw - gw, H, sl), CFrame.new(gw + (hw - gw) / 2, H / 2, zf + sl / 2), S, stoneM, "SlabR")
	part(ctx, "Block", V3(K.gateW, H - gr - gw, sl), CFrame.new(0, gr + gw + (H - gr - gw) / 2, zf + sl / 2), S, stoneM, "SlabTop")
	for k = 0, 7 do
		local a0, a1 = pi * k / 8, pi * (k + 1) / 8
		local p0 = V3(cos(a0) * gw, gr + sin(a0) * gw, zf + sl / 2)
		local p1 = V3(cos(a1) * gw, gr + sin(a1) * gw, zf + sl / 2)
		local corner = V3((cos(a0) + cos(a1)) > 0 and gw or -gw, gr + gw, zf + sl / 2)
		tri(ctx, p0, p1, corner, sl, S, stoneM, "Spandrel")
	end
	part(ctx, "Block", V3(K.gateW, gr + gw, 0.4), CFrame.new(0, (gr + gw) / 2, zf + sl - 0.2), C.dark, M.Slate, "MouthBack")
	local mouthLight = Instance.new("PointLight")
	mouthLight.Name = "MouthLight"
	mouthLight.Color = Color3.fromRGB(255, 170, 90)
	mouthLight.Range = 22 * sc
	mouthLight.Brightness = 0
	mouthLight.Shadows = false
	mouthLight.Parent = bodyF.MouthBack

	-- plinth, buttresses, machicolated cornice, parapet
	part(ctx, "Block", V3(K.keepW + 4, 3, K.keepD - sl + 2), CFrame.new(0, 1.5, (zf + sl + hd) / 2 + 1), B, stoneM, "Plinth")
	for _, sx in ipairs({-1, 1}) do
		part(ctx, "Block", V3(hw - gw - 4, 3, 2), CFrame.new(sx * (gw + 4 + (hw - gw - 4) / 2), 1.5, zf - 0.8), B, stoneM, "PlinthF")
		for _, z in ipairs({-12, 10}) do
			local pos = V3(sx * (hw + 3), 9, z)
			part(ctx, "Wedge", V3(5, 18, 6), CFrame.lookAt(pos, pos + V3(sx, 0, 0)), S, stoneM, "Buttress")
		end
	end
	for _, x in ipairs({-18, 18}) do
		local pos = V3(x, 9, hd + 3)
		part(ctx, "Wedge", V3(5, 18, 6), CFrame.lookAt(pos, pos + V3(0, 0, 1)), S, stoneM, "Buttress")
	end
	part(ctx, "Block", V3(K.keepW + 3, 2.4, K.keepD + 3), CFrame.new(0, H - 1.2, 0), T, trimM, "Cornice")
	for x = -36, 36, 4.5 do
		if abs(x) > 6.5 then part(ctx, "Block", V3(1.5, 2.4, 1.6), CFrame.new(x, H - 3.6, zf - 0.7), T, trimM, "Machicolation") end
		part(ctx, "Block", V3(1.5, 2.4, 1.6), CFrame.new(x, H - 3.6, hd + 0.7), T, trimM, "Machicolation")
	end
	for z = -27, 27, 4.5 do
		part(ctx, "Block", V3(1.6, 2.4, 1.5), CFrame.new(-hw - 0.7, H - 3.6, z), T, trimM, "Machicolation")
		part(ctx, "Block", V3(1.6, 2.4, 1.5), CFrame.new(hw + 0.7, H - 3.6, z), T, trimM, "Machicolation")
	end
	for x = -28, 28, 8 do
		part(ctx, "Block", V3(4.4, 5.5, 3), CFrame.new(x, H + 2.75, zf + 0.4), S, stoneM, "Merlon")
		part(ctx, "Block", V3(4.4, 5.5, 3), CFrame.new(x, H + 2.75, hd - 0.4), S, stoneM, "Merlon")
	end
	for z = -16, 16, 8 do
		part(ctx, "Block", V3(3, 5.5, 4.4), CFrame.new(-hw + 0.4, H + 2.75, z), S, stoneM, "Merlon")
		part(ctx, "Block", V3(3, 5.5, 4.4), CFrame.new(hw - 0.4, H + 2.75, z), S, stoneM, "Merlon")
	end
	part(ctx, "Block", V3(K.keepW - 6, 0.6, K.keepD - 6), CFrame.new(0, H + 0.3, 0), C.floor, M.Slate, "RoofWalk")
	for _, sx in ipairs({-1, 1}) do
		for j, z in ipairs({-12, 4, 20}) do
			local lit = (j == 2)
			part(ctx, "Block", V3(0.6, 9, 3), CFrame.new(sx * (hw + 0.2), 34, z), lit and C.lit or C.dark, lit and M.Neon or M.Slate, lit and "LitWindow" or "Slit")
			part(ctx, "Block", V3(1.4, 1.2, 4.6), CFrame.new(sx * (hw + 0.5), 29, z), T, trimM, "Sill")
		end
	end
	for _, x in ipairs({-20, 0, 20}) do
		part(ctx, "Block", V3(3, 9, 0.6), CFrame.new(x, 34, hd + 0.2), x == 0 and C.lit or C.dark, x == 0 and M.Neon or M.Slate, "Slit")
		part(ctx, "Block", V3(4.6, 1.2, 1.4), CFrame.new(x, 29, hd + 0.5), T, trimM, "Sill")
	end

	-- inner keep rising above the wall line (stepped silhouette), lit windows on its front
	local iw, iz0, iz1, ih = K.innerW, K.innerZ0, K.innerZ1, K.innerH
	part(ctx, "Block", V3(iw, ih - H + 2, iz1 - iz0), CFrame.new(0, (H - 2 + ih) / 2, (iz0 + iz1) / 2), S, stoneM, "InnerKeep")
	part(ctx, "Block", V3(iw + 2.4, 2.2, iz1 - iz0 + 2.4), CFrame.new(0, ih - 1.1, (iz0 + iz1) / 2), T, trimM, "InnerCornice")
	for x = -20, 20.1, 6.66 do
		part(ctx, "Block", V3(3.6, 4.6, 2.4), CFrame.new(x, ih + 2.3, iz0 + 0.2), S, stoneM, "Merlon")
		part(ctx, "Block", V3(3.6, 4.6, 2.4), CFrame.new(x, ih + 2.3, iz1 - 0.2), S, stoneM, "Merlon")
	end
	for z = iz0 + 6, iz1 - 6, 7 do
		part(ctx, "Block", V3(2.4, 4.6, 3.6), CFrame.new(-iw / 2 + 0.2, ih + 2.3, z), S, stoneM, "Merlon")
		part(ctx, "Block", V3(2.4, 4.6, 3.6), CFrame.new(iw / 2 - 0.2, ih + 2.3, z), S, stoneM, "Merlon")
	end
	for _, x in ipairs({-15, 15}) do
		part(ctx, "Block", V3(4, 7, 0.5), CFrame.new(x, 74, iz0 - 0.1), C.lit, M.Neon, "LitWindow")
		zdisc(ctx, 2, 0.5, V3(x, 77.5, iz0 - 0.1), C.lit, M.Neon, "LitWindow")
		part(ctx, "Block", V3(5.6, 1.1, 1.4), CFrame.new(x, 70, iz0 - 0.6), T, trimM, "Sill")
	end
	for _, sx in ipairs({-1, 1}) do
		part(ctx, "Block", V3(0.5, 7, 3), CFrame.new(sx * (iw / 2 + 0.1), 75, 9), C.dark, M.Slate, "Slit")
	end

	-- corner towers with blue cone roofs, banners
	local ap
	for ti, sz in ipairs({-1, 1}) do
		for tj, sx in ipairs({-1, 1}) do
			local c = V3(sx * K.towerX, 0, sz * K.towerZ)
			ap = prism(ctx, c, K.towerR, 0, K.towerH, 16, S, stoneM, "Tower")
			vcyl(ctx, K.towerR + 0.6, 3, c + V3(0, 1.5, 0), B, stoneM, "TowerPlinth")
			vcyl(ctx, K.towerR + 1.6, 4, c + V3(0, K.towerH - 2, 0), T, trimM, "Corbel")
			ringOf(ctx, c, K.towerR + 0.6, K.towerH - 5, 16, V3(1.6, 2.4, 1.6), T, trimM, "Machicolation")
			vcyl(ctx, K.towerR + 0.7, 1.4, c + V3(0, 30, 0), T, trimM, "Band")
			cone(ctx, c + V3(0, K.towerH, 0), K.coneR, K.coneH, 14, C.roof, M.ClayRoofTiles, "Cone", ti * 3 + tj)
			part(ctx, "Ball", V3(3.2, 3.2, 3.2), CFrame.new(c + V3(0, K.towerH + K.coneH + 0.6, 0)), C.gold, M.Foil, "Finial")
			part(ctx, "Cylinder", V3(6, 0.6, 0.6), CFrame.new(c + V3(0, K.towerH + K.coneH + 4, 0)) * CFrame.Angles(0, 0, pi / 2), C.gold, M.Foil, "Spire")
			local a = atan2(sz, sx)
			for wi, wy in ipairs({22, 46}) do
				for _, da in ipairs({-pi / 4, pi / 4}) do
					towerWindow(ctx, c, K.towerR, a + da, wy, (wi == 2 and sz < 0) or (wi == 1 and sz > 0 and da > 0))
				end
			end
			local bn = V3(0, 0, sz)
			banner(ctx, c + bn * (ap + 0.5) + V3(0, 50, 0), bn, 5, 15, sz < 0 and C.red or C.blue)
		end
	end

	-- the tallest tower rises from the inner keep: crenellated top where the kid rides, long red flag (the tail)
	local tc = V3(0, 0, K.tallZ)
	prism(ctx, tc, K.tallR, ih - 2, K.tallH - ih + 2, 16, S, stoneM, "TallTower")
	vcyl(ctx, K.tallR + 1.2, 2.2, tc + V3(0, ih + 1.1, 0), T, trimM, "TallPlinth")
	vcyl(ctx, K.tallR + 1.6, 3, tc + V3(0, K.tallH - 1.5, 0), T, trimM, "TallCorbel")
	ringOf(ctx, tc, K.tallR + 0.7, K.tallH - 4.4, 16, V3(1.4, 2.4, 1.5), T, trimM, "Machicolation")
	vcyl(ctx, K.tallR + 0.6, 1.2, tc + V3(0, 104, 0), T, trimM, "Band")
	local floorP = vcyl(ctx, K.tallR + 0.8, 0.5, tc + V3(0, K.tallH + 0.25, 0), C.floor, M.Slate, "TallFloor")
	ringOf(ctx, tc, K.tallR + 0.6, K.tallH + 2.6, 12, V3(3.2, 5.2, 2.2), S, stoneM, "TallMerlon")
	towerWindow(ctx, tc, K.tallR, -pi / 2, 96, true, 3, 8)
	towerWindow(ctx, tc, K.tallR, -pi / 2, 110, true, 3, 6)
	towerWindow(ctx, tc, K.tallR, 0, 100, false)
	towerWindow(ctx, tc, K.tallR, pi, 100, false)
	local front = tc + V3(0, 0, -1) * (K.tallR * cos(pi / 16) + 0.5)
	banner(ctx, front + V3(-6.5, 112, 1.2), V3(-0.4, 0, -1).Unit, 3, 9, C.red)
	banner(ctx, front + V3(6.5, 112, 1.2), V3(0.4, 0, -1).Unit, 3, 9, C.red)
	local poleZ = K.tallZ + K.tallR - 2.2
	part(ctx, "Cylinder", V3(K.poleH + 1, 1.2, 1.2), CFrame.new(0, K.tallH + K.poleH / 2, poleZ) * CFrame.Angles(0, 0, pi / 2), C.woodDark, M.Wood, "FlagPole")
	part(ctx, "Ball", V3(2.6, 2.6, 2.6), CFrame.new(0, K.tallH + K.poleH + 1, poleZ), C.gold, M.Foil, "PoleFinial")
	local tt = Instance.new("Attachment")
	tt.Name = "TowerTop"
	tt.CFrame = CFrame.Angles(0, 0, -pi / 2) * CFrame.new(0, 0.25 * sc, -2 * sc)
	tt.Parent = floorP

	-- eye frames (stone rings + dark sockets); the glowing windows are posed parts
	for _, sx in ipairs({-1, 1}) do
		zdisc(ctx, K.eyeR + 1.6, 1.4, V3(sx * K.eyeX, K.eyeY, zf - 0.5), C.frame, trimM, "EyeRing")
		zdisc(ctx, K.eyeR + 0.2, 0.4, V3(sx * K.eyeX, K.eyeY, zf - 1.35), C.dark, M.Slate, "EyeSocket")
	end

	-- king's window: arched, gold-trimmed, with a little balcony
	local wy = K.winY
	part(ctx, "Block", V3(7.6, 7, 0.4), CFrame.new(0, wy + 3.5, zf - 0.1), C.dark, M.Slate, "KingWinBack")
	for k = 0, 5 do
		local a0, a1 = pi * k / 6, pi * (k + 1) / 6
		tri(ctx, V3(0, wy + 7, zf - 0.25), V3(cos(a0) * 3.8, wy + 7 + sin(a0) * 3.8, zf - 0.25), V3(cos(a1) * 3.8, wy + 7 + sin(a1) * 3.8, zf - 0.25), 0.2, C.dark, M.Slate, "KingWinArch")
	end
	for k = 0, 6 do
		local a = pi * k / 6
		part(ctx, "Block", V3(1.4, 1.6, 1.2), CFrame.new(cos(a) * 4.6, wy + 7 + sin(a) * 4.6, zf - 0.6) * CFrame.Angles(0, 0, a - pi / 2), C.gold, M.Foil, "KingWinGold")
	end
	for _, sx in ipairs({-1, 1}) do
		part(ctx, "Block", V3(1.2, 7.4, 1.2), CFrame.new(sx * 4.4, wy + 3.6, zf - 0.6), C.gold, M.Foil, "KingWinGold")
	end
	local balcony = part(ctx, "Block", V3(12, 1.4, 4.4), CFrame.new(0, wy - 0.7, zf - 2.2), T, trimM, "Balcony")
	part(ctx, "Block", V3(12.4, 0.5, 4.8), CFrame.new(0, wy - 1.55, zf - 2.2), C.gold, M.Foil, "BalconyGold")
	part(ctx, "Cylinder", V3(12, 0.7, 0.7), CFrame.new(0, wy + 2.6, zf - 4.1), C.gold, M.Foil, "BalconyRail")
	for _, x in ipairs({-5.6, -2.8, 0, 2.8, 5.6}) do
		part(ctx, "Block", V3(0.5, 3.2, 0.5), CFrame.new(x, wy + 1, zf - 4.1), C.gold, M.Foil, "BalconyPost")
	end
	for _, sx in ipairs({-1, 1}) do
		part(ctx, "Wedge", V3(1.2, 2.4, 3.4), CFrame.new(sx * 5, wy - 2.6, zf - 1.7) * CFrame.Angles(pi, 0, 0), T, trimM, "Corbel")
	end
	local kw = Instance.new("Attachment")
	kw.Name = "KingWindow"
	kw.CFrame = CFrame.new(0, 0.7 * sc, 0.6 * sc)
	kw.Parent = balcony

	-- UNDERSIDE: torn out of its hill. Turf rim, earth + foundation rock, roots, clods, a broken bit of moat wall
	-- and footbridge, water trickles (posed), crumbling dirt, and a soft fill light from below.
	local contacts = {}
	part(ctx, "Block", V3(K.keepW + 6, 2.6, K.keepD + 6), CFrame.new(0, -1.3, 0), C.earthDark, M.Ground, "Turf")
	for _, sz in ipairs({-1, 1}) do
		for _, sx in ipairs({-1, 1}) do
			vcyl(ctx, K.towerR + 1.5, 2.6, V3(sx * K.towerX, -1.3, sz * K.towerZ), C.earthDark, M.Ground, "Turf")
			vcyl(ctx, K.towerR + 2.4, 0.8, V3(sx * K.towerX, -0.35, sz * K.towerZ), C.grass, M.Grass, "TurfGrass")
		end
	end
	part(ctx, "Block", V3(K.keepW + 8, 0.8, K.keepD + 8), CFrame.new(0, -0.35, 0), C.grass, M.Grass, "TurfGrass")
	local blobs = {
		{0, -3, 2, 16, C.earth, M.Ground}, {-20, -2, 10, 12, C.rock, M.Rock}, {19, -2, -8, 12, C.earth, M.Ground},
		{12, -2, 18, 11, C.earthDark, M.Ground}, {-10, -4, -10, 12, C.earth, M.Mud}, {4, -5, 14, 11, C.earthDark, M.Ground},
	}
	for _, bd in ipairs(blobs) do
		local pos = V3(bd[1], bd[2], bd[3])
		part(ctx, "Ball", V3(2, 2, 2) * bd[4], CFrame.new(pos), bd[5], bd[6], "Earth")
		contacts[#contacts + 1] = (pos - V3(0, bd[4], 0)) * sc
	end
	-- flat torn slabs of ground, tilted every which way
	local srng = Random.new(77)
	for k = 1, 16 do
		local x, z = srng:NextNumber(-34, 34), srng:NextNumber(-26, 26)
		local depth = max(2, 15 - 0.22 * (abs(x) + abs(z)))
		local w, d = srng:NextNumber(9, 17), srng:NextNumber(6, 12)
		local cf = CFrame.new(x, -depth, z) * CFrame.Angles(srng:NextNumber(-0.6, 0.6), srng:NextNumber(0, 6.3), srng:NextNumber(-0.6, 0.6))
		part(ctx, "Block", V3(w, srng:NextNumber(2, 3.6), d), cf, (k % 2 == 0) and C.earth or C.earthDark, (k % 4 == 0) and M.Mud or M.Ground, "TornSlab")
		contacts[#contacts + 1] = (cf.Position - V3(0, 3, 0)) * sc
	end
	-- hanging turf edges: grass-topped flaps of earth hanging off the torn rim
	local function flap(pos, outward, w, h, tilt)
		local f = CFrame.lookAt(pos, pos + outward) * CFrame.Angles(-tilt, 0, 0)
		part(ctx, "Block", V3(w, h, 1.4), f * CFrame.new(0, -h / 2, 0), C.earthDark, M.Ground, "TurfFlap")
		part(ctx, "Block", V3(w + 0.4, h * 0.3, 0.7), f * CFrame.new(0, -h * 0.15, -0.9), C.grass, M.Grass, "TurfFlapGrass")
		staticLine(ctx, {f * V3(w * 0.2, -h * 0.9, 0), f * V3(w * 0.25, -h * 1.3, -0.6), f * V3(w * 0.18, -h * 1.7, -0.3)}, 0.3, C.root, M.Wood, "Root")
	end
	for _, x in ipairs({-30, -12, 8, 26}) do
		flap(V3(x, -1.5, -K.keepD / 2 - 2.5), V3(0, 0, -1), srng:NextNumber(8, 12), srng:NextNumber(6, 9), srng:NextNumber(0.2, 0.6))
		flap(V3(x + 4, -1.5, K.keepD / 2 + 2.5), V3(0, 0, 1), srng:NextNumber(8, 12), srng:NextNumber(6, 9), srng:NextNumber(0.2, 0.6))
	end
	for _, z in ipairs({-14, 4, 20}) do
		flap(V3(-K.keepW / 2 - 2.5, -1.5, z), V3(-1, 0, 0), srng:NextNumber(8, 12), srng:NextNumber(6, 9), srng:NextNumber(0.2, 0.6))
		flap(V3(K.keepW / 2 + 2.5, -1.5, z + 3), V3(1, 0, 0), srng:NextNumber(8, 12), srng:NextNumber(6, 9), srng:NextNumber(0.2, 0.6))
	end
	for _, sz in ipairs({-1, 1}) do
		for _, sx in ipairs({-1, 1}) do
			contacts[#contacts + 1] = V3(sx * (K.towerX + K.towerR), -2.6, sz * (K.towerZ + K.towerR)) * sc
		end
	end
	local rng = Random.new(1213)
	-- angular foundation rocks breaking through the earth
	for k = 1, 14 do
		local x, z = rng:NextNumber(-36, 36), rng:NextNumber(-28, 28)
		local depth = max(3, 20 - 0.32 * (abs(x) + abs(z)))
		local s1 = rng:NextNumber(5, 11)
		part(ctx, "Block", V3(s1, s1 * rng:NextNumber(0.5, 0.9), s1 * rng:NextNumber(0.6, 1.1)), CFrame.new(x, -depth + s1 * 0.25, z) * CFrame.Angles(rng:NextNumber(-0.7, 0.7), rng:NextNumber(0, 6.3), rng:NextNumber(-0.7, 0.7)), C.rock, k % 3 == 0 and M.Slate or M.Rock, "FoundationRock")
	end
	for k = 1, 9 do
		local x, z = rng:NextNumber(-34, 34), rng:NextNumber(-26, 26)
		local depth = 18 - 0.15 * (abs(x) + abs(z))
		part(ctx, "Wedge", V3(rng:NextNumber(3, 6), rng:NextNumber(6, 11), rng:NextNumber(3, 6)), CFrame.new(x, -max(4, depth) - 2, z) * CFrame.Angles(pi, rng:NextNumber(0, 2 * pi), 0), C.rock, M.Slate, "Shard")
	end
	for k = 1, 26 do
		local a = 2 * pi * k / 26 + rng:NextNumber(-0.2, 0.2)
		local rr = rng:NextNumber(14, 34)
		local p = V3(cos(a) * rr, -rng:NextNumber(6, 16), sin(a) * rr * 0.8)
		local pts = {p}
		local len = rng:NextNumber(8, 18)
		for _ = 1, 3 do
			p = p + V3(rng:NextNumber(-2.5, 2.5), -len / 3, rng:NextNumber(-2.5, 2.5))
			pts[#pts + 1] = p
		end
		staticLine(ctx, pts, rng:NextNumber(0.35, 0.7), C.root, M.Wood, "Root")
		if k % 4 == 0 then part(ctx, "Ball", V3(2.6, 2.6, 2.6), CFrame.new(p), C.earth, M.Ground, "Clod") end
	end
	for _ = 1, 5 do
		local pos = V3(rng:NextNumber(-30, 30), -rng:NextNumber(14, 22), rng:NextNumber(-22, 22))
		part(ctx, "Ball", V3(1, 1, 1) * rng:NextNumber(2.4, 4), CFrame.new(pos), C.earthDark, M.Ground, "Clod")
	end
	local mw = CFrame.new(-30, -7, 38) * CFrame.Angles(rad(-28), rad(12), rad(8))
	part(ctx, "Block", V3(16, 9, 4), mw, S, stoneM, "MoatWall")
	part(ctx, "Block", V3(5, 4, 4), mw * CFrame.new(10, -2.5, 0.5) * CFrame.Angles(0, 0, rad(-25)), S, stoneM, "MoatWall")
	part(ctx, "Block", V3(16.6, 1.4, 4.6), mw * CFrame.new(0, 5, 0), T, trimM, "MoatWallCap")
	local ropeTop = V3(30, -3, -36)
	local plankCF = CFrame.new(32, -14, -40) * CFrame.Angles(rad(15), rad(30), rad(62))
	staticLine(ctx, {ropeTop, ropeTop:Lerp(plankCF.Position, 0.5) + V3(0.8, 0, 0), plankCF.Position + V3(0, 4, 0)}, 0.25, Color3.fromRGB(170, 140, 96), M.Fabric, "Rope")
	part(ctx, "Block", V3(12, 1.2, 4), plankCF, C.wood, M.WoodPlanks, "BridgeBit")
	part(ctx, "Block", V3(1, 1.4, 4.2), plankCF * CFrame.new(-4, 0.2, 0), C.woodDark, M.Wood, "BridgeBit")
	local fill = part(ctx, "Block", V3(1, 1, 1), CFrame.new(0, -46, 0), C.base, M.Slate, "UnderFill", {Transparency = 1, CastShadow = false})
	local fl = Instance.new("PointLight")
	fl.Name = "FillLight"
	fl.Color = Color3.fromRGB(255, 234, 208)
	fl.Range = 64 * sc
	fl.Brightness = 0
	fl.Shadows = false
	fl.Parent = fill
	local dirt = part(ctx, "Block", V3(40, 1, 30), CFrame.new(0, -18, 2), C.earth, M.Ground, "DirtFall", {Transparency = 1, CastShadow = false})
	local de = Instance.new("ParticleEmitter")
	de.Name = "DirtCrumbs"
	de.Texture = "rbxasset://textures/particles/smoke_main.dds"
	de.Color = ColorSequence.new(Color3.fromRGB(120, 92, 62))
	de.Size = NumberSequence.new(0.6 * sc, 0.3 * sc)
	de.Transparency = NumberSequence.new(0.15, 0.6)
	de.Lifetime = NumberRange.new(2, 3)
	de.Speed = NumberRange.new(0, 0.5)
	de.Acceleration = V3(0, -30 * sc, 0)
	de.Rate = 5
	de.Enabled = false
	de.Parent = dirt

	local wF = Instance.new("Model")
	wF.Name = "Water"
	wF.Parent = m
	for k = 1, 4 do
		local w = Instance.new("Part")
		w.Name = "W" .. k
		w.Anchored, w.CanCollide, w.CanQuery, w.CanTouch = true, false, false, false
		w.Material = M.Glass
		w.Color = C.water
		w.Transparency = 1
		w.CastShadow = false
		w.Shape = Enum.PartType.Cylinder
		w.Size = V3(1, 0.5, 0.5)
		w.Parent = wF
	end

	-- brows (posed): three-stone lintels that lift and tilt with the mood
	local browF = Instance.new("Model")
	browF.Name = "Brows"
	browF.Parent = m
	local bctx = {sc = sc, folder = browF}
	for _, sx in ipairs({-1, 1}) do
		local nm = sx < 0 and "BrowL" or "BrowR"
		part(bctx, "Block", V3(5.2, 2.2, 2.6), CFrame.new(0, 0.3, 0), T, trimM, nm)
		part(bctx, "Block", V3(4.2, 2, 2.4), CFrame.new(-4.3, -0.5, 0) * CFrame.Angles(0, 0, rad(20)), T, trimM, nm)
		part(bctx, "Block", V3(4.2, 2, 2.4), CFrame.new(4.3, -0.5, 0) * CFrame.Angles(0, 0, rad(-20)), T, trimM, nm)
	end

	-- mouth (posed): dark arch, side fillers, voussoir ring, jambs; widens into a grin as the bridge opens
	local mouthF = Instance.new("Model")
	mouthF.Name = "Mouth"
	mouthF.Parent = m
	local mctx = {sc = sc, folder = mouthF}
	for k = 1, 16 do part(mctx, "Wedge", V3(0.2, 1, 1), CFrame.new(), C.dark, M.Slate, string.format("Arch%02d", k)) end
	for k = 1, 2 do part(mctx, "Block", V3(1, 1, 0.2), CFrame.new(), C.dark, M.Slate, "Filler" .. k) end
	for k = 0, 8 do part(mctx, "Block", V3(2.6, 3.2, 1.6), CFrame.new(), T, trimM, string.format("V%02d", k)) end
	for k = 1, 2 do part(mctx, "Block", V3(2.4, gr, 1.4), CFrame.new(), T, trimM, "Jamb" .. k) end

	-- eyes (posed): glowing round windows with pupils and a catch-light
	local eyeF = Instance.new("Model")
	eyeF.Name = "Eyes"
	eyeF.Parent = m
	for _, side in ipairs({"L", "R"}) do
		local g = Instance.new("Part")
		g.Name = "Glow" .. side
		g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch = true, false, false, false
		g.Material = M.Neon
		g.Color = C.glow
		g.CastShadow = false
		g.Size = V3(2 * K.eyeR, 2 * K.eyeR, 0.6) * sc
		Instance.new("SpecialMesh", g).MeshType = Enum.MeshType.Sphere
		local pl = Instance.new("PointLight")
		pl.Name = "EyeLight"
		pl.Color = C.glow
		pl.Range = 18 * sc
		pl.Brightness = 1.2
		pl.Shadows = false
		pl.Parent = g
		local at = Instance.new("Attachment")
		at.Name = "Eye" .. side
		at.Parent = g
		g.Parent = eyeF
		local p = g:Clone()
		p.Name = "Pupil" .. side
		p:ClearAllChildren()
		Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
		p.Material = M.Neon -- dark neon: stays dark under the eye light
		p.Color = C.pupil
		p.Parent = eyeF
		local h = p:Clone()
		h.Name = "Shine" .. side
		h.Color = Color3.fromRGB(255, 252, 240)
		h.Parent = eyeF
	end

	-- drawbridge = tongue (red carpet inside, rounded tip). Hinge frame: +Y up the closed bridge, -Z out of the wall.
	local brF = Instance.new("Model")
	brF.Name = "Bridge"
	brF.Parent = m
	local rctx = {sc = sc, folder = brF}
	local bw = (K.gateW + 0.6) / 2
	local rectH = K.bridgeL - bw
	local plankP = part(rctx, "Block", V3(2 * bw, rectH, 1.8), CFrame.new(0, rectH / 2, -1.2), C.wood, M.WoodPlanks, "Plank")
	for k = 0, 7 do
		local a0, a1 = pi * k / 8, pi * (k + 1) / 8
		tri(rctx, V3(0, rectH, -1.2), V3(cos(a0) * bw, rectH + sin(a0) * bw, -1.2), V3(cos(a1) * bw, rectH + sin(a1) * bw, -1.2), 1.8, C.wood, M.WoodPlanks, "PlankTop")
	end
	part(rctx, "Block", V3(9, rectH + 4, 0.25), CFrame.new(0, (rectH + 4) / 2 + 1, -0.2), C.carpet, M.Fabric, "Carpet")
	zdisc(rctx, 4.5, 0.25, V3(0, rectH + 5, -0.2), C.carpet, M.Fabric, "CarpetTip")
	part(rctx, "Block", V3(10.2, rectH + 4.4, 0.15), CFrame.new(0, (rectH + 4.4) / 2 + 0.8, -0.26), C.gold, M.Foil, "CarpetEdge")
	zdisc(rctx, 5.1, 0.15, V3(0, rectH + 5, -0.26), C.gold, M.Foil, "CarpetEdgeTip")
	for _, y in ipairs({3.5, rectH * 0.55, rectH + 1.5}) do
		part(rctx, "Block", V3(2 * bw + 0.6 - (y > rectH and 3 or 0), 1.6, 0.9), CFrame.new(0, y, -2.4), C.woodDark, M.Wood, "Batten")
	end
	local bt = Instance.new("Attachment")
	bt.Name = "BridgeTop"
	bt.CFrame = CFrame.new(0, (-rectH / 2 + 0.5) * sc, 0.9 * sc)
	bt.Parent = plankP
	local bfo = Instance.new("Attachment")
	bfo.Name = "BridgeFoot"
	bfo.CFrame = CFrame.new(0, (rectH / 2 + bw - 1) * sc, 0.9 * sc)
	bfo.Parent = plankP

	-- the flag (tail): strips posed every frame
	local flagF = Instance.new("Model")
	flagF.Name = "Flag"
	flagF.Parent = m
	for k = 1, 30 do
		local f = Instance.new("Part")
		f.Name = string.format("F%02d", k)
		f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch = true, false, false, false
		f.Material = M.Fabric
		f.Color = C.red
		f.Size = V3(1, 1, 0.35 * sc)
		f.Parent = flagF
	end

	-- chalk legs: each line is drawn on the corner tower's outer face at the base (7 studs), turns under the
	-- bottom edge and comes down from UNDER the tower, as if the drawn line kept going down.
	local legF = Instance.new("Model")
	legF.Name = "Legs"
	legF.Parent = m
	local r = K.legR * sc
	local style = {color = CL.WHITE, material = M.Salt, variant = CL.CHALK_VARIANT}
	local hips, homes = {}, {}
	local idx = 0
	for _, sz in ipairs({-1, 1}) do
		for _, sx in ipairs({-1, 1}) do
			idx += 1
			local c = V3(sx * K.towerX, 0, sz * K.towerZ)
			local nrm = V3(sx, 0, sz).Unit
			local face = c + nrm * (K.towerR * cos(pi / 16) + K.legR * 0.35)
			local hip = (c + nrm * (K.towerR * 0.42) - V3(0, 2.6, 0)) * sc
			hips[idx] = hip
			homes[idx] = V3(hip.X, 0, hip.Z)
			CL.newLeg(legF, {
				i = idx, hipL = hip, edgeL = face * sc, topL = (face + V3(0, 11, 0)) * sc, l1 = K.L / 2 * sc, l2 = K.L / 2 * sc, r = r,
				seed = 3.7 + idx * 11.3, n = 22, lite = false, dust = 16, footW = 3.0 * r, footL = 5.0 * r, strands = 6, flicks = 2,
			}, style)
		end
	end
	local L = K.L * sc
	local cfg = {
		l1 = L / 2, l2 = L / 2, r = r, standH = 0.94 * L, S = 0.5 * L, w = 0.24, lift = 0.17 * L,
		depth = abs(hips[3].Z - hips[1].Z), width = abs(hips[2].X - hips[1].X), sag = 0.03 * L, thump = 0.02 * L,
		breathe = 0.004 * L, shakeAmt = 1, sitTilt = 22, sitGround = 0.004, sitBack = 0.1, sitFrontIn = 0.62, sitFootF = 0.24, sitKneeF = 0.46,
		tipFrontH = 0.17, tipBackH = 0.5, tipReach = 0.88,
	}
	for k, v in pairs(cfg) do m:SetAttribute("cfg_" .. k, v) end
	for i = 1, 4 do
		m:SetAttribute("hip" .. i, hips[i])
		m:SetAttribute("home" .. i, homes[i])
	end
	for k, c in ipairs(contacts) do m:SetAttribute("contact" .. k, c) end
	CL.glow(legF, m, 0.74, 0.5)
	local fx = Instance.new("Folder")
	fx.Name = "FX"
	fx.Parent = m
	WC.pose(m, {draw = 0, stand = 0, walk = 0, t = 0, eyes = 0, blink = 0, bridge = 0, wag = 0, sit = 0, tip = 0, wobble = 0, brow = 0.55, browTilt = 0.15})
	return m
end

------------------------------------------------------------------ rig cache (rebuilt from instances: clones + client copies work)
local rigs = setmetatable({}, {__mode = "k"})
local STATE_KEYS = {"draw", "stand", "walk", "stop", "sit", "tip", "wobble", "t", "eyes", "blink", "lookX", "lookY", "bridge", "bridgeAngle", "grin",
	"wag", "brow", "browTilt", "dust", "heading", "look", "flagYaw", "water", "awake"}

local function listL(folder)
	local parts, ls = {}, {}
	for _, p in ipairs(folder:GetChildren()) do
		if p:IsA("BasePart") and p:GetAttribute("L") then
			parts[#parts + 1] = p
			ls[#ls + 1] = p:GetAttribute("L")
		end
	end
	return parts, ls
end

local function getRig(m)
	local rig = rigs[m]
	if rig then return rig end
	rig = {model = m, sc = m:GetAttribute("Scale") or 1, root = m.Root, legs = {}, P = {}, Cf = {}, sizes = {}}
	rig.cfg = CL.readCfg(m)
	rig.body, rig.bodyL = listL(m.Body)
	rig.bridge, rig.bridgeL = listL(m.Bridge)
	rig.browParts, rig.browLs, rig.browSide = {}, {}, {}
	for _, p in ipairs(m.Brows:GetChildren()) do
		rig.browParts[#rig.browParts + 1] = p
		rig.browLs[#rig.browLs + 1] = p:GetAttribute("L")
		rig.browSide[#rig.browSide + 1] = (p.Name == "BrowL") and -1 or 1
	end
	rig.mouth = m.Mouth
	rig.eyes = m.Eyes
	rig.flag = {}
	for k = 1, 30 do rig.flag[k] = m.Flag[string.format("F%02d", k)] end
	rig.water = {}
	for k = 1, 4 do rig.water[k] = m.Water["W" .. k] end
	for i = 1, 4 do rig.legs[i] = CL.wrapLeg(m.Legs["Leg" .. i]) end
	rig.mouthLight = m.Body.MouthBack:FindFirstChild("MouthLight")
	rig.fillLight = m.Body:FindFirstChild("UnderFill") and m.Body.UnderFill:FindFirstChild("FillLight")
	rig.dirt = m.Body:FindFirstChild("DirtFall") and m.Body.DirtFall:FindFirstChild("DirtCrumbs")
	rig.state = {}
	for _, k in ipairs(STATE_KEYS) do
		local v = m:GetAttribute("P_" .. k)
		if v ~= nil then rig.state[k] = v end
	end
	rig.state.wet, rig.state.redraw = {}, {}
	for i = 1, 4 do
		rig.state.wet[i] = m:GetAttribute("P_wet" .. i) or 0
		rig.state.redraw[i] = m:GetAttribute("P_redraw" .. i) or 0
	end
	rigs[m] = rig
	return rig
end
WC.getRig = getRig

local function setSize(rig, p, s)
	local o = rig.sizes[p]
	if not o or (o - s).Magnitude > 0.004 then
		rig.sizes[p] = s
		p.Size = s
	end
end

local DRAW_ORDER = {0, 1, 3, 2} -- front-left, front-right, back-right, back-left
local WSPOTS = {V3(-12, -20, 6), V3(16, -16, -10), V3(4, -24, 18), V3(-26, -12, -16)}

------------------------------------------------------------------ pose
-- Controls (all optional, all persist):
--  draw 0..1     four short white lines appear on the tower bases, one after another (front pair first)
--  stand 0..1    the rise (see WC.STAND_CUES for the ground-shake beats)
--  walk studs    distance walked along local -Z (forward); footfalls via WC.footfalls, effects via WC.fx
--  stop 0..1     after a walk: the feet square up under the body (one small step each)
--  sit 0..1      dog sit: front feet step in under the front edge, rear goes down, back legs fold flat, plop
--  tip 0..1      play-bow for the king's slide (front low; open the bridge and it lands on the ground as a ramp)
--  wobble 0..1   unsteady sway (uses t)
--  wet {a,b,c,d} per-leg 0..1: lower half thins, greys and drips; the corner sags
--  redraw {..}   per-leg 0..1: a new stroke twice as thick is drawn over the leg from the top down
--  eyes 0..1 glow, blink 0..1, lookX/lookY -1..1 or look = world Vector3 (false clears)
--  mood "happy"/"worried"/"proud"/"surprised"/"sleepy"/"puppy", or brow (-1..1 lift) + browTilt (-1..1)
--  bridge 0..1   drawbridge opens (hangs like a tongue; rests on the ground when low); bridgeAngle (deg) overrides
--  grin 0..1     how much the gate arch widens (default follows bridge)
--  wag 0..1      flag (tail) wag strength; the flag always ripples with t; flagYaw (deg) = resting angle
--  water 0..1    trickles under the torn earth (default follows the rise)
--  t             story time in seconds (flag, breathing, wobble, drips, water)
--  dust 0..1     chalk-dust fall strength (ParticleEmitters; set their TimeScale for slow capture)
--  heading deg   turn the walk line about the Root
--  awake 0..1    0 = an ordinary castle (plain dark round windows, no pupils, brows tucked into the wall, gate shut);
--                1 = the face (default). Eyes, brows, grin and bridge all scale with it.
function WC.pose(m, p)
	local rig = getRig(m)
	local st = rig.state
	if p then
		if p.mood and WC.MOODS[p.mood] then
			local md = WC.MOODS[p.mood]
			st.brow, st.browTilt = md.brow, md.browTilt
			m:SetAttribute("P_brow", md.brow)
			m:SetAttribute("P_browTilt", md.browTilt)
		end
		for k, v in pairs(p) do
			if k == "wet" or k == "redraw" then
				for i = 1, 4 do
					if v[i] ~= nil then st[k][i] = v[i] m:SetAttribute("P_" .. k .. i, v[i]) end
				end
			elseif k ~= "mood" then
				st[k] = v
				m:SetAttribute("P_" .. k, v)
			end
		end
	end
	local sc = rig.sc
	local base = rig.root.CFrame
	if st.heading then base = base * CFrame.Angles(0, rad(st.heading), 0) end
	local bodyL, feetL, grow, bendL, info = CL.Walker.solve(rig.cfg, st)
	local body = base * bodyL
	rig.lastBody = body
	local P, Cf = rig.P, rig.Cf
	table.clear(P)
	table.clear(Cf)
	local rot = base - base.Position
	local t = st.t or 0
	local gmax = max(grow[1], grow[3])
	local awake = clamp((st.awake == nil) and 1 or st.awake, 0, 1)
	-- legs
	for i = 1, 4 do
		local kn = info.knees[i]
		rig.legs[i]:solve({
			body = body, foot = base * feetL[i], bend = rot * bendL[i], grow = grow[i],
			draw = seg01(st.draw or 1, DRAW_ORDER[i] * 0.25, DRAW_ORDER[i] * 0.25 + 0.25),
			wet = st.wet[i], redraw = st.redraw[i], t = t, dust = st.dust,
			kneeW = kn and kn.w, kneeStraight = kn and kn.straight, kneePos = kn and kn.pos and (base * kn.pos),
		}, P, Cf)
	end
	-- rigid body
	for k, part in ipairs(rig.body) do
		P[#P + 1] = part
		Cf[#Cf + 1] = body * rig.bodyL[k]
	end
	if rig.fillLight then
		local want = 1.1 * clamp(gmax * 2.5, 0, 1)
		if abs(rig.fillLight.Brightness - want) > 0.01 then rig.fillLight.Brightness = want end
	end
	if rig.dirt then
		local en = gmax > 0.15
		if rig.dirt.Enabled ~= en then rig.dirt.Enabled = en end
	end
	-- water trickles under the earth
	local wv = (st.water == nil) and clamp(gmax * 3 - 0.3, 0, 1) or st.water
	for k, w in ipairs(rig.water) do
		if wv < 0.02 then
			if w.Transparency ~= 1 then w.Transparency = 1 end
		else
			local top = body * (WSPOTS[k] * sc)
			local len = (8 + 14 * (0.5 + 0.5 * sin(t * (1.3 + 0.2 * k) + k))) * sc * wv
			local th = (0.35 + 0.12 * (k % 2)) * sc
			setSize(rig, w, V3(len, th, th))
			if w.Transparency ~= 0.35 then w.Transparency = 0.35 end
			P[#P + 1] = w
			Cf[#Cf + 1] = CL.frameX(top - V3(0, len / 2, 0), V3(0, -1, 0))
		end
	end
	-- drawbridge: hang like a tongue, never through the ground
	local hinge = body * CFrame.new(0, 0, (-K.keepD / 2 - 0.3) * sc)
	local bl = K.bridgeL * sc
	local ground = base.Position.Y
	local function tipY(a)
		local dir = hinge:VectorToWorldSpace(V3(0, cos(a), -sin(a)))
		return hinge.Position.Y + bl * dir.Y
	end
	local alpha
	if st.bridgeAngle then
		alpha = rad(st.bridgeAngle)
	else
		local dl = body:VectorToObjectSpace(V3(0, -1, 0))
		local want = (dl + V3(0, 0, -0.38))
		want = V3(0, want.Y, want.Z).Unit
		local aHang = clamp(atan2(-want.Z, want.Y), 0, rad(168))
		local floorY = ground + 0.9 * sc
		if tipY(aHang) < floorY then
			local lo, hi = 0, aHang
			for _ = 1, 22 do
				local mid = (lo + hi) / 2
				if tipY(mid) < floorY then hi = mid else lo = mid end
			end
			aHang = lo
		end
		local b = (st.bridge or 0) * awake
		local flap = 0
		if b > 0 then
			flap = rad(7) * (info.bounce * 8 + (st.walk and st.walk > 0 and sin(2 * pi * (st.walk / rig.cfg.S) * 4) * 0.35 or 0))
		end
		alpha = b * aHang + b * flap
	end
	local bf = hinge * CFrame.Angles(-alpha, 0, 0)
	for k, part in ipairs(rig.bridge) do
		P[#P + 1] = part
		Cf[#Cf + 1] = bf * rig.bridgeL[k]
	end
	if rig.mouthLight then
		local want = clamp(st.bridge or 0, 0, 1) * 1.6 * awake
		if abs(rig.mouthLight.Brightness - want) > 0.01 then rig.mouthLight.Brightness = want end
	end
	-- mouth: the gate arch widens into a grin as the bridge opens
	do
		local g = ((st.grin ~= nil) and st.grin or clamp(st.bridge or 0, 0, 1)) * awake
		local gw, gr = K.gateW / 2, K.gateRect
		local rx, ry = gw * (1 + 0.24 * g), gw * (1 + 0.04 * g)
		local zf = -K.keepD / 2
		local mo = rig.mouth
		for k = 0, 7 do
			local a0, a1 = pi * k / 8, pi * (k + 1) / 8
			local c1, s1, c2, s2 = triCF(V3(0, gr, zf - 0.12), V3(cos(a0) * rx, gr + sin(a0) * ry, zf - 0.12), V3(cos(a1) * rx, gr + sin(a1) * ry, zf - 0.12), 0.2)
			local w1, w2 = mo[string.format("Arch%02d", 2 * k + 1)], mo[string.format("Arch%02d", 2 * k + 2)]
			setSize(rig, w1, s1 * sc)
			setSize(rig, w2, s2 * sc)
			P[#P + 1] = w1
			Cf[#Cf + 1] = body * (CFrame.new(c1.Position * sc) * c1.Rotation)
			P[#P + 1] = w2
			Cf[#Cf + 1] = body * (CFrame.new(c2.Position * sc) * c2.Rotation)
		end
		for k, sx in ipairs({-1, 1}) do
			local fw = rx - gw
			local f = mo["Filler" .. k]
			if fw < 0.05 then
				if f.Transparency ~= 1 then f.Transparency = 1 end
			else
				if f.Transparency ~= 0 then f.Transparency = 0 end
				setSize(rig, f, V3(fw + 0.05, gr, 0.2) * sc)
				P[#P + 1] = f
				Cf[#Cf + 1] = body * CFrame.new(sx * (gw + fw / 2) * sc, gr / 2 * sc, (zf - 0.12) * sc)
			end
			local j = mo["Jamb" .. k]
			P[#P + 1] = j
			Cf[#Cf + 1] = body * CFrame.new(sx * (rx + 1.2) * sc, gr / 2 * sc, (zf - 0.6) * sc)
		end
		for k = 0, 8 do
			local a = pi * k / 8
			local v = mo[string.format("V%02d", k)]
			local px, py = cos(a) * (rx + 1.4), sin(a) * (ry + 1.4)
			local ang = atan2(py * rx * rx, px * ry * ry)
			P[#P + 1] = v
			Cf[#Cf + 1] = body * (CFrame.new(px * sc, (gr + py) * sc, (zf - 0.7) * sc) * CFrame.Angles(0, 0, ang - pi / 2))
		end
	end
	-- brows (stone lintels): lift + tilt (+ tilt raises the inner ends)
	local brow, tilt = st.brow or 0.55, st.browTilt or 0.15
	for k, bp in ipairs(rig.browParts) do
		local sx = rig.browSide[k]
		-- asleep: the lintels are tucked flush into the wall (hidden); waking pushes them out
		local tuck = 3.2 * (1 - smooth(seg01(awake, 0.15, 0.7)))
		local pivot = CFrame.new(sx * K.eyeX * sc, (K.eyeY + K.eyeR + 3.6 + brow * 1.3 * awake) * sc, (-K.keepD / 2 - 1.2 + tuck) * sc)
		P[#P + 1] = bp
		Cf[#Cf + 1] = body * pivot * CFrame.Angles(0, 0, -sx * rad(14) * tilt * awake) * rig.browLs[k]
	end
	-- eyes
	local glow = clamp(st.eyes or 1, 0, 1) * smooth(seg01(awake, 0.25, 0.9))
	local open = 1 - clamp(st.blink or 0, 0, 1)
	local er = K.eyeR * sc
	for k, side in ipairs({"L", "R"}) do
		local sx = (k == 1) and -1 or 1
		local eyeCF = body * CFrame.new(sx * K.eyeX * sc, K.eyeY * sc, (-K.keepD / 2 - 2.0) * sc)
		local lx, ly = st.lookX or 0, st.lookY or 0
		if typeof(st.look) == "Vector3" then
			local dl = eyeCF:PointToObjectSpace(st.look)
			if dl.Magnitude > 1e-3 then
				dl = dl.Unit
				lx, ly = clamp(dl.X * 2.2, -1, 1), clamp(dl.Y * 2.2, -1, 1)
			end
		end
		local g = rig.eyes["Glow" .. side]
		local pu = rig.eyes["Pupil" .. side]
		local sh = rig.eyes["Shine" .. side]
		local oh = max(0.04, open)
		setSize(rig, g, V3(2 * er, 2 * er * oh, 0.6 * sc))
		local col = C.winOff:Lerp(C.glow, glow)
		if g.Color ~= col then g.Color = col end
		local mat = glow > 0.04 and M.Neon or M.Glass
		if g.Material ~= mat then g.Material = mat end
		local light = g:FindFirstChild("EyeLight")
		if light then
			local want = 1.3 * glow * oh
			if abs(light.Brightness - want) > 0.01 then light.Brightness = want end
		end
		P[#P + 1] = g
		Cf[#Cf + 1] = eyeCF
		local pr = er * 0.6
		setSize(rig, pu, V3(2 * pr * 0.94, 2 * pr * oh, 0.5 * sc))
		local pt = (open > 0.12 and glow > 0.1) and 0 or 1
		if pu.Transparency ~= pt then pu.Transparency = pt sh.Transparency = pt end
		local pupCF = eyeCF * CFrame.new(lx * er * 0.36, ly * er * 0.3 * oh, -0.45 * sc)
		P[#P + 1] = pu
		Cf[#Cf + 1] = pupCF
		setSize(rig, sh, V3(1.7, 1.7 * oh, 0.3) * sc)
		P[#P + 1] = sh
		Cf[#Cf + 1] = pupCF * CFrame.new(-pr * 0.42, pr * 0.42 * oh, -0.35 * sc)
	end
	-- flag (tail): wag + travelling ripple, hangs from the pole top and streams back (+Z)
	local wag = st.wag or 0
	local poleTop = V3(0, (K.tallH + K.poleH) * sc, (K.tallZ + K.tallR - 2.2) * sc)
	local n = #rig.flag
	local segL = K.flagL * sc / n
	local wagYaw = rad(st.flagYaw or 40) * (1 - wag) + wag * rad(42) * sin(2 * pi * 2.1 * t)
	local pos = poleTop + V3(0, 0, 0.5 * sc)
	for k = 1, n do
		local u = (k - 0.5) / n
		local ripple = rad(19) * sin(2 * pi * 1.1 * t - u * 8.2) * u ^ 0.6
		local lag = wag * rad(14) * sin(2 * pi * 2.1 * t - 1.3 * u) * u
		local heading = wagYaw * (1 - 0.35 * u) + ripple + lag
		local dir = V3(sin(heading), -0.04 - 0.1 * u + 0.08 * sin(2 * pi * 0.9 * t - u * 5), cos(heading)).Unit
		local h = (K.flagH - (K.flagH - 3) * u) * sc
		local center = pos + dir * segL * 0.5 - V3(0, h * 0.5, 0)
		local f = rig.flag[k]
		setSize(rig, f, V3(segL * 1.25, h, 0.35 * sc))
		local dirW = body:VectorToWorldSpace(dir)
		local zx = dirW:Cross(body.UpVector).Unit
		P[#P + 1] = f
		Cf[#Cf + 1] = CFrame.fromMatrix(body * center, dirW, zx:Cross(dirW), zx)
		pos += dir * segL
	end
	workspace:BulkMoveTo(P, Cf, Enum.BulkMoveMode.FireCFrameChanged)
	return body, info
end

------------------------------------------------------------------ helpers for the film builder
-- footfalls between walk distances d0 and d1: {leg = 1..4, d = distance at touchdown, cf = world ground CFrame (heel, toes to -Z)}
function WC.footfalls(m, d0, d1)
	local rig = getRig(m)
	local base = rig.root.CFrame
	if rig.state.heading then base = base * CFrame.Angles(0, rad(rig.state.heading), 0) end
	local out = CL.Walker.footfalls(rig.cfg, d0, d1)
	for _, f in ipairs(out) do
		local h = rig.cfg.homeL[f.leg]
		f.cf = base * CFrame.new(h.X, 0, h.Z + f.z)
		f.name = "Foot" .. f.leg
	end
	return out
end

-- a natural blink track from story time (0 open .. 1 shut)
function WC.autoBlink(t, seed)
	seed = seed or 0
	local period = 3.7
	local k = floor((t + seed) / period)
	local jitter = ((k * 0.618 + seed * 0.3) % 1) * 1.6
	local lt = (t + seed) - k * period - jitter
	if lt < 0 or lt > 0.22 then return 0 end
	return sin(pi * lt / 0.22)
end

-- drawbridge "flop" curve for u 0..1 (overshoots, bounces, settles at 1)
function WC.flop(u)
	u = clamp(u, 0, 1)
	if u < 0.45 then return smooth(u / 0.45) ^ 1.4 * 1.08 end
	local v = (u - 0.45) / 0.55
	return 1 + 0.08 * cos(v * pi * 2.5) * (1 - v) ^ 1.5
end

local function makeFlakes(folder, sc, n)
	local f = {parts = {}}
	for k = 1, n do
		local p = Instance.new("Part")
		p.Name = "Flake"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Material = M.Plaster
		p.Color = CL.WHITE
		p.Transparency = 1
		p.CastShadow = false
		local s = (0.5 + ((k * 0.618) % 1) * 0.9) * sc
		p.Size = V3(s, s * 0.35, s * 0.8)
		p.Parent = folder
		f.parts[k] = p
	end
	return f
end

-- Footfall FX that belong to the rig: a chalk-dust ring, chalk flakes shaken off the leg, and a pond footprint
-- that fills with water. walkFn(time) -> walk distance (monotonic); t = now. Objects live in opts.folder (default m.FX).
-- Call AFTER WC.pose for the same t. opts: ringDur (1.6 s), fillDelay (0.35), fillDur (2.6), flakeDur (1.3), t0, rings, prints, flakes
function WC.fx(m, walkFn, t, opts)
	opts = opts or {}
	local rig = getRig(m)
	local folder = opts.folder or m.FX
	rig.fxObjs = rig.fxObjs or {}
	local t0 = opts.t0 or 0
	local list = WC.footfalls(m, 0, walkFn(t))
	local seen = {}
	local sc = rig.sc
	local P, Cf = {}, {}
	local fd = opts.flakeDur or 1.3
	for _, f in ipairs(list) do
		local key = f.leg .. ":" .. floor(f.d * 100 + 0.5)
		seen[key] = true
		local lo, hi = t0, t
		for _ = 1, 30 do
			local mid = (lo + hi) / 2
			if walkFn(mid) < f.d then lo = mid else hi = mid end
		end
		local tl = hi
		local o = rig.fxObjs[key]
		if not o then
			o = {}
			if opts.prints ~= false then o.print = CL.footprint(folder, f.cf, sc) end
			if opts.rings ~= false then o.ring = CL.dustRing(folder, sc) end
			if opts.flakes ~= false then o.flakes = makeFlakes(folder, sc, 12) end
			rig.fxObjs[key] = o
		end
		if o.print then o.print:set((t - tl - (opts.fillDelay or 0.35)) / (opts.fillDur or 2.6)) end
		if o.ring then o.ring:set(f.cf * CFrame.new(0, 0, -8 * sc), (t - tl) / (opts.ringDur or 1.6)) end
		if o.flakes then
			local u = (t - tl) / fd
			local pts = rig.legs[f.leg].pts
			for k, fp in ipairs(o.flakes.parts) do
				if u <= 0 or u >= 1 or not pts[1] then
					if fp.Transparency ~= 1 then fp.Transparency = 1 end
				else
					local j = (k * 0.618) % 1
					local src = pts[clamp(floor((0.3 + 0.65 * j) * #pts), 1, #pts)]
					local tt = u * fd
					local drift = V3(cos(k * 2.4) * (2 + 4 * j), 0, sin(k * 2.4) * (2 + 4 * j)) * sc * tt
					local y = src.Y - 30 * sc * tt * tt
					local gy = f.cf.Position.Y + 0.2 * sc
					fp.Transparency = clamp(0.05 + 0.95 * seg01(u, 0.6, 1), 0, 1)
					P[#P + 1] = fp
					Cf[#Cf + 1] = CFrame.new(src.X + drift.X, max(gy, y), src.Z + drift.Z) * CFrame.Angles(tt * (3 + 5 * j), tt * (2 + 4 * j), k)
				end
			end
		end
	end
	if #P > 0 then workspace:BulkMoveTo(P, Cf, Enum.BulkMoveMode.FireCFrameChanged) end
	for key, o in pairs(rig.fxObjs) do
		if not seen[key] then
			if o.print then o.print.model:Destroy() end
			if o.ring then o.ring.hub:Destroy() end
			if o.flakes then for _, fp in ipairs(o.flakes.parts) do fp:Destroy() end end
			rig.fxObjs[key] = nil
		end
	end
end

-- a dust ring / pond print you place yourself (see ChalkLegs.Ring:set / Print:set)
function WC.dustRing(m, parent) return CL.dustRing(parent or m.FX, getRig(m).sc) end
function WC.footprint(m, parent, cf) return CL.footprint(parent or m.FX, cf, getRig(m).sc) end

-- convenience wrappers named in the brief
function WC.wetLeg(m, i, amount) local w = {} w[i] = amount return WC.pose(m, {wet = w}) end
function WC.redrawLeg(m, i, amount) local w = {} w[i] = amount return WC.pose(m, {redraw = w}) end

-- ParticleEmitters in the rig, so a director can set TimeScale for slow capture
function WC.emitters(m)
	local out = {}
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("ParticleEmitter") then out[#out + 1] = d end
	end
	return out
end

return WC
