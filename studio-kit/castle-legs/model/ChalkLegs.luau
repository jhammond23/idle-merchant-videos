-- ChalkLegs (Claude model builder, "I Drew Legs on the Castle", 12-13)
-- Chalk-line renderer + a four-legged chalk walker. Used by WalkingCastle and ChalkLion, and on its own:
--   local rig = ChalkLegs.attach(buildingModel, opts)   -- any building gets four chalk legs
--   rig:pose({draw = 1, stand = 1, walk = 30, t = storyTime})
-- Every pose is a pure function of its params (scrub freely). All parts are anchored and moved with BulkMoveTo.
-- Front = local -Z, right = local +X. Legs: 1 front-left, 2 front-right, 3 back-left, 4 back-right.

local ChalkLegs = {}
ChalkLegs.VERSION = "cl-m1"

local MS = game:GetService("MaterialService")
local V3 = Vector3.new
local abs, sin, cos, pi, sqrt, floor, max, min, clamp = math.abs, math.sin, math.cos, math.pi, math.sqrt, math.floor, math.max, math.min, math.clamp
local noise, rad, atan2, asin = math.noise, math.rad, math.atan2, math.asin
local UP = Vector3.yAxis
local FAR = CFrame.new(0, -20000, 0)

ChalkLegs.WHITE = Color3.fromRGB(252, 252, 247)
ChalkLegs.WET = Color3.fromRGB(214, 222, 228)
ChalkLegs.GOLD = Color3.fromRGB(255, 193, 58)

-- Generated MaterialVariants (filled after generation; recreated in any place that lacks them)
ChalkLegs.VARIANTS = {
	CL_Stone = {BaseMaterial = Enum.Material.Brick, MaterialPattern = Enum.MaterialPattern.Regular, StudsPerTile = 26,
		ColorMap = "rbxassetid://131870488506314", NormalMap = "rbxassetid://109727550066654",
		RoughnessMap = "rbxassetid://126260652745161", MetalnessMap = "rbxassetid://75420647319361"},
	CL_ChalkV = {BaseMaterial = Enum.Material.Salt, MaterialPattern = Enum.MaterialPattern.Organic, StudsPerTile = 6,
		ColorMap = "rbxassetid://81841023236482", NormalMap = "rbxassetid://100233018829649",
		RoughnessMap = "rbxassetid://83577655459634", MetalnessMap = "rbxassetid://133069338633179"},
}

function ChalkLegs.ensureVariants()
	ChalkLegs.CHALK_VARIANT = "CL_ChalkV"
	for name, v in pairs(ChalkLegs.VARIANTS) do
		local mv = MS:FindFirstChild(name)
		if not mv then
			mv = Instance.new("MaterialVariant")
			mv.Name = name
		end
		for k, val in pairs(v) do
			pcall(function()
				if mv[k] ~= val then mv[k] = val end
			end)
		end
		mv.Parent = MS
	end
end

------------------------------------------------------------------ math helpers
local function smooth(x) x = clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function smoother(x) x = clamp(x, 0, 1) return x * x * x * (x * (x * 6 - 15) + 10) end
local function seg01(x, a, b) return clamp((x - a) / (b - a), 0, 1) end
local function lerp(a, b, t) return a + (b - a) * t end
ChalkLegs.smooth, ChalkLegs.smoother, ChalkLegs.seg01, ChalkLegs.lerp = smooth, smoother, seg01, lerp

-- CFrame at pos whose X axis runs along dir (cylinders use X as their axis)
local function frameX(pos, dir)
	local m = dir.Magnitude
	if m < 1e-6 then return CFrame.new(pos) end
	local x = dir / m
	local ref = (abs(x.Y) < 0.95) and UP or Vector3.xAxis
	local z = x:Cross(ref).Unit
	local y = z:Cross(x)
	return CFrame.fromMatrix(pos, x, y, z)
end
ChalkLegs.frameX = frameX

-- 0 at the impact, peak 1 at x = tau, decays after (a heavy landing)
local function impulse(x, tau)
	if x <= 0 then return 0 end
	local u = x / tau
	return u * math.exp(1 - u)
end
ChalkLegs.impulse = impulse

------------------------------------------------------------------ parts
local function mk(shape, style, name)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = style.shadow ~= false
	p.Material = style.material or Enum.Material.Plaster
	if style.variant then p.MaterialVariant = style.variant end
	p.Color = style.color or ChalkLegs.WHITE
	p.Transparency = 1
	p.Reflectance = style.reflectance or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = V3(1, 1, 1)
	p.CFrame = FAR
	return p
end
ChalkLegs.mk = mk

------------------------------------------------------------------ Line: a chalk stroke through n+1 nodes
-- n cylinders + n+1 balls (capsule chain): every joint is a ball of the local radius, so bends show no gap or step.
local Line = {}
Line.__index = Line
ChalkLegs.Line = Line

function ChalkLegs.newLine(parent, name, n, style)
	style = style or {}
	local m = Instance.new("Model")
	m.Name = name
	m:SetAttribute("ChalkLine", n)
	m:SetAttribute("BaseT", style.transparency or 0)
	for i = 1, n do mk(Enum.PartType.Cylinder, style, string.format("C%02d", i)).Parent = m end
	for i = 1, n + 1 do mk(Enum.PartType.Ball, style, string.format("B%02d", i)).Parent = m end
	m.Parent = parent
	return ChalkLegs.wrapLine(m)
end

function ChalkLegs.wrapLine(m)
	local n = m:GetAttribute("ChalkLine")
	local self = setmetatable({model = m, n = n, cyl = {}, ball = {}, vis = {}, sz = {}}, Line)
	self.baseT = m:GetAttribute("BaseT") or 0
	for i = 1, n do self.cyl[i] = m:FindFirstChild(string.format("C%02d", i)) end
	for i = 1, n + 1 do self.ball[i] = m:FindFirstChild(string.format("B%02d", i)) end
	return self
end

local function setShown(self, p, shown)
	if self.vis[p] ~= shown then
		self.vis[p] = shown
		p.Transparency = shown and self.baseT or 1
	end
end

local function setSize(self, p, s)
	local o = self.sz[p]
	if not o or abs(o.X - s.X) > 0.003 or abs(o.Y - s.Y) > 0.003 then
		self.sz[p] = s
		p.Size = s
	end
end

function Line:hide()
	for _, c in ipairs(self.cyl) do setShown(self, c, false) end
	for _, b in ipairs(self.ball) do setShown(self, b, false) end
end

function Line:setLook(color, transp, material)
	if color and self.color ~= color then
		self.color = color
		for _, c in ipairs(self.cyl) do c.Color = color end
		for _, b in ipairs(self.ball) do b.Color = color end
	end
	if transp and transp ~= self.baseT then
		self.baseT = transp
		self.vis = {}
	end
	if material and self.material ~= material then
		self.material = material
		for _, c in ipairs(self.cyl) do c.Material = material end
		for _, b in ipairs(self.ball) do b.Material = material end
	end
end

-- pts: n+1 Vector3 nodes; rad: n+1 radii; upto: 0..1 drawn fraction (by length); P/C: BulkMoveTo lists to append to
function Line:set(pts, rads, upto, P, C)
	local n = self.n
	upto = upto or 1
	if upto <= 0.0005 then self:hide() return end
	local q, qr, last = pts, rads, n + 1
	if upto < 0.9995 then
		local total = 0
		for i = 1, n do total += (pts[i + 1] - pts[i]).Magnitude end
		local lim, acc = total * upto, 0
		q, qr = table.create(n + 1), table.create(n + 1)
		q[1], qr[1] = pts[1], rads[1]
		for i = 1, n do
			local l = (pts[i + 1] - pts[i]).Magnitude
			if acc + l >= lim then
				local f = l > 1e-6 and (lim - acc) / l or 0
				q[i + 1] = pts[i]:Lerp(pts[i + 1], f)
				qr[i + 1] = lerp(rads[i], rads[i + 1], f)
				last = i + 1
				for j = i + 2, n + 1 do q[j], qr[j] = q[i + 1], qr[i + 1] end
				break
			end
			q[i + 1], qr[i + 1] = pts[i + 1], rads[i + 1]
			acc += l
		end
	end
	for i = 1, n do
		local c = self.cyl[i]
		local a, b = q[i], q[i + 1]
		local d = b - a
		local l = d.Magnitude
		if i >= last or l < 0.01 then
			setShown(self, c, false)
		else
			setShown(self, c, true)
			local r = (qr[i] + qr[i + 1]) * 0.5
			setSize(self, c, V3(l + 0.02, 2 * r, 2 * r))
			P[#P + 1] = c
			C[#C + 1] = frameX((a + b) * 0.5, d)
		end
	end
	for i = 1, n + 1 do
		local bl = self.ball[i]
		if i > last then
			setShown(self, bl, false)
		else
			setShown(self, bl, true)
			local r = qr[i]
			setSize(self, bl, V3(2 * r, 2 * r, 2 * r))
			P[#P + 1] = bl
			C[#C + 1] = CFrame.new(q[i])
		end
	end
end

------------------------------------------------------------------ rounded polyline, resampled evenly
-- raw: points; fil[i]: fillet distance at interior corner i. Returns n+1 evenly spaced nodes and the total length.
local function roundResample(raw, fil, n, out)
	local dense = {raw[1]}
	local m = #raw
	for i = 2, m - 1 do
		local p0, p1, p2 = raw[i - 1], raw[i], raw[i + 1]
		local d0, d1 = p1 - p0, p2 - p1
		local l0, l1 = d0.Magnitude, d1.Magnitude
		local f = min(fil[i] or 0, 0.48 * l0, 0.48 * l1)
		if f > 0.05 then
			local a = p1 - d0 / l0 * f
			local b = p1 + d1 / l1 * f
			for k = 0, 6 do
				local t = k / 6
				local u = 1 - t
				dense[#dense + 1] = a * (u * u) + p1 * (2 * u * t) + b * (t * t)
			end
		else
			dense[#dense + 1] = p1
		end
	end
	dense[#dense + 1] = raw[m]
	local cum = {0}
	for i = 2, #dense do cum[i] = cum[i - 1] + (dense[i] - dense[i - 1]).Magnitude end
	local total = cum[#dense]
	out = out or {}
	local j = 1
	for k = 0, n do
		local s = total * k / n
		while j < #dense - 1 and cum[j + 1] < s do j += 1 end
		local sl = cum[j + 1] - cum[j]
		local f = sl > 1e-6 and (s - cum[j]) / sl or 0
		out[k + 1] = dense[j]:Lerp(dense[j + 1], clamp(f, 0, 1))
	end
	return out, total
end
ChalkLegs.roundResample = roundResample

------------------------------------------------------------------ chalk dust
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local function dustEmitter(parent, rate, scale)
	local e = Instance.new("ParticleEmitter")
	e.Name = "ChalkDust"
	e.Texture = SMOKE
	e.Color = ColorSequence.new(Color3.fromRGB(255, 255, 250))
	e.LightEmission = 0.4
	e.LightInfluence = 0.5
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8 * scale), NumberSequenceKeypoint.new(0.4, 1.8 * scale), NumberSequenceKeypoint.new(1, 3.2 * scale)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.15, 0.25), NumberSequenceKeypoint.new(0.7, 0.55), NumberSequenceKeypoint.new(1, 1)})
	e.Lifetime = NumberRange.new(2.4, 4.0)
	e.Speed = NumberRange.new(0.3 * scale, 1.4 * scale)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = V3(0, -4.5 * scale, 0)
	e.Drag = 0.7
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-40, 40)
	e.Rate = rate
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e:SetAttribute("BaseRate", rate)
	e.Parent = parent
	return e
end
ChalkLegs.dustEmitter = dustEmitter

-- soft white chalk glow: one Highlight over a whole leg set (Roblox shows at most 31 Highlights at once)
ChalkLegs.EDGE = Color3.fromRGB(118, 134, 162)
function ChalkLegs.glow(adornee, parent, fill, outline, color, edgeColor)
	local h = Instance.new("Highlight")
	h.Name = "ChalkGlow"
	h.Adornee = adornee
	h.FillColor = color or Color3.new(1, 1, 1)
	h.FillTransparency = fill or 0.55
	h.OutlineColor = edgeColor or ChalkLegs.EDGE
	h.OutlineTransparency = outline or 0.4
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = parent or adornee
	return h
end

------------------------------------------------------------------ Leg
-- spec fields: i, hipL, topL (body-local Vector3), l1, l2, r, seed, n (segments), lite, dust (rate), footW, footL
-- foot = a flat scribbled oval (a loop and a quarter, drawn from the heel), toes = three short lines on its front
local function ovalScribble(n, turns)
	local t = {}
	for k = 0, n do
		local u = k / n
		local th = -pi / 2 - u * turns * 2 * pi
		local shrink = 1 - 0.16 * u
		t[k + 1] = {cos(th) * 0.95 * shrink, -0.47 + 0.47 * sin(th) * shrink}
	end
	return t
end
local FOOT = ovalScribble(9, 1.25)
local FOOT_LITE = ovalScribble(5, 1.1)
local TOES = {{{-0.44, -0.62}, {-0.50, -0.98}}, {{0, -0.64}, {0, -1.02}}, {{0.44, -0.62}, {0.50, -0.98}}}

local Leg = {}
Leg.__index = Leg
ChalkLegs.Leg = Leg

local SPEC_KEYS = {"i", "hipL", "topL", "edgeL", "l1", "l2", "r", "seed", "n", "lite", "dust", "footW", "footL", "strands", "flicks"}

function ChalkLegs.newLeg(parent, spec, style)
	local m = Instance.new("Model")
	m.Name = "Leg" .. spec.i
	for _, k in ipairs(SPEC_KEYS) do
		if spec[k] ~= nil then m:SetAttribute(k, spec[k]) end
	end
	local main = ChalkLegs.newLine(m, "Main", spec.n, style)
	if not spec.lite then
		ChalkLegs.newLine(m, "Over", spec.n, style)
		local dr = Instance.new("Model")
		dr.Name = "Drips"
		for k = 1, 7 do
			mk(Enum.PartType.Cylinder, {color = ChalkLegs.WHITE, material = Enum.Material.Glass, shadow = false}, "S" .. k).Parent = dr
			mk(Enum.PartType.Ball, {color = ChalkLegs.WHITE, material = Enum.Material.Glass, shadow = false}, "D" .. k).Parent = dr
		end
		local pud = mk(Enum.PartType.Cylinder, {color = Color3.fromRGB(236, 240, 242), material = Enum.Material.Glass, shadow = false}, "Puddle")
		pud.Parent = dr
		dr.Parent = m
	end
	local sn = max(6, floor(spec.n * 0.55))
	for k = 1, (spec.strands or 0) do ChalkLegs.newLine(m, "S" .. k, sn, style) end
	for k = 1, (spec.flicks or 0) do ChalkLegs.newLine(m, "K" .. k, 2, style) end
	ChalkLegs.newLine(m, "Foot", spec.lite and #FOOT_LITE - 1 or #FOOT - 1, style)
	for k = 1, 3 do ChalkLegs.newLine(m, "Toe" .. k, 1, style) end
	local root = mk(Enum.PartType.Block, {shadow = false}, "FootRoot")
	root.Size = V3(1, 0.2, 1)
	local a = Instance.new("Attachment")
	a.Name = "Foot" .. spec.i
	a.Parent = root
	root.Parent = m
	-- dust rides two leg segments (thigh and shin)
	local n = spec.n
	local scale = spec.r / 3.5
	if (spec.dust or 0) > 0 then
		dustEmitter(main.cyl[max(1, floor(n * 0.42))], spec.dust, scale)
		dustEmitter(main.cyl[max(1, floor(n * 0.78))], spec.dust, scale)
	end
	m.Parent = parent
	return ChalkLegs.wrapLeg(m)
end

function ChalkLegs.wrapLeg(m)
	local spec = {}
	for _, k in ipairs(SPEC_KEYS) do spec[k] = m:GetAttribute(k) end
	local self = setmetatable({model = m, spec = spec}, Leg)
	self.main = ChalkLegs.wrapLine(m.Main)
	self.over = m:FindFirstChild("Over") and ChalkLegs.wrapLine(m.Over)
	self.foot = ChalkLegs.wrapLine(m.Foot)
	self.strands, self.flicks, self.rstrokes = {}, {}, {}
	for k = 1, (spec.strands or 0) do self.strands[k] = ChalkLegs.wrapLine(m["S" .. k]) end
	for k = 1, (spec.flicks or 0) do self.flicks[k] = ChalkLegs.wrapLine(m["K" .. k]) end
	local k = 1
	while m:FindFirstChild("R" .. k) do self.rstrokes[k] = ChalkLegs.wrapLine(m["R" .. k]) k += 1 end
	self.toes = {ChalkLegs.wrapLine(m.Toe1), ChalkLegs.wrapLine(m.Toe2), ChalkLegs.wrapLine(m.Toe3)}
	self.root = m.FootRoot
	self.drips = m:FindFirstChild("Drips")
	self.emitters = {}
	for _, d in ipairs(m.Main:GetDescendants()) do
		if d:IsA("ParticleEmitter") then table.insert(self.emitters, d) end
	end
	self.pts, self.rads, self.orad = {}, {}, {}
	return self
end

local CL_smoother = smoother
local function hash(a, b, c)
	local x = sin(a * 12.9898 + b * 78.233 + c * 37.719) * 43758.5453
	return x - floor(x)
end
-- position + tangent at u (0..1, may overshoot) along evenly spaced nodes
local function sampleAt(pts, n, u)
	local x = u * n
	local p
	if x <= 0 then
		p = pts[1] + (pts[2] - pts[1]) * x
	elseif x >= n then
		p = pts[n + 1] + (pts[n + 1] - pts[n]) * (x - n)
	else
		local i = floor(x)
		p = pts[i + 1]:Lerp(pts[i + 2], x - i)
	end
	return p
end
local function frameAt(pts, n, u, ref)
	local p = sampleAt(pts, n, u)
	local tng = sampleAt(pts, n, u + 0.03) - sampleAt(pts, n, u - 0.03)
	tng = (tng.Magnitude > 1e-5) and tng.Unit or V3(0, -1, 0)
	local n1 = ref - tng * ref:Dot(tng)
	if n1.Magnitude < 1e-3 then n1 = V3(0, 0, 1) - tng * tng.Z end
	n1 = n1.Unit
	return p, tng, n1, tng:Cross(n1)
end
-- a bundle of scribbled chalk strokes along a centre line (the kid going back and forth to thicken the line)
-- bp: {rho0, rho1, r0, r1, turns, a0, a1, b0, b1, seed}
local function strokeBundle(list, pts, n, r, bp, upto, ref, wet, P, C)
	for k, ln in ipairs(list) do
		local sd = bp.seed + k * 7.31
		local a = bp.a0 + (bp.a1 - bp.a0) * hash(sd, 1, 2)
		local b = bp.b0 + (bp.b1 - bp.b0) * hash(sd, 3, 4)
		local ph0 = 2 * pi * hash(sd, 5, 6)
		local om = (hash(sd, 7, 8) - 0.5) * 2 * bp.turns
		local R = r * (bp.rho0 + (bp.rho1 - bp.rho0) * hash(sd, 9, 1))
		local rk = r * (bp.r0 + (bp.r1 - bp.r0) * hash(sd, 2, 9))
		local m = ln.n
		local sp, sr = ln._p or {}, ln._r or {}
		ln._p, ln._r = sp, sr
		for j = 0, m do
			local f = j / m
			local u = a + (b - a) * f
			local p, _, n1, n2 = frameAt(pts, n, u, ref)
			local ph = ph0 + 2 * pi * om * u + 0.7 * noise(sd, u * 3.1, 0.4)
			local wsh = 1 - 0.45 * wet * smooth((u - 0.4) / 0.4)
			local rho = R * (0.72 + 0.4 * noise(sd + 3, u * 4.3, 0.6)) * wsh
			sp[j + 1] = p + (n1 * cos(ph) + n2 * sin(ph)) * rho
			local taper = 0.22 + 0.78 * smooth(min(f, 1 - f) / 0.14)
			sr[j + 1] = rk * (0.8 + 0.35 * noise(sd + 5, u * 5.7, 0.2)) * taper * wsh
		end
		local vis = clamp((upto - max(a, 0)) / max(0.05, b - max(a, 0)), 0, 1)
		if upto >= 0.999 then vis = 1 end
		ln:set(sp, sr, vis, P, C)
	end
end
ChalkLegs.strokeBundle = strokeBundle
ChalkLegs.hash = hash
local function profile(seed, s)
	-- hand-drawn width: slow swell + a little fast wobble, a touch heavier where the stroke started and ended
	local w = 1 + 0.22 * noise(seed, s * 2.6, 0.31) + 0.1 * noise(seed + 17.7, s * 6.1, 0.77)
	w += 0.10 * math.exp(-s * 18) + 0.08 * math.exp(-(1 - s) * 14)
	return w
end
ChalkLegs.profile = profile

-- a: {body = CFrame (world), foot = CFrame (world ground frame under the heel, -Z = toes), bend = Vector3 (world),
--     grow = 0..1, draw = 0..1, wet = 0..1, redraw = 0..1, thick = radius multiplier, t = story time, dust = 0..1}
function Leg:solve(a, P, C)
	local s = self.spec
	local body = a.body
	local hip = body * s.hipL
	local top = body * s.topL
	if s.edgeL then
		-- the drawn line on the wall slides down into the leg as it grows, so a standing leg starts at the bottom edge
		top = body * (s.edgeL + (s.topL - s.edgeL) * lerp(1, 0.1, smooth((a.grow or 1) / 0.3)))
	end
	local g = a.grow or 1
	local thin = lerp(0.3, 1, smooth((a.grow or 1) / 0.2))
	local r = s.r * (a.thick or 1) * thin
	local footCF = a.foot
	local ankle = footCF * V3(0, r * 0.92, 0)
	local knee
	if g <= 0.0005 then
		ankle, knee = hip, hip
	else
		local d = ankle - hip
		local D = d.Magnitude
		local L1, L2 = s.l1 * g, s.l2 * g
		if D < 1e-4 then
			knee = hip
		else
			local dir = d / D
			local k = 1
			if D > (L1 + L2) * 0.999 then k = D / ((L1 + L2) * 0.999) end -- stretch, never slide
			L1, L2 = L1 * k, L2 * k
			local aa = (L1 * L1 - L2 * L2 + D * D) / (2 * D)
			local h = sqrt(max(0, L1 * L1 - aa * aa))
			local b = a.bend - dir * a.bend:Dot(dir)
			if b.Magnitude < 1e-4 then
				local lv = body.LookVector
				b = lv - dir * lv:Dot(dir)
			end
			knee = hip + dir * aa + b.Unit * h
		end
	end
	if a.kneeW and a.kneeW > 0 and g > 0.0005 then
		local target = a.kneeStraight and (hip:Lerp(ankle, 0.5) + body.LookVector * (0.02 * (s.l1 + s.l2) * g)) or a.kneePos
		if target then knee = knee:Lerp(target, a.kneeW) end
	end
	local raw, fil
	if s.edgeL then
		local edge = body * s.edgeL
		raw = {top, edge, hip, knee, ankle}
		fil = {nil, r * 1.2, r * 1.4, 0.09 * min(s.l1, s.l2) * g + r * 0.6}
	else
		raw = {top, hip, knee, ankle}
		fil = {nil, min(r * 2.2, 0.35 * (top - hip).Magnitude + r), 0.09 * min(s.l1, s.l2) * g + r * 0.6}
	end
	local pts = roundResample(raw, fil, s.n, self.pts)
	local n = s.n
	local wet = a.wet or 0
	local redraw = a.redraw or 0
	local rads = self.rads
	local core = (#self.strands > 0) and lerp(1, 0.5, smooth(g / 0.1)) or 1
	for k = 0, n do
		local u = k / n
		local w = profile(s.seed, u)
		if wet > 0 then w *= 1 - 0.5 * wet * CL_smoother((u - 0.36) / 0.5) end
		rads[k + 1] = r * w * core
	end
	if g > 0.0005 then
		local rv, lv = body.RightVector, body.LookVector
		for k = 1, n - 1 do
			local u = k / n
			local env = sin(pi * u) * smooth(u / 0.25) * g
			pts[k + 1] = pts[k + 1] + (rv * noise(s.seed + 31.1, u * 2.6, 0.5) + lv * 0.6 * noise(s.seed + 47.3, u * 2.1, 0.2)) * (r * 0.55 * env)
		end
	end
	local upto = (g <= 0.0005) and (a.draw or 1) or 1
	self.main:setLook(wet > 0.02 and ChalkLegs.WET:Lerp(ChalkLegs.WHITE, 1 - wet) or ChalkLegs.WHITE, wet > 0.02 and 0.08 * wet or 0)
	self.main:set(pts, rads, upto, P, C)
	-- the leg is a bundle of scribbled strokes around a thin core line (sky shows between them)
	local ref = body.RightVector
	if #self.strands > 0 then
		if g < 0.04 then
			for _, ln in ipairs(self.strands) do ln:hide() end
			for _, ln in ipairs(self.flicks) do ln:hide() end
		else
			local shade = (self.main.color or ChalkLegs.WHITE):Lerp(Color3.fromRGB(196, 206, 224), 0.75)
			for k, ln in ipairs(self.strands) do ln:setLook((k % 3 == 0) and shade or self.main.color, self.main.baseT) end
			strokeBundle(self.strands, pts, n, r, {rho0 = 0.68, rho1 = 1.18, r0 = 0.26, r1 = 0.44, turns = 1.3, a0 = -0.05, a1 = 0.06, b0 = 0.93, b1 = 1.05, seed = s.seed}, upto, ref, wet, P, C)
			-- stray short strokes flicking off the line
			for k, ln in ipairs(self.flicks) do
				local sd = s.seed + 91 * k
				local u = (k == 1) and (0.45 + 0.15 * hash(sd, 1, 1)) or (0.8 + 0.12 * hash(sd, 2, 2))
				local p, tng, n1, n2 = frameAt(pts, n, u, ref)
				local ph = 2 * pi * hash(sd, 3, 3)
				local out = n1 * cos(ph) + n2 * sin(ph)
				local p0 = p + out * r * 0.75
				local p1 = p0 + (tng * 0.8 + out * 0.6) * r
				local p2 = p1 + (tng * 0.5 + out * 0.9) * r
				ln:setLook(self.main.color, self.main.baseT)
				ln:set({p0, p1, p2}, {r * 0.24, r * 0.18, r * 0.08}, (upto >= 0.999) and 1 or 0, P, C)
			end
		end
	end
	-- redrawn stroke: twice as thick, drawn from the top down
	if self.over then
		if redraw > 0.0005 and g > 0.0005 then
			local orad = self.orad
			for k = 0, n do orad[k + 1] = r * 0.95 * profile(s.seed + 50, k / n) end
			self.over:set(pts, orad, redraw, P, C)
			if #self.rstrokes == 0 and #self.strands > 0 then
				local st = {color = self.main.color or ChalkLegs.WHITE, material = self.main.cyl[1].Material, variant = self.main.cyl[1].MaterialVariant}
				for k = 1, 8 do self.rstrokes[k] = ChalkLegs.newLine(self.model, "R" .. k, max(6, floor(n * 0.5)), st) end
			end
			-- the little sister's line: twice as many strokes, bolder and messier
			strokeBundle(self.rstrokes, pts, n, r, {rho0 = 0.9, rho1 = 1.75, r0 = 0.36, r1 = 0.66, turns = 2.2, a0 = -0.08, a1 = 0.1, b0 = 0.9, b1 = 1.08, seed = s.seed + 333}, redraw, ref, 0, P, C)
		else
			self.over:hide()
			for _, ln in ipairs(self.rstrokes) do ln:hide() end
		end
	end
	-- foot scribble + three toe lines
	local fs = clamp(g / 0.22, 0, 1)
	if g <= 0.0005 or fs <= 0.01 then
		self.foot:hide()
		for _, tl in ipairs(self.toes) do tl:hide() end
	else
		local thickF = (redraw > 0.5) and 1.5 or 1
		local W = (s.footW or 3.0 * s.r) * fs * thickF
		local Lf = (s.footL or 5.0 * s.r) * fs * thickF
		local rs = 0.36 * s.r * max(fs, 0.4) * thickF
		local list = s.lite and FOOT_LITE or FOOT
		local fp, fr = {}, {}
		for k, xy in ipairs(list) do
			fp[k] = footCF * V3(xy[1] * W * 0.5, rs, xy[2] * Lf)
			fr[k] = rs * (1 + 0.12 * noise(s.seed + k * 3.1, 0.5))
		end
		self.foot:set(fp, fr, 1, P, C)
		for k, toe in ipairs(TOES) do
			local a0, a1 = toe[1], toe[2]
			self.toes[k]:set({footCF * V3(a0[1] * W * 0.5, rs * 0.9, a0[2] * Lf), footCF * V3(a1[1] * W * 0.5, rs * 0.85, a1[2] * Lf)}, {rs * 0.85, rs * 0.75}, 1, P, C)
		end
	end
	P[#P + 1] = self.root
	C[#C + 1] = footCF
	-- dust
	local dustOn = (a.dust or 1) * clamp(g * 3, 0, 1) * (1 - 0.8 * wet * (1 - redraw))
	for _, e in ipairs(self.emitters) do
		local want = (e:GetAttribute("BaseRate") or 10) * dustOn
		if abs(e.Rate - want) > 0.05 then e.Rate = want end
		local en = want > 0.05
		if e.Enabled ~= en then e.Enabled = en end
	end
	-- drips (wet leg)
	if self.drips then
		local dv = wet * (1 - smooth((redraw - 0.2) / 0.6))
		local t = a.t or 0
		local dr = self.drips
		local base = footCF.Position.Y
		for k = 1, 7 do
			local sp, dp = dr["S" .. k], dr["D" .. k]
			if dv < 0.03 or g < 0.05 then
				sp.Transparency, dp.Transparency = 1, 1
			else
				local u = 0.48 + 0.068 * k
				local idx = clamp(floor(u * n) + 1, 2, n)
				local p0 = pts[idx]
				local dir = (pts[idx + 1] - pts[idx - 1]).Unit
				local down = V3(0, -1, 0)
				local dperp = down - dir * down:Dot(dir)
				dperp = (dperp.Magnitude > 1e-3) and dperp.Unit or V3(0, -1, 0)
				local side = body.RightVector * (((k % 3) - 1) * 0.45)
				-- the streak starts ON the underside of the leg and hangs from it
				local top0 = p0 + (dperp + side).Unit * rads[idx] * 0.92
				local len = dv * s.r * (0.5 + 1.1 * ((k * 0.618) % 1))
				local sr = s.r * 0.07 * (0.8 + 0.4 * ((k * 0.37) % 1))
				sp.Size = V3(len, 2 * sr, 2 * sr)
				sp.Transparency = 0.3
				P[#P + 1] = sp
				C[#C + 1] = frameX(top0 - V3(0, len * 0.5, 0), V3(0, -1, 0))
				local ph = ((t * (0.9 + 0.13 * k)) + k * 0.381) % 1
				local fall = max(0, (top0.Y - len) - base)
				local dpos = top0 - V3(0, len + ph * ph * fall, 0)
				local ds = sr * 3.2 * (1 - 0.3 * ph)
				dp.Size = V3(ds, ds * 1.3, ds)
				dp.Transparency = 0.25 + 0.45 * ph
				P[#P + 1] = dp
				C[#C + 1] = CFrame.new(dpos)
			end
		end
		local pud = dr.Puddle
		if dv < 0.03 or g < 0.05 then
			pud.Transparency = 1
		else
			local pr = s.r * (1.5 + 3.5 * dv)
			pud.Size = V3(0.12, 2 * pr, 2 * pr)
			pud.Transparency = 0.25
			P[#P + 1] = pud
			C[#C + 1] = CFrame.new(footCF.Position + V3(0, 0.07, 0)) * CFrame.Angles(0, 0, pi / 2)
		end
	end
	return pts
end

------------------------------------------------------------------ Walker: the shared four-legged solver
-- cfg: hipL[1..4], homeL[1..4] (foot home, base-local, y = 0), l1, l2, r, standH, S (stride), w (swing share),
--      lift, depth, width, off[1..4] (gait phase), sitBackH, sitTilt, sitReach, tipFrontH, tipBackH, tipReach
local Walker = {}
ChalkLegs.Walker = Walker

-- gait phase order: back-left, front-left, back-right, front-right (lateral sequence, one foot up at a time)
ChalkLegs.GAIT_OFF = {0.25, 0.75, 0.0, 0.5}

local function gaitFoot(cfg, i, d)
	-- returns z (base-local, forward = -z), lift 0..1, swing u (or nil)
	if d <= 0 then return 0, 0, nil end
	local S, w, o = cfg.S, cfg.w, cfg.off[i]
	local x = d / S - o
	local n = floor(x)
	local q = x - n
	local function zEnd(k) return -((k + o + w * 0.5 + 0.5) * S) end
	if n < 0 then return 0, 0, nil end
	if q < w then
		local u = q / w
		local z0 = (n == 0) and 0 or zEnd(n - 1)
		local z1 = zEnd(n)
		return lerp(z0, z1, smoother(u)), sin(pi * u ^ 0.8), u
	end
	return zEnd(n), 0, nil
end
Walker.gaitFoot = gaitFoot

-- footfalls between distances d0 and d1: {leg, d, z} (z base-local)
function Walker.footfalls(cfg, d0, d1)
	local out = {}
	for i = 1, 4 do
		local o, S, w = cfg.off[i], cfg.S, cfg.w
		local n0 = floor(d0 / S - o - w) - 1
		for n = max(0, n0), n0 + floor((d1 - d0) / S) + 3 do
			local dl = (n + o + w) * S
			if dl > d0 and dl <= d1 then
				out[#out + 1] = {leg = i, d = dl, z = -((n + o + w * 0.5 + 0.5) * S)}
			end
		end
	end
	table.sort(out, function(x, y) return x.d < y.d end)
	return out
end

local function standCurve(s)
	-- grow front, grow back, height bounce (fraction of standH), shake
	if s <= 0 then return 0, 0, 0, 0 end
	local crack = smooth(seg01(s, 0.0, 0.1))
	local rise = seg01(s, 0.16, 0.86)
	local gf = 0.05 * crack + 0.95 * smoother(clamp(rise * 1.1, 0, 1))
	local gb = 0.05 * crack + 0.95 * smoother(clamp(rise * 1.1 - 0.1, 0, 1))
	local st = seg01(s, 0.86, 1)
	local bounce = 0
	if st > 0 then bounce = sin(st * pi * 2.4) * (1 - st) ^ 1.3 * 0.05 end
	local shake = (1 - seg01(s, 0.02, 0.14)) * seg01(s, 0, 0.02) + 0.6 * (1 - seg01(s, 0.88, 0.97)) * seg01(s, 0.86, 0.88)
	return gf, gb, bounce, shake
end
Walker.standCurve = standCurve
-- story cue points on the stand control (multiply by the stand duration)
ChalkLegs.STAND_CUES = {crack = 0.01, liftOff = 0.06, riseStart = 0.16, top = 0.86, settleThump = 0.905, done = 1.0}

-- Solve the body + four feet. Returns bodyLocal (CFrame, base-local), feet (base-local CFrames), grow[4], bend[4] (base-local), info
function Walker.solve(cfg, p)
	local L = cfg.l1 + cfg.l2
	local s = p.stand or 0
	local d = max(0, p.walk or 0)
	local t = p.t or 0
	local gf, gb, bounce, shake = standCurve(s)
	local grow = {gf, gf, gb, gb}
	local wet = p.wet or {0, 0, 0, 0}
	local redraw = p.redraw or {0, 0, 0, 0}
	-- feet (base-local positions) from the gait, then the squaring-up "stop"
	local feet, lift, swingU = {}, {}, {}
	local stop = p.stop or 0
	for i = 1, 4 do
		local z, lf, u = gaitFoot(cfg, i, d)
		local h = cfg.homeL[i]
		local pos = V3(h.X, 0, h.Z + z)
		if stop > 0 and d > 0 then
			local slot = ({0.25, 0.75, 0.0, 0.5})[i]
			local us = seg01(stop, slot * 0.8, slot * 0.8 + 0.3)
			local target = V3(h.X, 0, h.Z - d)
			local pz = pos.Z
			if u then pz = -((floor(d / cfg.S - cfg.off[i]) + cfg.off[i] + cfg.w * 0.5 + 0.5) * cfg.S) end -- a foot in the air lands first
			pos = V3(h.X, 0, lerp(pz, target.Z, smoother(us)))
			lf = max(lf * (1 - us), (us > 0 and us < 1) and 0.55 * sin(pi * us) or 0)
			if us > 0 then u = (us < 1) and us or nil end
		end
		feet[i], lift[i], swingU[i] = pos, lf, u
	end
	-- body (stand / walk): fit a plane to four wanted hip heights
	local H = cfg.standH
	local hh = {}
	for i = 1, 4 do
		local gi = grow[i]
		local hgt = gi * H * (1 + bounce)
		if d > 0 then
			if swingU[i] then hgt -= cfg.sag * sin(pi * swingU[i]) end
			-- landings jolt the whole body, the landing corner most
			for j = 1, 4 do
				local o, S, w = cfg.off[j], cfg.S, cfg.w
				local x = d / S - o - w
				local n = floor(x)
				for nn = n - 1, n do
					if nn >= 0 then
						local since = (x - nn)
						hgt -= cfg.thump * impulse(since, 0.05) * ((j == i) and 1.0 or 0.55)
					end
				end
			end
		end
		if s >= 1 then hgt += cfg.breathe * sin(2 * pi * t / 3.3) end
		hgt -= (wet[i] or 0) * (1 - (redraw[i] or 0)) * 0.09 * L
		hh[i] = hgt
	end
	local front, back = (hh[1] + hh[2]) / 2, (hh[3] + hh[4]) / 2
	local left, right = (hh[1] + hh[3]) / 2, (hh[2] + hh[4]) / 2
	local avg = (front + back) / 2
	local pitch = asin(clamp((front - back) / cfg.depth, -0.9, 0.9))
	local roll = asin(clamp((right - left) / cfg.width, -0.9, 0.9))
	local sh = shake * cfg.shakeAmt
	local shakeR = sh * (noise(t * 9.1, 1.3) + 0.6 * sin(s * 310))
	local body = CFrame.new(0, avg, -d) * CFrame.Angles(pitch, 0, roll + rad(1) * shakeR) * CFrame.new(sh * 0.4 * noise(t * 13, 2.7) * cfg.r, 0, 0)
	-- per-leg bend (base-local): knees forward, a little outward
	local bend = {}
	for i = 1, 4 do
		local side = (i % 2 == 1) and -1 or 1
		bend[i] = V3(side * 0.18, 0.05, -1)
	end
	-- SIT (dog sit): rear end down on its underside, nose up ~22 deg, back legs folded flat alongside the body
	-- like haunches, front legs straight and close together under the front edge. Leg lengths cheat here.
	local knees = {}
	local sit = p.sit or 0
	if sit > 0 then
		local tilt = rad(cfg.sitTilt)
		local R = CFrame.Angles(tilt, 0, 0)
		local minY = 0
		for _, c in ipairs(cfg.contacts or {}) do
			local y = (R * c).Y
			if y < minY then minY = y end
		end
		local zc = (feet[3].Z + feet[4].Z + feet[1].Z + feet[2].Z) / 4 + cfg.sitBack * L
		local sitBody = CFrame.new(0, cfg.sitGround * L - minY, zc) * R
		local uk = smoother(seg01(sit, 0.25, 0.85))
		for i = 1, 4 do
			local hipP = sitBody * cfg.hipL[i]
			local side = (i % 2 == 1) and -1 or 1
			local target, a0
			if i <= 2 then
				target = V3(hipP.X * cfg.sitFrontIn, 0, hipP.Z - 0.015 * L)
				a0 = (i == 1) and 0.0 or 0.12
				knees[i] = {w = uk, straight = true}
			else
				target = V3(hipP.X + side * 0.05 * L, 0, hipP.Z - cfg.sitFootF * L)
				a0 = (i == 3) and 0.3 or 0.4
				knees[i] = {w = uk, pos = V3(hipP.X + side * 0.09 * L, max(cfg.r * 1.7, hipP.Y * 0.55), hipP.Z - cfg.sitKneeF * L)}
			end
			local us = seg01(sit, a0, a0 + 0.3)
			if us > 0 then
				feet[i] = feet[i]:Lerp(target, smoother(us))
				lift[i] = max(lift[i], 0.55 * sin(pi * us))
			end
		end
		local ub = smoother(seg01(sit, 0.2, 0.84))
		local plop = 0
		local pp = seg01(sit, 0.8, 1)
		if pp > 0 then plop = -sin(pp * pi) * (1 - pp * 0.5) * 0.02 * L end
		body = body:Lerp(sitBody, ub) * CFrame.new(0, plop, 0)
	end
	-- TIP: play-bow for the king's slide (front low, back high, front feet stretched forward)
	local tip = p.tip or 0
	if tip > 0 then
		local zb = (feet[3].Z + feet[4].Z) / 2
		local hb = (cfg.hipL[3] + cfg.hipL[4]) / 2
		local hf = (cfg.hipL[1] + cfg.hipL[2]) / 2
		local fh, bh = cfg.tipFrontH * L, cfg.tipBackH * L
		local pitchT = -asin(clamp((bh - fh) / (hb.Z - hf.Z), -0.95, 0.95))
		local pb = V3(0, bh, zb + 0.02 * L)
		local tipBody = CFrame.new(pb) * CFrame.Angles(pitchT, 0, 0) * CFrame.new(-hb)
		for _, i in ipairs({1, 2}) do
			local hipP = tipBody * cfg.hipL[i]
			local reach = sqrt(max(0, (cfg.tipReach * L) ^ 2 - (hipP.Y - cfg.r) ^ 2))
			local target = V3(cfg.homeL[i].X * 1.05, 0, hipP.Z - reach)
			local a0 = (i == 1) and 0.0 or 0.16
			local us = seg01(tip, a0, a0 + 0.34)
			if us > 0 then
				feet[i] = feet[i]:Lerp(target, smoother(us))
				lift[i] = max(lift[i], 0.6 * sin(pi * us))
			end
		end
		local ut = smoother(seg01(tip, 0.25, 0.95))
		body = body:Lerp(tipBody, ut)
	end
	-- WOBBLE (unsteady after the bucket) + lean toward a wet leg
	local wob = p.wobble or 0
	local leanX, leanZ = 0, 0
	for i = 1, 4 do
		local wv = (wet[i] or 0) * (1 - (redraw[i] or 0))
		leanX += wv * ((i % 2 == 1) and -1 or 1)
		leanZ += wv * ((i <= 2) and -1 or 1)
	end
	local wr = wob * (rad(5.5) * sin(2 * pi * 0.62 * t) + rad(2.2) * sin(2 * pi * 1.7 * t + 1.1)) + rad(3.5) * leanX
	local wp = wob * rad(2.4) * sin(2 * pi * 0.81 * t + 2.3) - rad(2.5) * leanZ
	if wr ~= 0 or wp ~= 0 then
		body = body * CFrame.Angles(wp, 0, -wr) * CFrame.new(wob * 0.015 * L * sin(2 * pi * 0.62 * t), 0, 0)
	end
	-- feet frames
	local feetCF = {}
	for i = 1, 4 do
		local lf = lift[i]
		local f = feet[i]
		feetCF[i] = CFrame.new(f.X, lf * cfg.lift, f.Z) * CFrame.Angles(-rad(14) * lf, 0, 0)
	end
	return body, feetCF, grow, bend, {shake = shake, bounce = bounce, swing = swingU, lift = lift, knees = knees}
end

------------------------------------------------------------------ dust ring (footfall), scrubbable
-- local ring = ChalkLegs.dustRing(parent, scale); ring:set(worldCF, u)  -- u 0 (impact) .. 1 (gone)
local Ring = {}
Ring.__index = Ring
function ChalkLegs.dustRing(parent, scale, n)
	scale = scale or 1
	n = n or 16
	local hub = mk(Enum.PartType.Block, {shadow = false}, "DustRing")
	hub.Size = V3(1, 1, 1)
	local self = setmetatable({hub = hub, n = n, scale = scale, puffs = {}}, Ring)
	for k = 1, n do
		local a = Instance.new("Attachment")
		a.Name = "P" .. k
		a.Parent = hub
		local bb = Instance.new("BillboardGui")
		bb.Name = "B"
		bb.LightInfluence = 0.8
		bb.Size = UDim2.fromScale(6 * scale, 6 * scale)
		bb.MaxDistance = 1e5
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Size = UDim2.fromScale(1, 1)
		im.Image = SMOKE
		im.ImageColor3 = Color3.fromRGB(252, 250, 244)
		im.ImageTransparency = 1
		im.Parent = bb
		bb.Parent = a
		self.puffs[k] = {a = a, bb = bb, im = im, j = (k * 0.618) % 1}
	end
	hub.Parent = parent
	return self
end
function Ring:set(cf, u)
	local s = self.scale
	if u <= 0 or u >= 1 then
		for _, p in ipairs(self.puffs) do p.im.ImageTransparency = 1 end
		return
	end
	self.hub.CFrame = cf
	local e = 1 - (1 - u) ^ 2.6
	for k, p in ipairs(self.puffs) do
		local ang = 2 * pi * k / self.n + p.j * 0.5
		local R = s * (6 + 32 * e * (0.8 + 0.4 * p.j))
		p.a.Position = V3(cos(ang) * R, s * (1.5 + 4 * e + 2 * p.j * e), sin(ang) * R)
		local sz = s * (8 + 18 * e) * (0.8 + 0.5 * p.j)
		p.bb.Size = UDim2.fromScale(sz, sz)
		p.im.ImageTransparency = clamp(0.05 + 0.95 * u ^ 1.25 + (1 - seg01(u, 0, 0.04)) * 0.6, 0, 1)
		p.im.Rotation = 360 * p.j + 40 * u
	end
end
ChalkLegs.Ring = Ring

------------------------------------------------------------------ pond footprint, scrubbable
-- local fp = ChalkLegs.footprint(parent, groundCF, scale); fp:set(fill) -- 0 dry dent .. 1 full pond. scale 1 = castle foot.
local Print = {}
Print.__index = Print
local PRINT = {{0, 0, 5.2}, {0, -6.5, 5.6}, {0, -13, 5.0}, {-6.2, -19.5, 2.2}, {0, -21, 2.3}, {6.2, -19.5, 2.2}}
function ChalkLegs.footprint(parent, cf, scale)
	scale = scale or 1
	local m = Instance.new("Model")
	m.Name = "PondPrint"
	local self = setmetatable({model = m, cf = cf, scale = scale, dents = {}, water = {}, rim = {}}, Print)
	for k, d in ipairs(PRINT) do
		local dent = mk(Enum.PartType.Cylinder, {color = Color3.fromRGB(96, 78, 56), material = Enum.Material.Mud, shadow = false}, "Dent" .. k)
		dent.Transparency = 0
		dent.Size = V3(0.3, 2 * d[3] * scale, 2 * d[3] * scale)
		dent.CFrame = cf * CFrame.new(d[1] * scale, 0.04, d[2] * scale) * CFrame.Angles(0, 0, pi / 2)
		dent.Parent = m
		local rim = mk(Enum.PartType.Cylinder, {color = Color3.fromRGB(245, 245, 238), material = Enum.Material.Sand, shadow = false}, "Rim" .. k)
		rim.Transparency = 0.15
		rim.Size = V3(0.18, 2 * (d[3] + 0.9) * scale, 2 * (d[3] + 0.9) * scale)
		rim.CFrame = cf * CFrame.new(d[1] * scale, 0.02, d[2] * scale) * CFrame.Angles(0, 0, pi / 2)
		rim.Parent = m
		local w = mk(Enum.PartType.Cylinder, {color = Color3.fromRGB(86, 160, 205), material = Enum.Material.Glass, reflectance = 0.15, shadow = false}, "Water" .. k)
		w.Parent = m
		self.dents[k], self.water[k], self.rim[k] = dent, w, rim
	end
	m.Parent = parent
	self:set(0)
	return self
end
function Print:set(fill)
	local s = self.scale
	for k, d in ipairs(PRINT) do
		local w = self.water[k]
		local f = smooth(seg01(fill, (k - 1) * 0.06, 0.7 + (k - 1) * 0.05))
		if f <= 0.01 then
			w.Transparency = 1
		else
			local rr = d[3] * s * (0.55 + 0.42 * f)
			w.Size = V3(0.2, 2 * rr, 2 * rr)
			w.Transparency = 0.55 - 0.3 * f
			w.CFrame = self.cf * CFrame.new(d[1] * s, 0.1 + 0.02 * f, d[2] * s) * CFrame.Angles(0, 0, pi / 2)
		end
	end
end
ChalkLegs.Print = Print

------------------------------------------------------------------ attach: four chalk legs on any building
local Rig = {}
Rig.__index = Rig
ChalkLegs.Rig = Rig

local function collectParts(model, skip)
	local out = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and not (skip and d:IsDescendantOf(skip)) then out[#out + 1] = d end
	end
	return out
end

-- opts: legLength, thickness, facing (CFrame rotation; default the model pivot's), lite (default true),
--       dust (rate per emitter, default 6; 0 = none), seed, stride, parent (where the leg rig goes, default the building)
function ChalkLegs.attach(building, opts)
	opts = opts or {}
	local pivot = building:GetPivot()
	local rot = opts.facing and (opts.facing - opts.facing.Position) or (pivot - pivot.Position)
	local F = CFrame.new(pivot.Position) * rot
	local parts = collectParts(building)
	local mn, mx = V3(1e9, 1e9, 1e9), V3(-1e9, -1e9, -1e9)
	for _, p in ipairs(parts) do
		local cf = F:ToObjectSpace(p.CFrame)
		local h = p.Size / 2
		for _, sx in ipairs({-1, 1}) do
			for _, sy in ipairs({-1, 1}) do
				for _, sz in ipairs({-1, 1}) do
					local c = cf * V3(h.X * sx, h.Y * sy, h.Z * sz)
					mn = V3(min(mn.X, c.X), min(mn.Y, c.Y), min(mn.Z, c.Z))
					mx = V3(max(mx.X, c.X), max(mx.Y, c.Y), max(mx.Z, c.Z))
				end
			end
		end
	end
	local W, Hb, D = mx.X - mn.X, mx.Y - mn.Y, mx.Z - mn.Z
	local base = F * CFrame.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
	local L = opts.legLength or 1.3 * Hb
	local r = (opts.thickness or max(1.2, L * 0.058)) / 2
	local seed = opts.seed or ((#parts * 7.31 + W) % 97)
	-- hips: on the wall face near each bottom corner (found by ray), lines drawn up the wall from the base
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = {building}
	local hipL, topL, homeL, edgeL = {}, {}, {}, {}
	local idx = 0
	for _, sz in ipairs({-1, 1}) do
		for _, sx in ipairs({-1, 1}) do
			idx += 1
			local x = sx * 0.34 * W
			local y = 0.07 * Hb
			local from = base * V3(x, y, sz * (D / 2 + 30))
			local to = base * V3(x, y, 0)
			local hit = workspace:Raycast(from, to - from, rp)
			local zf = sz * D / 2
			if hit then zf = base:PointToObjectSpace(hit.Position).Z end
			edgeL[idx] = V3(x, 0, zf + sz * r * 0.35)
			hipL[idx] = V3(x, 0, zf - sz * r * 1.6)
			topL[idx] = edgeL[idx] + V3(0, min(0.22 * Hb, 0.12 * L), 0)
			homeL[idx] = V3(x, 0, hipL[idx].Z)
		end
	end
	local holder = Instance.new("Model")
	holder.Name = "ChalkLegs"
	local root = mk(Enum.PartType.Block, {shadow = false}, "Root")
	root.Size = V3(1, 1, 1)
	root.CFrame = base
	root.Parent = holder
	holder.PrimaryPart = root
	local lite = opts.lite ~= false
	local style = {color = ChalkLegs.WHITE, material = Enum.Material.Salt, variant = ChalkLegs.CHALK_VARIANT}
	for i = 1, 4 do
		ChalkLegs.newLeg(holder, {
			i = i, hipL = hipL[i], topL = topL[i], edgeL = edgeL[i], l1 = L / 2, l2 = L / 2, r = r, seed = seed + i * 13.7,
			n = lite and 8 or 14, lite = lite, dust = opts.dust or 6, strands = opts.strands or (lite and 4 or 7), flicks = opts.flicks or (lite and 1 or 2),
		}, style)
	end
	local cfg = {
		l1 = L / 2, l2 = L / 2, r = r, standH = 0.93 * L, S = opts.stride or 0.46 * L, w = 0.24, lift = 0.16 * L,
		depth = abs(hipL[3].Z - hipL[1].Z), width = abs(hipL[2].X - hipL[1].X), sag = 0.03 * L, thump = 0.022 * L,
		breathe = 0.004 * L, shakeAmt = 1, sitTilt = 20, sitGround = 0.0, sitBack = 0.12, sitFrontIn = 0.7, sitFootF = 0.22, sitKneeF = 0.42, tipFrontH = 0.2, tipBackH = 0.5, tipReach = 0.9,
	}
	for k, v in pairs(cfg) do holder:SetAttribute("cfg_" .. k, v) end
	for i = 1, 4 do
		holder:SetAttribute("hip" .. i, hipL[i])
		holder:SetAttribute("home" .. i, homeL[i])
	end
	local cn = 0
	for _, x in ipairs({-0.5, 0.5}) do
		for _, z in ipairs({-0.5, 0.5}) do
			cn += 1
			holder:SetAttribute("contact" .. cn, V3(x * W, 0, z * D + (mn.Z + mx.Z) / 2 - (mn.Z + mx.Z) / 2))
		end
	end
	-- remember each building part's offset from the body frame (the base at stand 0)
	for _, p in ipairs(parts) do
		p.Anchored = true
		p:SetAttribute("CLoff", base:ToObjectSpace(p.CFrame))
	end
	if opts.glow ~= false then ChalkLegs.glow(holder, holder) end
	holder:SetAttribute("Building", building.Name)
	holder.Parent = opts.parent or building
	local ov = Instance.new("ObjectValue")
	ov.Name = "BuildingRef"
	ov.Value = building
	ov.Parent = holder
	return ChalkLegs.get(building, holder)
end

local function readCfg(holder)
	local cfg = {hipL = {}, homeL = {}, off = ChalkLegs.GAIT_OFF}
	for k, v in pairs(holder:GetAttributes()) do
		if k:sub(1, 4) == "cfg_" then cfg[k:sub(5)] = v end
	end
	for i = 1, 4 do
		cfg.hipL[i] = holder:GetAttribute("hip" .. i)
		cfg.homeL[i] = holder:GetAttribute("home" .. i)
	end
	cfg.contacts = {}
	local k = 1
	while holder:GetAttribute("contact" .. k) do
		cfg.contacts[k] = holder:GetAttribute("contact" .. k)
		k += 1
	end
	return cfg
end
ChalkLegs.readCfg = readCfg

local cache = setmetatable({}, {__mode = "k"})
-- get the rig for a building that already has legs (works on clones and on the client)
function ChalkLegs.get(building, holder)
	if cache[building] then return cache[building] end
	holder = holder or building:FindFirstChild("ChalkLegs")
	if not holder then
		for _, d in ipairs(workspace:GetDescendants()) do
			if d.Name == "ChalkLegs" and d:FindFirstChild("BuildingRef") and d.BuildingRef.Value == building then holder = d break end
		end
	end
	assert(holder, "ChalkLegs.get: no legs on " .. building:GetFullName())
	local self = setmetatable({building = building, holder = holder, root = holder.Root, legs = {}, P = {}, C = {}}, Rig)
	self.cfg = readCfg(holder)
	for i = 1, 4 do self.legs[i] = ChalkLegs.wrapLeg(holder["Leg" .. i]) end
	self.parts, self.offs = {}, {}
	for _, p in ipairs(collectParts(building, holder)) do
		local o = p:GetAttribute("CLoff")
		if o then
			self.parts[#self.parts + 1] = p
			self.offs[#self.offs + 1] = o
		end
	end
	self.state = {}
	cache[building] = self
	return self
end

-- params: draw, stand, walk, stop, sit, tip, wobble, t, dust, wet {4}, redraw {4}, heading (deg, turns the walk line)
function Rig:pose(p)
	for k, v in pairs(p or {}) do self.state[k] = v end
	local st = self.state
	local base = self.root.CFrame
	if st.heading then base = base * CFrame.Angles(0, rad(st.heading), 0) end
	local bodyL, feetL, grow, bendL, info = Walker.solve(self.cfg, st)
	local body = base * bodyL
	local P, C = self.P, self.C
	table.clear(P)
	table.clear(C)
	local rot = base - base.Position
	for i = 1, 4 do
		self.legs[i]:solve({
			body = body, foot = base * feetL[i], bend = rot * bendL[i], grow = grow[i], draw = seg01(st.draw or 1, (i - 1) * 0.25, i * 0.25),
			wet = st.wet and st.wet[i] or 0, redraw = st.redraw and st.redraw[i] or 0, t = st.t, dust = st.dust,
			kneeW = info.knees[i] and info.knees[i].w, kneeStraight = info.knees[i] and info.knees[i].straight,
			kneePos = info.knees[i] and info.knees[i].pos and (base * info.knees[i].pos),
		}, P, C)
	end
	for k, part in ipairs(self.parts) do
		P[#P + 1] = part
		C[#C + 1] = body * self.offs[k]
	end
	workspace:BulkMoveTo(P, C, Enum.BulkMoveMode.FireCFrameChanged)
	return body
end

function Rig:footfalls(d0, d1)
	local base = self.root.CFrame
	if self.state.heading then base = base * CFrame.Angles(0, rad(self.state.heading), 0) end
	local out = Walker.footfalls(self.cfg, d0, d1)
	for _, f in ipairs(out) do
		local h = self.cfg.homeL[f.leg]
		f.cf = base * CFrame.new(h.X, 0, h.Z + f.z)
	end
	return out
end

-- put the building back where it was and remove the legs
function Rig:detach()
	self:pose({stand = 0, walk = 0, sit = 0, tip = 0, wobble = 0, draw = 1})
	for _, p in ipairs(self.parts) do p:SetAttribute("CLoff", nil) end
	cache[self.building] = nil
	self.holder:Destroy()
end

return ChalkLegs
