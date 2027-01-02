					end
					return table.concat(out2)
				end
				local hv = mk("ScrollingFrame", { Position = box.Position, Size = box.Size, BackgroundColor3 = SURF, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.XY, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.XY, Visible = false, ZIndex = 5 }, pg)
				corner(hv, 12)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, hv)
				__rvT2_4.gut = mk("TextLabel", { Size = UDim2.fromOffset(30, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", RichText = true, Font = Enum.Font.Code, TextSize = 13, TextColor3 = DIM, TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6 }, hv)
				local body = mk("TextButton", { Position = UDim2.fromOffset(38, 0), Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, Text = "", RichText = true, Font = Enum.Font.Code, TextSize = 13, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, AutoButtonColor = false, ZIndex = 6 }, hv)
				local lastSrc, lastErr
				function refreshView()
					local src = box.Text
					if box:IsFocused() or src == "" then hv.Visible = false return end
					if src ~= lastSrc or __rvT2_4.errLine ~= lastErr then
						lastSrc, lastErr = src, __rvT2_4.errLine
						local nl = select(2, src:gsub("\n", "\n")) + 1
						local g = {}
						for k = 1, math.min(nl, 2000) do
							g[k] = (k == __rvT2_4.errLine) and ('<font color="#FF6B63"><b>' .. k .. ' &gt;</b></font>') or ('<font color="#5A6678">' .. k .. "</font>")
						end
						__rvT2_4.gut.Text = table.concat(g, "\n")
						body.Text = (#src > 24000) and ex(src) or hl(src)
					end
					hv.Visible = true
				end
				body.MouseButton1Click:Connect(function() hv.Visible = false box:CaptureFocus() end)
				box.Focused:Connect(function() hv.Visible = false end)
				box.FocusLost:Connect(function() task.defer(refreshView) end)
				box:GetPropertyChangedSignal("Text"):Connect(function() if not box:IsFocused() then refreshView() end end)
				task.defer(refreshView)
			end
			-- phone keyboards often replace quotes with “ ” ‘ ’ (causing "unfinished string" errors): normalized before test/run
			local function clean(code)
				local r = {
					["\u{201C}"] = '"', ["\u{201D}"] = '"', ["\u{201E}"] = '"', ["\u{2018}"] = "'", ["\u{2019}"] = "'", ["\u{201A}"] = "'",
					["\u{00A0}"] = " ", ["\u{2009}"] = " ", ["\u{200B}"] = "", ["\u{FEFF}"] = "", ["\u{2013}"] = "-", ["\u{2014}"] = "-", ["\u{2026}"] = "...",
				}
				code = code:gsub("\r", "")
				for k, v in pairs(r) do code = code:gsub(k, v) end
				return code
			end
			local function testCode()
				local code = clean(box.Text)
				if code:gsub("%s", "") == "" then __rvT2_4.setStat(IDC, "empty") return end
				local ls = loadstring
				if not ls and getgenv then ls = getgenv().loadstring end
				if not ls then __rvT2_4.setStat(WNC, "executor without loadstring, can't be tested") return end
				local ok, fn, err = pcall(ls, code)
				if ok and fn then __rvT2_4.setStat(OKC, "WORK - syntax valid (only tested, not run)")
				else __rvT2_4.setStat(ERC, "ERROR - " .. tostring(ok and err or fn):gsub("%s+", " "):sub(1, 140)) end
			end
			local testTok = 0
			box:GetPropertyChangedSignal("Text"):Connect(function()
				testTok += 1
				local my = testTok
				task.delay(0.35, function() if my == testTok then pcall(testCode) end end)
			end)
			task.spawn(function() -- periodic auto refresh
				while alive() and not killed do
					if pg.Visible then pcall(testCode) end
					task.wait(3)
				end
			end)
			local watchUntil = 0
			bind(__rvT2_4.LogService.MessageOut, function(msg, typ)
				if os.clock() > watchUntil then return end
				local kind = (typ == Enum.MessageType.MessageError) and "err" or ((typ == Enum.MessageType.MessageWarning) and "warn" or nil)
				__rvT2_4.log(msg, kind)
			end)
			__rvT2_4.runB.MouseButton1Click:Connect(function()
				click()
				local code = clean(box.Text)
				if code:gsub("%s", "") == "" then __rvT2_4.log(T("Script is empty"), "warn") return end
				local ls = loadstring
				if not ls and getgenv then ls = getgenv().loadstring end
				if not ls then __rvT2_4.log(T("This executor does not support loadstring"), "err") return end
				local fn, err = ls(code)
				if not fn then __rvT2_4.log(tostring(err), "err") __rvT2_4.setStat(ERC, "ERROR - " .. tostring(err):sub(1, 140)) return end
				watchUntil = os.clock() + 6
				task.spawn(function()
					local ok, e = pcall(fn)
					if ok then __rvT2_4.log(T("Executed successfully"), "ok") __rvT2_4.setStat(OKC, "WORK - ran successfully") else __rvT2_4.log(tostring(e), "err") __rvT2_4.setStat(ERC, "ERROR (runtime) - " .. tostring(e):sub(1, 140)) end
				end)
			end)
			clrB.MouseButton1Click:Connect(function()
				click()
				box.Text = ""
				lines = {}
				for _, c in ipairs(out:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
			end)
			__rvT2_4.cpB.MouseButton1Click:Connect(function()
				click()
				copyText(box.Text)
			end)
			__rvT2_4.execHook = function(name, code)
				if #state.scripts >= 12 then table.remove(state.scripts, #state.scripts) end
				local n = #state.scripts + 1
				state.scripts[n] = { name = tostring(name):sub(1, 16), code = code }
				__rvT2_4.renderTabs()
				__rvT2_4.selectTab(n)
			end
			__rvT2_4.renderTabs()
			__rvT2_4.selectTab(state.execIdx)
		end

		-- ---------- CATATAN ----------
		do
			U.stage()
			local pg = tPages["Notes"]
			local nb = mk("TextBox", { Size = UDim2.new(1, 0, 1, -42), BackgroundColor3 = SURF, Text = state.notes or "", PlaceholderText = "Write your notes here...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, ClipsDescendants = true, Font = FONT, TextSize = 14, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top }, pg)
			corner(nb, 12)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, nb)
			local cnt = lab(pg, "", 11, FONT, DIM, UDim2.new(0, 0, 1, -32), UDim2.fromOffset(160, 32))
			local function upd() cnt.Text = #nb.Text .. " / 5000" end
			nb:GetPropertyChangedSignal("Text"):Connect(function()
				if #nb.Text > 5000 then nb.Text = nb.Text:sub(1, 5000) return end
				state.notes = nb.Text
				upd()
				saveSoon()
			end)
			upd()
			local cp = mk("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -88, 1, 0), Size = UDim2.fromOffset(80, 32), BackgroundColor3 = SURF2, Text = "COPY", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, pg)
			corner(cp, 11)
			cp.MouseButton1Click:Connect(function() click() copyText(nb.Text) end)
			local cl = mk("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.fromOffset(80, 32), BackgroundColor3 = SURF2, Text = "CLEAR", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, pg)
			corner(cl, 11)
			cl.MouseButton1Click:Connect(function() click() nb.Text = "" end)
		end

		-- ---------- GUI DETECTOR (find & close other scripts' GUIs that clutter the screen) ----------
		do
			U.stage()
			local pg = tPages["UI Detector"]
			local function say(k, t) if U.say then U.say(k, t) end end
			local function L(id, en)
				if curLang == 2 then return id end
				if curLang ~= 1 then TR.K[en] = true end
				return en
			end
			__rvT5_4.CG = game:GetService("CoreGui")
			__rvT5_4.ROBLOX_CG = { RobloxGui = true, TopBarApp = true, PlayerList = true, Chat = true, ThemeProvider = true, PurchasePrompt = true, RobloxNetworkPauseNotification = true, RobloxLoadingGui = true, DevConsoleMaster = true, InGameMenu = true, ControlGui = true, TouchGui = true, BubbleChat = true, ExperienceChat = true, FoundationOverlay = true, CoreScripts = true, TeleportEffect = true, ScreenshotHud = true }
			local seen, base, rows = {}, {}, {}
			function __rvT5_4.roots()
				local r = { player:FindFirstChildOfClass("PlayerGui") }
				pcall(function() local h = gethui(); if typeof(h) == "Instance" then r[#r + 1] = h end end)
				pcall(function() r[#r + 1] = __rvT5_4.CG end)
				return r
			end
			function __rvT5_4.isMine(g)
				local n = g.Name
				return g == gui or g:GetAttribute("_cb20ce54") ~= nil or g:IsDescendantOf(gui) or n:find("cb20ce", 1, true) ~= nil
					or n:match("^Chiaro") ~= nil or n:match("^_?[Rr][Vv]") ~= nil or n:match("^RenVersal") ~= nil
			end
			local function scan()
				local out = {}
				for _, root in ipairs(__rvT5_4.roots()) do
					local okc, ch = pcall(function() return root:GetChildren() end)
					if okc then
						for _, g in ipairs(ch) do
							if (g:IsA("ScreenGui") or g:IsA("BillboardGui") or g:IsA("SurfaceGui")) and not __rvT5_4.isMine(g) and not (root == __rvT5_4.CG and __rvT5_4.ROBLOX_CG[g.Name]) then
								if g:IsA("ScreenGui") then out[#out + 1] = g end
							end
						end
					end
				end
				return out
			end
			-- baseline = GUIs that already exist when the script loads (the game's); those appearing afterwards = "new"
			for _, g in ipairs(scan()) do base[g] = true; seen[g] = 0 end
			__rvT5_4.tick0 = 0
			local function kill(g)
				pcall(function() g.Enabled = false end)
				pcall(function() for _, d in ipairs(g:GetDescendants()) do if d:IsA("GuiObject") then d.Visible = false end end end)
				pcall(function() g:Destroy() end)
				if g.Parent then pcall(function() g.Parent = nil end) end
				return g.Parent == nil
			end
			__rvT5_4.listH = scroller(pg, UDim2.fromOffset(0, 106), UDim2.new(1, 0, 1, -106))
			lab(pg, L("Find other script GUIs & close the ones blocking the screen.", "Find other scripts' GUIs and close the ones blocking your screen."), 11, FONT, DIM, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 30))
			__rvT5_4.onlyNew = true
			function __rvT5_4.mkBtn(txt, x, w, y)
				local b = mk("TextButton", { Position = UDim2.new(x, 0, 0, y), Size = UDim2.new(w, -4, 0, 30), BackgroundColor3 = SURF2, Text = txt, Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(b, 10)
				return b
			end
			__rvT5_4.bScan = __rvT5_4.mkBtn(L("PINDAI", "SCAN"), 0, 0.25, 36)
			__rvT5_4.bNew = __rvT5_4.mkBtn(L("NEW ONLY", "NEW ONLY"), 0.25, 0.25, 36)
			local bAll = __rvT5_4.mkBtn(L("CLOSE NEW", "CLOSE NEW"), 0.5, 0.25, 36)
			__rvT5_4.bAuto = __rvT5_4.mkBtn(L("AUTO: OFF", "AUTO: OFF"), 0.75, 0.25, 36)
			local auto = false
			__rvT5_4.hiddenSet = setmetatable({}, { __mode = "k" })
			local function render()
				for _, r in ipairs(rows) do pcall(function() r:Destroy() end) end
				rows = {}
				local list, n = scan(), 0
				table.sort(list, function(a, b) return (seen[a] or 0) > (seen[b] or 0) end)
				for _, g in ipairs(list) do
					if not seen[g] then __rvT5_4.tick0 = __rvT5_4.tick0 + 1; seen[g] = __rvT5_4.tick0 end
					local isNew = not base[g]
					if isNew or not __rvT5_4.onlyNew then
						n = n + 1
						local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = SURF, LayoutOrder = n }, __rvT5_4.listH)
						corner(row, 10)
						local dot = mk("Frame", { Position = UDim2.fromOffset(10, 16), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = isNew and Color3.fromRGB(255, 170, 60) or Color3.fromRGB(110, 120, 135) }, row)
						corner(dot, 4)
						local kids = 0
						pcall(function() kids = #g:GetDescendants() end)
						lab(row, g.Name .. ((g.Enabled and not __rvT5_4.hiddenSet[g]) and "" or "  (hidden)"), 12, FONTB, TXT, UDim2.fromOffset(26, 3), UDim2.new(1, -166, 0, 18))
						lab(row, (g.Parent and g.Parent.Name or "?") .. "  \u{2022}  " .. kids .. " obj" .. (isNew and "  \u{2022}  " .. L("new", "new") or ""), 10, FONT, DIM, UDim2.fromOffset(26, 21), UDim2.new(1, -166, 0, 14))
						local hideB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -82, 0.5, 0), Size = UDim2.fromOffset(62, 28), BackgroundColor3 = SURF2, Text = (__rvT5_4.hiddenSet[g] or not g.Enabled) and "SHOW" or "HIDE", Font = FONTK, TextSize = 11, TextColor3 = (__rvT5_4.hiddenSet[g] or not g.Enabled) and Color3.fromRGB(110, 230, 140) or TXT, AutoButtonColor = false }, row)
						corner(hideB, 9)
						hideB.MouseButton1Click:Connect(function()
							click()
							local off = __rvT5_4.hiddenSet[g] or not g.Enabled
							__rvT5_4.hiddenSet[g] = (not off) or nil
							pcall(function() g.Enabled = off end)
							say("det", off and (L("Shown again: ", "Restored: ") .. g.Name) or (L("Hidden: ", "Hidden: ") .. g.Name))
							render()
						end)
						local x = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(70, 28), BackgroundColor3 = Color3.fromRGB(200, 70, 70), Text = L("CLOSE", "CLOSE"), Font = FONTK, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false }, row)
						corner(x, 9)
						x.MouseButton1Click:Connect(function()
							click()
							local ok = kill(g)
							say("det", ok and (L("Closed: ", "Closed: ") .. g.Name) or (L("Disabled (can't be destroyed): ", "Disabled (cannot destroy): ") .. g.Name))
							render()
						end)
						rows[#rows + 1] = row
					end
				end
				if n == 0 then
					rows[1] = lab(__rvT5_4.listH, L("No GUI found.", "No GUI found."), 12, FONT, DIM, UDim2.new(), UDim2.new(1, 0, 0, 30))
				end
			end
			__rvT5_4.bScan.MouseButton1Click:Connect(function() click(); render() end)
			__rvT5_4.bNew.MouseButton1Click:Connect(function()
				click(); __rvT5_4.onlyNew = not __rvT5_4.onlyNew
				__rvT5_4.bNew.Text = __rvT5_4.onlyNew and L("NEW ONLY", "NEW ONLY") or L("ALL", "ALL")
				render()
			end)
			bAll.MouseButton1Click:Connect(function()
				click()
				local c = 0
				for _, g in ipairs(scan()) do if not base[g] then kill(g); c = c + 1 end end
				say("det", L("Closed: ", "Closed: ") .. c)
				render()
			end)
			__rvT5_4.bAuto.MouseButton1Click:Connect(function()
				click(); auto = not auto
				__rvT5_4.bAuto.Text = auto and L("AUTO: ON", "AUTO: ON") or L("AUTO: OFF", "AUTO: OFF")
				__rvT5_4.bAuto.TextColor3 = auto and Color3.fromRGB(110, 230, 140) or TXT
			end)
			-- auto: new GUIs that appear are closed immediately (except the game's baseline)
			task.spawn(function()
				while gui and gui.Parent do
					task.wait(0.7)
					if auto then
						local c = 0
						for _, g in ipairs(scan()) do if not base[g] then kill(g); c = c + 1 end end
						if c > 0 and pageTools.Visible and pg.Visible then render() end
					end
				end
			end)
			-- ===== FLOATING PANEL: top layer (above Roblox icons/menu), contents: HIDE/SHOW + DELETE per GUI =====
			local pan, panList, panOpen = nil, nil, false
			local UIS = game:GetService("UserInputService")
			function __rvT5_4.panRender()
				if not (pan and pan.Parent) then return end
				for _, c in ipairs(panList:GetChildren()) do if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end end
				local n = 0
				for _, g in ipairs(scan()) do
					if not base[g] or not __rvT5_4.onlyNew then
						n = n + 1
						local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, LayoutOrder = n }, panList)
						corner(r, 8)
						local off = __rvT5_4.hiddenSet[g] or not g.Enabled
						lab(r, g.Name, 11, FONTB, off and DIM or TXT, UDim2.fromOffset(8, 0), UDim2.new(1, -112, 1, 0))
						local hb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0), Size = UDim2.fromOffset(46, 24), BackgroundColor3 = SURF2, Text = off and "SHOW" or "HIDE", Font = FONTK, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, r)
						corner(hb, 7)
						local db = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(44, 24), BackgroundColor3 = Color3.fromRGB(200, 70, 70), Text = "DEL", Font = FONTK, TextSize = 10, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false }, r)
						corner(db, 7)
						hb.MouseButton1Click:Connect(function()
							click()
							local nowOff = __rvT5_4.hiddenSet[g] or not g.Enabled
							__rvT5_4.hiddenSet[g] = (not nowOff) or nil
							pcall(function() g.Enabled = nowOff end)
							__rvT5_4.panRender()
						end)
						db.MouseButton1Click:Connect(function() click(); kill(g); __rvT5_4.panRender() end)
					end
				end
				if n == 0 then lab(panList, L("No GUI.", "No GUI."), 11, FONT, DIM, UDim2.new(), UDim2.new(1, 0, 0, 24)) end
			end
			function __rvT5_4.panToggle()
				if pan and pan.Parent then pan:Destroy(); pan = nil; panOpen = false; return end
				panOpen = true
				pan = mk("ScreenGui", { Name = ".dcb20ce", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 2147483647 }, getGuiParent())
				local fr = mk("Frame", { Position = UDim2.new(1, -250, 0, 80), Size = UDim2.fromOffset(240, 230), BackgroundColor3 = BG, BorderSizePixel = 0 }, pan)
				corner(fr, 12)
				mk("UIStroke", { Color = Color3.fromRGB(255, 170, 60), Thickness = 1.2 }, fr)
				local hd = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, fr)
				lab(hd, L("GUI Detector", "GUI Detector"), 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -90, 1, 0))
				local mn = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -36, 0.5, 0), Size = UDim2.fromOffset(26, 22), BackgroundColor3 = SURF2, Text = "_", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, hd)
				corner(mn, 7)
				local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(26, 22), BackgroundColor3 = Color3.fromRGB(200, 70, 70), Text = "X", Font = FONTK, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false }, hd)
				corner(xb, 7)
				panList = scroller(fr, UDim2.fromOffset(6, 34), UDim2.new(1, -12, 1, -40))
				xb.MouseButton1Click:Connect(function() __rvT5_4.panToggle() end)
				local small = false
				mn.MouseButton1Click:Connect(function()
					small = not small
					fr.Size = small and UDim2.fromOffset(240, 30) or UDim2.fromOffset(240, 230)
					panList.Visible = not small
				end)
				-- geser panel
				local drag, ds, sp, dI
				hd.InputBegan:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag, ds, sp, dI = true, i.Position, fr.Position, i end
				end)
				UIS.InputChanged:Connect(function(i)
					if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or (i.UserInputType == Enum.UserInputType.Touch and i == dI)) then
						local d = i.Position - ds
						fr.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
					end
				end)
				UIS.InputEnded:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or (i.UserInputType == Enum.UserInputType.Touch and i == dI) then drag = false end
				end)
				task.spawn(function()
					while pan and pan.Parent do __rvT5_4.panRender(); task.wait(1) end
				end)
			end
			__rvT5_4.bPan = __rvT5_4.mkBtn(L("PANEL ATAS", "TOP PANEL"), 0, 0.4, 70)
__rvT5_4.bHideAll = __rvT5_4.mkBtn(L("HIDE NEW", "HIDE NEW"), 0.4, 0.3, 70)
__rvT5_4.bShowAll = __rvT5_4.mkBtn(L("SHOW ALL", "SHOW ALL"), 0.7, 0.3, 70)
__rvT5_4.bHideAll.MouseButton1Click:Connect(function()
	click()
	local c = 0
	for _, g in ipairs(scan()) do
		if not base[g] and g.Enabled then __rvT5_4.hiddenSet[g] = true pcall(function() g.Enabled = false end) c += 1 end
	end
	say("det", L("Hidden: ", "Hidden: ") .. c)
	render()
end)
__rvT5_4.bShowAll.MouseButton1Click:Connect(function()
	click()
	local c = 0
	for g in pairs(__rvT5_4.hiddenSet) do
		if g.Parent then pcall(function() g.Enabled = true end) c += 1 end
	end
	for _, g in ipairs(scan()) do
		if not g.Enabled and not base[g] then pcall(function() g.Enabled = true end) end
	end
	__rvT5_4.hiddenSet = setmetatable({}, { __mode = "k" })
	say("det", L("Shown again: ", "Restored: ") .. c)
	render()
end)
			__rvT5_4.bPan.MouseButton1Click:Connect(function() click(); __rvT5_4.panToggle() end)
			render()
		end

		-- ---------- TIMER (stopwatch + hitung mundur) ----------
		do
			U.stage()
			local pg = tPages["Timer"]
			function __rvT6_4.fmtT(t)
				t = math.max(0, t)
				return string.format("%02d:%02d.%02d", math.floor(t / 60), math.floor(t % 60), math.floor((t * 100) % 100))
			end
			local function card(x, w)
				local f = mk("Frame", { Position = UDim2.fromOffset(x, 0), Size = UDim2.new(0, w, 1, 0), BackgroundColor3 = SURF }, pg)
				corner(f, 14)
				return f
			end
			local function btn(parent, x, y, w, text, accent)
				local b = mk("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 32), BackgroundColor3 = SURF2, Text = text, Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, parent)
				corner(b, 11)
				if accent then acc(b) b.TextColor3 = INK end
				return b
			end
			-- stopwatch
			local sw = card(0, 310)
			lab(sw, "Stopwatch", 12, FONTB, DIM, UDim2.fromOffset(14, 10), UDim2.fromOffset(200, 16))
			__rvT6_4.swL = acc(lab(sw, "00:00.00", 36, FONTK, TXT, UDim2.fromOffset(0, 32), UDim2.new(1, 0, 0, 50), Enum.TextXAlignment.Center), "TextColor3")
			__rvT6_4.swGo = btn(sw, 14, 92, 92, "Start", true)
			__rvT6_4.swLap = btn(sw, 112, 92, 92, "Lap")
			__rvT6_4.swRst = btn(sw, 210, 92, 86, "Reset")
			__rvT6_4.laps = mk("ScrollingFrame", { Position = UDim2.fromOffset(14, 134), Size = UDim2.new(1, -28, 1, -146), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, sw)
			mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, __rvT6_4.laps)
			__rvT6_4.swRun, __rvT6_4.swAcc, __rvT6_4.swT0, __rvT6_4.lapN = false, 0, 0, 0
			function __rvT6_4.swNow() return __rvT6_4.swAcc + (__rvT6_4.swRun and (os.clock() - __rvT6_4.swT0) or 0) end
			__rvT6_4.swGo.MouseButton1Click:Connect(function()
				click()
				if __rvT6_4.swRun then
					__rvT6_4.swAcc = __rvT6_4.swNow()
					__rvT6_4.swRun = false
					__rvT6_4.swGo.Text = "Start"
				else
					__rvT6_4.swT0 = os.clock()
					__rvT6_4.swRun = true
					__rvT6_4.swGo.Text = "Stop"
				end
			end)
			__rvT6_4.swLap.MouseButton1Click:Connect(function()
				click()
				if __rvT6_4.swNow() <= 0 then return end
				__rvT6_4.lapN += 1
				local l = lab(__rvT6_4.laps, "#" .. __rvT6_4.lapN .. "   " .. __rvT6_4.fmtT(__rvT6_4.swNow()), 12, FONT, TXT, nil, UDim2.new(1, 0, 0, 18))
				l.LayoutOrder = -__rvT6_4.lapN
			end)
			__rvT6_4.swRst.MouseButton1Click:Connect(function()
				click()
				__rvT6_4.swRun, __rvT6_4.swAcc, __rvT6_4.lapN = false, 0, 0
				__rvT6_4.swGo.Text = "Start"
				__rvT6_4.swL.Text = __rvT6_4.fmtT(0)
				for _, c in ipairs(__rvT6_4.laps:GetChildren()) do
					if c:IsA("TextLabel") then c:Destroy() end
				end
			end)
			-- hitung mundur
			local cd = card(322, 314)
			lab(cd, "Countdown", 12, FONTB, DIM, UDim2.fromOffset(14, 10), UDim2.fromOffset(200, 16))
			__rvT6_4.cdL = acc(lab(cd, "05:00.00", 36, FONTK, TXT, UDim2.fromOffset(0, 32), UDim2.new(1, 0, 0, 50), Enum.TextXAlignment.Center), "TextColor3")
			function __rvT6_4.numBox(x, ph, init)
				local tb = mk("TextBox", { Position = UDim2.fromOffset(x, 92), Size = UDim2.fromOffset(70, 32), BackgroundColor3 = SURF2, Text = init, PlaceholderText = ph, PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONTK, TextSize = 14, TextColor3 = TXT }, cd)
				corner(tb, 11)
				tb:GetPropertyChangedSignal("Text"):Connect(function()
					local v = tb.Text:gsub("%D", ""):sub(1, 3)
					if v ~= tb.Text then tb.Text = v end
				end)
				return tb
			end
			local mBox, sBox = __rvT6_4.numBox(14, "Minutes", "5"), __rvT6_4.numBox(92, "Seconds", "0")
			__rvT6_4.cdGo = btn(cd, 14, 134, 130, "Start", true)
			__rvT6_4.cdRst = btn(cd, 152, 134, 130, "Reset")
			__rvT6_4.cdRun, __rvT6_4.cdLeft, __rvT6_4.cdEnd, __rvT6_4.cdDone = false, 300, 0, false
			function __rvT6_4.cdTotal() return math.min(5999, (tonumber(mBox.Text) or 0) * 60 + (tonumber(sBox.Text) or 0)) end
			function __rvT6_4.cdReset()
				__rvT6_4.cdRun, __rvT6_4.cdDone = false, false
				__rvT6_4.cdLeft = __rvT6_4.cdTotal()
				__rvT6_4.cdL.Text = __rvT6_4.fmtT(__rvT6_4.cdLeft)
				__rvT6_4.cdGo.Text = "Start"
			end
			__rvT6_4.cdReset()
			mBox.FocusLost:Connect(function() if not __rvT6_4.cdRun then __rvT6_4.cdReset() end end)
			sBox.FocusLost:Connect(function() if not __rvT6_4.cdRun then __rvT6_4.cdReset() end end)
			__rvT6_4.cdGo.MouseButton1Click:Connect(function()
				click()
				if __rvT6_4.cdRun then
					__rvT6_4.cdLeft = math.max(0, __rvT6_4.cdEnd - os.clock())
					__rvT6_4.cdRun = false
					__rvT6_4.cdGo.Text = "Start"
				else
					if __rvT6_4.cdDone or __rvT6_4.cdLeft <= 0 then __rvT6_4.cdReset() end
					if __rvT6_4.cdLeft <= 0 then return end
					__rvT6_4.cdEnd = os.clock() + __rvT6_4.cdLeft
					__rvT6_4.cdRun, __rvT6_4.cdDone = true, false
					__rvT6_4.cdGo.Text = "Stop"
				end
			end)
			__rvT6_4.cdRst.MouseButton1Click:Connect(function()
				click()
				__rvT6_4.cdReset()
			end)
			bind(RunService.RenderStepped, function()
				if __rvT6_4.swRun then __rvT6_4.swL.Text = __rvT6_4.fmtT(__rvT6_4.swNow()) end
				if __rvT6_4.cdRun then
					local left = __rvT6_4.cdEnd - os.clock()
					if left <= 0 then
						__rvT6_4.cdRun, __rvT6_4.cdDone, __rvT6_4.cdLeft = false, true, 0
						__rvT6_4.cdL.Text = "Time's up!"
						__rvT6_4.cdGo.Text = "Start"
						task.spawn(function()
							for _ = 1, 3 do
								if not alive() then return end
								click()
								task.wait(0.25)
							end
						end)
					else
						__rvT6_4.cdL.Text = __rvT6_4.fmtT(left)
					end
				end
			end)
		end

		-- ---------- INFO GAME ----------
		do
			U.stage()
			local pg = tPages["Info"]
			local Stats = game:GetService("Stats")
			local TeleportService = game:GetService("TeleportService")
			local keys = { "Game", "FPS", "Ping (raw)", "Players", "Memory", "Umur server", "Tipe server", "Region server", "Download", "PlaceId", "JobId" }
			local vals = {}
			for i, k in ipairs(keys) do
				local row = mk("Frame", { Position = UDim2.fromOffset(0, (i - 1) * 27), Size = UDim2.new(1, 0, 0, 25), BackgroundColor3 = SURF }, pg)
				corner(row, 10)
				lab(row, k, 12, FONTB, DIM, UDim2.fromOffset(12, 0), UDim2.new(0.4, 0, 1, 0))
				vals[k] = acc(lab(row, "-", 12, FONTK, TXT, UDim2.fromScale(0.4, 0), UDim2.new(0.6, -12, 1, 0), RIGHT), "TextColor3")
			end
			local fps = 60
			bind(RunService.RenderStepped, function(dt)
				if dt > 0 then fps = fps + (1 / dt - fps) * 0.05 end
			end)
			-- ping sampler: average of the last 20 samples (more stable than 1 reading)
			local pSamples = {}
			local function sampleStat()
				-- RAW ping = the same number as Roblox Performance Stats (Ctrl+Shift+F7); Data Ping is only a fallback
				local v
				pcall(function() v = Stats.PerformanceStats.Ping:GetValue() end)
				if type(v) ~= "number" or v <= 0 then pcall(function() v = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end) end
				if type(v) == "number" and v > 0 then
					U.rawPingNow = v
					pSamples[#pSamples + 1] = v
					if #pSamples > 20 then table.remove(pSamples, 1) end
				end
			end
			function U.pingColor(ms)
				ms = tonumber(ms) or 0
				if ms < 70 then return C3(74, 222, 128) end
				if ms < 130 then return C3(190, 224, 70) end
				if ms < 220 then return C3(255, 190, 60) end
				if ms < 350 then return C3(255, 126, 70) end
				return C3(255, 82, 82)
			end
			function U.pingStat()
				if #pSamples == 0 then sampleStat() end
				if #pSamples == 0 then return nil end
				local sum, mn, mx = 0, math.huge, 0
				for _, v in ipairs(pSamples) do
					sum = sum + v
					if v < mn then mn = v end
					if v > mx then mx = v end
				end
				return math.floor(sum / #pSamples + 0.5), math.floor(mn + 0.5), math.floor(mx + 0.5)
			end
			task.spawn(function()
				while alive() and pg.Parent do
					sampleStat()
					task.wait(0.5)
				end
			end)
			local function upd()
				vals["Game"].Text = tostring(U.gameName or "-")
				vals["FPS"].Text = tostring(math.floor(fps + 0.5))
				local ping = "-"
				local pa, pmn, pmx = U.pingStat()
				if pa then
					local raw = U.rawPingNow or pa
					ping = string.format("%d ms  (avg %d · %d–%d)", math.floor(raw + 0.5), pa, pmn, pmx)
					pcall(function() vals["Ping (raw)"].TextColor3 = U.pingColor(raw) end)
				end
				vals["Ping (raw)"].Text = ping
				vals["Players"].Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
				local mem = "-"
				pcall(function() mem = math.floor(Stats:GetTotalMemoryUsageMb()) .. " MB" end)
				vals["Memory"].Text = mem
				local t = math.floor(workspace.DistributedGameTime)
				vals["Umur server"].Text = string.format("%d:%02d:%02d", math.floor(t / 3600), math.floor(t % 3600 / 60), t % 60)
				vals["Tipe server"].Text = ((game.PrivateServerId ~= "" and (game.PrivateServerOwnerId ~= 0 and "Private (VIP)" or "Reserved")) or "Public") .. "  ·  v" .. tostring(game.PlaceVersion)
				local rg = U.srvRegion
				vals["Region server"].Text = (rg and rg.label) or "-"
				local dl = nil
				pcall(function() dl = Stats.DataReceiveKbps end)
				vals["Download"].Text = type(dl) == "number" and (string.format("%.1f KB/s", dl)) or "-"
				vals["PlaceId"].Text = tostring(game.PlaceId)
				vals["JobId"].Text = (game.JobId == "") and "-" or (game.JobId:sub(1, 18) .. "...")
			end
			upd()
			task.spawn(function()
				while alive() and pg.Parent do
					if pageTools.Visible and pg.Visible then upd() end
					task.wait(0.5)
				end
			end)
			local function ib(x, w, text)
				local b = mk("TextButton", { Position = UDim2.fromOffset(x, 280), Size = UDim2.fromOffset(w, 32), BackgroundColor3 = SURF2, Text = text, Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(b, 11)
				return b
			end
			local rj = acc(ib(0, 140, "Rejoin"))
			rj.TextColor3 = INK
			rj.MouseButton1Click:Connect(function()
				click()
				pcall(function()
					if game.JobId ~= "" then TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
					else TeleportService:Teleport(game.PlaceId, player) end
				end)
			end)
			local cj = ib(148, 140, "Copy JobId")
			cj.MouseButton1Click:Connect(function()
				click()
				copyText(game.JobId)
			end)
			local dj = ib(296, 140, "Detail server")
			dj.MouseButton1Click:Connect(function() if U.toggleRegionPop then U.toggleRegionPop() end end)
			local dsb = ib(444, 140, "Destroy script")
			dsb.BackgroundColor3 = C3(130, 32, 42)
			dsb.TextColor3 = WHITE
			dsb.MouseButton1Click:Connect(function() click() if U.askDestroy then U.askDestroy() end end)
		end

		-- ---------- SEARCH SCRIPT: search scripts (ScriptBlox / RScripts) + Infinite Yield 1 click, with icons ----------
		do
			U.stage()
			local pg = tPages["Search script"]
			__rvT3_4.SOURCES = { "All", "ScriptBlox", "RScripts", "HaxScripts" }
			for _, sd in ipairs(CONFIG.SEARCH_SOURCES or {}) do __rvT3_4.SOURCES[#__rvT3_4.SOURCES + 1] = sd.name end
			__rvT3_4.srcIdx = 1
			__rvT3_4.IY_URL = "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"
			function __rvT3_4.fetch(url)
				local ok, res = pcall(function() return __rvT1_1.get(url) end)
				if ok and type(res) == "string" and #res > 0 then return res end
				local req = httpReq()
				if req then
					local ok2, r = pcall(req, { Url = url, Method = "GET" })
					if ok2 and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then return r.Body end
				end
			end
			local function jget(url)
				local body = __rvT3_4.fetch(url)
				if not body then return nil end
				local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
				if ok and type(d) == "table" then return d end
			end
			-- script/game icons like on the web (use the Roblox game icon, or download the image if the executor supports it)
			__rvT3_4.imgDir = "imgcb20ce"
			function __rvT3_4.hueOf(str)
				local h = 0
				for i = 1, #str do h = (h * 31 + str:byte(i)) % 360 end
				return Color3.fromHSV(h / 360, 0.55, 0.78)
			end
			function __rvT3_4.initials(t)
				local out = ""
				for w in tostring(t):gmatch("%S+") do
					local ch = w:match("[%w]")
					if ch then out = out .. ch:upper() end
					if #out >= 2 then break end
				end
				return (out == "") and "?" or out
			end
			__rvT3_4.ICON_U = {} -- cache PlaceId -> UniverseId (pencarian berikutnya instan)
			function __rvT3_4.gameIcon(placeId, img)
				local uid = __rvT3_4.ICON_U[placeId]
				for try = 1, 3 do
					if uid or not img.Parent then break end
					local d = jget("https://apis.roblox.com/universes/v1/places/" .. tostring(placeId) .. "/universe")
					uid = d and d.universeId
					if uid then __rvT3_4.ICON_U[placeId] = uid else task.wait(0.4 * try) end
				end
				if uid and img.Parent then
					local b = "rbxthumb://type=GameIcon&id=" .. tostring(uid)
					return U.thumbLoad(img, { b .. "&w=150&h=150", b .. "&w=256&h=256" })
				end
			end
			function __rvT3_4.urlAsset(url, img)
				if not (writefile and getcustomasset) or type(url) ~= "string" then return end
				if url:sub(1, 1) == "/" then url = "https://scriptblox.com" .. url end
				local key = 0
				for i = 1, #url do key = (key * 131 + url:byte(i)) % 2147483647 end
				-- already downloaded: use the local file (no re-download)
				if isfile then
					for _, e in ipairs({ ".png", ".jpg" }) do
						local pc = __rvT3_4.imgDir .. "/" .. tostring(key) .. e
						if isfile(pc) then
							local okc, ac = pcall(getcustomasset, pc)
							if okc and ac and img.Parent then img.Image = ac return true end
						end
					end
				end
				local body = __rvT3_4.fetch(url)
				if not body or #body < 100 then task.wait(0.5) body = __rvT3_4.fetch(url) end
				if not body or #body < 100 then return end
				local ext
				if body:sub(1, 4) == "\137PNG" then ext = ".png" elseif body:sub(1, 2) == "\255\216" then ext = ".jpg" end
				if not ext then return end
				pcall(function()
					if makefolder and not (isfolder and isfolder(__rvT3_4.imgDir)) then makefolder(__rvT3_4.imgDir) end
				end)
				local path = __rvT3_4.imgDir .. "/" .. tostring(key) .. ext
				if not pcall(writefile, path, body) then return end
				local ok, asset = pcall(getcustomasset, path)
				if ok and asset and img.Parent then
					img.Image = asset
					return true
				end
			end
			local statusL = lab(pg, "", 11, FONTB, DIM, UDim2.fromOffset(0, 90), UDim2.new(1, 0, 0, 18))
			local function say(t, kind)
				statusL.Text = t
				statusL.TextColor3 = (kind == "err") and C3(255, 110, 100) or ((kind == "ok") and C3(90, 220, 130) or DIM)
			end
			function __rvT3_4.runSource(src)
				local ls = loadstring
				if not ls and getgenv then ls = getgenv().loadstring end
				if not ls then say(T("This executor does not support loadstring"), "err") return end
				local fn, err = ls(src)
				if not fn then say(tostring(err):sub(1, 90), "err") return end
				task.spawn(function()
					local ok, e = pcall(fn)
					if ok then say(T("Executed successfully"), "ok") else say(tostring(e):sub(1, 90), "err") end
				end)
			end
			-- top row: source + search box
			__rvT3_4.sBtns = {}
			function __rvT3_4.styleSrc()
				for i, b in ipairs(__rvT3_4.sBtns) do
					b.BackgroundColor3 = (i == __rvT3_4.srcIdx) and TXT or SURF
					b.TextColor3 = (i == __rvT3_4.srcIdx) and INK or DIM
				end
			end
			restyle[#restyle + 1] = __rvT3_4.styleSrc
			local sx = 0
			for i, n in ipairs(__rvT3_4.SOURCES) do
				local sw = 24 + #T(n) * 7
				local b = mk("TextButton", { Position = UDim2.fromOffset(sx, 34), Size = UDim2.fromOffset(sw, 24), BackgroundColor3 = SURF, Text = n, Font = FONTB, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false }, pg)
				corner(b, 10)
				__rvT3_4.sBtns[i] = b
				sx = sx + sw + 6
				b.MouseButton1Click:Connect(function()
					click()
					__rvT3_4.srcIdx = i
					__rvT3_4.styleSrc()
				end)
			end
			local qBox = mk("TextBox", { Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -96, 0, 30), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search scripts (name / game)...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT }, pg)
			corner(qBox, 10)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, qBox)
			local goB = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(90, 30), Text = "SEARCH", Font = FONTK, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, pg))
			corner(goB, 10)
			local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 110), Size = UDim2.new(1, 0, 1, -110), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
			mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)

			-- script card: icon, title, info, RUN / GO TO TAB / COPY buttons
			local function card(order, title, info, getCode, loaderLine)
				local f = mk("Frame", { Size = UDim2.new(1, -6, 0, 70), BackgroundColor3 = SURF, LayoutOrder = order }, list)
				corner(f, 14)
				local tile = mk("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(54, 54), BackgroundColor3 = __rvT3_4.hueOf(title), BorderSizePixel = 0 }, f)
				corner(tile, 12)
				mk("UIGradient", { Rotation = 45, Color = ColorSequence.new(Color3.new(1, 1, 1), C3(150, 150, 150)) }, tile)
				local img = mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = "", ZIndex = 2 }, tile)
				corner(img, 12)
				local t = lab(f, title, 13, FONTB, TXT, UDim2.fromOffset(74, 9), UDim2.new(1, -330, 0, 20))
				t.TextTruncate = Enum.TextTruncate.AtEnd
				local i2 = lab(f, info, 10, FONT, DIM, UDim2.fromOffset(74, 32), UDim2.new(1, -330, 0, 30))
				i2.TextTruncate = Enum.TextTruncate.AtEnd
				i2.TextWrapped = true
				i2.TextYAlignment = Enum.TextYAlignment.Top
				local function btn(x, w, text, accent)
					local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(w, 30), BackgroundColor3 = SURF2, Text = text, Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, f)
					corner(b, 10)
					if accent then acc(b) b.TextColor3 = INK end
					return b
				end
				local run = btn(-170, 86, "RUN", true)
				local tab = btn(-84, 74, "TO TAB")
				local cp = btn(-6, 70, "COPY")
				local busy = false
				local function withCode(fn)
					if busy then return end
					busy = true
					say("Loading...")
					task.spawn(function()
						local code = getCode()
						busy = false
						if not code or code == "" then say(T("Failed to download the script"), "err") return end
						say("")
						fn(code)
					end)
				end
				run.MouseButton1Click:Connect(function()
					click()
					withCode(__rvT3_4.runSource)
				end)
				tab.MouseButton1Click:Connect(function()
					click()
					withCode(function(code)
						if __rvT2_4.execHook then
							__rvT2_4.execHook(title, code)
							__rvT2_4.gotoTool("Executor")
							say("Script added to an Executor tab", "ok")
						end
					end)
				end)
				cp.MouseButton1Click:Connect(function()
					click()
					if loaderLine then copyText(loaderLine) return end
					withCode(function(code) copyText(code) say("Copied", "ok") end)
				end)
				return img
			end
			local function clearList()
				for _, c in ipairs(list:GetChildren()) do
					if c:IsA("Frame") then c:Destroy() end
				end
			end
			-- pilihan cepat: Infinite Yield (selalu di atas)
			function __rvT3_4.pinned()
				card(0, "Infinite Yield", "Admin commands: fly, noclip, esp, goto, and more  \u{2022}  1 click", function() return __rvT3_4.fetch(__rvT3_4.IY_URL) end, 'loadstring(game:HttpGet("' .. __rvT3_4.IY_URL .. '"))()')
			end
			__rvT3_4.pinned()
			local gen = 0
			local function search()
				gen = gen + 1
				local my = gen
				say("Searching...")
				local q = qBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
				task.spawn(function()
					local okS, eS = pcall(function()
					local items = {}
					local srcName = T(__rvT3_4.SOURCES[__rvT3_4.srcIdx])
					local function mkItem(name, title, placeId, imgUrl, info, code)
						return { title = title, placeId = placeId, imgUrl = imgUrl, info = info .. "  \u{2022}  " .. name, code = code }
					end
					local function fromScriptBlox()
						local url = (q == "") and "https://scriptblox.com/api/script/fetch?page=1" or ("https://scriptblox.com/api/script/search?q=" .. HttpService:UrlEncode(q) .. "&page=1")
						local d = jget(url)
						local res = d and d.result and d.result.scripts
						if type(res) ~= "table" then return nil end
						local out = {}
						for _, s in ipairs(res) do
							if #out < 15 then
								local g = (type(s.game) == "table" and s.game.name) or "Universal"
								local flags = (s.verified and "  \u{2022}  verified" or "") .. (s.key and "  \u{2022}  key" or "") .. (s.isPatched and "  \u{2022}  patched" or "")
								out[#out + 1] = mkItem("ScriptBlox", tostring(s.title or "?"), (type(s.game) == "table") and tonumber(s.game.gameId) or nil, (type(s.game) == "table" and s.game.imageUrl) or s.image,
									g .. "  \u{2022}  " .. tostring(s.views or 0) .. " views" .. flags,
									function()
										if type(s.script) == "string" and s.script ~= "" then return s.script end
										if s.slug then
											local d2 = jget("https://scriptblox.com/api/script/" .. s.slug)
											return d2 and d2.script and d2.script.script
										end
									end)
							end
						end
						return out
					end
					local function fromRScripts()
						local url = (q == "") and "https://rscripts.net/api/v2/scripts?page=1&orderBy=date&sort=desc" or ("https://rscripts.net/api/v2/scripts?q=" .. HttpService:UrlEncode(q) .. "&page=1&orderBy=views&sort=desc")
						local d = jget(url)
						local res = d and d.scripts
						if type(res) ~= "table" then return nil end
						local out = {}
						for _, s in ipairs(res) do
							if #out < 15 then
								local by = (type(s.user) == "table" and s.user.username) or "?"
								out[#out + 1] = mkItem("RScripts", tostring(s.title or "?"), nil, s.image,
									"@" .. tostring(by) .. "  \u{2022}  " .. tostring(s.views or 0) .. " views" .. (s.mobileReady and "  \u{2022}  mobile" or ""),
									function()
										local raw = s.rawScript
										if type(raw) ~= "string" or raw == "" then return nil end
										if raw:match("^https?://%S+$") then return __rvT3_4.fetch(raw) end
										return raw
									end)
							end
						end
						return out
					end
					local function fromHax()
						-- haxscripts.com = situs Blogger: pencarian lewat feed JSON resmi (judul, label, tautan, gambar)
						local LBL = { "New", "Top", "Trending", "Working", "BloxVid", "CentuSherman", "Dashblox09", "Vyntrix", "Morynno", "Pimulete", "Caflux" }
local lbl
for _, l in ipairs(LBL) do if l:lower() == q:lower() then lbl = l end end
local url = "https://www.haxscripts.com/feeds/posts/default" .. (lbl and ("/-/" .. lbl) or "") .. "?alt=json&max-results=20" .. ((q ~= "" and not lbl) and ("&q=" .. HttpService:UrlEncode(q)) or "")
						local d = jget(url)
						local res = d and d.feed and d.feed.entry
						if type(res) ~= "table" then return (d and d.feed) and {} or nil end
						local function unesc(s) return (s:gsub("&quot;", '"'):gsub("&#39;", "'"):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&")) end
						local out = {}
						for _, e in ipairs(res) do
							if #out < 15 then
								local link
								for _, l in ipairs(e.link or {}) do if l.rel == "alternate" then link = l.href end end
								local labels = {}
								for _, c in ipairs(e.category or {}) do labels[#labels + 1] = tostring(c.term) end
								local content = type(e.content) == "table" and tostring(e.content["$t"] or "") or ""
								local img = (type(e["media$thumbnail"]) == "table" and e["media$thumbnail"].url) or content:match('<img[^>]-src="(https?://[^"]+)"')
								local title = type(e.title) == "table" and tostring(e.title["$t"] or "?") or "?"
								out[#out + 1] = mkItem("HaxScripts", title, nil, img,
									(#labels > 0 and table.concat(labels, ", ") or "haxscripts.com") .. "  \u{2022}  " .. tostring(link or ""),
									function()
										local plain = unesc(content)
										local code = plain:match("loadstring%s*%b()") 
										if code then
											local ok = pcall(function() return loadstring(code) end)
											return code
										end
										return "-- HaxScripts: the code is on this page (needs manual unlock on the site):\n-- " .. tostring(link)
									end)
							end
						end
						return out
					end
					local function fromGeneric(def)
						local enc = HttpService:UrlEncode(q)
						local url = (def.url:gsub("{q}", function() return enc end))
						local d = jget(url)
						if not d then return nil end
						local res = d.scripts or d.data or d.results or d.items or (type(d.result) == "table" and (d.result.scripts or d.result)) or d
						if type(res) ~= "table" then return nil end
						local out = {}
						for _, s in ipairs(res) do
							if type(s) == "table" and #out < 15 then
								local g = (type(s.game) == "table" and s.game.name) or s.gameName or s.game
								if type(g) ~= "string" then g = "Universal" end
								local img = s.image or s.thumbnail or s.imageUrl or (type(s.game) == "table" and s.game.imageUrl)
								if type(img) ~= "string" then img = nil end
								out[#out + 1] = mkItem(def.name, tostring(s.title or s.name or "?"), (type(s.game) == "table") and tonumber(s.game.gameId) or tonumber(s.placeId), img,
									g .. "  \u{2022}  " .. tostring(s.views or 0) .. " views",
									function()
										local raw = s.script or s.rawScript or s.source or s.code or s.content
										if type(raw) == "string" and raw ~= "" then
											if raw:match("^https?://%S+$") then return __rvT3_4.fetch(raw) end
											return raw
										end
										local slug = s.slug or s.id or s._id
										if slug and def.raw then return __rvT3_4.fetch((def.raw:gsub("{slug}", function() return tostring(slug) end))) end
									end)
							end
						end
						return out
					end
					local selected = {}
					for i = 2, #__rvT3_4.SOURCES do
						if __rvT3_4.srcIdx == 1 or __rvT3_4.srcIdx == i then selected[#selected + 1] = i end
					end
					local results, pending = {}, #selected
					for _, si in ipairs(selected) do
						task.spawn(function()
							local ok, res
							if si == 2 then ok, res = pcall(fromScriptBlox)
							elseif si == 3 then ok, res = pcall(fromRScripts)
							elseif si == 4 then ok, res = pcall(fromHax)
							else ok, res = pcall(fromGeneric, CONFIG.SEARCH_SOURCES[si - 4]) end
							results[si] = (ok and type(res) == "table") and res or false
							pending = pending - 1
						end)
					end
					local tw = os.clock()
					while pending > 0 and os.clock() - tw < 16 do task.wait(0.1) end
					local lists, okCount = {}, 0
					for _, si in ipairs(selected) do
						if type(results[si]) == "table" then
							okCount = okCount + 1
							lists[#lists + 1] = results[si]
						end
					end
					local idx = 1
					while #items < 36 do
						local added = false
						for _, l in ipairs(lists) do
							if l[idx] then items[#items + 1] = l[idx] added = true end
						end
						if not added then break end
						idx = idx + 1
					end
					local data = (okCount > 0) or nil
					if my ~= gen or not alive() then return end
					if not data then say("Search failed (check connection / HttpGet)", "err") return end
					clearList()
					if #items == 0 then
						local ef = mk("Frame", { Size = UDim2.new(1, -6, 0, 90), BackgroundTransparency = 1, LayoutOrder = 1 }, list)
						lab(ef, "no script matches", 14, FONTB, DIM, nil, UDim2.fromScale(1, 1), Enum.TextXAlignment.Center)
						say("")
						return
					end
					__rvT3_4.pinned()
					local jobs = {}
					for i, it in ipairs(items) do
						jobs[#jobs + 1] = { img = card(i, it.title, it.info, it.code, nil), it = it }
					end
					-- load images in PARALLEL (max 8 at a time) so all cards get images quickly
					task.spawn(function()
						for pass = 1, 2 do
							local active = 0
							for _, j in ipairs(jobs) do
								if not alive() or my ~= gen then return end
								if not j.ok then
									while active >= 6 do task.wait(0.03) end
									active = active + 1
									task.spawn(function()
										pcall(function()
											if not j.img.Parent then j.ok = true return end
											local done = false
											if j.it.placeId then done = __rvT3_4.gameIcon(j.it.placeId, j.img) end
											if not done and j.it.imgUrl then done = __rvT3_4.urlAsset(j.it.imgUrl, j.img) end
											j.ok = done and true or false
										end)
										active = active - 1
									end)
								end
							end
							while active > 0 do task.wait(0.1) end
							task.wait(1)
						end
					end)
					say(#items .. " " .. T("results") .. "  \u{2022}  " .. srcName .. "  (" .. okCount .. "/" .. #selected .. ")")
					end)
					if not okS and my == gen then say("Error: " .. tostring(eS):sub(1, 80), "err") end
				end)
			end
			goB.MouseButton1Click:Connect(function()
				click()
				search()
			end)
			qBox.FocusLost:Connect(function(enter)
				if enter then search() end
			end)
			-- quick picks (if you're not sure what to search): tap = search immediately
			__rvT3_4.sugBar = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X }, pg)
			mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, __rvT3_4.sugBar)
			__rvT3_4.SUGS = { "Universal", "fly", "esp", "aimbot", "admin", "fling", "noclip", "auto farm", "anti afk", "speed", "teleport", "gui hub", "blox fruits", "brookhaven", "da hood", "pet simulator", "murder mystery", "arsenal", "rivals", "jailbreak", "dex", "remote spy", "emote", "troll" }
			for i, w in ipairs(__rvT3_4.SUGS) do
				local b = mk("TextButton", { Size = UDim2.fromOffset(18 + #w * 6.5, 26), BackgroundColor3 = SURF, Text = w, Font = FONTB, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = i }, __rvT3_4.sugBar)
				corner(b, 13)
				b.MouseButton1Click:Connect(function() click() qBox.Text = (w == "Universal") and "" or w search() end)
			end
			__rvT3_4.styleSrc()
			task.spawn(function()
				while alive() and not pg.Visible do task.wait(0.5) end
				if not alive() then return end
				task.wait(0.4)
				if qBox.Text ~= "" then return end
				local nm = tostring(U.gameName or ""):gsub("%b[]", ""):gsub("%b()", ""):gsub("[^%w%s']", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
				if nm == "" or nm:lower() == "unknown game" then return end
				qBox.Text = nm
				search()
			end)
		end

		-- ---------- PLAYER LIST ----------
		do
			U.stage()
			local pg = tPages["Players"]
			local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 106), Size = UDim2.new(1, 0, 1, -106), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
			mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
			local rows, specTarget = {}, nil
			local tpLoop, tpTarget = false, nil
			local pq = ""
			local pBox = mk("TextBox", { Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, -6, 0, 28), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search player (name / display name)...", PlaceholderColor3 = DIM, Font = FONTB, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, pg)
			corner(pBox, 10)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, pBox)
			local paintBtns
			lab(pg, "Teleport", 12, FONTB, DIM, UDim2.fromOffset(0, 0), UDim2.fromOffset(80, 30))
			local modeB = {}
			local function styleMode()
				for i, b in ipairs(modeB) do
					local on = ((i == 2) == tpLoop)
					b.BackgroundColor3 = on and TXT or SURF
					b.TextColor3 = on and INK or DIM
				end
			end
			restyle[#restyle + 1] = styleMode
			for i, n in ipairs({ "Once", "Loop" }) do
				local b = mk("TextButton", { Position = UDim2.fromOffset(84 + (i - 1) * 92, 0), Size = UDim2.fromOffset(86, 30), BackgroundColor3 = SURF, Text = n, Font = FONTB, TextSize = 12, TextColor3 = DIM, AutoButtonColor = false }, pg)
				corner(b, 10)
				modeB[i] = b
				b.MouseButton1Click:Connect(function()
					click()
					tpLoop = (i == 2)
					if not tpLoop then tpTarget = nil paintBtns() end
					styleMode()
				end)
			end
			styleMode()
			local stopB = mk("TextButton", { Position = UDim2.fromOffset(272, 0), Size = UDim2.fromOffset(90, 30), BackgroundColor3 = C3(196, 58, 66), Text = "Stop", Font = FONTK, TextSize = 11, TextColor3 = WHITE, AutoButtonColor = false }, pg)
			corner(stopB, 10)
			stopB.MouseButton1Click:Connect(function()
				click()
				tpTarget = nil
				paintBtns()
			end)
			do
				-- choose teleport direction: Front / Back / Left / Right / Degrees (0-360)
				local sideB = {}
				local function paintSide()
					for i, b in ipairs(sideB) do
						b.BackgroundColor3 = (i == U.tps.side) and TXT or SURF
						b.TextColor3 = (i == U.tps.side) and INK or DIM
					end
				end
				restyle[#restyle + 1] = paintSide
				for i, nm in ipairs(U.TPN) do
					local b = mk("TextButton", { Position = UDim2.fromOffset((i - 1) * 66, 38), Size = UDim2.fromOffset(62, 28), BackgroundColor3 = SURF, Text = nm, Font = FONTB, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false }, pg)
					corner(b, 14)
					sideB[i] = b
					b.MouseButton1Click:Connect(function() click() U.tps.side = i paintSide() end)
				end
				local degBox = mk("TextBox", { Position = UDim2.fromOffset(336, 38), Size = UDim2.fromOffset(110, 28), BackgroundColor3 = SURF, Text = U.tps.deg, PlaceholderText = "0-360 degrees", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT }, pg)
				corner(degBox, 14)
				degBox:GetPropertyChangedSignal("Text"):Connect(function()
					local t = degBox.Text:gsub("%D", "")
					if t ~= degBox.Text then degBox.Text = t return end
					if tonumber(t) and tonumber(t) > 360 then degBox.Text = "360" return end
					U.tps.deg = t
					if t ~= "" then U.tps.side = 5 paintSide() end
				end)
				paintSide()
			end
			local function stopSpec()
				specTarget = nil
				local c = cam()
				local ch = player.Character
				local h = ch and ch:FindFirstChildOfClass("Humanoid")
				if c and h then c.CameraSubject = h end
			end
			function paintBtns()
				for _, r in ipairs(rows) do
					r.view.Text = (specTarget == r.plr) and "BACK" or "VIEW"
					r.tp.Text = (tpTarget == r.plr) and "STOP" or "TP"
					if r.mv then r.mv.Text = (U.moveOf and U.moveOf() == r.plr) and "STOP" or "MOVE" end
					r.hl.BackgroundColor3 = U.hlIs(r.plr) and TXT or SURF2
					r.hl.TextColor3 = U.hlIs(r.plr) and INK or TXT
				end
			end
			local function rootOf(plr) return plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") end
			local function tpTo(plr)
				local me, root = rootOf(player), rootOf(plr)
				if me and root then
					local pos = (U.predCF(root) * CFrame.Angles(0, -math.rad(U.tpAngle()), 0) * CFrame.new(0, 0, -5)).Position
					me.CFrame = CFrame.lookAt(pos, Vector3.new(root.Position.X, pos.Y, root.Position.Z))
				end
			end
			-- zero-delay TP loop: updated 3x per frame (RenderStepped + Stepped + Heartbeat) with target movement prediction
			local function tpLoopStep()
				if tpTarget then
					if tpTarget.Parent then tpTo(tpTarget) else tpTarget = nil paintBtns() end
				end
			end
			bind(RunService.RenderStepped, tpLoopStep)
			bind(RunService.Stepped, tpLoopStep)
			bind(RunService.Heartbeat, tpLoopStep)
			local function build()
				for _, c in ipairs(list:GetChildren()) do
					if c:IsA("Frame") then c:Destroy() end
				end
				rows = {}
				local plrs = {}
				for _, pl0 in ipairs(Players:GetPlayers()) do
					if pq == "" or pl0.Name:lower():find(pq, 1, true) or pl0.DisplayName:lower():find(pq, 1, true) then plrs[#plrs + 1] = pl0 end
				end
				table.sort(plrs, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
				for i, plr in ipairs(plrs) do
					local f = mk("Frame", { Size = UDim2.new(1, -6, 0, 46), BackgroundColor3 = SURF, LayoutOrder = i }, list)
					corner(f, 12)
					local av = mk("ImageLabel", { Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=150&h=150" }, f)
					corner(av, 17)
					local nm = lab(f, plr.DisplayName, 13, FONTB, TXT, UDim2.fromOffset(50, 5), UDim2.new(1, -480, 0, 18))
					nm.TextTruncate = Enum.TextTruncate.AtEnd
					local un = lab(f, "@" .. plr.Name, 10, FONT, DIM, UDim2.fromOffset(50, 24), UDim2.new(1, -480, 0, 14))
					un.TextTruncate = Enum.TextTruncate.AtEnd
					local dist = lab(f, "-", 11, FONTB, DIM, UDim2.new(1, -456, 0, 0), UDim2.fromOffset(90, 46), RIGHT)
					local view = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -98, 0.5, 0), Size = UDim2.fromOffset(84, 30), Text = "VIEW", Font = FONTK, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, f))
					corner(view, 10)
					local cid = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(84, 30), BackgroundColor3 = SURF2, Text = "COPY ID", Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, f)
					corner(cid, 10)
					local tp = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -188, 0.5, 0), Size = UDim2.fromOffset(56, 30), Text = "TP", Font = FONTK, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, f))
					corner(tp, 10)
					local hl = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -250, 0.5, 0), Size = UDim2.fromOffset(44, 30), BackgroundColor3 = SURF2, Text = "HL", Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, f)
					corner(hl, 10)
					hl.MouseButton1Click:Connect(function()
						click()
						if plr == player then return end
						U.hlSet(plr, not U.hlIs(plr))
						paintBtns()
					end)
					-- MOVE: shift the player (direction follows joystick / WASD, camera follows the target)
					local mvB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -300, 0.5, 0), Size = UDim2.fromOffset(56, 30), BackgroundColor3 = C3(90, 200, 130), Text = "MOVE", Font = FONTK, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, f)
					corner(mvB, 10)
					mvB.MouseButton1Click:Connect(function()
						click()
						if plr == player then return end
						if U.moveToggle then U.moveToggle(plr) end
						paintBtns()
					end)
					rows[#rows + 1] = { plr = plr, dist = dist, view = view, tp = tp, hl = hl, mv = mvB }
					tp.MouseButton1Click:Connect(function()
						click()
						if plr == player then return end
						if tpTarget == plr then
							tpTarget = nil
						elseif tpLoop then
							tpTarget = plr
						else
							tpTo(plr)
						end
						paintBtns()
					end)
					view.MouseButton1Click:Connect(function()
						click()
						if specTarget == plr then
							stopSpec()
						else
							local ch = plr.Character
							local h = ch and ch:FindFirstChildOfClass("Humanoid")
							local c = cam()
							if h and c then
								c.CameraSubject = h
								specTarget = plr
							end
						end
						paintBtns()
					end)
					cid.MouseButton1Click:Connect(function()
						click()
						copyText(tostring(plr.UserId))
					end)
				end
				paintBtns()
			end
			build()
			do
				local pg0 = 0
				pBox:GetPropertyChangedSignal("Text"):Connect(function()
					pq = pBox.Text:lower()
					pg0 += 1
					local g = pg0
					task.delay(0.25, function() if g == pg0 then build() end end)
				end)
			end
			bind(Players.PlayerAdded, function() task.defer(build) end)
			bind(Players.PlayerRemoving, function(plr)
				if specTarget == plr then stopSpec() end
				task.defer(build)
			end)
			task.spawn(function()
				while alive() and pg.Parent do
					if pageTools.Visible and pg.Visible then
						local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
						for _, r in ipairs(rows) do
							local root = r.plr.Character and r.plr.Character:FindFirstChild("HumanoidRootPart")
							r.dist.Text = (me and root) and (math.floor((me.Position - root.Position).Magnitude) .. " studs") or "-"
						end
					end
					task.wait(1)
				end
			end)
		end
	end
	U.stage(0.3)
	__rvT1_3.__buildTools()

	-- ===== UTILS: FPS boost, anti AFK, server hop, waypoint, lighting, click TP, shaders =====
	do
		local sc = subs["Utilities"]
		local ord = 0
		local function nxt() ord = ord + 1 return ord end
		local function hdr(text)
			local l = acc(lab(sc, text, 11, FONTK, TXT, UDim2.new(), UDim2.new(1, 0, 0, 24)), "TextColor3")
			l.LayoutOrder = nxt()
			return l
		end
		local function note(text, h)
			local l = lab(sc, text, 10, FONT, DIM, UDim2.new(), UDim2.new(1, 0, 0, h or 28))
			l.TextWrapped = true
			l.TextYAlignment = Enum.TextYAlignment.Top
			l.LayoutOrder = nxt()
			return l
		end
		local function button(text, fn, isAcc)
			local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, Text = text, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = nxt() }, sc)
			corner(b, 10)
			if isAcc then
				acc(b, "BackgroundColor3")
				b.TextColor3 = INK
			end
			b.MouseButton1Click:Connect(function()
				click()
				fn()
			end)
			return b
		end
		local function stat(key)
			local l = lab(sc, "", 10, FONT, DIM, UDim2.new(), UDim2.new(1, 0, 0, 26))
			l.TextWrapped = true
			l.TextYAlignment = Enum.TextYAlignment.Top
			l.LayoutOrder = nxt()
			U.stat = U.stat or {}
			U.stat[key] = l
			return l
		end
		U.say = function(key, txt)
			local l = U.stat and U.stat[key]
			if l then l.Text = txt end
		end
		U.sync = syncAll

		switchRow(sc, nxt(), "Anti AFK", "afk", function(v) U.setAfk(v) end)
		switchRow(sc, nxt(), "Auto execute", "autoExec", function(v) U.autoApply() end)
		switchRow(sc, nxt(), "Notify when script users are in this server", "peerNote", function(v) end)
		note(U.selfLoader(game.PlaceId) and "The script runs again automatically after a server hop, once per teleport and only in the same game (not universal like the autoexec folder)." or "Auto execute needs a script source: set CONFIG.SELF_URL (raw link), or save this script file in the executor's workspace folder (name starting with script, or set CONFIG.SELF_FILE).", 40)

		hdr("INVISIBLE")
		-- ---------- INVISIBLE (R6 + R15), Infinite Yield method: clone the character, send the real body far into the sky then FREEZE it (parent = Lighting) ----------
		;(function()
			local Lighting2 = game:GetService("Lighting")
			local IV = { on = false, busy = false }
			local statL
			local function setStatus(t) if statL then statL.Text = t end end
			local function camTo(ch)
				local cam = workspace.CurrentCamera
				local h = ch and ch:FindFirstChildOfClass("Humanoid")
				if cam and h then
					cam.CameraType = Enum.CameraType.Custom
					cam.CameraSubject = h
				end
			end
			local function bounce(ch)
				local an = ch and ch:FindFirstChild("Animate")
				if an then an.Disabled = true task.wait() an.Disabled = false end
			end
			-- local clone made semi-transparent while invisible, so you know you're invisible (only visible to you)
			local function ghostApply()
				local cl = IV.clone
				if not cl then return end
				local tr = tonumber(state.ghostTr) or 0.5
				IV.orig = IV.orig or {}
				for _, d in ipairs(cl:GetDescendants()) do
					if d:IsA("BasePart") or d:IsA("Decal") then
						if d.Name ~= "HumanoidRootPart" then
							local o = IV.orig[d]
							if o == nil then o = d.Transparency IV.orig[d] = o end
							if o < 0.99 then
								local want = math.max(o, tr)
								if d.Transparency ~= want then d.Transparency = want end
							end
						end
					end
				end
			end
			local function off(kill)
				if not IV.on or IV.busy then return end
				IV.busy = true
				IV.on = false
				for _, c in ipairs(IV.conns or {}) do pcall(function() c:Disconnect() end) end
				IV.conns = {}
				local real, clone = IV.real, IV.clone
				local back = IV.cf
				local cr = clone and clone:FindFirstChild("HumanoidRootPart")
				if cr then back = cr.CFrame end
				IV.flag = true
				if real then
					if clone then
						for _, d in ipairs(clone:GetChildren()) do
							if d:IsA("Tool") then pcall(function() d.Parent = real end) end
						end
					end
					local rr = real:FindFirstChild("HumanoidRootPart")
					real.Parent = workspace
					if rr then
						rr.Anchored = false
						rr.CFrame = back
						rr.AssemblyLinearVelocity = Vector3.zero
					end
					player.Character = real
					camTo(real)
					pcall(bounce, real)
					if kill then local h = real:FindFirstChildOfClass("Humanoid") if h then h.Health = 0 end end
				end
				if clone then pcall(function() clone:Destroy() end) end
				IV.real, IV.clone, IV.orig = nil, nil, nil
				task.delay(0.5, function() IV.flag = false end)
				IV.busy = false
				setStatus("Visible")
				if U.invRefresh then U.invRefresh() end
			end
			local function on()
				if IV.on or IV.busy then return end
				local real = player.Character
				local h = real and real:FindFirstChildOfClass("Humanoid")
				local rr = h and (h.RootPart or real:FindFirstChild("HumanoidRootPart"))
				if not (real and h and rr) or h.Health <= 0 then setStatus("Character not ready") return end
				IV.busy = true
				IV.flag = true
				IV.cf = rr.CFrame
				real.Archivable = true
				local clone = real:Clone()
				if not clone then IV.busy = false IV.flag = false setStatus("Clone failed (Archivable blocked)") return end
				for _, d in ipairs(clone:GetChildren()) do
					if d:IsA("Tool") then pcall(function() d:Destroy() end) end -- Tool copy: scripts may be lost -> tool dead; the ORIGINAL Tool is what gets used later
				end
				clone.Parent = Lighting2
				-- 1) send the real body far up and wait so that position reaches the server first
				pcall(function() real:MoveTo(Vector3.new(IV.cf.X, (tonumber(state.invDist) or 20000000), IV.cf.Z)) end)
				rr.Anchored = true
				local cam = workspace.CurrentCamera
				if cam then cam.CameraType = Enum.CameraType.Scriptable end
				local t0 = os.clock()
				while os.clock() - t0 < 0.35 do
					rr.CFrame = CFrame.new(IV.cf.X, (tonumber(state.invDist) or 20000000), IV.cf.Z)
					RunService.Heartbeat:Wait()
				end
				-- 2) the real body is frozen (in Lighting there is no physics & no position updates), we play on the clone
				real.Parent = Lighting2
				clone.Parent = workspace
				local cr = clone:FindFirstChild("HumanoidRootPart")
				if cr then cr.CFrame = IV.cf end
				player.Character = clone
				for _, d in ipairs(real:GetChildren()) do -- tool being held: move the ORIGINAL instance (not the copy) to the clone
					if d:IsA("Tool") then pcall(function() d.Parent = clone end) end
				end
				camTo(clone)
				pcall(bounce, clone)
				IV.on, IV.real, IV.clone, IV.conns, IV.orig = true, real, clone, {}, {}
				pcall(ghostApply)
				do
					local acc = 0
					IV.conns[#IV.conns + 1] = RunService.Heartbeat:Connect(function(dt)
						acc += dt
						if acc >= 0.25 then acc = 0 pcall(ghostApply) end
					end)
				end
				local ch = clone:FindFirstChildOfClass("Humanoid")
				if ch then IV.conns[#IV.conns + 1] = ch.Died:Connect(function() off(true) end) end
				-- fell into the void / too low: become visible again (safe respawn)
				IV.conns[#IV.conns + 1] = RunService.Stepped:Connect(function()
					local c2 = IV.clone and IV.clone:FindFirstChild("HumanoidRootPart")
					if c2 and c2.Position.Y <= workspace.FallenPartsDestroyHeight + 5 then off(true) end
				end)
				IV.flag = false
				IV.busy = false
				setStatus("INVISIBLE to others (you still see yourself)")
				if U.invRefresh then U.invRefresh() end
			end
			function U.invisToggle() if IV.on then off(false) else task.spawn(on) end end
			function U.invisOn() return IV.on end
			bind(player.CharacterAdded, function(ch)
				if IV.flag or not IV.on then return end
				-- new character from outside (e.g. forced server respawn): reset state
				IV.on = false
				for _, c in ipairs(IV.conns or {}) do pcall(function() c:Disconnect() end) end
				IV.conns = {}
				if IV.clone and IV.clone ~= ch then pcall(function() IV.clone:Destroy() end) end
				if IV.real and IV.real ~= ch then pcall(function() IV.real:Destroy() end) end
				IV.real, IV.clone = nil, nil
				setStatus("Visible")
				if U.invRefresh then U.invRefresh() end
			end)
			switchRow(sc, nxt(), "Invisible (R6 / R15)", "invisOn", function(v)
				if v then task.spawn(function() on() if not IV.on then state.invisOn = false pcall(function() syncAll() end) end end) else off(false) end
			end)
			U.invRefresh = function() state.invisOn = IV.on pcall(function() syncAll() end) end
			sliderRow(sc, nxt(), "Ghost transparency while invisible", 0, 0.9, function() return tonumber(state.ghostTr) or 0.5 end, function(v) state.ghostTr = v saveSoon() end, function(v) return math.floor(v * 100 + 0.5) .. "%" end, sc)
			-- client-only invisible: only YOUR screen changes, other players still see you (does not hide you from anyone)
			do
				local CI = { orig = setmetatable({}, { __mode = "k" }) }
				local function ciApply()
					local ch = player.Character
					if not ch then return end
					local tr = math.clamp((tonumber(state.invPct) or 50) / 100, 0, 1)
					for _, d in ipairs(ch:GetDescendants()) do
						if (d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture")) and d.Name ~= "HumanoidRootPart" then
							if state.invClient then
								if CI.orig[d] == nil then CI.orig[d] = d.Transparency end
								local want = math.max(CI.orig[d], tr)
								if d.Transparency ~= want then d.Transparency = want end
							elseif CI.orig[d] ~= nil then
								d.Transparency = CI.orig[d]
								CI.orig[d] = nil
							end
						end
					end
				end
				task.spawn(function()
					while alive() do
						if state.invClient or next(CI.orig) then pcall(ciApply) end
						task.wait(0.2)
					end
				end)
				switchRow(sc, nxt(), "Client invisible (only you, others still see you)", "invClient", function() pcall(ciApply) end)
				sliderRow(sc, nxt(), "Client invisibility %", 0, 100, function() return tonumber(state.invPct) or 50 end, function(v) state.invPct = math.floor(v) saveSoon() end, function(v) return math.floor(v) .. "%" end)
				U.invClient = function(on) state.invClient = on saveSoon() pcall(ciApply) pcall(syncAll) end
			end
			sliderRow(sc, nxt(), "Hide distance for real invisible (studs)", 1000000, 100000000, function() return tonumber(state.invDist) or 20000000 end, function(v) state.invDist = math.floor(v / 100000 + 0.5) * 100000 saveSoon() end, function(v) return string.format("%.1fM", v / 1e6) end)
			do
				local v2Busy = false
				button("{i:ghost} Invisible v2 (run external script)", function()
					if v2Busy then return end
					v2Busy = true
					task.spawn(function()
						local ok, err = pcall(function()
							local src = __rvT1_1.get("https://pastebin.com/raw/3Rnd9rHf")
							local fn, cerr = loadstring(src)
							if not fn then error(cerr or "compile failed", 0) end
							fn()
						end)
						v2Busy = false
						setStatus(ok and "Invisible v2 executed" or ("Invisible v2 failed: " .. tostring(err):sub(1, 80)))
						if not ok then U.note("Invisible v2 failed: " .. tostring(err):sub(1, 80)) end
					end)
				end)
			end
			statL = stat("inv")
			note("Infinite-Yield style: your real body is sent far into the sky and frozen, you play a local copy. Others cannot see you. Turn off to return to the same spot. If a game kicks for position, turn off.", 40)
		end)()

		-- ===================== v4.10 UTILITY PACK: anti-kick, chat spy, instant prompt, anti-sit, AFK no-render, render distance, remote spy, mod warning =====================
		;(function()
			local Lighting3 = game:GetService("Lighting")
			local PPS = game:GetService("ProximityPromptService")
			local TCS = game:GetService("TextChatService")
			local ACCG = (C3 and C3(72, 214, 130)) or Color3.fromRGB(72, 214, 130)
			local nc = newcclosure or function(f) return f end
			local cc = checkcaller or function() return false end

			-- ---------- ANTI KICK ----------
			hdr("ANTI KICK  (default ON)")
			local AK = { n = 0, hooked = false, last = "" }
			local function akLog(reason)
				AK.n += 1
				AK.last = tostring(reason or "")
				U.note("Anti-kick blocked a kick" .. ((AK.last ~= "" and AK.last ~= "nil") and (": " .. AK.last:sub(1, 60)) or ""))
				if U.say then U.say("antikick", "Blocked " .. AK.n .. " kick attempt(s). Last: " .. ((AK.last ~= "" and AK.last ~= "nil") and AK.last:sub(1, 70) or "-")) end
			end
			local function installAK()
				if AK.hooked then return end
				AK.hooked = true
				if hookmetamethod and getnamecallmethod then
					pcall(function()
						local old
						old = hookmetamethod(game, "__namecall", nc(function(self, ...)
							if state.antiKick and not cc() then
								local m = getnamecallmethod()
								if type(m) == "string" then
									local ml = m:lower()
									if ml == "kick" and self == player then akLog((...)) return nil
									elseif ml == "shutdown" and self == game then akLog("game:Shutdown()") return nil end
								end
							end
							return old(self, ...)
						end))
					end)
				end
				if hookfunction then
					pcall(function()
						local oldK
						oldK = hookfunction(player.Kick, nc(function(self, ...)
							if state.antiKick and self == player and not cc() then akLog((...)) return nil end
							return oldK(self, ...)
						end))
					end)
					pcall(function()
						local oldS
						oldS = hookfunction(game.Shutdown, nc(function(self, ...)
							if state.antiKick and not cc() then akLog("Shutdown") return nil end
							return oldS(self, ...)
						end))
					end)
				end
			end
			local function rejoinSame()
				local TP = game:GetService("TeleportService")
				pcall(function()
					if #Players:GetPlayers() <= 1 then TP:Teleport(game.PlaceId, player)
					else TP:TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end
				end)
			end
			installAK()
			task.spawn(function()
				local okP, overlay = pcall(function() return game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 15):WaitForChild("promptOverlay", 15) end)
				if not okP or not overlay then return end
				local lastRj = 0
				overlay.ChildAdded:Connect(function(c)
					if c.Name == "ErrorPrompt" and state.antiKick and state.akRejoin and os.clock() - lastRj > 20 then
						lastRj = os.clock()
						U.note("Kicked anyway - rejoining this server...")
						task.delay(1.2, rejoinSame)
					end
				end)
			end)
			switchRow(sc, nxt(), "Anti kick (blocks Kick / Shutdown)", "antiKick", function(v) if v then installAK() end end)
			switchRow(sc, nxt(), "Auto-rejoin same server if a kick still gets through", "akRejoin")
			stat("antikick").Text = "Hooks active. Blocked 0 kick attempts."
			note("Blocks LocalPlayer:Kick() and game:Shutdown() (including hookfunction-style calls), and rejoins the same server if a server-side kick (e.g. a remote you cannot block) still disconnects you.", 52)

			-- ---------- CHAT SPY ----------
			hdr("CHAT LOG  (default ON)")
			local CS = { log = {}, seen = {} }
			if state.chatBubble == nil then state.chatBubble = true end
			local nativeBubble
			switchRow(sc, nxt(), "Chat log (every message your client receives)", "chatSpy")
			switchRow(sc, nxt(), "Bubble chat (show messages above the speaker, through walls)", "chatBubble", function(v) nativeBubble(v) end)
			local cpanel = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 150), BackgroundColor3 = SURF, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, LayoutOrder = nxt() }, sc)
			corner(cpanel, 10)
			mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, cpanel)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, cpanel)
			local cn = 0
			local function esc(t) return (tostring(t):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
			local TAGCOL = { PRIVATE = "#FFB84D", TEAM = "#6BE08A", PARTY = "#6BC4FF", SENSOR = "#FF6B6B" }
			local BUBCOL = { PRIVATE = Color3.fromRGB(255, 184, 77), TEAM = Color3.fromRGB(107, 224, 138), PARTY = Color3.fromRGB(107, 196, 255), SENSOR = Color3.fromRGB(255, 107, 107) }
			local nativeBub = false
			local bubN = 0
			nativeBubble = function(on)
				pcall(function()
					local cfg = TCS:FindFirstChildOfClass("BubbleChatConfiguration")
					if not cfg then
						-- legacy chat: same switch Infinite Yield uses
						local ChatSvc = game:GetService("Chat")
						pcall(function() ChatSvc.BubbleChatEnabled = on and true or false end)
						nativeBub = on and ChatSvc.BubbleChatEnabled == true or false
						return
					end
					if CS.bubOrig == nil then CS.bubOrig = cfg.Enabled end
					cfg.Enabled = on and true or CS.bubOrig
					nativeBub = on and cfg.Enabled or false
				end)
			end
			local function bubble(pl, text, tag, mine)
				if not state.chatBubble then return end
				if nativeBub and not tag then return end
				local head = pl.Character and pl.Character:FindFirstChild("Head")
				if not head then return end
				local gui = head:FindFirstChild("_rvbub")
				if not gui then
					gui = tagged("BillboardGui")
					gui.Name = "_rvbub"
					gui.Adornee = head
					gui.Size = UDim2.fromOffset(260, 170)
					gui.StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0)
					gui.AlwaysOnTop = true
					gui.MaxDistance = 1000
					gui.LightInfluence = 0
					local ll = Instance.new("UIListLayout")
					ll.SortOrder = Enum.SortOrder.LayoutOrder
					ll.VerticalAlignment = Enum.VerticalAlignment.Bottom
					ll.HorizontalAlignment = Enum.HorizontalAlignment.Center
					ll.Padding = UDim.new(0, 10)
					ll.Parent = gui
					gui.Parent = head
				end
				local kids = {}
				for _, k in ipairs(gui:GetChildren()) do if k:IsA("TextLabel") then kids[#kids + 1] = k end end
				if #kids >= 3 then kids[1]:Destroy() end
				bubN += 1
				if #text > 110 then text = text:sub(1, 107) .. "..." end
				local col = tag and BUBCOL[tag] or Color3.fromRGB(235, 238, 245)
				local l = Instance.new("TextLabel")
				l.AutomaticSize = Enum.AutomaticSize.XY
				l.Size = UDim2.fromOffset(0, 0)
				l.BackgroundColor3 = Color3.fromRGB(250, 250, 250)
				l.BackgroundTransparency = 0
				l.TextColor3 = Color3.fromRGB(57, 59, 61)
				l.Font = Enum.Font.GothamMedium
				l.TextSize = 16
				l.TextWrapped = true
				l.RichText = true
				l.Text = esc(text)
				l.LayoutOrder = bubN
				local pd = Instance.new("UIPadding")
				pd.PaddingLeft, pd.PaddingRight, pd.PaddingTop, pd.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 5), UDim.new(0, 5)
				pd.Parent = l
				local cr = Instance.new("UICorner")
				cr.CornerRadius = UDim.new(0, 12)
				cr.Parent = l
				local sk = Instance.new("UIStroke")
				sk.Color, sk.Thickness, sk.Transparency = Color3.fromRGB(0, 0, 0), 1, 0.88
				sk.Parent = l
				local tail = Instance.new("Frame")
				tail.Size, tail.AnchorPoint, tail.Position, tail.Rotation = UDim2.fromOffset(10, 10), Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 1, 0), 45
				tail.BackgroundColor3, tail.BorderSizePixel = Color3.fromRGB(250, 250, 250), 0
				tail.Parent = l
				local sz = Instance.new("UISizeConstraint")
				sz.MaxSize = Vector2.new(240, 90)
				sz.Parent = l
				l.Parent = gui
				task.delay(7, function()
					if not l.Parent then return end
					local ti = TweenInfo.new(0.5)
					pcall(function()
						game:GetService("TweenService"):Create(l, ti, { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
						game:GetService("TweenService"):Create(sk, ti, { Transparency = 1 }):Play()
					end)
					task.delay(0.55, function() if l.Parent then l:Destroy() end end)
				end)
			end
			local function hashy(s)
				local n = 0
				for _ in s:gmatch("#") do n += 1 end
				return n >= 3 and n >= #s * 0.12
			end
			CS.raw = {}
			local function chatPush(pl, msg, tag, to, orig, mine)
				local e = { t = os.date("%H:%M"), name = pl.DisplayName ~= pl.Name and (pl.DisplayName .. " @" .. pl.Name) or pl.Name, text = msg, tag = tag, to = to, orig = orig }
				CS.log[#CS.log + 1] = e
				if #CS.log > 150 then table.remove(CS.log, 1) end
				cn += 1
				local who = "<b>" .. esc(e.name) .. "</b>" .. (to and (' <font color="#8A94A6">\u{2192}</font> <b>' .. esc(to) .. "</b>") or "")
				local l = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, RichText = true, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Font = FONT, TextSize = 11, TextColor3 = TXT, LayoutOrder = cn,
					Text = '<font color="#8A94A6">' .. e.t .. "</font> " .. (tag and ('<font color="' .. (TAGCOL[tag] or "#FFB84D") .. '">[' .. tag .. "]</font> ") or "") .. who .. ": " .. esc(msg) .. (orig and (' <font color="#FF6B6B">[ORIGINAL: ' .. esc(orig) .. "]</font>") or "") }, cpanel)
				local kids = cpanel:GetChildren()
				local cnt = 0
				for _, k in ipairs(kids) do if k:IsA("TextLabel") then cnt += 1 end end
				if cnt > 80 then for _, k in ipairs(kids) do if k:IsA("TextLabel") then k:Destroy() break end end end
				task.defer(function() pcall(function() cpanel.CanvasPosition = Vector2.new(0, 1e6) end) end)
				pcall(bubble, pl, orig or msg, tag, mine)
				if U.onChat then pcall(U.onChat, e) end
			end
			-- chan = TextChannel (TextChatService); lchan = legacy chat channel name (e.g. "To Budi", "Team")
			local function onMsg(pl, msg, chan, lchan)
				if type(msg) ~= "string" or msg == "" or pl == nil then return end
				if state.chatBlockId and state.chatBlockId[string.format("%.0f", pl.UserId)] then return end
				local low = msg:lower()
				local tag, to, orig
				if low:match("^/w ") or low:match("^/whisper ") or low:match("^/msg ") or low:match("^/pm ") then tag = "PRIVATE"
				elseif low:match("^/t ") or low:match("^/team ") then tag = "TEAM"
				elseif low:match("^/p ") or low:match("^/party ") then tag = "PARTY" end
				if chan then
					local cn2 = tostring(chan.Name)
					if cn2:match("^RBXWhisper") then
						tag = "PRIVATE"
						pcall(function()
							for _, c in ipairs(chan:GetChildren()) do
								if c:IsA("TextSource") and c.UserId ~= pl.UserId then
									local o = Players:GetPlayerByUserId(c.UserId)
									to = o and (o.DisplayName ~= o.Name and (o.DisplayName .. " @" .. o.Name) or o.Name) or tostring(c.UserId)
								end
							end
						end)
					elseif cn2:match("^RBXTeam") then tag = "TEAM"
					elseif cn2 ~= "RBXGeneral" and cn2 ~= "RBXSystem" and not cn2:match("^RBXGeneral") then tag = tag or (cn2:gsub("^RBX", ""):upper())
					end
				end
				if lchan then
					local who = tostring(lchan):match("^To (.+)")
					if who then tag = "PRIVATE" to = who
					elseif lchan == "Team" then tag = "TEAM" end
				end
				-- the same message arrives from several hooks; compare it without the command part
				local bare = msg
				if not chan and not lchan then
					if tag == "PRIVATE" then bare = msg:gsub("^/%S+%s+%S+%s*", "")
					elseif tag then bare = msg:gsub("^/%S+%s*", "") end
				end
				local key = pl.UserId .. ":" .. bare
				if CS.seen[key] and os.clock() - CS.seen[key] < 1.5 then return end
				CS.seen[key] = os.clock()
				-- censorship: text reaching the client is already "####"; if Chatted happened to give the original text, show it alongside
				if hashy(msg) then
					tag = tag or "SENSOR"
					local r = CS.raw[pl.UserId]
					if r and os.clock() - r.t < 4 and r.text ~= msg and not hashy(r.text) then orig = r.text end
				else
					CS.raw[pl.UserId] = { text = msg, t = os.clock() }
				end
				local mine = pl == Players.LocalPlayer
				if chan or lchan then mine = true end
				if tag == "PRIVATE" and not chan and not lchan then
					-- plain "/w name text" seen through Chatted: find who it is for
					local tgt = low:match("^/w%s+(%S+)") or low:match("^/whisper%s+(%S+)") or low:match("^/msg%s+(%S+)") or low:match("^/pm%s+(%S+)")
					if tgt then
						for _, o in ipairs(Players:GetPlayers()) do
							if o.Name:lower():sub(1, #tgt) == tgt or o.DisplayName:lower():sub(1, #tgt) == tgt then
								to = to or (o.DisplayName ~= o.Name and (o.DisplayName .. " @" .. o.Name) or o.Name)
								if o == Players.LocalPlayer then mine = true end
								break
							end
						end
						msg = msg:gsub("^/%S+%s+%S+%s*", "")
						if msg == "" then return end
					end
				end
				if state.chatSpy or (U.afkOn and U.afkOn()) then chatPush(pl, msg, tag, to, orig, mine) end
			end
			-- with TextChatService, give the channel hook a head start: it knows whisper / team, Chatted does not
			local function hookPl(pl)
				pcall(function()
					bind(pl.Chatted, function(m)
						local modern = false
						pcall(function() modern = TCS.ChatVersion == Enum.ChatVersion.TextChatService end)
						if modern then task.delay(0.6, onMsg, pl, m) else onMsg(pl, m) end
					end)
				end)
			end
			for _, pl in ipairs(Players:GetPlayers()) do hookPl(pl) end
			bind(Players.PlayerAdded, hookPl)
			pcall(function()
				bind(TCS.MessageReceived, function(m)
					local src = m.TextSource
					local pl = src and Players:GetPlayerByUserId(src.UserId)
					if pl then onMsg(pl, m.Text, m.TextChannel) end
				end)
			end)
			-- all TextChatService channels (including whisper channels you follow)
			local function hookChan(ch)
				if not ch:IsA("TextChannel") then return end
				pcall(function()
					bind(ch.MessageReceived, function(m)
						local src = m.TextSource
						local pl = src and Players:GetPlayerByUserId(src.UserId)
						if pl then onMsg(pl, m.Text, ch) end
					end)
				end)
			end
			task.spawn(function()
				local tcs = TCS:FindFirstChild("TextChannels") or TCS:WaitForChild("TextChannels", 5)
				if not tcs then return end
				for _, ch in ipairs(tcs:GetChildren()) do hookChan(ch) end
				bind(tcs.ChildAdded, hookChan)
			end)
			-- legacy chat: OnMessageDoneFiltering carries the channel name ("To Budi", "Team")
			task.spawn(function()
				local rs = game:GetService("ReplicatedStorage")
				local f = rs:FindFirstChild("DefaultChatSystemChatEvents") or rs:WaitForChild("DefaultChatSystemChatEvents", 5)
				local ev = f and f:FindFirstChild("OnMessageDoneFiltering")
				if not (ev and ev:IsA("RemoteEvent")) then return end
				bind(ev.OnClientEvent, function(d)
					if type(d) ~= "table" or type(d.Message) ~= "string" then return end
					local pl = Players:FindFirstChild(tostring(d.FromSpeaker or ""))
					if pl then onMsg(pl, d.Message, nil, tostring(d.OriginalChannel or "")) end
				end)
			end)
			nativeBubble(state.chatBubble)
			do
				local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = nxt() }, sc)
				mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, r)
				local function half(t, fn)
					local b = mk("TextButton", { Size = UDim2.new(0.5, -3, 1, 0), BackgroundColor3 = SURF, Text = t, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, r)
					corner(b, 10)
					b.MouseButton1Click:Connect(function() click() fn() end)
				end
				half("Clear", function() for _, k in ipairs(cpanel:GetChildren()) do if k:IsA("TextLabel") then k:Destroy() end end CS.log = {} end)
				half("Copy log", function()
					local t = {}
					for _, e in ipairs(CS.log) do t[#t + 1] = "[" .. e.t .. "] " .. (e.tag and ("[" .. e.tag .. "] ") or "") .. e.name .. ": " .. e.text end
					pcall(function() if setclipboard then setclipboard(table.concat(t, "\n")) end end)
					U.note("Chat log copied")
				end)
			end

			-- ---------- INSTANT PROXIMITY PROMPT ----------
			hdr("INSTANT INTERACT")
			local IP = { orig = setmetatable({}, { __mode = "k" }), conns = {} }
			local function ipApply(pr)
				if not (typeof(pr) == "Instance" and pr:IsA("ProximityPrompt")) then return end
				if IP.orig[pr] == nil then IP.orig[pr] = pr.HoldDuration end
				if pr.HoldDuration ~= 0 then pr.HoldDuration = 0 end
			end
			local function ipSet(on)
				for _, c in ipairs(IP.conns) do pcall(function() c:Disconnect() end) end
				IP.conns = {}
				if on then
					task.spawn(function()
						local n = 0
						for _, d in ipairs(workspace:GetDescendants()) do
							if d:IsA("ProximityPrompt") then ipApply(d) end
							n += 1
							if n % 400 == 0 then task.wait() end
						end
					end)
					IP.conns[#IP.conns + 1] = PPS.PromptShown:Connect(ipApply)
					IP.conns[#IP.conns + 1] = workspace.DescendantAdded:Connect(function(d) if d:IsA("ProximityPrompt") then ipApply(d) end end)
				else
					for pr, o in pairs(IP.orig) do pcall(function() pr.HoldDuration = o end) end
				end
			end
			switchRow(sc, nxt(), "Instant ProximityPrompt (hold time = 0)", "instPP", function(v) ipSet(v) end)
			if state.instPP then ipSet(true) end
			button("Fire nearest prompt now", function()
				local _, _, root = nil, nil, player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if not root then return end
				local best, bd
				for _, d in ipairs(workspace:GetDescendants()) do
					if d:IsA("ProximityPrompt") and d.Enabled then
						local par = d.Parent
						local pos = par and (par:IsA("BasePart") and par.Position or (par:IsA("Attachment") and par.WorldPosition))
						if pos then
							local dist = (pos - root.Position).Magnitude
							if not bd or dist < bd then best, bd = d, dist end
						end
					end
				end
				if not best then U.note("No prompt found") return end
				ipApply(best)
				if fireproximityprompt then pcall(fireproximityprompt, best) else pcall(function() best:InputHoldBegin() task.wait(0.05) best:InputHoldEnd() end) end
				U.note("Fired: " .. best.ActionText .. " (" .. math.floor(bd) .. " studs)")
			end)
			U.ppInstant = function(on) state.instPP = on ipSet(on) saveSoon() pcall(syncAll) end
			-- v4.27: AUTO PROXIMITY (fires every enabled prompt within a distance) + PROMPT ESP (label on every prompt within a distance)
			do
				hdr("AUTO PROXIMITY + ESP")
				state.autoPP = state.autoPP == true
				state.ppEsp = state.ppEsp == true
				state.autoPPDist = math.clamp(tonumber(state.autoPPDist) or 12, 0, 2000)
				state.ppEspDist = math.clamp(tonumber(state.ppEspDist) or 150, 0, 5000)
				local PP = { list = {}, set = {}, esp = {}, last = setmetatable({}, { __mode = "k" }), scanned = false }
				local function ppAdd(d)
					if d:IsA("ProximityPrompt") and not PP.set[d] then PP.set[d] = true PP.list[#PP.list + 1] = d end
				end
				local function ppScan()
					if PP.scanned then return end
					PP.scanned = true
					task.spawn(function()
						local n = 0
						for _, d in ipairs(workspace:GetDescendants()) do
							ppAdd(d)
							n += 1
							if n % 400 == 0 then task.wait() end
						end
					end)
					bind(workspace.DescendantAdded, ppAdd)
				end
				local function ppPos(d)
					local par = d.Parent
					if not par then return nil end
					if par:IsA("BasePart") then return par.Position end
					if par:IsA("Attachment") then return par.WorldPosition end
					if par:IsA("Model") then local ok, cf = pcall(function() return par:GetPivot() end) return ok and cf.Position or nil end
					return nil
				end
				local function espDrop(d)
					local g = PP.esp[d]
					if g then pcall(function() g.gui:Destroy() end) PP.esp[d] = nil end
				end
				local function ppAccent(d)
					return (d.HoldDuration or 0) > 0 and Color3.fromRGB(255, 184, 77) or Color3.fromRGB(94, 234, 212)
				end
				local function ppFire(pr)
					if fireproximityprompt then pcall(fireproximityprompt, pr) else pcall(function() pr:InputHoldBegin() task.wait((pr.HoldDuration or 0) + 0.05) pr:InputHoldEnd() end) end
				end
				-- ---- prompt helpers: name, ignore list, robust fire ----
				local function ppHolder(d)
					local par = d.Parent
					if par and par:IsA("Attachment") then par = par.Parent end
					return par
				end
				local function ppNameOf(d)
					if d.ObjectText ~= "" then return d.ObjectText end
					local o = ppHolder(d)
					if o and o.Name ~= "" then return o.Name end
					return d.ActionText ~= "" and d.ActionText or "Prompt"
				end
				local function ppToks()
					local out = {}
					for t in tostring(state.ppIgnore or ""):gmatch("[^,\n]+") do
						local t2 = t:gsub("^%s+", ""):gsub("%s+$", ""):lower()
						if t2 ~= "" then out[#out + 1] = t2 end
					end
					return out
				end
				local function ppIgnored(d)
					local toks = ppToks()
					if #toks == 0 then return false end
					local o = ppHolder(d)
					local hay = { tostring(d.ObjectText):lower(), tostring(d.ActionText):lower(), tostring(d.Name):lower(), o and o.Name:lower() or "", (o and o.Parent and o.Parent ~= workspace) and o.Parent.Name:lower() or "" }
					for _, t in ipairs(toks) do
						for _, h in ipairs(hay) do
							if h ~= "" and h:find(t, 1, true) then return true end
						end
					end
					return false
				end
				__rvT1_1.ppIgnored = ppIgnored
				local function ignHas(tok)
					tok = tok:lower()
					for _, t in ipairs(ppToks()) do if t == tok then return true end end
					return false
				end
				local function ignAdd(txt)
					local changed = false
					for piece in tostring(txt or ""):gmatch("[^,\n]+") do
						local tok = piece:gsub("^%s+", ""):gsub("%s+$", "")
						if tok ~= "" and not ignHas(tok) then
							state.ppIgnore = (state.ppIgnore ~= "" and state.ppIgnore .. "," or "") .. tok
							changed = true
						end
					end
					if changed then
						saveSoon()
						if U.ppIgnUpd then pcall(U.ppIgnUpd) end
					end
				end
				local function ignDel(tok)
					local keep = {}
					for _, t in ipairs(ppToks()) do if t ~= tok:lower() then keep[#keep + 1] = t end end
					state.ppIgnore = table.concat(keep, ",")
					saveSoon()
					if U.ppIgnUpd then pcall(U.ppIgnUpd) end
				end
				-- fire even when the executor checks distance / line of sight / hold time
				local orig = setmetatable({}, { __mode = "k" })
				local function ppFire(pr)
					local o = orig[pr]
					if not o then
						o = { pr.MaxActivationDistance, pr.RequiresLineOfSight, pr.HoldDuration, 0 }
						orig[pr] = o
					end
					o[4] += 1
					local mine = o[4]
					pcall(function() pr.MaxActivationDistance = 1e5 pr.RequiresLineOfSight = false pr.HoldDuration = 0 end)
					local ok
					if fireproximityprompt then
						ok = pcall(fireproximityprompt, pr)
					else
						ok = pcall(function() pr:InputHoldBegin() task.wait(0.05) pr:InputHoldEnd() end)
					end
					task.delay(0.3, function()
						if o[4] ~= mine then return end
						orig[pr] = nil
						pcall(function() pr.MaxActivationDistance = o[1] pr.RequiresLineOfSight = o[2] pr.HoldDuration = o[3] end)
					end)
					return ok
				end
				__rvT1_1.ppFireR = ppFire
				local function ppReal(d)
					local o = orig[d]
					return o and o[1] or d.MaxActivationDistance, o and o[3] or d.HoldDuration
				end
				-- Take: same shot as auto, repeated; far prompts get a short hop there and back
				local taking = false
				local function ppTake(d)
					if taking or not d.Parent then return end
					taking = true
					task.spawn(function()
						local nm = ppNameOf(d)
						local back, root
						local ok, err = pcall(function()
							local ch = player.Character
							root = ch and ch:FindFirstChild("HumanoidRootPart")
							local pos = ppPos(d)
							if state.ppHop and root and pos and (pos - root.Position).Magnitude > math.max(ppReal(d) - 1, 4) then
								back = root.CFrame
								local hum = ch:FindFirstChildOfClass("Humanoid")
								if hum then hum.Sit = false end
								root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
								root.AssemblyLinearVelocity = Vector3.zero
								task.wait(0.3)
							end
							for i = 1, 3 do
								if not (d.Parent and d.Enabled) then break end
								ppFire(d)
								task.wait(0.25)
							end
						end)
						if back and root and root.Parent then
							root.CFrame = back
							root.AssemblyLinearVelocity = Vector3.zero
						end
						taking = false
						local gone = not d.Parent or not d.Enabled
						pcall(function()
							if not U.toast then return end
							if not ok then U.toast("Prompt", "Failed: " .. tostring(err), "bad")
							else U.toast("Prompt", (gone and "Taken: " or "Fired: ") .. nm, "good") end
						end)
					end)
				end
				function __rvT1_1.ppEspUpdate(e, d, dist)
					if not e then return end
					local nm = ppNameOf(d)
					if e.t1.Text ~= nm then e.t1.Text = nm end
					local act = d.ActionText ~= "" and d.ActionText or "Interact"
					local _, hold = ppReal(d)
					local sub = act .. "  \u{b7}  " .. math.floor(dist) .. " studs"
					if (hold or 0) > 0 then sub = sub .. "  \u{b7}  hold " .. string.format("%.1f", hold) .. "s" end
					if e.t2.Text ~= sub then e.t2.Text = sub end
					local ig = ppIgnored(d)
					local c = ig and Color3.fromRGB(150, 156, 170) or ppAccent(d)
					if e.col ~= c then
						e.col = c
						if e.hl then e.hl.FillColor, e.hl.OutlineColor = c, Color3.new(1, 1, 1) end
						e.sTake.Color = c
						e.iTake(c)
						e.t1.TextColor3 = ig and Color3.fromRGB(170, 176, 190) or Color3.new(1, 1, 1)
					end
					if e.ig ~= ig then
						e.ig = ig
						e.bIgn.BackgroundColor3 = ig and Color3.fromRGB(255, 184, 77) or Color3.fromRGB(14, 17, 24)
						e.sIgn.Color = ig and Color3.fromRGB(255, 184, 77) or Color3.fromRGB(255, 122, 110)
					end
				end
				local function espMake(d)
					local ad = ppHolder(d)
					if not ad then return nil end
					local bbAd = d.Parent
					if not (bbAd:IsA("Attachment") or bbAd:IsA("BasePart")) then
						bbAd = ad:IsA("BasePart") and ad or (ad:IsA("Model") and (ad.PrimaryPart or ad:FindFirstChildWhichIsA("BasePart", true))) or nil
					end
					if not bbAd then return nil end
					local g = tagged("BillboardGui")
					g.Name = "rvPPesp"
					g.AlwaysOnTop = true
					g.Active = true
					g.LightInfluence = 0
					g.Size = UDim2.fromOffset(190, 72)
					g.StudsOffset = Vector3.new(0, 2.4, 0)
					g.ResetOnSpawn = false
					g.Adornee = bbAd
					local WH = Color3.new(1, 1, 1)
					local t1 = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Font = FONTB, TextSize = 15, TextColor3 = WH, TextTruncate = Enum.TextTruncate.AtEnd, Text = "", ZIndex = 2 }, g)
					mk("UIStroke", { Thickness = 1.6, Color = Color3.new(0, 0, 0), Transparency = 0.3 }, t1)
					local t2 = mk("TextLabel", { Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = Color3.fromRGB(200, 206, 220), TextTruncate = Enum.TextTruncate.AtEnd, Text = "", ZIndex = 2 }, g)
					mk("UIStroke", { Thickness = 1.2, Color = Color3.new(0, 0, 0), Transparency = 0.35 }, t2)
					local row = mk("Frame", { Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, ZIndex = 2 }, g)
					mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 10), VerticalAlignment = Enum.VerticalAlignment.Center }, row)
					local function chip(ring)
						local b = mk("TextButton", { Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Color3.fromRGB(14, 17, 24), BackgroundTransparency = 0.12, Text = "", AutoButtonColor = false, ZIndex = 3 }, row)
						corner(b, 12)
						local st = mk("UIStroke", { Thickness = 1.6, Color = ring, Transparency = 0.1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
						mk("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 176, 196)) }, b)
						return b, st
					end
					local bTake, sTake = chip(ppAccent(d))
					local bIgn, sIgn = chip(Color3.fromRGB(255, 122, 110))
					-- hand icon for take
					local iTake
					if U.mkIcon then
						local ic = U.mkIcon(bTake, "hand", 18, ppAccent(d), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 4 })
						for _, x in ipairs(ic:GetDescendants()) do if x:IsA("GuiObject") then x.ZIndex = 4 end end
						iTake = function(c)
							if ic:IsA("ImageLabel") then ic.ImageColor3 = c return end
							for _, x in ipairs(ic:GetDescendants()) do if x:IsA("Frame") then x.BackgroundColor3 = c end end
						end
					else
						bTake.Text, bTake.Font, bTake.TextSize, bTake.TextColor3 = "Take", FONTB, 10, ppAccent(d)
						iTake = function(c) bTake.TextColor3 = c end
					end
					local ig = mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = "rbxassetid://109685306480139", ZIndex = 4 }, bIgn)
					task.delay(4, function()
						if ig.Parent and not ig.IsLoaded then ig.Image = "rbxthumb://type=Asset&id=109685306480139&w=150&h=150" end
					end)
					local hl
					if state.ppEspHl ~= false then
						hl = tagged("Highlight")
						hl.Name = "rvPPhl"
						hl.Adornee = ad
						hl.FillTransparency = 0.72
						hl.OutlineTransparency = 0.05
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.Parent = g
					end
					bTake.Activated:Connect(function()
						pcall(click)
						bTake.BackgroundColor3 = Color3.new(1, 1, 1)
						task.delay(0.15, function() if bTake.Parent then bTake.BackgroundColor3 = Color3.fromRGB(14, 17, 24) end end)
						ppTake(d)
					end)
					bIgn.Activated:Connect(function()
						pcall(click)
						local nm = ppNameOf(d)
						if ignHas(nm) then ignDel(nm) else ignAdd(nm) end
					end)
					g.Parent = player:FindFirstChildOfClass("PlayerGui") or workspace
					PP.esp[d] = { gui = g, hl = hl, t1 = t1, t2 = t2, bTake = bTake, bIgn = bIgn, sTake = sTake, sIgn = sIgn, iTake = iTake }
					return PP.esp[d]
				end
				function U.ppEspSet(on)
					state.ppEsp = on and true or false
					if state.ppEsp then ppScan() end
					saveSoon()
					if U.syncAll then U.syncAll() end
				end
				state.ppIgnore = tostring(state.ppIgnore or "")
				if state.ppEspHl == nil then state.ppEspHl = true end
				state.autoPPMin = math.clamp(tonumber(state.autoPPMin) or 0, 0, 500)
				if state.ppHop == nil then state.ppHop = true end
				switchRow(sc, nxt(), "Auto proximity (fire prompts near you)", "autoPP", function(v) if v then ppScan() end end)
				sliderRow(sc, nxt(), "Auto proximity max distance (studs)", 0, 2000, function() return state.autoPPDist end, function(v) state.autoPPDist = math.floor(v + 0.5) saveSoon() end, function(v) return v < 0.5 and "unlimited" or (math.floor(v + 0.5) .. " studs") end, sc)
				sliderRow(sc, nxt(), "Ignore distance (skip prompts closer than)", 0, 500, function() return state.autoPPMin end, function(v) state.autoPPMin = math.floor(v + 0.5) saveSoon() end, function(v) return v < 0.5 and "off" or (math.floor(v + 0.5) .. " studs") end, sc)
				switchRow(sc, nxt(), "Prompt ESP (highlight + name)", "ppEsp", function(v) if v then ppScan() end end)
				switchRow(sc, nxt(), "ESP highlight", "ppEspHl", function() for d in pairs(PP.esp) do espDrop(d) end end)
				sliderRow(sc, nxt(), "ESP distance (studs)", 0, 5000, function() return state.ppEspDist end, function(v) state.ppEspDist = math.floor(v / 10 + 0.5) * 10 saveSoon() end, function(v) return v < 0.5 and "unlimited" or (math.floor(v + 0.5) .. " studs") end, sc)
				switchRow(sc, nxt(), "Take: hop to far prompts and back", "ppHop", function() end)
				-- ignore list (auto only): type a name or tap Ignore on an ESP label
				local ignBox = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nxt() }, sc)
				mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, ignBox)
				local addRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, LayoutOrder = 0 }, ignBox)
				corner(addRow, 10)
				local tb = mk("TextBox", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -84, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Type a name to ignore (auto only)", PlaceholderColor3 = DIM, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, addRow)
				local addB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = "ADD", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, addRow)
				corner(addB, 8)
				local listF = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1 }, ignBox)
				mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, listF)
				local function renderIgn()
					for _, c in ipairs(listF:GetChildren()) do
						if c:IsA("Frame") then c:Destroy() end
					end
					for i, t in ipairs(ppToks()) do
						local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = SURF, LayoutOrder = i }, listF)
						corner(r, 9)
						lab(r, t, 11, FONT, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -44, 1, 0))
						local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.fromOffset(24, 18), BackgroundColor3 = SURF2, Text = "X", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, r)
						corner(xb, 7)
						xb.MouseButton1Click:Connect(function() click() ignDel(t) end)
					end
				end
				U.ppIgnUpd = renderIgn
				renderIgn()
				local function addFromBox()
					local v = tb.Text
					tb.Text = ""
					if v and v:gsub("%s", "") ~= "" then ignAdd(v) end
				end
				addB.MouseButton1Click:Connect(function() click() addFromBox() end)
				tb.FocusLost:Connect(function(enter) if enter then addFromBox() end end)
				note("Auto proximity fires each enabled prompt once per second while it is farther than the ignore distance and inside the max distance. Names on the ignore list are skipped by auto only; the Take button on an ESP label still works. Distance 0 means unlimited. Most games check distance on the server, so far prompts need the Take hop. Prompts the map has not streamed to you cannot be shown.", 68)
				if state.autoPP or state.ppEsp then ppScan() end
				task.spawn(function()
					while alive() do
						task.wait(0.2)
						local on1, on2 = state.autoPP, state.ppEsp
						if not on2 and next(PP.esp) then for d in pairs(PP.esp) do espDrop(d) end end
						if (on1 or on2) and PP.scanned then
							local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
							if root then
								local rp = root.Position
								local now = os.clock()
								local near = {}
								for i = #PP.list, 1, -1 do
									local d = PP.list[i]
									if not d.Parent then
										PP.set[d] = nil
										table.remove(PP.list, i)
										espDrop(d)
									else
										local pos = ppPos(d)
										local dist = pos and (pos - rp).Magnitude
										if dist and d.Enabled then
											if on1 and (state.autoPPDist == 0 or dist <= state.autoPPDist) and dist > (state.autoPPMin or 0) and now - (PP.last[d] or 0) > 1 and not __rvT1_1.ppIgnored(d) then
												PP.last[d] = now
												__rvT1_1.ppFireR(d)
											end
											if on2 and (state.ppEspDist == 0 or dist <= state.ppEspDist) then
												near[#near + 1] = { d, dist }
											else
												espDrop(d)
											end
										else
											espDrop(d)
										end
									end
								end
								table.sort(near, function(a, b) return a[2] < b[2] end)
								for i, n in ipairs(near) do
									if i <= 60 then
										local e = PP.esp[n[1]] or espMake(n[1])
										__rvT1_1.ppEspUpdate(e, n[1], n[2])
									else
										espDrop(n[1])
									end
								end
							end
						end
					end
					for d in pairs(PP.esp) do espDrop(d) end
				end)
			end

			-- ---------- ANTI SIT ----------
			hdr("ANTI SIT")
			local AS = { count = 0, last = 0, cd = 0 }
			local function applyAS(hum)
				hum = hum or (player.Character and player.Character:FindFirstChildOfClass("Humanoid"))
				if hum then pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Seated, not state.antiSit) if state.antiSit and hum.Sit then hum.Sit = false hum.Jump = true end end) end
			end
			local function asChar(ch)
				local hum = ch:WaitForChild("Humanoid", 10)
				if not hum then return end
				applyAS(hum)
				bind(hum.Seated, function(active)
					if not active then return end
					local t = os.clock()
					if state.antiSit then task.defer(function() pcall(function() hum.Sit = false hum.Jump = true end) end) end
					if t - AS.last <= 3 then AS.count += 1 else AS.count = 1 end
					AS.last = t
					if AS.count >= 5 and not state.antiSit and t > AS.cd then
						AS.cd, AS.count = t + 30, 0
						U.prompt("Anti Sit", "You were seated 5 times in a row (each within 3 seconds). Turn on Anti Sit?", function() state.antiSit = true saveSoon() applyAS() pcall(syncAll) end, nil, 14)
					end
				end)
			end
			if player.Character then task.spawn(asChar, player.Character) end
			bind(player.CharacterAdded, function(ch) task.spawn(asChar, ch) end)
			switchRow(sc, nxt(), "Anti sit (cannot be forced to sit)", "antiSit", function() applyAS() end)
			note("A notice appears only if you get seated 5 times in a row, each within 3 seconds of the last one.", 28)
			U.antiSit = function(on) state.antiSit = on saveSoon() applyAS() pcall(syncAll) end

			-- ---------- AFK MODE (3D rendering off) ----------
			hdr("AFK MODE  (3D rendering off)")
			local AF = { on = false, t0 = 0 }
			local ov = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(5, 6, 9), Visible = false, ZIndex = 800, Active = true }, gui)
			mk("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(14, 10, 20), Color3.fromRGB(4, 5, 8)) }, ov)
			local afkT = lab(ov, "AFK", 54, FONTK, TXT, UDim2.new(0.5, -200, 0, 28), UDim2.fromOffset(400, 60), Enum.TextXAlignment.Center)
			afkT.ZIndex = 801
			local afkClock = lab(ov, "00:00:00", 34, FONTK, ACCG, UDim2.new(0.5, -200, 0, 88), UDim2.fromOffset(400, 42), Enum.TextXAlignment.Center)
			afkClock.ZIndex = 801
			local afkSub = lab(ov, "3D rendering is off - nothing is drawn, only this screen. Anti-idle stays active.", 11, FONT, DIM, UDim2.new(0.5, -240, 0, 132), UDim2.fromOffset(480, 20), Enum.TextXAlignment.Center)
			afkSub.ZIndex = 801
			local feed = mk("ScrollingFrame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 162), Size = UDim2.new(0.9, 0, 1, -270), BackgroundColor3 = Color3.fromRGB(14, 15, 22), BackgroundTransparency = 0.2, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 801 }, ov)
			corner(feed, 12)
			feed.Size = UDim2.new(0.9, 0, 1, -270)
			mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, feed)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, feed)
			local fl = 0
			local function feedAdd(e)
				fl += 1
				local l = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, RichText = true, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Font = FONT, TextSize = 13, TextColor3 = TXT, LayoutOrder = fl, ZIndex = 802,
					Text = '<font color="#8A94A6">' .. e.t .. "</font> " .. (e.tag and ('<font color="#FFB84D">[' .. e.tag .. "]</font> ") or "") .. "<b>" .. esc(e.name) .. "</b>: " .. esc(e.text) }, feed)
				local n = 0
				for _, k in ipairs(feed:GetChildren()) do if k:IsA("TextLabel") then n += 1 end end
				if n > 60 then for _, k in ipairs(feed:GetChildren()) do if k:IsA("TextLabel") then k:Destroy() break end end end
				task.defer(function() pcall(function() feed.CanvasPosition = Vector2.new(0, 1e6) end) end)
			end
			local prevOn
			U.onChat = function(e) if AF.on then feedAdd(e) end end
			local backB = mk("TextButton", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -28), Size = UDim2.fromOffset(240, 46), BackgroundColor3 = ACCG, Text = "BACK  (stop AFK)", Font = FONTK, TextSize = 16, TextColor3 = INK, AutoButtonColor = false, ZIndex = 803 }, ov)
			corner(backB, 23)
			local prevCap
			local function afkMode(on)
				if on == AF.on then return end
				AF.on = on
				if on then
					AF.t0 = os.clock()
					prevOn = state.afk
					U.setAfk(true)
					for _, k in ipairs(feed:GetChildren()) do if k:IsA("TextLabel") then k:Destroy() end end
					for i = math.max(1, #CS.log - 14), #CS.log do feedAdd(CS.log[i]) end
					ov.Visible = true
					pcall(function() RunService:Set3dRenderingEnabled(false) end)
					pcall(function() if getfpscap and setfpscap then prevCap = getfpscap() setfpscap(20) end end)
					task.spawn(function()
						while AF.on and alive() do
							local s = math.floor(os.clock() - AF.t0)
							afkClock.Text = string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
							task.wait(0.5)
						end
					end)
				else
					pcall(function() RunService:Set3dRenderingEnabled(true) end)
					pcall(function() if setfpscap and prevCap then setfpscap(prevCap) end end)
					ov.Visible = false
					if prevOn == false then U.setAfk(false) end
				end
				state.afkOn = on
				pcall(syncAll)
			end
			backB.MouseButton1Click:Connect(function() click() afkMode(false) end)
			U.afkMode = afkMode
			U.afkOn = function() return AF.on end
			task.spawn(function() while alive() do task.wait(1) end if AF.on then pcall(function() RunService:Set3dRenderingEnabled(true) end) end end)
			switchRow(sc, nxt(), "AFK mode (no 3D rendering, chat still visible)", "afkOn", function(v) afkMode(v) end)
			note("Turns 3D rendering off (almost zero GPU use). The screen shows only the AFK timer and live player chat, and BACK returns instantly. Anti-idle is switched on automatically.", 40)

			-- ---------- RENDER DISTANCE ----------
			hdr("RENDER DISTANCE")
			local RD = {}
			local function rdApply()
				local atm = Lighting3:FindFirstChildOfClass("Atmosphere")
				if state.renderOn then
					if not RD.saved then RD.saved = { fe = Lighting3.FogEnd, fs = Lighting3.FogStart, dn = atm and atm.Density, hz = atm and atm.Haze } end
					local d = tonumber(state.renderDist) or 0
					local inf = d <= 0
					Lighting3.FogEnd = inf and 1e9 or d
					Lighting3.FogStart = inf and 1e9 or d * 0.85
					if atm and inf then atm.Density, atm.Haze = 0, 0 end
					pcall(function() sethiddenproperty(workspace, "StreamingTargetRadius", inf and 100000 or d) end)
					pcall(function() sethiddenproperty(workspace, "StreamingMinRadius", inf and 100000 or math.min(d, 1024)) end)
				elseif RD.saved then
					Lighting3.FogEnd, Lighting3.FogStart = RD.saved.fe, RD.saved.fs
					if atm and RD.saved.dn then atm.Density, atm.Haze = RD.saved.dn, RD.saved.hz end
					RD.saved = nil
				end
			end
			switchRow(sc, nxt(), "Render distance override", "renderOn", function() rdApply() end)
			sliderRow(sc, nxt(), "Render distance (0 = infinite)", 0, 5000, function() return tonumber(state.renderDist) or 0 end, function(v) state.renderDist = math.floor(v / 10 + 0.5) * 10 saveSoon() rdApply() end, function(v) return v <= 0 and "inf" or (math.floor(v) .. " studs") end)
			note("Removes fog / haze and raises the streaming radius so far objects stay visible (infinite), or sets a custom fog distance. Streaming radius is controlled by the server in some games, so very far parts may still not exist on your client.", 52)
			task.spawn(function() while alive() do task.wait(4) if state.renderOn then pcall(rdApply) end end end)
			if state.renderOn then pcall(rdApply) end

			-- ---------- REMOTE SPY (all remotes + prompts, newest first, fire directly) ----------
			hdr("REMOTE SPY  (auto-detects everything)")
			local RSP = { by = {}, list = {}, dirty = true, firing = false }
			local function pathOf(inst)
				local parts, cur = {}, inst
				while cur and cur ~= game do
					parts[#parts + 1] = cur
					cur = cur.Parent
				end
				local out = "game"
				for i = #parts, 1, -1 do
					local o = parts[i]
					if i == #parts then
						local okS = pcall(function() game:GetService(o.ClassName) end)
						out = (o.Parent == game and pcall(function() return game:GetService(o.Name) end)) and ('game:GetService("' .. o.Name .. '")') or ('game["' .. o.Name .. '"]')
					else out = out .. '["' .. o.Name .. '"]' end
				end
				return out
			end
			local function ser(v, d)
				d = d or 0
				local t = typeof(v)
				if t == "string" then return string.format("%q", v)
				elseif t == "number" or t == "boolean" or t == "nil" then return tostring(v)
				elseif t == "Instance" then return pathOf(v)
				elseif t == "Vector3" then return string.format("Vector3.new(%g, %g, %g)", v.X, v.Y, v.Z)
				elseif t == "Vector2" then return string.format("Vector2.new(%g, %g)", v.X, v.Y)
				elseif t == "CFrame" then return "CFrame.new(" .. table.concat({ v:GetComponents() }, ", ") .. ")"
				elseif t == "Color3" then return string.format("Color3.new(%g, %g, %g)", v.R, v.G, v.B)
				elseif t == "EnumItem" then return tostring(v)
				elseif t == "table" then
					if d > 3 then return "{...}" end
					local o, n = {}, 0
					for k, x in pairs(v) do
						n += 1
						if n > 12 then o[#o + 1] = "..." break end
						o[#o + 1] = (type(k) == "string" and ("[" .. string.format("%q", k) .. "] = ") or (type(k) == "number" and "" or ("[" .. tostring(k) .. "] = "))) .. ser(x, d + 1)
					end
					return "{" .. table.concat(o, ", ") .. "}"
				end
				return "nil --[[" .. t .. "]]"
			end
			local function argStr(a)
				local o = {}
				for i = 1, math.min(a.n or #a, 8) do o[i] = ser(a[i]) end
				return table.concat(o, ", ")
			end
			local function entryFor(inst, kind)
				local e = RSP.by[inst]
				if not e then
					e = { inst = inst, kind = kind, name = inst.Name, args = { n = 0 }, t = 0, n = 0 }
					RSP.by[inst] = e
					RSP.list[#RSP.list + 1] = e
				end
				return e
			end
			local function track(d)
				if d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent") then entryFor(d, "Event")
				elseif d:IsA("RemoteFunction") then entryFor(d, "Function")
				elseif d:IsA("ProximityPrompt") then entryFor(d, "Prompt")
				elseif d:IsA("ClickDetector") then entryFor(d, "Click") end
			end
			task.spawn(function()
				local n = 0
				for _, d in ipairs(game:GetDescendants()) do
					pcall(track, d)
					n += 1
					if n % 500 == 0 then task.wait() end
				end
				RSP.dirty = true
			end)
			bind(game.DescendantAdded, function(d) pcall(track, d) RSP.dirty = true end)
			local function record(inst, kind, args)
				local e = entryFor(inst, kind)
				e.args, e.t, e.n = args, os.clock(), e.n + 1
				RSP.dirty = true
			end
			if hookmetamethod and getnamecallmethod then
				pcall(function()
					local old
					old = hookmetamethod(game, "__namecall", nc(function(self, ...)
						if state.spyAuto and not RSP.firing then
							local m = getnamecallmethod()
							if (m == "FireServer" or m == "InvokeServer") and typeof(self) == "Instance" and not cc() then
								local a = table.pack(...)
								task.defer(function() pcall(record, self, m == "FireServer" and "Event" or "Function", a) end)
							end
						end
						return old(self, ...)
					end))
				end)
			end
			pcall(function() bind(PPS.PromptTriggered, function(pr, who) if who == player then record(pr, "Prompt", { n = 0 }) end end) end)
			switchRow(sc, nxt(), "Remote spy (records every FireServer / InvokeServer / prompt)", "spyAuto")
			local sq = mk("TextBox", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search remote / prompt...", PlaceholderColor3 = DIM, Font = FONT, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false, LayoutOrder = nxt() }, sc)
			corner(sq, 10)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, sq)
			local rpanel = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 260), BackgroundColor3 = SURF, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, LayoutOrder = nxt() }, sc)
			corner(rpanel, 10)
			mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, rpanel)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, rpanel)
			local function fireEntry(e)
				local inst = e.inst
				if not inst or not inst.Parent then U.note("Gone from the game") return end
				RSP.firing = true
				if e.kind == "Event" then pcall(function() inst:FireServer(table.unpack(e.args, 1, e.args.n or #e.args)) end)
				elseif e.kind == "Function" then task.spawn(function() pcall(function() inst:InvokeServer(table.unpack(e.args, 1, e.args.n or #e.args)) end) end)
				elseif e.kind == "Prompt" then
					if fireproximityprompt then pcall(fireproximityprompt, inst) else pcall(function() inst:InputHoldBegin() task.wait((inst.HoldDuration or 0) + 0.05) inst:InputHoldEnd() end) end
				elseif e.kind == "Click" then if fireclickdetector then pcall(fireclickdetector, inst) end end
				task.delay(0.15, function() RSP.firing = false end)
				e.fired = os.clock()
				U.note("Fired " .. e.name)
			end
			local function copyEntry(e)
				local code
				if e.kind == "Event" then code = pathOf(e.inst) .. ":FireServer(" .. argStr(e.args) .. ")"
				elseif e.kind == "Function" then code = pathOf(e.inst) .. ":InvokeServer(" .. argStr(e.args) .. ")"
				elseif e.kind == "Prompt" then code = "fireproximityprompt(" .. pathOf(e.inst) .. ")"
				else code = "fireclickdetector(" .. pathOf(e.inst) .. ")" end
				pcall(function() if setclipboard then setclipboard(code) end end)
				U.note("Code copied")
			end
			local function renderRS()
				RSP.dirty = false
				for _, c in ipairs(rpanel:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
				table.sort(RSP.list, function(a, b) if a.t ~= b.t then return a.t > b.t end return a.name < b.name end)
				local q = sq.Text:lower()
				local shown = 0
				for i, e in ipairs(RSP.list) do
					if e.inst and e.inst.Parent and (q == "" or e.name:lower():find(q, 1, true) or e.kind:lower():find(q, 1, true)) then
						shown += 1
						if shown > 50 then break end
						local used = e.t > 0
						local rf = mk("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = used and SURF2 or SURF, LayoutOrder = shown }, rpanel)
						corner(rf, 8)
						local nm = lab(rf, (used and "{i:dot} " or "") .. e.name .. "   " .. e.kind .. (e.n > 0 and ("  x" .. e.n) or ""), 11, FONTB, used and ACCG or TXT, UDim2.fromOffset(8, 3), UDim2.new(1, -130, 0, 18))
						nm.TextTruncate = Enum.TextTruncate.AtEnd
						local ad = lab(rf, used and (e.kind == "Prompt" and "triggered by you" or ("(" .. argStr(e.args) .. ")")) or e.inst.Parent.Name .. "  (not used yet)", 9, FONT, DIM, UDim2.fromOffset(8, 22), UDim2.new(1, -130, 0, 16))
						ad.TextTruncate = Enum.TextTruncate.AtEnd
						local fb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -62, 0.5, 0), Size = UDim2.fromOffset(52, 26), BackgroundColor3 = ACCG, Text = "Fire", Font = FONTB, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, rf)
						corner(fb, 8)
						fb.MouseButton1Click:Connect(function() click() fireEntry(e) end)
						local cb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(52, 26), BackgroundColor3 = SURF, Text = "Copy", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, rf)
						corner(cb, 8)
						cb.MouseButton1Click:Connect(function() click() copyEntry(e) end)
					end
				end
				if shown == 0 then
					local l = lab(rpanel, "Nothing yet. Remotes appear here as soon as you or the game use them; the newest is always on top.", 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 30))
					l.TextWrapped = true
				end
			end
			sq:GetPropertyChangedSignal("Text"):Connect(function() RSP.dirty = true end)
			task.spawn(function()
				while alive() do
					task.wait(0.5)
					if RSP.dirty and sc.Visible then pcall(renderRS) end
				end
			end)
			button("Clear usage history", function() for _, e in ipairs(RSP.list) do e.t, e.n, e.args = 0, 0, { n = 0 } end RSP.dirty = true end)
			note("Every RemoteEvent / RemoteFunction / ProximityPrompt / ClickDetector in the game is listed. The ones you (or the game) used last jump to the top with their real arguments. Fire repeats the call, Copy gives ready-to-run code.", 52)
			U.spyList = function() return RSP.list end

			-- ---------- MOD / ADMIN WARNING ----------
			hdr("STAFF WARNING")
			local function checkStaff(pl)
				if pl == player or not state.modWarn then return end
				task.spawn(function()
					local flag
					pcall(function()
						if game.CreatorType == Enum.CreatorType.User and pl.UserId == game.CreatorId then flag = "game owner"
						elseif game.CreatorType == Enum.CreatorType.Group then
							local rk = pl:GetRankInGroup(game.CreatorId)
							if rk >= 200 then flag = "group rank " .. rk end
						end
					end)
					if flag then U.note("Staff in server: " .. pl.DisplayName .. " (" .. flag .. ")") end
				end)
			end
			switchRow(sc, nxt(), "Warn me when the owner / a high-rank staff joins", "modWarn", function(v) if v then for _, pl in ipairs(Players:GetPlayers()) do checkStaff(pl) end end end)
			bind(Players.PlayerAdded, checkStaff)
			if state.modWarn then for _, pl in ipairs(Players:GetPlayers()) do checkStaff(pl) end end

			-- ---------- additional commands (registered from the command bar section) ----------
			U.cmdPackB = function(addCmd, toggleCmd, say2)
			addCmd("antikick", ";antikick [on/off]", "anti kick", toggleCmd("Anti kick", function() return state.antiKick end, function(v) state.antiKick = v saveSoon() if v then installAK() end end))
			addCmd("chatspy", ";chatspy [on/off]", "chat spy", toggleCmd("Chat spy", function() return state.chatSpy end, function(v) state.chatSpy = v saveSoon() end))
			addCmd("instantpp", ";instantpp [on/off]", "proximity prompt instan", toggleCmd("Instant prompt", function() return state.instPP end, function(v) U.ppInstant(v) end), { "ipp", "instantinteract" })
			addCmd("antisit", ";antisit [on/off]", "can't be forced to sit", toggleCmd("Anti sit", function() return state.antiSit end, function(v) U.antiSit(v) end))
			addCmd("afkmode", ";afkmode [on/off]", "AFK without 3D rendering", toggleCmd("AFK mode", function() return AF.on end, function(v) afkMode(v) end), { "afk" })
			addCmd("unafk", ";unafk", "exit AFK mode", function() afkMode(false) end)
			addCmd("renderdist", ";renderdist <number|0=inf|off>", "render distance", function(args)
				local a = tostring(args[1] or ""):lower()
				if a == "off" then state.renderOn = false else state.renderOn = true state.renderDist = tonumber(a) or 0 end
				saveSoon() rdApply() pcall(syncAll)
				say2("Render distance: " .. (state.renderOn and ((state.renderDist or 0) <= 0 and "infinite" or (state.renderDist .. " studs")) or "default"))
			end, { "rd" })
			addCmd("firepp", ";firepp", "fire proximity prompt terdekat", function()
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if not root then return end
				local best, bd
				for _, d in ipairs(workspace:GetDescendants()) do
					if d:IsA("ProximityPrompt") and d.Enabled then
						local par = d.Parent
						local pos = par and (par:IsA("BasePart") and par.Position or (par:IsA("Attachment") and par.WorldPosition))
						if pos then local dist = (pos - root.Position).Magnitude if not bd or dist < bd then best, bd = d, dist end end
					end
				end
				if best and fireproximityprompt then pcall(fireproximityprompt, best) say2("Prompt: " .. best.ActionText) else say2("No prompt") end
			end)
			addCmd("rspy", ";rspy [search]", "list of recently used remotes", function(args)
				local q = table.concat(args, " "):lower()
				local t = {}
				for _, e in ipairs(RSP.list) do if e.t > 0 and (q == "" or e.name:lower():find(q, 1, true)) then t[#t + 1] = e end end
				table.sort(t, function(a, b) return a.t > b.t end)
				local o = {}
				for i = 1, math.min(6, #t) do o[i] = t[i].name end
				say2(#o > 0 and ("Recent remotes: " .. table.concat(o, ", ")) or "No remotes used yet")
			end)
					end
		end)()

		-- ===================== KILL LOG & SESSION STATS =====================
		;(function()
			local KL = { kills = 0, deaths = 0, streak = 0, best = 0, t0 = os.clock(), list = {} }
			local lab1 = hdr("KILL LOG & SESSION STATS")
			local info = stat("killstats")
			local logL = note("No kills yet.", 70)
			local function fmt(s) return string.format("%d:%02d", math.floor(s / 60), math.floor(s % 60)) end
			local function refresh()
				local mins = math.max((os.clock() - KL.t0) / 60, 1 / 60)
				local kd = KL.deaths > 0 and (KL.kills / KL.deaths) or KL.kills
				info.Text = string.format("Kills %d  |  Deaths %d  |  K/D %.2f  |  Streak %d (best %d)  |  %.1f kills/min  |  Session %s", KL.kills, KL.deaths, kd, KL.streak, KL.best, KL.kills / mins, fmt(os.clock() - KL.t0))
				local o = {}
				for i = 1, math.min(8, #KL.list) do o[i] = KL.list[i] end
				logL.Text = #o > 0 and table.concat(o, "\n") or "No kills yet."
				logL.Size = UDim2.new(1, 0, 0, math.max(28, 14 * math.max(#o, 1)))
			end
			U.killLog = function(who, fxName, char)
				KL.kills += 1
				KL.streak += 1
				if KL.streak > KL.best then KL.best = KL.streak end
				local wep = "-"
				pcall(function()
					local ch = player.Character
					local tool = ch and ch:FindFirstChildOfClass("Tool")
					if tool then wep = tool.Name end
				end)
				table.insert(KL.list, 1, string.format("[%s] %s  -  %s  (%s)", fmt(os.clock() - KL.t0), tostring(who), tostring(fxName), wep))
				while #KL.list > 40 do table.remove(KL.list) end
				refresh()
			end
			local function hookDeath(ch)
				local h = ch:WaitForChild("Humanoid", 10)
				if not h then return end
				h.Died:Connect(function()
					KL.deaths += 1
					KL.streak = 0
					refresh()
				end)
			end
			if player.Character then task.spawn(hookDeath, player.Character) end
			player.CharacterAdded:Connect(hookDeath)
			button("Reset stats", function() KL.kills, KL.deaths, KL.streak, KL.best, KL.t0, KL.list = 0, 0, 0, 0, os.clock(), {} refresh() end)
			button("Copy kill log", function()
				if setclipboard then pcall(setclipboard, table.concat(KL.list, "\n")) end
			end)
			task.spawn(function()
				while task.wait(1) do
					if info.Parent and info.Visible then pcall(refresh) end
				end
			end)
			refresh()
			U.cmdPackC = function(addCmd, toggleCmd, say2)
				addCmd("stats", ";stats", "kill/death session stats", function()
					local kd = KL.deaths > 0 and (KL.kills / KL.deaths) or KL.kills
					say2(string.format("Kills %d  Deaths %d  K/D %.2f  Streak %d (best %d)", KL.kills, KL.deaths, kd, KL.streak, KL.best))
				end)
				addCmd("resetstats", ";resetstats", "reset session stats", function()
					KL.kills, KL.deaths, KL.streak, KL.best, KL.t0, KL.list = 0, 0, 0, 0, os.clock(), {}
					refresh() say2("Stats reset")
				end)
				addCmd("invis", ";invis [on/off]", "real invisible (fake body far away)", function(args)
					local a = args[1] and args[1]:lower()
					local on = U.invisOn and U.invisOn()
					if a == "on" and on then say2("Invisible already ON") return end
					if a == "off" and not on then say2("Invisible already OFF") return end
					if U.invisToggle then U.invisToggle() say2("Invisible " .. ((a == "off" or (a == nil and on)) and "OFF" or "ON")) end
				end, { "invisible", "ghost" })
				addCmd("clientinvis", ";clientinvis [on/off]", "invisible only on your screen", function(args)
					local a = args[1] and args[1]:lower()
					local on
					if a == "on" then on = true elseif a == "off" then on = false else on = not state.invClient end
					if U.invClient then U.invClient(on) end
					say2("Client invisible " .. (on and "ON" or "OFF"))
				end, { "cinvis", "vanish" })
				addCmd("invpct", ";invpct <0-100>", "client invisibility percent", function(args)
					local n = tonumber(args[1])
					if not n then say2("Usage: ;invpct 0-100") return end
					state.invPct = math.clamp(n, 0, 100) saveSoon()
					if U.invClient then U.invClient(state.invClient) end
					say2("Client invisibility " .. state.invPct .. "%")
				end)
				addCmd("predict", ";predict [on/off] [ms]", "aim prediction", function(args)
					local a = args[1] and args[1]:lower()
					local P = U.combatH and U.combatH.pred
					if not P then say2("Combat not ready") return end
					if a == "on" or a == "off" then P.on = (a == "on") elseif a == nil then P.on = not P.on end
					local ms = tonumber(args[2]) or tonumber(a)
					if ms then P.t = math.clamp(ms / 1000, 0.01, 1) P.on = true end
					say2("Predict " .. (P.on and "ON" or "OFF") .. string.format(" (%d ms)", P.t * 1000))
				end)
			end
		end)()

		-- SERVER HOP
		local hsA = ord
		hdr("{i:server} Servers")
		local myCountry = "?"
		pcall(function() myCountry = game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(Players.LocalPlayer) end)
		local info = note("", 16)
		local StatsS = game:GetService("Stats")
		local function infoUpd()
			local pv
			pcall(function() pv = math.floor(StatsS.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
			info.Text = T("Your location") .. ": " .. tostring(myCountry) .. "   |   " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. "   |   " .. (pv and (pv .. " ms") or "- ms")
		end
		infoUpd()
		cycleRow(sc, nxt(), "Hop mode", function() return state.hopMode == 1 and T("Random") or T("Custom") end, function() state.hopMode = state.hopMode % 2 + 1 end)
		do
			local nb = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, LayoutOrder = nxt() }, sc)
			corner(nb, 10)
			lab(nb, "Max players (number)", 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(0.6, 0, 1, 0))
			local box = mk("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(70, 22), BackgroundColor3 = SURF2, Text = tostring(state.hopMax or ""), PlaceholderText = "1-100", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONTK, TextSize = 12, TextColor3 = TXT }, nb)
			corner(box, 8)
			box:GetPropertyChangedSignal("Text"):Connect(function()
				local t = (box.Text:gsub("%D", "")):sub(1, 3)
				if tonumber(t) and tonumber(t) > 100 then t = "100" end
				if t ~= box.Text then box.Text = t return end
				state.hopMax = t
				saveSoon()
			end)
		end
		switchRow(sc, nxt(), "Low ping", "hopLow")
		cycleRow(sc, nxt(), "Region", function() return T(U.REG[state.hopRegion] or U.REG[1]) end, function() state.hopRegion = state.hopRegion % #U.REG + 1 end)
		button("SCAN SERVERS (TOP 5)", function() infoUpd() U.hopScan(false) end, true)
		button("REFRESH (NEXT 5 SERVERS)", function() infoUpd() U.hopScan(true) end)
		button("Stop scan", function() U.hopStop() end)
		stat("hop")
		local hsBox = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nxt() }, sc)
		mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, hsBox)
		local function hsGeoText(e)
			local g = e.geo
			if not g then return "Location not readable" end
			local parts = {}
			if g.city and g.city ~= "" then parts[#parts + 1] = g.city end
			if g.regionName and g.regionName ~= "" and g.regionName ~= g.city then parts[#parts + 1] = g.regionName end
			if g.country and g.country ~= "" then parts[#parts + 1] = g.country end
			return table.concat(parts, ", ")
		end
		local function renderHs()
			for _, c in ipairs(hsBox:GetChildren()) do
				if c:IsA("Frame") then c:Destroy() end
			end
			for i, e in ipairs(U.hs.list or {}) do
				local sv = e.sv
				local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = SURF, LayoutOrder = i }, hsBox)
				corner(r, 10)
				local t1 = lab(r, "#" .. i .. "  " .. hsGeoText(e), 12, FONTB, TXT, UDim2.fromOffset(10, 6), UDim2.new(1, -86, 0, 18))
				t1.TextTruncate = Enum.TextTruncate.AtEnd
				local rg = e.reg and U.REG[e.reg] or nil
				local parts = {}
				if rg then parts[#parts + 1] = "Region " .. rg end
				parts[#parts + 1] = sv.playing .. "/" .. sv.maxPlayers .. " players"
				if sv.ping then parts[#parts + 1] = "ping " .. math.floor(sv.ping + 0.5) .. " ms" end
				if sv.fps then parts[#parts + 1] = math.floor(sv.fps + 0.5) .. " fps" end
				if e.km then parts[#parts + 1] = math.floor(e.km + 0.5) .. " km" end
				local t2 = lab(r, table.concat(parts, "  \u{2022}  "), 10, FONT, DIM, UDim2.fromOffset(10, 30), UDim2.new(1, -86, 0, 18))
				t2.TextTruncate = Enum.TextTruncate.AtEnd
				local jb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(64, 28), BackgroundColor3 = SURF2, Text = "JOIN", Font = FONTK, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, r)
				corner(jb, 10)
				acc(jb, "BackgroundColor3")
				jb.MouseButton1Click:Connect(function() click() U.hopJoin(e) end)
			end
		end
		U.hsUpd = renderHs
		renderHs()
		note("Scan works the same way as Find Players (all servers scanned in parallel), then the 5 best servers have their location checked (city, region, distance). Pick one then JOIN. REFRESH shows the next 5 servers; change Region / Low ping / Max players then SCAN again for a new filter.", 54)
		task.spawn(function()
			while alive() do
				infoUpd()
				task.wait(1)
			end
		end)

		local hsB = ord
		for _, ch in ipairs(sc:GetChildren()) do if ch:IsA("GuiObject") and ch.LayoutOrder > hsA and ch.LayoutOrder <= hsB then ch.Visible = false end end
		-- WAYPOINT
		hdr("WAYPOINT")
		button("Save current location", function() U.wpSave() end)
		switchRow(sc, nxt(), "Auto save location", "wpAuto")
		cycleRow(sc, nxt(), "Spawn at", function() return U.wpSpawnText() end, function() U.wpCycleSpawn() end)
		stat("wp")
		local wpBox = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nxt() }, sc)
		mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, wpBox)
		local function mini(parent, text, xr, w, fn)
			local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -xr, 0.5, 0), Size = UDim2.fromOffset(w, 22), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, parent)
			corner(b, 8)
			b.MouseButton1Click:Connect(function() click() fn() end)
			return b
		end
		local function renderWp()
			for _, c in ipairs(wpBox:GetChildren()) do
				if c:IsA("Frame") then c:Destroy() end
			end
			local t = U.wp()
			for i, p in ipairs(t.pts) do
				local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, LayoutOrder = i }, wpBox)
				corner(r, 9)
				local nm = (t.spawn == i and "* " or "") .. p.n
				lab(r, nm .. string.format("  (%d, %d, %d)", math.floor(p.x), math.floor(p.y), math.floor(p.z)), 11, FONT, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -150, 1, 0))
				mini(r, "X", 6, 24, function() U.wpDel(i) end)
				mini(r, "SPAWN", 34, 52, function() U.wpSetSpawn(t.spawn == i and 0 or i) end)
				mini(r, "GO", 90, 34, function() U.wpGo(i) end)
			end
		end
		U.onWp = renderWp
		renderWp()

		-- ANTI FALL
		hdr("ANTI FALL")
		switchRow(sc, nxt(), "No fall damage + void rescue (ring parts method)", "noFall")

		-- CLICK TP
		hdr("CLICK TELEPORT")
		switchRow(sc, nxt(), "Click Teleport", "ctp", function() U.ctpRefresh() end)
		cycleRow(sc, nxt(), "Click mode", function() return state.ctpMode == 1 and T("Direct click") or T("Gear tool") end, function() state.ctpMode = state.ctpMode % 2 + 1 U.ctpRefresh() end)
		switchRow(sc, nxt(), "Teleport effect (VFX + SFX)", "tpFx")
		cycleRow(sc, nxt(), "Teleport style", function() return state.tpStyle or "Enderman" end, function()
			local l, i = U.TP_STYLES or {}, 1
			for k, n in ipairs(l) do if n == state.tpStyle then i = k end end
			state.tpStyle = l[i % #l + 1] or "Enderman"
			saveSoon()
			if U.tpFxPreview then pcall(U.tpFxPreview) end
		end)


		-- MOVEMENT
		hdr("MOVEMENT")
		switchRow(sc, nxt(), "Fly", "fly", function(v) U.setFly(v) end)
		cycleRow(sc, nxt(), "Fly mode", function() return (U.FLY_MODES or {})[state.flyMode or 1] or "Classic" end, function() state.flyMode = (state.flyMode or 1) % #U.FLY_MODES + 1 saveSoon() if state.fly then U.setFly(true) end end)
		sliderRow(sc, nxt(), "Fly speed", 20, 250, function() return state.flySpeed end, function(v) state.flySpeed = math.floor(v) saveSoon() end, function(v) return math.floor(v) end, sc)
		switchRow(sc, nxt(), "Noclip", "noclip", function(v) U.setNoclip(v) end)
		switchRow(sc, nxt(), "Custom speed & jump", "moveOn", function(v)
			if not v then
				local ch = Players.LocalPlayer.Character
				local h = ch and ch:FindFirstChildOfClass("Humanoid")
				if h then h.WalkSpeed = 16 h.JumpPower = 50 end
			end
		end)
		sliderRow(sc, nxt(), "Walk speed", 8, 200, function() return state.walk end, function(v) state.walk = math.floor(v) saveSoon() end, function(v) return math.floor(v) end, sc)
		sliderRow(sc, nxt(), "Jump power", 20, 300, function() return state.jump end, function(v) state.jump = math.floor(v) saveSoon() end, function(v) return math.floor(v) end, sc)
		switchRow(sc, nxt(), "Infinite jump", "infJump", function(v) U.setInfJump(v) end)
		switchRow(sc, nxt(), "Third person zoom (first person still works)", "thirdPerson", function(v) U.setThirdPerson(v) end)
		switchRow(sc, nxt(), "Ask for 3rd person in first-person games", "fpAsk", function() end)
		switchRow(sc, nxt(), "Player ESP", "esp", function(v) U.setEsp(v) end)
		switchRow(sc, nxt(), "ESP: profile icon (headshot above head)", "espIcon", function() end)
		switchRow(sc, nxt(), "ESP: highlight (outline & fill color)", "espHl", function() end)
		switchRow(sc, nxt(), "ESP: show teammates", "espTeam", function() end)
		switchRow(sc, nxt(), "ESP: teammates in blue (enemies red)", "espTeamCol", function() end)
		switchRow(sc, nxt(), "ESP: show name", "espName", function() end)
		switchRow(sc, nxt(), "ESP: show distance", "espDist", function() end)
		switchRow(sc, nxt(), "ESP: show health/HP (colored n/n)", "espHp", function() end)
		switchRow(sc, nxt(), "ESP: custom color", "espCustom", function() end)
		U.colorRow(sc, nxt(), "ESP: choose color", "espCol", function() end)

		-- ===================== WORLD GRAPHICS (skybox, polish, fflags) + SAFEGUARD + ABILITY TOOLS =====================
		sc = subs["World"]
		ord = 0
		;(function()
			local function textRow2(label, init, ph, onDone, w)
				local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = SURF, LayoutOrder = nxt() }, sc)
				corner(r, 10)
				lab(r, label, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -(w or 110) - 20, 1, 0))
				local b = mk("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(w or 100, 24), BackgroundColor3 = SURF2, Text = init or "", PlaceholderText = ph or "", PlaceholderColor3 = DIM, Font = FONTK, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false }, r)
				corner(b, 8)
				b.FocusLost:Connect(function(enter) onDone(b, enter) end)
				return b
			end
			local function listHold()
				local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nxt() }, sc)
				mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, f)
				return f
			end
			local function miniBtn(parent, x, w, text, col, cb)
				local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(w, 24), BackgroundColor3 = col or SURF2, Text = text, Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, parent)
				corner(b, 8)
				b.MouseButton1Click:Connect(function() click() cb() end)
				return b
			end
			local oclock = os.clock

		-- PERFORMA
		hdr("REDUCE LAG")
		local PERF = { "OFF", "LOW", "MEDIUM", "HIGH" }
		cycleRow(sc, nxt(), "FPS Boost", function() return PERF[state.perf + 1] or "OFF" end, function() U.setPerf((state.perf + 1) % 4) end)
		note("Boost on = Shaders turn off automatically (and vice versa).", 16)
		switchRow(sc, nxt(), "Auto close at 0 FPS", "zeroClose")
		cycleRow(sc, nxt(), "Close after", function() return tostring(state.zeroSec or 10) .. " s" end, function()
			local L = { 5, 10, 15, 20, 30, 60 }
			local c = tonumber(state.zeroSec) or 10
			local k = 1
			for i, v in ipairs(L) do if v == c then k = i % #L + 1 end end
			state.zeroSec = L[k]
			if U.saveSoon then pcall(U.saveSoon) end
		end)
		note("Kicks you and closes Roblox when the game stays frozen at 0 FPS for the chosen time.", 16)
		-- PENCAHAYAAN
		hdr("LIGHTING")
		switchRow(sc, nxt(), "Fullbright", "fullbright", function(v) U.setFullbright(v) end)
		switchRow(sc, nxt(), "No Fog", "nofog", function(v) U.setNofog(v) end)

		-- SHADERS
		hdr("SHADERS")
		switchRow(sc, nxt(), "Shaders", "shader", function(v) U.setShader(v) syncAll() end)
		do
			local pickBtn = mk("TextButton", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = nxt() }, sc)
			corner(pickBtn, 10)
			local sw = mk("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, pickBtn)
			corner(sw, 8)
			mk("UIGradient", { Rotation = 45, Color = ColorSequence.new(WHITE, C3(30, 30, 40)) }, sw)
			lab(pickBtn, "Choose shader", 12, FONTB, TXT, UDim2.fromOffset(40, 0), UDim2.new(0.4, -40, 1, 0))
			local pv = acc(lab(pickBtn, "", 12, FONTK, TXT, UDim2.fromScale(0.35, 0), UDim2.new(0.65, -26, 1, 0), RIGHT), "TextColor3")
			lab(pickBtn, "v", 14, FONTB, DIM, UDim2.new(1, -24, 0, 0), UDim2.fromOffset(20, 40))
			local function upd()
				pv.Text = T(U.SHN[state.shMode] or U.SHN[1])
				sw.BackgroundColor3 = U.SHC[state.shMode] or U.SHC[1]
			end
			syncs[#syncs + 1] = upd
			upd()
			local overlay
			local function closePick()
				if overlay then overlay:Destroy() overlay = nil end
			end
			local function openPick()
				closePick()
				overlay = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 0.35, Text = "", AutoButtonColor = false, ZIndex = 60 }, panel)
				local win = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.88), BackgroundColor3 = SURF, ZIndex = 61, Active = true }, overlay)
				corner(win, 14)
				mk("UIStroke", { Color = SURF2, Thickness = 1.5 }, win)
				local tl = lab(win, "Choose shader", 14, FONTK, TXT, UDim2.fromOffset(14, 8), UDim2.new(1, -60, 0, 24))
				tl.Text = T("Choose shader")
				tl.ZIndex = 62
				local x = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = SURF2, Text = "X", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 62 }, win)
				corner(x, 13)
				x.MouseButton1Click:Connect(function() click() closePick() end)
				local gridS = mk("ScrollingFrame", { Position = UDim2.fromOffset(10, 40), Size = UDim2.new(1, -20, 1, -50), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 62 }, win)
				mk("UIGridLayout", { CellSize = UDim2.new(0.333, -6, 0, 62), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, gridS)
				for i, nm in ipairs(U.SHN) do
					local col = U.SHC[i] or WHITE
					local on = (i == state.shMode)
					local card = mk("TextButton", { BackgroundColor3 = col, Text = "", AutoButtonColor = false, LayoutOrder = i, ZIndex = 63 }, gridS)
					corner(card, 10)
					mk("UIGradient", { Rotation = 60, Color = ColorSequence.new(col, C3(math.floor(col.R * 255 * 0.22), math.floor(col.G * 255 * 0.22), math.floor(col.B * 255 * 0.28))) }, card)
					mk("UIStroke", { Color = on and WHITE or col, Thickness = on and 2.5 or 1, Transparency = on and 0 or 0.6 }, card)
					local nl = lab(card, T(nm), 12, FONTK, WHITE, UDim2.fromOffset(10, 0), UDim2.new(1, -30, 1, 0))
					nl.ZIndex = 64
					nl.TextWrapped = true
					nl.TextStrokeTransparency = 0.45
					if on then
						local dot = lab(card, "ON", 14, FONTB, WHITE, UDim2.new(1, -22, 0, 4), UDim2.fromOffset(16, 16))
						dot.ZIndex = 64
					end
					card.MouseButton1Click:Connect(function()
						click()
						state.shMode = i
						if not state.shader then
							state.shader = true
							U.setShader(true)
						else
							U.setShaderMode()
						end
						syncAll()
						saveSoon()
						closePick()
					end)
				end
			end
			pickBtn.MouseButton1Click:Connect(function() click() openPick() end)
			bind(UserInputService.InputBegan, function(i, gp) if overlay and i.KeyCode == Enum.KeyCode.Escape then closePick() end end)
		end
		note("26 presets: Realistic, RTX Ultra, Cyber City, Aurora, Noir, Vaporwave, Inferno, Sakura, HDR Vivid, and more. Shaders on = FPS Boost off.", 28)
			-- ---------- SKYBOX ----------
			hdr("SKYBOX")
			local SK = { orig = {}, mine = nil, conn = nil }
			local SKM = { "off", "stars", "black", "custom" }
			local SKN = { off = "Game default", stars = "Starry night (no texture)", black = "Black void", custom = "Custom asset IDs" }
			local function skyClear()
				if SK.conn then SK.conn:Disconnect() SK.conn = nil end
				if SK.mine then pcall(function() SK.mine:Destroy() end) SK.mine = nil end
				for s, par in pairs(SK.orig) do pcall(function() if s then s.Parent = par end end) end
				table.clear(SK.orig)
			end
			local function skyApply()
				skyClear()
				local m = state.skyMode
				if m == "off" then return end
				for _, d in ipairs(Lighting:GetChildren()) do
					if d:IsA("Sky") then SK.orig[d] = d.Parent d.Parent = nil end
				end
				local s = tagged("Sky")
				s.Name = ".scsky"
				if m == "stars" then
					s.StarCount = 6000
					s.CelestialBodiesShown = true
					pcall(function() Lighting.ClockTime = 0 end)
					for _, f in ipairs({ "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }) do s[f] = "" end
				elseif m == "black" then
					s.StarCount = 0
					s.CelestialBodiesShown = false
					for _, f in ipairs({ "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }) do s[f] = "" end
				else
					local ids = {}
					for n in tostring(state.skyIds):gmatch("%d+") do ids[#ids + 1] = "rbxassetid://" .. n end
					if #ids == 0 then s:Destroy() for d, par in pairs(SK.orig) do d.Parent = par end table.clear(SK.orig) return end
					local order = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
					for i, f in ipairs(order) do s[f] = (#ids == 1) and ids[1] or (ids[i] or ids[1]) end
					s.StarCount = 0
					s.CelestialBodiesShown = false
				end
				s.Parent = Lighting
				SK.mine = s
				SK.conn = Lighting.ChildAdded:Connect(function(c)
					if c:IsA("Sky") and c ~= SK.mine and not isMine(c) then task.defer(function() SK.orig[c] = c.Parent c.Parent = nil end) end
				end)
			end
			U.skyApply = skyApply
			cycleRow(sc, nxt(), "Sky mode", function() return SKN[state.skyMode] or "Game default" end, function()
				local i = table.find(SKM, state.skyMode) or 1
				state.skyMode = SKM[i % #SKM + 1]
				saveSoon() skyApply()
			end)
			textRow2("Sky IDs (1 = all faces, or 6: bk dn ft lf rt up)", state.skyIds, "123 456 ...", function(b)
				state.skyIds = b.Text saveSoon()
				if state.skyMode == "custom" then skyApply() end
			end, 150)
			note("Custom: paste Sky texture asset IDs (numbers). Client only; only you see it.", 22)
			if state.skyMode ~= "off" then task.defer(skyApply) end

			-- ---------- POLISH (clean, glossy floors + cinematic light) ----------
			hdr("MIRROR POLISH  (clean shiny floors)")
			local PL = { orig = {}, fx = {}, lorig = {}, conn = nil, gen = 0 }
			local STY = { "Keep material", "SmoothPlastic", "Marble", "Granite", "Metal" }
			local STYM = { nil, Enum.Material.SmoothPlastic, Enum.Material.Marble, Enum.Material.Granite, Enum.Material.Metal }
			local function isFloor(p)
				if not p:IsA("BasePart") or p:IsA("Terrain") or not p.Anchored then return false end
				if p.Transparency > 0.6 then return false end
				local s = p.Size
				if s.Y > 12 or s.X * s.Z < 120 then return false end
				if p.CFrame.UpVector.Y < 0.9 then return false end
				local m = p.Material
				if m == Enum.Material.Neon or m == Enum.Material.Glass or m == Enum.Material.ForceField then return false end
				local md = p:FindFirstAncestorOfClass("Model")
				if md and Players:GetPlayerFromCharacter(md) then return false end
				return true
			end
			local function polishPart(p)
				if PL.orig[p] or not isFloor(p) then return end
				PL.orig[p] = { p.Reflectance, p.Material }
				pcall(function()
					p.Reflectance = math.clamp((tonumber(state.polishAmt) or 25) / 100 * 0.6, 0, 0.6)
					local mt = STYM[state.polishStyle]
					if mt then p.Material = mt end
				end)
			end
			local function polishOff()
				PL.gen += 1
				if PL.conn then PL.conn:Disconnect() PL.conn = nil end
				for p, o in pairs(PL.orig) do pcall(function() if p.Parent then p.Reflectance = o[1] p.Material = o[2] end end) end
				table.clear(PL.orig)
				for _, e in ipairs(PL.fx) do pcall(function() e:Destroy() end) end
				table.clear(PL.fx)
				for k, v in pairs(PL.lorig) do pcall(function() Lighting[k] = v end) end
				table.clear(PL.lorig)
				if PL.tech then pcall(function() sethiddenproperty(Lighting, "Technology", PL.tech) end) PL.tech = nil end
			end
			local function polishOn()
				polishOff()
				local my = PL.gen
				for _, k in ipairs({ "EnvironmentSpecularScale", "EnvironmentDiffuseScale", "ExposureCompensation", "ShadowSoftness" }) do PL.lorig[k] = Lighting[k] end
				pcall(function()
					Lighting.EnvironmentSpecularScale = 1
					Lighting.EnvironmentDiffuseScale = 1
					Lighting.ExposureCompensation = PL.lorig.ExposureCompensation + 0.1
					Lighting.ShadowSoftness = 0.12
				end)
				local function fx(class, props)
					local e = tagged(class)
					e.Name = ".scpolish"
					for k, v in pairs(props) do pcall(function() e[k] = v end) end
					e.Parent = Lighting
					PL.fx[#PL.fx + 1] = e
				end
				fx("BloomEffect", { Intensity = 0.4, Size = 30, Threshold = 0.88 })
				fx("ColorCorrectionEffect", { Contrast = 0.1, Saturation = 0.1, Brightness = 0.02, TintColor = C3(255, 252, 246) })
				fx("SunRaysEffect", { Intensity = 0.07, Spread = 0.4 })
				if state.polishFuture and sethiddenproperty and gethiddenproperty then
					pcall(function() PL.tech = gethiddenproperty(Lighting, "Technology") sethiddenproperty(Lighting, "Technology", Enum.Technology.Future) end)
				end
				task.spawn(function()
					local n = 0
					for _, d in ipairs(workspace:GetDescendants()) do
						if PL.gen ~= my then return end
						polishPart(d)
						n += 1
						if n % 300 == 0 then task.wait() end
					end
				end)
				PL.conn = workspace.DescendantAdded:Connect(function(d) if d:IsA("BasePart") then task.defer(polishPart, d) end end)
			end
			U.polishSet = function(on) state.polish = on saveSoon() if on then polishOn() else polishOff() end end
			switchRow(sc, nxt(), "Mirror Polish (shiny clean floors)", "polish", function(v) U.polishSet(v) end)
			sliderRow(sc, nxt(), "Shine amount", 0, 100, function() return tonumber(state.polishAmt) or 25 end, function(v) state.polishAmt = math.floor(v) saveSoon() end, function(v) return math.floor(v) .. "%" end)
			cycleRow(sc, nxt(), "Floor material", function() return STY[state.polishStyle] or STY[2] end, function()
				state.polishStyle = state.polishStyle % #STY + 1
				saveSoon() if state.polish then polishOn() end
			end)
			switchRow(sc, nxt(), "Future lighting (real reflections, if executor allows)", "polishFuture", function() if state.polish then polishOn() end end)
			button("Re-apply polish", function() if state.polish then polishOn() end end)
			note("Only affects your client. Floors = big flat anchored parts. Shine: 25-45% looks 'freshly mopped'.", 28)
			if state.polish then task.delay(2, function() if alive() then polishOn() end end) end

			-- ---------- FFLAGS ----------
			hdr("FFLAGS")
			note("Needs an executor with setfflag. Many flags only work before the game loads, so some will not change anything. Presets below are common ones, custom flags are saved per account.", 40)
			local function stripP(n) return (n:gsub("^DFFlag", ""):gsub("^DFInt", ""):gsub("^DFString", ""):gsub("^FFlag", ""):gsub("^FInt", ""):gsub("^FString", ""):gsub("^FLog", "")) end
			local function setFlag(n, v)
				local ok = false
				if setfflag then
					ok = pcall(setfflag, n, tostring(v))
					pcall(setfflag, stripP(n), tostring(v))
				end
				return ok
			end
			U.setFlag = setFlag
			local PRESETS = {
				{ "Unlock FPS (cap 999)", "DFIntTaskSchedulerTargetFps", "999" },
				{ "Shadows off", "FIntRenderShadowIntensity", "0" },
			}
			for _, p in ipairs(PRESETS) do
				button("Apply: " .. p[1], function() local ok = setFlag(p[2], p[3]) U.note((ok and "Set " or "setfflag unavailable: ") .. p[2] .. " = " .. p[3]) end)
			end
			local fn, fv
			fn = textRow2("Flag name", "", "e.g. DFIntTaskSchedulerTargetFps", function() end, 170)
			fv = textRow2("Value", "", "e.g. 240", function() end, 100)
			local fl = listHold()
			local function fRender()
				for _, c in ipairs(fl:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
				for i, e in ipairs(state.fflList) do
					local nme, val = tostring(e):match("^(.-)=(.*)$")
					if nme then
						local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, LayoutOrder = i }, fl)
						corner(r, 9)
						lab(r, nme .. " = " .. val, 10, FONTK, TXT, UDim2.fromOffset(8, 0), UDim2.new(1, -110, 1, 0)).TextTruncate = Enum.TextTruncate.AtEnd
						miniBtn(r, -40, 48, "Apply", SURF2, function() local ok = setFlag(nme, val) U.note(ok and ("Set " .. nme) or "setfflag unavailable") end)
						miniBtn(r, -6, 30, "X", C3(150, 55, 62), function() table.remove(state.fflList, i) saveSoon() fRender() end)
					end
				end
			end
			button("Add / apply custom flag", function()
				local n, v = fn.Text:gsub("%s+", ""), fv.Text:gsub("^%s+", ""):gsub("%s+$", "")
				if n == "" or v == "" then U.note("Type flag name and value") return end
				for i, e in ipairs(state.fflList) do if tostring(e):match("^(.-)=") == n then table.remove(state.fflList, i) break end end
				state.fflList[#state.fflList + 1] = n .. "=" .. v
				saveSoon()
				local ok = setFlag(n, v)
				U.note(ok and ("Set " .. n .. " = " .. v) or "setfflag not available in this executor (saved anyway)")
				fRender()
			end, true)
			switchRow(sc, nxt(), "Auto-apply saved flags on load", "fflAuto", function() end)
			fRender()
			if state.fflAuto then
				task.spawn(function() for _, e in ipairs(state.fflList) do local n, v = tostring(e):match("^(.-)=(.*)$") if n then setFlag(n, v) end end end)
			end

			-- ---------- PHYSICS SAFEGUARD ----------
			hdr("PHYSICS FLING SAFEGUARD")
			local PG = { n = 0, conn = nil, op = OverlapParams.new(), saved = {} }
			PG.op.FilterType = Enum.RaycastFilterType.Exclude
			local function pgStop()
				if PG.conn then PG.conn:Disconnect() PG.conn = nil end
				for p, v in pairs(PG.saved) do pcall(function() if p.Parent then p.CanCollide = v end end) end
				table.clear(PG.saved)
			end
			local function pgStart()
				pgStop()
				local t0 = 0
				PG.conn = RunService.Heartbeat:Connect(function()
					local now = oclock()
					if now - t0 < 0.05 then return end
					t0 = now
					local ch = player.Character
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					if not hrp then return end
					local thr = tonumber(state.physThr) or 120
					PG.op.FilterDescendantsInstances = { ch }
					local parts = workspace:GetPartBoundsInRadius(hrp.Position, 28, PG.op)
					for _, p in ipairs(parts) do
						if not p.Anchored and p.CanCollide then
							local v = p.AssemblyLinearVelocity
							local w = p.AssemblyAngularVelocity
							if v.Magnitude > thr or w.Magnitude > thr * 0.6 then
								PG.saved[p] = true
								p.CanCollide = false
								PG.n += 1
							end
						end
					end
					for p in pairs(PG.saved) do
						if not p.Parent then PG.saved[p] = nil
						elseif (p.Position - hrp.Position).Magnitude > 45 and p.AssemblyLinearVelocity.Magnitude < thr * 0.5 then
							pcall(function() p.CanCollide = true end)
							PG.saved[p] = nil
						end
					end
					-- own character launched abnormally (not by our own fly/invis/fling features)
					local own = state.fly or (U.invisOn and U.invisOn()) or U.flinging or U.tfOn or (U.busyUntil or 0) > now or (U.selfMoveUntil or 0) > now
					if not own then
						local lv = hrp.AssemblyLinearVelocity
						if lv.Magnitude > thr * 2.2 or hrp.AssemblyAngularVelocity.Magnitude > thr * 0.9 then
							hrp.AssemblyLinearVelocity = Vector3.zero
							hrp.AssemblyAngularVelocity = Vector3.zero
							PG.n += 1
						end
					end
				end)
			end
			U.physGuard = function(on) state.phys = on saveSoon() if on then pgStart() else pgStop() end end
			switchRow(sc, nxt(), "Physics fling safeguard", "phys", function(v) U.physGuard(v) end)
			sliderRow(sc, nxt(), "Speed threshold (studs/s)", 40, 500, function() return tonumber(state.physThr) or 120 end, function(v) state.physThr = math.floor(v) saveSoon() end, function(v) return math.floor(v) .. "" end)
			local pgStat = stat("physguard")
			task.spawn(function() while alive() do task.wait(1) pgStat.Text = "Neutralized: " .. PG.n .. " fast object/launch events" end end)
			note("Fast unanchored parts near you lose collision (only on your client) and abnormal launches of your character are zeroed.", 28)
			if state.phys then pgStart() end

			-- ---------- ABILITY TOOLS ----------
			hdr("ABILITY TOOLS  (cooldown + animation)")
			note("No-cooldown only removes CLIENT side cooldowns (local scripts, cooldown values/attributes). If the server enforces the cooldown, nothing changes.", 40)
			local CD = { cache = {}, t = 0 }
			local function cdScan()
				table.clear(CD.cache)
				local roots = { player:FindFirstChildOfClass("Backpack"), player.Character, player:FindFirstChildOfClass("PlayerGui") }
				for _, r in ipairs(roots) do
					if r then
						local n = 0
						for _, d in ipairs(r:GetDescendants()) do
							n += 1
							if n % 600 == 0 then task.wait() end
							if (d:IsA("NumberValue") or d:IsA("IntValue")) then
								local nl = d.Name:lower()
								if nl:find("cooldown", 1, true) or nl:find("debounce", 1, true) or nl == "cd" or nl:find("^cd[%u_ ]") then CD.cache[#CD.cache + 1] = d end
							end
						end
					end
				end
			end
			task.spawn(function()
				while alive() do
					if state.cdZero then
						if oclock() - CD.t > 3 then CD.t = oclock() pcall(cdScan) end
						for _, d in ipairs(CD.cache) do pcall(function() if d.Value ~= 0 then d.Value = 0 end end) end
						local ch = player.Character
						for _, o in ipairs({ ch, ch and ch:FindFirstChildOfClass("Tool"), ch and ch:FindFirstChildOfClass("Humanoid") }) do
							if o then
								for k, v in pairs(o:GetAttributes()) do
									if type(v) == "number" and v ~= 0 and tostring(k):lower():find("cooldown", 1, true) then pcall(function() o:SetAttribute(k, 0) end) end
								end
							end
						end
					end
					task.wait(0.1)
				end
			end)
			switchRow(sc, nxt(), "No cooldown: zero cooldown values / attributes", "cdZero", function() end)
			-- fast wait for the game's own ability scripts
			local WH = { hooked = false }
			local function installWait()
				if WH.hooked or not hookfunction then return end
				WH.hooked = true
				local gcs = getcallingscript
				local function mine(s)
					if not s then return true end
					local ok, r = pcall(function()
						return s:IsDescendantOf(player.Backpack) or (player.Character and s:IsDescendantOf(player.Character)) or s:IsDescendantOf(player:FindFirstChildOfClass("PlayerGui")) or s:IsDescendantOf(player:FindFirstChildOfClass("PlayerScripts")) or (s.Parent and s.Parent:IsA("Tool"))
					end)
					return ok and r
				end
				local function wrapW(getOld)
					return newcclosure(function(t, ...)
						if state.cdWait and gcs and type(t) == "number" and t >= (tonumber(state.cdMin) or 0.6) and t <= 40 and not checkcaller() then
							local s = gcs()
							if s and mine(s) then return getOld()(0.03, ...) end
						end
						return getOld()(t, ...)
					end)
				end
				local o1, o2
				pcall(function() o1 = hookfunction(task.wait, wrapW(function() return o1 end)) end)
				pcall(function() o2 = hookfunction(wait, wrapW(function() return o2 end)) end)
			end
			switchRow(sc, nxt(), "Fast wait: skip long waits in ability scripts", "cdWait", function(v) if v then installWait() end end)
			sliderRow(sc, nxt(), "Skip waits longer than", 0.1, 10, function() return tonumber(state.cdMin) or 0.6 end, function(v) state.cdMin = math.floor(v * 10 + 0.5) / 10 saveSoon() end, function(v) return string.format("%.1fs", v) end)
			if state.cdWait then installWait() end

			-- ability recorder: remote + args + the animation that was playing -> fire both together
			local AB = { list = {}, lastAnim = nil, hooked = false, loops = {} }
			local function playAnim(id, spd)
				local ch = player.Character
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				local an = hum and (hum:FindFirstChildOfClass("Animator") or hum)
				if not an or not id then return end
				pcall(function()
					local a = Instance.new("Animation")
					a.AnimationId = id
					local tr = an:LoadAnimation(a)
					tr:Play()
					if spd and spd ~= 1 then tr:AdjustSpeed(spd) end
				end)
			end
			local abHold
			local function abRender()
				if not abHold then return end
				for _, c in ipairs(abHold:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
				for i, e in ipairs(AB.list) do
					local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = SURF, LayoutOrder = i }, abHold)
					corner(r, 9)
					lab(r, tostring(e.name), 11, FONTB, TXT, UDim2.fromOffset(8, 2), UDim2.new(1, -150, 0, 16)).TextTruncate = Enum.TextTruncate.AtEnd
					lab(r, e.anim and ("anim " .. tostring(e.anim):match("%d+") ) or "no animation", 9, FONT, DIM, UDim2.fromOffset(8, 19), UDim2.new(1, -150, 0, 14))
					miniBtn(r, -78, 44, AB.loops[e] and "Loop*" or "Loop", AB.loops[e] and C3(60, 150, 100) or SURF2, function()
						if AB.loops[e] then AB.loops[e] = nil abRender() return end
						AB.loops[e] = true abRender()
						task.spawn(function()
							while AB.loops[e] and alive() do
								if e.anim then playAnim(e.anim) end
								pcall(function() e.remote:FireServer(table.unpack(e.args, 1, e.args.n)) end)
								task.wait(math.max(tonumber(state.abGap) or 0.5, 0.05))
							end
						end)
					end)
					miniBtn(r, -30, 44, "Fire", C3(72, 214, 130), function()
						if e.anim then playAnim(e.anim) end
						pcall(function() e.remote:FireServer(table.unpack(e.args, 1, e.args.n)) end)
					end)
					miniBtn(r, -4, 22, "x", C3(150, 55, 62), function() AB.loops[e] = nil table.remove(AB.list, i) abRender() end)
				end
			end
			local function installRec()
				if AB.hooked then return end
				AB.hooked = true
				if hookmetamethod and getnamecallmethod then
					pcall(function()
						local old
						old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
							if state.abRec and not checkcaller() then
								local m = getnamecallmethod()
								if m == "FireServer" and typeof(self) == "Instance" and self:IsA("RemoteEvent") then
									local args = table.pack(...)
									local nm = self.Name
									task.defer(function()
										local anim = AB.lastAnim and (oclock() - AB.lastAnim.t < 0.8) and AB.lastAnim.id or nil
										for i, e in ipairs(AB.list) do if e.remote == self then table.remove(AB.list, i) break end end
										table.insert(AB.list, 1, { name = nm, remote = self, args = args, anim = anim, t = oclock() })
										while #AB.list > 14 do table.remove(AB.list) end
										AB.pending = AB.list[1]
										pcall(abRender)
									end)
								end
							end
							return old(self, ...)
						end))
					end)
				end
				local function hookChar(ch)
					local hum = ch:WaitForChild("Humanoid", 10)
					local an = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
					if not an then return end
					an.AnimationPlayed:Connect(function(tr)
						local id = tr.Animation and tr.Animation.AnimationId
						if not id or tr.Looped then return end
						AB.lastAnim = { id = id, t = oclock() }
						local p = AB.pending
						if p and oclock() - p.t < 0.6 and not p.anim then p.anim = id pcall(abRender) end
					end)
				end
				if player.Character then task.spawn(hookChar, player.Character) end
				player.CharacterAdded:Connect(hookChar)
			end
			switchRow(sc, nxt(), "Record abilities (use a skill in-game; remote + its animation get saved)", "abRec", function(v) if v then installRec() end end)
			sliderRow(sc, nxt(), "Loop interval", 0.05, 5, function() return tonumber(state.abGap) or 0.5 end, function(v) state.abGap = math.floor(v * 20 + 0.5) / 20 saveSoon() end, function(v) return string.format("%.2fs", v) end)
			abHold = listHold()
			if state.abRec then installRec() end
			abRender()
			note("Fire plays the saved animation and the remote together (some abilities only work when the animation runs).", 28)

			-- ---------- MAP SAVE / LOAD ----------
			hdr("MAP SAVE / LOAD")
			note("Save = whole map as an RV share code (parts, meshes, decals, lights, client scripts) + optional .rbxl via saveinstance. Load needs RenVersal; the .rbxl opens in Studio without it. Terrain only goes into the .rbxl.", 52)
			local MAPS = { busy = false }
			local MPS = stat("mapstat")
			local function mapSay(t) MPS.Text = t end
			mapSay("Ready.")
			local MAPDIR = "RVMaps"
			local function fsOk() return writefile and readfile and isfolder and makefolder end
			local function ensureDir() if fsOk() and not isfolder(MAPDIR) then pcall(makefolder, MAPDIR) end end
			local T64 = {}
			do
				local A = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
				for i = 0, 63 do T64[i] = A:sub(i + 1, i + 1) end
			end
			local D64 = {}
			for i = 0, 63 do D64[T64[i]:byte()] = i end
			local function b64enc(s)
				local f = (crypt and crypt.base64encode) or (crypt and crypt.base64 and crypt.base64.encode) or base64encode or base64_encode
				if f then local ok, r = pcall(f, s) if ok and type(r) == "string" and #r > 0 then return r end end
				local out, n = {}, 0
				for i = 1, #s, 3 do
					local a, b, c = s:byte(i, i + 2)
					local v = a * 65536 + (b or 0) * 256 + (c or 0)
					n += 1
					out[n] = T64[bit32.rshift(v, 18) % 64] .. T64[bit32.rshift(v, 12) % 64] .. (b and T64[bit32.rshift(v, 6) % 64] or "=") .. (c and T64[v % 64] or "=")
					if n % 20000 == 0 then task.wait() end
				end
				return table.concat(out)
			end
			local function b64dec(s)
				local f = (crypt and crypt.base64decode) or (crypt and crypt.base64 and crypt.base64.decode) or base64decode or base64_decode
				if f then local ok, r = pcall(f, s) if ok and type(r) == "string" then return r end end
				s = s:gsub("[^%w%+/=]", "")
				local out, n = {}, 0
				for i = 1, #s, 4 do
					local c1, c2, c3, c4 = s:byte(i, i + 3)
					local v = (D64[c1] or 0) * 262144 + (D64[c2] or 0) * 4096 + ((c3 and c3 ~= 61 and D64[c3] or 0) * 64) + ((c4 and c4 ~= 61 and D64[c4]) or 0)
					local ch = string.char(bit32.rshift(v, 16) % 256)
					if c3 and c3 ~= 61 then ch = ch .. string.char(bit32.rshift(v, 8) % 256) end
					if c4 and c4 ~= 61 then ch = ch .. string.char(v % 256) end
					n += 1
					out[n] = ch
					if n % 20000 == 0 then task.wait() end
				end
				return table.concat(out)
			end
			local function nf(n) local s = string.format("%.4f", n) s = s:gsub("0+$", "") s = s:gsub("%.$", "") if s == "" or s == "-0" then s = "0" end return s end
			local function clean(s) return (tostring(s):gsub("[|\r\n]", "_")) end
			local function fullName(o) local ok, r = pcall(function() return o:GetFullName() end) return ok and r or tostring(o) end

			local function dec(sc)
				if not decompile then return nil end
				local res
				local th = task.spawn(function() local ok, r = pcall(decompile, sc) res = (ok and type(r) == "string") and r or false end)
				local t0 = os.clock()
				while res == nil and os.clock() - t0 < 8 do task.wait(0.05) end
				if res == nil then pcall(task.cancel, th) end
				return type(res) == "string" and res or nil
			end

			local function mapName(n)
				n = tostring(n or ""):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
				if n == "" then n = (tostring(U.gameName or "map"):gsub("[^%w%-_ ]", ""):gsub("%s+$", "")) end
				if n == "" then n = "map" end
				return n:sub(1, 40) .. "_" .. os.date("%H%M%S")
			end

			local function buildCode(name)
				local lines, pidx, pmap = {}, 0, {}
				lines[1] = table.concat({ "H", "RVMAP1", clean(name), tostring(game.PlaceId), clean(U.gameName or ""), tostring(os.time()) }, "|")
				local skip = {}
				for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then skip[pl.Character] = true end end
				local cap = math.clamp(tonumber(state.mapCap) or 60000, 1000, 400000)
				local n = 0
				for _, d in ipairs(workspace:GetDescendants()) do
					n += 1
					if n % 1500 == 0 then task.wait() mapSay("Scanning workspace... " .. n) end
					if pidx >= cap then break end
					if d:IsA("BasePart") and not d:IsA("Terrain") then
						local bad = false
						local a = d
						while a and a ~= workspace do
							if skip[a] or (a.Name and a.Name:sub(1, 6) == "RVMap_") then bad = true break end
							a = a.Parent
						end
						if not bad and not (isMine and isMine(d)) then
							pidx += 1
							pmap[d] = pidx
							local cls = d.ClassName
							local cf = { d.CFrame:GetComponents() }
							for i = 1, #cf do cf[i] = nf(cf[i]) end
							local c = d.Color
							local flags = (d.Anchored and 1 or 0) + (d.CanCollide and 2 or 0) + (d.CanQuery and 4 or 0) + (d.CastShadow and 8 or 0)
							local shape, mesh, tex, msz = 1, "", "", ""
							if cls == "Part" then shape = d.Shape.Value
							elseif cls == "MeshPart" then
								pcall(function() mesh = d.MeshId tex = d.TextureID local ms = d.MeshSize msz = nf(ms.X) .. "," .. nf(ms.Y) .. "," .. nf(ms.Z) end)
							end
							lines[#lines + 1] = table.concat({ "P", clean(d.Name), cls, table.concat(cf, ","), nf(d.Size.X) .. "," .. nf(d.Size.Y) .. "," .. nf(d.Size.Z),
								math.floor(c.R * 255 + 0.5) .. "," .. math.floor(c.G * 255 + 0.5) .. "," .. math.floor(c.B * 255 + 0.5), d.Material.Value, nf(d.Transparency), nf(d.Reflectance), flags, shape, clean(mesh), clean(tex), msz }, "|")
							for _, ch in ipairs(d:GetChildren()) do
								if ch:IsA("Decal") or ch:IsA("Texture") then
									local cc = ch.Color3
									lines[#lines + 1] = table.concat({ "D", pidx, ch.ClassName, ch.Face.Value, clean(ch.Texture), nf(ch.Transparency), math.floor(cc.R * 255 + 0.5) .. "," .. math.floor(cc.G * 255 + 0.5) .. "," .. math.floor(cc.B * 255 + 0.5), ch:IsA("Texture") and (nf(ch.StudsPerTileU) .. "," .. nf(ch.StudsPerTileV)) or "" }, "|")
								elseif ch:IsA("Light") then
									local cc = ch.Color
									lines[#lines + 1] = table.concat({ "G", pidx, ch.ClassName, nf(ch.Brightness), ch:IsA("SurfaceLight") and nf(ch.Range) or nf(ch.Range), math.floor(cc.R * 255 + 0.5) .. "," .. math.floor(cc.G * 255 + 0.5) .. "," .. math.floor(cc.B * 255 + 0.5), ch:IsA("PointLight") and "0" or nf(ch.Angle) }, "|")
								elseif ch:IsA("SpecialMesh") then
									local sc2 = ch.Scale
									lines[#lines + 1] = table.concat({ "M", pidx, clean(ch.MeshId), clean(ch.TextureId), nf(sc2.X) .. "," .. nf(sc2.Y) .. "," .. nf(sc2.Z), ch.MeshType.Value }, "|")
								end
							end
						end
					end
				end
				local L = game:GetService("Lighting")
				local lp = {}
				for _, k in ipairs({ "Brightness", "ClockTime", "FogEnd", "FogStart", "GlobalShadows", "ExposureCompensation" }) do pcall(function() lp[#lp + 1] = k .. "=" .. tostring(L[k]) end) end
				for _, k in ipairs({ "Ambient", "OutdoorAmbient", "FogColor" }) do pcall(function() local c = L[k] lp[#lp + 1] = k .. "=" .. math.floor(c.R * 255 + 0.5) .. "," .. math.floor(c.G * 255 + 0.5) .. "," .. math.floor(c.B * 255 + 0.5) end) end
				lines[#lines + 1] = "L|" .. table.concat(lp, ";")
				local scripts = {}
				if state.mapScripts ~= false then
					local roots = { workspace, game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst"), game:GetService("StarterGui"), game:GetService("StarterPack"), game:GetService("StarterPlayer"), L }
					local cnt = 0
					for _, r in ipairs(roots) do
						for _, d in ipairs(r:GetDescendants()) do
							if (d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Script")) and cnt < 600 then
								cnt += 1
								mapSay("Decompiling scripts... " .. cnt .. "  " .. d.Name)
								local src = dec(d)
								if src and #src > 0 and #src < 400000 then
									scripts[#scripts + 1] = { path = fullName(d), cls = d.ClassName, src = src }
									lines[#lines + 1] = table.concat({ "S", d.ClassName, clean(fullName(d)), b64enc(src) }, "|")
								end
							end
						end
					end
				end
				local raw = table.concat(lines, "\n")
				local code
				if lz4compress and lz4decompress then
					local ok, z = pcall(lz4compress, raw)
					if ok and type(z) == "string" then code = "RVMAP1:1:" .. #raw .. ":" .. b64enc(z) end
				end
				if not code then code = "RVMAP1:0:" .. #raw .. ":" .. b64enc(raw) end
				return code, pidx, scripts
			end

			local function saveRbxl(name)
				local fn = saveinstance or (syn and syn.saveinstance)
				if not fn then return false, "saveinstance is not supported by this executor" end
				local tries = {
					function() return fn({ FileName = name, Decompile = true, DecompileTimeout = 10, NilInstances = false, SavePlayers = false }) end,
					function() return fn({ FilePath = name }) end,
					function() return fn() end,
				}
				local lastE
				for _, t in ipairs(tries) do
					local ok, e = pcall(t)
					if ok then return true end
					lastE = e
				end
				return false, tostring(lastE)
			end

			local mapList
			local function mapRefresh() if mapList and mapList.refresh then mapList.refresh() end end
			local function doSave(name, mode)
				if MAPS.busy then mapSay("Already working...") return end
								MAPS.busy = true
				name = mapName(name)
				task.spawn(function()
					local okAll, err = pcall(function()
						local msg = {}
						if mode == "code" or mode == "all" then
							local code, parts, scripts = buildCode(name)
							ensureDir()
							local saved = false
							if fsOk() then saved = pcall(writefile, MAPDIR .. "/" .. name .. ".rvmap", code) end
							if saved and #scripts > 0 then
								local sd = MAPDIR .. "/" .. name .. "_scripts"
								pcall(makefolder, sd)
								for i, s in ipairs(scripts) do
									pcall(writefile, sd .. "/" .. string.format("%03d_", i) .. (s.path:gsub("[^%w%._%-]", "_")):sub(1, 90) .. ".lua", "-- " .. s.path .. " (" .. s.cls .. ")\n" .. s.src)
								end
							end
							local copied = false
							if setclipboard and #code < 3000000 then copied = pcall(setclipboard, code) end
							msg[#msg + 1] = string.format("%d parts, %d scripts, code %.1f KB%s%s", parts, #scripts, #code / 1024, saved and (" -> " .. MAPDIR .. "/" .. name .. ".rvmap") or " (no file API)", copied and ", copied to clipboard" or (", too big/no clipboard: share the file"))
						end
						if mode == "rbxl" or mode == "all" then
							mapSay("Running saveinstance...")
							local ok, e = saveRbxl(name)
							msg[#msg + 1] = ok and ("rbxl saved as " .. name .. ".rbxl (executor workspace)") or ("rbxl failed: " .. tostring(e))
						end
						mapSay(table.concat(msg, "  |  "))
					end)
					if not okAll then mapSay("Save failed: " .. tostring(err)) end
					MAPS.busy = false
					mapRefresh()
				end)
			end

			local MATV, SHAPEV = {}, {}
			for _, m in ipairs(Enum.Material:GetEnumItems()) do MATV[m.Value] = m end
			for _, m in ipairs(Enum.PartType:GetEnumItems()) do SHAPEV[m.Value] = m end
			local FACEV, MESHV = {}, {}
			for _, m in ipairs(Enum.NormalId:GetEnumItems()) do FACEV[m.Value] = m end
			for _, m in ipairs(Enum.MeshType:GetEnumItems()) do MESHV[m.Value] = m end
			local PARTCLS = { Part = true, WedgePart = true, CornerWedgePart = true, TrussPart = true, Seat = true, VehicleSeat = true, SpawnLocation = true }
			local loadedFolder
			local function unloadMap()
				if loadedFolder then pcall(function() loadedFolder:Destroy() end) loadedFolder = nil mapSay("Map removed.") end
				for _, c in ipairs(workspace:GetChildren()) do if c.Name:sub(1, 6) == "RVMap_" then pcall(function() c:Destroy() end) end end
			end
			local function rgb(s) local r, g, b = tostring(s):match("(%d+),(%d+),(%d+)") return Color3.fromRGB(tonumber(r) or 255, tonumber(g) or 255, tonumber(b) or 255) end
			local function vec(s) local x, y, z = tostring(s):match("([%-%d%.eE]+),([%-%d%.eE]+),([%-%d%.eE]+)") return tonumber(x), tonumber(y), tonumber(z) end
			local function loadCode(code, tag)
				if MAPS.busy then mapSay("Already working...") return end
								MAPS.busy = true
				task.spawn(function()
					local ok, err = pcall(function()
						code = tostring(code):gsub("%s+", "")
						local mode, size, payload = code:match("^RVMAP1:(%d):(%d+):(.+)$")
						if not mode then mapSay("Not a RenVersal map code.") return end
						mapSay("Decoding...")
						local raw = b64dec(payload)
						if mode == "1" then
							if not lz4decompress then mapSay("This code is lz4-compressed but your executor has no lz4decompress.") return end
							local ok2, r = pcall(lz4decompress, raw, tonumber(size))
							if not ok2 or type(r) ~= "string" then mapSay("lz4 decompress failed.") return end
							raw = r
						end
						unloadMap()
						local folder = Instance.new("Folder")
						folder.Name = "RVMap_" .. tostring(tag or "loaded")
						folder.Parent = workspace
						loadedFolder = folder
						local parts, n, cnt, sdir = {}, 0, 0, nil
						local lightCfg
						for line in raw:gmatch("[^\n]+") do
							local f = string.split(line, "|")
							local k = f[1]
							if k == "P" then
								local cls = PARTCLS[f[3]] and f[3] or "Part"
								local p = Instance.new(cls)
								p.Name = f[2]
								pcall(function()
									local sx, sy, sz = vec(f[5])
									p.Size = Vector3.new(sx or 1, sy or 1, sz or 1)
									local c = {}
									for num in tostring(f[4]):gmatch("[^,]+") do c[#c + 1] = tonumber(num) or 0 end
									if #c == 12 then p.CFrame = CFrame.new(table.unpack(c)) elseif #c >= 3 then p.CFrame = CFrame.new(c[1], c[2], c[3]) end
									p.Color = rgb(f[6])
									p.Material = MATV[tonumber(f[7])] or Enum.Material.Plastic
									p.Transparency = tonumber(f[8]) or 0
									p.Reflectance = tonumber(f[9]) or 0
									local fl = tonumber(f[10]) or 3
									p.Anchored = true
									p.CanCollide = bit32.band(fl, 2) ~= 0
									p.CanQuery = bit32.band(fl, 4) ~= 0
									p.CastShadow = bit32.band(fl, 8) ~= 0
									p.TopSurface = Enum.SurfaceType.Smooth
									p.BottomSurface = Enum.SurfaceType.Smooth
									if cls == "Part" and SHAPEV[tonumber(f[11])] then p.Shape = SHAPEV[tonumber(f[11])] end
									if f[3] == "MeshPart" and f[12] and f[12] ~= "" then
										local sm = Instance.new("SpecialMesh")
										sm.MeshType = Enum.MeshType.FileMesh
										sm.MeshId = f[12]
										sm.TextureId = f[13] or ""
										local mx, my, mz = vec(f[14])
										if mx and mx > 0 and my > 0 and mz > 0 then sm.Scale = Vector3.new((sx or 1) / mx, (sy or 1) / my, (sz or 1) / mz) end
										sm.Parent = p
									end
								end)
								p.Parent = folder
								cnt += 1
								parts[cnt] = p
								if cnt % 250 == 0 then mapSay("Building parts... " .. cnt) task.wait() end
							elseif k == "D" and parts[tonumber(f[2])] then
								pcall(function()
									local d = Instance.new(f[3] == "Texture" and "Texture" or "Decal")
									d.Face = FACEV[tonumber(f[4])] or Enum.NormalId.Front
									d.Texture = f[5] or ""
									d.Transparency = tonumber(f[6]) or 0
									d.Color3 = rgb(f[7])
									if d.ClassName == "Texture" and f[8] and f[8] ~= "" then local u, v = tostring(f[8]):match("([%-%d%.]+),([%-%d%.]+)") d.StudsPerTileU = tonumber(u) or 2 d.StudsPerTileV = tonumber(v) or 2 end
									d.Parent = parts[tonumber(f[2])]
								end)
							elseif k == "G" and parts[tonumber(f[2])] then
								pcall(function()
									local cl = (f[3] == "SpotLight" or f[3] == "SurfaceLight" or f[3] == "PointLight") and f[3] or "PointLight"
									local l = Instance.new(cl)
									l.Brightness = tonumber(f[4]) or 1
									l.Range = tonumber(f[5]) or 8
									l.Color = rgb(f[6])
									if cl ~= "PointLight" then l.Angle = tonumber(f[7]) or 90 end
									l.Parent = parts[tonumber(f[2])]
								end)
							elseif k == "M" and parts[tonumber(f[2])] then
								pcall(function()
									local sm = Instance.new("SpecialMesh")
									sm.MeshType = MESHV[tonumber(f[6])] or Enum.MeshType.FileMesh
									sm.MeshId = f[3] or ""
									sm.TextureId = f[4] or ""
									local sx, sy, sz = vec(f[5])
									if sx then sm.Scale = Vector3.new(sx, sy, sz) end
									sm.Parent = parts[tonumber(f[2])]
								end)
							elseif k == "L" then
								lightCfg = f[2]
							elseif k == "S" and fsOk() then
								sdir = sdir or (MAPDIR .. "/" .. tostring(tag or "loaded") .. "_scripts")
								if not isfolder(sdir) then pcall(makefolder, sdir) end
								n += 1
								pcall(writefile, sdir .. "/" .. string.format("%03d_", n) .. (tostring(f[3]):gsub("[^%w%._%-]", "_")):sub(1, 90) .. ".lua", "-- " .. tostring(f[3]) .. " (" .. tostring(f[2]) .. ")\n" .. b64dec(f[4] or ""))
							end
						end
						if lightCfg and state.mapLight then
							local L = game:GetService("Lighting")
							for kv in tostring(lightCfg):gmatch("[^;]+") do
								local key, val = kv:match("^(%w+)=(.+)$")
								if key then
									pcall(function()
										if val:find(",") then L[key] = rgb(val)
										elseif val == "true" or val == "false" then L[key] = (val == "true")
										else L[key] = tonumber(val) end
									end)
								end
							end
						end
						mapSay(string.format("Loaded %d parts into workspace.%s  (client only; scripts are %s)", cnt, "", sdir and ("saved to " .. sdir .. ", not executed") or "not included"))
					end)
					if not ok then mapSay("Load failed: " .. tostring(err)) end
					MAPS.busy = false
				end)
			end
			local function readClip()
				for _, nm in ipairs({ "getclipboard", "get_clipboard", "readclipboard", "fromclipboard" }) do
					local f = getgenv and getgenv()[nm]
					if type(f) == "function" then local ok, v = pcall(f) if ok and type(v) == "string" and v ~= "" then return v end end
				end
				if syn and type(syn.get_clipboard) == "function" then local ok, v = pcall(syn.get_clipboard) if ok then return v end end
			end
			local function fileCode(name)
				if not fsOk() then return nil end
				local p = MAPDIR .. "/" .. name .. ".rvmap"
				if isfile and isfile(p) then local ok, r = pcall(readfile, p) if ok then return r end end
				if isfile and isfile(name) then local ok, r = pcall(readfile, name) if ok then return r end end
			end
			local function loadAny(arg)
				arg = tostring(arg or "")
				if arg:sub(1, 7) == "RVMAP1:" then return loadCode(arg, "shared") end
				if arg ~= "" then
					local c = fileCode(arg)
					if not c then mapSay("No saved map named '" .. arg .. "'.") return end
					return loadCode(c, arg)
				end
				local c = readClip()
				if not c then mapSay("Clipboard is empty or unreadable. Copy a map code first.") return end
				loadCode(c, "clipboard")
			end
			U.mapSave, U.mapLoad, U.mapUnload = doSave, loadAny, unloadMap

			local mapNameBox = textRow2("Map name (optional)", "", "auto: game name", function() end, 150)
			button("Save map  (code + scripts + .rbxl)", function() doSave(mapNameBox.Text, "all") end, true)
			button("Save code only (faster)", function() doSave(mapNameBox.Text, "code") end)
			button("Save .rbxl only (saveinstance)", function() doSave(mapNameBox.Text, "rbxl") end)
			button("Load map from clipboard code", function() loadAny("") end)
			button("Remove loaded map", function() unloadMap() end)
			switchRow(sc, nxt(), "Include client scripts (decompile)", "mapScripts", function() end)
			switchRow(sc, nxt(), "Apply saved lighting on load", "mapLight", function() end)
			sliderRow(sc, nxt(), "Max parts", 5000, 300000, function() return tonumber(state.mapCap) or 60000 end, function(v) state.mapCap = math.floor(v / 1000) * 1000 saveSoon() end, function(v) return math.floor(v / 1000) .. "k" end)
			mapList = { holder = listHold() }
			function mapList.refresh()
				for _, c in ipairs(mapList.holder:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
				if not (listfiles and isfolder and isfolder(MAPDIR)) then return end
				local ok, files = pcall(listfiles, MAPDIR)
				if not ok then return end
				local i = 0
				for _, fpath in ipairs(files) do
					local nm = tostring(fpath):match("([^/\\]+)%.rvmap$")
					if nm then
						i += 1
						local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, LayoutOrder = i }, mapList.holder)
						corner(r, 9)
						lab(r, nm, 10, FONTK, TXT, UDim2.fromOffset(8, 0), UDim2.new(1, -150, 1, 0)).TextTruncate = Enum.TextTruncate.AtEnd
						miniBtn(r, -88, 40, "Load", SURF2, function() loadAny(nm) end)
						miniBtn(r, -46, 40, "Code", SURF2, function() local c = fileCode(nm) if c and setclipboard then pcall(setclipboard, c) mapSay("Code copied (" .. math.floor(#c / 1024) .. " KB)") end end)
						miniBtn(r, -4, 36, "X", C3(150, 55, 62), function() if delfile then pcall(delfile, MAPDIR .. "/" .. nm .. ".rvmap") end mapList.refresh() end)
					end
				end
			end
			button("Refresh saved maps", function() mapList.refresh() end)
			pcall(mapList.refresh)

			-- ---------- UI micro interactions ----------
			hdr("UI MICRO-INTERACTIONS")
			local MF = { seen = setmetatable({}, { __mode = "k" }) }
			-- micro effect ONLY on click / tap (no hover effect): transparency (or text / icon transparency) changes slightly then returns
			local function fxBtn(b)
				if MF.seen[b] or not (b:IsA("TextButton") or b:IsA("ImageButton")) then return end
				MF.seen[b] = true
				local info = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				local down, prop, base, pressed = false, nil, 0, 0
				local function press()
					if down or not state.microFx then return end
					local p, amt
					if b.BackgroundTransparency < 0.95 then p, amt = "BackgroundTransparency", 0.16
					elseif b:IsA("ImageButton") then p, amt = "ImageTransparency", 0.3
					elseif b.Text ~= "" then p, amt = "TextTransparency", 0.35 end
					if not p then return end
					down, prop, base = true, p, b[p]
					pressed = math.min(1, base + amt)
					TweenService:Create(b, info, { [p] = pressed }):Play()
				end
				local function release()
					if not down then return end
					down = false
					local cur = b[prop]
					if cur < math.min(base, pressed) - 0.03 or cur > math.max(base, pressed) + 0.03 then return end -- changed by another script while pressed: don't overwrite
					TweenService:Create(b, info, { [prop] = base }):Play()
				end
				b.MouseButton1Down:Connect(press)
				b.MouseButton1Up:Connect(release)
				b.MouseLeave:Connect(release)
				b.InputEnded:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then release() end
				end)
			end
			U.microFx = function()
				task.spawn(function()
					local n = 0
					for _, d in ipairs(panel:GetDescendants()) do
						fxBtn(d)
						n += 1
						if n % 200 == 0 then task.wait() end
					end
				end)
			end
			panel.DescendantAdded:Connect(function(d) if d:IsA("TextButton") then task.defer(fxBtn, d) end end)
			switchRow(sc, nxt(), "Button click effect (slight transparency change, no hover)", "microFx", function() end)
			U.microFx()

			U.cmdPackD = function(addCmd, toggleCmd, say2)
				addCmd("fflag", ";fflag <name> <value>", "set a client FFlag", function(args)
					if not args[1] or not args[2] then say2("Usage: ;fflag <name> <value>") return end
					say2(setFlag(args[1], table.concat(args, " ", 2)) and ("Set " .. args[1]) or "setfflag not available")
				end)
				addCmd("sky", ";sky <off/stars/black/custom>", "change sky mode", function(args)
					local m = args[1] and args[1]:lower()
					if not table.find(SKM, m) then say2("Usage: ;sky off|stars|black|custom") return end
					state.skyMode = m saveSoon() skyApply() say2("Sky: " .. m)
				end)
				addCmd("polish", ";polish [on/off]", "shiny clean floors", function(args)
					local a = args[1] and args[1]:lower()
					local on = (a == "on") or (a == nil and not state.polish)
					U.polishSet(on) pcall(syncAll) say2("Polish " .. (on and "ON" or "OFF"))
				end)
				addCmd("savemap", ";savemap [all|code|rbxl] [name]", "save the whole map as RV code (+scripts) and/or .rbxl", function(args)
					local mode = args[1] and args[1]:lower()
					local nm
					if mode == "all" or mode == "code" or mode == "rbxl" then nm = args[2] else nm = args[1] mode = "all" end
					doSave(nm, mode) say2("Saving map... (see Settings > World Graphics > Map)")
				end, { "save_map", "mapsave" })
				addCmd("loadmap", ";loadmap [name|code]", "load a saved RV map (no arg = clipboard code)", function(args) loadAny(args[1]) say2("Loading map...") end, { "load_map", "maploadrv" })
				addCmd("unloadmap", ";unloadmap", "remove the loaded RV map", function() unloadMap() say2("Map removed") end)
				addCmd("maps", ";maps", "list saved maps", function()
					local o = {}
					if listfiles and isfolder and isfolder(MAPDIR) then
						for _, fp in ipairs(listfiles(MAPDIR)) do local n2 = tostring(fp):match("([^/\\]+)%.rvmap$") if n2 then o[#o + 1] = n2 end end
					end
					say2(#o > 0 and table.concat(o, ", ") or "No saved maps")
				end)
				addCmd("physguard", ";physguard [on/off]", "physics fling safeguard", function(args)
					local a = args[1] and args[1]:lower()
					local on = (a == "on") or (a == nil and not state.phys)
					U.physGuard(on) pcall(syncAll) say2("Physics safeguard " .. (on and "ON" or "OFF"))
				end)
			end
		end)()
		task.delay(1, function() if alive() then U.init() end end)
	end

	-- ===== CREATOR PANEL =====
	function __rvT1_3.__buildCreator()
		if not isCreator then return end
		pageCreator = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, body)
		local function can(f) return isOwner or guestPerm[f] == true end
		U.canTroll = function() return can("troll") end
		local cSub = isOwner and "SAccess" or (can("online") and "Online" or can("find") and "Find" or can("broadcast") and "Broadcast" or can("tools") and "Tools" or "Executions")
		local cBtns = {}
		local function styleC()
			for n, b in pairs(cBtns) do
				b.BackgroundColor3 = (n == cSub) and TXT or SURF
				b.TextColor3 = (n == cSub) and INK or DIM
			end
		end
		restyle[#restyle + 1] = styleC
		local pillBar = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new() }, pageCreator)
		local function pill(text, x, y, w)
			local b = mk("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 28), BackgroundColor3 = SURF, Text = text, Font = FONTB, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false }, y == 0 and pillBar or pageCreator)
			corner(b, 14)
			return b
		end
		local list = scroller(pageCreator, UDim2.fromOffset(0, 108), UDim2.new(1, 0, 1, -108))
		local info = lab(pageCreator, "", 10, FONT, DIM, UDim2.fromOffset(2, 68), UDim2.new(1, -4, 0, 36))
		info.TextWrapped = true
		info.TextYAlignment = Enum.TextYAlignment.Top
		local function say(t) info.Text = t end
		local ord = 0
		local function nextOrd()
			ord += 1
			return ord
		end
		local function esc(s)
			s = tostring(s):gsub("&", "&amp;")
			s = s:gsub("<", "&lt;")
			return (s:gsub(">", "&gt;"))
		end
		local function userRow(uid, display, name, r1, r2)
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
			corner(f, 10)
			local av = mk("ImageLabel", { Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(uid) .. "&w=150&h=150" }, f)
			corner(av, 19)
			local tier = U.tierOf(uid)
			if tier ~= "Free" then
				local st = U.tierStyle[tier]
				local pt = mk("TextLabel", { Position = UDim2.fromOffset(4, 1), Size = UDim2.fromOffset(46, 11), BackgroundColor3 = st.bg, Text = st.text, Font = FONTK, TextSize = 7, TextColor3 = st.ink, ZIndex = 5 }, f)
				corner(pt, 5)
				mk("UIStroke", { Color = st.edge, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, pt)
			end
			if tonumber(uid) and tostring(uid) ~= tostring(player.UserId) then
				local dmB = mk("TextButton", { Position = UDim2.fromOffset(30, 34), Size = UDim2.fromOffset(20, 16), BackgroundColor3 = C3(64, 150, 255), Text = "DM", Font = FONTK, TextSize = 8, TextColor3 = WHITE, AutoButtonColor = false, ZIndex = 4 }, f)
				corner(dmB, 8)
				dmB.MouseButton1Click:Connect(function() click() if U.chatDMByRid then U.chatDMByRid(tonumber(uid), display or name) end end)
			end
			local nl = lab(f, "", 13, FONTK, TXT, UDim2.fromOffset(54, 6), UDim2.new(0.6, -54, 0, 20))
			nl.RichText, nl.Text, nl.TextTruncate = true, U.tierName(uid, display or name), Enum.TextTruncate.AtEnd
			lab(f, "@" .. tostring(name or "?") .. "  \u{2022}  ID " .. tostring(uid), 10, FONT, DIM, UDim2.fromOffset(54, 28), UDim2.new(0.62, -54, 0, 16))
			acc(lab(f, r1, 13, FONTK, TXT, UDim2.new(0.6, 0, 0, 6), UDim2.new(0.4, -10, 0, 20), RIGHT), "TextColor3")
			lab(f, r2, 10, FONT, DIM, UDim2.new(0.5, 0, 0, 28), UDim2.new(0.5, -10, 0, 16), RIGHT)
			-- creator-only access: click a player (Online, History, etc.) = see approximate location (only if that player allows it)
			if isOwner and tostring(uid) ~= tostring(player.UserId) and tonumber(uid) then
				local gb = mk("TextButton", { Size = UDim2.new(0, 140, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 2 }, f)
				gb.MouseButton1Click:Connect(function()
					click()
					if not isOwner then return end
					local nm = tostring(display or name or uid)
					U.geoShow(nm, "Loading...")
					task.spawn(function()
						local d, ok = U.fb("GET", "geo/" .. uid)
						if ok and type(d) == "table" and d.c then
							U.geoShow(nm, "Country: " .. tostring(d.c) .. "\nProvinsi / pulau: " .. tostring(d.r or "?") .. "\nKota: " .. tostring(d.y or "?") .. "\n(" .. os.date("%d/%m %H:%M", tonumber(d.t) or 0) .. ")")
						else
							U.geoShow(nm, "This player hasn't shared their location.")
						end
					end)
				end)
			end
			return f
		end
		local function emptyNote(t)
			local l = lab(list, t, 12, FONT, DIM, nil, UDim2.new(1, 0, 0, 40))
			l.LayoutOrder = nextOrd()
			l.TextWrapped = true
		end
		local function entryCard(f)
			local w = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 18) }, w)
			local t = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = SURF2, RichText = true, TextWrapped = true, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, Text = string.format('<b>[%s]</b>  <font color="#8A94A6">%s%s</font>\n%s', esc(f.cat), os.date("%d/%m %H:%M", f.t or 0), f.named and "" or "  (anonim)", esc(f.text)) }, w)
			corner(t, 8)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, t)
		end
		local renderTok, annDraft, demoOn = 0, "", false
		local lookDraft, lookRes, accDraft, accDur, accCustom = "", nil, "", 3, ""
		local lookItems, lookItemsUid
		local manDraft = ""
		local lookErr, lookCands = "", nil
		local psDraft, psRes, psErr, psBusy = "", nil, "", false

		local friendsCache, friendsSig
		local fTick, fFetching = 0, false
		local function friendsSigOf(arr)
			local t = {}
			for _, f in ipairs(arr) do t[#t + 1] = tostring(f.uid) .. tostring(f.place) .. tostring(f.job) end
			return #arr .. "|" .. table.concat(t, ",")
		end
		local function fmtDur(s)
			if s >= 86400 then return math.floor(s / 86400) .. " days " .. math.floor(s % 86400 / 3600) .. " hr" end
			if s >= 3600 then return math.floor(s / 3600) .. " hr " .. math.floor(s % 3600 / 60) .. " mnt" end
			return math.max(1, math.floor(s / 60)) .. " minutes"
		end
		local onlineCache, onlineSig, fetching = nil, "", false
		local onlineQ, onlineBox = "", nil
		local function onlineSigOf(arr)
			local t = {}
			for _, it in ipairs(arr) do t[#t + 1] = tostring(it.uid) .. tostring(it.g) end
			return #arr .. "|" .. table.concat(t, ",")
		end
		local function cbtn(text, fn, h)
			local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, h or 32), BackgroundColor3 = SURF, Text = text, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = nextOrd() }, list)
			corner(b, 10)
			b.MouseButton1Click:Connect(function() click() fn(b) end)
			return b
		end
		local ckPop
		local function ckPopup()
			if ckPop and ckPop.Parent then ckPop:Destroy() ckPop = nil return end
			local pop = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(370, 400), BackgroundColor3 = BG, ZIndex = 230 }, gui)
			ckPop = pop
			corner(pop, 16)
			mk("UIStroke", { Color = WHITE, Transparency = 0.5, Thickness = 1.5 }, pop)
			local ttl = lab(pop, "", 14, FONTK, TXT, UDim2.fromOffset(14, 10), UDim2.new(1, -60, 0, 22))
			local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = SURF2, Text = "X", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, pop)
			corner(xb, 14)
			xb.MouseButton1Click:Connect(function() click() pop:Destroy() ckPop = nil end)
			local sb = mk("TextBox", { Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -24, 0, 32), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search username...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT }, pop)
			corner(sb, 10)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, sb)
			local lst = scroller(pop, UDim2.fromOffset(10, 80), UDim2.new(1, -20, 1, -134))
			local delAll = mk("TextButton", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -10), Size = UDim2.new(1, -24, 0, 34), BackgroundColor3 = C3(150, 55, 62), Text = "Delete all cookies", Font = FONTK, TextSize = 12, TextColor3 = WHITE, AutoButtonColor = false }, pop)
			corner(delAll, 12)
			local armed = false
			local function render()
				for _, c in ipairs(lst:GetChildren()) do if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end end
				local cl = U.ckLoad()
				ttl.Text = "Cookie list (" .. #cl .. ")"
				local q = sb.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
				local shown = 0
				for i, e in ipairs(cl) do
					local nm = tostring(e.n or "?")
					if q == "" or nm:lower():find(q, 1, true) or (e.c and e.c:sub(-6):lower():find(q, 1, true)) then
						shown += 1
						local on = (e.c ~= nil and U.cookie == e.c)
						local rowF = mk("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = SURF, LayoutOrder = i }, lst)
						corner(rowF, 10)
						lab(rowF, (on and "ON " or "") .. nm .. "  \u{2022}  " .. U.ago(e.t), 12, FONTB, on and C3(70, 220, 120) or TXT, UDim2.fromOffset(10, 2), UDim2.new(1, -184, 0, 18)).TextTruncate = Enum.TextTruncate.AtEnd
						lab(rowF, e.c and ("..." .. e.c:sub(-6)) or "Locked: saved on another account", 10, FONT, DIM, UDim2.fromOffset(10, 20), UDim2.new(1, -184, 0, 14))
						do
							local cpb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -108, 0.5, 0), Size = UDim2.fromOffset(60, 24), BackgroundColor3 = SURF2, Text = "Copy", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, rowF)
							corner(cpb, 12)
							cpb.MouseButton1Click:Connect(function()
								click()
								local okC = e.c and copyText(e.c)
								cpb.Text = okC and "Copied" or "Failed"
								task.delay(1.6, function() if cpb.Parent then cpb.Text = "Copy" end end)
							end)
						end
						local ub = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0), Size = UDim2.fromOffset(58, 24), BackgroundColor3 = SURF2, Text = on and "Active" or "Use", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, rowF)
						corner(ub, 12)
						ub.MouseButton1Click:Connect(function()
							click()
							local okU, nm2 = U.ckUse(i)
							say(okU and ("Cookie " .. tostring(nm2) .. " used.") or "Failed.")
							render()
						end)
						local db = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(30, 24), BackgroundColor3 = C3(150, 55, 62), Text = "X", Font = FONTB, TextSize = 11, TextColor3 = WHITE, AutoButtonColor = false }, rowF)
						corner(db, 12)
						db.MouseButton1Click:Connect(function() click() U.ckDel(i) render() end)
					end
				end
				if shown == 0 then
					local l = lab(lst, (#cl == 0) and "No saved cookie yet." or "Nothing matched.", 12, FONT, DIM, nil, UDim2.new(1, 0, 0, 30))
					l.LayoutOrder = 1
				end
			end
			sb:GetPropertyChangedSignal("Text"):Connect(render)
			delAll.MouseButton1Click:Connect(function()
				click()
				if not armed then
					armed = true
					delAll.Text = "Sure? Click again to delete all"
					task.delay(3, function() armed = false if delAll.Parent then delAll.Text = "Delete all cookies" end end)
					return
				end
				armed = false
				U.ckClear()
				U.setCookie("")
				delAll.Text = "Delete all cookies"
				render()
				say("All cookies deleted.")
				if cSub == "Find" then renderCreator() end
			end)
			render()
		end
		local function bigNote(t, h)
			local l = lab(list, t, 11, FONT, DIM, nil, UDim2.new(1, 0, 0, h or 60))
			l.LayoutOrder = nextOrd()
			l.TextWrapped = true
			l.TextYAlignment = Enum.TextYAlignment.Top
			return l
		end
		-- ===== GAME BROWSER: Roblox-style game home (search, swipe-right carousel, load more, game icons) =====
		U.gbs = U.gbs or { q = "", n = 20, rows = {}, sel = nil, built = false, scroll = {}, sid = HttpService:GenerateGUID(false) }
		local GB = U.gbs
		local GBA = { -- popular abbreviations -> full names (automatic acronyms like mm2 / ps99 / tsb are also recognized)
			mm2 = "murder mystery 2", jb = "jailbreak", ps99 = "pet simulator 99", bf = "blox fruits", tds = "tower defense simulator",
			dti = "dress to impress", tsb = "the strongest battlegrounds", aot = "attack on titan", sol = "sols rng", bb = "blade ball",
			gag = "grow a garden", sab = "steal a brainrot", nitf = "99 nights in the forest", ["99nitf"] = "99 nights in the forest",
			bss = "bee swarm simulator", ph = "phantom forces", rh = "royale high", lt2 = "lumber tycoon 2", adm = "adopt me", ttd = "toilet tower defense",
		}
		local function gbGet(url)
			local res
			local ok, r1 = pcall(function() return __rvT1_1.get(url) end)
			if ok and type(r1) == "string" and #r1 > 0 then res = r1 end
			if not res then
				local req = httpReq()
				if req then
					local ok2, r = pcall(req, { Url = url, Method = "GET" })
					if ok2 and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then res = r.Body end
				end
			end
			if not res then return nil end
			local okJ, d = pcall(function() return HttpService:JSONDecode(res) end)
			if okJ and type(d) == "table" then return d end
		end
		local function gbNorm(s) return (tostring(s or ""):lower():gsub("[^%w]", "")) end
		local function gbClean(name)
			name = tostring(name or "")
			name = name:gsub("%b[]", ""):gsub("%b()", ""):gsub("[\128-\255]", "")
			return (name:gsub("^%s+", ""):gsub("%s+$", ""))
		end
		local function gbAcr(name)
			local out = ""
			for w in gbClean(name):lower():gmatch("%w+") do
				if w:match("^%d+$") then out = out .. w else out = out .. w:sub(1, 1) end
			end
			return out
		end
		local function gbFmt(n)
			n = tonumber(n) or 0
			if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
			if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
			return tostring(math.floor(n))
		end
		local function gbHue(s)
			local h = 0
			for i = 1, #s do h = (h * 31 + s:byte(i)) % 360 end
			return Color3.fromHSV(h / 360, 0.5, 0.55)
		end
		local function gbFull(q)
			local k = q:lower():gsub("%s+", "")
			return GBA[k] or GBA[q:lower()]
		end
		-- match score: exact name > abbreviation (mm2) > alias > prefix > contains > word match, plus popularity bonus
		local function gbScore(g, q)
			local nq = gbNorm(q)
			if nq == "" then return 0 end
			local nn = gbNorm(gbClean(g.name))
			local full = gbFull(q)
			local nf = full and gbNorm(full) or nil
			local s
			if nn == nq then s = 1000
			elseif gbAcr(g.name) == nq then s = 950
			elseif nf and nn == nf then s = 940
			elseif nf and nn:find(nf, 1, true) then s = 880
			elseif nn:sub(1, #nq) == nq then s = 800
			elseif nn:find(nq, 1, true) then s = 600
			else
				local hit, tot = 0, 0
				for w in q:lower():gmatch("%w+") do
					tot = tot + 1
					if nn:find(w, 1, true) then hit = hit + 1 end
				end
				s = tot > 0 and (400 * hit / tot) or 0
			end
			return s + math.log10((g.playing or 0) + 1) * 25 + (((g.likePct or 0) >= 80) and 10 or 0)
		end
		local function gbRec(g)
			local up, dn = tonumber(g.totalUpVotes) or 0, tonumber(g.totalDownVotes) or 0
			return {
				uid = tonumber(g.universeId), pid = tonumber(g.placeId or g.rootPlaceId), name = tostring(g.name or "?"),
				playing = tonumber(g.playerCount or g.playing) or 0, likePct = (up + dn) > 0 and math.floor(up / (up + dn) * 100 + 0.5) or nil,
				creator = g.creatorName or g.builder,
			}
		end
		local function gbRender()
			if GB.rt then return end
			GB.rt = true
			task.delay(0.2, function()
				GB.rt = false
				if alive() and cSub == "Find" then renderCreator() end
			end)
		end
		local function gbSorts()
			if GB.sorts and #GB.sorts > 0 then return GB.sorts end
			local d = gbGet("https://games.roblox.com/v1/games/sorts?gameSortsContext=GamesDefaultSorts")
			local out = {}
			if d and type(d.sorts) == "table" then
				for _, s in ipairs(d.sorts) do
					if s.token and s.displayName and #out < 5 then out[#out + 1] = { token = s.token, title = tostring(s.displayName) } end
				end
			end
			GB.sorts = out
			return out
		end
		local function gbOmni(q, token)
			local url = "https://apis.roblox.com/search-api/omni-search?searchQuery=" .. HttpService:UrlEncode(q) .. "&pageToken=" .. HttpService:UrlEncode(token or "") .. "&sessionId=" .. GB.sid .. "&pageType=all"
			local d = gbGet(url)
			if not d or type(d.searchResults) ~= "table" then return nil end
			local out = {}
			for _, grp in ipairs(d.searchResults) do
				if tostring(grp.contentGroupType) == "Game" and type(grp.contents) == "table" then
					for _, c in ipairs(grp.contents) do out[#out + 1] = c end
				end
			end
			local nxt = d.nextPageToken
			if type(nxt) ~= "string" or nxt == "" then nxt = nil end
			return out, nxt
		end
		-- muat n game ke satu baris (aman dipanggil berulang untuk "Load more")
		local function gbLoad(row, n)
			if row.loading or row.dead then return end
			row.loading, row.err = true, false
			task.spawn(function()
				local ok, e = pcall(function()
					n = math.clamp(n, 5, 60)
					if row.kind == "sort" then
						local d = gbGet("https://games.roblox.com/v1/games/list?model.sortToken=" .. HttpService:UrlEncode(row.token) .. "&model.startRows=" .. row.start .. "&model.maxRows=" .. n)
						if not d or type(d.games) ~= "table" then row.err, row.more = true, false return end
						for _, g in ipairs(d.games) do
							local r = gbRec(g)
							if r.uid and not row.ids[r.uid] then row.ids[r.uid] = true row.items[#row.items + 1] = r end
						end
						row.start = row.start + #d.games
						row.more = #d.games >= n and d.hasMoreRows ~= false
					else
						row.buf = row.buf or {}
						local guard = 0
						while #row.buf < n and guard < 6 do
							guard = guard + 1
							local progressed = false
							for _, qq in ipairs(row.qs) do
								if not row.done[qq] and not row.dead then
									local lst, nxt = gbOmni(qq, row.tok[qq])
									if not lst then
										-- cadangan: endpoint pencarian lama
										local d = gbGet("https://games.roblox.com/v1/games/list?model.keyword=" .. HttpService:UrlEncode(qq) .. "&model.startRows=" .. (row.start[qq] or 0) .. "&model.maxRows=" .. n)
										if d and type(d.games) == "table" and #d.games > 0 then
											for _, g in ipairs(d.games) do
												local r = gbRec(g)
												if r.uid and not row.ids[r.uid] then row.ids[r.uid] = true row.buf[#row.buf + 1] = r end
											end
											row.start[qq] = (row.start[qq] or 0) + #d.games
											progressed = true
										else
											row.done[qq] = true
										end
									else
										for _, c in ipairs(lst) do
											local r = gbRec(c)
											if r.uid and not row.ids[r.uid] then row.ids[r.uid] = true row.buf[#row.buf + 1] = r end
										end
										row.tok[qq] = nxt
										if not nxt then row.done[qq] = true end
										progressed = true
									end
								end
							end
							if not progressed then break end
						end
						for _, r in ipairs(row.buf) do r.score = gbScore(r, row.q) end
						table.sort(row.buf, function(a, b) return a.score > b.score end)
						for _ = 1, math.min(n, #row.buf) do row.items[#row.items + 1] = table.remove(row.buf, 1) end
						local anyOpen = false
						for _, qq in ipairs(row.qs) do if not row.done[qq] then anyOpen = true end end
						row.more = #row.buf > 0 or anyOpen
						if not GB.sel and row.items[1] then GB.sel = row.items[1] end
					end
				end)
				row.loading = false
				if not ok then row.err = true end
				if not row.dead then gbRender() end
			end)
		end
		local function gbReset()
			for _, r in ipairs(GB.rows) do r.dead = true end
			GB.rows, GB.built, GB.scroll = {}, false, {}
		end
		local function gbEnsure()
			if GB.built then return end
			GB.built = true
			if GB.q ~= "" then
				local qs = { GB.q }
				local full = gbFull(GB.q)
				if full and full ~= GB.q:lower() then qs[#qs + 1] = full end
				local row = { key = "s", title = "HASIL: " .. GB.q, kind = "search", q = GB.q, qs = qs, tok = {}, done = {}, start = {}, items = {}, ids = {}, more = true }
				GB.rows = { row }
				GB.sel = nil
				gbLoad(row, GB.n)
			else
				local mine = GB.rows
				task.spawn(function()
					local sorts = gbSorts()
					local rows = {}
					if #sorts > 0 then
						for i, s in ipairs(sorts) do rows[i] = { key = "h" .. i, title = s.title:upper(), kind = "sort", token = s.token, items = {}, ids = {}, start = 0, more = true } end
					else
						for i, k in ipairs({ "obby", "tycoon", "simulator", "horror", "roleplay" }) do
							rows[i] = { key = "h" .. i, title = "GENRE: " .. k:upper(), kind = "search", q = k, qs = { k }, tok = {}, done = {}, start = {}, items = {}, ids = {}, more = true }
						end
					end
					if GB.rows ~= mine then return end
					GB.rows = rows
					gbRender()
					for _, r in ipairs(rows) do
						if r.dead then return end
						gbLoad(r, GB.n)
						task.wait(0.2)
					end
				end)
			end
		end
		local function gbPid(g, cb)
			if g.pid then cb(g.pid) return end
			task.spawn(function()
				local d = gbGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(g.uid))
				local it = d and type(d.data) == "table" and d.data[1]
				if it and it.rootPlaceId then g.pid = tonumber(it.rootPlaceId) end
				cb(g.pid)
			end)
		end
		local function gameBrowser()
			gbEnsure()
			local hh = lab(list, "{i:gamepad-2} GAME BROWSER", 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
			hh.LayoutOrder = nextOrd()
			acc(hh, "TextColor3")
			bigNote("Game home: type a name or abbreviation (mm2, ps99, bf, ...) then SEARCH. Best matches are on the far left. Scroll right or use the arrows, then press \"Load more\" at the end. Tap a game to join / scan players in that game.", 44)
			local sr = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
			local qb = mk("TextBox", { Size = UDim2.new(1, -78, 1, 0), BackgroundColor3 = SURF, Text = GB.q, PlaceholderText = "Search game (mm2, blox fruits, ps99)...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT }, sr)
			corner(qb, 10)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, qb)
			local function doSearch()
				GB.q = qb.Text:gsub("^%s+", ""):gsub("%s+$", "")
				gbReset()
				GB.sel = nil
				renderCreator()
			end
			local gob = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(72, 34), Text = "SEARCH", Font = FONTK, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, sr))
			corner(gob, 10)
			gob.MouseButton1Click:Connect(function() click() doSearch() end)
			qb.FocusLost:Connect(function(enter) if enter then doSearch() end end)
			GB.cf = GB.cf or ""
			local cfr = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
			local cfb = mk("TextBox", { Size = UDim2.new(1, -78, 1, 0), BackgroundColor3 = SURF, Text = GB.cf, PlaceholderText = "Filter creator / game maker (name)...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONTB, TextSize = 12, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left }, cfr)
			corner(cfb, 10)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, cfb)
			local cfg = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(72, 30), BackgroundColor3 = SURF2, Text = GB.cf ~= "" and "CLEAR" or "FILTER", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, cfr)
			corner(cfg, 10)
			local function applyCf(v)
				GB.cf = v:gsub("^%s+", ""):gsub("%s+$", "")
				renderCreator()
			end
			cfg.MouseButton1Click:Connect(function() click() applyCf(GB.cf ~= "" and "" or cfb.Text) end)
			cfb.FocusLost:Connect(function(enter) if enter then applyCf(cfb.Text) end end)
			-- choose load amount
			local cr = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
			mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, cr)
			local ml = lab(cr, "Load:", 11, FONTB, DIM, nil, UDim2.fromOffset(40, 26))
			ml.LayoutOrder = 0
			for i, v in ipairs({ 10, 20, 40, 60 }) do
				local on = (GB.n == v)
				local c = mk("TextButton", { Size = UDim2.fromOffset(40, 24), BackgroundColor3 = on and TXT or SURF, Text = tostring(v), Font = FONTB, TextSize = 11, TextColor3 = on and INK or DIM, AutoButtonColor = false, LayoutOrder = i }, cr)
				corner(c, 12)
				c.MouseButton1Click:Connect(function()
					click()
					if GB.n == v then return end
					GB.n = v
					gbReset()
					renderCreator()
				end)
			end
			local hb = mk("TextButton", { Size = UDim2.fromOffset(78, 24), BackgroundColor3 = SURF2, Text = GB.q ~= "" and "{i:home} Home" or "{i:refresh-cw} Reload", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 10 }, cr)
			corner(hb, 12)
			hb.MouseButton1Click:Connect(function()
				click()
				GB.q = ""
				GB.sorts = nil
				gbReset()
				GB.sel = nil
				renderCreator()
			end)
			-- selected game panel
			local g = GB.sel
			if g then
				local panel = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
				corner(panel, 12)
				mk("UIStroke", { Color = gbHue(g.name), Thickness = 1.5, Transparency = 0.2 }, panel)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, panel)
				mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, panel)
				local top = mk("Frame", { Size = UDim2.new(1, 0, 0, 92), BackgroundTransparency = 1, LayoutOrder = 1 }, panel)
				local th = mk("ImageLabel", { Size = UDim2.fromOffset(88, 88), BackgroundColor3 = gbHue(g.name), BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop, Image = g.uid and ("rbxthumb://type=GameIcon&id=" .. g.uid .. "&w=150&h=150") or "" }, top)
				corner(th, 12)
				local tl = lab(top, g.name, 14, FONTK, TXT, UDim2.fromOffset(98, 0), UDim2.new(1, -98, 0, 40))
				tl.TextWrapped = true
				tl.TextYAlignment = Enum.TextYAlignment.Top
				lab(top, "{i:users} " .. gbFmt(g.playing) .. " played" .. (g.likePct and ("   {i:thumbs-up} " .. g.likePct .. "%") or ""), 12, FONTB, C3(90, 220, 130), UDim2.fromOffset(98, 44), UDim2.new(1, -98, 0, 16))
				lab(top, (g.creator and ("by " .. tostring(g.creator) .. "  \u{2022}  ") or "") .. "Universe " .. tostring(g.uid) .. (g.pid and ("  \u{2022}  Place " .. g.pid) or ""), 10, FONT, DIM, UDim2.fromOffset(98, 64), UDim2.new(1, -98, 0, 14)).TextTruncate = Enum.TextTruncate.AtEnd
				local function pbtn(text, ord, fn, accent)
					local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = ord }, panel)
					corner(b, 9)
					if accent then acc(b, "BackgroundColor3") b.TextColor3 = INK end
					b.MouseButton1Click:Connect(function() click() fn() end)
				end
				pbtn("{i:rocket} Join this game (random server)", 2, function()
					say("Preparing " .. g.name .. "...")
					gbPid(g, function(pid) if pid then say("Join " .. g.name .. "...") U.joinGame(pid) else say("Game PlaceId could not be read.") end end)
				end, true)
				if lookRes then
					pbtn("{i:scan-search} Scan " .. tostring(lookRes.display or lookRes.name) .. " in this game", 3, function()
						gbPid(g, function(pid)
							if not pid then say("Game PlaceId could not be read.") return end
							say("Scan " .. tostring(lookRes.display or lookRes.name) .. " di " .. g.name .. "...")
							U.autoFind(lookRes, function() if U.fndUpd then U.fndUpd() end end, function() if alive() and cSub == "Find" then renderCreator() end end, pid)
							task.wait(0.25)
							if alive() and cSub == "Find" then renderCreator() end
						end)
					end)
				else
					local hl = lab(panel, "Search a player first (top field), then pick a game to scan that player only in this game.", 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 26))
					hl.LayoutOrder = 3
					hl.TextWrapped = true
				end
				pbtn("Copy PlaceId", 4, function()
					gbPid(g, function(pid) say(pid and copyText(tostring(pid)) and ("PlaceId copied: " .. pid) or "Failed / clipboard not supported.") end)
				end)
				pbtn("Fill into MANUAL JOIN", 5, function()
					gbPid(g, function(pid) if pid then manDraft = tostring(pid) if alive() and cSub == "Find" then renderCreator() end end end)
				end)
			end
			-- carousel row
			local function carousel(row)
				local tt = lab(list, row.title .. (#row.items > 0 and ("  (" .. #row.items .. ")") or ""), 11, FONTK, TXT, nil, UDim2.new(1, 0, 0, 20))
				tt.LayoutOrder = nextOrd()
				acc(tt, "TextColor3")
				local holder = mk("Frame", { Size = UDim2.new(1, 0, 0, 212), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
				local sf = mk("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ElasticBehavior = Enum.ElasticBehavior.Never }, holder)
				mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
				mk("UIPadding", { PaddingBottom = UDim.new(0, 10), PaddingRight = UDim.new(0, 8) }, sf)
				if #row.items == 0 then
					local msg = row.err and "Failed to load (Roblox API unreachable / limited). Try Reload." or (row.loading and "Loading..." or (row.more == false and "No results." or "Loading..."))
					local nl = lab(sf, msg, 12, FONT, row.err and C3(255, 120, 110) or DIM, nil, UDim2.fromOffset(300, 150))
					nl.LayoutOrder = 1
					nl.TextWrapped = true
				end
				local fl = {}
				for _, it in ipairs(row.items) do
					if GB.cf == "" or tostring(it.creator or ""):lower():find(GB.cf:lower(), 1, true) then fl[#fl + 1] = it end
				end
				if GB.cf ~= "" and #fl == 0 and #row.items > 0 then
					local nl = lab(sf, "No games from creator \"" .. GB.cf .. "\" in this row. Load more / search the game name.", 11, FONT, DIM, nil, UDim2.fromOffset(300, 120))
					nl.LayoutOrder = 1 nl.TextWrapped = true
				end
				for i, it in ipairs(fl) do
					local sel = (GB.sel and GB.sel.uid == it.uid)
					local cd = mk("Frame", { Size = UDim2.fromOffset(142, 192), BackgroundColor3 = SURF, LayoutOrder = i }, sf)
					corner(cd, 12)
					if sel then mk("UIStroke", { Color = TXT, Thickness = 2 }, cd) end
					local th = mk("ImageLabel", { Size = UDim2.fromOffset(142, 142), BackgroundColor3 = gbHue(it.name), BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop, Image = it.uid and ("rbxthumb://type=GameIcon&id=" .. it.uid .. "&w=150&h=150") or "" }, cd)
					corner(th, 12)
					local bar = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 3 }, th)
					lab(bar, "{i:users} " .. gbFmt(it.playing) .. (it.likePct and ("   {i:thumbs-up} " .. it.likePct .. "%") or ""), 10, FONTB, WHITE, UDim2.fromOffset(6, 0), UDim2.new(1, -8, 1, 0)).ZIndex = 4
					if row.kind == "search" and i == 1 and row.q ~= "" then
						local bd = acc(mk("TextLabel", { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(96, 18), Text = "{i:star} BEST MATCH", Font = FONTK, TextSize = 9, TextColor3 = INK, ZIndex = 4 }, th))
						corner(bd, 9)
					end
					local nm = lab(cd, it.name, 11, FONTB, TXT, UDim2.fromOffset(6, 146), UDim2.new(1, -12, 0, 40))
					nm.TextWrapped = true
					nm.TextYAlignment = Enum.TextYAlignment.Top
					nm.TextTruncate = Enum.TextTruncate.AtEnd
					local hit = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6 }, cd)
					hit.MouseButton1Click:Connect(function()
						click()
						GB.sel = it
						renderCreator()
						gbPid(it, function() end)
					end)
				end
				if row.more and not row.err then
					local mb = mk("TextButton", { Size = UDim2.fromOffset(110, 192), BackgroundColor3 = SURF2, Text = row.loading and "Loading..." or ("Load more\n{i:fast-forward}\n+" .. GB.n), Font = FONTB, TextSize = 13, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = #row.items + 1 }, sf)
					corner(mb, 12)
					mb.MouseButton1Click:Connect(function()
						click()
						if row.loading then return end
						gbLoad(row, GB.n)
						gbRender()
					end)
				elseif row.err and #row.items > 0 then
					local mb = mk("TextButton", { Size = UDim2.fromOffset(110, 192), BackgroundColor3 = C3(150, 55, 62), Text = "Failed\nTry again", Font = FONTB, TextSize = 12, TextColor3 = WHITE, AutoButtonColor = false, LayoutOrder = #row.items + 1 }, sf)
					corner(mb, 12)
					mb.MouseButton1Click:Connect(function() click() gbLoad(row, GB.n) gbRender() end)
				end
				-- left/right arrows (for mouse) + remember scroll position
				local function arrow(txt, dir, x)
					local a = mk("TextButton", { AnchorPoint = Vector2.new(x, 0.5), Position = UDim2.new(x, x == 0 and 2 or -2, 0.4, 0), Size = UDim2.fromOffset(26, 46), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, Text = txt, Font = FONTK, TextSize = 20, TextColor3 = WHITE, AutoButtonColor = false, ZIndex = 8 }, holder)
					corner(a, 10)
					a.MouseButton1Click:Connect(function()
						click()
						local mx = math.max(0, sf.AbsoluteCanvasSize.X - sf.AbsoluteWindowSize.X)
						tween(sf, 0.22, { CanvasPosition = Vector2.new(math.clamp(sf.CanvasPosition.X + dir * 300, 0, mx), 0) })
					end)
				end
				if #row.items > 2 then arrow("<", -1, 0) arrow(">", 1, 1) end
				sf:GetPropertyChangedSignal("CanvasPosition"):Connect(function() GB.scroll[row.key] = sf.CanvasPosition.X end)
				task.defer(function()
					task.wait()
					if sf.Parent and GB.scroll[row.key] then sf.CanvasPosition = Vector2.new(GB.scroll[row.key], 0) end
				end)
			end
			for _, row in ipairs(GB.rows) do carousel(row) end
			if #GB.rows == 0 then
				local ld = lab(list, "Loading game home...", 12, FONT, DIM, nil, UDim2.new(1, 0, 0, 30))
				ld.LayoutOrder = nextOrd()
			end
		end

		local function extra28(sub)
			if sub == "Safety" then
				local S = U.safeUI or { q = "", reason = nil }
				U.safeUI = S
				local hd = lab(list, "SAFETY \u{2022} report / block (your own account, Roblox dialog)", 11, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
				hd.LayoutOrder = nextOrd()
				acc(hd, "TextColor3")
				local qb = mk("TextBox", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = S.q, PlaceholderText = "Username or UserId...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT, LayoutOrder = nextOrd() }, list)
				corner(qb, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, qb)
				qb:GetPropertyChangedSignal("Text"):Connect(function() S.q = qb.Text end)
				local function go()
					local q = S.q:gsub("^%s+", ""):gsub("%s+$", "")
					if q == "" then say("Type a username / UserId first.") return end
					say("Searching " .. q .. "...")
					task.spawn(function()
						local r, err = U.lookup(q, function(b) b.loading = true S.res = b if cSub == "Safety" and alive() then renderCreator() end end, function(rr)
							if alive() and cSub == "Safety" and S.res == rr then renderCreator() end
						end)
						if not alive() then return end
						if not r then S.res = nil say("Not found: " .. tostring(err)) else S.res = r say("Found.") end
						if cSub == "Safety" then renderCreator() end
					end)
				end
				qb.FocusLost:Connect(function(enter) if enter then go() end end)
				local sb = cbtn("Search player", go)
				acc(sb, "BackgroundColor3")
				sb.TextColor3 = INK
				local r = S.res
				if r then
					local on = (r.status == "ingame" or r.status == "online" or r.src == "this server")
					local stTxt = r.loading and ".. checking" or (on and "ON  Online" or (r.status == "studio" and "STUDIO" or "OFF  Offline"))
					userRow(r.uid, r.display, r.name, stTxt, tostring(r.game or r.where or ""):sub(1, 26))
					local rh = lab(list, "Pick a reason first (required for Report):", 10, FONTB, DIM, nil, UDim2.new(1, 0, 0, 18))
					rh.LayoutOrder = nextOrd()
					local REASONS = { "Bullying / Harassment", "Inappropriate Language", "Scam / Fraud", "Cheating / Exploiting", "Inappropriate Content", "Dating / Sexual Content", "Other" }
					local rbtns = {}
					local function paintR()
						for k, b in pairs(rbtns) do
							b.BackgroundColor3 = (S.reason == k) and TXT or SURF
							b.TextColor3 = (S.reason == k) and INK or TXT
						end
					end
					for _, rs in ipairs(REASONS) do
						local b = cbtn(rs, function() S.reason = rs paintR() end, 28)
						rbtns[rs] = b
					end
					paintR()
					local dh = lab(list, "Details / evidence (optional, copied to clipboard for the report form):", 10, FONTB, DIM, nil, UDim2.new(1, 0, 0, 18))
					dh.LayoutOrder = nextOrd()
					local db2 = mk("TextBox", { Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = SURF, Text = S.detail or "", PlaceholderText = "Describe what happened, when, links / evidence...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = nextOrd() }, list)
					corner(db2, 10)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingRight = UDim.new(0, 10) }, db2)
					db2:GetPropertyChangedSignal("Text"):Connect(function() S.detail = db2.Text end)
					local function openUrl(url)
						local ok = pcall(function() game:GetService("GuiService"):OpenBrowserWindow(url) end)
						if not ok then copyText(url) end
						return ok
					end
					local rpB = cbtn("Report on Roblox", function()
						if not S.reason then say("Pick a reason first.") return end
						copyText("Reason: " .. S.reason .. " | user " .. tostring(r.name) .. " (" .. tostring(r.uid) .. ")" .. ((S.detail and S.detail ~= "") and ("\n" .. S.detail) or ""))
						local ok = openUrl("https://www.roblox.com/abusereport/userprofile?id=" .. tostring(r.uid))
						say(ok and "Report page opened - reason + details copied, paste them in the form." or "Link copied.")
					end)
					rpB.BackgroundColor3 = C3(120, 36, 46)
					local bl = cbtn("Block (Roblox dialog)", function()
						local pl = Players:GetPlayerByUserId(tonumber(r.uid) or 0)
						if pl then
							local ok = pcall(function() game:GetService("StarterGui"):SetCore("PromptBlockPlayer", pl) end)
							say(ok and "Block dialog opened." or "Could not open the dialog.")
						else
							local ok = openUrl("https://www.roblox.com/users/" .. tostring(r.uid) .. "/profile")
							say(ok and "Profile opened - use the menu > Block User." or "Profile link copied - open it and use Block User.")
						end
					end)
					bl.BackgroundColor3 = C3(40, 60, 110)
				else
					emptyNote("Search a player to see their headshot, online status and report / block options.")
				end
				return true
			end
			if sub == "Online" then
				renderTok = renderTok + 1
				local my = renderTok
				if not CONFIG.PRESENCE_URL then
					bigNote("This feature needs a free database (Firebase Realtime Database), because a Discord webhook can't be read back.\n1) console.firebase.google.com > create a project\n2) Build > Realtime Database > Create (test mode)\n3) Authentication > Sign-in method > Anonymous = ON; Rules: read & write = auth != null\n4) Copy the database URL into CONFIG.PRESENCE_URL (and the Web API key into CONFIG.FIREBASE_API_KEY) at the top of the script.\nAfter that, everyone who runs the script appears here automatically (name, ID, game, server).", 130)
					cbtn("Copy Firebase rules", function() say(copyText('{ "rules": { ".read": "auth != null", ".write": "auth != null" } }') and "Rules copied." or "Clipboard not supported.") end)
					return true
				end
				local function paint(arr)
					local h = lab(list, "ONLINE NOW: " .. #arr, 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
					h.LayoutOrder = nextOrd()
					acc(h, "TextColor3")
					if #arr == 0 then emptyNote("Nobody is online yet.") end
					local rowsIdx = {}
					local sbx = mk("TextBox", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, Text = onlineQ, PlaceholderText = "Search username / display name / game", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrd() }, list)
					corner(sbx, 10)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, sbx)
					onlineBox = sbx
					local function applyQ()
						local q = sbx.Text:lower()
						onlineQ = sbx.Text
						local shown = 0
						for _, r in ipairs(rowsIdx) do
							local vis = q == "" or r.h:find(q, 1, true) ~= nil
							r.f.Visible = vis
							if vis then shown = shown + 1 end
						end
						h.Text = "ONLINE NOW: " .. (q == "" and tostring(#arr) or (shown .. " / " .. #arr))
					end
					sbx:GetPropertyChangedSignal("Text"):Connect(applyQ)
					for _, it in ipairs(arr) do
						local rowF = userRow(it.uid, it.d, it.n, (tostring(it.uid) == tostring(player.UserId)) and "(you)" or "", tostring(it.g or "?"):sub(1, 28))
						local meta = (not it.ex and not it.rv) and "Older RV version, no device info" or (tostring(it.ex or "Unknown executor") .. "   \u{2022}   " .. (it.cc and U.countryName(it.cc) or (tonumber(it.hc) == 1 and "Country hidden" or "Country unavailable")))
						rowF.Size = UDim2.new(1, 0, 0, 68)
						lab(rowF, meta, 10, FONT, Color3.fromRGB(98, 240, 200), UDim2.fromOffset(54, 46), UDim2.new(1, -62, 0, 16)).TextTruncate = Enum.TextTruncate.AtEnd
						rowsIdx[#rowsIdx + 1] = { f = rowF, h = (tostring(it.d) .. " " .. tostring(it.n) .. " " .. tostring(it.g) .. " " .. tostring(it.uid) .. " " .. meta):lower() }
						pcall(function()
							local rv = mk("ImageLabel", { Position = UDim2.fromOffset(32, 2), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.fromRGB(12, 14, 20), BorderSizePixel = 0, Image = "", ZIndex = 6 }, rowF)
							corner(rv, 8)
							U.resolveImg(rv, "125599170750134", function() rv:Destroy() end)
						end)
						if tostring(it.uid) ~= tostring(player.UserId) then
							local isCr = CONFIG.CREATORS[tonumber(it.uid) or 0] and true or false
							local showB = can("bring") and not isCr -- creator can't be brought
							if showB then
							local bb2 = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -74, 0, 6), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = "Bring", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, rowF)
							corner(bb2, 11)
							bb2.MouseButton1Click:Connect(function()
								click()
								task.spawn(function()
									local ok = U.summon(it.uid)
									say(ok and ("Bringing " .. tostring(it.d) .. "...") or "Failed to send.")
									if ok then
										local a = U.bringStatus(it.uid)
										if not a then say("No answer yet: they are offline, on an old version, or the database blocked the reply.")
										elseif a.ok then say(tostring(it.d) .. " started teleporting to you.")
										else say("Bring failed: " .. tostring(a.why)) end
									end
								end)
							end)
							end
							if can("troll") and not isCr then
							local trb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -(showB and 206 or 140), 0, 6), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = Color3.fromRGB(255, 181, 71), Text = "Troll", Font = FONTB, TextSize = 11, TextColor3 = Color3.fromRGB(30, 22, 6), AutoButtonColor = false }, rowF)
							corner(trb, 11)
							trb.MouseButton1Click:Connect(function() click() U.trollPick(it.uid, it.d) end)
							end
							local tpb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -(showB and 140 or 74), 0, 6), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = "TP", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, rowF)
							corner(tpb, 11)
							tpb.MouseButton1Click:Connect(function()
								click()
								local okF, fr = pcall(function() return (U.fb("GET", "presence/" .. tostring(it.uid))) end)
								if okF and type(fr) == "table" and fr.j and fr.p then it.j, it.p, it.g = fr.j, fr.p, fr.g or it.g end
								local same = tostring(it.j) == tostring(game.JobId)
								say(same and ("TP ke " .. tostring(it.d) .. "...") or ("Join server " .. tostring(it.d) .. " then TP..."))
								U.tpTarget(it.uid, it.p, it.j, function(ok, err)
									if not ok then say("TP failed: " .. tostring(err):sub(1, 120)) end
								end)
							end)
							local jb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = "Join", Font = FONTB, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, rowF)
							corner(jb, 11)
							acc(jb, "BackgroundColor3")
							jb.MouseButton1Click:Connect(function()
								click()
								local okF, fr = pcall(function() return (U.fb("GET", "presence/" .. tostring(it.uid))) end)
								if okF and type(fr) == "table" and fr.j and fr.p then it.j, it.p, it.g = fr.j, fr.p, fr.g or it.g end
								if tostring(it.j) == tostring(game.JobId) then say("You are already in the same server.") return end
								say("Join " .. tostring(it.d) .. " di " .. tostring(it.g) .. "...")
								U.quiet("Trying to join " .. tostring(it.d) .. "...")
								U.join(it.p, it.j, function(ok, err)
									if ok then return end
									say("Failed to join server: " .. tostring(err) .. "  -> joining their game (random server).")
									U.note("Failed to join server directly (" .. tostring(err):sub(1, 90) .. "). Joining their game...")
									task.wait(2)
									U.joinGame(it.p)
								end)
							end)
						end
					end
					applyQ()
					cbtn("Notify me when players come online: " .. (state.onlineNotif == false and "Off" or "On"), function()
						state.onlineNotif = state.onlineNotif == false
						saveSoon()
						renderCreator()
					end, 28)
					cbtn("Copy online list", function()
						local L = {}
						for _, it in ipairs(arr) do L[#L + 1] = string.format("%s (@%s) id=%s | %s | %s | %s | %s", tostring(it.d), tostring(it.n), tostring(it.uid), tostring(it.g), tostring(it.ex or "Unknown"), U.countryName(it.cc), tostring(it.j)) end
						say(copyText(table.concat(L, "\n")) and "Online list copied." or "Clipboard not supported.")
					end)
				end
				if onlineCache then
					paint(onlineCache)
				else
					local ld = bigNote("Loading online list...", 24)
					task.spawn(function()
						local arr, err = U.presenceList()
						if my ~= renderTok or not alive() then return end
						if not arr then
							ld.Text = U.friendly("Failed to fetch data (" .. tostring(err) .. "). Check the Firebase URL & rules, or the executor has no request().")
							return
						end
						onlineCache = arr
						onlineSig = onlineSigOf(arr)
						renderCreator()
					end)
				end
				return true
			elseif sub == "Broadcast" then
				if not CONFIG.PRESENCE_URL then
					bigNote("Set CONFIG.PRESENCE_URL first (see the Online tab).", 40)
					return true
				end
				bigNote("Drops in from the top of every RV screen and stays pinned in chat.", 30)
				local box = mk("TextBox", { Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = SURF, Text = annDraft, PlaceholderText = "Announcement text...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = nextOrd() }, list)
				corner(box, 14)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingRight = UDim.new(0, 10) }, box)
				box:GetPropertyChangedSignal("Text"):Connect(function() annDraft = box.Text end)
				U.annDur = U.annDur or 600
				local secRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
				corner(secRow, 12)
				lab(secRow, "Seconds on screen (3 to 300)", 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -90, 1, 0))
				local secBox = mk("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.fromOffset(70, 24), BackgroundColor3 = SURF2, Text = tostring(state.annSec or 12), ClearTextOnFocus = false, Font = FONTK, TextSize = 12, TextColor3 = TXT }, secRow)
				corner(secBox, 9)
				secBox.FocusLost:Connect(function()
					state.annSec = math.clamp(math.floor(tonumber(secBox.Text) or 12), 3, 300)
					secBox.Text = tostring(state.annSec)
					saveSoon()
				end)
				cbtn("Players can reply: " .. (state.annReply == false and "No" or "Yes"), function()
					state.annReply = state.annReply == false
					saveSoon()
					renderCreator()
				end, 30)
				local DURL = { { 60, "1 min" }, { 600, "10 min" }, { 3600, "1 hour" }, { 86400, "1 day" } }
				local dl = "10 min"
				for _, d in ipairs(DURL) do if d[1] == U.annDur then dl = d[2] end end
				cbtn("Stays pinned in chat: " .. dl, function()
					local ix = 1
					for i, d in ipairs(DURL) do if d[1] == U.annDur then ix = i end end
					U.annDur = DURL[ix % #DURL + 1][1]
					renderCreator()
				end, 30)
				local sb = cbtn("Send global announce", function()
					local t = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
					if #t < 1 then say("Empty message.") return end
					local sec = math.clamp(math.floor(tonumber(secBox.Text) or 12), 3, 300)
					say("Sending...")
					task.spawn(function()
						local ok = U.annSend and U.annSend(t:sub(1, 200), U.annDur, false, sec, state.annReply ~= false)
						say(ok and "Announcement sent." or "Failed to send (check URL/rules).")
						if ok then
							annDraft = "" box.Text = ""
							if alive() and cSub == "Broadcast" then renderCreator() end
						end
					end)
				end)
				acc(sb, "BackgroundColor3")
				sb.TextColor3 = INK
				do
					local my2 = renderTok
					local hd2 = bigNote("Active announcements: loading...", 20)
					task.spawn(function()
						local arr = U.annList and U.annList() or {}
						if my2 ~= renderTok or not alive() then return end
						hd2.Text = "Active announcements: " .. #arr
						for _, a2 in ipairs(arr) do
							local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
							corner(row, 10)
							local tx = lab(row, tostring(a2.m), 12, FONT, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -86, 1, 0))
							tx.TextWrapped, tx.TextTruncate = true, Enum.TextTruncate.AtEnd
							local dbn = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(62, 28), BackgroundColor3 = C3(96, 34, 40), Text = "Delete", Font = FONTB, TextSize = 11, TextColor3 = C3(255, 190, 190), AutoButtonColor = false }, row)
							corner(dbn, 14)
							dbn.MouseButton1Click:Connect(function()
								click()
								if U.annDelete then U.annDelete(a2.k) end
								task.delay(0.6, function() if alive() and cSub == "Broadcast" then renderCreator() end end)
							end)
						end
					end)
				end
				return true
			elseif sub == "Tools" then
				local spyBtn
				spyBtn = cbtn("Remote Spy: " .. (U.spyOn() and "ON" or "OFF"), function()
					local want = not U.spyOn()
					local ok = U.spyToggle(want)
					if want and not ok then say("Executor does not support hookmetamethod.") end
					renderCreator()
				end)
				if U.spyOn() then
					local lines = U.spyLines()
					local from = math.max(1, #lines - 24)
					local t = {}
					for i = #lines, from, -1 do t[#t + 1] = esc(lines[i]) end
					local l = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = SURF2, TextWrapped = true, Font = Enum.Font.Code, TextSize = 11, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, Text = #t > 0 and table.concat(t, "\n") or "(no FireServer/InvokeServer yet)", LayoutOrder = nextOrd() }, list)
					corner(l, 8)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingRight = UDim.new(0, 8) }, l)
					cbtn("Copy spy log", function() say(copyText(table.concat(lines, "\n")) and "Log copied." or "Clipboard not supported.") end)
					cbtn("Clear log", function() table.clear(lines) renderCreator() end)
				end
				cbtn(demoOn and "Stop effect demo" or "Demo all effects (in sequence)", function()
					if demoOn then demoOn = false renderCreator() return end
					demoOn = true
					renderCreator()
					task.spawn(function()
						local keep = state.selected
						for _, e in ipairs(EFFECTS) do
							if not demoOn or not alive() then break end
							state.selected = e.name
							pcall(testEffect)
							say("Demo: " .. e.name)
							task.wait(3.2)
						end
						state.selected = keep
						demoOn = false
						if alive() then say("Demo finished.") refresh() end
					end)
				end)
				do
					local hh = lab(list, "PLAYER HIGHLIGHT (tap a name to highlight)", 11, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
					hh.LayoutOrder = nextOrd()
					acc(hh, "TextColor3")
					cbtn("Highlight all", function() U.hlAll(true) renderCreator() end, 28)
					cbtn("Turn off all highlights", function() U.hlAll(false) renderCreator() end, 28)
					local any = false
					for _, pl in ipairs(Players:GetPlayers()) do
						if pl ~= player then
							any = true
							local on = U.hlIs(pl)
							local pb = cbtn((on and "{i:circle-dot} " or "- ") .. pl.DisplayName .. "  (@" .. pl.Name .. ")", function() U.hlSet(pl, not U.hlIs(pl)) renderCreator() end, 28)
							pb.TextXAlignment = LEFT
							mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, pb)
							if on then acc(pb, "TextColor3") end
						end
					end
					if not any then emptyNote("No other players in this server.") end
				end
				do
					local hh = lab(list, "SERVER & PLAYERS", 11, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
					hh.LayoutOrder = nextOrd()
					acc(hh, "TextColor3")
					local ping = 0
					pcall(function() ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) end)
					bigNote(string.format("Game: " .. tostring(U.gameName or "-") .. "\nPemain: %d/%d   Ping: %d ms\nPlaceId: %s\nJobId: %s\nUmur server: %s", #Players:GetPlayers(), Players.MaxPlayers, ping, game.PlaceId, string.sub(game.JobId, 1, 18) .. "...", fmtDur(math.floor(workspace.DistributedGameTime))), 66)
					cbtn("Teleport to nearest player", function()
						local rd = U.radar()
						if rd[1] then say(U.tpTo(rd[1].pl.UserId, U.tpAngle()) and ("Teleport ke " .. rd[1].pl.DisplayName) or "Failed.") else say("No other players.") end
					end, 28)
					cbtn("Teleport to random player", function()
						local rd = U.radar()
						if #rd > 0 then local p = rd[math.random(#rd)].pl say(U.tpTo(p.UserId, U.tpAngle()) and ("Teleport ke " .. p.DisplayName) or "Failed.") else say("No other players.") end
					end, 28)
					cbtn("Highlight nearest player", function()
						local rd = U.radar()
						if rd[1] then U.hlSet(rd[1].pl, true) say("Highlight: " .. rd[1].pl.DisplayName) else say("No other players.") end
					end, 28)
					cbtn("Save all server players to Saved", function()
						local n = 0
						for _, p in ipairs(Players:GetPlayers()) do
							if p ~= player and not U.savedHas(p.UserId) then U.savedToggle(p.UserId, p.Name, p.DisplayName) n = n + 1 end
						end
						say(n .. " players saved.")
					end, 28)
					cbtn("Copy all server UserIds", function()
						local L = {}
						for _, p in ipairs(Players:GetPlayers()) do L[#L + 1] = tostring(p.UserId) end
						say(copyText(table.concat(L, ",")) and (#L .. " UserId copied.") or "Clipboard not supported.")
					end, 28)
				end
				cbtn("Copy server info (PlaceId / JobId)", function()
					say(copyText(string.format("PlaceId: %s\nJobId: %s\nTeleportService:TeleportToPlaceInstance(%s, \"%s\", game.Players.LocalPlayer)", game.PlaceId, game.JobId, game.PlaceId, game.JobId)) and "Server info copied." or "Clipboard not supported.")
				end)
				cbtn("Copy server player list", function()
					local L = {}
					for _, p in ipairs(Players:GetPlayers()) do L[#L + 1] = string.format("%s (@%s) id=%d", p.DisplayName, p.Name, p.UserId) end
					say(copyText(table.concat(L, "\n")) and (#L .. " players copied.") or "Clipboard not supported.")
				end)
				cbtn("Copy config JSON", function()
					local d = {}
					for _, k in ipairs(SAVE_KEYS) do d[k] = state[k] end
					local ok, js = pcall(function() return HttpService:JSONEncode(d) end)
					say(ok and copyText(js) and "Config copied." or "Failed to copy config.")
				end)
				cbtn("Rejoin this server", function()
					say("Rejoin...")
					pcall(function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end)
				end)
				cbtn("New server (random hop)", function()
					say("Hop...")
					pcall(function() if U.hop then U.hop() end end)
				end)
				return true
			end
			return false
		end
		local function extra28b(sub)
			if sub == "Stats" then
				local my = renderTok
				if not CONFIG.PRESENCE_URL then bigNote("Stats need CONFIG.PRESENCE_URL (see the Online tab).", 30) return true end
				local ld = bigNote("Calculating stats...", 24)
				task.spawn(function()
					local arr, err = U.presenceAll()
					if my ~= renderTok or not alive() then return end
					ld:Destroy()
					if not arr then bigNote(U.friendly("Failed to read data (" .. tostring(err) .. ")."), 24) return end
					local now = U.serverNow()
					local online, d24 = {}, 0
					for _, v in ipairs(arr) do
						if now - v.t < 30000 then online[#online + 1] = v end
						if now - v.t < 86400000 then d24 = d24 + 1 end
					end
					local function sect(t)
						local h = lab(list, t, 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 24))
						h.LayoutOrder = nextOrd()
						acc(h, "TextColor3")
					end
					-- kartu ringkasan
					local cards = mk("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
					mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, cards)
					for i, it in ipairs({ { #online, "Online now" }, { d24, "Active 24 hours" }, { #arr, "Total users" } }) do
						local c = mk("Frame", { Size = UDim2.new(1 / 3, -4, 1, 0), BackgroundColor3 = SURF, LayoutOrder = i }, cards)
						corner(c, 12)
						acc(lab(c, tostring(it[1]), 24, FONTK, TXT, UDim2.fromOffset(0, 6), UDim2.new(1, 0, 0, 30), Enum.TextXAlignment.Center), "TextColor3")
						lab(c, it[2], 10, FONT, DIM, UDim2.fromOffset(0, 38), UDim2.new(1, 0, 0, 16), Enum.TextXAlignment.Center)
					end
					local function bars(title, counts, unit)
						sect(title)
						local list2 = {}
						for k, v in pairs(counts) do list2[#list2 + 1] = { k, v } end
						table.sort(list2, function(a2, b2) return a2[2] > b2[2] end)
						if #list2 == 0 then emptyNote("No data yet.") return end
						local maxv = list2[1][2]
						for i = 1, math.min(5, #list2) do
							local it = list2[i]
							local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
							corner(row, 8)
							local fill = mk("Frame", { Size = UDim2.new(math.max(0.04, it[2] / maxv), 0, 1, 0), BackgroundColor3 = SURF2, BorderSizePixel = 0 }, row)
							corner(fill, 8)
							acc(fill, "BackgroundColor3")
							fill.BackgroundTransparency = 0.55
							lab(row, tostring(it[1]), 11, FONTB, TXT, UDim2.fromOffset(8, 0), UDim2.new(1, -60, 1, 0)).TextTruncate = Enum.TextTruncate.AtEnd
							lab(row, tostring(it[2]) .. (unit or ""), 11, FONTK, TXT, UDim2.new(1, -56, 0, 0), UDim2.fromOffset(48, 26), Enum.TextXAlignment.Right)
						end
					end
					-- 4.53: usage numbers (hist = one record per player, hday = daily run log that starts with 4.53)
					do
						local hs = U.fb and U.fb("GET", "hist")
						local hd = U.fb and U.fb("GET", "hday")
						if my ~= renderTok or not alive() then return end
						hs = type(hs) == "table" and hs or {}
						hd = type(hd) == "table" and hd or {}
						local totalRuns, users, exc = 0, 0, {}
						for _, v in pairs(hs) do
							if type(v) == "table" then
								users = users + 1
								local c = tonumber(v.c) or 1
								totalRuns = totalRuns + c
								local nm = tostring(v.ex or "Unknown"):match("^(%S+)") or "Unknown"
								local e = exc[nm] or { u = 0, r = 0 }
								e.u, e.r = e.u + 1, e.r + c
								exc[nm] = e
							end
						end
						sect("USAGE")
						local c3 = mk("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
						mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, c3)
						for i, it in ipairs({ { totalRuns, "Total executions" }, { users, "Players ever" }, { math.floor((users > 0 and totalRuns / users or 0) * 10) / 10, "Runs per player" } }) do
							local c = mk("Frame", { Size = UDim2.new(1 / 3, -4, 1, 0), BackgroundColor3 = SURF, LayoutOrder = i }, c3)
							corner(c, 12)
							acc(lab(c, U.comma and U.comma(it[1]) or tostring(it[1]), 22, FONTK, TXT, UDim2.fromOffset(0, 6), UDim2.new(1, 0, 0, 30), Enum.TextXAlignment.Center), "TextColor3")
							lab(c, it[2], 10, FONT, DIM, UDim2.fromOffset(0, 38), UDim2.new(1, 0, 0, 16), Enum.TextXAlignment.Center)
						end
						-- executors
						local exl = {}
						for nm, e in pairs(exc) do exl[#exl + 1] = { nm, e.u, e.r } end
						table.sort(exl, function(a2, b2) if a2[2] ~= b2[2] then return a2[2] > b2[2] end return a2[3] > b2[3] end)
						sect("EXECUTORS" .. (exl[1] and ("  -  most used: " .. exl[1][1]) or ""))
						if #exl == 0 then emptyNote("No executor data yet.") end
						local maxu = exl[1] and exl[1][2] or 1
						for i = 1, math.min(14, #exl) do
							local it = exl[i]
							local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
							corner(row, 8)
							local fill = mk("Frame", { Size = UDim2.new(math.max(0.04, it[2] / maxu), 0, 1, 0), BackgroundColor3 = SURF2, BorderSizePixel = 0 }, row)
							corner(fill, 8)
							acc(fill, "BackgroundColor3")
							fill.BackgroundTransparency = 0.55
							lab(row, tostring(it[1]), 11, FONTB, TXT, UDim2.fromOffset(8, 0), UDim2.new(1, -150, 1, 0)).TextTruncate = Enum.TextTruncate.AtEnd
							lab(row, it[2] .. " players  " .. it[3] .. " runs", 10, FONTK, TXT, UDim2.new(1, -146, 0, 0), UDim2.fromOffset(138, 26), Enum.TextXAlignment.Right)
						end
						-- time windows
						local hasDaily = next(hd) ~= nil
						local nowT, nowD = os.time(), math.floor(os.time() / 86400)
						for _, n in ipairs({ 1, 3, 7, 30 }) do
							local newP, runs, perDay, act = 0, 0, 0, {}
							for _, v in pairs(hs) do
								if type(v) == "table" then
									local f = tonumber(v.f) or 0 if f > 1e11 then f = f / 1000 end
									if f >= nowT - n * 86400 then newP = newP + 1 end
								end
							end
							for d = nowD - n + 1, nowD do
								local day = hd[tostring(d)]
								if type(day) == "table" then
									local cnt = 0
									for uid2, r in pairs(day) do
										if type(r) == "table" then cnt = cnt + 1 act[uid2] = true runs = runs + (tonumber(r.c) or 1) end
									end
									perDay = perDay + cnt
								end
							end
							local actN = 0
							for _ in pairs(act) do actN = actN + 1 end
							if not hasDaily then
								for _, v in pairs(hs) do
									if type(v) == "table" then
										local t = tonumber(v.t) or 0 if t > 1e11 then t = t / 1000 end
										if t >= nowT - n * 86400 then actN = actN + 1 end
									end
								end
							end
							sect(n == 1 and "LAST 24 HOURS" or ("LAST " .. n .. " DAYS"))
							local rw = mk("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
							mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, rw)
							local vals = { { newP, "New players" }, { actN, "Players ran it" }, { hasDaily and runs or "n/a", "All runs" }, { hasDaily and (math.floor(perDay / n * 10) / 10) or "n/a", "Avg players/day" } }
							for i, it in ipairs(vals) do
								local c = mk("Frame", { Size = UDim2.new(0.25, -4, 1, 0), BackgroundColor3 = SURF, LayoutOrder = i }, rw)
								corner(c, 10)
								acc(lab(c, tostring(it[1]), 18, FONTK, TXT, UDim2.fromOffset(0, 6), UDim2.new(1, 0, 0, 24), Enum.TextXAlignment.Center), "TextColor3")
								lab(c, it[2], 9, FONT, DIM, UDim2.fromOffset(0, 34), UDim2.new(1, 0, 0, 16), Enum.TextXAlignment.Center)
							end
						end
						if not hasDaily then emptyNote("The daily run log starts with 4.53 (each run is counted from now on). Until then 'All runs' and the daily average show n/a and 'Players ran it' uses each player's last run.") end
					end
					local gc, ec = {}, {}
					for _, v in ipairs(online) do
						local g = tostring(v.g or "?")
						gc[g] = (gc[g] or 0) + 1
						if v.e then ec[v.e] = (ec[v.e] or 0) + 1 end
					end
					bars("MOST POPULAR GAMES (online)", gc, " org")
					bars("SELECTED EFFECTS (online)", ec, " org")
					-- leaderboard kill
					sect("KILL LEADERBOARD (all users)")
					table.sort(arr, function(a2, b2) return a2.k > b2.k end)
					local shown = 0
					for _, v in ipairs(arr) do
						if v.k > 0 and shown < 5 then
							shown = shown + 1
							local rowF = userRow(v.uid, v.d, v.n, tostring(v.k) .. " kill", "#" .. shown)
						end
					end
					if shown == 0 then emptyNote("No kill data yet (appears after users run this version).") end
					cbtn("Refresh stats", function() renderCreator() end)
				end)
				return true
			elseif sub == "Friends" then
				local my = renderTok
				local function paintF(arr)
					local h = lab(list, "FRIENDS ONLINE: " .. #arr, 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
					h.LayoutOrder = nextOrd()
					acc(h, "TextColor3")
					if #arr == 0 then emptyNote("No online friends could be read. " .. tostring(U.fdbg)) end
					for _, f in ipairs(arr) do
						local gtxt = f.game or f.where or (f.ingame and "playing" or "online di web/app")
						local rowF = userRow(f.uid, f.display, f.name, "", (f.ingame and "ON " or "- ") .. tostring(gtxt):sub(1, 30))
						if f.ingame and f.place then
							local jb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = "Join", Font = FONTB, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, rowF)
							corner(jb, 11)
							acc(jb, "BackgroundColor3")
							jb.MouseButton1Click:Connect(function()
								click()
								if f.job and tostring(f.job) == tostring(game.JobId) then say(U.tpTo(f.uid, U.tpAngle()) and ("Satu server: teleport ke " .. tostring(f.display) .. ".") or "Satu server denganmu.") return end
								if not f.job then
									say("Exact server could not be read, joining the game (random server).")
									U.joinGame(f.place)
									return
								end
								say("Join " .. tostring(f.display) .. "...")
								U.join(f.place, f.job, function(ok, err)
									if ok then return end
									say("Failed to join server: " .. tostring(err) .. "  -> joining their game.")
									task.wait(2)
									U.joinGame(f.place)
								end)
							end)
						end
					end
				end
				if friendsCache then
					paintF(friendsCache)
				else
					local ld = bigNote("Loading online friends...", 24)
					task.spawn(function()
						local arr = U.friends()
						if my ~= renderTok or not alive() then return end
						friendsCache, friendsSig = arr, friendsSigOf(arr)
						renderCreator()
					end)
				end
				return true
			elseif sub == "PSearch" then
				bigNote("Search Players: type a username, display name or UserId. Plain search only (no finding, nothing is tracked). Copy the ID or name, or copy their avatar.", 44)
				local pbox = mk("TextBox", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = psDraft, PlaceholderText = "Username or UserId...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT, LayoutOrder = nextOrd() }, list)
				corner(pbox, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, pbox)
				pbox:GetPropertyChangedSignal("Text"):Connect(function() psDraft = pbox.Text end)
				local function doPs()
					local q = (psDraft:gsub("^%s+", "")):gsub("%s+$", "")
					if q == "" then say("Enter a username or UserId first.") return end
					if psBusy then return end
					psBusy = true
					say("Searching " .. q .. "...")
					task.spawn(function()
						local out, seen = {}, {}
						local function add(uid, name, display)
							uid = tonumber(uid)
							if uid and not seen[uid] then
								seen[uid] = true
								out[#out + 1] = { uid = uid, name = tostring(name or uid), display = tostring(display or name or uid) }
							end
						end
						if q:match("^%d+$") then
							local okN, nm = pcall(function() return Players:GetNameFromUserIdAsync(tonumber(q)) end)
							if okN and nm then add(q, nm, nm) end
						else
							local okI, id = pcall(function() return Players:GetUserIdFromNameAsync(q) end)
							if okI and id then
								local okN, nm = pcall(function() return Players:GetNameFromUserIdAsync(id) end)
								add(id, okN and nm or q, okN and nm or q)
							end
						end
						local okS, c = pcall(U.search, q)
						if okS and type(c) == "table" then
							for _, u in ipairs(c) do add(u.uid, u.name, u.display) end
						end
						psBusy = false
						if not alive() then return end
						psRes = out
						psErr = #out == 0 and ("No player found for \"" .. q .. "\".") or ""
						say(#out == 0 and "Not found." or (#out .. " result(s)."))
						if cSub == "PSearch" then renderCreator() end
					end)
				end
				pbox.FocusLost:Connect(function(enter) if enter then doPs() end end)
				local psb = cbtn("Search", doPs)
				acc(psb, "BackgroundColor3")
				psb.TextColor3 = INK
				if U.ccat and U.ccat.on and U.ccat.on.copy then
					cbtn("Restore my avatar", function() U.ccatUnequip("copy") say("Avatar restored.") end, 28)
				end
				if psErr ~= "" then
					local en = lab(list, psErr, 11, FONTB, C3(255, 120, 110), nil, UDim2.new(1, 0, 0, 30))
					en.LayoutOrder = nextOrd()
					en.TextWrapped = true
				end
				for _, u in ipairs(psRes or {}) do
					userRow(u.uid, u.display, u.name, "", "")
					local bar = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
					mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, bar)
					local function sbtn(text, fn)
						local b = mk("TextButton", { Size = UDim2.new(1 / 3, -4, 1, 0), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, bar)
						corner(b, 10)
						b.MouseButton1Click:Connect(function() click() fn() end)
					end
					sbtn("Copy ID", function() say(copyText(tostring(u.uid)) and ("Copied ID " .. tostring(u.uid)) or "Clipboard not supported.") end)
					sbtn("Copy name", function() say(copyText(tostring(u.name)) and ("Copied @" .. tostring(u.name)) or "Clipboard not supported.") end)
					sbtn("Copy avatar", function()
						say("Copying avatar...")
						task.spawn(function()
							local ok, err = U.ccatCopyAvatar(u.uid, u.name)
							say(ok and "Avatar copied - Visual > Worn to remove it." or tostring(err))
						end)
					end)
				end
				return true
			end
			return false
		end
		local function extra28c(sub)
			if sub == "Find" then
				bigNote("Find Players: type any player's username or UserId (they don't need to use this script). Status & game are read via this server / script data / friend list / Roblox API" .. (U.cookie and " / your Roblox account (cookie attached)." or "."), 44)
				local function cookieSection()
					local srcTag = U.cookieSource and (" · source: " .. tostring(U.cookieSource)) or ""
					local ckTxt
					if U.cookie then
						ckTxt = "{i:lock} Account cookie: ATTACHED" .. srcTag .. "\n" .. U.cookieMask(U.cookie) .. "\n(memory/Creator tab only · only sent to roblox.com · not in the script code)"
					else
						ckTxt = "{i:lock-open} Account cookie: not set — press Get from executor or paste manually (makes presence/JobId accurate)"
					end
					local ck = lab(list, ckTxt, 10, FONTB, U.cookie and C3(70, 220, 120) or DIM, nil, UDim2.new(1, 0, 0, U.cookie and 48 or 32))
					ck.LayoutOrder = nextOrd()
					ck.TextWrapped = true
					cbtn("Get cookie from executor", function()
						task.spawn(function()
							say("Getting cookie from executor...")
							local c, src = U.grabCookie()
							if not c then
								say("Failed: " .. tostring(src))
								return
							end
							-- memory only, not saved to file/script
							U.cookie = c
							U.cookieSource = "executor:" .. tostring(src)
							local okT, who = U.cookieTest()
							say(okT and ("Cookie OK · login: " .. tostring(who) .. " (memory, not in script)") or ("Cookie retrieved but test failed: " .. tostring(who)))
							if alive() and cSub == "Find" then renderCreator() end
						end)
					end, 28)
					local cbox = mk("TextBox", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Paste one or many .ROBLOSECURITY (separate by line / comma)", PlaceholderColor3 = DIM, ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Font = FONT, TextSize = 11, TextColor3 = TXT, TextXAlignment = LEFT, LayoutOrder = nextOrd() }, list)
					corner(cbox, 10)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, cbox)
					cbtn("Save & test cookie", function()
						local v = cbox.Text
						cbox.Text = ""
						local toks = {}
						for tk in tostring(v):gmatch("[^%s,;]+") do
							local c = U.cleanCookie(tk)
							if #c > 50 then toks[#toks + 1] = c end
						end
						if #toks == 0 then say("Paste the cookie first.") return end
						task.spawn(function()
							local okN = 0
							for i, c in ipairs(toks) do
								say(string.format("Tes cookie %d/%d...", i, #toks))
								local okT, who = U.cookieTestFor(c)
								if okT then
									okN += 1
									pcall(U.ckAdd, who, c)
									if not U.cookie then U.setCookie(c, "manual") end
								end
							end
							say(okN .. "/" .. #toks .. " cookie valid & saved" .. ((okN < #toks) and (" · " .. (#toks - okN) .. " rejected (dead/wrong)") or ""))
							if alive() and cSub == "Find" then renderCreator() end
						end)
					end, 28)
					do
						local mb = cbtn("", function(b)
							state.ckMulti = not state.ckMulti
							saveSoon()
							b.Text = "Use all cookies (rotation): " .. (state.ckMulti and "ON" or "OFF")
							b.TextColor3 = state.ckMulti and C3(70, 220, 120) or TXT
						end, 28)
						mb.Text = "Use all cookies (rotation): " .. (state.ckMulti and "ON" or "OFF")
						mb.TextColor3 = state.ckMulti and C3(70, 220, 120) or TXT
					end
					do
						local pbox = mk("TextBox", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, Text = U.ckPassGet(), PlaceholderText = "Cookie sync password (min 8 chars, stored locally on this device only)", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 11, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrd() }, list)
						corner(pbox, 10)
						mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, pbox)
						cbtn("Send cookie to cloud (encrypted)", function()
							local pw = pbox.Text
							task.spawn(function()
								local ok2, r = U.ckCloudPush(pw)
								if ok2 then U.ckPassSet(pw) end
								say(ok2 and ("Sent (" .. tostring(r) .. " cookie, encrypted). On another device: enter the same password then Fetch.") or ("Failed: " .. tostring(r)))
							end)
						end, 28)
						cbtn("Fetch cookie from cloud (password above)", function()
							local pw = pbox.Text
							task.spawn(function()
								local ok2, r = U.ckCloudPull(pw)
								if ok2 then U.ckPassSet(pw) end
								say(ok2 and ("Done: " .. tostring(r) .. " new cookie added.") or ("Failed: " .. tostring(r)))
								if ok2 and alive() and cSub == "Find" then renderCreator() end
							end)
						end, 28)
					end
					if U.cookie then
						cbtn("Remove active cookie", function() U.setCookie("") say("Cookie released.") renderCreator() end, 28)
					end
					local cl = U.ckLoad()
					if #cl > 0 then
						local ch = lab(list, "{i:save} SAVED COOKIES / HISTORY (" .. #cl .. ")  \u{2022}  local file, not in the script code", 10, FONTK, TXT, nil, UDim2.new(1, 0, 0, 20))
						ch.LayoutOrder = nextOrd()
						acc(ch, "TextColor3")
						for i, e in ipairs(cl) do
							if i > 5 then break end
							local on = (e.c ~= nil and U.cookie == e.c)
							local rowF = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
							corner(rowF, 10)
							lab(rowF, (on and "ON " or "") .. tostring(e.n or "?") .. "  \u{2022}  " .. U.ago(e.t) .. (e.c and ("  \u{2022}  ..." .. e.c:sub(-6)) or "  \u{2022}  Locked"), 11, FONTB, on and C3(70, 220, 120) or TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -176, 1, 0)).TextTruncate = Enum.TextTruncate.AtEnd
							do
								local cpb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -108, 0.5, 0), Size = UDim2.fromOffset(60, 24), BackgroundColor3 = SURF2, Text = "Copy", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, rowF)
								corner(cpb, 12)
								cpb.MouseButton1Click:Connect(function()
									click()
									local okC = e.c and copyText(e.c)
									cpb.Text = okC and "Copied" or "Failed"
									say(okC and ("Cookie " .. tostring(e.n or "?") .. " copied to clipboard.") or "Failed to copy (executor has no setclipboard).")
									task.delay(1.6, function() if cpb.Parent then cpb.Text = "Copy" end end)
								end)
							end
							local ub = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0), Size = UDim2.fromOffset(60, 24), BackgroundColor3 = SURF2, Text = on and "Active" or "Use", Font = FONTB, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, rowF)
							corner(ub, 12)
							acc(ub, "BackgroundColor3")
							ub.MouseButton1Click:Connect(function()
								click()
								local okU, nm = U.ckUse(i)
								say(okU and ("Cookie " .. tostring(nm) .. " used.") or "Failed.")
								renderCreator()
							end)
							local db = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(30, 24), BackgroundColor3 = C3(150, 55, 62), Text = "{i:x}", Font = FONTB, TextSize = 11, TextColor3 = WHITE, AutoButtonColor = false }, rowF)
							corner(db, 12)
							db.MouseButton1Click:Connect(function() click() U.ckDel(i) renderCreator() end)
						end
						cbtn("Show all / search username (" .. #cl .. ")", function() ckPopup() end, 28)
					end
				end
				local box = mk("TextBox", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = lookDraft, PlaceholderText = "Username or UserId...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT, LayoutOrder = nextOrd() }, list)
				corner(box, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, box)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 36) }, box):Destroy()
				box:FindFirstChildOfClass("UIPadding").PaddingRight = UDim.new(0, 36)
				local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = SURF2, Text = "{i:x}", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, Visible = lookDraft ~= "", ZIndex = 3 }, box)
				corner(xb, 12)
				box:GetPropertyChangedSignal("Text"):Connect(function() lookDraft = box.Text xb.Visible = box.Text ~= "" end)
				xb.MouseButton1Click:Connect(function()
					click()
					box.Text = ""
					lookDraft, lookRes, lookErr, lookCands = "", nil, "", nil
					lookItems, lookItemsUid = nil, nil
					local F = U.fnd
					if F.running then F.cancel = true end
					F.hit, F.status, F.uid = nil, "", nil
					renderCreator()
				end)
				local function doLook()
					local q = lookDraft
					if q:gsub("%s", "") == "" then say("Enter a username / UserId first.") return end
					say("Searching " .. q .. "...")
					task.spawn(function()
						local r, err = U.lookup(q, function(basic)
							basic.loading = true
							lookRes, lookErr, lookCands = basic, "", nil
							if cSub == "Find" and alive() then renderCreator() end
						end, function(rr)
							if alive() and cSub == "Find" and lookRes == rr then renderCreator() end
						end)
						if not alive() then return end
						if not r then
							say("Not found: " .. tostring(err))
							lookRes, lookErr = nil, "Not found: " .. tostring(err) .. " (check spelling; similar name suggestions below if any)"
							local c = U.search(q)
							lookCands = (c and #c > 0) and c or nil
						else
							say("Found.")
							pcall(U.histAdd, r.uid, r.name, r.display)
							lookRes, lookErr, lookCands = r, "", nil
						end
						if cSub == "Find" then renderCreator() end
					end)
				end
				box.FocusLost:Connect(function(enter) if enter then doLook() end end)
				local sb = cbtn("Search player", doLook)
				acc(sb, "BackgroundColor3")
				sb.TextColor3 = INK
				if not lookRes then
					local wb
					wb = cbtn("Player notification saved: " .. (state.watch ~= false and "ON" or "OFF"), function()
						state.watch = not (state.watch ~= false)
						saveSoon()
						wb.Text = "Player notification saved: " .. (state.watch ~= false and "ON" or "OFF")
					end, 28)
					local function personRows(title, arr)
						local hh = lab(list, title, 11, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
						hh.LayoutOrder = nextOrd()
						acc(hh, "TextColor3")
						if #arr == 0 then emptyNote("(empty)") return end
						for _, it in ipairs(arr) do
							local rowF = userRow(it.uid, it.display, it.name, "", "")
							local go = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 15), Size = UDim2.fromOffset(56, 22), BackgroundColor3 = SURF2, Text = "Search", Font = FONTB, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, rowF)
							corner(go, 11)
							acc(go, "BackgroundColor3")
							go.MouseButton1Click:Connect(function() click() lookDraft = tostring(it.uid) doLook() end)
							local st = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -70, 0, 15), Size = UDim2.fromOffset(30, 22), BackgroundColor3 = SURF2, Text = U.savedHas(it.uid) and "{i:star}" or "{i:plus}", Font = FONTB, TextSize = 14, TextColor3 = TXT, AutoButtonColor = false }, rowF)
							corner(st, 11)
							st.MouseButton1Click:Connect(function()
								click()
								local on = U.savedToggle(it.uid, it.name, it.display)
								st.Text = on and "{i:star}" or "{i:plus}"
							end)
						end
					end
					personRows("{i:star} SAVED (" .. #(state.lookSaved or {}) .. ")", state.lookSaved or {})
					personRows("SEARCH HISTORY (" .. #(state.lookHist or {}) .. ")", state.lookHist or {})
					if #(state.lookHist or {}) > 0 then
						cbtn("Clear history", function() U.histClear() renderCreator() end, 28)
					end
					cbtn("Copy saved + history (JSON)", function()
						local ok, js = pcall(function() return HttpService:JSONEncode({ saved = state.lookSaved, history = state.lookHist }) end)
						say(ok and copyText(js) and "Copied." or "Failed / clipboard not supported.")
					end, 28)
				end
				if lookErr ~= "" then
					local en = lab(list, lookErr, 11, FONTB, C3(255, 120, 110), nil, UDim2.new(1, 0, 0, 30))
					en.LayoutOrder = nextOrd()
					en.TextWrapped = true
				end
				if lookCands and not lookRes then
					for _, cd in ipairs(lookCands) do
						local rowF = userRow(cd.uid, cd.display, cd.name, "", "ID " .. tostring(cd.uid))
						local pb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = "Select", Font = FONTB, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, rowF)
						corner(pb, 11)
						acc(pb, "BackgroundColor3")
						pb.MouseButton1Click:Connect(function() click() lookDraft = tostring(cd.uid) doLook() end)
					end
				end
				if lookRes and lookRes.uid then
					cbtn("Copy avatar (wear their look)", function()
						task.spawn(function()
							local ok, err = U.ccatCopyAvatar(lookRes.uid, lookRes.name)
							say(ok and ("Avatar copied (" .. tostring(err) .. ") - Visual > Worn to remove it.") or tostring(err))
						end)
					end, 30)
					if U.ccat and U.ccat.on and U.ccat.on.copy then
						cbtn("Restore my avatar", function() U.ccatUnequip("copy") say("Avatar restored.") end, 28)
					end
				end
				do -- ALL SERVERS SEARCH RESULTS (automatic)
					local F = U.fnd
					if lookRes and F.uid == lookRes.uid and (F.running or F.status ~= "") and lookRes.src ~= "this server" then
						local ok = F.hit ~= nil
						local col = ok and C3(70, 220, 120) or (F.running and C3(90, 170, 255) or DIM)
						local panel = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
						corner(panel, 12)
						mk("UIStroke", { Color = col, Thickness = 1.5, Transparency = 0.35 }, panel)
						mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, panel)
						mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, panel)
						local hd = lab(panel, "{i:globe} SCAN SERVER", 11, FONTK, col, nil, UDim2.new(1, 0, 0, 16))
						hd.LayoutOrder = 1
						local fst = lab(panel, F.status, 11, FONTB, TXT, nil, UDim2.new(1, 0, 0, 30))
						fst.LayoutOrder = 2
						fst.TextWrapped = true
						U.fndUpd = function() if alive() and fst.Parent then fst.Text = F.status end end
						local function pb(text, ord, fn, accent)
							local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = ord }, panel)
							corner(b, 9)
							if accent then b.BackgroundColor3 = C3(46, 190, 110) b.TextColor3 = INK end
							b.MouseButton1Click:Connect(function() click() fn() end)
							return b
						end
						if F.hit then
							local h = F.hit
							do
								local ct = lookRes.srvCountry and ("{i:map-pin} Server country: " .. lookRes.srvCountry .. (lookRes.srvLoc and ("\n    Kota/region: " .. lookRes.srvLoc) or ""))
									or (lookRes.geoErr and ("{i:map-pin} Server location not readable yet: " .. tostring(lookRes.geoErr)) or "{i:map-pin} Finding server location...")
								local cl = lab(panel, ct, 13, FONTK, lookRes.srvCountry and C3(255, 205, 90) or DIM, nil, UDim2.new(1, 0, 0, lookRes.srvCountry and 36 or 20))
								cl.LayoutOrder = 2
								cl.TextWrapped = true
							end
							do
								local vt = h.verified and "{i:circle-check} Verified (Roblox presence matches this server)" or h.weak and "{i:triangle-alert} Head matches but body differs (maybe someone else or a recent avatar change)" or ("{i:triangle-alert} Avatar matches, not verified" .. (h.ambiguous and (" (" .. tostring(h.ambiguous) .. " players with the same avatar, could be the wrong person)") or ""))
								local vl = lab(panel, vt, 11, FONTB, h.verified and C3(70, 220, 120) or C3(255, 190, 70), nil, UDim2.new(1, 0, 0, 30))
								vl.LayoutOrder = 2
								vl.TextWrapped = true
							end
							pb("{i:rocket} Join server dia" .. (h.playing and (" (" .. tostring(h.playing) .. "/" .. tostring(h.maxPlayers) .. ")") or ""), 3, function()
								if tostring(h.jobId) == tostring(game.JobId) then say("You are already in the same server.") return end
								say("Join server...")
								U.quiet("Trying to join scanned server...")
								U.join(h.place or game.PlaceId, h.jobId, function(ok2, err)
									if ok2 then return end
									say("Failed to join: " .. tostring(err))
									U.note("Failed to join server (" .. tostring(err):sub(1, 90) .. ")")
								end)
							end, true)
							pb("Copy JobId", 4, function() say(copyText(tostring(h.jobId)) and "JobId copied." or "Clipboard not supported.") end)
						elseif F.running then
							pb("Stop scan", 3, function()
								F.cancel = true
							end)
						else
							if F.paused and F.uid == lookRes.uid and (F.checked or 0) > 0 then
								pb("{i:fast-forward} Resume scan", 3, function()
									U.autoFind(lookRes, function() if U.fndUpd then U.fndUpd() end end, function() if alive() and cSub == "Find" then renderCreator() end end, true)
									task.wait(0.25)
									renderCreator()
								end, true)
								pb("Restart from the beginning", 4, function()
									F.paused, F._seen, F._pending, F._target, F.cancel = false, nil, nil, nil, false
									U.autoFind(lookRes, function() if U.fndUpd then U.fndUpd() end end, function() if alive() and cSub == "Find" then renderCreator() end end, false)
									task.wait(0.25)
									renderCreator()
								end)
							else
								pb("Rescan", 3, function()
									F.paused, F._seen, F._pending, F._target, F.cancel = false, nil, nil, nil, false
									U.autoFind(lookRes, function() if U.fndUpd then U.fndUpd() end end, function() if alive() and cSub == "Find" then renderCreator() end end, false)
									task.wait(0.25)
									renderCreator()
								end, true)
							end
						end
					end
				end
				if lookRes and lookRes.src ~= "this server" and not U.fnd.running and not (U.fnd.uid == lookRes.uid and U.fnd.status ~= "") then
					local fb = cbtn("{i:search} Find players (scan server & other games)", function()
						U.autoFind(lookRes, function() if U.fndUpd then U.fndUpd() end end, function() if alive() and cSub == "Find" then renderCreator() end end)
						task.wait(0.25)
						if alive() and cSub == "Find" then renderCreator() end
					end, 34)
					acc(fb, "BackgroundColor3")
					fb.TextColor3 = INK
				end
				if lookRes and not U.fnd.running and lookRes.src ~= "this server" then
					local cr2 = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
					corner(cr2, 10)
					lab(cr2, "Lintas game: jumlah game populer", 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(0.62, 0, 1, 0))
					local cbx = mk("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(70, 22), BackgroundColor3 = SURF2, Text = tostring(state.scanCrossN or "5"), PlaceholderText = "1-30", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONTK, TextSize = 12, TextColor3 = TXT }, cr2)
					corner(cbx, 8)
					cbx:GetPropertyChangedSignal("Text"):Connect(function()
						local t = (cbx.Text:gsub("%D", "")):sub(1, 2)
						if t ~= cbx.Text then cbx.Text = t return end
						state.scanCrossN = t
						saveSoon()
					end)
					cbtn("{i:globe} Search across games (scan popular games)", function()
						say("Fetching popular games list...")
						task.spawn(function()
							local pl = U.popularPlaces(tonumber(state.scanCrossN) or 5)
							if #pl == 0 then say("Failed to fetch popular games list.") return end
							say("Scan di " .. #pl .. " popular games (after the already-suspected games)...")
							U.autoFind(lookRes, function() if U.fndUpd then U.fndUpd() end end, function() if alive() and cSub == "Find" then renderCreator() end end, false, pl)
							task.wait(0.25)
							if alive() and cSub == "Find" then renderCreator() end
						end)
					end, 30)
				end
				local r = lookRes
				if r then
					local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
					corner(card, 12)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }, card)
					mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, card)
					local top = mk("Frame", { Size = UDim2.new(1, 0, 0, 84), BackgroundTransparency = 1, LayoutOrder = 1 }, card)
					local av = mk("ImageLabel", { Size = UDim2.fromOffset(80, 80), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(r.uid) .. "&w=150&h=150" }, top)
					corner(av, 40)
					local col = ((r.status == "ingame" or r.status == "online" or r.src == "this server") and C3(70, 220, 120)) or (r.status == "studio" and C3(255, 205, 70)) or C3(130, 138, 155)
					local dot = mk("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromOffset(80, 80), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = col, BorderSizePixel = 0 }, top)
					corner(dot, 10)
					mk("UIStroke", { Color = SURF, Thickness = 3 }, dot)
					lab(top, tostring(r.display), 16, FONTK, TXT, UDim2.fromOffset(92, 4), UDim2.new(1, -92, 0, 22)).TextTruncate = Enum.TextTruncate.AtEnd
					lab(top, "@" .. tostring(r.name) .. "  \u{2022}  ID " .. tostring(r.uid), 11, FONT, DIM, UDim2.fromOffset(92, 28), UDim2.new(1, -92, 0, 16))
					local stTxt = r.loading and ".. Loading..." or ((r.status == "ingame" or r.status == "online" or r.src == "this server") and "ON Online") or (r.status == "studio" and "~ Studio") or (r.unknown and "- Status not readable" or "- Offline")
					local sl = lab(top, stTxt, 12, FONTB, col, UDim2.fromOffset(92, 48), UDim2.new(1, -92, 0, 18))
					local gl = lab(top, r.game and ("Main: " .. r.game .. ((r.place == game.PlaceId and r.src ~= "this server") and "  (game sama denganmu, beda server)" or "")) or (r.where and ("Location: " .. tostring(r.where)) or ""), 11, FONT, TXT, UDim2.fromOffset(92, 66), UDim2.new(1, -92, 0, 16))
					gl.TextTruncate = Enum.TextTruncate.AtEnd
					local function fmtIso(s)
						local y, mo, d = tostring(s):match("^(%d+)-(%d+)-(%d+)")
						if not y then return nil end
						local mn = { "Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des" }
						local t = os.time({ year = tonumber(y), month = tonumber(mo), day = tonumber(d), hour = 12 })
						local yrs = (os.time() - t) / 31557600
						return string.format("%d %s %s  (%s)", tonumber(d), mn[tonumber(mo)] or mo, y, yrs >= 1 and (math.floor(yrs) .. " yr ago") or (math.floor(yrs * 12) .. " mo ago"))
					end
					do
						local lines = {}
						if r.bio then lines[#lines + 1] = (("Bio: " .. tostring(r.bio)):gsub("%s+", " ")):sub(1, 220) end
						if r.srvCountry then lines[#lines + 1] = "Country: " .. r.srvCountry .. " (country of the game server's data center, not the player's exact location)" end
						if r.srvLoc then lines[#lines + 1] = "Their game server location: " .. r.srvLoc end
						local jd = r.created and fmtIso(r.created)
						if jd then lines[#lines + 1] = "Joined Roblox: " .. jd end
						if r.lastOnline then lines[#lines + 1] = "Last online: " .. (fmtIso(r.lastOnline) or tostring(r.lastOnline)) end
						if r.banned then lines[#lines + 1] = "Account banned" end
						if r.rolo and r.rolo.last then lines[#lines + 1] = "Seen online (Rolimons): " .. U.ago(r.rolo.last) end
						pcall(U.seenRecord, r)
						if r.act then lines[#lines + 1] = "Last badge: " .. (r.act.badge and ("\"" .. tostring(r.act.badge) .. "\"") or "?") .. "  |  from game: " .. tostring(r.act.game or "unknown") .. "  |  " .. U.ago(r.act.t) end
						do
							local sn = state.lookSeen and state.lookSeen[tostring(r.uid)]
							if sn and (sn.g or sn.p) and r.status ~= "ingame" then lines[#lines + 1] = "Last seen playing (local record): " .. tostring(sn.g or sn.p) .. "  |  " .. U.ago(sn.t) end
						end
						if r.rolo and (r.rolo.rap or r.rolo.value) then lines[#lines + 1] = "Rolimons: RAP " .. tostring(r.rolo.rap or "-") .. "  |  Value " .. tostring(r.rolo.value or "-") .. (r.rolo.rank and ("  |  Rank #" .. tostring(r.rolo.rank)) or "") end
						if r.group then lines[#lines + 1] = "Grup utama: " .. tostring(r.group) end
						if r.made then lines[#lines + 1] = "Game buatannya: " .. tostring(r.made) end
						if r.nFriends or r.nFollowers then lines[#lines + 1] = "Friends: " .. tostring(r.nFriends or "?") .. "  |  Follower: " .. tostring(r.nFollowers or "?") end
						if r.isFriend ~= nil then lines[#lines + 1] = r.isFriend and "Status: your friend (online status can be read)" or "Status: not your friend (online/server only readable if in the same server or using the script)" end
						if #lines > 0 then
							local hh = 0
							for _, ln in ipairs(lines) do hh = hh + 14 * math.max(1, math.ceil(#ln / 52)) end
							local il = lab(card, table.concat(lines, "\n"), 11, FONT, TXT, nil, UDim2.new(1, 0, 0, hh))
							il.LayoutOrder = 2
							il.TextWrapped = true
						end
					end
					local src = lab(card, "data source: " .. tostring(r.src or "-") .. (r.dbg and r.dbg ~= "" and ("  |  " .. r.dbg) or ""), 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 14))
					src.LayoutOrder = 2
					src.TextWrapped = true
					src.Size = UDim2.new(1, 0, 0, 28)
					src.TextYAlignment = Enum.TextYAlignment.Top
					local function cardBtn(text, ord, fn, accent)
						local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = ord }, card)
						corner(b, 9)
						if accent then acc(b, "BackgroundColor3") b.TextColor3 = INK end
						b.MouseButton1Click:Connect(function() click() fn() end)
						return b
					end
					if r.src == "this server" then
						cardBtn("Teleport ke dia", 3, function() say(U.tpTo(r.uid, U.tpAngle()) and ("Teleport ke " .. tostring(r.display) .. " (" .. U.TPN[U.tps.side] .. ", " .. U.tpAngle() .. "\u{00B0}).") or "Failed (character not found yet).") end, true)
						cardBtn("Spectate / stop spectating", 3, function()
							if U.isSpec(r.uid) then U.spectate(nil) say("Spectate stopped.") else say(U.spectate(r.uid) and "Spectate " .. tostring(r.display) .. "." or "Failed to spectate.") end
						end)
						cardBtn("Highlight dia", 3, function()
							local pl = Players:GetPlayerByUserId(r.uid)
							if pl then U.hlSet(pl, not U.hlIs(pl)) say(U.hlIs(pl) and "Highlight on." or "Highlight off.") end
						end)
					elseif r.status == "ingame" and r.place and r.job and r.job ~= "" then
						cardBtn("Join this player", 3, function()
							if tostring(r.job) == tostring(game.JobId) then say("You are already in the same server.") return end
							say("Join " .. tostring(r.display) .. "...")
							U.quiet("Trying to join " .. tostring(r.display) .. "...")
							U.join(r.place, r.job, function(ok, err)
								if ok then return end
								say("Failed to join server: " .. tostring(err) .. "  -> joining their game (random server).")
								U.note("Failed to join server directly (" .. tostring(err):sub(1, 90) .. "). Joining their game...")
								task.wait(2)
								U.joinGame(r.place)
							end)
						end, true)
					elseif r.status == "ingame" and r.place then
						cardBtn("Join their game (random server)", 3, function() U.joinGame(r.place) end, true)
					else
						lab(card, r.status == "offline" and not r.unknown and "They are offline, can't join." or "Join unavailable: the server location can't be read. Join works automatically if they are your friend, in the same server, or use this script.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 30)).LayoutOrder = 3
					end
					do
						local sn = state.lookSeen and state.lookSeen[tostring(r.uid)]
						if not r.place and sn and sn.p then
							cardBtn("Join last seen game: " .. tostring(sn.g or sn.p) .. " (random server)", 3, function() U.joinGame(sn.p) end)
						end
					end
					if not r.place and r.act and r.act.place then
						cardBtn("Join their last game: " .. tostring(r.act.game or r.act.place) .. " (random server)", 3, function() U.joinGame(r.act.place) end)
					end
					local svBtn
					svBtn = cardBtn(U.savedHas(r.uid) and "{i:star} Saved (tap to remove)" or "{i:plus} Save this player", 4, function()
						local on = U.savedToggle(r.uid, r.name, r.display)
						svBtn.Text = on and "{i:star} Saved (tap to remove)" or "{i:plus} Save this player"
						say(on and "Saved." or "Removed from saved.")
					end)
					cardBtn("Refresh status", 4, function() lookDraft = tostring(r.uid) doLook() end)
					cardBtn("Copy UserId", 5, function() say(copyText(tostring(r.uid)) and "UserId copied." or "Clipboard not supported.") end)
					if can("avatar") then
						cardBtn("View avatar items (pick one / real copy)", 8, function()
							say("Membaca item...")
							task.spawn(function()
								local arr, err = U.avatarItems(r.uid)
								if not arr then say("Failed: " .. tostring(err)) return end
								lookItems, lookItemsUid = arr, r.uid
								say(#arr .. " items found.")
								if cSub == "Find" then renderCreator() end
							end)
						end)
					end
				end
				do
					local mh = lab(list, "JOIN MANUAL (link / PlaceId + JobId)", 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
					mh.LayoutOrder = nextOrd()
					acc(mh, "TextColor3")
					bigNote("If your friend sent a join link (roblox.com/games/start?placeId=...&gameInstanceId=...) or a PlaceId and JobId number, paste it here. A single number = join that game in a random server.", 44)
					local mb = mk("TextBox", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = manDraft, PlaceholderText = "Join link or: PlaceId JobId", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT, LayoutOrder = nextOrd() }, list)
					corner(mb, 10)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, mb)
					mb:GetPropertyChangedSignal("Text"):Connect(function() manDraft = mb.Text end)
					cbtn("Join now", function()
						local s = manDraft
						local pid = s:match("placeId=(%d+)") or s:match("^%s*(%d+)")
						local jid = s:match("gameInstanceId=([%w%-]+)") or s:match("^%s*%d+[%s,]+([%w%-]+)")
						if not pid then say("No PlaceId in that text.") return end
						if jid then
							say("Join server " .. pid .. "...")
							U.quiet("Trying to join server...")
							U.join(pid, jid, function(ok, err)
								if ok then return end
								say("Failed to join server: " .. tostring(err) .. "  -> joining their game.")
								task.wait(2)
								U.joinGame(pid)
							end)
						else
							say("Join game " .. pid .. " (random server)...")
							U.joinGame(pid)
						end
					end)
				end
				gameBrowser()
				if lookItems and lookRes and lookItemsUid == lookRes.uid and can("avatar") then
					local ih = lab(list, "ITEM AVATAR (" .. #lookItems .. ")", 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
					ih.LayoutOrder = nextOrd()
					acc(ih, "TextColor3")
					local armedBuy = false
					local rc
					rc = cbtn("Real copy: buy all items", function()
						if not armedBuy then
							armedBuy = true
							rc.Text = "Sure? Every item shows a Roblox purchase prompt. Click again."
							task.delay(4, function() armedBuy = false if rc.Parent then rc.Text = "Real copy: buy all items" end end)
							return
						end
						armedBuy = false
						rc.Text = "Real copy: buy all items"
						task.spawn(function()
							local cnt = { bought = 0, owned = 0, notforsale = 0, skipped = 0 }
							for i, it in ipairs(lookItems) do
								if not alive() then return end
								say("Item " .. i .. "/" .. #lookItems .. ": " .. tostring(it.name))
								local res = U.itemBuy(it.id)
								cnt[res] = (cnt[res] or 0) + 1
							end
							say(string.format("Done. Bought %d, already owned %d, not for sale %d, skipped %d. Equip via the Roblox Avatar Editor (can't be done automatically from inside the game).", cnt.bought, cnt.owned, cnt.notforsale, cnt.skipped))
						end)
					end)
					acc(rc, "BackgroundColor3")
					rc.TextColor3 = INK
					for _, it in ipairs(lookItems) do
						local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
						corner(row, 10)
						local nl = lab(row, tostring(it.name), 12, FONTB, TXT, UDim2.fromOffset(10, 3), UDim2.new(1, -150, 0, 18))
						nl.TextTruncate = Enum.TextTruncate.AtEnd
						lab(row, tostring(it.kind) .. "  \u{2022}  " .. tostring(it.id), 10, FONT, DIM, UDim2.fromOffset(10, 21), UDim2.new(1, -150, 0, 14))
						local function rb(text, x, fn)
							local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(60, 24), BackgroundColor3 = SURF2, Text = text, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, row)
							corner(b, 12)
							b.MouseButton1Click:Connect(function() click() fn() end)
						end
						rb("Use", -74, function()
							task.spawn(function()
								local ok, err = U.itemWear(it.id)
								say(ok and ("In use: " .. tostring(it.name)) or ("Failed: " .. tostring(err)))
							end)
						end)
						rb("Beli", -8, function()
							task.spawn(function()
								local res = U.itemBuy(it.id)
								say(res == "owned" and "You already own this item." or res == "notforsale" and "This item is not for sale." or res == "bought" and "Purchased successfully." or "Purchase cancelled.")
							end)
						end)
					end
				end
				cookieSection()
				return true
			end
			return false
		end
		local function extra28d(sub)
			if sub == "SAccess" then
				if not isOwner then bigNote("Only the owner can manage script access.", 30) return true end
				if not CONFIG.PRESENCE_URL then bigNote("Set CONFIG.PRESENCE_URL first (Script Access is stored in that database).", 40) return true end
				local my = renderTok
				local fb = U.fb
				local function msNow() return os.time() * 1000 end
				bigNote("Script Access is the FIRST gate: without it nobody can open the script, whatever other access they have. Add someone by username / UserId, or pick from the execution history below (their runs are recorded while they wait).", 70)
				local sbox = mk("TextBox", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = U.saDraft or "", PlaceholderText = "Username or UserId...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT, LayoutOrder = nextOrd() }, list)
				corner(sbox, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, sbox)
				sbox:GetPropertyChangedSignal("Text"):Connect(function() U.saDraft = sbox.Text end)
				local function giveAccess(uid, name)
					task.spawn(function()
						local _, ok = fb("PUT", "sa/" .. uid, { n = name, by = player.Name, t = msNow() })
						if ok then fb("DELETE", "sablock/" .. uid) end
						if ok then fb("DELETE", "req/" .. uid) end
						say(ok and ("Script access given to " .. tostring(name) .. " (ID " .. tostring(uid) .. "). They get in automatically.") or "Failed to save (check the database URL / rules).")
						if alive() and cSub == "SAccess" then renderCreator() end
					end)
				end
				local function addTyped()
					local q = U.saDraft or ""
					if q:gsub("%s", "") == "" then say("Type a username / UserId first.") return end
					say("Looking up...")
					task.spawn(function()
						local r, err = U.resolve(q)
						if not r then say("Not found: " .. tostring(err)) return end
						if CONFIG.CREATORS[r.uid] then say(r.name .. " is already an owner.") return end
						U.saDraft = ""
						giveAccess(r.uid, r.name)
					end)
				end
				sbox.FocusLost:Connect(function(enter) if enter then addTyped() end end)
				local gb = cbtn("Give script access", addTyped)
				acc(gb, "BackgroundColor3")
				gb.TextColor3 = INK
				local pvb = cbtn("Preview no-access screen", function()
					if U.previewGate then U.previewGate() end
				end)
				local function saRow(uid, display, name, line2, btns)
					local bw = 8
					for _, b in ipairs(btns) do bw = bw + b[2] + 6 end
					local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = SURF, LayoutOrder = nextOrd() }, list)
					corner(f, 10)
					local av = mk("ImageLabel", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(uid) .. "&w=150&h=150" }, f)
					corner(av, 19)
					lab(f, tostring(display or name or "?") .. "  @" .. tostring(name or "?"), 12, FONTK, TXT, UDim2.fromOffset(54, 8), UDim2.new(1, -54 - bw, 0, 18)).TextTruncate = Enum.TextTruncate.AtEnd
					lab(f, line2, 10, FONT, DIM, UDim2.fromOffset(54, 28), UDim2.new(1, -54 - bw, 0, 18)).TextTruncate = Enum.TextTruncate.AtEnd
					local x = -8
					for i = #btns, 1, -1 do
						local b = btns[i]
						local B = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(b[2], 28), BackgroundColor3 = b[3], Text = b[1], Font = FONTB, TextSize = 11, TextColor3 = b[4], AutoButtonColor = false }, f)
						corner(B, 14)
						if b[5] then B.MouseButton1Click:Connect(function() click() b[5]() end) else B.Active = false end
						x = x - b[2] - 6
					end
					return f
				end
				local GREENC, REDC = C3(70, 200, 120), C3(200, 70, 70)
				local ld = bigNote("Loading...", 20)
				task.spawn(function()
					local sa, ok1 = fb("GET", "sa")
					local rq = fb("GET", "req")
					local hs, ok3 = fb("GET", "hist")
					if my ~= renderTok or not alive() then return end
					ld:Destroy()
					if not ok1 or type(sa) ~= "table" then bigNote("Couldn't read the database: " .. tostring(U.fbErr or "?") .. "\nTurn Anonymous sign-in ON and set rules: { \"rules\": { \".read\": \"auth != null\", \".write\": \"auth != null\" } }", 40) return end
					local function head(t)
						local h = lab(list, t, 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
						h.LayoutOrder = nextOrd()
						acc(h, "TextColor3")
					end
					-- permintaan
					local reqArr = {}
					for u, v in pairs(type(rq) == "table" and rq or {}) do
						if type(v) == "table" and v.n then reqArr[#reqArr + 1] = { uid = u, n = v.n, d = v.d, m = v.m, t = tonumber(v.t) or 0 } end
					end
					table.sort(reqArr, function(a, b) return a.t > b.t end)
					head("REQUESTS: " .. #reqArr)
					if #reqArr == 0 then emptyNote("No pending requests.") end
					for _, it in ipairs(reqArr) do
						saRow(it.uid, it.d, it.n, "requested " .. os.date("%d/%m %H:%M", math.floor(it.t / 1000)), {
							{ "Allow", 56, GREENC, INK, function() giveAccess(it.uid, it.n) end },
							{ "Dismiss", 64, SURF2, TXT, function()
								task.spawn(function()
									fb("DELETE", "req/" .. it.uid)
									if alive() and cSub == "SAccess" then renderCreator() end
								end)
							end },
						})
						local w = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
						mk("UIPadding", { PaddingLeft = UDim.new(0, 18) }, w)
						local m = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = SURF2, TextWrapped = true, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, Text = tostring(it.m or "") }, w)
						corner(m, 8)
						mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7) }, m)
					end
					-- those with access
					local saArr = {}
					for u, v in pairs(sa) do
						if type(v) == "table" and v.n then saArr[#saArr + 1] = { uid = u, n = v.n, by = v.by, t = tonumber(v.t) or 0 } end
					end
					table.sort(saArr, function(a, b) return a.t > b.t end)
					head("HAS SCRIPT ACCESS: " .. #saArr)
					if #saArr == 0 then emptyNote("Nobody besides the owners yet.") end
					for _, it in ipairs(saArr) do
						saRow(it.uid, it.n, it.n, "given " .. os.date("%d/%m %H:%M", math.floor(it.t / 1000)) .. "  \u{2022}  by " .. tostring(it.by or "?"), {
							{ "Revoke", 62, REDC, WHITE, function()
								task.spawn(function()
									local _, ok = fb("DELETE", "sa/" .. it.uid)
									if ok then fb("PUT", "sablock/" .. it.uid, { t = msNow(), by = player.Name }) end
									say(ok and ("Script access of " .. tostring(it.n) .. " removed.") or "Failed to remove.")
									if alive() and cSub == "SAccess" then renderCreator() end
								end)
							end },
						})
					end
					-- history
					local hArr = {}
					for u, v in pairs(ok3 and type(hs) == "table" and hs or {}) do
						if type(v) == "table" and v.n then hArr[#hArr + 1] = { uid = u, n = v.n, d = v.d, c = tonumber(v.c) or 1, t = tonumber(v.t) or 0, dev = v.dev, ex = v.ex } end
					end
					table.sort(hArr, function(a, b) return a.t > b.t end)
					head("EXECUTION HISTORY: " .. #hArr)
					if #hArr == 0 then emptyNote("No executions recorded yet.") end
					for i, it in ipairs(hArr) do
						if i > 80 then break end
						local owned = sa[it.uid] ~= nil and type(sa[it.uid]) == "table" and sa[it.uid].n ~= nil
						local isOwn = CONFIG.CREATORS[tonumber(it.uid) or 0] == true
						local line = "x" .. it.c .. "  \u{2022}  " .. os.date("%d/%m %H:%M", math.floor(it.t / 1000)) .. "  \u{2022}  " .. tostring(it.dev or "?") .. "  \u{2022}  " .. tostring(it.ex or "?")
						local btns
						if isOwn then btns = { { "Owner", 56, SURF2, DIM } }
						elseif owned then btns = { { "{i:check} Access", 76, SURF2, GREENC } }
						else btns = { { "Allow", 56, GREENC, INK, function() giveAccess(it.uid, it.n) end } } end
						saRow(it.uid, it.d, it.n, line, btns)
					end
				end)
				return true
			elseif sub == "Access" then
				if not isOwner then bigNote("Only the owner can manage access.", 30) return true end
				if not CONFIG.PRESENCE_URL then bigNote("Fill in CONFIG.PRESENCE_URL first (see the Online tab). Access is stored in that database.", 40) return true end
				local my = renderTok
				bigNote("Give access to another player: type a username / UserId. They get the PREMIUM tab (features per the permissions you enable, green = active) after running the script again. Only the owner can manage access.", 56)
				local box = mk("TextBox", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SURF, Text = accDraft, PlaceholderText = "Username or UserId...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT, LayoutOrder = nextOrd() }, list)
				corner(box, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, box)
				box:GetPropertyChangedSignal("Text"):Connect(function() accDraft = box.Text end)
				local DURS = { { "1 hr", 3600 }, { "1 day", 86400 }, { "7 days", 604800 }, { "30 days", 2592000 }, { "Permanen", 0 } }
				local durRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
				mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, durRow)
				local chips = {}
				local function styleChips()
					for i, c in ipairs(chips) do
						c.BackgroundColor3 = (i == accDur) and TXT or SURF
						c.TextColor3 = (i == accDur) and INK or DIM
					end
				end
				for i, d in ipairs(DURS) do
					local c = mk("TextButton", { Size = UDim2.new(0.2, -4, 1, 0), BackgroundColor3 = SURF, Text = d[1], Font = FONTB, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = i }, durRow)
					corner(c, 14)
					chips[i] = c
					c.MouseButton1Click:Connect(function() click() accDur = i styleChips() end)
				end
				styleChips()
				local dbox = mk("TextBox", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, Text = accCustom, PlaceholderText = "Or type your own duration: 90 minutes / 5 hours / 3 days / 2 weeks / 1 month", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT, LayoutOrder = nextOrd() }, list)
				corner(dbox, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, dbox)
				dbox:GetPropertyChangedSignal("Text"):Connect(function() accCustom = dbox.Text end)
				local function parseDur(s)
					s = s:lower():gsub("^%s+", ""):gsub("%s+$", "")
					if s == "" then return nil end
					local n, u = s:match("^(%d+%.?%d*)%s*(%a*)$")
					n = tonumber(n)
					if not n or n <= 0 then return false end
					local m = { m = 60, min = 60, menit = 60, minute = 60, minutes = 60, j = 3600, jam = 3600, h = 86400, hari = 86400, d = 86400, day = 86400, days = 86400, hr = 3600, hour = 3600, hours = 3600, mgg = 604800, minggu = 604800, w = 604800, week = 604800, weeks = 604800, bln = 2592000, bulan = 2592000, month = 2592000, months = 2592000 }
					local mul = m[u == "" and "days" or u]
					if not mul then return false end
					return math.floor(n * mul)
				end
				local function grant()
					local q = accDraft
					if q:gsub("%s", "") == "" then say("Enter a username / UserId first.") return end
					say("Processing...")
					task.spawn(function()
						local r, err = U.resolve(q)
						if not r then say("Not found: " .. tostring(err)) return end
						if CONFIG.CREATORS[r.uid] then say(r.name .. " is already an owner.") return end
						local secs = parseDur(accCustom)
						if secs == false then say("Invalid duration. Examples: 90 minutes, 5 hours, 3 days, 2 weeks.") return end
						if secs == nil then secs = DURS[accDur][2] end
						local expMs = secs > 0 and (os.time() + secs) * 1000 or nil
						local ok = U.accessGrant(r.uid, r.name, expMs)
						say(ok and ("Access granted to " .. r.name .. " (ID " .. r.uid .. ") - " .. (expMs and ("for " .. fmtDur(secs)) or "permanen") .. ".") or "Failed to save (check Firebase URL/rules).")
						if ok then accDraft = "" end
						if alive() and cSub == "Access" then renderCreator() end
					end)
				end
				box.FocusLost:Connect(function(enter) if enter then grant() end end)
				local gb = cbtn("Grant Creator access", grant)
				acc(gb, "BackgroundColor3")
				gb.TextColor3 = INK
				local ld = bigNote("Loading access list...", 20)
				task.spawn(function()
					local arr = U.accessList()
					if my ~= renderTok or not alive() then return end
					ld:Destroy()
					if not arr then bigNote("Failed to read access list.", 20) return end
					local h = lab(list, "HAS ACCESS: " .. #arr, 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 22))
					h.LayoutOrder = nextOrd()
					acc(h, "TextColor3")
					if #arr == 0 then emptyNote("Nobody has been given access yet.") end
					for _, it in ipairs(arr) do
						local left = type(it.exp) == "number" and (it.exp / 1000 - os.time()) or nil
						local rowF = userRow(it.uid, it.n, it.n, "", (left and (left > 0 and ("sisa " .. fmtDur(left)) or "kedaluwarsa") or "permanen") .. "  \u{2022}  by " .. tostring(it.by or "?"))
						do
							local perm = it.perm
							local prow = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = nextOrd() }, list)
							mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, prow)
							for pi, pk in ipairs({ { "online", "Online/Join" }, { "bring", "Bring" }, { "troll", "Troll" }, { "broadcast", "Announce" }, { "tools", "Tools" }, { "find", "Find" }, { "avatar", "Avatar" }, { "stats", "Stats" } }) do
								local c = mk("TextButton", { Size = UDim2.new(1 / 8, -4, 1, 0), BackgroundColor3 = SURF, Text = pk[2], Font = FONTB, TextSize = 10, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = pi }, prow)
								corner(c, 13)
								local function paintC()
									c.BackgroundColor3 = perm[pk[1]] and C3(70, 200, 120) or SURF
									c.TextColor3 = perm[pk[1]] and INK or DIM
								end
								paintC()
								c.MouseButton1Click:Connect(function()
									click()
									perm[pk[1]] = not perm[pk[1]]
									paintC()
									task.spawn(function()
										local full = {}
										for k2, v2 in pairs(perm) do full[k2] = v2 end
										for _, k in ipairs({ "online", "bring", "troll", "broadcast", "tools", "find", "avatar", "stats" }) do full[k] = perm[k] == true end
										if not U.accessPerm(it.uid, full) then say("Failed to save permission.") else say("Permission " .. tostring(it.n) .. " updated (active when they run the script again).") end
									end)
								end)
							end
								-- ===== TOOLS ACCESS: restrict features in the Tools tab per user (live, no rejoin) =====
								local function nBlocked()
									local n = 0
									for k2, v2 in pairs(perm) do if tostring(k2):sub(1, 2) == "x_" and v2 == true then n += 1 end end
									return n
								end
								local tb = mk("TextButton", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = SURF, Text = "", Font = FONTB, TextSize = 10, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = nextOrd() }, list)
								corner(tb, 13)
								local tgrid = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = nextOrd() }, list)
								mk("UIGridLayout", { CellSize = UDim2.new(0.25, -4, 0, 24), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tgrid)
								local function paintTb() tb.Text = "Tools access  \u{2022}  " .. nBlocked() .. " blocked  " .. (tgrid.Visible and "\u{25B4}" or "\u{25BE}") end
								paintTb()
								tb.MouseButton1Click:Connect(function() click() tgrid.Visible = not tgrid.Visible paintTb() end)
								for ti, tn in ipairs(U.toolNames or {}) do
									local c = mk("TextButton", { BackgroundColor3 = SURF, Text = tn, Font = FONTB, TextSize = 9, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = ti, TextScaled = true }, tgrid)
									mk("UITextSizeConstraint", { MaxTextSize = 9, MinTextSize = 6 }, c)
									corner(c, 12)
									local function paintT()
										local blocked = perm["x_" .. tn] == true
										c.BackgroundColor3 = blocked and C3(196, 58, 66) or SURF
										c.TextColor3 = WHITE
									end
									paintT()
									c.MouseButton1Click:Connect(function()
										click()
										perm["x_" .. tn] = (not (perm["x_" .. tn] == true)) or nil
										paintT() paintTb()
										task.spawn(function()
											local full = {}
											for k2, v2 in pairs(perm) do full[k2] = v2 end
											for _, k in ipairs({ "online", "bring", "troll", "broadcast", "tools", "find", "avatar", "stats" }) do full[k] = perm[k] == true end
											if not U.accessPerm(it.uid, full) then say("Failed to save permission.") else say("Tools access " .. tostring(it.n) .. " updated (live, no rejoin).") end
										end)
									end)
								end
						end
						local rb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = C3(200, 70, 70), Text = "Cabut", Font = FONTB, TextSize = 11, TextColor3 = WHITE, AutoButtonColor = false }, rowF)
						corner(rb, 11)
						rb.MouseButton1Click:Connect(function()
							click()
							task.spawn(function()
								local ok = U.accessRevoke(it.uid)
								say(ok and ("Access " .. tostring(it.n) .. " dicabut.") or "Failed to revoke.")
								if alive() and cSub == "Access" then renderCreator() end
							end)
						end)
					end
				end)
				return true
			end
			return false
		end
		renderCreator = function()
			renderTok = renderTok + 1
			do
				local keepY = (U.rcLastSub == cSub) and list.CanvasPosition.Y or 0
				U.rcLastSub = cSub
				if keepY > 0 then
					for _, dl in ipairs({ 0, 0.06, 0.2 }) do
						task.delay(dl, function() pcall(function() list.CanvasPosition = Vector2.new(0, keepY) end) end)
					end
				end
			end
			if U.crPages then
				for key, p in pairs(U.crPages) do p.Visible = (cSub == key) end
				if U.crPages[cSub] then
					if U.trollPage then U.trollPage.Visible = false end
					list.Visible = false
					info.Text = ""
					return
				end
				list.Visible = true
			end
			if U.trollPage then
				U.trollPage.Parent = pageCreator
				U.trollPage.Visible = (cSub == "Troll")
				list.Visible = (cSub ~= "Troll")
				if cSub == "Troll" then info.Text = "" end
			end
			for _, c in ipairs(list:GetChildren()) do
				if c:IsA("GuiObject") then c:Destroy() end
			end
			ord = 0
			if cSub == "TabStats" then
				__rvT1_1.usagePage({ list = list, mk = mk, lab = lab, corner = corner, nextOrd = nextOrd, all = U.statsAll ~= false, mine = type(state.tabTime) == "table" and state.tabTime or {},
					SURF = SURF, SURF2 = SURF2, TXT = TXT, DIM = DIM, FONT = FONT, FONTK = FONTK,
					live = function() return alive() and cSub == "TabStats" end,
					toggle = function() U.statsAll = U.statsAll == false renderCreator() end })
			elseif cSub == "Members" then
				local my = renderTok
				__rvT1_1.membersPage({ list = list, mk = mk, lab = lab, corner = corner, nextOrd = nextOrd, creators = CONFIG.CREATORS, showGame = can("online"),
					SURF = SURF, SURF2 = SURF2, TXT = TXT, DIM = DIM, FONT = FONT, FONTK = FONTK,
					live = function() return alive() and cSub == "Members" end,
					redraw = function() renderCreator() end })
			elseif extra28(cSub) or extra28b(cSub) or extra28c(cSub) or extra28d(cSub) then
			elseif cSub == "Executions" then
				U.histPull = function(force)
					if not (U.fb and not U.histBusy and (force or os.clock() - (U.histFetchT or -99) > 8)) then return end
					U.histFetchT, U.histBusy = os.clock(), true
					task.spawn(function()
						local d = U.fb("GET", "hist")
						U.histBusy = false
						if type(d) ~= "table" then return end
						local ch = false
						for uid2, v in pairs(d) do
							if type(v) == "table" then
								local last = tonumber(v.t) or 0 if last > 1e11 then last = last / 1000 end
								local first = tonumber(v.f) or 0 if first > 1e11 then first = first / 1000 end
								local r = db.runs[tostring(uid2)] or {}
								local cnt = math.max(tonumber(v.c) or 1, tonumber(r.count) or 0)
								if (tonumber(r.count) or 0) ~= cnt or (r.last or 0) < last then ch = true end
								r.name, r.display, r.count, r.last, r.first = v.n or r.name, v.d or r.display, cnt, math.max(last, r.last or 0), first
								db.runs[tostring(uid2)] = r
							end
						end
						if (ch or force) and cSub == "Executions" and alive() and not (U.exBox and U.exBox.Parent and U.exBox:IsFocused()) then renderCreator() end
					end)
				end
				U.histPull()
				local arr = {}
				for uid, r in pairs(db.runs) do arr[#arr + 1] = { uid = uid, r = r } end
				table.sort(arr, function(a, b)
					local x, y = tonumber(a.r.count) or 1, tonumber(b.r.count) or 1
					if x ~= y then return x > y end
					return (a.r.last or 0) > (b.r.last or 0)
				end)
				local runsAll, today, cutoff = 0, 0, os.time() - 86400
				for _, it in ipairs(arr) do
					runsAll += tonumber(it.r.count) or 1
					if (it.r.last or 0) > cutoff then today += 1 end
				end
				bigNote(string.format("%d players, %d runs, %d active in the last 24 hours", #arr, runsAll, today), 20)
				local sbox = mk("TextBox", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, Text = U.exQuery or "", PlaceholderText = "Search name or ID", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, LayoutOrder = nextOrd() }, list)
				corner(sbox, 12)
				U.exBox = sbox
				sbox.FocusLost:Connect(function()
					if sbox.Text == (U.exQuery or "") then return end
					U.exQuery, U.exShown = sbox.Text, 25
					task.defer(renderCreator)
				end)
				cbtn("Refresh now", function() say("Refreshing...") U.histPull(true) end, 28)
				cbtn("Copy top 10", function()
					local L = {}
					for i = 1, math.min(10, #arr) do L[i] = string.format("%d. %s (@%s) x%d", i, tostring(arr[i].r.display or "?"), tostring(arr[i].r.name or "?"), tonumber(arr[i].r.count) or 1) end
					say(copyText(table.concat(L, "\n")) and "Top 10 copied." or "Clipboard not supported.")
				end, 28)
				local q, shown, more = (U.exQuery or ""):lower(), {}, 0
				U.exShown = U.exShown or 25
				for rank, it in ipairs(arr) do
					it.rank = rank
					if q == "" or (tostring(it.r.display) .. " " .. tostring(it.r.name) .. " " .. tostring(it.uid)):lower():find(q, 1, true) then
						if #shown < U.exShown then shown[#shown + 1] = it else more += 1 end
					end
				end
				if #shown == 0 then emptyNote(#arr == 0 and "No executions recorded yet." or "No match.") end
				-- account details (IP/device/executor) only for OWNER; guests who only get other access don't see this tab
				for _, it in ipairs(shown) do
					local row = userRow(it.uid, "#" .. it.rank .. "  " .. tostring(it.r.display or it.r.name or "?"), it.r.name, "x" .. tostring(it.r.count or 1), "last " .. os.date("%d/%m %H:%M", it.r.last or 0) .. (it.r.ip and ("  \u{B7}  IP " .. tostring(it.r.ip)) or ""))
					if isOwner then
						local hit = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, row)
						local rr = it.r
						local uuid = it.uid
						hit.MouseButton1Click:Connect(function()
							click()
							local lines = {
								"@" .. tostring(rr.name or "?") .. "  ·  ID " .. tostring(uuid),
								"Display: " .. tostring(rr.display or "?"),
								"Executions: x" .. (U.comma and U.comma(rr.count or 1) or tostring(rr.count or 1)),
								"Last: " .. os.date("%d/%m/%Y %H:%M", rr.last or 0),
							}
							if rr.device then lines[#lines + 1] = "Device: " .. tostring(rr.device) end
							if rr.executor then lines[#lines + 1] = "Executor: " .. tostring(rr.executor) end
							if rr.ip then lines[#lines + 1] = "IP: " .. tostring(rr.ip) end
							if rr.country then lines[#lines + 1] = "Country: " .. tostring(rr.country) end
							if rr.city then lines[#lines + 1] = "Kota: " .. tostring(rr.city) end
							if not (rr.device or rr.executor or rr.ip) then
								lines[#lines + 1] = "(No device meta yet — it will be filled on the next execution)"
							end
							if U._runDet and U._runDet.Parent then
								U._runDet:Destroy()
								U._runDet = nil
								return
							end
							if U._runDet then pcall(function() U._runDet:Destroy() end) U._runDet = nil end
							local det = mk("Frame", { Position = UDim2.fromOffset(20, 80), Size = UDim2.fromOffset(280, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = BG, ZIndex = 220 }, gui)
							U._runDet = det
							corner(det, 12)
							mk("UIStroke", { Color = WHITE, Transparency = 0.5, Thickness = 1.5 }, det)
							mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, det)
							mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, det)
							lab(det, "Execution details", 13, FONTK, TXT, nil, UDim2.new(1, 0, 0, 18)).LayoutOrder = 1
							local body = lab(det, table.concat(lines, "\n"), 12, FONT, DIM, nil, UDim2.new(1, 0, 0, 120))
							body.TextWrapped = true
							body.TextYAlignment = Enum.TextYAlignment.Top
							body.LayoutOrder = 2
							local close = mk("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF, Text = "Close", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 3 }, det)
							corner(close, 8)
							close.MouseButton1Click:Connect(function() click() if det.Parent then det:Destroy() end if U._runDet == det then U._runDet = nil end end)
						end)
					end
				end
				if more > 0 then cbtn("Show 25 more (" .. more .. " left)", function() U.exShown += 25 renderCreator() end, 30) end
			else
				local mine = renderTok
				local function card(e)
					local t = tonumber(e.t) and os.date("%d %b %H:%M", e.t // 1000) or ""
					local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = SURF2, LayoutOrder = nextOrd() }, list)
					corner(f, 10)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, f)
					mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, f)
					local h = lab(f, tostring(e.c or "Feedback") .. "  -  " .. tostring(e.d or "?") .. " (@" .. tostring(e.n or "?") .. ")  -  " .. t, 11, FONTB, TXT, nil, UDim2.new(1, 0, 0, 0))
					h.AutomaticSize, h.TextWrapped, h.LayoutOrder, h.RichText = Enum.AutomaticSize.Y, true, 1, false
					local m = lab(f, tostring(e.m or ""), 12, FONT, TXT, nil, UDim2.new(1, 0, 0, 0))
					m.AutomaticSize, m.TextWrapped, m.LayoutOrder, m.RichText = Enum.AutomaticSize.Y, true, 2, false
				end
				task.spawn(function()
					local data, ok
					if U.fb then data, ok = U.fb("GET", "ideas") end
					if mine ~= renderTok then return end
					local all = {}
					if ok and type(data) == "table" then
						for _, e in pairs(data) do if type(e) == "table" and type(e.m) == "string" then all[#all + 1] = e end end
						table.sort(all, function(x, y) return (tonumber(x.t) or 0) > (tonumber(y.t) or 0) end)
					end
					if #all == 0 then emptyNote(ok and "No feedback yet." or "Could not read the feedback list (check the database rules for ideas).") return end
					for i = 1, math.min(#all, 60) do card(all[i]) end
				end)
			end
		end
		local px = 0
		local function addPill(key, text, w, ok)
			if not ok then return end
			cBtns[key] = pill(text, px, 0, w)
			px = px + w + 4
		end
		addPill("SAccess", "Script Access", 98, isOwner)
		addPill("Executions", "Executions", 62, isOwner)
		addPill("Feedback", "Feedback", 62, isOwner)
		addPill("Online", "Online", 54, can("online"))
		addPill("Members", "Premium list", 84, true)
		addPill("TabStats", "Tab usage", 70, CONFIG.CREATORS[player.UserId] ~= nil)
		addPill("Broadcast", "Global announce", 110, can("broadcast"))
		addPill("Troll", "Troll", 48, can("troll"))
		addPill("Tools", "Tools", 48, can("tools"))
		addPill("Find", "Find Players", 88, can("find"))
		addPill("PSearch", "Search", 52, true)
		addPill("Friends", "Friends", 58, can("find"))
		addPill("Stats", "Stats", 48, can("stats"))
		addPill("Safety", "Safety", 54, true)
		addPill("Access", "Access", 58, isOwner)
		local mine = CONFIG.CREATORS[player.UserId] ~= nil
		addPill("Bypass", "Link bypass", 80, mine)
		addPill("Deobf", "Deobfuscator", 92, mine)
		if mine then
			local ok, pages = pcall(__rvT1_1.creatorPages, { parent = pageCreator, mk = mk, lab = lab, corner = corner, say = say,
				SURF = SURF, SURF2 = SURF2, TXT = TXT, DIM = DIM, INK = INK, FONT = FONT, FONTB = FONTB,
				apiKey = (function() local t = { 23,18,28,1,223,179,217,255,214,224,205,224,225,140,143,129,163,136,178,159,160,161,181,102,85,39,116,16,81,101,126,72,7,120,98,10,16 } for i, v in ipairs(t) do t[i] = string.char(bit32.bxor(v, (i * 7 + 93) % 256)) end return table.concat(t) end)() })
			if ok then U.crPages = pages else warn("[RV] creator pages: " .. tostring(pages)) end
		end
		pillBar.CanvasSize = UDim2.fromOffset(px, 0)
		U.creatorBtns = cBtns
		function U.creatorGoto(n)
			if cBtns[n] then
				cSub = n
				styleC()
				renderCreator()
			end
		end
		for n, b in pairs(cBtns) do
			b.MouseButton1Click:Connect(function()
				click()
				cSub = n
				styleC()
				renderCreator()
			end)
		end
		local rf = pill("Refresh", 0, 34, 80)
		rf.MouseButton1Click:Connect(function()
			click()
			renderCreator()
		end)
		local tw = pill("Tes webhook", 86, 34, 100)
		tw.MouseButton1Click:Connect(function()
			click()
			say("Sending test...")
			task.spawn(function()
				local ok, err = __rvT2_1.logExecution(true)
				say(ok and "Webhook OK: check your Discord channel." or tostring(err))
			end)
		end)
		local clr = pill("Clear local history", 192, 34, 150)
		local armed = false
		clr.MouseButton1Click:Connect(function()
			click()
			if not armed then
				armed = true
				clr.Text = "Sure? Click again"
				task.delay(3, function()
					armed = false
					clr.Text = "Clear local history"
				end)
				return
			end
			armed = false
			clr.Text = "Clear local history"
			db.runs, db.fb = {}, {}
			saveDb()
			renderCreator()
		end)
		local cpy = pill("Copy summary", 348, 34, 120)
		cpy.MouseButton1Click:Connect(function()
			click()
			local L = { "== EXECUTIONS ==" }
			for uid, r in pairs(db.runs) do
				L[#L + 1] = string.format("%s (@%s) id=%s x%s", tostring(r.display), tostring(r.name), uid, tostring(r.count))
			end
			L[#L + 1] = "== FEEDBACK =="
			for _, f in ipairs(db.fb) do
				L[#L + 1] = string.format("[%s] %s (@%s) id=%s: %s", tostring(f.cat), tostring(f.display), tostring(f.name), tostring(f.uid), tostring(f.text))
			end
			say(copyText(table.concat(L, "\n")) and "Summary copied to clipboard." or "Clipboard is not supported by this executor.")
		end)
		task.spawn(function()
			while alive() do
				task.wait(1)
				fTick = fTick + 1
				if cSub == "Executions" and pageCreator.Visible and U.histPull then U.histPull() end
				if cSub == "Members" and pageCreator.Visible and fTick % 30 == 0 and U.memRefresh then U.memRefresh() end
				if cSub == "Friends" and pageCreator.Visible and fTick % 3 == 0 and friendsCache and not fFetching then
					fFetching = true
					local arr = U.friends()
					fFetching = false
					if cSub == "Friends" then
						local sg = friendsSigOf(arr)
						if sg ~= friendsSig then
							friendsSig, friendsCache = sg, arr
							renderCreator()
						end
					end
				end
				if cSub == "Online" and pageCreator.Visible and CONFIG.PRESENCE_URL and not fetching and onlineCache then
					fetching = true
					local arr = U.presenceList()
					fetching = false
					if arr and cSub == "Online" then
						local sg = onlineSigOf(arr)
						if sg ~= onlineSig and not (onlineBox and onlineBox.Parent and onlineBox:IsFocused()) then
							onlineSig, onlineCache = sg, arr
							local cp = list.CanvasPosition
							renderCreator()
							task.defer(function() pcall(function() list.CanvasPosition = cp end) end)
						end
					end
				end
			end
		end)
		say("History below is from this device only. All users' history goes to the Discord webhook channel (a webhook can't be read back by the script).")
		if not isOwner then
			rf.Visible, tw.Visible, clr.Visible, cpy.Visible = false, false, false, false
			if not (can("online") or can("find") or can("broadcast") or can("tools") or can("stats")) then say("No features are enabled for you yet. Ask the owner to enable permissions.") end
		end
		styleC()
		renderCreator()
	end
	U.stage(0.3)
	__rvT1_3.__buildCreator()

	-- ===== LIVE ACCESS: feature permissions + Tools restrictions apply immediately (no rejoin) =====
	;(function()
		local FEATS = { "online", "bring", "troll", "broadcast", "tools", "find", "avatar", "stats" }
		local deny, lastSig = {}, nil
		local function applyDeny()
			local pills, pages = U.toolPills, U.toolPages
			if not pills then return end
			-- these moved to their own tabs, their pills stay hidden
			local moved = { ["Animation"] = true, ["Combat"] = true, ["Executor"] = true, ["Search script"] = true, ["Info"] = true, ["Fast"] = true }
			for n, b in pairs(pills) do b.Visible = not deny[n] and not moved[n] end
			for k, pg in pairs(pages or {}) do
				if pg.Visible and deny[k] then
					for _, n in ipairs(U.toolNames or {}) do
						if not deny[n] and pills[n] and pills[n].Visible then if U.gotoTool then U.gotoTool(n) end break end
					end
				end
			end
		end
		local function setCreatorTab(on)
			if tabBtns[4] then tabBtns[4].Visible = on end
			if not on and currentTab == 4 then setTab(1) end
		end
		local function poll()
			local req = httpReq()
			if not (req and CONFIG.PRESENCE_URL) then return end
			local ok, r = pcall(req, { Url = U.fbSign(CONFIG.PRESENCE_URL .. "/access/" .. Players.LocalPlayer.UserId .. ".json?t=" .. tostring(os.time())), Method = "GET" })
			if not ok or type(r) ~= "table" or type(r.Body) ~= "string" then return end
			local d
			if r.Body ~= "null" then
				local ok2, dd = pcall(function() return HttpService:JSONDecode(r.Body) end)
				if not ok2 then return end
				d = dd
			end
			local valid = type(d) == "table" and d.n ~= nil and (type(d.exp) ~= "number" or d.exp > os.time() * 1000)
			local perm = valid and type(d.perm) == "table" and d.perm or {}
			local nd, has, parts = {}, false, {}
			for k, v in pairs(perm) do
				if tostring(k):sub(1, 2) == "x_" and v == true then nd[tostring(k):sub(3)] = true end
			end
			for _, k in ipairs(FEATS) do
				if perm[k] == true then has = true parts[#parts + 1] = k end
			end
			deny = nd
			applyDeny()
			if isOwner then return end
			local sig = (valid and has) and table.concat(parts, ",") or "-"
			if sig == lastSig then return end
			local first = (lastSig == nil)
			lastSig = sig
			if sig == "-" then
				if isCreator then
					isCreator, isGuest = false, false
					table.clear(guestPerm)
					setCreatorTab(false)
					if pageCreator then pageCreator:Destroy() pageCreator = nil end
					if not first and U.toast then U.toast("RenVersal", "Premium access was removed.", "info") end
				end
				return
			end
			-- new / changed permission: rebuild the PREMIUM panel
			if first and isCreator and isGuest then
				-- already built from the initial fetch; just sync if different
				local same = true
				for _, k in ipairs(FEATS) do if (perm[k] == true) ~= (guestPerm[k] == true) then same = false end end
				if same then return end
			end
			table.clear(guestPerm)
			for _, k in ipairs(FEATS) do guestPerm[k] = perm[k] == true end
			isCreator, isGuest = true, true
			if pageCreator then pageCreator:Destroy() pageCreator = nil end
			__rvT1_3.__buildCreator()
			if tabBtns[4] then tabBtns[4].Text = "PREMIUM" end
			setCreatorTab(true)
			if currentTab == 4 then setTab(4) end
			if not first and U.toast then U.toast("RenVersal", "Premium access updated - unlocked live, no rejoin needed.", "info") end
		end
		task.spawn(function()
			task.wait(2)
			while alive() do
				pcall(poll)
				task.wait(5)
			end
		end)
		-- one-time notice: new default theme
		task.delay(6, function()
			if alive() and not state.themeNote and not state.themeSet and state.theme == #THEMES then
				state.themeNote = true
				saveSoon()
				if U.toast then U.toast("RenVersal", "New default look: red & white. Change it anytime in Settings > Appearance.", "info") end
			end
		end)
	end)()

	-- ===== UP ARROW BUTTON: appears in all tabs when the list has been scrolled far, click = back to top =====
	;(function()
		local up = mk("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -58), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = BG, BackgroundTransparency = 0.12, Text = "", AutoButtonColor = false, ZIndex = 500, Visible = false }, panel)
		corner(up, 19)
		acc(mk("UIStroke", { Thickness = 1.8, Color = WHITE }, up), "Color")
		for _, sgn in ipairs({ -1, 1 }) do
			local bar = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, sgn * 6, 0.5, 1), Size = UDim2.fromOffset(15, 3), BackgroundColor3 = WHITE, BorderSizePixel = 0, Rotation = sgn * -45, ZIndex = 501 }, up)
			corner(bar, 2)
		end
		local frames = {}
		local function track(d)
			if d:IsA("ScrollingFrame") then frames[d] = true end
		end
		for _, d in ipairs(panel:GetDescendants()) do track(d) end
		panel.DescendantAdded:Connect(track)
		local function shown(o)
			while o and o ~= panel do
				if o:IsA("GuiObject") and not o.Visible then return false end
				o = o.Parent
			end
			return o == panel
		end
		local target
		task.spawn(function()
			while alive() do
				task.wait(0.3)
				if holder.Visible then
					local best, area = nil, 0
					for f in pairs(frames) do
						if not f.Parent then frames[f] = nil
						elseif f.CanvasPosition.Y > 220 and shown(f) then
							local a = f.AbsoluteSize.X * f.AbsoluteSize.Y
							if a > area then best, area = f, a end
						end
					end
					target = best
					up.Visible = best ~= nil
				else
					up.Visible = false
				end
			end
		end)
		up.MouseButton1Click:Connect(function()
			click()
			local f = target
			if f and f.Parent then
				tween(f, 0.28, { CanvasPosition = Vector2.new(f.CanvasPosition.X, 0) }, Enum.EasingStyle.Quad)
			end
		end)
	end)()

	-- ===== PENCARIAN FITUR (lintas tab: Effects / Settings / Tools / Creator) =====
	do
		local SB = mk("TextButton", { Size = UDim2.fromOffset(34, 34), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = 0 }, cluster)
		corner(SB, 17)
		mk("UIStroke", { Color = WHITE, Transparency = 0.8, Thickness = 1.5 }, SB)
		local lens = mk("Frame", { Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1 }, SB)
		corner(lens, 7)
		local lensSt = mk("UIStroke", { Color = TXT, Thickness = 2 }, lens)
		local handle = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(24, 24), Size = UDim2.fromOffset(8, 2.6), BackgroundColor3 = TXT, BorderSizePixel = 0, Rotation = 45 }, SB)
		corner(handle, 2)
		restyle[#restyle + 1] = function() lensSt.Color = TXT handle.BackgroundColor3 = TXT end

		-- ===================== EXECUTOR: plain VS Code look (no glow / shine / accent colours) =====================
		do
			local V = { bg = C3(30, 30, 30), panel = C3(37, 37, 38), btn = C3(58, 58, 61), run = C3(14, 99, 156), red = C3(160, 42, 48), txt = C3(212, 212, 212), dim = C3(140, 140, 140) }
			local function vs()
				local pg = U.toolPages and U.toolPages["Executor"]
				if not pg then return end
				for _, d in ipairs(pg:GetDescendants()) do
					if d:IsA("UIGradient") then d.Enabled = false
					elseif d:IsA("UIStroke") then d.Enabled = false
					elseif d:IsA("UICorner") then d.CornerRadius = UDim.new(0, 4)
					elseif d:IsA("TextBox") then
						d.BackgroundColor3 = V.bg
						d.TextColor3 = V.txt
						d.PlaceholderColor3 = V.dim
						d.Font = Enum.Font.Code
					elseif d:IsA("ScrollingFrame") then
						if d.BackgroundTransparency < 1 then d.BackgroundColor3 = V.bg end
						d.ScrollBarImageColor3 = C3(90, 90, 90)
					elseif d:IsA("TextButton") and d.Parent ~= nil and not d:FindFirstAncestorWhichIsA("ScrollingFrame") then
						d.Font = Enum.Font.SourceSansSemibold
						d.TextSize = math.max(d.TextSize, 13)
						d.TextColor3 = C3(235, 235, 235)
						if d.Text == "RUN" then d.BackgroundColor3 = V.run
						elseif d.Text == "CLOSE TAB" then d.BackgroundColor3 = V.red
						else d.BackgroundColor3 = V.btn end
					elseif d:IsA("TextLabel") and not d:FindFirstAncestorWhichIsA("ScrollingFrame") then
						d.Font = Enum.Font.SourceSans
						d.TextColor3 = V.dim
					end
				end
			end
			restyle[#restyle + 1] = vs
			for _, t in ipairs({ 1.5, 5, 12 }) do task.delay(t, function() if alive() then pcall(vs) end end) end
			local pgE = U.toolPages and U.toolPages["Executor"]
			if pgE then pgE:GetPropertyChangedSignal("Visible"):Connect(function() if pgE.Visible then task.delay(0.1, vs) end end) end
		end

		-- ===================== TIDY SECTION HEADERS (no collapsing; just a clean, consistent look) =====================
		do
			local REG = {}
			local function isHead(o)
				if not o:IsA("TextLabel") or o.Text == "" or #o.Text > 60 then return false end
				if o.Size.Y.Scale ~= 0 or o.Size.Y.Offset < 14 or o.Size.Y.Offset > 26 or o.TextSize > 12 then return false end
				if o.Font ~= FONTK and o.Font ~= FONTB then return false end
				local letters = o.Text:gsub("[^%a]", "")
				if #letters < 3 or letters ~= letters:upper() then return false end
				return true
			end
			local function decorate(sc)
				for _, o in ipairs(sc:GetChildren()) do
					if o:IsA("TextLabel") and not o:GetAttribute("rvdeco") and isHead(o) then
						o:SetAttribute("rvdeco", true)
						o.TextYAlignment = Enum.TextYAlignment.Bottom
						local line = mk("Frame", { Name = ".rvline", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = DIM, BackgroundTransparency = 0.78, BorderSizePixel = 0 }, o)
						line.ZIndex = o.ZIndex
					end
				end
			end
			local function sweepAll()
				for n, p in pairs(subs) do
					if n == "General" or n == "Appearance" or n == "Utilities" or n == "World" then REG[p] = true end
				end
				for _, pg in pairs(U.toolPages or {}) do
					if pg:IsA("ScrollingFrame") then REG[pg] = true end
					for _, c in ipairs(pg:GetChildren()) do
						if c:IsA("ScrollingFrame") then REG[c] = true end
					end
				end
				for sc in pairs(REG) do pcall(decorate, sc) end
			end
			for _, d in ipairs({ 2.5, 6, 14 }) do task.delay(d, function() if alive() then pcall(sweepAll) end end) end
			for _, pg in pairs(U.toolPages or {}) do
				pg:GetPropertyChangedSignal("Visible"):Connect(function() if pg.Visible then task.delay(0.3, function() pcall(sweepAll) end) end end)
			end
		end

		local sp = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.fromOffset(380, 52), BackgroundColor3 = SURF, Visible = false, ZIndex = 40 }, panel)
		corner(sp, 16)
		mk("UIStroke", { Color = WHITE, Transparency = 0.75, Thickness = 1.5 }, sp)
		local sbox = mk("TextBox", { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -56, 0, 36), BackgroundTransparency = 1, Text = "", PlaceholderText = "Search feature… (esp, fly, color, cookie)", PlaceholderColor3 = DIM, TextColor3 = TXT, Font = FONTB, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ZIndex = 41 }, sp)
		local sx = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = SURF2, Text = "X", Font = FONTK, TextSize = 12, TextColor3 = DIM, AutoButtonColor = false, ZIndex = 41 }, sp)
		corner(sx, 14)
		local resF = mk("ScrollingFrame", { Position = UDim2.fromOffset(8, 54), Size = UDim2.new(1, -16, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 41 }, sp)
		mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, resF)

		local function plain(s) return (tostring(s):gsub("<[^>]+>", ""):gsub("^%s+", ""):gsub("%s+$", "")) end
		local TABN = { "Effects", "Settings", "Tools", "Creator" }
		local function ctxOf(d)
			if d:IsDescendantOf(pageSet) then
				for n, b in pairs(navBtns) do
					if d == b then return { tab = 2, sub = n, trail = "Settings", noScroll = true } end
				end
				for n, p in pairs(subs) do
					if d:IsDescendantOf(p) then return { tab = 2, sub = n, trail = "Settings \u{203A} " .. (__rvT1_3.NAV_LABEL[n] or n) } end
				end
			elseif pageTools and d:IsDescendantOf(pageTools) then
				for n, b in pairs(U.toolPills or {}) do
					if d == b then return { tab = 3, tool = n, trail = "Tools", noScroll = true } end
				end
				for n, pg in pairs(U.toolPages or {}) do
					if d:IsDescendantOf(pg) then return { tab = 3, tool = n, trail = "Tools \u{203A} " .. n } end
				end
			elseif d:IsDescendantOf(pageFx) then
				if U.auraPage and d:IsDescendantOf(U.auraPage) then return { tab = 1, fx = "Aura", trail = "Effects \u{203A} Aura" } end
				return { tab = 1, fx = "Kill Effect", trail = "Effects \u{203A} Kill Effect" }
			elseif pageCreator and d:IsDescendantOf(pageCreator) then
				for n, b in pairs(U.creatorBtns or {}) do
					if d == b then return { tab = 4, csub = n, trail = "Creator", noScroll = true } end
				end
			end
		end
		local function search(q)
			q = q:lower():gsub("^%s+", ""):gsub("%s+$", "")
			local out, seen = {}, {}
			if #q < 1 then return out end
			for _, root in ipairs({ pageFx, pageSet, pageTools, pageCreator }) do
				if root then
					for _, d in ipairs(root:GetDescendants()) do
						if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and #d.Text < 90 then
							local txt = plain(d.Text)
							local low = txt:lower()
							local pos = low:find(q, 1, true)
							if pos and #txt >= 2 then
								local c = ctxOf(d)
								if c then
									local key = low .. "|" .. c.trail
									if not seen[key] then
										seen[key] = true
										out[#out + 1] = { text = txt, obj = d, c = c, score = (pos == 1 and 0 or 1) * 100 + #txt }
									end
								end
							end
						end
					end
				end
			end
			for i, b in ipairs(tabBtns) do -- main tab names (EFFECTS / SETTINGS / TOOLS / CREATOR)
				if b.Text:lower():find(q, 1, true) then out[#out + 1] = { text = b.Text, obj = b, c = { tab = i, trail = "Tab", noScroll = true }, score = -50 } end
			end
			table.sort(out, function(a, b) return a.score < b.score end)
			return out
		end
		local function flash(row)
			pcall(function()
				local st = Instance.new("UIStroke")
				st.Color, st.Thickness, st.Transparency = C3(255, 214, 90), 2.5, 0
				st.Parent = row
				tween(st, 1.8, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				Debris:AddItem(st, 2)
			end)
		end
		local function gotoHit(hit)
			local c = hit.c
			setTab(c.tab)
			if c.sub then __rvT1_3.setSub(c.sub) end
			if c.tool and U.gotoTool then U.gotoTool(c.tool) end
			if c.fx and U.setFxSub then U.setFxSub(c.fx) end
			if c.csub and U.creatorGoto then U.creatorGoto(c.csub) end
			sp.Visible = false
			if c.noScroll then return end
			task.spawn(function()
				task.wait(0.15)
				local d = hit.obj
				if not d.Parent then return end
				if U.secExpand then pcall(U.secExpand, d) task.wait(0.12) end
				local sf = d:FindFirstAncestorWhichIsA("ScrollingFrame")
				local row = d
				while row.Parent and row.Parent ~= sf and row.Parent ~= panel do row = row.Parent end
				if sf then
					local off = row.AbsolutePosition.Y - sf.AbsolutePosition.Y + sf.CanvasPosition.Y - 10
					sf.CanvasPosition = Vector2.new(0, math.max(0, off))
				end
				if row and row ~= d.Parent or row == d then flash(row) else flash(d) end
			end)
		end
		local rowsB = {}
		local function render()
			for _, b in ipairs(rowsB) do b:Destroy() end
			table.clear(rowsB)
			local res = search(sbox.Text)
			local n = math.min(#res, 30)
			for i = 1, n do
				local h = res[i]
				local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = SURF2, Text = "", AutoButtonColor = false, LayoutOrder = i, ZIndex = 42 }, resF)
				corner(b, 10)
				mk("TextLabel", { Position = UDim2.fromOffset(12, 3), Size = UDim2.new(1, -24, 0, 18), BackgroundTransparency = 1, Text = h.text, Font = FONTB, TextSize = 13, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 43 }, b)
				mk("TextLabel", { Position = UDim2.fromOffset(12, 21), Size = UDim2.new(1, -24, 0, 14), BackgroundTransparency = 1, Text = h.c.trail, Font = FONT, TextSize = 10, TextColor3 = DIM, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 43 }, b)
				b.MouseButton1Click:Connect(function() click() gotoHit(h) end)
				rowsB[#rowsB + 1] = b
			end
			if #sbox.Text > 0 and n == 0 then
				local b = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "No results", Font = FONT, TextSize = 12, TextColor3 = DIM, ZIndex = 43 }, resF)
				rowsB[#rowsB + 1] = b
			end
			local h = math.min(math.max(0, n * 42 - 4), 300)
			if #sbox.Text > 0 and n == 0 then h = 30 end
			resF.Size = UDim2.new(1, -16, 0, h)
			sp.Size = UDim2.fromOffset(380, 52 + (h > 0 and h + 10 or 0))
		end
		local tok = 0
		sbox:GetPropertyChangedSignal("Text"):Connect(function()
			tok += 1
			local my = tok
			task.delay(0.18, function() if my == tok and sp.Visible then render() end end)
		end)
		sbox.FocusLost:Connect(function(enter)
			if enter then
				local res = search(sbox.Text)
				if res[1] then gotoHit(res[1]) end
			end
		end)
		function U.openSearch(v)
			if v == nil then v = not sp.Visible end
			sp.Visible = v
			if v then
				sbox.Text = ""
				render()
				task.defer(function() pcall(function() sbox:CaptureFocus() end) end)
			end
		end
		SB.MouseButton1Click:Connect(function() click() U.openSearch() end)
		sx.MouseButton1Click:Connect(function() click() sp.Visible = false end)
	end

	-- ===== usage statistics (always on) =====
	if CONFIG.LOG_EXECUTIONS then
		task.delay(0.5, function()
			if alive() and not U.SA.logged then __rvT2_1.logExecution(false) end
		end)
	end

	-- ===== pembaruan =====
	function refresh()
		local sel = byName[state.selected]
		for i = #accents, 1, -1 do
			local a = accents[i]
			if a.o.Parent then a.o[a.k] = U.accCol() else table.remove(accents, i) end
		end
		title.Text = 'Ren<font color="#E53935">Versal</font>'
		for _, f in ipairs(restyle) do f() end
		applyLook()
		syncAll()
	end

	local baseFit = 1
	function __rvT6_3.applyPos()
		local c = cam()
		if c then
			local vp = c.ViewportSize
			state.uiX = math.clamp(state.uiX, -vp.X / 2 + 60, vp.X / 2 - 60)
			state.uiY = math.clamp(state.uiY, -vp.Y / 2 + 40, vp.Y / 2 - 40)
		end
		holder.Position = UDim2.new(0.5, state.uiX, 0.5, state.uiY)
	end
	local function clampSize()
		local maxW, maxH = 1100, 720
		local c = cam()
		if c then
			local vp = c.ViewportSize
			maxW = math.min(maxW, math.floor(vp.X * 0.93 / baseFit))
			maxH = math.min(maxH, math.floor(vp.Y * 0.88 / baseFit))
		end
		state.uiW = math.clamp(state.uiW, math.min(520, maxW), maxW)
		state.uiH = math.clamp(state.uiH, math.min(340, maxH), maxH)
		holder.Size = UDim2.fromOffset(state.uiW, state.uiH)
	end
	local function fitScale()
		-- phone keyboards shrink ViewportSize while typing: don't shrink with it (and don't change the saved size)
		if UserInputService:GetFocusedTextBox() then return end
		local c = cam()
		if not c then return end
		local vp = c.ViewportSize
		baseFit = math.clamp(math.min(vp.X * 0.95 / __rvT1_3.PW, vp.Y * 0.92 / __rvT1_3.PH), 0.4, 1.15)
		__rvT1_3.fit.Scale = baseFit
		clampSize()
		__rvT6_3.applyPos()
	end
	fitScale()
	if cam() then bind(cam():GetPropertyChangedSignal("ViewportSize"), fitScale) end
	bind(UserInputService.TextBoxFocusReleased, function() task.delay(0.4, fitScale) end)
	local blur = tagged("BlurEffect")
	blur.Name = ".bcb20ce"
	blur.Size = 0
	blur.Parent = Lighting
	local function setOpen(open)
		if __rvT1_3.velaOpen then return __rvT1_3.velaOpen(open) end
		if open then
			fitScale()
			pop.Scale = 0.85
			holder.Visible = true
			U.cursorFree("main", true)
			tween(pop, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
			tween(blur, 0.25, { Size = state.blur and 14 or 0 })
			syncAll()
		else
			holder.Visible = false
			U.cursorFree("main", false)
			dcPop.Visible = false
			__rvT1_3.closePicker()
			tween(blur, 0.2, { Size = 0 })
		end
	end
	__rvT1_3.closeBtn.MouseButton1Click:Connect(function()
		click()
		setOpen(false)
	end)

	-- drag panel (header) + resize (bottom right corner)
	local rsz, rInp
local panDrag, panStart, panX, panY, panInp, panMoved = false, nil, 0, 0, nil, false
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if panDrag or rsz then return end
			panDrag, panStart, panX, panY, panInp, panMoved = true, Vector2.new(input.Position.X, input.Position.Y), state.uiX, state.uiY, input, false
		end
	end)
	-- v4.30 resize grips OUTSIDE the panel (same as Chiaro): bottom-right corner arc, right-edge bar, bottom-edge bar. Always neutral grey (not themed)
	local rStart, rW, rH = nil, 660, 420
	local GRIPC, GRIPA = Color3.fromRGB(142, 147, 158), Color3.fromRGB(214, 217, 224)
	__rvT1_3.gripSet = {}
	__rvT1_3.rMode = "CR"
	__rvT1_3.gripHot = false
	local function gripHi(on)
		if on == __rvT1_3.gripHot then return end
		__rvT1_3.gripHot = on
		local f = __rvT1_3.gripSet[__rvT1_3.rMode]
		if f then f(on) end
		if __rvT1_3.gripBadge then
			tween(__rvT1_3.gripBadge.Parent, 0.15, { BackgroundTransparency = on and 0.1 or 1 })
			tween(__rvT1_3.gripBadge, 0.15, { TextTransparency = on and 0 or 1 })
		end
	end
	do
		local GAP, R = 3, 14
		local IDLE, ACTIVE = 3.5, 4.5
		local function arcSeq(active)
			local peak = active and 0.04 or 0.22
			local mid = active and 0.35 or 0.58
			return NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.73, 1), NumberSequenceKeypoint.new(0.78, mid),
				NumberSequenceKeypoint.new(0.87, peak), NumberSequenceKeypoint.new(0.95, mid), NumberSequenceKeypoint.new(1, 1),
			})
		end
		local function wire(mode, hit)
			hit.MouseEnter:Connect(function() if not rsz then local f = __rvT1_3.gripSet[mode] if f then f(true) end end end)
			hit.MouseLeave:Connect(function() if not rsz then local f = __rvT1_3.gripSet[mode] if f then f(false) end end end)
			hit.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if rsz or panDrag then return end
					rsz, rInp, rStart, rW, rH = true, input, Vector2.new(input.Position.X, input.Position.Y), state.uiW, state.uiH
					panX, panY = state.uiX, state.uiY
					__rvT1_3.rMode = mode
					__rvT1_3.gripHot = false
					gripHi(true)
				end
			end)
		end
		-- corner (both directions)
		local hit = mk("TextButton", { Name = "RVGripCR", Size = UDim2.fromOffset(40, 40), AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 31 }, holder)
		local dia = (R + GAP) * 2
		local arc = mk("Frame", { Size = UDim2.fromOffset(dia, dia), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, GAP + 10, 1, GAP + 10), BackgroundTransparency = 1, ZIndex = 30 }, holder)
		corner(arc, dia)
		local st = mk("UIStroke", { Color = WHITE, Thickness = IDLE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, arc)
		local ag = mk("UIGradient", { Color = ColorSequence.new(GRIPC), Rotation = 45, Transparency = arcSeq(false) }, st)
		__rvT1_3.gripSet.CR = function(active)
			local gap = active and (GAP + 2.5) or GAP
			local d = (R + gap) * 2
			tween(arc, 0.12, { Position = UDim2.new(1, gap + 10, 1, gap + 10), Size = UDim2.fromOffset(d, d) })
			tween(st, 0.12, { Thickness = active and ACTIVE or IDLE })
			ag.Transparency = arcSeq(active)
			ag.Color = ColorSequence.new(active and GRIPA or GRIPC)
		end
		wire("CR", hit)
		-- right edge (width only)
		local hr = mk("TextButton", { Name = "RVGripR", Size = UDim2.new(0, 26, 0.36, 0), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, 2, 0.5, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 31 }, holder)
		local br = mk("Frame", { Size = UDim2.fromOffset(IDLE, 48), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 14, 0.5, 0), BackgroundColor3 = GRIPC, BackgroundTransparency = 0.24, BorderSizePixel = 0, ZIndex = 30 }, holder)
		corner(br, 6)
		__rvT1_3.gripSet.R = function(active)
			tween(br, 0.12, { BackgroundTransparency = active and 0.04 or 0.24, Size = active and UDim2.fromOffset(ACTIVE, 58) or UDim2.fromOffset(IDLE, 48), BackgroundColor3 = active and GRIPA or GRIPC })
		end
		wire("R", hr)
		-- bottom edge (height only)
		local hb = mk("TextButton", { Name = "RVGripB", Size = UDim2.new(0.36, 0, 0, 26), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 2), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 31 }, holder)
		local bb = mk("Frame", { Size = UDim2.fromOffset(52, IDLE), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, 14), BackgroundColor3 = GRIPC, BackgroundTransparency = 0.24, BorderSizePixel = 0, ZIndex = 30 }, holder)
		corner(bb, 6)
		__rvT1_3.gripSet.B = function(active)
			tween(bb, 0.12, { BackgroundTransparency = active and 0.04 or 0.24, Size = active and UDim2.fromOffset(62, ACTIVE) or UDim2.fromOffset(52, IDLE), BackgroundColor3 = active and GRIPA or GRIPC })
		end
		wire("B", hb)
		-- size badge while dragging
		local badge = mk("Frame", { Size = UDim2.fromOffset(92, 22), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 34), BackgroundColor3 = Color3.fromRGB(30, 32, 38), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 35 }, holder)
		corner(badge, 11)
		__rvT1_3.gripBadge = mk("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Font = FONTK, TextSize = 11, TextColor3 = Color3.fromRGB(226, 229, 236), TextTransparency = 1, ZIndex = 36 }, badge)
	end
	rsz = false
	bind(UserInputService.InputChanged, function(input)
		if not (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then return end
		if input.UserInputType == Enum.UserInputType.Touch and input ~= (panDrag and panInp or rInp) then return end
		if panDrag then
			local d = Vector2.new(input.Position.X, input.Position.Y) - panStart
			if not panMoved then if d.Magnitude < 6 then return end panMoved = true end
			state.uiX, state.uiY = panX + d.X, panY + d.Y
			__rvT6_3.applyPos()
		elseif rsz then
			local d = Vector2.new(input.Position.X, input.Position.Y) - rStart
			gripHi(true)
			local rm = __rvT1_3.rMode
			state.uiW = (rm == "B") and rW or rW + d.X / baseFit
			state.uiH = (rm == "R") and rH or rH + d.Y / baseFit
			clampSize()
			if __rvT1_3.gripBadge then __rvT1_3.gripBadge.Text = math.floor(state.uiW) .. " x " .. math.floor(state.uiH) end
			state.uiX = panX + (state.uiW - rW) * baseFit / 2
			state.uiY = panY + (state.uiH - rH) * baseFit / 2
			__rvT6_3.applyPos()
		end
	end)
	bind(UserInputService.InputEnded, function(input)
		if (panDrag or rsz) and (input.UserInputType == Enum.UserInputType.MouseButton1 or (input.UserInputType == Enum.UserInputType.Touch and input == (panDrag and panInp or rInp))) then
			if rsz then gripHi(false) end
			panDrag, rsz = false, false
			saveSoon()
		end
	end)

	-- double-tap header = maximize / restore (like a desktop window)
	do
		local lastTap, maxed, sv = 0, false, nil
		header.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local now = os.clock()
			if now - lastTap > 0.35 then lastTap = now return end
			lastTap = 0
			panDrag = false
			if not maxed then
				sv = { state.uiW, state.uiH, state.uiX, state.uiY }
				state.uiW, state.uiH = 9999, 9999
				clampSize()
				state.uiX, state.uiY = 0, 0
				maxed = true
			else
				if sv then state.uiW, state.uiH, state.uiX, state.uiY = sv[1], sv[2], sv[3], sv[4] end
				clampSize()
				maxed = false
			end
			__rvT6_3.applyPos()
			saveSoon()
		end)
	end

	-- ===== Shiftlock (custom): over-the-shoulder camera, character faces the camera direction =====
	do
		local Cam = function() return workspace.CurrentCamera end
		local BTN_ART = "https://renpocket.vercel.app/e7pdmN.png"
		local CROSS_ART = "https://renpocket.vercel.app/ZnCJrV.png"
		local BLUE = C3(0, 162, 255)
		local slGui = tagged("ScreenGui")
		slGui.Name = "slcb20ce"
		slGui.ResetOnSpawn = false
		slGui.IgnoreGuiInset = true
		slGui.DisplayOrder = 2147482000
		slGui.Parent = getGuiParent()
		local slBtn = mk("ImageButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.6, 0), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = BG, BackgroundTransparency = 1, AutoButtonColor = false, Image = "" }, slGui)
		corner(slBtn, 23)
		local art = mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit, ZIndex = 3 }, slBtn)
		local press = mk("UIScale", {}, slBtn)
		local fallback = mk("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "SL", Font = FONTK, TextSize = 14, TextColor3 = WHITE, ZIndex = 4 }, slBtn)
		local cross = mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit, Visible = false }, slGui)
		local active, locked, curOff = false, false, 0

		-- a web link is saved to a file once; asset ids are used directly
		local wanted = {}
		local function picture(into, src, done)
			src = tostring(src)
			if wanted[into] == src then return end
			wanted[into] = src
			if src:match("^%d+$") then into.Image = "rbxassetid://" .. src if done then done() end return end
			if src:sub(1, 4) ~= "http" then into.Image = src if done then done() end return end
			task.spawn(function()
				local ok = pcall(function()
					local key = (src:gsub("%W", "")):sub(-40)
					local path = "RenVersal/img_" .. key .. ".png"
					if not isfile(path) then
						if not isfolder("RenVersal") then makefolder("RenVersal") end
						local body = game:HttpGet(src)
						assert(#body > 100, "empty picture")
						writefile(path, body)
					end
					local id = (getcustomasset or getsynasset)(path)
					if wanted[into] ~= src then return end
					into.Image = id
					if done then done() end
				end)
				if not ok and wanted[into] == src then wanted[into] = nil end
			end)
		end

		local function paint()
			local custom = tostring(state.slBtnImg or "") ~= ""
			art.ImageColor3 = (active and not custom) and BLUE or WHITE
			fallback.TextColor3 = active and BLUE or WHITE
		end
		local function hmn()
			local c = player.Character
			return c and c:FindFirstChildOfClass("Humanoid")
		end
		local function release()
			cross.Visible = false
			if not locked then return end
			locked, curOff = false, 0
			local h = hmn()
			if h then pcall(function() h.AutoRotate = true h.CameraOffset = Vector3.zero end) end
			pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
		end
		function U.slToggle(force)
			if force == nil then active = not active else active = force == true end
			if not active then release() end
			paint()
			return active
		end
		-- default spot: just up and left of the touch jump button; a fixed fraction when there is none
		local function place()
			local px, py = tonumber(state.slBtnX) or -1, tonumber(state.slBtnY) or -1
			slBtn.AnchorPoint = Vector2.new(0.5, 0.5)
			if px >= 0 and py >= 0 then
				slBtn.Position = UDim2.fromScale(math.clamp(px, 0.03, 0.97), math.clamp(py, 0.05, 0.95))
				return
			end
			local pgui = player:FindFirstChildOfClass("PlayerGui")
			local touch = pgui and pgui:FindFirstChild("TouchGui")
			local jump = touch and touch:FindFirstChild("JumpButton", true)
			if jump and jump.AbsoluteSize.X > 0 then
				local c = jump.AbsolutePosition + jump.AbsoluteSize / 2 - slGui.AbsolutePosition
				slBtn.Position = UDim2.fromOffset(c.X - jump.AbsoluteSize.X * 1.9, c.Y - jump.AbsoluteSize.Y * 0.18)
			else
				slBtn.Position = UDim2.fromScale(0.72, 0.81)
			end
		end
		function U.slApply()
			slBtn.Visible = state.slOn == true
			place()
			local own = tostring(state.slBtnImg or "")
			picture(art, own ~= "" and own or BTN_ART, function() fallback.Visible = false end)
			local crossArt = tostring(state.slCrossImg or "")
			picture(cross, crossArt ~= "" and crossArt or CROSS_ART)
			local sz = math.clamp(tonumber(state.slCrossPx) or 16, 4, 48)
			cross.Size = UDim2.fromOffset(sz, sz)
			paint()
			saveSoon()
		end
		bind(RunService.RenderStepped, function(dt)
			if not active then return end
			local h = hmn()
			local cam = Cam()
			local r = h and h.RootPart
			-- UI open, dead or seated: let go so the cursor and the seat work
			if not (r and cam and h.Health > 0) or holder.Visible or h.Sit then
				release()
				return
			end
			locked = true
			cross.Visible = true
			curOff = curOff + (1.75 - curOff) * math.min(1, dt * 14)
			pcall(function()
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
				h.AutoRotate = false
				h.CameraOffset = Vector3.new(curOff, 0, 0)
				local look = cam.CFrame.LookVector
				local flat = Vector3.new(look.X, 0, look.Z)
				if flat.Magnitude > 0.01 then
					r.CFrame = CFrame.new(r.Position, r.Position + flat)
				end
			end)
		end)
		-- tap toggles; holding still for 1 second picks the button up so it can be moved
		local hold = { tok = 0 }
		local function isPress(input)
			local t = input.UserInputType
			return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
		end
		local function drop()
			hold.tok = hold.tok + 1
			hold.input = nil
			press.Scale = 1
			if hold.drag then
				hold.drag = false
				saveSoon()
			end
		end
		local function pointer(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				return Vector2.new(input.Position.X, input.Position.Y)
			end
			local m = UserInputService:GetMouseLocation()
			return Vector2.new(m.X, m.Y)
		end
		slBtn.Active = true
		slBtn.InputBegan:Connect(function(input)
			if not isPress(input) then return end
			-- a touch can also send a fake mouse press: keep following the finger
			if hold.input and hold.input.UserInputType == Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.Touch then return end
			drop()
			hold.input, hold.from, hold.moved = input, pointer(input), false
			local my = hold.tok
			task.delay(1, function()
				if hold.tok ~= my or not hold.input then return end
				local size = slGui.AbsoluteSize
				if size.X <= 0 or size.Y <= 0 then return end
				local c = slBtn.AbsolutePosition + slBtn.AbsoluteSize / 2 - slGui.AbsolutePosition
				hold.start = Vector2.new(c.X / size.X, c.Y / size.Y)
				-- measure the drag from where the finger is now, so a little wobble does not jump
				hold.from = pointer(hold.input)
				hold.drag, hold.moved = true, true
				press.Scale = 1.18
				click()
			end)
		end)
		local nextPlace = 0
		bind(RunService.Heartbeat, function()
			local input = hold.input
			if not input then
				if (tonumber(state.slBtnX) or -1) < 0 and slBtn.Visible and os.clock() > nextPlace then
					nextPlace = os.clock() + 1
					place()
				end
				return
			end
			if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
				drop()
				return
			end
			local d = pointer(input) - hold.from
			if not hold.drag then
				-- swiped away before the second was up: not a hold
				if d.Magnitude > 24 then hold.tok = hold.tok + 1 hold.moved = true end
				return
			end
			local size = slGui.AbsoluteSize
			state.slBtnX = math.clamp(hold.start.X + d.X / size.X, 0.03, 0.97)
			state.slBtnY = math.clamp(hold.start.Y + d.Y / size.Y, 0.05, 0.95)
			place()
		end)
		bind(UserInputService.InputEnded, function(input)
			local h = hold.input
			if h and (input == h or (input.UserInputType == Enum.UserInputType.MouseButton1 and h.UserInputType == Enum.UserInputType.MouseButton1)) then drop() end
		end)
		slBtn.MouseButton1Click:Connect(function()
			if hold.moved then hold.moved = false return end
			click()
			U.slToggle()
		end)
		bind(UserInputService.InputBegan, function(input, gp)
			if gp or UserInputService:GetFocusedTextBox() then return end
			if input.KeyCode == Enum.KeyCode.LeftShift and state.slOn then U.slToggle() end
		end)
		bind(player.CharacterAdded, function() release() end)
		U.slApply()
		-- offered on every join, if the game has no shiftlock of its own
		task.delay(7, function()
			if killed or state.slOn == true then return end
			local has = true
			pcall(function()
				has = player.DevEnableMouseLock == true and game:GetService("StarterPlayer").EnableMouseLockOption == true
			end)
			if has then return end
			U.toast("RenVersal", "Wanna have shiftlock?", "info", {
				{ label = "Yes", fn = function() state.slOn = true U.slApply() syncAll() end },
				{ label = "No", fn = function() end },
			})
		end)
	end

	-- round open/close button: always keeps a minimum distance from the screen edge (can't hide at the screen edge, including phones)
	function __rvT1_3.clampOpenBtn()
		local c = cam()
		if not c then return end
		local vp = c.ViewportSize
		local sz = openBtn.AbsoluteSize.X > 0 and openBtn.AbsoluteSize.X or 50
		local mx, myTop, myBot = 14, 44, 18
		local pos = openBtn.Position
		local x = pos.X.Scale * vp.X + pos.X.Offset
		local y = pos.Y.Scale * vp.Y + pos.Y.Offset
		x = math.clamp(x, mx, math.max(mx, vp.X - sz - mx))
		y = math.clamp(y, myTop, math.max(myTop, vp.Y - sz - myBot))
		openBtn.Position = UDim2.fromOffset(x, y)
	end
	task.defer(__rvT1_3.clampOpenBtn)
	if cam() then bind(cam():GetPropertyChangedSignal("ViewportSize"), function() task.defer(__rvT1_3.clampOpenBtn) end) end
	local dragging, moved, dragStart, startPos, dragInp = false, false, nil, nil, nil
	local function isPress(input)
		return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
	end
	openBtn.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging, moved, dragInp = true, false, input
			dragStart, startPos = Vector2.new(input.Position.X, input.Position.Y), openBtn.Position
		end
	end)
	bind(UserInputService.InputEnded, function(input)
		if dragging and isPress(input) and (input.UserInputType ~= Enum.UserInputType.Touch or input == dragInp) then
			dragging = false
			if not moved then
				click()
				setOpen(not holder.Visible)
			end
		end
	end)
	bind(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or (input.UserInputType == Enum.UserInputType.Touch and input == dragInp)) then
			local d = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			if d.Magnitude > 8 then moved = true end
			if moved then
				openBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				__rvT1_3.clampOpenBtn()
			end
		end
	end)
	function __rvT1_3.keyIs(input, name)
		return input.UserInputType == Enum.UserInputType.Keyboard and type(name) == "string" and input.KeyCode.Name == name
	end
	bind(UserInputService.InputBegan, function(input, processed)
		if processed then return end
		if U.kbBusy and U.kbBusy() then return end
		if input.KeyCode == Enum.KeyCode.RightBracket or input.KeyCode == Enum.KeyCode.LeftBracket then
			local dir = (input.KeyCode == Enum.KeyCode.RightBracket) and 1 or -1
			local idx = 1
			for i, e in ipairs(EFFECTS) do
				if e.name == state.selected then idx = i end
			end
			idx = (idx - 1 + dir) % #EFFECTS + 1
			state.selected = EFFECTS[idx].name
			refresh()
			announce("EFFECT", string.upper(state.selected), byName[state.selected].color)
			saveSoon()
		elseif input.KeyCode == Enum.KeyCode.M then
			state.music = not state.music
			applyMusic()
			syncAll()
			saveSoon()
		end
	end)

	overUI = function(p)
		if holder.Visible then return true end
		local inset = GuiService:GetGuiInset()
		local function inside(o)
			local ap, as = o.AbsolutePosition, o.AbsoluteSize
			local inX = p.X >= ap.X and p.X <= ap.X + as.X
			local inY1 = p.Y >= ap.Y and p.Y <= ap.Y + as.Y
			local inY2 = (p.Y + inset.Y) >= ap.Y and (p.Y + inset.Y) <= ap.Y + as.Y
			return inX and (inY1 or inY2)
		end
		if inside(openBtn) then return true end
		return hud.Visible and inside(hud)
	end

	-- ===== HOTKEY + UI KECIL + COMMAND BAR (pengganti Quick Panel) =====
	function __rvT1_3.__buildHotkeys()
		if type(state.hk) ~= "table" then state.hk = {} end
		local HK = state.hk
		local function say2(txt) U.note(txt) end
		local function findPlayer(q)
			q = tostring(q or ""):lower()
			if q == "" then return nil end
			local best
			for _, pl in ipairs(Players:GetPlayers()) do
				local n, d = pl.Name:lower(), pl.DisplayName:lower()
				if n == q or d == q then return pl end
				if not best and (n:sub(1, #q) == q or d:sub(1, #q) == q) then best = pl end
			end
			return best
		end
		local function findEffect(q)
			q = tostring(q or ""):lower()
			local best
			for _, e in ipairs(EFFECTS) do
				local n = e.name:lower()
				if n == q then return e end
				if not best and n:find(q, 1, true) then best = e end
			end
			return best
		end
		local function onoff(a) if a == nil then return nil end a = tostring(a):lower() if a == "on" or a == "1" or a == "true" then return true elseif a == "off" or a == "0" or a == "false" then return false end end
		-- actions: fire = run once, get/set = toggle (has ON/OFF status in the small UI)
		local ACTS = {
			{ id = "UI", label = "Open / close script", def = state.kbOpen or "K", fire = function() setOpen(not holder.Visible) end },
			{ id = "FX", label = "Test effect", def = state.kbTest or "T", fire = function() testEffect() end },
			{ id = "CMD", label = "Command bar", def = "Semicolon", fire = function() if U.openCmd then U.openCmd() end end },
			{ id = "SRCH", label = "Search features", fire = function() if U.openSearch then U.openSearch() end end },
			{ id = "FLY", label = "Fly", get = function() return state.fly end, set = function(v) U.setFly(v) end },
			{ id = "NC", label = "Noclip", get = function() return state.noclip end, set = function(v) U.setNoclip(v) end },
			{ id = "ESP", label = "Player ESP", get = function() return state.esp end, set = function(v) U.setEsp(v) end },
			{ id = "FB", label = "Fullbright", get = function() return state.fullbright end, set = function(v) U.setFullbright(v) end },
			{ id = "SH", label = "Shaders", get = function() return state.shader end, set = function(v) U.setShader(v) end },
			{ id = "MU", label = "Music", get = function() return state.music end, set = function(v) state.music = v applyMusic() end },
			{ id = "HP", label = "Server hop", fire = function() if U.hop then pcall(U.hop) else say2("Hop unavailable") end end },
			{ id = "RJ", label = "Rejoin server", fire = function()
				pcall(function()
					if game.JobId ~= "" then game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
					else game:GetService("TeleportService"):Teleport(game.PlaceId, player) end
				end)
			end },
		}
		local ACT_BY = {}
		for _, a in ipairs(ACTS) do ACT_BY[a.id] = a end
		local function hkOf(id)
			local h = HK[id] or {}
			HK[id] = h
			-- the command bar button shows by default; turning it off is saved as false
			if id == "CMD" and h.mini == nil then h.mini = true end
			return h
		end
		local KEYSYM = { Semicolon = ";", Comma = ",", Period = ".", Slash = "/", BackSlash = "\\", Quote = "'", Minus = "-", Equals = "=", LeftBracket = "[", RightBracket = "]", Backquote = "`", Space = "Space" }
		local function keyShow(k) if type(k) ~= "string" then return k end return KEYSYM[k] or k end
		U.keyShow = keyShow
		local function keyOf(a)
			local k = hkOf(a.id).key
			if k == nil then return a.def end
			if k == "-" or k == "" then return nil end
			return k
		end
		local function run(a)
			if not alive() then return end
			if a.fire then a.fire() return end
			local v = not a.get()
			a.set(v)
			syncAll()
			say2(a.label .. ": " .. (v and "ON" or "OFF"))
		end
		U.hkRun = function(id) if ACT_BY[id] then run(ACT_BY[id]) end end

		-- ---------- small UI (draggable pill) ----------
		local minis = {}
		U.miniApi = { minis = minis, act = ACT_BY, hk = hkOf, run = run, key = keyOf, save = function() saveSoon() end }
		local ACCG = C3(72, 214, 130)
		local function refreshMinis()
			for _, a in ipairs(ACTS) do
				local h = hkOf(a.id)
				local m = minis[a.id]
				if h.mini and not m then
					local n = 0
					for _ in pairs(minis) do n += 1 end
					local f = mk("TextButton", { Position = UDim2.fromOffset(h.x or 14, h.y or (150 + n * 38)), Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = BG, BackgroundTransparency = 0.08, Text = "", AutoButtonColor = false, ZIndex = 60 }, gui)
					corner(f, 15)
					local st = mk("UIStroke", { Color = WHITE, Transparency = 0.1, Thickness = 1.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
					__rvT1_1.spinStroke(st)
					mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, f)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 12) }, f)
					local dot = mk("Frame", { Size = UDim2.fromOffset(9, 9), BackgroundColor3 = DIM, BorderSizePixel = 0, LayoutOrder = 1 }, f)
					corner(dot, 5)
					lab(f, a.label, 11, FONTB, TXT, nil, UDim2.fromOffset(0, 30)).LayoutOrder = 2
					local lb = f:GetChildren()
					for _, c in ipairs(lb) do if c:IsA("TextLabel") then c.AutomaticSize = Enum.AutomaticSize.X c.Size = UDim2.fromOffset(0, 30) end end
					local kk = keyOf(a)
					if kk then
						local kl = lab(f, keyShow(kk), 9, FONTK, DIM, nil, UDim2.fromOffset(0, 30))
						kl.AutomaticSize = Enum.AutomaticSize.X
						kl.LayoutOrder = 3
					end
