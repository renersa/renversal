				task.spawn(function()
					while alive() do
						if on then
							local ms = num(box, 50, X.stealth and 600 or 1500, 300)
							limit(0.05)
							task.wait(ms / 1000)
							limit(100000)
							task.wait(X.stealth and 0.5 or 0.2)
						else
							task.wait(0.3)
						end
					end
					limit(100000)
				end)
				pcall(function() GuiService.ErrorMessageChanged:Connect(function() on = false paint(false) limit(100000) end) end)
				bind(player.OnTeleport, function() on = false paint(false) limit(100000) end)
			end

			-- ===== X-ray =====
			do
				local tg, box, paint = row("X-ray", "Makes the map see-through on your screen (0.1 - 0.9). Local only; characters stay solid.", "0.6", "opacity")
				local on = false
				local done = setmetatable({}, { __mode = "k" })
				local function isMap(d)
					if not d:IsA("BasePart") or d:IsA("Terrain") then return false end
					if d:FindFirstAncestorOfClass("Model") then
						local m = d:FindFirstAncestorOfClass("Model")
						while m.Parent and m.Parent:IsA("Model") do m = m.Parent end
						if Players:GetPlayerFromCharacter(m) then return false end
						if m:FindFirstChildOfClass("Humanoid") then return false end
					end
					return true
				end
				local function apply(a)
					local n = 0
					for _, d in ipairs(workspace:GetDescendants()) do
						if on and isMap(d) then
							d.LocalTransparencyModifier = a
							done[d] = true
						end
						n += 1
						if n % 700 == 0 then task.wait() end
					end
				end
				local function clear()
					for d in pairs(done) do if d.Parent then pcall(function() d.LocalTransparencyModifier = 0 end) end end
					done = setmetatable({}, { __mode = "k" })
				end
				tg.MouseButton1Click:Connect(function()
					click()
					on = not on
					paint(on)
					if on then task.spawn(apply, num(box, 0.1, 0.9, 0.6)) else clear() end
				end)
				bind(workspace.DescendantAdded, function(d)
					if on and d:IsA("BasePart") then task.defer(function() if on and isMap(d) then d.LocalTransparencyModifier = num(box, 0.1, 0.9, 0.6) done[d] = true end end) end
				end)
				box.FocusLost:Connect(function() if on then task.spawn(apply, num(box, 0.1, 0.9, 0.6)) end end)
				task.spawn(function() while alive() do task.wait(0.5) end on = false clear() end)
			end

			-- ===== Wall through: pass through walls only (footing / floor under the feet stays solid). Local: physics only on our side =====
			do
				local tg, box, paint = row("Wall through", "Walk through walls only. Floors / platforms under your feet stay solid. Number = max height (studs) of steps you can still stand on (default 1.5). Local only; terrain stays solid.", "1.5", "step")
				local on = false
				local changed = setmetatable({}, { __mode = "k" })
				local function restoreAll()
					for part, orig in pairs(changed) do
						if part.Parent then pcall(function() part.CanCollide = orig end) end
					end
					changed = setmetatable({}, { __mode = "k" })
				end
				tg.MouseButton1Click:Connect(function()
					click()
					on = not on
					paint(on)
					if not on then restoreAll() end
				end)
				local op = OverlapParams.new()
				task.spawn(function()
					while alive() do
						task.wait(0.08)
						if on then
							local c, h, r = myP()
							if c and h and r and h.Health > 0 then
								local step = num(box, 0.5, 4, 1.5)
								local hipY = h.HipHeight or 2
								local feetY = r.Position.Y - (r.Size.Y / 2 + hipY)
								op.FilterType = Enum.RaycastFilterType.Exclude
								op.FilterDescendantsInstances = { c }
								local near = {}
								for _, part in ipairs(workspace:GetPartBoundsInRadius(r.Position, 12, op)) do
									if part:IsA("BasePart") and not part:IsA("Terrain") then
										local rs = part.CFrame.RightVector
										local us = part.CFrame.UpVector
										local fs = part.CFrame.LookVector
										local sz = part.Size
										local half = (math.abs(rs.Y) * sz.X + math.abs(us.Y) * sz.Y + math.abs(fs.Y) * sz.Z) / 2
										local top = part.Position.Y + half
										if top > feetY + step then
											if part.CanCollide and changed[part] == nil then
												changed[part] = true
												pcall(function() part.CanCollide = false end)
											end
											near[part] = true
										end
									end
								end
								for part in pairs(changed) do
									if not near[part] then
										if part.Parent then pcall(function() part.CanCollide = true end) end
										changed[part] = nil
									end
								end
							end
						end
					end
					restoreAll()
				end)
			end

			-- ===== Auto clicker =====
			do
				local tg, box, paint = row("Auto clicker", "Clicks repeatedly where your cursor / finger is (needs a click target on screen). CPS 1 - 20. Stops when turned off.", "8", "cps")
				local on = false
				local function loop()
					local VIM = game:GetService("VirtualInputManager")
					while on and alive() do
						local cps = num(box, 1, 20, 8)
						local pos = UserInputService:GetMouseLocation()
						pcall(function()
							VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
							VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
						end)
						task.wait(1 / cps)
					end
				end
				tg.MouseButton1Click:Connect(function()
					click()
					on = not on
					paint(on)
					if on then task.spawn(loop) end
				end)
			end

			-- ===== Click delete (lokal) =====
			do
				local tg, _, paint = row("Click delete", "Tap / click a part to hide it on YOUR screen (local only). Turn OFF to restore everything.")
				local on, gone, conn = false, {}, nil
				local function restore()
					for part, o in pairs(gone) do
						if part.Parent then pcall(function() part.Transparency = o[1] part.CanCollide = o[2] end) end
					end
					gone = {}
				end
				tg.MouseButton1Click:Connect(function()
					click()
					on = not on
					paint(on)
					if conn then conn:Disconnect() conn = nil end
					if on then
						local mouse = player:GetMouse()
						conn = mouse.Button1Down:Connect(function()
							local t = mouse.Target
							if t and t:IsA("BasePart") and not gone[t] then
								for _, pl in ipairs(Players:GetPlayers()) do if pl.Character and t:IsDescendantOf(pl.Character) then return end end
								gone[t] = { t.Transparency, t.CanCollide }
								t.Transparency, t.CanCollide = 1, false
							end
						end)
					else
						restore()
					end
				end)
			end

			-- ===== Copy position =====
			do
				local tg = row("Copy position", "Copies your current position as Vector3.new(x, y, z) to the clipboard.")
				tg.Text = "COPY"
				tg.MouseButton1Click:Connect(function()
					click()
					local _, _, r = myP()
					if not r then say("Character not ready") return end
					local p = r.Position
					local ok = copyText(string.format("Vector3.new(%.2f, %.2f, %.2f)", p.X, p.Y, p.Z))
					say(ok and "Position copied" or "Clipboard not supported")
				end)
			end

			-- ===== Respawn here =====
			do
				local tg = row("Respawn here", "Resets your character and puts you back at the same spot.")
				tg.Text = "GO"
				tg.MouseButton1Click:Connect(function()
					click()
					local _, h, r = myP()
					if not (h and r) then return end
					local cf = r.CFrame
					local conn
					conn = player.CharacterAdded:Connect(function(nc)
						conn:Disconnect()
						local hrp = nc:WaitForChild("HumanoidRootPart", 10)
						if hrp then task.wait(0.15) hrp.CFrame = cf end
					end)
					h.Health = 0
				end)
			end

			-- ===== Dex explorer =====
			do
				local tg = row("Dex explorer", "Opens the Dex instance explorer (loads from GitHub; needs loadstring + HttpGet).")
				tg.Text = "OPEN"
				tg.MouseButton1Click:Connect(function() click() U.openDex() end)
			end

			-- everything turns off if the script is destroyed / game kick
			pcall(function() GuiService.ErrorMessageChanged:Connect(function() if U.freecamStop then U.freecamStop() end end) end)
		end)()

		-- ---------- IMAGES: search images (decal) like Audio; use as cursor / crosshair ----------
		do
			U.stage()
			local pg = tPages["Images"]
			if pg then
				local IM = { q = nil, page = 1, seen = {}, busy = false, n = 0 }
				local byCreator = false
				lab(pg, "Images", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 20))
				local box = mk("TextBox", { Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, -70, 0, 28), BackgroundColor3 = SURF, Text = "", PlaceholderText = "search images, or paste an ID...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT }, pg)
				corner(box, 8)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
				local goB = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 24), Size = UDim2.fromOffset(64, 28), Text = "Search", Font = FONTB, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, pg))
				corner(goB, 8)
				local status = lab(pg, "", 10, FONT, DIM, UDim2.fromOffset(0, 80), UDim2.new(1, 0, 0, 16))
				local chipBar = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X }, pg)
				mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, chipBar)
				local grid = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 1, -98), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
				mk("UIGridLayout", { CellSize = UDim2.new(0.25, -6, 0, 96), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
				mk("UIPadding", { PaddingBottom = UDim.new(0, 40) }, grid)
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
				-- action sheet for one image
				local sheet
				local function openSheet(id, name)
					if sheet then sheet:Destroy() end
					sheet = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 200), BackgroundColor3 = SURF, ZIndex = 30 }, pg)
					corner(sheet, 14)
					mk("UIStroke", { Color = WHITE, Transparency = 0.7, Thickness = 1.2 }, sheet)
					local img = mk("ImageLabel", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(110, 110), BackgroundColor3 = INK, Image = "", ScaleType = Enum.ScaleType.Fit, ZIndex = 31 }, sheet)
					corner(img, 10)
					task.spawn(U.thumbLoad, img, { "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420", "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150" })
					local nl = lab(sheet, tostring(name or ("Image " .. id)), 12, FONTK, TXT, UDim2.fromOffset(130, 10), UDim2.new(1, -140, 0, 36))
					nl.TextWrapped = true nl.TextYAlignment = Enum.TextYAlignment.Top nl.ZIndex = 31
					lab(sheet, "ID " .. id, 10, FONT, DIM, UDim2.fromOffset(130, 50), UDim2.new(1, -140, 0, 14)).ZIndex = 31
					local function sb(txt, x, y, w, fn, accent)
						local b = mk("TextButton", { Position = UDim2.new(0, x, 0, y), Size = UDim2.new(w, -8, 0, 30), BackgroundColor3 = SURF2, Text = txt, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 31 }, sheet)
						corner(b, 9)
						if accent then acc(b) b.TextColor3 = INK end
						b.MouseButton1Click:Connect(function() click() fn() end)
						return b
					end
					sb("Copy ID", 130, 72, 0.5, function() copyText(tostring(id)) end)
					sb("Set as crosshair", 8, 130, 0.5, function()
						if U.setImgCursor then U.setImgCursor("ch", id) U.note("Crosshair set") end
					end, true)
					sb("Set as cursor", 0, 130, 0.5, function()
						if U.setImgCursor then U.setImgCursor("cur", id) U.note("Cursor set") end
					end, true).Position = UDim2.new(0.5, 4, 0, 130)
					sb("Close", 8, 166, 1, function() sheet:Destroy() sheet = nil end)
				end
				local function addTile(it)
					IM.n = IM.n + 1
					local f = mk("TextButton", { BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = IM.n }, grid)
					corner(f, 10)
					local img = mk("ImageLabel", { BackgroundColor3 = INK, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 68), Image = "", ScaleType = Enum.ScaleType.Fit }, f)
					corner(img, 8)
					U.thumbQueue(img, { "rbxthumb://type=Asset&id=" .. it.id .. "&w=150&h=150", "rbxthumb://type=Asset&id=" .. it.id .. "&w=420&h=420" })
					lab(f, it.name or ("Image " .. it.id), 9, FONTB, TXT, UDim2.fromOffset(4, 74), UDim2.new(1, -8, 0, 16)).TextTruncate = Enum.TextTruncate.AtEnd
					f.MouseButton1Click:Connect(function() click() openSheet(it.id, it.name) end)
				end
				local moreB
				local function clearGrid()
					for _, c in ipairs(grid:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
					IM.n = 0
				end
				local function search(qq, more)
					local q = more and IM.q or tostring(qq or box.Text):gsub("^%s+", ""):gsub("%s+$", "")
					if not q or q == "" or IM.busy then return end
					if not more then
						IM = { q = q, page = 1, seen = {}, busy = false, n = 0 }
						clearGrid()
						if not byCreator and q:match("^%d+$") then addTile({ id = q, name = "Image " .. q }) openSheet(q, "Image " .. q) status.Text = "" return end
					end
					IM.busy = true
					status.Text = more and "loading more..." or "searching..."
					if U.waiting then U.waiting(grid, function() return not IM.busy end, more and 6 or 9) end
					task.spawn(function()
						local ids = {}
						local enc = HttpService:UrlEncode(IM.q)
						local crQ = ""
						if byCreator then
							local uid = tonumber(IM.q)
							if not uid then
								local okU, r = pcall(function() return Players:GetUserIdFromNameAsync((IM.q:gsub("^@", ""))) end)
								uid = okU and r or nil
							end
							if uid then crQ = "&creatorType=User&creatorTargetId=" .. uid end
						end
						for pgN = IM.page, IM.page + 1 do
							local d = (not byCreator or crQ ~= "") and jget("https://apis.roblox.com/toolbox-service/v1/marketplace/13?keyword=" .. (byCreator and "" or enc) .. crQ .. "&num=30&pageNumber=" .. pgN)
							if d and type(d.data) == "table" then
								for _, x in ipairs(d.data) do
									local sid = tostring(x.id)
									if not IM.seen[sid] then IM.seen[sid] = true ids[#ids + 1] = sid end
								end
							end
						end
						IM.page = IM.page + 2
						local names = {}
						for s0 = 1, #ids, 30 do
							local chunk = {}
							for k = s0, math.min(s0 + 29, #ids) do chunk[#chunk + 1] = ids[k] end
							local dd = jget("https://apis.roblox.com/toolbox-service/v1/items/details?assetIds=" .. table.concat(chunk, ","))
							if dd and type(dd.data) == "table" then
								for _, x in ipairs(dd.data) do
									local a = x.asset or x
									if a and a.id then names[tostring(a.id)] = a.name end
								end
							end
						end
						IM.busy = false
						if not alive() then return end
						for _, id in ipairs(ids) do addTile({ id = id, name = names[id] }) end
						status.Text = (#ids == 0) and (more and "no more results" or "no results / API blocked - paste an ID instead") or (IM.n .. " images")
						if moreB then moreB.Visible = #ids > 0 end
					end)
				end
				moreB = mk("TextButton", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(150, 26), BackgroundColor3 = SURF2, Text = "Load more", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, Visible = false, ZIndex = 5 }, pg)
				corner(moreB, 13)
				moreB.MouseButton1Click:Connect(function() click() search(nil, true) end)
				goB.MouseButton1Click:Connect(function() click() search() end)
				box.FocusLost:Connect(function(enter) if enter then search() end end)
				do
					local crB = mk("TextButton", { Size = UDim2.fromOffset(86, 24), BackgroundColor3 = SURF2, Text = "By creator", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 0 }, chipBar)
					corner(crB, 12)
					crB.MouseButton1Click:Connect(function()
						click()
						byCreator = not byCreator
						crB.BackgroundColor3 = byCreator and U.accCol() or SURF2
						crB.TextColor3 = byCreator and INK or TXT
						box.PlaceholderText = byCreator and "creator username / UserId..." or "search images, or paste an ID..."
						if byCreator and box.Text ~= "" then search() end
					end)
				end
				local SUG = { "crosshair", "cursor", "dot", "kitty", "anime", "star", "heart", "sword", "gun", "skull", "neon", "red dot", "cute", "pixel" }
				for i, w in ipairs(SUG) do
					local b = mk("TextButton", { Size = UDim2.fromOffset(16 + #w * 6.5, 24), BackgroundColor3 = SURF2, Text = w, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = i }, chipBar)
					corner(b, 12)
					b.MouseButton1Click:Connect(function() click() box.Text = w search(w) end)
				end
			end
		end

		-- ---------- VIDEO: search videos like Audio / Images; preview & copy ID ----------
		do
			U.stage()
			local pg = tPages["Video"]
			if pg then
				local IM = { q = nil, page = 1, seen = {}, busy = false, n = 0 }
				local byCreator = false
				lab(pg, "Video", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 20))
				local box = mk("TextBox", { Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, -70, 0, 28), BackgroundColor3 = SURF, Text = "", PlaceholderText = "search videos, or paste an ID...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT }, pg)
				corner(box, 8)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
				local goB = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 24), Size = UDim2.fromOffset(64, 28), Text = "Search", Font = FONTB, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, pg))
				corner(goB, 8)
				local status = lab(pg, "", 10, FONT, DIM, UDim2.fromOffset(0, 80), UDim2.new(1, 0, 0, 16))
				local chipBar = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X }, pg)
				mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, chipBar)
				local grid = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 1, -98), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
				mk("UIGridLayout", { CellSize = UDim2.new(0.25, -6, 0, 96), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
				mk("UIPadding", { PaddingBottom = UDim.new(0, 40) }, grid)
				local function jget(url)
					local ok, body = pcall(function()
						local rq = httpReq()
						if rq then
							local res = rq({ Url = url, Method = "GET" })
							return res and res.Body
						end
						return __rvT1_1.get(url)
					end)
					if not ok or type(body) ~= "string" then IM.err = tostring(body):sub(1, 60) return nil end
					local ok2, d = pcall(function() return HttpService:JSONDecode(body) end)
					if not ok2 then IM.err = "bad reply: " .. body:sub(1, 60) end
					return ok2 and d or nil
				end
				-- action sheet for one image
				local sheet
				local function openSheet(id, name)
					if sheet then sheet:Destroy() end
					sheet = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 262), BackgroundColor3 = SURF, ZIndex = 30 }, pg)
					corner(sheet, 14)
					mk("UIStroke", { Color = WHITE, Transparency = 0.7, Thickness = 1.2 }, sheet)
					local hold = mk("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 140), BackgroundColor3 = INK, ZIndex = 31 }, sheet)
					corner(hold, 10)
					local vfr
					local st2 = lab(sheet, "Tap Play to load (kept lazy so the UI stays smooth)", 10, FONTB, DIM, UDim2.fromOffset(12, 152), UDim2.new(1, -24, 0, 16))
					st2.ZIndex = 31
					local function startVideo()
						if vfr then vfr.Playing = not vfr.Playing return end
						st2.Text = "Loading video..."
						vfr = mk("VideoFrame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, Video = "rbxassetid://" .. id, Looped = true, Volume = 1, ZIndex = 32 }, hold)
						corner(vfr, 10)
						local mine = vfr
						local PG = U.progress and U.progress(hold, UDim2.new(), UDim2.fromScale(1, 1), "Loading video...", 40)
						if PG then PG.auto(94, 3) end
						task.spawn(function()
							local t0 = os.clock()
							while mine.Parent and not mine.IsLoaded and os.clock() - t0 < 12 do task.wait(0.25) end
							if not mine.Parent then if PG then PG.destroy() end return end
							if mine.IsLoaded then if PG then PG.done("Ready") end st2.Text = tostring(name or ("Video " .. id)) .. "  \u{2022}  ID " .. id mine.Playing = true
							else if PG then PG.fail("Could not load video") end st2.Text = "Could not load (restricted video / not allowed in this game). ID still copyable." end
						end)
					end
					local function sb(txt, x, y, w, fn, accent)
						local b = mk("TextButton", { Position = UDim2.new(x, 8, 0, y), Size = UDim2.new(w, -8, 0, 30), BackgroundColor3 = SURF2, Text = txt, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 31 }, sheet)
						corner(b, 9)
						if accent then acc(b) b.TextColor3 = INK end
						b.MouseButton1Click:Connect(function() click() fn() end)
						return b
					end
					sb("Copy ID", 0, 178, 0.5, function() copyText(tostring(id)) U.note("ID copied: " .. id) end, true)
					local pp = sb("Play / Pause", 0.5, 178, 0.5, startVideo)
					sb("Close", 0, 218, 1, function() pcall(function() if vfr then vfr.Playing = false end end) sheet:Destroy() sheet = nil end)
				end
				local function addTile(it)
					IM.n = IM.n + 1
					local f = mk("TextButton", { BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = IM.n }, grid)
					corner(f, 10)
					local img = mk("ImageLabel", { BackgroundColor3 = INK, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 68), Image = "", ScaleType = Enum.ScaleType.Fit }, f)
					corner(img, 8)
					U.thumbQueue(img, { "rbxthumb://type=Asset&id=" .. it.id .. "&w=150&h=150", "rbxthumb://type=Asset&id=" .. it.id .. "&w=420&h=420" })
					lab(f, it.name or ("Image " .. it.id), 9, FONTB, TXT, UDim2.fromOffset(4, 74), UDim2.new(1, -8, 0, 16)).TextTruncate = Enum.TextTruncate.AtEnd
					f.MouseButton1Click:Connect(function() click() openSheet(it.id, it.name) end)
				end
				local moreB
				local function clearGrid()
					for _, c in ipairs(grid:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
					IM.n = 0
				end
				local function search(qq, more)
					local q = more and IM.q or tostring(qq or box.Text):gsub("^%s+", ""):gsub("%s+$", "")
					if not q or q == "" or IM.busy then return end
					if not more then
						IM = { q = q, page = 1, seen = {}, busy = false, n = 0 }
						clearGrid()
						if not byCreator and q:match("^%d+$") then addTile({ id = q, name = "Image " .. q }) openSheet(q, "Image " .. q) status.Text = "" return end
					end
					IM.busy = true
					status.Text = more and "loading more..." or "searching..."
					if U.waiting then U.waiting(grid, function() return not IM.busy end, more and 6 or 9) end
					task.spawn(function()
						local ids = {}
						local enc = HttpService:UrlEncode(IM.q)
						local crQ = ""
						if byCreator then
							local uid = tonumber(IM.q)
							if not uid then
								local okU, r = pcall(function() return Players:GetUserIdFromNameAsync((IM.q:gsub("^@", ""))) end)
								uid = okU and r or nil
							end
							if uid then crQ = "&creatorType=User&creatorTargetId=" .. uid end
						end
						for pgN = IM.page, IM.page + 1 do
							local d = (not byCreator or crQ ~= "") and jget("https://apis.roblox.com/toolbox-service/v1/marketplace/62?keyword=" .. (byCreator and "" or enc) .. crQ .. "&num=30&pageNumber=" .. pgN)
							local got = false
							if d and type(d.data) == "table" then
								for _, x in ipairs(d.data) do
									local sid = tostring(x.id)
									got = true
									if not IM.seen[sid] then IM.seen[sid] = true ids[#ids + 1] = sid end
								end
							end
							if not got and not byCreator then
								local d2 = jget("https://apis.roblox.com/toolbox-service/v2/assets:search?searchCategoryType=Video&query=" .. enc .. "&maxPageSize=30" .. (IM.tok and ("&pageToken=" .. IM.tok) or ""))
								if d2 then
									IM.tok = d2.nextPageToken
									for _, x in ipairs(d2.creatorStoreAssets or d2.assets or {}) do
										local a = x.asset or x
										local sid = tostring(a.id or "")
										if sid ~= "" and not IM.seen[sid] then IM.seen[sid] = true ids[#ids + 1] = sid if a.name then IM.nm = IM.nm or {} IM.nm[sid] = a.name end end
									end
								end
								break
							end
						end
						IM.page = IM.page + 2
						local names = {}
						for s0 = 1, #ids, 30 do
							local chunk = {}
							for k = s0, math.min(s0 + 29, #ids) do chunk[#chunk + 1] = ids[k] end
							local dd = jget("https://apis.roblox.com/toolbox-service/v1/items/details?assetIds=" .. table.concat(chunk, ","))
							if dd and type(dd.data) == "table" then
								for _, x in ipairs(dd.data) do
									local a = x.asset or x
									if a and a.id then names[tostring(a.id)] = a.name end
								end
							end
						end
						IM.busy = false
						if not alive() then return end
						for _, id in ipairs(ids) do addTile({ id = id, name = names[id] or (IM.nm and IM.nm[id]) }) end
						status.Text = (#ids == 0) and (more and "no more results" or "No video found" .. (IM.err and (" [" .. IM.err .. "]") or "") .. " - paste a video ID instead") or (IM.n .. " videos")
						if moreB then moreB.Visible = #ids > 0 end
					end)
				end
				moreB = mk("TextButton", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(150, 26), BackgroundColor3 = SURF2, Text = "Load more", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, Visible = false, ZIndex = 5 }, pg)
				corner(moreB, 13)
				moreB.MouseButton1Click:Connect(function() click() search(nil, true) end)
				goB.MouseButton1Click:Connect(function() click() search() end)
				box.FocusLost:Connect(function(enter) if enter then search() end end)
				do
					local crB = mk("TextButton", { Size = UDim2.fromOffset(86, 24), BackgroundColor3 = SURF2, Text = "By creator", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 0 }, chipBar)
					corner(crB, 12)
					crB.MouseButton1Click:Connect(function()
						click()
						byCreator = not byCreator
						crB.BackgroundColor3 = byCreator and U.accCol() or SURF2
						crB.TextColor3 = byCreator and INK or TXT
						box.PlaceholderText = byCreator and "creator username / UserId..." or "search videos, or paste an ID..."
						if byCreator and box.Text ~= "" then search() end
					end)
				end
				local SUG = { "meme", "anime", "gaming", "funny", "music", "intro", "loop", "tiktok", "glitch", "cartoon" }
				for i, w in ipairs(SUG) do
					local b = mk("TextButton", { Size = UDim2.fromOffset(16 + #w * 6.5, 24), BackgroundColor3 = SURF2, Text = w, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = i }, chipBar)
					corner(b, 12)
					b.MouseButton1Click:Connect(function() click() box.Text = w search(w) end)
				end
				-- beranda: begitu tab dibuka, tampilkan video acak
				task.spawn(function()
					while alive() and not pg.Visible do task.wait(0.4) end
					if not alive() or IM.q then return end
					task.wait(0.3)
					local w = SUG[math.random(#SUG)]
					status.Text = "For you: " .. w
					search(w)
				end)
			end
		end

		-- ---------- Chat: akun (username + password), global chat, private chat + reply (Firebase Realtime DB) ----------
		do
			U.stage()
			local pg = tPages["Chat"]
			if pg then
				local C3n = Color3.fromRGB
				local CYAN = C3n(70, 225, 255)
				-- SHA-256 (password hash, never sent in plain text)
				local function sha256(msg)
					local K = {0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2}
					local H = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19}
					local band, bxor, bnot, rr, rs = bit32.band, bit32.bxor, bit32.bnot, bit32.rrotate, bit32.rshift
					local len = #msg
					msg = msg .. "\128" .. string.rep("\0", (55 - len) % 64) .. string.pack(">I8", len * 8)
					local w = {}
					for chunk = 1, #msg, 64 do
						for i = 0, 15 do w[i] = string.unpack(">I4", msg, chunk + i * 4) end
						for i = 16, 63 do
							local a, b = w[i - 15], w[i - 2]
							local s0 = bxor(rr(a, 7), rr(a, 18), rs(a, 3))
							local s1 = bxor(rr(b, 17), rr(b, 19), rs(b, 10))
							w[i] = (w[i - 16] + s0 + w[i - 7] + s1) % 4294967296
						end
						local a, b, c, d, e, f, g, h = H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]
						for i = 0, 63 do
							local S1 = bxor(rr(e, 6), rr(e, 11), rr(e, 25))
							local ch = bxor(band(e, f), band(bnot(e), g))
							local t1 = (h + S1 + ch + K[i + 1] + w[i]) % 4294967296
							local S0 = bxor(rr(a, 2), rr(a, 13), rr(a, 22))
							local mj = bxor(band(a, b), band(a, c), band(b, c))
							local t2 = (S0 + mj) % 4294967296
							h, g, f, e, d, c, b, a = g, f, e, (d + t1) % 4294967296, c, b, a, (t1 + t2) % 4294967296
						end
						H[1] = (H[1] + a) % 4294967296 H[2] = (H[2] + b) % 4294967296 H[3] = (H[3] + c) % 4294967296 H[4] = (H[4] + d) % 4294967296
						H[5] = (H[5] + e) % 4294967296 H[6] = (H[6] + f) % 4294967296 H[7] = (H[7] + g) % 4294967296 H[8] = (H[8] + h) % 4294967296
					end
					local out = {}
					for i = 1, 8 do out[i] = string.format("%08x", H[i]) end
					return table.concat(out)
				end

				local CH = { user = nil, mode = "global", peer = nil, replyTo = nil, rids = {}, notified = {}, unread = 0, first = true, sig = "", dev = nil, busy = false, nkeys = {} }
				state.chatNotif = type(state.chatNotif) == "table" and state.chatNotif or {}
				CH.notifs = state.chatNotif
				for _, x in ipairs(CH.notifs) do CH.nkeys[x.k2 or ""] = true end
				state.chatBlock = type(state.chatBlock) == "table" and state.chatBlock or {}
				CH.block = state.chatBlock
				state.chatBlockId = type(state.chatBlockId) == "table" and state.chatBlockId or {}
				CH.blockId = state.chatBlockId
				function CH.uidKey(uid)
					uid = tonumber(uid)
					return (uid and uid > 1) and string.format("%.0f", uid) or nil
				end
				function CH.isBlocked(name, uid)
					local k = CH.uidKey(uid)
					return CH.block[name] == true or (k ~= nil and CH.blockId[k] ~= nil)
				end
				function CH.setBlock(name, uid, on)
					local k = CH.uidKey(uid)
					if on then
						if k then CH.blockId[k] = tostring(name or "user") else CH.block[name] = true end
					else
						if name then CH.block[name] = nil end
						if k then CH.blockId[k] = nil end
						for id, nm in pairs(CH.blockId) do if nm == name then CH.blockId[id] = nil end end
					end
					saveSoon()
				end
				CH.cfg = { ac = false, every = 259200, filter = false, bot = false, words = "" }
				CH.anns, CH.annH, CH.annIdx = {}, 0, 1
				local isCr = CONFIG.CREATORS and CONFIG.CREATORS[player.UserId] == true
				local chatToast, annRefresh, canDelete, doDelete, openMenu, loadThread
				local function headshot(im, rid)
					rid = tonumber(rid)
					if not rid then return end
					im.Image = "rbxthumb://type=AvatarHeadShot&id=" .. rid .. "&w=150&h=150"
					task.spawn(function()
						local t0 = os.clock()
						while im.Parent and os.clock() - t0 < 3 do
							local ok, v = pcall(function() return im.IsLoaded end)
							if ok and v then return end
							task.wait(0.25)
						end
						if not im.Parent then return end
						local ok, img = pcall(function() return Players:GetUserThumbnailAsync(rid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
						if ok and type(img) == "string" and img ~= "" then im.Image = img end
					end)
				end
				state.chatSeen = type(state.chatSeen) == "table" and state.chatSeen or {}
				CH.seen = state.chatSeen
				local function raw(class, props, parent)
					local o = Instance.new(class)
					for k, v in pairs(props) do o[k] = v end
					o.Parent = parent
					return o
				end
				-- connection to the database (with optional query)
				-- Global off (creator test mode): the chat talks to an in-memory database instead of Firebase
				local LDB, lseq = {}, 0
				local function lcopy(v) if type(v) ~= "table" then return v end return HttpService:JSONDecode(HttpService:JSONEncode(v)) end
				local function lwalk(path, create)
					local n = LDB
					for seg in tostring(path):gmatch("[^/]+") do
						if type(n) ~= "table" then return nil end
						local nx = n[seg]
						if nx == nil then if not create then return nil end nx = {} n[seg] = nx end
						n = nx
					end
					return n
				end
				local function localDb(method, path, query, body)
					local parent, last = tostring(path):match("^(.*)/([^/]+)$")
					if not parent then parent, last = "", tostring(path) end
					if method == "GET" then
						local n = lwalk(path)
						if n == nil then return {}, true end
						if type(n) ~= "table" then return n, true end
						local lim = tonumber(tostring(query or ""):match("limitToLast=(%d+)"))
						local keys = {}
						for k in pairs(n) do keys[#keys + 1] = tostring(k) end
						table.sort(keys)
						local out = {}
						for i = lim and math.max(1, #keys - lim + 1) or 1, #keys do out[keys[i]] = lcopy(n[keys[i]]) end
						return out, true
					elseif method == "POST" then
						lseq = lseq + 1
						local key = string.format("-Lcl%09d", lseq)
						local p = lwalk(path, true)
						if type(p) == "table" then p[key] = lcopy(body) end
						return { name = key }, true
					elseif method == "PUT" then
						local p = lwalk(parent, true)
						if type(p) == "table" then p[last] = lcopy(body) end
						return lcopy(body) or {}, true
					elseif method == "PATCH" then
						local n = lwalk(path, true)
						if type(n) == "table" and type(body) == "table" then for k, v in pairs(body) do n[k] = lcopy(v) end end
						return {}, true
					elseif method == "DELETE" then
						local p = lwalk(parent)
						if type(p) == "table" then p[last] = nil end
						return {}, true
					end
					return {}, true
				end
				U.localReset = function() LDB, lseq = {}, 0 end
				local function cfb(method, path, query, body)
					if U.offline then return localDb(method, path, query, body) end
					local main = CONFIG.PRESENCE_URL
					if not main then return nil, false end
					local base = __rvT1_1.dbBase(path, main)
					local url = base .. "/" .. path .. ".json" .. (query or "")
					if base == main then url = U.fbSign(url) end
					local rq = httpReq()
					local rawb
					if rq then
						local ok, r = pcall(rq, { Url = url, Method = method, Headers = { ["Content-Type"] = "application/json" }, Body = body ~= nil and HttpService:JSONEncode(body) or nil })
						if ok and type(r) == "table" and type(r.Body) == "string" then
							local code = tonumber(r.StatusCode or r.status_code)
							__rvT1_1.dbSeen(base, main, code, r.Body)
							if code and (code < 200 or code >= 300) then return nil, false end
							rawb = r.Body
						end
					elseif method == "GET" then
						local ok, b = pcall(function() return __rvT1_1.get(url) end)
						if ok and type(b) == "string" then rawb = b end
					end
					if rawb == nil then return nil, false end
					if rawb == "" or rawb == "null" then return {}, true end
					local okj, d = pcall(function() return HttpService:JSONDecode(rawb) end)
					if okj then return d, true end
					return nil, false
				end
				-- device id: real HWID if the executor provides it, then Roblox ClientId, then a random local id (saved). Only the hash is sent.
				local function deviceId()
					local id
					pcall(function() if gethwid then id = gethwid() end end)
					if type(id) ~= "string" or id == "" then pcall(function() if get_hwid then id = get_hwid() end end) end
					if type(id) ~= "string" or id == "" then pcall(function() id = game:GetService("RbxAnalyticsService"):GetClientId() end) end
					if type(id) ~= "string" or id == "" then
						state.chatDev = state.chatDev or (tostring(os.time()) .. tostring(math.random(1, 1000000000)) .. tostring(math.random(1, 1000000000)))
						id = state.chatDev
						saveSoon()
					end
					return sha256("rv-dev:" .. id):sub(1, 24)
				end
				local function devLabel()
					local d = "PC"
					if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then d = "Mobile" end
					local ex = "?"
					pcall(function() if identifyexecutor then ex = tostring((identifyexecutor())) end end)
					return d .. " / " .. ex
				end
				local function bindDevice(u)
					CH.dev = CH.dev or deviceId()
					local rid = player.UserId
					cfb("PUT", "chat/users/" .. u .. "/dev/" .. CH.dev, nil, { t = os.time(), r = rid, d = devLabel() })
					cfb("PUT", "chat/devs/" .. CH.dev, nil, { u = u, r = rid, t = os.time() })
					cfb("PUT", "chat/byRid/" .. rid, nil, { u = u })
				end
				local function validName(u) return #u >= 3 and #u <= 16 and u:match("^[a-z0-9_]+$") ~= nil end

				-- ===== UI =====
				local authF = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, pg)
				local mainF = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pg)
				local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 150), BackgroundColor3 = SURF, BorderSizePixel = 0, ClipsDescendants = true }, authF)
				corner(card, 16)
				mk("UIStroke", { Color = Color3.fromRGB(120, 230, 210), Transparency = 0.7, Thickness = 1 }, card)
				lab(card, "Tap anything to change it", 9, FONT, Color3.new(1, 1, 1), UDim2.fromOffset(10, 4), UDim2.new(1, -108, 0, 12)).ZIndex = 4
				-- background: preset gradient "g:n", colour "#RRGGBB", photo (asset id / link) or GIF link
				local PRESET = {
					{ Color3.fromRGB(18, 32, 74), Color3.fromRGB(16, 104, 122), Color3.fromRGB(246, 184, 116) },
					{ Color3.fromRGB(20, 18, 66), Color3.fromRGB(72, 70, 190), Color3.fromRGB(96, 214, 232) },
					{ Color3.fromRGB(11, 43, 38), Color3.fromRGB(31, 122, 92), Color3.fromRGB(233, 216, 166) },
					{ Color3.fromRGB(26, 11, 11), Color3.fromRGB(157, 43, 34), Color3.fromRGB(255, 179, 71) },
					{ Color3.fromRGB(13, 13, 15), Color3.fromRGB(58, 63, 74), Color3.fromRGB(207, 214, 228) },
					{ Color3.fromRGB(3, 28, 58), Color3.fromRGB(10, 100, 188), Color3.fromRGB(155, 231, 255) },
				}
				CH.bg = (state.chatProf and state.chatProf.bg) or "g:1"
				-- paints behind everything in `frame`; `mine` allows any link, others only trusted hosts
				local function paintBg(frame, bg, mine)
					local old = frame:FindFirstChild("rvBg")
					if old then old:Destroy() end
					bg = tostring(bg or "g:1")
					local holder = mk("Frame", { Name = "rvBg", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = frame.ZIndex }, frame)
					corner(holder, 14)
					local function preset(n)
						local c = PRESET[n] or PRESET[1]
						mk("UIGradient", { Rotation = 20, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c[1]), ColorSequenceKeypoint.new(0.55, c[2]), ColorSequenceKeypoint.new(1, c[3]) }) }, holder)
					end
					local n = bg:match("^g:(%d)$")
					local hex = bg:match("^#(%x%x%x%x%x%x)$")
					local isAsset = bg:match("^%d+$") or bg:match("^rbxassetid://%d+$")
					local web = bg:match("^https://")
					if n then preset(tonumber(n))
					elseif hex then holder.BackgroundColor3 = Color3.fromHex(hex)
					elseif not (isAsset or (web and (mine or (U.gifTrusted and U.gifTrusted(bg))))) then preset(1)
					elseif web and bg:lower():gsub("[?#].*$", ""):match("%.gif$") then
						holder.BackgroundColor3 = SURF
						local inner = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 2, 0), BackgroundTransparency = 1, ZIndex = holder.ZIndex }, holder)
						if U.gifShow then U.gifShow(inner, bg) end
					else
						holder.BackgroundColor3 = SURF
						local im = mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = holder.ZIndex }, holder)
						corner(im, 14)
						if U.imgSrc then U.imgSrc(bg, function(a) if a and im.Parent then im.Image = a end end) end
					end
					do
						-- darken the lower part so the name stays readable on any background
						local shade = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = holder.ZIndex }, holder)
						corner(shade, 14)
						mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.85), NumberSequenceKeypoint.new(1, n and 0.6 or 0.25) }) }, shade)
					end
				end
				CH.paintBg = paintBg
				local avB = mk("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 18), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = SURF2, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 4 }, card)
				corner(avB, 30)
				mk("UIStroke", { Color = Color3.fromRGB(235, 250, 246), Transparency = 0.15, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, avB)
				local function field(y, h, ph, size, font, col)
					local b = mk("TextBox", { Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, h), BackgroundTransparency = 1, Text = "", PlaceholderText = ph, PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = font, TextSize = size, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Center, BorderSizePixel = 0, ZIndex = 3 }, card)
					return b
				end
				local dBox = field(82, 22, "Display name", 16, FONTK, Color3.new(1, 1, 1))
				local uBox = field(104, 18, "username (a-z, 0-9, _)", 11, FONTB, Color3.fromRGB(225, 232, 244))
				local bubble = mk("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 125), Size = UDim2.fromOffset(190, 19), BackgroundColor3 = SURF2, Text = "", Font = FONT, TextSize = 10, TextColor3 = TXT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3 }, card)
				corner(bubble, 9)
				local aBox = mk("TextBox", { Position = UDim2.fromOffset(0, 154), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Picture: asset ID, photo link or GIF link", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 11, TextColor3 = TXT, Visible = false }, authF)
				corner(aBox, 8)
				local mainBtn = acc(mk("TextButton", { Position = UDim2.fromOffset(0, 186), Size = UDim2.new(1, 0, 0, 30), Text = "CONTINUE", Font = FONTK, TextSize = 13, TextColor3 = INK, AutoButtonColor = false }, authF))
				corner(mainBtn, 10)
				local skipBtn = mk("TextButton", { Position = UDim2.fromOffset(0, 218), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = "Skip for now", Font = FONT, TextSize = 12, TextColor3 = DIM, AutoButtonColor = false }, authF)
				local aStat = lab(authF, "", 11, FONT, DIM, UDim2.fromOffset(0, 240), UDim2.new(1, 0, 0, 30))
				aStat.TextWrapped = true
				-- pictures: asset id / rbxassetid:// / image link (downloaded once, cached). GIF links are shown as a GIF card (Roblox cannot animate GIFs)
				local imgCache = {}
				local function imgSrc(src, cb)
					src = tostring(src or ""):gsub("^%s+", ""):gsub("%s+$", "")
					if src == "" then cb(nil) return end
					local id = src:match("^rbxassetid://(%d+)$") or src:match("^(%d+)$")
					if id then cb("rbxassetid://" .. id) return end
					if not src:match("^https?://") then cb(nil) return end
					if imgCache[src] ~= nil then cb(imgCache[src] or nil) return end
					task.spawn(function()
						local res = false
						pcall(function()
							local rq, body = httpReq(), nil
							if rq then local r = rq({ Url = src, Method = "GET" }) if r and tonumber(r.StatusCode or r.status_code) == 200 then body = r.Body end
							else body = __rvT1_1.get(src) end
							if type(body) == "string" and #body > 100 and #body < 4000000 and getcustomasset and writefile then
								pcall(function() if makefolder and not (isfolder and isfolder("RenVersal")) then makefolder("RenVersal") end end)
								local ext = src:lower():match("%.(png)") or src:lower():match("%.(jpe?g)") or src:lower():match("%.(webp)") or "png"
								local fn = "RenVersal/img_" .. sha256(src):sub(1, 16) .. "." .. ext
								writefile(fn, body)
								res = getcustomasset(fn)
							end
						end)
						imgCache[src] = res
						cb(res or nil)
					end)
				end
				U.imgSrc = imgSrc
				local function isGif(src) return tostring(src or ""):lower():match("^https?://") ~= nil and tostring(src):lower():match("%.gif") ~= nil end
				local function initialOf(n) n = tostring(n or "?"):gsub("[^%w]", "") return (n:sub(1, 1) ~= "" and n:sub(1, 1) or "?"):upper() end
				local function paintAvatar(holder, name, src, rid)
					for _, c in ipairs(holder:GetChildren()) do if c:IsA("TextLabel") or c:IsA("ImageLabel") then c:Destroy() end end
					raw("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = initialOf(name), Font = FONTK, TextSize = 14, TextColor3 = TXT, ZIndex = 2 }, holder)
					if not (src and src ~= "" and not isGif(src)) and tonumber(rid) then
						local him = raw("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = 3 }, holder)
						raw("UICorner", { CornerRadius = UDim.new(0.5, 0) }, him)
						headshot(him, rid)
					end
					if src and src ~= "" and not isGif(src) then
						imgSrc(src, function(a)
							if a and holder.Parent then
								local im = raw("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = a, ScaleType = Enum.ScaleType.Crop, ZIndex = 3 }, holder)
								raw("UICorner", { CornerRadius = UDim.new(0.5, 0) }, im)
							end
						end)
					end
				end
				local bgB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(84, 22), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Text = "Background", Font = FONTB, TextSize = 10, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 5 }, card)
				corner(bgB, 11)
				local bgRow = mk("Frame", { Position = UDim2.fromOffset(0, 154), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Visible = false }, authF)
				local bgBox = mk("TextBox", { Position = UDim2.fromOffset(160, 0), Size = UDim2.new(1, -160, 1, 0), BackgroundColor3 = SURF, Text = "", PlaceholderText = "ID, link, GIF, #hex", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 10, TextColor3 = TXT }, bgRow)
				corner(bgBox, 8)
				local function setBg(v)
					CH.bg = v
					CH.paintBg(card, v, true)
				end
				for i = 1, 6 do
					local sw = mk("TextButton", { Position = UDim2.fromOffset((i - 1) * 26, 2), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = SURF2, Text = "", AutoButtonColor = false }, bgRow)
					corner(sw, 12)
					CH.paintBg(sw, "g:" .. i, true)
					sw.MouseButton1Click:Connect(function() click() setBg("g:" .. i) end)
				end
				bgBox.FocusLost:Connect(function()
					local v = bgBox.Text:gsub("^%s+", ""):gsub("%s+$", ""):sub(1, 300)
					if v == "" then return end
					if v:match("^#%x%x%x%x%x%x$") or v:match("^%d+$") or v:match("^rbxassetid://%d+$") or v:match("^https://") then setBg(v)
					else U.note("Use an asset ID, an https link or a #RRGGBB colour") end
				end)
				bgB.MouseButton1Click:Connect(function()
					click()
					bgRow.Visible = not bgRow.Visible
					aBox.Visible = false
				end)
				local noteB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 52), Size = UDim2.fromOffset(64, 22), BackgroundColor3 = SURF2, Text = "My note", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false, Visible = false, ZIndex = 5 }, card)
				corner(noteB, 11)
				local function paintCard()
					local dn = dBox.Text ~= "" and dBox.Text or player.DisplayName
					paintAvatar(avB, dn, aBox.Text, player.UserId)
					for _, c in ipairs(avB:GetChildren()) do if c:IsA("GuiObject") then c.ZIndex += 3 end end
					bubble.Text = dn .. ": hi, this is my chat look"
					noteB.Visible = CH.user ~= nil
				end
				avB.MouseButton1Click:Connect(function()
					click()
					aBox.Visible = not aBox.Visible
					bgRow.Visible = false
					if aBox.Visible then pcall(function() aBox:CaptureFocus() end) end
				end)
				aBox.FocusLost:Connect(paintCard)
				dBox:GetPropertyChangedSignal("Text"):Connect(function()
					bubble.Text = (dBox.Text ~= "" and dBox.Text or player.DisplayName) .. ": hi, this is my chat look"
				end)
				authF:GetPropertyChangedSignal("Visible"):Connect(function()
					if authF.Visible then
						aBox.Visible, bgRow.Visible = false, false
						CH.bg = (state.chatProf and state.chatProf.bg) or "g:1"
						CH.paintBg(card, CH.bg, true)
						paintCard()
					end
				end)
				noteB.MouseButton1Click:Connect(function()
					click()
					authF.Visible, mainF.Visible = false, true
					CH.openNotes()
				end)
				CH.paintBg(card, CH.bg, true)
				paintCard()

				-- main
				local tabRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 }, mainF)
				local function pill(txt, x, w)
					local b = mk("TextButton", { Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(w, 26), BackgroundColor3 = SURF, Text = txt, Font = FONTB, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false }, tabRow)
					corner(b, 13)
					return b
				end
				local gB, iB, nB = pill("Global", 0, 60), pill("Private", 64, 66), pill("Notifs", 134, 62)
				local whoL = lab(tabRow, "", 10, FONT, DIM, UDim2.new(1, -122, 0, 0), UDim2.fromOffset(62, 26), RIGHT)
				whoL.TextTruncate = Enum.TextTruncate.AtEnd
				whoL.Visible = false
				local menuB = mk("TextButton", { Position = UDim2.new(1, -118, 0, 0), Size = UDim2.fromOffset(58, 26), BackgroundColor3 = SURF, Text = "Menu", Font = FONTB, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false }, tabRow)
				corner(menuB, 13)
				menuB.MouseButton1Click:Connect(function() click() if openMenu then openMenu() end end)
				local outB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(54, 26), BackgroundColor3 = SURF2, Text = "Profile", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, tabRow)
				corner(outB, 13)
				local head = mk("Frame", { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Visible = false }, mainF)
				local backB = mk("TextButton", { Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = "< Back", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, head)
				corner(backB, 11)
				local peerL = lab(head, "", 12, FONTK, TXT, UDim2.fromOffset(68, 0), UDim2.new(1, -68, 0, 22))
				local addRow = mk("Frame", { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Visible = false }, mainF)
				local addBox = mk("TextBox", { Size = UDim2.new(1, -74, 1, 0), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Add chat: type their chat username", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, BorderSizePixel = 0, TextXAlignment = LEFT }, addRow)
				corner(addBox, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, addBox)
				local addGo = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(68, 32), Text = "CHAT", Font = FONTK, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, addRow))
				corner(addGo, 10)
				local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 1, -72), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, mainF)
				mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
				local annBox = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, -14, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ClipsDescendants = true, ElasticBehavior = Enum.ElasticBehavior.Never }, mainF)
				mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, annBox)
				local annDots = mk("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 32), Size = UDim2.fromOffset(10, 44), BackgroundTransparency = 1, Visible = false }, mainF)
				mk("UIListLayout", { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, annDots)
				local replyBar = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -38), Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = SURF2, Visible = false }, mainF)
				corner(replyBar, 8)
				local replyL = raw("TextLabel", { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -34, 1, 0), BackgroundTransparency = 1, Text = "", Font = FONT, TextSize = 10, TextColor3 = DIM, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd }, replyBar)
				local replyX = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(20, 18), BackgroundTransparency = 1, Text = "X", Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, replyBar)
				local inRow = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, mainF)
				local inBox = mk("TextBox", { Size = UDim2.new(1, -104, 1, 0), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Message...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 13, TextColor3 = TXT, BorderSizePixel = 0, TextXAlignment = LEFT }, inRow)
				corner(inBox, 10)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, inBox)
				local attB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -64, 0, 0), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = SURF2, Text = "+", Font = FONTK, TextSize = 18, TextColor3 = TXT, AutoButtonColor = false }, inRow)
				corner(attB, 10)
				if U.artIcon(attB, "paperclip", 18, TXT) then attB.Text = "" end
				-- every place that writes attachL.Text also refreshes the preview chip
				CH.attachL = setmetatable({}, { __newindex = function(_, key, value)
					if key == "Text" and CH.paintAttach then CH.paintAttach(value) end
				end })
				local sendB = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(60, 34), Text = "SEND", Font = FONTK, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, inRow))
				corner(sendB, 10)

				local function nCount() local n = 0 for _, x in ipairs(CH.notifs) do if x.un then n = n + 1 end end return n end
				local function badgeCount()
					local dm, other = 0, 0
					for _, x in ipairs(CH.notifs) do
						if x.un then
							if x.k == "dm" then dm += 1 else other += 1 end
						end
					end
					return math.max(CH.unread, dm) + other + (CH.gNew or 0)
				end
				local chip = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -38), Size = UDim2.fromOffset(232, 68), BackgroundColor3 = SURF2, BorderSizePixel = 0, Visible = false, ZIndex = 8 }, mainF)
				corner(chip, 12)
				mk("UIStroke", { Color = CYAN, Transparency = 0.55, Thickness = 1 }, chip)
				local chipT = lab(chip, "", 12, FONTK, TXT, UDim2.fromOffset(70, 14), UDim2.new(1, -100, 0, 18))
				local chipS = lab(chip, "Press SEND", 10, FONT, DIM, UDim2.fromOffset(70, 34), UDim2.new(1, -100, 0, 16))
				chipT.ZIndex, chipS.ZIndex = 9, 9
				local chipX = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Text = "X", Font = FONTK, TextSize = 12, TextColor3 = DIM, AutoButtonColor = false, ZIndex = 10 }, chip)
				local chipPic
				local function layout()
					local m = CH.mode
					local chipUp = chip.Visible and (m == "global" or m == "dm" or m == "note")
					chip.Position = UDim2.new(0, 0, 1, -(38 + (CH.replyTo and 28 or 0)))
					local top = (m == "dm" or m == "note") and 56 or (m == "private" and 66 or (32 + (CH.annH or 0)))
					local chatty = (m == "global" or m == "dm" or m == "note")
					local typingUp = CH.typeL ~= nil and CH.typeL.Visible and (m == "global" or m == "dm")
					local bottom = chatty and (38 + (CH.replyTo and 28 or 0) + (chipUp and 72 or 0) + (typingUp and 16 or 0)) or 0
					list.Position = UDim2.fromOffset(0, top)
					list.Size = UDim2.new(1, 0, 1, -(top + bottom))
					inRow.Visible = chatty
					replyBar.Visible = CH.replyTo ~= nil and chatty
					head.Visible = m == "dm" or m == "note"
					annBox.Visible = (m == "global") and (CH.annH or 0) > 0
					annDots.Visible = annBox.Visible and #CH.anns > 1
					addRow.Visible = m == "private"
					local function sty(b, on) b.BackgroundColor3 = on and TXT or SURF b.TextColor3 = on and INK or DIM end
					sty(gB, m == "global")
					sty(iB, m == "private" or m == "dm" or m == "note")
					sty(nB, m == "notif")
					local nu = nCount()
					iB.Text = CH.unread > 0 and ("Private (" .. CH.unread .. ")") or "Private"
					nB.Text = nu > 0 and ("Notifs (" .. nu .. ")") or "Notifs"
					if U.chatOpen and m == "global" then CH.gNew = 0 end
					local tot = badgeCount()
					if tPills and tPills["Chat"] then tPills["Chat"].Text = tot > 0 and ("Chat \u{2022}" .. tot) or "Chat" end
					U.chatUnread = tot
					if U.chatBadge then pcall(U.chatBadge, tot) end
				end
				CH.relayout = layout
				local function setReply(r)
					CH.replyTo = r
					replyL.Text = r and ("Replying to @" .. (U.cleanName and U.cleanName(r.n) or r.n) .. ": " .. (U.noEmoji and U.noEmoji(CH.maskText(tostring(r.m))) or r.m)) or ""
					layout()
				end
				replyX.MouseButton1Click:Connect(function() click() setReply(nil) end)

				CH.paintAttach = function()
					if chipPic then chipPic:Destroy() chipPic = nil end
					local a = CH.attach
					chip.Visible = a ~= nil
					if a then
						chipPic = mk("Frame", { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(56, 56), BackgroundColor3 = SURF, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 9 }, chip)
						corner(chipPic, 9)
						chipT.Text = (a.k == "gif" and (a.au and "GIF + sound" or "GIF")) or (a.k == "photo" and "Photo") or (a.k == "video" and "Video") or "Audio"
						if a.k == "gif" and U.gifShow then
							U.gifShow(chipPic, a.v)
						elseif a.k == "photo" and U.imgSrc then
							local im = mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = 10 }, chipPic)
							U.imgSrc(a.v, function(x) if x and im.Parent then im.Image = x end end)
						else
							local t = lab(chipPic, a.k:upper(), 10, FONTK, DIM, nil, UDim2.fromScale(1, 1), Enum.TextXAlignment.Center)
							t.ZIndex = 10
						end
						chip.Size = UDim2.fromOffset(120, 68)
						TweenService:Create(chip, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(232, 68) }):Play()
					end
					layout()
				end
				chipX.MouseButton1Click:Connect(function() click() CH.attach = nil CH.paintAttach() end)
				-- the small GIF leaves the preview, rises into the chat and grows
				local function flyGif(link)
					local k = inRow.AbsoluteSize.Y / 34
					if k <= 0 then return end
					local at = chip.AbsolutePosition - pg.AbsolutePosition
					local low = (inRow.AbsolutePosition.Y - pg.AbsolutePosition.Y) / k
					local f = mk("Frame", { Position = UDim2.fromOffset(at.X / k + 6, at.Y / k + 6), Size = UDim2.fromOffset(56, 56), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 40 }, pg)
					corner(f, 12)
					if U.gifShow then U.gifShow(f, link) end
					TweenService:Create(f, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(44, math.max(56, low - 146)), Size = UDim2.fromOffset(180, 136) }):Play()
					local fly = { link = link, f = f, t = os.clock() }
					CH.fly = fly
					task.delay(5, function() if f.Parent then f:Destroy() end end)
				end

				local function clearList()
					CH.chips = {}
					for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
				end
				local function toBottom()
					task.defer(function()
						task.wait()
						if list.Parent then list.CanvasPosition = Vector2.new(0, 1e6) end
					end)
				end
				local profile
				local function closeProfile() if profile then profile:Destroy() profile = nil end end
				local openDM
				local function showProfile(name, rid, info)
					closeProfile()
					profile = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3n(0, 0, 0), BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false, ZIndex = 20 }, pg)
					profile.MouseButton1Click:Connect(closeProfile)
					local card = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(230, 244), BackgroundColor3 = BG, ZIndex = 21 }, profile)
					corner(card, 14)
					mk("UIStroke", { Color = WHITE, Transparency = 0.7, Thickness = 1.2 }, card)
					local head0 = mk("Frame", { Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1, ZIndex = 21 }, card)
					if name == CH.user then
						CH.paintBg(head0, state.chatProf and state.chatProf.bg, true)
					else
						CH.paintBg(head0, "g:1", false)
						task.spawn(function()
							local d, ok = cfb("GET", "chat/users/" .. name .. "/prof")
							if ok and type(d) == "table" and type(d.bg) == "string" and head0.Parent then CH.paintBg(head0, d.bg, false) end
						end)
					end
					local av = mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(64, 64), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(rid or 1) .. "&w=150&h=150", ZIndex = 22 }, card)
					corner(av, 32)
					headshot(av, rid)
					if info and info.av and info.av ~= "" and not isGif(info.av) then
						imgSrc(info.av, function(a) if a and av.Parent then av.Image = a end end)
					end
					local disp = info and info.dn
					local shown = U.cleanName and U.cleanName(name) or name
					if disp and U.cleanName then disp = U.cleanName(disp) end
					local nm1 = (disp and tostring(disp) ~= "") and tostring(disp) or ("@" .. shown)
					local n1 = lab(card, nm1, 15, FONTK, TXT, UDim2.fromOffset(0, 82), UDim2.new(1, 0, 0, 20), Enum.TextXAlignment.Center)
					n1.ZIndex = 22
					if not (info and info.sk) and disp and tostring(disp) ~= "" then
						local n2 = lab(card, "@" .. shown, 11, FONT, DIM, UDim2.fromOffset(0, 102), UDim2.new(1, 0, 0, 14), Enum.TextXAlignment.Center)
						n2.ZIndex = 22
					end
					local function btn(txt, y, fn, accent)
						local b = mk("TextButton", { Position = UDim2.fromOffset(14, y), Size = UDim2.new(1, -28, 0, 30), BackgroundColor3 = SURF2, Text = txt, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 22 }, card)
						corner(b, 9)
						if accent then acc(b) b.TextColor3 = INK end
						b.MouseButton1Click:Connect(function() click() fn() end)
					end
					local by = 128
					if name == CH.user then
						btn("Private note (You)", by, function() closeProfile() CH.openNotes() end, true)
						by = by + 36
					end
					if name ~= CH.user then
						btn("Private chat", by, function() closeProfile() openDM(name, rid) end, true)
						by = by + 36
						local blocked = CH.isBlocked(name, rid)
						btn(blocked and "Unblock" or "Block", by, function()
							CH.setBlock(name, rid, not blocked)
								if CH.user then task.spawn(function() if blocked then cfb("DELETE", "chat/accept/" .. CH.user .. "/" .. name) else cfb("PUT", "chat/accept/" .. CH.user .. "/" .. name, nil, false) end end) end
							saveSoon() closeProfile() CH.sig = ""
							task.spawn(function() loadThread(true) end)
						end)
						by = by + 36
					end
					btn("Close", by, closeProfile)
				end
				local function addMsg(m, order)
					local mine = m.u == CH.user
					local row = mk("TextButton", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = mine and C3n(24, 44, 62) or SURF, Text = "", AutoButtonColor = false, LayoutOrder = order }, list)
					corner(row, 10)
					if CH.cfg.bot and CH.hasBad and CONFIG.CREATORS[tonumber(m.i) or 0] ~= true and CH.hasBad(tostring(m.m)) then row.Visible = false end
					mk("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, row)
					local av = mk("ImageButton", { Position = UDim2.fromOffset(0, -4), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "" }, row)
					corner(av, 15)
					paintAvatar(av, m.dn or m.u, m.av, m.i)
					av.MouseButton1Click:Connect(function() click() showProfile(tostring(m.u), tonumber(m.i), { dn = m.dn, sk = m.sk, av = m.av }) end)
					local col = raw("Frame", { Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -38, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, row)
					raw("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, col)
					raw("TextLabel", { Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, RichText = true, Text = ((m.dn and tostring(m.dn) ~= "") and (U.tierName(m.i, m.dn) .. "  ") or "") .. (m.sk and "" or ("@" .. (U.cleanName and U.cleanName(m.u) or tostring(m.u)):gsub("[<>&]", ""))) .. (U.tierOf(m.i) == "Creator" and '  <font color="#FFD871"><b>CREATOR</b></font>' or (U.tierOf(m.i) == "Premium" and '  <font color="#62F0C8"><b>PREMIUM</b></font>' or "")) .. "  \u{2022}  " .. os.date("%H:%M", tonumber(m.t) or 0), Font = FONTB, TextSize = 11, TextColor3 = mine and CYAN or C3n(190, 200, 220), TextXAlignment = LEFT, LayoutOrder = 1 }, col)
					if type(m.r) == "table" then
						local q = raw("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = SURF2, Text = "Reply to @" .. (U.cleanName and U.cleanName(m.r.n) or tostring(m.r.n)) .. ": " .. (U.noEmoji and U.noEmoji(CH.maskText(tostring(m.r.m))) or tostring(m.r.m)), Font = FONT, TextSize = 10, TextColor3 = DIM, TextXAlignment = LEFT, TextWrapped = true, LayoutOrder = 2 }, col)
						raw("UICorner", { CornerRadius = UDim.new(0, 6) }, q)
						raw("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, q)
					end
					if not (m.ph or m.gf or m.vd or m.au) or (tostring(m.m) ~= "[photo]" and tostring(m.m) ~= "[GIF]" and tostring(m.m) ~= "[video]" and tostring(m.m) ~= "[audio]") then
						raw("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = (CH.maskText and CH.maskText(tostring(m.m)) or tostring(m.m)), Font = FONT, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, LayoutOrder = 3 }, col)
					end
					if CH.filterOn and CH.filterOn() and CH.hasBad(tostring(m.m)) then
						raw("TextLabel", { Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1, Text = "AutoMod hid rude words", Font = FONT, TextSize = 9, TextColor3 = Color3.fromRGB(232, 170, 90), TextXAlignment = LEFT, LayoutOrder = 3 }, col)
					end
					local plain = tostring(m.m)
					local isTag = plain == "[photo]" or plain == "[GIF]" or plain == "[video]" or plain == "[audio]"
					if not isTag and plain:match("[^%s%p%d]") and CH.translate then
						local tl = raw("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", Visible = false, Font = FONT, TextSize = 12, TextColor3 = Color3.fromRGB(120, 200, 255), TextXAlignment = LEFT, TextWrapped = true, LayoutOrder = 3 }, col)
						local tb = mk("TextButton", { Size = UDim2.fromOffset(120, 16), BackgroundTransparency = 1, Text = "Translate", Font = FONTB, TextSize = 10, TextColor3 = Color3.fromRGB(120, 200, 255), TextXAlignment = LEFT, AutoButtonColor = false, LayoutOrder = 3 }, col)
						local function run(asked)
							if asked then tb.Text = "Translating..." end
							CH.translate(plain, function(r)
								if not tl.Parent then return end
								local to = CH.trTarget()
								if not (r and r.t and r.t ~= "") then
									if asked then tb.Text = "Failed, tap again" end
								elseif r.s:sub(1, 2) == to:sub(1, 2) or r.t:lower() == plain:lower() then
									if asked then tb.Text = "Already in " .. to:upper() end
								else
									tl.Text = "[" .. (r.s ~= "" and r.s or "?") .. " > " .. to .. "] " .. CH.maskText(r.t)
									tl.Visible, tb.Visible = true, false
								end
							end)
						end
						tb.MouseButton1Click:Connect(function() click() run(true) end)
						if state.chatTr ~= false and m.u ~= CH.user then run(false) end
					end
					if m.vd then
						local vb = mk("ImageButton", { Size = UDim2.fromOffset(112, 80), BackgroundColor3 = Color3.fromRGB(10, 12, 18), BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Crop, AutoButtonColor = false, LayoutOrder = 4 }, col)
						corner(vb, 22)
						local pill = mk("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(46, 22), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.3, Text = "PLAY", Font = FONTK, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, vb)
						corner(pill, 11)
						if U.filmThumb then U.filmThumb(tostring(m.vd), vb) end
						vb.MouseButton1Click:Connect(function() click() if U.filmOpen then U.filmOpen(tostring(m.vd)) end end)
					end
					if m.ph then
						local pic = mk("ImageButton", { Size = UDim2.fromOffset(112, 80), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "", AutoButtonColor = false, LayoutOrder = 4 }, col)
						corner(pic, 22)
						pic.MouseButton1Click:Connect(function() click() if U.imgView then U.imgView(tostring(m.ph), pic) end end)
						raw("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "loading photo...", Font = FONT, TextSize = 10, TextColor3 = DIM }, pic)
						imgSrc(tostring(m.ph), function(a)
							if not pic.Parent then return end
							for _, c in ipairs(pic:GetChildren()) do if c:IsA("TextLabel") then c.Text = "photo unavailable" end end
							if a then
								pic.ScaleType = Enum.ScaleType.Crop
								local rid2 = a:match("^rbxassetid://(%d+)$")
								if rid2 and U.resolveImg then
									U.resolveImg(pic, rid2, function() for _, c in ipairs(pic:GetChildren()) do if c:IsA("TextLabel") then c.Text = "photo unavailable" end end end)
									task.spawn(function()
										local t0 = os.clock()
										while pic.Parent and os.clock() - t0 < 12 do
											local okL, ld = pcall(function() return pic.IsLoaded end)
											if okL and ld then for _, c in ipairs(pic:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end return end
											task.wait(0.3)
										end
									end)
								else
									pic.Image = a
									for _, c in ipairs(pic:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
								end
							end
						end)
					end
					if m.gf and U.gifShow and tostring(m.gf):find("^https://") then
						local link, au = tostring(m.gf), m.au and tostring(m.au) or nil
						CH.gifOk, CH.gifBtn, CH.gifPlayed = CH.gifOk or {}, CH.gifBtn or {}, CH.gifPlayed or {}
						local box = mk("TextButton", { Size = UDim2.fromOffset(200, 130), BackgroundColor3 = SURF2, Text = "Loading GIF...", Font = FONT, TextSize = 10, TextColor3 = DIM, AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = 5 }, col)
						corner(box, 26)
						local loaded = U.gifTrusted(link) or CH.gifOk[link]
						local id = tostring(m.id or (tostring(m.u) .. tostring(m.t)))
						-- one hidden button per message keeps the sound under control across list rebuilds
						local function sound()
							if not (au and U.chatAudio) then return end
							local b = CH.gifBtn[id]
							if not (b and b.Parent) then
								b = mk("TextButton", { Visible = false, Size = UDim2.new(), Text = "Play audio" }, U.tg())
								CH.gifBtn[id] = b
							end
							U.chatAudio(au, b)
						end
						box:SetAttribute("rvFit", true)
						if au then
							local spk = mk("TextButton", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, Text = "", AutoButtonColor = false, ZIndex = box.ZIndex + 6 }, box)
							corner(spk, 14)
							local ic = mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Image = "rbxassetid://16898613869", ImageRectSize = Vector2.new(48, 48), ZIndex = box.ZIndex + 7 }, spk)
							local function paint()
								local hidden = CH.gifBtn[id]
								local on = hidden ~= nil and CH.aud ~= nil and CH.aud.btn == hidden
								ic.ImageRectOffset = on and Vector2.new(771, 808) or Vector2.new(710, 869)
							end
							spk.MouseButton1Click:Connect(function() click() sound() paint() end)
							task.spawn(function() while spk.Parent do paint() task.wait(0.25) end end)
						end
						if loaded then U.gifShow(box, link, box) else box.Text = "Tap to load GIF" end
						local fly = CH.fly
						if fly and fly.link == link and m.u == CH.user then
							CH.fly = nil
							task.delay(math.max(0.05, 0.6 - (os.clock() - fly.t)), function() if fly.f.Parent then fly.f:Destroy() end end)
						end
						if CH.hold then CH.hold(box, function() CH.favToggle(link) end) end
						box.MouseButton1Click:Connect(function()
							if box:GetAttribute("rvHeld") then box:SetAttribute("rvHeld", false) return end
							click()
							if not loaded then
								loaded = true
								CH.gifOk[link] = true
								box.Text = "Loading GIF..."
								U.gifShow(box, link, box)
								sound()
							elseif au then sound()
							else
								if setclipboard then pcall(setclipboard, link) end
								U.note("GIF link copied")
							end
						end)
						local safeAu = au and (au:match("^%d+$") or au:match("^rbxassetid://%d+$") or U.gifTrusted(au))
						if safeAu and loaded and state.gifSound ~= false and not CH.gifPlayed[id] and os.time() - (tonumber(m.t) or 0) < 45 then
							CH.gifPlayed[id] = true
							sound()
						end
					elseif m.gf then
						local gb = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF2, Text = "GIF  -  tap to copy link", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 5 }, col)
						corner(gb, 14)
						gb.MouseButton1Click:Connect(function() click() if setclipboard then pcall(setclipboard, tostring(m.gf)) end U.note("GIF link copied") end)
					end
					if m.au and not m.gf then
						local ab = mk("TextButton", { Size = UDim2.fromOffset(132, 30), BackgroundColor3 = SURF2, Text = "Play audio", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 6 }, col)
						corner(ab, 14)
						ab.MouseButton1Click:Connect(function() click() if U.chatAudio then U.chatAudio(tostring(m.au), ab) end end)
					end
					if (CH.mode == "global" or CH.mode == "dm") and m.id and CH.chips then
						local chips = raw("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Visible = false, LayoutOrder = 9 }, col)
						raw("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, chips)
						CH.chips[m.id] = chips
						CH.paintReacts(m.id)
						CH.hold(row, function() CH.reactBar(m) end)
					elseif CH.mode == "note" then
						if m.pin then
							mk("UIStroke", { Color = Color3.fromRGB(255, 205, 110), Thickness = 1.3, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, row)
							raw("TextLabel", { Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1, Text = "PINNED", Font = FONTK, TextSize = 9, TextColor3 = Color3.fromRGB(255, 205, 110), TextXAlignment = LEFT, LayoutOrder = 0 }, col)
						end
						CH.hold(row, function()
							m.pin = (not m.pin) or nil
							saveSoon()
							U.note(m.pin and "Note pinned" or "Note unpinned")
							CH.showNotes()
						end)
					end
					if canDelete and canDelete(m) then
						local dx = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 2, 0, -3), Size = UDim2.fromOffset(24, 18), BackgroundTransparency = 1, Text = "x", Font = FONTK, TextSize = 13, TextColor3 = DIM, AutoButtonColor = false, ZIndex = 6 }, row)
						dx.MouseButton1Click:Connect(function() click() doDelete(m) end)
					end
					row.MouseButton1Click:Connect(function()
						if row:GetAttribute("rvHeld") then row:SetAttribute("rvHeld", false) return end
						click()
						setReply({ n = tostring(m.u), m = tostring(m.m):sub(1, 60) })
						pcall(function() inBox:CaptureFocus() end)
					end)
				end
				local function sortedMsgs(d)
					local arr = {}
					if type(d) == "table" then for k, v in pairs(d) do if type(v) == "table" and v.m then v.id = k arr[#arr + 1] = v end end end
					table.sort(arr, function(a, b) return tostring(a.id) < tostring(b.id) end)
					return arr
				end
				local function dmKey(a, b) if a > b then a, b = b, a end return a .. "__" .. b end
				local QRY = "?orderBy=%22%24key%22&limitToLast=40"
				local function addNotif(kind, peer, text, t)
					local k2 = kind .. "|" .. tostring(peer or "") .. "|" .. tostring(t) .. "|" .. tostring(text):sub(1, 12)
					if CH.nkeys[k2] then return end
					CH.nkeys[k2] = true
					table.insert(CH.notifs, 1, { k2 = k2, k = kind, p = peer, x = tostring(text):sub(1, 80), t = tonumber(t) or os.time(), un = true })
					while #CH.notifs > 40 do table.remove(CH.notifs) end
					saveSoon()
					local head2 = (kind == "dm") and ("@" .. tostring(peer) .. ": ") or (kind == "reply" and ("@" .. tostring(peer) .. " replied to you: ") or ("@" .. tostring(peer) .. " mentioned you: "))
					local ttl = (kind == "dm") and ("@" .. tostring(peer)) or (kind == "reply" and ("@" .. tostring(peer) .. " replied to you") or (kind == "annr" and ("@" .. tostring(peer) .. " replied to announce") or ("@" .. tostring(peer) .. " mentioned you")))
					if chatToast then
						if kind == "dm" then
							if not state.chatDmOff then chatToast("dm", ttl, tostring(text):sub(1, 90), { mode = "dm", peer = peer }) end
						elseif kind ~= "annr" and kind ~= "mod" and not state.chatMuteG then
							chatToast("global", ttl, tostring(text):sub(1, 90), { mode = "global" })
						end
					end
				end
				-- replies / @you mentions in Global -> notification (even when the Chat tab is not open)
				local function scanGlobal(arr)
					local me = CH.user
					if not me then return end
					if not state.chatGSeen then
						state.chatGSeen = arr[#arr] and tonumber(arr[#arr].t) or os.time()
						saveSoon()
					end
					local top = state.chatGSeen
					local fresh = {}
					for _, m in ipairs(arr) do
						local t = tonumber(m.t) or 0
						if t > state.chatGSeen and m.u ~= me and not CH.isBlocked(m.u, m.i) then
							if type(m.r) == "table" and m.r.n == me then addNotif("reply", m.u, m.m, t)
							elseif tostring(m.m):lower():find("@" .. me, 1, true) then addNotif("mention", m.u, m.m, t)
							else fresh[#fresh + 1] = m end
						end
						if t > top then top = t end
					end
					if top > state.chatGSeen then state.chatGSeen = top saveSoon() end
					if #fresh > 0 and chatToast and not state.chatMuteG and not (U.chatOpen and CH.mode == "global") then
						CH.gNew = (CH.gNew or 0) + #fresh
						local m = fresh[#fresh]
						local who = (m.dn and tostring(m.dn) ~= "") and tostring(m.dn) or ("@" .. tostring(m.u))
						chatToast("global", who .. " in Global", tostring(m.m):sub(1, 90), { mode = "global" })
					end
				end
				function loadThread(force)
					if CH.mode ~= "global" and CH.mode ~= "dm" then return end
					local mode, peer = CH.mode, CH.peer
					local path = (mode == "global") and "chat/global" or ("chat/dm/" .. dmKey(CH.user, peer))
					local d, ok = cfb("GET", path, QRY)
					if not ok or CH.mode ~= mode or CH.peer ~= peer or not list.Parent then return end
					local arr = sortedMsgs(d)
					do
						local cut = (mode == "global" and CH.cfg.ac and CH.cfg.every > 0) and (os.time() - CH.cfg.every) or nil
						local f2 = {}
						for _, m in ipairs(arr) do
							if not CH.isBlocked(m.u, m.i) and not (cut and (tonumber(m.t) or os.time()) < cut) then f2[#f2 + 1] = m end
						end
						arr = f2
						local own = 0
						for i2 = #arr, 1, -1 do
							if arr[i2].u == CH.user then arr[i2].nOwn = own own = own + 1 end
						end
					end
					if mode == "global" then scanGlobal(arr) layout() end
					local gate = "open"
					if mode == "dm" then
						local mine, theirs = false, false
						for _, m in ipairs(arr) do
							if m.u == CH.user then mine = true else theirs = true end
						end
						if theirs and not mine then
							local a, okA = cfb("GET", "chat/accept/" .. CH.user .. "/" .. peer)
							if not (okA and a == true) then gate = "ask" end
						else
							local b, okB = cfb("GET", "chat/accept/" .. peer .. "/" .. CH.user)
							if okB and b == false then gate = "declined" end
						end
						if CH.mode ~= mode or CH.peer ~= peer or not list.Parent then return end
						CH.gate, CH.gatePeer = gate, peer
					end
					local sig = mode .. (peer or "") .. #arr .. (arr[#arr] and arr[#arr].id or "") .. gate
					if sig == CH.sig and not force then return end
					CH.sig = sig
					clearList()
					for i, m in ipairs(arr) do addMsg(m, i) end
					if #arr == 0 then
						local e = lab(list, mode == "global" and "No messages yet. Say hi!" or "No messages yet. Start the conversation.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 30))
						e.LayoutOrder = 1
					end
					if gate == "declined" then
						local e = lab(list, "@" .. (U.cleanName and U.cleanName(peer) or peer) .. " declined your chat request.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 30))
						e.LayoutOrder = 100000
					elseif gate == "ask" then
						local f = mk("Frame", { Size = UDim2.new(1, -6, 0, 66), BackgroundColor3 = SURF2, LayoutOrder = 100000 }, list)
						corner(f, 12)
						lab(f, "@" .. (U.cleanName and U.cleanName(peer) or peer) .. " wants to chat with you", 12, FONTB, TXT, UDim2.fromOffset(10, 6), UDim2.new(1, -20, 0, 18))
						for i, o in ipairs({ { "Accept", Color3.fromRGB(62, 224, 122) }, { "Reject", Color3.fromRGB(255, 200, 80) }, { "Block", Color3.fromRGB(255, 92, 92) } }) do
							local b = mk("TextButton", { Position = UDim2.new((i - 1) / 3, 8, 0, 30), Size = UDim2.new(1 / 3, -12, 0, 28), BackgroundColor3 = SURF, Text = o[1], Font = FONTB, TextSize = 11, TextColor3 = o[2], AutoButtonColor = false }, f)
							corner(b, 9)
							b.MouseButton1Click:Connect(function()
								click()
								local me = CH.user
								task.spawn(function()
									local _, ok = cfb("PUT", "chat/accept/" .. me .. "/" .. peer, nil, o[1] == "Accept")
									if not ok then U.note("Could not save, try again") return end
									if o[1] == "Accept" then
										CH.gate, CH.sig = "open", ""
										loadThread(true)
										return
									end
									if o[1] == "Block" then
										local uid = CH.rids[peer]
										for _, x in ipairs(arr) do if x.u == peer and x.i then uid = x.i end end
										CH.setBlock(peer, uid, true)
									end
									cfb("DELETE", "chat/inbox/" .. me .. "/" .. peer)
									CH.peer = nil
									setReply(nil)
									CH.showMode("private")
								end)
							end)
						end
					end
					toBottom()
					if mode == "dm" and arr[#arr] then
						CH.seen[peer] = math.max(CH.seen[peer] or 0, tonumber(arr[#arr].t) or 0)
						saveSoon()
					end
				end
				do
					local EMOJI, QUICK, normEmoji = __rvT1_1.emojiSet()
					state.gifFav = type(state.gifFav) == "table" and state.gifFav or {}
					-- hold a button for half a second (moving the finger, e.g. to scroll, cancels it)
					function CH.hold(btn, fn)
						local tok = 0
						local function press(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
						btn.InputBegan:Connect(function(i)
							if not press(i) then return end
							tok += 1
							local mine, from = tok, i.Position
							btn:SetAttribute("rvHeld", false)
							task.delay(0.45, function()
								if mine ~= tok or not btn.Parent then return end
								if (i.Position - from).Magnitude > 12 then return end
								btn:SetAttribute("rvHeld", true)
								fn()
							end)
						end)
						btn.InputEnded:Connect(function(i) if press(i) then tok += 1 end end)
					end
					function CH.isFav(link)
						for i, f in ipairs(state.gifFav) do if f.link == link then return true, i end end
						return false
					end
					function CH.favToggle(link, thumb)
						local has, i = CH.isFav(link)
						if has then
							table.remove(state.gifFav, i)
							U.note("Removed from favorite GIFs")
						else
							table.insert(state.gifFav, 1, { link = link, thumb = thumb })
							while #state.gifFav > 30 do table.remove(state.gifFav) end
							U.note("Added to favorite GIFs")
						end
						saveSoon()
						return not has
					end
					-- ---- rooms ----
					local function room()
						if CH.mode == "global" then return "global" end
						if CH.mode == "dm" and CH.peer then return "dm_" .. dmKey(CH.user, CH.peer) end
						return nil
					end
					CH.reacts, CH.chips = {}, {}
					-- ---- reactions ----
					function CH.paintReacts(id)
						local r, holder = room(), CH.chips[id]
						if not (r and holder and holder.Parent) then return end
						for _, c in ipairs(holder:GetChildren()) do if c:IsA("GuiButton") then c:Destroy() end end
						local counts, order, mine = {}, {}, nil
						for who, v in pairs((CH.reacts[r] or {})[id] or {}) do
							local e = normEmoji(v)
							if e then
								if not counts[e] then order[#order + 1] = e end
								counts[e] = (counts[e] or 0) + 1
								if who == CH.user then mine = e end
							end
						end
						table.sort(order, function(a, b) if counts[a] ~= counts[b] then return counts[a] > counts[b] end return a < b end)
						local function chip(text, w, at, on, fn)
							local b = raw("TextButton", { Size = UDim2.fromOffset(w, 22), BackgroundColor3 = on and Color3.fromRGB(36, 92, 110) or SURF2, Text = text, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = at }, holder)
							raw("UICorner", { CornerRadius = UDim.new(0, 11) }, b)
							b.MouseButton1Click:Connect(function() click() fn() end)
							return b
						end
						if #order > 0 then
							local add = chip("\u{1F642}+", 34, 0, false, function() CH.picker(id) end)
							if U.artIcon(add, "smile-plus", 16, TXT) then add.Text = "" end
							for i = 1, math.min(3, #order) do
								local e = order[i]
								chip(e .. " " .. counts[e], 42, i, mine == e, function() CH.react(id, e) end)
							end
							if #order > 3 then chip("+" .. (#order - 3), 34, 9, false, function() CH.reactList(id) end) end
						end
						holder.Visible = #order > 0
					end
					function CH.react(id, n)
						local r = room()
						if not (r and CH.user) then return end
						CH.reacts[r] = CH.reacts[r] or {}
						CH.reacts[r][id] = CH.reacts[r][id] or {}
						local set = CH.reacts[r][id]
						local path = "chat/react/" .. r .. "/" .. id .. "/" .. CH.user
						local off = normEmoji(set[CH.user]) == n
						set[CH.user] = (not off) and n or nil
						CH.reactAt = os.clock()
						CH.paintReacts(id)
						task.spawn(function()
							local _, ok
							if off then _, ok = cfb("DELETE", path) else _, ok = cfb("PUT", path, nil, n) end
							if not ok then U.note("Could not save the reaction") end
						end)
					end
					local bar
					local function sheet(w, h)
						if bar then bar:Destroy() bar = nil end
						bar = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, Text = "", AutoButtonColor = false, ZIndex = 24 }, pg)
						local this = bar
						local function close() this:Destroy() if bar == this then bar = nil end end
						this.MouseButton1Click:Connect(close)
						local box = mk("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, ZIndex = 25 }, this)
						corner(box, 16)
						mk("UIStroke", { Color = CYAN, Transparency = 0.5, Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, box)
						return box, close
					end
					function CH.picker(id)
						if not (room() and id) then return end
						local box, close = sheet(250, 228)
						local find = mk("TextBox", { Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 28), BackgroundColor3 = SURF2, Text = "", PlaceholderText = "Search emoji (love, ketawa, fire)", PlaceholderColor3 = DIM, TextColor3 = TXT, Font = FONT, TextSize = 12, ClearTextOnFocus = false, ZIndex = 26 }, box)
						corner(find, 9)
						local grid = mk("ScrollingFrame", { Position = UDim2.fromOffset(10, 46), Size = UDim2.new(1, -20, 1, -54), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), ZIndex = 26 }, box)
						mk("UIGridLayout", { CellSize = UDim2.fromOffset(34, 34), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
						local cells = {}
						for i, x in ipairs(EMOJI) do
							local b = raw("TextButton", { LayoutOrder = i, BackgroundTransparency = 1, Text = x[1], Font = FONT, TextSize = 21, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 27 }, grid)
							b.MouseButton1Click:Connect(function() click() close() CH.react(id, x[1]) end)
							cells[i] = { b = b, k = x[2] }
						end
						local function filter()
							local q, shown = find.Text:lower(), 0
							for _, c in ipairs(cells) do
								local on = q == "" or c.k:find(q, 1, true) ~= nil
								c.b.Visible = on
								if on then shown += 1 end
							end
							grid.CanvasSize = UDim2.fromOffset(0, math.ceil(shown / 6) * 38)
							grid.CanvasPosition = Vector2.new(0, 0)
						end
						find:GetPropertyChangedSignal("Text"):Connect(filter)
						filter()
					end
					function CH.reactList(id)
						local r = room()
						if not r then return end
						local who, order = {}, {}
						for name, v in pairs((CH.reacts[r] or {})[id] or {}) do
							local e = normEmoji(v)
							if e then
								if not who[e] then who[e] = {} order[#order + 1] = e end
								table.insert(who[e], "@" .. (U.cleanName and U.cleanName(name) or name))
							end
						end
						if #order == 0 then return end
						table.sort(order, function(a, b) if #who[a] ~= #who[b] then return #who[a] > #who[b] end return a < b end)
						local box, close = sheet(240, math.min(228, 46 + #order * 36))
						local title = lab(box, "Reactions", 13, FONTK, TXT, UDim2.fromOffset(12, 8), UDim2.new(1, -24, 0, 20))
						title.ZIndex = 26
						local sf = mk("ScrollingFrame", { Position = UDim2.fromOffset(8, 34), Size = UDim2.new(1, -16, 1, -42), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.fromOffset(0, #order * 36), ZIndex = 26 }, box)
						mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
						for i, e in ipairs(order) do
							local b = raw("TextButton", { LayoutOrder = i, Size = UDim2.new(1, -4, 0, 32), BackgroundColor3 = SURF2, Text = "  " .. e .. "  " .. #who[e] .. "   " .. table.concat(who[e], ", "), Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = false, ZIndex = 27 }, sf)
							raw("UICorner", { CornerRadius = UDim.new(0, 9) }, b)
							b.MouseButton1Click:Connect(function() click() close() CH.react(id, e) end)
						end
					end
					function CH.reactBar(m)
						local r = room()
						if not (r and m.id) then return end
						local box, close = sheet(20, 46)
						local function quick(text, i, size, fn)
							local b = raw("TextButton", { Position = UDim2.fromOffset(6 + i * 36, 5), Size = UDim2.fromOffset(34, 36), BackgroundTransparency = 1, Text = text, Font = FONT, TextSize = size, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 26 }, box)
							b.MouseButton1Click:Connect(function() click() close() fn() end)
							return b
						end
						local add = quick("\u{1F642}+", 0, 17, function() CH.picker(m.id) end)
						if U.artIcon(add, "smile-plus", 22, TXT) then add.Text = "" end
						for i, e in ipairs(QUICK) do quick(e, i, 21, function() CH.react(m.id, e) end) end
						TweenService:Create(box, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset((#QUICK + 1) * 36 + 10, 46) }):Play()
					end
					-- ---- typing ----
					local typingL = raw("TextLabel", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 4, 1, -36), Size = UDim2.new(1, -8, 0, 14), BackgroundTransparency = 1, Text = "", Font = FONT, TextSize = 10, TextColor3 = CYAN, TextXAlignment = Enum.TextXAlignment.Left, Visible = false }, mainF)
					CH.typeL = typingL
					local sentRoom, sentAt = nil, 0
					local function stopTyping()
						if sentRoom and CH.user then
							local path = "chat/typing/" .. sentRoom .. "/" .. CH.user
							sentRoom = nil
							task.spawn(function() cfb("DELETE", path) end)
						end
					end
					CH.stopTyping = stopTyping
					inBox:GetPropertyChangedSignal("Text"):Connect(function()
						local r = room()
						if inBox.Text == "" or not r or not CH.user then stopTyping() return end
						if sentRoom == r and os.clock() - sentAt < 3 then return end
						if sentRoom and sentRoom ~= r then stopTyping() end
						sentRoom, sentAt = r, os.clock()
						local path = "chat/typing/" .. r .. "/" .. CH.user
						task.spawn(function() cfb("PUT", path, nil, { t = os.time() }) end)
					end)
					local function setTyping(n)
						local id = false
						pcall(function() id = tostring(__rvT1_1.detectLang()):sub(1, 2) == "id" end)
						local text = ""
						if n > 0 then
							if id then text = n .. " orang sedang mengetik"
							else text = n == 1 and "1 person is typing" or (n .. " people are typing") end
							text = text .. string.rep(".", 1 + os.time() % 3)
						end
						typingL.Text = text
						if typingL.Visible ~= (n > 0) then
							typingL.Visible = n > 0
							CH.relayout()
						end
					end
					function CH.pollLive()
						local r = room()
						if not (r and CH.user) then setTyping(0) return end
						local d, ok = cfb("GET", "chat/typing/" .. r)
						if room() ~= r then return end
						local n, now = 0, os.time()
						if ok and type(d) == "table" then
							for who, v in pairs(d) do
								if who ~= CH.user and type(v) == "table" and math.abs(now - (tonumber(v.t) or 0)) <= 8 and not CH.isBlocked(who) then n += 1 end
							end
						end
						typingL.Position = UDim2.new(0, 4, 1, -(36 + (CH.replyTo and 28 or 0) + (CH.attach and 72 or 0)))
						setTyping(n)
						-- reactions every other round; skip right after my own tap so it does not flicker back
						CH.round = (CH.round or 0) + 1
						if CH.round % 2 == 0 and os.clock() - (CH.reactAt or -9) > 3 then
							local x, okx = cfb("GET", "chat/react/" .. r, "?orderBy=%22%24key%22&limitToLast=40")
							if okx and room() == r then
								CH.reacts[r] = type(x) == "table" and x or {}
								for id in pairs(CH.chips) do CH.paintReacts(id) end
							end
						end
					end
					task.spawn(function()
						while alive() do
							local vis = U.chatOpen or (pg.Visible and pageTools and pageTools.Visible)
							if vis and CH.user then pcall(CH.pollLive) else setTyping(0) end
							task.wait(2.5)
						end
					end)
				end
				state.chatNotes = type(state.chatNotes) == "table" and state.chatNotes or {}
				function CH.openNotes()
					if not CH.user then U.note("Log in to Chat first") return end
					CH.peer = nil
					setReply(nil)
					peerL.Text = "Private note (You)"
					CH.showMode("note")
				end
				local function noteRow()
					local row = mk("TextButton", { Size = UDim2.new(1, -6, 0, 48), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = 0 }, list)
					corner(row, 10)
					mk("UIStroke", { Color = CYAN, Transparency = 0.65, Thickness = 1 }, row)
					local av = mk("ImageLabel", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "" }, row)
					corner(av, 16)
					headshot(av, player.UserId)
					local last = state.chatNotes[#state.chatNotes]
					raw("TextLabel", { Position = UDim2.fromOffset(48, 6), Size = UDim2.new(1, -58, 0, 18), BackgroundTransparency = 1, Text = "Private note (You)", Font = FONTB, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT }, row)
					raw("TextLabel", { Position = UDim2.fromOffset(48, 25), Size = UDim2.new(1, -58, 0, 16), BackgroundTransparency = 1, Text = last and tostring(last.m) or "Only on this device. Save links, GIFs and reminders.", Font = FONT, TextSize = 11, TextColor3 = DIM, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd }, row)
					row.MouseButton1Click:Connect(function() click() CH.openNotes() end)
				end
				CH.noteRow = noteRow
				local function showNotes()
					clearList()
					for i, m in ipairs(state.chatNotes) do addMsg(m, m.pin and (i - 1000) or i) end
					if #state.chatNotes == 0 then
						local e = lab(list, "Nothing saved yet. Type below; only you can see it. Hold a note to pin it.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 30))
						e.LayoutOrder = 1
					end
					toBottom()
				end
				CH.showNotes = showNotes
				local function pollInbox(render)
					if not CH.user then return end
					local d, ok = cfb("GET", "chat/inbox/" .. CH.user)
					if not ok or type(d) ~= "table" then return end
					local arr, unread = {}, 0
					for peer, e in pairs(d) do
						if type(e) == "table" and e.t and not CH.isBlocked(peer, e.pi) then
							e.peer = peer
							arr[#arr + 1] = e
							local isUn = e.f ~= CH.user and tonumber(e.t) > (CH.seen[peer] or 0) and not (CH.mode == "dm" and CH.peer == peer)
							e.un = isUn
							if isUn then
								unread = unread + 1
								if not CH.first and (CH.notified[peer] or 0) < tonumber(e.t) then addNotif("dm", peer, e.l or "", e.t) end
							end
							CH.notified[peer] = math.max(CH.notified[peer] or 0, tonumber(e.t) or 0)
						end
					end
					if CH.first then
						CH.first = false
						if unread > 0 then U.note("You have " .. unread .. " unread chat" .. (unread > 1 and "s" or "")) end
					end
					CH.unread = unread
					table.sort(arr, function(a, b) return tonumber(a.t) > tonumber(b.t) end)
					layout()
					if render and CH.mode == "private" then
						clearList()
						noteRow()
						if #arr == 0 then
							local e = lab(list, "No private chats yet. Type a chat username above, tap a profile picture in Global, or use the DM badge on a player list.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 44))
							e.LayoutOrder = 1
							e.TextWrapped = true
						end
						for i, e in ipairs(arr) do
							local row = mk("TextButton", { Size = UDim2.new(1, -6, 0, 48), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = i }, list)
							corner(row, 10)
							local av = mk("ImageLabel", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = SURF2, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(tonumber(e.pi) or 1) .. "&w=150&h=150" }, row)
							corner(av, 16)
							raw("TextLabel", { Position = UDim2.fromOffset(48, 6), Size = UDim2.new(1, -110, 0, 18), BackgroundTransparency = 1, Text = "@" .. (U.cleanName and U.cleanName(e.peer) or e.peer), Font = FONTB, TextSize = 13, TextColor3 = TXT, TextXAlignment = LEFT }, row)
							raw("TextLabel", { Position = UDim2.fromOffset(48, 25), Size = UDim2.new(1, -110, 0, 16), BackgroundTransparency = 1, Text = (e.f == CH.user and "You: " or "") .. (CH.maskText and CH.maskText(tostring(e.l or "")) or tostring(e.l or "")), Font = FONT, TextSize = 11, TextColor3 = DIM, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd }, row)
							raw("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(46, 14), BackgroundTransparency = 1, Text = os.date("%H:%M", tonumber(e.t) or 0), Font = FONT, TextSize = 10, TextColor3 = DIM, TextXAlignment = RIGHT }, row)
							if e.un then
								local dot = raw("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 28), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = CYAN, BorderSizePixel = 0 }, row)
								raw("UICorner", { CornerRadius = UDim.new(0, 5) }, dot)
							end
							row.MouseButton1Click:Connect(function() click() openDM(e.peer, tonumber(e.pi)) end)
						end
					end
				end
				local function showMode(m)
					CH.mode = m
					CH.sig = ""
					layout()
					clearList()
					if m == "note" then showNotes()
					elseif m == "private" then noteRow() task.spawn(pollInbox, true)
					elseif m == "notif" then
						for _, x in ipairs(CH.notifs) do x.un = false end
						saveSoon()
						layout()
						if #CH.notifs == 0 then
							local e = lab(list, "No notifications yet. You'll see new private messages, replies and @mentions here.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 44))
							e.LayoutOrder = 1
							e.TextWrapped = true
						end
						for i, x in ipairs(CH.notifs) do
							local row = mk("TextButton", { Size = UDim2.new(1, -6, 0, 46), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = i }, list)
							corner(row, 10)
							local title = (x.k == "mod") and ("AutoMod: @" .. tostring(x.p) .. " said a rude word") or (x.k == "annr") and ("@" .. tostring(x.p) .. " replied to your announcement") or (x.k == "dm") and ("Message from @" .. tostring(x.p)) or (x.k == "reply" and ("@" .. tostring(x.p) .. " replied to you in Global") or ("@" .. tostring(x.p) .. " mentioned you in Global"))
							raw("TextLabel", { Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -70, 0, 18), BackgroundTransparency = 1, Text = U.cleanWords and U.cleanWords(title) or title, Font = FONTB, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd }, row)
							raw("TextLabel", { Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -70, 0, 16), BackgroundTransparency = 1, Text = CH.maskText and CH.maskText(tostring(x.x)) or tostring(x.x), Font = FONT, TextSize = 11, TextColor3 = DIM, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd }, row)
							raw("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(46, 14), BackgroundTransparency = 1, Text = os.date("%H:%M", x.t), Font = FONT, TextSize = 10, TextColor3 = DIM, TextXAlignment = RIGHT }, row)
							row.MouseButton1Click:Connect(function()
								click()
								if x.k == "dm" and x.p then openDM(x.p, nil) else CH.peer = nil setReply(nil) showMode("global") end
							end)
						end
					else task.spawn(loadThread, true) end
				end
				CH.showMode = showMode
				function openDM(peer, rid)
					peer = tostring(peer):lower()
					if not CH.user then return end
					if peer == CH.user then U.note("That's you") return end
					task.spawn(function()
						local d, ok = cfb("GET", "chat/users/" .. peer)
						if not ok then U.note("Can't reach the chat server") return end
						if type(d) ~= "table" or not d.h then U.note("No chat account named @" .. peer) return end
						CH.rids[peer] = tonumber(d.r) or rid
						CH.peer = peer
						peerL.Text = "@" .. (U.cleanName and U.cleanName(peer) or peer)
						setReply(nil)
						if U.openChat then U.openChat() end
						showMode("dm")
					end)
				end
				gB.MouseButton1Click:Connect(function() click() CH.peer = nil setReply(nil) showMode("global") end)
				iB.MouseButton1Click:Connect(function() click() CH.peer = nil setReply(nil) showMode("private") end)
				nB.MouseButton1Click:Connect(function() click() CH.peer = nil setReply(nil) showMode("notif") end)
				backB.MouseButton1Click:Connect(function() click() CH.peer = nil setReply(nil) showMode("private") end)
				local function goAdd()
					local nm = addBox.Text:lower():gsub("%s+", ""):gsub("^@", "")
					if nm == "" then return end
					addBox.Text = ""
					openDM(nm, nil)
				end
				addGo.MouseButton1Click:Connect(function() click() goAdd() end)
				addBox.FocusLost:Connect(function(enter) if enter then goAdd() end end)

				local attPop
				local function klipyPicker()
					local pop = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -40), Size = UDim2.new(1, 0, 0, 240), BackgroundColor3 = SURF2, ZIndex = 30 }, mainF)
					attPop = pop
					corner(pop, 14)
					local sb = mk("TextBox", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -86, 0, 30), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search GIFs", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = LEFT, BorderSizePixel = 0, ZIndex = 31 }, pop)
					corner(sb, 9)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, sb)
					local x = mk("TextButton", { Position = UDim2.new(1, -72, 0, 8), Size = UDim2.fromOffset(64, 30), BackgroundColor3 = SURF, Text = "Close", Font = FONTB, TextSize = 11, TextColor3 = TXT, ZIndex = 31 }, pop)
					corner(x, 9)
					x.MouseButton1Click:Connect(function() click() pop:Destroy() if attPop == pop then attPop = nil end end)
					sb.Size = UDim2.new(1, -164, 0, 30)
					local favB = mk("TextButton", { Position = UDim2.new(1, -150, 0, 8), Size = UDim2.fromOffset(72, 30), BackgroundColor3 = SURF, Text = "Favorites", Font = FONTB, TextSize = 11, TextColor3 = Color3.fromRGB(255, 205, 110), ZIndex = 31 }, pop)
					corner(favB, 9)
					local favOnly = false
					local note = lab(pop, "Loading...", 10, FONT, DIM, UDim2.fromOffset(10, 41), UDim2.new(1, -20, 0, 14))
					note.ZIndex = 31
					local sc = mk("ScrollingFrame", { Position = UDim2.fromOffset(8, 58), Size = UDim2.new(1, -16, 1, -66), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Active = true, ZIndex = 31 }, pop)
					local grid = raw("UIGridLayout", { CellSize = UDim2.new(0.333, -5, 0, 78), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
					-- AutomaticCanvasSize is wrong inside a scaled window, so the canvas is sized by hand
					local function canvas()
						local k = sb.AbsoluteSize.Y / 30
						if k <= 0 then k = 1 end
						sc.CanvasSize = UDim2.fromOffset(0, math.ceil(grid.AbsoluteContentSize.Y / k) + 8)
					end
					grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(canvas)
					local tok, page, cur, count, seen, busyMore, ended = 0, 1, "", 0, {}, false, false
					local more
					local function cell(f)
						if seen[f.link] then return false end
						seen[f.link] = true
						count += 1
						local gca = getcustomasset or getsynasset
						local b = mk("ImageButton", { BackgroundColor3 = SURF, Image = "", ScaleType = Enum.ScaleType.Crop, LayoutOrder = count, ZIndex = 32 }, sc)
						corner(b, 10)
						b.ClipsDescendants = true
						local star = mk("UIStroke", { Color = Color3.fromRGB(255, 205, 110), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = CH.isFav(f.link) }, b)
						CH.hold(b, function() star.Enabled = CH.favToggle(f.link, f.thumb) end)
						b.MouseButton1Click:Connect(function()
							if b:GetAttribute("rvHeld") then b:SetAttribute("rvHeld", false) return end
							click()
							local old = CH.attach
							CH.attach = { k = "gif", v = f.link, au = old and (old.k == "audio" and old.v or old.au) or nil }
							pop:Destroy()
							if attPop == pop then attPop = nil end
							CH.attachL.Text = "GIF attached - press SEND"
						end)
						-- the grid shows still thumbnails; decoding every GIF here made everything slow
						local saved
						pcall(function()
							if f.thumb and gca then
								local jpg, png = U.gifThumbPath(f.thumb), U.gifThumbPath(f.thumb, true)
								saved = (isfile(jpg) and gca(jpg)) or (isfile(png) and gca(png)) or nil
							end
						end)
						if saved then
							b.Image = saved
						elseif f.thumb and writefile and gca then
							task.spawn(function()
								pcall(function()
									local data = __rvT1_1.TRfetch(f.thumb)
									local png = data and data:sub(1, 4) == "\137PNG"
									if not (data and (png or data:sub(1, 3) == "\255\216\255") and b.Parent) then return end
									if makefolder and isfolder and not isfolder("RenVersal") then makefolder("RenVersal") end
									local path = "RenVersal/klipy_" .. f.thumb:gsub("[^%w]", ""):sub(-40) .. (png and ".png" or ".jpg")
									writefile(path, data)
									b.Image = gca(path)
								end)
							end)
						elseif U.gifShow and U.gifTrusted(f.link) then
							U.gifShow(b, f.link)
						end
						return true
					end
					local function loadMore()
						if busyMore or ended or not pop.Parent then return end
						busyMore = true
						local mine = tok
						if more then more.Text = "Loading..." end
						task.spawn(function()
							local nextPage, list = page + 1, nil
							pcall(function() list = U.klipy(cur, nextPage) end)
							if mine ~= tok or not pop.Parent then return end
							local added = 0
							if list then
								page = nextPage
								for _, f in ipairs(list) do if cell(f) then added += 1 end end
								ended = added == 0
							end
							if more then
								more.Text = ended and "No more" or (list and "More GIFs" or "Retry")
							end
							busyMore = false
							canvas()
						end)
					end
					sc:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
						if count > 0 and sc.CanvasPosition.Y + sc.AbsoluteWindowSize.Y >= sc.AbsoluteCanvasSize.Y - 60 then loadMore() end
					end)
					local function find(text)
						tok += 1
						local mine = tok
						task.spawn(function()
							note.Text = "Loading..."
							local list, why
							local ok, err = true, nil
							if text == "" and U.gifHome and os.clock() - (U.gifHomeAt or 0) < 1800 then
								list = U.gifHome
							else
								ok, err = pcall(function() list, why = U.gifSearch(text) end)
							end
							if mine ~= tok or not pop.Parent then return end
							if favOnly then return end
							if not ok or not list then note.Text = tostring(why or err):sub(1, 90) return end
							for _, c in ipairs(sc:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
							page, cur, count, seen, busyMore, ended = 1, text, 0, {}, false, false
							sc.CanvasPosition = Vector2.new(0, 0)
							note.Text = #list == 0 and "No GIFs found" or "Tap to attach, hold to save. Scroll for more."
							for _, f in ipairs(list) do cell(f) end
							more = nil
							if #list > 0 then
								more = mk("TextButton", { BackgroundColor3 = SURF, Text = "More GIFs", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 100000, ZIndex = 32 }, sc)
								corner(more, 10)
								more.MouseButton1Click:Connect(function() click() loadMore() end)
							end
							canvas()
						end)
					end
					local function showFavs()
						tok += 1
						for _, c in ipairs(sc:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
						count, seen, busyMore, ended, more = 0, {}, false, true, nil
						sc.CanvasPosition = Vector2.new(0, 0)
						local favs = state.gifFav or {}
						note.Text = #favs == 0 and "No favorites yet. Hold any GIF to save it." or "Tap to attach, hold to remove."
						for _, f in ipairs(favs) do cell({ link = f.link, thumb = f.thumb }) end
						canvas()
					end
					favB.MouseButton1Click:Connect(function()
						click()
						favOnly = not favOnly
						favB.Text = favOnly and "All GIFs" or "Favorites"
						if favOnly then showFavs() else find((sb.Text:gsub("^%s+", ""):gsub("%s+$", ""))) end
					end)
					sb.FocusLost:Connect(function(enter)
						if not enter then return end
						favOnly, favB.Text = false, "Favorites"
						find((sb.Text:gsub("^%s+", ""):gsub("%s+$", "")))
					end)
					find("")
				end
				local function soundPicker()
					local pop = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -40), Size = UDim2.new(1, 0, 0, 266), BackgroundColor3 = SURF2, ZIndex = 30 }, mainF)
					attPop = pop
					corner(pop, 14)
					local sb = mk("TextBox", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -86, 0, 30), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search sounds", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, ZIndex = 31 }, pop)
					corner(sb, 9)
					local x = mk("TextButton", { Position = UDim2.new(1, -72, 0, 8), Size = UDim2.fromOffset(64, 30), BackgroundColor3 = SURF, Text = "Close", Font = FONTB, TextSize = 11, TextColor3 = TXT, ZIndex = 31 }, pop)
					corner(x, 9)
					x.MouseButton1Click:Connect(function() click() pop:Destroy() if attPop == pop then attPop = nil end end)
					local note = lab(pop, "Loading...", 10, FONT, DIM, UDim2.fromOffset(10, 68), UDim2.new(1, -20, 0, 14))
					note.ZIndex = 31
					local sc = mk("ScrollingFrame", { Position = UDim2.fromOffset(8, 84), Size = UDim2.new(1, -16, 1, -92), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 31 }, pop)
					raw("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
					local tok = 0
					local only, find = "All", nil
					local chips = {}
					for n, name in ipairs({ "All", "MyInstants", "Tuna" }) do
						local c = mk("TextButton", { Position = UDim2.fromOffset(8 + (n - 1) * 86, 42), Size = UDim2.fromOffset(80, 22), BackgroundColor3 = name == only and TXT or SURF, Text = name, Font = FONTB, TextSize = 10, TextColor3 = name == only and INK or DIM, AutoButtonColor = false, ZIndex = 31 }, pop)
						corner(c, 11)
						chips[name] = c
						c.MouseButton1Click:Connect(function()
							click()
							only = name
							for k2, b2 in pairs(chips) do b2.BackgroundColor3, b2.TextColor3 = k2 == only and TXT or SURF, k2 == only and INK or DIM end
							find((sb.Text:gsub("^%s+", ""):gsub("%s+$", "")))
						end)
					end
					function find(text)
						tok += 1
						local mine = tok
						task.spawn(function()
							note.Text = "Loading..."
							local list, why = U.soundSearch(text, only)
							if mine ~= tok or not pop.Parent then return end
							if not list then note.Text = tostring(why):sub(1, 90) return end
							for _, c in ipairs(sc:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
							note.Text = #list == 0 and "No sounds found" or "Tap a name to attach, Play to listen first"
							for k, f in ipairs(list) do
								if k > 30 then break end
								local r = mk("Frame", { Size = UDim2.new(1, -4, 0, 30), BackgroundColor3 = SURF, LayoutOrder = k, ZIndex = 32 }, sc)
								corner(r, 8)
								local pick = mk("TextButton", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -70, 1, 0), BackgroundTransparency = 1, Text = f.title .. " - " .. f.from, Font = FONT, TextSize = 11, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 33 }, r)
								local hear = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(52, 22), BackgroundColor3 = SURF2, Text = "Play", Font = FONTB, TextSize = 10, TextColor3 = TXT, ZIndex = 33 }, r)
								corner(hear, 7)
								hear.MouseButton1Click:Connect(function() click() if U.chatAudio then U.chatAudio(f.url, hear) end end)
								pick.MouseButton1Click:Connect(function()
									click()
									local old = CH.attach
									if old and old.k == "gif" then
										old.au = f.url:sub(1, 300)
										CH.attachL.Text = "GIF + sound attached - press SEND"
									else
										CH.attach = { k = "audio", v = f.url:sub(1, 300) }
										CH.attachL.Text = "Audio attached - press SEND, or add a GIF too"
									end
									pop:Destroy()
									if attPop == pop then attPop = nil end
								end)
							end
						end)
					end
					sb.FocusLost:Connect(function(enter) if enter then find((sb.Text:gsub("^%s+", ""):gsub("%s+$", ""))) end end)
					find("")
				end
				attB.MouseButton1Click:Connect(function()
					click()
					if attPop then attPop:Destroy() attPop = nil return end
					attPop = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -40), Size = UDim2.new(1, 0, 0, 168), BackgroundColor3 = SURF2, ZIndex = 15 }, mainF)
					corner(attPop, 18)
					local tb = mk("TextBox", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 30), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Link or asset ID. Empty + GIF = search", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 11, TextColor3 = TXT, TextXAlignment = LEFT, ZIndex = 16 }, attPop)
					corner(tb, 8)
					mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, tb)
					local pv = mk("Frame", { Position = UDim2.fromOffset(8, 44), Size = UDim2.fromOffset(112, 62), BackgroundColor3 = SURF, BorderSizePixel = 0, ZIndex = 16 }, attPop)
					corner(pv, 18)
					local pvI = mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Image = "", ZIndex = 17 }, pv)
					raw("UICorner", { CornerRadius = UDim.new(0, 18) }, pvI)
					local pvT = lab(attPop, "Preview shows here. Tap GIF with an empty box to search GIFs.", 10, FONT, DIM, UDim2.fromOffset(128, 44), UDim2.new(1, -136, 0, 62))
					pvT.TextWrapped, pvT.TextYAlignment, pvT.ZIndex = true, Enum.TextYAlignment.Top, 16
					local pvTok, deb = 0, 0
					local function pvUpdate()
						pvTok = pvTok + 1
						local my = pvTok
						local v = tb.Text:gsub("^%s+", ""):gsub("%s+$", "")
						pvI.Image = ""
						if v == "" then pvT.Text = "Preview shows here. Tap GIF with an empty box to search GIFs." return end
						if v:lower():match("%.mp3") or v:lower():match("%.ogg") or v:lower():match("%.wav") then pvT.Text = "Audio link. Tap AUDIO; viewers press the card to play it." return end
						if v:lower():match("%.json") then pvT.Text = "Video manifest link. Tap ADD VIDEO; viewers press the card to play it." return end
						if v:lower():match("%.gif") then pvT.Text = "GIF link. Tap GIF to attach it." return end
						pvT.Text = "Loading preview..."
						imgSrc(v, function(a)
							if my ~= pvTok or not pvI.Parent then return end
							if not a then pvT.Text = "Can't load this image." return end
							local id = a:match("^rbxassetid://(%d+)$")
							if id and U.resolveImg then U.resolveImg(pvI, id, function() if my == pvTok then pvT.Text = "Can't load this image." end end) else pvI.Image = a end
							pvT.Text = "This is how it will look in chat. Tap ADD PHOTO."
						end)
					end
					tb:GetPropertyChangedSignal("Text"):Connect(function()
						deb = deb + 1
						local mm = deb
						task.delay(0.5, function() if mm == deb and pvI.Parent then pvUpdate() end end)
					end)
					local function put(kind)
						local v = tb.Text:gsub("^%s+", ""):gsub("%s+$", "")
						if kind == "gif" and v == "" and U.klipy then attPop:Destroy() attPop = nil return klipyPicker() end
						if kind == "gif" and not v:match("^https?://") then U.note("GIF needs a link (https://...)") return end
						if kind == "audio" and v == "" and U.soundSearch then attPop:Destroy() attPop = nil return soundPicker() end
						if kind == "audio" and not (v:match("^https?://") or v:match("^%d+$") or v:match("^rbxassetid://%d+$")) then U.note("Audio: an asset id or a link to an mp3") return end
						if kind == "video" and not v:match("^https?://") then U.note("Video: an mp4 link or a manifest .json link") return end
						local ext = v:lower():gsub("[?#].*$", ""):match("%.(%w+)$")
						if kind == "video" and (ext == "mp4" or ext == "webm" or ext == "mov" or v:find("youtube%.com/") or v:find("youtu%.be/")) then
							local srv = tostring(CONFIG.VIDEO_SERVER or ""):gsub("/+$", "")
							if srv == "" then U.note("Set CONFIG.VIDEO_SERVER to play mp4 links") return end
							U.note("Converting video...")
							attPop:Destroy() attPop = nil
							task.spawn(function()
								local body = __rvT1_1.TRfetch(srv .. "/convert?key=" .. HttpService:UrlEncode(tostring(CONFIG.VIDEO_KEY or "")) .. "&url=" .. HttpService:UrlEncode(v))
								local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
								if not (ok and type(d) == "table" and type(d.manifest) == "string") then U.note("Video conversion failed") return end
								CH.attach = { k = "video", v = d.manifest }
								CH.attachL.Text = "Video attached - press SEND"
							end)
							return
						end
						if kind == "photo" and not (v:match("^https?://") or v:match("^%d+$") or v:match("^rbxassetid://%d+$")) then U.note("Photo: asset ID or image link") return end
						if v == "" then return end
						local old = CH.attach
						if kind == "audio" and old and old.k == "gif" then
							old.au = v:sub(1, 300)
							CH.attachL.Text = "GIF + sound attached - press SEND"
							attPop:Destroy() attPop = nil
							return
						end
						CH.attach = { k = kind, v = v:sub(1, 300) }
						if kind == "gif" and old then CH.attach.au = old.k == "audio" and old.v or old.au end
						CH.attachL.Text = (kind == "photo" and "Photo" or (kind == "video" and "Video" or (kind == "audio" and "Audio" or "GIF"))) .. " attached - press SEND"
						attPop:Destroy() attPop = nil
					end
					for i2, k in ipairs({ "photo", "gif", "video", "audio" }) do
						local first = i2 == 1
						local b = mk("TextButton", { Position = UDim2.new((i2 - 1) / 4, first and 8 or 4, 0, 112), Size = UDim2.new(1 / 4, -6, 0, 50), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 16 }, attPop)
						U.art9(b, first and TXT or SURF, 18)
						local ink = first and INK or TXT
						local ic = U.artIcon(b, ({ "image", "image-play", "video", "music" })[i2], 20, ink, UDim2.new(0.5, 0, 0, 18))
						mk("TextLabel", { Position = UDim2.fromOffset(0, ic and 31 or 16), Size = UDim2.new(1, 0, 0, ic and 14 or 18), BackgroundTransparency = 1, Text = ({ "PHOTO", "GIF", "VIDEO", "AUDIO" })[i2], Font = FONTB, TextSize = 9, TextColor3 = ink, ZIndex = 17 }, b)
						b.MouseButton1Click:Connect(function() click() put(k) end)
					end
				end)
				local lastSend = 0
				local function send()
					local text = inBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
					if (text == "" and not CH.attach) or not CH.user then return end
					if os.clock() - lastSend < 1.1 then U.note("Slow down a little") return end
					lastSend = os.clock()
					local linkGif, linkAu
					if text:find("^https://") then
						local rest = 0
						for word in text:gmatch("%S+") do
							local bare = word:lower():gsub("[?#].*$", "")
							if word:find("^https://") and #word <= 300 and (bare:find("%.gif$") or bare:find("tenor%.com/view/")) and not linkGif then linkGif = word
							elseif word:find("^https://") and #word <= 300 and (bare:find("%.mp3$") or bare:find("%.ogg$") or bare:find("%.wav$")) and not linkAu then linkAu = word
							else rest += 1 end
						end
						if rest > 0 then linkGif, linkAu = nil, nil end
					end
					if CH.stopTyping then CH.stopTyping() end
					if linkGif and not CH.attach then CH.attach = { k = "gif", v = linkGif, au = linkAu } text = "" end
					text = text:sub(1, 200)
					local note = CH.mode == "note"
					if not note and CH.cfg.bot and CH.hasBad and CONFIG.CREATORS[player.UserId] ~= true and CH.hasBad(text) then U.note("AutoMod blocked your message") return end
					if not note and CH.filterOn and CH.filterOn() and CH.hasBad(text) then text = CH.maskText(text) U.note("Rude words were hidden") end
					inBox.Text = ""
					local pf0 = state.chatProf or {}
					local rec = { u = CH.user, i = player.UserId, m = text, t = os.time(), dn = pf0.dn, av = (pf0.av ~= "" and pf0.av or nil), sk = pf0.sk and true or nil }
					if CH.attach then
						if CH.attach.k == "photo" then rec.ph = CH.attach.v elseif CH.attach.k == "video" then rec.vd = CH.attach.v elseif CH.attach.k == "audio" then rec.au = CH.attach.v else rec.gf = CH.attach.v rec.au = CH.attach.au end
						if text == "" then rec.m = CH.attach.k == "photo" and "[photo]" or (CH.attach.k == "video" and "[video]" or (CH.attach.k == "audio" and "[audio]" or "[GIF]")) end
						if rec.gf then flyGif(rec.gf) end
						CH.attach = nil
						if CH.attachL then CH.attachL.Text = "" end
					end
					if CH.replyTo then rec.r = { n = CH.replyTo.n, m = CH.replyTo.m } end
					local mode, peer = CH.mode, CH.peer
					if mode == "note" then
						rec.id = tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999))
						table.insert(state.chatNotes, rec)
						while #state.chatNotes > 100 do
							local drop = 1
							for i, v in ipairs(state.chatNotes) do if not v.pin then drop = i break end end
							table.remove(state.chatNotes, drop)
						end
						saveSoon()
						setReply(nil)
						showNotes()
						return
					end
					if mode == "dm" and (CH.gatePeer ~= peer or CH.gate ~= "open") then
						inBox.Text = text
						CH.attach = rec.ph and { k = "photo", v = rec.ph } or rec.vd and { k = "video", v = rec.vd } or rec.gf and { k = "gif", v = rec.gf, au = rec.au } or rec.au and { k = "audio", v = rec.au } or nil
						lastSend = 0
						U.note(CH.gatePeer ~= peer and "Chat is still loading, try again" or CH.gate == "ask" and "Accept the request before replying" or ("@" .. tostring(peer) .. " declined your request"))
						return
					end
					setReply(nil)
					task.spawn(function()
						if mode == "global" then
							local gate = tostring(CONFIG.CHAT_URL or "")
							if gate == "" then
								cfb("POST", "chat/global", nil, rec)
							else
								local rq = httpReq()
								local ok, res
								if rq then ok, res = pcall(rq, { Url = gate, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = HttpService:JSONEncode(rec) }) end
								local code = ok and type(res) == "table" and tonumber(res.StatusCode or res.status_code) or nil
								if code == 422 then U.note("AutoMod blocked your message")
								elseif code ~= 200 then U.note("Chat server did not accept the message") end
							end
						elseif mode == "dm" and peer then
							cfb("POST", "chat/dm/" .. dmKey(CH.user, peer), nil, rec)
							-- writing to someone also accepts their messages
							cfb("PUT", "chat/accept/" .. CH.user .. "/" .. peer, nil, true)
							local now = os.time()
							cfb("PUT", "chat/inbox/" .. CH.user .. "/" .. peer, nil, { t = now, l = text:sub(1, 50), f = CH.user, pi = CH.rids[peer] or 1 })
							cfb("PUT", "chat/inbox/" .. peer .. "/" .. CH.user, nil, { t = now, l = text:sub(1, 50), f = CH.user, pi = player.UserId })
							CH.seen[peer] = now
						end
						loadThread(true)
					end)
				end
				sendB.MouseButton1Click:Connect(function() click() send() end)
				inBox.FocusLost:Connect(function(enter) if enter then send() end end)

				local function enterChat(u)
					CH.user = u
					CH.first = true
					CH.notified = {}
					authF.Visible = false
					mainF.Visible = true
					whoL.Text = "@" .. u
					setReply(nil)
					showMode("global")
					task.spawn(function()
						local d = cfb("GET", "chat/users/" .. u .. "/dev")
						local n = 0
						if type(d) == "table" then for _ in pairs(d) do n = n + 1 end end
						if n > 0 and whoL.Parent then whoL.Text = "@" .. u .. " \u{2022} " .. n .. (n == 1 and " device" or " devices") end
					end)
				end
				local function sanitize(n) return (tostring(n or ""):lower():gsub("[^a-z0-9_]", "")) end
				local function autoPass(u) return sha256("rv-auth:" .. deviceId() .. ":" .. u):sub(1, 40) end
				-- "free" = nobody has it, "mine" = this device made it, "taken" = someone else
				local function userState(u)
					local d, ok = cfb("GET", "chat/users/" .. u)
					if not ok then return "offline" end
					if type(d) == "table" and d.h ~= nil then
						return (sha256(tostring(d.s) .. autoPass(u)) == d.h) and "mine" or "taken", d
					end
					return "free"
				end
				local function saveProf(u, dn, av, sk)
					state.chatProf = { dn = dn, av = av, sk = sk and true or nil, bg = CH.bg }
					saveSoon()
					cfb("PUT", "chat/users/" .. u .. "/prof", nil, { dn = dn, av = av, sk = sk and true or nil, bg = CH.bg })
				end
				local function doAuth(skip)
					if CH.busy then return end
					if not CONFIG.PRESENCE_URL then aStat.Text = "Chat needs the presence database (CONFIG.PRESENCE_URL)." return end
					local u, dn, av
					if skip then
						u, dn, av = "renversal", "RenVersal", ""
					else
						dn = dBox.Text:gsub("^%s+", ""):gsub("%s+$", ""):sub(1, 24)
						u = sanitize(uBox.Text)
						if u == "" then u = sanitize(dn):sub(1, 16) end
						av = aBox.Text:gsub("^%s+", ""):gsub("%s+$", ""):sub(1, 300)
						if not validName(u) then aStat.Text = "Username: 3-16 characters, a-z 0-9 _ only." return end
						if dn == "" then dn = player.DisplayName end
						if U.cleanName then dn = U.cleanName(dn) end
					end
					CH.busy = true
					aStat.Text = "Working..."
					task.spawn(function()
						if CH.user and u == CH.user then
							saveProf(u, dn, av, skip)
							CH.busy = false aStat.Text = ""
							authF.Visible, mainF.Visible = false, true
							return
						end
						local st, d = userState(u)
						if st == "offline" then CH.busy = false aStat.Text = "Can't reach the chat server. Try again." return end
						if st == "taken" and skip then
							for _ = 1, 6 do
								local u2 = u:sub(1, 12) .. tostring(math.random(100, 999))
								local s2 = userState(u2)
								if s2 ~= "taken" and s2 ~= "offline" then u, st = u2, s2 break end
							end
						end
						if st == "taken" then CH.busy = false aStat.Text = "That username is taken. Try another one." return end
						if st == "free" then
							local salt = sha256(tostring(os.clock()) .. tostring(math.random(1, 1e9)) .. u):sub(1, 16)
							local _, ok2 = cfb("PUT", "chat/users/" .. u, nil, { h = sha256(salt .. autoPass(u)), s = salt, r = player.UserId, c = os.time() })
							if not ok2 then CH.busy = false aStat.Text = "Could not create the profile. Try again." return end
						end
						saveProf(u, dn, av, skip)
						bindDevice(u)
						CH.busy = false
						aStat.Text = ""
						enterChat(u)
					end)
				end
				mainBtn.MouseButton1Click:Connect(function() click() doAuth(false) end)
				skipBtn.MouseButton1Click:Connect(function()
					click()
					if CH.user then authF.Visible, mainF.Visible = false, true else doAuth(true) end
				end)
				outB.MouseButton1Click:Connect(function()
					click()
					local pf = state.chatProf or {}
					dBox.Text, uBox.Text, aBox.Text = tostring(pf.dn or ""), tostring(CH.user or ""), tostring(pf.av or "")
					skipBtn.Text = "Cancel"
					mainBtn.Text = "SAVE"
					aStat.Text = ""
					mainF.Visible, authF.Visible = false, true
				end)

				-- auto login: this device has logged in before (based on device id, not Roblox account)
				task.spawn(function()
					if not CONFIG.PRESENCE_URL then return end
					aStat.Text = "Checking this device..."
					CH.dev = deviceId()
					local d, ok = cfb("GET", "chat/devs/" .. CH.dev)
					if ok and type(d) == "table" and d.u then
						local rec = cfb("GET", "chat/users/" .. d.u .. "/dev/" .. CH.dev)
						if type(rec) == "table" and rec.t then
							bindDevice(d.u)
							aStat.Text = ""
							enterChat(d.u)
							return
						end
					end
					aStat.Text = ""
				end)

				-- polling
				task.spawn(function()
					local tick = 0
					while alive() do
						if CH.user then
							local vis = U.chatOpen or (pg.Visible and pageTools and pageTools.Visible)
							tick = tick + 1
							if vis and (CH.mode == "global" or CH.mode == "dm") then loadThread(false)
							elseif tick % 2 == 0 then
								-- latar belakang: cek balasan/sebutan di Global
								local d, ok = cfb("GET", "chat/global", "?orderBy=%22%24key%22&limitToLast=15")
								if ok then scanGlobal(sortedMsgs(d)) layout() end
							end
							if (vis and CH.mode == "private") or tick % 3 == 0 then pollInbox(vis and CH.mode == "private") end
						end
						task.wait(2.5)
					end
				end)

				function U.chatDMByRid(rid, display)
					rid = tonumber(rid)
					if not rid then return end
					if not CH.user then
						if U.openChat then U.openChat() end
						U.note("Log in to Chat first")
						return
					end
					task.spawn(function()
						local d, ok = cfb("GET", "chat/byRid/" .. rid)
						if not ok then U.note("Can't reach the chat server") return end
						if type(d) ~= "table" or not d.u then U.note((display and tostring(display) or "That player") .. " has no chat account yet") return end
						openDM(d.u, rid)
					end)
				end
				-- ===== 4.51: toasts (top centre), announcements, menu, delete, auto clear =====
				do
					local COL = { dm = Color3.fromRGB(70, 225, 255), global = Color3.fromRGB(255, 84, 96), ann = Color3.fromRGB(255, 200, 90) }
					local GOLD = COL.ann
					local tgui
					local function tg()
						if tgui and tgui.Parent then return tgui end
						tgui = tagged("ScreenGui")
						tgui.Name, tgui.ResetOnSpawn, tgui.IgnoreGuiInset, tgui.DisplayOrder = "rvChatToast", false, true, 2147482200
						tgui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
						local okp, par = pcall(function() return gethui() end)
						if not okp or typeof(par) ~= "Instance" then par = player:WaitForChild("PlayerGui") end
						tgui.Parent = par
						return tgui
					end
					local live = {}
					local function restack()
						local y = 12
						for _, c in ipairs(live) do
							local fresh = c:GetAttribute("fresh")
							c:SetAttribute("fresh", nil)
							local ti = fresh and TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.Out) or TweenInfo.new(0.25, Enum.EasingStyle.Quad)
							TweenService:Create(c, ti, { Position = UDim2.new(0.5, 0, 0, y) }):Play()
							y = y + c.Size.Y.Offset + 8
						end
					end
					local function sfx()
						if state.chatSnd == false then return end
						local s = Instance.new("Sound")
						s.SoundId, s.Volume = U.nsAsset or "rbxassetid://17208361335", 0.7
						s.Parent = tg()
						s:Play()
						game:GetService("Debris"):AddItem(s, 6)
					end
					local function postAnnReply(annId, text)
						local me = CH.user or player.Name
						local pf = state.chatProf or {}
						cfb("POST", "chat/annr", nil, { a = tostring(annId), u = me, i = player.UserId, dn = (pf.dn and pf.dn ~= "") and pf.dn or player.DisplayName, m = text:sub(1, 160), t = os.time() })
					end
					chatToast = function(kind, title, text, act)
						if not alive() then return end
						if U.cleanWords then title, text = U.cleanWords(title), CH.maskText(tostring(text)) end
						act = act or {}
						if kind == "ann" and U.annToast then return U.annToast(title, text, act) end
						if kind ~= "ann" then
							sfx()
							if U.chatBadge then pcall(U.chatBadge, badgeCount()) end
							return
						end
						local key = kind .. tostring(title) .. tostring(text)
						if CH.lastToast == key and os.clock() - (CH.lastToastT or 0) < 4 then return end
						CH.lastToast, CH.lastToastT = key, os.clock()
						sfx()
						local col = COL[kind] or COL.global
						local c = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -90), Size = UDim2.fromOffset(320, 66), BackgroundColor3 = Color3.fromRGB(13, 17, 27), BackgroundTransparency = 0.05, BorderSizePixel = 0 }, tg())
						corner(c, 14)
						mk("UIStroke", { Color = col, Thickness = 1.5, Transparency = 0.1 }, c)
						local tl = lab(c, tostring(title), 12, FONTK, col, UDim2.fromOffset(14, 6), UDim2.new(1, -52, 0, 16))
						tl.TextTruncate = Enum.TextTruncate.AtEnd
						local bl = lab(c, tostring(text), 12, FONT, Color3.fromRGB(235, 240, 250), UDim2.fromOffset(14, 23), UDim2.new(1, -26, 0, 16))
						bl.TextTruncate = Enum.TextTruncate.AtEnd
						local closed = false
						local function close()
							if closed then return end
							closed = true
							for i, v in ipairs(live) do if v == c then table.remove(live, i) break end end
							TweenService:Create(c, TweenInfo.new(0.22, Enum.EasingStyle.Quad), { Position = UDim2.new(0.5, 0, 0, -90) }):Play()
							task.delay(0.3, function() c:Destroy() end)
							restack()
						end
						local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 4), Size = UDim2.fromOffset(26, 20), BackgroundTransparency = 1, Text = "x", Font = FONTK, TextSize = 14, TextColor3 = DIM, AutoButtonColor = false }, c)
						xb.MouseButton1Click:Connect(close)
						local function chip(txt, x, w)
							local b = mk("TextButton", { Position = UDim2.fromOffset(x, 43), Size = UDim2.fromOffset(w, 18), BackgroundColor3 = col, BackgroundTransparency = 0.78, Text = txt, Font = FONTB, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false }, c)
							corner(b, 9)
							return b
						end
						local rb = chip("Reply", 14, 56)
						local editing = false
						rb.MouseButton1Click:Connect(function()
							click()
							if kind == "ann" then
								editing = true
								c.Size = UDim2.fromOffset(320, 100)
								rb.Visible = false
								local tb = mk("TextBox", { Position = UDim2.fromOffset(14, 44), Size = UDim2.new(1, -92, 0, 28), BackgroundColor3 = Color3.fromRGB(26, 32, 48), Text = "", PlaceholderText = "Reply to creator...", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left }, c)
								corner(tb, 8)
								mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, tb)
								local sb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 44), Size = UDim2.fromOffset(60, 28), BackgroundColor3 = col, Text = "Send", Font = FONTK, TextSize = 12, TextColor3 = Color3.fromRGB(20, 20, 20), AutoButtonColor = false }, c)
								corner(sb, 8)
								local function go()
									local v = tb.Text:gsub("^%s+", ""):gsub("%s+$", "")
									if v == "" then return end
									task.spawn(postAnnReply, act.id, v)
									tl.Text = "Reply sent"
									tb:Destroy() sb:Destroy()
									task.delay(1.2, close)
								end
								sb.MouseButton1Click:Connect(function() click() go() end)
								tb.FocusLost:Connect(function(enter) if enter then go() end end)
								pcall(function() tb:CaptureFocus() end)
							else
								close()
								if act.mode == "dm" and act.peer then openDM(act.peer, nil)
								else CH.peer = nil setReply(nil) showMode("global") if U.openChat then U.openChat() end end
								if U.openChat then U.openChat() end
							end
						end)
						table.insert(live, c)
						while #live > 3 do local o = table.remove(live, 1) o:Destroy() end
						restack()
						task.delay(kind == "ann" and 12 or 6, function() if not editing then close() end end)
					end
					U.chatToast = chatToast
					U.chatSeenAll = function()
						if CH.mode == "global" then CH.gNew = 0 end
						if U.chatBadge then pcall(U.chatBadge, badgeCount()) end
					end
					U.chatKill = function()
						pcall(function() if tgui then tgui:Destroy() end end)
						if U.tagKill then pcall(U.tagKill) end
					end

					-- announcements pinned above Global
					local gold = GOLD
					local function dotsPaint(idx)
						for i, d in ipairs(annDots:GetChildren()) do
							if d:IsA("Frame") then d.BackgroundColor3 = (d.LayoutOrder == idx) and Color3.new(1, 1, 1) or Color3.fromRGB(95, 100, 112) end
						end
					end
					annBox:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
						local i = math.floor(annBox.CanvasPosition.Y / 44 + 0.5) + 1
						if i ~= CH.annIdx then CH.annIdx = i dotsPaint(i) end
					end)
					annBox.InputChanged:Connect(function(inp)
						if inp.UserInputType == Enum.UserInputType.MouseWheel or inp.UserInputType == Enum.UserInputType.Touch then CH.annPause = os.clock() + 6 end
					end)
					annRefresh = function(arr)
						CH.anns = arr
						for _, c in ipairs(annBox:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
						for _, c in ipairs(annDots:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
						local n = #arr
						CH.annH = n > 0 and 48 or 0
						annBox.Size = UDim2.new(1, -14, 0, n > 0 and 44 or 0)
						for i, a in ipairs(arr) do
							local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Color3.fromRGB(44, 36, 15), BorderSizePixel = 0, LayoutOrder = i }, annBox)
							corner(r, 10)
							mk("UIStroke", { Color = gold, Transparency = 0.6, Thickness = 1 }, r)
							mk("UIGradient", { Rotation = 0, Color = ColorSequence.new(Color3.fromRGB(70, 54, 20), Color3.fromRGB(26, 22, 14)) }, r)
							local acB = mk("Frame", { Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(3, 28), BackgroundColor3 = gold, BorderSizePixel = 0 }, r)
							corner(acB, 2)
							local left = math.max(0, (tonumber(a.t) or 0) + (tonumber(a.dur) or 600) - os.time())
							local lt = left >= 3600 and (math.floor(left / 3600) .. "h left") or (left >= 60 and (math.floor(left / 60) .. " min left") or (left .. "s left"))
							lab(r, "ANNOUNCEMENT  " .. lt, 9, FONTK, gold, UDim2.fromOffset(12, 4), UDim2.new(1, -60, 0, 12))
							local tx = lab(r, tostring(a.m), 12, FONT, TXT, UDim2.fromOffset(12, 17), UDim2.new(1, isCr and -58 or -26, 0, 24))
							tx.TextWrapped, tx.TextTruncate, tx.TextYAlignment = true, Enum.TextTruncate.AtEnd, Enum.TextYAlignment.Top
							if isCr then
								local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(40, 30), BackgroundColor3 = Color3.fromRGB(96, 34, 40), BackgroundTransparency = 0.1, Text = "Del", Font = FONTK, TextSize = 11, TextColor3 = Color3.fromRGB(255, 190, 190), AutoButtonColor = false, ZIndex = 9 }, r)
								corner(xb, 8)
								xb.MouseButton1Click:Connect(function() click() U.annDelete(a.k) end)
							end
							local d = mk("Frame", { Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.fromRGB(95, 100, 112), BorderSizePixel = 0, LayoutOrder = i }, annDots)
							corner(d, 3)
						end
						annDots.Visible = n > 1
						dotsPaint(CH.annIdx)
						layout()
					end
					task.spawn(function()
						while alive() do
							task.wait(3)
							local n = #CH.anns
							if n > 1 and annBox.Visible and os.clock() > (CH.annPause or 0) then
								local nxt = (CH.annIdx % n) + 1
								TweenService:Create(annBox, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { CanvasPosition = Vector2.new(0, (nxt - 1) * 44) }):Play()
							end
						end
					end)
					function U.annSend(text, dur, chatOnly, sec, reply)
						if not isCr then return false end
						local id = os.time() * 1000
						local key = "a" .. id
						local _, ok = cfb("PUT", "chat/ann/" .. key, nil, { m = text:sub(1, 200), t = os.time(), dur = tonumber(dur) or 600, u = player.Name, r = reply == false and 0 or 1 })
						if not chatOnly then cfb("PUT", "announce", nil, { id = id, text = text:sub(1, 200), sec = tonumber(sec) or 12, r = reply == false and 0 or 1 }) end
						CH.annSig = ""
						return ok
					end
					local function pollAnn()
						local d, ok = cfb("GET", "chat/ann", "?orderBy=%22%24key%22&limitToLast=10")
						if not ok then return end
						local arr, now = {}, os.time()
						if type(d) == "table" then
							for k, v in pairs(d) do
								if type(v) == "table" and v.m and (tonumber(v.t) or 0) + (tonumber(v.dur) or 600) > now then v.k = k arr[#arr + 1] = v end
							end
						end
						table.sort(arr, function(a, b) return (tonumber(a.t) or 0) < (tonumber(b.t) or 0) end)
						local sig = {}
						for _, a in ipairs(arr) do sig[#sig + 1] = a.k end
						sig = table.concat(sig, ",")
						if sig ~= CH.annSig then CH.annSig = sig annRefresh(arr) end
					end
					local function pollCfg()
						local d, ok = cfb("GET", "chat/cfg")
						if ok and type(d) == "table" then
							CH.cfg.ac = d.ac == true or d.ac == 1
							CH.cfg.every = tonumber(d.every) or 259200
							local f, b, w = d.filter == true, d.bot == true, tostring(d.words or "")
							if f ~= CH.cfg.filter or b ~= CH.cfg.bot or w ~= CH.cfg.words then CH.sig = "" end
							CH.cfg.filter, CH.cfg.bot, CH.cfg.words = f, b, w
						end
					end
					local function pollAnnReplies()
						if not isCr then return end
						local d, ok = cfb("GET", "chat/annr", "?orderBy=%22%24key%22&limitToLast=15")
						if not ok or type(d) ~= "table" then return end
						local arr = {}
						for k, v in pairs(d) do if type(v) == "table" and v.m then arr[#arr + 1] = v end end
						table.sort(arr, function(a, b) return (tonumber(a.t) or 0) < (tonumber(b.t) or 0) end)
						if not state.annrSeen then state.annrSeen = arr[#arr] and (tonumber(arr[#arr].t) or 0) or os.time() saveSoon() return end
						for _, v in ipairs(arr) do
							local t = tonumber(v.t) or 0
							if t > state.annrSeen then
								state.annrSeen = t saveSoon()
								local who = (v.dn and v.dn ~= "") and tostring(v.dn) or ("@" .. tostring(v.u))
								if not CH.isBlocked(v.u, v.i) then addNotif("annr", tostring(v.u), tostring(v.m), t) end
								chatToast("ann", who .. " replied to announce", tostring(v.m):sub(1, 90), {})
							end
						end
					end
					local function pruneOld()
						if not (isCr and CH.cfg.ac and CH.cfg.every > 0) then return end
						local d, ok = cfb("GET", "chat/global", "?orderBy=%22%24key%22&limitToLast=100")
						if not ok or type(d) ~= "table" then return end
						local cut, n = os.time() - CH.cfg.every, 0
						for k, v in pairs(d) do
							if type(v) == "table" and (tonumber(v.t) or os.time()) < cut and n < 25 then n = n + 1 cfb("DELETE", "chat/global/" .. k) end
						end
					end
					task.spawn(function()
						task.wait(3)
						local tick = 0
						while alive() do
							tick = tick + 1
							pcall(pollAnn)
							if tick % 4 == 1 then pcall(pollCfg) end
							if tick % 3 == 0 then pcall(pollAnnReplies) end
							if CH.pollMod then pcall(CH.pollMod) end
							if tick % 20 == 0 then pcall(pruneOld) end
							task.wait(3)
						end
					end)

					-- delete rules: private = own message, within 1 hour and among your last 5; Global = creator only
					canDelete = function(m)
						if not m or not m.id or not CH.user then return false end
						if CH.mode == "note" then return true end
						if CH.mode == "global" then return isCr end
						if CH.mode == "dm" then
							if m.u ~= CH.user then return false end
							return os.time() - (tonumber(m.t) or 0) <= 3600 and (m.nOwn or 99) < 5
						end
						return false
					end
					doDelete = function(m)
						if CH.mode == "note" then
							for i, v in ipairs(state.chatNotes) do if v.id == m.id then table.remove(state.chatNotes, i) break end end
							saveSoon()
							CH.showNotes()
							return
						end
						local path = (CH.mode == "global") and ("chat/global/" .. m.id) or ("chat/dm/" .. dmKey(CH.user, CH.peer) .. "/" .. m.id)
						task.spawn(function()
							local _, ok = cfb("DELETE", path)
							if not ok then U.note("Could not delete that message") end
							loadThread(true)
						end)
					end

					-- same device, different account: offer the previous settings
					local function deviceCard(rec, onUse, onSkip)
						local g = tg()
						local sh = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Active = true }, g)
						TweenService:Create(sh, TweenInfo.new(0.25), { BackgroundTransparency = 0.5 }):Play()
						local c = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(340, 214), BackgroundColor3 = Color3.fromRGB(13, 17, 27), BorderSizePixel = 0 }, sh)
						corner(c, 18)
						mk("UIStroke", { Color = COL.dm, Thickness = 1.4, Transparency = 0.2 }, c)
						TweenService:Create(c, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
						local av = mk("ImageLabel", { Position = UDim2.fromOffset(18, 18), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = Color3.fromRGB(30, 36, 52), BorderSizePixel = 0, Image = "" }, c)
						corner(av, 23)
						headshot(av, rec.uid)
						lab(c, "Welcome back", 16, FONTK, Color3.new(1, 1, 1), UDim2.fromOffset(74, 18), UDim2.new(1, -90, 0, 22))
						local who = lab(c, "This device last used RenVersal as @" .. tostring(rec.n or "?"), 12, FONT, Color3.fromRGB(170, 180, 200), UDim2.fromOffset(74, 40), UDim2.new(1, -90, 0, 30))
						who.TextWrapped, who.TextYAlignment = true, Enum.TextYAlignment.Top
						local q = lab(c, "Use the same settings on this account? Cookies and your chat profile are never copied.", 12, FONT, Color3.fromRGB(225, 232, 245), UDim2.fromOffset(18, 80), UDim2.new(1, -36, 0, 48))
						q.TextWrapped, q.TextYAlignment = true, Enum.TextYAlignment.Top
						local function b(txt, x, w, primary, fn)
							local bt = mk("TextButton", { Position = UDim2.fromOffset(x, 150), Size = UDim2.fromOffset(w, 40), BackgroundColor3 = primary and COL.dm or Color3.fromRGB(34, 40, 58), Text = txt, Font = FONTK, TextSize = 13, TextColor3 = primary and Color3.fromRGB(8, 20, 26) or Color3.new(1, 1, 1), AutoButtonColor = false }, c)
							corner(bt, 12)
							bt.MouseButton1Click:Connect(function() click() sh:Destroy() fn() end)
						end
						b("Use my settings", 18, 176, true, onUse)
						b("Start fresh", 202, 120, false, onSkip)
					end
					local DEV_SKIP = { chatProf = true, chatNotes = true, chatDev = true, chatSeen = true, chatNotif = true, chatGSeen = true, annrSeen = true, hintT0 = true, lastHistSeen = true, ytKey = true }
					task.spawn(function()
						if not CONFIG.PRESENCE_URL then return end
						task.wait(10)
						if not alive() then return end
						local dev = deviceId()
						local last = ""
						local function push()
							local okE, d = pcall(function() return __rvT1_1.cfgTable() end)
							if not okE or type(d) ~= "table" then return end
							for k in pairs(d) do if DEV_SKIP[k] or tostring(k):lower():find("cookie", 1, true) then d[k] = nil end end
							local okJ, js = pcall(function() return HttpService:JSONEncode(d) end)
							if not okJ or #js > 120000 or js == last then return end
							last = js
							cfb("PUT", "devcfg/" .. dev, nil, { uid = player.UserId, n = player.Name, t = os.time(), d = js })
						end
						local rec = cfb("GET", "devcfg/" .. dev)
						local asked = tostring(dev) .. ":" .. tostring(type(rec) == "table" and rec.uid or "")
						if type(rec) == "table" and rec.d and tostring(rec.uid) ~= tostring(player.UserId) and state.devAsked ~= asked then
							state.devAsked = asked
							saveSoon()
							local decided = false
							deviceCard(rec, function()
								decided = true
								local okD, t = pcall(function() return HttpService:JSONDecode(rec.d) end)
								if okD and type(t) == "table" then
									pcall(function() __rvT1_1.applyCfg(t) end)
									saveSoon()
									U.note("Settings from @" .. tostring(rec.n) .. " applied. Re-execute RV to load them everywhere.", "ok")
								end
							end, function() decided = true end)
							while alive() and not decided do task.wait(1) end
						end
						while alive() do
							pcall(push)
							task.wait(120)
						end
					end)

					-- ===== 4.53: image viewer, announce toast, announce delete, Global switch =====
					U.imgView = function(src, from)
						if not alive() then return end
						local layer = tagged("ScreenGui")
						layer.Name, layer.DisplayOrder, layer.IgnoreGuiInset, layer.ResetOnSpawn = ".rvPhoto", 2147482302, true, false
						layer.Parent = (gethui and gethui()) or game:GetService("CoreGui")
						local sc = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.04, Text = "", AutoButtonColor = false, ZIndex = 50 }, layer)
						local box = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -24, 1, -104), BackgroundTransparency = 1, ZIndex = 51 }, sc)
						local big = mk("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(1, 0, 1, -76), BackgroundTransparency = 1, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit, Image = "", ZIndex = 52 }, box)
						corner(big, 12)
						local st = raw("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "loading...", Font = FONT, TextSize = 12, TextColor3 = DIM, ZIndex = 53 }, big)
						if from and from.Image and from.Image ~= "" then big.Image = from.Image st.Visible = false end
						if from and from:IsA("ImageLabel") or (from and from:IsA("ImageButton")) then pcall(function() big.ImageRectOffset, big.ImageRectSize = from.ImageRectOffset, from.ImageRectSize end) end
						local link = tostring(src or "")
						local show = link
						if link:match("^%d+$") then show = "rbxassetid://" .. link end
						local row = mk("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1, ZIndex = 52 }, box)
						local tb = mk("TextBox", { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, -70, 0, 28), BackgroundColor3 = Color3.fromRGB(26, 30, 42), Text = show, ClearTextOnFocus = false, TextEditable = true, Font = FONT, TextSize = 11, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BorderSizePixel = 0, ZIndex = 53 }, row)
						corner(tb, 8)
						mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, tb)
						tb:GetPropertyChangedSignal("Text"):Connect(function() if tb.Text ~= show then tb.Text = show end end)
						local cp = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 6), Size = UDim2.fromOffset(62, 28), Text = "Copy", Font = FONTK, TextSize = 12, TextColor3 = INK, AutoButtonColor = false, ZIndex = 53 }, row))
						corner(cp, 8)
						cp.MouseButton1Click:Connect(function() click() if setclipboard then pcall(setclipboard, show) U.note("Link copied") else U.note("Clipboard not supported") end end)
						local cl = mk("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 40), Size = UDim2.fromOffset(90, 24), BackgroundColor3 = Color3.fromRGB(34, 38, 52), Text = "Close", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 53 }, row)
						corner(cl, 12)
						local function kill() pcall(function() layer:Destroy() end) end
						local back = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 40), Size = UDim2.fromOffset(92, 34), BackgroundColor3 = Color3.fromRGB(245, 246, 248), Text = "Back", Font = FONTK, TextSize = 13, TextColor3 = Color3.fromRGB(14, 16, 22), AutoButtonColor = false, ZIndex = 60 }, sc)
						corner(back, 17)
						back.MouseButton1Click:Connect(function() click() kill() end)
						cl.MouseButton1Click:Connect(function() click() kill() end)
						sc.MouseButton1Click:Connect(kill)
						task.spawn(function()
							local t0 = os.clock()
							while sc.Parent and os.clock() - t0 < 10 do
								if big.Image ~= "" and big.IsLoaded then st.Visible = false return end
								if from and from.Parent and big.Image == "" and from.Image ~= "" then big.Image = from.Image end
								task.wait(0.25)
							end
							if sc.Parent and big.Image == "" then st.Text = "preview unavailable (link still copyable)" end
						end)
					end
					U.annToast = function(title, text, act)
						if not alive() then return end
						act = act or {}
						local key = "ann" .. tostring(title) .. tostring(text)
						local GOLD = Color3.fromRGB(238, 240, 244) -- this card is black and white
						if CH.lastToast == key and os.clock() - (CH.lastToastT or 0) < 4 then return end
						CH.lastToast, CH.lastToastT = key, os.clock()
						sfx()
						local W, H = 340, 84
						local c = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -150), Size = UDim2.fromOffset(W, H), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true }, tg())
						c:SetAttribute("fresh", true)
						corner(c, 16)
						mk("UIGradient", { Rotation = 25, Color = ColorSequence.new(Color3.fromRGB(46, 47, 52), Color3.fromRGB(8, 8, 10)) }, c)
						__rvT1_1.spinRim(c, Color3.new(1, 1, 1), Color3.new(0, 0, 0), 2.4)
						local bd = mk("Frame", { Position = UDim2.fromOffset(12, 14), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = GOLD, BackgroundTransparency = 0.8, BorderSizePixel = 0 }, c)
						corner(bd, 20)
						__rvT1_1.spinRim(bd, Color3.new(1, 1, 1), Color3.new(0, 0, 0), 1.6)
						local lg = raw("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = "" }, bd)
						if U.resolveImg then pcall(U.resolveImg, lg, "125599170750134", function() end) end
						local head = (title and title ~= "" and title ~= "Announcement") and tostring(title):upper() or "ANNOUNCEMENT"
						local tl = lab(c, head, 10, FONTK, GOLD, UDim2.fromOffset(62, 9), UDim2.new(1, -130, 0, 14))
						tl.TextTruncate = Enum.TextTruncate.AtEnd
						local bl = lab(c, tostring(text), 13, FONT, Color3.fromRGB(246, 246, 248), UDim2.fromOffset(62, 26), UDim2.new(1, -78, 0, 34))
						bl.TextWrapped, bl.TextYAlignment, bl.TextTruncate = true, Enum.TextYAlignment.Top, Enum.TextTruncate.AtEnd
						local pb = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -6), Size = UDim2.new(1, -28, 0, 2), BackgroundColor3 = GOLD, BackgroundTransparency = 0.3, BorderSizePixel = 0 }, c)
						corner(pb, 1)
						pb.BackgroundColor3, pb.BackgroundTransparency = Color3.new(1, 1, 1), 0
						mk("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(90, 92, 100), Color3.new(1, 1, 1)) }, pb)
						TweenService:Create(pb, TweenInfo.new(act.sec or 12, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
						TweenService:Create(c, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { BackgroundTransparency = 0.02 }):Play()
						local closed, editing = false, false
						local function close()
							if closed then return end
							closed = true
							for i, v in ipairs(live) do if v == c then table.remove(live, i) break end end
							TweenService:Create(c, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(0.5, 0, 0, -150) }):Play()
							task.delay(0.35, function() c:Destroy() end)
							restack()
						end
						local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 5), Size = UDim2.fromOffset(26, 22), BackgroundTransparency = 1, Text = "x", Font = FONTK, TextSize = 14, TextColor3 = DIM, AutoButtonColor = false }, c)
						xb.MouseButton1Click:Connect(close)
						if act.id then
							local rb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -34, 0, 7), Size = UDim2.fromOffset(52, 18), BackgroundColor3 = GOLD, BackgroundTransparency = 0.78, Text = "Reply", Font = FONTB, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false }, c)
							corner(rb, 9)
							rb.MouseButton1Click:Connect(function()
								click()
								editing = true
								c.Size = UDim2.fromOffset(W, 122)
								rb.Visible = false
								local tb = mk("TextBox", { Position = UDim2.fromOffset(14, 74), Size = UDim2.new(1, -96, 0, 30), BackgroundColor3 = Color3.fromRGB(30, 30, 34), Text = "", PlaceholderText = "Reply to the creator", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left }, c)
								corner(tb, 8)
								mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, tb)
								local sb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 74), Size = UDim2.fromOffset(62, 30), BackgroundColor3 = GOLD, Text = "Send", Font = FONTK, TextSize = 12, TextColor3 = Color3.fromRGB(20, 20, 20), AutoButtonColor = false }, c)
								corner(sb, 8)
								local function go()
									local v = tb.Text:gsub("^%s+", ""):gsub("%s+$", "")
									if v == "" then return end
									task.spawn(postAnnReply, act.id, v)
									tl.Text = "REPLY SENT"
									tb:Destroy() sb:Destroy()
									task.delay(1.2, close)
								end
								sb.MouseButton1Click:Connect(function() click() go() end)
								tb.FocusLost:Connect(function(enter) if enter then go() end end)
								pcall(function() tb:CaptureFocus() end)
								restack()
							end)
						end
						table.insert(live, c)
						while #live > 3 do local o = table.remove(live, 1) o:Destroy() end
						restack()
						task.delay(act.sec or 12, function() if not editing then close() end end)
					end
					function U.annList()
						local d, ok = cfb("GET", "chat/ann", "?orderBy=%22%24key%22&limitToLast=20")
						local arr, now = {}, os.time()
						if ok and type(d) == "table" then
							for k, v in pairs(d) do
								if type(v) == "table" and v.m and (tonumber(v.t) or 0) + (tonumber(v.dur) or 600) > now then v.k = k arr[#arr + 1] = v end
							end
						end
						table.sort(arr, function(a, b) return (tonumber(a.t) or 0) < (tonumber(b.t) or 0) end)
						return arr, ok
					end
					function U.annDelete(k)
						for i, a in ipairs(CH.anns) do if a.k == k then table.remove(CH.anns, i) break end end
						annRefresh(CH.anns)
						task.spawn(function()
							local _, ok = cfb("DELETE", "chat/ann/" .. tostring(k))
							if not ok then U.note("Could not delete the announcement") end
							CH.annSig = ""
							pcall(pollAnn)
						end)
					end
					-- Global switch (creator accounts): off = chat and everything else stay on this device
					function U.setGlobal(on)
						U.offline = not on
						if on then U.localReset() end
						CH.sig, CH.annSig = "", ""
						task.spawn(function()
							pcall(loadThread, true)
							pcall(pollAnn)
							if U.tagKill then pcall(U.tagKill) end
						end)
						U.note(on and "Global is on: back online, local test chat was cleared" or "Global is off: everything stays on this device (no Firebase)")
					end

					-- chat audio: asset id or an mp3 link, played from the message card
					do
						local audCache = {}
						local function audSrc(src, cb)
							src = tostring(src or "")
							local id = src:match("^rbxassetid://(%d+)$") or src:match("^(%d+)$")
							if id then cb("rbxassetid://" .. id) return end
							if not src:match("^https?://") then cb(nil) return end
							if audCache[src] ~= nil then cb(audCache[src] or nil) return end
							task.spawn(function()
								local res = false
								pcall(function()
									if not (getcustomasset and writefile) then return end
									local rq, body = httpReq(), nil
									if rq then
										local r = rq({ Url = src, Method = "GET" })
										if r and tonumber(r.StatusCode or r.status_code) == 200 then body = r.Body end
									else
										body = __rvT1_1.get(src)
									end
									if type(body) == "string" and #body > 500 and #body < 8000000 then
										pcall(function() if makefolder and not (isfolder and isfolder("RenVersal")) then makefolder("RenVersal") end end)
										local ext = body:sub(1, 4) == "OggS" and "ogg" or body:sub(1, 4) == "RIFF" and "wav" or src:lower():match("%.(ogg)") or src:lower():match("%.(wav)") or "mp3"
										local fn = "RenVersal/aud_" .. sha256(src):sub(1, 16) .. "." .. ext
										writefile(fn, body)
										res = getcustomasset(fn)
									end
								end)
								audCache[src] = res
								cb(res or nil)
							end)
						end
						U.tg = tg
						function U.chatAudio(src, btn)
							if CH.aud and CH.aud.snd then
								local same = CH.aud.btn == btn
								pcall(function() CH.aud.snd:Stop() CH.aud.snd:Destroy() end)
								if CH.aud.btn and CH.aud.btn.Parent then CH.aud.btn.Text = "Play audio" end
								CH.aud = nil
								if same then return end
							end
							btn.Text = "Loading..."
							audSrc(src, function(a)
								if not btn.Parent then return end
								if not a then btn.Text = "Audio unavailable" return end
								local snd = Instance.new("Sound")
								snd.SoundId, snd.Volume = a, 0.8
								snd.Parent = tg()
								CH.aud = { snd = snd, btn = btn }
								snd.Ended:Connect(function()
									if btn.Parent then btn.Text = "Play audio" end
									if CH.aud and CH.aud.snd == snd then CH.aud = nil end
									snd:Destroy()
								end)
								snd:Play()
								btn.Text = "Stop"
							end)
						end
					end

					-- ===== 4.52: filter + AutoMod bot, translate bot, RV tag above heads, frame-sequence video =====
					local AM = (function()
-- AutoMod matcher (same rules as the chat worker)
local AM = {}
local ROOTS = { "fuck", "motherf", "shit", "bitch", "asshole", "arsehole", "bastard", "nigger", "nigga", "faggot", "whore", "slut", "cunt", "pussy", "retard", "dickhead", "blowjob", "handjob", "dildo", "penis", "vagina", "porn", "wanker", "bollocks", "jerkoff", "putangina", "pendejo", "mierda", "anjing", "anjeng", "anjrit", "anjir", "bangsat", "bajingan", "kontol", "memek", "ngentot", "ngentod", "entot", "jancok", "jancuk", "tolol", "goblok", "goblog", "kampret", "brengsek", "jembut", "pelacur", "ngewe", "kimak", "pukimak", "cukimak", "cukimai", "colmek", "keparat", "sialan", "pecun", "lonte", "pepek", "bokep", "bencong", "telaso", "sundala", "bgst", "kntl", "ngntd" }
local EXACT = {}
for _, w in ipairs({ "ass", "asses", "dick", "cock", "cum", "rape", "tit", "tits", "boob", "boobs", "fck", "fuk", "fuq", "sht", "btch", "wtf", "stfu", "kys", "hoe", "puta", "gago", "anus", "asu", "tai", "taik", "babi", "monyet", "bego", "bodoh", "idiot", "bacot", "anj", "anjg", "anjay", "ajg", "mmk", "gblk", "tll", "peler", "pler", "itil", "toket", "sange", "ewe", "coli", "puki", "perek", "jablay", "maho", "pantek", "kehed", "belegug", "cok", "cuk", "njir", "njing", "njg" }) do EXACT[w] = true end
local ALLOW = { "scunthorpe", "nigeria", "niger", "shiitake", "memekik" }
local SUF = { "nya", "mu", "lu", "ku" }
local HOMO = { [73] = "i", [192] = "a", [193] = "a", [194] = "a", [195] = "a", [196] = "a", [197] = "a", [199] = "c", [200] = "e", [201] = "e", [202] = "e", [203] = "e", [204] = "i", [205] = "i", [206] = "i", [207] = "i", [209] = "n", [210] = "o", [211] = "o", [212] = "o", [213] = "o", [214] = "o", [216] = "o", [217] = "u", [218] = "u", [219] = "u", [220] = "u", [221] = "y", [224] = "a", [225] = "a", [226] = "a", [227] = "a", [228] = "a", [229] = "a", [231] = "c", [232] = "e", [233] = "e", [234] = "e", [235] = "e", [236] = "i", [237] = "i", [238] = "i", [239] = "i", [241] = "n", [242] = "o", [243] = "o", [244] = "o", [245] = "o", [246] = "o", [248] = "o", [249] = "u", [250] = "u", [251] = "u", [252] = "u", [253] = "y", [255] = "y", [256] = "a", [257] = "a", [258] = "a", [259] = "a", [260] = "a", [261] = "a", [262] = "c", [263] = "c", [268] = "c", [269] = "c", [274] = "e", [275] = "e", [278] = "e", [279] = "e", [280] = "e", [281] = "e", [282] = "e", [283] = "e", [298] = "i", [299] = "i", [302] = "i", [303] = "i", [305] = "i", [323] = "n", [324] = "n", [327] = "n", [328] = "n", [332] = "o", [333] = "o", [336] = "o", [337] = "o", [346] = "s", [347] = "s", [350] = "s", [351] = "s", [352] = "s", [353] = "s", [362] = "u", [363] = "u", [366] = "u", [367] = "u", [368] = "u", [369] = "u", [376] = "y", [377] = "z", [378] = "z", [379] = "z", [380] = "z", [381] = "z", [382] = "z", [388] = "b", [406] = "i", [609] = "g", [617] = "i", [913] = "a", [915] = "y", [917] = "e", [919] = "n", [921] = "i", [922] = "k", [924] = "u", [925] = "v", [927] = "o", [929] = "p", [931] = "o", [932] = "t", [933] = "u", [935] = "x", [937] = "w", [945] = "a", [947] = "y", [949] = "e", [951] = "n", [953] = "i", [954] = "k", [956] = "u", [957] = "v", [959] = "o", [961] = "p", [963] = "o", [964] = "t", [965] = "u", [967] = "x", [969] = "w", [1010] = "c", [1017] = "c", [1025] = "e", [1028] = "e", [1029] = "s", [1030] = "i", [1031] = "i", [1032] = "j", [1040] = "a", [1045] = "e", [1050] = "k", [1052] = "m", [1054] = "o", [1055] = "n", [1056] = "p", [1057] = "c", [1058] = "t", [1059] = "y", [1061] = "x", [1068] = "b", [1072] = "a", [1077] = "e", [1082] = "k", [1084] = "m", [1086] = "o", [1087] = "n", [1088] = "p", [1089] = "c", [1090] = "t", [1091] = "y", [1093] = "x", [1105] = "e", [1108] = "e", [1109] = "s", [1110] = "i", [1111] = "i", [1112] = "j", [1210] = "h", [1211] = "h", [1216] = "l", [1231] = "l", [1280] = "d", [1281] = "d", [42924] = "g" }
local LEET = { ["0"] = "o", ["1"] = "i", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["7"] = "t", ["8"] = "b", ["9"] = "g", ["@"] = "a", ["$"] = "s", ["!"] = "i", ["|"] = "i", ["+"] = "t" }

local function mapCp(cp)
	if (cp >= 0x200B and cp <= 0x200F) or cp == 0x2060 or cp == 0xFEFF or cp == 0xAD or cp == 0x180E or (cp >= 0x300 and cp <= 0x36F) or (cp >= 0xFE00 and cp <= 0xFE0F) then return "" end
	if cp >= 0xFF01 and cp <= 0xFF5E then cp -= 0xFEE0 end
	if cp >= 0x1D400 and cp <= 0x1D6A3 then local n = (cp - 0x1D400) % 52 cp = n < 26 and 65 + n or 71 + n end
	if cp >= 0x24B6 and cp <= 0x24CF then cp = cp - 0x24B6 + 65 end
	if cp >= 0x24D0 and cp <= 0x24E9 then cp = cp - 0x24D0 + 97 end
	if cp >= 0x1F130 and cp <= 0x1F149 then cp = cp - 0x1F130 + 65 end
	if cp >= 0x1F1E6 and cp <= 0x1F1FF then cp = cp - 0x1F1E6 + 65 end
	if cp < 128 then return string.char(cp):lower() end
	return HOMO[cp] or "\1"
end
local function isSpace(cp) return cp == 32 or (cp >= 9 and cp <= 13) or cp == 0xA0 or (cp >= 0x2000 and cp <= 0x200A) or cp == 0x3000 end

local function letters(tok)
	local core = tok:gsub("^[%p]*[!|+%.,%?]", ""):gsub("[!|%?%.,%)%(%*~\"';:%-_]+$", "")
	if core:find("%a") then core = core:gsub("[%d@$!|+]", function(c) return LEET[c] or c end) end
	return (core:gsub("[^a-z]", ""))
end
local function runs(s, minRun, keep)
	local out, i, n = {}, 1, #s
	while i <= n do
		local c, j = s:sub(i, i), i
		while s:sub(j + 1, j + 1) == c do j += 1 end
		local len = j - i + 1
		out[#out + 1] = string.rep(c, len >= minRun and keep or len)
		i = j + 1
	end
	return table.concat(out)
end
local function bad(s, extra)
	if s == "" then return false end
	local vars = { s, runs(s, 3, 2), runs(s, 3, 1) }
	local tail = s
	while #tail > 1 and tail:sub(-1) == tail:sub(-2, -2) do tail = tail:sub(1, -2) end
	if EXACT[tail] then return true end
	for _, v in ipairs(vars) do
		if EXACT[v] then return true end
		for _, x in ipairs(SUF) do
			if #v > #x + 2 and v:sub(-#x) == x and EXACT[v:sub(1, -#x - 1)] then return true end
		end
	end
	local sq = runs(s, 2, 1)
	for _, a in ipairs(ALLOW) do
		for i, v in ipairs(vars) do vars[i] = v:gsub(a, " ") end
		sq = sq:gsub(runs(a, 2, 1), " ")
	end
	local function has(r)
		for _, v in ipairs(vars) do if v:find(r, 1, true) then return true end end
		return runs(r, 2, 1) == r and sq:find(r, 1, true) ~= nil
	end
	for _, r in ipairs(ROOTS) do if has(r) then return true end end
	for _, r in ipairs(extra) do
		if #r >= 4 then if has(r) then return true end
		else for _, v in ipairs(vars) do if v == r then return true end end end
	end
	return false
end

-- byte ranges { from, to } of rude words in the original text
local memo, memoN = {}, 0
local scan
function AM.find(text, custom)
	local k = tostring(custom or "") .. "\0" .. text
	local hit = memo[k]
	if not hit then
		if memoN > 600 then memo, memoN = {}, 0 end
		hit = scan(text, custom)
		memo[k] = hit
		memoN += 1
	end
	return hit
end
function scan(text, custom)
	local extra = {}
	for w in tostring(custom or ""):gmatch("[^,]+") do
		local l = letters(w:lower():gsub("%s", ""))
		if #l >= 3 then extra[#extra + 1] = l end
	end
	local toks, cur = {}, nil
	if not utf8.len(text) then text = text:gsub("[\128-\255]", "?") end
	for p, cp in utf8.codes(text) do
		local stop = p + #utf8.char(cp) - 1
		if isSpace(cp) then cur = nil
		else
			if not cur then cur = { a = p, b = stop, s = {} } toks[#toks + 1] = cur end
			cur.b = stop
			cur.s[#cur.s + 1] = mapCp(cp)
		end
	end
	local hits = {}
	for _, t in ipairs(toks) do
		t.l = letters(table.concat(t.s))
		if bad(t.l, extra) then hits[#hits + 1] = { t.a, t.b } end
	end
	-- spelled out words: "a n j i n g", "an ji ng"
	local i = 1
	while i <= #toks do
		local j = i
		while toks[j] and #toks[j].l <= 2 and #toks[j].l >= 1 do j += 1 end
		if j - i >= 3 then
			local parts = {}
			for k = i, j - 1 do parts[#parts + 1] = toks[k].l end
			if bad(table.concat(parts), extra) then hits[#hits + 1] = { toks[i].a, toks[j - 1].b } end
		end
		i = j > i and j or i + 1
	end
	return hits
end
function AM.has(text, custom) return #AM.find(text, custom) > 0 end
function AM.mask(text, custom)
	local hits = AM.find(text, custom)
	if #hits == 0 then return text end
	local out = {}
	if not utf8.len(text) then text = text:gsub("[\128-\255]", "?") end
	for p, cp in utf8.codes(text) do
		local hide = false
		for _, h in ipairs(hits) do if p >= h[1] and p <= h[2] then hide = not isSpace(cp) break end end
		out[#out + 1] = hide and "*" or utf8.char(cp)
	end
	return table.concat(out)
end
return AM
end)()
					CH.hasBad = function(text) return AM.has(text, CH.cfg.words) end
					CH.filterOn = function() return state.chatFilter ~= false or CH.cfg.filter == true end
					CH.maskText = function(text)
						if not CH.filterOn() then return text end
						return AM.mask(text, CH.cfg.words)
					end
					-- rude names are always shown as RenVersal
					U.badName = function(n)
						local t = tostring(n)
						local split = (t:gsub("(%l)(%u)", "%1 %2"):gsub("[_%.%-%d]+", " "))
						return AM.has(t, CH.cfg.words) or AM.has(split, CH.cfg.words)
					end
					U.cleanName = function(n)
						local t = tostring(n or "")
						if t ~= "" and U.badName(t) then return "RenVersal" end
						return t
					end
					U.cleanWords = function(text)
						return (tostring(text):gsub("%S+", function(w)
							local at, core = w:match("^(@?)(.*)$")
							if core ~= "" and U.badName(core) then return at .. "RenVersal" end
						end))
					end
					-- emoji and pictograph code points are dropped from quoted replies
					U.noEmoji = function(text)
						local t = tostring(text)
						if not utf8.len(t) then return t end
						local out = {}
						for _, cp in utf8.codes(t) do
							local emoji = (cp >= 0x1F000 and cp <= 0x1FAFF) or (cp >= 0x2190 and cp <= 0x2BFF) or (cp >= 0xFE00 and cp <= 0xFE0F)
								or cp == 0x200D or cp == 0x20E3 or cp == 0x3030 or cp == 0x303D or (cp >= 0xE0000 and cp <= 0xE007F)
							if not emoji then out[#out + 1] = utf8.char(cp) end
						end
						local r = table.concat(out):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
						return r ~= "" and r or "message"
					end
					CH.pollMod = function()
						if not (isCr and (CH.cfg.filter or CH.cfg.bot)) then return end
						local d, ok = cfb("GET", "chat/global", "?orderBy=%22%24key%22&limitToLast=30")
						if not ok or type(d) ~= "table" then return end
						local arr = {}
						for k, v in pairs(d) do if type(v) == "table" and v.m then v.k = k arr[#arr + 1] = v end end
						table.sort(arr, function(a, b) return (tonumber(a.t) or 0) < (tonumber(b.t) or 0) end)
						if not state.modSeen then state.modSeen = arr[#arr] and (tonumber(arr[#arr].t) or 0) or os.time() saveSoon() return end
						for _, v in ipairs(arr) do
							local t = tonumber(v.t) or 0
							if t > state.modSeen then
								state.modSeen = t
								if CONFIG.CREATORS[tonumber(v.i) or 0] ~= true and CH.hasBad(tostring(v.m)) then
									addNotif("mod", tostring(v.u), tostring(v.m), t)
									chatToast("global", "AutoMod: @" .. tostring(v.u), tostring(v.m):sub(1, 80), { mode = "global" })
									if CH.cfg.bot then cfb("DELETE", "chat/global/" .. v.k) end
								end
							end
						end
						saveSoon()
					end

					-- translate bot (shown under the original line, in the language picked in RV)
					CH.trc = {}
					local trq, trRun = {}, false
					local function trWork()
						if trRun then return end
						trRun = true
						task.spawn(function()
							while #trq > 0 and alive() do
								local it = table.remove(trq, 1)
								local f = __rvT1_1.TRfetch
								local tl = it.to == "zh" and "zh-CN" or it.to
								local ok, res, src = pcall(function()
									local body = f("https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=" .. tl .. "&dt=t&q=" .. HttpService:UrlEncode(it.text:sub(1, 300)))
									local d = HttpService:JSONDecode(body)
									local out = {}
									for _, seg in ipairs(d[1] or {}) do if type(seg) == "table" and type(seg[1]) == "string" then out[#out + 1] = seg[1] end end
									return table.concat(out), tostring(d[3] or "")
								end)
								if not (ok and res and res ~= "") then
									ok, res, src = pcall(function()
										local body = f("https://api.mymemory.translated.net/get?langpair=autodetect%7C" .. tl .. "&q=" .. HttpService:UrlEncode(it.text:sub(1, 200)))
										local d = HttpService:JSONDecode(body)
										assert(tonumber(d.responseStatus) == 200)
										return d.responseData.translatedText, tostring(d.responseData.detectedLanguage or ""):lower()
									end)
								end
								local rec = { t = ok and type(res) == "string" and res or nil, s = ok and tostring(src or ""):lower() or "" }
								if rec.t and rec.t ~= "" then CH.trc[it.key] = rec end
								for _, cb in ipairs(it.cbs) do pcall(cb, rec) end
								task.wait(0.2)
							end
							trRun = false
						end)
					end
					CH.trTarget = function()
						local t = state.chatTrTo
						if t and t ~= "auto" then return t end
						return __rvT1_1.detectLang()
					end
					CH.translate = function(text, cb)
						local to = CH.trTarget()
						local key = to .. "\0" .. text
						if CH.trc[key] then cb(CH.trc[key]) return end
						for _, it in ipairs(trq) do if it.key == key then it.cbs[#it.cbs + 1] = cb return end end
						if #trq > 60 then return end
						trq[#trq + 1] = { key = key, text = text, to = to, cbs = { cb } }
						trWork()
					end

					-- film: frame-sequence video (BasedHub's method: the client can't play video files, so a video is a run of JPEG frames
					-- cached to disk, shown through a pool of pre-loaded image slots; audio is a separate Roblox sound)
					local Film = {}
					local function fhash(s) local h = 5381 for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end return string.format("%08x", h) end
					local function fget(url) local f = __rvT1_1.TRfetch return f and f(url) or nil end
					local function parseManifest(body, url)
						local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
						if not ok or type(d) ~= "table" then return nil, "Bad video manifest" end
						local m = { fps = math.clamp(tonumber(d.fps) or 12, 1, 30), count = math.floor(tonumber(d.count) or 0), digits = math.floor(tonumber(d.digits) or 4),
							base = tostring(d.base or "f_"), ext = tostring(d.ext or "jpg"), first = math.floor(tonumber(d.first) or 0), w = tonumber(d.w) or 16, h = tonumber(d.h) or 9,
							audio = d.audio and tostring(d.audio):match("%d+") or nil, audioUrl = type(d.audioUrl) == "string" and d.audioUrl or nil }
						if not m.base:match("^https?://") then m.base = (url:match("^(.*/)") or "") .. m.base end
						if m.audioUrl and not m.audioUrl:match("^https?://") then m.audioUrl = (url:match("^(.*/)") or "") .. m.audioUrl end
						if m.count < 1 or m.count > 1500 or not m.base:match("^https?://") then return nil, "Bad video manifest" end
						if m.w > 1024 then return nil, "Frames are wider than 1024 px" end
						return m
					end
					local function frameUrl(m, i) return m.base .. string.format("%0" .. m.digits .. "d", m.first + i) .. "." .. m.ext end
					local function gca() return getcustomasset or getsynasset end
					local function canFilm() return writefile and isfile and gca() and true or false end
					local function vdir(url)
						local d = "rvvid"
						pcall(function() if makefolder and not (isfolder and isfolder(d)) then makefolder(d) end end)
						d = d .. "/" .. fhash(url)
						pcall(function() if makefolder and not (isfolder and isfolder(d)) then makefolder(d) end end)
						return d
					end
					Film.thumbs = {}
					U.filmThumb = function(url, im)
						task.spawn(function()
							if not canFilm() then return end
							local path = Film.thumbs[url]
							if not path then
								local body = fget(url)
								if not body then return end
								local m = parseManifest(body, url)
								if not m then return end
								local dir = vdir(url)
								path = dir .. "/thumb.jpg"
								if not isfile(path) then
									local jb = fget(frameUrl(m, 0))
									if not jb then return end
									pcall(writefile, path, jb)
								end
								Film.thumbs[url] = path
							end
							local okA, asset = pcall(function() return gca()(path) end)
							if okA and im.Parent then im.Image = asset end
						end)
					end
					U.filmOpen = function(url)
						if not canFilm() then U.note("Your executor can't play video (needs writefile + getcustomasset)") return end
						task.spawn(function()
							local body = fget(url)
							if not body then U.note("Could not load the video") return end
							local m, why = parseManifest(body, url)
							if not m then U.note(why) return end
							local dir = vdir(url)
							local g = tg()
							local sh = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 5 }, g)
							local bw = 340
							local bh = math.clamp(math.floor(bw * m.h / m.w), 120, 340)
							local box = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(bw, bh + 38), BackgroundColor3 = Color3.fromRGB(13, 17, 27), BorderSizePixel = 0, ZIndex = 6 }, sh)
							corner(box, 14)
							mk("UIStroke", { Color = Color3.fromRGB(70, 225, 255), Thickness = 1.3, Transparency = 0.3 }, box)
							local view = mk("TextButton", { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(bw - 12, bh - 6), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Text = "", AutoButtonColor = false, ClipsDescendants = true, ZIndex = 7 }, box)
							corner(view, 10)
							local N = 8
							local slots = {}
							for i = 1, N do
								local im = Instance.new("ImageLabel")
								im.Size, im.BackgroundTransparency, im.ImageTransparency, im.ScaleType, im.ZIndex, im.Image = UDim2.fromScale(1, 1), 1, 0.999, Enum.ScaleType.Fit, 8, ""
								im.Parent = view
								slots[i] = { im = im, f = -1 }
							end
							local stat = lab(box, "Loading...", 11, FONT, Color3.fromRGB(170, 180, 200), UDim2.fromOffset(10, bh + 2), UDim2.new(1, -60, 0, 14))
							stat.ZIndex = 8
							local bar = mk("Frame", { Position = UDim2.fromOffset(10, bh + 22), Size = UDim2.new(1, -20, 0, 4), BackgroundColor3 = Color3.fromRGB(40, 46, 64), BorderSizePixel = 0, ZIndex = 8 }, box)
							corner(bar, 2)
							local fill = mk("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(70, 225, 255), BorderSizePixel = 0, ZIndex = 9 }, bar)
							corner(fill, 2)
							local xb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, bh - 4), Size = UDim2.fromOffset(40, 20), BackgroundTransparency = 1, Text = "Close", Font = FONTB, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 9 }, box)
							local snd
							if m.audio then
								snd = Instance.new("Sound")
								snd.SoundId, snd.Volume, snd.Looped = "rbxassetid://" .. m.audio, 0.6, false
								snd.Parent = box
							elseif m.audioUrl then
								local ok, id = pcall(function()
									local p = dir .. "/audio.mp3"
									if not isfile(p) then writefile(p, assert(fget(m.audioUrl))) end
									return gca()(p)
								end)
								if ok then
									snd = Instance.new("Sound")
									snd.SoundId, snd.Volume, snd.Looped = id, 0.6, false
									snd.Parent = box
								end
							end
							local files, busy, slotOf = {}, 0, {}
							local function path(i) return dir .. "/" .. i .. ".jpg" end
							local function have(i)
								if files[i] then return true end
								local ok, ex = pcall(isfile, path(i))
								if ok and ex then files[i] = true return true end
								return false
							end
							local playing, ended, closed = true, false, false
							local t0, shown, lastClock = os.clock(), -1, os.clock()
							local conn
							local function close()
								if closed then return end
								closed = true
								if conn then conn:Disconnect() end
								if snd then pcall(function() snd:Stop() snd:Destroy() end) end
								sh:Destroy()
							end
							xb.MouseButton1Click:Connect(function() click() close() end)
							sh.MouseButton1Click:Connect(function() end)
							view.MouseButton1Click:Connect(function()
								if ended then
									ended, shown, t0 = false, -1, os.clock()
									if snd then snd.TimePosition = 0 snd:Play() end
									return
								end
								playing = not playing
								if snd then if playing then snd:Play() else snd:Pause() end end
							end)
							local started = false
							conn = RunService.Heartbeat:Connect(function()
								if closed or not alive() then close() return end
								local now = os.clock()
								local dt = now - lastClock
								lastClock = now
								local idx = math.floor((now - t0) * m.fps)
								local cur = math.max(shown, 0)
								if not playing or ended then t0 = t0 + dt idx = shown end
								-- keep the next frames downloaded (3 at a time) and pre-loaded in their slots
								for i = cur, math.min(cur + 40, m.count - 1) do
									if busy >= 3 then break end
									if not have(i) and not files["d" .. i] then
										files["d" .. i] = true
										busy = busy + 1
										task.spawn(function()
											local jb = fget(frameUrl(m, i))
											if jb then pcall(writefile, path(i), jb) files[i] = true end
											files["d" .. i] = nil
											busy = busy - 1
										end)
									end
								end
								local budget = 2
								for i = cur, math.min(cur + N - 1, m.count - 1) do
									local s = slots[i % N + 1]
									if s.f ~= i and have(i) and budget > 0 then
										budget = budget - 1
										local okA, asset = pcall(function() return gca()(path(i)) end)
										if okA then s.im.Image = asset s.f = i s.im.ImageTransparency = 0.999 end
									end
								end
								if idx >= m.count then
									ended = true
									stat.Text = "Finished - tap the video to replay"
									fill.Size = UDim2.fromScale(1, 1)
									return
								end
								if idx > shown then
									local s = slots[idx % N + 1]
									local ready = s.f == idx
									if ready then pcall(function() ready = s.im.IsLoaded end) end
									if ready then
										local prev = slots[shown % N + 1]
										if shown >= 0 and prev ~= s then prev.im.ImageTransparency = 0.999 end
										s.im.ImageTransparency, s.im.ZIndex = 0, 9
										shown = idx
										if not started then started = true if snd then snd:Play() end end
										stat.Text = (playing and "Playing" or "Paused") .. "  " .. idx + 1 .. "/" .. m.count
										fill.Size = UDim2.fromScale(math.clamp((idx + 1) / m.count, 0, 1), 1)
									else
										t0 = t0 + dt            -- buffering: freeze the clock so picture and sound stay together
										if snd and started then snd:Pause() end
										stat.Text = "Buffering..."
									end
								elseif snd and started and playing and not snd.IsPlaying and not ended then
									snd:Play()
								end
								if snd and started and playing and math.abs(snd.TimePosition - shown / m.fps) > 0.5 then snd.TimePosition = shown / m.fps end
							end)
						end)
					end

					-- menu
					local menuF
					openMenu = function()
						if menuF and menuF.Parent then menuF:Destroy() menuF = nil return end
						menuF = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BG, BorderSizePixel = 0, ZIndex = 30 }, pg)
						local tt = lab(menuF, "Chat settings", 14, FONTK, TXT, UDim2.fromOffset(4, 0), UDim2.new(1, -70, 0, 24))
						local cl = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(56, 24), BackgroundColor3 = SURF2, Text = "Close", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, menuF)
						corner(cl, 12)
						cl.MouseButton1Click:Connect(function() click() menuF:Destroy() menuF = nil end)
						local sc = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 1, -30), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, menuF)
						mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
						local ord = 0
						local function nx() ord = ord + 1 return ord end
						local function hdr(t)
							local l = lab(sc, t, 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16))
							l.LayoutOrder = nx()
						end
						local function sw(txt, get, set)
							local f = mk("TextButton", { Size = UDim2.new(1, -6, 0, 34), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = nx() }, sc)
							corner(f, 10)
							lab(f, txt, 12, FONT, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -70, 1, 0))
							local pill = mk("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(38, 20), BorderSizePixel = 0 }, f)
							corner(pill, 10)
							local dot = mk("Frame", { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, pill)
							corner(dot, 7)
							local function paint()
								local on = get()
								pill.BackgroundColor3 = on and Color3.fromRGB(70, 225, 255) or Color3.fromRGB(70, 76, 92)
								dot.Position = on and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
							end
							paint()
							f.MouseButton1Click:Connect(function() click() set(not get()) saveSoon() paint() end)
						end
						local function btn(txt, fn)
							local b = mk("TextButton", { Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = SURF2, Text = txt, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = nx() }, sc)
							corner(b, 10)
							b.MouseButton1Click:Connect(function() click() fn(b) end)
							return b
						end
						hdr("NOTIFICATIONS")
						sw("Mute Global chat (no alerts, no sound)", function() return state.chatMuteG == true end, function(v) state.chatMuteG = v end)
						sw("Alert sound", function() return state.chatSnd ~= false end, function(v) state.chatSnd = v end)
						sw("Private message alerts", function() return state.chatDmOff ~= true end, function(v) state.chatDmOff = not v end)
						hdr("DISPLAY")
						sw("Auto translate (under the message)", function() return state.chatTr ~= false end, function(v) state.chatTr = v CH.sig = "" end)
						local TO = { "auto", "id", "en", "es", "pt", "fr", "de", "ru", "tr", "vi", "ja", "ko", "th", "zh", "ar", "hi" }
						local function toText()
							local t = state.chatTrTo or "auto"
							return "Translate to: " .. (t == "auto" and ("Auto (" .. CH.trTarget():upper() .. ")") or t:upper())
						end
						btn(toText(), function(b)
							local i = table.find(TO, state.chatTrTo or "auto") or 1
							state.chatTrTo = TO[i % #TO + 1]
							b.Text = toText()
							CH.sig = ""
							saveSoon()
						end)
						sw("Chat filter and AutoMod (hide rude words)", function() return state.chatFilter ~= false end, function(v) state.chatFilter = v CH.sig = "" end)
						hdr("BLOCKED CHAT")
						local function blockRow(text, order, unblock)
							local f = mk("Frame", { Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = SURF, LayoutOrder = order }, sc)
							corner(f, 10)
							lab(f, text, 12, FONT, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -80, 1, 0))
							local ub = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = SURF2, Text = "Unblock", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, f)
							corner(ub, 11)
							ub.MouseButton1Click:Connect(function() click() unblock() f:Destroy() CH.sig = "" end)
						end
						local function allow(nm)
							if CH.user and nm and nm ~= "user" then task.spawn(cfb, "DELETE", "chat/accept/" .. CH.user .. "/" .. tostring(nm)) end
						end
						local idBox = mk("TextBox", { Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Block chat by User ID (press Enter)", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, LayoutOrder = nx() }, sc)
						corner(idBox, 10)
						local idOrder = nx()
						idBox.FocusLost:Connect(function(enter)
							if not enter then return end
							local k = CH.uidKey((idBox.Text:gsub("%s", "")))
							if not k then U.note("Type a number User ID") return end
							if k == CH.uidKey(player.UserId) then U.note("That's your own ID") return end
							if CH.blockId[k] then U.note("Already blocked") return end
							CH.blockId[k] = "user"
							saveSoon()
							idBox.Text = ""
							CH.sig = ""
							blockRow("ID " .. k, idOrder, function() CH.setBlock(nil, k, false) end)
							U.note("Chat blocked for ID " .. k)
						end)
						for id, nm in pairs(CH.blockId) do
							blockRow((nm ~= "user" and ("@" .. tostring(nm) .. "  ") or "") .. "ID " .. id, nx(), function()
								CH.blockId[id] = nil
								saveSoon()
								allow(nm)
							end)
						end
						for nm in pairs(CH.block) do
							blockRow("@" .. tostring(nm), nx(), function() CH.setBlock(nm, nil, false) allow(nm) end)
						end
						if isCr then
							hdr("CREATOR")
							local EV = { { 3600, "1 hour" }, { 21600, "6 hours" }, { 86400, "1 day" }, { 259200, "3 days" }, { 604800, "7 days" }, { 2592000, "30 days" } }
							local function evName() for _, e in ipairs(EV) do if e[1] == CH.cfg.every then return e[2] end end return math.floor(CH.cfg.every / 3600) .. " h" end
							local function pushCfg()
								local _, ok = cfb("PUT", "chat/cfg", nil, { ac = CH.cfg.ac, every = CH.cfg.every, filter = CH.cfg.filter, bot = CH.cfg.bot, words = CH.cfg.words })
								if not ok then U.note("Not saved for everyone. Check the database rules.") end
							end
							sw("Auto clear Global chat", function() return CH.cfg.ac end, function(v) CH.cfg.ac = v task.spawn(pushCfg) CH.sig = "" end)
							local eb
							eb = btn("Clear every: " .. evName(), function()
								local ix = 1
								for i, e in ipairs(EV) do if e[1] == CH.cfg.every then ix = i end end
								CH.cfg.every = EV[ix % #EV + 1][1]
								eb.Text = "Clear every: " .. evName()
								task.spawn(pushCfg) CH.sig = ""
							end)
							local armed = false
							local cb
							cb = btn("Clear all Global messages now", function()
								if not armed then armed = true cb.Text = "Tap again to confirm" task.delay(3, function() armed = false if cb.Parent then cb.Text = "Clear all Global messages now" end end) return end
								armed = false
								cb.Text = "Clearing..."
								task.spawn(function() cfb("DELETE", "chat/global") CH.sig = "" loadThread(true) if cb.Parent then cb.Text = "Clear all Global messages now" end end)
							end)
							sw("Chat filter (hide rude words)", function() return CH.cfg.filter end, function(v) CH.cfg.filter = v task.spawn(pushCfg) CH.sig = "" end)
							sw("AutoMod bot deletes rude messages", function() return CH.cfg.bot end, function(v) CH.cfg.bot = v task.spawn(pushCfg) CH.sig = "" end)
							local wbox = mk("TextBox", { Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Add a blocked word (Enter)", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONT, TextSize = 12, TextColor3 = TXT, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nx() }, sc)
							corner(wbox, 10)
							mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, wbox)
							wbox.FocusLost:Connect(function(enter)
								if not enter then return end
								local w = wbox.Text:lower():gsub("[^%w]", "")
								if #w >= 3 then CH.cfg.words = (CH.cfg.words ~= "" and (CH.cfg.words .. ",") or "") .. w task.spawn(pushCfg) U.note("Word added") end
								wbox.Text = ""
							end)
							local abox = mk("TextBox", { Size = UDim2.new(1, -6, 0, 60), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Announcement text (pinned above chat + shown to everyone)", PlaceholderColor3 = DIM, ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, Font = FONT, TextSize = 12, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, BorderSizePixel = 0, LayoutOrder = nx() }, sc)
							corner(abox, 10)
							mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingRight = UDim.new(0, 8) }, abox)
							local DUR = { { 60, "1 min" }, { 600, "10 min" }, { 3600, "1 hour" }, { 86400, "1 day" } }
							local di = 2
							local db2
							db2 = btn("Stays pinned: " .. DUR[di][2], function() di = di % #DUR + 1 db2.Text = "Stays pinned: " .. DUR[di][2] end)
							local sb = btn("Send announcement", function()
								local t = abox.Text:gsub("^%s+", ""):gsub("%s+$", "")
								if t == "" then return end
								task.spawn(function()
									local ok = U.annSend(t, DUR[di][1])
									U.note(ok and "Announcement sent" or "Could not send announcement")
									if ok then abox.Text = "" end
								end)
							end)
							acc(sb)
							sb.TextColor3 = INK
						end
					end
				end
				layout()
				U.chatPage = pg
				pcall(function() if tPills["Chat"] then tPills["Chat"].Visible = false end end)
			end
		end

		-- ---------- Weld: aksi lewat PhysicsRepRootPart (port "urban1's universal GUI"; bug invisible diperbaiki) ----------
		-- BUG in the original script: Fling Target / Fling All sets Humanoid.MoveDirectionInternal = NaN every frame and NEVER restores it
		-- on stop -> our own character stays NaN = invisible / broken. Here it is always reset to 0 on stop (and on respawn).
		do
			U.stage()
			local pg = tPages["Annoy"]
			if pg then
				local C3n = Color3.fromRGB
				local W = { on = nil, spec = nil, tgt = nil, list = nil, done = {}, t0 = 0, saved = nil, nan = false, conns = {}, tracks = {}, cam = false }
				W.pr, W.prUsed = false, false
				function U.annoyOn() return W.on end
				local btns = {}
				local nameBox, spBox, statL
				local function shp(inst, prop, val)
					if type(sethiddenproperty) ~= "function" then return false end
					return (pcall(sethiddenproperty, inst, prop, val))
				end
				local function myParts()
					local c = player.Character
					local h = c and c:FindFirstChildOfClass("Humanoid")
					return c, h, h and h.RootPart
				end
				local function findPlayer(txt)
					txt = tostring(txt or ""):lower():gsub("%s+", "")
					if txt == "" then return nil end
					local best
					for _, p in ipairs(Players:GetPlayers()) do
						if p ~= player then
							local n, d = p.Name:lower(), (p.DisplayName or ""):lower()
							if n == txt or d == txt then return p end
							if not best and (n:find(txt, 1, true) or d:find(txt, 1, true)) then best = p end
						end
					end
					return best
				end
				local function paint()
					for k, b in pairs(btns) do
						local on = (W.on == k)
						b.BackgroundColor3 = on and TXT or SURF2
						b.TextColor3 = on and INK or TXT
					end
					if statL then
						statL.Text = W.on and ("Running: " .. tostring(W.on) .. (W.tgt and (" -> " .. W.tgt.DisplayName) or "")) or (type(sethiddenproperty) == "function" and "Idle" or "Idle  |  executor has no sethiddenproperty: plain CFrame mode (weaker)")
					end
				end
				-- ===== ENGINE (rewritten, 1 Heartbeat loop): all presets use the same flow =====
				local PULSE_ON, PULSE_OFF = 0.10, 0.12 -- seconds: stick to target / release (preset "cycle"), both short so it isn't gone for long
				local function rootOf(p)
					local ch = p and p.Character
					local r0 = ch and ch:FindFirstChild("HumanoidRootPart")
					if r0 and r0:IsDescendantOf(workspace) then return r0 end
				end
				local function setMassless(on)
					local c = player.Character
					if not c then return end
					if on then
						W.mass = {}
						for _, v in ipairs(c:GetDescendants()) do
							if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
								W.mass[v] = { v.Massless, v.CanCollide }
								v.Massless = true
								v.CanCollide = false
							end
						end
					else
						for v, o in pairs(W.mass or {}) do
							if v.Parent then pcall(function() v.Massless = o[1] v.CanCollide = o[2] end) end
						end
						W.mass = nil
					end
				end
				local function keepVisible()
					local c = player.Character
					if not c then return end
					for _, v in ipairs(c:GetDescendants()) do
						if v:IsA("BasePart") and v.LocalTransparencyModifier ~= 0 then v.LocalTransparencyModifier = 0 end
					end
				end
				local function attachTo(r0, tr)
					if not W.prUsed then return end
					shp(r0, "PhysicsRepRootPart", tr)
					pcall(function() r0.RootPriority = 127 end)
				end
				local function detach(r0)
					if not W.prUsed then return end
					if not shp(r0, "PhysicsRepRootPart", nil) then shp(r0, "PhysicsRepRootPart", r0) end
					pcall(function() r0.RootPriority = 0 end)
				end
				local function finite(v) return v.X == v.X and v.Y == v.Y and v.Z == v.Z and math.abs(v.X) < 1e6 and math.abs(v.Z) < 1e6 and math.abs(v.Y) < 1e6 end
				local function stop(msg)
					local s = W.s
					W.s, W.on = nil, nil
					if s then
						for _, c in ipairs(s.conns) do pcall(function() c:Disconnect() end) end
					end
					setMassless(false)
					local c, h, r = myParts()
					if r then
						detach(r)
						if s and s.saved and finite(r.Position) then
							r.CFrame = s.saved
							r.AssemblyLinearVelocity = Vector3.zero
							r.AssemblyAngularVelocity = Vector3.zero
						elseif h and not finite(r.Position) then
							h.Health = 0
						end
					end
					if h then
						pcall(function() h.Sit = false end)
						if s and s.spec and s.spec.ragdoll then pcall(function() h.PlatformStand = false h:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
						if s and s.cam then
							local cam = workspace.CurrentCamera
							if cam then cam.CameraSubject = h end
						end
					end
					for _, t in pairs(W.tracks) do pcall(function() t:Stop() end) end
					W.tracks = {}
					W.tgt = nil
					keepVisible()
					if msg then say(msg) end
					paint()
				end
				-- move to the next target (preset "all"); false when none are left
				local function nextTarget(s)
					local _, _, r = myParts()
					if r then detach(r) end
					s.attached, s.rep = false, nil
					if s.tgt then s.done[s.tgt] = true end
					for _, p in ipairs(s.list or {}) do
						if p.Parent and not s.done[p] and rootOf(p) then
							s.tgt, s.tt = p, os.clock()
							W.tgt = p
							return true
						end
					end
					return false
				end
				local OFF = { jump = Vector3.new(0, -3, 0) }
				local RO90 = CFrame.Angles(math.rad(90), 0, math.rad(-69))
				local function gz(sp)
					sp = tonumber(sp)
					if not sp then return 1 end
					if sp <= 1 then return 1.0 elseif sp >= 10 then return 0.35 end
					local t = (sp - 1) / 9
					t = 1 - (1 - t) * (1 - t)
					return 1.0 - 0.65 * t
				end
				local function held(k) return UserInputService:IsKeyDown(k) end
				-- jumpscare: appear close in front of the target, facing them (slightly "lunging" at the start), then return to the original position
				local function jsDyn(h, tr)
					local t = os.clock() - ((W.s and W.s.tt) or os.clock())
					local z = -(2.1 + math.max(0, 0.28 - t) * 16)
					return Vector3.new(0, 0.4, z), CFrame.Angles(0, math.rad(180), 0)
				end
				local PRE = {
					-- jump: from below the target rise quickly as if jumping (target gets pushed along), then return
					{ "jump", "Jump", { dur = 0.4, vel = Vector3.new(0, 110, 0), custom = function(h, tr, s, now)
						local k = math.clamp((now - s.tt) / 0.22, 0, 1)
						return CFrame.new(tr.Position.X, tr.Position.Y - 4 + 7.5 * k, tr.Position.Z) * RO90
					end } },
					-- nojump: ragdoll tiduran, tinggal teleport mengikuti target di atasnya
					{ "nojump", "NoJump", { cycle = true, ragdoll = true, po = Vector3.new(0, 2.8, -0.15), ro = CFrame.Angles(math.rad(-90), 0, 0) } },
					-- lift: tiduran di bawah target, naik pelan-pelan mengangkat dia
					{ "elevator", "Lift", { cycle = true, vel = Vector3.new(0, 7, 0), custom = function(h, tr, s, now)
						s.baseY = s.baseY or tr.Position.Y
						local y = s.baseY - 3.2 + math.min((now - s.tt) * 5, 80)
						return CFrame.new(tr.Position.X, y, tr.Position.Z) * CFrame.Angles(math.rad(-90), 0, math.rad(3.34))
					end } },
					{ "infjump", "InfJump", { cycle = true, po = Vector3.new(0, -5.75, 0) } },
					{ "carpet", "Magic Carpet", { cycle = true, po = Vector3.new(0, -3.6, 0), ro = CFrame.Angles(math.rad(-90), 0, 0) } },
					{ "headsit", "HeadSit", { cycle = true, po = Vector3.new(0, 3, 0.9), sit = true } },
					{ "platform", "Platform Fly", { cycle = true, po = Vector3.new(0, -4, 0), ro = CFrame.Angles(math.rad(-90), 0, 0) } },
					{ "jumpscare", "Jumpscare", { dyn = jsDyn, dur = 1.6 } },
					{ "speed", "SpeedBoost", { cycle = true, dyn = function() return Vector3.new(0, 0.7, gz(spBox and spBox.Text)) end } },
					{ "invert", "Invert Movement", { cycle = true, po = Vector3.new(0, 0.7, -0.8) } },
					{ "rocket", "Rocket", { po = Vector3.new(0, -3, 0), ro = RO90, dur = 0.55, vel = Vector3.new(0, 260, 0) } },
					{ "tpabove", "Loop TP Above", { po = Vector3.new(0, 6, 0), ro = CFrame.Angles(math.rad(-90), 0, 0) } },
					{ "bang", "Bang", { cycle = true, po = Vector3.new(0, 0, 1.1), bang = true } },
					{ "jsall", "Jumpscare All", { all = true, per = 1.2, dyn = jsDyn } },
					{ "slam", "Slam", { po = Vector3.new(0, 0.35, 0), dur = 4 } },
					{ "control", "Control (MOVE)", { cam = true, cycle = true, dyn = function(h, tr)
						-- movement direction (WASD / joystick) -> our body position around the target = push in that direction
						local md = h.MoveDirection
						local jump = held(Enum.KeyCode.Space) or h.Jump
						if jump then return Vector3.new(0, -3, 0), CFrame.Angles(math.rad(-90), 0, 0) end
						if md.Magnitude < 0.1 then return Vector3.new(0, -20, 0), CFrame.new() end
						local lc = tr.CFrame:VectorToObjectSpace(md)
						local fwd, side = -lc.Z, lc.X
						if math.abs(fwd) >= math.abs(side) then
							return (fwd > 0) and Vector3.new(0, 0.7, 0.5) or Vector3.new(0, 0.7, -0.5), CFrame.new()
						end
						return (side < 0) and Vector3.new(1.7, 0.7, 0) or Vector3.new(-1.7, 0.7, 0), CFrame.new()
					end } },
					{ "fling", "Fling Target (NaN)", { po = Vector3.new(0, 0, 0), nan = true, dur = 1 } },
					{ "flingall", "Fling All (NaN)", { all = true, per = 1.5, po = Vector3.new(0, 0, 0), nan = true } },
					{ "annoy", "Glue", { po = Vector3.new(0, 0, 0), cycle = true } },
				}
				local function start(key, spec)
					if W.s then stop() end
					local tp
					if not spec.all then
						tp = findPlayer(nameBox.Text)
						if not tp then say("Target not found") paint() return end
					end
					local c, h, r = myParts()
					if not (r and h) then say("Character not ready") return end
					local s = { key = key, spec = spec, saved = r.CFrame, t0 = os.clock(), tt = os.clock(), done = {}, conns = {}, attached = false }
					if spec.all then
						s.list = {}
						for _, p in ipairs(Players:GetPlayers()) do if p ~= player then s.list[#s.list + 1] = p end end
						if #s.list == 0 then say("No other players") paint() return end
						s.tgt = s.list[1]
					else
						s.tgt = tp
					end
					W.s, W.on, W.spec, W.tgt, W.done = s, key, spec, s.tgt, s.done
					W.prUsed = W.pr
					if W.pr then setMassless(true) end
					if spec.ragdoll then pcall(function() h.PlatformStand = true end) end
					if spec.cam or state.annoyCam ~= false then
						local cam = workspace.CurrentCamera
						local th = s.tgt.Character and s.tgt.Character:FindFirstChildOfClass("Humanoid")
						if cam and th then cam.CameraSubject = th s.cam = true end
					end
					if spec.bang then
						task.spawn(function()
							local cur = 1
							while W.s == s do
								local _, hh = myParts()
								if hh then
									for _, t in pairs(W.tracks) do pcall(function() t:Stop() end) end
									cur = (cur == 1) and 2 or 1
									local a = Instance.new("Animation")
									a.AnimationId = (cur == 1) and "rbxassetid://215262147" or "rbxassetid://185299570"
									local ok, t = pcall(function() return hh:LoadAnimation(a) end)
									if ok and t then W.tracks[cur] = t t:Play() end
								end
								task.wait(0.5)
							end
						end)
					end
					local fvT = 0
					local function frame()
						if W.s ~= s then return end
						local _, h2, r2 = myParts()
						if not (r2 and h2) or h2.Health <= 0 then stop("Stopped (you died / respawned)") return end
						local tpl = s.tgt
						if not (tpl and tpl.Parent) then
							if spec.all then if not nextTarget(s) then stop("Done") end else stop("Target left") end
							return
						end
						local tr = rootOf(tpl)
						if not tr then
							if spec.all and not tpl.Character then if not nextTarget(s) then stop("Done") end end
							return
						end
						local now = os.clock()
						if spec.per and now - s.tt >= spec.per then
							if not nextTarget(s) then stop("Done") end
							return
						end
						if spec.dur and now - s.tt >= spec.dur then stop() return end
						local po, ro = spec.po, spec.ro
						if spec.dyn then po, ro = spec.dyn(h2, tr) end
						local cf
						if spec.custom then cf = spec.custom(h2, tr, s, now)
						else cf = U.predCF(tr) * CFrame.new(po or Vector3.zero) * (ro or CFrame.new()) end
						if not finite(cf.Position) then return end
						-- stick / release: preset "cycle" alternates briefly, others stay stuck
						if W.prUsed then
							local want = true
							if spec.cycle and state.annoyPulse == true then want = ((now - s.t0) % (PULSE_ON + PULSE_OFF)) < PULSE_ON end
							if want then
								if s.rep ~= tr then attachTo(r2, tr) s.rep, s.attached = tr, true end
							elseif s.attached then
								detach(r2)
								s.rep, s.attached = nil, false
							end
						end
						r2.CFrame = cf
						s.r2, s.cf = r2, cf
						if not spec.noZero then
							-- default mode (Infinite Yield "carpet" method): pure CFrame + physical collision, without PhysicsRepRootPart
							r2.AssemblyLinearVelocity = (not W.prUsed and spec.vel) or Vector3.zero
							r2.AssemblyAngularVelocity = Vector3.zero
						end
						if spec.nan then
							-- safe fling (no NaN): spin the body inside the target
							r2.AssemblyAngularVelocity = Vector3.new(0, 4e4, 0)
							r2.AssemblyLinearVelocity = Vector3.new(0, 300, 0)
						end
						if spec.sit then h2.Sit = true end
					end
					s.conns[1] = RunService.Heartbeat:Connect(frame)
					-- cosmetic only on our side: make sure our own body is never transparent
					s.conns[2] = RunService.RenderStepped:Connect(function()
						if W.s ~= s then return end
						local now = os.clock()
						if s.r2 and s.cf and s.r2.Parent then pcall(function() s.r2.CFrame = s.cf end) end
						if now - fvT > 0.05 then fvT = now keepVisible() end
					end)
					paint()
				end
				bind(player.CharacterAdded, function()
					-- new character: make sure no NaN / PhysicsRep is left over from the old character
					task.delay(0.3, function()
						local _, h, r = myParts()
						if W.on then
							local key, spec = W.on, W.spec
							task.delay(0.4, function() if W.on == key then start(key, spec) end end)
						end
					end)
				end)
				function U.weldStop() stop() end
				-- safety net: own body position becomes NaN / very far away ("invisible" character) -> automatic respawn
				bind(RunService.Heartbeat, function()
					local _, hh, rr = myParts()
					if not (hh and rr) or hh.Health <= 0 then return end
					local q = rr.Position
					if q.X ~= q.X or q.Y ~= q.Y or q.Z ~= q.Z or math.abs(q.X) > 1e6 or math.abs(q.Z) > 1e6 or q.Y < -5e5 then
						if not (U.invisOn and U.invisOn()) then
							if W.on then stop() end
							hh.Health = 0
						end
					end
				end)

				-- ===== UI (English) =====
				lab(pg, "Annoy", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(0.4, 0, 0, 22))
				statL = lab(pg, "Idle", 10, FONTB, DIM, UDim2.new(0.4, 0, 0, 0), UDim2.new(0.6, 0, 0, 22), Enum.TextXAlignment.Right)
				statL.TextTruncate = Enum.TextTruncate.AtEnd
				nameBox = mk("TextBox", { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, -112, 0, 28), BackgroundColor3 = SURF, Text = "", PlaceholderText = "target (name / display)", PlaceholderColor3 = DIM, Font = FONTB, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false }, pg)
				corner(nameBox, 8)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, nameBox)
				local pick = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -54, 0, 26), Size = UDim2.fromOffset(54, 28), BackgroundColor3 = SURF2, Text = "PICK", Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(pick, 8)
				local stopB = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 26), Size = UDim2.fromOffset(50, 28), BackgroundColor3 = C3n(196, 58, 66), Text = "STOP", Font = FONTK, TextSize = 11, TextColor3 = WHITE, AutoButtonColor = false }, pg)
				corner(stopB, 8)
				stopB.MouseButton1Click:Connect(function() click() stop("Stopped") end)
				pick.MouseButton1Click:Connect(function()
					click()
					pick.Text = "..."
					local conn
					conn = UserInputService.InputBegan:Connect(function(input, gp)
						if gp then return end
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							conn:Disconnect()
							local tg = player:GetMouse().Target
							local m = tg and tg:FindFirstAncestorWhichIsA("Model")
							local pl = m and Players:GetPlayerFromCharacter(m)
							if pl and pl ~= player then nameBox.Text = pl.Name say("Target: " .. pl.DisplayName) else say("Nobody there") end
							pick.Text = "PICK"
						end
					end)
					task.delay(10, function() pcall(function() conn:Disconnect() end) pick.Text = "PICK" end)
				end)
				local plist = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 92), BackgroundColor3 = SURF, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
				corner(plist, 8)
				mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, plist)
				local lastSig = ""
				local function renderPl()
					local sg = ""
					for _, p in ipairs(Players:GetPlayers()) do sg = sg .. p.UserId .. "," end
					if sg == lastSig then return end
					lastSig = sg
					for _, c in ipairs(plist:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
					local arr = {}
					for _, p in ipairs(Players:GetPlayers()) do if p ~= player then arr[#arr + 1] = p end end
					table.sort(arr, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
					for i, p in ipairs(arr) do
						local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = "  " .. p.DisplayName .. "  @" .. p.Name, Font = FONTB, TextSize = 11, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, LayoutOrder = i }, plist)
						b.MouseButton1Click:Connect(function() click() nameBox.Text = p.Name end)
					end
				end
				renderPl()
				bind(Players.PlayerAdded, function() task.defer(renderPl) end)
				bind(Players.PlayerRemoving, function() task.delay(0.1, renderPl) end)
				spBox = mk("TextBox", { Position = UDim2.fromOffset(0, 154), Size = UDim2.new(0.4, -4, 0, 26), BackgroundColor3 = SURF, Text = "5", PlaceholderText = "speed 1-10", PlaceholderColor3 = DIM, Font = FONTB, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false }, pg)
				corner(spBox, 8)
				spBox:GetPropertyChangedSignal("Text"):Connect(function()
					local t = spBox.Text:gsub("[^%d%.]", "")
					if t ~= spBox.Text then spBox.Text = t end
				end)
				local simB = mk("TextButton", { Position = UDim2.new(0.4, 0, 0, 154), Size = UDim2.new(0.6, 0, 0, 26), BackgroundColor3 = SURF2, Text = "Max simulation radius: OFF", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(simB, 8)
				local sim = false
				simB.MouseButton1Click:Connect(function()
					click()
					sim = not sim
					simB.Text = "Max simulation radius: " .. (sim and "ON" or "OFF")
					simB.BackgroundColor3, simB.TextColor3 = sim and TXT or SURF2, sim and INK or TXT
				end)
				bind(RunService.Heartbeat, function()
					if sim then
						pcall(function() player.SimulationRadius = 99999 player.MaximumSimulationRadius = 99999 end)
						pcall(function() if setsimulationradius then setsimulationradius(99999) end end)
					end
				end)
				local grid = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 186), Size = UDim2.new(1, 0, 1, -186), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
				mk("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 30), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
				local prB = mk("TextButton", { BackgroundColor3 = SURF2, Text = "Weld mode (PhysicsRep): OFF", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 0 }, grid)
				corner(prB, 8)
				prB.MouseButton1Click:Connect(function()
					click()
					W.pr = not W.pr
					prB.Text = "Weld mode (PhysicsRep): " .. (W.pr and "ON" or "OFF")
					prB.BackgroundColor3, prB.TextColor3 = W.pr and TXT or SURF2, W.pr and INK or TXT
					if W.s then say("Applies on next start") end
				end)
				for i, e in ipairs(PRE) do
					local b = mk("TextButton", { BackgroundColor3 = SURF2, Text = e[2], Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = i }, grid)
					corner(b, 8)
					btns[e[1]] = b
					b.MouseButton1Click:Connect(function()
						click()
						if W.on == e[1] then stop("Stopped") else start(e[1], e[3]) end
					end)
				end
				local hint = lab(grid, "Default: Infinite-Yield carpet style (pure CFrame + physical contact, no invisible). Weld mode ON: your body is attached to the target's physics (can make you flicker). More stable if the target holds a tool / is in shiftlock. MOVE (Players tab) = Control.", 9, FONT, DIM, nil, UDim2.new(1, 0, 0, 56))
				hint.TextWrapped = true hint.LayoutOrder = 999
				restyle[#restyle + 1] = paint
				paint()
			end
		end

		-- ---------- Visual (catalog di dalam UI renVersal, client-only) ----------
		do
			U.stage()
			local pg = tPages["Visual"]
			local CL = U.ccatLive
			if pg and CL then
				local C3n = Color3.fromRGB
				local CATS = { "Featured", "Hats", "Hair", "Heads", "Shirts", "Pants", "TShirts", "Accessories", "Bundles", "Animations", "Gear", "Face", "Back", "Shoulder", "Waist" }
				local CATL = { Featured = "Featured", Hats = "Hats", Hair = "Hair", Heads = "Heads", Shirts = "Shirts", Pants = "Pants", TShirts = "TShirts", Accessories = "Accessories", Bundles = "Character", Animations = "Animation", Gear = "Gear", Face = "Face", Back = "Back", Shoulder = "Shoulder", Waist = "Waist" }
				local st = { cat = "Featured", mode = "live", q = "", pages = nil, busy = false, gen = 0, sort = "Popular", price = "Paid", total = 0, byCreator = false, creator = nil, cache = {} }
				lab(pg, "Visual", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(0.5, 0, 0, 22))
				local cnt = lab(pg, "0 used", 10, FONTB, DIM, UDim2.new(0.5, 0, 0, 0), UDim2.new(0.5, 0, 0, 22), Enum.TextXAlignment.Right)
				-- search row
				local box = mk("TextBox", {
					Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, -92, 0, 30), BackgroundColor3 = SURF,
					Text = "", PlaceholderText = "search catalog item / Asset ID", PlaceholderColor3 = MUTE or DIM,
					Font = FONT, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
				}, pg)
				corner(box, 9)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, box)
				local goB = acc(mk("TextButton", { Position = UDim2.new(1, -86, 0, 26), Size = UDim2.fromOffset(40, 30), Text = "SEARCH", Font = FONTK, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, pg))
				corner(goB, 9)
				local rsB = mk("TextButton", { Position = UDim2.new(1, -42, 0, 26), Size = UDim2.fromOffset(42, 30), BackgroundColor3 = SURF, Text = "RESET", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(rsB, 9)
				-- chip kategori (geser)
				local sortB = mk("TextButton", { Position = UDim2.fromOffset(0, 62), Size = UDim2.new(0.3, -3, 0, 24), BackgroundColor3 = SURF, Text = "Sort: Popular", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(sortB, 8)
				local priceB = mk("TextButton", { Position = UDim2.new(0.3, 1, 0, 62), Size = UDim2.new(0.3, -3, 0, 24), BackgroundColor3 = SURF, Text = "Filter: Paid", Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, pg)
				corner(priceB, 8)
				st.crBox = mk("TextBox", { Position = UDim2.new(0.6, 3, 0, 62), Size = UDim2.new(0.4, -3, 0, 24), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search by creators", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = FONTB, TextSize = 10, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left }, pg)
				corner(st.crBox, 8)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, st.crBox)
				local chipBar = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 92), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X }, pg)
				mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, chipBar)
				local chips = {}
				local function styleChips()
					for k, b in pairs(chips) do
						local on = (k == st.cat and (st.mode == "live" or st.mode == "inv")) or (k == "@aura" and st.mode == "aura") or (k == "@saved" and st.mode == "saved") or (k == "@inv" and st.mode == "inv") or (k == "@worn" and st.mode == "worn") or (k == "@fav" and st.mode == "fav") or (k == "@ltd" and st.cat == "Limited" and st.mode == "live") or (k == "@preset" and st.mode == "preset")
						b.BackgroundColor3 = on and TXT or SURF
						b.TextColor3 = on and INK or DIM
						if k == "@inv" then b.TextColor3 = C3n(70, 225, 255) b.BackgroundColor3 = on and C3n(14, 58, 72) or SURF
						elseif k == "@ltd" then b.TextColor3 = C3n(255, 200, 62) b.BackgroundColor3 = on and C3n(72, 52, 6) or SURF end
					end
				end
				-- grid
				local grid = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 124), Size = UDim2.new(1, 0, 1, -124), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pg)
				local gl = mk("UIGridLayout", { CellSize = UDim2.new(0.333, -6, 0, 132), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
				mk("UIPadding", { PaddingBottom = UDim.new(0, 40) }, grid)
				local status = lab(grid, "", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 40), Enum.TextXAlignment.Center)
				status.TextWrapped = true
				status.LayoutOrder = 1e6 + 1
				local moreB = mk("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, Text = "Load again", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, Visible = false, LayoutOrder = 1e6 + 2 }, grid)
				corner(moreB, 9)
				local cards, nOrd = {}, 0
				local function refreshCount()
					local n = 0
					for _ in pairs(U.ccat.on or {}) do n = n + 1 end
					cnt.Text = n .. " used"
					cnt.Text = U.loc and U.loc(cnt.Text) or cnt.Text
				end
				local function paintCards()
					for key, c in pairs(cards) do
						local on = U.ccat.on and U.ccat.on[key] ~= nil
						c.stroke.Color = on and C3n(90, 230, 170) or C3n(40, 46, 60)
						c.stroke.Thickness = on and 2 or 1
						c.tag.Visible = on
					end
					refreshCount()
				end
				local function clearGrid()
					for _, c in pairs(cards) do pcall(function() c.f:Destroy() end) end
					cards, nOrd = {}, 0
				end
				local VX = {}
				-- hover (mouse) or press and hold (finger): your avatar wearing that item, playing Roblox's two default idles
				local PV = { tok = 0 }
				do
					local ACC = { [8] = "Hat", [41] = "Hair", [42] = "Face", [43] = "Neck", [44] = "Shoulder", [45] = "Front", [46] = "Back", [47] = "Waist", [64] = "TShirt", [65] = "Shirt", [66] = "Pants", [67] = "Jacket", [68] = "Sweater", [69] = "Shorts", [70] = "LeftShoe", [71] = "RightShoe", [72] = "DressSkirt", [76] = "Eyebrow", [77] = "Eyelash" }
					local FIELD = { [2] = "GraphicTShirt", [11] = "Shirt", [12] = "Pants", [17] = "Head", [18] = "Face", [27] = "Torso", [28] = "RightArm", [29] = "LeftArm", [30] = "LeftLeg", [31] = "RightLeg", [79] = "Head" }
					local IDLE1, IDLE2 = "rbxassetid://507766388", "rbxassetid://507766666"
					local base
					local function addAcc(d, id, typ)
						local kind = Enum.AccessoryType[ACC[typ]]
						local layered = typ >= 64
						local list = {}
						for _, a in ipairs(d:GetAccessories(true)) do
							if a.AccessoryType ~= kind then list[#list + 1] = a end
						end
						list[#list + 1] = { AssetId = id, AccessoryType = kind, IsLayered = layered, Order = layered and (#list + 1) or nil }
						d:SetAccessories(list, true)
					end
					local function addAsset(d, id, typ)
						if ACC[typ] then addAcc(d, id, typ)
						elseif FIELD[typ] then
							d[FIELD[typ]] = id
							if typ == 18 then d.Head = 0 end
						end
					end
					local function dress(it)
						local players = game:GetService("Players")
						if not base then base = players:GetHumanoidDescriptionFromUserId(player.UserId) end
						local d = base:Clone()
						local anim, typ
						if it.kind == "Bundle" then
							local info = game:GetService("AssetService"):GetBundleDetailsAsync(it.id)
							local outfit
							for _, x in ipairs(info.Items or {}) do
								if x.Type == "UserOutfit" then outfit = x.Id break end
							end
							if outfit then
								local o = players:GetHumanoidDescriptionFromOutfitId(outfit)
								for _, f in ipairs({ "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Shirt", "Pants" }) do
									if o[f] ~= 0 then d[f] = o[f] end
								end
								local list = d:GetAccessories(true)
								for _, a in ipairs(o:GetAccessories(true)) do
									if a.IsLayered then a.Order = #list + 1 end
									list[#list + 1] = a
								end
								d:SetAccessories(list, true)
							end
						else
							typ = game:GetService("MarketplaceService"):GetProductInfo(it.id).AssetTypeId
							addAsset(d, it.id, typ)
							-- animation and emote items: play the item itself instead of the default idle
							if (typ >= 48 and typ <= 56) or typ == 61 then
								pcall(function()
									local o = game:GetObjects("rbxassetid://" .. it.id)[1]
									anim = o:IsA("Animation") and o or o:FindFirstChildWhichIsA("Animation", true)
								end)
							end
						end
						return d, anim and anim.AnimationId
					end
					local function clear()
						if PV.conn then PV.conn:Disconnect() PV.conn = nil end
						if PV.world then PV.world:ClearAllChildren() end
					end
					local function build()
						if PV.frame and PV.frame.Parent then return end
						local f = mk("Frame", { Size = UDim2.fromOffset(172, 240), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 60, Visible = false }, pg)
						corner(f, 12)
						mk("UIGradient", { Color = ColorSequence.new(C3n(46, 46, 50), C3n(8, 8, 10)), Rotation = 90 }, f)
						mk("UIStroke", { Color = C3n(255, 255, 255), Transparency = 0.75, Thickness = 1 }, f)
						local vf = mk("ViewportFrame", { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -30), BackgroundTransparency = 1, Ambient = C3n(170, 170, 175), LightColor = C3n(255, 255, 255), LightDirection = Vector3.new(-0.4, -0.7, 0.6), ZIndex = 61 }, f)
						PV.cam = mk("Camera", { FieldOfView = 32 }, vf)
						vf.CurrentCamera = PV.cam
						PV.world = mk("WorldModel", {}, vf)
						PV.name = mk("TextLabel", { Position = UDim2.new(0, 8, 1, -24), Size = UDim2.new(1, -16, 0, 18), BackgroundTransparency = 1, Font = FONTB, TextSize = 10, TextColor3 = C3n(255, 255, 255), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 62 }, f)
						PV.frame = f
					end
					function PV.hide(card)
						if card and PV.owner ~= card then return end
						PV.tok = PV.tok + 1
						PV.owner = nil
						if PV.frame then PV.frame.Visible = false end
						clear()
					end
					local function show(card, it, my)
						build()
						clear()
						-- open on the side away from the card, so the card stays visible
						local left = card.AbsolutePosition.X + card.AbsoluteSize.X / 2 > pg.AbsolutePosition.X + pg.AbsoluteSize.X / 2
						PV.frame.Position = left and UDim2.fromOffset(4, 124) or UDim2.new(1, -176, 0, 124)
						PV.frame.Visible = true
						PV.name.Text = "Loading preview..."
						local ok, d, own = pcall(dress, it)
						if PV.tok ~= my then return end
						local m = ok and U.ccatDummy(d, Enum.HumanoidRigType.R15)
						if PV.tok ~= my then if m then m:Destroy() end return end
						if not m then PV.name.Text = "Preview not available" return end
						clear()
						local root = m:FindFirstChild("HumanoidRootPart")
						if root then root.Anchored = true end
						m.Parent = PV.world
						m:PivotTo(CFrame.new())
						PV.name.Text = it.name or ("Item " .. it.id)
						local cf, size = m:GetBoundingBox()
						local dist = (size.Y / 2) / math.tan(math.rad(PV.cam.FieldOfView / 2)) * 1.12
						local t1, t2, nextAlt = nil, nil, os.clock() + 5
						pcall(function()
							local h = m:FindFirstChildOfClass("Humanoid")
							local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator", h)
							local function load(id)
								local a = Instance.new("Animation")
								a.AnimationId = id
								return animator:LoadAnimation(a)
							end
							t1 = load(own or IDLE1)
							t1.Looped = true
							t1:Play()
							if not own then
								t2 = load(IDLE2)
								t2.Looped = false
								t2.Priority = Enum.AnimationPriority.Movement
							end
						end)
						local born = os.clock()
						PV.conn = RunService.RenderStepped:Connect(function()
							if not (card.Parent and pg.Visible and card.AbsoluteSize.X > 0) then PV.hide() return end
							local a = math.sin((os.clock() - born) * 0.8) * 0.45
							PV.cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(math.sin(a) * dist, 0.3, -math.cos(a) * dist), cf.Position)
							if t2 and os.clock() > nextAlt then
								nextAlt = os.clock() + 9
								t2:Play(0.3)
							end
						end)
					end
					local function later(card, it, wait, touch)
						PV.tok = PV.tok + 1
						local my = PV.tok
						PV.owner = card
						task.delay(wait, function()
							if PV.tok ~= my or not card.Parent then return end
							if touch then PV.held = true end
							show(card, it, my)
						end)
					end
					function PV.bind(card, it)
						card.MouseEnter:Connect(function()
							if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then later(card, it, 0.3) end
						end)
						card.MouseLeave:Connect(function()
							if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then PV.hide(card) end
						end)
						card.InputBegan:Connect(function(input)
							if input.UserInputType ~= Enum.UserInputType.Touch then return end
							PV.held = false
							local from = input.Position
							later(card, it, 0.45, true)
							local c
							c = input.Changed:Connect(function()
								if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
									c:Disconnect()
									PV.hide(card)
								elseif (input.Position - from).Magnitude > 14 then
									PV.hide(card)
								end
							end)
						end)
						card.Destroying:Connect(function() PV.hide(card) end)
					end
				end
				local function addCard(it)
					local key = (it.kind == "Bundle" and "b" or "") .. tostring(it.id)
					if cards[key] then return end
					nOrd = nOrd + 1
					local f = mk("TextButton", { BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = nOrd }, grid)
					corner(f, 11)
					local sk = mk("UIStroke", { Color = C3n(40, 46, 60), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
					local img = mk("ImageLabel", { BackgroundColor3 = C3n(22, 26, 36), Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 84), Image = "", ScaleType = Enum.ScaleType.Fit }, f)
					do
						local tt = it.kind == "Bundle" and "BundleThumbnail" or "Asset"
						U.thumbQueue(img, { "rbxthumb://type=" .. tt .. "&id=" .. it.id .. "&w=150&h=150", "rbxthumb://type=" .. tt .. "&id=" .. it.id .. "&w=420&h=420" })
					end
					corner(img, 8)
					lab(f, it.name or ("Item " .. it.id), 10, FONTB, TXT, UDim2.fromOffset(6, 92), UDim2.new(1, -12, 0, 14)).TextTruncate = Enum.TextTruncate.AtEnd
					local pv = it.lowest or it.price
					local pr = (pv and pv > 0 and ("R$ " .. U.fmtNum(pv))) or (tostring(it.pstatus or ""):lower():find("off", 1, true) and "Off sale") or (it.live and "...") or (pv == 0 and "Free") or (it.creator and tostring(it.creator)) or (it.cat or "")
					local prL = lab(f, tostring(pr), 9, FONT, DIM, UDim2.fromOffset(6, 108), UDim2.new(1, -34, 0, 14))
					prL.TextTruncate = Enum.TextTruncate.AtEnd
					local tag = mk("TextLabel", { BackgroundColor3 = C3n(90, 230, 170), Position = UDim2.new(1, -30, 0, 8), Size = UDim2.fromOffset(22, 16), Text = "ON", Font = FONTK, TextSize = 9, TextColor3 = INK, Visible = false, ZIndex = 3 }, f)
					corner(tag, 6)
					cards[key] = { f = f, stroke = sk, tag = tag }
					do
						local bd = mk("TextLabel", { Position = UDim2.fromOffset(10, 72), Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C3n(200, 60, 60), Text = "", Font = FONTK, TextSize = 8, TextColor3 = WHITE, Visible = false, ZIndex = 4 }, f)
						corner(bd, 4)
						mk("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, bd)
						local function show(kind)
							if not kind or not bd.Parent then return end
							bd.Text = (kind == "LTD U" and "Limited U") or (kind == "LTD" and "Limited") or kind
							bd.TextSize = 7
							bd.Visible = true
							if kind == "LTD U" then bd.BackgroundColor3, bd.TextColor3 = C3n(255, 196, 40), C3n(30, 22, 0)
							elseif kind == "LTD" then bd.BackgroundColor3, bd.TextColor3 = C3n(176, 190, 214), C3n(16, 20, 30)
							else bd.BackgroundColor3, bd.TextColor3 = C3n(190, 50, 56), WHITE end
						end
						local ps = tostring(it.pstatus or ""):lower()
						show(it.restr or (it.cat == "Limited" and "LTD") or ((ps:find("off", 1, true)) and "OFF SALE" or nil))
						if it.live and U.ccatGetInfo then
							U.ccatGetInfo(it.id, it.kind == "Bundle" and "Bundle" or "Asset", function(info)
								if not (info and bd.Parent) then return end
								if info.IsLimitedUnique then show("LTD U")
								elseif info.IsLimited then show("LTD")
								elseif info.IsForSale == false then show("OFF SALE") end
								local txt, typ = U.priceFromInfo(info)
								if txt and prL.Parent then
									prL.Text = txt
									prL.TextColor3 = (typ == "free" and C3n(90, 230, 170)) or (typ == "off" and C3n(210, 120, 120)) or DIM
								elseif prL.Parent and prL.Text == "..." then
									prL.Text = it.creator and tostring(it.creator) or ""
								end
							end)
						end
					end
					do
						state.ccatFav = type(state.ccatFav) == "table" and state.ccatFav or {}
						local function favIdx()
							for i, x in ipairs(state.ccatFav) do if tostring(x.id) == tostring(it.id) and (x.kind == "Bundle") == (it.kind == "Bundle") then return i end end
						end
						local hb = mk("TextButton", { Position = UDim2.new(1, -26, 0, 104), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Text = "{i:heart}", Font = FONTK, TextSize = 15, TextColor3 = favIdx() and C3n(255, 84, 110) or C3n(96, 104, 122), AutoButtonColor = false, ZIndex = 4 }, f)
						hb.MouseButton1Click:Connect(function()
							click()
							local i = favIdx()
							if i then
								table.remove(state.ccatFav, i)
								hb.TextColor3 = C3n(96, 104, 122)
								U.note("Removed from Favorites")
							else
								table.insert(state.ccatFav, { id = it.id, name = it.name, kind = it.kind, cat = it.cat, price = it.price, creator = it.creator, restr = it.restr, pstatus = it.pstatus, live = true })
								hb.TextColor3 = C3n(255, 84, 110)
								U.note("Added to Favorites")
							end
							saveSoon()
							if st.mode == "fav" and st.favRefresh then st.favRefresh() end
						end)
					end
					local infB = mk("TextButton", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(24, 16), BackgroundColor3 = C3n(14, 16, 24), BackgroundTransparency = 0.1, Text = "VIEW", Font = FONTK, TextSize = 8, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 3 }, f)
					corner(infB, 6)
					infB.MouseButton1Click:Connect(function() click() if VX.detail then VX.detail(it, key) end end)
					PV.bind(f, it)
					f.MouseButton1Click:Connect(function()
						if PV.held then PV.held = false return end
						click()
						task.spawn(function()
							local ok, err = U.ccatToggle(it.id, key, it.name, it)
							if ok == false and err then U.note("Failed: " .. tostring(err)) end
							paintCards()
						end)
					end)
				end
				local function setStatus(t) status.Text = t or "" end
				local function loadPreset()
					clearGrid()
					st.pages = nil
					moreB.Visible = false
					local qq = st.q:lower()
					for _, it in ipairs(CL.presets) do
						if (st.cat == "All" or it.cat == st.cat) and (qq == "" or it.name:lower():find(qq, 1, true)) then addCard(it) end
					end
					if type(state.ccatCustom) == "table" then
						for _, it in ipairs(state.ccatCustom) do if st.cat == "All" or it.cat == st.cat then addCard(it) end end
					end
					setStatus(nOrd == 0 and "Empty. Type a keyword, then press SEARCH to search the Roblox catalog." or "")
					paintCards()
				end
				local function ckey()
					return table.concat({ st.cat, st.q, st.sort, st.price, tostring(st.creator or "") }, "|")
				end
				local function loadLive(more)
					if more and st.busy then return end
					st.busy = true
					st.gen = st.gen + 1
					local g = st.gen
					if U.waiting then U.waiting(grid, function() return not st.busy end, more and 6 or 12) end
					task.spawn(function()
						local fin = false
						local ent = st.ent
						local function put(it)
							if st.creator and it.creator and not tostring(it.creator):lower():find(st.creator:lower(), 1, true) then return end
							addCard(it)
							if ent then ent.items[#ent.items + 1] = it end
						end
						if more and st.pages then
							local items
							items, fin = CL.nxt(st.pages, st.cat)
							if g ~= st.gen then return end
							for _, it in ipairs(items or {}) do put(it) end
						else
							clearGrid()
							moreB.Text = "Load again"
							st.retry = false
							local ck = ckey()
							local hit = st.cache[ck]
							if hit and #hit.items > 0 and os.clock() - hit.t < 900 then
								-- already loaded: show from cache (don't ask Roblox again, no rate limit)
								st.ent, ent = hit, hit
								st.pages, fin = hit.pages, hit.fin
								for _, it in ipairs(hit.items) do addCard(it) end
							else
								st.ent, ent = nil, nil
								setStatus("Loading...")
								local pages, first
								for try = 1, 4 do
									pages, first = CL.open(st.cat, st.q, st.sort, st.creator and "All" or st.price, st.creator)
									if g ~= st.gen then return end
									if pages then break end
									setStatus("Loading... (retry " .. try .. ")")
									task.wait(0.8 * try)
									if g ~= st.gen then return end
								end
								if pages then
									st.pages = pages
									ent = { pages = pages, items = {}, fin = false, t = os.clock() }
									st.ent = ent
									st.cache[ck] = ent
									for _, it in ipairs(first or {}) do put(it) end
								else
									st.pages = nil
									local its, e = U.ccatSearch(st.q, 60)
									if g ~= st.gen then return end
									fin = true
									for _, it in ipairs(its or {}) do addCard(it) end
									if #(its or {}) == 0 then
										setStatus("Could not load (rate limited or blocked). Tap Retry.")
										st.retry = true
										moreB.Text = "Retry"
										moreB.Visible = true
										st.busy = false
										return
									end
								end
							end
						end
						-- fill more of the screen: keep fetching the next pages until enough (max 4 extra pages)
						local extra = 0
						while st.pages and not fin and nOrd < 90 and extra < (st.creator and 10 or 4) and g == st.gen do
							local items
							items, fin = CL.nxt(st.pages, st.cat)
							if g ~= st.gen then return end
							for _, it in ipairs(items or {}) do put(it) end
							extra = extra + 1
							if #(items or {}) == 0 and not fin then break end
						end
						if g ~= st.gen then return end
						if ent then ent.fin = fin end
						if nOrd > 0 then setStatus("") elseif st.pages then setStatus("Could not find matched item") end
						st.fin = fin
						moreB.Visible = st.pages ~= nil and not fin
						paintCards()
						st.busy = false
					end)
				end
				grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
					if st.busy or st.mode ~= "live" or not st.pages or st.fin then return end
					if grid.CanvasPosition.Y + grid.AbsoluteWindowSize.Y >= grid.AbsoluteCanvasSize.Y - 120 then loadLive(true) end
				end)
				-- mode aura
				local function loadAura()
					clearGrid()
					moreB.Visible = false
					setStatus("")
					local A = U.ccatAuras or {}
					local cur = U.ccat.auraStyle
					local function mark()
						for k, c in pairs(cards) do
							local on = (cur == k)
							c.stroke.Color = on and C3n(90, 230, 170) or C3n(40, 46, 60)
							c.stroke.Thickness = on and 2 or 1
							c.tag.Visible = on
						end
					end
					for _, a in ipairs(A) do
						nOrd = nOrd + 1
						local f = mk("TextButton", { BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = nOrd }, grid)
						corner(f, 11)
						local sk = mk("UIStroke", { Color = C3n(40, 46, 60), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
						local orb = mk("Frame", { Position = UDim2.new(0.5, -22, 0, 14), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = a.c1 or C3n(255, 255, 255) }, f)
						corner(orb, 22)
						mk("UIGradient", { Color = ColorSequence.new(a.c1 or C3n(255, 255, 255), a.c2 or a.c1 or C3n(255, 255, 255)), Rotation = 45 }, orb)
						lab(f, a.name, 11, FONTB, TXT, UDim2.fromOffset(6, 68), UDim2.new(1, -12, 0, 16), Enum.TextXAlignment.Center).TextTruncate = Enum.TextTruncate.AtEnd
						lab(f, string.rep("{i:star}", a.rar or 1), 11, FONT, a.c2 or DIM, UDim2.fromOffset(6, 86), UDim2.new(1, -12, 0, 14), Enum.TextXAlignment.Center)
						local tag = mk("TextLabel", { BackgroundColor3 = C3n(90, 230, 170), Position = UDim2.new(1, -30, 0, 8), Size = UDim2.fromOffset(22, 16), Text = "ON", Font = FONTK, TextSize = 9, TextColor3 = INK, Visible = false }, f)
						corner(tag, 6)
						cards[a.key] = { f = f, stroke = sk, tag = tag }
						f.MouseButton1Click:Connect(function()
							click()
							if cur == a.key then cur = nil U.ccatStopAura() U.ccat.auraStyle = nil
							else cur = a.key if U.ccatSetAura then U.ccatSetAura(a.key) end end
							mark()
						end)
					end
					mark()
				end
				-- ===== VIEW: item details (creator, price, description), direct Buy, bundle contents (wear torso / legs / a single part only) =====
				do
					local dv, token = nil, 0
					function VX.hide() if dv then dv.Visible = false end end
					local function clearKids(o) for _, c in ipairs(o:GetChildren()) do c:Destroy() end end
					function VX.detail(it, key)
						token = token + 1
						local my = token
						if not dv then
							dv = mk("Frame", { Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 1, -62), BackgroundColor3 = SURF, ZIndex = 20, Visible = false }, pg)
							corner(dv, 12)
						end
						clearKids(dv)
						dv.Visible = true
						local isB = it.kind == "Bundle"
						local img = mk("ImageLabel", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(96, 96), BackgroundColor3 = C3n(22, 26, 36), Image = "", ScaleType = Enum.ScaleType.Fit, ZIndex = 21 }, dv)
						task.spawn(U.thumbLoad, img, { "rbxthumb://type=" .. (isB and "BundleThumbnail" or "Asset") .. "&id=" .. it.id .. "&w=420&h=420", "rbxthumb://type=" .. (isB and "BundleThumbnail" or "Asset") .. "&id=" .. it.id .. "&w=150&h=150" })
						corner(img, 10)
						local nm = lab(dv, it.name or "", 13, FONTK, TXT, UDim2.fromOffset(112, 8), UDim2.new(1, -120, 0, 36))
						nm.TextWrapped = true nm.TextYAlignment = Enum.TextYAlignment.Top nm.ZIndex = 21
						local cr = lab(dv, "...", 10, FONT, DIM, UDim2.fromOffset(112, 48), UDim2.new(1, -120, 0, 14))
						cr.ZIndex = 21
						local pr = lab(dv, "...", 12, FONTK, C3n(90, 230, 170), UDim2.fromOffset(112, 66), UDim2.new(1, -250, 0, 18))
						pr.ZIndex = 21
						local ds = lab(dv, "", 9, FONT, DIM, UDim2.fromOffset(8, 108), UDim2.new(1, -16, 0, 34))
						ds.TextWrapped = true ds.TextYAlignment = Enum.TextYAlignment.Top ds.ZIndex = 21 ds.TextTruncate = Enum.TextTruncate.AtEnd
						local function abtn(txt, xs, w, col, tcol)
							local b = mk("TextButton", { Position = UDim2.new(xs, xs == 0 and 8 or 3, 1, -36), Size = UDim2.new(w, -6, 0, 28), BackgroundColor3 = col, Text = txt, Font = FONTK, TextSize = 11, TextColor3 = tcol, AutoButtonColor = false, ZIndex = 21 }, dv)
							corner(b, 8)
							return b
						end
						local tryB = abtn("TRY", 0, 0.27, SURF2, TXT)
						local buyB = abtn("BUY", 0.27, 0.27, C3n(46, 170, 110), WHITE)
						local idB = abtn("COPY ID", 0.54, 0.24, SURF2, TXT)
						local clB = abtn("CLOSE", 0.78, 0.22, SURF2, TXT)
						idB.MouseButton1Click:Connect(function() click() copyText(tostring(it.id)) U.note("ID copied: " .. tostring(it.id)) end)
						local function paintTry() tryB.Text = (U.ccat.on and U.ccat.on[key]) and "REMOVE" or "TRY" end
						paintTry()
						tryB.MouseButton1Click:Connect(function()
							click()
							task.spawn(function()
								local ok, err = U.ccatToggle(it.id, key, it.name, it)
								if ok == false and err then U.note("Failed: " .. tostring(err)) end
								paintTry() paintCards()
							end)
						end)
						clB.MouseButton1Click:Connect(function() click() dv.Visible = false end)
						do
							local lgB = mk("TextButton", { Position = UDim2.new(1, -132, 0, 80), Size = UDim2.fromOffset(58, 22), BackgroundColor3 = SURF2, Text = "LOG", Font = FONTK, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 40 }, dv)
							corner(lgB, 8)
							lgB.MouseButton1Click:Connect(function()
								click()
								copyText(#U._clog > 0 and table.concat(U._clog, "\n") or "(no log yet - try wearing something first)")
								U.note("Wear log copied - paste it to me")
							end)
							local pvB = mk("TextButton", { Position = UDim2.new(1, -66, 0, 80), Size = UDim2.fromOffset(58, 22), BackgroundColor3 = SURF2, Text = "3D", Font = FONTK, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false, ZIndex = 40 }, dv)
							corner(pvB, 8)
							local pvP
							pvB.MouseButton1Click:Connect(function()
								click()
								if pvP and pvP.frame and pvP.frame.Parent then
									pvP.frame:Destroy() pvP = nil pvB.Text = "3D"
								else
									pvP = U.avPreview(dv, { pos = UDim2.fromOffset(6, 36), size = UDim2.new(1, -12, 1, -42), z = 30 })
									pvB.Text = "BACK"
								end
							end)
						end
						local canBuy = true
						buyB.MouseButton1Click:Connect(function()
							click()
							local url = "https://www.roblox.com/" .. (isB and "bundles/" or "catalog/") .. tostring(it.id)
							-- try the purchase prompt; the link is always copied automatically (if the game blocks the prompt, just open the link)
							if buyB.Text ~= "COPY LINK" and canBuy then pcall(U.ccatBuy, it.id, isB and "Bundle" or "Asset") end
							copyText(url)
							buyB.Text = "COPY LINK"
							U.note("Link copied")
						end)
						U.ccatGetInfo(it.id, isB and "Bundle" or "Asset", function(info)
							if my ~= token or not dv.Parent or not info then return end
							local creator = info.Creator and info.Creator.Name or "?"
							cr.Text = "by " .. tostring(creator)
							local price = tonumber(info.PriceInRobux)
							local ptxt, ptyp = U.priceFromInfo(info)
							if ptyp == "off" then
								pr.Text = ptxt canBuy = false buyB.BackgroundColor3 = C3n(70, 70, 80)
							elseif ptyp == "paid" then
								pr.Text = ptxt
							elseif ptyp == "free" then
								pr.Text = "Free" buyB.Text = "GET"
							else
								pr.Text = (price and price > 0) and ("R$ " .. U.fmtNum(price)) or "Free"
								if not (price and price > 0) then buyB.Text = "GET" end
							end
							ds.Text = tostring(info.Description or "")
						end)
						if isB then
							-- Linked Items: horizontal row right below the description (like the catalog game); tap a card = wear / remove a single part only
							local hd = lab(dv, "Linked Items  (tap one to wear only that part)", 10, FONTB, TXT, UDim2.fromOffset(8, 144), UDim2.new(1, -16, 0, 14))
							hd.ZIndex = 21
							local lst = mk("ScrollingFrame", { Position = UDim2.fromOffset(6, 160), Size = UDim2.new(1, -12, 1, -204), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ZIndex = 21 }, dv)
							mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, lst)
							local ld = lab(lst, "Loading...", 10, FONT, DIM, nil, UDim2.fromOffset(120, 20))
							ld.ZIndex = 22
							local SHORT = { Head = "Head", Torso = "Torso", LeftArm = "L-Arm", RightArm = "R-Arm", LeftLeg = "L-Leg", RightLeg = "R-Leg", Face = "Face" }
							U.ccatBundleItems(it.id, function(rows)
								if my ~= token or not dv.Parent then return end
								ld:Destroy()
								local n = 0
								for _, r in ipairs(rows) do
									if not r.outfit then
										n = n + 1
										local rk = (r.field and "p" or "") .. tostring(r.id)
										local card = mk("TextButton", { Size = UDim2.fromOffset(78, 92), BackgroundColor3 = SURF2, Text = "", AutoButtonColor = false, LayoutOrder = n, ZIndex = 22 }, lst)
										corner(card, 9)
										local cst = mk("UIStroke", { Color = C3n(90, 230, 170), Thickness = 2, Transparency = 1 }, card)
										local im = mk("ImageLabel", { Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(68, 58), BackgroundColor3 = C3n(22, 26, 36), Image = "rbxthumb://type=Asset&id=" .. r.id .. "&w=150&h=150", ScaleType = Enum.ScaleType.Fit, ZIndex = 23 }, card)
										corner(im, 7)
										if r.field and SHORT[r.field] then
											local tg = mk("TextLabel", { Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(0, 12), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C3n(14, 16, 24), BackgroundTransparency = 0.15, Text = SHORT[r.field], Font = FONTK, TextSize = 8, TextColor3 = WHITE, ZIndex = 25 }, card)
											corner(tg, 4)
											mk("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, tg)
										end
										local nl = lab(card, r.name or "", 8, FONTB, TXT, UDim2.fromOffset(4, 65), UDim2.new(1, -8, 0, 24))
										nl.TextWrapped = true nl.TextYAlignment = Enum.TextYAlignment.Top nl.TextTruncate = Enum.TextTruncate.AtEnd nl.ZIndex = 23
										local function paintCard()
											local on = U.ccat.on and U.ccat.on[rk]
											cst.Transparency = on and 0 or 1
										end
										paintCard()
										card.MouseButton1Click:Connect(function()
											click()
											task.spawn(function()
												local ok, err
												if r.field then ok, err = U.ccatWearPart({ id = r.id, name = r.name, field = r.field, key = rk })
												else ok, err = U.ccatToggle(r.id, rk, r.name) end
												if ok == false and err then U.note("Failed: " .. tostring(err)) end
												paintCard()
												paintCards()
											end)
										end)
									end
								end
								if n == 0 then lab(lst, "No separate items.", 10, FONT, DIM, nil, UDim2.fromOffset(140, 20)).ZIndex = 22 end
							end)
						end
					end
				end
				-- ===== SAVED: save catalog avatar, load again, auto-load =====
				local function loadSaved()
					clearGrid()
					moreB.Visible = false
					setStatus("Type a name in the search box, then tap + SAVE CURRENT. Saved avatars load automatically if Auto-load is ON.")
					local function gcard(title, sub, onClick, col)
						nOrd = nOrd + 1
						local f = mk("TextButton", { BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = nOrd }, grid)
						corner(f, 11)
						local sk = mk("UIStroke", { Color = col or C3n(40, 46, 60), Thickness = col and 2 or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
						local tl = lab(f, title, 11, FONTK, TXT, UDim2.fromOffset(6, 30), UDim2.new(1, -12, 0, 32), Enum.TextXAlignment.Center)
						tl.TextWrapped = true
						lab(f, sub or "", 9, FONT, DIM, UDim2.fromOffset(6, 72), UDim2.new(1, -12, 0, 14), Enum.TextXAlignment.Center)
						local tag = mk("TextLabel", { Visible = false, Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, Text = "" }, f)
						cards["s" .. nOrd] = { f = f, stroke = sk, tag = tag }
						f.MouseButton1Click:Connect(function() click() onClick() end)
						return f, tl
					end
					gcard("+ SAVE CURRENT", #U.ccatList() .. " items worn", function()
						local nmq = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
						local ok, res = U.ccatSaveAvatar(nmq)
						U.note(ok and ("Saved: " .. tostring(res)) or tostring(res))
						if ok then loadSaved() end
					end, C3n(90, 230, 170))
					gcard("Auto-load: " .. (state.ccatAuto == false and "OFF" or "ON"), "wear last avatar on join / respawn", function()
						state.ccatAuto = (state.ccatAuto == false)
						saveSoon()
						loadSaved()
					end)
					gcard("Cloud sync", CONFIG.PRESENCE_URL and "tap to sync with your account" or "needs the presence DB", function()
						task.spawn(function()
							local used = U.ccatCloudPull()
							U.ccatCloudPush()
							U.note(used and "Loaded avatars from cloud" or (CONFIG.PRESENCE_URL and "Cloud is up to date" or "Cloud sync needs CONFIG.PRESENCE_URL"))
							if alive() and st.mode == "saved" then loadSaved() end
						end)
					end)
					for i, sv in ipairs(state.ccatSaves or {}) do
						local f, tl = gcard(sv.name, #sv.items .. " items", function() U.ccatLoadAvatar(i) U.note("Loading " .. sv.name .. "...") end)
						if tl then tl.Position = UDim2.fromOffset(6, 82) tl.Size = UDim2.new(1, -12, 0, 26) tl.TextSize = 10 end
						for _, c in ipairs(f:GetChildren()) do if c:IsA("TextLabel") and c ~= tl and c.TextSize == 9 then c.Position = UDim2.fromOffset(6, 112) end end
						do
							local shown = 0
							for _, rec in ipairs(sv.items) do
								if shown >= 4 then break end
								local th
								if rec.kind == "Bundle" then th = "rbxthumb://type=BundleThumbnail&id=" .. rec.id .. "&w=150&h=150"
								elseif rec.kind == "Copy" then th = "rbxthumb://type=AvatarHeadShot&id=" .. rec.id .. "&w=150&h=150"
								elseif rec.kind ~= "Part" then th = "rbxthumb://type=Asset&id=" .. rec.id .. "&w=150&h=150" end
								if th then
									local cx, cy = shown % 2, math.floor(shown / 2)
									local im = mk("ImageLabel", { Position = UDim2.new(cx * 0.5, cx == 0 and 6 or 2, 0, 5 + cy * 38), Size = UDim2.new(0.5, -8, 0, 36), BackgroundColor3 = C3n(22, 26, 36), Image = "", ScaleType = Enum.ScaleType.Fit }, f)
									corner(im, 6)
									U.thumbQueue(im, { th })
									shown = shown + 1
								end
							end
						end
						local x = mk("TextButton", { Position = UDim2.new(1, -26, 0, 6), Size = UDim2.fromOffset(20, 18), BackgroundColor3 = C3n(130, 32, 42), Text = "X", Font = FONTK, TextSize = 10, TextColor3 = WHITE, AutoButtonColor = false, ZIndex = 3 }, f)
						corner(x, 6)
						x.MouseButton1Click:Connect(function() click() U.ccatDeleteAvatar(i) loadSaved() end)
					end
				end
				local function loadFav()
					clearGrid()
					moreB.Visible = false
					st.pages = nil
					for _, it in ipairs(type(state.ccatFav) == "table" and state.ccatFav or {}) do addCard(it) end
					setStatus(nOrd == 0 and "No favorites yet - tap the heart on any item." or "")
					paintCards()
				end
				st.favRefresh = function() if st.mode == "fav" then loadFav() end end
				-- ===== INVENTORY: only items you already own =====
				do
					local INV = {
						Hats = { "Hat" }, Hair = { "HairAccessory" }, Shirts = { "Shirt" }, Pants = { "Pants" }, TShirts = { "TShirt" },
						Accessories = { "NeckAccessory", "ShoulderAccessory", "FrontAccessory", "BackAccessory", "WaistAccessory" },
						Gear = { "Gear" }, Face = { "FaceAccessory" }, Back = { "BackAccessory" }, Shoulder = { "ShoulderAccessory" }, Waist = { "WaistAccessory" },
						Heads = { "Head", "DynamicHead" },
						Animations = { "IdleAnimation", "WalkAnimation", "RunAnimation", "JumpAnimation", "FallAnimation", "ClimbAnimation", "SwimAnimation" },
					}
					INV.Featured = { "Hat", "HairAccessory", "Shirt", "Pants", "TShirt", "NeckAccessory", "ShoulderAccessory", "FrontAccessory", "BackAccessory", "WaistAccessory", "FaceAccessory", "Gear" }
					function VX.loadInv(more)
						if more and (st.busy or not st.invPages) then return end
						st.busy = true
						st.gen = st.gen + 1
						local g = st.gen
						if not more then
							clearGrid()
							st.invPages = nil
							moreB.Visible = false
							if st.cat == "Bundles" then
								setStatus("Bundles are not listed in the inventory. Open a category (Hats, Shirts, Heads...) to see what you own.")
								st.busy = false
								return
							end
							setStatus("Loading your inventory...")
						end
						task.spawn(function()
							local qq = st.q:lower()
							local got = 0
							local function put(id, name)
								if qq == "" or tostring(name):lower():find(qq, 1, true) then addCard({ id = id, name = name, cat = st.cat }) got = got + 1 end
							end
							if not more then
								local list = {}
								for _, nm in ipairs(INV[st.cat] or INV.Featured) do
									local okE, e = pcall(function() return Enum.AvatarAssetType[nm] end)
									if okE and e then list[#list + 1] = e end
								end
								local okP, pages = pcall(function() return game:GetService("AvatarEditorService"):GetInventory(list) end)
								if okP and pages then st.invPages = pages end
								if not (okP and pages) then
									-- fallback: public inventory API (requires inventory not private)
									local names = {}
									for _, nm in ipairs(INV[st.cat] or INV.Featured) do names[#names + 1] = nm end
									local okH, body = pcall(function()
										return __rvT1_1.get("https://inventory.roblox.com/v2/users/" .. player.UserId .. "/inventory?assetTypes=" .. table.concat(names, ",") .. "&limit=100&sortOrder=Desc")
									end)
									local okJ, d = false, nil
									if okH then okJ, d = pcall(function() return HttpService:JSONDecode(body) end) end
									if okJ and type(d) == "table" and type(d.data) == "table" then
										for _, x in ipairs(d.data) do put(x.assetId, x.assetName or x.name or ("Item " .. tostring(x.assetId))) end
									else
										if g == st.gen then setStatus("Inventory unavailable (private or blocked).") st.busy = false end
										return
									end
								end
							end
							local loops = 0
							while st.invPages and g == st.gen and loops < 4 do
								loops = loops + 1
								local okC, items = pcall(function() return st.invPages:GetCurrentPage() end)
								if okC and type(items) == "table" then
									for _, x in ipairs(items) do
										local id = x.AssetId or x.assetId
										if id then put(id, x.Name or x.name or ("Item " .. tostring(id))) end
									end
								end
								local fin = true
								pcall(function() fin = st.invPages.IsFinished end)
								if fin then st.invPages = nil st.invFin = true break end
								local okA = pcall(function() st.invPages:AdvanceToNextPageAsync() end)
								if not okA then st.invPages = nil break end
							end
							if g ~= st.gen then return end
							moreB.Visible = st.invPages ~= nil
							setStatus(nOrd == 0 and "Nothing owned in this category." or "")
							paintCards()
							st.busy = false
						end)
					end
				end
				-- ===== WORN: remove one by one (accessories / clothing / body parts currently worn) =====
				function VX.loadWorn()
					clearGrid()
					moreB.Visible = false
					setStatus("Tap X to remove a single item from your avatar.")
					U.wornStash = U.wornStash or {}
					local function wcard(title, sub, id, onRemove, col)
						nOrd = nOrd + 1
						local f = mk("TextButton", { BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = nOrd }, grid)
						corner(f, 11)
						mk("UIStroke", { Color = col or C3n(40, 46, 60), Thickness = col and 2 or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
						if id then
							local img = mk("ImageLabel", { BackgroundColor3 = C3n(22, 26, 36), Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 84), Image = "", ScaleType = Enum.ScaleType.Fit }, f)
							corner(img, 8)
							U.thumbQueue(img, { "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150", "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420" })
						end
						lab(f, title, 10, FONTB, TXT, UDim2.fromOffset(6, 92), UDim2.new(1, -12, 0, 14)).TextTruncate = Enum.TextTruncate.AtEnd
						lab(f, sub or "", 9, FONT, DIM, UDim2.fromOffset(6, 108), UDim2.new(1, -12, 0, 14)).TextTruncate = Enum.TextTruncate.AtEnd
						local x = mk("TextButton", { Position = UDim2.new(1, -28, 0, 8), Size = UDim2.fromOffset(20, 18), BackgroundColor3 = C3n(130, 32, 42), Text = "X", Font = FONTK, TextSize = 10, TextColor3 = WHITE, AutoButtonColor = false, ZIndex = 3 }, f)
						corner(x, 6)
						x.MouseButton1Click:Connect(function() click() onRemove() VX.loadWorn() refreshCount() end)
						cards["w" .. nOrd] = { f = f, stroke = f:FindFirstChildOfClass("UIStroke"), tag = x }
					end
					-- those applied via catalog / body part / copy avatar
					local keys = {}
					for k in pairs(U.ccat.on or {}) do keys[#keys + 1] = k end
					table.sort(keys)
					for _, k in ipairs(keys) do
						local r = U.ccat.on[k]
						if r and not r.fallback then
							wcard(tostring(r.name or k), ((r.field and tostring(r.field) ~= "") and ("[" .. r.field .. "]")) or tostring(r.kind or "Item"), (r.kind ~= "Copy") and r.id or nil, function() U.ccatUnequip(k) end, C3n(90, 230, 170))
						end
					end
					-- avatar defaults (accessories, clothing) - can be removed and restored
					local ch = player.Character
					if ch then
						for _, o in ipairs(ch:GetChildren()) do
							if (o:IsA("Accessory") or o:IsA("Clothing") or o:IsA("ShirtGraphic")) and not o:GetAttribute("ccatKey") then
								local oid
								pcall(function()
									local mid = o:IsA("Accessory") and o:FindFirstChild("Handle") and (o.Handle:FindFirstChildWhichIsA("SpecialMesh") and o.Handle:FindFirstChildWhichIsA("SpecialMesh").MeshId or o.Handle.MeshId)
									oid = tostring(mid or o.ShirtTemplate or o.PantsTemplate or o.Graphic or ""):match("%d+")
								end)
								wcard(o.Name, o.ClassName, oid, function()
									U.wornStash[#U.wornStash + 1] = { inst = o, parent = ch }
									o.Parent = nil
								end)
							end
						end
					end
					if #U.wornStash > 0 then
						nOrd = nOrd + 1
						local f = mk("TextButton", { BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = nOrd }, grid)
						corner(f, 11)
						lab(f, "UNDO REMOVED", 11, FONTK, TXT, UDim2.fromOffset(6, 40), UDim2.new(1, -12, 0, 20), Enum.TextXAlignment.Center)
						lab(f, #U.wornStash .. " item(s)", 9, FONT, DIM, UDim2.fromOffset(6, 62), UDim2.new(1, -12, 0, 14), Enum.TextXAlignment.Center)
						cards["wu" .. nOrd] = { f = f, stroke = mk("UIStroke", { Color = C3n(40, 46, 60) }, f), tag = f }
						f.MouseButton1Click:Connect(function()
							click()
							for _, r in ipairs(U.wornStash) do pcall(function() if r.parent and r.parent.Parent then r.inst.Parent = r.parent end end) end
							U.wornStash = {}
							VX.loadWorn()
						end)
					end
					if nOrd == 0 then setStatus("Nothing to show - your character is not loaded.") end
				end
				local function reload()
					st.gen = st.gen + 1
					st.busy = false
					if VX.hide then VX.hide() end
					styleChips()
					if st.mode == "aura" then loadAura()
					elseif st.mode == "worn" then VX.loadWorn()
					elseif st.mode == "saved" then loadSaved()
					elseif st.mode == "fav" then loadFav()
					elseif st.mode == "preset" then if st.presetRender then st.presetRender() end
					elseif st.mode == "inv" then VX.loadInv(false)
					elseif st.mode == "live" then loadLive(false)
					else loadPreset() end
				end
				local function addChip(key, text, order)
					local b = mk("TextButton", { Size = UDim2.fromOffset(18 + #text * 6.5, 26), BackgroundColor3 = SURF, Text = text, Font = FONTB, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false, LayoutOrder = order }, chipBar)
					corner(b, 13)
					chips[key] = b
					return b
				end
				for i, k in ipairs(CATS) do
					addChip(k, CATL[k], i).MouseButton1Click:Connect(function()
						click()
						st.cat = k
						if st.preset then
							st.preset, st.creator, st.q = false, nil, ""
							box.Text = ""
							if st.crBox then st.crBox.Text = "" end
						end
						if k == "Featured" then st.inv = false end
						st.mode = st.inv and "inv" or "live"
						reload()
					end)
				end
				addChip("@aura", "Aura", 99).MouseButton1Click:Connect(function() click() st.inv = false st.mode = "aura" reload() end)
				addChip("@inv", "Inventory", -2).MouseButton1Click:Connect(function() click() st.inv = not st.inv st.mode = st.inv and "inv" or "live" reload() end)
				-- Presets: plain Roblox bundle choices already loaded in the background; shown immediately when the chip is pressed
				do
					local PRESET_KW = { "Boy", "Girl", "Blocky", "Robloxian", "Rthro", "Man", "Woman" }
					st.presetItems = {}
					local function renderPresets()
						if st.mode ~= "preset" or not alive() then return end
						clearGrid()
						moreB.Visible = false
						st.pages = nil
						-- kartu khusus: polos / botak
						nOrd = nOrd + 1
						local f = mk("TextButton", { BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = nOrd }, grid)
						corner(f, 11)
						mk("UIStroke", { Color = C3n(90, 230, 170), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
						lab(f, "Bald / plain", 12, FONTK, TXT, UDim2.fromOffset(6, 38), UDim2.new(1, -12, 0, 18), Enum.TextXAlignment.Center)
						lab(f, "removes hair, hats, shirt & face", 9, FONT, DIM, UDim2.fromOffset(8, 60), UDim2.new(1, -16, 0, 28), Enum.TextXAlignment.Center).TextWrapped = true
						f.MouseButton1Click:Connect(function()
							click()
							task.spawn(function()
								local ok, err = U.ccatBald()
								U.note(ok and "Plain avatar applied - Visual > Worn to undo" or tostring(err))
							end)
						end)
						for _, it in ipairs(st.presetItems) do addCard(it) end
						setStatus(st.presetBusy and ("Loading presets... " .. #st.presetItems .. " found") or (#st.presetItems == 0 and "Could not load presets (rate limited?). Tap Presets again." or ""))
						paintCards()
					end
					st.presetRender = renderPresets
					local function fetchPresets()
						if st.presetBusy or st.presetDone then return end
						st.presetBusy = true
						task.spawn(function()
							local seen = {}
							for _, kw in ipairs(PRESET_KW) do
								if not alive() then break end
								local pages, first
								for try = 1, 2 do
									local okP, pg2, f2 = pcall(CL.open, "Bundles", kw, "Popular", "All", "Roblox")
									if okP and pg2 then pages, first = pg2, f2 break end
									task.wait(1.2)
								end
								local c = 0
								for _, it in ipairs(first or {}) do
									if c >= 6 then break end
									local cr = it.creator and tostring(it.creator):lower() or "roblox"
									if cr == "roblox" and not seen[it.id] then seen[it.id] = true c = c + 1 table.insert(st.presetItems, it) end
								end
								pcall(renderPresets)
								task.wait(0.6)
							end
							st.presetBusy = false
							st.presetDone = #st.presetItems > 0
							pcall(renderPresets)
						end)
					end
					st.presetFetch = fetchPresets
					addChip("@preset", "{i:star} Presets", -1).MouseButton1Click:Connect(function()
						click()
						st.inv, st.preset, st.creator, st.q = false, false, nil, ""
						box.Text = ""
						if st.crBox then st.crBox.Text = "" end
						st.mode = "preset"
						reload()
						fetchPresets()
					end)
					-- load early as soon as the Visual tab is first opened
					local pre = false
					pg:GetPropertyChangedSignal("Visible"):Connect(function()
						if pg.Visible and not pre then pre = true task.delay(2.5, fetchPresets) end
					end)
					if pg.Visible then pre = true task.delay(4, fetchPresets) end
				end
				addChip("@worn", "Worn", 96).MouseButton1Click:Connect(function() click() st.inv = false st.mode = "worn" reload() end)
				addChip("@fav", "Favorites", 97.5).MouseButton1Click:Connect(function() click() st.inv = false st.preset = false st.mode = "fav" reload() end)
				addChip("@ltd", "Limited", 1.5).MouseButton1Click:Connect(function()
					click()
					st.inv, st.preset, st.creator, st.q = false, false, nil, ""
					box.Text = ""
					if st.crBox then st.crBox.Text = "" end
					st.cat, st.mode = "Limited", "live"
					reload()
				end)
				do
					local function glint(b, tint)
						b.ClipsDescendants = true
						local g = mk("Frame", { Size = UDim2.new(0, 9, 2, 0), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(-0.3, 0, 0.5, 0), Rotation = 22, BackgroundColor3 = tint, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 5 }, b)
						task.spawn(function()
							while alive() and g.Parent do
								g.Position = UDim2.new(-0.2, 0, 0.5, 0)
								local tw = TweenService:Create(g, TweenInfo.new(0.9, Enum.EasingStyle.Quad), { Position = UDim2.new(1.2, 0, 0.5, 0) })
								tw:Play()
								task.wait(3.2)
							end
						end)
					end
					glint(chips["@inv"], C3n(150, 245, 255))
					glint(chips["@ltd"], C3n(255, 232, 150))
				end
				addChip("@saved", "Saved", 98).MouseButton1Click:Connect(function() click() st.inv = false st.mode = "saved" reload() end)
				do
					local SORTL, PRL = CL.sorts, CL.prices
					local function idxOf(list, k) for i, x in ipairs(list) do if x.key == k then return i end end return 1 end
					sortB.MouseButton1Click:Connect(function()
						click()
						local i = idxOf(SORTL, st.sort) % #SORTL + 1
						st.sort = SORTL[i].key
						sortB.Text = SORTL[i].label
						if st.mode == "live" then reload() end
					end)
					priceB.MouseButton1Click:Connect(function()
						click()
						local i = idxOf(PRL, st.price) % #PRL + 1
						st.price = PRL[i].key
						priceB.Text = PRL[i].label
						if st.mode == "live" then reload() end
					end)
				end
				local function doSearch()
					click()
					local q = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
					st.q = q
					local id = tonumber(q)
					if id and #q >= 4 then
						-- direct Asset ID
						st.mode = "preset"
						clearGrid()
						local nm = "ID " .. q
						pcall(function() nm = game:GetService("MarketplaceService"):GetProductInfo(id).Name end)
						addCard({ id = id, name = nm, cat = "Custom" })
						setStatus("")
						paintCards()
						return
					end
					st.mode = st.inv and "inv" or "live"
					reload()
				end
				st.crBox.FocusLost:Connect(function(enter)
					local q = st.crBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
					if not enter and q == (st.creator or "") then return end
					st.creator = (q ~= "") and q or nil
					st.inv = false
					st.mode = "live"
					reload()
				end)
				goB.MouseButton1Click:Connect(doSearch)
				box.FocusLost:Connect(function(enter) if enter then doSearch() end end)
				moreB.MouseButton1Click:Connect(function() click() if st.mode == "inv" then VX.loadInv(true) elseif st.retry then st.retry = false loadLive(false) else loadLive(true) end end)
				rsB.MouseButton1Click:Connect(function()
					click()
					if U.ccatUnequipAll then U.ccatUnequipAll() end
					U.quiet("Visual di-reset")
					if st.mode == "aura" then loadAura() elseif st.mode == "worn" then VX.loadWorn() else paintCards() end
				end)
				U.ccat.onChange = function() if st.mode ~= "aura" and st.mode ~= "worn" then pcall(paintCards) end end
				local first = true
				pg:GetPropertyChangedSignal("Visible"):Connect(function()
					if pg.Visible and first then first = false reload() end
				end)
				if pg.Visible then first = false reload() end
			end
		end

		-- ---------- Reaction ----------
		do
			U.stage()
			local pg = tPages["Reaction"]
			if pg then
				lab(pg, "Reaction Test", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 22))
				local st = lab(pg, "Press START, wait for green, then click as fast as you can.", 11, FONT, DIM, UDim2.fromOffset(0, 26), UDim2.new(1, 0, 0, 36))
				st.TextWrapped = true
				local best = 9999
				local phase, t0 = "idle", 0
				local btn = acc(mk("TextButton", { Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 0, 120), Text = "START", Font = FONTK, TextSize = 22, TextColor3 = INK, AutoButtonColor = false }, pg))
				corner(btn, 12)
				btn.MouseButton1Click:Connect(function()
					click()
					if phase == "idle" or phase == "done" then
						phase = "wait"
						btn.Text = "Wait for green..."
						btn.BackgroundColor3 = C3(180, 60, 60)
						btn.TextColor3 = WHITE
						U.sfx("tick", 0.4)
						task.spawn(function()
							task.wait(1.2 + math.random() * 2.5)
							if phase ~= "wait" then return end
							phase = "go"
							t0 = os.clock()
							btn.Text = "CLICK!"
							btn.BackgroundColor3 = C3(50, 190, 90)
							U.sfx("go", 0.85)
						end)
					elseif phase == "wait" then
						phase = "idle"
						btn.Text = "Too fast! Try again"
						btn.BackgroundColor3 = SURF
						btn.TextColor3 = TXT
						U.sfx("bad", 0.7)
						task.delay(1, function() if phase == "idle" then btn.Text = "START" end end)
					elseif phase == "go" then
						local ms = math.floor((os.clock() - t0) * 1000)
						phase = "done"
						if ms < best then best = ms end
						btn.Text = ms .. " ms\nBest: " .. best .. " ms\n(click for more)"
						btn.BackgroundColor3 = SURF
						btn.TextColor3 = TXT
						U.sfx(ms < 250 and "win" or "ok", 0.85)
					end
				end)
			end
		end

		-- ---------- Memory ----------
		do
			U.stage()
			local pg = tPages["Memory"]
			if pg then
				lab(pg, "Memory Match (4×3)", 14, FONTK, TXT, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 22))
				local st = lab(pg, "Match the emoji pairs.", 11, FONT, DIM, UDim2.fromOffset(0, 24), UDim2.new(1, 0, 0, 18))
				local grid = mk("Frame", { Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 200), BackgroundTransparency = 1 }, pg)
				mk("UIGridLayout", { CellSize = UDim2.fromOffset(70, 54), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
				local icons = { "{i:apple}", "{i:citrus}", "{i:grape}", "{i:cherry}", "{i:star}", "{i:gem}" }
				local function newGame()
					for _, c in ipairs(grid:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
					local deck = {}
					for _, ic in ipairs(icons) do deck[#deck + 1] = ic deck[#deck + 1] = ic end
					for i = #deck, 2, -1 do local j = math.random(i) deck[i], deck[j] = deck[j], deck[i] end
					local open, lock, matched, first = {}, false, 0, nil
					for i, ic in ipairs(deck) do
						local b = mk("TextButton", { Size = UDim2.fromOffset(70, 54), BackgroundColor3 = SURF, Text = "?", Font = FONTK, TextSize = 20, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = i }, grid)
						corner(b, 8)
						local val, done = ic, false
						b:SetAttribute("v", val)
						b.MouseButton1Click:Connect(function()
							if lock or done or open[b] then return end
							click()
							U.sfx("flip", 0.45)
							b.Text = val
							open[b] = true
							if not first then first = b return end
							lock = true
							task.delay(0.45, function()
								if first:GetAttribute("v") == b:GetAttribute("v") then
									done = true
									first:SetAttribute("done", true)
									b.BackgroundColor3 = C3(50, 160, 90)
									first.BackgroundColor3 = C3(50, 160, 90)
									matched = matched + 1
									U.sfx("ok", 0.7)
									if matched >= 6 then
										st.Text = "Done! Click Reset."
										U.sfx("win", 0.9)
									end
								else
									b.Text, first.Text = "?", "?"
									open[b], open[first] = nil, nil
									U.sfx("bad", 0.55)
								end
								first, lock = nil, false
							end)
						end)
					end
					st.Text = "Match the emoji pairs."
				end
				local rs = acc(mk("TextButton", { Position = UDim2.fromOffset(0, 260), Size = UDim2.new(1, 0, 0, 30), Text = "Reset / Play again", Font = FONTB, TextSize = 12, TextColor3 = INK, AutoButtonColor = false }, pg))
				corner(rs, 8)
				rs.MouseButton1Click:Connect(function() click() newGame() end)
				newGame()
			end
		end

		-- ---------- util bersama: Bring Part & Combat ----------
		do
			local H = {}
			U.H = H
			local C3n = Color3.fromRGB
			function H.find(txt)
				txt = tostring(txt or ""):lower():gsub("%s+", "")
				if txt == "" then return nil end
				local best
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= player then
						local n, d = p.Name:lower(), (p.DisplayName or ""):lower()
						if n == txt or d == txt then return p end
						if not best and (n:find(txt, 1, true) or d:find(txt, 1, true)) then best = p end
					end
				end
				return best
			end
			function H.root(p)
				local c = p and p.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				local r = c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso"))
				if h and h.Health > 0 and r then return r, h end
			end
			function H.me()
				local c = player.Character
				local h = c and c:FindFirstChildOfClass("Humanoid")
				return c, h, h and h.RootPart
			end
			-- v4.28: every number / toggle / chip made through H remembers its value (state.ui in the config JSON) and restores it after the UI is built
			do
				local seen, reg, touched = {}, {}, {}
				local SKIP = { ["ON"] = true }
				function U.uiKey(text)
					local t = U.icoStrip and U.icoStrip(text) or tostring(text)
					seen[t] = (seen[t] or 0) + 1
					return t .. "#" .. seen[t]
				end
				function U.uiSave(k, v)
					if type(state.ui) ~= "table" then state.ui = {} end
					if type(v) == "number" and (v ~= v or math.abs(v) > 1e9) then return end
					touched[k] = true
					state.ui[k] = v
					saveSoon()
				end
				function U.uiReg(k, fn)
					reg[#reg + 1] = { k, fn }
				end
				function U.uiSkip(text) return SKIP[text] or tostring(text):find("^Click a player") ~= nil end
				function U.uiRestore(final)
					if type(state.ui) ~= "table" then return end
					for _, e in ipairs(reg) do
						local v = state.ui[e[1]]
						if v ~= nil and not touched[e[1]] then pcall(e[2], v) end
					end
				end
				task.delay(3, function() U.uiRestore() end)
				task.delay(10, function() U.uiRestore(true) end)
			end
			function H.header(parent, order, text)
				local l = lab(parent, text, 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16))
				l.LayoutOrder = order
				return l
			end
			function H.toggle(parent, order, text, init, cb, keep)
				local pk = (keep and not U.uiSkip(text)) and U.uiKey(text) or nil
				local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = order }, parent)
				corner(b, 8)
				lab(b, text, 11, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -66, 1, 0))
				local pill = mk("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(40, 18), BackgroundColor3 = SURF2, BorderSizePixel = 0 }, b)
				corner(pill, 9)
				local knob = mk("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = DIM, BorderSizePixel = 0 }, pill)
				corner(knob, 7)
				local on = init and true or false
				local function paint()
					pill.BackgroundColor3 = on and C3n(52, 178, 120) or SURF2
					knob.Position = on and UDim2.fromOffset(24, 2) or UDim2.fromOffset(2, 2)
					knob.BackgroundColor3 = on and WHITE or DIM
				end
				paint()
				b.MouseButton1Click:Connect(function() click() on = not on paint() cb(on) if pk then U.uiSave(pk, on) end end)
				H.lastRow = b
				if pk then U.uiReg(pk, function(v) if type(v) == "boolean" and v ~= on then on = v paint() cb(v) end end) end
				return function(v) on = v and true or false paint() end
			end
			function H.num(parent, order, text, get, set, lo, hi, step, dec, inf)
				local pk = U.uiKey(text)
				local set0 = set
				set = function(v) set0(v) U.uiSave(pk, v) end
				local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, LayoutOrder = order }, parent)
				corner(r, 8)
				lab(r, text, 11, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -160, 1, 0))
				local v = mk("TextBox", { Position = UDim2.new(1, -88, 0, 0), Size = UDim2.fromOffset(54, 30), BackgroundTransparency = 1, Text = "", Font = FONTK, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = true, TextXAlignment = Enum.TextXAlignment.Center, PlaceholderText = "" }, r)
				local function show()
					local c0 = get()
					if inf and c0 >= inf then v.Text = "\u{221E}"
					elseif lo > 0 and c0 >= hi then v.Text = "\u{221E}"
					else v.Text = (dec and string.format("%." .. dec .. "f", c0) or tostring(math.floor(c0 + 0.5))) end
				end
				if inf or lo > 0 then v.PlaceholderText = "0=\u{221E}" v.PlaceholderColor3 = DIM end
				show()
				-- tap the number -> type it yourself (numbers only, limited to min..max)
				v:GetPropertyChangedSignal("Text"):Connect(function()
					if v:IsFocused() then
						local t = v.Text:gsub("[^%d%.%-]", "")
						if t ~= v.Text then v.Text = t end
					end
				end)
				v.FocusLost:Connect(function()
					local n = tonumber(v.Text)
					if n then
						if inf and n <= 0 then set(inf)
						elseif n == 0 and lo > 0 then set(hi)
						else set(math.clamp(n, lo, hi)) end
					end
					show()
				end)
				for i, d in ipairs({ -1, 1 }) do
					local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, i == 1 and -92 or -6, 0.5, 0), Size = UDim2.fromOffset(26, 22), BackgroundColor3 = SURF2, Text = d < 0 and "-" or "+", Font = FONTK, TextSize = 14, TextColor3 = TXT, AutoButtonColor = false }, r)
					corner(b, 7)
					local function bump()
						local c0 = get()
						if inf and c0 >= inf then
							if d < 0 then set(hi) end
						elseif inf and d > 0 and c0 >= hi then set(inf)
						else set(math.clamp(c0 + d * step, lo, hi)) end
						show()
					end
					b.MouseButton1Click:Connect(function() click() bump() end)
					-- hold for fast repeat
					b.MouseButton1Down:Connect(function()
						local held = true
						local up
						up = b.MouseButton1Up:Connect(function() held = false if up then up:Disconnect() end end)
						task.delay(0.4, function() while held and alive() and b.Parent do bump() task.wait(0.06) end end)
					end)
				end
				H.lastRow = r
				U.uiReg(pk, function(v) if type(v) == "number" then set0(math.clamp(v, math.min(lo, inf or lo), math.max(hi, inf or hi))) show() end end)
				return show
			end
			function H.chips(parent, order, list, get, set)
				local pk = U.uiKey("chips:" .. tostring(list[1] and list[1][2]) .. "/" .. #list)
				local set0 = set
				set = function(v) set0(v) U.uiSave(pk, v) end
				-- chips wrap onto several lines so every option is visible without sideways scrolling
				local probe = Instance.new("UIListLayout")
				local wrapOK = pcall(function() probe.Wraps = true end)
				probe:Destroy()
				local sc
				if wrapOK then
					sc = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = order }, parent)
					local lay = mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
					lay.Wraps = true
				else
					sc = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, LayoutOrder = order }, parent)
					mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
				end
				local bs = {}
				local function paint()
					for k, b in pairs(bs) do
						b.BackgroundColor3 = (k == get()) and TXT or SURF2
						b.TextColor3 = (k == get()) and INK or TXT
					end
				end
				for i, e in ipairs(list) do
					local b = mk("TextButton", { Size = UDim2.fromOffset(#e[2] * 6 + 22, 26), BackgroundColor3 = SURF2, Text = e[2], Font = FONTB, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = i }, sc)
					corner(b, 13)
					bs[e[1]] = b
					b.MouseButton1Click:Connect(function() click() set(e[1]) paint() end)
				end
				paint()
				U.uiReg(pk, function(v)
					for _, e in ipairs(list) do
						if e[1] == v and get() ~= v then set0(v) paint() return end
					end
				end)
				return paint
			end
			function H.button(parent, order, text, cb, main)
				local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = main and TXT or SURF2, Text = text, Font = FONTK, TextSize = 11, TextColor3 = main and INK or TXT, AutoButtonColor = false, LayoutOrder = order }, parent)
				corner(b, 8)
				b.MouseButton1Click:Connect(function() click() cb(b) end)
				return b
			end
			-- sticky bar at the top of the page: scroller `sc` is shifted down, the bar contents (START/ON button + status) don't scroll
			function H.pin(pg, sc, h)
				local bar = mk("Frame", { Name = "RVPinBar", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -6, 0, h), BackgroundTransparency = 1, ZIndex = 5, ClipsDescendants = true }, pg)
				sc.Position = UDim2.fromOffset(0, h + 6)
				sc.Size = UDim2.new(1, 0, 1, -(h + 6))
				return bar
			end
			-- target picker: name field + PICK (tap a player on screen) + NEXT (switch to the next player)
			function H.picker(parent, order)
				local P = {}
				local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = order }, parent)
				local box = mk("TextBox", { Size = UDim2.new(1, -120, 1, 0), BackgroundColor3 = SURF, Text = "", PlaceholderText = "target (name / display)", PlaceholderColor3 = DIM, Font = FONTB, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, r)
				corner(box, 8)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
				local pk = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -60, 0, 0), Size = UDim2.fromOffset(54, 30), BackgroundColor3 = SURF2, Text = "PICK", Font = FONTK, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, r)
				corner(pk, 8)
				local nx = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(54, 30), BackgroundColor3 = SURF2, Text = "NEXT", Font = FONTK, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false }, r)
				corner(nx, 8)
				P.box = box
				function P.get() return H.find(box.Text) end
				nx.MouseButton1Click:Connect(function()
					click()
					local arr = {}
					for _, p in ipairs(Players:GetPlayers()) do if p ~= player then arr[#arr + 1] = p end end
					table.sort(arr, function(a, b) return a.Name:lower() < b.Name:lower() end)
					if #arr == 0 then return end
					local cur, idx = H.find(box.Text), 0
					for i, p in ipairs(arr) do if p == cur then idx = i end end
					box.Text = arr[idx % #arr + 1].Name
				end)
				pk.MouseButton1Click:Connect(function()
					click()
					pk.Text = "..."
					local conn
					conn = UserInputService.InputBegan:Connect(function(input, gp)
						if gp then return end
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							conn:Disconnect()
							local pl = H.tapPlayer(input.Position)
							if pl then box.Text = pl.Name end
							pk.Text = "PICK"
						end
					end)
					task.delay(10, function() pcall(function() conn:Disconnect() end) pk.Text = "PICK" end)
				end)
				return P
			end
			function H.tapPlayer(pos)
				local cam = workspace.CurrentCamera
				local ray = cam:ScreenPointToRay(pos.X, pos.Y)
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = { player.Character }
				local res = workspace:Raycast(ray.Origin, ray.Direction * 3000, rp)
				local m = res and res.Instance and res.Instance:FindFirstAncestorWhichIsA("Model")
				local pl = m and Players:GetPlayerFromCharacter(m)
				if pl and pl ~= player then return pl end
			end
			function H.shp(inst, prop, val)
				if type(sethiddenproperty) ~= "function" then return false end
				return (pcall(sethiddenproperty, inst, prop, val))
			end
		end

		-- ---------- Bring Part: pull parts to us / orbit / ring / blackhole / spiral / fling target ----------
		do
			U.stage()
			local top = tPages["Control Part"]
			local pg
			if top then
				-- combined "Control Part" tab: Shapes / Bring / Click sub-pages. Only ONE part engine is active at a time (U.PE), so they don't collide.
				U.PE = { stops = {}, cur = nil }
				U.cpStart, U.cpStop = {}, {}
				function U.PE.take(name)
					local old = U.PE.cur
					U.PE.cur = name
					if old and old ~= name then
						local f = U.PE.stops[old]
						if f then pcall(f) end
					end
				end
				function U.PE.free(name) if U.PE.cur == name then U.PE.cur = nil end end
				U.PE.bad = setmetatable({}, { __mode = "k" })
				-- part is truly loose: not anchored, its assembly is not anchored, and not connected (weld / joint / constraint) to an anchored part
				function U.PE.real(p)
					if not p:IsA("BasePart") or p:IsA("Terrain") or p.Anchored then return false end
					local cam = workspace.CurrentCamera
					if cam and p:IsDescendantOf(cam) then return false end
					if not p.CanCollide and not p.CanTouch and not p.CanQuery then return false end
					if p.Transparency >= 0.98 then return false end
					local mdl = p:FindFirstAncestorOfClass("Model")
					if mdl and mdl:FindFirstChildOfClass("Humanoid") then return false end
					local ar = p.AssemblyRootPart
					if ar and ar.Anchored then return false end
					local ok, conn = pcall(function() return p:GetConnectedParts(true) end)
					if ok and conn then
						for i = 1, math.min(#conn, 400) do
							if conn[i].Anchored then return false end
						end
					end
					return true
				end
				-- true = physics ownership is ours, false = held by another player / server (movement is visual only), nil = executor has no isnetworkowner
				function U.PE.ownState(p)
					if type(isnetworkowner) ~= "function" then return nil end
					local ok, r = pcall(isnetworkowner, p)
					if ok then return r and true or false end
					return nil
				end
				-- true = this part must be dropped from the list (persistently visual-only). Parts we once owned get a longer grace period.
				function U.PE.judge(sv, p, now, own)
					if own == nil then return false end
					if own then sv.vis0 = nil sv.owned = true return false end
					if state.feOnly == false then return false end
					sv.vis0 = sv.vis0 or now
					if now - sv.vis0 > (sv.owned and 45 or 3) then
						U.PE.bad[p] = now + 25
						return true
					end
					return false
				end
				-- ANTI FLING PART: loose parts owned by other players near us are made non-collide on our side (collisions are computed on our client, so they can't fling us)
				U.PE.apSaved = setmetatable({}, { __mode = "k" })
				U.PE.apSync = {}
				function U.PE.antiParts(on)
					state.antiParts = on and true or false
					if U.PE.apC then U.PE.apC:Disconnect() U.PE.apC = nil end
					if not on then
						for p, cc in pairs(U.PE.apSaved) do
							if p.Parent then pcall(function() p.CanCollide = cc end) end
						end
						U.PE.apSaved = setmetatable({}, { __mode = "k" })
						for _, f in ipairs(U.PE.apSync) do pcall(f, false) end
						return
					end
					local last = 0
					U.PE.apC = RunService.Stepped:Connect(function()
						local now = os.clock()
						if now - last < 0.12 then return end
						last = now
						local c = player.Character
						local r = c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
						if not r then return end
						local rp = OverlapParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						rp.FilterDescendantsInstances = { c }
						local ok, parts = pcall(function() return workspace:GetPartBoundsInRadius(r.Position, 90, rp) end)
						if not ok then return end
						for _, d in ipairs(parts) do
							if not d.Anchored and d.CanCollide and not U.PE.apSaved[d] and not d:IsA("Terrain") and U.PE.ownState(d) ~= true then
								local ar = d.AssemblyRootPart
								if not (ar and ar.Anchored) then
									U.PE.apSaved[d] = true
									pcall(function() U.PE.apSaved[d] = d.CanCollide d.CanCollide = false end)
								end
							end
						end
						for p, cc in pairs(U.PE.apSaved) do -- part is already far away: restore its collide
							if not p.Parent then U.PE.apSaved[p] = nil
							elseif (p.Position - r.Position).Magnitude > 150 then
								pcall(function() p.CanCollide = cc end)
								U.PE.apSaved[p] = nil
							end
						end
					end)
					for _, f in ipairs(U.PE.apSync) do pcall(f, true) end
				end
				function U.PE.addToggles(Hh, scr, o1, o2, o3)
					Hh.toggle(scr, o1, "Only parts I can truly move (drop visual-only parts)", state.feOnly ~= false, function(v) state.feOnly = v end, true)
					local setAp = Hh.toggle(scr, o2, "Anti-fling parts (noclip other players' loose parts)", state.antiParts == true, function(v) U.PE.antiParts(v) end)
					U.PE.apSync[#U.PE.apSync + 1] = setAp
					local o3b = o3 or (o2 + 0.5)
					Hh.header(scr, o3b + 0.02, "HOLD MODE (default: Anti-fall)")
					Hh.chips(scr, o3b + 0.04, U.PE.hold and U.PE.hold.MODES or { { "hybrid", "Anti-fall" } }, function() return U.PE.hold and U.PE.hold.mode() or "hybrid" end, function(v) state.holdMode = v saveSoon() end)
				end
				-- ===== SHARED PART-HOLDING ENGINE (used by Shapes, Bring and Click): one control method, "Ring Parts" style =====
				-- CanCollide off, part made light, held by AlignPosition + AlignOrientation (OneAttachment), VectorForce cancels gravity,
				-- SimulationRadius maximized + physics ownership re-claimed. Ownership is still decided by the server, so this is best effort, not a guarantee.
				-- Proximity guard: if another player approaches the part, the part's target is pulled closer to us so we stay the nearest player.
				-- v4.27: the player that is the current target (fling / follow) gets a Highlight so you can see who it is
				U.tgtHlMax = 250 -- studs: farther than this and the highlight disappears
				function U.tgtHlOk(pl)
					local ch = pl and pl.Parent and pl.Character
					local hum = ch and ch:FindFirstChildOfClass("Humanoid")
					local tr = ch and ch:FindFirstChild("HumanoidRootPart")
					if not (hum and tr) or hum.Health <= 0 then return false end
					local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					if me and (me.Position - tr.Position).Magnitude > U.tgtHlMax then return false end
					return true
				end
				U.tgtHl = function(pl)
					local H0 = U.tgtHlO
					local ch = pl and pl.Parent and pl.Character
					if ch and not U.tgtHlOk(pl) then ch = nil end
					if not ch then
						if H0 then pcall(function() H0:Destroy() end) U.tgtHlO = nil end
						return
					end
					if H0 and H0.Parent and H0.Adornee == ch then return end
					if H0 then pcall(function() H0:Destroy() end) end
					local ok, h = pcall(function()
						local hl = tagged("Highlight")
						hl.Name = "rvTgt"
						hl.Adornee = ch
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.FillColor = Color3.fromRGB(255, 92, 92)
						hl.FillTransparency = 0.7
						hl.OutlineColor = Color3.fromRGB(255, 214, 120)
						hl.OutlineTransparency = 0
						hl.Parent = workspace
						return hl
					end)
					U.tgtHlO = ok and h or nil
					if ok and h then
						task.spawn(function()
							while h.Parent and alive() do
								task.wait(0.25)
								if not U.tgtHlOk(pl) then pcall(function() h:Destroy() end) if U.tgtHlO == h then U.tgtHlO = nil end break end
							end
						end)
					end
				end
				U.PE.hold = { thr = {}, thrT = 0 }
				local Hd = U.PE.hold
				-- hold mode (state.holdMode): "hybrid" (default, anti-fall), "align", "rigid", "bp"
				Hd.MODES = {
					{ "ring", "Ring parts (velocity, FE)" },
					{ "hybrid", "Anti-fall (Align + Orientation)" },
					{ "align", "Basic Align" },
					{ "rigid", "Rigid (kaku)" },
					{ "bp", "BodyPosition + Gyro" },
					{ "linked", "Linked to me (shares my ownership)" },
				}
				function Hd.mode()
					local m = state.holdMode
					if m == "align" or m == "rigid" or m == "bp" or m == "linked" or m == "hybrid" then return m end
					return "ring"
				end
				function Hd.live(s)
					return s ~= nil and s.mode == Hd.mode() and ((s.mode == "ring" and s.a0 ~= nil and s.a0.Parent ~= nil) or (s.ap ~= nil and s.ap.Parent ~= nil) or (s.bp ~= nil and s.bp.Parent ~= nil)) and (s.mode ~= "linked" or (s.a1 ~= nil and s.a1.Parent ~= nil and s.a1.Parent == (player.Character and player.Character:FindFirstChild("HumanoidRootPart"))))
				end
				function Hd.engage(p, s, speed)
					s = s or {}
					if Hd.live(s) then return s end
					local mode = Hd.mode()
					pcall(function()
						for _, k in ipairs({ "ap", "ao", "vf", "a0", "a1", "bp", "bg" }) do
							local o = s[k]
							if o then o:Destroy() s[k] = nil end
						end
					end)
					pcall(function()
						if s.cc == nil then s.cc = p.CanCollide end
						if s.ct == nil then s.ct = p.CanTouch end
						if not s.ppSaved then s.ppSaved = true s.pp = p.CustomPhysicalProperties end
						p.CanCollide = false
						if s.tool and state.noEquip ~= false then p.CanTouch = false end
						p.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 0, 0)
						local a0 = tagged("Attachment") a0.Name = "_rvk0" a0.Parent = p
						s.a0 = a0
						if mode == "ring" then
							-- no movers: Hd.aim drives it by velocity
						elseif mode == "bp" then
							local bp = tagged("BodyPosition") bp.Name = "_rvkB"
							bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
							bp.P = 1e5
							bp.D = 1e4
							bp.Position = p.Position
							bp.Parent = p
							s.bp = bp
							local bg = tagged("BodyGyro") bg.Name = "_rvkY"
							bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
							bg.P = 3e4
							bg.D = 500
							bg.CFrame = p.CFrame
							bg.Parent = p
							s.bg = bg
						else
							local rigid = (mode == "rigid")
							local linkedTo = nil
							if mode == "linked" then
								local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
								if hrp then
									local a1 = tagged("Attachment") a1.Name = "_rvk1"
									a1.Parent = hrp
									a1.WorldPosition = p.Position
									s.a1 = a1
									linkedTo = a1
								end
							end
							local ap = tagged("AlignPosition") ap.Name = "_rvkP"
							ap.Mode = linkedTo and Enum.PositionAlignmentMode.TwoAttachment or Enum.PositionAlignmentMode.OneAttachment
							ap.Attachment0 = a0
							if linkedTo then ap.Attachment1 = linkedTo end
							ap.Position = p.Position
							ap.MaxForce = math.huge
							ap.MaxVelocity = speed or math.huge
							ap.Responsiveness = 200
							ap.RigidityEnabled = rigid
							ap.ApplyAtCenterOfMass = true
							ap.ReactionForceEnabled = false
							ap.Parent = p
							s.ap = ap
							local ao = tagged("AlignOrientation") ao.Name = "_rvkO"
							ao.Mode = linkedTo and Enum.OrientationAlignmentMode.TwoAttachment or Enum.OrientationAlignmentMode.OneAttachment
							ao.Attachment0 = a0
							if linkedTo then ao.Attachment1 = linkedTo end
							ao.CFrame = p.CFrame.Rotation
							ao.MaxTorque = math.huge
							ao.MaxAngularVelocity = math.huge
							ao.Responsiveness = (mode == "hybrid") and 200 or 100
							ao.RigidityEnabled = rigid
							ao.ReactionTorqueEnabled = false
							ao.Parent = p
							s.ao = ao
						end
						local vf = tagged("VectorForce") vf.Name = "_rvkG"
						vf.Attachment0 = a0
						vf.ApplyAtCenterOfMass = true
						vf.RelativeTo = Enum.ActuatorRelativeTo.World
						vf.Force = Vector3.new(0, p.Mass * workspace.Gravity, 0)
						vf.Parent = p
						s.vf = vf
						s.mode = mode
					end)
					return s
				end
				function Hd.threats(now)
					if now - Hd.thrT < 0.1 then return Hd.thr end
					Hd.thrT = now
					local t = {}
					for _, pl in ipairs(Players:GetPlayers()) do
						if pl ~= player then
							local r = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
							if r then t[#t + 1] = r.Position end
						end
					end
					Hd.thr = t
					return t
				end
				function Hd.guard(p, want, myR, now)
					if true then return want end -- v4.26: proximity guard permanently OFF (parts never move toward us when a player approaches)
					local t = Hd.threats(now or os.clock())
					local pp = p.Position
					local rng, fac = 16, 0.35
					for i = 1, #t do
						if (t[i] - pp).Magnitude < rng or (t[i] - want).Magnitude < rng then
							local c = myR.Position + Vector3.new(0, 2, 0)
							return c + (want - c) * fac
						end
					end
					return want
				end
				-- physics owner of the part, cached 0.25 s (true = me, false = someone else / server, nil = executor can't tell)
				function Hd.own(p, s, now)
					if now - (s.ownT or 0) > 0.25 then
						s.ownT = now
						s.ownV = U.PE.ownState(p)
					end
					return s.ownV
				end
				-- HARD PIN (v4.24): Fling mode never dropped parts because it forces the part every frame. Same idea for every hold mode:
				-- when another player walks up, the server can give them the physics ownership and AlignPosition / VectorForce do nothing on our side.
				-- So each frame: a part that fell below its goal is snapped back, and a part we no longer own is driven by CFrame at the fly speed.
				function Hd.pin(p, s, pos, rot, maxv, resp)
					local now = os.clock()
					-- CFrame on a part someone else owns only moves it on our screen
					if Hd.own(p, s, now) ~= true then s.pinT = nil return end
					local dt = math.clamp(now - (s.pinT or (now - 1 / 60)), 0, 0.1)
					s.pinT = now
					local err = pos - p.Position
					local em = err.Magnitude
					if em > 0.15 then
						local k = math.clamp((resp or 240) / 8, 4, 60)
						local step = em * math.clamp(dt * k, 0, 1)
						if maxv and maxv < math.huge then step = math.min(step, maxv * dt + 0.5) end
						if em > 40 then step = math.max(step, em * 0.5) end -- far away (just grabbed / fell): jump most of the way
						p.CFrame = CFrame.new(p.Position + err.Unit * math.min(step, em)) * (rot or p.CFrame.Rotation)
						p.AssemblyLinearVelocity = Vector3.zero
						p.AssemblyAngularVelocity = Vector3.zero
					end
				end
				function Hd.aim(p, s, pos, rot, resp, maxv)
					if s.mode == "ring" then
						local now = os.clock()
						if Hd.own(p, s, now) == false then return end
						local v = (pos - p.Position) * math.clamp((resp or 200) / 25, 6, 14)
						local cap = math.min(maxv or 400, 400)
						if v.Magnitude > cap then v = v.Unit * cap end
						-- the small bob keeps the assembly awake so ownership stays
						p.AssemblyLinearVelocity = v + Vector3.new(0, math.sin(now * 30) * 0.6, 0)
						p.AssemblyAngularVelocity = Vector3.new(0, 2, 0)
						return
					end
					local bp = s.bp
					if bp and bp.Parent then
						bp.Position = pos
						if s.bg and s.bg.Parent and rot then s.bg.CFrame = rot end
					else
						local ap = s.ap
						if not (ap and ap.Parent) then return end
						ap.Position = pos
						if s.a1 and s.a1.Parent then s.a1.WorldCFrame = CFrame.new(pos) * (rot or p.CFrame.Rotation) end
						if s.mode == "hybrid" or s.mode == "linked" then
							ap.Responsiveness = math.max(resp or ap.Responsiveness, 150)
						elseif resp then
							ap.Responsiveness = resp
						end
						if maxv then ap.MaxVelocity = maxv end
						if rot and s.ao and s.ao.Parent then s.ao.CFrame = rot end
					end
					Hd.pin(p, s, pos, rot, maxv, resp)
					if (p.Position - pos).Magnitude < 1.2 then p.AssemblyLinearVelocity = Vector3.zero end
				end
				function Hd.release(p, s)
					if not s then return end
					pcall(function()
						for _, k in ipairs({ "ap", "ao", "vf", "a0", "a1", "bp", "bg" }) do
							local o = s[k]
							if o then o:Destroy() s[k] = nil end
						end
						s.mode = nil
					end)
					if p.Parent then
						pcall(function()
							if s.cc ~= nil then p.CanCollide = s.cc end
							if s.ct ~= nil then p.CanTouch = s.ct end
							if s.ppSaved then p.CustomPhysicalProperties = s.pp s.ppSaved = nil end
							p.AssemblyLinearVelocity = Vector3.zero
							p.AssemblyAngularVelocity = Vector3.zero
						end)
					end
				end
				function Hd.claim()
					pcall(function() player.SimulationRadius = 1e9 player.MaximumSimulationRadius = 1e9 end)
					U.H.shp(player, "SimulationRadius", 1e9)
					U.H.shp(player, "MaximumSimulationRadius", 1e9)
					pcall(function() player.ReplicationFocus = workspace end)
				end
				-- parts we don't hold: touch again to take ownership (tool parts must not be touched: that's what gets them equipped)
				function Hd.reclaim(p, s, myR, idx, i)
					local fti = firetouchinterest
					local every = (Hd.mode() == "hybrid" or Hd.mode() == "ring") and 1 or 4
					if fti and myR and not (s and s.tool) and (idx + i) % every == 0 then pcall(function() fti(myR, p, 0) fti(myR, p, 1) end) end
				end
				task.spawn(function() while alive() do task.wait(1) end pcall(U.PE.antiParts, false) end)
				local subs, btns, selSub = {}, {}, "shapes"
				local order = { { "shapes", "{i:orbit} Shapes & Bring" }, { "click", "{i:crosshair} Target" } }
				local function paintSub()
					for k, b in pairs(btns) do
						b.BackgroundColor3 = (k == selSub) and TXT or SURF2
						b.TextColor3 = (k == selSub) and INK or TXT
						subs[k].Visible = (k == selSub)
					end
				end
				local bar = mk("Frame", { Size = UDim2.new(1, -6, 0, 28), BackgroundTransparency = 1 }, top)
				mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, bar)
				for i, e in ipairs(order) do
					local b = mk("TextButton", { Size = UDim2.new(1 / #order, -3, 1, 0), BackgroundColor3 = SURF2, Text = e[2], Font = FONTK, TextSize = 10, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = i }, bar)
					corner(b, 13)
					btns[e[1]] = b
					subs[e[1]] = mk("Frame", { Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34), BackgroundTransparency = 1 }, top)
					b.MouseButton1Click:Connect(function() click() selSub = e[1] paintSub() end)
				end
				paintSub()
				U.cpSub = subs
				pg = nil -- the old Bring page is merged into Shapes (v4.24)
			end
			if pg then
				local H = U.H
				local Hd = U.PE.hold
				local C3n = Color3.fromRGB
				local WS = workspace
				local fti = firetouchinterest
				local B = { on = false, mode = "ring", src = "sel", radius = 12, speed = 2, height = 3, pull = 14, limit = 60, fpower = 1500, claim = true, restore = true, useTgt = false, parts = {}, saved = {}, t0 = 0, conn = nil, clickFling = false, nfe = 0, nvis = 0, att = {}, aps = {}, helper = nil, engine = "bp", crad = 60, auto = true, lastAuto = 0 }
				local sc = scroller(pg, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0))
				local stat = lab(sc, "Idle", 11, FONTB, DIM, nil, UDim2.new(1, 0, 0, 30))
				stat.LayoutOrder = 1 stat.TextWrapped = true
				local function say(t) stat.Text = t end
				H.header(sc, 2, "SOURCE")
				local nameBox
				H.chips(sc, 3, { { "sel", "ESP Part selection" }, { "name", "By name" }, { "loose", "All loose parts" }, { "tool", "Tools" } }, function() return B.src end, function(v) B.src = v end)
				nameBox = mk("TextBox", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF, Text = "", PlaceholderText = "part name (for By name)", PlaceholderColor3 = DIM, Font = FONTB, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 4 }, sc)
				corner(nameBox, 8)
				mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, nameBox)
				H.header(sc, 5, "MODE")
				H.chips(sc, 6, { { "stack", "Stack" }, { "ring", "Ring" }, { "orbit", "Orbit" }, { "spiral", "Spiral" }, { "blackhole", "Blackhole" }, { "tornado", "Tornado" }, { "sphere", "Sphere" }, { "wall", "Wall" }, { "fling", "Fling target" } }, function() return B.mode end, function(v) B.mode = v end)
				H.header(sc, 7, "TARGET (orbit / ring / fling around someone else)")
				H.toggle(sc, 8, "Use player target (off = me)", false, function(v) B.useTgt = v end)
				local picker = H.picker(sc, 9)
				H.header(sc, 10, "SETTINGS")
				H.num(sc, 11, "Radius", function() return B.radius end, function(v) B.radius = v end, 2, 120, 1)
				H.num(sc, 12, "Orbit speed", function() return B.speed end, function(v) B.speed = v end, 0, 30, 0.5, 1)
				H.num(sc, 13, "Height", function() return B.height end, function(v) B.height = v end, -20, 60, 1)
				H.num(sc, 14, "Orbit power (pull)", function() return B.pull end, function(v) B.pull = v end, 1, 60, 1)
				H.num(sc, 15, "Fling power", function() return B.fpower end, function(v) B.fpower = v end, 100, 20000, 250, nil, 100000)
				H.num(sc, 16, "Max parts", function() return B.limit end, function(v) B.limit = v end, 1, 200, 5)
				H.num(sc, 16.1, "Collect radius (By name / Loose)", function() return B.crad end, function(v) B.crad = v end, 10, 500, 10, nil, 100000)
				H.toggle(sc, 16.2, "Auto-collect new parts nearby", true, function(v) B.auto = v end)
				H.header(sc, 16.3, "HOLD: Ring-Parts style (used together with Shapes, Bring, Click)")
				H.toggle(sc, 17, "Claim physics (FE for loose parts)", true, function(v) B.claim = v end)
				H.toggle(sc, 18, "Restore positions on stop", true, function(v) B.restore = v end)
				H.toggle(sc, 19, "No equip tools (tools can't be equipped while moved)", state.noEquip ~= false, function(v)
					state.noEquip = v
					saveSoon()
					for p, sv in pairs(B.saved) do
						if sv.tool and p.Parent then pcall(function() p.CanTouch = v and false or sv.ct end) end
					end
				end)

				U.PE.addToggles(H, sc, 19.1, 19.2, 19.3)
				local function partOf(o)
				if o:IsA("BasePart") then return o end
					if o:IsA("Tool") then return o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart", true) end
					if o:IsA("Model") then return o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true) end
				end
				local function isCharPart(p)
					local a = p.Parent
					while a and a ~= WS do
						if Players:GetPlayerFromCharacter(a) then return true end
						a = a.Parent
					end
					return false
				end
				-- ===== from Soft Hub 5.7: remove invisible walls & kill-bricks (here reversible) =====
				do
					local BAR = { saved = setmetatable({}, { __mode = "k" }), n = 0, busy = false }
					local function isBarrier(p)
						if p:IsA("Terrain") or p.Name == "HumanoidRootPart" or isCharPart(p) then return false end
						local nm = p.Name:lower()
						if p.Transparency >= 0.95 and p.CanCollide then return true end
						return (nm:find("kill", 1, true) or nm:find("lava", 1, true)) ~= nil
					end
					H.header(sc, 19.4, "WORLD (Soft Hub): invisible walls and kill-bricks")
					H.button(sc, 19.5, "Remove invisible walls and kill-bricks", function()
						if BAR.busy then return end
						BAR.busy = true
						task.spawn(function()
							local n, i = 0, 0
							for _, p in ipairs(WS:GetDescendants()) do
								i += 1
								if i % 1500 == 0 then task.wait() end
								if p:IsA("BasePart") and p.Parent and isBarrier(p) and not BAR.saved[p] then
									BAR.saved[p] = { cc = p.CanCollide, ct = p.CanTouch }
									pcall(function() p.CanCollide = false p.CanTouch = false end)
									n += 1
								end
							end
							BAR.n += n
							BAR.busy = false
							say("Disabled " .. n .. " barrier / kill parts (total " .. BAR.n .. ")")
						end)
					end)
					H.button(sc, 19.6, "Restore removed walls and kill-bricks", function()
						local n = 0
						for p, sv in pairs(BAR.saved) do
							if p.Parent then pcall(function() p.CanCollide = sv.cc p.CanTouch = sv.ct end) n += 1 end
						end
						BAR.saved = setmetatable({}, { __mode = "k" })
						BAR.n = 0
						say("Restored " .. n .. " parts")
					end)
				end
				-- ===== from Soft Hub 5.7: unanchored part system (ESP / telekinesis magnet / ring orbit) =====
				-- Same logic as Soft Hub: loose parts get AssemblyLinearVelocity toward a goal every frame, so they do not fall while you are near.
				-- Improvement: the part list is rescanned every 0.4 s instead of GetDescendants() on every frame.
				do
					local FP = { esp = false, mode = nil, radius = 10, ang = 0, tick = 0, list = {}, conn = nil, folder = nil }
					local setMag, setOrb
					local function getFree(maxDist, origin)
						local out, mine = {}, player.Character
						for _, o in ipairs(WS:GetDescendants()) do
							if o:IsA("BasePart") and not o:IsA("Terrain") and not o.Anchored and o.CanCollide then
								if not (mine and o:IsDescendantOf(mine)) and not isCharPart(o) then
									if not maxDist or not origin or (o.Position - origin).Magnitude <= maxDist then out[#out + 1] = o end
								end
							end
						end
						return out
					end
					local function clearEsp()
						if FP.folder then pcall(function() FP.folder:Destroy() end) FP.folder = nil end
					end
					local function paintEsp()
						clearEsp()
						if not FP.esp then return end
						local ok, f = pcall(function()
							local fl = Instance.new("Folder")
							fl.Name = "RVFreePartEsp"
							fl.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
							return fl
						end)
						if not ok or not f then return end
						FP.folder = f
						for i = 1, math.min(#FP.list, 45) do
							local p = FP.list[i]
							if p and p.Parent then
								local sb = Instance.new("SelectionBox")
								sb.Adornee, sb.Color3, sb.LineThickness, sb.Transparency = p, Color3.fromRGB(229, 57, 53), 0.04, 0.25
								sb.Parent = f
							end
						end
					end
					local function stopLoop()
						if FP.conn then FP.conn:Disconnect() FP.conn = nil end
					end
					local function maybeStop()
						if not FP.esp and not FP.mode then stopLoop() end
					end
					local function ensureLoop()
						if FP.conn then return end
						FP.conn = RunService.Heartbeat:Connect(function(dt)
							if not alive() then FP.esp, FP.mode = false, nil clearEsp() stopLoop() return end
							local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
							FP.tick += dt
							if FP.tick >= 0.4 then
								FP.tick = 0
								FP.list = hrp and getFree(160, hrp.Position) or {}
								if FP.esp then paintEsp() end
							end
							if FP.mode and hrp then
								FP.ang += dt * 2.4
								local pos, look = hrp.Position, hrp.CFrame.LookVector
								local n, used = 0, {}
								for _, p in ipairs(FP.list) do
									if p.Parent and not p.Anchored and (p.Position - pos).Magnitude <= 110 then
										n += 1
										used[n] = p
										if n >= 28 then break end
									end
								end
								for idx, p in ipairs(used) do
									pcall(function()
										if FP.mode == "orbit" then
											local th = FP.ang + (idx / n) * math.pi * 2
											local r = FP.radius
											local goal = pos + Vector3.new(math.cos(th) * r, 1.5 + math.sin(th * 2) * 1.2, math.sin(th) * r)
											p.AssemblyLinearVelocity = (goal - p.Position) * 9
										else
											p.AssemblyLinearVelocity = ((pos + look * 6) - p.Position) * 8
										end
									end)
								end
							end
						end)
					end
					local function setMode(m)
						FP.mode = m
						if m then
							U.PE.take("softfree")
							ensureLoop()
						end
						maybeStop()
					end
					U.PE.stops.softfree = function()
						FP.mode = nil
						if setMag then setMag(false) end
						if setOrb then setOrb(false) end
						maybeStop()
					end
					H.header(sc, 19.7, "FREE PARTS (Soft Hub): unanchored parts stay up while you are near")
					H.toggle(sc, 19.71, "Unanchored part highlighter (ESP, 160 studs)", false, function(v)
						FP.esp = v
						if v then ensureLoop() FP.tick = 1 else clearEsp() maybeStop() end
					end)
					setMag = H.toggle(sc, 19.72, "Telekinesis magnet (pull free parts in front of you)", false, function(v)
						if v then if setOrb then setOrb(false) end setMode("magnet") elseif FP.mode == "magnet" then setMode(nil) end
					end)
					setOrb = H.toggle(sc, 19.73, "Ring orbit (free parts circle around you)", false, function(v)
						if v then if setMag then setMag(false) end setMode("orbit") elseif FP.mode == "orbit" then setMode(nil) end
					end)
					H.num(sc, 19.74, "Orbit radius", function() return FP.radius end, function(v) FP.radius = v end, 4, 30, 1)
				end
				local function collect()
					local out, seen = {}, {}
					local function add(o)
						local p = o and partOf(o)
						if p and not seen[p] and p.Parent and not p.Anchored and not p:IsA("Terrain") and not isCharPart(p) and p.Size.Magnitude < 120 and not (U.PE.bad[p] and U.PE.bad[p] > os.clock()) and U.PE.real(p) then
							seen[p] = true out[#out + 1] = p
						end
					end
					if B.src == "sel" then
						for _, o in ipairs(U.espParts and U.espParts() or {}) do add(o) end
					elseif B.src == "name" then
						local q = nameBox.Text:lower()
						if q ~= "" then
							local _, _, mr = H.me()
							for _, d in ipairs(WS:GetDescendants()) do
								if d:IsA("BasePart") and d.Name:lower():find(q, 1, true) and (not mr or (d.Position - mr.Position).Magnitude <= B.crad) then add(d) end
							end
						end
					elseif B.src == "loose" then
						local _, _, mr = H.me()
						for _, d in ipairs(WS:GetDescendants()) do
							if d:IsA("BasePart") and not d.Anchored and d.Size.Magnitude < 40 and (not mr or (d.Position - mr.Position).Magnitude <= B.crad) then add(d) end
						end
					else
						for _, d in ipairs(WS:GetChildren()) do if d:IsA("Tool") then add(d) end end
					end
					local _, _, r = H.me()
					if r then
						local o = r.Position
						table.sort(out, function(a, b) return (a.Position - o).Magnitude < (b.Position - o).Magnitude end)
					end
					while #out > B.limit do out[#out] = nil end
					return out
				end
				local function dropAlign()
					for p, sv in pairs(B.saved) do Hd.release(p, sv) end
				end
				local function restoreTouch()
					for p, s in pairs(B.saved) do
						if s.ct ~= nil and p.Parent then pcall(function() p.CanTouch = s.ct end) end
					end
				end
				local function restorePos()
					dropAlign()
					restoreTouch()
					for p, s in pairs(B.saved) do
						if p.Parent then
							pcall(function()
								p.CFrame = s.cf
								p.Anchored = s.a
								p.CanCollide = s.cc
								p.AssemblyLinearVelocity, p.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
							end)
						end
					end
					B.saved = {}
				end
				local function stop(msg)
				B.on = false
				U.PE.free("bring")
					if B.conn then B.conn:Disconnect() B.conn = nil end
					if B.restore then restorePos() else dropAlign() restoreTouch() B.saved = {} end
					B.parts = {}
					say(msg or "Stopped")
				end
				local function posFor(i, n, t, c, look, right)
					local R, sp, hh = B.radius, B.speed, B.height
					local m = B.mode
					if m == "ring" then
						local a = math.pi * 2 * (i - 1) / n + t * sp
						return c + Vector3.new(math.cos(a) * R, hh, math.sin(a) * R)
					elseif m == "orbit" then
						local per = 14
						local ring = math.floor((i - 1) / per)
						local k = (i - 1) % per
						local cnt = math.min(per, n - ring * per)
						local a = math.pi * 2 * k / cnt + t * sp * (ring % 2 == 0 and 1 or -1)
						local rr = R * (0.55 + ring * 0.35)
						local tilt = ring * 0.5
						local x, z = math.cos(a) * rr, math.sin(a) * rr
						return c + Vector3.new(x, hh + math.sin(a) * rr * math.sin(tilt), z * math.cos(tilt))
					elseif m == "spiral" then
						local f = i / n
						local a = t * sp + (i - 1) * 0.55
						return c + Vector3.new(math.cos(a) * R * (0.25 + f), hh + f * R * 0.9, math.sin(a) * R * (0.25 + f))
					elseif m == "blackhole" then
						local ph = ((t * sp * 0.12) + (i - 1) / n) % 1
						local rr = R * (1 - ph) + 0.8
						local a = t * sp * 1.5 + (i - 1) * 2.399 + ph * 9
						return c + Vector3.new(math.cos(a) * rr, hh + math.sin(a * 0.5) * rr * 0.12, math.sin(a) * rr)
					elseif m == "tornado" then
						local f = (i - 1) / math.max(n - 1, 1)
						local a = t * sp * 1.6 + (i - 1) * 0.9
						local rr = 2 + f * R * 0.6
						return c + Vector3.new(math.cos(a) * rr, hh + f * R * 1.4, math.sin(a) * rr)
					elseif m == "sphere" then
						local f = (i - 0.5) / n
						local ph = math.acos(1 - 2 * f)
						local th = math.pi * (1 + 5 ^ 0.5) * (i - 0.5) + t * sp * 0.5
						return c + Vector3.new(math.cos(th) * math.sin(ph) * R, hh + math.cos(ph) * R, math.sin(th) * math.sin(ph) * R)
					elseif m == "wall" then
						return c + look * R + right * ((i - 1 - (n - 1) / 2) * 3.2) + Vector3.new(0, hh + 1 + math.sin(t * sp + i) * 0.6, 0)
					elseif m == "stack" then
						local cols = 4
						local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
						return c + look * (R * 0.4 + 3) + right * ((col - 1.5) * 3.5) + Vector3.new(0, hh + row * 3.2, 0)
					end
					return c
				end
				local lastClaim, claimIdx = 0, 1
				local function frame(dt)
					if not B.on then return end
					local _, _, myR = H.me()
					local center, look, right
					local tgtP = B.useTgt and picker.get() or nil
					local tr = tgtP and H.root(tgtP)
					if B.useTgt and not tr and B.mode ~= "fling" then say("Target not found / dead, using me") end
					local cr = tr or myR
					if not cr then return end
					center = cr.Position
					look = cr.CFrame.LookVector
					right = cr.CFrame.RightVector
					local t = os.clock() - B.t0
					local n = #B.parts
					local alpha = math.clamp(dt * B.pull, 0, 1)
					if B.mode == "fling" then
						if not tr then say("Fling needs a target (enable 'Use player target')") return end
					end
					local now = os.clock()
					for i = n, 1, -1 do
						local p = B.parts[i]
						if not p.Parent then
							table.remove(B.parts, i)
						else
							pcall(function()
								if U.PE.ownState(p) == false then return end
								if B.mode == "fling" then
									local off = Vector3.new(math.random() - 0.5, math.random() * 0.8 - 0.2, math.random() - 0.5) * 2
									p.CFrame = CFrame.new(tr.Position + off) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)
									if not p.Anchored then
										local d = Vector3.new(math.random() - 0.5, math.random() * 0.6 + 0.2, math.random() - 0.5).Unit
										p.AssemblyLinearVelocity = d * B.fpower
										p.AssemblyAngularVelocity = Vector3.new(B.fpower, B.fpower, B.fpower)
									end
								else
									local want = posFor(i, n, t, center, look, right)
									local sv = B.saved[p]
									if sv then
										Hd.engage(p, sv, nil)
										Hd.aim(p, sv, Hd.guard(p, want, myR, now), nil, math.clamp(B.pull * 8, 5, 500), math.huge)
										if (p.Position - want).Magnitude > 600 and U.PE.ownState(p) == true then p.CFrame = CFrame.new(want) end
									end
								end
							end)
						end
					end
					-- physics claim (to be FE) + take it again if another player approaches and the part starts to fall
					if now - lastClaim > 0.2 then
						lastClaim = now
						if B.claim then Hd.claim() end
						local fe, vis = 0, 0
						for i = #B.parts, 1, -1 do
							local p = B.parts[i]
							local sv = B.saved[p]
							if p.Anchored or (p.AssemblyRootPart and p.AssemblyRootPart.Anchored) then
								B.untrack(p) -- became anchored / connected to an anchored part: can't be used
								B.dropped = (B.dropped or 0) + 1
							else
								local own = U.PE.ownState(p)
								if sv and U.PE.judge(sv, p, now, own) then -- persistently visual-only (held by another player / server): drop from the list
									B.untrack(p)
									B.dropped = (B.dropped or 0) + 1
								elseif own == false then
									vis += 1
									-- DO NOT firetouchinterest on tool parts: that touch is what makes the tool get equipped
									if B.claim then Hd.reclaim(p, sv, myR, claimIdx, i) end
								else
									fe += 1
								end
							end
						end
						claimIdx += 1
						if B.auto and (B.src == "loose" or B.src == "name") and #B.parts < B.limit and now - B.lastAuto > 1 then
							B.lastAuto = now
							for _, q in ipairs(collect()) do
								if not B.saved[q] and #B.parts < B.limit then B.track(q) end
							end
						end
						B.nfe, B.nvis = fe, vis
						say("Running: " .. B.mode .. "  |  " .. #B.parts .. " parts  |  FE " .. fe .. "  /  visual " .. vis .. ((B.dropped or 0) > 0 and ("  |  skipped " .. B.dropped .. " visual-only") or ""))
					end
				end
				-- attach the mover to one part (BodyPosition TPUna-style, or AlignPosition)
				function B.mover(p)
					local sv = B.saved[p]
					if not sv then return nil end
					Hd.engage(p, sv, nil)
					return sv.ap or sv.bp
				end
				local function track(p)
					if B.saved[p] then return end
					local isTool = p:FindFirstAncestorWhichIsA("Tool") ~= nil
					B.saved[p] = { cf = p.CFrame, a = p.Anchored, cc = p.CanCollide, ct = p.CanTouch, tool = isTool }
					pcall(function()
						p.CanCollide = false
						-- NO EQUIP TOOLS: disable Touched so tools don't get equipped when touched
						if isTool and state.noEquip ~= false then p.CanTouch = false end
					end)
					B.parts[#B.parts + 1] = p
					if B.mode ~= "fling" then B.mover(p) end
				end
				B.track = track
				-- if the part in use turns out to be already held by a character (tool equipped), remove it from the list & restore
				local function untrack(p)
					local sv = B.saved[p]
					for i = #B.parts, 1, -1 do if B.parts[i] == p then table.remove(B.parts, i) end end
					if sv then Hd.release(p, sv) end
					B.saved[p] = nil
				end
				B.untrack = untrack
				-- every frame: tool parts that are already equipped (became part of the character) are released immediately, so the wearer isn't pulled along
				bind(RunService.Heartbeat, function()
					if not B.on then return end
					for i = #B.parts, 1, -1 do
						local p = B.parts[i]
						local sv = p and B.saved[p]
						if p and (not p.Parent or (sv and sv.tool and isCharPart(p))) then untrack(p)
						elseif p and sv and sv.tool and state.noEquip ~= false and p.CanTouch then pcall(function() p.CanTouch = false end) end
					end
				end)
				local function start()
					if B.on then stop("Restarted") end
					local list = collect()
					if #list == 0 then say("No unanchored parts found for this source (anchored parts are skipped). Select loose parts in ESP Part, or change the source.") return end
					U.PE.take("bring")
					B.dropped = 0
					B.parts, B.saved = {}, {}
					for _, p in ipairs(list) do track(p) end
					B.t0 = os.clock()
					B.on = true
					B.conn = RunService.Heartbeat:Connect(function(dt) local ok, e = pcall(frame, dt) end)
					say("Started: " .. #B.parts .. " parts")
					end
					U.PE.stops.bring = function() if B.on then stop("Stopped (another Control Part mode started)") end end
					U.cpStart.bring, U.cpStop.bring = start, function() stop("Stopped") end
				do
					local pb = H.pin(pg, sc, 52)
					local bS = H.button(sc, 20, "START / RESTART", function() start() end, true)
					bS.Parent = pb bS.Position = UDim2.fromOffset(0, 0) bS.Size = UDim2.new(0.5, -3, 0, 30)
					local bX = H.button(sc, 21, "STOP", function() stop("Stopped") end)
					bX.Parent = pb bX.Position = UDim2.new(0.5, 3, 0, 0) bX.Size = UDim2.new(0.5, -3, 0, 30)
					stat.Parent = pb stat.Position = UDim2.fromOffset(0, 34) stat.Size = UDim2.new(1, 0, 0, 16) stat.TextSize = 10 stat.TextTruncate = Enum.TextTruncate.AtEnd
				end
				H.button(sc, 22, "RETURN PARTS TO ORIGINAL POSITION", function()
					local was = B.on
					if B.conn then B.conn:Disconnect() B.conn = nil end
					B.on = false
					restorePos()
					say("Parts returned" .. (was and " (stopped)" or ""))
				end)
				local setCF = H.toggle(sc, 23, "Click a player to fling them with the parts", false, function(v) B.clickFling = v if v then say("Tap a player on screen...") end end)
				bind(UserInputService.InputBegan, function(input, gp)
					if gp or not B.clickFling then return end
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
					local pl = H.tapPlayer(input.Position)
					if pl then
						picker.box.Text = pl.Name
						B.useTgt, B.mode = true, "fling"
						start()
						say("Flinging " .. pl.DisplayName .. " with parts")
					end
				end)
				lab(sc, "Only unanchored (loose) parts are used. They are moved with AlignPosition forces; parts you own the physics of move for everyone (FE), otherwise they move on your screen only. Claim physics keeps raising your simulation radius so parts stay yours; if the game keeps a part server-owned it will not budge.", 10, FONT, DIM, nil, UDim2.new(1, 0, 0, 60)).LayoutOrder = 30
				task.spawn(function() while alive() do task.wait(1) end pcall(function() stop('Closed') end) end)
			end
		end

		-- ---------- Combat: aimbot, hitbox, touch fling, tool kill, loop bring, stare ----------
		do
			U.stage()
			local pg = tPages["Combat"]
			if pg then
				local H = U.H
				local C3n = Color3.fromRGB
				local fti = firetouchinterest
				local C = { aim = false, aimPart = "Head", fov = 160, smooth = 0.35, team = false, wall = false, showFov = true, hb = false, hbSize = 8, hbTr = 0.7, tf = false, kill = false, kmode = "Handle", khp = 0, killAll = false, lb = false, lbAll = false, stare = false, stareAuto = true, kt = nil }
				H.pred = { on = false, t = 0.12, max = 0, ping = false }
				U.combatH = H
				function H.okTarget(p)
					if not p or p == player then return false end
					if C.team and p.Team and p.Team == player.Team then return false end
					local m, n = state.wlMode, p.Name:lower()
					if m == "wl" and state.wl[n] then return false end
					if m == "bl" then return state.bl[n] == true and not state.wl[n] end
					return true
				end
				function H.aimPos(part)
					local pos = part.Position
					local P = H.pred
					if P.on then
						local v = part.AssemblyLinearVelocity
						local t = P.t
						if P.ping then pcall(function() t = t + game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() / 1000 end) end
						local off = v * t
						if P.max and P.max > 0 and off.Magnitude > P.max then off = off.Unit * P.max end
						pos = pos + off
					end
					return pos
				end
				local sc = scroller(pg, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0))
				U.combatSc, U.combatPg = sc, pg
				local stat = lab(sc, "Combat", 11, FONTB, DIM, nil, UDim2.new(1, 0, 0, 18))
				stat.LayoutOrder = 1
				local function say(t) stat.Text = t end
				local cg
				pcall(function() cg = Instance.new("ScreenGui") cg.Name = "RVcmb" cg.ResetOnSpawn = false cg.IgnoreGuiInset = true cg.DisplayOrder = 50 cg.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
				if not cg then cg = Instance.new("ScreenGui") cg.Name = "RVcmb" cg.ResetOnSpawn = false cg.IgnoreGuiInset = true cg.Parent = player:WaitForChild("PlayerGui") end
				local circ = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(C.fov * 2, C.fov * 2), BackgroundTransparency = 1, Visible = false }, cg)
				corner(circ, 999)
				mk("UIStroke", { Color = C3n(120, 220, 255), Thickness = 1.5, Transparency = 0.35 }, circ)
				local function paintCirc() circ.Size = UDim2.fromOffset(C.fov * 2, C.fov * 2) circ.Visible = C.aim and C.showFov end
				-- ===== AIMBOT =====
				H.header(sc, 2, "AIMBOT")
				H.toggle(sc, 3, "Aimbot (camera lock)", false, function(v) C.aim = v paintCirc() end)
				H.chips(sc, 4, { { "Head", "Head" }, { "HumanoidRootPart", "Torso" } }, function() return C.aimPart end, function(v) C.aimPart = v end)
				H.num(sc, 5, "FOV (px)", function() return C.fov end, function(v) C.fov = v paintCirc() end, 30, 600, 10, nil, 4000)
				H.num(sc, 6, "Smoothness (1 = instant)", function() return C.smooth end, function(v) C.smooth = v end, 0.05, 1, 0.05, 2)
				H.toggle(sc, 6.1, "Predict target movement (all aim modes + silent aim)", false, function(v) H.pred.on = v end)
				H.num(sc, 6.2, "Prediction time (seconds ahead)", function() return H.pred.t end, function(v) H.pred.t = v end, 0.01, 1, 0.01, 2)
				H.num(sc, 6.3, "Max predict distance (studs, 0 = no limit)", function() return H.pred.max end, function(v) H.pred.max = v end, 0, 100, 1)
				H.toggle(sc, 6.4, "Add my ping to prediction", false, function(v) H.pred.ping = v end)
				H.toggle(sc, 7, "Team check (skip teammates)", false, function(v) C.team = v end)
				H.toggle(sc, 8, "Wall check (visible only)", false, function(v) C.wall = v end)
				H.toggle(sc, 9, "Show FOV circle", true, function(v) C.showFov = v paintCirc() end)
				function __rvT4_4.visible(part)
					if not C.wall then return true end
					local cam = workspace.CurrentCamera
					local rp = RaycastParams.new()
					rp.FilterType = Enum.RaycastFilterType.Exclude
					rp.FilterDescendantsInstances = { player.Character }
					local res = workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, rp)
					return (not res) or res.Instance:IsDescendantOf(part.Parent)
				end
				local lockT
				bind(RunService.RenderStepped, function()
					if not C.aim then return end
					local cam = workspace.CurrentCamera
					local vp = cam.ViewportSize / 2
					local best, bd
					for _, p in ipairs(Players:GetPlayers()) do
						if p ~= player and H.okTarget(p) and H.root(p) then
							local part = p.Character:FindFirstChild(C.aimPart) or p.Character:FindFirstChild("HumanoidRootPart")
							if part then
								local v, on = cam:WorldToViewportPoint(part.Position)
								if on then
									local d = (Vector2.new(v.X, v.Y) - vp).Magnitude
									if d <= C.fov and (not bd or d < bd) and __rvT4_4.visible(part) then best, bd = part, d end
								end
							end
						end
					end
					lockT = best
					if best then
						pcall(function() cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, H.aimPos(best)), C.smooth) end)
					end
				end)
				-- ===== HITBOX =====
				H.header(sc, 10, "HITBOX")
				local hbSaved = setmetatable({}, { __mode = "k" })
				function __rvT4_4.hbRestore()
					for r, s in pairs(hbSaved) do
						if r.Parent then pcall(function() r.Size, r.Transparency, r.CanCollide = s.sz, s.tr, s.cc end) end
					end
					hbSaved = setmetatable({}, { __mode = "k" })
				end
				H.toggle(sc, 11, "Hitbox expander (other players)", false, function(v) C.hb = v if not v then __rvT4_4.hbRestore() end end)
				H.num(sc, 12, "Hitbox size", function() return C.hbSize end, function(v) C.hbSize = v end, 2, 40, 1, nil, 2048)
				local syncBusy = false
				H.button(sc, 12, "Hitbox sync / desync (external script)", function()
					if syncBusy then return end
					syncBusy = true
					task.spawn(function()
						local ok, err = pcall(function()
							local src = __rvT1_1.TRfetch("https://pastebin.com/raw/d70Gg19x")
							assert(src, "could not download")
							local fn, cerr = loadstring(src)
							assert(fn, cerr or "compile failed")
							fn()
						end)
						syncBusy = false
						U.note(ok and "Hitbox sync executed" or ("Hitbox sync failed: " .. tostring(err):sub(1, 80)))
					end)
				end)
				task.spawn(function()
					while alive() do
						task.wait(0.4)
						if C.hb then
							for _, p in ipairs(Players:GetPlayers()) do
								if p ~= player and H.okTarget(p) then
									local r = H.root(p)
									if r then
										if not hbSaved[r] then hbSaved[r] = { sz = r.Size, tr = r.Transparency, cc = r.CanCollide } end
										pcall(function() r.Size = Vector3.new(C.hbSize, C.hbSize, C.hbSize) r.Transparency = C.hbTr r.CanCollide = false end)
									end
								end
							end
						end
					end
				end)
				-- ===== TOUCH FLING =====
				H.header(sc, 13, "FLING")
				H.toggle(sc, 14, "Touch fling (walk into players)", false, function(v)
					C.tf = v
					if v then
						task.spawn(function()
							while C.tf and alive() do
								local _, hum, root = H.me()
								if root then
									pcall(function()
										local vel = root.AssemblyLinearVelocity
										root.AssemblyLinearVelocity = vel * 10000 + Vector3.new(0, 10000, 0)
										RunService.RenderStepped:Wait()
										root.AssemblyLinearVelocity = vel
										RunService.Stepped:Wait()
										root.AssemblyLinearVelocity = vel + Vector3.new(0, 0.1, 0)
									end)
								else RunService.Heartbeat:Wait() end
								RunService.Heartbeat:Wait()
							end
						end)
					end
				end)
				H.button(sc, 15, "Open Fling tool (fling a target)", function() if U.gotoTool then U.gotoTool("Fling") end end)
				-- ===== TOOL KILL =====
				H.header(sc, 16, "TOOL KILL (hold a tool, hit the target)")
				__rvT4_4.kp = H.picker(sc, 17)
				H.chips(sc, 18, { { "Handle", "Handle only (stay in place)" }, { "Teleport", "Teleport to target" } }, function() return C.kmode end, function(v) C.kmode = v end)
				H.toggle(sc, 19, "Kill ALL (cycle through players)", false, function(v) C.killAll = v end)
				H.num(sc, 19.5, "Set target HP (0 = kill; stops hitting at this HP)", function() return C.khp end, function(v) C.khp = v end, 0, 100, 5)
				local origCF
				function __rvT4_4.stopKill()
					C.kill = false
					C.kt = nil
					local _, _, r = H.me()
					if origCF and r and C.kmode == "Teleport" then pcall(function() r.CFrame = origCF end) end
					origCF = nil
				end
				local setKill
				setKill = H.toggle(sc, 20, "TOOL KILL: ON / OFF", false, function(v)
					if not v then __rvT4_4.stopKill() say("Tool kill off") return end
					local _, _, r = H.me()
					origCF = r and r.CFrame
					C.kill, C.kt = true, nil
					say("Tool kill on")
				end)
				local ktSince, qi = 0, 0
				bind(RunService.Heartbeat, function()
					if not C.kill then return end
					local char, hum, root = H.me()
					if not root then return end
					local tool = char:FindFirstChildOfClass("Tool")
					if not tool then
						local bp = player:FindFirstChildOfClass("Backpack")
						local t = bp and bp:FindFirstChildWhichIsA("Tool")
						if t then pcall(function() hum:EquipTool(t) end) end
						return
					end
					local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
					if not handle then return end
					-- pick target
					if C.killAll then
						local tr = C.kt and H.root(C.kt)
						if not tr or os.clock() - ktSince > 3 then
							local list = {}
							for _, p in ipairs(Players:GetPlayers()) do if p ~= player and H.root(p) then list[#list + 1] = p end end
							if #list == 0 then return end
							qi = qi % #list + 1
							C.kt, ktSince = list[qi], os.clock()
						end
					else
						C.kt = __rvT4_4.kp.get()
					end
					local tr, thum = nil, nil
					if C.kt then tr, thum = H.root(C.kt) end
					if not tr then return end
					if C.khp > 0 and thum and thum.Health <= C.khp then
						if C.killAll then ktSince = 0 end
						return
					end
					pcall(function()
						if C.kmode == "Teleport" then
							root.CFrame = tr.CFrame * CFrame.new(0, 0, 3)
						else
							handle.CFrame = tr.CFrame
							handle.AssemblyLinearVelocity = Vector3.zero
						end
						if fti then
							for _, part in ipairs(tr.Parent:GetChildren()) do
								if part:IsA("BasePart") then fti(handle, part, 0) fti(handle, part, 1) break end
							end
						end
						tool:Activate()
					end)
				end)
				-- ===== LOOP BRING =====
				H.header(sc, 21, "LOOP BRING PLAYER")
				__rvT4_4.lp = H.picker(sc, 22)
				H.toggle(sc, 23, "Bring ALL players", false, function(v) C.lbAll = v end)
				H.toggle(sc, 24, "LOOP BRING: ON / OFF", false, function(v) C.lb = v end)
				bind(RunService.Heartbeat, function()
					if not C.lb then return end
					local _, _, root = H.me()
					if not root then return end
					local list = {}
					if C.lbAll then for _, p in ipairs(Players:GetPlayers()) do if p ~= player then list[#list + 1] = p end end
					else local t = __rvT4_4.lp.get() if t then list[1] = t end end
					for _, p in ipairs(list) do
						local tr = H.root(p)
						if tr then pcall(function() tr.CFrame = root.CFrame * CFrame.new(2, 0, -3) end) end
					end
				end)
				-- ===== STARE =====
				H.header(sc, 25, "STARE (face target, draw a line - good for aim-based games)")
				local sp = H.picker(sc, 26)
				local line, lpart
				local function killLine()
					pcall(function() if line then line:Destroy() end if lpart then lpart:Destroy() end end)
					line, lpart = nil, nil
				end
				H.toggle(sc, 27, "Stare: ON / OFF", false, function(v)
					C.stare = v
					if not v then killLine() end
				end)
				H.toggle(sc, 28, "Auto: nearest player within 25 studs", true, function(v) C.stareAuto = v end)
				bind(RunService.Heartbeat, function()
					if not C.stare then return end
					local _, _, root = H.me()
					if not root then return end
					local tgt = sp.get()
					local tr = tgt and H.root(tgt)
					if not tr and C.stareAuto then
						local bdist = 25
						for _, p in ipairs(Players:GetPlayers()) do
							local r = p ~= player and H.root(p)
							if r and (r.Position - root.Position).Magnitude <= bdist then bdist = (r.Position - root.Position).Magnitude tr = r end
						end
					end
					if not line or not line.Parent then
						killLine()
						pcall(function()
							lpart = Instance.new("Part")
							lpart.Anchored, lpart.CanCollide, lpart.CanQuery, lpart.CanTouch, lpart.Transparency, lpart.Size = true, false, false, false, 1, Vector3.new(0.05, 0.05, 0.05)
							lpart.Parent = workspace
							line = Instance.new("LineHandleAdornment")
							line.Adornee, line.Color3, line.Thickness, line.AlwaysOnTop, line.ZIndex = lpart, C3n(255, 70, 70), 3, true, 5
							line.Parent = lpart
						end)
					end
					if not (line and lpart) then return end
					local char = player.Character
					local head = char and char:FindFirstChild("Head")
					local origin = head and head.Position or root.Position
					local tp = tr and tr.Position or (root.CFrame * CFrame.new(0, 0, -30)).Position
					if tr then pcall(function() root.CFrame = CFrame.new(root.Position, Vector3.new(tp.X, root.Position.Y, tp.Z)) end) end
					pcall(function()
						local d = (tp - origin).Magnitude
						lpart.CFrame = CFrame.lookAt(origin, tp)
						line.Length = d
						line.CFrame = CFrame.new(0, 0, -d / 2)
					end)
				end)
				bind(player.CharacterAdded, function() killLine() end)
				-- ===== v2.10: AIM ASSIST / SILENT AIM / TRIGGERBOT / ANTI-AIM / KILL FEED / HIT TRACKER / RADAR =====
				do
					local X = { soft = false, softAlways = false, softFov = 90, softStr = 0.18, trig = false, trigDelay = 0.08, silent = "Off", sFov = 140, sChance = 60, sPart = "Head",
						botRange = 12, botN = 2, botGap = 0.12, botKey = "Click", trigMode = "bot", dgRange = 14, dgCd = 0.8, radSz = 120, aa = "Off", aaPow = 14, feed = "Mine", hit = true, radar = false, rRange = 150, low = false, spec = false }
					local UIS = UserInputService
					function __rvT4_4.bestPart(fov, partName)
						local cam = workspace.CurrentCamera
						local vp = cam.ViewportSize / 2
						local best, bd, bp
						for _, p in ipairs(Players:GetPlayers()) do
							if p ~= player and H.okTarget(p) and H.root(p) then
								local hum = p.Character:FindFirstChildOfClass("Humanoid")
								if hum and hum.Health > 0 then
									local part = p.Character:FindFirstChild(partName) or H.root(p)
									local v, on = cam:WorldToViewportPoint(part.Position)
									if on then
										local d = (Vector2.new(v.X, v.Y) - vp).Magnitude
										if d <= fov and (not bd or d < bd) and __rvT4_4.visible(part) then best, bd, bp = part, d, p end
									end
								end
							end
						end
						return best, bp
					end
					-- ---------- AGGRESSIVE AIMBOT (locks on instantly, no need to see the target) ----------
					H.header(sc, 99, "AGGRESSIVE AIMBOT (instant camera lock)")
					X.ag, X.agWho, X.agPart, X.agStick = false, "near", "Head", 0.5
					H.toggle(sc, 99.1, "Aggressive aimbot", false, function(v) X.ag = v if not v then X.agT = nil end end)
					H.chips(sc, 99.2, { { "near", "Nearest" }, { "far", "Farthest" } }, function() return X.agWho end, function(v) X.agWho = v X.agT = nil end)
					H.chips(sc, 99.3, { { "Head", "Head" }, { "HumanoidRootPart", "Torso" } }, function() return X.agPart end, function(v) X.agPart = v end)
					H.num(sc, 99.4, "Lock smoothness (1 = instant)", function() return X.agSm or 1 end, function(v) X.agSm = v end, 0.1, 1, 0.1, 1)
					bind(RunService.RenderStepped, function()
						if not X.ag then return end
						local _, _, mr = H.me()
						if not mr then return end
						local function valid(p)
							local r = p and p ~= player and H.root(p)
							local h = r and p.Character:FindFirstChildOfClass("Humanoid")
							return r and h and h.Health > 0 and H.okTarget(p)
						end
						if not (X.agT and valid(X.agT) and os.clock() - (X.agAt or 0) < X.agStick) then
							local best, bd
							for _, p in ipairs(Players:GetPlayers()) do
								if valid(p) then
									local d = (H.root(p).Position - mr.Position).Magnitude
									if not bd or (X.agWho == "near" and d < bd) or (X.agWho == "far" and d > bd) then best, bd = p, d end
								end
							end
							X.agT, X.agAt = best, os.clock()
						end
						local p = X.agT
						if p and valid(p) then
							local part = p.Character:FindFirstChild(X.agPart) or H.root(p)
							local cam = workspace.CurrentCamera
							pcall(function() cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, H.aimPos(part)), math.clamp(X.agSm or 1, 0.1, 1)) end)
						end
					end)
					-- ---------- SOFT AIMBOT ----------
					H.header(sc, 100, "SOFT AIM ASSIST (gentle pull, looks legit)")
					H.toggle(sc, 101, "Soft aimbot", false, function(v) X.soft = v end)
					H.chips(sc, 102, { { "hold", "Only while holding RMB" }, { "always", "Always on" } }, function() return X.softAlways and "always" or "hold" end, function(v) X.softAlways = v == "always" end)
					H.num(sc, 103, "Soft FOV (px)", function() return X.softFov end, function(v) X.softFov = v end, 20, 400, 10, nil, 4000)
					H.num(sc, 104, "Pull strength", function() return X.softStr end, function(v) X.softStr = v end, 0.02, 0.6, 0.02, 2)
					bind(RunService.RenderStepped, function()
						if not X.soft then return end
						if not X.softAlways and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
						local part = __rvT4_4.bestPart(X.softFov, C.aimPart)
						if part then
							local cam = workspace.CurrentCamera
							pcall(function() cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, H.aimPos(part)), X.softStr) end)
						end
					end)
					local BOT = { inside = {}, busy = false }
					-- ---------- TRIGGERBOT / AUTO-CLICK BOT ----------
					H.header(sc, 105, "TRIGGERBOT  (auto-click bot)")
					H.toggle(sc, 106, "Triggerbot / auto bot  (stays ON until you turn it off)", false, function(v) X.trig = v BOT.inside = {} BOT.busy = false end)
					H.chips(sc, 107, { { "bot", "Range bot: enemy enters the circle" }, { "cross", "Crosshair: enemy under the crosshair" } }, function() return X.trigMode or "bot" end, function(v) X.trigMode = v BOT.inside = {} end)
					H.num(sc, 107.1, "Bot range (studs)", function() return X.botRange end, function(v) X.botRange = v end, 3, 300, 1)
					H.num(sc, 107.2, "Presses per entry (2 = double click)", function() return X.botN end, function(v) X.botN = v end, 1, 20, 1)
					H.num(sc, 107.3, "Delay between presses (s)", function() return X.botGap end, function(v) X.botGap = v end, 0.02, 1, 0.02, 2)
					H.chips(sc, 107.4, { { "Click", "Click / tool" }, { "E", "E" }, { "F", "F" }, { "R", "R" }, { "Q", "Q" }, { "Z", "Z" }, { "X", "X" }, { "One", "1" } }, function() return X.botKey end, function(v) X.botKey = v end)
					H.num(sc, 107.6, "Reaction delay (seconds)", function() return X.trigDelay end, function(v) X.trigDelay = v end, 0, 0.6, 0.02, 2)
					local rpT = RaycastParams.new()
					rpT.FilterType = Enum.RaycastFilterType.Exclude
					local acT = 0
					function __rvT4_4.botPress()
						pcall(function()
							local key = X.botKey or "Click"
							if key == "Click" then
								local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
								if tool then tool:Activate()
								else
									local g = getgenv and getgenv() or {}
									local f = g.mouse1click or mouse1click
									if f then f() else
										local vim = game:GetService("VirtualInputManager")
										local vp = workspace.CurrentCamera.ViewportSize / 2
										vim:SendMouseButtonEvent(vp.X, vp.Y, 0, true, game, 0) task.wait(0.02) vim:SendMouseButtonEvent(vp.X, vp.Y, 0, false, game, 0)
									end
								end
							else
								local vim = game:GetService("VirtualInputManager")
								local kc = Enum.KeyCode[(key == "One") and "One" or key]
								vim:SendKeyEvent(true, kc, false, game) task.wait(0.03) vim:SendKeyEvent(false, kc, false, game)
							end
						end)
					end
					local function burst(tag)
						if BOT.busy then return end
						BOT.busy = true
						task.spawn(function()
							if (X.trigDelay or 0) > 0 then task.wait(X.trigDelay) end
							local n = math.clamp(math.floor(X.botN or 2), 1, 20)
							for i = 1, n do
								if not X.trig then break end
								__rvT4_4.botPress()
								if i < n then task.wait(math.max(0.02, X.botGap or 0.12)) end
							end
							BOT.busy = false
						end)
					end
					function __rvT4_4.alivePl(p)
						local r = H.okTarget(p) and H.root(p)
						local h = r and p.Character:FindFirstChildOfClass("Humanoid")
						return r, h and h.Health > 0
					end
					bind(RunService.Heartbeat, function(dt)
						if not X.trig then return end
						acT += dt
						if acT < 0.04 then return end
						acT = 0
						local char, _, mr = H.me()
						if not mr then return end
						if (X.trigMode or "bot") == "bot" then
							for _, p in ipairs(Players:GetPlayers()) do
								local r, okA = __rvT4_4.alivePl(p)
								if r and okA then
									local d = (r.Position - mr.Position).Magnitude
									if d <= X.botRange then
										if not BOT.inside[p] then BOT.inside[p] = true burst() end
									elseif d > X.botRange + 1.5 then BOT.inside[p] = nil end
								else BOT.inside[p] = nil end
							end
						else
							local cam = workspace.CurrentCamera
							local vp = cam.ViewportSize / 2
							local ray = cam:ViewportPointToRay(vp.X, vp.Y)
							rpT.FilterDescendantsInstances = { char }
							local res = workspace:Raycast(ray.Origin, ray.Direction * 1500, rpT)
							local tp
							if res and res.Instance then
								local m = res.Instance:FindFirstAncestorOfClass("Model")
								tp = m and Players:GetPlayerFromCharacter(m)
							end
							local hum = tp and tp.Character and tp.Character:FindFirstChildOfClass("Humanoid")
							if tp and H.okTarget(tp) and hum and hum.Health > 0 then
								if not BOT.inside[tp] then BOT.inside[tp] = true burst() end
							else
								BOT.inside = {}
							end
						end
					end)
					-- ---------- SILENT AIM (your own shots are redirected; camera does not move) ----------
					H.header(sc, 108, "SILENT AIM (redirects your own shots, camera stays)")
					local SA = { on = false, cur = nil, roll = true, hooked = false }
					__rvT4_4.mouseO = player:GetMouse()
					function __rvT4_4.installHooks()
						if SA.hooked then return true end
						if not (hookmetamethod and getnamecallmethod) then return false end
						SA.hooked = true
						local nc = newcclosure or function(f) return f end
						local oldIdx
						oldIdx = hookmetamethod(game, "__index", nc(function(self, k)
							if SA.pos and SA.roll and self == __rvT4_4.mouseO and (k == "Hit" or k == "Target") and not (checkcaller and checkcaller()) then
								if k == "Hit" then return CFrame.new(SA.pos) end
								return SA.cur
							end
							return oldIdx(self, k)
						end))
						local oldNc
						oldNc = hookmetamethod(game, "__namecall", nc(function(self, ...)
							if SA.pos and SA.roll and self == workspace and not (checkcaller and checkcaller()) then
								local m = getnamecallmethod()
								if m == "Raycast" then
									local a = table.pack(...)
									if typeof(a[1]) == "Vector3" and typeof(a[2]) == "Vector3" then
										a[2] = (SA.pos - a[1]).Unit * math.max(a[2].Magnitude, 500)
										return oldNc(self, table.unpack(a, 1, a.n))
									end
								elseif m == "FindPartOnRay" or m == "FindPartOnRayWithIgnoreList" or m == "FindPartOnRayWithWhitelist" then
									local a = table.pack(...)
									if typeof(a[1]) == "Ray" then
										a[1] = Ray.new(a[1].Origin, (SA.pos - a[1].Origin).Unit * math.max(a[1].Direction.Magnitude, 500))
										return oldNc(self, table.unpack(a, 1, a.n))
									end
								end
							end
							return oldNc(self, ...)
						end))
						return true
					end
				-- ===== part silent aim: aim your own shots at a named or tapped part =====
				do
					local PSA = { on = false, name = "", picked = nil, cur = nil, fov = 220, chance = 100, list = {}, listT = 0, picking = false }
					U.PSA = PSA
					local hl
					local function highlight(p)
						if not p then
							if hl then hl:Destroy() hl = nil end
							return
						end
						if not (hl and hl.Parent) then
							hl = tagged("Highlight")
							hl.FillColor = Color3.fromRGB(64, 224, 196)
							hl.FillTransparency = 0.55
							hl.OutlineColor = Color3.fromRGB(255, 214, 120)
							hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							hl.Parent = workspace
						end
						if hl.Adornee ~= p then hl.Adornee = p end
					end
					local function mine(p)
						local ch = player.Character
						return ch and p:IsDescendantOf(ch)
					end
					local function rescan()
						PSA.listT = os.clock()
						local q, out = PSA.name:lower(), {}
						if q ~= "" then
							for _, d in ipairs(workspace:GetDescendants()) do
								if #out >= 250 then break end
								if d:IsA("BasePart") and not d:IsA("Terrain") and not mine(d) then
									local par = d.Parent
									if d.Name:lower():find(q, 1, true) or (par and par:IsA("Model") and par.Name:lower():find(q, 1, true)) then out[#out + 1] = d end
								end
							end
						end
						PSA.list = out
					end
					local function pickBest()
						local p = PSA.picked
						if p then
							if p.Parent then return p end
							PSA.picked = nil
						end
						if PSA.name == "" then return nil end
						if os.clock() - PSA.listT > 1.5 then rescan() end
						local cam = workspace.CurrentCamera
						if not cam then return nil end
						local at = UIS.TouchEnabled and cam.ViewportSize / 2 or UIS:GetMouseLocation()
						local best, bd = nil, PSA.fov
						for _, d in ipairs(PSA.list) do
							if d.Parent then
								local sp, vis = cam:WorldToViewportPoint(d.Position)
								if vis then
									local m = (Vector2.new(sp.X, sp.Y) - at).Magnitude
									if m < bd then best, bd = d, m end
								end
							end
						end
						return best
					end
					function PSA.step()
						PSA.cur = PSA.on and pickBest() or nil
						highlight(PSA.on and (PSA.cur or PSA.picked) or nil)
						return PSA.cur
					end
					function PSA.setName(n)
						PSA.name, PSA.picked, PSA.listT = tostring(n or ""), nil, 0
					end
					function PSA.clear()
						PSA.name, PSA.picked, PSA.list, PSA.listT = "", nil, {}, 0
						highlight(nil)
					end
					function PSA.enable(v)
						if v and not __rvT4_4.installHooks() then return false end
						PSA.on = v and true or false
						if not PSA.on then highlight(nil) end
						return true
					end
					-- pick: the next tap that is not a camera drag
					local downAt, downT
					local function isPoint(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
					bind(UIS.InputBegan, function(i, gp)
						if PSA.picking and not gp and isPoint(i) then downAt, downT = i.Position, os.clock() end
					end)
					bind(UIS.InputEnded, function(i)
						if not (PSA.picking and downAt and isPoint(i)) then return end
						local moved = (i.Position - downAt).Magnitude
						local held = os.clock() - downT
						downAt = nil
						if moved > 14 or held > 0.5 then return end
						local cam = workspace.CurrentCamera
						local ray = cam:ScreenPointToRay(i.Position.X, i.Position.Y)
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						rp.FilterDescendantsInstances = { player.Character }
						local r = workspace:Raycast(ray.Origin, ray.Direction * 3000, rp)
						if not (r and r.Instance and not r.Instance:IsA("Terrain")) then
							if PSA.onPick then PSA.onPick(nil) end
							return
						end
						PSA.picking, PSA.picked = false, r.Instance
						if PSA.onPick then PSA.onPick(r.Instance) end
					end)
				end
					H.chips(sc, 109, { { "Off", "Off" }, { "Soft", "Soft (hit chance)" }, { "Full", "Full" } }, function() return X.silent end, function(v)
						X.silent = v
						SA.on = v ~= "Off"
						if SA.on and not __rvT4_4.installHooks() then say("Silent aim needs hookmetamethod (not supported by this executor)") SA.on = false end
					end)
					H.chips(sc, 110, { { "Head", "Head" }, { "HumanoidRootPart", "Torso" } }, function() return X.sPart end, function(v) X.sPart = v end)
					H.num(sc, 111, "Silent FOV (px)", function() return X.sFov end, function(v) X.sFov = v end, 30, 600, 10, nil, 4000)
					H.num(sc, 112, "Soft hit chance %", function() return X.sChance end, function(v) X.sChance = v end, 5, 100, 5)
					bind(RunService.RenderStepped, function()
						local ps = U.PSA
						if ps and ps.on then
							SA.cur = ps.step()
						elseif SA.on then
							SA.cur = __rvT4_4.bestPart(X.sFov, X.sPart)
						else
							SA.cur = nil
						end
						SA.pos = SA.cur and H.aimPos(SA.cur) or nil
					end)
					-- after X: stop redirecting shots
					task.spawn(function()
						while alive() do task.wait(0.2) end
						SA.on, SA.cur, SA.pos = false, nil, nil
						if U.PSA then U.PSA.on = false end
					end)
					bind(UIS.InputBegan, function(i, gp)
						if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
							if U.PSA and U.PSA.on then SA.roll = math.random(100) <= U.PSA.chance return end
							SA.roll = (X.silent == "Full") or (math.random(100) <= X.sChance)
						end
					end)
					-- ---------- AUTO DODGE (sidestep / backstep / jump when an enemy swings at you) ----------
					H.header(sc, 112.6, "AUTO DODGE")
					H.chips(sc, 112.7, { { "Off", "Off" }, { "Side", "Sidestep" }, { "Back", "Backstep" }, { "Jump", "Jump" } }, function() return state.dodge end, function(v) state.dodge = v saveSoon() end)
					H.num(sc, 112.8, "Dodge range (studs)", function() return X.dgRange end, function(v) X.dgRange = v end, 4, 40, 1)
					H.num(sc, 112.9, "Dodge cooldown (s)", function() return X.dgCd end, function(v) X.dgCd = v end, 0.2, 3, 0.1, 1)
					do
						local DG = { hooked = setmetatable({}, { __mode = "k" }), cd = 0 }
						local ATK = { "slash", "attack", "swing", "punch", "hit", "stab", "shoot", "fire", "combat", "m1", "strike", "kick", "melee", "swipe", "heavy", "light" }
						local function looksAttack(track)
							local nm = tostring(track.Name):lower()
							for _, k in ipairs(ATK) do if nm:find(k, 1, true) then return true end end
							local pr = track.Priority
							local act = (pr == Enum.AnimationPriority.Action or pr == Enum.AnimationPriority.Action2 or pr == Enum.AnimationPriority.Action3 or pr == Enum.AnimationPriority.Action4)
							return act and track.Length > 0 and track.Length < 1.7
						end
						local function dodge(er)
							local _, mh, mr = H.me()
							if not (mr and mh and mh.Health > 0) then return end
							local mode = state.dodge
							local toMe = mr.Position - er.Position
							toMe = Vector3.new(toMe.X, 0, toMe.Z)
							if toMe.Magnitude < 0.1 then return end
							local dir
							if mode == "Side" then
								local rt = er.CFrame.RightVector
								dir = Vector3.new(rt.X, 0, rt.Z).Unit * ((math.random() < 0.5) and 1 or -1) * 52
							elseif mode == "Back" then dir = toMe.Unit * 52
							else
								pcall(function() mh.Jump = true mr.AssemblyLinearVelocity = Vector3.new(mr.AssemblyLinearVelocity.X, 48, mr.AssemblyLinearVelocity.Z) end)
								return
							end
							task.spawn(function()
								for _ = 1, 7 do
									if not mr.Parent then break end
									pcall(function() mr.AssemblyLinearVelocity = Vector3.new(dir.X, mr.AssemblyLinearVelocity.Y, dir.Z) end)
									RunService.Heartbeat:Wait()
								end
							end)
						end
						local function dgHook(p)
							local ch = p.Character
							if not ch or DG.hooked[p] == ch then return end
							local hum = ch:FindFirstChildOfClass("Humanoid")
							local an = hum and hum:FindFirstChildOfClass("Animator")
							if not an then return end
							DG.hooked[p] = ch
							bind(an.AnimationPlayed, function(track)
								if state.dodge == "Off" or not H.okTarget(p) then return end
								local now = os.clock()
								if now < DG.cd then return end
								local _, mh, mr = H.me()
								local er = H.root(p)
								if not (mr and er and mh and mh.Health > 0) then return end
								local off = mr.Position - er.Position
								if off.Magnitude > (X.dgRange or 14) then return end
								local flat = Vector3.new(off.X, 0, off.Z)
								if flat.Magnitude < 0.1 or er.CFrame.LookVector:Dot(flat.Unit) < 0.3 then return end
								if not looksAttack(track) then return end
								DG.cd = now + (X.dgCd or 0.8)
								dodge(er)
							end)
						end
						task.spawn(function()
							while alive() do
								if state.dodge ~= "Off" then for _, p in ipairs(Players:GetPlayers()) do if p ~= player then pcall(dgHook, p) end end end
								task.wait(1)
							end
						end)
					end
					-- ---------- ANTI-AIM (your screen stays normal; others see a glitching character) ----------
					H.header(sc, 113, "ANTI-AIM (desync: hard to aim at you)")
					local AA = { saved = nil, savedV = nil, savedW = nil, applied = false, yaw = 0, tick = 0, holdN = 0, off = Vector3.zero, flickT = 0, flickYaw = 0, side = 1, hist = {}, ghost = nil, lastFake = nil }
					X.aaVel = true
					X.aaGhost = true
					H.chips(sc, 114, { { "Off", "Off" }, { "Chaos", "CHAOS (strongest)" }, { "Desync", "Desync (teleport side to side)" }, { "Lag", "Fake lag (stay behind)" }, { "Flick", "Flick" }, { "Spin", "Spin" }, { "Jitter", "Jitter" }, { "Flip", "Upside-down" }, { "Shake", "Position shake" } }, function() return X.aa end, function(v) X.aa = v if v == "Off" and AA.ghost then pcall(function() AA.ghost:Destroy() end) AA.ghost = nil end end)
					H.num(sc, 115, "Intensity (studs of position desync)", function() return X.aaPow end, function(v) X.aaPow = v end, 2, 60, 1)
					H.toggle(sc, 115.5, "Velocity spoof (others see you move fast and erratic)", true, function(v) X.aaVel = v end)
					H.toggle(sc, 115.6, "Show ghost = where enemies see you (red box, only you see it)", true, function(v) X.aaGhost = v if not v and AA.ghost then pcall(function() AA.ghost:Destroy() end) AA.ghost = nil end end)
					function __rvT4_4.aaStep()
						if X.aa == "Off" or AA.applied then return end
						local _, hum, root = H.me()
						if not root or not hum or hum.Health <= 0 then return end
						local sv = false
						pcall(function() sv = hum.SeatPart ~= nil end)
						if sv then return end
						AA.saved, AA.savedV, AA.savedW = root.CFrame, root.AssemblyLinearVelocity, root.AssemblyAngularVelocity
						AA.applied = true
						AA.tick += 1
						local cf = AA.saved
						local r = X.aaPow
						local function rnd(m) return math.random(-m * 10, m * 10) / 10 end
						local mode = X.aa
						-- fake position is HELD for a few frames so it gets sent to the server (if changed every frame, the average result = looks normal)
						local fv = Vector3.zero
						if mode == "Spin" then AA.yaw = (AA.yaw + 97) % 360 cf = cf * CFrame.Angles(0, math.rad(AA.yaw), 0)
						elseif mode == "Jitter" then cf = cf * CFrame.Angles(math.rad(math.random(-60, 60)), math.rad(math.random(0, 360)), math.rad(math.random(-60, 60)))
						elseif mode == "Flip" then cf = cf * CFrame.Angles(math.pi, 0, 0)
						elseif mode == "Chaos" then
							AA.holdN -= 1
							if AA.holdN <= 0 then
								AA.holdN = math.random(4, 9)
								local a = math.rad(math.random(0, 359))
								local d = math.max(r * 0.6, math.random() * r)
								AA.off = Vector3.new(math.cos(a) * d, rnd(r) * 0.25, math.sin(a) * d)
							end
							cf = (cf + AA.off) * CFrame.Angles(math.rad(math.random(0, 360)), math.rad(math.random(0, 360)), math.rad(math.random(0, 360)))
							fv = AA.off
						elseif mode == "Desync" then
							AA.holdN -= 1
							if AA.holdN <= 0 then
								AA.holdN = math.random(5, 8)
								AA.side = -AA.side
							end
							local dir = (AA.tick % 40 < 20) and cf.RightVector or cf.LookVector
							AA.off = dir * (AA.side * r) + Vector3.new(0, rnd(1.5), 0)
							cf = cf + AA.off
							fv = AA.off
						elseif mode == "Lag" then
							local h = AA.hist
							h[#h + 1] = AA.saved
							local back = math.clamp(math.floor(r * 1.2), 6, 40)
							while #h > back + 1 do table.remove(h, 1) end
							local old = h[1]
							cf = old.Rotation + old.Position
							fv = old.Position - AA.saved.Position
						elseif mode == "Flick" then
							if os.clock() - AA.flickT > 0.12 then AA.flickT = os.clock() AA.flickYaw = math.random(0, 360) AA.off = Vector3.new(rnd(r * 0.8), 0, rnd(r * 0.8)) end
							cf = (cf + AA.off) * CFrame.Angles(0, math.rad(AA.flickYaw + math.random(-25, 25)), math.rad(math.random(-70, 70)))
							fv = AA.off
						else
							cf = cf + Vector3.new(rnd(r), 0, rnd(r))
							cf = cf * CFrame.Angles(0, math.rad(math.random(0, 360)), 0)
						end
						AA.lastFake = cf
						pcall(function()
							root.CFrame = cf
							if X.aaVel and mode ~= "Spin" and mode ~= "Flip" then
								local m = math.clamp(r * 8, 60, 400)
								root.AssemblyLinearVelocity = Vector3.new(rnd(m), rnd(m * 0.3), rnd(m)) + fv * 6
								root.AssemblyAngularVelocity = Vector3.new(rnd(80), rnd(80), rnd(80))
							end
						end)
						if X.aaGhost then
							pcall(function()
								local g = AA.ghost
								if not g or not g.Parent then
									g = tagged("Part")
									g.Name = "rvGhost"
									g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow = true, false, false, false, false
									g.Material = Enum.Material.Neon
									g.Color = Color3.fromRGB(255, 70, 70)
									g.Transparency = 0.55
									g.Size = Vector3.new(2.4, 5.2, 1.4)
									g.Parent = workspace
									AA.ghost = g
								end
								g.CFrame = cf
							end)
						end
					end
					local function aaRestore()
						if AA.applied then
							AA.applied = false
							local _, _, root = H.me()
							if root and AA.saved then
								pcall(function()
									root.CFrame = AA.saved
									root.AssemblyLinearVelocity = AA.savedV
									root.AssemblyAngularVelocity = AA.savedW
								end)
							end
						end
					end
					-- send the fake position at the end of the frame (before replication), restore it at the start of the next frame
					bind(RunService.Heartbeat, __rvT4_4.aaStep)
					pcall(function() bind(RunService.PostSimulation, __rvT4_4.aaStep) end)
					bind(RunService.Stepped, aaRestore)
					bind(RunService.RenderStepped, aaRestore)
					pcall(function()
						RunService:BindToRenderStep("rvAA", Enum.RenderPriority.First.Value, aaRestore)
					end)
					-- ---------- KILL FEED + HIT TRACKER ----------
					H.header(sc, 116, "KILL FEED / HIT TRACKER")
					H.chips(sc, 117, { { "Off", "Off" }, { "Mine", "Mine only" }, { "All", "Everyone" } }, function() return X.feed end, function(v) X.feed = v end)
					H.toggle(sc, 118, "Hit tracker: highlight + tracer to who damaged me (3s)", true, function(v) X.hit = v end)
					H.toggle(sc, 119, "Spectate my killer after I die", false, function(v) X.spec = v end)
					local feedBox = mk("Frame", { Position = UDim2.fromOffset(12, 110), Size = UDim2.fromOffset(260, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 5 }, cg)
					mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Top }, feedBox)
					local fN = 0
					local function esc(t) return (tostring(t):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
					local function pushFeed(html, col)
						fN += 1
						local l = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundColor3 = C3n(10, 12, 20), BackgroundTransparency = 0.35, Text = html, RichText = true, Font = FONTB, TextSize = 12, TextColor3 = col or WHITE, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = fN, ZIndex = 5 }, feedBox)
						corner(l, 6)
						mk("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, l)
						local kids = {}
						for _, c in ipairs(feedBox:GetChildren()) do if c:IsA("TextLabel") then kids[#kids + 1] = c end end
						if #kids > 6 then kids[1]:Destroy() end
						task.delay(7, function()
							if l.Parent then
								TweenService:Create(l, TweenInfo.new(0.5), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
								task.delay(0.55, function() pcall(function() l:Destroy() end) end)
							end
						end)
					end
					-- tracer + highlight on the attacker (3 seconds)
					local tracers = {}
					function __rvT4_4.flashAttacker(by, dmg, guess)
						if not (X.hit and by and by.Character) then return end
						local rec = tracers[by]
						if rec then rec.exp = os.clock() + 3 return end
						local hl = Instance.new("Highlight")
						hl.FillColor, hl.OutlineColor = C3n(255, 60, 60), C3n(255, 255, 255)
						hl.FillTransparency, hl.DepthMode = 0.55, Enum.HighlightDepthMode.AlwaysOnTop
						pcall(function() hl.Parent = by.Character end)
						local ln = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C3n(255, 70, 70), BorderSizePixel = 0, Size = UDim2.fromOffset(0, 2), ZIndex = 4 }, cg)
						local nm = mk("TextLabel", { AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(120, 14), BackgroundTransparency = 1, Text = by.DisplayName, Font = FONTB, TextSize = 11, TextColor3 = C3n(255, 120, 120), ZIndex = 4 }, cg)
						tracers[by] = { exp = os.clock() + 3, hl = hl, ln = ln, nm = nm }
					end
					bind(RunService.RenderStepped, function()
						local cam = workspace.CurrentCamera
						local vp = cam.ViewportSize
						for by, r in pairs(tracers) do
							local root = by.Character and H.root(by)
							if os.clock() > r.exp or not root then
								pcall(function() r.hl:Destroy() r.ln:Destroy() r.nm:Destroy() end)
								tracers[by] = nil
							else
								local v = cam:WorldToViewportPoint(root.Position)
								local px, py = v.X, v.Y
								if v.Z < 0 then px, py = vp.X - px, vp.Y - py end
								px, py = math.clamp(px, 12, vp.X - 12), math.clamp(py, 12, vp.Y - 12)
								local o = Vector2.new(vp.X / 2, vp.Y / 2)
								local d = Vector2.new(px, py) - o
								r.ln.Position = UDim2.fromOffset(o.X, o.Y)
								r.ln.Size = UDim2.fromOffset(d.Magnitude, 2)
								r.ln.Rotation = math.deg(math.atan2(d.Y, d.X))
								r.nm.Position = UDim2.fromOffset(px, py - 6)
							end
						end
					end)
					local LH = {}
					local function creatorOf(hum)
						local t = hum and hum:FindFirstChild("creator")
						local v = t and t.Value
						if typeof(v) == "Instance" then
							if v:IsA("Player") then return v end
							return Players:GetPlayerFromCharacter(v)
						end
					end
					function __rvT4_4.nearestArmed(victim)
						local vr = H.root(victim)
						if not vr then return nil end
						local best, bd
						for _, p in ipairs(Players:GetPlayers()) do
							if p ~= victim and p.Character and H.root(p) and p.Character:FindFirstChildOfClass("Tool") then
								local d = (H.root(p).Position - vr.Position).Magnitude
								if d < 120 and (not bd or d < bd) then best, bd = p, d end
							end
						end
						return best
					end
					local function line(killer, victim, guess)
						local me = player
						local kn = killer and esc(killer.DisplayName) or "?"
						local vn = esc(victim.DisplayName)
						local col = WHITE
						if killer == me then col = C3n(120, 235, 160) elseif victim == me then col = C3n(255, 120, 120) end
						pushFeed("<b>" .. kn .. "</b>" .. (guess and "?" or "") .. "  \u{2192}  <b>" .. vn .. "</b>", col)
					end
					local function attach(p, char)
						local hum = char:WaitForChild("Humanoid", 8)
						if not hum then return end
						local lastH = hum.Health
						hum.HealthChanged:Connect(function(h)
							local dmg = lastH - h
							lastH = h
							if dmg > 0.5 then
								local by = creatorOf(hum)
								local guess = false
								if not by then by = __rvT4_4.nearestArmed(p) guess = by ~= nil end
								LH[p] = { by = by, t = os.clock(), dmg = dmg, guess = guess }
								if p == player and by and by ~= player then
									__rvT4_4.flashAttacker(by, dmg, guess)
									if X.feed ~= "Off" then pushFeed("<b>" .. esc(by.DisplayName) .. "</b>" .. (guess and "?" or "") .. " hit you  -" .. math.floor(dmg), C3n(255, 170, 110)) end
								end
							end
						end)
						hum.Died:Connect(function()
							local rec = LH[p]
							local killer = creatorOf(hum)
							local guess = false
							if not killer and rec and rec.by and os.clock() - rec.t < 6 then killer, guess = rec.by, rec.guess end
							if killer == p then killer = nil end
							if X.feed == "All" or (X.feed == "Mine" and (killer == player or p == player)) then line(killer, p, guess) end
							if p == player and X.spec and killer and killer.Character then
								local kh = killer.Character:FindFirstChildOfClass("Humanoid")
								if kh then
									task.delay(1.2, function() pcall(function() workspace.CurrentCamera.CameraSubject = kh end) end)
									task.delay(7, function() pcall(function() local _, h2 = H.me() workspace.CurrentCamera.CameraSubject = h2 or player.Character:FindFirstChildOfClass("Humanoid") end) end)
								end
							end
						end)
					end
					local function hookPlayer(p)
						if p.Character then task.spawn(attach, p, p.Character) end
						bind(p.CharacterAdded, function(ch) task.spawn(attach, p, ch) end)
					end
					for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
					bind(Players.PlayerAdded, hookPlayer)
					-- ---------- RADAR + LOW-HP ALERT ----------
					H.header(sc, 120, "EXTRAS")
					H.toggle(sc, 121, "Radar (enemies around you)", false, function(v) X.radar = v end)
					H.num(sc, 122, "Radar range (studs)", function() return X.rRange end, function(v) X.rRange = v end, 50, 500, 25, nil, 100000)
					H.num(sc, 122.5, "Radar size (px)", function() return X.radSz end, function(v) X.radSz = v end, 100, 420, 10)
					H.toggle(sc, 123, "Low-HP red alert", false, function(v) X.low = v end)
					local rad = mk("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 110), Size = UDim2.fromOffset(120, 120), BackgroundColor3 = C3n(10, 14, 22), BackgroundTransparency = 0.3, Visible = false, ZIndex = 4 }, cg)
					corner(rad, 60)
					mk("UIStroke", { Color = C3n(120, 220, 255), Transparency = 0.5, Thickness = 1.5 }, rad)
					mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 6 }, rad)
					local dots = {}
					local vig = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3n(255, 20, 30), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 1, Active = false }, cg)
					local acc3 = 0
					bind(RunService.Heartbeat, function(dt)
						acc3 += dt
						if acc3 < 0.08 then return end
						acc3 = 0
						rad.Visible = X.radar
						if X.radar then
							local hs = X.radSz / 2
							if rad.Size.X.Offset ~= X.radSz then
								rad.Size = UDim2.fromOffset(X.radSz, X.radSz)
								local rc = rad:FindFirstChildOfClass("UICorner")
								if rc then rc.CornerRadius = UDim.new(0, hs) end
							end
