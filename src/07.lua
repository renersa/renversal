				end
			end)
			if not ok then dayL.Text = os.date("%H:%M:%S", now) end
		end
		bind(RunService.RenderStepped, function()
			if state.daytime then dayRefresh(false) end
		end)
		day.MouseButton1Click:Connect(function()
			if U.dayHeld then U.dayHeld = false return end
			click()
			state.dayDate = not state.dayDate
			dayRefresh(true)
			saveSoon()
		end)
		U.dayRefresh = dayRefresh
		dayRefresh(true)
	end

	-- ===== open button =====
	local openBtn = mk("TextButton", { Size = UDim2.fromOffset(50, 50), Position = UDim2.new(0, 16, 0.5, -25), BackgroundColor3 = BG, BackgroundTransparency = 1, Text = "", TextSize = 28, TextColor3 = TXT, Font = FONTB, AutoButtonColor = false, ZIndex = 10 }, gui)
	openBtn.Visible = false
	-- old logo (round) is still kept: enable via Settings -> "Old button logo"
	__rvT1_3.oldWrap = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BG, BorderSizePixel = 0, Visible = false, ZIndex = 10 }, openBtn)
	corner(__rvT1_3.oldWrap, 25)
	__rvT1_3.logo = imgOver(__rvT1_3.oldWrap, CONFIG.LOGO, nil, CONFIG.LOGO_ALT)
	corner(__rvT1_3.logo, 25)
	__rvT1_3.logo.ScaleType = Enum.ScaleType.Crop
	__rvT1_3.openStroke = acc(mk("UIStroke", { Thickness = 2.5, Color = WHITE }, __rvT1_3.oldWrap), "Color")
	TweenService:Create(__rvT1_3.openStroke, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Thickness = 5 }):Play()
	__rvT1_3.openGrad = mk("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.5, C3(90, 90, 90)), ColorSequenceKeypoint.new(1, WHITE) }) }, __rvT1_3.openStroke)
	do
	-- new logo: RenVersal symbol, transparent background + sweeping shine
	local newWrap = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 10 }, openBtn)
	local NEWLOGO = 106917090788608
	local mine = ((getgenv and getgenv()) or _G).__rvLogo
	local nImg = mine and mk("ImageLabel", { BackgroundTransparency = 1, Image = mine }, newWrap) or imgOver(newWrap, NEWLOGO, nil, NEWLOGO)
	nImg.ZIndex = 11
	nImg.ImageColor3 = C3(215, 215, 215)
	nImg.ScaleType = Enum.ScaleType.Fit
	nImg.AnchorPoint, nImg.Position, nImg.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.86)
	local nShine = mk("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = nImg.Image, ZIndex = 12, ScaleType = Enum.ScaleType.Fit }, newWrap)
	nShine.AnchorPoint, nShine.Position, nShine.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.86)
	corner(newWrap, 25)
	local nShineG = mk("UIGradient", { Rotation = 25, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) }, nShine)
	task.spawn(function()
		while nImg.Parent do
			if nShine.Image ~= nImg.Image then nShine.Image = nImg.Image end
			task.wait(1)
		end
	end)
	-- kilau tambahan (bintang kecil) berkedip di sekitar simbol
	nImg.BorderSizePixel, nShine.BorderSizePixel, newWrap.BorderSizePixel = 0, 0, 0
	function U.applyLogoMode()
		local old = state.logoOld == true
		__rvT1_3.oldWrap.Visible = old
		newWrap.Visible = not old
	end
	U.applyLogoMode()
	bind(RunService.RenderStepped, function()
		if not newWrap.Visible then return end
		local t = os.clock()
		local br = 0.5 + 0.5 * math.sin(t * 1.8)
		nImg.ImageColor3 = Color3.fromRGB(205 + math.floor(50 * br), 205 + math.floor(50 * br), 205 + math.floor(50 * br))
		nShineG.Offset = Vector2.new(((t * 0.55) % 2.4) - 1.2, 0)
	end)
	end

	-- ===== panel =====
	__rvT1_3.PW, __rvT1_3.PH = 660, 420
	local holder = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(state.uiW, state.uiH), BackgroundTransparency = 1, Visible = false, ZIndex = 5 }, gui)
	__rvT1_3.fit = mk("UIScale", {}, holder)
	__rvT1_3.shadow = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 28, 1, 28), BackgroundColor3 = BLACK, BackgroundTransparency = 0.55, BorderSizePixel = 0 }, holder)
	corner(__rvT1_3.shadow, 30)
	local panel = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ClipsDescendants = true }, holder)
	local pop = mk("UIScale", { Scale = 1 }, panel)
	__rvT1_3.panelCorner = corner(panel, th0.corner)
	__rvT1_3.panelGrad = mk("UIGradient", { Rotation = 90 }, panel)
	__rvT1_3.panelStroke = mk("UIStroke", { Color = WHITE, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, panel)
	__rvT1_3.strokeGrad = mk("UIGradient", { Rotation = 45 }, __rvT1_3.panelStroke)

	-- background image layer
	local bgImg = mk("ImageLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		Image = "", ImageTransparency = 0.35, ScaleType = Enum.ScaleType.Crop, ZIndex = 0,
	}, panel)
	bgImg.Visible = false
	-- kilauan background (geser)
	__rvT1_3.bgShine = mk("Frame", {
		Size = UDim2.new(0.35, 0, 1.4, 0), Position = UDim2.fromScale(-0.4, -0.2),
		BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, BorderSizePixel = 0, Rotation = 18, ZIndex = 1,
	}, panel)
	mk("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 0.85),
			NumberSequenceKeypoint.new(0.5, 0.55),
			NumberSequenceKeypoint.new(0.55, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 0,
	}, __rvT1_3.bgShine)
	if not state.outMig then
		if state.outThick == 2.5 then state.outThick = 1.2 end
		state.outMig = true
	end
	local function applyLook()
		local th = THEMES[state.theme] or THEMES[1]
		local selc = U.accCol()
		local a, b = selc, state.accFollow and selc:Lerp(BLACK, 0.65) or C3(255, 236, 236)
		__rvT1_3.strokeGrad.Color = ColorSequence.new(WHITE, BLACK)
		__rvT1_3.panelStroke.Thickness = state.outThick
		local g1, g2 = th.g1, th.g2
		if state.bgCustom then g1, g2 = fromHex(state.bgA) or g1, fromHex(state.bgB) or g2 end
		__rvT1_3.panelGrad.Color = ColorSequence.new(g1, g2)
		__rvT1_3.panelGrad.Rotation = state.bgRot
		panel.BackgroundTransparency = state.bgTrans
		-- background image from asset id
		local id = tostring(state.bgImageId or ""):gsub("%D", "")
		if id ~= "" and #id >= 5 then
			bgImg.Image = "rbxassetid://" .. id
			bgImg.Visible = true
			bgImg.ImageTransparency = 0.25 + (state.bgTrans or 0) * 0.5
		else
			bgImg.Visible = false
			bgImg.Image = ""
		end
		__rvT1_3.bgShine.Visible = state.bgShine == true
		__rvT1_3.bgShine.BackgroundTransparency = math.clamp(0.97 - 0.12 * (tonumber(state.shine) or 1), 0.35, 0.99)
	end
	bind(RunService.RenderStepped, function()
		if state.outAnim and holder.Visible then __rvT1_3.strokeGrad.Rotation = (os.clock() * 22.5) % 360 end
		__rvT1_3.openGrad.Rotation = (os.clock() * 70) % 360
		-- kilauan background geser kiri→kanan
		if holder.Visible and state.bgShine ~= false then
			local x = (os.clock() * 0.12) % 1.6 - 0.4
			__rvT1_3.bgShine.Position = UDim2.fromScale(x, -0.2)
		end
	end)

	-- ===== header =====
	local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1 }, panel)
	-- judul di tengah atas UI
	local title = lab(header, "", 18, FONTK, TXT, UDim2.new(0.5, -90, 0, 4), UDim2.fromOffset(180, 22))
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.Position = UDim2.new(0.5, 0, 0, 2)
	title.Size = UDim2.fromOffset(200, 22)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.RichText = true
	title.ZIndex = 8
	-- shine ONLY on the font (UIGradient on TextLabel) + rises on hover/finger
	local titleWrap = mk("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 7),
		Size = UDim2.fromOffset(200, 24),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 9,
	}, header)
	title.Parent = titleWrap
	do
		local gl = lab(header, "", 9, FONT, DIM, UDim2.new(0.5, 0, 0, 52), UDim2.fromOffset(240, 12))
		gl.AnchorPoint = Vector2.new(0.5, 0)
		gl.TextXAlignment = Enum.TextXAlignment.Center
		gl.TextTruncate = Enum.TextTruncate.AtEnd
		gl.ZIndex = 8
		local function setG(n) gl.Text = tostring(n or U.gameName or "") end
		U.onGameName = setG
		task.spawn(function() for _ = 1, 40 do if alive() and U.gameName and U.gameName ~= "Loading game name..." then setG() return end task.wait(0.5) end end)
	end
	-- all text white (except the title); dark text (on bright buttons) is left alone
	;(function()
		local function lum(c) return c.R * 0.3 + c.G * 0.59 + c.B * 0.11 end
		local busy = false
		local function fix(o)
			if not (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) then return end
			if o == title or o:IsDescendantOf(titleWrap) then return end
			if state.theme and THEMES[state.theme] and THEMES[state.theme].name == "Ivory" then return end
			local function apply()
				if busy then return end
				local c = o.TextColor3
				if lum(c) > 0.2 and c ~= Color3.new(1, 1, 1) then
					busy = true
					o.TextColor3 = Color3.new(1, 1, 1)
					busy = false
				end
			end
			apply()
			o:GetPropertyChangedSignal("TextColor3"):Connect(apply)
		end
		for _, d in ipairs(gui:GetDescendants()) do fix(d) end
		gui.DescendantAdded:Connect(function(d) task.defer(fix, d) end)
	end)()
	-- dua simbol RenVersal mengorbit (mengelilingi) judul: elips, depan-belakang bergantian
	do
		local symH = {}
		for i = 1, 2 do
			local hs = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1, ZIndex = 9 }, titleWrap)
			local mine = ((getgenv and getgenv()) or _G).__rvLogo
			local im = mine and mk("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = mine }, hs) or imgOver(hs, 106917090788608, nil, 106917090788608)
			im.ZIndex = 9
			im.ScaleType = Enum.ScaleType.Crop
			corner(im, 12)
			symH[i] = { f = hs, im = im }
		end
		bind(RunService.RenderStepped, function()
			if not holder.Visible then return end
			local t = os.clock() * 1.6
			for i, o in ipairs(symH) do
				local a = t + (i - 1) * math.pi
				local depth = math.sin(a)             -- -1 belakang ... 1 depan
				local sz = 30 + 8 * depth
				o.f.Size = UDim2.fromOffset(sz, sz)
				o.f.Position = UDim2.new(0.5, math.cos(a) * 74, 0.5, depth * 5)
				local z = depth > 0 and 11 or 6
				o.f.ZIndex = z
				o.im.ZIndex = z
				o.im.ImageTransparency = depth > 0 and 0 or 0.35
			end
		end)
	end
	title.Position = UDim2.fromOffset(0, 0)
	title.Size = UDim2.fromScale(1, 1)
	title.AnchorPoint = Vector2.new(0, 0)
	local titleGrad = mk("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.42, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.58, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.4, 0),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.6, 0),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Rotation = 0,
	}, title)
	__rvT1_3.titleLift = 0
	__rvT1_3.titleGlow = mk("UIStroke", { Thickness = 1, Color = WHITE, Transparency = 1 }, title)
	__rvT1_3.TITLE_Y = 7
	-- shine sweeps over the title; the title bobs up and down following the passing shine. Strength set by state.shine (0 - 3).
	local function band(cx, w, base, peak)
		local t1 = math.clamp(cx - w, 0.001, 0.996)
		local t2 = math.clamp(cx, t1 + 0.001, 0.998)
		local t3 = math.clamp(cx + w, t2 + 0.001, 0.999)
		return {
			ColorSequenceKeypoint.new(0, base), ColorSequenceKeypoint.new(t1, base),
			ColorSequenceKeypoint.new(t2, peak), ColorSequenceKeypoint.new(t3, base), ColorSequenceKeypoint.new(1, base),
		}, { t1, t2, t3 }
	end
	bind(RunService.RenderStepped, function()
		if not holder.Visible then return end
		local ok, pos = pcall(function() return UserInputService:GetMouseLocation() end)
		if not ok or not pos then return end
		local abs = titleWrap.AbsolutePosition
		local sz = titleWrap.AbsoluteSize
		local inside = pos.X >= abs.X and pos.X <= abs.X + sz.X and pos.Y >= abs.Y and pos.Y <= abs.Y + sz.Y
		local k = math.clamp(tonumber(state.shine) or 1, 0, 3)
		local bell = 0
		if state.titleShine ~= false and k > 0 then
			local cx
			if inside then
				cx = math.clamp((pos.X - abs.X) / math.max(1, sz.X), 0, 1)
			else
				-- sweep every ~2.6 sec: shine runs left to right, then a short pause
				local ph = (os.clock() % 2.6) / 2.6
				cx = ph < 0.62 and (-0.2 + (ph / 0.62) * 1.4) or -2
			end
			local w = 0.08 + 0.05 * math.min(k, 2)
			local lo = math.clamp(232 - 22 * math.min(k, 2), 180, 232) -- the higher k, the dimmer the base text so the shine contrasts more
			local base = Color3.fromRGB(lo, lo + 4, lo + 16)
			if cx > -0.3 and cx < 1.3 then
				local keys, t = band(cx, w, base, WHITE)
				titleGrad.Color = ColorSequence.new(keys)
				titleGrad.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(t[1], 0.12),
					NumberSequenceKeypoint.new(t[2], 0), NumberSequenceKeypoint.new(t[3], 0.12), NumberSequenceKeypoint.new(1, 0.12),
				})
				bell = math.sin(math.pi * math.clamp(cx, 0, 1))
			else
				titleGrad.Color = ColorSequence.new(base)
				titleGrad.Transparency = NumberSequence.new(0.12)
			end
			__rvT1_3.titleGlow.Thickness = 0.5 + 0.7 * k
			__rvT1_3.titleGlow.Transparency = math.clamp(1 - bell * (0.35 + 0.22 * k), 0.15, 1)
		else
			titleGrad.Color = ColorSequence.new(WHITE)
			titleGrad.Transparency = NumberSequence.new(0)
			__rvT1_3.titleGlow.Transparency = 1
		end
		local target = inside and 1 or bell
		__rvT1_3.titleLift = __rvT1_3.titleLift + (target - __rvT1_3.titleLift) * 0.3
		local amp = 2 + 3 * math.min(math.max(k, 0.4), 2)
		titleWrap.Position = UDim2.new(0.5, 0, 0, __rvT1_3.TITLE_Y - math.floor(amp * __rvT1_3.titleLift + 0.5))
	end)
	-- left: avatar + username (where the title used to be)
	local avatarBtn = mk("TextButton", { Position = UDim2.fromOffset(12, 22), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = SURF2, Text = "", AutoButtonColor = false, ZIndex = 5 }, header)
	corner(avatarBtn, 18)
	acc(mk("UIStroke", { Thickness = 2, Color = WHITE }, avatarBtn), "Color")
	__rvT1_3.avatar = mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150", ZIndex = 6 }, avatarBtn)
	corner(__rvT1_3.avatar, 18)
	__rvT1_3.verPill = mk("TextLabel", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 3, 1, 3), Size = UDim2.fromOffset(28, 12), BackgroundColor3 = C3(20, 14, 16), Text = "v" .. CONFIG.VERSION, Font = FONT, TextSize = 7, TextColor3 = C3(255, 255, 255), ZIndex = 7 }, avatarBtn)
	corner(__rvT1_3.verPill, 6)
	local nameRow = mk("Frame", { Position = UDim2.fromOffset(56, 22), Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 6 }, header)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, nameRow)
	local userLbl = lab(nameRow, player.DisplayName or player.Name, 13, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.fromOffset(200, 18))
	userLbl.LayoutOrder = 1
	userLbl.TextTruncate = Enum.TextTruncate.AtEnd
	userLbl.AutomaticSize = Enum.AutomaticSize.X
	userLbl.Size = UDim2.fromOffset(0, 18)
	mk("UISizeConstraint", { MaxSize = Vector2.new(170, 18) }, userLbl)
	__rvT1_3.subLbl = lab(header, "@" .. player.Name .. "  ·  ID " .. tostring(player.UserId), 10, FONT, DIM, UDim2.fromOffset(56, 40), UDim2.fromOffset(220, 16))
	__rvT1_3.subLbl.TextTruncate = Enum.TextTruncate.AtEnd
	-- tag status di kanan display name: Creator (merah-putih) / Exclusive (violet mewah) / Free (putih polos)
	;(function()
		local function raw2(class, props, parent)
			local o = Instance.new(class)
			for k, v in pairs(props) do o[k] = v end
			o.Parent = parent
			return o
		end
		local tag = raw2("Frame", { LayoutOrder = 2, Position = UDim2.fromOffset(120, 23), Size = UDim2.fromOffset(34, 15), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 6 }, nameRow)
		raw2("UICorner", { CornerRadius = UDim.new(0, 7) }, tag)
		local stroke = raw2("UIStroke", { Thickness = 1, Color = WHITE, Transparency = 0.2, Enabled = false }, tag)
		local grad = raw2("UIGradient", { Enabled = false, Rotation = 20 }, tag)
		local tl = raw2("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "FREE", Font = FONTK, TextSize = 9, TextColor3 = WHITE, ZIndex = 7 }, tag)
		local glint = raw2("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(-0.3, 0, 0.5, 0), Size = UDim2.new(0, 7, 2, 0), Rotation = 22, BackgroundColor3 = WHITE, BackgroundTransparency = 0.55, BorderSizePixel = 0, Visible = false, ZIndex = 8 }, tag)
		local kind
		local function place()
			-- position set by UIListLayout (tag always to the right of the name, doesn't cover it)
		end
		userLbl:GetPropertyChangedSignal("TextBounds"):Connect(place)
		userLbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
		local function apply(k)
			if k == kind then return end
			kind = k
			if k == "Creator" then
				tl.Text = "CREATOR"
				tag.Size = UDim2.fromOffset(56, 15)
				tag.BackgroundTransparency = 0
				tag.BackgroundColor3 = Color3.fromRGB(18, 14, 6)
				grad.Enabled = false
				stroke.Enabled = true
				stroke.Color = Color3.fromRGB(245, 200, 96)
				stroke.Transparency = 0.1
				glint.Visible = true
			elseif k == "Exclusive" then
				tl.Text = "PREMIUM"
				tag.Size = UDim2.fromOffset(64, 15)
				tag.BackgroundTransparency = 0
				tag.BackgroundColor3 = WHITE
				grad.Color = ColorSequence.new(Color3.fromRGB(8, 92, 84), Color3.fromRGB(16, 104, 140))
				grad.Enabled = true
				stroke.Enabled = true
				stroke.Color = Color3.fromRGB(66, 230, 190)
				stroke.Transparency = 0.2
				glint.Visible = true
			else
				tl.Text = "FREE"
				tag.Size = UDim2.fromOffset(34, 15)
				tag.BackgroundTransparency = 1
				grad.Enabled = false
				stroke.Enabled = false
				glint.Visible = false
			end
			tl.TextColor3 = k == "Creator" and Color3.fromRGB(255, 226, 140) or WHITE
			userLbl.TextColor3 = k == "Creator" and Color3.fromRGB(255, 216, 113) or (k == "Exclusive" and Color3.fromRGB(98, 240, 200) or TXT)
			place()
		end
		task.spawn(function()
			local tick = 0
			while alive() and tag.Parent do
				local k = "Free"
				if isCreator and not isGuest then k = "Creator"
				elseif isGuest or (U.paidMap and U.paidMap[tostring(player.UserId)]) then k = "Exclusive" end
				apply(k)
				tick = tick + 1
				if glint.Visible and tick % 4 == 0 then
					glint.Position = UDim2.new(-0.3, 0, 0.5, 0)
					TweenService:Create(glint, TweenInfo.new(0.85, Enum.EasingStyle.Quad), { Position = UDim2.new(1.3, 0, 0.5, 0) }):Play()
				end
				task.wait(0.8)
			end
		end)
	end)()
	-- Exclusive promo popup (only for Free users; can be turned off permanently)
	;(function()
		if state.exPromoOff then return end
		task.spawn(function()
			-- tunggu loading screen RV selesai
			local t0 = os.clock()
			while alive() and os.clock() - t0 < 60 do
				local found = false
				pcall(function()
					local host = (gethui and gethui()) or game:GetService("CoreGui")
					found = host:FindFirstChild("RVLoading") ~= nil
				end)
				if not found and os.clock() - t0 > 2 then break end
				task.wait(0.5)
			end
			task.wait(1.5)
			local w0 = os.clock()
			while alive() and not U.joinAsked and os.clock() - w0 < 45 do task.wait(0.5) end
			if not alive() or state.exPromoOff or not gui or not gui.Parent then return end
			local today = math.floor(os.time() / 86400)
			if state.promoDay == today then return end
			state.promoDay = today
			pcall(saveSoon)
			local hasPrem = (isCreator and not isGuest) or (U.paidMap and U.paidMap[tostring(player.UserId)])
			local C3 = Color3.fromRGB
			local SLIDES = {
				{ tag = "Community", icon = "users", a = C3(45, 212, 191), b = C3(190, 242, 100), title = "Join the RenVersal community",
					body = "Get update news, report bugs and vote on the next features.", cta = "Join community",
					go = function() if U.joinCommunity then U.joinCommunity(true) end end },
				{ tag = "Discord", icon = "message-circle", img = "115850622101118", a = C3(96, 165, 250), b = C3(103, 232, 249), title = "Hang out on Discord",
					body = "Fast support, release notes and giveaways from the creators.", cta = "Copy invite",
					go = function()
						if setclipboard and pcall(setclipboard, CONFIG.DISCORD or "https://discord.gg/NZJVrbXhup") then U.note("Discord invite copied")
						else U.note(CONFIG.DISCORD or "https://discord.gg/NZJVrbXhup") end
					end },
			}
			if not hasPrem and not isGuest then
				SLIDES[#SLIDES + 1] = { tag = "Premium", icon = "gem", a = C3(251, 146, 60), b = C3(253, 224, 71), title = "Go Premium, keep it forever",
					perks = { "Online list, Find Players, join any players", "Bring, Troll, Global announce and every tool", "Avatar tools and full stats", "Diamond badge on your RV tag" },
					cta = "Get Premium", go = function() if U.goExclusive then U.goExclusive() end end }
			end
			-- real squircle: a 9-sliced superellipse image, rounded corners if the executor cannot load it
			local function unb64(d)
				local t, out, buf, bits = {}, {}, 0, 0
				local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
				for i = 1, 64 do t[abc:sub(i, i)] = i - 1 end
				for ch in d:gmatch("[%w+/]") do
					buf = (buf * 64 + t[ch]) % 16777216
					bits += 6
					if bits >= 8 then
						bits -= 8
						out[#out + 1] = string.char(math.floor(buf / 2 ^ bits) % 256)
					end
				end
				return table.concat(out)
			end
			local function asset(name, data)
				local ok, id = pcall(function()
					local gca = getcustomasset or getsynasset
					if makefolder and isfolder and not isfolder("RenVersal") then makefolder("RenVersal") end
					local path = "RenVersal/" .. name .. "_v1.png"
					writefile(path, unb64(data))
					return gca(path)
				end)
				return ok and id or nil
			end
			local SQ = asset("squircle", "iVBORw0KGgoAAAANSUhEUgAAAKAAAACgCAYAAACLz2ctAAAIwklEQVR42u2dPYxc1RWAv7mzixWsNebHyDYgUdkgubCd2J0jFAWRIlJoSCxR0CClSgMdSkdaaFxZQUIUyAYaojRBSBGKO29iu7DknwoJs7ZswhpbENnenZfinWuuX2a8szszb5zd75OednZn9u/ON+fcc+59bzpVVdECHSDFx14cTWaALcDOOLYC+4v79wOPAlX8HIA5YDcbmwvAzbidx2YROFU85hRwHViI4waw1OdnpTiqeI4mLkdnggJm6QCWG/c9BuwB9gLPxu0dwPaQahMyCW6FrFeAy8BZ4EvgTNz+tvH4bnycmIyTEDC/ispX2BxwEDgUx76IZoOoiqMUup/knQ0uVTVAjqrPON1vrBaB08CJOE4WkTVnqEHZ64EQMKfYHO22AC8ALwMvAk83Hl/+M80B6hisJiZrvxd4KrJV5hLwOfAp8EWk7RwVq3GJOA4Bc6rN4u0BXgMON6TLwpXzQXmw5MyptinkJeA48EGk6iziyKl5VAG7DfHeAF4FHmpI1+8VJg82/Z6728CHwLsNEZfbFrBTVLRPAn8Efl+ItxR/mFFu/UTH5ZgHZhGPAn8CrhaVc9WGgKnI/4eBd6Jtkqtd0+v6T9O5Ol4A3oz03HRjaJlWm3J7UWD8GTgW8i3FH2fUW990iiJkKZ77Y+HCloacY4+AOdfvAP4CHDDVGhGL1DwP/Ia6vzj0vDCtUr4DwL8K+WaUb8NHxJlwoXRjedhIOEwEzPIdBP5G3UBeXm2olXVPdmIR+BV1I3vFSLiSgKmodM8C25RPhpDwGnVb7upKhUlaIbwCbAb+qnyyiqnatnBm80orW2mI6Hck0u+S8smQEi6FM0eKZvaqUnA2+bfAR8AdYNaxlVWQnfkd8PGg+WA/AfMqxyPAeeCJNfYMhQ2/lAfwDfAc8B19VkvSfVLv21F8VMonrG13VBUOvT0oFTcjYP6mXVH1JvfcCaPvVexFVXyRH/cQ9I2AnfiGt6gbjJXyCaM1qqtw6a1+PpURMKfe56l3xs4a/WSMUfAO9U74c2VvMPWZD75OfU5GT/lkTFGwF0693sy8OQLmUDlHfZbVdrfGywROBbhCfRbjzexcahj5c+rdLs79ZBJzwR3h2F3nmkXIK9zbwxFhzH3BV5pFSLYzN563GwFlQmm4E2k4N6Y75QknPwv5LD5kksXI9nANIJUCHjL9Sktp+FApYK8oQKx8ZdJRsHStl08of5y6SYjrvsJk14cJ1x4HlvMXnqO+GpXzP2ljHrg1nLtr5F7nf9LyPHBvKeAux0VaZlcp4G4LEGm5ENmdBXyYHy+toYDSloA7gYcT9barpxRQWhbwKWA2Ac9Qb5WpHBuhvWW5TcAzKULhZiOgtBwBNwM7E3VPRmQabE3UF5MBe4BC673AA2mUy6uKjMiyAsrUBTxgASJTKkQOJOorGYlMg22J+nxNkWlwx/fvkGmS0oB3TRRpg6WyEW0RIm0XIVs7VUtvGCwyjjeqEVFAUUARBRQFFFFAUUARBRQFFFFAUUARBRQFFFFAUUARBRQFFFFAUUARBRQFFAUUUUBRQBEFFAUUUUBRQBEFFAUUUUBRQBEFFAUUUUBRQBEFFAUUUUBRQBEFFAUUUUBRQBEFFAUUUUBRQBEFFAUUUUBRQBEFFAUUBRRRQFFAEQUUBRRRQFFAEQUUBRSZoIAX4nblcEhLZNcuJOC6AsqUBLyegBnHQ6bETAJ6joNMiV4CZh0HmRKzCbjmOMiUuJaAeYsQmVIRMp+AruMhU6KrgDJ1AeddFRGmswI3XzaiRdrmegIWgO8tRKTlAuR7YCEBXwG3gI5jIy3RCee+SsAd4GsjoLQcAb8G7iTgh0jDCihtCrgA/JCrEbdkSetbscpy+KLjIi1zsRTwDPYChVZ7gGfKT85T9wOTaVgmnH5z7/l8FrAL/Bs4HQ9yf6BMiuzW6XCum4oo+A8LEWmpAMmupXJH9AnngdLS/O9EuSM6C/hP4IrzQJnw/O9KuHZXwCrmgd8Bn8Udy46XjJns1GfhWheomun2E9OwTDj9flJ+sVNVVV4croA56g719mLRWGRcxccVYDdwMzuXigfMxB3H4k7TsIwz/XbCrZvhWlVGwBwie8Dz1H2a2fgmo6CMGv0q6l1X+4BzhWv3zPV6MTE8B3xUPkiE0ZrPKZw6F471mnPAMgpWwC7gbHxuFJRRo18P2EO9AaFTCpgG2HoBOGoUlDFFv6Ph1P/41IyAFBHvEeoF4ydszcgI677fAM9R9/6q5iJHGhA2O8Ai8Id4jBWxrKXyTeHQYtHqY5grpC7HZPFj4P2oiJccUxmSpXDm/XCoOyiI9UvBzVT8E+DvwMFCTBFWCF4ngV8A/+mXeocRsOwNPhlV8TYllCHkuxZV79WVCtk0xESyGz/o15HLu84J5T7yLYYrV5s9v7VeJb8MqS8Bl+Nz54RSzvm64cZL4cpQgSqt0u554KfxcSZ+sXsH2dCN5qVwoXRj6CyZ1hBiLwO/BN6LX9xRxA0rXicceC+cuLzaKdpKRcj9ChOAw8A7wM5G78elu/UrXq8oQheAN4HjfdyY2Dsl9UKwFL94H3AEuB1/mBFxfUe8bjzXR+K5P14EnVUv264lApaU4XYP8AbwKvBQIWteD3Qpj/+7pbTmc3cb+BB4l7otx6hdkVEFpIiGpYivRXp+us8/1DFNP9DpteoTMC5FpPugIV5v1Ew3DgHLdF7upN4CvAC8DLzYkLEUslx16XgqQCtb4yvuXZ3ol6EuAZ8DnwJfADcK8apx7ZIap4A0/pmyTzhHvZR3KI59wKND7COrGpF20HKhe+4Gy9bvBd6PReqd8CfiOEm9fT4z0wgaPKgCNlNzv9M8H4tUvRd4Nm7voD4Zag7YZLCaCLdCqivRMjkLfEl9oaCzwLd95viMI9VOQ8B+Mnbu8yqaibS9M46twP7i/v0RNavilTxHfZbVRuZCEanKrXSnisecor4g0EIcNwasZKViV3yvjU7GfwEQrmalJYGpCAAAAABJRU5ErkJggg==")
			local GLOW = asset("glow", "iVBORw0KGgoAAAANSUhEUgAAAKAAAACgCAYAAACLz2ctAAATMElEQVR42u2d63KjuhKF1TLJ+z/vxKjPn8kuHVVfVrfABo+oonBsJ7HFx+qrBDFzeeFGJ7yfyr+98UHvmXl/etsuBB6d8Fq5AcD8gr9Nwf9LrwKRTlZASrxOwb9FH66QnHw98jy/6yI5A8AoEHTQez7BbM+YUwSs7HtOg/FIAKNmkkDg6EA47w5gBiBOvuZ9Hr4KgBHwtJ8JgI9AQGfV8cogepBkH/OEKvI7AaQEeGQAmH0too53DEJQQCy4oq9FQOR3AEhJ8MbnyAEOPaLqeHcAPfgyRwZhnglkDk3DRHw6BCDkcRTGu5phDkCYgez3MQ1pGuv/kpDWYWFc+WwAkZOaAS76cwQ+unkQwgkIx8fIzwT4egRAGFLD7UD4NAg98Ah8zfubiHk+O6l9hNm1INTMowcfO/CxA1YPHylAptRwO9jkamqHwBXds4p4JwWcUbyZHTXLbKgeBOF2EnwR4Grw+SiIkcDkagroARgBrwWfR+Gb8gu3yQDEUrwIeNHHiK94NxWMqp8HYBseV+V5AkCUImUKBjMpAOkg+Kryc3+sxmuoKiJqeIUImYMQRlWvCY+lIw2Pm/B3yqQSmlBukxUOz9xW4FiBnyMgahBeWQVR9fPg08AbH/8qYhtAHNWwACAWIIpWX8tEwQh8CHDaTqWUhwEk6h9aUfI76sWROq8X5XoASsBxKWUXnm8DiM1Q3+bkCAlM6bgAUhI+z7SO+yPwvKWIHoQzqZl35f0sv8+DrymgVQW8XRg7C8iWgFCEcksqXwnAZwH2EIB7gCB6iojkCd8JIQKfp4ANUL5fwNrf8dyF50kBsQetB7gKEBYBvlQUHPH9EPgeDnjaYw1QyTRLvuEnAygFC5Ly7cLxF8L973jtguLtwth5EKZ8wS2ofh58/eMRvBE0aa/Kz5IakgBhPTAifncAwiCAmsmV4NsVCHsQ+6M0RizAWAA1hBTwiByfp3D9vhnPSzD2QHsARiPid6dhIpGvBuAuQLh3zz8F8CT3Ze/GYxdUkBxrAqdpsqU4AkyupXSbc7QUsjp+IRqM3E0BvaCjGfCNyvfsjtb47c5nH1WQZ0pxaO+epHhSkIFA1+8aiJugpiiEqBm+qg/oKaAH36h6z8H3q3+f0y5a5HM3ZVwtU/zfYzQKjpreqoCnwfclPK8pohWU9J+lKAP6rrpwtv7Lg99l+X6Sv7d14D061dsDKaxilOM8c5yuBRMAY0T9JOikxx6ESHrmSBNML55ohJhgL92yD6r3C2E/jk/l4qVgZC7NP+ZoJcRSCM2kVQVEC7wv8GhBOPqZVjDyaSbYCz5GADX4KpBDtT7b2MhahZKeFRn/9zhaivMU8GFA+DWAJv0cgbCCg5lp2z8aykwZLqKAu+D/efBVI3VVFDeA//4NqRtnHO9UKc5KuRQn/4co4AjfNwiipYJahaQ4Psqd0jCjD+jl/cZI91lK+TGCuKJAp10AVfmZDBUUE9VbYOaYp4CW3/dlgPctvG75hJ4fiJjgu+YBm1L90AAc1e9HGK8C5POQnRIqSFug9kuA/xcB8Vs5Wiro5QVnAXwFhNFZbxEApehXUz9pXLSUzxhx16HBlQwVNGvD20QVZMb09hB+KxBK/iCSjvkXEtFI+uXpjBUZaRZ26s79sRoqyGfkASX1ewDqtyngjRBaphhRwAqW4l41cZ0nIdTqwJ4CalGvFe32vqaX7H50AGoqGO6GQSofBLRYjQloLQL+dlTwaADvpIBnAFiNXJ+kbtyZ8zZ01LTh72oqaE5q35zlMiw1rEH/z/IBJRX8dvzAGshpZVIwr1TAaCoGMcGo+nkJ7r6XsCnwVaFJwVv00s0DRkpwkgpuigp+Of6g5AtGFPBO/t+sH2gpoDU2Beyk7tVvbGiowamzHGlGyDYgZFTwW0nLfAcBtJoRrrBoER+ogppS7Ua7VQFMO2LOJQglFbT8QDUI0WTam26JwuflBj0F3JyumDuqX1YFpaCgj4CR0ho77VsohJbyFcXswx3RZPQAEtCIoOUCtRrxtxEJHx2AXHFlhJlARLsoi9BCNYL35aRyEMtThfYstyOaQPAIbEStRh+glxfclFrx6E9mApCrrBc4Y4q9QKQCqtccE74ZteT+/O7C+DenhMuRSkg0ET3TjOo1KHiluIj/d4cgJOMH0pCP04KO/velyslmNDJ4DcEafOxNSkLalCighpG+wMguAYhWQO6+PqDUENAG5WlGnq85Pt/Wqd8jkXONjD1LaRgt6ECnY1ZnhtvmQPkwgEP8EM8JvuMSvVp3NAtViHEOh2WyR1MrnZOnM1sxknulSCmOAn2AUVMszfewAI2kYJAr8K6r5Fv5QHQeR59I7pWuh20DAw9veqz2mULzgtFUjNcdg/qHiFpqJrjvAaw3h8+DsJX/7w1EUy1bB+DDAa4Cvh6yUplXWYPWhvGaUiNKiJjqhzILLhqA3M3/s+7vxoJTT8MqVtLfqZ3y7eBCAHVS+azJYBxpRohMTq9Js1wBH+/hrBejzYS7q/IRuEp9v+ikZnJZAPEBCoAH3cw8bLZKcbPrPdfA/gi+Hx2ET7pPiOS8j314o+r17zn6HKALzGsMsRSEIHccokR39FE7Al0Fc39XS0SjF8m46kBTVqooQufyGeeDAuZXXTl1A1IUSFSsOaWeSaYAfBb0JZB8vpqJnfk7ZDSDVhBCSix5gqS+ChCdE7I4Ueb2CjWxSmp0eV804vqU+wVbQQl1GQApSV0DrpK30Gj0VhrFCkbQUlxJ1IstmBDznblfCH0IdMVYGo2U5TGiXezoAvLRZZA9njiThsm0anlfIvJF0cWSPuFWrVZwos25JUEpaUIYaCLfZ50vPupOSdn7gURvQoN88fIhwCHpmCMWkTrzPIXHP7s4UQmmZo64DZcXmZcAnJ9giovScZK5R9/M+UHGXz0nNQAcJVQRWeQo6sBmoq1PhBG9IEtgvCNuFlrAMIGsiU5hDyLULBSnc/nuFY2rqKWnVOhdSgu4blCo+7wecJ+4GV+kTEj4AjI+PhRoOI743mmhqAFTFgEuu+RbSZhWWuCFTHU58HxlWVEBzOT/ZlQwOnDlg/N9sxBS5MQfeL4y+UAXwHfNIEt9ibWlxOPVSlyiAEZMYCQhnDHdtOA7/EKOmGGa+D2K+IBHKU80slo+3vsbHyLB4mH/u16sVancpKPlrj7i5bp96qSzSyfnr9Z2/XGd4qK+ua+NFnhvB5He2eNYy3EOb7TqcZcG0n/BLKPzwGd8+dMAXD7d8hkvD+Da1rYAXNsCcG1rWwCubQG4trUtANe2AFzbAnBta1sArm0BuLa1LQDXtgBc29oWgGtbAK5tbQvAtS0A17a2BeDaFoBrW9sCcG0LwLWtbQG4tgXg2ta2AFzbAnBta1sArm0BWJCbrvAa8nKXG+TwXQBkYNduO7/gvAZkyLmyzu1bAOSTrrYF4mtu/8UnnMdTARyvijNgWSC+Drwz1DTMRX2D6i2f8YN9uuj/qSeBh/gQV4P+05VvxpefYWAKQASW7AeOQMkLxFRgeMTYe4IyxU+dIJjfNHBry58XPvG8pV6vk1+CJ1Iz2YE6Mwi6u4/HByoier54Rjxq8MQfIefW72ZdgKV2MfCOOl9ZVg6JgmfVT8sBMviFlvrFx4eNXOARKpiOgjkIHuqURqsjRcnML+DmhIKdcxjJWFjnMnK+eFRA74ph5wqzPrj1gRn4XWsw/8Uo2QPDGzsGz0kJCE3EL/zvuS0h6xYQfNBenKtrfI6Ez0z/QEIZuSDPPj9ZF8oFMKp22t7A56I7BT8zfXAS+Qi4jjhP4c+/lVjRGpVn5Au04JdEAhYy4OTyeSkXngwsWuA8Ia6Sd74gAFkxaQWQ+egXbcPjfkeBJMH0fpIp9ny9iMJJ49smhCGa/2MPQA2+jJw35Qs1ZbegrX+P1B0lP1AC71OCEy5+L19zjhaQyDnL+IomhJvjT0VSKx5E1pe19todeYCSOyD5Hfe7fWHvnJc2acGxb4HzEzHLoQrMJihfVPYbcFXN7nVQPhK+XBO+AyWA4wsGGxGfO3JxZ3cNxFKCqZpNOGGjX8VB3yPyRfbAe/tbhDbhdrG1++wUgPDqJloLvJrh8px1DlqJpWa8o+kDlkC2HL3y9mGXntv/wvToXrfuT0uCQmp+4R2CEg4o4DjeuzDWzRjn3TgviLlGq1zF8gGjpRwOXnm7MxjSADw6EKl7j2ZCuavq1A8JSrQT1xQF3B3wEAGwzpkFI5qkDiWis/m+FlDAvZTy7IDrn6sdgFaQVAXXQbvpMt0cPs/67Mb+BJ/bk/6flx8smTxgAdMsKGy/X3pTHvfKtzvAjFUR63by9Maod7aBtATcn3GcnwB4TwDIjBJC1ZHNyAFyIPRHTOvTUcBHp3w0qB8JF8VjSMloANIFocv4f16Cf3eszAjk0zkniKnWlLCg5nhTIuDIBCNNCS3YngN4v3sVAJRUr3bHqkBYHAivBCLSbYwGIBp0kR1RQA4EIup3QktxkXSLZXb741OAT1IwadBHAC3FpCBwdMG8H2p9mqBwz1LKT3f86X7WlDHjH6L1+4JUQnhQRUT1dsMX2Qb1e/wdhCpAVIHKzKNTPQ3CEvQFX6mIsw3AiNV5GtD9CLsFoxQlo2potmltBW98ZKE2y4HA4zGAJ5neqnyG37+/DdWRKkCImmG6UeRbQAukmd9fyP4Maii9xzPFO1A7RhsVxES0F5RISrgLqZRd8fMeggISoHq//08DlwJ+4DtM8YzpLaAF0gKPHr4/3WPPJGsg/v4/tC6sRsabUzuNlNtQCKsCHin/v/8fD+NvIZEw3SQI4YQP7gH4M4D3R4ERhS9apku35Ef6zHoIn52pfRq+XnWCDg3AakTOR6ngEZByyc84jAYgmg/4FOD7cXYpXaP5f+k54JsR+RJgDrWrsA7qh5hKy8/pS3SeAkYDEbqo+s0EIJoCaqY4o4KW+qGVNaghVVM9Egagdsdnd6QBjmqYXMu3mQUwAx+92PcrzoSiWQAREyyp4IwJ5mgzQnFUiQSF6uGrA4Q0RLkE/h8LQNQEX90PzPp/qAmW8oB/BAj/TPiB7FRFoCiYhT46LxfYt8jvCgRaZEqOaZcy+2gQUgEFpIslohlQwBYIQnYnEf3H8Qe9aDiaiGY0CGGlu8RSQRoGggYV1NSIAdO7dbumfkcBSBfq+csA6JXiNFNswbeD4LWCN6TCc0KQchANCmh1pVgDPg7ml1BNsQAcfcySKMtdFcCxC9qqRO1CSe2p+Hc/ARX0ktGZRap4M9RPa/zUTDApHcxWnq840XSvfJtgemd9wFeV5qKlt6wPaAGIgJg1vQ2cspEKQoqTkS+CClpt9EhUZ9WS63CkhAm+QouW2ykCmmAWAoMIhNbxCSah00v0bUYAUoyVBzQ/kLrWeQpE1QzC5/l/Z0TB9EL1yyqgFw1bPuFTqQ0jCshODdidH+xVQsgZHGl2WnFOOBtXsQeflX4ZFbAA3dF0kVowuhqYNxNuN3KCUpf0T6JZFcn/Hbo4EQfNcRmUEC3rPYSqxy+E1Ui9IM0In2KC0Unnu9AfuCs9f2g/4Aj57DLMoTyg5Si3wIm0asmP7rgPbfoZ+D45Ec0Tc3J2A7an83uZBoRwHrCAE5XK0BtYEuCNAO5dxGv1DHrBB1KKu2MekMFgRJuj8wzMmNuVaZ1WBDy9PJtXDUGi4ya8/ghMK+xBrEDeTwOwfJgCFgBALSBp4IIAuzO/OGp6GVmcCFE+KzIeVZCMq/rhgIfAR0YPINoJcxcfEAHQWplid2DUFA5tv29B05uaF4wkqsdVrJphgutwbEMA8hiW56hOxcPrA/xEAJHl2Kz5Oh6gkaXbInfI4mwUTIAaWhBKEt2D2M/x6BVwBxtZI8HHleYJo5FwdBFQBETkeQbhK2jtN7JELwErZ5GxRBoNy2ewAeKocE0xtRn4MjnAd8wJ8XKBmZVomxCkcGAVrIjqhRYlypbiEAg1EEmZXScpXHMUrwbAu3I3NNoVXQJL46GKyAHg0CmX4VuoRSshSNOCBaIEcVNWOIiCd0TkSxdZCSGamEZB5KBpbclI97BKCBurjqJpmiIsMMnDgpI8qB4F4CvJzpe7zAsuJbdYaJt4fFiaxRMpYubMnAgrstTA0PYafD6jeldbKStbF86ooQdY9DYZEfgOATALYXGUanYvgWiXbro6FhJhnnEnpOiSu+kbSmZLcdIyuF61ZDTdiDlFoEMuhHJTBSzgiY/CWIJKx8AFkZoPjSpgxHknUBUL6MvNKt6nrA84q4iRn8uE6oWi4CiAUZOcBRKFLdNuf8dFyiPwoVDOAnfIPZyzAKLK4pXBZiCjwP8sN12itwSiTD4AzpnINqdkEwBGVCaqjtHXyhtXPihvXDkBgSb7WiSlklexSQCjTr32MwVgnfHx7rpK/oyPGPEjM7m8OQU7AMBsdImmSTIqd5WVUM+ewBSFJ/LaqeCdAWD25NNB77mT2T3SHM/AWRKdzIcCcwaAs0oUBeuuanemKs6C+rL76Z0N4FGqdGby+A5ByJFJ7SPU9nYAZk/2nc3pHcz22+8g+j8pwKWmvJCMIwAAAABJRU5ErkJggg==")
			local function sq(parent, radius, color, props, alpha)
				local o
				if SQ then
					o = mk("ImageLabel", props, parent)
					o.BackgroundTransparency = 1
					o.Image, o.ImageColor3, o.ImageTransparency = SQ, color, alpha or 0
					o.ScaleType, o.SliceCenter, o.SliceScale = Enum.ScaleType.Slice, Rect.new(64, 64, 96, 96), radius / 64
				else
					o = mk("Frame", props, parent)
					o.BackgroundColor3, o.BackgroundTransparency, o.BorderSizePixel = color, alpha or 0, 0
					corner(o, math.floor(radius * 0.7))
				end
				return o
			end
			local function paint(o, color)
				if o:IsA("ImageLabel") then o.ImageColor3 = color else o.BackgroundColor3 = color end
			end

			local INK, MUTED = C3(244, 245, 248), C3(146, 150, 163)
			local back = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 300 }, gui)
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 480)
			local card = mk("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.56), Size = UDim2.fromOffset(316, 372), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 301 }, back)
			mk("UIScale", { Scale = math.clamp(math.min(vp.Y / 400, vp.X / 340), 0.6, 1) }, card)
			-- hairline rim: a slightly lighter squircle behind the body
			local rim = sq(card, 46, WHITE, { Size = UDim2.fromScale(1, 1), ZIndex = 301 })
			local rimG = mk("UIGradient", { Rotation = 90 }, rim)
			sq(card, 45, C3(15, 16, 20), { Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), ZIndex = 302 })
			local glow
			if GLOW then
				glow = mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(250, 130), BackgroundTransparency = 1, Image = GLOW, ImageTransparency = 0.72, ZIndex = 303 }, card)
			end
			local badge = sq(card, 24, WHITE, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 30), Size = UDim2.fromOffset(68, 68), ZIndex = 304 })
			local badgeG = mk("UIGradient", { Rotation = 45 }, badge)
			local icons = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 305 }, badge)
			local function text(props, txt, size, font, color)
				local l = lab(card, txt, size, font, color, props.pos, props.size, Enum.TextXAlignment.Center)
				l.ZIndex = 305
				l.TextWrapped = true
				return l
			end
			local tagL = text({ pos = UDim2.fromOffset(24, 112), size = UDim2.new(1, -48, 0, 14) }, "", 10, FONTK, MUTED)
			local titleL = text({ pos = UDim2.fromOffset(24, 130), size = UDim2.new(1, -48, 0, 48) }, "", 19, FONTK, INK)
			local bodyF = mk("Frame", { Position = UDim2.fromOffset(28, 184), Size = UDim2.new(1, -56, 0, 80), BackgroundTransparency = 1, ZIndex = 304 }, card)
			local ctaBg = sq(card, 22, WHITE, { Position = UDim2.fromOffset(22, 272), Size = UDim2.new(1, -44, 0, 44), ZIndex = 304 })
			local ctaG = mk("UIGradient", {}, ctaBg)
			local cta = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Font = FONTK, TextSize = 13, TextColor3 = C3(12, 14, 18), AutoButtonColor = false, ZIndex = 306 }, ctaBg)
			local never = mk("TextButton", { Position = UDim2.fromOffset(28, 326), Size = UDim2.fromOffset(110, 20), BackgroundTransparency = 1, Text = "Don't show again", Font = FONT, TextSize = 10, TextColor3 = C3(104, 108, 122), ZIndex = 305, TextXAlignment = Enum.TextXAlignment.Left }, card)
			local later = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -28, 0, 326), Size = UDim2.fromOffset(60, 20), BackgroundTransparency = 1, Text = "Not now", Font = FONTB, TextSize = 11, TextColor3 = C3(190, 193, 205), ZIndex = 305, TextXAlignment = Enum.TextXAlignment.Right }, card)
			local dots, cur, stamp = {}, 0, os.clock()
			local function show(i)
				cur, stamp = i, os.clock()
				local s = SLIDES[i]
				local seq = ColorSequence.new(s.a, s.b)
				badgeG.Color, ctaG.Color = seq, seq
				rimG.Color = ColorSequence.new(s.a:Lerp(C3(15, 16, 20), 0.45), C3(42, 44, 52))
				if glow then glow.ImageColor3 = s.a end
				tagL.Text, titleL.Text, cta.Text = s.tag:upper(), s.title, s.cta
				for _, c in ipairs(icons:GetChildren()) do c:Destroy() end
				if s.img and U.resolveImg then
					local im = mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ImageColor3 = C3(12, 14, 18), ZIndex = 306 }, icons)
					U.resolveImg(im, s.img)
				elseif U.mkIcon then
					pcall(function() U.mkIcon(icons, s.icon, 32, C3(12, 14, 18), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 306 }) end)
				end
				for _, c in ipairs(bodyF:GetChildren()) do c:Destroy() end
				if s.perks then
					for n, t in ipairs(s.perks) do
						local y = (n - 1) * 20
						sq(bodyF, 3, s.a, { Position = UDim2.fromOffset(0, y + 6), Size = UDim2.fromOffset(7, 7), ZIndex = 305 })
						local l = lab(bodyF, t, 11, FONTB, C3(214, 217, 226), UDim2.fromOffset(16, y), UDim2.new(1, -16, 0, 19))
						l.ZIndex = 305
					end
				else
					local l = lab(bodyF, s.body, 13, FONT, MUTED, UDim2.fromOffset(0, 2), UDim2.fromScale(1, 1), Enum.TextXAlignment.Center)
					l.ZIndex, l.TextWrapped, l.TextYAlignment = 305, true, Enum.TextYAlignment.Top
				end
				for n, d in ipairs(dots) do
					TweenService:Create(d, TweenInfo.new(0.25, Enum.EasingStyle.Quint), { Size = UDim2.fromOffset(n == i and 20 or 6, 6), BackgroundColor3 = n == i and s.a or C3(58, 61, 72) }):Play()
				end
			end
			local row = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 353), Size = UDim2.fromOffset(90, 6), BackgroundTransparency = 1, ZIndex = 304 }, card)
			mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, row)
			for n = 1, #SLIDES do
				local d = mk("TextButton", { Size = UDim2.fromOffset(6, 6), BackgroundColor3 = C3(58, 61, 72), Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = n, ZIndex = 305 }, row)
				corner(d, 3)
				d.MouseButton1Click:Connect(function() click() show(n) end)
				dots[n] = d
			end
			local closed = false
			local function close()
				if closed then return end
				closed = true
				TweenService:Create(card, TweenInfo.new(0.2), { Position = UDim2.fromScale(0.5, 0.58) }):Play()
				TweenService:Create(back, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
				task.delay(0.22, function() back:Destroy() end)
			end
			cta.MouseButton1Click:Connect(function() click() local s = SLIDES[cur] if s.tag == "Premium" then close() end task.spawn(s.go) end)
			later.MouseButton1Click:Connect(function() click() close() end)
			never.MouseButton1Click:Connect(function() click() state.exPromoOff = true saveCfg() close() end)
			show(1)
			TweenService:Create(back, TweenInfo.new(0.3), { BackgroundTransparency = 0.45 }):Play()
			TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
			task.spawn(function()
				while not closed and alive() and card.Parent do
					task.wait(0.5)
					if os.clock() - stamp > 6 then show(cur % #SLIDES + 1) end
				end
			end)
		end)
	end)()
	-- location (IP / country / city): only shown when the profile photo is clicked
	local geoInfo = { ip = "?", country = "?", city = "?", device = "?", executor = "?", loaded = false, loading = false }
	local geoPop = mk("Frame", { Position = UDim2.fromOffset(14, 72), Size = UDim2.fromOffset(350, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = BG, Visible = false, ZIndex = 200 }, gui)
	corner(geoPop, 10)
	mk("UIStroke", { Color = WHITE, Transparency = 0.55, Thickness = 1.5 }, geoPop)
	mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 132) }, geoPop)
	mk("UISizeConstraint", { MinSize = Vector2.new(0, 236) }, geoPop)
	mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, geoPop)
	__rvT4_3.geoTitle = lab(geoPop, "Device & location info", 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 18))
	__rvT4_3.geoTitle.LayoutOrder = 1
	local geoBody = lab(geoPop, "Loading...", 12, FONT, DIM, nil, UDim2.new(1, 0, 0, 90))
	geoBody.TextWrapped = true
	geoBody.TextYAlignment = Enum.TextYAlignment.Top
	geoBody.LayoutOrder = 2
	__rvT1_3.geoClose = mk("TextButton", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = SURF, Text = "Close", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 3, ZIndex = 201 }, geoPop)
	corner(__rvT1_3.geoClose, 8)
	__rvT1_3.geoClose.MouseButton1Click:Connect(function() click() geoPop.Visible = false end)
	function __rvT1_3.detectDevice()
		local ok, platform = pcall(function() return UserInputService:GetPlatform() end)
		if ok and platform then
			local n = tostring(platform.Name or platform)
			if n:find("Windows") or n:find("OSX") or n:find("Mac") or n:find("Linux") then return "PC · " .. n end
			if n:find("IOS") or n:find("Android") then return "Mobile · " .. n end
			if n:find("XBox") or n:find("PlayStation") or n:find("Console") then return "Console · " .. n end
			return n
		end
		if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
			return "Mobile / Tablet"
		elseif UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then
			return "Console"
		elseif UserInputService.KeyboardEnabled then
			return "PC"
		end
		return "Unknown"
	end
	function __rvT1_3.detectExecutor()
		local name = nil
		pcall(function()
			if identifyexecutor then
				local a, b = identifyexecutor()
				name = tostring(a or "")
				if b and tostring(b) ~= "" then name = name .. " " .. tostring(b) end
			end
		end)
		if not name or name == "" then
			pcall(function()
				if getexecutorname then name = tostring(getexecutorname()) end
			end)
		end
		if not name or name == "" then
			pcall(function()
				if syn then name = "Synapse" elseif fluxus then name = "Fluxus" elseif KRNL_LOADED then name = "Krnl" elseif is_sirhurt_closure then name = "Sirhurt" end
			end)
		end
		return (name and name ~= "") and name or "Unknown"
	end
	function __rvT1_3.paintGeo()
		geoInfo.device = __rvT1_3.detectDevice()
		geoInfo.executor = __rvT1_3.detectExecutor()
		if geoInfo.loading then
			geoBody.Text = "Game: " .. tostring(U.gameName or game.Name) .. "\nDevice: " .. tostring(geoInfo.device) .. "\nExecutor: " .. tostring(geoInfo.executor) .. "\nLoading IP / location..."
		elseif geoInfo.loaded then
			geoBody.Text = "Game: " .. tostring(U.gameName or game.Name) .. "\nDevice: " .. tostring(geoInfo.device) .. "\nExecutor: " .. tostring(geoInfo.executor) .. "\nIP: " .. tostring(geoInfo.ip) .. "\nNegara: " .. tostring(geoInfo.country) .. "\nKota: " .. tostring(geoInfo.city)
		else
			geoBody.Text = "Game: " .. tostring(U.gameName or game.Name) .. "\nDevice: " .. tostring(geoInfo.device) .. "\nExecutor: " .. tostring(geoInfo.executor) .. "\nFailed to load location.\nTry clicking again."
		end
	end
	function __rvT1_3.fetchGeo()
		if geoInfo.loading then return end
		geoInfo.loading = true
		__rvT1_3.paintGeo()
		task.spawn(function()
			local body = nil
			pcall(function()
				body = __rvT1_1.get("http://ip-api.com/json/?fields=status,message,country,regionName,city,query")
			end)
			if not body then
				pcall(function()
					local req = httpReq and httpReq()
					if req then
						local ok, r = pcall(req, { Url = "http://ip-api.com/json/?fields=status,message,country,regionName,city,query", Method = "GET" })
						if ok and type(r) == "table" then body = r.Body end
					end
				end)
			end
			local d = nil
			pcall(function() d = HttpService:JSONDecode(body or "") end)
			if type(d) == "table" and (d.status == "success" or d.query) then
				geoInfo.ip = tostring(d.query or "?")
				geoInfo.country = tostring(d.country or "?")
				geoInfo.city = tostring(d.city or "?")
				geoInfo.region = tostring(d.regionName or "?")
				geoInfo.loaded = true
			else
				-- fallback ipify + (no city)
				local ipb = nil
				pcall(function() ipb = __rvT1_1.get("https://api.ipify.org") end)
				if type(ipb) == "string" and #ipb > 0 then
					geoInfo.ip = ipb:gsub("%s+", "")
					geoInfo.country, geoInfo.city = "?", "?"
					geoInfo.loaded = true
				else
					geoInfo.loaded = false
				end
			end
			geoInfo.loading = false
			if geoPop.Visible then __rvT1_3.paintGeo() end
			if U.geoPublish then U.geoPublish() end
		end)
	end
	-- rough location (country / province / city, NO IP) is only shared with the creator if the user turns on "Share rough location with creator"
	function U.geoPublish()
		if not (CONFIG.PRESENCE_URL and U.fb) then return end
		if state.geoShare and geoInfo.loaded then
			U.fb("PUT", "geo/" .. player.UserId, { n = player.Name, c = geoInfo.country, r = geoInfo.region, y = geoInfo.city, t = os.time() })
		elseif not state.geoShare then
			U.fb("DELETE", "geo/" .. player.UserId)
		end
	end
	function U.geoSync()
		if state.geoShare and not geoInfo.loaded then __rvT1_3.fetchGeo() else task.spawn(U.geoPublish) end
	end
	function U.geoShow(title, text)
		__rvT4_3.geoTitle.Text = title
		geoBody.Text = text
		geoPop.Visible = true
	end
	avatarBtn.MouseButton1Click:Connect(function()
		click()
		geoPop.Visible = not geoPop.Visible
		__rvT4_3.geoTitle.Text = "Device & location info"
		if geoPop.Visible then
			if U.avPreview then
				local gp = U.geoPv
				if gp and gp.frame and gp.frame.Parent then gp.refresh() else U.geoPv = U.avPreview(__rvT4_3.geoTitle, { size = UDim2.fromOffset(110, 214), pos = UDim2.new(1, 12, 0, -2), order = 0, z = 201 }) end
			end
			if not geoInfo.loaded and not geoInfo.loading then __rvT1_3.fetchGeo() else __rvT1_3.paintGeo() end
		end
	end)
	task.delay(3, function() if state.geoShare and U.geoSync then U.geoSync() end end)
	task.spawn(function()
		while alive() and gui and gui.Parent do
			__rvT1_3.avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
			task.wait(60)
		end
	end)

	local tabBtns, currentTab = {}, 1
	local pageFx, pageSet, pageCreator, renderCreator
	local coolMsg, pageTools
	function __rvT1_3.styleTabs()
		for i, b in ipairs(tabBtns) do
			local on = (i == currentTab)
			b.BackgroundColor3 = on and TXT or SURF
			b.TextColor3 = on and INK or DIM
		end
	end
	restyle[#restyle + 1] = __rvT1_3.styleTabs
	local function setTab(i)
		if __rvT1_3.velaTab then return __rvT1_3.velaTab(i) end
		currentTab = i
		pageFx.Visible = (i == 1)
		pageSet.Visible = (i == 2)
		if pageTools then pageTools.Visible = (i == 3) end
		if pageCreator then pageCreator.Visible = (i == 4) end
		if i == 4 and renderCreator then renderCreator() end
		__rvT1_3.styleTabs()
	end
	U.setTab = setTab
	__rvT1_3.tabNames = { "EFFECTS", "SETTINGS", "TOOLS" }
	__rvT1_3.tabNames[4] = "PREMIUM"
	__rvT1_3.tabBtns, __rvT1_3.cfg = tabBtns, CONFIG
	__rvT1_3.isExcl = function() return isCreator end
	for i, n in ipairs(__rvT1_3.tabNames) do
		local b = mk("TextButton", { Position = UDim2.fromOffset(260 + (i - 1) * 58, 28), Size = UDim2.fromOffset(56, 24), BackgroundColor3 = SURF, Text = n, Font = FONTK, TextSize = 9, TextColor3 = DIM, AutoButtonColor = false }, header)
		corner(b, 13)
		tabBtns[i] = b
		if i == 4 then b.Visible = isCreator end
		b.MouseButton1Click:Connect(function()
			click()
			setTab(i)
		end)
	end

	local cluster = mk("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0, 40), Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 }, header)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, cluster)
	local dc = mk("TextButton", { Size = UDim2.fromOffset(34, 34), BackgroundColor3 = C3(88, 101, 242), Text = "", AutoButtonColor = false, LayoutOrder = 1 }, cluster)
	corner(dc, 17)
	mk("UIStroke", { Color = WHITE, Transparency = 0.75, Thickness = 1.5 }, dc)
	__rvT1_3.dcFace = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(20, 14), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, dc)
	corner(__rvT1_3.dcFace, 7)
	for _, ex in ipairs({ 0.3, 0.7 }) do
		local eye = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(ex, 0.5), Size = UDim2.fromOffset(4, 6), BackgroundColor3 = C3(88, 101, 242), BorderSizePixel = 0 }, __rvT1_3.dcFace)
		corner(eye, 2)
	end
	imgOver(dc, CONFIG.DC_ICON, function() __rvT1_3.dcFace.Visible = false end, CONFIG.DC_ICON_ALT, 17)
	__rvT4_3.killsLbl = mk("TextLabel", { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = SURF, Text = "KILLS 0", Font = FONTB, TextSize = 12, TextColor3 = DIM, LayoutOrder = 2 }, cluster)
	corner(__rvT4_3.killsLbl, 14)
	mk("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, __rvT4_3.killsLbl)
	__rvT1_3.kSc = mk("UIScale", {}, __rvT4_3.killsLbl)
	__rvT4_1.updateKills = function()
		__rvT4_3.killsLbl.Text = T("KILLS") .. " " .. state.kills
		tween(__rvT1_3.kSc, 0.08, { Scale = 1.22 })
		task.delay(0.09, function() tween(__rvT1_3.kSc, 0.18, { Scale = 1 }, Enum.EasingStyle.Back) end)
	end
	__rvT4_1.updateKills()
	__rvT1_3.closeBtn = mk("TextButton", { Size = UDim2.fromOffset(34, 30), BackgroundColor3 = C3(196, 58, 66), Text = "X", Font = FONTK, TextSize = 14, TextColor3 = WHITE, AutoButtonColor = false, LayoutOrder = 4 }, cluster)
	corner(__rvT1_3.closeBtn, 9)
	-- DESTROY SCRIPT button (always asks for confirmation first)
	local destroyBtn = mk("TextButton", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -4), Size = UDim2.fromOffset(150, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 40 }, panel)
	do
	local dBg = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 40 }, destroyBtn)
	corner(dBg, 11)
	local dGrad = mk("UIGradient", { Rotation = 0, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C3(240, 62, 70)), ColorSequenceKeypoint.new(1, C3(172, 22, 44)) }) }, dBg)
	local dStroke = mk("UIStroke", { Color = C3(255, 150, 150), Thickness = 1.2, Transparency = 0.5 }, dBg)
	mk("Frame", { Position = UDim2.fromOffset(8, 1), Size = UDim2.new(1, -16, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 41 }, dBg)
	-- trash can icon (drawn with frames, doesn't depend on font/emoji)
	local ico = mk("Frame", { Position = UDim2.fromOffset(10, 4), Size = UDim2.fromOffset(12, 14), BackgroundTransparency = 1, ZIndex = 42 }, destroyBtn)
	mk("Frame", { Position = UDim2.fromOffset(4, 0), Size = UDim2.fromOffset(4, 2), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 42 }, ico)
	mk("Frame", { Position = UDim2.fromOffset(0, 2), Size = UDim2.fromOffset(12, 2), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 42 }, ico)
	local trashBody = mk("Frame", { Position = UDim2.fromOffset(1, 5), Size = UDim2.fromOffset(10, 9), BackgroundTransparency = 1, ZIndex = 42 }, ico)
	corner(trashBody, 2)
	mk("UIStroke", { Color = WHITE, Thickness = 1.4 }, trashBody)
	mk("Frame", { Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(1, 5), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 43 }, trashBody)
	mk("Frame", { Position = UDim2.fromOffset(6, 3), Size = UDim2.fromOffset(1, 5), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 43 }, trashBody)
	mk("TextLabel", { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -34, 1, 0), BackgroundTransparency = 1, Text = "DESTROY SCRIPT", Font = FONTK, TextSize = 10, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42 }, destroyBtn)
	destroyBtn.MouseButton1Down:Connect(function() tween(dStroke, 0.12, { Transparency = 0 }) tween(dGrad, 0.12, { Offset = Vector2.new(0.25, 0) }) end)
	destroyBtn.MouseButton1Up:Connect(function() tween(dStroke, 0.12, { Transparency = 0.5 }) tween(dGrad, 0.12, { Offset = Vector2.new(0, 0) }) end)
	destroyBtn.MouseLeave:Connect(function() tween(dStroke, 0.12, { Transparency = 0.5 }) tween(dGrad, 0.12, { Offset = Vector2.new(0, 0) }) end)
	end
	__rvT1_3.destroyAsk = nil
	function __rvT1_3.askDestroy()
		if __rvT1_3.destroyAsk and __rvT1_3.destroyAsk.Parent then return end
		local ov = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 0.4, Text = "", AutoButtonColor = false, ZIndex = 600 }, gui)
		__rvT1_3.destroyAsk = ov
		local dlg = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(340, 196), BackgroundColor3 = BG, Active = true, ZIndex = 601 }, ov)
		corner(dlg, 16)
		mk("UIStroke", { Color = C3(214, 70, 78), Thickness = 1.6 }, dlg)
		mk("UISizeConstraint", { MaxSize = Vector2.new(9999, 9999), MinSize = Vector2.new(260, 150) }, dlg)
		mk("TextLabel", { Position = UDim2.fromOffset(18, 14), Size = UDim2.new(1, -36, 0, 26), BackgroundTransparency = 1, Text = "{i:trash-2}  Destroy script?", Font = FONTK, TextSize = 17, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 602 }, dlg)
		mk("TextLabel", { Position = UDim2.fromOffset(18, 46), Size = UDim2.new(1, -36, 0, 84), BackgroundTransparency = 1, Text = "All UI, effects, auras and catalog items will be removed and the script connections shut down. Execute the script again to use it.", Font = FONT, TextSize = 12, TextColor3 = DIM, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 602 }, dlg)
		local no = mk("TextButton", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, -16), Size = UDim2.new(0.5, -24, 0, 38), BackgroundColor3 = SURF2, Text = "Cancel", Font = FONTB, TextSize = 13, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 602 }, dlg)
		corner(no, 11)
		local yes = mk("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -16), Size = UDim2.new(0.5, -24, 0, 38), BackgroundColor3 = C3(206, 62, 72), Text = "Yes, destroy", Font = FONTK, TextSize = 13, TextColor3 = WHITE, AutoButtonColor = false, ZIndex = 602 }, dlg)
		corner(yes, 11)
		no.MouseButton1Click:Connect(function() click() ov:Destroy() end)
		ov.MouseButton1Click:Connect(function() ov:Destroy() end)
		yes.MouseButton1Click:Connect(function()
			click()
			ov:Destroy()
			teardown(true)
		end)
	end
	U.askDestroy = __rvT1_3.askDestroy
	__rvT1_1.reexec = function(notify)
		if __rvT1_1.reexecBusy then return end
		__rvT1_1.reexecBusy = true
		task.spawn(function()
			local from = CONFIG.RELOAD_URL
			local ok, body = pcall(function() return __rvT1_1.get(from .. "?t=" .. os.time()) end)
			local chunk, why
			if ok and type(body) == "string" and #body > 0 then chunk, why = loadstring(body) end
			if not chunk then
				__rvT1_1.reexecBusy = false
				return notify("Could not download the script" .. (why and ": it has an error" or ""), "bad")
			end
			-- only unload once the new copy is known to compile
			teardown(true)
			pcall(function() if getgenv then getgenv().__rvSkipVideo = true end end)
			task.wait(0.6)
			chunk()
		end)
	end
	destroyBtn.MouseButton1Click:Connect(function() click() __rvT1_3.askDestroy() end)

	-- popover discord
	local dcPop = mk("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 56), Size = UDim2.fromOffset(280, 104), BackgroundColor3 = SURF, Visible = false, ZIndex = 30 }, panel)
	corner(dcPop, 12)
	mk("UIStroke", { Color = C3(88, 101, 242), Thickness = 1.5 }, dcPop)
	__rvT1_3.dpIc = mk("Frame", { Position = UDim2.fromOffset(12, 6), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = C3(88, 101, 242), BorderSizePixel = 0, ZIndex = 31 }, dcPop)
	corner(__rvT1_3.dpIc, 11)
	imgOver(__rvT1_3.dpIc, CONFIG.DC_ICON, nil, CONFIG.DC_ICON_ALT, 11)
	lab(dcPop, "Discord server", 13, FONTK, TXT, UDim2.fromOffset(42, 8), UDim2.new(1, -54, 0, 18)).ZIndex = 31
	__rvT4_3.dcBox = mk("TextBox", { Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -24, 0, 28), BackgroundColor3 = SURF2, Text = CONFIG.DISCORD, ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 12, TextColor3 = TXT, ZIndex = 31 }, dcPop)
	corner(__rvT4_3.dcBox, 8)
	__rvT4_3.dcBox:GetPropertyChangedSignal("Text"):Connect(function() if __rvT4_3.dcBox.Text ~= CONFIG.DISCORD then __rvT4_3.dcBox.Text = CONFIG.DISCORD end end)
	__rvT5_3.dcCopy = mk("TextButton", { Position = UDim2.fromOffset(12, 66), Size = UDim2.new(1, -24, 0, 28), BackgroundColor3 = C3(88, 101, 242), Text = "Copy link", Font = FONTK, TextSize = 12, TextColor3 = WHITE, AutoButtonColor = false, ZIndex = 31 }, dcPop)
	corner(__rvT5_3.dcCopy, 8)
	__rvT5_3.dcCopy.MouseButton1Click:Connect(function()
		click()
		__rvT5_3.dcCopy.Text = copyText(CONFIG.DISCORD) and "Copied" or "Press & hold the link above to copy"
		task.delay(2, function() __rvT5_3.dcCopy.Text = "Copy link" end)
	end)
	dc.MouseButton1Click:Connect(function()
		click()
		dcPop.Visible = not dcPop.Visible
	end)

	local body = mk("Frame", { Position = UDim2.fromOffset(12, 68), Size = UDim2.new(1, -24, 1, -92), BackgroundTransparency = 1 }, panel)
	pageFx = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, body)
	pageSet = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, body)

	-- ===== kontrol umum =====
	local sliderActive, activeScroller, sliderTok = nil, nil, 0
	local function sliderRow(parent, order, text, lo, hi, get, set, fmt, scr)
		local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = SURF, LayoutOrder = order }, parent)
		corner(f, 10)
		lab(f, text, 12, FONTB, TXT, UDim2.fromOffset(10, 4), UDim2.new(0.6, 0, 0, 20))
		local val = mk("TextBox", { Position = UDim2.new(0.6, 0, 0, 4), Size = UDim2.new(0.4, -10, 0, 20), BackgroundTransparency = 1, Text = "", Font = FONTK, TextSize = 12, TextColor3 = DIM, TextXAlignment = RIGHT, ClearTextOnFocus = false, ZIndex = 4 }, f)
		local track = mk("Frame", { Position = UDim2.new(0, 10, 0, 33), Size = UDim2.new(1, -20, 0, 6), BackgroundColor3 = SURF2, BorderSizePixel = 0 }, f)
		corner(track, 3)
		local fill = acc(mk("Frame", { Size = UDim2.fromScale(0.5, 1), BorderSizePixel = 0 }, track))
		corner(fill, 3)
		local knob = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = TXT, BorderSizePixel = 0, ZIndex = 2 }, track)
		corner(knob, 8)
		local hitBtn = mk("TextButton", { Position = UDim2.new(0, 4, 0, 22), Size = UDim2.new(1, -8, 0, 24), BackgroundTransparency = 1, Text = "", ZIndex = 3 }, f)
		local myTok = 0
		local function show(v)
			local a = math.clamp((v - lo) / (hi - lo), 0, 1)
			fill.Size = UDim2.fromScale(a, 1)
			knob.Position = UDim2.fromScale(a, 0.5)
			if not val:IsFocused() then val.Text = tostring(fmt(v)) end
		end
		-- tap the number -> type it yourself (digits only, limited to min..max; display unit, e.g. % or degrees)
		local kScale = 1
		val.Focused:Connect(function()
			local cur = get()
			local d = tonumber(tostring(fmt(cur)):match("%-?%d+%.?%d*"))
			kScale = (d and cur ~= 0) and (d / cur) or 1
			val.Text = d and tostring(d) or string.format("%.2f", cur)
			val.TextColor3 = TXT
		end)
		val:GetPropertyChangedSignal("Text"):Connect(function()
			if val:IsFocused() then
				local t = val.Text:gsub("[^%d%.%-]", "")
				if t ~= val.Text then val.Text = t end
			end
		end)
		val.FocusLost:Connect(function()
			val.TextColor3 = DIM
			local n = tonumber(val.Text)
			if n then
				local nv = math.clamp(n / (kScale ~= 0 and kScale or 1), lo, hi)
				show(nv)
				set(nv)
			else show(get()) end
		end)
		local function fromInput(input)
			-- use the track's absolute position ONLY for this slider
			local x = input.Position.X
			local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			local v = lo + a * (hi - lo)
			show(v)
			set(v)
		end
		hitBtn.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			-- isolation: unique token, two sliders can't be dragged at once
			sliderTok += 1
			myTok = sliderTok
			sliderActive = function(inp)
				if myTok ~= sliderTok then return end
				fromInput(inp)
			end
			activeScroller = scr
			if scr then scr.ScrollingEnabled = false end
			click()
			fromInput(input)
		end)
		syncs[#syncs + 1] = function() show(get()) end
		show(get())
	end
	bind(UserInputService.InputChanged, function(input)
		if not sliderActive then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			sliderActive(input)
		end
	end)
	bind(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliderTok += 1 -- invalidate all active sliders
			sliderActive = nil
			if activeScroller then activeScroller.ScrollingEnabled = true end
			activeScroller = nil
		end
	end)

	local function syncAll()
		for _, s in ipairs(switches) do s() end
		for _, s in ipairs(syncs) do s() end
	end
	U.syncAll = syncAll
	local function switchRow(parent, order, text, key, onChange)
		local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = order }, parent)
		corner(b, 10)
		lab(b, text, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -64, 1, 0))
		local track = mk("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(38, 20), BackgroundColor3 = SURF2, BorderSizePixel = 0 }, b)
		corner(track, 10)
		local knob = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = TXT, BorderSizePixel = 0 }, track)
		corner(knob, 8)
		switches[#switches + 1] = function()
			local on = state[key]
			tween(track, 0.15, { BackgroundColor3 = on and byName[state.selected].color or SURF2 })
			tween(knob, 0.15, { Position = on and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
		end
		b.MouseButton1Click:Connect(function()
			click()
			state[key] = not state[key]
			syncAll()
			if onChange then onChange(state[key]) end
			saveSoon()
		end)
	end
	local function cycleRow(parent, order, text, getText, step)
		local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = order }, parent)
		corner(b, 10)
		lab(b, text, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(0.5, 0, 1, 0))
		local val = acc(lab(b, "", 12, FONTK, TXT, UDim2.fromScale(0.4, 0), UDim2.new(0.6, -10, 1, 0), RIGHT), "TextColor3")
		syncs[#syncs + 1] = function() val.Text = getText() end
		val.Text = getText()
		b.MouseButton1Click:Connect(function()
			click()
			step()
			syncAll()
			saveSoon()
		end)
	end

	-- ===== halaman EFFECTS =====
	local left = mk("Frame", { Position = UDim2.fromOffset(0, 34), Size = UDim2.new(0, 410, 1, -34), BackgroundTransparency = 1 }, pageFx)
	local sbox = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF }, left)
	corner(sbox, 10)
	lab(sbox, "{i:search}", 14, FONTB, DIM, UDim2.fromOffset(10, 0), UDim2.fromOffset(20, 32))
	__rvT1_3.searchBox = mk("TextBox", { Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -44, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Search effects (name / category)...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT }, sbox)
	__rvT1_3.chipRow = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X }, left)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, __rvT1_3.chipRow)
	local grid = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 1, -70), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, left)
	mk("UIGridLayout", { CellSize = UDim2.fromOffset(126, 70), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	mk("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, grid)

	local cards, starRefs, chipBtns = {}, {}, {}
	local function applyFilter()
		local q = __rvT1_3.searchBox.Text:lower()
		for _, e in ipairs(EFFECTS) do
			local ok = true
			if state.cat == "FAV" then ok = (favs[e.name] == true)
			elseif state.cat ~= "ALL" then ok = (e.cat == state.cat) end
			if ok and q ~= "" then
				ok = (e.name:lower():find(q, 1, true) ~= nil) or ((e.cat or ""):lower():find(q, 1, true) ~= nil)
			end
			cards[e.name].b.Visible = ok
		end
		grid.CanvasPosition = Vector2.zero
	end
	__rvT1_3.searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)
	local function styleChips()
		for n, c in pairs(chipBtns) do
			local on = (n == state.cat)
			c.BackgroundColor3 = on and TXT or SURF
			c.TextColor3 = on and INK or DIM
		end
	end
	restyle[#restyle + 1] = styleChips
	for i, n in ipairs({ "ALL", "FIRE", "NATURE", "DARK", "LIGHT", "TECH", "FUN", "FAV" }) do
		local c = mk("TextButton", { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = SURF, Text = (n == "FAV") and "{i:star} FAV" or n, Font = FONTB, TextSize = 10, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = i }, __rvT1_3.chipRow)
		corner(c, 12)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }, c)
		chipBtns[n] = c
		c.MouseButton1Click:Connect(function()
			click()
			state.cat = n
			applyFilter()
			styleChips()
		end)
	end

	function __rvT1_3.styleCards()
		for _, e in ipairs(EFFECTS) do
			local cd = cards[e.name]
			local on = (e.name == state.selected)
			cd.st.Transparency = on and 0 or 1
			cd.g.Color = ColorSequence.new(on and __rvT1_3.ecol(e):Lerp(BLACK, 0.6) or SURF2, SURF)
		end
	end
	restyle[#restyle + 1] = __rvT1_3.styleCards
	for i, e in ipairs(EFFECTS) do
		local b = mk("TextButton", { BackgroundColor3 = WHITE, Text = "", AutoButtonColor = false, LayoutOrder = i }, grid)
		corner(b, 13)
		local g = mk("UIGradient", { Rotation = 90 }, b)
		local st = mk("UIStroke", { Color = __rvT1_3.ecol(e), Thickness = 2, Transparency = 1 }, b)
		lab(b, e.icon, 24, FONTB, WHITE, UDim2.fromOffset(9, 6), UDim2.fromOffset(34, 32))
		lab(b, e.name, 12, FONTB, TXT, UDim2.fromOffset(9, 42), UDim2.new(1, -34, 0, 20)).TextTruncate = Enum.TextTruncate.AtEnd
		local dot = mk("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -9, 0, 10), Size = UDim2.fromOffset(6, 22), BackgroundColor3 = __rvT1_3.ecol(e), BorderSizePixel = 0 }, b)
		corner(dot, 3)
		if e.tag then
			lab(b, e.tag, 9, FONTK, __rvT1_3.ecol(e), UDim2.new(1, -20, 0, 5), UDim2.fromOffset(34, 12), RIGHT).AnchorPoint = Vector2.new(1, 0)
		end
		local star = mk("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -5, 1, -3), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Text = "{i:plus}", TextSize = 17, Font = FONTB, TextColor3 = DIM, AutoButtonColor = false }, b)
		starRefs[e.name] = star
		local function starStyle()
			star.Text = favs[e.name] and "{i:star}" or "{i:plus}"
			star.TextColor3 = favs[e.name] and C3(255, 205, 70) or DIM
		end
		starStyle()
		star.MouseButton1Click:Connect(function()
			click()
			favs[e.name] = (not favs[e.name]) or nil
			starStyle()
			saveSoon()
			if state.cat == "FAV" then applyFilter() end
		end)
		b.MouseButton1Click:Connect(function()
			click()
			state.selected = e.name
			refresh()
			if __rvT1_3.fxPreviewPlay then task.defer(__rvT1_3.fxPreviewPlay) end
		end)
		cards[e.name] = { b = b, g = g, st = st, starStyle = starStyle }
	end

	local right = scroller(pageFx, UDim2.fromOffset(422, 34), UDim2.new(1, -422, 1, -34))
	__rvT1_3.fxRight = right
	__rvT1_3.testBtn = acc(mk("TextButton", { Size = UDim2.new(1, 0, 0, 54), Text = "{i:fast-forward}  TEST EFFECT", Font = FONTK, TextSize = 16, TextColor3 = INK, AutoButtonColor = false, LayoutOrder = 1 }, right))
	corner(__rvT1_3.testBtn, 13)
	__rvT1_3.testBtn.MouseButton1Click:Connect(function()
		click()
		testEffect()
	end)
	cycleRow(right, 2, "Target", function() return T(string.upper(MODES[state.mode])) end, function() state.mode = state.mode % #MODES + 1 end)
	sliderRow(right, 3, "Intensity", 0.25, 1.5, function() return state.intensity end, function(v) state.intensity = v saveSoon() end, pct, right)
	switchRow(right, 4, "Kill sound", "sound")
	switchRow(right, 5, "Camera shake", "shake")
	switchRow(right, 6, "Cinematic bars", "cinema")
	switchRow(right, 7, "Random effect", "random")
	switchRow(right, 8, "Music", "music", function() applyMusic() end)
	switchRow(right, 9, "Auto showcase", "showcase")

	do
	-- ===== sub-tab EFFECTS: Kill Effect | Aura =====
	local auraPg = mk("Frame", { Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34), BackgroundTransparency = 1, Visible = false }, pageFx)
	local fxSubBar = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, pageFx)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, fxSubBar)
	local fxSubBtns = {}
	local fxSub = (U.ccat and U.ccat.effectSub == "Aura") and "Aura" or "Kill Effect"
	local function styleFxSub()
		for n, b in pairs(fxSubBtns) do
			local on = (n == fxSub)
			b.BackgroundColor3 = on and TXT or SURF
			b.TextColor3 = on and INK or DIM
		end
	end
	restyle[#restyle + 1] = styleFxSub
	local function setFxSub(n)
		fxSub = n
		if U.ccat then U.ccat.effectSub = n end
		left.Visible = (n == "Kill Effect")
		right.Visible = (n == "Kill Effect")
		auraPg.Visible = (n == "Aura")
		styleFxSub()
	end
	U.setFxSub, U.auraPage = setFxSub, auraPg
	for i, n in ipairs({ "Kill Effect", "Aura" }) do
		local b = mk("TextButton", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = SURF, Text = n, Font = FONTK, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = i }, fxSubBar)
		corner(b, 13)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, b)
		fxSubBtns[n] = b
		b.MouseButton1Click:Connect(function() click() setFxSub(n) end)
	end

	-- ----- halaman AURA (kartu bertier rarity + panel detail) -----
	do
		local AUR, RARN = U.ccatAuras or {}, U.ccatRar or {}
		local ccat = U.ccat
		local AUR_BY = {}
		for _, a in ipairs(AUR) do AUR_BY[a.key] = a end
		if #AUR == 0 or not ccat then
			lab(auraPg, "Aura not available yet", 13, FONTB, DIM, UDim2.fromOffset(10, 10), UDim2.new(1, -20, 0, 20))
		else
			local function odds(n)
				local t = tostring(math.floor(n or 0))
				return (t:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
			end
			local function rarOf(a) return RARN[a.rar] or { name = "?", col = a.c1, col2 = a.c2 } end
			local selKey = (ccat.auraStyle and AUR_BY[ccat.auraStyle]) and ccat.auraStyle or AUR[1].key
			local rarFilter = 0
			local cells = {}

			-- kiri: filter rarity + grid kartu
			local aLeft = mk("Frame", { Size = UDim2.new(0, 410, 1, 0), BackgroundTransparency = 1 }, auraPg)
			local aSearch = mk("TextBox", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = SURF, Text = "", PlaceholderText = "{i:search} search aura / theme…", PlaceholderColor3 = DIM, Font = FONT, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false, BorderSizePixel = 0 }, aLeft)
			corner(aSearch, 8)
			local auraQ = ""
			local chipA = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X }, aLeft)
			mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, chipA)
			local aGrid = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 1, -62), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, aLeft)
			mk("UIGridLayout", { CellSize = UDim2.fromOffset(126, 100), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, aGrid)
			mk("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, aGrid)

			-- kanan: detail
			local aRight = mk("Frame", { Position = UDim2.fromOffset(422, 0), Size = UDim2.new(1, -422, 1, 0), BackgroundColor3 = SURF }, auraPg)
			corner(aRight, 14)
			local dStroke = mk("UIStroke", { Color = WHITE, Thickness = 1.6, Transparency = 0.35 }, aRight)
			-- live preview: the player's own character as a dummy, the real aura engine runs on it. Drag to look around.
			local prevSet
			local prevBox = mk("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -198), BackgroundColor3 = Color3.new(0, 0, 0), ClipsDescendants = true }, aRight)
			corner(prevBox, 12)
			local prevBg = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, prevBox)
			local prevBgG = mk("UIGradient", { Rotation = 90 }, prevBg)
			local prevVP = mk("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(165, 165, 178), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-0.4, -0.8, -0.5), ZIndex = 2 }, prevBox)
			local prevCam = Instance.new("Camera")
			prevCam.FieldOfView = 55
			prevCam.Parent = prevVP
			prevVP.CurrentCamera = prevCam
			lab(prevBox, "Drag to look around", 9, FONT, DIM, UDim2.fromOffset(8, 5), UDim2.new(1, -90, 0, 12))
			local pYaw, pPitch, pDist, pDrag, pTrack = 0.5, 0.12, 24, false, nil
			local function pChip(txt, x, cb)
				local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 4), Size = UDim2.fromOffset(22, 20), BackgroundColor3 = BLACK, BackgroundTransparency = 0.45, Text = txt, Font = FONTB, TextSize = 13, TextColor3 = TXT, AutoButtonColor = true, ZIndex = 6, Selectable = false }, prevBox)
				corner(b, 7)
				b.MouseButton1Click:Connect(function() click() cb() end)
			end
			pChip("+", -6, function() pDist = math.max(10, pDist - 4) end)
			pChip("-", -32, function() pDist = math.min(60, pDist + 4) end)
			local prevConns = {}
			prevVP.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then pDrag, pTrack = true, i end
			end)
			prevConns[#prevConns + 1] = UserInputService.InputEnded:Connect(function(i)
				if pDrag and (i == pTrack or (pTrack and pTrack.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseButton1)) then pDrag, pTrack = false, nil end
			end)
			prevConns[#prevConns + 1] = UserInputService.InputChanged:Connect(function(i)
				if not pDrag or not pTrack then return end
				if i == pTrack or (i.UserInputType == Enum.UserInputType.MouseMovement and pTrack.UserInputType == Enum.UserInputType.MouseButton1) then
					pYaw = pYaw - i.Delta.X * 0.012
					pPitch = math.clamp(pPitch + i.Delta.Y * 0.008, -0.5, 1.1)
				end
			end)
			local pDummy, pChar, pS, pFake, pKey, pOn, pSpec = nil, nil, {}, nil, nil, false, nil
			local function pStop()
				if pFake then pcall(U.auraStopFor, pS, pFake) end
				pOn = false
			end
			local function pStart()
				if not (pDummy and pDummy.Parent and pKey and U.auraFor) then return end
				pFake, pS = { Character = pDummy }, { preview = true }
				pcall(U.auraFor, pS, pFake, pKey)
				pOn = true
			end
			local function pBuild()
				local ch = player.Character
				if ch == pChar and pDummy and pDummy.Parent then return true end
				pStop()
				if pDummy then pDummy:Destroy() pDummy = nil end
				pChar = ch
				if not ch then return false end
				local ok, c = pcall(function() ch.Archivable = true return ch:Clone() end)
				if not ok or not c then return false end
				for _, d in ipairs(c:GetDescendants()) do
					if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("ParticleEmitter") or d:IsA("Light") then d:Destroy() end
				end
				for _, d in ipairs(c:GetDescendants()) do
					if d:IsA("BasePart") then d.Anchored = true end
				end
				local hum = c:FindFirstChildOfClass("Humanoid")
				if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
				pcall(function() c:PivotTo(CFrame.new(0, 0, 0)) end)
				c.Parent = prevVP
				pDummy = c
				return true
			end
			local function shown(g)
				local p = g
				while p and p:IsA("GuiObject") do
					if not p.Visible then return false end
					p = p.Parent
				end
				return p ~= nil and p:IsA("LayerCollector") and p.Enabled
			end
			prevSet = function(a, r)
				pKey, pSpec = a.key, a
				prevBgG.Color = ColorSequence.new(BLACK)
				pStop()
				if pDummy then pStart() end
			end
			local pConn
			pConn = RunService.RenderStepped:Connect(function(dt)
				if not auraPg.Parent then
					pStop()
					if pDummy then pDummy:Destroy() end
					for _, c in ipairs(prevConns) do c:Disconnect() end
					pConn:Disconnect()
					return
				end
				if not shown(prevBox) then
					if pOn then pStop() end
					return
				end
				if pBuild() then
					if not pOn and pKey then pStart() end
				end
				if not pDrag then pYaw = pYaw + dt * 0.4 end
				local tgt = Vector3.new(0, 1.2, 0)
				prevCam.CFrame = CFrame.lookAt(tgt + CFrame.Angles(0, pYaw, 0) * CFrame.Angles(-pPitch, 0, 0) * Vector3.new(0, 0, pDist), tgt)
			end)
			local dName = lab(aRight, "", 16, FONTK, TXT, UDim2.new(0, 8, 1, -186), UDim2.new(1, -16, 0, 22), Enum.TextXAlignment.Center)
			local dChip = mk("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -160), Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = WHITE, Text = "", Font = FONTK, TextSize = 10, TextColor3 = INK }, aRight)
			corner(dChip, 9)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, dChip)
			local dOdds = lab(aRight, "", 11, FONTB, DIM, UDim2.new(0, 8, 1, -138), UDim2.new(1, -16, 0, 16), Enum.TextXAlignment.Center)
			local dTag = lab(aRight, "", 11, FONT, DIM, UDim2.new(0, 14, 1, -120), UDim2.new(1, -28, 0, 44), Enum.TextXAlignment.Center)
			dTag.TextWrapped = true
			dTag.TextYAlignment = Enum.TextYAlignment.Top
			local dBtn = mk("TextButton", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -24), Size = UDim2.new(1, -24, 0, 38), BackgroundColor3 = WHITE, Text = "EQUIP AURA", Font = FONTK, TextSize = 13, TextColor3 = INK, AutoButtonColor = false }, aRight)
			corner(dBtn, 12)
			lab(aRight, "Only visible on your client", 9, FONT, DIM, UDim2.new(0, 8, 1, -18), UDim2.new(1, -16, 0, 14), Enum.TextXAlignment.Center)

			local function toggleAura(a)
				if ccat.auraStyle == a.key then
					U.ccatStopAura()
					U.quiet("Aura turned off")
				else
					U.ccatSetAura(a.key)
					if ccat.auraStyle == a.key then U.quiet("Aura: " .. a.name) else U.note("Character is not ready for aura") end
				end
			end
			local function refreshAura()
				local eq = ccat.auraStyle
				local a = AUR_BY[selKey] or AUR[1]
				local r = rarOf(a)
				for _, c in ipairs(cells) do c.upd(eq) end
				dStroke.Color = r.col
				if prevSet then prevSet(a, r) end
				dName.Text = a.name
				dChip.Text = r.name:upper()
				dChip.BackgroundColor3 = r.col
				dOdds.Text = (a.themeTxt or r.name) .. " theme"
				dTag.Text = a.tag or ""
				local on = (eq == a.key)
				dBtn.Text = on and "UNEQUIP AURA" or "EQUIP AURA"
				dBtn.BackgroundColor3 = on and SURF2 or a.c1
				dBtn.TextColor3 = on and TXT or INK
			end
			dBtn.MouseButton1Click:Connect(function()
				click()
				toggleAura(AUR_BY[selKey] or AUR[1])
				refreshAura()
			end)

			-- kartu aura
			for i, a in ipairs(AUR) do
				local r = rarOf(a)
				local cell = mk("TextButton", { BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = i }, aGrid)
				corner(cell, 13)
				local st = mk("UIStroke", { Color = r.col, Thickness = 1.5, Transparency = 0.6 }, cell)
				local wash = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.8, BorderSizePixel = 0 }, cell)
				corner(wash, 13)
				mk("UIGradient", { Rotation = 90, Color = ColorSequence.new(r.col, r.col2:Lerp(BLACK, 0.7)) }, wash)
				local orb = mk("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = WHITE }, cell)
				corner(orb, 18)
				local og = mk("UIGradient", { Color = ColorSequence.new(a.c1, a.c2) }, orb)
				mk("UIStroke", { Color = WHITE, Thickness = 1.5, Transparency = 0.4 }, orb)
				local core = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(13, 13), BackgroundColor3 = WHITE, BackgroundTransparency = 0.25 }, orb)
				corner(core, 7)
				lab(cell, a.name, 12, FONTB, TXT, UDim2.fromOffset(54, 9), UDim2.new(1, -60, 0, 18)).TextTruncate = Enum.TextTruncate.AtEnd
				lab(cell, r.name:upper(), 9, FONTK, r.col, UDim2.fromOffset(54, 28), UDim2.new(1, -60, 0, 14))
				local pill = mk("TextButton", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 20), BackgroundColor3 = SURF2, Text = "EQUIP", Font = FONTK, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, cell)
				corner(pill, 10)
				local seed = i * 0.7
				cells[#cells + 1] = {
					a = a, cell = cell, og = og, core = core, seed = seed,
					upd = function(eq)
						local on = (eq == a.key)
						local sel = (selKey == a.key)
						pill.Text = on and "EQUIPPED" or "EQUIP"
						pill.BackgroundColor3 = on and C3(72, 214, 130) or SURF2
						pill.TextColor3 = on and INK or TXT
						st.Transparency = sel and 0 or (on and 0.2 or 0.6)
						st.Thickness = sel and 2.4 or 1.5
					end,
				}
				cell.MouseButton1Click:Connect(function()
					click()
					selKey = a.key
					refreshAura()
				end)
				pill.MouseButton1Click:Connect(function()
					click()
					selKey = a.key
					toggleAura(a)
					refreshAura()
				end)
			end

			-- chip rarity
			local chipsA = {}
			local function styleChipsA()
				for k, c in pairs(chipsA) do
					c.BackgroundColor3 = (k == rarFilter) and TXT or SURF
					c.TextColor3 = (k == rarFilter) and INK or DIM
				end
			end
			restyle[#restyle + 1] = styleChipsA
			local function applyAuraFilter()
				for _, c in ipairs(cells) do
					local th = (RARN[c.a.rar] and RARN[c.a.rar].name or ""):lower()
					c.cell.Visible = (rarFilter == 0 or c.a.rar == rarFilter) and (auraQ == "" or c.a.name:lower():find(auraQ, 1, true) ~= nil or th:find(auraQ, 1, true) ~= nil or (c.a.tag or ""):lower():find(auraQ, 1, true) ~= nil)
				end
				aGrid.CanvasPosition = Vector2.zero
			end
			aSearch:GetPropertyChangedSignal("Text"):Connect(function() auraQ = aSearch.Text:lower(); applyAuraFilter() end)
			local chipDefs = { { 0, "ALL" } }
			for i, r in ipairs(RARN) do chipDefs[#chipDefs + 1] = { i, r.name:upper() } end
			for i, d in ipairs(chipDefs) do
				local c = mk("TextButton", { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = SURF, Text = d[2], Font = FONTB, TextSize = 10, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = i }, chipA)
				corner(c, 12)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }, c)
				chipsA[d[1]] = c
				c.MouseButton1Click:Connect(function()
					click()
					rarFilter = d[1]
					styleChipsA()
					applyAuraFilter()
				end)
			end
			styleChipsA()
			refreshAura()

			-- orb animation + status sync (aura can also be changed from the Client Catalog tab)
			bind(RunService.RenderStepped, function()
				if not (auraPg.Visible and holder.Visible) then return end
				local t = os.clock()
				for _, c in ipairs(cells) do
					if c.cell.Visible then
						c.og.Rotation = (t * 70 + c.seed * 40) % 360
						c.core.BackgroundTransparency = 0.25 + 0.2 * math.sin(t * 2.4 + c.seed)
					end
				end
				dRingGrad.Rotation = (t * 90) % 360
				dOrbGrad.Rotation = (t * 55) % 360
				dCore.BackgroundTransparency = 0.2 + 0.22 * math.sin(t * 2.6)
			end)
			task.spawn(function()
				local last
				while alive() and auraPg.Parent do
					if auraPg.Visible and last ~= ccat.auraStyle then
						last = ccat.auraStyle
						pcall(refreshAura)
					end
					task.wait(0.4)
				end
			end)
		end
	end
	setFxSub(fxSub)
	end

	-- ===== halaman SETTINGS =====
	__rvT1_3.nav = mk("ScrollingFrame", { Size = UDim2.new(0, 126, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, pageSet)
	mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, __rvT1_3.nav)
	local content = mk("Frame", { Position = UDim2.fromOffset(136, 0), Size = UDim2.new(1, -136, 1, 0), BackgroundTransparency = 1 }, pageSet)
	local subs, navBtns, curSub = {}, {}, "General"
	function __rvT1_3.styleNav()
		for n, b in pairs(navBtns) do
			local on = (n == curSub)
			b.BackgroundColor3 = on and TXT or SURF
			b.TextColor3 = on and INK or DIM
		end
	end
	restyle[#restyle + 1] = __rvT1_3.styleNav
	function __rvT1_3.setSub(n)
		curSub = n
		for k, p in pairs(subs) do p.Visible = (k == n) end
		__rvT1_3.styleNav()
		syncAll()
	end
	local NAMES = { "General", "Config", "Hotkey", "Commands", "Presets", "Targets", "Audio", "Custom SFX", "Appearance", "Utilities", "World", "Credits" }
	__rvT1_3.NAV_LABEL = { Umum = "General", Config = "Config", Hotkey = "Hotkeys", Commands = "Commands", Presets = "Presets", Targets = "Targets", Audio = "Audio", ["Custom SFX"] = "Custom SFX", Tampilan = "Appearance", Utilitas = "Utilities", World = "World Graphics", Credits = "Info" }
	for i, n in ipairs(NAMES) do
		local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = SURF, Text = __rvT1_3.NAV_LABEL[n] or n, Font = FONTB, TextSize = 12, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = i }, __rvT1_3.nav)
		corner(b, 10)
		b:SetAttribute("k", __rvT1_3.NAV_LABEL[n] or n)
		navBtns[n] = b
		b.MouseButton1Click:Connect(function()
			click()
			__rvT1_3.setSub(n)
		end)
		if n ~= "Custom SFX" then
			subs[n] = scroller(content, UDim2.new(), UDim2.fromScale(1, 1))
		else
			subs[n] = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, content)
		end
		subs[n].Visible = (n == "General")
	end

	-- Config (save / load / auto load / delete)
	do
		local p = subs["Config"]
		lab(p, "CONFIG", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 1
		local nameRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = SURF, LayoutOrder = 2 }, p)
		corner(nameRow, 10)
		local nameBox = mk("TextBox", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -96, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Config name...", PlaceholderColor3 = DIM, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT, ClearTextOnFocus = false }, nameRow)
		local saveB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(78, 26), BackgroundColor3 = byName[state.selected].color, Text = "SAVE", Font = FONT_B or FONTB, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, nameRow)
		corner(saveB, 8)
		accents[#accents + 1] = { o = saveB, k = "BackgroundColor3" }
		local hint = lab(p, "Every settings change is saved automatically. A named config is a copy you can load any time. Tap the star to auto-load on execute.", 10, Enum.Font.GothamMedium, DIM, nil, UDim2.new(1, 0, 0, 40))
		hint.LayoutOrder = 3
		hint.TextWrapped = true
		hint.TextYAlignment = Enum.TextYAlignment.Top
		local listF = mk("Frame", { Size = UDim2.new(1, 0, 0, 10), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 4 }, p)
		mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, listF)
		local function renderCfg()
			for _, c in ipairs(listF:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
			local list = U.cfgList()
			if #list == 0 then
				local e = lab(listF, "No saved configs yet.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 24))
				local f0 = mk("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1 }, listF)
				e.Parent = f0
				return
			end
			for i, e in ipairs(list) do
				local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = SURF, LayoutOrder = i }, listF)
				corner(r, 10)
				local isAuto = (state.cfgAuto == e.name)
				lab(r, e.name, 12, FONTB, TXT, UDim2.fromOffset(10, 3), UDim2.new(1, -176, 0, 18))
				lab(r, os.date("%d/%m/%Y %H:%M", tonumber(e.t) or 0) .. ((state.cfgLast == e.name) and "  \u{2022}  active" or "") .. (isAuto and "  \u{2022}  auto load" or ""), 9, FONT, DIM, UDim2.fromOffset(10, 21), UDim2.new(1, -176, 0, 14))
				local function mb(x, w, txt, col, tcol, fn)
					local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -x, 0.5, 0), Size = UDim2.fromOffset(w, 26), BackgroundColor3 = col, Text = txt, Font = FONTB, TextSize = 11, TextColor3 = tcol, AutoButtonColor = false }, r)
					corner(b, 8)
					b.MouseButton1Click:Connect(function() click() fn() end)
				end
				mb(6, 26, "X", SURF2, TXT, function()
					U.cfgDelete(e.name)
					renderCfg()
					U.quiet("Config deleted: " .. e.name)
				end)
				mb(38, 26, "{i:star}", isAuto and byName[state.selected].color or SURF2, isAuto and INK or TXT, function()
					local a = U.cfgSetAuto(e.name)
					renderCfg()
					U.note(a == "" and "Auto load turned off" or ("Auto load: " .. a))
				end)
				mb(70, 70, "LOAD", SURF2, TXT, function()
					if U.cfgLoad(e.name) then
						U.reapply()
						if refresh then pcall(refresh) end
						renderCfg()
						U.quiet("Config dimuat: " .. e.name, "ok")
					else
						U.note("Failed to load config", "err")
					end
				end)
			end
		end
		saveB.MouseButton1Click:Connect(function()
			click()
			local ok, why = U.cfgSaveAs(nameBox.Text)
			if ok then
				U.quiet("Config saved: " .. nameBox.Text:sub(1, 24), "ok")
				nameBox.Text = ""
				renderCfg()
			else
				U.note(why or "Failed to save", "warn")
			end
		end)
		local autoRow = mk("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = "Turn off auto load", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 5 }, p)
		corner(autoRow, 10)
		autoRow.MouseButton1Click:Connect(function() click() state.cfgAuto = "" saveSoon() renderCfg() U.quiet("Auto load turned off") end)
		renderCfg()
		U.cfgRender = renderCfg
	end

	-- Umum
	do
		local p = subs["General"]
		cycleRow(p, 1, "Target", function() return T(string.upper(MODES[state.mode])) end, function() state.mode = state.mode % #MODES + 1 end)
		sliderRow(p, 2, "Nearby range", 50, 600, function() return state.range end, function(v) state.range = math.floor(v) saveSoon() end, function(v) return math.floor(v) .. " studs" end, p)
		sliderRow(p, 3, "Intensity", 0.25, 1.5, function() return state.intensity end, function(v) state.intensity = v saveSoon() end, pct, p)
		switchRow(p, 4, "Kill sound", "sound")
		switchRow(p, 5, "Camera shake", "shake")
		switchRow(p, 6, "Cinematic bars", "cinema")
		switchRow(p, 7, "Random effect", "random")
		switchRow(p, 8, "Kill banner", "banner")
		switchRow(p, 9, "Kill feed", "feedOn")
		switchRow(p, 10, "Auto showcase", "showcase")
		switchRow(p, 11, "Blur when menu is open", "blur")
		state.hud = true hud.Visible = true
		do
			local bb = mk("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, Text = "{i:battery-charging}  Copy battery link (phone)", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 12 }, p)
			corner(bb, 10)
			bb.MouseButton1Click:Connect(function() click() if U.batteryLink then U.batteryLink() end end)
		end
		switchRow(p, 13, "Aura & impact", "aura")
		switchRow(p, 14, "Daytime", "daytime", function() U.placeHud() end)
		switchRow(p, 20, "Shiftlock button (Shift key / ;shiftlock)", "slOn", function() if U.slApply then U.slApply() end end)
		local PRESETS = { { "LOW", 0.5 }, { "MEDIUM", 0.8 }, { "HIGH", 1.0 }, { "ULTRA", 1.4 } }
		local function presetNow()
			local best, bd = 1, 9
			for i, pr in ipairs(PRESETS) do
				local d = math.abs(pr[2] - state.intensity)
				if d < bd then best, bd = i, d end
			end
			return best
		end
		cycleRow(p, 14, "Effect quality", function() return T(PRESETS[presetNow()][1]) end, function()
			state.intensity = PRESETS[presetNow() % #PRESETS + 1][2]
		end)
		local LANG_OPTS = { "auto", "en", "id", "es", "pt", "fr", "de", "ru", "tr", "vi", "ja", "ko", "th", "zh", "ar", "hi", "it", "nl", "pl" }
		switchRow(p, 19, "Auto translate", "autoTr", function() __rvT1_3.applyLang() end)
		switchRow(p, 18, "Share approximate location (country/city, no IP) with the creator", "geoShare", function() if U.geoSync then U.geoSync() end end)
		lab(p, "COMMUNITY", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 90
		do
			local cb = mk("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = "{i:users} Join the community for updates", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 91 }, p)
			corner(cb, 10)
			cb.MouseButton1Click:Connect(function() click() if U.joinCommunity then U.joinCommunity(true) end end)
			local cn = lab(p, "Join the Roblox community to follow script updates. A join prompt opens right in the game.", 10, FONTB, DIM, nil, UDim2.new(1, 0, 0, 28))
			cn.LayoutOrder = 92
			cn.TextWrapped = true
			cn.TextYAlignment = Enum.TextYAlignment.Top
		end
		-- settings storage: per account (cloud) or per device (local)
		do
			lab(p, "SETTINGS STORAGE", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 20
			cycleRow(p, 21, "Save & load from", function() return state.saveMode == "account" and "Account (cloud)" or "This device" end, function()
				if state.saveMode == "account" then
					U.setSaveMode("device")
					U.quiet("Settings are now saved on this device")
				else
					U.setSaveMode("account")
					saveCfg()
					if U.cloudPush then U.cloudPush(true) end
					U.quiet("Settings now follow your account (cloud)")
				end
			end)
			local function sbtn(order, text, fn)
				local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = text, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = order }, p)
				corner(b, 10)
				b.MouseButton1Click:Connect(function() click() fn(b) end)
				return b
			end
			sbtn(22, "Save to account now", function(b)
				if state.saveMode ~= "account" then U.setSaveMode("account") end
				saveCfg()
				U.cloudPush(true)
				U.quiet("Saved to account (cloud)")
				syncAll()
			end)
			sbtn(23, "Load settings from account", function(b)
				task.spawn(function()
					local ok = U.cloudLoad and U.cloudLoad()
					if ok then
						syncAll()
						if refresh then pcall(refresh) end
						U.note("Account settings loaded (favorites, effects, etc.)")
					else
						U.note("No account settings yet / failed to connect")
					end
				end)
			end)
			local hint2 = lab(p, "Account mode: favorites, custom effects and all settings are stored on your Roblox account, so they match on every device. Device mode: local file on this device only.", 10, Enum.Font.Gotham, DIM, nil, UDim2.new(1, 0, 0, 40))
			hint2.LayoutOrder = 24
			hint2.TextWrapped = true
			hint2.TextYAlignment = Enum.TextYAlignment.Top
		end
		switchRow(p, 16, ((curLang == 2) and "Jam 12 jam (AM/PM)" or "12-hour clock (AM/PM)"), "clock12", function() if U.dayRefresh then U.dayRefresh(true) end end)
		switchRow(p, 25, "Weather next to the clock (real-time, Open-Meteo)", "weather", function() if U.wxRefresh then U.wxRefresh(true) end end)
		do
			local cn = lab(p, (curLang == 2) and "AM = sebelum tengah hari (00.00-11.59, dini hari sampai pagi). PM = sesudah tengah hari (12.00-23.59, siang sampai malam). Contoh: 02:30 PM = jam 14.30; 12:00 AM = tengah malam; 12:00 PM = tengah hari." or "AM = before noon (midnight to 11:59). PM = after noon (12:00 to 11:59 at night). Example: 02:30 PM = 14:30; 12:00 AM = midnight; 12:00 PM = noon.", 10, Enum.Font.Gotham, DIM, nil, UDim2.new(1, 0, 0, 54))
			cn.LayoutOrder = 17
			cn.TextWrapped = true
			cn.TextYAlignment = Enum.TextYAlignment.Top
		end
		cycleRow(p, 15, "Language", function()
			local LNAMES = { auto = "AUTO", en = "English", id = "Indonesian", es = "Spanish", pt = "Portuguese", fr = "French", de = "German", ru = "Russian", tr = "Turkish", vi = "Vietnamese", ja = "Japanese", ko = "Korean", th = "Thai", zh = "Chinese", ar = "Arabic", hi = "Hindi", it = "Italian", nl = "Dutch", pl = "Polish" }
			local code = state.lang
			if code == "auto" then
				return "AUTO · " .. (LNAMES[LANGS[curLang]] or LANGS[curLang] or "?")
			end
			return LNAMES[code] or code
		end, function()
			if U._langPop and U._langPop.Parent then
				U._langPop.Visible = not U._langPop.Visible
				return
			end
		end)
		-- popup bahasa (mengambang di atas UI, selalu kelihatan)
		do
			local langPop = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(340, 280),
				BackgroundColor3 = BG,
				Visible = false,
				ZIndex = 250,
			}, gui)
			U._langPop = langPop
			corner(langPop, 14)
			mk("UIStroke", { Color = WHITE, Transparency = 0.45, Thickness = 1.5 }, langPop)
			mk("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, langPop)
			lab(langPop, "Select language", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(1, -40, 0, 22))
			local closeL = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(28, 22), BackgroundColor3 = SURF, Text = "X", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 251 }, langPop)
			corner(closeL, 8)
			closeL.MouseButton1Click:Connect(function() click() langPop.Visible = false end)
			local scroll = mk("ScrollingFrame", {
				Position = UDim2.fromOffset(0, 30),
				Size = UDim2.new(1, 0, 1, -30),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 4,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ZIndex = 251,
			}, langPop)
			mk("UIGridLayout", { CellSize = UDim2.fromOffset(150, 34), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
			local LNAMES2 = {
				auto = "Auto (Roblox)", en = "English", id = "Indonesian", es = "Spanish", pt = "Portuguese",
				fr = "French", de = "German", ru = "Russian", tr = "Turkish", vi = "Vietnamese",
				ja = "Japanese", ko = "Korean", th = "Thai", zh = "Chinese",
				ar = "Arabic", hi = "Hindi", it = "Italian", nl = "Dutch", pl = "Polish",
			}
			for i, code in ipairs(LANG_OPTS) do
				local lb = mk("TextButton", {
					Size = UDim2.fromOffset(150, 34), BackgroundColor3 = SURF,
					Text = LNAMES2[code] or code, Font = FONTB, TextSize = 12, TextColor3 = TXT,
					AutoButtonColor = false, LayoutOrder = i, ZIndex = 252,
				}, scroll)
				corner(lb, 8)
				lb.MouseButton1Click:Connect(function()
					click()
					state.lang = code
					__rvT3_1.setLang()
					-- reset translate pause so changing language takes effect immediately
					TR.pauseUntil = 0
					__rvT1_3.applyLang()
					langPop.Visible = false
					syncAll()
					saveSoon()
				end)
			end
			-- rewire cycle step to always toggle this popup
			-- (cycleRow already connected; U._langPop used above)
		end

	end

	-- Audio
	do
		local p = subs["Audio"]
		sliderRow(p, 1, "Kill SFX", 0, 2, function() return state.volSfx end, function(v) state.volSfx = v saveSoon() end, pct, p)
		sliderRow(p, 2, "UI click", 0, 1.5, function() return state.volClick end, function(v) state.volClick = v saveSoon() end, pct, p)
		sliderRow(p, 3, "Music", 0, 1, function() return state.volMusic end, function(v) state.volMusic = v applyMusic() saveSoon() end, pct, p)
		switchRow(p, 4, "Background music on", "music", function() applyMusic() end)
		sliderRow(p, 5, "Backsound playback speed", 0.5, 2, function() return tonumber(state.musicSpeed) or 1 end, function(v) state.musicSpeed = math.floor(v * 20 + 0.5) / 20 applyMusic() saveSoon() end, function(v) return string.format("%.2fx", v) end, p)
		lab(p, "CUSTOM MUSIC", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 6
		switchRow(p, 7, "Use custom music", "musicCustom", function() applyMusic() end)
		local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 108), BackgroundColor3 = SURF, LayoutOrder = 8 }, p)
		corner(f, 10)
		local bsBox = mk("TextBox", { Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 34), BackgroundColor3 = SURF2, Text = state.musicId, PlaceholderText = "Audio ID (numbers only)", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 15, TextColor3 = TXT, TextXAlignment = LEFT }, f)
		corner(bsBox, 8)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, bsBox)
		local status = lab(f, "Default: Feeling Mellow 2", 11, FONT, DIM, UDim2.fromOffset(10, 82), UDim2.new(1, -20, 0, 20))
		local function say(t) status.Text = (U and U.friendly) and U.friendly(t) or t end
		bsBox:GetPropertyChangedSignal("Text"):Connect(function()
			local t = bsBox.Text:gsub("%D", "")
			if #t > 19 then t = t:sub(1, 19) end
			if t ~= bsBox.Text then bsBox.Text = t end
		end)
		local ap = acc(mk("TextButton", { Position = UDim2.fromOffset(10, 50), Size = UDim2.new(0.5, -14, 0, 28), Text = "Apply & play", Font = FONTK, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, f))
		corner(ap, 8)
		local df = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 50), Size = UDim2.new(0.5, -14, 0, 28), BackgroundColor3 = SURF2, Text = "Use default", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, f)
		corner(df, 8)
		-- ===== backsound timeline: drag dot + time / remaining / duration =====
		local tl = mk("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = SURF, LayoutOrder = 9 }, p)
		corner(tl, 10)
		local tCurL = lab(tl, "0:00", 11, FONTB, TXT, UDim2.fromOffset(10, 6), UDim2.fromOffset(44, 16))
		local tRemL = lab(tl, "", 10, FONT, DIM, UDim2.new(0.5, -40, 0, 6), UDim2.fromOffset(80, 16), Enum.TextXAlignment.Center)
		local tTotL = lab(tl, "0:00", 11, FONTB, DIM, UDim2.new(1, -54, 0, 6), UDim2.fromOffset(44, 16), Enum.TextXAlignment.Right)
		local track = mk("TextButton", { Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -28, 0, 20), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, tl)
		local line = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = SURF2, BorderSizePixel = 0 }, track)
		corner(line, 2)
		local fill = acc(mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, line))
		corner(fill, 2)
		local dot = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 3 }, track)
		corner(dot, 7)
		mk("UIStroke", { Color = Color3.fromRGB(20, 22, 30), Thickness = 1.5 }, dot)
		local function fmtT(t) t = math.max(0, math.floor(t)) return string.format("%d:%02d", math.floor(t / 60), t % 60) end
		local drag, dragF = false, 0
		local function fracX(x)
			local w = track.AbsoluteSize.X
			return w > 0 and math.clamp((x - track.AbsolutePosition.X) / w, 0, 1) or 0
		end
		local function paintT(fr, cur, tot)
			fill.Size = UDim2.new(fr, 0, 1, 0)
			dot.Position = UDim2.new(fr, 0, 0.5, 0)
			tCurL.Text, tTotL.Text = fmtT(cur), fmtT(tot)
			tRemL.Text = tot > 0 and ("-" .. fmtT(tot - cur)) or ""
		end
		track.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				if music.TimeLength > 0 then
					drag, dragF = true, fracX(i.Position.X)
					paintT(dragF, dragF * music.TimeLength, music.TimeLength)
				end
			end
		end)
		bind(UserInputService.InputChanged, function(i)
			if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				dragF = fracX(i.Position.X)
				paintT(dragF, dragF * music.TimeLength, music.TimeLength)
			end
		end)
		bind(UserInputService.InputEnded, function(i)
			if drag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
				drag = false
				if music.TimeLength > 0 then pcall(function() music.TimePosition = dragF * music.TimeLength end) end
			end
		end)
		task.spawn(function()
			while alive() and tl.Parent do
				if not drag then
					if music.TimeLength > 0 then paintT(math.clamp(music.TimePosition / music.TimeLength, 0, 1), music.TimePosition, music.TimeLength) else paintT(0, 0, 0) end
				end
				task.wait(0.1)
			end
		end)
		-- ===== saved ID list =====
		local sv = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = SURF, LayoutOrder = 10, AutomaticSize = Enum.AutomaticSize.Y }, p)
		corner(sv, 10)
		mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, sv)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }, sv)
		local svHead = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = 0 }, sv)
		lab(svHead, "SAVED IDS", 10, FONTK, DIM, UDim2.fromOffset(0, 5), UDim2.new(0.5, 0, 0, 16))
		local saveB = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(96, 26), Text = "+ Save ID", Font = FONTK, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, svHead))
		corner(saveB, 8)
		local renderSaved
		local function playId(id)
			state.musicId, state.musicCustom, state.music = id, true, true
			bsBox.Text = id
			U.musicAlt = false
			applyMusic() syncAll() saveSoon()
			say("Loading...")
			task.spawn(function()
				local function wait4()
					pcall(function() __rvT7_1.ContentProvider:PreloadAsync({ music }) end)
					local t0 = os.clock()
					while music.TimeLength == 0 and os.clock() - t0 < 4 and state.musicId == id do task.wait(0.1) end
					return music.TimeLength > 0
				end
				local ok = wait4()
				if not ok and state.musicId == id then
					U.musicAlt = true -- try another URL format
					applyMusic()
					ok = wait4()
				end
				if state.musicId ~= id then return end
				if ok then
					pcall(function() if not music.IsPlaying then music:Play() end end)
					say(string.format(T("Playing \u{2022} %d s"), math.floor(music.TimeLength)))
				else
					U.musicAlt = false
					say("Failed to load: wrong ID / not audio / not public")
				end
			end)
		end
		function renderSaved()
			for _, c in ipairs(sv:GetChildren()) do if c:IsA("GuiObject") and c.Name == "svrow" then c:Destroy() end end
			local list = state.musicSaved
			if type(list) ~= "table" then list = {} state.musicSaved = list end
			for i, e in ipairs(list) do
				local row = mk("Frame", { Name = "svrow", Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF2, LayoutOrder = i }, sv)
				corner(row, 8)
				local nb = mk("TextButton", { Size = UDim2.new(1, -34, 1, 0), BackgroundTransparency = 1, Text = "  " .. tostring(e.n or e.id) .. "  \u{2022}  " .. tostring(e.id), Font = FONTB, TextSize = 11, TextColor3 = TXT, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = false }, row)
				local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(24, 22), BackgroundTransparency = 1, Text = "{i:x}", Font = FONTB, TextSize = 12, TextColor3 = DIM, AutoButtonColor = false }, row)
				nb.MouseButton1Click:Connect(function() click() playId(tostring(e.id)) end)
				xb.MouseButton1Click:Connect(function() click() table.remove(list, i) saveSoon() renderSaved() end)
			end
		end
		saveB.MouseButton1Click:Connect(function()
			click()
			local id = bsBox.Text
			if id == "" then say("Enter an audio ID first") return end
			local list = state.musicSaved
			if type(list) ~= "table" then list = {} state.musicSaved = list end
			for _, e in ipairs(list) do if tostring(e.id) == id then say("ID already saved") return end end
			local entry = { id = id, n = id }
			list[#list + 1] = entry
			saveSoon() renderSaved() say("Saved")
			task.spawn(function()
				local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(tonumber(id)) end)
				if ok and info and info.Name then entry.n = info.Name saveSoon() if sv.Parent then renderSaved() end end
			end)
		end)
		renderSaved()
		ap.MouseButton1Click:Connect(function()
			click()
			if bsBox.Text == "" then say("Enter an audio ID first") return end
			playId(bsBox.Text)
		end)
		df.MouseButton1Click:Connect(function()
			click()
			state.musicCustom = false
			applyMusic()
			syncAll()
			saveSoon()
			say("Default: Feeling Mellow 2")
		end)
	end

	-- SFX Custom
	do
		local pg = subs["Custom SFX"]
		local SLOTS = { { "start", "Start" }, { "charge", "Charge" }, { "boom", "Blast" }, { "shatter", "Shatter" }, { "loop", "Loop" }, { "finish", "End" } }
		local slotLabel = {}
		for _, s in ipairs(SLOTS) do slotLabel[s[1]] = s[2] end
		local target, slot, loading = "*", "boom", false
		local function entry(create)
			local t = custom[target]
			if not t then
				if not create then return nil end
				t = {}
				custom[target] = t
			end
			local e = t[slot]
			if not e and create then
				e = { on = false, id = "", vol = 1 }
				t[slot] = e
			end
			return e
		end
		local function hasCustom(key)
			local t = custom[key]
			if not t then return false end
			for _, e in pairs(t) do
				if e.on and e.id ~= "" then return true end
			end
			return false
		end
		local lf = scroller(pg, UDim2.new(), UDim2.new(0, 150, 1, 0))
		local rows = {}
		local function styleList()
			for k, r in pairs(rows) do
				local on = (k == target)
				r.b.BackgroundColor3 = on and TXT or SURF
				r.l.TextColor3 = on and INK or TXT
				r.d.Visible = hasCustom(k)
			end
		end
		restyle[#restyle + 1] = styleList
		local ed = mk("Frame", { Position = UDim2.fromOffset(160, 0), Size = UDim2.new(1, -160, 1, 0), BackgroundTransparency = 1 }, pg)
		local edTitle = lab(ed, "", 13, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
		local chips = {}
		local en, enTrack, enKnob
		local idBox, setVol
		local function load()
			local e = entry(false)
			edTitle.Text = ((target == "*") and "ALL VFX" or string.upper(target)) .. "  \u{2022}  " .. string.upper(slotLabel[slot])
			for k, c in pairs(chips) do
				c.BackgroundColor3 = (k == slot) and TXT or SURF
				c.TextColor3 = (k == slot) and INK or DIM
			end
			local on = e and e.on or false
			tween(enTrack, 0.15, { BackgroundColor3 = on and byName[state.selected].color or SURF2 })
			tween(enKnob, 0.15, { Position = on and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
			loading = true
			idBox.Text = e and e.id or ""
			setVol(e and e.vol or 1)
			loading = false
		end
		local targets = { { "*", "{i:star} ALL VFX" } }
		for _, e in ipairs(EFFECTS) do targets[#targets + 1] = { e.name, e.icon .. "  " .. e.name } end
		for i, t in ipairs(targets) do
			local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = i }, lf)
			corner(b, 9)
			local l = lab(b, t[2], 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -28, 1, 0))
			l.TextTruncate = Enum.TextTruncate.AtEnd
			local d = acc(mk("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(8, 8), Visible = false, BorderSizePixel = 0 }, b))
			corner(d, 4)
			rows[t[1]] = { b = b, l = l, d = d }
			b.MouseButton1Click:Connect(function()
				click()
				target = t[1]
				load()
				styleList()
			end)
		end
		for i, s in ipairs(SLOTS) do
			local c = mk("TextButton", { Position = UDim2.fromOffset((i - 1) * 56, 28), Size = UDim2.fromOffset(52, 26), BackgroundColor3 = SURF, Text = s[2], Font = FONTB, TextSize = 10, TextColor3 = DIM, AutoButtonColor = false }, ed)
			corner(c, 13)
			chips[s[1]] = c
			c.MouseButton1Click:Connect(function()
				click()
				slot = s[1]
				load()
			end)
		end
		en = mk("TextButton", { Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false }, ed)
		corner(en, 10)
		lab(en, "Enable custom for this part", 12, FONTB, TXT, UDim2.fromOffset(12, 0), UDim2.new(1, -70, 1, 0))
		enTrack = mk("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(38, 20), BackgroundColor3 = SURF2, BorderSizePixel = 0 }, en)
		corner(enTrack, 10)
		enKnob = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = TXT, BorderSizePixel = 0 }, enTrack)
		corner(enKnob, 8)
		lab(ed, "AUDIO ID (NUMBERS ONLY)", 10, FONTK, DIM, UDim2.fromOffset(2, 102), UDim2.new(1, 0, 0, 14))
		idBox = mk("TextBox", { Position = UDim2.fromOffset(0, 118), Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = SURF2, Text = "", PlaceholderText = "e.g. 122204207976563", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 15, TextColor3 = TXT, TextXAlignment = LEFT }, ed)
		corner(idBox, 10)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 12) }, idBox)
		local vf = mk("Frame", { Position = UDim2.fromOffset(0, 162), Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = SURF }, ed)
		corner(vf, 10)
		lab(vf, "Custom volume", 12, FONTB, TXT, UDim2.fromOffset(10, 4), UDim2.new(0.6, 0, 0, 20))
		local vVal = lab(vf, "", 12, FONTK, DIM, UDim2.new(0.6, 0, 0, 4), UDim2.new(0.4, -10, 0, 20), RIGHT)
		local vTrack = mk("Frame", { Position = UDim2.new(0, 10, 0, 33), Size = UDim2.new(1, -20, 0, 6), BackgroundColor3 = SURF2, BorderSizePixel = 0 }, vf)
		corner(vTrack, 3)
		local vFill = acc(mk("Frame", { Size = UDim2.fromScale(0.3, 1), BorderSizePixel = 0 }, vTrack))
		corner(vFill, 3)
		local vKnob = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.3, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = TXT, BorderSizePixel = 0, ZIndex = 2 }, vTrack)
		corner(vKnob, 8)
		local vHit = mk("TextButton", { Position = UDim2.new(0, 4, 0, 22), Size = UDim2.new(1, -8, 0, 24), BackgroundTransparency = 1, Text = "" }, vf)
		setVol = function(v)
			local a = math.clamp(v / 3, 0, 1)
			vFill.Size = UDim2.fromScale(a, 1)
			vKnob.Position = UDim2.fromScale(a, 0.5)
			vVal.Text = pct(v)
		end
		local function volFrom(input)
			local a = math.clamp((input.Position.X - vTrack.AbsolutePosition.X) / math.max(vTrack.AbsoluteSize.X, 1), 0, 1)
			local v = math.floor(a * 300 + 0.5) / 100
			setVol(v)
			if not loading then
				entry(true).vol = v
				saveSoon()
			end
		end
		vHit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliderActive, activeScroller = volFrom, nil
				click()
				volFrom(input)
			end
		end)
		local pv = acc(mk("TextButton", { Position = UDim2.fromOffset(0, 216), Size = UDim2.new(0.5, -4, 0, 36), Text = "{i:fast-forward}  PREVIEW", Font = FONTK, TextSize = 13, TextColor3 = INK, AutoButtonColor = false }, ed))
		corner(pv, 11)
		local clr = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 216), Size = UDim2.new(0.5, -4, 0, 36), BackgroundColor3 = SURF2, Text = "X  DELETE", Font = FONTK, TextSize = 13, TextColor3 = TXT, AutoButtonColor = false }, ed)
		corner(clr, 11)
		lab(ed, "Custom replaces the built-in sound for that part. Off or empty = default. Pick ALL VFX for one sound across every effect.", 10, Enum.Font.Gotham, DIM, UDim2.fromOffset(0, 260), UDim2.new(1, 0, 0, 40)).TextWrapped = true
		en.MouseButton1Click:Connect(function()
			click()
			local e = entry(true)
			e.on = not e.on
			load()
			styleList()
			saveSoon()
		end)
		idBox:GetPropertyChangedSignal("Text"):Connect(function()
			local t = idBox.Text:gsub("%D", "")
			if #t > 19 then t = t:sub(1, 19) end
			if t ~= idBox.Text then
				idBox.Text = t
				return
			end
			if loading then return end
			entry(true).id = t
			styleList()
			saveSoon()
		end)
		pv.MouseButton1Click:Connect(function()
			click()
			local e = entry(false)
			if not e or e.id == "" then return end
			local s = tagged("Sound")
			s.SoundId, s.Volume = "rbxassetid://" .. e.id, (e.vol or 1) * state.volSfx
			s.Parent = SoundService
			s:Play()
			s.Ended:Connect(function() s:Destroy() end)
			Debris:AddItem(s, 30)
		end)
		clr.MouseButton1Click:Connect(function()
			click()
			if custom[target] then custom[target][slot] = nil end
			load()
			styleList()
			saveSoon()
		end)
		syncs[#syncs + 1] = function()
			load()
			styleList()
		end
	end

	-- Tampilan
	do
		local p = subs["Appearance"]
		lab(p, "SKIN", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 1
		local gridF = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, p)
		mk("UIGridLayout", { CellSize = UDim2.fromOffset(112, 40), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, gridF)
		local skinBtns = {}
		local function styleSkins()
			for i, s in ipairs(skinBtns) do s.st.Transparency = (i == state.theme) and 0 or 1 end
		end
		function __rvT2_3.applyTheme(i)
			local th = THEMES[i]
			if not th then return end
			state.theme = i
			BG, SURF, SURF2, TXT, DIM, INK = th.BG, th.SURF, th.SURF2, th.TXT, th.DIM, th.INK
			local cur = { BG = BG, SURF = SURF, SURF2 = SURF2, TXT = TXT, DIM = DIM, INK = INK }
			local keep = {}
			for _, r in ipairs(themed) do
				if r.o.Parent then
					r.o[r.k] = cur[r.role]
					keep[#keep + 1] = r
				end
			end
			themed = keep
			__rvT1_3.panelCorner.CornerRadius = UDim.new(0, th.corner)
			for _, cd in pairs(cards) do cd.starStyle() end
			refresh()
			styleSkins()
			saveSoon()
		end
		for i, th in ipairs(THEMES) do
			local b = mk("TextButton", { Text = "", AutoButtonColor = false, LayoutOrder = i }, gridF)
			b.BackgroundColor3 = th.SURF
			corner(b, 10)
			local st = mk("UIStroke", { Thickness = 2, Transparency = 1 }, b)
			acc(st, "Color")
			local sw1 = mk("Frame", { Position = UDim2.fromOffset(8, 10), Size = UDim2.fromOffset(20, 20), BorderSizePixel = 0 }, b)
			sw1.BackgroundColor3 = th.g1
			corner(sw1, 6)
			local sw2 = mk("Frame", { Position = UDim2.fromOffset(20, 10), Size = UDim2.fromOffset(20, 20), BorderSizePixel = 0 }, b)
			sw2.BackgroundColor3 = th.SURF2
			corner(sw2, 6)
			local nm = lab(b, th.name, 12, FONTB, WHITE, UDim2.fromOffset(48, 0), UDim2.new(1, -52, 1, 0))
			nm.TextColor3 = th.TXT
			skinBtns[i] = { b = b, st = st }
			b.MouseButton1Click:Connect(function()
				click()
				state.themeSet = true
				__rvT2_3.applyTheme(i)
			end)
		end
		restyle[#restyle + 1] = styleSkins

		lab(p, "OUTLINE", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 3
		-- ===== color wheel =====
		local pickerBack = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 0.4, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 39 }, panel)
		local pk = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(268, 412), BackgroundColor3 = SURF }, pickerBack)
		corner(pk, 18)
		mk("UIStroke", { Color = WHITE, Transparency = 0.8, Thickness = 1.5 }, pk)
		__rvT2_3.pkTitle = lab(pk, "Pick a color", 14, FONTK, TXT, UDim2.fromOffset(16, 10), UDim2.new(1, -60, 0, 22))
		local pkClose = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = SURF2, Text = "X", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, pk)
		corner(pkClose, 13)
		local WR = 84
		local wheel = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 42), Size = UDim2.fromOffset(WR * 2, WR * 2), BackgroundTransparency = 1 }, pk)
		local NSTRIP = 72
		for i = 0, NSTRIP - 1 do
			local h1 = i / (NSTRIP * 2)
			local c1, c2 = Color3.fromHSV(h1, 1, 1), Color3.fromHSV((h1 + 0.5) % 1, 1, 1)
			local s = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(math.ceil(2 * PI * WR / (NSTRIP * 2)) + 3, WR * 2), BackgroundColor3 = WHITE, BorderSizePixel = 0, Rotation = i * 180 / NSTRIP }, wheel)
			mk("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(0.499, c1), ColorSequenceKeypoint.new(0.501, c2), ColorSequenceKeypoint.new(1, c2) }) }, s)
		end
		-- white center (saturation = distance from the center) + dark layer (brightness)
		local NW = 14
		for j = NW, 1, -1 do
			local a = 1 - (j - 0.5) / (j + 0.5)
			local f = j / NW
			local ov = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WR * 2 * f, WR * 2 * f), BackgroundColor3 = WHITE, BackgroundTransparency = 1 - a, BorderSizePixel = 0, ZIndex = 2 }, wheel)
			corner(ov, 999)
		end
		local darkOv = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WR * 2, WR * 2), BackgroundColor3 = BLACK, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 }, wheel)
		corner(darkOv, 999)
		local marker = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 5 }, wheel)
		corner(marker, 9)
		mk("UIStroke", { Color = WHITE, Thickness = 3 }, marker)
		__rvT7_3.wheelHit = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 7 }, wheel)

		local pH, pS, pV, pCb = 0, 1, 1, nil
		local dragMode
		local pkPrev, pushing
		local function miniSlider(label, y)
			lab(pk, label, 11, FONTB, DIM, UDim2.fromOffset(16, y), UDim2.fromOffset(90, 16))
			local tr = mk("Frame", { Position = UDim2.fromOffset(16, y + 18), Size = UDim2.new(1, -32, 0, 12), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, pk)
			corner(tr, 6)
			local g = mk("UIGradient", {}, tr)
			local kn = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 3 }, tr)
			corner(kn, 9)
			mk("UIStroke", { Color = BLACK, Thickness = 2, Transparency = 0.3 }, kn)
			local hb = mk("TextButton", { Position = UDim2.fromOffset(-4, -8), Size = UDim2.new(1, 8, 1, 16), BackgroundTransparency = 1, Text = "", ZIndex = 4 }, tr)
			return tr, g, kn, hb
		end
		local sTr, sGrad, sKnob, sHit = miniSlider("SATURATION", 220)
		local vTr, vGrad, vKnob, vHit = miniSlider("BRIGHTNESS", 262)
		local pMode, pCols, pSlot = "solid", { "FF3C3C", "3C9BFF" }, 1
		local modeBtns, slotRow = {}, nil
		local refreshSlots
		do
			local mrow = mk("Frame", { Position = UDim2.fromOffset(16, 300), Size = UDim2.new(1, -32, 0, 26), BackgroundTransparency = 1 }, pk)
			mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, mrow)
			for i, m in ipairs({ { "solid", "Solid" }, { "rb", "Rainbow" }, { "grad", "Gradient" } }) do
				local b = mk("TextButton", { Size = UDim2.new(1 / 3, -4, 1, 0), BackgroundColor3 = SURF2, Text = m[2], Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = i }, mrow)
				corner(b, 13)
				modeBtns[m[1]] = b
			end
			slotRow = mk("Frame", { Position = UDim2.fromOffset(16, 334), Size = UDim2.new(1, -32, 0, 30), BackgroundTransparency = 1, Visible = false }, pk)
			mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, slotRow)
		end
		pkPrev = mk("Frame", { Position = UDim2.fromOffset(16, 376), Size = UDim2.new(1, -128, 0, 28), BorderSizePixel = 0 }, pk)
		corner(pkPrev, 8)
		mk("UIStroke", { Color = WHITE, Transparency = 0.6, Thickness = 1 }, pkPrev)
		local pkDone = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 376), Size = UDim2.fromOffset(86, 28), BackgroundColor3 = WHITE, Text = "Done", Font = FONTK, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, pk)
		corner(pkDone, 14)
		acc(pkDone)

		local function push(fromBox)
			local c = Color3.fromHSV(pH, pS, pV)
			local a = pH * 2 * PI
			marker.BackgroundColor3 = c
			marker.Position = UDim2.new(0.5, math.sin(a) * WR * pS, 0.5, -math.cos(a) * WR * pS)
			darkOv.BackgroundTransparency = pV
			sGrad.Color = ColorSequence.new(Color3.fromHSV(pH, 0, pV), Color3.fromHSV(pH, 1, pV))
			vGrad.Color = ColorSequence.new(BLACK, Color3.fromHSV(pH, pS, 1))
			sKnob.Position = UDim2.fromScale(pS, 0.5)
			vKnob.Position = UDim2.fromScale(pV, 0.5)
			sKnob.BackgroundColor3, vKnob.BackgroundColor3 = c, c
			pkPrev.BackgroundColor3 = c
			if pMode == "grad" then pCols[pSlot] = __rvT1_3.hexOf(c) end
			local hx = (pMode == "rb") and "RB" or (pMode == "grad") and ("G:" .. table.concat(pCols, ",")) or __rvT1_3.hexOf(c)
			if refreshSlots and pMode == "grad" then refreshSlots() end
			if pCb then pCb(hx) end
		end
		local function paintModes()
			for k, b in pairs(modeBtns) do
				b.BackgroundColor3 = (k == pMode) and TXT or SURF2
				b.TextColor3 = (k == pMode) and INK or TXT
			end
			slotRow.Visible = pMode == "grad"
			if pMode == "grad" then refreshSlots() end
		end
		refreshSlots = function()
			for _, c in ipairs(slotRow:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
			for i, hx in ipairs(pCols) do
				local b = mk("TextButton", { Size = UDim2.fromOffset(30, 26), BackgroundColor3 = fromHex(hx) or WHITE, Text = "", AutoButtonColor = false, LayoutOrder = i }, slotRow)
				corner(b, 8)
				mk("UIStroke", { Color = WHITE, Thickness = (i == pSlot) and 2.4 or 0.8, Transparency = (i == pSlot) and 0 or 0.6 }, b)
				b.MouseButton1Click:Connect(function()
					click()
					pSlot = i
					pH, pS, pV = (fromHex(pCols[i]) or WHITE):ToHSV()
					push()
				end)
			end
			if #pCols < 5 then
				local a = mk("TextButton", { Size = UDim2.fromOffset(26, 26), BackgroundColor3 = SURF2, Text = "+", Font = FONTK, TextSize = 14, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 20 }, slotRow)
				corner(a, 13)
				a.MouseButton1Click:Connect(function()
					click()
					pCols[#pCols + 1] = pCols[#pCols]
					pSlot = #pCols
					push()
				end)
			end
			if #pCols > 2 then
				local r = mk("TextButton", { Size = UDim2.fromOffset(26, 26), BackgroundColor3 = SURF2, Text = "-", Font = FONTK, TextSize = 14, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 21 }, slotRow)
				corner(r, 13)
				r.MouseButton1Click:Connect(function()
					click()
					table.remove(pCols, pSlot)
					pSlot = math.clamp(pSlot, 1, #pCols)
					pH, pS, pV = (fromHex(pCols[pSlot]) or WHITE):ToHSV()
					push()
				end)
			end
		end
		for k, b in pairs(modeBtns) do
			b.MouseButton1Click:Connect(function()
				click()
				pMode = k
				if k == "grad" then
					if #pCols < 2 then pCols = { __rvT1_3.hexOf(Color3.fromHSV(pH, pS, pV)), "3C9BFF" } end
					pSlot = math.clamp(pSlot, 1, #pCols)
					pCols[pSlot] = __rvT1_3.hexOf(Color3.fromHSV(pH, pS, pV))
				end
				paintModes()
				push()
			end)
		end
		local function ptr(input)
			if input.UserInputType == Enum.UserInputType.Touch then return Vector2.new(input.Position.X, input.Position.Y) end
			return UserInputService:GetMouseLocation()
		end
		local function applyDrag(pos)
			if dragMode == "wheel" then
				local c = wheel.AbsolutePosition + wheel.AbsoluteSize / 2
				local dx, dy = pos.X - c.X, pos.Y - c.Y
				local dist = math.sqrt(dx * dx + dy * dy)
				if dist > 4 then pH = (math.atan2(dx, -dy) / (2 * PI)) % 1 end
				pS = math.clamp(dist / (WR * wheel.AbsoluteSize.X / (WR * 2)), 0, 1)
				push()
			elseif dragMode == "s" then
				pS = math.clamp((pos.X - sTr.AbsolutePosition.X) / math.max(sTr.AbsoluteSize.X, 1), 0, 1)
				push()
			elseif dragMode == "v" then
				pV = math.clamp((pos.X - vTr.AbsolutePosition.X) / math.max(vTr.AbsoluteSize.X, 1), 0, 1)
				push()
			end
		end
		local function startDrag(hitBtn, mode)
			hitBtn.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragMode = mode
					applyDrag(ptr(input))
				end
			end)
		end
		startDrag(__rvT7_3.wheelHit, "wheel")
		startDrag(sHit, "s")
		startDrag(vHit, "v")
		bind(UserInputService.InputChanged, function(input)
			if dragMode and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				applyDrag(ptr(input))
			end
		end)
		bind(UserInputService.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragMode = nil end
		end)
		__rvT1_3.closePicker = function()
			pickerBack.Visible = false
			pCb = nil
			dragMode = nil
		end
		pkClose.MouseButton1Click:Connect(function() click() __rvT1_3.closePicker() end)
		pkDone.MouseButton1Click:Connect(function() click() __rvT1_3.closePicker() end)
		local function openPicker(title, hex, cb)
			pCb = nil
			if hex == "RB" then
				pMode = "rb"
				pH, pS, pV = Color3.fromHSV(0, 0.9, 1):ToHSV()
			elseif type(hex) == "string" and hex:sub(1, 2) == "G:" then
				pMode = "grad"
				pCols = {}
				for x in hex:sub(3):gmatch("%x%x%x%x%x%x") do if #pCols < 5 then pCols[#pCols + 1] = x end end
				if #pCols < 2 then pCols = { "FF3C3C", "3C9BFF" } end
				pSlot = 1
				pH, pS, pV = (fromHex(pCols[1]) or WHITE):ToHSV()
			else
				pMode = "solid"
				pH, pS, pV = (fromHex(hex) or WHITE):ToHSV()
			end
			paintModes()
			__rvT2_3.pkTitle.Text = title
			pickerBack.Visible = true
			push()
			pCb = cb
		end

		U.openPicker = openPicker
		local dynShow = {}
		function U.colorRow(parent, order, text, key, cb)
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = SURF, LayoutOrder = order }, parent)
			corner(f, 10)
			lab(f, text, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(0.45, 0, 1, 0))
			local wb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = WHITE, Text = "", AutoButtonColor = false }, f)
			corner(wb, 14)
			mk("UIGradient", { Rotation = 35, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C3(255, 60, 60)), ColorSequenceKeypoint.new(0.34, C3(60, 230, 80)), ColorSequenceKeypoint.new(0.67, C3(70, 90, 255)), ColorSequenceKeypoint.new(1, C3(255, 60, 60)) }) }, wb)
			local prev = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.fromOffset(64, 28), BorderSizePixel = 0, Text = "", AutoButtonColor = false }, f)
			corner(prev, 8)
			mk("UIStroke", { Color = WHITE, Transparency = 0.6, Thickness = 1 }, prev)
			local function show() prev.BackgroundColor3 = fromHex(state[key]) or SURF2 end
			local function openIt()
				click()
				openPicker(text, state[key], function(h)
					state[key] = h
					show()
					if cb then cb(h) end
					saveSoon()
				end)
			end
			wb.MouseButton1Click:Connect(openIt)
			prev.MouseButton1Click:Connect(openIt)
			syncs[#syncs + 1] = show
			dynShow[#dynShow + 1] = function() if U.isDynColor(state[key]) then show() end end
			show()
			return f
		end

		local RAINBOW = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C3(255, 60, 60)), ColorSequenceKeypoint.new(0.17, C3(255, 220, 40)), ColorSequenceKeypoint.new(0.34, C3(60, 230, 80)),
			ColorSequenceKeypoint.new(0.5, C3(40, 230, 240)), ColorSequenceKeypoint.new(0.67, C3(70, 90, 255)), ColorSequenceKeypoint.new(0.84, C3(240, 60, 240)), ColorSequenceKeypoint.new(1, C3(255, 60, 60)),
		})
		local function colorRow(order, text, key)
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = SURF, LayoutOrder = order }, p)
			corner(f, 10)
			lab(f, text, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(0.45, 0, 1, 0))
			local wb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = WHITE, Text = "", AutoButtonColor = false }, f)
			corner(wb, 14)
			mk("UIGradient", { Rotation = 35, Color = RAINBOW }, wb)
			local prev = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.fromOffset(64, 28), BorderSizePixel = 0, Text = "", AutoButtonColor = false }, f)
			corner(prev, 8)
			mk("UIStroke", { Color = WHITE, Transparency = 0.6, Thickness = 1 }, prev)
			local function show()
				prev.BackgroundColor3 = fromHex(state[key]) or SURF2
			end
			local function openIt()
				click()
				openPicker(text, state[key], function(h)
					state[key] = h
					show()
					applyLook()
					saveSoon()
				end)
			end
			wb.MouseButton1Click:Connect(openIt)
			prev.MouseButton1Click:Connect(openIt)
			syncs[#syncs + 1] = show
			dynShow[#dynShow + 1] = function() if U.isDynColor(state[key]) then show() end end
			show()
		end
		task.spawn(function()
			while alive() do
				task.wait(0.15)
				local d = U.isDynColor
				if d(state.outA) or d(state.outB) or d(state.bgA) or d(state.bgB) then pcall(applyLook) end
				for _, f in ipairs(dynShow) do pcall(f) end
			end
		end)
		sliderRow(p, 7, "Outline thickness", 0, 6, function() return state.outThick end, function(v) state.outThick = math.floor(v * 10) / 10 applyLook() saveSoon() end, function(v) return string.format("%.1f", v) end, p)
		switchRow(p, 8, "Animate outline gradient", "outAnim")
		lab(p, "BACKGROUND", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 9
		switchRow(p, 10, "Custom background", "bgCustom", function() applyLook() end)
		colorRow(11, "Background color A", "bgA")
		colorRow(12, "Background color B", "bgB")
		sliderRow(p, 13, "Gradient angle", 0, 360, function() return state.bgRot end, function(v) state.bgRot = math.floor(v) applyLook() saveSoon() end, function(v) return math.floor(v) .. "\u{B0}" end, p)
		sliderRow(p, 14, "Background transparency", 0, 0.7, function() return state.bgTrans end, function(v) state.bgTrans = math.floor(v * 100) / 100 applyLook() saveSoon() end, pct, p)
		-- background gambar (asset id) + kilauan
		do
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = SURF, LayoutOrder = 15 }, p)
			corner(f, 10)
			lab(f, "Background image (Asset ID)", 11, FONTB, TXT, UDim2.fromOffset(10, 6), UDim2.new(1, -20, 0, 16))
			local box = mk("TextBox", { Position = UDim2.fromOffset(10, 28), Size = UDim2.new(1, -100, 0, 30), BackgroundColor3 = SURF2, Text = tostring(state.bgImageId or ""), PlaceholderText = "Example: 1234567890", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT }, f)
			corner(box, 8)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
			local ap = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 28), Size = UDim2.fromOffset(72, 30), Text = "Pasang", Font = FONTB, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, f))
			corner(ap, 8)
			ap.MouseButton1Click:Connect(function()
				click()
				state.bgImageId = (box.Text or ""):gsub("%D", "")
				box.Text = state.bgImageId
				applyLook()
				saveSoon()
			end)
		end
		switchRow(p, 16, "Kilauan background", "bgShine", function() applyLook() end)
		switchRow(p, 17, "Kilauan judul RenVersal", "titleShine", function() end)
		switchRow(p, 19, "Old round button logo", "logoOld", function() if U.applyLogoMode then U.applyLogoMode() end end)
		switchRow(p, 21, "Accent colors follow selected effect (default: red)", "accFollow", function() refresh() end)
		sliderRow(p, 18, "Kilauan intensitas", 0, 3, function() return tonumber(state.shine) or 1 end, function(v) state.shine = math.floor(v * 100 + 0.5) / 100 applyLook() saveSoon() end, function(v) return math.floor(v * 100 + 0.5) .. "%" end, p)
	end

	-- Credits
	do
		local p = subs["Credits"]
		local cc = mk("Frame", { Size = UDim2.new(1, 0, 0, 88), BackgroundColor3 = SURF, LayoutOrder = 0 }, p)
		corner(cc, 12)
		acc(mk("UIStroke", { Thickness = 1.5, Color = WHITE, Transparency = 0.35 }, cc), "Color")
		local cav = mk("ImageLabel", { Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. CONFIG.USER_ID .. "&w=150&h=150" }, cc)
		corner(cav, 30)
		acc(mk("UIStroke", { Thickness = 2.5, Color = WHITE }, cav), "Color")
		lab(cc, "CREATOR", 10, FONTK, DIM, UDim2.fromOffset(88, 12), UDim2.new(1, -100, 0, 14))
		cc.Size = UDim2.new(1, 0, 0, 96)
		local W0 = 200
		local oldC = mk("Frame", { Position = UDim2.fromOffset(88, 24), Size = UDim2.fromOffset(W0, 38), BackgroundTransparency = 1, ClipsDescendants = true }, cc)
		local newC = mk("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(88 + W0, 24), Size = UDim2.fromOffset(0, 38), BackgroundTransparency = 1, ClipsDescendants = true }, cc)
		local cName = lab(oldC, "...", 18, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.fromOffset(W0, 22))
		cName.TextTruncate = Enum.TextTruncate.AtEnd
		local cUser = lab(oldC, "", 11, FONT, DIM, UDim2.fromOffset(0, 22), UDim2.fromOffset(W0, 14))
		cUser.TextTruncate = Enum.TextTruncate.AtEnd
		local nName = lab(newC, "", 18, FONTK, TXT, UDim2.new(1, -W0, 0, 0), UDim2.fromOffset(W0, 22))
		nName.TextTruncate = Enum.TextTruncate.AtEnd
		local nUser = lab(newC, "", 11, FONT, DIM, UDim2.new(1, -W0, 0, 22), UDim2.fromOffset(W0, 14))
		nUser.TextTruncate = Enum.TextTruncate.AtEnd
		local cThanks = lab(cc, "Thanks for using RenVersal!", 11, FONT, DIM, UDim2.fromOffset(88, 62), UDim2.new(1, -100, 0, 28))
		cThanks.TextWrapped = true
		cThanks.TextYAlignment = Enum.TextYAlignment.Top
		local owners, info = {}, {}
		do
			local ids = {}
			for id in pairs(CONFIG.CREATORS) do ids[#ids + 1] = id end
			table.sort(ids, function(x, y) if x == CONFIG.USER_ID then return true end if y == CONFIG.USER_ID then return false end return x < y end)
			owners = ids
		end
		local function headshot(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end
		local function fetchInfo(id)
			local ok, r = pcall(function() return game:GetService("UserService"):GetUserInfosByUserIdsAsync({ id }) end)
			if ok and type(r) == "table" and r[1] then
				info[id] = { user = r[1].Username, disp = r[1].DisplayName }
				return
			end
			local ok2, n = pcall(function() return Players:GetNameFromUserIdAsync(id) end)
			if ok2 and n then info[id] = { user = n, disp = n } end
		end
		local function txtOf(id) local i = info[id] return i and i.disp or "...", i and ("@" .. i.user) or "" end
		function __rvT3_3.paintOwner(id) cName.Text, cUser.Text = txtOf(id) end
		local rev = mk("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(74, 14), Size = UDim2.fromOffset(0, 60), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 3 }, cc)
		local rimg = mk("ImageLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "", ZIndex = 3 }, rev)
		corner(rimg, 30)
		local sweep = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(74, 44), Size = UDim2.fromOffset(3, 60), BorderSizePixel = 0, BackgroundColor3 = WHITE, Visible = false, ZIndex = 4 }, cc)
		corner(sweep, 2)
		acc(sweep, "BackgroundColor3")
		task.spawn(function()
			for _, id in ipairs(owners) do task.spawn(fetchInfo, id) end
			cav.Image = headshot(owners[1] or CONFIG.USER_ID)
			local cur, lastF = 1, os.clock()
			while alive() and gui and gui.Parent do
				repeat
				if os.clock() - lastF > 90 then lastF = os.clock() for _, id in ipairs(owners) do task.spawn(fetchInfo, id) end end
				for _ = 1, 8 do __rvT3_3.paintOwner(owners[cur] or CONFIG.USER_ID) task.wait(0.5) end
				if #owners < 2 or not (cc.Parent and cc.AbsoluteSize.X > 0) then break end
				local nxt = cur % #owners + 1
				local nid = owners[nxt]
				rimg.Image = headshot(nid)
				local W = math.max(80, math.floor(cc.AbsoluteSize.X - 100))
				for _, l in ipairs({ cName, cUser, nName, nUser }) do l.Size = UDim2.fromOffset(W, l.Size.Y.Offset) end
				nName.Position = UDim2.new(1, -W, 0, 0)
				nUser.Position = UDim2.new(1, -W, 0, 22)
				oldC.Size = UDim2.fromOffset(W, 38)
				newC.Position = UDim2.fromOffset(88 + W, 24)
				nName.Text, nUser.Text = txtOf(nid)
				sweep.Visible = true
				local t0, dur = os.clock(), 1.1
				while true do
					local a = math.clamp((os.clock() - t0) / dur, 0, 1)
					local e = -(math.cos(math.pi * a) - 1) / 2
					rev.Size = UDim2.fromOffset(60 * e, 60)
					local x = 74 - 60 * e -- garis menyapu kanan -> kiri, tinggi mengikuti lengkung lingkaran
					local dx = x - 44
					local h = 2 * math.sqrt(math.max(0, 900 - dx * dx))
					sweep.Position = UDim2.fromOffset(x, 44)
					sweep.Size = UDim2.fromOffset(3, math.max(2, h))
					-- name: erased-swept in the same direction
					oldC.Size = UDim2.fromOffset(W * (1 - e), 38)
					newC.Size = UDim2.fromOffset(W * e, 38)
					if a >= 1 then break end
					RunService.Heartbeat:Wait()
				end
				cav.Image = headshot(nid)
				sweep.Visible = false
				rev.Size = UDim2.fromOffset(0, 60)
				cName.Text, cUser.Text = txtOf(nid)
				oldC.Size = UDim2.fromOffset(W, 38)
				newC.Size = UDim2.fromOffset(0, 38)
				cur = nxt
				until true
			end
		end)
		local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = SURF, LayoutOrder = 1 }, p)
		corner(f, 10)
		local ic = mk("Frame", { Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = C3(88, 101, 242), BorderSizePixel = 0 }, f)
		corner(ic, 17)
		local icf = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(20, 14), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, ic)
		corner(icf, 7)
		for _, ex in ipairs({ 0.3, 0.7 }) do
			local eye = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(ex, 0.5), Size = UDim2.fromOffset(4, 6), BackgroundColor3 = C3(88, 101, 242), BorderSizePixel = 0 }, icf)
			corner(eye, 2)
		end
		imgOver(ic, CONFIG.DC_ICON, function() icf.Visible = false end, CONFIG.DC_ICON_ALT, 17)
		lab(f, "Join the Discord server", 12, FONTK, TXT, UDim2.fromOffset(54, 8), UDim2.new(1, -140, 0, 18))
		lab(f, CONFIG.DISCORD, 11, Enum.Font.Code, DIM, UDim2.fromOffset(54, 27), UDim2.new(1, -140, 0, 18))
		local cp = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(70, 28), BackgroundColor3 = C3(88, 101, 242), Text = "Copy", Font = FONTK, TextSize = 12, TextColor3 = WHITE, AutoButtonColor = false }, f)
		corner(cp, 8)
		cp.MouseButton1Click:Connect(function()
			click()
			cp.Text = copyText(CONFIG.DISCORD) and "Copied" or "Manual"
			task.delay(1.6, function() cp.Text = "Copy" end)
		end)

		lab(p, "SEND FEEDBACK", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 3
		__rvT3_3.fbCat = "Feedback"
		local fbBox = mk("TextBox", { Size = UDim2.new(1, 0, 0, 120), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Write your suggestion, bug or feedback here...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 4 }, p)
		corner(fbBox, 10)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, fbBox)
		fbBox:GetPropertyChangedSignal("Text"):Connect(function()
			if #fbBox.Text > 900 then fbBox.Text = fbBox.Text:sub(1, 900) end
		end)
		local send = acc(mk("TextButton", { Size = UDim2.new(1, 0, 0, 38), Text = "SEND TO DISCORD", Font = FONTK, TextSize = 13, TextColor3 = INK, AutoButtonColor = false, LayoutOrder = 6 }, p))
		corner(send, 11)
		local fbStatus = lab(p, "", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 34))
		fbStatus.LayoutOrder = 7
		fbStatus.TextWrapped = true
		fbStatus.TextYAlignment = Enum.TextYAlignment.Top
		lab(p, "Messages are sent via webhook (needs an executor with a request function). The webhook is set in CONFIG.WEBHOOK_URL at the top of the script.", 10, Enum.Font.Gotham, DIM, nil, UDim2.new(1, 0, 0, 40)).LayoutOrder = 8
		local FB_COOLDOWN = 86400
		local function say(t, ok)
			fbStatus.Text = t
			fbStatus.TextColor3 = (ok == nil) and DIM or (ok and C3(90, 220, 130) or C3(255, 110, 100))
		end
		function coolMsg(left)
			local h, m = math.floor(left / 3600), math.floor((left % 3600) / 60)
			return T("You can send feedback again in") .. " " .. h .. "h " .. m .. "m"
		end
		do
			local left0 = FB_COOLDOWN - (os.time() - (state.fbLast or 0))
			if left0 > 0 then say(coolMsg(left0), false) end
		end
		send.MouseButton1Click:Connect(function()
			click()
			local msg = (fbBox.Text:gsub("^%s+", ""))
			msg = (msg:gsub("%s+$", ""))
			if #msg < 5 then say("Message too short.", false) return end
			local left = FB_COOLDOWN - (os.time() - (state.fbLast or 0))
			if left > 0 then say(coolMsg(left), false) return end
			say("Sending...")
			task.spawn(function()
				local ok, err = __rvT1_1.sendFeedback(__rvT3_3.fbCat, msg, true)
				if ok then
					state.fbLast = os.time()
					saveSoon()
					say("Sent - Thank you!", true)
					fbBox.Text = ""
				else
					if CONFIG.WEBHOOK_URL == "" then copyText(msg) end
					say(tostring(err), false)
				end
			end)
		end)

		-- ---------- Info sub-tabs: Feedback | Exclusive ----------
		local subRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 2 }, p)
		mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, subRow)
		local infoSub, subBtns = "Feedback", {}
		local function showInfoSub()
			for n2, b2 in pairs(subBtns) do
				b2.BackgroundColor3 = (n2 == infoSub) and TXT or SURF
				b2.TextColor3 = (n2 == infoSub) and INK or DIM
			end
			for _, ch in ipairs(p:GetChildren()) do
				if ch:IsA("GuiObject") then
					local lo = ch.LayoutOrder
					if lo >= 3 and lo < 20 then ch.Visible = (infoSub == "Feedback")
					elseif lo >= 20 then ch.Visible = (infoSub == "Exclusive") end
				end
			end
		end
		restyle[#restyle + 1] = showInfoSub
		U.goExclusive = function()
			if U.setTab then U.setTab(3) end
			if U.gotoTool then U.gotoTool("Info") end
			infoSub = "Exclusive"
			showInfoSub()
		end
		for i2, n2 in ipairs({ "Feedback", "Exclusive" }) do
			local b2 = mk("TextButton", { Size = UDim2.fromOffset(100, 28), BackgroundColor3 = SURF, Text = n2, Font = FONTB, TextSize = 12, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = i2 }, subRow)
			corner(b2, 14)
			subBtns[n2] = b2
			b2.MouseButton1Click:Connect(function() click() infoSub = n2 showInfoSub() end)
		end
		local exOrd = 20
		local function exCard(title2, body2, h)
			local cf = mk("Frame", { Size = UDim2.new(1, 0, 0, h or 54), BackgroundColor3 = SURF, LayoutOrder = exOrd }, p)
			exOrd += 1
			corner(cf, 10)
			local tl = lab(cf, title2, 12, FONTK, TXT, UDim2.fromOffset(12, 7), UDim2.new(1, -24, 0, 16))
			acc(tl, "TextColor3")
			tl.TextColor3 = WHITE
			local bl = lab(cf, body2, 10, FONT, DIM, UDim2.fromOffset(12, 25), UDim2.new(1, -24, 1, -30))
			bl.TextWrapped = true
			bl.TextYAlignment = Enum.TextYAlignment.Top
			return cf
		end
		do
			local hh = lab(p, "PREMIUM ACCESS", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16))
			hh.LayoutOrder = exOrd exOrd += 1
			;(function()
				local MPS = game:GetService("MarketplaceService")
				local passId = tonumber(CONFIG.EXCLUSIVE_PASS_ID) or 0
				if passId <= 0 then passId = 2058250250 end
				local placeId = tonumber(CONFIG.EXCLUSIVE_PLACE_ID) or 0
				if placeId <= 0 then placeId = 99651852970892 end
				local cf = mk("Frame", { Size = UDim2.new(1, 0, 0, 176), BackgroundColor3 = SURF, LayoutOrder = exOrd }, p)
				exOrd += 1
				corner(cf, 10)
				acc(mk("UIStroke", { Thickness = 1.5, Color = WHITE, Transparency = 0.35 }, cf), "Color")
				local t1 = lab(cf, "GO PREMIUM", 14, FONTK, WHITE, UDim2.fromOffset(12, 8), UDim2.new(1, -24, 0, 18))
				local hook = lab(cf, "Buy it once and get lifetime access.", 12, FONTB, C3(255, 200, 62), UDim2.fromOffset(12, 28), UDim2.new(1, -24, 0, 16))
				local stL = lab(cf, passId > 0 and "Unlock every Premium feature: Online list, Join any players, Find Players, Avatar, Stats, Bring, Troll, Global announce and all Tools. You also get a PAID USER badge. No subscription, no renewals." or "Purchase is not set up yet.", 10, FONT, DIM, UDim2.fromOffset(12, 46), UDim2.new(1, -24, 0, 52))
				stL.TextWrapped = true
				stL.TextYAlignment = Enum.TextYAlignment.Top
				local function say2(t) stL.Text = t if __rvT1_3.exclMsg then pcall(__rvT1_3.exclMsg, t) end end
				lab(cf, "RenVersal 4.9  \u{2022}  Pass " .. passId, 8, FONT, DIM, UDim2.new(0, 12, 1, -14), UDim2.new(1, -24, 0, 10))
				local function owns()
					local okO, o = pcall(function() return MPS:UserOwnsGamePassAsync(player.UserId, passId) end)
					if okO then return o == true end
					-- cadangan: cek lewat API inventory
					local okH, r = pcall(function()
						local rq = httpReq()
						if not rq then return nil end
						return rq({ Url = "https://inventory.roblox.com/v1/users/" .. player.UserId .. "/items/GamePass/" .. passId .. "/is-owned", Method = "GET" })
					end)
					if okH and type(r) == "table" and type(r.Body) == "string" then return r.Body:find("true", 1, true) ~= nil end
					return nil
				end
				local function claim(silent)
					if passId <= 0 then return false end
					local o = owns()
					if o == nil then if not silent then say2("Could not verify ownership right now. Try again in a moment.") end return false end
					if o == false then if not silent then say2("We could not find the Game Pass on your account yet. Finish the purchase, then tap VERIFY.") end return false end
					local rv = U.fb("GET", "revoked/" .. player.UserId)
					if type(rv) == "table" and rv.t then
						if not silent then say2("Your Premium was switched off by the creator. Contact them on Discord.") end
						return false
					end
					local ex = U.fb("GET", "access/" .. player.UserId)
					if type(ex) == "table" and ex.n and ex.by ~= "gamepass" then
						if not silent then say2("Premium is already active on your account.") end
						return true
					end
					local perm = {}
					for k, v in pairs(CONFIG.EXCLUSIVE_PERM or {}) do perm[k] = v end
					local _, okW = U.fb("PUT", "access/" .. player.UserId, { n = player.Name, by = "gamepass", t = os.time() * 1000, perm = perm })
					if okW then
						if CONFIG.EXCLUSIVE_GIVES_SCRIPT then U.fb("PUT", "sa/" .. player.UserId, { n = player.Name, by = "gamepass", t = os.time() * 1000 }) end
						U.paidMap[tostring(player.UserId)] = true
						if not silent then say2("Purchase verified. Welcome, PAID USER! Premium unlocks in a few seconds - no rejoin needed.") end
						if not (type(ex) == "table" and ex.by == "gamepass") then U.note("Purchase verified - Premium unlocked!") end
					end
					return okW
				end
				local function ebtn(txt, x, w, y, fn, accent)
					local b = mk("TextButton", { Position = UDim2.new(x, 12, 0, y), Size = UDim2.new(w, -8, 0, 34), BackgroundColor3 = SURF2, Text = txt, Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, cf)
					corner(b, 9)
					if accent then acc(b) b.TextColor3 = INK end
					b.MouseButton1Click:Connect(function() click() fn() end)
				end
				local function link() return "https://www.roblox.com/game-pass/" .. passId end
				__rvT1_3.exclBuy = function()
					if passId <= 0 then say2("Purchase is not set up yet.") return end
					local okP = pcall(function() MPS:PromptGamePassPurchase(player, passId) end)
					if not okP then
						copyText(link())
						say2("Could not open the purchase window here. Link copied - or tap GO TO GAME to buy it there. Then tap VERIFY.")
					elseif placeId > 0 and game.PlaceId ~= placeId then
						say2("Purchase window requested. If nothing appears, tap GO TO GAME (teleport) or COPY LINK, buy it, then come back and tap VERIFY.")
					else
						say2("Purchase window opened. Right after you buy it, we verify it and unlock Premium automatically.")
					end
				end
				ebtn("BUY WITH ROBUX", 0, 1, 100, __rvT1_3.exclBuy, true)
				__rvT1_3.exclVerify = function() task.spawn(function() say2("Checking your purchase...") claim(false) end) end
				ebtn("VERIFY", 0, 0.3, 138, __rvT1_3.exclVerify)
				ebtn("GO TO GAME", 0.3, 0.4, 138, function()
					if placeId <= 0 then say2("No game set.") return end
					if game.PlaceId == placeId then say2("You are already in the game. Tap BUY WITH ROBUX.") return end
					say2("Teleporting to the game where the Game Pass is sold...")
					pcall(function() game:GetService("TeleportService"):Teleport(placeId, player) end)
				end)
				ebtn("COPY LINK", 0.7, 0.3, 138, function()
					if passId > 0 then copyText(link()) say2("Game Pass link copied.") else say2("Purchase is not set up yet.") end
				end)
				if passId > 0 then
					pcall(function()
						MPS.PromptGamePassPurchaseFinished:Connect(function(plr, id, bought)
							if plr == player and id == passId and bought then
								say2("Payment received. Verifying your purchase...")
								task.spawn(function()
									for _ = 1, 6 do
										task.wait(2)
										if claim(true) then say2("Purchase verified. Welcome, PAID USER! Premium unlocks in a few seconds - no rejoin needed.") return end
									end
									say2("Could not verify yet. Tap VERIFY in a moment.")
								end)
							end
						end)
					end)
					task.spawn(function()
						task.wait(6)
						if alive() and not isCreator then claim(true) end
						if alive() and U.paidMap[tostring(player.UserId)] then hook.Text = "PAID USER - lifetime access active." end
					end)
				end
				task.spawn(function()
					while alive() do
						local d, okA = U.fb("GET", "access")
						if okA and type(d) == "table" then
							local m = {}
							for uid, v in pairs(d) do if type(v) == "table" and v.by == "gamepass" then m[tostring(uid)] = true end end
							U.paidMap = m
							if m[tostring(player.UserId)] and hook.Parent then hook.Text = "PAID USER - lifetime access active." end
						end
						task.wait(60)
					end
				end)
			end)()
			exCard("What is Premium?", "A special tier given by the creator. It unlocks the PREMIUM tab in the top bar with extra panels. The creator chooses which features each person gets, and for how long.", 66)
			exCard("Online / Join any players", "See who else is using RenVersal and jump into their server.")
			exCard("Find Players", "Look up any player by username or UserId and view their profile info.")
			exCard("Avatar", "Browse another player's avatar items and look at their outfit.")
			exCard("Stats", "Usage statistics panel.")
			exCard("Bring / Troll / Global announce", "Fun tools the creator grants case by case: bring a player, run troll effects, send global announcements.", 66)
			exCard("Tools access (live)", "The creator can also hide or unlock individual Tools for you. Changes apply instantly - no rejoin needed.", 66)
			exCard("How to get it", "1) Join the Discord (link above).  2) Send the creator your Roblox username or UserId.  3) The creator grants access: 1 hour, some days, or permanent. It unlocks live while the script is running - no rejoin.", 92)
		end
		showInfoSub()
	end

	-- ===== TOOLS: kalkulator, tic tac toe, executor =====
	function __rvT1_3.__buildTools()
		local __rvT7_4={} local __rvT6_4={} local __rvT5_4={} local __rvT4_4={} local __rvT3_4={} local __rvT2_4={} local __rvT1_4={} pageTools = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, body)
		__rvT2_4.TOOLS = { "Calculator", "Tic Tac Toe", "Reaction", "Memory", "RPS", "Guess Number", "Simon", "Arena", "Whack", "Executor", "Search script", "Notes", "Timer", "Info", "Chat", "Players", "Fast", "UI Detector", "AI", "Translate", "Weather", "Images", "Video", "YouTube", "Fling", "Animation", "Macro", "ESP Part", "Control Part", "Seat Bring", "Combat", "Annoy", "Extras", "Stress Test", "Moveset", "Chess" }
		local function say(t) if U.note then U.note(t) end end
		local tPages, tPills, tCur = {}, {}, "Calculator"
		function __rvT2_4.styleTools()
			for n, b in pairs(tPills) do
				b.BackgroundColor3 = (n == tCur) and TXT or SURF
				b.TextColor3 = (n == tCur) and INK or DIM
			end
		end
		restyle[#restyle + 1] = __rvT2_4.styleTools
		__rvT1_4.TW = { ["Weather"] = 62, ["Calculator"] = 84, ["Tic Tac Toe"] = 82, ["Executor"] = 72, ["Search script"] = 100, ["Notes"] = 70, ["Timer"] = 58, ["Info"] = 50, ["Chat"] = 50, ["Players"] = 72, ["Fast"] = 58, ["UI Detector"] = 84, ["AI"] = 40, ["Translate"] = 70, ["Images"] = 62, ["Video"] = 58, ["YouTube"] = 66, ["Fling"] = 58, ["Animation"] = 72, ["Macro"] = 58, ["Theme"] = 58, ["Profile"] = 58, ["Reaction"] = 72, ["Memory"] = 64, ["RPS"] = 48, ["Guess Number"] = 90, ["Simon"] = 58, ["Arena"] = 58, ["Whack"] = 58, ["ESP Part"] = 70, ["Bring Part"] = 80, ["Control Part"] = 84, ["Combat"] = 62, ["Annoy"] = 58, ["Extras"] = 58, ["Stress Test"] = 84, ["Moveset"] = 62, ["Seat Bring"] = 76, ["Chess"] = 62 }
		-- the tab bar can be dragged left/right (no need to widen the UI)
		__rvT2_4.toolBar = mk("ScrollingFrame", {
			Position = UDim2.fromOffset(0, 28),
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.X,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			ElasticBehavior = Enum.ElasticBehavior.Always,
		}, pageTools)
		mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, __rvT2_4.toolBar)
		for i, n in ipairs(__rvT2_4.TOOLS) do
			local pw = math.floor((__rvT1_4.TW[n] or 72) * 0.88)
			local b = mk("TextButton", {
				Size = UDim2.fromOffset(pw, 28),
				BackgroundColor3 = SURF,
				Text = n,
				Font = FONTB,
				TextSize = 10,
				TextColor3 = DIM,
				AutoButtonColor = false,
				TextScaled = true,
				LayoutOrder = i,
			}, __rvT2_4.toolBar)
			mk("UITextSizeConstraint", { MaxTextSize = 10, MinTextSize = 7 }, b)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, b)
			corner(b, 14)
			tPills[n] = b
			tPages[n] = mk("Frame", { Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 1, -62), BackgroundTransparency = 1, Visible = (i == 1) }, pageTools)
			b.MouseButton1Click:Connect(function()
				click()
				U.autoToolDone = true
				tCur = n
				for k, pg in pairs(tPages) do pg.Visible = (k == n) end
				__rvT2_4.styleTools()
			end)
		end
		__rvT2_4.styleTools()
		U.toolNames = __rvT2_4.TOOLS
		function U.showTool(n)
			if not tPages[n] then return end
			tCur = n
			U.autoToolDone = true
			for k, pg in pairs(tPages) do pg.Visible = (k == n) end
			__rvT2_4.styleTools()
			local win = U.win
			for _, t in ipairs(win and win.tabs or {}) do
				if t.name == "Tools" then pcall(function() win:Open() end) t:Select() break end
			end
		end
		-- ===== category sub-tabs + search for the tool list =====
		do
			local CATS = {
				{ "All", nil },
				{ "Mini games", { "Tic Tac Toe", "Reaction", "Memory", "RPS", "Guess Number", "Simon", "Arena", "Whack", "Calculator", "Chess" } },
				{ "Troll", { "Fling", "Annoy", "Extras", "Animation", "Moveset", "Control Part", "Seat Bring" } },
				{ "Utility", { "Weather", "Calculator", "Executor", "Search script", "Notes", "Timer", "Info", "Fast", "UI Detector", "AI", "Translate", "Macro", "Stress Test" } },
				{ "Social", { "Chat", "Players", "Arena" } },
				{ "Media", { "Images", "Video", "YouTube" } },
				{ "World", { "ESP Part", "Macro", "Extras", "Players" } },
			}
			table.remove(CATS[2][2], table.find(CATS[2][2], "Calculator")) -- not a game
			local catOf = {}
			for _, c in ipairs(CATS) do
				if c[2] then for _, n in ipairs(c[2]) do catOf[n] = (catOf[n] or "") .. "|" .. c[1]:lower() end end
			end
			local curCat, srch = "All", ""
			local function applyFilter()
				for _, n in ipairs(__rvT2_4.TOOLS) do
					local b = tPills[n]
					if b then
						local okC = (curCat == "All") or ((catOf[n] or ""):find("|" .. curCat:lower(), 1, true) ~= nil)
						local okS = srch == "" or n:lower():find(srch, 1, true) ~= nil or (catOf[n] or ""):find(srch, 1, true) ~= nil
						b.Visible = okC and okS and n ~= "AI" and n ~= "Executor" and n ~= "Search script" and n ~= "Info" and n ~= "Fast" and n ~= "Combat" and n ~= "Animation"
					end
				end
			end
			local cbar = mk("ScrollingFrame", { Size = UDim2.new(1, -34, 0, 24), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X }, pageTools)
			mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, cbar)
			local chipB = {}
			local function styleCats()
				for n, b in pairs(chipB) do
					b.BackgroundColor3 = (n == curCat) and TXT or SURF2
					b.TextColor3 = (n == curCat) and INK or TXT
				end
			end
			restyle[#restyle + 1] = styleCats
			for i, c in ipairs(CATS) do
				local b = mk("TextButton", { Size = UDim2.fromOffset(#c[1] * 6 + 20, 22), BackgroundColor3 = SURF2, Text = c[1], Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = i }, cbar)
				corner(b, 11)
				chipB[c[1]] = b
				b.MouseButton1Click:Connect(function()
					click() curCat = c[1] styleCats() applyFilter()
					-- open the first matching tool if the active tool is hidden
					if tPills[tCur] and not tPills[tCur].Visible then
						for _, n in ipairs(__rvT2_4.TOOLS) do if tPills[n] and tPills[n].Visible then tCur = n for k, pg in pairs(tPages) do pg.Visible = (k == n) end __rvT2_4.styleTools() break end end
					end
				end)
			end
			styleCats()
			local sB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(30, 24), BackgroundColor3 = SURF2, Text = "?", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, pageTools)
			corner(sB, 12)
			-- magnifying glass icon drawn with Frames (not emoji)
			sB.Text = ""
			local ring = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.46, 0, 0.44, 0), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 }, sB)
			corner(ring, 5)
			mk("UIStroke", { Color = TXT, Thickness = 1.6 }, ring)
			local hdl = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.66, 0, 0.7, 0), Size = UDim2.fromOffset(6, 2), BackgroundColor3 = TXT, BorderSizePixel = 0, Rotation = 45 }, sB)
			local sBox = mk("TextBox", { Size = UDim2.new(1, -34, 0, 24), BackgroundColor3 = SURF2, Text = "", PlaceholderText = "search tools...", PlaceholderColor3 = DIM, Font = FONTB, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false, Visible = false, ZIndex = 3 }, pageTools)
			corner(sBox, 12)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, sBox)
			sB.MouseButton1Click:Connect(function()
				click()
				sBox.Visible = not sBox.Visible
				cbar.Visible = not sBox.Visible
				if sBox.Visible then sBox:CaptureFocus() else sBox.Text = "" end
			end)
			sBox:GetPropertyChangedSignal("Text"):Connect(function() srch = sBox.Text:lower() applyFilter() end)
		end
		-- detect the game being played -> the matching tool opens automatically (once) when the Tools tab is opened
		function __rvT2_4.badName(n) n = tostring(n or ""):lower():gsub("%s+", "") return n == "" or n == "ugc" or n == "game" or n == "place" or n == "baseplate" or n == "unknown" end
		U.gameName = (not __rvT2_4.badName(game.Name) and game.Name) or "Loading game name..."
		task.spawn(function()
			local info
			for try = 1, 4 do
				local ok, r = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
				if ok and type(r) == "table" and not __rvT2_4.badName(r.Name) then info = r break end
				task.wait(1.5 * try)
			end
			if not info then
				-- fallback: Roblox web API (universe -> game name)
				local function web(url)
					local body
					local rq = (syn and syn.request) or request or http_request or (http and http.request)
					if rq then
						local ok, r = pcall(rq, { Url = url, Method = "GET" })
						if ok and type(r) == "table" and r.Body then body = r.Body end
					end
					if not body then local ok, r = pcall(function() return __rvT1_1.get(url) end) if ok then body = r end end
					if not body then return nil end
					local ok, d = pcall(function() return game:GetService("HttpService"):JSONDecode(body) end)
					return ok and d or nil
				end
				local u = web("https://apis.roblox.com/universes/v1/places/" .. game.PlaceId .. "/universe")
				local uid = (u and u.universeId) or game.GameId
				local g = uid and web("https://games.roblox.com/v1/games?universeIds=" .. tostring(uid))
				local row = g and g.data and g.data[1]
				if row and not __rvT2_4.badName(row.name) then info = { Name = row.name, Description = row.description or "" } end
			end
			if not info and not __rvT2_4.badName(game.Name) then info = { Name = game.Name, Description = "" } end
			if not info then U.gameName = "Unknown game" end
			if type(info) == "table" then
				U.gameName = tostring(info.Name or U.gameName)
				if U.onGameName then pcall(U.onGameName, U.gameName) end
				local blob = (U.gameName .. " " .. tostring(info.Description or "")):lower()
				local MAP = {
					{ "Fling", { "fling", "troll", "ragdoll" } },
					{ "Animation", { "roleplay", "role play", "brookhaven", "hangout", "dance", "town", "avatar", "fashion", "emote" } },
					{ "Macro", { "tycoon", "simulator", "clicker", "obby", "parkour", "grind", "farm", "idle" } },
				}
				for _, e in ipairs(MAP) do
					for _, kw in ipairs(e[2]) do
						if blob:find(kw, 1, true) then U.gameTool = e[1] U.gameKind = e[1] break end
					end
					if U.gameTool then break end
				end
			end
		end)
		__rvT2_4.execHook = nil
		function __rvT2_4.gotoTool(n)
			tCur = n
			for k, pg in pairs(tPages) do pg.Visible = (k == n) end
			__rvT2_4.styleTools()
		end
		U.gotoTool, U.toolPages, U.toolPills, U.toolNames = __rvT2_4.gotoTool, tPages, tPills, __rvT2_4.TOOLS
		task.spawn(function()
			while alive() and not U.autoToolDone do
				task.wait(0.4)
				if U.gameTool and pageTools.Visible and tPages[U.gameTool] then
					U.autoToolDone = true
					__rvT2_4.gotoTool(U.gameTool)
					pcall(function()
						local pb = tPills[U.gameTool]
						__rvT2_4.toolBar.CanvasPosition = Vector2.new(math.max(0, pb.AbsolutePosition.X - __rvT2_4.toolBar.AbsolutePosition.X + __rvT2_4.toolBar.CanvasPosition.X - 20), 0)
					end)
					if U.note then U.note("Opened " .. U.gameTool .. " (detected: " .. tostring(U.gameName) .. ")") end
				end
			end
		end)

		-- ---------- Audio: search, play, speed, copy ID ----------
		do
			U.stage()
			local pg = tPages["Audio"]
			if pg then
				local snd, curId, curName
				local speed = 1
				local avol = 1
				local function mkSnd()
					if snd and snd.Parent then return snd end
					snd = Instance.new("Sound")
					snd.Name = "_audtool"
					snd.Volume = 1
					snd.Parent = SoundService
					return snd
				end
				lab(pg, "Audio", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 20))
				local box = mk("TextBox", { Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, -70, 0, 28), BackgroundColor3 = SURF, Text = "", PlaceholderText = "search audio, or paste an ID…", PlaceholderColor3 = DIM, Font = FONT, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false, BorderSizePixel = 0 }, pg)
				corner(box, 8)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
				local goB = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 24), Size = UDim2.fromOffset(64, 28), Text = "Search", Font = FONTB, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, pg))
				corner(goB, 8)
				-- now playing
				local np = mk("Frame", { Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 104), BackgroundColor3 = SURF, BorderSizePixel = 0 }, pg)
				corner(np, 10)
				local npName = lab(np, "No audio yet", 12, FONTB, TXT, UDim2.fromOffset(10, 6), UDim2.new(1, -20, 0, 16))
				npName.TextTruncate = Enum.TextTruncate.AtEnd
				npName.Size = UDim2.new(1, -130, 0, 16)
				local npInfo = lab(np, "pick a result then press {i:play}", 10, FONT, DIM, UDim2.fromOffset(10, 22), UDim2.new(1, -20, 0, 14))
				local function bt(txt, x, w)
					local b = mk("TextButton", { Position = UDim2.fromOffset(x, 40), Size = UDim2.fromOffset(w, 26), BackgroundColor3 = SURF2, Text = txt, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, np)
					corner(b, 8)
					return b
				end
				-- ===== seek bar: drag dot + elapsed / remaining / total time =====
				do
					local tCur = lab(np, "0:00", 10, FONTB, TXT, UDim2.fromOffset(10, 76), UDim2.fromOffset(40, 16))
					local tTot = lab(np, "0:00", 10, FONTB, DIM, UDim2.new(1, -50, 0, 76), UDim2.fromOffset(40, 16), Enum.TextXAlignment.Right)
					local tRem = lab(np, "", 9, FONT, DIM, UDim2.new(0.5, -30, 0, 88), UDim2.fromOffset(60, 12), Enum.TextXAlignment.Center)
					local track = mk("TextButton", { Position = UDim2.fromOffset(54, 78), Size = UDim2.new(1, -108, 0, 12), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, np)
					local line = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = SURF2, BorderSizePixel = 0 }, track)
					corner(line, 2)
					local fill = acc(mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, line))
					corner(fill, 2)
					local dot = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 3 }, track)
					corner(dot, 7)
					mk("UIStroke", { Color = Color3.fromRGB(20, 22, 30), Thickness = 1.5 }, dot)
					local function fmt(t) t = math.max(0, math.floor(t)) return string.format("%d:%02d", math.floor(t / 60), t % 60) end
					local drag, dragFrac = false, 0
					local function frac(x)
						local w = track.AbsoluteSize.X
						return w > 0 and math.clamp((x - track.AbsolutePosition.X) / w, 0, 1) or 0
					end
					local function paint(f, cur, tot)
						fill.Size = UDim2.new(f, 0, 1, 0)
						dot.Position = UDim2.new(f, 0, 0.5, 0)
						tCur.Text = fmt(cur)
						tTot.Text = fmt(tot)
						tRem.Text = tot > 0 and ("-" .. fmt(tot - cur)) or ""
					end
					track.InputBegan:Connect(function(i)
						if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
							if snd and snd.Parent and snd.TimeLength > 0 then
								drag = true
								dragFrac = frac(i.Position.X)
								paint(dragFrac, dragFrac * snd.TimeLength, snd.TimeLength)
							end
						end
					end)
					bind(UserInputService.InputChanged, function(i)
						if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
							dragFrac = frac(i.Position.X)
							if snd and snd.Parent then paint(dragFrac, dragFrac * snd.TimeLength, snd.TimeLength) end
						end
					end)
					bind(UserInputService.InputEnded, function(i)
						if drag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
							drag = false
							if snd and snd.Parent and snd.TimeLength > 0 then pcall(function() snd.TimePosition = dragFrac * snd.TimeLength end) end
						end
					end)
					task.spawn(function()
						while alive() and pg.Parent do
							if not drag then
								if snd and snd.Parent and snd.TimeLength > 0 then
									paint(math.clamp(snd.TimePosition / snd.TimeLength, 0, 1), snd.TimePosition, snd.TimeLength)
								else
									paint(0, 0, 0)
								end
							end
							task.wait(0.1)
						end
					end)
				end
				local bStop = bt("{i:square}", 10, 32)
				local bPause = bt("{i:play}", 46, 32)
				local bCopy = bt("Copy ID", 82, 62)
				local bSlow = bt("−", 150, 26)
				local spLab = lab(np, "1.00x", 11, FONTB, TXT, UDim2.fromOffset(178, 44), UDim2.fromOffset(46, 18), Enum.TextXAlignment.Center)
				local bFast = bt("+", 226, 26)
				local bRst = bt("1x", 256, 30)
				-- audio volume (- / + buttons, 0% - 300%)
				local vmB = mk("TextButton", { Position = UDim2.new(1, -112, 0, 5), Size = UDim2.fromOffset(24, 20), BackgroundColor3 = SURF2, Text = "-", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, np)
				corner(vmB, 6)
				local vLab = lab(np, "Vol 100%", 10, FONTB, TXT, UDim2.new(1, -86, 0, 5), UDim2.fromOffset(52, 20), Enum.TextXAlignment.Center)
				local vpB = mk("TextButton", { Position = UDim2.new(1, -30, 0, 5), Size = UDim2.fromOffset(24, 20), BackgroundColor3 = SURF2, Text = "+", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, np)
				corner(vpB, 6)
				local function setVol(v)
					avol = math.clamp(math.floor(v * 10 + 0.5) / 10, 0, 3)
					vLab.Text = "Vol " .. math.floor(avol * 100 + 0.5) .. "%"
					if snd and snd.Parent then snd.Volume = avol end
				end
				vmB.MouseButton1Click:Connect(function() click() setVol(avol - 0.1) end)
				vpB.MouseButton1Click:Connect(function() click() setVol(avol + 0.1) end)
				local function holdMusic(on)
					U.musicHold = on and true or false
					pcall(applyMusic)
				end
				local function setSpeed(v)
					speed = math.clamp(math.floor(v * 100 + 0.5) / 100, 0.1, 4)
					spLab.Text = string.format("%.2fx", speed)
					if snd and snd.Parent then snd.PlaybackSpeed = speed end
				end
				bSlow.MouseButton1Click:Connect(function() click() setSpeed(speed - 0.1) end)
				bFast.MouseButton1Click:Connect(function() click() setSpeed(speed + 0.1) end)
				bRst.MouseButton1Click:Connect(function() click() setSpeed(1) end)
				bStop.MouseButton1Click:Connect(function()
					click()
					if snd and snd.Parent then snd:Stop() end
					holdMusic(false)
					npInfo.Text = "stopped"
				end)
				bPause.MouseButton1Click:Connect(function()
					click()
					if snd and snd.Parent and curId then
						if snd.IsPlaying then snd:Pause() npInfo.Text = "pause" else snd:Resume() npInfo.Text = "playing" end
					end
				end)
				local function copyId(id)
					local ok = pcall(function()
						if setclipboard then setclipboard(tostring(id)) elseif toclipboard then toclipboard(tostring(id)) else error("x") end
					end)
					say(ok and ("ID " .. id .. " copied") or ("ID: " .. id .. " (clipboard not supported)"))
				end
				bCopy.MouseButton1Click:Connect(function() click() if curId then copyId(curId) else say("no audio yet") end end)
				local plNext
				local playToken = 0
				local rowById = {}
				local function loadSound(id, vol, maxWait)
					local urls = { "rbxassetid://" .. id, "https://assetdelivery.roblox.com/v1/asset/?id=" .. id }
					local CP = game:GetService("ContentProvider")
					for _, u in ipairs(urls) do
						local s = Instance.new("Sound")
						s.Name = "_audtool"
						s.Volume = vol
						s.SoundId = u
						s.Parent = SoundService
						task.spawn(function() pcall(function() CP:PreloadAsync({ s }) end) end)
						local t0 = os.clock()
						while os.clock() - t0 < maxWait and not (s.IsLoaded and s.TimeLength > 0) do task.wait(0.1) end
						if s.IsLoaded and s.TimeLength > 0 then return s end
						s:Destroy()
					end
					return nil
				end
				local function markRow(id, ok)
					local r = rowById[tostring(id)]
					if not (r and r.pb and r.pb.Parent) then return end
					r.ok = ok
					r.pb.Text = ok and ">" or "X"
					r.pb.BackgroundColor3 = ok and Color3.fromRGB(70, 200, 130) or Color3.fromRGB(150, 60, 60)
					r.pb.TextColor3 = Color3.new(1, 1, 1)
					if not ok then r.f.LayoutOrder = 1000 + r.order end
				end
				local function play(id, name)
					id = tostring(id):gsub("%D", "")
					if id == "" then say("Invalid ID") return end
					curId, curName = id, name or ("Audio " .. id)
					npName.Text = curName .. "  \u{B7}  " .. id
					npInfo.Text = "loading…"
					playToken = playToken + 1
					local my = playToken
					if snd and snd.Parent then pcall(function() snd:Stop() snd:Destroy() end) end
					snd = nil
					holdMusic(true)
					task.spawn(function()
						local s = loadSound(id, 1, 6)
						if playToken ~= my then if s then s:Destroy() end return end
						if not s then
							holdMusic(false)
							npInfo.Text = "failed: audio cannot be played (private / deleted / not allowed in this game)"
							markRow(id, false)
							return
						end
						snd = s
						s.PlaybackSpeed = speed
						s.Volume = avol
						s.Looped = false
						holdMusic(true)
						s.Ended:Connect(function() if snd == s then holdMusic(false) npInfo.Text = "done" if plNext then task.defer(plNext) end end end)
						s:Play()
						markRow(id, true)
						npInfo.Text = string.format("playing \u{B7} %d:%02d", math.floor(s.TimeLength / 60), math.floor(s.TimeLength % 60))
					end)
				end
				local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 216), Size = UDim2.new(1, 0, 1, -216), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
				mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
				local status = lab(pg, "", 11, FONT, DIM, UDim2.fromOffset(0, 196), UDim2.new(1, 0, 0, 18))
				-- type filter (song / SFX) + search suggestions (tap = search immediately)
				local typeF = "all"
				local byCreator = false
				local searchFwd
				local chipBar = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 166), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X }, pg)
				mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, chipBar)
				local tChips = {}
				local function styleT()
					for k, b in pairs(tChips) do b.BackgroundColor3 = (k == typeF) and TXT or SURF2 b.TextColor3 = (k == typeF) and INK or TXT end
				end
				local function addChipA(txt, order, w)
					local b = mk("TextButton", { Size = UDim2.fromOffset(w or (16 + #txt * 6.5), 26), BackgroundColor3 = SURF2, Text = txt, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = order }, chipBar)
					corner(b, 13)
					return b
				end
				for i, t in ipairs({ { "all", "All" }, { "song", "Lagu" }, { "sfx", "SFX" } }) do
					local b = addChipA(t[2], i, 60)
					tChips[t[1]] = b
					b.MouseButton1Click:Connect(function() click() typeF = t[1] styleT() if searchFwd then searchFwd(box.Text ~= "" and box.Text or nil) end end)
				end
				styleT()
				local crB = addChipA("By creator", 5, 86)
				local function styleCr()
					crB.BackgroundColor3 = byCreator and U.accCol() or SURF2
					crB.TextColor3 = byCreator and INK or TXT
					box.PlaceholderText = byCreator and "creator username / UserId\u{2026}" or "search audio, or paste ID\u{2026}"
				end
				crB.MouseButton1Click:Connect(function()
					click() byCreator = not byCreator styleCr()
					if byCreator and box.Text ~= "" and searchFwd then searchFwd(box.Text) end
				end)
				local SUGG = { "phonk", "lofi", "meme", "jumpscare", "bass boost", "anime", "sad", "vine boom", "explosion", "rain", "remix", "tiktok", "funny", "scream" }
				for i, w in ipairs(SUGG) do
					addChipA(w, 10 + i).MouseButton1Click:Connect(function() click() box.Text = w if searchFwd then searchFwd(w) end end)
				end
				-- ===== playlist / music player: save songs, next, shuffle, repeat =====
				do
					local pl = state.audPl
					if type(pl) ~= "table" then pl = {} state.audPl = pl end
					local PLM = { shuffle = false, rep = "off" }
					local function plIndex(id) for i, e in ipairs(pl) do if tostring(e.id) == tostring(id) then return i end end end
					local function plRender()
						for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
						for i, e in ipairs(pl) do
							local r = mk("Frame", { Size = UDim2.new(1, -6, 0, 36), BackgroundColor3 = SURF, BorderSizePixel = 0, LayoutOrder = i }, list)
							corner(r, 8)
							local n = lab(r, tostring(e.name or e.id), 11, FONTB, (tostring(e.id) == tostring(curId)) and U.accCol() or TXT, UDim2.fromOffset(10, 3), UDim2.new(1, -100, 0, 16))
							n.TextTruncate = Enum.TextTruncate.AtEnd
							lab(r, tostring(e.id), 9, FONT, DIM, UDim2.fromOffset(10, 19), UDim2.new(1, -100, 0, 12))
							local pb = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -40, 0.5, 0), Size = UDim2.fromOffset(32, 26), Text = ">", Font = FONTB, TextSize = 13, TextColor3 = INK, AutoButtonColor = false }, r))
							corner(pb, 8)
							local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(30, 26), BackgroundColor3 = SURF2, Text = "X", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, r)
							corner(xb, 8)
							pb.MouseButton1Click:Connect(function() click() play(e.id, e.name) plRender() end)
							xb.MouseButton1Click:Connect(function() click() table.remove(pl, i) saveSoon() plRender() end)
						end
						if #pl == 0 then lab(list, "Playlist is empty. Play a song, then tap + Add.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 24)) end
						status.Text = "Playlist: " .. #pl .. " songs"
					end
					plNext = function(manual)
						if PLM.rep == "one" and curId and not manual then play(curId, curName) return end
						if #pl == 0 then return end
						local i = plIndex(curId) or 0
						local nx
						if PLM.shuffle and #pl > 1 then
							repeat nx = math.random(#pl) until nx ~= i
						else
							nx = i + 1
							if nx > #pl then if PLM.rep == "all" or manual then nx = 1 else return end end
						end
						play(pl[nx].id, pl[nx].name)
					end
					local bPl = addChipA("Playlist", 6, 70)
					local bAdd = addChipA("+ Add", 7, 56)
					local bNx = addChipA("Next", 8, 50)
					local bSh = addChipA("Shuffle", 9, 64)
					local bRp = addChipA("Repeat: off", 9.5, 92)
					bPl.MouseButton1Click:Connect(function() click() plRender() end)
					bAdd.MouseButton1Click:Connect(function()
						click()
						if not curId then say("Play a song first") return end
						if plIndex(curId) then say("Already in playlist") return end
						pl[#pl + 1] = { id = curId, name = curName }
						saveSoon()
						say("Added to playlist (" .. #pl .. ")")
					end)
					bNx.MouseButton1Click:Connect(function() click() plNext(true) end)
					bSh.MouseButton1Click:Connect(function()
						click() PLM.shuffle = not PLM.shuffle
						bSh.BackgroundColor3 = PLM.shuffle and U.accCol() or SURF2
						bSh.TextColor3 = PLM.shuffle and INK or TXT
					end)
					bRp.MouseButton1Click:Connect(function()
						click()
						PLM.rep = (PLM.rep == "off") and "all" or (PLM.rep == "all") and "one" or "off"
						bRp.Text = "Repeat: " .. PLM.rep
						bRp.BackgroundColor3 = PLM.rep ~= "off" and U.accCol() or SURF2
						bRp.TextColor3 = PLM.rep ~= "off" and INK or TXT
					end)
				end
				local function addRow(i, it)
					local r = mk("Frame", { Size = UDim2.new(1, -6, 0, (it.desc and it.desc ~= "") and 52 or 40), BackgroundColor3 = SURF, BorderSizePixel = 0, LayoutOrder = i }, list)
					corner(r, 8)
					local n = lab(r, it.name, 12, FONTB, TXT, UDim2.fromOffset(10, 4), UDim2.new(1, -110, 0, 16))
					n.TextTruncate = Enum.TextTruncate.AtEnd
					local info = tostring(it.id) .. (it.tag and ("  \u{B7}  " .. (it.tag == "sfx" and "SFX" or "Lagu")) or (it.kind and ("  \u{B7}  " .. tostring(it.kind)) or "")) .. (it.dur and string.format("  \u{B7}  %d:%02d", math.floor(it.dur / 60), math.floor(it.dur % 60)) or "") .. (it.by and ("  \u{B7}  " .. it.by) or "")
					lab(r, info, 10, FONT, DIM, UDim2.fromOffset(10, 21), UDim2.new(1, -110, 0, 14)).TextTruncate = Enum.TextTruncate.AtEnd
					if it.desc and it.desc ~= "" then
						lab(r, (tostring(it.desc):gsub("%s+", " ")), 9, FONT, MUTE or DIM, UDim2.fromOffset(10, 36), UDim2.new(1, -110, 0, 12)).TextTruncate = Enum.TextTruncate.AtEnd
					end
					local pb = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.fromOffset(32, 28), Text = ">", Font = FONTB, TextSize = 13, TextColor3 = INK, AutoButtonColor = false }, r))
					corner(pb, 8)
					local cb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(34, 28), BackgroundColor3 = SURF2, Text = "ID", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, r)
					corner(cb, 8)
					rowById[tostring(it.id)] = { f = r, pb = pb, order = i }
					pb.MouseButton1Click:Connect(function() click() play(it.id, it.name) end)
					cb.MouseButton1Click:Connect(function() click() copyId(it.id) end)
				end
				local function jget(url)
					local ok, body = pcall(function()
						local rq = httpReq()
						if rq then
							local res = rq({ Url = url, Method = "GET" })
							return res and res.Body
						end
						return __rvT1_1.get(url)
					end)
					if not ok or type(body) ~= "string" then return nil end
					local ok2, d = pcall(function() return HttpService:JSONDecode(body) end)
					return ok2 and d or nil
				end
				local busy = false
				local AUD = { q = nil, page = 1, count = 0, seen = {} }
				local search
				local function addMore()
					if not AUD.q then return end
					local mb = mk("TextButton", { Size = UDim2.new(1, -6, 0, 34), BackgroundColor3 = SURF2, Text = "Load more results", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 999 }, list)
					corner(mb, 8)
					mb.MouseButton1Click:Connect(function() click() mb.Text = "Loading..." task.spawn(search, nil, true) end)
				end
				function search(qq, more)
					local q = more and AUD.q or tostring(qq or box.Text):gsub("^%s+", ""):gsub("%s+$", "")
					if not q or q == "" then return end
					if not more then AUD = { q = nil, page = 1, count = 0, seen = {} } end
					if not more and not byCreator and q:match("^%d+$") then
						list:ClearAllChildren()
						mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
						addRow(1, { id = q, name = "Audio " .. q })
						play(q)
						status.Text = ""
						return
					end
					if busy then return end
					busy = true
					if not more then AUD.q = q end
					status.Text = more and "loading more…" or "searching…"
					task.spawn(function()
						local items = {}
						local enc = HttpService:UrlEncode(q)
						local ids, seenId = {}, AUD.seen
						local pgFrom = AUD.page
						local crQ = ""
						if byCreator then
							local uid = tonumber(q)
							if not uid then
								local okU, r = pcall(function() return Players:GetUserIdFromNameAsync((q:gsub("^@", ""))) end)
								uid = okU and r or nil
							end
							if uid then crQ = "&creatorType=User&creatorTargetId=" .. uid end
						end
						for pgN = pgFrom, pgFrom + 1 do
							local d = (not byCreator or crQ ~= "") and jget("https://apis.roblox.com/toolbox-service/v1/marketplace/3?keyword=" .. (byCreator and "" or enc) .. crQ .. "&num=30&pageNumber=" .. pgN)
							if d and type(d.data) == "table" then
								for _, x in ipairs(d.data) do
									local sid = tostring(x.id)
									if not seenId[sid] then seenId[sid] = true ids[#ids + 1] = sid end
								end
							end
						end
						if #ids > 0 then
							local byId = {}
							for s0 = 1, #ids, 30 do
								local chunk = {}
								for k = s0, math.min(s0 + 29, #ids) do chunk[#chunk + 1] = ids[k] end
								local dd2 = jget("https://apis.roblox.com/toolbox-service/v1/items/details?assetIds=" .. table.concat(chunk, ","))
								if dd2 and type(dd2.data) == "table" then
									for _, x in ipairs(dd2.data) do
										local a = x.asset or x
										if a and a.id then
											local ad = a.audioDetails or x.audioDetails
											if type(ad) ~= "table" then ad = {} end
											byId[tostring(a.id)] = { name = a.name, desc = a.description or x.description, by = x.creator and x.creator.name, dur = tonumber(ad.durationSeconds or ad.duration or a.duration), kind = ad.audioType or ad.type }
										end
									end
								end
							end
							local toks = {}
							for w in q:lower():gmatch("%S+") do toks[#toks + 1] = w end
							local ql = q:lower()
							local function score(nm)
								nm = tostring(nm or ""):lower()
								local sc = (nm == ql) and 6 or 0
								for _, w in ipairs(toks) do
									if nm:find(w, 1, true) then sc += 2 end
									local pat = w:gsub("%p", "%%%0")
									if nm:find("%f[%w]" .. pat .. "%f[%W]") then sc += 1 end
								end
								return sc
							end
							local all, good = {}, 0
							for k, id in ipairs(ids) do
								local m = byId[id] or {}
								local it = { id = id, name = m.name or ("Audio " .. id), by = m.by, dur = m.dur, kind = m.kind, desc = m.desc, sc = score(m.name), ord = k }
								all[#all + 1] = it
								if it.sc > 0 then good += 1 end
							end
							local function kindOf(it)
								local k = tostring(it.kind or ""):lower()
								if k:find("effect") or k:find("sfx") then return "sfx" end
								if k:find("music") or k:find("song") then return "song" end
								if it.dur then return (it.dur <= 20) and "sfx" or "song" end
								return nil
							end
							U.audKindOf = kindOf
							for _, it in ipairs(all) do
								it.tag = kindOf(it)
								if (good < 3 or it.sc > 0) and (typeF == "all" or it.tag == nil or it.tag == typeF) then items[#items + 1] = it end
							end
							table.sort(items, function(x, y) if x.sc ~= y.sc then return x.sc > y.sc end return x.ord < y.ord end)
						end
						busy = false
						AUD.page = pgFrom + 2
						if more then
							for _, ch in ipairs(list:GetChildren()) do if ch:IsA("TextButton") and ch.LayoutOrder == 999 then ch:Destroy() end end
						else
							list:ClearAllChildren()
							mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
							rowById = {}
						end
						if #items == 0 then
							status.Text = more and "no more results" or "no results / API blocked \u{2014} paste the ID directly then Search"
							if more then addMore() end
							return
						end
						status.Text = #items .. " results \u{B7} checking which can be played\u{2026}"
						for i, it in ipairs(items) do addRow(AUD.count + i, it) end
						AUD.count += #items
						addMore()
						list.Position = UDim2.fromOffset(0, 216)
						list.Size = UDim2.new(1, 0, 1, -216)
						local pending, okN = #items, 0
						local nextI, running = 1, 0
						local function pump()
							while running < 6 and nextI <= #items do
								local it = items[nextI]
								nextI += 1
								running += 1
								task.spawn(function()
									local s = loadSound(it.id, 0, 4)
									if s then s:Destroy() okN += 1 end
									markRow(it.id, s ~= nil)
									running -= 1
									pending -= 1
									if status.Parent then status.Text = #items .. " results \u{B7} " .. okN .. " can be played" .. (pending > 0 and (" \u{B7} checking " .. pending .. " more\u{2026}") or "") end
									pump()
								end)
							end
						end
						pump()
					end)
				end
				searchFwd = search
				goB.MouseButton1Click:Connect(function() click() search() end)
				box.FocusLost:Connect(function(enter) if enter then search() end end)
				-- shown as soon as the tab opens (no need to search first)
				local first = true
				pg:GetPropertyChangedSignal("Visible"):Connect(function()
					if pg.Visible and first then first = false box.Text = "phonk" search("phonk") end
				end)
				if pg.Visible then first = false search("phonk") end
			end
		end


		-- ---------- Fling & Reset (own body hits the target; click a player to fling; force reset) ----------
		do
			U.stage()
			local pg = tPages["Fling"]
			if pg then
				local TEAL, AMB, REDC = C3(45, 212, 191), C3(255, 181, 71), C3(214, 76, 70)
				local selPl, clickOn = nil, false
				lab(pg, "Fling & Reset", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 20))
				local function tbox(ph, txt, x, w, y)
					local b = mk("TextBox", { Position = UDim2.new(x, 0, 0, y), Size = UDim2.new(w, -4, 0, 28), BackgroundColor3 = SURF, Text = txt, PlaceholderText = ph, PlaceholderColor3 = DIM, Font = FONTB, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false, BorderSizePixel = 0 }, pg)
					corner(b, 8)
					return b
				end
				local function btn(txt, x, w, y, col, tcol)
					local b = mk("TextButton", { Position = UDim2.new(x, 0, 0, y), Size = UDim2.new(w, -4, 0, 28), BackgroundColor3 = col, Text = txt, Font = FONTB, TextSize = 11, TextColor3 = tcol or TXT, AutoButtonColor = false }, pg)
					corner(b, 8)
					return b
				end
				local pwBox = tbox("Studs (e.g. 100)", "100", 0, 0.34, 24)
				pwBox:GetPropertyChangedSignal("Text"):Connect(function()
					local t = pwBox.Text:gsub("%D", "")
					if t ~= pwBox.Text then pwBox.Text = t end
				end)
				local duBox = tbox("Duration (seconds)", "2.5", 0.34, 0.24, 24)
				local clickB = btn("CLICK PLAYER: OFF", 0.58, 0.42, 24, SURF2, TXT)
				local info = lab(pg, "Pick a player from the list, or turn on CLICK PLAYER and tap a player on screen.", 10, FONT, DIM, UDim2.fromOffset(0, 56), UDim2.new(1, 0, 0, 28))
				local resetB = btn("RESET / KILL DIRI", 0, 0.5, 86, REDC, WHITE)
				local unlockB = btn("UNLOCK RESET BUTTON", 0.5, 0.5, 86, SURF2, TXT)
				local touchB = btn("TOUCH FLING: OFF", 0, 0.36, 118, SURF2, TXT)
				local antiB = btn("ANTI FLING: " .. (state.antiFling and "ON" or "OFF"), 0.36, 0.36, 118, state.antiFling and TEAL or SURF2, state.antiFling and INK or TXT)
				local orbB = btn("STOP ORBIT", 0.72, 0.28, 118, SURF2, TXT)
				local retB = btn("RETURN AFTER FLING: " .. (state.flingReturn and "ON" or "OFF"), 0, 0.64, 152, state.flingReturn and TEAL or SURF2, state.flingReturn and INK or TXT)
				retB.MouseButton1Click:Connect(function()
					click()
					local on = not state.flingReturn
					U.flingReturn(on)
					saveSoon()
					retB.Text = "RETURN AFTER FLING: " .. (on and "ON" or "OFF")
					retB.BackgroundColor3, retB.TextColor3 = on and TEAL or SURF2, on and INK or TXT
					info.Text = on and "Return after fling enabled: if you get suddenly flung, you are returned to your previous position." or "Return after fling disabled."
				end)
				U.flingMode = (state.flingMode == "void") and "void" or "sky"
				state.flingPose.on = false -- Pose 3D dihapus (fling selalu default)
				local sBox = mk("TextBox", { Position = UDim2.fromOffset(0, 186), Size = UDim2.new(1, -4, 0, 26), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search player (display / username)...", PlaceholderColor3 = DIM, Font = FONT, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, pg)
				corner(sBox, 8)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, sBox)
				local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 216), Size = UDim2.new(1, 0, 1, -216), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
				mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
				local hl = Instance.new("Highlight")
				hl.FillColor, hl.OutlineColor, hl.FillTransparency, hl.DepthMode = TEAL, WHITE, 0.55, Enum.HighlightDepthMode.AlwaysOnTop
				local function showHl(pl)
					if pl and pl.Character then hl.Adornee = pl.Character hl.Parent = pl.Character else hl.Adornee = nil hl.Parent = nil end
				end
				local function doFling(pl)
					if not pl or pl == player then return end
					local ok, err = U.flingTarget(pl, tonumber(pwBox.Text), tonumber(duBox.Text))
					info.Text = ok and ("Fling -> " .. pl.DisplayName .. " ...") or ("Failed: " .. tostring(err))
				end
				resetB.MouseButton1Click:Connect(function()
					click()
					info.Text = U.forceReset() and "Reset/kill sent (Neck/joint removed + Health 0)." or "Character not found yet."
				end)
				unlockB.MouseButton1Click:Connect(function()
					click()
					info.Text = U.unlockResetButton() and "Reset button in the Roblox menu is forced on." or "Failed to open the reset button."
				end)
				touchB.MouseButton1Click:Connect(function()
					click()
					local on = not U.tfOn
					U.touchFling(on, tonumber(pwBox.Text))
					touchB.Text = on and "TOUCH FLING: ON" or "TOUCH FLING: OFF"
					touchB.BackgroundColor3, touchB.TextColor3 = on and AMB or SURF2, on and C3(30, 22, 6) or TXT
					info.Text = on and "Touch fling active: touch other players with your body to fling them." or "Touch fling disabled."
				end)
				antiB.MouseButton1Click:Connect(function()
					click()
					local on = not state.antiFling
					U.antiFling(on)
					saveSoon()
					antiB.Text = "ANTI FLING: " .. (on and "ON" or "OFF")
					antiB.BackgroundColor3, antiB.TextColor3 = on and TEAL or SURF2, on and INK or TXT
					info.Text = on and "Anti fling active: other players can't bump / fling you." or "Anti fling disabled."
				end)
				orbB.MouseButton1Click:Connect(function() click() U.orbitStop() info.Text = "Orbit stopped." end)
				local toolOn = false
				local toolB = btn("CLICK TOOL FLING: OFF", 0.64, 0.36, 152, SURF2, TXT)
				toolB.TextSize = 10
				local function paintClick()
					clickB.Text = clickOn and "CLICK PLAYER: ON" or "CLICK PLAYER: OFF"
					clickB.BackgroundColor3, clickB.TextColor3 = clickOn and TEAL or SURF2, clickOn and INK or TXT
					toolB.Text = toolOn and "CLICK TOOL FLING: ON" or "CLICK TOOL FLING: OFF"
					toolB.BackgroundColor3, toolB.TextColor3 = toolOn and TEAL or SURF2, toolOn and INK or TXT
					if not (clickOn or toolOn) then showHl(selPl) end
				end
				function U.setClickFling(kind, on)
					on = on and true or false
					if kind == "tool" then
						toolOn = on
						if on then clickOn = false end
						info.Text = on and "Tap a player: they get flung with your tool or gear." or "Click tool fling off."
					else
						clickOn = on
						if on then toolOn = false end
						info.Text = on and "Tap a player to fling them." or "Click fling off."
					end
					paintClick()
				end
				function U.clickFlingState(kind) if kind == "tool" then return toolOn end return clickOn end
				clickB.MouseButton1Click:Connect(function() click() U.setClickFling("body", not clickOn) end)
				toolB.MouseButton1Click:Connect(function() click() U.setClickFling("tool", not toolOn) end)
				local mouse = player:GetMouse()
				local function plAt(inst)
					while inst do
						local p = Players:GetPlayerFromCharacter(inst)
						if p then return p end
						inst = inst.Parent
					end
				end
				bind(UserInputService.InputBegan, function(input, gp)
					if not (clickOn or toolOn) or gp then return end
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
					local pl = (U.H and U.H.tapPlayer and U.H.tapPlayer(input.Position)) or plAt(mouse.Target)
					if pl and pl ~= player then
						selPl = pl
						showHl(pl)
						if toolOn then
							local ok, why = U.toolFling(pl, tonumber(duBox.Text))
							info.Text = ok and ("Tool fling on " .. pl.DisplayName .. " with " .. why) or why
						else
							doFling(pl)
						end
					end
				end)
				task.spawn(function() -- highlight the player under the cursor while click mode is active
					while alive() and not killed do
						if (clickOn or toolOn) and pg.Visible then
							local pl = plAt(mouse.Target)
							if pl and pl ~= player then showHl(pl) elseif not selPl then showHl(nil) end
						end
						task.wait(0.1)
					end
					pcall(function() hl:Destroy() end)
				end)
				local sig = ""
				local function refresh()
					local arr, names = {}, {}
					local fq = sBox.Text:lower()
					for _, pl in ipairs(Players:GetPlayers()) do
						if pl ~= player and (fq == "" or pl.DisplayName:lower():find(fq, 1, true) or pl.Name:lower():find(fq, 1, true)) then arr[#arr + 1] = pl names[#names + 1] = pl.UserId end
					end
					local s = table.concat(names, ",") .. "|" .. (selPl and selPl.UserId or 0) .. "|" .. fq
					if s == sig then return end
					sig = s
					for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
					if #arr == 0 then info.Text = "No other players in this server yet." end
					for i, pl in ipairs(arr) do
						local isSel = (selPl == pl)
						local r = mk("Frame", { Size = UDim2.new(1, -6, 0, 36), BackgroundColor3 = SURF, BorderSizePixel = 0, LayoutOrder = i }, list)
						corner(r, 8)
						if isSel then mk("UIStroke", { Color = TEAL, Thickness = 1.5 }, r) end
						local av = mk("ImageLabel", { Position = UDim2.fromOffset(5, 4), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = SURF2, Image = "rbxthumb://type=AvatarHeadShot&id=" .. pl.UserId .. "&w=100&h=100", BorderSizePixel = 0 }, r)
						corner(av, 14)
						local n = lab(r, pl.DisplayName, 12, FONTB, TXT, UDim2.fromOffset(40, 3), UDim2.new(1, -246, 0, 16))
						n.TextTruncate = Enum.TextTruncate.AtEnd
						lab(r, "@" .. pl.Name, 10, FONT, DIM, UDim2.fromOffset(40, 19), UDim2.new(1, -246, 0, 14)).TextTruncate = Enum.TextTruncate.AtEnd
						local sb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -66, 0.5, 0), Size = UDim2.fromOffset(60, 24), BackgroundColor3 = isSel and TEAL or SURF2, Text = isSel and "Selected" or "Select", Font = FONTB, TextSize = 11, TextColor3 = isSel and INK or TXT, AutoButtonColor = false }, r)
						corner(sb, 8)
						local fb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(58, 24), BackgroundColor3 = AMB, Text = "FLING", Font = FONTK, TextSize = 11, TextColor3 = C3(30, 22, 6), AutoButtonColor = false }, r)
						local ob = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -130, 0.5, 0), Size = UDim2.fromOffset(52, 24), BackgroundColor3 = SURF2, Text = "Orbit", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, r)
						corner(ob, 8)
						ob.MouseButton1Click:Connect(function()
							click()
							info.Text = U.orbitStart(pl) and ("Orbit ke " .. pl.DisplayName .. " (press STOP ORBIT)") or "Orbit failed."
						end)
						corner(fb, 8)
						sb.MouseButton1Click:Connect(function()
							click()
							selPl = pl
							showHl(pl)
							sig = ""
							refresh()
						end)
						fb.MouseButton1Click:Connect(function()
							click()
							selPl = pl
							showHl(pl)
							doFling(pl)
						end)
					end
				end
				sBox:GetPropertyChangedSignal("Text"):Connect(function() sig = "" pcall(refresh) end)
				task.spawn(function()
					while alive() and not killed do
						if pg.Visible then pcall(refresh) end
						task.wait(2)
					end
				end)
			end
		end

		-- ---------- Troll (small, merged into Tools; only shown to those with the 'troll' permission; optimized for phone screens) ----------
		do
			local pg = mk("Frame", { Size = UDim2.new(1, 0, 1, -108), Position = UDim2.fromOffset(0, 108), BackgroundTransparency = 1, Visible = false })
			U.trollPage = pg
			if pg then
				local TEAL, AMB = C3(45, 212, 191), C3(255, 181, 71)
				local sel, cache = nil, {}
				local noAcc = lab(pg, "This tab needs the 'Troll' permission from the creator.", 12, FONTB, DIM, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 40))
				local body = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pg)
				local selL = lab(body, "Target: (not selected)", 12, FONTK, TEAL, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 18))
				local ulist = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 84), BackgroundColor3 = SURF, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, body)
				corner(ulist, 8)
				mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, ulist)
				local function tbox(ph, x, w, y)
					local b = mk("TextBox", { Position = UDim2.new(x, 0, 0, y), Size = UDim2.new(w, -4, 0, 28), BackgroundColor3 = SURF, Text = "", PlaceholderText = ph, PlaceholderColor3 = DIM, Font = FONTB, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false, BorderSizePixel = 0 }, body)
					corner(b, 8)
					return b
				end
				local durBox = tbox("Duration in sec (empty = permanent)", 0, 0.5, 108)
				local pwBox = tbox("Power fling (300)", 0.5, 0.5, 108)
				local chips = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 142), Size = UDim2.new(1, 0, 1, -162), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, body)
				mk("UIGridLayout", { CellSize = UDim2.new(0.3333, -4, 0, 28), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, chips)
				local stat = lab(body, "", 10, FONT, DIM, UDim2.new(0, 0, 1, -18), UDim2.new(1, 0, 0, 16))
				local function renderUsers()
					for _, c in ipairs(ulist:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
					local n = 0
					for i, it in ipairs(cache) do
						local uid = tonumber(it.uid)
						if uid and uid ~= player.UserId and not CONFIG.CREATORS[uid] then
							n += 1
							local on = sel and tostring(sel.uid) == tostring(it.uid)
							local b = mk("TextButton", { Size = UDim2.new(1, -6, 0, 24), BackgroundColor3 = on and TEAL or SURF2, Text = tostring(it.d) .. "  (@" .. tostring(it.n) .. ")", Font = FONTB, TextSize = 11, TextColor3 = on and INK or TXT, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = false, LayoutOrder = i }, ulist)
							corner(b, 6)
							mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, b)
							b.MouseButton1Click:Connect(function()
								click()
								sel = { uid = it.uid, name = it.d }
								selL.Text = "Target: " .. tostring(it.d)
								renderUsers()
							end)
						end
					end
					if n == 0 then lab(ulist, "No other script users online yet.", 10, FONT, DIM, UDim2.fromOffset(6, 4), UDim2.new(1, -12, 0, 16)) end
				end
				-- toggle buttons: Freeze <-> Unfreeze, Jail <-> Unjail, Orbit / Carpet / Control <-> Release (no separate unjail/unfreeze buttons)
				local actT = {}
				local function isOn(k)
					if not sel then return false end
					if k == "orbit" or k == "carpet" or k == "control" then return U.followActive(sel.uid, k) end
					local e = actT[tostring(sel.uid) .. "|" .. k]
					return e ~= nil and e > os.clock()
				end
				local chipBtns, chipDef = {}, {}
				local function refreshChips()
					for k, b in pairs(chipBtns) do
						local on = isOn(k)
						local d = chipDef[k]
						b.Text = on and d.off or d.n
						local warm = on or k == "flingmode"
						b.BackgroundColor3 = on and AMB or SURF2
						b.TextColor3 = on and C3(30, 22, 6) or TXT
					end
					if chipBtns.flingmode then chipBtns.flingmode.Text = "Fling: " .. ((U.flingMode == "void") and "VOID" or "SKY") end
				end
				local function act(k)
					if not (U.canTroll and U.canTroll()) then stat.Text = "No troll permission." return end
					if k == "flingmode" then
						U.flingMode = (U.flingMode == "void") and "sky" or "void"
						state.flingMode = U.flingMode
						saveSoon()
						refreshChips()
						stat.Text = (U.flingMode == "void") and "Fling mode: VOID (victim flung downward)" or "Fling mode: SKY (victim flung upward/random)"
						return
					end
					if not sel then stat.Text = "Pick a target first." return end
					local key = tostring(sel.uid) .. "|" .. k
					local dur = tonumber(durBox.Text)
					if k == "orbit" or k == "carpet" or k == "control" then
						if U.followActive(sel.uid, k) then
							U.followStop()
							stat.Text = "Released."
						else
							local pl = Players:GetPlayerByUserId(tonumber(sel.uid) or 0)
							if not pl then stat.Text = "Target is not in this server." return end
							U.followStart(sel.uid, k, { r = 6, s = 3 })
							stat.Text = (k == "control") and "Control: click a player then drag / click an area to move directly." or (k .. " enabled.")
						end
					elseif k == "freeze" or k == "jail" then
						local on = isOn(k)
						local kind = on and ("un" .. k) or k
						actT[key] = (not on) and ((dur and dur > 0) and (os.clock() + dur) or math.huge) or nil
						task.spawn(function()
							stat.Text = U.troll(sel.uid, kind, { dur = dur }) and ("Sent: " .. kind) or "Failed to send."
						end)
					else
						local extra = { dur = dur, pw = tonumber(pwBox.Text), mode = U.flingMode }
						task.spawn(function()
							stat.Text = U.troll(sel.uid, k, extra) and ("Sent: " .. k .. (k == "fling" and (" (" .. ((U.flingMode == "void") and "void" or "sky") .. ")") or "")) or "Failed to send."
						end)
					end
					refreshChips()
				end
				local CH = {
					{ k = "creator", n = "Creator" }, { k = "online", n = "Online" }, { k = "bring", n = "Bring" },
					{ k = "freeze", n = "Freeze", off = "Unfreeze" }, { k = "jail", n = "Jail", off = "Unjail" },
					{ k = "jumpscare", n = "Jumpscare" }, { k = "fling", n = "Fling" }, { k = "flingmode", n = "Fling: SKY" },
					{ k = "reset", n = "Reset / Kill" }, { k = "orbit", n = "Orbit", off = "Stop Orbit" },
					{ k = "drunk", n = "Drunk" }, { k = "flip", n = "Upside down" }, { k = "quake", n = "Earthquake" }, { k = "spin", n = "Spin" },
					{ k = "blur", n = "Blurry" }, { k = "disco", n = "Disco" }, { k = "hop", n = "Hop" }, { k = "confetti", n = "Confetti" },
					{ k = "carpet", n = "Carpet", off = "Stop Carpet" }, { k = "control", n = "Control", off = "Release Control" },
				}
				for i, c in ipairs(CH) do
					local b = mk("TextButton", { BackgroundColor3 = SURF2, Text = c.n, Font = FONTB, TextSize = 10, TextColor3 = TXT, TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = false, LayoutOrder = i }, chips)
					corner(b, 8)
					chipDef[c.k] = c
					if c.off or c.k == "flingmode" then chipBtns[c.k] = b end
					b.MouseButton1Click:Connect(function() click() act(c.k) end)
				end
				U.flingMode = (state.flingMode == "void") and "void" or "sky"
				refreshChips()
				function U.trollPick(uid, name)
					sel = { uid = uid, name = name }
					selL.Text = "Target: " .. tostring(name)
					renderUsers()
					setTab(4)
					if U.creatorGoto then U.creatorGoto("Troll") end
				end
				task.spawn(function()
					local last = 0
					while alive() and not killed do
						local ok = U.canTroll and U.canTroll() or false
						body.Visible, noAcc.Visible = ok, not ok
						if ok and pg.Visible then pcall(refreshChips) end
						if ok and pg.Visible and pg.Parent and os.clock() - last > 6 then
							last = os.clock()
							local arr = U.presenceList and U.presenceList()
							if arr then cache = arr renderUsers() end
						end
						task.wait(1.5)
					end
				end)
			end
		end
		-- ---------- Animation: Emote (R15 catalog / R6 list) + Animation Pack (idle/walk/run/etc.). Favorites {i:star} are searchable ----------
		-- Built-in R6 ID list: Roblox default emotes (Animate script) + open source community collection
		-- (TANG-software/roblox-id-vault [MIT], skrip "r6 emotes OPEN SOURCE", gist Blackwatch69).
		do
			U.stage()
			local pg = tPages["Animation"]
			if pg then
				__rvT1_4.SoundService = game:GetService("SoundService")
				__rvT1_4.KSP = game:GetService("KeyframeSequenceProvider")
				if type(state.emotes) ~= "table" then state.emotes = {} end
				for _, k in ipairs({ "r15", "r6", "packs" }) do if type(state.emotes[k]) ~= "table" then state.emotes[k] = {} end end
				__rvT1_4.R6LIST = {
					{ "Wave", "128777973" }, { "Point", "128853357" }, { "Laugh", "129423131" }, { "Cheer", "129423030" }, { "Dance", "182435998" }, { "Dance 2", "182436842" }, { "Dance 3", "182436935" },
					{ "Faint", "181526230" }, { "Levitate", "313762630" }, { "Spinner", "188632011" }, { "Float Sit", "179224234" }, { "Scared", "180612465" }, { "Floating Head", "121572214" }, { "Crouch", "182724289" },
					{ "Moving Dance", "429703734" }, { "Spin Dance", "429730430" }, { "Spin Dance 2", "186934910" }, { "Floor Faint", "181525546" }, { "Bow Down", "204292303" }, { "Sword Slam", "204295235" },
					{ "Insane", "33796059" }, { "Mega Insane", "184574340" }, { "Sword Slice", "35978879" }, { "Head Throw", "35154961" }, { "Floor Crawl", "282574440" }, { "Dino Walk", "204328711" },
					{ "Weird Move Back", "215384594" }, { "Moon Dance", "45834924" }, { "Full Punch", "204062532" }, { "Full Swing", "218504594" }, { "Arm Turbine", "259438880" }, { "Barrel Roll", "136801964" },
					{ "Arm Detach", "33169583" }, { "Insane Arms", "27432691" }, { "Sit", "178130996" }, { "Tool Slash", "129967390" }, { "Tool Lunge", "129967478" },
					{ "Azure Slash", "54584713" }, { "Azure Darken", "77329203" }, { "Soul Rise {i:triangle-alert}", "4698259767" }, { "Cyber Slash", "63718551" }, { "Cyber Summon", "268569955" }, { "Cyber Right Slash", "54611484" }, { "Cyber Slash 2", "54432537" },
					{ "Survivor Idle {i:triangle-alert}", "131082534135875" }, { "Survivor Walk {i:triangle-alert}", "108018357044094" }, { "Rescuer Run {i:triangle-alert}", "136252471123500" }, { "Kneel {i:triangle-alert}", "74530436512522" }, { "Crouch Walk {i:triangle-alert}", "94721495253171" },
					{ "Fast Attack {i:triangle-alert}", "123569615350667" }, { "Pukulan Meleset {i:triangle-alert}", "119850211147676" }, { "Start Pukulan {i:triangle-alert}", "74858281441140" }, { "Dipukul {i:triangle-alert}", "80582403450485" },
					{ "Jumpstyle", "75631958792776" }, { "Hakari", "78960964491931" }, { "Konton", "82209980008479" }, { "Gangnam", "103846887522259" }, { "California Girls", "92864241258894" }, { "Clapping", "118626077235621" },
				}
				local function hum()
					local c = player.Character
					return c and c:FindFirstChildOfClass("Humanoid")
				end
				local function rigNow()
					local h = hum()
					return (h and h.RigType == Enum.HumanoidRigType.R6) and "r6" or "r15"
				end
				local mode, sub = rigNow(), "emote"
				local cur, curSnd, curAnim
				local stopOnMove, loopOn = true, true
				local STAR, STAR0 = "{i:star}", "{i:star-off}"
				local GOLD = C3(255, 200, 60)
				local lastErr = ""
				function __rvT1_4.decodeBody(body)
					if type(body) ~= "string" then return nil end
					local i = body:find("[%[{]")
					if not i then return nil end
					local ok2, d = pcall(function() return HttpService:JSONDecode(body:sub(i)) end)
					return ok2 and type(d) == "table" and d or nil
				end
				function __rvT1_4.jget1(url)
					local rq = httpReq()
					local tries = {
						{ ["User-Agent"] = "Mozilla/5.0", ["Accept"] = "application/json" },
						false,
					}
					if rq then
						for _, hd in ipairs(tries) do
							for att = 1, 2 do
								local ok, res = pcall(rq, { Url = url, Method = "GET", Headers = hd or nil })
								if ok and type(res) == "table" then
									local code = tonumber(res.StatusCode or res.status_code or res.Status)
									if type(res.Body) == "string" and (not code or (code >= 200 and code < 300)) then
										local d = __rvT1_4.decodeBody(res.Body)
										if d then return d end
										lastErr = "JSON"
									else
										lastErr = "HTTP " .. tostring(code)
										if code == 429 then task.wait(1.5) else break end
									end
								else lastErr = "request: " .. tostring(res):sub(1, 40) break end
							end
						end
					end
					local ok, b = pcall(function() return __rvT1_1.get(url) end)
					if ok then
						local d = __rvT1_4.decodeBody(b)
						if d then return d end
						lastErr = "HttpGet JSON"
					elseif not rq then lastErr = "HttpGet: " .. tostring(b):sub(1, 40) end
					return nil
				end
				local function jget(url)
					local d = __rvT1_4.jget1(url)
					if d then return d end
					-- backup: roproxy mirror (PC / executors that block the roblox.com domain)
					for _, host in ipairs({ "catalog.roproxy.com", "catalog.rprxy.xyz" }) do
						local alt = url:gsub("^https://catalog%.roblox%.com", "https://" .. host)
						if alt ~= url then
							local d2 = __rvT1_4.jget1(alt)
							if d2 then return d2 end
						end
					end
				end
				-- ===== kerangka: 2 sub-tab =====
				local pills = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 }, pg)
				__rvT1_4.stL = lab(pg, "", 10, FONT, DIM, UDim2.fromOffset(0, 28), UDim2.new(1, 0, 0, 16))
				-- quick bar (always shown, doesn't scroll): currently in use + STOP + restore default
				local qbar = mk("Frame", { Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF, BorderSizePixel = 0 }, pg)
				corner(qbar, 9)
				__rvT1_4.qnow = lab(qbar, "No animation in use yet", 10, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -170, 1, 0))
				__rvT1_4.qnow.TextTruncate = Enum.TextTruncate.AtEnd
				local function setNow(t) __rvT1_4.qnow.Text = t end
				local qStop = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -80, 0.5, 0), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = "STOP", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, qbar)
				corner(qStop, 7)
				__rvT1_4.qRst = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(72, 22), BackgroundColor3 = SURF2, Text = "DEFAULT", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, qbar)
				corner(__rvT1_4.qRst, 7)
				__rvT1_4.stL.TextTruncate = Enum.TextTruncate.AtEnd
				local function say(t) __rvT1_4.stL.Text = t end
				local function newPage()
					local s = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 78), Size = UDim2.new(1, 0, 1, -78), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
					mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, s)
					return s
				end
				local sfE, sfP, sfD, sfS = newPage(), newPage(), newPage(), newPage()
				local function counter(sf)
					local o = 0
					return function() o += 1 return o end
				end
				local function mkRow(sf, nx, h)
					return mk("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = nx() }, sf)
				end
				local function btn(parent, x0, x1, text, isAcc)
					local b = mk("TextButton", { Position = UDim2.new(x0, 0, 0, 0), Size = UDim2.new(x1 - x0, -4, 1, 0), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, parent)
					corner(b, 8)
					if isAcc then acc(b) b.TextColor3 = INK end
					return b
				end
				local function tbox(parent, x0, x1, ph, txt)
					local b = mk("TextBox", { Position = UDim2.new(x0, 0, 0, 0), Size = UDim2.new(x1 - x0, -4, 1, 0), BackgroundColor3 = SURF, Text = txt or "", PlaceholderText = ph, PlaceholderColor3 = DIM, Font = FONTB, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false }, parent)
					corner(b, 8)
					return b
				end
				local function head(sf, nx, text)
					local l = lab(sf, text, 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16))
					l.LayoutOrder = nx()
					return l
				end
				local subB = {}
				local function styleSub()
					for k, b in pairs(subB) do
						b.BackgroundColor3 = (k == sub) and TXT or SURF2
						b.TextColor3 = (k == sub) and INK or TXT
					end
					sfE.Visible = (sub == "emote")
					sfP.Visible = (sub == "pack")
					sfD.Visible = (sub == "det")
					sfS.Visible = (sub == "sync")
				end
				restyle[#restyle + 1] = styleSub
				for i, d in ipairs({ { "emote", "Emote" }, { "pack", "Pack" }, { "sync", "Sync" }, { "det", "Detector" } }) do
					local b = btn(pills, (i - 1) / 4, i / 4, d[2])
					subB[d[1]] = b
					b.MouseButton1Click:Connect(function() click() sub = d[1] styleSub() end)
				end

				-- ===== favorites: save / delete / search =====
				local function favIdx(list, id)
					for i, e in ipairs(list) do if tostring(e.id) == tostring(id) then return i end end
				end
				local function favToggle(list, entry)
					local i = favIdx(list, entry.id)
					if i then table.remove(list, i) else table.insert(list, entry) end
					saveSoon()
					return i == nil
				end
				-- list of rows (name, #id, button, star) that can be filtered
				local function listView(sf, nx, getItems, rowBtn, onStar, isFav)
					local box = mk("TextBox", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search name / ID...", PlaceholderColor3 = DIM, Font = FONTB, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false, LayoutOrder = nx() }, sf)
					corner(box, 8)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
					local holder = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nx() }, sf)
					mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
					local function render()
						for _, c in ipairs(holder:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
						local q = box.Text:lower()
						local n = 0
						local made = 0
						for _, e in ipairs(getItems()) do
							if q == "" or tostring(e.name):lower():find(q, 1, true) or tostring(e.id):find(q, 1, true) then
								n += 1
								if n > 60 then break end
								made += 1
								if made % 12 == 0 then task.wait() if not holder.Parent then return end end
								local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, LayoutOrder = n }, holder)
								corner(r, 8)
								local nm = lab(r, tostring(e.name), 11, FONTB, TXT, UDim2.fromOffset(8, 2), UDim2.new(1, -112, 0, 14))
								nm.TextTruncate = Enum.TextTruncate.AtEnd
								local ids = lab(r, "#" .. tostring(e.id), 9, FONT, DIM, UDim2.fromOffset(8, 16), UDim2.new(1, -112, 0, 12))
								local pb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -34, 0.5, 0), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = rowBtn, Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, r)
								corner(pb, 8)
								local fav = isFav(e)
								local sb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(26, 22), BackgroundTransparency = 1, Text = fav and STAR or STAR0, Font = FONTK, TextSize = 17, TextColor3 = fav and GOLD or DIM, AutoButtonColor = false }, r)
								pb.MouseButton1Click:Connect(function() click() task.spawn(function() e.__play(e) end) end)
								sb.MouseButton1Click:Connect(function()
									click() onStar(e)
									if isFav == nil or e.__favList then render() else
										local f2 = isFav(e)
										sb.Text = f2 and STAR or STAR0
										sb.TextColor3 = f2 and GOLD or DIM
									end
								end)
							end
						end
						if n == 0 then lab(holder, "(empty)", 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 18)) end
					end
					local gen = 0
					box:GetPropertyChangedSignal("Text"):Connect(function()
						gen += 1
						local g = gen
						task.delay(0.3, function() if g == gen then render() end end)
					end)
					return render
				end
				-- ===== catalog market (emote Subcategory 39, animation pack 38): search name + creator, {i:star} favorites =====
				-- built-in list (backup if the online catalog fails to load, e.g. on PC): bundleId|name|idle,walk,run,jump,fall,climb,swim
				__rvT1_4.STATIC_PACKS = [[
2623795|adidas Community|126354114956642,106810508343012,124765145869332,115715495289805,93993406355955,123695349157584,106537993816942
356|Rthro|2510235063,2510242378,2510238627,2510236649,2510233257,2510230574,2510240941
57393899235237|Angel Float|138791542100078,98178584535094,120880326870608,140709061221147,98791635084597,132683235998205,133193009842625
115540548213210|Jolly|121468276202179,83096586914276,71971990553119,86777047181866,83063007119941,73563861115457,71637541197973
63|Wizard|754637456,754636298,754635032,754637084,754636589,754639239,754638471
122746952391276|Cute Kawaii|87378581612013,134893286312907,114496981964667,78753669029804,78668034869322,114544880037945,77472834006636
151819968930057|Victoria Model|103718214826066,116254697237169,123079125703048,91133124065771,74672131231886,72034200995655,121980654863805
80|Zombie|619535834,619537468,619536621,619536283,619535616,619535091,619537096
69389044614368|R6 Modern|102756216550758,113225182914210,140387434393875,112796623197053,97882063072926,101572845244149,93587938155801
30057108863841|Ninja Pack|76313576842804,111142612694357,103016147312701,103614270376699,72701781400782,76384439515135,99359550134879
43|Toy|973771666,973767371,973766674,973770652,973768058,973773170,973772659
667|Old School|5319922112,5319909330,5319900634,5319917561,5319914476,5319931619,5319927054
56|Cartoony|837011741,837010234,837009922,837011171,837010685,837013990,837012509
101626628473103|Survivor|117955497432173,84228988694177,74391569199700,77213702560699,117303527707873,90727684391435,125001214042734
1189398|Popular Villain|101839542383818,133304526526319,136276875045281,130373407996664,83937116921114,135810009801094,128475661806875
427999|adidas Sports|18538150608,18538146480,18538133604,18538153691,18538164337,18538170170,18538158932
48|Elder|892268340,892267099,892265784,892267917,892267521,892269341,892268710
252956282943885|Leon S Kennedy|72647906969737,90119062949205,112017391840714,137096577747058,103128141950974,109170917854915,104776241739815
75|Ninja (Classic)|658832408,658831143,658830056,658832070,658831500,658833139,658832807
39|Bubbly|1018553897,1018549681,1018548665,1018553240,1018552770,1018554668,1018554245
4164795|Amazon Unboxed|82219139681769,128339543796138,114998633936467,110418911914024,125108870423182,117011755848398,137392271797713
1601900|Glam Catwalk e.l.f.|101279640971758,103190462987721,75036746190467,138641066989023,72706690305027,104741822987331,112231179705221
262038429509024|Arthur Morgan Cowboy|94258855046293,75232469983824,133746243266080,104667696564052,132478517568361,114487645136693,105668108218778
133504485751706|Vampire (New)|106667050596146,134374742162409,91706242971995,139741675687028,85703450673912,84472791069771,73237659553020
199987906344255|Beerus God Aura DBZ|90881708681876,102294299908527,95816764013039,98979030912270,97549966706133,101744043062582,74492045476918
117734412711622|Survivor R6|79575948465396,127283838990258,132471521372294,137934973717401,107615688046955,111862482779638,138445851536606
230489958657639|Glitch Monster|76120074208104,81306389151349,107571969396360,131345119232682,86364944842625,112558163511936,85210479403447
83|Stylish|619511648,619512767,619512153,619511974,619511417,619509955,619512450
82|Robot|619521748,619522849,619522386,619522088,619521521,619521311,619522642
331856|Bold e.l.f.|16744209868,16744219182,16744214662,16744212581,16744207822,16744204409,16744217055
81|Superhero|619528125,619529601,619528716,619528412,619527817,619527470,619529095
79|Levitation|619542203,619544080,619543231,619542888,619541867,619541458,619543721
32|Werewolf|1113752682,1113751657,1113750642,1113752285,1113751889,1113754738,1113752975
34|Astronaut|1090133099,1090131576,1090130630,1090132507,1090132063,1090134016,1090133583
68|Knight|734327140,734326330,734325948,734326930,734326679,734329002,734327363
55|Pirate|837024662,837023892,837023444,837024350,837024147,837025325,837025054
5134295|Billie Eilish|82009039247070,74056522836252,107895705891639,114806832298003,132771121298158,95937554524959,78340083978503
4974195|KATSEYE|125286451593779,105967194765350,140179859838109,121868657321572,84737112249504,130399277423748,87465102258861
171430088634553|R6 Modern 2|104406060298008,124988819613327,99901926147031,116343198036897,129580654694779,110907985002120,99928806802401
102048798144595|Cool Emo Aura|127580418054168,91102198537347,77210591876650,123882301747791,95117093930538,131813760681065,95685828345272
107449487713343|R6 Angel Wings|79466032234245,138299319826930,122722513478504,123793358507075,75098379256118,96350191100381,100038070580099
4725295|Light Movement|72213510878866,124733969277188,91745899537026,126137138096765,76868289213402,122281742555667,78813763153341
4294795|adidas Aura|73137983344853,75183215343859,123973978164540,129527230938281,99457463463495,140398319728398,119007025452432
4899847411546|Endless Floating Aura|75638427965557,131290152729043,77610456891399,74451563346167,74203422263286,116293937663140,110044773049875
254632800573246|Flying Aura|73989458214808,92930058986667,101026325251832,91252889953188,132303258335826,108889451290135,74308699327957
]]
				__rvT1_4.STATIC_EMOTES = [[
3360689775|Salute
3360692915|Tilt
5915779043|Applaud
3576968026|Stray
3360686498|Stadium
3576686446|Hello
4646306583|Curtsy
4849499887|Happy
3823158750|Godlike
4689362868|Sleep
3576717965|Shy
5917570207|Floss Dance
5104377791|Hero Landing
7466046574|Quiet Wave
5230661597|Bored
5915776835|High Wave
4272484885|Baby Dance
3994127840|Celebrate
4849502101|Sad
4102315500|Haha
3762654854|Greatest
3716636630|Monkey
4049646104|Line Dance
4940592718|Confused
15679955281|Festive Dance
3762641826|Side to Side
5230615437|Bacon
4272351660|Fast Hands
5938365243|Dolphin Dance
15506503658|Victory Dance
4940602656|Jumping Wave
5915773992|Break Dance
3934986896|Dizzy
3716633898|Spin
4940597758|Shrink
5938394742|Old Town Road
7202898984|Show Dem Wrists
14353423348|Baby Queen Bouncy Twirl
14353425085|Baby Queen Strut
12507097350|Lotus Pose
76361248833307|Godly Aura Fly Pose
101573394483995|Easy Aura Pose
132384701706046|MM2 Fake Death
104131847054135|Jamal Brazil Groove
10214418283|V Pose
16553249658|Piano Hands
106708015414624|Endless Floating Aura
139021427684680|KATSEYE Touch
15698511500|Cuco Float
98603994713783|Mouse Dance
93511411593120|/e fly
104142334418357|Gangnam Style
105381637724646|Pumpkin King
79017619155911|Wall Stage Glitch
111378664166805|Moon Walk
15554010118|Head Bop
88425531063616|Stylish Float
120642514156293|Secret Handshake Dance
74716792202343|Hornet Spider Dance
80963950541052|Hip Sway
115203580644128|Armstrong Punch Loop
95325218641213|Psycho Teddy
130371895389423|Invisible
107282826166809|Basketball Head
125328720114284|Nerve Dance
113702736944973|Yuji Jump Edit
78224683906191|Cute Kick
97164262994588|Floating in Love
82727664018494|Lush Life
16572756230|HIPMOTION
127764273000599|Fall Kick
108635834286627|Spiderman Hang
136648387080677|DARE Gorillaz
137234266130963|PYT
111426928948833|Float Above Clouds
120904242187887|Anime Goofy Flap Fly
17746270218|Strong Dance
139058906415119|Floating
75911227509248|Ghost Float
129149402922241|Grill
94292601332790|Make Me Invisible
94064805002669|Kawaii Cast
79127989560307|Moon Walking
]]
				function __rvT1_4.staticList(kind, q)
					q = (q or ""):lower()
					local out = {}
					local function pass(nm) return q == "" or nm:lower():find(q, 1, true) ~= nil end
					for pass2 = 1, 2 do
						if kind == 38 then
							for line in __rvT1_4.STATIC_PACKS:gmatch("[^\n]+") do
								local id, nm, ids = line:match("^(%d+)|([^|]+)|(.+)$")
								if id and (pass2 == 2 or pass(nm)) then
									local bl, k = {}, 0
									for sid in ids:gmatch("%d+") do
										k += 1
										bl[#bl + 1] = { id = tonumber(sid), assetType = ({ "IdleAnimation", "WalkAnimation", "RunAnimation", "JumpAnimation", "FallAnimation", "ClimbAnimation", "SwimAnimation" })[k], name = nm }
									end
									out[#out + 1] = { id = tonumber(id), name = nm, creatorName = "Roblox", bundledItems = bl }
								end
							end
						else
							for line in __rvT1_4.STATIC_EMOTES:gmatch("[^\n]+") do
								local id, nm = line:match("^(%d+)|(.+)$")
								if id and (pass2 == 2 or pass(nm)) then out[#out + 1] = { id = tonumber(id), name = nm, creatorName = "Roblox" } end
							end
						end
						if #out > 0 then break end
					end
					return out
				end
				function __rvT1_4.market(sf, nx, cfg)
					local sr = mkRow(sf, nx, 28)
					local kwBox = tbox(sr, 0, 0.4, cfg.ph, "")
					local crBox = tbox(sr, 0.4, 0.75, "Creator (name)", "")
					local goB = btn(sr, 0.75, 1, "SEARCH", true)
					local sr2 = mkRow(sf, nx, 24)
					local sortB = btn(sr2, 0, 0.5, "Urut: Relevan")
					local grid = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nx() }, sf)
					mk("UIGridLayout", { CellSize = UDim2.new(0.3333, -4, 0, 128), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
					local moreB = mk("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF2, Text = "Load more", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = nx(), Visible = false }, sf)
					corner(moreB, 8)
					local sortT, sortI = { 0, 1, 3 }, 1
					local sortN = { "Relevan", "Terfavorit", "Latest" }
					local cursor, busy, shown = nil, false, 0
					local curPages, aesBroken, staticMode = nil, false, false
					local AESvc
					pcall(function() AESvc = game:GetService("AvatarEditorService") end)
					local SORTENUM = { "Relevance", "MostFavorited", "RecentlyCreated" }
					-- main method (same as the catalog in Studio): AvatarEditorService:SearchCatalog, works on the client without HTTP/executor request
					local function aesFetch(reset)
						if not AESvc or aesBroken then return nil end
						local items
						local ok = pcall(function()
							local pages
							if not reset and curPages then
								pages = curPages
								pages:AdvanceToNextPageAsync()
							else
								local p = CatalogSearchParams.new()
								p.SearchKeyword = cfg.kw and cfg.kw(kwBox.Text) or kwBox.Text
								if cfg.subcat == 39 then p.AssetTypes = { Enum.AvatarAssetType.EmoteAnimation }
								else p.BundleTypes = { Enum.BundleType.Animations } end
								pcall(function() p.SortType = Enum.CatalogSortType[SORTENUM[sortI]] end)
								pcall(function() p.IncludeOffSale = false end)
								pages = AESvc:SearchCatalog(p)
							end
							curPages = pages
							items = {}
							local cn = crBox.Text:gsub("^%s+", ""):gsub("%s+$", ""):lower()
							for _, it in ipairs(pages:GetCurrentPage()) do
								if cn == "" or tostring(it.CreatorName or ""):lower():find(cn, 1, true) then
									local bl = {}
									for _, b in ipairs(it.BundledItems or {}) do
										if b.Type == "Asset" or b.Type == nil then bl[#bl + 1] = { id = b.Id, assetType = b.AssetType, name = b.Name } end
									end
									items[#items + 1] = { id = it.Id, name = it.Name, creatorName = it.CreatorName, bundledItems = bl }
								end
							end
						end)
						if not ok then return nil end
						return items, (curPages and curPages.IsFinished) and true or false
					end
					local function addCard(it)
						shown += 1
						local cd = mk("Frame", { BackgroundColor3 = SURF, LayoutOrder = shown }, grid)
						corner(cd, 10)
						local th = mk("ImageLabel", { Size = UDim2.new(1, 0, 0, 74), BackgroundColor3 = SURF2, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit, Image = "rbxthumb://type=" .. cfg.thumb .. "&id=" .. tostring(it.id) .. "&w=150&h=150" }, cd)
						corner(th, 10)
						local nl = lab(cd, tostring(it.name), 10, FONTB, TXT, UDim2.fromOffset(4, 76), UDim2.new(1, -8, 0, 26))
						nl.TextWrapped = true nl.TextTruncate = Enum.TextTruncate.AtEnd nl.TextYAlignment = Enum.TextYAlignment.Top
						local cl = lab(cd, "by " .. tostring(it.creatorName or "?"), 9, FONT, DIM, UDim2.fromOffset(4, 106), UDim2.new(1, -8, 0, 16))
						cl.TextTruncate = Enum.TextTruncate.AtEnd
						local hit = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, cd)
						local fav = favIdx(cfg.fav(), it.id) ~= nil
						local star = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Text = fav and STAR or STAR0, Font = FONTK, TextSize = 17, TextColor3 = fav and GOLD or WHITE, AutoButtonColor = false, ZIndex = 7 }, cd)
						corner(star, 13)
						hit.MouseButton1Click:Connect(function() click() task.spawn(cfg.onPick, it) end)
						star.MouseButton1Click:Connect(function()
							click()
							local on = favToggle(cfg.fav(), cfg.mkFav(it))
							star.Text = on and STAR or STAR0
							star.TextColor3 = on and GOLD or WHITE
							if cfg.refresh then cfg.refresh() end
							say(on and ("Favorites: " .. tostring(it.name)) or ("Removed from favorites: " .. tostring(it.name)))
						end)
					end
					local function load(reset)
						if busy then return end
						busy = true
						if reset then
							staticMode = false
							cursor, shown, curPages = nil, 0, nil
							for _, c in ipairs(grid:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
						end
						moreB.Text = "Loading..."
						moreB.Visible = true
						task.spawn(function()
							local aItems, aFin = aesFetch(reset)
							if aItems then
								busy = false
								if not grid.Parent then return end
								local cn3 = 0
								for _, it in ipairs(aItems) do
									addCard(it)
									cn3 += 1
									if cn3 % 3 == 0 then task.wait() if not grid.Parent then return end end
								end
								cursor = (not aFin) and "aes" or nil
								if shown == 0 and not aFin then
									-- page empty because of the creator filter: continue to the next page
									moreB.Text = "Load more" moreB.Visible = true
								elseif shown == 0 then moreB.Text = "No results" moreB.Visible = true
								elseif not aFin then moreB.Text = "Load more" moreB.Visible = true
								else moreB.Visible = false end
								return
							end
							if cursor == "aes" then cursor = nil end
							local url = "https://catalog.roblox.com/v1/search/items/details?Category=12&Subcategory=" .. cfg.subcat .. "&Limit=30&SortType=" .. sortT[sortI] .. "&Keyword=" .. HttpService:UrlEncode(cfg.kw and cfg.kw(kwBox.Text) or kwBox.Text)
							local cn = crBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
							if cn ~= "" then url = url .. "&CreatorName=" .. HttpService:UrlEncode(cn) end
							if cursor then url = url .. "&Cursor=" .. HttpService:UrlEncode(cursor) end
							local d = jget(url)
							busy = false
							if not grid.Parent then return end
							if not d or type(d.data) ~= "table" then
								local st = __rvT1_4.staticList(cfg.subcat, cfg.kw and cfg.kw(kwBox.Text) or kwBox.Text)
								if #st > 0 then
									staticMode = true
									for i, it in ipairs(st) do
										addCard(it)
										if i % 3 == 0 then task.wait() if not grid.Parent then return end end
									end
									moreB.Text = "Default list (" .. #st .. ") - online failed: " .. tostring(lastErr) .. ". Tap to retry"
									moreB.Visible = true
									return
								end
								moreB.Text = "Failed to load (" .. tostring(lastErr) .. "). Tap to retry"
								return
							end
							local cn2 = 0
							for _, it in ipairs(d.data) do
								if it.id then
									addCard(it)
									cn2 += 1
									if cn2 % 3 == 0 then task.wait() if not grid.Parent then return end end
								end
							end
							cursor = d.nextPageCursor
							if shown == 0 then moreB.Text = "No results" moreB.Visible = true
							elseif cursor then moreB.Text = "Load more" moreB.Visible = true
							else moreB.Visible = false end
						end)
					end
					goB.MouseButton1Click:Connect(function() click() load(true) end)
					kwBox.FocusLost:Connect(function(e) if e then load(true) end end)
					crBox.FocusLost:Connect(function(e) if e then load(true) end end)
					moreB.MouseButton1Click:Connect(function() click() load(staticMode or (shown == 0 and not cursor and not curPages)) end)
					sortB.MouseButton1Click:Connect(function() click() sortI = sortI % #sortT + 1 sortB.Text = "Urut: " .. sortN[sortI] load(true) end)
					return function() if shown == 0 and not busy then load(true) end end, grid, sr, sr2, moreB, function() load(true) end
				end

				-- ===================== SUB-TAB EMOTE =====================
				local nE = counter(sfE)
				__rvT1_4.rModes = mkRow(sfE, nE, 28)
				__rvT1_4.b15 = btn(__rvT1_4.rModes, 0, 0.5, "R15")
				__rvT1_4.b6 = btn(__rvT1_4.rModes, 0.5, 1, "R6")
				__rvT1_4.rId = mkRow(sfE, nE, 28)
				local nmBox = tbox(__rvT1_4.rId, 0, 0.5, "Name", "")
				local idBox = tbox(__rvT1_4.rId, 0.5, 1, "ID (number)", "")
				__rvT1_4.rSong = mkRow(sfE, nE, 28)
				local songBox = tbox(__rvT1_4.rSong, 0, 0.5, "Song ID (optional)", "")
				local spdBox = tbox(__rvT1_4.rSong, 0.5, 1, "Speed (1)", "1")
				local rAct = mkRow(sfE, nE, 30)
				__rvT1_4.playB = btn(rAct, 0, 0.34, "PLAY", true)
				__rvT1_4.saveB = btn(rAct, 0.34, 0.67, STAR .. " FAVORITES")
				local stopB = btn(rAct, 0.67, 1, "STOP")
				local rOpt = mkRow(sfE, nE, 26)
				local loopB = btn(rOpt, 0, 0.5, "Loop: ON")
				local mvB = btn(rOpt, 0.5, 1, "Stop while moving: ON")
				head(sfE,nE,"FE EMOTE TOOL (external script, loaded when pressed)")
				local rExt=mkRow(sfE,nE,30)
				__rvT1_4.extA=btn(rExt,0,0.5,"Survivor Emote")
				__rvT1_4.extB=btn(rExt,0.5,1,"Tenna Emote")
				local function runExt(b,name,url)
				b.MouseButton1Click:Connect(function()
				click()
				say("Loading " .. name .. "...")
				task.spawn(function()
				local ok,err=pcall(function()loadstring(__rvT1_1.get(url))()end)
				say(ok and(name .. " dijalankan.")or(name .. " failed: " .. tostring(err):sub(1,60)))
				end)
				end)
				end
				runExt(__rvT1_4.extA,"Survivor Emote Tool","https://scriptblox.com/raw/Universal-Script-FE-R6-Best-Survivor-Emote-Tool-233267")
				runExt(__rvT1_4.extB,"Tenna Emote Tool","https://scriptblox.com/raw/Universal-Script-FE-R6-Tenna-Emote-Tool-231336")
				local rNora=mkRow(sfE,nE,30)
				__rvT1_4.extC=btn(rNora,0,1,"R6 Reanim panel")
				runExt(__rvT1_4.extC,"R6 Reanim","https://raw.githubusercontent.com/renersa/ad/main/rv_reanim.lua")
				local rNora2=mkRow(sfE,nE,30)
				__rvT1_4.extD=btn(rNora2,0,1,"Nora anim packs (original script)")
				runExt(__rvT1_4.extD,"Nora","https://zynixscripts.net/raw/nora-reanimate-gui")
				head(sfE,nE,"UNIVERSAL EMOTES (R15, UGC catalog)")
				local rUni=mkRow(sfE,nE,30)
				__rvT1_4.uniA=btn(rUni,0,0.34,"TV Time")
				__rvT1_4.uniB=btn(rUni,0.34,0.67,"Best Survivor")
				__rvT1_4.uniC=btn(rUni,0.67,1,"Survivor Headlock")
				for b, id in pairs({ [__rvT1_4.uniA] = "75017857395637", [__rvT1_4.uniB] = "109184019853421", [__rvT1_4.uniC] = "125806729465706" }) do
					b.MouseButton1Click:Connect(function() click() if __rvT1_4.uniPlay then task.spawn(__rvT1_4.uniPlay, id, nil, true) end end)
				end
				local rUni2=mkRow(sfE,nE,30)
				__rvT1_4.uniD=btn(rUni2,0,1,"All UGC emotes, 10K+ (external script)")
				runExt(__rvT1_4.uniD,"UGC emotes","https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua")
				__rvT1_4.secDef = { head(sfE, nE, "ROBLOX DEFAULT EMOTES") }
				local defF = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nE() }, sfE)
				mk("UIGridLayout", { CellSize = UDim2.new(0.25, -4, 0, 26), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, defF)
				-- R6 emotes/animations from the Energize script (IDs + speeds as in the original)
				local playIdFwd
				local playOpt
				-- { name, id, fade, weight, speed, loop }  (taken from the open source Energize script)
				__rvT1_4.ENERGIZE = { r6 = {
					{ "HeadThrow", 35154961, .1, 1, 1, true }, { "FloatingHead", 121572214, .1, 1, 1, false }, { "Crouch", 182724289, .1, 1, 1, false },
					{ "FloorCrawl", 282574440, .1, 1, 1, false }, { "DinoWalk", 204328711, .1, 1, 1, false }, { "JumpingJacks", 429681631, .1, 1, 1, false },
					{ "LoopHead", 35154961, .5, 1, 1e6, true }, { "HeroJump", 184574340, .1, 1, 1, true }, { "Faint", 181526230, .1, 1, 1, false },
					{ "FloorFaint", 181525546, .1, 1, 2, true }, { "SuperFaint", 181525546, .1, .5, 40, true }, { "Levitate", 313762630, .1, 1, 1, false },
					{ "Dab", 183412246, .1, 1, 1, true }, { "Spinner", 188632011, .1, 1, 2, true }, { "FloatSit", 179224234, .1, 1, 1, false },
					{ "MovingDance", 429703734, .1, 1, 1, true }, { "WeirdMove", 215384594, .1, 1, 1, false }, { "CloneIllusion", 215384594, .5, 1, 1e7, false },
					{ "GlitchLevitate", 313762630, .5, 1, 1e7, false }, { "SpinDance", 429730430, .1, 1, 1, true }, { "MoonDance", 45834924, .1, 1, 1, true },
					{ "FullPunch", 204062532, .1, 1, 1, true }, { "SpinDance2", 186934910, .1, 1, 1, true }, { "BowDown", 204292303, .1, 1, 3, true },
					{ "SwordSlam", 204295235, .1, 1, 1, true }, { "LoopSlam", 204295235, .1, 1, 1e4, true }, { "MegaInsane", 184574340, .1, .5, 40, true },
					{ "SuperPunch", 126753849, .1, 1, 3, true }, { "FullSwing", 218504594, .1, 1, 1, true }, { "ArmTurbine", 259438880, .1, 1, 1e3, false },
					{ "BarrelRoll", 136801964, .1, 1, 1, true }, { "Scared", 180612465, .1, 1, 1, true }, { "Insane", 33796059, .1, 1, 1e8, false },
					{ "ArmDetach", 33169583, .1, 1, 1e6, true }, { "SwordSlice", 35978879, .1, 1, 1, false }, { "InsaneArms", 27432691, .1, 1, 1e4, true },
				}, r15 = {
					{ "CrazySlash", 674871189, .1, 1, 1, true }, { "Open", 582855105, .1, 1, 1, true }, { "R15Spinner", 754658275, .1, 1, 1, true },
					{ "ArmsOut", 582384156, .1, 1, 1, true }, { "FloatSlash", 717879555, .1, 1, 1, true }, { "WeirdZombie", 708553116, .1, 1, 1, true },
					{ "DownSlash", 746398327, .1, 1, 1, true }, { "Pull", 675025795, .1, 1, 1, true }, { "CircleArm", 698251653, .1, 1, 1, true },
					{ "Bend", 696096087, .1, 1, 1, true }, { "RotateSlash", 675025570, .1, 1, 1, true }, { "FlingArms", 754656200, .1, 1, 10, true },
				} }
				__rvT1_4.secE = { head(sfE, nE, "ENERGIZE EMOTES (speed & loop as original)") }
				local eF = {}
				local loopBFwd
				for rg, lst in pairs(__rvT1_4.ENERGIZE) do
					local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nE(), Visible = false }, sfE)
					mk("UIGridLayout", { CellSize = UDim2.new(0.3333, -4, 0, 28), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, f)
					eF[rg] = f
					for i, e in ipairs(lst) do
						local b = mk("TextButton", { LayoutOrder = i, BackgroundColor3 = SURF2, Text = e[1], Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, f)
						corner(b, 8)
						b.MouseButton1Click:Connect(function()
							click()
							nmBox.Text, idBox.Text, spdBox.Text = e[1], tostring(e[2]), string.format("%g", math.min(e[5], 100))
							loopOn = e[6]
							if loopBFwd then loopBFwd.Text = loopOn and "Loop: ON" or "Loop: OFF" end
							playOpt = { fade = e[3], weight = e[4] }
							task.spawn(playIdFwd, tostring(e[2]))
						end)
					end
				end
				__rvT1_4.secR6 = { head(sfE, nE, "R6 EMOTE LIST (search / star = favorite)") }
				__rvT1_4.secMkt = { head(sfE, nE, "MARKET EMOTE R15 KATALOG ROBLOX") }
				local mktLoad, mktGrid, mktSr, mktSr2, mktMore
				local favHead = head(sfE, nE, "FAVORITES")

				local function stopEmote()
					if cur then pcall(function() cur:Stop(0.15) end) cur = nil end
					if curAnim then pcall(function() curAnim:Destroy() end) curAnim = nil end
					if curSnd then pcall(function() curSnd:Destroy() end) curSnd = nil end
				end
				local animCache = {}
				local function getAnim(id)
					if animCache[id] then return animCache[id]:Clone() end
					task.wait()
					local anim
					pcall(function()
						local ok1, objs = pcall(game.GetObjects, game, "rbxassetid://" .. id)
						if not (ok1 and type(objs) == "table" and #objs > 0) then objs = game:GetObjects("http://www.roblox.com/asset/?id=" .. id) end
						local o = objs and objs[1]
						if o then
							if o:IsA("Animation") then anim = o:Clone()
							elseif o:IsA("KeyframeSequence") then
								anim = Instance.new("Animation")
								anim.AnimationId = __rvT1_4.KSP:RegisterKeyframeSequence(o)
							else
								local a = o:FindFirstChildWhichIsA("Animation", true)
								if a then anim = a:Clone() end
							end
						end
					end)
					if not anim then
						anim = Instance.new("Animation")
						anim.AnimationId = "rbxassetid://" .. id
					end
					animCache[id] = anim:Clone()
					return anim
				end
				local function playSong()
					local sid = tostring(songBox.Text):match("%d+")
					if not sid then return end
					local s = Instance.new("Sound")
					s.SoundId = "rbxassetid://" .. sid
					s.Volume = 1
					s.Looped = loopOn
					s.Parent = __rvT1_4.SoundService
					curSnd = s
					pcall(function() s:Play() end)
				end
				local function playId(id, nameForDefault, viaObjects)
					stopEmote()
					local h = hum()
					if not h then say("Character not found yet.") return end
					if nameForDefault then
						if h.RigType ~= Enum.HumanoidRigType.R15 then say("Default emotes are R15 only. Use the R6 list.") return end
						local ok, res = pcall(function() return h:PlayEmote(nameForDefault) end)
						if ok and res then playSong() say("Emote: " .. nameForDefault) else say("Default emotes failed (game disabled emotes?). Try using an ID.") end
						return
					end
					local sid = tostring(id):match("%d+")
					if not sid then say("Enter an ID (number) first.") return end
					local po = playOpt
					playOpt = nil
					-- speed is limited (original Energize uses 1e6..1e8 -> causes lag / doesn't work)
					local spd = math.clamp(tonumber(spdBox.Text) or 1, 0.01, 100)
					-- cara script "Animation Player": Animation(rbxassetid) -> Humanoid:LoadAnimation -> Looped -> Play -> AdjustSpeed
					local function start(anim)
						local okL, tr = pcall(function() return h:LoadAnimation(anim) end)
						if not (okL and tr) then
							local animator = h:FindFirstChildOfClass("Animator")
							if not animator then animator = Instance.new("Animator") animator.Parent = h end
							okL, tr = pcall(function() return animator:LoadAnimation(anim) end)
						end
						if not (okL and tr) then return nil end
						pcall(function() tr.Priority = Enum.AnimationPriority.Action4 end)
						tr.Looped = loopOn
						cur = tr
						curAnim = anim
						tr:Play(po and po.fade or 0.15, po and po.weight or 1)
						pcall(function() tr:AdjustSpeed(spd) end)
						return tr
					end
					local anim, track
					if viaObjects then
						anim = getAnim(sid)
						track = start(anim)
					else
						anim = Instance.new("Animation")
						anim.AnimationId = "rbxassetid://" .. sid
						track = start(anim)
					end
					if not track then say("Failed to load animation (asset not allowed in this game).") setNow("Failed: " .. sid) return end
					playSong()
					say("Playing " .. sid .. " (" .. rigNow():upper() .. ") x" .. string.format("%g", spd))
					setNow("Emote: " .. ((nmBox.Text ~= "" and nmBox.Text) or sid))
					-- doesn't block the UI: if still empty 0.9 sec later (catalog emote asset), try via GetObjects
					task.delay(0.9, function()
						if cur ~= track or track.Length > 0 then return end
						if not viaObjects then
							local a2 = getAnim(sid)
							pcall(function() track:Stop(0) end)
							local t2 = start(a2)
							if t2 and t2.Length > 0 then return end
						end
						if cur and cur.Length == 0 then say("Animation is empty: wrong ID / unusable. Your rig: " .. rigNow():upper()) end
					end)
				end
				playIdFwd = playId
				__rvT1_4.uniPlay = playId
				loopBFwd = loopB
				local function pick(name, id, song)
					nmBox.Text = tostring(name):sub(1, 24)
					idBox.Text = tostring(id)
					if song and song ~= "" then songBox.Text = tostring(song) end
				end
				-- separate draft per rig so R15 names/IDs don't leak into R6
				local draft = { r15 = { "", "", "" }, r6 = { "", "", "" } }
				function __rvT1_4.saveDraft() draft[mode] = { nmBox.Text, idBox.Text, songBox.Text } end
				function __rvT1_4.loadDraft() local d = draft[mode] nmBox.Text, idBox.Text, songBox.Text = d[1], d[2], d[3] end

				-- R6 list (built-in + favorites)
				__rvT1_4.r6Lo = nE()
				local renderR6 = listView(sfE, nE, function()
					local out, seen = {}, {}
					for _, e in ipairs(__rvT1_4.R6LIST) do out[#out + 1] = { name = e[1], id = e[2], song = "", __play = function(x) pick(x.name, x.id, x.song) playId(x.id) end } seen[tostring(e[2])] = true end
					for _, e in ipairs(state.emotes.r6) do if not seen[tostring(e.id)] then out[#out + 1] = { name = e.name, id = e.id, song = e.song, __play = function(x) pick(x.name, x.id, x.song) playId(x.id) end } end end
					return out
				end, "Play", function(e) favToggle(state.emotes.r6, { name = e.name, id = e.id, song = e.song or "" }) if U.animRenderFav then U.animRenderFav() end end, function(e) return favIdx(state.emotes.r6, e.id) ~= nil end)
				__rvT1_4.r6Hi = nE()
				-- market emote R15
				__rvT1_4.nMk = nE
				mktLoad, mktGrid, mktSr, mktSr2, mktMore = __rvT1_4.market(sfE, nE, {
					ph = "Search emotes (dance, wave...)", subcat = 39, thumb = "Asset",
					fav = function() return state.emotes.r15 end,
					mkFav = function(it) return { name = tostring(it.name):sub(1, 24), id = tostring(it.id), song = "" } end,
					onPick = function(it) pick(it.name, it.id) playId(it.id, nil, true) end,
					refresh = function() if U.animRenderFav then U.animRenderFav() end end,
				})
				-- favorites (R15 / R6 per mode), searchable
				__rvT1_4.fLo = nE()
				local renderFav = listView(sfE, nE, function()
					local out = {}
					for _, e in ipairs(state.emotes[mode]) do out[#out + 1] = { name = e.name, id = e.id, song = e.song, __favList = true, __play = function(x) pick(x.name, x.id, x.song) playId(x.id) end } end
					return out
				end, "Play", function(e) favToggle(state.emotes[mode], { name = e.name, id = e.id, song = e.song or "" }) if U.animRenderR6 then U.animRenderR6() end end, function(e) return true end)
				__rvT1_4.fHi = nE()
				U.animRenderFav, U.animRenderR6 = renderFav, renderR6
				local note = lab(sfE, "R15: catalog emote ID or built-in buttons. R6: animation ID. {i:star} = save to favorites (searchable). Animations only play if the asset belongs to Roblox / the game creator / you. Music is only heard by you.", 9, FONT, DIM, nil, UDim2.new(1, 0, 0, 46))
				note.TextWrapped = true note.LayoutOrder = nE()

				local function setVis(list, v) for _, o in ipairs(list) do o.Visible = v end end
				local function styleMode()
					for m, b in pairs({ r15 = __rvT1_4.b15, r6 = __rvT1_4.b6 }) do
						b.BackgroundColor3 = (m == mode) and TXT or SURF2
						b.TextColor3 = (m == mode) and INK or TXT
					end
					local r15 = (mode == "r15")
					setVis(__rvT1_4.secDef, r15) defF.Visible = r15
					setVis(__rvT1_4.secMkt, r15) mktGrid.Visible = r15 mktSr.Visible = r15 mktSr2.Visible = r15
					if not r15 then mktMore.Visible = false end
					eF.r15.Visible, eF.r6.Visible = r15, not r15
					setVis(__rvT1_4.secR6, not r15)
					favHead.Visible = r15
					for _, c in ipairs(sfE:GetChildren()) do
						if c:IsA("GuiObject") then
							local o = c.LayoutOrder
							if o > __rvT1_4.r6Lo and o < __rvT1_4.r6Hi then c.Visible = not r15
							elseif o > __rvT1_4.fLo and o < __rvT1_4.fHi then c.Visible = r15 end
						end
					end
					favHead.Text = "FAVORITES " .. mode:upper()
					renderFav()
					renderR6()
					if r15 and mktLoad then task.defer(mktLoad) end
				end
				restyle[#restyle + 1] = styleMode
				local function setMode(m) __rvT1_4.saveDraft() mode = m __rvT1_4.loadDraft() styleMode() end
				__rvT1_4.b15.MouseButton1Click:Connect(function() click() setMode("r15") end)
				__rvT1_4.b6.MouseButton1Click:Connect(function() click() setMode("r6") end)
				for i, n in ipairs({ "wave", "point", "dance", "dance2", "dance3", "laugh", "cheer" }) do
					local b = mk("TextButton", { LayoutOrder = i, BackgroundColor3 = SURF2, Text = n, Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, defF)
					corner(b, 8)
					b.MouseButton1Click:Connect(function() click() task.spawn(playId, nil, n) end)
				end
				__rvT1_4.playB.MouseButton1Click:Connect(function() click() task.spawn(playId, idBox.Text) end)
				stopB.MouseButton1Click:Connect(function() click() stopEmote() say("Stopped.") end)
				spdBox.FocusLost:Connect(function() local v = math.clamp(tonumber(spdBox.Text) or 1, 0.01, 100) spdBox.Text = string.format("%g", v) if cur then pcall(function() cur:AdjustSpeed(v) end) end end)
				qStop.MouseButton1Click:Connect(function() click() stopEmote() setNow("Emote stopped") end)
				__rvT1_4.saveB.MouseButton1Click:Connect(function()
					click()
					local sid = tostring(idBox.Text):match("%d+")
					if not sid then say("Enter an ID first.") return end
					local nm = nmBox.Text ~= "" and nmBox.Text or ("Anim " .. sid)
					if favIdx(state.emotes[mode], sid) then say("Already in favorites.") return end
					table.insert(state.emotes[mode], { name = nm:sub(1, 24), id = sid, song = tostring(songBox.Text):match("%d+") or "" })
					saveSoon()
					renderFav() renderR6()
					say("Favorites saved (" .. mode:upper() .. ")")
				end)
				loopB.MouseButton1Click:Connect(function() click() loopOn = not loopOn loopB.Text = loopOn and "Loop: ON" or "Loop: OFF" if cur then cur.Looped = loopOn end if curSnd then curSnd.Looped = loopOn end end)
				mvB.MouseButton1Click:Connect(function() click() stopOnMove = not stopOnMove mvB.Text = stopOnMove and "Stop while moving: ON" or "Stop while moving: OFF" end)
				bind(RunService.Heartbeat, function()
					if cur and stopOnMove then
						local h = hum()
						if h and h.MoveDirection.Magnitude > 0.1 then stopEmote() end
					end
				end)

				-- ===================== SUB-TAB ANIMATION PACK (R15) =====================
				local nP = counter(sfP)
				local packNote = lab(sfP, "Animation packs (idle/walk/run/jump/fall/climb/swim) for R15 or R6. Pick a rig, pick a pack, download it first, then choose which parts to use.", 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 28))
				packNote.TextWrapped = true packNote.LayoutOrder = nP()
				local packRig = rigNow()
				local pRigRow = mkRow(sfP, nP, 28)
				local pb15 = btn(pRigRow, 0, 0.5, "Pack R15")
				local pb6 = btn(pRigRow, 0.5, 1, "Pack R6")
				local packReload
				local function stylePackRig()
					for r, b in pairs({ r15 = pb15, r6 = pb6 }) do
						b.BackgroundColor3 = (packRig == r) and TXT or SURF2
						b.TextColor3 = (packRig == r) and INK or TXT
					end
				end
				restyle[#restyle + 1] = stylePackRig
				stylePackRig()
				__rvT1_1.r6Styles({ list = __rvT1_4.ENERGIZE and __rvT1_4.ENERGIZE.r6, parent = sfP, order = nP(), mk = mk, lab = lab, corner = corner, bind = bind, click = click, say = say, player = player,
					SURF = SURF, SURF2 = SURF2, TXT = TXT, DIM = DIM, INK = INK, FONT = FONT, FONTB = FONTB, state = state, save = saveSoon,
					shown = function() return packRig == "r6" end, buttons = { pb15, pb6 } })
				pb15.MouseButton1Click:Connect(function() click() if packRig ~= "r15" then packRig = "r15" stylePackRig() if packReload then packReload() end end end)
				pb6.MouseButton1Click:Connect(function() click() if packRig ~= "r6" then packRig = "r6" stylePackRig() if packReload then packReload() end end end)
				local selPanel = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = SURF, LayoutOrder = nP(), Visible = false }, sfP)
				corner(selPanel, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, selPanel)
				mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, selPanel)
				local spName = lab(selPanel, "", 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 18))
				spName.LayoutOrder = 1 spName.TextTruncate = Enum.TextTruncate.AtEnd
				local spInfo = lab(selPanel, "", 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 14))
				spInfo.LayoutOrder = 2
				local spRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = 3 }, selPanel)
				__rvT1_4.dlB = btn(spRow, 0, 0.5, "DOWNLOAD ALL", true)
				local spStar = btn(spRow, 0.5, 1, STAR .. " FAVORITES")
				local chipF = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 4 }, selPanel)
				mk("UIGridLayout", { CellSize = UDim2.new(0.25, -4, 0, 24), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, chipF)
				local spRow2 = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = 5 }, selPanel)
				__rvT1_4.useB = btn(spRow2, 0, 0.5, "USE", true)
				__rvT1_4.rstB = btn(spRow2, 0.5, 1, "RESET DEFAULT")
				local autoB = mk("TextButton", { Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = SURF2, Text = "Auto reapply on respawn: ON", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 6 }, selPanel)
				corner(autoB, 8)
				local CATS = { "idle", "walk", "run", "jump", "fall", "climb", "swim" }
				__rvT1_4.ASSET_CAT = { [51] = "idle", [55] = "walk", [53] = "run", [52] = "jump", [50] = "fall", [48] = "climb", [54] = "swim",
					IdleAnimation = "idle", WalkAnimation = "walk", RunAnimation = "run", JumpAnimation = "jump", FallAnimation = "fall", ClimbAnimation = "climb", SwimAnimation = "swim" }
				local selPack, packCache, chosen = nil, {}, { all = true }
				local backup, lastApply, autoRe = {}, nil, true
				local chips = {}
				local function styleChips()
					for k, b in pairs(chips) do
						local on = chosen[k] or (k ~= "all" and chosen.all)
						b.BackgroundColor3 = on and TXT or SURF2
						b.TextColor3 = on and INK or TXT
					end
				end
				for i, k in ipairs({ "all", "idle", "walk", "run", "jump", "fall", "climb", "swim" }) do
					local b = mk("TextButton", { LayoutOrder = i, BackgroundColor3 = SURF2, Text = (k == "all") and "All" or (k:sub(1, 1):upper() .. k:sub(2)), Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, chipF)
					corner(b, 8)
					chips[k] = b
					b.MouseButton1Click:Connect(function()
						click()
						if k == "all" then chosen = { all = true }
						else
							if chosen.all then chosen = {} end
							chosen[k] = not chosen[k] or nil
							if next(chosen) == nil then chosen = { all = true } end
						end
						styleChips()
					end)
				end
				styleChips()
				local function urlId(s) return (tostring(s):gsub("http://www%.roblox%.com/asset/%?id=", ""):gsub("rbxassetid://", "")) end
				local function packSummary()
					if not selPack then return end
					local pc = packCache[selPack.id]
					if not pc then spInfo.Text = "Not downloaded yet" return end
					local t = {}
					for _, c in ipairs(CATS) do if pc[c] and #pc[c] > 0 then t[#t + 1] = c end end
					spInfo.Text = "Downloaded: " .. (#t > 0 and table.concat(t, ", ") or "none")
				end
				local function selectPack(it)
					selPack = { id = tostring(it.id), name = tostring(it.name), items = it.bundledItems or it.items or {}, creatorName = it.creatorName }
					spName.Text = selPack.name
					selPanel.Visible = true
					spStar.Text = (favIdx(state.emotes.packs, selPack.id) and STAR or STAR0) .. " FAVORITES"
					packSummary()
					say("Pack selected: " .. selPack.name)
				end
				local function download(pk)
					if packCache[pk.id] then return packCache[pk.id] end
					local res, pending = {}, 0
					for _, bi in ipairs(pk.items) do
						local cat = __rvT1_4.ASSET_CAT[tonumber(bi.assetType) or bi.assetType]
						if cat and bi.id then
							pending += 1
							task.wait(0.04)
							task.spawn(function()
								local ok, objs = pcall(game.GetObjects, game, "rbxassetid://" .. tostring(bi.id))
								if not (ok and type(objs) == "table" and #objs > 0) then ok, objs = pcall(game.GetObjects, game, "http://www.roblox.com/asset/?id=" .. tostring(bi.id)) end
								local list = {}
								if ok and type(objs) == "table" then
									for _, o in ipairs(objs) do
										local function walk(x)
											if x:IsA("Animation") then
												list[#list + 1] = { folder = x.Parent and x.Parent.Name or cat, name = x.Name, id = urlId(x.AnimationId) }
											end
											for _, c in ipairs(x:GetChildren()) do walk(c) end
										end
										walk(o)
										pcall(function() o:Destroy() end)
									end
								end
								res[cat] = list
								pending -= 1
							end)
						end
					end
					local t0 = os.clock()
					while pending > 0 and os.clock() - t0 < 25 do task.wait(0.1) end
					packCache[pk.id] = res
					return res
				end
				function __rvT1_4.enabledCats()
					local out = {}
					for _, c in ipairs(CATS) do if chosen.all or chosen[c] then out[#out + 1] = c end end
					return out
				end
				local function applyPack(pk, cats)
					local ch = player.Character
					local an = ch and ch:FindFirstChild("Animate")
					local h = hum()
					if not an or not h then say("Character / Animate not found yet.") return false end
					local charRig = (h.RigType == Enum.HumanoidRigType.R6) and "r6" or "r15"
					if packRig ~= charRig then say("Your character is " .. charRig:upper() .. ", choose Pack " .. charRig:upper() .. ".") return false end
					local pc = packCache[pk.id]
					if not pc then return false end
					local n = 0
					for _, c in ipairs(cats) do
						for _, e in ipairs(pc[c] or {}) do
							local fold = an:FindFirstChild(e.folder) or an:FindFirstChild(c)
							local a = fold and (fold:FindFirstChild(e.name) or fold:FindFirstChildWhichIsA("Animation"))
							if a and a:IsA("Animation") then
								if backup[a] == nil then backup[a] = a.AnimationId end
								a.AnimationId = "rbxassetid://" .. e.id
								n += 1
							end
						end
					end
					for _, tr in ipairs(h:GetPlayingAnimationTracks()) do pcall(function() tr:Stop(0) end) end
					an.Disabled = true
					task.wait(0.05)
					an.Disabled = false
					lastApply = { pk = pk, cats = cats }
					say("In use: " .. pk.name .. " (" .. n .. " animations: " .. table.concat(cats, ", ") .. ")")
					return n > 0
				end
				__rvT1_4.dlB.MouseButton1Click:Connect(function()
					click()
					if not selPack then return end
					local pk = selPack
					say("Downloading all animations " .. pk.name .. "...")
					task.spawn(function()
						download(pk)
						if selPack == pk then packSummary() end
						say("Download finished: " .. pk.name)
					end)
				end)
				-- use the pack directly (auto-download if not yet), no need to scroll to the panel
				local usingPk
				local function quickUse(pk)
					if usingPk then return end
					usingPk = true
					task.spawn(function()
						if not packCache[pk.id] then say("Downloading " .. pk.name .. "...") setNow("Downloading " .. pk.name .. "...") download(pk) if selPack == pk then packSummary() end end
						local ok = applyPack(pk, __rvT1_4.enabledCats())
						setNow(ok and ("Pack: " .. pk.name) or "Failed to apply pack")
						usingPk = false
					end)
				end
				__rvT1_4.useB.MouseButton1Click:Connect(function()
					click()
					if not selPack then return end
					quickUse(selPack)
				end)
				local function resetPack()
					task.spawn(function()
						local ch = player.Character
						local an = ch and ch:FindFirstChild("Animate")
						for a, id in pairs(backup) do pcall(function() if a.Parent then a.AnimationId = id end end) end
						backup, lastApply = {}, nil
						local h = hum()
						if h then for _, tr in ipairs(h:GetPlayingAnimationTracks()) do pcall(function() tr:Stop(0) end) end end
						if an then an.Disabled = true task.wait(0.05) an.Disabled = false end
						say("Animations restored to default.")
						setNow("Default animations")
					end)
				end
				__rvT1_4.rstB.MouseButton1Click:Connect(function() click() resetPack() end)
				__rvT1_4.qRst.MouseButton1Click:Connect(function() click() resetPack() end)
				autoB.MouseButton1Click:Connect(function() click() autoRe = not autoRe autoB.Text = "Auto reapply on respawn: " .. (autoRe and "ON" or "OFF") end)
				spStar.MouseButton1Click:Connect(function()
					click()
					if not selPack then return end
					local on = favToggle(state.emotes.packs, { name = selPack.name, id = selPack.id, items = selPack.items })
					spStar.Text = (on and STAR or STAR0) .. " FAVORITES"
					if U.animRenderPacks then U.animRenderPacks() end
				end)
				local packLoad, _, _, _, _, packReload0 = __rvT1_4.market(sfP, nP, {
					ph = "Search packs (ninja, zombie...)", subcat = 38, thumb = "BundleThumbnail",
					kw = function(t) return (packRig == "r6") and ("R6 " .. t) or t end,
					fav = function() return state.emotes.packs end,
					mkFav = function(it) return { name = tostring(it.name), id = tostring(it.id), items = it.bundledItems or {} } end,
					onPick = function(it) selectPack(it) if selPack then quickUse(selPack) end end,
					refresh = function() if U.animRenderPacks then U.animRenderPacks() end end,
				})
				packReload = packReload0
				head(sfP, nP, "FAVORITE PACKS")
				__rvT1_4.renderPacks = listView(sfP, nP, function()
					local out = {}
					for _, e in ipairs(state.emotes.packs) do out[#out + 1] = { name = e.name, id = e.id, items = e.items, __favList = true, __play = function(x) selectPack({ id = x.id, name = x.name, bundledItems = x.items }) if selPack then quickUse(selPack) end end } end
					return out
				end, "Select", function(e) favToggle(state.emotes.packs, { name = e.name, id = e.id, items = e.items }) end, function() return true end)
				U.animRenderPacks = __rvT1_4.renderPacks
				-- respawn: stop + reapply the pack
				bind(player.CharacterAdded, function(ch)
					stopEmote()
					mode = rigNow()
					styleMode()
					backup = {}
					if autoRe and lastApply then
						local la = lastApply
						task.spawn(function()
							ch:WaitForChild("Animate", 10)
							task.wait(1)
							if player.Character == ch then applyPack(la.pk, la.cats) end
						end)
					end
				end)
				-- load the market when the sub-tab / tab opens
				local pl = false
				pg:GetPropertyChangedSignal("Visible"):Connect(function()
					if pg.Visible and sub == "pack" and not pl then pl = true packLoad() end
				end)
				for k, b in pairs(subB) do b.MouseButton1Click:Connect(function() if k == "pack" and not pl then pl = true packLoad() end end) end

				-- ===================== SYNC SUB-TAB: copy another player's emote / animation pack =====
				do
					local nS = counter(sfS)
					local tgt, gen, packAuto = nil, 0, false
					local mine, myAnims = {}, {}
					local syncMode = nil
					local function clearMine()
						for k, t in pairs(mine) do pcall(function() t:Stop(0.1) end) end
						for _, a in pairs(myAnims) do pcall(function() a:Destroy() end) end
						mine, myAnims = {}, {}
					end
					local function humOf(p)
						local c = p and p.Character
						return c and c:FindFirstChildOfClass("Humanoid")
					end
					local xgen, chatOpt, moveOpt, side, sdist = 0, false, false, "left", 4
					local chatConns = {}
					-- our own animation pack before Sync is saved here, restored when Sync stops
					local SP = { back = {} }
					function SP.restore()
						local c = player.Character
						local an = c and c:FindFirstChild("Animate")
						if next(SP.back) == nil then
							if an and an.Disabled then an.Disabled = false end
							return
						end
						for ma, id in pairs(SP.back) do pcall(function() if ma.Parent then ma.AnimationId = id end end) end
						SP.back = {}
						local h = hum()
						if h then for _, tr in ipairs(h:GetPlayingAnimationTracks()) do pcall(function() tr:Stop(0) end) end end
						if an then an.Disabled = true task.wait(0.05) an.Disabled = false end
					end
					local function stopMain()
						gen += 1
						syncMode = nil
						clearMine()
						task.spawn(SP.restore)
					end
					local function stopExtras()
						xgen += 1
						for _, c in ipairs(chatConns) do pcall(function() c:Disconnect() end) end
						chatConns = {}
						local h = hum()
						if h then
							pcall(function() local r = h.RootPart if r then h:MoveTo(r.Position) h:Move(Vector3.zero, false) end end)
							pcall(function()
								local cam = workspace.CurrentCamera
								if cam and cam.CameraSubject ~= h then cam.CameraSubject = h end
							end)
						end
						U.pushTgt = nil
					end
					local function stopSync(msg)
						stopMain()
						stopExtras()
						if msg then say(msg) setNow(msg) end
					end
					local startExtras, styleX, startPush
					do
					local function sendChat(txt)
						pcall(function()
							local TCS = game:GetService("TextChatService")
							if TCS.ChatVersion == Enum.ChatVersion.TextChatService then
								local chs = TCS:FindFirstChild("TextChannels")
								local ch = chs and chs:FindFirstChild("RBXGeneral")
								if ch then ch:SendAsync(txt) return end
							end
							local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
							local rq = ev and ev:FindFirstChild("SayMessageRequest")
							if rq then rq:FireServer(txt, "All") end
						end)
					end
					-- find a foothold below the point (void / no floor = nil). Ignore own character & target
					local function groundAt(pos, from, ign)
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						rp.FilterDescendantsInstances = ign
						rp.IgnoreWater = false
						local res = workspace:Raycast(Vector3.new(pos.X, from + 3, pos.Z), Vector3.new(0, -90, 0), rp)
						return res and res.Position or nil
					end
					local SIDEV = { left = Vector3.new(-1, 0, 0), right = Vector3.new(1, 0, 0), front = Vector3.new(0, 0, -1), back = Vector3.new(0, 0, 1), up = Vector3.new(0, 1, 0), down = Vector3.new(0, -1, 0) }
					local function sidePos(tcf, sd, ign)
						local off = SIDEV[sd] * sdist
						if sd == "up" or sd == "down" then return tcf:PointToWorldSpace(off) end
						local wp = tcf:PointToWorldSpace(off)
						local gy = groundAt(wp, tcf.Position.Y, ign)
						if not gy then return nil end
						-- a wall between the target and that point = can't stand there
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						rp.FilterDescendantsInstances = ign
						local hit = workspace:Raycast(tcf.Position, wp - tcf.Position, rp)
						if hit and hit.Instance and hit.Instance.CanCollide then return nil end
						return Vector3.new(wp.X, gy.Y, wp.Z), true
					end
					local function noclipMine(my)
						chatConns[#chatConns + 1] = RunService.Stepped:Connect(function()
							if xgen ~= my then return end
							local c = player.Character
							if c then for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end end end
						end)
					end
					local function startChatCopy(p)
						local last, lastT = "", 0
						local my = xgen
						local function got(txt)
							if xgen ~= my or type(txt) ~= "string" or txt == "" then return end
							if txt:sub(1, 1) == "/" then return end
							local now = os.clock()
							if txt == last and now - lastT < 1 then return end
							last, lastT = txt, now
							task.delay(0.15, function() if xgen == my then sendChat(txt) end end)
						end
						chatConns[#chatConns + 1] = p.Chatted:Connect(got)
						pcall(function()
							local TCS = game:GetService("TextChatService")
							chatConns[#chatConns + 1] = TCS.MessageReceived:Connect(function(m)
								if m.TextSource and m.TextSource.UserId == p.UserId then got(m.Text) end
							end)
						end)
					end
					local function startMoveCopy(p)
						local my = xgen
						noclipMine(my)
						local lastUsed = side
						U.tick3(function() return alive() and not killed and xgen == my and p.Parent end, function()
							do
								local c, tc = player.Character, p.Character
								local h = c and c:FindFirstChildOfClass("Humanoid")
								local r = h and h.RootPart
								local th = tc and tc:FindFirstChildOfClass("Humanoid")
								local tr = th and th.RootPart
								if r and tr and h.Health > 0 then
									local ign = { c, tc }
									local tcf = U.predCF(tr, U.leadTime() * 0.5)
									local rot = tcf - tcf.Position
									-- preferred direction; no foothold / blocked -> right -> left -> behind -> front -> at the target point
									local order = { side }
									if side ~= "up" and side ~= "down" then order = { side, "right", "left", "back", "front" } end
									local goal, ground, used
									for _, sd in ipairs(order) do
										goal, ground = sidePos(tcf, sd, ign)
										if goal then used = sd break end
									end
									if not goal then goal, ground, used = tcf.Position, false, "stay" end
									if used ~= lastUsed then
										lastUsed = used
										if used ~= side then setNow("No footing at " .. side .. " -> " .. used) end
									end
									local gh = ground and Vector3.new(goal.X, goal.Y + h.HipHeight + r.Size.Y / 2, goal.Z) or goal
									-- 1:1: position & direction stick to the target every frame (facing the same direction as the target, not toward the target)
									r.CFrame = CFrame.new(gh) * rot
									r.AssemblyLinearVelocity = tr.AssemblyLinearVelocity
									r.AssemblyAngularVelocity = Vector3.zero
									pcall(function()
										h:Move(th.MoveDirection, false)
										local ts = th:GetState()
										if ts == Enum.HumanoidStateType.Jumping then h:ChangeState(Enum.HumanoidStateType.Jumping)
										elseif ts == Enum.HumanoidStateType.Freefall then h:ChangeState(Enum.HumanoidStateType.Freefall) end
									end)
									if th.Sit and not h.Sit then pcall(function() h.Sit = false end) end
								end
							end
						end)
					end
					-- MOVE: shift an IDLE player by bumping from behind (direction follows joystick / WASD).
					-- Change sides via underground first so you don't get pushed when switching sides.
					local setTarget
					U.pushStart = function(p) return startPush(p) end
					function U.moveOf() return U.pushTgt end
					function U.moveToggle(plr)
						if U.pushTgt == plr then stopExtras() say("MOVE stopped") setNow("Move stopped") return end
						startPush(plr)
					end
					function startPush(p)
						stopExtras()
						local my = xgen
						setTarget(p)
						noclipMine(my)
						U.pushTgt = p
						say("MOVE active: " .. p.DisplayName .. " - use joystick / WASD")
						setNow("Move: " .. p.DisplayName)
						local cdir, phase, pt0, newDir
						U.tick3(function() return alive() and not killed and xgen == my and p.Parent end, function()
							do
								local c, tc = player.Character, p.Character
								local h = c and c:FindFirstChildOfClass("Humanoid")
								local r = h and h.RootPart
								local th = tc and tc:FindFirstChildOfClass("Humanoid")
								local tr = th and th.RootPart
								if r and tr and h.Health > 0 then
									local tp = tr.Position
									local md = h.MoveDirection
									md = Vector3.new(md.X, 0, md.Z)
									if not cdir then
										cdir = Vector3.new(r.Position.X - tp.X, 0, r.Position.Z - tp.Z)
										cdir = cdir.Magnitude > 0.1 and cdir.Unit or Vector3.new(0, 0, 1)
									end
									local now = os.clock()
									if phase then
										-- 1: go underground on the old side, 2: shift to the new side (still underground), 3: come up
										local el = now - pt0
										local pos
										if el < 0.14 then pos = tp + cdir * 1.6 + Vector3.new(0, -8, 0)
										elseif el < 0.28 then pos = tp + newDir * 1.6 + Vector3.new(0, -8, 0)
										else pos = tp + newDir * 3.2 cdir, phase = newDir, nil end
										r.CFrame = CFrame.new(pos)
										r.AssemblyLinearVelocity = Vector3.zero
									elseif md.Magnitude > 0.1 then
										local want = -md.Unit
										if cdir:Dot(want) < 0.25 then
											phase, pt0, newDir = true, now, want
										else
											cdir = want
											local pos = Vector3.new(tp.X + cdir.X * 1.55, tp.Y, tp.Z + cdir.Z * 1.55)
											r.CFrame = CFrame.new(pos, pos + md.Unit)
											r.AssemblyLinearVelocity = md.Unit * 18
											pcall(function() h:Move(md, false) end)
										end
									else
										local pos = Vector3.new(tp.X + cdir.X * 3.2, tp.Y, tp.Z + cdir.Z * 3.2)
										r.CFrame = CFrame.new(pos, Vector3.new(tp.X, pos.Y, tp.Z))
										r.AssemblyLinearVelocity = Vector3.zero
									end
								end
							end
						end)
					end
					startExtras = function(p)
						stopExtras()
						if not p then return end
						if chatOpt then startChatCopy(p) end
						if moveOpt then startMoveCopy(p) end
					end
					end
					local stRow = mkRow(sfS, nS, 34)
					local stLab = lab(stRow, "No target yet", 11, FONTB, TXT, UDim2.fromOffset(2, 0), UDim2.new(1, -86, 1, 0))
					stLab.TextTruncate = Enum.TextTruncate.AtEnd
					local stopB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromOffset(78, 26), BackgroundColor3 = SURF2, Text = "STOP SYNC", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, stRow)
					corner(stopB, 8)
					function setTarget(p)
						tgt = p
						stLab.Text = p and ("Target: " .. p.DisplayName .. " (@" .. p.Name .. ")") or "No target yet"
					end
					local copyPackRef
					-- built-in emote folder in the Animate script: NOT part of the animation pack, don't copy it
					SP.F = { wave = true, point = true, dance = true, dance1 = true, dance2 = true, dance3 = true, laugh = true, cheer = true }
					function SP.ids(c)
						local set = {}
						local an = c and c:FindFirstChild("Animate")
						if an then
							for _, f in ipairs(an:GetChildren()) do
								if not SP.F[f.Name:lower()] then
									for _, a in ipairs(f:GetDescendants()) do
										if a:IsA("Animation") then set[a.AnimationId] = true end
									end
								end
							end
						end
						return set
					end
					-- emote sync: copy the target's Action track, time matched
					local function startEmote(p, withPack)
						stopMain()
						setTarget(p)
						startExtras(p)
						syncMode = "emote"
						local my = gen
						local mirrorAll = withPack == true
						SP.all = mirrorAll -- ALL: copy ALL of the target's animations (idle/walk/jump too), our built-in animations are turned off
						local h0 = hum()
						local th0 = humOf(p)
						if h0 and th0 and h0.RigType ~= th0.RigType then
							say("Different rig (you are " .. (h0.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15") .. ", dia " .. (th0.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15") .. ") - the motion may not match.")
						else
							say("Sync emote: " .. p.DisplayName)
						end
						setNow("Sync emote: " .. p.DisplayName)
						local pk0, pkSet = 0, {}
						task.spawn(function()
							while alive() and not killed and gen == my do
								local h, th = hum(), humOf(p)
								if h and th and p.Parent then
									local want = {}
									if mirrorAll then
										local an0 = player.Character and player.Character:FindFirstChild("Animate")
										if an0 and not an0.Disabled then
											an0.Disabled = true
											for _, tr0 in ipairs(h:GetPlayingAnimationTracks()) do
												if not (tr0.Animation and mine[tr0.Animation.AnimationId] == tr0) then pcall(function() tr0:Stop(0) end) end
											end
										end
									end
									if os.clock() - (pk0 or 0) > 2 then pk0 = os.clock() pkSet = SP.ids(p.Character) end
									local okp, tracks = pcall(function() return th:GetPlayingAnimationTracks() end)
									if okp then
										for _, tr in ipairs(tracks) do
											local ok2, id, pr = pcall(function() return tr.Animation and tr.Animation.AnimationId, tr.Priority end)
											if ok2 and id and id ~= "" and pr then
												if mirrorAll then want[id] = tr
												elseif pr.Value >= Enum.AnimationPriority.Action.Value and not pkSet[id] then want[id] = tr end
											end
										end
									end
									for id, tr in pairs(want) do
										local m = mine[id]
										if not m then
											local a = Instance.new("Animation")
											a.AnimationId = id
											local okL, nt = pcall(function() return h:LoadAnimation(a) end)
											if okL and nt then
												myAnims[id] = a
												nt.Priority = mirrorAll and tr.Priority or Enum.AnimationPriority.Action4
												pcall(function() nt.Looped = tr.Looped end)
												nt:Play(0.1, 1, tr.Speed)
												pcall(function() nt.TimePosition = tr.TimePosition end)
												mine[id] = nt
											else a:Destroy() end
										else
											pcall(function()
												if not m.IsPlaying then m:Play(0.1, 1, tr.Speed) end
												if m.Speed ~= tr.Speed then m:AdjustSpeed(tr.Speed) end
												if mirrorAll then m:AdjustWeight(math.max(0.01, tr.WeightCurrent)) end
												local len = tr.Length
												local d = math.abs(m.TimePosition - tr.TimePosition)
												if len and len > 0 then d = math.min(d, len - d) end
												if d > 0.25 then m.TimePosition = tr.TimePosition end
											end)
										end
									end
									for id, m in pairs(mine) do
										if not want[id] then
											pcall(function() m:Stop(0.15) end)
											mine[id] = nil
											if myAnims[id] then pcall(function() myAnims[id]:Destroy() end) myAnims[id] = nil end
										end
									end
								end
								RunService.Heartbeat:Wait()
							end
						end)
					end
					-- copy animation pack: match all Animations in the Animate folder
					local function copyPack(p)
						local c1, c2 = player.Character, p.Character
						local an, tan = c1 and c1:FindFirstChild("Animate"), c2 and c2:FindFirstChild("Animate")
						if not an or not tan then return 0 end
						local n = 0
						for _, f in ipairs(tan:GetChildren()) do
							local mf = an:FindFirstChild(f.Name)
							if mf and not SP.F[f.Name:lower()] then
								for _, a in ipairs(f:GetChildren()) do
									if a:IsA("Animation") then
										local ma = mf:FindFirstChild(a.Name)
										if ma and ma:IsA("Animation") and ma.AnimationId ~= a.AnimationId then
											if backup[ma] == nil then backup[ma] = ma.AnimationId end
											if SP.back[ma] == nil then SP.back[ma] = ma.AnimationId end
											ma.AnimationId = a.AnimationId
											n += 1
										end
									end
								end
							end
						end
						if n > 0 then
							local h = hum()
							if h then for _, tr in ipairs(h:GetPlayingAnimationTracks()) do pcall(function() tr:Stop(0) end) end end
							an.Disabled = true
							task.wait(0.05)
							an.Disabled = false
						end
						return n
					end
					copyPackRef = copyPack
					function __rvT1_4.startPack(p, auto)
						stopMain()
						setTarget(p)
						startExtras(p)
						local h0, th0 = hum(), humOf(p)
						if h0 and th0 and h0.RigType ~= th0.RigType then
							say("Different rig - the pack can't be copied (R6 <-> R15).")
							return
						end
						local n = copyPack(p)
						say(n > 0 and ("Pack copied from " .. p.DisplayName .. " (" .. n .. " animations)") or ("Pack " .. p.DisplayName .. " same / not found"))
						setNow("Pack: " .. p.DisplayName)
						if auto then
							syncMode = "pack"
							local my = gen
							task.spawn(function()
								while alive() and not killed and gen == my and p.Parent do
									task.wait(1.5)
									if gen ~= my then break end
									pcall(copyPack, p)
								end
							end)
						end
					end
					stopB.MouseButton1Click:Connect(function() click() stopSync("Sync stopped") end)
					qStop.MouseButton1Click:Connect(function() if syncMode then stopSync() end end)
					bind(player.CharacterAdded, function()
						if syncMode == "emote" and tgt then
							local p = tgt
							task.delay(1.5, function() if syncMode == "emote" and tgt == p then startEmote(p, SP.all) end end)
						else clearMine() end
						SP.back = {}
					end)
					-- player list
					local sBoxS = mk("TextBox", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search name / username...", PlaceholderColor3 = DIM, Font = FONTB, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nS() }, sfS)
					corner(sBoxS, 8)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, sBoxS)
					__rvT1_4.autoRow = mkRow(sfS, nS, 28)
					local autoPB = btn(__rvT1_4.autoRow, 0, 1, "Pack: continuous copy (auto): OFF")
					autoPB.MouseButton1Click:Connect(function()
						click()
						packAuto = not packAuto
						autoPB.Text = "Pack: continuous copy (auto): " .. (packAuto and "ON" or "OFF")
					end)
					do
					local xRow = mkRow(sfS, nS, 28)
					local chatB = btn(xRow, 0, 0.36, "Copy chat: OFF")
					local moveB = btn(xRow, 0.36, 0.72, "Follow move: OFF")
					local distB = btn(xRow, 0.72, 1, "Dist: 4")
					__rvT1_4.sdRow = mkRow(sfS, nS, 28)
					__rvT1_4.sideNames = { left = "Left", right = "Right", front = "Front", back = "Back", up = "Up", down = "Down" }
					local sideB = {}
					for i, k in ipairs({ "left", "right", "front", "back", "up", "down" }) do
						sideB[k] = btn(__rvT1_4.sdRow, (i - 1) / 6, i / 6, __rvT1_4.sideNames[k])
					end
					function styleX()
						chatB.Text = "Copy chat: " .. (chatOpt and "ON" or "OFF")
						moveB.Text = "Follow move: " .. (moveOpt and "ON" or "OFF")
						chatB.BackgroundColor3, chatB.TextColor3 = chatOpt and TXT or SURF2, chatOpt and INK or TXT
						moveB.BackgroundColor3, moveB.TextColor3 = moveOpt and TXT or SURF2, moveOpt and INK or TXT
						for k, b in pairs(sideB) do
							b.BackgroundColor3, b.TextColor3 = (k == side) and TXT or SURF2, (k == side) and INK or TXT
						end
					end
					restyle[#restyle + 1] = styleX
					styleX()
					chatB.MouseButton1Click:Connect(function() click() chatOpt = not chatOpt styleX() if tgt then startExtras(tgt) end end)
					moveB.MouseButton1Click:Connect(function() click() moveOpt = not moveOpt styleX() if tgt then startExtras(tgt) end end)
					for k, b in pairs(sideB) do b.MouseButton1Click:Connect(function() click() side = k styleX() end) end
					distB.MouseButton1Click:Connect(function()
						click()
						sdist = (sdist >= 10) and 2 or (sdist + 2)
						distB.Text = "Dist: " .. sdist
					end)
					local hintX = lab(sfS, "Pick a side first (Left/Right/Front/Back/Up/Down of the target); position and facing follow the target 1:1. If there is no footing (void) or a wall is in the way, it switches to the right side. ALL = emote + pack + chat + movement. MOVE = push a standing-still player (direction follows your joystick/WASD); you pass through collisions automatically.", 9, FONT, DIM, nil, UDim2.new(1, 0, 0, 62))
					hintX.TextWrapped = true hintX.LayoutOrder = nS()
					end
					local holderS = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nS() }, sfS)
					mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, holderS)
					local lastSig = ""
					local function renderPl()
						local q = sBoxS.Text:lower()
						local list = {}
						for _, p in ipairs(Players:GetPlayers()) do
							if p ~= player and (q == "" or p.Name:lower():find(q, 1, true) or p.DisplayName:lower():find(q, 1, true)) then list[#list + 1] = p end
						end
						table.sort(list, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
						local sg = q .. "|"
						for _, p in ipairs(list) do sg = sg .. p.UserId .. "," end
						if sg == lastSig then return end
						lastSig = sg
						for _, c in ipairs(holderS:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
						for i, p in ipairs(list) do
							if i > 60 then break end
							local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = SURF, LayoutOrder = i }, holderS)
							corner(r, 9)
							local im = mk("ImageLabel", { Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = SURF2, Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=100&h=100" }, r)
							corner(im, 14)
							lab(r, p.DisplayName, 11, FONTB, TXT, UDim2.fromOffset(40, 3), UDim2.new(1, -48, 0, 16)).TextTruncate = Enum.TextTruncate.AtEnd
							lab(r, "@" .. p.Name, 9, FONT, DIM, UDim2.fromOffset(40, 19), UDim2.new(1, -48, 0, 14)).TextTruncate = Enum.TextTruncate.AtEnd
							local function rb(k, text, col, tcol)
								local b = mk("TextButton", { Position = UDim2.new((k - 1) / 4, k == 1 and 6 or 2, 0, 38), Size = UDim2.new(0.25, k == 1 and -8 or (k == 4 and -8 or -4), 0, 26), BackgroundColor3 = col or SURF2, Text = text, Font = FONTB, TextSize = 10, TextColor3 = tcol or TXT, AutoButtonColor = false }, r)
								corner(b, 8)
								return b
							end
							local eb = rb(1, "EMOTE")
							acc(eb) eb.TextColor3 = INK
							local pb = rb(2, "PACK")
							local ab = rb(3, "ALL", C3(255, 196, 60), INK)
							local mb = rb(4, "MOVE", C3(90, 200, 130), INK)
							eb.MouseButton1Click:Connect(function() click() startEmote(p) end)
							pb.MouseButton1Click:Connect(function() click() task.spawn(__rvT1_4.startPack, p, packAuto) end)
							ab.MouseButton1Click:Connect(function()
								click()
								chatOpt, moveOpt = true, true
								styleX()
								startEmote(p, true)
							end)
							mb.MouseButton1Click:Connect(function() click() startPush(p) end)
						end
						if #list == 0 then
							local e = lab(holderS, "No other players.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 30), Enum.TextXAlignment.Center)
							e.LayoutOrder = 1
						end
					end
					sBoxS:GetPropertyChangedSignal("Text"):Connect(function() lastSig = "" renderPl() end)
					bind(Players.PlayerAdded, function() renderPl() end)
					bind(Players.PlayerRemoving, function(p)
						if tgt == p then stopSync("Target left, sync stopped") end
						task.defer(function() lastSig = "" renderPl() end)
					end)
					renderPl()
				end

				-- ===================== ID DETECTOR SUB-TAB: automatically captures animation IDs being played (R6 / R15), can be copied =====
				do
					local nD = counter(sfD)
					local dRow = mkRow(sfD, nD, 28)
					local allB = btn(dRow, 0, 0.34, "Only me")
					local defB = btn(dRow, 0.34, 0.67, "Hide default: ON")
					local clrB = btn(dRow, 0.67, 1, "Clear")
					local dRow2 = mkRow(sfD, nD, 28)
					local notB = btn(dRow2, 0, 0.5, "Notif: ON")
					local cpAll = btn(dRow2, 0.5, 1, "Copy all IDs")
					local dRow3 = mkRow(sfD, nD, 28)
					local dLoop = btn(dRow3, 0, 0.34, loopOn and "Loop: ON" or "Loop: OFF")
					local dSpd = tbox(dRow3, 0.34, 0.67, "Speed (1)", string.format("%g", tonumber(spdBox.Text) or 1))
					local dStop = btn(dRow3, 0.67, 1, "STOP")
					local dRow4 = mkRow(sfD, nD, 28)
					local dQ = tbox(dRow4, 0, 1, "Search name / ID / player...", "")
					local dn = lab(sfD, "Automatically captures animation IDs played on the character (emotes, packs, scripts). R6/R15 rig is detected from the character.", 9, FONT, DIM, nil, UDim2.new(1, 0, 0, 26))
					dn.TextWrapped = true dn.LayoutOrder = nD()
					local dHold = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nD() }, sfD)
					mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, dHold)
					local found, byKey, onlyMe, hideDef, notif = {}, {}, true, true, true
					local defaultIds = {}
					local function scanDefaults(ch)
						local an = ch and ch:FindFirstChild("Animate")
						if an then
							for _, d in ipairs(an:GetDescendants()) do
								if d:IsA("Animation") then defaultIds[urlId(d.AnimationId)] = true end
							end
						end
					end
					local function urlId2(s) return (tostring(s):gsub("http://www%.roblox%.com/asset/%?id=", ""):gsub("rbxassetid://", "")) end
					local renderTok = 0
					local function renderDet()
						renderTok += 1
						for _, c in ipairs(dHold:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
						if #found == 0 then lab(dHold, "(no animation detected yet)", 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 18)) end
						local dq = (dQ.Text or ""):lower()
						local shown = 0
						local fl = {}
						for i0, e0 in ipairs(found) do
							if not (dq ~= "" and not (tostring(e0.name):lower():find(dq, 1, true) or tostring(e0.id):find(dq, 1, true) or tostring(e0.who):lower():find(dq, 1, true))) then fl[#fl + 1] = { i0, e0 } end
						end
						for _, pr in ipairs(fl) do
							local i, e = pr[1], pr[2]
							shown += 1
							if shown > 60 then break end
							local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, LayoutOrder = i }, dHold)
							corner(r, 8)
							local nm = lab(r, tostring(e.name) .. "  \u{2022}  " .. e.rig:upper(), 11, FONTB, TXT, UDim2.fromOffset(8, 2), UDim2.new(1, -214, 0, 14))
							nm.TextTruncate = Enum.TextTruncate.AtEnd
							lab(r, "#" .. e.id .. "  \u{2022}  by " .. tostring(e.who) .. "  \u{2022}  " .. string.format("%.1fs", e.len or 0), 9, FONT, DIM, UDim2.fromOffset(8, 18), UDim2.new(1, -150, 0, 14))
							local function sb(x, w, text, cb)
								local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(w, 24), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, r)
								corner(b, 7)
								b.MouseButton1Click:Connect(function() click() cb() end)
							end
							sb(-4, 28, STAR0, function()
								local list = state.emotes[e.rig]
								if favIdx(list, e.id) then say("Already in favorites " .. e.rig:upper()) return end
								table.insert(list, { name = tostring(e.name):sub(1, 24), id = e.id, song = "" })
								saveSoon()
								if U.animRenderFav then U.animRenderFav() end
								if U.animRenderR6 then U.animRenderR6() end
								say("Favorites saved (" .. e.rig:upper() .. "): " .. e.id)
							end)
							sb(-36, 46, "PLAY", function() spdBox.Text = string.format("%g", math.clamp(tonumber(dSpd.Text) or 1, 0.01, 100)) task.spawn(playId, e.id) end)
							sb(-86, 56, "SAVE", function()
								for _, x in ipairs(state.animSaved) do if tostring(x.id) == tostring(e.id) then say("Already saved: " .. e.id) return end end
								table.insert(state.animSaved, { name = tostring(e.name):sub(1, 24), id = tostring(e.id), rig = e.rig, spd = tonumber(dSpd.Text) or 1, loop = loopOn })
								saveSoon()
								if U.animSavedRender then U.animSavedRender() end
								say("Animation saved: " .. e.id)
							end)
							sb(-146, 56, "COPY", function() if copyText(e.id) then say("ID copied: " .. e.id) else say("Clipboard not supported. ID: " .. e.id) end end)
						end
					end
					-- ===== SAVED: saved animations (name, ID, speed, loop) =====
					local svHead = lab(sfD, "SAVED", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16))
					svHead.LayoutOrder = nD()
					local svHold = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nD() }, sfD)
					mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, svHold)
					local function renderSaved()
						for _, c in ipairs(svHold:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
						if #state.animSaved == 0 then lab(svHold, "(nothing saved yet; press SAVE on a detected animation)", 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 18)) end
						for i, e in ipairs(state.animSaved) do
							local r2 = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, LayoutOrder = i }, svHold)
							corner(r2, 8)
							lab(r2, tostring(e.name) .. "  \u{2022}  " .. tostring(e.rig or "r15"):upper(), 11, FONTB, TXT, UDim2.fromOffset(8, 2), UDim2.new(1, -120, 0, 14)).TextTruncate = Enum.TextTruncate.AtEnd
							lab(r2, "#" .. tostring(e.id) .. "  \u{2022}  x" .. string.format("%g", e.spd or 1) .. (e.loop and "  \u{2022}  loop" or ""), 9, FONT, DIM, UDim2.fromOffset(8, 18), UDim2.new(1, -120, 0, 14))
							local function sb2(x, w, text, cb)
								local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(w, 24), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, r2)
								corner(b, 7)
								b.MouseButton1Click:Connect(function() click() cb() end)
							end
							sb2(-4, 28, "X", function() table.remove(state.animSaved, i) saveSoon() renderSaved() end)
							sb2(-36, 46, "PLAY", function()
								loopOn = e.loop and true or false
								loopB.Text = loopOn and "Loop: ON" or "Loop: OFF"
								dLoop.Text = loopB.Text
								spdBox.Text = string.format("%g", e.spd or 1)
								dSpd.Text = spdBox.Text
								task.spawn(playId, e.id)
							end)
						end
					end
					U.animSavedRender = renderSaved
					renderSaved()
					-- kontrol Play / Speed / Loop / Stop ala script "Animation Player"
					dLoop.MouseButton1Click:Connect(function()
						click()
						loopOn = not loopOn
						loopB.Text = loopOn and "Loop: ON" or "Loop: OFF"
						dLoop.Text = loopB.Text
						if cur then cur.Looped = loopOn end
					end)
					loopB.MouseButton1Click:Connect(function() dLoop.Text = loopOn and "Loop: ON" or "Loop: OFF" end)
					dSpd.FocusLost:Connect(function()
						local v = math.clamp(tonumber(dSpd.Text) or 1, 0.01, 100)
						dSpd.Text = string.format("%g", v)
						spdBox.Text = dSpd.Text
						if cur then pcall(function() cur:AdjustSpeed(v) end) end
					end)
					dStop.MouseButton1Click:Connect(function() click() stopEmote() setNow("Emote stopped") end)
					dQ:GetPropertyChangedSignal("Text"):Connect(renderDet)
					U.animDetRender = renderDet
					allB.MouseButton1Click:Connect(function() click() onlyMe = not onlyMe allB.Text = onlyMe and "Only me" or "All players" end)
					defB.MouseButton1Click:Connect(function() click() hideDef = not hideDef defB.Text = "Hide default: " .. (hideDef and "ON" or "OFF") end)
					notB.MouseButton1Click:Connect(function() click() notif = not notif notB.Text = "Notif: " .. (notif and "ON" or "OFF") end)
					clrB.MouseButton1Click:Connect(function() click() found, byKey = {}, {} renderDet() end)
					cpAll.MouseButton1Click:Connect(function()
						click()
						local t = {}
						for _, e in ipairs(found) do t[#t + 1] = e.id .. " (" .. e.rig:upper() .. ") " .. tostring(e.name) end
						if copyText(table.concat(t, "\n")) then say("All IDs copied (" .. #t .. ")") else say("Clipboard not supported.") end
					end)
					local function record(pl, ch, track)
						local anim = track.Animation
						if not anim then return end
						local id = urlId2(anim.AnimationId)
						if id == "" or id == "0" then return end
						local h = ch:FindFirstChildOfClass("Humanoid")
						local rig = (h and h.RigType == Enum.HumanoidRigType.R6) and "r6" or "r15"
						if pl == player and not defaultIds.__scanned then defaultIds.__scanned = true scanDefaults(ch) end
						if hideDef and defaultIds[id] then return end
						local key = id .. "|" .. rig
						local e = byKey[key]
						if e then
							return -- already detected before: not counted / re-sorted
						else
							e = { id = id, rig = rig, name = (track.Name ~= "" and track.Name ~= "Animation") and track.Name or (anim.Name ~= "" and anim.Name or "Animations"), who = (pl.DisplayName == pl.Name) and pl.Name or (pl.DisplayName .. " (@" .. pl.Name .. ")"), len = track.Length }
							byKey[key] = e
							table.insert(found, 1, e)
							-- original animation name from the Roblox catalog (fetched in the background, doesn't slow things down)
							task.spawn(function()
								local okI, inf = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(tonumber(id)) end)
								if okI and type(inf) == "table" and inf.Name and inf.Name ~= "" then
									e.name = tostring(inf.Name):sub(1, 40)
									if sfD.Visible then renderDet() end
								end
							end)
							if notif then U.quiet("Animation detected: " .. id .. " (" .. rig:upper() .. ")") end
						end
						if sfD.Visible then renderDet() end
					end
					task.spawn(function()
						while alive() and not killed do
							local plist = onlyMe and { player } or Players:GetPlayers()
							for _, pl in ipairs(plist) do
								local ch = pl.Character
								local h = ch and ch:FindFirstChildOfClass("Humanoid")
								if h then
									local okT, tracks = pcall(function() return h:GetPlayingAnimationTracks() end)
									if okT then for _, tr in ipairs(tracks) do pcall(record, pl, ch, tr) end end
								end
							end
							task.wait(0.25)
						end
					end)
					bind(player.CharacterAdded, function() defaultIds = {} end)
					renderDet()
				end
				styleSub()
				styleMode()
			end
		end

		-- ---------- Translate (seperti Google Translate) ----------
		do
			U.stage()
			local pg = tPages["Translate"]
			if pg then
				local TLANGS = {
					{ "auto", "Detect language" },
					{ "af", "Afrikaans" },
					{ "sq", "Shqip (Albanian)" },
					{ "am", "Amharic" },
					{ "ar", "Arabic" },
					{ "hy", "Armenian" },
					{ "as", "Assamese" },
					{ "ay", "Aymara" },
					{ "az", "Azerbaijani" },
					{ "bm", "Bambara" },
					{ "eu", "Basque" },
					{ "be", "Belarusian" },
					{ "bn", "Bengali" },
					{ "bho", "Bhojpuri" },
					{ "bs", "Bosnian" },
					{ "bg", "Bulgarian" },
					{ "ca", "Catalan" },
					{ "ceb", "Cebuano" },
					{ "zh-CN", "Chinese (Simplified)" },
					{ "zh-TW", "Chinese (Traditional)" },
					{ "co", "Corsican" },
					{ "hr", "Croatian" },
					{ "cs", "Czech" },
					{ "da", "Danish" },
					{ "dv", "Dhivehi" },
					{ "doi", "Dogri" },
					{ "nl", "Dutch" },
					{ "en", "English" },
					{ "eo", "Esperanto" },
					{ "et", "Estonian" },
					{ "ee", "Ewe" },
					{ "fil", "Filipino" },
					{ "fi", "Finnish" },
					{ "fr", "French" },
					{ "fy", "Frisian" },
					{ "gl", "Galician" },
					{ "ka", "Georgian" },
					{ "de", "German" },
					{ "el", "Greek" },
					{ "gn", "Guarani" },
					{ "gu", "Gujarati" },
					{ "ht", "Haitian Creole" },
					{ "ha", "Hausa" },
					{ "haw", "Hawaiian" },
					{ "he", "Hebrew" },
					{ "hi", "Hindi" },
					{ "hmn", "Hmong" },
					{ "hu", "Hungarian" },
					{ "is", "Icelandic" },
					{ "ig", "Igbo" },
					{ "ilo", "Ilocano" },
					{ "id", "Indonesian" },
					{ "ga", "Irish" },
					{ "it", "Italian" },
					{ "ja", "Japanese" },
					{ "jv", "Javanese" },
					{ "kn", "Kannada" },
					{ "kk", "Kazakh" },
					{ "km", "Khmer" },
					{ "rw", "Kinyarwanda" },
					{ "gom", "Konkani" },
					{ "ko", "Korean" },
					{ "kri", "Krio" },
					{ "ku", "Kurdish (Kurmanji)" },
					{ "ckb", "Kurdish (Sorani)" },
					{ "ky", "Kyrgyz" },
					{ "lo", "Lao" },
					{ "la", "Latin" },
					{ "lv", "Latvian" },
					{ "ln", "Lingala" },
					{ "lt", "Lithuanian" },
					{ "lg", "Luganda" },
					{ "lb", "Luxembourgish" },
					{ "mk", "Macedonian" },
					{ "mai", "Maithili" },
					{ "mg", "Malagasy" },
					{ "ms", "Malay" },
					{ "ml", "Malayalam" },
					{ "mt", "Maltese" },
					{ "mi", "Maori" },
					{ "mr", "Marathi" },
					{ "mni-Mtei", "Meiteilon (Manipuri)" },
					{ "lus", "Mizo" },
					{ "mn", "Mongolian" },
					{ "my", "Myanmar (Burmese)" },
					{ "ne", "Nepali" },
					{ "no", "Norwegian" },
					{ "ny", "Nyanja (Chichewa)" },
					{ "or", "Odia (Oriya)" },
					{ "om", "Oromo" },
					{ "ps", "Pashto" },
					{ "fa", "Persian" },
					{ "pl", "Polish" },
					{ "pt", "Portuguese" },
					{ "pa", "Punjabi" },
					{ "qu", "Quechua" },
					{ "ro", "Romanian" },
					{ "ru", "Russian" },
					{ "sm", "Samoan" },
					{ "sa", "Sanskrit" },
					{ "gd", "Scots Gaelic" },
					{ "nso", "Sepedi" },
					{ "sr", "Serbian" },
					{ "st", "Sesotho" },
					{ "sn", "Shona" },
					{ "sd", "Sindhi" },
					{ "si", "Sinhala" },
					{ "sk", "Slovak" },
					{ "sl", "Slovenian" },
					{ "so", "Somali" },
					{ "es", "Spanish" },
					{ "su", "Sundanese" },
					{ "sw", "Swahili" },
					{ "sv", "Swedish" },
					{ "tg", "Tajik" },
					{ "ta", "Tamil" },
					{ "tt", "Tatar" },
					{ "te", "Telugu" },
					{ "th", "Thai" },
					{ "ti", "Tigrinya" },
					{ "ts", "Tsonga" },
					{ "tr", "Turkish" },
					{ "tk", "Turkmen" },
					{ "ak", "Twi (Akan)" },
					{ "uk", "Ukrainian" },
					{ "ur", "Urdu" },
					{ "ug", "Uyghur" },
					{ "uz", "Uzbek" },
					{ "vi", "Vietnamese" },
					{ "cy", "Welsh" },
					{ "xh", "Xhosa" },
					{ "yi", "Yiddish" },
					{ "yo", "Yoruba" },
					{ "zu", "Zulu" },
				}
				local srcCode, dstCode = "auto", "id"
				local function tname(code)
					for _, r in ipairs(TLANGS) do if r[1] == code then return r[2] end end
					return code
				end
				lab(pg, "Translate", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 20))
				-- source lang
				local srcBtn = mk("TextButton", { Position = UDim2.fromOffset(0, 24), Size = UDim2.new(0.42, -4, 0, 28), BackgroundColor3 = SURF, Text = "Detect language", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(srcBtn, 8)
				local src, out -- declared first (used by the language swap button)
				local sw = mk("TextButton", { Position = UDim2.new(0.42, 0, 0, 24), Size = UDim2.new(0.16, 0, 0, 28), BackgroundColor3 = SURF2, Text = "⇄", Font = FONTK, TextSize = 16, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(sw, 8)
				local dstBtn = mk("TextButton", { Position = UDim2.new(0.58, 4, 0, 24), Size = UDim2.new(0.42, -4, 0, 28), BackgroundColor3 = SURF, Text = "Indonesia", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(dstBtn, 8)
				-- lang dropdown panel
				local drop = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 84), Size = UDim2.new(1, 0, 0, 150), BackgroundColor3 = SURF2, Visible = false, ZIndex = 30, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new() }, pg)
				corner(drop, 8)
				mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, drop)
				local dropMode = "src"
				local dq = mk("TextBox", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search language... / Search language", PlaceholderColor3 = DIM, Font = FONT, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false, BorderSizePixel = 0, Visible = false, ZIndex = 32 }, pg)
				corner(dq, 8)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, dq)
				local function fillDrop()
					for _, c in ipairs(drop:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
					local q = dq.Text:lower()
					local n = 0
					for i, r in ipairs(TLANGS) do
						local skip = (dropMode == "dst" and r[1] == "auto") or (q ~= "" and not (r[2]:lower():find(q, 1, true) or r[1]:lower():find(q, 1, true)))
						if not skip then
							n = n + 1
							local on = (dropMode == "src" and srcCode == r[1]) or (dropMode == "dst" and dstCode == r[1])
							local b = mk("TextButton", { Size = UDim2.new(1, -8, 0, 26), BackgroundColor3 = on and SURF2 or SURF, Text = "  " .. r[2], Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT, AutoButtonColor = false, LayoutOrder = n, ZIndex = 31 }, drop)
							corner(b, 6)
							b.MouseButton1Click:Connect(function()
								click()
								if dropMode == "src" then
									srcCode = r[1]
									srcBtn.Text = r[2]
								else
									dstCode = r[1]
									dstBtn.Text = r[2]
								end
								drop.Visible = false
								dq.Visible = false
							end)
						end
					end
					drop.CanvasSize = UDim2.fromOffset(0, n * 28)
				end
				dq:GetPropertyChangedSignal("Text"):Connect(fillDrop)
				local function openDrop(mode)
					dropMode = mode
					drop.Visible = true
					dq.Visible = true
					dq.Text = ""
					fillDrop()
				end
				srcBtn.MouseButton1Click:Connect(function() click() openDrop("src") end)
				dstBtn.MouseButton1Click:Connect(function() click() openDrop("dst") end)
				sw.MouseButton1Click:Connect(function()
					click()
					if srcCode == "auto" then return end
					srcCode, dstCode = dstCode, srcCode
					srcBtn.Text, dstBtn.Text = tname(srcCode), tname(dstCode)
					local a, b = src.Text, out.Text
					src.Text, out.Text = b, a
				end)
				src = mk("TextBox", { Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 90), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Type or paste text here...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, Font = FONT, TextSize = 14, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top }, pg)
				corner(src, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingRight = UDim.new(0, 10) }, src)
				out = mk("TextBox", { Position = UDim2.fromOffset(0, 186), Size = UDim2.new(1, 0, 0, 90), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Translation...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, Font = FONT, TextSize = 14, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top }, pg)
				corner(out, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingRight = UDim.new(0, 10) }, out)
				-- drop above boxes when open
				drop.Position = UDim2.fromOffset(0, 84)
				local go = acc(mk("TextButton", { Position = UDim2.fromOffset(0, 154), Size = UDim2.new(0.7, -4, 0, 28), Text = "Translate", Font = FONTB, TextSize = 13, TextColor3 = INK, AutoButtonColor = false }, pg))
				corner(go, 8)
				local copyB = mk("TextButton", { Position = UDim2.new(0.7, 0, 0, 154), Size = UDim2.new(0.3, 0, 0, 28), BackgroundColor3 = SURF, Text = "Copy", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(copyB, 8)
				local detL = lab(pg, "", 10, FONT, DIM, UDim2.fromOffset(0, 280), UDim2.new(1, 0, 0, 18))
				local function doTranslate()
					local text = (src.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
					if text == "" then out.Text = "" detL.Text = "Type some text first." return end
					if #text > 4500 then text = text:sub(1, 4500) end
					-- MyMemory/Google butuh 2 bahasa berbeda
					local sl = (srcCode == "auto") and "auto" or srcCode
					local tl = dstCode
					if sl ~= "auto" and sl == tl then
						out.Text = text
						detL.Text = "Source and target language are the same — pick two different languages."
						return
					end
					out.Text = "..."
					detL.Text = "Translating..."
					task.spawn(function()
						local tl = dstCode
						if tl == "zh-CN" or tl == "zh-TW" then tl = "zh-CN" end
						local q = HttpService:UrlEncode(text)
						local res, det, err = nil, nil, nil
						-- Google
						do
							local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=" .. srcCode .. "&tl=" .. dstCode .. "&dt=t&q=" .. q
							local body = TR.fetch and TR.fetch(url) or nil
							if not body then
								pcall(function() body = __rvT1_1.get(url) end)
							end
							if body then
								local okd, d = pcall(function() return HttpService:JSONDecode(body) end)
								if okd and type(d) == "table" and type(d[1]) == "table" then
									local parts = {}
									for _, seg in ipairs(d[1]) do
										if type(seg) == "table" and type(seg[1]) == "string" then parts[#parts + 1] = seg[1] end
									end
									res = table.concat(parts)
									if type(d[3]) == "string" then det = d[3] end
								end
							end
						end
						-- MyMemory fallback
						if not res or res == "" then
							local sl = (srcCode == "auto") and "autodetect" or srcCode
							local body = TR.fetch and TR.fetch("https://api.mymemory.translated.net/get?q=" .. q .. "&langpair=" .. HttpService:UrlEncode(sl .. "|" .. dstCode))
							if body then
								local okd, d = pcall(function() return HttpService:JSONDecode(body) end)
								if okd and type(d) == "table" and type(d.responseData) == "table" then
									local t = d.responseData.translatedText
									if type(t) == "string" and t ~= "" and not t:lower():find("invalid", 1, true) then res = t end
								end
							end
						end
						-- LibreTranslate fallback
						if (not res or res == "") and httpReq then
							local req = httpReq()
							if req then
								local ok, r = pcall(req, {
									Url = "https://libretranslate.com/translate",
									Method = "POST",
									Headers = { ["Content-Type"] = "application/json" },
									Body = HttpService:JSONEncode({ q = text, source = (srcCode == "auto") and "auto" or srcCode:sub(1, 2), target = dstCode:sub(1, 2), format = "text" }),
								})
								if ok and type(r) == "table" and type(r.Body) == "string" then
									local okd, d = pcall(function() return HttpService:JSONDecode(r.Body) end)
									if okd and type(d) == "table" and type(d.translatedText) == "string" then res = d.translatedText end
								end
							end
						end
						if res and res ~= "" then
							out.Text = res
							if det and srcCode == "auto" then
								detL.Text = "Terdeteksi: " .. tostring(det) .. "  →  " .. tname(dstCode)
							else
								detL.Text = tname(srcCode) .. "  →  " .. tname(dstCode)
							end
						else
							out.Text = ""
							detL.Text = "Translation failed. Make sure source ≠ target, then try again."
						end
					end)
				end
				go.MouseButton1Click:Connect(function() click() doTranslate() end)
				copyB.MouseButton1Click:Connect(function()
					click()
					local ok = false
					pcall(function()
						if setclipboard then setclipboard(out.Text) ok = true
						elseif toclipboard then toclipboard(out.Text) ok = true end
					end)
					detL.Text = ok and "Result copied." or "Clipboard not supported."
				end)
			end
		end

		-- ---------- Macro (record keys, real replay via VirtualInputManager) + virtual keyboard (mobile) ----------
		do
			U.stage()
			local pg = tPages["Macro"]
			if pg then
				local VIM
				pcall(function() VIM = game:GetService("VirtualInputManager") end)
				local ALIAS = { One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0" }
				local function kcOf(name)
					local n = tostring(name):gsub("^%s+", ""):gsub("%s+$", "")
					local map = { ["1"] = "One", ["2"] = "Two", ["3"] = "Three", ["4"] = "Four", ["5"] = "Five", ["6"] = "Six", ["7"] = "Seven", ["8"] = "Eight", ["9"] = "Nine", ["0"] = "Zero", shift = "LeftShift", ctrl = "LeftControl", alt = "LeftAlt", enter = "Return", esc = "Escape", back = "Backspace", del = "Delete", up = "Up", down = "Down", left = "Left", right = "Right", space = "Space", tab = "Tab" }
					local m = map[n:lower()] or n
					local ok, kc = pcall(function() return Enum.KeyCode[m] end)
					if ok and kc then return kc end
					m = m:sub(1, 1):upper() .. m:sub(2):lower()
					ok, kc = pcall(function() return Enum.KeyCode[m] end)
					if ok and kc then return kc end
					return nil
				end
				local steps, rec, playing = {}, false, false
				local lastT = 0
				local function sendKey(kc, down)
					local ok = false
					if VIM then ok = pcall(function() VIM:SendKeyEvent(down, kc, false, game) end) end
					if not ok then
						local fn = down and getgenv and getgenv().keypress or nil
						local fn2 = (not down) and getgenv and getgenv().keyrelease or nil
						pcall(function()
							local g = getgenv and getgenv() or {}
							if down and g.keypress then g.keypress(kc.Value) elseif (not down) and g.keyrelease then g.keyrelease(kc.Value) end
						end)
					end
					return ok
				end
				U.vkSend = sendKey
				local sf = mk("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
				mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
				local ord = 0
				local function nx() ord += 1 return ord end
				local function row(h)
					local r = mk("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = nx() }, sf)
					return r
				end
				local function btn(parent, x0, x1, text, isAcc)
					local b = mk("TextButton", { Position = UDim2.new(x0, 0, 0, 0), Size = UDim2.new(x1 - x0, -4, 1, 0), BackgroundColor3 = SURF, Text = text, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, parent)
					corner(b, 8)
					if isAcc then acc(b) b.TextColor3 = INK end
					return b
				end
				local st = lab(sf, "Macro: record keys (hold/release + delay) and replay them. Virtual keyboard for mobile is below.", 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 28))
				st.TextWrapped = true st.LayoutOrder = nx()
				local r1 = row(30)
				local recBtn = btn(r1, 0, 0.34, "Rekam", true)
				local playBtn = btn(r1, 0.34, 0.67, "Play")
				local clrBtn = btn(r1, 0.67, 1, "Delete")
				local r2 = row(28)
				local function box(x0, x1, ph, txt)
					local b = mk("TextBox", { Position = UDim2.new(x0, 0, 0, 0), Size = UDim2.new(x1 - x0, -4, 1, 0), BackgroundColor3 = SURF, Text = txt, PlaceholderText = ph, PlaceholderColor3 = DIM, Font = FONTK, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false }, r2)
					corner(b, 8)
					return b
				end
				local repBox = box(0, 0.34, "Repeat x", "1")
				local spdBox = box(0.34, 0.67, "Speed", "1")
				local loopBtn = btn(r2, 0.67, 1, "Loop: OFF")
				local loopOn = false
				loopBtn.MouseButton1Click:Connect(function() click() loopOn = not loopOn loopBtn.Text = loopOn and "Loop: ON" or "Loop: OFF" end)
				local r3 = row(28)
				local addBox = mk("TextBox", { Size = UDim2.new(0.5, -4, 1, 0), BackgroundColor3 = SURF, Text = "", PlaceholderText = "add key: Q / Space", PlaceholderColor3 = DIM, Font = FONTK, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false }, r3)
				corner(addBox, 8)
				local addBtn = btn(r3, 0.5, 0.75, "+ Tap")
				local delBtn = btn(r3, 0.75, 1, "+ Jeda")
				local X = { mode = "keys", snap = true, far = true, hooked = false, conns = {} }
				local r5 = row(28)
				local modeBtn = btn(r5, 0, 0.34, "Rec: Keys")
				local moveBtn = btn(r5, 0.34, 0.67, "Move: Snap")
				local farBtn = btn(r5, 0.67, 1, "Fire: Remote")
				local r6 = row(28)
				local nearBtn = btn(r6, 0, 0.5, "+ Nearest Prompt/Click")
				local posBtn = btn(r6, 0.5, 1, "+ My Position")
				local list = lab(sf, "(no steps yet)", 11, FONT, TXT, nil, UDim2.new(1, 0, 0, 0))
				list.AutomaticSize = Enum.AutomaticSize.Y
				list.TextWrapped = true list.TextYAlignment = Enum.TextYAlignment.Top list.LayoutOrder = nx()
				local function paint()
					if #steps == 0 then list.Text = "(no steps yet)" return end
					local L = {}
					for i, s in ipairs(steps) do
						if s.k == "WAIT" then L[#L + 1] = i .. ". jeda " .. string.format("%.2f", s.t) .. "s"
						elseif s.k == "POS" then L[#L + 1] = i .. ". XYZ " .. string.format("%.0f, %.0f, %.0f", s.p.X, s.p.Y, s.p.Z) .. "  +" .. string.format("%.2f", s.t or 0) .. "s"
						elseif s.k == "PP" or s.k == "CD" then L[#L + 1] = i .. ". " .. (s.k == "PP" and "Prompt " or "Click ") .. tostring(s.inst and s.inst.Parent and s.inst.Parent.Name or "?")
						elseif s.k == "RE" then L[#L + 1] = i .. ". Remote " .. tostring(s.inst and s.inst.Name or "?") .. " (" .. tostring(s.n or 0) .. " args)"
						else L[#L + 1] = i .. ". " .. s.k .. (s.d and " v" or " ^") .. "  +" .. string.format("%.2f", s.t or 0) .. "s" end
					end
					if #L > 40 then local n = #L L = { table.unpack(L, n - 39, n) } end
					list.Text = table.concat(L, "\n")
				end
				local MOVEK = { W = true, A = true, S = true, D = true, Up = true, Down = true, Left = true, Right = true }
				local function addStep(name, down, extra)
					if not extra and X.mode == "xyz" and MOVEK[name] then return end
					local now = os.clock()
					local st0 = { k = name, d = down, t = math.min(now - lastT, 10) }
					if extra then for k2, v2 in pairs(extra) do st0[k2] = v2 end end
					steps[#steps + 1] = st0
					lastT = now
					paint()
				end
				U.macroRecord = function(name, down) if rec then addStep(name, down) end end
				local recConn, recConn2
				recBtn.MouseButton1Click:Connect(function()
					click()
					rec = not rec
					recBtn.Text = rec and "Stop" or "Rekam"
					st.Text = rec and "Recording... press a key (keyboard / virtual)" or ("Stopped. " .. #steps .. " steps")
					if recConn then recConn:Disconnect() recConn = nil end
					if recConn2 then recConn2:Disconnect() recConn2 = nil end
					if X.stopRec then X.stopRec() end
					if rec then
						steps, lastT = {}, os.clock()
						paint()
						if X.startRec then X.startRec() end
						recConn = UserInputService.InputBegan:Connect(function(input, gp)
							if rec and not gp and input.UserInputType == Enum.UserInputType.Keyboard then addStep(input.KeyCode.Name, true) end
						end)
						recConn2 = UserInputService.InputEnded:Connect(function(input, gp)
							if rec and input.UserInputType == Enum.UserInputType.Keyboard then addStep(input.KeyCode.Name, false) end
						end)
					end
				end)
				local function manual(name)
					local kc = kcOf(name)
					if not kc then U.note("Unknown key: " .. tostring(name)) return end
					if #steps == 0 then lastT = os.clock() - 0.1 end
					steps[#steps + 1] = { k = kc.Name, d = true, t = 0.05 }
					steps[#steps + 1] = { k = kc.Name, d = false, t = 0.06 }
					paint()
				end
				addBtn.MouseButton1Click:Connect(function() click() if addBox.Text ~= "" then manual(addBox.Text) end end)
				delBtn.MouseButton1Click:Connect(function() click() steps[#steps + 1] = { k = "WAIT", t = 0.5 } paint() end)
				local function stopPlay() playing = false playBtn.Text = "Play" end
				playBtn.MouseButton1Click:Connect(function()
					click()
					if playing then stopPlay() st.Text = "Stopped." return end
					if #steps == 0 then st.Text = "No macros." return end
					playing = true playBtn.Text = "Stop"
					local reps = math.max(1, math.floor(tonumber(repBox.Text) or 1))
					local spd = math.clamp(tonumber(spdBox.Text) or 1, 0.1, 20)
					task.spawn(function()
						local n = 0
						repeat
							n += 1
							for i, s in ipairs(steps) do
								if not playing then break end
								local w = (s.t or 0) / spd
								if w > 0 then task.wait(math.min(w, 5)) end
								if s.k == "POS" or s.k == "PP" or s.k == "CD" or s.k == "RE" then
									if X.exec then X.exec(s, spd) end
								elseif s.k ~= "WAIT" then
									local kc = kcOf(s.k)
									if kc then sendKey(kc, s.d) end
								end
								st.Text = string.format("Playing %d/%s  step %d/%d", n, loopOn and "∞" or reps, i, #steps)
							end
						until not playing or (not loopOn and n >= reps)
						-- release all keys that may still be held
						for _, s in ipairs(steps) do if s.k ~= "WAIT" and s.d and s.p == nil then local kc = kcOf(s.k) if kc then sendKey(kc, false) end end end
						if playing then st.Text = "Done (" .. #steps .. " steps)" end
						stopPlay()
					end)
				end)
				clrBtn.MouseButton1Click:Connect(function() click() steps = {} paint() st.Text = "Cleared." end)

				-- ===== XYZ recording + remote interactions (Prompt / ClickDetector / RemoteEvent) =====
				do
					local WS2 = game:GetService("Workspace")
					local PPS
					pcall(function() PPS = game:GetService("ProximityPromptService") end)
					local function hrpOf() local c = player.Character return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid") end
					local function posOf(inst)
						local par = inst and inst.Parent
						if not par then return nil end
						if par:IsA("BasePart") then return par.Position end
						if par:IsA("Attachment") then return par.WorldPosition end
						if par:IsA("Model") then local ok, v = pcall(function() return par:GetPivot().Position end) if ok then return v end end
						local b = par:FindFirstAncestorWhichIsA("BasePart") return b and b.Position
					end
					local function setMode(m)
						X.mode = m
						modeBtn.Text = m == "xyz" and "Rec: XYZ" or "Rec: Keys"
					end
					modeBtn.MouseButton1Click:Connect(function() click() setMode(X.mode == "keys" and "xyz" or "keys") end)
					moveBtn.MouseButton1Click:Connect(function() click() X.snap = not X.snap moveBtn.Text = X.snap and "Move: Snap" or "Move: Walk" end)
					farBtn.MouseButton1Click:Connect(function() click() X.far = not X.far farBtn.Text = X.far and "Fire: Remote" or "Fire: Walk close" end)
					-- remote hook (only installed when recording starts)
					local function hookRemotes()
						if X.hooked then return end
						X.hooked = true
						pcall(function()
							if not (hookmetamethod and getnamecallmethod) then return end
							local old
							local fn = function(self, ...)
								local m = getnamecallmethod()
								if rec and X.mode and (m == "FireServer" or m == "InvokeServer") and not playing then
									local okc, isc = pcall(function() return typeof(self) == "Instance" and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) end)
									if okc and isc then
										local a = table.pack(...)
										task.defer(function() addStep("RE", nil, { inst = self, m = m, args = a, n = a.n }) end)
									end
								end
								return old(self, ...)
							end
							if newcclosure then fn = newcclosure(fn) end
							old = hookmetamethod(game, "__namecall", fn)
						end)
					end
					X.startRec = function()
						hookRemotes()
						local acc0, lastP = 0, nil
						if X.mode == "xyz" then
							local hrp = hrpOf()
							if hrp then lastP = hrp.Position addStep("POS", nil, { p = lastP }) end
							X.conns[#X.conns + 1] = RunService.Heartbeat:Connect(function(dt)
								acc0 += dt
								if acc0 < 0.12 or not rec then return end
								acc0 = 0
								local h2 = hrpOf()
								if h2 and (not lastP or (h2.Position - lastP).Magnitude > 0.9) then
									lastP = h2.Position
									addStep("POS", nil, { p = lastP })
								end
							end)
						end
						if PPS then
							X.conns[#X.conns + 1] = PPS.PromptTriggered:Connect(function(pr, plr)
								if rec and plr == player then addStep("PP", nil, { inst = pr }) end
							end)
						end
						task.spawn(function()
							local n = 0
							local function hookCD(cd)
								X.conns[#X.conns + 1] = cd.MouseClick:Connect(function(plr) if rec and plr == player then addStep("CD", nil, { inst = cd }) end end)
							end
							for _, d in ipairs(WS2:GetDescendants()) do
								if not rec then return end
								if d:IsA("ClickDetector") then hookCD(d) end
								n += 1 if n % 800 == 0 then task.wait() end
							end
							X.conns[#X.conns + 1] = WS2.DescendantAdded:Connect(function(d) if rec and d:IsA("ClickDetector") then hookCD(d) end end)
						end)
					end
					X.stopRec = function()
						for _, c in ipairs(X.conns) do pcall(function() c:Disconnect() end) end
						X.conns = {}
					end
					local function goTo(v, spd)
						local hrp, hum = hrpOf()
						if not hrp then return end
						if X.snap then
							hrp.CFrame = CFrame.new(v) * (hrp.CFrame - hrp.CFrame.Position)
						elseif hum then
							hum:MoveTo(v)
							local t0 = os.clock()
							while playing and (hrp.Position - v).Magnitude > 3 and os.clock() - t0 < 4 do task.wait(0.05) end
						end
					end
					X.exec = function(s, spd)
						if s.k == "POS" then goTo(s.p, spd) return end
						if s.k == "RE" then
							if s.inst and s.inst.Parent then
								local a = s.args or {}
								if s.m == "InvokeServer" then task.spawn(function() pcall(function() s.inst:InvokeServer(table.unpack(a, 1, s.n or #a)) end) end)
								else pcall(function() s.inst:FireServer(table.unpack(a, 1, s.n or #a)) end) end
							end
							return
						end
						local inst = s.inst
						if not (inst and inst.Parent) then return end
						if not X.far then
							local v = posOf(inst)
							if v then goTo(v + Vector3.new(0, 3, 0), spd) task.wait(0.15) end
						end
						if s.k == "PP" then
							local o1, o2, o3 = inst.HoldDuration, inst.MaxActivationDistance, inst.RequiresLineOfSight
							pcall(function() inst.HoldDuration = 0 inst.MaxActivationDistance = 1e5 inst.RequiresLineOfSight = false end)
							local g = getgenv and getgenv() or {}
							if g.fireproximityprompt or fireproximityprompt then
								pcall(function() (g.fireproximityprompt or fireproximityprompt)(inst) end)
							else
								pcall(function() inst:InputHoldBegin() task.wait(0.05) inst:InputHoldEnd() end)
							end
							task.delay(0.15, function() pcall(function() inst.HoldDuration = o1 inst.MaxActivationDistance = o2 inst.RequiresLineOfSight = o3 end) end)
						elseif s.k == "CD" then
							local g = getgenv and getgenv() or {}
							local f = g.fireclickdetector or fireclickdetector
							if f then pcall(function() f(inst) end) else U.note("fireclickdetector not supported by this executor") end
						end
					end
					nearBtn.MouseButton1Click:Connect(function()
						click()
						local hrp = hrpOf()
						if not hrp then return end
						local best, bd
						for _, d in ipairs(WS2:GetDescendants()) do
							if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
								local v = posOf(d)
								if v then local dd = (v - hrp.Position).Magnitude if not bd or dd < bd then best, bd = d, dd end end
							end
						end
						if not best then U.note("No Prompt/ClickDetector found") return end
						if #steps == 0 then lastT = os.clock() - 0.1 end
						addStep(best:IsA("ProximityPrompt") and "PP" or "CD", nil, { inst = best, t = 0.3 })
						U.note("Added: " .. tostring(best.Parent and best.Parent.Name))
					end)
					posBtn.MouseButton1Click:Connect(function()
						click()
						local hrp = hrpOf()
						if not hrp then return end
						if #steps == 0 then lastT = os.clock() - 0.1 end
						addStep("POS", nil, { p = hrp.Position, t = 0.4 })
					end)
				end

				-- ===== virtual keyboard (separate UI, small, draggable; each key = press/hold) =====
				lab(sf, "KEYBOARD VIRTUAL (HP)", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = nx()
				local r4 = row(30)
				local fullBtn = btn(r4, 0, 0.5, "Keyboard penuh", true)
				local selBtn = btn(r4, 0.5, 1, "Custom key")
				local keysBox = mk("TextBox", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF, Text = (type(state.vkKeys) == "string" and state.vkKeys) or "Q", PlaceholderText = "custom keys: Q,E,R,Space,Shift", PlaceholderColor3 = DIM, Font = FONTK, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false, LayoutOrder = nx() }, sf)
				corner(keysBox, 8)
				local sizeRow = row(28)
				local szMinus = btn(sizeRow, 0, 0.34, "Small -")
				local szPlus = btn(sizeRow, 0.34, 0.67, "Large +")
				local closeVk = btn(sizeRow, 0.67, 1, "Close KB")
				local vkGui, vkScale = nil, math.clamp(tonumber(state.vkScale) or 1, 0.6, 2)
				local FULL = {
					{ "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" },
					{ "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P" },
					{ "A", "S", "D", "F", "G", "H", "J", "K", "L" },
					{ "Z", "X", "C", "V", "B", "N", "M" },
					{ "Shift", "Ctrl", "Alt", "Space", "Tab", "Esc", "Enter", "Back" },
					{ "Left", "Up", "Down", "Right", "F", "R", "G", "H" },
				}
				local mode = "full"
				local function buildVk()
					if vkGui then pcall(function() vkGui:Destroy() end) vkGui = nil end
					local list
					if mode == "full" then list = FULL else
						local ks = {}
						for k in tostring(keysBox.Text):gmatch("[^,%s]+") do if kcOf(k) then ks[#ks + 1] = k end end
						if #ks == 0 then U.note("Enter a custom key first") return end
						state.vkKeys = keysBox.Text saveSoon()
						list = { ks }
					end
					local KS = math.floor((mode == "full" and 30 or 52) * vkScale)
					local maxN = 0
					for _, r in ipairs(list) do maxN = math.max(maxN, #r) end
					local g = mk("ScreenGui", { Name = ".vkcb20ce", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 2147483000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, getGuiParent())
					local W = math.min(maxN, mode == "full" and 10 or 5) * (KS + 3) + 10
					local fr = mk("Frame", { Position = UDim2.new(0.5, -W / 2, 1, -(KS + 4) * #list - 60), Size = UDim2.fromOffset(W, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = BG, BackgroundTransparency = 0.15 }, g)
					corner(fr, 10)
					mk("UIStroke", { Color = WHITE, Transparency = 0.85 }, fr)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5) }, fr)
					mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, fr)
					local hd = mk("TextButton", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "≡ drag · X close", Font = FONTB, TextSize = 10, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = 0 }, fr)
					local dI, ds, sp
					hd.InputBegan:Connect(function(i)
						if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dI, ds, sp = i, i.Position, fr.Position end
					end)
					bind(UserInputService.InputChanged, function(i)
						if dI and (i == dI or (i.UserInputType == Enum.UserInputType.MouseMovement and dI.UserInputType == Enum.UserInputType.MouseButton1)) then
							local d = i.Position - ds
							fr.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
						end
					end)
					bind(UserInputService.InputEnded, function(i) if i == dI then dI = nil end end)
					local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(22, 20), BackgroundTransparency = 1, Text = "X", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 3 }, hd)
					xb.MouseButton1Click:Connect(function() if vkGui then vkGui:Destroy() vkGui = nil end end)
					for ri, r in ipairs(list) do
						local rf = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = ri }, fr)
						mk("UIGridLayout", { CellSize = UDim2.fromOffset(KS, KS), CellPadding = UDim2.fromOffset(3, 3), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, rf)
						for ki, k in ipairs(r) do
							local kc = kcOf(k)
							if kc then
								local b = mk("TextButton", { LayoutOrder = ki, BackgroundColor3 = SURF2, Text = k, Font = FONTK, TextSize = math.max(9, math.floor((#k > 2 and 9 or 13) * vkScale)), TextColor3 = TXT, AutoButtonColor = false }, rf)
								corner(b, 7)
								local held, hi = false, nil
								local function up()
									if held then held = false hi = nil b.BackgroundColor3 = SURF2 sendKey(kc, false) if U.macroRecord then U.macroRecord(kc.Name, false) end end
								end
								b.InputBegan:Connect(function(i)
									if held then return end
									if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
										held, hi = true, i
										b.BackgroundColor3 = C3(70, 160, 255)
										sendKey(kc, true)
										if U.macroRecord then U.macroRecord(kc.Name, true) end
									end
								end)
								bind(UserInputService.InputEnded, function(i) if held and (i == hi or i.UserInputType == Enum.UserInputType.MouseButton1) then up() end end)
								b.Destroying:Connect(up)
							end
						end
					end
					vkGui = g
				end
				fullBtn.MouseButton1Click:Connect(function() click() mode = "full" buildVk() end)
				selBtn.MouseButton1Click:Connect(function() click() mode = "sel" buildVk() end)
				closeVk.MouseButton1Click:Connect(function() click() if vkGui then vkGui:Destroy() vkGui = nil end end)
				local function rescale(d) vkScale = math.clamp(vkScale + d, 0.6, 2) state.vkScale = vkScale saveSoon() if vkGui then buildVk() end end
				szMinus.MouseButton1Click:Connect(function() click() rescale(-0.15) end)
				szPlus.MouseButton1Click:Connect(function() click() rescale(0.15) end)
				U.vkOpen = function(m) mode = m or "full" buildVk() end
				lab(sf, "Note: keys are sent with VirtualInputManager; some games/executors may restrict it. Virtual keyboard: hold a button = hold the key.", 9, FONT, DIM, nil, UDim2.new(1, 0, 0, 36)).LayoutOrder = nx()
				for _, c in ipairs(sf:GetChildren()) do if c:IsA("TextLabel") and c.LayoutOrder == ord then c.TextWrapped = true end end
			end
		end

		-- ---------- Part ESP: full port of "Part/Item Esp" (Nendra_052) with the renVersal UI ----------
		-- search name, group by name + count, expand per object, ESP group / per object / all, distance, tracer,
		-- interactive only (Tool/ClickDetector/ProximityPrompt), teleport selected/nearest, DescendantAdded/Removing
		do
			U.stage()
			local pg = tPages["ESP Part"]
			if pg then
				local WS = game:GetService("Workspace")
				local RS = game:GetService("RunService")
				local C3n = Color3.fromRGB
				local ItemData = {}                -- nameLower -> { name=, set={obj=true}, n=int }
				local ItemG = setmetatable({}, { __mode = "k" })   -- obj -> group
				local InterC = setmetatable({}, { __mode = "k" })
				local ActiveTargets, ActiveESP, Expanded = {}, setmetatable({}, { __mode = "k" }), {}
				local opt = { inter = false, all = false, dist = false, tracer = false, coll = false, loop = false, order = "near", delay = 0.25 }
				local q, selG, selO = "", nil, nil
				local scanned, scanning = false, false
				local marks, tlist = {}, {}
				local COL_N, COL_I = C3n(0, 255, 255), C3n(255, 200, 0)
				local function hrpPos()
					local c = player.Character
					local r = c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso"))
					return r and r.Position
				end
				local function targetPart(o)
					if o:IsA("BasePart") then return o end
					if o:IsA("Model") then return o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart") end
					if o:IsA("Tool") then return o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart", true) end
					return nil
				end
				local function checkInter(o)
					if o:IsA("Tool") then return true end
					if o:FindFirstChildOfClass("ClickDetector") or o:FindFirstChildOfClass("ProximityPrompt") then return true end
					for _, d in ipairs(o:GetDescendants()) do
						if d:IsA("ClickDetector") or d:IsA("ProximityPrompt") then return true end
					end
					return false
				end
				local function trackable(o)
					if o.Name == "Baseplate" then return false end
					if o:IsDescendantOf(Players) then return false end
					if o:IsDescendantOf(WS.Terrain) or o:IsA("Terrain") then return false end
					if o.Parent and o.Parent:IsA("Tool") then return false end
					return o:IsA("BasePart") or o:IsA("Model") or o:IsA("Tool")
				end
				local function addObj(o)
					if ItemG[o] or not trackable(o) then return end
					local k = o.Name:lower()
					local g = ItemData[k]
					if not g then g = { name = o.Name, set = {}, n = 0 } ItemData[k] = g end
					g.set[o] = true
					g.n += 1
					ItemG[o] = g
					InterC[o] = checkInter(o) or nil
				end
				local function removeObj(o)
					local g = ItemG[o]
					if not g then return end
					g.set[o] = nil
					g.n -= 1
					ItemG[o], InterC[o], ActiveESP[o] = nil, nil, nil
					if selO == o then selO = nil end
					if g.n <= 0 then
						local k = g.name:lower()
						ItemData[k], ActiveTargets[k], Expanded[k] = nil, nil, nil
						if selG == g then selG = nil end
					end
				end
				local function scan()
					if scanning then return end
					scanning = true
					ItemData, ItemG, InterC = {}, setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
					selG, selO = nil, nil
					local ds = WS:GetDescendants()
					for i, d in ipairs(ds) do
						if d:IsA("BasePart") or d:IsA("Model") or d:IsA("Tool") then pcall(addObj, d) end
						if i % 800 == 0 then task.wait() end
					end
					scanned, scanning = true, false
				end
				bind(WS.DescendantAdded, function(d)
					if not scanned then return end
					if d:IsA("BasePart") or d:IsA("Model") or d:IsA("Tool") then
						task.defer(function() pcall(addObj, d) end)
					elseif d:IsA("ClickDetector") or d:IsA("ProximityPrompt") then
						local par = d.Parent
						while par and par ~= WS do
							if ItemG[par] then InterC[par] = true end
							par = par.Parent
						end
					end
				end)
				bind(WS.DescendantRemoving, function(d)
					if scanned and ItemG[d] then removeObj(d) end
				end)

				-- ===== UI =====
				lab(pg, "Part / Item ESP", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(0.6, 0, 0, 22))
				local cnt = lab(pg, "0 names", 10, FONTB, DIM, UDim2.new(0.6, 0, 0, 0), UDim2.new(0.4, 0, 0, 22), Enum.TextXAlignment.Right)
				local box = mk("TextBox", { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, -52, 0, 30), BackgroundColor3 = SURF, Text = "", PlaceholderText = "search part / item name...", PlaceholderColor3 = DIM, Font = FONT, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false }, pg)
				corner(box, 9)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, box)
				local scB = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 26), Size = UDim2.fromOffset(46, 30), Text = "SCAN", Font = FONTK, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, pg), "BackgroundColor3")
				corner(scB, 9)
				local function tb(x0, x1, y, text)
					local b = mk("TextButton", { Position = UDim2.new(x0, 0, 0, y), Size = UDim2.new(x1 - x0, -4, 0, 26), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, pg)
					corner(b, 8)
					return b
				end
				local bDist, bTr, bInt, bAll = tb(0, 0.25, 62, "Distance"), tb(0.25, 0.5, 62, "Tracer"), tb(0.5, 0.75, 62, "Interaktif"), tb(0.75, 1, 62, "ESP All")
				local bTp, bNear, bClr, bPick = tb(0, 0.25, 92, "TELEPORT"), tb(0.25, 0.5, 92, "TERDEKAT"), tb(0.5, 0.75, 92, "CLEAR"), tb(0.75, 1, 92, "PICK (TAP)")
				local bColl, bLoop, bOrd, bDly = tb(0, 0.25, 122, "Collectable"), tb(0.25, 0.5, 122, "LOOP TP"), tb(0.5, 0.75, 122, "Order: Near"), tb(0.75, 1, 122, "Delay 0.25s")
				local selL = lab(pg, "Selected: -", 10, FONTB, DIM, UDim2.fromOffset(2, 152), UDim2.new(1, -4, 0, 16))
				selL.TextTruncate = Enum.TextTruncate.AtEnd
				local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 172), Size = UDim2.new(1, 0, 1, -172), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
				mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, list)
				local function styleT()
					for b, on in pairs({ [bDist] = opt.dist, [bTr] = opt.tracer, [bInt] = opt.inter, [bAll] = opt.all, [bColl] = opt.coll, [bLoop] = opt.loop }) do
						b.BackgroundColor3 = on and TXT or SURF2
						b.TextColor3 = on and INK or TXT
					end
					local s = "Selected: -"
					if selO then s = "Selected: " .. selO.Name .. " (1 objek)" elseif selG then s = "Selected: " .. selG.name .. " (all x" .. selG.n .. ")" end
					selL.Text = s
				end
				restyle[#restyle + 1] = styleT
				styleT()

				local function matchQ(k) return q == "" or k:sub(1, #q) == q or k:find(q, 1, true) ~= nil end
				local function isOn(o, k)
					return opt.all or ActiveTargets[k] or ActiveESP[o]
				end
				local COLL_KW = { "coin", "orb", "gem", "crystal", "collect", "pickup", "pick", "token", "star", "cash", "money", "fruit", "chest", "egg", "candy", "key", "drop", "loot", "diamond", "gold", "heart", "item" }
				local CollC = setmetatable({}, { __mode = "k" })
				local function isColl(o)
					local c = CollC[o]
					if c ~= nil then return c end
					c = false
					if o:IsA("Tool") or InterC[o] then c = true
					else
						local function chk(x) return x:FindFirstChildOfClass("TouchInterest") ~= nil end
						if o:IsA("BasePart") then c = chk(o) and o.CanTouch ~= false
						else
							for _, d in ipairs(o:GetDescendants()) do if d:IsA("TouchTransmitter") or d.ClassName == "TouchInterest" then c = true break end end
						end
						if not c then
							local nm = o.Name:lower()
							for _, kw in ipairs(COLL_KW) do if nm:find(kw, 1, true) then c = true break end end
						end
					end
					CollC[o] = c
					return c
				end
				local function pass(o, io) return (not io or InterC[o]) and (not opt.coll or isColl(o)) end
				local function objs(g, interOnly)
					local out = {}
					for o in pairs(g.set) do
						if o.Parent and pass(o, interOnly) then out[#out + 1] = o end
					end
					return out
				end
				local function sortNear(arr)
					local o = hrpPos()
					if not o then return arr end
					local d = {}
					for _, p in ipairs(arr) do local tp = targetPart(p) d[p] = tp and (tp.Position - o).Magnitude or 1e9 end
					table.sort(arr, function(a, b) return d[a] < d[b] end)
					return arr
				end
				local function nearestOf(g, interOnly)
					local o = hrpPos()
					local best, bd
					for p in pairs(g.set) do
						local tp = p.Parent and targetPart(p)
						if tp and pass(p, interOnly) then
							local dd = o and (tp.Position - o).Magnitude or 0
							if not bd or dd < bd then best, bd = p, dd end
						end
					end
					return best, bd
				end
				local function tpTo(obj)
					local c = player.Character
					local hm = c and c:FindFirstChildOfClass("Humanoid")
					local r = c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso"))
					local tp = obj and obj.Parent and targetPart(obj)
					if not (r and tp) then return end
					if hm and hm.SeatPart then hm.Sit = false task.wait(0.05) end
					local cf = tp.CFrame * CFrame.new(0, tp.Size.Y / 2 + 3.5, 0)
					task.spawn(function()
						for _ = 1, 3 do
							pcall(function()
								r.AssemblyLinearVelocity, r.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
								if c.PrimaryPart then c:PivotTo(cf) else r.CFrame = cf end
							end)
							RS.Heartbeat:Wait()
						end
					end)
					say("Teleport ke " .. obj.Name)
				end
				local lastSig, rendering = "", false
				local function render(force)
					local arr = {}
					for k, g in pairs(ItemData) do
						if matchQ(k) then
							local n = g.n
							if opt.inter or opt.coll then
								n = 0
								for p in pairs(g.set) do if p.Parent and pass(p, opt.inter) then n += 1 end end
							end
							if n > 0 then arr[#arr + 1] = { k = k, g = g, n = n } end
						end
					end
					table.sort(arr, function(a, b) return a.k < b.k end)
					cnt.Text = #arr .. " names"
					local sg = q .. (opt.coll and "c" or "x") .. (opt.inter and "i" or "o") .. (opt.all and "a" or "n") .. #arr .. tostring(selG) .. tostring(selO)
					for k in pairs(Expanded) do sg = sg .. "|" .. k end
					for k in pairs(ActiveTargets) do sg = sg .. "#" .. k end
					for i = 1, math.min(#arr, 150) do sg = sg .. arr[i].k .. arr[i].n end
					if sg == lastSig and not force then return end
					lastSig = sg
					for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
					local ord, rows = 0, 0
					local o = hrpPos()
					for i = 1, #arr do
						if rows >= 150 then break end
						local k, g, n = arr[i].k, arr[i].g, arr[i].n
						rows += 1 ord += 1
						local gInter = false
						for p in pairs(g.set) do if InterC[p] then gInter = true break end end
						local esp = ActiveTargets[k] or opt.all
						local on = (selG == g and not selO)
						local r = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = (on or esp) and SURF2 or SURF, Text = "", AutoButtonColor = false, LayoutOrder = ord }, list)
						corner(r, 8)
						if on then acc(mk("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, r), "Color")
						elseif esp then mk("UIStroke", { Thickness = 1.2, Color = C3n(90, 200, 110), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, r) end
						local near = ""
						if o then
							local _, bd = nearestOf(g, opt.inter)
							if bd then near = "  [" .. math.floor(bd) .. "st]" end
						end
						local nm = lab(r, (gInter and "[I] " or "") .. g.name .. (n > 1 and (" (" .. n .. ")") or "") .. near, 11, FONTB, esp and C3n(130, 230, 150) or TXT, UDim2.fromOffset(8, 0), UDim2.new(1, -46, 1, 0))
						nm.TextTruncate = Enum.TextTruncate.AtEnd
						r.MouseButton1Click:Connect(function()
							click()
							if ActiveTargets[k] then
								ActiveTargets[k] = nil
								if selG == g then selG, selO = nil, nil end
							else
								ActiveTargets[k] = true
								selG, selO = g, nil
							end
							styleT() render(true)
						end)
						if n > 1 then
							local ex = Expanded[k]
							local eb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(30, 22), BackgroundColor3 = SURF2, Text = ex and "^" or "v", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, r)
							corner(eb, 7)
							eb.MouseButton1Click:Connect(function() click() Expanded[k] = (not ex) or nil render(true) end)
							if ex then
								local ps = sortNear(objs(g, opt.inter))
								for j = 1, #ps do
									if rows >= 150 then break end
									local p = ps[j]
									rows += 1 ord += 1
									local sOn = isOn(p, k)
									local sub = mk("TextButton", { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -14, 0, 26), BackgroundColor3 = (selO == p or sOn) and SURF2 or SURF, Text = "", AutoButtonColor = false, LayoutOrder = ord }, list)
									corner(sub, 7)
									if selO == p then acc(mk("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, sub), "Color")
									elseif sOn then mk("UIStroke", { Thickness = 1.2, Color = C3n(90, 200, 110), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, sub) end
									local tp = targetPart(p)
									local dtx = (o and tp) and ("  [" .. math.floor((tp.Position - o).Magnitude + 0.5) .. "st]") or ""
									lab(sub, (InterC[p] and "[I] " or "") .. "#" .. j .. dtx, 10, FONT, TXT, UDim2.fromOffset(8, 0), UDim2.new(1, -64, 1, 0))
									local tpb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -3, 0.5, 0), Size = UDim2.fromOffset(40, 20), BackgroundColor3 = SURF2, Text = "TP", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, sub)
									corner(tpb, 6)
									sub.MouseButton1Click:Connect(function()
										click()
										if ActiveESP[p] then
											ActiveESP[p] = nil
											if selO == p then selO = nil end
										else
											ActiveESP[p] = true
											selO, selG = p, nil
										end
										styleT() render(true)
									end)
									tpb.MouseButton1Click:Connect(function() click() tpTo(p) end)
								end
							end
						end
					end
				end
				-- PICK (TAP): tap / click a part or item in the game world, instantly selected + ESP'd (no need to search by name)
				local pickConn
				local function stopPick()
					if pickConn then pickConn:Disconnect() pickConn = nil end
					bPick.Text = "PICK (TAP)"
					bPick.BackgroundColor3, bPick.TextColor3 = SURF2, TXT
				end
				bPick.MouseButton1Click:Connect(function()
					click()
					if pickConn then stopPick() return end
					bPick.Text = "TAP A PART..."
					bPick.BackgroundColor3, bPick.TextColor3 = TXT, INK
					pickConn = UserInputService.InputBegan:Connect(function(input, gp)
						if gp then return end
						if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
						local cam = workspace.CurrentCamera
						local ray = cam:ScreenPointToRay(input.Position.X, input.Position.Y)
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						rp.FilterDescendantsInstances = { player.Character }
						local res = workspace:Raycast(ray.Origin, ray.Direction * 3000, rp)
						stopPick()
						if not (res and res.Instance) then say("Nothing hit") return end
						local o = res.Instance
						-- small items (model with <= 12 parts / Tool) are selected whole; parts in a big map are selected per part
						local m = o:FindFirstAncestorWhichIsA("Tool") or o:FindFirstAncestorWhichIsA("Model")
						if m and m ~= WS and not Players:GetPlayerFromCharacter(m) then
							local n = 0
							for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then n += 1 if n > 12 then break end end end
							if n <= 12 then o = m end
						end
						pcall(addObj, o)
						local g = ItemG[o]
						if not g then say("Cannot track: " .. o.Name) return end
						scanned = true
						ActiveESP[o] = true
						selO, selG = o, nil
						Expanded[g.name:lower()] = true
						styleT() render(true)
						say("Picked: " .. o.Name)
					end)
					task.delay(15, function() if pickConn then stopPick() end end)
				end)
				local gen = 0
				box:GetPropertyChangedSignal("Text"):Connect(function()
					q = box.Text:lower()
					gen += 1
					local g0 = gen
					task.delay(0.2, function() if g0 == gen then render() end end)
				end)
				scB.MouseButton1Click:Connect(function()
					click()
					say("Scanning...")
					task.spawn(function()
						scan() render(true)
						local c = 0
						for _ in pairs(ItemData) do c += 1 end
						say("Done: " .. c .. " names")
					end)
				end)
				local function toggle(b, key)
					b.MouseButton1Click:Connect(function() click() opt[key] = not opt[key] styleT() render(true) end)
				end
				toggle(bDist, "dist") toggle(bTr, "tracer") toggle(bInt, "inter") toggle(bAll, "all")
				toggle(bColl, "coll")
				-- used by the "Bring Part" tool: list of currently selected / ESP'd parts
				function U.espParts()
					local out, seen = {}, {}
					local function add(o) if o and o.Parent and not seen[o] then seen[o] = true out[#out + 1] = o end end
					if selO then add(selO) elseif selG then for o in pairs(selG.set) do if pass(o, opt.inter) then add(o) end end end
					for k in pairs(ActiveTargets) do
						local g = ItemData[k]
						if g then for o in pairs(g.set) do if pass(o, opt.inter) then add(o) end end end
					end
					for o in pairs(ActiveESP) do add(o) end
					return out
				end
				-- ===== LOOP TELEPORT: antar part kembar (terdekat / terjauh / acak), teleport cepat + fallback =====
				local ORD = { "near", "far", "rand" }
				local ORDN = { near = "Order: Near", far = "Order: Far", rand = "Order: Random" }
				bOrd.MouseButton1Click:Connect(function()
					click()
					for i, v in ipairs(ORD) do if v == opt.order then opt.order = ORD[i % #ORD + 1] break end end
					bOrd.Text = ORDN[opt.order]
				end)
				local DLY = { 0.1, 0.25, 0.5, 1 }
				bDly.MouseButton1Click:Connect(function()
					click()
					local nx = DLY[1]
					for i, v in ipairs(DLY) do if v == opt.delay then nx = DLY[i % #DLY + 1] break end end
					opt.delay = nx
					bDly.Text = "Delay " .. nx .. "s"
				end)
				-- fast teleport; if it doesn't move, try other methods (direct CFrame -> touch -> walk)
				local function fastTp(obj)
					local c = player.Character
					local hm = c and c:FindFirstChildOfClass("Humanoid")
					local r = c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso"))
					local tp = obj and obj.Parent and targetPart(obj)
					if not (r and tp) then return false end
					if hm and hm.SeatPart then hm.Sit = false end
					local cf = tp.CFrame * CFrame.new(0, tp.Size.Y / 2 + 3, 0)
					local function near() return (r.Position - tp.Position).Magnitude < 14 end
					pcall(function() r.AssemblyLinearVelocity = Vector3.zero if c.PrimaryPart then c:PivotTo(cf) else r.CFrame = cf end end)
					RS.Heartbeat:Wait()
					if near() then return true end
					pcall(function() r.CFrame = tp.CFrame end)
					RS.Heartbeat:Wait()
					if near() then return true end
					pcall(function()
						if firetouchinterest then
							local part = tp
							firetouchinterest(r, part, 0) task.wait() firetouchinterest(r, part, 1)
						end
					end)
					if hm then
						pcall(function() hm:MoveTo(tp.Position) end)
						local t0 = os.clock()
						while os.clock() - t0 < 1.2 and not near() do task.wait(0.05) end
					end
					return near()
				end
				local loopGen = 0
				local function stopLoop(msg)
					loopGen += 1
					opt.loop = false
					styleT()
					if msg then say(msg) end
				end
				bLoop.MouseButton1Click:Connect(function()
					click()
					if opt.loop then stopLoop("Loop stopped") return end
					local g = selG or (selO and ItemG[selO])
					if not g then
						for k in pairs(ActiveTargets) do if ItemData[k] then g = ItemData[k] break end end
					end
					if not g then say("Pick a part name first (one that appears more than once).") return end
					opt.loop = true
					loopGen += 1
					local my = loopGen
					styleT()
					say("Loop TP: " .. g.name)
					task.spawn(function()
						local done, fails = setmetatable({}, { __mode = "k" }), 0
						while alive() and opt.loop and loopGen == my do
							local arr = objs(g, opt.inter)
							local fresh = {}
							for _, o in ipairs(arr) do if not done[o] then fresh[#fresh + 1] = o end end
							if #fresh == 0 then
								if #arr == 0 then stopLoop("Loop finished: no parts left") return end
								done = setmetatable({}, { __mode = "k" }) fresh = arr
							end
							local pick
							if opt.order == "rand" then pick = fresh[math.random(#fresh)]
							else
								sortNear(fresh)
								pick = (opt.order == "far") and fresh[#fresh] or fresh[1]
							end
							local ok = fastTp(pick)
							done[pick] = true
							if not ok then fails += 1 else fails = 0 end
							if fails >= 8 then stopLoop("Loop stopped: teleport keeps failing") return end
							task.wait(opt.delay)
						end
					end)
				end)
				bTp.MouseButton1Click:Connect(function()
					click()
					local p = selO
					if not p and selG then p = nearestOf(selG, opt.inter) end
					if not p and q ~= "" then
						local bd
						for k, g in pairs(ItemData) do
							if matchQ(k) then
								local pp, d = nearestOf(g, opt.inter)
								if pp and (not bd or d < bd) then p, bd = pp, d end
							end
						end
					end
					if not p then say("Choose a part name first.") return end
					tpTo(p)
				end)
				bNear.MouseButton1Click:Connect(function()
					click()
					local best, bd
					for k, g in pairs(ItemData) do
						if matchQ(k) then
							local p, d = nearestOf(g, opt.inter)
							if p and (not bd or d < bd) then best, bd = p, d end
						end
					end
					if best then selG, selO = ItemG[best], best styleT() render(true) tpTo(best) else say("No results.") end
				end)
				bClr.MouseButton1Click:Connect(function()
					click()
					ActiveTargets = {}
					for o in pairs(ActiveESP) do ActiveESP[o] = nil end
					if opt.loop then loopGen += 1 opt.loop = false end
					selG, selO, opt.all = nil, nil, false
					styleT() render(true)
				end)

				-- ===== ESP: single loop (cheap) — Highlight on the 30 nearest max (Roblox limit), the rest label only =====
				local okD = pcall(function() return Drawing.new end)
				local lines = {}
				local holder
				pcall(function() holder = Instance.new("Folder") holder.Name = "_pesp" holder.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
				if not holder then holder = Instance.new("Folder") holder.Name = "_pesp" holder.Parent = player:WaitForChild("PlayerGui") end
				local function dropMark(p)
					local m = marks[p]
					if m then pcall(function() m.bb:Destroy() end) if m.hl then pcall(function() m.hl:Destroy() end) end marks[p] = nil end
				end
				local function mkMark(p, tp)
					local bb = Instance.new("BillboardGui")
					bb.Adornee, bb.AlwaysOnTop, bb.Size, bb.StudsOffset, bb.ResetOnSpawn = tp, true, UDim2.fromOffset(150, 34), Vector3.new(0, 3, 0), false
					bb.Parent = holder
					local t = Instance.new("TextLabel")
					t.BackgroundTransparency, t.Size, t.Font, t.TextSize, t.TextColor3, t.TextStrokeTransparency = 1, UDim2.fromScale(1, 1), Enum.Font.GothamBold, 12, C3n(255, 255, 255), 0
					t.Parent = bb
					marks[p] = { bb = bb, t = t, tp = tp }
				end
				local function setHl(p, on)
					local m = marks[p]
					if not m then return end
					if on and not m.hl then
						local hl = Instance.new("Highlight")
						hl.Adornee, hl.FillColor, hl.OutlineColor, hl.FillTransparency, hl.DepthMode = p, InterC[p] and COL_I or COL_N, C3n(255, 255, 255), 0.6, Enum.HighlightDepthMode.AlwaysOnTop
						hl.Parent = holder
						m.hl = hl
					elseif not on and m.hl then
						pcall(function() m.hl:Destroy() end) m.hl = nil
					end
				end
				local function pickTargets()
					local arr = {}
					if opt.all then
						for k, g in pairs(ItemData) do
							if matchQ(k) or q == "" then
								for p in pairs(g.set) do if p.Parent and (not opt.inter or InterC[p]) then arr[#arr + 1] = p end end
							end
						end
					else
						for k in pairs(ActiveTargets) do
							local g = ItemData[k]
							if g then for p in pairs(g.set) do if p.Parent and (not opt.inter or InterC[p]) then arr[#arr + 1] = p end end end
						end
						for p in pairs(ActiveESP) do if p.Parent and (not opt.inter or InterC[p]) then arr[#arr + 1] = p end end
					end
					sortNear(arr)
					for i = #arr, 201, -1 do arr[i] = nil end
					return arr
				end
				task.spawn(function()
					local tk = 0
					while alive() and not killed do
						if pg.Visible or next(marks) then
							tk += 1
							if tk % 2 == 1 then tlist = pickTargets() end
							local want = {}
							local o = hrpPos()
							local cam = WS.CurrentCamera
							local hlN = 0
							for _, p in ipairs(tlist) do
								local tp = p.Parent and targetPart(p)
								if tp and tp.Parent then
									want[p] = true
									if not marks[p] or marks[p].tp ~= tp then dropMark(p) mkMark(p, tp) end
									local m = marks[p]
									local inView = true
									if cam then local _, on = cam:WorldToViewportPoint(tp.Position) inView = on end
									m.bb.Enabled = inView
									setHl(p, inView and hlN < 30)
									if inView then hlN += 1 end
									if m.hl then m.hl.Enabled = true end
									local nm = (InterC[p] and "[I] " or "") .. p.Name
									m.t.Text = (opt.dist and o) and (nm .. "\n[" .. math.floor((tp.Position - o).Magnitude) .. " studs]") or nm
								end
							end
							for p in pairs(marks) do if not want[p] then dropMark(p) end end
						end
						task.wait(0.25)
					end
					for p in pairs(marks) do dropMark(p) end
					for _, l in ipairs(lines) do pcall(function() l:Remove() end) end
					pcall(function() holder:Destroy() end)
				end)
				bind(RS.RenderStepped, function()
					if not (okD and opt.tracer) then
						for _, l in ipairs(lines) do l.Visible = false end
						return
					end
					local cam = WS.CurrentCamera
					if not cam then return end
					local vs = cam.ViewportSize
					local from = Vector2.new(vs.X / 2, vs.Y)
					local hp = hrpPos()
					if hp then
						local v0, on0 = cam:WorldToViewportPoint(hp)
						if on0 then from = Vector2.new(v0.X, v0.Y) end
					end
					local n = 0
					for i = 1, math.min(#tlist, 60) do
						local p = tlist[i]
						local m = p and marks[p]
						if m and m.tp and m.tp.Parent then
							local v, on = cam:WorldToViewportPoint(m.tp.Position)
							if on then
								n += 1
								local l = lines[n]
								if not l then
									local ok, nl = pcall(function() return Drawing.new("Line") end)
									if not ok then return end
									nl.Thickness, nl.Transparency = 1.5, 0.8
									l = nl
									lines[n] = l
								end
								l.Color = InterC[p] and COL_I or C3n(255, 50, 50)
								l.From, l.To, l.Visible = from, Vector2.new(v.X, v.Y), true
							end
						end
					end
					for i = n + 1, #lines do lines[i].Visible = false end
				end)
				-- load automatically when the tab is opened + refresh distances
				task.spawn(function()
					while alive() and not killed do
						if pg.Visible then
							if not scanned and not scanning then scan() render(true) else pcall(render) end
						end
						task.wait(1.5)
					end
				end)
			end
		end

		-- ---------- Extras: Freecam, Hitbox, Anti-void, Fake lag, X-ray (all local / be careful with anti-cheat) ----------
		;(function()
			U.stage()
			local pg = tPages["Extras"]
			if not pg then return end
			local GuiService = game:GetService("GuiService")
			local NS = game:GetService("NetworkClient")
			local sc2 = mk("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
			mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sc2)
			local ord = 0
			local X = { stealth = true }
			local function say(t) if U.note then U.note(t) end end
			local function myP()
				local c = player.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				return c, h, h and h.RootPart
			end
			local function row(title, desc, boxText, boxPh)
				ord += 1
				local f = mk("Frame", { Size = UDim2.new(1, -6, 0, boxText and 68 or 54), BackgroundColor3 = SURF, LayoutOrder = ord }, sc2)
				corner(f, 10)
				lab(f, title, 12, Enum.Font.GothamBlack, TXT, UDim2.fromOffset(10, 6), UDim2.new(1, -96, 0, 16))
				local d = lab(f, desc, 9, Enum.Font.GothamMedium, DIM, UDim2.fromOffset(10, 24), UDim2.new(1, -96, 0, 36))
				d.TextWrapped = true d.TextYAlignment = Enum.TextYAlignment.Top
				local tg = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(74, 26), BackgroundColor3 = SURF2, Text = "OFF", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, f)
				corner(tg, 8)
				local box
				if boxText then
					box = mk("TextBox", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 38), Size = UDim2.fromOffset(74, 24), BackgroundColor3 = SURF2, Text = boxText, PlaceholderText = boxPh or "", PlaceholderColor3 = DIM, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false }, f)
					corner(box, 8)
				end
				local function paint(on)
					tg.Text = on and "ON" or "OFF"
					tg.BackgroundColor3, tg.TextColor3 = on and TXT or SURF2, on and INK or TXT
				end
				return tg, box, paint, f
			end
			local function num(box, lo, hi, dflt)
				local v = tonumber(box and box.Text) or dflt
				return math.clamp(v, lo, hi)
			end

			-- ===== Stealth =====
			do
				local tg, _, paint = row("Stealth mode", "Conservative limits to lower anti-cheat risk (smaller values, short bursts, auto-off on kick / teleport). Recommended ON.")
				paint(true)
				tg.MouseButton1Click:Connect(function() click() X.stealth = not X.stealth paint(X.stealth) end)
			end

			-- ===== Freecam =====
			do
				local tg, box, paint, f = row("Freecam", "Free camera: joystick / WASD to fly, drag to look, E / Q (or buttons) up / down. Your character stays put. Local only.", "30", "speed")
				local FC = { on = false, up = 0, yaw = 0, pitch = 0 }
				local saved, conns = {}, {}
				local function stopFC()
					if not FC.on then return end
					FC.on = false
					pcall(function() RunService:UnbindFromRenderStep("rvFreecam") end)
					for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
					conns = {}
					local cam = workspace.CurrentCamera
					local c, h = myP()
					if h then
						pcall(function() h.WalkSpeed = saved.ws or 16 h.JumpPower = saved.jp or 50 h.JumpHeight = saved.jh or 7.2 end)
						if cam then cam.CameraSubject = h end
					end
					if cam then cam.CameraType = Enum.CameraType.Custom end
					paint(false)
				end
				local function startFC()
					local cam = workspace.CurrentCamera
					local c, h = myP()
					if FC.on or not cam then return end
					FC.on = true
					local ex, ey = cam.CFrame:ToEulerAnglesYXZ()
					FC.pitch, FC.yaw, FC.pos = ex, ey, cam.CFrame.Position
					if h then saved.ws, saved.jp, saved.jh = h.WalkSpeed, h.JumpPower, h.JumpHeight h.WalkSpeed = 0 h.JumpPower = 0 h.JumpHeight = 0 end
					cam.CameraType = Enum.CameraType.Scriptable
					conns[#conns + 1] = UserInputService.InputChanged:Connect(function(input, gp)
						local look
						if input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
							look = Vector2.new(input.Delta.X, input.Delta.Y)
						elseif input.UserInputType == Enum.UserInputType.Touch and not gp and input.Position.X > cam.ViewportSize.X * 0.4 then
							look = Vector2.new(input.Delta.X, input.Delta.Y)
						end
						if look then
							FC.yaw -= look.X * 0.005
							FC.pitch = math.clamp(FC.pitch - look.Y * 0.005, -1.5, 1.5)
						end
					end)
					conns[#conns + 1] = UserInputService.InputBegan:Connect(function(input, gp)
						if gp then return end
						if input.KeyCode == Enum.KeyCode.E then FC.up = 1 elseif input.KeyCode == Enum.KeyCode.Q then FC.up = -1 end
					end)
					conns[#conns + 1] = UserInputService.InputEnded:Connect(function(input)
						if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.Q then FC.up = 0 end
					end)
					RunService:BindToRenderStep("rvFreecam", Enum.RenderPriority.Camera.Value + 1, function(dt)
						local c2, h2 = myP()
						local cam2 = workspace.CurrentCamera
						if not cam2 then return end
						cam2.CameraType = Enum.CameraType.Scriptable
						local rot = CFrame.fromEulerAnglesYXZ(FC.pitch, FC.yaw, 0)
						local md = h2 and h2.MoveDirection or Vector3.zero
						local sp = num(box, 2, 400, 30) * (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 3 or 1)
						FC.pos += (md * sp + Vector3.new(0, FC.up * sp, 0)) * dt
						cam2.CFrame = CFrame.new(FC.pos) * rot
						if h2 then h2.WalkSpeed = 0 end
					end)
					paint(true)
				end
				-- up / down buttons (mobile)
				for i, d in ipairs({ { "UP", 1 }, { "DN", -1 } }) do
					local b = mk("TextButton", { Position = UDim2.fromOffset(10 + (i - 1) * 44, 40), Size = UDim2.fromOffset(40, 22), BackgroundColor3 = SURF2, Text = d[1], Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, f)
					corner(b, 7)
					b.MouseButton1Down:Connect(function() FC.up = d[2] end)
					b.MouseButton1Up:Connect(function() FC.up = 0 end)
					b.MouseLeave:Connect(function() if FC.up == d[2] then FC.up = 0 end end)
				end
				tg.MouseButton1Click:Connect(function() click() if FC.on then stopFC() else startFC() end end)
				bind(player.CharacterAdded, function() if FC.on then task.delay(0.5, function() local c, h = myP() if h and FC.on then saved.ws, saved.jp, saved.jh = 16, 50, 7.2 end end) end end)
				U.freecamStop = stopFC
			end

			-- ===== Hitbox expander (local: only visual on our side, the server doesn't change) =====
			do
				local tg, box, paint = row("Hitbox expander", "Enlarges other players' root part on YOUR screen only (helps with client-side hit checks). Teammates skipped. Stealth caps size at 12.", "6", "size")
				local on = false
				local orig = setmetatable({}, { __mode = "k" })
				local function restore()
					for r, o in pairs(orig) do
						if r.Parent then pcall(function() r.Size, r.Transparency, r.CanCollide = o[1], o[2], o[3] end) end
					end
					orig = setmetatable({}, { __mode = "k" })
				end
				tg.MouseButton1Click:Connect(function()
					click()
					on = not on
					paint(on)
					if not on then restore() end
				end)
				task.spawn(function()
					while alive() do
						task.wait(0.35)
						if on then
							local s = num(box, 2, X.stealth and 12 or 40, 6)
							for _, pl in ipairs(Players:GetPlayers()) do
								if pl ~= player and not (pl.Team ~= nil and pl.Team == player.Team) then
									local r = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
									if r then
										if not orig[r] then orig[r] = { r.Size, r.Transparency, r.CanCollide } end
										r.Size = Vector3.new(s, s, s)
										r.Transparency = 0.8
										r.CanCollide = false
									end
								end
							end
						end
					end
					restore()
				end)
			end

			-- ===== Anti-void =====
			do
				local tg, _, paint = row("Anti-void", "If you fall toward the void, you are put back on your last safe ground instantly. Ignored while flying / being moved by other features.")
				local on = false
				local safe, lastSafeT, cool = nil, 0, 0
				tg.MouseButton1Click:Connect(function() click() on = not on paint(on) if not on then safe = nil end end)
				bind(RunService.Heartbeat, function()
					if not on then return end
					local c, h, r = myP()
					if not (h and r) or h.Health <= 0 then return end
					local now = os.clock()
					local pos, vy = r.Position, r.AssemblyLinearVelocity.Y
					local void = workspace.FallenPartsDestroyHeight
					local busy = state.fly or (U.busyUntil or 0) > now or (U.invisOn and U.invisOn())
					if h.FloorMaterial ~= Enum.Material.Air and pos.Y > void + 150 and now - lastSafeT > 0.3 and vy > -5 then
						safe, lastSafeT = r.CFrame, now
					end
					if busy or not safe or now < cool then return end
					local falling = pos.Y < void + 120 or (vy < -80 and not workspace:Raycast(pos, Vector3.new(0, -600, 0)))
					if falling then
						cool = now + (X.stealth and 3 or 1)
						r.AssemblyLinearVelocity = Vector3.zero
						r.AssemblyAngularVelocity = Vector3.zero
						r.CFrame = safe + Vector3.new(0, 3, 0)
						if U.note then U.note("Anti-void: returned to safe ground") end
					end
				end)
			end

			-- ===== Fake lag (throttle our position updates: others see us stuttering) =====
			do
				local tg, box, paint = row("Fake lag", "Your movement reaches other players in delayed bursts (they see you stutter / teleport). Needs NetworkClient support. Stealth caps lag at 600 ms.", "300", "ms")
				local on = false
				local ok = NS and pcall(function() return NS.SetOutgoingKBPSLimit end) and NS.SetOutgoingKBPSLimit ~= nil
				local function limit(k) pcall(function() NS:SetOutgoingKBPSLimit(k) end) end
				tg.MouseButton1Click:Connect(function()
					click()
					if not ok then say("Fake lag not supported by this executor / client") return end
					on = not on
					paint(on)
					if not on then limit(100000) end
				end)
