				un.MouseButton1Click:Connect(function()
					win:TogglePin(e.key)
				end)
			end
		end
		win.PinsChanged:Connect(UI.rebuildPins)
		tips:AddLabel("Drag the title bar to move. The sidebar collapses to icons on narrow screens; tap the chevron to roll the window up to its title bar, or the square to fill the screen. The round orb always shows / hides the window.")
	end

	-- Performance -----------------------------------------------------------
	step(0.32, "Performance")
	if X and X.afterHome then X.afterHome(win, UI) end
	local perf = win:AddTab({ Name = "Performance", Icon = "activity" })
	do
		local s1 = perf:AddSection({ Title = "Frame rate", Icon = "activity" })
		UI.fpsChart = s1:AddChart({
			Title = "FPS", Height = 150, Points = M.window, Step = 0.5, Unit = " fps", Min = 0,
			Series = { { Name = "FPS", Color = "s1" } },
			Refs = { { Value = 60, Label = "60", Color = "good", Include = true } },
		})
		local s2 = perf:AddSection({ Title = "Latency", Icon = "signal" })
		UI.pingChart = s2:AddChart({
			Title = "Ping", Height = 150, Points = M.window, Step = 0.5, Unit = " ms", Min = 0,
			Series = { { Name = "Ping", Color = "s2" } },
			Refs = { { Value = 100, Label = "100", Color = "warn", Include = false } },
		})
		local s3 = perf:AddSection({ Title = "Statistics", Icon = "list" })
		local function f0(v)
			return v and string.format("%.0f", v) or "-"
		end
		UI.statTable = s3:AddTable({
			Rows = 3,
			Columns = {
				{ Key = "name", Name = "Metric", Width = 1.5, Sortable = false },
				{ Key = "now", Name = "Now", Align = "Right", Mono = true, Format = f0, Color = function(_, r) return r.nowKey end, Sortable = false },
				{ Key = "avg", Name = "Avg", Align = "Right", Mono = true, Format = f0, Sortable = false },
				{ Key = "min", Name = "Min", Align = "Right", Mono = true, Format = f0, Sortable = false },
				{ Key = "max", Name = "Max", Align = "Right", Mono = true, Format = f0, Sortable = false },
				{ Key = "tail", Name = "Tail", Align = "Right", Mono = true, Format = f0, Sortable = false },
			},
		})
		local s4 = perf:AddSection({ Title = "Recent samples", Icon = "clock", Collapsible = true, Collapsed = true })
		UI.histTable = s4:AddTable({
			Rows = 6,
			Sort = { Key = "t", Desc = true },
			Columns = {
				{ Key = "t", Name = "Time", Align = "Right", Mono = true, Format = function(v) return Chiaro.fmtTime(v) end },
				{ Key = "fps", Name = "FPS", Align = "Right", Mono = true, Format = f0, Color = function(v) return fpsKey(v or 0) end },
				{ Key = "ping", Name = "Ping", Align = "Right", Mono = true, Format = f0, Color = function(v) return v and pingKey(v) or "dim" end },
				{ Key = "mem", Name = "Mem MB", Align = "Right", Mono = true, Format = f0 },
			},
		})
		local c = perf:AddSection({ Title = "Controls", Icon = "sliders-horizontal", Half = true })
		UI.pauseBtn = c:AddButtons({
			{ Name = "Pause", Icon = "pause", Callback = function()
				M.paused = not M.paused
				UI.pauseBtn[1]:SetText(M.paused and "Resume" or "Pause")
			end },
			{ Name = "Reset", Icon = "trash-2", Callback = function()
				M.fpsH, M.pingH, M.memH, M.rows = {}, {}, {}, {}
				UI.fpsChart:Clear()
				UI.pingChart:Clear()
				UI.histTable:SetRows({})
			end },
		})
		c:AddButton({ Name = "Copy report", Icon = "copy", Callback = function()
			copyNotify(UI.report(), "Performance report copied")
		end })
		UI.windowDD = c:AddDropdown({
			Name = "Chart window", Options = { "30 s", "1 min", "2 min" }, Default = "1 min", Flag = "perf.window",
			Callback = function(v)
				local pts = (v == "30 s" and 60) or (v == "1 min" and 120) or 240
				M.window = pts
				for _, pair in ipairs({ { UI.fpsChart, M.fpsH }, { UI.pingChart, M.pingH } }) do
					local ch, h = pair[1], pair[2]
					ch.n = pts
					local d = {}
					for i = math.max(1, #h - pts + 1), #h do
						d[#d + 1] = h[i]
					end
					ch.series[1].data = d
					ch.series[1].shown, ch.series[1].colShown = ch.series[1].shown, ch.series[1].colShown
					ch.dirty = true
					ch:Render()
				end
			end,
		})
		local hlp = perf:AddSection({ Title = "How to read", Icon = "info", Half = true })
		hlp:AddLabel("Hover or tap a chart to read exact values and time offset.")
		hlp:AddLabel("Tail: FPS = 1% low (worst 1% of frames); Ping = 95th percentile.")
		UI.jitter = hlp:AddStat({ Name = "Ping jitter" })
		UI.memStat = hlp:AddStat({ Name = "Memory" })
	end

	-- Aim -------------------------------------------------------------------
	step(0.46, "Aim assist")
	local aimTab = win:AddTab({ Name = "Aim", Icon = "crosshair" })
	do
		local a = aimTab:AddSection({ Title = "Aim assist", Icon = "crosshair", Half = true })
		UI.aimToggle = a:AddToggle({ Name = "Enabled", Description = "Smoothly turns the camera toward a target", Flag = "aim.enabled", Callback = function(v)
			aim.enabled = v
			if not v then
				aim.toggled = false
			end
		end })
		a:AddSegmented({ Name = "Activation", Options = { "Hold", "Toggle", "Always" }, Default = "Hold", Flag = "aim.mode", Callback = function(v)
			aim.mode = v
			aim.toggled = false
		end })
		UI.aimKey = a:AddKeybind({ Name = "Aim key", Default = Enum.UserInputType.MouseButton2, Flag = "aim.key" })
		UI.aimKey.Pressed:Connect(function()
			if aim.mode == "Toggle" and aim.enabled then
				aim.toggled = not aim.toggled
			end
		end)
		a:AddToggle({ Name = "On-screen button", Description = "Hold to aim on touch devices", Default = Chiaro.touch, Flag = "aim.button", Callback = function(v)
			aim.button = v
		end })
		UI.moveBtn = a:AddToggle({ Name = "Move button", Description = "Drag the on-screen button, then switch off" })
		UI.aimStatus = a:AddStat({ Name = "Status", Value = "Off", Mono = false })

		local t = aimTab:AddSection({ Title = "Targeting", Icon = "scan-search", Half = true })
		t:AddDropdown({ Name = "Target part", Options = { "Head", "Torso", "Root" }, Default = "Head", Flag = "aim.part", Callback = function(v)
			aim.part = v
		end })
		t:AddSlider({ Name = "FOV radius", Min = 40, Max = 600, Step = 5, Default = 160, Suffix = " px", Flag = "aim.fov", Callback = function(v)
			aim.fov = v
		end })
		t:AddToggle({ Name = "Show FOV circle", Default = true, Flag = "aim.showfov", Callback = function(v)
			aim.showFov = v
		end })
		t:AddDropdown({ Name = "FOV origin", Options = { "Center", "Cursor" }, Default = "Center", Flag = "aim.origin", Callback = function(v)
			aim.origin = v
		end })
		t:AddSlider({ Name = "Max distance", Min = 0, Max = 2000, Step = 25, Default = 500, ZeroLabel = "Unlimited", Suffix = " st", Flag = "aim.maxdist", Callback = function(v)
			aim.maxDist = v
		end })

		local f = aimTab:AddSection({ Title = "Filters", Icon = "sliders-horizontal", Half = true })
		f:AddToggle({ Name = "Team check", Description = "Skip teammates", Default = true, Flag = "aim.team", Callback = function(v)
			aim.team = v
		end })
		f:AddToggle({ Name = "Visibility check", Description = "Skip targets behind walls", Default = true, Flag = "aim.visible", Callback = function(v)
			aim.visible = v
		end })
		f:AddToggle({ Name = "Sticky target", Description = "Stay on target until it leaves the FOV", Default = true, Flag = "aim.sticky", Callback = function(v)
			aim.sticky = v
		end })
		local sm = aimTab:AddSection({ Title = "Smoothing", Icon = "wind", Half = true })
		sm:AddSlider({ Name = "Smoothness", Min = 1, Max = 30, Step = 1, Default = 8, Flag = "aim.smooth", Callback = function(v)
			aim.smooth = v
		end })
		sm:AddLabel("Uncalibrated: higher = slower, softer pull. Tune per game and sensitivity.", "dim")

		local lt = aimTab:AddSection({ Title = "Current target", Icon = "eye" })
		UI.tName = lt:AddStat({ Name = "Player", Value = "-", Mono = false })
		UI.tDist = lt:AddStat({ Name = "Distance", Value = "-" })
		UI.tHp = lt:AddBar({ Name = "Health" })
	end

	-- Profile ---------------------------------------------------------------
	step(0.58, "Profile")
	local prof = win:AddTab({ Name = "Profile", Icon = "user" })
	do
		-- the avatar card lives inside "Your profile" on the Dashboard
		local top = UI.meSec or prof:AddSection({ Title = "You", Icon = "user" })
		local keepOrder = top.order
		if UI.meSec then top.order = 1 end
		local card = top:AddCustom(196)
		local stage = new("Frame", { Size = UDim2.fromOffset(150, 190), ClipsDescendants = true, Parent = card })
		Chiaro.corner(stage, 14)
		Chiaro.bind(stage, "BackgroundColor3", "surface2")
		Chiaro.rimAccent(stage, 1.4)
		local aimg = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = "", Parent = stage })
		local R6_IDLE, R6_LOOK = "rbxassetid://180435571", "rbxassetid://180435792" -- Roblox default R6 idle pair
		local vf3 = { frame = nil, clone = nil, cam = nil, angle = 0 }
		pcall(function()
			vf3.frame = Instance.new("ViewportFrame")
			vf3.frame.BackgroundTransparency = 1
			vf3.frame.Size = UDim2.fromScale(1, 1)
			vf3.frame.Visible = false
			vf3.frame.Parent = stage
			-- animations only play inside a WorldModel
			vf3.world = Instance.new("WorldModel")
			vf3.world.Parent = vf3.frame
		end)
		local nameL = Chiaro.label(card, lp.DisplayName, 18, "text", { Position = UDim2.fromOffset(166, 8), Size = UDim2.new(1, -168, 0, 26), Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd, NoTr = true })
		local userL = Chiaro.label(card, "@" .. lp.Name, 13, "muted", { Position = UDim2.fromOffset(166, 36), Size = UDim2.new(1, -168, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, NoTr = true })
		Chiaro.label(card, "ID " .. tostring(lp.UserId), 12, "dim", { Position = UDim2.fromOffset(166, 58), Size = UDim2.new(1, -168, 0, 18), Font = Enum.Font.RobotoMono, NoTr = true })
		local avMode = "2D"
		local function showImage(kind)
			if vf3.frame then
				vf3.frame.Visible = false
			end
			aimg.Visible = true
			task.spawn(function()
				local img
				local tt = (kind == "Full body") and "AvatarThumbnail" or (kind == "Bust" and "AvatarBust" or "HeadShot")
				pcall(function()
					img = Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType[tt], Enum.ThumbnailSize.Size420x420)
				end)
				if type(img) ~= "string" or img == "" then
					local rb = (kind == "Full body") and "Avatar" or (kind == "Bust" and "AvatarBust" or "AvatarHeadShot")
					img = "rbxthumb://type=" .. rb .. "&id=" .. tostring(lp.UserId) .. "&w=420&h=420"
				end
				if avMode == kind and aimg.Parent then
					aimg.Image = img
					aimg.ImageTransparency = 1
					Chiaro.tween(aimg, { ImageTransparency = 0 }, 0.3)
				end
			end)
		end
		local function build3D()
			local ok = pcall(function()
				local ch = lp.Character
				assert(ch and vf3.frame, "no character")
				if vf3.clone then
					vf3.clone:Destroy()
				end
				ch.Archivable = true
				local clone = ch:Clone()
				local r0 = clone:FindFirstChild("HumanoidRootPart")
				for _, d in ipairs(clone:GetDescendants()) do
					if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("ForceField") then
						d:Destroy()
					elseif d:IsA("BasePart") then
						d.Anchored = d == r0
					end
				end
				clone.Parent = vf3.world
				if not vf3.cam then
					vf3.cam = Instance.new("Camera")
					vf3.cam.FieldOfView = 28
					vf3.cam.Parent = vf3.frame
					vf3.frame.CurrentCamera = vf3.cam
				end
				vf3.clone = clone
				pcall(function()
					local hum = clone:FindFirstChildOfClass("Humanoid")
					if not hum then return end
					local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
					local function load(id, looped)
						local an = Instance.new("Animation")
						an.AnimationId = id
						local t = animator:LoadAnimation(an)
						t.Looped = looped
						return t
					end
					vf3.look, vf3.lookAt = nil, nil
					if hum.RigType == Enum.HumanoidRigType.R6 then
						vf3.track = load(R6_IDLE, true)
						vf3.look, vf3.lookAt = load(R6_LOOK, false), os.clock() + 7
					else
						local f = ch:FindFirstChild("Animate") and ch.Animate:FindFirstChild("idle")
						local a1 = f and f:FindFirstChildOfClass("Animation")
						vf3.track = load((a1 and a1.AnimationId ~= "") and a1.AnimationId or "rbxassetid://507766388", true)
					end
					vf3.track:Play(0.2)
				end)
			end)
			return ok
		end
		local function setAvatarMode(kind)
			avMode = kind
			if kind == "3D" then
				aimg.Visible = false
				if build3D() then
					vf3.frame.Visible = true
				else
					avMode = "Bust"
					win:Notify({ Title = "3D preview unavailable", Text = "No character to copy right now. Showing the bust instead.", Type = "warn", Duration = 3 })
					showImage("Bust")
				end
			else
				showImage(kind)
			end
		end
		Chiaro.addTicker(function(dt)
			if win._dead then
				return false
			end
			if avMode == "3D" and vf3.lookAt and os.clock() > vf3.lookAt then
				vf3.lookAt = os.clock() + 9
				pcall(function() vf3.look:Play(0.3) end)
			end
			-- rebuild as soon as the avatar changes (new accessory, tool, respawn)
			vf3.wait = (vf3.wait or 0) + dt
			if avMode == "3D" and vf3.wait > 1.5 then
				vf3.wait = 0
				local ch = lp.Character
				if ch then
					local sig = tostring(ch)
					for _, c in ipairs(ch:GetChildren()) do sig = sig .. c.Name .. (c:IsA("Shirt") and c.ShirtTemplate or c:IsA("Pants") and c.PantsTemplate or "") end
					if sig ~= vf3.sig then
						local first = vf3.sig == nil
						vf3.sig = sig
						if not first then build3D() end
					end
				end
			end
			if avMode == "3D" and vf3.clone and vf3.cam then
				vf3.angle = vf3.angle + dt * 0.9
				pcall(function()
					local root = vf3.clone:FindFirstChild("HumanoidRootPart") or vf3.clone.PrimaryPart
					local pos = root.Position + Vector3.new(0, 0.6, 0)
					vf3.cam.CFrame = CFrame.lookAt(pos + Vector3.new(math.sin(vf3.angle) * 11, 1.2, math.cos(vf3.angle) * 11), pos)
				end)
			end
			return true
		end)
		top:AddSegmented({ Name = "Avatar view", Options = { "2D", "Bust", "Full body", "3D" }, Default = "3D", Flag = "ui.avatar3d", Callback = function(v)
			setAvatarMode(v)
		end })
		if UI.meSec then top.order = keepOrder end
		task.defer(function() if avMode == "2D" then setAvatarMode("3D") end end)
		__rvT1_1.guard("profile extras", __rvT1_1.identity, { win = win, C = Chiaro, tab = prof, lp = lp, Players = Players, card = UI.meBg or card, nameLabel = nameL, userLabel = userL, getU = function() return __rvT1_1.U end })
		pcall(function()
			lp.CharacterAdded:Connect(function()
				if avMode == "3D" then
					task.delay(1.5, function()
						if avMode == "3D" and not win._dead then
							build3D()
						end
					end)
				end
			end)
		end)

		local acc = prof:AddSection({ Title = "Account", Icon = "info", Half = true })
		local age = lp.AccountAge or 0
		acc:AddStat({ Name = "Display name", Value = lp.DisplayName, Mono = false })
		acc:AddStat({ Name = "Username", Value = lp.Name, Mono = false })
		acc:AddStat({ Name = "User ID", Value = tostring(lp.UserId) })
		acc:AddStat({ Name = "Account age", Value = string.format("%d days (%.1f y)", age, age / 365.25), Mono = false })
		local mem = "Unknown"
		pcall(function()
			mem = enumName(lp.MembershipType)
		end)
		acc:AddStat({ Name = "Membership", Value = mem, Mono = false })
		local ver = "n/a"
		pcall(function()
			ver = lp.HasVerifiedBadge and "Yes" or "No"
		end)
		acc:AddStat({ Name = "Verified badge", Value = ver, Mono = false })
		acc:AddButton({ Name = "Copy user ID", Icon = "copy", Callback = function()
			copyNotify(tostring(lp.UserId), "User ID " .. tostring(lp.UserId))
		end })

		local ch = prof:AddSection({ Title = "Character", Icon = "gamepad-2", Half = true })
		UI.cHp = ch:AddBar({ Name = "Health" })
		UI.cWs = ch:AddStat({ Name = "Walk speed" })
		UI.cJp = ch:AddStat({ Name = "Jump" })
		UI.cSp = ch:AddStat({ Name = "Speed" })
		UI.cSt = ch:AddStat({ Name = "State", Mono = false })
		UI.cPos = ch:AddStat({ Name = "Position" })

		local dv = prof:AddSection({ Title = "Device", Icon = "laptop", Half = true })
		local inputs = {}
		if UIS.TouchEnabled then
			inputs[#inputs + 1] = "Touch"
		end
		if UIS.KeyboardEnabled then
			inputs[#inputs + 1] = "Keyboard"
		end
		if UIS.MouseEnabled then
			inputs[#inputs + 1] = "Mouse"
		end
		if UIS.GamepadEnabled then
			inputs[#inputs + 1] = "Gamepad"
		end
		dv:AddStat({ Name = "Input", Value = #inputs > 0 and table.concat(inputs, " + ") or "Unknown", Mono = false })
		UI.vp = dv:AddStat({ Name = "Viewport" })
		dv:AddStat({ Name = "Locale", Value = tostring(lp.LocaleId) })
		dv:AddStat({ Name = "Executor", Value = executorName(), Mono = false })
		local q = "n/a"
		pcall(function()
			q = enumName(settings().Rendering.QualityLevel)
		end)
		dv:AddStat({ Name = "Graphics", Value = q, Mono = false })
	end

	-- Server ----------------------------------------------------------------
	step(0.7, "Server")
	local srv = win:AddTab({ Name = "Server", Icon = "server" })
	do
		local gc = srv:AddSection({ Title = "Game", Icon = "globe" })
		local card = gc:AddCustom(76)
		local cardBtn = new("TextButton", { Size = UDim2.fromScale(1, 1), Text = "", BackgroundTransparency = 0.2, ClipsDescendants = true, Parent = card })
		Chiaro.corner(cardBtn, 10)
		Chiaro.bind(cardBtn, "BackgroundColor3", "surface2")
		Chiaro.hair(cardBtn)
		cardBtn.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				Chiaro.ripple(cardBtn, i.Position.X, i.Position.Y)
			end
		end)
		local iconBox = new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(60, 60), ClipsDescendants = true, Parent = cardBtn })
		Chiaro.corner(iconBox, 9)
		Chiaro.bind(iconBox, "BackgroundColor3", "surface3")
		local iconImg = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = "", Parent = iconBox })
		local nameL = Chiaro.label(cardBtn, "loading...", 14, "text", { Position = UDim2.fromOffset(78, 10), Size = UDim2.new(1, -86, 0, 36), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Font = Enum.Font.GothamBold, NoTr = true })
		Chiaro.label(cardBtn, "Click to copy the name", 11, "dim", { Position = UDim2.fromOffset(78, 54), Size = UDim2.new(1, -86, 0, 14) })
		UI.gameCard = { name = nameL, icon = iconImg, original = nil, translated = nil, shown = "" }
		cardBtn.MouseButton1Click:Connect(function()
			if UI.gameCard.shown ~= "" then
				copyNotify(UI.gameCard.shown, UI.gameCard.shown)
			end
		end)
		gc:AddButtons({
			{ Name = "Copy name", Icon = "copy", Callback = function()
				copyNotify(UI.gameCard.original or UI.gameCard.shown, UI.gameCard.original or UI.gameCard.shown)
			end },
			{ Name = "Copy place ID", Icon = "copy", Callback = function()
				copyNotify(tostring(game.PlaceId), "Place ID " .. tostring(game.PlaceId))
			end },
		})

		local s = srv:AddSection({ Title = "Server", Icon = "globe", Half = true })
		UI.gameName = s:AddStat({ Name = "Game", Value = "loading...", Mono = false })
		s:AddStat({ Name = "Place ID", Value = tostring(game.PlaceId) })
		s:AddStat({ Name = "Universe ID", Value = tostring(game.GameId) })
		s:AddStat({ Name = "Version", Value = tostring(game.PlaceVersion) })
		local priv = false
		pcall(function()
			priv = (game.PrivateServerId ~= "")
		end)
		s:AddStat({ Name = "Private server", Value = priv and "Yes" or "No", Mono = false })
		UI.sPlayers = s:AddStat({ Name = "Players" })
		UI.sUp = s:AddStat({ Name = "Uptime" })
		local job = tostring(game.JobId)
		s:AddStat({ Name = "Job ID", Value = job == "" and "Studio" or (string.sub(job, 1, 8) .. "..") })

		local act = srv:AddSection({ Title = "Actions", Icon = "zap", Half = true })
		act:AddButton({ Name = "Copy job ID", Icon = "copy", Callback = function()
			copyNotify(tostring(game.JobId), "Job ID copied")
		end })
		act:AddButton({ Name = "Copy join script", Icon = "copy", Callback = function()
			copyNotify(string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game.Players.LocalPlayer)', game.PlaceId, tostring(game.JobId)), "Join script copied")
		end })
		act:AddButton({ Name = "Rejoin this server", Icon = "refresh-cw", Style = "primary", Callback = function()
			UI.rejoin()
		end })

		local pl = srv:AddSection({ Title = "Players", Icon = "users" })
		UI.playerTable = pl:AddTable({
			Rows = 7, Searchable = true, SearchPlaceholder = "Filter players", Sort = { Key = "name" }, Empty = "Nobody here",
			OnRow = function(row)
				copyNotify(row.name, row.name)
			end,
			Columns = {
				{ Key = "name", Name = "Player", Width = 2 },
				{ Key = "dist", Name = "Dist", Align = "Right", Mono = true, Format = function(v) return v and string.format("%.0f", v) or "-" end },
				{ Key = "hp", Name = "HP", Align = "Right", Mono = true, Format = function(v) return v and string.format("%.0f", v) or "-" end, Color = function(v) return (v and v < 30) and "bad" or "text" end },
				{ Key = "team", Name = "Team", Width = 1.2 },
			},
		})
		task.spawn(function()
			local ok, info = pcall(function()
				return Market:GetProductInfo(game.PlaceId)
			end)
			local translated = ok and info and info.Name and tostring(info.Name) or nil
			local original
			-- sourceName = the name in the game's original language. Whether the unauthenticated endpoint returns it is unverified: used only when present.
			local d = ScriptKit.httpJson("https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId))
			local g = d and type(d.data) == "table" and d.data[1]
			if type(g) == "table" then
				if type(g.sourceName) == "string" and g.sourceName ~= "" then
					original = g.sourceName
				end
				if type(g.name) == "string" and g.name ~= "" and not translated then
					translated = g.name
				end
			end
			original = original or translated
			local shown = original or "Unknown"
			if original and translated and original ~= translated then
				shown = original .. " (" .. translated .. ")"
			end
			local gcard = UI.gameCard
			gcard.original, gcard.translated, gcard.shown = original, translated, shown
			gcard.name.Text = shown
			UI.gameName:Set(shown)
			win:SetTitle(original or translated or "Chiaro")
			local icon = ok and info and info.IconImageAssetId
			if icon and icon ~= 0 then
				gcard.icon.Image = "rbxassetid://" .. tostring(icon)
			else
				gcard.icon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150"
			end
		end)
	end
	function UI.rejoin()
		win:Notify({ Title = "Rejoining", Text = "Teleporting to this server...", Duration = 3 })
		local ok = pcall(function()
			Teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
		end)
		if not ok then
			pcall(function()
				Teleport:Teleport(game.PlaceId, lp)
			end)
		end
	end

	-- Visuals: atmosphere presets, camera, crosshair -----------------------
	step(0.74, "Visuals")
	local visTab = win:AddTab({ Name = "Visuals", Icon = "wand-sparkles" })
	local fAtmos = visTab:AddFolder({ Name = "Atmosphere", Icon = "sparkles", Description = "Color grading, presets, time of day" })
	local fCam = visTab:AddFolder({ Name = "Camera", Icon = "eye", Description = "Field of view and hold-to-zoom" })
	local fXh = visTab:AddFolder({ Name = "Crosshair", Icon = "crosshair", Description = "Design your own crosshair" })
	local XH = { on = false, style = "Plus", size = 10, gap = 5, th = 2, dotSize = 4, ringR = 14, outline = true, mode = "Accent", color = Color3.fromRGB(255, 255, 255), spin = false, spinSpeed = 60, pulse = false, alpha = 0 }
	do
		local Lighting = game:GetService("Lighting")
		local WHITE = Color3.new(1, 1, 1)
		local function C3(r, g, b)
			return Color3.fromRGB(r, g, b)
		end
		-- design values, not calibrated against any particular game's lighting
		local NEUTRAL = { tint = WHITE, sat = 0, con = 0, bri = 0, bloom = 0, bsize = 24, bthr = 1, rays = 0, expo = 0, dof = 0 }
		local PRESETS = {
			Off = NEUTRAL,
			Cinematic = { tint = C3(255, 240, 224), sat = -0.12, con = 0.18, bri = -0.02, bloom = 0.35, bsize = 28, bthr = 1.1, rays = 0.08, expo = -0.1, dof = 0.25 },
			["Neon Night"] = { tint = C3(205, 176, 255), sat = 0.35, con = 0.22, bri = -0.03, bloom = 0.9, bsize = 40, bthr = 0.8, rays = 0, expo = 0.1, dof = 0 },
			["Golden Hour"] = { tint = C3(255, 214, 160), sat = 0.18, con = 0.1, bri = 0.02, bloom = 0.5, bsize = 30, bthr = 1, rays = 0.22, expo = 0.1, dof = 0 },
			Noir = { tint = C3(236, 236, 246), sat = -1, con = 0.3, bri = -0.04, bloom = 0.2, bsize = 20, bthr = 1.2, rays = 0, expo = -0.05, dof = 0.2 },
			Dreamy = { tint = C3(255, 226, 246), sat = 0.15, con = -0.05, bri = 0.05, bloom = 1.1, bsize = 56, bthr = 0.7, rays = 0.15, expo = 0.15, dof = 0.15 },
			Vivid = { tint = WHITE, sat = 0.45, con = 0.15, bri = 0, bloom = 0.25, bsize = 24, bthr = 1, rays = 0.05, expo = 0, dof = 0 },
			Frost = { tint = C3(200, 226, 255), sat = -0.05, con = 0.1, bri = 0, bloom = 0.4, bsize = 30, bthr = 1, rays = 0.1, expo = 0, dof = 0 },
		}
		local PRESET_ORDER = { "Off", "Cinematic", "Neon Night", "Golden Hour", "Noir", "Dreamy", "Vivid", "Frost" }
		local V = { vals = {}, active = false, fx = nil, orig = nil, clockOn = false, clock = 14 }
		for k, v in pairs(NEUTRAL) do
			V.vals[k] = v
		end
		local sliders = {}

		local function ensure()
			if V.fx then
				return true
			end
			local ok = pcall(function()
				V.orig = { expo = Lighting.ExposureCompensation or 0, clock = Lighting.ClockTime or 14 }
				V.fx = {
					cc = new("ColorCorrectionEffect", { Name = "ChiaroCC", Enabled = false, Parent = Lighting }),
					bloom = new("BloomEffect", { Name = "ChiaroBloom", Enabled = false, Intensity = 0, Parent = Lighting }),
					rays = new("SunRaysEffect", { Name = "ChiaroRays", Enabled = false, Intensity = 0, Spread = 0.6, Parent = Lighting }),
					dof = new("DepthOfFieldEffect", { Name = "ChiaroDof", Enabled = false, FarIntensity = 0, NearIntensity = 0, FocusDistance = 28, InFocusRadius = 34, Parent = Lighting }),
				}
			end)
			if not ok then
				V.fx = nil
			end
			return ok
		end
		local function apply(dur)
			if not ensure() then
				win:Notify({ Title = "Visuals", Text = "Lighting effects are not available here.", Type = "warn" })
				return
			end
			local v, on, fx = V.vals, V.active, V.fx
			local T = dur or 0.8
			if on then
				for _, e in pairs(fx) do
					e.Enabled = true
				end
			end
			Chiaro.tween(fx.cc, { Saturation = on and v.sat or 0, Contrast = on and v.con or 0, Brightness = on and v.bri or 0, TintColor = on and v.tint or WHITE }, T)
			Chiaro.tween(fx.bloom, { Intensity = on and v.bloom or 0, Size = on and v.bsize or 24, Threshold = on and v.bthr or 1 }, T)
			Chiaro.tween(fx.rays, { Intensity = on and v.rays or 0 }, T)
			Chiaro.tween(fx.dof, { FarIntensity = on and v.dof or 0 }, T)
			Chiaro.tween(Lighting, { ExposureCompensation = V.orig.expo + (on and v.expo or 0) }, T)
			if V.clockOn then
				Chiaro.tween(Lighting, { ClockTime = V.clock }, T)
			end
			if not on then
				task.delay(T + 0.1, function()
					if not V.active and V.fx then
						for _, e in pairs(V.fx) do
							e.Enabled = false
						end
					end
				end)
			end
		end
		local function restore()
			if V.fx then
				for _, e in pairs(V.fx) do
					pcall(function()
						e:Destroy()
					end)
				end
				V.fx = nil
			end
			if V.orig then
				pcall(function()
					Lighting.ExposureCompensation = V.orig.expo
					if V.clockOn then
						Lighting.ClockTime = V.orig.clock
					end
				end)
			end
		end
		UI.visuals = V

		local at = fAtmos:AddSection({ Title = "Atmosphere", Icon = "sparkles" })
		local master = at:AddToggle({ Name = "Atmosphere", Description = "Color grading, bloom and depth blur, eased in smoothly", Flag = "vis.on", Callback = function(v)
			V.active = v
			apply(0.9)
		end })
		local presetDD
		local function setSliders()
			local sv = V.vals
			for key, sl in pairs(sliders) do
				sl:Set(sv[key], true)
			end
		end
		presetDD = at:AddDropdown({ Name = "Preset", Options = PRESET_ORDER, Default = "Off", Flag = "vis.preset", Callback = function(name)
			local pr = PRESETS[name]
			if not pr then
				return
			end
			for k, v in pairs(pr) do
				V.vals[k] = v
			end
			setSliders()
			if UI.tintPicker then
				UI.tintPicker:Set(V.vals.tint, true)
			end
			if name ~= "Off" and not V.active then
				master:Set(true, true)
				V.active = true
			end
			apply(0.9)
		end })
		local function sl(key, name, min, max, step)
			sliders[key] = at:AddSlider({ Name = name, Min = min, Max = max, Step = step, Default = NEUTRAL[key], Flag = "vis." .. key, Callback = function(v)
				V.vals[key] = v
				if V.active then
					apply(0.25)
				end
			end })
		end
		sl("sat", "Saturation", -1, 1, 0.05)
		sl("con", "Contrast", -0.5, 1, 0.05)
		sl("bri", "Brightness", -0.5, 0.5, 0.02)
		sl("bloom", "Bloom", 0, 2, 0.05)
		sl("rays", "Sun rays", 0, 1, 0.02)
		sl("dof", "Depth blur", 0, 1, 0.05)
		sl("expo", "Exposure", -2, 2, 0.1)
		UI.tintPicker = at:AddColorPicker({ Name = "Tint", Default = WHITE, Flag = "vis.tint", Callback = function(c)
			V.vals.tint = c
			if V.active then
				apply(0.25)
			end
		end })
		local tm = fAtmos:AddSection({ Title = "Time of day", Icon = "sun", Half = true })
		tm:AddToggle({ Name = "Control time", Flag = "vis.clockon", Callback = function(v)
			V.clockOn = v
			if v then
				ensure()
				Chiaro.tween(Lighting, { ClockTime = V.clock }, 0.8)
			elseif V.orig then
				Chiaro.tween(Lighting, { ClockTime = V.orig.clock }, 0.8)
			end
		end })
		tm:AddSlider({ Name = "Clock", Min = 0, Max = 24, Step = 0.25, Default = 14, Flag = "vis.clock", Callback = function(v)
			V.clock = v
			if V.clockOn then
				Chiaro.tween(Lighting, { ClockTime = v }, 0.35)
			end
		end })

		-- camera: FOV + smooth hold-to-zoom
		local cam = { lock = false, fov = 70, zoom = 30, hold = false }
		local cs = fCam:AddSection({ Title = "Camera", Icon = "eye", Half = true })
		cs:AddToggle({ Name = "Custom FOV", Flag = "vis.fovlock", Callback = function(v)
			cam.lock = v
		end })
		cs:AddSlider({ Name = "Field of view", Min = 30, Max = 120, Step = 1, Default = 70, Suffix = "°", Flag = "vis.fov", Callback = function(v)
			cam.fov = v
		end })
		cs:AddSlider({ Name = "Zoom FOV", Min = 10, Max = 60, Step = 1, Default = 30, Suffix = "°", Flag = "vis.zoomfov", Callback = function(v)
			cam.zoom = v
		end })
		local zk = cs:AddKeybind({ Name = "Hold to zoom", Default = Enum.KeyCode.Z, Flag = "vis.zoomkey" })
		zk.Pressed:Connect(function()
			cam.hold = true
		end)
		zk.Released:Connect(function()
			cam.hold = false
		end)
		Chiaro.addTicker(function(dt)
			if win._dead then
				restore()
				local c0 = workspace.CurrentCamera
				if c0 and cam.driven then
					c0.FieldOfView = cam.orig or 70
				end
				return false
			end
			local c = workspace.CurrentCamera
			if not c then
				return true
			end
			local target = cam.hold and cam.zoom or (cam.lock and cam.fov or nil)
			if target then
				if not cam.driven then
					cam.orig, cam.cur, cam.driven = c.FieldOfView, c.FieldOfView, true
				end
				cam.cur = cam.cur + (target - cam.cur) * (1 - math.exp(-12 * dt))
				c.FieldOfView = cam.cur
			elseif cam.driven then
				cam.cur = cam.cur + (cam.orig - cam.cur) * (1 - math.exp(-12 * dt))
				c.FieldOfView = cam.cur
				if math.abs(cam.cur - cam.orig) < 0.05 then
					c.FieldOfView = cam.orig
					cam.driven = false
				end
			end
			return true
		end)
		UI.cam = cam
	end

	-- Crosshair designer
	do
		local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
		local xf = new("Frame", { Name = "Crosshair", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(160, 160), BackgroundTransparency = 1, Visible = false, ZIndex = 4, Parent = win.gui })
		local arms = {}
		local function part(round)
			local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, Parent = xf })
			if round then
				Chiaro.corner(f, 100)
			end
			local g = Chiaro.accentGrad(f, 0)
			local st = new("UIStroke", { Thickness = 1, Color = BLACK, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
			return { f = f, g = g, st = st }
		end
		for i = 1, 4 do
			arms[i] = part(false)
		end
		local dotP = part(true)
		local ring = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = xf })
		Chiaro.corner(ring, 100)
		local ringSt = new("UIStroke", { Thickness = 2, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring })
		local ringG = Chiaro.accentGrad(ringSt, 0)
		local dirs = { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } }
		local gapNow = XH.gap
		local function layout()
			local st = XH.style
			local armsOn = st == "Plus" or st == "X" or st == "Plus + Dot"
			local dotOn = st == "Dot" or st == "Plus + Dot" or st == "Ring + Dot"
			local ringOn = st == "Ring" or st == "Ring + Dot"
			for i, a in ipairs(arms) do
				a.f.Visible = armsOn
				local horizontal = i % 2 == 0
				a.f.Size = horizontal and UDim2.fromOffset(XH.size, XH.th) or UDim2.fromOffset(XH.th, XH.size)
				local off = gapNow + XH.size / 2
				a.f.Position = UDim2.new(0.5, dirs[i][1] * off, 0.5, dirs[i][2] * off)
				a.st.Enabled = XH.outline
			end
			dotP.f.Visible = dotOn
			dotP.f.Size = UDim2.fromOffset(XH.dotSize, XH.dotSize)
			dotP.f.Position = UDim2.fromScale(0.5, 0.5)
			dotP.st.Enabled = XH.outline
			ring.Visible = ringOn
			ring.Size = UDim2.fromOffset(XH.ringR * 2, XH.ringR * 2)
			ringSt.Thickness = XH.th
			xf.Visible = XH.on
		end
		local function paint()
			local accent = XH.mode == "Accent"
			for _, p in ipairs({ arms[1], arms[2], arms[3], arms[4], dotP }) do
				p.g.Enabled = accent
				p.f.BackgroundTransparency = XH.alpha
				if XH.mode == "Solid" then
					p.f.BackgroundColor3 = XH.color
				elseif accent then
					p.f.BackgroundColor3 = WHITE
				end
			end
			ringG.Enabled = accent
			ringSt.Transparency = XH.alpha
			if XH.mode == "Solid" then
				ringSt.Color = XH.color
			elseif accent then
				ringSt.Color = WHITE
			end
		end
		local function refresh()
			gapNow = XH.gap
			layout()
			paint()
		end
		local spinA, tt = 0, 0
		Chiaro.addTicker(function(dt)
			if xf.Parent == nil then
				return false
			end
			if not XH.on then
				return true
			end
			tt = tt + dt
			if XH.spin then
				spinA = (spinA + dt * XH.spinSpeed) % 360
			end
			xf.Rotation = (XH.style == "X" and 45 or 0) + spinA
			if XH.pulse then
				gapNow = XH.gap + 3 + 3 * math.sin(tt * 4)
				layout()
			end
			if XH.mode == "Rainbow" then
				local c = Color3.fromHSV((tt * 0.2) % 1, 0.85, 1)
				for _, p in ipairs({ arms[1], arms[2], arms[3], arms[4], dotP }) do
					p.g.Enabled = false
					p.f.BackgroundColor3 = c
				end
				ringG.Enabled = false
				ringSt.Color = c
			end
			return true
		end)
		UI.xhair = xf
		local cx = fXh:AddSection({ Title = "Crosshair designer", Icon = "crosshair" })
		local function opt(o2, key)
			o2.Callback = function(v)
				XH[key] = v
				refresh()
			end
			return o2
		end
		cx:AddToggle(opt({ Name = "Show crosshair", Flag = "xh.on" }, "on"))
		cx:AddDropdown(opt({ Name = "Style", Options = { "Plus", "X", "Dot", "Ring", "Plus + Dot", "Ring + Dot" }, Default = "Plus", Flag = "xh.style" }, "style"))
		cx:AddSegmented(opt({ Name = "Color mode", Options = { "Accent", "Solid", "Rainbow" }, Default = "Accent", Flag = "xh.mode" }, "mode"))
		cx:AddColorPicker(opt({ Name = "Solid color", Default = XH.color, Flag = "xh.color" }, "color"))
		cx:AddSlider(opt({ Name = "Arm length", Min = 2, Max = 40, Step = 1, Default = 10, Flag = "xh.size" }, "size"))
		cx:AddSlider(opt({ Name = "Gap", Min = 0, Max = 30, Step = 1, Default = 5, Flag = "xh.gap" }, "gap"))
		cx:AddSlider(opt({ Name = "Thickness", Min = 1, Max = 6, Step = 0.5, Default = 2, Flag = "xh.th" }, "th"))
		cx:AddSlider(opt({ Name = "Dot size", Min = 2, Max = 12, Step = 1, Default = 4, Flag = "xh.dot" }, "dotSize"))
		cx:AddSlider(opt({ Name = "Ring radius", Min = 6, Max = 60, Step = 1, Default = 14, Flag = "xh.ring" }, "ringR"))
		cx:AddSlider(opt({ Name = "Transparency", Min = 0, Max = 0.8, Step = 0.05, Default = 0, Flag = "xh.alpha" }, "alpha"))
		cx:AddToggle(opt({ Name = "Outline", Default = true, Flag = "xh.outline" }, "outline"))
		cx:AddToggle(opt({ Name = "Spin", Flag = "xh.spin" }, "spin"))
		cx:AddSlider(opt({ Name = "Spin speed", Min = 10, Max = 360, Step = 10, Default = 60, Suffix = "°/s", Flag = "xh.spinspeed" }, "spinSpeed"))
		cx:AddToggle(opt({ Name = "Pulse", Description = "Gap breathes in and out", Flag = "xh.pulse" }, "pulse"))
		refresh()
	end

	-- Colors ----------------------------------------------------------------
	step(0.82, "Colors")
	local fovCfg = { follow = true, color = Color3.fromRGB(255, 255, 255) }
	local fovStroke, fovGrad
	local function applyFov()
		if fovStroke then
			fovGrad.Enabled = fovCfg.follow
			fovStroke.Color = fovCfg.color
		end
	end
	local colTab = win:AddTab({ Name = "Theme", Icon = "palette" })
	do
		local g = colTab:AddSection({ Title = "Accent gradient", Icon = "sparkles" })
		UI.accentEd = g:AddGradientEditor({ Flag = "ui.accent", Live = true })
		g:AddSlider({ Name = "Calm colors", Description = "Pulls the gradient towards one hue (less busy UI)", Min = 0, Max = 1, Step = 0.05, Default = 0.6, Flag = "ui.calm", Callback = function(v)
			Chiaro.custom.calm = v
			Chiaro.applyTheme()
		end })
		g:AddToggle({ Name = "Animate gradient", Description = "Colors slowly flow along the gradient", Default = false, Flag = "ui.anim", Callback = function(v)
			Chiaro.custom.anim = v
			Chiaro.applyTheme()
		end })
		g:AddSlider({ Name = "Flow speed", Min = 0.02, Max = 0.5, Step = 0.02, Default = 0.12, Flag = "ui.flow", Callback = function(v)
			Chiaro.custom.speed = v
		end })
		do
			local it = colTab:AddSection({ Title = "Intro", Icon = "image" })
			it.frame.LayoutOrder = -2
			local cur = { "Classic", "", "" }
			pcall(function() if isfile and isfile("RenVersal/intro.txt") then cur = string.split(readfile("RenVersal/intro.txt"), "\n") end end)
			local function keep()
				pcall(function()
					if makefolder then pcall(makefolder, "RenVersal") end
					writefile("RenVersal/intro.txt", table.concat({ cur[1] or "Classic", cur[2] or "", cur[3] or "" }, "\n"))
				end)
			end
			it:AddDropdown({ Name = "Intro style", Description = "Used the next time the script runs", Options = { "Classic", "Train", "Road", "Space", "Picture", "Off" }, Default = cur[1], Callback = function(v) cur[1] = v keep() end })
			local pic = it:AddInput({ Name = "Intro picture", Placeholder = "asset id or https link (png, jpg)" })
			local grid = it:AddInput({ Name = "Picture grid", Placeholder = "sprite sheet only: 7x7x48@12", Default = cur[3] })
			it:AddButtons({ { Name = "Save picture", Icon = "check", Callback = function()
				task.spawn(function()
					local src = tostring(pic.Value or ""):match("^%s*(.-)%s*$")
					cur[3] = tostring(grid.Value or "")
					if src:match("^%d+$") then cur[2] = "rbxassetid://" .. src
					elseif src:find("^https://") then
						local body = __rvT1_1.TRfetch(src)
						local ext = body and (body:sub(2, 4) == "PNG" and "png" or (body:sub(1, 2) == "\255\216" and "jpg"))
						if not (ext and writefile) then return win:Notify({ Title = "Intro", Text = "Need a direct PNG or JPG link", Type = "bad" }) end
						if makefolder then pcall(makefolder, "RenVersal") end
						writefile("RenVersal/intro_pic." .. ext, body)
						cur[2] = "RenVersal/intro_pic." .. ext
					end
					keep()
					win:Notify({ Title = "Intro", Text = "Saved. Pick the Picture style to use it.", Type = "good" })
				end)
			end } })
			it:AddButtons({ { Name = "Play intro", Icon = "play", Callback = function()
				local play = __rvT1_1.introPreview
				if not (play and play(cur[1], cur[2], cur[3])) then
					win:Notify({ Title = "Intro", Text = "Choose Train, Road, Space or Picture to test it. Classic only plays at startup.", Type = "bad" })
				end
			end } })
		end
		local bgs = colTab:AddSection({ Title = "Custom background", Icon = "image" })
		bgs.frame.LayoutOrder = -3
		bgs:AddDropdown({ Name = "Effect", Options = Chiaro.BackgroundStyles, Default = "None", Flag = "ui.bgfx", Callback = function(v)
			win:SetBackgroundStyle(v)
		end })
		bgs:AddSlider({ Name = "Effect speed", Min = 0.3, Max = 2.5, Step = 0.1, Default = 1, Suffix = "x", Flag = "ui.bgspeed", Callback = function(v)
			win:SetBackgroundLook({ speed = v })
		end })
		local bgIn = bgs:AddInput({ Name = "Image", Placeholder = "asset id or link (png, jpg, gif)", Flag = "ui.bgsrc" })
		local bgGrid = bgs:AddInput({ Name = "Sprite grid", Placeholder = "only for sprite sheets: 7x7x48@12", Flag = "ui.bggrid" })
		local anim
		local function applyBg(src)
			task.spawn(function()
				anim = anim or __rvT1_1.backdrop(win.bgLayer, { z = 1, radius = 14, gif = function() return __rvT1_1.gifLib end })
				win.bgDim.ZIndex = 2
				anim.clear()
				src = tostring(src or "")
				if src:lower():find("%.gif") or __rvT1_1.sheetGrid(bgGrid.Value) then
					win:SetBackground(nil)
					anim.set(src, bgGrid.Value, function(ok, why)
						win:Notify({ Title = ok and "Background set" or "Background failed", Text = ok and "Animated background applied." or tostring(why), Type = ok and "good" or "bad" })
					end)
					return
				end
				local ok, err = win:SetBackground(src)
				if src and src ~= "" then
					win:Notify({ Title = ok and "Background set" or "Background failed", Text = ok and "Custom image applied." or tostring(err), Type = ok and "good" or "bad" })
				end
			end)
		end
		bgIn.Changed:Connect(function(v)
			applyBg(v)
		end)
		bgs:AddButtons({
			{ Name = "Apply", Icon = "check", Style = "primary", Callback = function()
				applyBg(bgIn.Value)
			end },
			{ Name = "Clear", Icon = "x", Callback = function()
				bgIn:Set("", true)
				win:SetBackground(nil)
			end },
		})
		bgs:AddSegmented({ Name = "Fit", Options = Chiaro.BackgroundFits, Default = "Fill", Flag = "ui.bgfit", Callback = function(v)
			win:SetBackgroundLook({ fit = v })
		end })
		bgs:AddSlider({ Name = "Image opacity", Min = 10, Max = 100, Step = 5, Default = 60, Suffix = "%", Flag = "ui.bgvis", Callback = function(v)
			win:SetBackgroundLook({ visible = v / 100 })
		end })
		bgs:AddSlider({ Name = "Image dim", Min = 0, Max = 90, Step = 5, Default = 30, Suffix = "%", Flag = "ui.bgdim", Callback = function(v)
			win:SetBackgroundLook({ dim = v / 100 })
		end })
		local fx = colTab:AddSection({ Title = "Effects", Icon = "sparkles", Half = true })
		fx:AddToggle({ Name = "Accent border", Description = "Rotating gradient rim", Default = true, Flag = "ui.rim", Callback = function(v)
			win:SetAccentBorder(v)
		end })
		fx:AddToggle({ Name = "Floating particles", Default = false, Flag = "ui.particles", Callback = function(v)
			win:SetParticles(v)
		end })
		local fv = colTab:AddSection({ Title = "Aim FOV ring", Icon = "crosshair", Half = true })
		fv:AddToggle({ Name = "Follow accent", Default = true, Flag = "ui.fovfollow", Callback = function(v)
			fovCfg.follow = v
			applyFov()
		end })
		fv:AddColorPicker({ Name = "Ring color", Default = fovCfg.color, Flag = "ui.fovcolor", Callback = function(c)
			fovCfg.color = c
			applyFov()
		end })
	end

	-- Settings --------------------------------------------------------------
	step(0.9, "Settings")
	------------------------------------------------------------ holiday themes (automatic by calendar)
	local Holiday = { active = nil, answered = {} }
	UI.Holiday = Holiday
	do
		local hfile = win.configDir .. "/holiday.json"
		local function fs()
			return type(writefile) == "function" and type(readfile) == "function"
		end
		pcall(function()
			if fs() and isfile and isfile(hfile) then
				local d = S.Http:JSONDecode(readfile(hfile))
				if type(d) == "table" and type(d.answered) == "table" then
					Holiday.answered = d.answered
				end
			end
		end)
		local function persist()
			if fs() then
				pcall(function()
					if makefolder and isfolder and not isfolder(win.configDir) then
						makefolder(win.configDir)
					end
					writefile(hfile, S.Http:JSONEncode({ answered = Holiday.answered }))
				end)
			end
		end
		local function flagVal(name, default)
			local f = win.flags[name]
			if f then
				local ok, v = pcall(f.Get, f)
				if ok and v ~= nil then
					return v
				end
			end
			return default
		end
		function Holiday.apply(h)
			Holiday.active = h
			win:SetTheme(h.theme)
			if h.bg then
				win:SetBackgroundStyle(h.bg)
			end
		end
		function Holiday.revert()
			Holiday.active = nil
			win:SetTheme(flagVal("ui.theme", "Slate"))
			win:SetBackgroundStyle(flagVal("ui.bgfx", "None"))
		end
		--- called once after the saved config is loaded
		function Holiday.autostart()
			if not flagVal("ui.autoholiday", true) then
				return
			end
			local h, key = Chiaro.currentHoliday()
			if not h then
				return
			end
			local ans = Holiday.answered[key]
			if ans == "no" then
				return
			end
			Holiday.apply(h)
			if ans == "yes" then
				return
			end
			task.delay(2.2, function()
				if win._dead or Holiday.active ~= h then
					return
				end
				win:Ask({ Title = "It's " .. h.name .. "!", Text = "Wanna keep the " .. h.name .. " theme?", Yes = "Sure", No = "Nah", NoTr = false, Callback = function(yes)
					Holiday.answered[key] = yes and "yes" or "no"
					persist()
					if not yes and Holiday.active == h then
						Holiday.revert()
					end
				end })
			end)
		end
	end

	step(0.9, "Effects, scripts")
	UI.vfx = VfxKit.build(win, Chiaro, { copyNotify = copyNotify })
	UI.scripts = ScriptKit.build(win, Chiaro, { copyNotify = copyNotify, gameName = function()
		local g = UI.gameCard
		return g and (g.translated or g.original) or nil
	end })
	UI.ScriptKit = ScriptKit
	UI.studio = StudioKit.build(win, Chiaro, { copyNotify = copyNotify })

	-- ---------- Feedback tab: one message per day ----------
	;(function()
		local COOL = 86400
		local tab = win:AddTab({ Name = "Feedback", Icon = "message-circle" })
		local sec = tab:AddSection({ Title = "Suggestion and feedback", Icon = "message-circle" })
		sec:AddLabel("Sent to the creator on Discord. One message every 24 hours.", "muted")
		local kinds = { "Suggestion", "Bug", "Feedback" }
		local tint = { Color3.fromRGB(66, 230, 190), Color3.fromRGB(255, 116, 92), Color3.fromRGB(245, 200, 96) }
		local kind, chips = 1, {}
		local row = sec:AddCustom(34)
		local box = Instance.new("TextBox")
		local function paintKind()
			for i, b in ipairs(chips) do
				b.BackgroundTransparency = i == kind and 0 or 0.85
				b.TextColor3 = i == kind and Color3.fromRGB(14, 16, 20) or tint[i]
			end
		end
		for i, name in ipairs(kinds) do
			local b = Instance.new("TextButton")
			b.Position, b.Size = UDim2.new((i - 1) / 3, 3, 0, 2), UDim2.new(1 / 3, -6, 0, 30)
			b.BackgroundColor3, b.BorderSizePixel, b.AutoButtonColor = tint[i], 0, false
			b.Text, b.Font, b.TextSize = name, Enum.Font.GothamBold, 12
			Chiaro.corner(b, 10)
			b.Parent = row
			chips[i] = b
			b.Activated:Connect(function() kind = i paintKind() end)
		end
		paintKind()
		local area = sec:AddCustom(128)
		box.Position, box.Size = UDim2.fromOffset(3, 0), UDim2.new(1, -6, 1, -4)
		box.Text, box.PlaceholderText = "", "Write your idea or describe the problem..."
		box.MultiLine, box.TextWrapped, box.ClearTextOnFocus = true, true, false
		box.TextXAlignment, box.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
		box.Font, box.TextSize, box.BorderSizePixel = Enum.Font.Gotham, 13, 0
		Chiaro.corner(box, 10)
		Chiaro.bind(box, "BackgroundColor3", "surface")
		Chiaro.bind(box, "TextColor3", "text")
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 8)
		pad.Parent = box
		box.Parent = area
		local count = sec:AddLabel("0 / 900", "muted")
		box:GetPropertyChangedSignal("Text"):Connect(function()
			if #box.Text > 900 then box.Text = box.Text:sub(1, 900) return end
			count:Set(#box.Text .. " / 900")
		end)
		U.fbTab = tab
		local status, busy
		local function left() return math.max(0, COOL - (os.time() - (tonumber(state.fbLast) or 0))) end
		local function waitText(s)
			return string.format("Next message in %02d:%02d:%02d", s // 3600, s % 3600 // 60, s % 60)
		end
		local function send(given, done)
			local function say(t, sent) status:Set(t) if done then done(sent, t) end end
			if busy then return end
			if left() > 0 then
				if done then done(false, waitText(left())) else win:Notify({ Title = "Feedback", Text = waitText(left()), Type = "warn", Duration = 2 }) end
				return
			end
			local msg = ((type(given) == "string" and given or box.Text):gsub("^%s+", "")):gsub("%s+$", "")
			if #msg < 8 then say("Write at least 8 characters.") return end
			busy = true
			status:Set("Sending...")
			task.spawn(function()
				local ran, err = pcall(function()
					local uid = game:GetService("Players").LocalPlayer.UserId
					-- the database remembers the last send too, so deleting local files does not reset the wait
					local prev = U.fb and U.fb("GET", "fbcd/" .. uid)
					if type(prev) == "table" and type(prev.t) == "number" then
						local rest = COOL - math.floor((U.serverNow() - prev.t) / 1000)
						if rest > 0 then
							state.fbLast = os.time() - (COOL - rest)
							saveSoon()
							error(waitText(rest), 0)
						end
					end
					local ok, why = __rvT1_1.sendFeedback(type(given) == "string" and (U.fbCat or "Suggestion") or kinds[kind], msg, true)
					if not ok then error(tostring(why), 0) end
					if U.fb then U.fb("PUT", "fbcd/" .. uid, { t = { [".sv"] = "timestamp" } }) end
					state.fbLast = os.time()
					saveSoon()
					if type(given) ~= "string" then box.Text = "" end
				end)
				busy = false
				say(ran and "Sent. Thank you!" or tostring(err), ran)
			end)
		end
		U.fbSend = send
		sec:AddButtons({ { Name = "Send", Icon = "check", Callback = function() send() end } })
		status = sec:AddLabel("", "text")
		task.spawn(function()
			local was = false
			while not win._dead do
				local s = left()
				if s > 0 and not busy then status:Set(waitText(s)) was = true
				elseif was and s == 0 then status:Set("You can send a message now.") was = false end
				task.wait(1)
			end
		end)
	end)()

	-- ---------- What's new: shown once after each update ----------
	local showNews
	;(function()
		local NEWS = {
			"No fall keeps your normal fall speed",
			"Tab usage counts all time",
			"New 30 second intro video",
		}
		local shown
		showNews = function()
			if shown then shown:Destroy() shown = nil end
			local function make(class, props, parent)
				local o = Instance.new(class)
				for k, v in pairs(props) do o[k] = v end
				o.Parent = parent
				return o
			end
			local sg = tagged("ScreenGui")
			sg.Name, sg.DisplayOrder, sg.ResetOnSpawn, sg.IgnoreGuiInset = ".rvNews", 2147482300, false, true
			sg.Parent = (gethui and gethui()) or game:GetService("CoreGui")
			shown = sg
			win.maid:Add(sg)
			local card = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(300, 204), BackgroundColor3 = Color3.fromRGB(13, 15, 18), BorderSizePixel = 0, Active = true }, sg)
			make("UICorner", { CornerRadius = UDim.new(0, 24) }, card)
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
			make("UIScale", { Scale = vp and math.min(1, (vp.Y - 24) / 204, (vp.X - 24) / 300) or 1 }, card)
			local st = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1 }, card)
			__rvT1_1.spinStroke(st)
			make("TextLabel", { Position = UDim2.fromOffset(22, 16), Size = UDim2.new(1, -44, 0, 24), BackgroundTransparency = 1, Text = "What's new in " .. tostring(CONFIG.VERSION), Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left }, card)
			for i, text in ipairs(NEWS) do
				local y = 52 + (i - 1) * 30
				local dot = make("Frame", { Position = UDim2.fromOffset(22, y + 7), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, card)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
				make("TextLabel", { Position = UDim2.fromOffset(40, y), Size = UDim2.new(1, -56, 0, 24), BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Color3.fromRGB(220, 224, 230), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, card)
			end
			local ok = make("TextButton", { Position = UDim2.new(0, 22, 1, -50), Size = UDim2.new(1, -44, 0, 34), BackgroundColor3 = Color3.new(1, 1, 1), Text = "Got it", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.fromRGB(13, 15, 18) }, card)
			make("UICorner", { CornerRadius = UDim.new(0, 12) }, ok)
			ok.Activated:Connect(function()
				state.newsSeen = CONFIG.VERSION
				saveSoon()
				sg:Destroy()
				shown = nil
			end)
		end
		-- asks for ideas at start and then every 30 minutes, until switched off
		local asked
		local function ask()
			if state.chalOff or asked or shown or win._dead then return end
			local function make(class, props, parent)
				local o = Instance.new(class)
				for k, v in pairs(props) do o[k] = v end
				o.Parent = parent
				return o
			end
			local sg = tagged("ScreenGui")
			sg.Name, sg.DisplayOrder, sg.ResetOnSpawn, sg.IgnoreGuiInset = ".rvAsk", 2147482301, false, true
			sg.Parent = (gethui and gethui()) or game:GetService("CoreGui")
			asked = sg
			win.maid:Add(sg)
			local card = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 232), BackgroundColor3 = Color3.fromRGB(13, 15, 18), BorderSizePixel = 0, Active = true }, sg)
			make("UICorner", { CornerRadius = UDim.new(0, 24) }, card)
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
			make("UIScale", { Scale = vp and math.min(1, (vp.Y - 24) / 232, (vp.X - 24) / 320) or 1 }, card)
			local st = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1 }, card)
			__rvT1_1.spinStroke(st)
			make("TextLabel", { Position = UDim2.fromOffset(20, 14), Size = UDim2.new(1, -40, 0, 22), BackgroundTransparency = 1, Text = "Idea challenge", Font = Enum.Font.GothamBlack, TextSize = 17, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left }, card)
			make("TextLabel", { Position = UDim2.fromOffset(20, 40), Size = UDim2.new(1, -40, 0, 34), BackgroundTransparency = 1, Text = "Name one feature or command RenVersal does not have yet. Universal only, it must work in any game.", Font = Enum.Font.GothamMedium, TextSize = 12, TextWrapped = true, TextColor3 = Color3.fromRGB(172, 180, 192), TextXAlignment = Enum.TextXAlignment.Left }, card)
			local box = make("TextBox", { Position = UDim2.fromOffset(20, 80), Size = UDim2.new(1, -40, 0, 58), BackgroundColor3 = Color3.fromRGB(26, 29, 36), Text = "", PlaceholderText = "Example: a command that does...", ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), PlaceholderColor3 = Color3.fromRGB(116, 124, 138), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, BorderSizePixel = 0 }, card)
			make("UICorner", { CornerRadius = UDim.new(0, 12) }, box)
			make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8) }, box)
			local note = make("TextLabel", { Position = UDim2.fromOffset(20, 142), Size = UDim2.new(1, -40, 0, 14), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Color3.fromRGB(232, 190, 110), TextXAlignment = Enum.TextXAlignment.Left }, card)
			local function close() sg:Destroy() asked = nil end
			local function btn(text, x, y, w, bg, fg, fn)
				local b = make("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 28), BackgroundColor3 = bg, Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = fg, AutoButtonColor = false }, card)
				make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
				b.Activated:Connect(fn)
			end
			btn("Send", 20, 160, 280, Color3.fromRGB(94, 234, 196), Color3.fromRGB(10, 24, 20), function()
				if not U.fbSend then note.Text = "Feedback is not ready yet." return end
				note.Text = "Sending..."
				U.fbCat = "Idea challenge"
				U.fbSend(box.Text, function(sent, text)
					if not sg.Parent then return end
					note.Text = text
					if sent then task.delay(1.2, function() if sg.Parent then close() end end) end
				end)
			end)
			btn("Not now", 20, 194, 134, Color3.fromRGB(40, 44, 54), Color3.fromRGB(230, 234, 240), close)
			btn("Never show again", 166, 194, 134, Color3.fromRGB(26, 29, 36), Color3.fromRGB(160, 168, 182), function()
				state.chalOff = true
				saveSoon()
				close()
			end)
		end
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < 60 do
				local host = (gethui and gethui()) or game:GetService("CoreGui")
				if os.clock() - t0 > 3 and not host:FindFirstChild("RVLoading") then break end
				task.wait(0.5)
			end
			if not win._dead and state.newsSeen ~= CONFIG.VERSION then pcall(showNews) end
			while shown and not win._dead do task.wait(1) end
			pcall(ask)
			while not win._dead do
				task.wait(1800)
				pcall(ask)
			end
		end)
	end)()

	local set = win:AddTab({ Name = "Settings", Icon = "settings" })
	local autosaveReady = false
	do
		local ap = set:AddSection({ Title = "Appearance", Icon = "palette", Half = true })
		UI.lang = ap:AddLanguage({ Name = "Language", Flag = "ui.lang" })
		ap.frame.LayoutOrder = -20
		ap:AddButtons({ { Name = "What's new", Icon = "sparkles", Callback = function() pcall(showNews) end } })
		ap:AddDropdown({ Name = "Theme", Options = Chiaro.ThemeOrder, Default = "Slate", Flag = "ui.theme", Callback = function(v)
			UI.Holiday.active = nil
			win:SetTheme(v)
		end })
		ap:AddSlider({ Name = "UI scale", Min = 0.7, Max = 1.4, Step = 0.05, Default = 1, Suffix = "x", Flag = "ui.scale", Callback = function(v)
			win:SetScale(v)
		end })
		ap:AddSlider({ Name = "Opacity", Min = 50, Max = 100, Step = 5, Default = 100, Suffix = "%", Flag = "ui.opacity", Callback = function(v)
			win:SetOpacity(v / 100)
		end })
		ap:AddSegmented({ Name = "Sidebar", Options = { "Auto", "Icons only", "Full" }, Default = "Auto", Flag = "ui.sidebar", Callback = function(v)
			win:SetCompact(v == "Icons only" and "On" or (v == "Full" and "Off" or "Auto"))
		end })
		ap:AddSegmented({ Name = "Navigation", Options = { "Sidebar", "Right sidebar", "Top bar", "Bottom bar", "Floating", "Floating right", "Dock" }, Default = "Sidebar", Flag = "ui.nav", Callback = function(v)
			win:SetNav(v)
		end })
		ap:AddSegmented({ Name = "Dock position", Options = { "Bottom", "Top", "Left", "Right" }, Default = "Bottom", Flag = "ui.dockedge", Callback = function(v)
			win:SetDockEdge(v)
		end })
		ap:AddToggle({ Name = "Clean look", Description = "Flat accent, hairline borders, nothing moving in the background", Default = false, Flag = "ui.clean", Callback = function(v)
			Chiaro.clean = v
			Chiaro.custom.calm = v and 1 or (win.flags["ui.calm"] and win.flags["ui.calm"].Value or 0.6)
			Chiaro.applyTheme(Chiaro.themeName)
		end })
		ap:AddToggle({ Name = "Animations", Default = true, Flag = "ui.motion", Callback = function(v)
			win:SetMotion(v)
		end })

		local hd = set:AddSection({ Title = "Holidays", Icon = "sparkles", Half = true })
		hd:AddToggle({ Name = "Auto holiday theme", Description = "Uses a festive theme on Halloween, Christmas, Ramadan, Eid and more", Default = true, Flag = "ui.autoholiday", Callback = function(v)
			if not v and UI.Holiday.active then
				UI.Holiday.revert()
			end
		end })
		local hnames = { "None" }
		for _, h in ipairs(Chiaro.Holidays) do
			hnames[#hnames + 1] = h.name
		end
		hd:AddDropdown({ Name = "Preview", Options = hnames, Default = "None", Callback = function(v)
			if v == "None" then
				UI.Holiday.revert()
				return
			end
			for _, h in ipairs(Chiaro.Holidays) do
				if h.name == v then
					UI.Holiday.apply(h)
				end
			end
		end })
		local todayH = Chiaro.currentHoliday()
		hd:AddLabel(todayH and ("Today: " .. todayH.name .. " (Islamic dates are approximate, +-1 day)") or "Today is not a holiday.", "dim")

		local wd = set:AddSection({ Title = "Window", Icon = "layout-grid", Half = true })
		wd:AddToggle({ Name = "Keep window on screen", Description = "Stops dragging it past the screen edges", Default = true, Flag = "ui.clamp", Callback = function(v)
			win:SetClamp(v)
		end })
		local tk = wd:AddKeybind({ Name = "Show / hide key", Default = Enum.KeyCode.RightShift, Flag = "ui.togglekey", NoBind = true })
		tk.Changed:Connect(function(v)
			win:SetToggleKey(v)
		end)
		UI.hudToggle = wd:AddToggle({ Name = "FPS / ping capsule", Description = "Always shown: tap it to open / close the window", Flag = "ui.hud", Callback = function(v)
			if UI.hudFloat then
				UI.hudFloat:Show(true)
			end
		end })
		wd:AddSlider({ Name = "FPS capsule size", Min = 40, Max = 100, Step = 5, Default = 75, Suffix = "%", Flag = "ui.hudsize2", Callback = function(v)
			__rvT1_1.hudK = v / 100
		end })
		wd:AddButton({ Name = "Center capsule", Icon = "move", Callback = function()
			if __rvT1_1.hudReset then __rvT1_1.hudReset() end
			local f, V = UI.hudFloat, win:_viewport()
			if f then f:SetPos((V.X - f.size.X * (f.k or 1)) / 2, f.y) end
		end })
		wd:AddToggle({ Name = "Notifications", Default = true, Flag = "ui.notify", Callback = function(v)
			win.settings.notifications = v
		end })
		wd:AddToggle({ Name = "Active features list", Description = "Small panel listing what is switched on", Default = false, Flag = "ui.activelist2", Callback = function(v)
			if UI.activeList then
				UI.activeList:SetEnabled(v)
			end
		end })
		wd:AddToggle({ Name = "Resizable window", Description = "Drag the corner / edge grips to resize", Default = true, Flag = "ui.resizable", Callback = function(v)
			win:SetResizable(v)
		end })
		wd:AddButton({ Name = "Reset size", Icon = "refresh-cw", Callback = function()
			win:ResetSize()
		end })
		wd:AddButton({ Name = "Center window", Icon = "move", Callback = function()
			local L = win.layout
			win:SetPosition((L.V.X - L.W * L.s) / 2, (L.V.Y - L.H * L.s) / 2)
		end })
		local sc = set:AddSection({ Title = "Script", Icon = "refresh-cw", Half = true })
		local function note(text, kind) win:Notify({ Title = "Script", Text = text, Type = kind }) end
		sc:AddButtons({
			{ Name = "Re-execute", Icon = "refresh-cw", Callback = function()
				if not __rvT1_1.reexec then return note("Still loading, try again", "bad") end
				note("Downloading the latest version...", "good")
				__rvT1_1.reexec(note)
			end },
			{ Name = "Rejoin", Icon = "log-in", Callback = function()
				note("Rejoining...", "good")
				local ok = pcall(function()
					local TS, Pl = game:GetService("TeleportService"), game:GetService("Players")
					if #Pl:GetPlayers() > 1 and game.JobId ~= "" then
						TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, Pl.LocalPlayer)
					else
						TS:Teleport(game.PlaceId, Pl.LocalPlayer)
					end
				end)
				if not ok then note("Rejoin is blocked here", "bad") end
			end },
		})

		local cf = set:AddSection({ Title = "Configuration", Icon = "save" })
		cf:AddToggle({ Name = "Auto-save", Description = "Saves settings shortly after any change", Default = true, Flag = "ui.autosave" })
		cf:AddButtons({
			{ Name = "Save", Icon = "save", Callback = function()
				local ok, err = win:SaveConfig("default")
				win:Notify({ Title = ok and "Saved" or "Save failed", Text = ok and "Settings stored." or tostring(err), Type = ok and "good" or "bad" })
			end },
			{ Name = "Load", Icon = "refresh-cw", Callback = function()
				local ok, err = win:LoadConfig("default")
				win:Notify({ Title = ok and "Loaded" or "Load failed", Text = ok and "Settings applied." or tostring(err), Type = ok and "good" or "bad" })
			end },
		})
		do
			local V = __rvT1_1.U
			local names = { account = "Account", device = "This device" }
			local ready = false
			cf:AddSegmented({ Name = "Settings from", Options = { "This device", "Account" }, Default = names[V.getSaveMode and V.getSaveMode() or "device"], Callback = function(v)
				if not ready then return end
				task.spawn(function()
					local ok, msg = V.switchSettings(v == "Account" and "account" or "device")
					win:Notify({ Title = ok and "Settings" or "Switch failed", Text = msg, Type = ok and "good" or "bad" })
				end)
			end })
			cf:AddStat({ Name = "This device", Value = V.deviceLabel and V.deviceLabel() or "unknown", Mono = false })
			local last = cf:AddStat({ Name = "Account saved by", Value = "checking", Mono = false })
			task.spawn(function()
				local ok, info = pcall(V.cloudInfo)
				last:Set(ok and info or "nothing saved yet")
			end)
			task.defer(function() ready = true end)
		end
		local ab = set:AddSection({ Title = "About", Icon = "info" })
		ab:AddStat({ Name = "Chiaro", Value = "v" .. Chiaro.Version })
		ab:AddLabel("Search everything: Ctrl + K or the magnifier icon.")
		ab:AddButton({ Name = "Destroy RenVersal", Icon = "x", Callback = function()
			if X and X.destroy then X.destroy() else win:Destroy() end
		end })
	end

	------------------------------------------------------------ online counter (number only, for everyone)
	do
		local pill = win.onlinePill
		if pill then
			task.spawn(function()
				local beat = 0
				while not win._dead do
					if beat % 10 == 0 then
						local list = (not U.offline) and U.presenceList and U.presenceList()
						pill.btn.Visible = type(list) == "table" and (not U.onlineHidden or CONFIG.CREATORS[game:GetService("Players").LocalPlayer.UserId] ~= nil)
						if type(list) == "table" then
							pill.num.Text = tostring(math.max(#list, 1))
						end
					end
					pill.halo.Transparency = beat % 2 == 0 and 0.55 or 0.85
					beat += 1
					task.wait(1)
				end
			end)
			-- creator only: choose who can see the online count
			local menu
			local function choose()
				if menu then menu:Destroy() menu = nil return end
				menu = Instance.new("Frame")
				menu.AnchorPoint = Vector2.new(1, 0)
				local at = pill.btn.AbsolutePosition - win.gui.AbsolutePosition
				menu.Position = UDim2.fromOffset(at.X + pill.btn.AbsoluteSize.X, at.Y + pill.btn.AbsoluteSize.Y + 6)
				menu.Size = UDim2.fromOffset(206, 112)
				menu.BackgroundColor3 = Color3.new(1, 1, 1)
				menu.BorderSizePixel = 0
				menu.Active = true
				menu.ZIndex = 200
				local function deco(class, props, parent)
					local o = Instance.new(class)
					for k, v in pairs(props) do o[k] = v end
					o.Parent = parent
					return o
				end
				deco("UICorner", { CornerRadius = UDim.new(0, 12) }, menu)
				deco("UIGradient", { Rotation = 60, Color = ColorSequence.new(Color3.fromRGB(34, 34, 37), Color3.fromRGB(10, 10, 11)) }, menu)
				deco("UIStroke", { Color = Color3.fromRGB(96, 96, 102), Thickness = 1 }, menu)
				deco("TextLabel", { Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, Text = "Online count, " .. pill.num.Text .. " now", ZIndex = 201 }, menu)
				for n, row in ipairs({ { "Show public", false }, { "Show private (only me)", true } }) do
					local on = (U.onlineHidden == true) == row[2]
					local b = deco("TextButton", { Position = UDim2.fromOffset(10, 30 + (n - 1) * 36), Size = UDim2.new(1, -20, 0, 32), BackgroundColor3 = on and Color3.fromRGB(244, 244, 246) or Color3.fromRGB(40, 40, 44), BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = on and Color3.fromRGB(10, 10, 11) or Color3.fromRGB(230, 230, 234), Text = row[1], ZIndex = 201 }, menu)
					deco("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
					b.MouseButton1Click:Connect(function()
						if menu then menu:Destroy() menu = nil end
						task.spawn(function()
							local ok = U.setOnlineHidden(row[2])
							win:Notify({ Title = "Online count", Text = ok and (row[2] and "Only you can see it now" or "Everyone can see it now") or "Could not save", Type = ok and "good" or "bad", Duration = 2.6 })
						end)
					end)
				end
				menu.Parent = win.gui
				local shown = menu
				task.spawn(function()
					while menu == shown and win.state == "open" and not win._dead do task.wait(0.2) end
					if menu == shown then menu:Destroy() menu = nil end
				end)
			end
			pill.btn.MouseButton1Click:Connect(function()
				if CONFIG.CREATORS[game:GetService("Players").LocalPlayer.UserId] then return choose() end
				local ok, tier = pcall(function() return U.myTag() end)
				local prem = (CONFIG.CREATORS and CONFIG.CREATORS[game:GetService("Players").LocalPlayer.UserId] ~= nil) or (ok and tier ~= nil and tier ~= "Free")
				win:Notify({ Title = pill.num.Text .. " players online", Text = prem and "Open the Premium tab to see them" or "Names and joining are Premium only", Type = "good", Duration = 2.6 })
			end)
		end
	end

	------------------------------------------------------------ HUD capsule
	do
		local f = win:AddFloating({ Size = Vector2.new(142, 28), Draggable = false, Default = function(V)
			return V.X / 2 - 31, 10
		end })
		UI.hudFloat = f
		f.frame.ZIndex = 32
		__rvT1_1.hudFloat = f
		f.frame.Visible = false
		local hudScale = new("UIScale", { Scale = 0.75, Parent = f.frame })
		f.k = 0.75
		-- the song capsule stays bigger so its lyric line can be read
		local lastV, lastW
		maid:Add(game:GetService("RunService").Heartbeat:Connect(function()
			local V = win:_viewport()
			-- phones follow the screen percent (Infinix Hot 12, 748 x 360 = 1); PC and tablet grow much slower
			local cam = workspace.CurrentCamera
			local screen = cam and cam.ViewportSize or V
			local short = math.min(screen.X, screen.Y)
			local fit = short <= 500 and math.clamp(short / 360, 0.8, 1.2) or math.clamp(short / 720, 1.1, 1.5)
			local k = (__rvT1_1.hudK or 0.75) * fit
			if __rvT1_1.hudMusic then k = math.max(k, 0.8 * fit) end
			k = math.min(k, (V.X - 8) / math.max(1, f.size.X))
			if f.k ~= k or lastV ~= V or lastW ~= f.size.X then
				f.k, hudScale.Scale, lastV, lastW = k, k, V, f.size.X
				-- a spot the user dragged to is kept as a fraction of the width, otherwise the middle
				local custom = __rvT1_1.hudCustom and __rvT1_1.hudCustom()
				f:SetPos(V.X * (custom or 0.5) - f.size.X * k / 2, f.y)
			end
		end))
		Chiaro.corner(f.frame, 40)
		Chiaro.bind(f.frame, "BackgroundColor3", "surface")
		Chiaro.rim(f.frame, 1)
		UI.hudDot = new("Frame", { Position = UDim2.new(0, 11, 0.5, -3), Size = UDim2.fromOffset(6, 6), Visible = false, Parent = f.frame })
		Chiaro.corner(UI.hudDot, 6)
		UI.hudFps = Chiaro.label(f.frame, "-- fps", 12, "text", { Position = UDim2.fromOffset(24, 0), Size = UDim2.fromOffset(62, 28), Font = Enum.Font.RobotoMono })
		UI.hudPing = Chiaro.label(f.frame, "-- ms", 12, "muted", { Position = UDim2.fromOffset(86, 0), Size = UDim2.fromOffset(52, 28), Font = Enum.Font.RobotoMono })
		-- a tap toggles the window; a horizontal drag moves the capsule left or right only (the spot is remembered)
		f.frame.Active = false
		local press
		f.frame.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				press = { input = i, pos = Vector2.new(i.Position.X, i.Position.Y), at = os.clock(), x0 = f.x, drag = false }
			end
		end)
		maid:Add(UIS.InputChanged:Connect(function(i)
			if not press then return end
			if i ~= press.input and not (i.UserInputType == Enum.UserInputType.MouseMovement and press.input.UserInputType == Enum.UserInputType.MouseButton1) then return end
			local dx, dy = i.Position.X - press.pos.X, i.Position.Y - press.pos.Y
			if not press.drag and math.abs(dx) > 10 and math.abs(dx) > math.abs(dy) * 1.5 then press.drag = true end
			if press.drag then
				local V = win:_viewport()
				f:SetPos(math.clamp(press.x0 + dx, 4, math.max(4, V.X - f.frame.AbsoluteSize.X - 4)), f.y)
			end
		end))
		maid:Add(UIS.InputEnded:Connect(function(i)
			if press and (i == press.input or (i.UserInputType == Enum.UserInputType.MouseButton1 and press.input.UserInputType == Enum.UserInputType.MouseButton1)) then
				local moved = (Vector2.new(i.Position.X, i.Position.Y) - press.pos).Magnitude
				local quick = os.clock() - press.at < 0.6
				local dragged = press.drag
				press = nil
				if dragged then
					if UI.onHudMoved then pcall(UI.onHudMoved, f.x + f.frame.AbsoluteSize.X / 2) end
					return
				end
				if moved < 10 and quick then win:Toggle() end
			end
		end))
	end

	------------------------------------------------------------ aim assist engine
	local fovRing = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(320, 320), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, ZIndex = 5, Parent = win.gui })
	Chiaro.corner(fovRing, 1000)
	fovStroke = new("UIStroke", { Thickness = 1.5, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = fovRing })
	fovGrad = Chiaro.accentGrad(fovStroke, 0)
	applyFov()

	local aimBtn = win:AddFloating({ Size = Vector2.new(68, 68), Default = function(V)
		return V.X - 110, V.Y * 0.5
	end })
	aimBtn.editable = false
	aimBtn.frame.Visible = false
	Chiaro.corner(aimBtn.frame, 34)
	Chiaro.bind(aimBtn.frame, "BackgroundColor3", "surface2")
	Chiaro.rim(aimBtn.frame, 1.5)
	local abIcon = Chiaro.icon(aimBtn.frame, "crosshair", 28, "text", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	aimBtn.frame.InputBegan:Connect(function(i)
		if aim.editable then
			return
		end
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			aim.btnDown = true
			aim.btnInput = i
			if aim.mode == "Toggle" then
				aim.toggled = not aim.toggled
			end
			Chiaro.setIconKey(abIcon, "good")
		end
	end)
	maid:Add(UIS.InputEnded:Connect(function(i)
		if aim.btnDown and (i == aim.btnInput or i.UserInputType == Enum.UserInputType.MouseButton1) then
			aim.btnDown = false
			Chiaro.setIconKey(abIcon, "text")
		end
	end))
	UI.moveBtn.Changed:Connect(function(v)
		aim.editable = v
		aimBtn.editable = v
	end)

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude

	local function partFor(char, choice)
		local p
		if choice == "Head" then
			p = char:FindFirstChild("Head")
		elseif choice == "Torso" then
			p = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		else
			p = char:FindFirstChild("HumanoidRootPart")
		end
		return p or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
	end

	--- evaluate one player; returns candidate table or nil
	local function evaluate(p, cam, origin, fov, camPos)
		if p == lp then
			return nil
		end
		local char = p.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			return nil
		end
		if aim.team and p.Team ~= nil and lp.Team ~= nil and p.Team == lp.Team then
			return nil
		end
		local part = partFor(char, aim.part)
		if not part then
			return nil
		end
		local pos = part.Position
		local dist = (pos - camPos).Magnitude
		if aim.maxDist > 0 and dist > aim.maxDist then
			return nil
		end
		local v = cam:WorldToViewportPoint(pos)
		if v.Z <= 0 then
			return nil
		end
		local d2 = (Vector2.new(v.X, v.Y) - origin).Magnitude
		if d2 > fov then
			return nil
		end
		if aim.visible then
			local res = workspace:Raycast(camPos, pos - camPos, rayParams)
			if res and not res.Instance:IsDescendantOf(char) then
				return nil
			end
		end
		return { player = p, part = part, hum = hum, d2 = d2, dist = dist }
	end

	local function pickTarget(cam, origin)
		local camPos = cam.CFrame.Position
		rayParams.FilterDescendantsInstances = { lp.Character }
		if aim.sticky and aim.target and aim.target.player.Parent then
			local c = evaluate(aim.target.player, cam, origin, aim.fov * 1.25, camPos)
			if c then
				return c
			end
		end
		local best
		for _, p in ipairs(Players:GetPlayers()) do
			local c = evaluate(p, cam, origin, aim.fov, camPos)
			if c and (not best or c.d2 < best.d2) then
				best = c
			end
		end
		return best
	end

	local lastShownKey
	local function setStatus(text, key)
		UI.aimStatus:Set(text, key)
	end

	local function aimStep(dt)
		local cam = workspace.CurrentCamera
		local ring = fovRing
		if not cam then
			return
		end
		local V = cam.ViewportSize
		local origin = Vector2.new(V.X / 2, V.Y / 2)
		if aim.origin == "Cursor" then
			origin = UIS:GetMouseLocation()
		end
		local showRing = aim.enabled and aim.showFov
		if ring.Visible ~= showRing then
			ring.Visible = showRing
		end
		if showRing then
			ring.Size = UDim2.fromOffset(aim.fov * 2, aim.fov * 2)
			ring.Position = UDim2.fromOffset(origin.X, origin.Y)
		end
		local showBtn = aim.enabled and aim.button and aim.mode ~= "Always"
		if aimBtn.frame.Visible ~= showBtn then
			aimBtn.frame.Visible = showBtn
		end
		local want = false
		if aim.enabled and not UIS:GetFocusedTextBox() then
			if aim.mode == "Always" then
				want = true
			elseif aim.mode == "Hold" then
				want = UI.aimKey.Down or aim.btnDown
			else
				want = aim.toggled
			end
		end
		if not want then
			aim.target = nil
			if aim.enabled then
				setStatus(aim.mode == "Toggle" and "Armed (off)" or "Armed", "muted")
			else
				setStatus("Off", "dim")
			end
			return
		end
		local t = pickTarget(cam, origin)
		aim.target = t
		if not t then
			setStatus("Searching", "warn")
			return
		end
		setStatus("Locked: " .. t.player.DisplayName, "good")
		local from = cam.CFrame.Position
		local alpha = 1 - (1 - 1 / (1 + aim.smooth)) ^ (math.min(dt, 0.1) * 60)
		cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(from, t.part.Position), alpha)
	end
	local stepName = "ChiaroAim_" .. tostring(math.random(1000, 9999))
	RunService:BindToRenderStep(stepName, Enum.RenderPriority.Camera.Value + 1, aimStep)
	maid:Add(function()
		pcall(function()
			RunService:UnbindFromRenderStep(stepName)
		end)
	end)

	------------------------------------------------------------ periodic updates
	local function visible(tab)
		return win.state == "open" and not win.shaded and win.activeTab == tab
	end

	local function updateTarget()
		local t = aim.target
		if t then
			UI.tName:Set(t.player.DisplayName .. " (@" .. t.player.Name .. ")")
			UI.tDist:Set(string.format("%.0f studs", t.dist))
			local mx = math.max(t.hum.MaxHealth, 1)
			UI.tHp:Set(t.hum.Health / mx, string.format("%.0f / %.0f", t.hum.Health, mx), t.hum.Health / mx > 0.5 and "good" or (t.hum.Health / mx > 0.25 and "warn" or "bad"))
		else
			UI.tName:Set("-")
			UI.tDist:Set("-")
			UI.tHp:Set(0, "-", "dim")
		end
	end

	function UI.report()
		local f, p = summ(M.fpsH), summ(M.pingH)
		local lines = {
			"Chiaro report  " .. os.date("%Y-%m-%d %H:%M:%S"),
			string.format("Game: %s  Place: %d  Players: %d/%d", UI.gameName.label.Text, game.PlaceId, #Players:GetPlayers(), Players.MaxPlayers),
			string.format("Session: %s  Executor: %s", Chiaro.fmtTime(os.clock() - startT), executorName()),
		}
		if f then
			lines[#lines + 1] = string.format("FPS  now %.0f  avg %.0f  min %.0f  max %.0f  1%% low %.0f", f.now, f.avg, f.min, f.max, M.fps1)
		end
		if p then
			lines[#lines + 1] = string.format("Ping now %.0f  avg %.0f  min %.0f  max %.0f  p95 %.0f  jitter %.1f ms", p.now, p.avg, p.min, p.max, percentile(M.pingH, 0.95) or 0, jitter(M.pingH))
		end
		return table.concat(lines, "\n")
	end

	local function sample(noPush)
		local fps = M.fps
		local ping = readPing()
		local mem = readMem()
		if not noPush then
			M.count = M.count + 1
		end
		if M.count % 4 == 0 and not noPush then
			M.fps1 = onePercentLow()
		end
		if not M.paused and not noPush then
			push(M.fpsH, fps)
			if ping then
				push(M.pingH, ping)
			end
			if mem then
				push(M.memH, mem)
			end
			UI.fpsChart:Push(1, fps)
			if ping then
				UI.pingChart:Push(1, ping)
			end
			M.rows[#M.rows + 1] = { t = os.clock() - startT, fps = fps, ping = ping, mem = mem }
			if #M.rows > 40 then
				table.remove(M.rows, 1)
			end
		end
		-- always-on readouts
		local fk = fpsKey(fps)
		UI.tiles[1]:Set(string.format("%.0f", fps), fk)
		UI.tiles[1]:Push(fps)
		if ping then
			UI.tiles[2]:Set(string.format("%.0f ms", ping), pingKey(ping))
			UI.tiles[2]:Push(ping)
		else
			UI.tiles[2]:Set("n/a", "dim")
		end
		local np, mp = #Players:GetPlayers(), Players.MaxPlayers
		UI.tiles[3]:Set(string.format("%d/%d", np, mp))
		UI.tiles[4]:Set(Chiaro.fmtTime(os.clock() - startT))
		win:SetSubtitle(string.format("%.0f fps  ·  %s  ·  %d players", fps, ping and string.format("%.0f ms", ping) or "-- ms", np))
		if hud.on then
			UI.hudFps.Text = string.format("%.0f fps", fps)
			UI.hudPing.Text = ping and string.format("%.0f ms", ping) or "-- ms"
			UI.hudDot.BackgroundColor3 = Chiaro.theme[fk]
		end
		UI.helloSub.Text = string.format("%d/%d players  ·  server up %s", np, mp, Chiaro.fmtTime(workspace.DistributedGameTime))

		if visible(perf) then
			local ft = Chiaro.theme
			UI.fpsChart:SetValue(string.format("%.0f", fps), fk)
			UI.pingChart:SetValue(ping and string.format("%.0f ms", ping) or "n/a", ping and pingKey(ping) or "dim")
			UI.fpsChart:Render()
			UI.pingChart:Render()
			local f, p, m = summ(M.fpsH), summ(M.pingH), summ(M.memH)
			local rows = {}
			if f then
				rows[#rows + 1] = { name = "FPS", now = f.now, avg = f.avg, min = f.min, max = f.max, tail = M.fps1, nowKey = fpsKey(f.now) }
			end
			if p then
				rows[#rows + 1] = { name = "Ping (ms)", now = p.now, avg = p.avg, min = p.min, max = p.max, tail = percentile(M.pingH, 0.95), nowKey = pingKey(p.now) }
			end
			if m then
				rows[#rows + 1] = { name = "Memory (MB)", now = m.now, avg = m.avg, min = m.min, max = m.max, tail = m.max, nowKey = "text" }
			end
			UI.statTable:SetRows(rows)
			UI.histTable:SetRows(M.rows)
			UI.jitter:Set(string.format("%.1f ms", jitter(M.pingH)))
			UI.memStat:Set(mem and string.format("%.0f MB", mem) or "n/a")
		end
		if visible(aimTab) then
			updateTarget()
		end
	end

	local function slowUpdate()
		if visible(prof) then
			local char = lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hum then
				local mx = math.max(hum.MaxHealth, 1)
				UI.cHp:Set(hum.Health / mx, string.format("%.0f / %.0f", hum.Health, mx), hum.Health / mx > 0.5 and "good" or (hum.Health / mx > 0.25 and "warn" or "bad"))
				UI.cWs:Set(string.format("%.1f", hum.WalkSpeed))
				UI.cJp:Set(string.format("%.1f", hum.UseJumpPower and hum.JumpPower or hum.JumpHeight))
				UI.cSt:Set(enumName(hum:GetState()))
			else
				UI.cHp:Set(0, "-", "dim")
			end
			if hrp then
				local v = hrp.AssemblyLinearVelocity
				UI.cSp:Set(string.format("%.1f st/s", Vector3.new(v.X, 0, v.Z).Magnitude))
				local p = hrp.Position
				UI.cPos:Set(string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z))
			end
			local cam = workspace.CurrentCamera
			if cam then
				UI.vp:Set(string.format("%d x %d", cam.ViewportSize.X, cam.ViewportSize.Y))
			end
		end
		if visible(srv) then
			local np, mp = #Players:GetPlayers(), Players.MaxPlayers
			UI.sPlayers:Set(string.format("%d / %d", np, mp))
			UI.sUp:Set(Chiaro.fmtTime(workspace.DistributedGameTime))
			local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
			local rows = {}
			for _, p in ipairs(Players:GetPlayers()) do
				local c = p.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				local r = c and c:FindFirstChild("HumanoidRootPart")
				rows[#rows + 1] = {
					name = p.DisplayName == p.Name and p.Name or (p.DisplayName .. " (@" .. p.Name .. ")"),
					dist = (r and myRoot) and (r.Position - myRoot.Position).Magnitude or nil,
					hp = h and h.Health or nil,
					team = p.Team and p.Team.Name or "-",
				}
			end
			UI.playerTable:SetRows(rows)
		end
		UI.tips:Set(string.format("Press %s to show or hide. Tap or hover charts for exact values.", win.toggleKey and win.toggleKey.Name or "the toggle key"))
	end

	-- frame timing
	local acc, n = 0, 0
	maid:Add(RunService.RenderStepped:Connect(function(dt)
		M.ringI = M.ringI % 600 + 1
		M.ring[M.ringI] = dt
		M.ringN = math.min(M.ringN + 1, 600)
		acc, n = acc + dt, n + 1
		if acc >= 0.5 then
			M.fps = n / acc
			acc, n = 0, 0
			local ok, err = pcall(sample)
			if not ok then
				warn("[Chiaro] sample: " .. tostring(err))
			end
		end
	end))
	local slowAcc = 0
	maid:Add(RunService.Heartbeat:Connect(function(dt)
		slowAcc = slowAcc + dt
		if slowAcc >= 1 then
			slowAcc = 0
			local ok, err = pcall(slowUpdate)
			if not ok then
				warn("[Chiaro] update: " .. tostring(err))
			end
		end
	end))
	win.TabChanged = win.TabChanged or Chiaro.Signal.new()
	maid:Add(win.TabChanged:Connect(function()
		task.defer(function()
			pcall(slowUpdate)
			pcall(sample, true)
		end)
	end))

	------------------------------------------------------------ links, config, autosave
	-- created BEFORE the saved config is applied, otherwise the "Active features list" toggle loads into nothing
	UI.activeList = win:AddActiveList({})
	UI.activeList:SetEnabled(false)
	link(UI.aimToggle, UI.qAim)
	link(UI.hudToggle, UI.qHud)
	pcall(function()
		win:LoadConfig("default")
	end)
	task.defer(function() pcall(win.Center, win) end)
	task.delay(0.8, function() pcall(win.Center, win) end)
	pcall(UI.Holiday.autostart)
	local saveTok = 0
	for _, name in ipairs(win.flagOrder) do
		local fl = win.flags[name]
		if fl.Changed then
			fl.Changed:Connect(function()
				if not autosaveReady then
					return
				end
				local as = win.flags["ui.autosave"]
				if as and as.Value then
					saveTok = saveTok + 1
					local tok = saveTok
					task.delay(1.5, function()
						if tok == saveTok then
							pcall(function()
								win:SaveConfig("default")
							end)
						end
					end)
				end
			end)
		end
	end
	UI.rebuildPins()
	maid:Add(win.PinsChanged:Connect(function()
		local as = win.flags["ui.autosave"]
		if autosaveReady and as and as.Value then
			saveTok = saveTok + 1
			local tok = saveTok
			task.delay(1.5, function()
				if tok == saveTok then
					pcall(function()
						win:SaveConfig("default")
					end)
				end
			end)
		end
	end))
	autosaveReady = true
	pcall(slowUpdate)
	UI.aimBtn, UI.fovRing, UI.M = aimBtn, fovRing, M
	win.Hub, win.AimState = UI, aim
	win.Lib = Chiaro
	if X and X.done then X.done(win, UI) end
	return win
end

return runHub(Chiaro, X)
end

__rvT1_1.SoftCatalog = function(...)
if not game:IsLoaded()then
game.Loaded:Wait()
end
local a=game:GetService("Players")
local b=game:GetService("RunService")
local c=game:GetService("ContentProvider")
local d=game:GetService("AssetService")
local e=game:GetService("TweenService")
local f=game:GetService("UserInputService")
local g=game:GetService("HttpService")
local h=game:GetService("MarketplaceService")
local i=game:GetService("GuiService")
local j=game:GetService("AvatarEditorService")
local k={
AnimationId=68433924,
Weight=1,
SettleFrames=3,
AutoRun=false,
AutoInterval=0.25,
ChangeDelay=0.05,
ConfirmDelay=0.15,
ExtrasRetry=1,
CheckTimeout=4,
RetryDelay=10,
EmptyGrace=1,
DeathHide="body",
VoidClearance=40,
RagdollHeadOffset=Vector3.new(0,-0.58,0),
DynamicHeadId=136709741247727,
BundleId=597395,
HeadUrl="https://www.roblox.com/catalog/136709741247727/Bob-Kepala-Dinamis",
BundleUrl="https://www.roblox.com/bundles/597395/Bob",
PromptMinTime=0.4,
ViewLimit=40,
BobHeadMeshIds={},
Mode="require",
SmallHead=true,
HeadSizeTolerance=0.01,
CopyAnimations=true,
CopyEmotes=true,
SearchDelay=0.5,
SearchMinLength=3,
SearchLimit=10,
SearchCooldown=15,
SaveFile="BobHeadDown.json",
BackupFile="BobHeadDown.backup.json",
SavedLimit=30,
OutfitLimit=20,
LikedLimit=60,
HistoryLimit=30,
Thousands=".",
Decimal=",",
CatalogPageSize=30,
CatalogDelay=0.6,
GroupSearchLimit=10,
Keys={head="",hide="",copy="",emotes="",tools=""},
Float="hidden",
R15Mode="bob",
}
local l={
title="R6 headless fe",
run="Run",
stop="Stop",
wait="Checking",
auto="Auto run",
respawn="Waiting for respawn...",
ready="Ready",
checking="Checking your avatar...",
active="Active",
detected="Active: %s",
byMesh="Bob head",
smallHead="Small head %s",
bigHead="Head %s is bigger than the limit %s.",
sizeUnknown="No Bob item, and the head size is unreadable.",
noMatch="Bob is not on your character.",
blocked="Blocked, you are wearing %s",
unknown="Could not read your avatar. Try again.",
noCharacter="Character not ready.",
needR6="R6 avatar required.",
loadFailed="Animation failed to load.",
notLoaded="Animation did not load.",
tip="Tip: Don't use head accessories for a better look!",
tilePlayers="Players",
tileCatalog="Catalog",
tileOutfits="Outfits",
tileSettings="Settings",
copyTitle="Copy Avatar",
placeholder="Username or UserId",
wear="Wear",
unwear="Unwear",
loading="Loading...",
pick="Select a player or type a name. Only you see it.",
shopTitle="Get Bob",
shopHead="Dynamic Head",
shopBundle="Bob Bundle",
buy="Buy",
view="View",
opening="Wait",
noPopup="No pop-up? Press View to open the Roblox item menu.",
noMenu="No menu either? Press Copy to get the link.",
refused="Buy refused: %s",
closedFast="Buy pop-up closed instantly.",
menuRefused="Menu refused: %s",
owned="Owned",
notOwned="Not owned",
ownChecking="Checking",
ownUnknown="Unknown",
copy="Copy",
copied="Copied",
hide="Hide",
refresh="Refresh",
headUp="Head Down on, head stays up.",
copyHeadUp="Your copy keeps its head up.",
on="ON",
viewTitle="Avatar View",
viewNothing="Wear or pick a player first.",
viewLoading="Loading items...",
viewFailed="Could not load items (%s).",
viewEmpty="No items found.",
viewCount="%d items",
viewTip="Tap an item to view it. Offsale parts sell in bundles.",
robux="R$ %s",
free="Free",
offsale="Offsale",
limited="Limited",
noPrice="No price",
priceLoading="...",
totalLoading="Checking prices",
total="To buy: R$ %s",
totalNone="Nothing priced left to buy",
favorite="Favorite",
favorited="Favorited",
robloxMenu="Roblox Menu",
menuAgain="No menu? Press again for the profile link.",
profileCopied="Profile link copied.",
tabSaved="Favorites",
inServer="In this server (%d)",
onRoblox="On Roblox",
noServerMatch="Nobody here starts with that.",
searching="Searching Roblox...",
noResults="No users found.",
noUserId="No user has that UserId.",
typeMore="Type %d+ characters to search Roblox.",
searchUnsupported="Name search needs an executor with HTTP. Exact usernames still work.",
searchBusy="Roblox search is busy. Try again soon.",
searchFailed="Roblox search failed (%s).",
pickOne="No exact match. Pick one from the list.",
savedDone="Added @%s to Favorites.",
savedSession="Favorite kept until you close (no file access).",
savedFull="Favorites are full (%d).",
saveFailed="Could not write the save file.",
deleted="Removed @%s from Favorites.",
listSaved="No favorites yet. Press the star beside a player.",
restoring="Loading your last avatar...",
selected="Selected @%s. Press Wear.",
loadingAvatar="Loading avatar...",
wearing="Wearing %s (only you see it).",
restored="Your own avatar is back.",
nothing="You are not wearing a copy.",
empty="Type a username or UserId first.",
notFound="Player not found.",
failedData="No avatar data: %s",
failedRig="Avatar not built: %s",
failedShow="Could not show it: %s",
noPlayers="No other players in this server.",
removed="This game keeps removing the copy. Your avatar is back.",
optionAnimations="Animations",
optionEmotes="Emotes",
tabPlayers="Players",
tabEmotes="Emotes",
tabEmotesCount="Emotes (%d)",
later="Applies when you press Wear.",
wearingShort="Wearing %s.",
animationsCopied="Animations copied.",
animationsSame="Animations match yours.",
animationsR15="Animations need R15.",
animationsUnsupported="Animations: not supported here.",
oneEmote="1 emote copied.",
manyEmotes="%d emotes copied.",
emotesNone="No equipped emotes.",
emotesR15="Emotes need R15.",
emotesUnsupported="Emotes: not supported here.",
emotesRefused="Emotes: the game refused them.",
listNotWorn="Turn on Emotes, then wear a player.",
listOff="Turn on Emotes to copy them.",
listWaiting="Waiting for your character...",
play="Play",
playing="Playing %s.",
playFailed="Could not play %s. Stand still; emotes may be off.",
catalogTitle="Catalog",
copierTitle="Avatar Copier",
outfitsTitle="Outfits",
settingsTitle="Settings",
limitedPrice="Limited R$ %s",
customLook="custom look",
cannotTry="This kind of item cannot be tried on.",
outfitSession="Kept until you close (no file access).",
outfitsFull="Outfits are full (%d).",
outfitName="Outfit %d",
outfitSaved="Saved %s.",
outfitRenamed="Renamed to %s.",
outfitDeleted="Deleted %s.",
autoSet="R15 outfit set. It is worn in R15 games.",
autoCleared="R15 outfit cleared.",
catalogPlaceholder="Search items",
catalogSearching="Searching...",
catalogCount="%d items | %s",
catalogEmpty="Nothing found.",
catalogFailed="Search failed: %s",
noLiked="No liked items yet. Open an item and press Like.",
loadMore="Load more",
filters="Filters",
filtersCount="Filters (%d)",
filterSort="Sort: %s",
filterTime="Time: %s",
filterSales="Sales: %s",
filterOffsale="Show offsale: %s",
filterCreator="Creator: %s",
priceMin="Min price",
priceMax="Max price",
creatorPlaceholder="Creator name or ID",
creatorType="Type a creator name or ID.",
creatorNeedType="An ID needs Creator set to User or Group.",
creatorByName="Apply searches this exact name. Pick User or Group to find one.",
creatorId="%s ID %.0f",
picked="Creator: %s (tap to clear)",
groupRow="%s (%d members)",
find="Find",
reset="Reset",
apply="Apply",
off="OFF",
byUser="By @%s",
byGroup="By group %s",
try="Try on",
takeOff="Take off",
like="Like",
liked="Liked",
likedFull="Liked items are full (%d).",
findBundle="Find source bundle",
noBundle="Not part of any bundle.",
youOwn="You own this item.",
offsaleTip="Not sold alone. Buy looks for its bundle.",
soldTip="Not sold alone. Buy gets the bundle: %s",
soldPrompt="Bundle: %s. No pop-up? Press View.",
noBundlePrompt="No bundle sells it. No pop-up? Press View.",
noSourceTip="Offsale. Buy tries anyway, then gives the link.",
limitedTip="Limited: Buy offers a resale copy.",
animationTip="The preview plays above. Try on changes your own animations only with Animations ticked (R15).",
emotesTitle="Emotes",
inventoryTitle="Inventory",
emotesHint="Try plays the emote on your character.",
tileEmotes="Emotes",
tileTools="Tools",
sectionStore="Store",
sectionInventory="Inventory",
sectionLimiteds="Limiteds",
invRefused="Inventory request refused (%s).",
purchasedTitle="Purchased",
emotesTab="Emotes",
toolsTab="Tools",
purchasedItem="Item %.0f",
tagLimited="Limited",
tagLimitedU="Limited U",
keyTools="Tools window",
filterRecent="Recent",
recentEmpty="Nothing played yet.",
copyId="Copy ID",
idCopied="Copied ID %s",
noClipboard="Clipboard is not available here.",
keepMoving="Keep playing while moving",
speedLabel="Speed %.2fx",
toolsTitle="Tools",
multiEquip="Multi equip",
autoUse="Auto use",
delayPlaceholder="Delay: 0.2 / 50ms / 0",
delayBad="Delay not understood. Try 0.2, 50ms or 0.",
delayNone="fastest",
delaySet="Delay: %s",
equipAll="Equip all",
unequipAll="Unequip all",
toolEquipped="Equipped",
toolBackpack="Backpack",
toolsEmpty="No tools in your backpack.",
toolsNoChar="No character yet.",
toolFailed="That tool could not be moved.",
autoNoTool="Auto use is on - equip a tool.",
autoRunning="Auto use: %d tool(s), delay %s",
multiOffKept="Single mode: kept %s.",
keyEmotes="Emotes window",
emoteSearch="Search emotes",
filterAll="All",
filterPinned="Pinned",
filterOwned="Owned",
filterFree="Free",
pinnedHead="Pinned",
emotesHead="All emotes",
emotesLoading="Loading emotes...",
emotesEmpty="No emotes for this filter.",
emotesOwnedHint="Checking which ones you own...",
pinTip="Pin",
unpinTip="Unpin",
emotesCount="%d emotes - %s",
invPlaceholder="Player name or ID",
invLoad="Load",
invMe="Me",
invPrivate="This inventory is private.",
invNoUser="No player with that name.",
invCount="%d items - %s",
invEmpty="Nothing here for this filter.",
invSelf="your inventory",
invOther="inventory of %s",
invUnsupported="Inventory needs an executor with HTTP.",
seePrice="Open for price",
backText="Back",
forwardText="Forward",
feNote="FE: the animation runs on your own character, so other players should see it. Not verified in this build.",
emotePlaying="Playing %s. Press Stop to end it.",
emoteStopped="Stopped.",
emoteFailed="This emote did not load. Emotes you do not own may not play.",
categoryMissing="This category is not known to this Roblox version.",
included="In this bundle",
includedCount="In this bundle (%d)",
loadingParts="Loading the contents...",
partsFailed="Contents unavailable: %s",
partsEmpty="Roblox lists nothing inside.",
previewLoading="Loading...",
previewFailed="No preview",
wearingCount="Wearing (%d)",
wearingTitle="Wearing now",
wearingNone="Nothing yet. Tap an item to try it on.",
saveOutfit="Save outfit",
resetLook="Reset",
saveCurrent="Save current look",
outfitsNone="No outfits yet. Wear or try items, then save.",
outfitsTip="Tap a name to rename. R15 marks the outfit for R15 games.",
confirmDelete="Tap the trash again to delete.",
r15Label="R15 outfit: %s",
r15Bob="Wear when: Bob detected",
r15Always="Wear when: every R15 game",
hotkeys="Hotkeys",
keyHead="Head Down",
keyHide="Hide window",
keyCopy="Copy on / off",
keyNone="Not set",
pressKey="Press a key",
pressKeyTip="Backspace clears the key. Escape cancels.",
floatLabel="Floating buttons: %s",
floatHidden="When hidden",
floatAlways="Always",
floatOff="Off",
hideNow="Hide window",
hideRefused="Set a Hide key first, so the window can come back.",
tryShort="Try",
tryOff="Off",
aboutLoading="Loading description...",
aboutNone="No description.",
prefsTip="Tap a key to change it.",
}
local m={
white=Color3.fromRGB(255,255,255),
silver=Color3.fromRGB(205,205,208),
gray=Color3.fromRGB(150,150,155),
steel=Color3.fromRGB(72,72,76),
graphite=Color3.fromRGB(46,46,49),
charcoal=Color3.fromRGB(30,30,32),
mint=Color3.fromRGB(94,214,150),
mintInk=Color3.fromRGB(7,38,24),
amber=Color3.fromRGB(246,190,70),
amberInk=Color3.fromRGB(52,33,4),
ember=Color3.fromRGB(255,124,84),
emberInk=Color3.fromRGB(58,14,4),
black=Color3.fromRGB(12,12,13),
lit=Color3.fromRGB(255,255,255),
deep=Color3.fromRGB(205,205,208),
ink=Color3.fromRGB(12,12,13),
stopFrom=Color3.fromRGB(46,46,49),
stopTo=Color3.fromRGB(30,30,32),
}
local n=...
if type(n)~="table"or type(n.holders)~="table"then
n=nil
end
local o:any={}
local p={}
local function q(r)
local s=r.R*0.299+r.G*0.587+r.B*0.114>0.55
m.lit=r
m.deep=Color3.new(r.R*0.74,r.G*0.74,r.B*0.8)
m.ink=if s then Color3.fromRGB(14,16,24)else Color3.fromRGB(254,254,255)
end
if n then
m.white=Color3.fromRGB(244,244,246)
m.silver=Color3.fromRGB(204,204,208)
m.gray=Color3.fromRGB(150,150,156)
m.steel=Color3.fromRGB(82,82,88)
m.graphite=Color3.fromRGB(52,52,56)
m.charcoal=Color3.fromRGB(30,30,33)
m.black=Color3.fromRGB(10,10,11)
m.stopFrom=Color3.fromRGB(74,74,80)
m.stopTo=Color3.fromRGB(44,44,48)
p={[m.charcoal]=0.28,[m.graphite]=0.18,[m.black]=0.45}
q(n.accent)
l.keyHide="Hide / show hub"
if k.Keys.hide=="RightControl"then
k.Keys.hide="RightAlt"
end
l.hideNow="Hide hub"
end
local r=40
local s={
main={width=240,height=356,title=l.title},
avatar={width=240,height=410,title=l.copyTitle,back="main"},
view={width=280,height=410,title=l.viewTitle,back="avatar"},
catalog={width=360,height=520,title=l.catalogTitle,back="main"},
outfits={width=260,height=432,title=l.outfitsTitle,back="main"},
settings={width=240,height=350,title=l.settingsTitle,back="main"},
}
local t=a.LocalPlayer
local u={}
local v={}
local function w(x,y,z)
local A=x:Connect(y)
table.insert(z or u,A)
return A
end
local function x(y)
for z,A in y do
A:Disconnect()
end
table.clear(y)
end
local function y(z,A,B)
local C=Instance.new(z)
if C:IsA("GuiObject")then
C.BorderSizePixel=0
end
for D,E in A do
C[D]=E
end
local D=A.BackgroundColor3 and p[A.BackgroundColor3]
if D and A.BackgroundTransparency==nil then
C.BackgroundTransparency=D
end
for E,F in B or{}do
F.Parent=C
end
return C
end
local z,A
do
local B={"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}
local function C(D)
local E,F,G=nil,false,0
return{
request=function(H)
if F or E or(not H and os.clock()<G)then
return
end
F=true
task.spawn(function()
local I,J=pcall(D)
F=false
if I and J then
E=J
else
G=os.clock()+k.RetryDelay
end
end)
end,
get=function()
return E
end,
isPending=function()
return F
end,
}
end
local D=C(function()
local D={}
for E,F in d:GetBundleDetailsAsync(k.BundleId).Items do
if F.Type=="Asset"and type(F.Id)=="number"and F.Id>0 then
D[F.Id]=tostring(F.Name or F.Id)
end
end
return if next(D)then D else nil
end)
local function E(F)
if not F then
return nil
end
local G=nil
if F:IsA("MeshPart")then
G=F
else
G=F:FindFirstChildOfClass("SpecialMesh")
end
return G and tonumber(string.match(G.MeshId,"(%d+)%s*$"))
end
local function F(G)
if not G then
return nil
end
if G:IsA("MeshPart")then
return{size=G.Size}
end
local H=G:FindFirstChildOfClass("SpecialMesh")
if H and H.MeshType==Enum.MeshType.FileMesh and H.MeshId~=""then
return{meshId=H.MeshId,scale=H.Scale}
end
return nil
end
local function G(H,I)
local J=Instance.new("HumanoidDescription")
J.Head=H
local K,L=pcall(function()
return a:CreateHumanoidModelFromDescriptionAsync(J,I)
end)
if not K then
K,L=pcall(function()
return a:CreateHumanoidModelFromDescription(J,I)
end)
end
J:Destroy()
if not K then
error(L,0)
end
local M=L:FindFirstChild("Head")
local N,O=E(M),F(M)
L:Destroy()
return N,O
end
local function H(I)
return C(function()
local J,K=G(k.DynamicHeadId,I)
if not J or J==G(0,I)then
return nil
end
return{mesh=J,shape=K}
end)
end
local I=H(Enum.HumanoidRigType.R6)
local J=H(Enum.HumanoidRigType.R15)
local function K(L)
return if L and L.RigType==Enum.HumanoidRigType.R15 then J else I
end
local L={}
local function M(N,O)
if N.size then
return N.size,false
end
local P=L[N.meshId]
if not P then
P=C(function()
local Q=d:CreateMeshPartAsync(Content.fromUri(N.meshId))
local R=Q.MeshSize
Q:Destroy()
return R
end)
L[N.meshId]=P
end
P.request(O)
local Q=P.get()
return Q and Q*N.scale,P.isPending()
end
local function N(O)
return string.format("%.2fx%.2fx%.2f",math.abs(O.X),math.abs(O.Y),math.abs(O.Z))
end
local function O(P,Q)
local R=1+k.HeadSizeTolerance
return math.abs(P.X)<=math.abs(Q.X)*R
and math.abs(P.Y)<=math.abs(Q.Y)*R
and math.abs(P.Z)<=math.abs(Q.Z)*R
end
local function P(Q)
local R={}
for S,T in k.BobHeadMeshIds do
R[T]=true
end
local S=Q.get()
if S then
R[S.mesh]=true
end
return R
end
function z(Q,R)
D.request(Q)
K(R).request(Q)
end
local function Q(R)
local S,T=pcall(function()
return R:GetAppliedDescription()
end)
if not S or not T then
return nil
end
local U={}
for V,W in B do
local X=T[W]
if X and X>0 then
table.insert(U,X)
end
end
pcall(function()
for V,W in T:GetDescendants()do
if W:IsA("BodyPartDescription")and W.AssetId>0 then
table.insert(U,W.AssetId)
end
end
end)
T:Destroy()
return U
end
local function R(S,T,U)
local V=D.get()
local W=P(U)
for X,Y in S or{}do
if Y==k.DynamicHeadId then
if next(W)==nil or W[T or 0]then
return"Bob - Dynamic Head"
end
elseif V and V[Y]then
return V[Y]
end
end
return nil
end
function A(S,T,U)
local V=K(T)
z(U,T)
local W=os.clock()
local X=W+k.CheckTimeout
local Y=k.SmallHead and k.Mode~="block"
local Z=U
while true do
local aa=S:FindFirstChild("Head")
local ab=E(aa)
if ab and P(V)[ab]then
return"match",l.byMesh
end
local ac=Q(T)
local ad=os.clock()>=X
local ae=D.isPending()or V.isPending()
local af=R(ac,ab,V)
if af and(ad or not V.isPending())then
return"match",af
end
local ag=nil
local ah=if Y and not af then F(aa)else nil
if ah then
local ai=V.get()
local aj,ak=M(ah,Z)
local al,am=Vector3.new(0.7,0.7,0.7),false
Z=false
if aj and al then
if O(aj,al)then
return"match",string.format(l.smallHead,N(aj))
end
ag=string.format(l.bigHead,N(aj),N(al))
else
ag=l.sizeUnknown
end
ae=ae or ak or am
end
local ai=(ac~=nil and#ac>0)
or t:HasAppearanceLoaded()
or os.clock()>=W+k.EmptyGrace
if ad or(ai and not ae and not af)then
if ac and D.get()then
return"nomatch",nil,ag
end
return"unknown"
end
task.wait(0.1)
end
end
end
local function aa(ab,ac,ad)
for ae,af in ab:GetDescendants()do
if af:IsA("BallSocketConstraint")and af.Attachment0 and af.Attachment1 then
local ag,ah=af.Attachment0.Parent,af.Attachment1.Parent
if(ag==ac and ah==ad)or(ag==ad and ah==ac)then
return af
end
end
end
return nil
end
local ab=Instance.new("Animation")
ab.AnimationId="rbxassetid://"..k.AnimationId
local function ac(ad,ae,af,ag,ah,ai)
local aj,ak=pcall(function()
return af:LoadAnimation(ab)
end)
if not aj then
return nil
end
ak.Priority=Enum.AnimationPriority.Action4
local function al()
ak:Play(0)
ak:AdjustSpeed(0)
ak:AdjustWeight(k.Weight,0)
end
al()
local am=aa(ad,ag,ah)
local B,C=true,false
local D=ah:FindFirstChild("Neck")
if D and not D:IsA("Motor6D")then
D=nil
end
local E,F=nil,nil
if D then
E,F=D.C0,D.C1
end
local G,H=nil,0
local I=ah:FindFirstChild("Neck")
local function J()
return t.Character~=ad
or not ad.Parent
or ae.Parent~=ad
or af.Parent~=ae
or ag.Parent~=ad
or ah.Parent~=ad
or ah:FindFirstChild("Neck")~=I
end
local K=b.PreSimulation:Connect(function()
if not D or C then
return
end
D.C0=E
D.C1=F
if G then
D.Transform=G
elseif ak.IsPlaying and ak.Length>0 then
H+=1
if H>=k.SettleFrames then
G=D.Transform
end
end
end)
local L=b.Heartbeat:Connect(function()
if ae.Health<=0 or J()then
ai()
return
end
if am and am.Enabled then
if not C then
C=true
ak:Stop(0)
end
local L=ag.CFrame
ag.CFrame=CFrame.new(L.Position+k.RagdollHeadOffset)*L.Rotation
elseif C then
C=false
al()
end
end)
task.spawn(function()
while B do
task.wait(0.1)
if B and not C then
if not ak.IsPlaying then
al()
elseif ak.WeightTarget<k.Weight then
ak:AdjustWeight(k.Weight,0)
end
end
end
end)
local function M()
if not B then
return
end
B=false
L:Disconnect()
K:Disconnect()
ak:Stop(0)
if D then
D.Transform=CFrame.identity
end
task.delay(0.3,function()
ak:Destroy()
end)
end
return ak,M
end
local ad,ae
do
local function af(ag)
ag.Transparency=1
for ah,ai in ag:GetChildren()do
if ai:IsA("Decal")then
ai.Transparency=1
end
end
end
local function ag(ah)
if ah:IsA("JointInstance")or ah:IsA("WeldConstraint")then
return ah.Part0,ah.Part1
elseif ah:IsA("Constraint")then
local ai,aj=ah.Attachment0,ah.Attachment1
return ai and ai.Parent,aj and aj.Parent
end
return nil,nil
end
local function ah(ai)
af(ai)
ai.LocalTransparencyModifier=1
end
local function ai(aj)
local ak=workspace.FallenPartsDestroyHeight
if ak~=ak or math.abs(ak)==math.huge then
ak=-500
end
return Vector3.new(aj.X,ak+k.VoidClearance,aj.Z)
end
local function aj(ak,al,am)
local B={}
local function C()
x(B)
end
local function D()
if t.Character~=ak or not ak:IsDescendantOf(game)then
C()
return
end
al()
am()
end
w(b.PreSimulation,D,B)
w(b.Heartbeat,D,B)
w(b.PreRender,am,B)
D()
return C
end
local function ak(al)
al.CanCollide=false
al.AssemblyLinearVelocity=Vector3.zero
al.AssemblyAngularVelocity=Vector3.zero
end
function ad(al,am)
local B=ai(am.Position)
local C=y("Part",{
Name="DeathView",
Anchored=true,
CanCollide=false,
CanTouch=false,
CanQuery=false,
Transparency=1,
Size=Vector3.new(1,1,1),
CFrame=am.CFrame,
Parent=workspace,
})
local D=workspace.CurrentCamera
if D then
D.CameraSubject=C
end
local E={}
local function F()
for G,H in E do
ah(H)
end
end
local G=aj(al,function()
table.clear(E)
for G,H in al:GetDescendants()do
if H:IsA("BasePart")then
table.insert(E,H)
ak(H)
if math.abs(H.CFrame.Position.Y-B.Y)>15 then
H.CFrame=CFrame.new(B)*H.CFrame.Rotation
end
end
end
end,F)
return function()
G()
C:Destroy()
end
end
function ae(al,am,B)
local C=workspace.CurrentCamera
if C then
C.CameraSubject=B
end
local D=CFrame.new(ai(am.Position))
local E={}
local function F(G)
return G~=am and G.Parent==al
end
local function G()
ah(am)
for H in E do
ah(H)
end
end
return aj(al,function()
for H,I in al:GetDescendants()do
local J,K=ag(I)
if J and K and(J==am or K==am)then
local L=if J==am then K else J
if F(L)or not L:IsDescendantOf(al)then
I.Enabled=false
elseif L~=am then
E[L]=true
end
end
end
ak(am)
am.CFrame=D
end,G)
end
end
local function af()
return y("UIStroke",{
Color=if n then m.lit else m.graphite,
Transparency=if n then 0.88 else 0,
Thickness=1,
ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
})
end
local function ag(ah)
return y("UICorner",{CornerRadius=UDim.new(0,ah)})
end
local function ah(ai,aj,ak)
return y("UIGradient",{Color=ColorSequence.new(ai,aj),Rotation=ak or 90})
end
local function ai(aj,ak,al)
local am=e:Create(aj,TweenInfo.new(ak,Enum.EasingStyle.Quint),al)
am:Play()
return am
end
local function aj(ak)
local al={
BackgroundTransparency=1,
Font=Enum.Font.Gotham,
TextColor3=m.white,
TextSize=12,
TextXAlignment=Enum.TextXAlignment.Left,
}
for am,B in ak do
al[am]=B
end
return y("TextLabel",al)
end
local function ak(al)
local am=string.format("%.0f",al)
repeat
local B
am,B=string.gsub(am,"^(%d+)(%d%d%d)","%1"..k.Thousands.."%2")
until B==0
return am
end
local function al(am)
for B,C in{{1e9,"B"},{1e6,"M"}}do
if am>=C[1]then
local D=math.floor(am/(C[1]/10))
local E=D%10
return ak((D-E)/10)..(if E>0 then k.Decimal..E else"")..C[2]
end
end
return ak(am)
end
local function am(B,C,D,E)
for F,G in D do
C[F]=G
end
return y(B,C,E)
end
local function B(C,D)
return am("TextButton",{
BackgroundColor3=m.charcoal,
AutoButtonColor=false,
Font=Enum.Font.GothamBold,
TextSize=11,
TextColor3=m.silver,
Text="",
},C,D or{ag(8),af()})
end
local function C(D,E)
return am("TextBox",{
BackgroundColor3=m.black,
ClearTextOnFocus=false,
Font=Enum.Font.Gotham,
TextSize=11,
TextColor3=m.white,
PlaceholderColor3=m.gray,
Text="",
},D,E or{ag(8),af()})
end
local function D(E,F)
return am("ScrollingFrame",{
BackgroundColor3=m.black,
CanvasSize=UDim2.fromOffset(0,0),
AutomaticCanvasSize=Enum.AutomaticSize.Y,
ScrollingDirection=Enum.ScrollingDirection.Y,
ScrollBarThickness=3,
ScrollBarImageColor3=m.gray,
},E,F or{ag(8)})
end
local function E(F,G,H)
return y("Frame",{
Name=G,
Position=UDim2.fromOffset(0,r),
Size=UDim2.new(1,0,0,s[H].height-r),
BackgroundTransparency=1,
Visible=false,
Parent=F,
})
end
local F
do
local G={
["play"]={16898613699,918,257},
["pause"]={16898613699,0,771},
["x"]={16898613869,869,906},
["minus"]={16898613613,771,196},
["plus"]={16898613699,257,918},
["arrow-left"]={16898612629,98,918},
["arrow-right"]={16898612629,453,820},
["chevron-right"]={16898612819,869,759},
["shopping-cart"]={16898613777,869,257},
["eye"]={16898613353,771,563},
["check"]={16898612819,710,869},
["smile"]={16898613777,869,563},
["backpack"]={16898612629,710,869},
["chevron-left"]={16898612819,404,967},
["copy"]={16898613044,918,612},
["search"]={16898613699,918,857},
["square"]={16898613777,869,710},
["square-check"]={16898613777,563,918},
["loader-circle"]={16898613509,771,906},
["star"]={16898613777,967,147},
["settings"]={16898613777,771,257},
["layout-grid"]={16898613509,918,404},
["heart"]={16898613509,661,771},
["sliders-horizontal"]={16898613777,820,355},
["trash-2"]={16898613869,257,918},
["info"]={16898613509,612,869},
["package"]={16898613613,918,196},
["users"]={16898613869,967,98},
["shirt"]={16898613777,98,771},
["shopping-bag"]={16898613777,49,820},
}
function F(H,I,J,K)
local L=G[I]
return y("ImageLabel",{
Name=I,
AnchorPoint=Vector2.new(0.5,0.5),
Position=UDim2.fromScale(0.5,0.5),
Size=UDim2.fromOffset(J,J),
BackgroundTransparency=1,
Image=string.format("rbxassetid://%.0f",L[1]),
ImageRectOffset=Vector2.new(L[2],L[3]),
ImageRectSize=Vector2.new(48,48),
ImageColor3=K,
Parent=H,
})
end
end
local G:any={}
do
local H={
"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg","Shirt","Pants","GraphicTShirt","Face",
"ClimbAnimation","FallAnimation","IdleAnimation","JumpAnimation","MoodAnimation","RunAnimation",
"SwimAnimation","WalkAnimation",
}
local I={"HeadColor","TorsoColor","LeftArmColor","RightArmColor","LeftLegColor","RightLegColor"}
local J={"BodyTypeScale","DepthScale","HeadScale","HeightScale","ProportionScale","WidthScale"}
local K={
[2]="TShirt",[8]="Hat",[11]="Shirt",[12]="Pants",[17]="Head",[18]="Face",[19]="Gear",
[27]="Torso",[28]="RightArm",[29]="LeftArm",[30]="LeftLeg",[31]="RightLeg",
[41]="HairAccessory",[42]="FaceAccessory",[43]="NeckAccessory",[44]="ShoulderAccessory",
[45]="FrontAccessory",[46]="BackAccessory",[47]="WaistAccessory",[48]="ClimbAnimation",
[50]="FallAnimation",[51]="IdleAnimation",[52]="JumpAnimation",[53]="RunAnimation",
[54]="SwimAnimation",[55]="WalkAnimation",[61]="EmoteAnimation",[64]="TShirtAccessory",
[65]="ShirtAccessory",[66]="PantsAccessory",[67]="JacketAccessory",[68]="SweaterAccessory",
[69]="ShortsAccessory",[70]="LeftShoeAccessory",[71]="RightShoeAccessory",
[72]="DressSkirtAccessory",[76]="EyebrowAccessory",[77]="EyelashAccessory",[78]="MoodAnimation",
[79]="DynamicHead",
}
local L={DynamicHead="Head",TShirt="GraphicTShirt"}
for M,N in H do
if N~="GraphicTShirt"then
L[N]=N
end
end
local M={Hat="Hat"}
local N={Hat=true}
local O={}
for P,Q in{"Hair","Face","Neck","Shoulder","Front","Back","Waist"}do
M[Q.."Accessory"],N[Q]=Q,true
end
for P,Q in{
"TShirt","Shirt","Pants","Jacket","Sweater","Shorts","LeftShoe","RightShoe","DressSkirt",
"Eyebrow","Eyelash",
}do
M[Q.."Accessory"],N[Q],O[Q]=Q,true,true
end
local P={163/255,162/255,165/255}
local Q=3
local R=30
local function S(T)
return type(T)=="number"and T>=1 and T<2^53 and T%1==0
end
G.isId=S
function G.typeName(T)
if type(T)=="number"then
return K[T]
end
if T==nil then
return nil
end
local U=string.match(tostring(T),"([%a]+)$")
return if U=="TeeShirt"then"TShirt"elseif U=="TeeShirtAccessory"then"TShirtAccessory"else U
end
function G.wearable(T)
return T~=nil and(L[T]~=nil or M[T]~=nil)
end
function G.empty()
return{ids={},wear={},colors={},scales={}}
end
function G.clean(T)
if type(T)~="table"or type(T.ids)~="table"or type(T.wear)~="table"then
return nil
end
local U=G.empty()
for V,W in H do
if S(T.ids[W])then
U.ids[W]=T.ids[W]
end
end
for V,W in T.wear do
if type(W)=="table"and S(W.id)and N[W.kind]and#U.wear<R then
local X=W.layered==true
table.insert(U.wear,{
id=W.id,
kind=W.kind,
layered=X,
order=if X and type(W.order)=="number"then W.order else nil,
puff=if X and type(W.puff)=="number"then W.puff else nil,
})
end
end
for V,W in I do
local X=type(T.colors)=="table"and T.colors[W]
if type(X)=="table"then
local Y,Z,an=X[1],X[2],X[3]
local function ao(ap)
return type(ap)=="number"and ap>=0 and ap<=1
end
if ao(Y)and ao(Z)and ao(an)then
U.colors[W]={Y,Z,an}
end
end
end
for an,ao in J do
local ap=type(T.scales)=="table"and T.scales[ao]
if type(ap)=="number"and ap>=0 and ap<=5 then
U.scales[ao]=ap
end
end
return U
end
function G.read(an)
local ao=G.empty()
local function ap(T)
local U,V=pcall(function()
return an[T]
end)
return if U then V else nil
end
for T,U in H do
local V=ap(U)
if S(V)then
ao.ids[U]=V
end
end
local T,U=pcall(function()
return an:GetAccessories(true)
end)
for V,W in if T and type(U)=="table"then U else{}do
local X=G.typeName(W.AccessoryType)
if S(W.AssetId)and X and N[X]and#ao.wear<R then
local Y=W.IsLayered==true
table.insert(ao.wear,{
id=W.AssetId,
kind=X,
layered=Y,
order=if Y then W.Order else nil,
puff=if Y then W.Puffiness else nil,
})
end
end
for V,W in I do
local X=ap(W)
if X then
ao.colors[W]={X.R,X.G,X.B}
end
end
for V,W in J do
local X=ap(W)
if type(X)=="number"then
ao.scales[W]=X
end
end
return ao
end
function G.describe(an)
local ao=Instance.new("HumanoidDescription")
for ap,T in an.ids do
ao[ap]=T
end
for ap,T in I do
local U=an.colors[T]or P
ao[T]=Color3.new(U[1],U[2],U[3])
end
for ap,T in an.scales do
ao[ap]=T
end
local ap={}
for T,U in an.wear do
table.insert(ap,{
AssetId=U.id,
AccessoryType=Enum.AccessoryType[U.kind],
IsLayered=U.layered,
Order=if U.layered then U.order or T else nil,
Puffiness=if U.layered then U.puff else nil,
})
end
ao:SetAccessories(ap,true)
return ao
end
local function an(ao)
return{
ids=table.clone(ao.ids),
wear=table.clone(ao.wear),
colors=table.clone(ao.colors),
scales=table.clone(ao.scales),
}
end
function G.has(ao,ap)
for T,U in ao.ids do
if U==ap then
return true
end
end
for T,U in ao.wear do
if U.id==ap then
return true
end
end
return false
end
function G.remove(ao,ap)
local T=an(ao)
for U,V in ao.ids do
if V==ap then
T.ids[U]=nil
end
end
for U=#T.wear,1,-1 do
if T.wear[U].id==ap then
table.remove(T.wear,U)
end
end
return T
end
function G.add(ao,ap,T)
if not G.wearable(T)then
return nil
end
local U=L[T]
if U then
local V=an(ao)
V.ids[U]=ap
return V
end
local V=G.remove(ao,ap)
local W=M[T]
local X,Y=0,0
for Z=#V.wear,1,-1 do
local aq=V.wear[Z]
if aq.kind==W then
X+=1
if X>=(if O[W]==true then 3 else 10)then
table.remove(V.wear,Z)
continue
end
end
if aq.layered then
Y=math.max(Y,aq.order or Z)
end
end
if#V.wear>=R then
table.remove(V.wear,1)
end
local aq=O[W]==true
table.insert(V.wear,{id=ap,kind=W,layered=aq,order=if aq then Y+1 else nil})
return V
end
function G.merge(ao,ap)
local aq,T=an(ao),{}
for U,V in ap.ids do
aq.ids[U]=V
table.insert(T,V)
end
for U,V in ap.wear do
local W=if V.kind=="Hat"then"Hat"else V.kind.."Accessory"
aq=G.add(aq,V.id,W)or aq
table.insert(T,V.id)
end
return aq,T
end
function G.list(ao)
local ap={}
for aq,T in H do
if ao.ids[T]then
local U=if T=="GraphicTShirt"then"TShirt"else T
table.insert(ap,{id=ao.ids[T],slot=T,type=U})
end
end
for aq,T in ao.wear do
local U=if T.kind=="Hat"then"Hat"else T.kind.."Accessory"
table.insert(ap,{id=T.id,slot=T.kind,type=U})
end
return ap
end
function G.pretty(ao)
local ap=string.gsub(ao,"(%l)Accessory$","%1")
return(string.gsub(ap,"(%l)(%u)","%1 %2"))
end
end
local an,ao,ap,aq
do
an=type(writefile)=="function"and type(readfile)=="function"
local H=an
function ao(I)
if type(I)~="table"then
return nil
end
local J,K=I.userId,I.name
if type(J)~="number"or not(J>=1 and J<2^53 and J%1==0)then
return nil
end
if type(K)~="string"or K==""or#K>60 then
return nil
end
local L=I.display
if type(L)~="string"or L==""or#L>60 then
L=K
end
return{userId=J,name=K,display=L}
end
local function I(J)
return type(J)=="string"and J~=""and#J<=160
end
local J={robux=true,free=true,offsale=true,limited=true,noPrice=true}
local function K(L)
return L==""
or(type(L)=="string"and(pcall(function()
return Enum.KeyCode[L]
end)))
end
local function L(M,N)
local function O(P)
return if type(P)=="table"then P else{}
end
local P={}
for Q,R in O(N.outfits)do
if
type(R)=="table"
and G.isId(R.id)
and not P[R.id]
and I(R.name)
and#M.outfits<k.OutfitLimit
then
local S=G.clean(R.outfit)
if S then
P[R.id]=true
table.insert(M.outfits,{id=R.id,name=R.name,outfit=S})
end
end
end
if G.isId(N.r15)and P[N.r15]then
M.r15=N.r15
end
if N.r15Mode=="bob"or N.r15Mode=="always"then
M.r15Mode=N.r15Mode
end
local Q=N.wornOutfit
if not M.worn and type(Q)=="table"and I(Q.name)then
local R=G.clean(Q.outfit)
if R then
M.wornOutfit={name=Q.name,outfit=R}
end
end
for R,S in O(N.liked)do
if
type(S)=="table"
and G.isId(S.id)
and(S.kind=="asset"or S.kind=="bundle")
and I(S.name)
and#M.liked<k.LikedLimit
then
table.insert(M.liked,{
id=S.id,
kind=S.kind,
name=S.name,
type=if I(S.type)then S.type else nil,
sale=if J[S.sale]then S.sale else"noPrice",
price=if type(S.price)=="number"and S.price>=0 then S.price else nil,
})
end
end
M.keysCleared=true
for R in k.Keys do
local S=N.keysCleared and O(N.keys)[R]
if K(S)then
M.keys[R]=S
end
end
if N.float=="hidden"or N.float=="always"or N.float=="off"then
M.float=N.float
end
if type(N.keepMoving)=="boolean"then
M.keepMoving=N.keepMoving
end
if type(N.emoteSpeed)=="number"and N.emoteSpeed>=0.25 and N.emoteSpeed<=3 then
M.emoteSpeed=N.emoteSpeed
end
for R,S in O(N.recent)do
if
type(S)=="table"
and G.isId(S.id)
and S.kind=="asset"
and I(S.name)
and I(S.type)
and#M.recent<8
then
table.insert(M.recent,{
id=S.id,
kind=S.kind,
name=S.name,
type=S.type,
sale=if J[S.sale]then S.sale else"noPrice",
price=if type(S.price)=="number"and S.price>=0 then S.price else nil,
})
end
end
end
local function M(N)
local O={
version=1,
autoRun=k.AutoRun,
copyAnimations=k.CopyAnimations,
copyEmotes=k.CopyEmotes,
worn=nil,
saved={},
outfits={},
r15=nil,
r15Mode=k.R15Mode,
wornOutfit=nil,
liked={},
keys=table.clone(k.Keys),
float=k.Float,
keepMoving=false,
emoteSpeed=1,
recent={},
}
if type(N)~="table"then
return O
end
for P,Q in{"autoRun","copyAnimations","copyEmotes"}do
if type(N[Q])=="boolean"then
O[Q]=N[Q]
end
end
O.worn=ao(N.worn)
if type(N.saved)=="table"then
local P={}
for Q,R in N.saved do
local S=ao(R)
if S and not P[S.userId]and#O.saved<k.SavedLimit then
P[S.userId]=true
table.insert(O.saved,S)
end
end
end
L(O,N)
return O
end
local function N()
if not an then
return M(nil)
end
local O
if type(isfile)=="function"then
local P,Q=pcall(isfile,k.SaveFile)
O=not P or Q==true
else
O=pcall(readfile,k.SaveFile)
end
if not O then
return M(nil)
end
local P,Q=pcall(readfile,k.SaveFile)
if not P then
H=false
return M(nil)
end
local R,S=pcall(function()
return g:JSONDecode(Q)
end)
if not R or type(S)~="table"then
H=pcall(writefile,k.BackupFile,Q)
return M(nil)
end
if type(S.version)=="number"and S.version>1 then
H=false
end
return M(S)
end
ap=N()
function aq()
if not H then
return false
end
return(pcall(function()
writefile(k.SaveFile,g:JSONEncode(ap))
end))
end
end
local H,I,J,K,L,M
do
local N="https://users.roblox.com/v1/users/search?keyword=%s&limit=%d"
local O="https://groups.roblox.com/v1/groups/search?keyword=%s&prioritizeExactMatch=true&limit=%d"
local function P(Q)
return(string.gsub(Q,"[^%w%-_%.~]",function(R)
return string.format("%%%02X",string.byte(R))
end))
end
local function Q(R)
local S=request or http_request or(syn and syn.request)or(http and http.request)
if S then
local T,U=pcall(S,{Url=R,Method="GET"})
if not T or type(U)~="table"then
return nil,"failed"
end
return tonumber(U.StatusCode or U.status_code),U.Body or U.body
end
local T,U=pcall(function()
return __rvT1_1.get(R)
end)
if T and type(U)=="string"then
return 200,U
end
return nil,"unsupported"
end
local function R(S)
if type(S)~="table"or type(S.data)~="table"then
return nil
end
local T={}
for U,V in S.data do
if type(V)=="table"and#T<k.SearchLimit then
local W=ao({userId=V.id,name=V.name,display=V.displayName})
if W then
table.insert(T,W)
end
end
end
return T
end
local function S(T)
if type(T)~="table"or type(T.data)~="table"then
return nil
end
local U={}
for V,W in T.data do
if
type(W)=="table"
and G.isId(W.id)
and type(W.name)=="string"
and W.name~=""
and#U<k.GroupSearchLimit
then
local X=if type(W.memberCount)=="number"then W.memberCount else 0
table.insert(U,{userId=W.id,name=W.name,members=X})
end
end
return U
end
local T={}
local U=0
local function V(W,X)
if T[W]then
return T[W]
end
if os.clock()<U then
return nil,l.searchBusy
end
local Y,Z=Q(W)
if Y==nil then
return nil,if Z=="unsupported"then l.searchUnsupported else string.format(l.searchFailed,"no answer")
end
if Y==429 then
U=os.clock()+k.SearchCooldown
return nil,l.searchBusy
end
if Y~=200 then
return nil,string.format(l.searchFailed,tostring(Y))
end
local ar,as=pcall(function()
return g:JSONDecode(Z)
end)
local at=if ar then X(as)else nil
if not at then
return nil,string.format(l.searchFailed,"bad answer")
end
T[W]=at
return at
end
function H(ar)
return V(string.format(N,P(ar),k.SearchLimit),R)
end
function I(ar)
return V(string.format(O,P(ar),k.GroupSearchLimit),S)
end
local ar="https://inventory.roblox.com/v2/users/%.0f/inventory?assetTypes=%s&limit=100&sortOrder=Desc"
local function as(at)
if type(at)~="table"or type(at.data)~="table"then
return nil
end
local W={}
for X,Y in at.data do
if type(Y)=="table"and G.isId(Y.assetId)and type(Y.assetName or Y.name)=="string"then
table.insert(W,{
id=Y.assetId,
kind="asset",
name=Y.assetName or Y.name,
type=if type(Y.assetType)=="string"then Y.assetType else nil,
})
end
end
local X=if type(at.nextPageCursor)=="string"and at.nextPageCursor~=""then at.nextPageCursor else nil
return{items=W,cursor=X}
end
function L(at,W,X)
local Y,Z=1,nil
if X then
local au,av=string.match(X,"^(%d+)|(.*)$")
Y=tonumber(au)or 1
Z=if av and av~=""then av else nil
end
local au,av,aw,ax={},0,false,nil
while Y<=#W and av<40 and#au<60 do
local ay=string.format(ar,at,W[Y])
if Z then
ay..="&cursor="..P(Z)
end
local az,aA=V(ay,as)
av+=1
if not az then
ax=aA
if aA==string.format(l.searchFailed,"400")then
Y,Z=Y+1,nil
else
break
end
else
aw=true
for aB,aC in az.items do
table.insert(au,aC)
end
if az.cursor then
Z=az.cursor
else
Y,Z=Y+1,nil
end
end
end
if ax and not aw then
local ay=string.match(ax,"(%d%d%d)$")
if ax==string.format(l.searchFailed,"403")then
ax=l.invPrivate
elseif ax==string.format(l.searchFailed,"404")then
ax=l.invNoUser
elseif ax==string.format(l.searchFailed,"400")then
ax=string.format(l.invRefused,ay or"400")
elseif ax==l.searchUnsupported then
ax=l.invUnsupported
end
return nil,nil,ax
end
if Y>#W then
return au,nil
end
return au,Y.."|"..(Z or"")
end
local at="https://api.rolimons.com/items/v1/itemdetails"
local au,av=nil,-1000
local function aw(ax)
if type(ax)~="table"or type(ax.items)~="table"then
return nil
end
local ay={}
for az in ax.items do
local aA=tonumber(az)
if aA then
ay[aA]=true
end
end
return ay
end
function M(ax)
if not au and os.clock()-av>120 then
local ay=V(at,aw)
if ay then
au=ay
else
av=os.clock()
end
end
if not au then
return nil
end
return au[ax]==true
end
function J(ax)
local ay=string.match(ax,"^%s*(.-)%s*$")
return string.lower((string.gsub(ay,"^@","")))
end
function K(ax)
local ay={}
for az,aA in a:GetPlayers()do
if
aA~=t
and(
ax==""
or string.sub(string.lower(aA.Name),1,#ax)==ax
or string.sub(string.lower(aA.DisplayName),1,#ax)==ax
or tostring(aA.UserId)==ax
)
then
table.insert(ay,{userId=aA.UserId,name=aA.Name,display=aA.DisplayName})
end
end
table.sort(ay,function(az,aA)
return string.lower(az.name)<string.lower(aA.name)
end)
return ay
end
end
local ar,as,at,au,av,aw,ax
do
local ay="VisualAvatarClone"
local az="BobHeadDownAvatar"
local aA=1.65
local aB=Vector3.new(0,1.5,0)
local aC={}
for N,O in
string.split(
"Head,HumanoidRootPart,Torso,UpperTorso,LowerTorso,Left Arm,Right Arm,Left Leg,Right Leg,"
.."LeftUpperArm,LeftLowerArm,LeftHand,RightUpperArm,RightLowerArm,RightHand,"
.."LeftUpperLeg,LeftLowerLeg,LeftFoot,RightUpperLeg,RightLowerLeg,RightFoot",
","
)
do
aC[O]=true
end
function ar(N)
local O=string.gsub(N,"^@","")
if string.match(O,"^%d+$")then
local P=tonumber(O)
local Q,R=pcall(function()
return a:GetNameFromUserIdAsync(P)
end)
return P,if Q then R else O
end
for P,Q in a:GetPlayers()do
if string.lower(Q.Name)==string.lower(O)then
return Q.UserId,Q.Name
end
end
local P,Q=pcall(function()
return a:GetUserIdFromNameAsync(O)
end)
if P and Q then
return Q,O
end
return nil
end
as=8
function at(N,O)
return N.Slot<O.Slot
end
local function N(O)
local P={}
pcall(function()
local Q=O:GetEmotes()
local R=O:GetEquippedEmotes()
table.sort(R,at)
for S,T in R do
local U=Q[T.Name]
if U and U[1]and#P<as then
table.insert(P,{name=T.Name,ids=table.clone(U)})
end
end
end)
return P
end
function au(O)
local P=string.gsub(tostring(O or"empty result"),"^.-:%d+: ","")
return if#P>48 then string.sub(P,1,45).."..."else P
end
local function O()
local P=nil
return function(Q)
local R,S=pcall(Q)
if not R then
P=P or S
end
return if R then S else nil
end,function()
return P
end
end
function av(P,Q)
local R,S=O()
local T=R(function()
return a:CreateHumanoidModelFromDescriptionAsync(P,Q)
end)or R(function()
return a:CreateHumanoidModelFromDescription(P,Q)
end)
if not T then
P:Destroy()
return nil,string.format(l.failedRig,au(S()))
end
pcall(function()
local U=T:FindFirstChildOfClass("BodyColors")or y("BodyColors",{Parent=T})
for V,W in{"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}do
U[W.."Color3"]=P[W.."Color"]
end
end)
local U=N(P)
local V=G.read(P)
P:Destroy()
return T,U,V
end
function aw(P,Q)
local R,S=O()
local T=R(function()
return a:GetHumanoidDescriptionFromUserIdAsync(P)
end)or R(function()
return a:GetHumanoidDescriptionFromUserId(P)
end)
if not T then
return nil,string.format(l.failedData,au(S()))
end
return av(T,Q)
end
local function P(Q)
Q.CanCollide=false
Q.CanTouch=false
Q.CanQuery=false
Q.Massless=true
end
local function Q(R)
if R:IsA("Motor6D")then
return R.Part0,R.Part1,R.C0,R.C1
elseif R:IsA("AnimationConstraint")then
local S,T=R.Attachment0,R.Attachment1
if S and T then
return S.Parent,T.Parent,S.CFrame,T.CFrame
end
end
return nil
end
local function R(S,T)
local U,V=S.Name,T.Name
return if U<V then U.."|"..V else V.."|"..U
end
local function S(T)
local U={}
local function V(W)
return W~=nil and W.Parent==T and aC[W.Name]==true
end
for W,X in T:GetDescendants()do
local Y,Z=Q(X)
if V(Y)and V(Z)then
local aD=R(Y,Z)
if not U[aD]or(X.Enabled and not U[aD].Enabled)then
U[aD]=X
end
end
end
return U
end
local function aD(T)
local U,V={},{}
for W,X in T:GetDescendants()do
local Y,Z=Q(X)
if Y and Z then
if X:IsA("Motor6D")then
U[R(Y,Z)]=true
else
table.insert(V,X)
end
end
end
for W,X in V do
local Y,Z,aE,aF=Q(X)
local aG=R(Y,Z)
if not U[aG]then
U[aG]=true
local aH=Instance.new("Motor6D")
aH.Name=X.Name
aH.C0,aH.C1=aE,aF
aH.Part0,aH.Part1=Y,Z
aH.Parent=Z
end
X:Destroy()
end
end
local function aE(aF,aG)
local aH=aF:FindFirstChildOfClass("Humanoid")
if aH then
aH.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
aH.RequiresNeck=false
aH.AutomaticScalingEnabled=false
pcall(function()
aH.EvaluateStateMachine=false
end)
pcall(function()
for T,U in Enum.HumanoidStateType:GetEnumItems()do
if U~=Enum.HumanoidStateType.None then
aH:SetStateEnabled(U,false)
end
end
aH:ChangeState(Enum.HumanoidStateType.None)
end)
end
aD(aF)
for T,U in aF:GetDescendants()do
if U:IsA("BasePart")then
U.Anchored=U==aG
P(U)
elseif U:IsA("BaseScript")then
U.Disabled=true
end
end
end
local function aF(aG,aH,T)
local U={}
local function V(W)
if W:IsA("BasePart")then
table.insert(U,W)
P(W)
end
end
for W,X in aH:GetDescendants()do
V(X)
end
for W,X in aG:GetChildren()do
if X:IsA("BasePart")and aC[X.Name]then
for Y,Z in U do
y("NoCollisionConstraint",{Part0=Z,Part1=X,Parent=Z})
end
end
end
w(aH.DescendantAdded,V,T)
w(b.PreSimulation,function()
for W,X in U do
P(X)
end
end,T)
end
local function aG(aH,T)
for U,V in aH:GetDescendants()do
if V:IsA("BasePart")or V:IsA("Decal")then
pcall(function()
V.LocalTransparencyModifier=if T then 1 else 0
end)
end
end
end
local function aH(T)
local U=nil
for V,W in{"LeftFoot","RightFoot","Left Leg","Right Leg"}do
local X=T:FindFirstChild(W)
if X and X:IsA("BasePart")then
local Y=X.Size/2
for Z,aI in{-Y.X,Y.X}do
for aJ,aK in{-Y.Y,Y.Y}do
for aL,aM in{-Y.Z,Y.Z}do
local aN=X.CFrame:PointToWorldSpace(Vector3.new(aI,aK,aM)).Y
U=if U then math.min(U,aN)else aN
end
end
end
end
end
return U
end
local function aI(aJ,aK,aL)
local aM=S(aJ)
local aN={}
for T,U in S(aK)do
local V=aM[T]
if V and U:IsA("Motor6D")then
local W,X,Y,Z=Q(V)
aL[V]=aL[V]or(if W.Name==U.Part0.Name then Y else Z)
local aO=U.Part0.Name=="Head"or U.Part1.Name=="Head"
table.insert(aN,{source=V,target=U,rest=aL[V],neck=aO})
end
end
return aN
end
local function aJ(aK,aL)
for aM,aN in aK do
local aO,T,U,V=Q(aN.source)
local W=aN.target
if aL and aN.neck then
W.Transform=CFrame.identity
elseif aO and T and W.Part0 then
if aO.Name~=W.Part0.Name then
aO,T,V=T,aO,U
end
W.Transform=(aO.CFrame*aN.rest):Inverse()*(T.CFrame*V)
end
end
end
local function aK(aL,aM)
local aN=aL
while aN and aN.Parent~=aM do
aN=aN.Parent
end
if not aN then
return false
end
if aN:IsA("Accoutrement")then
return true
end
if not(aN:IsA("BasePart")and aC[aN.Name])then
return false
end
return aL==aN or aL:IsA("Decal")
end
function ax(aL,aM,aN)
local aO=aL:FindFirstChild("HumanoidRootPart")
assert(aO,"character has no root part")
local T=aM:Clone()
T.Name=ay
local U,V={},{}
local W,X=false,false
local Y={character=aL}
local function Z(aP)
if not aK(aP,aL)then
return
end
local aQ=nil
if aP:IsA("BasePart")then
aQ="LocalTransparencyModifier"
elseif aP:IsA("Decal")then
aQ="Transparency"
else
return
end
if not V[aP]then
V[aP]={property=aQ,value=aP[aQ]}
end
aP[aQ]=1
end
function Y.maintain()
return T.Parent==workspace and aO.Parent==aL
end
function Y.remove()
if W then
W=false
b:UnbindFromRenderStep(az)
end
x(U)
T:Destroy()
for aP,aQ in V do
pcall(function()
aP[aQ.property]=aQ.value
end)
end
table.clear(V)
end
local aP,aQ=pcall(function()
local aP=T:FindFirstChild("HumanoidRootPart")
assert(aP,"the avatar rig has no root part")
aE(T,aP)
aF(aL,T,U)
aG(T,true)
aP.CFrame=aO.CFrame+Vector3.new(0,100,0)
T.Parent=workspace
b.Heartbeat:Wait()
assert(Y.maintain(),"the avatar rig was removed")
aP.CFrame=aO.CFrame
local aQ,aR=aH(aL),aH(T)
local aS=Vector3.new(0,if aQ and aR then aQ-aR else 0,0)
local aT={}
local aU=aI(aL,T,aT)
local aV=false
w(aL.DescendantAdded,function(aW)
if aW:IsA("Motor6D")or aW:IsA("AnimationConstraint")or aC[aW.Name]then
aV=true
end
end,U)
w(b.PreSimulation,function()
if aV then
aV=false
aU=aI(aL,T,aT)
end
pcall(aJ,aU,aN())
end,U)
local aW=nil
pcall(function()
aW=UserSettings():GetService("UserGameSettings")
end)
local function aX()
local aY=aO.CFrame
local aZ=workspace.CurrentCamera
local a_=aL:FindFirstChildOfClass("Humanoid")
local a0,a1=pcall(function()
return aW.RotationType
end)
if
not(a0 and aZ and a_)
or a1~=Enum.RotationType.CameraRelative
or aZ.CameraSubject~=a_
or not a_.AutoRotate
or a_.Sit
or a_.PlatformStand
or a_:GetState()==Enum.HumanoidStateType.Climbing
or aY.UpVector.Y<0.99
then
return aY
end
local a2=aZ.CFrame.LookVector
local a3=Vector3.new(a2.X,0,a2.Z)
if a3.Magnitude<0.01 then
return aY
end
return CFrame.lookAt(aY.Position,aY.Position+a3)
end
local function aY()
if Y.maintain()then
aP.CFrame=aX()+aS
end
end
w(aO:GetPropertyChangedSignal("CFrame"),aY,U)
w(b.PreRender,aY,U)
local function aZ()
if not Y.maintain()then
return
end
aY()
for a_,a0 in V do
if a_.Parent then
a_[a0.property]=1
end
end
local a_=workspace.CurrentCamera
local a0=aL:FindFirstChild("Head")
local a1=aL:FindFirstChildOfClass("Humanoid")
local a2=a_~=nil
and a0~=nil
and a_.CameraSubject==a1
and math.min(
(a_.CFrame.Position-a0.Position).Magnitude,
(a_.CFrame.Position-aO.CFrame:PointToWorldSpace(aB)).Magnitude
)
<=aA
if a2~=X then
X=a2
aG(T,a2)
end
end
for a_,a0 in aL:GetDescendants()do
Z(a0)
end
w(aL.DescendantAdded,Z,U)
aG(T,false)
b:BindToRenderStep(az,Enum.RenderPriority.Last.Value+1,aZ)
W=true
aZ()
end)
if not aP then
Y.remove()
error(aQ,0)
end
return Y
end
end
local ay,az
do
local aA={"idle","walk","run","jump","fall","climb","swim","swimidle","mood"}
local aB=0.1
local function aC(aD)
local aE={}
for aF,aG in aD:GetChildren()do
if aG:IsA("Animation")and aG.AnimationId~=""then
table.insert(aE,aG)
end
end
table.sort(aE,function(aF,aG)
return aF.Name<aG.Name
end)
return aE
end
local function aD(aE,aF)
local aG={}
pcall(function()
local aH={}
for aI,aJ in aE:GetDescendants()do
if aJ:IsA("Animation")then
aH[aJ.AnimationId]=true
end
end
local aI=aF:FindFirstChildOfClass("Animator")
for aJ,aK in aI:GetPlayingAnimationTracks()do
local aL=aK.Animation
if aL and aL.AnimationId~=ab.AnimationId then
local aM=aL:IsDescendantOf(aE)or aH[aL.AnimationId]==true
if aM or aK.Priority==Enum.AnimationPriority.Core then
table.insert(aG,{track=aK,emote=not aM})
end
end
end
end)
return aG
end
local function aE(aF,aG)
for aH,aI in aD(aF,aG)do
pcall(function()
aI.track:Stop(0)
end)
end
end
local function aF(aG,aH,aI)
local aJ=aG:IsA("BaseScript")and not aG.Disabled and aH.Health>0
if aJ then
aG.Disabled=true
end
if aH.Health>0 then
aE(aG,aH)
end
if aI then
pcall(aI)
end
if aJ then
task.delay(aB,function()
aE(aG,aH)
aG.Disabled=false
end)
end
end
local function aG(aH,aI)
local aJ=aH:FindFirstChild("Animate")
if not aJ then
return
end
for aK,aL in aD(aJ,aI)do
if aL.emote then
aF(aJ,aI)
return
end
end
end
function ay(aH,aI,aJ)
if aI.RigType~=Enum.HumanoidRigType.R15 then
return nil,"animationsR15"
end
local aK=aH:FindFirstChild("Animate")
local aL=aJ:FindFirstChild("Animate")
if not aK or not aL then
return nil,"animationsUnsupported"
end
local aM,aN={},0
for aO,aP in aA do
local aQ,aR=aK:FindFirstChild(aP),aL:FindFirstChild(aP)
local aS=aR and aC(aR)
if aQ and aS and aS[1]then
for aT,aU in aC(aQ)do
local aV=aS[1]
for aW,aX in aS do
if aX.Name==aU.Name then
aV=aX
break
end
end
aN+=1
if aV.AnimationId~=aU.AnimationId then
table.insert(aM,{animation=aU,old=aU.AnimationId,new=aV.AnimationId})
end
end
end
end
if aN==0 then
return nil,"animationsUnsupported"
end
if#aM>0 then
aF(aK,aI,function()
for aO,aP in aM do
aP.animation.AnimationId=aP.new
end
end)
end
local aO={home=aK}
function aO.restore()
local aP={}
for aQ,aR in aM do
if aR.animation.AnimationId==aR.new then
table.insert(aP,aR)
end
end
if#aP>0 then
aF(aK,aI,function()
for aQ,aR in aP do
aR.animation.AnimationId=aR.old
end
end)
end
end
return aO,if#aM>0 then"animationsCopied"else"animationsSame"
end
function az(aH,aI,aJ)
if aI.RigType~=Enum.HumanoidRigType.R15 then
return nil,"emotesR15"
end
if#aJ==0 then
return nil,"emotesNone"
end
local aK=aI:FindFirstChildOfClass("HumanoidDescription")
if not aK then
return nil,"emotesUnsupported"
end
local aL,aM,aN=pcall(function()
return aK:GetEmotes(),aK:GetEquippedEmotes()
end)
if not aL then
return nil,"emotesUnsupported"
end
table.sort(aN,at)
local aO,aP,aQ,aR=table.clone(aM),{},{},{}
for aS,aT in aJ do
aO[aT.name]=aT.ids
aQ[aT.name]=true
table.insert(aP,aT.name)
end
for aS,aT in aN do
table.insert(aR,aT.Name)
if not aQ[aT.Name]and#aP<as then
table.insert(aP,aT.Name)
end
end
local function aS()
pcall(function()
aK:SetEmotes(aM)
end)
pcall(function()
aK:SetEquippedEmotes(aR)
end)
end
local aT=pcall(function()
aK:SetEmotes(aO)
aK:SetEquippedEmotes(aP)
end)
if not aT then
aS()
return nil,"emotesRefused"
end
local aU={home=aK,count=#aJ}
function aU.restore()
aG(aH,aI)
aS()
end
return aU,"emotes"
end
end
local aA,aB,aC,aD,aE
local aF,aG,aH,aI,aJ,aK
local aL,aM,aN,aO,aP
local aQ,aR,aS,aT,aU,aV
local aW,aX,aY,aZ,a_,a0
local a1,a2,a3,N,O
local P,Q,R,S
local T:any={
items={
{key="Head",kind="asset",id=k.DynamicHeadId,name=l.shopHead,url=k.HeadUrl},
{key="Bundle",kind="bundle",id=k.BundleId,name=l.shopBundle,url=k.BundleUrl},
},
rows={},
linkShown=nil,
note=nil,
}
for U,V in T.items do
V.board=T
end
local U:any={items={},rows={},prices={},token=0}
local V:any={items={}}
local W:any={}
local X:any={}
local Y:any={queue={},bundles={},names={}}
local Z:any={past={},ahead={}}
local function a4()
aA=y("ScreenGui",{
Name="BobHeadDownGui",
ResetOnSpawn=false,
DisplayOrder=20,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
})
aB=y("UIScale",{})
aC=y("Frame",{
Name="Window",
Size=UDim2.fromOffset(s.main.width,s.main.height),
BackgroundTransparency=1,
Parent=aA,
},{aB})
local a5=y("UIStroke",{
Color=m.white,
Thickness=1,
ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
},{ah(m.gray,m.graphite,90)})
local a6=y("Frame",{
Name="Panel",
Size=UDim2.fromScale(1,1),
BackgroundColor3=m.white,
ClipsDescendants=true,
Active=true,
Parent=aC,
},{ag(10),ah(m.charcoal,m.black,90),a5})
S=y("Frame",{
Name="HoldBadge",
Size=UDim2.fromOffset(28,16),
BackgroundColor3=m.lit,
Visible=false,
ZIndex=2,
Parent=a6,
},{ag(8),ah(m.white,m.silver,90)})
aj({
Size=UDim2.fromScale(1,1),
Font=Enum.Font.GothamBold,
TextSize=9,
TextColor3=m.ink,
TextXAlignment=Enum.TextXAlignment.Center,
Text=l.on,
Parent=S,
})
aQ=y("Frame",{
Name="DragHandle",
Size=UDim2.new(1,-66,0,r),
BackgroundTransparency=1,
Active=true,
Parent=a6,
})
aR=aj({
Name="Title",
Position=UDim2.fromOffset(14,0),
Size=UDim2.new(1,-14,1,0),
Font=Enum.Font.GothamBold,
TextSize=14,
Text=l.title,
Parent=aQ,
})
local function a7(a8,a9)
local ba=y("TextButton",{
Name=a8,
Position=UDim2.new(1,a9,0,7),
Size=UDim2.fromOffset(26,26),
BackgroundColor3=m.white,
BackgroundTransparency=1,
AutoButtonColor=false,
Text="",
Parent=a6,
},{ag(6)})
w(ba.MouseEnter,function()
ai(ba,0.15,{BackgroundTransparency=0.86})
end,v)
w(ba.MouseLeave,function()
ai(ba,0.15,{BackgroundTransparency=1})
end,v)
return ba
end
aF=a7("Minimize",-62)
aG=F(aF,"minus",14,m.gray)
aH=a7("Close",-34)
F(aH,"x",14,m.gray)
aS=a7("Back",-118)
F(aS,"arrow-left",14,m.gray)
aT=a7("Forward",-90)
F(aT,"arrow-right",14,m.gray)
y("Frame",{
Name="Divider",
Position=UDim2.fromOffset(0,r),
Size=UDim2.new(1,0,0,1),
BackgroundColor3=m.graphite,
Parent=a6,
})
aD=y("Frame",{
Name="Body",
Position=UDim2.fromOffset(0,r),
Size=UDim2.new(1,0,0,s.main.height-r),
BackgroundTransparency=1,
Parent=a6,
})
aE=aj({
Name="Status",
Position=UDim2.fromOffset(14,7),
Size=UDim2.new(1,-28,0,30),
TextColor3=m.silver,
TextSize=11,
TextWrapped=true,
Parent=aD,
})
aL=y("TextButton",{
Name="Action",
Position=UDim2.fromOffset(12,45),
Size=UDim2.new(1,-24,0,39),
BackgroundColor3=m.white,
AutoButtonColor=false,
Text="",
Parent=aD,
},{ag(8)})
aM=ah(m.white,m.silver,90)
aM.Parent=aL
aN=y("UIStroke",{
Color=m.gray,
Thickness=1,
Transparency=1,
ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
})
aN.Parent=aL
local a8=y("Frame",{
Size=UDim2.fromScale(1,1),
BackgroundTransparency=1,
Parent=aL,
},{
y("UIListLayout",{
FillDirection=Enum.FillDirection.Horizontal,
HorizontalAlignment=Enum.HorizontalAlignment.Center,
VerticalAlignment=Enum.VerticalAlignment.Center,
SortOrder=Enum.SortOrder.LayoutOrder,
Padding=UDim.new(0,8),
}),
})
aO=y("Frame",{
Size=UDim2.fromOffset(16,16),
BackgroundTransparency=1,
LayoutOrder=1,
Parent=a8,
})
aP=aj({
AutomaticSize=Enum.AutomaticSize.X,
Size=UDim2.fromOffset(0,20),
Font=Enum.Font.GothamBold,
TextSize=13,
LayoutOrder=2,
Parent=a8,
})
aI=y("TextButton",{
Name="Auto",
Position=UDim2.fromOffset(12,90),
Size=UDim2.new(1,-24,0,32),
BackgroundColor3=m.charcoal,
AutoButtonColor=false,
Text="",
Parent=aD,
},{
ag(8),
y("UIStroke",{Color=m.graphite,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}),
})
aj({
Position=UDim2.fromOffset(12,0),
Size=UDim2.new(1,-64,1,0),
TextColor3=m.silver,
Text=l.auto,
Parent=aI,
})
aJ=y("Frame",{
Name="Switch",
AnchorPoint=Vector2.new(1,0.5),
Position=UDim2.new(1,-10,0.5,0),
Size=UDim2.fromOffset(32,18),
BackgroundColor3=m.steel,
Parent=aI,
},{ag(9)})
aK=y("Frame",{
Name="Knob",
Position=UDim2.fromOffset(2,2),
Size=UDim2.fromOffset(14,14),
BackgroundColor3=m.silver,
Parent=aJ,
},{ag(7)})
aU={}
for a9,ba in
{
{"Players","users",l.tilePlayers,"avatar"},
{"Catalog","shopping-bag",l.tileCatalog,"catalog"},
{"Outfits","shirt",l.tileOutfits,"outfits"},
{"Settings","settings",l.tileSettings,"settings"},
{"Emotes","smile",l.tileEmotes,"emotes"},
{"Tools","backpack",l.tileTools,"tools"},
}
do
local bb=B({
Name=ba[1],
Position=UDim2.fromOffset(a9*38-30,128),
Size=UDim2.fromOffset(36,40),
Parent=aD,
})
local bc=y("Frame",{
Position=UDim2.fromOffset(10,6),
Size=UDim2.fromOffset(15,15),
BackgroundTransparency=1,
Parent=bb,
})
F(bc,ba[2],15,m.white)
aj({
Position=UDim2.fromOffset(0,23),
Size=UDim2.new(1,0,0,12),
TextSize=8,
TextColor3=m.silver,
TextXAlignment=Enum.TextXAlignment.Center,
Text=ba[3],
Parent=bb,
})
aU[ba[4]]=bb
end
aj({
Name="ShopTitle",
Position=UDim2.fromOffset(14,174),
Size=UDim2.new(1,-90,0,18),
Font=Enum.Font.GothamBold,
TextColor3=m.silver,
TextSize=11,
Text=l.shopTitle,
Parent=aD,
})
T.refresh=y("TextButton",{
Name="Refresh",
AnchorPoint=Vector2.new(1,0),
Position=UDim2.new(1,-12,0,174),
Size=UDim2.fromOffset(60,18),
BackgroundTransparency=1,
Font=Enum.Font.Gotham,
TextColor3=m.gray,
TextSize=10,
TextXAlignment=Enum.TextXAlignment.Right,
Text=l.refresh,
Parent=aD,
})
for a9,ba in T.items do
local bb=y("Frame",{
Name="Shop"..ba.key,
Position=UDim2.fromOffset(12,154+a9*40),
Size=UDim2.new(1,-24,0,36),
BackgroundColor3=m.charcoal,
Parent=aD,
},{ag(8),af()})
y("ImageLabel",{
Position=UDim2.fromOffset(4,4),
Size=UDim2.fromOffset(28,28),
BackgroundColor3=m.graphite,
Image=string.format(
"rbxthumb://type=%s&id=%.0f&w=150&h=150",
if ba.kind=="bundle"then"BundleThumbnail"else"Asset",
ba.id
),
Parent=bb,
},{ag(6)})
aj({
Position=UDim2.fromOffset(39,3),
Size=UDim2.new(1,-103,0,15),
Font=Enum.Font.GothamBold,
TextSize=11,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=ba.name,
Parent=bb,
})
local bc=y("Frame",{
Name="Owned",
Position=UDim2.fromOffset(39,19),
Size=UDim2.fromOffset(60,13),
Parent=bb,
},{ag(6)})
local bd=aj({
Name="State",
Size=UDim2.fromScale(1,1),
Font=Enum.Font.GothamBold,
TextSize=9,
TextXAlignment=Enum.TextXAlignment.Center,
Parent=bc,
})
local be=y("TextButton",{
Name="Copy"..ba.key,
AnchorPoint=Vector2.new(1,0.5),
Position=UDim2.new(1,-5,0.5,0),
Size=UDim2.fromOffset(56,26),
BackgroundColor3=m.graphite,
AutoButtonColor=false,
Text="",
Parent=bb,
},{ag(6)})
local bf=y("Frame",{
Position=UDim2.fromOffset(7,7),
Size=UDim2.fromOffset(12,12),
BackgroundTransparency=1,
Parent=be,
})
local bg=aj({
Name="Caption",
Position=UDim2.fromOffset(22,0),
Size=UDim2.new(1,-24,1,0),
TextColor3=m.silver,
TextSize=10,
Text=l.buy,
Parent=be,
})
T.rows[ba.key]={badge=bc,text=bd,button=be,caption=bg,slot=bf}
end
T.tip=aj({
Name="Tip",
Position=UDim2.fromOffset(14,276),
Size=UDim2.new(1,-28,0,32),
TextColor3=m.gray,
TextSize=10,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center,
Text=l.tip,
Parent=aD,
})
T.link=y("TextBox",{
Name="LinkBox",
Position=UDim2.fromOffset(12,276),
Size=UDim2.new(1,-24,0,32),
BackgroundColor3=m.black,
ClearTextOnFocus=false,
TextEditable=false,
Font=Enum.Font.Gotham,
TextColor3=m.white,
TextSize=10,
TextWrapped=true,
Text="",
Visible=false,
Parent=aD,
},{
ag(8),
af(),
y("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)}),
})
aV=y("Frame",{
Name="AvatarBody",
Position=UDim2.fromOffset(0,r),
Size=UDim2.new(1,0,0,s.avatar.height-r),
BackgroundTransparency=1,
Visible=false,
Parent=a6,
})
local a9=y("Frame",{
Name="SearchBar",
Position=UDim2.fromOffset(12,10),
Size=UDim2.new(1,-24,0,32),
BackgroundColor3=m.black,
Parent=aV,
},{ag(8),af()})
local ba=y("Frame",{
Position=UDim2.fromOffset(9,9),
Size=UDim2.fromOffset(14,14),
BackgroundTransparency=1,
Parent=a9,
})
F(ba,"search",13,m.gray)
aW=y("TextBox",{
Name="UserBox",
Position=UDim2.fromOffset(30,0),
Size=UDim2.new(1,-38,1,0),
BackgroundTransparency=1,
ClearTextOnFocus=false,
Font=Enum.Font.Gotham,
TextColor3=m.white,
PlaceholderColor3=m.gray,
PlaceholderText=l.placeholder,
TextSize=12,
TextXAlignment=Enum.TextXAlignment.Left,
Text="",
ClipsDescendants=true,
Parent=a9,
})
local bb=y("Frame",{
Name="Tabs",
Position=UDim2.fromOffset(12,48),
Size=UDim2.new(1,-24,0,26),
BackgroundColor3=m.black,
Parent=aV,
},{ag(8),af()})
local function bc(bd,be)
return y("TextButton",{
Name=bd,
Position=UDim2.new((be-1)/3,2,0,2),
Size=UDim2.new(1/3,-4,1,-4),
BackgroundColor3=m.lit,
AutoButtonColor=false,
Font=Enum.Font.GothamBold,
TextSize=11,
Text="",
Parent=bb,
},{ag(6)})
end
a1=bc("PlayersTab",1)
P=bc("SavedTab",2)
a2=bc("EmotesTab",3)
local function bd(be)
return y("ScrollingFrame",{
Name=be,
Position=UDim2.fromOffset(12,80),
Size=UDim2.new(1,-24,0,156),
BackgroundColor3=m.black,
CanvasSize=UDim2.fromOffset(0,0),
AutomaticCanvasSize=Enum.AutomaticSize.Y,
ScrollingDirection=Enum.ScrollingDirection.Y,
ScrollBarThickness=3,
ScrollBarImageColor3=m.gray,
Parent=aV,
},{ag(8)})
end
aX=bd("PlayerList")
Q=bd("SavedList")
a3=bd("EmoteList")
local function be(bf,bg,bh)
local bi=y("TextButton",{
Name=bf,
Position=bg,
Size=UDim2.new(0.5,-16,0,30),
BackgroundColor3=m.charcoal,
AutoButtonColor=false,
Text="",
Parent=aV,
},{ag(8),af()})
y("Frame",{
Name="Box",
Position=UDim2.fromOffset(9,8),
Size=UDim2.fromOffset(14,14),
BackgroundTransparency=1,
Parent=bi,
})
aj({
Name="Caption",
Position=UDim2.fromOffset(30,0),
Size=UDim2.new(1,-34,1,0),
TextSize=11,
Text=bh,
Parent=bi,
})
return bi
end
N=be("CopyAnimations",UDim2.fromOffset(12,242),l.optionAnimations)
O=be("CopyEmotes",UDim2.new(0.5,4,0,242),l.optionEmotes)
aY=aj({
Name="AvatarStatus",
Position=UDim2.fromOffset(14,277),
Size=UDim2.new(1,-28,0,42),
TextColor3=m.silver,
TextSize=11,
TextWrapped=true,
Parent=aV,
})
aZ=y("TextButton",{
Name="Wear",
Position=UDim2.fromOffset(12,322),
Size=UDim2.fromOffset(92,36),
BackgroundColor3=m.lit,
AutoButtonColor=false,
Text="",
Parent=aV,
},{ag(8),ah(m.white,m.silver,90)})
a_=aj({
Size=UDim2.fromScale(1,1),
Font=Enum.Font.GothamBold,
TextSize=13,
TextColor3=m.ink,
TextXAlignment=Enum.TextXAlignment.Center,
Text=l.wear,
Parent=aZ,
})
a0=y("TextButton",{
Name="Unwear",
Position=UDim2.fromOffset(110,322),
Size=UDim2.fromOffset(70,36),
BackgroundColor3=m.graphite,
AutoButtonColor=false,
Font=Enum.Font.GothamBold,
TextSize=13,
TextColor3=m.white,
Text=l.unwear,
Parent=aV,
},{ag(8),y("UIStroke",{Color=m.gray,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})})
R=y("TextButton",{
Name="View",
Position=UDim2.fromOffset(186,322),
Size=UDim2.fromOffset(42,36),
BackgroundColor3=m.charcoal,
AutoButtonColor=false,
Font=Enum.Font.GothamBold,
TextSize=11,
TextColor3=m.silver,
Text=l.view,
Parent=aV,
},{ag(8),af()})
end
local a5=false
local a6=false
local a7=false
local a8=ap.autoRun
local a9=false
local ba=false
local bb=false
local bc=false
local bd=0
local be=nil
local bf=nil
local bg=nil
local bh="run"
local bi=l.ready
local bj=nil
local bk="main"
local bl={}
local bm=""
local bn=l.pick
local bo=false
local bp=0
local bq=nil
local br,bs=ap.copyAnimations,ap.copyEmotes
local bt="players"
local bu=nil
local bv={key="",people={},note=nil}
local bw=0
local bx={}
local by={}
local bz={}
local bA,bB=nil,0
local bC=nil
local bD,bE=nil,0
local bF=0
local bG=false
local bH={
run={icon="play",text=l.run,outline=1},
stop={icon="pause",text=l.stop,outline=if n then 1 else 0},
wait={icon="loader-circle",text=l.wait,outline=1},
}
local function bI()
local bJ,bK,bL=bH.run,bH.stop,bH.wait
bJ.from,bJ.to,bJ.ink=m.lit,m.deep,m.ink
bK.from,bK.to,bK.ink=m.stopFrom,m.stopTo,m.white
bL.from,bL.to,bL.ink=m.steel,m.graphite,m.white
end
bI()
local bJ
local function bK()
aE.Text=if be and bC then bi.."\n"..l.copyHeadUp else bi
end
local function bL(bM)
bi=bM
bK()
end
local function bM()
S.Visible=be~=nil
S.Position=if n
then UDim2.new(1,-98,0,9)
else UDim2.new(1,if bk=="main"then-96 else-124,0,12)
end
local function bN()
bM()
bK()
bJ()
X.drawDock()
end
local function bO()
local bP=bH[bh]
if bg then
bg:Cancel()
bg=nil
end
aO:ClearAllChildren()
local bQ=F(aO,bP.icon,15,bP.ink)
if bh=="wait"then
bg=e:Create(
bQ,
TweenInfo.new(0.9,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1),
{Rotation=360}
)
bg:Play()
end
aP.Text=bP.text
aP.TextColor3=bP.ink
aM.Color=ColorSequence.new(bP.from,bP.to)
aN.Transparency=bP.outline
end
local function bP(bQ)
if bQ~=bh then
bh=bQ
bO()
end
end
local function bQ()
ai(aJ,0.15,{BackgroundColor3=if a8 then m.lit else m.steel})
ai(aK,0.15,{
Position=UDim2.fromOffset(if a8 then 16 else 2,2),
BackgroundColor3=if a8 then m.ink else m.silver,
})
end
local function bR(bS)
a8=bS
bQ()
end
local function bS(bT)
a5=false
bP("run")
bL(bT)
end
local function bT()
bd+=1
a5=false
if be then
be()
be=nil
bN()
end
end
local function bU()
bT()
bS(l.ready)
end
local function bV(bW,bX,bY)
local bZ,b_,b0=A(bW,bX,bY)
if bZ=="unknown"then
return"unknown",l.unknown
end
local b1=if k.Mode=="block"then bZ=="nomatch"else bZ=="match"
if b1 then
if not b_ then
return"pass",l.active
end
return"pass",string.format(l.detected,b_)
end
return"fail",if b_ then string.format(l.blocked,b_)else b0 or l.noMatch
end
local bW,bX,bY,bZ
local function b_()
bU()
if a9 or a8 then
task.delay(0.1,function()
if not bZ()then
bW(true)
end
end)
end
end
function bW(b0)
if a5 or be or ba then
return
end
local b1=t.Character
if not b1 then
bS(l.noCharacter)
return
end
local b2=bd
a5=true
a6=b0
local function b3()
if ba or b2~=bd then
return true
end
if t.Character~=b1 then
a5=false
return true
end
return false
end
local b4=b1:FindFirstChildOfClass("Humanoid")or b1:WaitForChild("Humanoid",10)
if b3()then
return
end
if not b4 or b4.Health<=0 then
bS(l.noCharacter)
return
end
if not b0 then
bP("wait")
bL(l.checking)
end
local b5,b6=bV(b1,b4,not b0)
if b3()then
return
end
if b5~="pass"then
bS(b6)
return
end
local b7=b4:WaitForChild("Animator",5)
local b8=b1:WaitForChild("Head",5)
local b9=b1:WaitForChild("Torso",5)
local ca=os.clock()+5
while not b1:IsDescendantOf(workspace)and os.clock()<ca do
task.wait()
end
if b3()then
return
end
if not b9 then
bS(l.needR6)
return
end
if not b7 or not b8 or b4.Health<=0 then
bS(l.noCharacter)
return
end
local cb,cc=ac(b1,b4,b7,b8,b9,function()
if b4.Health>0 then
b_()
else
bX(b1)
end
end)
if not cb then
a9=false
bR(false)
bS(l.loadFailed)
return
end
be=cc
a9=true
a5=false
bP("stop")
bL(b6)
bN()
task.delay(3,function()
if b2==bd and not ba and cb.Length==0 then
bL(l.notLoaded)
end
end)
end
local function b0()
local b1=t.Character
local b2=b1 and b1:FindFirstChildOfClass("Humanoid")
if a7 or not be or not b2 or b2.Health<=0 then
return
end
a7=true
local b3=bd
local function b4()
return not ba and b3==bd and t.Character==b1 and b2.Health>0
end
local b5,b6=bV(b1,b2,false)
if b5=="fail"and b4()then
task.wait(k.ConfirmDelay)
if b4()then
b5,b6=bV(b1,b2,false)
end
end
a7=false
if b5=="fail"and b4()then
a9=false
bT()
bS(b6)
end
end
local function b1()
if be then
a9=false
bR(false)
if ap.autoRun then
ap.autoRun=false
aq()
end
bU()
return
end
if a5 then
if not a6 then
return
end
bT()
end
bW(false)
end
local b2,b3,b4,b5,b6,b7,b8,b9,ca,cb,cc,cd,ce,cf,cg
local ch,ci,cj
do
local function ck()
local function cl()
if not bq then
return l.pick
end
local cm={}
if be then
table.insert(cm,l.headUp)
end
if by.animations then
table.insert(cm,l[by.animations])
end
local cn=by.emotes
if cn=="emotes"then
local co=bx.emotes.count
table.insert(cm,if co==1 then l.oneEmote else string.format(l.manyEmotes,co))
elseif cn then
table.insert(cm,l[cn])
end
if#cm==0 then
return string.format(l.wearing,bq.title)
end
return string.format(l.wearingShort,bq.title).." "..table.concat(cm," ")
end
function bJ()
aY.Text=bn or cl()
a_.Text=if bo then l.loading else l.wear
end
local function cm(cn)
bn=cn
bJ()
local co=if bk=="view"then U
elseif bk=="catalog"then V
elseif bk=="outfits"then W
else nil
if co then
co.say(cn or(bq and string.format(l.wearing,bq.title)))
end
end
function b3()
aX.Visible=bt=="players"
Q.Visible=bt=="saved"
a3.Visible=bt=="emotes"
for cn,co in{[a1]="players",[P]="saved",[a2]="emotes"}do
local cp=bt==co
cn.BackgroundTransparency=if cp then 0 else 1
cn.TextColor3=if cp then m.ink else m.gray
end
a1.Text=l.tabPlayers
P.Text=l.tabSaved
a2.Text=if bx.emotes then string.format(l.tabEmotesCount,bx.emotes.count)else l.tabEmotes
end
local function cn(co,cp)
co.BackgroundColor3=if cp then m.lit else m.charcoal
local cq=if cp then m.ink else m.silver
co.Caption.TextColor3=cq
co.Box:ClearAllChildren()
F(co.Box,if cp then"square-check"else"square",14,cq)
end
function b4()
cn(N,br)
cn(O,bs)
end
function b5()
if bC then
bC.remove()
bC=nil
bN()
end
end
local function co(cp,cq,cr,cs,ct)
local cu,cv=bx[cp],by[cp]
if cu and not(cq and cu.template==bq.template and cu.owner==cr and cu.home.Parent==cr)then
bx[cp],by[cp]=nil,nil
pcall(cu.restore)
end
local cw=bz[cp]
local cx=cw~=nil
and cq
and cw.owner==cr
and cw.template==bq.template
and os.clock()-cw.at<k.ExtrasRetry
if not cq then
by[cp],bz[cp]=nil,nil
elseif cs and not bx[cp]and not cx then
local cy,cz,cA=pcall(ct)
if not cy then
cz,cA=nil,cp.."Unsupported"
end
if cz then
cz.template,cz.owner=bq.template,cr
bx[cp]=cz
bz[cp]=nil
else
bz[cp]={owner=cr,template=bq.template,at=os.clock()}
end
by[cp]=cA
end
return bx[cp]~=cu or by[cp]~=cv
end
local function cp()
local cq=t.Character
local cr=cq and cq:FindFirstChildOfClass("Humanoid")
if bA~=cq then
bA,bB=cq,os.clock()
end
local cs=cr~=nil
and cr.Health>0
and(t:HasAppearanceLoaded()or os.clock()-bB>=2)
local ct=not ba and bq~=nil
local cu=co("animations",ct and br,cq,cs,function()
return ay(cq,cr,bq.template)
end)
local cv=co("emotes",ct and bs,cr,cs,function()
return az(cq,cr,bq.emotes)
end)
if not ba and(cu or cv)then
bJ()
b3()
if bk=="avatar"and bt=="emotes"then
task.defer(b2)
end
end
end
function b6()
pcall(cp)
end
function b7(cq)
local cr
if cq=="animations"then
br=not br
cr=br
else
bs=not bs
cr=bs
end
ap.copyAnimations,ap.copyEmotes=br,bs
aq()
b4()
if bq then
bn=nil
elseif cr then
bn=l.later
else
bn=l.pick
end
b6()
bJ()
b3()
if bt=="emotes"then
b2()
end
end
local function cq(cr)
local cs=t.Character
local ct=cs and cs:FindFirstChildOfClass("Humanoid")
if not ct or ct.Health<=0 then
cm(l.noCharacter)
return
end
task.spawn(function()
local cu,cv=pcall(function()
return ct:PlayEmote(cr)
end)
if not ba then
cm(string.format(if cu and cv then l.playing else l.playFailed,cr))
end
end)
end
function b8()
if not bq or ba or bG then
return
end
local cr=t.Character
local cs=cr and cr:FindFirstChildOfClass("Humanoid")
if not cs or cs.Health<=0 or not cr:FindFirstChild("HumanoidRootPart")then
return
end
if bD~=cr then
bD,bE,bF=cr,os.clock(),0
end
if bC and bC.character==cr then
if bC.maintain()then
return
end
bF+=1
end
b5()
if bF>=3 then
bq.template:Destroy()
bq=nil
Y.reset()
b6()
cm(l.removed)
Y.changed()
return
end
if not t:HasAppearanceLoaded()and os.clock()-bE<2 then
return
end
bG=true
local ct=bq.template
local cu,cv=pcall(ax,cr,ct,function()
return be~=nil
end)
bG=false
local cw=bq~=nil and bq.template==ct
if ba or not cw or t.Character~=cr or cs.Health<=0 then
if cu then
cv.remove()
end
if not cw and not ba then
b8()
end
return
end
if cu then
bC=cv
bN()
else
ct:Destroy()
bq=nil
Y.reset()
b6()
cm(string.format(l.failedShow,au(cv)))
Y.changed()
end
end
function b9()
bp+=1
bo=false
local cr=bq~=nil
b5()
if bq then
bq.template:Destroy()
bq=nil
end
b6()
cm(if cr then l.restored else l.nothing)
end
local function cr(cs,ct)
for cu,cv in{K(""),bv.people,ap.saved}do
for cw,cx in cv do
if cx.userId==cs then
return cx.display
end
end
end
return ct
end
local function cs(ct)
b5()
if bq then
bq.template:Destroy()
end
bq=ct
bD=nil
table.clear(by)
end
local function ct()
bo=false
cm(nil)
b8()
b6()
Y.changed()
end
function ca(cu,cv)
local cw=string.match(bm,"^%s*(.-)%s*$")
cu=cu or bu
if not cu and cw==""then
cm(l.empty)
return
end
if bo then
return
end
bp+=1
local cx=bp
bo=true
if not cv then
Y.manual=true
Y.reset()
end
cm(l.loadingAvatar)
local function cy(cz)
bo=false
cm(cz)
end
local cz,cA,cB
if cu then
cz,cA,cB=cu.userId,cu.name,cu.display
else
cz,cA=ar(cw)
if cx~=bp or ba then
return
end
if not cz then
local cC=J(cw)
local cD=K(cC)
if#cD==1 then
cz,cA=cD[1].userId,cD[1].name
else
local cE=#cD>0 or(bv.key==cC and#bv.people>0)
cy(if cE then l.pickOne else l.notFound)
return
end
end
cB=cr(cz,cA)
end
local cC=t.Character
local cD=cC and cC:FindFirstChildOfClass("Humanoid")
if not cD then
cy(l.noCharacter)
return
end
local cE,cF,cG=aw(cz,cD.RigType)
if cx~=bp or ba then
if cE then
cE:Destroy()
end
return
end
if not cE then
cy(cF)
return
end
cs({
template=cE,
userId=cz,
name=cA,
title="@"..cA,
display=cB,
emotes=cF,
outfit=cG,
})
ap.worn={userId=cz,name=cA,display=cB}
ap.wornOutfit=nil
aq()
ct()
if bk=="avatar"and bt=="saved"then
task.defer(b2)
end
end
function ch(cu,cv,cw)
if ba or bo then
return false
end
local cx=t.Character
local cy=cx and cx:FindFirstChildOfClass("Humanoid")
if not cy then
cm(l.noCharacter)
return false
end
bp+=1
local cz=bp
bo=true
cm(l.loadingAvatar)
local cA,cB=pcall(G.describe,cu)
local cC,cD
if cA then
cC,cD=av(cB,cy.RigType)
else
cD=string.format(l.failedRig,au(cB))
end
if cz~=bp or ba then
if cC then
cC:Destroy()
end
return false
end
if not cC then
bo=false
cm(cD)
return false
end
cs({template=cC,name=cv,title=cv,display=cv,emotes=cD,outfit=cu,custom=true})
if not cw then
ap.worn=nil
ap.wornOutfit={name=cv,outfit=cu}
aq()
end
ct()
return true
end
local cu=nil
function ci()
local cv=bq~=nil and bq.auto~=nil
if bq then
cu=if bq.custom
then{outfit=bq.outfit,name=bq.title,quiet=cv}
else{person={userId=bq.userId,name=bq.name,display=bq.display}}
end
if not cv then
ap.worn,ap.wornOutfit=nil,nil
aq()
end
Y.manual=true
Y.reset()
b9()
Y.changed()
end
function cj()
if bq then
ci()
elseif not cu then
cm(l.nothing)
elseif cu.person then
task.spawn(ca,cu.person)
else
Y.manual=true
Y.reset()
task.spawn(ch,cu.outfit,cu.name,cu.quiet)
end
end
function cb()
if not(ap.worn or ap.wornOutfit or ap.r15)then
return
end
local cv=bp
if ap.worn or ap.wornOutfit then
cm(l.restoring)
end
while not ba and cv==bp and not Y.manual do
local cw=t.Character
local cx=cw and cw:FindFirstChildOfClass("Humanoid")
if cx and cw:FindFirstChild("HumanoidRootPart")then
if ap.r15 and Y.auto(cw,cx)then
return
end
if ba or bq or Y.manual then
return
end
local cy=ap.wornOutfit
if cy then
ch(cy.outfit,cy.name,true)
elseif ap.worn then
ca(ap.worn,true)
end
return
end
task.wait(0.25)
end
end
local function cv(cw)
for cx,cy in ap.saved do
if cy.userId==cw then
return cx
end
end
return nil
end
function cd(cw)
return cv(cw)~=nil
end
function cc(cw)
local cx=cv(cw.userId)
if not cx and#ap.saved>=k.SavedLimit then
cm(string.format(l.savedFull,k.SavedLimit))
return
end
if cx then
table.remove(ap.saved,cx)
else
table.insert(ap.saved,1,{userId=cw.userId,name=cw.name,display=cw.display})
end
local cy=aq()
cm(
if not cy and an then l.saveFailed
elseif cx then string.format(l.deleted,cw.name)
elseif cy then string.format(l.savedDone,cw.name)
else l.savedSession
)
b3()
task.defer(b2)
end
function ce()
if bu then
return bu
end
local cw=J(bm)
if cw~=""then
if bv.key==cw then
for cx,cy in bv.people do
if string.lower(cy.name)==cw or tostring(cy.userId)==cw then
return cy
end
end
end
local cx=bn
cm(l.loadingAvatar)
local cy,cz=ar(string.match(bm,"^%s*(.-)%s*$"))
if cy then
local cA={userId=cy,name=cz,display=cr(cy,cz)}
cm(cx)
return cA
end
local cA=K(cw)
if#cA==1 then
cm(cx)
return cA[1]
end
local cB=#cA>0 or(bv.key==cw and#bv.people>0)
cm(if cB then l.pickOne else l.notFound)
return nil
end
if not bq or bq.custom then
cm(l.viewNothing)
return nil
end
return bq
end
local function cw(cx)
cx:ClearAllChildren()
ag(8).Parent=cx
y("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,2),Parent=cx})
end
local function cx(cy,cz,cA,cB)
aj({
Name="Note",
Size=UDim2.new(1,-8,0,cB or 34),
LayoutOrder=cz,
TextColor3=m.gray,
TextSize=11,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center,
Text=cA,
Parent=cy,
})
end
local function cy(cz,cA,cB)
aj({
Name="Heading",
Size=UDim2.new(1,-12,0,18),
LayoutOrder=cA,
Font=Enum.Font.GothamBold,
TextColor3=m.silver,
TextSize=10,
Text=cB,
Parent=cz,
})
end
local function cz(cA,cB,cC,cD,cE)
local cF=y("TextButton",{
BackgroundColor3=if cB then m.lit else m.charcoal,
AutoButtonColor=false,
Text="",
},{ag(6)})
for cG,cH in cD do
cF[cG]=cH
end
y("ImageLabel",{
Position=UDim2.fromOffset(4,3),
Size=UDim2.fromOffset(28,28),
BackgroundColor3=m.graphite,
Image=string.format("rbxthumb://type=AvatarHeadShot&id=%.0f&w=48&h=48",cA.userId),
Parent=cF,
},{ag(14)})
aj({
Position=UDim2.fromOffset(38,3),
Size=UDim2.new(1,-42-cC,0,15),
Font=Enum.Font.GothamBold,
TextSize=11,
TextColor3=if cB then m.ink else m.white,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=cA.display,
Parent=cF,
})
aj({
Position=UDim2.fromOffset(38,17),
Size=UDim2.new(1,-42-cC,0,13),
TextSize=10,
TextColor3=if cB then m.steel else m.gray,
TextTruncate=Enum.TextTruncate.AtEnd,
Text="@"..cA.name,
Parent=cF,
})
w(cF.Activated,cE,bl)
return cF
end
local function cA(cB)
bu=cB
cm(string.format(l.selected,cB.name))
task.defer(b2)
end
local function cB(cC,cD,cE,cF,cG,cH)
local cI=y("Frame",{
Name="Line_"..cE.name,
Size=UDim2.new(1,-4,0,34),
BackgroundTransparency=1,
LayoutOrder=cF,
Parent=cC,
})
cz(cE,cG,0,{
Name=cD..cE.name,
Size=UDim2.new(1,-32,1,0),
Parent=cI,
},cH)
local cJ=cd(cE.userId)
local cK=y("TextButton",{
Name="Star_"..cE.name,
Position=UDim2.new(1,-30,0,0),
Size=UDim2.new(0,30,1,0),
BackgroundColor3=if cJ then m.lit else m.charcoal,
AutoButtonColor=false,
Text="",
Parent=cI,
},{ag(6)})
F(cK,"star",14,if cJ then m.ink else m.gray)
w(cK.Activated,function()
cc(cE)
end,bl)
end
local function cC()
cw(aX)
local cD=J(bm)
local cE=K(cD)
local cF=0
local function cG()
cF+=1
return cF
end
local function cH(cI)
local cJ=bu~=nil and bu.userId==cI.userId
cB(aX,"Row_",cI,cG(),cJ,function()
cA(cI)
end)
end
local cI,cJ={},{}
for cK,cL in cE do
table.insert(if cd(cL.userId)then cI else cJ,cL)
end
table.move(cJ,1,#cJ,#cI+1,cI)
cE=cI
if cD==""then
if#cE==0 then
cx(aX,cG(),l.noPlayers)
end
for cK,cL in cE do
cH(cL)
end
return
end
cy(aX,cG(),string.format(l.inServer,#cE))
local cK={}
for cL,cM in cE do
cK[cM.userId]=true
cH(cM)
end
if#cE==0 then
cx(aX,cG(),l.noServerMatch,24)
end
if bv.key~=cD then
return
end
cy(aX,cG(),l.onRoblox)
for cL,cM in bv.people do
if not cK[cM.userId]then
cH(cM)
end
end
if bv.note then
cx(aX,cG(),bv.note)
end
end
local function cD(cE,cF)
local function cG()
return not ba and cF==bw
end
local function cH(cI,cJ)
if not cG()then
return
end
bv={key=cE,people=cI,note=cJ}
if bk=="avatar"and bt=="players"then
b2()
end
end
local function cI(cJ)
local cK,cL=pcall(function()
return a:GetNameFromUserIdAsync(cJ)
end)
return if cK then cL else nil
end
if string.match(cE,"^%d+$")then
cH({},l.searching)
local cJ=tonumber(cE)
local cK=cI(cJ)
local cL=cK and ao({userId=cJ,name=cK})
cH({cL},if cL then nil else l.noUserId)
return
end
cH({},l.searching)
local cJ={}
if#cE>=3 and#cE<=20 and string.match(cE,"^[%w_]+$")then
local cK,cL=pcall(function()
return a:GetUserIdFromNameAsync(cE)
end)
if cK and cL and cG()then
table.insert(cJ,ao({userId=cL,name=cI(cL)or cE}))
cH(table.clone(cJ),l.searching)
end
end
if not cG()then
return
end
if#cE<k.SearchMinLength then
cH(cJ,string.format(l.typeMore,k.SearchMinLength))
return
end
local cK,cL=H(cE)
if cK then
local cM={}
for cN,cO in cJ do
cM[cO.userId]=cO
end
for cN,cO in cK do
local cP=cM[cO.userId]
if cP then
cP.name,cP.display=cO.name,cO.display
else
table.insert(cJ,cO)
end
end
end
cH(cJ,cL or(if#cJ==0 then l.noResults else nil))
end
function cf(cE)
bt=cE
b3()
b2()
end
function cg(cE)
if cE==bm then
return
end
local cF=J(bm)
bm=cE
local cG=J(cE)
if cG==cF then
return
end
bu=nil
bw+=1
local cH=bw
bv={key="",people={},note=nil}
if bt~="players"then
cf("players")
else
b2()
end
if cG~=""then
task.delay(k.SearchDelay,function()
if not ba and cH==bw then
cD(cG,cH)
end
end)
end
end
local function cE()
cw(Q)
if#ap.saved==0 then
cx(Q,1,l.listSaved,44)
return
end
for cF,cG in ap.saved do
cB(Q,"Saved_",cG,cF,bq~=nil and bq.userId==cG.userId,function()
bu=nil
task.spawn(ca,cG)
end)
end
end
local function cF()
cw(a3)
if not bx.emotes or not bq then
local cG=by.emotes
aj({
Size=UDim2.new(1,-4,0,44),
TextColor3=m.gray,
TextSize=11,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center,
Text=if not bq then l.listNotWorn
elseif not bs then l.listOff
elseif cG then l[cG]
else l.listWaiting,
Parent=a3,
})
return
end
for cG,cH in bq.emotes do
local cI=y("TextButton",{
Name="Emote_"..cH.name,
Size=UDim2.new(1,-4,0,34),
BackgroundColor3=m.charcoal,
AutoButtonColor=false,
LayoutOrder=cG,
Text="",
Parent=a3,
},{ag(6)})
y("ImageLabel",{
Position=UDim2.fromOffset(4,3),
Size=UDim2.fromOffset(28,28),
BackgroundColor3=m.graphite,
Image=string.format("rbxthumb://type=Asset&id=%.0f&w=150&h=150",cH.ids[1]),
Parent=cI,
},{ag(6)})
aj({
Position=UDim2.fromOffset(38,0),
Size=UDim2.new(1,-74,1,0),
Font=Enum.Font.GothamBold,
TextSize=11,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=cH.name,
Parent=cI,
})
aj({
AnchorPoint=Vector2.new(1,0),
Position=UDim2.new(1,-8,0,0),
Size=UDim2.new(0,30,1,0),
TextColor3=m.gray,
TextSize=10,
TextXAlignment=Enum.TextXAlignment.Right,
Text=l.play,
Parent=cI,
})
w(cI.Activated,function()
cq(cH.name)
end,bl)
end
end
function b2()
if ba then
return
end
x(bl)
if bt=="players"then
cC()
elseif bt=="saved"then
cE()
else
cF()
end
end
end
ck()
end
do
local function ck()
function Y.current()
return Y.draft or(bq and bq.outfit)
end
function Y.reset()
Y.draft=nil
table.clear(Y.queue)
end
function Y.changed()
task.defer(function()
if ba then
return
end
if V.body then
V.refresh()
end
W.refresh()
U.draw()
end)
end
local function cl(cm)
local cn,co=pcall(cm)
if not cn or not co then
return nil,co
end
local cp=G.read(co)
co:Destroy()
return cp
end
local function cm(cn)
return cl(function()
local co,cp=pcall(function()
return a:GetHumanoidDescriptionFromUserIdAsync(cn)
end)
if co then
return cp
end
return a:GetHumanoidDescriptionFromUserId(cn)
end)
end
function Y.base()
local cn=Y.current()
if cn then
return cn
end
local co=t.Character
local cp=co and co:FindFirstChildOfClass("Humanoid")
local cq=cp
and cl(function()
return cp:GetAppliedDescription()
end)
if cq and(next(cq.ids)or#cq.wear>0)then
return cq
end
return(cm(t.UserId))or cq or G.empty()
end
function Y.personOutfit(cn)
return cm(cn)
end
function Y.bundleOutfit(cn,co)
local cp,cq=true,co
if not co then
cp,cq=pcall(function()
return d:GetBundleDetailsAsync(cn)
end)
end
if not cp or type(cq)~="table"or type(cq.Items)~="table"then
return nil,if cp then"no data"else cq
end
for cr,cs in cq.Items do
if cs.Type=="UserOutfit"then
return cl(function()
local ct,cu=pcall(function()
return a:GetHumanoidDescriptionFromOutfitIdAsync(cs.Id)
end)
if ct then
return cu
end
return a:GetHumanoidDescriptionFromOutfitId(cs.Id)
end)
end
end
return nil,"bundle has no outfit"
end
function Y.mix(cn)
Y.manual=true
table.insert(Y.queue,cn)
if Y.running then
return
end
Y.running=true
while#Y.queue>0 and not ba do
local co=bp
local cp=Y.base()
if co~=bp or ba then
break
end
while#Y.queue>0 do
cp=table.remove(Y.queue,1)(cp)or cp
end
Y.draft=cp
Y.changed()
while bo and not ba and co==bp do
task.wait(0.1)
end
if co~=bp or ba then
break
end
if not ch(cp,l.customLook)and#Y.queue==0 and Y.draft==cp then
Y.draft=nil
end
end
Y.running=false
Y.changed()
end
function Y.toggle(cn,co,cp)
local cq=Y.current()
if cn=="bundle"then
local cr=Y.bundles[co]
if cr and cq then
for cs,ct in cr do
if G.has(cq,ct)then
Y.mix(function(cu)
for cv,cw in cr do
cu=G.remove(cu,cw)
end
return cu
end)
return nil
end
end
end
local cs,ct=Y.bundleOutfit(co)
if ba then
return nil
end
if not cs then
return string.format(l.failedData,au(ct))
end
Y.mix(function(cu)
local cv,cw=G.merge(cu,cs)
Y.bundles[co]=cw
return cv
end)
return nil
end
if cq and G.has(cq,co)then
Y.mix(function(cr)
return G.remove(cr,co)
end)
return nil
end
if not G.wearable(cp)then
return l.cannotTry
end
Y.mix(function(cr)
return G.add(cr,co,cp)
end)
return nil
end
function Y.isOn(cn,co)
local cp=Y.current()
if not cp then
return false
end
if cn=="bundle"then
for cq,cr in Y.bundles[co]or{}do
if G.has(cp,cr)then
return true
end
end
return false
end
return G.has(cp,co)
end
function Y.find(cn)
for co,cp in ap.outfits do
if cp.id==cn then
return cp,co
end
end
return nil
end
local function cn(co)
if aq()then
return co
end
return if an then l.saveFailed else l.outfitSession
end
function Y.save(co,cp)
if#ap.outfits>=k.OutfitLimit then
return string.format(l.outfitsFull,k.OutfitLimit)
end
local cq=0
for cr,cs in ap.outfits do
cq=math.max(cq,cs.id)
end
co=co or string.format(l.outfitName,cq+1)
table.insert(ap.outfits,1,{id=cq+1,name=co,outfit=cp})
return cn(string.format(l.outfitSaved,co))
end
function Y.rename(co,cp)
local cq=Y.find(co)
local cr=string.sub(string.match(cp,"^%s*(.-)%s*$"),1,40)
if not cq or cr==""or cr==cq.name then
return nil
end
cq.name=cr
return cn(string.format(l.outfitRenamed,cr))
end
function Y.delete(co)
local cp,cq=Y.find(co)
if not cp then
return nil
end
table.remove(ap.outfits,cq)
if ap.r15==co then
ap.r15=nil
end
return cn(string.format(l.outfitDeleted,cp.name))
end
function Y.wear(co)
local cp=Y.find(co)
if cp then
Y.manual=true
Y.reset()
ch(cp.outfit,cp.name)
Y.changed()
end
end
local co=false
function Y.auto(cp,cq)
while co do
task.wait(0.1)
end
local cr=Y.find(ap.r15)
local function cs()
return ba or Y.manual or t.Character~=cp
end
if not cr or cs()or cq.RigType~=Enum.HumanoidRigType.R15 then
return false
end
if bq and bq.auto==cr.id and bq.outfit==cr.outfit then
return true
end
co=true
local ct=false
local cu=ap.r15Mode=="always"or A(cp,cq,false)=="match"
local cv=os.clock()+10
while cu and bo and os.clock()<cv and not cs()do
task.wait(0.1)
end
if cu and not cs()and ap.r15==cr.id and ch(cr.outfit,cr.name,true)then
bq.auto=cr.id
Y.draft=nil
ct=true
Y.changed()
end
co=false
return ct
end
function Y.setAuto(cp)
ap.r15=if ap.r15==cp then nil else cp
Y.manual=false
Y.reset()
local cq=cn(if ap.r15 then l.autoSet else l.autoCleared)
local cr=t.Character
local cs=cr and cr:FindFirstChildOfClass("Humanoid")
if cs then
task.spawn(Y.auto,cr,cs)
end
return cq
end
function Y.toggleMode()
ap.r15Mode=if ap.r15Mode=="bob"then"always"else"bob"
aq()
end
end
ck()
end
local ck:any={}
do
local function cl()
ck.categories={
{name="All",all=true},
{name="Hats",assets={"Hat"}},
{name="Hair",assets={"HairAccessory"}},
{
name="Accessories",
assets={"FaceAccessory","NeckAccessory","ShoulderAccessory","FrontAccessory","BackAccessory","WaistAccessory"},
},
{name="Shirts",assets={"Shirt"}},
{name="Pants",assets={"Pants"}},
{name="T-Shirts",assets={"TShirt"}},
{name="3D Tops",assets={"TShirtAccessory","ShirtAccessory","SweaterAccessory","JacketAccessory"}},
{name="3D Bottoms",assets={"PantsAccessory","ShortsAccessory","DressSkirtAccessory"}},
{name="Faces",assets={"Face"}},
{name="Heads",bundles={"DynamicHead"}},
{name="Bodies",bundles={"BodyParts","DynamicHeadAvatar"}},
{name="Shoes",bundles={"Shoes"}},
{
name="Animations",
bundles={"Animations"},
invAssets={
"IdleAnimation","WalkAnimation","RunAnimation","JumpAnimation",
"FallAnimation","ClimbAnimation","SwimAnimation","MoodAnimation",
},
},
{name="Emotes",assets={"EmoteAnimation"}},
{name="Liked",liked=true},
}
ck.EMOTE="EmoteAnimation"
function ck.inventoryTypes(cm)
if cm.liked or cm.bundles and not cm.invAssets then
return nil
end
if cm.all then
local cn,co={},{}
for cp,cq in ck.categories do
for cr,cs in cq.invAssets or cq.assets or{}do
if not co[cs]then
co[cs]=true
table.insert(cn,cs)
end
end
end
return cn
end
return cm.invAssets or cm.assets
end
ck.sorts={
{"Relevance","Relevance"},
{"Best selling","Bestselling"},
{"Most liked","MostFavorited"},
{"Newest","RecentlyCreated"},
{"Price: low","PriceLowToHigh"},
{"Price: high","PriceHighToLow"},
}
ck.times={
{"All time","AllTime"},
{"Past day","PastDay"},
{"Past week","PastWeek"},
{"Past month","PastMonth"},
}
ck.sales={{"All","All"},{"Limited","Collectibles"},{"Premium","Premium"}}
ck.creators={{"Anyone","All"},{"User","User"},{"Group","Group"}}
function ck.defaults()
return{
text="",
category=1,
sort=1,
time=1,
sales=1,
offsale=false,
low=nil,
high=nil,
creator=1,
creatorName="",
creatorId=nil,
}
end
local function cm(cn,co)
local cp={}
for cq,cr in co do
local cs,ct=pcall(function()
return Enum[cn][cr]
end)
if cs and ct then
table.insert(cp,ct)
end
end
return cp
end
function ck.params(cn)
local co=CatalogSearchParams.new()
local cp=ck.categories[cn.category]
if cn.text~=""then
co.SearchKeyword=cn.text
end
if cp.assets then
local cq=cm("AvatarAssetType",cp.assets)
if#cq==0 then
error(l.categoryMissing,0)
end
co.AssetTypes=cq
elseif cp.bundles then
co.BundleTypes=cm("BundleType",cp.bundles)
end
if cn.sort>1 then
co.SortType=Enum.CatalogSortType[ck.sorts[cn.sort][2]]
end
if cn.time>1 then
co.SortAggregation=Enum.CatalogSortAggregation[ck.times[cn.time][2]]
end
if cn.sort<=1 and cn.text==""then
-- an empty search sorted by relevance mostly returns starter items you already own
co.SortType=Enum.CatalogSortType.Bestselling
if cn.time<=1 then
co.SortAggregation=Enum.CatalogSortAggregation.PastWeek
end
end
if cn.sales>1 then
co.SalesTypeFilter=Enum.SalesTypeFilter[ck.sales[cn.sales][2]]
end
if cn.offsale then
co.IncludeOffSale=true
end
if cn.low then
co.MinPrice=cn.low
end
if cn.high then
co.MaxPrice=cn.high
end
local cq=ck.creators[cn.creator][2]
if cq~="All"then
co.CreatorType=Enum.CreatorTypeFilter[cq]
end
if cn.creatorId and cq~="All"then
co.CreatorId=cn.creatorId
elseif cn.creatorName~=""then
co.CreatorName=cn.creatorName
end
-- default Store is the paid marketplace: free starter items are mostly owned already
ck.freeLast=cn.sort<=1
if cn.low==nil and cn.text==""and cn.sort~=5 and cn.high~=0 and not cn.offsale then
co.MinPrice=1
end
co.Limit=k.CatalogPageSize
return co
end
function ck.read(cn)
if type(cn)~="table"or not G.isId(cn.Id)then
return nil
end
local co=if string.find(tostring(cn.ItemType),"Bundle",1,true)then"bundle"else"asset"
local cp={
id=cn.Id,
kind=co,
name=tostring(cn.Name or cn.Id),
type=if co=="asset"then G.typeName(cn.AssetType)else G.typeName(cn.BundleType),
}
if type(cn.CreatorName)=="string"and cn.CreatorName~=""then
cp.creator=cn.CreatorName
cp.creatorId=if G.isId(cn.CreatorTargetId)then cn.CreatorTargetId else nil
cp.creatorGroup=string.find(tostring(cn.CreatorType),"Group",1,true)~=nil
end
local cq=nil
for cr,cs in if type(cn.ItemRestrictions)=="table"then cn.ItemRestrictions else{}do
local ct=tostring(cs)
if ct=="LimitedUnique"or ct=="Collectible"then
cq="LimitedU"
elseif string.find(ct,"Limited",1,true)~=nil and cq==nil then
cq="Limited"
end
end
local cr=cq~=nil
cp.limit=cq
if cq=="Limited"and cp.creator~=nil and cp.creator~="Roblox"and cp.creatorId~=1 then
cp.checkClassic=true
end
local cs=if type(cn.Price)=="number"then cn.Price else nil
local ct=if type(cn.LowestPrice)=="number"and cn.LowestPrice>0 then cn.LowestPrice else nil
local cu=string.lower(tostring(cn.PriceStatus or""))
if cr then
cp.sale,cp.price="limited",ct or cs
elseif string.find(cu,"off",1,true)then
cp.sale="offsale"
elseif cs==0 or cu=="free"then
cp.sale="free"
elseif cs or ct then
cp.sale,cp.price="robux",cs or ct
else
cp.sale="noPrice"
end
return cp
end
function ck.readPage(cn)
local co={}
for cp,cq in cn:GetCurrentPage()do
local cr=ck.read(cq)
if cr then
table.insert(co,cr)
end
end
if ck.freeLast then
local paid,free={},{}
for cp,cq in co do
table.insert(if cq.sale=="free"then free else paid,cq)
end
for cp,cq in free do
table.insert(paid,cq)
end
co=paid
end
for cp,cq in co do
if cq.checkClassic then
cq.checkClassic=nil
if M(cq.id)~=true then
cq.limit="LimitedU"
end
end
end
return co
end
function ck.search(cn)
local co=ck.params(cn)
local cp,cq=pcall(function()
return j:SearchCatalogAsync(co)
end)
if cp then
return cq
end
local cr,cs=pcall(function()
return j:SearchCatalog(co)
end)
if cr then
return cs
end
error(cq,0)
end
function ck.bundlesOf(cn)
local co,cp=pcall(function()
return ck.readPage(j:GetBundlesByAssetIdAsync(cn,10))
end)
if not co then
return nil,cp
end
for cq,cr in cp do
cr.kind="bundle"
end
return cp
end
local cn={
"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg","IdleAnimation","WalkAnimation",
"RunAnimation","JumpAnimation","FallAnimation","ClimbAnimation","SwimAnimation","MoodAnimation",
}
function ck.contents(co)
local cp,cq=pcall(function()
return d:GetBundleDetailsAsync(co)
end)
if not cp or type(cq)~="table"or type(cq.Items)~="table"then
return nil,if cp then"no data"else cq
end
local cr=Y.bundleOutfit(co,cq)
local cs=if cr then G.list(cr)else{}
local ct={}
for cu,cv in cs do
ct[cv.id]=cv.type
end
local cu,cv={},{}
local function cw(cx,cy)
if G.isId(cx)and not cv[cx]then
cv[cx]=true
table.insert(cu,{id=cx,kind="asset",name=cy,type=ct[cx]})
end
end
for cx,cy in cq.Items do
if type(cy)=="table"and cy.Type=="Asset"then
cw(cy.Id,cy.Name)
end
end
if#cu==0 then
for cx,cy in cs do
cw(cy.id,nil)
end
end
for cx,cy in cu do
if not cy.type or not cy.name then
local cz=U.info(cy.id)
if cz then
cy.type=cy.type or G.typeName(cz.AssetTypeId)
cy.name=cy.name or cz.Name
end
end
cy.name=tostring(cy.name or(cy.type and G.pretty(cy.type))or cy.id)
cy.rank=(table.find(cn,cy.type)or 100)*1000+cx
end
table.sort(cu,function(cx,cy)
return cx.rank<cy.rank
end)
return cu
end
local co={free=l.free,offsale=l.offsale,limited=l.limited,noPrice=l.noPrice}
function ck.price(cp,cq)
local cr=if cq then ak else al
if cp.owned then
return l.owned
elseif cp.fromInventory and cp.sale==nil then
return l.seePrice
end
if cp.price and cp.sale=="robux"then
return string.format(l.robux,cr(cp.price))
elseif cp.price and cp.sale=="limited"then
return string.format(l.limitedPrice,cr(cp.price))
end
return co[cp.sale]or l.noPrice
end
function ck.thumbnail(cp)
return string.format(
"rbxthumb://type=%s&id=%.0f&w=150&h=150",
if cp.kind=="bundle"then"BundleThumbnail"else"Asset",
cp.id
)
end
function ck.url(cp)
return string.format(
"https://www.roblox.com/%s/%.0f",
if cp.kind=="bundle"then"bundles"else"catalog",
cp.id
)
end
end
cl()
end
local cl,cm,cn,co
do
local function cp()
function cl(cq)
local cr=if cq.kind=="bundle"
then{"PlayerOwnsBundleAsync","PlayerOwnsBundle"}
else{"PlayerOwnsAssetAsync","PlayerOwnsAsset"}
for cs,ct in cr do
local cu,cv=pcall(function()
return h[ct](h,t,cq.id)
end)
if cu and type(cv)=="boolean"then
return cv
end
end
return nil
end
function cm(cq,cr,cs)
local ct=cq.board.linkShown==cq
local cu=cq.state=="owned"or cq.step=="menu"or cq.copied or ct
local cv=cq.step=="prompted"or cq.opening
cr.Text=if ct then l.hide
elseif cq.opening or cq.finding then l.opening
elseif cq.copied then l.copied
elseif cu then l.copy
elseif cv then l.view
else l.buy
cs:ClearAllChildren()
local cw=if cu then"copy"
elseif cv then"eye"
elseif cq.sold or cq.findBundle then"package"
else"shopping-cart"
F(cs,cw,12,m.silver)
end
function T.draw()
for cq,cr in T.items do
local cs=T.rows[cr.key]
local ct=cr.state=="owned"
cs.text.Text=if cr.busy then l.ownChecking
elseif ct then l.owned
elseif cr.state=="missing"then l.notOwned
else l.ownUnknown
local cu=ct and not cr.busy
cs.badge.BackgroundColor3=if cu then m.lit else m.steel
cs.text.TextColor3=if cu then m.ink else m.silver
cm(cr,cs.caption,cs.slot)
end
T.link.Visible=T.linkShown~=nil
T.tip.Visible=T.linkShown==nil
T.tip.Text=T.note or l.tip
T.link.Text=if T.linkShown then T.linkShown.url else""
end
function T.check()
for cq,cr in T.items do
if not cr.busy then
cr.busy=true
task.spawn(function()
local cs=cl(cr)
cr.busy=false
cr.state=if cs or cr.bought then"owned"
elseif cs==nil then"unknown"
else"missing"
if not ba then
T.draw()
end
end)
end
end
T.draw()
end
function cn(cq)
local cr=cq.board
local cs=setclipboard or toclipboard
if cs and pcall(cs,cq.url)then
cr.linkShown=nil
cq.copied=true
local ct=(cq.stamp or 0)+1
cq.stamp=ct
task.delay(1.5,function()
if cq.stamp==ct and not ba then
cq.copied=false
cr.draw()
end
end)
else
cr.linkShown=cq
end
end
local function cq(cr)
if cr.kind~="bundle"then
local cs=Instance.new("HumanoidDescription")
cs.Head=cr.id
return cs
end
local cs=nil
for ct,cu in d:GetBundleDetailsAsync(cr.id).Items do
if cu.Type=="UserOutfit"then
cs=cu.Id
break
end
end
assert(cs,"bundle has no outfit")
local ct,cu=pcall(function()
return a:GetHumanoidDescriptionFromOutfitIdAsync(cs)
end)
if ct then
return cu
end
return a:GetHumanoidDescriptionFromOutfitId(cs)
end
function co(cr)
cr.ticket=(cr.ticket or 0)+1
cr.opening,cr.finding=false,false
end
local function cr(cs,ct)
local cu=cs.board
co(cs)
local cv=cs.ticket
cs.opening=true
task.spawn(function()
local cw,cx=pcall(function()
local cw=cs.sold
local cx=if cw then cq(cw)
elseif cs.describe then cs.describe()
else cq(cs)
if cs.ticket==cv and not ba then
local cy=if cw then cw.name else cs.menuName or cs.name
i:InspectPlayerFromHumanoidDescription(cx,cy)
end
end)
if cs.ticket~=cv or ba then
return
end
cs.opening=false
if cw then
cs.step="menu"
if not ct then
cu.note=l.noMenu
end
else
cs.step=nil
cu.note=string.format(l.menuRefused,au(cx))
cn(cs)
end
cu.draw()
end)
end
local function cs(ct)
local cu=ct.sold or ct
ct.step="prompted"
ct.asked=os.clock()
ct.board.note=if ct.sold then string.format(l.soldPrompt,ct.sold.name)else l.noPopup
local cv,cw=pcall(function()
if cu.kind=="bundle"then
h:PromptBundlePurchase(t,cu.id)
else
h:PromptPurchase(t,cu.id)
end
end)
if not cv then
ct.board.note=string.format(l.refused,au(cw))
cr(ct,true)
end
end
function T.sellAs(ct,cu)
ct.ownUrl=ct.ownUrl or ct.url
ct.sold={kind="bundle",id=cu.id,name=cu.name}
ct.url=ck.url(ct.sold)
ct.findBundle=false
end
function T.sellAlone(ct)
if ct.sold then
ct.sold,ct.url=nil,ct.ownUrl
end
ct.findBundle=false
end
function T.findSource(ct)
local cu=ct.board
co(ct)
local cv=ct.ticket
ct.finding=true
cu.note=nil
cu.draw()
task.spawn(function()
local cw,cx=ck.bundlesOf(ct.id)
if ba or ct.ticket~=cv then
return
end
ct.finding=false
if ct.state=="owned"then
cu.draw()
return
end
local cy=if cw then nil else string.format(l.catalogFailed,au(cx))
if cy and not ct.lookupFailed then
ct.lookupFailed=true
cu.note=cy
cu.draw()
return
end
ct.findBundle=false
local cz=cw and cw[1]
if cz then
T.sellAs(ct,cz)
elseif cw then
ct.noBundle=true
end
cs(ct)
if not cz and ct.step=="prompted"then
cu.note=cy or l.noBundlePrompt
end
cu.draw()
end)
end
function T.press(ct)
if ct.opening or ct.finding then
return
end
local cu=ct.board
if cu.linkShown==ct then
cu.linkShown,cu.note=nil,nil
elseif ct.state=="owned"or ct.step=="menu"then
ct.step,cu.note=nil,nil
cn(ct)
elseif ct.findBundle then
T.findSource(ct)
return
elseif ct.step=="prompted"then
cr(ct)
else
cs(ct)
end
cu.draw()
end
function T.finished(ct,cu,cv)
local cw=false
for cx,cy in{T,U,V}do
for cz,cA in cy.items do
local cB=cA.sold or cA
if(cB.kind==ct and cB.id==cu)or(cA.kind==ct and cA.id==cu)then
if cv then
co(cA)
cA.step,cy.note=nil,nil
cA.bought,cA.state=true,"owned"
cw=true
elseif cA.step=="prompted"and not cA.opening and os.clock()-cA.asked<k.PromptMinTime then
cy.note=l.closedFast
cr(cA,true)
elseif cA.step then
co(cA)
cA.step,cy.note=nil,nil
cn(cA)
end
if cy.draw then
cy.draw()
end
end
end
end
if cw then
T.check()
end
end
end
cp()
end
do
local function cp()
local cq={}
local function cr(cs)
local ct,cu=pcall(function()
return a:GetCharacterAppearanceInfoAsync(cs)
end)
if ct and type(cu)=="table"and type(cu.assets)=="table"then
return cu.assets
end
return nil,if ct then"no data"else cu
end
local cs={}
function U.info(ct)
if cs[ct]then
return cs[ct]
end
local cu,cv=pcall(function()
return h:GetProductInfoAsync(ct,Enum.InfoType.Asset)
end)
if not cu then
cu,cv=pcall(function()
return h:GetProductInfo(ct,Enum.InfoType.Asset)
end)
end
if not cu or type(cv)~="table"then
return nil
end
cs[ct]=cv
return cv
end
local function ct(cu)
local cv=U.info(cu)
if not cv then
return nil
end
if cv.IsLimited or cv.IsLimitedUnique then
return{sale="limited",limit=if cv.IsLimitedUnique then"LimitedU"else"Limited"}
elseif cv.IsPublicDomain then
return{sale="free"}
elseif cv.IsForSale and type(cv.PriceInRobux)=="number"then
return{sale="robux",price=cv.PriceInRobux}
elseif cv.IsForSale==false then
return{sale="offsale"}
end
return{sale="noPrice"}
end
function U.sale(cu)
local cv=U.prices[cu]or ct(cu)
U.prices[cu]=cv
return cv
end
local function cu(cv,cw)
cv.sale,cv.price=cw.sale,cw.price
cv.findBundle=cw.sale=="offsale"and not cv.sold and not cv.noBundle
end
local function cv(cw)
local cx=U.rows[cw]
if not cx then
return
end
local cy=cw.state=="owned"
cx.name.Text=cw.name
cx.text.Text=if cy then l.owned
elseif cw.sale=="robux"then string.format(l.robux,al(cw.price))
elseif cw.sale then l[cw.sale]
else l.priceLoading
local cz=cw.sale=="offsale"
cx.badge.BackgroundColor3=if cy then m.lit elseif cz then m.graphite else m.steel
cx.text.TextColor3=if cy then m.ink elseif cz then m.gray else m.white
cm(cw,cx.caption,cx.slot)
local cA=Y.isOn(cw.kind,cw.id)
if cx.on~=cA then
cx.on=cA
cx.try.BackgroundColor3=if cA then m.lit else m.graphite
cx.trySlot:ClearAllChildren()
F(cx.trySlot,"shirt",13,if cA then m.ink else m.silver)
end
end
local function cw()
local cx,cy,cz=0,false,0
for cA,cB in U.items do
if not cB.sale or cB.checking then
cy=true
elseif cB.sale=="robux"and cB.state~="owned"then
cx+=cB.price
cz+=1
end
end
U.count.Text=if U.status then""else string.format(l.viewCount,#U.items)
U.total.Text=if U.status then""
elseif cy then l.totalLoading
elseif cz==0 then l.totalNone
else string.format(l.total,ak(cx))
local cA=cd(U.person.userId)
U.starButton.BackgroundColor3=if cA then m.lit else m.charcoal
U.starCaption.Text=if cA then l.favorited else l.favorite
U.starCaption.TextColor3=if cA then m.ink else m.silver
U.starSlot:ClearAllChildren()
F(U.starSlot,"star",12,if cA then m.ink else m.silver)
end
local function cx()
U.link.Visible=U.linkShown~=nil
U.link.Text=if U.linkShown then U.linkShown.url else""
U.tip.Visible=U.linkShown==nil
U.tip.Text=U.note or l.viewTip
end
function U.say(cy)
U.note,U.linkShown=cy,nil
U.draw()
end
local function cy(cz)
if U.body then
cv(cz)
cw()
end
end
function U.draw()
if not U.person or not U.body then
return
end
for cz,cA in U.items do
cv(cA)
end
cw()
cx()
end
function U.build()
local cz=U.person
if not cz then
return
end
x(cq)
U.image.Image=string.format("rbxthumb://type=Avatar&id=%.0f&w=420&h=420",cz.userId)
U.display.Text=cz.display or cz.name
U.name.Text="@"..cz.name
table.clear(U.rows)
local cA=U.list
cA:ClearAllChildren()
ag(8).Parent=cA
y("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,2),Parent=cA})
if U.status then
aj({
Name="Note",
Size=UDim2.new(1,-8,0,44),
TextColor3=m.gray,
TextSize=11,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center,
Text=U.status,
Parent=cA,
})
end
for cB,cC in U.items do
local cD=y("Frame",{
Name="Item_"..string.format("%.0f",cC.id),
Size=UDim2.new(1,-4,0,40),
BackgroundColor3=m.charcoal,
LayoutOrder=cB,
Parent=cA,
},{ag(6)})
y("ImageLabel",{
Position=UDim2.fromOffset(4,4),
Size=UDim2.fromOffset(32,32),
BackgroundColor3=m.graphite,
Image=string.format("rbxthumb://type=Asset&id=%.0f&w=150&h=150",cC.id),
Parent=cD,
},{ag(6)})
local cE=aj({
Name="ItemName",
Position=UDim2.fromOffset(41,4),
Size=UDim2.new(1,-139,0,15),
Font=Enum.Font.GothamBold,
TextSize=11,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=cC.name,
Parent=cD,
})
local cF=y("Frame",{
Position=UDim2.fromOffset(41,22),
Size=UDim2.fromOffset(58,13),
Parent=cD,
},{ag(6)})
local cG=aj({
Name="State",
Text="",
Size=UDim2.fromScale(1,1),
Font=Enum.Font.GothamBold,
TextSize=9,
TextXAlignment=Enum.TextXAlignment.Center,
Parent=cF,
})
aj({
Name="Type",
Position=UDim2.fromOffset(102,22),
Size=UDim2.new(1,-200,0,13),
TextColor3=m.gray,
TextSize=9,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=cC.type,
Parent=cD,
})
local cH=y("TextButton",{
Name="Get_"..string.format("%.0f",cC.id),
AnchorPoint=Vector2.new(1,0.5),
Position=UDim2.new(1,-4,0.5,0),
Size=UDim2.fromOffset(58,26),
BackgroundColor3=m.graphite,
AutoButtonColor=false,
Text="",
Parent=cD,
},{ag(6)})
local cI=y("Frame",{
Position=UDim2.fromOffset(6,7),
Size=UDim2.fromOffset(12,12),
BackgroundTransparency=1,
Parent=cH,
})
local cJ=aj({
Name="Caption",
Text="",
Position=UDim2.fromOffset(21,0),
Size=UDim2.new(1,-22,1,0),
TextColor3=m.silver,
TextSize=10,
Parent=cH,
})
local cK=y("TextButton",{
Name="Try_"..string.format("%.0f",cC.id),
AnchorPoint=Vector2.new(1,0.5),
Position=UDim2.new(1,-66,0.5,0),
Size=UDim2.fromOffset(28,26),
BackgroundColor3=m.graphite,
AutoButtonColor=false,
Text="",
Parent=cD,
},{ag(6)})
local cL=y("Frame",{
Size=UDim2.fromScale(1,1),
BackgroundTransparency=1,
Parent=cK,
})
local cM=y("TextButton",{
Name="Look_"..string.format("%.0f",cC.id),
Size=UDim2.new(1,-98,1,0),
BackgroundTransparency=1,
Text="",
Parent=cD,
})
w(cM.Activated,function()
Z.look({
id=cC.id,
kind="asset",
name=cC.name,
type=cC.typeName,
sale=cC.sale,
price=cC.price,
})
end,cq)
U.rows[cC]={
name=cE,
badge=cF,
text=cG,
caption=cJ,
slot=cI,
try=cK,
trySlot=cL,
}
w(cH.Activated,function()
T.press(cC)
end,cq)
w(cK.Activated,function()
Y.names[cC.id]=cC.name
local cN=Y.toggle(cC.kind,cC.id,cC.typeName)
if cN and not ba then
U.say(cN)
end
end,cq)
end
U.draw()
end
local function cz()
U.token+=1
for cA,cB in U.items do
co(cB)
end
U.items,U.linkShown,U.note={},nil,nil
U.menuTried=false
end
local function cA(cB,cC)
task.spawn(function()
local cD=U.sale(cB.id)
local cE=cB.unnamed and U.info(cB.id)
if cC()then
if cE and cE.Name then
cB.name,cB.unnamed=tostring(cE.Name),false
end
cu(cB,cD or{sale="noPrice"})
cy(cB)
end
end)
task.spawn(function()
local cD=cl(cB)
if cC()then
cB.checking=false
cB.state=if cD or cB.bought then"owned"elseif cD==nil then"unknown"else"missing"
cy(cB)
end
end)
end
function U.open(cB)
cz()
local cC=U.token
U.person={userId=cB.userId,name=cB.name,display=cB.display}
U.menu={
board=U,
url=string.format("https://www.roblox.com/users/%.0f/profile",cB.userId),
}
U.status=l.viewLoading
U.build()
local function cD()
return not ba and cC==U.token
end
local function cE()
local cF,cG=pcall(function()
return a:GetHumanoidDescriptionFromUserIdAsync(cB.userId)
end)
if cF then
return cG
end
return a:GetHumanoidDescriptionFromUserId(cB.userId)
end
U.describe=cE
local function cF(cG,cH,cI,cJ)
local cK=string.format("https://www.roblox.com/catalog/%.0f",cG)
local cL={
board=U,
kind="asset",
id=cG,
name=cH,
type=(string.gsub(cJ," Animation$"," Anim")),
typeName=cI,
url=cK,
ownUrl=cK,
describe=cE,
menuName=cB.name,
checking=true,
}
table.insert(U.items,cL)
return cL
end
task.spawn(function()
local cG,cH=cr(cB.userId)
if not cD()then
return
end
if not cG then
U.status=string.format(l.viewFailed,au(cH))
U.build()
return
end
local cI={}
for cJ,cK in cG do
local cL=type(cK)=="table"and cK.id
if type(cL)=="number"and cL>0 and cL%1==0 and#U.items<k.ViewLimit then
local cM=if type(cK.assetType)=="table"then cK.assetType else{}
local cN=cM.name
cI[cL]=true
cF(
cL,
tostring(cK.name or cL),
G.typeName(cM.id)or G.typeName(cN),
if type(cN)=="string"then G.pretty(cN)else""
)
end
end
U.status=if#U.items==0 then l.viewEmpty else nil
U.build()
for cJ,cK in U.items do
cA(cK,cD)
end
local cJ=Y.personOutfit(cB.userId)
if not cD()or not cJ then
return
end
local cK={}
for cL,cM in G.list(cJ)do
if not cI[cM.id]and#U.items<k.ViewLimit then
cI[cM.id]=true
local cN=G.pretty(cM.type)
local cO=cF(cM.id,cN,cM.type,cN)
cO.unnamed=true
table.insert(cK,cO)
end
end
if#cK>0 then
U.status=nil
U.build()
for cL,cM in cK do
cA(cM,cD)
end
end
end)
end
function U.snapshot()
return{person=U.person}
end
function U.restore(cB)
local cC=cB.person
if cC and not(U.person and U.person.userId==cC.userId)then
U.open(cC)
end
end
function U.openRobloxMenu()
local cB=U.menu
local cC=U.token
U.linkShown=nil
local function cD(cE)
U.menuTried=false
cn(cB)
U.note=cE or l.profileCopied
U.draw()
end
if U.menuTried then
cD()
return
end
U.menuTried=true
U.note=l.menuAgain
U.draw()
task.spawn(function()
local cE,cF=pcall(function()
local cE=U.describe()
if not ba and cC==U.token then
i:InspectPlayerFromHumanoidDescription(cE,U.person.name)
end
end)
if not cE and not ba and cC==U.token then
cD(string.format(l.menuRefused,au(cF)))
end
end)
end
function U.close()
cz()
x(cq)
end
function U.make(cB)
local cC=E(cB,"ViewBody","view")
U.body=cC
local cD=y("Frame",{
Name="Stage",
Position=UDim2.fromOffset(12,10),
Size=UDim2.new(1,-24,0,148),
BackgroundColor3=m.white,
Parent=cC,
},{ag(8),ah(m.graphite,m.black,90),af()})
U.image=y("ImageLabel",{
Name="AvatarImage",
Position=UDim2.fromOffset(2,2),
Size=UDim2.fromOffset(120,144),
BackgroundTransparency=1,
ScaleType=Enum.ScaleType.Fit,
Parent=cD,
})
local function cE(cF,cG,cH,cI)
cI.Name=cF
cI.Text=""
cI.Position=UDim2.fromOffset(126,cG)
cI.Size=UDim2.new(1,-132,0,cH)
cI.TextTruncate=Enum.TextTruncate.AtEnd
cI.Parent=cD
return aj(cI)
end
U.display=cE("Display",12,16,{Font=Enum.Font.GothamBold,TextSize=12})
U.name=cE("Username",29,13,{TextSize=10,TextColor3=m.gray})
U.count=cE("Count",54,14,{Font=Enum.Font.GothamBold,TextSize=11,TextColor3=m.silver})
U.total=cE("Total",70,28,{TextSize=10,TextColor3=m.silver,TextWrapped=true})
U.starButton=y("TextButton",{
Name="ViewStar",
Position=UDim2.fromOffset(126,110),
Size=UDim2.new(1,-132,0,28),
AutoButtonColor=false,
Text="",
Parent=cD,
},{ag(6),af()})
U.starSlot=y("Frame",{
Position=UDim2.fromOffset(8,8),
Size=UDim2.fromOffset(12,12),
BackgroundTransparency=1,
Parent=U.starButton,
})
U.starCaption=aj({
Text="",
Position=UDim2.fromOffset(25,0),
Size=UDim2.new(1,-27,1,0),
Font=Enum.Font.GothamBold,
TextSize=10,
Parent=U.starButton,
})
U.list=y("ScrollingFrame",{
Name="ItemList",
Position=UDim2.fromOffset(12,166),
Size=UDim2.new(1,-24,0,126),
BackgroundColor3=m.black,
CanvasSize=UDim2.fromOffset(0,0),
AutomaticCanvasSize=Enum.AutomaticSize.Y,
ScrollingDirection=Enum.ScrollingDirection.Y,
ScrollBarThickness=3,
ScrollBarImageColor3=m.gray,
Parent=cC,
},{ag(8)})
U.tip=aj({
Name="ViewTip",
Text="",
Position=UDim2.fromOffset(14,296),
Size=UDim2.new(1,-28,0,30),
TextColor3=m.gray,
TextSize=10,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center,
Parent=cC,
})
U.link=y("TextBox",{
Name="ViewLink",
Position=UDim2.fromOffset(12,296),
Size=UDim2.new(1,-24,0,30),
BackgroundColor3=m.black,
ClearTextOnFocus=false,
TextEditable=false,
Font=Enum.Font.Gotham,
TextColor3=m.white,
TextSize=10,
TextWrapped=true,
Text="",
Visible=false,
Parent=cC,
},{
ag(8),
af(),
y("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)}),
})
local function cF(cG,cH,cI,cJ,cK)
return B({
Name=cG,
Position=UDim2.fromOffset(cH,330),
Size=UDim2.fromOffset(cI,32),
BackgroundColor3=if cK then m.lit else m.graphite,
TextColor3=if cK then m.ink else m.white,
Text=cJ,
Parent=cC,
},{ag(8),af()})
end
U.wearButton=cF("ViewWear",12,76,l.wear,true)
U.saveButton=cF("ViewSave",92,84,l.saveOutfit,false)
U.menuButton=cF("RobloxMenu",180,88,l.robloxMenu,false)
w(U.saveButton.Activated,function()
local cG,cH=U.person,U.token
if not cG then
return
end
local cI,cJ=Y.personOutfit(cG.userId)
if ba or cH~=U.token then
return
end
U.say(
if cI
then Y.save("@"..cG.name,cI)
else string.format(l.failedData,au(cJ))
)
end,v)
w(U.starButton.Activated,function()
if U.person then
cc(U.person)
end
end,v)
w(U.wearButton.Activated,function()
if U.person then
ca(U.person)
end
end,v)
w(U.menuButton.Activated,function()
if U.person then
U.openRobloxMenu()
end
end,v)
end
end
cp()
end
do
local function cp()
local cq,cr={},{}
local cs=ck.defaults()
local ct,cu,cv=nil,nil,nil
local function cw()
return{
filters=table.clone(cs),
creatorLabel=cu,
results={},
pages=nil,
finished=true,
loading=false,
failure=nil,
}
end
local cx=cw()
local cy={}
local cz,cA=0,false
local cB=nil
local cC="grid"
local cD=nil
local cE={}
local cF,cG=nil,nil
local cH=nil
local cI="catalog"
local cJ={}
local cK={id=t.UserId,name=t.Name}
local cL={}
local cM=0
local cN=nil
local function cO(cP)
return{id=cP.id,kind=cP.kind,name=cP.name,type=cP.type,sale=cP.sale,price=cP.price}
end
local function cP(cQ)
for cR,cS in ap.liked do
if cS.id==cQ.id and cS.kind==cQ.kind then
return cR
end
end
return nil
end
local function cQ()
local cR=#cx.results
local cS=cx.filters
local cT=if cK.id==t.UserId then l.invSelf else string.format(l.invOther,cK.name)
V.status.Text=cB
or(if cx.loading then l.catalogSearching
elseif cx.failure then cx.failure
elseif cR==0 then(if ck.categories[cS.category].liked then l.noLiked elseif cI=="inventory"then l.invEmpty else l.catalogEmpty)
elseif cI=="inventory"then string.format(l.invCount,cR,cT)
else string.format(l.catalogCount,cR,ck.sorts[cS.sort][1]))
end
function V.say(cR)
cB=cR
if cD then
V.note,V.linkShown=cR,nil
V.draw()
end
cQ()
end
local function cR()
local cS=Y.current()
V.wearing.Text=string.format(l.wearingCount,if cS then#G.list(cS)else 0)
end
local function cS(cT)
return cT.kind=="asset"and cT.type==ck.EMOTE
end
local function cT(cU)
return cN~=nil and cN.id==cU.id
end
local function cU(cV,cW)
if cS(cV)then
return if cT(cV)then l.stop else l.play
end
local cX=Y.isOn(cV.kind,cV.id)
if cW then
return if cX then l.tryOff else l.tryShort
end
return if cX then l.takeOff else l.try
end
local function cV()
for cW,cX in cy do
local cY=if cS(cX.item)then cT(cX.item)else Y.isOn(cX.item.kind,cX.item.id)
cX.mark.Transparency=if cY then 0 else 1
cX.button.BackgroundColor3=if cY then m.graphite else m.charcoal
cX.tryText.Text=cU(cX.item,true)
end
cR()
end
local function cW()
local cX=cN
cN=nil
if cX then
pcall(function()
cX.track:Stop()
end)
end
return cX and cX.id
end
local function cX(cY)
if cW()==cY.id then
return l.emoteStopped
end
local cZ=t.Character
local c_=cZ and cZ:FindFirstChildOfClass("Humanoid")
if not c_ or c_.Health<=0 then
return l.noCharacter
end
local c0,c1=pcall(function()
local c2=__rvT1_1.loadEmote(c_,cY.id)
c2.Priority=Enum.AnimationPriority.Action4
c2.Looped=true
c2:Play(0.15)
c2:AdjustSpeed(ap.emoteSpeed)
return c2
end)
if not c0 then
return l.emoteFailed
end
local c2={id=cY.id,track=c1}
cN=c2
V.remember(cY)
task.spawn(function()
local c3=os.clock()
while cN==c2 and not ba do
task.wait(0.2)
if cN~=c2 or ba then
return
end
local c4=os.clock()-c3
local c5=c_.Parent~=nil and c_.Health>0
local c6=c_.MoveDirection
local c7=not ap.keepMoving and c4>0.5 and c6~=nil and c6.Magnitude>0.1
local c8=c4>3 and c1.Length==0
if c5 and not c7 and not c8 then
continue
end
cW()
V.say(if c8 then l.emoteFailed else l.emoteStopped)
V.refresh()
if V.emoteChanged then
V.emoteChanged(if c8 then l.emoteFailed else l.emoteStopped)
end
return
end
end)
return string.format(l.emotePlaying,cY.name)
end
local function cY(cZ)
if cS(cZ)then
local c_=cX(cZ)
if not ba then
V.say(c_)
V.refresh()
end
return
end
Y.names[cZ.id]=cZ.name
if cZ.kind=="asset"and not cZ.type then
local c_=U.info(cZ.id)
cZ.type=c_ and G.typeName(c_.AssetTypeId)
end
local c_=Y.toggle(cZ.kind,cZ.id,cZ.type)
if c_ and not ba then
V.say(c_)
end
end
local cZ
local function c_(c0,c1)
local c2=string.format("%.0f",c0.id)
local c3=B({
Name="Card_"..c2,
LayoutOrder=c1,
Parent=V.grid,
},{ag(8)})
local c4=y("UIStroke",{
Color=m.lit,
Thickness=2,
Transparency=1,
ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
Parent=c3,
})
y("ImageLabel",{
Position=UDim2.fromOffset(6,6),
Size=UDim2.fromOffset(94,94),
BackgroundColor3=m.graphite,
Image=ck.thumbnail(c0),
Parent=c3,
},{ag(6)})
local c5=y("Frame",{
Name="OwnedTag",
Position=UDim2.fromOffset(10,10),
Size=UDim2.fromOffset(54,16),
BackgroundColor3=m.mint,
Visible=c0.owned==true or cL[c0.kind..c0.id]==true,
Parent=c3,
},{ag(8)})
local c6=y("Frame",{
Position=UDim2.fromOffset(5,3),
Size=UDim2.fromOffset(10,10),
BackgroundTransparency=1,
Parent=c5,
})
F(c6,"check",10,m.mintInk)
aj({
Name="Text",
Position=UDim2.fromOffset(17,0),
Size=UDim2.new(1,-19,1,0),
Font=Enum.Font.GothamBold,
TextSize=9,
TextColor3=m.mintInk,
Text=l.owned,
Parent=c5,
})
local c7=c0.limit=="LimitedU"
local c8=y("Frame",{
Name="LimitTag",
Position=UDim2.fromOffset(10,80),
Size=UDim2.fromOffset(if c7 then 54 else 44,16),
BackgroundColor3=if c7 then m.ember else m.amber,
Visible=c0.limit~=nil,
Parent=c3,
},{ag(8)})
aj({
Name="Text",
Size=UDim2.fromScale(1,1),
Font=Enum.Font.GothamBold,
TextSize=9,
TextXAlignment=Enum.TextXAlignment.Center,
TextColor3=if c7 then m.emberInk else m.amberInk,
Text=if c7 then l.tagLimitedU else l.tagLimited,
Parent=c8,
})
aj({
Name="ItemName",
Position=UDim2.fromOffset(6,104),
Size=UDim2.fromOffset(94,14),
Font=Enum.Font.GothamBold,
TextSize=10,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=c0.name,
Parent=c3,
})
aj({
Name="Price",
Position=UDim2.fromOffset(6,121),
Size=UDim2.fromOffset(94,14),
TextColor3=m.gray,
TextSize=10,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=ck.price(c0),
Parent=c3,
})
local c9=B({
Name="Info_"..c2,
Position=UDim2.new(1,-30,0,9),
Size=UDim2.fromOffset(21,21),
BackgroundColor3=m.black,
BackgroundTransparency=0.25,
Parent=c3,
},{ag(11)})
F(c9,"eye",14,m.white)
local function da(db,dc,dd,de,df)
local dg=B({
Name=db..c2,
Position=UDim2.fromOffset(dc,138),
Size=UDim2.fromOffset(46,24),
BackgroundColor3=if df then m.lit else m.graphite,
Parent=c3,
},{ag(6)})
local dh=y("Frame",{
Position=UDim2.fromOffset(5,6),
Size=UDim2.fromOffset(12,12),
BackgroundTransparency=1,
Parent=dg,
})
F(dh,dd,12,if df then m.ink else m.white)
local di=aj({
Name="Text",
Position=UDim2.fromOffset(20,0),
Size=UDim2.new(1,-21,1,0),
Font=Enum.Font.GothamBold,
TextSize=10,
TextColor3=if df then m.ink else m.white,
Text=de,
Parent=dg,
})
return dg,di
end
local db=da("Buy_",6,"shopping-cart",l.buy,true)
local dc,dd=da("Try_",54,if cS(c0)then"play"else"shirt",cU(c0,true),false)
if c0.owned then
db.Visible=false
dc.Position=UDim2.fromOffset(6,138)
dc.Size=UDim2.fromOffset(94,24)
end
V.names=V.names or{}
V.names[c0.kind..string.format("%.0f",c0.id)]=c0.name
cy[c0.kind..c0.id]={item=c0,button=c3,mark=c4,tryText=dd,tag=c5}
w(c3.Activated,function()
cY(c0)
end,cq)
w(c9.Activated,function()
Z.mark()
V.open(c0)
end,cq)
w(db.Activated,function()
Z.mark()
V.open(c0,true)
end,cq)
w(dc.Activated,function()
cY(c0)
end,cq)
end
local function c0()
cM+=1
local c1=cM
local c2={}
for c3,c4 in cy do
if cL[c3]==nil and not c4.item.owned then
table.insert(c2,c3)
end
end
if#c2==0 then
return
end
task.spawn(function()
local c3=0
for c4,c5 in c2 do
local c6=cy[c5]
if ba or cM~=c1 then
return
end
if c6 then
local c7=cl(c6.item)
if c7==nil then
c3+=1
if c3>=3 then
return
end
else
c3=0
cL[c5]=c7
if c6.tag.Parent then
c6.tag.Visible=c7
end
end
task.wait(0.12)
end
end
end)
end
local function c1(c2)
local c3=V.grid
if c2==1 then
x(cq)
table.clear(cy)
c3:ClearAllChildren()
ag(8).Parent=c3
y("UIPadding",{
PaddingLeft=UDim.new(0,2),
PaddingRight=UDim.new(0,2),
PaddingTop=UDim.new(0,2),
PaddingBottom=UDim.new(0,2),
Parent=c3,
})
y("UIGridLayout",{
CellSize=UDim2.fromOffset(106,168),
CellPadding=UDim2.fromOffset(6,6),
HorizontalAlignment=if n then Enum.HorizontalAlignment.Center else Enum.HorizontalAlignment.Left,
SortOrder=Enum.SortOrder.LayoutOrder,
Parent=c3,
})
end
local c4=c3:FindFirstChild("More")
if c4 then
c4:Destroy()
end
for c5=c2,#cx.results do
c_(cx.results[c5],c5)
end
if cx.pages and not cx.finished and not cx.loading then
local c5=B({
Name="More",
LayoutOrder=100000,
Text=l.loadMore,
Parent=c3,
},{ag(8),af()})
w(c5.Activated,function()
V.more()
end,cq)
end
cV()
cQ()
c0()
end
local function c2(c3,c4)
local c5=#c3.results+1
local c6={}
for c7,c8 in c3.results do
c6[c8.kind..c8.id]=true
end
for c7,c8 in c4 do
if not c6[c8.kind..c8.id]then
c6[c8.kind..c8.id]=true
table.insert(c3.results,c8)
end
end
return c5
end
local function c3(c4)
local c5=string.lower(c4.filters.text)
table.clear(c4.results)
for c6,c7 in ap.liked do
if c5==""or string.find(string.lower(c7.name),c5,1,true)then
table.insert(c4.results,cO(c7))
end
end
end
local function c4(c5,c6)
c5.CanvasPosition=c6
task.defer(function()
if not ba then
c5.CanvasPosition=c6
end
end)
end
local function c5(c6)
local c7=string.lower(c6.filters.text)
local c8={}
table.clear(c6.results)
for c9,da in c6.all do
local db=da.kind..da.id
if not c8[db]and(c7==""or string.find(string.lower(da.name),c7,1,true))then
c8[db]=true
table.insert(c6.results,da)
end
end
end
local function c6(c7)
return string.format("%.0f|%d",cK.id,c7.filters.category)
end
local c7=false
local function c8(c9)
local da={}
for db,dc in c9 do
local dd,de=pcall(function()
return Enum.AvatarAssetType[dc]
end)
if dd and de then
table.insert(da,de)
end
end
if#da==0 then
return nil
end
if not c7 then
local db,dc,dd=nil,false,nil
local de=pcall(function()
dd=j.PromptAllowInventoryReadAccessCompleted:Connect(function(de)
db,dc=de,true
end)
j:PromptAllowInventoryReadAccess()
end)
if not de then
if dd then
dd:Disconnect()
end
return nil
end
local df=os.clock()
while not dc and not ba and os.clock()-df<60 do
task.wait(0.2)
end
dd:Disconnect()
if db~=Enum.AvatarPromptResult.Success then
return nil
end
c7=true
end
local db,dc=pcall(function()
return j:GetInventoryAsync(da)
end)
if not db then
db,dc=pcall(function()
return j:GetInventory(da)
end)
end
if not db or not dc then
return nil
end
local dd={}
for de=1,20 do
local df,dg=pcall(function()
return dc:GetCurrentPage()
end)
if not df or type(dg)~="table"then
break
end
for dh,di in dg do
local dj=di.AssetType
if G.isId(di.AssetId)and type(di.Name)=="string"then
table.insert(dd,{
id=di.AssetId,
kind="asset",
name=di.Name,
type=if typeof(dj)=="EnumItem"then dj.Name elseif type(dj)=="string"then dj else nil,
})
end
end
if dc.IsFinished or#dd>=1000 then
break
end
if not pcall(function()
dc:AdvanceToNextPageAsync()
end)then
break
end
end
return dd
end
local function c9(da)
local db=ck.inventoryTypes(ck.categories[da.filters.category])or{}
local dc,dd,de=L(cK.id,db,da.cursor)
if cK.id==t.UserId and not da.cursor and(not dc or(#dc==0 and not dd))then
local df=c8(db)
if df then
dc,dd,de=df,nil,nil
else
dc,dd,de=nil,nil,"Inventory not shared. Open Inventory again and tap Allow."
end
end
if ba then
return
end
da.loading=false
local df=#da.results+1
if dc then
local dg=cK.id==t.UserId
for dh,di in dc do
di.fromInventory=true
if dg then
di.owned,di.sale=true,"noPrice"
end
table.insert(da.all,di)
end
da.cursor,da.finished=dd,dd==nil
c5(da)
else
da.failure=de
end
if cx==da then
c1(if df>#da.results then#da.results+1 else df)
end
end
function V.search()
cz+=1
cA=true
if cI=="limiteds"then
cs.sales=2
end
local da=cx
local db=cw()
cx,cB=db,nil
if cI=="inventory"then
db.all,db.invKey,db.pages={},c6(db),{}
if da.invKey==db.invKey and da.all and#da.all>0 then
db.all,db.cursor,db.finished=da.all,da.cursor,da.finished
c5(db)
c1(1)
V.grid.CanvasPosition=Vector2.new(0,0)
return
end
db.loading,db.finished=true,false
c1(1)
V.grid.CanvasPosition=Vector2.new(0,0)
task.spawn(c9,db)
return
end
local dc=ck.categories[db.filters.category].liked
if dc then
c3(db)
else
db.loading=true
end
c1(1)
V.grid.CanvasPosition=Vector2.new(0,0)
if dc then
return
end
task.spawn(function()
local dd,de=pcall(function()
local dd=ck.search(db.filters)
return{pages=dd,list=ck.readPage(dd)}
end)
if ba then
return
end
db.loading=false
if dd then
db.pages,db.finished=de.pages,de.pages.IsFinished
c2(db,de.list)
else
db.failure=string.format(l.catalogFailed,au(de))
end
if cx==db then
c1(1)
end
end)
end
function V.more()
local da=cx
if da.loading or da.finished or not da.pages then
return
end
da.loading=true
cB,da.failure=nil,nil
c1(#da.results+1)
if da.invKey then
task.spawn(c9,da)
return
end
task.spawn(function()
local db,dc=pcall(function()
da.pages:AdvanceToNextPageAsync()
return ck.readPage(da.pages)
end)
if ba then
return
end
da.loading=false
local dd=#da.results+1
if db then
da.finished=da.pages.IsFinished
dd=c2(da,dc)
else
da.failure=string.format(l.catalogFailed,au(dc))
end
if cx==da then
c1(dd)
end
end)
end
local function da()
local db=0
local dc=ck.defaults()
for dd,de in{"sort","time","sales","offsale","low","high","creator","creatorId"}do
if cs[de]~=dc[de]and not(de=="sales"and cI=="limiteds")then
db+=1
end
end
if cs.creatorName~=""then
db+=1
end
return db
end
function V.drawSections()
if not V.sections then
return
end
for db,dc in V.sections do
local dd=db==cI
dc.BackgroundColor3=if dd then m.lit else m.charcoal
dc.TextColor3=if dd then m.ink else m.silver
end
end
function V.arrange()
if n or not V.sections then
return
end
local db=cI=="inventory"
local dc=V.body:FindFirstChild("Filters")
dc.Visible=not db
V.invBox.Visible,V.invMe.Visible,V.invLoad.Visible=db,db,db
V.invBox.Position,V.invBox.Size=UDim2.fromOffset(12,72),UDim2.fromOffset(204,30)
V.invMe.Position,V.invMe.Size=UDim2.fromOffset(222,72),UDim2.fromOffset(60,30)
V.invLoad.Position,V.invLoad.Size=UDim2.fromOffset(288,72),UDim2.fromOffset(60,30)
local dd=if db then 106 else 72
V.categoryBar.Position=UDim2.fromOffset(12,dd)
V.grid.Position=UDim2.fromOffset(12,dd+34)
V.grid.Size=UDim2.fromOffset(336,418-dd-34)
end
local function db()
V.drawSections()
for dc,dd in V.chips do
local de=dc==cs.category
dd.BackgroundColor3=if de then m.lit else m.charcoal
dd.TextColor3=if de then m.ink else m.silver
dd.Visible=cI~="inventory"or ck.inventoryTypes(ck.categories[dc])~=nil
end
local dc=da()
V.filtersCaption.Text=if dc>0 then string.format(l.filtersCount,dc)else l.filters
end
local function dc(dd,de,df,dg,dh,di)
local dj=B({
Name=dd,
Position=UDim2.fromOffset(dg or 8,de),
Size=UDim2.fromOffset(dh or 320,28),
Text=df,
Parent=V.overlay,
})
w(dj.Activated,di,cr)
return dj
end
local function dd(de)
de.Parent=V.overlay
de.TextSize=de.TextSize or 11
de.TextColor3=de.TextColor3 or m.silver
return aj(de)
end
local function de(df,dg,dh)
local di=D({
Name=df,
Position=UDim2.fromOffset(8,dg),
Size=UDim2.fromOffset(320,dh),
Parent=V.overlay,
})
y("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,2),Parent=di})
return di
end
local function df(dg,dh,di)
aj({
Name=dh,
LayoutOrder=1000,
Size=UDim2.new(1,-6,0,34),
TextColor3=m.gray,
TextSize=10,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center,
Text=di,
Parent=dg,
})
end
local function dg()
if not Z.backToGrid(cx)then
Z.mark()
V.close()
end
end
local function dh(di)
local dj=tonumber(string.match(di,"^%s*(%d+)%s*$"))
return if dj and dj<2^31 then dj else nil
end
local function di()
local dj=ck.creators[cs.creator][2]
local dk=cs.creatorName
ct,cv=nil,nil
if dk==""then
cv=l.creatorType
elseif string.match(dk,"^%d+$")then
if dj=="All"then
cv=l.creatorNeedType
else
local dl=tonumber(dk)
cs.creatorId,cs.creatorName=dl,""
cu=string.format(l.creatorId,dj,dl)
end
elseif dj=="All"then
cv=l.creatorByName
else
cv=l.catalogSearching
cZ()
local dl,dm
if dj=="Group"then
dl,dm=I(dk)
else
dl,dm=H(string.lower(dk))
end
if ba or cs.creatorName~=dk then
return
end
ct=dl
cv=if not dl then dm elseif#dl==0 then l.catalogEmpty else nil
end
cZ()
end
local function dj()
local function dk(dl,dm,dn:string,dp,dq)
dc(dl,dm,string.format(dn,dq[cs[dp]][1]),nil,nil,function()
if dp=="sales"and cI=="limiteds"then
return
end
cs[dp]=cs[dp]%#dq+1
if dp=="creator"then
cs.creatorId,cu,ct=nil,nil,nil
end
cZ()
end)
end
dk("FilterSort",8,l.filterSort,"sort",ck.sorts)
dk("FilterTime",40,l.filterTime,"time",ck.times)
dk("FilterSales",72,l.filterSales,"sales",ck.sales)
dc("FilterOffsale",104,string.format(l.filterOffsale,if cs.offsale then l.on else l.off),nil,nil,function()
cs.offsale=not cs.offsale
cZ()
end)
for dl,dm in{"low","high"}do
local dn=C({
Name=if dm=="low"then"PriceMin"else"PriceMax",
Position=UDim2.fromOffset(8+(dl-1)*163,136),
Size=UDim2.fromOffset(157,28),
PlaceholderText=if dm=="low"then l.priceMin else l.priceMax,
Text=if cs[dm]then tostring(cs[dm])else"",
Parent=V.overlay,
})
w(dn:GetPropertyChangedSignal("Text"),function()
cs[dm]=dh(dn.Text)
end,cr)
end
dk("FilterCreator",168,l.filterCreator,"creator",ck.creators)
local dl=C({
Name="CreatorBox",
Position=UDim2.fromOffset(8,200),
Size=UDim2.fromOffset(250,28),
PlaceholderText=l.creatorPlaceholder,
Text=cs.creatorName,
Parent=V.overlay,
})
w(dl:GetPropertyChangedSignal("Text"),function()
cs.creatorName=string.match(dl.Text,"^%s*(.-)%s*$")
cs.creatorId,cu=nil,nil
end,cr)
dc("CreatorFind",200,l.find,264,64,di)
local dm=de("CreatorList",234,78)
local function dn(dp,dq,dr,ds)
local dt=B({
Name=dp,
LayoutOrder=dq,
Size=UDim2.new(1,-6,0,24),
Font=Enum.Font.Gotham,
Text=dr,
Parent=dm,
},{ag(6)})
w(dt.Activated,ds,cr)
end
if cu then
dn("Picked",0,string.format(l.picked,cu),function()
cs.creatorId,cu=nil,nil
cZ()
end)
end
for dp,dq in ct or{}do
local dr=if dq.members then string.format(l.groupRow,dq.name,dq.members)else"@"..dq.name
dn("Creator_"..string.format("%.0f",dq.userId),dp,dr,function()
cs.creatorId,cs.creatorName=dq.userId,""
cu,ct=dq.name,nil
cZ()
end)
end
if cv then
df(dm,"CreatorNote",cv)
end
dc("FiltersReset",318,l.reset,8,157,function()
local dp,dq=cs.text,cs.category
cs=ck.defaults()
cs.text,cs.category=dp,dq
cu,ct,cv=nil,nil,nil
cZ()
end)
local dp=dc("FiltersApply",318,l.apply,171,157,function()
V.close()
V.search()
end)
dp.BackgroundColor3,dp.TextColor3=m.lit,m.ink
end
local dk={
ClimbAnimation="climb",
FallAnimation="fall",
IdleAnimation="idle",
JumpAnimation="jump",
MoodAnimation="mood",
RunAnimation="run",
SwimAnimation="swim",
WalkAnimation="walk",
}
local function dl()
if cH then
if cH.stage then
cH.stage:Destroy()
end
cH.stage,cH=nil,nil
end
end
local function dm(dn,dp,dq,dr)
local ds=nil
if dr then
ds=y("Animation",{AnimationId="rbxassetid://"..string.format("%.0f",dr)})
else
local dt=dp:FindFirstChild("Animate")
local du=dt and dt:FindFirstChild(dq)
local dv=nil
for dw,dx in if du then du:GetChildren()else{}do
if dx:IsA("Animation")and dx.AnimationId~=""and(not dv or dx.Name<dv.Name)then
dv=dx
end
end
assert(dv,"no animation")
ds=y("Animation",{AnimationId=dv.AnimationId})
end
for dt,du in dp:GetDescendants()do
if du:IsA("LuaSourceContainer")then
du:Destroy()
end
end
local dt=dp:FindFirstChild("HumanoidRootPart")
if dt then
dt.Anchored=true
end
dp:PivotTo(CFrame.identity)
dp.Parent=dn
local du=dp:FindFirstChildOfClass("Humanoid")
local dv=du:FindFirstChildOfClass("Animator")or y("Animator",{Parent=du})
local dw=dv:LoadAnimation(ds)
dw.Looped=true
dw:Play()
end
local function dn(dp)
local dq=y("ViewportFrame",{
Name="Preview",
Position=UDim2.fromOffset(8,8),
Size=UDim2.fromOffset(110,110),
BackgroundColor3=m.graphite,
Ambient=m.silver,
LightColor=m.white,
Parent=V.overlay,
},{ag(8)})
dq.CurrentCamera=y("Camera",{
FieldOfView=40,
CFrame=CFrame.lookAt(Vector3.new(0,0,-9),Vector3.new(0,-0.3,0)),
Parent=dq,
})
local dr=aj({
Name="PreviewNote",
Size=UDim2.fromScale(1,1),
TextColor3=m.silver,
TextSize=10,
TextXAlignment=Enum.TextXAlignment.Center,
Text=l.previewLoading,
Parent=dq,
})
local ds=y("WorldModel",{Parent=dq})
dp.stage,cH=dq,dp
local dt=dp.item.type
task.spawn(function()
local du,dv=pcall(function()
if cS(dp.item)then
return G.describe(G.empty())
end
return G.describe(G.add(G.empty(),dp.item.id,dt))
end)
local dw=nil
if du then
dw=av(dv,Enum.HumanoidRigType.R15)
end
if ba or dp.stage~=dq then
if dw then
dw:Destroy()
end
return
end
if dw and pcall(dm,ds,dw,dk[dt],if cS(dp.item)then dp.item.id else nil)then
dr.Visible=false
else
dr.Text=l.previewFailed
if dw then
dw:Destroy()
end
end
end)
return dq
end
local function dp(dq)
local dr,ds=dq.item,dq.buy
if dr.kind~="asset"then
return
end
if dr.sale=="robux"or dr.sale=="free"or dr.sale=="limited"then
T.sellAlone(ds)
elseif dr.source then
T.sellAs(ds,dr.source)
elseif dr.sale=="offsale"then
ds.findBundle=not ds.sold and not ds.noBundle
else
T.sellAlone(ds)
end
end
local function dq(dr)
local ds=dr.item
if ds.kind~="asset"or ds.sale=="limited"then
return
end
task.spawn(function()
local dt=U.sale(ds.id)
if ba then
return
end
if dt then
if dt.price or dt.sale~=ds.sale then
ds.sale,ds.price=dt.sale,dt.price
end
ds.limit=dt.limit or ds.limit
elseif not ds.sale then
ds.sale="noPrice"
end
if cD==dr then
dp(dr)
V.draw()
end
end)
end
local function dr(ds,dt)
local du=ds.buy
task.spawn(function()
local dv=cl(du)
if ba or cD~=ds then
return
end
du.state=if dv or du.bought then"owned"elseif dv==nil then"unknown"else"missing"
if dv~=nil or du.bought then
local dw=ds.item.kind..ds.item.id
cL[dw]=dv==true or du.bought==true
if cy[dw]and cy[dw].tag.Parent then
cy[dw].tag.Visible=cL[dw]
end
end
V.draw()
if dt and du.state~="owned"and not du.step and not du.finding then
T.press(du)
end
end)
end
local function ds(dt)
if dt.item.kind~="bundle"or dt.parts or dt.loadingParts then
return
end
dt.loadingParts=true
task.spawn(function()
local du,dv=ck.contents(dt.item.id)
if ba then
return
end
dt.loadingParts=false
dt.parts=du
for dw,dx in du or{}do
dx.source=dt.item
end
dt.partsNote=if not du then string.format(l.partsFailed,au(dv))
elseif#du==0 then l.partsEmpty
else nil
if cD==dt then
cZ()
end
end)
end
local function dt(du)
local dv=du.item
if du.about~=nil or du.loadingAbout then
return
end
du.loadingAbout=true
task.spawn(function()
local dw=nil
if dv.kind=="asset"then
dw=U.info(dv.id)
else
local dx,dy=pcall(function()
return h:GetProductInfoAsync(dv.id,Enum.InfoType.Bundle)
end)
if not dx then
dx,dy=pcall(function()
return h:GetProductInfo(dv.id,Enum.InfoType.Bundle)
end)
end
dw=if dx and type(dy)=="table"then dy else nil
end
if ba then
return
end
du.loadingAbout=false
local dx=if dw and type(dw.Description)=="string"then dw.Description else""
dx=string.match(string.gsub(dx,"%c+"," "),"^%s*(.-)%s*$")or""
local dy=utf8.offset(dx,401)
if dy then
dx=string.sub(dx,1,dy-1).."..."
end
du.about=if dx==""then false else dx
local dz=dw and dw.Creator
if not dv.creator and type(dz)=="table"and type(dz.Name)=="string"and dz.Name~=""then
dv.creator=dz.Name
local dA=dz.CreatorTargetId or dz.Id
dv.creatorId=if G.isId(dA)then dA else nil
dv.creatorGroup=string.find(tostring(dz.CreatorType),"Group",1,true)~=nil
end
if cD==du then
cZ()
end
end)
end
local function du()
for dv,dw in V.items do
co(dw)
end
V.items,V.note,V.linkShown={},nil,nil
end
function V.open(dv,dw)
local dx=ck.url(dv)
local dy={
board=V,
kind=dv.kind,
id=dv.id,
name=dv.name,
menuName=dv.name,
url=dx,
ownUrl=dx,
}
if dv.kind=="asset"then
dy.describe=function()
local dz=G.add(G.empty(),dv.id,dv.type or"Hat")
return G.describe(dz or G.empty())
end
end
du()
local dz={item=dv,buy=dy,partsNote=if dv.kind=="bundle"then l.loadingParts else nil}
cD=dz
V.items={dy}
cC="detail"
dp(dz)
cZ()
dr(dz,dw)
dq(dz)
ds(dz)
dt(dz)
end
local function dv()
local dw=cD
dw.bundles,dw.bundleNote=nil,l.catalogSearching
cZ()
local dx,dy=ck.bundlesOf(dw.item.id)
if ba then
return
end
dw.bundles=dx
dw.bundleNote=if not dx then string.format(l.catalogFailed,au(dy))
elseif#dx==0 then l.noBundle
else nil
if cD==dw then
cZ()
end
end
local function dw()
for dx,dy in cE do
local dz=Y.isOn("asset",dx)
dy.button.BackgroundColor3=if dz then m.lit else m.graphite
dy.picture.ImageColor3=if dz then m.ink else m.silver
end
end
local function dx(dy)
dd({
Name="PartsTitle",
Position=UDim2.fromOffset(10,196),
Size=UDim2.fromOffset(316,18),
Font=Enum.Font.GothamBold,
Text=if dy.parts then string.format(l.includedCount,#dy.parts)else l.included,
})
local dz=de("PartList",218,128)
for dA,dB in dy.parts or{}do
local dC=string.format("%.0f",dB.id)
local dD=y("Frame",{
Name="Part_"..dC,
LayoutOrder=dA,
Size=UDim2.new(1,-6,0,36),
BackgroundColor3=m.charcoal,
Parent=dz,
},{ag(6)})
y("ImageLabel",{
Position=UDim2.fromOffset(3,3),
Size=UDim2.fromOffset(30,30),
BackgroundColor3=m.graphite,
Image=ck.thumbnail(dB),
Parent=dD,
},{ag(6)})
aj({
Name="ItemName",
Position=UDim2.fromOffset(39,3),
Size=UDim2.new(1,-103,0,16),
Font=Enum.Font.GothamBold,
TextSize=10,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=dB.name,
Parent=dD,
})
aj({
Name="Type",
Position=UDim2.fromOffset(39,19),
Size=UDim2.new(1,-103,0,13),
TextColor3=m.gray,
TextSize=9,
Text=if dB.type then G.pretty(dB.type)else"",
Parent=dD,
})
local function dE(dF,dG,dH)
local dI=B({
Name=dF..dC,
Position=UDim2.new(1,dG,0,5),
Size=UDim2.fromOffset(26,26),
BackgroundColor3=m.graphite,
Parent=dD,
},{ag(6)})
return dI,F(dI,dH,13,m.silver)
end
local dF,dG=dE("PartTry_",-61,"shirt")
local dH=dE("PartView_",-31,if dk[dB.type]then"play"else"eye")
cE[dB.id]={button=dF,picture=dG}
w(dF.Activated,function()
cY(dB)
end,cr)
w(dH.Activated,function()
Z.mark()
V.open(dB)
end,cr)
end
if dy.partsNote then
df(dz,"PartsNote",dy.partsNote)
end
if dy.item.type=="Animations"then
df(dz,"FeNote",l.feNote)
end
dw()
return dz
end
local function dy(dz)
dc("DetailBundles",198,l.findBundle,nil,nil,dv)
local dA=de("BundleList",232,114)
for dB,dC in dz.bundles or{}do
local dD=B({
Name="Bundle_"..string.format("%.0f",dC.id),
LayoutOrder=dB,
Size=UDim2.new(1,-6,0,28),
Font=Enum.Font.Gotham,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=dC.name.."  |  "..ck.price(dC),
Parent=dA,
},{ag(6)})
w(dD.Activated,function()
Z.mark()
V.open(dC)
end,cr)
end
if dz.bundleNote then
df(dA,"BundleNote",dz.bundleNote)
elseif not dz.bundles and dk[dz.item.type]then
df(dA,"AnimationNote",l.animationTip)
elseif not dz.bundles and cS(dz.item)then
df(dA,"EmoteNote",l.feNote)
end
return dA
end
local function dz()
local dA=cD
local dB,dC=dA.item,dA.buy
if dB.kind=="asset"and(dk[dB.type]or cS(dB))then
local dD=dA.stage or dn(dA)
dD.Parent=V.overlay
else
y("ImageLabel",{
Name="DetailImage",
Position=UDim2.fromOffset(8,8),
Size=UDim2.fromOffset(110,110),
BackgroundColor3=m.graphite,
Image=ck.thumbnail(dB),
Parent=V.overlay,
},{ag(8)})
end
dd({
Name="DetailName",
Position=UDim2.fromOffset(126,8),
Size=UDim2.fromOffset(172,34),
Font=Enum.Font.GothamBold,
TextSize=12,
TextColor3=m.white,
TextWrapped=true,
Text=dB.name,
})
local dD=dc("DetailClose",8,"",302,26,dg)
dD.Size=UDim2.fromOffset(26,26)
F(dD,"x",13,m.gray)
if dB.creator then
local dE=dB.creatorId~=nil
if dE then
y("ImageLabel",{
Name="CreatorIcon",
Position=UDim2.fromOffset(126,48),
Size=UDim2.fromOffset(24,24),
BackgroundColor3=m.graphite,
Image=string.format(
"rbxthumb://type=%s&id=%.0f&w=150&h=150",
if dB.creatorGroup then"GroupIcon"else"AvatarHeadShot",
dB.creatorId
),
Parent=V.overlay,
},{ag(12)})
end
dc("ByCreator",46,string.format(if dB.creatorGroup then l.byGroup else l.byUser,dB.creator),if dE then 156 else 126,if dE then 172 else 202,function()
Z.mark()
local dF=if dB.creatorGroup then 3 else 2
cs.creator,cs.creatorId=dF,dB.creatorId
cs.creatorName=if dB.creatorId then""else dB.creator
cu=if dB.creatorId then dB.creator else nil
cs.text,cs.category,ct="",1,nil
V.box.Text=""
V.close()
db()
V.search()
end)
end
dA.price=dd({
Name="DetailPrice",
Position=UDim2.fromOffset(126,80),
Size=UDim2.fromOffset(202,16),
Font=Enum.Font.GothamBold,
TextColor3=m.white,
Text="",
})
dA.kindText=dd({
Name="DetailType",
Position=UDim2.fromOffset(126,98),
Size=UDim2.fromOffset(202,16),
TextColor3=m.gray,
Text=if dB.type then G.pretty(dB.type)..(if dB.kind=="bundle"then" bundle"else"")else"",
})
dd({
Name="DetailAbout",
Position=UDim2.fromOffset(8,138),
Size=UDim2.fromOffset(320,22),
TextColor3=m.gray,
TextSize=9,
TextWrapped=true,
TextYAlignment=Enum.TextYAlignment.Top,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=if dA.about then dA.about elseif dA.about==false then l.aboutNone else l.aboutLoading,
})
local dE=dc("DetailTry",126,cU(dB,false),8,104,function()
cY(dB)
end)
dE.BackgroundColor3,dE.TextColor3=m.lit,m.ink
dA.try=dE
local dF=dc("DetailBuy",126,"",117,104,function()
T.press(dC)
end)
dA.slot=y("Frame",{
Position=UDim2.fromOffset(26,8),
Size=UDim2.fromOffset(12,12),
BackgroundTransparency=1,
Parent=dF,
})
dA.caption=aj({
Name="Caption",
Position=UDim2.fromOffset(43,0),
Size=UDim2.new(1,-45,1,0),
TextSize=11,
Text=l.buy,
Parent=dF,
})
local dG=cP(dB)~=nil
local dH=dc("DetailLike",126,"",226,102,function()
local dH=cP(dB)
if dH then
table.remove(ap.liked,dH)
elseif#ap.liked>=k.LikedLimit then
V.say(string.format(l.likedFull,k.LikedLimit))
return
else
table.insert(ap.liked,1,cO(dB))
end
aq()
cZ()
end)
dH.BackgroundColor3=if dG then m.lit else m.charcoal
local dI=y("Frame",{
Position=UDim2.fromOffset(22,8),
Size=UDim2.fromOffset(12,12),
BackgroundTransparency=1,
Parent=dH,
})
F(dI,"heart",12,if dG then m.ink else m.silver)
aj({
Position=UDim2.fromOffset(40,0),
Size=UDim2.new(1,-42,1,0),
Font=Enum.Font.GothamBold,
TextSize=11,
TextColor3=if dG then m.ink else m.silver,
Text=if dG then l.liked else l.like,
Parent=dH,
})
dA.tip=dd({
Name="CatalogTip",
Position=UDim2.fromOffset(8,160),
Size=UDim2.fromOffset(320,30),
TextColor3=m.gray,
TextSize=10,
TextWrapped=true,
TextTruncate=Enum.TextTruncate.AtEnd,
TextXAlignment=Enum.TextXAlignment.Center,
Text="",
})
dA.link=C({
Name="CatalogLink",
Position=UDim2.fromOffset(8,160),
Size=UDim2.fromOffset(320,30),
TextEditable=false,
TextSize=10,
Visible=false,
Parent=V.overlay,
})
cF=if dB.kind=="asset"then dy(dA)else dx(dA)
cG=dA
if dA.scroll then
c4(cF,dA.scroll)
end
V.draw()
end
function V.draw()
if not cD or not cD.caption then
return
end
local dA,dB=cD.item,cD.buy
cm(dB,cD.caption,cD.slot)
cD.price.Text=if dA.sale then ck.price(dA,true)else l.priceLoading
local dC=if dA.type then G.pretty(dA.type)..(if dA.kind=="bundle"then" bundle"else"")else""
if dA.limit then
dC=(if dC==""then""else dC.."  -  ")..(if dA.limit=="LimitedU"then l.tagLimitedU else l.tagLimited)
end
local dD=dB.state=="owned"or dA.owned==true
cD.kindText.Text=if dD then(if dC==""then l.owned else dC.."  -  "..l.owned)else dC
cD.kindText.TextColor3=if dD then m.mint else m.gray
cD.link.Visible=V.linkShown~=nil
cD.link.Text=if V.linkShown then V.linkShown.url else""
cD.tip.Visible=V.linkShown==nil
cD.tip.Text=V.note
or(if dB.state=="owned"then l.youOwn
elseif dB.sold then string.format(l.soldTip,dB.sold.name)
elseif dB.findBundle then l.offsaleTip
elseif dA.sale=="offsale"then l.noSourceTip
elseif dA.sale=="limited"then l.limitedTip
else"")
end
local function dA()
dd({
Name="WearingTitle",
Position=UDim2.fromOffset(10,8),
Size=UDim2.fromOffset(200,22),
Font=Enum.Font.GothamBold,
TextSize=12,
Text=l.wearingTitle,
})
local dB=dc("WearingClose",6,"",302,26,dg)
dB.Size=UDim2.fromOffset(26,26)
F(dB,"x",13,m.gray)
local dC=de("WearingList",38,308)
local dD=Y.current()
local dE=if dD then G.list(dD)else{}
if#dE==0 then
df(dC,"Note",l.wearingNone)
end
for dF,dG in dE do
local dH=y("Frame",{
Name="On_"..string.format("%.0f",dG.id),
LayoutOrder=dF,
Size=UDim2.new(1,-6,0,36),
BackgroundColor3=m.charcoal,
Parent=dC,
},{ag(6)})
y("ImageLabel",{
Position=UDim2.fromOffset(3,3),
Size=UDim2.fromOffset(30,30),
BackgroundColor3=m.graphite,
Image=string.format("rbxthumb://type=Asset&id=%.0f&w=150&h=150",dG.id),
Parent=dH,
},{ag(6)})
local dI=aj({
Name="ItemName",
Position=UDim2.fromOffset(39,3),
Size=UDim2.new(1,-75,0,16),
Font=Enum.Font.GothamBold,
TextSize=10,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=Y.names[dG.id]or string.format("ID %.0f",dG.id),
Parent=dH,
})
aj({
Position=UDim2.fromOffset(39,19),
Size=UDim2.new(1,-75,0,13),
TextColor3=m.gray,
TextSize=9,
Text=G.pretty(dG.slot),
Parent=dH,
})
local dJ=B({
Name="Off_"..string.format("%.0f",dG.id),
Position=UDim2.new(1,-31,0,5),
Size=UDim2.fromOffset(26,26),
BackgroundColor3=m.graphite,
Parent=dH,
},{ag(6)})
F(dJ,"x",12,m.silver)
w(dJ.Activated,function()
Y.mix(function(dK)
return G.remove(dK,dG.id)
end)
end,cr)
if not Y.names[dG.id]then
task.spawn(function()
local dK=U.info(dG.id)
if dK and dK.Name then
Y.names[dG.id]=tostring(dK.Name)
dI.Text=tostring(dK.Name)
end
end)
end
end
end
local function dB()
if cF and cG then
cG.scroll=cF.CanvasPosition
end
end
function cZ()
x(cr)
local dC=V.overlay
dB()
cF,cG=nil,nil
table.clear(cE)
if cH then
if cH==cD and cC=="detail"and cH.stage then
cH.stage.Parent=nil
else
dl()
end
end
dC:ClearAllChildren()
dC.Visible=cC~="grid"
V.grid.Visible=cC=="grid"
V.categoryBar.Visible=cC=="grid"and cI~="emotes"
ag(8).Parent=dC
if cC=="filters"then
dj()
elseif cC=="detail"then
dz()
elseif cC=="wearing"then
dA()
end
if n then
o.arrange()
end
db()
end
function V.close()
if cC=="grid"then
return false
end
dB()
cF,cG=nil,nil
du()
cD=nil
cC="grid"
cZ()
return true
end
function V.currentMode()
return cI
end
function V.emote(dC)
return cX(dC)
end
function V.playing(dC)
return cT(dC)
end
function V.owns(dC)
return cl(dC)
end
function V.remember(dC)
for dD,dE in ap.recent do
if dE.kind==dC.kind and dE.id==dC.id then
table.remove(ap.recent,dD)
break
end
end
local dD=cO(dC)
dD.type=dD.type or ck.EMOTE
table.insert(ap.recent,1,dD)
while#ap.recent>8 do
table.remove(ap.recent)
end
aq()
end
function V.setSpeed(dC)
ap.emoteSpeed=dC
aq()
if cN then
pcall(function()
cN.track:AdjustSpeed(dC)
end)
end
end
function V.setKeep(dC)
ap.keepMoving=dC
aq()
end
function V.playPinned(dC)
local dD=0
for dE,dF in ap.liked do
if cS(dF)then
dD+=1
if dD==dC then
local dG=cX(dF)
V.say(dG)
V.refresh()
if V.emoteChanged then
V.emoteChanged(dG)
end
return
end
end
end
end
function V.isLiked(dC)
return cP(dC)~=nil
end
function V.toggleLike(dC)
local dD=cP(dC)
if dD then
table.remove(ap.liked,dD)
elseif#ap.liked>=k.LikedLimit then
return string.format(l.likedFull,k.LikedLimit)
else
table.insert(ap.liked,1,cO(dC))
end
aq()
return nil
end
function V.covered()
return cC~="grid"
end
local function dC()
for dD,dE in ck.categories do
if dE.assets and dE.assets[1]==ck.EMOTE then
return dD
end
end
return 1
end
function V.setMode(dD)
if dD==cI then
return
end
cz+=1
cM+=1
V.close()
cJ[cI]={filters=cs,session=cx,creatorLabel=cu,searched=cA,mine=cK}
cI=dD
local dE=cJ[dD]
if dE then
cs,cx,cu,cA,cK=dE.filters,dE.session,dE.creatorLabel,dE.searched,dE.mine
else
cs=ck.defaults()
if dD=="emotes"then
cs.category=dC()
elseif dD=="limiteds"then
cs.sales=2
end
cu,cA=nil,false
cx=cw()
cK={id=t.UserId,name=t.Name}
end
ct,cv,cB=nil,nil,nil
V.box.Text=cs.text
V.invBox.Text=if cK.id==t.UserId then""else cK.name
if o.retitle then
o.retitle()
end
V.arrange()
V.drawSections()
V.search()
cZ()
end
local function dD()
local dE=string.match(V.invBox.Text,"^%s*@?(.-)%s*$")or""
cz+=1
local dF=cz
task.spawn(function()
local dG,dH=t.UserId,t.Name
if dE~=""then
dG,dH=nil,dE
local dI=tonumber(dE)
local dJ,dK
if dI and G.isId(dI)then
dJ,dK=pcall(function()
return a:GetNameFromUserIdAsync(dI)
end)
dG,dH=dI,if dJ and type(dK)=="string"then dK else dE
else
dJ,dK=pcall(function()
return a:GetUserIdFromNameAsync(dE)
end)
dG=if dJ and G.isId(dK)then dK else nil
end
end
if ba or dF~=cz then
return
end
if not dG then
cB=l.invNoUser
cQ()
return
end
if cI=="inventory"then
cK={id=dG,name=dH}
V.search()
end
end)
end
function V.snapshot()
dB()
return{session=cx,shown=cC,detail=cD,scroll=V.grid.CanvasPosition,mine=cK,mode=cI}
end
function V.restore(dE)
if dE.mode and dE.mode~=cI then
V.setMode(dE.mode)
end
cz+=1
V.close()
cx=dE.session
cK=dE.mine or cK
cs=table.clone(cx.filters)
cu,ct,cv=cx.creatorLabel,nil,nil
V.box.Text=cs.text
cB=nil
if ck.categories[cs.category].liked then
c3(cx)
end
c1(1)
c4(V.grid,dE.scroll)
cC,cD=dE.shown,dE.detail
if cD then
local dF=cD.buy
dF.step,dF.copied=nil,false
V.items={dF}
end
cZ()
if cD then
dr(cD)
ds(cD)
if cD.item.sale==nil then
dq(cD)
else
dp(cD)
V.draw()
end
end
end
function V.looksLike(dE)
if dE.shown~="grid"or cC~="grid"then
return false
end
local dF,dG=dE.session.filters,cx.filters
for dH,dI in{"text","category","sort","time","sales","offsale","low","high","creator","creatorId","creatorName"}do
if dF[dI]~=dG[dI]then
return false
end
end
return true
end
function V.refresh()
cV()
if cC=="wearing"then
cZ()
elseif cD and cD.try then
cD.try.Text=cU(cD.item,false)
dw()
end
end
function V.show()
if not cA then
V.search()
end
cV()
end
function V.stop()
cz+=1
cM+=1
cW()
for dE,dF in V.items do
co(dF)
end
x(cq)
x(cr)
dl()
end
function V.make(dE)
local dF=E(dE,"CatalogBody","catalog")
V.body=dF
local dG=y("Frame",{
Name="CatalogSearch",
Position=UDim2.fromOffset(12,8),
Size=UDim2.fromOffset(240,30),
BackgroundColor3=m.black,
Parent=dF,
},{ag(8),af()})
local dH=y("Frame",{
Position=UDim2.fromOffset(9,8),
Size=UDim2.fromOffset(14,14),
BackgroundTransparency=1,
Parent=dG,
})
F(dH,"search",13,m.gray)
V.box=C({
Name="CatalogBox",
Position=UDim2.fromOffset(30,0),
Size=UDim2.new(1,-38,1,0),
BackgroundTransparency=1,
PlaceholderText=l.catalogPlaceholder,
Text=cs.text,
TextXAlignment=Enum.TextXAlignment.Left,
Parent=dG,
},{})
local dI=B({
Name="Filters",
Position=UDim2.fromOffset(258,36),
Size=UDim2.fromOffset(90,30),
Parent=dF,
})
local dJ=y("Frame",{
Position=UDim2.fromOffset(9,9),
Size=UDim2.fromOffset(12,12),
BackgroundTransparency=1,
Parent=dI,
})
F(dJ,"sliders-horizontal",12,m.silver)
V.filtersCaption=aj({
Position=UDim2.fromOffset(27,0),
Size=UDim2.new(1,-29,1,0),
Font=Enum.Font.GothamBold,
TextSize=10,
TextColor3=m.silver,
Text=l.filters,
Parent=dI,
})
V.categoryBar=D({
Name="Categories",
Position=UDim2.fromOffset(12,72),
Size=UDim2.fromOffset(336,30),
BackgroundTransparency=1,
AutomaticCanvasSize=Enum.AutomaticSize.X,
ScrollingDirection=Enum.ScrollingDirection.X,
ScrollBarThickness=2,
Parent=dF,
},{
y("UIListLayout",{
FillDirection=Enum.FillDirection.Horizontal,
SortOrder=Enum.SortOrder.LayoutOrder,
Padding=UDim.new(0,4),
}),
})
V.sections={}
for dK,dL in
{{"catalog",l.sectionStore},{"inventory",l.sectionInventory},{"limiteds",l.sectionLimiteds}}
do
local dM=B({
Name="Section_"..dL[1],
Position=UDim2.fromOffset(12+(dK-1)*113,6),
Size=UDim2.fromOffset(110,26),
TextSize=11,
Text=dL[2],
Parent=dF,
},{ag(13)})
V.sections[dL[1]]=dM
w(dM.Activated,function()
V.setMode(dL[1])
end,v)
end
V.invBox=C({
Name="InventoryBox",
BackgroundColor3=m.black,
PlaceholderText=l.invPlaceholder,
Text="",
TextXAlignment=Enum.TextXAlignment.Left,
Visible=false,
Parent=dF,
},{ag(8),af()})
V.invMe=B({Name="InventoryMe",Text=l.invMe,Visible=false,Parent=dF})
V.invLoad=B({Name="InventoryLoad",Text=l.invLoad,Visible=false,Parent=dF})
V.chips={}
for dK,dL in ck.categories do
local dM=B({
Name="Cat"..dK,
LayoutOrder=dK,
Size=UDim2.fromOffset(#dL.name*7+18,24),
TextSize=10,
Text=dL.name,
Parent=V.categoryBar,
},{ag(12)})
V.chips[dK]=dM
w(dM.Activated,function()
if cs.category~=dK then
Z.mark()
end
cs.category=dK
db()
V.search()
end,v)
end
V.grid=D({
Name="Grid",
Position=UDim2.fromOffset(12,106),
Size=UDim2.fromOffset(336,312),
Parent=dF,
})
V.overlay=y("Frame",{
Name="Overlay",
Position=UDim2.fromOffset(12,72),
Size=UDim2.fromOffset(336,346),
BackgroundColor3=m.black,
ClipsDescendants=true,
Visible=false,
ZIndex=3,
Parent=dF,
})
V.status=aj({
Name="CatalogNote",
Position=UDim2.fromOffset(14,420),
Size=UDim2.fromOffset(332,14),
TextColor3=m.gray,
TextSize=10,
TextTruncate=Enum.TextTruncate.AtEnd,
Text="",
Parent=dF,
})
local function dK(dL,dM,dN,dO)
return B({
Name=dL,
Position=UDim2.fromOffset(dM,438),
Size=UDim2.fromOffset(dN,30),
Text=dO,
Parent=dF,
})
end
w(V.invLoad.Activated,dD,v)
w(V.invBox.FocusLost,function(dL)
if dL then
dD()
end
end,v)
w(V.invMe.Activated,function()
V.invBox.Text=""
dD()
end,v)
V.wearing=dK("WearingButton",12,112,"")
local dL=dK("SaveLook",130,112,l.saveOutfit)
dL.BackgroundColor3,dL.TextColor3=m.lit,m.ink
local dM=dK("ResetLook",248,100,l.resetLook)
local function dN()
if bk=="catalog"then
Z.mark("typing")
end
V.close()
V.search()
end
w(V.box:GetPropertyChangedSignal("Text"),function()
local dO=string.match(V.box.Text,"^%s*(.-)%s*$")
if dO==cs.text then
return
end
cs.text=dO
cz+=1
local dP=cz
task.delay(k.CatalogDelay,function()
if not ba and dP==cz then
dN()
end
end)
end,v)
w(V.box.FocusLost,function(dO)
if not dO then
return
end
if cs.text~=cx.filters.text then
dN()
else
V.search()
end
end,v)
w(dI.Activated,function()
if cC=="filters"then
V.close()
V.search()
return
end
Z.mark()
V.close()
cC="filters"
cZ()
end,v)
w(V.wearing.Activated,function()
if cC=="wearing"then
dg()
return
end
Z.mark()
V.close()
cC="wearing"
cZ()
end,v)
w(dL.Activated,function()
local dO=Y.base()
if not ba then
V.say(Y.save(nil,dO))
end
end,v)
w(dM.Activated,function()
ci()
V.refresh()
end,v)
w(V.grid:GetPropertyChangedSignal("CanvasPosition"),function()
local dO=V.grid
local dP=dO.CanvasPosition.Y
if dP>0 and dP+dO.AbsoluteWindowSize.Y>=dO.AbsoluteCanvasSize.Y-60 then
V.more()
end
end,v)
end
function V.build()
if cH then
cH.stage,cH=nil,nil
end
cF,cG=nil,nil
c1(1)
cZ()
end
end
cp()
end
do
local function cp()
local cq={}
local cr,cs=nil,nil
function W.say(ct)
cr=ct
W.note.Text=ct or l.outfitsTip
end
function W.refresh()
local ct=W.list
if not ct then
return
end
x(cq)
ct:ClearAllChildren()
ag(8).Parent=ct
y("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,2),Parent=ct})
if#ap.outfits==0 then
aj({
Name="Note",
Size=UDim2.new(1,-6,0,44),
TextColor3=m.gray,
TextSize=10,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center,
Text=l.outfitsNone,
Parent=ct,
})
end
local function cu(cv)
return function()
local cw=cv()
if cw then
W.say(cw)
end
task.defer(W.refresh)
end
end
for cv,cw in ap.outfits do
local cx=cw.id
local cy=y("Frame",{
Name="Outfit_"..cx,
LayoutOrder=cv,
Size=UDim2.new(1,-6,0,46),
BackgroundColor3=if bq and bq.outfit==cw.outfit then m.graphite else m.charcoal,
Parent=ct,
},{ag(6)})
local cz=C({
Name="Name_"..cx,
Position=UDim2.fromOffset(8,4),
Size=UDim2.new(1,-118,0,22),
BackgroundTransparency=1,
Font=Enum.Font.GothamBold,
Text=cw.name,
TextXAlignment=Enum.TextXAlignment.Left,
ClipsDescendants=true,
Parent=cy,
},{})
aj({
Position=UDim2.fromOffset(8,27),
Size=UDim2.new(1,-118,0,14),
TextColor3=m.gray,
TextSize=10,
Text=string.format(l.viewCount,#G.list(cw.outfit)),
Parent=cy,
})
local function cA(cB,cC,cD,cE,cF,cG)
local cH=B({
Name=cB..cx,
Position=UDim2.new(1,cC,0,10),
Size=UDim2.fromOffset(cD,26),
BackgroundColor3=if cG then m.lit else m.graphite,
TextColor3=if cG then m.ink else m.silver,
TextSize=10,
Text=cF,
Parent=cy,
},{ag(6),af()})
if cE then
F(cH,cE,13,if cG then m.ink else m.silver)
end
return cH
end
local cB=cA("WearOutfit_",-108,30,"shirt","",false)
local cC=cA("Auto_",-74,36,nil,"R15",ap.r15==cx)
local cD=cA("Drop_",-34,30,"trash-2","",cs==cx)
w(cz.FocusLost,cu(function()
return Y.rename(cx,cz.Text)
end),cq)
w(cB.Activated,function()
Y.wear(cx)
end,cq)
w(cC.Activated,cu(function()
return Y.setAuto(cx)
end),cq)
w(cD.Activated,cu(function()
if cs==cx then
cs=nil
return Y.delete(cx)
end
cs=cx
task.delay(3,function()
if not ba and cs==cx then
cs=nil
W.refresh()
end
end)
return l.confirmDelete
end),cq)
end
local cv=Y.find(ap.r15)
W.auto.Text=string.format(l.r15Label,if cv then cv.name else l.off)
W.mode.Text=if ap.r15Mode=="bob"then l.r15Bob else l.r15Always
W.note.Text=cr or l.outfitsTip
end
function W.stop()
x(cq)
end
function W.make(ct)
local cu=E(ct,"OutfitsBody","outfits")
W.body=cu
local cv=B({
Name="SaveCurrent",
Position=UDim2.fromOffset(12,8),
Size=UDim2.new(1,-24,0,32),
BackgroundColor3=m.lit,
TextColor3=m.ink,
TextSize=12,
Text=l.saveCurrent,
Parent=cu,
},{ag(8),ah(m.white,m.silver,90)})
W.list=D({
Name="OutfitList",
Position=UDim2.fromOffset(12,48),
Size=UDim2.new(1,-24,0,236),
Parent=cu,
})
W.auto=aj({
Name="R15Label",
Position=UDim2.fromOffset(14,290),
Size=UDim2.new(1,-28,0,18),
Font=Enum.Font.GothamBold,
TextSize=11,
TextColor3=m.silver,
TextTruncate=Enum.TextTruncate.AtEnd,
Text="",
Parent=cu,
})
W.mode=B({
Name="R15Mode",
Position=UDim2.fromOffset(12,312),
Size=UDim2.new(1,-24,0,30),
Text="",
Parent=cu,
})
W.note=aj({
Name="OutfitNote",
Position=UDim2.fromOffset(14,348),
Size=UDim2.new(1,-28,0,36),
TextColor3=m.gray,
TextSize=10,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center,
Text=l.outfitsTip,
Parent=cu,
})
w(cv.Activated,function()
local cw=Y.current()
local cx=if bq and not bq.custom and not Y.draft then bq.title else nil
local cy=cw or Y.base()
if not ba then
W.say(Y.save(cx,cy))
W.refresh()
end
end,v)
w(W.mode.Activated,function()
Y.toggleMode()
W.refresh()
end,v)
end
end
cp()
end
do
local function cp()
local cq=nil
local cr,cs,ct,cu=nil,nil,nil,false
local cv=nil
local cw={hidden=l.floatHidden,always=l.floatAlways,off=l.floatOff}
local cx={hidden="always",always="off",off="hidden"}
function X.say(cy)
X.note.Text=cy or l.prefsTip
end
local function cy()
if not X.dock then
return
end
X.dock.Visible=ap.float=="always"or(ap.float=="hidden"and bc)
local cz=be~=nil
if X.dockShows~=cz then
X.dockShows=cz
X.head.BackgroundColor3=if cz then m.lit else m.charcoal
X.head:ClearAllChildren()
ag(20).Parent=X.head
af().Parent=X.head
F(X.head,if cz then"pause"else"play",16,if cz then m.ink else m.white)
end
end
X.drawDock=cy
function X.cancel()
if cq then
cq=nil
X.say(nil)
end
end
function X.refresh()
for cz,cA in X.keys do
local cB=ap.keys[cz]
cA.Text=if cq==cz then l.pressKey elseif cB==""then l.keyNone else cB
cA.BackgroundColor3=if cq==cz then m.lit else m.graphite
cA.TextColor3=if cq==cz then m.ink else m.white
end
cy()
end
function X.setHidden(cz)
if cz and ap.keys.hide==""and ap.float=="off"then
X.say(l.hideRefused)
return
end
bc=cz
if n then
n.setHidden(bc)
else
aC.Visible=not bc
end
cy()
end
local cz={One=1,Two=2,Three=3,Four=4,Five=5,Six=6,Seven=7,Eight=8,Nine=9}
function X.key(cA,cB)
if cA.UserInputType~=Enum.UserInputType.Keyboard then
return false
end
local cC=cA.KeyCode.Name
local cD=n~=nil and(n.active()~="bob"or n.minimized())
if bc or bb or cD or bk~="settings"then
cq=nil
end
if cq then
if cC~="Escape"then
local cE=if cC=="Backspace"then""else cC
for cF,cG in ap.keys do
if cG==cE then
ap.keys[cF]=""
end
end
ap.keys[cq]=cE
aq()
end
cq=nil
X.say(nil)
X.refresh()
return true
end
if cB or f:GetFocusedTextBox()then
return false
end
local cE=cz[cC]
if cE then
if f:IsKeyDown(Enum.KeyCode.LeftAlt)then
V.playPinned(cE)
return true
end
return false
end
if cC==ap.keys.hide then
X.setHidden(not bc)
elseif cC==ap.keys.head then
b1()
elseif cC==ap.keys.copy then
cj()
elseif cC==ap.keys.emotes then
V.toggleEmotes()
elseif cC==ap.keys.tools then
V.toggleTools()
else
return false
end
return true
end
local function cA(cB)
if not X.dock then
return
end
local cC=aA.AbsoluteSize
cv=Vector2.new(
math.clamp(cB.X,0,math.max(0,cC.X-90)),
math.clamp(cB.Y,0,math.max(0,cC.Y-40))
)
X.dock.Position=UDim2.fromOffset(cv.X,cv.Y)
end
function X.fit()
local cB=aA.AbsoluteSize
if cB.X>0 and cB.Y>0 then
cA(cv or Vector2.new(12,cB.Y*0.4))
end
end
function X.drag(cB)
if not cr then
return
end
local cC=cr.UserInputType==Enum.UserInputType.MouseButton1
and cB.UserInputType==Enum.UserInputType.MouseMovement
if cC or cB==cr then
local cD=cB.Position-cs
cu=cu or math.abs(cD.X)+math.abs(cD.Y)>6
if cu then
cA(ct+Vector2.new(cD.X,cD.Y))
end
end
end
function X.release(cB)
if not cB or cB==cr or cB.UserInputType==Enum.UserInputType.MouseButton1 then
cr=nil
end
end
function X.make(cB)
local cC=E(cB,"SettingsBody","settings")
X.body=cC
aj({
Name="HotkeysTitle",
Position=UDim2.fromOffset(14,8),
Size=UDim2.new(1,-28,0,18),
Font=Enum.Font.GothamBold,
TextSize=11,
TextColor3=m.silver,
Text=l.hotkeys,
Parent=cC,
})
X.keys={}
for cD,cE in{{"head",l.keyHead},{"hide",l.keyHide},{"copy",l.keyCopy},{"emotes",l.keyEmotes},{"tools",l.keyTools}}do
local cF=cE[1]
local cG=y("Frame",{
Name="KeyRow_"..cF,
Position=UDim2.fromOffset(12,cD*36-6),
Size=UDim2.new(1,-24,0,32),
BackgroundColor3=m.charcoal,
Parent=cC,
},{ag(8),af()})
aj({
Position=UDim2.fromOffset(10,0),
Size=UDim2.new(1,-118,1,0),
TextSize=11,
Text=cE[2],
Parent=cG,
})
local cH=B({
Name="Key_"..cF,
Position=UDim2.new(1,-106,0,4),
Size=UDim2.fromOffset(102,24),
TextSize=10,
Parent=cG,
},{ag(6)})
X.keys[cF]=cH
w(cH.Activated,function()
cq=if cq==cF then nil else cF
X.say(if cq then l.pressKeyTip else nil)
X.refresh()
end,v)
end
local cD=B({
Name="HideNow",
Position=UDim2.fromOffset(12,216),
Size=UDim2.new(1,-24,0,32),
BackgroundColor3=m.graphite,
TextColor3=m.white,
Text=l.hideNow,
Parent=cC,
})
X.note=aj({
Name="PrefsNote",
Position=UDim2.fromOffset(14,254),
Size=UDim2.new(1,-28,0,52),
TextColor3=m.gray,
TextSize=10,
TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center,
Text=l.prefsTip,
Parent=cC,
})
w(cD.Activated,function()
X.setHidden(true)
end,v)
end
end
cp()
end
do
local function cp()
local cq=440
local cr=34
local cs={main=276,avatar=290,view=290,outfits=280,settings=240,catalog=320}
o.tab="bob"
o.rootTab="bob"
o.last={bob="main",copier="avatar"}
o.stacks={bob={past=Z.past,ahead=Z.ahead},copier={past={},ahead={}},catalog={past={},ahead={}}}
function o.tabOf(ct)
if ct=="catalog"then
return"catalog"
elseif ct=="avatar"or ct=="view"then
return"copier"
end
return"bob"
end
function o.use(ct)
if ct==o.tab then
return
end
o.tab=ct
Z.past,Z.ahead=o.stacks[ct].past,o.stacks[ct].ahead
Z.tag=nil
end
local function ct(cu,cv,cw,cx,cy)
if cu then
cu.AnchorPoint=Vector2.new(0,0)
cu.Position=UDim2.fromOffset(math.floor(cv),math.floor(cw))
cu.Size=UDim2.fromOffset(math.floor(cx),math.floor(cy))
end
return cu
end
local function cu(cv,cw,cx,cy,cz,cA)
return ct(cv:FindFirstChild(cw),cx,cy,cz,cA)
end
local function cv(cw,cx)
local cy=y("Frame",{Name=cx,ZIndex=0,Parent=cw})
n.card(cy)
return cy
end
local function cw(cx)
local cy=cv(cx,"HostHeader")
cy.Size=UDim2.new(1,0,0,cr)
y("Frame",{
Name="Glow",
Size=UDim2.fromScale(1,1),
BackgroundColor3=m.lit,
ZIndex=0,
Parent=cy,
},{
ag(11),
y("UIGradient",{
Transparency=NumberSequence.new({
NumberSequenceKeypoint.new(0,0.72),
NumberSequenceKeypoint.new(0.6,1),
NumberSequenceKeypoint.new(1,1),
}),
}),
})
end
function o.catalogPanel()
o.catalogScale=y("UIScale",{})
o.catalogRoot=y("Frame",{
Name="CatalogWindow",
BackgroundTransparency=1,
Parent=n.holders.catalog,
},{o.catalogScale})
o.catalogCards=y("Frame",{
Name="CatalogPanel",
Size=UDim2.fromScale(1,1),
BackgroundTransparency=1,
ClipsDescendants=true,
Parent=o.catalogRoot,
})
return o.catalogCards
end
function o.build()
local cx=aV.Parent
aC.Parent=n.holders.bob
cx.BackgroundTransparency=1
cx:FindFirstChildOfClass("UIStroke").Transparency=1
cx:FindFirstChild("Divider").Visible=false
aF.Visible=false
aH.Visible=false
cw(cx)
aQ.Active=false
aQ.Size=UDim2.new(1,-104,0,cr)
aR.Position=UDim2.fromOffset(14,0)
aR.Size=UDim2.new(0,136,1,0)
aR.TextSize=15
o.subtitle=aj({
Name="HostPage",
Position=UDim2.fromOffset(153,0),
Size=UDim2.new(1,-160,1,0),
Font=Enum.Font.GothamBold,
TextSize=11,
TextColor3=m.lit,
TextTruncate=Enum.TextTruncate.AtEnd,
Text="",
Parent=aQ,
})
ct(aS,0,4,26,26).Position=UDim2.new(1,-62,0,4)
ct(aT,0,4,26,26).Position=UDim2.new(1,-32,0,4)
local cy=o.catalogCards
cw(cy)
o.catalogTitle=aj({
Name="Title",
Position=UDim2.fromOffset(14,0),
Size=UDim2.fromOffset(80,cr),
Font=Enum.Font.GothamBold,
TextSize=14,
Text=l.catalogTitle,
Parent=cy,
})
local function cz(cA,cB,cC,cD,cE)
local cF=B({
Name=cA,
Size=UDim2.fromOffset(80,28),
Parent=V.body,
},{ag(14)})
local cG=y("Frame",{
Name="Slot",
Position=UDim2.fromOffset(if cD then 9 else 59,7),
Size=UDim2.fromOffset(14,14),
BackgroundTransparency=1,
Parent=cF,
})
F(cG,cB,14,m.steel)
aj({
Name="Text",
Position=UDim2.fromOffset(if cD then 27 else 10,0),
Size=UDim2.fromOffset(48,28),
Font=Enum.Font.GothamBold,
TextSize=11,
TextColor3=m.steel,
Text=cC,
Parent=cF,
})
w(cF.Activated,cE,v)
return cF
end
o.back=cz("Back","arrow-left",l.backText,true,function()
Z.back()
end)
o.forward=cz("Forward","arrow-right",l.forwardText,false,function()
Z.next()
end)
o.hint=aj({
Name="EmoteHint",
Font=Enum.Font.Gotham,
TextSize=10,
TextColor3=m.gray,
TextWrapped=true,
Text=l.emotesHint,
Visible=false,
Parent=V.body,
})
for cA,cB in{{"WearingButton",-346,104},{"SaveLook",-242,92},{"ResetLook",-144,76}}do
local cC=V.body:FindFirstChild(cB[1])
cC.Parent=cy
cC.Position=UDim2.new(1,cB[2],0,4)
cC.Size=UDim2.fromOffset(cB[3],26)
end
o.cards={}
local cA={
main=aD,
avatar=aV,
view=U.body,
outfits=W.body,
settings=X.body,
catalog=V.body,
}
for cB,cC in cA do
o.cards[cB]={cv(cC,"CardLeft")}
if cB~="catalog"then
table.insert(o.cards[cB],cv(cC,"CardRight"))
end
end
for cB,cC in{{aD,"ShopTitle"},{X.body,"HotkeysTitle"}}do
cC[1]:FindFirstChild(cC[2]).TextColor3=m.lit
end
aU.catalog.Visible=false
end
local cx={}
function cx.main(cy,cz,cA,cB,cC)
ct(aE,12,8,cA-24,34)
ct(aL,10,48,cA-20,46)
ct(aI,10,100,cA-20,34)
local cD=(cA-20-24)/5
local cE=math.clamp(cz-152,48,72)
for cF,cG in{"avatar","outfits","settings","emotes","tools"}do
local cH=ct(aU[cG],10+(cF-1)*(cD+6),142,cD,cE)
local cI=cH:FindFirstChildOfClass("Frame")
cI.Position=UDim2.new(0.5,-7,0.5,-16)
local cJ=cH:FindFirstChildOfClass("TextLabel")
cJ.Position=UDim2.new(0,0,0.5,4)
cJ.TextSize=10
end
cu(aD,"ShopTitle",cB+12,8,cC-90,18)
ct(T.refresh,cB+cC-70,8,60,18)
local cF=32
for cG,cH in T.items do
cu(aD,"Shop"..cH.key,cB+8,cF,cC-16,36)
cF+=42
end
ct(T.tip,cB+10,cF+2,cC-20,cz-cF-10)
ct(T.link,cB+8,cF+2,cC-16,34)
end
function cx.avatar(cy,cz,cA,cB,cC)
cu(aV,"SearchBar",8,8,cA-16,32)
cu(aV,"Tabs",8,46,cA-16,26)
for cD,cE in{aX,Q,a3}do
ct(cE,8,78,cA-16,cz-86)
end
ct(N,cB+8,8,cC-16,30)
ct(O,cB+8,44,cC-16,30)
ct(aY,cB+12,80,cC-24,cz-132)
ct(aZ,cB+8,cz-44,cC-16-12-62-46,36)
ct(a0,cB+cC-8-46-6-62,cz-44,62,36)
ct(R,cB+cC-8-46,cz-44,46,36)
end
function cx.view(cy,cz,cA,cB,cC)
local cD=U.body
local cE=cu(cD,"Stage",8,8,cA-16,cz-16)
local cF=cz-16
U.image.Position=UDim2.fromOffset(2,2)
U.image.Size=UDim2.new(1,-4,0,cF-118)
for cG,cH in{{"Display",112,16},{"Username",95,13},{"Count",76,14},{"Total",60,24}}do
local cI=cu(cE,cH[1],8,cF-cH[2],cA-32,cH[3])
cI.TextXAlignment=Enum.TextXAlignment.Center
end
ct(U.starButton,8,cF-34,cA-32,26)
ct(U.list,cB+8,8,cC-16,cz-94)
ct(U.tip,cB+10,cz-82,cC-20,32)
ct(U.link,cB+8,cz-82,cC-16,32)
local cG=cC-16-12
local cH,cI=math.floor(cG*0.27),math.floor(cG*0.35)
ct(U.wearButton,cB+8,cz-42,cH,34)
ct(U.saveButton,cB+14+cH,cz-42,cI,34)
ct(U.menuButton,cB+20+cH+cI,cz-42,cG-cH-cI,34)
end
function cx.outfits(cy,cz,cA,cB,cC)
local cD=W.body
ct(W.list,8,8,cA-16,cz-16)
cu(cD,"SaveCurrent",cB+8,8,cC-16,34)
ct(W.auto,cB+10,52,cC-20,18)
ct(W.mode,cB+8,74,cC-16,32)
ct(W.note,cB+10,116,cC-20,cz-124)
end
function cx.settings(cy,cz,cA,cB,cC)
local cD=X.body
cu(cD,"HotkeysTitle",12,8,cA-24,18)
for cE,cF in{"head","hide","copy","emotes","tools"}do
cu(cD,"KeyRow_"..cF,8,32+(cE-1)*38,cA-16,32)
end
cu(cD,"HideNow",cB+8,8,cC-16,32)
ct(X.note,cB+10,48,cC-20,cz-56)
end
local cy={main=0.5,avatar=0.56,view=0.4,outfits=0.6,settings=0.55}
local function cz(cA,cB,cC)
local cD=math.floor((cB-8)*cy[cA])
local cE,cF=cD+8,cB-cD-8
ct(o.cards[cA][1],0,0,cD,cC)
ct(o.cards[cA][2],cE,0,cF,cC)
cx[cA](cB,cC,cD,cE,cF)
end
local function cA(cB,cC)
local cD=V.body
ct(o.cards.catalog[1],0,0,cB,cC)
local cE=V.currentMode()
ct(o.back,8,6,80,28)
ct(o.forward,94,6,80,28)
cu(cD,"CatalogSearch",180,6,cB-188,28)
local cF=(cB-16-8)/3
for cG,cH in{"catalog","inventory","limiteds"}do
ct(V.sections[cH],8+(cG-1)*(cF+4),40,cF,28)
end
local cG=108
local cH=cD:FindFirstChild("Filters")
cH.Visible=cE~="inventory"
ct(cH,8,74,90,28)
o.hint.Visible=false
local cI=cE=="inventory"
V.invBox.Visible,V.invMe.Visible,V.invLoad.Visible=cI,cI,cI
ct(V.invBox,8,74,cB-16-132,28)
ct(V.invMe,cB-8-124,74,58,28)
ct(V.invLoad,cB-8-62,74,62,28)
if cI then
ct(V.categoryBar,8,108,cB-16,28)
cG=142
else
ct(V.categoryBar,104,74,cB-112,28)
end
ct(V.grid,8,cG,cB-16,cC-cG-22)
ct(V.status,12,cC-18,cB-24,14)
ct(V.overlay,8,40,cB-16,cC-62)
o.overlayWidth,o.overlayHeight=cB-16,cC-62
o.arrange()
end
function o.arrange()
local cB=V.overlay
local cC,cD=o.overlayWidth,o.overlayHeight
if not cB or not cC then
return
end
local function cE(cF,cG,cH,cI,cJ)
return cu(cB,cF,cG,cH,cI,cJ)
end
if cB:FindFirstChild("DetailName")then
local cF=math.floor(cC*0.58)
local cG=math.floor(math.clamp(math.min(cD-94,cF*0.5),110,240))
local cH=cG+16
cE("DetailImage",8,8,cG,cG)
cE("Preview",8,8,cG,cG)
cE("DetailName",cH,8,cF-cH-8,34)
local cI=if cE("CreatorIcon",cH,48,24,24)then 30 else 0
local cJ=cE("ByCreator",cH+cI,46,cF-cH-8-cI,28)
if cJ then
cJ.TextTruncate=Enum.TextTruncate.AtEnd
end
cE("DetailPrice",cH,80,cF-cH-8,16)
cE("DetailType",cH,98,cF-cH-8,16)
local cK=cG+16
local cL=(cF-16-8)/3
cE("DetailTry",8,cK,cL,28)
local cM=cE("DetailBuy",12+cL,cK,cL,28)
local cN=cE("DetailLike",16+cL*2,cK,cL,28)
for cO,cP in{cM,cN}do
local cQ=cP:FindFirstChildOfClass("Frame")
local cR=cP:FindFirstChildOfClass("TextLabel")
cQ.Position=UDim2.fromOffset(7,8)
cR.Position=UDim2.fromOffset(22,0)
cR.Size=UDim2.new(1,-23,1,0)
cR.TextSize=10
cR.TextTruncate=Enum.TextTruncate.AtEnd
end
local cO=math.max(30,cD-cK-42)
local cP=cB:FindFirstChild("DetailAbout")
local cQ=cO-34
local cR=cP~=nil and cQ>=20
if cP then
cP.Visible=cR
cP.TextSize=10
cE("DetailAbout",8,cK+34,cF-16,math.max(cQ,12))
end
local cS=cK+34+(if cR then cQ+2 else 0)
cE("CatalogTip",8,cS,cF-16,if cR then 30 else cO)
cE("CatalogLink",8,cS,cF-16,30)
local cT=cF+4
local cU=cC-cT-8
cE("DetailClose",cC-34,8,26,26)
cE("DetailBundles",cT,40,cU,28)
cE("BundleList",cT,74,cU,cD-82)
cE("PartsTitle",cT+2,10,cU-34,22)
cE("PartList",cT,40,cU,cD-48)
elseif cB:FindFirstChild("WearingList")then
cE("WearingTitle",10,8,cC-50,22)
cE("WearingClose",cC-34,6,26,26)
cE("WearingList",8,38,cC-16,cD-46)
elseif cB:FindFirstChild("FilterSort")then
local cF=math.floor((cC-24)/2)
local cG=16+cF
for cH,cI in{"FilterSort","FilterTime","FilterSales","FilterOffsale"}do
cE(cI,8,8+(cH-1)*32,cF,28)
end
cE("PriceMin",8,136,(cF-6)/2,28)
cE("PriceMax",8+(cF+6)/2,136,(cF-6)/2,28)
cE("FilterCreator",cG,8,cF,28)
cE("CreatorBox",cG,40,cF-70,28)
cE("CreatorFind",cG+cF-64,40,64,28)
cE("CreatorList",cG,72,cF,cD-116)
cE("FiltersReset",8,cD-36,cF,28)
cE("FiltersApply",cG,cD-36,cF,28)
end
end
local function cB(cC,cD,cE,cF,cG)
local cH=cF
local cI=math.clamp(math.min(cG.X/cq,cG.Y/cs[cH]),0.4,1)
local cJ=math.floor(cG.X/cI)
local cK=math.max(cs[cH],math.floor(cG.Y/cI))
cD.Scale=cI
cC.Size=UDim2.fromOffset(cJ,cK)
cE.Size=UDim2.new(1,0,0,math.floor(cK*cI))
return cJ,cK-r
end
function o.fit()
local cC=n.area()
if not o.cards or cC.X<50 or cC.Y<50 then
return
end
local cD=o.rootTab
local cE=if bk=="catalog"then o.last[cD]else bk
aC.Parent=n.holders[cD]
local cF,cG=cB(aC,aB,n.holders[cD],cE,cC)
for cH,cI in
{
main=aD,
avatar=aV,
view=U.body,
outfits=W.body,
settings=X.body,
}
do
cI.Size=UDim2.new(1,0,0,cG)
cz(cH,cF,cG)
end
cF,cG=cB(o.catalogRoot,o.catalogScale,n.holders.catalog,"catalog",cC)
V.body.Size=UDim2.new(1,0,0,cG)
cA(cF,cG)
end
function o.drawNav()
local cC=#Z.ahead>0
if bk=="catalog"then
if not o.back then
return
end
local cD=#Z.past>0 or V.covered()
for cE,cF in{{o.back,cD},{o.forward,cC}}do
local cG,cH=cF[1],cF[2]
cG.BackgroundColor3=if cH then m.lit else m.charcoal
local cI=if cH then m.ink else m.steel
cG:FindFirstChild("Text").TextColor3=cI
for cJ,cK in cG:GetDescendants()do
if cK:IsA("ImageLabel")then
cK.ImageColor3=cI
end
end
end
return
end
local cD=#Z.past>0 or(bk~="main"and bk~="avatar")
local cE,cF=aS,aT
cE.Visible=cD
cF.Visible=cD or cC
local cG=cF:FindFirstChild("arrow-right")
cG.ImageColor3=if cC then m.gray else m.steel
end
function o.paint(cC)
local cD,cE,cF=m.lit,m.deep,m.ink
q(cC)
local function cG(cH)
if cH==cD then
return m.lit
elseif cH==cE then
return m.deep
elseif cH==cF then
return m.ink
end
return nil
end
local function cH(cI,cJ)
local cK=cG(cI[cJ])
if cK then
cI[cJ]=cK
end
end
for cI,cJ in{aC,o.catalogRoot,V.emoteWindow(),V.toolsWindow(),V.bubbleWindow()}do
for cK,cL in cJ:GetDescendants()do
if cL:IsA("UIStroke")then
cH(cL,"Color")
elseif cL:IsA("GuiObject")then
cH(cL,"BackgroundColor3")
if cL:IsA("TextLabel")or cL:IsA("TextButton")or cL:IsA("TextBox")then
cH(cL,"TextColor3")
elseif cL:IsA("ImageLabel")then
cH(cL,"ImageColor3")
end
end
end
end
bI()
o.drawNav()
end
function o.retitle()
local cC=V.currentMode()
if o.cards then
o.fit()
end
end
function o.destroy()
aC:Destroy()
if o.catalogRoot then
o.catalogRoot:Destroy()
end
o.cards=nil
end
end
if n then
cp()
end
end
local function cp()
local cq=nil
local cr=nil
local cs,ct=nil,nil
local cu={}
local cv=false
local function cw()
if cv or ba then
return
end
cv=true
task.delay(k.ChangeDelay,function()
cv=false
if ba or bZ()then
return
end
local cx=t.Character
local cy=cx and cx:FindFirstChildOfClass("Humanoid")
if not cy or cy.Health<=0 then
return
end
if ap.r15 then
task.spawn(Y.auto,cx,cy)
end
if be then
b0()
elseif a8 then
bW(true)
end
end)
end
local function cx(cy)
x(cu)
local cz={}
local function cA(cB)
return cB~=nil and cB.Name=="Head"and cB.Parent==cy
end
local function cB(cC)
return cC:IsA("HumanoidDescription")
or cC:IsA("CharacterMesh")
or cA(cC)
or(cC:IsA("SpecialMesh")and cA(cC.Parent))
end
local function cC(cD)
if(cD:IsA("SpecialMesh")or cD:IsA("MeshPart"))and cB(cD)and not cz[cD]then
cz[cD]=true
local cE=if cD:IsA("SpecialMesh")
then{"MeshId","Scale","MeshType"}
else{"MeshId","Size"}
for cF,cG in cE do
w(cD:GetPropertyChangedSignal(cG),cw,cu)
end
end
end
w(cy.DescendantAdded,function(cD)
if cB(cD)then
cC(cD)
cw()
end
end,cu)
w(cy.DescendantRemoving,function(cD)
if cB(cD)then
cw()
end
end,cu)
for cD,cE in cy:GetDescendants()do
cC(cE)
end
end
function bX(cy)
if ba or cr==cy then
return
end
cr=cy
local cz=be~=nil or a9
bT()
if not cz and not a8 then
bS(l.ready)
return
end
local cA=cy:FindFirstChild("Head")
local cB=cy:FindFirstChild("Torso")
if cz and cA and cB then
if k.DeathHide~="off"then
b5()
end
if k.DeathHide=="body"then
bf=ad(cy,cB)
elseif k.DeathHide=="head"then
bf=ae(cy,cA,cB)
end
end
bS(l.respawn)
z(false)
end
function bY(cy)
local cz=cy:FindFirstChildOfClass("Humanoid")
if cs==cy and ct==cz then
return
end
cs,ct=cy,cz
cx(cy)
if bf then
bf()
bf=nil
end
cr=nil
bU()
if cq then
cq:Disconnect()
cq=nil
end
local cA=cy:WaitForChild("Humanoid",10)
if not cA or ba or t.Character~=cy then
return
end
ct=cA
local cB=workspace.CurrentCamera
if cB then
cB.CameraSubject=cA
end
cq=cA.Died:Connect(function()
bX(cy)
end)
if ap.r15 then
task.spawn(Y.auto,cy,cA)
end
if a9 or a8 then
bW(true)
end
b8()
b6()
end
function bZ()
local cy=t.Character
if ba or not cy then
return false
end
local cz=cy:FindFirstChildOfClass("Humanoid")
if cy==cs and not(cz and ct and cz~=ct)then
return false
end
bY(cy)
return true
end
local function cy()
if ba or bZ()then
return
end
local cz=t.Character
local cA=cz and cz:FindFirstChildOfClass("Humanoid")
if cA and cA.Health<=0 then
bX(cz)
return
end
b8()
b6()
if be then
b0()
elseif a8 then
bW(true)
end
end
local function cz()
return if bb then r else s[bk].height
end
local function cA(cB)
local cC=aA.AbsoluteSize
local cD=math.max(s[cB].height,s.avatar.height)
return math.clamp(math.min((cC.X-24)/s[cB].width,(cC.Y-24)/cD),0.5,1)
end
local function cB(cC)
local cD=aA.AbsoluteSize
local cE=aB.Scale
local cF=math.max(0,cD.X-s[bk].width*cE)
local cG=math.max(0,cD.Y-cz()*cE)
bj=Vector2.new(math.clamp(cC.X,0,cF),math.clamp(cC.Y,0,cG))
aC.Position=UDim2.fromOffset(bj.X,bj.Y)
end
local function cC()
if n then
o.fit()
X.fit()
return
end
local cD=aA.AbsoluteSize
if cD.X<=0 or cD.Y<=0 then
return
end
aB.Scale=cA(bk)
cB(
bj
or Vector2.new(
cD.X-s[bk].width*aB.Scale-24,
(cD.Y-s.avatar.height*aB.Scale)/2
)
)
X.fit()
end
local cD,cE,cF=nil,nil,nil
local function cG()
local cH={
main=aD,
avatar=aV,
view=U.body,
catalog=V.body,
outfits=W.body,
settings=X.body,
}
for cI,cJ in cH do
cJ.Visible=not bb and bk==cI
end
if n then
aR.Text=if o.rootTab=="copier"then l.copierTitle else l.title
o.subtitle.Text=if bk=="main"or bk=="catalog"then""else s[bk].title
else
aR.Text=s[bk].title
aC.Size=UDim2.fromOffset(s[bk].width,cz())
end
Z.draw()
bM()
end
local function cH(cI)
local cJ=aA.AbsoluteSize
if bj and cJ.X>0 then
local cK=s[bk].width*aB.Scale
if bj.X+cK/2>cJ.X/2 then
local cL=s[cI].width*cA(cI)
bj=Vector2.new(bj.X+cK-cL,bj.Y)
end
end
if n then
o.use(o.tabOf(cI))
if cI~="catalog"then
o.last[o.tab]=cI
o.rootTab=o.tab
end
end
bk=cI
X.cancel()
cG()
cC()
if n then
local cK=n.active()
if cK and cK~=o.tab then
n.select(o.tab)
end
end
if bk=="avatar"then
b2()
elseif bk=="catalog"then
V.show()
elseif bk=="outfits"then
W.refresh()
elseif bk=="settings"then
X.refresh()
end
end
function Z.draw()
if n then
o.drawNav()
return
end
local cI=#Z.ahead>0
local cJ=bk~="main"
aS.Visible=cJ
aT.Visible=cJ or cI
aT:FindFirstChild("arrow-right").ImageColor3=if cI then m.gray else m.steel
local cK=if cJ then 4 elseif cI then 3 else 2
aQ.Size=UDim2.new(1,-(cK*28+10),0,r)
end
local function cI()
local cJ=nil
if bk=="catalog"then
cJ=V.snapshot()
elseif bk=="view"then
cJ=U.snapshot()
end
return{page=bk,state=cJ}
end
function Z.mark(cJ)
if not cJ or cJ~=Z.tag then
table.insert(Z.past,cI())
if#Z.past>k.HistoryLimit then
table.remove(Z.past,1)
end
end
Z.tag=cJ
table.clear(Z.ahead)
Z.draw()
end
function Z.visit(cJ)
if n then
if cJ=="catalog"then
V.setMode("catalog")
end
o.use(o.tabOf(cJ))
end
Z.mark()
if cJ=="catalog"then
V.close()
end
cH(cJ)
end
function Z.look(cJ)
Z.visit("catalog")
V.open(cJ)
end
do
local cJ,cK=nil,0
local function cL()
if cJ and cJ.Parent then
return cJ
end
cJ=y("Frame",{
Name="Toasts",
AnchorPoint=Vector2.new(0.5,0),
Position=UDim2.new(0.5,0,0,16),
Size=UDim2.fromOffset(300,0),
AutomaticSize=Enum.AutomaticSize.Y,
BackgroundTransparency=1,
Parent=aA,
},{
y("UIListLayout",{
Padding=UDim.new(0,6),
SortOrder=Enum.SortOrder.LayoutOrder,
HorizontalAlignment=Enum.HorizontalAlignment.Center,
}),
})
return cJ
end
function V.toast(cM,cN,cO)
if ba then
return
end
local cP=cL()
local cQ={}
for cR,cS in cP:GetChildren()do
if cS:IsA("CanvasGroup")then
table.insert(cQ,cS)
end
end
while#cQ>=4 do
table.remove(cQ,1):Destroy()
end
cK+=1
local cR=y("CanvasGroup",{
Name="Toast",
Size=UDim2.fromOffset(300,50),
BackgroundColor3=m.charcoal,
GroupTransparency=0,
LayoutOrder=cK,
Parent=cP,
},{
ag(10),
y("UIStroke",{
Color=m.mint,
Thickness=1,
Transparency=0.45,
ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
}),
})
local cS=y("Frame",{
Position=UDim2.fromOffset(10,11),
Size=UDim2.fromOffset(28,28),
BackgroundColor3=m.mint,
Parent=cR,
},{ag(14)})
local cT=y("Frame",{
Position=UDim2.fromOffset(7,7),
Size=UDim2.fromOffset(14,14),
BackgroundTransparency=1,
Parent=cS,
})
F(cT,"check",14,m.mintInk)
aj({
Name="ToastTitle",
Position=UDim2.fromOffset(48,7),
Size=UDim2.new(1,-58,0,16),
Font=Enum.Font.GothamBold,
TextSize=12,
Text=cM,
Parent=cR,
})
aj({
Name="ToastText",
Position=UDim2.fromOffset(48,26),
Size=UDim2.new(1,-58,0,16),
TextSize=11,
TextColor3=m.silver,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=cN,
Parent=cR,
})
task.delay(cO or 4.5,function()
for cU=1,10 do
if ba or not cR.Parent then
return
end
cR.GroupTransparency=cU/10
task.wait(0.03)
end
cR:Destroy()
end)
end
end
do
local cJ,cK=256,66
local cL:any={
text="",sort=1,filter=1,results={},finished=true,loading=false,shown=false,
owned={},token=0,ownedToken=0,rows={},bag={},point=nil,loaded=false,
}
local cM={l.filterAll,l.filterPinned,l.filterOwned,l.filterFree,l.filterRecent}
local cN,cO,cP,cQ,cR,cS,cT,cU
local cV={}
local cW,cX,cY
local cZ
local c_="emotes"
local function c0(c1,c2,c3,c4,c5,c6)
local c7=c5
local c8=y("Frame",{
Name=c2,
Position=UDim2.fromOffset(8,c4),
Size=UDim2.new(1,-16,0,26),
BackgroundColor3=m.charcoal,
Parent=c1,
},{ag(8),af()})
aj({
Position=UDim2.fromOffset(10,0),
Size=UDim2.new(1,-72,1,0),
TextSize=11,
Text=c3,
Parent=c8,
})
local c9=B({
Name=c2.."Switch",
Position=UDim2.new(1,-54,0,3),
Size=UDim2.fromOffset(48,20),
TextSize=10,
Parent=c8,
},{ag(10)})
local function da()
c9.Text=if c7 then l.on else l.off
c9.BackgroundColor3=if c7 then m.mint else m.graphite
c9.TextColor3=if c7 then m.mintInk else m.gray
end
da()
w(c9.Activated,function()
c7=not c7
da()
c6(c7)
end,v)
return{
set=function(db)
c7=db
da()
end,
row=c8,
}
end
local function c1()
for c2,c3 in ck.categories do
if c3.assets and c3.assets[1]==ck.EMOTE then
return c2
end
end
return 1
end
local function c2(c3)
cL.note=c3
if cR and cR.Parent then
cR.Text=c3 or""
end
end
local function c3()
local c4=string.lower(cL.text)
local c5,c6,c7={},{},{}
local function c8(c9)
if c4~=""and not string.find(string.lower(c9.name),c4,1,true)then
return false
end
if cL.filter==3 then
return cL.owned[c9.kind..c9.id]==true
elseif cL.filter==4 then
return c9.sale=="free"
end
return true
end
if cL.filter==5 then
for c9,da in ap.recent do
if da.kind=="asset"and da.type==ck.EMOTE and c8(da)then
table.insert(c6,da)
end
end
return c5,c6
end
for c9,da in ap.liked do
if da.kind=="asset"and da.type==ck.EMOTE then
c7[da.kind..da.id]=true
if c8(da)then
table.insert(c5,da)
end
end
end
if cL.filter~=2 then
for c9,da in cL.results do
if not c7[da.kind..da.id]and c8(da)then
table.insert(c6,da)
end
end
end
return c5,c6
end
local function c4()
if bc then
X.setHidden(false)
end
end
local c5
local function c6(c7)
cL.ownedToken+=1
local c8=cL.ownedToken
local c9={}
for da,db in c7 do
if cL.owned[db.kind..db.id]==nil then
table.insert(c9,db)
end
end
if#c9==0 then
return
end
task.spawn(function()
local da,db=0,false
for dc,dd in c9 do
if ba or cL.ownedToken~=c8 then
return
end
local de=V.owns(dd)
if de==nil then
da+=1
if da>=3 then
break
end
else
da=0
local df=dd.kind..dd.id
cL.owned[df]=de
local dg=cL.rows[df]
if dg and dg.sub.Parent then
dg.sub.Text=if de then l.owned else ck.price(dd)
dg.sub.TextColor3=if de then m.mint else m.gray
dg.buy.Visible=not de
end
db=true
end
task.wait(0.12)
end
if db and cL.filter==3 and cL.ownedToken==c8 and not ba then
c5()
end
end)
end
function c5()
if not cN or not cN.Parent then
return
end
x(cL.bag)
table.clear(cL.rows)
cO:ClearAllChildren()
local c7,c8=c3()
local c9=0
local function da(db)
aj({
Name="Heading",
Position=UDim2.fromOffset(6,c9),
Size=UDim2.new(1,-12,0,16),
Font=Enum.Font.GothamBold,
TextSize=10,
TextColor3=m.silver,
Text=db,
Parent=cO,
})
c9+=18
end
local function db(dc)
local dd=dc.kind..dc.id
local de=y("Frame",{
Name="Emote_"..dc.id,
Position=UDim2.fromOffset(2,c9),
Size=UDim2.new(1,-10,0,cK-4),
BackgroundColor3=m.charcoal,
Parent=cO,
},{ag(8),af()})
y("ImageLabel",{
Name="Thumb",
Position=UDim2.fromOffset(5,4),
Size=UDim2.fromOffset(38,38),
BackgroundColor3=m.graphite,
Image=ck.thumbnail(dc),
Parent=de,
},{ag(6)})
aj({
Name="Name",
Position=UDim2.fromOffset(50,5),
Size=UDim2.new(1,-58,0,16),
Font=Enum.Font.GothamBold,
TextSize=11,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=dc.name,
Parent=de,
})
local df=cL.owned[dd]==true
local dg=aj({
Name="Price",
Position=UDim2.fromOffset(50,21),
Size=UDim2.new(1,-58,0,14),
TextSize=10,
TextColor3=if df then m.mint else m.gray,
Text=if df then l.owned else ck.price(dc),
Parent=de,
})
local function dh(di,dj,dk,dl,dm)
local dn=B({
Name=di.."_"..dc.id,
Position=UDim2.new(1,-(4+dj*27),0,35),
Size=UDim2.fromOffset(24,24),
BackgroundColor3=if dl then m.lit else m.graphite,
Text="",
Parent=de,
},{ag(6)})
local dp=y("Frame",{
Position=UDim2.fromOffset(6,6),
Size=UDim2.fromOffset(12,12),
BackgroundTransparency=1,
Parent=dn,
})
F(dp,dk,12,if dl then m.ink else m.white)
w(dn.Activated,dm,cL.bag)
return dn
end
local di=V.playing(dc)
local dj=V.isLiked(dc)
dh("View",1,"eye",false,function()
c4()
Z.look(dc)
end)
local dk=dh("Buy",2,"shopping-cart",false,function()
c4()
Z.visit("catalog")
V.open(dc,true)
end)
dk.Visible=not df
dh("Pin",3,"star",dj,function()
local dl=table.clone(dc)
dl.type=dl.type or ck.EMOTE
c2(V.toggleLike(dl))
c5()
end)
dh("Copy",5,"copy",false,function()
local dl=string.format("%.0f",dc.id)
local dm=setclipboard or toclipboard
if dm and pcall(dm,dl)then
c2(string.format(l.idCopied,dl))
else
c2(l.noClipboard)
end
end)
dh("Play",4,if di then"square"else"play",di,function()
c2(V.emote(dc))
c5()
end)
cL.rows[dd]={sub=dg,buy=dk}
c9+=cK
end
if#c7>0 then
da(l.pinnedHead)
for dc,dd in c7 do
db(dd)
end
end
if#c8>0 then
if#c7>0 then
da(l.emotesHead)
end
for dc,dd in c8 do
db(dd)
end
end
if cL.loading then
aj({
Name="Loading",
Position=UDim2.fromOffset(6,c9+4),
Size=UDim2.new(1,-12,0,18),
TextColor3=m.gray,
Text=l.emotesLoading,
Parent=cO,
})
c9+=24
elseif#c7+#c8==0 then
aj({
Name="Empty",
Position=UDim2.fromOffset(6,c9+4),
Size=UDim2.new(1,-12,0,32),
TextColor3=m.gray,
TextWrapped=true,
Text=cL.failure or(if cL.filter==5 then l.recentEmpty else l.emotesEmpty),
Parent=cO,
})
c9+=36
elseif not cL.finished and cL.filter~=2 and cL.filter~=5 then
local dc=B({
Name="More",
Position=UDim2.fromOffset(2,c9+2),
Size=UDim2.new(1,-10,0,28),
Text=l.more,
Parent=cO,
},{ag(8)})
w(dc.Activated,function()
cL.load(true)
end,cL.bag)
c9+=34
end
cO.CanvasSize=UDim2.fromOffset(0,c9+4)
for dc,dd in cV do
dd.BackgroundColor3=if dc==cL.filter then m.lit else m.charcoal
dd.TextColor3=if dc==cL.filter then m.ink else m.silver
end
cQ.Text=ck.sorts[cL.sort][1]
local dc={}
for dd,de in c7 do
table.insert(dc,de)
end
for dd,de in c8 do
table.insert(dc,de)
end
if not cL.note then
cR.Text=string.format(l.emotesCount,#c7+#c8,cM[cL.filter])
end
c6(dc)
end
function cL.load(c7)
if ba then
return
end
if c7 then
if cL.loading or cL.finished or not cL.pages then
return
end
else
cL.token+=1
cL.results,cL.finished,cL.pages,cL.failure={},true,nil,nil
end
local c8=cL.token
cL.loading=true
cL.loaded=true
c5()
task.spawn(function()
local c9,da=pcall(function()
if c7 then
cL.pages:AdvanceToNextPageAsync()
return{pages=cL.pages,list=ck.readPage(cL.pages)}
end
local c9=ck.defaults()
c9.category,c9.sort,c9.text=c1(),cL.sort,cL.text
local da=ck.search(c9)
return{pages=da,list=ck.readPage(da)}
end)
if ba or c8~=cL.token then
return
end
cL.loading=false
if c9 then
cL.pages,cL.finished=da.pages,da.pages.IsFinished
local db={}
for dc,dd in cL.results do
db[dd.kind..dd.id]=true
end
for dc,dd in da.list do
if not db[dd.kind..dd.id]then
db[dd.kind..dd.id]=true
dd.type=dd.type or ck.EMOTE
table.insert(cL.results,dd)
end
end
else
cL.failure=string.format(l.catalogFailed,tostring(da))
end
c5()
end)
end
local function c7(c8)
if not cN then
return
end
local c9=aA.AbsoluteSize
local da=cN.AbsoluteSize
cN.AnchorPoint=Vector2.zero
cL.point=Vector2.new(
math.clamp(c8.X,0,math.max(0,c9.X-da.X)),
math.clamp(c8.Y,0,math.max(0,c9.Y-da.Y))
)
cN.Position=UDim2.fromOffset(cL.point.X,cL.point.Y)
if cZ then
cZ()
end
end
local function c8()
local c9=aA.AbsoluteSize
if c9.X<=0 or c9.Y<=0 then
return 1,440
end
local da=math.clamp(math.min(c9.Y/520,(c9.X-70)/cJ),0.6,1)
return da,math.clamp(c9.Y/da-24,330,440)
end
local function c9(da,db)
local dc={{"emotes","smile",l.emotesTab},{"tools","backpack",l.toolsTab}}
for dd,de in dc do
local df=de[1]==db
local dg=B({
Name="Tab_"..de[1],
Position=UDim2.fromOffset(8+(dd-1)*82,5),
Size=UDim2.fromOffset(78,24),
TextSize=11,
Text=de[3],
BackgroundColor3=if df then m.lit else m.graphite,
TextColor3=if df then m.ink else m.silver,
Parent=da,
},{ag(12)})
local dh=y("Frame",{
Position=UDim2.fromOffset(8,6),
Size=UDim2.fromOffset(12,12),
BackgroundTransparency=1,
Parent=dg,
})
F(dh,de[2],12,if df then m.ink else m.silver)
w(dg.Activated,function()
V.openDock(de[1])
end,v)
end
end
local function da()
if not cN then
return
end
local db,dc=c8()
local dd=cN:FindFirstChild("Scale")
if dd then
dd.Scale=db
end
cN.Size=UDim2.fromOffset(cJ,dc)
cO.Size=UDim2.new(1,-16,0,dc-196)
cT.row.Position=UDim2.fromOffset(8,dc-86)
cU.Position=UDim2.fromOffset(8,dc-56)
cR.Position=UDim2.fromOffset(12,dc-22)
if cL.point then
c7(cL.point)
elseif cZ then
cZ()
end
end
function V.buildEmotes()
cN=y("Frame",{
Name="EmoteWindow",
AnchorPoint=Vector2.new(1,0.5),
Position=UDim2.new(1,-62,0.5,0),
Size=UDim2.fromOffset(cJ,440),
BackgroundColor3=m.white,
ClipsDescendants=true,
Active=true,
Visible=cL.shown,
Parent=aA,
},{
ag(10),
y("UIScale",{Name="Scale"}),
ah(m.charcoal,m.black,90),
y("UIStroke",{
Color=m.white,
Thickness=1,
ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
},{ah(m.gray,m.graphite,90)}),
})
cS=y("Frame",{
Name="Header",
Size=UDim2.new(1,-40,0,34),
BackgroundTransparency=1,
Active=true,
Parent=cN,
})
c9(cN,"emotes")
local db=B({
Name="EmoteClose",
Position=UDim2.new(1,-32,0,5),
Size=UDim2.fromOffset(24,24),
BackgroundTransparency=1,
Text="",
Parent=cN,
},{ag(6)})
F(db,"x",14,m.gray)
cP=C({
Name="EmoteSearch",
Position=UDim2.fromOffset(8,40),
Size=UDim2.new(1,-92,0,28),
BackgroundColor3=m.black,
PlaceholderText=l.emoteSearch,
Text=cL.text,
TextXAlignment=Enum.TextXAlignment.Left,
Parent=cN,
},{ag(8),af()})
cQ=B({
Name="EmoteSort",
Position=UDim2.new(1,-78,0,40),
Size=UDim2.fromOffset(70,28),
TextSize=10,
Text="",
Parent=cN,
},{ag(8)})
table.clear(cV)
local dc=math.floor((cJ-32)/#cM)
for dd,de in cM do
local df=B({
Name="EmoteFilter"..dd,
Position=UDim2.fromOffset(8+(dd-1)*(dc+4),74),
Size=UDim2.fromOffset(dc,26),
TextSize=9,
Text=de,
Parent=cN,
},{ag(13)})
cV[dd]=df
w(df.Activated,function()
cL.filter=dd
cL.note=nil
c5()
end,v)
end
cO=y("ScrollingFrame",{
Name="EmoteList",
Position=UDim2.fromOffset(8,106),
Size=UDim2.new(1,-16,0,300),
BackgroundColor3=m.black,
BackgroundTransparency=0.35,
BorderSizePixel=0,
ScrollBarThickness=3,
CanvasSize=UDim2.fromOffset(0,0),
Parent=cN,
},{ag(8)})
cR=aj({
Name="EmoteStatus",
Position=UDim2.fromOffset(12,418),
Size=UDim2.new(1,-24,0,14),
TextSize=10,
TextColor3=m.gray,
Text="",
Parent=cN,
})
cT=c0(cN,"EmoteKeep",l.keepMoving,300,ap.keepMoving,function(dd)
V.setKeep(dd)
end)
cU=B({
Name="EmoteSpeed",
Position=UDim2.fromOffset(8,330),
Size=UDim2.new(1,-16,0,26),
TextSize=11,
Text=string.format(l.speedLabel,ap.emoteSpeed),
Parent=cN,
},{ag(8)})
w(cU.Activated,function()
local dd={0.5,0.75,1,1.25,1.5,2}
local de=dd[1]
for df,dg in dd do
if dg>ap.emoteSpeed+0.001 then
de=dg
break
end
end
V.setSpeed(de)
cU.Text=string.format(l.speedLabel,de)
end,v)
w(db.Activated,function()
V.toggleEmotes(false)
end,v)
w(cQ.Activated,function()
cL.sort=cL.sort%#ck.sorts+1
cL.note=nil
cL.load()
end,v)
local dd=0
w(cP:GetPropertyChangedSignal("Text"),function()
local de=string.match(cP.Text,"^%s*(.-)%s*$")
if de==cL.text then
return
end
cL.text=de
cL.note=nil
dd+=1
local df=dd
c5()
task.delay(k.CatalogDelay,function()
if not ba and df==dd then
cL.load()
end
end)
end,v)
w(cS.InputBegan,function(de)
if de.UserInputType==Enum.UserInputType.MouseButton1 or de.UserInputType==Enum.UserInputType.Touch then
cW,cX,cY=de,de.Position,cN.AbsolutePosition
end
end,v)
w(aA:GetPropertyChangedSignal("AbsoluteSize"),da,v)
da()
c5()
if cL.shown and not cL.loaded then
cL.load()
end
end
w(f.InputChanged,function(db)
if not cW or not cN then
return
end
local dc=cW.UserInputType==Enum.UserInputType.MouseButton1
and db.UserInputType==Enum.UserInputType.MouseMovement
if dc or db==cW then
local dd=db.Position-cX
c7(cY+Vector2.new(dd.X,dd.Y))
end
end)
w(f.InputEnded,function(db)
if db==cW or(cW and db.UserInputType==Enum.UserInputType.MouseButton1)then
cW=nil
end
end)
function V.toggleEmotes(db)
if not cN or not cN.Parent then
return
end
if if db==nil then not cL.shown else db then
V.openDock("emotes")
elseif cL.shown then
cL.shown=false
cN.Visible=false
V.drawBubble()
end
end
function V.emoteWindow()
return cN
end
function V.emoteChanged(db)
c2(db)
c5()
end
local db=30
local function dc(dd)
local de=string.lower((string.gsub(tostring(dd),"[%s_]","")))
de=string.gsub(de,",",".")
local df,dg=string.match(de,"^(%d*%.?%d*)(%a*)$")
if not df or df==""or df=="."then
return nil
end
local dh=tonumber(df)
if not dh then
return nil
end
if dg=="ms"or string.find(dg,"^msec")or string.find(dg,"^mil")then
dh/=1000
elseif dg~=""and dg~="s"and not string.find(dg,"^sec")then
return nil
end
if dh>3600 then
return nil
end
if dh<0.0001 then
dh=0
end
return dh
end
local function dd(de)
if de<=0 then
return"0"
end
local df=string.format("%.4f",de)
df=string.gsub(df,"0+$","")
df=string.gsub(df,"%.$","")
return df
end
local de={"Activate"}
if type(mouse1click)=="function"then
table.insert(de,"Click")
end
local df:any={shown=false,multi=false,auto=false,delay=0.2,method=1,sig="",token=0,bag={},point=nil}
local dg,dh,di,dj,dk,dl,dm,dn
local dp,dq,dr
local ds={bag={},added={},ignore={}}
local function dt(du)
ds.ignore[du]=true
task.delay(0.4,function()
ds.ignore[du]=nil
end)
end
local function du(dv)
if di and di.Parent then
di.Text=dv or""
end
end
local function dv()
local dw=t.Character
local dx=dw and dw:FindFirstChildOfClass("Humanoid")
return dw,dx,t:FindFirstChildOfClass("Backpack")
end
local function dw()
local dx,dy,dz=dv()
local dA,dB={},{}
if dx then
for dC,dD in dx:GetChildren()do
if dD:IsA("Tool")then
table.insert(dA,dD)
end
end
end
if dz then
for dC,dD in dz:GetChildren()do
if dD:IsA("Tool")then
table.insert(dB,dD)
end
end
end
return dA,dB
end
local function dx(dy)
local dz,dA=dv()
if not dz or not dA or dA.Health<=0 then
return l.toolsNoChar
end
dt(dy)
local dB=pcall(function()
if df.multi then
dy.Parent=dz
else
dA:EquipTool(dy)
end
end)
return if dB then nil else l.toolFailed
end
local function dy(dz)
local dA,dB,dC=dv()
if not dC then
return l.toolsNoChar
end
dt(dz)
local dD=pcall(function()
dz.Parent=dC
end)
return if dD then nil else l.toolFailed
end
local function dz()
x(ds.bag)
table.clear(ds.added)
local dB=t.Character
if not dB then
return
end
w(dB.DescendantAdded,function(dC)
if dC:IsA("Tool")and dC.Parent==dB and not ds.ignore[dC]then
local dD=os.clock()
for dE,dF in ds.added do
if dD-dF>2 or dE.Parent~=dB then
ds.added[dE]=nil
end
end
ds.added[dC]=dD
end
end,ds.bag)
w(dB.DescendantRemoving,function(dC)
if not df.multi or not dC:IsA("Tool")or dC.Parent~=dB or ds.ignore[dC]then
return
end
local dD=os.clock()
task.delay(0.12,function()
if ba or not df.multi or t.Character~=dB or ds.ignore[dC]then
return
end
local dE,dF,dG=dv()
if not dG or dC.Parent~=dG then
return
end
for dH,dI in ds.added do
if dH~=dC and dH.Parent==dB and math.abs(dI-dD)<=0.25 then
dt(dC)
pcall(function()
dC.Parent=dB
end)
return
end
end
end)
end,ds.bag)
end
local dB
function dB(dC)
if not dg or not dg.Parent then
return
end
local dD,dF=dw()
local dG={tostring(df.multi)}
for dH,dI in dD do
table.insert(dG,"h"..dI.Name)
end
for dH,dI in dF do
table.insert(dG,"s"..dI.Name)
end
local dH=table.concat(dG,"|")
if dH==df.sig and not dC then
return
end
df.sig=dH
x(df.bag)
dh:ClearAllChildren()
local dI=0
local function dJ(dK,dL)
local dM=B({
Name="Tool_"..(dI//db+1),
Position=UDim2.fromOffset(2,dI),
Size=UDim2.new(1,-10,0,db-4),
BackgroundColor3=if dL then m.graphite else m.charcoal,
Text="",
Parent=dh,
},{ag(8),af()})
if dL then
local dN=y("Frame",{
Position=UDim2.fromOffset(8,6),
Size=UDim2.fromOffset(14,14),
BackgroundTransparency=1,
Parent=dM,
})
F(dN,"check",14,m.mint)
end
aj({
Name="ToolName",
Position=UDim2.fromOffset(28,0),
Size=UDim2.new(1,-110,1,0),
Font=Enum.Font.GothamBold,
TextSize=11,
TextTruncate=Enum.TextTruncate.AtEnd,
Text=if dK.Name==""then"Tool"else dK.Name,
Parent=dM,
})
aj({
Name="ToolState",
AnchorPoint=Vector2.new(1,0),
Position=UDim2.new(1,-8,0,0),
Size=UDim2.fromOffset(74,db-4),
TextSize=10,
TextXAlignment=Enum.TextXAlignment.Right,
TextColor3=if dL then m.mint else m.gray,
Text=if dL then l.toolEquipped else l.toolBackpack,
Parent=dM,
})
w(dM.Activated,function()
local dN=if dL then dy(dK)else dx(dK)
du(dN)
dB(true)
end,df.bag)
dI+=db
end
for dK,dL in dD do
dJ(dL,true)
end
for dK,dL in dF do
dJ(dL,false)
end
if dI==0 then
aj({
Name="ToolsEmpty",
Position=UDim2.fromOffset(6,6),
Size=UDim2.new(1,-12,0,30),
TextColor3=m.gray,
TextWrapped=true,
Text=l.toolsEmpty,
Parent=dh,
})
dI=40
end
dh.CanvasSize=UDim2.fromOffset(0,dI+4)
end
local function dC(dD)
df.multi=dD
dj.set(dD)
dn.Visible=dD
if not dD then
local dF=dw()
for dG=2,#dF do
dy(dF[dG])
end
if#dF>1 then
du(string.format(l.multiOffKept,dF[1].Name))
end
end
dB(true)
end
local function dD()
df.token+=1
local dF=df.token
task.spawn(function()
local dG=1
while df.auto and df.token==dF and not ba do
local dH=dw()
local dI=0
for dJ=1,dG do
dI=0
if de[df.method]=="Click"then
if#dH>0 and pcall(mouse1click)then
dI=#dH
end
else
for dK,dL in dH do
local dM=true
pcall(function()
dM=dL.Enabled
end)
if dM and pcall(function()
dL:Activate()
end)then
dI+=1
end
end
end
end
local dJ=df.delay
du(if#dH==0 then l.autoNoTool else string.format(l.autoRunning,dI,if dJ<=0 then l.delayNone else dd(dJ)))
local dK
if dJ<=0 then
task.wait()
dK=0
else
dK=task.wait(dJ)or dJ
end
dG=1
if dJ<=0 then
dG=16
elseif type(dK)=="number"and dK>dJ then
dG=math.clamp(math.floor(dK/dJ),1,16)
end
end
end)
end
local function dF(dG)
df.auto=dG
dk.set(dG)
if dG then
dD()
else
df.token+=1
du(nil)
end
end
local function dG()
if not dg then
return
end
local dH,dI=c8()
local dJ=dg:FindFirstChild("Scale")
if dJ then
dJ.Scale=dH
end
dg.Size=UDim2.fromOffset(cJ,dI)
dh.Size=UDim2.new(1,-16,0,dI-196)
di.Position=UDim2.fromOffset(12,dI-22)
if cZ then
cZ()
end
end
cZ=function()
if cN and dg then
dg.AnchorPoint=cN.AnchorPoint
dg.Position=cN.Position
end
end
function V.buildTools()
dg=y("Frame",{
Name="ToolsWindow",
AnchorPoint=Vector2.new(1,0.5),
Position=UDim2.new(1,-62,0.5,0),
Size=UDim2.fromOffset(cJ,440),
BackgroundColor3=m.white,
ClipsDescendants=true,
Active=true,
Visible=df.shown,
Parent=aA,
},{
ag(10),
y("UIScale",{Name="Scale"}),
ah(m.charcoal,m.black,90),
y("UIStroke",{
Color=m.white,
Thickness=1,
ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
},{ah(m.gray,m.graphite,90)}),
})
local dH=y("Frame",{
Name="Header",
Size=UDim2.new(1,-40,0,34),
BackgroundTransparency=1,
Active=true,
Parent=dg,
})
c9(dg,"tools")
local dI=B({
Name="ToolsClose",
Position=UDim2.new(1,-32,0,5),
Size=UDim2.fromOffset(24,24),
BackgroundTransparency=1,
Text="",
Parent=dg,
},{ag(6)})
F(dI,"x",14,m.gray)
dj=c0(dg,"ToolsMulti",l.multiEquip,40,df.multi,dC)
dk=c0(dg,"ToolsAuto",l.autoUse,72,df.auto,dF)
dl=C({
Name="ToolsDelay",
Position=UDim2.fromOffset(8,104),
Size=UDim2.new(0.5,-12,0,26),
TextSize=10,
PlaceholderText=l.delayPlaceholder,
Text=dd(df.delay),
Parent=dg,
},{ag(8),af()})
dm=B({
Name="ToolsMethod",
Position=UDim2.new(0.5,4,0,104),
Size=UDim2.new(0.5,-12,0,26),
TextSize=10,
Text=de[df.method],
Parent=dg,
},{ag(8)})
dn=B({
Name="ToolsEquipAll",
Position=UDim2.fromOffset(8,136),
Size=UDim2.new(0.5,-12,0,26),
TextSize=10,
Text=l.equipAll,
Visible=df.multi,
Parent=dg,
},{ag(8)})
local dJ=B({
Name="ToolsUnequipAll",
Position=UDim2.new(0.5,4,0,136),
Size=UDim2.new(0.5,-12,0,26),
TextSize=10,
Text=l.unequipAll,
Parent=dg,
},{ag(8)})
dh=y("ScrollingFrame",{
Name="ToolsList",
Position=UDim2.fromOffset(8,168),
Size=UDim2.new(1,-16,0,184),
BackgroundColor3=m.black,
BackgroundTransparency=0.35,
BorderSizePixel=0,
ScrollBarThickness=3,
CanvasSize=UDim2.fromOffset(0,0),
Parent=dg,
},{ag(8)})
di=aj({
Name="ToolsStatus",
Position=UDim2.fromOffset(12,358),
Size=UDim2.new(1,-24,0,14),
TextSize=10,
TextColor3=m.gray,
Text="",
Parent=dg,
})
w(dI.Activated,function()
V.toggleTools(false)
end,v)
w(dl.FocusLost,function()
local dK=dc(dl.Text)
if dK==nil then
du(l.delayBad)
else
df.delay=dK
du(string.format(l.delaySet,if dK<=0 then l.delayNone else dd(dK)))
end
dl.Text=dd(df.delay)
end,v)
w(dm.Activated,function()
df.method=df.method%#de+1
dm.Text=de[df.method]
end,v)
w(dn.Activated,function()
local dK,dL=dw()
for dM,dN in dL do
du(dx(dN))
end
dB(true)
end,v)
w(dJ.Activated,function()
local dK=dw()
for dL,dM in dK do
du(dy(dM))
end
dB(true)
end,v)
w(dH.InputBegan,function(dK)
if dK.UserInputType==Enum.UserInputType.MouseButton1 or dK.UserInputType==Enum.UserInputType.Touch then
dp,dq,dr=dK,dK.Position,dg.AbsolutePosition
end
end,v)
w(aA:GetPropertyChangedSignal("AbsoluteSize"),dG,v)
w(t.CharacterAdded,dz,v)
table.insert(v,{
Disconnect=function()
x(ds.bag)
end,
})
dz()
dG()
dB(true)
task.spawn(function()
while not ba do
task.wait(0.5)
if df.shown then
dB(false)
end
end
end)
end
w(f.InputChanged,function(dH)
if not dp or not dg then
return
end
local dI=dp.UserInputType==Enum.UserInputType.MouseButton1
and dH.UserInputType==Enum.UserInputType.MouseMovement
if dI or dH==dp then
local dJ=dH.Position-dq
c7(dr+Vector2.new(dJ.X,dJ.Y))
end
end)
w(f.InputEnded,function(dH)
if dH==dp or(dp and dH.UserInputType==Enum.UserInputType.MouseButton1)then
dp=nil
end
end)
function V.toggleTools(dH)
if not dg or not dg.Parent then
return
end
if if dH==nil then not df.shown else dH then
V.openDock("tools")
elseif df.shown then
df.shown=false
dg.Visible=false
V.drawBubble()
end
end
function V.openDock(dH)
if not cN or not cN.Parent then
return
end
c_=if dH=="tools"then"tools"else"emotes"
cL.shown=c_=="emotes"
df.shown=c_=="tools"
cN.Visible=cL.shown
if dg then
dg.Visible=df.shown
end
if cL.shown then
da()
if not cL.loaded then
cL.load()
else
c5()
end
elseif dg then
dG()
dB(true)
end
V.drawBubble()
end
function V.toggleDock()
if cL.shown or df.shown then
cL.shown,df.shown=false,false
cN.Visible=false
if dg then
dg.Visible=false
end
V.drawBubble()
else
V.openDock(c_)
end
end
local dH,dI,dJ,dK
function V.drawBubble()
if not dI then
return
end
local dL=cL.shown or df.shown
dK.Visible=not dL
dJ.Visible=dL
dI.BackgroundColor3=if dL then m.graphite else m.lit
end
function V.buildBubble()
dH=y("Frame",{
Name="EmoteBubble",
AnchorPoint=Vector2.new(1,0.5),
Position=UDim2.new(1,-10,0.5,0),
Size=UDim2.fromOffset(44,44),
BackgroundTransparency=1,
ZIndex=10,
Parent=aA,
})
dI=B({
Name="BubbleButton",
Size=UDim2.fromScale(1,1),
BackgroundColor3=m.lit,
Text="",
ZIndex=10,
Parent=dH,
},{
ag(22),
y("UIStroke",{
Color=m.white,
Thickness=1.5,
Transparency=0.5,
ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
}),
})
dK=y("Frame",{
Name="BubbleSmile",
Position=UDim2.fromOffset(11,11),
Size=UDim2.fromOffset(22,22),
BackgroundTransparency=1,
ZIndex=11,
Parent=dI,
})
F(dK,"smile",22,m.ink)
dJ=y("Frame",{
Name="BubbleClose",
Position=UDim2.fromOffset(11,11),
Size=UDim2.fromOffset(22,22),
BackgroundTransparency=1,
ZIndex=11,
Parent=dI,
})
F(dJ,"x",22,m.lit)
w(dI.Activated,V.toggleDock,v)
V.drawBubble()
end
function V.bubbleWindow()
return dH
end
function V.toolsWindow()
return dg
end
end
local function cJ(cK,cL)
local cM=Z[cK]
local cN=table.remove(cM)
while cN and bk=="catalog"and cN.page==bk and V.looksLike(cN.state)do
cN=table.remove(cM)
end
if not cN then
return false
end
local cO=cI()
if n then
o.use(o.tabOf(cN.page))
end
table.insert(Z[cL],cO)
Z.tag=nil
if cN.page=="catalog"then
V.restore(cN.state)
elseif cN.page=="view"then
U.restore(cN.state)
end
cH(cN.page)
return true
end
function Z.back()
if cJ("past","ahead")then
return
end
if n and bk=="catalog"then
V.close()
Z.draw()
else
cH(s[bk].back or"main")
end
end
function Z.next()
cJ("ahead","past")
Z.draw()
end
function Z.backToGrid(cK)
local cL=Z.past[#Z.past]
if cL and cL.page=="catalog"and cL.state.shown=="grid"and cL.state.session==cK then
return cJ("past","ahead")
end
return false
end
local function cK()
cG()
aG:Destroy()
aG=F(aF,if bb then"plus"else"minus",14,m.gray)
end
local cL
local function cM()
local cN=t:WaitForChild("PlayerGui")
a4()
local cO=aV.Parent
U.make(cO)
V.make(if n then o.catalogPanel()else cO)
W.make(cO)
X.make(cO)
if n then
o.build()
end
w(aQ.InputBegan,function(cP)
if n then
return
end
if cP.UserInputType==Enum.UserInputType.MouseButton1 or cP.UserInputType==Enum.UserInputType.Touch then
cD=cP
cE=cP.Position
cF=bj or Vector2.new(0,0)
end
end,v)
w(aF.Activated,function()
bb=not bb
cK()
cB(bj or Vector2.new(0,0))
end,v)
w(aL.Activated,b1,v)
w(aI.Activated,function()
bR(not a8)
ap.autoRun=a8
aq()
if a8 then
cy()
elseif a5 and a6 then
bU()
end
end,v)
for cP,cQ in T.items do
w(T.rows[cQ.key].button.Activated,function()
T.press(cQ)
end,v)
end
w(T.refresh.Activated,function()
T.check()
end,v)
for cP,cQ in aU do
w(cQ.Activated,function()
if cP=="emotes"then
local bw=V.bubbleWindow()
if bw then
bw.Visible=not bw.Visible
__rvT1_1.emoteHidden(not bw.Visible)
if not bw.Visible then
V.toggleEmotes(false)
end
for _,ic in cQ:GetDescendants()do
if ic:IsA("ImageLabel")then
ic.ImageColor3=if bw.Visible then m.white else m.steel
end
end
end
elseif cP=="tools"then
V.toggleTools()
else
Z.visit(cP)
end
end,v)
end
w(aS.Activated,function()
Z.back()
end,v)
w(aT.Activated,function()
Z.next()
end,v)
w(aW:GetPropertyChangedSignal("Text"),function()
cg(aW.Text)
end,v)
w(aW.FocusLost,function(cP)
cg(aW.Text)
if cP then
ca()
end
end,v)
w(aZ.Activated,function()
cg(aW.Text)
ca()
end,v)
w(a0.Activated,function()
ci()
if bt=="saved"then
task.defer(b2)
end
end,v)
local cP=false
w(R.Activated,function()
if cP then
return
end
cP=true
cg(aW.Text)
local cQ=ce()
cP=false
if cQ and not ba and bk=="avatar"then
Z.visit("view")
U.open(cQ)
end
end,v)
w(a1.Activated,function()
cf("players")
end,v)
w(P.Activated,function()
cf("saved")
end,v)
w(a2.Activated,function()
cf("emotes")
end,v)
w(N.Activated,function()
b7("animations")
end,v)
w(O.Activated,function()
b7("emotes")
end,v)
w(aH.Activated,function()
cL()
end,v)
local cQ=aA
w(cQ.Destroying,function()
if ba or cQ~=aA then
return
end
if cQ:GetAttribute("Replaced")then
cL()
return
end
task.delay(0.5,function()
if not ba and cQ==aA then
x(v)
if n then
o.destroy()
end
cM()
end
end)
end,v)
bO()
bQ()
bL(bi)
aW.Text=bm
bJ()
b3()
b4()
T.draw()
if bb then
cK()
else
cG()
end
if bk=="avatar"then
b2()
end
U.build()
V.build()
V.buildEmotes()
V.buildTools()
V.buildBubble()
if __rvT1_1.emoteHidden()then
local bw0=V.bubbleWindow()
if bw0 then
bw0.Visible=false
end
end
V.arrange()
V.drawSections()
W.refresh()
X.refresh()
if not n then
aC.Visible=not bc
elseif bc then
n.setHidden(true)
end
aA.Parent=cN
w(aA:GetPropertyChangedSignal("AbsoluteSize"),cC,v)
cC()
end
function cL()
if ba then
return
end
ba=true
U.close()
V.stop()
W.stop()
bT()
b9()
x(bl)
if bg then
bg:Cancel()
end
if bf then
bf()
local cN=t.Character
local cO=cN and cN:FindFirstChildOfClass("Humanoid")
if cO and workspace.CurrentCamera then
workspace.CurrentCamera.CameraSubject=cO
end
end
if cq then
cq:Disconnect()
end
x(cu)
x(u)
x(v)
aA:Destroy()
if n then
o.destroy()
if bc then
n.setHidden(false)
end
n.closed()
end
end
local cN=t:WaitForChild("PlayerGui"):FindFirstChild("BobHeadDownGui")
if cN then
cN:SetAttribute("Replaced",true)
cN:Destroy()
end
w(f.InputBegan,function(cO,cP)
X.key(cO,cP)
end)
w(f.InputChanged,function(cO)
X.drag(cO)
if not cD then
return
end
local cP=cD.UserInputType==Enum.UserInputType.MouseButton1
and cO.UserInputType==Enum.UserInputType.MouseMovement
if cP or cO==cD then
local cQ=cO.Position-cE
cB(cF+Vector2.new(cQ.X,cQ.Y))
end
end)
w(f.InputEnded,function(cO)
X.release(cO)
if not cD then
return
end
if cO==cD or cO.UserInputType==Enum.UserInputType.MouseButton1 then
cD=nil
end
end)
w(f.WindowFocusReleased,function()
cD=nil
X.release()
end)
z(false)
task.spawn(function()
pcall(function()
c:PreloadAsync({ab})
end)
end)
cM()
local function cO(cP,cQ)
task.spawn(function()
local cR,cS=nil,nil
for cT,cU in{T,U,V}do
for cV,cW in cU.items do
local cX=cW.sold or cW
if cX.kind==cP and cX.id==cQ then
cR=cX.name
elseif cW.kind==cP and cW.id==cQ then
cR=cW.name
end
if cR then
break
end
end
if cR then
break
end
end
cR=cR or(V.names and V.names[cP..string.format("%.0f",cQ)])
local cT={asset="Asset",bundle="Bundle",gamepass="GamePass",product="Product"}
local cU,cV=pcall(function()
return h:GetProductInfo(cQ,Enum.InfoType[cT[cP]])
end)
if cU and type(cV)=="table"then
if not cR and type(cV.Name)=="string"and cV.Name~=""then
cR=cV.Name
end
if type(cV.PriceInRobux)=="number"and cV.PriceInRobux>0 then
cS=cV.PriceInRobux
end
end
local cW=cR or string.format(l.purchasedItem,cQ)
if cS then
cW..="  -  "..ck.price({sale="robux",price=cS})
end
V.toast(l.purchasedTitle,cW)
end)
end
for cP,cQ in{asset="PromptPurchaseFinished",bundle="PromptBundlePurchaseFinished"}do
pcall(function()
w(h[cQ],function(cR,cS,cT)
if cR==t then
T.finished(cP,cS,cT)
if cT then
cO(cP,cS)
end
end
end)
end)
end
pcall(function()
w(h.PromptGamePassPurchaseFinished,function(cP,cQ,cR)
if cP==t and cR then
cO("gamepass",cQ)
end
end)
end)
pcall(function()
w(h.PromptProductPurchaseFinished,function(cP,cQ,cR)
if cP==t.UserId and cR then
cO("product",cQ)
end
end)
end)
T.check()
local function cP()
if bk=="avatar"then
task.defer(b2)
end
end
w(a.PlayerAdded,cP)
w(a.PlayerRemoving,cP)
w(t.CharacterAdded,bY)
w(t.CharacterRemoving,function()
bU()
end)
if t.Character then
task.spawn(bY,t.Character)
end
task.spawn(cb)
task.spawn(function()
while not ba do
task.wait(k.AutoInterval)
task.spawn(cy)
end
end)
if n then
n.bind({
selected=function(cQ)
if ba then
return
end
if not cQ then
X.cancel()
X.refresh()
elseif o.tabOf(bk)==cQ then
cH(bk)
else
cH(if cQ=="catalog"then"catalog"else o.last[cQ])
end
end,
resized=function()
if not ba then
cC()
end
end,
theme=function(cQ)
if not ba then
o.paint(cQ)
bO()
end
end,
minimized=function()
if not ba then
X.cancel()
X.drawDock()
cC()
end
end,
close=cL,
})
end
end
cp()


end

-- RV on the real Chiaro hub (4.38): hub tabs + RV pages + SoftHub catalog
__rvT1_1.AACMod = function()
-- ============================================================================
--  44 aac      AAC-LC to PCM in Luau: what SoundCloud streams, played here
--
--  Measured 2026-10-21: SoundCloud serves almost every track as AAC-LC in
--  fragmented MP4 over HLS (96 of 100 tracks across five searches had no MP3
--  stream), and Roblox will not load AAC/MP4 from a file (getcustomasset on
--  .m4a, .mp4 and .aac: never IsLoaded). WAV it will. So the stream is decoded
--  here: the MP4 boxes, the bitstream (sections, scale factors, Huffman
--  spectral data, pulses, TNS, mid/side, intensity, noise), the IMDCT (a DCT-IV
--  through an FFT of a quarter the size) with sine and KBD windows, and 16-bit
--  WAV out. Huffman codebooks and band tables are those of ISO/IEC 14496-3,
--  checked here as complete prefix codes; the decode is checked against
--  FFmpeg's on a real SoundCloud stream (tools: _work/aac).
-- ============================================================================
local AAC = {}


-- AAC Huffman codebooks (ISO/IEC 14496-3 / 13818-7): codewords and their lengths, index order.
local HCB = {
  { codes = { 2040, 497, 2045, 1013, 104, 1008, 2039, 492, 2037, 1009, 114, 1012, 116, 17, 118, 491, 108, 1014, 2044, 481, 2033, 496, 97, 502, 2034, 490, 2043, 498, 105, 493, 119, 23, 111, 486, 100, 485, 103, 21, 98, 18, 0, 20, 101, 22, 109, 489, 99, 484, 107, 19, 113, 483, 112, 499, 2046, 487, 2035, 495, 96, 494, 2032, 482, 2042, 1011, 106, 488, 117, 16, 115, 500, 110, 1015, 2038, 480, 2041, 1010, 102, 501, 2047, 503, 2036 },
    bits = { 11, 9, 11, 10, 7, 10, 11, 9, 11, 10, 7, 10, 7, 5, 7, 9, 7, 10, 11, 9, 11, 9, 7, 9, 11, 9, 11, 9, 7, 9, 7, 5, 7, 9, 7, 9, 7, 5, 7, 5, 1, 5, 7, 5, 7, 9, 7, 9, 7, 5, 7, 9, 7, 9, 11, 9, 11, 9, 7, 9, 11, 9, 11, 10, 7, 9, 7, 5, 7, 9, 7, 10, 11, 9, 11, 10, 7, 9, 11, 9, 11 } },
  { codes = { 499, 111, 509, 235, 35, 234, 503, 232, 506, 242, 45, 112, 32, 6, 43, 110, 40, 233, 505, 102, 248, 231, 27, 241, 500, 107, 501, 236, 42, 108, 44, 10, 39, 103, 26, 245, 36, 8, 31, 9, 0, 7, 29, 11, 48, 239, 28, 100, 30, 12, 41, 243, 47, 240, 508, 113, 498, 244, 33, 230, 247, 104, 504, 238, 34, 101, 49, 2, 38, 237, 37, 106, 507, 114, 510, 105, 46, 246, 511, 109, 502 },
    bits = { 9, 7, 9, 8, 6, 8, 9, 8, 9, 8, 6, 7, 6, 5, 6, 7, 6, 8, 9, 7, 8, 8, 6, 8, 9, 7, 9, 8, 6, 7, 6, 5, 6, 7, 6, 8, 6, 5, 6, 5, 3, 5, 6, 5, 6, 8, 6, 7, 6, 5, 6, 8, 6, 8, 9, 7, 9, 8, 6, 8, 8, 7, 9, 8, 6, 7, 6, 4, 6, 8, 6, 7, 9, 7, 9, 7, 6, 8, 9, 7, 9 } },
  { codes = { 0, 9, 239, 11, 25, 240, 491, 486, 1010, 10, 53, 495, 52, 55, 489, 493, 487, 1011, 494, 1005, 8186, 492, 498, 2041, 2040, 1016, 4088, 8, 56, 1014, 54, 117, 1009, 1003, 1004, 4084, 24, 118, 2036, 57, 116, 1007, 499, 500, 2038, 488, 1002, 8188, 242, 497, 4091, 1013, 2035, 4092, 238, 1015, 32766, 496, 2037, 32765, 8187, 16378, 65535, 241, 1008, 16380, 490, 1006, 16379, 4086, 4090, 32764, 2034, 4085, 65534, 1012, 2039, 32763, 4087, 4089, 32762 },
    bits = { 1, 4, 8, 4, 5, 8, 9, 9, 10, 4, 6, 9, 6, 6, 9, 9, 9, 10, 9, 10, 13, 9, 9, 11, 11, 10, 12, 4, 6, 10, 6, 7, 10, 10, 10, 12, 5, 7, 11, 6, 7, 10, 9, 9, 11, 9, 10, 13, 8, 9, 12, 10, 11, 12, 8, 10, 15, 9, 11, 15, 13, 14, 16, 8, 10, 14, 9, 10, 14, 12, 12, 15, 11, 12, 16, 10, 11, 15, 12, 12, 15 } },
  { codes = { 7, 22, 246, 24, 8, 239, 495, 243, 2040, 25, 23, 237, 21, 1, 226, 240, 112, 1008, 494, 241, 2042, 238, 228, 1010, 2038, 1007, 2045, 5, 20, 242, 9, 4, 229, 244, 232, 1012, 6, 2, 231, 3, 0, 107, 227, 105, 499, 235, 230, 1014, 110, 106, 500, 1004, 496, 1017, 245, 236, 2043, 234, 111, 1015, 2041, 1011, 4095, 233, 109, 1016, 108, 104, 501, 1006, 498, 2036, 2039, 1009, 4094, 1005, 497, 2037, 2046, 1013, 2044 },
    bits = { 4, 5, 8, 5, 4, 8, 9, 8, 11, 5, 5, 8, 5, 4, 8, 8, 7, 10, 9, 8, 11, 8, 8, 10, 11, 10, 11, 4, 5, 8, 4, 4, 8, 8, 8, 10, 4, 4, 8, 4, 4, 7, 8, 7, 9, 8, 8, 10, 7, 7, 9, 10, 9, 10, 8, 8, 11, 8, 7, 10, 11, 10, 12, 8, 7, 10, 7, 7, 9, 10, 9, 11, 11, 10, 12, 10, 9, 11, 11, 10, 11 } },
  { codes = { 8191, 4087, 2036, 2024, 1009, 2030, 2041, 4088, 8189, 4093, 2033, 1000, 488, 240, 492, 1006, 2034, 4090, 4084, 1007, 498, 232, 112, 236, 496, 1002, 2035, 2027, 491, 234, 26, 8, 25, 238, 495, 2029, 1008, 242, 115, 11, 0, 10, 113, 243, 2025, 2031, 494, 239, 24, 9, 27, 235, 489, 2028, 2038, 1003, 499, 237, 114, 233, 497, 1005, 2039, 4086, 2032, 1001, 493, 241, 490, 1004, 2040, 4089, 8188, 4092, 4085, 2026, 1011, 1010, 2037, 4091, 8190 },
    bits = { 13, 12, 11, 11, 10, 11, 11, 12, 13, 12, 11, 10, 9, 8, 9, 10, 11, 12, 12, 10, 9, 8, 7, 8, 9, 10, 11, 11, 9, 8, 5, 4, 5, 8, 9, 11, 10, 8, 7, 4, 1, 4, 7, 8, 11, 11, 9, 8, 5, 4, 5, 8, 9, 11, 11, 10, 9, 8, 7, 8, 9, 10, 11, 12, 11, 10, 9, 8, 9, 10, 11, 12, 13, 12, 12, 11, 10, 10, 11, 12, 13 } },
  { codes = { 2046, 1021, 497, 491, 500, 490, 496, 1020, 2045, 1014, 485, 234, 108, 113, 104, 240, 486, 1015, 499, 239, 50, 39, 40, 38, 49, 235, 503, 488, 111, 46, 8, 4, 6, 41, 107, 494, 495, 114, 45, 2, 0, 3, 47, 115, 506, 487, 110, 43, 7, 1, 5, 44, 109, 492, 505, 238, 48, 36, 42, 37, 51, 236, 498, 1016, 484, 237, 106, 112, 105, 116, 241, 1018, 2047, 1017, 502, 493, 504, 489, 501, 1019, 2044 },
    bits = { 11, 10, 9, 9, 9, 9, 9, 10, 11, 10, 9, 8, 7, 7, 7, 8, 9, 10, 9, 8, 6, 6, 6, 6, 6, 8, 9, 9, 7, 6, 4, 4, 4, 6, 7, 9, 9, 7, 6, 4, 4, 4, 6, 7, 9, 9, 7, 6, 4, 4, 4, 6, 7, 9, 9, 8, 6, 6, 6, 6, 6, 8, 9, 10, 9, 8, 7, 7, 7, 7, 8, 10, 11, 10, 9, 9, 9, 9, 9, 10, 11 } },
  { codes = { 0, 5, 55, 116, 242, 491, 1005, 2039, 4, 12, 53, 113, 236, 238, 494, 501, 54, 52, 114, 234, 241, 489, 499, 1013, 115, 112, 235, 240, 497, 496, 1004, 1018, 243, 237, 488, 495, 1007, 1009, 1017, 2043, 493, 239, 490, 498, 1011, 1016, 2041, 2044, 1006, 492, 500, 1012, 1015, 2040, 4093, 4094, 2038, 1008, 1010, 1014, 2042, 2045, 4092, 4095 },
    bits = { 1, 3, 6, 7, 8, 9, 10, 11, 3, 4, 6, 7, 8, 8, 9, 9, 6, 6, 7, 8, 8, 9, 9, 10, 7, 7, 8, 8, 9, 9, 10, 10, 8, 8, 9, 9, 10, 10, 10, 11, 9, 8, 9, 9, 10, 10, 11, 11, 10, 9, 9, 10, 10, 11, 12, 12, 11, 10, 10, 10, 11, 11, 12, 12 } },
  { codes = { 14, 5, 16, 48, 111, 241, 506, 1022, 3, 0, 4, 18, 44, 106, 117, 248, 15, 2, 6, 20, 46, 105, 114, 245, 47, 17, 19, 42, 50, 108, 236, 250, 113, 43, 45, 49, 109, 112, 242, 505, 239, 104, 51, 107, 110, 238, 249, 1020, 504, 116, 115, 237, 240, 246, 502, 509, 1021, 243, 244, 247, 503, 507, 508, 1023 },
    bits = { 5, 4, 5, 6, 7, 8, 9, 10, 4, 3, 4, 5, 6, 7, 7, 8, 5, 4, 4, 5, 6, 7, 7, 8, 6, 5, 5, 6, 6, 7, 8, 8, 7, 6, 6, 6, 7, 7, 8, 9, 8, 7, 6, 7, 7, 8, 8, 10, 9, 7, 7, 8, 8, 8, 9, 9, 10, 8, 8, 8, 9, 9, 9, 10 } },
  { codes = { 0, 5, 55, 231, 478, 974, 985, 1992, 1997, 4040, 4061, 8164, 8172, 4, 12, 53, 114, 234, 237, 482, 977, 979, 992, 2008, 4047, 4053, 54, 52, 113, 232, 236, 481, 975, 989, 987, 2000, 4039, 4052, 4068, 230, 112, 233, 477, 483, 978, 988, 1996, 1994, 2014, 4056, 4074, 8155, 479, 235, 476, 486, 981, 990, 1995, 2013, 2012, 4045, 4066, 4071, 8161, 976, 480, 484, 982, 1989, 2001, 2011, 4050, 2016, 4057, 4075, 8163, 8169, 1988, 485, 983, 1990, 1999, 2010, 4043, 4058, 4067, 4073, 8166, 8179, 8183, 2003, 984, 993, 2004, 2009, 4051, 4062, 8157, 8153, 8162, 8170, 8177, 8182, 2002, 980, 986, 1991, 2007, 2018, 4046, 4059, 8152, 8174, 16368, 8180, 16370, 2017, 991, 1993, 2006, 4042, 4048, 4069, 4070, 8171, 8175, 16371, 16372, 16373, 4064, 1998, 2005, 4038, 4049, 4065, 8160, 8168, 8176, 16369, 16376, 16374, 32764, 4072, 2015, 4041, 4055, 4060, 8156, 8159, 8173, 8181, 16377, 16379, 32765, 32766, 8167, 4044, 4054, 4063, 8158, 8154, 8165, 8178, 16378, 16375, 16380, 16381, 32767 },
    bits = { 1, 3, 6, 8, 9, 10, 10, 11, 11, 12, 12, 13, 13, 3, 4, 6, 7, 8, 8, 9, 10, 10, 10, 11, 12, 12, 6, 6, 7, 8, 8, 9, 10, 10, 10, 11, 12, 12, 12, 8, 7, 8, 9, 9, 10, 10, 11, 11, 11, 12, 12, 13, 9, 8, 9, 9, 10, 10, 11, 11, 11, 12, 12, 12, 13, 10, 9, 9, 10, 11, 11, 11, 12, 11, 12, 12, 13, 13, 11, 9, 10, 11, 11, 11, 12, 12, 12, 12, 13, 13, 13, 11, 10, 10, 11, 11, 12, 12, 13, 13, 13, 13, 13, 13, 11, 10, 10, 11, 11, 11, 12, 12, 13, 13, 14, 13, 14, 11, 10, 11, 11, 12, 12, 12, 12, 13, 13, 14, 14, 14, 12, 11, 11, 12, 12, 12, 13, 13, 13, 14, 14, 14, 15, 12, 11, 12, 12, 12, 13, 13, 13, 13, 14, 14, 15, 15, 13, 12, 12, 12, 13, 13, 13, 13, 14, 14, 14, 14, 15 } },
  { codes = { 34, 8, 29, 38, 95, 211, 463, 976, 983, 1005, 2032, 2038, 4093, 7, 0, 1, 9, 32, 84, 96, 213, 220, 468, 973, 990, 2023, 28, 2, 6, 12, 30, 40, 91, 205, 217, 462, 476, 985, 1009, 37, 11, 10, 13, 36, 87, 97, 204, 221, 460, 478, 979, 999, 93, 33, 31, 35, 39, 89, 100, 216, 223, 466, 482, 989, 1006, 209, 85, 41, 86, 88, 98, 206, 224, 226, 474, 980, 995, 2027, 457, 94, 90, 92, 99, 202, 218, 455, 458, 480, 987, 1000, 2028, 483, 210, 203, 208, 215, 219, 454, 469, 472, 970, 986, 2026, 2033, 481, 212, 207, 214, 222, 225, 464, 470, 977, 981, 1010, 2030, 2043, 1001, 461, 456, 459, 465, 471, 479, 975, 992, 1007, 2022, 2040, 4090, 1003, 477, 467, 473, 475, 978, 972, 988, 1002, 2029, 2035, 2041, 4089, 2034, 974, 484, 971, 984, 982, 994, 997, 2024, 2036, 2037, 2039, 4091, 2042, 1004, 991, 993, 996, 998, 1008, 2025, 2031, 4088, 4094, 4092, 4095 },
    bits = { 6, 5, 6, 6, 7, 8, 9, 10, 10, 10, 11, 11, 12, 5, 4, 4, 5, 6, 7, 7, 8, 8, 9, 10, 10, 11, 6, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9, 10, 10, 6, 5, 5, 5, 6, 7, 7, 8, 8, 9, 9, 10, 10, 7, 6, 6, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 8, 7, 6, 7, 7, 7, 8, 8, 8, 9, 10, 10, 11, 9, 7, 7, 7, 7, 8, 8, 9, 9, 9, 10, 10, 11, 9, 8, 8, 8, 8, 8, 9, 9, 9, 10, 10, 11, 11, 9, 8, 8, 8, 8, 8, 9, 9, 10, 10, 10, 11, 11, 10, 9, 9, 9, 9, 9, 9, 10, 10, 10, 11, 11, 12, 10, 9, 9, 9, 9, 10, 10, 10, 10, 11, 11, 11, 12, 11, 10, 9, 10, 10, 10, 10, 10, 11, 11, 11, 11, 12, 11, 10, 10, 10, 10, 10, 10, 11, 11, 12, 12, 12, 12 } },
  { codes = { 0, 6, 25, 61, 156, 198, 423, 912, 962, 991, 2022, 2035, 4091, 2028, 4090, 4094, 910, 5, 1, 8, 20, 55, 66, 146, 175, 401, 421, 437, 926, 960, 930, 973, 2006, 174, 23, 7, 9, 24, 57, 64, 142, 163, 184, 409, 428, 449, 945, 918, 958, 970, 157, 60, 21, 22, 26, 59, 68, 145, 165, 190, 406, 430, 441, 929, 913, 933, 981, 148, 154, 54, 56, 58, 65, 140, 155, 176, 195, 414, 427, 444, 927, 911, 937, 975, 147, 191, 62, 63, 67, 69, 158, 167, 185, 404, 418, 442, 451, 934, 935, 955, 980, 159, 416, 143, 141, 144, 152, 166, 182, 196, 415, 431, 447, 921, 959, 948, 969, 999, 168, 438, 171, 164, 170, 178, 194, 197, 408, 420, 440, 908, 932, 964, 966, 989, 1000, 173, 943, 402, 189, 188, 398, 407, 410, 419, 433, 909, 920, 951, 979, 977, 987, 2013, 180, 990, 425, 411, 412, 417, 426, 429, 435, 907, 946, 952, 974, 993, 992, 2002, 2021, 183, 2019, 443, 424, 422, 432, 434, 439, 923, 922, 954, 949, 982, 2007, 996, 2008, 2026, 186, 2024, 928, 445, 436, 906, 452, 914, 938, 944, 956, 983, 2004, 2012, 2011, 2005, 2032, 193, 2043, 968, 931, 917, 925, 940, 942, 965, 984, 994, 998, 2020, 2023, 2016, 2025, 2039, 400, 2034, 915, 446, 448, 916, 919, 941, 963, 961, 978, 2010, 2009, 2015, 2027, 2036, 2042, 405, 2040, 957, 924, 939, 936, 947, 953, 976, 995, 997, 2018, 2014, 2029, 2033, 2041, 2044, 403, 4093, 988, 950, 967, 972, 971, 985, 986, 2003, 2017, 2030, 2031, 2037, 2038, 4092, 4095, 413, 450, 181, 161, 150, 151, 149, 153, 160, 162, 172, 169, 177, 179, 187, 192, 399, 4 },
    bits = { 4, 5, 6, 7, 8, 8, 9, 10, 10, 10, 11, 11, 12, 11, 12, 12, 10, 5, 4, 5, 6, 7, 7, 8, 8, 9, 9, 9, 10, 10, 10, 10, 11, 8, 6, 5, 5, 6, 7, 7, 8, 8, 8, 9, 9, 9, 10, 10, 10, 10, 8, 7, 6, 6, 6, 7, 7, 8, 8, 8, 9, 9, 9, 10, 10, 10, 10, 8, 8, 7, 7, 7, 7, 8, 8, 8, 8, 9, 9, 9, 10, 10, 10, 10, 8, 8, 7, 7, 7, 7, 8, 8, 8, 9, 9, 9, 9, 10, 10, 10, 10, 8, 9, 8, 8, 8, 8, 8, 8, 8, 9, 9, 9, 10, 10, 10, 10, 10, 8, 9, 8, 8, 8, 8, 8, 8, 9, 9, 9, 10, 10, 10, 10, 10, 10, 8, 10, 9, 8, 8, 9, 9, 9, 9, 9, 10, 10, 10, 10, 10, 10, 11, 8, 10, 9, 9, 9, 9, 9, 9, 9, 10, 10, 10, 10, 10, 10, 11, 11, 8, 11, 9, 9, 9, 9, 9, 9, 10, 10, 10, 10, 10, 11, 10, 11, 11, 8, 11, 10, 9, 9, 10, 9, 10, 10, 10, 10, 10, 11, 11, 11, 11, 11, 8, 11, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 11, 11, 11, 11, 11, 9, 11, 10, 9, 9, 10, 10, 10, 10, 10, 10, 11, 11, 11, 11, 11, 11, 9, 11, 10, 10, 10, 10, 10, 10, 10, 10, 10, 11, 11, 11, 11, 11, 11, 9, 12, 10, 10, 10, 10, 10, 10, 10, 11, 11, 11, 11, 11, 11, 12, 12, 9, 9, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 9, 5 } },
}
local SFCB = { codes = { 262120, 262118, 262119, 262117, 524277, 524273, 524269, 524278, 524270, 524271, 524272, 524284, 524285, 524287, 524286, 524279, 524280, 524283, 524281, 262116, 524282, 262115, 131055, 131056, 65525, 131054, 65522, 65523, 65524, 65521, 32758, 32759, 16377, 16373, 16375, 16371, 16374, 16370, 8183, 8181, 4089, 4087, 4086, 2041, 4084, 2040, 1017, 1015, 1013, 504, 503, 250, 248, 246, 121, 58, 56, 26, 11, 4, 0, 10, 12, 27, 57, 59, 120, 122, 247, 249, 502, 505, 1012, 1014, 1016, 2037, 2036, 2038, 2039, 4085, 4088, 8180, 8182, 8184, 16376, 16372, 65520, 32756, 65526, 32757, 262114, 524249, 524250, 524251, 524252, 524253, 524254, 524248, 524242, 524243, 524244, 524245, 524246, 524274, 524255, 524263, 524264, 524265, 524266, 524267, 524262, 524256, 524257, 524258, 524259, 524260, 524261, 524247, 524268, 524276, 524275 },
  bits = { 18, 18, 18, 18, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 18, 19, 18, 17, 17, 16, 17, 16, 16, 16, 16, 15, 15, 14, 14, 14, 14, 14, 14, 13, 13, 12, 12, 12, 11, 12, 11, 10, 10, 10, 9, 9, 8, 8, 8, 7, 6, 6, 5, 4, 3, 1, 4, 4, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 10, 11, 11, 11, 11, 12, 12, 13, 13, 13, 14, 14, 16, 15, 16, 15, 18, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19, 19 } }

local band, rshift, lshift = bit32.band, bit32.rshift, bit32.lshift
local readu8 = buffer.readu8
local floor, sqrt, sin, cos, pi = math.floor, math.sqrt, math.sin, math.cos, math.pi

-- ---------------------------------------------------------------- reading bits
local RB: buffer = buffer.create(0)          -- what is being read, and where (in bits)
local RP = 0
local function bit1()
  local p = RP
  RP = p + 1
  return band(rshift(readu8(RB, rshift(p, 3)), 7 - band(p, 7)), 1)
end
local function bits(n)
  local v = 0
  for _ = 1, n do
    local p = RP
    RP = p + 1
    v = v * 2 + band(rshift(readu8(RB, rshift(p, 3)), 7 - band(p, 7)), 1)
  end
  return v
end
-- a codebook as a tree walked a bit at a time: zero[node] / one[node] is the next node, or -(entry)
local function tree(codes, lengths)
  local zero, one = { 0 }, { 0 }
  local count = 1
  for index = 1, #codes do
    local code, length = codes[index], lengths[index]
    local node = 1
    for b = length - 1, 0, -1 do
      local bit = band(rshift(code, b), 1)
      if b == 0 then
        if bit == 0 then zero[node] = -index else one[node] = -index end
      else
        local child = if bit == 0 then zero[node] else one[node]
        if child == nil or child == 0 then
          count += 1
          zero[count], one[count] = 0, 0
          child = count
          if bit == 0 then zero[node] = child else one[node] = child end
        end
        node = child
      end
    end
  end
  return zero, one
end
local function huff(zero, one)
  local node = 1
  while true do
    local p = RP
    RP = p + 1
    local child
    if band(rshift(readu8(RB, rshift(p, 3)), 7 - band(p, 7)), 1) == 0 then child = zero[node] else child = one[node] end
    if child < 0 then return -child end
    if child == 0 then error("aac: bad codeword") end
    node = child
  end
end

-- ---------------------------------------------------------------- the books, ready to use
-- per spectral book: how many values a codeword holds, whether signs follow, and every entry's values
local BOOK = {}
local SFZ, SFO
local function prepare()
  if SFZ then return end
  SFZ, SFO = tree(SFCB.codes, SFCB.bits)
  local shape = { { 4, true, 3, 1 }, { 4, true, 3, 1 }, { 4, false, 3, 0 }, { 4, false, 3, 0 }, { 2, true, 9, 4 }, { 2, true, 9, 4 },
    { 2, false, 8, 0 }, { 2, false, 8, 0 }, { 2, false, 13, 0 }, { 2, false, 13, 0 }, { 2, false, 17, 0 } }
  for book = 1, 11 do
    local dim, signed, mod, off = shape[book][1], shape[book][2], shape[book][3], shape[book][4]
    local zero, one = tree(HCB[book].codes, HCB[book].bits)
    local values = {}
    for index = 1, #HCB[book].codes do
      local i = index - 1
      if dim == 4 then
        values[#values + 1] = floor(i / 27) - off
        values[#values + 1] = floor(i / 9) % 3 - off
        values[#values + 1] = floor(i / 3) % 3 - off
        values[#values + 1] = i % 3 - off
      else
        values[#values + 1] = floor(i / mod) - off
        values[#values + 1] = i % mod - off
      end
    end
    BOOK[book] = { zero = zero, one = one, dim = dim, unsigned = not signed, values = values }
  end
end

-- ---------------------------------------------------------------- tables of the standard
local RATES = { [0] = 96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350 }
local L96 = { 0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56, 64, 72, 80, 88, 96, 108, 120, 132, 144, 156, 172, 188, 212, 240, 276, 320, 384, 448, 512, 576, 640, 704,
  768, 832, 896, 960, 1024 }
local S96 = { 0, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64, 92, 128 }
local L64 = { 0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56, 64, 72, 80, 88, 100, 112, 124, 140, 156, 172, 192, 216, 240, 268, 304, 344, 384, 424, 464, 504, 544, 584,
  624, 664, 704, 744, 784, 824, 864, 904, 944, 984, 1024 }
local L48 = { 0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 48, 56, 64, 72, 80, 88, 96, 108, 120, 132, 144, 160, 176, 196, 216, 240, 264, 292, 320, 352, 384, 416, 448, 480, 512, 544,
  576, 608, 640, 672, 704, 736, 768, 800, 832, 864, 896, 928, 1024 }
local S48 = { 0, 4, 8, 12, 16, 20, 28, 36, 44, 56, 68, 80, 96, 112, 128 }
local L32 = { 0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 48, 56, 64, 72, 80, 88, 96, 108, 120, 132, 144, 160, 176, 196, 216, 240, 264, 292, 320, 352, 384, 416, 448, 480, 512, 544,
  576, 608, 640, 672, 704, 736, 768, 800, 832, 864, 896, 928, 960, 992, 1024 }
local L24 = { 0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 52, 60, 68, 76, 84, 92, 100, 108, 116, 124, 136, 148, 160, 172, 188, 204, 220, 240, 260, 284, 308, 336, 364, 396, 432,
  468, 508, 552, 600, 652, 704, 768, 832, 896, 960, 1024 }
local S24 = { 0, 4, 8, 12, 16, 20, 24, 28, 36, 44, 52, 64, 76, 92, 108, 128 }
local L16 = { 0, 8, 16, 24, 32, 40, 48, 56, 64, 72, 80, 88, 100, 112, 124, 136, 148, 160, 172, 184, 196, 212, 228, 244, 260, 280, 300, 320, 344, 368, 396, 424, 456, 492, 532, 572,
  616, 664, 716, 772, 832, 896, 960, 1024 }
local S16 = { 0, 4, 8, 12, 16, 20, 24, 28, 32, 40, 48, 60, 72, 88, 108, 128 }
local L8 = { 0, 12, 24, 36, 48, 60, 72, 84, 96, 108, 120, 132, 144, 156, 172, 188, 204, 220, 236, 252, 268, 288, 308, 328, 348, 372, 396, 420, 448, 476, 508, 544, 580, 620, 664,
  712, 764, 820, 880, 944, 1024 }
local S8 = { 0, 4, 8, 12, 16, 20, 24, 28, 36, 44, 52, 60, 72, 88, 108, 128 }
local LONG = { [0] = L96, L96, L64, L48, L48, L32, L24, L24, L16, L16, L16, L8, L8 }
local SHORT = { [0] = S96, S96, S96, S48, S48, S48, S24, S24, S16, S16, S16, S8, S8 }
local TNS_LONG = { [0] = 31, 31, 34, 40, 42, 51, 46, 46, 42, 42, 42, 39, 39 }
local TNS_SHORT = { [0] = 9, 9, 10, 14, 14, 14, 14, 14, 14, 14, 14, 14, 14 }
local POW43 = {}
for v = 0, 8191 do POW43[v] = v ^ (4 / 3) end

-- ---------------------------------------------------------------- the transform
-- An FFT of size n, its sign positive (an inverse transform without the 1/n), in place on 1-based re/im.
local plans = {}
local function plan(n)
  local p = plans[n]
  if p then return p end
  p = { n = n, rev = {}, c = {}, s = {} }
  local levels = floor(math.log(n, 2) + 0.5)
  for i = 0, n - 1 do
    local r, x = 0, i
    for _ = 1, levels do r = r * 2 + x % 2; x = floor(x / 2) end
    p.rev[i + 1] = r + 1
  end
  for j = 0, n / 2 - 1 do p.c[j] = cos(2 * pi * j / n); p.s[j] = sin(2 * pi * j / n) end
  plans[n] = p
  return p
end
local function ifft(re, im, p)
  local n, rev, ct, st = p.n, p.rev, p.c, p.s
  for i = 1, n do
    local j = rev[i]
    if j > i then re[i], re[j] = re[j], re[i]; im[i], im[j] = im[j], im[i] end
  end
  local size = 2
  while size <= n do
    local half = size / 2
    local step = n / size
    for start = 1, n, size do
      local t = 0
      for k = start, start + half - 1 do
        local wr, wi = ct[t], st[t]
        t += step
        local b = k + half
        local br, bi = re[b], im[b]
        local tr, ti = br * wr - bi * wi, br * wi + bi * wr
        local ar, ai = re[k], im[k]
        re[b], im[b] = ar - tr, ai - ti
        re[k], im[k] = ar + tr, ai + ti
      end
    end
    size *= 2
  end
end
-- DCT-IV of M values through an inverse FFT of M/2 (worked out for this file):
--   u[m] = (X[2m] - i X[M-1-2m]) e^(i pi m / M);  U = sum u[m] e^(2 pi i n m / (M/2));
--   Z[n] = U[n] e^(i pi (n + 1/4) / M);  C[2n] = Re Z[n], C[M-1-2n] = Im Z[n]
local twiddles = {}
local function dct4(X, C, M, xOff)
  xOff = xOff or 0
  local L = M / 2
  local t = twiddles[M]
  if not t then
    t = { pc = {}, ps = {}, qc = {}, qs = {}, re = table.create(L, 0), im = table.create(L, 0), p = plan(L) }
    for m = 0, L - 1 do
      t.pc[m] = cos(pi * m / M); t.ps[m] = sin(pi * m / M)
      t.qc[m] = cos(pi * (m + 0.25) / M); t.qs[m] = sin(pi * (m + 0.25) / M)
    end
    twiddles[M] = t
  end
  local re, im, pc, ps, qc, qs = t.re, t.im, t.pc, t.ps, t.qc, t.qs
  for m = 0, L - 1 do
    local a, b = X[xOff + 2 * m + 1], X[xOff + M - 2 * m]
    local c, s = pc[m], ps[m]
    -- (a - ib)(c + is) = a c + b s + i (a s - b c)
    re[m + 1], im[m + 1] = a * c + b * s, a * s - b * c
  end
  ifft(re, im, t.p)
  for n = 0, L - 1 do
    local ur, ui = re[n + 1], im[n + 1]
    local c, s = qc[n], qs[n]
    C[2 * n + 1] = ur * c - ui * s
    C[M - 2 * n] = ur * s + ui * c
  end
end
-- IMDCT: N = 2M samples from M coefficients, with the standard's 2/N
local function imdct(X, Y, M, xOff, scratch)
  dct4(X, scratch, M, xOff)
  local h, scale = M / 2, 2 / (2 * M)
  for n = 0, h - 1 do Y[n + 1] = scratch[n + h + 1] * scale end
  for n = h, 3 * h - 1 do Y[n + 1] = -scratch[3 * h - n] * scale end
  for n = 3 * h, 2 * M - 1 do Y[n + 1] = -scratch[n - 3 * h + 1] * scale end
end
AAC.test = { dct4 = dct4, imdct = imdct }

-- ---------------------------------------------------------------- windows
local function bessel0(x)
  local sum, term, k = 1, 1, 1
  while term > 1e-12 * sum do
    term *= (x / (2 * k)) ^ 2
    sum += term
    k += 1
  end
  return sum
end
local function windows(N, alpha)
  local sine, kbd = {}, {}
  for n = 0, N - 1 do sine[n + 1] = sin(pi * (n + 0.5) / N) end
  local w, total = {}, 0
  for n = 0, N / 2 do
    local x = (n - N / 4) / (N / 4)
    w[n] = bessel0(pi * alpha * sqrt(math.max(0, 1 - x * x)))
    total += w[n]
  end
  local acc = 0
  for n = 0, N / 2 - 1 do
    acc += w[n]
    local value = sqrt(acc / total)
    kbd[n + 1] = value
    kbd[N - n] = value
  end
  return { [0] = sine, [1] = kbd }
end
local LW, SW = windows(2048, 4), windows(256, 6)

-- ---------------------------------------------------------------- one channel's stream
local function newIcs() return { groupLen = {}, cb = {}, sf = {}, tnsN = {}, tnsLen = {}, tnsOrder = {}, tnsDir = {}, tnsCoef = {}, pk = {}, pa = {} } end
local function icsInfo(ics, rate)
  bit1()
  ics.seq = bits(2)
  ics.shape = bit1()
  if ics.seq == 2 then
    ics.maxSfb = bits(4)
    local grouping = bits(7)
    ics.numWindows = 8
    ics.swb = SHORT[rate]
    local groups = 1
    ics.groupLen[1] = 1
    for i = 6, 0, -1 do
      if band(rshift(grouping, i), 1) == 1 then ics.groupLen[groups] += 1 else groups += 1; ics.groupLen[groups] = 1 end
    end
    ics.numGroups = groups
  else
    ics.maxSfb = bits(6)
    ics.numWindows, ics.numGroups = 1, 1
    ics.groupLen[1] = 1
    ics.swb = LONG[rate]
    if bit1() == 1 then error("aac: prediction (not AAC-LC)") end
  end
  ics.numSwb = #ics.swb - 1
  if ics.maxSfb > ics.numSwb then error("aac: max_sfb") end
end
local function tnsData(ics)
  local long = ics.seq ~= 2
  for w = 0, ics.numWindows - 1 do
    local count = bits(long and 2 or 1)
    ics.tnsN[w] = count
    if count > 0 then
      local res = bit1()
      for f = 1, count do
        local key = w * 4 + f
        ics.tnsLen[key] = bits(long and 6 or 4)
        local order = bits(long and 5 or 3)
        ics.tnsOrder[key] = order
        if order > 0 then
          ics.tnsDir[key] = bit1()
          local compress = bit1()
          local width = res + 3 - compress
          local half = 2 ^ (res + 2)
          local iq, iqm = (half - 0.5) / (pi / 2), (half + 0.5) / (pi / 2)
          for i = 1, order do
            local c = bits(width)
            if c >= 2 ^ (width - 1) then c -= 2 ^ width end
            ics.tnsCoef[key * 32 + i] = sin(c / (c >= 0 and iq or iqm))
          end
        end
      end
    end
  end
end
local function stream(ics, common, rate, q)
  local gain = bits(8)
  if not common then icsInfo(ics, rate) end
  local cb, sf, groups, maxSfb = ics.cb, ics.sf, ics.numGroups, ics.maxSfb
  -- sections
  local long = ics.seq ~= 2
  local width, esc = long and 5 or 3, long and 31 or 7
  for g = 0, groups - 1 do
    local k = 0
    while k < maxSfb do
      local book = bits(4)
      local length = 0
      local incr = bits(width)
      while incr == esc do length += incr; incr = bits(width) end
      length += incr
      if length == 0 or k + length > maxSfb or book == 12 then error("aac: section") end
      for sfb = k, k + length - 1 do cb[g * 64 + sfb] = book end
      k += length
    end
  end
  -- scale factors
  local scale, position, noise, first = gain, 0, gain - 90, true
  for g = 0, groups - 1 do
    for sfb = 0, maxSfb - 1 do
      local key = g * 64 + sfb
      local book = cb[key]
      if book == 0 then sf[key] = 0
      elseif book == 14 or book == 15 then position += huff(SFZ, SFO) - 61; sf[key] = position
      elseif book == 13 then
        if first then noise += bits(9) - 256; first = false else noise += huff(SFZ, SFO) - 61 end
        sf[key] = noise
      else
        scale += huff(SFZ, SFO) - 61
        sf[key] = scale
      end
    end
  end
  -- pulses (long windows only)
  ics.pulses = 0
  if bit1() == 1 then
    if not long then error("aac: pulse in short") end
    local count = bits(2) + 1
    local k = ics.swb[bits(6) + 1]
    for i = 1, count do
      k += bits(5)
      ics.pk[i], ics.pa[i] = k, bits(4)
    end
    ics.pulses = count
  end
  ics.tnsOn = bit1() == 1
  if ics.tnsOn then tnsData(ics) end
  if bit1() == 1 then error("aac: gain control (not AAC-LC)") end
  -- the spectrum, quantized
  for i = 1, 1024 do q[i] = 0 end
  local swb = ics.swb
  local win = 0
  for g = 0, groups - 1 do
    local glen = ics.groupLen[g + 1]
    for sfb = 0, maxSfb - 1 do
      local book = cb[g * 64 + sfb]
      if book >= 1 and book <= 11 then
        local B = BOOK[book]
        local zero, one, values, dim, unsigned = B.zero, B.one, B.values, B.dim, B.unsigned
        local from, to = swb[sfb + 1], swb[sfb + 2]
        for w = 0, glen - 1 do
          local base = (win + w) * 128
          local k = from
          while k < to do
            local index = huff(zero, one)
            if dim == 4 then
              local v = index * 4
              local a, b, c, d = values[v - 3], values[v - 2], values[v - 1], values[v]
              if unsigned then
                if a ~= 0 and bit1() == 1 then a = -a end
                if b ~= 0 and bit1() == 1 then b = -b end
                if c ~= 0 and bit1() == 1 then c = -c end
                if d ~= 0 and bit1() == 1 then d = -d end
              end
              local at = base + k
              q[at + 1], q[at + 2], q[at + 3], q[at + 4] = a, b, c, d
              k += 4
            else
              local v = index * 2
              local y, z = values[v - 1], values[v]
              if unsigned then
                if y ~= 0 and bit1() == 1 then y = -y end
                if z ~= 0 and bit1() == 1 then z = -z end
              end
              if book == 11 then
                if y == 16 or y == -16 then
                  local n = 4
                  while bit1() == 1 do n += 1; if n > 20 then error("aac: escape") end end
                  local e = 2 ^ n + bits(n)
                  y = y < 0 and -e or e
                end
                if z == 16 or z == -16 then
                  local n = 4
                  while bit1() == 1 do n += 1; if n > 20 then error("aac: escape") end end
                  local e = 2 ^ n + bits(n)
                  z = z < 0 and -e or e
                end
              end
              local at = base + k
              q[at + 1], q[at + 2] = y, z
              k += 2
            end
          end
        end
      end
    end
    win += glen
  end
end
-- quantized -> real values; noise bands filled; intensity bands left for the pair
local seed = 1
local function random()
  seed = (seed * 1664525 + 1013904223) % 4294967296
  return seed / 2147483648 - 1
end
local function dequantize(ics, q, spec)
  for i = 1, 1024 do spec[i] = 0 end
  if ics.pulses > 0 then
    for i = 1, ics.pulses do
      local at = ics.pk[i] + 1
      local v = q[at]
      if v < 0 then q[at] = v - ics.pa[i] else q[at] = v + ics.pa[i] end
    end
  end
  local swb, cb, sf = ics.swb, ics.cb, ics.sf
  local win = 0
  for g = 0, ics.numGroups - 1 do
    local glen = ics.groupLen[g + 1]
    for sfb = 0, ics.maxSfb - 1 do
      local key = g * 64 + sfb
      local book = cb[key]
      local from, to = swb[sfb + 1], swb[sfb + 2]
      if book >= 1 and book <= 11 then
        local gain = 2 ^ (0.25 * (sf[key] - 100))
        for w = 0, glen - 1 do
          local base = (win + w) * 128
          for k = base + from + 1, base + to do
            local v = q[k]
            if v > 0 then spec[k] = (POW43[v] or v ^ (4 / 3)) * gain
            elseif v < 0 then spec[k] = -(POW43[-v] or (-v) ^ (4 / 3)) * gain end
          end
        end
      elseif book == 13 then
        for w = 0, glen - 1 do
          local base = (win + w) * 128
          local energy = 0
          for k = base + from + 1, base + to do
            local r = random()
            spec[k] = r
            energy += r * r
          end
          local scale = 2 ^ (0.25 * sf[key]) / sqrt(math.max(energy, 1e-9))
          for k = base + from + 1, base + to do spec[k] *= scale end
        end
      end
    end
    win += glen
  end
end
-- TNS: each filter run over its bands, from the bottom up or the top down
local lpc, tmp = {}, {}
local function tns(ics, spec, rate)
  if not ics.tnsOn then return end
  local long = ics.seq ~= 2
  local most = long and TNS_LONG[rate] or TNS_SHORT[rate]
  local swb, numSwb, maxSfb = ics.swb, ics.numSwb, ics.maxSfb
  for w = 0, ics.numWindows - 1 do
    local top = numSwb
    local base = long and 0 or w * 128
    for f = 1, ics.tnsN[w] or 0 do
      local key = w * 4 + f
      local bottom = math.max(top - ics.tnsLen[key], 0)
      local order = ics.tnsOrder[key]
      if order > 0 then
        for m = 1, order do
          local r = ics.tnsCoef[key * 32 + m]
          for i = 1, m - 1 do tmp[i] = lpc[i] + r * lpc[m - i] end
          for i = 1, m - 1 do lpc[i] = tmp[i] end
          lpc[m] = r
        end
        local startBand = math.min(bottom, most, maxSfb)
        local endBand = math.min(top, most, maxSfb)
        local start, stop = swb[startBand + 1], swb[endBand + 1]
        local size = stop - start
        if size > 0 then
          local inc, pos = 1, base + start + 1
          if ics.tnsDir[key] == 1 then inc, pos = -1, base + stop end
          for m = 0, size - 1 do
            local acc = spec[pos]
            for i = 1, math.min(m, order) do acc -= spec[pos - i * inc] * lpc[i] end
            spec[pos] = acc
            pos += inc
          end
        end
      end
      top = bottom
    end
  end
end
-- the filterbank: the frame's 1024 samples out, the next frame's half kept
local function filterbank(ics, spec, ch, out)
  local seq, shape, prev = ics.seq, ics.shape, ch.prevShape
  local time, scratch, short = ch.time, ch.scratch, ch.short
  local overlap = ch.overlap
  if seq == 2 then
    for i = 1, 2048 do time[i] = 0 end
    for j = 0, 7 do
      imdct(spec, short, 128, j * 128, scratch)
      local left = j == 0 and SW[prev] or SW[shape]
      local right = SW[shape]
      local at = 448 + j * 128
      for n = 1, 128 do time[at + n] += short[n] * left[n] end
      for n = 129, 256 do time[at + n] += short[n] * right[n] end
    end
  else
    imdct(spec, time, 1024, 0, scratch)
    local left, right = LW[prev], LW[shape]
    if seq == 3 then
      for n = 1, 448 do time[n] = 0 end
      local sl = SW[prev]
      for n = 449, 576 do time[n] *= sl[n - 448] end
    else
      for n = 1, 1024 do time[n] *= left[n] end
    end
    if seq == 1 then
      local sr = SW[shape]
      for n = 1473, 1600 do time[n] *= sr[n - 1472 + 128] end
      for n = 1601, 2048 do time[n] = 0 end
    else
      for n = 1025, 2048 do time[n] *= right[n] end
    end
  end
  for n = 1, 1024 do
    out[n] = time[n] + overlap[n]
    overlap[n] = time[n + 1024]
  end
  ch.prevShape = shape
end

-- ---------------------------------------------------------------- frames
local function newChannel()
  return { q = table.create(1024, 0), spec = table.create(1024, 0), time = table.create(2048, 0), scratch = table.create(1024, 0),
    short = table.create(256, 0), overlap = table.create(1024, 0), out = table.create(1024, 0), prevShape = 0, ics = newIcs() }
end
-- one raw_data_block: SCE/CPE (and fill/data elements skipped) up to END
local function frame(dec)
  local rate, chans = dec.rate, dec.channels
  local used = 0
  while true do
    local id = bits(3)
    if id == 7 then break end
    if id == 0 or id == 3 then
      bits(4)
      used += 1
      local ch = chans[used] or chans[1]
      stream(ch.ics, false, rate, ch.q)
      dequantize(ch.ics, ch.q, ch.spec)
      tns(ch.ics, ch.spec, rate)
      filterbank(ch.ics, ch.spec, ch, ch.out)
    elseif id == 1 then
      bits(4)
      local a, b = chans[used + 1], chans[used + 2]
      used += 2
      if not (a and b) then error("aac: more channels than set up") end
      local common = bit1() == 1
      local msMask = 0
      local ms = dec.ms
      if common then
        icsInfo(a.ics, rate)
        -- (one window for both: the second channel's stream reads none of its own)
        local one, other = a.ics, b.ics
        other.seq, other.shape, other.maxSfb, other.numWindows, other.numGroups = one.seq, one.shape, one.maxSfb, one.numWindows, one.numGroups
        other.swb, other.numSwb = one.swb, one.numSwb
        for i = 1, one.numGroups do other.groupLen[i] = one.groupLen[i] end
        msMask = bits(2)
        if msMask == 1 then
          for g = 0, a.ics.numGroups - 1 do
            for sfb = 0, a.ics.maxSfb - 1 do ms[g * 64 + sfb] = bit1() end
          end
        end
      end
      stream(a.ics, common, rate, a.q)
      stream(b.ics, common, rate, b.q)
      dequantize(a.ics, a.q, a.spec)
      dequantize(b.ics, b.q, b.spec)
      -- mid/side, then intensity: right from left, by band
      if common then
        local ics, swb = b.ics, b.ics.swb
        local win = 0
        for g = 0, ics.numGroups - 1 do
          local glen = ics.groupLen[g + 1]
          for sfb = 0, ics.maxSfb - 1 do
            local key = g * 64 + sfb
            local book = ics.cb[key]
            local from, to = swb[sfb + 1], swb[sfb + 2]
            local msUsed = msMask == 2 or (msMask == 1 and ms[key] == 1)
            if book == 14 or book == 15 then
              local scale = 0.5 ^ (0.25 * ics.sf[key])
              local sign = (book == 15 and 1 or -1) * ((msMask == 1 and ms[key] == 1) and -1 or 1)
              for w = 0, glen - 1 do
                local base = (win + w) * 128
                for k = base + from + 1, base + to do b.spec[k] = a.spec[k] * scale * sign end
              end
            elseif msUsed and book ~= 13 and a.ics.cb[key] ~= 13 then
              for w = 0, glen - 1 do
                local base = (win + w) * 128
                for k = base + from + 1, base + to do
                  local m, s = a.spec[k], b.spec[k]
                  a.spec[k], b.spec[k] = m + s, m - s
                end
              end
            end
          end
          win += glen
        end
      end
      tns(a.ics, a.spec, rate)
      tns(b.ics, b.spec, rate)
      filterbank(a.ics, a.spec, a, a.out)
      filterbank(b.ics, b.spec, b, b.out)
    elseif id == 6 then
      local count = bits(4)
      if count == 15 then count += bits(8) - 1 end
      RP += count * 8
    elseif id == 4 then
      bits(4)
      local align = bit1() == 1
      local count = bits(8)
      if count == 255 then count += bits(8) end
      if align then RP = math.ceil(RP / 8) * 8 end
      RP += count * 8
    else
      error("aac: element " .. id .. " not handled")
    end
  end
  return used
end

-- ---------------------------------------------------------------- MP4 (fragmented): the setup and the frames
local function u32(s, i) return (string.unpack(">I4", s, i)) end
local function walk(s, from, to, each)
  local i = from
  while i + 7 <= to do
    local size = u32(s, i)
    local kind = string.sub(s, i + 4, i + 7)
    local head = 8
    if size == 1 then size = string.unpack(">I8", s, i + 8); head = 16 elseif size == 0 then size = to - i + 1 end
    if size < head then break end
    each(kind, i + head, i + size - 1, i)
    i += size
  end
end
local function descriptor(s, i)
  local tag = string.byte(s, i)
  local length = 0
  i += 1
  for _ = 1, 4 do
    local b = string.byte(s, i)
    i += 1
    length = length * 128 + band(b, 0x7F)
    if b < 0x80 then break end
  end
  return tag, length, i
end
-- the AudioSpecificConfig in the init segment's esds: object type, rate index, channels
function AAC.config(init)
  local found
  local function dig(kind, from, to)
    if found then return end
    if kind == "moov" or kind == "trak" or kind == "mdia" or kind == "minf" or kind == "stbl" then walk(init, from, to, dig)
    elseif kind == "stsd" then walk(init, from + 8, to, dig)
    elseif kind == "mp4a" then walk(init, from + 28, to, dig)
    elseif kind == "esds" then
      local i = from + 4
      local tag, length
      tag, length, i = descriptor(init, i)
      if tag == 3 then
        i += 2
        local flags = string.byte(init, i)
        i += 1
        if band(flags, 0x80) ~= 0 then i += 2 end
        if band(flags, 0x40) ~= 0 then i += 1 + string.byte(init, i) end
        if band(flags, 0x20) ~= 0 then i += 2 end
        tag, length, i = descriptor(init, i)
      end
      if tag == 4 then
        i += 13
        tag, length, i = descriptor(init, i)
      end
      if tag == 5 then
        local a, b = string.byte(init, i, i + 1)
        local object = rshift(a, 3)
        local rate = band(a, 7) * 2 + rshift(b, 7)
        local channels = band(rshift(b, 3), 15)
        found = { object = object, rate = rate, channels = channels }
      end
      local _ = length
    end
  end
  walk(init, 1, #init, dig)
  return found
end
-- every frame of one media segment (moof + mdat, any number of them): its bytes, in order
function AAC.frames(segment, out)
  out = out or {}
  local sizes = {}
  walk(segment, 1, #segment, function(kind, from, to)
    if kind == "moof" then
      table.clear(sizes)
      walk(segment, from, to, function(k2, f2, t2)
        if k2 ~= "traf" then return end
        local default = 0
        walk(segment, f2, t2, function(k3, f3)
          if k3 == "tfhd" then
            local flags = band(u32(segment, f3), 0xFFFFFF)
            local i = f3 + 8
            if band(flags, 0x01) ~= 0 then i += 8 end
            if band(flags, 0x02) ~= 0 then i += 4 end
            if band(flags, 0x08) ~= 0 then i += 4 end
            if band(flags, 0x10) ~= 0 then default = u32(segment, i) end
          elseif k3 == "trun" then
            local flags = band(u32(segment, f3), 0xFFFFFF)
            local count = u32(segment, f3 + 4)
            local i = f3 + 8
            if band(flags, 0x001) ~= 0 then i += 4 end
            if band(flags, 0x004) ~= 0 then i += 4 end
            for _ = 1, count do
              if band(flags, 0x100) ~= 0 then i += 4 end
              local size = default
              if band(flags, 0x200) ~= 0 then size = u32(segment, i); i += 4 end
              if band(flags, 0x400) ~= 0 then i += 4 end
              if band(flags, 0x800) ~= 0 then i += 4 end
              sizes[#sizes + 1] = size
            end
          end
        end)
      end)
    elseif kind == "mdat" then
      local at = from
      for _, size in ipairs(sizes) do
        if size > 0 and at + size - 1 <= to then out[#out + 1] = string.sub(segment, at, at + size - 1) end
        at += size
      end
    end
  end)
  return out
end

-- ---------------------------------------------------------------- a decoder, and WAV out
function AAC.decoder(config)
  prepare()
  seed = 1                             -- (the noise starts the same each time: the same song decodes the same)
  local channels = math.clamp(config.channels or 2, 1, 2)
  local dec = { rate = config.rate or 4, channels = {}, count = channels, ms = {} }
  for i = 1, channels do dec.channels[i] = newChannel() end
  dec.sampleRate = RATES[dec.rate] or 44100
  -- one frame's bytes -> true, each channel's 1024 samples in channel.out (silence on a frame that will not decode)
  function dec.decode(data)
    RB, RP = buffer.fromstring(data), 0
    local ok, why = pcall(frame, dec)
    if not ok then
      for _, ch in ipairs(dec.channels) do
        for n = 1, 1024 do ch.out[n] = ch.overlap[n] * 0; ch.overlap[n] = 0 end
      end
      dec.errors = (dec.errors or 0) + 1
      dec.lastError = why
    end
    return ok
  end
  return dec
end
-- a WAV file's header for `bytes` of 16-bit samples
local function wavHeader(rate, channels, bytes)
  return "RIFF" .. string.pack("<I4", 36 + bytes) .. "WAVEfmt " .. string.pack("<I4I2I2I4I4I2I2", 16, 1, channels, rate, rate * channels * 2, channels * 2, 16)
    .. "data" .. string.pack("<I4", bytes)
end
AAC.wavHeader = wavHeader
-- the frame just decoded, as 16-bit samples (interleaved), into `out` at byte `at`
local writei16 = buffer.writei16
local function putFrame(dec, out, at)
  local left = dec.channels[1].out
  if dec.count == 2 then
    local right = dec.channels[2].out
    for n = 1, 1024 do
      local l, r = left[n], right[n]
      l = l > 32767 and 32767 or (l < -32768 and -32768 or l)
      r = r > 32767 and 32767 or (r < -32768 and -32768 or r)
      writei16(out, at, l >= 0 and floor(l + 0.5) or -floor(-l + 0.5))
      writei16(out, at + 2, r >= 0 and floor(r + 0.5) or -floor(-r + 0.5))
      at += 4
    end
  else
    for n = 1, 1024 do
      local l = left[n]
      l = l > 32767 and 32767 or (l < -32768 and -32768 or l)
      writei16(out, at, l >= 0 and floor(l + 0.5) or -floor(-l + 0.5))
      at += 2
    end
  end
end
local function setup(init)
  local config = AAC.config(init)
  if not config then return nil, "no AAC setup in the stream" end
  if config.object ~= 2 and config.object ~= 5 and config.object ~= 29 then return nil, "not AAC-LC (object " .. tostring(config.object) .. ")" end
  return AAC.decoder(config)
end
-- init + segments -> a WAV file's bytes (16-bit). progress(fraction) now and then; yield() between batches.
function AAC.toWav(init, segments, progress, yield)
  local dec, why = setup(init)
  if not dec then return nil, why end
  local frames = {}
  for _, segment in ipairs(segments) do AAC.frames(segment, frames) end
  if #frames == 0 then return nil, "no frames in the stream" end
  local channels = dec.count
  local bytes = #frames * 1024 * channels * 2
  local out = buffer.create(44 + bytes)
  buffer.writestring(out, 0, wavHeader(dec.sampleRate, channels, bytes))
  local at = 44
  local started = os.clock()
  for index, data in ipairs(frames) do
    dec.decode(data)
    putFrame(dec, out, at)
    at += 1024 * channels * 2
    if yield and os.clock() - started > 0.012 then
      if progress then progress(index / #frames) end
      yield()
      started = os.clock()
    end
  end
  if progress then progress(1) end
  return buffer.tostring(out), nil, { frames = #frames, errors = dec.errors or 0, lastError = dec.lastError, rate = dec.sampleRate, channels = channels }
end

-- Decoded as it arrives, and handed over a piece at a time, so a song plays a few seconds after it
-- is asked for instead of after all of it is decoded. Each piece is `piece` seconds of WAV plus
-- `overlap` more: the start of the next one, for the player to cross into it without a gap.
--   opts.segment(i)  -> the i-th media segment's bytes, nil after the last (it may wait for a download)
--   opts.onPiece(index, wav, startSeconds, ownSeconds, fileSeconds, last)
--   opts.progress(decodedSeconds), opts.yield(), opts.cancelled() -> true to stop
--   opts.budget: seconds of work between yields (opts.first for the first piece, so it starts quickly)
--   opts.firstPiece: a shorter first piece (seconds), so the song starts sooner
-- -> true, nil, info | false, why
function AAC.stream(init, opts)
  local dec, why = setup(init)
  if not dec then return false, why end
  local channels, rate = dec.count, dec.sampleRate
  local frameBytes = 1024 * channels * 2
  local pieceFrames = math.max(8, floor((opts.piece or 12) * rate / 1024 + 0.5))
  local firstFrames = math.max(8, floor((opts.firstPiece or opts.piece or 12) * rate / 1024 + 0.5))
  local overlapFrames = math.max(1, math.ceil((opts.overlap or 0.06) * rate / 1024))
  local function ownFrames(index) return index == 1 and firstFrames or pieceFrames end
  local size = (math.max(pieceFrames, firstFrames) + overlapFrames) * frameBytes
  local function newPiece(index, first) return { index = index, first = first, frames = 0, buf = buffer.create(size) } end
  local current, following = newPiece(1, 0), nil
  local decoded, count = 0, 0
  local budget = opts.first or 0.03
  local started = os.clock()
  local yield = opts.yield or task.wait
  local function emit(piece, last)
    local bytes = piece.frames * frameBytes
    local wav = wavHeader(rate, channels, bytes) .. buffer.readstring(piece.buf, 0, bytes)
    piece.buf = nil
    count += 1
    local own = (last and piece.frames or ownFrames(piece.index)) * 1024 / rate
    opts.onPiece(piece.index, wav, piece.first * 1024 / rate, own, piece.frames * 1024 / rate, last)
    budget = opts.budget or 0.006
  end
  local i = 0
  local list = {}
  while true do
    i += 1
    local segment = opts.segment(i)
    if segment == nil then break end
    if opts.cancelled and opts.cancelled() then return false, "cancelled" end
    table.clear(list)
    AAC.frames(segment, list)
    for _, data in ipairs(list) do
      dec.decode(data)
      local slot = decoded - current.first
      local own = ownFrames(current.index)
      putFrame(dec, current.buf, slot * frameBytes)
      current.frames = slot + 1
      if slot >= own then
        -- (in the overlap: also the head of the next piece)
        following = following or newPiece(current.index + 1, current.first + own)
        buffer.copy(following.buf, (slot - own) * frameBytes, current.buf, slot * frameBytes, frameBytes)
        following.frames = slot - own + 1
      end
      decoded += 1
      if current.frames == own + overlapFrames then
        emit(current, false)
        current, following = following, nil
      end
      if os.clock() - started > budget then
        if opts.progress then opts.progress(decoded * 1024 / rate) end
        yield()
        if opts.cancelled and opts.cancelled() then return false, "cancelled" end
        started = os.clock()
      end
    end
  end
  if decoded == 0 then return false, "no frames in the stream" end
  if current.frames > 0 then emit(current, true) end
  if opts.progress then opts.progress(decoded * 1024 / rate) end
  return true, nil, { frames = decoded, errors = dec.errors or 0, lastError = dec.lastError, rate = rate, channels = channels, pieces = count,
    seconds = decoded * 1024 / rate }
end
return AAC
end

-- Chess (4.69): rules, adjustable AI and move grading, no UI
function __rvT1_1.chessEngine()
	local E = {}
	-- board[1..64], 1 = a8. White pieces 1..6 (P N B R Q K), black -1..-6
	local KNIGHT = { { -2, -1 }, { -2, 1 }, { -1, -2 }, { -1, 2 }, { 1, -2 }, { 1, 2 }, { 2, -1 }, { 2, 1 } }
	local DIAG = { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } }
	local LINE = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }
	local AROUND = { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 }, { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }

	function E.new()
		local b = table.create(64, 0)
		local back = { 4, 2, 3, 5, 6, 3, 2, 4 }
		for c = 1, 8 do
			b[c], b[8 + c], b[48 + c], b[56 + c] = -back[c], -1, 1, back[c]
		end
		-- castle bits: 1 white short, 2 white long, 4 black short, 8 black long
		return { b = b, turn = 1, castle = 15, ep = 0, half = 0 }
	end

	local function attacked(b, sq, by)
		local r, c = (sq - 1) // 8, (sq - 1) % 8
		local pr = r + by -- a white pawn attacks upward, so it sits one row below
		if pr >= 0 and pr < 8 then
			if c > 0 and b[pr * 8 + c] == by then return true end
			if c < 7 and b[pr * 8 + c + 2] == by then return true end
		end
		for _, d in ipairs(KNIGHT) do
			local y, x = r + d[1], c + d[2]
			if y >= 0 and y < 8 and x >= 0 and x < 8 and b[y * 8 + x + 1] == 2 * by then return true end
		end
		for _, d in ipairs(AROUND) do
			local y, x = r + d[1], c + d[2]
			if y >= 0 and y < 8 and x >= 0 and x < 8 and b[y * 8 + x + 1] == 6 * by then return true end
		end
		for pass = 1, 2 do
			local dirs, kind = pass == 1 and DIAG or LINE, pass == 1 and 3 or 4
			for _, d in ipairs(dirs) do
				local y, x = r + d[1], c + d[2]
				while y >= 0 and y < 8 and x >= 0 and x < 8 do
					local p = b[y * 8 + x + 1]
					if p ~= 0 then
						if p == kind * by or p == 5 * by then return true end
						break
					end
					y += d[1]
					x += d[2]
				end
			end
		end
		return false
	end

	function E.inCheck(s, side)
		side = side or s.turn
		for i = 1, 64 do
			if s.b[i] == 6 * side then return attacked(s.b, i, -side) end
		end
		return false
	end

	local function pseudo(s, only)
		local b, side, out = s.b, s.turn, {}
		local function add(from, to, flag)
			out[#out + 1] = { from = from, to = to, flag = flag }
		end
		local function pawnAdd(from, to, y, flag)
			if y == 0 or y == 7 then
				for _, p in ipairs({ 5, 4, 3, 2 }) do out[#out + 1] = { from = from, to = to, promo = p } end
			else
				add(from, to, flag)
			end
		end
		for i = only or 1, only or 64 do
			local p = b[i]
			if p * side > 0 then
				local kind, r, c = p * side, (i - 1) // 8, (i - 1) % 8
				if kind == 1 then
					local y = r - side
					if y >= 0 and y < 8 then
						local one = y * 8 + c + 1
						if b[one] == 0 then
							pawnAdd(i, one, y)
							if r == (side == 1 and 6 or 1) and b[one - side * 8] == 0 then add(i, one - side * 8, "double") end
						end
						for _, dx in ipairs({ -1, 1 }) do
							local x = c + dx
							if x >= 0 and x < 8 then
								local to = y * 8 + x + 1
								if b[to] * side < 0 then pawnAdd(i, to, y)
								elseif to == s.ep then add(i, to, "ep") end
							end
						end
					end
				elseif kind == 2 or kind == 6 then
					for _, d in ipairs(kind == 2 and KNIGHT or AROUND) do
						local y, x = r + d[1], c + d[2]
						if y >= 0 and y < 8 and x >= 0 and x < 8 and b[y * 8 + x + 1] * side <= 0 then add(i, y * 8 + x + 1) end
					end
					if kind == 6 then
						local home = side == 1 and 61 or 5
						local short, long = side == 1 and 1 or 4, side == 1 and 2 or 8
						if i == home and not attacked(b, home, -side) then
							if bit32.band(s.castle, short) ~= 0 and b[home + 1] == 0 and b[home + 2] == 0 and b[home + 3] == 4 * side
								and not attacked(b, home + 1, -side) and not attacked(b, home + 2, -side) then add(i, home + 2, "short") end
							if bit32.band(s.castle, long) ~= 0 and b[home - 1] == 0 and b[home - 2] == 0 and b[home - 3] == 0 and b[home - 4] == 4 * side
								and not attacked(b, home - 1, -side) and not attacked(b, home - 2, -side) then add(i, home - 2, "long") end
						end
					end
				else
					local dirs = kind == 3 and DIAG or (kind == 4 and LINE or AROUND)
					for _, d in ipairs(dirs) do
						local y, x = r + d[1], c + d[2]
						while y >= 0 and y < 8 and x >= 0 and x < 8 do
							local to = y * 8 + x + 1
							if b[to] * side > 0 then break end
							add(i, to)
							if b[to] ~= 0 then break end
							y += d[1]
							x += d[2]
						end
					end
				end
			end
		end
		return out
	end

	-- rights lost when a king or rook square is touched
	local LOSE = { [61] = 3, [64] = 1, [57] = 2, [5] = 12, [8] = 4, [1] = 8 }

	function E.apply(s, m)
		local b = table.clone(s.b)
		local p, side = b[m.from], s.turn
		local taken = b[m.to]
		b[m.to], b[m.from] = p, 0
		if m.flag == "ep" then taken = b[m.to + side * 8] b[m.to + side * 8] = 0
		elseif m.flag == "short" then b[m.to - 1], b[m.to + 1] = b[m.to + 1], 0
		elseif m.flag == "long" then b[m.to + 1], b[m.to - 2] = b[m.to - 2], 0 end
		if m.promo then b[m.to] = m.promo * side end
		local castle = bit32.band(s.castle, bit32.bnot((LOSE[m.from] or 0)), bit32.bnot((LOSE[m.to] or 0)))
		return {
			b = b, turn = -side, castle = castle,
			ep = m.flag == "double" and (m.from - side * 8) or 0,
			half = (taken ~= 0 or p == side) and 0 or s.half + 1,
		}, taken
	end

	-- legal moves (all, or only from one square)
	function E.moves(s, only)
		local out = {}
		for _, m in ipairs(pseudo(s, only)) do
			local n = E.apply(s, m)
			if not E.inCheck(n, s.turn) then out[#out + 1] = m end
		end
		return out
	end

	function E.key(s)
		return table.concat(s.b, ",") .. "/" .. s.turn .. "/" .. s.castle .. "/" .. s.ep
	end

	-- nil while the game goes on, else "mate" / "stalemate" / "fifty" / "material"
	function E.result(s)
		if #E.moves(s) == 0 then return E.inCheck(s) and "mate" or "stalemate" end
		if s.half >= 100 then return "fifty" end
		local minor = 0
		for i = 1, 64 do
			local k = math.abs(s.b[i])
			if k == 1 or k == 4 or k == 5 then return nil end
			if k == 2 or k == 3 then minor += 1 end
		end
		return minor <= 1 and "material" or nil
	end

	local VALUE = { 100, 320, 330, 500, 900, 0 }
	local function evaluate(s)
		local score = 0
		for i = 1, 64 do
			local p = s.b[i]
			if p ~= 0 then
				local side, k = p > 0 and 1 or -1, math.abs(p)
				local r, c = (i - 1) // 8, (i - 1) % 8
				local mid = 3.5 - math.max(math.abs(r - 3.5), math.abs(c - 3.5))
				local forward = side == 1 and (7 - r) or r
				local bonus = 0
				if k == 1 then bonus = forward * 6 + mid * 4
				elseif k == 2 or k == 3 then bonus = mid * 10 - (forward == 0 and 15 or 0)
				elseif k == 4 then bonus = forward == 6 and 20 or 0
				elseif k == 5 then bonus = mid * 3
				else bonus = -mid * 12 - forward * 4 end
				score += side * (VALUE[k] + bonus)
			end
		end
		return score * s.turn
	end

	-- captures first, so alpha-beta cuts early
	local function order(s, list)
		local b = s.b
		for _, m in ipairs(list) do
			local t = math.abs(b[m.to])
			m.w = (t > 0 and VALUE[t] * 10 - VALUE[math.abs(b[m.from])] or 0) + (m.promo == 5 and 800 or 0)
		end
		table.sort(list, function(a, z) return a.w > z.w end)
		return list
	end

	-- depth 1..3; yield() is called often so the game never freezes
	function E.best(s, depth, yield, random)
		local function quiesce(st, alpha, beta, left)
			local stand = evaluate(st)
			if stand >= beta or left == 0 then return stand end
			alpha = math.max(alpha, stand)
			for _, m in ipairs(order(st, pseudo(st))) do
				if st.b[m.to] ~= 0 then
					local n = E.apply(st, m)
					if not E.inCheck(n, st.turn) then
						local v = -quiesce(n, -beta, -alpha, left - 1)
						if v >= beta then return v end
						alpha = math.max(alpha, v)
					end
				end
			end
			return alpha
		end
		local function search(st, d, alpha, beta, ply)
			if d == 0 then return quiesce(st, alpha, beta, 4) end
			if yield then yield() end
			local any = false
			for _, m in ipairs(order(st, pseudo(st))) do
				local n = E.apply(st, m)
				if not E.inCheck(n, st.turn) then
					any = true
					local v = -search(n, d - 1, -beta, -alpha, ply + 1)
					if v >= beta then return v end
					alpha = math.max(alpha, v)
				end
			end
			if not any then return E.inCheck(st) and (-100000 + ply) or 0 end
			return alpha
		end
		local best, score = nil, -math.huge
		for _, m in ipairs(order(s, E.moves(s))) do
			local v = -search(E.apply(s, m), depth - 1, -math.huge, -(score - (random or 0)), 1)
			if random and random > 0 then v += math.random(-random, random) end
			if v > score then best, score = m, v end
		end
		return best, score
	end

	-- every legal move with its score, best first (used by game review and weak levels)
	function E.rank(s, depth, yield)
		local out = {}
		for _, m in ipairs(order(s, E.moves(s))) do
			local v = -E.search(E.apply(s, m), depth - 1, yield)
			out[#out + 1] = { m = m, v = v }
		end
		table.sort(out, function(a, z) return a.v > z.v end)
		return out
	end
	-- score of a position for the side to move
	function E.search(s, depth, yield)
		local function quiesce(st, alpha, beta, left)
			local stand = evaluate(st)
			if stand >= beta or left == 0 then return stand end
			alpha = math.max(alpha, stand)
			for _, m in ipairs(order(st, pseudo(st))) do
				if st.b[m.to] ~= 0 then
					local n = E.apply(st, m)
					if not E.inCheck(n, st.turn) then
						local v = -quiesce(n, -beta, -alpha, left - 1)
						if v >= beta then return v end
						alpha = math.max(alpha, v)
					end
				end
			end
			return alpha
		end
		local function go(st, d, alpha, beta, ply)
			if d == 0 then
				if E.inCheck(st) and #E.moves(st) == 0 then return -100000 + ply end
				return quiesce(st, alpha, beta, 4)
			end
			if yield then yield() end
			local any = false
			for _, m in ipairs(order(st, pseudo(st))) do
				local n = E.apply(st, m)
				if not E.inCheck(n, st.turn) then
					any = true
					local v = -go(n, d - 1, -beta, -alpha, ply + 1)
					if v >= beta then return v end
					alpha = math.max(alpha, v)
				end
			end
			if not any then return E.inCheck(st) and (-100000 + ply) or 0 end
			return alpha
		end
		return go(s, depth, -math.huge, math.huge, 1)
	end

	-- common opening moves, as from-to squares
	local BOOK = {
		"e2e4 e7e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6 e1g1 f8e7",
		"e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 c2c3 g8f6 d2d3 d7d6",
		"e2e4 e7e5 g1f3 b8c6 d2d4 e5d4 f3d4 g8f6",
		"e2e4 e7e5 g1f3 g8f6 f3e5 d7d6 e5f3 f6e4",
		"e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6",
		"e2e4 c7c5 g1f3 b8c6 d2d4 c5d4 f3d4 g8f6 b1c3",
		"e2e4 e7e6 d2d4 d7d5 b1c3 g8f6 c1g5",
		"e2e4 c7c6 d2d4 d7d5 b1c3 d5e4 c3e4 c8f5",
		"e2e4 d7d5 e4d5 d8d5 b1c3 d5a5",
		"d2d4 d7d5 c2c4 e7e6 b1c3 g8f6 c1g5 f8e7",
		"d2d4 d7d5 c2c4 c7c6 g1f3 g8f6 b1c3 d5c4",
		"d2d4 d7d5 c1f4 g8f6 e2e3 c7c5 c2c3",
		"d2d4 g8f6 c2c4 g7g6 b1c3 f8g7 e2e4 d7d6 g1f3 e8g8",
		"d2d4 g8f6 c2c4 e7e6 b1c3 f8b4 e2e3",
		"c2c4 e7e5 b1c3 g8f6 g1f3 b8c6",
		"g1f3 d7d5 g2g3 g8f6 f1g2",
	}
	function E.square(i) return string.char(97 + (i - 1) % 8) .. (8 - (i - 1) // 8) end
	function E.inBook(moves)
		local line = table.concat(moves, " ")
		for _, b in ipairs(BOOK) do
			if b == line or b:sub(1, #line + 1) == line .. " " then return true end
		end
		return false
	end

	local WORTH = { 1, 3, 3, 5, 9, 100 }
	-- label one move. before = position, ranked = E.rank(before), book = still in the openings
	function E.grade(before, move, ranked, book)
		local best, second = ranked[1], ranked[2]
		local mine
		for _, r in ipairs(ranked) do
			if r.m.from == move.from and r.m.to == move.to and r.m.promo == move.promo then mine = r end
		end
		if not mine then return nil end
		local function cap(v) return math.clamp(v, -2000, 2000) end
		local loss = math.max(cap(best.v) - cap(mine.v), 0)
		local tag
		if book then tag = "book" loss = 0
		elseif loss <= 10 then
			local after = E.apply(before, move)
			local piece = math.abs(before.b[move.from])
			local got = before.b[move.to] ~= 0 and WORTH[math.abs(before.b[move.to])] or 0
			local taken = false
			for _, m in ipairs(E.moves(after)) do if m.to == move.to then taken = true end end
			if taken and piece > 1 and piece < 6 and WORTH[piece] - got >= 2 and mine.v > -50 and mine.v < 900 then tag = "brilliant"
			elseif second and cap(best.v) - cap(second.v) >= 150 and before.b[move.to] == 0 then tag = "great"
			else tag = "best" end
		elseif loss <= 30 then tag = "excellent"
		elseif loss <= 70 then tag = "good"
		elseif best.v >= 250 and mine.v < 80 and mine.v > -120 then tag = "miss"
		elseif loss <= 150 then tag = "inaccuracy"
		elseif loss <= 300 then tag = "mistake"
		else tag = "blunder" end
		return tag, loss, best.m
	end

	-- approximate strength setting (not a rating measured against people)
	function E.strength(elo)
		elo = math.clamp(elo, 300, 2000)
		return {
			depth = elo < 700 and 1 or (elo < 1500 and 2 or 3),
			noise = math.floor(math.max(1700 - elo, 0) / 6),
			slip = math.max(950 - elo, 0) / 1000,
		}
	end
	function E.pick(s, elo, yield, rnd)
		rnd = rnd or math.random
		local st = E.strength(elo)
		if rnd() < st.slip then
			local all = E.moves(s)
			return all[math.clamp(math.floor(rnd() * #all) + 1, 1, #all)]
		end
		return (E.best(s, st.depth, yield, st.noise))
	end
	return E
end

-- piece silhouettes on a 100 x 100 square: "c" circle {x, y, r}, "r" box {x, y, w, h, corner}, "d" diamond {x, y, side}
__rvT1_1.chessShapes = {
	[1] = { { "c", 50, 34, 14 }, { "r", 38, 46, 24, 9, 4 }, { "r", 41, 52, 18, 24, 6 }, { "r", 27, 74, 46, 12, 5 } },
	[2] = { { "r", 36, 24, 30, 26, 12 }, { "r", 22, 38, 30, 17, 8 }, { "d", 55, 23, 14 }, { "r", 44, 44, 22, 32, 8 }, { "r", 24, 74, 52, 12, 5 } },
	[3] = { { "c", 50, 17, 6 }, { "d", 50, 35, 24 }, { "c", 50, 46, 15 }, { "r", 37, 56, 26, 9, 4 }, { "r", 42, 62, 16, 14, 4 }, { "r", 27, 74, 46, 12, 5 } },
	[4] = { { "r", 27, 20, 11, 17, 2 }, { "r", 44, 20, 12, 17, 2 }, { "r", 62, 20, 11, 17, 2 }, { "r", 27, 33, 46, 12, 3 }, { "r", 34, 43, 32, 33, 3 }, { "r", 23, 74, 54, 12, 5 } },
	[5] = { { "c", 24, 26, 7 }, { "c", 50, 19, 8 }, { "c", 76, 26, 7 }, { "d", 31, 43, 18 }, { "d", 50, 39, 21 }, { "d", 69, 43, 18 }, { "r", 31, 44, 38, 18, 6 }, { "r", 37, 60, 26, 16, 4 }, { "r", 24, 74, 52, 12, 5 } },
	[6] = { { "r", 45, 8, 10, 28, 2 }, { "r", 36, 14, 28, 9, 2 }, { "c", 35, 48, 15 }, { "c", 65, 48, 15 }, { "r", 33, 42, 34, 22, 8 }, { "r", 37, 60, 26, 16, 4 }, { "r", 24, 74, 52, 12, 5 } },
}

function __rvT1_1.chessPage(pg, H)
	local E, SHAPES = __rvT1_1.chessEngine(), __rvT1_1.chessShapes
	local mk, corner = H.mk, H.corner
	local RGB = Color3.fromRGB
	local LIGHT, DARK, PICK, LAST, CHECK = RGB(234, 221, 196), RGB(91, 126, 116), RGB(247, 190, 80), RGB(190, 196, 112), RGB(222, 92, 84)
	local LOOK = { [1] = { fill = RGB(250, 246, 234), line = RGB(38, 40, 46) }, [-1] = { fill = RGB(38, 42, 52), line = RGB(238, 232, 214) } }
	local TAGS = {
		brilliant = { "Brilliant", RGB(38, 194, 176), "!!" }, great = { "Great", RGB(86, 138, 214), "!" },
		best = { "Best", RGB(122, 178, 72), nil, "star" }, excellent = { "Excellent", RGB(140, 186, 74), nil, "thumbs-up" },
		good = { "Good", RGB(112, 148, 108), nil, "check" }, book = { "Book", RGB(176, 136, 98), nil, "book-open" },
		inaccuracy = { "Inaccuracy", RGB(236, 190, 60), "?!" }, miss = { "Miss", RGB(232, 108, 90), nil, "x" },
		mistake = { "Mistake", RGB(232, 142, 52), "?" }, blunder = { "Blunder", RGB(208, 58, 52), "??" },
	}
	local ORDER = { "brilliant", "great", "best", "excellent", "good", "book", "inaccuracy", "miss", "mistake", "blunder" }
	local s, past, keys, picked, targets, last, over, thinking
	local gen, vsAI, elo, mine = 0, true, 800, 1
	local view -- ply being looked at while stepping back, nil = live position
	local KINDS = { [1] = "Pawn", [2] = "Knight", [3] = "Bishop", [4] = "Rook", [5] = "Queen", [6] = "King" }
	local moveList, moveScroll, pickBox
	local function autoPiece() return (H.auto and H.auto()) or 0 end
	local review -- { at, list, moves } while the game is being looked through
	local premove, analyzing, recId, drag
	local lastDrag = 0
	local syncUI, renderLog = function() end, function() end
	local PRE = RGB(108, 148, 222)
	local function stopThink()
		gen += 1
		thinking, analyzing, premove, view = false, false, nil, nil
		if pickBox then pickBox:Destroy() pickBox = nil end
	end

	local custom, free, editing, brush = false, false, false, 1
	-- piece art: one sheet (6 x 2, 128 px), drawn shapes if the executor cannot load files
	local SHEET = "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"
	local art
	do
		local gca = getcustomasset or getsynasset
		if writefile and gca then
			local ok, id = pcall(function()
				local map, out, buf, bits = {}, {}, 0, 0
				local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
				for i = 1, 64 do map[abc:byte(i)] = i - 1 end
				for i = 1, #SHEET do
					local v = map[SHEET:byte(i)]
					if v then
						buf, bits = (buf * 64 + v) % 16777216, bits + 6
						if bits >= 8 then bits -= 8 out[#out + 1] = string.char((buf // 2 ^ bits) % 256) end
					end
				end
				if makefolder then pcall(makefolder, "RenVersal") end
				writefile("RenVersal/chess_v2.png", table.concat(out))
				return gca("RenVersal/chess_v2.png")
			end)
			art = ok and id or nil
		end
	end
	local root = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, pg)
	local board = mk("Frame", { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(240, 240), BackgroundTransparency = 1, ClipsDescendants = true }, root)
	corner(board, 10)
	local panel = mk("ScrollingFrame", { Position = UDim2.fromOffset(250, 0), Size = UDim2.new(1, -250, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, root)
	mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, panel)
	moveScroll = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 244), Size = UDim2.fromOffset(240, 40), BackgroundColor3 = RGB(20, 23, 30), BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, root)
	corner(moveScroll, 8)
	moveList = mk("TextLabel", { Position = UDim2.fromOffset(8, 3), Size = UDim2.new(1, -16, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "Moves appear here", Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = RGB(190, 198, 210), TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, moveScroll)
	local function fit()
		local w, h = root.AbsoluteSize.X, root.AbsoluteSize.Y
		if w < 50 or h < 50 then return end
		if w >= h + 100 or w >= 420 then
			-- board on the left, as tall as it can be; settings take the rest
			local side = math.floor(math.clamp(math.min(h - 44, w - 176), 128, 900) / 8) * 8
			board.Size = UDim2.fromOffset(side, side)
			moveScroll.Position, moveScroll.Size = UDim2.fromOffset(0, side + 4), UDim2.fromOffset(side, 40)
			panel.Position = UDim2.fromOffset(side + 8, 0)
			panel.Size = UDim2.new(1, -(side + 8), 1, 0)
		else
			local side = math.floor(math.clamp(math.min(w, h - 180), 160, 900) / 8) * 8
			board.Size = UDim2.fromOffset(side, side)
			moveScroll.Position, moveScroll.Size = UDim2.fromOffset(0, side + 4), UDim2.fromOffset(side, 40)
			panel.Position = UDim2.fromOffset(0, side + 50)
			panel.Size = UDim2.new(1, 0, 1, -(side + 50))
		end
