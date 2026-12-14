-- ChalkLion (Claude model builder, "I Drew Legs on the Castle", 12-14)
-- A wagon-sized lion drawn in thick gold chalk lines with a scribble mane: a living drawing.
-- Needs ChalkLegs as a sibling ModuleScript (uses its chalk Line renderer).
--   local Lion = require(game.ReplicatedStorage.ChalkLion)
--   local m = Lion.build(1)            -- unparented Model, Root on the ground under the body, faces local -Z
--   m:PivotTo(cf); m.Parent = workspace
--   Lion.pose(m, {t = storyTime, charge = 0, lookUp = 0, cower = 0, draw = 1})
-- Controls (all persist, all scrubbable):
--   t        story time (breathing, mane shimmer, tail sway, trembling)
--   draw     0..1 the prince draws it: outline, legs, head, mane, tail appear in order
--   charge   studs run along local -Z (gallop driven by distance; feet never slide)
--   lookUp   0..1 head tips back; use Lion.steps(u) to get "up, and up, and up" in three eased steps
--   cower    0..1 crouch low, head down, ears flat, tail tucked, trembling, a little smaller (a scared kitten)
--   roar     0..1 mouth opens wide, mane puffs
--   fill     0..1 faint gold body fill (default 0.35), glow 0..1 (Highlight strength, default 1)
--   heading  degrees, turns the charge line
-- Sizes at scale 1: body 17 long, shoulder 9.6 high, head top 12.5, tail 8 (a wagon is about 12 x 6 x 6). Kid = 5.

local Lion = {}
Lion.VERSION = "lion-m3"
local CL = require(script.Parent:WaitForChild("ChalkLegs"))
local V3 = Vector3.new
local sin, cos, pi, abs, max, min, clamp, floor, sqrt = math.sin, math.cos, math.pi, math.abs, math.max, math.min, math.clamp, math.floor, math.sqrt
local rad, noise = math.rad, math.noise
local smooth, smoother, seg01, lerp = CL.smooth, CL.smoother, CL.seg01, CL.lerp

Lion.GOLD = Color3.fromRGB(255, 194, 52)
Lion.GOLD_DEEP = Color3.fromRGB(236, 150, 34)

-- strokes: name, segments, radius, draw order slot (0..1 start)
-- strokes: name, segments, core radius, draw slot, extra scribble strokes around the core
local STROKES = {
	{"SpineL", 10, 0.42, 0.00, 2}, {"SpineR", 10, 0.42, 0.02, 2}, {"BellyL", 8, 0.38, 0.06, 2}, {"BellyR", 8, 0.38, 0.08, 2},
	{"ChestL", 5, 0.38, 0.10, 2}, {"ChestR", 5, 0.38, 0.11, 2}, {"RumpL", 5, 0.38, 0.12, 2}, {"RumpR", 5, 0.38, 0.13, 2},
	{"Ring1", 14, 0.32, 0.16, 1}, {"Ring2", 14, 0.32, 0.18, 1}, {"Ring3", 14, 0.32, 0.20, 1},
	{"Leg1", 8, 0.42, 0.24, 2}, {"Leg2", 8, 0.42, 0.27, 2}, {"Leg3", 8, 0.42, 0.30, 2}, {"Leg4", 8, 0.42, 0.33, 2},
	{"Paw1", 6, 0.32, 0.36}, {"Paw2", 6, 0.32, 0.37}, {"Paw3", 6, 0.32, 0.38}, {"Paw4", 6, 0.32, 0.39},
	{"Face", 16, 0.36, 0.44, 1}, {"EarL", 6, 0.32, 0.50}, {"EarR", 6, 0.32, 0.51}, {"Nose", 4, 0.3, 0.53},
	{"Mouth", 6, 0.28, 0.55}, {"BrowL", 3, 0.26, 0.56}, {"BrowR", 3, 0.26, 0.57},
	{"Mane", 56, 0.36, 0.60}, {"Mane2", 40, 0.3, 0.70}, {"Tail", 10, 0.32, 0.80, 2}, {"Tuft", 18, 0.3, 0.88},
}
Lion.STROKES = STROKES

function Lion.build(scale)
	local sc = scale or 1
	CL.ensureVariants()
	local m = Instance.new("Model")
	m.Name = "ChalkLion"
	m:SetAttribute("Scale", sc)
	pcall(function() m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic end)
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
	root.Transparency = 1
	root.Size = V3(2, 0.4, 2)
	root.Parent = m
	m.PrimaryPart = root
	local lines = Instance.new("Model")
	lines.Name = "Lines"
	lines.Parent = m
	local style = {color = Lion.GOLD, material = Enum.Material.Salt, variant = CL.CHALK_VARIANT}
	for _, s in ipairs(STROKES) do
		CL.newLine(lines, s[1], s[2], style)
		for k = 1, (s[5] or 0) do CL.newLine(lines, s[1] .. "_s" .. k, max(4, floor(s[2] * 0.7)), style) end
	end
	-- eyes: dark gold dots with a bright glint
	local eyes = Instance.new("Model")
	eyes.Name = "Eyes"
	eyes.Parent = m
	for _, n in ipairs({"EyeL", "EyeR", "GlintL", "GlintR"}) do
		local p = CL.mk(Enum.PartType.Ball, {color = n:sub(1, 3) == "Eye" and Color3.fromRGB(34, 20, 8) or Color3.fromRGB(255, 250, 220), material = Enum.Material.Neon, shadow = false}, n)
		p.Transparency = 0
		p.Parent = eyes
	end
	-- faint gold fill so it reads as a body from every angle
	local fill = Instance.new("Model")
	fill.Name = "Fill"
	fill.Parent = m
	for _, n in ipairs({"Torso", "Head"}) do
		local p = CL.mk(Enum.PartType.Block, {color = Lion.GOLD, material = Enum.Material.Neon, shadow = false}, n)
		Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
		p.Parent = fill
	end
	-- attachments
	local att = CL.mk(Enum.PartType.Block, {shadow = false}, "Anchors")
	att.Size = V3(0.2, 0.2, 0.2)
	for _, n in ipairs({"Head", "Mouth", "Back", "Paw1", "Paw2", "Paw3", "Paw4", "TailTip"}) do
		local a = Instance.new("Attachment")
		a.Name = n
		a.Parent = att
	end
	att.Parent = m
	CL.glow(lines, m, 0.75, 0.45, Lion.GOLD, Color3.fromRGB(176, 104, 28))
	Lion.pose(m, {t = 0, draw = 1, charge = 0, lookUp = 0, cower = 0, roar = 0, fill = 0, glow = 1, rings = false})
	return m
end

local rigs = setmetatable({}, {__mode = "k"})
local KEYS = {"t", "draw", "charge", "lookUp", "cower", "roar", "fill", "glow", "heading", "rings"}
local function getRig(m)
	local r = rigs[m]
	if r then return r end
	r = {sc = m:GetAttribute("Scale") or 1, root = m.Root, lines = {}, P = {}, C = {}, st = {}, rads = {}}
	r.bundles = {}
	for _, s in ipairs(STROKES) do
		r.lines[s[1]] = CL.wrapLine(m.Lines[s[1]])
		local b = {}
		for k = 1, (s[5] or 0) do b[k] = CL.wrapLine(m.Lines[s[1] .. "_s" .. k]) end
		r.bundles[s[1]] = b
	end
	r.eyes = m.Eyes
	r.fill = m.Fill
	r.anchors = m.Anchors
	r.hl = m:FindFirstChild("ChalkGlow")
	for _, k in ipairs(KEYS) do r.st[k] = m:GetAttribute("P_" .. k) end
	rigs[m] = r
	return r
end
Lion.getRig = getRig

-- "up, and up, and up": three eased steps with holds for u = 0..1 (each third: 40 % move, 60 % hold)
function Lion.steps(u)
	u = clamp(u, 0, 1)
	local k = min(2, floor(u * 3))
	local f = u * 3 - k
	return (k + smoother(f / 0.4)) / 3
end

local function ik(hip, foot, l1, l2, bend)
	local d = foot - hip
	local D = d.Magnitude
	if D < 1e-4 then return hip end
	local dir = d / D
	local k = 1
	if D > (l1 + l2) * 0.999 then k = D / ((l1 + l2) * 0.999) end
	l1, l2 = l1 * k, l2 * k
	local a = (l1 * l1 - l2 * l2 + D * D) / (2 * D)
	local h = sqrt(max(0, l1 * l1 - a * a))
	local b = bend - dir * bend:Dot(dir)
	if b.Magnitude < 1e-4 then return hip + dir * a end
	return hip + dir * a + b.Unit * h
end

local function curve(cf, pts, n, sc)
	-- Catmull-Rom through local control points, n segments, world positions
	local out = {}
	local m = #pts
	for k = 0, n do
		local u = k / n * (m - 1)
		local i = clamp(floor(u) + 1, 1, m - 1)
		local f = u - (i - 1)
		local p0, p1, p2, p3 = pts[max(1, i - 1)], pts[i], pts[i + 1], pts[min(m, i + 2)]
		local f2, f3 = f * f, f * f * f
		local p = (p1 * 2 + (p2 - p0) * f + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * f2 + (p1 * 3 - p0 - p2 * 3 + p3) * f3) * 0.5
		out[k + 1] = cf * (p * sc)
	end
	return out
end

local function ring(cf, rx, ry, n, sc, wob, seed)
	local out = {}
	for k = 0, n do
		local a = 2 * pi * k / n + 0.3
		local w = 1 + (wob or 0) * noise(seed or 0, k * 0.37, 0.5)
		out[k + 1] = cf * (V3(cos(a) * rx * w, sin(a) * ry * w, 0) * sc)
	end
	-- hand-drawn: the stroke overshoots its start a little
	out[n + 1] = out[n + 1]:Lerp(out[2], 0.35)
	return out
end

local function scribble(cf, R, n, sc, seed, t, flat, puff, hole)
	local out = {}
	for k = 0, n do
		local u = k / n
		local th = 2 * pi * 3.4 * u + seed + 0.15 * sin(t * 0.8 + seed)
		local ph = pi * (0.5 + 0.44 * sin(2 * pi * 2.2 * u + seed * 1.7))
		local r = R * (1 + 0.16 * sin(2 * pi * 9 * u + seed * 3 + t * 2.1) + (puff or 0) * 0.25)
		local p = V3(r * sin(ph) * cos(th), r * cos(ph), r * sin(ph) * sin(th) * (flat or 1))
		if hole and p.Z < -hole * R then
			-- keep the face clear: strokes that would cross the front are pushed out to the rim (a halo)
			local xy = V3(p.X, p.Y, 0)
			local mg = xy.Magnitude
			local rr = R * (0.92 + 0.1 * sin(k * 1.7))
			xy = (mg > 1e-3) and (xy / mg * rr) or V3(rr, 0, 0)
			p = V3(xy.X, xy.Y, -hole * R)
		end
		out[k + 1] = cf * (p * sc)
	end
	return out
end

function Lion.pose(m, p)
	local r = getRig(m)
	local st = r.st
	if p then
		for k, v in pairs(p) do
			st[k] = v
			m:SetAttribute("P_" .. k, v)
		end
	end
	local sc = r.sc
	local t = st.t or 0
	local chargeD = max(0, st.charge or 0)
	local look = clamp(st.lookUp or 0, 0, 1)
	local cow = clamp(st.cower or 0, 0, 1)
	local roar = clamp(st.roar or 0, 0, 1)
	local draw = clamp(st.draw or 1, 0, 1)
	local base = r.root.CFrame
	if st.heading then base = base * CFrame.Angles(0, rad(st.heading), 0) end
	local P, C = r.P, r.C
	table.clear(P)
	table.clear(C)
	-- gallop by distance
	local stride = 9
	local ph = chargeD / stride
	local running = clamp(chargeD / 2, 0, 1) * (1 - cow)
	local bounce = running * 0.9 * abs(sin(pi * ph))
	local breathe = sin(2 * pi * t / 2.6) * (1 - 0.5 * running)
	local shrink = 1 - 0.14 * cow
	local tremble = cow * (sin(t * 2 * pi * 9) * 0.6 + noise(t * 13, 1.1) * 0.6)
	local bodyH = (6.1 - 2.4 * cow) * shrink + bounce + 0.06 * breathe
	local pitch = rad(-6) * running * sin(2 * pi * ph) + rad(9) * look - rad(7) * cow
	local body = base * CFrame.new(0, bodyH * sc, -chargeD * sc) * CFrame.Angles(pitch, 0, rad(2.5) * tremble) * CFrame.new(tremble * 0.08 * sc, 0, 0)
	local S = sc * shrink
	local bs = 1 + 0.025 * breathe -- breathing swell of the ribcage
	-- body outline (both sides) + contour rings
	local function side(x)
		return {
			spine = curve(body, {V3(x * 0.6, 3.0, -6.0), V3(x, 3.5, -3.6), V3(x, 3.0 * bs, 0), V3(x, 3.3, 4.2), V3(x * 0.7, 2.9, 6.4)}, 10, S),
			belly = curve(body, {V3(x, -1.0, -4.6), V3(x * 1.1, -1.9 * bs, -1), V3(x * 1.05, -1.7 * bs, 2.4), V3(x, -0.8, 5.0)}, 8, S),
			chest = curve(body, {V3(x * 0.6, 3.0, -6.0), V3(x * 0.9, 1.0, -7.0), V3(x, -1.0, -4.6)}, 5, S),
			rump = curve(body, {V3(x * 0.7, 2.9, 6.4), V3(x, 1.0, 7.1), V3(x, -0.8, 5.0)}, 5, S),
		}
	end
	local L, R = side(-2.3), side(2.3)
	local lines = r.lines
	local function put(name, pts, rr)
		local s
		for _, q in ipairs(STROKES) do if q[1] == name then s = q break end end
		local rad0 = (rr or s[3]) * sc
		local radii = r.rads[name] or {}
		r.rads[name] = radii
		for k = 1, #pts do
			local u = (k - 1) / (#pts - 1)
			radii[k] = rad0 * (1 + 0.18 * noise(#name + k * 0.31, 0.7) + 0.1 * math.exp(-u * 10))
		end
		local upto = seg01(draw, s[4], s[4] + 0.1)
		lines[name]:set(pts, radii, upto, P, C)
		local b = r.bundles[name]
		if b and #b > 0 then
			if upto <= 0.001 then
				for _, ln in ipairs(b) do ln:hide() end
			else
				CL.strokeBundle(b, pts, #pts - 1, rad0, {rho0 = 0.8, rho1 = 1.5, r0 = 0.45, r1 = 0.75, turns = 1.1, a0 = -0.04, a1 = 0.08, b0 = 0.9, b1 = 1.04, seed = #name * 3.7 + (s[4] * 100)}, upto, body.RightVector, 0, P, C)
			end
		end
	end
	put("SpineL", L.spine) put("SpineR", R.spine) put("BellyL", L.belly) put("BellyR", R.belly)
	put("ChestL", L.chest) put("ChestR", R.chest) put("RumpL", L.rump) put("RumpR", R.rump)
	if st.rings then
		put("Ring1", ring(body * CFrame.new(0, 1.2 * S, -3.6 * S), 2.5 * bs, 2.5 * bs, 14, S, 0.08, 1))
		put("Ring2", ring(body * CFrame.new(0, 0.6 * S, 0.2 * S), 2.6 * bs, 2.4 * bs, 14, S, 0.08, 2))
		put("Ring3", ring(body * CFrame.new(0, 1.2 * S, 4.2 * S), 2.5, 2.3, 14, S, 0.08, 3))
	else
		for _, nm in ipairs({"Ring1", "Ring2", "Ring3"}) do
			lines[nm]:hide()
			for _, ln in ipairs(r.bundles[nm]) do ln:hide() end
		end
	end
	-- legs: hips on the body, feet on the ground (gallop by distance, never sliding while planted)
	local legs = {
		{V3(-1.9, -0.6, -4.0), 0.00, -1}, {V3(1.9, -0.6, -4.0), 0.12, -1},
		{V3(-1.9, -0.4, 4.4), 0.50, 1}, {V3(1.9, -0.4, 4.4), 0.62, 1},
	}
	local ground = base.Position.Y
	for i, lg in ipairs(legs) do
		local hip = body * (lg[1] * S)
		local q = (ph + lg[2]) % 1
		local footLocal
		local restZ = lg[1].Z * S
		local liftAmt = 0
		if running > 0.01 then
			-- stance 0..0.55 (foot planted at its touchdown spot), swing 0.55..1
			local n = floor(ph + lg[2])
			if q < 0.55 then
				local plantZ = -(n * stride) * sc + restZ - 0.45 * stride * sc * 0.5
				footLocal = V3(lg[1].X * S, 0, plantZ)
			else
				local u = (q - 0.55) / 0.45
				local z0 = -(n * stride) * sc + restZ - 0.45 * stride * sc * 0.5
				local z1 = -((n + 1) * stride) * sc + restZ - 0.45 * stride * sc * 0.5
				footLocal = V3(lg[1].X * S, 0, lerp(z0, z1, smoother(u)))
				liftAmt = sin(pi * u)
			end
			footLocal = footLocal:Lerp(V3(lg[1].X * S, 0, restZ - chargeD * sc), 1 - running)
		else
			local tuck = (lg[3] < 0) and (-0.8 * cow) or (1.2 * cow)
			footLocal = V3(lg[1].X * S * (1 + 0.15 * cow), 0, restZ + tuck * sc - chargeD * sc)
		end
		if look > 0 and lg[3] < 0 then footLocal += V3(0, 0, -0.9 * look * sc) end
		local foot = base * (footLocal + V3(0, (0.35 + 2.2 * liftAmt) * sc, 0))
		local knee = ik(hip, foot, 3.4 * S, 3.4 * S, base:VectorToWorldSpace(V3(0, 0, lg[3] < 0 and -1 or 1)))
		local legPts = CL.roundResample({hip, knee, foot}, {nil, 0.6 * S}, 8)
		put("Leg" .. i, legPts)
		-- paw: a little scribbled oval
		local pf = CFrame.new(foot - V3(0, 0.3 * sc, 0)) * (base - base.Position) * CFrame.Angles(-rad(20) * liftAmt, 0, 0)
		local pp = {}
		for k = 0, 6 do
			local a = -pi / 2 - k / 6 * 2.4 * pi
			pp[k + 1] = pf * (V3(cos(a) * 0.9, 0.3, -0.7 + sin(a) * 0.8) * S)
		end
		put("Paw" .. i, pp)
		r.anchors["Paw" .. i].WorldPosition = foot
	end
	-- head: looks up in steps, drops when cowering
	local headPitch = rad(72) * look - rad(28) * cow + rad(4) * sin(2 * pi * t / 2.6)
	local headYaw = rad(18) * cow * sin(t * 1.3) * 0.4 + rad(22) * cow
	local HS = S * 1.3
	local head = body * CFrame.new(0, 4.4 * S, -7.6 * S) * CFrame.Angles(headPitch, headYaw, 0) * CFrame.new(0, 0, -1.4 * S)
	put("Face", ring(head * CFrame.new(0, 0, -1.4 * HS), 2.0, 2.15, 16, HS, 0.06, 7))
	local earBack = rad(60) * cow
	for k, sx in ipairs({-1, 1}) do
		local ec = head * CFrame.new(sx * 1.5 * HS, 2.1 * HS, -1.2 * HS) * CFrame.Angles(-earBack, 0, sx * rad(-20))
		local ep = {}
		for j = 0, 6 do
			local a = pi + j / 6 * 2.2 * pi
			ep[j + 1] = ec * (V3(cos(a) * 0.65, 0.6 + sin(a) * 0.7, 0) * HS)
		end
		put(k == 1 and "EarL" or "EarR", ep)
	end
	put("Nose", curve(head, {V3(-0.45, -0.2, -1.6), V3(0, -0.75, -1.75), V3(0.45, -0.2, -1.6), V3(-0.45, -0.2, -1.6)}, 4, HS))
	local mo = 0.25 + 1.2 * roar - 0.1 * cow
	put("Mouth", curve(head, {V3(-0.8, -0.8 - 0.1 * mo, -1.45), V3(-0.3, -1.1 - 0.5 * mo, -1.55), V3(0, -0.85, -1.62), V3(0.3, -1.1 - 0.5 * mo, -1.55), V3(0.8, -0.8 - 0.1 * mo, -1.45)}, 6, HS))
	local browUp = 0.35 * look + 0.25 * cow
	put("BrowL", curve(head, {V3(-1.35, 0.95 + browUp * 0.2, -1.5), V3(-0.85, 1.15 + browUp, -1.55), V3(-0.35, 0.95 + browUp * 1.2, -1.55)}, 3, HS))
	put("BrowR", curve(head, {V3(1.35, 0.95 + browUp * 0.2, -1.5), V3(0.85, 1.15 + browUp, -1.55), V3(0.35, 0.95 + browUp * 1.2, -1.55)}, 3, HS))
	-- eyes (wide when looking up, squeezed when cowering)
	local eo = clamp(1 + 0.4 * look - 0.65 * cow, 0.25, 1.4)
	for k, sx in ipairs({-1, 1}) do
		local e = r.eyes[k == 1 and "EyeL" or "EyeR"]
		local g = r.eyes[k == 1 and "GlintL" or "GlintR"]
		local es = 0.75 * HS * eo
		e.Size = V3(es, es, es)
		g.Size = V3(es * 0.4, es * 0.4, es * 0.4)
		local ec = head * CFrame.new(sx * 0.75 * HS, 0.35 * HS, -1.6 * HS)
		local vis = draw > 0.55
		e.Transparency = vis and 0 or 1
		g.Transparency = vis and 0 or 1
		P[#P + 1] = e
		C[#C + 1] = ec
		P[#P + 1] = g
		C[#C + 1] = ec * CFrame.new(-0.12 * HS, 0.14 * HS, -0.3 * HS)
	end
	-- the scribble mane: a ball of gold strokes around the face (puffs on a roar, flattens when cowering)
	local maneC = head * CFrame.new(0, 0.1 * HS, 0.6 * HS)
	put("Mane", scribble(maneC, 3.6 * (1 - 0.12 * cow), 56, HS, 1.7, t, 0.75, roar, 0.2), 0.46)
	put("Mane2", scribble(maneC * CFrame.new(0, 0, 0.4), 3.1 * (1 - 0.12 * cow), 40, HS, 4.1, t, 0.8, roar, 0.1), 0.4)
	-- tail: S-curve that sways, tucks under when cowering; scribble tuft at the end
	local sway = sin(2 * pi * t / 1.9) * (1 - cow) + running * sin(2 * pi * ph * 2) * 0.6
	local tailPts = {
		V3(0, 2.8, 6.6), V3(0.6 * sway, 3.6 - 3.0 * cow, 8.4 - 1.5 * cow), V3(1.4 * sway, 5.0 - 6.2 * cow, 10.2 - 3.0 * cow),
		V3(1.0 * sway, 6.4 - 8.0 * cow, 11.4 - 5.5 * cow), V3(0.2 * sway - 0.6 * cow, 7.2 - 9.0 * cow, 12.4 - 9.0 * cow),
	}
	local tp = curve(body, tailPts, 10, S)
	put("Tail", tp)
	put("Tuft", scribble(CFrame.new(tp[#tp]) * (body - body.Position), 0.95, 18, S, 2.3, t, 1, 0))
	r.anchors.TailTip.WorldPosition = tp[#tp]
	-- fill
	local fl = clamp(st.fill or 0, 0, 1) * seg01(draw, 0.85, 1)
	local torso, hd = r.fill.Torso, r.fill.Head
	local ft = 1 - 0.22 * fl
	torso.Transparency = fl > 0.01 and ft or 1
	hd.Transparency = fl > 0.01 and ft or 1
	torso.Size = V3(4.4 * bs, 4.6 * bs, 12.6) * S
	hd.Size = V3(4.6, 4.6, 3.6) * HS
	P[#P + 1] = torso
	C[#C + 1] = body * CFrame.new(0, 0.8 * S, 0)
	P[#P + 1] = hd
	C[#C + 1] = head * CFrame.new(0, 0, -0.2 * S)
	-- anchors
	r.anchors.Head.WorldCFrame = head
	r.anchors.Mouth.WorldCFrame = head * CFrame.new(0, -1 * HS, -1.6 * HS)
	r.anchors.Back.WorldCFrame = body * CFrame.new(0, 3.4 * S, 0)
	P[#P + 1] = r.anchors
	C[#C + 1] = body
	if r.hl then
		local g = clamp(st.glow or 1, 0, 1)
		r.hl.FillTransparency = 1 - 0.25 * g
		r.hl.OutlineTransparency = 1 - 0.55 * g
	end
	workspace:BulkMoveTo(P, C, Enum.BulkMoveMode.FireCFrameChanged)
	return body
end

return Lion
