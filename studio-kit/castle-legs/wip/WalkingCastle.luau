-- WalkingCastle (Claude model builder, "I Drew Legs on the Castle", 12-13)
-- A storybook stone castle that stands up and walks on four chalk-drawn legs. Needs ChalkLegs as a sibling ModuleScript.
--   local WC = require(game.ReplicatedStorage.WalkingCastle)
--   local m = WC.build(1)                       -- unparented Model, Root at ground centre, faces local -Z
--   m:PivotTo(CFrame.new(x, groundY, z) * CFrame.Angles(0, yaw, 0)); m.Parent = workspace
--   WC.pose(m, {draw = 1, stand = 1, walk = 40, t = storyTime, eyes = 1, wag = 1, bridge = 1})
-- pose() updates only the controls you pass; the rest keep their last values (stored as model attributes).
-- Everything is a pure function of the controls: scrub, rewind, jump.

local WC = {}
WC.VERSION = "wc-m1"
local CL = require(script.Parent:WaitForChild("ChalkLegs"))
WC.ChalkLegs = CL
WC.STAND_CUES = CL.STAND_CUES

local V3 = Vector3.new
local abs, sin, cos, pi, sqrt, floor, max, min, clamp = math.abs, math.sin, math.cos, math.pi, math.sqrt, math.floor, math.max, math.min, math.clamp
local rad, atan2 = math.rad, math.atan2
local smooth, seg01, lerp = CL.smooth, CL.seg01, CL.lerp
local UP = Vector3.yAxis

-- colours / materials
local C = {
	stone = Color3.fromRGB(255, 244, 224), trim = Color3.fromRGB(243, 235, 214), base = Color3.fromRGB(198, 183, 158),
	frame = Color3.fromRGB(206, 190, 162), roof = Color3.fromRGB(38, 74, 196), gold = Color3.fromRGB(236, 184, 58),
	wood = Color3.fromRGB(128, 84, 48), woodDark = Color3.fromRGB(88, 56, 34), dark = Color3.fromRGB(40, 30, 26),
	red = Color3.fromRGB(204, 30, 40), carpet = Color3.fromRGB(184, 32, 46), glow = Color3.fromRGB(255, 194, 72),
	winOff = Color3.fromRGB(70, 58, 48), pupil = Color3.fromRGB(26, 15, 8), floor = Color3.fromRGB(176, 160, 136),
}
WC.COLORS = C
local M = Enum.Material
WC.STONE_VARIANT = "CL_Stone"

-- layout at scale 1 (studs). Body frame: origin at the keep's base centre (= hip height), facing -Z.
local K = {
	keepW = 80, keepD = 64, keepH = 62, slab = 8,
	towerX = 44, towerZ = 32, towerR = 12, towerH = 66, coneH = 22, coneR = 15,
	tallZ = 16, tallR = 11, tallH = 100,
	gateW = 18, gateRect = 17, bridgeL = 26,
	eyeX = 14.5, eyeY = 35, eyeR = 6.8,
	winY = 46, poleH = 20, flagL = 46, flagH = 14,
	L = 120, legR = 3.5,
}
WC.LAYOUT = K

------------------------------------------------------------------ build helpers
local function newCtx(sc, folder)
	return {sc = sc, folder = folder}
end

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

local function vcyl(ctx, r, h, pos, color, mat, name) -- vertical cylinder
	return part(ctx, "Cylinder", V3(h, 2 * r, 2 * r), CFrame.new(pos) * CFrame.Angles(0, 0, pi / 2), color, mat, name)
end

local function zdisc(ctx, r, th, pos, color, mat, name) -- disc facing -Z
	return part(ctx, "Cylinder", V3(th, 2 * r, 2 * r), CFrame.new(pos) * CFrame.Angles(0, pi / 2, 0), color, mat, name)
end

-- triangle from two wedges (unscaled points)
local function tri(ctx, a, b, c, th, color, mat, name)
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
	part(ctx, "Wedge", V3(th, height, abs(ab:Dot(back))), CFrame.fromMatrix((a + b) / 2, right, up, back), color, mat, name)
	part(ctx, "Wedge", V3(th, height, abs(ac:Dot(back))), CFrame.fromMatrix((a + c) / 2, -right, up, -back), color, mat, name)
end

local function cone(ctx, center, r, h, n, color, mat, name)
	local apex = center + V3(0, h, 0)
	for k = 0, n - 1 do
		local a0, a1 = 2 * pi * k / n, 2 * pi * (k + 1) / n
		local p0 = center + V3(cos(a0) * r, 0, sin(a0) * r)
		local p1 = center + V3(cos(a1) * r, 0, sin(a1) * r)
		-- push the facet out by half its thickness so the outside face sits on the true cone
		local mid = (p0 + p1) / 2
		local out = V3(mid.X - center.X, 0, mid.Z - center.Z).Unit
		local nrm = (out * h + V3(0, r, 0)).Unit
		local o = nrm * 0.35
		tri(ctx, apex + o, p0 + o, p1 + o, 0.7, color, mat, name)
	end
	-- underside disc so the eaves never show sky through
	vcyl(ctx, r * 0.97, 0.6, center + V3(0, 0.3, 0), C.woodDark, M.WoodPlanks, name .. "Eave")
end

local function ringOf(ctx, center, r, y, n, size, color, mat, name, skip)
	for k = 0, n - 1 do
		local a = 2 * pi * (k + 0.5) / n
		if not (skip and skip(a)) then
			local pos = center + V3(cos(a) * r, y, sin(a) * r)
			part(ctx, "Block", size, CFrame.new(pos) * CFrame.Angles(0, -a + pi / 2, 0), color, mat, name)
		end
	end
end

-- polygonal stone tower (keeps the stone courses level, unlike a cylinder part); faces centred on angle 2*pi*k/n
local function prism(ctx, center, R, y0, h, n, color, mat, name, coreColor)
	local ap = R * cos(pi / n)
	local w = 2 * R * sin(pi / n) + 0.05
	local th = 2.4
	for k = 0, n - 1 do
		local a = 2 * pi * k / n
		local nrm = V3(cos(a), 0, sin(a))
		local pos = center + nrm * (ap - th / 2) + V3(0, y0 + h / 2, 0)
		part(ctx, "Block", V3(w, h, th), CFrame.lookAt(pos, pos + nrm), color, mat, name)
	end
	vcyl(ctx, ap - th + 0.3, h, center + V3(0, y0 + h / 2, 0), coreColor or C.base, M.Slate, name .. "Core")
	return ap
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
	local ctx = newCtx(sc, bodyF)
	ctx.stoneVariant = hasStone and WC.STONE_VARIANT or nil
	local S, T, B = C.stone, C.trim, C.base
	local stoneM, trimM = M.Brick, M.Limestone
	local hw, hd, H = K.keepW / 2, K.keepD / 2, K.keepH
	local zf = -hd -- front face
	local sl = K.slab
	local gw = K.gateW / 2
	local gr = K.gateRect

	-- keep: main block behind the front slab, then the slab around the gate
	part(ctx, "Block", V3(K.keepW, H, K.keepD - sl), CFrame.new(0, H / 2, (zf + sl + hd) / 2), S, stoneM, "Keep")
	part(ctx, "Block", V3(hw - gw, H, sl), CFrame.new(-(gw + (hw - gw) / 2), H / 2, zf + sl / 2), S, stoneM, "SlabL")
	part(ctx, "Block", V3(hw - gw, H, sl), CFrame.new(gw + (hw - gw) / 2, H / 2, zf + sl / 2), S, stoneM, "SlabR")
	part(ctx, "Block", V3(K.gateW, H - gr, sl), CFrame.new(0, gr + (H - gr) / 2, zf + sl / 2), S, stoneM, "SlabTop")
	-- the mouth: dark recess, arched top painted with a dark fan, stone voussoirs around it
	part(ctx, "Block", V3(K.gateW, gr, 0.4), CFrame.new(0, gr / 2, zf + sl - 0.2), C.dark, M.Slate, "MouthBack")
	for k = 0, 7 do
		local a0, a1 = pi * k / 8, pi * (k + 1) / 8
		tri(ctx, V3(0, gr, zf - 0.12), V3(cos(a0) * gw, gr + sin(a0) * gw, zf - 0.12), V3(cos(a1) * gw, gr + sin(a1) * gw, zf - 0.12), 0.2, C.dark, M.Slate, "MouthArch")
	end
	for k = 0, 8 do
		local a = pi * k / 8
		local rr = gw + 1.4
		part(ctx, "Block", V3(2.6, 3.2, 1.6), CFrame.new(cos(a) * rr, gr + sin(a) * rr, zf - 0.7) * CFrame.Angles(0, 0, a - pi / 2), T, trimM, "Voussoir")
	end
	for _, sx in ipairs({-1, 1}) do
		part(ctx, "Block", V3(2.4, gr, 1.4), CFrame.new(sx * (gw + 1.2), gr / 2, zf - 0.6), T, trimM, "Jamb")
	end
	local mouthLight = Instance.new("PointLight")
	mouthLight.Name = "MouthLight"
	mouthLight.Color = Color3.fromRGB(255, 170, 90)
	mouthLight.Range = 22 * sc
	mouthLight.Brightness = 0
	mouthLight.Shadows = false
	mouthLight.Parent = bodyF.MouthBack

	-- plinth, cornice, parapet
	part(ctx, "Block", V3(K.keepW + 4, 3, K.keepD - sl + 2), CFrame.new(0, 1.5, (zf + sl + hd) / 2 + 1), B, stoneM, "Plinth")
	for _, sx in ipairs({-1, 1}) do
		part(ctx, "Block", V3(hw - gw - 2.6, 3, 2), CFrame.new(sx * (gw + 2.6 + (hw - gw - 2.6) / 2), 1.5, zf - 0.8), B, stoneM, "PlinthF")
	end
	part(ctx, "Block", V3(K.keepW + 2.5, 2.2, K.keepD + 2.5), CFrame.new(0, H - 1.1, 0), T, trimM, "Cornice")
	for x = -28, 28, 8 do
		part(ctx, "Block", V3(4.4, 5.5, 3), CFrame.new(x, H + 2.75, zf + 1.2), S, stoneM, "Merlon")
		part(ctx, "Block", V3(4.4, 5.5, 3), CFrame.new(x, H + 2.75, hd - 1.2), S, stoneM, "Merlon")
	end
	for z = -16, 16, 8 do
		part(ctx, "Block", V3(3, 5.5, 4.4), CFrame.new(-hw + 1.2, H + 2.75, z), S, stoneM, "Merlon")
		part(ctx, "Block", V3(3, 5.5, 4.4), CFrame.new(hw - 1.2, H + 2.75, z), S, stoneM, "Merlon")
	end
	part(ctx, "Block", V3(K.keepW - 6, 0.6, K.keepD - 6), CFrame.new(0, H + 0.3, 0), C.floor, M.Slate, "RoofWalk")
	-- side + back windows (dark slits with trim sills)
	for _, sx in ipairs({-1, 1}) do
		for _, z in ipairs({-12, 4, 20}) do
			part(ctx, "Block", V3(0.6, 9, 3), CFrame.new(sx * (hw + 0.2), 34, z), C.dark, M.Slate, "Slit")
			part(ctx, "Block", V3(1.4, 1.2, 4.6), CFrame.new(sx * (hw + 0.5), 29, z), T, trimM, "Sill")
		end
	end
	for _, x in ipairs({-20, 20}) do
		part(ctx, "Block", V3(3, 9, 0.6), CFrame.new(x, 34, hd + 0.2), C.dark, M.Slate, "Slit")
		part(ctx, "Block", V3(4.6, 1.2, 1.4), CFrame.new(x, 29, hd + 0.5), T, trimM, "Sill")
	end

	-- corner towers with blue cone roofs
	for _, sz in ipairs({-1, 1}) do
		for _, sx in ipairs({-1, 1}) do
			local c = V3(sx * K.towerX, 0, sz * K.towerZ)
			prism(ctx, c, K.towerR, 0, K.towerH, 16, S, stoneM, "Tower")
			vcyl(ctx, K.towerR + 1, 3, c + V3(0, 1.5, 0), B, stoneM, "TowerPlinth")
			vcyl(ctx, K.towerR + 1.5, 4, c + V3(0, K.towerH - 2, 0), T, trimM, "Corbel")
			vcyl(ctx, K.towerR + 0.7, 1.4, c + V3(0, K.towerH - 6.5, 0), T, trimM, "Band")
			cone(ctx, c + V3(0, K.towerH, 0), K.coneR, K.coneH, 14, C.roof, M.ClayRoofTiles, "Cone")
			part(ctx, "Ball", V3(3.2, 3.2, 3.2), CFrame.new(c + V3(0, K.towerH + K.coneH + 0.6, 0)), C.gold, M.Foil, "Finial")
			-- windows on the outward faces
			local a = atan2(sz, sx)
			for _, wy in ipairs({24, 48}) do
				for _, da in ipairs({-pi / 4, pi / 4}) do
					local aa = a + da
					local ap = K.towerR * cos(pi / 16)
					local pos = c + V3(cos(aa) * (ap + 0.1), wy, sin(aa) * (ap + 0.1))
					part(ctx, "Block", V3(2.6, 7.5, 0.6), CFrame.new(pos) * CFrame.Angles(0, -aa + pi / 2, 0), C.dark, M.Slate, "Slit")
					part(ctx, "Block", V3(4.2, 1.1, 1.4), CFrame.new(pos - V3(0, 4.2, 0)) * CFrame.Angles(0, -aa + pi / 2, 0), T, trimM, "Sill")
				end
			end
		end
	end

	-- the tallest tower (back centre): crenellated top where the kid rides, flag pole (the tail)
	local tc = V3(0, 0, K.tallZ)
	prism(ctx, tc, K.tallR, H - 2, K.tallH - H + 2, 16, S, stoneM, "TallTower")
	vcyl(ctx, K.tallR + 1.2, 2.2, tc + V3(0, H + 1.1, 0), T, trimM, "TallPlinth")
	vcyl(ctx, K.tallR + 1.4, 3, tc + V3(0, K.tallH - 1.5, 0), T, trimM, "TallCorbel")
	local floorP = vcyl(ctx, K.tallR + 0.6, 0.5, tc + V3(0, K.tallH + 0.25, 0), C.floor, M.Slate, "TallFloor")
	ringOf(ctx, tc, K.tallR + 0.5, K.tallH + 2.6, 10, V3(3.6, 5.2, 2.2), S, stoneM, "TallMerlon")
	for _, wy in ipairs({78, 90}) do
		for _, ang in ipairs({-pi / 2 - pi / 4, -pi / 2 + pi / 4, 0, pi}) do
			local ap = K.tallR * cos(pi / 16)
			local pos = tc + V3(cos(ang) * (ap + 0.1), wy, sin(ang) * (ap + 0.1))
			part(ctx, "Block", V3(2.8, 7, 0.6), CFrame.new(pos) * CFrame.Angles(0, -ang + pi / 2, 0), C.dark, M.Slate, "Slit")
		end
	end
	local poleZ = K.tallZ + K.tallR - 2.2
	part(ctx, "Cylinder", V3(K.poleH + 1, 1.1, 1.1), CFrame.new(0, K.tallH + K.poleH / 2, poleZ) * CFrame.Angles(0, 0, pi / 2), C.woodDark, M.Wood, "FlagPole")
	part(ctx, "Ball", V3(2.4, 2.4, 2.4), CFrame.new(0, K.tallH + K.poleH + 1, poleZ), C.gold, M.Foil, "PoleFinial")
	local tt = Instance.new("Attachment")
	tt.Name = "TowerTop"
	tt.CFrame = CFrame.Angles(0, 0, -pi / 2) * CFrame.new(0, 0.25 * sc, -2 * sc)
	tt.Parent = floorP

	-- eye frames (stone rings) + brows; the glowing windows themselves are posed parts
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
	kw.CFrame = CFrame.new(0, 0.7 * sc, 0.6 * sc) -- on the balcony floor, just in front of the window, facing out (-Z)
	kw.Parent = balcony

	-- brows (posed: they tilt with the mood)
	local browF = Instance.new("Model")
	browF.Name = "Brows"
	browF.Parent = m
	local bctx = newCtx(sc, browF)
	for _, sx in ipairs({-1, 1}) do
		part(bctx, "Block", V3(11, 1.8, 2.4), CFrame.new(sx * K.eyeX, K.eyeY + K.eyeR + 3.4, zf - 1.1), T, trimM, sx < 0 and "BrowL" or "BrowR")
	end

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
		local sm = Instance.new("SpecialMesh")
		sm.MeshType = Enum.MeshType.Sphere
		sm.Parent = g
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
		p.CastShadow = false
		p.Parent = eyeF
		local h = p:Clone()
		h.Name = "Shine" .. side
		h.Material = M.Neon
		h.Color = Color3.fromRGB(255, 252, 240)
		h.Parent = eyeF
	end

	-- drawbridge = mouth + tongue (red carpet inside). Built in the hinge frame: +Y up the closed bridge, -Z out of the wall.
	local brF = Instance.new("Model")
	brF.Name = "Bridge"
	brF.Parent = m
	local rctx = newCtx(sc, brF)
	local bl = K.bridgeL
	local bw = (K.gateW + 0.6) / 2
	local rectH = bl - bw
	local plank = part(rctx, "Block", V3(2 * bw, rectH, 1.8), CFrame.new(0, rectH / 2, -1.2), C.wood, M.WoodPlanks, "Plank")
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
	bt.Parent = plank
	local bfo = Instance.new("Attachment")
	bfo.Name = "BridgeFoot"
	bfo.CFrame = CFrame.new(0, (rectH / 2 + bw - 1) * sc, 0.9 * sc)
	bfo.Parent = plank

	-- the flag (tail): strips posed every frame
	local flagF = Instance.new("Model")
	flagF.Name = "Flag"
	flagF.Parent = m
	for k = 1, 20 do
		local f = Instance.new("Part")
		f.Name = string.format("F%02d", k)
		f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch = true, false, false, false
		f.Material = M.Fabric
		f.Color = C.red
		f.Size = V3(1, 1, 0.35 * sc)
		f.Parent = flagF
	end

	-- chalk legs: the top of each line is drawn on the corner tower's outer face, from 15 studs up down to the base
	local legF = Instance.new("Model")
	legF.Name = "Legs"
	legF.Parent = m
	local r = K.legR * sc
	local style = {color = CL.WHITE, material = M.Plaster, variant = CL.CHALK_VARIANT}
	local hips, homes = {}, {}
	local idx = 0
	for _, sz in ipairs({-1, 1}) do
		for _, sx in ipairs({-1, 1}) do
			idx += 1
			local c = V3(sx * K.towerX, 0, sz * K.towerZ)
			local nrm = V3(sx, 0, sz).Unit
			local hip = (c + nrm * (K.towerR * cos(pi / 16) + K.legR * 0.35)) * sc
			hips[idx] = hip
			homes[idx] = V3(hip.X * 1.04, 0, hip.Z)
			CL.newLeg(legF, {
				i = idx, hipL = hip, topL = hip + V3(0, 15 * sc, 0), l1 = K.L / 2 * sc, l2 = K.L / 2 * sc, r = r,
				seed = 3.7 + idx * 11.3, n = 16, lite = false, dust = 9, footW = 2.5 * r, footL = 5.2 * r,
			}, style)
		end
	end
	local L = K.L * sc
	local cfg = {
		l1 = L / 2, l2 = L / 2, r = r, standH = 0.94 * L, S = 0.5 * L, w = 0.24, lift = 0.17 * L,
		depth = abs(hips[3].Z - hips[1].Z), width = abs(hips[2].X - hips[1].X), sag = 0.03 * L, thump = 0.02 * L,
		breathe = 0.004 * L, shakeAmt = 1, sitBackH = 0.42, sitTilt = 22, sitReach = 0.88, tipFrontH = 0.17, tipBackH = 0.5, tipReach = 0.88,
	}
	for k, v in pairs(cfg) do m:SetAttribute("cfg_" .. k, v) end
	for i = 1, 4 do
		m:SetAttribute("hip" .. i, hips[i])
		m:SetAttribute("home" .. i, homes[i])
	end
	CL.glow(legF, m)
	local fx = Instance.new("Folder")
	fx.Name = "FX"
	fx.Parent = m
	WC.pose(m, {draw = 0, stand = 0, walk = 0, t = 0, eyes = 0, blink = 0, bridge = 0, wag = 0, sit = 0, tip = 0, wobble = 0, brow = 0.4})
	return m
end

------------------------------------------------------------------ rig cache (rebuilt from instances: clones + client copies work)
local rigs = setmetatable({}, {__mode = "k"})
local STATE_KEYS = {"draw", "stand", "walk", "stop", "sit", "tip", "wobble", "t", "eyes", "blink", "lookX", "lookY", "bridge", "bridgeAngle", "wag", "brow", "dust", "heading", "look", "flagYaw"}

local function getRig(m)
	local rig = rigs[m]
	if rig then return rig end
	rig = {model = m, sc = m:GetAttribute("Scale") or 1, root = m.Root, body = {}, bodyL = {}, bridge = {}, bridgeL = {}, legs = {}, P = {}, Cf = {}}
	rig.cfg = CL.readCfg(m)
	for _, p in ipairs(m.Body:GetChildren()) do
		if p:IsA("BasePart") then
			table.insert(rig.body, p)
			table.insert(rig.bodyL, p:GetAttribute("L"))
		end
	end
	for _, p in ipairs(m.Bridge:GetChildren()) do
		if p:IsA("BasePart") then
			table.insert(rig.bridge, p)
			table.insert(rig.bridgeL, p:GetAttribute("L"))
		end
	end
	rig.brows = {m.Brows.BrowL, m.Brows.BrowR}
	rig.browL = {m.Brows.BrowL:GetAttribute("L"), m.Brows.BrowR:GetAttribute("L")}
	rig.eyes = m.Eyes
	rig.flag = {}
	for k = 1, 20 do rig.flag[k] = m.Flag[string.format("F%02d", k)] end
	for i = 1, 4 do rig.legs[i] = CL.wrapLeg(m.Legs["Leg" .. i]) end
	rig.mouthLight = m.Body.MouthBack:FindFirstChild("MouthLight")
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

local DRAW_ORDER = {0, 1, 3, 2} -- front-left, front-right, back-right, back-left

------------------------------------------------------------------ pose
-- Controls (all optional, all persist):
--  draw 0..1     four short white lines appear on the tower bases, one after another (front pair first)
--  stand 0..1    the rise (see WC.STAND_CUES for the ground-shake beats)
--  walk studs    distance walked along local -Z (forward); footfalls via WC.footfalls
--  stop 0..1     after a walk: the feet square up under the body (one small step each)
--  sit 0..1      dog sit: front feet step forward, back legs fold, body tips back, plop
--  tip 0..1      play-bow for the king's slide (front low; open the bridge and it lands on the ground as a ramp)
--  wobble 0..1   unsteady sway (uses t)
--  wet {a,b,c,d} per-leg 0..1: lower half thins, greys and drips; the corner sags
--  redraw {..}   per-leg 0..1: a new stroke twice as thick is drawn over the leg from the top down
--  eyes 0..1 glow, blink 0..1, lookX/lookY -1..1 or look = world Vector3, brow -1..1 (sad .. happy-raised)
--  bridge 0..1   drawbridge opens (hangs like a tongue; rests on the ground when low); bridgeAngle (deg) overrides
--  wag 0..1      flag (tail) wag strength; the flag always ripples with t
--  t             story time in seconds (flag, breathing, wobble, drips)
--  dust 0..1     chalk-dust fall strength (ParticleEmitters; set their TimeScale for slow capture)
--  heading deg   turn the walk line about the Root
function WC.pose(m, p)
	local rig = getRig(m)
	local st = rig.state
	if p then
		for k, v in pairs(p) do
			if k == "wet" or k == "redraw" then
				for i = 1, 4 do
					if v[i] ~= nil then st[k][i] = v[i] m:SetAttribute("P_" .. k .. i, v[i]) end
				end
			else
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
	-- legs
	for i = 1, 4 do
		rig.legs[i]:solve({
			body = body, foot = base * feetL[i], bend = rot * bendL[i], grow = grow[i],
			draw = seg01(st.draw or 1, DRAW_ORDER[i] * 0.25, DRAW_ORDER[i] * 0.25 + 0.25),
			wet = st.wet[i], redraw = st.redraw[i], t = t, dust = st.dust,
		}, P, Cf)
	end
	-- rigid body
	for k, part in ipairs(rig.body) do
		P[#P + 1] = part
		Cf[#Cf + 1] = body * rig.bodyL[k]
	end
	-- drawbridge: hang like a tongue, never through the ground
	local K_ = K
	local hingeL = CFrame.new(0, 0, (-K_.keepD / 2 - 0.3) * sc)
	local hinge = body * hingeL
	local bl = K_.bridgeL * sc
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
		local b = st.bridge or 0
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
		local want = clamp(st.bridge or 0, 0, 1) * 1.6
		if abs(rig.mouthLight.Brightness - want) > 0.01 then rig.mouthLight.Brightness = want end
	end
	-- brows
	local brow = st.brow or 0.4
	for k, b in ipairs(rig.brows) do
		local side = (k == 1) and 1 or -1
		P[#P + 1] = b
		Cf[#Cf + 1] = body * rig.browL[k] * CFrame.new(0, brow * 1.1 * sc, 0) * CFrame.Angles(0, 0, side * rad(11) * brow)
	end
	-- eyes
	local glow = clamp(st.eyes or 1, 0, 1)
	local open = 1 - clamp(st.blink or 0, 0, 1)
	local er = K_.eyeR * sc
	for k, side in ipairs({"L", "R"}) do
		local sx = (k == 1) and -1 or 1
		local eyeCF = body * CFrame.new(sx * K_.eyeX * sc, K_.eyeY * sc, (-K_.keepD / 2 - 2.0) * sc)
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
		local gs = V3(2 * er, 2 * er * oh, 0.6 * sc)
		if (g.Size - gs).Magnitude > 0.01 then g.Size = gs end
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
		local ps = V3(2 * pr * 0.94, 2 * pr * oh, 0.5 * sc)
		if (pu.Size - ps).Magnitude > 0.01 then pu.Size = ps end
		local pt = (open > 0.12 and glow > 0.1) and 0 or 1
		if pu.Transparency ~= pt then pu.Transparency = pt sh.Transparency = pt end
		local pupCF = eyeCF * CFrame.new(lx * er * 0.42, ly * er * 0.36 * oh, -0.45 * sc)
		P[#P + 1] = pu
		Cf[#Cf + 1] = pupCF
		local ss = V3(1.7, 1.7 * oh, 0.3) * sc
		if (sh.Size - ss).Magnitude > 0.01 then sh.Size = ss end
		P[#P + 1] = sh
		Cf[#Cf + 1] = pupCF * CFrame.new(-pr * 0.42, pr * 0.42 * oh, -0.35 * sc)
	end
	-- flag (tail): wag + travelling ripple, hangs from the pole top and streams back (+Z)
	local wag = st.wag or 0
	local poleTop = V3(0, (K_.tallH + K_.poleH) * sc, (K_.tallZ + K_.tallR - 2.2) * sc)
	local n = #rig.flag
	local segL = K_.flagL * sc / n
	local wagYaw = rad(st.flagYaw or 32) * (1 - wag) + wag * rad(42) * sin(2 * pi * 2.1 * t)
	local pos = poleTop + V3(0, 0, 0.5 * sc)
	local heading = 0
	for k = 1, n do
		local u = (k - 0.5) / n
		local ripple = rad(13) * sin(2 * pi * 1.25 * t - u * 7.4) * u ^ 0.7
		local lag = wag * rad(14) * sin(2 * pi * 2.1 * t - 1.3 * u) * u
		heading = wagYaw * (1 - 0.35 * u) + ripple + lag
		local dir = V3(sin(heading), -0.05 - 0.12 * u, cos(heading)).Unit
		local h = (K_.flagH - (K_.flagH - 3) * u) * sc
		local center = pos + dir * segL * 0.5 - V3(0, h * 0.5, 0)
		local f = rig.flag[k]
		local fs = V3(segL * 1.25, h, 0.35 * sc)
		if (f.Size - fs).Magnitude > 0.01 then f.Size = fs end
		local dirW = body:VectorToWorldSpace(dir)
		P[#P + 1] = f
		local zx = dirW:Cross(body.UpVector).Unit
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
	local local_ = (t + seed) - k * period - jitter
	if local_ < 0 or local_ > 0.22 then return 0 end
	return sin(pi * local_ / 0.22)
end

-- drawbridge "flop" curve for u 0..1 (overshoots, bounces, settles at 1)
function WC.flop(u)
	u = clamp(u, 0, 1)
	if u < 0.45 then return smooth(u / 0.45) ^ 1.4 * 1.08 end
	local v = (u - 0.45) / 0.55
	return 1 + 0.08 * cos(v * pi * 2.5) * (1 - v) ^ 1.5
end

-- Footfall FX that belong to the rig: a chalk-dust ring and a pond footprint that fills with water.
-- walkFn(time) -> walk distance (monotonic); t = now. fx objects live in folder (default m.FX).
-- opts: ringDur (1.6 s), fillDelay (0.35 s), fillDur (2.6 s), t0 (walk start time), rings, prints (booleans)
function WC.fx(m, walkFn, t, opts)
	opts = opts or {}
	local rig = getRig(m)
	local folder = opts.folder or m.FX
	rig.fxObjs = rig.fxObjs or {}
	local t0 = opts.t0 or 0
	local dNow = walkFn(t)
	local list = WC.footfalls(m, 0, dNow)
	local seen = {}
	for _, f in ipairs(list) do
		local key = f.leg .. ":" .. floor(f.d * 100 + 0.5)
		seen[key] = true
		-- invert the walk to find the touchdown time
		local lo, hi = t0, t
		for _ = 1, 30 do
			local mid = (lo + hi) / 2
			if walkFn(mid) < f.d then lo = mid else hi = mid end
		end
		local tl = hi
		local o = rig.fxObjs[key]
		if not o then
			o = {}
			if opts.prints ~= false then o.print = CL.footprint(folder, f.cf, rig.sc) end
			if opts.rings ~= false then o.ring = CL.dustRing(folder, rig.sc) end
			rig.fxObjs[key] = o
		end
		if o.print then o.print:set((t - tl - (opts.fillDelay or 0.35)) / (opts.fillDur or 2.6)) end
		if o.ring then o.ring:set(f.cf * CFrame.new(0, 0, -8 * rig.sc), (t - tl) / (opts.ringDur or 1.6)) end
	end
	for key, o in pairs(rig.fxObjs) do
		if not seen[key] then
			if o.print then o.print.model:Destroy() end
			if o.ring then o.ring.hub:Destroy() end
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
