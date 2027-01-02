-- custom vector icons on a 24-unit grid. p=polyline, l=line, c=circle outline, d=dot, a=arc, s=square outline, R=filled rounded rect
local V = {
	infinity = { { "p", 20.6, 12.0, 20.38, 13.7, 19.79, 15.12, 18.93, 16.11, 17.96, 16.62, 16.98, 16.7, 16.05, 16.44, 15.21, 15.95, 14.46, 15.3, 13.78, 14.54, 13.15, 13.72, 12.57, 12.87, 12.0, 12.0, 11.43, 11.13, 10.85, 10.28, 10.22, 9.46, 9.54, 8.7, 8.79, 8.05, 7.95, 7.56, 7.02, 7.3, 6.04, 7.38, 5.07, 7.89, 4.21, 8.88, 3.62, 10.3, 3.4, 12.0, 3.62, 13.7, 4.21, 15.12, 5.07, 16.11, 6.04, 16.62, 7.02, 16.7, 7.95, 16.44, 8.79, 15.95, 9.54, 15.3, 10.22, 14.54, 10.85, 13.72, 11.43, 12.87, 12.0, 12.0, 12.57, 11.13, 13.15, 10.28, 13.78, 9.46, 14.46, 8.7, 15.21, 8.05, 16.05, 7.56, 16.98, 7.3, 17.96, 7.38, 18.93, 7.89, 19.79, 8.88, 20.38, 10.3, 20.6, 12.0 } },
	["message-circle"] = { { "a", 12, 12, 9, 117, -207 }, { "l", 4, 16.1, 2, 22 }, { "l", 2, 22, 7.9, 20 } },
	image = { { "s", 3, 3, 18, 18 }, { "c", 9, 9, 2 }, { "p", 21, 15, 16, 10, 5, 21 } },
	activity = { { "p", 2, 12, 5.5, 12, 9, 3.5, 15, 20.5, 18.5, 12, 22, 12 } },
	user = { { "c", 12, 7.5, 4 }, { "p", 4.5, 21, 5, 18, 8, 14.5, 16, 14.5, 19, 18, 19.5, 21 } },
	gauge = { { "a", 12, 15, 9, 180, 360 }, { "l", 12, 15, 17, 8.5 }, { "d", 12, 15, 1.7 }, { "l", 3, 15, 5, 15 }, { "l", 19, 15, 21, 15 } },
	signal = { { "R", 3.5, 15, 3.6, 6 }, { "R", 8.5, 11, 3.6, 10 }, { "R", 13.5, 7, 3.6, 14 }, { "R", 18.5, 3, 3.6, 18 } },
	clock = { { "c", 12, 12, 9.5 }, { "p", 12, 6.5, 12, 12, 16, 14.5 } },
	cpu = {
		{ "s", 6, 6, 12, 12 }, { "s", 9.5, 9.5, 5, 5 },
		{ "l", 9.5, 2.5, 9.5, 6 }, { "l", 14.5, 2.5, 14.5, 6 }, { "l", 9.5, 18, 9.5, 21.5 }, { "l", 14.5, 18, 14.5, 21.5 },
		{ "l", 2.5, 9.5, 6, 9.5 }, { "l", 2.5, 14.5, 6, 14.5 }, { "l", 18, 9.5, 21.5, 9.5 }, { "l", 18, 14.5, 21.5, 14.5 },
	},
	list = {
		{ "l", 8.5, 6, 21, 6 }, { "l", 8.5, 12, 21, 12 }, { "l", 8.5, 18, 21, 18 },
		{ "d", 3.8, 6, 1.4 }, { "d", 3.8, 12, 1.4 }, { "d", 3.8, 18, 1.4 },
	},
	chart = { { "R", 4, 13, 4, 8 }, { "R", 10, 5, 4, 16 }, { "R", 16, 9, 4, 12 } },
	grip = {
		{ "d", 9, 6, 1.5 }, { "d", 15, 6, 1.5 }, { "d", 9, 12, 1.5 }, { "d", 15, 12, 1.5 }, { "d", 9, 18, 1.5 }, { "d", 15, 18, 1.5 },
	},
	pulse = { { "p", 1.5, 13, 6, 13, 9, 6, 13, 19, 16, 11, 22.5, 11 } },
}
C.VECTOR_ICONS = V

local function seg(parent, x1, y1, x2, y2, th, extra)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	local f = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2),
		Size = UDim2.fromOffset(len + th * 0.7, th),
		Rotation = math.deg(math.atan2(dy, dx)),
		Parent = parent,
	})
	corner(f, th)
	return f
end

C._paint = setmetatable({}, { __mode = "k" })
C._ikey = setmetatable({}, { __mode = "k" })

--- create an icon. color = theme key (string) or Color3
function C.icon(parent, name, size, color, props)
	size = size or 16
	local holder
	local paint
	local spr = SPRITES[name]
	if spr then
		holder = new("ImageLabel", {
			Size = UDim2.fromOffset(size, size),
			Image = "rbxassetid://" .. tostring(spr[1]),
			ImageRectOffset = Vector2.new(spr[2], spr[3]),
			ImageRectSize = Vector2.new(48, 48),
			Parent = parent,
		})
		paint = function(c)
			holder.ImageColor3 = c
		end
	elseif V[name] then
		holder = new("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent })
		local k = size / 24
		local th = math.max(1.4, size * 2 / 24)
		local fills, strokes = {}, {}
		for _, op in ipairs(V[name]) do
			local kind = op[1]
			if kind == "l" then
				fills[#fills + 1] = seg(holder, op[2] * k, op[3] * k, op[4] * k, op[5] * k, th)
			elseif kind == "p" then
				for i = 2, #op - 3, 2 do
					fills[#fills + 1] = seg(holder, op[i] * k, op[i + 1] * k, op[i + 2] * k, op[i + 3] * k, th)
				end
			elseif kind == "a" then
				local cx, cy, r, a0, a1 = op[2], op[3], op[4], op[5], op[6]
				local n = 14
				local px, py
				for i = 0, n do
					local a = math.rad(a0 + (a1 - a0) * i / n)
					local x, y = cx + r * math.cos(a), cy + r * math.sin(a)
					if px then
						fills[#fills + 1] = seg(holder, px * k, py * k, x * k, y * k, th)
					end
					px, py = x, y
				end
			elseif kind == "c" or kind == "s" then
				local f
				if kind == "c" then
					local r = op[4] * k
					f = new("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromOffset(op[2] * k, op[3] * k),
						Size = UDim2.fromOffset(r * 2, r * 2),
						BackgroundTransparency = 1,
						Parent = holder,
					})
					corner(f, r)
				else
					f = new("Frame", {
						Position = UDim2.fromOffset(op[2] * k, op[3] * k),
						Size = UDim2.fromOffset(op[4] * k, op[5] * k),
						BackgroundTransparency = 1,
						Parent = holder,
					})
					corner(f, math.max(1, 2 * k))
				end
				strokes[#strokes + 1] = new("UIStroke", { Thickness = th, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
			elseif kind == "d" then
				local r = op[4] * k
				local f = new("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(op[2] * k, op[3] * k),
					Size = UDim2.fromOffset(r * 2, r * 2),
					Parent = holder,
				})
				corner(f, r)
				fills[#fills + 1] = f
			elseif kind == "R" then
				local f = new("Frame", {
					Position = UDim2.fromOffset(op[2] * k, op[3] * k),
					Size = UDim2.fromOffset(op[4] * k, op[5] * k),
					Parent = holder,
				})
				corner(f, math.max(1, 1.2 * k))
				fills[#fills + 1] = f
			end
		end
		paint = function(c)
			for _, f in ipairs(fills) do
				f.BackgroundColor3 = c
			end
			for _, s in ipairs(strokes) do
				s.Color = c
			end
		end
	else
		holder = new("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent })
		paint = function() end
	end
	if props then
		for k, v in pairs(props) do
			holder[k] = v
		end
	end
	C._paint[holder] = paint
	if type(color) == "string" then
		C._ikey[holder] = color
		C.watch(holder, function(t)
			paint(t[C._ikey[holder]] or t.text)
		end)
	else
		paint(color or Color3.new(1, 1, 1))
	end
	return holder
end

function C.setIconKey(holder, key)
	C._ikey[holder] = key
	local p = C._paint[holder]
	if p then
		p(C.theme[key] or C.theme.text)
	end
end

--- spinning yin-yang with an accent-gradient outline ring
__rvT1_1.iconLib = C
function C.logo(parent, size, spin)
	local pad_ = 4
	local holder = new("Frame", { Size = UDim2.fromOffset(size + pad_ * 2, size + pad_ * 2), BackgroundTransparency = 1, Parent = parent })
	if C.LogoImage then
		-- icon only: no ring, no glow, no disc
		new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Image = tostring(C.LogoImage), ScaleType = Enum.ScaleType.Fit, Parent = holder })
		return holder
	end
	local glow = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 7, 1, 7), BackgroundTransparency = 1, Parent = holder })
	corner(glow, size + pad_ * 2 + 7)
	local gs = new("UIStroke", { Thickness = math.max(2, size / 9), Transparency = 0.82, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Parent = glow })
	local gg = C.accentGrad(gs, 0)
	local ring = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = holder })
	corner(ring, size + pad_ * 2)
	local rs = new("UIStroke", { Thickness = math.max(1.4, size / 14), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Parent = ring })
	local rg = C.accentGrad(rs, 0)
	local disc = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = holder,
	})
	corner(disc, size)
	new("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(250, 250, 250)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(250, 250, 250)),
			ColorSequenceKeypoint.new(0.501, Color3.fromRGB(8, 8, 9)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 8, 9)),
		}),
		Parent = disc,
	})
	local edge = new("UIStroke", { Thickness = 1, Transparency = 0.55, Parent = disc })
	C.watch(disc, function(t)
		edge.Color = t.isLight and Color3.fromRGB(60, 60, 64) or Color3.fromRGB(255, 255, 255)
	end)
	local h = size / 2
	local top = new("Frame", { Position = UDim2.fromOffset(size / 4, 0), Size = UDim2.fromOffset(h, h), BackgroundColor3 = Color3.fromRGB(250, 250, 250), Parent = disc })
	corner(top, h)
	local bot = new("Frame", { Position = UDim2.fromOffset(size / 4, h), Size = UDim2.fromOffset(h, h), BackgroundColor3 = Color3.fromRGB(8, 8, 9), Parent = disc })
	corner(bot, h)
	local dd = math.max(2, size / 6)
	local d1 = new("Frame", { Position = UDim2.fromOffset(size / 2 - dd / 2, size / 4 - dd / 2), Size = UDim2.fromOffset(dd, dd), BackgroundColor3 = Color3.fromRGB(8, 8, 9), Parent = disc })
	corner(d1, dd)
	local d2 = new("Frame", { Position = UDim2.fromOffset(size / 2 - dd / 2, size * 0.75 - dd / 2), Size = UDim2.fromOffset(dd, dd), BackgroundColor3 = Color3.fromRGB(250, 250, 250), Parent = disc })
	corner(d2, dd)
	if spin ~= false then
		C.addTicker(function(dt)
			if holder.Parent == nil then
				return false
			end
			if not C.reduceMotion then
				disc.Rotation = (disc.Rotation + dt * 32) % 360
				rg.Rotation = (rg.Rotation - dt * 70) % 360
				gg.Rotation = (gg.Rotation + dt * 40) % 360
			end
			return true
		end)
	end
	return holder
end

--- accent rim: gradient stroke whose light slowly travels around the border
function C.rimAccent(parent, thickness)
	local s = new("UIStroke", { Thickness = thickness or 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Parent = parent })
	local g = C.accentGrad(s, 135)
	C.watch(s, function(t)
		if C.clean then
			g.Enabled = false
			s.Thickness = math.min(thickness or 1.2, 1)
			s.Color = t.line
			s.Transparency = math.max(t.lineT - 0.04, 0.8)
			return
		end
		g.Enabled = true
		s.Thickness = thickness or 1.2
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, t.rimT1 - 0.2),
			NumberSequenceKeypoint.new(0.35, t.rimT2),
			NumberSequenceKeypoint.new(0.65, t.rimT3),
			NumberSequenceKeypoint.new(1, t.rimT4 - 0.15),
		})
	end)
	C.addTicker(function(dt)
		if s.Parent == nil then
			return false
		end
		if not C.reduceMotion and not C.clean then
			g.Rotation = (g.Rotation + dt * 16) % 360
		end
		return true
	end)
	return s
end

---------------------------------------------------------------- loading screen
local Splash = {}
Splash.__index = Splash

--- C.Splash{Title, Subtitle} -> obj with :Set(fraction, text), :Finish(minSeconds), :Close()
--- turn "123456" / "rbxassetid://123456" / "https://.../img.png" into something an ImageLabel can show
C._imgCache = {}
function C.resolveImage(src, folder)
	src = tostring(src or "")
	src = string.match(src, "^%s*(.-)%s*$")
	if src == "" then
		return nil, "empty"
	end
	local id = string.match(src, "^rbxassetid://(%d+)$") or string.match(src, "^(%d+)$")
	if id then
		return "rbxassetid://" .. id
	end
	if string.match(src, "^rbxasset://") or string.match(src, "^rbxthumb://") or string.match(src, "^rbxgameasset://") then
		return src
	end
	if not string.match(src, "^https?://") then
		return nil, "not an asset id or link"
	end
	local rid = string.match(src, "[?&]id=(%d+)")
	if rid and string.find(src, "roblox%.com") then
		return "rbxassetid://" .. rid
	end
	if C._imgCache[src] then
		return C._imgCache[src]
	end
	local gca = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset)
	if not gca or type(writefile) ~= "function" then
		return nil, "this executor cannot load links (needs writefile + getcustomasset)"
	end
	local ok, data = pcall(function()
		return game:HttpGet(src)
	end)
	if not ok or type(data) ~= "string" or #data < 16 then
		return nil, "download failed"
	end
	local h = 5381
	for i = 1, #src do
		h = (h * 33 + string.byte(src, i)) % 4294967296
	end
	local ext = string.lower(string.match(src, "%.(%a%a%a%a?)[%?#]?[^/%.]*$") or "png")
	if ext ~= "png" and ext ~= "jpg" and ext ~= "jpeg" and ext ~= "webp" then
		ext = "png"
	end
	folder = folder or "Chiaro"
	local path = folder .. "/bg_" .. tostring(h) .. "." .. ext
	local ok2, res = pcall(function()
		if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(folder) then
			makefolder(folder)
		end
		writefile(path, data)
		return gca(path)
	end)
	if not ok2 or type(res) ~= "string" or res == "" then
		return nil, "could not store the image"
	end
	C._imgCache[src] = res
	return res
end

function C.Splash(o)
	o = o or {}
	local genv = C.genv()
	if genv.__ChiaroSplash and genv.__ChiaroSplash.Close then
		pcall(genv.__ChiaroSplash.Close, genv.__ChiaroSplash, true)
	end
	local self = setmetatable({ t0 = os.clock(), frac = 0 }, Splash)
	genv.__ChiaroSplash = self
	self.tick = C.startTicker()
	local gui = new("ScreenGui", { Name = "ChiaroSplash", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 2147482400 })
	self.gui = gui
	C.mount(gui)
	local dim = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(12, 16, 30), BackgroundTransparency = 1, Parent = gui })
	self.dim = dim
	-- soft halo: stacked translucent circles behind the card (cheap radial glow)
	local halo = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Parent = gui })
	local rings, ringBase = {}, { 0.82, 0.88, 0.92, 0.95, 0.975 }
	for i, d in ipairs({ 300, 390, 490, 600, 720 }) do
		local r = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0), Size = UDim2.fromOffset(d, d), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Parent = halo })
		corner(r, d)
		C.accentGrad(r, 35)
		rings[i] = r
	end
	self.halo, self.rings = halo, rings
	local card = new("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(340, 240), GroupTransparency = 1, Parent = gui })
	self.card = card
	corner(card, 20)
	C.bgGrad(card, 62)
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	-- light from above + accent wash from below
	local top = new("Frame", { Size = UDim2.new(1, 0, 0, 120), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Parent = card })
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(1, 1) }), Parent = top })
	local wash = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 90), BackgroundColor3 = Color3.new(1, 1, 1), Parent = card })
	C.accentGrad(wash, 0)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.82) }), Parent = wash })
	C.rimAccent(card, 1.6)
	C.particles(card, 14)
	local sc = new("UIScale", { Scale = 0.9, Parent = card })
	self.scale = sc
	local logo = C.logo(card, 62)
	logo.AnchorPoint = Vector2.new(0.5, 0)
	logo.Position = UDim2.new(0.5, 0, 0, 22)
	local orbit = {}
	for k = 1, 3 do
		local d = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 4, Parent = card })
		corner(d, 7)
		orbit[k] = d
	end
	C.label(card, o.Title or "Chiaro", 24, "text", { Position = UDim2.fromOffset(0, 96), Size = UDim2.new(1, 0, 0, 30), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, ZIndex = 3 })
	C.label(card, o.Subtitle or "", 12, "muted", { Position = UDim2.fromOffset(0, 128), Size = UDim2.new(1, 0, 0, 16), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
	local track = new("Frame", { Position = UDim2.new(0, 36, 0, 166), Size = UDim2.new(1, -72, 0, 6), ZIndex = 3, ClipsDescendants = true, Parent = card })
	corner(track, 3)
	C.bind(track, "BackgroundColor3", "surface3")
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 4, ClipsDescendants = true, Parent = track })
	corner(fill, 3)
	C.accentGrad(fill, 0)
	self.fill = fill
	local shine = new("Frame", { Size = UDim2.fromOffset(46, 6), Position = UDim2.fromOffset(-46, 0), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 5, Parent = fill })
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }), Parent = shine })
	self.pct = C.label(card, "0%", 11, "text", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -36, 0, 146), Size = UDim2.fromOffset(50, 16), TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.RobotoMono, ZIndex = 3, NoTr = true })
	self.status = C.label(card, "", 11, "muted", { Position = UDim2.fromOffset(0, 180), Size = UDim2.new(1, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
	local tips = { "Tip: press Ctrl + K to search everything", "Tip: drag the corner or edges to resize", "Tip: tap the FPS / ping capsule to show / hide the window", "Tip: Colors tab has backgrounds and effects", "Tip: Effects tab adds real fire, smoke and sparkles" }
	local tipL = C.label(card, tips[1], 10, "dim", { Position = UDim2.fromOffset(0, 210), Size = UDim2.new(1, 0, 0, 16), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
	local tt, tipI = 0, 1
	local st = 0
	local shown = 0
	C.addTicker(function(dt)
		if self.closed then
			return false
		end
		st = st + dt
		shown = shown + (self.frac - shown) * math.min(1, dt * 8)
		self.pct.Text = string.format("%d%%", math.floor(shown * 100 + 0.5))
		for i, r in ipairs(rings) do
			r.BackgroundTransparency = ringBase[i] + 0.03 * math.sin(st * 2.2 - i * 0.7)
		end
		local cx, cy = 170, 22 + 31
		for k, d in ipairs(orbit) do
			local a = st * 1.7 + (k - 1) * 2.0944
			d.Position = UDim2.fromOffset(cx + math.cos(a) * 50, cy + math.sin(a) * 50)
			d.BackgroundColor3 = C.accentAt((k / 3 + st * 0.12) % 1)
		end
		local w = fill.AbsoluteSize.X
		shine.Position = UDim2.fromOffset(-46 + ((st * 0.9) % 1.4) / 1.4 * (w + 92), 0)
		tt = tt + dt
		if tt > 2.4 then
			tt = 0
			tipI = tipI % #tips + 1
			tipL.Text = C.tr(tips[tipI])
		end
		return true
	end)
	C.tween(dim, { BackgroundTransparency = 0.5 }, 0.25)
	C.tween(card, { GroupTransparency = 0 }, 0.25)
	C.tween(sc, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
	return self
end

function Splash:Set(frac, text)
	if self.closed then
		return
	end
	self.frac = math.max(self.frac, frac or 0)
	C.tween(self.fill, { Size = UDim2.fromScale(math.min(1, self.frac), 1) }, 0.2)
	if text then
		self.status.Text = text
	end
end

--- finish, keep the screen up for at least minSeconds in total, then fade out. Returns seconds until closed.
function Splash:Finish(minTotal)
	self:Set(1, "Ready")
	local wait = math.max(0, self.t0 + (minTotal or 1.4) - os.clock()) + 0.2
	task.delay(wait, function()
		self:Close()
	end)
	return wait
end

function Splash:Close(instant)
	if self.closed then
		return
	end
	self.closed = true
	local g = C.genv()
	if g.__ChiaroSplash == self then
		g.__ChiaroSplash = nil
	end
	local function kill()
		self.tick:Disconnect()
		pcall(function()
			self.gui:Destroy()
		end)
	end
	if instant or C.reduceMotion then
		kill()
		return
	end
	self.closed = true
	for _, r in ipairs(self.rings or {}) do
		C.tween(r, { BackgroundTransparency = 1 }, 0.3)
	end
	C.tween(self.card, { GroupTransparency = 1 }, 0.3)
	C.tween(self.scale, { Scale = 1.08 }, 0.3)
	C.tween(self.dim, { BackgroundTransparency = 1 }, 0.3)
	task.delay(0.34, kill)
end

---------------------------------------------------------------- drag helper
--- Makes `handle` draggable. cfg: get()->x,y ; set(x,y) ; onStart ; onEnd(moved) ; threshold (px)
function C.dragify(handle, cfg, maid)
	local UIS = S.UIS
	local dragging, track, sx, sy, ox, oy, moved = false, nil, 0, 0, 0, 0, false
	local thr = cfg.threshold or 4
	local function isPress(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end
	maid:Add(handle.InputBegan:Connect(function(i)
		if not isPress(i) then
			return
		end
		if cfg.canStart and not cfg.canStart(i) then
			return
		end
		dragging, track, moved = true, i, false
		sx, sy = i.Position.X, i.Position.Y
		ox, oy = cfg.get()
		if cfg.onStart then
			cfg.onStart()
		end
	end))
	maid:Add(UIS.InputChanged:Connect(function(i)
		if not dragging then
			return
		end
		if i.UserInputType == Enum.UserInputType.MouseMovement or (i.UserInputType == Enum.UserInputType.Touch and i == track) then
			local dx, dy = i.Position.X - sx, i.Position.Y - sy
			if not moved and (dx * dx + dy * dy) >= thr * thr then
				moved = true
			end
			if moved then
				cfg.set(ox + dx, oy + dy)
			end
		end
	end))
	maid:Add(UIS.InputEnded:Connect(function(i)
		if not dragging then
			return
		end
		if i == track or (i.UserInputType == Enum.UserInputType.MouseButton1 and track.UserInputType == Enum.UserInputType.MouseButton1) then
			dragging = false
			if cfg.onEnd then
				cfg.onEnd(moved)
			end
		end
	end))
end

C.LangChanged = Signal.new()

--- little flag drawn from frames (emoji flags do not render in Roblox). code: "en" (Union Jack), "id" (Indonesia)
function C.flag(parent, code, w, h)
	w, h = w or 24, h or 16
	local f = new("Frame", { Size = UDim2.fromOffset(w, h), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, Parent = parent })
	corner(f, math.max(3, h * 0.22))
	local function bar(cx, cy, bw, bh, col, rot)
		return new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(bw, bh), Rotation = rot or 0, BackgroundColor3 = col, BorderSizePixel = 0, Parent = f })
	end
	if code == "id" then
		bar(w / 2, h / 4, w + 2, h / 2 + 1, Color3.fromRGB(206, 17, 38))
		bar(w / 2, h * 3 / 4, w + 2, h / 2 + 1, Color3.fromRGB(250, 250, 250))
	elseif code == "en" then
		f.BackgroundColor3 = Color3.fromRGB(1, 33, 105)
		local diag = math.sqrt(w * w + h * h) + 6
		local ang = math.deg(math.atan2(h, w))
		bar(w / 2, h / 2, diag, h * 0.2, Color3.new(1, 1, 1), ang)
		bar(w / 2, h / 2, diag, h * 0.2, Color3.new(1, 1, 1), -ang)
		bar(w / 2, h / 2, diag, h * 0.08, Color3.fromRGB(200, 16, 46), ang)
		bar(w / 2, h / 2, diag, h * 0.08, Color3.fromRGB(200, 16, 46), -ang)
		bar(w / 2, h / 2, w + 2, h * 0.34, Color3.new(1, 1, 1))
		bar(w / 2, h / 2, h * 0.34, h + 2, Color3.new(1, 1, 1))
		bar(w / 2, h / 2, w + 2, h * 0.2, Color3.fromRGB(200, 16, 46))
		bar(w / 2, h / 2, h * 0.2, h + 2, Color3.fromRGB(200, 16, 46))
	else
		f.BackgroundColor3 = Color3.fromRGB(110, 114, 124)
	end
	new("UIStroke", { Thickness = 1, Transparency = 0.7, Color = Color3.new(0, 0, 0), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
	return f
end


--[[ Chiaro UI library — data widgets: line/area Chart (hover + touch readout) and sortable Table ]]
do
	local new, corner, pad, list = C.new, C.corner, C.pad, C.list
	local clamp = C.clamp

	local function niceCeil(v)
		if v <= 0 then
			return 1
		end
		local e = 10 ^ math.floor(math.log10(v))
		local m = v / e
		local n
		if m <= 1 then
			n = 1
		elseif m <= 2 then
			n = 2
		elseif m <= 2.5 then
			n = 2.5
		elseif m <= 5 then
			n = 5
		else
			n = 10
		end
		return n * e
	end
	C.niceCeil = niceCeil

	---------------------------------------------------------------- Chart
	local Chart = {}
	Chart.__index = Chart

	--- o: Title, Height, Points, Unit, Format(v)->string, Min, Max (nil = auto), Floor, Refs{{Value,Label}}, Series{{Name,Color,Fill}}, Step(sec/sample), Scale()->number
	function C.Chart(parent, o)
		o = o or {}
		local self = setmetatable({}, Chart)
		self.n = o.Points or 120
		self.unit = o.Unit or ""
		self.fmt = o.Format or function(v)
			return string.format("%.0f", v)
		end
		self.min, self.max, self.floor = o.Min, o.Max, o.Floor or 0
		self.refs = o.Refs or {}
		self.step = o.Step or 0.5
		self.getScale = o.Scale or function()
			return 1
		end
		self.series = {}
		for i, s in ipairs(o.Series or { { Name = "", Color = "s1" } }) do
			self.series[i] = { name = s.Name or "", color = s.Color or "s1", fill = (s.Fill ~= false and i == 1), data = {}, lines = {}, cols = {}, shown = 0, colShown = 0 }
		end
		local H = o.Height or 140
		self.root = new("Frame", { Size = UDim2.new(1, 0, 0, H), BackgroundTransparency = 1, Parent = parent })
		local head = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Parent = self.root })
		local title = C.label(head, o.Title or "", 12, "muted", { Size = UDim2.new(0.5, 0, 1, 0), Font = Enum.Font.GothamSemibold })
		self.title = title
		self.valueLabel = C.label(head, "--", 17, "text", {
			Size = UDim2.new(0.5, 0, 1, 0),
			Position = UDim2.fromScale(0.5, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
			Font = Enum.Font.RobotoMono,
		})
		-- legend (only if more than one series)
		if #self.series > 1 then
			local lg = new("Frame", { Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Parent = head })
			local ll = list(lg, 10, Enum.FillDirection.Horizontal)
			ll.VerticalAlignment = Enum.VerticalAlignment.Center
			title.Visible = false
			self.valueLabel.Visible = false
			for i, s in ipairs(self.series) do
				local item = new("Frame", { Size = UDim2.fromOffset(10, 14), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, LayoutOrder = i, Parent = lg })
				local il = list(item, 5, Enum.FillDirection.Horizontal)
				il.VerticalAlignment = Enum.VerticalAlignment.Center
				local dot = new("Frame", { Size = UDim2.fromOffset(7, 7), Parent = item })
				corner(dot, 8)
				C.bind(dot, "BackgroundColor3", s.color)
				C.label(item, s.name, 11, "muted", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 14), LayoutOrder = 2 })
			end
		end

		local canvas = new("Frame", { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 1, -28), Parent = self.root })
		corner(canvas, 9)
		C.bind(canvas, "BackgroundColor3", "surface")
		C.hair(canvas)
		self.canvas = canvas
		local plot = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, Parent = canvas })
		corner(plot, 9)
		self.plot = plot

		-- grid
		self.grid = {}
		for k = 0, 3 do
			local ln = new("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.93, ZIndex = 1, Parent = plot })
			C.bind(ln, "BackgroundColor3", "line")
			local lb = C.label(plot, "", 10, "dim", { Size = UDim2.fromOffset(60, 12), ZIndex = 1, Font = Enum.Font.RobotoMono })
			lb.Position = UDim2.fromOffset(6, 0)
			self.grid[k] = { ln = ln, lb = lb }
		end
		self.refLines = {}
		for i, r in ipairs(self.refs) do
			local ln = new("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.55, ZIndex = 2, Parent = plot })
			C.bind(ln, "BackgroundColor3", r.Color or "dim")
			local lb = C.label(plot, r.Label or "", 10, r.Color or "dim", { Size = UDim2.fromOffset(60, 12), ZIndex = 2, TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.RobotoMono })
			self.refLines[i] = { ln = ln, lb = lb, value = r.Value }
		end

		-- end marker + cursor
		self.endDot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(7, 7), ZIndex = 4, Visible = false, Parent = plot })
		corner(self.endDot, 8)
		self.cursor = new("Frame", { Size = UDim2.new(0, 1, 1, 0), BackgroundTransparency = 0.5, ZIndex = 5, Visible = false, Parent = plot })
		C.bind(self.cursor, "BackgroundColor3", "text")
		self.tip = new("Frame", { AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0), ZIndex = 6, Visible = false, Parent = plot })
		corner(self.tip, 7)
		pad(self.tip, 7, 5, 7, 5)
		C.bind(self.tip, "BackgroundColor3", "surface3")
		C.hair(self.tip)
		self.tipText = C.label(self.tip, "", 11, "text", {
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.fromOffset(0, 0),
			Font = Enum.Font.RobotoMono,
			ZIndex = 7,
			LineHeight = 1.15,
		})
		self.hit = new("TextButton", { Size = UDim2.fromScale(1, 1), ZIndex = 8, Parent = plot })

		local function setHover(pos)
			local w = plot.AbsoluteSize.X
			if w < 1 then
				return
			end
			local fx = clamp((pos.X - plot.AbsolutePosition.X) / w, 0, 1)
			self.hoverX = fx
			self:_hover()
		end
		self.hit.InputBegan:Connect(function(i)
			local t = i.UserInputType
			if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
				self.hoverTok = (self.hoverTok or 0) + 1
				setHover(i.Position)
			end
		end)
		self.hit.InputChanged:Connect(function(i)
			local t = i.UserInputType
			if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
				setHover(i.Position)
			end
		end)
		self.hit.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch then
				local tok = (self.hoverTok or 0) + 1
				self.hoverTok = tok
				task.delay(1.6, function()
					if self.hoverTok == tok then
						self:_unhover()
					end
				end)
			end
		end)
		self.hit.MouseLeave:Connect(function()
			self:_unhover()
		end)
		plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			self.dirty = true
			self:Render()
		end)
		C.watch(self.root, function()
			self.dirty = true
			if self.root.Parent then
				self:Render()
			end
		end)
		return self
	end

	function Chart:Push(i, v)
		local s = self.series[i]
		if not s or type(v) ~= "number" or v ~= v then
			return
		end
		local d = s.data
		d[#d + 1] = v
		if #d > self.n then
			table.remove(d, 1)
		end
	end

	function Chart:Clear()
		for _, s in ipairs(self.series) do
			s.data = {}
		end
		self:Render()
	end

	function Chart:SetValue(text, colorKey)
		self.valueLabel.Text = text
		if colorKey then
			C.bind(self.valueLabel, "TextColor3", colorKey)
		end
	end

	function Chart:_range()
		local lo, hi = self.floor, self.min and self.max or nil
		if self.max then
			hi = self.max
		else
			local m = 0
			for _, s in ipairs(self.series) do
				for _, v in ipairs(s.data) do
					if v > m then
						m = v
					end
				end
			end
			for _, r in ipairs(self.refs) do
				if r.Value > m and r.Include then
					m = r.Value
				end
			end
			hi = niceCeil(m * 1.12)
		end
		if self.min then
			lo = self.min
		end
		if hi <= lo then
			hi = lo + 1
		end
		return lo, hi
	end

	function Chart:Render()
		local plot = self.plot
		local sc = self.getScale() or 1
		local W, H = plot.AbsoluteSize.X / sc, plot.AbsoluteSize.Y / sc
		if W < 16 or H < 16 then
			self.dirty = true
			return
		end
		self.dirty = false
		local t = C.theme
		local lo, hi = self:_range()
		self.lo, self.hi, self.W, self.H = lo, hi, W, H
		local padT, padB = 16, 6
		local span = H - padT - padB
		local function yOf(v)
			return padT + (1 - (v - lo) / (hi - lo)) * span
		end
		self.yOf = yOf
		for k = 0, 3 do
			local g = self.grid[k]
			local v = lo + (hi - lo) * (1 - k / 3)
			local y = padT + span * (k / 3)
			g.ln.Position = UDim2.fromOffset(0, math.floor(y))
			g.lb.Position = UDim2.fromOffset(6, math.floor(y) - 12)
			g.lb.Text = self.fmt(v)
			g.lb.Visible = k > 0 or true
		end
		for _, r in ipairs(self.refLines) do
			local y = yOf(clamp(r.value, lo, hi))
			local vis = r.value >= lo and r.value <= hi
			r.ln.Visible, r.lb.Visible = vis, vis
			r.ln.Position = UDim2.fromOffset(0, math.floor(y))
			r.lb.Position = UDim2.fromOffset(W - 66, math.floor(y) - 12)
		end
		local n = self.n
		local dx = W / (n - 1)
		for si, s in ipairs(self.series) do
			local d = s.data
			local cnt = #d
			local col = t[s.color] or t.text
			local off = n - cnt
			local px, py
			local nseg = 0
			for j = 1, cnt do
				local x = (off + j - 1) * dx
				local y = yOf(clamp(d[j], lo, hi))
				if px then
					nseg = nseg + 1
					local f = s.lines[nseg]
					if not f then
						f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, Parent = plot })
						s.lines[nseg] = f
					end
					local ddx, ddy = x - px, y - py
					f.Size = UDim2.fromOffset(math.sqrt(ddx * ddx + ddy * ddy) + 1.2, 1.8)
					f.Position = UDim2.fromOffset((x + px) / 2, (y + py) / 2)
					f.Rotation = math.deg(math.atan2(ddy, ddx))
					f.BackgroundColor3 = col
					f.Visible = true
				end
				if s.fill then
					local c = s.cols[j]
					if not c then
						c = new("Frame", { ZIndex = 2, BackgroundTransparency = 0.86, Parent = plot })
						s.cols[j] = c
					end
					c.Position = UDim2.fromOffset(x - dx / 2, y)
					c.Size = UDim2.fromOffset(dx + 0.5, math.max(0, H - y))
					c.BackgroundColor3 = col
					c.Visible = true
				end
				px, py = x, y
			end
			for j = nseg + 1, s.shown do
				if s.lines[j] then
					s.lines[j].Visible = false
				end
			end
			s.shown = nseg
			if s.fill then
				for j = cnt + 1, s.colShown do
					if s.cols[j] then
						s.cols[j].Visible = false
					end
				end
				s.colShown = cnt
			end
			if si == 1 then
				if cnt > 0 then
					self.endDot.Visible = true
					self.endDot.Position = UDim2.fromOffset(px, py)
					self.endDot.BackgroundColor3 = col
				else
					self.endDot.Visible = false
				end
			end
		end
		if self.hoverX then
			self:_hover()
		end
	end

	function Chart:_hover()
		local W = self.W
		if not W or not self.yOf then
			return
		end
		local n = self.n
		local fx = self.hoverX or 1
		local idx = math.floor(fx * (n - 1) + 0.5) + 1
		local first = self.series[1]
		local cnt = #first.data
		idx = clamp(idx, n - cnt + 1, n)
		if cnt == 0 then
			return
		end
		local x = (idx - 1) * (W / (n - 1))
		self.cursor.Position = UDim2.fromOffset(math.floor(x), 0)
		self.cursor.Visible = true
		local lines = {}
		for _, s in ipairs(self.series) do
			local k = idx - (n - #s.data)
			local v = s.data[k]
			if v then
				if #self.series > 1 then
					lines[#lines + 1] = string.format("%s  %s%s", s.name, self.fmt(v), self.unit)
				else
					lines[#lines + 1] = string.format("%s%s", self.fmt(v), self.unit)
				end
			end
		end
		local ago = (n - idx) * self.step
		lines[#lines + 1] = ago < 0.05 and "now" or string.format("-%.0fs", ago)
		self.tipText.Text = table.concat(lines, "\n")
		self.tip.Visible = true
		local tw = self.tip.AbsoluteSize.X / (self.getScale() or 1)
		if tw < 20 then
			tw = 70
		end
		local tx = x + 10
		if tx + tw > W - 4 then
			tx = x - 10 - tw
		end
		self.tip.Position = UDim2.fromOffset(math.max(4, tx), 6)
	end

	function Chart:_unhover()
		self.hoverX = nil
		self.cursor.Visible = false
		self.tip.Visible = false
	end

	---------------------------------------------------------------- Table
	local Table = {}
	Table.__index = Table

	--- o: Columns{{Key,Name,Width,Align,Format(v,row),Color(v,row)->themeKey,Mono}}, Rows(visible, default 7), RowHeight, Searchable, Sort{Key,Desc}, OnRow(row), Empty text
	function C.Table(parent, o)
		local self = setmetatable({}, Table)
		self.cols = o.Columns
		self.visibleRows = o.Rows or 7
		self.rowH = o.RowHeight or (C.touch and 30 or 26)
		self.onRow = o.OnRow
		self.sortKey = o.Sort and o.Sort.Key or nil
		self.sortDesc = o.Sort and o.Sort.Desc or false
		self.filter = ""
		self.rows = {}
		self.view = {}
		self.pool = {}
		self.shown = 0
		self.searchable = o.Searchable
		local topH = o.Searchable and 34 or 0
		local headH = 26
		local totalH = topH + headH + self.rowH * self.visibleRows + 2
		if o.AutoHeight then
			self.autoH = true
		end
		self.root = new("Frame", { Size = UDim2.new(1, 0, 0, totalH), BackgroundTransparency = 1, Parent = parent })
		self.topH, self.headH = topH, headH
		if o.Searchable then
			local box = new("Frame", { Size = UDim2.new(1, 0, 0, 28), Parent = self.root })
			corner(box, 8)
			C.bind(box, "BackgroundColor3", "surface")
			C.hair(box)
			local ic = C.icon(box, "search", 14, "dim")
			ic.Position = UDim2.new(0, 9, 0.5, -7)
			local tb = new("TextBox", {
				Position = UDim2.fromOffset(30, 0),
				Size = UDim2.new(1, -90, 1, 0),
				PlaceholderText = o.SearchPlaceholder or "Filter",
				ClearTextOnFocus = false,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextSize = 12,
				Parent = box,
			})
			C.bind(tb, "TextColor3", "text")
			C.bind(tb, "PlaceholderColor3", "dim")
			self.count = C.label(box, "", 11, "dim", { Size = UDim2.new(0, 56, 1, 0), Position = UDim2.new(1, -62, 0, 0), TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.RobotoMono })
			tb:GetPropertyChangedSignal("Text"):Connect(function()
				self.filter = string.lower(tb.Text)
				self:_apply()
			end)
		end
		local frame = new("Frame", { Position = UDim2.fromOffset(0, topH), Size = UDim2.new(1, 0, 1, -topH), ClipsDescendants = true, Parent = self.root })
		corner(frame, 9)
		C.bind(frame, "BackgroundColor3", "surface")
		C.hair(frame)
		-- header
		local head = new("Frame", { Size = UDim2.new(1, 0, 0, headH), Parent = frame })
		C.bind(head, "BackgroundColor3", "surface2")
		local sum = 0
		for _, c in ipairs(self.cols) do
			sum = sum + (c.Width or 1)
		end
		self.colX = {}
		local acc = 0
		self.headBtns = {}
		for i, c in ipairs(self.cols) do
			local w = (c.Width or 1) / sum
			self.colX[i] = { acc, w }
			local b = new("TextButton", { Position = UDim2.fromScale(acc, 0), Size = UDim2.new(w, 0, 1, 0), Parent = head })
			local txt = C.label(b, c.Name or c.Key, 11, "muted", {
				Size = UDim2.new(1, -14, 1, 0),
				Position = UDim2.fromOffset(8, 0),
				Font = Enum.Font.GothamSemibold,
				TextXAlignment = (c.Align == "Right" and Enum.TextXAlignment.Right) or (c.Align == "Center" and Enum.TextXAlignment.Center) or Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			local arrow = C.icon(b, "chevron-up", 10, "text", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Visible = false })
			self.headBtns[i] = { txt = txt, arrow = arrow, key = c.Key }
			if c.Sortable ~= false then
				b.MouseButton1Click:Connect(function()
					if self.sortKey == c.Key then
						self.sortDesc = not self.sortDesc
					else
						self.sortKey, self.sortDesc = c.Key, (c.Align == "Right")
					end
					self:_apply()
				end)
			end
			acc = acc + w
		end
		self.body = new("ScrollingFrame", {
			Position = UDim2.fromOffset(0, headH),
			Size = UDim2.new(1, 0, 1, -headH),
			CanvasSize = UDim2.fromOffset(0, 0),
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ElasticBehavior = Enum.ElasticBehavior.Never,
			BorderSizePixel = 0,
			Parent = frame,
		})
		C.bind(self.body, "ScrollBarImageColor3", "muted")
		self.empty = C.label(self.body, o.Empty or "No data", 12, "dim", { Size = UDim2.new(1, 0, 0, 40), TextXAlignment = Enum.TextXAlignment.Center, Visible = false })
		C.watch(self.root, function()
			self.cache = {}
			if self.root.Parent then
				self:_apply()
			end
		end)
		return self
	end

	function Table:_row(i)
		local r = self.pool[i]
		if r then
			return r
		end
		local f = new("TextButton", {
			Position = UDim2.fromOffset(0, (i - 1) * self.rowH),
			Size = UDim2.new(1, 0, 0, self.rowH),
			BackgroundTransparency = 1,
			Parent = self.body,
		})
		local cells = {}
		for ci, c in ipairs(self.cols) do
			local cx = self.colX[ci]
			cells[ci] = C.label(f, "", c.Mono and 11 or 12, "text", {
				Position = UDim2.new(cx[1], 8, 0, 0),
				Size = UDim2.new(cx[2], -14, 1, 0),
				TextXAlignment = (c.Align == "Right" and Enum.TextXAlignment.Right) or (c.Align == "Center" and Enum.TextXAlignment.Center) or Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Font = c.Mono and Enum.Font.RobotoMono or Enum.Font.GothamMedium,
			})
		end
		r = { f = f, cells = cells, idx = i }
		f.MouseEnter:Connect(function()
			f.BackgroundTransparency = 0.88
			f.BackgroundColor3 = C.theme.text
		end)
		f.MouseLeave:Connect(function()
			f.BackgroundTransparency = (i % 2 == 0) and 0.95 or 1
		end)
		f.MouseButton1Click:Connect(function()
			if self.onRow and r.row then
				self.onRow(r.row)
			end
		end)
		self.pool[i] = r
		return r
	end

	local function cmp(a, b)
		if a == b then
			return 0
		end
		if a == nil then
			return 1
		end
		if b == nil then
			return -1
		end
		if type(a) == "string" or type(b) == "string" then
			a, b = string.lower(tostring(a)), string.lower(tostring(b))
		end
		return a < b and -1 or 1
	end

	function Table:SetRows(rows)
		self.rows = rows or {}
		self:_apply()
	end

	function Table:_apply()
		local t = C.theme
		local view = {}
		local f = self.filter
		for _, row in ipairs(self.rows) do
			local ok = true
			if f ~= "" then
				ok = false
				for _, c in ipairs(self.cols) do
					local v = row[c.Key]
					if v ~= nil and string.find(string.lower(tostring(v)), f, 1, true) then
						ok = true
						break
					end
				end
			end
			if ok then
				view[#view + 1] = row
			end
		end
		if self.sortKey then
			local key, desc = self.sortKey, self.sortDesc
			local idx = {}
			for i, r in ipairs(view) do
				idx[r] = i
			end
			table.sort(view, function(a, b)
				local c = cmp(a[key], b[key])
				if c == 0 then
					return idx[a] < idx[b]
				end
				if desc then
					return c > 0
				end
				return c < 0
			end)
		end
		self.view = view
		for ci, h in ipairs(self.headBtns) do
			local active = self.sortKey == h.key
			h.arrow.Visible = active
			h.arrow.Rotation = self.sortDesc and 180 or 0
			h.txt.TextColor3 = active and t.text or t.muted
		end
		local cache = self.cache or {}
		self.cache = cache
		for i, row in ipairs(view) do
			local r = self:_row(i)
			r.row = row
			if not r.f.Visible then
				r.f.Visible = true
			end
			r.f.BackgroundColor3 = t.text
			r.f.BackgroundTransparency = (i % 2 == 0) and 0.95 or 1
			for ci, c in ipairs(self.cols) do
				local v = row[c.Key]
				local txt = c.Format and c.Format(v, row) or (v == nil and "-" or tostring(v))
				local ck = c.Color and c.Color(v, row) or "text"
				local cell = r.cells[ci]
				local sig = txt .. "|" .. ck
				if cache[cell] ~= sig then
					cache[cell] = sig
					cell.Text = txt
					cell.TextColor3 = t[ck] or t.text
				end
			end
		end
		for i = #view + 1, self.shown do
			if self.pool[i] then
				self.pool[i].f.Visible = false
				self.pool[i].row = nil
			end
		end
		self.shown = #view
		self.body.CanvasSize = UDim2.fromOffset(0, #view * self.rowH)
		self.empty.Visible = #view == 0
		if self.count then
			self.count.Text = string.format("%d/%d", #view, #self.rows)
		end
	end

	function Table:SetSort(key, desc)
		self.sortKey, self.sortDesc = key, desc and true or false
		self:_apply()
	end
end

--[[ Chiaro UI library — window, tabs, sections, components, notifications, floating widgets ]]
do
	local new, corner, pad, list, clamp = C.new, C.corner, C.pad, C.list, C.clamp
	local S = C.S
	local UIS = S.UIS
	local Maid, Signal = C.Maid, C.Signal
	local H_LEFT, H_RIGHT, H_CENTER = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Center

	local Window = {}
	Window.__index = Window
	local Tab = {}
	Tab.__index = Tab
	local Section = {}
	Section.__index = Section

	local function rowH()
		return C.touch and 36 or 30
	end

	local function isPress(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end

	local function keyName(v)
		if v == nil then
			return "None"
		end
		local n = v.Name
		if n == "MouseButton1" then
			return "Mouse 1"
		elseif n == "MouseButton2" then
			return "Mouse 2"
		elseif n == "MouseButton3" then
			return "Mouse 3"
		end
		return n
	end

	local function enumToString(v)
		if v == nil then
			return ""
		end
		return tostring(v.EnumType) .. "." .. v.Name
	end
	local function stringToEnum(s)
		if typeof(s) == "EnumItem" then
			return s
		end
		if type(s) ~= "string" or s == "" then
			return nil
		end
		local kind, name = string.match(s, "^(%w+)%.(%w+)$")
		if not kind then
			return nil
		end
		local ok, v = pcall(function()
			return Enum[kind][name]
		end)
		if ok then
			return v
		end
		return nil
	end

	local mount = C.mount

	---------------------------------------------------------------- window
	function C:CreateWindow(o)
		o = o or {}
		local genv = C.genv()
		local prev = genv.__ChiaroInstance
		if prev and prev.Destroy then
			pcall(prev.Destroy, prev)
		end
		local self = setmetatable({}, Window)
		genv.__ChiaroInstance = self
		self.maid = Maid.new()
		self.tabs, self.flags, self.flagOrder, self.binds = {}, {}, {}, {}
		self.halves, self.grids, self.floats = {}, {}, {}
		self.index = {}
		self.settings = {
			clamp = o.ClampToScreen ~= false,
			scale = o.Scale or 1,
			opacity = o.Opacity or 1,
			compact = o.Compact or "Auto",
			orb = o.Orb ~= false,
			nav = o.Nav or "Sidebar",
			dockEdge = o.DockEdge or "Bottom",
			hideName = false,
		}
		self.toggleKey = o.ToggleKey or Enum.KeyCode.RightShift
		self.state = "open"
		self.shaded = false
		self.Destroyed = Signal.new()
		self.PinsChanged = Signal.new()
		self.pins = {}
		self.LayoutChanged = Signal.new()
		self.StateChanged = Signal.new()
		self.title = o.Title or "Chiaro"
		self.configDir = o.ConfigFolder or "Chiaro"
		C.opq = self.settings.opacity
		if o.Theme and C.Themes[o.Theme] then
			C.base, C.themeName = C.Themes[o.Theme], o.Theme
			C.rebuildTheme()
		end
		self.settings.resizable = o.Resizable ~= false
		self.maid:Add(C.startTicker())

		local gui = new("ScreenGui", {
			Name = "Chiaro_" .. tostring(math.random(1000, 9999)),
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 2147481000,
		})
		self.gui = gui
		mount(gui)

		local root = new("Frame", { Name = "Window", Size = UDim2.fromOffset(680, 420), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, ZIndex = 30, Parent = gui })
		self.root = root
		self.uiscale = new("UIScale", { Scale = 1, Parent = root })
		local body = new("Frame", { Name = "Body", Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Parent = root })
		self.body = body
		corner(body, 14)
		C.watch(body, function(t)
			body.BackgroundColor3 = Color3.new(1, 1, 1)
			body.BackgroundTransparency = 1 - C.opq * (C.glass and 0.8 or 1)
		end)
		C.bgGrad(body, 62)
		-- background layer: pattern + custom image + dim (sits under everything)
		self.bgLayer = new("Frame", { Name = "Background", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 0, Parent = body })
		corner(self.bgLayer, 14)
		self.bgPattern = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Parent = self.bgLayer })
		self.bgImage = new("ImageLabel", { Size = UDim2.fromScale(1, 1), ImageTransparency = 1, ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 0, Parent = self.bgLayer })
		corner(self.bgImage, 14)
		self.bgDim = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 0, Parent = self.bgLayer })
		self.bg = { style = "None", visible = 0.6, dim = 0.3, fit = "Fill", speed = 1 }
		self.rimPlain = C.rim(body, 1.2)
		self.rimAcc = C.rimAccent(body, 1.5)
		self.rimPlain.Enabled = false
		self.particles = C.particles(body, 14)
		-- liquid glass: soft specular blob, moving light band, caustic glow bottom-right, inner rim
		do
			local lg = new("Frame", { Name = "LiquidGlass", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1, ClipsDescendants = true, Parent = body })
			corner(lg, 14)
			local spec = new("Frame", { Position = UDim2.fromScale(-0.12, -0.3), Size = UDim2.fromScale(0.95, 0.8), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0, Parent = lg })
			new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = spec })
			new("UIGradient", { Rotation = 65, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.55, 0.9), NumberSequenceKeypoint.new(1, 1) }), Parent = spec })
			local caus = new("Frame", { Position = UDim2.fromScale(0.4, 0.5), Size = UDim2.fromScale(0.9, 0.9), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, BorderSizePixel = 0, Parent = lg })
			new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = caus })
			new("UIGradient", { Rotation = 235, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.5, 0.92), NumberSequenceKeypoint.new(1, 1) }), Parent = caus })
			local band = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(-0.4, 0.5), Size = UDim2.fromScale(0.22, 1.8), Rotation = 18, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, BorderSizePixel = 0, Parent = lg })
			new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1) }), Parent = band })
			local inner = new("Frame", { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), BackgroundTransparency = 1, Parent = lg })
			corner(inner, 12)
			local ist = new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Parent = inner })
			new("UIGradient", { Rotation = 135, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.4, 0.95), NumberSequenceKeypoint.new(1, 0.82) }), Parent = ist })
			C.glassFrame = lg
			lg.Visible = C.glass == true
			C.watch(lg, function(t)
				spec.BackgroundColor3, caus.BackgroundColor3, band.BackgroundColor3, ist.Color = t.rim, t.rim, t.rim, t.rim
				lg.Visible = C.glass == true
			end)
			C.glassTick = function(tm)
				if not lg.Visible then return end
				band.Position = UDim2.fromScale(-0.3 + ((tm * 0.07) % 1.8), 0.5)
			end
		end

		-- top sheen (light falling from above)
		local sheen = new("Frame", { Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 0, 70), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 0, Parent = body })
		corner(sheen, 13)
		local sg = new("UIGradient", { Rotation = 90, Parent = sheen })
		C.watch(sheen, function(t)
			sheen.BackgroundColor3 = t.rim
			sg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, t.sheenT), NumberSequenceKeypoint.new(1, 1) })
		end)
		-- light sweep played when the window opens
		local sweep = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(-120, 210), Size = UDim2.fromOffset(90, 900), Rotation = 18, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Visible = false, Parent = body })
		new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.9), NumberSequenceKeypoint.new(1, 1) }), Parent = sweep })
		C.bind(sweep, "BackgroundColor3", "rim")
		self.sweepFrame = sweep

		-- title bar
		local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, ZIndex = 2, Parent = body })
		self.bar = bar
		local drag = new("Frame", { Size = UDim2.new(1, -160, 1, 0), BackgroundTransparency = 1, Parent = bar })
		self.drag = drag
		-- profile block (avatar + names + id), game name in the middle
		local avBtn = new("TextButton", { Visible = false, Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(30, 30), Text = "", BackgroundTransparency = 0, ClipsDescendants = true, Parent = drag })
		corner(avBtn, 15)
		C.bind(avBtn, "BackgroundColor3", "surface3")
		local avInit = C.label(avBtn, "", 14, "muted", { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, NoTr = true })
		local avImg = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = "", Parent = avBtn })
		local avRing = new("Frame", { Visible = false, Position = UDim2.fromOffset(11, 7), Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Parent = drag })
		corner(avRing, 16)
		C.rimAccent(avRing, 1.5)
		local nameL = C.label(drag, "", 13, "text", { Visible = false, Position = UDim2.fromOffset(50, 4), Size = UDim2.fromOffset(150, 17), RichText = true, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.GothamBold, NoTr = true })
		local idL = C.label(drag, "", 10, "dim", { Visible = false, Position = UDim2.fromOffset(50, 22), Size = UDim2.fromOffset(150, 14), RichText = true, Font = Enum.Font.RobotoMono, TextTruncate = Enum.TextTruncate.AtEnd, NoTr = true })
		local function mini(icon, x)
			local b = new("TextButton", { Visible = false, Position = UDim2.fromOffset(x, 13), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Text = "", Parent = drag })
			corner(b, 6)
			local ic = C.icon(b, icon, 13, "muted", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
			b.MouseEnter:Connect(function()
				b.BackgroundColor3 = C.theme.text
				b.BackgroundTransparency = 0.9
			end)
			b.MouseLeave:Connect(function()
				b.BackgroundTransparency = 1
			end)
			return b, ic
		end
		local eyeBtn, eyeIcon = mini("eye", 204)
		local slash = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(17, 2), Rotation = -45, BackgroundColor3 = Color3.new(1, 1, 1), Visible = false, ZIndex = 5, Parent = eyeBtn })
		C.bind(slash, "BackgroundColor3", "text")
		local copyBtn = mini("copy", 226)
		self.profile = { avatar = avImg, initial = avInit, name = nameL, id = idL, eye = eyeBtn, eyeIcon = eyeIcon, copy = copyBtn, slash = slash, widgets = {}, data = nil }
		local hl = C.logo(drag, 26)
		hl.AnchorPoint = Vector2.new(0, 0.5)
		hl.Position = UDim2.new(0, 14, 0.5, 0)
		self.headerLogo = hl
		self.titleLabel = C.label(bar, self.title, 12, "muted", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(260, 18), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2, NoTr = true })
		self.subLabel = C.label(drag, o.Subtitle or "", 11, "muted", { Visible = false, Size = UDim2.fromOffset(1, 1) })
		eyeBtn.MouseButton1Click:Connect(function()
			self:SetNameHidden(not self.settings.hideName)
		end)
		copyBtn.MouseButton1Click:Connect(function()
			local d = self.profile.data
			if d then
				self:_copyText(d.username or "", "Username copied")
			end
		end)
		avBtn.MouseButton1Click:Connect(function()
			local d = self.profile.data
			if d and d.userId then
				self:_copyText(tostring(d.userId), "User ID copied")
			end
		end)
		local btns = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.fromOffset(190, 46), BackgroundTransparency = 1, Parent = bar })
		local bl = list(btns, 4, Enum.FillDirection.Horizontal)
		bl.HorizontalAlignment = Enum.HorizontalAlignment.Right
		bl.VerticalAlignment = Enum.VerticalAlignment.Center
		local function tbtn(icon, order, cb)
			local b = new("TextButton", { Size = UDim2.fromOffset(34, 34), LayoutOrder = order, BackgroundTransparency = 1, Parent = btns })
			corner(b, 9)
			local ic = C.icon(b, icon, 16, "muted", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
			b.MouseEnter:Connect(function()
				b.BackgroundColor3 = C.theme.text
				b.BackgroundTransparency = 0.9
			end)
			b.MouseLeave:Connect(function()
				b.BackgroundTransparency = 1
			end)
			b.MouseButton1Click:Connect(cb)
			return b, ic
		end
		tbtn("search", 0, function()
			self:OpenSpotlight()
		end)
		local online = new("TextButton", { Visible = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -202, 0, 23), Size = UDim2.fromOffset(58, 24), Text = "", AutoButtonColor = false, BackgroundTransparency = 0.9, BackgroundColor3 = Color3.fromRGB(70, 220, 130), Parent = bar })
		corner(online, 12)
		local odot = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = Color3.fromRGB(70, 220, 130), Parent = online })
		corner(odot, 4)
		local ohalo = new("UIStroke", { Color = Color3.fromRGB(70, 220, 130), Thickness = 3, Transparency = 0.7, Parent = odot })
		local onum = C.label(online, "", 12, "text", { Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -28, 1, 0), Font = Enum.Font.GothamBold, NoTr = true })
		self.onlinePill = { btn = online, num = onum, halo = ohalo }
		local shadeBtn, shadeIcon = tbtn("chevron-up", 1, function()
			self:SetShaded(not self.shaded)
		end)
		local maxBtn, maxIcon = tbtn("square", 2, function()
			self:SetMaximized(not self.maximized)
		end)
		self.maxIcon = maxIcon
		self.restoreIcon = C.icon(maxBtn, "copy", 16, "muted", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false })
		for im, id in pairs({ [maxIcon] = "107643532357936", [self.restoreIcon] = "115135316516120" }) do
			im.ImageRectOffset, im.ImageRectSize = Vector2.new(0, 0), Vector2.new(0, 0)
			im.Image = "rbxassetid://" .. id
			task.delay(5, function()
				if im.Parent and not im.IsLoaded then im.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150" end
			end)
		end
		local reBtn, reIcon
		local function note(text, kind) self:Notify({ Title = "Re-execute", Text = text, Type = kind, Duration = 2.2 }) end
		reBtn, reIcon = tbtn("refresh-cw", 3, function()
			if not __rvT1_1.reexec then return note("Still loading, try again", "bad") end
			if self._reArmed then
				self._reArmed = false
				C.setIconKey(reIcon, "muted")
				note("Downloading the latest version...", "good")
				__rvT1_1.reexec(note)
			else
				self._reArmed = true
				C.setIconKey(reIcon, "good")
				note("Tap again to reload the script.", "warn")
				task.delay(2.2, function()
					self._reArmed = false
					if reIcon.Parent then C.setIconKey(reIcon, "muted") end
				end)
			end
		end)
		self.reloadBtn = reBtn
		local closeBtn, closeIcon
		closeBtn, closeIcon = tbtn("x", 4, function()
			if self._closeArmed then
				self:Destroy()
			else
				self._closeArmed = true
				C.setIconKey(closeIcon, "bad")
				self:Notify({ Title = "Destroy " .. self.title, Text = "Tap X again to remove RenVersal completely.", Type = "warn", Duration = 2.2 })
				task.delay(2.2, function()
					self._closeArmed = false
					if closeIcon.Parent then
						C.setIconKey(closeIcon, "muted")
					end
				end)
			end
		end)
		self.closeBtn = closeBtn
		self.shadeIcon = shadeIcon
		local div = new("Frame", { Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 1), ZIndex = 2, Parent = body })
		C.watch(div, function(t)
			div.BackgroundColor3 = t.line
			div.BackgroundTransparency = t.lineT
		end)

		-- sidebar + pages
		local side = new("Frame", { Position = UDim2.fromOffset(0, 47), Size = UDim2.new(0, 164, 1, -47), ZIndex = 2, Parent = body })
		self.side = side
		local sideCorner = new("UICorner", { CornerRadius = UDim.new(0, 14), Parent = side })
		local sideStroke = new("UIStroke", { Thickness = 1, Transparency = 0.8, Enabled = false, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = side })
		C.watch(side, function(t)
			side.BackgroundColor3 = t.side
			local fl = self.layout and self.layout.float
			side.BackgroundTransparency = C.T(fl and 0.12 or 0.4)
			sideStroke.Color = t.line
		end)
		self.railStyle = function(f, dock)
			sideCorner.CornerRadius = dock and UDim.new(0.5, 0) or UDim.new(0, f and 18 or 14)
			sideStroke.Enabled = (f or dock) and true or false
			side.BackgroundTransparency = C.T((f or dock) and 0.12 or 0.4)
		end
		local sdiv = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), Parent = side })
		self.sdiv = sdiv
		C.watch(sdiv, function(t)
			sdiv.BackgroundColor3 = t.line
			sdiv.BackgroundTransparency = t.lineT
		end)
		local tabList = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Parent = side,
		})
		self.tabPad = pad(tabList, 8, 10, 8, 10)
		self.tabListLayout = list(tabList, 4)
		self.tabList = tabList
		self.dockClock = C.label(tabList, "00:00", 11, "muted", { Size = UDim2.fromOffset(46, 34), LayoutOrder = 1000, Visible = false, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true, NoTr = true })
		-- grip: drag the dock to another screen edge
		local grip = new("TextButton", { Text = "", Size = UDim2.fromOffset(14, 34), LayoutOrder = 0, BackgroundTransparency = 1, Visible = false, Parent = tabList })
		local gl = new("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grip })
		for i = 1, 3 do
			local d = new("Frame", { Size = UDim2.fromOffset(3, 3), LayoutOrder = i, Parent = grip })
			corner(d, 2)
			C.bind(d, "BackgroundColor3", "dim")
		end
		self.dockGrip, self.dockGripList = grip, gl
		local dragCfg = {
			threshold = 8,
			canStart = function(i)
				local ap, as = self.side.AbsolutePosition, self.side.AbsoluteSize
				self._dgStart = Vector2.new(ap.X + as.X / 2, ap.Y + as.Y / 2)
				return self.layout and self.layout.dock and not self._dockAnim
			end,
			get = function()
				return 0, 0
			end,
			set = function(dx, dy)
				self:_dockDragTo(self._dgStart.X + dx, self._dgStart.Y + dy)
			end,
			onEnd = function(moved)
				if moved then
					self:_dockDrop()
				end
			end,
		}
		C.dragify(grip, dragCfg, self.maid)
		C.dragify(self.side, dragCfg, self.maid)
		C.dragify(self.dockClock, dragCfg, self.maid)
		local function clockTick()
			if self._dead then
				return
			end
			self:_tickClock()
			task.delay(20, clockTick)
		end
		task.delay(1, clockTick)
		self.pages = new("Frame", { Position = UDim2.fromOffset(164, 47), Size = UDim2.new(1, -164, 1, -47), BackgroundTransparency = 1, ZIndex = 2, Parent = body })

		-- toast layer + dragging
		self.toasts = new("Frame", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -12, 1, -12),
			Size = UDim2.fromOffset(250, 400),
			BackgroundTransparency = 1,
			ZIndex = 50,
			Parent = gui,
		})
		local tl = list(self.toasts, 6)
		tl.VerticalAlignment = Enum.VerticalAlignment.Bottom
		tl.HorizontalAlignment = Enum.HorizontalAlignment.Right

		C.dragify(drag, {
			get = function()
				return self.px, self.py
			end,
			set = function(x, y)
				self:SetPosition(x, y)
			end,
		}, self.maid)

		-- orb (always present: tap = show / hide the window)
		local orb = self:AddFloating({ Size = Vector2.new(50, 50), Default = function(V)
			return 14, V.Y * 0.5
		end })
		self.orb = orb
		orb.frame.Visible = false
		orb.frame.ZIndex = 33
		corner(orb.frame, 25)
		C.bind(orb.frame, "BackgroundColor3", "surface2")
		if C.LogoImage then orb.frame.BackgroundTransparency = 1 else C.rimAccent(orb.frame, 1.6) end
		local ol = C.logo(orb.frame, C.LogoImage and 46 or 30)
		ol.AnchorPoint = Vector2.new(0.5, 0.5)
		ol.Position = UDim2.fromScale(0.5, 0.5)
		orb.onTap = function()
			self:Toggle()
		end
		orb.frame.MouseEnter:Connect(function()
			C.tween(orb.frame, { Size = UDim2.fromOffset(54, 54) }, 0.12)
		end)
		orb.frame.MouseLeave:Connect(function()
			C.tween(orb.frame, { Size = UDim2.fromOffset(50, 50) }, 0.12)
		end)

		-- global input handling
		self.maid:Add(UIS.InputBegan:Connect(function(i, gp)
			self:_onInputBegan(i, gp)
		end))
		self.maid:Add(UIS.InputEnded:Connect(function(i)
			self:_onInputEnded(i)
		end))
		self.maid:Add(UIS.InputChanged:Connect(function(i)
			local a = self._active
			if a and (i.UserInputType == Enum.UserInputType.MouseMovement or (i.UserInputType == Enum.UserInputType.Touch and i == a.input)) then
				a.move(i.Position.X, i.Position.Y)
			end
		end))
		self.maid:Add(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			self:_onViewport()
		end))

		self:_layout(true)
		local V = self:_viewport()
		self.lastV = V
		local w, h = self.layout.W * self.layout.s, self.layout.H * self.layout.s
		self:SetPosition((V.X - w) / 2, (V.Y - h) / 2)
		self:_buildGrips()
		self:_updateGrips()
		if o.StartHidden then
			self:_setState("hidden")
		end
		return self
	end

	function Window:_viewport()
		local V = self.gui.AbsoluteSize
		if V.X < 10 or V.Y < 10 then
			return Vector2.new(1280, 720)
		end
		return V
	end

	function Window:_layout(first)
		local V = self:_viewport()
		local portrait = V.X < 520 or V.X < V.Y
		local prefW, prefH = portrait and 400 or (C.PrefW or 680), portrait and 580 or (C.PrefH or 420)
		local minW, minH = portrait and 330 or 520, portrait and 420 or 280
		local fx, fy = portrait and 0.96 or 0.88, portrait and 0.8 or 0.84
		local s = clamp(self.settings.scale, 0.6, 1.5)
		s = math.min(s, V.X * fx / minW, V.Y * fy / minH)
		s = math.max(s, 0.45)
		if C.FitW and not portrait then s = math.min(s, math.max(0.45, V.X * fx / C.FitW), math.max(0.45, V.Y * fy / C.FitH)) end
		local W = math.min(prefW, V.X * fx / s)
		local H = math.min(prefH, V.Y * fy / s)
		if self.userSize then
			W = clamp(self.userSize.X, 300, math.max(300, V.X * 0.985 / s))
			H = clamp(self.userSize.Y, 220, math.max(220, V.Y * 0.985 / s))
		end
		-- a window dragged small keeps its layout and shrinks everything instead of overlapping
		local base, uw, uh = s, W, H
		if self.userSize then
			local k = math.min(1, W / (portrait and 330 or 500), H / (portrait and 420 or 320))
			k = math.max(k, 0.35 / s)
			if k < 1 then W, H, s = W / k, H / k, s * k end
		end
		local mode = self.settings.compact
		local nav = self.settings.nav or "Sidebar"
		local bar = nav == "Top" or nav == "Bottom"
		local float = nav == "Float" or nav == "FloatRight"
		local dock = nav == "Dock"
		local edge = self.settings.dockEdge or "Bottom"
		local horiz = edge == "Bottom" or edge == "Top"
		local right = nav == "Right"
		local railRight = nav == "FloatRight"
		local compact = (mode == "On") or (mode == "Auto" and (W < 560 or portrait))
		if bar then
			compact = (mode == "On") or (W < 500)
		end
		local BAR_H = 46
		local RAIL = 84
		local sw = (bar or dock) and 0 or (float and RAIL + 10 or (compact and 54 or 164))
		local topPad = bar and BAR_H or 0
		local contentW = W - sw - 24
		local L = { W = W, H = H, s = s, base = base, uw = uw, uh = uh, portrait = portrait, compact = compact, sw = sw, contentW = contentW, cols = contentW >= 430 and 2 or 1, narrow = contentW < 400, V = V, nav = nav, bar = bar }
		L.float, L.right, L.rail = float, right, RAIL
		L.dock, L.edge, L.horiz = dock, edge, horiz
		L.pill = nav == "Bottom" or (dock and horiz)
		L.vdock = dock and not horiz
		self.layout = L
		self.uiscale.Scale = s
		local rh = self.shaded and 46 or H
		self.root.Size = UDim2.fromOffset(W, rh)
		self.side.Visible = dock or not self.shaded
		if not dock then
			self.side.ZIndex = 2
			if self.dockClock then
				self.dockClock.Visible = false
			end
			self.dockGrip.Visible = false
		end
		self.pages.Visible = not self.shaded
		if dock then
			-- screen dock (RenVersal style): pill on a screen edge, separate from the window, with a clock cell
			local sd = self.side
			sd.Parent = self.gui
			sd.ZIndex = 40
			self.body.Position = UDim2.fromOffset(0, 0)
			self.body.Size = UDim2.fromScale(1, 1)
			sd.Rotation = 0
			self:_dockPlace()
			self.pages.Position = UDim2.fromOffset(0, 47)
			self.pages.Size = UDim2.new(1, 0, 1, -47)
			self.sdiv.Visible = false
			self.dockGrip.Visible = true
			self.dockGrip.Size = horiz and UDim2.fromOffset(14, 34) or UDim2.fromOffset(34, 14)
			self.dockGripList.FillDirection = horiz and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
			local tl = self.tabListLayout
			tl.FillDirection = horiz and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
			tl.HorizontalAlignment = Enum.HorizontalAlignment.Center
			tl.VerticalAlignment = Enum.VerticalAlignment.Center
			self.tabList.ScrollingDirection = horiz and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
			self.tabList.AutomaticCanvasSize = horiz and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
			self.tabList.CanvasSize = UDim2.fromOffset(0, 0)
		elseif nav == "Bottom" then
			-- Novoline-style floating pill dock: icons only, the selected tab expands with its name
			self.side.AnchorPoint = Vector2.new(0.5, 1)
			self.side.Position = UDim2.new(0.5, 0, 1, -8)
			self.pages.Position = UDim2.fromOffset(0, 47)
			self.pages.Size = UDim2.new(1, 0, 1, -47 - 62)
			self.sdiv.Visible = false
			self.tabListLayout.FillDirection = Enum.FillDirection.Horizontal
			self.tabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			self.tabListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			self.tabList.ScrollingDirection = Enum.ScrollingDirection.X
			self.tabList.AutomaticCanvasSize = Enum.AutomaticSize.X
			self.tabList.CanvasSize = UDim2.fromOffset(0, 0)
		elseif bar then
			self.tabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			self.side.AnchorPoint = Vector2.new(0, nav == "Bottom" and 1 or 0)
			self.side.Position = nav == "Bottom" and UDim2.new(0, 0, 1, 0) or UDim2.fromOffset(0, 47)
			self.side.Size = UDim2.new(1, 0, 0, BAR_H)
			self.pages.Position = UDim2.fromOffset(0, nav == "Bottom" and 47 or 47 + BAR_H)
			self.pages.Size = UDim2.new(1, 0, 1, -47 - BAR_H)
			self.sdiv.AnchorPoint = Vector2.new(0, nav == "Bottom" and 0 or 1)
			self.sdiv.Position = nav == "Bottom" and UDim2.fromScale(0, 0) or UDim2.fromScale(0, 1)
			self.sdiv.Size = UDim2.new(1, 0, 0, 1)
			self.tabListLayout.FillDirection = Enum.FillDirection.Horizontal
			self.tabList.ScrollingDirection = Enum.ScrollingDirection.X
			self.tabList.AutomaticCanvasSize = Enum.AutomaticSize.X
			self.tabList.CanvasSize = UDim2.fromOffset(0, 0)
		else
			self.tabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			self.tabListLayout.FillDirection = Enum.FillDirection.Vertical
			self.tabList.ScrollingDirection = Enum.ScrollingDirection.Y
			self.tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
			self.tabList.CanvasSize = UDim2.fromOffset(0, 0)
			if float then
				-- detached rail outside the main panel (root is wider than the panel by RAIL + 10)
				self.side.Parent = self.root
				self.side.AnchorPoint = Vector2.new(railRight and 1 or 0, 0.5)
				self.side.Position = UDim2.new(railRight and 1 or 0, 0, 0.5, 0)
				local rows = math.max(1, #self.tabs)
				self.side.Size = UDim2.new(0, RAIL, 0, math.min(rh - 24, rows * 62 + 20))
				self.body.Position = UDim2.fromOffset(railRight and 0 or RAIL + 10, 0)
				self.body.Size = UDim2.new(1, -(RAIL + 10), 1, 0)
				self.pages.Position = UDim2.fromOffset(0, 47)
				self.pages.Size = UDim2.new(1, 0, 1, -47)
				self.sdiv.Visible = false
			else
				self.side.Parent = self.body
				self.body.Position = UDim2.fromOffset(0, 0)
				self.body.Size = UDim2.fromScale(1, 1)
				self.sdiv.Visible = true
				self.side.AnchorPoint = Vector2.new(right and 1 or 0, 0)
				self.side.Position = UDim2.new(right and 1 or 0, 0, 0, 47)
				self.side.Size = UDim2.new(0, sw, 1, -47)
				self.pages.Position = UDim2.fromOffset(right and 0 or sw, 47)
				self.pages.Size = UDim2.new(1, -sw, 1, -47)
				self.sdiv.AnchorPoint = Vector2.new(right and 0 or 1, 0)
				self.sdiv.Position = UDim2.fromScale(right and 0 or 1, 0)
				self.sdiv.Size = UDim2.new(0, 1, 1, 0)
			end
		end
		if bar then
			self.side.Parent = self.body
			self.body.Position = UDim2.fromOffset(0, 0)
			self.body.Size = UDim2.fromScale(1, 1)
			self.sdiv.Visible = nav ~= "Bottom"
		end
		if not (dock or nav == "Bottom") then
			self.tabListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
		end
		if bar or dock then
			if bar then
				self.side.Parent = self.body
			end
		end
		if self.railStyle then
			self.railStyle(float, nav == "Bottom" or dock)
		end
		self.subLabel.Visible = false
		local pr = self.profile
		if pr then
			local showText = W >= 430
			for _, w in ipairs(pr.widgets) do
				w.Visible = showText
			end
		end
		self.titleLabel.Visible = W >= 600
		self.titleLabel.Size = UDim2.fromOffset(clamp(W - 520, 60, 260), 18)
		for _, t in ipairs(self.tabs) do
			self:_styleTab(t)
		end
		self:_dockSize()
		for _, h in ipairs(self.halves) do
			if h.Parent then
				h.Size = L.cols == 2 and UDim2.new(0.5, -4, 0, 0) or UDim2.new(1, 0, 0, 0)
			end
		end
		for _, g in ipairs(self.grids) do
			g:relayout()
		end
		self.toasts.Size = UDim2.fromOffset(clamp(V.X - 24, 180, 250), V.Y - 24)
		C.uiScale = s
		if not first then
			self.LayoutChanged:Fire(L)
		end
	end

	function Window:_iconPos()
		local L = self.layout
		if not L then
			return UDim2.new(0, 12, 0.5, -9)
		end
		if L.float then
			return UDim2.new(0.5, -9, 0, 9)
		end
		if L.dock then
			return L.horiz and UDim2.new(0, 11, 0.5, -9) or UDim2.new(0.5, -9, 0.5, -9)
		end
		if L.nav == "Bottom" then
			return UDim2.new(0, 11, 0.5, -9)
		end
		if L.compact then
			return UDim2.new(0.5, -9, 0.5, -9)
		end
		return L.bar and UDim2.new(0, 10, 0.5, -9) or UDim2.new(0, 12, 0.5, -9)
	end

	function Window:_styleTab(t)
		local L = self.layout
		if not L then
			return
		end
		local rh = C.touch and 36 or 32
		t.label.Visible = (not L.compact) or L.float
		t.icon.Position = self:_iconPos()
		t.label.TextXAlignment = L.float and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
		t.label.TextSize = L.float and 10 or 12
		if L.vdock then
			t.btn.Size = UDim2.fromOffset(36, 36)
			t._dw = 36
			t.label.Visible = false
			t.icon.Position = UDim2.new(0.5, -9, 0.5, -9)
		elseif L.pill then
			local act = self.activeTab == t
			local lw = (t.label.TextBounds.X > 0 and t.label.TextBounds.X) or (#t.name * 7)
			local w = act and (38 + lw + 10) or 36
			t._dw = w
			if self._dockSet then
				C.tween(t.btn, { Size = UDim2.fromOffset(w, 34) }, 0.2)
			else
				t.btn.Size = UDim2.fromOffset(w, 34)
			end
			t.label.Visible = act
			t.label.TextXAlignment = Enum.TextXAlignment.Left
			t.label.Position = UDim2.fromOffset(36, 0)
			t.label.Size = UDim2.new(1, -40, 1, 0)
			t.icon.Position = act and UDim2.new(0, 11, 0.5, -9) or UDim2.new(0.5, -9, 0.5, -9)
		elseif L.float then
			t.btn.Size = UDim2.new(1, 0, 0, 56)
			t.label.Position = UDim2.fromOffset(2, 32)
			t.label.Size = UDim2.new(1, -4, 0, 16)
		elseif L.bar then
			t.btn.Size = UDim2.fromOffset(L.compact and 44 or 116, 36)
			t.label.Position = UDim2.fromOffset(36, 0)
			t.label.Size = UDim2.new(1, -40, 1, 0)
		else
			t.btn.Size = UDim2.new(1, 0, 0, rh)
			t.label.Position = UDim2.fromOffset(40, 0)
			t.label.Size = UDim2.new(1, -46, 1, 0)
		end
	end

	function Window:_tickClock()
		local L = self.layout
		local ok, txt = pcall(os.date, (L and L.vdock) and "%H\n%M" or "%H:%M")
		if ok and txt and self.dockClock then
			self.dockClock.Text = txt
		end
	end

	function Window:_dockSize()
		local L = self.layout
		if not L or not (L.pill or L.vdock) then
			return
		end
		local clock = L.dock and self.dockClock
		if clock then
			clock.Visible = true
			clock.Size = L.vdock and UDim2.fromOffset(36, 34) or UDim2.fromOffset(46, 34)
			clock.TextSize = L.vdock and 10 or 11
			self:_tickClock()
		end
		if L.vdock then
			local total = 12
			for i, t in ipairs(self.tabs) do
				total = total + 36 + (i > 1 and 4 or 0)
			end
			total = total + 4 + 34 + 18
			self.side.Size = UDim2.fromOffset(46, math.min(total, L.V.Y / L.s - 20))
			return
		end
		local total = 12
		for i, t in ipairs(self.tabs) do
			total = total + (t._dw or 36) + (i > 1 and 2 or 0)
		end
		if clock then
			total = total + 2 + 46 + 16
		end
		self.side.Size = UDim2.fromOffset(math.min(total, L.V.X - 20), 46)
	end

	function Window:SetNav(mode)
		if mode == "Top bar" then
			mode = "Top"
		elseif mode == "Bottom bar" then
			mode = "Bottom"
		end
		if mode == "Right sidebar" then
			mode = "Right"
		elseif mode == "Floating" then
			mode = "Float"
		elseif mode == "Floating right" then
			mode = "FloatRight"
		end
		if mode ~= "Dock" and mode ~= "Top" and mode ~= "Bottom" and mode ~= "Right" and mode ~= "Float" and mode ~= "FloatRight" then
			mode = "Sidebar"
		end
		self.settings.nav = mode
		local pd = self.tabPad
		if pd then
			local bar = mode == "Top" or mode == "Bottom" or mode == "Dock"
			local fl = mode == "Float" or mode == "FloatRight"
			pd.PaddingLeft, pd.PaddingRight = UDim.new(0, fl and 6 or 8), UDim.new(0, fl and 6 or 8)
			pd.PaddingTop = UDim.new(0, bar and 5 or 10)
			pd.PaddingBottom = UDim.new(0, bar and 5 or 10)
		end
		self:_layout()
		self:_dockSize()
		self:SetPosition(self.px, self.py)
	end

	function Window:_dockPick(px, py)
		local V = self.layout.V
		local d = { Left = px, Right = V.X - px, Top = py, Bottom = V.Y - py }
		local best, bd = "Bottom", math.huge
		for _, e in ipairs({ "Bottom", "Top", "Left", "Right" }) do
			if d[e] < bd then
				best, bd = e, d[e]
			end
		end
		return best
	end

	function Window:_dockPlace()
		local L = self.layout
		local e = self.settings.dockEdge or "Bottom"
		local horiz = e == "Bottom" or e == "Top"
		local sd = self.side
		sd.AnchorPoint = Vector2.new(e == "Right" and 1 or (horiz and 0.5 or 0), e == "Bottom" and 1 or (horiz and 0 or 0.5))
		sd.Position = UDim2.new(horiz and 0.5 or (e == "Right" and 1 or 0), e == "Right" and -10 or (horiz and 0 or 10), e == "Bottom" and 1 or (horiz and 0 or 0.5), e == "Bottom" and -10 or (horiz and 10 or 0))
	end

	-- pill length for either orientation (the ghost has to show the final size before the dock gets there)
	function Window:_dockLen(horiz)
		local n = #self.tabs
		local V = self.layout.V
		if horiz then
			local act = self.activeTab
			local extra = act and (#act.name * 7 + 10) or 0
			return math.min(12 + n * 36 + math.max(0, n - 1) * 2 + extra + 2 + 46 + 16, V.X - 20)
		end
		return math.min(12 + n * 36 + math.max(0, n - 1) * 4 + 4 + 34 + 18, V.Y - 20)
	end

	function Window:_dockCenter(e)
		local V = self.layout.V
		if e == "Bottom" then
			return Vector2.new(V.X / 2, V.Y - 10 - 23)
		elseif e == "Top" then
			return Vector2.new(V.X / 2, 10 + 23)
		elseif e == "Left" then
			return Vector2.new(10 + 23, V.Y / 2)
		end
		return Vector2.new(V.X - 10 - 23, V.Y / 2)
	end

	-- translucent landing slots (one per edge, the target one glows), same idea as Novoline's drop hint
	function Window:_dockZones()
		if self._zones then
			return self._zones
		end
		local z = { holder = new("Frame", { Name = "DockZones", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 39, Parent = self.gui }) }
		for _, e in ipairs({ "Bottom", "Top", "Left", "Right" }) do
			local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, ZIndex = 39, Visible = false, Parent = z.holder })
			corner(f, 23)
			local st = new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 1, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
			z[e] = { f = f, st = st, a = 0, edge = e }
		end
		self._zones = z
		return z
	end

	function Window:_dockSlots()
		local z = self:_dockZones()
		for _, e in ipairs({ "Bottom", "Top", "Left", "Right" }) do
			local horiz = e == "Bottom" or e == "Top"
			local len = self:_dockLen(horiz)
			local c = self:_dockCenter(e)
			z[e].f.Size = horiz and UDim2.fromOffset(len, 46) or UDim2.fromOffset(46, len)
			z[e].f.Position = UDim2.fromOffset(c.X, c.Y)
		end
		return z
	end

	function Window:_dockDragTo(px, py)
		local L = self.layout
		if not (L and L.dock) then
			return
		end
		local V = L.V
		local g = self._dg
		if not g then
			local c = self._dgStart or Vector2.new(px, py)
			g = { x = c.X, y = c.Y, vx = 0, vy = 0, a = 0 }
			self._dg = g
			self.side.AnchorPoint = Vector2.new(0.5, 0.5)
			self.side.Position = UDim2.fromOffset(g.x, g.y)
			self:_dockSlots()
			self._zones.holder.Visible = true
			g.conn = C.S.Run.RenderStepped:Connect(function(dt)
				self:_dockStep(dt)
			end)
		end
		g.tx, g.ty = clamp(px, 24, V.X - 24), clamp(py, 24, V.Y - 24)
		self._dockTarget = self:_dockPick(px, py)
	end

	-- spring toward the pointer (tilts with speed) + slot fade; called every frame while dragging
	function Window:_dockStep(dt)
		local g = self._dg
		if not g or not g.tx then
			return
		end
		local W0, Z0 = 28, 0.8
		local n = math.clamp(math.ceil(dt * 240), 1, 16)
		local h = math.min(dt, 0.1) / n
		for _ = 1, n do
			g.vx = g.vx + (-W0 * W0 * (g.x - g.tx) - 2 * Z0 * W0 * g.vx) * h
			g.vy = g.vy + (-W0 * W0 * (g.y - g.ty) - 2 * Z0 * W0 * g.vy) * h
			g.x = g.x + g.vx * h
			g.y = g.y + g.vy * h
		end
		self.side.Position = UDim2.fromOffset(g.x, g.y)
		self.side.Rotation = clamp(g.vx * 0.0035, -6, 6)
		local z = self._zones
		local k = 1 - math.exp(-dt * 16)
		for _, e in ipairs({ "Bottom", "Top", "Left", "Right" }) do
			local sl = z[e]
			local want = (e == self._dockTarget) and 1 or 0.35
			sl.a = sl.a + (want - sl.a) * k
			local on = sl.a > 0.02
			if sl.f.Visible ~= on then
				sl.f.Visible = on
			end
			sl.f.BackgroundTransparency = 1 - 0.11 * sl.a * (e == self._dockTarget and 1 or 0.45)
			sl.st.Transparency = 1 - 0.5 * sl.a * (e == self._dockTarget and 1 or 0.4)
		end
	end

	function Window:_dockDrop()
		local g = self._dg
		local e = self._dockTarget or self.settings.dockEdge
		self._dg, self._dockTarget = nil, nil
		if g and g.conn then
			g.conn:Disconnect()
		end
		if self._zones then
			self._zones.holder.Visible = false
			for _, k in ipairs({ "Bottom", "Top", "Left", "Right" }) do
				self._zones[k].a = 0
				self._zones[k].f.Visible = false
			end
		end
		self.side.Rotation = 0
		self:SetDockEdge(e)
		-- slide from where it was released into its slot
		if g and not C.reduceMotion then
			local to = self:_dockCenter(e)
			local sd = self.side
			local token = (self._dockAnim or 0) + 1
			self._dockAnim = token
			sd.AnchorPoint = Vector2.new(0.5, 0.5)
			sd.Position = UDim2.fromOffset(g.x, g.y)
			C.tween(sd, { Position = UDim2.fromOffset(to.X, to.Y) }, 0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			task.delay(0.46, function()
				if self._dockAnim == token then
					self._dockAnim = nil
					if self.layout and self.layout.dock then
						self:_dockPlace()
					end
				end
			end)
		end
	end

	function Window:SetDockEdge(e)
		if e ~= "Top" and e ~= "Left" and e ~= "Right" then
			e = "Bottom"
		end
		self.settings.dockEdge = e
		local f = self.flags["ui.dockedge"]
		if f then
			local ok, cur = pcall(f.Get, f)
			if ok and cur ~= e then
				f:Set(e, true)
			end
		end
		if self.layout then
			self:_layout()
			self:_dockSize()
		end
	end

	function Window:SetTitle(t)
		self.title = t
		self.titleLabel.Text = t
	end

	function Window:_copyText(text, what)
		local fn = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard)
		if fn and pcall(fn, text) then
			self:Notify({ Title = "Copied", Text = what or text, Type = "good", Duration = 1.8 })
		else
			self:Notify({ Title = "Clipboard unavailable", Text = "This executor has no clipboard function.", Type = "warn", Duration = 2.5 })
		end
	end

	--- { userId, username, display } ; avatar loads asynchronously
	function Window:SetProfile(d)
		local pr = self.profile
		pr.data = d
		self:_paintProfile()
		if d.userId then
			task.spawn(function()
				local img
				pcall(function()
					img = C.S.Players:GetUserThumbnailAsync(d.userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				end)
				if type(img) ~= "string" or img == "" then
					img = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(d.userId) .. "&w=150&h=150"
				end
				if pr.avatar.Parent then
					pr.avatar.Image = img
					C.tween(pr.avatar, { ImageTransparency = 0 }, 0.3)
					pr.initial.Visible = false
				end
			end)
		end
	end

	function Window:_paintProfile()
		local pr, d = self.profile, self.profile.data
		if not d then
			return
		end
		local hide = self.settings.hideName
		pr.initial.Text = string.upper(string.sub(d.display or d.username or "?", 1, 1))
		if hide then
			pr.name.Text = "<b>••••••••</b>"
			pr.id.Text = "@•••••  ·  ID ••••••"
		else
			local disp = C.escapeRich and C.escapeRich(tostring(d.display or "")) or tostring(d.display or "")
			local user = C.escapeRich and C.escapeRich(tostring(d.username or "")) or tostring(d.username or "")
			pr.name.Text = "<b>" .. disp .. "</b>"
			pr.id.Text = "@" .. user .. "  ·  ID " .. tostring(d.userId or "?")
		end
		-- Lucide eye-off: standalone image asset (icons.rest, given by the user); the eye sprite is restored when shown again
		local ic = pr.eyeIcon
		local native = false
		if ic and ic.ClassName == "ImageLabel" then
			if not pr.eyeOrig then
				pr.eyeOrig = { image = ic.Image, off = ic.ImageRectOffset, size = ic.ImageRectSize }
			end
			if hide then
				ic.Image = "rbxassetid://" .. C.EyeOffAsset
				ic.ImageRectOffset = Vector2.new(0, 0)
				ic.ImageRectSize = Vector2.new(0, 0)
				native = true
			else
				ic.Image, ic.ImageRectOffset, ic.ImageRectSize = pr.eyeOrig.image, pr.eyeOrig.off, pr.eyeOrig.size
			end
		end
		pr.slash.Visible = hide and not native
	end

	function Window:SetNameHidden(b)
		self.settings.hideName = b and true or false
		self:_paintProfile()
		local f = self.flags["ui.hidename"]
		if f then
			local ok, cur = pcall(f.Get, f)
			if ok and cur ~= self.settings.hideName then
				f:Set(self.settings.hideName, true)
			end
		end
	end

	function Window:_clamp(x, y)
		local L = self.layout
		local V = L.V
		local s = L.s
		local w = L.W * s
		local h = (self.shaded and 46 or L.H) * s
		if self.settings.clamp then
			local m = self.settings.resizable and 14 or 6
			if w + 2 * m >= V.X then
				x = (V.X - w) / 2
			else
				x = clamp(x, m, V.X - w - m)
			end
			if h + 2 * m >= V.Y then
				y = (V.Y - h) / 2
			else
				y = clamp(y, m, V.Y - h - m)
			end
		else
			local keep = 56
			x = clamp(x, keep - w, V.X - keep)
			y = clamp(y, 0, V.Y - 30)
		end
		return x, y
	end

	--- middle of the player's screen
	function Window:Center()
		if not self.layout then return end
		self:_layout()
		local L, V = self.layout, self:_viewport()
		self.lastV = V
		self:SetPosition((V.X - L.W * L.s) / 2, (V.Y - (self.shaded and 46 or L.H) * L.s) / 2)
	end

	function Window:SetPosition(x, y)
		x, y = self:_clamp(x, y)
		self.px, self.py = x, y
		self.root.Position = UDim2.fromOffset(x, y)
	end

	function Window:_onViewport()
		local old = self.lastV
		self:_layout()
		local V = self.layout.V
		if old and old.X > 0 and old.Y > 0 then
			self:SetPosition(self.px * V.X / old.X, self.py * V.Y / old.Y)
		else
			self:SetPosition(self.px, self.py)
		end
		self.lastV = V
		for _, f in ipairs(self.floats) do
			f:_reclamp(old)
		end
	end

	function Window:Relayout()
		self:_layout()
		self:SetPosition(self.px, self.py)
	end

	function Window:SetLanguage(code)
		C.setLanguage(code)
	end

	function Window:SetOrb(b)
		self.settings.orb = false
		self.orb.frame.Visible = false
	end

	function Window:SetClamp(b)
		self.settings.clamp = b and true or false
		self:SetPosition(self.px, self.py)
	end
	function Window:SetScale(n)
		self.settings.scale = n
		self:Relayout()
	end
	function Window:SetCompact(mode)
		self.settings.compact = mode
		self:Relayout()
	end
	function Window:SetOpacity(n)
		self.settings.opacity = clamp(n, 0.4, 1)
		C.opq = self.settings.opacity
		C.applyTheme()
	end
	function Window:SetTheme(name)
		return C.applyTheme(name)
	end
	function Window:SetMotion(on)
		C.reduceMotion = not on
	end
	function Window:SetToggleKey(k)
		self.toggleKey = stringToEnum(k) or k
	end
	function Window:SetSubtitle(t)
		if self.subLabel.Text ~= t then
			self.subLabel.Text = t
		end
	end

	function Window:SetShaded(b)
		self.shaded = b and true or false
		self.shadeIcon.Rotation = self.shaded and 180 or 0
		self.side.Visible = not self.shaded
		self.pages.Visible = not self.shaded
		self:_updateGrips()
		local L = self.layout
		C.tween(self.root, { Size = UDim2.fromOffset(L.W, self.shaded and 46 or L.H) }, 0.18)
		self:SetPosition(self.px, self.py)
	end

	function Window:_setState(st)
		self.state = st
		C.anyOpen = st == "open"
		self.root.Visible = st == "open"
		self:_updateGrips()
		if st ~= "open" then
			self.orb:_reclamp()
		end
		self.StateChanged:Fire(st)
	end
	function Window:Open()
		if C.sfx and self.state ~= "open" then C.sfx("open") end
		self:_setState("open")
	end
	function Window:Minimize()
		if C.sfx and self.state == "open" then C.sfx("close") end
		self:_setState("orb")
	end
	function Window:Hide()
		if C.sfx and self.state == "open" then C.sfx("close") end
		self:_setState("hidden")
	end
	function Window:Toggle()
		if self.state == "open" then
			self:Hide()
		else
			self:Open()
		end
	end

	function Window:Destroy()
		if self._dead then
			return
		end
		self._dead = true
		local g = C.genv()
		if g.__ChiaroInstance == self then
			g.__ChiaroInstance = nil
		end
		self.Destroyed:Fire()
		self.maid:Clean()
		pcall(function()
			self.gui:Destroy()
		end)
		C._w = {}
		C.Lang.reg = {}
	end

	---------------------------------------------------------------- resize grips (bottom-right corner, right edge, bottom edge)
	local MINW, MINH = 300, 220

	function Window:_updateGrips()
		if self.gripFolder then
			self.gripFolder.Visible = self.settings.resizable and self.state == "open" and not self.shaded and not self.maximized
		end
	end

	function Window:SetResizable(b)
		self.settings.resizable = b and true or false
		self:_updateGrips()
		self:SetPosition(self.px, self.py)
	end

	function Window:ResetSize()
		self.userSize = nil
		self.maximized = false
		self._restore = nil
		self:_syncMax()
		self:Relayout()
		self:_updateGrips()
	end

	function Window:_syncMax()
		if self.maxIcon then
			self.maxIcon.Visible = not self.maximized
			self.restoreIcon.Visible = self.maximized and true or false
		end
	end

	--- fill the screen / go back to the previous size and place
	function Window:SetMaximized(b)
		b = b and true or false
		if b == (self.maximized and true or false) then
			return
		end
		if b then
			self._restore = { size = self.userSize, px = self.px, py = self.py }
			self.maximized = true
			local V = self:_viewport()
			local s = self.layout.base or self.layout.s
			self.userSize = Vector2.new(V.X / s, V.Y / s)
			self:_layout()
			local w, h = self.layout.W * self.layout.s, self.layout.H * self.layout.s
			self:SetPosition((V.X - w) / 2, (V.Y - h) / 2)
		else
			local r = self._restore or {}
			self.maximized = false
			self._restore = nil
			self.userSize = r.size
			self:_layout()
			self:SetPosition(r.px or self.px, r.py or self.py)
		end
		self:_syncMax()
		self:_updateGrips()
	end

	function Window:SetSize(w, h)
		self.userSize = Vector2.new(w, h)
		self:Relayout()
	end

	function Window:SetAccentBorder(b)
		self.rimAcc.Enabled = b and true or false
		self.rimPlain.Enabled = not b
	end
	function Window:SetParticles(b)
		self.particles.Visible = b and true or false
	end

	function Window:_sweep()
		if C.reduceMotion or not self.layout then
			return
		end
		local sw = self.sweepFrame
		local L = self.layout
		sw.Position = UDim2.fromOffset(-120, L.H / 2)
		sw.Visible = true
		C.tween(sw, { Position = UDim2.fromOffset(L.W + 120, L.H / 2) }, 0.8, Enum.EasingStyle.Quad)
		task.delay(0.85, function()
			if sw.Parent then
				sw.Visible = false
			end
		end)
	end

	function Window:_buildGrips()
		local GAP, R = 7, 14
		local IDLE, ACTIVE = 5.5, 7
		-- the resize grips are neutral grey on purpose (they do not follow the theme / accent)
		local GRIPC, GRIPA = Color3.fromRGB(176, 181, 193), Color3.fromRGB(236, 238, 244)
		local folder = new("Frame", { Name = "Grips", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 30, Parent = self.root })
		self.gripFolder = folder
		local vis = {}

		local function arcSeq(active)
			local peak = active and 0 or 0.02
			local mid = active and 0.1 or 0.2
			return NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.73, 1),
				NumberSequenceKeypoint.new(0.78, mid),
				NumberSequenceKeypoint.new(0.87, peak),
				NumberSequenceKeypoint.new(0.95, mid),
				NumberSequenceKeypoint.new(1, 1),
			})
		end

		local function mkCorner(right)
			local sx = right and 1 or 0
			local hit = new("TextButton", {
				Name = right and "CornerRight" or "CornerLeft",
				Size = UDim2.fromOffset(40, 40),
				AnchorPoint = Vector2.new(sx, 1),
				Position = UDim2.new(sx, right and (GAP + 8) or -(GAP + 8), 1, GAP + 8),
				ZIndex = 31,
				Parent = folder,
			})
			local dia = (R + GAP) * 2
			local arc = new("Frame", { Size = UDim2.fromOffset(dia, dia), AnchorPoint = Vector2.new(sx, 1), Position = UDim2.new(sx, right and GAP or -GAP, 1, GAP), BackgroundTransparency = 1, ZIndex = 30, Parent = folder })
			corner(arc, dia)
			local st = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = IDLE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = arc })
			local ag = new("UIGradient", { Color = ColorSequence.new(GRIPC), Rotation = right and 45 or 135, Parent = st })
			ag.Transparency = arcSeq(false)
			local function set(active)
				local gap = active and (GAP + 2.5) or GAP
				local d = (R + gap) * 2
				C.tween(arc, { Position = UDim2.new(sx, right and gap or -gap, 1, gap), Size = UDim2.fromOffset(d, d) }, 0.12)
				C.tween(st, { Thickness = active and ACTIVE or IDLE }, 0.12)
				ag.Transparency = arcSeq(active)
				ag.Color = ColorSequence.new(active and GRIPA or GRIPC)
			end
			return hit, set
		end

		local function mkEdge(kind)
			local hit, bar, barSize, barActive
			if kind == "R" or kind == "L" then
				local sx = kind == "R" and 1 or 0
				hit = new("TextButton", { Name = "Edge" .. kind, Size = UDim2.new(0, 20, 0.36, 0), AnchorPoint = Vector2.new(sx, 0.5), Position = UDim2.new(sx, kind == "R" and (GAP + 6) or -(GAP + 6), 0.5, 0), ZIndex = 31, Parent = folder })
				bar = new("Frame", { Size = UDim2.fromOffset(IDLE, 48), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(sx, kind == "R" and -5 or 5, 0.5, 0), BackgroundTransparency = 0.02, ZIndex = 30, Parent = hit })
				barSize, barActive = UDim2.fromOffset(IDLE, 48), UDim2.fromOffset(ACTIVE, 58)
			else
				hit = new("TextButton", { Name = "EdgeB", Size = UDim2.new(0.36, 0, 0, 20), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, GAP + 6), ZIndex = 31, Parent = folder })
				bar = new("Frame", { Size = UDim2.fromOffset(52, IDLE), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -5), BackgroundTransparency = 0.02, ZIndex = 30, Parent = hit })
				barSize, barActive = UDim2.fromOffset(52, IDLE), UDim2.fromOffset(62, ACTIVE)
			end
			corner(bar, 6)
			bar.BackgroundColor3 = GRIPC
			local function set(active)
				C.tween(bar, { BackgroundTransparency = active and 0 or 0.02, Size = active and barActive or barSize, BackgroundColor3 = active and GRIPA or GRIPC }, 0.12)
			end
			return hit, set
		end

		local badge = new("Frame", { Size = UDim2.fromOffset(92, 22), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, GAP + 30), BackgroundTransparency = 1, ZIndex = 35, Parent = folder })
		corner(badge, 11)
		C.bind(badge, "BackgroundColor3", "surface3")
		local badgeText = C.label(badge, "", 11, "text", { Size = UDim2.fromScale(1, 1), TextXAlignment = H_CENTER, TextTransparency = 1, ZIndex = 36, Font = Enum.Font.RobotoMono })
		self.gripBadge = badgeText
		local function showBadge(b)
			C.tween(badge, { BackgroundTransparency = b and 0.1 or 1 }, 0.15)
			C.tween(badgeText, { TextTransparency = b and 0 or 1 }, 0.15)
		end

		local function begin(mode, hit, set, input)
			if not isPress(input) then
				return
			end
			if self.state ~= "open" or self.shaded or not self.settings.resizable then
				return
			end
			local now = os.clock()
			if self._lastGrip and now - self._lastGrip < 0.35 then
				self._lastGrip = nil
				self:ResetSize()
				return
			end
			self._lastGrip = now
			local L = self.layout
			local s = L.base or L.s
			local W0, H0, px0, py0 = L.uw or L.W, L.uh or L.H, self.px, self.py
			local x0, y0 = input.Position.X, input.Position.Y
			local hasR = mode == "R" or mode == "CR"
			local hasL = mode == "L" or mode == "CL"
			local hasB = mode == "B" or mode == "CR" or mode == "CL"
			set(true)
			showBadge(true)
			self:_beginDrag(input, function(x, y)
				local dx, dy = (x - x0) / s, (y - y0) / s
				local V = self.layout.V
				local m = 14
				local newW, newH, newPx = W0, H0, px0
				if hasR then
					newW = clamp(W0 + dx, MINW, math.max(MINW, (V.X - m - px0) / s))
				end
				if hasL then
					local edge = px0 + W0 * s
					newW = clamp(W0 - dx, MINW, math.max(MINW, (edge - m) / s))
					newPx = edge - newW * s
				end
				if hasB then
					newH = clamp(H0 + dy, MINH, math.max(MINH, (V.Y - m - py0) / s))
				end
				self.userSize = Vector2.new(newW, newH)
				self:_layout()
				self:SetPosition(newPx, py0)
				badgeText.Text = string.format("%d x %d", newW, newH)
			end, function()
				set(false)
				showBadge(false)
			end)
		end

		for _, def in ipairs({ { "CR", true } }) do
			local hit, set = mkCorner(def[2])
			hit.InputBegan:Connect(function(i)
				begin(def[1], hit, set, i)
			end)
			vis[def[1]] = hit
		end
		for _, k in ipairs({ "R", "B" }) do
			local hit, set = mkEdge(k)
			hit.InputBegan:Connect(function(i)
				begin(k, hit, set, i)
			end)
			vis[k] = hit
		end
		self.gripHits = vis
	end

	---------------------------------------------------------------- input
	function Window:_onInputBegan(i, gp)
		local l = self._listen
		if l then
			if i.UserInputType == Enum.UserInputType.Keyboard then
				if i.KeyCode == Enum.KeyCode.Escape then
					l:_endListen()
				elseif i.KeyCode == Enum.KeyCode.Backspace or i.KeyCode == Enum.KeyCode.Delete then
					l:Set(nil)
					l:_endListen()
				else
					l:Set(i.KeyCode)
					l:_endListen()
				end
				return
			elseif i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.MouseButton2 or i.UserInputType == Enum.UserInputType.MouseButton3 then
				if not gp or true then
					l:Set(i.UserInputType)
					l:_endListen()
				end
				return
			end
		end
		if i.KeyCode == Enum.KeyCode.Escape and self.spot and self.spot.ov.Visible then
			self:CloseSpotlight()
			return
		end
		if gp or UIS:GetFocusedTextBox() then
			return
		end
		if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == Enum.KeyCode.K then
			local ok, ctrl = pcall(function()
				return UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)
			end)
			if ok and ctrl then
				if self.spot and self.spot.ov.Visible then
					self:CloseSpotlight()
				else
					self:OpenSpotlight()
				end
				return
			end
		end
		if self.toggleKey and i.KeyCode == self.toggleKey and i.UserInputType == Enum.UserInputType.Keyboard then
			self:Toggle()
			return
		end
		for _, kb in ipairs(self.binds) do
			local v = kb.Value
			if v and (i.KeyCode == v or i.UserInputType == v) then
				kb.Down = true
				kb.Pressed:Fire()
			end
		end
	end

	function Window:_onInputEnded(i)
		local a = self._active
		if a and (i == a.input or (i.UserInputType == Enum.UserInputType.MouseButton1 and a.input.UserInputType == Enum.UserInputType.MouseButton1)) then
			self._active = nil
			if a.stop then
				a.stop()
			end
		end
		for _, kb in ipairs(self.binds) do
			local v = kb.Value
			if v and kb.Down and (i.KeyCode == v or i.UserInputType == v) then
				kb.Down = false
				kb.Released:Fire()
			end
		end
	end

	function Window:_beginDrag(input, move, stop)
		self._active = { input = input, move = move, stop = stop }
	end

	---------------------------------------------------------------- background (patterns + custom image)
	local FIT = { Fill = Enum.ScaleType.Crop, Fit = Enum.ScaleType.Fit, Stretch = Enum.ScaleType.Stretch, Tile = Enum.ScaleType.Tile }
	C.BackgroundFits = { "Fill", "Fit", "Stretch", "Tile" }

	function Window:_applyBgLook()
		local bg = self.bg
		local img = self.bgImage.Visible
		self.bgImage.ImageTransparency = img and (1 - bg.visible) or 1
		self.bgImage.ScaleType = FIT[bg.fit] or Enum.ScaleType.Crop
		if bg.fit == "Tile" then
			self.bgImage.TileSize = UDim2.fromOffset(160, 160)
		end
		self.bgDim.BackgroundTransparency = img and (1 - bg.dim) or 1
	end

	--- src = Roblox image id, rbxassetid:// string, or an http(s) image link (needs an executor with writefile + getcustomasset). Yields for links.
	function Window:SetBackground(src)
		if src == nil or tostring(src) == "" then
			self.bgImage.Visible = false
			self.bg.src = nil
			self:_applyBgLook()
			return true
		end
		local res, err = C.resolveImage(src, self.configDir)
		if not res then
			return false, err
		end
		if self._dead then
			return false, "destroyed"
		end
		self.bgImage.Image = res
		self.bgImage.Visible = true
		self.bg.src = tostring(src)
		self:_applyBgLook()
		return true
	end

	function Window:SetBackgroundLook(t)
		for _, k in ipairs({ "visible", "dim", "fit", "speed" }) do
			if t[k] ~= nil then
				self.bg[k] = t[k]
			end
		end
		self:_applyBgLook()
	end

	---------------------------------------------------------------- procedural background effects
	local function accentAt(x)
		local st = C.accentStops()
		local n = #st
		if n == 1 then
			return st[1]
		end
		local f = (x % 1) * n
		local i = math.floor(f)
		return st[i % n + 1]:Lerp(st[(i + 1) % n + 1], f - i)
	end
	C.accentAt = accentAt

	local EFF = {}
	local V2 = Vector2.new
	local WHITE = Color3.new(1, 1, 1)
	local rnd = math.random
	local KP = NumberSequenceKeypoint.new

	EFF.Orbs = function(pat, ctx)
		local orbs = {}
		for i = 1, 3 do
			local o = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UDim2.fromOffset(280 + i * 30, 280 + i * 30), BackgroundColor3 = WHITE, BackgroundTransparency = 0.82, Parent = pat })
			corner(o, 400)
			C.accentGrad(o, i * 70)
			orbs[i] = o
		end
		return function(d, t)
			for i, o in ipairs(orbs) do
				o.Position = UDim2.fromScale(0.5 + 0.42 * math.sin(t * (0.15 + i * 0.05) + i * 2.1), 0.5 + 0.4 * math.cos(t * (0.12 + i * 0.04) + i * 1.3))
			end
		end
	end

	EFF.Grid = function(pat, ctx)
		for i = 1, 15 do
			local l = new("Frame", { Position = UDim2.fromScale(i / 16, 0), Size = UDim2.new(0, 1, 1, 0), Parent = pat })
			C.watch(l, function(th)
				l.BackgroundColor3 = th.text
				l.BackgroundTransparency = 0.94
			end)
		end
		for i = 1, 9 do
			local l = new("Frame", { Position = UDim2.fromScale(0, i / 10), Size = UDim2.new(1, 0, 0, 1), Parent = pat })
			C.watch(l, function(th)
				l.BackgroundColor3 = th.text
				l.BackgroundTransparency = 0.94
			end)
		end
		local scan = new("Frame", { Size = UDim2.new(1, 0, 0, 90), Position = UDim2.fromOffset(0, -90), BackgroundColor3 = WHITE, BackgroundTransparency = 0.8, Parent = pat })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 1), KP(0.8, 0.55), KP(1, 1) }), Parent = scan })
		C.accentGrad(scan, 0)
		return function(d, t)
			scan.Position = UDim2.new(0, 0, ((t / 7) % 1) * 1.3 - 0.2, 0)
		end
	end

	EFF.Snow = function(pat, ctx)
		local fl = {}
		for i = 1, 38 do
			local sz = rnd(2, 5)
			local f = new("Frame", { Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = Color3.fromRGB(236, 242, 255), BackgroundTransparency = 0.15 + rnd() * 0.45, Parent = pat })
			corner(f, sz)
			fl[i] = { f = f, x = rnd(), y = rnd(), v = 0.05 + rnd() * 0.09, sw = 0.01 + rnd() * 0.02, fr = 0.6 + rnd() * 1.2, ph = rnd() * 6.28 }
		end
		return function(d, t)
			for _, s2 in ipairs(fl) do
				s2.y = s2.y + s2.v * d
				if s2.y > 1.04 then
					s2.y, s2.x = -0.04, rnd()
				end
				s2.f.Position = UDim2.fromScale(s2.x + s2.sw * math.sin(t * s2.fr + s2.ph), s2.y)
			end
		end
	end

	EFF.Rain = function(pat, ctx)
		local dr = {}
		for i = 1, 34 do
			local f = new("Frame", { Size = UDim2.fromOffset(1, 12 + rnd(0, 12)), Rotation = 12, BackgroundColor3 = WHITE, BackgroundTransparency = 0.45 + rnd() * 0.3, Parent = pat })
			ctx.tint(f, "BackgroundColor3", rnd() * 0.5)
			dr[i] = { f = f, x = rnd() * 1.1 - 0.05, y = rnd(), v = 0.8 + rnd() * 0.7 }
		end
		return function(d, t)
			for _, r in ipairs(dr) do
				r.y = r.y + r.v * d
				r.x = r.x + 0.04 * d
				if r.y > 1.05 then
					r.y, r.x = -0.06, rnd() * 1.1 - 0.15
				end
				r.f.Position = UDim2.fromScale(r.x, r.y)
			end
		end
	end

	EFF.Stars = function(pat, ctx)
		local st = {}
		for i = 1, 48 do
			local sz = (i % 9 == 0) and 4 or rnd(1, 3)
			local f = new("Frame", { Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = WHITE, Parent = pat })
			corner(f, sz)
			if sz == 4 then
				local g = new("UIStroke", { Thickness = 3, Transparency = 0.8, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
				ctx.tint(g, "Color", rnd())
			end
			ctx.tint(f, "BackgroundColor3", rnd() * 0.4)
			st[i] = { f = f, x = rnd(), y = rnd(), fr = 0.6 + rnd() * 1.8, ph = rnd() * 6.28, v = 0.004 + rnd() * 0.012 }
			f.Position = UDim2.fromScale(st[i].x, st[i].y)
		end
		return function(d, t)
			for _, s2 in ipairs(st) do
				s2.x = s2.x - s2.v * d
				if s2.x < -0.02 then
					s2.x, s2.y = 1.02, rnd()
				end
				s2.f.Position = UDim2.fromScale(s2.x, s2.y)
				s2.f.BackgroundTransparency = 0.15 + 0.8 * (0.5 + 0.5 * math.sin(t * s2.fr + s2.ph))
			end
		end
	end

	EFF.Fireflies = function(pat, ctx)
		local ff = {}
		for i = 1, 16 do
			local f = new("Frame", { Size = UDim2.fromOffset(5, 5), BackgroundColor3 = WHITE, Parent = pat })
			corner(f, 5)
			local g = new("UIStroke", { Thickness = 4, Transparency = 0.82, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
			local ph = rnd()
			ctx.tint(f, "BackgroundColor3", ph)
			ctx.tint(g, "Color", ph)
			ff[i] = { f = f, g = g, bx = 0.08 + rnd() * 0.84, by = 0.1 + rnd() * 0.8, a = 0.2 + rnd() * 0.4, b = 0.2 + rnd() * 0.4, p = rnd() * 6.28, r = 0.04 + rnd() * 0.07 }
		end
		return function(d, t)
			for _, q in ipairs(ff) do
				q.f.Position = UDim2.fromScale(q.bx + q.r * math.sin(t * q.a + q.p), q.by + q.r * math.cos(t * q.b + q.p * 1.3))
				local br = 0.5 + 0.5 * math.sin(t * (q.a * 4) + q.p)
				q.f.BackgroundTransparency = 0.1 + 0.6 * (1 - br)
				q.g.Transparency = 0.65 + 0.3 * (1 - br)
			end
		end
	end

	EFF.Bubbles = function(pat, ctx)
		local bb = {}
		for i = 1, 14 do
			local sz = rnd(10, 34)
			local f = new("Frame", { Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = WHITE, BackgroundTransparency = 0.93, Parent = pat })
			corner(f, sz)
			local g = new("UIStroke", { Thickness = 1.4, Transparency = 0.5, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
			local ph = rnd()
			ctx.tint(g, "Color", ph)
			ctx.tint(f, "BackgroundColor3", ph)
			bb[i] = { f = f, x = rnd(), y = rnd() * 1.1, v = 0.04 + rnd() * 0.08, sw = 0.01 + rnd() * 0.02, fr = 0.5 + rnd(), ph = rnd() * 6.28 }
		end
		return function(d, t)
			for _, b in ipairs(bb) do
				b.y = b.y - b.v * d
				if b.y < -0.1 then
					b.y, b.x = 1.08, rnd()
				end
				b.f.Position = UDim2.fromScale(b.x + b.sw * math.sin(t * b.fr + b.ph), b.y)
			end
		end
	end

	EFF.Waves = function(pat, ctx)
		local layers = {
			{ amp = 0.07, base = 0.16, k = 7, s = 0.9, tr = 0.84 },
			{ amp = 0.06, base = 0.12, k = 11, s = -1.3, tr = 0.88 },
			{ amp = 0.05, base = 0.08, k = 15, s = 1.7, tr = 0.91 },
		}
		local B = 26
		for li, L in ipairs(layers) do
			L.bars = {}
			for i = 1, B do
				local b = new("Frame", { AnchorPoint = V2(0.5, 1), Position = UDim2.fromScale((i - 0.5) / B, 1), Size = UDim2.new(1 / B, 1, L.base, 0), BackgroundColor3 = WHITE, BackgroundTransparency = L.tr, Parent = pat })
				ctx.tint(b, "BackgroundColor3", (i / B) * 0.6 + li * 0.2)
				L.bars[i] = b
			end
		end
		local acc = 0
		return function(d, t)
			acc = acc + d
			if acc < 1 / 30 then
				return
			end
			acc = 0
			for _, L in ipairs(layers) do
				for i, b in ipairs(L.bars) do
					b.Size = UDim2.new(1 / B, 1, L.base + L.amp * math.sin(i / B * L.k + t * L.s), 0)
				end
			end
		end
	end

	EFF.Aurora = function(pat, ctx)
		local bands = {}
		for i = 1, 4 do
			local f = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UDim2.fromOffset(760, 46 + i * 16), BackgroundColor3 = WHITE, BackgroundTransparency = 0.8 + i * 0.02, Parent = pat })
			corner(f, 60)
			ctx.tint(f, "BackgroundColor3", i * 0.22)
			bands[i] = f
		end
		return function(d, t)
			for i, f in ipairs(bands) do
				f.Position = UDim2.fromScale(0.5 + 0.12 * math.sin(t * 0.3 + i), 0.22 + i * 0.15 + 0.05 * math.sin(t * 0.45 + i * 1.7))
				f.Rotation = -18 + 10 * math.sin(t * 0.25 + i * 0.9)
			end
		end
	end

	EFF.Pulse = function(pat, ctx)
		local rings = {}
		for i = 1, 4 do
			local f = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Parent = pat })
			corner(f, 1000)
			local st = new("UIStroke", { Thickness = 1.6, Color = WHITE, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
			ctx.tint(st, "Color", i * 0.25)
			rings[i] = { f = f, st = st, off = (i - 1) / 4 }
		end
		local core = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = WHITE, BackgroundTransparency = 0.3, Parent = pat })
		corner(core, 8)
		ctx.tint(core, "BackgroundColor3", 0)
		return function(d, t)
			for _, r in ipairs(rings) do
				local p = (t * 0.18 + r.off) % 1
				local sz = 20 + 560 * p
				r.f.Size = UDim2.fromOffset(sz, sz)
				r.st.Transparency = 0.25 + 0.75 * p
			end
			core.BackgroundTransparency = 0.3 + 0.2 * math.sin(t * 2)
		end
	end

	-- hexagon outline built from six rotated bars inside a CanvasGroup (so it can fade / tint as one piece)
	local function hexNew(parent, a, th)
		local W, H = 2 * a + th * 2, math.sqrt(3) * a + th * 2
		local g = new("CanvasGroup", { AnchorPoint = V2(0.5, 0.5), Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Parent = parent })
		local r = a * math.sqrt(3) / 2
		for i = 0, 5 do
			local mid = math.rad(60 * i + 30)
			new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UDim2.fromOffset(a + th, th), Position = UDim2.fromOffset(W / 2 + r * math.cos(mid), H / 2 + r * math.sin(mid)), Rotation = 60 * i + 120, BackgroundColor3 = WHITE, Parent = g })
		end
		return g
	end
	C.hexagon = hexNew

	EFF.Hexagons = function(pat, ctx)
		local hx = {}
		for i = 1, 9 do
			local a = rnd(16, 48)
			local g = hexNew(pat, a, 1.5)
			ctx.tint(g, "GroupColor3", rnd())
			hx[i] = { g = g, x = rnd(), y = rnd(), v = 0.01 + rnd() * 0.025, w = (rnd() - 0.5) * 14, ph = rnd() * 6.28, fr = 0.4 + rnd() * 0.8 }
			g.Rotation = rnd() * 60
		end
		-- honeycomb cluster that ripples
		local cl = {}
		local a = 24
		local cx, cy = 0.8, 0.5
		local pts = { { 0, 0 } }
		for k = 0, 5 do
			local ang = math.rad(60 * k + 30)
			pts[#pts + 1] = { math.cos(ang) * math.sqrt(3) * a, math.sin(ang) * math.sqrt(3) * a }
		end
		for i, pt in ipairs(pts) do
			local g = hexNew(pat, a - 1.5, 1.5)
			g.Position = UDim2.new(cx, pt[1], cy, pt[2])
			ctx.tint(g, "GroupColor3", 0.1 + i * 0.1)
			cl[i] = { g = g, d = math.sqrt(pt[1] ^ 2 + pt[2] ^ 2) / (a * 2) }
		end
		return function(d, t)
			for _, h in ipairs(hx) do
				h.y = h.y - h.v * d
				if h.y < -0.12 then
					h.y, h.x = 1.12, rnd()
				end
				h.g.Position = UDim2.fromScale(h.x + 0.02 * math.sin(t * 0.3 + h.ph), h.y)
				h.g.Rotation = h.g.Rotation + h.w * d
				h.g.GroupTransparency = 0.55 + 0.3 * math.sin(t * h.fr + h.ph)
			end
			for _, c in ipairs(cl) do
				c.g.GroupTransparency = 0.45 + 0.4 * (0.5 + 0.5 * math.sin(t * 2.2 - c.d * 2.4))
			end
		end
	end

	EFF.Matrix = function(pat, ctx)
		local chars = "01ABCDEF<>/+=*#%$"
		local function rt(n)
			local out = {}
			for i = 1, n do
				local k = rnd(1, #chars)
				out[i] = string.sub(chars, k, k)
			end
			return table.concat(out, "\n")
		end
		local N = 16
		local cols = {}
		for i = 1, N do
			local l = new("TextLabel", { Size = UDim2.fromOffset(14, 130), AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale((i - 0.5) / N, -0.3), Text = rt(10), TextSize = 12, Font = Enum.Font.RobotoMono, TextColor3 = WHITE, Parent = pat })
			new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 1), KP(0.75, 0.55), KP(1, 0.1) }), Parent = l })
			ctx.tint(l, "TextColor3", i / N)
			cols[i] = { l = l, x = (i - 0.5) / N, y = rnd() * 1.2 - 0.3, v = 0.12 + rnd() * 0.2 }
		end
		local acc = 0
		return function(d, t)
			acc = acc + d
			local mutate = acc > 0.18
			if mutate then
				acc = 0
			end
			for _, c in ipairs(cols) do
				c.y = c.y + c.v * d
				if c.y > 1.05 then
					c.y = -0.35
					c.l.Text = rt(10)
				elseif mutate and rnd() < 0.35 then
					c.l.Text = rt(10)
				end
				c.l.Position = UDim2.fromScale(c.x, c.y)
			end
		end
	end

	EFF.Embers = function(pat, ctx)
		local em = {}
		for i = 1, 24 do
			local sz = rnd(2, 5)
			local f = new("Frame", { Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = WHITE, Parent = pat })
			ctx.tint(f, "BackgroundColor3", 0.5 + rnd() * 0.5)
			em[i] = { f = f, x = rnd(), y = rnd(), v = 0.06 + rnd() * 0.12, sw = 0.015 + rnd() * 0.03, fr = 0.8 + rnd() * 1.4, ph = rnd() * 6.28, w = (rnd() - 0.5) * 240 }
		end
		return function(d, t)
			for _, e in ipairs(em) do
				e.y = e.y - e.v * d
				if e.y < -0.05 then
					e.y, e.x = 1.05, rnd()
				end
				e.f.Position = UDim2.fromScale(e.x + e.sw * math.sin(t * e.fr + e.ph), e.y)
				e.f.Rotation = e.f.Rotation + e.w * d
				e.f.BackgroundTransparency = 0.1 + 0.85 * (1 - e.y) ^ 2
			end
		end
	end

	EFF.Shapes = function(pat, ctx)
		local sh = {}
		for i = 1, 12 do
			local sz = rnd(18, 60)
			local f = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UDim2.fromOffset(sz, sz), BackgroundTransparency = 1, Parent = pat })
			if i % 3 == 0 then
				corner(f, sz)
			else
				corner(f, 4)
			end
			local g = new("UIStroke", { Thickness = 1.3, Transparency = 0.55, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
			ctx.tint(g, "Color", rnd())
			sh[i] = { f = f, x = rnd(), y = rnd(), v = 0.015 + rnd() * 0.03, w = (rnd() - 0.5) * 40, sw = 0.02 * rnd() }
			f.Rotation = rnd() * 90
		end
		return function(d, t)
			for i, q in ipairs(sh) do
				q.y = q.y - q.v * d
				if q.y < -0.15 then
					q.y, q.x = 1.15, rnd()
				end
				q.f.Position = UDim2.fromScale(q.x + q.sw * math.sin(t * 0.4 + i), q.y)
				q.f.Rotation = q.f.Rotation + q.w * d
			end
		end
	end

	EFF.Scanlines = function(pat, ctx)
		for i = 1, 70 do
			new("Frame", { Position = UDim2.fromScale(0, i / 71), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.8, Parent = pat })
		end
		local band = new("Frame", { Size = UDim2.new(1, 0, 0, 120), Position = UDim2.fromOffset(0, -120), BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, Parent = pat })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 1), KP(0.5, 0.6), KP(1, 1) }), Parent = band })
		ctx.tint(band, "BackgroundColor3", 0)
		return function(d, t)
			band.Position = UDim2.new(0, 0, ((t / 5) % 1) * 1.4 - 0.25, 0)
		end
	end

	C.BackgroundStyles = { "None", "Orbs", "Grid", "Snow", "Rain", "Stars", "Fireflies", "Bubbles", "Waves", "Aurora", "Pulse", "Hexagons", "Matrix", "Embers", "Shapes", "Scanlines" }

	function Window:SetBackgroundStyle(name)
		self._bgTok = (self._bgTok or 0) + 1
		local tok = self._bgTok
		self.bgPattern:ClearAllChildren()
		local build = EFF[name or ""]
		self.bg.style = build and name or "None"
		if not build then
			return
		end
		local pat = self.bgPattern
		local colored = {}
		local ctx = {
			tint = function(inst, prop, ph)
				colored[#colored + 1] = { inst, prop, ph }
				inst[prop] = accentAt(ph)
			end,
		}
		local update = build(pat, ctx)
		local t, acc = 0, 0
		C.addTicker(function(dt)
			if self._bgTok ~= tok or pat.Parent == nil then
				return false
			end
			if C.reduceMotion then
				return true
			end
			local d = dt * (self.bg.speed or 1)
			t = t + d
			if update then
				update(d, t)
			end
			acc = acc + dt
			if acc >= 0.2 then
				acc = 0
				local base = C.custom.anim and C.phase or 0
				for _, c in ipairs(colored) do
					c[1][c[2]] = accentAt(c[3] + base)
				end
			end
			return true
		end)
	end

	---------------------------------------------------------------- maximize helper lives above; spotlight (search everything)
	local function subseq(q, str)
		local qi = 1
		for i = 1, #str do
			if string.sub(str, i, i) == string.sub(q, qi, qi) then
				qi = qi + 1
				if qi > #q then
					return true
				end
			end
		end
		return false
	end

	function Window:_buildSpotlight()
		local ov = new("TextButton", { Name = "Spotlight", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 60, Parent = self.body })
		local card = new("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 40), Size = UDim2.new(0.86, 0, 0, 50), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ZIndex = 61, Parent = ov })
		corner(card, 14)
		C.bind(card, "BackgroundColor3", "surface2")
		C.rimAccent(card, 1.4)
		C.icon(card, "search", 16, "muted", { Position = UDim2.fromOffset(14, 17), ZIndex = 62 })
		local tb = new("TextBox", { Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -54, 0, 50), ClearTextOnFocus = false, TextXAlignment = H_LEFT, TextSize = 14, PlaceholderText = "Search settings and tabs...", Text = "", ZIndex = 62, Parent = card })
		C.bind(tb, "TextColor3", "text")
		C.bind(tb, "PlaceholderColor3", "dim")
		local res = new("Frame", { Position = UDim2.fromOffset(8, 52), Size = UDim2.new(1, -16, 0, 0), BackgroundTransparency = 1, ZIndex = 62, Parent = card })
		list(res, 2)
		local sp = { ov = ov, card = card, tb = tb, res = res, results = {} }
		self.spot = sp
		ov.MouseButton1Click:Connect(function()
			self:CloseSpotlight()
		end)
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			if ov.Visible then
				self:_spotQuery(tb.Text)
			end
		end)
		tb.FocusLost:Connect(function(enter)
			if enter and ov.Visible and sp.results[1] then
				self:_spotPick(sp.results[1])
			end
		end)
	end

	function Window:_spotQuery(q)
		local sp = self.spot
		q = string.lower(q or "")
		local items = {}
		for _, t in ipairs(self.tabs) do
			items[#items + 1] = { name = t.name, sub = "Tab", tab = t, kind = "tab", key = "Tab/" .. t.name }
		end
		for _, e in ipairs(self.index) do
			items[#items + 1] = { name = e.name, sub = e.tab.name .. (e.section ~= "" and (" - " .. e.section) or ""), tab = e.tab, row = e.row, key = e.tab.name .. "/" .. e.name }
		end
		local scored = {}
		for _, it in ipairs(items) do
			local n = string.lower(it.name)
			local sc
			if q ~= "" and self:IsPinned(it.key) then
				it.pinBonus = 30
			end
			if q == "" then
				sc = self:IsPinned(it.key) and 100 or (it.kind == "tab" and 50 or nil)
			else
				local a = string.find(n, q, 1, true)
				if a then
					sc = 200 - a - #n * 0.01
				elseif subseq(q, n) then
					sc = 20
				elseif string.find(string.lower(it.sub or ""), q, 1, true) then
					sc = 10
				end
			end
			if sc then
				it.score = sc + (it.pinBonus or 0)
				scored[#scored + 1] = it
			end
		end
		table.sort(scored, function(a, b)
			if a.score ~= b.score then
				return a.score > b.score
			end
			return a.name < b.name
		end)
		for _, c in ipairs(sp.res:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		sp.results = {}
		local n = math.min(8, #scored)
		for i = 1, n do
			local it = scored[i]
			sp.results[i] = it
			local row = new("TextButton", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = i, ZIndex = 63, Parent = sp.res })
			corner(row, 9)
			if i == 1 then
				row.BackgroundColor3 = C.theme.text
				row.BackgroundTransparency = 0.9
			end
			C.label(row, it.name, 13, "text", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.55, -12, 1, 0), ZIndex = 64, TruncateText = nil, TextTruncate = Enum.TextTruncate.AtEnd })
			C.label(row, it.sub or "", 11, "dim", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -40, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), TextXAlignment = H_RIGHT, ZIndex = 64, TextTruncate = Enum.TextTruncate.AtEnd })
			local pinB = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Text = "", ZIndex = 65, Parent = row })
			corner(pinB, 7)
			local pinIc = C.icon(pinB, "pin", 14, self:IsPinned(it.key) and "text" or "dim", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 66 })
			it.pinBtn = pinB
			pinB.MouseButton1Click:Connect(function()
				local on = self:TogglePin(it.key)
				C.setIconKey(pinIc, on and "text" or "dim")
			end)
			row.MouseEnter:Connect(function()
				row.BackgroundColor3 = C.theme.text
				row.BackgroundTransparency = 0.92
			end)
			row.MouseLeave:Connect(function()
				row.BackgroundTransparency = (i == 1) and 0.9 or 1
			end)
			row.MouseButton1Click:Connect(function()
				self:_spotPick(it)
			end)
		end
		local h = n * 36
		sp.res.Size = UDim2.new(1, -16, 0, h)
		sp.card.Size = UDim2.new(0.86, 0, 0, 58 + h)
	end

	function Window:IsPinned(key)
		for _, k in ipairs(self.pins) do
			if k == key then
				return true
			end
		end
		return false
	end

	function Window:TogglePin(key)
		for i, k in ipairs(self.pins) do
			if k == key then
				table.remove(self.pins, i)
				self.PinsChanged:Fire()
				return false
			end
		end
		self.pins[#self.pins + 1] = key
		self.PinsChanged:Fire()
		return true
	end

	--- resolved pinned entries: { name, sub, tab, row, key }
	function Window:PinnedEntries()
		local out = {}
		for _, key in ipairs(self.pins) do
			local found
			for _, t in ipairs(self.tabs) do
				if "Tab/" .. t.name == key then
					found = { name = t.name, sub = "Tab", tab = t, key = key }
				end
			end
			if not found then
				for _, e in ipairs(self.index) do
					if e.tab.name .. "/" .. e.name == key then
						found = { name = e.name, sub = e.tab.name, tab = e.tab, row = e.row, key = key }
						break
					end
				end
			end
			if found then
				out[#out + 1] = found
			end
		end
		return out
	end

	--- centred question card. o: Title, Text, Yes, No, Callback(bool). Returns { Close }
	function Window:Ask(o)
		local ov = new("TextButton", { Name = "Ask", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 80, Parent = self.body })
		C.tween(ov, { BackgroundTransparency = 0.45 }, 0.2)
		local card = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 14), Size = UDim2.fromOffset(320, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 81, Parent = ov })
		corner(card, 16)
		C.bind(card, "BackgroundColor3", "surface2")
		C.rimAccent(card, 1.6)
		pad(card, 18, 16, 18, 16)
		local col = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 82, Parent = card })
		list(col, 8)
		C.label(col, o.Title or "", 16, "text", { Size = UDim2.new(1, 0, 0, 22), Font = Enum.Font.GothamBold, TextXAlignment = H_CENTER, ZIndex = 82, LayoutOrder = 1, NoTr = o.NoTr })
		C.label(col, o.Text or "", 12, "muted", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = H_CENTER, ZIndex = 82, LayoutOrder = 2, NoTr = o.NoTr })
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, ZIndex = 82, LayoutOrder = 3, Parent = col })
		local rl = list(row, 8, Enum.FillDirection.Horizontal)
		rl.HorizontalAlignment = Enum.HorizontalAlignment.Center
		local handle = { Closed = false }
		local function finish(yes)
			if handle.Closed then
				return
			end
			handle.Closed = true
			C.tween(ov, { BackgroundTransparency = 1 }, 0.15)
			task.delay(0.16, function()
				pcall(function()
					ov:Destroy()
				end)
			end)
			if o.Callback then
				task.spawn(o.Callback, yes)
			end
		end
		function handle:Close()
			finish(nil)
		end
		local function btn(text, order, primary, yes)
			local b = new("TextButton", { Size = UDim2.new(0.5, -4, 1, 0), LayoutOrder = order, Text = "", BackgroundTransparency = 0, ZIndex = 82, ClipsDescendants = true, Parent = row })
			corner(b, 10)
			if primary then
				b.BackgroundColor3 = Color3.new(1, 1, 1)
				C.accentGrad(b, 25)
			else
				C.bind(b, "BackgroundColor3", "surface3")
			end
			C.label(b, text, 13, primary and "onAcc" or "text", { Size = UDim2.fromScale(1, 1), TextXAlignment = H_CENTER, Font = Enum.Font.GothamBold, ZIndex = 83 })
			b.MouseButton1Click:Connect(function()
				finish(yes)
			end)
			return b
		end
		handle.yes = btn(o.Yes or "Sure", 1, true, true)
		handle.no = btn(o.No or "Nah", 2, false, false)
		C.tween(card, { Position = UDim2.fromScale(0.5, 0.5) }, 0.25, Enum.EasingStyle.Back)
		self.ask = handle
		return handle
	end

	function Window:_jumpTo(tab, row)
		local page = tab.page
		local s = self.layout.s
		local ra, pa = row.AbsolutePosition, page.AbsolutePosition
		local y = (ra.Y - pa.Y) / s + page.CanvasPosition.Y
		page.CanvasPosition = Vector2.new(0, math.max(0, y - 24))
		task.delay(0.1, function()
			if self._dead or row.Parent == nil then
				return
			end
			local r, pg = row.AbsolutePosition, self.pages.AbsolutePosition
			local sz = row.AbsoluteSize
			local fl = new("Frame", { Position = UDim2.fromOffset((r.X - pg.X) / s, (r.Y - pg.Y) / s), Size = UDim2.fromOffset(sz.X / s, sz.Y / s), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.55, ZIndex = 20, Parent = self.pages })
			corner(fl, 9)
			C.accentGrad(fl, 0)
			C.tween(fl, { BackgroundTransparency = 1 }, 0.9)
			task.delay(1, function()
				pcall(function()
					fl:Destroy()
				end)
			end)
		end)
	end

	function Window:_spotPick(it)
		self:CloseSpotlight()
		it.tab:Select()
		if it.tab.isFolder and it.tab.Open then
			it.tab:Open(true)
		end
		if it.row then
			task.delay(0.06, function()
				if not self._dead then
					self:_jumpTo(it.tab, it.row)
				end
			end)
		end
	end

	function Window:OpenSpotlight()
		if self.state ~= "open" then
			self:Open()
		end
		if self.shaded then
			self:SetShaded(false)
		end
		if not self.spot then
			self:_buildSpotlight()
		end
		local sp = self.spot
		sp.ov.Visible = true
		C.tween(sp.ov, { BackgroundTransparency = 0.5 }, 0.18)
		sp.card.Position = UDim2.new(0.5, 0, 0, 24)
		C.tween(sp.card, { Position = UDim2.new(0.5, 0, 0, 40) }, 0.22, Enum.EasingStyle.Back)
		sp.tb.Text = ""
		self:_spotQuery("")
		pcall(function()
			sp.tb:CaptureFocus()
		end)
	end

	function Window:CloseSpotlight()
		local sp = self.spot
		if not sp or not sp.ov.Visible then
			return
		end
		sp.ov.Visible = false
		sp.ov.BackgroundTransparency = 1
		pcall(function()
			sp.tb:ReleaseFocus()
		end)
	end

	---------------------------------------------------------------- floating widgets
	local Floating = {}
	Floating.__index = Floating

	--- o: Size (Vector2), Default(V)->x,y, Draggable(true)
	function Window:AddFloating(o)
		local f = setmetatable({ win = self, size = o.Size }, Floating)
		f.frame = new("Frame", { Size = UDim2.fromOffset(o.Size.X, o.Size.Y), ZIndex = 20, Parent = self.gui })
		f.Tapped = Signal.new()
		local V = self:_viewport()
		local dx, dy = 12, 12
		if o.Default then
			dx, dy = o.Default(V)
		end
		f.x, f.y = dx, dy
		f.draggable = o.Draggable ~= false
		self.floats[#self.floats + 1] = f
		f:SetPos(f.x, f.y)
		if f.draggable then
			C.dragify(f.frame, {
				get = function()
					return f.x, f.y
				end,
				set = function(x, y)
					f:SetPos(x, y)
				end,
				onEnd = function(moved)
					if not moved then
						if f.onTap then
							f.onTap()
						end
						f.Tapped:Fire()
					end
				end,
				canStart = function()
					return f.editable ~= false
				end,
			}, self.maid)
		end
		return f
	end

	function Floating:_clampPos(x, y)
		local V = self.win:_viewport()
		local m = 4
		local k = self.k or 1
		x = clamp(x, m, math.max(m, V.X - self.size.X * k - m))
		y = clamp(y, m, math.max(m, V.Y - self.size.Y * k - m))
		return x, y
	end
	function Floating:SetPos(x, y)
		x, y = self:_clampPos(x, y)
		self.x, self.y = x, y
		self.frame.Position = UDim2.fromOffset(x, y)
	end
	function Floating:_reclamp(oldV)
		local V = self.win:_viewport()
		if oldV and oldV.X > 0 and oldV.Y > 0 then
			self:SetPos(self.x * V.X / oldV.X, self.y * V.Y / oldV.Y)
		else
			self:SetPos(self.x, self.y)
		end
	end
	function Floating:SetSize(sz)
		self.size = sz
		self.frame.Size = UDim2.fromOffset(sz.X, sz.Y)
		self:SetPos(self.x, self.y)
	end
	function Floating:Show(b)
		self.frame.Visible = b ~= false
	end

	--- floating panel listing every flagged toggle that is currently on. o.Filter(flagName, obj)->bool optional.
	function Window:AddActiveList(o)
		o = o or {}
		local f = self:AddFloating({ Size = Vector2.new(150, 30), Default = o.Default or function(V)
			return V.X - 170, 110
		end })
		self.activeList = f
		local fr = f.frame
		fr.Visible = false
		corner(fr, 12)
		C.bind(fr, "BackgroundColor3", "surface")
		fr.BackgroundTransparency = 0.1
		C.rimAccent(fr, 1.2)
		C.label(fr, "ACTIVE", 10, "dim", { Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 12), Font = Enum.Font.GothamBold })
		local rows, sig, enabled = {}, "", true
		local function pass(name, obj)
			if o.Filter then
				return o.Filter(name, obj)
			end
			return obj.kind == "toggle" and obj.Value == true and not string.find(name, "^ui%.")
		end
		local function refresh()
			local names = {}
			for _, fname in ipairs(self.flagOrder) do
				local obj = self.flags[fname]
				if obj and obj.Name and pass(fname, obj) then
					names[#names + 1] = obj.Name
				end
			end
			local key = table.concat(names, "|")
			if key ~= sig then
				sig = key
				for _, r in ipairs(rows) do
					r:Destroy()
				end
				rows = {}
				for i, nm in ipairs(names) do
					local r = new("Frame", { Position = UDim2.fromOffset(10, 22 + (i - 1) * 20), Size = UDim2.new(1, -20, 0, 18), BackgroundTransparency = 1, Parent = fr })
					local dot = new("Frame", { Position = UDim2.fromOffset(0, 6), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.new(1, 1, 1), Parent = r })
					corner(dot, 6)
					C.accentGrad(dot, 45)
					local l = C.label(r, nm, 12, "text", { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -14, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, TextTransparency = 1 })
					C.tween(l, { TextTransparency = 0 }, 0.25)
					rows[i] = r
				end
				f:SetSize(Vector2.new(150, 28 + #names * 20))
			end
			fr.Visible = enabled and #rows > 0
		end
		local acc = 0
		C.addTicker(function(dt)
			if fr.Parent == nil then
				return false
			end
			acc = acc + dt
			if acc >= 0.25 then
				acc = 0
				refresh()
			end
			return true
		end)
		function f:SetEnabled(b)
			enabled = b and true or false
			refresh()
		end
		refresh()
		return f
	end

	---------------------------------------------------------------- notifications
	-- an outline with two bright spots travelling around the card
	function __rvT1_1.spinRim(frame, a, b, thickness)
		local s = Instance.new("UIStroke")
		s.Thickness, s.ApplyStrokeMode, s.Color = thickness or 1.8, Enum.ApplyStrokeMode.Border, Color3.new(1, 1, 1)
		s.Parent = frame
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.5, b), ColorSequenceKeypoint.new(1, a) })
		g.Parent = s
		game:GetService("TweenService"):Create(g, TweenInfo.new(4.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()
		return s
	end

	--- turns an existing outline into a spinning two colour one
	function __rvT1_1.spinStroke(st)
		st.Color = Color3.new(1, 1, 1)
		local g = Instance.new("UIGradient")
		local a, b = Color3.new(1, 1, 1), Color3.new(1, 1, 1)
		g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.25, Color3.new(0, 0, 0)), ColorSequenceKeypoint.new(0.5, b), ColorSequenceKeypoint.new(0.75, Color3.new(0, 0, 0)), ColorSequenceKeypoint.new(1, a) })
		g.Parent = st
		game:GetService("TweenService"):Create(g, TweenInfo.new(4.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()
		return st
	end

	function Window:Notify(o)
		if self.settings.notifications == false then
			return
		end
		if __rvT1_1.noted then __rvT1_1.noted(o.Title) end
		if __rvT1_1.muted and __rvT1_1.muted("muteNotif", o.Title) then return end
		local t = C.theme
		local kind = o.Type or "info"
		local key = (kind == "good" and "good") or (kind == "warn" and "warn") or (kind == "bad" and "bad") or "text"
		local f = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = t.surface3,
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = self.toasts,
		})
		corner(f, 10)
		C.rim(f, 1)
		pad(f, 12, 9, 12, 9)
		local inner = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = f })
		list(inner, 2)
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 16),
			Text = C.tr(o.Title or ""),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = t.text,
			TextXAlignment = H_LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 1,
			Parent = inner,
		})
		if o.Text and o.Text ~= "" then
			new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = C.tr(o.Text),
				TextSize = 12,
				TextColor3 = t.muted,
				TextXAlignment = H_LEFT,
				TextWrapped = true,
				LayoutOrder = 2,
				Parent = inner,
			})
		end
		local click = new("TextButton", { Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = f })
		local prog = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 5), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = t[key], BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 6, Parent = click })
		corner(prog, 1)
		C.tween(prog, { Size = UDim2.new(0, 0, 0, 2) }, o.Duration or 4, Enum.EasingStyle.Linear)
		pcall(function() local ns = __rvT1_1.notifSound if ns then ns(nil, o.Title) end end)
		local dead = false
		local function kill()
			if dead then
				return
			end
			dead = true
			C.tween(f, { BackgroundTransparency = 1 }, 0.15)
			task.delay(C.reduceMotion and 0 or 0.16, function()
				pcall(function()
					f:Destroy()
				end)
			end)
		end
		click.MouseButton1Click:Connect(kill)
		C.tween(f, { BackgroundTransparency = C.T(0.05) }, 0.18)
		task.delay(o.Duration or 4, kill)
		-- 3 in total, counting the Roblox ones that are still up; oldest goes first
		local mine = {}
		for _, c in ipairs(self.toasts:GetChildren()) do
			if c:IsA("Frame") then mine[#mine + 1] = c end
		end
		local room = math.max(1, 3 - (__rvT1_1.coreCount and __rvT1_1.coreCount() or 0))
		for i = 1, #mine - room do
			if mine[i] ~= f then pcall(function() mine[i]:Destroy() end) end
		end
		local toasts = self.toasts
		__rvT1_1.ownCount = function()
			local n = 0
			pcall(function()
				for _, c in ipairs(toasts:GetChildren()) do if c:IsA("Frame") then n += 1 end end
			end)
			return n
		end
	end

	---------------------------------------------------------------- tabs
	function Window:AddTab(o)
		local tab = setmetatable({ win = self, name = o.Name }, Tab)
		local idx = #self.tabs + 1
		local rh = C.touch and 36 or 32
		local btn = new("TextButton", { Size = UDim2.new(1, 0, 0, rh), LayoutOrder = idx, ClipsDescendants = true, Parent = self.tabList })
		corner(btn, 10)
		btn.InputBegan:Connect(function(i)
			if isPress(i) then
				C.ripple(btn, i.Position.X, i.Position.Y)
			end
		end)
		tab.btn = btn
		tab.stroke = new("UIStroke", { Thickness = 1.2, Transparency = 0.15, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = false, Parent = btn })
		C.accentGrad(tab.stroke, 0)
		tab.icon = C.icon(btn, o.Icon or "dot", 18, "muted")
		tab.icon.Position = UDim2.new(0, 12, 0.5, -9)
		tab.label = C.label(btn, o.Name, 12, "muted", { Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -46, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		local page = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 3,
			ElasticBehavior = Enum.ElasticBehavior.Never,
			Visible = false,
			Parent = self.pages,
		})
		C.bind(page, "ScrollBarImageColor3", "muted")
		tab.page = page
		local holder = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = page })
		pad(holder, 12, 12, 12, 14)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Wraps = true,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = holder,
		})
		tab.holder = holder
		tab.seq = 0
		btn.MouseButton1Click:Connect(function()
			if tab.dragging then return end
			local L = self.layout
			if L and L.dock and self.activeTab == tab and self.state == "open" then
				self:Hide()
				return
			end
			tab:Select()
			if L and L.dock and self.state ~= "open" then
				self:Open()
			end
		end)
		btn.MouseEnter:Connect(function()
			if self.activeTab ~= tab then
				btn.BackgroundColor3 = C.theme.text
				btn.BackgroundTransparency = 0.93
			end
		end)
		btn.MouseLeave:Connect(function()
			if self.activeTab ~= tab then
				btn.BackgroundTransparency = 1
			end
		end)
		self.tabs[idx] = tab
		C.watch(btn, function(t)
			tab:_paint()
		end)
		if self.layout then
			self:_styleTab(tab)
			if self.layout.float then
				self:_layout()
			end
		end
		if idx == 1 then
			tab:Select()
		end
		return tab
	end

	function Tab:_paint()
		local act = self.win.activeTab == self
		local t = C.theme
		self.btn.BackgroundColor3 = t.surface3
		self.btn.BackgroundTransparency = act and C.T(0.1) or 1
		self.stroke.Enabled = act
		self.label.TextColor3 = act and t.text or t.muted
		C.setIconKey(self.icon, act and "text" or "muted")
	end

	function Tab:Select()
		local w = self.win
		local old = w.activeTab
		w.activeTab = self
		for _, t in ipairs(w.tabs) do
			t.page.Visible = (t == self)
			t:_paint()
		end
		if w.layout and (w.layout.pill or w.layout.vdock) then
			w._dockSet = true
			for _, t in ipairs(w.tabs) do
				w:_styleTab(t)
			end
			w:_dockSize()
		end
		if old ~= self then
			if C.sfx and old then C.sfx("tab") end
			self.page.CanvasPosition = Vector2.new(0, 0)
			self.page.Position = UDim2.fromOffset(0, 12)
			C.tween(self.page, { Position = UDim2.fromOffset(0, 0) }, 0.22)
			if not C.reduceMotion and self.icon then
				local ip = w:_iconPos()
				self.icon.Size = UDim2.fromOffset(24, 24)
				self.icon.Position = UDim2.new(ip.X.Scale, ip.X.Offset - 3, ip.Y.Scale, ip.Y.Offset - 3)
				C.tween(self.icon, { Size = UDim2.fromOffset(18, 18), Position = ip }, 0.3, Enum.EasingStyle.Back)
			end
		end
		if w._openDD then
			w._openDD:_close()
		end
		w.TabChanged = w.TabChanged or Signal.new()
		w.TabChanged:Fire(self.name)
	end

	---------------------------------------------------------------- folders (a card that opens a sub page, with Back)
	--- o: Name, Icon, Description. The returned folder behaves like a tab: folder:AddSection{...}
	function Tab:AddFolder(o)
		local win = self.win
		self.seq = self.seq + 1
		local order = self.seq
		local card = new("TextButton", { Size = UDim2.new(1, 0, 0, 58), LayoutOrder = order, Text = "", BackgroundTransparency = 0, ClipsDescendants = true, Parent = self.holder })
		corner(card, 12)
		C.bind(card, "BackgroundColor3", "surface2")
		C.rim(card, 1)
		card.InputBegan:Connect(function(i)
			if isPress(i) then
				C.ripple(card, i.Position.X, i.Position.Y)
			end
		end)
		local ib = new("Frame", { Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = Color3.new(1, 1, 1), Parent = card })
		corner(ib, 10)
		C.bind(ib, "BackgroundColor3", "surface3")
		C.hair(ib)
		C.icon(card, o.Icon or "layout-grid", 18, "text", { Position = UDim2.fromOffset(22, 20), ZIndex = 3 })
		C.label(card, o.Name or "Folder", 14, "text", { Position = UDim2.fromOffset(62, 9), Size = UDim2.new(1, -100, 0, 20), Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
		C.label(card, o.Description or "", 11, "muted", { Position = UDim2.fromOffset(62, 30), Size = UDim2.new(1, -100, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd })
		C.icon(card, "chevron-right", 16, "muted", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0) })

		local page = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = order, Parent = self.holder })
		local inner = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = page })
		list(inner, 8)
		local back = new("TextButton", { Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 0, Text = "", BackgroundTransparency = 0, Parent = inner })
		corner(back, 10)
		C.bind(back, "BackgroundColor3", "surface2")
		C.rim(back, 1)
		C.icon(back, "arrow-left", 15, "text", { Position = UDim2.fromOffset(12, 10) })
		C.label(back, "Back", 13, "text", { Position = UDim2.fromOffset(36, 0), Size = UDim2.new(0, 60, 1, 0), Font = Enum.Font.GothamSemibold })
		C.label(back, o.Name or "", 13, "muted", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(1, -110, 1, 0), TextXAlignment = H_RIGHT, TextTruncate = Enum.TextTruncate.AtEnd })
		local holder = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = inner })
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })

		local f = setmetatable({ win = win, name = self.name .. " / " .. (o.Name or "Folder"), parent = self, isFolder = true, seq = 0, holder = holder, page = self.page, card = card, pageFrame = page }, Tab)
		local hidden, savedY = {}, 0
		function f:Open(instant)
			if self.opened then
				return
			end
			self.opened = true
			savedY = self.parent.page.CanvasPosition.Y
			hidden = {}
			for _, c in ipairs(self.parent.holder:GetChildren()) do
				if c:IsA("GuiObject") and c ~= page and c.Visible then
					hidden[#hidden + 1] = c
					c.Visible = false
				end
			end
			page.Visible = true
			if not instant then
				self.parent.page.CanvasPosition = Vector2.new(0, 0)
				inner.Position = UDim2.fromOffset(0, 14)
				C.tween(inner, { Position = UDim2.fromOffset(0, 0) }, 0.24, Enum.EasingStyle.Quint)
			end
		end
		function f:Close()
			if not self.opened then
				return
			end
			self.opened = false
			page.Visible = false
			for _, c in ipairs(hidden) do
				if c.Parent then
					c.Visible = true
				end
			end
			hidden = {}
			self.parent.page.CanvasPosition = Vector2.new(0, savedY)
		end
		function f:Select()
			self.parent:Select()
		end
		card.MouseButton1Click:Connect(function()
			f:Open()
		end)
		back.MouseButton1Click:Connect(function()
			f:Close()
		end)
		win.folders = win.folders or {}
		win.folders[#win.folders + 1] = f
		win.index[#win.index + 1] = { name = o.Name or "Folder", tab = self, row = card, section = "" }
		return f
	end

	---------------------------------------------------------------- sections
	--- o: Title, Icon, Half (two columns when there is room), Collapsible, Collapsed
	function Tab:AddSection(o)
		local win = self.win
		o = o or {}
		self.seq = self.seq + 1
		local sec = setmetatable({ win = win, tab = self }, Section)
		local f = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = self.seq,
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = self.holder,
		})
		corner(f, 12)
		C.rim(f, 1)
		C.grad(f, "card1", "card2", nil, 100)
		C.watch(f, function()
			f.BackgroundTransparency = C.T(C.theme.cardT)
		end)
		pad(f, 10, 8, 10, 10)
		list(f, 6)
		sec.frame = f
		if o.Half then
			win.halves[#win.halves + 1] = f
			f.Size = (win.layout and win.layout.cols == 2) and UDim2.new(0.5, -4, 0, 0) or UDim2.new(1, 0, 0, 0)
		end
		local head = new("TextButton", { Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 0, Parent = f })
		local x = 0
		if o.Icon then
			local ic = C.icon(head, o.Icon, 14, "muted")
			ic.Position = UDim2.new(0, 0, 0.5, -7)
			x = 22
		end
		sec.titleLabel = C.label(head, o.Title or "", 12, "muted", { Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 22, 1, 0), Font = Enum.Font.GothamSemibold })
		local body = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = f })
		list(body, 4)
		sec.body = body
		if o.Collapsible then
			local chev = C.icon(head, "chevron-down", 14, "dim", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0) })
			local function apply(c)
				body.Visible = not c
				chev.Rotation = c and -90 or 0
			end
			sec.collapsed = o.Collapsed and true or false
			apply(sec.collapsed)
			head.MouseButton1Click:Connect(function()
				sec.collapsed = not sec.collapsed
				apply(sec.collapsed)
			end)
		end
		sec.order = 0
		return sec
	end

	function Section:_next()
		self.order = self.order + 1
		return self.order
	end
	function Section:SetVisible(b)
		self.frame.Visible = b
	end

	local function regFlag(win, name, obj, o, sec)
		if o and o.Name and sec and obj.row then
			win.index[#win.index + 1] = { name = o.Name, tab = sec.tab, row = obj.row, section = sec.titleLabel and sec.titleLabel.Text or "" }
		end
		if o and o.Name then
			obj.Name = o.Name
		end
		if name then
			obj.Flag = name
			if not win.flags[name] then
				win.flagOrder[#win.flagOrder + 1] = name
			end
			win.flags[name] = obj
		end
	end

	local function textBlock(row, o, rh)
		local name = C.label(row, o.Name or "", 12, "text", { Position = UDim2.fromOffset(2, o.Description and 4 or 0), Size = UDim2.new(1, -60, 0, o.Description and 18 or rh), TextTruncate = Enum.TextTruncate.AtEnd })
		local desc
		if o.Description then
			desc = C.label(row, o.Description, 11, "dim", { Position = UDim2.fromOffset(2, 22), Size = UDim2.new(1, -60, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd })
		end
		return name, desc
	end

	--- small spark burst (toggle on, etc.)
	local function burst(parent, cx, cy, n)
		if C.reduceMotion then
			return
		end
		for i = 1, n or 7 do
			local a = (i / (n or 7)) * math.pi * 2 + math.random() * 0.5
			local d = 12 + math.random() * 10
			local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = C.accentAt(i / (n or 7) + (C.phase or 0)), ZIndex = 8, Parent = parent })
			corner(f, 4)
			C.tween(f, { Position = UDim2.fromOffset(cx + math.cos(a) * d, cy + math.sin(a) * d), BackgroundTransparency = 1, Size = UDim2.fromOffset(1, 1) }, 0.42)
			task.delay(0.45, function()
				pcall(function()
					f:Destroy()
				end)
			end)
		end
	end

	---------------------------------------------------------------- Toggle
	function Section:AddToggle(o)
		local win = self.win
		local rh = rowH()
		local h = o.Description and (rh + 8) or rh
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		corner(row, 8)
		local btn = new("TextButton", { Size = UDim2.fromScale(1, 1), Parent = row })
		local name = textBlock(row, o, h)
		local pill = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromOffset(40, 22), Parent = row })
		corner(pill, 11)
		local pg = C.accentGrad(pill, 0)
		local knob = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(16, 16), Parent = pill })
		corner(knob, 8)
		local obj = { Value = false, Changed = Signal.new(), row = row, kind = "toggle" }
		local function paint()
			local t = C.theme
			pill.BackgroundColor3 = obj.Value and Color3.new(1, 1, 1) or t.surface3
			pg.Enabled = obj.Value
			knob.BackgroundColor3 = obj.Value and t.onAcc or t.muted
		end
		C.watch(row, paint)
		function obj:Set(v, silent)
			v = v and true or false
			if v == self.Value then
				return
			end
			self.Value = v
			paint()
			C.tween(knob, { Position = v and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, 0.14)
			if v and not silent then
				burst(pill, 29, 11, 7)
			end
			if not silent then
				self.Changed:Fire(v)
				if o.Callback then
					task.spawn(o.Callback, v)
				end
			end
		end
		function obj:Get()
			return self.Value
		end
		function obj:SetVisible(b)
			row.Visible = b
		end
		btn:SetAttribute("rvToggle", true)
		btn.MouseButton1Click:Connect(function()
			obj:Set(not obj.Value)
			if C.sfx then C.sfx(obj.Value and "on" or "off") end
		end)
		btn.MouseEnter:Connect(function()
			row.BackgroundColor3 = C.theme.text
			row.BackgroundTransparency = 0.95
		end)
		btn.MouseLeave:Connect(function()
			row.BackgroundTransparency = 1
		end)
		if o.Default then
			obj.Value = true
			knob.Position = UDim2.new(0, 21, 0.5, 0)
			paint()
			if o.Callback then
				task.spawn(o.Callback, true)
			end
		end
		regFlag(win, o.Flag, obj, o, self)
		return obj
	end

	---------------------------------------------------------------- Slider
	local function decimalsOf(step)
		local s = string.format("%.6f", step)
		s = string.gsub(s, "0+$", "")
		local d = string.match(s, "%.(%d*)$")
		return d and #d or 0
	end

	function Section:AddSlider(o)
		local win = self.win
		local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
		local dec = decimalsOf(step)
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		C.label(row, o.Name or "", 12, "text", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -80, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd })
		local boxF = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(74, 22), Parent = row })
		corner(boxF, 6)
		C.bind(boxF, "BackgroundColor3", "surface")
		C.hair(boxF)
		local box = new("TextBox", { Size = UDim2.fromScale(1, 1), Font = Enum.Font.RobotoMono, TextSize = 12, ClearTextOnFocus = true, Parent = boxF })
		C.bind(box, "TextColor3", "text")
		local hit = new("TextButton", { Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 24), Parent = row })
		local track = new("Frame", { Position = UDim2.new(0, 2, 0.5, -3), Size = UDim2.new(1, -4, 0, 6), Parent = hit })
		corner(track, 3)
		C.bind(track, "BackgroundColor3", "surface3")
		local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track })
		corner(fill, 3)
		C.accentGrad(fill, 0)
		local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = track })
		corner(knob, 8)
		local ks = new("UIStroke", { Thickness = 2, Parent = knob })
		C.watch(knob, function(t)
			ks.Color = t.surface
			knob.BackgroundColor3 = t.acc1
		end)
		local obj = { Value = min, Changed = Signal.new(), row = row, hit = hit, track = track, box = box }
		local function fmt(v)
			if o.Format then
				return o.Format(v)
			end
			if o.ZeroLabel and v == 0 then
				return o.ZeroLabel
			end
			return string.format("%." .. dec .. "f", v) .. (o.Suffix or "")
		end
		local function show()
			local f = clamp((obj.Value - min) / (max - min), 0, 1)
			fill.Size = UDim2.fromScale(f, 1)
			knob.Position = UDim2.new(f, 0, 0.5, 0)
			box.Text = fmt(obj.Value)
		end
		function obj:Set(v, silent)
			v = tonumber(v)
			if not v then
				show()
				return
			end
			v = clamp(C.round(v - min, step) + min, min, max)
			v = tonumber(string.format("%." .. dec .. "f", v))
			local changed = v ~= self.Value
			self.Value = v
			show()
			if changed and not silent then
				self.Changed:Fire(v)
				if o.Callback then
					task.spawn(o.Callback, v)
				end
			end
		end
		function obj:Get()
			return self.Value
		end
		function obj:SetVisible(b)
			row.Visible = b
		end
		local function fromX(x)
			local w = track.AbsoluteSize.X
			if w < 1 then
				return
			end
			obj:Set(min + clamp((x - track.AbsolutePosition.X) / w, 0, 1) * (max - min))
		end
		hit.InputBegan:Connect(function(i)
			if not isPress(i) then
				return
			end
			local page = self.tab.page
			page.ScrollingEnabled = false
			fromX(i.Position.X)
			C.tween(knob, { Size = UDim2.fromOffset(21, 21) }, 0.12)
			win:_beginDrag(i, function(x)
				fromX(x)
			end, function()
				page.ScrollingEnabled = true
				C.tween(knob, { Size = UDim2.fromOffset(16, 16) }, 0.12)
			end)
		end)
		box.FocusLost:Connect(function()
			local n = tonumber(string.match(box.Text, "-?%d+%.?%d*"))
			if o.ZeroLabel and string.lower(box.Text) == string.lower(o.ZeroLabel) then
				n = 0
			end
			if n then
				obj:Set(n)
			else
				show()
			end
		end)
		obj.Value = clamp(o.Default or min, min, max)
		show()
		if o.Default and o.Callback then
			task.spawn(o.Callback, obj.Value)
		end
		regFlag(win, o.Flag, obj, o, self)
		return obj
	end

	---------------------------------------------------------------- Button(s)
	local function makeButton(parent, o, size, order)
		local style = o.Style or "default"
		local b = new("TextButton", { Size = size, LayoutOrder = order, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ClipsDescendants = true, Parent = parent })
		corner(b, 9)
		b.InputBegan:Connect(function(i)
			if isPress(i) then
				C.ripple(b, i.Position.X, i.Position.Y)
			end
		end)
		local g
		if style == "primary" then
			C.bind(b, "BackgroundColor3", "acc1")
		else
			C.bind(b, "BackgroundColor3", "surface2")
			C.hair(b)
		end
		local content = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b })
		local l = list(content, 7, Enum.FillDirection.Horizontal)
		l.VerticalAlignment = Enum.VerticalAlignment.Center
		local key = style == "primary" and "onAcc" or "text"
		if o.Icon then
			local ic = C.icon(content, o.Icon, 14, key)
			ic.LayoutOrder = 1
		end
		local txt = C.label(content, o.Name or "", 12, key, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), LayoutOrder = 2, Font = Enum.Font.GothamSemibold })
		b.MouseEnter:Connect(function()
			if style ~= "primary" then
				b.BackgroundColor3 = C.theme.surface3
			end
		end)
		b.MouseLeave:Connect(function()
			if style ~= "primary" then
				b.BackgroundColor3 = C.theme.surface2
			end
		end)
		b.MouseButton1Click:Connect(function()
			if o.Callback then
				task.spawn(o.Callback)
			end
		end)
		return b, txt
	end

	function Section:AddButton(o)
		local b, txt = makeButton(self.body, o, UDim2.new(1, 0, 0, rowH()), self:_next())
		if o.Name then
			self.win.index[#self.win.index + 1] = { name = o.Name, tab = self.tab, row = b, section = self.titleLabel and self.titleLabel.Text or "" }
		end
		return { button = b, row = b, SetText = function(_, t)
			txt.Text = t
		end }
	end

	function Section:AddButtons(items)
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, rowH()), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		list(row, 8, Enum.FillDirection.Horizontal)
		local n = #items
		local out = {}
		for i, it in ipairs(items) do
			local b, txt = makeButton(row, it, UDim2.new(1 / n, -8 * (n - 1) / n, 1, 0), i)
			if it.Name then
				self.win.index[#self.win.index + 1] = { name = it.Name, tab = self.tab, row = b, section = self.titleLabel and self.titleLabel.Text or "" }
			end
			out[i] = { button = b, row = b, SetText = function(_, t)
				txt.Text = t
			end }
		end
		return out
	end

	---------------------------------------------------------------- Dropdown
	function Section:AddDropdown(o)
		local win = self.win
		local rh = rowH()
		local box = new("Frame", { Size = UDim2.new(1, 0, 0, rh), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		list(box, 4)
		local head = new("Frame", { Size = UDim2.new(1, 0, 0, rh), BackgroundTransparency = 1, LayoutOrder = 1, Parent = box })
		C.label(head, o.Name or "", 12, "text", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -150, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		local btn = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(140, rh - 6), BackgroundTransparency = 0, Parent = head })
		corner(btn, 8)
		C.bind(btn, "BackgroundColor3", "surface")
		C.hair(btn)
		local vl = C.label(btn, "", 12, "text", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -30, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		local chev = C.icon(btn, "chevron-down", 13, "muted", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0) })
		local panel = new("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 0), Visible = false, LayoutOrder = 2, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), Parent = box })
		corner(panel, 9)
		C.bind(panel, "BackgroundColor3", "surface")
		C.hair(panel)
		pad(panel, 4, 4, 4, 4)
		list(panel, 2)
		local obj = { Value = nil, Changed = Signal.new(), row = box, options = {}, buttons = {} }
		local function paintOpts()
			for _, b in ipairs(obj.buttons) do
				local sel = b.opt == obj.Value
				b.l.TextColor3 = sel and C.theme.text or C.theme.muted
				b.l.Font = sel and Enum.Font.GothamBold or Enum.Font.GothamMedium
				b.dot.Visible = sel
			end
		end
		C.watch(box, paintOpts)
		function obj:_close()
			panel.Visible = false
			chev.Rotation = 0
			if win._openDD == self then
				win._openDD = nil
			end
		end
		function obj:SetOptions(opts)
			for _, b in ipairs(self.buttons) do
				b.btn:Destroy()
			end
			self.buttons, self.options = {}, opts
			for i, opt in ipairs(opts) do
				local ob = new("TextButton", { Size = UDim2.new(1, 0, 0, rh - 6), LayoutOrder = i, Parent = panel })
				corner(ob, 6)
				local l = C.label(ob, tostring(opt), 12, "muted", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -30, 1, 0) })
				local dot = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(6, 6), Visible = false, Parent = ob })
				corner(dot, 3)
				C.bind(dot, "BackgroundColor3", "acc1")
				ob.MouseEnter:Connect(function()
					ob.BackgroundColor3 = C.theme.text
					ob.BackgroundTransparency = 0.92
				end)
				ob.MouseLeave:Connect(function()
					ob.BackgroundTransparency = 1
				end)
				ob.MouseButton1Click:Connect(function()
					obj:Set(opt)
					obj:_close()
				end)
				self.buttons[i] = { btn = ob, l = l, dot = dot, opt = opt }
			end
			local function tall(n) return n > 0 and n * (rh - 6) + (n - 1) * 2 + 8 or 0 end
			panel.Size = UDim2.new(1, 0, 0, tall(math.min(#opts, 5)))
			panel.CanvasSize = UDim2.fromOffset(0, tall(#opts))
			panel.CanvasPosition = Vector2.new(0, 0)
			paintOpts()
		end
		function obj:Set(v, silent)
			local found = false
			for _, op in ipairs(self.options) do
				if op == v then
					found = true
				end
			end
			if not found then
				return
			end
			local changed = v ~= self.Value
			self.Value = v
			vl.Text = tostring(v)
			paintOpts()
			if changed and not silent then
				self.Changed:Fire(v)
				if o.Callback then
					task.spawn(o.Callback, v)
				end
			end
		end
		function obj:Get()
			return self.Value
		end
		function obj:SetVisible(b)
			box.Visible = b
		end
		btn.MouseButton1Click:Connect(function()
			if panel.Visible then
				obj:_close()
			else
				if win._openDD then
					win._openDD:_close()
				end
				panel.Visible = true
				chev.Rotation = 180
				win._openDD = obj
			end
		end)
		obj:SetOptions(o.Options or {})
		if o.Default ~= nil then
			obj:Set(o.Default, true)
			if o.Callback then
				task.spawn(o.Callback, obj.Value)
			end
		elseif obj.options[1] ~= nil then
			obj:Set(obj.options[1], true)
		end
		regFlag(win, o.Flag, obj, o, self)
		return obj
	end

	---------------------------------------------------------------- Keybind
	function Section:AddKeybind(o)
		local win = self.win
		local rh = rowH()
		local h = o.Description and (rh + 8) or rh
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		textBlock(row, o, h)
		local btn = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(96, rh - 8), BackgroundTransparency = 0, Parent = row })
		corner(btn, 8)
		C.bind(btn, "BackgroundColor3", "surface")
		C.hair(btn)
		local kl = C.label(btn, "", 12, "text", { Size = UDim2.fromScale(1, 1), TextXAlignment = H_CENTER, Font = Enum.Font.RobotoMono })
		local obj = { Value = nil, Down = false, Pressed = Signal.new(), Released = Signal.new(), Changed = Signal.new(), row = row }
		function obj:Set(v, silent)
			v = stringToEnum(v) or (typeof(v) == "EnumItem" and v or nil)
			self.Value = v
			kl.Text = keyName(v)
			if not silent then
				self.Changed:Fire(v)
				if o.Callback then
					task.spawn(o.Callback, v)
				end
			end
		end
		function obj:Get()
			return enumToString(self.Value)
		end
		function obj:IsDown()
			return self.Down
		end
		function obj:_endListen()
			if win._listen == self then
				win._listen = nil
			end
			kl.Text = keyName(self.Value)
			C.bind(kl, "TextColor3", "text")
		end
		function obj:SetVisible(b)
			row.Visible = b
		end
		btn.MouseButton1Click:Connect(function()
			if win._listen == obj then
				obj:_endListen()
				return
			end
			if win._listen then
				win._listen:_endListen()
			end
			-- delay so the click that opened capture is not captured itself
			task.delay(0.05, function()
				if win._listen == nil then
					win._listen = obj
					kl.Text = "press a key..."
					C.bind(kl, "TextColor3", "warn")
				end
			end)
		end)
		obj:Set(o.Default, true)
		if not o.NoBind then
			win.binds[#win.binds + 1] = obj
		end
		regFlag(win, o.Flag, obj, o, self)
		return obj
	end

	---------------------------------------------------------------- Input
	function Section:AddInput(o)
		local win = self.win
		local rh = rowH()
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, rh), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		C.label(row, o.Name or "", 12, "text", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.4, 0, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		local boxF = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.58, 0, 0, rh - 6), Parent = row })
		corner(boxF, 8)
		C.bind(boxF, "BackgroundColor3", "surface")
		C.hair(boxF)
		local tb = new("TextBox", {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 1, 0),
			PlaceholderText = "",
			ClearTextOnFocus = false,
			TextXAlignment = H_LEFT,
			TextSize = 12,
			Text = o.Default and tostring(o.Default) or "",
			Parent = boxF,
		})
		C.bind(tb, "TextColor3", "text")
		C.bind(tb, "PlaceholderColor3", "dim")
		C.trBind(tb, "PlaceholderText", o.Placeholder or "")
		local obj = { Value = tb.Text, Changed = Signal.new(), row = row }
		function obj:Set(v, silent)
			tb.Text = tostring(v or "")
			self.Value = tb.Text
			if not silent then
				self.Changed:Fire(self.Value)
			end
		end
		function obj:Get()
			return self.Value
		end
		tb.FocusLost:Connect(function(enter)
			if o.Numeric then
				local n = tonumber(tb.Text)
				if n then
					tb.Text = tostring(n)
				else
					tb.Text = obj.Value
				end
			end
			obj.Value = tb.Text
			obj.Changed:Fire(obj.Value, enter)
			if o.Callback then
				task.spawn(o.Callback, obj.Value, enter)
			end
		end)
		regFlag(win, o.Flag, obj, o, self)
		return obj
	end

	---------------------------------------------------------------- Label / Stat / Bar / Custom / Divider
	function Section:AddLabel(text, colorKey)
		local l = C.label(self.body, text, 12, colorKey or "muted", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = self:_next(),
		})
		return { label = l, Set = function(_, t)
			if l.Text ~= t then
				l.Text = t
			end
		end, SetVisible = function(_, b)
			l.Visible = b
		end }
	end

	function Section:AddStat(o)
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		C.label(row, o.Name or "", 12, "muted", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.45, 0, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		local v = C.label(row, o.Value or "-", 12, "text", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.55, 0, 1, 0), TextXAlignment = H_RIGHT, Font = o.Mono == false and Enum.Font.GothamMedium or Enum.Font.RobotoMono, TextTruncate = Enum.TextTruncate.AtEnd })
		local last, lastKey
		return {
			row = row,
			label = v,
			Set = function(_, text, key)
				if text ~= last then
					last = text
					v.Text = text
				end
				if key ~= lastKey then
					lastKey = key
					C.bind(v, "TextColor3", key or "text")
				end
			end,
			SetVisible = function(_, b)
				row.Visible = b
			end,
			Copy = o.Copy,
		}
	end

	function Section:AddBar(o)
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		C.label(row, o.Name or "", 12, "muted", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.5, 0, 0, 18) })
		local v = C.label(row, "", 12, "text", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.5, 0, 0, 18), TextXAlignment = H_RIGHT, Font = Enum.Font.RobotoMono })
		local track = new("Frame", { Position = UDim2.fromOffset(2, 22), Size = UDim2.new(1, -4, 0, 6), Parent = row })
		corner(track, 3)
		C.bind(track, "BackgroundColor3", "surface3")
		local fill = new("Frame", { Size = UDim2.fromScale(0, 1), Parent = track })
		corner(fill, 3)
		local lastKey
		return {
			row = row,
			Set = function(_, frac, text, key)
				fill.Size = UDim2.fromScale(clamp(frac, 0, 1), 1)
				v.Text = text or ""
				if key ~= lastKey then
					lastKey = key
					C.bind(fill, "BackgroundColor3", key or "acc1")
				end
			end,
		}
	end

	function Section:AddCustom(h)
		local f = new("Frame", { Size = UDim2.new(1, 0, 0, h or 40), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		return f
	end

	function Section:AddDivider()
		local d = new("Frame", { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = self:_next(), Parent = self.body })
		C.watch(d, function(t)
			d.BackgroundColor3 = t.line
			d.BackgroundTransparency = t.lineT
		end)
	end

	---------------------------------------------------------------- Metric tiles
	--- items: {{Name, Icon, Key}}, o.Cols (wide), o.NarrowCols
	function Section:AddMetrics(items, o)
		o = o or {}
		local win = self.win
		local grid = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
		local tiles = {}
		local G = {}
		function G:relayout()
			local L = win.layout
			local cols = (L and L.narrow) and (o.NarrowCols or 2) or (o.Cols or #items)
			cols = math.min(cols, #items)
			for _, t in ipairs(tiles) do
				if t.frame.Parent then
					t.frame.Size = UDim2.new(1 / cols, -8 * (cols - 1) / cols, 0, 78)
				end
			end
		end
		for i, it in ipairs(items) do
			local f = new("Frame", { Size = UDim2.new(0.25, -6, 0, 78), LayoutOrder = i, Parent = grid })
			corner(f, 10)
			C.bind(f, "BackgroundColor3", "surface")
			C.hair(f)
			local ic = C.icon(f, it.Icon or "dot", 12, "dim", { Position = UDim2.fromOffset(10, 9) })
			C.label(f, it.Name or "", 11, "muted", { Position = UDim2.fromOffset(28, 6), Size = UDim2.new(1, -34, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd })
			local val = C.label(f, "--", 21, "text", { Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -16, 0, 28), Font = Enum.Font.RobotoMono, TextTruncate = Enum.TextTruncate.AtEnd })
			local spark = new("Frame", { Position = UDim2.new(0, 10, 1, -20), Size = UDim2.new(1, -20, 0, 14), BackgroundTransparency = 1, Parent = f })
			local bars = {}
			local nb = 24
			for b = 1, nb do
				local bar = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((b - 1) / nb, 0, 1, 0), Size = UDim2.new(1 / nb, -1, 0, 1), BackgroundTransparency = 0.55, Parent = spark })
				C.bind(bar, "BackgroundColor3", "muted")
				bars[b] = bar
			end
			local m = { frame = f, data = {} }
			local last, lastKey
			function m:Set(text, key)
				if text ~= last then
					last = text
					val.Text = text
				end
				if key ~= lastKey then
					lastKey = key
					C.bind(val, "TextColor3", key or "text")
				end
			end
			function m:Push(v)
				local d = self.data
				d[#d + 1] = v
				if #d > nb then
					table.remove(d, 1)
				end
				local mx = 0
				for _, x in ipairs(d) do
					if x > mx then
						mx = x
					end
				end
				mx = math.max(mx, 1e-6)
				for b = 1, nb do
					local x = d[#d - nb + b]
					if x then
						bars[b].Size = UDim2.new(1 / nb, -1, clamp(x / mx, 0.06, 1), 0)
						bars[b].Visible = true
					else
						bars[b].Visible = false
					end
				end
			end
			tiles[i] = m
		end
		win.grids[#win.grids + 1] = G
		G:relayout()
		return tiles
	end

	---------------------------------------------------------------- Chart / Table in a section
	function Section:AddChart(o)
		o = o or {}
		local win = self.win
		o.Scale = function()
			return win.uiscale.Scale
		end
		local holder = new("Frame", { Size = UDim2.new(1, 0, 0, o.Height or 140), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		local ch = C.Chart(holder, o)
		ch.root.Size = UDim2.fromScale(1, 1)
		ch.holder = holder
		return ch
	end

	function Section:AddTable(o)
		local t = C.Table(self.body, o)
		t.root.LayoutOrder = self:_next()
		return t
	end

	---------------------------------------------------------------- Segmented control
	function Section:AddSegmented(o)
		local win = self.win
		local rh = rowH()
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, rh), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		C.label(row, o.Name or "", 12, "text", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -170, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		local opts = o.Options or {}
		local n = math.max(1, #opts)
		local track = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(math.min(168, 52 * n + 8), rh - 6), Parent = row })
		corner(track, 9)
		C.bind(track, "BackgroundColor3", "surface")
		C.hair(track)
		local inner = new("Frame", { Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), BackgroundTransparency = 1, Parent = track })
		local ind = new("Frame", { Size = UDim2.new(1 / n, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), Parent = inner })
		corner(ind, 7)
		C.accentGrad(ind, 20)
		local obj = { Value = nil, Changed = Signal.new(), row = row, options = opts, buttons = {} }
		local function paint()
			for i, b in ipairs(obj.buttons) do
				local sel = b.opt == obj.Value
				b.l.TextColor3 = sel and C.theme.onAcc or C.theme.muted
				b.l.Font = sel and Enum.Font.GothamBold or Enum.Font.GothamMedium
				if sel then
					C.tween(ind, { Position = UDim2.new((i - 1) / n, 0, 0, 0) }, 0.18, Enum.EasingStyle.Quad)
				end
			end
		end
		for i, opt in ipairs(opts) do
			local b = new("TextButton", { Size = UDim2.new(1 / n, 0, 1, 0), Position = UDim2.new((i - 1) / n, 0, 0, 0), ZIndex = 3, Parent = inner })
			local l = C.label(b, tostring(opt), 11, "muted", { Size = UDim2.fromScale(1, 1), TextXAlignment = H_CENTER, ZIndex = 3, TextTruncate = Enum.TextTruncate.AtEnd })
			obj.buttons[i] = { l = l, opt = opt }
			b.MouseButton1Click:Connect(function()
				obj:Set(opt)
			end)
		end
		C.watch(row, paint)
		function obj:Set(v, silent)
			local found = false
			for _, op in ipairs(self.options) do
				if op == v then
					found = true
				end
			end
			if not found then
				return
			end
			local changed = v ~= self.Value
			self.Value = v
			paint()
			if changed and not silent then
				self.Changed:Fire(v)
				if o.Callback then
					task.spawn(o.Callback, v)
				end
			end
		end
		function obj:Get()
			return self.Value
		end
		function obj:SetVisible(b)
			row.Visible = b
		end
		local d = o.Default
		if d == nil then
			d = opts[1]
		end
		obj:Set(d, true)
		if o.Default ~= nil and o.Callback then
			task.spawn(o.Callback, obj.Value)
		end
		regFlag(win, o.Flag, obj, o, self)
		return obj
	end

	---------------------------------------------------------------- colour picker (SV square + hue bar + hex + swatches)
	local HUE_STOPS = {}
	for i = 0, 6 do
		HUE_STOPS[#HUE_STOPS + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 == 1 and 0.9999 or i / 6, 1, 1))
	end
	local SWATCHES = {
		Color3.fromRGB(255, 84, 96), Color3.fromRGB(255, 150, 70), Color3.fromRGB(255, 208, 88), Color3.fromRGB(92, 230, 138),
		Color3.fromRGB(80, 220, 210), Color3.fromRGB(92, 168, 255), Color3.fromRGB(130, 110, 255), Color3.fromRGB(190, 110, 255),
		Color3.fromRGB(255, 120, 200), Color3.fromRGB(245, 245, 247), Color3.fromRGB(150, 150, 158), Color3.fromRGB(24, 24, 28),
	}

	--- returns obj { frame, Set(color, silent), Get() -> Color3 }
	function C.PickerPanel(parent, win, onChange, page)
		local obj = { h = 0, s = 0, v = 1 }
		local f = new("Frame", { Size = UDim2.new(1, 0, 0, 200), BackgroundTransparency = 1, Parent = parent })
		obj.frame = f
		local sv = new("TextButton", { Size = UDim2.new(1, 0, 0, 112), BackgroundColor3 = Color3.new(1, 0, 0), BackgroundTransparency = 0, AutoButtonColor = false, ClipsDescendants = true, Parent = f })
		corner(sv, 8)
		local wl = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv })
		new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = wl })
		local bl = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = bl })
		local cur = new("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 5, Parent = sv })
		corner(cur, 7)
		new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Parent = cur })
		new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Transparency = 0.6, Parent = cur })
		local hue = new("TextButton", { Position = UDim2.fromOffset(0, 120), Size = UDim2.new(1, 0, 0, 14), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, AutoButtonColor = false, Parent = f })
		corner(hue, 7)
		new("UIGradient", { Color = ColorSequence.new(HUE_STOPS), Parent = hue })
		local hk = new("Frame", { Size = UDim2.fromOffset(8, 20), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 5, Parent = hue })
		corner(hk, 4)
		new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Transparency = 0.5, Parent = hk })
		-- hex + preview
		local hexRow = new("Frame", { Position = UDim2.fromOffset(0, 142), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = f })
		local prev = new("Frame", { Size = UDim2.fromOffset(26, 26), Parent = hexRow })
		corner(prev, 7)
		C.hair(prev)
		local hb = new("Frame", { Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -34, 1, 0), Parent = hexRow })
		corner(hb, 7)
		C.bind(hb, "BackgroundColor3", "surface")
		C.hair(hb)
		local tb = new("TextBox", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), ClearTextOnFocus = false, TextXAlignment = H_LEFT, TextSize = 12, Text = "#FFFFFF", PlaceholderText = "#RRGGBB", Font = Enum.Font.RobotoMono, Parent = hb })
		C.bind(tb, "TextColor3", "text")
		C.bind(tb, "PlaceholderColor3", "dim")
		-- quick swatches
		local sw = new("Frame", { Position = UDim2.fromOffset(0, 174), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Parent = f })
		local ul = new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = sw })
		local function color()
			return Color3.fromHSV(obj.h, obj.s, obj.v)
		end
		local function refresh(skipText)
			sv.BackgroundColor3 = Color3.fromHSV(obj.h, 1, 1)
			cur.Position = UDim2.fromScale(obj.s, 1 - obj.v)
			hk.Position = UDim2.new(obj.h, 0, 0.5, 0)
			prev.BackgroundColor3 = color()
			if not skipText then
				tb.Text = C.toHex(color())
			end
		end
		local function fire(silent)
			refresh(false)
			if not silent and onChange then
				onChange(color())
			end
		end
		function obj:Set(c, silent)
			local h, s2, v2 = c:ToHSV()
			if s2 > 0.001 and v2 > 0.001 then
				self.h = math.min(h, 0.9999)
			end
			self.s, self.v = s2, v2
			fire(silent)
		end
		function obj:Get()
			return color()
		end
		local function lock(b)
			if page then
				page.ScrollingEnabled = not b
			end
		end
		local function relX(x, gui)
			local w = gui.AbsoluteSize.X
			if w <= 0 then
				w = 1
			end
			return clamp((x - gui.AbsolutePosition.X) / w, 0, 1)
		end
		local function relY(y, gui)
			local h = gui.AbsoluteSize.Y
			if h <= 0 then
				h = 1
			end
			return clamp((y - gui.AbsolutePosition.Y) / h, 0, 1)
		end
		sv.InputBegan:Connect(function(i)
			if not isPress(i) then
				return
			end
			lock(true)
			local function upd(x, y)
				obj.s, obj.v = relX(x, sv), 1 - relY(y, sv)
				fire(false)
			end
			upd(i.Position.X, i.Position.Y)
			win:_beginDrag(i, upd, function()
				lock(false)
			end)
		end)
		hue.InputBegan:Connect(function(i)
			if not isPress(i) then
				return
			end
			lock(true)
			local function upd(x)
				obj.h = math.min(relX(x, hue), 0.9999)
				fire(false)
			end
			upd(i.Position.X)
			win:_beginDrag(i, upd, function()
				lock(false)
			end)
		end)
		tb.FocusLost:Connect(function()
			local c = C.fromHex(tb.Text)
			if c then
				obj:Set(c, false)
			else
				tb.Text = C.toHex(color())
			end
		end)
		for i, c in ipairs(SWATCHES) do
			local b = new("TextButton", { Size = UDim2.fromOffset(22, 22), BackgroundColor3 = c, BackgroundTransparency = 0, LayoutOrder = i, Parent = sw })
			corner(b, 6)
			C.hair(b)
			b.MouseButton1Click:Connect(function()
				obj:Set(c, false)
			end)
		end
		refresh(false)
		return obj
	end

	function Section:AddColorPicker(o)
		local win = self.win
		local rh = rowH()
		local box = new("Frame", { Size = UDim2.new(1, 0, 0, rh), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		list(box, 4)
		local head = new("TextButton", { Size = UDim2.new(1, 0, 0, rh), LayoutOrder = 1, Parent = box })
		corner(head, 8)
		C.label(head, o.Name or "", 12, "text", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -120, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		local chip = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromOffset(34, 20), BackgroundColor3 = o.Default or Color3.new(1, 1, 1), Parent = head })
		corner(chip, 6)
		C.hair(chip)
		local hexL = C.label(head, "", 11, "dim", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -42, 0.5, 0), Size = UDim2.fromOffset(64, 16), TextXAlignment = H_RIGHT, Font = Enum.Font.RobotoMono })
		local panel = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 2, Parent = box })
		corner(panel, 9)
		C.bind(panel, "BackgroundColor3", "surface")
		C.hair(panel)
		pad(panel, 8, 8, 8, 8)
		local obj = { Value = o.Default or Color3.new(1, 1, 1), Changed = Signal.new(), row = box }
		local function show()
			chip.BackgroundColor3 = obj.Value
			hexL.Text = C.toHex(obj.Value)
		end
		local picker = C.PickerPanel(panel, win, function(c)
			obj.Value = c
			show()
			obj.Changed:Fire(c)
			if o.Callback then
				task.spawn(o.Callback, c)
			end
		end, self.tab.page)
		function obj:_close()
			panel.Visible = false
			if win._openDD == self then
				win._openDD = nil
			end
		end
		function obj:Set(v, silent)
			if type(v) == "string" then
				v = C.fromHex(v)
			end
			if typeof(v) ~= "Color3" then
				return
			end
			self.Value = v
			picker:Set(v, true)
			show()
			if not silent then
				self.Changed:Fire(v)
				if o.Callback then
					task.spawn(o.Callback, v)
				end
			end
		end
		function obj:Get()
			return C.toHex(self.Value)
		end
		function obj:GetColor()
			return self.Value
		end
		function obj:SetVisible(b)
			box.Visible = b
		end
		head.MouseButton1Click:Connect(function()
			if panel.Visible then
				obj:_close()
			else
				if win._openDD then
					win._openDD:_close()
				end
				panel.Visible = true
				win._openDD = obj
			end
		end)
		obj:Set(obj.Value, true)
		if o.Callback and o.Default then
			task.spawn(o.Callback, obj.Value)
		end
		regFlag(win, o.Flag, obj, o, self)
		return obj
	end

	---------------------------------------------------------------- gradient editor (1-5 stops, presets, rainbow, live animated preview)
	function Section:AddGradientEditor(o)
		local win = self.win
		o = o or {}
		local rh = rowH()
		local box = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		list(box, 6)
		local obj = { Value = {}, follow = true, Changed = Signal.new(), row = box, sel = 1 }
		-- preview bar
		local prev = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = 1, Parent = box })
		corner(prev, 8)
		C.hair(prev)
		local pg
		if o.Live then
			pg = C.accentGrad(prev, 0)
		else
			pg = new("UIGradient", { Parent = prev })
		end
		-- stops row
		local srow = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 2, Parent = box })
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Parent = srow })
		-- picker for the selected stop
		local ppanel = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Parent = box })
		corner(ppanel, 9)
		C.bind(ppanel, "BackgroundColor3", "surface")
		C.hair(ppanel)
		pad(ppanel, 8, 8, 8, 8)
		local picker
		-- preset chips
		local chips = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 4, Parent = box })
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = chips })

		local stopBtns = {}
		local function working()
			if #obj.Value > 0 then
				return obj.Value
			end
			return C.accentStops()
		end
		local function emit(silent)
			if obj.follow then
				C.setAccent(nil)
			else
				C.setAccent(obj.Value)
			end
			if not o.Live then
				pg.Color = C.accentSeq(0, false)
			end
			if not silent then
				obj.Changed:Fire(obj:Get())
				if o.Callback then
					task.spawn(o.Callback, obj:Get(), obj.follow and nil or obj.Value)
				end
			end
		end
		local rebuild
		local function selectStop(i)
			obj.sel = clamp(i, 1, math.max(1, #working()))
			local c = working()[obj.sel]
			if c and picker then
				picker:Set(c, true)
			end
			for k, b in ipairs(stopBtns) do
				b.stroke.Transparency = (k == obj.sel) and 0 or 0.7
				b.stroke.Thickness = (k == obj.sel) and 2 or 1
			end
		end
		function rebuild()
			for _, b in ipairs(stopBtns) do
				b.btn:Destroy()
			end
			stopBtns = {}
			for _, ch in ipairs(srow:GetChildren()) do
				if ch.Name == "AddStop" or ch.Name == "DelStop" then
					ch:Destroy()
				end
			end
			local ws = working()
			for i, c in ipairs(ws) do
				local b = new("TextButton", { Size = UDim2.fromOffset(30, 30), BackgroundColor3 = c, BackgroundTransparency = 0, LayoutOrder = i, Parent = srow })
				corner(b, 8)
				local st = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b })
				b.MouseButton1Click:Connect(function()
					selectStop(i)
				end)
				stopBtns[i] = { btn = b, stroke = st }
			end
			local function mk(name, icon, order, fn)
				local b = new("TextButton", { Name = name, Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 0, LayoutOrder = order, Parent = srow })
				corner(b, 8)
				C.bind(b, "BackgroundColor3", "surface3")
				C.icon(b, icon, 14, "text", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
				b.MouseButton1Click:Connect(fn)
			end
			if #ws < 5 then
				mk("AddStop", "plus", 90, function()
					obj:AddStop()
				end)
			end
			if #ws > 1 then
				mk("DelStop", "minus", 91, function()
					obj:RemoveStop(obj.sel)
				end)
			end
			pg.Color = (o.Live and pg.Color) or C.accentSeq(0, false)
			selectStop(obj.sel)
		end
		picker = C.PickerPanel(ppanel, win, function(c)
			if obj.follow then
				obj.Value = table.clone(C.accentStops())
				obj.follow = false
			end
			obj.Value[obj.sel] = c
			if stopBtns[obj.sel] then
				stopBtns[obj.sel].btn.BackgroundColor3 = c
			end
			emit(false)
		end, self.tab.page)

		function obj:SetStops(list2, silent)
			if list2 == nil or #list2 == 0 then
				self.follow = true
				self.Value = {}
			else
				self.follow = false
				local v = {}
				for i = 1, math.min(5, #list2) do
					v[i] = list2[i]
				end
				self.Value = v
			end
			self.sel = 1
			emit(silent)
			rebuild()
		end
		function obj:AddStop()
			local ws = working()
			if #ws >= 5 then
				return false
			end
			local v = table.clone(ws)
			local last = v[#v]
			local h, s2, vv = last:ToHSV()
			v[#v + 1] = Color3.fromHSV((h + 0.12) % 1, math.max(s2, 0.5), math.max(vv, 0.85))
			self.sel = #v
			self.follow = false
			self.Value = v
			emit(false)
			rebuild()
			return true
		end
		function obj:RemoveStop(i)
			local ws = working()
			if #ws <= 1 then
				return false
			end
			local v = table.clone(ws)
			table.remove(v, i or #v)
			self.follow = false
			self.Value = v
			self.sel = math.min(self.sel, #v)
			emit(false)
			rebuild()
			return true
		end
		function obj:Count()
			return #working()
		end
		function obj:Get()
			if self.follow or #self.Value == 0 then
				return ""
			end
			return C.stopsToString(self.Value)
		end
		function obj:Set(v, silent)
			if v == nil or v == "" then
				self:SetStops(nil, silent)
			elseif type(v) == "string" then
				self:SetStops(C.stringToStops(v), silent)
			elseif type(v) == "table" then
				self:SetStops(v, silent)
			end
		end
		function obj:SetVisible(b)
			box.Visible = b
		end
		-- presets
		for i, pr in ipairs(C.Palettes) do
			local name, stops = pr[1], pr[2]
			local b = new("TextButton", { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, LayoutOrder = i, ClipsDescendants = true, Parent = chips })
			corner(b, 12)
			local g
			if stops then
				g = new("UIGradient", { Color = (function()
					local ks = {}
					for k, c in ipairs(stops) do
						ks[k] = ColorSequenceKeypoint.new(#stops == 1 and (k - 1) or (k - 1) / (#stops - 1), c)
					end
					if #ks == 1 then
						ks[2] = ColorSequenceKeypoint.new(1, stops[1])
					end
					return ColorSequence.new(ks)
				end)(), Parent = b })
			else
				C.accentGrad(b, 0)
			end
			local l = new("TextLabel", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = name, TextSize = 11, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), Parent = b })
			new("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11), Parent = l })
			new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Transparency = 0.55, Parent = l })
			b.MouseButton1Click:Connect(function()
				obj:SetStops(stops and table.clone(stops) or nil, false)
			end)
		end
		obj:SetStops(o.Default, true)
		regFlag(win, o.Flag, obj, o, self)
		return obj
	end

	---------------------------------------------------------------- language picker (flags)
	function Section:AddLanguage(o)
		o = o or {}
		local win = self.win
		local rh = rowH()
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, rh + 8), BackgroundTransparency = 1, LayoutOrder = self:_next(), Parent = self.body })
		C.label(row, o.Name or "Language", 12, "text", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.3, 0, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		local holder = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.7, 0, 0, rh + 2), BackgroundTransparency = 1, Parent = row })
		local ll = list(holder, 6, Enum.FillDirection.Horizontal)
		ll.HorizontalAlignment = Enum.HorizontalAlignment.Right
		local obj = { Value = C.Lang.code, Changed = Signal.new(), row = row, buttons = {} }
		local function paint()
			for code, b in pairs(obj.buttons) do
				local sel = code == obj.Value
				b.stroke.Enabled = sel
				b.label.Font = sel and Enum.Font.GothamBold or Enum.Font.GothamMedium
				b.btn.BackgroundTransparency = sel and 0.1 or 0.55
			end
		end
		for i, e in ipairs(C.Lang.list) do
			local code, name = e[1], e[2]
			local b = new("TextButton", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0.55, Text = "", LayoutOrder = i, Parent = holder })
			corner(b, 10)
			C.bind(b, "BackgroundColor3", "surface3")
			local st = new("UIStroke", { Thickness = 1.4, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = false, Parent = b })
			C.accentGrad(st, 0)
			local inner = new("Frame", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b })
			pad(inner, 10, 0, 12, 0)
			local il = list(inner, 8, Enum.FillDirection.Horizontal)
			il.VerticalAlignment = Enum.VerticalAlignment.Center
			local fl = C.flag(inner, code, 24, 16)
			fl.LayoutOrder = 1
			local lb = C.label(inner, name, 12, "text", { Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, NoTr = true })
			obj.buttons[code] = { btn = b, stroke = st, label = lb }
			b.MouseButton1Click:Connect(function()
				obj:Set(code)
			end)
		end
		function obj:Set(code, silent)
			if not C.hasLanguage(code) then
				return
			end
			self.Value = code
			C.setLanguage(code)
			paint()
			if not silent then
				self.Changed:Fire(code)
				if o.Callback then
					task.spawn(o.Callback, code)
				end
			end
		end
		function obj:Get()
			return self.Value
		end
		paint()
		regFlag(win, o.Flag, obj, nil, self)
		return obj
	end

	---------------------------------------------------------------- Lua syntax highlighting (RichText)
	local KW = {}
	for _, k in ipairs({ "and", "break", "do", "else", "elseif", "end", "false", "for", "function", "if", "in", "local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while", "continue" }) do
		KW[k] = true
	end
	local BUILTIN = {}
	for _, k in ipairs({ "print", "warn", "error", "pcall", "xpcall", "loadstring", "require", "game", "workspace", "script", "task", "wait", "spawn", "delay", "Instance", "Vector3", "Vector2", "CFrame", "Color3", "UDim2", "UDim", "Enum", "math", "string", "table", "os", "tick", "typeof", "type", "pairs", "ipairs", "next", "select", "tostring", "tonumber", "setmetatable", "getmetatable", "rawget", "rawset", "unpack", "coroutine", "shared", "_G", "getgenv", "getrenv", "getfenv", "setfenv", "Random", "TweenInfo", "RaycastParams", "Ray", "Rect", "NumberSequence", "ColorSequence", "BrickColor", "debug", "utf8", "bit32", "buffer", "assert", "newproxy", "hookfunction", "hookmetamethod", "getrawmetatable", "setclipboard", "writefile", "readfile", "isfile", "request", "http_request" }) do
		BUILTIN[k] = true
	end
	C.CodePalettes = {
		dark = { kw = "#C678DD", str = "#98C379", num = "#D19A66", com = "#6B7686", fn = "#61AFEF", op = "#56B6C2", builtin = "#E5C07B", id = "#E4E6EB" },
		light = { kw = "#A626A4", str = "#50A14F", num = "#B76B01", com = "#9AA0AA", fn = "#4078F2", op = "#0184BC", builtin = "#C18401", id = "#23272E" },
	}
	local function esc(t)
		t = string.gsub(t, "&", "&amp;")
		t = string.gsub(t, "<", "&lt;")
		t = string.gsub(t, ">", "&gt;")
		return t
	end
	C.escapeRich = esc

	--- returns a RichText string with colours; very long sources come back uncoloured
	function C.Highlight(src, pal)
		pal = pal or (C.theme.isLight and C.CodePalettes.light or C.CodePalettes.dark)
		local len = #src
		if len > 40000 then
			return esc(src)
		end
		local out, n, buf = {}, 0, {}
		local function flush()
			if #buf > 0 then
				n = n + 1
				out[n] = esc(table.concat(buf))
				buf = {}
			end
		end
		local function emit(txt, col)
			flush()
			n = n + 1
			out[n] = '<font color="' .. col .. '">' .. esc(txt) .. "</font>"
		end
		local i = 1
		while i <= len do
			local c = string.sub(src, i, i)
			if c == "-" and string.sub(src, i, i + 1) == "--" then
				local eq = string.match(src, "^%-%-%[(=*)%[", i)
				local j
				if eq then
					local _, b = string.find(src, "]" .. eq .. "]", i, true)
					j = b or len
				else
					j = (string.find(src, "\n", i, true) or (len + 1)) - 1
				end
				emit(string.sub(src, i, j), pal.com)
				i = j + 1
			elseif c == '"' or c == "'" then
				local j = i + 1
				while j <= len do
					local d = string.sub(src, j, j)
					if d == "\\" then
						j = j + 2
					elseif d == c then
						break
					elseif d == "\n" then
						j = j - 1
						break
					else
						j = j + 1
					end
				end
				j = math.min(j, len)
				emit(string.sub(src, i, j), pal.str)
				i = j + 1
			elseif c == "[" and string.match(src, "^%[=*%[", i) then
				local eq = string.match(src, "^%[(=*)%[", i)
				local _, b = string.find(src, "]" .. eq .. "]", i, true)
				local j = b or len
				emit(string.sub(src, i, j), pal.str)
				i = j + 1
			elseif string.match(c, "%d") or (c == "." and string.match(string.sub(src, i + 1, i + 1), "%d")) then
				local _, e2 = string.find(src, "^0[xX][%x_]+", i)
				if not e2 then
					_, e2 = string.find(src, "^[%d_]*%.?[%d_]*[eE][%+%-]?%d+", i)
				end
				if not e2 then
					_, e2 = string.find(src, "^[%d_]*%.?[%d_]*", i)
				end
				e2 = math.max(e2 or i, i)
				emit(string.sub(src, i, e2), pal.num)
				i = e2 + 1
			elseif string.match(c, "[%a_]") then
				local _, e2 = string.find(src, "^[%w_]+", i)
				local w = string.sub(src, i, e2)
				if KW[w] then
					emit(w, pal.kw)
				elseif BUILTIN[w] then
					emit(w, pal.builtin)
				elseif string.match(src, "^%s*%(", e2 + 1) then
					emit(w, pal.fn)
				else
					buf[#buf + 1] = w
				end
				i = e2 + 1
			elseif string.find("+-*/%^#=<>~", c, 1, true) then
				emit(c, pal.op)
				i = i + 1
			else
				buf[#buf + 1] = c
				i = i + 1
			end
		end
		flush()
		return table.concat(out)
	end

	---------------------------------------------------------------- code editor (transparent TextBox over a RichText label)
	function Section:AddCodeEditor(o)
		o = o or {}
		local win = self.win
		local h = o.Height or 260
		local FONT, SIZE = Enum.Font.RobotoMono, o.TextSize or 13
		local box = new("Frame", { Size = UDim2.new(1, 0, 0, h), LayoutOrder = self:_next(), ClipsDescendants = true, Parent = self.body })
		corner(box, 9)
		C.bind(box, "BackgroundColor3", "surface")
		C.hair(box)
		local sc = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			ScrollingDirection = Enum.ScrollingDirection.XY,
			ScrollBarThickness = 4,
			Parent = box,
		})
		pad(sc, 6, 6, 10, 8)
		local gutter = new("TextLabel", { Size = UDim2.new(0, 30, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = "1", TextXAlignment = H_RIGHT, TextYAlignment = Enum.TextYAlignment.Top, Font = FONT, TextSize = SIZE, Parent = sc })
		C.bind(gutter, "TextColor3", "dim")
		local label = new("TextLabel", { Position = UDim2.fromOffset(38, 0), Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, RichText = true, TextWrapped = false, TextXAlignment = H_LEFT, TextYAlignment = Enum.TextYAlignment.Top, Font = FONT, TextSize = SIZE, Text = "", Parent = sc })
		local tb = new("TextBox", { Position = UDim2.fromOffset(38, 0), Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, MultiLine = true, ClearTextOnFocus = false, TextWrapped = false, TextXAlignment = H_LEFT, TextYAlignment = Enum.TextYAlignment.Top, Font = FONT, TextSize = SIZE, TextTransparency = 1, Text = "", PlaceholderText = "", Parent = sc })
		C.bind(tb, "PlaceholderColor3", "dim")
		C.trBind(tb, "PlaceholderText", o.Placeholder or "-- type or paste a script here")
		-- the box and its label always cover the whole viewport, so any tap inside the editor focuses the text
		local function mc(inst)
			return new("UISizeConstraint", { MinSize = Vector2.new(0, 0), Parent = inst })
		end
		local mcTb, mcLb, mcGt = mc(tb), mc(label), mc(gutter)
		local function fit()
			local a = sc.AbsoluteSize
			local w, hh = math.max(0, a.X - 62), math.max(0, a.Y - 14)
			mcTb.MinSize, mcLb.MinSize, mcGt.MinSize = Vector2.new(w, hh), Vector2.new(w, hh), Vector2.new(0, hh)
		end
		sc:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()
		local fillHit = new("TextButton", { Size = UDim2.fromScale(1, 1), Text = "", ZIndex = 0, Parent = box })
		fillHit.MouseButton1Click:Connect(function()
			pcall(function()
				tb:CaptureFocus()
			end)
		end)
		local obj = { Changed = Signal.new(), row = box, box = tb, scroll = sc }
		local pending = false
		local function refresh()
			pending = false
			local text = tb.Text
			local rich = C.Highlight(text)
			if string.sub(text, -1) == "\n" then
				rich = rich .. " "
			end
			label.Text = rich
			local _, lines = string.gsub(text, "\n", "")
			local nums = {}
			for i = 1, lines + 1 do
				nums[i] = tostring(i)
			end
			gutter.Text = table.concat(nums, "\n")
		end
		local function schedule()
			if not pending then
				pending = true
				task.defer(refresh)
			end
		end
		local silentSet = false
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			schedule()
			if silentSet then
				return
			end
			obj.Changed:Fire(tb.Text)
			if o.Callback then
				task.spawn(o.Callback, tb.Text)
			end
		end)
		C.watch(box, function()
			refresh()
		end)
		function obj:Get()
			return tb.Text
		end
		function obj:Set(text, silent)
			silentSet = silent and true or false
			tb.Text = tostring(text or "")
			silentSet = false
			refresh()
		end
		function obj:SetHeight(nh)
			box.Size = UDim2.new(1, 0, 0, nh)
		end
		function obj:Focus()
			pcall(function()
				tb:CaptureFocus()
			end)
		end
		function obj:Gutter()
			return gutter.Text
		end
		obj.fit = fit
		obj.minSize = function()
			return mcTb.MinSize
		end
		function obj:Rich()
			return label.Text
		end
		if o.Default then
			obj:Set(o.Default, true)
		end
		regFlag(win, o.Flag, obj, nil, self)
		return obj
	end

	---------------------------------------------------------------- terminal / console with coloured lines + verdict badge
	local TERM_COL = {
		dark = { out = "#E6E8EC", warn = "#FFC857", error = "#FF6B7D", good = "#4ADE9B", info = "#6AB0FF", dim = "#7B8494" },
		light = { out = "#23272E", warn = "#B7791F", error = "#C93044", good = "#15803D", info = "#1D6FD8", dim = "#8A919E" },
	}
	local VERDICT = {
		idle = { Color3.fromRGB(130, 136, 148), "Idle" },
		run = { Color3.fromRGB(106, 176, 255), "Running" },
		pass = { Color3.fromRGB(74, 222, 155), "Works" },
		alive = { Color3.fromRGB(56, 189, 248), "Running OK" },
		warn = { Color3.fromRGB(255, 200, 87), "Warnings" },
		fail = { Color3.fromRGB(255, 107, 125), "Failed" },
	}
	function Section:AddTerminal(o)
		o = o or {}
		local win = self.win
		local h = o.Height or 170
		local box = new("Frame", { Size = UDim2.new(1, 0, 0, h), LayoutOrder = self:_next(), ClipsDescendants = true, Parent = self.body })
		corner(box, 9)
		C.hair(box)
		C.watch(box, function(t)
			box.BackgroundColor3 = t.isLight and Color3.fromRGB(246, 247, 249) or Color3.fromRGB(8, 9, 11)
			box.BackgroundTransparency = 0.04
		end)
		local head = new("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = box })
		C.label(head, o.Title or "Terminal", 11, "dim", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.4, 0, 1, 0), Font = Enum.Font.GothamBold })
		local badge = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82, Parent = head })
		corner(badge, 9)
		local bl = list(badge, 6, Enum.FillDirection.Horizontal)
		bl.VerticalAlignment = Enum.VerticalAlignment.Center
		pad(badge, 8, 0, 10, 0)
		local dot = new("Frame", { Size = UDim2.fromOffset(7, 7), LayoutOrder = 1, BackgroundColor3 = Color3.new(1, 1, 1), Parent = badge })
		corner(dot, 7)
		local btxt = new("TextLabel", { Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = "Idle", TextSize = 11, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), Parent = badge })
		local sc = new("ScrollingFrame", { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 1, -26), CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3, Parent = box })
		pad(sc, 10, 2, 10, 8)
		list(sc, 1)
		local obj = { lines = {}, row = box, verdict = "idle", count = 0 }
		local function pal()
			return C.theme.isLight and TERM_COL.light or TERM_COL.dark
		end
		function obj:SetVerdict(kind, text)
			local v = VERDICT[kind] or VERDICT.idle
			self.verdict = kind
			self.verdictText = text or C.tr(v[2])
			C.tween(badge, { BackgroundColor3 = v[1] }, 0.2)
			C.tween(dot, { BackgroundColor3 = v[1] }, 0.2)
			btxt.TextColor3 = v[1]
			btxt.Text = self.verdictText
		end
		function obj:Print(text, kind)
			kind = kind or "out"
			local p = pal()
			local col = p[kind] or p.out
			local stamp = os.date and os.date("%H:%M:%S") or ""
			local l = new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = self.count + 1,
				RichText = true,
				TextWrapped = true,
				TextXAlignment = H_LEFT,
				TextYAlignment = Enum.TextYAlignment.Top,
				Font = Enum.Font.RobotoMono,
				TextSize = 12,
				Text = '<font color="' .. p.dim .. '">' .. stamp .. "</font>  " .. '<font color="' .. col .. '">' .. esc(tostring(text)) .. "</font>",
				Parent = sc,
			})
			self.count = self.count + 1
			self.lines[#self.lines + 1] = { l = l, text = tostring(text), kind = kind, stamp = stamp }
			if #self.lines > (o.MaxLines or 220) then
				local old = table.remove(self.lines, 1)
				pcall(function()
					old.l:Destroy()
				end)
			end
			task.defer(function()
				pcall(function()
					sc.CanvasPosition = Vector2.new(0, 1e6)
				end)
			end)
			return l
		end
		function obj:Clear()
			for _, e in ipairs(self.lines) do
				pcall(function()
					e.l:Destroy()
				end)
			end
			self.lines = {}
			self.count = 0
		end
		function obj:GetLog()
			local t = {}
			for _, e in ipairs(self.lines) do
				t[#t + 1] = e.stamp .. "  " .. e.text
			end
			return table.concat(t, "\n")
		end
		function obj:SetHeight(nh)
			box.Size = UDim2.new(1, 0, 0, nh)
		end
		obj:SetVerdict("idle")
		regFlag(win, o.Flag, obj, nil, self)
		return obj
	end

	---------------------------------------------------------------- config
	local function fsOK()
		return type(writefile) == "function" and type(readfile) == "function"
	end

	function Window:GetConfig()
		local out = {}
		for _, name in ipairs(self.flagOrder) do
			local f = self.flags[name]
			local ok, v = pcall(f.Get, f)
			if ok and v ~= nil then
				out[name] = v
			end
		end
		out.__theme = C.themeName
		out.__opacity = self.settings.opacity
		local V = self.layout and self.layout.V
		if V and self.px then
			out.__px, out.__py = self.px / V.X, self.py / V.Y
		end
		out.__pins = table.clone(self.pins)
		local us = self.maximized and self._restore and self._restore.size or self.userSize
		if us then
			out.__w, out.__h = math.floor(us.X), math.floor(us.Y)
		end
		return out
	end

	function Window:ApplyConfig(cfg)
		if type(cfg) ~= "table" then
			return false
		end
		if type(cfg.__w) == "number" and type(cfg.__h) == "number" then
			self:SetSize(cfg.__w, cfg.__h)
		end
		if type(cfg.__pins) == "table" then
			self.pins = {}
			for _, k in ipairs(cfg.__pins) do
				if type(k) == "string" then
					self.pins[#self.pins + 1] = k
				end
			end
			self.PinsChanged:Fire()
		end
		if self.layout then
			self:Center()
		end
		for _, name in ipairs(self.flagOrder) do
			local v = cfg[name]
			if v ~= nil then
				local f = self.flags[name]
				local ok, err = pcall(f.Set, f, v)
				if not ok then
					warn("[Chiaro] config '" .. name .. "': " .. tostring(err))
				end
			end
		end
		return true
	end

	function Window:SaveConfig(name)
		if not fsOK() then
			return false, "no file API"
		end
		local ok, err = pcall(function()
			if makefolder and isfolder and not isfolder(self.configDir) then
				makefolder(self.configDir)
			end
			writefile(self.configDir .. "/" .. (name or "default") .. ".json", S.Http:JSONEncode(self:GetConfig()))
		end)
		return ok, err
	end

	function Window:LoadConfig(name)
		if not fsOK() then
			return false, "no file API"
		end
		local path = self.configDir .. "/" .. (name or "default") .. ".json"
		if isfile and not isfile(path) then
			return false, "no saved config"
		end
		local ok, data = pcall(function()
			return S.Http:JSONDecode(readfile(path))
		end)
		if not ok then
			return false, data
		end
		return self:ApplyConfig(data)
	end
end

return C

end)()

-- ---------- anti gameplay paused: hides the streaming pause screen ----------
function __rvT1_1.antiPause(on)
	pcall(function() game:GetService("GuiService"):SetGameplayPausedNotificationEnabled(not on) end)
	pcall(function()
		local np = game:GetService("CoreGui").RobloxGui:FindFirstChild("CoreScripts/NetworkPause")
		if np then np.Enabled = not on end
	end)
	if on then
		pcall(function()
			local me = game:GetService("Players").LocalPlayer
			if me.GameplayPaused then me.GameplayPaused = false end
		end)
	end
end

-- ---------- HTTP spy tool (Tools tab): shows what other scripts send ----------
function __rvT1_1.httpSpy(tab, win)
	if not tab then return end
	local env = (getgenv and getgenv()) or _G
	local S = env.__rvSpy
	if type(S) ~= "table" then
		S = { on = false, list = {} }
		env.__rvSpy = S
	end
	-- RV's own traffic never shows up here
	local OWN = { "rendrawoi-default-rtdb", "nama-project-default-rtdb", "identitytoolkit.googleapis", "securetoken.googleapis",
		"renpocket.vercel.app", "netlify.app", "klipy.com", "agentgif.com", "epidemicsound.com", "jamendo.com", "mixcloud.com", "spotify.com",
		"generativelanguage.googleapis", "aiplatform.googleapis", "www.googleapis.com", "1555589536967426205",
		"raw.githubusercontent.com/renersa", "pollinations.ai", "keylessai.thryx", "firebasedatabase.app", "firebaseio.com" }
	if type(CONFIG) == "table" and type(CONFIG.WEBHOOK_URL) == "string" and CONFIG.WEBHOOK_URL ~= "" then OWN[#OWN + 1] = CONFIG.WEBHOOK_URL end
	local function own(url)
		for _, h in ipairs(OWN) do
			if url:find(h, 1, true) then return true end
		end
		return false
	end
	local function mask(text)
		text = tostring(text or "")
		text = text:gsub("([%w_]*[Kk][Ee][Yy]=)[^&%s\"]+", "%1***")
		text = text:gsub("([%w_]*[Tt]oken=)[^&%s\"]+", "%1***")
		text = text:gsub("(client_%a+=)[^&%s\"]+", "%1***")
		text = text:gsub("(/api/webhooks/%d+/)[%w_%-]+", "%1***")
		return text
	end
	local function copy(text)
		pcall(function() (setclipboard or toclipboard)(text) end)
	end
	local list, count
	local function row(e)
		if not list or not list.Parent then return end
		count += 1
		local b = Instance.new("TextButton")
		b.Size, b.BorderSizePixel, b.LayoutOrder = UDim2.new(1, -6, 0, 36), 0, -count
		b.BackgroundColor3, b.BackgroundTransparency = Color3.fromRGB(120, 140, 170), 0.86
		b.Font, b.TextSize, b.TextColor3 = Enum.Font.Code, 11, Color3.fromRGB(226, 234, 246)
		b.TextXAlignment, b.TextTruncate, b.TextWrapped = Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, true
		b.Text = " " .. e.method .. "  " .. e.url
		b.Parent = list
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
		b.MouseButton1Click:Connect(function()
			copy(e.full)
			win:Notify({ Title = "HTTP spy", Text = "Request copied", Type = "good" })
		end)
		local rows = {}
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("TextButton") then rows[#rows + 1] = c end
		end
		if #rows > 80 then
			table.sort(rows, function(a, z) return a.LayoutOrder > z.LayoutOrder end)
			rows[1]:Destroy()
		end
	end
	S.add = function(method, url, headers, body)
		url = tostring(url or "")
		if url == "" or own(url) then return end
		local lines = { method .. " " .. mask(url) }
		if type(headers) == "table" then
			for k, v in pairs(headers) do
				local low = tostring(k):lower()
				local secret = low:find("auth") or low:find("cookie") or low:find("token") or low:find("key")
				lines[#lines + 1] = tostring(k) .. ": " .. (secret and "***" or mask(v))
			end
		end
		if body then lines[#lines + 1] = "\n" .. mask(tostring(body):sub(1, 2000)) end
		local e = { method = method, url = mask(url), full = table.concat(lines, "\n") }
		table.insert(S.list, e)
		if #S.list > 80 then table.remove(S.list, 1) end
		if S.row then S.row(e) end
	end
	local function logReq(o)
		if not S.on or type(o) ~= "table" then return end
		-- the log runs on its own thread so the request itself is never delayed or broken
		task.defer(S.add, tostring(o.Method or "GET"):upper(), o.Url or o.url, o.Headers or o.headers, o.Body or o.body)
	end
	S.log = logReq

	local function install()
		if S.installed then return end
		S.installed = true
		env.__rvSpyHooked = true
		local wrapC = newcclosure or function(f) return f end
		local seen = {}
		local function hook(fn, setter)
			if type(fn) ~= "function" or seen[fn] then return end
			seen[fn] = true
			if hookfunction then
				local old
				local ok = pcall(function()
					old = hookfunction(fn, wrapC(function(o, ...)
						local co = coroutine.running()
						if not (env.__rvOwn and env.__rvOwn[co]) then pcall(env.__rvSpy.log, o) end
						return old(o, ...)
					end))
				end)
				if ok then return end
			end
			if setter then
				setter(function(o, ...)
					local co = coroutine.running()
					if not (env.__rvOwn and env.__rvOwn[co]) then pcall(env.__rvSpy.log, o) end
					return fn(o, ...)
				end)
			end
		end
		hook(request, function(f) env.request = f end)
		hook(http_request, function(f) env.http_request = f end)
		hook(syn and syn.request, nil)
		hook(http and http.request, nil)
		if hookmetamethod and getnamecallmethod then
			pcall(function()
				local old
				old = hookmetamethod(game, "__namecall", wrapC(function(self, ...)
					local m = getnamecallmethod()
					local spy = env.__rvSpy
					if spy.on and (m == "HttpGet" or m == "HttpGetAsync" or m == "HttpPost" or m == "HttpPostAsync") and not (env.__rvOwn and env.__rvOwn[coroutine.running()]) then
						task.defer(spy.add, m, (...))
					end
					return old(self, ...)
				end))
			end)
		end
		-- keep the anti spy quiet about the references this tool swapped
		__rvT1_1.spyBase = { (syn and syn.request) or false, (http and http.request) or false, http_request or false, request or false }
	end

	local sec = tab:AddSection({ Title = "HTTP spy", Icon = "globe" })
	sec:AddToggle({ Name = "Record requests", Description = "Other scripts only, keys are hidden", Default = false, Callback = function(v)
		if v then
			local ok = pcall(install)
			if not ok then win:Notify({ Title = "HTTP spy", Text = "This executor blocks the hooks", Type = "bad" }) end
		end
		S.on = v and true or false
	end })
	local box = sec:AddCustom(230)
	count = 0
	list = Instance.new("ScrollingFrame")
	list.Size, list.BackgroundTransparency, list.BorderSizePixel = UDim2.fromScale(1, 1), 1, 0
	list.ScrollBarThickness, list.AutomaticCanvasSize, list.CanvasSize = 3, Enum.AutomaticSize.Y, UDim2.new()
	list.Parent = box
	local lay = Instance.new("UIListLayout")
	lay.Padding, lay.SortOrder, lay.Parent = UDim.new(0, 5), Enum.SortOrder.LayoutOrder, list
	S.row = row
	for _, e in ipairs(S.list) do row(e) end
	sec:AddButtons({
		{ Name = "Copy all", Icon = "copy", Callback = function()
			local out = {}
			for _, e in ipairs(S.list) do out[#out + 1] = e.full end
			copy(table.concat(out, "\n\n"))
			win:Notify({ Title = "HTTP spy", Text = #out .. " requests copied", Type = "good" })
		end },
		{ Name = "Clear", Icon = "trash-2", Callback = function()
			table.clear(S.list)
			for _, c in ipairs(list:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
		end },
	})
	win.maid:Add(function()
		S.on, S.row = false, nil
	end)
end

__rvT1_1.ChiaroHubRun = function(Chiaro, X)
--[[ Indonesian dictionary for the Chiaro hub (English text -> Indonesian). Anything missing simply stays English. ]]
local ID_DICT = {
	["Home"] = "Beranda", ["Welcome"] = "Selamat datang", ["Your profile"] = "Profil kamu", ["Live"] = "Langsung", ["FPS"] = "FPS", ["Ping"] = "Ping",
	["Players"] = "Pemain", ["Session"] = "Sesi", ["Quick actions"] = "Aksi cepat", ["Aim assist"] = "Bantuan bidik",
	["Mirror of the Aim tab switch"] = "Sama dengan saklar di tab Aim", ["FPS / ping capsule"] = "Kapsul FPS / ping",
	["Small movable overlay"] = "Overlay kecil yang bisa digeser", ["Copy report"] = "Salin laporan", ["Rejoin"] = "Masuk ulang",
	["Tips"] = "Tips", ["Performance"] = "Performa", ["Frame rate"] = "Frame rate", ["Latency"] = "Latensi",
	["Statistics"] = "Statistik", ["Metric"] = "Metrik", ["Now"] = "Kini", ["Avg"] = "Rata", ["Min"] = "Min", ["Max"] = "Maks",
	["Tail"] = "Ekor", ["Recent samples"] = "Sampel terbaru", ["Time"] = "Waktu", ["Mem MB"] = "Mem MB", ["Controls"] = "Kontrol",
	["Pause"] = "Jeda", ["Reset"] = "Reset", ["Chart window"] = "Jendela grafik", ["How to read"] = "Cara membaca",
	["Ping jitter"] = "Jitter ping", ["Memory"] = "Memori", ["Aim"] = "Bidik", ["Enabled"] = "Aktif",
	["Smoothly turns the camera toward a target"] = "Memutar kamera ke target dengan halus", ["Activation"] = "Aktivasi",
	["Aim key"] = "Tombol bidik", ["On-screen button"] = "Tombol di layar", ["Hold to aim on touch devices"] = "Tahan untuk membidik di layar sentuh",
	["Move button"] = "Geser tombol", ["Drag the on-screen button, then switch off"] = "Geser tombolnya, lalu matikan", ["Status"] = "Status",
	["Targeting"] = "Penargetan", ["Target part"] = "Bagian target", ["FOV radius"] = "Radius FOV", ["Show FOV circle"] = "Tampilkan lingkaran FOV",
	["FOV origin"] = "Titik asal FOV", ["Max distance"] = "Jarak maks", ["Filters"] = "Filter", ["Team check"] = "Cek tim",
	["Skip teammates"] = "Lewati rekan tim", ["Visibility check"] = "Cek terlihat", ["Skip targets behind walls"] = "Lewati target di balik tembok",
	["Sticky target"] = "Target lengket", ["Stay on target until it leaves the FOV"] = "Tetap di target sampai keluar dari FOV",
	["Smoothing"] = "Penghalusan", ["Smoothness"] = "Kehalusan", ["Current target"] = "Target saat ini", ["Player"] = "Pemain",
	["Distance"] = "Jarak", ["Health"] = "Darah", ["Profile"] = "Profil", ["You"] = "Kamu", ["Account"] = "Akun",
	["Display name"] = "Nama tampilan", ["Username"] = "Username", ["User ID"] = "ID pengguna", ["Account age"] = "Umur akun",
	["Membership"] = "Keanggotaan", ["Verified badge"] = "Lencana terverifikasi", ["Copy user ID"] = "Salin ID pengguna",
	["Character"] = "Karakter", ["Walk speed"] = "Kecepatan jalan", ["Jump"] = "Lompat", ["Speed"] = "Kecepatan", ["State"] = "Kondisi",
	["Position"] = "Posisi", ["Device"] = "Perangkat", ["Input"] = "Input", ["Viewport"] = "Layar", ["Locale"] = "Bahasa sistem",
	["Executor"] = "Executor", ["Graphics"] = "Grafik", ["Server"] = "Server", ["Game"] = "Game", ["Place ID"] = "ID Place",
	["Universe ID"] = "ID Universe", ["Version"] = "Versi", ["Private server"] = "Server privat", ["Uptime"] = "Waktu aktif",
	["Job ID"] = "ID Job", ["Actions"] = "Aksi", ["Copy job ID"] = "Salin ID Job", ["Copy join script"] = "Salin skrip join",
	["Rejoin this server"] = "Masuk ulang server ini", ["Filter players"] = "Saring pemain", ["Nobody here"] = "Tidak ada siapa-siapa",
	["Dist"] = "Jrk", ["HP"] = "HP", ["Team"] = "Tim", ["Rejoining"] = "Masuk ulang", ["Teleporting to this server..."] = "Teleportasi ke server ini...",
	["Visuals"] = "Visual", ["Lighting effects are not available here."] = "Efek pencahayaan tidak tersedia di sini.",
	["Atmosphere"] = "Suasana", ["Color grading, bloom and depth blur, eased in smoothly"] = "Color grading, bloom, dan blur kedalaman, masuk dengan halus",
	["Preset"] = "Preset", ["Tint"] = "Warna dasar", ["Time of day"] = "Waktu hari", ["Control time"] = "Atur waktu", ["Clock"] = "Jam",
	["Camera"] = "Kamera", ["Custom FOV"] = "FOV kustom", ["Field of view"] = "Sudut pandang", ["Zoom FOV"] = "FOV zoom",
	["Hold to zoom"] = "Tahan untuk zoom", ["Crosshair"] = "Crosshair", ["Crosshair designer"] = "Desainer crosshair",
	["Show crosshair"] = "Tampilkan crosshair", ["Style"] = "Gaya", ["Color mode"] = "Mode warna", ["Solid color"] = "Warna solid",
	["Arm length"] = "Panjang lengan", ["Gap"] = "Celah", ["Thickness"] = "Ketebalan", ["Dot size"] = "Ukuran titik", ["Ring radius"] = "Radius cincin",
	["Transparency"] = "Transparansi", ["Outline"] = "Garis tepi", ["Spin"] = "Putar", ["Spin speed"] = "Kecepatan putar", ["Pulse"] = "Denyut",
	["Gap breathes in and out"] = "Celah mengembang dan menyusut", ["Colors"] = "Warna", ["Accent gradient"] = "Gradien aksen",
	["Animate gradient"] = "Animasikan gradien", ["Colors slowly flow along the gradient"] = "Warna mengalir pelan sepanjang gradien",
	["Flow speed"] = "Kecepatan aliran", ["Background"] = "Latar", ["Effect"] = "Efek", ["Effect speed"] = "Kecepatan efek", ["Image"] = "Gambar",
	["asset id or https:// link"] = "asset id atau link https://", ["Apply"] = "Terapkan", ["Clear"] = "Hapus", ["Fit"] = "Mode",
	["Image opacity"] = "Opasitas gambar", ["Image dim"] = "Redup gambar", ["Effects"] = "Efek", ["Accent border"] = "Bingkai aksen",
	["Rotating gradient rim"] = "Bingkai gradien berputar", ["Floating particles"] = "Partikel melayang", ["Aim FOV ring"] = "Cincin FOV bidik",
	["Follow accent"] = "Ikuti aksen", ["Ring color"] = "Warna cincin", ["Settings"] = "Pengaturan", ["Appearance"] = "Tampilan",
	["Theme"] = "Tema", ["UI scale"] = "Skala UI", ["Opacity"] = "Opasitas", ["Sidebar"] = "Sidebar", ["Animations"] = "Animasi",
	["Window"] = "Jendela", ["Keep window on screen"] = "Jaga jendela di layar", ["Stops dragging it past the screen edges"] = "Mencegah jendela terseret keluar layar",
	["Show / hide key"] = "Tombol tampil / sembunyi", ["Tiny overlay, drag to place"] = "Overlay kecil, geser untuk menaruh",
	["Notifications"] = "Notifikasi", ["Floating orb"] = "Orb melayang", ["Round button that shows / hides the window"] = "Tombol bulat untuk menampilkan / menyembunyikan jendela",
	["Active features list"] = "Daftar fitur aktif", ["Small panel listing what is switched on"] = "Panel kecil berisi fitur yang menyala",
	["Resizable window"] = "Jendela bisa diubah ukuran", ["Drag the corner / edge grips to resize"] = "Seret pegangan sudut / tepi untuk mengubah ukuran",
	["Reset size"] = "Reset ukuran", ["Center window"] = "Tengahkan jendela", ["Configuration"] = "Konfigurasi", ["Auto-save"] = "Simpan otomatis",
	["Saves settings shortly after any change"] = "Menyimpan pengaturan sesaat setelah ada perubahan", ["Save"] = "Simpan", ["Load"] = "Muat",
	["About"] = "Tentang", ["Destroy UI"] = "Hapus UI", ["Chiaro ready"] = "Chiaro siap", ["Copied"] = "Tersalin",
	["Clipboard unavailable"] = "Clipboard tidak tersedia", ["This executor has no clipboard function."] = "Executor ini tidak punya fungsi clipboard.",
	["Hold"] = "Tahan", ["Toggle"] = "Saklar", ["Always"] = "Selalu", ["Head"] = "Kepala", ["Torso"] = "Badan", ["Root"] = "Akar", ["Center"] = "Tengah",
	["Cursor"] = "Kursor", ["Plus"] = "Plus", ["Dot"] = "Titik", ["Ring"] = "Cincin", ["Accent"] = "Aksen", ["Solid"] = "Solid", ["Rainbow"] = "Pelangi",
	["Auto"] = "Otomatis", ["Icons only"] = "Ikon saja", ["Full"] = "Penuh", ["Unknown"] = "Tidak diketahui", ["Off"] = "Mati",
	["Searching"] = "Mencari", ["Idle"] = "Siaga", ["Running"] = "Berjalan", ["Works"] = "Berfungsi", ["Running OK"] = "Berjalan normal",
	["Warnings"] = "Peringatan", ["Failed"] = "Gagal", ["Tap X again to close the UI."] = "Tekan X sekali lagi untuk menutup UI.",
	-- new in 2.2
	["Language"] = "Bahasa", ["Scripts"] = "Skrip", ["Editor"] = "Editor", ["Script search"] = "Cari skrip", ["Source"] = "Sumber",
	["Search"] = "Cari", ["Latest"] = "Terbaru", ["Results"] = "Hasil", ["Previous page"] = "Halaman sebelumnya", ["Next page"] = "Halaman berikutnya",
	["Pick a source and press Search."] = "Pilih sumber lalu tekan Cari.", ["script or game name (empty = latest)"] = "nama skrip atau game (kosong = terbaru)",
	["Script"] = "Skrip", ["Run"] = "Jalankan", ["Loadstring"] = "Loadstring", ["Details"] = "Detail", ["Code"] = "Kode", ["Name"] = "Nama",
	["Script name"] = "Nama skrip", ["Test"] = "Tes", ["Check syntax"] = "Cek sintaks", ["Copy"] = "Salin", ["Duplicate"] = "Gandakan",
	["Delete"] = "Hapus", ["Terminal"] = "Terminal", ["Output"] = "Keluaran", ["Clear terminal"] = "Bersihkan terminal", ["Console"] = "Konsol", ["Dock"] = "Dock", ["Dock position"] = "Posisi dock", ["Top"] = "Atas", ["Bottom"] = "Bawah", ["Left"] = "Kiri", ["Right"] = "Kanan", ["Clean look"] = "Tampilan bersih", ["Flat accent, hairline borders, nothing moving in the background"] = "Aksen rata, garis tipis, tidak ada yang bergerak di latar", ["Right sidebar"] = "Sidebar kanan", ["Floating"] = "Melayang", ["Floating right"] = "Melayang kanan", ["Active profile"] = "Profil aktif", ["Add image"] = "Tambah gambar", ["Add shape"] = "Tambah bentuk", ["Add text"] = "Tambah teks", ["Added to your library."] = "Ditambahkan ke pustaka.", ["Animation"] = "Animasi", ["Auras"] = "Aura", ["Brush"] = "Kuas", ["Clear all"] = "Hapus semua", ["Clear this drawing"] = "Hapus gambar ini", ["Color"] = "Warna", ["Could not open the Roblox console. Press F9 instead."] = "Tidak bisa membuka konsol Roblox. Tekan F9.", ["Decor layer"] = "Lapisan dekor", ["Done - place and save"] = "Selesai - tempatkan dan simpan", ["Drag on the window to paint. Turn off to use the UI again."] = "Seret di jendela untuk menggambar. Matikan untuk memakai UI lagi.", ["Draw"] = "Gambar", ["Draw mode"] = "Mode gambar", ["Elements"] = "Elemen", ["Finish"] = "Selesai", ["Import / publish"] = "Impor / publikasi", ["Import failed"] = "Impor gagal", ["Import share code"] = "Impor kode bagi", ["Imported"] = "Terimpor", ["Layered auras: skulls, bones, wings, storms, galaxies"] = "Aura berlapis: tengkorak, tulang, sayap, badai, galaksi", ["Library"] = "Pustaka", ["Make your own theme"] = "Buat temamu sendiri", ["New drawing"] = "Gambar baru", ["No character to copy right now. Showing the bust instead."] = "Belum ada karakter untuk disalin. Menampilkan bust.", ["Pick Theme, Config or both."] = "Pilih Tema, Config, atau keduanya.", ["Publish"] = "Publikasi", ["Publish endpoint"] = "Endpoint publikasi", ["Save as"] = "Simpan sebagai", ["Save failed"] = "Gagal menyimpan", ["Save now (skip placing)"] = "Simpan sekarang (lewati penempatan)", ["Saved"] = "Tersimpan", ["Selected"] = "Terpilih", ["Shape"] = "Bentuk", ["Share code"] = "Kode bagi", ["Show"] = "Tampilkan", ["Single effects: fire, smoke, snow, rain, trail and more"] = "Efek tunggal: api, asap, salju, hujan, jejak, dan lainnya", ["Start from"] = "Mulai dari", ["Studio"] = "Studio", ["Text / image"] = "Teks / gambar", ["Text, or asset id / link for images"] = "Teks, atau id aset / tautan untuk gambar", ["That entry could not be read."] = "Entri itu tidak bisa dibaca.", ["Turn auras off"] = "Matikan aura", ["name, kind or author"] = "nama, jenis atau pembuat", ["optional https:// URL you run"] = "URL https:// opsional milikmu", ["set automatically"] = "diatur otomatis", ["Done lets you drag the window anywhere. Press Done again to choose Save as: theme, config or both."] = "Selesai memungkinkan kamu menggeser jendela ke mana saja. Tekan Selesai lagi untuk memilih simpan sebagai: tema, config, atau keduanya.", ["Drag the window where you want it, then press Done"] = "Geser jendela ke tempat yang kamu mau, lalu tekan Selesai", ["Nothing here yet. Make a theme above and press Done."] = "Belum ada apa-apa. Buat tema di atas lalu tekan Selesai.", ["Chiaro has no server. Publish gives you a share code (and posts it to your own endpoint if you set one)."] = "Chiaro tidak punya server. Publikasi memberi kode bagi (dan mengirimnya ke endpoint milikmu jika diatur).", ["Theme & Config"] = "Tema & Config", ["Config"] = "Config", ["Both"] = "Keduanya", ["Use theme"] = "Pakai tema", ["Use config"] = "Pakai config", ["Use both"] = "Pakai keduanya", ["Share"] = "Bagikan", ["Sure?"] = "Yakin?", ["Behind"] = "Di belakang", ["Above"] = "Di atas", ["Position X"] = "Posisi X", ["Position Y"] = "Posisi Y", ["Width"] = "Lebar", ["Height"] = "Tinggi", ["Tilt"] = "Kemiringan", ["Accent 2"] = "Aksen 2", ["Surface"] = "Permukaan", ["Text"] = "Teks", ["Original"] = "Asli", ["Rectangle"] = "Persegi", ["Rounded"] = "Membulat", ["Circle"] = "Lingkaran", ["Pill"] = "Pil", ["Float"] = "Melayang", ["Blink"] = "Berkedip", ["Shimmer"] = "Berkilau", ["on (share code)"] = "aktif (kode bagi)", ["off"] = "mati", ["Publish: off"] = "Publikasi: mati", ["Floating skull, violet flames, souls and dark shards"] = "Tengkorak melayang, api ungu, roh, dan pecahan gelap", ["Cyan eye flame, orbiting bones and ghost fire"] = "Api mata cyan, tulang mengorbit, dan api hantu", ["Ring halos, orbiting stars, nebula mist and starfall"] = "Cincin halo, bintang mengorbit, kabut nebula, dan hujan bintang", ["Flame crown over your head and a blazing base"] = "Mahkota api di atas kepala dan dasar menyala", ["Thundercloud, rain, orbiting lightning and flashes"] = "Awan petir, hujan, kilat mengorbit, dan kilatan", ["Snowflake emblem, ice crystals, snow swirl and cold mist"] = "Lambang kepingan salju, kristal es, pusaran salju, dan kabut dingin", ["Glowing halo, flapping feather wings and sparkles"] = "Halo bercahaya, sayap bulu mengepak, dan kilau", ["Calm colors"] = "Warna kalem", ["Pulls the gradient towards one hue (less busy UI)"] = "Menarik gradien ke satu warna (UI tidak ramai)", ["Roblox console"] = "Konsol Roblox", ["Clear console"] = "Bersihkan konsol", ["Open Roblox console"] = "Buka konsol Roblox", ["Copy console"] = "Salin konsol", ["Console copied"] = "Konsol disalin", ["Capture console"] = "Tangkap konsol", ["Live copy of the game's output (print / warn / errors)"] = "Salinan langsung output game (print / warn / error)", ["Paused"] = "Dijeda", ["Live"] = "Langsung", ["Unavailable"] = "Tidak tersedia", ["Copy log"] = "Salin log",
	["-- type or paste a script here"] = "-- ketik atau tempel skrip di sini", ["Busy"] = "Sibuk", ["A run is already in progress."] = "Masih ada proses berjalan.",
	["Fetching script"] = "Mengambil skrip", ["Could not get the script"] = "Gagal mengambil skrip", ["Loadstring copied"] = "Loadstring tersalin",
	["Script copied"] = "Skrip tersalin", ["Log copied"] = "Log tersalin", ["Delete script?"] = "Hapus skrip?", ["Syntax OK"] = "Sintaks OK",
	["Syntax error"] = "Error sintaks", ["Runtime error"] = "Error saat berjalan", ["Errors in script"] = "Ada error di skrip",
	["Finished with warnings"] = "Selesai dengan peringatan", ["Empty"] = "Kosong", ["No details"] = "Tanpa detail",
	["Game name"] = "Nama game", ["Original name"] = "Nama asli", ["Copy name"] = "Salin nama", ["Copy place ID"] = "Salin ID Place",
	["Click to copy the name"] = "Klik untuk menyalin nama", ["Effects"] = "Efek", ["Character effects"] = "Efek karakter", ["Look"] = "Tampilan",
	["Flames"] = "Api", ["Smoke"] = "Asap", ["Sparkles"] = "Kilau", ["Aura"] = "Aura", ["Embers"] = "Bara", ["Electric"] = "Listrik",
	["Snowfall"] = "Salju", ["Light trail"] = "Jejak cahaya", ["Glow"] = "Cahaya",
	["Real Fire object wrapped around you"] = "Objek Fire asli yang menyelimuti kamu", ["Soft rising smoke"] = "Asap lembut yang naik",
	["Glittering sparkles"] = "Kilau berkilauan", ["Glowing energy rising off the body"] = "Energi bercahaya naik dari tubuh",
	["Hot sparks drifting upward"] = "Percikan panas melayang naik", ["Fast crackling sparks around you"] = "Percikan listrik cepat di sekitarmu",
	["A little snow cloud following you"] = "Awan salju kecil yang mengikutimu", ["Glowing ribbon behind you"] = "Pita bercahaya di belakangmu",
	["Soft coloured light around you"] = "Cahaya berwarna lembut di sekitarmu", ["Turn all off"] = "Matikan semua", ["Palette"] = "Palet",
	["Main color"] = "Warna utama", ["Second color"] = "Warna kedua", ["Intensity"] = "Intensitas", ["Size"] = "Ukuran", ["Custom"] = "Kustom",
	["Note"] = "Catatan", ["Effects are cosmetic and client-side: only you see them. They come back automatically after you respawn."] = "Efek hanya kosmetik di sisi klien: hanya kamu yang melihatnya. Otomatis muncul lagi setelah respawn.",
	["Fireflies"] = "Kunang-kunang", ["Starfall"] = "Hujan bintang", ["Rain cloud"] = "Awan hujan", ["Dark mist"] = "Kabut gelap", ["Dust steps"] = "Debu langkah",
	["Tiny lights drifting and twinkling around you"] = "Cahaya kecil berkelip melayang di sekitarmu", ["Bright stars raining down above you"] = "Bintang terang berjatuhan dari atasmu",
	["Streaks of rain falling around you"] = "Garis hujan turun di sekitarmu", ["Heavy shadowy fog pooling at your feet"] = "Kabut gelap tebal menggenang di kakimu",
	["Puffs of dust kicked up while you move"] = "Kepulan debu saat kamu bergerak",
	["Tip: press Ctrl + K to search everything"] = "Tips: tekan Ctrl + K untuk mencari apa saja", ["Tip: drag the corner or edges to resize"] = "Tips: seret sudut atau tepi untuk mengubah ukuran",
	["Tip: tap the FPS / ping capsule to show / hide the window"] = "Tips: orb bulat selalu menampilkan / menyembunyikan jendela", ["Tip: Colors tab has backgrounds and effects"] = "Tips: tab Colors punya latar dan efek",
	["Tip: Effects tab adds real fire, smoke and sparkles"] = "Tips: tab Effects menambah api, asap, dan kilau asli",
	["Show more"] = "Selengkapnya", ["Show less"] = "Ringkas", ["Loading..."] = "Memuat...", ["This game"] = "Game ini", ["Filters"] = "Filter",
	["Strict search"] = "Pencarian ketat", ["Every word must match the title or game name"] = "Setiap kata harus cocok dengan judul atau nama game", ["Universal"] = "Universal",
	["Works in any game"] = "Jalan di semua game", ["Keyless"] = "Tanpa key", ["No key system"] = "Tanpa sistem key", ["Verified"] = "Terverifikasi",
	["Verified scripts / authors only"] = "Hanya skrip / penulis terverifikasi", ["Mobile friendly"] = "Ramah HP", ["Hide scripts marked as not mobile ready"] = "Sembunyikan skrip yang tidak siap untuk HP",
	["Unpatched"] = "Belum di-patch", ["Hide patched scripts"] = "Sembunyikan skrip yang sudah di-patch", ["Price"] = "Harga", ["Any"] = "Semua", ["Free"] = "Gratis", ["Premium"] = "Premium",
	["All"] = "Semua", ["Game name not ready"] = "Nama game belum siap", ["Try again in a moment."] = "Coba lagi sebentar lagi.", ["Loading latest scripts..."] = "Memuat skrip terbaru...",
	["Holidays"] = "Hari raya", ["Auto holiday theme"] = "Tema hari raya otomatis", ["Uses a festive theme on Halloween, Christmas, Ramadan, Eid and more"] = "Memakai tema hari raya saat Halloween, Natal, Ramadan, Lebaran, dan lainnya",
	["Preview"] = "Pratinjau", ["None"] = "Tidak ada", ["Today is not a holiday."] = "Hari ini bukan hari raya.", ["Sure"] = "Boleh", ["Nah"] = "Nggak",
	["Navigation"] = "Navigasi", ["Sidebar"] = "Sidebar", ["Top bar"] = "Bar atas", ["Bottom bar"] = "Bar bawah", ["Hide my name"] = "Sembunyikan namaku",
	["Masks your name and ID in the title bar"] = "Menyamarkan nama dan ID di bar judul", ["Pinned"] = "Disematkan", ["Back"] = "Kembali", ["Avatar view"] = "Tampilan avatar",
	["Bust"] = "Setengah badan", ["Full body"] = "Seluruh badan", ["3D preview unavailable"] = "Pratinjau 3D tidak tersedia",
	["Nothing pinned yet. Press Ctrl + K, then tap the pin icon on any result."] = "Belum ada yang disematkan. Tekan Ctrl + K, lalu ketuk ikon pin di hasil mana pun.",
	["Search everything: Ctrl + K or the magnifier icon."] = "Cari apa saja: Ctrl + K atau ikon kaca pembesar.",
}

--[[ Chiaro Hub script kit — script search providers, HTTP helpers, script runner / tester, Scripts + Editor tabs ]]
local ScriptKit = {}
do
	local HttpService = game:GetService("HttpService")

	------------------------------------------------------------ http / json / url helpers
	function ScriptKit.httpGet(url)
		local ok, res = pcall(function()
			return __rvT1_1.get(url)
		end)
		if ok and type(res) == "string" and res ~= "" then
			return res
		end
		local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or nil
		if req then
			local ok2, r = pcall(req, { Url = url, Method = "GET" })
			if ok2 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then
				if r.StatusCode == nil or (r.StatusCode >= 200 and r.StatusCode < 300) then
					return r.Body
				end
				return nil, "HTTP " .. tostring(r.StatusCode)
			end
		end
		return nil, ok and "empty response" or tostring(res)
	end

	function ScriptKit.httpJson(url)
		local body, err = ScriptKit.httpGet(url)
		if not body then
			return nil, err
		end
		local ok, data = pcall(function()
			return HttpService:JSONDecode(body)
		end)
		if not ok or type(data) ~= "table" then
			return nil, "bad JSON"
		end
		if type(data.message) == "string" and data.result == nil and data.scripts == nil then
			return nil, data.message
		end
		return data
	end

	function ScriptKit.urlEncode(s)
		s = tostring(s or "")
		local ok, r = pcall(function()
			return HttpService:UrlEncode(s)
		end)
		if ok and type(r) == "string" then
			return r
		end
		return (string.gsub(s, "[^%w%-_%.~]", function(c)
			return string.format("%%%02X", string.byte(c))
		end))
	end

	local function absUrl(base, p)
		if type(p) ~= "string" or p == "" then
			return nil
		end
		if string.match(p, "^https?://") then
			return p
		end
		if string.sub(p, 1, 2) == "//" then
			return "https:" .. p
		end
		if string.sub(p, 1, 1) == "/" then
			return base .. p
		end
		return base .. "/" .. p
	end
	ScriptKit.absUrl = absUrl

	local function str(v)
		return type(v) == "string" and v or nil
	end
	local function num(v)
		return type(v) == "number" and v or 0
	end

	------------------------------------------------------------ providers (normalized items)
	-- item = { source, title, desc, game, thumb, code, raw, slug, views, likes, verified, key, patched, universal, mobile, paid, tags, id }
	local SB = "https://scriptblox.com"
	local RS = "https://rscripts.net"

	local scriptblox = {
		id = "scriptblox",
		name = "ScriptBlox",
		base = SB,
		hint = "Verified against the public ScriptBlox API docs.",
	}
	function scriptblox:url(q, page)
		page = page or 1
		if q == nil or q == "" then
			return SB .. "/api/script/fetch?page=" .. page .. "&max=20"
		end
		return SB .. "/api/script/search?q=" .. ScriptKit.urlEncode(q) .. "&page=" .. page .. "&max=20"
	end
	function scriptblox:parse(data)
		local r = data and data.result
		if type(r) ~= "table" or type(r.scripts) ~= "table" then
			return nil, "unexpected response"
		end
		local items = {}
		for _, s in ipairs(r.scripts) do
			if type(s) == "table" then
				local g = type(s.game) == "table" and s.game or {}
				items[#items + 1] = {
					source = self.name,
					id = str(s._id),
					slug = str(s.slug),
					title = str(s.title) or "Untitled",
					desc = "",
					game = str(g.name),
					thumb = absUrl(SB, str(s.image)) or absUrl(SB, str(g.imageUrl)),
					code = str(s.script),
					views = num(s.views),
					verified = s.verified == true,
					key = s.key == true,
					patched = s.isPatched == true,
					universal = s.isUniversal == true,
				}
			end
		end
		return items, { page = r.currentPage, pages = r.totalPages, more = r.nextPage ~= nil }
	end
	function scriptblox:rawUrl(item)
		if item.slug then
			return SB .. "/api/script/raw/" .. item.slug
		end
	end
	function scriptblox:detail(item)
		if not item.slug then
			return false
		end
		local data, err = ScriptKit.httpJson(SB .. "/api/script/" .. item.slug)
		local s = data and data.script
		if type(s) ~= "table" then
			return false, err or "no details"
		end
		item.desc = str(s.features) or item.desc
		item.likes = num(s.likeCount)
		item.tags = type(s.tags) == "table" and s.tags or item.tags
		if type(s.owner) == "table" then
			item.author = str(s.owner.username)
		end
		item.detailed = true
		return true
	end

	local rscripts = {
		id = "rscripts",
		name = "RScripts",
		base = RS,
		hint = "Endpoint shape from api.rscripts.net docs; the host https://rscripts.net is an assumption — change ScriptKit.Providers[2].base if it differs.",
	}
	function rscripts:url(q, page, f)
		page = page or 1
		local u = self.base .. "/api/v2/scripts?pagenumber=" .. page .. "&orderBy=date&sort=desc"
		if q and q ~= "" then
			u = u .. "&q=" .. ScriptKit.urlEncode(q)
		end
		if f then -- documented RScripts filters
			if f.keyless then u = u .. "&noKeySystem=true" end
			if f.mobile then u = u .. "&mobileOnly=true" end
			if f.price == "Free" then u = u .. "&notPaid=true" end
			if f.unpatched then u = u .. "&unpatched=true" end
			if f.verified then u = u .. "&verifiedOnly=true" end
		end
		return u
	end
	function rscripts:parse(data)
		if type(data) ~= "table" or type(data.scripts) ~= "table" then
			return nil, "unexpected response"
		end
		local items = {}
		for _, s in ipairs(data.scripts) do
			if type(s) == "table" then
				local g = type(s.game) == "table" and s.game or {}
				local u = type(s.user) == "table" and s.user or {}
				items[#items + 1] = {
					source = self.name,
					id = str(s._id),
					title = str(s.title) or "Untitled",
					desc = str(s.description) or "",
					game = str(g.title),
					thumb = absUrl(self.base, str(s.image)) or absUrl(self.base, str(g.imgurl)),
					raw = str(s.rawScript),
					views = num(s.views),
					likes = num(s.likes),
					verified = u.verified == true,
					author = str(u.username),
					key = s.keySystem == true,
					mobile = s.mobileReady == true,
					paid = s.paid == true,
				}
			end
		end
		local info = type(data.info) == "table" and data.info or {}
		return items, { page = info.currentPage, pages = info.maxPages, more = (info.currentPage or 1) < (info.maxPages or 1) }
	end
	function rscripts:rawUrl(item)
		return item.raw
	end

	local function unavailable(id, name)
		return {
			id = id,
			name = name,
			unavailable = "No public API is known for " .. name .. ". Send a sample request + response and a provider can be added.",
		}
	end

	ScriptKit.Providers = { scriptblox, rscripts, unavailable("roscripts", "RoScripts"), unavailable("haxhell", "Haxhell") }

	function ScriptKit.provider(name)
		for _, p in ipairs(ScriptKit.Providers) do
			if p.name == name or p.id == name then
				return p
			end
		end
	end

	--- full source of an item (downloads when only a raw URL is known)
	function ScriptKit.getCode(item)
		if type(item.code) == "string" and item.code ~= "" then
			return item.code
		end
		local p = ScriptKit.provider(item.source)
		local url = item.raw or (p and p.rawUrl and p:rawUrl(item))
		if not url then
			return nil, "no source for this script"
		end
		local body, err = ScriptKit.httpGet(url)
		if not body then
			return nil, err or "download failed"
		end
		item.code = body
		return body
	end

	--- the one-liner people paste into an executor
	function ScriptKit.loadstringOf(item)
		local p = ScriptKit.provider(item.source)
		local url = item.raw or (p and p.rawUrl and p:rawUrl(item))
		if url then
			return 'loadstring(game:HttpGet("' .. url .. '"))()'
		end
		return item.code
	end

	function ScriptKit.search(provider, q, page, f)
		if provider.unavailable then
			return nil, provider.unavailable
		end
		local data, err = ScriptKit.httpJson(provider:url(q, page, f))
		if not data then
			return nil, err or "request failed"
		end
		return provider:parse(data)
	end

	local function words(q)
		local w = {}
		for x in string.gmatch(string.lower(q or ""), "[^%s]+") do
			w[#w + 1] = x
		end
		return w
	end
	local function hasWord(hay, w)
		hay = " " .. string.gsub(string.lower(hay or ""), "[^%w]+", " ") .. " "
		return string.find(hay, " " .. string.gsub(w, "[^%w]+", "") .. " ", 1, true) ~= nil
	end

	--- pure client-side filter. f = { strict, universal, keyless, verified, mobile, unpatched, price = "Any"|"Free"|"Premium" }
	function ScriptKit.filterItems(items, q, f)
		f = f or {}
		local out = {}
		local ws = f.strict and words(q) or {}
		for _, it in ipairs(items) do
			local ok = true
			if f.universal and not it.universal then ok = false end
			if f.keyless and it.key then ok = false end
			if f.verified and not it.verified then ok = false end
			if f.mobile and it.mobile == false then ok = false end
			if f.unpatched and it.patched then ok = false end
			if f.price == "Free" and it.paid then ok = false end
			if f.price == "Premium" and not it.paid then ok = false end
			if ok and #ws > 0 then
				local hay = (it.title or "") .. " " .. (it.game or "")
				for _, w in ipairs(ws) do
					if not hasWord(hay, w) then
						ok = false
						break
					end
				end
			end
			if ok then
				out[#out + 1] = it
			end
		end
		return out
	end

	--- search one provider or all (name == "All"); yields (uses task.wait). Returns items, meta, notes
	function ScriptKit.searchAll(name, q, page, f)
		local targets = {}
		if name == "All" then
			for _, p in ipairs(ScriptKit.Providers) do
				if not p.unavailable then
					targets[#targets + 1] = p
				end
			end
		else
			targets[1] = ScriptKit.provider(name)
		end
		if #targets == 0 or not targets[1] then
			return nil, "unknown source"
		end
		local results, pending, notes = {}, #targets, {}
		for i, p in ipairs(targets) do
			task.spawn(function()
				local items, meta = ScriptKit.search(p, q, page, f)
				results[i] = { items = items, meta = meta, p = p }
				pending = pending - 1
			end)
		end
		local t0 = os.clock()
		while pending > 0 and os.clock() - t0 < 15 do
			task.wait(0.05)
		end
		local lists, more, pages, errs = {}, false, nil, {}
		for i, r in ipairs(results) do
			if r.items then
				lists[#lists + 1] = r.items
				if type(r.meta) == "table" then
					more = more or r.meta.more == true
					pages = math.max(pages or 0, tonumber(r.meta.pages) or 0)
				end
			else
				errs[#errs + 1] = r.p.name .. ": " .. tostring(r.meta)
			end
		end
		if #lists == 0 then
			return nil, table.concat(errs, " | ")
		end
		-- interleave so every source is visible at the top
		local merged, k = {}, 1
		while true do
			local added = false
			for _, l in ipairs(lists) do
				if l[k] then
					merged[#merged + 1] = l[k]
					added = true
				end
			end
			if not added then
				break
			end
			k = k + 1
		end
		return ScriptKit.filterItems(merged, q, f), { pages = pages and pages > 0 and pages or nil, more = more }, errs
	end

	------------------------------------------------------------ runner / tester
	local CHUNK = "ChiaroScript"

	--- compile only. returns fn or nil, message
	function ScriptKit.compile(code)
		if type(loadstring) ~= "function" then
			return nil, "this executor has no loadstring"
		end
		local ok, fn, err = pcall(loadstring, code, "=" .. CHUNK)
		if not ok then
			return nil, tostring(fn)
		end
		if not fn then
			return nil, tostring(err)
		end
		return fn
	end

	--- yields. term = { Print(text, kind), SetVerdict(kind, text) }. mode "run" | "test" | "check".
	--- Returns verdict kind: pass / alive / warn / fail
	function ScriptKit.execute(code, term, mode)
		mode = mode or "run"
		term:SetVerdict("run")
		local fn, err = ScriptKit.compile(code)
		if not fn then
			term:Print(err, "error")
			term:SetVerdict("fail", "Syntax error")
			return "fail"
		end
		term:Print("Syntax OK", "good")
		if mode == "check" then
			term:SetVerdict("pass", "Syntax OK")
			return "pass"
		end

		local own, other, warns, outs = 0, 0, 0, 0
		local conn
		pcall(function()
			local LogService = game:GetService("LogService")
			conn = LogService.MessageOut:Connect(function(msg, kind)
				local kn = tostring(kind)
				local isErr = string.find(kn, "MessageError", 1, true) ~= nil
				local isWarn = string.find(kn, "MessageWarning", 1, true) ~= nil
				if isErr then
					if string.find(msg, CHUNK, 1, true) then
						own = own + 1
					else
						other = other + 1
					end
					term:Print(msg, "error")
				elseif isWarn then
					warns = warns + 1
					term:Print(msg, "warn")
				else
					outs = outs + 1
					term:Print(msg, string.find(kn, "MessageInfo", 1, true) and "info" or "out")
				end
			end)
		end)

		local done, ok, rerr = false, false, nil
		local t0 = os.clock()
		task.spawn(function()
			ok, rerr = pcall(fn)
			done = true
		end)
		local limit = mode == "test" and 5 or 3.5
		while not done and os.clock() - t0 < limit do
			task.wait(0.1)
		end
		task.wait(0.35) -- trailing log lines
		if conn then
			conn:Disconnect()
		end

		local kind, label
		if done and not ok then
			term:Print(tostring(rerr), "error")
			kind, label = "fail", "Runtime error"
		elseif own > 0 then
			kind, label = "fail", "Errors in script"
		elseif not done then
			kind, label = "alive", "Running OK"
			term:Print("Still running after " .. tostring(limit) .. "s (loop / UI / connections) — no errors so far.", "info")
		elseif warns > 0 or other > 0 then
			kind, label = "warn", "Finished with warnings"
		else
			kind, label = "pass", "Works"
		end
		if mode == "test" then
			term:Print("— test summary —", "dim")
			term:Print("compiled: yes   finished: " .. (done and "yes" or "still running") .. "   errors: " .. own .. (other > 0 and (" (+" .. other .. " from the game)") or "") .. "   warnings: " .. warns .. "   output lines: " .. outs, "dim")
			term:Print("The verdict only means no error was observed. It cannot prove the script does what it claims.", "dim")
		end
		term:SetVerdict(kind, label)
		return kind
	end

	------------------------------------------------------------ UI: Scripts (search) + Editor tabs
	function ScriptKit.build(win, Chiaro, H)
		local C = Chiaro
		local new, corner, pad, list = C.new, C.corner, C.pad, C.list
		local out = { providers = ScriptKit.Providers }
		local scriptsTab = win:AddTab({ Name = "Scripts", Icon = "search" })
		local editTab = win:AddTab({ Name = "Editor", Icon = "save" })

		local function mini(parent, text, order, cb, primary)
			local b = new("TextButton", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order, Text = "", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ClipsDescendants = true, Parent = parent })
			corner(b, 8)
			if primary then
				C.accentGrad(b, 25)
			else
				C.bind(b, "BackgroundColor3", "surface3")
			end
			local inner = new("Frame", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b })
			pad(inner, 10, 0, 10, 0)
			local l = C.label(inner, text, 12, primary and "onAcc" or "text", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, Font = Enum.Font.GothamSemibold })
			b.MouseButton1Click:Connect(function()
				task.spawn(cb)
			end)
			return b, l
		end

		------------------------------------------------ editor state
		local scripts, active = {}, 1
		local editor, term, nameInput, renderTabs
		local nextId = 1
		local saveQueued = false
		local file = win.configDir .. "/scripts.json"

		local function fsOK()
			return type(writefile) == "function" and type(readfile) == "function"
		end
		local function persist()
			if not fsOK() or saveQueued then
				return
			end
			saveQueued = true
			task.delay(1.2, function()
				saveQueued = false
				pcall(function()
					if makefolder and isfolder and not isfolder(win.configDir) then
						makefolder(win.configDir)
					end
					writefile(file, C.S.Http:JSONEncode({ active = active, scripts = scripts }))
				end)
			end)
		end
		local function cur()
			return scripts[active]
		end
		local function addScript(name, code, select)
			local s = { id = nextId, name = name or ("Script " .. nextId), code = code or "" }
			nextId = nextId + 1
			scripts[#scripts + 1] = s
			if select ~= false then
				active = #scripts
			end
			return s
		end
		local function loadActive()
			local s = cur()
			if editor and s then
				editor:Set(s.code, true)
				nameInput:Set(s.name, true)
			end
			if renderTabs then
				renderTabs()
			end
		end
		local function selectScript(i)
			if scripts[i] then
				active = i
				loadActive()
				persist()
			end
		end

		if fsOK() then
			pcall(function()
				if isfile and isfile(file) then
					local d = C.S.Http:JSONDecode(readfile(file))
					if type(d) == "table" and type(d.scripts) == "table" then
						for _, s in ipairs(d.scripts) do
							if type(s) == "table" and type(s.code) == "string" then
								addScript(tostring(s.name or "Script"), s.code, false)
							end
						end
						active = math.max(1, math.min(tonumber(d.active) or 1, #scripts))
					end
				end
			end)
		end
		if #scripts == 0 then
			addScript("Script 1", '-- write or paste a script, then press Run / Test\nprint("Hello from Chiaro")\n', false)
			active = 1
		end

		------------------------------------------------ editor tab
		local tabsSec = editTab:AddSection({ Title = "Scripts", Icon = "save" })
		local strip = tabsSec:AddCustom(34)
		local sc = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0, Parent = strip })
		local sl = list(sc, 6, Enum.FillDirection.Horizontal)
		sl.VerticalAlignment = Enum.VerticalAlignment.Center
		local chips = {}
		function renderTabs()
			for _, c in ipairs(chips) do
				pcall(function()
					c:Destroy()
				end)
			end
			chips = {}
			for i, s in ipairs(scripts) do
				local b = new("TextButton", { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Text = "", BackgroundTransparency = 0.2, Parent = sc })
				corner(b, 8)
				C.bind(b, "BackgroundColor3", i == active and "surface3" or "surface2")
				local st = new("UIStroke", { Thickness = 1.4, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = i == active, Parent = b })
				C.accentGrad(st, 0)
				local inner = new("Frame", { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b })
				pad(inner, 12, 0, 12, 0)
				C.label(inner, s.name, 12, i == active and "text" or "muted", { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, NoTr = true, Font = i == active and Enum.Font.GothamBold or Enum.Font.GothamMedium })
				b.MouseButton1Click:Connect(function()
					selectScript(i)
				end)
				chips[#chips + 1] = b
			end
			local plus = new("TextButton", { Size = UDim2.fromOffset(28, 28), LayoutOrder = #scripts + 1, Text = "", BackgroundTransparency = 0.2, Parent = sc })
			corner(plus, 8)
			C.bind(plus, "BackgroundColor3", "surface2")
			local ic = C.icon(plus, "plus", 14, "text")
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
			plus.MouseButton1Click:Connect(function()
				addScript(nil, "")
				loadActive()
				persist()
			end)
			chips[#chips + 1] = plus
		end

		local codeSec = editTab:AddSection({ Title = "Code", Icon = "save" })
		nameInput = codeSec:AddInput({ Name = "Name", Default = cur().name, Placeholder = "Script name", Callback = function(v)
			local s = cur()
			v = string.match(v or "", "^%s*(.-)%s*$")
			if s and v ~= "" and v ~= s.name then
				s.name = v
				renderTabs()
				persist()
			end
		end })
		editor = codeSec:AddCodeEditor({ Height = 270, Default = cur().code, Callback = function(text)
			local s = cur()
			if s then
				s.code = text
				persist()
			end
		end })

		local termSec = editTab:AddSection({ Title = "Terminal", Icon = "play" })
		term = termSec:AddTerminal({ Title = "Terminal", Height = 190 })

		local running = false
		local function run(mode)
			if running then
				win:Notify({ Title = "Busy", Text = "A run is already in progress.", Type = "warn", Duration = 2 })
				return
			end
			local s = cur()
			if not s or string.match(s.code, "^%s*$") then
				term:Print("Nothing to run — the script is empty.", "warn")
				term:SetVerdict("warn", "Empty")
				return
			end
			running = true
			term:Print("> " .. (mode == "check" and "check syntax" or (mode == "test" and "test" or "run")) .. "  " .. s.name, "info")
			local ok, e = pcall(ScriptKit.execute, s.code, term, mode)
			running = false
			if not ok then
				term:Print(tostring(e), "error")
				term:SetVerdict("fail", "Runner error")
			end
		end
		local armed, armedAt = false, 0
		local actions = codeSec:AddButtons({
			{ Name = "Run", Icon = "play", Style = "primary", Callback = function() run("run") end },
			{ Name = "Test", Callback = function() run("test") end },
			{ Name = "Check syntax", Callback = function() run("check") end },
		})
		codeSec:AddButtons({
			{ Name = "Copy", Icon = "copy", Callback = function()
				H.copyNotify(cur().code, "Script copied")
			end },
			{ Name = "Duplicate", Callback = function()
				local s = cur()
				addScript(s.name .. " copy", s.code)
				loadActive()
				persist()
			end },
			{ Name = "Delete", Icon = "trash-2", Callback = function()
				if not armed or os.clock() - armedAt > 2.5 then
					armed, armedAt = true, os.clock()
					win:Notify({ Title = "Delete script?", Text = "Press Delete again to remove \"" .. cur().name .. "\".", Type = "warn", Duration = 2.5 })
					return
				end
				armed = false
				table.remove(scripts, active)
				if #scripts == 0 then
					addScript("Script 1", "", false)
				end
				active = math.max(1, math.min(active, #scripts))
				loadActive()
				persist()
			end },
		})
		termSec:AddButtons({
			{ Name = "Clear terminal", Callback = function()
				term:Clear()
				term:SetVerdict("idle")
			end },
			{ Name = "Copy log", Icon = "copy", Callback = function()
				H.copyNotify(term:GetLog(), "Log copied")
			end },
		})
		-- live console: everything the game prints (LogService.MessageOut)
		local conSec = editTab:AddSection({ Title = "Console", Icon = "eye" })
		local con = conSec:AddTerminal({ Title = "Roblox console", Height = 200, MaxLines = 300 })
		con:SetVerdict("idle", C.tr("Paused"))
		local logConn
		local MT = Enum.MessageType
		local function onMsg(msg, mt)
			local kind = "out"
			if mt == MT.MessageError then
				kind = "error"
			elseif mt == MT.MessageWarning then
				kind = "warn"
			elseif mt == MT.MessageInfo then
				kind = "info"
			end
			con:Print(msg, kind)
		end
		local function capture(on)
			if on and not logConn then
				local okS, ls = pcall(game.GetService, game, "LogService")
				if okS and ls then
					logConn = ls.MessageOut:Connect(onMsg)
					pcall(function()
						for _, m in ipairs(ls:GetLogHistory()) do
							onMsg(m.message, m.messageType)
						end
					end)
					con:SetVerdict("run", C.tr("Live"))
				else
					con:Print("LogService is not available here.", "warn")
					con:SetVerdict("warn", C.tr("Unavailable"))
				end
			elseif not on and logConn then
				logConn:Disconnect()
				logConn = nil
				con:SetVerdict("idle", C.tr("Paused"))
			end
		end
		conSec:AddToggle({ Name = "Capture console", Description = "Live copy of the game's output (print / warn / errors)", Default = true, Flag = "editor.console", Callback = capture })
		conSec:AddButtons({
			{ Name = "Clear console", Icon = "trash-2", Callback = function()
				con:Clear()
			end },
			{ Name = "Open Roblox console", Callback = function()
				local ok = pcall(function()
					game:GetService("StarterGui"):SetCore("DevConsoleVisible", true)
				end)
				if not ok then
					win:Notify({ Title = "Console", Text = "Could not open the Roblox console. Press F9 instead.", Type = "warn", Duration = 3 })
				end
			end },
			{ Name = "Copy console", Icon = "copy", Callback = function()
				H.copyNotify(con:GetLog(), "Console copied")
			end },
		})
		out.console = con
		out.captureConsole = capture
		capture(true)
		loadActive()

		function out.openInEditor(title, code)
			addScript(title, code)
			loadActive()
			persist()
			editTab:Select()
		end
		out.scripts = function()
			return scripts
		end
		out.editor, out.terminal, out.run, out.select = editor, term, run, selectScript
		out.active = function()
			return active
		end

		------------------------------------------------ scripts (search) tab
		local state = { q = "", page = 1, source = "All", pages = nil, more = false, busy = false, f = { price = "Any" } }
		local names = { "All" }
		for _, p in ipairs(ScriptKit.Providers) do
			names[#names + 1] = p.name
		end
		local sSec = scriptsTab:AddSection({ Title = "Script search", Icon = "search" })
		sSec:AddDropdown({ Name = "Source", Options = names, Default = "All", Flag = "scripts.source", Callback = function(v)
			state.source = v
		end })
		local qIn = sSec:AddInput({ Name = "Search", Placeholder = "script or game name (empty = latest)", Flag = "scripts.query", Callback = function(v)
			state.q = v or ""
		end })
		local status = sSec:AddLabel("Loading latest scripts...", "muted")
		local fSec = scriptsTab:AddSection({ Title = "Filters", Icon = "eye" })
		local function flt(key, name, desc)
			fSec:AddToggle({ Name = name, Description = desc, Default = false, Flag = "scripts.f." .. key, Callback = function(v)
				state.f[key] = v
			end })
		end
		flt("strict", "Strict search", "Every word must match the title or game name")
		flt("universal", "Universal", "Works in any game")
		flt("keyless", "Keyless", "No key system")
		flt("verified", "Verified", "Verified scripts / authors only")
		flt("mobile", "Mobile friendly", "Hide scripts marked as not mobile ready")
		flt("unpatched", "Unpatched", "Hide patched scripts")
		fSec:AddSegmented({ Name = "Price", Options = { "Any", "Free", "Premium" }, Default = "Any", Flag = "scripts.f.price", Callback = function(v)
			state.f.price = v
		end })

		local rSec = scriptsTab:AddSection({ Title = "Results", Icon = "globe" })
		local holder = rSec:AddCustom(1)
		holder.Size = UDim2.new(1, 0, 0, 0)
		holder.AutomaticSize = Enum.AutomaticSize.Y
		list(holder, 8)

		local thumbSlots = 0
		local function loadThumb(item, img, letter)
			if not item.thumb then
				return
			end
			task.spawn(function()
				while thumbSlots >= 4 do
					task.wait(0.15)
				end
				thumbSlots = thumbSlots + 1
				local asset = C.resolveImage(item.thumb, win.configDir .. "/thumbs")
				thumbSlots = thumbSlots - 1
				if asset and img.Parent then
					img.Image = asset
					C.tween(img, { ImageTransparency = 0 }, 0.25)
					letter.Visible = false
				end
			end)
		end

		local function badge(text, col)
			return '<font color="' .. col .. '">' .. C.escapeRich(text) .. "</font>"
		end

		local function fullText(item)
			local parts = {}
			if item.desc and item.desc ~= "" then
				parts[#parts + 1] = item.desc
			end
			local extra = {}
			if item.likes and item.likes > 0 then extra[#extra + 1] = item.likes .. " likes" end
			if item.author then extra[#extra + 1] = "by " .. item.author end
			if type(item.tags) == "table" and #item.tags > 0 then extra[#extra + 1] = "tags: " .. table.concat(item.tags, ", ") end
			if #extra > 0 then parts[#parts + 1] = table.concat(extra, "  ·  ") end
			if #parts == 0 then
				return "No description available."
			end
			return table.concat(parts, "\n")
		end

		local detailQueue, detailBusy = {}, 0
		local function ensureDetail(item, done)
			local p = ScriptKit.provider(item.source)
			if item.detailed or not (p and p.detail) then
				done(true)
				return
			end
			if item.detailWait then
				item.detailWait[#item.detailWait + 1] = done
				return
			end
			item.detailWait = { done }
			task.spawn(function()
				local ok = p:detail(item)
				item.detailed = true
				local w = item.detailWait
				item.detailWait = nil
				for _, f in ipairs(w) do
					f(ok)
				end
			end)
		end

		local function makeCard(item, order)
			local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order, ClipsDescendants = true, Parent = holder })
			corner(card, 10)
			C.bind(card, "BackgroundColor3", "surface2")
			C.hair(card)
			pad(card, 86, 8, 8, 8)
			local box = new("Frame", { Position = UDim2.fromOffset(-78, 0), Size = UDim2.fromOffset(68, 68), ClipsDescendants = true, Parent = card })
			corner(box, 9)
			C.bind(box, "BackgroundColor3", "surface3")
			local letter = new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = string.upper(string.sub(item.title, 1, 1)), TextSize = 26, Font = Enum.Font.GothamBold, Parent = box })
			C.bind(letter, "TextColor3", "dim")
			local img = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = "", Parent = box })
			loadThumb(item, img, letter)

			local col = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = card })
			list(col, 3)
			C.label(col, item.title, 13, "text", { Size = UDim2.new(1, 0, 0, 18), Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd, NoTr = true, LayoutOrder = 1 })
			local meta = { item.source }
			if item.game then
				meta[#meta + 1] = item.game
			end
			meta[#meta + 1] = tostring(item.views) .. " views"
			C.label(col, table.concat(meta, "  ·  "), 11, "muted", { Size = UDim2.new(1, 0, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, NoTr = true, LayoutOrder = 2 })
			local b = {}
			if item.verified then b[#b + 1] = badge("Verified", "#4ADE9B") end
			if item.key then b[#b + 1] = badge("Key", "#FFC857") else b[#b + 1] = badge("Keyless", "#7DD3FC") end
			if item.patched then b[#b + 1] = badge("Patched", "#FF6B7D") end
			if item.universal then b[#b + 1] = badge("Universal", "#6AB0FF") end
			if item.mobile then b[#b + 1] = badge("Mobile", "#C084FC") end
			if item.paid then b[#b + 1] = badge("Premium", "#FF9F5A") end
			C.label(col, table.concat(b, "   "), 11, "text", { Size = UDim2.new(1, 0, 0, 14), RichText = true, NoTr = true, LayoutOrder = 3 })
			local desc = C.label(col, "", 11, "dim", { Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextTruncate = Enum.TextTruncate.AtEnd, NoTr = true, LayoutOrder = 4 })
			local expanded = false
			local function collapsedText()
				local d = item.desc
				return (d and d ~= "") and d or ""
			end
			local function setDesc(open)
				local text = open and fullText(item) or collapsedText()
				desc.Text = text
				local target = 0
				if text ~= "" then
					local bh = desc.TextBounds and desc.TextBounds.Y or 0
					target = open and math.max(28, bh + 2) or math.min(28, math.max(14, bh))
				end
				desc.TextTruncate = open and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd
				C.tween(desc, { Size = UDim2.new(1, 0, 0, target) }, 0.22)
			end
			setDesc(false)
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 5, Parent = col })
			local rl = list(row, 6, Enum.FillDirection.Horizontal)
			rl.VerticalAlignment = Enum.VerticalAlignment.Bottom
			mini(row, "Script", 1, function()
				win:Notify({ Title = "Fetching script", Text = item.title, Duration = 1.6 })
				local code, err = ScriptKit.getCode(item)
				if not code then
					win:Notify({ Title = "Could not get the script", Text = tostring(err), Type = "bad", Duration = 4 })
					return
				end
				out.openInEditor(item.title, code)
			end, true)
			mini(row, "Run", 2, function()
				local code, err = ScriptKit.getCode(item)
				if not code then
					win:Notify({ Title = "Could not get the script", Text = tostring(err), Type = "bad", Duration = 4 })
					return
				end
				out.openInEditor(item.title, code)
				out.run("run")
			end)
			mini(row, "Loadstring", 3, function()
				H.copyNotify(ScriptKit.loadstringOf(item) or "", "Loadstring copied")
			end)
			local moreLbl
			local _
			_, moreLbl = mini(row, "Show more", 4, function()
				if expanded then
					expanded = false
					moreLbl.Text = C.tr("Show more")
					setDesc(false)
					return
				end
				expanded = true
				moreLbl.Text = C.tr("Show less")
				setDesc(true)
				if not item.detailed then
					desc.Text = C.tr("Loading...")
					ensureDetail(item, function()
						if expanded and desc.Parent then
							setDesc(true)
						end
					end)
				end
			end)
			moreLbl.Text = C.tr("Show more")
			item._card = card
			return card
		end
		out.makeCard = makeCard

		local function clearCards()
			for _, c in ipairs(holder:GetChildren()) do
				if c:IsA("Frame") then
					c:Destroy()
				end
			end
		end

		local function search(page)
			if state.busy then
				return
			end
			state.busy = true
			state.page = page or 1
			status:Set("Searching " .. state.source .. "...")
			local items, meta, errs = ScriptKit.searchAll(state.source, state.q, state.page, state.f)
			state.busy = false
			if not items then
				status:Set(tostring(meta))
				return
			end
			clearCards()
			-- cards appear in small batches so the UI stays smooth
			for i, it in ipairs(items) do
				makeCard(it, i)
				if i % 5 == 0 then
					task.wait()
				end
			end
			state.pages, state.more = meta.pages, meta.more
			local note = (errs and #errs > 0) and ("  ·  " .. #errs .. " source failed") or ""
			status:Set(string.format("%s  ·  page %d%s  ·  %d results%s", state.source, state.page, state.pages and (" / " .. state.pages) or "", #items, note))
			out.lastItems = items
			-- warm the description cache for the first few results, two at a time
			task.spawn(function()
				for i = 1, math.min(6, #items) do
					if items[i].detailed == nil and items[i].source == "ScriptBlox" then
						ensureDetail(items[i], function() end)
						task.wait(0.35)
					end
				end
			end)
		end
		out.search = search
		out.state = state
		out.ensureDetail = ensureDetail
		sSec:AddButtons({
			{ Name = "Search", Icon = "search", Style = "primary", Callback = function()
				state.q = qIn:Get() or ""
				search(1)
			end },
			{ Name = "This game", Icon = "globe", Callback = function()
				local g = H.gameName and H.gameName() or nil
				if not g or g == "" then
					win:Notify({ Title = "Game name not ready", Text = "Try again in a moment.", Type = "warn", Duration = 2 })
					return
				end
				state.q = g
				qIn:Set(g, true)
				search(1)
			end },
			{ Name = "Latest", Icon = "refresh-cw", Callback = function()
				state.q = ""
				qIn:Set("", true)
				search(1)
			end },
		})
		rSec:AddButtons({
			{ Name = "Previous page", Callback = function()
				if state.page > 1 then
					search(state.page - 1)
				end
			end },
			{ Name = "Next page", Callback = function()
				if state.more then
					search(state.page + 1)
				end
			end },
		})
		sSec:AddLabel("Sources: ScriptBlox (verified API) and RScripts (host assumed). RoScripts and Haxhell have no public API, so they are listed but unavailable.", "dim")

		-- load the latest scripts the first time the tab is shown
		local loaded = false
		C.addTicker(function()
			if win._dead then
				return false
			end
			if not loaded and win.activeTab == scriptsTab then
				loaded = true
				task.spawn(search, 1)
				return false
			end
			return true
		end)
		return out
	end
end

--[[ Chiaro Hub VFX kit — real particle effects (fire, smoke, sparkles, aura, embers, snow, electric, trail, glow) on your own character.
     Purely cosmetic and client-side: only you see them. Built from Roblox's own Fire / Smoke / Sparkles / ParticleEmitter / Trail / PointLight classes, no asset ids. ]]
local VfxKit = {}
do
	local NAME = "ChiaroVFX"

	local function ns(...)
		local pts = {}
		local a = { ... }
		for i = 1, #a, 2 do
			pts[#pts + 1] = NumberSequenceKeypoint.new(a[i], a[i + 1])
		end
		return NumberSequence.new(pts)
	end
	local function cs2(c1, c2)
		return ColorSequence.new(c1, c2)
	end
	local function set(inst, props)
		for k, v in pairs(props) do
			pcall(function()
				inst[k] = v
			end)
		end
	end

	VfxKit.Presets = {
		Inferno = { Color3.fromRGB(255, 150, 40), Color3.fromRGB(255, 50, 20) },
		Frost = { Color3.fromRGB(170, 230, 255), Color3.fromRGB(90, 130, 255) },
		Toxic = { Color3.fromRGB(150, 255, 90), Color3.fromRGB(20, 170, 80) },
		Royal = { Color3.fromRGB(210, 150, 255), Color3.fromRGB(90, 60, 230) },
		Sunset = { Color3.fromRGB(255, 190, 100), Color3.fromRGB(255, 70, 150) },
		Void = { Color3.fromRGB(130, 100, 255), Color3.fromRGB(20, 0, 60) },
		Ghost = { Color3.fromRGB(240, 250, 255), Color3.fromRGB(150, 170, 200) },
	}
	VfxKit.PresetOrder = { "Inferno", "Frost", "Toxic", "Royal", "Sunset", "Void", "Ghost" }

	--- each def: make(root, st) -> list of instances ; apply(list, st) re-colours / re-sizes live
	local function emitter(root, props)
		local e = Instance.new("ParticleEmitter")
		e.Name = NAME
		set(e, props)
		e.Parent = root
		return e
	end

	VfxKit.Defs = {
		{
			key = "fire", name = "Flames", desc = "Real Fire object wrapped around you",
			make = function(root)
				local f = Instance.new("Fire")
				f.Name = NAME
				f.Parent = root
				return { f }
			end,
			apply = function(l, st)
				set(l[1], { Size = 4 * st.size + 1, Heat = 8, Color = st.c1, SecondaryColor = st.c2 })
			end,
		},
		{
			key = "smoke", name = "Smoke", desc = "Soft rising smoke",
			make = function(root)
				local s = Instance.new("Smoke")
				s.Name = NAME
				s.Parent = root
				return { s }
			end,
			apply = function(l, st)
				set(l[1], { Size = 3 * st.size + 1, Opacity = 0.35 + 0.15 * st.rate, RiseVelocity = 3 + st.rate, Color = st.c2 })
			end,
		},
		{
			key = "sparkles", name = "Sparkles", desc = "Glittering sparkles",
			make = function(root)
				local s = Instance.new("Sparkles")
				s.Name = NAME
				s.Parent = root
				return { s }
			end,
			apply = function(l, st)
				set(l[1], { SparkleColor = st.c1 })
			end,
		},
		{
			key = "aura", name = "Aura", desc = "Glowing energy rising off the body",
			make = function(root)
				local wisps = emitter(root, { Lifetime = NumberRange.new(1, 1.7), Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(35, 35), Acceleration = Vector3.new(0, 2.5, 0), LightEmission = 1, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), Transparency = ns(0, 1, 0.2, 0.35, 1, 1) })
				local core = emitter(root, { Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(180, 180), LightEmission = 1, Transparency = ns(0, 0.6, 0.5, 0.75, 1, 1) })
				return { wisps, core }
			end,
			apply = function(l, st)
				set(l[1], { Rate = 26 * st.rate, Size = ns(0, 0.6 * st.size, 0.5, 1.5 * st.size, 1, 0), Color = cs2(st.c1, st.c2) })
				set(l[2], { Rate = 10 * st.rate, Size = ns(0, 3.2 * st.size, 1, 4.2 * st.size), Color = cs2(st.c2, st.c2) })
			end,
		},
		{
			key = "embers", name = "Embers", desc = "Hot sparks drifting upward",
			make = function(root)
				return { emitter(root, { Lifetime = NumberRange.new(1.4, 2.6), Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(28, 28), Acceleration = Vector3.new(0, 5, 0), Drag = 1.2, LightEmission = 1, Transparency = ns(0, 0, 0.7, 0.2, 1, 1) }) }
			end,
			apply = function(l, st)
				set(l[1], { Rate = 16 * st.rate, Size = ns(0, 0.22 * st.size, 1, 0), Color = cs2(st.c1, st.c2) })
			end,
		},
		{
			key = "electric", name = "Electric", desc = "Fast crackling sparks around you",
			make = function(root)
				return { emitter(root, { Lifetime = NumberRange.new(0.12, 0.3), Speed = NumberRange.new(10, 20), SpreadAngle = Vector2.new(180, 180), LightEmission = 1, Transparency = ns(0, 0, 1, 1) }) }
			end,
			apply = function(l, st)
				set(l[1], { Rate = 30 * st.rate, Size = ns(0, 0.3 * st.size, 1, 0), Color = cs2(st.c1, st.c2) })
			end,
		},
		{
			key = "snow", name = "Snowfall", desc = "A little snow cloud following you",
			make = function(root)
				local a = Instance.new("Attachment")
				a.Name = NAME
				a.Position = Vector3.new(0, 9, 0)
				a.Parent = root
				local e = emitter(a, { EmissionDirection = Enum.NormalId.Bottom, Lifetime = NumberRange.new(4, 6), Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, -3, 0), LightEmission = 0.4, Transparency = ns(0, 0.1, 1, 0.1) })
				return { e, a }
			end,
			apply = function(l, st)
				set(l[1], { Rate = 30 * st.rate, Size = ns(0, 0.3 * st.size, 1, 0.3 * st.size), Color = cs2(st.c1, st.c1) })
			end,
		},
		{
			key = "fireflies", name = "Fireflies", desc = "Tiny lights drifting and twinkling around you",
			make = function(root)
				return { emitter(root, { Lifetime = NumberRange.new(3, 5), Speed = NumberRange.new(0.8, 2), SpreadAngle = Vector2.new(180, 180), Drag = 0.6, LightEmission = 1, Transparency = ns(0, 1, 0.2, 0.1, 0.5, 0.6, 0.8, 0.1, 1, 1) }) }
			end,
			apply = function(l, st)
				set(l[1], { Rate = 7 * st.rate, Size = ns(0, 0.28 * st.size, 1, 0.28 * st.size), Color = cs2(st.c1, st.c2) })
			end,
		},
		{
			key = "starfall", name = "Starfall", desc = "Bright stars raining down above you",
			make = function(root)
				local a = Instance.new("Attachment")
				a.Name = NAME
				a.Position = Vector3.new(0, 11, 0)
				a.Parent = root
				return { emitter(a, { EmissionDirection = Enum.NormalId.Bottom, Lifetime = NumberRange.new(1.6, 2.6), Speed = NumberRange.new(7, 12), SpreadAngle = Vector2.new(45, 45), LightEmission = 1, Transparency = ns(0, 1, 0.15, 0, 0.8, 0.2, 1, 1) }), a }
			end,
			apply = function(l, st)
				set(l[1], { Rate = 14 * st.rate, Size = ns(0, 0.5 * st.size, 1, 0.1), Color = cs2(st.c1, st.c2) })
			end,
		},
		{
			key = "rain", name = "Rain cloud", desc = "Streaks of rain falling around you",
			make = function(root)
				local a = Instance.new("Attachment")
				a.Name = NAME
				a.Position = Vector3.new(0, 12, 0)
				a.Parent = root
				return { emitter(a, { EmissionDirection = Enum.NormalId.Bottom, Orientation = Enum.ParticleOrientation.VelocityParallel, Lifetime = NumberRange.new(0.8, 1.1), Speed = NumberRange.new(40, 55), SpreadAngle = Vector2.new(25, 25), LightEmission = 0.3, Transparency = ns(0, 0.4, 1, 0.5), Squash = ns(0, -2.5, 1, -2.5) }), a }
			end,
			apply = function(l, st)
				set(l[1], { Rate = 60 * st.rate, Size = ns(0, 0.18 * st.size, 1, 0.18 * st.size), Color = cs2(st.c1, st.c1) })
			end,
		},
		{
			key = "mist", name = "Dark mist", desc = "Heavy shadowy fog pooling at your feet",
			make = function(root)
				local a = Instance.new("Attachment")
				a.Name = NAME
				a.Position = Vector3.new(0, -2.5, 0)
				a.Parent = root
				return { emitter(a, { Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(0.5, 2), SpreadAngle = Vector2.new(80, 80), Acceleration = Vector3.new(0, 0.8, 0), LightEmission = 0, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20), Transparency = ns(0, 1, 0.25, 0.5, 1, 1) }), a }
			end,
			apply = function(l, st)
				local dark = st.c2:Lerp(Color3.new(0, 0, 0), 0.55)
				set(l[1], { Rate = 9 * st.rate, Size = ns(0, 2 * st.size, 1, 5 * st.size), Color = cs2(dark, dark) })
			end,
		},
		{
			key = "dust", name = "Dust steps", desc = "Puffs of dust kicked up while you move",
			make = function(root)
				local a = Instance.new("Attachment")
				a.Name = NAME
				a.Position = Vector3.new(0, -2.8, 0)
				a.Parent = root
				return { emitter(a, { Rate = 0, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(70, 70), Acceleration = Vector3.new(0, 1.5, 0), LightEmission = 0.1, Rotation = NumberRange.new(0, 360), Transparency = ns(0, 0.6, 1, 1) }), a }
			end,
			apply = function(l, st)
				set(l[1], { Size = ns(0, 0.6 * st.size, 1, 2.2 * st.size), Color = cs2(st.c2:Lerp(Color3.fromRGB(190, 175, 155), 0.6), st.c2:Lerp(Color3.fromRGB(190, 175, 155), 0.6)) })
			end,
			live = function(l, st, root)
				local ok, v = pcall(function()
					return root.AssemblyLinearVelocity.Magnitude
				end)
				set(l[1], { Rate = (ok and v and v > 3) and math.min(40, v * 1.2) * st.rate or 0 })
			end,
		},
		{
			key = "trail", name = "Light trail", desc = "Glowing ribbon behind you",
			make = function(root)
				local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
				a0.Name, a1.Name = NAME, NAME
				a0.Position, a1.Position = Vector3.new(0, 1.2, 0), Vector3.new(0, -1.2, 0)
				a0.Parent, a1.Parent = root, root
				local t = Instance.new("Trail")
				t.Name = NAME
				t.Attachment0, t.Attachment1 = a0, a1
				t.Parent = root
				return { t, a0, a1 }
			end,
			apply = function(l, st)
				set(l[1], { Color = cs2(st.c1, st.c2), Lifetime = 0.35 + 0.15 * st.size, LightEmission = 1, MinLength = 0.05, Transparency = ns(0, 0.1, 1, 1), WidthScale = ns(0, 1, 1, 0) })
			end,
		},
		{
			key = "glow", name = "Glow", desc = "Soft coloured light around you",
			make = function(root)
				local p = Instance.new("PointLight")
				p.Name = NAME
				p.Parent = root
				return { p }
			end,
			apply = function(l, st)
				set(l[1], { Color = st.c1, Range = 10 + 6 * st.size, Brightness = 0.8 + 0.8 * st.rate })
			end,
		},
	}

	------------------------------------------------------------------ auras
	-- Auras are layered: particle emitters + a PointLight + billboards drawn from plain Frames (no asset ids),
	-- animated every frame (orbits with pseudo depth, bobbing, pulsing, flapping).
	local TAU = math.pi * 2
	local function en(enumName, item)
		local ok, v = pcall(function()
			return Enum[enumName][item]
		end)
		return ok and v or nil
	end
	local function shade(c, k)
		return Color3.new(c.R * k, c.G * k, c.B * k)
	end
	local WHITE = Color3.new(1, 1, 1)

	local function box(parent, props)
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		set(f, props)
		f.Parent = parent
		return f
	end
	local function round(f, r)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(r or 0.5, 0)
		c.Parent = f
		return f
	end
	local function gradient(f, rot, seq, tr)
		local g = Instance.new("UIGradient")
		g.Rotation = rot or 90
		if seq then
			g.Color = seq
		end
		if tr then
			g.Transparency = tr
		end
		g.Parent = f
		return g
	end
	local function outline(f, th, tr)
		local s = Instance.new("UIStroke")
		s.Thickness = th
		s.Transparency = tr or 0.35
		s.Parent = f
		return s
	end
	local function blade(f, cx, cy, deg, len)
		local r = math.rad(deg)
		f.Position = UDim2.fromScale(cx + math.sin(r) * len / 2, cy - math.cos(r) * len / 2)
		f.Rotation = deg
		f.Size = UDim2.new(f.Size.X.Scale, 0, len, 0)
	end

	--- one aura = one rig: collects instances, recolour callbacks and per-frame animators
	local function rig(root)
		local R = { list = {}, paints = {}, sizes = {}, anims = {}, lights = {} }
		function R.add(i)
			R.list[#R.list + 1] = i
			return i
		end
		function R.tint(inst, prop, which, k)
			R.paints[#R.paints + 1] = function(c1, c2)
				local c = (which == "c1" and c1) or (which == "c2" and c2) or WHITE
				if k then
					c = c:Lerp(WHITE, k)
				end
				inst[prop] = c
			end
		end
		function R.tintSeq(grad, fn)
			R.paints[#R.paints + 1] = function(c1, c2)
				grad.Color = fn(c1, c2)
			end
		end
		function R.att(x, y, z)
			local a = Instance.new("Attachment")
			a.Name = NAME
			a.Position = Vector3.new(x, y, z)
			a.Parent = root
			return R.add(a)
		end
		--- o: rate, life{a,b}, speed{a,b}, spread(V2), accel(V3), light, trans(NS), size(fn sz->NS), col(fn c1,c2->CS), rot{a,b}, spin{a,b}, drag, orient, shape, style, tex
		function R.emit(parent, o)
			local e = Instance.new("ParticleEmitter")
			e.Name = NAME
			set(e, {
				Rate = o.rate or 10,
				Lifetime = NumberRange.new(o.life[1], o.life[2]),
				Speed = NumberRange.new(o.speed[1], o.speed[2]),
				SpreadAngle = o.spread or Vector2.new(0, 0),
				Acceleration = o.accel or Vector3.new(0, 0, 0),
				LightEmission = o.light or 0,
				Transparency = o.trans or ns(0, 0.2, 1, 1),
				Rotation = NumberRange.new((o.rot or { 0, 360 })[1], (o.rot or { 0, 360 })[2]),
				RotSpeed = NumberRange.new((o.spin or { -30, 30 })[1], (o.spin or { -30, 30 })[2]),
				Drag = o.drag or 0,
			})
			if o.orient then
				set(e, { Orientation = en("ParticleOrientation", o.orient) })
			end
			if o.shape then
				set(e, { Shape = en("ParticleEmitterShape", o.shape), ShapeStyle = en("ParticleEmitterShapeStyle", o.style or "Volume") })
			end
			if o.tex then
				set(e, { Texture = o.tex })
			end
			e.Parent = parent
			local base = o.rate or 10
			R.sizes[#R.sizes + 1] = function(sz, rt)
				e.Rate = base * rt
				e.Size = o.size(sz)
			end
			R.paints[#R.paints + 1] = function(c1, c2)
				e.Color = o.col(c1, c2)
			end
			return e
		end
		function R.ring(n, radius, y, o)
			local o2 = {}
			for k, v in pairs(o) do
				o2[k] = v
			end
			o2.rate = (o.rate or 10) / n
			for i = 1, n do
				local a = (i - 1) / n * TAU
				R.emit(R.att(math.cos(a) * radius, y, math.sin(a) * radius), o2)
			end
		end
		function R.light(color, range, bright)
			local p = Instance.new("PointLight")
			p.Name = NAME
			p.Parent = root
			R.add(p)
			R.lights[#R.lights + 1] = { p = p, range = range, bright = bright }
			R.paints[#R.paints + 1] = function(c1, c2)
				p.Color = color(c1, c2)
			end
			return p
		end
		--- square billboard S studs wide, centred `off` studs above the root. at(x,y) takes studs relative to the root.
		function R.board(S, off)
			local g = Instance.new("BillboardGui")
			g.Name = NAME
			set(g, { Adornee = root, Size = UDim2.fromScale(S, S), StudsOffset = Vector3.new(0, off, 0), AlwaysOnTop = false, LightInfluence = 0, ResetOnSpawn = false, Active = false })
			g.Parent = root
			R.add(g)
			local B = { gui = g, S = S, off = off }
			function B.at(x, y)
				return UDim2.fromScale(0.5 + x / S, 0.5 - (y - off) / S)
			end
			function B.u(w)
				return w / S
			end
			function B.y(y)
				return 0.5 - (y - off) / S
			end
			R.sizes[#R.sizes + 1] = function(sz)
				g.Size = UDim2.fromScale(S * sz, S * sz)
				g.StudsOffset = Vector3.new(0, off * sz, 0)
			end
			return B
		end
		--- sprites circling a point with fake depth (far = smaller, behind)
		function R.orbit(parent, n, make, o)
			local items = {}
			for i = 1, n do
				local h = make(i)
				h.AnchorPoint = Vector2.new(0.5, 0.5)
				local us = Instance.new("UIScale")
				us.Parent = h
				h.Parent = parent
				items[i] = { h = h, us = us }
			end
			R.anims[#R.anims + 1] = function(t)
				local tl = o.tilt or 0
				for i, it in ipairs(items) do
					local a = t * o.speed + (i - 1) / n * TAU + (o.phase or 0)
					local x, y = math.cos(a) * o.rx, math.sin(a) * o.ry
					it.h.Position = UDim2.fromScale(o.cx + x * math.cos(tl) - y * math.sin(tl), o.cy + x * math.sin(tl) + y * math.cos(tl))
					local depth = math.sin(a)
					it.us.Scale = 0.78 + 0.22 * depth
					it.h.ZIndex = depth > 0 and 5 or 1
					if o.spin then
						it.h.Rotation = (o.rot or 0) + t * o.spin
					elseif o.faceOut then
						it.h.Rotation = math.deg(a) + (o.rot or 0)
					end
				end
			end
		end
		function R.finish()
			local list = R.list
			list.recolor = function(st)
				for _, f in ipairs(R.paints) do
					f(st.a1, st.a2)
				end
				for _, f in ipairs(R.sizes) do
					f(st.size, st.rate)
				end
			end
			list.anim = function(t, dt, st)
				for _, f in ipairs(R.anims) do
					f(t, dt, st)
				end
			end
			list.R = R
			return list
		end
		return R
	end

	-- drawn sprites ---------------------------------------------------------
	local function shard(R, s)
		local f = box(nil, { Size = UDim2.fromScale(s * 0.3, s) })
		round(f, 0.5)
		R.tint(f, "BackgroundColor3", "c1")
		gradient(f, 90, nil, NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) }))
		return f
	end
	local function diamond(R, s, which)
		local f = box(nil, { Size = UDim2.fromScale(s, s), BackgroundTransparency = 1 })
		local d = box(f, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.62, 0.62), Rotation = 45 })
		R.tint(d, "BackgroundColor3", which or "c1", 0.35)
		gradient(d, 45, ColorSequence.new(WHITE, Color3.fromRGB(150, 190, 255)))
		local core = box(f, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.18, 0.18), BackgroundColor3 = WHITE })
		round(core, 0.5)
		return f
	end
	local function sparkle(R, s, which)
		local f = box(nil, { Size = UDim2.fromScale(s, s), BackgroundTransparency = 1 })
		for i, spec in ipairs({ { 1, 0.13, 0 }, { 1, 0.13, 90 }, { 0.6, 0.09, 45 }, { 0.6, 0.09, 135 } }) do
			local b = box(f, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(spec[1], spec[2]), Rotation = spec[3], ZIndex = 1 })
			round(b, 0.5)
			R.tint(b, "BackgroundColor3", which or "c2", i > 2 and 0.2 or 0.55)
		end
		local c = box(f, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.2, 0.2), BackgroundColor3 = WHITE, ZIndex = 2 })
		round(c, 0.5)
		return f
	end
	local function bone(R, s)
		local f = box(nil, { Size = UDim2.fromScale(s, s * 0.34), BackgroundTransparency = 1 })
		local shaft = box(f, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.74, 0.34), BackgroundColor3 = Color3.fromRGB(238, 244, 248) })
		round(shaft, 0.5)
		for _, p in ipairs({ { 0.12, 0.2 }, { 0.12, 0.8 }, { 0.88, 0.2 }, { 0.88, 0.8 } }) do
			local k = box(f, { Position = UDim2.fromScale(p[1], p[2]), Size = UDim2.fromScale(0.2, 0.5), BackgroundColor3 = Color3.fromRGB(238, 244, 248) })
			round(k, 0.5)
		end
		R.tint(shaft, "BackgroundColor3", "c2", 0.55)
		return f
	end
	local function flameSprite(R, w, h)
		local f = box(nil, { Size = UDim2.fromScale(w, h), BackgroundColor3 = WHITE })
		round(f, 0.5)
		local g = gradient(f, 90, nil, NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.25), NumberSequenceKeypoint.new(1, 0) }))
		R.tintSeq(g, function(c1, c2)
			return ColorSequence.new(c1, c2)
		end)
		local inner = box(f, { Position = UDim2.fromScale(0.5, 0.72), Size = UDim2.fromScale(0.45, 0.5), BackgroundColor3 = Color3.fromRGB(255, 245, 210), BackgroundTransparency = 0.25 })
		round(inner, 0.5)
		return f
	end
	local function skull(R, parent, pos, s, eyeKey)
		local h = box(parent, { Position = pos, Size = UDim2.fromScale(s, s), BackgroundTransparency = 1 })
		local bone1, bone2 = Color3.fromRGB(240, 236, 228), Color3.fromRGB(168, 160, 170)
		local jaw = round(box(h, { Position = UDim2.fromScale(0.5, 0.8), Size = UDim2.fromScale(0.5, 0.3), BackgroundColor3 = Color3.fromRGB(226, 222, 214), ZIndex = 1 }), 0.25)
		local cran = round(box(h, { Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.86, 0.76), BackgroundColor3 = WHITE, ZIndex = 2 }), 0.5)
		gradient(cran, 90, ColorSequence.new(bone1, bone2))
		outline(cran, 1.5, 0.2).Color = Color3.fromRGB(20, 14, 26)
		for i = 1, 4 do
			local t = box(jaw, { Position = UDim2.fromScale(0.14 + i * 0.145, 0.5), Size = UDim2.fromScale(0.035, 0.8), BackgroundColor3 = Color3.fromRGB(40, 30, 48) })
			t.ZIndex = 2
		end
		local eyes = {}
		for _, dx in ipairs({ -0.2, 0.2 }) do
			local sock = round(box(h, { Position = UDim2.fromScale(0.5 + dx, 0.46), Size = UDim2.fromScale(0.25, 0.28), BackgroundColor3 = Color3.fromRGB(12, 8, 18), ZIndex = 3 }), 0.5)
			local rim = outline(sock, 2, 0.45)
			R.tint(rim, "Color", eyeKey or "c2")
			local glow = round(box(sock, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.45, 0.45), ZIndex = 4 }), 0.5)
			R.tint(glow, "BackgroundColor3", eyeKey or "c2", 0.1)
			eyes[#eyes + 1] = glow
		end
		local nose = box(h, { Position = UDim2.fromScale(0.5, 0.65), Size = UDim2.fromScale(0.09, 0.09), Rotation = 45, BackgroundColor3 = Color3.fromRGB(30, 22, 38), ZIndex = 3 })
		return h, eyes, nose
	end
	local function cloud(R, parent, pos, w)
		local h = box(parent, { Position = pos, Size = UDim2.fromScale(w, w * 0.5), BackgroundTransparency = 1 })
		for _, p in ipairs({ { 0.3, 0.6, 0.5, 0.7 }, { 0.55, 0.45, 0.55, 0.85 }, { 0.75, 0.62, 0.42, 0.6 }, { 0.5, 0.7, 0.9, 0.5 } }) do
			local b = round(box(h, { Position = UDim2.fromScale(p[1], p[2]), Size = UDim2.fromScale(p[3], p[4]), BackgroundColor3 = WHITE }), 0.5)
			gradient(b, 90, ColorSequence.new(Color3.fromRGB(96, 104, 128), Color3.fromRGB(38, 42, 58)))
		end
		return h
	end

	-- emitter recipes --------------------------------------------------------
	local function sizeFn(a, b, c)
		return function(sz)
			return ns(0, a * sz, 0.4, b * sz, 1, (c or 0) * sz)
		end
	end
	local function fadeCol(k)
		return function(c1, c2)
			return ColorSequence.new({ ColorSequenceKeypoint.new(0, c1:Lerp(WHITE, k or 0.2)), ColorSequenceKeypoint.new(0.5, c1), ColorSequenceKeypoint.new(1, c2) })
		end
	end
	local function darkCol(k)
		return function(c1, c2)
			return ColorSequence.new(shade(c1, k or 0.25), shade(c2, (k or 0.25) * 0.6))
		end
	end
	local FADE = ns(0, 1, 0.15, 0.2, 0.7, 0.5, 1, 1)
	local SOFT = ns(0, 1, 0.2, 0.7, 0.75, 0.82, 1, 1)

	local function mkReaper(root)
		local R = rig(root)
		local B = R.board(10, 1.5)
		local sk, eyes = skull(R, B.gui, B.at(0, 5.7), B.u(2.6), "c2")
		R.anims[#R.anims + 1] = function(t)
			sk.Position = B.at(0, 5.7 + math.sin(t * 1.6) * 0.3)
			sk.Rotation = math.sin(t * 1.1) * 4
			local p = 0.42 + 0.06 * math.sin(t * 5.5)
			for _, e in ipairs(eyes) do
				e.Size = UDim2.fromScale(p, p)
			end
		end
		R.orbit(B.gui, 5, function()
			return shard(R, B.u(1.3))
		end, { cx = 0.5, cy = B.y(0.7), rx = B.u(3.5), ry = B.u(1.2), speed = 0.9, tilt = -0.12, faceOut = true, rot = 90 })
		R.ring(4, 1.2, -2.6, { rate = 46, life = { 1.1, 1.7 }, speed = { 3, 6 }, spread = Vector2.new(14, 14), accel = Vector3.new(0, 2, 0), light = 0.8, trans = FADE, size = sizeFn(1.6, 2.5, 0), col = fadeCol(0.15), orient = nil })
		R.emit(R.att(0, 0.5, 0), { rate = 9, life = { 2.2, 3 }, speed = { 1.5, 3 }, spread = Vector2.new(40, 40), accel = Vector3.new(0, 0.9, 0), light = 1, trans = ns(0, 1, 0.2, 0.25, 0.8, 0.6, 1, 1), size = sizeFn(0.7, 1.3, 1.6), col = function(c1)
			return ColorSequence.new(Color3.fromRGB(235, 245, 255), c1)
		end })
		R.emit(R.att(0, -2.7, 0), { rate = 14, life = { 2.6, 3.6 }, speed = { 1, 2.2 }, spread = Vector2.new(80, 80), light = 0, trans = ns(0, 1, 0.2, 0.7, 1, 1), size = sizeFn(2.4, 4.5, 5.5), col = darkCol(0.18), drag = 1 })
		R.light(function(c1)
			return c1
		end, 14, 1.4)
		return R.finish()
	end

	local function mkJudgment(root)
		local R = rig(root)
		local B = R.board(10, 1.5)
		-- glowing eye flame beside the head
		local eye = box(B.gui, { Position = B.at(0.55, 3.2), Size = UDim2.fromScale(B.u(0.55), B.u(0.55)), BackgroundColor3 = WHITE })
		round(eye, 0.5)
		R.tint(eye, "BackgroundColor3", "c1", 0.3)
		local rim = outline(eye, 3, 0.3)
		R.tint(rim, "Color", "c1")
		local flames = {}
		for i = 1, 3 do
			local f = flameSprite(R, B.u(0.5), B.u(1.3))
			f.AnchorPoint = Vector2.new(0.5, 1)
			f.Parent = B.gui
			flames[i] = f
		end
		R.anims[#R.anims + 1] = function(t)
			for i, f in ipairs(flames) do
				local k = 1 + 0.35 * math.sin(t * (7 + i * 2.3) + i)
				f.Position = B.at(0.55 + (i - 2) * 0.28, 3.45)
				f.Size = UDim2.fromScale(B.u(0.5) * (1.1 - 0.15 * i), B.u(1.3) * k * (i == 2 and 1.25 or 0.9))
				f.Rotation = (i - 2) * 10 + math.sin(t * 6 + i) * 6
			end
			eye.Size = UDim2.fromScale(B.u(0.5) + 0.01 * math.sin(t * 4), B.u(0.5) + 0.01 * math.sin(t * 4))
		end
		R.orbit(B.gui, 6, function()
			return bone(R, B.u(1.5))
		end, { cx = 0.5, cy = B.y(0.8), rx = B.u(3.6), ry = B.u(1.3), speed = -0.8, tilt = 0.1, faceOut = true, rot = 90 })
		R.orbit(B.gui, 3, function()
			return bone(R, B.u(1.1))
		end, { cx = 0.5, cy = B.y(2.1), rx = B.u(2.4), ry = B.u(0.8), speed = 1.2, tilt = -0.18, spin = 140 })
		R.ring(4, 1.1, -2.6, { rate = 40, life = { 1, 1.6 }, speed = { 3, 6 }, spread = Vector2.new(12, 12), accel = Vector3.new(0, 2, 0), light = 1, trans = FADE, size = sizeFn(1.2, 2.2, 0), col = function(c1)
			return ColorSequence.new(Color3.fromRGB(235, 252, 255), c1)
		end })
		R.emit(R.att(0, 0.5, 0), { rate = 10, life = { 1.6, 2.4 }, speed = { 1, 3 }, spread = Vector2.new(60, 60), light = 1, trans = ns(0, 1, 0.2, 0.2, 1, 1), size = sizeFn(0.3, 0.45, 0), col = function(c1)
			return ColorSequence.new(WHITE, c1)
		end })
		R.light(function(c1)
			return c1
		end, 14, 1.3)
		return R.finish()
	end

	local function mkGalaxy(root)
		local R = rig(root)
		local B = R.board(11, 1.2)
		local rings = {}
		for i = 1, 3 do
			local r = round(box(B.gui, { Position = B.at(0, 0.8), Size = UDim2.fromScale(B.u(6.4 - i * 0.8), B.u(2.4)), BackgroundTransparency = 1 }), 0.5)
			local s = outline(r, 3 - i * 0.6, 0.35 + i * 0.1)
			R.tint(s, "Color", i == 2 and "c2" or "c1", 0.2)
			rings[i] = r
		end
		R.anims[#R.anims + 1] = function(t)
			for i, r in ipairs(rings) do
				r.Rotation = math.sin(t * 0.5 + i) * 18 + (i - 2) * 14
				r.Size = UDim2.fromScale(B.u(6.4 - i * 0.8), B.u(2.4 + 0.5 * math.sin(t * 0.9 + i)))
			end
		end
		R.orbit(B.gui, 7, function(i)
			return sparkle(R, B.u(0.9 - (i % 3) * 0.15), i % 2 == 0 and "c1" or "c2")
		end, { cx = 0.5, cy = B.y(0.8), rx = B.u(3.3), ry = B.u(1.1), speed = 0.7, tilt = 0.18, spin = 80 })
		R.orbit(B.gui, 5, function()
			return sparkle(R, B.u(0.55), "c2")
		end, { cx = 0.5, cy = B.y(1.5), rx = B.u(2.2), ry = B.u(0.9), speed = -1.1, tilt = -0.25, spin = -120 })
		R.emit(R.att(0, 0.2, 0), { rate = 12, life = { 3, 4.5 }, speed = { 0.5, 1.5 }, spread = Vector2.new(180, 180), light = 0.6, trans = ns(0, 1, 0.25, 0.65, 1, 1), size = sizeFn(3, 5, 6.5), col = function(c1, c2)
			return ColorSequence.new(c1, c2)
		end, drag = 1 })
		R.emit(R.att(0, 4.5, 0), { rate = 26, life = { 1.5, 2.2 }, speed = { 2, 5 }, spread = Vector2.new(40, 40), accel = Vector3.new(0, -3, 0), light = 1, trans = ns(0, 0, 0.7, 0.1, 1, 1), size = sizeFn(0.32, 0.22, 0), col = function(c1, c2)
			return ColorSequence.new(WHITE, c2)
		end, shape = "Disc" })
		R.light(function(c1, c2)
			return c1:Lerp(c2, 0.5)
		end, 16, 1.2)
		return R.finish()
	end

	local function mkCrown(root)
		local R = rig(root)
		local B = R.board(10, 1.5)
		local flames = {}
		for i = 1, 7 do
			local f = flameSprite(R, B.u(0.62), B.u(1.5))
			f.AnchorPoint = Vector2.new(0.5, 1)
			f.Parent = B.gui
			flames[i] = f
		end
		R.anims[#R.anims + 1] = function(t)
			for i, f in ipairs(flames) do
				local a = (i - 4) / 3 * 1.0
				local mid = 1 - math.abs(i - 4) / 5
				f.Position = B.at(math.sin(a) * 1.55, 3.45 + math.cos(a) * 0.5 - 0.5)
				local k = 1 + 0.3 * math.sin(t * (6 + i) + i * 1.7)
				f.Size = UDim2.fromScale(B.u(0.62), B.u(1.0 + 1.1 * mid) * k)
				f.Rotation = math.deg(a) * 0.8 + math.sin(t * 5 + i) * 5
			end
		end
		R.ring(5, 1.3, -2.6, { rate = 60, life = { 1, 1.6 }, speed = { 4, 8 }, spread = Vector2.new(14, 14), accel = Vector3.new(0, 3, 0), light = 1, trans = FADE, size = sizeFn(1.8, 3, 0), col = function(c1, c2)
			return ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 190)), ColorSequenceKeypoint.new(0.4, c1), ColorSequenceKeypoint.new(1, c2) })
		end })
		R.emit(R.att(0, 0, 0), { rate = 22, life = { 1.6, 2.8 }, speed = { 3, 8 }, spread = Vector2.new(50, 50), accel = Vector3.new(0, 6, 0), light = 1, trans = ns(0, 0, 0.7, 0.1, 1, 1), size = sizeFn(0.22, 0.14, 0), col = function(c1, c2)
			return ColorSequence.new(Color3.fromRGB(255, 235, 170), c2)
		end })
		R.emit(R.att(0, 3.4, 0), { rate = 12, life = { 1.4, 2 }, speed = { 1, 2 }, spread = Vector2.new(30, 30), accel = Vector3.new(0, 3, 0), light = 0, trans = ns(0, 0.9, 0.3, 0.6, 1, 1), size = sizeFn(1.2, 2.4, 3), col = darkCol(0.2) })
		R.light(function(c1)
			return c1
		end, 18, 1.8)
		R.anims[#R.anims + 1] = function(t)
			for _, L in ipairs(R.lights) do
				L.p.Brightness = L.bright * (0.8 + 0.25 * math.sin(t * 9) + 0.15 * math.sin(t * 23))
			end
		end
		return R.finish()
	end

	local function mkStorm(root)
		local R = rig(root)
		local B = R.board(11, 1.8)
		local clouds = {}
		for i, p in ipairs({ { -1.6, 5.4, 4 }, { 1.7, 5.6, 3.4 }, { 0, 6.3, 3.8 } }) do
			clouds[i] = cloud(R, B.gui, B.at(p[1], p[2]), B.u(p[3]))
		end
		local flash = round(box(B.gui, { Position = B.at(0, 5.7), Size = UDim2.fromScale(B.u(6), B.u(2.4)), BackgroundColor3 = WHITE, BackgroundTransparency = 1 }), 0.5)
		R.tint(flash, "BackgroundColor3", "c2", 0.4)
		local bolts = {}
		for i = 1, 3 do
			local h = box(nil, { Size = UDim2.fromScale(B.u(0.8), B.u(1.8)), BackgroundTransparency = 1 })
			for j, sp in ipairs({ { 0.62, 0.17, 14 }, { 0.4, 0.5, -26 }, { 0.58, 0.83, 16 } }) do
				local seg = box(h, { Position = UDim2.fromScale(sp[1], sp[2]), Size = UDim2.fromScale(0.16, 0.44), Rotation = sp[3] })
				R.tint(seg, "BackgroundColor3", "c2", 0.55)
			end
			bolts[i] = h
		end
		R.orbit(B.gui, 3, function(i)
			return bolts[i]
		end, { cx = 0.5, cy = B.y(0.9), rx = B.u(3.4), ry = B.u(1.1), speed = 0.8, tilt = 0.08 })
		local nextFlash, flashT = 0, 0
		R.anims[#R.anims + 1] = function(t, dt)
			for i, c in ipairs(clouds) do
				c.Position = B.at(({ -1.6, 1.7, 0 })[i] + math.sin(t * 0.6 + i) * 0.25, ({ 5.4, 5.6, 6.3 })[i] + math.sin(t * 0.9 + i * 2) * 0.1)
			end
			if t > nextFlash then
				nextFlash = t + 0.8 + math.random() * 2.4
				flashT = 1
			end
			flashT = math.max(0, flashT - dt * 5)
			flash.BackgroundTransparency = 1 - flashT * 0.55
			for i, b in ipairs(bolts) do
				b.Visible = (math.floor(t * 9 + i * 3) % 4) ~= 0
			end
			for _, L in ipairs(R.lights) do
				L.p.Brightness = L.bright * (0.6 + flashT * 2.2)
			end
		end
		R.emit(R.att(0, 6.2, 0), { rate = 90, life = { 0.8, 1.1 }, speed = { 28, 34 }, spread = Vector2.new(6, 6), accel = Vector3.new(0, -20, 0), light = 0.3, trans = ns(0, 0.5, 1, 0.5), size = function(sz)
			return ns(0, 0.12 * sz, 1, 0.12 * sz)
		end, col = function(c1)
			return ColorSequence.new(c1:Lerp(WHITE, 0.4), c1)
		end, orient = "VelocityParallel", shape = "Disc", rot = { 0, 0 }, spin = { 0, 0 }, tex = "rbxasset://textures/particles/sparkles_main.dds" })
		R.emit(R.att(0, 0.5, 0), { rate = 16, life = { 0.25, 0.5 }, speed = { 8, 16 }, spread = Vector2.new(180, 180), light = 1, trans = ns(0, 0, 1, 1), size = sizeFn(0.35, 0.15, 0), col = function(c1, c2)
			return ColorSequence.new(WHITE, c2)
		end })
		R.light(function(c1, c2)
			return c1:Lerp(c2, 0.4)
		end, 20, 1)
		return R.finish()
	end

	local function mkFrost(root)
		local R = rig(root)
		local B = R.board(10, 1.5)
		-- snowflake emblem over the head
		local flake = box(B.gui, { Position = B.at(0, 5.2), Size = UDim2.fromScale(B.u(2.2), B.u(2.2)), BackgroundTransparency = 1 })
		for i = 0, 2 do
			local arm = round(box(flake, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.07, 1), Rotation = i * 60 }), 0.5)
			R.tint(arm, "BackgroundColor3", "c1", 0.5)
			for _, sgn in ipairs({ -1, 1 }) do
				local tip = round(box(arm, { Position = UDim2.fromScale(0.5, 0.5 + sgn * 0.34), Size = UDim2.fromScale(3.2, 0.14) }), 0.5)
				R.tint(tip, "BackgroundColor3", "c2", 0.6)
			end
		end
		local core = round(box(flake, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.2, 0.2), BackgroundColor3 = WHITE }), 0.5)
		R.anims[#R.anims + 1] = function(t)
			flake.Rotation = t * 22
			flake.Position = B.at(0, 5.2 + math.sin(t * 1.3) * 0.25)
		end
		R.orbit(B.gui, 6, function()
			return diamond(R, B.u(1.2), "c1")
		end, { cx = 0.5, cy = B.y(0.9), rx = B.u(3.3), ry = B.u(1.2), speed = 0.75, tilt = 0.14, faceOut = true })
		R.emit(R.att(0, 4, 0), { rate = 38, life = { 2.2, 3.2 }, speed = { 1, 3 }, spread = Vector2.new(60, 60), accel = Vector3.new(0.6, -2.2, 0), light = 0.8, trans = ns(0, 0.1, 0.8, 0.2, 1, 1), size = sizeFn(0.22, 0.2, 0.1), col = function(c1)
			return ColorSequence.new(WHITE, c1)
		end, shape = "Disc" })
		R.ring(4, 1.8, 0, { rate = 22, life = { 1.4, 1.9 }, speed = { 2, 3 }, spread = Vector2.new(30, 30), accel = Vector3.new(-3, 0.5, 0), light = 0.6, trans = ns(0, 0.2, 0.7, 0.3, 1, 1), size = sizeFn(0.28, 0.2, 0), col = function(c1, c2)
			return ColorSequence.new(c1:Lerp(WHITE, 0.6), c2)
		end })
		R.emit(R.att(0, -2.7, 0), { rate = 16, life = { 2.5, 3.5 }, speed = { 0.8, 1.8 }, spread = Vector2.new(80, 80), light = 0.2, trans = ns(0, 1, 0.2, 0.72, 1, 1), size = sizeFn(2.4, 4.4, 5.5), col = function(c1, c2)
			return ColorSequence.new(c1:Lerp(WHITE, 0.55), c2)
		end, drag = 1 })
		R.light(function(c1)
			return c1
		end, 14, 1.1)
		return R.finish()
	end

	local function mkHalo(root)
		local R = rig(root)
		local B = R.board(12, 1.8)
		local halo = round(box(B.gui, { Position = B.at(0, 3.9), Size = UDim2.fromScale(B.u(2.6), B.u(0.9)), BackgroundTransparency = 1 }), 0.5)
		local hs = outline(halo, 4, 0)
		R.tint(hs, "Color", "c1", 0.15)
		local hg = round(box(B.gui, { Position = B.at(0, 3.9), Size = UDim2.fromScale(B.u(2.9), B.u(1.1)), BackgroundTransparency = 1 }), 0.5)
		local hgs = outline(hg, 9, 0.8)
		R.tint(hgs, "Color", "c1", 0)
		local wings = {}
		for side = -1, 1, 2 do
			for i = 1, 6 do
				local f = round(box(B.gui, { Size = UDim2.fromScale(B.u(0.55 - i * 0.03), 0.1), BackgroundColor3 = WHITE }), 0.5)
				gradient(f, 90, ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 220, 255)), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 0.45) }))
				R.tint(f, "BackgroundColor3", "c2", 0.3)
				f.ZIndex = 7 - i
				wings[#wings + 1] = { f = f, side = side, i = i }
			end
		end
		R.anims[#R.anims + 1] = function(t)
			halo.Position = B.at(0, 3.9 + math.sin(t * 1.5) * 0.12)
			hg.Position = halo.Position
			hs.Thickness = 4 + math.sin(t * 3) * 0.8
			local flap = math.sin(t * 2.1)
			for _, w in ipairs(wings) do
				local ang = w.side * (28 + w.i * 15 + flap * (4 + w.i * 2.2))
				local len = B.u(2.4 + (6 - w.i) * 0.34)
				w.f.Size = UDim2.new(B.u(0.55 - w.i * 0.03), 0, len, 0)
				local from = B.at(w.side * 0.45, 1.5)
				local r = math.rad(ang)
				w.f.Position = UDim2.fromScale(from.X.Scale + math.sin(r) * len / 2, from.Y.Scale - math.cos(r) * len / 2)
				w.f.Rotation = ang
			end
		end
		R.emit(R.att(0, 1, 0), { rate = 20, life = { 1.6, 2.6 }, speed = { 1, 3 }, spread = Vector2.new(180, 180), accel = Vector3.new(0, 1.5, 0), light = 1, trans = ns(0, 1, 0.2, 0.1, 0.8, 0.4, 1, 1), size = sizeFn(0.3, 0.45, 0), col = function(c1, c2)
			return ColorSequence.new(c2, c1)
		end })
		R.emit(R.att(0, 3.9, 0), { rate = 8, life = { 1, 1.6 }, speed = { 0.5, 1 }, spread = Vector2.new(180, 180), accel = Vector3.new(0, 1, 0), light = 1, trans = ns(0, 1, 0.3, 0.2, 1, 1), size = sizeFn(0.2, 0.35, 0), col = function(c1)
			return ColorSequence.new(WHITE, c1)
		end })
		R.light(function(c1, c2)
			return c1:Lerp(c2, 0.5)
		end, 16, 1.4)
		return R.finish()
	end

	local function auraDef(key, name, desc, pal, make)
		return {
			key = key, name = name, desc = desc, group = "aura", pal = pal, make = make,
			apply = function(l, st)
				l.recolor(st)
			end,
		}
	end
	VfxKit.Auras = {
		auraDef("reaper", "Reaper", "Floating skull, violet flames, souls and dark shards", { Color3.fromRGB(150, 70, 255), Color3.fromRGB(255, 45, 70) }, mkReaper),
		auraDef("judgment", "Judgment", "Cyan eye flame, orbiting bones and ghost fire", { Color3.fromRGB(80, 225, 255), Color3.fromRGB(215, 245, 255) }, mkJudgment),
		auraDef("galaxy", "Galaxy", "Ring halos, orbiting stars, nebula mist and starfall", { Color3.fromRGB(110, 120, 255), Color3.fromRGB(90, 235, 255) }, mkGalaxy),
		auraDef("crown", "Inferno Crown", "Flame crown over your head and a blazing base", { Color3.fromRGB(255, 165, 40), Color3.fromRGB(255, 55, 20) }, mkCrown),
		auraDef("storm", "Storm", "Thundercloud, rain, orbiting lightning and flashes", { Color3.fromRGB(120, 170, 255), Color3.fromRGB(255, 240, 140) }, mkStorm),
		auraDef("frost", "Frost Spirit", "Snowflake emblem, ice crystals, snow swirl and cold mist", { Color3.fromRGB(175, 235, 255), Color3.fromRGB(95, 150, 255) }, mkFrost),
		auraDef("halo", "Celestial", "Glowing halo, flapping feather wings and sparkles", { Color3.fromRGB(255, 225, 140), Color3.fromRGB(255, 252, 235) }, mkHalo),
	}
	for _, a in ipairs(VfxKit.Auras) do
		VfxKit.Defs[#VfxKit.Defs + 1] = a
	end

	--- build the Effects tab. H.getRoot() may be overridden (tests); defaults to the local HumanoidRootPart
	function VfxKit.build(win, Chiaro, H)
		local C = Chiaro
		local lp = C.S.Players.LocalPlayer
		local out = { on = {}, live = {}, st = { mode = "Original", rate = 1, size = 1, c1 = Color3.fromRGB(255, 150, 40), c2 = Color3.fromRGB(255, 50, 20), custom1 = Color3.fromRGB(255, 150, 40), custom2 = Color3.fromRGB(255, 50, 20) } }
		local st = out.st
		out.getRoot = function()
			local ch = lp and lp.Character
			return ch and ch:FindFirstChild("HumanoidRootPart")
		end

		local function colours()
			if st.mode == "Accent" or st.mode == "Original" then
				st.c1, st.c2 = C.accentAt(0), C.accentAt(0.5)
			elseif st.mode == "Rainbow" then
				local h = (os.clock() * 0.15) % 1
				st.c1, st.c2 = Color3.fromHSV(h, 0.8, 1), Color3.fromHSV((h + 0.18) % 1, 0.9, 1)
			else
				st.c1, st.c2 = st.custom1, st.custom2
			end
		end
		local function destroyLive(key)
			local l = out.live[key]
			if l then
				for _, i in ipairs(l.items) do
					pcall(function()
						i:Destroy()
					end)
				end
				out.live[key] = nil
			end
		end
		local function def(key)
			for _, d in ipairs(VfxKit.Defs) do
				if d.key == key then
					return d
				end
			end
		end
		-- aura colours: "Original" keeps each aura's own palette, other modes use the shared Look colours
		local function palFor(d)
			if d.pal and st.mode == "Original" then
				st.a1, st.a2 = d.pal[1], d.pal[2]
			else
				st.a1, st.a2 = st.c1, st.c2
			end
		end
		local function build(key)
			local d, root = def(key), out.getRoot()
			if not d or not root then
				return
			end
			destroyLive(key)
			local ok, items = pcall(d.make, root)
			if ok and items then
				out.live[key] = { items = items, root = root }
				colours()
				palFor(d)
				d.apply(items, st)
			else
				warn("[Chiaro] vfx " .. key .. ": " .. tostring(items))
			end
		end
		local function refresh()
			colours()
			for key, l in pairs(out.live) do
				local d = def(key)
				if d then
					palFor(d)
					pcall(d.apply, l.items, st)
				end
			end
		end
		function out.set(key, on)
			out.on[key] = on and true or false
			if on then
				build(key)
			else
				destroyLive(key)
			end
		end
		function out.clearAll()
			out.on = {}
			for k in pairs(out.live) do
				destroyLive(k)
			end
		end
		out.refresh = refresh

		local tab = win:AddTab({ Name = "Effects", Icon = "zap" })
		local function offAll(group)
			for _, d in ipairs(VfxKit.Defs) do
				if (not group) or (group == "aura") == (d.group == "aura") then
					local f = win.flags["vfx." .. d.key]
					if f then
						f:Set(false)
					end
				end
			end
		end
		local fAura = tab:AddFolder({ Name = "Auras", Icon = "sparkles", Description = "Layered auras: skulls, bones, wings, storms, galaxies" })
		local fElem = tab:AddFolder({ Name = "Elements", Icon = "flame", Description = "Single effects: fire, smoke, snow, rain, trail and more" })
		local au = fAura:AddSection({ Title = "Auras", Icon = "sparkles" })
		for _, d in ipairs(VfxKit.Defs) do
			if d.group == "aura" then
				au:AddToggle({ Name = d.name, Description = d.desc, Default = false, Flag = "vfx." .. d.key, Callback = function(v)
					out.set(d.key, v)
				end })
			end
		end
		au:AddButton({ Name = "Turn auras off", Callback = function()
			offAll("aura")
		end })
		local fx = fElem:AddSection({ Title = "Character effects", Icon = "zap" })
		for _, d in ipairs(VfxKit.Defs) do
			if d.group ~= "aura" then
				fx:AddToggle({ Name = d.name, Description = d.desc, Default = false, Flag = "vfx." .. d.key, Callback = function(v)
					out.set(d.key, v)
				end })
			end
		end
		fx:AddButton({ Name = "Turn all off", Callback = function()
			offAll()
			out.clearAll()
		end })
		out.folders = { aura = fAura, elements = fElem }

		local lk = tab:AddSection({ Title = "Look", Icon = "palette" })
		local cp1, cp2
		lk:AddSegmented({ Name = "Colors", Options = { "Original", "Accent", "Custom", "Rainbow" }, Default = "Original", Flag = "vfx.mode", Callback = function(v)
			st.mode = v
			refresh()
		end })
		lk:AddDropdown({ Name = "Palette", Options = VfxKit.PresetOrder, Default = "Inferno", Flag = "vfx.preset", Callback = function(v)
			local p = VfxKit.Presets[v]
			if p then
				st.custom1, st.custom2 = p[1], p[2]
				if cp1 then
					cp1:Set(p[1], true)
					cp2:Set(p[2], true)
				end
				if st.mode ~= "Custom" then
					local seg = win.flags["vfx.mode"]
					if seg then
						seg:Set("Custom")
					end
				end
				refresh()
			end
		end })
		cp1 = lk:AddColorPicker({ Name = "Main color", Default = st.custom1, Flag = "vfx.c1", Callback = function(c)
			st.custom1 = c
			refresh()
		end })
		cp2 = lk:AddColorPicker({ Name = "Second color", Default = st.custom2, Flag = "vfx.c2", Callback = function(c)
			st.custom2 = c
			refresh()
		end })
		lk:AddSlider({ Name = "Intensity", Min = 0.2, Max = 3, Step = 0.1, Default = 1, Suffix = "x", Flag = "vfx.rate", Callback = function(v)
			st.rate = v
			refresh()
		end })
		lk:AddSlider({ Name = "Size", Min = 0.4, Max = 3, Step = 0.1, Default = 1, Suffix = "x", Flag = "vfx.size", Callback = function(v)
			st.size = v
			refresh()
		end })
		tab:AddSection({ Title = "Note", Icon = "eye" }):AddLabel("Effects are cosmetic and client-side: only you see them. They come back automatically after you respawn.", "dim")

		-- per-frame animation of the drawn parts of auras
		local t0 = 0
		C.addTicker(function(dt)
			if win._dead then
				return false
			end
			t0 = t0 + dt
			for _, l in pairs(out.live) do
				if l.items.anim then
					pcall(l.items.anim, t0, dt, st)
				end
			end
			return true
		end)

		-- respawn + live colour follow
		local clock = 0
		C.addTicker(function(dt)
			if win._dead then
				out.clearAll()
				return false
			end
			clock = clock + dt
			if clock < 0.15 then
				return true
			end
			clock = 0
			local root = out.getRoot()
			if root then
				for key, on in pairs(out.on) do
					local l = out.live[key]
					if on and (not l or l.root ~= root) then
						build(key)
					end
				end
			else
				out.live = {}
			end
			if st.mode ~= "Custom" and next(out.live) then
				refresh()
			end
			if root then
				for key, l in pairs(out.live) do
					local d = def(key)
					if d and d.live then
						pcall(d.live, l.items, st, root)
					end
				end
			end
			return true
		end)
		return out
	end
end

--[[ Chiaro Studio — "Make your own theme" + one unified library (themes and configs together).
     Theme = colours + decor elements (shapes / text / images / freehand drawing, with animation).
     Config = your whole settings snapshot (incl. window position and pins). A library entry can hold either or both.
     Storage is local (<config>/library). "Publish" produces a share code (and POSTs it to an endpoint YOU configure, if any):
     there is no built-in server. ]]
local StudioKit = {}
do
	local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	function StudioKit.b64enc(s)
		local out = {}
		for i = 1, #s, 3 do
			local a, b, c = string.byte(s, i, i + 2)
			local n = a * 65536 + (b or 0) * 256 + (c or 0)
			local c1, c2, c3, c4 = math.floor(n / 262144) % 64, math.floor(n / 4096) % 64, math.floor(n / 64) % 64, n % 64
			out[#out + 1] = string.sub(B64, c1 + 1, c1 + 1) .. string.sub(B64, c2 + 1, c2 + 1) .. (b and string.sub(B64, c3 + 1, c3 + 1) or "=") .. (c and string.sub(B64, c4 + 1, c4 + 1) or "=")
		end
		return table.concat(out)
	end
	function StudioKit.b64dec(s)
		s = string.gsub(s, "[^%w%+/=]", "")
		local rev = {}
		for i = 1, 64 do
			rev[string.sub(B64, i, i)] = i - 1
		end
		local out = {}
		for i = 1, #s, 4 do
			local a, b, c, d = string.sub(s, i, i), string.sub(s, i + 1, i + 1), string.sub(s, i + 2, i + 2), string.sub(s, i + 3, i + 3)
			if rev[a] == nil or rev[b] == nil then
				return nil
			end
			local n = rev[a] * 262144 + rev[b] * 4096 + (rev[c] or 0) * 64 + (rev[d] or 0)
			out[#out + 1] = string.char(math.floor(n / 65536) % 256)
			if c ~= "=" and c ~= "" then
				out[#out + 1] = string.char(math.floor(n / 256) % 256)
			end
			if d ~= "=" and d ~= "" then
				out[#out + 1] = string.char(n % 256)
			end
		end
		return table.concat(out)
	end

	local function clamp(v, a, b)
		v = tonumber(v) or a
		if v ~= v then
			return a
		end
		return math.max(a, math.min(b, v))
	end
	local function rgbOf(c)
		return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
	end
	local function colOf(t, fallback)
		if type(t) == "table" and #t >= 3 then
			return Color3.fromRGB(clamp(t[1], 0, 255), clamp(t[2], 0, 255), clamp(t[3], 0, 255))
		end
		return fallback or Color3.new(1, 1, 1)
	end
	local function shade(c, k)
		return Color3.new(math.min(1, c.R * k), math.min(1, c.G * k), math.min(1, c.B * k))
	end

	StudioKit.Shapes = { "Rectangle", "Rounded", "Circle", "Pill", "Ring" }
	StudioKit.Anims = { "None", "Pulse", "Float", "Spin", "Blink", "Shimmer" }
	StudioKit.Kinds = { "Theme", "Config", "Both" }

	--- pure: clean an element table coming from disk / a share code
	function StudioKit.cleanElement(e)
		if type(e) ~= "table" then
			return nil
		end
		local t = e.type
		if t ~= "shape" and t ~= "text" and t ~= "image" and t ~= "draw" then
			return nil
		end
		local o = {
			type = t,
			name = string.sub(tostring(e.name or t), 1, 24),
			x = clamp(e.x, -0.2, 1.2), y = clamp(e.y, -0.2, 1.2),
			w = clamp(e.w, 0.01, 2), h = clamp(e.h, 0.01, 2),
			rot = clamp(e.rot, -360, 360), tr = clamp(e.tr, 0, 1),
			color = rgbOf(colOf(e.color)), color2 = rgbOf(colOf(e.color2, colOf(e.color))),
			shape = table.find(StudioKit.Shapes, e.shape) and e.shape or "Rounded",
			text = string.sub(tostring(e.text or ""), 1, 80), size = clamp(e.size, 8, 72),
			img = string.sub(tostring(e.img or ""), 1, 300),
			anim = table.find(StudioKit.Anims, e.anim) and e.anim or "None",
			brush = clamp(e.brush, 2, 24),
			pts = {},
		}
		if t == "draw" and type(e.pts) == "table" then
			for i = 1, math.min(#e.pts, 1200) do
				local p = e.pts[i]
				if type(p) == "table" and tonumber(p[1]) and tonumber(p[2]) then
					o.pts[#o.pts + 1] = { clamp(p[1], 0, 1), clamp(p[2], 0, 1) }
				end
			end
		end
		return o
	end
	function StudioKit.cleanTheme(td)
		if type(td) ~= "table" then
			return nil
		end
		local o = { base = "Monochrome", colors = {}, layer = td.layer == "Behind" and "Behind" or "Above", elements = {} }
		if type(td.base) == "string" then
			o.base = string.sub(td.base, 1, 40)
		end
		for _, k in ipairs({ "acc1", "acc2", "bg", "surface", "text" }) do
			if type(td.colors) == "table" and type(td.colors[k]) == "table" then
				o.colors[k] = rgbOf(colOf(td.colors[k]))
			end
		end
		if type(td.elements) == "table" then
			for i = 1, math.min(#td.elements, 60) do
				local e = StudioKit.cleanElement(td.elements[i])
				if e then
					o.elements[#o.elements + 1] = e
				end
			end
		end
		return o
	end
	--- pure: library entry validation (disk / share code)
	function StudioKit.cleanEntry(en)
		if type(en) ~= "table" then
			return nil
		end
		local o = { name = string.sub(tostring(en.name or "Untitled"), 1, 40), kind = table.find(StudioKit.Kinds, en.kind) and en.kind or nil, created = tonumber(en.created) or 0, author = string.sub(tostring(en.author or ""), 1, 32) }
		if type(en.theme) == "table" then
			o.theme = StudioKit.cleanTheme(en.theme)
		end
		if type(en.config) == "table" then
			o.config = en.config
		end
		if not o.kind then
			o.kind = (o.theme and o.config) and "Both" or (o.theme and "Theme" or "Config")
		end
		if not o.theme and not o.config then
			return nil
		end
		return o
	end
	--- pure: does an entry match the search text + kind filter
	function StudioKit.matches(entry, query, kind)
		if kind and kind ~= "All" and entry.kind ~= kind then
			return false
		end
		query = string.lower(tostring(query or ""))
		if query == "" then
			return true
		end
		return string.find(string.lower(entry.name or ""), query, 1, true) ~= nil or string.find(string.lower(entry.kind or ""), query, 1, true) ~= nil or string.find(string.lower(entry.author or ""), query, 1, true) ~= nil
	end

	function StudioKit.build(win, Chiaro, H)
		local C = Chiaro
		local new = C.new
		local UIS = game:GetService("UserInputService")
		local Http = C.S.Http
		local out = { elements = {}, draft = nil, library = {}, selected = nil }
		out.kit = StudioKit
		local ready = false -- controls fire their callback once while being created; ignore that
		local dir = (win.configDir or "Chiaro") .. "/library"
		local function fsOK()
			return type(writefile) == "function" and type(readfile) == "function"
		end

		---------------------------------------------------------------- draft theme
		local draft = { base = "Monochrome", colors = {}, layer = "Above" }
		out.draft = draft
		local els = out.elements
		local layer = new("Frame", { Name = "StudioDecor", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 60, Active = false, Parent = win.body })
		out.layer = layer

		local function setLayer(mode)
			draft.layer = mode == "Above" and "Above" or "Behind"
			layer.ZIndex = draft.layer == "Above" and 60 or 0
		end

		local function themeFrom(d)
			local base = C.Themes[d.base] or C.Themes.Monochrome
			local t = {}
			for k, v in pairs(base) do
				t[k] = v
			end
			local c = d.colors or {}
			if c.bg then
				local bg = colOf(c.bg)
				t.bg1, t.bg2, t.bg3 = shade(bg, 1.12), bg, shade(bg, 0.7)
				t.side, t.surface = shade(bg, 0.8), shade(bg, 0.85)
				t.card1, t.card2 = shade(bg, 1.25), shade(bg, 1.05)
			end
			if c.surface then
				local s = colOf(c.surface)
				t.surface2, t.surface3 = s, shade(s, 1.35)
			end
			if c.text then
				local tx = colOf(c.text)
				t.text, t.muted, t.dim = tx, tx:Lerp(t.bg2, 0.35), tx:Lerp(t.bg2, 0.6)
			end
			if c.acc1 or c.acc2 then
				t.acc1 = c.acc1 and colOf(c.acc1) or t.acc1
				t.acc2 = c.acc2 and colOf(c.acc2) or t.acc2
				t.accent = nil
				t.s1, t.rim = t.acc1, t.acc1
				local lum = 0.2126 * t.acc1.R + 0.7152 * t.acc1.G + 0.0722 * t.acc1.B
				t.onAcc = lum > 0.5 and Color3.fromRGB(10, 10, 12) or Color3.fromRGB(250, 250, 252)
			end
			return t
		end
		out.themeFrom = themeFrom
		local function applyColours()
			C.Themes["Studio"] = themeFrom(draft)
			C.custom.stops = nil
			C.applyTheme("Studio")
		end

		---------------------------------------------------------------- decor elements
		local clock = 0
		local function render(e)
			if e._i then
				pcall(function()
					e._i.holder:Destroy()
				end)
			end
			local holder = new("Frame", { Name = e.name, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Active = false, Parent = layer })
			local I = { holder = holder }
			e._i = I
			if e.type == "shape" then
				I.body = new("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Parent = holder })
				I.corner = Instance.new("UICorner")
				I.corner.Parent = I.body
				I.grad = Instance.new("UIGradient")
				I.grad.Rotation = 45
				I.grad.Parent = I.body
				I.stroke = Instance.new("UIStroke")
				I.stroke.Thickness = 3
				I.stroke.Enabled = false
				I.stroke.Parent = I.body
			elseif e.type == "text" then
				I.body = new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextWrapped = true, Parent = holder })
			elseif e.type == "image" then
				I.body = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Parent = holder })
			else
				holder.Size = UDim2.fromScale(1, 1)
				holder.Position = UDim2.fromScale(0.5, 0.5)
				I.dots = {}
			end
			return I
		end
		local function dot(e, p)
			local I = e._i
			local d = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[1], p[2]), Size = UDim2.fromOffset(e.brush, e.brush), BackgroundColor3 = colOf(e.color), BackgroundTransparency = e.tr, BorderSizePixel = 0, Parent = I.holder })
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = d
			I.dots[#I.dots + 1] = d
		end
		local function update(e)
			local I = e._i
			if not I then
				return
			end
			local c1, c2 = colOf(e.color), colOf(e.color2)
			if e.type ~= "draw" then
				I.holder.Position = UDim2.fromScale(e.x, e.y)
				I.holder.Size = UDim2.fromScale(e.w, e.h)
				I.holder.Rotation = e.rot
			end
			if e.type == "shape" then
				local sh = e.shape
				I.corner.CornerRadius = (sh == "Rectangle") and UDim.new(0, 0) or (sh == "Rounded" and UDim.new(0, 14) or UDim.new(0.5, 0))
				I.stroke.Enabled = sh == "Ring"
				I.stroke.Color = c1
				I.stroke.Transparency = e.tr
				I.body.BackgroundTransparency = sh == "Ring" and 1 or e.tr
				I.body.BackgroundColor3 = Color3.new(1, 1, 1)
				I.grad.Color = ColorSequence.new(c1, c2)
			elseif e.type == "text" then
				I.body.Text = e.text
				I.body.TextSize = e.size
				I.body.TextColor3 = c1
				I.body.TextTransparency = e.tr
			elseif e.type == "image" then
				local img = C.resolveImage(e.img)
				I.body.Image = type(img) == "string" and img or ""
				I.body.ImageColor3 = Color3.new(1, 1, 1)
				I.body.ImageTransparency = e.tr
			else
				I.holder.Rotation = e.rot
				for _, d in ipairs(I.dots) do
					d.BackgroundColor3 = c1
					d.BackgroundTransparency = e.tr
				end
			end
		end
		local function addElement(e)
			els[#els + 1] = e
			render(e)
			if e.type == "draw" then
				for _, p in ipairs(e.pts) do
					dot(e, p)
				end
			end
			update(e)
			return e
		end
		local function clearElements()
			for _, e in ipairs(els) do
				if e._i then
					pcall(function()
						e._i.holder:Destroy()
					end)
				end
			end
			table.clear(els)
		end
		C.addTicker(function(dt)
			if win._dead then
				return false
			end
			clock = clock + dt
			for _, e in ipairs(els) do
				local I = e._i
				if I and e.anim ~= "None" and e.type ~= "draw" then
					pcall(function()
						local t = clock
						if e.anim == "Pulse" then
							local k = 1 + 0.07 * math.sin(t * 2.4)
							I.holder.Size = UDim2.fromScale(e.w * k, e.h * k)
						elseif e.anim == "Float" then
							I.holder.Position = UDim2.fromScale(e.x, e.y + 0.018 * math.sin(t * 1.6))
						elseif e.anim == "Spin" then
							I.holder.Rotation = e.rot + t * 40
						elseif e.anim == "Blink" then
							local a = e.tr + (1 - e.tr) * 0.6 * (0.5 + 0.5 * math.sin(t * 4))
							if e.type == "shape" then
								I.body.BackgroundTransparency = e.shape == "Ring" and 1 or a
								I.stroke.Transparency = a
							elseif e.type == "text" then
								I.body.TextTransparency = a
							else
								I.body.ImageTransparency = a
							end
						elseif e.anim == "Shimmer" and I.grad then
							I.grad.Offset = Vector2.new(math.sin(t * 1.4) * 0.6, 0)
						end
					end)
				end
			end
			return true
		end)

		---------------------------------------------------------------- export / import of the draft
		local function exportTheme()
			local t = { base = draft.base, colors = {}, layer = draft.layer, elements = {} }
			for k, v in pairs(draft.colors) do
				t.colors[k] = v
			end
			for _, e in ipairs(els) do
				local c = {}
				for k, v in pairs(e) do
					if k ~= "_i" then
						c[k] = v
					end
				end
				t.elements[#t.elements + 1] = c
			end
			return t
		end
		out.exportTheme = exportTheme
		local UIref = {}
		local function loadTheme(td, silent)
			td = StudioKit.cleanTheme(td)
			if not td then
				return false
			end
			clearElements()
			draft.base, draft.colors = td.base, td.colors
			if not C.Themes[draft.base] then
				draft.base = "Monochrome"
			end
			setLayer(td.layer)
			for _, e in ipairs(td.elements) do
				addElement(e)
			end
			out.selected = els[1]
			applyColours()
			if UIref.sync then
				UIref.sync()
			end
			return true
		end
		out.loadTheme = loadTheme

		---------------------------------------------------------------- library storage (index + one file per entry)
		local mem = {} -- fallback when no file API
		local function idxPath()
			return dir .. "/index.json"
		end
		local function readIndex()
			if not fsOK() then
				return mem.index or {}
			end
			local ok, data = pcall(function()
				return isfile(idxPath()) and Http:JSONDecode(readfile(idxPath())) or {}
			end)
			return (ok and type(data) == "table") and data or {}
		end
		local function writeIndex(ix)
			if not fsOK() then
				mem.index = ix
				return true
			end
			return pcall(function()
				if makefolder and isfolder and not isfolder(dir) then
					pcall(makefolder, win.configDir or "Chiaro")
					makefolder(dir)
				end
				writefile(idxPath(), Http:JSONEncode(ix))
			end)
		end
		local function entryPath(id)
			return dir .. "/" .. id .. ".json"
		end
		function out.list()
			local res = {}
			for _, m in ipairs(readIndex()) do
				if type(m) == "table" and type(m.id) == "string" then
					res[#res + 1] = m
				end
			end
			table.sort(res, function(a, b)
				return (a.created or 0) > (b.created or 0)
			end)
			return res
		end
		function out.read(id)
			if not fsOK() then
				return mem[id]
			end
			local ok, data = pcall(function()
				return Http:JSONDecode(readfile(entryPath(id)))
			end)
			return ok and StudioKit.cleanEntry(data) or nil
		end
		function out.save(entry)
			entry = StudioKit.cleanEntry(entry)
			if not entry then
				return nil, "empty entry"
			end
			local id = string.format("%x%04x", os.time(), math.random(0, 65535))
			entry.created = os.time()
			local ok, err
			if fsOK() then
				ok, err = pcall(function()
					if makefolder and isfolder and not isfolder(dir) then
						pcall(makefolder, win.configDir or "Chiaro")
						makefolder(dir)
					end
					writefile(entryPath(id), Http:JSONEncode(entry))
				end)
			else
				mem[id] = entry
				ok = true
			end
			if not ok then
				return nil, tostring(err)
			end
			local ix = readIndex()
			ix[#ix + 1] = { id = id, name = entry.name, kind = entry.kind, created = entry.created, author = entry.author }
			writeIndex(ix)
			return id
		end
		function out.delete(id)
			local ix, keep = readIndex(), {}
			for _, m in ipairs(ix) do
				if m.id ~= id then
					keep[#keep + 1] = m
				end
			end
			writeIndex(keep)
			if fsOK() then
				if type(delfile) == "function" then
					pcall(delfile, entryPath(id))
				else
					pcall(writefile, entryPath(id), "{}")
				end
			else
				mem[id] = nil
			end
		end
		function out.shareCode(entry)
			return "CHIARO1:" .. StudioKit.b64enc(Http:JSONEncode(entry))
		end
		function out.importCode(code)
			code = tostring(code or "")
			local body = string.match(code, "^%s*CHIARO1:(.-)%s*$")
			if not body or #body > 400000 then
				return nil, "not a Chiaro share code"
			end
			local raw = StudioKit.b64dec(body)
			if not raw then
				return nil, "broken share code"
			end
			local ok, data = pcall(function()
				return Http:JSONDecode(raw)
			end)
			local entry = ok and StudioKit.cleanEntry(data)
			if not entry then
				return nil, "share code has no theme or config"
			end
			return out.save(entry)
		end

		---------------------------------------------------------------- use / publish
		local function currentId(v)
			local f = win.flags["studio.current"]
			if f and v ~= nil then
				f:Set(v, true)
			end
		end
		function out.use(id, what)
			local en = out.read(id)
			if not en then
				win:Notify({ Title = "Library", Text = "That entry could not be read.", Type = "bad", Duration = 3 })
				return false
			end
			if (what == "theme" or what == "both") and en.theme then
				loadTheme(en.theme)
			end
			if (what == "config" or what == "both") and en.config then
				-- keep the active profile id stable while the config is applied
				win:ApplyConfig(en.config)
			end
			if what ~= "config" then
				currentId(id)
			end
			win:Notify({ Title = en.name, Text = what == "both" and "Theme and config applied" or (what == "theme" and "Theme applied" or "Config applied"), Type = "good", Duration = 2.5 })
			return true
		end
		function out.publish(id)
			local en = out.read(id)
			if not en then
				return false
			end
			local code = out.shareCode(en)
			local url = win.flags["studio.endpoint"] and win.flags["studio.endpoint"]:Get() or ""
			if url ~= "" and string.match(url, "^https?://") and type(request) == "function" then
				task.spawn(function()
					local ok, res = pcall(request, { Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = Http:JSONEncode({ name = en.name, kind = en.kind, code = code }) })
					local good = ok and type(res) == "table" and (res.StatusCode or 0) >= 200 and (res.StatusCode or 0) < 300
					win:Notify({ Title = "Publish", Text = good and "Sent to your endpoint." or "Endpoint did not accept it. Share code copied instead.", Type = good and "good" or "warn", Duration = 3.5 })
					if not good then
						H.copyNotify(code, "Share code copied")
					end
				end)
			else
				H.copyNotify(code, "Share code copied (paste it anywhere to publish)")
			end
			return true
		end

		---------------------------------------------------------------- tab UI
		local tab = win:AddTab({ Name = "Studio", Icon = "wand-sparkles" })
		local function selectedOr(fn)
			return function(...)
				local e = out.selected
				if e then
					return fn(e, ...)
				end
			end
		end
		local function names()
			local n = {}
			for i, e in ipairs(els) do
				n[i] = i .. ". " .. e.name
			end
			if #n == 0 then
				n[1] = "(none)"
			end
			return n
		end
		local ed = tab:AddSection({ Title = "Make your own theme", Icon = "palette" })
		local cols = {}
		local baseDd = ed:AddDropdown({ Name = "Start from", Options = C.ThemeOrder, Default = "Monochrome", Flag = "studio.base", Callback = function(v)
			if ready and C.Themes[v] then
				draft.base = v
				draft.colors = {}
				for k, p in pairs(cols) do
					p:Set(C.Themes[v][({ acc1 = "acc1", acc2 = "acc2", bg = "bg2", surface = "surface2", text = "text" })[k]], true)
				end
				applyColours()
			end
		end })
		for _, spec in ipairs({ { "acc1", "Accent", "acc1" }, { "acc2", "Accent 2", "acc2" }, { "bg", "Background", "bg2" }, { "surface", "Surface", "surface2" }, { "text", "Text", "text" } }) do
			cols[spec[1]] = ed:AddColorPicker({ Name = spec[2], Default = C.Themes.Monochrome[spec[3]], Callback = function(c)
				draft.colors[spec[1]] = rgbOf(c)
				applyColours()
			end })
		end
		ed:AddSegmented({ Name = "Decor layer", Options = { "Behind", "Above" }, Default = "Above", Flag = "studio.layer", Callback = setLayer })

		local el = tab:AddSection({ Title = "Elements", Icon = "layout-grid" })
		local selDd, fields = nil, {}
		local function nextName(prefix)
			local n = 0
			for _, e in ipairs(els) do
				if string.sub(e.name, 1, #prefix) == prefix then
					n = n + 1
				end
			end
			return prefix .. " " .. (n + 1)
		end
		local function blank(kind)
			return StudioKit.cleanElement({ type = kind, name = nextName(kind == "shape" and "Shape" or (kind == "text" and "Text" or (kind == "image" and "Image" or "Drawing"))), x = 0.5, y = 0.5, w = kind == "text" and 0.4 or 0.25, h = kind == "text" and 0.12 or 0.25, rot = 0, tr = kind == "draw" and 0 or 0.35, color = rgbOf(C.theme.acc1), color2 = rgbOf(C.theme.acc2), shape = "Rounded", text = "Chiaro", size = 22, brush = 6 })
		end
		local function refreshSel()
			if selDd then
				selDd:SetOptions(names())
				local idx = table.find(els, out.selected)
				if idx then
					selDd:Set(idx .. ". " .. out.selected.name, true)
				end
			end
			local e = out.selected
			if e then
				local function setF(k, v)
					if fields[k] then
						fields[k]:Set(v, true)
					end
				end
				setF("x", math.floor(e.x * 100)); setF("y", math.floor(e.y * 100))
				setF("w", math.floor(e.w * 100)); setF("h", math.floor(e.h * 100))
				setF("rot", e.rot); setF("tr", math.floor(e.tr * 100))
				setF("shape", e.shape); setF("anim", e.anim)
				setF("text", e.type == "image" and e.img or e.text)
				if fields.color then
					fields.color:Set(colOf(e.color), true)
					fields.color2:Set(colOf(e.color2), true)
				end
			end
		end
		UIref.sync = function()
			for k, p in pairs(cols) do
				local map = { acc1 = "acc1", acc2 = "acc2", bg = "bg2", surface = "surface2", text = "text" }
				p:Set(draft.colors[k] and colOf(draft.colors[k]) or C.Themes[draft.base][map[k]], true)
			end
			baseDd:Set(draft.base, true)
			refreshSel()
		end
		local function add(kind)
			local e = addElement(blank(kind))
			out.selected = e
			refreshSel()
			return e
		end
		out.addElement = add
		el:AddButtons({
			{ Name = "Add shape", Icon = "plus", Callback = function()
				add("shape")
			end },
			{ Name = "Add text", Icon = "plus", Callback = function()
				add("text")
			end },
			{ Name = "Add image", Icon = "plus", Callback = function()
				add("image")
			end },
		})
		selDd = el:AddDropdown({ Name = "Selected", Options = { "(none)" }, Default = "(none)", Callback = function(v)
			local i = tonumber(string.match(tostring(v), "^(%d+)%."))
			if i and els[i] then
				out.selected = els[i]
				refreshSel()
			end
		end })
		local function num(key, name, lo, hi, suffix, apply)
			fields[key] = el:AddSlider({ Name = name, Min = lo, Max = hi, Step = 1, Default = lo, Suffix = suffix, Callback = selectedOr(function(e, v)
				apply(e, v)
				update(e)
			end) })
		end
		num("x", "Position X", 0, 100, "%", function(e, v)
			e.x = v / 100
		end)
		num("y", "Position Y", 0, 100, "%", function(e, v)
			e.y = v / 100
		end)
		num("w", "Width", 1, 100, "%", function(e, v)
			e.w = v / 100
		end)
		num("h", "Height", 1, 100, "%", function(e, v)
			e.h = v / 100
		end)
		num("rot", "Tilt", -180, 180, "°", function(e, v)
			e.rot = v
		end)
		num("tr", "Transparency", 0, 100, "%", function(e, v)
			e.tr = v / 100
		end)
		fields.shape = el:AddDropdown({ Name = "Shape", Options = StudioKit.Shapes, Default = "Rounded", Callback = selectedOr(function(e, v)
			e.shape = v
			update(e)
		end) })
		fields.color = el:AddColorPicker({ Name = "Color", Default = Color3.new(1, 1, 1), Callback = selectedOr(function(e, c)
			e.color = rgbOf(c)
			update(e)
		end) })
		fields.color2 = el:AddColorPicker({ Name = "Second color", Default = Color3.new(1, 1, 1), Callback = selectedOr(function(e, c)
			e.color2 = rgbOf(c)
			update(e)
		end) })
		fields.text = el:AddInput({ Name = "Text / image", Placeholder = "Text, or asset id / link for images", Callback = selectedOr(function(e, v)
			if e.type == "image" then
				e.img = string.sub(v, 1, 300)
			else
				e.text = string.sub(v, 1, 80)
			end
			update(e)
		end) })
		fields.anim = el:AddDropdown({ Name = "Animation", Options = StudioKit.Anims, Default = "None", Callback = selectedOr(function(e, v)
			e.anim = v
			update(e)
		end) })
		el:AddButtons({
			{ Name = "Duplicate", Icon = "copy", Callback = selectedOr(function(e)
				local c = StudioKit.cleanElement(e)
				c.name, c.x, c.y = e.name .. " copy", math.min(1, e.x + 0.04), math.min(1, e.y + 0.04)
				out.selected = addElement(c)
				refreshSel()
			end) },
			{ Name = "Delete", Icon = "trash-2", Callback = selectedOr(function(e)
				local i = table.find(els, e)
				if i then
					pcall(function()
						e._i.holder:Destroy()
					end)
					table.remove(els, i)
				end
				out.selected = els[math.min(i or 1, #els)]
				refreshSel()
			end) },
			{ Name = "Clear all", Callback = function()
				clearElements()
				out.selected = nil
				refreshSel()
			end },
		})

		-- sticker maker: draw and add a photo in its own box, then pick size and place ----------
		;(function()
			local Http = game:GetService("HttpService")
			local Input = game:GetService("UserInputService")
			local FILE = "RenVersal/sticker.json"
			local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
			local PAD = 260
			local data = { img = "", strokes = {}, size = 0.25, x = 0.82, y = 0.3, on = false }
			pcall(function()
				if isfile and isfile(FILE) then
					local d = Http:JSONDecode(readfile(FILE))
					if type(d) == "table" and type(d.strokes) == "table" then
						for k in pairs(data) do if type(d[k]) == type(data[k]) then data[k] = d[k] end end
					end
				end
			end)
			local function save()
				pcall(function()
					if makefolder and not (isfolder and isfolder("RenVersal")) then makefolder("RenVersal") end
					writefile(FILE, Http:JSONEncode(data))
				end)
			end
			local function make(class, props, parent)
				local o = Instance.new(class)
				for k, v in pairs(props) do o[k] = v end
				o.Parent = parent
				return o
			end
			local function round(o, r) make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
			local function button(parent, text, x, y, w, h, fn, bright)
				local b = make("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = bright and Color3.fromRGB(240, 242, 246) or Color3.fromRGB(34, 38, 48), BorderSizePixel = 0, AutoButtonColor = false,
					Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = bright and Color3.fromRGB(14, 16, 22) or Color3.fromRGB(232, 236, 244) }, parent)
				round(b, 9)
				b.Activated:Connect(fn)
				return b
			end
			local function screen(name, order)
				local g = make("ScreenGui", { Name = name, DisplayOrder = order, ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
				g.Parent = (gethui and gethui()) or game:GetService("CoreGui")
				win.maid:Add(g)
				return g
			end
			-- asset ids go through rbxthumb (works for decals and images), links are downloaded once
			local cache = {}
			local function picture(src, label)
				src = tostring(src or "")
				label.Image = ""
				if src == "" then return end
				local id = src:match("^%s*(%d+)%s*$") or src:match("^rbxassetid://(%d+)$")
				if id then label.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420" return end
				if cache[src] then label.Image = cache[src] return end
				task.spawn(function()
					local ok, asset = pcall(function()
						local body = __rvT1_1.TRfetch(src)
						local ext = body:sub(2, 4) == "PNG" and ".png" or body:sub(1, 2) == "\255\216" and ".jpg" or nil
						assert(ext, "not a png or jpg")
						local key = 5381
						for i = 1, #src do key = (key * 33 + src:byte(i)) % 4294967296 end
						if makefolder and not (isfolder and isfolder("RenVersal")) then makefolder("RenVersal") end
						local path = string.format("RenVersal/sticker_%08x%s", key, ext)
						writefile(path, body)
						return (getcustomasset or getsynasset)(path)
					end)
					if ok and asset then
						cache[src] = asset
						if label.Parent then label.Image = asset end
					else
						win:Notify({ Title = "Sticker", Text = "That link is not a PNG or JPG picture.", Type = "warn", Duration = 3 })
					end
				end)
			end
			local function segment(parent, a, b, t, col, size)
				local dx, dy = (b[1] - a[1]) * size, (b[2] - a[2]) * size
				local th = math.max(1, t * size / PAD)
				local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((a[1] + b[1]) / 2 * size, (a[2] + b[2]) / 2 * size),
					Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + th, th), Rotation = math.deg(math.atan2(dy, dx)), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 3 }, parent)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
			end
			local function hex(h) return Color3.fromRGB(tonumber(h:sub(1, 2), 16) or 255, tonumber(h:sub(3, 4), 16) or 255, tonumber(h:sub(5, 6), 16) or 255) end
			local function paint(box, size)
				box:ClearAllChildren()
				local pic = make("ImageLabel", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = 2 }, box)
				picture(data.img, pic)
				for _, st in ipairs(data.strokes) do
					local col = hex(st.c)
					for i = 1, #st.p do
						segment(box, st.p[i], st.p[i + 1] or st.p[i], st.t, col, size)
					end
				end
				return pic
			end

			-- the sticker itself, only while the window is open
			local show = screen(".rvSticker", 999990)
			local holder = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1 }, show)
			local placing = false
			local function viewport()
				local cam = workspace.CurrentCamera
				return cam and cam.ViewportSize or Vector2.new(1280, 720)
			end
			local shownPx
			local function place(redraw)
				local V = viewport()
				local px = math.floor(math.min(V.X, V.Y) * data.size)
				holder.Size = UDim2.fromOffset(px, px)
				holder.Position = UDim2.fromScale(data.x, data.y)
				if redraw or px ~= shownPx then shownPx = px paint(holder, px) end
				show.Enabled = data.on and (placing or win.state == "open")
			end
			win.maid:Add(win.StateChanged:Connect(function() place() end))
			win.maid:Add(game:GetService("RunService").Heartbeat:Connect(function()
				if data.on and show.Enabled then
					local V = viewport()
					if math.floor(math.min(V.X, V.Y) * data.size) ~= shownPx then place() end
				end
			end))
			place(true)

			local editor, placer
			local openEditor
			local function openPlacer()
				placing = true
				data.on = true
				place(true)
				placer = screen(".rvStickerPlace", 999991)
				local bar = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(292, 92), BackgroundColor3 = Color3.fromRGB(14, 16, 22), BorderSizePixel = 0, Active = true }, placer)
				round(bar, 18)
				make("TextLabel", { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 18), BackgroundTransparency = 1, Text = "Drag the sticker, then set its size", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = WHITE }, bar)
				local grab = make("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5 }, placer)
				make("UIStroke", { Color = WHITE, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, grab)
				local function follow()
					place()
					grab.Size, grab.Position = holder.Size, holder.Position
				end
				follow()
				local drag
				grab.InputBegan:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
						drag = { input = i, from = i.Position, x = data.x, y = data.y }
					end
				end)
				local moveC = Input.InputChanged:Connect(function(i)
					if drag and (i == drag.input or i.UserInputType == Enum.UserInputType.MouseMovement) then
						local V = viewport()
						data.x = math.clamp(drag.x + (i.Position.X - drag.from.X) / V.X, 0, 1)
						data.y = math.clamp(drag.y + (i.Position.Y - drag.from.Y) / V.Y, 0, 1)
						follow()
					end
				end)
				local endC = Input.InputEnded:Connect(function(i)
					if drag and (i == drag.input or i.UserInputType == Enum.UserInputType.MouseButton1) then drag = nil end
				end)
				placer.Destroying:Connect(function() moveC:Disconnect() endC:Disconnect() end)
				local function close()
					placing = false
					save()
					placer:Destroy()
					placer = nil
					place()
				end
				button(bar, "Smaller", 14, 36, 62, 42, function() data.size = math.max(0.08, data.size - 0.03) follow() end)
				button(bar, "Bigger", 82, 36, 62, 42, function() data.size = math.min(0.8, data.size + 0.03) follow() end)
				button(bar, "Edit", 150, 36, 56, 42, function() close() openEditor() end)
				button(bar, "Save", 212, 36, 66, 42, close, true)
			end

			openEditor = function()
				if editor then return end
				if placer then placer:Destroy() placer, placing = nil, false end
				editor = screen(".rvStickerEdit", 999992)
				local shade = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false }, editor)
				local card = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(284, 446), BackgroundColor3 = Color3.fromRGB(14, 16, 22), BorderSizePixel = 0, Active = true }, shade)
				round(card, 20)
				local V = viewport()
				make("UIScale", { Scale = math.min(1, (V.Y - 16) / 446, (V.X - 16) / 284) }, card)
				make("UIStroke", { Color = WHITE, Transparency = 0.8, Thickness = 1 }, card)
				local pad = make("TextButton", { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(PAD, PAD), BackgroundColor3 = Color3.fromRGB(40, 44, 56), BorderSizePixel = 0, Text = "", AutoButtonColor = false, ClipsDescendants = true }, card)
				local ink = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, pad)
				paint(ink, PAD)
				local color, thick = "FFFFFF", 6
				local link = make("TextBox", { Position = UDim2.fromOffset(12, 280), Size = UDim2.fromOffset(186, 30), BackgroundColor3 = Color3.fromRGB(28, 32, 42), BorderSizePixel = 0, ClearTextOnFocus = false, Text = data.img,
					PlaceholderText = "Photo: asset id or link", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = WHITE, TextTruncate = Enum.TextTruncate.AtEnd }, card)
				round(link, 9)
				button(card, "Add photo", 204, 280, 68, 30, function()
					data.img = (link.Text:gsub("%s", ""))
					paint(ink, PAD)
				end)
				local marks = {}
				for i, h in ipairs({ "FFFFFF", "111318", "FF4D5A", "FF9F43", "FFD93D", "4ADE80", "38BDF8", "5B6CFF" }) do
					local b = button(card, "", 12 + (i - 1) * 33, 318, 28, 28, function()
						color = h
						for k, m in pairs(marks) do m.Thickness, m.Transparency = k == h and 2 or 1, k == h and 0 or 0.7 end
					end)
					b.BackgroundColor3 = hex(h)
					round(b, 14)
					marks[h] = make("UIStroke", { Color = WHITE, Thickness = h == color and 2 or 1, Transparency = h == color and 0 or 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
				end
				local info = make("TextLabel", { Position = UDim2.fromOffset(54, 354), Size = UDim2.fromOffset(120, 30), BackgroundTransparency = 1, Text = "Line " .. thick, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = WHITE }, card)
				local function setThick(v) thick = math.clamp(v, 2, 30) info.Text = "Line " .. thick end
				button(card, "-", 12, 354, 36, 30, function() setThick(thick - 2) end)
				button(card, "+", 180, 354, 36, 30, function() setThick(thick + 2) end)
				local custom = make("TextBox", { Position = UDim2.fromOffset(222, 354), Size = UDim2.fromOffset(50, 30), BackgroundColor3 = Color3.fromRGB(28, 32, 42), BorderSizePixel = 0, Text = "", PlaceholderText = "#hex", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = WHITE }, card)
				round(custom, 9)
				custom.FocusLost:Connect(function()
					local h = custom.Text:gsub("#", ""):upper()
					if #h == 6 and not h:find("[^0-9A-F]") then
						color = h
						for _, m in pairs(marks) do m.Thickness, m.Transparency = 1, 0.7 end
					end
				end)
				local stroke, drawing
				local function point(pos)
					local a, sz = pad.AbsolutePosition, pad.AbsoluteSize
					return { math.clamp((pos.X - a.X) / sz.X, 0, 1), math.clamp((pos.Y - a.Y) / sz.Y, 0, 1) }
				end
				local function total()
					local n = 0
					for _, st in ipairs(data.strokes) do n += #st.p end
					return n
				end
				pad.InputBegan:Connect(function(i)
					if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
					if total() >= 900 then win:Notify({ Title = "Sticker", Text = "The drawing is full. Undo or clear first.", Type = "warn", Duration = 3 }) return end
					drawing = i
					local p = point(i.Position)
					stroke = { c = color, t = thick, p = { p } }
					data.strokes[#data.strokes + 1] = stroke
					segment(ink, p, p, thick, hex(color), PAD)
				end)
				local moveC = Input.InputChanged:Connect(function(i)
					if not drawing or (i ~= drawing and i.UserInputType ~= Enum.UserInputType.MouseMovement) then return end
					local p, last = point(i.Position), stroke.p[#stroke.p]
					if math.abs(p[1] - last[1]) + math.abs(p[2] - last[2]) < 0.015 or total() >= 900 then return end
					stroke.p[#stroke.p + 1] = p
					segment(ink, last, p, stroke.t, hex(stroke.c), PAD)
				end)
				local endC = Input.InputEnded:Connect(function(i)
					if drawing and (i == drawing or i.UserInputType == Enum.UserInputType.MouseButton1) then drawing = nil end
				end)
				editor.Destroying:Connect(function() moveC:Disconnect() endC:Disconnect() end)
				local function close()
					editor:Destroy()
					editor = nil
					save()
					place(true)
				end
				button(card, "Undo", 12, 396, 62, 38, function() table.remove(data.strokes) paint(ink, PAD) end)
				button(card, "Clear", 80, 396, 62, 38, function() table.clear(data.strokes) data.img, link.Text = "", "" paint(ink, PAD) end)
				button(card, "Close", 148, 396, 56, 38, close)
				button(card, "Done", 210, 396, 62, 38, function()
					if data.img == "" and #data.strokes == 0 then win:Notify({ Title = "Sticker", Text = "Draw something or add a photo first.", Type = "warn", Duration = 3 }) return end
					close()
					openPlacer()
				end, true)
			end

			local sk = tab:AddSection({ Title = "My sticker", Icon = "eye" })
			sk:AddLabel("Your own sticker on screen. It shows while the window is open.", "muted")
			sk:AddButtons({
				{ Name = "Edit", Icon = "wand-sparkles", Callback = function() openEditor() end },
				{ Name = "Move and size", Icon = "move", Callback = function()
					if data.img == "" and #data.strokes == 0 then openEditor() elseif not placer then openPlacer() end
				end },
				{ Name = "Hide", Icon = "x", Callback = function() data.on = false save() place() end },
			})
		end)()

		-- freehand drawing ------------------------------------------------------------
		local dr = tab:AddSection({ Title = "Draw", Icon = "wand-sparkles" })
		local brush = 6
		local drawing, lastP = false, nil
		local pad = new("TextButton", { Name = "StudioDrawPad", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Visible = false, ZIndex = 85, Parent = win.body })
		local function target()
			local e = out.selected
			if not e or e.type ~= "draw" then
				e = add("draw")
			end
			return e
		end
		function out.addPoint(nx, ny)
			local e = target()
			if #e.pts >= 1200 then
				return false
			end
			local p = { clamp(nx, 0, 1), clamp(ny, 0, 1) }
			if lastP and math.abs(lastP[1] - p[1]) + math.abs(lastP[2] - p[2]) < 0.008 then
				return false
			end
			if lastP then
				local steps = math.min(6, math.floor((math.abs(lastP[1] - p[1]) + math.abs(lastP[2] - p[2])) / 0.012))
				for s = 1, steps do
					local q = { lastP[1] + (p[1] - lastP[1]) * s / (steps + 1), lastP[2] + (p[2] - lastP[2]) * s / (steps + 1) }
					e.pts[#e.pts + 1] = q
					e.brush = brush
					dot(e, q)
				end
			end
			e.pts[#e.pts + 1] = p
			e.brush = brush
			dot(e, p)
			lastP = p
			return true
		end
		local function fromInput(pos)
			local a, s = layer.AbsolutePosition, layer.AbsoluteSize
			if s.X <= 0 or s.Y <= 0 then
				return
			end
			out.addPoint((pos.X - a.X) / s.X, (pos.Y - a.Y) / s.Y)
		end
		local function isPress(i)
			return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
		end
		pad.InputBegan:Connect(function(i)
			if isPress(i) then
				drawing, lastP = true, nil
				fromInput(i.Position)
			end
		end)
		pad.InputChanged:Connect(function(i)
			if drawing and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				fromInput(i.Position)
			end
		end)
		win.maid:Add(UIS.InputEnded:Connect(function(i)
			if isPress(i) then
				drawing, lastP = false, nil
			end
		end))
		dr:AddToggle({ Name = "Draw mode", Description = "Drag on the window to paint. Turn off to use the UI again.", Default = false, Callback = function(v)
			pad.Visible = v
			if not v then
				drawing, lastP = false, nil
			end
		end })
		dr:AddSlider({ Name = "Brush", Min = 2, Max = 24, Step = 1, Default = 6, Suffix = " px", Callback = function(v)
			brush = v
		end })
		dr:AddButton({ Name = "New drawing", Icon = "plus", Callback = function()
			out.selected = add("draw")
		end })
		dr:AddButton({ Name = "Clear this drawing", Icon = "trash-2", Callback = selectedOr(function(e)
			if e.type == "draw" then
				e.pts = {}
				for _, d in ipairs(e._i.dots) do
					d:Destroy()
				end
				e._i.dots = {}
			end
		end) })

		---------------------------------------------------------------- place + save dialog
		local lib = tab:AddSection({ Title = "Library", Icon = "package" })
		local rowsHolder, query, kindFilter = nil, "", "All"
		local refreshLibrary
		local function nameOf(prefix)
			return prefix .. " " .. os.date("%d %b %H:%M")
		end
		local function snapshot(name, wantTheme, wantConfig, publish)
			local entry = { name = name, author = C.S.Players.LocalPlayer and C.S.Players.LocalPlayer.Name or "" }
			if wantTheme then
				entry.theme = exportTheme()
			end
			if wantConfig then
				entry.config = win:GetConfig()
			end
			local id, err = out.save(entry)
			if not id then
				win:Notify({ Title = "Save failed", Text = tostring(err), Type = "bad", Duration = 4 })
				return nil
			end
			if wantTheme then
				currentId(id)
			end
			win:Notify({ Title = "Saved", Text = name, Type = "good", Duration = 2.5 })
			if publish then
				out.publish(id)
			end
			if refreshLibrary then
				refreshLibrary()
			end
			return id
		end
		out.snapshot = snapshot

		local function saveDialog()
			local ov = new("TextButton", { Name = "StudioSave", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Text = "", ZIndex = 90, Parent = win.body })
			local card = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(330, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 91, Parent = ov })
			C.corner(card, 16)
			C.bind(card, "BackgroundColor3", "surface2")
			C.rimAccent(card, 1.6)
			C.pad(card, 18, 16, 18, 16)
			local col = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 92, Parent = card })
			C.list(col, 10)
			C.label(col, "Save as", 16, "text", { Size = UDim2.new(1, 0, 0, 22), Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 92, LayoutOrder = 1 })
			local nameBox = new("TextBox", { Size = UDim2.new(1, 0, 0, 34), Text = nameOf("My profile"), PlaceholderText = "Name", ClearTextOnFocus = false, TextSize = 13, ZIndex = 92, LayoutOrder = 2, Parent = col })
			C.corner(nameBox, 9)
			C.bind(nameBox, "BackgroundColor3", "surface")
			nameBox.BackgroundTransparency = 0
			C.bind(nameBox, "TextColor3", "text")
			local chips = new("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, ZIndex = 92, LayoutOrder = 3, Parent = col })
			local cl = C.list(chips, 8, Enum.FillDirection.Horizontal)
			cl.HorizontalAlignment = Enum.HorizontalAlignment.Center
			cl.VerticalAlignment = Enum.VerticalAlignment.Center
			local sel = { Theme = true, Config = false }
			local dlg = { }
			local amp
			local chipBtns = {}
			local function chip(label, order)
				local b = new("TextButton", { Size = UDim2.fromOffset(110, 34), Text = "", BackgroundTransparency = 0, ZIndex = 92, LayoutOrder = order, Parent = chips })
				C.corner(b, 10)
				local l = C.label(b, label, 13, "text", { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, ZIndex = 93 })
				chipBtns[label] = { b = b, l = l }
				b.MouseButton1Click:Connect(function()
					sel[label] = not sel[label]
					dlg.paint()
				end)
			end
			chip("Theme", 1)
			amp = C.label(chips, "&", 16, "text", { Size = UDim2.fromOffset(16, 34), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, ZIndex = 93, LayoutOrder = 2, NoTr = true })
			chip("Config", 3)
			local pubOn = false
			local pub = new("TextButton", { Size = UDim2.new(1, 0, 0, 30), Text = "", BackgroundTransparency = 0, ZIndex = 92, LayoutOrder = 4, Parent = col })
			C.corner(pub, 9)
			local pubL = C.label(pub, "Publish: off", 12, "muted", { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 93, NoTr = true })
			function dlg.paint()
				for label, c in pairs(chipBtns) do
					c.b.BackgroundColor3 = sel[label] and C.theme.acc1 or C.theme.surface3
					c.l.TextColor3 = sel[label] and C.theme.onAcc or C.theme.text
				end
				amp.Visible = sel.Theme and sel.Config
				pub.BackgroundColor3 = pubOn and C.theme.acc1 or C.theme.surface3
				pubL.TextColor3 = pubOn and C.theme.onAcc or C.theme.muted
				pubL.Text = C.tr("Publish") .. ": " .. C.tr(pubOn and "on (share code)" or "off")
			end
			pub.MouseButton1Click:Connect(function()
				pubOn = not pubOn
				dlg.paint()
			end)
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, ZIndex = 92, LayoutOrder = 5, Parent = col })
			local rl = C.list(row, 8, Enum.FillDirection.Horizontal)
			rl.HorizontalAlignment = Enum.HorizontalAlignment.Center
			local function btn(text, primary, fn)
				local b = new("TextButton", { Size = UDim2.new(0.5, -4, 1, 0), Text = "", BackgroundTransparency = 0, BackgroundColor3 = primary and C.theme.acc1 or C.theme.surface3, ZIndex = 92, Parent = row })
				C.corner(b, 10)
				C.label(b, text, 13, primary and "onAcc" or "text", { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, ZIndex = 93 })
				b.MouseButton1Click:Connect(fn)
				return b
			end
			function dlg.close()
				pcall(function()
					ov:Destroy()
				end)
				out.dialog = nil
			end
			function dlg.save()
				if not sel.Theme and not sel.Config then
					win:Notify({ Title = "Save as", Text = "Pick Theme, Config or both.", Type = "warn", Duration = 2.5 })
					return
				end
				local nm = string.match(nameBox.Text, "^%s*(.-)%s*$")
				if nm == "" then
					nm = nameOf("My profile")
				end
				local id = snapshot(nm, sel.Theme, sel.Config, pubOn)
				if id then
					dlg.close()
				end
			end
			btn("Cancel", false, dlg.close)
			btn("Save", true, dlg.save)
			dlg.sel, dlg.nameBox, dlg.amp, dlg.ov = sel, nameBox, amp, ov
			dlg.togglePublish = function(v)
				pubOn = v
				dlg.paint()
			end
			dlg.paint()
			out.dialog = dlg
			return dlg
		end
		out.saveDialog = saveDialog

		-- place mode: after "Done" the player drags the window where it should live, then "Done" again opens the save dialog
		local banner
		local function endPlace()
			if banner then
				pcall(function()
					banner:Destroy()
				end)
				banner = nil
			end
			out.placing = false
			saveDialog()
		end
		function out.beginPlace()
			if out.placing then
				return
			end
			out.placing = true
			pad.Visible = false
			banner = new("Frame", { Name = "StudioPlace", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(340, 48), ZIndex = 80, Parent = win.body })
			C.corner(banner, 14)
			C.bind(banner, "BackgroundColor3", "surface3")
			C.rimAccent(banner, 1.4)
			banner.BackgroundTransparency = 0
			C.label(banner, "Drag the window where you want it, then press Done", 12, "text", { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -110, 1, 0), TextWrapped = true, ZIndex = 81 })
			local d = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(84, 32), Text = "", BackgroundColor3 = C.theme.acc1, BackgroundTransparency = 0, ZIndex = 81, Parent = banner })
			C.corner(d, 10)
			C.label(d, "Done", 13, "onAcc", { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, ZIndex = 82 })
			d.MouseButton1Click:Connect(endPlace)
			out.placeDone = endPlace
		end
		local pl = tab:AddSection({ Title = "Finish", Icon = "save" })
		pl:AddButton({ Name = "Done - place and save", Icon = "check", Style = "primary", Callback = function()
			out.beginPlace()
		end })
		pl:AddLabel("Done lets you drag the window anywhere. Press Done again to choose Save as: theme, config or both.", "dim")
		pl:AddButton({ Name = "Save now (skip placing)", Callback = function()
			saveDialog()
		end })

		-- library list ----------------------------------------------------------------
		lib:AddInput({ Name = "Search", Placeholder = "name, kind or author", Callback = function(v)
			query = v or ""
			if ready then
				refreshLibrary()
			end
		end })
		lib:AddSegmented({ Name = "Show", Options = { "All", "Theme", "Config", "Both" }, Default = "All", Callback = function(v)
			kindFilter = v
			if ready then
				refreshLibrary()
			end
		end })
		rowsHolder = lib:AddCustom(10)
		rowsHolder.AutomaticSize = Enum.AutomaticSize.Y
		rowsHolder.Size = UDim2.new(1, 0, 0, 0)
		C.list(rowsHolder, 8)
		local function mini(parent, text, order, fn, danger)
			local b = new("TextButton", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, Text = "", BackgroundTransparency = 0, LayoutOrder = order, Parent = parent })
			C.corner(b, 8)
			C.bind(b, "BackgroundColor3", "surface3")
			C.pad(b, 10, 0, 10, 0)
			local l = C.label(b, text, 12, danger and "bad" or "text", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Center })
			b.MouseButton1Click:Connect(function()
				fn(l)
			end)
			return b
		end
		function refreshLibrary()
			for _, c in ipairs(rowsHolder:GetChildren()) do
				if c.ClassName == "Frame" then
					c:Destroy()
				end
			end
			local shown = 0
			for i, m in ipairs(out.list()) do
				if StudioKit.matches(m, query, kindFilter) then
					shown = shown + 1
					local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i, Parent = rowsHolder })
					C.corner(card, 12)
					C.bind(card, "BackgroundColor3", "surface")
					card.BackgroundTransparency = 0
					C.hair(card)
					C.pad(card, 12, 10, 12, 10)
					local col = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = card })
					C.list(col, 6)
					local top = new("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1, Parent = col })
					C.label(top, m.name, 13, "text", { Size = UDim2.new(1, -90, 1, 0), Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd, NoTr = true })
					local kind = (m.kind == "Both") and "Theme & Config" or m.kind
					C.label(top, kind, 11, "muted", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(86, 20), TextXAlignment = Enum.TextXAlignment.Right, NoTr = true })
					local btns = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Parent = col })
					local bl = C.list(btns, 6, Enum.FillDirection.Horizontal)
					bl.Wraps = true
					local n = 0
					local function b(text, fn, danger)
						n = n + 1
						return mini(btns, text, n, fn, danger)
					end
					if m.kind == "Both" then
						b("Use theme", function()
							out.use(m.id, "theme")
						end)
						b("Use config", function()
							out.use(m.id, "config")
						end)
						b("Use both", function()
							out.use(m.id, "both")
						end)
					elseif m.kind == "Theme" then
						b("Use theme", function()
							out.use(m.id, "theme")
						end)
					else
						b("Use config", function()
							out.use(m.id, "config")
						end)
					end
					b("Share", function()
						local en = out.read(m.id)
						if en then
							H.copyNotify(out.shareCode(en), "Share code copied")
						end
					end)
					b("Publish", function()
						out.publish(m.id)
					end)
					local armed = false
					b("Delete", function(l)
						if not armed then
							armed = true
							l.Text = C.tr("Sure?")
							task.delay(2.5, function()
								armed = false
								pcall(function()
									l.Text = C.tr("Delete")
								end)
							end)
						else
							out.delete(m.id)
							refreshLibrary()
						end
					end, true)
				end
			end
			if shown == 0 then
				local e = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Parent = rowsHolder })
				C.label(e, "Nothing here yet. Make a theme above and press Done.", 12, "dim", { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
			end
		end
		out.refresh = refreshLibrary
		local imp = tab:AddSection({ Title = "Import / publish", Icon = "globe" })
		local codeIn = imp:AddInput({ Name = "Share code", Placeholder = "CHIARO1:..." })
		imp:AddButton({ Name = "Import share code", Icon = "plus", Callback = function()
			local id, err = out.importCode(codeIn:Get())
			if id then
				codeIn:Set("", true)
				win:Notify({ Title = "Imported", Text = "Added to your library.", Type = "good", Duration = 2.5 })
				refreshLibrary()
			else
				win:Notify({ Title = "Import failed", Text = tostring(err), Type = "bad", Duration = 3.5 })
			end
		end })
		imp:AddInput({ Name = "Publish endpoint", Placeholder = "optional https:// URL you run", Flag = "studio.endpoint" })
		imp:AddInput({ Name = "Active profile", Placeholder = "set automatically", Flag = "studio.current", Callback = function(v)
			if v and v ~= "" and not out._loading then
				out._loading = true
				pcall(out.use, v, "theme")
				out._loading = false
			end
		end })
		imp:AddLabel("Chiaro has no server. Publish gives you a share code (and posts it to your own endpoint if you set one).", "dim")
		ready = true
		refreshLibrary()
		refreshSel()
		return out
	end
end

--[[ Chiaro Hub — demo hub built on the Chiaro library: Home / Performance / Aim / Profile / Server / Settings ]]
local function runHub(Chiaro, X)
	local S = Chiaro.S
	local Players, RunService, UIS, Stats, Market, Teleport = S.Players, S.Run, S.UIS, S.Stats, S.Market, S.Teleport
	local lp = Players.LocalPlayer
	local new, clamp = Chiaro.new, Chiaro.clamp
	local startT = os.clock()

	Chiaro.addLanguage("id", "Indonesia", ID_DICT)
	Chiaro.setLanguage(Chiaro.detectLanguage())

	local sp = { Set = function() end, Finish = function() return 0 end }
	local function step(frac, text)
		sp:Set(frac, text)
	end
	step(0.08, "Building window")

	local win = Chiaro:CreateWindow({
		Title = "RenVersal",
		Subtitle = "v" .. tostring(CONFIG.VERSION),
		Theme = "Monochrome",
		ConfigFolder = "RenVersal",
		ToggleKey = Enum.KeyCode.Unknown,
		ClampToScreen = true,
		StartHidden = true,
	})
	local maid = win.maid
	if X and X.onWin then X.onWin(win) end
	win:SetProfile({ userId = lp.UserId, username = lp.Name, display = lp.DisplayName })

	------------------------------------------------------------ helpers
	local function copy(text)
		local fn = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard) or (Clipboard and Clipboard.set)
		if fn then
			local ok = pcall(fn, text)
			return ok
		end
		return false
	end
	local function copyNotify(text, what)
		if copy(text) then
			win:Notify({ Title = "Copied", Text = what or text, Type = "good", Duration = 2 })
		else
			win:Notify({ Title = "Clipboard unavailable", Text = "This executor has no clipboard function.", Type = "warn" })
		end
	end
	local function executorName()
		local ok, a, b = pcall(function()
			if identifyexecutor then
				return identifyexecutor()
			end
		end)
		if ok and a then
			return tostring(a) .. (b and (" " .. tostring(b)) or "")
		end
		return "Unknown"
	end
	local function enumName(e)
		local s = tostring(e)
		return (string.match(s, "([%w_]+)$")) or s
	end
	local function fpsKey(v)
		return v >= 55 and "good" or (v >= 30 and "warn" or "bad")
	end
	local function pingKey(v)
		return v <= 80 and "good" or (v <= 160 and "warn" or "bad")
	end
	local function link(primary, quick)
		primary.Changed:Connect(function(v)
			quick:Set(v, true)
		end)
		quick.Changed:Connect(function(v)
			primary:Set(v)
		end)
	end

	local avatarImages = {}
	task.spawn(function()
		local ok, img = pcall(function()
			return (Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150))
		end)
		if ok and img then
			for _, l in ipairs(avatarImages) do
				if l.Parent then
					l.Image = img
				end
			end
			avatarImages.url = img
		end
	end)
	local function avatar(parent, size)
		local f = new("ImageLabel", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 0, Image = avatarImages.url or "", Parent = parent })
		Chiaro.corner(f, size)
		Chiaro.bind(f, "BackgroundColor3", "surface3")
		Chiaro.rim(f, 1.5)
		avatarImages[#avatarImages + 1] = f
		return f
	end

	------------------------------------------------------------ metrics
	local HIST = 240
	local M = { fps = 60, ping = 0, mem = 0, fpsH = {}, pingH = {}, memH = {}, rows = {}, paused = false, ring = {}, ringI = 0, ringN = 0, fps1 = 60, window = 120, count = 0 }

	local function readPing()
		local ok, v = pcall(function()
			return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		if ok and type(v) == "number" and v > 0 then
			return v
		end
		local ok2, p = pcall(function()
			return lp:GetNetworkPing()
		end)
		if ok2 and type(p) == "number" then
			return p * 1000
		end
		return nil
	end
	local function readMem()
		local ok, v = pcall(function()
			return Stats:GetTotalMemoryUsageMb()
		end)
		if ok and type(v) == "number" then
			return v
		end
		return nil
	end
	local function push(arr, v)
		arr[#arr + 1] = v
		if #arr > HIST then
			table.remove(arr, 1)
		end
	end
	local function summ(arr)
		local n = #arr
		if n == 0 then
			return nil
		end
		local sum, mn, mx = 0, math.huge, -math.huge
		for _, v in ipairs(arr) do
			sum = sum + v
			if v < mn then
				mn = v
			end
			if v > mx then
				mx = v
			end
		end
		return { now = arr[n], avg = sum / n, min = mn, max = mx, n = n }
	end
	local function percentile(arr, p)
		local n = #arr
		if n == 0 then
			return nil
		end
		local c = table.clone(arr)
		table.sort(c)
		return c[clamp(math.ceil(p * n), 1, n)]
	end
	local function jitter(arr)
		local n = #arr
		if n < 2 then
			return 0
		end
		local from = math.max(2, n - 20)
		local s, c = 0, 0
		for i = from, n do
			s = s + math.abs(arr[i] - arr[i - 1])
			c = c + 1
		end
		return s / c
	end
	local function onePercentLow()
		local n = M.ringN
		if n < 10 then
			return M.fps
		end
		local c = {}
		for i = 1, n do
			c[i] = M.ring[i]
		end
		table.sort(c, function(a, b)
			return a > b
		end)
		local k = math.max(1, math.floor(n * 0.01))
		local s = 0
		for i = 1, k do
			s = s + c[i]
		end
		return 1 / math.max(s / k, 1e-6)
	end

	------------------------------------------------------------ state shared with tabs
	local UI = {}
	local aim = {
		enabled = false, mode = "Hold", part = "Head", fov = 160, showFov = true, origin = "Center", maxDist = 500,
		team = true, visible = true, sticky = true, smooth = 8, button = true, toggled = false, btnDown = false, target = nil,
	}
	local hud = { on = false }

	-- Home ------------------------------------------------------------------
	step(0.2, "Home")
	local home = win:AddTab({ Name = "Dashboard", Icon = "layout-grid" })
	if __rvT1_1.U then __rvT1_1.U.win = win end
	do
		do
			local gs = home:AddSection({ Title = "Game", Icon = "layout-grid" })
			pcall(function() gs.titleLabel.Parent.Visible = false end)
			local shot = gs:AddCustom(168)
			local back = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(20, 22, 28), ScaleType = Enum.ScaleType.Crop, Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=420&h=420", Parent = shot })
			Chiaro.corner(back, 12)
			local pic = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = "rbxthumb://type=Asset&id=" .. game.PlaceId .. "&w=768&h=432", ZIndex = 2, Parent = shot })
			Chiaro.corner(pic, 12)
			local shade = new("Frame", { Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 3, Parent = shot })
			Chiaro.corner(shade, 12)
			new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.15, 1), Parent = shade })
			local title = new("TextLabel", { Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 22), BackgroundTransparency = 1, Text = "Loading game name...", Font = Enum.Font.GothamBlack, TextSize = 16,
				TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.6, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4, Parent = shot })
			task.spawn(function()
				local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
				title.Text = ok and type(info) == "table" and info.Name or game.Name
			end)
		end
		local sec = home:AddSection({ Title = "Your profile", Icon = "user" })
		UI.meSec = sec
		-- one card: the background picture sits behind the profile, the counters and the latency charts
		local f = sec.frame
		local inner = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 2, Parent = f })
		for _, c in ipairs(f:GetChildren()) do
			if c:IsA("UIListLayout") or c:IsA("UIPadding") then c.Parent = inner end
		end
		sec.titleLabel.Parent.Parent = inner
		sec.body.Parent = inner
		UI.meBg = f
		local card = sec:AddCustom(42)
		local hello = Chiaro.label(card, "", 17, "text", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -4, 0, 22), Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
		local sub = Chiaro.label(card, "", 12, "muted", { Position = UDim2.fromOffset(2, 24), Size = UDim2.new(1, -4, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd })
		UI.hello, UI.helloSub = hello, sub
		local h = tonumber(os.date("%H")) or 12
		local part = (h < 5 and "Good night") or (h < 12 and "Good morning") or (h < 18 and "Good afternoon") or "Good evening"
		hello.Text = string.format("%s, %s", part, lp.DisplayName)

		sec.order = 3
		local tierRow = sec:AddCustom(64)
		UI.tierL = Chiaro.label(tierRow, "Free tier. Upgrade to Premium to access exclusive features.", 12, "text", { Size = UDim2.new(1, -4, 0, 32), TextWrapped = true })
		local ask = new("TextButton", { Position = UDim2.fromOffset(0, 36), Size = UDim2.fromOffset(176, 26), BackgroundColor3 = Color3.fromRGB(247, 210, 130), Text = "What are the features?", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromRGB(38, 28, 8), Parent = tierRow })
		Chiaro.corner(ask, 13)
		local feats = sec:AddCustom(0)
		feats.Size, feats.AutomaticSize, feats.Visible = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y, false
		Chiaro.list(feats, 4)
		for i, x in ipairs({
			{ "globe", "Online list", "See who is using RenVersal right now and which game they are in." },
			{ "user", "Join any player", "Teleport into the server another user is in." },
			{ "users", "Bring", "Pull another user into your server." },
			{ "search", "Find Players", "Search for a player and locate their server." },
			{ "sparkles", "Avatar", "Extra avatar tools: copy and change looks." },
			{ "activity", "Stats", "Usage statistics for the script." },
			{ "zap", "Troll", "Playful effects on other RenVersal users." },
			{ "message-circle", "Global announce", "Send a message to every RenVersal user." },
			{ "settings", "All Tools", "Every utility in the Tools page." },
			{ "gem", "PAID USER badge", "One purchase. No subscription, no renewals." },
		}) do
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 40), LayoutOrder = i, Parent = feats })
			Chiaro.corner(row, 9)
			Chiaro.bind(row, "BackgroundColor3", "surface2")
			Chiaro.icon(row, x[1], 16, "text", { Position = UDim2.fromOffset(10, 12) })
			Chiaro.label(row, x[2], 12, "text", { Position = UDim2.fromOffset(34, 4), Size = UDim2.new(1, -40, 0, 16), Font = Enum.Font.GothamBold })
			Chiaro.label(row, x[3], 11, "muted", { Position = UDim2.fromOffset(34, 21), Size = UDim2.new(1, -40, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd })
		end
		ask.MouseButton1Click:Connect(function()
			feats.Visible = not feats.Visible
			ask.Text = feats.Visible and "Hide the features" or "What are the features?"
		end)
		sec.order = 5

		local tiles = sec:AddMetrics({
			{ Name = "FPS", Icon = "pulse" },
			{ Name = "Ping", Icon = "signal" },
			{ Name = "Players", Icon = "users" },
			{ Name = "Session", Icon = "clock" },
		}, { Cols = 4, NarrowCols = 2 })
		UI.tiles = tiles
		if X and X.dashLive then X.dashLive(home, UI) end

		local q = home:AddSection({ Title = "Quick actions", Icon = "zap", Half = true })
		UI.qAim = q:AddToggle({ Name = "Aim assist", Description = "Mirror of the Aim tab switch" })
		UI.qHud = q:AddToggle({ Name = "FPS / ping capsule", Description = "Small movable overlay" })
		q:AddButtons({
			{ Name = "Copy report", Icon = "copy", Callback = function()
				copyNotify(UI.report(), "Performance report copied")
			end },
			{ Name = "Rejoin", Icon = "refresh-cw", Callback = function()
				UI.rejoin()
			end },
		})
		local tips = home:AddSection({ Title = "Tips", Icon = "info", Half = true })
		UI.tips = tips:AddLabel("")
		local pinSec = home:AddSection({ Title = "Pinned", Icon = "pin" })
		local pinHold = pinSec:AddCustom(1)
		pinHold.Size = UDim2.new(1, 0, 0, 0)
		pinHold.AutomaticSize = Enum.AutomaticSize.Y
		Chiaro.list(pinHold, 4)
		function UI.rebuildPins()
			for _, c in ipairs(pinHold:GetChildren()) do
				if c:IsA("GuiObject") then
					c:Destroy()
				end
			end
			local ents = win:PinnedEntries()
			if #ents == 0 then
				Chiaro.label(pinHold, "Nothing pinned yet. Press Ctrl + K, then tap the pin icon on any result.", 12, "dim", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
				return
			end
			for i, e in ipairs(ents) do
				local row = new("TextButton", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = i, Text = "", BackgroundTransparency = 0, Parent = pinHold })
				Chiaro.corner(row, 9)
				Chiaro.bind(row, "BackgroundColor3", "surface2")
				Chiaro.label(row, e.name, 13, "text", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.5, -12, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
				Chiaro.label(row, e.sub or "", 11, "dim", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -40, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd })
				local un = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Text = "", Parent = row })
				Chiaro.icon(un, "pin", 14, "text", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
				row.MouseButton1Click:Connect(function()
					win:_spotPick(e)
				end)
