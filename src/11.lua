					local drag, moved, sp0, pos0, dInp = false, false, nil, nil, nil
					f.InputBegan:Connect(function(input)
						if isPress(input) then drag, moved, dInp = true, false, input sp0, pos0 = Vector2.new(input.Position.X, input.Position.Y), f.Position end
					end)
					bind(UserInputService.InputEnded, function(input)
						if drag and isPress(input) and (input.UserInputType ~= Enum.UserInputType.Touch or input == dInp) then
							drag = false
							if moved then
								local hh = hkOf(a.id)
								hh.x, hh.y = f.Position.X.Offset, f.Position.Y.Offset
								saveSoon()
							else
								click()
								run(a)
							end
						end
					end)
					bind(UserInputService.InputChanged, function(input)
						if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or (input.UserInputType == Enum.UserInputType.Touch and input == dInp)) then
							local d = Vector2.new(input.Position.X, input.Position.Y) - sp0
							if d.Magnitude > 8 then moved = true end
							if moved then f.Position = UDim2.fromOffset(pos0.X.Offset + d.X, pos0.Y.Offset + d.Y) end
						end
					end)
					m = { f = f, dot = dot, st = st }
					minis[a.id] = m
				elseif not h.mini and m then
					pcall(function() m.f:Destroy() end)
					minis[a.id] = nil
					m = nil
				end
				if m then
					local on = a.get and a.get() or false
					if a.get then
						m.dot.BackgroundColor3 = on and ACCG or DIM
						m.st.Transparency = on and 0 or 0.35
					else
						m.dot.BackgroundColor3 = TXT
					end
				end
			end
		end
		syncs[#syncs + 1] = refreshMinis
		U.ACTS, U.ACT_BY, U.hkOf, U.keyOf, U.refreshMinis = ACTS, ACT_BY, hkOf, keyOf, refreshMinis
		task.spawn(function()
			while alive() and gui and gui.Parent do
				pcall(refreshMinis)
				task.wait(0.4)
			end
		end)

		-- ---------- halaman Settings > Hotkeys ----------
		local kbWait
		U.kbStart = function(id) kbWait = id syncAll() task.delay(8, function() if kbWait == id then kbWait = nil syncAll() end end) end
		U.kbBusy = function() return kbWait ~= nil or (U.kbSwallow ~= nil and os.clock() - U.kbSwallow < 0.25) end
		do
			local p = subs["Hotkey"]
			if p then
				lab(p, "HOTKEYS & MINI UI (PC: press key / Mobile: mini UI)", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 1
				local hint = lab(p, "Click a hotkey button then press a keyboard key. Backspace = remove hotkey, Esc = cancel. 'Small UI' shows a tiny draggable button (tap = run / ON-OFF), so it works without a keyboard.", 10, Enum.Font.Gotham, DIM, nil, UDim2.new(1, 0, 0, 40))
				hint.LayoutOrder = 2
				hint.TextWrapped = true
				hint.TextYAlignment = Enum.TextYAlignment.Top
				for i, a in ipairs(ACTS) do
					local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = SURF, LayoutOrder = 10 + i }, p)
					corner(f, 10)
					lab(f, a.label, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(0.38, 0, 1, 0))
					local kb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(104, 26), BackgroundColor3 = SURF2, Text = "", Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, f)
					corner(kb, 8)
					local mb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -120, 0.5, 0), Size = UDim2.fromOffset(88, 26), BackgroundColor3 = SURF2, Text = "", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, f)
					corner(mb, 8)
					local function show()
						local w = (kbWait == a.id)
						kb.Text = w and "Press a key..." or (keyShow(keyOf(a)) or "\u{2014}")
						kb.BackgroundColor3 = w and C3(214, 150, 40) or SURF2
						kb.TextColor3 = w and INK or TXT
						local on = hkOf(a.id).mini == true
						mb.Text = on and "Mini UI: ON" or "Mini UI: OFF"
						mb.BackgroundColor3 = on and ACCG or SURF2
						mb.TextColor3 = on and INK or DIM
					end
					syncs[#syncs + 1] = show
					show()
					kb.MouseButton1Click:Connect(function()
						click()
						kbWait = a.id
						syncAll()
						task.delay(8, function() if kbWait == a.id then kbWait = nil syncAll() end end)
					end)
					mb.MouseButton1Click:Connect(function()
						click()
						local h = hkOf(a.id)
						h.mini = not h.mini
						saveSoon()
						syncAll()
						refreshMinis()
					end)
				end
				local cb = mk("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = "Command list (;help)", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 100 }, p)
				corner(cb, 10)
				cb.MouseButton1Click:Connect(function() click() if U.openCmdList then U.openCmdList() end end)
			end
		end
		bind(UserInputService.InputBegan, function(input)
			if not kbWait or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			local id, kc = kbWait, input.KeyCode
			kbWait = nil
			U.kbSwallow = os.clock()
			if kc == Enum.KeyCode.Escape then
				-- batal
			elseif kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete then
				hkOf(id).key = "-"
			elseif kc ~= Enum.KeyCode.Unknown then
				hkOf(id).key = kc.Name
			end
			syncAll()
			saveSoon()
			for k in pairs(minis) do pcall(function() minis[k].f:Destroy() end) minis[k] = nil end
			refreshMinis()
			local a = ACT_BY[id]
			U.quiet("Hotkey " .. (a and a.label or id) .. ": " .. tostring(keyShow(keyOf(a)) or "\u{2014}"))
		end)
		bind(UserInputService.InputBegan, function(input, processed)
			if processed or kbWait or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if UserInputService:GetFocusedTextBox() then return end
			if U.kbBusy and U.kbBusy() then return end
			for _, a in ipairs(ACTS) do
				local k = keyOf(a)
				if k and input.KeyCode.Name == k then
					run(a)
					return
				end
			end
		end)

		-- ---------- command bar ----------
		function U.openDex()
			local ls = loadstring or (getgenv and getgenv().loadstring)
			if not ls then U.note("Executor has no loadstring") return end
			task.spawn(function()
				local urls = {
					"https://raw.githubusercontent.com/infyiff/backup/main/dex.lua",
					"https://raw.githubusercontent.com/Babyhamsta/RBLX_Scripts/main/Universal/BypassedDarkDexV3.lua",
					"https://raw.githubusercontent.com/LorekeeperZinnia/Dex/master/main.lua",
				}
				for _, u in ipairs(urls) do
					local ok, src = pcall(function() return __rvT1_1.get(u) end)
					if ok and type(src) == "string" and #src > 200 then
						local fn = ls(src)
						if fn then
							local okR = pcall(fn)
							if okR then U.note("Dex opened") return end
						end
					end
				end
				U.note("Could not load Dex (blocked or offline)")
			end)
		end
		local CMDS = {}
		U.CMDS = CMDS
		local function addCmd(name, usage, desc, fn, alias)
			local c = { name = name, usage = usage, desc = desc, fn = fn }
			CMDS[#CMDS + 1] = c
			CMDS[name] = c
			for _, al in ipairs(alias or {}) do CMDS[al] = c end
		end
		local function toggleCmd(label, get, set)
			return function(args)
				local want = onoff(args[1])
				if want == nil then want = not get() end
				set(want)
				syncAll()
				say2(label .. ": " .. (want and "ON" or "OFF"))
			end
		end
		addCmd("help", ";help", "command list", function()
			local names = {}
			for _, c in ipairs(CMDS) do names[#names + 1] = c.name end
			say2("Command: " .. table.concat(names, ", ") .. " (type ;name)")
		end, { "cmds", "?" })
		addCmd("fly", ";fly [on/off|speed]", "fly (number = speed)", function(args)
			local n = tonumber(args[1])
			if n then state.flySpeed = math.clamp(n, 1, 500) saveSoon() U.setFly(true) syncAll() say2("Fly: ON speed " .. state.flySpeed) return end
			local want = onoff(args[1])
			if want == nil then want = not state.fly end
			U.setFly(want) syncAll() say2("Fly: " .. (want and "ON" or "OFF"))
		end)
		local function clickFlingCmd(kind, label)
			return toggleCmd(label, function() return U.clickFlingState and U.clickFlingState(kind) end, function(v) if U.setClickFling then U.setClickFling(kind, v) end end)
		end
		addCmd("clicktofling", ";clicktofling [on/off]", "tap a player to fling them", clickFlingCmd("body", "Click to fling"), { "ctf" })
		addCmd("clicktoflingtools", ";clicktoflingtools [on/off]", "tap a player to fling them with a tool or gear", clickFlingCmd("tool", "Click to fling (tools)"), { "ctft", "clicktoflingtool", "clicktoflinggears" })
		addCmd("unclicktofling", ";unclicktofling", "turn off click to fling", function() if U.setClickFling then U.setClickFling("body", false) U.setClickFling("tool", false) end say2("Click to fling: OFF") end)
		-- ===== 5.20 extras: invis v2, god, tool commands, tab opener =====
		do
			local function hostGui(name, order)
				local g = Instance.new("ScreenGui")
				g.Name, g.ResetOnSpawn, g.DisplayOrder = name, false, order
				local parent
				pcall(function() parent = gethui() end)
				if typeof(parent) ~= "Instance" then parent = game:GetService("CoreGui") end
				if not pcall(function() g.Parent = parent end) or not g.Parent then g.Parent = player:WaitForChild("PlayerGui") end
				return g
			end
			local function humOf()
				local ch = player.Character
				return ch and ch:FindFirstChildOfClass("Humanoid"), ch
			end

			-- ---------- invisible v2: real body drops out of sight between physics and render ----------
			local iv = { on = false, conns = {}, ghosts = {}, faded = {}, n = 0 }
			local function ivFade(ch, on)
				if on then
					for _, d in ipairs(ch:GetDescendants()) do
						if (d:IsA("BasePart") or d:IsA("Decal")) and d.Transparency == 0 then
							iv.faded[d] = d.Transparency
							d.Transparency = 0.5
						end
					end
				else
					for d, t in pairs(iv.faded) do pcall(function() d.Transparency = t end) end
					iv.faded = {}
				end
			end
			local function ivDropGhost(orig)
				local g = iv.ghosts[orig]
				if g then iv.ghosts[orig] = nil iv.n -= 1 pcall(function() g:Destroy() end) end
			end
			-- StreamingEnabled games unload the map around the hidden body: keep a local copy until it streams back
			local function ivKeepMap()
				if not workspace.StreamingEnabled then return end
				local fold = Instance.new("Folder")
				fold.Name = "rvKeepMap"
				fold.Parent = workspace.CurrentCamera
				iv.fold = fold
				iv.conns[#iv.conns + 1] = workspace.DescendantRemoving:Connect(function(p)
					if not iv.on or iv.n >= 1500 or iv.ghosts[p] or not p:IsA("BasePart") or not p.Anchored or p.Transparency >= 1 then return end
					local home = iv.home
					if not home or (p.Position - home).Magnitude > 350 + p.Size.Magnitude then return end
					local ok, copy = pcall(function() local a = p.Archivable p.Archivable = true local c = p:Clone() p.Archivable = a return c end)
					if not ok or not copy then return end
					iv.ghosts[p] = copy
					iv.n += 1
					copy.Parent = fold
				end)
				iv.conns[#iv.conns + 1] = workspace.DescendantAdded:Connect(ivDropGhost)
				task.spawn(function()
					while iv.on and iv.fold == fold do
						if iv.home then pcall(function() player:RequestStreamAroundAsync(iv.home) end) end
						task.wait(1.5)
					end
				end)
			end
			local function ivStop()
				iv.on = false
				for _, c in ipairs(iv.conns) do pcall(function() c:Disconnect() end) end
				iv.conns = {}
				if iv.fold then pcall(function() iv.fold:Destroy() end) iv.fold = nil end
				iv.ghosts, iv.n, iv.home = {}, 0, nil
				local hum, ch = humOf()
				if hum then hum.CameraOffset = Vector3.zero end
				if ch then ivFade(ch, false) end
			end
			local function ivStart()
				local hum, ch = humOf()
				if not (hum and ch and ch:FindFirstChild("HumanoidRootPart")) then return false end
				iv.on = true
				ivFade(ch, true)
				ivKeepMap()
				local busy = false
				iv.conns[#iv.conns + 1] = RunService.Heartbeat:Connect(function()
					if busy or not iv.on then return end
					local h, c = humOf()
					local root = c and c:FindFirstChild("HumanoidRootPart")
					if not (h and root) or h.Health <= 0 then return end
					busy = true
					local real = root.CFrame
					local off = h.CameraOffset
					iv.home = real.Position
					local hidden = real * CFrame.new(0, -200000, 0)
					root.CFrame = hidden
					h.CameraOffset = hidden:ToObjectSpace(CFrame.new(real.Position)).Position
					RunService.RenderStepped:Wait()
					if root.Parent then root.CFrame = real end
					h.CameraOffset = off
					busy = false
				end)
				return true
			end
			local invBtn
			local function ivPaint()
				if not invBtn then return end
				invBtn.Text = iv.on and "INVIS ON" or "INVIS OFF"
				invBtn.BackgroundColor3 = iv.on and Color3.fromRGB(242, 242, 245) or Color3.fromRGB(16, 16, 19)
				invBtn.TextColor3 = iv.on and Color3.fromRGB(10, 10, 12) or Color3.fromRGB(242, 242, 245)
			end
			function U.invis2State() return iv.on end
			function U.invis2(on)
				if on and not iv.on then
					if not ivStart() then say2("Invis v2: character is not ready") return false end
				elseif not on and iv.on then
					ivStop()
				end
				ivPaint()
				return true
			end
			function U.invis2Button(show)
				if not show then
					if invBtn then invBtn.Parent:Destroy() invBtn = nil end
					return
				end
				if invBtn then return end
				local g = hostGui("RVInvis", 58)
				local b = Instance.new("TextButton")
				b.AnchorPoint, b.Position, b.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), UDim2.fromOffset(104, 32)
				b.Font, b.TextSize, b.AutoButtonColor, b.BorderSizePixel = Enum.Font.GothamBold, 12, false, 0
				b.Parent = g
				Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
				local s = Instance.new("UIStroke")
				s.Color, s.Transparency, s.ApplyStrokeMode = Color3.fromRGB(255, 255, 255), 0.6, Enum.ApplyStrokeMode.Border
				s.Parent = b
				local drag, from, start, moved
				b.InputBegan:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag, from, start, moved = i, i.Position, b.Position, false end
				end)
				b.InputEnded:Connect(function(i) if i == drag then drag = nil end end)
				bind(UserInputService.InputChanged, function(i)
					if not drag or not (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then return end
					local d = i.Position - from
					if math.abs(d.X) + math.abs(d.Y) > 10 then moved = true end
					if moved then b.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y) end
				end)
				b.MouseButton1Click:Connect(function()
					if moved then moved = false return end
					U.invis2(not iv.on)
				end)
				invBtn = b
				ivPaint()
			end
			bind(player.CharacterAdded, function()
				if iv.on then ivStop() ivPaint() say2("Invis v2 turned off (respawned)") end
			end)

			-- ---------- god: the server counts you dead once, so it cannot kill you again ----------
			local god = { on = false }
			local function keepAlive(hum)
				if god.conn then god.conn:Disconnect() end
				god.conn = RunService.Heartbeat:Connect(function()
					if not god.on or not hum.Parent then return end
					pcall(function()
						hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
						if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
						if hum:GetState() == Enum.HumanoidStateType.Dead then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
					end)
				end)
			end
			function U.godState() return god.on end
			function U.god(on)
				local hum, ch = humOf()
				if not on then
					if not god.on then return end
					god.on = false
					if god.conn then god.conn:Disconnect() god.conn = nil end
					if type(replicatesignal) == "function" and god.perm then pcall(replicatesignal, player.Kill) end
					if hum then pcall(function() hum.BreakJointsOnDeath = true hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) hum.Health = 0 hum:ChangeState(Enum.HumanoidStateType.Dead) end) end
					say2("God: OFF")
					return
				end
				if god.on then return end
				if not hum then say2("God: character is not ready") return end
				god.on, god.perm = true, false
				pcall(function() hum.BreakJointsOnDeath = false hum.RequiresNeck = false end)
				task.spawn(function()
					if type(replicatesignal) == "function" then
						local ok = pcall(replicatesignal, player.ConnectDiedSignalBackend)
						if ok then
							local wait = (Players.RespawnTime or 5) + 0.2
							say2("God: wait " .. math.ceil(wait) .. "s, do not reset")
							task.wait(wait)
							if not god.on or player.Character ~= ch then return end
							pcall(function()
								hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
								hum:ChangeState(Enum.HumanoidStateType.Dead)
								hum.Health = 0
							end)
							task.wait(0.25)
							god.perm = true
							pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) hum.Health = hum.MaxHealth hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
						end
					end
					if not god.on then return end
					keepAlive(hum)
					say2(god.perm and "God: ON (server death used up)" or "God: ON (local only, your executor has no replicatesignal)")
				end)
			end
			bind(player.CharacterAdded, function()
				if god.on then
					god.on = false
					if god.conn then god.conn:Disconnect() god.conn = nil end
					say2("God turned off (respawned)")
				end
			end)

			-- ---------- tool helpers ----------
			local boxes = { on = false, list = {} }
			local function boxClear()
				for _, b in pairs(boxes.list) do pcall(function() b:Destroy() end) end
				boxes.list = {}
				if boxes.gui then boxes.gui:Destroy() boxes.gui = nil end
			end
			function U.toolBoxes(on)
				boxes.on = on and true or false
				boxes.run = (boxes.run or 0) + 1
				boxClear()
				if not boxes.on then return end
				boxes.gui = hostGui("RVToolBoxes", 5)
				local my = boxes.run
				task.spawn(function()
					while boxes.on and boxes.run == my and alive() do
						for _, p in ipairs(Players:GetPlayers()) do
							local tool = p ~= player and p.Character and p.Character:FindFirstChildWhichIsA("Tool")
							local handle = tool and tool:FindFirstChild("Handle")
							local b = boxes.list[p]
							if handle then
								if not b then
									b = Instance.new("SelectionBox")
									b.Color3, b.SurfaceColor3 = Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)
									b.LineThickness, b.SurfaceTransparency = 0.05, 0.8
									b.Parent = boxes.gui
									boxes.list[p] = b
								end
								b.Adornee = handle
							elseif b then
								b:Destroy()
								boxes.list[p] = nil
							end
						end
						for p, b in pairs(boxes.list) do
							if not p.Parent then b:Destroy() boxes.list[p] = nil end
						end
						task.wait(0.25)
					end
				end)
			end
			local grab = { on = false }
			local function take(o)
				local hum = humOf()
				if hum and o:IsA("BackpackItem") and o:FindFirstChild("Handle") then pcall(function() hum:EquipTool(o) end) end
			end
			function U.grabTools(on)
				grab.on = on and true or false
				if grab.conn then grab.conn:Disconnect() grab.conn = nil end
				if not grab.on then return end
				for _, o in ipairs(workspace:GetChildren()) do take(o) end
				grab.conn = workspace.ChildAdded:Connect(function(o) task.wait() take(o) end)
			end
			local auto = { drop = false, swing = false }
			local function autoLoop(kind, gap, act)
				auto[kind .. "Run"] = (auto[kind .. "Run"] or 0) + 1
				local my = auto[kind .. "Run"]
				if not auto[kind] then return end
				task.spawn(function()
					while auto[kind] and auto[kind .. "Run"] == my and alive() do
						local _, ch = humOf()
						local tool = ch and ch:FindFirstChildWhichIsA("Tool")
						if tool then pcall(act, tool) end
						task.wait(gap)
					end
				end)
			end
			local notifOn = false
			local function watchDeath(p, ch)
				local hum = ch:WaitForChild("Humanoid", 5)
				if not hum then return end
				hum.Died:Connect(function()
					if not notifOn then return end
					local tag = hum:FindFirstChild("creator")
					local v = tag and tag.Value
					if typeof(v) == "Instance" and v:IsA("Model") then v = Players:GetPlayerFromCharacter(v) end
					local who = (typeof(v) == "Instance" and v:IsA("Player") and v.DisplayName) or (type(v) == "string" and v ~= "" and v) or nil
					local name = p == player and "You" or p.DisplayName
					say2(name .. (who and (" got killed by " .. who) or " died"))
				end)
			end
			local hooked = false
			local function hookDeaths()
				if hooked then return end
				hooked = true
				local function hook(p)
					if p.Character then task.spawn(watchDeath, p, p.Character) end
					bind(p.CharacterAdded, function(c) watchDeath(p, c) end)
				end
				for _, p in ipairs(Players:GetPlayers()) do hook(p) end
				bind(Players.PlayerAdded, hook)
			end

			local function flag(cmd, usage, desc, label, get, set, alias)
				addCmd(cmd, usage, desc, toggleCmd(label, get, set), alias)
			end
			flag("invisv2", ";invisv2 [on/off]", "invisible v2, tools still work", "Invis v2", function() return iv.on end, function(v) U.invis2Button(true) U.invis2(v) end, { "inv2" })
			addCmd("uninvisv2", ";uninvisv2", "turn invis v2 off and hide its button", function() U.invis2(false) U.invis2Button(false) say2("Invis v2: OFF") end, { "uninv2" })
			addCmd("god", ";god", "god mode (server death used once)", function() U.god(true) end, { "godmode" })
			addCmd("ungod", ";ungod", "turn god off and respawn", function() U.god(false) end, { "ungodmode" })
			flag("showtoolshitbox", ";showtoolshitbox [on/off]", "box around tools other players hold", "Tool hitbox", function() return boxes.on end, function(v) U.toolBoxes(v) end, { "toolhitbox", "showtoolhitbox", "sth" })
			flag("grabtools", ";grabtools [on/off]", "equip every dropped tool", "Grab tools", function() return grab.on end, function(v) U.grabTools(v) end, { "gt", "autograbtools" })
			addCmd("ungrabtools", ";ungrabtools", "stop grabbing tools", function() U.grabTools(false) say2("Grab tools: OFF") end, { "nograbtools", "unautograbtools" })
			flag("autodrop", ";autodrop [on/off]", "drop the held tool again and again", "Auto drop", function() return auto.drop end, function(v) auto.drop = v autoLoop("drop", 0.3, function(t) if t.CanBeDropped then t.Parent = workspace end end) end)
			flag("autoswing", ";autoswing [on/off]", "use the held tool again and again", "Auto swing", function() return auto.swing end, function(v) auto.swing = v autoLoop("swing", 0.1, function(t) t:Activate() end) end)
			flag("killnotif", ";killnotif [on/off]", "tell you who died and who did it", "Kill notif", function() return notifOn end, function(v) notifOn = v if v then hookDeaths() end end)
			addCmd("locate", ";locate <name>", "highlight one player", function(a)
				local list = U.matchPlayers and U.matchPlayers(table.concat(a, " ")) or {}
				if #a == 0 or not list[1] then say2("Usage: ;locate name") return end
				U.hlSet(list[1], true)
				say2("Locating " .. list[1].DisplayName)
			end)
			addCmd("unlocate", ";unlocate [name]", "remove locate highlight", function(a)
				local q = table.concat(a, " ")
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= player and (q == "" or (U.matchPlayers and table.find(U.matchPlayers(q), p))) then U.hlSet(p, false) end
				end
				say2("Locate: OFF")
			end)
			addCmd("bugtools", ";bugtools", "load the Bug Tools panel (third party)", function()
				task.spawn(function()
					local ok, err = pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/Nfhdfu/y/refs/heads/main/y"))() end)
					if not ok then say2("Bug Tools failed: " .. tostring(err):sub(1, 60)) end
				end)
				say2("Loading Bug Tools...")
			end)
			addCmd("open", ";open <tab name>", "open a tab or a tool", function(a)
				local q = table.concat(a, " "):lower():gsub("[^%w]", "")
				if q == "" then say2("Usage: ;open tools, ;open fling, ;open music") return end
				local win = U.win
				local function pick(list, name)
					local partial
					for _, it in ipairs(list) do
						local n = name(it):lower():gsub("[^%w]", "")
						if n == q then return it end
						if not partial and n:sub(1, #q) == q then partial = it end
					end
					return partial
				end
				local tab = win and pick(win.tabs or {}, function(t) return t.name end)
				if tab then pcall(function() win:Open() end) tab:Select() return end
				local tool = U.toolNames and pick(U.toolNames, function(n) return n end)
				if tool and U.showTool then U.showTool(tool) return end
				say2("Tab not found: " .. table.concat(a, " "))
			end, { "tab" })
		end
		addCmd("dex", ";dex", "open Dex explorer", function() U.openDex() say2("Opening Dex...") end)
		addCmd("flymode", ";flymode [name|number]", "fly mode (Classic, Smooth, CFrame, Superman, Hover, Glide, Rocket, Ghost)", function(args)
			local a = tostring(args and args[1] or ""):lower()
			local L = U.FLY_MODES
			local n = tonumber(a)
			if not n then for i, m in ipairs(L) do if m:lower() == a then n = i end end end
			if not n then state.flyMode = (state.flyMode or 1) % #L + 1 else state.flyMode = math.clamp(math.floor(n), 1, #L) end
			saveSoon()
			if state.fly then U.setFly(true) end
			syncAll()
			say2("Fly mode: " .. L[state.flyMode])
		end)
		addCmd("unfly", ";unfly", "turn off fly", function() U.setFly(false) syncAll() say2("Fly: OFF") end)
		addCmd("noclip", ";noclip [on/off]", "go through objects", toggleCmd("Noclip", function() return state.noclip end, function(v) U.setNoclip(v) end), { "nc" })
		addCmd("esp", ";esp [on/off]", "Player ESP", toggleCmd("ESP", function() return state.esp end, function(v) U.setEsp(v) end))
		addCmd("fullbright", ";fullbright [on/off]", "full brightness", toggleCmd("Fullbright", function() return state.fullbright end, function(v) U.setFullbright(v) end), { "fb" })
		addCmd("shader", ";shader [on/off]", "shaders", toggleCmd("Shader", function() return state.shader end, function(v) U.setShader(v) end))
		addCmd("music", ";music [on/off]", "music", toggleCmd("Music", function() return state.music end, function(v) state.music = v applyMusic() end))
		addCmd("speed", ";speed <number>", "walk speed", function(args)
			local n = tonumber(args[1])
			if not n then say2("Usage: ;speed 50") return end
			state.moveOn, state.walk = true, math.clamp(math.floor(n), 8, 200)
			saveSoon()
			syncAll()
			say2("Speed: " .. state.walk)
		end)
		addCmd("jump", ";jump <number>", "jump height", function(args)
			local n = tonumber(args[1])
			if not n then say2("Usage: ;jump 100") return end
			state.moveOn, state.jump = true, math.clamp(math.floor(n), 20, 300)
			saveSoon()
			syncAll()
			say2("Jump: " .. state.jump)
		end)
		addCmd("effect", ";effect \"name\"", "select & test kill effect", function(args)
			local q = table.concat(args, " ")
			local e = findEffect(q)
			if not e then say2("Effect not found: " .. q) return end
			state.selected = e.name
			refresh()
			saveSoon()
			say2("Effect: " .. e.name)
			testEffect()
		end, { "fx" })
		addCmd("test", ";test", "test selected effect", function() testEffect() end)
		addCmd("aura", ";aura <name|off>", "pasang aura", function(args)
			local q = table.concat(args, " "):lower()
			if q == "" or q == "off" then U.ccatStopAura() say2("Aura: OFF") return end
			for _, a in ipairs(U.ccatAuras or {}) do
				if a.key:lower() == q or a.name:lower():find(q, 1, true) then
					U.ccatSetAura(a.key)
					say2("Aura: " .. a.name)
					return
				end
			end
			say2("Aura not found: " .. q)
		end)
		addCmd("highlight", ";highlight <name|all|off>", "highlight player", function(args)
			local q = tostring(args[1] or ""):lower()
			if q == "all" then U.hlAll(true) say2("Highlight: all") return end
			if q == "off" or q == "" then U.hlAll(false) say2("Highlight: OFF") return end
			local pl = findPlayer(q)
			if not pl then say2("Player not found: " .. q) return end
			U.hlSet(pl, not U.hlIs(pl))
			say2("Highlight " .. pl.DisplayName .. ": " .. (U.hlIs(pl) and "ON" or "OFF"))
		end, { "hl" })
		addCmd("tp", ";tp <name>", "teleport to player", function(args)
			local pl = findPlayer(args[1])
			if not pl then say2("Player not found") return end
			say2(U.tpTo(pl.UserId, 0, 4) and ("TP ke " .. pl.DisplayName) or "TP failed (character not ready)")
		end)
		addCmd("hop", ";hop", "pindah server", function() if U.hop then pcall(U.hop) end end)
		addCmd("rejoin", ";rejoin", "rejoin this server", function() run(ACT_BY.RJ) end, { "rj" })
		-- sound: everything here changes only what you hear
		local pvol, pgroup, pold, pLoop = {}, {}, setmetatable({}, { __mode = "k" }), false
		local function applyPlayer(pl)
			local level = pvol[pl.UserId]
			if level == nil then return end
			local g = pgroup[pl.UserId]
			if not g or not g.Parent then
				g = Instance.new("SoundGroup")
				g.Name = "rvPlayerVolume"
				g.Parent = game:GetService("SoundService")
				pgroup[pl.UserId] = g
			end
			g.Volume = level
			local ch = pl.Character
			if ch then
				for _, d in ipairs(ch:GetDescendants()) do
					if d:IsA("Sound") and d.SoundGroup ~= g then
						if pold[d] == nil then pold[d] = d.SoundGroup or false end
						d.SoundGroup = g
					end
				end
			end
			local mic = pl:FindFirstChildOfClass("AudioDeviceInput")
			if mic then pcall(function() mic.Volume = level end) end
			pcall(function() game:GetService("VoiceChatInternal"):SubscribePause(pl.UserId, level <= 0) end)
		end
		local function setPlayer(who, level)
			local me = game:GetService("Players").LocalPlayer
			local list = {}
			if who == "all" or who == "others" then
				for _, p in ipairs(game:GetService("Players"):GetPlayers()) do if p ~= me then list[#list + 1] = p end end
			else
				local p = who ~= "" and findPlayer(who) or nil
				if p and p ~= me then list[1] = p end
			end
			if #list == 0 then say2("Player not found") return end
			for _, p in ipairs(list) do
				pvol[p.UserId] = level
				applyPlayer(p)
			end
			local name = #list == 1 and list[1].DisplayName or (#list .. " players")
			say2(level <= 0 and ("Muted " .. name) or (name .. " volume " .. math.floor(level * 100) .. "%"))
			if pLoop then return end
			pLoop = true
			task.spawn(function()
				while alive() and next(pvol) do
					task.wait(1)
					for _, p in ipairs(game:GetService("Players"):GetPlayers()) do pcall(applyPlayer, p) end
				end
				pLoop = false
			end)
		end
		local function gameSound(vol, mute)
			if not __rvT1_1.gameSound then say2("Open the Music tab first") return end
			local v, m = __rvT1_1.gameSound(vol, mute)
			say2(m and "Game muted" or ("Game volume " .. v .. "%"))
		end
		addCmd("mute", ";mute <name|all|game>", "mute a player or the game", function(args)
			local who = tostring(args[1] or ""):lower()
			if who == "game" then gameSound(nil, true) else setPlayer(who, 0) end
		end)
		addCmd("unmute", ";unmute <name|all|game>", "hear a player or the game again", function(args)
			local who = tostring(args[1] or ""):lower()
			if who == "game" then gameSound(nil, false) else setPlayer(who, 1) end
		end)
		addCmd("antigameplaypaused", ";antigameplaypaused [on/off]", "hide the gameplay paused screen", function(args)
			local want = onoff(args[1])
			if want == nil then want = state.antiPause == false end
			state.antiPause = want
			if U.saveSoon then pcall(U.saveSoon) end
			__rvT1_1.antiPause(want)
			say2("Anti gameplay paused: " .. (want and "on" or "off"))
		end, { "antipause" })
		addCmd("mutegame", ";mutegame [on/off]", "mute all game sounds", function(args)
			local want = onoff(args[1])
			if want == nil then want = not (__rvT1_1.gameSound and select(2, __rvT1_1.gameSound())) end
			gameSound(nil, want)
		end)
		addCmd("gamevol", ";gamevol <0-100>", "game volume", function(args)
			local n = tonumber(args[1])
			if not n then say2("Usage: ;gamevol 40") return end
			gameSound(math.clamp(math.floor(n), 0, 100))
		end, { "gv" })
		addCmd("playervol", ";playervol <name|all> <0-100>", "one player's volume", function(args)
			local n = tonumber(args[2])
			if not n then say2("Usage: ;playervol name 30") return end
			setPlayer(tostring(args[1] or ""):lower(), math.clamp(n, 0, 100) / 100)
		end, { "pv" })
		addCmd("ui", ";ui", "open/close script", function() setOpen(not holder.Visible) end)
		addCmd("search", ";search", "search features", function() if U.openSearch then U.openSearch(true) end end)
		local function parse(line)
			local out = {}
			local i = 1
			while i <= #line do
				local c = line:sub(i, i)
				if c:match("%s") then
					i += 1
				elseif c == '"' then
					local j = line:find('"', i + 1, true) or (#line + 1)
					out[#out + 1] = line:sub(i + 1, j - 1)
					i = j + 1
				else
					local j = line:find("%s", i) or (#line + 1)
					out[#out + 1] = line:sub(i, j - 1)
					i = j
				end
			end
			return out
		end
		-- ---------- 5.04 command fixes ----------
		do
			local function force(name, usage, desc, fn, aliases)
				local old = CMDS[name]
				local c = { name = name, usage = usage, desc = desc, fn = fn }
				if old and old.name == name then
					for i, v in ipairs(CMDS) do if v == old then CMDS[i] = c break end end
				else
					CMDS[#CMDS + 1] = c
				end
				CMDS[name] = c
				for _, al in ipairs(aliases or {}) do CMDS[al] = c end
			end
			local function want(a, now)
				local v = tostring(a[1] or ""):lower()
				if v == "on" then return true elseif v == "off" then return false end
				return not now
			end
			local function openTab(tabName)
				local win = U.win
				if not win then return say2("Open the hub first") end
				for _, t in ipairs(win.tabs or {}) do
					if t.name == tabName then pcall(function() win:Open() end) t:Select() return end
				end
				say2("Tab not found: " .. tabName)
			end

			function U.matchPlayers(q)
				q = tostring(q or ""):lower():gsub("^@", "")
				local found = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= player then
						local n, d = p.Name:lower(), p.DisplayName:lower()
						local rank = (q == "" and 3) or ((n == q or d == q) and 1) or ((n:sub(1, #q) == q or d:sub(1, #q) == q) and 2)
							or ((n:find(q, 1, true) or d:find(q, 1, true)) and 3)
						if rank then found[#found + 1] = { p = p, rank = rank, key = d } end
					end
				end
				table.sort(found, function(a, b) if a.rank ~= b.rank then return a.rank < b.rank end return a.key < b.key end)
				local out = {}
				for i, f in ipairs(found) do out[i] = f.p end
				return out
			end
			force("tp", ";tp <name>", "teleport to player", function(a)
				local q = table.concat(a, " ")
				if q == "" then return say2("Type a name after tp") end
				local p = U.matchPlayers(q)[1]
				if not p then return say2("No player matches " .. q) end
				local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if not (me and tr) then return say2(p.DisplayName .. " has no character yet") end
				local h = player.Character:FindFirstChildOfClass("Humanoid")
				if h and h.SeatPart then h.Sit = false task.wait(0.1) end
				me.CFrame = tr.CFrame + Vector3.new(3, 1, 0)
			end, { "to", "goto" })

			force("unlockmouse", ";unlockmouse [on/off]", "free the cursor even if the game locks it", function(a)
				local on = want(a, U.cursorHeld("cmd"))
				U.cursorFree("cmd", on)
				say2("Mouse unlock: " .. (on and "ON" or "OFF"))
			end, { "unlockcursor", "freemouse", "mouse", "cursorunlock" })
			force("lockmouse", ";lockmouse", "give the cursor back to the game", function()
				U.cursorFree("cmd", false)
				say2("Mouse unlock: OFF")
			end, { "relockmouse" })

			local function third(on)
				U.setThirdPerson(on)
				saveSoon()
				if U.syncAll then U.syncAll() end
				say2("Third person: " .. (on and "ON" or "OFF"))
			end
			force("forcethirdperson", ";forcethirdperson [on/off]", "third person only; zoom in and out is still free and remembered", function(a)
				local on = want(a, U.tpForce)
				U.setThirdPerson(on, on)
				saveSoon()
				if U.syncAll then U.syncAll() end
				say2("Force third person: " .. (on and "ON" or "OFF"))
			end, { "ftp3", "forcetp3" })
			force("thirdperson", ";thirdperson [on/off]", "allow zooming out, first person still works", function(a) third(want(a, state.thirdPerson)) end, { "thirdp", "3rd", "unlockcam", "unlockcamera" })
			force("unthirdperson", ";unthirdperson", "stop forcing third person", function() third(false) end, { "ununlockcam", "uuc" })
			force("firstperson", ";firstperson", "lock the camera to first person", function()
				U.setThirdPerson(false)
				player.CameraMode = Enum.CameraMode.LockFirstPerson
				say2("First person")
			end, { "firstp", "fp" })

			force("espproximity", ";espproximity [on/off]", "show every proximity prompt through walls", function(a)
				local on = want(a, state.ppEsp)
				if not U.ppEspSet then say2("Proximity ESP is not ready yet") return end
				U.ppEspSet(on)
				say2("Proximity ESP: " .. (on and "ON (Take and Ignore on each label)" or "OFF"))
			end, { "proxesp", "esppp" })
			force("unespproximity", ";unespproximity", "turn proximity ESP off", function() if U.ppEspSet then U.ppEspSet(false) end say2("Proximity ESP: OFF") end, { "unesppoximity", "unproxesp" })

			force("touchfling", ";touchfling [on/off|studs]", "fling whoever touches you", function(a)
				local power = tonumber(a[1])
				local on = power and power > 0 or (not power and want(a, U.tfOn))
				U.touchFling(on, power or U.tfStuds or 100)
				say2("Touch fling: " .. (on and ("ON, power " .. U.tfStuds) or "OFF"))
			end, { "tf" })
			force("untouchfling", ";untouchfling", "stop touch fling", function() U.touchFling(false) say2("Touch fling: OFF") end, { "utf", "noflingtouch" })

			force("unnoclip", ";unnoclip", "restore collision", function() U.setNoclip(false) syncAll() say2("Noclip: OFF") end, { "unc", "clip" })
			force("unesp", ";unesp", "turn player ESP off", function() U.setEsp(false) syncAll() say2("ESP: OFF") end, { "unwh", "noesp" })
			force("infjump", ";infjump [on/off]", "jump in mid air", function(a) local on = want(a, state.infJump) U.setInfJump(on) syncAll() say2("Infinite jump: " .. (on and "ON" or "OFF")) end, { "ij", "infinitejump" })
			force("shaders", ";shaders [on/off]", "shaders", function(a) local on = want(a, state.shader) U.setShader(on) syncAll() say2("Shader: " .. (on and "ON" or "OFF")) end, { "sh2" })
			force("friends", ";friends", "open the Players tab", function() openTab("Players") end, { "fr" })
			force("aimbot", ";aimbot", "open the Aim tab", function() openTab("Aim") end, { "aim" })
			force("player", ";player", "open the Music tab", function() openTab("Music") end, { "miniplayer", "mp" })
			local function music(fn)
				return function()
					local P = __rvT1_1.rvMusic
					if not P then return say2("Music is still loading") end
					fn(P)
				end
			end
			force("pausemusic", ";pausemusic", "pause the song", music(function(P) if P.state == "playing" then P.toggle() else say2("Nothing is playing") end end), { "pause", "stopmusic" })
			force("playmusic", ";playmusic", "resume the song", music(function(P) if P.state ~= "playing" then P.toggle() end end), { "resume", "resumemusic" })
			force("nextsong", ";nextsong", "next song", music(function(P) P.next() end), { "skip", "skipsong" })
			force("prevsong", ";prevsong", "previous song", music(function(P) P.previous() end), { "previoussong" })
			force("musictest", ";musictest", "find out why music does not play", function() task.spawn(U.musicTest) end)

			-- answers to these commands show even while everything is muted
			local function tell(text)
				__rvT1_1.coreNotify({ Title = "Notifications", Text = text, Duration = 6, rvKeep = true })
			end
			local function mute(which, on, what)
				return function(a)
					local name = table.concat(a, " "):lower():gsub("^%s+", ""):gsub("%s+$", "")
					if name == "" then return tell("These mute RenVersal's own popups, only for you. Use last, all, or a name from ;notiflist") end
					if name == "last" then
						name = (__rvT1_1.seenNotes or {})[1]
						if not name then return tell("No notification has shown yet") end
					end
					local t = type(state[which]) == "table" and state[which] or {}
					if on then t[name] = true elseif name == "all" then t = {} else t[name] = nil end
					state[which] = t
					saveSoon()
					tell(what .. (on and " muted: " or " unmuted: ") .. name)
				end
			end
			force("mutenotif", ";mutenotif <name|last|all>", "hide RenVersal popups", mute("muteNotif", true, "Notifications"))
			force("unmutenotif", ";unmutenotif <name|all>", "show them again", mute("muteNotif", false, "Notifications"))
			force("mutesoundnotif", ";mutesoundnotif <name|last|all>", "keep the popup but no sound", mute("muteSound", true, "Sounds"))
			force("unmutesoundnotif", ";unmutesoundnotif <name|all>", "play the sound again", mute("muteSound", false, "Sounds"))
			force("notiflist", ";notiflist", "names you can mute", function()
				local function list(t)
					local out = {}
					for name in pairs(type(t) == "table" and t or {}) do out[#out + 1] = name end
					table.sort(out)
					return #out > 0 and table.concat(out, ", ") or "none"
				end
				local shown = table.concat(__rvT1_1.seenNotes or {}, ", ")
				tell("Script popups so far: " .. (shown ~= "" and shown or "none") .. ". Use last or all too.")
				tell("Muted popups: " .. list(state.muteNotif) .. ". Muted sounds: " .. list(state.muteSound))
			end)

			-- these only opened panels that are not part of RenVersal, so they are left out
			U.deadCmds = {}
			for w in ("vcbooster findfriendgroups reanim vcbypasser vcb vcb2 char copyavatar player miniplayer mp shmost shlowest facebang facebang2 bang bang2 unfacebang unbang zip superfly sfly sflymode unsuperfly usfly nosuperfly stationarywalk swalk statwalk fakelag lag unfakelag ulag nolag reanim rewind unrewind urw asseat as unasseat uas asseat2 as2 unasseat2 uas2 timestop ts untimestop radar minimap unradar nominimap raknet rkd unraknet urk nord infbaseplate ibp ugc automate autoif animbundle ab anims unaimbot unaim noaim uninvisible uinv uninv invisible inv newchat clearchat chats chathistory"):gmatch("%S+") do
				U.deadCmds[w] = true
			end
		end

		function U.runCmd(line)
			if not alive() then return false end
			line = tostring(line or ""):gsub("^%s+", "")
			local pf = state.cmdPrefix
			if type(pf) ~= "string" or pf == "" then pf = ";" end
			local f1 = line:sub(1, 1)
			if f1 ~= "" and pf:find(f1, 1, true) then line = line:sub(2) end
			line = line:gsub("^%s+", "")
			if line == "" then return false end
			local parts = parse(line)
			local name = table.remove(parts, 1):lower()
			-- "antifling forever" saves it for every execute, "antifling forever off" removes it
			local n = #parts
			if n >= 2 and parts[n - 1]:lower() == "forever" and parts[n]:lower() == "off" then
				table.remove(parts) table.remove(parts)
				return U.setForever(name, parts, false)
			elseif n >= 1 and parts[n]:lower() == "forever" then
				table.remove(parts)
				if not U.setForever(name, parts, true) then return false end
				local c0 = CMDS[name] or (U.cmdResolve and U.cmdResolve(name))
				if #parts == 0 and c0 and c0.usage:find("[on/off", 1, true) then parts = { "on" } end
			end
			local c = CMDS[name] or (U.cmdResolve and U.cmdResolve(name))
			if not c then
				if U.iyRun and U.iyRun(name, parts) then return true end
				say2("Unknown command: " .. name .. " (;help / ;iy " .. name .. ")")
				return false
			end
			local ok, err = pcall(c.fn, parts)
			if not ok then say2("Error: " .. tostring(err):sub(1, 80)) end
			return ok
		end
		pcall(function()
			player.Chatted:Connect(function(msg)
				local pf = state.cmdPrefix
				if type(pf) ~= "string" or pf == "" then pf = ";" end
				if type(msg) == "string" and msg ~= "" and pf:find(msg:sub(1, 1), 1, true) then U.runCmd(msg) end
			end)
		end)

-- ===================== NOVOLINE COMMAND LIBRARY (ported; modules are compiled one by one in the background) =====================
do
	local NVSRC = {}
	NVSRC[#NVSRC + 1] = { "m043_Q", [===[
return function(env)
  local _isMobile = env._isMobile
  local _mv = env._mv
  local _nvL = env._nvL
  local createInstance = env.createInstance
  local getRootPart = env.getRootPart
  local runService = env.runService
  local userInputService = env.userInputService
  local function restoreFlyHumanoid(h, root)
    if h then
      pcall(function()
        h.PlatformStand = false
        h.Sit = false
        h.AutoRotate = true
        h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
        h:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
        h:SetStateEnabled(Enum.HumanoidStateType.Running, true)
        h:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
        h:ChangeState(Enum.HumanoidStateType.GettingUp)
      end)
      task.defer(function()
        if not h or not h.Parent then
          return
        end
        pcall(function()
          if h.PlatformStand then
            h.PlatformStand = false
          end
          local st = h:GetState()
          if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll then
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
          end
        end)
      end)
    end
    if root then
      pcall(function()
        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
      end)
    end
    pcall(function()
      local cam = workspace.CurrentCamera
      if cam then
        cam.CameraType = Enum.CameraType.Custom
      end
    end)
  end
  local function destroyNamedFlyMovers(root)
    if not root then
      return
    end
    pcall(function()
      local vel = root:FindFirstChild("_nvFlyVel")
      local gyro = root:FindFirstChild("_nvFlyGyro")
      if vel then
        vel:Destroy()
      end
      if gyro then
        gyro:Destroy()
      end
    end)
  end
  _nvL.setFlySpeed = function(v)
    _mv.iyflyspeed = v
    if _G._flySlider and _G._flySlider.setValue then
      _G._flySlider.setValue(v)
    end
    if _mv._flyControl then
      if _mv._flyControl.F ~= 0 then
        _mv._flyControl.F = v
      end
      if _mv._flyControl.B ~= 0 then
        _mv._flyControl.B = -v
      end
      if _mv._flyControl.L ~= 0 then
        _mv._flyControl.L = -v
      end
      if _mv._flyControl.R ~= 0 then
        _mv._flyControl.R = v
      end
      if _mv._flyControl.Q ~= 0 then
        _mv._flyControl.Q = v * 2
      end
      if _mv._flyControl.E ~= 0 then
        _mv._flyControl.E = -v * 2
      end
    end
  end
  _nvL.sFLY = function(vfly)
    if _isMobile then
      _nvL.mobilefly(vfly)
      return
    end
    local char = _nvL.lp.Character or _nvL.lp.CharacterAdded:Wait()
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then
      repeat
        task.wait()
      until char:FindFirstChildOfClass("Humanoid")
      humanoid = char:FindFirstChildOfClass("Humanoid")
    end
    if _mv.flyKeyDown or _mv.flyKeyUp then
      _mv.flyKeyDown:Disconnect()
      _mv.flyKeyUp:Disconnect()
    end
    local T = getRootPart(char)
    destroyNamedFlyMovers(T)
    local CONTROL = { F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 }
    _mv._flyControl = CONTROL
    local SPEED = 0
    local function FLY()
      _mv.FLYING = true
      local BG = createInstance("BodyGyro")
      local BV = createInstance("BodyVelocity")
      BG.Name = "_nvFlyGyro"
      BV.Name = "_nvFlyVel"
      BG.P = 9e4
      BG.Parent = T
      BV.Parent = T
      BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
      BG.CFrame = T.CFrame
      BV.Velocity = Vector3.new(0, 0, 0)
      BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
      local smoothVel = Vector3.new(0, 0, 0)
      pcall(function()
        humanoid.Sit = false
        humanoid.AutoRotate = false
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
        humanoid.PlatformStand = true
      end)
      pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
          cam.CameraType = Enum.CameraType.Custom
        end
      end)
      task.spawn(function()
        repeat
          local dt = task.wait()
          if not _mv.FLYING then
            break
          end
          local camera = workspace.CurrentCamera
          if not camera or not BV.Parent then
            break
          end
          if not T or not T.Parent then
            T = getRootPart(_nvL.lp.Character)
            if T then
              BG.Parent = T
              BV.Parent = T
            end
          end
          if not humanoid or not humanoid.Parent then
            humanoid = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
          end
          if not vfly and humanoid and humanoid.PlatformStand ~= true then
            humanoid.PlatformStand = true
          end
          local baseSpeed = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
          local fB = 0
          local lR = 0
          local qE = 0
          if not userInputService:GetFocusedTextBox() then
            if userInputService:IsKeyDown(Enum.KeyCode.W) then
              fB = fB + 1
            end
            if userInputService:IsKeyDown(Enum.KeyCode.S) then
              fB = fB - 1
            end
            if userInputService:IsKeyDown(Enum.KeyCode.D) then
              lR = lR + 1
            end
            if userInputService:IsKeyDown(Enum.KeyCode.A) then
              lR = lR - 1
            end
            if _mv.QEfly then
              if userInputService:IsKeyDown(Enum.KeyCode.E) then
                qE = qE + 1
              end
              if userInputService:IsKeyDown(Enum.KeyCode.Q) then
                qE = qE - 1
              end
            end
            if userInputService:IsKeyDown(Enum.KeyCode.Space) then
              qE = qE + 1
            end
            if
              userInputService:IsKeyDown(Enum.KeyCode.LeftControl)
              or userInputService:IsKeyDown(Enum.KeyCode.RightControl)
            then
              qE = qE - 1
            end
          end
          local superMode = _G._nvSuperfly and _G._nvSuperfly.enabled
          local superMouse = superMode and _mv._flyMouseHeld
          local camCF = camera.CFrame
          local look = camCF.LookVector
          local right = camCF.RightVector
          local dir = Vector3.new(0, 0, 0)
          if superMouse then
            dir = dir + look
          end
          if fB ~= 0 then
            dir = dir + look * fB
          end
          if lR ~= 0 then
            dir = dir + right * lR
          end
          if qE ~= 0 then
            dir = dir + Vector3.new(0, 1, 0) * qE
          end
          local hasInput = dir.Magnitude > 0.05
          SPEED = hasInput and (baseSpeed * 50) or 0
          local target = hasInput and (dir.Unit * SPEED) or Vector3.new(0, 0, 0)
          local resp = hasInput and 9 or 3.5
          smoothVel = smoothVel:Lerp(target, 1 - math.exp(-dt * resp))
          if not hasInput then
            smoothVel = Vector3.new(0, 0, 0)
          end
          BV.Velocity = smoothVel
          if not hasInput and T then
            local av = T.AssemblyLinearVelocity
            if av.Magnitude > 0 then
              T.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end
          end
          BG.CFrame = BG.CFrame:Lerp(camCF, 1 - math.exp(-dt * 14))
        until not _mv.FLYING
        local settleUntil = os.clock() + 0.08
        while os.clock() < settleUntil and BV.Parent and smoothVel.Magnitude > 4 do
          local dt = task.wait()
          smoothVel = smoothVel:Lerp(Vector3.new(0, 0, 0), 1 - math.exp(-dt * 16))
          BV.Velocity = smoothVel
        end
        CONTROL = { F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 }
        SPEED = 0
        pcall(function()
          BG:Destroy()
        end)
        pcall(function()
          BV:Destroy()
        end)
        restoreFlyHumanoid(humanoid, T)
      end)
    end
    _mv.flyKeyDown = userInputService.InputBegan:Connect(function(input, processed)
      if processed or userInputService:GetFocusedTextBox() then
        return
      end
      if input.KeyCode == Enum.KeyCode.W then
        CONTROL.F = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
      elseif input.KeyCode == Enum.KeyCode.S then
        CONTROL.B = -(vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
      elseif input.KeyCode == Enum.KeyCode.A then
        CONTROL.L = -(vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
      elseif input.KeyCode == Enum.KeyCode.D then
        CONTROL.R = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
      elseif input.KeyCode == Enum.KeyCode.E and _mv.QEfly then
        CONTROL.Q = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed) * 2
      elseif input.KeyCode == Enum.KeyCode.Q and _mv.QEfly then
        CONTROL.E = -(vfly and _mv.vehicleflyspeed or _mv.iyflyspeed) * 2
      end
    end)
    _mv.flyKeyUp = userInputService.InputEnded:Connect(function(input)
      if input.KeyCode == Enum.KeyCode.W then
        CONTROL.F = 0
      elseif input.KeyCode == Enum.KeyCode.S then
        CONTROL.B = 0
      elseif input.KeyCode == Enum.KeyCode.A then
        CONTROL.L = 0
      elseif input.KeyCode == Enum.KeyCode.D then
        CONTROL.R = 0
      elseif input.KeyCode == Enum.KeyCode.E then
        CONTROL.Q = 0
      elseif input.KeyCode == Enum.KeyCode.Q then
        CONTROL.E = 0
      end
    end)
    _mv._flyMouseHeld = false
    _mv.flyMouseDown = userInputService.InputBegan:Connect(function(input, processed)
      if processed then
        return
      end
      if input.UserInputType == Enum.UserInputType.MouseButton1 then
        _mv._flyMouseHeld = true
      end
    end)
    _mv.flyMouseUp = userInputService.InputEnded:Connect(function(input)
      if input.UserInputType == Enum.UserInputType.MouseButton1 then
        _mv._flyMouseHeld = false
      end
    end)
    FLY()
  end
  _nvL.NOFLY = function()
    if _G._nvSuperfly and _G._nvSuperfly.enabled then
      _G._nvSuperfly.enabled = false
      if _G._nvSuperfly.conn then
        _G._nvSuperfly.conn:Disconnect()
        _G._nvSuperfly.conn = nil
      end
      if _G._nvSuperfly.stopTracks then
        pcall(_G._nvSuperfly.stopTracks)
      end
      if _G._flyToggleSet then
        _G._flyToggleSet(false)
      end
    end
    if _isMobile then
      _nvL.unmobilefly()
      return
    end
    _mv.FLYING = false
    _mv._flyControl = nil
    if _mv.flyKeyDown then
      pcall(function()
        _mv.flyKeyDown:Disconnect()
      end)
      _mv.flyKeyDown = nil
    end
    if _mv.flyKeyUp then
      pcall(function()
        _mv.flyKeyUp:Disconnect()
      end)
      _mv.flyKeyUp = nil
    end
    if _mv.flyMouseDown then
      _mv.flyMouseDown:Disconnect()
      _mv.flyMouseDown = nil
    end
    if _mv.flyMouseUp then
      _mv.flyMouseUp:Disconnect()
      _mv.flyMouseUp = nil
    end
    _mv._flyMouseHeld = false
    local char = _nvL.lp.Character
    local h = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and getRootPart(char)
    destroyNamedFlyMovers(root)
    restoreFlyHumanoid(h, root)
  end
  do
    local _mflyVelName = tostring(math.random(100000000, 999999999))
    local _mflyGyroName = tostring(math.random(100000000, 999999999))
    local _mfly1, _mfly2, _mflyTouch1, _mflyTouch2
    _nvL.unmobilefly = function()
      pcall(function()
        _mv.FLYING = false
        local root = getRootPart(_nvL.lp.Character)
        if root and root:FindFirstChild(_mflyVelName) then
          root:FindFirstChild(_mflyVelName):Destroy()
        end
        if root and root:FindFirstChild(_mflyGyroName) then
          root:FindFirstChild(_mflyGyroName):Destroy()
        end
        local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
        restoreFlyHumanoid(h, root)
        if _mfly1 then
          _mfly1:Disconnect()
        end
        if _mfly2 then
          _mfly2:Disconnect()
        end
        if _mflyTouch1 then
          _mflyTouch1:Disconnect()
          _mflyTouch1 = nil
        end
        if _mflyTouch2 then
          _mflyTouch2:Disconnect()
          _mflyTouch2 = nil
        end
        _mv._flyMouseHeld = false
      end)
    end
    _nvL.mobilefly = function(vfly)
      _nvL.unmobilefly()
      _mv.FLYING = true
      local root = getRootPart(_nvL.lp.Character)
      local camera = workspace.CurrentCamera
      local v3inf = Vector3.new(9e9, 9e9, 9e9)
      local v3zero = Vector3.new(0, 0, 0)
      local _v3none = Vector3.new()
      local bv = createInstance(
        "BodyVelocity",
        { Name = _mflyVelName, Parent = root, MaxForce = v3zero, Velocity = v3zero }
      )
      local bg = createInstance(
        "BodyGyro",
        { Name = _mflyGyroName, Parent = root, MaxTorque = v3inf, P = 1000, D = 50 }
      )
      local ok, controlModule = pcall(
        require,
        _nvL.lp.PlayerScripts:WaitForChild("PlayerModule", 5):WaitForChild("ControlModule", 5)
      )
      if not ok or not controlModule then
        return
      end
      _mv._flyMouseHeld = false
      _mflyTouch1 = userInputService.InputBegan:Connect(function(input, processed)
        if processed then
          return
        end
        if input.UserInputType == Enum.UserInputType.Touch then
          _mv._flyMouseHeld = true
        end
      end)
      _mflyTouch2 = userInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
          _mv._flyMouseHeld = false
        end
      end)
      _mfly1 = _nvL.lp.CharacterAdded:Connect(function()
        local newRoot = getRootPart(_nvL.lp.Character)
        local bv2 = createInstance(
          "BodyVelocity",
          { Name = _mflyVelName, Parent = newRoot, MaxForce = v3zero, Velocity = v3zero }
        )
        local bg2 = createInstance(
          "BodyGyro",
          { Name = _mflyGyroName, Parent = newRoot, MaxTorque = v3inf, P = 1000, D = 50 }
        )
        if not vfly then
          local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
          if h then
            pcall(function()
              h.Sit = false
              h.AutoRotate = false
              h:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
              h.PlatformStand = true
            end)
          end
        end
      end)
      if not vfly then
        local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
        if h then
          pcall(function()
            h.Sit = false
            h.AutoRotate = false
            h:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
            h.PlatformStand = true
          end)
        end
      end
      local mSmooth = Vector3.new(0, 0, 0)
      _mfly2 = runService.RenderStepped:Connect(function(dt)
        root = getRootPart(_nvL.lp.Character)
        camera = workspace.CurrentCamera
        if not root then
          return
        end
        local VH = root:FindFirstChild(_mflyVelName)
        local GH = root:FindFirstChild(_mflyGyroName)
        local humanoid = _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
        if not (humanoid and VH and GH) then
          return
        end
        VH.MaxForce = v3inf
        GH.MaxTorque = v3inf
        if not vfly and humanoid.PlatformStand ~= true then
          humanoid.PlatformStand = true
        end
        local spd = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed) * 50
        local superMode = _G._nvSuperfly and _G._nvSuperfly.enabled
        local target, moving
        if superMode then
          moving = _mv._flyMouseHeld == true
          target = moving and (camera.CFrame.LookVector * spd) or Vector3.new(0, 0, 0)
        else
          local dir = controlModule:GetMoveVector()
          target = (camera.CFrame.RightVector * (dir.X * spd))
            - (camera.CFrame.LookVector * (dir.Z * spd))
          moving = dir.Magnitude > 0.05
        end
        local resp = moving and 9 or 3.5
        mSmooth = mSmooth:Lerp(target, 1 - math.exp(-dt * resp))
        if not moving then
          mSmooth = Vector3.new(mSmooth.X, 0, mSmooth.Z)
          target = Vector3.new(0, 0, 0)
        end
        VH.Velocity = mSmooth
        if not moving then
          local av = root.AssemblyLinearVelocity
          if av.Y ~= 0 then
            root.AssemblyLinearVelocity = Vector3.new(av.X, 0, av.Z)
          end
        end
        GH.CFrame = GH.CFrame:Lerp(camera.CoordinateFrame, 1 - math.exp(-dt * 14))
      end)
    end
  end
end

]===] }
	NVSRC[#NVSRC + 1] = { "m045_S", [===[
return function(env)
  local _nvL = env._nvL
  local createInstance = env.createInstance
  local getRootPart = env.getRootPart
  local runService = env.runService
  local userInputService = env.userInputService
  local hf = _G._nvHatFly
    or {
      active = false,
      ctrl = { F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 },
      conns = {},
      vel = Vector3.zero,
      hatPos = nil,
      srcHats = {},
      flyParts = {},
    }
  _G._nvHatFly = hf
  local function _disconnectAll()
    for i = #hf.conns, 1, -1 do
      local c = hf.conns[i]
      pcall(function()
        c:Disconnect()
      end)
      hf.conns[i] = nil
    end
  end
  local function _hatHandles(char)
    local out = {}
    if not char then
      return out
    end
    for _, v in char:GetChildren() do
      if v:IsA("Accessory") then
        local h = v:FindFirstChild("Handle")
        if h and h:IsA("BasePart") then
          out[#out + 1] = h
        end
      end
    end
    return out
  end
  _nvL.StopHatFly = function()
    if not hf.active and not hf.baseplate and not hf.flyHat then
      return
    end
    hf.active = false
    _disconnectAll()
    for _, fp in hf.flyParts or {} do
      if fp and fp.part and fp.part.Parent then
        pcall(function()
          fp.part:Destroy()
        end)
      end
    end
    if hf.baseplate and hf.baseplate.Parent then
      pcall(function()
        hf.baseplate:Destroy()
      end)
    end
    for _, sh in hf.srcHats or {} do
      if sh and sh.Parent then
        pcall(function()
          sh.LocalTransparencyModifier = 0
        end)
      end
    end
    if hf.root and hf.root.Parent then
      pcall(function()
        hf.root.AssemblyLinearVelocity = Vector3.zero
        hf.root.AssemblyAngularVelocity = Vector3.zero
        if hf.savedCF then
          hf.root.CFrame = hf.savedCF
        end
      end)
    end
    if hf.hum and hf.hum.Parent then
      pcall(function()
        hf.hum.PlatformStand = false
      end)
    end
    pcall(function()
      local cam = workspace.CurrentCamera
      if cam and hf.savedCamType then
        cam.CameraType = hf.savedCamType
      end
      if cam and hf.savedCamSubject then
        cam.CameraSubject = hf.savedCamSubject
      end
    end)
    hf.ctrl = { F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0 }
    hf.vel = Vector3.zero
    hf.hatPos = nil
    hf.srcHats = {}
    hf.flyParts = {}
    hf.root, hf.hum, hf.flyHat, hf.baseplate, hf.savedCF, hf.savedCamType, hf.savedCamSubject =
      nil, nil, nil, nil, nil, nil, nil
  end
  _nvL.StartHatFly = function()
    _nvL.StopHatFly()
    local char = _nvL.lp.Character or _nvL.lp.CharacterAdded:Wait()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = getRootPart(char)
    local srcHats = _hatHandles(char)
    if not hum or not root then
      return false, "Character not ready"
    end
    if #srcHats == 0 then
      return false, "No accessory handle found"
    end
    local origRootCF = root.CFrame
    local primarySrc = srcHats[1]
    local primaryWorldCF = primarySrc.CFrame
    local plate = createInstance(
      "Part",
      {
        Name = "NV_HatFlyBaseplate",
        Anchored = true,
        CanCollide = true,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
        Material = Enum.Material.SmoothPlastic,
        Color = Color3.fromRGB(30, 30, 34),
        Transparency = 0.45,
        Size = Vector3.new(220, 1, 220),
        CFrame = CFrame.new(root.Position.X, -4500, root.Position.Z),
        Parent = workspace,
      }
    )
    local function cleanClone(src)
      local clone = src:Clone()
      clone.Anchored = true
      clone.CanCollide = false
      clone.CanTouch = false
      clone.CanQuery = false
      clone.Massless = true
      for _, w in clone:GetDescendants() do
        if w:IsA("JointInstance") or w:IsA("WeldConstraint") then
          w:Destroy()
        end
      end
      return clone
    end
    local flyHat = cleanClone(primarySrc)
    flyHat.Name = "NV_HatFlyHandle"
    flyHat.CFrame = primaryWorldCF
    flyHat.Parent = workspace
    local flyParts = {}
    for _, sh in srcHats do
      local clone
      if sh == primarySrc then
        clone = flyHat
      else
        clone = cleanClone(sh)
        clone.Name = "NV_HatFlyHandle"
        clone.CFrame = sh.CFrame
        clone.Parent = workspace
      end
      flyParts[#flyParts + 1] = { part = clone, offset = primaryWorldCF:ToObjectSpace(sh.CFrame) }
    end
    hf.active = true
    hf.root = root
    hf.hum = hum
    hf.srcHats = srcHats
    hf.flyHat = flyHat
    hf.flyParts = flyParts
    hf.baseplate = plate
    hf.savedCF = origRootCF
    hf.hatPos = primaryWorldCF.Position
    hf.vel = Vector3.zero
    pcall(function()
      local cam = workspace.CurrentCamera
      hf.savedCamType = cam and cam.CameraType or nil
      hf.savedCamSubject = cam and cam.CameraSubject or nil
      if cam then
        cam.CameraType = Enum.CameraType.Custom
        cam.CameraSubject = flyHat
      end
    end)
    for _, sh in srcHats do
      pcall(function()
        sh.LocalTransparencyModifier = 1
      end)
    end
    pcall(function()
      if hum.SeatPart then
        hum.Sit = false
      end
      hum.PlatformStand = true
      root.CFrame = plate.CFrame + Vector3.new(0, 6, 0)
      root.AssemblyLinearVelocity = Vector3.zero
      root.AssemblyAngularVelocity = Vector3.zero
    end)
    hf.conns[#hf.conns + 1] = userInputService.InputBegan:Connect(function(input, gp)
      if gp or userInputService:GetFocusedTextBox() then
        return
      end
      local kc = input.KeyCode
      if kc == Enum.KeyCode.W then
        hf.ctrl.F = 1
      elseif kc == Enum.KeyCode.S then
        hf.ctrl.B = -1
      elseif kc == Enum.KeyCode.A then
        hf.ctrl.L = -1
      elseif kc == Enum.KeyCode.D then
        hf.ctrl.R = 1
      elseif kc == Enum.KeyCode.E then
        hf.ctrl.Q = 1
      elseif kc == Enum.KeyCode.Q then
        hf.ctrl.E = -1
      end
    end)
    hf.conns[#hf.conns + 1] = userInputService.InputEnded:Connect(function(input)
      local kc = input.KeyCode
      if kc == Enum.KeyCode.W then
        hf.ctrl.F = 0
      elseif kc == Enum.KeyCode.S then
        hf.ctrl.B = 0
      elseif kc == Enum.KeyCode.A then
        hf.ctrl.L = 0
      elseif kc == Enum.KeyCode.D then
        hf.ctrl.R = 0
      elseif kc == Enum.KeyCode.E then
        hf.ctrl.Q = 0
      elseif kc == Enum.KeyCode.Q then
        hf.ctrl.E = 0
      end
    end)
    hf.conns[#hf.conns + 1] = _nvL.lp.CharacterAdded:Connect(function()
      _nvL.StopHatFly()
    end)
    hf.conns[#hf.conns + 1] = runService.Heartbeat:Connect(function(dt)
      if not hf.active or not hf.flyHat or not hf.flyHat.Parent then
        return
      end
      local cam = workspace.CurrentCamera
      if cam and cam.CameraSubject ~= hf.flyHat then
        pcall(function()
          cam.CameraType = Enum.CameraType.Custom
          cam.CameraSubject = hf.flyHat
        end)
      end
      local f, s, v = 0, 0, 0
      if not userInputService:GetFocusedTextBox() then
        local mv = hf.ctrl
        f = (mv.F + mv.B)
        s = (mv.R + mv.L)
        v = (mv.Q + mv.E)
        if userInputService:IsKeyDown(Enum.KeyCode.Space) then
          v = v + 1
        end
        if
          userInputService:IsKeyDown(Enum.KeyCode.LeftControl)
          or userInputService:IsKeyDown(Enum.KeyCode.RightControl)
        then
          v = v - 1
        end
      end
      local look = cam.CFrame.LookVector
      local right = cam.CFrame.RightVector
      local lookH = Vector3.new(look.X, 0, look.Z)
      if lookH.Magnitude > 0.001 then
        lookH = lookH.Unit
      else
        lookH = Vector3.new(0, 0, -1)
      end
      local rightH = Vector3.new(right.X, 0, right.Z)
      if rightH.Magnitude > 0.001 then
        rightH = rightH.Unit
      else
        rightH = Vector3.new(1, 0, 0)
      end
      local desired = (lookH * f) + (rightH * s) + Vector3.new(0, v, 0)
      if desired.Magnitude > 0 then
        desired = desired.Unit * (math.max(_G._nvMove.iyflyspeed, 0.5) * 85)
      else
        desired = Vector3.zero
      end
      if v == 0 then
        desired = Vector3.new(desired.X, 0, desired.Z)
      end
      local alpha = desired.Magnitude > 0 and 0.26 or 0.08
      hf.vel = hf.vel + (desired - hf.vel) * alpha
      if v == 0 then
        hf.vel = Vector3.new(hf.vel.X, 0, hf.vel.Z)
      end
      hf.hatPos = hf.hatPos + hf.vel * math.max(dt or 0.016, 0.016)
      local primaryCF = CFrame.new(hf.hatPos, hf.hatPos + cam.CFrame.LookVector)
      for _, fp in hf.flyParts do
        if fp and fp.part and fp.part.Parent then
          fp.part.CFrame = primaryCF * fp.offset
        end
      end
      if hf.root and hf.root.Parent and hf.baseplate and hf.baseplate.Parent then
        hf.root.CFrame = hf.baseplate.CFrame + Vector3.new(0, 6, 0)
        hf.root.AssemblyLinearVelocity = Vector3.zero
        hf.root.AssemblyAngularVelocity = Vector3.zero
      end
    end)
    return true
  end
end

]===] }
	NVSRC[#NVSRC + 1] = { "m046_T", [===[
return function(env)
  local _nvL = env._nvL
  local runService = env.runService
  local userInputService = env.userInputService
  _G._nvFC = _G._nvFC or {}
  local fc = _G._nvFC
  fc.FC_INPUT_PRIORITY = Enum.RenderPriority.Camera.Value + 1
  fc.fcRunning = false
  fc.fcCamera = workspace.CurrentCamera
  workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    local nc = workspace.CurrentCamera
    if nc ~= fc.fcCamera then
      fc.fcCamera = nc
    end
  end)
  fc.cameraPos = Vector3.new()
  fc.cameraRot = Vector2.new()
  fc.cameraFov = 70
  do
    local FCSpring = {}
    FCSpring.__index = FCSpring
    function FCSpring.new(freq, pos)
      local s = setmetatable({}, FCSpring)
      s.f = freq
      s.p = pos
      s.v = pos * 0
      return s
    end
    function FCSpring:Update(dt, goal)
      local f = self.f * 2 * math.pi
      local p0, v0 = self.p, self.v
      local offset = goal - p0
      local decay = math.exp(-f * dt)
      self.p = goal + (v0 * dt - offset * (f * dt + 1)) * decay
      self.v = (f * dt * (offset * f - v0) + v0) * decay
      return self.p
    end
    function FCSpring:Reset(pos)
      self.p = pos
      self.v = pos * 0
    end
    fc.velSpring = FCSpring.new(5, Vector3.new())
    fc.panSpring = FCSpring.new(5, Vector2.new())
  end
  local fcInputModule = (function()
    local _m = {}
    local keyboard = { W = 0, A = 0, S = 0, D = 0, E = 0, Q = 0, Up = 0, Down = 0 }
    local mouseDelta = Vector2.new()
    local NAV_KEYBOARD_SPEED = Vector3.new(1, 1, 1)
    local PAN_MOUSE_SPEED = Vector2.new(1, 1) * (math.pi / 64)
    local NAV_ADJ_SPEED = 0.75
    local NAV_SHIFT_MUL = 0.25
    local navSpeed = 1
    local cas = game:GetService("ContextActionService")
    local function fcKey(_, state, input)
      keyboard[input.KeyCode.Name] = state == Enum.UserInputState.Begin and 1 or 0
      return Enum.ContextActionResult.Sink
    end
    local function fcPanFn(_, _, input)
      local d = input.Delta
      mouseDelta = Vector2.new(-d.Y, -d.X)
      return Enum.ContextActionResult.Sink
    end
    local function fcZero(t)
      for k in t do
        t[k] = t[k] * 0
      end
    end
    function _m.SetSpeed(v)
      NAV_KEYBOARD_SPEED = Vector3.new(v, v, v)
    end
    function _m.GetSpeed()
      return NAV_KEYBOARD_SPEED
    end
    function _m.Vel(dt)
      navSpeed = math.clamp(navSpeed + dt * (keyboard.Up - keyboard.Down) * NAV_ADJ_SPEED, 0.01, 4)
      local kv = Vector3.new(
        keyboard.D - keyboard.A,
        keyboard.E - keyboard.Q,
        keyboard.S - keyboard.W
      ) * NAV_KEYBOARD_SPEED
      local shift = userInputService:IsKeyDown(Enum.KeyCode.LeftShift)
      return kv * (navSpeed * (shift and NAV_SHIFT_MUL or 1))
    end
    function _m.Pan(dt)
      local km = mouseDelta * PAN_MOUSE_SPEED
      mouseDelta = Vector2.new()
      return km
    end
    function _m.StartCapture()
      cas:BindActionAtPriority(
        "NVFreecamKB",
        fcKey,
        false,
        fc.FC_INPUT_PRIORITY,
        Enum.KeyCode.W,
        Enum.KeyCode.A,
        Enum.KeyCode.S,
        Enum.KeyCode.D,
        Enum.KeyCode.E,
        Enum.KeyCode.Q,
        Enum.KeyCode.Up,
        Enum.KeyCode.Down
      )
      cas:BindActionAtPriority(
        "NVFreecamMouse",
        fcPanFn,
        false,
        fc.FC_INPUT_PRIORITY,
        Enum.UserInputType.MouseMovement
      )
    end
    function _m.StopCapture()
      navSpeed = 1
      fcZero(keyboard)
      mouseDelta = Vector2.new()
      cas:UnbindAction("NVFreecamKB")
      cas:UnbindAction("NVFreecamMouse")
    end
    return _m
  end)()
  local fcGetFocusDist = function(cf)
    local znear = 0.1
    local vp = fc.fcCamera.ViewportSize
    local projY = 2 * math.tan(math.rad(fc.cameraFov / 2))
    local projX = vp.X / vp.Y * projY
    local fx, fy, fz = cf.RightVector, cf.UpVector, cf.LookVector
    local minDist = 512
    for x = 0, 1, 0.5 do
      for y = 0, 1, 0.5 do
        local cx = (x - 0.5) * projX
        local cy = (y - 0.5) * projY
        local offset = fx * cx - fy * cy + fz
        local origin = cf.Position + offset * znear
        local _, hit = workspace:FindPartOnRay(Ray.new(origin, offset.Unit * minDist))
        local dist = (hit - origin).Magnitude
        if minDist > dist then
          minDist = dist
        end
      end
    end
    return fz:Dot(fz) * minDist
  end
  local fcStep = function(dt)
    local vel = fc.velSpring:Update(dt, fcInputModule.Vel(dt))
    local pan = fc.panSpring:Update(dt, fcInputModule.Pan(dt))
    local zf = math.sqrt(math.tan(math.rad(70 / 2)) / math.tan(math.rad(fc.cameraFov / 2)))
    fc.cameraRot = fc.cameraRot + pan * Vector2.new(0.75, 1) * 8 * (dt / zf)
    fc.cameraRot = Vector2.new(
      math.clamp(fc.cameraRot.X, -math.rad(90), math.rad(90)),
      fc.cameraRot.Y % (2 * math.pi)
    )
    local cf = CFrame.new(fc.cameraPos)
      * CFrame.fromOrientation(fc.cameraRot.X, fc.cameraRot.Y, 0)
      * CFrame.new(vel * Vector3.new(1, 1, 1) * 64 * dt)
    fc.cameraPos = cf.Position
    fc.fcCamera.CFrame = cf
    fc.fcCamera.Focus = cf * CFrame.new(0, 0, -fcGetFocusDist(cf))
    fc.fcCamera.FieldOfView = fc.cameraFov
  end
  _nvL.StartFreecam = function(startPos)
    if fc.fcRunning then
      _nvL.StopFreecam()
    end
    local startCF = startPos or fc.fcCamera.CFrame
    fc.cameraFov = fc.fcCamera.FieldOfView
    fc.cameraRot = Vector2.new()
    fc.cameraPos = startCF.Position
    fc.velSpring:Reset(Vector3.new())
    fc.panSpring:Reset(Vector2.new())
    local saved = _G._nv_fcSavedCamState or {}
    _G._nv_fcSavedCamState = saved
    saved.camType = fc.fcCamera.CameraType
    saved.camSubject = fc.fcCamera.CameraSubject
    saved.fov = fc.fcCamera.FieldOfView
    saved.mouseBehavior = userInputService.MouseBehavior
    saved.mouseIconEnabled = userInputService.MouseIconEnabled
    pcall(function()
      local hrpFC = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
      if hrpFC then
        hrpFC.Anchored = true
      end
    end)
    fc.fcCamera.FieldOfView = 70
    fc.fcCamera.CameraType = Enum.CameraType.Custom
    userInputService.MouseIconEnabled = true
    userInputService.MouseBehavior = Enum.MouseBehavior.Default
    runService:BindToRenderStep("NVFreecam", Enum.RenderPriority.Camera.Value, fcStep)
    fcInputModule.StartCapture()
    fc.fcRunning = true
  end
  _nvL.StopFreecam = function()
    if not fc.fcRunning then
      return
    end
    fcInputModule.StopCapture()
    runService:UnbindFromRenderStep("NVFreecam")
    pcall(function()
      local hrpFC = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
      if hrpFC then
        hrpFC.Anchored = false
      end
    end)
    pcall(function()
      local saved = _G._nv_fcSavedCamState or {}
      fc.fcCamera.FieldOfView = saved.fov or 70
      fc.fcCamera.CameraType = saved.camType or Enum.CameraType.Custom
      fc.fcCamera.CameraSubject = saved.camSubject
        or (_nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid"))
      userInputService.MouseBehavior = saved.mouseBehavior or Enum.MouseBehavior.Default
      userInputService.MouseIconEnabled = saved.mouseIconEnabled ~= nil and saved.mouseIconEnabled
        or true
    end)
    fc.fcRunning = false
  end
  _G._nvFreecamInput = fcInputModule
end

]===] }
	NVSRC[#NVSRC + 1] = { "m091_aL", [===[
return function(env)
  local C = env.C
  local _cs = env._cs
  local _nvClear = env._nvClear
  local _nvL = env._nvL
  local _nvN = env._nvN
  local _nv_env = env._nv_env
  local _request = env._request
  local _safeHttpGet = env._safeHttpGet
  local _safeLoadstring = env._safeLoadstring
  local createInstance = env.createInstance
  local findPlayers = env.findPlayers
  local getRootPart = env.getRootPart
  local hiddenMap = env.hiddenMap
  local makeFloatingPanel = env.makeFloatingPanel
  local makePanelTitleBar = env.makePanelTitleBar
  local players = env.players
  local reg = env.reg
  local runService = env.runService
  local screen = env.screen
  local teleportService = env.teleportService
  local tween = env.tween
  do
    local function collectPlayers(a)
      local seen, out = {}, {}
      for i = 2, #a do
        for _, p in findPlayers(a[i]) do
          if not seen[p] then
            seen[p] = true
            out[#out + 1] = p
          end
        end
      end
      return out
    end
    reg("hide", "Make player invisible", "<p>", { "invis" }, function(a)
      local targets = collectPlayers(a)
      if #targets == 0 then
        _nvL.notify("Hide", "Player not found")
        return
      end
      local names = {}
      for _, p in targets do
        if p ~= _nvL.lp and not hiddenMap[p.UserId] then
          local entry = { savedVols = {}, parts = {} }
          hiddenMap[p.UserId] = entry
          pcall(function()
            game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, true)
          end)
          local function applyOne(v)
            if v:IsA("BasePart") then
              entry.parts[v] = true
              v.LocalTransparencyModifier = 1
            elseif v:IsA("Sound") then
              if entry.savedVols[v] == nil then
                entry.savedVols[v] = v.Volume
              end
              v.Volume = 0
            elseif v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
              v.Enabled = false
            end
          end
          local function rebuild()
            table.clear(entry.parts)
            local char = p.Character
            if not char then
              return
            end
            pcall(function()
              for _, v in char:GetDescendants() do
                applyOne(v)
              end
              local hum = char:FindFirstChildOfClass("Humanoid")
              if hum then
                hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                hum.NameDisplayDistance = 0
                hum.HealthDisplayDistance = 0
              end
            end)
            if entry.addConn then
              entry.addConn:Disconnect()
            end
            if char then
              entry.addConn = char.DescendantAdded:Connect(function(v)
                pcall(applyOne, v)
              end)
            end
          end
          rebuild()
          entry.hbConn = runService.Heartbeat:Connect(function()
            if not hiddenMap[p.UserId] then
              return
            end
            for part in entry.parts do
              if part.Parent == nil then
                entry.parts[part] = nil
              elseif part.LocalTransparencyModifier ~= 1 then
                part.LocalTransparencyModifier = 1
              end
            end
          end)
          entry.charConn = p.CharacterAdded:Connect(function()
            entry.savedVols = {}
            pcall(function()
              game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, true)
            end)
            task.defer(rebuild)
          end)
          entry.leaveConn = players.PlayerRemoving:Connect(function(leaving)
            if leaving ~= p then
              return
            end
            local e = hiddenMap[p.UserId]
            if e then
              pcall(function()
                e.hbConn:Disconnect()
              end)
              pcall(function()
                e.charConn:Disconnect()
              end)
              pcall(function()
                e.leaveConn:Disconnect()
              end)
              pcall(function()
                if e.addConn then
                  e.addConn:Disconnect()
                end
              end)
            end
            hiddenMap[p.UserId] = nil
          end)
          names[#names + 1] = p.Name
        end
      end
      if #names == 0 then
        _nvL.notify("Hide", "Player not found")
        return
      end
      _nvL.notify(
        "Hide",
        #names == 1 and ("Hidden " .. names[1]) or ("Hidden " .. #names .. " players")
      )
    end)
    reg("unhide", "Restore player visibility", "<p>", { "uninvis" }, function(a)
      local targets = collectPlayers(a)
      if #targets == 0 then
        _nvL.notify("Hide", "Player not found")
        return
      end
      local names = {}
      for _, p in targets do
        local entry = hiddenMap[p.UserId]
        if entry then
          pcall(function()
            entry.hbConn:Disconnect()
          end)
          pcall(function()
            entry.charConn:Disconnect()
          end)
          pcall(function()
            entry.leaveConn:Disconnect()
          end)
          pcall(function()
            if entry.addConn then
              entry.addConn:Disconnect()
            end
          end)
          hiddenMap[p.UserId] = nil
          pcall(function()
            game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, false)
          end)
          if p.Character then
            pcall(function()
              for _, v in p.Character:GetDescendants() do
                if v:IsA("BasePart") then
                  v.LocalTransparencyModifier = 0
                elseif v:IsA("Sound") then
                  if entry.savedVols[v] ~= nil then
                    v.Volume = entry.savedVols[v]
                  end
                elseif v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
                  v.Enabled = true
                end
              end
              local hum = p.Character:FindFirstChildOfClass("Humanoid")
              if hum then
                hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
                hum.NameDisplayDistance = 100
                hum.HealthDisplayDistance = 100
              end
            end)
          end
          names[#names + 1] = p.Name
        end
      end
      if #names == 0 then
        _nvL.notify("Hide", "Player not found")
        return
      end
      _nvL.notify(
        "Hide",
        #names == 1 and ("Unhidden " .. names[1]) or ("Unhidden " .. #names .. " players")
      )
    end)
    local function mutePlayers(targets, paused)
      local names = {}
      for _, p in targets do
        if p ~= _nvL.lp then
          local ok = pcall(function()
            game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, paused)
          end)
          if ok then
            names[#names + 1] = p.Name
          end
        end
      end
      return names
    end
    reg("mute", "Mute player voice chat", "<p>", { "mutevc", "mvc" }, function(a)
      local targets = collectPlayers(a)
      if #targets == 0 then
        _nvL.notify("Mute", "Player not found")
        return
      end
      local names = mutePlayers(targets, true)
      if #names == 0 then
        _nvL.notify("Mute", "Player not found")
        return
      end
      _nvL.notify(
        "Mute",
        #names == 1 and ("Muted " .. names[1]) or ("Muted " .. #names .. " players")
      )
    end)
    reg("unmute", "Unmute player voice chat", "<p>", { "unmutevc", "umvc" }, function(a)
      local targets = collectPlayers(a)
      if #targets == 0 then
        _nvL.notify("Mute", "Player not found")
        return
      end
      local names = mutePlayers(targets, false)
      if #names == 0 then
        _nvL.notify("Mute", "Player not found")
        return
      end
      _nvL.notify(
        "Mute",
        #names == 1 and ("Unmuted " .. names[1]) or ("Unmuted " .. #names .. " players")
      )
    end)
    reg("copyuser", "Copy player username", "<p>", { "cu" }, function(a)
      local targets = findPlayers(a[2])
      if #targets == 0 then
        return
      end
      pcall(function()
        local cb = setclipboard or toclipboard
        if cb then
          cb(targets[1].Name)
        end
      end)
    end)
    reg("fcgoto", "Move freecam to player", "<p>", { "fctp" }, function(a)
      local targets = findPlayers(a[2])
      if #targets == 0 then
        return
      end
      local root = getRootPart(targets[1].Character)
      if root then
        _nvL.StartFreecam(root.CFrame)
      end
    end)
    reg("rejoin", "Rejoin this server", "", { "rj" }, function()
      pcall(function()
        if #players:GetPlayers() <= 1 then
          _nvL.lp:Kick("\nRejoining...")
          task.wait()
          teleportService:Teleport(game.PlaceId, _nvL.lp)
        else
          teleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, _nvL.lp)
        end
      end)
    end)
    reg("serverhop", "Hop to a random server", "", { "shop", "sh" }, function()
      if type(_G._shHop) == "function" then
        _G._shHop("random")
        return
      end
      task.spawn(function()
        pcall(function()
          local url = "https://games.roblox.com/v1/games/"
            .. game.PlaceId
            .. [[/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true]]
          local req = _request or request or http_request or (syn and syn.request)
          local resp
          if req then
            local res = req({ Url = url, Method = "GET" })
            if type(res) == "table" then
              resp = res.Body
            end
          else
            resp = game:HttpGet(url)
          end
          local body = game:GetService("HttpService"):JSONDecode(resp)
          local servers = {}
          if body and body.data then
            for _, v in body.data do
              if
                type(v) == "table"
                and tonumber(v.playing)
                and tonumber(v.maxPlayers)
                and v.playing < v.maxPlayers
                and v.id ~= game.JobId
              then
                servers[#servers + 1] = v.id
              end
            end
          end
          if #servers > 0 then
            teleportService:TeleportToPlaceInstance(
              game.PlaceId,
              servers[math.random(#servers)],
              _nvL.lp
            )
          end
        end)
      end)
    end)
    reg("platform", "Spawn platform under you", "", { "plat2" }, function()
      local char = _nvL.lp.Character
      if not char then
        return
      end
      local root = getRootPart(char)
      if not root then
        return
      end
      local tile = createInstance(
        "Part",
        {
          Parent = workspace,
          Size = Vector3.new(20, 1, 20),
          Position = root.Position - Vector3.new(0, 3, 0),
          Anchored = true,
          Transparency = 0.9,
          CanCollide = true,
          Material = Enum.Material.SmoothPlastic,
          Color = C.ACCENT,
          Name = "NVPlatform",
        }
      )
      game:GetService("Debris"):AddItem(tile, 30)
    end)
    reg("reset", "Kill your character", "", { "rs" }, function()
      pcall(function()
        _nvL.lp.Character:FindFirstChildOfClass("Humanoid"):TakeDamage(math.huge)
      end)
    end)
    reg("console", "Open dev console", "", function()
      pcall(function()
        game:GetService("StarterGui"):SetCore("DevConsoleVisible", true)
      end)
    end)
    reg("dex", "Load Dex Explorer", "", function()
      task.spawn(function()
        pcall(function()
          _safeLoadstring(
            _safeHttpGet(game, [[https://raw.githubusercontent.com/infyiff/backup/main/dex.lua]])
          )()
        end)
      end)
    end)
    reg("remotespy", "Load RemoteSpy", "", { "rspy" }, function()
      task.spawn(function()
        pcall(function()
          _safeLoadstring(
            _safeHttpGet(
              game,
              [[https://raw.githubusercontent.com/78n/SimpleSpy/main/SimpleSpyBeta.lua]]
            )
          )()
        end)
      end)
    end)
    reg("iy", "Load Infinite Yield", "", function()
      task.spawn(function()
        pcall(function()
          _safeLoadstring(
            _safeHttpGet(
              game,
              [[https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source]]
            )
          )()
        end)
      end)
    end)
    do
      local function runAdonisBypass()
        task.spawn(function()
          local ok, err = pcall(function()
            local getgcFn = getgc or (debug and debug.getgc)
            local hookFn = hookfunction
            local getRenvFn = getrenv
            local envDebug = nil
            pcall(function()
              envDebug = getRenvFn and getRenvFn().debug
            end)
            local debugInfo = (envDebug and envDebug.info) or (debug and debug.info)
            local newcclosureFn = newcclosure or function(f)
              return f
            end
            local typeOf = typeof or type
            if not (getgcFn and hookFn and getRenvFn and debugInfo) then
              _nvL.notify(
                "Adonis Bypasser",
                [[Required exploit functions not available. Skipping Adonis bypass.]],
                3
              )
              return
            end
            local okGc, gc = pcall(getgcFn, true)
            if not okGc or type(gc) ~= "table" then
              _nvL.notify("Adonis Bypasser", "Could not scan getgc. Bypass skipped.", 3)
              return
            end
            local isDebug = false
            local hooks = {}
            local detectedMeth, killMeth
            local adonisFound = false
            for _, value in gc do
              if typeOf(value) == "table" then
                local hasDetected = typeOf(rawget(value, "Detected")) == "function"
                local hasKill = typeOf(rawget(value, "Kill")) == "function"
                local hasVars = rawget(value, "Variables") ~= nil
                local hasProcess = rawget(value, "Process") ~= nil
                if hasDetected or (hasKill and hasVars and hasProcess) then
                  adonisFound = true
                  break
                end
              end
            end
            if not adonisFound then
              _nvL.notify("Adonis Bypasser", "Adonis not found. Bypass skipped.", 3)
              return
            end
            for _, value in gc do
              if typeOf(value) == "table" then
                local detected = rawget(value, "Detected")
                local kill = rawget(value, "Kill")
                if typeOf(detected) == "function" and not detectedMeth then
                  detectedMeth = detected
                  local _hook
                  _hook = hookFn(detectedMeth, function(methodName, methodFunc)
                    if methodName ~= "_" and isDebug then
                      _nvL.notify(
                        "Adonis Bypasser",
                        "Adonis Detected\nMethod: "
                          .. tostring(methodName)
                          .. "\nInfo: "
                          .. tostring(methodFunc),
                        3
                      )
                    end
                    return true
                  end)
                  table.insert(hooks, detectedMeth)
                  _nvL.notify("Adonis Bypasser", "Hooked Adonis 'Detected' method.", 3)
                end
                if
                  rawget(value, "Variables")
                  and rawget(value, "Process")
                  and typeOf(kill) == "function"
                  and not killMeth
                then
                  killMeth = kill
                  local _hook
                  _hook = hookFn(killMeth, function(killFunc)
                    if isDebug then
                      _nvL.notify(
                        "Adonis Bypasser",
                        "Adonis tried to kill function: " .. tostring(killFunc),
                        3
                      )
                    end
                  end)
                  table.insert(hooks, killMeth)
                  _nvL.notify("Adonis Bypasser", "Hooked Adonis 'Kill' method.", 3)
                end
              end
            end
            if detectedMeth and debugInfo then
              local genv = _nv_env()
              if not genv._orig_debug_info then
                genv._orig_debug_info = (debug and debug.info) or debugInfo
              end
              local hook
              hook = hookFn(
                debugInfo,
                newcclosureFn(function(...)
                  local functionName = ...
                  if functionName == detectedMeth then
                    return coroutine.yield(coroutine.running())
                  end
                  return hook(...)
                end)
              )
            end
          end)
          if not ok then
            _nvL.notify("Adonis Bypasser", "Failed: " .. tostring(err), 4)
          end
        end)
      end
      reg("adonisbypass", "Bypass Adonis admin detection", "", { "adonis", "ab" }, function()
        runAdonisBypass()
      end)
    end
    do
      local vis = { mode = "off", hitboxes = false, tracers = false, entries = {}, conns = {} }
      local function visRoot(char)
        return char
          and (
            char:FindFirstChild("HumanoidRootPart")
            or char:FindFirstChild("UpperTorso")
            or char:FindFirstChild("Torso")
          )
      end
      local function visHead(char)
        return char and (char:FindFirstChild("Head") or visRoot(char))
      end
      local function visColor(p)
        local base = typeof(_G._nv_themeColor) == "Color3" and _G._nv_themeColor or C.ACCENT
        if _G._nvEspColor then
          return _G._nvEspColor(p, base)
        end
        return base
      end
      local function visDestroyGui(entry, key)
        if entry[key] then
          pcall(function()
            entry[key]:Destroy()
          end)
          entry[key] = nil
        end
      end
      local function visDestroyEntry(p)
        local entry = vis.entries[p]
        if not entry then
          return
        end
        visDestroyGui(entry, "hl")
        visDestroyGui(entry, "bb")
        visDestroyGui(entry, "box")
        visDestroyGui(entry, "line")
        vis.entries[p] = nil
      end
      local VIS_FONT = "rbxasset://fonts/families/Montserrat.json"
      local function visMakeLabel(entry, p, adornee)
        if entry.bb then
          entry.bb.Adornee = adornee
          return
        end
        local bb = createInstance(
          "BillboardGui",
          {
            Name = "NV_ESP_Label_" .. tostring(p.UserId),
            AlwaysOnTop = true,
            LightInfluence = 0,
            Size = UDim2.fromOffset(280, 50),
            StudsOffsetWorldSpace = Vector3.new(0, 4.2, 0),
            Adornee = adornee,
            Parent = _nvL.coreGui,
          }
        )
        local pill = createInstance(
          "Frame",
          {
            Parent = bb,
            Name = "Pill",
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -2),
            Size = UDim2.fromOffset(130, 44),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
          }
        )
        createInstance("UICorner", { Parent = pill, CornerRadius = UDim.new(1, 0) })
        createInstance(
          "UIGradient",
          {
            Parent = pill,
            Rotation = 90,
            Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28)),
          }
        )
        local rim = createInstance(
          "UIStroke",
          { Parent = pill, Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.86 }
        )
        local scale = createInstance("UIScale", { Parent = pill })
        local avatar = createInstance(
          "ImageLabel",
          {
            Parent = pill,
            Name = "Avatar",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 5, 0.5, 0),
            Size = UDim2.fromOffset(30, 30),
            BackgroundColor3 = Color3.fromRGB(40, 40, 44),
            BorderSizePixel = 0,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(p.UserId) .. "&w=48&h=48",
          }
        )
        createInstance("UICorner", { Parent = avatar, CornerRadius = UDim.new(1, 0) })
        local ring =
          createInstance("UIStroke", { Parent = avatar, Color = visColor(p), Thickness = 1.25 })
        local name = createInstance(
          "TextLabel",
          {
            Parent = pill,
            Name = "Name",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(43, 5),
            Size = UDim2.new(1, -55, 0, 16),
            FontFace = Font.new(VIS_FONT, Enum.FontWeight.Bold),
            TextSize = 13,
            TextColor3 = Color3.fromRGB(242, 242, 244),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
          }
        )
        local sub = createInstance(
          "TextLabel",
          {
            Parent = pill,
            Name = "Sub",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(43, 20),
            Size = UDim2.new(1, -55, 0, 13),
            FontFace = Font.new(VIS_FONT, Enum.FontWeight.Medium),
            TextSize = 11,
            TextColor3 = Color3.fromRGB(154, 154, 162),
            TextXAlignment = Enum.TextXAlignment.Left,
          }
        )
        entry.bb = bb
        entry.pill = pill
        entry.rim = rim
        entry.scale = scale
        entry.avatar = avatar
        entry.ring = ring
        local track = createInstance(
          "Frame",
          {
            Parent = pill,
            Name = "Health",
            Position = UDim2.fromOffset(43, 35),
            Size = UDim2.new(1, -57, 0, 2),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.86,
            BorderSizePixel = 0,
          }
        )
        createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })
        local fill = createInstance(
          "Frame",
          {
            Parent = track,
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(78, 229, 154),
            BorderSizePixel = 0,
          }
        )
        createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
        entry.name = name
        entry.sub = sub
        entry.track = track
        entry.fill = fill
      end
      local function visNameWidth(entry, text)
        entry.widths = entry.widths or {}
        local w = entry.widths[text]
        if w then
          return w
        end
        entry.widths[text] = 0
        task.spawn(function()
          local params = Instance.new("GetTextBoundsParams")
          params.Text = text
          params.Font = Font.new(VIS_FONT, Enum.FontWeight.Bold)
          params.Size = 13
          params.Width = 1000
          local ok, v = pcall(function()
            return game:GetService("TextService"):GetTextBoundsAsync(params)
          end)
          entry.widths[text] = ok and v.X or 120
        end)
        return 0
      end
      local function visPaintLabel(entry, p, char, dist, col)
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hp = 1
        if hum and hum.MaxHealth > 0 then
          hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
        end
        entry.name.Text = p.DisplayName
        entry.sub.Text = dist > 0 and (dist .. " studs") or "nearby"
        local w = math.max(visNameWidth(entry, p.DisplayName), 62)
        entry.pill.Size = UDim2.fromOffset(math.min(270, math.ceil(w * 1.15) + 57), 44)
        entry.ring.Color = col
        entry.fill.Size = UDim2.fromScale(hp, 1)
        entry.fill.BackgroundColor3 = hp > 0.6 and Color3.fromRGB(78, 229, 154)
          or hp > 0.3 and Color3.fromRGB(255, 170, 64)
          or Color3.fromRGB(255, 92, 92)
        entry.scale.Scale = math.clamp(1 - (dist - 40) / 400, 0.62, 1)
        local fade = math.clamp((dist - 80) / 500, 0, 0.45)
        entry.pill.BackgroundTransparency = 0.12 + fade
        entry.rim.Transparency = 0.86 + fade * 0.3
        entry.name.TextTransparency = fade
        entry.sub.TextTransparency = fade
        entry.avatar.ImageTransparency = fade
        entry.avatar.BackgroundTransparency = fade
        entry.ring.Transparency = fade
        entry.track.BackgroundTransparency = 0.86 + fade * 0.2
        entry.fill.BackgroundTransparency = fade
      end
      local function visEnsure(p)
        if p == _nvL.lp then
          return
        end
        if _G._nvEspTeamHidden and _G._nvEspTeamHidden(p) then
          visDestroyEntry(p)
          return
        end
        local char = p.Character
        local root = visRoot(char)
        local head = visHead(char)
        if not (char and root and head) then
          visDestroyEntry(p)
          return
        end
        local entry = vis.entries[p]
        if not entry then
          entry = {}
          vis.entries[p] = entry
        end
        local col = visColor(p)
        if vis.mode ~= "off" then
          if not entry.hl then
            local hl = createInstance(
              "Highlight",
              {
                Name = "NV_ESP_Highlight_" .. tostring(p.UserId),
                DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                Parent = _nvL.coreGui,
              }
            )
            entry.hl = hl
          end
          entry.hl.Adornee = char
          entry.hl.FillColor = col
          entry.hl.OutlineColor = col
          if vis.mode == "chams" then
            entry.hl.FillColor = col
            entry.hl.OutlineColor = col:Lerp(Color3.new(1, 1, 1), 0.55)
            entry.hl.FillTransparency = 0.68
            entry.hl.OutlineTransparency = 0
          else
            entry.hl.FillTransparency = 0.92
            entry.hl.OutlineTransparency = 0.3
          end
        else
          visDestroyGui(entry, "hl")
        end
        if vis.mode == "esp" then
          visMakeLabel(entry, p, head)
          entry.bb.Adornee = head
          local myRoot = visRoot(_nvL.lp.Character)
          local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude + 0.5) or 0
          pcall(visPaintLabel, entry, p, char, dist, col)
        else
          visDestroyGui(entry, "bb")
        end
        if vis.hitboxes then
          if not entry.box then
            local box = createInstance(
              "BoxHandleAdornment",
              {
                Name = "NV_Hitbox_" .. tostring(p.UserId),
                AlwaysOnTop = true,
                ZIndex = 10,
                Transparency = 0.52,
                Parent = _nvL.coreGui,
              }
            )
            entry.box = box
          end
          entry.box.Adornee = root
          entry.box.Color3 = col
          entry.box.Size = Vector3.new(4.5, 6.5, 3.2)
          entry.box.CFrame = CFrame.new(0, 0, 0)
        else
          visDestroyGui(entry, "box")
        end
      end
      local visRefresh = function()
        local alive = {}
        for _, p in players:GetPlayers() do
          if p ~= _nvL.lp then
            alive[p] = true
            visEnsure(p)
          end
        end
        for p in vis.entries do
          if not alive[p] then
            visDestroyEntry(p)
          end
        end
      end
      local visStopIfIdle
      local function visStart()
        if vis.conns.heartbeat then
          return
        end
        vis.conns.added = players.PlayerAdded:Connect(function(p)
          task.defer(function()
            visEnsure(p)
          end)
        end)
        vis.conns.removing = players.PlayerRemoving:Connect(visDestroyEntry)
        local acc = 0
        vis.conns.heartbeat = runService.Heartbeat:Connect(function(dt)
          acc = _nvN(acc) + _nvN(dt)
          if acc < 0.18 then
            return
          end
          acc = 0
          visRefresh()
        end)
        visRefresh()
      end
      local function visTracerLayer()
        if vis.layer and vis.layer.Parent then
          return vis.layer
        end
        local host = screen and screen.Parent
        if not host then
          return nil
        end
        vis.layer = createInstance(
          "ScreenGui",
          {
            Name = "NV_Tracers",
            IgnoreGuiInset = true,
            ResetOnSpawn = false,
            DisplayOrder = 1,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            Parent = host,
          }
        )
        return vis.layer
      end
      local function visDrawTracers()
        local cam = workspace.CurrentCamera
        local layer = visTracerLayer()
        if not (cam and layer) then
          return
        end
        local vp = cam.ViewportSize
        local origin = Vector2.new(vp.X / 2, vp.Y - 6)
        for p, entry in vis.entries do
          local char = p.Character
          local root = visRoot(char)
          local line = entry.line
          if not line or not line.Parent then
            line = createInstance(
              "Frame",
              {
                Name = "Tracer",
                AnchorPoint = Vector2.new(0.5, 0.5),
                BorderSizePixel = 0,
                BackgroundTransparency = 0.3,
                Parent = layer,
              }
            )
            entry.line = line
          end
          local show = false
          if root then
            local s2, onScreen = cam:WorldToViewportPoint(root.Position)
            if onScreen and s2.Z > 0 then
              local target = Vector2.new(s2.X, s2.Y)
              local d = target - origin
              local len = d.Magnitude
              if len > 2 then
                show = true
                local mid = origin + d / 2
                line.Position = UDim2.fromOffset(mid.X, mid.Y)
                line.Size = UDim2.fromOffset(len, 1.5)
                line.Rotation = math.deg(math.atan2(d.Y, d.X))
                line.BackgroundColor3 = visColor(p)
              end
            end
          end
          line.Visible = show
        end
      end
      local function visSetTracers(on)
        vis.tracers = on and true or false
        if vis.tracers then
          visStart()
          visRefresh()
          if not vis.conns.tracers then
            vis.conns.tracers = runService.RenderStepped:Connect(function()
              pcall(visDrawTracers)
            end)
          end
        else
          if vis.conns.tracers then
            vis.conns.tracers:Disconnect()
            vis.conns.tracers = nil
          end
          for _, entry in vis.entries do
            visDestroyGui(entry, "line")
          end
          visStopIfIdle()
        end
      end
      function visStopIfIdle()
        if vis.mode ~= "off" or vis.hitboxes or vis.tracers then
          return
        end
        for _, c in vis.conns do
          pcall(function()
            c:Disconnect()
          end)
        end
        vis.conns = {}
        for p in vis.entries do
          visDestroyEntry(p)
        end
      end
      local function visSetMode(mode)
        vis.mode = mode
        if mode ~= "off" then
          visStart()
          visRefresh()
        else
          for _, entry in vis.entries do
            visDestroyGui(entry, "hl")
            visDestroyGui(entry, "bb")
          end
          visStopIfIdle()
        end
      end
      local function visSetHitboxes(on)
        vis.hitboxes = on
        if on then
          visStart()
          visRefresh()
        else
          for _, entry in vis.entries do
            visDestroyGui(entry, "box")
          end
          visStopIfIdle()
        end
      end
      _G._visSetMode = visSetMode
      _G._visSetHitboxes = visSetHitboxes
      _G._visSetTracers = visSetTracers
      _G._visGetTracers = function()
        return vis.tracers
      end
      _G._visGetMode = function()
        return vis.mode
      end
      _G._visRefresh = visRefresh
      reg("esp", "Open ESP panel", "", { "wallhack", "wh" }, function()
        _G._nvEnsurePanel("_espPanel", _G._initEspPanel or _initEspPanel)
        if _G._espPanel then
          _G._espPanel.Visible = not _G._espPanel.Visible
        end
      end)
      reg("unesp", "Disable ESP", "", { "unwh", "noesp" }, function()
        if _G._nvEspSetEnable then
          pcall(_G._nvEspSetEnable, false, true)
        end
      end)
      reg("aimbot", "Open Aimbot panel", "", { "aim" }, function()
        _G._nvEnsurePanel("_aimbotPanel", _G._initAimbotPanel or _initAimbotPanel)
        if _G._aimbotPanel then
          _G._aimbotPanel.Visible = not _G._aimbotPanel.Visible
        end
      end)
      reg("unaimbot", "Disable aimbot", "", { "unaim", "noaim" }, function()
        if _G._nvAimbotSetEnable then
          pcall(_G._nvAimbotSetEnable, false, true)
        end
      end)
    end
    reg("jerk", "Equip jerk tool", "", function()
      local char = _nvL.lp.Character
      local backpack = _nvL.lp:FindFirstChildWhichIsA("Backpack")
      local humanoid = char and char:FindFirstChildWhichIsA("Humanoid")
      if not humanoid or not backpack then
        return
      end
      local tool =
        createInstance("Tool", { Name = "Jerk Off", RequiresHandle = false, Parent = backpack })
      local jorkin = false
      local track = nil
      local function stopJ()
        jorkin = false
        if track then
          track:Stop()
          track = nil
        end
      end
      tool.Equipped:Connect(function()
        jorkin = true
      end)
      tool.Unequipped:Connect(stopJ)
      humanoid.Died:Connect(stopJ)
      task.spawn(function()
        while task.wait(0.05) do
          if not jorkin then
            continue
          end
          local isR15 = char:FindFirstChildOfClass("Humanoid")
            and char:FindFirstChildOfClass("Humanoid").RigType == Enum.HumanoidRigType.R15
          if not track then
            local anim = createInstance(
              "Animation",
              { AnimationId = not isR15 and "rbxassetid://72042024" or "rbxassetid://698251653" }
            )
            track = humanoid:LoadAnimation(anim)
          end
          track:Play()
          track:AdjustSpeed(isR15 and 0.7 or 0.65)
          track.TimePosition = 0.6
          task.wait(0.1)
          while track and track.TimePosition < (not isR15 and 0.65 or 0.7) do
            task.wait(0.1)
          end
          if track then
            track:Stop()
            track = nil
          end
        end
      end)
    end)
    local _cmdWearItems = {}
    do
      local wornAccessories = {}
      local function disableCollision(part)
        pcall(function()
          part.CanCollide = false
          part.Massless = true
        end)
      end
      local function findAttachment(rootPart, name)
        for _, d in rootPart:GetDescendants() do
          if d:IsA("Attachment") and d.Name == name then
            return d
          end
        end
        return
      end
      local function weldHandle(parentPart, handle, c0, c1)
        for _, w in handle:GetChildren() do
          if w:IsA("Weld") or w:IsA("Motor6D") then
            w:Destroy()
          end
        end
        local weld = createInstance(
          "Weld",
          {
            Part0 = parentPart,
            Part1 = handle,
            C0 = c0 or CFrame.new(),
            C1 = c1 or CFrame.new(),
            Parent = parentPart,
          }
        )
        return weld
      end
      local function attachAccessory(itemId)
        local char = _nvL.lp.Character
        if not char then
          return nil
        end
        local head = char:FindFirstChild("Head")
        if not head then
          return nil
        end
        local ok, objs = pcall(function()
          return game:GetObjects("rbxassetid://" .. tostring(itemId))
        end)
        if not ok or not objs or not objs[1] then
          return nil
        end
        local accessory = objs[1]
        if not accessory:IsA("Accessory") and not accessory:IsA("Hat") then
          accessory = objs[1]:FindFirstChildOfClass("Accessory")
            or objs[1]:FindFirstChildOfClass("Hat")
          if not accessory then
            return nil
          end
        end
        local handle = accessory:FindFirstChild("Handle")
        if not handle then
          return nil
        end
        disableCollision(handle)
        for _, p in accessory:GetDescendants() do
          if p:IsA("BasePart") then
            disableCollision(p)
          end
        end
        local weld
        local att = handle:FindFirstChildOfClass("Attachment")
        if att then
          local parentAtt = findAttachment(head, att.Name)
          if parentAtt then
            weld = weldHandle(head, handle, parentAtt.CFrame, att.CFrame)
          else
            weld = weldHandle(head, handle, CFrame.new(), att.CFrame)
          end
        else
          local ap = accessory:FindFirstChild("AttachmentPoint")
          weld = weldHandle(head, handle, CFrame.new(0, 0.5, 0), ap and ap.CFrame or CFrame.new())
        end
        accessory.Parent = char
        task.defer(function()
          if handle and handle.Parent then
            disableCollision(handle)
          end
        end)
        return accessory, weld
      end
      reg("wear", "Wear a hat/accessory by asset ID", "<s>", function(a)
        if not a[2] or not tonumber(a[2]) then
          _nvL.notify("Wear", "Usage: wear <asset id>")
          return
        end
        local id = tonumber(a[2])
        _nvL.notify("Wear", "Loading " .. id .. "...")
        task.spawn(function()
          local acc, weld = attachAccessory(id)
          if not acc then
            _nvL.notify("Wear", "Failed ,  check the asset ID")
            return
          end
          wornAccessories[#wornAccessories + 1] = {
            accessory = acc,
            weld = weld,
          }
          _nvL.notify("Wear", "Wearing " .. id)
        end)
      end)
      reg("unwear", "Remove all worn accessories", "", function()
        if #wornAccessories == 0 then
          _nvL.notify("Wear", "Nothing to remove")
          return
        end
        local count = #wornAccessories
        for _, entry in wornAccessories do
          pcall(function()
            if entry.weld then
              entry.weld:Destroy()
            end
          end)
          pcall(function()
            if entry.accessory then
              entry.accessory:Destroy()
            end
          end)
        end
        wornAccessories = {}
        _nvL.notify("Wear", "Removed " .. count .. " item" .. (count ~= 1 and "s" or ""))
      end)
      reg("clearwearing", "Remove all worn accessories", "", function()
        if #wornAccessories == 0 then
          _nvL.notify("Wear", "Nothing to remove")
          return
        end
        local count = #wornAccessories
        for _, entry in wornAccessories do
          pcall(function()
            if entry.weld then
              entry.weld:Destroy()
            end
          end)
          pcall(function()
            if entry.accessory then
              entry.accessory:Destroy()
            end
          end)
        end
        wornAccessories = {}
        _nvL.notify("Wear", "Removed " .. count .. " item" .. (count ~= 1 and "s" or ""))
      end)
    end
    reg("clip", "Disable noclip", "", function()
      _G._nvMove.setNoclip("user", false)
      local prof = _G._nv_profileRuntime
      if prof and prof.drop then
        prof:drop("noclip")
      end
    end)
    reg("unfollow", "Stop following player", "", function()
      _nvL.walktoActive = false
    end)
    reg("join", "Join server by Job ID", "<s>", function(a)
      local jobId = a[2]
      if not jobId or #jobId < 8 then
        return
      end
      pcall(function()
        teleportService:TeleportToPlaceInstance(game.PlaceId, jobId, _nvL.lp)
      end)
    end)
    reg("discord", "Copy Discord invite", "", function()
      pcall(function()
        local cb = setclipboard or toclipboard
        if cb then
          cb("discord.gg/NZJVrbXhup")
        end
      end)
      _nvL.notify("Discord", "Copied discord.gg/NZJVrbXhup")
    end)
    reg("xnotify", "Persistent notification (click X to dismiss)", "<t>", { "xn" }, function(a)
      local title = a[2]
      local body = table.concat(a, " ", 3)
      if not title or title == "" then
        _nvL.xnotify("Notice", "No message given")
        return
      end
      if body == "" then
        _nvL.xnotify("Notice", title)
      else
        _nvL.xnotify(title, body)
      end
    end)
    reg("generate", "Generate an item", "<n>", function(a)
      local name = table.concat(a, " ", 2)
      if name == "" then
        _nvL.notify("Generate", "no item name given")
        return
      end
      pcall(function()
        game
          :GetService("ReplicatedStorage")
          :WaitForChild("event_generation")
          :FireServer(name, Vector3.new(2000, 2000, 2000))
      end)
      _nvL.notify("Generate", name)
    end)
    reg("jobid", "Copy a join link for your current server", "", function()
      local link = "roblox://placeId="
        .. tostring(game.PlaceId)
        .. "&gameInstanceId="
        .. tostring(game.JobId)
      pcall(setclipboard, link)
      _nvL.notify("Job ID", "Join link copied! Paste it in chat to share.")
    end)
    reg("muteallvc", "Mute all voice chat", "", { "mavc" }, function()
      for _, p in players:GetPlayers() do
        if p ~= _nvL.lp then
          pcall(function()
            game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, true)
          end)
        end
      end
    end)
    reg("unmuteallvc", "Unmute all voice chat", "", { "umavc" }, function()
      for _, p in players:GetPlayers() do
        pcall(function()
          game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, false)
        end)
      end
    end)
    local function getBestListenPart(char)
      if not char then
        return nil
      end
      local hum = char:FindFirstChildOfClass("Humanoid")
      if hum and hum.RootPart then
        return hum.RootPart
      end
      if char.PrimaryPart then
        return char.PrimaryPart
      end
      for _, name in { "HumanoidRootPart", "UpperTorso", "Torso", "Head" } do
        local p = char:FindFirstChild(name)
        if p and p:IsA("BasePart") then
          return p
        end
      end
      for _, d in char:GetDescendants() do
        if d:IsA("BasePart") then
          return d
        end
      end
      return nil
    end
    reg("listen", "Listen to player's voice chat", "<p>", function(a)
      if _G._nvListenConn then
        pcall(function()
          _G._nvListenConn:Disconnect()
        end)
        _G._nvListenConn = nil
      end
      local targets = findPlayers(a[2])
      if #targets == 0 then
        return
      end
      local plr = targets[1]
      local ss = game:GetService("SoundService")
      _G._nvListenConn = game:GetService("RunService").Heartbeat:Connect(function()
        pcall(function()
          local char = plr.Character
          local part = getBestListenPart(char)
          if part then
            ss:SetListener(Enum.ListenerType.ObjectPosition, part)
          end
        end)
      end)
      _nvL.notify("Listen", "Listening to " .. plr.DisplayName)
    end)
    reg("unlisten", "Reset voice chat listener", "", function()
      if _G._nvListenConn then
        pcall(function()
          _G._nvListenConn:Disconnect()
        end)
        _G._nvListenConn = nil
      end
      pcall(function()
        game:GetService("SoundService"):SetListener(Enum.ListenerType.Camera)
      end)
      _nvL.notify("Listen", "Stopped listening")
    end)
    local _nvVcBoost = _G._nvVcBoost or {}
    _G._nvVcBoost = _nvVcBoost
    local _nvVcSel = _G._nvVcSel or {}
    _G._nvVcSel = _nvVcSel
    _G._nvVcGain = tonumber(_G._nvVcGain) or 3
    _G._nvVcEnabled = _G._nvVcEnabled == true
    local function nvVcRef(obj)
      if obj == nil then
        return nil
      end
      if typeof(cloneref) == "function" then
        local ok, v = pcall(cloneref, obj)
        if ok and v ~= nil then
          return v
        end
      end
      return obj
    end
    local function nvVcFindInput(plr)
      if not plr then
        return nil
      end
      local function scan(root)
        if not root then
          return nil
        end
        local inp = nil
        pcall(function()
          inp = root:FindFirstChildWhichIsA("AudioDeviceInput", true)
        end)
        if inp then
          return nvVcRef(inp)
        end
        return nil
      end
      local found = scan(plr)
      if found then
        return found
      end
      local char = nil
      pcall(function()
        char = plr.Character
      end)
      found = scan(char)
      if found then
        return found
      end
      return nil
    end
    local function nvVcUseAudioApi()
      local result = nil
      pcall(function()
        local vcs = nvVcRef(game:GetService("VoiceChatService"))
        if not vcs then
          return
        end
        local use = vcs.UseAudioApi
        local roll = Enum.AudioApiRollout
        if use == roll.Disabled then
          result = false
        elseif use == roll.Enabled then
          result = true
        end
      end)
      return result
    end
    local function nvVcAnyInput()
      local found = false
      pcall(function()
        for _, p in players:GetPlayers() do
          if nvVcFindInput(p) then
            found = true
            return
          end
        end
      end)
      return found
    end
    local function nvVcPlaybackValue()
      local gain = math.clamp(tonumber(_G._nvVcGain) or 3, 0.1, 3)
      return math.clamp(gain * 10, 1, 30)
    end
    local function nvVcWritePlayback(plr, vol)
      if not plr then
        return false
      end
      return pcall(function()
        plr.VoiceChatVolume = vol
      end)
    end
    local function nvVcPlaybackWorks()
      local ok = false
      pcall(function()
        local p = _nvL.lp
        if not p then
          local list = players:GetPlayers()
          p = list[1]
        end
        if not p then
          return
        end
        local cur = p.VoiceChatVolume
        p.VoiceChatVolume = cur
        ok = true
      end)
      return ok
    end
    local _nvVcToldNoApi = false
    local function nvVcWarnIfUnsupported()
      local api = nvVcUseAudioApi()
      if api == true or nvVcAnyInput() then
        return false
      end
      if nvVcPlaybackWorks() then
        return false
      end
      if api == false then
        if not _nvVcToldNoApi then
          _nvVcToldNoApi = true
          _nvL.notify(
            "VCBooster",
            [[This game uses internal voice chat. Volume boost needs the Audio API.]]
          )
        end
        return true
      end
      if not _nvVcToldNoApi then
        _nvVcToldNoApi = true
        _nvL.notify(
          "VCBooster",
          [[No Audio API voice devices found. This game may use internal voice chat, which cannot be boosted.]]
        )
      end
      return true
    end
    local function nvVcClear(uid)
      local e = _nvVcBoost[uid]
      if not e then
        return
      end
      pcall(function()
        if e.input and e.origVol ~= nil then
          e.input.Volume = e.origVol
        end
      end)
      pcall(function()
        if e.plr and e.origPlayback ~= nil then
          e.plr.VoiceChatVolume = e.origPlayback
        end
      end)
      pcall(function()
        if e.folder then
          e.folder:Destroy()
        end
      end)
      pcall(function()
        if e.leaveConn then
          e.leaveConn:Disconnect()
        end
      end)
      _nvVcBoost[uid] = nil
    end
    local function nvVcApplyGain()
      local gain = tonumber(_G._nvVcGain) or 3
      gain = math.clamp(gain, 0.1, 3)
      local playVol = math.clamp(gain * 10, 1, 30)
      for _, e in _nvVcBoost do
        pcall(function()
          if e.fader then
            e.fader.Volume = gain
          end
          if e.input then
            e.input.Volume = gain
          end
          if e.mode == "playback" and e.plr then
            e.plr.VoiceChatVolume = playVol
          end
        end)
      end
    end
    local _nvVcPlayConn = nil
    local function nvVcSyncPlayLoop()
      local need = false
      pcall(function()
        for _, e in _nvVcBoost do
          if e.mode == "playback" then
            need = true
            return
          end
        end
      end)
      if need then
        if not _nvVcPlayConn then
          _nvVcPlayConn = runService.Heartbeat:Connect(function()
            local playVol = nvVcPlaybackValue()
            for _, e in _nvVcBoost do
              if e.mode == "playback" and e.plr then
                pcall(function()
                  e.plr.VoiceChatVolume = playVol
                end)
              end
            end
          end)
        end
      elseif _nvVcPlayConn then
        pcall(function()
          _nvVcPlayConn:Disconnect()
        end)
        _nvVcPlayConn = nil
      end
    end
    local function nvVcBoostPlayer(plr)
      if not plr or plr == _nvL.lp then
        return false, "self"
      end
      nvVcClear(plr.UserId)
      pcall(function()
        game:GetService("VoiceChatInternal"):SubscribePause(plr.UserId, false)
      end)
      local input = nvVcFindInput(plr)
      local leaveConn = nil
      pcall(function()
        leaveConn = players.PlayerRemoving:Connect(function(leaving)
          if leaving == plr then
            nvVcClear(plr.UserId)
            _nvVcSel[plr.UserId] = nil
            if _G._nvVcBoosterRefresh then
              pcall(_G._nvVcBoosterRefresh)
            end
            nvVcSyncPlayLoop()
          end
        end)
      end)
      if not input then
        local origPlayback = nil
        pcall(function()
          origPlayback = plr.VoiceChatVolume
        end)
        if not nvVcWritePlayback(plr, nvVcPlaybackValue()) then
          pcall(function()
            if leaveConn then
              leaveConn:Disconnect()
            end
          end)
          return false, "noapi"
        end
        _nvVcBoost[plr.UserId] =
          { plr = plr, mode = "playback", origPlayback = origPlayback, leaveConn = leaveConn }
        nvVcSyncPlayLoop()
        return true
      end
      local gain = math.clamp(tonumber(_G._nvVcGain) or 3, 0.1, 3)
      local origVol = 1
      pcall(function()
        origVol = input.Volume
      end)
      pcall(function()
        input.Volume = gain
      end)
      pcall(function()
        input.Muted = false
      end)
      local parent = nil
      pcall(function()
        parent = _nvL.lp:FindFirstChildOfClass("PlayerGui")
      end)
      if not parent then
        parent = workspace
      end
      local folder =
        createInstance("Folder", { Name = "NVVCBoost_" .. tostring(plr.UserId), Parent = parent })
      local fader = createInstance("AudioFader", { Name = "Fader", Volume = gain, Parent = folder })
      local output = createInstance("AudioDeviceOutput", { Name = "Out" })
      pcall(function()
        output.Player = _nvL.lp
      end)
      output.Parent = folder
      local w1 = createInstance(
        "Wire",
        {
          SourceInstance = input,
          SourceName = "Output",
          TargetInstance = fader,
          TargetName = "Input",
          Parent = folder,
        }
      )
      local w2 = createInstance("Wire", {
        SourceInstance = fader,
        SourceName = "Output",
        TargetInstance = output,
        TargetName = "Input",
        Parent = folder,
      })
      _nvVcBoost[plr.UserId] =
        { input = input, origVol = origVol, folder = folder, fader = fader, leaveConn = leaveConn }
      nvVcSyncPlayLoop()
      return true
    end
    local function nvVcSetEnabled(on, fireUi)
      _G._nvVcEnabled = on and true or false
      if _G._nvVcEnabled then
        nvVcWarnIfUnsupported()
        local noApi = 0
        for uid in _nvVcSel do
          local plr = nil
          pcall(function()
            plr = players:GetPlayerByUserId(uid)
          end)
          if plr then
            local ok, reason = nvVcBoostPlayer(plr)
            if not ok and reason == "noapi" then
              noApi = noApi + 1
            end
          end
        end
        if noApi > 0 and not _nvVcToldNoApi then
          _nvVcToldNoApi = true
          _nvL.notify(
            "VCBooster",
            [[This game uses internal voice chat. Volume boost needs the Audio API.]]
          )
        end
      else
        for uid in _nvVcBoost do
          nvVcClear(uid)
        end
        nvVcSyncPlayLoop()
      end
      if fireUi and _G._nvVcSetEnableUi then
        pcall(_G._nvVcSetEnableUi, _G._nvVcEnabled)
      end
    end
    local _nvVcUiConns = {}
    local function nvVcUnloadUi()
      pcall(function()
        for i = 1, #_nvVcUiConns do
          local c = _nvVcUiConns[i]
          if c then
            pcall(function()
              c:Disconnect()
            end)
          end
          _nvVcUiConns[i] = nil
        end
      end)
      _G._nvVcSetEnableUi = nil
      _G._nvVcBoosterRefresh = nil
      _G._nvVcBoosterRebuild = nil
      local pnl = _G._vcBoosterPanel
      _G._vcBoosterPanel = nil
      if pnl then
        pcall(function()
          pnl:Destroy()
        end)
      end
    end
    pcall(function()
      local oldPnl = _G._vcBoosterPanel
      _G._vcBoosterPanel = nil
      _G._nvVcBoosterRebuild = nil
      if oldPnl then
        oldPnl:Destroy()
      end
    end)
    _initVcBoosterPanel = function()
      if
        _G._vcBoosterPanel
        and _G._vcBoosterPanel.Parent
        and type(_G._nvVcBoosterRebuild) == "function"
      then
        return
      end
      _G._vcBoosterPanel = nil
      pcall(function()
        local pnl = makeFloatingPanel(280, 410, 0.5, 0.42)
        pnl.Name = "VcBoosterPanel"
        pnl.BackgroundTransparency = 0
        _G._vcBoosterPanel = pnl
        local bar = makePanelTitleBar(pnl, "VCBOOSTER", function()
          pcall(nvVcUnloadUi)
        end)
        pcall(function()
          if _cs and _cs.makePanelDraggable then
            _cs.makePanelDraggable(pnl, bar)
          end
        end)
        local pk = _G._nv_popC
        local vcBody = pk.body(pnl)
        local enableCard = pk.group(vcBody, 0, 101)
        local enRow =
          pk.row(enableCard, 0, 48, "Enable", "Louder voices for who you pick", "speaker")
        local setSwitch = pk.switch(enRow, _G._nvVcEnabled)
        local enHit = enRow
        _G._nvVcSetEnableUi = function(on)
          pcall(setSwitch, on and true or false, true)
        end
        enHit.MouseButton1Click:Connect(function()
          nvVcSetEnabled(not _G._nvVcEnabled, false)
          pcall(setSwitch, _G._nvVcEnabled, true)
          _nvL.notify("VCBooster", _G._nvVcEnabled and "Enabled" or "Disabled")
        end)
        pk.line(enableCard, 48)
        pk.slider(
          enableCard,
          53,
          "Volume",
          math.clamp(math.round((_G._nvVcGain or 3) * 10), 1, 30),
          1,
          30,
          function(v)
            _G._nvVcGain = v * 0.1
            nvVcApplyGain()
          end,
          function(v)
            return string.format("%.1fx", v * 0.1)
          end
        )
        local searchBox = pk.field(
          vcBody,
          UDim2.fromOffset(0, 111),
          UDim2.new(1, 0, 0, 36),
          "Search players",
          "",
          "search"
        )
        searchBox.ClearTextOnFocus = false
        local scrollBox = pk.group(vcBody, 157, 0)
        scrollBox.Size = UDim2.new(1, 0, 1, -157)
        scrollBox.ClipsDescendants = true
        local scroll = createInstance(
          "ScrollingFrame",
          {
            Parent = scrollBox,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 0,
            ScrollBarImageColor3 = C.ACCENT,
            ScrollBarImageTransparency = 0.6,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
          }
        )
        pcall(function()
          scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        end)
        scroll.ZIndex = 21
        local listLayout = createInstance(
          "UIListLayout",
          { Parent = scroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0) }
        )
        local uiPadding = createInstance(
          "UIPadding",
          {
            Parent = scroll,
            PaddingTop = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 4),
          }
        )
        local items = {}
        local emptyLbl = pk.label(
          scrollBox,
          "Loading players",
          Enum.Font.GothamMedium,
          12,
          pk.SUBTLE,
          UDim2.new(0.5, 0, 0.5, 0),
          UDim2.new(1, -24, 0, 36),
          Enum.TextXAlignment.Center
        )
        emptyLbl.AnchorPoint = Vector2.new(0.5, 0.5)
        emptyLbl.Visible = true
        local function paintBox(box, on, animate)
          if not box then
            return
          end
          pcall(function()
            local st = box:FindFirstChildOfClass("UIStroke")
            local mark = box:FindFirstChild("Mark")
            local ti = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local function set(obj, prop, value)
              if not obj then
                return
              end
              if animate and obj.Parent then
                tween(obj, ti, { [prop] = value })
              else
                obj[prop] = value
              end
            end
            set(box, "BackgroundTransparency", on and 0 or 1)
            set(st, "Transparency", on and 1 or 0.7)
            set(mark, "ImageTransparency", on and 0 or 1)
          end)
        end
        local function setTarget(plr, on)
          if not plr then
            return
          end
          local sel = _G._nvVcSel
          if type(sel) ~= "table" then
            sel = {}
            _G._nvVcSel = sel
          end
          local uid = 0
          pcall(function()
            uid = plr.UserId
          end)
          if uid == 0 then
            return
          end
          if on then
            sel[uid] = true
            if _G._nvVcEnabled then
              pcall(nvVcBoostPlayer, plr)
            end
          else
            sel[uid] = nil
            pcall(nvVcClear, uid)
          end
        end
        local function makePlayerRow(plr)
          local row = createInstance(
            "Frame",
            {
              BackgroundColor3 = Color3.new(1, 1, 1),
              BackgroundTransparency = 1,
              BorderSizePixel = 0,
              Size = UDim2.new(1, 0, 0, 46),
              Visible = true,
              ZIndex = 21,
            }
          )
          createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 12) })
          local face = createInstance(
            "ImageLabel",
            {
              Parent = row,
              BackgroundColor3 = Color3.fromRGB(40, 40, 44),
              BorderSizePixel = 0,
              Position = UDim2.new(0, 10, 0.5, -15),
              Size = UDim2.new(0, 30, 0, 30),
              ZIndex = 22,
            }
          )
          createInstance("UICorner", { Parent = face, CornerRadius = UDim.new(1, 0) })
          pcall(function()
            _G._nv_setThumb(face, plr.UserId, "AvatarHeadShot", 48)
          end)
          local box = createInstance(
            "Frame",
            {
              Parent = row,
              Name = "Check",
              AnchorPoint = Vector2.new(1, 0.5),
              Position = UDim2.new(1, -12, 0.5, 0),
              Size = UDim2.new(0, 22, 0, 22),
              BackgroundColor3 = pk.PILL,
              BackgroundTransparency = 1,
              BorderSizePixel = 0,
              ZIndex = 22,
            }
          )
          createInstance("UICorner", { Parent = box, CornerRadius = UDim.new(1, 0) })
          local bst = createInstance(
            "UIStroke",
            {
              Parent = box,
              Color = Color3.new(1, 1, 1),
              Thickness = 1.5,
              Transparency = 0.7,
              ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }
          )
          local mark = pk.icon(box, "check", 14, 4, 4, pk.INK)
          mark.Name = "Mark"
          mark.ImageTransparency = 1
          local nameLbl = createInstance(
            "TextLabel",
            {
              Parent = row,
              BackgroundTransparency = 1,
              Position = UDim2.new(0, 50, 0, 6),
              Size = UDim2.new(1, -92, 0, 16),
              Font = Enum.Font.GothamBold,
              TextSize = 13,
              TextColor3 = C.TEXT,
              TextXAlignment = Enum.TextXAlignment.Left,
              TextTruncate = Enum.TextTruncate.AtEnd,
              Active = false,
            }
          )
          local dispName, userName = "Player", ""
          pcall(function()
            dispName = plr.DisplayName or plr.Name or "Player"
            userName = plr.Name or ""
          end)
          nameLbl.Text = dispName
          nameLbl.ZIndex = 22
          pk.label(
            row,
            userName ~= "" and ("@" .. userName) or "",
            Enum.Font.GothamMedium,
            11,
            pk.SUBTLE,
            UDim2.new(0, 50, 0, 24),
            UDim2.new(1, -92, 0, 14)
          )
          local hit = createInstance("TextButton", {
            Parent = row,
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 23,
          })
          hit.MouseEnter:Connect(function()
            tween(row, TweenInfo.new(0.15), { BackgroundTransparency = 0.95 })
          end)
          hit.MouseLeave:Connect(function()
            tween(row, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
          end)
          local function selected()
            local sel = _G._nvVcSel
            local uid = 0
            pcall(function()
              uid = plr.UserId
            end)
            return type(sel) == "table" and sel[uid] == true
          end
          local function refresh()
            pcall(paintBox, box, selected(), false)
            pcall(function()
              local dName = plr.DisplayName or plr.Name or dispName
              if dName and dName ~= "" then
                nameLbl.Text = dName
              end
            end)
          end
          hit.MouseButton1Click:Connect(function()
            local on = not selected()
            setTarget(plr, on)
            pcall(paintBox, box, on, true)
          end)
          pcall(refresh)
          local pUid = 0
          pcall(function()
            pUid = plr.UserId
          end)
          return { plr = plr, uid = pUid, name = dispName, user = userName, row = row, refresh = refresh }
        end
        local function refreshSearch()
          local q = string.lower(searchBox.Text or "")
          local shown = 0
          for _, it in items do
            local n = string.lower(it.name or "")
            local u = string.lower(it.user or "")
            local show = (q == "") or string.find(n, q, 1, true) or string.find(u, q, 1, true)
            if it.row then
              it.row.Visible = show and true or false
              if show then
                shown = shown + 1
              end
            end
          end
          if emptyLbl then
            if #items == 0 then
              emptyLbl.Text = "No other players in this server"
              emptyLbl.Visible = true
            elseif shown == 0 then
              emptyLbl.Text = "No matching players"
              emptyLbl.Visible = true
            else
              emptyLbl.Visible = false
            end
          end
        end
        local function collectServerPlayers()
          local plrs = nil
          pcall(function()
            plrs = players
          end)
          if not plrs then
            pcall(function()
              plrs = game:GetService("Players")
            end)
          end
          if not plrs then
            return {}
          end
          local myPlr = nil
          pcall(function()
            myPlr = _nvL.lp
          end)
          if not myPlr then
            pcall(function()
              myPlr = plrs.LocalPlayer
            end)
          end
          local myId = 0
          pcall(function()
            if myPlr then
              myId = myPlr.UserId or 0
            end
          end)
          local seen, out = {}, {}
          local function add(p)
            if not p then
              return
            end
            local uid = nil
            pcall(function()
              uid = p.UserId
            end)
            if not uid or uid == 0 or seen[uid] then
              return
            end
            if myId ~= 0 and uid == myId then
              return
            end
            local isSelf = false
            pcall(function()
              if myPlr and p == myPlr then
                isSelf = true
              end
            end)
            if isSelf then
              return
            end
            seen[uid] = true
            out[#out + 1] = p
          end
          pcall(function()
            for _, p in plrs:GetPlayers() do
              pcall(add, p)
            end
          end)
          if #out == 0 then
            pcall(function()
              for _, p in plrs:GetChildren() do
                pcall(function()
                  if p:IsA("Player") then
                    add(p)
                  end
                end)
              end
            end)
          end
          if #out == 0 then
            pcall(function()
              local freshPlrs = game:GetService("Players")
              for _, p in freshPlrs:GetPlayers() do
                pcall(add, p)
              end
            end)
          end
          return out
        end
        local function rebuildPlayers()
          pcall(function()
            for _, it in items do
              pcall(function()
                if it.row then
                  it.row:Destroy()
                end
              end)
            end
          end)
          items = {}
          local list = {}
          pcall(function()
            list = collectServerPlayers() or {}
          end)
          for _, p in list do
            pcall(function()
              local rec = makePlayerRow(p)
              if type(rec) == "table" and rec.row then
                rec.row.Visible = true
                rec.row.Parent = scroll
                items[#items + 1] = rec
              end
            end)
          end
          pcall(function()
            table.sort(items, function(a, b)
              return string.lower(a.name or "") < string.lower(b.name or "")
            end)
            for i, it in items do
              if it.row then
                it.row.LayoutOrder = i
              end
            end
          end)
          pcall(refreshSearch)
        end
        _G._nvVcBoosterRefresh = function()
          pcall(function()
            for _, it in items do
              if it.refresh then
                it.refresh()
              end
            end
          end)
        end
        _G._nvVcBoosterRebuild = rebuildPlayers
        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
          pcall(refreshSearch)
        end)
        pcall(function()
          local plrs = players or game:GetService("Players")
          _nvVcUiConns[#_nvVcUiConns + 1] = plrs.PlayerAdded:Connect(function()
            task.defer(function()
              pcall(rebuildPlayers)
            end)
          end)
          _nvVcUiConns[#_nvVcUiConns + 1] = plrs.PlayerRemoving:Connect(function()
            task.defer(function()
              pcall(rebuildPlayers)
            end)
          end)
          _nvVcUiConns[#_nvVcUiConns + 1] = pnl
            :GetPropertyChangedSignal("Visible")
            :Connect(function()
              if pnl.Visible then
                task.defer(function()
                  pcall(rebuildPlayers)
                end)
              end
            end)
          _nvVcUiConns[#_nvVcUiConns + 1] = pnl.AncestryChanged:Connect(function(_, parent)
            if not parent then
              pcall(nvVcUnloadUi)
            end
          end)
        end)
        pcall(rebuildPlayers)
        task.defer(function()
          pcall(rebuildPlayers)
        end)
        task.delay(1, function()
          pcall(rebuildPlayers)
        end)
        task.delay(3, function()
          pcall(rebuildPlayers)
        end)
        pcall(function()
          _nvL.applyThemeTo(pnl)
        end)
      end)
      if not _G._vcBoosterPanel then
        pcall(function()
          _nvL.notify("VCBooster", "Panel failed")
        end)
      end
    end
    _G._initVcBoosterPanel = _initVcBoosterPanel
    reg("vcbooster", "Open voice chat booster", "<p>", { "vcboost", "boostvc" }, function(a)
      pcall(function()
        local rest = table.concat(a or {}, " ", 2)
        rest = rest:match("^%s*(.-)%s*$") or ""
        local pnl = _G._vcBoosterPanel
        if rest == "" and pnl and pnl.Parent and pnl.Visible then
          nvVcUnloadUi()
          return
        end
        if not (pnl and pnl.Parent) or type(_G._nvVcBoosterRebuild) ~= "function" then
          pcall(nvVcUnloadUi)
          local fn = _G._initVcBoosterPanel or _initVcBoosterPanel
          if type(fn) == "function" then
            fn()
          end
        end
        local targets = collectPlayers(a)
        if #targets > 0 then
          for _, p in targets do
            if p ~= _nvL.lp then
              _nvVcSel[p.UserId] = true
            end
          end
          nvVcSetEnabled(true, true)
          if _G._nvVcBoosterRefresh then
            pcall(_G._nvVcBoosterRefresh)
          end
        end
        if _G._vcBoosterPanel then
          _G._vcBoosterPanel.Visible = true
        end
        if _G._nvVcBoosterRebuild then
          pcall(_G._nvVcBoosterRebuild)
        end
        pcall(nvVcWarnIfUnsupported)
      end)
    end)
    reg(
      "unvcbooster",
      "Stop boosting voice chat volume",
      "<p>",
      { "unvcboost", "unboostvc" },
      function(a)
        pcall(function()
          local rest = table.concat(a or {}, " ", 2)
          rest = rest:match("^%s*(.-)%s*$") or ""
          if rest == "" then
            _nvClear(_nvVcSel)
            nvVcSetEnabled(false, true)
          else
            local targets = collectPlayers(a)
            for _, p in targets do
              _nvVcSel[p.UserId] = nil
              nvVcClear(p.UserId)
            end
          end
          if _G._nvVcBoosterRefresh then
            pcall(_G._nvVcBoosterRefresh)
          end
          _nvL.notify("VCBooster", "Stopped boosting")
        end)
      end
    )
  end
end

]===] }
	NVSRC[#NVSRC + 1] = { "m092_aM", [===[
return function(env)
  local C = env.C
  local _cs = env._cs
  local _nvL = env._nvL
  local _orbs = env._orbs
  local createInstance = env.createInstance
  local findPlayers = env.findPlayers
  local getRootPart = env.getRootPart
  local mouse = env.mouse
  local reg = env.reg
  local runService = env.runService
  local spec = env.spec
  local stopOrbit = env.stopOrbit
  local userInputService = env.userInputService
  reg("ftp", "Teleport to mouse (F key)", "", { "mousetp" }, function()
    _cs.ftpOn = true
    if _cs.ftpConn then
      _cs.ftpConn:Disconnect()
    end
    _cs.ftpConn = userInputService.InputBegan:Connect(function(i, gp)
      if gp then
        return
      end
      if i.KeyCode == Enum.KeyCode.F then
        pcall(function()
          local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
          if hrp then
            hrp.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
          end
        end)
      end
    end)
  end)
  reg("unftp", "Disable FTP", "", function()
    _cs.ftpOn = false
    if _cs.ftpConn then
      _cs.ftpConn:Disconnect()
      _cs.ftpConn = nil
    end
  end)
  do
    local tpToolInstance = nil
    local tpToolConn = nil
    reg("tptool", "Equip click-to-teleport tool", "", { "tpt" }, function()
      if tpToolInstance and tpToolInstance.Parent then
        tpToolInstance:Destroy()
      end
      if tpToolConn then
        tpToolConn:Disconnect()
        tpToolConn = nil
      end
      local backpack = _nvL.lp:FindFirstChildWhichIsA("Backpack")
      local _char = _nvL.lp.Character
      if not backpack then
        return
      end
      local tool = createInstance(
        "Tool",
        {
          Name = "TP Tool",
          RequiresHandle = false,
          ToolTip = "Click anywhere to teleport there",
          Parent = backpack,
        }
      )
      tpToolInstance = tool
      tpToolConn = tool.Activated:Connect(function()
        pcall(function()
          local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
          if not hrp then
            return
          end
          local target = mouse.Hit.Position + Vector3.new(0, 3, 0)
          hrp.CFrame = CFrame.new(target)
        end)
      end)
      tool.AncestryChanged:Connect(function()
        if not tool.Parent then
          if tpToolConn then
            tpToolConn:Disconnect()
            tpToolConn = nil
          end
          if tpToolInstance == tool then
            tpToolInstance = nil
          end
        end
      end)
      _nvL.notify("TP Tool", "Equipped ,  click anywhere to teleport")
    end)
    reg("untptool", "Remove the teleport tool", "", { "utpt" }, function()
      if tpToolInstance and tpToolInstance.Parent then
        tpToolInstance:Destroy()
      end
      if tpToolConn then
        tpToolConn:Disconnect()
        tpToolConn = nil
      end
      tpToolInstance = nil
      _nvL.notify("TP Tool", "Removed")
    end)
  end
  do
    local WP_FILE = "Novoline/waypoints.json"
    local _nv_wps = {}
    local _nv_wpVis = {}
    local _nv_wpTool = nil
    local _nv_wpToolConn = nil
    local hs_wp = game:GetService("HttpService")
    local function wpSave()
      pcall(function()
        if not isfolder("Novoline") then
          makefolder("Novoline")
        end
        writefile(WP_FILE, hs_wp:JSONEncode(_nv_wps))
      end)
    end
    local function wpLoad()
      pcall(function()
        if not (isfile and isfile(WP_FILE)) then
          return
        end
        local ok, data = pcall(hs_wp.JSONDecode, hs_wp, readfile(WP_FILE))
        if ok and type(data) == "table" then
          _nv_wps = data
        end
      end)
    end
    local function wpDistStr(pos)
      local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
      if not hrp then
        return "?m"
      end
      return tostring(math.round((hrp.Position - pos).Magnitude)) .. "m"
    end
    local function wpDestroyVis(name)
      local vis = _nv_wpVis[name]
      if not vis then
        return
      end
      if vis.conn then
        vis.conn:Disconnect()
      end
      pcall(function()
        if vis.part and vis.part.Parent then
          vis.part:Destroy()
        end
      end)
      pcall(function()
        if vis.bb and vis.bb.Parent then
          vis.bb:Destroy()
        end
      end)
      _nv_wpVis[name] = nil
    end
    local function wpMakeVis(name, pos)
      wpDestroyVis(name)
      local part = createInstance(
        "Part",
        {
          Name = "NV_WP_" .. name,
          Anchored = true,
          CanCollide = false,
          CanTouch = false,
          Size = Vector3.new(1.2, 1.2, 1.2),
          CFrame = CFrame.new(pos),
          Material = Enum.Material.Neon,
          Color = C.ACCENT,
          Transparency = 0.35,
          CastShadow = false,
          Parent = workspace,
        }
      )
      local hl = createInstance(
        "SelectionBox",
        { Parent = part, Adornee = part, Color3 = C.ACCENT, LineThickness = 0.04, SurfaceTransparency = 0.85 }
      )
      local bb = createInstance(
        "BillboardGui",
        {
          Name = "NV_WP_BB_" .. name,
          AlwaysOnTop = true,
          LightInfluence = 0,
          Size = UDim2.new(0, 160, 0, 52),
          StudsOffsetWorldSpace = Vector3.new(0, 2.2, 0),
          Adornee = part,
          Parent = _nvL.coreGui,
        }
      )
      local frame = createInstance("Frame", {
        Parent = bb,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = C.PANEL,
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
      })
      createInstance("UICorner", { Parent = frame, CornerRadius = UDim.new(0, 10) })
      local stroke = createInstance(
        "UIStroke",
        { Parent = frame, Color = C.ACCENT, Thickness = 1.2, Transparency = 0.15 }
      )
      local lblName = createInstance("TextLabel", {
        Parent = frame,
        Name = "WPName",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 26, 0, 4),
        Size = UDim2.new(1, -34, 0, 18),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = name,
      })
      local pinIcon = createInstance(
        "ImageLabel",
        {
          Parent = frame,
          Name = "WPIcon",
          BackgroundTransparency = 1,
          Position = UDim2.new(0, 8, 0, 6),
          Size = UDim2.fromOffset(14, 14),
          ImageColor3 = C.ACCENT,
          ScaleType = Enum.ScaleType.Fit,
        }
      )
      _G._nv_lazyFluent(pinIcon, "location")
      local lblDist = createInstance(
        "TextLabel",
        {
          Parent = frame,
          Name = "WPDist",
          BackgroundTransparency = 1,
          Position = UDim2.new(0, 8, 0, 25),
          Size = UDim2.new(1, -16, 0, 16),
          Font = Enum.Font.Gotham,
          TextSize = 12,
          TextColor3 = C.ACCENT,
          TextXAlignment = Enum.TextXAlignment.Left,
          Text = wpDistStr(pos),
        }
      )
      local conn = runService.Heartbeat:Connect(function()
        if not (part and part.Parent) then
          return
        end
        lblDist.Text = wpDistStr(pos)
      end)
      _nv_wpVis[name] = { part = part, bb = bb, conn = conn }
    end
    local function wpRebuildAllVis()
      for name in _nv_wpVis do
        wpDestroyVis(name)
      end
      for name, coord in _nv_wps do
        local pos =
          Vector3.new(coord[1] or coord.x or 0, coord[2] or coord.y or 0, coord[3] or coord.z or 0)
        wpMakeVis(name, pos)
      end
    end
    wpLoad()
    wpRebuildAllVis()
    reg(
      "setwaypoint",
      "Save current position as a named waypoint",
      "<n>",
      { "swp", "savepos" },
      function(a)
        local name = a[2]
        if not name or name == "" then
          _nvL.notify("Waypoint", "Usage: setwaypoint <name>")
          return
        end
        local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
        if not hrp then
          _nvL.notify("Waypoint", "No character found")
          return
        end
        local pos = hrp.Position
        _nv_wps[name] = { pos.X, pos.Y, pos.Z }
        wpSave()
        wpMakeVis(name, pos)
        _nvL.notify(
          "Waypoint",
          'Saved "'
            .. name
            .. '" ,  '
            .. math.round(pos.X)
            .. ", "
            .. math.round(pos.Y)
            .. ", "
            .. math.round(pos.Z)
        )
      end
    )
    reg("gotowaypoint", "Teleport to a saved waypoint", "<n>", { "gwp", "wp" }, function(a)
      local name = a[2]
      if not name then
        _nvL.notify("Waypoint", "Usage: gotowaypoint <name>")
        return
      end
      local coord = _nv_wps[name]
      if not coord then
        _nvL.notify("Waypoint", 'No waypoint named "' .. name .. '"')
        return
      end
      local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
      if not hrp then
        return
      end
      local pos =
        Vector3.new(coord[1] or coord.x or 0, coord[2] or coord.y or 0, coord[3] or coord.z or 0)
      pcall(function()
        local h = _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
        if h and h.SeatPart then
          h.Sit = false
          task.wait(0.1)
        end
      end)
      hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
      _nvL.notify("Waypoint", 'Teleported to "' .. name .. '"')
    end)
    reg("deletewaypoint", "Delete a named waypoint", "<n>", { "dwp" }, function(a)
      local name = a[2]
      if not name then
        _nvL.notify("Waypoint", "Usage: deletewaypoint <name>")
        return
      end
      if not _nv_wps[name] then
        _nvL.notify("Waypoint", 'No waypoint named "' .. name .. '"')
        return
      end
      _nv_wps[name] = nil
      wpDestroyVis(name)
      wpSave()
      _nvL.notify("Waypoint", 'Deleted "' .. name .. '"')
    end)
    reg("clearwaypoints", "Delete all saved waypoints", "", { "cwp" }, function()
      local count = 0
      for name in _nv_wps do
        wpDestroyVis(name)
        _nv_wps[name] = nil
        count = count + 1
      end
      wpSave()
      _nvL.notify("Waypoint", "Cleared " .. count .. " waypoint" .. (count == 1 and "" or "s"))
    end)
    reg("waypoints", "List all saved waypoints", "", function()
      local names = {}
      for name in _nv_wps do
        names[#names + 1] = name
      end
      if #names == 0 then
        _nvL.notify("Waypoint", "No waypoints saved")
      else
        table.sort(names)
        _nvL.notify("Waypoints (" .. #names .. ")", table.concat(names, ", "))
      end
    end)
    reg("waypointtool", "Equip a tool ,  click anywhere to place a waypoint there", "", function()
      if _nv_wpTool and _nv_wpTool.Parent then
        _nv_wpTool:Destroy()
      end
      if _nv_wpToolConn then
        _nv_wpToolConn:Disconnect()
        _nv_wpToolConn = nil
      end
      local backpack = _nvL.lp:FindFirstChildWhichIsA("Backpack")
      if not backpack then
        return
      end
      local tool = createInstance(
        "Tool",
        {
          Name = "WP Tool",
          RequiresHandle = false,
          ToolTip = "Click anywhere to place a waypoint",
          Parent = backpack,
        }
      )
      _nv_wpTool = tool
      _nv_wpToolConn = tool.Activated:Connect(function()
        pcall(function()
          local pos = mouse.Hit.Position + Vector3.new(0, 0.6, 0)
          local idx = 1
          while _nv_wps["wp" .. idx] do
            idx = idx + 1
          end
          local name = "wp" .. idx
          _nv_wps[name] = { pos.X, pos.Y, pos.Z }
          wpSave()
          wpMakeVis(name, pos)
          _nvL.notify(
            "Waypoint",
            'Placed "' .. name .. '" ,  click to place another, use gotowaypoint to teleport'
          )
        end)
      end)
      tool.AncestryChanged:Connect(function()
        if not tool.Parent then
          if _nv_wpToolConn then
            _nv_wpToolConn:Disconnect()
            _nv_wpToolConn = nil
          end
          if _nv_wpTool == tool then
            _nv_wpTool = nil
          end
        end
      end)
      _nvL.notify("WP Tool", "Equipped ,  click anywhere to drop a waypoint")
    end)
  end
  reg("orbit", "Orbit around player", "<p>", { "orb" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local p = targets[1]
    stopOrbit()
    local root = getRootPart(_nvL.lp.Character)
    local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if not (p.Character and getRootPart(p.Character) and root and hum2) then
      return
    end
    _nvL.orbitTarget = p
    local rot = 0
    local spd = tonumber(a[3]) or 0.2
    local dist = tonumber(a[4]) or 6
    _orbs[1] = runService.Heartbeat:Connect(function()
      pcall(function()
        rot = rot + spd
        root.CFrame = CFrame.new(getRootPart(p.Character).Position)
          * CFrame.Angles(0, math.rad(rot), 0)
          * CFrame.new(dist, 0, 0)
      end)
    end)
    _orbs[2] = runService.RenderStepped:Connect(function()
      pcall(function()
        root.CFrame = CFrame.new(root.Position, getRootPart(p.Character).Position)
      end)
    end)
    local function orbitEnded()
      stopOrbit()
      local prof = _G._nv_profileRuntime
      if prof and prof.drop then
        prof:drop("orbit")
      end
    end
    _orbs[3] = hum2.Died:Connect(orbitEnded)
    _orbs[4] = hum2.Seated:Connect(function(v)
      if v then
        orbitEnded()
      end
    end)
  end)
  reg("unorbit", "Stop orbiting", "", { "uorb" }, function()
    stopOrbit()
  end)
  reg("walkto", "Walk toward player", "<p>", { "wt" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local p = targets[1]
    _nvL.walktoActive = true
    task.spawn(function()
      local char = _nvL.lp.Character
      local hum2 = char and char:FindFirstChildOfClass("Humanoid")
      if hum2 and hum2.SeatPart then
        hum2.Sit = false
        task.wait(0.1)
      end
      repeat
        task.wait()
        char = _nvL.lp.Character
        hum2 = char and char:FindFirstChildOfClass("Humanoid")
        if p.Character and getRootPart(p.Character) and hum2 then
          hum2:MoveTo(getRootPart(p.Character).Position)
        end
      until not _nvL.walktoActive or not p.Character
      _nvL.walktoActive = false
    end)
  end)
  reg("unwalkto", "Stop walking to player", "", { "uwt" }, function()
    _nvL.walktoActive = false
  end)
  reg(
    "pathfind",
    "Pathfind to xyz or CFrame",
    "<x,y,z | CFrame.new(...)>",
    { "pf", "pathto" },
    function(a)
      local rawArg = table.concat(a, " ", 2)
      if rawArg == "" then
        _nvL.notify("Pathfind", "Usage: pathfind <x,y,z> or pathfind CFrame.new(...)")
        return
      end
      local nums = {}
      for n in rawArg:gmatch("[-+]?%d*%.?%d+[eE]?[-+]?%d*") do
        nums[#nums + 1] = tonumber(n)
        if #nums >= 3 then
          break
        end
      end
      if #nums < 3 then
        _nvL.notify("Pathfind", "Could not parse coordinates")
        return
      end
      local char = _nvL.lp.Character
      local hum = char and char:FindFirstChildOfClass("Humanoid")
      local root = getRootPart(char)
      if not hum or not root then
        _nvL.notify("Pathfind", "No character found")
        return
      end
      local st = _G._nvPathState or { token = 0, active = false }
      _G._nvPathState = st
      st.token = (st.token or 0) + 1
      st.active = true
      local myToken = st.token
      local dest = Vector3.new(nums[1], nums[2], nums[3])
      pcall(function()
        if hum.SeatPart then
          hum.Sit = false
          task.wait(0.1)
        end
      end)
      _nvL.notify("Pathfind", ("Routing to %.1f, %.1f, %.1f"):format(dest.X, dest.Y, dest.Z))
      task.spawn(function()
        local pfs = game:GetService("PathfindingService")
        local path = pfs:CreatePath({
          AgentRadius = 2,
          AgentHeight = 5,
          AgentCanJump = true,
          AgentCanClimb = true,
        })
        local okCompute = pcall(function()
          path:ComputeAsync(root.Position, dest)
        end)
        if myToken ~= st.token then
          return
        end
        if not okCompute or path.Status ~= Enum.PathStatus.Success then
          hum:MoveTo(dest)
          hum.MoveToFinished:Wait(6)
          if myToken == st.token then
            st.active = false
            _nvL.notify("Pathfind", "Path unavailable, moved directly")
          end
          return
        end
        local waypoints = path:GetWaypoints()
        for _, wp in waypoints do
          if myToken ~= st.token then
            return
          end
          if wp.Action == Enum.PathWaypointAction.Jump then
            hum.Jump = true
          end
          hum:MoveTo(wp.Position)
          local reached = hum.MoveToFinished:Wait(5)
          if not reached then
            hum:MoveTo(dest)
            hum.MoveToFinished:Wait(3)
            break
          end
        end
        if myToken == st.token then
          st.active = false
          _nvL.notify("Pathfind", "Arrived")
        end
      end)
    end
  )
  reg("unpathfind", "Stop current pathfinding route", "", { "upf", "stoppf" }, function()
    local st = _G._nvPathState
    if st then
      st.token = (st.token or 0) + 1
      st.active = false
    end
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    local root = getRootPart(_nvL.lp.Character)
    if hum and root then
      hum:MoveTo(root.Position)
    end
    _nvL.notify("Pathfind", "Stopped")
  end)
  reg("spectate", "Spectate player camera", "<p>", { "spec", "view" }, function(a)
    if not a[2] then
      _nvL.notify("Spectate", "Usage: " .. _nvL.commandPrefix .. "spectate <player>")
      return
    end
    local t = findPlayers(a[2])
    if #t == 0 or t[1] == _nvL.lp then
      _nvL.notify("Spectate", "Player not found")
      return
    end
    local p = t[1]
    spec.stop()
    spec.target = p
    spec.lock()
    spec.charConn = p.CharacterAdded:Connect(function()
      task.wait()
      spec.lock()
    end)
    spec.camConn = workspace.CurrentCamera
      :GetPropertyChangedSignal("CameraSubject")
      :Connect(function()
        if spec.target then
          spec.lock()
        end
      end)
    _nvL.notify("Spectate", "Spectating " .. p.DisplayName)
  end)
  reg("unspectate", "Stop spectating", "", { "uspec", "unview" }, function()
    spec.stop()
    _nvL.notify("Spectate", "Stopped spectating")
  end)
  do
    local Floating = false
    local floatName = "NV_Float_" .. tostring(math.random(100000, 999999))
    local FloatingFunc, floatDied, qUp, eUp, qDown, eDown
    reg(
      "float",
      "Spawn a platform beneath you (Q=down, E=up)",
      "",
      { "plat", "platform" },
      function()
        Floating = true
        local pchar = _nvL.lp.Character
        if pchar and not pchar:FindFirstChild(floatName) then
          task.spawn(function()
            local Float = createInstance(
              "Part",
              {
                Name = floatName,
                Parent = pchar,
                Transparency = 1,
                Size = Vector3.new(2, 0.2, 1.5),
                Anchored = true,
                CanCollide = true,
                CanQuery = false,
              }
            )
            local hum = pchar:FindFirstChildOfClass("Humanoid")
            local hipOff = 3.1
            if hum and hum.RigType == Enum.HumanoidRigType.R15 then
              hipOff = (tonumber(hum.HipHeight) or 2) + 1.15
            end
            local root = getRootPart(pchar)
            local padY = root.Position.Y - hipOff
            local qHeld, eHeld = false, false
            Float.CFrame = CFrame.new(root.Position.X, padY, root.Position.Z)
            _nvL.notify("Float", "Float Enabled (Q = down & E = up)")
            qUp = userInputService.InputEnded:Connect(function(input, processed)
              if input.KeyCode == Enum.KeyCode.Q then
                qHeld = false
              end
            end)
            eUp = userInputService.InputEnded:Connect(function(input, processed)
              if input.KeyCode == Enum.KeyCode.E then
                eHeld = false
              end
            end)
            qDown = userInputService.InputBegan:Connect(function(input, processed)
              if processed or userInputService:GetFocusedTextBox() then
                return
              end
              if input.KeyCode == Enum.KeyCode.Q then
                qHeld = true
              end
            end)
            eDown = userInputService.InputBegan:Connect(function(input, processed)
              if processed or userInputService:GetFocusedTextBox() then
                return
              end
              if input.KeyCode == Enum.KeyCode.E then
                eHeld = true
              end
            end)
            floatDied = pchar:FindFirstChildOfClass("Humanoid").Died:Connect(function()
              FloatingFunc:Disconnect()
              Float:Destroy()
              qUp:Disconnect()
              eUp:Disconnect()
              qDown:Disconnect()
              eDown:Disconnect()
              floatDied:Disconnect()
              Floating = false
              local prof = _G._nv_profileRuntime
              if prof and prof.drop then
                prof:drop("float")
              end
            end)
            local r = root
            FloatingFunc = runService.Heartbeat:Connect(function(dt)
              if not (r and r.Parent) then
                r = getRootPart(pchar)
              end
              if Float.Parent and r then
                if not userInputService:GetFocusedTextBox() then
                  if eHeld then
                    padY = padY + 24 * (dt or 0.016)
                  end
                  if qHeld then
                    padY = padY - 8 * (dt or 0.016)
                  end
                end
                Float.CFrame = CFrame.new(r.Position.X, padY, r.Position.Z)
              else
                FloatingFunc:Disconnect()
                Float:Destroy()
                qUp:Disconnect()
                eUp:Disconnect()
                qDown:Disconnect()
                eDown:Disconnect()
                floatDied:Disconnect()
                Floating = false
                local prof = _G._nv_profileRuntime
                if prof and prof.drop then
                  prof:drop("float")
                end
              end
            end)
          end)
        end
      end
    )
    reg("unfloat", "Remove the float platform", "", {
      "uplat",
      "nofloat",
    }, function()
      Floating = false
      local pchar = _nvL.lp.Character
      _nvL.notify("Float", "Float Disabled")
      if pchar and pchar:FindFirstChild(floatName) then
        pchar:FindFirstChild(floatName):Destroy()
      end
      if floatDied then
        pcall(function()
          FloatingFunc:Disconnect()
        end)
        pcall(function()
          qUp:Disconnect()
        end)
        pcall(function()
          eUp:Disconnect()
        end)
        pcall(function()
          qDown:Disconnect()
        end)
        pcall(function()
          eDown:Disconnect()
        end)
        pcall(function()
          floatDied:Disconnect()
        end)
      end
    end)
    reg("togglefloat", "Toggle float on/off", "", { "tfl" }, function()
      if Floating then
        if _G._nv_execCmd then
          _G._nv_execCmd("unfloat", false)
        end
      else
        if _G._nv_execCmd then
          _G._nv_execCmd("float", false)
        end
      end
    end)
  end
  local _njcConn = nil
  reg("nojumpcooldown", "Remove jump cooldown in games", "", { "njc" }, function()
    if _njcConn then
      _nvL.notify("NoJumpCD", "Already active")
      return
    end
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if not hum then
      _nvL.notify("NoJumpCD", "No humanoid")
      return
    end
    _njcConn = hum:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
      if hum.FloorMaterial == Enum.Material.Air then
        return
      end
      task.wait()
      if hum then
        hum.Jump = false
      end
    end)
    _nvL.notify("NoJumpCD", "Enabled")
  end)
  reg("unnojumpcooldown", "Disable nojumpcooldown", "", function()
    if _njcConn then
      _njcConn:Disconnect()
      _njcConn = nil
    end
    _nvL.notify("NoJumpCD", "Disabled")
  end)
  do
    local _airwalkConn = nil
    local _airwalkCharConn = nil
    local _airwalkJumpConn = nil
    local _airwalkPart = nil
    local _airwalkFloorY = nil
    local _airwalkHoldUp = false
    local function stopAirwalk()
      if _airwalkConn then
        _airwalkConn:Disconnect()
        _airwalkConn = nil
      end
      if _airwalkCharConn then
        _airwalkCharConn:Disconnect()
        _airwalkCharConn = nil
      end
      if _airwalkJumpConn then
        _airwalkJumpConn:Disconnect()
        _airwalkJumpConn = nil
      end
      _airwalkHoldUp = false
      _airwalkFloorY = nil
      if _airwalkPart then
        pcall(function()
          _airwalkPart:Destroy()
        end)
        _airwalkPart = nil
      end
      local char = _nvL.lp.Character
      if not char then
        return
      end
      local hum = char:FindFirstChildOfClass("Humanoid")
      local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
      if hum then
        pcall(function()
          hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
        end)
      end
      if root then
        local bv = root:FindFirstChild("_airwalkBV")
        if bv then
          pcall(function()
            bv:Destroy()
          end)
        end
      end
    end
    local function airwalkFootOffset(hum, root, part)
      local hip = 0
      if hum then
        local ok, h = pcall(function()
          return hum.HipHeight
        end)
        if ok and type(h) == "number" then
          hip = h
        end
      end
      local rootH = 2
      pcall(function()
        rootH = root.Size.Y
      end)
      local partH = 1
      pcall(function()
        partH = part.Size.Y
      end)
      return hip + (rootH * 0.5) + (partH * 0.5)
    end
    local function ensureAirwalkPart()
      if _airwalkPart and _airwalkPart.Parent then
        return _airwalkPart
      end
      if _airwalkPart then
        pcall(function()
          _airwalkPart:Destroy()
        end)
        _airwalkPart = nil
      end
      local p = createInstance(
        "Part",
        {
          Name = "_nvAirwalk",
          Size = Vector3.new(12, 1, 12),
          Transparency = 1,
          Anchored = true,
          CanCollide = true,
          CanQuery = false,
          CanTouch = false,
          CastShadow = false,
          Massless = true,
          Parent = workspace,
        }
      )
      _airwalkPart = p
      return p
    end
    reg("airwalk", "Walk on air (Space to go up)", "", { "aw" }, function()
      if _airwalkConn then
        _nvL.notify("Airwalk", "Already active")
        return
      end
      local uis = game:GetService("UserInputService")
      _airwalkHoldUp = false
      _airwalkJumpConn = uis.JumpRequest:Connect(function()
        _airwalkHoldUp = true
      end)
      _airwalkConn = runService.Heartbeat:Connect(function(dt)
        local char = _nvL.lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char
          and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
        if not root then
          return
        end
        local part = ensureAirwalkPart()
        local off = airwalkFootOffset(hum, root, part)
        local pos = root.Position
        local floorY = _airwalkFloorY
        if type(floorY) ~= "number" then
          floorY = pos.Y - off
          _airwalkFloorY = floorY
        end
        if pos.Y < (floorY - 8) then
          floorY = pos.Y - off
          _airwalkFloorY = floorY
        end
        local goingUp = _airwalkHoldUp
        _airwalkHoldUp = false
        pcall(function()
          if not uis:GetFocusedTextBox() and uis:IsKeyDown(Enum.KeyCode.Space) then
            goingUp = true
          end
        end)
        if goingUp then
          local step = 24 * (tonumber(dt) or 0)
          floorY = floorY + step
          _airwalkFloorY = floorY
        end
        part.CFrame = CFrame.new(pos.X, floorY, pos.Z)
      end)
      _airwalkCharConn = _nvL.lp.CharacterAdded:Connect(function()
        _airwalkFloorY = nil
      end)
      _nvL.notify("Airwalk", "Enabled ,  Space to go up")
    end)
    reg("unairwalk", "Disable airwalk", "", { "uaw" }, function()
      stopAirwalk()
      _nvL.notify("Airwalk", "Disabled")
    end)
  end
end

]===] }
	NVSRC[#NVSRC + 1] = { "m093_aN", [===[
return function(env)
  local _cs = env._cs
  local _isMobile = env._isMobile
  local _mv = env._mv
  local _nvL = env._nvL
  local _nvN = env._nvN
  local _safeHttpGet = env._safeHttpGet
  local _safeLoadstring = env._safeLoadstring
  local createInstance = env.createInstance
  local findPlayers = env.findPlayers
  local getRootPart = env.getRootPart
  local makeFloatingPanel = env.makeFloatingPanel
  local makePanelTitleBar = env.makePanelTitleBar
  local players = env.players
  local reg = env.reg
  local runService = env.runService
  local userInputService = env.userInputService
  reg("copyemote", "Copy target player's animation", "<p>", { "syncemote", "copyanim" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      _nvL.notify("Commands", "Player not found")
      return
    end
    local target = targets[1]
    local tChar = target.Character
    if not tChar then
      return
    end
    local tHum = tChar:FindFirstChildOfClass("Humanoid")
    if not tHum then
      return
    end
    local mChar = _nvL.lp.Character
    if not mChar then
      return
    end
    local mHum = mChar:FindFirstChildOfClass("Humanoid")
    if not mHum then
      return
    end
    for _, v1 in mHum:GetPlayingAnimationTracks() do
      v1:Stop()
    end
    local copied = false
    for _, v1 in tHum:GetPlayingAnimationTracks() do
      if v1.Animation and not string.find(v1.Animation.AnimationId, "507768375") then
        local ANIM = mHum:LoadAnimation(v1.Animation)
        ANIM:Play(0.1, 1, v1.Speed)
        ANIM.TimePosition = v1.TimePosition
        task.spawn(function()
          v1.Stopped:Wait()
          ANIM:Stop()
          ANIM:Destroy()
        end)
        copied = true
      end
    end
    if not copied then
      _nvL.notify("CopyEmote", target.Name .. " is not playing any copyable animations")
    else
      _nvL.notify("CopyEmote", "Syncing with " .. target.Name)
    end
  end)
  local function watchFlyDeath()
    if _cs.flyDiedConn then
      _cs.flyDiedConn:Disconnect()
      _cs.flyDiedConn = nil
    end
    if _isMobile or not _G._nvMove.FLYING then
      return
    end
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if not hum then
      return
    end
    _cs.flyDiedConn = hum.Died:Connect(function()
      if _cs.flyDiedConn then
        _cs.flyDiedConn:Disconnect()
        _cs.flyDiedConn = nil
      end
      if _G._nvMove.FLYING then
        pcall(_nvL.NOFLY)
      end
      local prof = _G._nv_profileRuntime
      if prof and prof.drop then
        prof:drop("fly")
      end
    end)
  end
  reg("fly", "Start flying; optional speed", "<s>", { "f" }, function(a)
    local v = tonumber(a[2])
    if v and _G._nvMove.FLYING then
      _nvL.setFlySpeed(v)
      _nvL.notify("Fly", "Speed " .. v, 3)
      return
    end
    _nvL.NOFLY()
    task.wait()
    _nvL.sFLY()
    watchFlyDeath()
    if v then
      _nvL.setFlySpeed(v)
    end
  end)
  reg("zip", "Open Zip panel; teleport forward", "", function()
    _G._nvEnsurePanel("_zipPanel", _G._initZipPanel or _initZipPanel)
    if _G._zipPanel then
      _G._zipPanel.Visible = not _G._zipPanel.Visible
    end
  end)
  reg("unfly", "Stop flying", "", { "uf", "nofly" }, function()
    _nvL.NOFLY()
  end)
  reg(
    "superfly",
    "Open Superfly panel (mouse/touch flight)",
    "<s>",
    { "sfly", "sflymode" },
    function(a)
      if a[2] and tonumber(a[2]) then
        _nvL.setFlySpeed(tonumber(a[2]))
      end
      _G._nvEnsurePanel("_flyPanel", _G._initFlyPanel or _initFlyPanel)
      if _G._flyPanel then
        _G._flyPanel.Visible = not _G._flyPanel.Visible
      end
    end
  )
  reg("unsuperfly", "Disable superfly mode", "", { "usfly", "nosuperfly" }, function()
    if _G._nvSuperfly then
      _G._nvSuperfly.enabled = false
      if _G._nvSuperfly.conn then
        _G._nvSuperfly.conn:Disconnect()
        _G._nvSuperfly.conn = nil
      end
      if _G._nvSuperfly.stopTracks then
        pcall(_G._nvSuperfly.stopTracks)
      end
    end
    _nvL.NOFLY()
    if _G._flyToggleSet then
      pcall(_G._flyToggleSet, false, false)
    end
    _nvL.notify("Superfly", "Disabled")
  end)
  reg("hatfly", "Fly your hat while body is parked under map", "", { "hf" }, function()
    local ok, msg = _nvL.StartHatFly()
    if not ok then
      _nvL.notify("HatFly", msg or "Failed to start")
      return
    end
    _nvL.notify("HatFly", "Enabled")
  end)
  reg("unhatfly", "Stop hatfly and restore your character", "", { "uhf", "nohatfly" }, function()
    _nvL.StopHatFly()
    _nvL.notify("HatFly", "Disabled")
  end)
  reg("togglefly", "Toggle fly on/off", "", { "tf" }, function()
    if _G._nvMove.FLYING then
      _nvL.NOFLY()
    else
      _nvL.NOFLY()
      task.wait()
      _nvL.sFLY()
    end
    watchFlyDeath()
    local prof = _G._nv_profileRuntime
    if prof and prof.drop then
      if _G._nvMove.FLYING then
        prof:set("fly", prof.activeArgs.fly or "")
      else
        prof:drop("fly")
      end
    end
  end)
  reg("noclip", "Walk through walls", "", { "nc" }, function()
    _G._nvMove.setNoclip("user", true)
  end)
  reg("unnoclip", "Restore collision", "", { "unc", "clip" }, function()
    _G._nvMove.setNoclip("user", false)
  end)
  do
    local function infJumpStopState()
      pcall(function()
        if _mv.infJumpStateConn then
          _mv.infJumpStateConn:Disconnect()
        end
      end)
      _mv.infJumpStateConn = nil
      pcall(function()
        if _mv.infJumpCharConn then
          _mv.infJumpCharConn:Disconnect()
        end
      end)
      _mv.infJumpCharConn = nil
    end
    local function infJumpBindState(hum)
      pcall(function()
        if _mv.infJumpStateConn then
          _mv.infJumpStateConn:Disconnect()
        end
      end)
      _mv.infJumpStateConn = nil
      if not hum then
        return
      end
      _mv.infJumpStateConn = hum.StateChanged:Connect(function(_, new)
        if new == Enum.HumanoidStateType.Landed then
          _mv.infJumpLastLand = tick()
        end
      end)
    end
    local function infJumpTry()
      local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      if not h then
        return
      end
      if not _mv.infJumpLandOnly then
        pcall(function()
          h:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
        return
      end
      local grounded = false
      pcall(function()
        local st = h:GetState()
        grounded = h.FloorMaterial ~= Enum.Material.Air
          or st == Enum.HumanoidStateType.Landed
          or st == Enum.HumanoidStateType.Running
          or st == Enum.HumanoidStateType.RunningNoPhysics
          or st == Enum.HumanoidStateType.Climbing
          or (tick() - (_mv.infJumpLastLand or 0)) < 0.12
      end)
      if grounded then
        pcall(function()
          h:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
      end
    end
    local function startInfJump()
      pcall(function()
        if _mv.infJumpConn then
          _mv.infJumpConn:Disconnect()
        end
      end)
      infJumpStopState()
      infJumpBindState(_nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid"))
      _mv.infJumpCharConn = _nvL.lp.CharacterAdded:Connect(function(char)
        task.defer(function()
          if not _mv.infJumpConn then
            return
          end
          infJumpBindState(char and char:FindFirstChildOfClass("Humanoid"))
        end)
      end)
      _mv.infJumpConn = userInputService.JumpRequest:Connect(function()
        infJumpTry()
      end)
    end
    local function stopInfJump()
      pcall(function()
        if _mv.infJumpConn then
          _mv.infJumpConn:Disconnect()
        end
      end)
      _mv.infJumpConn = nil
      infJumpStopState()
      if _G._nvInfJumpSetEnable then
        pcall(_G._nvInfJumpSetEnable, false, false)
      end
    end
    _initInfJumpPanel = function()
      if _G._infJumpPanel then
        return
      end
      local pnl = makeFloatingPanel(260, 155, 0.5, 0.45)
      pnl.Name = "InfJumpPanel"
      pnl.BackgroundTransparency = 0
      _G._infJumpPanel = pnl
      local bar = makePanelTitleBar(pnl, "INFJUMP", function()
        pnl.Visible = false
      end)
      if _cs and _cs.makePanelDraggable then
        _cs.makePanelDraggable(pnl, bar)
      end
      local pk = _G._nv_popC
      local card = pk.group(pk.body(pnl), 0, 97)
      _G._nvInfJumpSetEnable = pk.toggleRow(
        card,
        0,
        "Enable",
        "Jump again in mid air",
        "run",
        false,
        function(on)
          if on then
            startInfJump()
            _nvL.notify("InfJump", "Enabled")
          else
            pcall(function()
              if _mv.infJumpConn then
                _mv.infJumpConn:Disconnect()
              end
            end)
            _mv.infJumpConn = nil
            infJumpStopState()
            _nvL.notify("InfJump", "Disabled")
          end
          if _G._nvMarkCmdToggle then
            _G._nvMarkCmdToggle("infjump", on)
          end
        end
      )
      pk.line(card, 48)
      pk.toggleRow(
        card,
        49,
        "Land then jump",
        "Off lets held jump keep flying",
        "walk",
        _mv.infJumpLandOnly == true,
        function(on)
          _mv.infJumpLandOnly = on and true or false
          _nvL.notify("InfJump", on and "Land then jump" or "Hold jump flies")
        end
      )
      pcall(function()
        _nvL.applyThemeTo(pnl)
      end)
    end
    _G._initInfJumpPanel = _initInfJumpPanel
    _G._nvPanelEnable = _G._nvPanelEnable or {}
    _G._nvPanelEnable.infjump = {
      ensure = function()
        _G._nvEnsurePanel("_infJumpPanel", _G._initInfJumpPanel or _initInfJumpPanel)
        if _G._infJumpPanel then
          _G._infJumpPanel.Visible = true
        end
      end,
      setOn = function(on, fire)
        if _G._nvInfJumpSetEnable then
          _G._nvInfJumpSetEnable(on, fire ~= false)
        end
      end,
    }
    reg("infjump", "Open infjump panel", "", { "ij", "infinitejump" }, function()
      _G._nvEnsurePanel("_infJumpPanel", _G._initInfJumpPanel or _initInfJumpPanel)
      if _G._infJumpPanel then
        _G._infJumpPanel.Visible = not _G._infJumpPanel.Visible
      end
    end)
    reg("uninfjump", "Disable infinite jump", "", { "uij", "noinfjump" }, function()
      stopInfJump()
    end)
  end
  do
    local _swOn = false
    local _swSpeed = 4
    local _swOrigWs = 16
    local _swConn, _swCharConn, _swTrack
    local function swCharParts()
      local char = _nvL.lp.Character
      if not char then
        return nil, nil, nil
      end
      return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
    end
    local function swStopTrack()
      pcall(function()
        if _swTrack then
          _swTrack:Stop(0.15)
        end
      end)
      _swTrack = nil
    end
    local _swOrigAnims = {}
    local SW_RUN_R15 = "rbxassetid://507767714"
    local SW_RUN_R6 = "rbxassetid://913376220"
    local function swNormId(id)
      local s = tostring(id or "")
      return s:match("(%d+)") or s
    end
    local function swFindAnim(char, slotName)
      local found = nil
      pcall(function()
        local animate = char:FindFirstChild("Animate")
        if not animate then
          return
        end
        local slot = animate:FindFirstChild(slotName)
        if not slot then
          return
        end
        for _, d in slot:GetDescendants() do
          if d:IsA("Animation") and d.AnimationId ~= "" then
            found = d
            return
          end
        end
      end)
      return found
    end
    local function swRunIdFor(char, hum)
      local runAnim = swFindAnim(char, "run")
      local walkAnim = swFindAnim(char, "walk")
      local runId = runAnim and runAnim.AnimationId or ""
      local walkId = walkAnim and walkAnim.AnimationId or ""
      if runId ~= "" and swNormId(runId) ~= swNormId(walkId) then
        return runId
      end
      local r6 = false
      pcall(function()
        r6 = hum and hum.RigType == Enum.HumanoidRigType.R6
      end)
      if r6 then
        return SW_RUN_R6
      end
      return SW_RUN_R15
    end
    local function swBounceAnimate(char)
      pcall(function()
        local animate = char and char:FindFirstChild("Animate")
        if not animate then
          return
        end
        animate.Disabled = true
        task.defer(function()
          pcall(function()
            if animate and animate.Parent then
              animate.Disabled = false
            end
          end)
        end)
      end)
    end
    local function swRestoreAnims(char)
      pcall(function()
        for _, rec in _swOrigAnims do
          if rec.anim and rec.anim.Parent then
            rec.anim.AnimationId = rec.id
          end
        end
      end)
      _swOrigAnims = {}
      if char then
        swBounceAnimate(char)
      end
    end
    local function swStopLocomotion(hum)
      pcall(function()
        local animator = hum:FindFirstChildOfClass("Animator") or hum
        for _, track in animator:GetPlayingAnimationTracks() do
          if track ~= _swTrack then
            local n = string.lower(tostring(track.Name))
            if n:find("walk", 1, true) or n:find("run", 1, true) then
              pcall(function()
                track:Stop(0)
              end)
            end
          end
        end
      end)
    end
    local function swApplyRunAnims(char, hum)
      swRestoreAnims(nil)
      local runId = swRunIdFor(char, hum)
      pcall(function()
        local animate = char and char:FindFirstChild("Animate")
        if not animate then
          return
        end
        for _, slotName in { "walk", "run" } do
          local slot = animate:FindFirstChild(slotName)
          if slot then
            for _, d in slot:GetDescendants() do
              if d:IsA("Animation") then
                _swOrigAnims[#_swOrigAnims + 1] = { anim = d, id = d.AnimationId }
                d.AnimationId = runId
              end
            end
          end
        end
      end)
      swStopLocomotion(hum)
      swBounceAnimate(char)
    end
    local function swPlayRun(char, hum)
      if _swTrack and _swTrack.IsPlaying then
        pcall(function()
          _swTrack:AdjustSpeed(1)
        end)
        return
      end
      local runId = swRunIdFor(char, hum)
      pcall(function()
        local animator = hum:FindFirstChildOfClass("Animator") or hum
        local anim = createInstance("Animation", { AnimationId = runId })
        _swTrack = animator:LoadAnimation(anim)
        _swTrack.Priority = Enum.AnimationPriority.Action
        _swTrack.Looped = true
        _swTrack:Play(0.08)
        _swTrack:AdjustSpeed(1)
      end)
    end
    local function swTick()
      if not _swOn then
        return
      end
      local char, hum = swCharParts()
      if not hum then
        return
      end
      pcall(function()
        if hum.WalkSpeed ~= _swSpeed then
          hum.WalkSpeed = _swSpeed
        end
      end)
      local moving = false
      pcall(function()
        moving = hum.MoveDirection.Magnitude > 0.05
      end)
      if not moving then
        swStopTrack()
        return
      end
      local runId = swRunIdFor(char, hum)
      local runNum = swNormId(runId)
      local nativeRun = false
      pcall(function()
        local animator = hum:FindFirstChildOfClass("Animator") or hum
        for _, track in animator:GetPlayingAnimationTracks() do
          if track == _swTrack then
            pcall(function()
              track:AdjustSpeed(1)
            end)
          else
            local n = string.lower(tostring(track.Name))
            local id = ""
            pcall(function()
              id = track.Animation and track.Animation.AnimationId or ""
            end)
            local idNum = swNormId(id)
            local isLoc = n:find("walk", 1, true) or n:find("run", 1, true) or idNum == runNum
            if isLoc then
              if idNum ~= "" and idNum ~= runNum then
                pcall(function()
                  track:Stop(0)
                end)
              else
                pcall(function()
                  track:AdjustSpeed(1)
                end)
                nativeRun = true
              end
            end
          end
        end
      end)
      if nativeRun then
        swStopTrack()
      else
        swPlayRun(char, hum)
      end
    end
    local function stopStatWalk(silent)
      _swOn = false
      pcall(function()
        if _swConn then
          _swConn:Disconnect()
        end
      end)
      _swConn = nil
      pcall(function()
        if _swCharConn then
          _swCharConn:Disconnect()
        end
      end)
      _swCharConn = nil
      swStopTrack()
      local char, hum = swCharParts()
      swRestoreAnims(char)
      pcall(function()
        if hum then
          hum.WalkSpeed = _swOrigWs
        end
      end)
      if _G._nvStatWalkSetEnable then
        pcall(_G._nvStatWalkSetEnable, false, false)
      end
      if not silent then
        _nvL.notify("StatWalk", "Disabled")
      end
    end
    local function startStatWalk()
      if _swOn then
        return
      end
      local char, hum = swCharParts()
      pcall(function()
        if hum then
          _swOrigWs = hum.WalkSpeed or 16
        end
      end)
      _swOn = true
      pcall(function()
        if _swConn then
          _swConn:Disconnect()
        end
      end)
      pcall(function()
        if _swCharConn then
          _swCharConn:Disconnect()
        end
      end)
      swApplyRunAnims(char, hum)
      _swCharConn = _nvL.lp.CharacterAdded:Connect(function(newChar)
        task.defer(function()
          if not _swOn then
            return
          end
          _swOrigAnims = {}
          swStopTrack()
          local c, h = swCharParts()
          pcall(function()
            if h then
              h.WalkSpeed = _swSpeed
            end
          end)
          swApplyRunAnims(c or newChar, h)
        end)
      end)
      _swConn = runService.Heartbeat:Connect(function()
        swTick()
      end)
      swTick()
    end
    _initStatWalkPanel = function()
      if _G._statWalkPanel then
        return
      end
      local pnl = makeFloatingPanel(260, 159, 0.5, 0.45)
      pnl.Name = "StatWalkPanel"
      pnl.BackgroundTransparency = 0
      _G._statWalkPanel = pnl
      local bar = makePanelTitleBar(pnl, "STATIONARYWALK", function()
        pnl.Visible = false
      end)
      if _cs and _cs.makePanelDraggable then
        _cs.makePanelDraggable(pnl, bar)
      end
      local pk = _G._nv_popC
      local enableCard = pk.group(pk.body(pnl), 0, 101)
      local row = pk.row(enableCard, 0, 48, "Enable", "Full speed animations, slower walk", "walk")
      local setSwitch = pk.switch(row, _swOn)
      local btn = row
      local function setEnable(on, fire)
        local v = on and true or false
        pcall(setSwitch, v, true)
        if fire then
          if v then
            startStatWalk()
            _nvL.notify("StatWalk", "Enabled")
          else
            stopStatWalk(true)
            _nvL.notify("StatWalk", "Disabled")
          end
          if _G._nvMarkCmdToggle then
            _G._nvMarkCmdToggle("stationarywalk", v)
          end
        end
      end
      _G._nvStatWalkSetEnable = function(on, fire)
        setEnable(on, fire)
      end
      btn.MouseButton1Click:Connect(function()
        setEnable(not _swOn, true)
      end)
      pk.line(enableCard, 48)
      pk.slider(enableCard, 53, "Speed", math.clamp(math.round(_swSpeed), 0, 16), 0, 16, function(v)
        _swSpeed = v
        if _swOn then
          pcall(function()
            local _, hum = swCharParts()
            if hum then
              hum.WalkSpeed = _swSpeed
            end
          end)
        end
      end)
      pcall(function()
        _nvL.applyThemeTo(pnl)
      end)
    end
    _G._initStatWalkPanel = _initStatWalkPanel
    _G._nvPanelEnable = _G._nvPanelEnable or {}
    _G._nvPanelEnable.stationarywalk = {
      ensure = function()
        _G._nvEnsurePanel("_statWalkPanel", _G._initStatWalkPanel or _initStatWalkPanel)
        if _G._statWalkPanel then
          _G._statWalkPanel.Visible = true
        end
      end,
      setOn = function(on, fire)
        if _G._nvStatWalkSetEnable then
          _G._nvStatWalkSetEnable(on, fire ~= false)
        end
      end,
    }
    reg(
      "stationarywalk",
      "Full-speed walk anims while moving slower",
      "",
      { "swalk", "statwalk" },
      function()
        _G._nvEnsurePanel("_statWalkPanel", _G._initStatWalkPanel or _initStatWalkPanel)
        if _G._statWalkPanel then
          _G._statWalkPanel.Visible = not _G._statWalkPanel.Visible
        end
      end
    )
    reg("unstationarywalk", "Disable stationary walk", "", { "uswalk", "unstatwalk" }, function()
      stopStatWalk()
    end)
  end
  reg("invisible", "Open invisible panel", "", { "inv" }, function()
    if _cs.invisPanel then
      _cs.invisPanel.Visible = not _cs.invisPanel.Visible
    end
  end)
  reg("fakelag", "Open fakelag panel", "", { "lag" }, function()
    _G._nvEnsurePanel("_fakelagPanel", _G._initFakelagPanel or _initFakelagPanel)
    if _G._fakelagPanel then
      _G._fakelagPanel.Visible = not _G._fakelagPanel.Visible
    end
  end)
  reg("swim", "Float in zero-gravity swim", "", { "sw" }, function()
    if _nvL.swimming then
      return
    end
    local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if not h then
      return
    end
    _nvL.swimGrav = workspace.Gravity
    workspace.Gravity = 0
    local enums = Enum.HumanoidStateType:GetEnumItems()
    table.remove(enums, table.find(enums, Enum.HumanoidStateType.None))
    for _, v in enums do
      h:SetStateEnabled(v, false)
    end
    h:ChangeState(Enum.HumanoidStateType.Swimming)
    _nvL.swimConn = runService.Heartbeat:Connect(function()
      pcall(function()
        local root = getRootPart(_nvL.lp.Character)
        if root then
          root.Velocity = (
            h.MoveDirection ~= Vector3.new() or userInputService:IsKeyDown(Enum.KeyCode.Space)
          )
              and root.Velocity
            or Vector3.zero
        end
      end)
    end)
    _nvL.swimming = true
  end)
  reg("unswim", "Stop swimming", "", { "usw", "noswim" }, function()
    if not _nvL.swimming then
      return
    end
    workspace.Gravity = _nvL.swimGrav or 196.2
    _nvL.swimming = false
    if _nvL.swimConn then
      _nvL.swimConn:Disconnect()
      _nvL.swimConn = nil
    end
    local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if h then
      local enums = Enum.HumanoidStateType:GetEnumItems()
      table.remove(enums, table.find(enums, Enum.HumanoidStateType.None))
      for _, v in enums do
        h:SetStateEnabled(v, true)
      end
    end
  end)
  reg("antifling", "Disable others' collision", "", { "af" }, function()
    if _cs.afConn then
      _cs.afConn:Disconnect()
    end
    _cs.afWas = _cs.afWas or setmetatable({}, { __mode = "k" })
    _cs.afConn = runService.Stepped:Connect(function()
      for _, p in players:GetPlayers() do
        if p ~= _nvL.lp and p.Character then
          for _, v in p.Character:GetDescendants() do
            if v:IsA("BasePart") and v.CanCollide then
              _cs.afWas[v] = true
              v.CanCollide = false
            end
          end
        end
      end
    end)
    if _cs.afWatch then
      _cs.afWatch:Disconnect()
    end
    local FAST, SPIN = 1000, 500
    local hits, quiet =
      setmetatable({}, {
        __mode = "k",
      }), setmetatable({}, { __mode = "k" })
    local lastScan, ownAt = 0, -9
    local function flinging(root)
      return root.AssemblyLinearVelocity.Magnitude > FAST
        or root.AssemblyAngularVelocity.Magnitude > SPIN
    end
    _cs.afWatch = runService.Heartbeat:Connect(function()
      local now = os.clock()
      if now - lastScan < 0.1 then
        return
      end
      lastScan = now
      local alert = _G._nv_islandAlert
      if not alert or _G._nv_islandAlerts == false or not _nvL.notifEnabled then
        return
      end
      local me = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
      if not me then
        return
      end
      if _cs.flingActive or _cs.tfFlingOn or flinging(me) then
        ownAt = now
      end
      if now - ownAt < 3 then
        return
      end
      for _, p in players:GetPlayers() do
        local char = p ~= _nvL.lp and p.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if
          root
          and now >= (quiet[p] or 0)
          and (root.Position - me.Position).Magnitude <= 15
          and flinging(root)
        then
          local hum = char:FindFirstChildOfClass("Humanoid")
          if hum and hum.Health > 0 and not hum.Sit and not hum.SeatPart then
            if now - (hits[p] or -9) <= 0.5 then
              hits[p], quiet[p] = nil, now + 8
              alert({
                kind = "fling",
                title = "Possible fling from " .. p.DisplayName,
                sub = "Collision is off",
                source = p.DisplayName,
                icon = "shield",
              })
            else
              hits[p] = now
            end
          end
        end
      end
    end)
  end)
  reg("unantifling", "Re-enable others' collision", "", { "uaf" }, function()
    if _cs.afConn then
      _cs.afConn:Disconnect()
      _cs.afConn = nil
    end
    if _cs.afWatch then
      _cs.afWatch:Disconnect()
      _cs.afWatch = nil
    end
    if _cs.afWas then
      for v in _cs.afWas do
        if v.Parent then
          pcall(function()
            v.CanCollide = true
          end)
        end
      end
      _cs.afWas = nil
    end
  end)
  reg("sitwalk", "Walk with sit animation", "", { "sitw" }, function()
    local char = _nvL.lp.Character
    if not char then
      return
    end
    local anims = char:FindFirstChild("Animate")
    if not anims then
      return
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then
      return
    end
    local sitSlot = anims:FindFirstChild("sit")
    if not sitSlot then
      return
    end
    local sitId = sitSlot:FindFirstChildWhichIsA("Animation")
    if not sitId then
      return
    end
    _nvL.sitWalkOriginals = {}
    for _, n in { "idle", "walk", "run", "jump" } do
      local slot = anims:FindFirstChild(n)
      if slot then
        local a = slot:FindFirstChildWhichIsA("Animation")
        if a then
          _nvL.sitWalkOriginals[n] = a.AnimationId
        end
      end
    end
    for _, n in { "idle", "walk", "run", "jump" } do
      local slot = anims:FindFirstChild(n)
      if slot then
        local a = slot:FindFirstChildWhichIsA("Animation")
        if a then
          a.AnimationId = sitId.AnimationId
        end
      end
    end
    hum.HipHeight = hum.RigType == Enum.HumanoidRigType.R6 and -1.5 or 0.5
  end)
  reg("unsitwalk", "Restore walk animation", "", { "usitw" }, function()
    local char = _nvL.lp.Character
    if not char or not _nvL.sitWalkOriginals then
      return
    end
    local anims = char:FindFirstChild("Animate")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if anims then
      for n, id in _nvL.sitWalkOriginals do
        local slot = anims:FindFirstChild(n)
        if slot then
          local a = slot:FindFirstChildWhichIsA("Animation")
          if a then
            a.AnimationId = id
          end
        end
      end
    end
    if hum then
      hum.HipHeight = hum.RigType == Enum.HumanoidRigType.R6 and 0 or 1.35
    end
    _nvL.sitWalkOriginals = nil
  end)
  reg("spasm", "Play spasm animation", "", { "sp" }, function()
    local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if not hum2 then
      return
    end
    if _nvL.spasmTrack then
      pcall(function()
        _nvL.spasmTrack:Stop()
      end)
    end
    if _nvL.spasmAnim then
      pcall(function()
        _nvL.spasmAnim:Destroy()
      end)
    end
    _nvL.spasmAnim = createInstance("Animation", { AnimationId = "rbxassetid://33796059" })
    _nvL.spasmTrack = hum2:LoadAnimation(_nvL.spasmAnim)
    _nvL.spasmTrack:Play()
    _nvL.spasmTrack:AdjustSpeed(99)
  end)
  reg("unspasm", "Stop spasm", "", { "usp" }, function()
    if _nvL.spasmTrack then
      pcall(function()
        _nvL.spasmTrack:Stop()
      end)
      _nvL.spasmTrack = nil
    end
    if _nvL.spasmAnim then
      pcall(function()
        _nvL.spasmAnim:Destroy()
      end)
      _nvL.spasmAnim = nil
    end
  end)
  reg("backflip", "Do a backflip", "", { "bflip" }, function()
    local char = _nvL.lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and root) or hum.Health <= 0 then
      _nvL.notify("Backflip", "No character")
      return
    end
    if _nvL.flipping then
      return
    end
    _nvL.flipping = true
    -- physics flip: no asset needed, so it works on R6 and R15 in any game
    local function physicsFlip()
      local look = root.CFrame.LookVector
      local flat = Vector3.new(look.X, 0, look.Z)
      flat = flat.Magnitude > 0.05 and flat.Unit or Vector3.new(0, 0, -1)
      hum.PlatformStand = true
      root.AssemblyLinearVelocity = Vector3.new(0, 50, 0) - flat * 10
      root.AssemblyAngularVelocity = root.CFrame.RightVector * 11.5
      task.wait(0.55)
      if root.Parent then
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.Freefall)
      end
    end
    task.spawn(function()
      local played = false
      pcall(function()
        if hum.RigType ~= Enum.HumanoidRigType.R15 then
          return
        end
        local objs = game:GetObjects("rbxassetid://128779579295748")
        local item = objs and objs[1]
        local anim = item and (item:IsA("Animation") and item or item:FindFirstChildWhichIsA("Animation", true))
        if not anim then
          return
        end
        local animator = hum:FindFirstChildOfClass("Animator") or createInstance("Animator", { Parent = hum })
        local track = animator:LoadAnimation(anim)
        track.Priority = Enum.AnimationPriority.Action4
        track.Looped = false
        track:Play()
        -- some games block the asset: the track then stays empty
        for _ = 1, 20 do
          if track.Length > 0 then
            break
          end
          task.wait(0.05)
        end
        if track.Length > 0 then
          played = true
        else
          track:Stop(0)
        end
      end)
      if not played then
        pcall(physicsFlip)
      end
      task.wait(0.4)
      _nvL.flipping = false
    end)
    _nvL.notify("Backflip", "Flip")
  end)
  reg("speed", "Set walk speed", "<n>", { "ws", "walkspeed" }, function(a)
    local v = tonumber(a[2]) or 16
    local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if h then
      h.WalkSpeed = v
    end
  end)
  reg("jump", "Set jump power", "<n>", { "jp" }, function(a)
    local v = tonumber(a[2]) or 50
    local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if h then
      h.JumpPower = v
    end
  end)
  reg("fov", "Set field of view", "<n>", { "cam" }, function(a)
    local v = tonumber(a[2])
    if not v then
      return
    end
    if _nvL.bootZoomStop then
      _nvL.bootZoomStop()
    end
    workspace.CurrentCamera.FieldOfView = v
  end)
  reg("char", "Wear any player's avatar", "<username>", { "copyavatar" }, function(a)
    local name = a[2]
    if not name or name == "" then
      _nvL.notify("Char", "Type a username, like ;char builderman", 4)
      return
    end
    if type(_G._nv_charSet) ~= "function" then
      _nvL.notify("Char", "Avatar copy is not ready yet", 4)
      return
    end
    local low = name:lower()
    if low ~= "all" and low ~= "others" and low ~= "me" and low ~= "." then
      local found = findPlayers(name)[1]
      if found then
        name = found.Name
      end
    end
    task.spawn(function()
      local ok, res = _G._nv_charSet(name)
      if ok then
        _nvL.notify(
          "Char",
          "Wearing @" .. tostring(type(res) == "table" and res.Username or name),
          3
        )
      else
        _nvL.notify("Char", tostring(res or "Could not wear that avatar"), 4)
      end
    end)
  end)
  reg("unchar", "Go back to your own avatar", "", { "uncopyavatar" }, function()
    local active = type(_G._nv_charStop) == "function" and _G._nv_charStop()
    if type(_G._nv_charSet) == "function" then
      _G._nv_charSet("")
    end
    if active then
      _nvL.notify("Char", "Back to your own avatar", 3)
    else
      _nvL.notify("Char", "You are already wearing your own avatar", 3)
    end
  end)
  reg("friends", "Open friends online panel", "", { "fr" }, function()
    _G._nvEnsurePanel("_friendsPanel", _G._initFriendsPanel or _initFriendsPanel)
    if _G._friendsPanel then
      _G._friendsPanel.Visible = not _G._friendsPanel.Visible
    end
  end)
  reg("ugc2", "Open UGC emote menu", "", function()
    task.spawn(function()
      pcall(function()
        _safeLoadstring(
          _safeHttpGet(
            game,
            [[https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua]]
          )
        )()
      end)
    end)
  end)
  local function applyLoopWs()
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if not hum or not _cs.loopWsVal then
      return
    end
    hum.WalkSpeed = _cs.loopWsVal
    if _cs.loopWsConn then
      _cs.loopWsConn:Disconnect()
    end
    _cs.loopWsConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
      if _cs.loopWsVal and hum.WalkSpeed ~= _cs.loopWsVal then
        hum.WalkSpeed = _cs.loopWsVal
      end
    end)
  end
  reg("loopws", "Loop walkspeed", "<n>", { "lws" }, function(a)
    _cs.loopWsVal = tonumber(a[2]) or 16
    applyLoopWs()
    if _cs.loopWsCharConn then
      _cs.loopWsCharConn:Disconnect()
    end
    _cs.loopWsCharConn = _nvL.lp.CharacterAdded:Connect(function()
      task.wait(0.1)
      if _cs.loopWsVal then
        applyLoopWs()
      end
    end)
  end)
  reg("unloopws", "Stop looping walkspeed", "", { "ulws" }, function()
    _cs.loopWsVal = nil
    if _cs.loopWsConn then
      _cs.loopWsConn:Disconnect()
      _cs.loopWsConn = nil
    end
    if _cs.loopWsCharConn then
      _cs.loopWsCharConn:Disconnect()
      _cs.loopWsCharConn = nil
    end
  end)
  local function applyLoopJp()
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if not hum or not _cs.loopJpVal then
      return
    end
    if _cs.loopJpConn then
      _cs.loopJpConn:Disconnect()
    end
    if hum.UseJumpPower then
      hum.JumpPower = _cs.loopJpVal
      _cs.loopJpConn = hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
        if _cs.loopJpVal and hum.JumpPower ~= _cs.loopJpVal then
          hum.JumpPower = _cs.loopJpVal
        end
      end)
    else
      hum.JumpHeight = _cs.loopJpVal
      _cs.loopJpConn = hum:GetPropertyChangedSignal("JumpHeight"):Connect(function()
        if _cs.loopJpVal and hum.JumpHeight ~= _cs.loopJpVal then
          hum.JumpHeight = _cs.loopJpVal
        end
      end)
    end
  end
  reg("loopjp", "Loop jump power/height", "<n>", { "ljp" }, function(a)
    _cs.loopJpVal = tonumber(a[2]) or 50
    applyLoopJp()
    if _cs.loopJpCharConn then
      _cs.loopJpCharConn:Disconnect()
    end
    _cs.loopJpCharConn = _nvL.lp.CharacterAdded:Connect(function()
      task.wait(0.1)
      if _cs.loopJpVal then
        applyLoopJp()
      end
    end)
  end)
  reg("unloopjp", "Stop looping jump power", "", { "uljp" }, function()
    _cs.loopJpVal = nil
    if _cs.loopJpConn then
      _cs.loopJpConn:Disconnect()
      _cs.loopJpConn = nil
    end
    if _cs.loopJpCharConn then
      _cs.loopJpCharConn:Disconnect()
      _cs.loopJpCharConn = nil
    end
  end)
  reg("reanim", "Open reanim animations panel", "", function()
    _G._nvEnsurePanel("_reanimPanel", _G._initReanimPanel or _initReanimPanel)
    if not _G._reanimPanel then
      return
    end
    _G._reanimPanel.Visible = not _G._reanimPanel.Visible
    if _G._reanimPanel.Visible and not _G._reanimLoaded then
      _G.loadReanimAPI(nil)
    end
  end)
  reg("rewind", "Open rewind panel (hold key to rewind position)", "", function()
    _G._nvEnsurePanel("_rewindPanel", _G._initRewindPanel or _initRewindPanel)
    if _G._rewindPanel then
      _G._rewindPanel.Visible = not _G._rewindPanel.Visible
    end
  end)
  reg("freeze", "Anchor all your character parts (client)", "", { "fr" }, function()
    local char = _nvL.lp.Character
    if not char then
      return
    end
    for _, part in char:GetChildren() do
      if part:IsA("BasePart") then
        part.Anchored = true
      end
    end
    _nvL.notify("Freeze", "Character frozen")
  end)
  reg("unfreeze", "Unanchor your character", "", { "ufr", "thaw" }, function()
    local char = _nvL.lp.Character
    if not char then
      return
    end
    for _, part in char:GetChildren() do
      if part:IsA("BasePart") then
        part.Anchored = false
      end
    end
    _nvL.notify("Freeze", "Character unfrozen")
  end)
  reg("shiftlock", "Turn shift lock on or off (same as the button)", "", { "sl" }, function()
    local U = env.U
    if not U.slToggle then return end
    _nvL.notify("Shiftlock", U.slToggle() and "ON" or "OFF")
  end)
  reg("shiftlockbutton", "Show or hide the shift lock button", "", { "slb", "slbutton" }, function()
    state.slOn = not state.slOn
    if not state.slOn and U.slToggle then U.slToggle(false) end
    if U.slApply then U.slApply() end
    if U.syncAll then U.syncAll() end
    _nvL.notify("Shiftlock button", state.slOn and "Shown" or "Hidden")
  end)
  local _disableSitConn = nil
  reg("disablesit", "Prevent your character from sitting", "", {
    "ds",
  }, function()
    if _disableSitConn then
      _nvL.notify("DisableSit", "Already active")
      return
    end
    local function hookHum(char)
      local hum = char and char:FindFirstChildOfClass("Humanoid")
      if hum then
        if _disableSitConn then
          _disableSitConn:Disconnect()
        end
        _disableSitConn = hum:GetPropertyChangedSignal("Sit"):Connect(function()
          runService.Heartbeat:Wait()
          local wasSat, seat = hum.Sit, hum.SeatPart
          hum.Sit = false
          if not wasSat then
            return
          end
          task.wait(0.1)
          if hum.Sit or hum.SeatPart or not hum.Parent then
            return
          end
          local alert = _G._nv_islandAlert
          if not alert then
            return
          end
          local owner
          for _, p in players:GetPlayers() do
            if p ~= _nvL.lp and p.Character and seat and seat:IsDescendantOf(p.Character) then
              owner = p
              break
            end
          end
          alert({
            kind = "seat",
            title = "Kept you from sitting",
            sub = owner and ("Seat from " .. owner.DisplayName .. "'s character") or nil,
            source = owner and owner.DisplayName or nil,
            icon = "prohibited",
          })
        end)
      end
    end
    hookHum(_nvL.lp.Character)
    if _cs.disableSitAdded then
      _cs.disableSitAdded:Disconnect()
    end
    _cs.disableSitAdded = _nvL.lp.CharacterAdded:Connect(function(c)
      hookHum(c)
    end)
    _nvL.notify("DisableSit", "Sitting disabled")
  end)
  reg("enablesit", "Re-enable sitting", "", function()
    if _disableSitConn then
      _disableSitConn:Disconnect()
      _disableSitConn = nil
    end
    if _cs.disableSitAdded then
      _cs.disableSitAdded:Disconnect()
      _cs.disableSitAdded = nil
    end
    _nvL.notify("DisableSit", "Sitting re-enabled")
  end)
  reg("disableanims", "Disable character animations", "", function()
    local char = _nvL.lp.Character
    local anim = char and char:FindFirstChild("Animate")
    if anim then
      anim.Disabled = true
    end
    _nvL.notify("Anims", "Disabled")
  end)
  reg("enableanims", "Enable character animations", "", function()
    local char = _nvL.lp.Character
    local anim = char and char:FindFirstChild("Animate")
    if anim then
      anim.Disabled = false
    end
    _nvL.notify("Anims", "Enabled")
  end)
  reg("hipheight", "Set humanoid hip height", "<n>", { "hh" }, function(a)
    local v = tonumber(a[2])
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if hum and v then
      hum.HipHeight = v
      _nvL.notify("HipHeight", "Set to " .. v)
    end
  end)
  local _antisitConn = nil
  reg("antisit", "Prevent being sat in a seat", "", { "as2" }, function()
    if _antisitConn then
      _nvL.notify("AntiSit", "Already active")
      return
    end
    _antisitConn = runService.Heartbeat:Connect(function()
      local char = _nvL.lp.Character
      local root = char and char:FindFirstChild("HumanoidRootPart")
      if root and root.AssemblyLinearVelocity == Vector3.zero then
        local seat = char:FindFirstChildOfClass("Seat")
          or char.Parent and char.Parent:FindFirstChildOfClass("Seat")
        if seat then
          pcall(function()
            seat:Sit(nil)
          end)
        end
      end
    end)
    _nvL.notify("AntiSit", "Enabled")
  end)
  reg("unantisit", "Disable antisit", "", { "uas" }, function()
    if _antisitConn then
      _antisitConn:Disconnect()
      _antisitConn = nil
    end
    _nvL.notify("AntiSit", "Disabled")
  end)
  do
    local _animConn = nil
    local _animPresets = {
      dance = 182435998,
      dance2 = 182491277,
      dance3 = 182491423,
      sit = 178130996,
      idle = 180435571,
      walk = 180426354,
      jump = 125750702,
      fall = 180436148,
      climb = 180436334,
    }
    reg("anim", "Play animation by name or ID", "<s>", { "ani" }, function(a)
      local arg = a[2] or ""
      local id = tonumber(arg) or _animPresets[arg:lower()]
      if not id then
        _nvL.notify(
          "Anim",
          [[Unknown anim. Try: dance dance2 dance3 sit idle walk jump fall climb, or an ID]]
        )
        return
      end
      local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      if not hum then
        return
      end
      if _animConn then
        pcall(function()
          _animConn:Disconnect()
        end)
      end
      local anim = createInstance("Animation", { AnimationId = "rbxassetid://" .. id })
      local track = hum:LoadAnimation(anim)
      track:Play()
      _animConn = track.Stopped:Connect(function()
        track:Play(0.1, 1, 1)
      end)
      _nvL.notify("Anim", "Playing " .. arg)
    end)
    reg("stopanim", "Stop looping animation", "", { "sa", "stopani" }, function()
      if _animConn then
        _animConn:Disconnect()
        _animConn = nil
      end
      local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      if hum then
        for _, t in hum:GetPlayingAnimationTracks() do
          t:Stop()
        end
      end
      _nvL.notify("Anim", "Stopped")
    end)
  end
  reg("sit", "Make your character sit", "", function()
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then
      hum.Sit = true
    end
    _nvL.notify("Sit", "Sitting")
  end)
  do
    local _drift = { on = false }
    local function stopDrift(silent)
      _drift.on = false
      if _drift.hb then
        pcall(function()
          _drift.hb:Disconnect()
        end)
        _drift.hb = nil
      end
      if _drift.died then
        pcall(function()
          _drift.died:Disconnect()
        end)
        _drift.died = nil
      end
      if _drift.charAdded then
        pcall(function()
          _drift.charAdded:Disconnect()
        end)
        _drift.charAdded = nil
      end
      local char = _nvL.lp.Character
      local hum = char and char:FindFirstChildOfClass("Humanoid")
      local root = char and getRootPart(char)
      if root then
        pcall(function()
          local g = root:FindFirstChild("_nvDriftGyro")
          local v = root:FindFirstChild("_nvDriftVel")
          if g then
            g:Destroy()
          end
          if v then
            v:Destroy()
          end
        end)
      end
      if hum then
        pcall(function()
          hum.Sit = false
          hum.AutoRotate = true
          if _drift.walkSpeed then
            hum.WalkSpeed = _drift.walkSpeed
          end
        end)
      end
      _drift.walkSpeed = nil
      if not silent then
        _nvL.notify("Drift", "Disabled")
      end
    end
    reg("drift", "Sit and ice-slide with WASD", "<s>", { "ice", "slide" }, function(a)
      if _isMobile then
        _nvL.notify("Drift", "You are unable to use this command.")
        return
      end
      local liveMul = tonumber(a[2])
      if _drift.on and liveMul then
        liveMul = math.clamp(liveMul, 0.2, 8)
        _drift.max = 78 * liveMul
        _drift.accel = 52 * liveMul
        _nvL.notify("Drift", "Speed x" .. liveMul, 3)
        return
      end
      if _drift.on then
        stopDrift(true)
      end
      local char = _nvL.lp.Character
      if not char then
        return
      end
      local hum = char:FindFirstChildOfClass("Humanoid")
      local root = getRootPart(char)
      if not hum or not root then
        return
      end
      pcall(_nvL.NOFLY)
      local spdMul = tonumber(a[2]) or 1
      if spdMul < 0.2 then
        spdMul = 0.2
      end
      if spdMul > 8 then
        spdMul = 8
      end
      _drift.walkSpeed = hum.WalkSpeed
      _drift.on = true
      pcall(function()
        hum.Sit = true
        hum.AutoRotate = false
        hum.WalkSpeed = 0
      end)
      local lv = root.CFrame.LookVector
      local yaw = math.atan2(-lv.X, -lv.Z)
      local vel = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
      local bg = createInstance(
        "BodyGyro",
        {
          Name = "_nvDriftGyro",
          MaxTorque = Vector3.new(8e5, 8e5, 8e5),
          P = 2e4,
          D = 800,
          CFrame = CFrame.Angles(0, yaw, 0),
          Parent = root,
        }
      )
      local bv = createInstance(
        "BodyVelocity",
        { Name = "_nvDriftVel", MaxForce = Vector3.new(6e4, 0, 6e4), Velocity = vel, Parent = root }
      )
      _drift.max = 78 * spdMul
      _drift.accel = 52 * spdMul
      _drift.died = hum.Died:Connect(function()
        stopDrift(true)
        local prof = _G._nv_profileRuntime
        if prof and prof.drop then
          prof:drop("drift")
        end
      end)
      _drift.charAdded = _nvL.lp.CharacterAdded:Connect(function()
        stopDrift(true)
        local prof = _G._nv_profileRuntime
        if prof and prof.drop then
          prof:drop("drift")
        end
      end)
      _drift.hb = runService.Heartbeat:Connect(function(dt)
        if not _drift.on then
          return
        end
        if not root or not root.Parent then
          root = getRootPart(_nvL.lp.Character)
          hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
          if not root or not hum then
            return
          end
          bg.Parent = root
          bv.Parent = root
        end
        if hum and hum.Parent then
          if not hum.Sit then
            hum.Sit = true
          end
          if hum.AutoRotate then
            hum.AutoRotate = false
          end
        end
        dt = math.clamp(_nvN(dt), 0.001, 0.05)
        local throttle = 0
        local steer = 0
        if not userInputService:GetFocusedTextBox() then
          if userInputService:IsKeyDown(Enum.KeyCode.W) then
            throttle = _nvN(throttle) + 1
          end
          if userInputService:IsKeyDown(Enum.KeyCode.S) then
            throttle = _nvN(throttle) - 1
          end
          if userInputService:IsKeyDown(Enum.KeyCode.A) then
            steer = _nvN(steer) + 1
          end
          if userInputService:IsKeyDown(Enum.KeyCode.D) then
            steer = _nvN(steer) - 1
          end
        end
        local speed = vel.Magnitude
        local turn = 2.35 * (0.32 + 0.68 * (1 - math.clamp(speed / math.max(_drift.max, 1), 0, 1)))
        yaw = _nvN(yaw) + _nvN(steer) * turn * dt
        local fwd = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
        if throttle > 0 then
          vel = vel + fwd * (_drift.accel * dt)
        elseif throttle < 0 then
          vel = vel - fwd * (_drift.accel * 0.55 * dt)
        end
        local along = fwd * vel:Dot(fwd)
        local side = vel - along
        side = side * math.exp(-1.05 * dt)
        vel = (along + side) * math.exp(-0.16 * dt)
        if vel.Magnitude > _drift.max then
          vel = vel.Unit * _drift.max
        end
        bv.Velocity = Vector3.new(vel.X, 0, vel.Z)
        bg.CFrame = CFrame.Angles(0, yaw, 0)
      end)
      _nvL.notify("Drift", "Enabled ,  WASD to slide")
    end)
    reg("undrift", "Stop drifting", "", {
      "udrift",
      "nodrift",
      "unice",
    }, function()
      if not _drift.on then
        _nvL.notify("Drift", "Not active")
        return
      end
      stopDrift(false)
    end)
  end
  local _savedHats = {}
  reg("nohats", "Remove your accessories", "", { "nh" }, function()
    local char = _nvL.lp.Character
    if not char then
      return
    end
    _savedHats = {}
    for _, v in char:GetChildren() do
      if v:IsA("Accessory") or v:IsA("Hat") then
        _savedHats[#_savedHats + 1] = { obj = v, name = v.Name }
        v.Parent = nil
      end
    end
    _nvL.notify("NoHats", "Removed " .. #_savedHats .. " accessories")
  end)
  reg("hats", "Restore removed accessories", "", { "rh" }, function()
    local char = _nvL.lp.Character
    if not char then
      return
    end
    for _, d in _savedHats do
      pcall(function()
        d.obj.Parent = char
      end)
    end
    _savedHats = {}
    _nvL.notify("Hats", "Restored")
  end)
  reg("drophats", "Drop hats as physical objects", "", { "dh" }, function()
    local char = _nvL.lp.Character
    if not char then
      return
    end
    local count = 0
    for _, v in char:GetChildren() do
      if v:IsA("Accessory") or v:IsA("Hat") then
        local handle = v:FindFirstChild("Handle")
        if handle then
          handle.Parent = workspace
          count = count + 1
        end
      end
    end
    _nvL.notify("DropHats", "Dropped " .. count)
  end)
  reg("respawn", "Respawn your character", "", { "resp" }, function()
    _nvL.lp:LoadCharacter()
    _nvL.notify("Respawn", "Respawning...")
  end)
  reg("naked", "Remove all clothing", "", { "nkd" }, function()
    local char = _nvL.lp.Character
    if not char then
      return
    end
    for _, clothes in char:GetChildren() do
      if clothes:IsA("Shirt") or clothes:IsA("Pants") or clothes:IsA("ShirtGraphic") then
        clothes:Destroy()
      end
    end
    _nvL.notify("Naked", "Clothing removed")
  end)
  local function doNPC(enabled)
    _G._npcControl.enabled = enabled
    if not enabled then
      if _G._npcControl.conn then
        _G._npcControl.conn:Disconnect()
        _G._npcControl.conn = nil
      end
      return
    end
    local function moveToRandom()
      local char = _nvL.lp.Character
      local hum = char and char:FindFirstChildOfClass("Humanoid")
      local root = char and char:FindFirstChild("HumanoidRootPart")
      if not (char and hum and root) then
        return
      end
      local offset = Vector3.new(math.random(-30, 30), 0, math.random(-30, 30))
      local tar = root.Position + offset
      _G._npcControl.target = tar
      hum:MoveTo(tar)
    end
    if _G._npcControl.conn then
      _G._npcControl.conn:Disconnect()
    end
    _G._npcControl.conn = runService.Heartbeat:Connect(function(dt)
      local char = _nvL.lp.Character
      local hum = char and char:FindFirstChildOfClass("Humanoid")
      local root = char and char:FindFirstChild("HumanoidRootPart")
      if not (char and hum and root) then
        return
      end
      local ctrl = _G._npcControl
      ctrl.moveCooldown = ctrl.moveCooldown - dt
      ctrl.jumpCooldown = (ctrl.jumpCooldown or 0) - dt
      ctrl.moveTimeout = (ctrl.moveTimeout or 0) + dt
      if hum.Sit then
        hum.Sit = false
        hum.Jump = true
        ctrl.jumpCooldown = 1.5
        return
      end
      if ctrl.target and (root.Position - ctrl.target).Magnitude < 2 then
        ctrl.target = nil
      end
      if not ctrl.target or ctrl.moveTimeout > 5 then
        if ctrl.moveCooldown <= 0 then
          moveToRandom()
          ctrl.moveCooldown = math.random(2, 4)
          ctrl.moveTimeout = 0
        end
      end
      local fwd = root.CFrame.LookVector
      local origin = root.Position + Vector3.new(0, 2, 0)
      local rp = RaycastParams.new()
      rp.FilterType = Enum.RaycastFilterType.Exclude
      rp.FilterDescendantsInstances = { char }
      local res = workspace:Raycast(origin, fwd * 3 + Vector3.new(0, -2, 0), rp)
      if res and ctrl.jumpCooldown <= 0 then
        local part = res.Instance
        local model = part and part:FindFirstAncestorOfClass("Model")
        local isPlr = model and players:GetPlayerFromCharacter(model)
        if part.CanCollide and not isPlr then
          if hum:GetState() == Enum.HumanoidStateType.Running then
            hum.Jump = true
            ctrl.jumpCooldown = 1.5
          end
        end
      end
    end)
  end
  reg("npc", "Start acting like an NPC", "", function()
    doNPC(true)
    _nvL.notify("NPC", "Started acting like an NPC")
  end)
  reg("unnpc", "Stop acting like an NPC", "", function()
    doNPC(false)
    _nvL.notify("NPC", "Stopped acting like an NPC")
  end)
  reg("stopnpc", "Stop acting like an NPC", "", function()
    doNPC(false)
    _nvL.notify("NPC", "Stopped acting like an NPC")
  end)
  do
    local wallTpConn = nil
    local _wallTpState = nil
    local function wallTpFlat(v)
      if typeof(v) ~= "Vector3" then
        return nil
      end
      v = Vector3.new(v.X, 0, v.Z)
      if v.Magnitude <= 0.05 then
        return nil
      end
      return v.Unit
    end
    local function wallTpHumModel(inst)
      if not (inst and typeof(inst) == "Instance") then
        return nil
      end
      local cur = inst
      while cur and cur ~= workspace do
        if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") then
          return cur
        end
        cur = cur.Parent
      end
      return nil
    end
    local function wallTpValidPart(part, char)
      if not (part and part:IsA("BasePart")) then
        return false
      end
      if char and part:IsDescendantOf(char) then
        return false
      end
      local ok, cc = pcall(function()
        return part.CanCollide
      end)
      if not ok or cc ~= true then
        return false
      end
      if wallTpHumModel(part) then
        return false
      end
      return true
    end
    local function wallTpStop(silent)
      if wallTpConn then
        wallTpConn:Disconnect()
        wallTpConn = nil
      end
      _wallTpState = nil
      if not silent then
        _nvL.notify("WallTP", "Disabled")
      end
    end
    reg("walltp", "Toggle wall top teleport", "", { "wtp" }, function()
      if wallTpConn then
        wallTpStop()
        local prof = _G._nv_profileRuntime
        if prof and prof.drop then
          task.defer(prof.drop, prof, "walltp")
        end
        return
      end
      local st = { acc = 0, last = nil, t = 0 }
      _wallTpState = st
      wallTpConn = runService.Heartbeat:Connect(function(dt)
        st.acc = _nvN(st.acc) + _nvN(dt)
        if st.acc < 0.06 then
          return
        end
        st.acc = 0
        local char = _nvL.lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (char and root and hum and hum.Health > 0) then
          return
        end
        local params = RaycastParams.new()
        pcall(function()
          params.FilterType = Enum.RaycastFilterType.Exclude
        end)
        pcall(function()
          params.FilterDescendantsInstances = { char }
        end)
        local rs = Vector3.new(2, 2, 1)
        local dist = 2.25
        local look = wallTpFlat(root.CFrame.LookVector)
        local right = wallTpFlat(root.CFrame.RightVector)
        local mv = wallTpFlat(hum.MoveDirection)
        local dirs = {}
        if mv then
          dirs[#dirs + 1] = mv
        end
        if look then
          dirs[#dirs + 1] = look
          dirs[#dirs + 1] = -look
        end
        if right then
          dirs[#dirs + 1] = right
          dirs[#dirs + 1] = -right
        end
        if #dirs == 0 then
          return
        end
        local best, bestD
        for _, dir in dirs do
          local res = workspace:Raycast(root.Position, dir * dist, params)
          if
            res
            and res.Instance
            and wallTpValidPart(res.Instance, char)
            and math.abs((res.Normal or Vector3.zero).Y) < 0.6
          then
            local d = (res.Position - root.Position).Magnitude
            if not bestD or d < bestD then
              best = res
              bestD = d
            end
          end
        end
        if not best then
          st.last = nil
          return
        end
        local part = best.Instance
        local now = os.clock()
        if st.last == part and now - st.t < 0.4 then
          return
        end
        local partTop = part.Position.Y + part.Size.Y * 0.5
        if root.Position.Y > partTop + 1.5 then
          return
        end
        st.last = part
        st.t = now
        local hip = tonumber(hum.HipHeight) or 2
        local pad = math.max(hip + rs.Y * 0.5 + 0.35, rs.Y + 1)
        local pos = Vector3.new(root.Position.X, partTop + pad, root.Position.Z)
        local lk = wallTpFlat(root.CFrame.LookVector) or Vector3.new(0, 0, -1)
        local cf = CFrame.new(pos, pos + lk)
        pcall(function()
          root.AssemblyLinearVelocity = Vector3.zero
        end)
        pcall(function()
          root.CFrame = cf
        end)
        pcall(function()
          char:PivotTo(cf)
        end)
      end)
      _nvL.notify("WallTP", "Enabled")
    end)
    reg("unwalltp", "Disable wall top teleport", "", { "uwtp" }, function()
      wallTpStop()
    end)
  end
  do
    local spinPart = nil
    local spinThingy = nil
    local function doSpin(speed)
      if spinThingy and spinThingy.Parent and spinPart and spinPart.Parent then
        spinThingy.AngularVelocity = Vector3.new(0, speed, 0)
        _nvL.notify("Spin", "Spinning at speed " .. tostring(speed))
        return
      end
      if spinThingy then
        pcall(function()
          spinThingy:Destroy()
        end)
        spinThingy = nil
      end
      if spinPart then
        pcall(function()
          spinPart:Destroy()
        end)
        spinPart = nil
      end
      local char = _nvL.lp.Character
      local root = char and char:FindFirstChild("HumanoidRootPart")
      if not root then
        _nvL.notify("Spin", "No character")
        return
      end
      spinPart = createInstance(
        "Part",
        {
          Anchored = false,
          CanCollide = false,
          Transparency = 1,
          Size = Vector3.new(1, 1, 1),
          CFrame = root.CFrame,
          Parent = workspace,
        }
      )
      spinThingy = createInstance(
        "BodyAngularVelocity",
        {
          Parent = spinPart,
          MaxTorque = Vector3.new(0, math.huge, 0),
          AngularVelocity = Vector3.new(0, speed, 0),
        }
      )
      local weld =
        createInstance("WeldConstraint", { Part0 = spinPart, Part1 = root, Parent = spinPart })
      _nvL.notify("Spin", "Spinning at speed " .. tostring(speed))
    end
    local function doUnspin()
      if spinThingy then
        pcall(function()
          spinThingy:Destroy()
        end)
        spinThingy = nil
      end
      if spinPart then
        pcall(function()
          spinPart:Destroy()
        end)
        spinPart = nil
      end
      _nvL.notify("Spin", "Stopped")
    end
    reg("spin", "Spin your character", "<n>", { "sn" }, function(parts)
      doSpin(tonumber(parts[2]) or 20)
    end)
    reg("unspin", "Stop spinning", "", { "usn" }, function()
      doUnspin()
    end)
  end
  do
    local hamsterActive = false
    local hamsterSpeed = 30
    local hamsterRenderConn = nil
    local hamsterJumpConn = nil
    local hamsterDiedConn = nil
    local hamsterBall = nil
    local hamsterOldCollide = {}
    local hamsterOldCamSubj = nil
    local hamsterRootState = nil
    local hamsterHumState = nil
    local function hamsterCleanup(silent)
      hamsterActive = false
      if hamsterRenderConn then
        hamsterRenderConn:Disconnect()
        hamsterRenderConn = nil
      end
      if hamsterJumpConn then
        hamsterJumpConn:Disconnect()
        hamsterJumpConn = nil
      end
      if hamsterDiedConn then
        hamsterDiedConn:Disconnect()
        hamsterDiedConn = nil
      end
      if hamsterBall and hamsterRootState then
        pcall(function()
          hamsterBall.Shape = hamsterRootState.Shape
          hamsterBall.Size = hamsterRootState.Size
          hamsterBall.Transparency = hamsterRootState.Transparency
          hamsterBall.Material = hamsterRootState.Material
        end)
      end
      if hamsterHumState then
        local char = _nvL.lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
          pcall(function()
            hum.HipHeight = hamsterHumState.HipHeight
            hum.PlatformStand = hamsterHumState.PlatformStand
            hum.AutoRotate = hamsterHumState.AutoRotate
          end)
        end
      end
      for part, col in hamsterOldCollide do
        pcall(function()
          part.CanCollide = col
        end)
      end
      hamsterOldCollide = {}
      local cam = workspace.CurrentCamera
      if cam and hamsterOldCamSubj then
        pcall(function()
          cam.CameraSubject = hamsterOldCamSubj
        end)
      end
      hamsterBall = nil
      hamsterRootState = nil
      hamsterHumState = nil
      hamsterOldCamSubj = nil
      if not silent then
        _nvL.notify("Hamster", "Disabled")
      end
    end
    reg("hamster", "Turn into a hamster ball", "<n>", { "hm" }, function(parts)
      if hamsterActive then
        local v = tonumber(parts[2])
        if v then
          hamsterSpeed = v
          _nvL.notify("Hamster", "Speed " .. v, 3)
        else
          _nvL.notify("Hamster", "Already enabled")
        end
        return
      end
      hamsterSpeed = tonumber(parts[2]) or 30
      local JUMP_POWER = 60
      local JUMP_GAP = 0.3
      local char = _nvL.lp.Character
      if not char then
        _nvL.notify("Hamster", "No character")
        return
      end
      local humanoid = char:FindFirstChildOfClass("Humanoid")
      local ball = char:FindFirstChild("HumanoidRootPart")
      if not humanoid or not ball then
        _nvL.notify("Hamster", "Missing humanoid/root")
        return
      end
      local cam = workspace.CurrentCamera
      hamsterOldCamSubj = cam and cam.CameraSubject or nil
      hamsterOldCollide = {}
      hamsterRootState = {
        Shape = ball.Shape,
        Size = ball.Size,
        Transparency = ball.Transparency,
        Material = ball.Material,
      }
      hamsterHumState = {
        HipHeight = humanoid.HipHeight,
        PlatformStand = humanoid.PlatformStand,
        AutoRotate = humanoid.AutoRotate,
      }
      for _, v in char:GetDescendants() do
        if v:IsA("BasePart") then
          hamsterOldCollide[v] = v.CanCollide
          v.CanCollide = false
        end
      end
      ball.Shape = Enum.PartType.Ball
      ball.Size = Vector3.new(5, 5, 5)
      local params = RaycastParams.new()
      pcall(function()
        params.FilterType = Enum.RaycastFilterType.Exclude
      end)
      pcall(function()
        params.FilterDescendantsInstances = { char }
      end)
      hamsterActive = true
      hamsterBall = ball
      if cam then
        cam.CameraSubject = ball
      end
      local CONTROL_RESPONSE = 12
      local MAX_ANGULAR_SPEED = 30
      hamsterRenderConn = runService.PreSimulation:Connect(function(delta)
        if not hamsterActive or not ball.Parent or not humanoid.Parent then
          return
        end
        ball.CanCollide = true
        humanoid.PlatformStand = true
        if game:GetService("UserInputService"):GetFocusedTextBox() then
          return
        end
        local move = humanoid.MoveDirection
        local horizontalMove = Vector3.new(move.X, 0, move.Z)
        local targetAngularVelocity = Vector3.zero
        if horizontalMove.Magnitude > 0.001 then
          local rollingAxis = Vector3.yAxis:Cross(horizontalMove.Unit)
          local angularSpeed = math.min(hamsterSpeed / (ball.Size.Y * 0.5), MAX_ANGULAR_SPEED)
          targetAngularVelocity = rollingAxis * angularSpeed
        end
        local alpha = 1 - math.exp(-CONTROL_RESPONSE * delta)
        ball.AssemblyAngularVelocity =
          ball.AssemblyAngularVelocity:Lerp(targetAngularVelocity, alpha)
      end)
      hamsterJumpConn = game:GetService("UserInputService").JumpRequest:Connect(function()
        if not hamsterActive or not ball or not ball.Parent then
          return
        end
        local res = workspace:Raycast(
          ball.Position,
          Vector3.new(0, -((ball.Size.Y / 2) + JUMP_GAP), 0),
          params
        )
        if res then
          ball.Velocity = ball.Velocity + Vector3.new(0, JUMP_POWER, 0)
        end
      end)
      hamsterDiedConn = humanoid.Died:Connect(function()
        hamsterCleanup(true)
        local prof = _G._nv_profileRuntime
        if prof and prof.drop then
          prof:drop("hamster")
        end
      end)
      _nvL.notify("Hamster", "Enabled ,  jump with space!")
    end)
    reg("unhamster", "Disable hamster ball", "", { "uhm" }, function()
      if not hamsterActive then
        _nvL.notify("Hamster", "Not active")
        return
      end
      hamsterCleanup(false)
    end)
  end
end

]===] }
	NVSRC[#NVSRC + 1] = { "m094_aO", [===[
return function(env)
  local C = env.C
  local _cs = env._cs
  local _nvL = env._nvL
  local _nvN = env._nvN
  local createInstance = env.createInstance
  local findPlayers = env.findPlayers
  local getRootPart = env.getRootPart
  local players = env.players
  local reg = env.reg
  local runService = env.runService
  local tween = env.tween
  local userInputService = env.userInputService
  do
    local heliTrack, heliAnim, heliSound, heliDiedConn
    local HELI_ANIM = "129132611803602"
    local HELI_SOUND = "99103708154004"
    local function stopHelicopter(keepFly)
      if heliDiedConn then
        pcall(function()
          heliDiedConn:Disconnect()
        end)
        heliDiedConn = nil
      end
      if heliTrack then
        pcall(function()
          heliTrack:Stop(0)
        end)
        heliTrack = nil
      end
      if heliAnim then
        pcall(function()
          heliAnim:Destroy()
        end)
        heliAnim = nil
      end
      if heliSound then
        pcall(function()
          heliSound:Stop()
        end)
        pcall(function()
          heliSound:Destroy()
        end)
        heliSound = nil
      end
      if not keepFly then
        _nvL.NOFLY()
      end
    end
    reg("helicopter", "Fly while spinning like a helicopter", "", { "heli" }, function()
      local char = _nvL.lp.Character
      local hum = char and char:FindFirstChildOfClass("Humanoid")
      local root = char and getRootPart(char)
      if not hum or not root then
        _nvL.notify("Helicopter", "No character")
        return
      end
      stopHelicopter(true)
      _nvL.NOFLY()
      task.wait()
      _nvL.sFLY()
      local animator = hum:FindFirstChildOfClass("Animator")
      if not animator then
        animator = createInstance("Animator", { Parent = hum })
      end
      local anim = nil
      local okObjs, objs = pcall(function()
        return game:GetObjects("rbxassetid://" .. HELI_ANIM)
      end)
      if okObjs and objs and #objs > 0 then
        local item = objs[1]
        if item:IsA("Animation") then
          anim = item
        else
          anim = item:FindFirstChildWhichIsA("Animation", true)
        end
      end
      if not anim then
        anim = createInstance("Animation", { AnimationId = "rbxassetid://" .. HELI_ANIM })
      end
      heliAnim = anim
      local okLoad, track = pcall(function()
        return animator:LoadAnimation(anim)
      end)
      if okLoad and track then
        heliTrack = track
        heliTrack.Priority = Enum.AnimationPriority.Action4
        heliTrack.Looped = true
        pcall(function()
          heliTrack:Play(0.1, 1, 1)
        end)
      end
      heliSound = createInstance(
        "Sound",
        {
          Name = "NovolineHelicopter",
          SoundId = "rbxassetid://" .. HELI_SOUND,
          Volume = 0.35,
          Looped = true,
          RollOffMode = Enum.RollOffMode.InverseTapered,
          Parent = root,
        }
      )
      pcall(function()
        heliSound:Play()
      end)
      heliDiedConn = hum.Died:Connect(function()
        stopHelicopter(false)
        local prof = _G._nv_profileRuntime
        if prof and prof.drop then
          prof:drop("helicopter")
        end
      end)
      _nvL.notify("Helicopter", "Enabled ,  ;unhelicopter to stop")
    end)
    reg("unhelicopter", "Stop helicopter fly + anim", "", { "unheli", "noheli" }, function()
      stopHelicopter(false)
      _nvL.notify("Helicopter", "Disabled")
    end)
  end
  local function flingRestore()
    local saved = _cs.flingSaved
    _cs.flingSaved = nil
    if not saved then
      return
    end
    for part, was in saved do
      if part.Parent then
        pcall(function()
          part.CustomPhysicalProperties = was[1]
          part.Massless = was[2]
        end)
      end
    end
  end
  reg("fling", "Spin fling yourself", "", { "fl" }, function()
    if not _nvL.lp.Character or not getRootPart(_nvL.lp.Character) then
      return
    end
    _cs.flingActive = false
    _cs.flingSaved = _cs.flingSaved or {}
    for _, part in _nvL.lp.Character:GetDescendants() do
      if part:IsA("BasePart") then
        if not _cs.flingSaved[part] then
          _cs.flingSaved[part] = { part.CustomPhysicalProperties, part.Massless }
        end
        part.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
      end
    end
    _G._nvMove.setNoclip("fling", true)
    task.wait(0.1)
    local spin = createInstance(
      "BodyAngularVelocity",
      {
        Parent = getRootPart(_nvL.lp.Character),
        AngularVelocity = Vector3.new(0, 99999, 0),
        MaxTorque = Vector3.new(0, math.huge, 0),
        P = math.huge,
      }
    )
    for _, v in _nvL.lp.Character:GetChildren() do
      if v:IsA("BasePart") then
        v.Massless = true
      end
    end
    _cs.flingActive = true
    if _cs.flingDiedConn then
      _cs.flingDiedConn:Disconnect()
    end
    _cs.flingDiedConn = _nvL.lp.Character:FindFirstChildOfClass("Humanoid").Died:Connect(function()
      _cs.flingActive = false
      _G._nvMove.setNoclip("fling", false)
      flingRestore()
      local prof = _G._nv_profileRuntime
      if prof and prof.drop then
        prof:drop("fling")
      end
    end)
    task.spawn(function()
      repeat
        local root = getRootPart(_nvL.lp.Character)
        if root then
          for _, v in root:GetChildren() do
            if v.ClassName == "BodyAngularVelocity" then
              v.AngularVelocity = Vector3.new(0, 99999, 0)
            end
          end
        end
        task.wait(0.2)
        local root2 = getRootPart(_nvL.lp.Character)
        if root2 then
          for _, v in root2:GetChildren() do
            if v.ClassName == "BodyAngularVelocity" then
              v.AngularVelocity = Vector3.zero
            end
          end
        end
        task.wait(0.1)
      until not _cs.flingActive
    end)
  end)
  reg("unfling", "Stop flinging", "", { "ufl", "nofling" }, function()
    _cs.flingActive = false
    if _cs.flingDiedConn then
      _cs.flingDiedConn:Disconnect()
      _cs.flingDiedConn = nil
    end
    task.wait(0.1)
    if _nvL.lp.Character and getRootPart(_nvL.lp.Character) then
      for _, v in getRootPart(_nvL.lp.Character):GetChildren() do
        if v.ClassName == "BodyAngularVelocity" then
          v:Destroy()
        end
      end
      local root = getRootPart(_nvL.lp.Character)
      root.AssemblyLinearVelocity = Vector3.zero
      root.AssemblyAngularVelocity = Vector3.zero
    end
    flingRestore()
    _G._nvMove.setNoclip("fling", false)
  end)
  local _cwOriginals = {}
  reg("creepywalk", "Creepy looped walk/run anim", "", { "cw" }, function()
    local char = _nvL.lp.Character
    if not char then
      return
    end
    local animScript = char:FindFirstChild("Animate")
    if not animScript then
      return
    end
    local CREEPY_ID = "rbxassetid://88508412373927"
    _cwOriginals = {}
    for _, slotName in { "walk", "run" } do
      local slot = animScript:FindFirstChild(slotName)
      if slot then
        for _, desc in slot:GetDescendants() do
          if desc:IsA("Animation") then
            _cwOriginals[desc] = desc.AnimationId
            desc.AnimationId = CREEPY_ID
          end
        end
      end
    end
    animScript.Disabled = true
    task.wait(0.1)
    animScript.Disabled = false
  end)
  reg("uncreepywalk", "Restore walk/run animation", "", { "ucw" }, function()
    local char = _nvL.lp.Character
    if not char then
      _cwOriginals = {}
      return
    end
    local animScript = char:FindFirstChild("Animate")
    if animScript then
      for anim, origId in _cwOriginals do
        if anim and anim.Parent then
          anim.AnimationId = origId
        end
      end
      animScript.Disabled = true
      task.wait(0.1)
      animScript.Disabled = false
    end
    _cwOriginals = {}
  end)
  reg("facebang", "Open facebang control panel", "", { "fb" }, function()
    local pnl = _cs.fbBuild()
    pnl.Visible = not pnl.Visible
  end)
  reg("unfacebang", "Stop facebang", "", { "ufb" }, function()
    if _cs.fbStopNow then
      _cs.fbStopNow()
    end
  end)
  reg(
    "facebang2",
    [[Open facebang2 panel - weld method. Do not use on shitty executors.]],
    "",
    function()
      local pnl = _cs.fb2Build()
      pnl.Visible = not pnl.Visible
    end
  )
  reg(
    "unfacebang2",
    [[Stop facebang2 - weld method. Do not use on shitty executors.]],
    "",
    function()
      pcall(function()
        local st = _G._nvFB2
        if not st then
          return
        end
        st.active = false
        st.target = nil
        if st.hconn then
          st.hconn:Disconnect()
          st.hconn = nil
        end
        pcall(function()
          if st.physConn then
            st.physConn:Disconnect()
          end
        end)
        pcall(function()
          if st.followConn then
            st.followConn:Disconnect()
          end
        end)
        st.physConn = nil
        st.followConn = nil
        pcall(function()
          local r = getRootPart(_nvL.lp.Character)
          if r and r.Parent and typeof(sethiddenproperty) == "function" then
            _G._nv_setRepRoot(r, nil)
          end
        end)
        if st.enableAnims then
          st.enableAnims(_nvL.lp.Character)
        end
        if st.paint then
          st.paint(false)
        end
      end)
    end
  )
  reg("bang", "Open bang control panel", "", {
    "bng",
  }, function()
    pcall(function()
      local pnl = _cs.bangBuild()
      pnl.Visible = not pnl.Visible
    end)
  end)
  reg(
    "bang2",
    [[Open bang2 panel - weld method. Do not use on shitty executors.]],
    "",
    { "bng2" },
    function()
      pcall(function()
        local pnl = _cs.bg2Build()
        pnl.Visible = not pnl.Visible
      end)
    end
  )
  reg(
    "unbang2",
    "Stop bang2 - weld method. Do not use on shitty executors.",
    "",
    { "ubng2" },
    function()
      pcall(function()
        local st = _G._nvBG2
        if not st then
          return
        end
        st.active = false
        st.target = nil
        if st.hconn then
          st.hconn:Disconnect()
          st.hconn = nil
        end
        pcall(function()
          if st.physConn then
            st.physConn:Disconnect()
          end
        end)
        pcall(function()
          if st.followConn then
            st.followConn:Disconnect()
          end
        end)
        st.physConn = nil
        st.followConn = nil
        pcall(function()
          local r = getRootPart(_nvL.lp.Character)
          if r and r.Parent and typeof(sethiddenproperty) == "function" then
            _G._nv_setRepRoot(r, nil)
          end
        end)
        if st.enableAnims then
          st.enableAnims(_nvL.lp.Character)
        end
        if st.paint then
          st.paint(false)
        end
      end)
    end
  )
  do
    local rideJump = {}
    local function endRide(name, stop)
      if rideJump[name] then
        rideJump[name]:Disconnect()
        rideJump[name] = nil
      end
      pcall(stop)
      local prof = _G._nv_profileRuntime
      if prof and prof.remove then
        prof:remove(name)
      end
      if _G._nv_syncEffectPanels then
        task.defer(_G._nv_syncEffectPanels)
      end
      if _G._nv_syncCmdRowToggles then
        task.defer(pcall, _G._nv_syncCmdRowToggles)
      end
    end
    local function watchRide(name, stop)
      if rideJump[name] then
        rideJump[name]:Disconnect()
      end
      rideJump[name] = userInputService.JumpRequest:Connect(function()
        endRide(name, stop)
      end)
    end
    local function stopHeadsit()
      if _nvL.hsConn2 then
        _nvL.hsConn2:Disconnect()
        _nvL.hsConn2 = nil
      end
      _nvL.hsTarget = nil
      local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      if hum2 then
        hum2.Sit = false
      end
    end
    local function stopBackpack()
      if _nvL.bpConn2 then
        _nvL.bpConn2:Disconnect()
        _nvL.bpConn2 = nil
      end
      local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      if hum2 then
        hum2.Sit = false
      end
    end
    local function stopWeldRide(flag, physKey, followKey)
      _G[flag] = false
      pcall(function()
        if _G[physKey] then
          _G[physKey]:Disconnect()
        end
      end)
      pcall(function()
        if _G[followKey] then
          _G[followKey]:Disconnect()
        end
      end)
      _G[physKey] = nil
      _G[followKey] = nil
      pcall(function()
        local r = getRootPart(_nvL.lp.Character)
        if r and r.Parent and typeof(sethiddenproperty) == "function" then
          _G._nv_setRepRoot(r, nil)
        end
      end)
      local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      if hum2 then
        hum2.Sit = false
      end
    end
    local function stopHeadsit2()
      _G._nvHS2Target = nil
      stopWeldRide("_nvHS2", "_nvHS2phys", "_nvHS2follow")
    end
    local function stopBackpack2()
      stopWeldRide("_nvBP2", "_nvBP2phys", "_nvBP2follow")
    end
    reg("headsit", "Sit on player's head", "<p>", { "hs" }, function(a)
      local targets = findPlayers(a[2])
      if #targets == 0 then
        return
      end
      local p = targets[1]
      if p == _nvL.lp then
        _nvL.notify("Chat", "Cannot target yourself.")
        return
      end
      if _nvL.hsConn2 then
        _nvL.hsConn2:Disconnect()
      end
      local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      if hum2 then
        hum2.Sit = true
      end
      _nvL.hsConn2 = runService.Heartbeat:Connect(function()
        local seated = hum2 and hum2.Parent == _nvL.lp.Character and hum2.Sit
        if
          p.Parent
          and p.Character
          and getRootPart(p.Character)
          and getRootPart(_nvL.lp.Character)
          and seated
        then
          local myRoot = getRootPart(_nvL.lp.Character)
          myRoot.CFrame = getRootPart(p.Character).CFrame * CFrame.new(0, 1.6, 0.4)
          myRoot.AssemblyLinearVelocity = Vector3.zero
          myRoot.AssemblyAngularVelocity = Vector3.zero
        elseif not (p.Parent and getRootPart(_nvL.lp.Character) and seated) then
          task.defer(endRide, "headsit", stopHeadsit)
        end
      end)
      _nvL.hsTarget = p
      watchRide("headsit", stopHeadsit)
    end)
    reg("unheadsit", "Stop headsitting", "", { "uhs" }, function()
      endRide("headsit", stopHeadsit)
    end)
    reg(
      "headsit2",
      [[Sit on player's head - weld method. Do not use on shitty executors.]],
      "<p>",
      {
        "hs2",
      },
      function(a)
        local targets = findPlayers(a[2])
        if #targets == 0 then
          return
        end
        local p = targets[1]
        if p == _nvL.lp then
          _nvL.notify("Chat", "Cannot target yourself.")
          return
        end
        _G._nvHS2 = false
        _G._nvHS2Target = nil
        pcall(function()
          if _G._nvHS2phys then
            _G._nvHS2phys:Disconnect()
          end
        end)
        pcall(function()
          if _G._nvHS2follow then
            _G._nvHS2follow:Disconnect()
          end
        end)
        _G._nvHS2phys = nil
        _G._nvHS2follow = nil
        pcall(function()
          local r = getRootPart(_nvL.lp.Character)
          if r and r.Parent and typeof(sethiddenproperty) == "function" then
            _G._nv_setRepRoot(r, nil)
          end
        end)
        local myChar = _nvL.lp.Character
        local myRoot = myChar and getRootPart(myChar)
        local hum2 = myChar and myChar:FindFirstChildOfClass("Humanoid")
        if not myRoot or not hum2 then
          return
        end
        hum2.Sit = true
        _G._nvHS2 = true
        _G._nvHS2Target = p
        _G._nvHS2phys = runService.Heartbeat:Connect(function()
          if not _G._nvHS2 then
            return
          end
          pcall(function()
            local root = getRootPart(_nvL.lp.Character)
            local tp = p.Character
              and (p.Character:FindFirstChild("Head") or getRootPart(p.Character))
            if tp and root and root.Parent and typeof(sethiddenproperty) == "function" then
              _G._nv_setRepRoot(root, tp)
            end
          end)
        end)
        _G._nvHS2follow = runService.PreSimulation:Connect(function()
          if not _G._nvHS2 then
            return
          end
          local char = _nvL.lp.Character
          local root = char and getRootPart(char)
          local hum = char and char:FindFirstChildOfClass("Humanoid")
          if not p.Parent or not hum or not hum.Sit or not root then
            _G._nvHS2 = false
            task.defer(endRide, "headsit2", stopHeadsit2)
            return
          end
          pcall(function()
            local tp = p.Character
              and (p.Character:FindFirstChild("Head") or getRootPart(p.Character))
            if not tp then
              return
            end
            root.CFrame = tp.CFrame * CFrame.new(0, 1.6, 0.4)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
          end)
        end)
        watchRide("headsit2", stopHeadsit2)
        _nvL.notify("Headsit2", "Attached to " .. p.Name .. "'s head, jump to detach")
      end
    )
    reg(
      "unheadsit2",
      [[Stop headsit2 - weld method. Do not use on shitty executors.]],
      "",
      { "uhs2" },
      function()
        endRide("headsit2", stopHeadsit2)
      end
    )
    reg("backpack", "Ride on player's back", "<p>", { "bp" }, function(a)
      local targets = findPlayers(a[2])
      if #targets == 0 then
        return
      end
      local p = targets[1]
      if p == _nvL.lp then
        _nvL.notify("Chat", "Cannot target yourself.")
        return
      end
      if _nvL.bpConn2 then
        _nvL.bpConn2:Disconnect()
      end
      local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      if hum2 then
        hum2.Sit = true
      end
      _nvL.bpConn2 = runService.Heartbeat:Connect(function()
        if
          p.Character
          and getRootPart(p.Character)
          and getRootPart(_nvL.lp.Character)
          and hum2
          and hum2.Sit
        then
          local myRoot = getRootPart(_nvL.lp.Character)
          myRoot.CFrame = getRootPart(p.Character).CFrame
            * CFrame.new(0, -0.3, 1)
            * CFrame.Angles(0, math.pi, 0)
          myRoot.AssemblyLinearVelocity = Vector3.zero
          myRoot.AssemblyAngularVelocity = Vector3.zero
        else
          task.defer(endRide, "backpack", stopBackpack)
        end
      end)
      watchRide("backpack", stopBackpack)
    end)
    reg("unbackpack", "Stop riding back", "", { "ubp" }, function()
      endRide("backpack", stopBackpack)
    end)
    reg(
      "backpack2",
      [[Ride on player's back - weld method. Do not use on shitty executors.]],
      "<p>",
      function(a)
        local targets = findPlayers(a[2])
        if #targets == 0 then
          return
        end
        local p = targets[1]
        if p == _nvL.lp then
          _nvL.notify("Chat", "Cannot target yourself.")
          return
        end
        _G._nvBP2 = false
        pcall(function()
          if _G._nvBP2phys then
            _G._nvBP2phys:Disconnect()
          end
        end)
        pcall(function()
          if _G._nvBP2follow then
            _G._nvBP2follow:Disconnect()
          end
        end)
        _G._nvBP2phys = nil
        _G._nvBP2follow = nil
        pcall(function()
          local r = getRootPart(_nvL.lp.Character)
          if r and r.Parent and typeof(sethiddenproperty) == "function" then
            _G._nv_setRepRoot(r, nil)
          end
        end)
        local myChar = _nvL.lp.Character
        local myRoot = myChar and getRootPart(myChar)
        local hum2 = myChar and myChar:FindFirstChildOfClass("Humanoid")
        if not myRoot or not hum2 then
          return
        end
        pcall(function()
          hum2.Sit = true
        end)
        _G._nvBP2 = true
        _G._nvBP2phys = runService.Heartbeat:Connect(function()
          if not _G._nvBP2 then
            return
          end
          pcall(function()
            local root = getRootPart(_nvL.lp.Character)
            local tp = p.Character and getRootPart(p.Character)
            if tp and root and root.Parent and typeof(sethiddenproperty) == "function" then
              _G._nv_setRepRoot(root, tp)
            end
          end)
        end)
        _G._nvBP2follow = runService.PreSimulation:Connect(function()
          if not _G._nvBP2 then
            return
          end
          local char = _nvL.lp.Character
          local root = char and getRootPart(char)
          local hum = char and char:FindFirstChildOfClass("Humanoid")
          if not hum or not hum.Sit or not root then
            _G._nvBP2 = false
            task.defer(endRide, "backpack2", stopBackpack2)
            return
          end
          pcall(function()
            local tp = p.Character and getRootPart(p.Character)
            if not tp then
              return
            end
            root.CFrame = tp.CFrame * CFrame.new(0, -0.3, 1) * CFrame.Angles(0, math.pi, 0)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
          end)
        end)
        watchRide("backpack2", stopBackpack2)
        _nvL.notify("Backpack2", "Attached to " .. p.Name .. ", jump to detach")
      end
    )
    reg(
      "unbackpack2",
      [[Stop backpack2 - weld method. Do not use on shitty executors.]],
      "",
      function()
        endRide("backpack2", stopBackpack2)
      end
    )
  end
  do
    local SS_OFFSET = CFrame.new(0.95, -0.22, 0.52)
    local function nvShoulderSitCF(char)
      if not char then
        return nil
      end
      local cf = nil
      pcall(function()
        local head = char:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
          cf = head.CFrame * SS_OFFSET
          return
        end
        local root = getRootPart(char)
        if root then
          cf = root.CFrame * CFrame.new(1.1, 1.28, 0.52)
        end
      end)
      return cf
    end
    local function stopShoulderSit()
      pcall(function()
        if _nvL.ssConn then
          _nvL.ssConn:Disconnect()
        end
      end)
      _nvL.ssConn = nil
      pcall(function()
        local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
        if hum2 then
          hum2.Sit = false
        end
      end)
    end
    local function stopShoulderSit2()
      _G._nvSS2 = false
      pcall(function()
        if _G._nvSS2phys then
          _G._nvSS2phys:Disconnect()
        end
      end)
      pcall(function()
        if _G._nvSS2follow then
          _G._nvSS2follow:Disconnect()
        end
      end)
      _G._nvSS2phys = nil
      _G._nvSS2follow = nil
      pcall(function()
        local r = getRootPart(_nvL.lp.Character)
        if r and r.Parent and typeof(sethiddenproperty) == "function" then
          _G._nv_setRepRoot(r, nil)
        end
      end)
      pcall(function()
        local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
        if hum2 then
          hum2.Sit = false
        end
      end)
    end
    reg("shouldersit", "Sit on a player's shoulder", "<p>", { "ssit" }, function(a)
      local targets = findPlayers(a[2])
      if #targets == 0 then
        return
      end
      local p = targets[1]
      if p == _nvL.lp then
        _nvL.notify("Chat", "Cannot target yourself.")
        return
      end
      pcall(stopShoulderSit2)
      pcall(stopShoulderSit)
      local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      pcall(function()
        if hum2 then
          hum2.Sit = true
        end
      end)
      _nvL.ssConn = runService.Heartbeat:Connect(function()
        local tChar = p.Character
        if
          players:FindFirstChild(p.Name)
          and tChar
          and getRootPart(_nvL.lp.Character)
          and hum2
          and hum2.Sit
        then
          local sitCF = nvShoulderSitCF(tChar)
          local myRoot = getRootPart(_nvL.lp.Character)
          if sitCF and myRoot then
            pcall(function()
              myRoot.CFrame = sitCF
              myRoot.AssemblyLinearVelocity = Vector3.zero
              myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
          end
        else
          pcall(stopShoulderSit)
        end
      end)
      _nvL.notify("Shouldersit", "Sitting on " .. p.Name .. "'s shoulder")
    end)
    reg("unshouldersit", "Stop sitting on shoulder", "", { "ussit" }, function()
      stopShoulderSit()
      _nvL.notify("Shouldersit", "Stopped")
    end)
    reg(
      "shouldersit2",
      [[Sit on a player's shoulder - weld method. Do not use on shitty executors.]],
      "<p>",
      { "ssit2" },
      function(a)
        local targets = findPlayers(a[2])
        if #targets == 0 then
          local myRoot0 = getRootPart(_nvL.lp.Character)
          local best, bestD = nil, 1e9
          if myRoot0 then
            for _, pl in players:GetPlayers() do
              if pl ~= _nvL.lp and pl.Character then
                local r = getRootPart(pl.Character)
                if r then
                  local d = (r.Position - myRoot0.Position).Magnitude
                  if d < bestD then
                    bestD = d
                    best = pl
                  end
                end
              end
            end
          end
          if best then
            targets = { best }
          end
        end
        if #targets == 0 then
          _nvL.notify("Shouldersit2", "Player not found")
          return
        end
        local p = targets[1]
        if p == _nvL.lp then
          _nvL.notify("Chat", "Cannot target yourself.")
          return
        end
        stopShoulderSit()
        pcall(stopShoulderSit2)
        local myChar = _nvL.lp.Character
        local myRoot = myChar and getRootPart(myChar)
        local hum2 = myChar and myChar:FindFirstChildOfClass("Humanoid")
        if not myRoot or not hum2 then
          _nvL.notify("Shouldersit2", "No character")
          return
        end
        pcall(function()
          hum2.Sit = true
        end)
        _G._nvSS2 = true
        _G._nvSS2phys = runService.Heartbeat:Connect(function()
          if not _G._nvSS2 then
            return
          end
          pcall(function()
            local root = getRootPart(_nvL.lp.Character)
            local tp = p.Character
              and (p.Character:FindFirstChild("Head") or getRootPart(p.Character))
            if tp and root and root.Parent and typeof(sethiddenproperty) == "function" then
              _G._nv_setRepRoot(root, tp)
            end
          end)
        end)
        _G._nvSS2follow = runService.PreSimulation:Connect(function()
          if not _G._nvSS2 then
            return
          end
          local char = _nvL.lp.Character
          local root = char and getRootPart(char)
          local hum = char and char:FindFirstChildOfClass("Humanoid")
          if not hum or not hum.Sit or not root then
            pcall(stopShoulderSit2)
            return
          end
          pcall(function()
            local sitCF = nvShoulderSitCF(p.Character)
            if not sitCF then
              return
            end
            root.CFrame = sitCF
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
          end)
        end)
        _nvL.notify("Shouldersit2", "Attached to " .. p.Name .. "'s shoulder, jump to detach")
      end
    )
    reg(
      "unshouldersit2",
      [[Stop shouldersit2 - weld method. Do not use on shitty executors.]],
      "",
      {
        "ussit2",
      },
      function()
        stopShoulderSit2()
        _nvL.notify("Shouldersit2", "Stopped")
      end
    )
  end
  reg("carpet", "Lie under player", "<p>", { "cp" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local p = targets[1]
    if p == _nvL.lp then
      _nvL.notify("Chat", "Cannot target yourself.")
      return
    end
    local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if not hum2 then
      return
    end
    if _cs.carpetLoop then
      _cs.carpetLoop:Disconnect()
      _cs.carpetLoop = nil
    end
    if _cs.carpetDied then
      _cs.carpetDied:Disconnect()
      _cs.carpetDied = nil
    end
    if _cs.carpetTrack then
      pcall(function()
        _cs.carpetTrack:Stop()
      end)
      _cs.carpetTrack = nil
    end
    if _cs.carpetAnim then
      pcall(function()
        _cs.carpetAnim:Destroy()
      end)
      _cs.carpetAnim = nil
    end
    _cs.carpetAnim = createInstance("Animation", {
      AnimationId = "rbxassetid://282574440",
    })
    _cs.carpetTrack = hum2:LoadAnimation(_cs.carpetAnim)
    _cs.carpetTrack:Play(0.1, 1, 1)
    local tname = p.Name
    _cs.carpetDied = hum2.Died:Connect(function()
      if _cs.carpetLoop then
        _cs.carpetLoop:Disconnect()
        _cs.carpetLoop = nil
      end
      if _cs.carpetTrack then
        pcall(function()
          _cs.carpetTrack:Stop()
        end)
        _cs.carpetTrack = nil
      end
      if _cs.carpetAnim then
        pcall(function()
          _cs.carpetAnim:Destroy()
        end)
        _cs.carpetAnim = nil
      end
      if _cs.carpetDied then
        _cs.carpetDied:Disconnect()
        _cs.carpetDied = nil
      end
      local prof = _G._nv_profileRuntime
      if prof and prof.drop then
        prof:drop("carpet")
      end
    end)
    _cs.carpetLoop = runService.Heartbeat:Connect(function()
      pcall(function()
        local tp = players:FindFirstChild(tname)
        if tp and tp.Character then
          getRootPart(_nvL.lp.Character).CFrame = getRootPart(tp.Character).CFrame
        end
      end)
    end)
  end)
  reg("uncarpet", "Stop carpet", "", { "ucp" }, function()
    if _cs.carpetLoop then
      _cs.carpetLoop:Disconnect()
      _cs.carpetLoop = nil
    end
    if _cs.carpetDied then
      _cs.carpetDied:Disconnect()
      _cs.carpetDied = nil
    end
    if _cs.carpetTrack then
      pcall(function()
        _cs.carpetTrack:Stop()
      end)
      _cs.carpetTrack = nil
    end
    if _cs.carpetAnim then
      pcall(function()
        _cs.carpetAnim:Destroy()
      end)
      _cs.carpetAnim = nil
    end
  end)
  reg("stalk", "Follow player silently", "<p>", { "sk" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local p = targets[1]
    if _cs.stalkConn then
      _cs.stalkConn:Disconnect()
    end
    _cs.stalkTarget = p
    _cs.stalkConn = runService.Heartbeat:Connect(function()
      if _cs.stalkTarget ~= p then
        return
      end
      pcall(function()
        if p.Character then
          local myRoot = getRootPart(_nvL.lp.Character)
          local tRoot = getRootPart(p.Character)
          if myRoot and tRoot then
            myRoot.CFrame = tRoot.CFrame * CFrame.new(-3, 0, 5)
          end
        end
      end)
    end)
  end)
  reg("unstalk", "Stop stalking", "", { "usk" }, function()
    _cs.stalkTarget = nil
    if _cs.stalkConn then
      _cs.stalkConn:Disconnect()
      _cs.stalkConn = nil
    end
  end)
  local function stareFIXER(char, facePos)
    local root = getRootPart(char)
    if not root then
      return
    end
    local pos = root.Position
    local flatTarget = Vector3.new(facePos.X, pos.Y, facePos.Z)
    if (flatTarget - pos).Magnitude < 0.1 then
      return
    end
    root.CFrame = CFrame.new(pos, flatTarget)
  end
  reg("stare", "Stare at a player", "<p>", function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local p = targets[1]
    if _cs.stareConn then
      _cs.stareConn:Disconnect()
      _cs.stareConn = nil
    end
    if not (_nvL.lp.Character and getRootPart(_nvL.lp.Character)) then
      return
    end
    if not (p and p.Character and getRootPart(p.Character)) then
      return
    end
    local hum = _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then
      hum.AutoRotate = false
    end
    _cs.stareConn = runService.RenderStepped:Connect(function()
      if _nvL.lp.Character and p.Character and getRootPart(p.Character) then
        stareFIXER(_nvL.lp.Character, getRootPart(p.Character).Position)
      elseif not players:FindFirstChild(p.Name) then
        _cs.stareConn:Disconnect()
        _cs.stareConn = nil
      end
    end)
  end)
  reg("unstare", "Stop staring", "", function()
    if _cs.stareConn then
      _cs.stareConn:Disconnect()
      _cs.stareConn = nil
    end
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then
      hum.AutoRotate = true
    end
  end)
  reg("starenear", "Stare at the closest player", "", function()
    if _cs.stareNearConn then
      _cs.stareNearConn:Disconnect()
      _cs.stareNearConn = nil
    end
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then
      hum.AutoRotate = false
    end
    local function getClosest()
      local char = _nvL.lp.Character
      if not (char and getRootPart(char)) then
        return nil
      end
      local closest, dist = nil, math.huge
      local pos = getRootPart(char).Position
      for _, p in players:GetPlayers() do
        if p ~= _nvL.lp and p.Character and getRootPart(p.Character) then
          local d = (getRootPart(p.Character).Position - pos).Magnitude
          if d < dist then
            dist = d
            closest = p
          end
        end
      end
      return closest
    end
    _cs.stareNearConn = runService.RenderStepped:Connect(function()
      local char = _nvL.lp.Character
      if not (char and getRootPart(char)) then
        return
      end
      local target = getClosest()
      if target and target.Character and getRootPart(target.Character) then
        stareFIXER(char, getRootPart(target.Character).Position)
      end
    end)
  end)
  reg("unstarenear", "Stop staring at closest", "", function()
    if _cs.stareNearConn then
      _cs.stareNearConn:Disconnect()
      _cs.stareNearConn = nil
    end
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then
      hum.AutoRotate = true
    end
  end)
  do
    local function clearHeadstandParts()
      if _cs.headstandConn then
        _cs.headstandConn:Disconnect()
        _cs.headstandConn = nil
      end
      if _cs.headstandDied then
        _cs.headstandDied:Disconnect()
        _cs.headstandDied = nil
      end
      if _cs.headstandJumpConn then
        _cs.headstandJumpConn:Disconnect()
        _cs.headstandJumpConn = nil
      end
      for _, part in _cs.headstandParts do
        part:Destroy()
      end
      _cs.headstandParts = {}
    end
    local function stopHeadstand()
      clearHeadstandParts()
      local prof = _G._nv_profileRuntime
      if prof and prof.remove then
        prof:remove("headstand")
        if _G._nv_syncEffectPanels then
          task.defer(_G._nv_syncEffectPanels)
        end
      end
    end
    reg("headstand", "Stand on someone's head (jump to stop)", "<p>", {
      "hst",
    }, function(a)
      local targets = findPlayers(a[2])
      if #targets == 0 then
        _nvL.notify("Headstand", "Player not found")
        return false
      end
      local p = targets[1]
      if p == _nvL.lp then
        _nvL.notify("Chat", "Cannot target yourself.")
        return false
      end
      clearHeadstandParts()
      local char = _nvL.lp.Character
      if not char then
        return false
      end
      local hum = char:FindFirstChildOfClass("Humanoid")
      if not hum then
        return false
      end
      _cs.headstandDied = hum.Died:Connect(stopHeadstand)
      _cs.headstandJumpConn = userInputService.JumpRequest:Connect(stopHeadstand)
      local thick = 1
      local halfWidth = 2
      local halfDepth = 2
      local halfHeight = 3
      local walls = {
        { offset = CFrame.new(0, 0, halfDepth + thick / 500), size = Vector3.new(4, 6, thick) },
        { offset = CFrame.new(0, 0, -(halfDepth + thick / 500)), size = Vector3.new(4, 6, thick) },
        { offset = CFrame.new(halfWidth + thick / 500, 0, 0), size = Vector3.new(thick, 6, 4) },
        { offset = CFrame.new(-(halfWidth + thick / 500), 0, 0), size = Vector3.new(thick, 6, 4) },
        { offset = CFrame.new(0, halfHeight + thick / 500, 0), size = Vector3.new(4, thick, 4) },
        { offset = CFrame.new(0, -(halfHeight + thick / 500), 0), size = Vector3.new(4, thick, 4) },
      }
      for _, wall in walls do
        local part = createInstance(
          "Part",
          { Size = wall.size, Anchored = true, CanCollide = true, Transparency = 1, Parent = workspace }
        )
        _cs.headstandParts[#_cs.headstandParts + 1] = part
      end
      _cs.headstandConn = runService.PreSimulation:Connect(function()
        local plrChar = p.Character
        if
          players:FindFirstChild(p.Name)
          and plrChar
          and getRootPart(plrChar)
          and getRootPart(char)
        then
          local charRoot = getRootPart(char)
          charRoot.CFrame = getRootPart(plrChar).CFrame * CFrame.new(0, 4.6, 0.4)
          for i, wall in walls do
            if _cs.headstandParts[i] then
              _cs.headstandParts[i].CFrame = charRoot.CFrame * wall.offset
            end
          end
        else
          stopHeadstand()
        end
      end)
      return
    end)
    reg("unheadstand", "Stop headstand", "", { "uhst" }, function()
      stopHeadstand()
    end)
  end
  do
    local function clearHeadstand2Parts()
      local s = _G._nvHS2st
      pcall(function()
        if s.conn then
          s.conn:Disconnect()
        end
      end)
      pcall(function()
        if s.diedConn then
          s.diedConn:Disconnect()
        end
      end)
      pcall(function()
        if s.jumpConn then
          s.jumpConn:Disconnect()
        end
      end)
      pcall(function()
        if s.physConn then
          s.physConn:Disconnect()
        end
      end)
      s.conn = nil
      s.diedConn = nil
      s.jumpConn = nil
      s.physConn = nil
      for _, part in s.parts do
        pcall(function()
          part:Destroy()
        end)
      end
      s.parts = {}
      pcall(function()
        local r = getRootPart(_nvL.lp.Character)
        if r and r.Parent and typeof(sethiddenproperty) == "function" then
          _G._nv_setRepRoot(r, nil)
        end
      end)
    end
    local function stopHeadstand2()
      clearHeadstand2Parts()
      local prof = _G._nv_profileRuntime
      if prof and prof.remove then
        prof:remove("headstand2")
        if _G._nv_syncEffectPanels then
          task.defer(_G._nv_syncEffectPanels)
        end
      end
    end
    reg(
      "headstand2",
      [[Stand on head - weld method, jump to stop. Do not use on shitty executors.]],
      "<p>",
      function(a)
        local targets = findPlayers(a[2])
        if #targets == 0 then
          _nvL.notify("Headstand2", "Player not found")
          return false
        end
        local p = targets[1]
        if p == _nvL.lp then
          _nvL.notify("Chat", "Cannot target yourself.")
          return false
        end
        clearHeadstand2Parts()
        local char = _nvL.lp.Character
        if not char then
          return false
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then
          return false
        end
        local s = _G._nvHS2st
        s.diedConn = hum.Died:Connect(stopHeadstand2)
        s.jumpConn = userInputService.JumpRequest:Connect(stopHeadstand2)
        local thick = 1
        local halfWidth = 2
        local halfDepth = 2
        local halfHeight = 3
        local walls = {
          { offset = CFrame.new(0, 0, halfDepth + thick / 500), size = Vector3.new(4, 6, thick) },
          { offset = CFrame.new(0, 0, -(halfDepth + thick / 500)), size = Vector3.new(4, 6, thick) },
          { offset = CFrame.new(halfWidth + thick / 500, 0, 0), size = Vector3.new(thick, 6, 4) },
          { offset = CFrame.new(-(halfWidth + thick / 500), 0, 0), size = Vector3.new(thick, 6, 4) },
          { offset = CFrame.new(0, halfHeight + thick / 500, 0), size = Vector3.new(4, thick, 4) },
          { offset = CFrame.new(0, -(halfHeight + thick / 500), 0), size = Vector3.new(4, thick, 4) },
        }
        for _, wall in walls do
          local part = createInstance(
            "Part",
            { Size = wall.size, Anchored = true, CanCollide = true, Transparency = 1, Parent = workspace }
          )
          s.parts[#s.parts + 1] = part
        end
        s.physConn = runService.Heartbeat:Connect(function()
          pcall(function()
            local root = getRootPart(_nvL.lp.Character)
            local tp = p.Character and getRootPart(p.Character)
            if tp and root and root.Parent and typeof(sethiddenproperty) == "function" then
              _G._nv_setRepRoot(root, tp)
            end
          end)
        end)
        s.conn = runService.PreSimulation:Connect(function()
          pcall(function()
            local plrChar = p.Character
            local myChar = _nvL.lp.Character
            if not (players:FindFirstChild(p.Name) and plrChar and myChar) then
              stopHeadstand2()
              return
            end
            local tgtRoot = getRootPart(plrChar)
            local charRoot = getRootPart(myChar)
            if not tgtRoot or not charRoot then
              stopHeadstand2()
              return
            end
            charRoot.CFrame = tgtRoot.CFrame * CFrame.new(0, 4.6, 0.4)
            charRoot.AssemblyLinearVelocity = Vector3.zero
            charRoot.AssemblyAngularVelocity = Vector3.zero
            for i, wall in walls do
              if s.parts[i] then
                s.parts[i].CFrame = charRoot.CFrame * wall.offset
              end
            end
          end)
        end)
        _nvL.notify("Headstand2", "Standing on " .. p.Name .. ", jump to stop")
        return
      end
    )
    reg(
      "unheadstand2",
      [[Stop headstand2 - weld method. Do not use on shitty executors.]],
      "",
      function()
        stopHeadstand2()
      end
    )
  end
  reg("asseat", "Open asseat panel, make people eat your ass.", "", { "as" }, function()
    _G._nvEnsurePanel("_asseatPanel", _G._initAsseatPanel or _initAsseatPanel)
    if _G._asseatPanel then
      _G._asseatPanel.Visible = not _G._asseatPanel.Visible
    end
  end)
  reg("unasseat", "Stop asseat", "", { "uas" }, function()
    if type(_G._nvAsseatStop) == "function" then
      _G._nvAsseatStop()
    end
    _nvL.notify("Asseat", "Disabled")
  end)
  reg(
    "asseat2",
    [[Open asseat2 panel - weld method. Do not use on shitty executors.]],
    "",
    { "as2" },
    function()
      _G._nvEnsurePanel("_asseat2Panel", _G._initAsseat2Panel or _initAsseat2Panel)
      if _G._asseat2Panel then
        _G._asseat2Panel.Visible = not _G._asseat2Panel.Visible
      end
    end
  )
  reg(
    "unasseat2",
    "Stop asseat2 - weld method. Do not use on shitty executors.",
    "",
    { "uas2" },
    function()
      if type(_G._nvAsseat2Stop) == "function" then
        _G._nvAsseat2Stop()
      end
      _nvL.notify("Asseat2", "Disabled")
    end
  )
  local _fakeoutActive = false
  reg("fakeout", "Briefly void yourself then snap back", "", { "fo" }, function()
    local char = _nvL.lp.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    local root = hum and hum.RootPart
    if not (root and hum) then
      _nvL.notify("Fakeout", "No character found")
      return
    end
    if _fakeoutActive then
      _nvL.notify("Fakeout", "Already running")
      return
    end
    _fakeoutActive = true
    task.spawn(function()
      local _savedCam = workspace.Camera.CameraType
      local savedDestroyHeight = workspace.FallenPartsDestroyHeight
      workspace.Camera.CameraType = Enum.CameraType.Fixed
      workspace.FallenPartsDestroyHeight = math.huge * -1
      local savedPos = root.CFrame
      root.CFrame = savedPos + Vector3.new(0, -1e3, 0)
      task.wait(0.5)
      root.CFrame = savedPos
      workspace.Camera.CameraType = Enum.CameraType.Custom
      workspace.FallenPartsDestroyHeight = savedDestroyHeight
      _fakeoutActive = false
      _nvL.notify("Fakeout", "Done")
    end)
  end)
  reg("annoy", "Teleport around a player", "<p>", { "an" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local p = targets[1]
    if _cs.annoyActive then
      return
    end
    _cs.annoyActive = true
    task.spawn(function()
      math.randomseed(tick())
      while _cs.annoyActive do
        local tChar = p.Character
        local tRoot = tChar and getRootPart(tChar)
        local myRoot = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
        if not tRoot or not myRoot or not players:FindFirstChild(p.Name) then
          break
        end
        local offset = Vector3.new(math.random(-3, 3), math.random(0, 2), math.random(-3, 3))
        myRoot.CFrame = CFrame.new(tRoot.Position + offset)
        task.wait(0.05)
      end
      _cs.annoyActive = false
    end)
  end, true)
  reg("unannoy", "Stop annoying", "", { "uan" }, function()
    _cs.annoyActive = false
  end)
  reg("touchfling", "Open TouchFling panel (fling + no-clip toggles)", "", function()
    _G._nvEnsurePanel("_touchFlingPanel", _G._initTouchFlingPanel or _initTouchFlingPanel)
    if _G._touchFlingPanel then
      _G._touchFlingPanel.Visible = not _G._touchFlingPanel.Visible
    end
  end)
  reg("delete", "Hide a player's character", "<p>", { "del", "remove" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    for _, p in targets do
      if p.Character then
        p.Character.Parent = game:GetService("Lighting")
        _nvL.notify("Delete", p.Name .. "'s character hidden")
      end
    end
  end)
  reg("recover", "Restore a player's character", "<p>", { "rec" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    for _, p in targets do
      if p.Character and p.Character.Parent == game:GetService("Lighting") then
        p.Character.Parent = workspace
        _nvL.notify("Recover", p.Name .. " restored")
      else
        _nvL.notify("Recover", p.Name .. " is not deleted")
      end
    end
  end)
  local _loopDeleteConns = {}
  reg("loopdelete", "Keep hiding player on respawn", "<p>", { "ld" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    for _, p in targets do
      if p.Character then
        p.Character.Parent = game:GetService("Lighting")
      end
      local c = p.CharacterAdded:Connect(function(char)
        task.wait()
        char.Parent = game:GetService("Lighting")
      end)
      _loopDeleteConns[p.Name] = c
    end
    _nvL.notify("LoopDelete", "Active on " .. targets[1].Name)
  end)
  reg("unloopdelete", "Stop loop deleting player", "<p>", { "uld" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    for _, p in targets do
      if _loopDeleteConns[p.Name] then
        _loopDeleteConns[p.Name]:Disconnect()
        _loopDeleteConns[p.Name] = nil
      end
    end
    _nvL.notify("LoopDelete", "Stopped")
  end)
  local _attachWeld = nil
  reg("attach", "Weld yourself to a player", "<p>", { "att" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local root = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
    local troot = targets[1].Character and targets[1].Character:FindFirstChild("HumanoidRootPart")
    if not root or not troot then
      return
    end
    if _attachWeld then
      _attachWeld:Destroy()
    end
    local w = createInstance("WeldConstraint", { Part0 = root, Part1 = troot, Parent = root })
    _attachWeld = w
    _nvL.notify("Attach", "Attached to " .. targets[1].Name)
  end)
  reg("unattach", "Remove attach weld", "", { "uatt" }, function()
    if _attachWeld then
      _attachWeld:Destroy()
      _attachWeld = nil
    end
    _nvL.notify("Attach", "Detached")
  end)
  reg("nilchar", "Nil your character (server-side invisible)", "", { "nil" }, function()
    if _nvL.lp.Character then
      _nvL.lp.Character.Parent = nil
      _nvL.notify("NilChar", "Character nilled")
    end
  end)
  reg("unnilchar", "Restore nilled character", "", { "unil", "nonilchar" }, function()
    if _nvL.lp.Character then
      _nvL.lp.Character.Parent = workspace
      _nvL.notify("NilChar", "Restored")
    end
  end)
  do
    local LOOPFLING_ID = 0
    local Loopvoid = false
    local LOOPPROTECT = nil
    local function cleanProtect()
      if LOOPPROTECT then
        pcall(function()
          LOOPPROTECT:Destroy()
        end)
        LOOPPROTECT = nil
      end
    end
    local function getPlrHumLocal(ch)
      return ch and ch:FindFirstChildOfClass("Humanoid")
    end
    local function getRootLocal(ch)
      return ch and ch:FindFirstChild("HumanoidRootPart")
    end
    local function getHeadLocal(ch)
      return ch and ch:FindFirstChild("Head")
    end
    reg("loopfling", "Loop fling a player", "<p>", { "lfl" }, function(parts)
      local plrArg = parts[2]
      if not plrArg then
        _nvL.notify("LoopFling", "Usage: loopfling <p>")
        return
      end
      local Targets = { plrArg }
      Loopvoid = false
      task.wait()
      Loopvoid = true
      LOOPFLING_ID = LOOPFLING_ID + 1
      local id = LOOPFLING_ID
      local AllBool = false
      local function alive()
        local ch = _nvL.lp.Character
        if not ch or not ch.Parent then
          return
        end
        local hum = getPlrHumLocal(ch)
        local root = getRootLocal(ch)
        if not hum or not root or hum.Health <= 0 then
          return
        end
        return ch, hum, root
      end
      local function waitAlive()
        local ch, hum, root = alive()
        while Loopvoid and id == LOOPFLING_ID and not ch do
          task.wait(0.1)
          ch, hum, root = alive()
        end
        return ch, hum, root
      end
      local function startsWith(a, b)
        a = tostring(a or ""):lower()
        b = tostring(b or ""):lower()
        return b ~= "" and a:sub(1, #b) == b
      end
      local function GetPlayer(Name)
        Name = tostring(Name or ""):lower()
        if Name == "all" or Name == "others" then
          AllBool = true
          return
        end
        if Name == "random" then
          local list = players:GetPlayers()
          for i = #list, 1, -1 do
            if list[i] == _nvL.lp then
              table.remove(list, i)
            end
          end
          if #list > 0 then
            return list[math.random(#list)]
          end
          return
        end
        for _, x in players:GetPlayers() do
          if x ~= _nvL.lp and (startsWith(x.Name, Name) or startsWith(x.DisplayName, Name)) then
            return x
          end
        end
        return
      end
      local function SkidFling(TargetPlayer)
        if
          not Loopvoid
          or id ~= LOOPFLING_ID
          or TargetPlayer == _nvL.lp
          or TargetPlayer.Parent ~= players
        then
          return
        end
        cleanProtect()
        local Character, Humanoid, HRP = waitAlive()
        if not Character or not Humanoid or not HRP then
          cleanProtect()
          return
        end
        local TCharacter = TargetPlayer.Character
        if not TCharacter or not TCharacter.Parent then
          cleanProtect()
          return
        end
        local THumanoid = getPlrHumLocal(TCharacter)
        local TRootPart = getRootLocal(TCharacter)
        local THead = getHeadLocal(TCharacter)
        local Accessory = TCharacter:FindFirstChildOfClass("Accessory")
        local Handle = Accessory and Accessory:FindFirstChild("Handle")
        local function targetChangedOrLost(BasePart)
          local cur = TargetPlayer.Character
          return not cur or cur ~= TCharacter or not BasePart:IsDescendantOf(cur)
        end
        local BaseTarget = TRootPart or THead or Handle
        if not BaseTarget or not BaseTarget:IsA("BasePart") then
          cleanProtect()
          return
        end
        local camera = workspace.CurrentCamera
        LOOPPROTECT = createInstance(
          "Part",
          {
            Size = Vector3.new(1, 1, 1),
            Transparency = 1,
            CanCollide = false,
            Anchored = false,
            Massless = true,
            Parent = camera,
          }
        )
        local weld = createInstance(
          "WeldConstraint",
          { Part0 = HRP, Part1 = LOOPPROTECT, Parent = LOOPPROTECT }
        )
        local bodyGyro = createInstance(
          "BodyGyro",
          { MaxTorque = Vector3.new(400000, 400000, 400000), D = 1000, P = 2000, Parent = LOOPPROTECT }
        )
        local BV = createInstance(
          "BodyVelocity",
          {
            Parent = LOOPPROTECT,
            Velocity = Vector3.new(
              math.random(-400, 400),
              math.random(200, 500),
              math.random(-400, 400)
            ),
            MaxForce = Vector3.new(1 / 0, 1 / 0, 1 / 0),
          }
        )
        local oldFdh = workspace.FallenPartsDestroyHeight
        local oldCam = camera.CameraSubject
        if THead then
          camera.CameraSubject = THead
        elseif THumanoid then
          camera.CameraSubject = THumanoid
        end
        local function moveTo(cf)
          if not LOOPPROTECT or not Character.Parent or not HRP.Parent or Humanoid.Health <= 0 then
            return false
          end
          LOOPPROTECT.CFrame = cf
          pcall(function()
            Character:PivotTo(cf)
          end)
          HRP.CFrame = cf
          return true
        end
        local function FPos(BP, Pos, Ang)
          if not BP or not BP.Parent then
            return false
          end
          return moveTo(CFrame.new(BP.Position) * Pos * Ang)
        end
        local TimeToWait = 2
        local Time = tick()
        local Angle = 0
        repeat
          Character, Humanoid, HRP = alive()
          if
            not Character
            or not Humanoid
            or not HRP
            or not BaseTarget
            or not BaseTarget.Parent
          then
            break
          end
          Angle = _nvN(Angle) + 100
          if not FPos(BaseTarget, CFrame.new(0, 1.5, 0), CFrame.Angles(math.rad(Angle), 0, 0)) then
            break
          end
          task.wait()
          if not FPos(BaseTarget, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(Angle), 0, 0)) then
            break
          end
          task.wait()
        until not Loopvoid
          or id ~= LOOPFLING_ID
          or targetChangedOrLost(BaseTarget)
          or TargetPlayer.Parent ~= players
          or not alive()
          or tick() > Time + TimeToWait
        pcall(function()
          workspace.FallenPartsDestroyHeight = oldFdh
        end)
        pcall(function()
          camera.CameraSubject = alive() and select(2, alive()) or oldCam
        end)
        pcall(function()
          if BV then
            BV:Destroy()
          end
        end)
        cleanProtect()
      end
      _nvL.notify("LoopFling", "Started on " .. plrArg)
      task.spawn(function()
        while Loopvoid and id == LOOPFLING_ID do
          AllBool = false
          for _, x in Targets do
            GetPlayer(x)
          end
          if AllBool then
            for _, x in players:GetPlayers() do
              if x ~= _nvL.lp then
                pcall(SkidFling, x)
              end
            end
          else
            for _, x in Targets do
              local TPlayer = GetPlayer(x)
              if TPlayer and TPlayer ~= _nvL.lp then
                pcall(SkidFling, TPlayer)
              end
            end
          end
          task.wait(0.05)
        end
        cleanProtect()
      end)
    end)
    reg("unloopfling", "Stop loop flinging", "", { "ulfl" }, function()
      Loopvoid = false
      LOOPFLING_ID = LOOPFLING_ID + 1
      task.spawn(function()
        task.wait()
        cleanProtect()
      end)
      _nvL.notify("LoopFling", "Stopped")
    end)
  end
  reg("timestop", "Open timestop panel / freeze all players", "", { "ts" }, function()
    _G._nvEnsurePanel("_timestopPanel", _G._initTimestopPanel or _initTimestopPanel)
    if _G._timestopPanel then
      _G._timestopPanel.Visible = not _G._timestopPanel.Visible
    end
  end)
  reg("untimestop", "Unfreeze all players", "", { "uts" }, function()
    if _G._nvTimestopSetEnable then
      pcall(_G._nvTimestopSetEnable, false, true)
      return
    end
    for _, c in _G._timestopConns do
      pcall(function()
        c:Disconnect()
      end)
    end
    _G._timestopConns = {}
    for _, plr in players:GetPlayers() do
      if plr ~= _nvL.lp and plr.Character then
        for _, v in plr.Character:GetDescendants() do
          pcall(function()
            if v:IsA("BasePart") then
              v.Anchored = false
            end
          end)
        end
      end
    end
    _nvL.notify("Timestop", "Time resumed")
  end)
  do
    local suckLoop = nil
    local suckAnim = nil
    local suckDied = nil
    local doSucking = nil
    local suckWalls = {}
    local function cleanSuck()
      suckLoop = nil
      if doSucking then
        pcall(function()
          doSucking:Stop()
        end)
      end
      if suckAnim then
        pcall(function()
          suckAnim:Destroy()
        end)
      end
      if suckDied then
        pcall(function()
          suckDied:Disconnect()
        end)
      end
      for _, p in suckWalls do
        pcall(function()
          p:Destroy()
        end)
      end
      suckWalls = {}
    end
    reg("suck", "Suck a player", "<p> <n>", { "sc" }, function(parts)
      cleanSuck()
      local h = parts[2]
      local d = tonumber(parts[3])
      if not h then
        _nvL.notify("Suck", "Usage: suck <p> [speed]")
        return
      end
      local targets = findPlayers(h)
      if #targets == 0 then
        _nvL.notify("Suck", "Player not found")
        return
      end
      local plr = targets[1]
      local targetName = plr.Name
      local speed = d or 10
      local tweenDuration = 1 / speed
      local _tweenInfo =
        TweenInfo.new(tweenDuration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
      suckAnim = createInstance("Animation")
      local char = _nvL.lp.Character
      local hum = char and char:FindFirstChildOfClass("Humanoid")
      if not hum then
        _nvL.notify("Suck", "No humanoid")
        return
      end
      local isR15 = hum.RigType == Enum.HumanoidRigType.R15
      suckAnim.AnimationId = isR15 and "rbxassetid://5918726674" or "rbxassetid://189854234"
      doSucking = hum:LoadAnimation(suckAnim)
      doSucking:Play(0.1, 1, 1)
      doSucking:AdjustSpeed(speed)
      suckDied = hum.Died:Connect(function()
        cleanSuck()
        local prof = _G._nv_profileRuntime
        if prof and prof.drop then
          prof:drop("suck")
        end
      end)
      local thick = 0.2
      local halfWidth, halfDepth, halfHeight = 2, 2, 3
      local walls = {
        {
          offset = CFrame.new(0, 0, halfDepth + thick / 500),
          size = Vector3.new(4, 6, thick),
        },
        { offset = CFrame.new(0, 0, -(halfDepth + thick / 500)), size = Vector3.new(4, 6, thick) },
        { offset = CFrame.new(halfWidth + thick / 500, 0, 0), size = Vector3.new(thick, 6, 4) },
        { offset = CFrame.new(-(halfWidth + thick / 500), 0, 0), size = Vector3.new(thick, 6, 4) },
        { offset = CFrame.new(0, halfHeight + thick / 500, 0), size = Vector3.new(4, thick, 4) },
        { offset = CFrame.new(0, -(halfHeight + thick / 500), 0), size = Vector3.new(4, thick, 4) },
      }
      for _, wall in walls do
        local part = createInstance(
          "Part",
          { Size = wall.size, Anchored = true, CanCollide = true, Transparency = 1, Parent = workspace }
        )
        suckWalls[#suckWalls + 1] = part
      end
      local TweenService = game:GetService("TweenService")
      suckLoop = true
      task.spawn(function()
        while suckLoop do
          local targetPlayer = players:FindFirstChild(targetName)
          local targetChar = targetPlayer and targetPlayer.Character
          local localChar = _nvL.lp.Character
          local localRoot = localChar and localChar:FindFirstChild("HumanoidRootPart")
          local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
          if targetRoot and localRoot then
            local fwdCF = targetRoot.CFrame
              * CFrame.new(0, -2.3, -2.5)
              * CFrame.Angles(0, math.pi, 0)
            local bwdCF = targetRoot.CFrame
              * CFrame.new(0, -2.3, -1.3)
              * CFrame.Angles(0, math.pi, 0)
            local tw1 = TweenService:Create(
              localRoot,
              TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
              { CFrame = fwdCF }
            )
            tw1:Play()
            tw1.Completed:Wait()
            local tw2 = TweenService:Create(
              localRoot,
              TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
              { CFrame = bwdCF }
            )
            tw2:Play()
            tw2.Completed:Wait()
            for i, wall in walls do
              if suckWalls[i] then
                suckWalls[i].CFrame = localRoot.CFrame * wall.offset
              end
            end
          end
          task.wait(0.1)
        end
      end)
      _nvL.notify("Suck", "Started on " .. targetName)
    end)
    reg("unsuck", "Stop suck", "", { "usc" }, function()
      cleanSuck()
      _nvL.notify("Suck", "Stopped")
    end)
  end
end

]===] }
	NVSRC[#NVSRC + 1] = { "m095_aP", [===[
return function(env)
  local _cs = env._cs
  local _nvL = env._nvL
  local _nvN = env._nvN
  local _safeHttpGet = env._safeHttpGet
  local _safeLoadstring = env._safeLoadstring
  local reg = env.reg
  local runService = env.runService
  reg("radar", "Open radar panel", "", { "minimap" }, function()
    _G._nvEnsurePanel("_radarPanel", _G._initRadarPanel or _initRadarPanel)
    if _G._radarPanel then
      _G._radarPanel.Visible = not _G._radarPanel.Visible
    end
  end)
  reg("unradar", "Disable radar", "", { "nominimap" }, function()
    if _G._nvRadarSetEnable then
      pcall(_G._nvRadarSetEnable, false, true)
    end
  end)
  reg("cobalt", "Improved RemoteSpy", "", function()
    task.spawn(function()
      pcall(function()
        _safeLoadstring(
          _safeHttpGet(
            game,
            [[https://gitlab.com/upio/cobalt/-/releases/permalink/latest/downloads/Cobalt.luau]]
          )
        )()
      end)
    end)
  end)
  do
    local _ndgm_active = false
    local _ndgm_rootCon = nil
    local _ndgm_healthCon = nil
    local _ndgm_charCon = nil
    local _ndgm_novel = Vector3.zero
    local heartbeat = runService.Heartbeat
    local rstepped = runService.RenderStepped
    local function ndgmApply(chr)
      if _ndgm_rootCon then
        _ndgm_rootCon:Disconnect()
        _ndgm_rootCon = nil
      end
      if _ndgm_healthCon then
        _ndgm_healthCon:Disconnect()
        _ndgm_healthCon = nil
      end
      local root = chr:WaitForChild("HumanoidRootPart", 5)
      local humanoid = chr:WaitForChild("Humanoid", 5)
      if not (root and humanoid) then
        return
      end
      _ndgm_rootCon = heartbeat:Connect(function()
        if not root.Parent then
          if _ndgm_rootCon then
            _ndgm_rootCon:Disconnect()
            _ndgm_rootCon = nil
          end
          return
        end
        local oldVel = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = _ndgm_novel
        rstepped:Wait()
        root.AssemblyLinearVelocity = oldVel
      end)
      _ndgm_healthCon = humanoid.HealthChanged:Connect(function(health)
        if health < humanoid.MaxHealth then
          humanoid.Health = humanoid.MaxHealth
        end
      end)
    end
    local function ndgmEnable()
      _ndgm_active = true
      local chr = _nvL.lp.Character
      if chr then
        ndgmApply(chr)
      end
      _ndgm_charCon = _nvL.lp.CharacterAdded:Connect(function(newChr)
        if _ndgm_active then
          ndgmApply(newChr)
        end
      end)
      _nvL.notify("God Mode", "Natural Disaster god mode ON")
    end
    local function ndgmDisable()
      _ndgm_active = false
      if _ndgm_rootCon then
        _ndgm_rootCon:Disconnect()
        _ndgm_rootCon = nil
      end
      if _ndgm_healthCon then
        _ndgm_healthCon:Disconnect()
        _ndgm_healthCon = nil
      end
      if _ndgm_charCon then
        _ndgm_charCon:Disconnect()
        _ndgm_charCon = nil
      end
      _nvL.notify("God Mode", "Natural Disaster god mode OFF")
    end
    reg("naturaldisastergodmode", "Toggle god mode for Natural Disaster Survival", "", function()
      if _ndgm_active then
        ndgmDisable()
      else
        ndgmEnable()
      end
    end)
  end
  reg("vcbypasser", "Open VC bypasser panel", "", { "vcb" }, function()
    if _G._nvToggleVcbPanel then
      _G._nvToggleVcbPanel()
    else
      local pnl = _G._vcbPanel or (_cs and _cs.vcbPanel)
      if pnl then
        pnl.Visible = not pnl.Visible
        if pnl.Visible then
          if _G._nvPlaceVcbTop then
            task.defer(_G._nvPlaceVcbTop)
          end
          if _nvL.xnotify then
            _nvL.xnotify(
              "VC Bypasser",
              [[Unmute your mic, talk into it for 5 seconds, then click execute bypass]]
            )
          end
        end
      end
    end
  end)
  reg("vcb2", "Run VC bypasser v2", "", function()
    if _G._nvRunVcb2 then
      _G._nvRunVcb2()
    else
      _nvL.notify("VC Bypasser", "VC bypasser isn't loaded yet", 3)
    end
  end)
  reg("fireproximityprompts", "Fire all proximity prompts", "", function()
    local fired, failed = 0, 0
    for _, v in workspace:GetDescendants() do
      if v:IsA("ProximityPrompt") and v.Enabled then
        local ok = pcall(fireproximityprompt, v)
        if ok then
          fired = fired + 1
        else
          failed = failed + 1
        end
      end
    end
    _nvL.notify("FireProx", ("Fired %d, Failed %d"):format(fired, failed))
  end)
  reg("fireproximitypromptsfind", "Fire proximity prompts matching name", "<s>", function(a)
    local term = table.concat(a, " ", 2):lower()
    if term == "" then
      _nvL.notify("FireProx", "Provide a name")
      return
    end
    local fired, failed = 0, 0
    for _, v in workspace:GetDescendants() do
      if v:IsA("ProximityPrompt") and v.Enabled and v.Name:lower():find(term) then
        local ok = pcall(fireproximityprompt, v)
        if ok then
          fired = fired + 1
        else
          failed = failed + 1
        end
      end
    end
    _nvL.notify("FireProx", ("Fired %d, Failed %d"):format(fired, failed))
  end)
  reg(
    "noproximitypromptlimits",
    "Set all ProximityPrompt MaxActivationDistance to huge",
    "",
    function()
      local count = 0
      for _, v in workspace:GetDescendants() do
        if v:IsA("ProximityPrompt") then
          v.MaxActivationDistance = math.huge
          count = count + 1
        end
      end
      _nvL.notify("ProxLimits", count .. " prompts updated")
    end
  )
  local _instantPPConn = nil
  reg("instantproximityprompts", "Fire proximity prompts the moment you hold them", "", function()
    if _instantPPConn then
      _nvL.notify("InstantPP", "Already active")
      return
    end
    local pps = game:GetService("ProximityPromptService")
    _instantPPConn = pps.PromptButtonHoldBegan:Connect(function(pp)
      pcall(fireproximityprompt, pp)
    end)
    _nvL.notify("InstantPP", "Enabled")
  end)
  reg("uninstantproximityprompts", "Disable instant proximity prompts", "", function()
    if _instantPPConn then
      _instantPPConn:Disconnect()
      _instantPPConn = nil
    end
    _nvL.notify("InstantPP", "Disabled")
  end)
  reg("disableproximityprompts", "Disable all ProximityPrompts", "", function()
    local count = 0
    for _, v in workspace:GetDescendants() do
      if v:IsA("ProximityPrompt") then
        v.Enabled = false
        count = count + 1
      end
    end
    _nvL.notify("ProxPrompts", "Disabled " .. count)
  end)
  reg("enableproximityprompts", "Enable all ProximityPrompts", "", function()
    local count = 0
    for _, v in workspace:GetDescendants() do
      if v:IsA("ProximityPrompt") then
        v.Enabled = true
        count = count + 1
      end
    end
    _nvL.notify("ProxPrompts", "Enabled " .. count)
  end)
  reg("fireclickdetectors", "Fire all ClickDetectors in workspace", "", function()
    local fired, failed = 0, 0
    for _, v in workspace:GetDescendants() do
      if v:IsA("ClickDetector") then
        local ok = pcall(fireclickdetector, v)
        if ok then
          fired = fired + 1
        else
          failed = failed + 1
        end
      end
    end
    _nvL.notify("FireCD", ("Fired %d, Failed %d"):format(fired, failed))
  end)
  reg("reach", "Extend equipped tool size for reach", "<n>", { "rc" }, function(a)
    local size = tonumber(a[2]) or 15
    local char = _nvL.lp.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool then
      _nvL.notify("Reach", "No tool equipped")
      return
    end
    local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
    if not handle then
      _nvL.notify("Reach", "No handle found")
      return
    end
    if handle:GetAttribute("_origSize") == nil then
      handle:SetAttribute("_origSize", handle.Size)
    end
    handle.Size = Vector3.new(handle.Size.X, handle.Size.Y, size)
    handle.Massless = true
    _nvL.notify("Reach", "Set to " .. size)
  end)
  reg("unreach", "Restore tool to original size", "", { "urc" }, function()
    local char = _nvL.lp.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool then
      _nvL.notify("Reach", "No tool equipped")
      return
    end
    local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
    if handle then
      local orig = handle:GetAttribute("_origSize")
      if orig then
        handle.Size = orig
      end
      handle.Massless = false
    end
    _nvL.notify("Reach", "Restored")
  end)
  local _antikickConn = nil
  reg("antikick", "Client-side anti-kick hook", "", { "ak" }, function()
    if _antikickConn then
      _nvL.notify("AntiKick", "Already active")
      return
    end
    _antikickConn = game.Players.LocalPlayer.Kicked:Connect(function()
      _nvL.notify("AntiKick", "Kick blocked")
    end)
    _nvL.notify("AntiKick", "Enabled")
  end)
  reg("unantikick", "Disable anti-kick", "", { "uak" }, function()
    if _antikickConn then
      _antikickConn:Disconnect()
      _antikickConn = nil
    end
    _nvL.notify("AntiKick", "Disabled")
  end)
  local _antiTpMeta = nil
  reg("antiteleport", "Block TeleportService from moving you", "", { "at" }, function()
    if not (hookmetamethod and getnamecallmethod and newcclosure) then
      _nvL.notify("AntiTP", "Your executor does not support this")
      return
    end
    local G = _G
    if not G._nvAtHooked then
      local ts = game:GetService("TeleportService")
      local blocked = { Teleport = true, TeleportAsync = true, TeleportToPlaceInstance = true, TeleportToSpawnByName = true, TeleportToPrivateServer = true }
      local old
      old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        if G._nvAt and self == ts and blocked[getnamecallmethod()] then return nil end
        return old(self, ...)
      end))
      G._nvAtHooked = true
    end
    G._nvAt = true
    _nvL.notify("AntiTP", "Enabled")
  end)
  reg("unantiteleport", "Re-enable teleportation", "", { "uat" }, function()
    _G._nvAt = false
    _nvL.notify("AntiTP", "Disabled")
  end)
  reg("raknet", "Open RakNet desync panel", "", { "rkd" }, function()
    _G._nvEnsurePanel("_raknetPanel", _G._initRaknetPanel or _initRaknetPanel)
    if _G._raknetPanel then
      _G._raknetPanel.Visible = not _G._raknetPanel.Visible
    end
  end)
  do
    local xrayState = { enabled = false, scanToken = 0, conn = nil }
    local function isHumPart(inst)
      if not inst or not inst.Parent then
        return false
      end
      local cur = inst.Parent
      for _ = 1, 5 do
        if not cur or cur == workspace then
          break
        end
        if cur:FindFirstChildOfClass("Humanoid") then
          return true
        end
        cur = cur.Parent
      end
      return false
    end
    local function applyXrayToPart(prt, transVal)
      if not (prt and prt:IsA("BasePart")) then
        return
      end
      if isHumPart(prt) then
        return
      end
      pcall(function()
        prt.LocalTransparencyModifier = transVal
      end)
    end
    local function scanWorkspaceXray(transVal, token)
      local q = { workspace }
      local qi, qn = 1, 1
      local n = 0
      while qi <= qn do
        if token ~= nil and xrayState.scanToken ~= token then
          return
        end
        local inst = q[qi]
        qi = _nvN(qi) + 1
        if inst:IsA("BasePart") then
          applyXrayToPart(inst, transVal)
        end
        local ch = inst:GetChildren()
        for i = 1, #ch do
          qn = _nvN(qn) + 1
          q[qn] = ch[i]
        end
        n = _nvN(n) + 1
        if n >= 256 then
          n = 0
          task.wait()
          if token ~= nil and xrayState.scanToken ~= token then
            return
          end
        end
      end
    end
    local function togXray(en)
      if type(en) ~= "boolean" then
        return
      end
      if
        en == xrayState.enabled and (
          not en or (xrayState.conn and xrayState.conn.Connected ~= false)
        )
      then
        return
      end
      xrayState.enabled = en
      xrayState.scanToken = _nvN(xrayState.scanToken) + 1
      if xrayState.conn then
        pcall(function()
          xrayState.conn:Disconnect()
        end)
        xrayState.conn = nil
      end
      if en then
        xrayState.conn = workspace.DescendantAdded:Connect(function(desc)
          if xrayState.enabled and desc:IsA("BasePart") then
            applyXrayToPart(desc, 0.5)
          end
        end)
      end
      local token = xrayState.scanToken
      local transVal = en and 0.5 or 0
      task.spawn(scanWorkspaceXray, transVal, token)
    end
    reg("xray", "Enable X-ray (see through walls)", "", { "xr" }, function()
      togXray(true)
      _nvL.notify("X-Ray", "Enabled")
    end)
    reg("unxray", "Disable X-ray", "", { "uxr" }, function()
      togXray(false)
      _nvL.notify("X-Ray", "Disabled")
    end)
  end
end

]===] }
	NVSRC[#NVSRC + 1] = { "m096_aQ", [===[
return function(env)
  local C = env.C
  local _cs = env._cs
  local _nvL = env._nvL
  local _nv_profileStore = env._nv_profileStore
  local createInstance = env.createInstance
  local findPlayers = env.findPlayers
  local font = env.font
  local getRootPart = env.getRootPart
  local makeFloatingPanel = env.makeFloatingPanel
  local makePanelTitleBar = env.makePanelTitleBar
  local players = env.players
  local reg = env.reg
  local runService = env.runService
  local saveAutoExec = env.saveAutoExec
  local saveSettings = env.saveSettings
  local tween = env.tween
  local tweenService = env.tweenService
  reg("disablebinds", "Disable keybind execution", "<permanent|session-wise>", function(a)
    local mode = tostring(a[2] or ""):lower()
    if mode ~= "permanent" and mode ~= "session-wise" then
      _nvL.notify("Binds", "Usage: disablebinds <permanent|session-wise>")
      return
    end
    _G._nv_bindsEnabled = false
    if mode == "permanent" then
      saveSettings()
      _nvL.notify("Binds", "Disabled permanently")
    else
      _nvL.notify("Binds", "Disabled for this session")
    end
  end)
  reg("enablebinds", "Enable keybind execution", "", function()
    _G._nv_bindsEnabled = true
    saveSettings()
    _nvL.notify("Binds", "Enabled")
  end)
  reg("flyspeed", "Set fly speed (default 1)", "<s>", { "fs", "flysp" }, function(a)
    local v = tonumber(a[2])
    if v then
      _nvL.setFlySpeed(v)
      _nvL.notify("FlySpeed", "Set to " .. v)
    end
  end)
  reg(
    "wheelctrl",
    "Drive the seat you are sitting on",
    "<speed>",
    { "ride", "seatdrive" },
    function(a)
      local ride = _G._nvRide or {}
      _G._nvRide = ride
      local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
      local seat = hum and hum.SeatPart
      if ride.stop and seat and ride.seat == seat then
        ride.speed = tonumber(a[2]) or ride.speed
        _nvL.notify("Ride", "Speed " .. tostring(ride.speed), 3)
        return
      end
      if ride.stop then
        ride.stop(true)
      end
      if not seat then
        _nvL.notify("Ride", "Sit on something first", 4)
        return
      end
      local root = seat.AssemblyRootPart
      if not root or root.Anchored then
        _nvL.notify("Ride", "That seat is fixed in place", 4)
        return
      end
      ride.seat = seat
      ride.speed = tonumber(a[2]) or 40
      local function inside(part)
        return part:IsA("BasePart") and part.AssemblyRootPart == root
      end
      local scope = seat:FindFirstAncestorOfClass("Model") or seat.Parent
      while scope.Parent and scope.Parent ~= workspace and #scope.Parent:GetDescendants() < 3000 do
        scope = scope.Parent
      end
      local freed = {}
      for _, c in scope:GetDescendants() do
        if c:IsA("Constraint") and c.Enabled then
          local p0 = c.Attachment0 and c.Attachment0.Parent
          local p1 = c.Attachment1 and c.Attachment1.Parent
          if p0 and p1 and inside(p0) ~= inside(p1) then
            freed[c] = true
            c.Enabled = false
          end
        end
      end
      local vel = createInstance(
        "BodyVelocity",
        { MaxForce = Vector3.new(1, 1, 1) * 1e9, P = 1e5, Velocity = Vector3.zero, Parent = root }
      )
      local gyro = createInstance(
        "BodyGyro",
        { MaxTorque = Vector3.new(1, 1, 1) * 1e9, P = 3e4, CFrame = root.CFrame, Parent = root }
      )
      local input = game:GetService("UserInputService")
      local K = Enum.KeyCode
      function ride.stop(silent)
        ride.stop = nil
        ride.seat = nil
        if ride.conn then
          ride.conn:Disconnect()
          ride.conn = nil
        end
        pcall(function()
          vel:Destroy()
        end)
        pcall(function()
          gyro:Destroy()
        end)
        for c in freed do
          if c.Parent then
            c.Enabled = true
          end
        end
        if not silent then
          _nvL.notify("Ride", "Stopped", 3)
        end
      end
      ride.conn = runService.Heartbeat:Connect(function()
        if hum.SeatPart ~= seat or not root.Parent then
          ride.stop()
          return
        end
        local cf = workspace.CurrentCamera.CFrame
        local fwd = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
        local side = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
        if fwd.Magnitude > 0 then
          fwd = fwd.Unit
        end
        if side.Magnitude > 0 then
          side = side.Unit
        end
        local move = Vector3.zero
        if not input:GetFocusedTextBox() then
          if input:IsKeyDown(K.W) then
            move = move + fwd
          end
          if input:IsKeyDown(K.S) then
            move = move - fwd
          end
          if input:IsKeyDown(K.D) then
            move = move + side
          end
          if input:IsKeyDown(K.A) then
            move = move - side
          end
          if input:IsKeyDown(K.E) then
            move = move + Vector3.yAxis
          end
          if input:IsKeyDown(K.Q) then
            move = move - Vector3.yAxis
          end
        end
        if move.Magnitude == 0 and hum.MoveDirection.Magnitude > 0 then
          move = hum.MoveDirection
        end
        vel.Velocity = move.Magnitude > 0 and move.Unit * ride.speed or Vector3.zero
      end)
      _nvL.notify("Ride", "WASD to move, E up, Q down. ;unwheelctrl to stop", 5)
    end
  )
  reg("unwheelctrl", "Stop driving the seat", "", { "unride" }, function()
    if _G._nvRide and _G._nvRide.stop then
      _G._nvRide.stop()
    else
      _nvL.notify("Ride", "You are not driving anything", 3)
    end
  end)
  reg("togglenoclip", "Toggle noclip on/off", "", { "tnc" }, function()
    local prof = _G._nv_profileRuntime
    if _G._nvMove.noclipHold.user then
      _G._nvMove.setNoclip("user", false)
      if prof and prof.drop then
        prof:drop("noclip")
      end
      _nvL.notify("Noclip", "Noclip OFF")
    else
      _G._nvMove.setNoclip("user", true)
      if prof and prof.drop then
        prof:set("noclip", prof.activeArgs.noclip or "")
      end
      _nvL.notify("Noclip", "Noclip ON")
    end
  end)
  do
    local function nvChatEditRef(obj)
      if obj == nil then
        return nil
      end
      local cr = cloneref
      pcall(function()
        local g = getgenv and getgenv()
        if type(g) == "table" and typeof(g.cloneref) == "function" then
          cr = g.cloneref
        end
      end)
      if typeof(cr) == "function" then
        local ok, v = pcall(cr, obj)
        if ok and v ~= nil then
          return v
        end
      end
      return obj
    end
    local function nvChatEditNotify(msg)
      pcall(function()
        _nvL.notify("ChatEdit", msg)
      end)
    end
    local function nvChatEditChannel()
      local tcs = nil
      pcall(function()
        tcs = nvChatEditRef(game:GetService("TextChatService"))
      end)
      if not tcs then
        return nil, nil
      end
      local folder = nil
      pcall(function()
        folder = tcs:FindFirstChild("TextChannels")
        if not folder then
          folder = tcs:WaitForChild("TextChannels", 2)
        end
      end)
      if not folder then
        return nil, tcs
      end
      local ch = nil
      pcall(function()
        ch = folder:FindFirstChild("RBXGeneral")
        if not ch then
          for _, c in folder:GetChildren() do
            local isCh = false
            pcall(function()
              isCh = c:IsA("TextChannel")
            end)
            if isCh then
              ch = c
              break
            end
          end
        end
      end)
      if ch then
        ch = nvChatEditRef(ch)
      end
      return ch, tcs
    end
    local function nvChatEditSource(channel)
      if not channel then
        return nil
      end
      local src = nil
      pcall(function()
        src = channel:FindFirstChild(_nvL.lp.Name)
      end)
      if src then
        return nvChatEditRef(src)
      end
      pcall(function()
        src = channel:WaitForChild(_nvL.lp.Name, 2)
      end)
      if src then
        return nvChatEditRef(src)
      end
      pcall(function()
        for _, c in channel:GetChildren() do
          local isSrc = false
          pcall(function()
            isSrc = c:IsA("TextSource")
          end)
          if isSrc then
            local uid = nil
            pcall(function()
              uid = c.UserId
            end)
            if uid == _nvL.lp.UserId then
              src = c
              return
            end
          end
        end
      end)
      if src then
        return nvChatEditRef(src)
      end
      return nil
    end
    local function nvChatEditGet(tcs, name)
      if not tcs or type(name) ~= "string" then
        return nil
      end
      local sig = nil
      pcall(function()
        sig = tcs[name]
      end)
      if sig == nil then
        local gh = gethiddenproperty
        pcall(function()
          local g = getgenv and getgenv()
          if type(g) == "table" and typeof(g.gethiddenproperty) == "function" then
            gh = g.gethiddenproperty
          end
        end)
        if typeof(gh) == "function" then
          pcall(function()
            sig = gh(tcs, name)
          end)
        end
      end
      if sig == nil then
        local gh2 = gethiddenprop
        pcall(function()
          local g = getgenv and getgenv()
          if type(g) == "table" and typeof(g.gethiddenprop) == "function" then
            gh2 = g.gethiddenprop
          end
        end)
        if typeof(gh2) == "function" then
          pcall(function()
            sig = gh2(tcs, name)
          end)
        end
      end
      return sig
    end
    local function nvChatEditFire(tcs, text, messageId, source, channel)
      local rs = replicatesignal
      pcall(function()
        local g = getgenv and getgenv()
        if type(g) == "table" and typeof(g.replicatesignal) == "function" then
          rs = g.replicatesignal
        end
      end)
      if typeof(rs) ~= "function" then
        return false
      end
      local fired = false
      local tagB = "b"
      local tries = {
        {
          "ClientToServerMessageReplicateSignalV2",
          function(sig)
            rs(sig, text, tagB, messageId, source, channel)
          end,
        },
        {
          "ClientToServerMessageReplicateSignalV3",
          function(sig)
            rs(sig, text, tagB, messageId, source, channel, false, false)
          end,
        },
        {
          "ClientToServerMessageReplicateSignalV3",
          function(sig)
            rs(sig, text, tagB, messageId, source, channel, true, false)
          end,
        },
        {
          "ClientToServerMessageReplicateSignalV4",
          function(sig)
            rs(sig, text, tagB, messageId, source, channel, false, false, "", "")
          end,
        },
        {
          "ClientToServerMessageReplicateSignalV4",
          function(sig)
            rs(sig, text, tagB, messageId, source, channel, true, false, "", "")
          end,
        },
        {
          "ClientToServerMessageReplicateSignal",
          function(sig)
            rs(sig, text, "", tagB, messageId, source, channel)
          end,
        },
      }
      for _, item in tries do
        local sig = nil
        pcall(function()
          sig = nvChatEditGet(tcs, item[1])
        end)
        if sig ~= nil then
          local ok = pcall(item[2], sig)
          if ok then
            fired = true
          end
        end
      end
      return fired
    end
    _G._nvChatEditHook = nil
    local function nvChatEditHook(cover)
      local ok, result = pcall(function()
        local rs = replicatesignal
        pcall(function()
          local g = getgenv and getgenv()
          if type(g) == "table" and typeof(g.replicatesignal) == "function" then
            rs = g.replicatesignal
          end
        end)
        if typeof(rs) ~= "function" then
          nvChatEditNotify("function not supported")
          return nil
        end
        cover = tostring(cover or "")
        if cover == "" then
          cover = "."
        end
        local channel, tcs = nvChatEditChannel()
        if not channel then
          nvChatEditNotify("RBXGeneral not found")
          return nil
        end
        local source = nvChatEditSource(channel)
        if not source then
          nvChatEditNotify("No TextSource")
          return nil
        end
        local captured = nil
        local conn = nil
        pcall(function()
          conn = tcs.MessageReceived:Connect(function(m)
            pcall(function()
              local src = m.TextSource
              local uid = src and src.UserId
              if uid == _nvL.lp.UserId then
                captured = m
              end
            end)
          end)
        end)
        local okMsg, msg = pcall(function()
          return channel:SendAsync(cover)
        end)
        if not okMsg or not msg then
          if conn then
            pcall(function()
              conn:Disconnect()
            end)
          end
          nvChatEditNotify("Failed to send cover message")
          return nil
        end
        local sendingStatus = nil
        pcall(function()
          sendingStatus = Enum.TextChatMessageStatus.Sending
        end)
        local t0 = os.clock()
        while os.clock() - t0 < 4 do
          local capId, msgId, msgStatus
          pcall(function()
            if captured then
              capId = captured.MessageId
            end
          end)
          pcall(function()
            msgId = msg.MessageId
            msgStatus = msg.Status
          end)
          if type(capId) == "string" and capId ~= "" then
            break
          end
          if type(msgId) == "string" and msgId ~= "" and msgStatus ~= sendingStatus then
            if not captured then
              captured = msg
            end
          end
          task.wait()
        end
        if conn then
          pcall(function()
            conn:Disconnect()
          end)
        end
        local id = nil
        pcall(function()
          id = (captured and captured.MessageId) or msg.MessageId
        end)
        if type(id) ~= "string" or id == "" then
          nvChatEditNotify("No MessageId from cover")
          return nil
        end
        pcall(function()
          if captured and captured.TextSource then
            source = nvChatEditRef(captured.TextSource)
          end
        end)
        local hook = { id = id, source = source, channel = channel, tcs = tcs, cover = cover }
        _G._nvChatEditHook = hook
        task.wait(0.6)
        return hook
      end)
      if not ok then
        nvChatEditNotify("Hook failed")
        return nil
      end
      return result
    end
    local function nvChatEditApply(payload)
      local ok, result = pcall(function()
        payload = tostring(payload or "")
        if payload == "" then
          nvChatEditNotify("Enter text to inject")
          return false
        end
        local hook = _G._nvChatEditHook
        if not hook or not hook.id then
          nvChatEditNotify("Hook a cover first")
          return false
        end
        local okFire = nvChatEditFire(hook.tcs, payload, hook.id, hook.source, hook.channel)
        if not okFire then
          nvChatEditNotify("function failed")
          return false
        end
        nvChatEditNotify("Applied")
        return true
      end)
      if not ok then
        nvChatEditNotify("Apply failed")
        return false
      end
      return result and true or false
    end
    local function nvChatEditSend(cover, payload)
      local ok, result = pcall(function()
        cover = tostring(cover or "")
        payload = tostring(payload or "")
        local hook = _G._nvChatEditHook
        if not hook or hook.cover ~= cover then
          hook = nvChatEditHook(cover)
          if not hook then
            return false
          end
        end
        return nvChatEditApply(payload)
      end)
      if not ok then
        return false
      end
      return result and true or false
    end
    _initChatEditPanel = function()
      if _G._chatEditPanel then
        return
      end
      local ok = pcall(function()
        local pnl = makeFloatingPanel(260, 190, 0.5, 0.45)
        pnl.Name = "ChatEditPanel"
        pnl.BackgroundTransparency = 0
        _G._chatEditPanel = pnl
        pcall(function()
          local glow = pnl:FindFirstChild("BlueCornerGlow")
          if glow and glow:IsA("GuiObject") then
            glow.ZIndex = 151
            glow.BackgroundTransparency = 0.62
            local g = glow:FindFirstChildOfClass("UIGradient")
            if g then
              g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.18),
                NumberSequenceKeypoint.new(0.22, 0.55),
                NumberSequenceKeypoint.new(0.52, 0.88),
                NumberSequenceKeypoint.new(0.78, 1),
                NumberSequenceKeypoint.new(1, 1),
              })
            end
          end
        end)
        local bar = makePanelTitleBar(pnl, "CHATEDIT", function()
          pcall(function()
            pnl.Visible = false
          end)
        end)
        pcall(function()
          if _cs and _cs.makePanelDraggable then
            _cs.makePanelDraggable(pnl, bar)
          end
        end)
        local pk = _G._nv_popC
        local ceBody, BW = pk.body(pnl)
        local coverBox = pk.field(
          ceBody,
          UDim2.fromOffset(0, 0),
          UDim2.new(1, 0, 0, 36),
          "Cover message",
          ".",
          "eyeoff"
        )
        coverBox.ClearTextOnFocus = false
        local textBox = pk.field(
          ceBody,
          UDim2.fromOffset(0, 46),
          UDim2.new(1, 0, 0, 36),
          "Edited text",
          "",
          "brush"
        )
        textBox.ClearTextOnFocus = false
        local half = math.floor((BW - 10) / 2)
        local hookBtn, hookLbl = pk.button(ceBody, 0, 96, half, 36, "Hook", "link")
        local applyBtn, applyLbl = pk.pill(ceBody, half + 10, 96, BW - half - 10, 36, "Apply")
        local hooked = false
        hookBtn.MouseButton1Click:Connect(function()
          task.spawn(function()
            pcall(function()
              hookLbl.Text = hooked and "Rehooking" or "Hooking"
            end)
            local cover = "."
            pcall(function()
              cover = coverBox.Text
            end)
            local hook = nil
            pcall(function()
              hook = nvChatEditHook(cover)
            end)
            hooked = hook ~= nil
            pcall(function()
              hookLbl.Text = hooked and "Rehook" or "Hook"
            end)
          end)
        end)
        applyBtn.MouseButton1Click:Connect(function()
          task.spawn(function()
            pcall(function()
              applyLbl.Text = "Applying"
            end)
            local payload = ""
            pcall(function()
              payload = textBox.Text
            end)
            pcall(function()
              nvChatEditApply(payload)
            end)
            pcall(function()
              applyLbl.Text = "Apply"
            end)
          end)
        end)
        pcall(function()
          _nvL.applyThemeTo(pnl)
        end)
      end)
      if not ok then
        pcall(function()
          if _G._chatEditPanel then
            _G._chatEditPanel:Destroy()
          end
        end)
        _G._chatEditPanel = nil
      end
    end
    _G._initChatEditPanel = _initChatEditPanel
    reg(
      "chatedit",
      "Open FE chat editor",
      "<cover> <text>",
      { "chateditor", "fechat", "fcedit" },
      function(a)
        pcall(function()
          if _G._nvEnsurePanel then
            _G._nvEnsurePanel("_chatEditPanel", _G._initChatEditPanel or _initChatEditPanel)
          end
          local rest = table.concat(a or {}, " ", 2)
          rest = rest:match("^%s*(.-)%s*$") or ""
          if rest == "" then
            pcall(function()
              local pnl = _G._chatEditPanel
              if not pnl then
                return
              end
              local opening = not pnl.Visible
              pnl.Visible = opening
              if opening then
                nvChatEditNotify("You must have a good executor to use this.")
              end
            end)
            return
          end
          local cover, payload = rest:match("^(.-)%s*|%s*(.+)$")
          if not payload then
            cover = "yo"
            payload = rest
          end
          task.spawn(function()
            pcall(nvChatEditSend, cover, payload)
          end)
        end)
      end
    )
  end
  reg("uninvisible", "Disable invisibility", "", { "uinv", "uninv" }, function()
    if _G._nvInvisSetEnable then
      pcall(_G._nvInvisSetEnable, false, true)
    end
  end)
  reg("unfakelag", "Disable fakelag", "", { "ulag", "nolag" }, function()
    if _G._nvFakelagSetEnable then
      pcall(_G._nvFakelagSetEnable, false, true)
    end
  end)
  reg("player", "Open the music player panel", "", { "miniplayer", "mp" }, function()
    if _G._nv_openPlayer then
      _G._nv_openPlayer()
    end
  end)
  reg("freecam", "Enter free camera", "", { "fc" }, function()
    _nvL.StartFreecam()
  end)
  reg("unfreecam", "Exit free camera", "", { "ufc", "nofc" }, function()
    _nvL.StopFreecam()
  end)
  reg("goto", "Teleport to player", "<p>", { "tp", "to" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local p = targets[1]
    local myRoot = getRootPart(_nvL.lp.Character)
    local tRoot = getRootPart(p.Character)
    if myRoot and tRoot then
      pcall(function()
        local h = _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
        if h and h.SeatPart then
          h.Sit = false
          task.wait(0.1)
        end
      end)
      myRoot.CFrame = tRoot.CFrame + Vector3.new(3, 1, 0)
    end
  end)
  reg("friend", "Send friend request", "<p>", { "fr2" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      _nvL.notify("Friend", "Player not found")
      return
    end
    local names = {}
    for _, p in targets do
      if p ~= _nvL.lp then
        local ok = pcall(function()
          _nvL.lp:RequestFriendship(p)
        end)
        if ok then
          names[#names + 1] = p.Name
        end
      end
    end
    if #names == 0 then
      _nvL.notify("Friend", "Player not found")
      return
    end
    _nvL.notify(
      "Friend",
      #names == 1 and ("Sent request to " .. names[1]) or (
          "Sent requests to "
          .. #names
          .. " players"
        )
    )
  end)
  reg("unfriend", "Revoke friendship", "<p>", { "ufr2" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      _nvL.notify("Friend", "Player not found")
      return
    end
    local names = {}
    for _, p in targets do
      if p ~= _nvL.lp then
        local ok = pcall(function()
          _nvL.lp:RevokeFriendship(p)
        end)
        if ok then
          names[#names + 1] = p.Name
        end
      end
    end
    if #names == 0 then
      _nvL.notify("Friend", "Player not found")
      return
    end
    _nvL.notify(
      "Friend",
      #names == 1 and ("Unfriended " .. names[1]) or ("Unfriended " .. #names .. " players")
    )
  end)
  reg("inspect", "Inspect player avatar", "<p>", function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local target = targets[1]
    pcall(function()
      local guiService = game:GetService("GuiService")
      guiService:CloseInspectMenu()
      local worn = target == _nvL.lp and tonumber(_G._nv_charUserId)
      if worn then
        guiService:InspectPlayerFromUserId(worn)
      else
        guiService:InspectPlayerFromUserId(target.UserId)
      end
    end)
  end)
  reg("freecamspeed", "Set freecam nav speed", "<n>", { "fcs" }, function(a)
    local v = tonumber(a[2])
    if not v then
      return
    end
    pcall(function()
      if _G._nvFreecamInput then
        _G._nvFreecamInput.SetSpeed(v)
      end
    end)
  end)
  reg("fcspeed", "Set freecam nav speed", "<n>", function(a)
    local v = tonumber(a[2])
    if not v then
      return
    end
    pcall(function()
      if _G._nvFreecamInput then
        _G._nvFreecamInput.SetSpeed(v)
      end
    end)
  end)
  do
    local bpState = {
      enabled = false,
      folder = nil,
      grid = {},
      loopGen = 0,
      kind = "default",
      material = Enum.Material.SmoothPlastic,
      textureId = "",
      studs = 8,
    }
    local function ibpClearFace(part)
      if not part then
        return
      end
      for _, ch in part:GetChildren() do
        if ch:IsA("Texture") or ch:IsA("Decal") then
          pcall(function()
            ch:Destroy()
          end)
        end
      end
      pcall(function()
        if part.TextureID ~= nil then
          part.TextureID = ""
        end
      end)
    end
    local function ibpApplyToPart(part)
      if not part then
        return
      end
      ibpClearFace(part)
      if bpState.kind == "material" and bpState.material then
        pcall(function()
          part.Material = bpState.material
        end)
        pcall(function()
          part.Color = Color3.fromRGB(255, 255, 255)
        end)
        pcall(function()
          part.Transparency = 0
        end)
      elseif
        bpState.kind == "texture"
        and type(bpState.textureId) == "string"
        and bpState.textureId ~= ""
      then
        pcall(function()
          part.Material = Enum.Material.SmoothPlastic
        end)
        pcall(function()
          part.Color = Color3.fromRGB(255, 255, 255)
        end)
        pcall(function()
          part.Transparency = 0
        end)
        local studs = tonumber(bpState.studs) or 8
        local function addTex(face)
          pcall(function()
            local tex = createInstance(
              "Texture",
              {
                Name = "NVIbpTexture",
                Texture = bpState.textureId,
                Face = face,
                StudsPerTileU = studs,
                StudsPerTileV = studs,
                Parent = part,
              }
            )
          end)
        end
        addTex(Enum.NormalId.Top)
        addTex(Enum.NormalId.Bottom)
      else
        pcall(function()
          part.Material = Enum.Material.SmoothPlastic
        end)
        pcall(function()
          part.Color = Color3.fromRGB(40, 40, 50)
        end)
        pcall(function()
          part.Transparency = 0.5
        end)
      end
    end
    local function ibpApplyAll()
      for _, tile in bpState.grid do
        if tile and tile.Parent then
          ibpApplyToPart(tile)
        end
      end
    end
    local function ibpFloorY(root)
      local params = RaycastParams.new()
      params.FilterType = Enum.RaycastFilterType.Exclude
      params.RespectCanCollide = true
      local skip = {}
      if bpState.folder then
        skip[#skip + 1] = bpState.folder
      end
      for _, p in players:GetPlayers() do
        if p.Character then
          skip[#skip + 1] = p.Character
        end
      end
      local api = _G._reanimAPI
      local real = api and api.get_real_character and api.get_real_character()
      if typeof(real) == "Instance" then
        skip[#skip + 1] = real
      end
      local origin, first = root.Position, nil
      for _ = 1, 6 do
        params.FilterDescendantsInstances = skip
        local hit = workspace:Raycast(origin, Vector3.new(0, -2000, 0), params)
        if not hit then
          break
        end
        first = first or hit.Position.Y
        local part = hit.Instance
        if part:IsA("Terrain") or (part.Size.X >= 40 and part.Size.Z >= 40) then
          return hit.Position.Y
        end
        skip[#skip + 1] = part
        origin = hit.Position
      end
      if first then
        return first
      end
      local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
      local hip = hum and hum.HipHeight > 0 and hum.HipHeight or 2
      return root.Position.Y - root.Size.Y / 2 - hip
    end
    local function ibpSpawnTiles()
      local char = _nvL.lp.Character
      local root = char
        and (char:FindFirstChild("HumanoidRootPart") or (getRootPart and getRootPart(char)))
      if not (bpState.folder and bpState.folder.Parent and root) then
        return
      end
      if not bpState.top then
        local ok, y = pcall(ibpFloorY, root)
        bpState.top = (ok and type(y) == "number") and y - 0.05 or -1
      end
      local pos = root.Position
      local sz = 2000
      for x = -1, 1 do
        for z = -1, 1 do
          local gx = math.floor(pos.X / sz) * sz + x * sz
          local gz = math.floor(pos.Z / sz) * sz + z * sz
          local key = gx .. "," .. gz
          if not bpState.grid[key] then
            local tile = createInstance(
              "Part",
              {
                Name = "NVBaseplate",
                Size = Vector3.new(sz, 4, sz),
                Anchored = true,
                CanCollide = true,
                Position = Vector3.new(gx, bpState.top - 2, gz),
                Parent = bpState.folder,
              }
            )
            bpState.grid[key] = tile
            ibpApplyToPart(tile)
          end
        end
      end
    end
    local function ibpStop()
      bpState.loopGen = bpState.loopGen + 1
      bpState.enabled = false
      if bpState.folder then
        pcall(function()
          bpState.folder:Destroy()
        end)
      end
      bpState.folder = nil
      bpState.grid = {}
      bpState.top = nil
    end
    local function ibpStart()
      if not bpState.folder or not bpState.folder.Parent then
        local folder = createInstance("Folder", { Name = "NVBaseplates", Parent = workspace })
        bpState.folder = folder
        bpState.grid = {}
      end
      bpState.enabled = true
      ibpSpawnTiles()
      bpState.loopGen = bpState.loopGen + 1
      local my = bpState.loopGen
      task.spawn(function()
        while my == bpState.loopGen and bpState.folder and bpState.folder.Parent do
          ibpSpawnTiles()
          task.wait(2)
        end
      end)
    end
    local function ibpLoadUrlAsset(url)
      url = tostring(url or "")
      local folder = "Novoline/ibp"
      local n = 0
      for i = 1, #url do
        n = (n * 33 + string.byte(url, i)) % 2147483647
      end
      local pathOnly = url:gsub("%?.*$", ""):gsub("#.*$", "")
      local ext = string.lower(pathOnly:match("%.([%a%d]+)$") or "png")
      if
        not ({ png = true, jpg = true, jpeg = true, webp = true, gif = true, bmp = true })[ext]
      then
        ext = "png"
      end
      local file = folder .. "/ibp_" .. tostring(n) .. "." .. ext
      pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" then
          if not isfolder("Novoline") then
            makefolder("Novoline")
          end
          if not isfolder(folder) then
            makefolder(folder)
          end
        end
      end)
      local getAssetFn = (type(getcustomasset) == "function" and getcustomasset)
        or (type(getsynasset) == "function" and getsynasset)
      if type(isfile) == "function" and type(getAssetFn) == "function" then
        local okExists, exists = pcall(isfile, file)
        if okExists and exists then
          local ok, out = pcall(getAssetFn, file)
          if ok and type(out) == "string" and out ~= "" then
            return out
          end
        end
      end
      if type(getAssetFn) == "function" then
        local ok, out = pcall(getAssetFn, url)
        if ok and type(out) == "string" and out ~= "" then
          return out
        end
      end
      local body
      if type(_nvL._nvHttpGet) == "function" then
        body = _nvL._nvHttpGet(url, { minLen = 64, retries = 2, retryDelay = 0.5 })
      end
      if type(body) ~= "string" or #body < 64 then
        local okGet, data = pcall(function()
          return game:HttpGet(url, true)
        end)
        if not (okGet and type(data) == "string" and #data > 64) then
          okGet, data = pcall(function()
            return game:HttpGet(url)
          end)
        end
        if okGet then
          body = data
        end
      end
      if type(body) == "string" and #body > 64 and type(writefile) == "function" then
        pcall(function()
          writefile(file, body)
        end)
        if type(getAssetFn) == "function" then
          local okAsset, out = pcall(getAssetFn, file)
          if okAsset and type(out) == "string" and out ~= "" then
            return out
          end
        end
      end
      return nil
    end
    local function ibpGithubRaw(url)
      local user, repo, rest = string.match(url, "^https://github%.com/([^/]+)/([^/]+)/blob/(.+)$")
      if user and repo and rest then
        return "https://raw.githubusercontent.com/" .. user .. "/" .. repo .. "/" .. rest
      end
      return url
    end
    local function ibpLooksLikeImageUrl(s)
      s = string.lower(tostring(s or ""))
      if s:find("^https?://") then
        if
          s:find("%.png")
          or s:find("%.jpe?g")
          or s:find("%.webp")
          or s:find("%.gif")
          or s:find("%.bmp")
        then
          return true
        end
        if
          s:find("raw.githubusercontent")
          or s:find("jsdelivr")
          or s:find("imgur")
          or s:find("discordapp")
          or s:find("discord.com")
        then
          return true
        end
      end
      return false
    end
    local function ibpResolveInput(raw)
      local s = tostring(raw or ""):match("^%s*(.-)%s*$") or ""
      if s == "" then
        return nil, "empty"
      end
      if s:find("^rbxasset") or s:find("^rbxthumb") then
        return s, "asset"
      end
      local blob = ibpGithubRaw(s)
      if blob ~= s then
        s = blob
      end
      if ibpLooksLikeImageUrl(s) then
        local asset = ibpLoadUrlAsset(s)
        if asset then
          return asset, "file"
        end
        return nil, "download"
      end
      if s:find("roblox%.com") or s:find("roblox%.cn") then
        local id = s:match("(%d+)")
        if id then
          return "rbxassetid://" .. id, "asset"
        end
      end
      local id = s:match("rbxassetid://(%d+)") or s:match("^(%d+)$")
      if id then
        return "rbxassetid://" .. id, "asset"
      end
      if s:find("^https?://") then
        local asset = ibpLoadUrlAsset(s)
        if asset then
          return asset, "file"
        end
        return nil, "download"
      end
      return nil, "invalid"
    end
    local function ibpEnsureRunning()
      if bpState.enabled then
        return
      end
      ibpStart()
      if _G._nvIbpSetEnable then
        pcall(_G._nvIbpSetEnable, true, false)
      end
      if _G._nvMarkCmdToggle then
        _G._nvMarkCmdToggle("infbaseplate", true)
      end
    end
    _initIbpPanel = function()
      if _G._ibpPanel then
        return
      end
      local pnl = makeFloatingPanel(280, 215, 0.5, 0.45)
      pnl.Name = "IbpPanel"
      pnl.BackgroundTransparency = 0
      pnl.ClipsDescendants = false
      _G._ibpPanel = pnl
      local bar = makePanelTitleBar(pnl, "INFBASEPLATE", function()
        pnl.Visible = false
      end)
      if _cs and _cs.makePanelDraggable then
        _cs.makePanelDraggable(pnl, bar)
      end
      local pk = _G._nv_popC
      local ibpBody = pk.body(pnl)
      local enableGroup = pk.group(ibpBody, 0, 48)
      local card = pk.group(ibpBody, 58, 99)
      local function makeIbpToggle(parent, yOff, label, default, callback)
        return pk.toggleRow(
          parent,
          yOff,
          label,
          "An endless floor under the map",
          "leaf",
          default,
          callback
        )
      end
      local function makeIbpField(parent, yOff, label, placeholder)
        local wrap = createInstance(
          "Frame",
          {
            Parent = parent,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 0, yOff),
            Size = UDim2.new(1, 0, 0, 48),
            ZIndex = 21,
          }
        )
        local tb = pk.field(
          wrap,
          UDim2.fromOffset(12, 0),
          UDim2.new(1, -24, 0, 36),
          label .. " " .. placeholder,
          "",
          "link"
        )
        tb.ClearTextOnFocus = false
        return wrap, tb
      end
      local textureItems = {
        { id = "default", name = "Default" },
        { id = "studs", name = "Studs", texture = "rbxasset://textures/studs.png", studs = 8 },
        { id = "inlet", name = "Inlet", texture = "rbxasset://textures/inlet.png", studs = 8 },
        { id = "universal", name = "Universal", texture = "rbxasset://textures/universal.png", studs = 8 },
        { id = "glue", name = "Glue", texture = "rbxasset://textures/glue.png", studs = 8 },
        { id = "weld", name = "Weld", texture = "rbxasset://textures/weld.png", studs = 8 },
        { id = "grid", name = "Grid", texture = "rbxasset://textures/grid.png", studs = 8 },
        { id = "grass", name = "Grass", material = Enum.Material.Grass },
        { id = "leafygrass", name = "Leafy Grass", material = Enum.Material.LeafyGrass },
        { id = "ground", name = "Ground", material = Enum.Material.Ground },
        { id = "mud", name = "Mud", material = Enum.Material.Mud },
        { id = "sand", name = "Sand", material = Enum.Material.Sand },
        { id = "sandstone", name = "Sandstone", material = Enum.Material.Sandstone },
        { id = "brick", name = "Brick", material = Enum.Material.Brick },
        { id = "granite", name = "Granite", material = Enum.Material.Granite },
        { id = "marble", name = "Marble", material = Enum.Material.Marble },
        { id = "slate", name = "Slate", material = Enum.Material.Slate },
        { id = "cobblestone", name = "Cobblestone", material = Enum.Material.Cobblestone },
        { id = "rock", name = "Rock", material = Enum.Material.Rock },
        { id = "concrete", name = "Concrete", material = Enum.Material.Concrete },
        { id = "wood", name = "Wood", material = Enum.Material.Wood },
        { id = "woodplanks", name = "Wood Planks", material = Enum.Material.WoodPlanks },
        { id = "fabric", name = "Fabric", material = Enum.Material.Fabric },
        { id = "ice", name = "Ice", material = Enum.Material.Ice },
        { id = "glacier", name = "Glacier", material = Enum.Material.Glacier },
        { id = "snow", name = "Snow", material = Enum.Material.Snow },
        { id = "metal", name = "Metal", material = Enum.Material.Metal },
        { id = "diamondplate", name = "Diamond Plate", material = Enum.Material.DiamondPlate },
        { id = "corroded", name = "Corroded Metal", material = Enum.Material.CorrodedMetal },
        { id = "foil", name = "Foil", material = Enum.Material.Foil },
        { id = "pebble", name = "Pebble", material = Enum.Material.Pebble },
        { id = "asphalt", name = "Asphalt", material = Enum.Material.Asphalt },
        { id = "basalt", name = "Basalt", material = Enum.Material.Basalt },
        { id = "lava", name = "Cracked Lava", material = Enum.Material.CrackedLava },
        { id = "limestone", name = "Limestone", material = Enum.Material.Limestone },
        { id = "pavement", name = "Pavement", material = Enum.Material.Pavement },
        { id = "salt", name = "Salt", material = Enum.Material.Salt },
        { id = "plastic", name = "Plastic", material = Enum.Material.Plastic },
        { id = "smooth", name = "Smooth Plastic", material = Enum.Material.SmoothPlastic },
      }
      local customWrap, customBox
      local dropApi
      local sep
      local _FIELD_H = 56
      local _ENABLE_H = 38
      local _SEP_H = 10
      local function sizeFromDrop(h)
        local dropH = tonumber(h) or 38
        local cardH = 4 + dropH + 9 + 36 + 12
        local TI = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        tween(card, TI, { Size = UDim2.new(1, 0, 0, cardH) })
        if sep then
          tween(sep, TI, { Position = UDim2.new(0, 14, 0, 4 + dropH + 4) })
        end
        if customWrap then
          tween(customWrap, TI, { Position = UDim2.new(0, 0, 0, 4 + dropH + 9) })
        end
        tween(pnl, TI, { Size = UDim2.new(0, 280, 0, 40 + 48 + 10 + cardH + 18) })
      end
      _G._nvIbpSetEnable = makeIbpToggle(enableGroup, 0, "Enable", bpState.enabled, function(on)
        if on then
          ibpStart()
          _nvL.notify("InfBaseplate", "Enabled")
        else
          ibpStop()
          _nvL.notify("InfBaseplate", "Removed")
        end
        if _G._nvMarkCmdToggle then
          _G._nvMarkCmdToggle("infbaseplate", on)
        end
      end)
      local dropWrap, api = _G._nvMakeSelectDropdown(card, 4, 160, {
        name = "IbpTextures",
        label = "Texture",
        selected = "default",
        fallbackName = "Custom",
        items = textureItems,
        onHeight = sizeFromDrop,
        onSelect = function(_, item)
          if not item then
            return
          end
          if item.id == "default" then
            bpState.kind = "default"
            bpState.textureId = ""
            bpState.material = Enum.Material.SmoothPlastic
            ibpEnsureRunning()
            ibpApplyAll()
            _nvL.notify("InfBaseplate", "Default")
            return
          end
          if item.material then
            bpState.kind = "material"
            bpState.material = item.material
            bpState.textureId = ""
            ibpEnsureRunning()
            ibpApplyAll()
            _nvL.notify("InfBaseplate", item.name)
            return
          end
          if item.texture then
            bpState.kind = "texture"
            bpState.textureId = item.texture
            bpState.studs = item.studs or 8
            ibpEnsureRunning()
            ibpApplyAll()
            _nvL.notify("InfBaseplate", item.name)
          end
        end,
      })
      dropApi = api
      pcall(function()
        for _, d in dropWrap:GetDescendants() do
          if d:IsA("TextLabel") and d.Name ~= "NvGlyph" then
            if d.Name == "NameLbl" then
              d.Font = Enum.Font.GothamMedium
              d.Position = UDim2.new(0, 14, 0.5, 0)
            elseif d.TextXAlignment == Enum.TextXAlignment.Right then
              d.Font = Enum.Font.GothamMedium
              d.TextColor3 = pk.SUBTLE
            else
              d.Font = Enum.Font.GothamBold
              d.Position = UDim2.new(0, 14, 0.5, 0)
            end
          elseif d:IsA("ImageLabel") then
            _G._nv_lazyFluent(d, "chevrondown")
            d.Size = UDim2.new(0, 14, 0, 14)
            d.AnchorPoint = Vector2.new(1, 0.5)
            d.Position = UDim2.new(1, 0, 0.5, 0)
          end
        end
      end)
      sep = pk.line(card, 4 + 38 + 4)
      customWrap, customBox = makeIbpField(card, 4 + 38 + 9, "Custom", "URL or rbxassetid")
      customBox.FocusLost:Connect(function(enter)
        local raw = customBox.Text
        if type(raw) ~= "string" then
          return
        end
        raw = raw:match("^%s*(.-)%s*$") or ""
        if raw == "" then
          return
        end
        task.spawn(function()
          local texId, how = ibpResolveInput(raw)
          if not texId then
            _nvL.notify(
              "InfBaseplate",
              how == "download" and "Could not load image" or "Invalid texture"
            )
            return
          end
          bpState.kind = "texture"
          bpState.textureId = texId
          bpState.studs = (how == "file") and 32 or 8
          ibpEnsureRunning()
          ibpApplyAll()
          if dropApi and dropApi.setFallbackName then
            dropApi.setFallbackName("Custom")
            dropApi.setSelected(nil, false)
          end
          _nvL.notify("InfBaseplate", "Custom texture applied")
        end)
      end)
      pcall(function()
        _nvL.applyThemeTo(pnl)
      end)
    end
    _G._initIbpPanel = _initIbpPanel
    _G._nvPanelEnable = _G._nvPanelEnable or {}
    _G._nvPanelEnable.infbaseplate = {
      ensure = function()
        _G._nvEnsurePanel("_ibpPanel", _G._initIbpPanel or _initIbpPanel)
        if _G._ibpPanel then
          _G._ibpPanel.Visible = true
        end
      end,
      setOn = function(on, fire)
        if _G._nvIbpSetEnable then
          _G._nvIbpSetEnable(on, fire ~= false)
        end
      end,
    }
    if _G._nvBindPanelEnable then
      _G._nvBindPanelEnable("infbaseplate", "_ibpPanel", "_initIbpPanel", "_nvIbpSetEnable")
    end
    reg("infbaseplate", "Open infinite baseplate panel", "", { "ibp" }, function()
      _G._nvEnsurePanel("_ibpPanel", _G._initIbpPanel or _initIbpPanel)
      if _G._ibpPanel then
        _G._ibpPanel.Visible = not _G._ibpPanel.Visible
      end
    end)
    reg(
      "removebaseplate",
      "Remove all baseplates",
      "",
      { "rbp", "uninfbaseplate", "unibp" },
      function()
        ibpStop()
        if _G._nvIbpSetEnable then
          pcall(_G._nvIbpSetEnable, false, false)
        end
        if _G._nvMarkCmdToggle then
          _G._nvMarkCmdToggle("infbaseplate", false)
        end
        _nvL.notify("InfBaseplate", "Removed")
      end
    )
  end
  reg("ugc", "Open UGC emote menu", "", function()
    _G._nvEnsurePanel("_ugcPanel", _G._initUGCPanel or _initUGCPanel)
    if _G._ugcPanel then
      _G._ugcPanel.Visible = not _G._ugcPanel.Visible
    end
  end)
  reg("automate", "Open automate rule builder", "", { "autoif" }, function()
    _G._nvEnsurePanel("_automatePanel", _G._initAutomatePanel or _initAutomatePanel)
    if _G._automatePanel then
      _G._automatePanel.Visible = not _G._automatePanel.Visible
    end
  end)
  reg("animbundle", "Open Animation Bundles menu", "", { "ab", "anims" }, function()
    _G._nvEnsurePanel("_animBundlePanel", _G._initAnimBundlePanel or _initAnimBundlePanel)
    if _G._animBundlePanel then
      _G._animBundlePanel.Visible = not _G._animBundlePanel.Visible
    end
  end)
  reg("antiafk", "Prevent AFK kick", "", { "aafk" }, function()
    if _cs.antiAfkConn then
      return
    end
    local GETCONS = getconnections or get_signal_cons
    if GETCONS then
      _cs.antiAfkStored = {}
      local ok, conns = pcall(GETCONS, _nvL.lp.Idled)
      if ok and type(conns) == "table" then
        for _, c in conns do
          if c then
            local wasEnabled = true
            pcall(function()
              wasEnabled = c.Enabled
            end)
            if c.Disable then
              pcall(function()
                c:Disable()
              end)
              _cs.antiAfkStored[#_cs.antiAfkStored + 1] = { conn = c, enabled = wasEnabled }
            elseif c.Disconnect then
              pcall(function()
                c:Disconnect()
              end)
            end
          end
        end
      end
      _cs.antiAfkConn = runService.Heartbeat:Connect(function() end)
    else
      local VIM = pcall(function()
        return game:GetService("VirtualInputManager")
      end) and game:GetService("VirtualInputManager")
      local KEY = Enum.KeyCode.F15
      local rng = Random.new()
      _cs.antiAfkConn = _nvL.lp.Idled:Connect(function()
        if VIM then
          pcall(function()
            VIM:SendKeyEvent(true, KEY, false, game)
            task.wait(rng:NextNumber(0.04, 0.08))
            VIM:SendKeyEvent(false, KEY, false, game)
          end)
        end
      end)
    end
    _nvL.notify("Anti-AFK", "AFK kick prevention enabled")
  end)
  reg("unantiafk", "Disable anti-AFK", "", { "uaafk" }, function()
    if _cs.antiAfkConn then
      _cs.antiAfkConn:Disconnect()
      _cs.antiAfkConn = nil
    end
    for _, s in _cs.antiAfkStored do
      if s.enabled then
        pcall(function()
          s.conn:Enable()
        end)
      end
    end
    _cs.antiAfkStored = {}
    _nvL.notify("Anti-AFK", "Disabled")
  end)
  do
    local lighting = game:GetService("Lighting")
    _cs.shaderCfg = _cs.shaderCfg
      or {
        brightness = 2.14,
        clockTime = 6.7,
        exposure = 0.24,
        fogEnd = 1000,
        density = 0.25,
        haze = 1.5,
        glare = 0.3,
        offset = 0,
        bloom = 0.6,
        sat = 0.12,
        contrast = 0.08,
        blur = 3,
      }
    _cs.shaderAtmoCreated = false
    _cs.shaderAtmoBaseline = nil
    local _shaderLitKeys = {
      "Brightness",
      "ClockTime",
      "ShadowSoftness",
      "ExposureCompensation",
      "FogColor",
      "FogEnd",
      "FogStart",
      "Ambient",
      "OutdoorAmbient",
      "ColorShift_Bottom",
      "ColorShift_Top",
    }
    local _shaderFxMeta = {
      { class = "BloomEffect", name = "_NVBloom" },
      {
        class = "ColorCorrectionEffect",
        name = "_NVColor",
      },
      { class = "SunRaysEffect", name = "_NVSunRays" },
      { class = "BlurEffect", name = "_NVBlur" },
    }
    local function _shaderLightingProps()
      local s = _cs.shaderCfg
      return {
        Brightness = s.brightness,
        ClockTime = s.clockTime,
        ShadowSoftness = 0,
        ExposureCompensation = s.exposure,
        FogColor = Color3.fromRGB(94, 76, 106),
        FogEnd = s.fogEnd,
        FogStart = 0,
        Ambient = Color3.fromRGB(59, 33, 27),
        OutdoorAmbient = Color3.fromRGB(34, 0, 49),
        ColorShift_Bottom = Color3.fromRGB(11, 0, 20),
        ColorShift_Top = Color3.fromRGB(240, 127, 14),
      }
    end
    local function _shaderFxList()
      local s = _cs.shaderCfg
      return {
        { class = "BloomEffect", name = "_NVBloom", props = {
          Intensity = s.bloom,
          Threshold = 0.8,
          Size = 56,
        } },
        {
          class = "ColorCorrectionEffect",
          name = "_NVColor",
          props = {
            Saturation = s.sat,
            Brightness = -0.04,
            Contrast = s.contrast,
            TintColor = Color3.fromRGB(255, 224, 210),
          },
        },
        { class = "SunRaysEffect", name = "_NVSunRays", props = { Intensity = 0.06, Spread = 0.5 } },
        { class = "BlurEffect", name = "_NVBlur", props = {
          Size = s.blur,
        } },
      }
    end
    local function _shaderEnsureAtmosphere()
      local atmo = lighting:FindFirstChildOfClass("Atmosphere")
      if atmo then
        return atmo
      end
      atmo = createInstance("Atmosphere", { Name = "_NVAtmosphere", Parent = lighting })
      _cs.shaderAtmoCreated = true
      return atmo
    end
    local function _shaderApply()
      local lit = _shaderLightingProps()
      for prop, val in lit do
        pcall(function()
          lighting[prop] = val
        end)
      end
      local s = _cs.shaderCfg
      local atmo = _shaderEnsureAtmosphere()
      if atmo then
        pcall(function()
          atmo.Density = s.density
          atmo.Haze = s.haze
          atmo.Glare = s.glare
          atmo.Offset = s.offset
          atmo.Color = Color3.fromRGB(94, 76, 106)
          atmo.Decay = Color3.fromRGB(11, 0, 20)
        end)
      end
      for _, d in _shaderFxList() do
        local inst = lighting:FindFirstChild(d.name)
        if not inst or not inst:IsA(d.class) then
          if inst then
            pcall(function()
              inst:Destroy()
            end)
          end
          inst = createInstance(d.class)
          inst.Name = d.name
          inst.Parent = lighting
        end
        for p, v in d.props do
          pcall(function()
            inst[p] = v
          end)
        end
      end
    end
    local function _shaderRemove()
      for _, d in _shaderFxMeta do
        local inst = lighting:FindFirstChild(d.name)
        if inst then
          pcall(function()
            inst:Destroy()
          end)
        end
      end
      local base = _cs.shaderAtmoBaseline
      local atmo = lighting:FindFirstChildOfClass("Atmosphere")
      if base and base.existed and atmo then
        pcall(function()
          atmo.Density = base.Density
          atmo.Haze = base.Haze
          atmo.Glare = base.Glare
          atmo.Offset = base.Offset
          atmo.Color = base.Color
          atmo.Decay = base.Decay
        end)
      elseif _cs.shaderAtmoCreated then
        local ours = lighting:FindFirstChild("_NVAtmosphere")
        if ours then
          pcall(function()
            ours:Destroy()
          end)
        end
      end
      _cs.shaderAtmoCreated = false
      _cs.shaderAtmoBaseline = nil
    end
    local function _shaderEnable()
      if not _cs.shaderEnabled then
        _cs.shaderBaseline = {}
        for _, prop in _shaderLitKeys do
          pcall(function()
            _cs.shaderBaseline[prop] = lighting[prop]
          end)
        end
        local atmo = lighting:FindFirstChildOfClass("Atmosphere")
        if atmo then
          _cs.shaderAtmoBaseline = {
            existed = true,
            Density = atmo.Density,
            Haze = atmo.Haze,
            Glare = atmo.Glare,
            Offset = atmo.Offset,
            Color = atmo.Color,
            Decay = atmo.Decay,
          }
        else
          _cs.shaderAtmoBaseline = { existed = false }
        end
      end
      _cs.shaderEnabled = true
      _shaderApply()
    end
    local function _shaderDisable()
      _cs.shaderEnabled = false
      for prop, val in _cs.shaderBaseline do
        pcall(function()
          lighting[prop] = val
        end)
      end
      _cs.shaderBaseline = {}
      _shaderRemove()
    end
    local function _initShadersPanel()
      if _G._shadersPanel then
        return
      end
      local SLIDER_H = 56
      local SLIDER_GAP = 4
      local sliders = {
        { label = "Time", key = "clockTime", min = 0, max = 240, scale = 0.1, fmt = "%.1f" },
        { label = "Bright", key = "brightness", min = 0, max = 80, scale = 0.1, fmt = "%.1f" },
        { label = "Exposure", key = "exposure", min = -30, max = 30, scale = 0.1, fmt = "%.1f" },
        { label = "Fog", key = "fogEnd", min = 1, max = 80, scale = 100, fmt = "%.0f" },
        { label = "Density", key = "density", min = 0, max = 100, scale = 0.01, fmt = "%.2f" },
        { label = "Haze", key = "haze", min = 0, max = 100, scale = 0.1, fmt = "%.1f" },
        { label = "Glare", key = "glare", min = 0, max = 100, scale = 0.1, fmt = "%.1f" },
        { label = "Offset", key = "offset", min = 0, max = 100, scale = 0.01, fmt = "%.2f" },
        { label = "Bloom", key = "bloom", min = 0, max = 30, scale = 0.1, fmt = "%.1f" },
        { label = "Sat", key = "sat", min = -50, max = 50, scale = 0.01, fmt = "%.2f" },
        { label = "Contrast", key = "contrast", min = -50, max = 50, scale = 0.01, fmt = "%.2f" },
        { label = "Blur", key = "blur", min = 0, max = 24, scale = 1, fmt = "%.0f" },
      }
      local _sliderStackH = #sliders * (SLIDER_H + SLIDER_GAP) + 8
      local pnl = makeFloatingPanel(280, 420, 0.5, 0.45)
      pnl.Name = "ShadersPanel"
      pnl.BackgroundTransparency = 0
      pnl.ClipsDescendants = true
      _G._shadersPanel = pnl
      local bar = makePanelTitleBar(pnl, "SHADERS", function()
        pnl.Visible = false
      end)
      if _cs and _cs.makePanelDraggable then
        _cs.makePanelDraggable(pnl, bar)
      end
      local pk = _G._nv_popC
      local shBody = pk.body(pnl)
      local enableCard = pk.group(shBody, 0, 48)
      local row = pk.row(enableCard, 0, 48, "Enable", "Custom lighting and post effects", "sparkle")
      local setSwitch = pk.switch(row, _cs.shaderEnabled)
      local btn = row
      local function setEnable(on, fire)
        local v = on and true or false
        pcall(setSwitch, v, true)
        if not fire then
          return
        end
        if v then
          _shaderEnable()
          _nvL.notify("Shaders", "Enabled")
        else
          _shaderDisable()
          _nvL.notify("Shaders", "Disabled")
        end
        if _G._nvMarkCmdToggle then
          _G._nvMarkCmdToggle("shaders", v)
        end
      end
      _G._nvShadersSetEnable = function(on, fire)
        setEnable(on, fire ~= false)
      end
      btn.MouseButton1Click:Connect(function()
        setEnable(not _cs.shaderEnabled, true)
      end)
      local scroll = createInstance(
        "ScrollingFrame",
        {
          Parent = shBody,
          Name = "ShadersScroll",
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          Position = UDim2.new(0, 0, 0, 58),
          Size = UDim2.new(1, 0, 1, -58),
          CanvasSize = UDim2.new(0, 0, 0, #sliders * 52),
        }
      )
      pcall(function()
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.None
      end)
      scroll.ScrollBarThickness = 0
      scroll.ScrollBarImageColor3 = C.ACCENT
      scroll.ScrollBarImageTransparency = 0.35
      scroll.ScrollingDirection = Enum.ScrollingDirection.Y
      scroll.ZIndex = 21
      scroll.ClipsDescendants = true
      local sliderGroup = pk.group(scroll, 0, #sliders * 52)
      local function liveApply()
        if _cs.shaderEnabled then
          _shaderApply()
        end
      end
      local function addAtmoSlider(y, spec)
        local cfg = _cs.shaderCfg
        local scale = spec.scale or 1
        local def = math.clamp(math.round((cfg[spec.key] or 0) / scale), spec.min, spec.max)
        if y > 0 then
          pk.line(sliderGroup, y)
        end
        return pk.slider(sliderGroup, y + 4, spec.label, def, spec.min, spec.max, function(v)
          local actual = v * scale
          cfg[spec.key] = actual
          liveApply()
        end, function(v)
          local actual = v * scale
          return spec.fmt and string.format(spec.fmt, actual) or tostring(actual)
        end)
      end
      local y = 0
      for _, spec in sliders do
        addAtmoSlider(y, spec)
        y = y + 52
      end
      pcall(function()
        _nvL.applyThemeTo(pnl)
      end)
    end
    _G._initShadersPanel = _initShadersPanel
    _G._nvPanelEnable = _G._nvPanelEnable or {}
    _G._nvPanelEnable.shaders = {
      ensure = function()
        _G._nvEnsurePanel("_shadersPanel", _G._initShadersPanel or _initShadersPanel)
        if _G._shadersPanel then
          _G._shadersPanel.Visible = true
        end
      end,
      setOn = function(on, fire)
        if _G._nvShadersSetEnable then
          _G._nvShadersSetEnable(on, fire ~= false)
        end
      end,
    }
    reg("shaders", "Open shaders panel", "", { "sh2" }, function()
      _G._nvEnsurePanel("_shadersPanel", _G._initShadersPanel or _initShadersPanel)
      if _G._shadersPanel then
        _G._shadersPanel.Visible = not _G._shadersPanel.Visible
      end
    end)
    reg("unshaders", "Disable shaders", "", { "ush" }, function()
      _shaderDisable()
      if _G._nvShadersSetEnable then
        pcall(_G._nvShadersSetEnable, false, false)
      end
      _nvL.notify("Shaders", "Disabled")
    end)
  end
  reg("untouchfling", "Disable touchfling", "", {
    "utf",
    "noflingtouch",
  }, function()
    if _G._nvTouchFlingSetEnable then
      pcall(_G._nvTouchFlingSetEnable, false, true)
    end
  end)
  reg("unrewind", "Disable rewind", "", {
    "urw",
  }, function()
    if _G._nvRewindSetEnable then
      pcall(_G._nvRewindSetEnable, false, true)
    end
  end)
  reg("shmost", "Serverhop to server with MOST players", "", function()
    if type(_G._shHop) == "function" then
      _G._shHop("most")
    else
      _nvL.notify("Serverhop", "Panel not ready yet ,  try again in a moment")
    end
