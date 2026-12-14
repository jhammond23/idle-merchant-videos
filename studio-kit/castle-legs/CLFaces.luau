-- ReplicatedStorage.CLFaces (Claude, 12-12): the stable boy's own face set for "MY AURA BROKE THE STONE", drawn at runtime into 512x512
-- EditableImages (nothing uploaded), in the house HeroFaceKit layout (eyes at x 192 / 366, y 192; mouth near y 365).
-- unbothered (half-lidded, plain brown eyes, relaxed brows, flat mouth), smirk (corner-of-the-mouth smile), blink, down (eyes lowered),
-- talk0/talk1/talk2/talkO (quiet lip-sync shapes with the same half-lidded eyes). Image left = his right side (the hay corner).
local F = {}
local AS = game:GetService("AssetService")
local NAMES = {unbothered = true, smirk = true, blink = true, down = true, talk0 = true, talk1 = true, talk2 = true, talkO = true, smirkTalk = true,
  silver = true, silverSmirk = true, silverTalk0 = true, silverTalk1 = true, silverTalk2 = true, silverTalkO = true, silverBlink = true}
function F.has(name) return NAMES[name] == true end
local N = 512
local function blend(b, x, y, c, a)
  if a <= 0.003 or x < 0 or y < 0 or x >= N or y >= N then return end
  local i = (y * N + x) * 4
  local da = buffer.readu8(b, i + 3) / 255
  local oa = a + da * (1 - a)
  local function ch(k, s) local d = buffer.readu8(b, i + k); return (s * a + d * da * (1 - a)) / oa end
  buffer.writeu8(b, i, math.clamp(math.floor(ch(0, c[1]) + 0.5), 0, 255))
  buffer.writeu8(b, i + 1, math.clamp(math.floor(ch(1, c[2]) + 0.5), 0, 255))
  buffer.writeu8(b, i + 2, math.clamp(math.floor(ch(2, c[3]) + 0.5), 0, 255))
  buffer.writeu8(b, i + 3, math.clamp(math.floor(oa * 255 + 0.5), 0, 255))
end
local function ellipse(b, cx, cy, rx, ry, c, clip, alpha)
  for y = math.floor(cy - ry - 2), math.ceil(cy + ry + 2) do
    for x = math.floor(cx - rx - 2), math.ceil(cx + rx + 2) do
      local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
      local d = (math.sqrt(dx * dx + dy * dy) - 1) * math.min(rx, ry)
      local a = math.clamp(0.5 - d, 0, 1) * (alpha or 1)
      if clip then a = a * clip(x + 0.5, y + 0.5) end
      blend(b, x, y, c, a)
    end
  end
end
local function seg(b, x1, y1, x2, y2, w, c, alpha)
  local minx, maxx = math.min(x1, x2) - w, math.max(x1, x2) + w
  local miny, maxy = math.min(y1, y2) - w, math.max(y1, y2) + w
  local vx, vy = x2 - x1, y2 - y1; local L2 = vx * vx + vy * vy
  for y = math.floor(miny), math.ceil(maxy) do
    for x = math.floor(minx), math.ceil(maxx) do
      local px, py = x + 0.5 - x1, y + 0.5 - y1
      local t = L2 > 0 and math.clamp((px * vx + py * vy) / L2, 0, 1) or 0
      local ex, ey = px - vx * t, py - vy * t
      local d = math.sqrt(ex * ex + ey * ey) - w / 2
      blend(b, x, y, c, math.clamp(0.5 - d, 0, 1) * (alpha or 1))
    end
  end
end
local function poly(b, pts, w, c, alpha)
  -- a smooth stroke: segments with round joins (drawn into a coverage map so joins don't double up)
  local cov = {}
  local minx, maxx, miny, maxy = 1e9, -1e9, 1e9, -1e9
  for _, p in ipairs(pts) do minx = math.min(minx, p[1]); maxx = math.max(maxx, p[1]); miny = math.min(miny, p[2]); maxy = math.max(maxy, p[2]) end
  for y = math.floor(miny - w), math.ceil(maxy + w) do
    for x = math.floor(minx - w), math.ceil(maxx + w) do
      local best = 1e9
      for k = 1, #pts - 1 do
        local x1, y1, x2, y2 = pts[k][1], pts[k][2], pts[k + 1][1], pts[k + 1][2]
        local ww = w * ((pts[k][3] or 1) + ((pts[k + 1][3] or 1) - (pts[k][3] or 1)) * 0.5)
        local vx, vy = x2 - x1, y2 - y1; local L2 = vx * vx + vy * vy
        local px, py = x + 0.5 - x1, y + 0.5 - y1
        local t = L2 > 0 and math.clamp((px * vx + py * vy) / L2, 0, 1) or 0
        local ex, ey = px - vx * t, py - vy * t
        local wt = w * ((pts[k][3] or 1) * (1 - t) + (pts[k + 1][3] or 1) * t)
        best = math.min(best, math.sqrt(ex * ex + ey * ey) - wt / 2)
      end
      blend(b, x, y, c, math.clamp(0.5 - best, 0, 1) * (alpha or 1))
    end
  end
end
local EYE = {40, 26, 20}          -- very dark brown (plain brown eyes)
local IRIS = {92, 58, 34}
local LINE = {44, 28, 22}
local BROW = {70, 38, 22}
local WHITE = {255, 255, 255}
local EYES = {{192, 192}, {366, 192}}
-- half-lidded eyes: lid = how far the lid comes down (0 = open, 1 = shut); look = vertical gaze offset
local function eyes(b, lid, look, o)
  o = o or {}
  for k, e in ipairs(EYES) do
    local cx, cy = e[1], e[2] + (o.dy or 0)
    local rx, ry = 30, 44
    local top = cy - ry + lid * 2 * ry           -- the lid line height at the centre
    local function lidY(x) local u = (x - cx) / rx; return top + 6 * u * u * (1 - lid) + (k == 1 and -1 or 1) * u * 2 end
    if lid < 0.97 and o.silver then
      -- a silver iris (a darker blue-silver limbal ring, bright silver inside), a dark pupil, two catchlights
      local clip = function(x, y) return math.clamp(y - lidY(x), 0, 1) end
      local ly = (look or 0)
      ellipse(b, cx, cy, rx, ry, {70, 80, 140}, clip)
      ellipse(b, cx + 1, cy + 4 + ly, rx * 0.86, ry * 0.84, {150, 170, 236}, clip)
      ellipse(b, cx + 1, cy + 6 + ly, rx * 0.66, ry * 0.64, {214, 226, 255}, clip)
      ellipse(b, cx + 1, cy + 7 + ly, rx * 0.4, ry * 0.4, {246, 250, 255}, clip)
      ellipse(b, cx + 1, cy + 8 + ly, 8, 11, {34, 36, 72}, clip)
      ellipse(b, cx + 9, cy + 1 + ly, 6, 6, WHITE, function(x, y) return math.clamp(y - lidY(x) - 2, 0, 1) end)
      ellipse(b, cx - 7, cy + 18 + ly, 3, 3, WHITE, function(x, y) return math.clamp(y - lidY(x) - 2, 0, 1) end, 0.85)
    elseif lid < 0.97 then
      local clip = function(x, y) return math.clamp(y - lidY(x), 0, 1) end
      ellipse(b, cx, cy, rx, ry, EYE, clip)
      -- a warm brown iris ring low in the eye, and the two highlights
      ellipse(b, cx + 2, cy + 8 + (look or 0), 20, 26, IRIS, function(x, y) return math.clamp(y - lidY(x), 0, 1) * math.clamp(((x - cx - 2) / 20) ^ 2 + ((y - cy - 8 - (look or 0)) / 26) ^ 2 * 1.0 > 0.38 and 1 or 0, 0, 1) end, 0.55)
      ellipse(b, cx + 9, cy + 6 + (look or 0), 7, 7, WHITE, function(x, y) return math.clamp(y - lidY(x) - 2, 0, 1) end)
      ellipse(b, cx - 8, cy + 22 + (look or 0), 3.5, 3.5, WHITE, function(x, y) return math.clamp(y - lidY(x) - 2, 0, 1) end, 0.85)
    end
    -- the lid line (heavy, with a little flick at the outer corner)
    local pts = {}
    for i = 0, 8 do local x = cx - rx - 3 + i * (2 * rx + 6) / 8; pts[#pts + 1] = {x, lidY(x), 1} end
    poly(b, pts, 9, LINE)
  end
end
local function brows(b, o)
  o = o or {}
  local lift = o.lift or 0
  poly(b, {{154, 126 - lift, 0.8}, {190, 118 - lift, 1.1}, {228, 121 - lift, 0.9}}, 17, BROW)
  poly(b, {{328, 119 - lift - (o.cock or 3), 0.9}, {366, 115 - lift - (o.cock or 3), 1.1}, {404, 121 - lift - (o.cock or 3), 0.8}}, 17, BROW)
end
local function mouth(b, kind)
  if kind == "flat" then
    poly(b, {{232, 364, 0.6}, {268, 367, 1}, {300, 364, 0.8}, {312, 358, 0.5}}, 7, LINE)
  elseif kind == "smirk" then
    poly(b, {{236, 362, 0.6}, {270, 366, 1}, {302, 360, 0.9}, {322, 346, 0.6}}, 7, LINE)
    poly(b, {{316, 352, 0.4}, {326, 344, 0.3}}, 5, LINE, 0.6)
  else
    local open = ({talk1 = {16, 7}, talk2 = {20, 12}, talkO = {12, 12}, smirkTalk = {15, 6}})[kind] or {0, 0}
    if open[1] > 0 then
      ellipse(b, 270, 367, open[1], open[2], {58, 26, 26})
      ellipse(b, 270, 367 + open[2] * 0.45, open[1] * 0.6, open[2] * 0.35, {160, 70, 70}, nil, 0.7)
      poly(b, {{270 - open[1] - 8, 364, 0.5}, {270 - open[1], 365, 0.8}}, 6, LINE)
      poly(b, {{270 + open[1], 365, 0.8}, {270 + open[1] + 8, 362, 0.5}}, 6, LINE)
    else
      poly(b, {{238, 365, 0.6}, {270, 367, 1}, {300, 365, 0.6}}, 7, LINE)
    end
  end
end
local function draw(name)
  local b = buffer.create(N * N * 4)
  local sil = name:sub(1, 6) == "silver"
  if sil then
    local rest = name:sub(7)
    local m = ({[""] = "flat", Smirk = "smirk", Talk0 = "talk0", Talk1 = "talk1", Talk2 = "talk2", TalkO = "talkO"})[rest] or "flat"
    eyes(b, rest == "Blink" and 1.0 or 0.3, 2, {silver = true}); brows(b, rest == "Smirk" and {lift = 2, cock = 6} or nil)
    mouth(b, m)
  elseif name == "blink" then
    eyes(b, 1.0, 0); brows(b)
    mouth(b, "flat")
  elseif name == "down" then
    eyes(b, 0.62, 10); brows(b, {lift = -2})
    mouth(b, "flat")
  elseif name == "smirk" then
    eyes(b, 0.4, 2); brows(b, {lift = 2, cock = 6})
    mouth(b, "smirk")
  elseif name == "smirkTalk" then
    eyes(b, 0.45, 2); brows(b, {lift = 1, cock = 5})
    mouth(b, "smirkTalk")
  elseif name:sub(1, 4) == "talk" then
    eyes(b, 0.46, 2); brows(b)
    mouth(b, name)
  else -- unbothered
    eyes(b, 0.46, 2); brows(b)
    mouth(b, "flat")
  end
  local img = AS:CreateEditableImage({Size = Vector2.new(N, N)})
  img:WritePixelsBuffer(Vector2.zero, Vector2.new(N, N), b)
  return img
end
local cache = _G.CLFIMG or {}; _G.CLFIMG = cache
function F.image(name)
  if not cache[name] then cache[name] = draw(name) end
  return cache[name]
end
-- ===== 12-13 v3: the LIVE face: one EditableImage per head, redrawn whenever its state changes =====
-- p = {lidL, lidR (0 open .. 1 shut; L = image left = his right), gx, gy (gaze offset in px), lift, cock, furrow (brows),
--      j (jaw open 0..1), r (round lips), w (wide), s (corner smile, his left = image right), press (m/b/p lips pressed), silver}
local function eyes2(b, p)
  for k, e in ipairs(EYES) do
    local lid = math.clamp(k == 1 and (p.lidL or 0.46) or (p.lidR or 0.46), 0, 1)
    local cx, cy = e[1], e[2]
    -- v4b: p.sq = a squeezed laugh: the eyes shut tight as thick upward arcs, the cheeks pushing a crescent up under them, crow's feet
    if (p.sq or 0) > 0.5 then
      local pts = {}
      for i = 0, 10 do local u = -1 + i / 5; pts[#pts + 1] = {cx + u * 36, cy + 12 - 22 * (1 - u * u), 1} end
      poly(b, pts, 12, LINE)
      local cr = {}
      for i = 0, 6 do local u = -1 + i / 3; cr[#cr + 1] = {cx + u * 26, cy + 34 - 7 * (1 - u * u), 0.8} end
      poly(b, cr, 5, LINE, 0.45)
      local ox = (k == 1) and -1 or 1
      for m2 = -1, 1 do poly(b, {{cx + ox * 42, cy + 6 + m2 * 9, 0.7}, {cx + ox * 56, cy + 2 + m2 * 15, 0.4}}, 4, LINE, 0.5) end
      continue
    end
    local rx, ry = 30, 44
    local top = cy - ry + lid * 2 * ry
    local function lidY(x) local u = (x - cx) / rx; return top + 6 * u * u * (1 - lid) + (k == 1 and -1 or 1) * u * 2 end
    local clip = function(x, y) return math.clamp(y - lidY(x), 0, 1) end
    local gx, gy = p.gx or 0, (p.gy or 0) + 2
    if lid < 0.97 then
      if p.silver then
        ellipse(b, cx, cy, rx, ry, {70, 80, 140}, clip)
        ellipse(b, cx + 1 + gx * 0.5, cy + 4 + gy, rx * 0.86, ry * 0.84, {150, 170, 236}, clip)
        ellipse(b, cx + 1 + gx * 0.8, cy + 6 + gy, rx * 0.66, ry * 0.64, {214, 226, 255}, clip)
        ellipse(b, cx + 1 + gx, cy + 7 + gy, rx * 0.4, ry * 0.4, {246, 250, 255}, clip)
        ellipse(b, cx + 1 + gx, cy + 8 + gy, 8, 11, {34, 36, 72}, clip)
      elseif p.whites then
        -- the cast: a real eye: the white, a coloured iris with a darker rim, a pupil, a soft lid shadow on the white
        ellipse(b, cx, cy, rx, ry, {236, 230, 224}, clip)
        local ic = p.iris or {96, 70, 46}
        ellipse(b, cx + gx * 1.15, cy + 5 + gy, 19, 21, {math.floor(ic[1] * 0.55), math.floor(ic[2] * 0.55), math.floor(ic[3] * 0.55)}, clip)
        ellipse(b, cx + gx * 1.15, cy + 5 + gy, 16.5, 18.5, ic, clip)
        ellipse(b, cx + gx * 1.2, cy + 5 + gy, 7.5, 8.5, {20, 16, 18}, clip)
        ellipse(b, cx, cy - ry * 0.55 + lid * 2 * ry, rx * 1.05, 9, {150, 120, 110}, clip, 0.22)
      else
        ellipse(b, cx, cy, rx, ry, EYE, clip)
        ellipse(b, cx + 2 + gx, cy + 8 + gy, 20, 26, IRIS, function(x, y) return math.clamp(y - lidY(x), 0, 1) * ((((x - cx - 2 - gx) / 20) ^ 2 + ((y - cy - 8 - gy) / 26) ^ 2 > 0.38) and 1 or 0) end, 0.55)
      end
      -- catchlights stay fixed to the light (they do not follow the gaze)
      ellipse(b, cx + 9, cy + 4 + gy * 0.3, 6.5, 6.5, WHITE, function(x, y) return math.clamp(y - lidY(x) - 2, 0, 1) end)
      ellipse(b, cx - 8, cy + 20 + gy * 0.3, 3.2, 3.2, WHITE, function(x, y) return math.clamp(y - lidY(x) - 2, 0, 1) end, 0.8)
    end
    local pts = {}
    for i = 0, 8 do local x = cx - rx - 3 + i * (2 * rx + 6) / 8; pts[#pts + 1] = {x, lidY(x), 1} end
    poly(b, pts, 9, LINE)
    -- a soft crease above the lid (reads as a lid, not a line drawn on skin)
    if lid < 0.9 then
      local cp = {}
      for i = 0, 6 do local x = cx - rx + 4 + i * (2 * rx - 8) / 6; local u = (x - cx) / rx; cp[#cp + 1] = {x, cy - ry - 7 + 8 * u * u + lid * 18, 0.7} end
      poly(b, cp, 4, LINE, 0.28)
    end
  end
end
local function brows2(b, p)
  local lift, cock, fur, wo = p.lift or 0, p.cock or 3, p.furrow or 0, p.worry or 0
  local bc = p.browC or BROW
  poly(b, {{154, 126 - lift, 0.8}, {190, 118 - lift - wo * 3, 1.1}, {228, 121 - lift + fur * 9 - wo * 11, 0.9}}, p.old and 20 or 17, bc)
  poly(b, {{328, 119 - lift - cock + fur * 9 - wo * 11, 0.9}, {366, 115 - lift - cock - wo * 3, 1.1}, {404, 121 - lift - cock, 0.8}}, p.old and 20 or 17, bc)
  if p.old then
    -- age: faint forehead lines and crow's feet
    for k = 0, 1 do poly(b, {{200, 84 + k * 12 - lift * 0.5, 0.6}, {270, 80 + k * 12 - lift * 0.6, 0.9}, {340, 84 + k * 12 - lift * 0.5, 0.6}}, 3, LINE, 0.22) end
    poly(b, {{140, 188, 0.5}, {130, 196, 0.5}}, 3, LINE, 0.25); poly(b, {{418, 188, 0.5}, {428, 196, 0.5}}, 3, LINE, 0.25)
  end
end
local function mouthP(b, p)
  local j, r, w, s, press = math.clamp(p.j or 0, 0, 1), math.clamp(p.r or 0, 0, 1), math.clamp(p.w or 0, 0, 1), math.clamp(p.s or 0, 0, 1), math.clamp(p.press or 0, 0, 1)
  local cx, cy = 270, 366
  -- v4b: p.mk = mouth scale (1 = as before): bigger lip shapes that read at phone size (width, opening and line weight)
  local mk = math.clamp(p.mk or 1, 0.6, 2)
  local half = 40 * mk * (1 + 0.22 * w - 0.26 * r)      -- v4b: rounding narrows less (an O must still read at phone size)
  local smv, frv = math.clamp(p.sm or 0, 0, 1), math.clamp(p.fr or 0, 0, 1)
  local lx, ly = cx - half - 3 * smv, cy - 1 - 13 * smv * mk + 10 * frv
  local rx_, ry_ = cx + half + 5 * s + 3 * smv, cy - 2 - 15 * s - 13 * smv * mk + 10 * frv
  local open = j * 36 * mk * (1 - 0.6 * press)
  if open < 2.5 then
    poly(b, {{lx, ly, 0.6}, {cx - half * 0.45, cy + 1, 0.9}, {cx, cy + 1.5, 1}, {cx + half * 0.5, cy, 0.9}, {rx_, ry_, 0.6}}, (7 + 2.5 * press) * (0.7 + 0.3 * mk), LINE)
    if s > 0.2 then poly(b, {{rx_ - 3, ry_ + 6, 0.4}, {rx_ + 4, ry_ - 3, 0.3}}, 5, LINE, 0.55 * s) end
  else
    local mrx = half * (0.82 - 0.18 * r); local mry = open * 0.62 + 2
    local mcx, mcy = cx + 3 * s, cy + open * 0.3
    local inside = function(x, y) return math.clamp((1 - math.sqrt(((x - mcx) / mrx) ^ 2 + ((y - mcy) / mry) ^ 2)) * math.min(mrx, mry), 0, 1) end
    ellipse(b, mcx, mcy, mrx, mry, {62, 26, 28})
    if r < 0.55 and j > 0.22 then ellipse(b, mcx, mcy - mry * 0.95, mrx * 0.8, mry * 0.38 + 1, {238, 232, 224}, inside, 0.95) end
    ellipse(b, mcx, mcy + mry * 0.75, mrx * 0.62, mry * 0.42, {170, 78, 80}, inside, 0.8)
    poly(b, {{lx, ly, 0.5}, {mcx - mrx * 0.8, mcy - mry * 0.75, 0.8}, {mcx, mcy - mry - 0.5, 0.9}, {mcx + mrx * 0.8, mcy - mry * 0.75, 0.8}, {rx_, ry_, 0.5}}, 5.5, LINE)
    poly(b, {{mcx - mrx * 0.75, mcy + mry * 0.6, 0.5}, {mcx, mcy + mry + 0.5, 0.8}, {mcx + mrx * 0.75, mcy + mry * 0.6, 0.5}}, 4.5, LINE, 0.55)
  end
end
F.eyes2, F.brows2, F.mouthP = eyes2, brows2, mouthP
-- Gate B: one registry for the whole Play session (the libs are re-required on every stage): a new live face first frees the images of
-- face decals that have left the place, so the client's EditableImage budget does not run out mid-session
local LIVE = _G.CLFLIVE or {}; _G.CLFLIVE = LIVE
local function sweepLive()
  for dk, st in pairs(LIVE) do
    if typeof(dk) ~= "Instance" or not dk:IsDescendantOf(game) then pcall(function() st.img:Destroy() end); LIVE[dk] = nil end
  end
end
local function q(x, st) return math.floor((x or 0) / st + 0.5) end
function F.live(decal, p)
  if not decal then return end
  local st = LIVE[decal]
  if not st then
    sweepLive()
    local ok, img = pcall(function() return AS:CreateEditableImage({Size = Vector2.new(N, N)}) end)
    if not ok or not img then return end
    st = {img = img, buf = buffer.create(N * N * 4)}; LIVE[decal] = st
  end
  decal.TextureContent = Content.fromObject(st.img)
  local key = table.concat({q(p.lidL, 0.03), q(p.lidR, 0.03), q(p.gx, 1), q(p.gy, 1), q(p.lift, 1), q(p.cock, 1), q(p.furrow, 0.1),
    q(p.j, 0.04), q(p.r, 0.1), q(p.w, 0.1), q(p.s, 0.05), q(p.press, 0.2), p.silver and 1 or 0, q(p.sm, 0.05), q(p.fr, 0.05), q(p.worry, 0.1), p.sid or "", p.grey and 1 or 0, q(p.mk, 0.05), q(p.sq, 0.5)}, ",")
  if st.key == key then return end
  st.key = key
  buffer.fill(st.buf, 0, 0)
  -- soft modelling painted under the features: a nose shadow, warm cheeks, a hint of shadow under the lower lip and under the eyes
  local b = st.buf
  ellipse(b, 282, 300, 16, 9, {150, 92, 70}, nil, 0.16)
  poly(b, {{270, 296, 0.6}, {280, 304, 1}, {292, 300, 0.6}}, 6, {150, 96, 76}, 0.35)
  ellipse(b, 150, 300, 44, 28, {230, 120, 110}, nil, 0.10)
  ellipse(b, 396, 300, 44, 28, {230, 120, 110}, nil, 0.10)
  ellipse(b, 272, 398 + (p.j or 0) * 22 * (p.mk or 1) + ((p.mk or 1) - 1) * 10, 26 * (p.mk or 1), 7, {160, 100, 84}, nil, 0.16)
  ellipse(b, 192, 246, 30, 8, {170, 120, 110}, nil, 0.10)
  ellipse(b, 366, 246, 30, 8, {170, 120, 110}, nil, 0.10)
  eyes2(st.buf, p); brows2(st.buf, p); mouthP(st.buf, p)
  if p.grey then      -- Gate B: a drained townsperson's face is grey too (iris, lips, blush), only the hero keeps colour
    local bf = st.buf
    for y = 180, 470 do for x = 90, 470 do
      local i = (y * N + x) * 4
      if buffer.readu8(bf, i + 3) > 0 then
        local l = math.floor(0.3 * buffer.readu8(bf, i) + 0.59 * buffer.readu8(bf, i + 1) + 0.11 * buffer.readu8(bf, i + 2))
        buffer.writeu8(bf, i, l); buffer.writeu8(bf, i + 1, l); buffer.writeu8(bf, i + 2, math.min(255, l + 3))
      end
    end end
  end
  st.img:WritePixelsBuffer(Vector2.zero, Vector2.new(N, N), st.buf)
end

return F
