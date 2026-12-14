-- ChalkLion (Claude model builder, "I Drew Legs on the Castle", 12-14, v2 "a child's bold drawing")
-- A wagon-sized lion drawn in thick gold chalk: one back line, one belly line, four stick legs, a tail with a tuft,
-- a round face with a ring of big mane loops AROUND it, and a drawn face (dot eyes, triangle nose, W mouth, brows).
-- Needs ChalkLegs as a sibling ModuleScript (uses its chalk Line renderer and stroke bundles).
--   local Lion = require(game.ReplicatedStorage.ChalkLion)
--   local m = Lion.build(1)            -- unparented Model, Root on the ground under the body, faces local -Z
--   m:PivotTo(cf); m.Parent = workspace
--   Lion.pose(m, {t = storyTime, charge = 0, lookUp = 0, cower = 0, draw = 1})
-- Controls (all persist, all scrubbable):
--   t        story time (breathing, mane shimmer, tail sway, trembling)
--   draw     0..1 the prince draws it: lines peel up from the ground in order (body, legs, face, mane, tail)
--   charge   studs run along local -Z (gallop driven by distance; feet never slide)
--   lookUp   0..1 rears up, head tips back ~40 deg, pupils roll up, eyes widen; Lion.steps(u) = "up, and up, and up" in three eased steps
--   cower    0..1 pressed flat, head down, ears flat, tail tucked, eyes huge, trembling (a scared kitten)
--   roar     0..1 mouth opens, mane loops puff
--   face     world Vector3 (or false): the drawn face turns toward it (up to 70 deg), e.g. the camera
--   fill 0..1 faint gold body fill (default 0), glow 0..1 (Highlight), heading (deg, turns the charge line)
-- Size at scale 1: about 19 long + tail, shoulder 8.5, top of the mane 16. A wagon is about 12 x 6 x 6. Kid = 5.

local Lion = {}
Lion.VERSION = "lion-v2"
local CL = require(script.Parent:WaitForChild("ChalkLegs"))
local V3 = Vector3.new
local sin, cos, pi, abs, max, min, clamp, floor, sqrt = math.sin, math.cos, math.pi, math.abs, math.max, math.min, math.clamp, math.floor, math.sqrt
local rad, noise, atan2 = math.rad, math.noise, math.atan2
local smooth, smoother, seg01, lerp = CL.smooth, CL.smoother, CL.seg01, CL.lerp

Lion.GOLD = Color3.fromRGB(255, 194, 52)
Lion.INK = Color3.fromRGB(96, 50, 12) -- the face marks: dark gold-brown chalk
Lion.EYE = Color3.fromRGB(255, 250, 236) -- pale chalk eye-whites

-- name, segments, radius, draw slot, extra strokes, ink
local STROKES = {
	{"Back", 10, 0.72, 0.00, 1}, {"Belly", 8, 0.62, 0.07, 1}, {"Chest", 5, 0.62, 0.11, 1}, {"Rump", 5, 0.62, 0.14, 1},
	{"Leg1", 6, 0.62, 0.20, 1}, {"Leg2", 6, 0.62, 0.23, 1}, {"Leg3", 6, 0.62, 0.26, 1}, {"Leg4", 6, 0.62, 0.29, 1},
	{"Paw1", 5, 0.45, 0.32}, {"Paw2", 5, 0.45, 0.33}, {"Paw3", 5, 0.45, 0.34}, {"Paw4", 5, 0.45, 0.35},
	{"Face", 20, 0.58, 0.40, 1}, {"EarL", 6, 0.45, 0.47}, {"EarR", 6, 0.45, 0.48},
	{"EyeL", 2, 0.55, 0.52, 0, "white"}, {"EyeR", 2, 0.55, 0.53, 0, "white"}, {"PupilL", 1, 0.3, 0.54, 0, "ink"}, {"PupilR", 1, 0.3, 0.54, 0, "ink"},
	{"Nose", 3, 0.24, 0.55, 0, "ink"}, {"Mouth", 6, 0.21, 0.57, 0, "ink"}, {"BrowL", 2, 0.2, 0.59, 0, "ink"}, {"BrowR", 2, 0.2, 0.60, 0, "ink"},
	{"Mane", 72, 0.5, 0.64}, {"Tail", 10, 0.46, 0.84, 1}, {"Tuft", 14, 0.42, 0.92},
}
Lion.STROKES = STROKES

function Lion.build(scale)
	local sc = scale or 1
	CL.ensureVariants()
	local m = Instance.new("Model")
	m.Name = "ChalkLion"
	m:SetAttribute("Scale", sc)
	m:SetAttribute("LionVersion", Lion.VERSION)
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
	for _, s in ipairs(STROKES) do
		local style = {color = (s[6] == "ink" and Lion.INK) or (s[6] == "white" and Lion.EYE) or Lion.GOLD, material = Enum.Material.Salt, variant = CL.CHALK_VARIANT}
		CL.newLine(lines, s[1], s[2], style)
		for k = 1, (s[5] or 0) do CL.newLine(lines, s[1] .. "_s" .. k, max(4, floor(s[2] * 0.8)), style) end
	end
	local fill = Instance.new("Model")
	fill.Name = "Fill"
	fill.Parent = m
	for _, n in ipairs({"Torso", "Head"}) do
		local p = CL.mk(Enum.PartType.Block, {color = Lion.GOLD, material = Enum.Material.Neon, shadow = false}, n)
		Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
		p.Parent = fill
	end
	local att = CL.mk(Enum.PartType.Block, {shadow = false}, "Anchors")
	att.Size = V3(0.2, 0.2, 0.2)
	for _, n in ipairs({"Head", "Mouth", "Back", "Paw1", "Paw2", "Paw3", "Paw4", "TailTip"}) do
		local a = Instance.new("Attachment")
		a.Name = n
		a.Parent = att
	end
	att.Parent = m
	CL.glow(lines, m, 0.78, 0.4, Lion.GOLD, Color3.fromRGB(150, 84, 20))
	Lion.pose(m, {t = 0, draw = 1, charge = 0, lookUp = 0, cower = 0, roar = 0, fill = 0, glow = 1})
	return m
end

local rigs = setmetatable({}, {__mode = "k"})
local KEYS = {"t", "draw", "charge", "lookUp", "cower", "roar", "fill", "glow", "heading", "face"}
local function getRig(m)
	local r = rigs[m]
	if r then return r end
	r = {sc = m:GetAttribute("Scale") or 1, root = m.Root, lines = {}, bundles = {}, P = {}, C = {}, st = {}, rads = {}, spec = {}}
	for _, s in ipairs(STROKES) do
		r.lines[s[1]] = CL.wrapLine(m.Lines[s[1]])
		local b = {}
		for k = 1, (s[5] or 0) do b[k] = CL.wrapLine(m.Lines[s[1] .. "_s" .. k]) end
		r.bundles[s[1]] = b
		r.spec[s[1]] = s
	end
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

local function curve(cf, pts, n, s)
	local out = {}
	local m = #pts
	for k = 0, n do
		local u = k / n * (m - 1)
		local i = clamp(floor(u) + 1, 1, m - 1)
		local f = u - (i - 1)
		local p0, p1, p2, p3 = pts[max(1, i - 1)], pts[i], pts[i + 1], pts[min(m, i + 2)]
		local f2, f3 = f * f, f * f * f
		local p = (p1 * 2 + (p2 - p0) * f + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * f2 + (p1 * 3 - p0 - p2 * 3 + p3) * f3) * 0.5
		out[k + 1] = cf * (p * s)
	end
	return out
end

local function ring(cf, rx, ry, n, s, wob, seed, over)
	local out = {}
	for k = 0, n do
		local a = 2 * pi * k / n * (1 + (over or 0.08)) + 0.4
		local w = 1 + (wob or 0) * noise(seed or 0, k * 0.37, 0.5)
		out[k + 1] = cf * (V3(cos(a) * rx * w, sin(a) * ry * w, 0) * s)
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
	local stride = 10
	local ph = chargeD / stride
	local running = clamp(chargeD / 2, 0, 1) * (1 - cow)
	local bounce = running * 1.0 * abs(sin(pi * ph))
	local breathe = sin(2 * pi * t / 2.6) * (1 - 0.5 * running)
	local tremble = cow * (sin(t * 2 * pi * 9) * 0.6 + noise(t * 13, 1.1) * 0.6)
	local S = sc
	local bodyH = 5.4 - 3.0 * cow + bounce + 0.06 * breathe
	local pitch = rad(-7) * running * sin(2 * pi * ph) + rad(20) * look - rad(6) * cow
	local body = base * CFrame.new(0, bodyH * sc, -chargeD * sc) * CFrame.Angles(pitch, 0, rad(2.5) * tremble) * CFrame.new(tremble * 0.1 * sc, 0, 0)
	local bs = 1 + 0.03 * breathe
	local lines = r.lines
	local ref = body.RightVector
	local groundY = base.Position.Y + 0.4 * sc
	local function put(name, pts, rr)
		local s = r.spec[name]
		local rad0 = (rr or s[3]) * sc
		local radii = r.rads[name] or {}
		r.rads[name] = radii
		for k = 1, #pts do
			local u = (k - 1) / (#pts - 1)
			radii[k] = rad0 * (1 + 0.14 * noise(#name + k * 0.31, 0.7) + 0.12 * math.exp(-u * 10))
		end
		-- drawing: each line grows along its length while it peels up from the ground into place
		local upto = seg01(draw, s[4], s[4] + 0.12)
		if upto > 0 and upto < 1 then
			local lift = smooth(upto)
			for k = 1, #pts do
				local q = pts[k]
				pts[k] = V3(q.X, groundY + (q.Y - groundY) * lift, q.Z)
			end
		end
		lines[name]:set(pts, radii, upto, P, C)
		local b = r.bundles[name]
		if b and #b > 0 then
			if upto <= 0.001 then
				for _, ln in ipairs(b) do ln:hide() end
			else
				CL.strokeBundle(b, pts, #pts - 1, rad0, {rho0 = 0.55, rho1 = 0.85, r0 = 0.55, r1 = 0.75, turns = 0.8, a0 = -0.04, a1 = 0.06, b0 = 0.92, b1 = 1.04, seed = #name * 3.7 + s[4] * 100}, upto, ref, 0, P, C)
			end
		end
	end
	put("Back", curve(body, {V3(0, 3.4, -5.6), V3(0, 3.9, -3.2), V3(0, 3.4 * bs, 0.4), V3(0, 3.7, 4.2), V3(0, 3.1, 6.6)}, 10, S))
	put("Belly", curve(body, {V3(0, -1.2, -4.6), V3(0, -2.0 * bs, -1.2), V3(0, -1.8 * bs, 2.6), V3(0, -0.9, 5.2)}, 8, S))
	put("Chest", curve(body, {V3(0, 3.4, -5.6), V3(0, 1.0, -6.6), V3(0, -1.2, -4.6)}, 5, S))
	put("Rump", curve(body, {V3(0, 3.1, 6.6), V3(0, 1.0, 7.3), V3(0, -0.9, 5.2)}, 5, S))
	local legs = {{V3(-1.5, -1.2, -4.0), 0.00, -1}, {V3(1.5, -1.2, -4.0), 0.12, -1}, {V3(-1.5, -0.9, 4.6), 0.50, 1}, {V3(1.5, -0.9, 4.6), 0.62, 1}}
	for i, lg in ipairs(legs) do
		local hip = body * (lg[1] * S)
		local q = (ph + lg[2]) % 1
		local restZ = lg[1].Z * S
		local liftAmt = 0
		local footLocal
		if running > 0.01 then
			local n = floor(ph + lg[2])
			local z0 = -(n * stride) * sc + restZ - 0.25 * stride * sc
			if q < 0.55 then
				footLocal = V3(lg[1].X * S, 0, z0)
			else
				local u = (q - 0.55) / 0.45
				footLocal = V3(lg[1].X * S, 0, lerp(z0, z0 - stride * sc, smoother(u)))
				liftAmt = sin(pi * u)
			end
			footLocal = footLocal:Lerp(V3(lg[1].X * S, 0, restZ - chargeD * sc), 1 - running)
		else
			local splay = 1 + 0.9 * cow
			local tuck = (lg[3] < 0) and (-1.2 * cow) or (1.0 * cow)
			footLocal = V3(lg[1].X * S * splay, 0, restZ + tuck * sc - chargeD * sc)
		end
		if look > 0 and lg[3] < 0 then footLocal += V3(0, 0, -1.0 * look * sc) end
		local foot = base * (footLocal + V3(0, (0.5 + 2.4 * liftAmt) * sc, 0))
		local knee = ik(hip, foot, 2.6 * S, 2.6 * S, base:VectorToWorldSpace(V3(lg[1].X * 0.3 * cow, 0, lg[3] < 0 and -1 or 1)))
		put("Leg" .. i, (CL.roundResample({hip, knee, foot}, {nil, 0.5 * S}, 6)))
		local pf = CFrame.new(foot - V3(0, 0.25 * sc, 0)) * (base - base.Position) * CFrame.Angles(-rad(20) * liftAmt, 0, 0)
		local pp = {}
		for k = 0, 5 do
			local a = -pi / 2 - k / 5 * 2.3 * pi
			pp[k + 1] = pf * (V3(cos(a) * 1.0, 0.35, -0.6 + sin(a) * 0.9) * S)
		end
		put("Paw" .. i, pp)
		r.anchors["Paw" .. i].WorldPosition = foot
	end
	-- head: a round face that can turn toward `face`, look up in steps, drop when cowering
	local headBase = body * CFrame.new(0, 4.6 * S, -7.2 * S)
	local yaw, tp = 0, 0
	if typeof(st.face) == "Vector3" then
		local d = headBase:PointToObjectSpace(st.face)
		yaw = clamp(atan2(-d.X, -d.Z), -rad(70), rad(70))
		-- aim the face at the target; the look-up is then added on top, so the face never turns past ~36 deg from it
		tp = clamp(atan2(d.Y, sqrt(d.X * d.X + d.Z * d.Z)), -rad(40), rad(40))
	end
	-- looking up: the head tips back only ~40 deg (the drawn face must stay readable from the front); the body
	-- rears up on its haunches and the pupils roll up to the top of the eye-whites
	local headPitch = rad(36) * look - rad(30) * cow + tp + rad(3) * sin(2 * pi * t / 2.6)
	local headYaw = yaw + rad(16) * cow * (1 + 0.2 * sin(t * 1.3))
	local head = headBase * CFrame.Angles(0, headYaw, 0) * CFrame.Angles(headPitch, 0, 0) * CFrame.new(0, 0, -1.0 * S)
	local HS = S
	put("Face", ring(head, 2.5, 2.45, 20, HS, 0.05, 7, 0.1))
	-- the mane: a ring of big loops around the face (behind it), puffing on a roar, flattening when cowering
	local mp = {}
	local nm = 72
	local Rc = (3.7 + 0.5 * roar) * (1 - 0.1 * cow)
	local Lr = 1.05 + 0.25 * roar
	for k = 0, nm do
		local th = 2 * pi * k / nm * 1.02 + 0.5
		local jit = 0.15 * noise(3.1, k * 0.21, t * 0.6)
		local x = (Rc + jit) * cos(th) + Lr * cos(9 * th + 0.4)
		local y = (Rc + jit) * sin(th) * 1.02 + Lr * sin(9 * th + 0.4)
		mp[k + 1] = head * (V3(x, y, 0.7 + 0.25 * sin(9 * th)) * HS)
	end
	put("Mane", mp)
	for k, sx in ipairs({-1, 1}) do
		local flat = rad(75) * cow
		local ec = head * CFrame.new(sx * 1.8 * HS, 2.0 * HS, 0.1 * HS) * CFrame.Angles(0, 0, sx * (rad(-25) - flat))
		local ep = {}
		for j = 0, 6 do
			local a = pi + j / 6 * 2.15 * pi
			ep[j + 1] = ec * (V3(cos(a) * 0.8, 0.75 + sin(a) * 0.85, 0) * HS)
		end
		put(k == 1 and "EarL" or "EarR", ep)
	end
	-- the drawn face: dot eyes that widen, triangle nose, W mouth, brows
	local widen = clamp(0.6 * look + 1.0 * cow, 0, 1.3)
	for k, sx in ipairs({-1, 1}) do
		-- pale eye-white (grows tall and round when scared or amazed) with a small dark dot
		local ec = head * CFrame.new(sx * 1.2 * HS, 0.45 * HS, -0.25 * HS)
		local hgt = (0.18 + 0.55 * widen) * HS
		put(k == 1 and "EyeL" or "EyeR", {ec * V3(0, hgt, 0), ec * V3(0, 0, -0.03 * HS), ec * V3(0, -hgt, 0)}, 0.55 + 0.3 * widen)
		local pd = (k == 1) and 0.08 or -0.08
		local up = hgt * 0.8 * look
		put(k == 1 and "PupilL" or "PupilR", {ec * V3(pd * HS, -0.05 * HS + up, -0.4 * HS), ec * V3(pd * HS, -0.2 * HS + up, -0.42 * HS)}, 0.3 + 0.04 * widen)
		local bu = 0.25 * look + 0.45 * cow
		local by = 1.05 + 0.55 * widen
		put(k == 1 and "BrowL" or "BrowR", {ec * V3(-sx * 0.55 * HS, (by + bu * (cow > 0.3 and 0.6 or 0)) * HS, -0.05 * HS),
			ec * V3(0, (by + 0.22 + bu) * HS, -0.05 * HS), ec * V3(sx * 0.6 * HS, (by - 0.05 + bu * (cow > 0.3 and 1.4 or 0.2)) * HS, -0.05 * HS)})
	end
	local nz = -0.3 * HS
	put("Nose", {head * V3(-0.42 * HS, -0.35 * HS, nz), head * V3(0.42 * HS, -0.35 * HS, nz), head * V3(0, -0.95 * HS, nz), head * V3(-0.42 * HS, -0.35 * HS, nz)})
	local mo = 0.2 + 1.1 * roar
	put("Mouth", curve(head, {V3(-0.95, -1.3, -0.28), V3(-0.48, -1.7 - 0.4 * mo, -0.3), V3(0, -1.28, -0.32), V3(0.48, -1.7 - 0.4 * mo, -0.3), V3(0.95, -1.3, -0.28)}, 6, HS))
	-- tail: S-curve that sways; down and tucked when cowering; scribble tuft at the end
	local sway = sin(2 * pi * t / 1.9) * (1 - cow) + running * sin(2 * pi * ph * 2) * 0.6
	local tailPts = {
		V3(0, 3.0, 6.8), V3(0.6 * sway, 3.8 - 3.4 * cow, 8.6 - 1.6 * cow), V3(1.4 * sway, 5.2 - 6.6 * cow, 10.4 - 3.4 * cow),
		V3(1.0 * sway, 6.6 - 8.4 * cow, 11.6 - 6.0 * cow), V3(0.2 * sway - 0.6 * cow, 7.4 - 9.0 * cow, 12.6 - 9.6 * cow),
	}
	local tpnts = curve(body, tailPts, 10, S)
	put("Tail", tpnts)
	local tip = tpnts[#tpnts]
	local tf = {}
	for k = 0, 14 do
		local u = k / 14
		local th = 2 * pi * 2.6 * u
		local phh = pi * (0.5 + 0.42 * sin(2 * pi * 1.7 * u + 1))
		local rr = 1.05 * (1 + 0.15 * sin(t * 2 + k))
		tf[k + 1] = tip + body:VectorToWorldSpace(V3(rr * sin(phh) * cos(th), rr * cos(phh), rr * sin(phh) * sin(th)) * S)
	end
	put("Tuft", tf)
	r.anchors.TailTip.WorldPosition = tip
	local fl = clamp(st.fill or 0, 0, 1) * seg01(draw, 0.85, 1)
	local torso, hd = r.fill.Torso, r.fill.Head
	torso.Transparency = fl > 0.01 and (1 - 0.22 * fl) or 1
	hd.Transparency = fl > 0.01 and (1 - 0.22 * fl) or 1
	torso.Size = V3(3.4 * bs, 4.8 * bs, 12.4) * S
	hd.Size = V3(5, 5, 2) * HS
	P[#P + 1] = torso
	C[#C + 1] = body * CFrame.new(0, 0.9 * S, 0.3 * S)
	P[#P + 1] = hd
	C[#C + 1] = head * CFrame.new(0, 0, 0.2 * HS)
	r.anchors.Head.WorldCFrame = head
	r.anchors.Mouth.WorldCFrame = head * CFrame.new(0, -1.3 * HS, -0.3 * HS)
	r.anchors.Back.WorldCFrame = body * CFrame.new(0, 3.9 * S, -1 * S)
	P[#P + 1] = r.anchors
	C[#C + 1] = body
	if r.hl then
		local g = clamp(st.glow or 1, 0, 1)
		r.hl.FillTransparency = 1 - 0.22 * g
		r.hl.OutlineTransparency = 1 - 0.6 * g
	end
	workspace:BulkMoveTo(P, C, Enum.BulkMoveMode.FireCFrameChanged)
	return body
end

return Lion
